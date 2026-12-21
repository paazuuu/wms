// Claude (Anthropic) as a second AI (0307): tried when Gemini could not
// make the packing better (an error, no time, an answer not read), or
// chosen on its own. The key is the newest Claude key registered in AI設定
// (provider 'anthropic', read with the service key only), else the
// server's ANTHROPIC_API_KEY; none: Claude is not tried. The SDK is loaded
// only when there is a key, so a function never fails to start for it.
// Each call is recorded in ai_calls with the Gemini ones (key_id left
// empty: that column points at the Gemini keys; the model says Claude).

import { failureKind, lightRecord, serviceRpc } from "./ai_light.ts";

/** The model unless the key names another (AI設定's 「モデル」). */
export const CLAUDE_DEFAULT_MODEL = "claude-opus-5-5";

export type ClaudeKey = { id: number | null; key: string; model: string | null };

export async function claudeKey(): Promise<ClaudeKey | null> {
  const k = (await serviceRpc("ai_claude_key", {})) as { key_id?: number; key?: string; model?: string } | null;
  if (k?.key) return { id: k.key_id ?? null, key: k.key, model: k.model ?? null };
  const env = Deno.env.get("ANTHROPIC_API_KEY");
  return env ? { id: null, key: env, model: null } : null;
}

/** One request for a JSON answer in [schema] (structured outputs): low
 * effort, to be quick; given up at [timeoutMs]. Refused (stop_reason
 * refusal), cut off (max_tokens) or not JSON: an error. */
export async function claudeJson(
  key: ClaudeKey,
  prompt: string,
  schema: Record<string, unknown>,
  task: string,
  timeoutMs: number,
): Promise<Record<string, unknown>> {
  const model = key.model || CLAUDE_DEFAULT_MODEL;
  const started = Date.now();
  if (timeoutMs < 5000) throw new Error("timeout: no time left for Claude");
  try {
    const { default: Anthropic } = await import("npm:@anthropic-ai/sdk@1.18.0");
    const client = new Anthropic({ apiKey: key.key, timeout: timeoutMs, maxRetries: 1 });
    const res = await client.beta.messages.create({
      model,
      max_tokens: 16000,
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      output_config: { effort: "low", format: { type: "json_schema", schema } },
      messages: [{ role: "user", content: prompt }],
    } as never) as {
      stop_reason?: string;
      model?: string;
      content?: { type: string; text?: string }[];
      usage?: { input_tokens?: number; output_tokens?: number };
    };
    const text = (res.content ?? []).filter((b) => b.type === "text").map((b) => b.text ?? "").join("");
    let parsed: Record<string, unknown> | null = null;
    let why: string | null = null;
    if (res.stop_reason === "refusal") why = "refusal";
    else if (res.stop_reason === "max_tokens") why = "cut off at max_tokens";
    else {
      try {
        parsed = JSON.parse(text);
      } catch (_) {
        why = "not JSON";
      }
    }
    await lightRecord({
      task, model: res.model ?? model, key_id: null, ok: parsed !== null, http_status: 200, attempts: 1,
      latency_ms: Date.now() - started, input_tokens: res.usage?.input_tokens ?? null, output_tokens: res.usage?.output_tokens ?? null,
      ...(parsed === null ? { error_kind: why === "refusal" ? "refusal" : "parse", error: `Claude: ${why}: ${text.slice(0, 300)}` } : {}),
    });
    if (parsed === null) throw new Error(`Claude: ${why}`);
    return parsed;
  } catch (e) {
    const status = typeof (e as { status?: unknown })?.status === "number" ? (e as { status: number }).status : null;
    const message = String((e as Error)?.message ?? e);
    if (!message.startsWith("Claude:")) {
      const timedOut = /timed? ?out|abort/i.test(message);
      await lightRecord({
        task, model, key_id: null, ok: false, http_status: status,
        error_kind: timedOut ? "timeout" : failureKind(status, message), error: `Claude: ${message}`.slice(0, 500),
        attempts: 1, latency_ms: Date.now() - started,
      });
      throw new Error(timedOut ? `timeout: Claude did not answer in time` : `Claude error ${status ?? "?"}: ${message.slice(0, 300)}`);
    }
    throw e;
  }
}
