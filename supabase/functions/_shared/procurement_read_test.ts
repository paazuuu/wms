import { assertEquals } from "jsr:@std/assert";
import { englishPrompt, rowsToText, tidyAnswer, tidyEnglish, wishDateFromName } from "./procurement_read.ts";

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

Deno.test("a wish list of 型番 alone keeps every line", () => {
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
