// 正式発注をメールから (ステップ④): the mail sent about an order (.eml from
// Gmail) says what changes — キャンセル, 予定通り, 注残で保留 — not every count.
// The AI says only what the mail changes; the counts of every ordered line
// are then worked out here from the 最終案, so what the mail says is the
// final version as it stands.
import type { Eml } from "./eml.ts";
import type { PcLine } from "./procurement_read.ts";

/** A line of the case as it stands before the mail. [qty]: the count so far
 * (確定数, else 最終案, else the answer, else wished). */
export type MailBase = {
  no: number;
  jan?: string | null;
  code?: string | null;
  maker?: string | null;
  name?: string | null;
  cls?: string | null;
  note?: string | null;
  qty?: number | null;
  delivered?: number | null;
};

export const MAIL_SCHEMA = {
  type: "object",
  properties: {
    rest: { type: "string", enum: ["as_planned", "cancel_all"] },
    changes: {
      type: "array",
      items: {
        type: "object",
        properties: {
          match_no: { type: "number" },
          action: { type: "string", enum: ["cancel", "set", "add", "hold"] },
          qty: { type: "number", nullable: true },
        },
        required: ["match_no", "action"],
      },
    },
    added: {
      type: "array",
      items: {
        type: "object",
        properties: {
          jan_code: { type: "string", nullable: true },
          maker: { type: "string", nullable: true },
          product_code: { type: "string", nullable: true },
          name: { type: "string", nullable: true },
          qty: { type: "number", nullable: true },
        },
      },
    },
    unmatched: { type: "array", items: { type: "string" } },
    summary: { type: "string" },
  },
  required: ["rest", "changes", "summary"],
};

export function mailPrompt(mail: Eml, base: MailBase[]): string {
  const cell = (v: unknown) => (v === null || v === undefined || v === "" ? "-" : String(v).replace(/[\t\r\n|]+/g, " ").slice(0, 120));
  return "あなたは仕入れ担当のアシスタントです。下は仕入先へ送った（または仕入先とやり取りした）メールです。" +
    "このメールを反映した内容が正式発注の最終版になります。\n" +
    "「今回の本文」に書かれた指示だけを、下の明細に当てはめてください。引用は商品や経緯を知るための参考で、指示ではありません。\n\n" +
    "- changes: 指示のある明細だけ。match_no は明細の No。action は cancel（取り消し。一部だけなら取り消す個数を qty に、全部なら qty は null）、" +
    "set（個数を qty にする）、add（qty 個追加）、hold（納期未定などで注残として保留。発注は残る）。\n" +
    "- 「納期未定の商品は保留」のような条件の指示は、備考などから当てはまる明細をすべて挙げる。" +
    "識別コード（AB12 など）やメーカーを指した指示も、当てはまる明細をすべて挙げる。\n" +
    "- rest: 指示のない明細の扱い。ふつうは as_planned。メールが全ての取り消しを明言するときだけ cancel_all。\n" +
    "- added: 明細にない商品の追加の発注。\n" +
    "- unmatched: 明細のどれにも当てはめられなかった指示（本文のことばのまま）。推測で当てはめない。\n" +
    "- summary: メールの指示を日本語で1〜2行に。\n\n" +
    `## メール\n件名: ${mail.subject}\n差出人: ${mail.from}\n宛先: ${mail.to}\n\n### 今回の本文\n${mail.text.slice(0, 8000)}\n\n` +
    `### 引用（参考）\n${mail.quoted.slice(0, 4000) || "-"}\n\n` +
    "## 明細\nNo | 品番 | JAN | メーカー | 品名 | 識別コード | 備考 | いまの個数 | 納品済み\n" +
    base.slice(0, 400).map((b) => [b.no, b.code, b.jan, b.maker, b.name, b.cls, b.note, b.qty, b.delivered].map(cell).join(" | ")).join("\n");
}

const count = (v: unknown): number | null => {
  const n = v === null || v === undefined || v === "" ? NaN : Number(v);
  return Number.isFinite(n) && n >= 0 ? Math.round(n) : null;
};
const text = (v: unknown) => (typeof v === "string" && v.trim() ? v.trim().slice(0, 300) : null);

const emptyLine: PcLine = {
  jan_code: null, maker: null, product_code: null, name: null, name_en: null, class_code: null, wished_qty: null, available: null,
  available_qty: null, reply_qty: null, confirmed_qty: null, delivered_qty: null, unit_price: null, note: null,
};

/** The AI's changes applied to the case's lines: each with its final count
 * (what already arrived is never cancelled), and a note where the mail
 * spoke of it. */
export function applyMail(base: MailBase[], raw: Record<string, unknown>): { lines: PcLine[]; unmatched: string[]; changed: number } {
  const unmatched = (Array.isArray(raw.unmatched) ? raw.unmatched : []).map(text).filter((v): v is string => v !== null);
  const byNo = new Map<number, Record<string, unknown>[]>();
  const known = new Set(base.map((b) => b.no));
  for (const c of (Array.isArray(raw.changes) ? raw.changes : []) as Record<string, unknown>[]) {
    const no = Number(c?.match_no);
    if (!known.has(no)) unmatched.push(`明細にない番号への指示: ${no} ${String(c?.action ?? "")}`);
    else byNo.set(no, [...(byNo.get(no) ?? []), c]);
  }
  let changed = 0;
  const lines: PcLine[] = base.map((b) => {
    const floor = b.delivered ?? 0;
    const before = b.qty ?? null;
    let qty = before;
    const notes: string[] = [];
    const own = byNo.get(b.no) ?? [];
    if (!own.length && raw.rest === "cancel_all") own.push({ action: "cancel" });
    for (const c of own) {
      const n = count(c.qty);
      const was = qty;
      if (c.action === "cancel") {
        qty = n === null || qty === null ? floor : Math.max(floor, qty - n);
        notes.push(`キャンセル${n === null ? "" : ` ${n}`}（${was ?? "-"} → ${qty}）`);
      } else if (c.action === "hold") {
        notes.push("注残として保留");
      } else if ((c.action === "set" || c.action === "add") && n !== null) {
        qty = c.action === "set" ? Math.max(floor, n) : (qty ?? 0) + n;
        notes.push(`${c.action === "set" ? "個数変更" : "追加"}（${was ?? "-"} → ${qty}）`);
      } else {
        unmatched.push(`個数の読み取れない指示: No.${b.no} ${String(c.action ?? "")}`);
      }
    }
    if (notes.length) changed++;
    return {
      ...emptyLine,
      jan_code: b.jan ?? null, maker: b.maker ?? null, product_code: b.code ?? null, name: b.name ?? null,
      confirmed_qty: qty, note: notes.length ? `メール: ${notes.join("・")}` : null, match_no: b.no,
    };
  });
  for (const a of (Array.isArray(raw.added) ? raw.added : []) as Record<string, unknown>[]) {
    const line: PcLine = {
      ...emptyLine,
      jan_code: text(a?.jan_code), maker: text(a?.maker), product_code: text(a?.product_code), name: text(a?.name),
      confirmed_qty: count(a?.qty), note: "メール: 追加の発注", match_no: null,
    };
    if (line.jan_code || line.product_code || line.name) {
      lines.push(line);
      changed++;
    }
  }
  return { lines, unmatched, changed };
}
