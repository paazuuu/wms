// 品番（JANから） (0257): the 品番 a JAN belongs to — what the system knows
// first (pc_codes_by_jan: the knowledge, the web before, suppliers' codes,
// past orders, the makers' catalogs), then, for the rest, the web (the AI
// with Google Search), a few at a time. A JAN names one product, so it is
// looked for more surely than a 品番 written a supplier's way; the 品番 found
// is set beside the file's to show the file is right (or not). What the web
// gave is kept (code_jan_save), so the same JAN is not looked for again.
// Before the AI, the shops' listings (0260): an item with the JAN that names
// the file's 品番 shows it right, without a token.
import type { Shop } from "./shop_jan.ts";

export type RevItem = { index: number; jan: string; code?: string | null; maker?: string | null; name?: string | null };

export type RevResult = {
  index: number;
  code: string | null;
  name: string | null;
  maker: string | null;
  source: string | null; // knowledge / web / supplier / order / catalog
  url: string | null;
  /** The file's 品番 against the one found: same, similar, different. */
  match: "same" | "similar" | "different" | null;
  /** Why there is none: no_jan, not_found, error, gave_up (0260). */
  miss: string | null;
};

export type RevDeps = {
  rpc: (name: string, body: unknown) => Promise<unknown>;
  search: (prompt: string) => Promise<string>;
};

export const revKey = (v: unknown) => String(v ?? "").normalize("NFKC").toUpperCase().replace(/[^A-Z0-9]/g, "");

/** How the file's 品番 stands against the one found. */
export function codeMatch(found: string | null, file: string | null | undefined): RevResult["match"] {
  if (!found) return null;
  const a = revKey(found), b = revKey(file);
  if (!b) return null;
  if (a === b) return "same";
  if (b.length >= 4 && (a.includes(b) || b.includes(a))) return "similar";
  return "different";
}

export function codeByJanPrompt(item: RevItem): string {
  return [
    "次のJANコード（13桁）の商品を、メーカー公式サイト・メーカーのカタログ・大手通販サイト（アスクル・モノタロウ・ヨドバシ・ビックカメラ・Amazon・楽天 など）でGoogle検索して調べ、" +
    "その商品の品番（メーカーの型番・品番）と商品名を答えてください。",
    "",
    `JANコード: ${item.jan}`,
    item.maker ? `メーカー（参考）: ${item.maker}` : null,
    // The file's 品番 is not given: the answer is set beside it afterwards
    // (codeMatch), and a search told it could only echo it back.
    "",
    "ルール:",
    "- そのJANコードの商品そのものの品番を答える。似た商品・同じシリーズの別の色やサイズの品番を答えない。",
    "- 確かめられないときは product_code を null にする。推測しない。",
    "- product_code はメーカーの書き方のまま（ハイフン・ドットも含める）。",
    "",
    "次のJSONだけを返す（説明文は不要）:",
    '{"product_code": "品番"またはnull, "product_name": "商品名"またはnull, "maker": "メーカー"またはnull, ' +
      '"source_url": "根拠のページのURL"またはnull, "confidence": 0から1, "note": "根拠を一言で（日本語）"}',
  ].filter((l) => l !== null).join("\n");
}

export function parseCodeAnswer(text: string): { code: string | null; name: string | null; maker: string | null; url: string | null; confidence: number | null; note: string | null } | null {
  const start = text.indexOf("{"), end = text.lastIndexOf("}");
  if (start < 0 || end <= start) return null;
  let j: Record<string, unknown>;
  try {
    j = JSON.parse(text.slice(start, end + 1));
  } catch (_) {
    return null;
  }
  const t = (v: unknown, max: number) =>
    typeof v === "string" && v.trim() && !/^(null|不明|なし)$/i.test(v.trim()) ? v.trim().slice(0, max) : null;
  const code = t(j.product_code, 80);
  return {
    code: code && revKey(code).length >= 3 ? code : null,
    name: t(j.product_name, 160),
    maker: t(j.maker, 80),
    url: typeof j.source_url === "string" && /^https?:\/\//.test(j.source_url) ? j.source_url : null,
    confidence: typeof j.confidence === "number" && j.confidence >= 0 && j.confidence <= 1 ? j.confidence : null,
    note: t(j.note, 300),
  };
}

/** Each item answered from what is known; at most [webLimit] of the rest go
 * to the web now, the others are left [pending] for the next call. */
export async function findCodesByJan(items: RevItem[], deps: RevDeps, webLimit = 8, parallel = 4,
  opts: { shop?: Shop | null; noWeb?: Set<number> } = {}): Promise<{
  results: RevResult[];
  pending: number[];
  web_error: string | null;
  asked: number[];
}> {
  const noWeb = opts.noWeb ?? new Set<number>();
  const out = new Map<number, RevResult>();
  for (let k = 0; k < items.length; k += 50) {
    const got = await deps.rpc("pc_codes_by_jan", {
      p: items.slice(k, k + 50).map((i) => ({ key: i.index, jan: i.jan, code: i.code ?? null })),
    });
    for (const r of (Array.isArray(got) ? got : []) as Record<string, unknown>[]) {
      const idx = Number(r.key);
      if (!Number.isFinite(idx)) continue;
      out.set(idx, {
        index: idx,
        code: typeof r.code === "string" ? r.code : null,
        name: typeof r.name === "string" ? r.name : null,
        maker: typeof r.maker === "string" ? r.maker : null,
        source: typeof r.source === "string" ? r.source : null,
        url: null,
        match: (r.match as RevResult["match"]) ?? null,
        miss: typeof r.miss === "string" ? r.miss : null,
      });
    }
  }
  const rest = items.filter((i) => /^\d{8,14}$/.test(i.jan) && !out.get(i.index)?.code && !noWeb.has(i.index));
  const now = rest.slice(0, webLimit);
  const pending = rest.slice(webLimit).map((i) => i.index);
  let webError: string | null = null;
  const keep: Record<string, unknown>[] = [];
  // The shops first: an item with this JAN naming the file's 品番.
  const viaAi: RevItem[] = [];
  for (const i of now) {
    if (opts.shop && i.code) {
      try {
        const h = await opts.shop.codeOf(i.jan, i.code);
        if (h) {
          out.set(i.index, { index: i.index, code: i.code, name: h.name, maker: i.maker ?? null, source: "shop", url: h.url, match: "same", miss: null });
          keep.push({ index: i.index, code: i.code, maker: i.maker ?? null, jan: i.jan, product_name: h.name, source_url: h.url, confidence: 0.9,
                      note: `${h.seller ?? "Yahoo!ショッピング"} の商品名に品番あり` });
          continue;
        }
      } catch (e) {
        webError = String((e as Error)?.message ?? e).slice(0, 300);
      }
    }
    viaAi.push(i);
  }
  const one = async (i: RevItem) => {
    try {
      const a = parseCodeAnswer(await deps.search(codeByJanPrompt(i)));
      out.set(i.index, {
        index: i.index, code: a?.code ?? null, name: a?.code ? a.name : null, maker: a?.maker ?? i.maker ?? null,
        source: a?.code ? "web" : null, url: a?.code ? a.url : null, match: codeMatch(a?.code ?? null, i.code),
        miss: a?.code ? null : "not_found",
      });
      if (a?.code) {
        keep.push({ index: i.index, code: a.code, maker: a.maker ?? i.maker ?? null, jan: i.jan, product_name: a.name,
                    source_url: a.url, confidence: a.confidence, note: a.note });
      }
    } catch (e) {
      webError = String((e as Error)?.message ?? e).slice(0, 300);
      out.set(i.index, { index: i.index, code: null, name: null, maker: null, source: null, url: null, match: null, miss: "error" });
    }
  };
  for (let k = 0; k < viaAi.length; k += parallel) {
    await Promise.all(viaAi.slice(k, k + parallel).map(one));
  }
  if (keep.length) await deps.rpc("code_jan_save", { p: keep });
  for (const i of items) {
    const gave = noWeb.has(i.index) ? "gave_up" : "not_found";
    if (!out.has(i.index)) {
      out.set(i.index, { index: i.index, code: null, name: null, maker: null, source: null, url: null, match: null,
                         miss: pending.includes(i.index) ? "pending" : gave });
    } else if (pending.includes(i.index)) out.get(i.index)!.miss = "pending";
    else if (!out.get(i.index)!.code && noWeb.has(i.index)) out.get(i.index)!.miss = "gave_up";
  }
  return { results: items.map((i) => out.get(i.index)!), pending, web_error: webError, asked: viaAi.map((i) => i.index) };
}
