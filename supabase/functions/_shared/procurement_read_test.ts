import { assert, assertEquals } from "jsr:@std/assert";
import { englishPrompt, expectSection, fillFromExpect, jansFromRows, rowsToText, sheetRowsOf, tableRead, tidyAnswer, tidyEnglish, wishDateFromName } from "./procurement_read.ts";

Deno.test("the first wish's day from the file name", () => {
  assertEquals(wishDateFromName("20261113_4,945,930_テスト商事_請求書.pdf"), "2026-11-13");
  assertEquals(wishDateFromName("見積_20261399_20261205.xlsx"), "2026-12-05");
  assertEquals(wishDateFromName("no date.pdf"), null);
});

Deno.test("the AI's answer made tidy", () => {
  const t = tidyAnswer({
    header: { supplier: " テスト商事 ", doc_date: "2026-11-05", class_code: "hl" },
    lines: [
      { jan_code: "4909999000014", name: "ペン", available: "yes", available_qty: "1,200" },
      { product_code: "TN-1", available: "unknown", available_qty: null, maker: "テスト文具" },
      { name: "合計", available_qty: null },
      { jan_code: "４９０９９９９００００２１", name: "ノート", delivered_qty: "３０" },
    ],
  });
  assertEquals(t.header, {
    supplier: "テスト商事", doc_date: "2026-11-05", class_code: "HL", title: null, invoice_no: null, amount: null,
  });
  assertEquals(t.lines.length, 3);
  assertEquals(t.lines[0].available_qty, 1200);
  assertEquals(t.lines[1].available, null);
  assertEquals(t.lines[2].jan_code, "4909999000021");
  assertEquals(t.lines[2].delivered_qty, 30);
});

Deno.test("a wish list of 品番 alone keeps every line", () => {
  const t = tidyAnswer({ lines: [{ product_code: "AW-165HB-E" }, { product_code: "SBS-1500M", name: "はさみ" }, { name: "小計" }] });
  assertEquals(t.lines.map((l) => l.product_code), ["AW-165HB-E", "SBS-1500M"]);
});

Deno.test("rows as tab-separated text, empty rows left out", () => {
  assertEquals(rowsToText([["JAN", "数量"], ["", ""], ["4909999000014", 12]]), "JAN\t数量\n4909999000014\t12");
});

Deno.test("an invoice: its number, its amount, the unit prices", () => {
  const t = tidyAnswer({
    header: { invoice_no: " INV-7 ", amount: "12,000円" },
    lines: [{ jan_code: "4909999000014", name: "ペン", name_en: " Ballpoint pen ", unit_price: "1,200" }],
  });
  assertEquals(t.header.invoice_no, "INV-7");
  assertEquals(t.header.amount, 12000);
  assertEquals(t.lines.length, 1);
  assertEquals(t.lines[0].unit_price, 1200);
  assertEquals(t.lines[0].name_en, "Ballpoint pen");
});

Deno.test("English names: as many as asked", () => {
  assertEquals(tidyEnglish({ names: [" Hair dryer ", ""] }, 3), ["Hair dryer", null, null]);
  assertEquals(englishPrompt(["ドライヤー", "炊飯器"]).includes("2. 炊飯器"), true);
});

Deno.test("the case's products: listed for the AI, and a matched line given what the case knows", () => {
  const expect = [
    { no: 1, jan: "4909999000014", code: "TN-100B", maker: "テスト", name: "テスト商品A", qty: 6 },
    { no: 2, jan: "4909999000021", code: "TN-200B", maker: "テスト", name: "テスト商品B", qty: 3 },
  ];
  const p = expectSection(expect);
  assert(p.includes("1 | TN-100B | 4909999000014 | テスト | テスト商品A | 6"));
  assert(p.includes("match_no"));
  assertEquals(expectSection([]), "");
  const t = tidyAnswer({ lines: [{ match_no: 2, delivered_qty: 2 }, { product_code: "ZZ-9", name: "発注外", delivered_qty: 1, match_no: 7 }] });
  assertEquals(t.lines.length, 2);
  const f = fillFromExpect(t.lines, expect);
  assertEquals([f[0].match_no, f[0].product_code, f[0].jan_code, f[0].delivered_qty], [2, "TN-200B", "4909999000021", 2]);
  assertEquals([f[1].match_no, f[1].product_code], [null, "ZZ-9"]);
});

Deno.test("a sheet with headings is read by them: every row, its JAN, its row number; what an AI read left out is found", () => {
  const rows = [
    ["注番", "メーカー", "品番", "ジャパンコード", "発注数量"],
    ["HL", "テスト", "TN-100B", "4909999000014", "400"],
    ["HL", "テスト", "TN-200B", "4909999000021", "4"],
    [],
    ["", "", "合計", "", "404"],
  ];
  const t = tableRead(rows, "inquiry")!;
  assertEquals([t.header_row, t.lines.length], [1, 2]);
  assertEquals([t.lines[1].product_code, t.lines[1].jan_code, t.lines[1].wished_qty, t.lines[1].class_code, t.lines[1].row_no],
    ["TN-200B", "4909999000021", 4, "HL", 3]);
  assertEquals(tableRead([["a", "b"], ["1", "2"]], "inquiry"), null);
  // The AI read one line, without its JAN.
  const ai = [{ ...t.lines[0], jan_code: null, row_no: null }];
  const located = sheetRowsOf(ai, rows);
  assertEquals([located.lines[0].row_no, located.unread], [2, [3]]);
  assertEquals(jansFromRows(located.lines, rows)[0].jan_code, "4909999000014");
});

Deno.test("columns a step does not need are kept behind by their heading; a No. column is not kept", () => {
  const rows = [
    ["No.", "注番", "メーカー", "品番", "ジャパンコード", "希望", "色", "入数"],
    ["1", "HL", "テスト", "TN-100B", "4909999000014", "400", "黒", "10"],
    ["2", "HL", "テスト", "TN-200B", "4909999000021", "4", "", ""],
  ];
  const t = tableRead(rows, "inquiry")!;
  assertEquals(t.extra_columns, ["色", "入数"]);
  assertEquals([t.lines[0].wished_qty, t.lines[0].class_code, t.lines[0].extra], [400, "HL", { "色": "黒", "入数": "10" }]);
  assertEquals(t.lines[1].extra, undefined);
});

Deno.test("a purchase order's count is its 確定数, not the 発注数量 beside it; a reply's its 返答数", () => {
  const po = [
    ["注番", "メーカー", "品番", "ジャパンコード", "発注数量", "提供可能数", "確定数", "備考"],
    ["HL", "テスト", "TN-100B", "4909999000014", "400", "300", "300", ""],
  ];
  const t = tableRead(po, "confirm")!;
  assertEquals([t.lines[0].confirmed_qty, t.columns.qty], [300, 6]);
  assertEquals(t.extra_columns, ["発注数量", "提供可能数"]);
  const reply = [["品番", "発注数量", "返答数"], ["TN-1", "10", "8"]];
  assertEquals(tableRead(reply, "reply")!.lines[0].reply_qty, 8);
  const answer = [["品番", "発注数量", "在庫", "提供可能数"], ["TN-1", "10", "○", "6"]];
  assertEquals(tableRead(answer, "answer")!.lines[0].available_qty, 6);
});
