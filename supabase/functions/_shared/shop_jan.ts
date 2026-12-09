// 品番 ⇄ JAN from shops' own listings, without the AI (0260): the
// Yahoo!ショッピング 商品検索API (v3 itemSearch), which lists, for each item a
// shop sells, its name and its JAN (janCode) — ビックカメラ, Joshin, コジマ
// and many others sell there. An official API: no page is scraped, an
// answer takes well under a second and costs no tokens.
//
//   品番 → JAN: the 品番 (and maker) searched; of the items whose name holds
//   the 品番 as a word of its own (LP2RF-8EF-L, not LP2RF-8EF-LB), the JAN
//   most of them give, when they do not disagree.
//   JAN → 品番: the JAN searched; the file's 品番 is shown right when an
//   item with that JAN holds it in its name.
//
// The key (a Client ID from Yahoo!デベロッパーネットワーク) is the Edge
// Function secret YAHOO_SHOPPING_APP_ID; without it nothing is asked.

export type ShopHit = { name: string; jan: string | null; url: string | null; seller: string | null };

export type ShopJan = { jan: string; name: string; url: string | null; seller: string | null; votes: number; of: number };

/** A 品番 as a key: NFKC, upper case, letters and digits only. */
export const shopKey = (v: unknown) => String(v ?? "").normalize("NFKC").toUpperCase().replace(/[^A-Z0-9]/g, "");

/** Whether a 13-digit JAN's last digit checks. */
export function shopJanOk(j: string): boolean {
  if (!/^\d{13}$/.test(j)) return false;
  const d = [...j].map(Number);
  const sum = d.slice(0, 12).reduce((a, x, i) => a + x * (i % 2 ? 3 : 1), 0);
  return (10 - (sum % 10)) % 10 === d[12];
}

/** The words of an item's name that may be a 品番 (letters, digits and the
 * marks a 品番 is written with), each as a key. */
export function codeWords(name: string): string[] {
  return String(name ?? "").normalize("NFKC").toUpperCase()
    .split(/[^A-Z0-9\-._/]+/)
    .map(shopKey)
    .filter((w) => w.length >= 3);
}

/** Whether [name] holds [code] as a word of its own. */
export function nameHoldsCode(name: string, code: string): boolean {
  const k = shopKey(code);
  return k.length >= 4 && codeWords(name).includes(k);
}

/** The JAN of [code] from the items found: those naming it as a word of
 * their own, the JAN most give — none when two JANs are as common. */
export function janFromHits(code: string, hits: ShopHit[]): ShopJan | null {
  const named = hits.filter((h) => h.jan && shopJanOk(h.jan) && nameHoldsCode(h.name, code));
  if (!named.length) return null;
  const votes = new Map<string, ShopHit[]>();
  for (const h of named) votes.set(h.jan!, [...(votes.get(h.jan!) ?? []), h]);
  const ranked = [...votes.entries()].sort((a, b) => b[1].length - a[1].length);
  if (ranked.length > 1 && ranked[0][1].length === ranked[1][1].length) return null;
  const [jan, list] = ranked[0];
  return { jan, name: list[0].name, url: list[0].url, seller: list[0].seller, votes: list.length, of: named.length };
}

/** The item with [jan] that names [code], when one does. */
export function codeFromHits(jan: string, code: string | null | undefined, hits: ShopHit[]): ShopHit | null {
  if (!code) return null;
  return hits.find((h) => (!h.jan || h.jan === jan) && nameHoldsCode(h.name, code)) ?? null;
}

/** The items Yahoo!ショッピング gives for a word or a JAN. */
export async function yahooItems(
  appId: string,
  ask: { query?: string; jan?: string },
  fetchFn: (url: string) => Promise<Response> = (u) => fetch(u, { signal: AbortSignal.timeout(10_000) }),
): Promise<ShopHit[]> {
  const q = new URLSearchParams({ appid: appId, results: "30" });
  if (ask.query) q.set("query", ask.query.slice(0, 100));
  if (ask.jan) q.set("jan_code", ask.jan);
  const res = await fetchFn(`https://shopping.yahooapis.jp/ShoppingWebService/V3/itemSearch?${q}`);
  if (!res.ok) throw new Error(`Yahoo!ショッピング ${res.status}: ${(await res.text()).slice(0, 200)}`);
  const body = await res.json() as { hits?: Record<string, unknown>[] };
  return (Array.isArray(body.hits) ? body.hits : []).map((h) => ({
    name: String(h.name ?? ""),
    jan: typeof h.janCode === "string" && h.janCode ? h.janCode.replace(/[^0-9]/g, "") : null,
    url: typeof h.url === "string" ? h.url : null,
    seller: h.seller && typeof h.seller === "object" ? String((h.seller as Record<string, unknown>).name ?? "") || null : null,
  }));
}

export type Shop = {
  /** 品番 (and maker) → its JAN. */
  janOf: (code: string, maker?: string | null) => Promise<ShopJan | null>;
  /** JAN → the item that names [code], when one does. */
  codeOf: (jan: string, code?: string | null) => Promise<ShopHit | null>;
};

/** The shop lookups with Yahoo!ショッピング, one request at a time with a
 * pause between (the API asks callers not to hurry it); null without a key. */
export function yahooShop(appId: string | null | undefined, fetchFn?: (url: string) => Promise<Response>, gapMs = 1000): Shop | null {
  if (!appId) return null;
  let last = 0;
  const wait = async () => {
    const d = last + gapMs - Date.now();
    if (d > 0) await new Promise((r) => setTimeout(r, d));
    last = Date.now();
  };
  return {
    janOf: async (code, maker) => {
      await wait();
      let hit = janFromHits(code, await yahooItems(appId, { query: [maker, code].filter(Boolean).join(" ") }, fetchFn));
      if (!hit && maker) {
        await wait();
        hit = janFromHits(code, await yahooItems(appId, { query: code }, fetchFn));
      }
      return hit;
    },
    codeOf: async (jan, code) => {
      if (!code) return null;
      await wait();
      return codeFromHits(jan, code, await yahooItems(appId, { jan }, fetchFn));
    },
  };
}
