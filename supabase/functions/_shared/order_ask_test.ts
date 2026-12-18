import { assert, assertEquals } from "jsr:@std/assert@1";
import {
  cleanFilter,
  cleanPlan,
  compactRows,
  fallbackPlan,
  filterEmpty,
  questionTokens,
  targetsFrom,
  tokyoToday,
  widenings,
  withFilter,
} from "./order_ask.ts";

Deno.test("the question's own JANs and numbers are taken", () => {
  const t = questionTokens("ＯＤ－３４ と 4909999000014 は SH-3 で出た？ 49099990 も");
  assertEquals(t.codes, ["4909999000014", "49099990"]);
  assertEquals(t.ships, ["SH-000003"]);
  assertEquals(questionTokens("od-000034 と PC 42").orders, ["OD-000034", "PC-000042"]);
});

Deno.test("the AI's plan is made safe and keeps the question's tokens", () => {
  const p = cleanPlan({
    codes: ["BLN125-A", 4909999000021, "", null],
    words: ["ボールペン", "ボールペン"],
    suppliers: ["テスト通商"],
    from: "2026-10-31",
    to: "2026-10-01",
    date_of: "whenever",
  }, "4909999000014 のボールペン");
  assertEquals(p.codes, ["4909999000014", "BLN125-A", "4909999000021"]);
  assertEquals(p.words, ["ボールペン"]);
  assertEquals([p.from, p.to, p.date_of], ["2026-10-01", "2026-10-31", "any"]);
  assertEquals(cleanPlan({ from: "2026-02-30" }, "").from, null);
});

Deno.test("without the AI: a month, 品番 and words from the question", () => {
  const p = fallbackPlan("10月に注文した BLN125-A のエナージェルはいつ出荷？", "2026-12-16");
  assertEquals([p.from, p.to], ["2026-10-01", "2026-10-31"]);
  assert(p.codes.includes("BLN125-A"));
  assert(p.words.includes("エナージェル"), p.words.join("|"));
  // A month still to come is last year's.
  const q = fallbackPlan("2月のテスト通商", "2026-01-10");
  assertEquals([q.from, q.to], ["2025-02-01", "2025-02-28"]);
  assertEquals(fallbackPlan("2024年2月", "2026-12-16").to, "2024-02-29");
});

Deno.test("nothing found: the days, then the supplier are let go of", () => {
  const p = cleanPlan({ words: ["ABC12"], suppliers: ["テスト玩具"], from: "2026-01-01", to: "2026-01-31" }, "");
  const w = widenings(p);
  assertEquals(w.map((x) => x.label), [null, "days", "supplier", "words_as_codes"]);
  assertEquals(w[2].plan.suppliers, []);
  assertEquals(w[3].plan.codes, ["ABC12"]);
  // A supplier alone is kept: it is all there is to look for.
  assertEquals(widenings(cleanPlan({ suppliers: ["テスト通商"] }, "")).length, 1);
});

const found = {
  total: 2,
  lines: [
    {
      line_id: 1, order_id: 34, order_no: "OD-000034", order_day: "2026-10-16", case_id: 42, case_no: "PC-000042",
      supplier_name: "テスト通商", status: "confirmed", product_code: "ABC-1", jan: "4909999000014", name: "テストペン",
      wished_qty: 400, confirmed_qty: 300, delivered_qty: 300, shipped_qty: 100, steps: { inquiry: "2026-10-16" },
      bills: [{ billed: "2026-11-01", amount: 33000, paid: null }],
      ships: [{ id: 7, no: "SH-000007", status: "shipped", on: "2026-11-20", to: "天津", qty: 100 }],
    },
    { line_id: 2, order_id: null, case_id: 9, case_no: "PC-000009", supplier_name: "テスト玩具", product_code: "ABC-2" },
  ],
  orders: [{ order_id: 34, order_no: "OD-000034", order_day: "2026-10-16", suppliers: ["テスト通商"] }],
  prices: [{ supplier_name: "テスト通商", code: "ABC-1", unit_price: 110, observed_on: "2026-10-20" }],
};

Deno.test("rows for the AI carry the order, numbers, days and shipments", () => {
  const { text, refs } = compactRows(found);
  assertEquals(refs.length, 2);
  assert(text.startsWith("R1 order OD-000034 (order day 2026-10-16) supplier テスト通商"));
  assert(text.includes("wished 400 answered - confirmed 300"));
  assert(text.includes("shipments: SH-000007 shipped on 2026-11-20 to 天津 qty 100"));
  assert(text.includes("billed 2026-11-01 33000 / paid - -"));
  assert(text.includes("P1 price seen 2026-10-20 supplier テスト通商 ABC-1"));
  assertEquals(compactRows(found, 50).refs.length, 0);
});

Deno.test("where to go: the picked rows' orders, cases and shipments", () => {
  const { refs } = compactRows(found);
  const t = targetsFrom([{ ref: "R1", why: "出荷済み" }, { ref: "r2", why: "注文なし" }, { ref: "R9", why: "?" }], refs, found);
  assertEquals(t.map((x) => `${x.kind}:${x.id}`), ["order:34", "shipment:7", "case:9"]);
  assertEquals(t[0].label, "OD-000034 · テスト通商 · ABC-1 テストペン");
  assertEquals(t[0].why, "出荷済み");
  // No picks: the orders found.
  assertEquals(targetsFrom([], refs, found).map((x) => `${x.kind}:${x.id}`), ["order:34"]);
});

Deno.test("today is Japan's", () => {
  assertEquals(tokyoToday(new Date("2026-12-15T16:00:00Z")), "2026-12-16");
});

Deno.test("a filter set by hand: 品番 and 注文日 kept, never widened away (0286)", () => {
  const f = cleanFilter({ codes: "ABC-1, ABC-2\nABC-1", from: "2026-10-31", to: "2026-10-01" });
  assertEquals(f, { codes: ["ABC-1", "ABC-2"], from: "2026-10-01", to: "2026-10-31", state: "" });
  assertEquals(cleanFilter({ state: "owed" }).state, "owed");
  assertEquals(cleanFilter({ state: "nope" }).state, "");
  assertEquals(filterEmpty(cleanFilter({ state: "stock" })), false);
  assertEquals(filterEmpty(cleanFilter({ codes: "  ", from: "2026-13-01" })), true);
  const p = cleanPlan({ words: ["ぬいぐるみ"], suppliers: ["テスト通商"], from: "2026-01-01", date_of: "shipment" }, "");
  const { plan, fixed } = withFilter(p, f);
  assertEquals(plan.codes, ["ABC-1", "ABC-2"]);
  assertEquals(plan.words, []);
  assertEquals([plan.from, plan.to, plan.date_of], ["2026-10-01", "2026-10-31", "order"]);
  // Only the supplier may be let go; the days and the 品番 stay.
  const w = widenings(plan, fixed);
  assertEquals(w.map((x) => x.label), [null, "supplier"]);
  for (const x of w) assertEquals([x.plan.from, x.plan.codes.length], ["2026-10-01", 2]);
  // Only days: the question's words still look.
  const d = withFilter(p, cleanFilter({ from: "2026-10-01" }));
  assertEquals([d.plan.words, d.plan.from, d.plan.to], [["ぬいぐるみ"], "2026-10-01", null]);
});
