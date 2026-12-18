// 注文AI (order-ask, 0281): a loose question about orders — a 品番, a JAN, a
// name, a month, a supplier — turned into what to look for (the plan), the
// lines found (pc_ask_find), and an answer that names the orders to go and
// look at. Only what is here is pure; index.ts does the calls.

export type AskPlan = {
  codes: string[];
  words: string[];
  suppliers: string[];
  orders: string[];
  ships: string[];
  from: string | null;
  to: string | null;
  date_of: string;
};

export const DATE_OF = ["order", "answer", "confirm", "delivery", "invoice", "shipment", "any"] as const;

const nfkc = (s: string) => s.normalize("NFKC");
const day = (v: unknown): string | null => {
  const s = typeof v === "string" ? v.trim() : "";
  if (!/^\d{4}-\d{2}-\d{2}$/.test(s)) return null;
  const d = new Date(`${s}T00:00:00Z`);
  return isNaN(d.getTime()) || d.toISOString().slice(0, 10) !== s ? null : s;
};
const list = (v: unknown, max = 10): string[] => {
  const out: string[] = [];
  for (const x of Array.isArray(v) ? v : []) {
    const s = typeof x === "string" || typeof x === "number" ? nfkc(String(x)).trim().slice(0, 60) : "";
    if (s && !out.includes(s)) out.push(s);
    if (out.length >= max) break;
  }
  return out;
};

/** What the question itself says, without the AI: JANs, 注文番号 (OD-…),
 * 案件番号 (PC-…), 出荷番号 (SH-…). */
export function questionTokens(q: string): { codes: string[]; orders: string[]; ships: string[] } {
  const t = nfkc(q);
  const codes = [...new Set([...t.matchAll(/(?<![0-9])(\d{13}|\d{8})(?![0-9])/g)].map((m) => m[1]))];
  const orders = [...new Set([...t.matchAll(/\b(OD|PC)[-‐ ]?(\d{1,6})\b/gi)]
    .map((m) => `${m[1].toUpperCase()}-${m[2].padStart(6, "0")}`))];
  const ships = [...new Set([...t.matchAll(/\bSH[-‐ ]?(\d{1,6})\b/gi)].map((m) => `SH-${m[1].padStart(6, "0")}`))];
  return { codes, orders, ships };
}

/** The AI's plan made safe, with what the question itself says added. */
export function cleanPlan(raw: Record<string, unknown> | null, q: string): AskPlan {
  const r = raw ?? {};
  const t = questionTokens(q);
  let from = day(r.from), to = day(r.to);
  if (from && to && from > to) [from, to] = [to, from];
  const on = typeof r.date_of === "string" && (DATE_OF as readonly string[]).includes(r.date_of) ? r.date_of : "any";
  return {
    codes: list([...t.codes, ...list(r.codes)]),
    words: list(r.words),
    suppliers: list(r.suppliers, 5),
    orders: list([...t.orders, ...list(r.orders)]),
    ships: list([...t.ships, ...list(r.ships)]),
    from,
    to,
    date_of: on,
  };
}

const lastDay = (y: number, m: number) => new Date(Date.UTC(y, m, 0)).getUTCDate();
const pad = (n: number) => String(n).padStart(2, "0");

/** When the AI cannot be asked: the tokens, the words of the question, and
 * a month it names ("10月", "2026年10月", "2026/10"). [today] yyyy-mm-dd. */
export function fallbackPlan(q: string, today: string): AskPlan {
  const t = nfkc(q);
  const plan = cleanPlan(null, q);
  const ty = Number(today.slice(0, 4)), tm = Number(today.slice(5, 7));
  const ym = t.match(/(\d{4})\s*[年/.-]\s*(\d{1,2})\s*月?/) ;
  const m = ym ? null : t.match(/(?<![0-9])(\d{1,2})\s*月/);
  let y = 0, mo = 0;
  if (ym) [y, mo] = [Number(ym[1]), Number(ym[2])];
  else if (m) {
    mo = Number(m[1]);
    y = mo > tm ? ty - 1 : ty; // a month still to come: last year's
  }
  if (mo >= 1 && mo <= 12 && y > 1990) {
    plan.from = `${y}-${pad(mo)}-01`;
    plan.to = `${y}-${pad(mo)}-${pad(lastDay(y, mo))}`;
  }
  const known = new Set([...plan.codes, ...plan.orders, ...plan.ships].map((s) => s.toUpperCase()));
  const stop = /^(の|は|が|を|に|で|と|や|も|へ|から|まで|いつ|どこ|何|なに|どう|どれ|ですか|ました|した|して|する|いる|ある|注文|発注|出荷|納品|教えて|知りたい|について|ください|今年|去年|先月|今月|月|年|日)$/;
  const words = t
    .replace(/\d{4}\s*[年/.-]\s*\d{1,2}\s*月?|(?<![0-9])\d{1,2}\s*月/g, " ")
    .split(/[\s、。，,.!?！？「」『』（）()【】・:：/]+|(?:の|は|が|を|に|で|と|から|まで|って|について|した|ですか)/)
    .map((s) => s.trim())
    .filter((s) => s.length >= 2 && !stop.test(s) && !known.has(s.toUpperCase()));
  // A word with letters and digits reads as a 品番.
  for (const w of words) {
    if (/[A-Za-z]/.test(w) && /\d/.test(w) && w.length >= 3) plan.codes = list([...plan.codes, w]);
    else plan.words = list([...plan.words, w]);
  }
  return plan;
}

/** The 品番 and 注文日 range a person set by hand (0286): kept, never
 * widened away, and laid over what the AI made of the question. */
export type AskFilter = { codes: string[]; from: string | null; to: string | null; state: string };

/** Where a line stands (0287/0288): 手配中・未納・納品済み・在庫・出庫済み. */
export const STATES = ["asking", "owed", "delivered", "stock", "shipped"] as const;
export type AskFixed = { codes?: boolean; days?: boolean };

export function cleanFilter(raw: unknown): AskFilter {
  const r = (raw && typeof raw === "object" ? raw : {}) as Record<string, unknown>;
  const split = (v: unknown) => typeof v === "string" ? v.split(/[\s,、，;；]+/) : v;
  let from = day(r.from), to = day(r.to);
  if (from && to && from > to) [from, to] = [to, from];
  const state = typeof r.state === "string" && (STATES as readonly string[]).includes(r.state) ? r.state : "";
  return { codes: list(split(r.codes), 30), from, to, state };
}

export function filterEmpty(f: AskFilter): boolean {
  return !f.codes.length && !f.from && !f.to && !f.state;
}

/** [p] narrowed by [f]: its 品番 only (the question's words would let other
 * lines in), and the 注文日 range. */
export function withFilter(p: AskPlan, f: AskFilter): { plan: AskPlan; fixed: AskFixed } {
  const fixed: AskFixed = { codes: f.codes.length > 0, days: !!(f.from || f.to) };
  return {
    plan: {
      ...p,
      codes: fixed.codes ? f.codes : p.codes,
      words: fixed.codes ? [] : p.words,
      from: fixed.days ? f.from : p.from,
      to: fixed.days ? f.to : p.to,
      date_of: fixed.days ? "order" : p.date_of,
    },
    fixed,
  };
}

/** The plans to try, in turn, while nothing is found: as asked, then without
 * the days, then without the supplier, then the words alone as 品番 too.
 * [label]: what was let go (for the person to see). */
export function widenings(p: AskPlan, fixed: AskFixed = {}): { plan: AskPlan; label: string | null }[] {
  const out: { plan: AskPlan; label: string | null }[] = [{ plan: p, label: null }];
  let cur = p;
  if ((cur.from || cur.to) && !fixed.days) {
    cur = { ...cur, from: null, to: null };
    out.push({ plan: cur, label: "days" });
  }
  if (cur.suppliers.length && (cur.codes.length || cur.words.length || cur.orders.length || cur.ships.length)) {
    cur = { ...cur, suppliers: [] };
    out.push({ plan: cur, label: "supplier" });
  }
  if (cur.words.length && !fixed.codes) {
    const more = list([...cur.codes, ...cur.words.filter((w) => /[A-Za-z0-9]/.test(w))]);
    if (more.length > cur.codes.length) out.push({ plan: { ...cur, codes: more }, label: "words_as_codes" });
  }
  return out;
}

export const planSchema = {
  type: "object",
  properties: {
    codes: { type: "array", items: { type: "string" } },
    words: { type: "array", items: { type: "string" } },
    suppliers: { type: "array", items: { type: "string" } },
    orders: { type: "array", items: { type: "string" } },
    ships: { type: "array", items: { type: "string" } },
    from: { type: "string" },
    to: { type: "string" },
    date_of: { type: "string", enum: [...DATE_OF] },
  },
  required: ["codes", "words", "suppliers", "orders", "ships", "date_of"],
};

export function planPrompt(q: string, today: string): string {
  return [
    "You turn a staff member's question about purchase orders (a Japanese trading company: orders to suppliers,",
    "their answers, the final order, delivery, bills and payments, shipments abroad) into what to search for.",
    `Today is ${today} (Japan).`,
    "Fill:",
    "- codes: 品番 (product codes such as BLN125-A, XLR7TL-BG) and JANs (8 or 13 digits) named in the question.",
    "- words: words of the product's name or maker, as written and also in Japanese when asked in another language",
    "  (e.g. 'ballpoint pen' → ボールペン). Short, one idea per word. Not 品番, not dates, not supplier names.",
    "- suppliers: supplier names (仕入先) named in the question.",
    "- orders: 注文番号 (OD-000034), 案件番号 (PC-000042), a supplier's order mark like 10E, or a word of an order's title.",
    "- ships: 出荷番号 (SH-000003).",
    "- from, to: the day range the question speaks of, yyyy-mm-dd. A month without a year is the latest one",
    "  not after today. 'last autumn' → that season of last year. Leave both empty when no time is named.",
    "- date_of: what that range is about: order (注文日, when it was ordered), answer (supplier's answer),",
    "  confirm (正式発注), delivery (納品), invoice (請求・支払), shipment (出荷), any (unclear).",
    "Do not invent anything the question does not say.",
    "",
    `Question: ${q}`,
  ].join("\n");
}

type Row = Record<string, unknown>;
const n = (v: unknown) => (v === null || v === undefined || v === "" ? "-" : String(v));

/** The rows for the AI: R1, R2, … one line each; P1… the prices seen. */
export function compactRows(found: Row, maxChars = 24000): { text: string; refs: Row[] } {
  const lines = (Array.isArray(found.lines) ? found.lines : []) as Row[];
  const out: string[] = [];
  const refs: Row[] = [];
  for (const l of lines) {
    const steps = l.steps && typeof l.steps === "object"
      ? Object.entries(l.steps as Row).map(([k, v]) => `${k} ${v}`).join(", ")
      : "";
    const bills = (Array.isArray(l.bills) ? l.bills as Row[] : [])
      .map((b) => `billed ${n(b.billed)} ${n(b.amount)} / paid ${n(b.paid)} ${n(b.paid_amount)}`).join("; ");
    const ships = (Array.isArray(l.ships) ? l.ships as Row[] : [])
      .map((s) => `${n(s.no)} ${n(s.status)} on ${n(s.on)} to ${n(s.to)}${s.consignee ? ` (${s.consignee})` : ""} qty ${n(s.qty)}`)
      .join("; ");
    const s = `R${refs.length + 1} order ${n(l.order_no)} (order day ${n(l.order_day)}) supplier ${n(l.supplier_name)} ` +
      `case ${n(l.case_no)} status ${n(l.status)}${l.order_code ? ` 注番 ${l.order_code}` : ""} | ` +
      `${n(l.product_code)} JAN ${n(l.jan)} ${n(l.name)}${l.maker ? ` [${l.maker}]` : ""} | ` +
      `wished ${n(l.wished_qty)} answered ${n(l.reply_qty)} confirmed ${n(l.confirmed_qty)} cancelled ${n(l.cancelled_qty)} ` +
      `delivered ${n(l.delivered_qty)} shipped ${n(l.shipped_qty)} price ${n(l.unit_price)}` +
      (steps ? ` | steps: ${steps}` : "") + (bills ? ` | bills: ${bills}` : "") + (ships ? ` | shipments: ${ships}` : "");
    if (out.join("\n").length + s.length > maxChars) break;
    out.push(s);
    refs.push(l);
  }
  const prices = (Array.isArray(found.prices) ? found.prices : []) as Row[];
  prices.forEach((p, i) => {
    out.push(`P${i + 1} price seen ${n(p.observed_on)} supplier ${n(p.supplier_name)} ${n(p.code)} JAN ${n(p.jan)} ` +
      `${n(p.name)} unit price ${n(p.unit_price)} list ${n(p.list_price)} rate ${n(p.rate)} qty ${n(p.qty)} file ${n(p.file_name)}`);
  });
  return { text: out.join("\n"), refs };
}

export const answerSchema = {
  type: "object",
  properties: {
    answer: { type: "string" },
    picks: {
      type: "array",
      items: { type: "object", properties: { ref: { type: "string" }, why: { type: "string" } }, required: ["ref", "why"] },
    },
  },
  required: ["answer", "picks"],
};

export function answerPrompt(q: string, today: string, rows: string, total: number, shown: number, widened: string[]): string {
  return [
    "You answer a staff member's question about purchase orders from the rows found in the database below, and only",
    "from them. Never guess a number, a date or a name that is not in the rows. If the rows do not answer it, say so",
    "and say what was found instead.",
    `Today is ${today}. Answer in the language of the question, short and concrete: name the order (注文番号),`,
    "the supplier, the product (品番 / name), the numbers and the days that answer it. When several orders match,",
    "list them briefly, newest first.",
    "Words in the rows: wished = 希望数 (asked of the supplier), answered = 仕入先の返信, confirmed = 正式発注",
    "(net of cancellations), delivered = 納品, shipped = 出庫・出荷; steps: inquiry = 発注, answer = 返信,",
    "reply = 最終案, confirm = 正式発注, invoice = 請求・支払, delivery = 納品, shipment = 出庫. A shipment with",
    "status planned has not gone yet. Prices P… are what a supplier quoted or billed before.",
    total > shown ? `Only ${shown} of ${total} rows found are shown; say that there are more.` : "",
    widened.length ? `Nothing matched the question exactly; the search let go of: ${widened.join(", ")}. Say so.` : "",
    "picks: the rows (R…) whose orders the person should open to see the answer, at most 5, each with a few",
    "words of why, in the language of the question.",
    "",
    `Question: ${q}`,
    "",
    "Rows:",
    rows || "(none found)",
  ].filter((s) => s !== "").join("\n");
}

export type AskTarget = { kind: "order" | "case" | "shipment"; id: number; label: string; why: string };

/** Where to go: the orders (or, with no order, the 案件) of the picked rows,
 * and the shipments they went out on; with no picks, the orders found. */
export function targetsFrom(picks: unknown, refs: Row[], found: Row): AskTarget[] {
  const out: AskTarget[] = [];
  const seen = new Set<string>();
  const add = (t: AskTarget) => {
    const k = `${t.kind}:${t.id}`;
    if (seen.has(k) || !Number.isFinite(t.id)) return;
    seen.add(k);
    out.push(t);
  };
  for (const p of Array.isArray(picks) ? picks as Row[] : []) {
    const m = String(p?.ref ?? "").match(/R(\d+)/i);
    const r = m ? refs[Number(m[1]) - 1] : undefined;
    if (!r) continue;
    const why = String(p.why ?? "").slice(0, 200);
    const what = [r.product_code, r.name].filter((x) => x).join(" ").slice(0, 60);
    if (r.order_id != null) {
      add({ kind: "order", id: Number(r.order_id), label: [r.order_no, r.supplier_name, what].filter((x) => x).join(" · "), why });
    } else if (r.case_id != null) {
      add({ kind: "case", id: Number(r.case_id), label: [r.case_no, r.supplier_name, what].filter((x) => x).join(" · "), why });
    }
    for (const s of Array.isArray(r.ships) ? r.ships as Row[] : []) {
      add({ kind: "shipment", id: Number(s.id), label: [s.no, s.on, s.to].filter((x) => x).join(" · "), why });
    }
    if (out.length >= 8) break;
  }
  if (!out.length) {
    for (const o of (Array.isArray(found.orders) ? found.orders : []).slice(0, 5) as Row[]) {
      const sup = Array.isArray(o.suppliers) ? (o.suppliers as string[]).join("・") : "";
      add({ kind: "order", id: Number(o.order_id), label: [o.order_no, o.order_day, sup].filter((x) => x).join(" · "), why: "" });
    }
  }
  return out;
}

/** Today in Japan, yyyy-mm-dd. */
export function tokyoToday(now = new Date()): string {
  return new Date(now.getTime() + 9 * 3600 * 1000).toISOString().slice(0, 10);
}
