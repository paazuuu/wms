import { assertEquals } from "jsr:@std/assert@1";
import { handle, memoryConfig, reflectBody, retainBody } from "./index.ts";

const req = new Request("http://x/order-memory", { method: "POST" });

function fakeFetch(calls: { url: string; method: string; body: unknown; auth: string | null }[], reply: unknown = {}) {
  return (url: string, init: RequestInit) => {
    calls.push({
      url,
      method: String(init.method),
      body: init.body ? JSON.parse(String(init.body)) : undefined,
      auth: new Headers(init.headers).get("Authorization"),
    });
    return Promise.resolve(new Response(JSON.stringify(reply), { status: 200 }));
  };
}

Deno.test("no HINDSIGHT_URL: not set up", async () => {
  assertEquals(memoryConfig(() => undefined), null);
  const r = await handle(req, { mode: "status" }, null, fakeFetch([]), () => Promise.resolve(true));
  assertEquals((await r.json()).data.configured, false);
  const a = await handle(req, { mode: "ask", question: "?" }, null, fakeFetch([]), () => Promise.resolve(true));
  assertEquals(a.status, 503);
});

Deno.test("an order kept as one memory, replaced as it moves on, tagged by its number", async () => {
  const cfg = memoryConfig((k) => ({ HINDSIGHT_URL: "https://memory.test/", HINDSIGHT_TOKEN: "t0k" } as Record<string, string>)[k])!;
  assertEquals(cfg, { url: "https://memory.test", token: "t0k", bank: "wms-orders" });
  const calls: { url: string; method: string; body: unknown; auth: string | null }[] = [];
  const r = await handle(req, { mode: "retain", order_id: 31, order_no: "OD-000031", text: "注文 OD-000031 …", tags: ["supplier:テスト通商"] }, cfg,
    fakeFetch(calls), () => Promise.resolve({ id: 31 }));
  assertEquals(r.status, 200);
  assertEquals(calls.map((c) => `${c.method} ${c.url}`), [
    "PUT https://memory.test/v1/default/banks/wms-orders",
    "POST https://memory.test/v1/default/banks/wms-orders/memories",
  ]);
  assertEquals(calls[1].auth, "Bearer t0k");
  const item = (calls[1].body as { items: Record<string, unknown>[] }).items[0];
  assertEquals([item.document_id, item.update_mode, item.tags], ["order-31", "replace", ["order:OD-000031", "supplier:テスト通商"]]);
});

Deno.test("an order the person may not see is not kept", async () => {
  const cfg = memoryConfig(() => "https://memory.test")!;
  const r = await handle(req, { mode: "retain", order_id: 9, order_no: "OD-9", text: "x" }, cfg, fakeFetch([]),
    (name) => Promise.resolve(name === "pc_can_view" ? true : null));
  assertEquals(r.status, 403);
});

Deno.test("a question answered from the memories, of one order or of all", async () => {
  assertEquals(reflectBody("どうなった？", "OD-1"), { query: "どうなった？", budget: "mid", tags: ["order:OD-1"], tags_match: "any" });
  assertEquals(reflectBody("未納は？"), { query: "未納は？", budget: "mid" });
  const cfg = memoryConfig(() => "https://memory.test")!;
  const calls: { url: string; method: string; body: unknown; auth: string | null }[] = [];
  const r = await handle(req, { mode: "ask", question: "未納は？" }, cfg, fakeFetch(calls, { text: "OD-1 は 400 個が未納です", based_on: [{ text: "OD-1: 未納 400" }] }),
    () => Promise.resolve(true));
  assertEquals((await r.json()).data, { answer: "OD-1 は 400 個が未納です", facts: ["OD-1: 未納 400"] });
  assertEquals(retainBody({ orderId: 1, orderNo: "OD-1", text: "t", at: "2026-12-16T00:00:00Z" }).items[0].timestamp, "2026-12-16T00:00:00Z");
});
