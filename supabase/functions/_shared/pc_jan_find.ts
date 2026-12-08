// 品番 → JAN for the lines of a procurement file (0238): what is known here
// first — our products, the codes suppliers use, what a person confirmed
// before, the makers' catalogs, what the web gave before (jans_by_code) —
// then, for the rest, the web (the AI with Google Search), a few at a time.
// A 品番 looked for lately and not found is not looked for again. What the
// web gave (or did not) is kept (code_jan_save) when the caller may.
import { janLookupPrompt, parseJanAnswer } from "./jan_lookup_core.ts";

export type FindItem = { index: number; code: string; maker?: string | null; name?: string | null };

export type FindResult = {
  index: number;
  jan: string | null;
  source: string | null; // library / supplier / history / catalog / web
  url: string | null;
  note: string | null;
  /** The product's name, as the web page gave it. */
  name?: string | null;
  /** Why there is none: not_found, recent_miss, no_code, error. */
  miss: string | null;
};

export type FindDeps = {
  rpc: (name: string, body: unknown) => Promise<unknown>;
  search: (prompt: string) => Promise<string>;
};

const key = (code: string) => code.normalize("NFKC").toUpperCase().replace(/[^A-Z0-9]/g, "");

/** Each item answered; at most [webLimit] go to the web, the others are
 * left [pending] for the next call. */
export async function findJans(items: FindItem[], deps: FindDeps, webLimit = 8, parallel = 4): Promise<{
  results: FindResult[];
  pending: number[];
  web_error: string | null;
}> {
  const out = new Map<number, FindResult>();
  const ask = items.filter((i) => key(i.code).length >= 3);
  for (const i of items) {
    if (key(i.code).length < 3) out.set(i.index, { index: i.index, jan: null, source: null, url: null, note: null, miss: "no_code" });
  }
  const local = await deps.rpc("jans_by_code", { p: ask.map((i) => ({ key: i.index, code: i.code, maker: i.maker ?? null })) });
  for (const r of (Array.isArray(local) ? local : []) as Record<string, unknown>[]) {
    const idx = Number(r.key);
    if (!Number.isFinite(idx) || typeof r.jan !== "string") continue;
    out.set(idx, { index: idx, jan: r.jan, source: String(r.source ?? "library"), url: null, note: null, miss: null });
  }
  let rest = ask.filter((i) => !out.has(i.index));
  const misses = await deps.rpc("code_jan_recent_misses", {
    p: rest.map((i) => ({ key: i.index, code: i.code, maker: i.maker ?? "" })),
    p_days: 30,
  });
  const missed = new Set((Array.isArray(misses) ? misses : []).map((v) => Number(v)));
  for (const i of rest.filter((i) => missed.has(i.index))) {
    out.set(i.index, { index: i.index, jan: null, source: null, url: null, note: null, miss: "recent_miss" });
  }
  rest = rest.filter((i) => !missed.has(i.index));
  const now = rest.slice(0, webLimit);
  const pending = rest.slice(webLimit).map((i) => i.index);
  const prefixes = new Map<string, string[]>();
  for (const m of new Set(now.map((i) => i.maker ?? "").filter((m) => m))) {
    const p = await deps.rpc("maker_jan_prefixes", { p_maker: m });
    prefixes.set(m, Array.isArray(p) ? p.map(String) : []);
  }
  let webError: string | null = null;
  const keep: Record<string, unknown>[] = [];
  const one = async (i: FindItem) => {
    const ask = { index: i.index, code: i.code, maker: i.maker ?? null, name: i.name ?? null, prefixes: prefixes.get(i.maker ?? "") ?? [] };
    try {
      const found = parseJanAnswer(await deps.search(janLookupPrompt(ask)), ask);
      out.set(i.index, {
        index: i.index, jan: found?.jan ?? null, source: found?.jan ? "web" : null, url: found?.source_url ?? null,
        note: found?.note ?? null, miss: found?.jan ? null : "not_found", name: found?.jan ? found.product_name ?? null : null,
      });
      if (found) keep.push(found);
    } catch (e) {
      webError = String((e as Error)?.message ?? e).slice(0, 300);
      out.set(i.index, { index: i.index, jan: null, source: null, url: null, note: null, miss: "error" });
    }
  };
  for (let k = 0; k < now.length; k += parallel) {
    await Promise.all(now.slice(k, k + parallel).map(one));
  }
  if (keep.length) await deps.rpc("code_jan_save", { p: keep });
  return {
    results: items.filter((i) => out.has(i.index)).map((i) => out.get(i.index)!),
    pending,
    web_error: webError,
  };
}
