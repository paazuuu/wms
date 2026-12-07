// 仕入れ案件の読み取り (0235): a document of one step — the inquiry, the
// supplier's answer, our reply, the confirmation, the delivery note — read
// into lines with the count that step speaks of.
//
//   POST /procurement-read {kind, file_name, rows?: string[][]}
//        (a spreadsheet the app has read) or {kind, file_name, mime,
//        file_base64} (a PDF or a picture)
//     → {data: {header, lines, wish_date, ai_failure}}
//
// Nothing is kept: the app shows the lines to check, then records the step.
import { callerClient } from "../_shared/require_permission.ts";
import { aiFailure, gemini, resetAiFailures, setAiFunction } from "../_shared/document_reader.ts";
import { PC_KINDS, PC_SCHEMA, pcPrompt, rowsToText, tidyAnswer, wishDateFromName } from "../_shared/procurement_read.ts";
import type { PcKind } from "../_shared/procurement_read.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

const supabaseUrl = Deno.env.get("SUPABASE_URL")!;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ message: "not found" }, 404);
  setAiFunction("procurement-read");
  resetAiFailures();
  try {
    const caller = callerClient(req, supabaseUrl);
    const { data: allowed, error } = await caller.rpc("pc_can_view");
    if (error || allowed !== true) return json({ message: "not permitted: purchase_order.view required" }, 403);
    const body = await req.json().catch(() => ({})) as Record<string, unknown>;
    const kind = String(body.kind ?? "") as PcKind;
    if (!PC_KINDS.includes(kind)) return json({ message: "kind is required" }, 400);
    const fileName = String(body.file_name ?? "").slice(0, 300);
    const prompt = pcPrompt(kind, fileName);
    let raw: Record<string, unknown>;
    if (Array.isArray(body.rows)) {
      const text = rowsToText(body.rows as unknown[][]);
      if (!text) return json({ message: "rows are empty" }, 400);
      raw = await gemini([{ text: prompt + "\n\n表（タブ区切り）:\n" + text }], PC_SCHEMA, "map");
    } else if (typeof body.file_base64 === "string" && body.file_base64.length > 0) {
      const mime = String(body.mime ?? "application/pdf");
      raw = await gemini([{ text: prompt }, { inline_data: { mime_type: mime, data: body.file_base64 } }], PC_SCHEMA, "extract");
    } else {
      return json({ message: "rows or file_base64 is required" }, 400);
    }
    const { header, lines } = tidyAnswer(raw);
    return json({ data: { header, lines, wish_date: wishDateFromName(fileName), ai_failure: aiFailure() } });
  } catch (e) {
    return json({ message: String((e as Error)?.message ?? e), ai_failure: aiFailure() }, 502);
  }
});
