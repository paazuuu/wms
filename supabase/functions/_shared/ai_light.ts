// A small, self-contained way to the AI (Gemini) for functions deployed on
// their own: the key chosen in AI設定 (else GEMINI_API_KEY; the spare key
// when that one is refused or limited, 0301), the model for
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

/** A call to another AI (Claude, 0307) recorded as Gemini's are. */
export function lightRecord(row: Record<string, unknown>): Promise<void> {
  return record(row);
}

/** A database function called with the service key (null when it failed). */
export function serviceRpc(name: string, body: unknown): Promise<unknown> {
  return rpc(name, body);
}

export function failureKind(status: number | null, body = ""): string {
  if (status === null) return "network";
  if (status === 401 || status === 403 || /API_KEY_INVALID|API key not valid|PERMISSION_DENIED/i.test(body)) return "auth";
  if (status === 402 || status === 429 || /RESOURCE_EXHAUSTED|quota|credits/i.test(body)) return "quota";
  if (status >= 500) return "overload";
  return "bad_request";
}

type LightKey = { id: number | null; key: string | null; model: string | null };

/** The key chosen in AI設定 (it hands over to the spare while it is resting
 * after a refusal, 0301), else the server's GEMINI_API_KEY. */
async function chosenKey(): Promise<LightKey> {
  const k = (await rpc("ai_active_key", { p_id: null })) as { key_id?: number; key?: string; model?: string } | null;
  return { id: k?.key_id ?? null, key: k?.key ?? Deno.env.get("GEMINI_API_KEY") ?? null, model: k?.model ?? null };
}

/** The spare key (0301), unless it is the one that just failed. */
async function spareKey(except: number | null): Promise<LightKey | null> {
  const k = (await rpc("ai_fallback_key", { p_except: except })) as { key_id?: number; key?: string; model?: string } | null;
  return k?.key ? { id: k.key_id ?? null, key: k.key, model: k.model ?? null } : null;
}

/** Refused (not valid) or limited (spending cap, quota, rate limit): what
 * the spare key is for. */
const spareHelps = (kind: string) => kind === "auth" || kind === "quota";

/** One request to Gemini, retried on overload: with the chosen key, and —
 * when that key is refused or limited — once more at once with the spare
 * (0301). Each failure is recorded under its own key. */
async function send(
  task: string,
  modelFor: (k: LightKey) => string,
  payload: unknown,
  tries: number,
  wait: number,
): Promise<{ res: Response; key: LightKey; model: string; attempts: number; started: number }> {
  let key = await chosenKey();
  let spare: LightKey | null | undefined = undefined;
  for (let round = 0; round < 2; round++) {
    const model = modelFor(key);
    const started = Date.now();
    if (!key.key) {
      await record({ task, model, key_id: key.id, ok: false, error_kind: "no_key", error: "no API key is chosen or set", attempts: 0 });
      if (round === 0) {
        spare ??= await spareKey(key.id);
        if (spare) {
          key = spare;
          continue;
        }
      }
      throw new Error("GEMINI_API_KEY is not set on the server.");
    }
    let res: Response | null = null;
    let attempts = 0;
    for (let i = 0; i < tries; i++) {
      attempts++;
      try {
        res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
          method: "POST",
          headers: { "Content-Type": "application/json", "x-goog-api-key": key.key },
          body: JSON.stringify(payload),
        });
      } catch (e) {
        await record({ task, model, key_id: key.id, ok: false, error_kind: "network", error: String(e), attempts,
                       latency_ms: Date.now() - started });
        throw new Error(`Gemini unreachable: ${e}`);
      }
      if (res.status !== 503 && res.status !== 429) break;
      // Limited: no use waiting when there is a spare to go on with.
      if (res.status === 429 && round === 0) {
        spare ??= await spareKey(key.id);
        if (spare) break;
      }
      if (i < tries - 1) await new Promise((r) => setTimeout(r, wait * (i + 1)));
    }
    if (res && res.ok) return { res, key, model, attempts, started };
    const status = res?.status ?? null;
    const body = res ? await res.text() : "";
    const kind = failureKind(status, body);
    await record({ task, model, key_id: key.id, ok: false, http_status: status, error_kind: kind,
                   error: body.slice(0, 500), attempts, latency_ms: Date.now() - started });
    if (round === 0 && spareHelps(kind)) {
      spare ??= await spareKey(key.id);
      if (spare) {
        key = spare;
        continue;
      }
    }
    throw new Error(`Gemini error ${status ?? "?"}: ${body.slice(0, 300)}`);
  }
  throw new Error("Gemini error: no key left to try");
}

async function policy(): Promise<Record<string, unknown>> {
  const p = (await rpc("ai_policy", {})) as Record<string, unknown> | Record<string, unknown>[] | null;
  return (Array.isArray(p) ? p[0] : p) ?? {};
}

/** One call: [document] picks AI設定's model for documents. The JSON
 * answer, or an error. */
export async function geminiLight(parts: unknown[], schema: unknown, task: string, document: boolean): Promise<Record<string, unknown>> {
  const p = await policy();
  const { res, key, model, attempts, started } = await send(
    task,
    (k) => (document ? p.document_model : p.light_model) as string | null ?? k.model ?? Deno.env.get("GEMINI_MODEL") ?? "gemini-3.5-flash",
    { contents: [{ role: "user", parts }], generationConfig: { responseMimeType: "application/json", responseSchema: schema, temperature: 0 } },
    4,
    700,
  );
  const body = await res.json();
  const usage = body?.usageMetadata ?? {};
  const text = body?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
  let parsed: Record<string, unknown> | null = null;
  try {
    parsed = JSON.parse(text);
  } catch (_) {
    parsed = null;
  }
  await record({ task, model, key_id: key.id, ok: parsed !== null, http_status: res.status, attempts,
                 latency_ms: Date.now() - started, input_tokens: usage.promptTokenCount ?? null,
                 output_tokens: usage.candidatesTokenCount ?? null,
                 ...(parsed === null ? { error_kind: "parse", error: String(text).slice(0, 500) } : {}) });
  return parsed ?? {};
}

/** One call with Google Search to ground it: the answer's text (JSON asked
 * for in the prompt, not by a schema, which search does not take). [strong]
 * uses the model for documents — a stronger one, for what the light model
 * did not find. */
export async function geminiSearchLight(prompt: string, task: string, strong = false): Promise<string> {
  const p = await policy();
  const { res, key, model, attempts, started } = await send(
    task,
    (k) => ((strong ? p.document_model : p.light_model) as string | null) ?? k.model ?? Deno.env.get("GEMINI_MODEL") ?? "gemini-3.5-flash",
    { contents: [{ role: "user", parts: [{ text: prompt }] }], tools: [{ google_search: {} }], generationConfig: { temperature: 0 } },
    3,
    900,
  );
  const body = await res.json();
  const usage = body?.usageMetadata ?? {};
  const text = ((body?.candidates?.[0]?.content?.parts ?? []) as { text?: string }[]).map((x) => x.text ?? "").join("");
  await record({ task, model, key_id: key.id, ok: text.trim() !== "", http_status: res.status, attempts,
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
