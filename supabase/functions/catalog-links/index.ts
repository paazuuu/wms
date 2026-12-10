// カタログのリンク確認 (0261): every maker site and web catalog kept, asked
// for its page, and what it answered kept (catalog_link_status_save) — so the
// catalog page can show the ones that are gone (404) or do not answer.
//
//   POST /catalog-links {} → {data: {checked, broken: [{type, id, url, status, error}]}}
//
// Those who may see catalogs may check them. Only https / http addresses of
// a host name are asked; each gets 12 seconds.
import { callerMay, callerRpc } from "../_shared/ai_light.ts";
import { checkLink, linkBroken } from "../_shared/link_check.ts";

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
  if (!(await callerMay(req, "catalog_can_view"))) return json({ message: "not permitted: catalog view required" }, 403);
  const links = await callerRpc(req, "catalog_links", {});
  const list = (Array.isArray(links) ? links : []) as { type: string; id: number; url: string }[];
  const results: { type: string; id: number; url: string; status: number | null; error: string | null }[] = [];
  const parallel = 8;
  for (let k = 0; k < list.length; k += parallel) {
    const part = await Promise.all(list.slice(k, k + parallel).map(async (l) => ({ ...l, ...(await checkLink(l.url)) })));
    results.push(...part);
  }
  await callerRpc(req, "catalog_link_status_save", {
    p: results.map((r) => ({ type: r.type, id: r.id, status: r.status, error: r.error })),
  });
  return json({ data: { checked: results.length, broken: results.filter((r) => linkBroken(r.status, r.error)) } });
});
