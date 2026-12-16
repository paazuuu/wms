// AIの記憶 (Hindsight): each order's record kept as a memory, and questions
// answered from them — "how did the 10/16 order with 新東光 end?", "which
// orders are still waiting for goods?".
//
// Hindsight (MIT, https://github.com/hindsightai/hindsight) runs beside
// ONLYOFFICE on the VPS (deploy/cloudflare), behind a gate that asks for
// HINDSIGHT_TOKEN. The app writes each order's record (in Japanese, from
// what the order shows: its suppliers and steps, every product through the
// steps, what does not add up, the money, the shipments) and this function
// keeps it — one memory per order, replaced as the order moves on.
//
//   POST /order-memory {mode: "status"}                → {data: {configured}}
//   POST /order-memory {mode: "retain", order_id, order_no, text, tags?}
//                                                      → {data: {kept: true}}
//   POST /order-memory {mode: "ask", question, order_no?}
//                                                      → {data: {answer, facts}}
//
// Secrets: HINDSIGHT_URL (https://memory.example.com), HINDSIGHT_TOKEN,
// HINDSIGHT_BANK (default wms-orders).

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

const supabaseUrl = () => Deno.env.get("SUPABASE_URL") ?? "";

/** A database function called as the person calling: its answer, or null. */
async function callerRpc(req: Request, name: string, body: unknown): Promise<unknown> {
  try {
    const r = await fetch(`${supabaseUrl()}/rest/v1/rpc/${name}`, {
      method: "POST",
      headers: {
        apikey: Deno.env.get("SUPABASE_ANON_KEY") ?? "",
        Authorization: req.headers.get("Authorization") ?? "",
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    });
    return r.ok ? await r.json() : null;
  } catch (_) {
    return null;
  }
}

export type MemoryConfig = { url: string; token: string; bank: string };

export function memoryConfig(env: (k: string) => string | undefined): MemoryConfig | null {
  const url = (env("HINDSIGHT_URL") ?? "").trim().replace(/\/+$/, "");
  if (!/^https?:\/\//.test(url)) return null;
  return { url, token: (env("HINDSIGHT_TOKEN") ?? "").trim(), bank: (env("HINDSIGHT_BANK") ?? "").trim() || "wms-orders" };
}

/** What the memory bank is told it is for. */
export const BANK_MISSION =
  "あなたは当社の仕入れ・出荷の記録係です。記憶にある注文の記録（発注・仕入先の返信・最終案・正式発注・請求と支払・納品・パレット・出庫・インボイス）" +
  "だけを根拠に答えてください。注文番号・仕入先・日付・数量・金額は記録のとおりに示し、推測で補わないこと。" +
  "記録にないことは「記録にありません」と答えること。質問と同じ言語（日本語・中国語・英語）で、簡潔に答えること。";

/** The tag that keeps one order's memory apart. */
export const orderTag = (orderNo: string) => `order:${orderNo.trim()}`;

export function retainBody(p: { orderId: number; orderNo: string; text: string; tags?: string[]; at?: string }) {
  return {
    async: true,
    items: [{
      content: p.text,
      timestamp: p.at ?? new Date().toISOString(),
      context: "WMS 注文の記録（発注からインボイスまで）",
      document_id: `order-${p.orderId}`,
      update_mode: "replace",
      metadata: { order_no: p.orderNo, order_id: String(p.orderId) },
      tags: [orderTag(p.orderNo), ...(p.tags ?? []).filter((t) => typeof t === "string" && t.length > 0 && t.length <= 80).slice(0, 20)],
    }],
  };
}

export function reflectBody(question: string, orderNo?: string | null) {
  return {
    query: question,
    budget: "mid",
    ...(orderNo ? { tags: [orderTag(orderNo)], tags_match: "any" } : {}),
  };
}

type Fetch = (url: string, init: RequestInit) => Promise<Response>;

async function hs(cfg: MemoryConfig, f: Fetch, method: string, path: string, body?: unknown): Promise<unknown> {
  const r = await f(`${cfg.url}${path}`, {
    method,
    headers: { "Content-Type": "application/json", ...(cfg.token ? { Authorization: `Bearer ${cfg.token}` } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(120_000),
  });
  const text = await r.text();
  if (!r.ok) throw new Error(`memory ${r.status}: ${text.slice(0, 300)}`);
  try {
    return text ? JSON.parse(text) : null;
  } catch (_) {
    return text;
  }
}

let bankReady = false;

/** The bank made (or its mission brought up to date), once per start. */
export async function ensureBank(cfg: MemoryConfig, f: Fetch) {
  if (bankReady) return;
  await hs(cfg, f, "PUT", `/v1/default/banks/${encodeURIComponent(cfg.bank)}`, {
    name: "WMS 注文の記録",
    reflect_mission: BANK_MISSION,
  });
  bankReady = true;
}

export async function handle(req: Request, body: Record<string, unknown>, cfg: MemoryConfig | null, f: Fetch,
  may: (name: string, args: unknown) => Promise<unknown>): Promise<Response> {
  if (body.mode === "status") return json({ data: { configured: cfg !== null } });
  if (!(await may("pc_can_view", {}))) return json({ message: "not permitted: purchase_order.view required" }, 403);
  if (!cfg) return json({ message: "memory_not_configured" }, 503);
  if (body.mode === "retain") {
    const orderId = Number(body.order_id);
    const orderNo = String(body.order_no ?? "").slice(0, 40);
    const text = String(body.text ?? "").slice(0, 60_000);
    if (!Number.isFinite(orderId) || !orderNo || !text.trim()) return json({ message: "order_id, order_no and text are required" }, 400);
    // Only an order the person may see is kept for them.
    const seen = await may("pc_order_get", { p_id: orderId });
    if (!seen) return json({ message: "not permitted: order" }, 403);
    await ensureBank(cfg, f);
    await hs(cfg, f, "POST", `/v1/default/banks/${encodeURIComponent(cfg.bank)}/memories`,
      retainBody({ orderId, orderNo, text, tags: Array.isArray(body.tags) ? body.tags as string[] : [] }));
    return json({ data: { kept: true } });
  }
  if (body.mode === "ask") {
    const question = String(body.question ?? "").trim().slice(0, 2000);
    if (!question) return json({ message: "question is required" }, 400);
    const orderNo = body.order_no ? String(body.order_no).slice(0, 40) : null;
    await ensureBank(cfg, f);
    const r = await hs(cfg, f, "POST", `/v1/default/banks/${encodeURIComponent(cfg.bank)}/reflect`, reflectBody(question, orderNo)) as
      Record<string, unknown> | null;
    const facts = Array.isArray(r?.based_on)
      ? (r!.based_on as unknown[]).map((x) => (typeof x === "string" ? x : String((x as Record<string, unknown>)?.text ?? ""))).filter((x) => x)
      : [];
    return json({ data: { answer: String(r?.text ?? ""), facts: facts.slice(0, 20) } });
  }
  return json({ message: "mode is required" }, 400);
}

if (import.meta.main) {
  Deno.serve(async (req) => {
    if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
    if (req.method !== "POST") return json({ message: "not found" }, 404);
    try {
      const body = await req.json().catch(() => ({})) as Record<string, unknown>;
      return await handle(req, body, memoryConfig((k) => Deno.env.get(k)), fetch, (name, args) => callerRpc(req, name, args));
    } catch (e) {
      return json({ message: String((e as Error)?.message ?? e).slice(0, 400) }, 502);
    }
  });
}
