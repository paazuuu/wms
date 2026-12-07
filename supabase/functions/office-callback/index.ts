// ONLYOFFICE から戻る (0239): the document server tells of an edited
// document. Only what is signed with the shared secret is believed. When the
// edit is ready (status 2: everyone has closed it; 6: saved by hand) the file
// is fetched from the document server, kept beside the version it came
// from, and recorded as the document's next version by whoever edited it.
// Called by the document server, not by a person: no Supabase sign-in.
import { callbackBody, editedName, fromServer, parseDocKey } from "../_shared/office.ts";

const url = () => Deno.env.get("SUPABASE_URL") ?? "";
const service = () => Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const svc = (extra: Record<string, string> = {}) => ({ apikey: service(), Authorization: `Bearer ${service()}`, ...extra });
const answer = (error: number) =>
  new Response(JSON.stringify({ error }), { headers: { "Content-Type": "application/json" } });
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

Deno.serve(async (req) => {
  if (req.method !== "POST") return answer(1);
  const server = (Deno.env.get("ONLYOFFICE_URL") ?? "").replace(/\/+$/, "");
  const secret = Deno.env.get("ONLYOFFICE_JWT_SECRET") ?? "";
  if (!server || !secret) return answer(1);
  const raw = await req.json().catch(() => ({})) as Record<string, unknown>;
  const body = await callbackBody(raw, req.headers.get("Authorization"), secret);
  if (!body) return answer(1);
  const status = Number(body.status);
  if (status !== 2 && status !== 6) return answer(0);
  const key = parseDocKey(body.key);
  if (!key || !fromServer(body.url, server)) return answer(1);

  const rows = await fetch(`${url()}/rest/v1/pc_docs?id=eq.${key.docId}&select=id,version,file_name,storage_path`, {
    headers: svc(),
  }).then((r) => (r.ok ? r.json() : [])).catch(() => []) as Record<string, unknown>[];
  const doc = rows[0];
  if (!doc || Number(doc.version) !== key.version) return answer(1);

  const file = await fetch(String(body.url)).catch(() => null);
  if (!file || !file.ok) return answer(1);
  const bytes = new Uint8Array(await file.arrayBuffer());
  const name = editedName(String(doc.file_name), body.filetype);
  const folder = String(doc.storage_path).split("/")[0];
  const safe = name.replace(/[^\w.\-]/g, "_");
  const path = `${folder}/office_${Date.now()}_${safe}`;
  const up = await fetch(`${url()}/storage/v1/object/procurement-files/${path}`, {
    method: "POST",
    headers: svc({ "Content-Type": file.headers.get("Content-Type") ?? "application/octet-stream" }),
    body: bytes,
  });
  if (!up.ok) return answer(1);
  const users = Array.isArray(body.users) ? body.users.map(String) : [];
  const actions = Array.isArray(body.actions) ? body.actions as Record<string, unknown>[] : [];
  const by = [...users, ...actions.map((a) => String(a?.userid ?? ""))].find((u) => UUID.test(u)) ?? null;
  const saved = await fetch(`${url()}/rest/v1/rpc/pc_doc_from_office`, {
    method: "POST",
    headers: svc({ "Content-Type": "application/json" }),
    body: JSON.stringify({ p_doc: key.docId, p_path: path, p_file_name: name, p_user: by }),
  });
  return answer(saved.ok ? 0 : 1);
});
