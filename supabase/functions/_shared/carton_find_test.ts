import { assertEquals } from "jsr:@std/assert";
import { cartonPrompt, estimatePrompt, parseCarton, parseEstimates } from "./carton_find.ts";
import { tareEstimate } from "./pallet_plan.ts";

Deno.test("the outer carton asked for: the case, not the inner box", () => {
  const p = cartonPrompt({ code: "ABC-1", maker: "テスト文具", name: "テストペン" });
  for (const s of ["ABC-1", "テスト文具", "外箱", "内箱"]) assertEquals(p.includes(s), true, s);
});

Deno.test("only numbers that make sense are kept", () => {
  assertEquals(parseCarton("ABC-1", 'x {"pcs": "1000本", "l": 36.5, "w": "32", "h": 31, "kg": 12.3, "source_url": "https://example.com/a"} y'),
    { code: "ABC-1", pcs: 1000, l: 36.5, w: 32, h: 31, kg: 12.3, url: "https://example.com/a" });
  // A size without all three sides is no size.
  assertEquals(parseCarton("ABC-1", '{"pcs": 200, "l": 40, "w": null, "h": 30}'),
    { code: "ABC-1", pcs: 200, l: null, w: null, h: null, kg: null, url: null });
  assertEquals(parseCarton("ABC-1", '{"pcs": null, "l": null}'), null);
  assertEquals(parseCarton("ABC-1", "わかりません"), null);
});

Deno.test("the estimate is asked with what is known of each piece", () => {
  const p = estimatePrompt([
    { index: 0, code: "ABC-1", maker: "テスト文具", name: "テストペン", weight_g: 17, size_mm: [11, 10, 136] },
    { index: 1, code: "XYZ-9" },
  ]);
  for (const s of ["0. / メーカー テスト文具 / 品番 ABC-1 / 品名 テストペン / 1個 17g / 1個 11×10×136mm", "1. / 品番 XYZ-9", "外箱"]) {
    assertEquals(p.includes(s), true, s);
  }
});

Deno.test("estimates are kept to what can be", () => {
  const items = [
    { index: 0, code: "ABC-1", weight_g: 17, size_mm: [11, 10, 136] as [number, number, number] },
    { index: 1, code: "BIG-2", size_mm: [100, 100, 100] as [number, number, number] },
    { index: 2, code: "NOW-3" },
  ];
  const got = parseEstimates({
    cartons: [
      { index: 0, pcs: 1000, l: 40, w: 30, h: 25, kg: 3, reason: "同じような油性ボールペンの外箱" }, // too light for 1000 × 17g
      { index: 1, pcs: 100, l: 30, w: 30, h: 30, kg: 8 }, // 100 pieces of 1 L do not fit in 27 L
      { index: 2, pcs: 50, l: 2, w: 30, h: 30 }, // no carton is 2 cm
      { index: 0, pcs: 5, l: 40, w: 30, h: 25 }, // the same product twice: the first kept
      { index: 7, pcs: 5, l: 40, w: 30, h: 25 }, // not asked
    ],
  }, items);
  assertEquals(got.length, 2);
  assertEquals(got[0].code, "ABC-1");
  assertEquals(got[0].pcs, 1000);
  assertEquals(got[0].kg, Math.round((17 + tareEstimate(40, 30, 25, 0.65)) * 10) / 10); // 1000 × 17 g + the empty carton
  assertEquals(got[0].note.startsWith("AIの見積もり: 同じような油性ボールペンの外箱"), true);
  assertEquals(got[0].note.includes("重さは商品の重さ×入数＋段ボール"), true);
  assertEquals(got[1].pcs, 24); // 27000 × 0.9 / 1000
  assertEquals(got[1].note.includes("入数を直しました"), true);
});
