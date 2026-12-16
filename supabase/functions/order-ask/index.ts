// 注文AI (0281): a question about orders, answered from the database.
//
//   POST /order-ask {question, today?}
//     → {data: {answer, targets: [{kind: order|case|shipment, id, label, why}],
//        plan, widened: [days|supplier|words_as_codes], total, lines, orders,
//        prices, ai: bool, ai_error?}}
//
// 1. The AI (AI設定's light model) turns the question into what to look for
//    (品番・JAN・品名の語・仕入先・注文番号/注番・出荷番号・日付の範囲と何の日付か);
//    JANs and OD-/PC-/SH- numbers are taken from the question itself too.
// 2. pc_ask_find finds the lines as the person asking (their rights). When
//    nothing is found, the days, then the supplier, are let go of.
// 3. The AI (the model for documents) answers from the rows found only, and
//    picks the orders to open. Without the AI (no key, quota), the words of
//    the question are looked for and the orders found are given, unanswered.
import { callerMay, callerRpc, geminiLight, lightBegin, lightFailure } from "../_shared/ai_light.ts";
import {
  answerPrompt,
  answerSchema,
  type AskPlan,
  cleanPlan,
  compactRows,
  fallbackPlan,
  planPrompt,
  planSchema,
  targetsFrom,
  tokyoToday,
  widenings,
} from "../_shared/order_ask.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

type Row = Record<string, unknown>;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ message: "not found" }, 404);
  if (!(await callerMay(req, "pc_can_view"))) return json({ message: "not permitted: purchase_order.view required" }, 403);
  const body = await req.json().catch(() => ({})) as Row;
  const question = String(body.question ?? "").trim().slice(0, 500);
  if (!question) return json({ message: "question required" }, 400);
  const today = typeof body.today === "string" && /^\d{4}-\d{2}-\d{2}$/.test(body.today) ? body.today : tokyoToday();
  lightBegin("order-ask");

  let ai = true;
  let aiError: string | null = null;
  let plan: AskPlan;
  try {
    plan = cleanPlan(await geminiLight([{ text: planPrompt(question, today) }], planSchema, "ask_plan", false), question);
  } catch (e) {
    ai = false;
    aiError = lightFailure()?.kind ?? String(e).slice(0, 120);
    plan = fallbackPlan(question, today);
  }
  // A plan with nothing to look for: the question's own words.
  if (!plan.codes.length && !plan.words.length && !plan.suppliers.length && !plan.orders.length &&
      !plan.ships.length && !plan.from && !plan.to) {
    plan = fallbackPlan(question, today);
  }

  let found: Row = { lines: [], orders: [], prices: [], total: 0 };
  const widened: string[] = [];
  for (const w of widenings(plan)) {
    const got = await callerRpc(req, "pc_ask_find", { p: { ...w.plan, limit: 60 } }) as Row | null;
    if (got === null) return json({ message: "search failed" }, 502);
    if (w.label) widened.push(w.label);
    found = got;
    if (Number(found.total ?? 0) > 0) break;
  }
  const total = Number(found.total ?? 0);
  const { text, refs } = compactRows(found);

  let answer: string | null = null;
  let picks: unknown = [];
  if (ai && (total > 0 || (Array.isArray(found.prices) && found.prices.length))) {
    try {
      const a = await geminiLight([{ text: answerPrompt(question, today, text, total, refs.length, total > 0 ? widened : []) }],
        answerSchema, "ask_answer", true);
      answer = typeof a.answer === "string" && a.answer.trim() ? a.answer.trim() : null;
      picks = a.picks;
    } catch (e) {
      aiError = lightFailure()?.kind ?? String(e).slice(0, 120);
    }
  }

  const slim = (refs.length ? refs : (Array.isArray(found.lines) ? found.lines as Row[] : [])).slice(0, 30);
  return json({
    data: {
      answer,
      targets: targetsFrom(picks, refs, found),
      plan,
      widened: total > 0 ? widened : [],
      total,
      lines: slim,
      orders: found.orders ?? [],
      prices: found.prices ?? [],
      ai: ai && answer !== null,
      ai_error: aiError,
    },
  });
});
