// A small, self-contained way to the AI (Gemini) for functions deployed on
// their own: the key chosen in AI設定 (else GEMINI_API_KEY), the model for
// documents or for the rest (AI設定), retries on overload, and each call
// recorded in ai_calls — as document_reader's gemini() does, without its
// weight.

const url = () => Deno.env.get("SUPABASE_URL") ?? "";
const service = () => Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

export type LightFailure = { kind: string; status: number | null; message: string };
let failures: LightFailure[] = [];
let fn = "unknown";

export function lightBegin(name: string) {
  fn = name;
  failures = [];
}
export function lightFailure(): LightFailure | null {
  return failures[0] ?? null;
}

async function rpc(name: string, body: unknown): Promise<unknown> {
  if (!url() || !service()) return null;
  try {
    const r = await fetch(`${url()}/rest/v1/rpc/${name}`, {
      method: "POST",
      headers: { apikey: service(), Authorization: `Bearer ${service()}`, "Content-Type": "application/json" },
      body: JSON.stringify(body),
    });
    return r.ok ? await r.json() : null;
  } catch (_) {
    return null;
  }
}

async function record(row: Record<string, unknown>) {
  if (row.ok === false) {
    failures.push({ kind: String(row.error_kind ?? "other"), status: (row.http_status as number) ?? null,
                    message: String(row.error ?? "").slice(0, 300) });
  }
  if (!url() || !service()) return;
  try {
    await fetch(`${url()}/rest/v1/ai_calls`, {
      method: "POST",
      headers: { apikey: service(), Authorization: `Bearer ${service()}`, "Content-Type": "application/json", Prefer: "return=minimal" },
      body: JSON.stringify({ function_name: fn, ...row }),
    });
  } catch (_) { /* the record is not worth failing for */ }
}

export function failureKind(status: number | null, body = ""): string {
  if (status === null) return "network";
  if (status === 401 || status === 403 || /API_KEY_INVALID|API key not valid|PERMISSION_DENIED/i.test(body)) return "auth";
  if (status === 402 || status === 429 || /RESOURCE_EXHAUSTED|quota|credits/i.test(body)) return "quota";
  if (status >= 500) return "overload";
  return "bad_request";
}

/** One call: [document] picks AI設定's model for documents. The JSON
 * answer, or an error. */
export async function geminiLight(parts: unknown[], schema: unknown, task: string, document: boolean): Promise<Record<string, unknown>> {
  const k = (await rpc("ai_active_key", { p_id: null })) as { key_id?: number; key?: string; model?: string } | null;
  const policy = (await rpc("ai_policy", {})) as Record<string, unknown> | Record<string, unknown>[] | null;
  const p = (Array.isArray(policy) ? policy[0] : policy) ?? {};
  const key = k?.key ?? Deno.env.get("GEMINI_API_KEY") ?? null;
  const model = (document ? p.document_model : p.light_model) as string | null ?? k?.model ??
    Deno.env.get("GEMINI_MODEL") ?? "gemini-3.5-flash";
  const keyId = k?.key_id ?? null;
  const started = Date.now();
  if (!key) {
    await record({ task, model, key_id: keyId, ok: false, error_kind: "no_key", error: "no API key is chosen or set", attempts: 0 });
    throw new Error("GEMINI_API_KEY is not set on the server.");
  }
  let res: Response | null = null;
  let attempts = 0;
  for (let i = 0; i < 4; i++) {
    attempts++;
    try {
      res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
        method: "POST",
        headers: { "Content-Type": "application/json", "x-goog-api-key": key },
        body: JSON.stringify({
          contents: [{ role: "user", parts }],
          generationConfig: { responseMimeType: "application/json", responseSchema: schema, temperature: 0 },
        }),
      });
    } catch (e) {
      await record({ task, model, key_id: keyId, ok: false, error_kind: "network", error: String(e), attempts,
                     latency_ms: Date.now() - started });
      throw new Error(`Gemini unreachable: ${e}`);
    }
    if (res.status !== 503 && res.status !== 429) break;
    if (i < 3) await new Promise((r) => setTimeout(r, 700 * (i + 1)));
  }
  if (!res || !res.ok) {
    const status = res?.status ?? null;
    const body = res ? await res.text() : "";
    await record({ task, model, key_id: keyId, ok: false, http_status: status, error_kind: failureKind(status, body),
                   error: body.slice(0, 500), attempts, latency_ms: Date.now() - started });
    throw new Error(`Gemini error ${status ?? "?"}: ${body.slice(0, 300)}`);
  }
  const body = await res.json();
  const usage = body?.usageMetadata ?? {};
  const text = body?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
  let parsed: Record<string, unknown> | null = null;
  try {
    parsed = JSON.parse(text);
  } catch (_) {
    parsed = null;
  }
  await record({ task, model, key_id: keyId, ok: parsed !== null, http_status: res.status, attempts,
                 latency_ms: Date.now() - started, input_tokens: usage.promptTokenCount ?? null,
                 output_tokens: usage.candidatesTokenCount ?? null,
                 ...(parsed === null ? { error_kind: "parse", error: String(text).slice(0, 500) } : {}) });
  return parsed ?? {};
}

/** One call with Google Search to ground it: the answer's text (JSON asked
 * for in the prompt, not by a schema, which search does not take). [strong]
 * uses the model for documents. */
export async function geminiSearchLight(prompt: string, task: string, strong = false): Promise<string> {
  const k = (await rpc("ai_active_key", { p_id: null })) as { key_id?: number; key?: string; model?: string } | null;
  const policy = (await rpc("ai_policy", {})) as Record<string, unknown> | Record<string, unknown>[] | null;
  const p = (Array.isArray(policy) ? policy[0] : policy) ?? {};
  const key = k?.key ?? Deno.env.get("GEMINI_API_KEY") ?? null;
  // [strong]: AI設定's model for documents — a stronger one, for what the
  // light model did not find.
  const model = ((strong ? p.document_model : p.light_model) as string | null) ?? k?.model ?? Deno.env.get("GEMINI_MODEL") ??
    "gemini-3.5-flash";
  const keyId = k?.key_id ?? null;
  const started = Date.now();
  if (!key) {
    await record({ task, model, key_id: keyId, ok: false, error_kind: "no_key", error: "no API key is chosen or set", attempts: 0 });
    throw new Error("GEMINI_API_KEY is not set on the server.");
  }
  let res: Response | null = null;
  let attempts = 0;
  for (let i = 0; i < 3; i++) {
    attempts++;
    try {
      res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
        method: "POST",
        headers: { "Content-Type": "application/json", "x-goog-api-key": key },
        body: JSON.stringify({
          contents: [{ role: "user", parts: [{ text: prompt }] }],
          tools: [{ google_search: {} }],
          generationConfig: { temperature: 0 },
        }),
      });
    } catch (e) {
      await record({ task, model, key_id: keyId, ok: false, error_kind: "network", error: String(e), attempts,
                     latency_ms: Date.now() - started });
      throw new Error(`Gemini unreachable: ${e}`);
    }
    if (res.status !== 503 && res.status !== 429) break;
    if (i < 2) await new Promise((r) => setTimeout(r, 900 * (i + 1)));
  }
  if (!res || !res.ok) {
    const status = res?.status ?? null;
    const body = res ? await res.text() : "";
    await record({ task, model, key_id: keyId, ok: false, http_status: status, error_kind: failureKind(status, body),
                   error: body.slice(0, 500), attempts, latency_ms: Date.now() - started });
    throw new Error(`Gemini error ${status ?? "?"}: ${body.slice(0, 300)}`);
  }
  const body = await res.json();
  const usage = body?.usageMetadata ?? {};
  const text = ((body?.candidates?.[0]?.content?.parts ?? []) as { text?: string }[]).map((x) => x.text ?? "").join("");
  await record({ task, model, key_id: keyId, ok: text.trim() !== "", http_status: res.status, attempts,
                 latency_ms: Date.now() - started, input_tokens: usage.promptTokenCount ?? null,
                 output_tokens: usage.candidatesTokenCount ?? null,
                 ...(text.trim() === "" ? { error_kind: "parse", error: "empty answer" } : {}) });
  return text;
}

/** A database function called as the person calling (their token): its
 * answer, or null when it failed (not permitted, …). */
export async function callerRpc(req: Request, name: string, body: unknown): Promise<unknown> {
  try {
    const r = await fetch(`${url()}/rest/v1/rpc/${name}`, {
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

/** Whether the person calling may [rpc] (a function answering true/false),
 * asked on their own token. */
export async function callerMay(req: Request, fnName: string): Promise<boolean> {
  try {
    const r = await fetch(`${url()}/rest/v1/rpc/${fnName}`, {
      method: "POST",
      headers: {
        apikey: Deno.env.get("SUPABASE_ANON_KEY") ?? "",
        Authorization: req.headers.get("Authorization") ?? "",
        "Content-Type": "application/json",
      },
      body: "{}",
    });
    return r.ok && (await r.json()) === true;
  } catch (_) {
    return false;
  }
}
