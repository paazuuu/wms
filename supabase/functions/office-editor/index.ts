// ONLYOFFICE で開く (0239): the editor's settings for one document of a
// 仕入れ (pc_docs), signed for the document server. The app opens the editor
// page with them; the server reads the file from a link that lasts half a
// day and, once edited, sends it back to office-callback.
//
//   POST /office-editor {doc_id} → {data: {server, config}}
//   The settings carry the key of the 「品番から JAN を埋める」 plugin (0264):
//   this person, this document, for 12 hours from opening.
//   POST /office-editor {status: true} → {data: {configured, server, ok}} —
//     whether the editor is set up and answers (its /healthcheck), for the
//     app to show that its documents are edited there.
//
// Those who see orders may look; those who manage, receive or ship may edit.
import { callerMay } from "../_shared/ai_light.ts";
import { editorConfig, pluginKey, signJwt, withPluginKey } from "../_shared/office.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

const url = () => Deno.env.get("SUPABASE_URL") ?? "";
const service = () => Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const svc = () => ({ apikey: service(), Authorization: `Bearer ${service()}`, "Content-Type": "application/json" });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ message: "not found" }, 404);
  const server = (Deno.env.get("ONLYOFFICE_URL") ?? "").replace(/\/+$/, "");
  const secret = Deno.env.get("ONLYOFFICE_JWT_SECRET") ?? "";
  const body = await req.json().catch(() => ({})) as Record<string, unknown>;
  if (body.status === true) {
    if (!(await callerMay(req, "pc_can_view"))) return json({ message: "not permitted: purchase_order.view required" }, 403);
    if (!server || !secret) return json({ data: { configured: false, server: server || null, ok: false } });
    const ok = await fetch(`${server}/healthcheck`, { signal: AbortSignal.timeout(8000) })
      .then(async (r) => r.ok && (await r.text()).trim() === "true").catch(() => false);
    return json({ data: { configured: true, server, ok } });
  }
  if (!server || !secret) return json({ message: "office_not_configured" }, 503);
  if (!(await callerMay(req, "pc_can_view"))) return json({ message: "not permitted: purchase_order.view required" }, 403);
  const docId = Number(body.doc_id);
  if (!Number.isFinite(docId) || docId <= 0) return json({ message: "doc_id is required" }, 400);

  const who = await fetch(`${url()}/auth/v1/user`, {
    headers: { apikey: Deno.env.get("SUPABASE_ANON_KEY") ?? "", Authorization: req.headers.get("Authorization") ?? "" },
  }).then((r) => (r.ok ? r.json() : null)).catch(() => null) as Record<string, unknown> | null;
  if (!who?.id) return json({ message: "not signed in" }, 401);
  const meta = (who.user_metadata ?? {}) as Record<string, unknown>;
  const name = String(meta.name ?? meta.full_name ?? who.email ?? "").slice(0, 80) || "Chongko";

  const rows = await fetch(`${url()}/rest/v1/pc_docs?id=eq.${docId}&select=id,version,file_name,title,storage_path`, {
    headers: svc(),
  }).then((r) => (r.ok ? r.json() : [])).catch(() => []) as Record<string, unknown>[];
  const doc = rows[0];
  if (!doc) return json({ message: `document ${docId} not found` }, 404);

  const signed = await fetch(`${url()}/storage/v1/object/sign/procurement-files/${doc.storage_path}`, {
    method: "POST",
    headers: svc(),
    body: JSON.stringify({ expiresIn: 43200 }),
  }).then((r) => (r.ok ? r.json() : null)).catch(() => null) as { signedURL?: string } | null;
  if (!signed?.signedURL) return json({ message: "file not readable" }, 404);

  const edit = (await callerMay(req, "pc_can_edit")) || (await callerMay(req, "pc_can_ship")) ||
    (await callerMay(req, "pc_can_receive"));
  const lang = ["ja", "en", "zh"].includes(String(body.lang)) ? String(body.lang) : "ja";
  const config = editorConfig(
    { id: Number(doc.id), version: Number(doc.version), file_name: String(doc.file_name), title: doc.title as string | null },
    `${url()}/storage/v1${signed.signedURL}`,
    { id: String(who.id), name },
    edit,
    `${url()}/functions/v1/office-callback`,
    lang,
  );
  if (!config) return json({ message: "office_file_kind" }, 400);
  // The 「品番から JAN を埋める」 plugin's key: this person, this document,
  // for PLUGIN_KEY_HOURS (0264).
  const key = await pluginKey(String(who.id), Number(doc.id), secret);
  const full = withPluginKey(config, key, `${url()}/functions/v1/office-jan`);
  return json({ data: { server, config: { ...full, token: await signJwt(full, secret) } } });
});
