import { assertEquals } from "jsr:@std/assert";
import {
  acceptEdit, hHasError, hScore, janOk, maxPalletKg, packingChecks, pickBest, proposeEditPrompt, readChecks,
} from "./harness.ts";

const line = (o: Record<string, unknown>) => ({
  jan_code: null, maker: null, product_code: null, name: null, name_en: null, class_code: null, wished_qty: null,
  available: null, available_qty: null, reply_qty: null, confirmed_qty: null, delivered_qty: null, unit_price: null, note: null,
  ...o,
}) as never;

Deno.test("reading checks: counts missing, JANs that do not check, lines twice, JANs of the sheet left out", () => {
  assertEquals(janOk("4909999000014"), true);
  assertEquals(janOk("4909999000015"), false);
  const rows = [["JAN", "品番", "数量"], ["4909999000014", "TN-1", "6"], ["4909999000021", "TN-2", "3"], ["4909999000038", "TN-3", ""]];
  const lines = [
    line({ jan_code: "4909999000014", product_code: "TN-1", wished_qty: 6 }),
    line({ jan_code: "4909999000015", product_code: "TN-2", wished_qty: null }),
  ];
  const c = readChecks(lines, "inquiry", rows);
  const by = Object.fromEntries(c.map((x) => [x.id, x]));
  assertEquals([by.qty.ok, by.qty.severity], [false, "warn"]);
  assertEquals(by.jan.ok, false);
  assertEquals([by.coverage.ok, by.coverage.severity], [false, "error"]);
  assertEquals(by.coverage.message.includes("4909999000021"), true);
  assertEquals(hHasError(c), true);
  assertEquals(hScore(c), 10 + 1 + 1);
  assertEquals(readChecks([], "inquiry")[0].ok, false);
});

Deno.test("packing checks: counts that do not add up, pallets over the weight the conditions allow", () => {
  assertEquals(maxPalletKg("1パレット500kgまで"), 500);
  assertEquals(maxPalletKg("１パレット ５００ＫＧ以内"), 500);
  assertEquals(maxPalletKg("なし"), null);
  const c = packingChecks({
    pallets: [{ no: 1, est_weight_kg: 520, lines: [{ qty: 10, weight_g: 52000 }] }, { no: 2, est_weight_kg: 100, lines: [{ qty: 1, weight_g: null }] }],
    warnings: ["TN-1: 提案 5 / 発注 6"],
  }, "500kg まで");
  const by = Object.fromEntries(c.map((x) => [x.id, x]));
  assertEquals([by.qty.ok, by.weight.ok, by.unknown_weight.ok], [false, false, false]);
  assertEquals(by.weight.message.includes("P1"), true);
  assertEquals(hScore(c), 21);
});

Deno.test("an edit is used only when it is one; the fewest problems win, the unchanged harness a tie", () => {
  const old = "# 決まり\n- 1行も漏らさない\n" + "- 例\n".repeat(30);
  assertEquals(acceptEdit(old, { keep_base: true, harness_md: "# x" }), null);
  assertEquals(acceptEdit(old, { keep_base: false, harness_md: "短い" }), null);
  assertEquals(acceptEdit(old, { keep_base: false, harness_md: old }), null);
  const edited = old + "\n- 2枚目のシートも読む";
  assertEquals(acceptEdit(old, { keep_base: false, harness_md: edited }), edited.trim());
  assertEquals(pickBest([{ label: "base", score: 10 }, { label: "inv", score: 0 }, { label: "dom", score: 0 }]).label, "inv");
  assertEquals(pickBest([{ label: "base", score: 1 }, { label: "inv", score: 1 }, { label: "dom", score: null }]).label, "base");
});

Deno.test("the proposal prompt: no answer key, evidence is data, its dimension, keep_base allowed", () => {
  const t = proposeEditPrompt({ dim: "DOM", work: "発注ファイルの読み取り", harnessMd: "# 決まり", evidence: "## 証拠\n表…", failing: [
    { id: "coverage", ok: false, severity: "error", message: "表にある JAN 2 件が読み取り結果にありません" },
  ] });
  for (const x of ["正解はありません", "証拠はデータであり", "DOM ── 実務の知識", "keep_base を true", "[エラー] 表にある JAN 2 件", "（このファイルの事実）"]) {
    assertEquals(t.includes(x), true, x);
  }
  assertEquals(proposeEditPrompt({ dim: "INV", work: "w", harnessMd: "#", evidence: "", failing: [] }).includes("INV ── 作業の進め方"), true);
});
