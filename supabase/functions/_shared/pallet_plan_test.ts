import { assert, assertEquals } from "jsr:@std/assert";
import { estimateLine, PALLET_DEFAULTS, palletFigures, palletSpec, planPallets, splitTall, tareEstimate } from "./pallet_plan.ts";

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
  assertEquals(e.kg, 20 + 5 * 0.7); // the old PL's 99 kg is not used when the piece is known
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
  assert(plan.cap_m3 > 1.2 && plan.cap_m3 < 1.3, String(plan.cap_m3));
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
