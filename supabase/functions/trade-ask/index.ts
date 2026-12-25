// 輸出入のQ&A: a question about importing and exporting, answered by the AI
// from what was taken from JETRO's and the customs' pages (trade_qa_data).
//
//   POST /trade-ask {question, lang?: "ja" | "en" | "zh"}
//     → {data: {points: [{text, ids}], missing, dropped, ai, ai_error?}}
//
// Nothing of ours (orders, prices, names) is read or sent: the question and
// the public points only. Gemini first (AI設定's key), then Claude when a key
// is registered. For everyone with a role here: can_view_product_images is
// the check every role passes, and an account without a role (anyone may sign
// up) does not.
import { callerMay, geminiLight, lightBegin, lightFailure } from "../_shared/ai_light.ts";
import { claudeJson, claudeKey } from "../_shared/claude_light.ts";
import { tidyAnswer, TRADE_JSON_SCHEMA, TRADE_SCHEMA, tradePrompt, type TradeQa } from "../_shared/trade_qa.ts";
import { TRADE_QA } from "../_shared/trade_qa_data.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ message: "not found" }, 404);
  if (!(await callerMay(req, "can_view_product_images"))) {
    return json({ message: "not permitted: asking the AI needs a role in this system" }, 403);
  }
  const body = await req.json().catch(() => ({})) as Record<string, unknown>;
  const question = String(body.question ?? "").trim().slice(0, 500);
  if (!question) return json({ message: "question required" }, 400);
  const list = TRADE_QA as TradeQa[];
  const prompt = tradePrompt(question, list, String(body.lang ?? "ja"));
  lightBegin("trade-ask");
  let raw: Record<string, unknown> | null = null;
  let error: string | null = null;
  try {
    raw = await geminiLight([{ text: prompt }], TRADE_SCHEMA, "trade_ask", false);
  } catch (e) {
    error = lightFailure()?.kind ?? String(e).slice(0, 120);
    try {
      const key = await claudeKey();
      if (key) raw = await claudeJson(key, prompt, TRADE_JSON_SCHEMA, "trade_ask", 60_000);
    } catch (_) {
      // Both out: said below, the list is still there to look in.
    }
  }
  if (!raw) return json({ data: { points: [], missing: null, dropped: 0, ai: false, ai_error: error } });
  return json({ data: { ...tidyAnswer(raw, list, question), ai: true } });
});
