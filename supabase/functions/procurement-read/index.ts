// 仕入れ案件の読み取り (0235): a document of one step — the inquiry, the
// supplier's answer, our reply, the confirmation, the delivery note — read
// into lines with the count that step speaks of.
//
//   POST /procurement-read {kind, file_name, rows?: string[][]}
//        (a spreadsheet the app has read) or {kind, file_name, mime,
//        file_base64} (a PDF or a picture)
//     → {data: {header, lines, wish_date, ai_failure}}
//   POST /procurement-read {mode: "find_jans", items: [{index, code, maker, name}]}
//     → {data: {results: [{index, jan, source, url, note, miss, name}], pending}} —
//        the JAN each 品番 has (0238), to set beside the JAN the file gave;
//        what is left [pending] is asked for again.
//   POST /procurement-read {mode: "english", names: string[]}
//     → {data: {names: (string | null)[]}} — English general names for the
//        invoice that goes with a shipment.
//
// Nothing is kept: the app shows the lines to check, then records the step.
import { callerMay, callerRpc, geminiLight, geminiSearchLight, lightBegin, lightFailure } from "../_shared/ai_light.ts";
import { findJans } from "../_shared/pc_jan_find.ts";
import {
  ENGLISH_SCHEMA, englishPrompt, PC_KINDS, PC_SCHEMA, pcPrompt, rowsToText, tidyAnswer, tidyEnglish, wishDateFromName,
} from "../_shared/procurement_read.ts";
import type { PcKind } from "../_shared/procurement_read.ts";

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
  lightBegin("procurement-read");
  try {
    if (!(await callerMay(req, "pc_can_view"))) return json({ message: "not permitted: purchase_order.view required" }, 403);
    const body = await req.json().catch(() => ({})) as Record<string, unknown>;
    if (body.mode === "find_jans") {
      const items = (Array.isArray(body.items) ? body.items : [])
        .filter((i): i is Record<string, unknown> => !!i && typeof i === "object")
        .map((i, n) => ({
          index: Number.isFinite(Number(i.index)) ? Number(i.index) : n,
          code: String(i.code ?? "").slice(0, 80),
          maker: i.maker ? String(i.maker).slice(0, 80) : null,
          name: i.name ? String(i.name).slice(0, 200) : null,
        }))
        .slice(0, 200);
      const out = await findJans(items, {
        rpc: (name, b) => callerRpc(req, name, b),
        search: (prompt) => geminiSearchLight(prompt, "pc_jan_lookup"),
      });
      return json({ data: { ...out, ai_failure: lightFailure() } });
    }
    if (body.mode === "english") {
      const names = (Array.isArray(body.names) ? body.names : []).map((v) => String(v ?? "")).slice(0, 300);
      if (names.length === 0) return json({ data: { names: [] } });
      const raw = await geminiLight([{ text: englishPrompt(names) }], ENGLISH_SCHEMA, "pc_english", false);
      return json({ data: { names: tidyEnglish(raw, names.length), ai_failure: lightFailure() } });
    }
    const kind = String(body.kind ?? "") as PcKind;
    if (!PC_KINDS.includes(kind)) return json({ message: "kind is required" }, 400);
    const fileName = String(body.file_name ?? "").slice(0, 300);
    const prompt = pcPrompt(kind, fileName);
    let raw: Record<string, unknown>;
    if (Array.isArray(body.rows)) {
      const text = rowsToText(body.rows as unknown[][]);
      if (!text) return json({ message: "rows are empty" }, 400);
      raw = await geminiLight([{ text: prompt + "\n\n表（タブ区切り）:\n" + text }], PC_SCHEMA, "pc_rows", false);
    } else if (typeof body.file_base64 === "string" && body.file_base64.length > 0) {
      const mime = String(body.mime ?? "application/pdf");
      raw = await geminiLight([{ text: prompt }, { inline_data: { mime_type: mime, data: body.file_base64 } }], PC_SCHEMA, "pc_document", true);
    } else {
      return json({ message: "rows or file_base64 is required" }, 400);
    }
    const { header, lines } = tidyAnswer(raw);
    return json({ data: { header, lines, wish_date: wishDateFromName(fileName), ai_failure: lightFailure() } });
  } catch (e) {
    return json({ message: String((e as Error)?.message ?? e), ai_failure: lightFailure() }, 502);
  }
});
