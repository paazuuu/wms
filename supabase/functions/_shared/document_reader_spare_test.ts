import { assertEquals, assertRejects } from "jsr:@std/assert@1";
import { aiPing, forgetAiKey, gemini } from "./document_reader.ts";

// The spare key (0301) in the full reader: a call refused or limited with the
// key in use is made again with the spare; a connection test, which names its
// key, is not. The network is stubbed; no key here is real.

let restore = () => {};

function stub(answer: (key: string) => Response): string[] {
  const used: string[] = [];
  const realFetch = globalThis.fetch;
  const env = ["SUPABASE_URL", "SUPABASE_SERVICE_ROLE_KEY", "GEMINI_API_KEY"].map((n) => [n, Deno.env.get(n)] as const);
  restore = () => {
    globalThis.fetch = realFetch;
    for (const [n, v] of env) v === undefined ? Deno.env.delete(n) : Deno.env.set(n, v);
    forgetAiKey();
  };
  Deno.env.set("SUPABASE_URL", "https://db.test");
  Deno.env.set("SUPABASE_SERVICE_ROLE_KEY", "service-test");
  Deno.env.delete("GEMINI_API_KEY");
  forgetAiKey();
  globalThis.fetch = (async (input: string | URL | Request, init?: RequestInit) => {
    const url = String(input);
    const body = init?.body ? JSON.parse(String(init.body)) : null;
    if (url.endsWith("/rpc/ai_active_key")) {
      return Response.json(body?.p_id ? { key_id: body.p_id, key: `key-${body.p_id}` } : { key_id: 6, key: "key-6" });
    }
    if (url.endsWith("/rpc/ai_fallback_key")) {
      return Response.json(body?.p_except === 5 ? null : { key_id: 5, key: "key-5" });
    }
    if (url.includes("/rest/v1/")) return Response.json(null);
    const key = new Headers(init?.headers).get("x-goog-api-key") ?? "";
    used.push(key);
    return answer(key);
  }) as typeof fetch;
  return used;
}

function test(name: string, fn: () => Promise<void>) {
  Deno.test(name, async () => {
    try {
      await fn();
    } finally {
      restore();
      restore = () => {};
    }
  });
}

const ok = (text: string) => Response.json({ candidates: [{ content: { parts: [{ text }] } }] });

test("gemini: a key not valid hands the call to the spare", async () => {
  const used = stub((k) => k === "key-6" ? new Response("API key not valid", { status: 400 }) : ok('{"a":1}'));
  assertEquals(await gemini([{ text: "x" }], {}, "t"), { a: 1 });
  assertEquals(used, ["key-6", "key-5"]);
});

test("gemini: an error that is not the key's stays an error", async () => {
  const used = stub(() => new Response("bad schema", { status: 400 }));
  await assertRejects(() => gemini([{ text: "x" }], {}, "t"));
  assertEquals(used, ["key-6"]);
});

test("a connection test tries only the key it names", async () => {
  const used = stub(() => new Response("API key not valid", { status: 401 }));
  const r = await aiPing(6);
  assertEquals([r.ok, r.error_kind, used], [false, "auth", ["key-6"]]);
});
