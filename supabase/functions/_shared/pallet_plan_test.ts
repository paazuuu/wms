import { assert, assertEquals } from "jsr:@std/assert";
import { cartonFor, cartonsOn, codesOf, estimateLine, mixesCodes, packDraft, PALLET_DEFAULTS, palletFigures, palletSpec, planPallets, splitTall, tareEstimate } from "./pallet_plan.ts";

const spec = PALLET_DEFAULTS;

Deno.test("the height comes from the settings, and the conditions win", () => {
  assertEquals(palletSpec({ max_height_cm: 130, pallet_kg: 15, bad: 1 }).max_height_cm, 130);
  assertEquals(palletSpec({ max_height_cm: 130 }, "高さは120cmまで").max_height_cm, 120);
  assertEquals(palletSpec(null, "１２０ｃｍ以下で").max_height_cm, 120);
  assertEquals(palletSpec(null).max_height_cm, 140);
});

Deno.test("an empty carton's weight from its size: about half a kilo for 48×27×23", () => {
  const t = tareEstimate(48, 27, 23, 0.65);
  assert(t > 0.4 && t < 0.6, String(t));
});

Deno.test("a carton weighs the products (the knowledge) + the empty carton + its packing", () => {
  const e = estimateLine({ qty: 1000, weight_g: 20, carton: { pcs: 200, l: 48, w: 27, h: 23, tare: 0.5, packing: 0.2, kg: 99 } }, spec);
  assertEquals(e.cartons, 5);
  assertEquals(e.kg, 5 * 99); // a carton weighed before weighs that
  assertEquals(estimateLine({ qty: 1000, weight_g: 20, carton: { pcs: 200, l: 48, w: 27, h: 23, tare: 0.5, packing: 0.2 } }, spec).kg, 20 + 5 * 0.7);
  assertEquals(e.tare_estimated, false);
  assertEquals(Math.round(e.vol_m3 * 1000) / 1000, Math.round(5 * 48 * 27 * 23 / 1e6 * 1000) / 1000);
  // No piece weight: the whole carton's (an old PL's), for reference.
  assertEquals(estimateLine({ qty: 400, carton: { pcs: 200, l: 48, w: 27, h: 23, kg: 5.5 } }, spec).kg, 11);
  // Nothing known: typical cartons, weight unknown.
  const t = estimateLine({ qty: 1000 }, spec);
  assertEquals([t.basis, t.cartons, t.kg], ["typical", 5, null]);
});

Deno.test("the fewest pallets under the height; a pallet too tall is split at whole cartons", () => {
  const lines = [
    { line_no: 1, qty: 20000, weight_g: 10, carton: { pcs: 1000, l: 50, w: 40, h: 30, tare: 0.6 } }, // 20 cartons, 1.2 m³
    { line_no: 2, qty: 6000, weight_g: 15, carton: { pcs: 200, l: 48, w: 27, h: 23 } }, // 30 cartons, 0.89 m³
  ];
  const plan = planPallets(lines, spec);
  assertEquals(plan.known.carton, 2);
  assert(plan.cap_m3 > 1.05 && plan.cap_m3 < 1.15, String(plan.cap_m3));
  assertEquals(plan.min_pallets, 2);
  const lineQty = new Map([[1, 20000], [2, 6000]]);
  // The AI put everything on one pallet: far too tall.
  const one = [{ no: 1, lines: [{ line_no: 1, qty: 20000 }, { line_no: 2, qty: 6000 }] }];
  assert(palletFigures(one[0], plan, lineQty, spec).height_cm > 140);
  const { pallets, split } = splitTall(one, plan, lineQty, spec);
  assertEquals(split, [1]);
  assertEquals(pallets.length, 2);
  for (const p of pallets) assert(palletFigures(p, plan, lineQty, spec).height_cm <= 142, JSON.stringify(p));
  // Nothing lost, cut at whole cartons.
  const put = (n: number) => pallets.flatMap((p) => p.lines).filter((l) => l.line_no === n).reduce((a, l) => a + (l.qty ?? 0), 0);
  assertEquals([put(1), put(2)], [20000, 6000]);
  for (const l of pallets.flatMap((p) => p.lines)) assertEquals((l.qty ?? 0) % (l.line_no === 1 ? 1000 : 200), 0);
  // A pallet low enough is left as it is.
  const low = [{ no: 1, lines: [{ line_no: 2, qty: 6000 }] }];
  assertEquals(splitTall(low, plan, lineQty, spec).split, []);
});

Deno.test("the draft: every piece put, one 識別コード to a pallet, under the height and weight, a line kept whole when it fits alone", () => {
  const spec = palletSpec({}, null);
  const big = { pcs: 10, l: 60, w: 40, h: 40, kg: 12 }; // 0.096 m³ a carton
  const small = { pcs: 100, l: 30, w: 20, h: 20, kg: 3 };
  const lines = [
    { line_no: 1, qty: 120, maker: "テスト玩具", class_code: "BL", carton: big },
    { line_no: 2, qty: 50, maker: "テスト玩具", class_code: "BL", carton: big },
    { line_no: 3, qty: 1000, maker: "テスト商事", class_code: "BL", carton: small },
    { line_no: 4, qty: 300, maker: "テスト商事", class_code: "HL", carton: small },
    { line_no: 5, qty: 7, maker: null, class_code: null, carton: null },
  ];
  const plan = planPallets(lines, spec);
  const d = packDraft(lines, plan, spec);
  const put = new Map<number, number>();
  for (const p of d) for (const x of p.lines) put.set(x.line_no, (put.get(x.line_no) ?? 0) + x.qty);
  assertEquals([...put.entries()].sort((a, b) => a[0] - b[0]), lines.map((l) => [l.line_no, l.qty]));
  // Each pallet one 識別コード; BL first, then HL, then none.
  assertEquals(d.map((p) => p.class_code).filter((c, i, a) => a.indexOf(c) === i), ["BL", "HL", null]);
  const qty = new Map(lines.map((l) => [l.line_no, l.qty]));
  for (const p of d) {
    const f = palletFigures(p, plan, qty, spec);
    assert(f.height_cm <= spec.max_height_cm + 2, `P${p.no} ${f.height_cm}cm`);
    // Cut only at whole cartons.
    for (const x of p.lines) if (x.line_no <= 2) assertEquals(x.qty % 10, 0);
  }
  assertEquals(d.map((p) => p.no), d.map((_, i) => i + 1));
});

Deno.test("the last carton, part full, weighs only what is in it", () => {
  const pen = { qty: 400, carton: { pcs: 500, l: 35, w: 25, h: 20, kg: 12, tare: 0.5 } };
  const refill = { qty: 2500, carton: { pcs: 2000, l: 30, w: 20, h: 15, kg: 10, tare: 0.4 } };
  assertEquals([estimateLine(pen, spec).cartons, estimateLine(pen, spec).kg], [0.8, 9.6]);
  assertEquals([estimateLine(refill, spec).cartons, estimateLine(refill, spec).kg], [1.25, 12.5]);
});

Deno.test("a carton is as its supplier sends it (0319)", () => {
  const c = {
    pcs: 100, l: 40, w: 30, h: 20, kg: 5, kg_from: "pl", tare: 0.4, by: [
      { supplier_id: 1, supplier: "テスト通商", pcs: 100, l: 41, w: 30, h: 20, kg: 5.1 },
      { supplier_id: 2, supplier: "テスト玩具", pcs: 240, l: 50, w: 40, h: 30, typed: true },
      { supplier: "テスト商事", pcs: 60 },
      { pcs: 10, l: 10, w: 10, h: 10 },
    ],
  };
  const two = cartonFor(c, 2, "テスト玩具")!;
  if (two.pcs !== 240 || two.l !== 50 || two.kg !== null || two.tare !== 0.4 || two.dims_from !== "measured") throw new Error(JSON.stringify(two));
  if (cartonFor(c, 1)!.kg !== 5.1) throw new Error("its own weight");
  // Its 入数 alone, not the product's: the size is not known to go with it.
  if (cartonFor(c, null, "テスト商事")!.pcs !== 100) throw new Error("no size");
  if (cartonFor(c, 9, "ほか")!.pcs !== 100 || cartonFor(null, 1) !== null || cartonFor(c)!.pcs !== 100) throw new Error("its own");
});

Deno.test("a carton whose size is not known: its volume by the like 品番s, as the app reckons it (0320)", () => {
  const spec = palletSpec({}, null);
  const r3 = (v: number) => Math.round(v * 1000) / 1000;
  const a = estimateLine({ qty: 250, weight_g: 20, carton: { pcs: 100, tare: 0.4, m3_pc: 0.0005 } }, spec);
  assertEquals([a.cartons, r3(a.vol_m3), a.kg], [2.5, 0.125, 6]);
  const b = estimateLine({ qty: 200, carton: { m3_pc: 0.0005 } }, spec);
  assertEquals([b.cartons, r3(b.vol_m3), b.kg], [4, 0.1, null]);
});

Deno.test("what is left of many products shares cartons: ten tenths are one carton, not ten", () => {
  const lines = Array.from({ length: 40 }, (_, i) => ({
    line_no: i + 1, qty: 10, maker: "テスト玩具", class_code: "BL", carton: { pcs: 100, l: 50, w: 40, h: 30, kg: 10, tare: 0.6 },
  }));
  const plan = planPallets(lines, spec);
  assertEquals([plan.total_m3, plan.total_kg, plan.min_pallets], [0.24, 40, 1]);
  const d = packDraft(lines, plan, spec);
  assertEquals([d.length, d[0].lines.length], [1, 40]);
  assertEquals(palletFigures(d[0], plan, new Map(lines.map((l) => [l.line_no, 10])), spec).cartons, 4);
});

Deno.test("different codes: apart when so set, else two pallets made one where all of both goes on it (0326)", () => {
  const pen = { pcs: 1000, l: 40, w: 30, h: 25, kg: 18 }, big = { pcs: 10, l: 60, w: 40, h: 40, kg: 12 };
  const few = [
    { line_no: 1, qty: 2000, class_code: "HL", carton: pen }, { line_no: 2, qty: 900, class_code: "HL", carton: pen },
    { line_no: 3, qty: 400, class_code: "BL", carton: pen },
  ];
  const plan = planPallets(few, spec);
  assertEquals(packDraft(few, plan, spec).map((p) => p.class_code), ["BL", "HL"]);
  const one = packDraft(few, plan, spec, true);
  assertEquals(one.map((p) => [p.no, p.class_code, p.lines.reduce((a, l) => a + l.qty, 0)]), [[1, "BL+HL", 3300]]);
  // Two that are full stay apart; the few go onto the one with room.
  const lots = [
    { line_no: 1, qty: 130, class_code: "BL", carton: big }, { line_no: 2, qty: 100, class_code: "HL", carton: big },
    { line_no: 3, qty: 400, class_code: null, carton: pen },
  ];
  const all = planPallets(lots, spec), qty = new Map(lots.map((l) => [l.line_no, l.qty]));
  const apart = packDraft(lots, all, spec), some = packDraft(lots, all, spec, true);
  assert(some.length < apart.length && some.length >= 2, `${some.length} of ${apart.length}`);
  for (const l of lots) assertEquals(some.flatMap((p) => p.lines).filter((x) => x.line_no === l.line_no).reduce((a, x) => a + x.qty, 0), l.qty);
  for (const p of some) assert(palletFigures(p, all, qty, spec).height_cm <= spec.max_height_cm);
  assertEquals([null, {}, { mix_codes: "fit" }, { mix_codes: "never" }].map(mixesCodes), [true, true, true, false]);
  assertEquals([[null, ""], ["hl", "BL", null], ["BL+HL", "HL"], ["BL"]].map(codesOf), [null, "BL+HL+なし", "BL+HL", "BL"]);
});

Deno.test("a pallet is as high as its cartons stacked, not as their volume says", () => {
  // 70×70: one to a layer on 110×110, however much room is beside it.
  const lines = [{ line_no: 1, qty: 40, class_code: "BL", carton: { pcs: 10, l: 70, w: 70, h: 40, kg: 8 } }];
  const plan = planPallets(lines, spec), qty = new Map([[1, 40]]);
  assertEquals(palletFigures({ lines: [{ line_no: 1, qty: 40 }] }, plan, qty, spec).height_cm, 175);
  // Three of them are 135 cm: the fourth on another.
  const d = packDraft(lines, plan, spec);
  assertEquals(d.map((p) => p.lines), [[{ line_no: 1, qty: 30 }], [{ line_no: 1, qty: 10 }]]);
  const cut = splitTall([{ no: 1, lines: [{ line_no: 1, qty: 40 }] }], plan, qty, spec);
  assertEquals([cut.split, cut.pallets.map((p) => p.lines[0].qty)], [[1], [30, 10]]);
  // One higher than the limit by itself is on one, and does not go on for ever.
  const tall = [{ line_no: 1, qty: 2, carton: { pcs: 1, l: 60, w: 60, h: 150, kg: 8 } }];
  assertEquals(packDraft(tall, planPallets(tall, spec), spec).length, 2);
});

Deno.test("the cartons on a pallet: the full ones, and what is left over together", () => {
  const carton = { pcs: 100, l: 40, w: 30, h: 20, kg: 5 };
  const lines = [{ line_no: 1, qty: 250, carton }, { line_no: 2, qty: 30, carton }, { line_no: 3, qty: 200, carton: null }];
  const plan = planPallets(lines, spec);
  const on = cartonsOn({ lines: lines.map((l) => ({ line_no: l.line_no, qty: l.qty })) }, plan, new Map(lines.map((l) => [l.line_no, l.qty])));
  assertEquals(on.map((b) => [b.l, b.w, b.h, Math.round(b.kg * 10) / 10]), [[40, 30, 20, 5], [40, 30, 20, 5], [40, 30, 25, 5], [40, 30, 20, 4]]);
});
