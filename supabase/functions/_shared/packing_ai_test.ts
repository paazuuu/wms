import { assertEquals } from "jsr:@std/assert";
import { diffPacking, diffText, exampleText, nextRules, proposalLines, proposePrompt, samePallets, tidyPacking, tidyProposal } from "./packing_ai.ts";

Deno.test("a packing list read: lines with their pallet, totals left out, pallets found", () => {
  const p = tidyPacking({
    pallets: [{ no: 1, size: "1100×1100", weight_kg: "320kg" }],
    lines: [
      { pallet_no: 1, product_code: "TN-1", qty: "30" },
      { pallet_no: 2, jan_code: "4909999000014", qty: 10 },
      { name: "合計", qty: null },
    ],
  });
  assertEquals(p.lines.length, 2);
  assertEquals(p.pallets.map((x) => [x.no, x.weight_kg]), [[1, 320], [2, null]]);
});

Deno.test("the proposal checked against the order; weights from the products", () => {
  const input = [
    { line_no: 1, product_code: "TN-1", jan_code: null, name: "ペン", maker: "M", qty: 30, weight_g: 100 },
    { line_no: 2, product_code: "TN-2", jan_code: null, name: "ノート", maker: "M", qty: 10, weight_g: null },
  ];
  const p = tidyProposal({
    pallets: [
      { no: 1, est_weight_kg: 9, lines: [{ line_no: 1, qty: 20, reason: "同じ品番" }] },
      { no: 2, est_weight_kg: 5, lines: [{ line_no: 1, qty: 10 }, { line_no: 2, qty: 8 }] },
      { no: 3, lines: [] },
    ],
    rationale: "重い順",
  }, input);
  assertEquals(p.pallets.length, 2);
  assertEquals(p.pallets[0].est_weight_kg, 2); // 20 × 100 g, worked out
  assertEquals(p.pallets[1].est_weight_kg, 5); // a weight not known: the AI's
  assertEquals(p.warnings, ["TN-2: 提案 8 / 発注 10"]);
  assertEquals(proposalLines(p).map((l) => [l.pallet_no, l.product_code, l.qty]), [[1, "TN-1", 20], [2, "TN-1", 10], [2, "TN-2", 8]]);
});

Deno.test("the differences: moved, a count changed, added, left out, and the pallets", () => {
  const proposed = [
    { pallet_no: 1, product_code: "TN-1", jan_code: null, name: null, maker: null, qty: 20 },
    { pallet_no: 2, product_code: "TN-1", jan_code: null, name: null, maker: null, qty: 10 },
    { pallet_no: 2, product_code: "TN-2", jan_code: null, name: null, maker: null, qty: 8 },
    { pallet_no: 2, product_code: "TN-3", jan_code: null, name: null, maker: null, qty: 5 },
    { pallet_no: 3, product_code: "TN-4", jan_code: null, name: null, maker: null, qty: 1 },
  ];
  const final = [
    { pallet_no: 1, product_code: "tn1", jan_code: null, name: null, maker: null, qty: 30 },
    { pallet_no: 2, product_code: "TN-2", jan_code: null, name: null, maker: null, qty: 10 },
    { pallet_no: 2, product_code: "TN-3", jan_code: null, name: null, maker: null, qty: 5 },
    { pallet_no: 2, product_code: "TN-5", jan_code: null, name: null, maker: null, qty: 2 },
  ];
  const d = diffPacking(proposed, final);
  assertEquals(d.changes.map((c) => [c.kind, c.key]), [["moved", "TN1"], ["qty", "TN2"], ["removed", "TN4"], ["added", "TN5"]]);
  assertEquals([d.same, d.pallets_proposed, d.pallets_final], [1, 3, 2]);
  assertEquals(diffText(d).includes("TN-1: パレットを移した（提案 P1×20 P2×10 → 採用 P1×30）"), true);
});

Deno.test("the prompt carries the rules, the examples and the order; the rules rewritten only when sound", () => {
  const prompt = proposePrompt({
    lines: [{ line_no: 1, product_code: "TN-1", jan_code: null, name: "ペン", maker: null, qty: 3, weight_g: 12 }],
    examples: [{ id: 1, title: "前回", order_lines: [], pallets: [{ no: 1, size: "1100", weight_kg: null }], packing_lines: [{ pallet_no: 1, product_code: "TN-1", jan_code: null, name: null, maker: null, qty: 3 }] }],
    rulesMd: "# 決まり\n- 重いものは下",
    constraints: "1パレット500kgまで",
  });
  assertEquals(["# 決まり", "### 事例: 前回", "1パレット500kgまで", "#1 / TN-1 / ペン / 数量3 / 1個12g"].every((x) => prompt.includes(x)), true);
  const old = "# 決まり\n" + "- 基本".repeat(50);
  assertEquals(nextRules(old, "壊れた答え", ["箱物は別パレット"], "提案#3").endsWith("### 提案#3\n- 箱物は別パレット\n"), true);
  assertEquals(nextRules(old, "# 新しい決まり\n" + "- 基本".repeat(60), [], "x").startsWith("# 新しい決まり"), true);
});

Deno.test("a pallet with another number but the same goods is the same pallet; how much was left as it was", () => {
  const l = (pallet_no: number, product_code: string, qty: number) => ({ pallet_no, product_code, jan_code: null, name: null, maker: null, qty });
  // The shipment had two pallets already: the AI's came after them.
  const proposed = [l(1, "TN-1", 60), l(2, "TN-2", 30), l(2, "TN-3", 10)];
  assertEquals(diffPacking(proposed, [l(3, "TN-1", 60), l(4, "TN-2", 30), l(4, "TN-3", 10)]), {
    changes: [], same: 3, pallets_proposed: 2, pallets_final: 2, kept: 1,
  });
  const d = diffPacking(proposed, [l(3, "TN-1", 60), l(3, "TN-3", 10), l(4, "TN-2", 30)]);
  assertEquals([d.changes.map((c) => [c.kind, c.key, c.proposed, c.final]), d.kept], [[["moved", "TN3", { "2": 10 }, { "1": 10 }]], 0.9]);
  // A new one, like none: the number after.
  assertEquals(samePallets(proposed, [l(9, "TN-9", 1), l(8, "TN-1", 60)]).map((x) => x.pallet_no), [3, 1]);
});

Deno.test("a finished PL by the carton, no pallets: told as what went together in a carton, not as pallets", () => {
  const t = exampleText({
    id: 1, title: "テスト_PL", note: "パレットの記載なし・2 箱", order_lines: [], pallets: [],
    packing_lines: [{ line_no: 1, product_code: "TN-1", qty: 30, note: "箱1" }, { line_no: 2, product_code: "TN-2", qty: 5, note: "箱1" }],
    // deno-lint-ignore no-explicit-any
  } as any);
  assertEquals(t.includes("同じ箱に入れた商品の組み合わせ"), true);
  assertEquals(t.includes("TN-2 / 数量5 / 箱1"), true);
});
