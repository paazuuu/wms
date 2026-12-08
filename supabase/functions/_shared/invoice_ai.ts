// インボイスのAI提案 (0249), the pure parts: an invoice read into its header
// and lines; what the AI is told to propose an invoice for a shipment (the
// examples most like it, what was written for the same 品番 before, the
// rules learned so far) and its answer checked against what is shipped (the
// quantities kept, amounts and weights worked out, what is missing said);
// the differences between the proposal and what a person took; and what the
// AI is told to weigh them and rewrite the rules.
import { codeKey } from "./packing_ai.ts";

export type IHeader = {
  invoice_no?: string | null;
  invoice_date?: string | null;
  currency?: string | null;
  incoterms?: string | null;
  payment_terms?: string | null;
  origin?: string | null;
  shipper?: string | null;
  consignee?: string | null;
  marks?: string | null;
  remarks?: string | null;
};
export const HEADER_KEYS = [
  "invoice_no", "invoice_date", "currency", "incoterms", "payment_terms", "origin", "shipper", "consignee", "marks", "remarks",
] as const;

export type ILine = {
  line_no?: number | null;
  product_code: string | null;
  jan_code: string | null;
  name: string | null;
  maker?: string | null;
  /** The English name the system has (pc_lines.name_en). */
  name_en?: string | null;
  description_en?: string | null;
  hs_code?: string | null;
  origin?: string | null;
  qty: number | null;
  unit?: string | null;
  unit_price?: number | null;
  amount?: number | null;
  weight_g?: number | null;
  net_kg?: number | null;
  pallets?: string | null;
  class_code?: string | null;
  reason?: string | null;
};
export type Invoice = { header: IHeader; lines: ILine[] };
export type InvoiceProposal = Invoice & { rationale: string; warnings: string[] };

const str = { type: "string", nullable: true };
const num = { type: "number", nullable: true };

function s(v: unknown): string | null {
  if (v === null || v === undefined) return null;
  const t = String(v).replace(/　/g, " ").trim();
  return t === "" || t.toLowerCase() === "null" ? null : t;
}
function n(v: unknown): number | null {
  if (typeof v === "number") return Number.isFinite(v) ? v : null;
  const t = s(v);
  if (!t) return null;
  const c = t.normalize("NFKC").replace(/[,\s¥$€円]|kg|pcs|個|本|箱/gi, "");
  return /^-?\d+(\.\d+)?$/.test(c) ? Number(c) : null;
}
function jan(v: unknown): string | null {
  const d = (s(v) ?? "").normalize("NFKC").replace(/[^0-9]/g, "");
  return d.length >= 8 && d.length <= 14 ? d : null;
}
/** An HS code as written (digits and dots), when it is one: 4 to 10 digits. */
export function hsCode(v: unknown): string | null {
  const t = (s(v) ?? "").normalize("NFKC").replace(/[^0-9.]/g, "").replace(/^\.+|\.+$/g, "");
  const d = t.replace(/\./g, "");
  return d.length >= 4 && d.length <= 10 ? t : null;
}
const round = (v: number, k = 2) => Math.round(v * 10 ** k) / 10 ** k;

function header(raw: unknown): IHeader {
  const h = (raw && typeof raw === "object" ? raw : {}) as Record<string, unknown>;
  const out: IHeader = {};
  for (const k of HEADER_KEYS) out[k] = s(h[k]);
  if (out.currency) out.currency = out.currency.toUpperCase().slice(0, 8);
  if (out.incoterms) out.incoterms = out.incoterms.toUpperCase().slice(0, 40);
  if (out.origin) out.origin = out.origin.toUpperCase();
  return out;
}

const HEADER_SCHEMA = {
  type: "object",
  properties: Object.fromEntries(HEADER_KEYS.map((k) => [k, str])),
};

/** What an invoice is read into. */
export const INVOICE_SCHEMA = {
  type: "object",
  properties: {
    header: HEADER_SCHEMA,
    lines: {
      type: "array",
      items: {
        type: "object",
        properties: {
          product_code: str, jan_code: str, name: str, maker: str, description_en: str, hs_code: str, origin: str,
          qty: num, unit: str, unit_price: num, amount: num, net_kg: num, pallets: str,
        },
      },
    },
  },
  required: ["lines"],
};

export function readInvoicePrompt(fileName: string): string {
  return "添付の書類（または表）は輸出・配送用のインボイス（INVOICE）です。\n" +
    `ファイル名: ${fileName}\n` +
    "header には invoice_no（インボイス番号）、invoice_date（日付 YYYY-MM-DD）、currency（通貨 JPY・USD など）、incoterms（FOB・CIF・EXW など）、" +
    "payment_terms（支払条件）、origin（全体の原産国）、shipper（荷送人）、consignee（荷受人）、marks（荷印）、remarks（備考）。\n" +
    "lines は商品ごとに: product_code（品番）、jan_code（JAN）、name（日本語の品名があれば）、maker、description_en（英語の品名・Description）、" +
    "hs_code（HSコード）、origin（原産国）、qty（数量）、unit（単位 PCS・SET など）、unit_price（単価）、amount（金額）、net_kg（正味重量 kg）、pallets（パレット番号）。\n" +
    "小計・合計・見出しの行は lines に入れない。書かれていない項目は null。1行も漏らさないこと。";
}

function lineFrom(r: Record<string, unknown>): ILine {
  return {
    line_no: n(r.line_no),
    product_code: s(r.product_code),
    jan_code: jan(r.jan_code),
    name: s(r.name),
    maker: s(r.maker),
    description_en: s(r.description_en),
    hs_code: hsCode(r.hs_code),
    origin: s(r.origin)?.toUpperCase() ?? null,
    qty: n(r.qty),
    unit: s(r.unit)?.toUpperCase() ?? null,
    unit_price: n(r.unit_price),
    amount: n(r.amount),
    net_kg: n(r.net_kg),
    pallets: s(r.pallets),
  };
}

export function tidyInvoice(raw: Record<string, unknown>): Invoice {
  const lines: ILine[] = [];
  for (const r of (Array.isArray(raw.lines) ? raw.lines : []) as Record<string, unknown>[]) {
    const l = lineFrom(r);
    if ((l.product_code || l.jan_code || l.description_en || l.name) && l.qty !== null) lines.push({ ...l, line_no: lines.length + 1 });
  }
  return { header: header(raw.header), lines };
}

/** What the AI answers a proposal in. */
export const INVOICE_PROPOSAL_SCHEMA = {
  type: "object",
  properties: {
    header: HEADER_SCHEMA,
    lines: {
      type: "array",
      items: {
        type: "object",
        properties: { line_no: num, description_en: str, hs_code: str, origin: str, unit: str, unit_price: num, reason: str },
      },
    },
    warnings: { type: "array", items: { type: "string" } },
    rationale: str,
  },
  required: ["lines"],
};

export type IExample = { id: number; title: string; note?: string | null; header: IHeader; invoice_lines: ILine[] };
export type IHistory = {
  product_code: string | null;
  description_en: string | null;
  hs_code: string | null;
  origin: string | null;
  unit: string | null;
  unit_price: number | null;
  currency: string | null;
  title: string | null;
};

function inputText(l: ILine): string {
  return [
    `#${l.line_no}`, l.product_code, l.jan_code, l.name, l.maker,
    l.name_en ? `英語名(登録済み) ${l.name_en}` : null,
    l.hs_code ? `HS(ナレッジ) ${l.hs_code}` : null,
    l.origin ? `原産(ナレッジ) ${l.origin}` : null,
    l.qty != null ? `数量${l.qty}` : null,
    l.unit_price != null ? `単価${l.unit_price}` : null,
    l.weight_g != null ? `1個${l.weight_g}g` : null,
    l.pallets ? `パレット${l.pallets}` : null,
    l.class_code ? `識別${l.class_code}` : null,
  ].filter((v) => v !== null && v !== undefined && v !== "").join(" / ");
}

function invoiceLineText(l: ILine): string {
  return [
    l.product_code, l.jan_code, l.name, l.description_en ? `"${l.description_en}"` : null,
    l.hs_code ? `HS ${l.hs_code}` : null, l.origin ? `原産 ${l.origin}` : null,
    l.qty != null ? `${l.qty}${l.unit ? ` ${l.unit}` : ""}` : null,
    l.unit_price != null ? `@${l.unit_price}` : null,
  ].filter((v) => v !== null && v !== undefined && v !== "").join(" / ");
}

function headerText(h: IHeader): string {
  return HEADER_KEYS.filter((k) => h[k]).map((k) => `${k}: ${h[k]}`).join(", ") || "（なし）";
}

export function invoiceExampleText(e: IExample, max = 40): string {
  return `### 事例: ${e.title}${e.note ? `（${e.note}）` : ""}\nヘッダー: ${headerText(e.header ?? {})}\n` +
    (e.invoice_lines ?? []).slice(0, max).map(invoiceLineText).join("\n");
}

/** What the AI is told to propose an invoice for [lines]. */
export function invoiceProposePrompt(p: {
  lines: ILine[];
  given: Record<string, unknown>;
  examples: IExample[];
  history: IHistory[];
  rulesMd: string;
  constraints?: string | null;
}): string {
  const given = Object.entries(p.given).filter(([, v]) => v !== null && v !== undefined && v !== "")
    .map(([k, v]) => `${k}: ${v}`).join(", ");
  return [
    "あなたは輸出・配送書類の担当のアシスタントです。次の出庫（パッキングリスト）の商品について、インボイスを提案してください。",
    "",
    "## 当社のインボイスの決まり（必ず守る。人が直した結果から学んだことも含む）",
    p.rulesMd.trim(),
    "",
    p.constraints?.trim() ? `## 今回の条件\n${p.constraints.trim()}\n` : null,
    "## 同じ品番で過去のインボイスに書いたこと（あれば基本的にこれに合わせる）",
    p.history.length
      ? p.history.map((h) =>
        `- ${h.product_code}: "${h.description_en ?? ""}" / HS ${h.hs_code ?? "?"} / 原産 ${h.origin ?? "?"} / ${h.unit ?? ""}` +
        `${h.unit_price != null ? ` / 単価 ${h.unit_price} ${h.currency ?? ""}` : ""}（${h.title ?? ""}）`).join("\n")
      : "（なし）",
    "",
    "## 参考: 過去の似たインボイス",
    p.examples.length ? p.examples.map((e) => invoiceExampleText(e)).join("\n\n") : "（まだ事例はありません。決まりに沿って考えてください）",
    "",
    `## 今回の出庫${given ? `（${given}）` : ""}（#の番号は line_no）`,
    "（「英語名(登録済み)」「HS(ナレッジ)」「原産(ナレッジ)」は商品ナレッジにあるもの＝人が確認・採用したもの。基本はこれに合わせる）",
    p.lines.map(inputText).join("\n"),
    "",
    "## 答え方",
    "- header: currency・incoterms・payment_terms・origin・shipper・consignee・marks・remarks を、決まりと事例から分かる範囲で。分からないものは null。",
    "- lines: 今回の出庫の各行（line_no）に1つずつ。description_en（英語の一般名称）、hs_code、origin（原産国、英大文字）、unit（PCS など）、" +
      "unit_price（単価。入力に単価があれば基本はそれ）、reason（何を根拠にしたか短く。例: 過去のインボイス、決まり、推測）。",
    "- 数量は変えない（こちらで出庫の数量を使います）。",
    "- warnings: 人に確認してほしいこと（推測した HS コード、原産国が不明、単価がない など）。",
    "- rationale: 全体の考え方（何を参考にしたか、どの決まりを使ったか）を日本語で短く。",
  ].filter((l) => l !== null).join("\n");
}

/** The AI's proposal made tidy and checked: one line for each line shipped,
 * the quantities as shipped, amounts and net weights worked out, and what is
 * missing said. */
export function tidyInvoiceProposal(raw: Record<string, unknown>, input: ILine[], fallback: IHeader = {}): InvoiceProposal {
  const got = (Array.isArray(raw.lines) ? raw.lines : []) as Record<string, unknown>[];
  const h = header(raw.header);
  for (const k of HEADER_KEYS) h[k] ??= fallback[k] ?? null;
  h.currency ??= "JPY";
  const warnings = (Array.isArray(raw.warnings) ? raw.warnings : []).map((x) => String(x).trim()).filter(Boolean).slice(0, 30);
  const lines: ILine[] = input.map((x, i) => {
    const r = got.find((g) => n(g.line_no) === x.line_no) ?? got[i] ?? {};
    const price = n(r.unit_price) ?? x.unit_price ?? null;
    const label = x.product_code ?? x.name ?? `#${x.line_no}`;
    const line: ILine = {
      line_no: x.line_no,
      product_code: x.product_code,
      jan_code: x.jan_code,
      name: x.name,
      maker: x.maker ?? null,
      description_en: s(r.description_en) ?? x.name_en ?? null,
      hs_code: hsCode(r.hs_code) ?? hsCode(x.hs_code),
      origin: s(r.origin)?.toUpperCase() ?? s(x.origin)?.toUpperCase() ?? h.origin ?? null,
      qty: x.qty,
      unit: s(r.unit)?.toUpperCase() ?? "PCS",
      unit_price: price,
      amount: price != null && x.qty != null ? round(price * x.qty) : null,
      net_kg: x.weight_g != null && x.qty != null ? round(x.weight_g * x.qty / 1000) : null,
      pallets: x.pallets ?? null,
      class_code: x.class_code ?? null,
      reason: s(r.reason),
    };
    if (!line.description_en) warnings.push(`${label}: 英語品名がありません`);
    if (!line.hs_code) warnings.push(`${label}: HSコードがありません`);
    if (line.unit_price == null) warnings.push(`${label}: 単価がありません`);
    else if (x.unit_price != null && line.unit_price !== x.unit_price) {
      warnings.push(`${label}: 単価を ${x.unit_price} → ${line.unit_price} にしています`);
    }
    if (line.net_kg == null) warnings.push(`${label}: 重量が分かりません`);
    return line;
  });
  return { header: h, lines, rationale: s(raw.rationale) ?? "", warnings: [...new Set(warnings)] };
}

export const INVOICE_FIELDS = ["description_en", "hs_code", "origin", "unit", "unit_price", "qty"] as const;
type Field = typeof INVOICE_FIELDS[number];

export type IChange = {
  /** field (a field of a line changed), header, added, removed. */
  kind: "field" | "header" | "added" | "removed";
  key: string;
  label: string;
  field: string | null;
  proposed: string | null;
  final: string | null;
};
export type IDiff = { changes: IChange[]; same: number; lines_proposed: number; lines_final: number };

function keyOf(l: ILine): string {
  return codeKey(l.product_code) || l.jan_code || (l.description_en ?? l.name ?? "").trim().toUpperCase() || `#${l.line_no ?? "?"}`;
}

function shown(f: Field | string, v: unknown): string | null {
  if (v === null || v === undefined || v === "") return null;
  if (f === "unit_price" || f === "qty") return n(v) == null ? String(v) : String(n(v));
  if (f === "hs_code") return String(v).replace(/[^0-9]/g, "");
  return String(v).trim().replace(/\s+/g, " ").toUpperCase();
}

/** The differences between what was proposed and what a person took: per
 * product, each field changed; products added or left out; the header's
 * terms changed. */
export function diffInvoice(proposed: Invoice, final: Invoice): IDiff {
  const changes: IChange[] = [];
  for (const k of HEADER_KEYS) {
    if (k === "invoice_no" || k === "invoice_date") continue;
    const a = shown(k, proposed.header?.[k]), b = shown(k, final.header?.[k]);
    if (b !== null && a !== b) {
      changes.push({ kind: "header", key: k, label: k, field: k, proposed: proposed.header?.[k] ?? null, final: final.header?.[k] ?? null });
    }
  }
  const fm = new Map<string, ILine>();
  for (const l of final.lines) if (!fm.has(keyOf(l))) fm.set(keyOf(l), l);
  const seen = new Set<string>();
  let same = 0;
  for (const p of proposed.lines) {
    const k = keyOf(p);
    seen.add(k);
    const f = fm.get(k);
    const label = p.product_code ?? p.description_en ?? p.name ?? k;
    if (!f) {
      changes.push({ kind: "removed", key: k, label, field: null, proposed: p.description_en ?? null, final: null });
      continue;
    }
    let changed = false;
    for (const fld of INVOICE_FIELDS) {
      const a = shown(fld, p[fld]), b = shown(fld, f[fld]);
      // What the person's file left empty is not a change of mind.
      if (b !== null && a !== b) {
        changed = true;
        changes.push({
          kind: "field", key: k, label, field: fld,
          proposed: p[fld] == null ? null : String(p[fld]), final: f[fld] == null ? null : String(f[fld]),
        });
      }
    }
    if (!changed) same++;
  }
  for (const [k, f] of fm) {
    if (!seen.has(k)) {
      changes.push({ kind: "added", key: k, label: f.product_code ?? f.description_en ?? k, field: null, proposed: null, final: f.description_en ?? null });
    }
  }
  return { changes, same, lines_proposed: proposed.lines.length, lines_final: final.lines.length };
}

const FIELD_WORD: Record<string, string> = {
  description_en: "英語品名", hs_code: "HSコード", origin: "原産国", unit: "単位", unit_price: "単価", qty: "数量",
  currency: "通貨", incoterms: "貿易条件", payment_terms: "支払条件", shipper: "荷送人", consignee: "荷受人", marks: "荷印",
  remarks: "備考",
};

export function invoiceDiffText(d: IDiff): string {
  const word = { added: "人が足した", removed: "人が外した" };
  return [
    `行数: 提案 ${d.lines_proposed} → 採用 ${d.lines_final}、変更なしの商品: ${d.same}`,
    ...d.changes.map((c) =>
      c.kind === "field" || c.kind === "header"
        ? `- ${c.kind === "header" ? "ヘッダー" : c.label}の${FIELD_WORD[c.field ?? ""] ?? c.field}: 提案「${c.proposed ?? "なし"}」→ 採用「${c.final ?? "なし"}」`
        : `- ${c.label}: ${word[c.kind]}`
    ),
  ].join("\n");
}

/** What the AI is told to weigh a person's changes and rewrite the rules. */
export function invoiceReviewPrompt(p: { diff: IDiff; rulesMd: string; rationale?: string | null; final: Invoice }): string {
  return [
    "あなたは輸出・配送書類の担当のアシスタントです。あなたが提案したインボイスを、人が直して採用しました。",
    "違いを吟味し、なぜ人がそう直したのかを考え、今後の提案に生かせる決まりとして文書を書き直してください。",
    "",
    "## 今の決まり（Markdown）",
    p.rulesMd.trim(),
    "",
    p.rationale ? `## あなたが提案したときの考え方\n${p.rationale}\n` : null,
    "## 提案と採用の違い",
    invoiceDiffText(p.diff),
    "",
    "## 人が採用したインボイス",
    `ヘッダー: ${headerText(p.final.header)}`,
    p.final.lines.slice(0, 80).map(invoiceLineText).join("\n"),
    "",
    "## 答え方",
    "- summary: 人が何をどう直したか、その理由として考えられること（日本語で2〜4文）。",
    "- lessons: 今後に生かす学び（1つ1文、具体的に。特定の品番・メーカー・仕向け先だけのことは、そう書く）。",
    "- rules_md: 決まりの文書を丸ごと書き直したもの（Markdown）。今の内容は消さずに整理し、学びは「## 人が直した結果から学んだこと」に足す。" +
      "前の学びと食い違うときは、新しい方を優先し、古い方は直す。",
  ].filter((l) => l !== null).join("\n");
}
