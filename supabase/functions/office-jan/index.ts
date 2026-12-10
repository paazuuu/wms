// 品番から JAN を埋める (0264): the ONLYOFFICE plugin's button asks here for
// the JANs of the 品番 on the sheet. Only what is known already is answered
// (the knowledge, our products, suppliers' codes, earlier files, the
// catalogs, the web before — office_known_jans): at once, nothing written,
// nothing asked of the web; the rest is looked for when the sheet is read
// into Chongko.
//
//   POST /office-jan {token, items: [{key, code, maker}]}
//     → {data: {results: [{key, jan, source}], asked, until}}
//
// The plugin has no Supabase sign-in: [token] is the key office-editor gave
// the editor (signed with the shared secret, for one person and 12 hours).
// The rights checked are that person's.
import { readPluginKey } from "../_shared/office.ts";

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

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ message: "not found" }, 404);
  const secret = Deno.env.get("ONLYOFFICE_JWT_SECRET") ?? "";
  if (!secret) return json({ message: "office_not_configured" }, 503);
  const body = await req.json().catch(() => ({})) as Record<string, unknown>;
  const who = await readPluginKey(body.token, secret);
  if (!who) return json({ message: "plugin_key_expired" }, 401);
  const items = (Array.isArray(body.items) ? body.items : [])
    .filter((i): i is Record<string, unknown> => !!i && typeof i === "object")
    .slice(0, 2000)
    .map((i) => ({
      key: Number.isFinite(Number(i.key)) ? Number(i.key) : null,
      code: String(i.code ?? "").slice(0, 80),
      maker: i.maker ? String(i.maker).slice(0, 80) : null,
    }))
    .filter((i) => i.key !== null && i.code.trim() !== "");
  if (!items.length) return json({ data: { results: [], asked: 0 } });
  const r = await fetch(`${url()}/rest/v1/rpc/office_known_jans`, {
    method: "POST",
    headers: { apikey: service(), Authorization: `Bearer ${service()}`, "Content-Type": "application/json" },
    body: JSON.stringify({ p_user: who.user, p: items }),
  });
  if (!r.ok) {
    const t = await r.text();
    return json({ message: /not permitted/.test(t) ? "not permitted: purchase_order.view required" : t.slice(0, 200) },
      /not permitted/.test(t) ? 403 : 502);
  }
  const got = await r.json();
  const results = (Array.isArray(got) ? got : []).map((x: Record<string, unknown>) => ({
    key: Number(x.key), jan: String(x.jan ?? ""), source: String(x.source ?? ""),
  })).filter((x) => /^\d{8,14}$/.test(x.jan));
  return json({ data: { results, asked: items.length } });
});
