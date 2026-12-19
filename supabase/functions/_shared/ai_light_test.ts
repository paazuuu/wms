import { assertEquals, assertRejects } from "jsr:@std/assert@1";
import { geminiLight, geminiSearchLight } from "./ai_light.ts";

// The spare key (0301): a call refused or limited with the chosen key is made
// again at once with the spare, and each failure is recorded under its own
// key. The network is stubbed; no key here is real.

type Seen = { gemini: string[]; calls: Record<string, unknown>[] };

// Put the real network and environment back after each test.
let restore = () => {};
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

function stub(opts: {
  chosen: { key_id: number; key: string } | null;
  spare: { key_id: number; key: string } | null;
  answer: (key: string) => Response;
}): Seen {
  const seen: Seen = { gemini: [], calls: [] };
  const realFetch = globalThis.fetch;
  const env = ["SUPABASE_URL", "SUPABASE_SERVICE_ROLE_KEY", "GEMINI_API_KEY"].map((n) => [n, Deno.env.get(n)] as const);
  restore = () => {
    globalThis.fetch = realFetch;
    for (const [n, v] of env) v === undefined ? Deno.env.delete(n) : Deno.env.set(n, v);
  };
  Deno.env.set("SUPABASE_URL", "https://db.test");
  Deno.env.set("SUPABASE_SERVICE_ROLE_KEY", "service-test");
  Deno.env.delete("GEMINI_API_KEY");
  globalThis.fetch = (async (input: string | URL | Request, init?: RequestInit) => {
    const url = String(input);
    const body = init?.body ? JSON.parse(String(init.body)) : null;
    if (url.endsWith("/rpc/ai_active_key")) return Response.json(opts.chosen);
    if (url.endsWith("/rpc/ai_fallback_key")) {
      return Response.json(opts.spare && opts.spare.key_id !== body?.p_except ? opts.spare : null);
    }
    if (url.endsWith("/rpc/ai_policy")) return Response.json({ light_model: "light-test", document_model: "doc-test" });
    if (url.endsWith("/ai_calls")) {
      seen.calls.push(body);
      return new Response(null, { status: 201 });
    }
    const key = new Headers(init?.headers).get("x-goog-api-key") ?? "";
    seen.gemini.push(key);
    return opts.answer(key);
  }) as typeof fetch;
  return seen;
}

const ok = (text: string) =>
  Response.json({ candidates: [{ content: { parts: [{ text }] } }], usageMetadata: { promptTokenCount: 3, candidatesTokenCount: 1 } });

test("a refused key: the same call goes on with the spare, and both are recorded", async () => {
  const seen = stub({
    chosen: { key_id: 6, key: "chosen-test" },
    spare: { key_id: 5, key: "spare-test" },
    answer: (k) => k === "chosen-test" ? new Response("API key not valid", { status: 400 }) : ok('{"a":1}'),
  });
  const got = await geminiLight([{ text: "x" }], {}, "t", true);
  assertEquals(got, { a: 1 });
  assertEquals(seen.gemini, ["chosen-test", "spare-test"]);
  assertEquals(seen.calls.map((c) => [c.key_id, c.ok, c.error_kind ?? null]), [[6, false, "auth"], [5, true, null]]);
  assertEquals(seen.calls[1].model, "doc-test");
});

test("limited (429): straight to the spare, without waiting on the chosen key", async () => {
  const seen = stub({
    chosen: { key_id: 6, key: "chosen-test" },
    spare: { key_id: 5, key: "spare-test" },
    answer: (k) => k === "chosen-test" ? new Response("spending cap", { status: 429 }) : ok("found"),
  });
  const started = Date.now();
  assertEquals(await geminiSearchLight("q", "t"), "found");
  assertEquals(seen.gemini, ["chosen-test", "spare-test"]);
  assertEquals(seen.calls[0].error_kind, "quota");
  assertEquals(Date.now() - started < 600, true);
});

test("the spare is the key in use (or there is none): the error stands", async () => {
  const seen = stub({
    chosen: { key_id: 5, key: "spare-test" },
    spare: { key_id: 5, key: "spare-test" },
    answer: () => new Response("PERMISSION_DENIED", { status: 403 }),
  });
  await assertRejects(() => geminiLight([{ text: "x" }], {}, "t", false), Error, "Gemini error 403");
  assertEquals(seen.gemini, ["spare-test"]);
  assertEquals(seen.calls.map((c) => c.key_id), [5]);
});

test("the spare fails too: one try each, then the error", async () => {
  const seen = stub({
    chosen: { key_id: 6, key: "chosen-test" },
    spare: { key_id: 5, key: "spare-test" },
    answer: () => new Response("API key not valid", { status: 401 }),
  });
  await assertRejects(() => geminiLight([{ text: "x" }], {}, "t", false), Error, "Gemini error 401");
  assertEquals(seen.gemini, ["chosen-test", "spare-test"]);
});

test("a bad request is not the key's fault: no spare", async () => {
  const seen = stub({
    chosen: { key_id: 6, key: "chosen-test" },
    spare: { key_id: 5, key: "spare-test" },
    answer: () => new Response("bad schema", { status: 400 }),
  });
  await assertRejects(() => geminiLight([{ text: "x" }], {}, "t", false), Error, "Gemini error 400");
  assertEquals(seen.gemini, ["chosen-test"]);
});

test("no key chosen and no server key: the spare is used", async () => {
  const seen = stub({ chosen: null, spare: { key_id: 5, key: "spare-test" }, answer: () => ok('{"b":2}') });
  assertEquals(await geminiLight([{ text: "x" }], {}, "t", false), { b: 2 });
  assertEquals(seen.gemini, ["spare-test"]);
  assertEquals(seen.calls.map((c) => [c.key_id, c.error_kind ?? null]), [[null, "no_key"], [5, null]]);
});

test("no key at all: the error says so", async () => {
  const seen = stub({ chosen: null, spare: null, answer: () => ok("{}") });
  await assertRejects(() => geminiLight([{ text: "x" }], {}, "t", false), Error, "GEMINI_API_KEY is not set");
  assertEquals(seen.gemini, []);
});
