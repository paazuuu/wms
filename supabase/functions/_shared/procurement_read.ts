// 仕入れ案件の読み取り (0235): the pure parts — what the AI is told, the
// shape it answers in, and its answer made tidy. Kept apart so they can be
// tested without the AI.

export type PcKind = "inquiry" | "answer" | "reply" | "confirm" | "invoice" | "delivery";

export const PC_KINDS: PcKind[] = ["inquiry", "answer", "reply", "confirm", "invoice", "delivery"];

export type PcLine = {
  jan_code: string | null;
  maker: string | null;
  product_code: string | null;
  name: string | null;
  name_en: string | null;
  class_code: string | null;
  wished_qty: number | null;
  available: "yes" | "no" | "partial" | null;
  available_qty: number | null;
  reply_qty: number | null;
  confirmed_qty: number | null;
  delivered_qty: number | null;
  unit_price: number | null;
  note: string | null;
};

export type PcHeader = {
  supplier: string | null;
  doc_date: string | null;
  class_code: string | null;
  title: string | null;
  invoice_no: string | null;
  amount: number | null;
};

const NUM_FIELDS = ["wished_qty", "available_qty", "reply_qty", "confirmed_qty", "delivered_qty"] as const;

const nullableNum = { type: "number", nullable: true };
const nullableStr = { type: "string", nullable: true };

export const PC_SCHEMA = {
  type: "object",
  properties: {
    header: {
      type: "object",
      properties: {
        supplier: nullableStr, doc_date: nullableStr, class_code: nullableStr, title: nullableStr,
        invoice_no: nullableStr, amount: nullableNum,
      },
    },
    lines: {
      type: "array",
      items: {
        type: "object",
        properties: {
          jan_code: nullableStr, maker: nullableStr, product_code: nullableStr, name: nullableStr,
          name_en: nullableStr, class_code: nullableStr, wished_qty: nullableNum,
          available: { type: "string", enum: ["yes", "no", "partial", "unknown"], nullable: true },
          available_qty: nullableNum, reply_qty: nullableNum, confirmed_qty: nullableNum,
          delivered_qty: nullableNum, unit_price: nullableNum, note: nullableStr,
        },
      },
    },
  },
  required: ["lines"],
};

const KIND_WORDS: Record<PcKind, string> = {
  inquiry: "こちらから仕入先への問い合わせ（希望リスト）。数量の列は wished_qty（希望数・発注希望数）に入れる。",
  answer:
    "仕入先からの回答。在庫の有無を available に（○・有・あり・在庫あり→yes、×・無・なし・欠品・廃番・終売→no、△・一部→partial、わからない→unknown）。" +
    "「回答数」「在庫数」「出荷可能数」「提供可能数」などは available_qty に。こちらの希望数の列もあれば wished_qty に。",
  reply: "こちらから仕入先への返答。取りたい数量は reply_qty に。",
  confirm: "正式発注（注文書・注文請書）。確定した数量は confirmed_qty に。",
  invoice:
    "仕入先からの請求書。各行の単価は unit_price、数量は confirmed_qty に。header.invoice_no に請求書番号、" +
    "header.amount に請求金額（税込の合計）、header.doc_date に請求日。",
  delivery: "納品書・出荷案内。届いた（届く）数量は delivered_qty に。",
};

/** What the AI is told for a document of [kind]. */
export function pcPrompt(kind: PcKind, fileName: string): string {
  return "あなたは仕入れ担当のアシスタントです。添付の書類（または表）は仕入先とのやり取りの書類です。\n" +
    `ファイル名: ${fileName}\n書類の種類: ${KIND_WORDS[kind]}\n` +
    "明細の各行について読み取ってください: jan_code（JANコード8〜13桁。なければ null）、maker（メーカー）、" +
    "product_code（品番）、name（商品名）、" +
    "name_en（英語の一般名称: インボイス用のおおまかな一般名。例 Hair dryer, Rice cooker, Face cream。商品名から考えてよい）、class_code（識別コード: HL・BL のような英字の記号。行の中や日付の横にあれば）、" +
    "数量（上の指示の欄へ）、unit_price（単価）、note（備考）。\n" +
    "header: supplier（仕入先の会社名。当社ではない方）、doc_date（書類の日付 YYYY-MM-DD）、class_code（書類全体の識別コード）、title（件名）。\n" +
    "書類にない項目は null。数字はカンマや円を除いた数。合計・小計・消費税・送料・振込先の行は明細に含めない。" +
    "品名と品番が1つの欄にまとめて書かれていれば分けて入れる。1行も漏らさないこと。";
}

/** Spreadsheet rows as text the AI can read: tab-separated, the first
 * [limit] rows, each cell trimmed. */
export function rowsToText(rows: unknown[][], limit = 400): string {
  return rows.slice(0, limit)
    .map((r) => (Array.isArray(r) ? r : []).map((c) => String(c ?? "").replace(/[\t\r\n]+/g, " ").trim()).join("\t"))
    .filter((t) => t.replace(/\t/g, "").trim() !== "")
    .map((t) => t.slice(0, 1000))
    .join("\n");
}

function s(v: unknown): string | null {
  if (v === null || v === undefined) return null;
  const t = String(v).replace(/　/g, " ").trim();
  return t === "" || t.toLowerCase() === "null" ? null : t;
}

function n(v: unknown): number | null {
  if (typeof v === "number") return Number.isFinite(v) ? v : null;
  const t = s(v);
  if (!t) return null;
  const c = t.replace(/[,，円¥\s]/g, "").replace(/[０-９]/g, (d) => String.fromCharCode(d.charCodeAt(0) - 0xfee0));
  return /^-?\d+(\.\d+)?$/.test(c) ? Number(c) : null;
}

function jan(v: unknown): string | null {
  const t = s(v);
  if (!t) return null;
  const d = t.replace(/[０-９]/g, (c) => String.fromCharCode(c.charCodeAt(0) - 0xfee0)).replace(/[^0-9]/g, "");
  return d.length >= 8 && d.length <= 14 ? d : null;
}

function code(v: unknown): string | null {
  const t = s(v);
  return t && /^[A-Za-z]{1,4}[0-9]{0,2}$/.test(t) ? t.toUpperCase() : null;
}

/** The AI's answer made tidy: numbers as numbers, JANs as digits, the
 * 識別コード upper case, "unknown" as nothing, rows with nothing to tell
 * (a name alone: a total, a heading) left out. */
export function tidyAnswer(raw: Record<string, unknown>): { header: PcHeader; lines: PcLine[] } {
  const h = (raw.header && typeof raw.header === "object" ? raw.header : {}) as Record<string, unknown>;
  const date = s(h.doc_date);
  const header: PcHeader = {
    supplier: s(h.supplier),
    doc_date: date && /^\d{4}-\d{2}-\d{2}$/.test(date) ? date : null,
    class_code: code(h.class_code),
    title: s(h.title),
    invoice_no: s(h.invoice_no),
    amount: n(h.amount),
  };
  const lines: PcLine[] = [];
  for (const r of (Array.isArray(raw.lines) ? raw.lines : []) as Record<string, unknown>[]) {
    const av = s(r.available);
    const line: PcLine = {
      jan_code: jan(r.jan_code),
      maker: s(r.maker),
      product_code: s(r.product_code),
      name: s(r.name),
      name_en: s(r.name_en),
      class_code: code(r.class_code),
      wished_qty: n(r.wished_qty),
      available: av === "yes" || av === "no" || av === "partial" ? av : null,
      available_qty: n(r.available_qty),
      reply_qty: n(r.reply_qty),
      confirmed_qty: n(r.confirmed_qty),
      delivered_qty: n(r.delivered_qty),
      unit_price: n(r.unit_price),
      note: s(r.note),
    };
    const named = line.jan_code || line.product_code || line.name;
    const counted = NUM_FIELDS.some((k) => line[k] !== null) || line.available !== null || line.unit_price !== null;
    // A line of a 型番 (or JAN) alone stays: a wish list may give nothing else.
    if (named && (counted || line.maker || line.product_code || line.jan_code)) lines.push(line);
  }
  return { header, lines };
}

/** The first wish's day from a file name: its first 8 digits that make a
 * date (20261113_… → 2026-11-13); null when there are none. */
export function wishDateFromName(name: string): string | null {
  for (const m of name.matchAll(/(?<!\d)(\d{8})(?!\d)/g)) {
    const y = Number(m[1].slice(0, 4)), mo = Number(m[1].slice(4, 6)), d = Number(m[1].slice(6, 8));
    const dt = new Date(Date.UTC(y, mo - 1, d));
    if (y >= 2000 && y <= 2100 && dt.getUTCMonth() === mo - 1 && dt.getUTCDate() === d) {
      return `${m[1].slice(0, 4)}-${m[1].slice(4, 6)}-${m[1].slice(6, 8)}`;
    }
  }
  return null;
}

export const ENGLISH_SCHEMA = {
  type: "object",
  properties: { names: { type: "array", items: { type: "string" } } },
  required: ["names"],
};

/** What the AI is told to give each product an English general name (for
 * the invoice that goes with a shipment). */
export function englishPrompt(names: string[]): string {
  return "次の商品それぞれに、インボイス（送り状）に書く英語の一般名称を付けてください。" +
    "ブランド名や型番は入れず、税関や運送会社が何の品物か分かるおおまかな一般名（2〜5語、例: Hair dryer, Rice cooker, " +
    "Face cream, Kitchen knife）。入力と同じ順番・同じ数で names に返すこと。\n" +
    names.map((v, i) => `${i + 1}. ${v.replace(/[\r\n]+/g, " ").slice(0, 200)}`).join("\n");
}

/** The AI's English names, as many as were asked (null where it gave none). */
export function tidyEnglish(raw: Record<string, unknown>, count: number): (string | null)[] {
  const got = Array.isArray(raw.names) ? raw.names : [];
  return Array.from({ length: count }, (_, i) => s(got[i])?.slice(0, 120) ?? null);
}
