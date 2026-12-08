import { assertEquals } from "jsr:@std/assert";
import { diffInvoice, hsCode, invoiceDiffText, invoiceProposePrompt, tidyInvoice, tidyInvoiceProposal } from "./invoice_ai.ts";

Deno.test("an invoice read: header terms tidied, lines kept, totals left out", () => {
  const v = tidyInvoice({
    header: { currency: "usd", incoterms: "fob tokyo", origin: "japan", invoice_no: "INV-1" },
    lines: [
      { product_code: "TN-100B", description_en: "Ballpoint pen", hs_code: "HS 9608.10", qty: "6", unit_price: "$1.20", origin: "japan" },
      { description_en: "TOTAL", qty: null, amount: 7.2 },
    ],
  });
  assertEquals(v.header.currency, "USD");
  assertEquals(v.header.incoterms, "FOB TOKYO");
  assertEquals(v.lines.length, 1);
  assertEquals([v.lines[0].hs_code, v.lines[0].qty, v.lines[0].unit_price, v.lines[0].origin], ["9608.10", 6, 1.2, "JAPAN"]);
  assertEquals(hsCode("96"), null);
});

Deno.test("a proposal checked: one line per line shipped, quantities kept, amounts and weights worked out, gaps said", () => {
  const input = [
    { line_no: 1, product_code: "TN-100B", jan_code: "4909999000014", name: "テストペン", qty: 6, unit_price: 100, weight_g: 12.5, pallets: "1" },
    { line_no: 2, product_code: "TN-200", jan_code: "4909999000021", name: "テストノート", name_en: "Notebook", qty: 40, unit_price: null, weight_g: null },
  ];
  const p = tidyInvoiceProposal({
    header: { incoterms: "fob" },
    lines: [
      { line_no: 1, description_en: "Ballpoint pen", hs_code: "9608.10", origin: "japan", unit: "pcs", unit_price: 120, reason: "過去のインボイス" },
      { line_no: 2, hs_code: "4820.10" },
    ],
    warnings: ["原産国を推測しました"],
    rationale: "過去と同じ",
  }, input, { consignee: "テスト商事" });
  assertEquals(p.header.currency, "JPY");
  assertEquals(p.header.consignee, "テスト商事");
  assertEquals([p.lines[0].qty, p.lines[0].unit_price, p.lines[0].amount, p.lines[0].net_kg, p.lines[0].origin], [6, 120, 720, 0.08, "JAPAN"]);
  assertEquals(p.lines[1].description_en, "Notebook"); // the English name the system had
  assertEquals(p.lines[1].amount, null);
  assertEquals(p.warnings.includes("TN-100B: 単価を 100 → 120 にしています"), true);
  assertEquals(p.warnings.includes("TN-200: 単価がありません"), true);
  assertEquals(p.warnings.includes("TN-200: 重量が分かりません"), true);
  assertEquals(p.warnings[0], "原産国を推測しました");
});

Deno.test("what the knowledge has (from invoices taken) fills what the AI left out, and is shown to it", () => {
  const input = [{ line_no: 1, product_code: "TN-888Y", jan_code: null, name: "テストノート", qty: 2, unit_price: 80,
    name_en: "Notebook", hs_code: "4820.10", origin: "japan", weight_g: 250 }];
  const p = tidyInvoiceProposal({ lines: [{ line_no: 1, unit: "pcs" }] }, input);
  assertEquals([p.lines[0].description_en, p.lines[0].hs_code, p.lines[0].origin], ["Notebook", "4820.10", "JAPAN"]);
  const t = invoiceProposePrompt({ lines: input, given: {}, examples: [], history: [], rulesMd: "# x" });
  assertEquals(t.includes("HS(ナレッジ) 4820.10"), true);
  assertEquals(t.includes("原産(ナレッジ) japan"), true);
});

Deno.test("the differences: fields changed per product, the terms, products added and left out; empty in the file is no change", () => {
  const proposed = {
    header: { currency: "JPY", incoterms: "FOB" },
    lines: [
      { product_code: "TN-100B", jan_code: null, name: null, description_en: "Pen", hs_code: "9608.10", origin: "JAPAN", qty: 6, unit_price: 120 },
      { product_code: "TN-200", jan_code: null, name: null, description_en: "Notebook", hs_code: "4820.10", qty: 40, unit_price: 80 },
      { product_code: "TN-300", jan_code: null, name: null, description_en: "Eraser", qty: 5 },
    ],
  };
  const final = {
    header: { currency: "USD", incoterms: "fob" },
    lines: [
      { product_code: "tn-100b", jan_code: null, name: null, description_en: "Ballpoint pen", hs_code: "960810", origin: null, qty: 6, unit_price: 120 },
      { product_code: "TN-200", jan_code: null, name: null, description_en: "notebook", hs_code: "4820.10", qty: 40, unit_price: 80 },
      { product_code: "TN-400", jan_code: null, name: null, description_en: "Ruler", qty: 2 },
    ],
  };
  const d = diffInvoice(proposed, final);
  assertEquals(d.same, 1);
  assertEquals(d.changes.map((c) => [c.kind, c.label, c.field]), [
    ["header", "currency", "currency"],
    ["field", "TN-100B", "description_en"],
    ["removed", "TN-300", null],
    ["added", "TN-400", null],
  ]);
  const t = invoiceDiffText(d);
  assertEquals(t.includes("TN-100Bの英語品名: 提案「Pen」→ 採用「Ballpoint pen」"), true);
  assertEquals(t.includes("ヘッダーの通貨: 提案「JPY」→ 採用「USD」"), true);
});

Deno.test("the prompt carries the rules, what was written for the same 品番, the examples and the shipment", () => {
  const t = invoiceProposePrompt({
    lines: [{ line_no: 1, product_code: "TN-100B", jan_code: null, name: "テストペン", qty: 6 }],
    given: { ship_no: "SHP-1", destination: "テスト倉庫" },
    examples: [{ id: 3, title: "前回", header: { currency: "USD" }, invoice_lines: [] }],
    history: [{ product_code: "TN-100B", description_en: "Ballpoint pen", hs_code: "9608.10", origin: "JAPAN", unit: "PCS", unit_price: 1.2, currency: "USD", title: "前回" }],
    rulesMd: "# インボイスの決まり\n- 英語の一般名称",
    constraints: "USD建て",
  });
  for (const x of ["英語の一般名称", "TN-100B: \"Ballpoint pen\" / HS 9608.10", "### 事例: 前回", "ship_no: SHP-1", "USD建て", "#1 / TN-100B"]) {
    assertEquals(t.includes(x), true, x);
  }
});
