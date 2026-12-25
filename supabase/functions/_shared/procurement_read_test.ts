import { assert, assertEquals } from "jsr:@std/assert";
import {
  columnPlanPrompt, columnProfiles, contentChecks, dateOf, gtinOk, englishPrompt, expectSection, fillFromExpect, guardColumns, headerByContent, jansFromRows, rowsToText, sheetBillHeader, sheetRowsOf, splitCode, tableHeads, tableRead, tidyAnswer, tidyColumnPlan, tidyMarks, pcPrompt as pcPromptOf, tidyEnglish, wishDateFromName, pcPrompt, priceOf, priceRead, exactShare,
} from "./procurement_read.ts";
import { readChecks } from "./harness.ts";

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
    freight: null, carry_over: null, prev_amount: null, received: null, marks: [],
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
  assertEquals(englishPrompt(["青いペン"], ["Ballpoint Pen", "Eraser"]).includes("Ballpoint Pen, Eraser"), true);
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

// 0274: the columns thought over before the sheet is copied.
Deno.test("a wholesaler's own code (digits only, a JAN beside it) is not taken as the 品番; the JAN is the column that checks", () => {
  const rows = [
    ["No", "商品コード", "JANコード", "商品名", "回答数"],
    ["1", "506745", "4909999000014", "ｻﾗｻR0.5", "1000"],
    ["2", "550721", "4909999000021", "ｻﾗｻ3", "100"],
    ["3", "550722", "4909999000038", "ｻﾗｻ3", "100"],
  ];
  const heads = tableHeads(rows, "inquiry")!;
  // 商品コード is the supplier's own number: never a 品番 (0275).
  assertEquals(heads.col.code, undefined);
  const prof = columnProfiles(rows, heads.h);
  assertEquals(prof.find((p) => p.index === 1)!.digits, 1);
  assertEquals(prof.find((p) => p.index === 2)!.jan, 1);
  const g = guardColumns(heads.col, prof);
  assertEquals(g.col.code, undefined);
  assertEquals(g.col.jan, 2);
  const t = tableRead(rows, "inquiry", { h: heads.h, col: g.col })!;
  assertEquals(t.lines[1].product_code, null);
  assertEquals(t.lines[1].jan_code, "4909999000021");
  // Kept behind with the line, under its heading.
  assertEquals(t.lines[1].extra, { "商品コード": "550721" });
});

Deno.test("with a maker's 品番 column as well, that one is the 品番", () => {
  const rows = [
    ["商品コード", "メーカー品番", "JAN", "数量"],
    ["550721", "J3J2-BK", "4909999000014", "100"],
    ["550722", "J3J2-BL", "4909999000021", "100"],
  ];
  const heads = tableHeads(rows, "inquiry")!;
  const g = guardColumns(heads.col, columnProfiles(rows, heads.h));
  assertEquals(g.col.code, 1);
  assertEquals(tableRead(rows, "inquiry", { h: heads.h, col: g.col })!.lines[0].product_code, "J3J2-BK");
});

Deno.test("the AI's plan: one column for each field, a wholesaler's code not copied, the prompt shows what is in each column", () => {
  const rows = [["注番", "メーカー", "品番", "ジャパンコード", "発注数量"], ["HL", "pentel", "BLN125-C", "4909999000014", "400"]];
  const prof = columnProfiles(rows, 0);
  const prompt = columnPlanPrompt(prof, "inquiry");
  assert(prompt.includes("2（C列）「品番」 例: BLN125-C"));
  assert(prompt.includes("JANとして正しい 100%"));
  const t = tidyColumnPlan({
    columns: [
      { index: 0, field: "cls", why: "HL のような短い英字" }, { index: 2, field: "code" }, { index: 3, field: "jan" },
      { index: 4, field: "qty" }, { index: 1, field: "maker" }, { index: 2, field: "supplier_code" }, { index: 9, field: "name" },
    ],
  }, prof);
  assertEquals(t.col, { cls: 0, code: 2, jan: 3, qty: 4, maker: 1 });
  assertEquals(t.why.length, 1);
  // A sheet that maps well by its headings is left as it is.
  assertEquals(guardColumns(t.col, prof), { col: t.col, notes: [] });
});

Deno.test("a supplier's answer sheet: 品番 over 商品コード, ブランド名 the maker, 行備考 of HL/BL the 識別コード, an unheaded キャンセル the note", () => {
  const rows = [
    ["件名", "商品コード", "ブランド名", "品番", "商品名", "数量", "単位", "定価", "見積単価", "掛率", "見積金額", "行備考", "JANコード", ""],
    ["【12B】注文書", "506745", "テストメーカー", "AB12-R1-BK2", "ﾃｽﾄR0.5", "1000", "ﾎﾝ", "120", "58.8", "0.49", "58800", "HL", "4909999000014", "キャンセル"],
    ["【12B】注文書", "550721", "テストメーカー", "AB34-BK ｸﾛ", "ﾃｽﾄ3", "100", "ﾎﾝ", "400", "196", "在庫なし", "19600", "BL", "4909999000021", ""],
    ["【12B】注文書", "550722", "テストメーカー", "AB34-BL ｱｵ", "ﾃｽﾄ3", "100", "ﾎﾝ", "400", "196", "0.49", "19600", "BL", "4909999000038", ""],
  ];
  const heads = tableHeads(rows, "answer")!;
  assertEquals(heads.col.code, 3);
  const g = guardColumns(heads.col, columnProfiles(rows, heads.h));
  assertEquals([g.col.maker, g.col.code, g.col.jan, g.col.qty, g.col.price, g.col.cls, g.col.note], [2, 3, 12, 5, 8, 11, 13]);
  const t = tableRead(rows, "answer", { h: heads.h, col: g.col })!;
  const [a, b, c] = t.lines;
  assertEquals([a.product_code, a.class_code, a.note, a.available, a.available_qty], ["AB12-R1-BK2", "HL", "キャンセル", "no", 0]);
  assertEquals([b.product_code, b.extra?.["品番の後ろの語"], b.available], ["AB34-BK", "ｸﾛ", "no"]);
  assertEquals([c.product_code, c.maker, c.unit_price, c.available, c.available_qty, c.extra?.["商品コード"]], ["AB34-BL", "テストメーカー", 196, "yes", 100, "550722"]);
  assertEquals(splitCode("JJS15-FB"), ["JJS15-FB", null]);
});

Deno.test("a plan that took the wholesaler's code is put right: the 品番 column, not a 件名 repeated on each row", () => {
  const rows = [
    ["件名", "商品コード", "品番", "JANコード", "数量"],
    ["【12B】注文書", "506745", "AB12-BK", "4909999000014", "10"],
    ["【12B】注文書", "550721", "AB34-BK ｸﾛ", "4909999000021", "20"],
    ["【12B】注文書", "550722", "AB34-BL ｱｵ", "4909999000038", "30"],
  ];
  const g = guardColumns({ code: 1, jan: 3, qty: 4 }, columnProfiles(rows, 0));
  assertEquals(g.col.code, 2);
});

Deno.test("a supplier's 商品コード is never the 品番, even when it looks like one; the 識別コード is two letters under any heading", () => {
  const rows = [
    ["商品コード", "JANコード", "単位", "注文区分", "数量", "定価", "掛率"],
    ["AB-100X", "4909999000014", "PC", "QX", "10", "400", "0.49"],
    ["AB-200X", "4909999000021", "PC", "QX", "20", "400", "0.5"],
    ["AB-300X", "4909999000038", "PC", "RZ", "30", "120", ""],
  ];
  const heads = tableHeads(rows, "inquiry")!;
  const prof = columnProfiles(rows, heads.h);
  // Even if the AI took the 商品コード for the 品番, it is put right.
  const g = guardColumns({ code: 0, jan: 1, qty: 4 }, prof);
  assertEquals([g.col.code, g.col.jan, g.col.cls], [undefined, 1, 3]);
  const t = tableRead(rows, "inquiry", { h: heads.h, col: g.col })!;
  assertEquals([t.lines[0].product_code, t.lines[0].class_code, t.lines[2].class_code], [null, "QX", "RZ"]);
  assertEquals(t.lines[0].price_info, { list_price: "400", rate: "0.49", unit: "PC" });
  assertEquals(t.lines[2].price_info, { list_price: "120", unit: "PC" });
  assertEquals(t.lines[0].extra?.["商品コード"], "AB-100X");
});

Deno.test("no column is taken by its place: the same sheet with its columns in another order and other headings is read the same", () => {
  // Headings no list knows; columns shuffled. The heading row is found by
  // what is under it; the checks find the JAN, the 識別コード and the 品番 by
  // their values (the AI says the rest — here, the count, as a plan).
  const rows = [
    ["注文書 2026/11/27"],
    ["数", "バーコード番号", "区分記号", "メーカー型式", "仕入先コード"],
    ["10", "4909999000014", "QX", "AB12-BK", "506745"],
    ["20", "4909999000021", "HL", "AB34-RD", "550721"],
    ["30", "4909999000038", "QX", "CD56-BL", "550722"],
  ];
  assertEquals(tableHeads(rows, "inquiry"), null);
  const heads = headerByContent(rows)!;
  assertEquals(heads.h, 1);
  const prof = columnProfiles(rows, heads.h);
  const g = guardColumns({ qty: 0 }, prof);
  assertEquals([g.col.jan, g.col.cls, g.col.code, g.col.qty], [1, 2, 3, 0]);
  const t = tableRead(rows, "inquiry", { h: heads.h, col: g.col })!;
  assertEquals(t.lines.map((l) => [l.product_code, l.jan_code, l.class_code, l.wished_qty]), [
    ["AB12-BK", "4909999000014", "QX", 10], ["AB34-RD", "4909999000021", "HL", 20], ["CD56-BL", "4909999000038", "QX", 30],
  ]);
});

Deno.test("中身の判定: a JAN that cannot be one, one JAN on two 品番, one 品番 with two JANs", () => {
  const line = (code: string, jan: string) => ({
    jan_code: jan, maker: "M", product_code: code, name: null, name_en: null, class_code: null, wished_qty: 1, available: null,
    available_qty: null, reply_qty: null, confirmed_qty: null, delivered_qty: null, unit_price: null, note: null,
  });
  assert(gtinOk("4909999000014"));
  assert(!gtinOk("4909999000015"));
  assert(gtinOk("49123456"));
  const { lines, notes, flagged } = contentChecks([
    line("ZZ-1", "4909999000014"), // right
    line("ZZ-2", "4909999000015"), // a digit miscopied
    line("ZZ-3", "490999900002"), // a digit left out
    line("ZZ-4", "4909999000038"),
    line("ZZ-5", "4909999000038"), // the same JAN as ZZ-4
    line("ZZ-6", "4909999000045"),
    line("ZZ-6", "4909999000021"), // ZZ-6 again, another JAN
  ]);
  assertEquals(lines[0].content, undefined);
  assert(lines[1].content![0].includes("チェック桁"));
  assert(lines[2].content![0].includes("12 桁"));
  assert(lines[3].content![0].includes("ZZ-5"));
  assert(lines[4].content![0].includes("ZZ-4"));
  assert(lines[5].content![0].includes("4909999000021"));
  assertEquals(flagged, 6);
  assertEquals(notes.length, 4);
});

Deno.test("注文日 on a delivery note (0293): a column of it, or a row of a date alone over the rows", () => {
  const byColumn = tableRead([
    ["品番", "JAN", "納品数", "注文日"],
    ["ABC-1", "4909999000014", "10", "2026/10/01"],
    ["ABC-2", "4909999000021", "5", "46296"],
  ], "delivery")!;
  assertEquals(byColumn.lines.map((l) => [l.product_code, l.delivered_qty, l.order_date]), [
    ["ABC-1", 10, "2026-10-01"],
    ["ABC-2", 5, "2026-10-01"], // an Excel day number
  ]);
  const byLabel = tableRead([
    ["品番", "数量"],
    ["【2026年10月1日 ご注文分】"],
    ["ABC-1", "10"],
    ["ABC-2", "5"],
    ["2026-10-10", "注文分"],
    ["ABC-1", "6"],
    ["合計", "21"],
  ], "delivery")!;
  assertEquals(byLabel.lines.map((l) => [l.product_code, l.delivered_qty, l.order_date]), [
    ["ABC-1", 10, "2026-10-01"],
    ["ABC-2", 5, "2026-10-01"],
    ["ABC-1", 6, "2026-10-10"],
  ]);
  // No date anywhere: none given.
  const none = tableRead([["品番", "数量"], ["ABC-1", "3"]], "delivery")!;
  assertEquals(none.lines[0].order_date, undefined);
});

Deno.test("a day read from what is written, a wrong one not", () => {
  assertEquals(dateOf("2026/10/1"), "2026-10-01");
  assertEquals(dateOf("ご注文日：2026年10月01日"), "2026-10-01");
  assertEquals(dateOf("2026/02/30"), null);
  assertEquals(dateOf("46296"), null); // a number is a day only in a 注文日 column
  assertEquals(dateOf("46296", true), "2026-10-01");
  assertEquals(tidyAnswer({ lines: [{ product_code: "ABC-1", delivered_qty: 3, order_date: "2026/10/10" }] }).lines[0].order_date, "2026-10-10");
});

// 0295: what real bills showed.
Deno.test("a bill read: a missing unit price from the line's amount, a free line at 0, the 識別コード before a number, carriage and what was owed before", () => {
  const t = tidyAnswer({
    header: { amount: "2,161,954", freight: "15,000", carry_over: null, doc_date: "2026-11-20" },
    lines: [
      { jan_code: "4909999000014", name: "テスト車 1", confirmed_qty: 216, amount: "69,984", pack_qty: 36 },
      { product_code: "TN-100B", confirmed_qty: 15, unit_price: null, amount: 0, note: "サービス" },
      { product_code: "TN-200B", confirmed_qty: 10, unit_price: 220.5, class_code: "BL 75", order_date: "2026-09-29" },
      { product_code: "TN-300B", confirmed_qty: 5, class_code: "10E" },
    ],
  });
  assertEquals([t.header.amount, t.header.freight, t.header.carry_over], [2161954, 15000, null]);
  assertEquals([t.lines[0].unit_price, t.lines[0].amount, t.lines[0].pack_qty], [324, 69984, 36]);
  assertEquals(t.lines[1].unit_price, 0);
  assertEquals([t.lines[2].unit_price, t.lines[2].class_code, t.lines[2].order_date], [220.5, "BL", "2026-09-29"]);
  assertEquals(t.lines[3].class_code, null);
  assertEquals([priceOf(null, 1000, 3), priceOf(50, 1000, 3), priceOf(null, null, 3), priceOf(null, 500, 0)], [null, 50, null, null]);
});

Deno.test("a bill sheet with 金額 and no 単価, 個数 beside the cases, 入数: the price worked out, the count in pieces", () => {
  const rows = [
    ["シリーズ", "商品コード", "商品名称", "入数", "上代", "希望数量（CT）", "個数", "金額", "納品予定"],
    ["テスト", "4909999000014", "テスト車 1", "36", "540", "6", "216", "69984", "2026/11/25"],
    ["テスト", "4909999000021", "テスト車 2", "24", "1000", "1", "24", "14400", "後日回答"],
    ["", "", "", "", "", "7", "", "", ""],
    ["商品代金税込み合計金額￥92,222"],
  ];
  const plan = guardColumns({ name: 2, qty: 6, amount: 7, pack: 3 }, columnProfiles(rows, 0));
  const t = tableRead(rows, "invoice", { h: 0, col: plan.col })!;
  assertEquals(t.lines.length, 2);
  assertEquals(t.lines.map((l) => [l.jan_code, l.confirmed_qty, l.unit_price, l.pack_qty, l.order_date ?? null]), [
    ["4909999000014", 216, 324, 36, null],
    ["4909999000021", 24, 600, 24, null],
  ]);
  // A bill with 品番・数量・金額 headings is read without the AI.
  const plain = [["品番", "数量", "金額"], ["TN-1", "10", "1000"]];
  assertEquals(tableRead(plain, "invoice")!.lines[0].unit_price, 100);
  // An order sheet's 金額 is not a price.
  assertEquals(tableRead([["品番", "希望数", "金額"], ["TN-1", "10", "1000"]], "inquiry")!.lines[0].unit_price, null);
});

Deno.test("what the AI is told of a bill: the 注文日 and the days that are not it, the price and not the list price, the transfer", () => {
  const p = pcPrompt("invoice", "x.pdf");
  for (const w of ["月日", "20261020 BL", "伝票日付", "納品予定日", "定価", "上代", "サービス", "pack_qty", "注番 10E", "振込金額", "繰越", "運賃"]) {
    assertEquals(p.includes(w), true, w);
  }
  assertEquals(pcPrompt("delivery", "x.pdf").includes("伝票日付"), true);
});

Deno.test("a unit price is never rounded: as written, or 金額 ÷ 数量 only when it comes out exactly", () => {
  // As written, every decimal kept.
  assertEquals(priceRead(12.345, null, 10), { price: 12.345 });
  assertEquals(priceRead(58.8, 11760, 200), { price: 58.8 });
  assertEquals(priceRead(466.4, 9328, 20), { price: 466.4 });
  // Read rounded (or cut) where the 金額 says otherwise: set back, and what was read kept.
  assertEquals(priceRead(59, 11760, 200), { price: 58.8, read: 59 });
  assertEquals(priceRead(74, 29400, 400), { price: 73.5, read: 74 });
  assertEquals(priceRead(610, 18285, 30), { price: 609.5, read: 610 });
  assertEquals(priceRead(58, 11760, 200), { price: 58.8, read: 58 });
  assertEquals(priceRead(39, 156800, 4000), { price: 39.2, read: 39 });
  // A 金額 read wrong (ten times) leaves the price as written.
  assertEquals(priceRead(50, 200000, 400), { price: 50 });
  // The supplier rounded the 金額, not the price: the price stays.
  assertEquals(priceRead(33.3, 100, 3), { price: 33.3 });
  assertEquals(priceRead(2.5, 6, 2), { price: 2.5 });
  // No 単価: 金額 ÷ 数量 when exact; none made up when it never ends.
  assertEquals([exactShare(69984, 216), exactShare(1000, 3), exactShare(10, 8), exactShare(1, 0)], [324, null, 1.25, null]);
  assertEquals(priceRead(null, 1000, 3), { price: null });
  assertEquals(priceRead(null, 0, 3), { price: 0 });
  // The AI is told so.
  assert(pcPrompt("invoice", "x.pdf").includes("絶対に丸めない"));
});

Deno.test("a price read rounded is set back on the line and said there, apart from the JAN checks", () => {
  const t = tidyAnswer({
    lines: [
      { product_code: "TS-1", jan_code: "4909999000014", confirmed_qty: 200, unit_price: 59, amount: 11760 },
      { product_code: "TS-2", jan_code: "4909999000021", confirmed_qty: 30, unit_price: 609.5, amount: 18285 },
    ],
  });
  assertEquals([t.lines[0].unit_price, t.lines[0].price_read, t.lines[1].unit_price, t.lines[1].price_read], [58.8, 59, 609.5, undefined]);
  assert(t.lines[0].content![0].includes("58.8") && t.lines[0].content![0].includes("59"));
  const c = contentChecks(t.lines);
  assertEquals([c.flagged, c.notes.length, c.lines[0].content!.length], [0, 0, 1]);
});

// 0298: a bill paid twice — what the 資料 shows.
Deno.test("a bill's 前月御請求額, 御入金額 and a minus amount; where each thing is written, as boxes", () => {
  const t = tidyAnswer({
    header: {
      amount: "−2,297,295", carry_over: "▲2,297,295", prev_amount: "3,411,683", received: "5,708,978",
      marks: [
        { field: "amount", page: 1, box: [232, 818, 296, 932], value: -2297295 },
        { field: "received", box: [295, 285, 235, 168] },
        { field: "payment", page: 1, box: [371, 45, 390, 945], value: "3,411,683" },
        { field: "logo", page: 1, box: [10, 10, 50, 50] },
        { field: "doc_date", page: 1, box: [100, 100, 100, 300] },
        { field: "tax", page: 2, box: [1, 2, 3] },
      ],
    },
    lines: [],
  });
  assertEquals([t.header.amount, t.header.carry_over, t.header.prev_amount, t.header.received], [-2297295, -2297295, 3411683, 5708978]);
  assertEquals(t.header.marks, [
    { field: "amount", page: 1, box: [818, 232, 932, 296], value: -2297295 },
    { field: "received", page: 1, box: [168, 235, 285, 295], value: null },
    { field: "payment", page: 1, box: [45, 371, 945, 390], value: 3411683 },
  ]);
  assertEquals(tidyMarks(null), []);
  assertEquals(tidyMarks([{ field: "status", page: "2", box: [-5, 100, 1200, 950] }]), [{ field: "status", page: 2, box: [100, 0, 950, 1000], value: null }]);
  const words = pcPromptOf("invoice", "請求書.pdf");
  assert(words.includes("header.marks"));
  assert(words.includes("御入金額"));
  assert(words.includes("手書き"));
});

Deno.test("tidyMarks keeps what a row's 備考 and a handwritten note say (0302)", () => {
  assertEquals(
    tidyMarks([
      { field: "payment", page: 1, box: [380, 700, 395, 945], value: "2,297,295", note: " 11月2日入金分 " },
      { field: "memo", page: 1, box: [368, 850, 400, 945], value: 2297295, note: "11月2日入金分" },
      { field: "memo", page: 1, box: [368, 850, 400, 945], note: "null" },
    ]),
    [
      { field: "payment", page: 1, box: [700, 380, 945, 395], value: 2297295, note: "11月2日入金分" },
      { field: "memo", page: 1, box: [850, 368, 945, 400], value: 2297295, note: "11月2日入金分" },
      { field: "memo", page: 1, box: [850, 368, 945, 400], value: null },
    ],
  );
});

Deno.test("a bill as a sheet: its number, day and the amount asked, by its labels (0315)", () => {
  const head = ["納品日", "納品書番号", "品番", "商品名", "数量", "単価", "金額"];
  const rows: unknown[][] = [
    [null, null, null, "請求書"],
    ["請求書番号", "TEST-R-201"],
    ["請求日", "2026-12-10"],
    ["支払期限", "2026-12-31"],
    ["請求元", "テスト玩具"],
    ["注文NO", "TEST-002"],
    head,
    ["2026-12-09", "TN-201", "TST-CAR-001", "テストミニカー 001", 144, 340, 48960],
    ["2026-12-09", "TN-201", "TST-CAR-003", "テストミニカー 003", 60, 945, 56700],
    [null, null, null, "小計（税抜）", null, null, 105660],
    [null, null, null, "消費税（10%）", null, null, 10566],
    [null, null, null, "ご請求額（税込）", null, null, 116226],
  ];
  const h = sheetBillHeader(rows, 6, [2]);
  assertEquals([h.invoice_no, h.doc_date, h.supplier, h.amount], ["TEST-R-201", "2026-12-10", "テスト玩具", 116226]);

  // Labels over their values, what was owed before apart from what is asked;
  // the count beside a total is not the amount.
  const box: unknown[][] = [
    ["請求書番号：R-9", null, null, null],
    ["前月御請求額", "御入金額", "繰越金額", "今回御請求額"],
    ["10,000", "8,000", "2,000", "¥5,300"],
    ["品番", "数量", "単価", "合計"],
    ["AB-1", 3, 1000, 3000],
    ["合計", 3, null, 3000],
  ];
  const b = sheetBillHeader(box, 3, [0]);
  assertEquals([b.invoice_no, b.amount, b.prev_amount, b.received, b.carry_over], ["R-9", 5300, 10000, 8000, 2000]);
  // Only a 合計: that one; no label: nothing.
  assertEquals(sheetBillHeader(box.slice(3), 0, [0]).amount, 3000);
  assertEquals(sheetBillHeader(box.slice(3, 5), 0, [0]).amount, null);
});

Deno.test("a wholesaler's list of sales as a delivery note: 売上数・売上単価・注文NO read by the headings alone", () => {
  const rows = [
    ["売上日", "売上NO", "メーカー名", "商品", "商品名1", "JANコード", "売上数", "上代単価", "売上単価", "売上金額", "注文NO", "明細備考1"],
    ["2026/11/20", "1", "テスト文具", "002---ABC-1", "テストペン", "4909999000014", "1000", "120", "58.8", "58800", "20261109", "TA"],
    ["2026/11/20", "1", "テスト文具", "002---ABC-1", "テストペン", "4909999000014", "1000", "120", "58.8", "58800", "20261116", "TB"],
    ["2026/11/20", "2", "テスト文具", "003---ABC-2", "テスト替芯", "4909999000021", "200", "80", "39.2", "7840", "TB", ""],
    ["2026/11/20", "2", "テスト文具", "003---ABC-3", "テスト替芯", "4909999000038", "100", "80", "39.2", "3920", "20261116", "TB"],
    ["2026/11/20", "2", "テスト文具", "003---ABC-4", "テスト替芯", "4909999000045", "100", "80", "39.2", "3920", "20261116", "TB"],
  ];
  const heads = tableHeads(rows, "delivery")!;
  const g = guardColumns(heads.col, columnProfiles(rows, heads.h));
  const t = tableRead(rows, "delivery", { h: heads.h, col: g.col })!;
  assertEquals(t.lines.slice(0, 3).map((l) => [l.product_code, l.name, l.delivered_qty, l.unit_price, l.order_date, l.class_code, l.price_info?.list_price]), [
    ["ABC-1", "テストペン", 1000, 58.8, "2026-11-09", "TA", "120"],
    ["ABC-1", "テストペン", 1000, 58.8, "2026-11-16", "TB", "120"], // the same product of two orders
    ["ABC-2", "テスト替芯", 200, 39.2, undefined, "TB", "80"], // 注文NO holding the 識別コード
  ]);
  assertEquals(readChecks(t.lines, "delivery", rows).find((c) => c.id === "dup")!.ok, true);
});

Deno.test("an answer's 定価 and 原価率 kept as written, never taken for the 単価", () => {
  const l = tidyAnswer({ lines: [{ match_no: 1, available: "yes", list_price: 80, rate: "49%" }, { match_no: 2, available: "no", available_qty: 0 }] }).lines;
  assertEquals([l[0].price_info, l[0].unit_price], [{ list_price: "80", rate: "49%" }, null]);
  assertEquals([l[1].available, l[1].price_info], ["no", undefined]);
});
