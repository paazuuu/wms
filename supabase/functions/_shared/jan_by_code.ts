// JANs found on the web for a maker's 品番 (0223), for invoices that print
// only a maker and a 品番 (エコーマインド and others). The AI searches the
// maker's site, catalogs and large shops; an answer is kept only when it is
// a real JAN (its check digit adds up) and starts with one of the maker's own
// company prefixes as the JANs we already hold say (三菱鉛筆 4902778 …).
// Nothing is decided here: the app shows the JAN marked "AI検索" for a person
// to check against the invoice.
import { AiError, type ChosenKey, geminiSearch, resolveAiKey, type SpecDeps } from "./document_reader.ts";
import { type JanAnswer, type JanAsk, janLookupPrompt, parseJanAnswer } from "./jan_lookup_core.ts";

export { janLookupPrompt, parseJanAnswer } from "./jan_lookup_core.ts";
export type { JanAnswer, JanAsk } from "./jan_lookup_core.ts";

/** Each item looked up on the web, at most ten at a time; nothing is kept
 * here (code_jan_save keeps it). Keys as for names: the lookup key, then the
 * reading key; a key out of search quota is not asked again. */
export async function lookupJansByCode(items: JanAsk[], deps?: Partial<SpecDeps>): Promise<{
  search_unavailable: boolean;
  results: JanAnswer[];
}> {
  const d: SpecDeps = { resolve: resolveAiKey, search: geminiSearch, plain: async () => ({}), ...deps } as SpecDeps;
  const keys: ChosenKey[] = [await d.resolve(null, "spec_lookup")];
  const general = await d.resolve(null, "general");
  if (general.key && general.id !== keys[0].id) keys.push(general);
  const outOfSearch = new Set<number>();
  const results: JanAnswer[] = [];
  let stop: string | null = null;
  for (const item of items.slice(0, 10)) {
    const empty = (kind: string | null): JanAnswer => ({
      index: item.index, code: item.code, maker: item.maker ?? null, jan: null, product_name: null,
      source_url: null, confidence: null, note: null, error_kind: kind,
    });
    if (stop) {
      results.push(empty(stop));
      continue;
    }
    let done = false;
    for (let k = 0; k < keys.length && !done; k++) {
      if (outOfSearch.has(k) || !keys[k].key) continue;
      try {
        const { text } = await d.search(janLookupPrompt(item), "jan_lookup", keys[k]);
        const found = parseJanAnswer(text, item);
        results.push(found ? { ...found, error_kind: null } : empty("parse"));
        done = true;
      } catch (e) {
        const kind = e instanceof AiError ? e.kind : "other";
        if (kind === "quota") {
          outOfSearch.add(k);
          continue;
        }
        results.push(empty(kind));
        if (kind === "auth" || kind === "no_key" || kind === "limit") stop = kind;
        done = true;
      }
    }
    if (!done) {
      stop = keys.some((k) => k.key) ? "search_unavailable" : "no_key";
      results.push(empty(stop));
    }
  }
  return { search_unavailable: stop === "search_unavailable", results };
}
