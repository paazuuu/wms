// 商品ナレッジ (0246): for each 品番, what the system knows — its JAN, name,
// weight and size — from its own knowledge first, then our products and the
// makers' catalogs (knowledge_lookup, which keeps what it finds), and only
// for what is still missing (the JAN or the weight) the web: the AI with
// Google Search, told to trust the maker's own pages and catalogs, the
// sites a person taught for that maker, and large shops. What the web gave
// (or that it gave nothing) is kept (knowledge_save), so the same 品番 is
// not looked for again.
import { validJan } from "./jan_lookup_core.ts";
import type { Shop } from "./shop_jan.ts";

export type KItem = {
  index: number;
  code: string;
  maker?: string | null;
  name?: string | null;
  jan?: string | null;
  /** The JAN the file gives for it (0261): a catalog line found by the
   * product's name with this JAN shows the file right. */
  file_jan?: string | null;
};

/** A catalog line whose text holds every word of the product's name (0261). */
export type KHint = { jan: string; code: string | null; line_text: string | null; catalog: string | null; maker_match: boolean };

export type KFact = {
  index: number;
  code: string | null;
  jan: string | null;
  name: string | null;
  maker: string | null;
  weight_g: number | null;
  width_mm: number | null;
  depth_mm: number | null;
  height_mm: number | null;
  size_text: string | null;
  catalog: string | null;
  page: string | null;
  source_url: string | null;
  /** Where each was found: jan / name / weight / size → knowledge, manual,
   * library, catalog, web, order. */
  sources: Record<string, string>;
  note: string | null;
  /** Why there is no JAN: no_code, not_found, pending, error, gave_up (the
   * stronger AI was asked lately and did not find it, 0260). */
  miss: string | null;
};

export type KDeps = {
  rpc: (name: string, body: unknown) => Promise<unknown>;
  search: (prompt: string) => Promise<string>;
};

export type KAnswer = {
  /** The outer carton (ケース・外箱, 0290): pieces in it, its size (cm),
   * its whole weight (kg) — for packing. */
  carton?: { pcs: number | null; l: number | null; w: number | null; h: number | null; kg: number | null } | null;
  jan: string | null;
  name: string | null;
  weight_g: number | null;
  width_mm: number | null;
  depth_mm: number | null;
  height_mm: number | null;
  size_text: string | null;
  source_url: string | null;
  confidence: number | null;
  note: string | null;
};

/** What the AI is asked for one 品番: its JAN (unless known), name, weight
 * and size, from sources that can be trusted — [sites] first. */
export function knowledgePrompt(item: KItem, sites: string[] = [], hints: KHint[] = []): string {
  return [
    "次の商品について、Google検索で信頼できる情報源（メーカー公式サイト・メーカーのカタログ・" +
    "大手通販サイト（アスクル・モノタロウ・ヨドバシ・ビックカメラ・Amazon など））を調べ、商品情報を答えてください。",
    sites.length ? `まず次のページ・サイトを優先して調べること: ${sites.slice(0, 8).join(" , ")}` : null,
    "",
    item.maker ? `メーカー: ${item.maker}` : null,
    `品番: ${item.code}`,
    item.jan ? `JANコード（分かっている）: ${item.jan}` : null,
    item.name && item.name !== item.code ? `品名（仕入先の書き方）: ${item.name}` : null,
    hints.length
      ? "参考: 当社が持つメーカーのカタログで、品名の語がすべて載っている行（同じ商品とは限らない。品番・色・サイズを必ず確かめる）:\n" +
        hints.slice(0, 5).map((h) => `- JAN ${h.jan}${h.code ? ` / ${h.code}` : ""}（${h.catalog ?? "カタログ"}）: ${(h.line_text ?? "").slice(0, 120)}`).join("\n")
      : null,
    "",
    "ルール:",
    "- 品番が完全に一致する商品（色・サイズ・入数まで同じ）の情報だけを答える。別の色・サイズの情報を答えない。",
    "- 確かめられない項目は null にする。推測しない。",
    "- jan は数字13桁（ハイフンなし）。weight_g は商品1個の重量（グラム、数値のみ。パッケージ込みしか分からなければその値で note に書く）。",
    "- サイズは商品本体の 幅・奥行・高さ（mm、数値のみ）。外箱・カートンのサイズではない。",
    "- 外箱（ケース・カートン・出荷用の段ボール）の情報がカタログ・公式サイトに載っていれば carton に入れる: pcs は1ケースの入数（商品の個数）、" +
      "l・w・h はケースの外寸（cm）、kg はケース1つの総重量（kg）。載っていなければ carton は null。小箱（10本入りの内箱など）とケースを取り違えない。",
    "",
    "次のJSONだけを返す（説明文は不要）:",
    '{"jan": "13桁"またはnull, "product_name": "商品名"またはnull, "weight_g": 数値またはnull, ' +
      '"width_mm": 数値またはnull, "depth_mm": 数値またはnull, "height_mm": 数値またはnull, ' +
      '"carton": {"pcs": 数値, "l": 数値, "w": 数値, "h": 数値, "kg": 数値またはnull}またはnull, ' +
      '"source_url": "根拠のページのURL"またはnull, "confidence": 0から1, "note": "根拠を一言で（日本語）"}',
  ].filter((l) => l !== null).join("\n");
}

function num(v: unknown, max: number): number | null {
  const n = typeof v === "number" ? v : Number(String(v ?? "").normalize("NFKC").replace(/[^0-9.]/g, ""));
  return Number.isFinite(n) && n > 0 && n < max && String(v ?? "").trim() !== "" ? Math.round(n * 10) / 10 : null;
}

/** The AI's answer kept to what can be trusted: a JAN with a good check
 * digit, numbers that are numbers. */
export function parseKnowledgeAnswer(text: string): KAnswer | null {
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
  let jan: string | null = String(j.jan ?? "").normalize("NFKC").replace(/[^0-9]/g, "");
  let note = t(j.note, 300);
  if (jan.length !== 13 || !validJan(jan)) {
    if (jan) note = `JANの桁またはチェックデジットが合わない(${jan})`;
    jan = null;
  }
  const w = num(j.width_mm, 100000), d = num(j.depth_mm, 100000), h = num(j.height_mm, 100000);
  const url = typeof j.source_url === "string" && /^https?:\/\//.test(j.source_url) ? j.source_url : null;
  const conf = typeof j.confidence === "number" && j.confidence >= 0 && j.confidence <= 1 ? j.confidence : null;
  const c = (j.carton && typeof j.carton === "object" ? j.carton : null) as Record<string, unknown> | null;
  const carton = c
    ? { pcs: num(c.pcs, 100000), l: num(c.l, 300), w: num(c.w, 300), h: num(c.h, 300), kg: num(c.kg, 1000) }
    : null;
  return {
    carton: carton && (carton.pcs || (carton.l && carton.w && carton.h)) ? carton : null,
    jan,
    name: t(j.product_name, 160),
    weight_g: num(j.weight_g, 1000000),
    width_mm: w,
    depth_mm: d,
    height_mm: h,
    size_text: w && d && h ? `${w}×${d}×${h}mm` : null,
    source_url: url,
    confidence: conf,
    note,
  };
}

const n = (v: unknown) => (typeof v === "number" ? v : v == null || v === "" ? null : Number(v));
const s = (v: unknown) => (typeof v === "string" && v.trim() ? v : null);

/** How many items one knowledge_lookup call is given (about 0.2 s each for
 * a 品番 not known yet; the database stops a call at 8 s). */
export const LOOKUP_CHUNK = 10;

/** Each item answered; at most [webLimit] go to the web now, the others are
 * left [pending] for the next call. [again]: every item still without a JAN
 * goes to the web, even one asked lately and not found (a stronger model is
 * asked again, 0259). [shop] (0260): the shops' listings are asked before
 * the AI — no tokens — and the AI only for what they did not give. [noWeb]:
 * items not to ask the web about (the stronger AI gave up on them). [asked]:
 * the items the AI was asked about. */
export async function findKnowledge(items: KItem[], deps: KDeps, webLimit = 8, parallel = 4, again = false,
  opts: { shop?: Shop | null; noWeb?: Set<number> } = {}): Promise<{
  results: KFact[];
  pending: number[];
  web_error: string | null;
  asked: number[];
}> {
  const noWeb = opts.noWeb ?? new Set<number>();
  // A few at a time: each 品番 not known yet is looked for in the catalogs,
  // and the database stops a call that runs past 8 seconds.
  const byKey = new Map<number, Record<string, unknown>>();
  for (let k = 0; k < items.length; k += LOOKUP_CHUNK) {
    const local = await deps.rpc("knowledge_lookup", {
      p: items.slice(k, k + LOOKUP_CHUNK).map((i) => ({ key: i.index, code: i.code, maker: i.maker ?? null, jan: i.jan ?? null })),
    });
    for (const r of (Array.isArray(local) ? local : []) as Record<string, unknown>[]) byKey.set(Number(r.key), r);
  }
  const out = new Map<number, KFact>();
  const web: KItem[] = [];
  for (const i of items) {
    const r = byKey.get(i.index) ?? {};
    out.set(i.index, {
      index: i.index,
      code: s(r.code) ?? i.code,
      jan: s(r.jan),
      name: s(r.name),
      maker: s(r.maker) ?? i.maker ?? null,
      weight_g: n(r.weight_g),
      width_mm: n(r.width_mm),
      depth_mm: n(r.depth_mm),
      height_mm: n(r.height_mm),
      size_text: s(r.size_text),
      catalog: s(r.catalog),
      page: s(r.page),
      source_url: s(r.source_url),
      sources: (r.sources && typeof r.sources === "object" ? r.sources : {}) as Record<string, string>,
      note: null,
      miss: r.miss ? String(r.miss) : null,
    });
    const askAgain = again && !s(r.jan) && i.code.normalize("NFKC").replace(/[^0-9A-Za-z]/g, "").length >= 3;
    if ((r.need_web === true || askAgain) && !noWeb.has(i.index)) web.push({ ...i, maker: s(r.maker) ?? i.maker ?? null, jan: s(r.jan) ?? i.jan ?? null });
  }
  const now = web.slice(0, webLimit);
  const pending = web.slice(webLimit).map((i) => i.index);
  let webError: string | null = null;
  const keep: Record<string, unknown>[] = [];
  // Outer cartons found on the way (0290), for packing.
  const cartons: Record<string, unknown>[] = [];
  // The makers' catalogs by the product's name (0261): a line holding every
  // word of it with the file's own JAN shows the file right; the others are
  // told to the AI as hints.
  const hints = new Map<number, KHint[]>();
  const named = now.filter((i) => (i.name ?? "").trim().length >= 2);
  if (named.length) {
    const got = await deps.rpc("catalog_name_candidates", {
      p: named.map((i) => ({ key: i.index, name: i.name, maker: out.get(i.index)!.maker })),
    });
    for (const r of (Array.isArray(got) ? got : []) as Record<string, unknown>[]) {
      const list = (Array.isArray(r.candidates) ? r.candidates : []) as Record<string, unknown>[];
      hints.set(Number(r.key), list.filter((c) => typeof c.jan === "string").map((c) => ({
        jan: String(c.jan), code: typeof c.code === "string" ? c.code : null, line_text: typeof c.line_text === "string" ? c.line_text : null,
        catalog: typeof c.catalog === "string" ? c.catalog : null, maker_match: c.maker_match === true,
      })));
    }
  }
  const byName: KItem[] = [];
  for (const i of now) {
    const f = out.get(i.index)!;
    const fileJan = (i.file_jan ?? "").replace(/[^0-9]/g, "");
    const hit = fileJan && validJan(fileJan) ? (hints.get(i.index) ?? []).find((h) => h.jan === fileJan) : undefined;
    if (!f.jan && hit) {
      [f.jan, f.sources.jan] = [hit.jan, "catalog"];
      f.catalog ??= hit.catalog;
      f.note ??= `カタログ（${hit.catalog ?? ""}）に品名とこのJANが載っています`;
      keep.push({
        code: i.code, maker: f.maker, jan: hit.jan, name: null, weight_g: null, width_mm: null, depth_mm: null, height_mm: null,
        size_text: null, source_url: null, confidence: 0.8,
      });
      continue;
    }
    byName.push(i);
  }
  // The shops next: under a second each, no tokens. A JAN found there is
  // enough for this item (its weight is left for later).
  const viaAi: KItem[] = [];
  for (const i of byName) {
    const f = out.get(i.index)!;
    if (opts.shop && !f.jan) {
      try {
        const h = await opts.shop.janOf(i.code, f.maker);
        if (h) {
          [f.jan, f.sources.jan] = [h.jan, "shop"];
          if (!f.name) [f.name, f.sources.name] = [h.name, "shop"];
          f.source_url ??= h.url;
          f.note ??= `${h.seller ?? "Yahoo!ショッピング"}（同じ品番の商品 ${h.of} 件中 ${h.votes} 件がこのJAN）`;
          keep.push({
            code: i.code, maker: f.maker, jan: h.jan, name: h.name, weight_g: null, width_mm: null, depth_mm: null, height_mm: null,
            size_text: null, source_url: h.url, confidence: Math.round((h.votes / h.of) * 100) / 100,
          });
          continue;
        }
      } catch (e) {
        webError = String((e as Error)?.message ?? e).slice(0, 300);
      }
    }
    viaAi.push(i);
  }
  const sites = new Map<string, string[]>();
  for (const m of new Set(viaAi.map((i) => i.maker ?? ""))) {
    const got = await deps.rpc("knowledge_sites", { p_maker: m || null });
    sites.set(m, Array.isArray(got) ? got.map(String) : []);
  }
  const one = async (i: KItem) => {
    const f = out.get(i.index)!;
    try {
      const a = parseKnowledgeAnswer(await deps.search(knowledgePrompt(i, sites.get(i.maker ?? "") ?? [], hints.get(i.index) ?? [])));
      keep.push({
        code: i.code, maker: f.maker, jan: a?.jan ?? null, name: a?.name ?? null, weight_g: a?.weight_g ?? null,
        width_mm: a?.width_mm ?? null, depth_mm: a?.depth_mm ?? null, height_mm: a?.height_mm ?? null,
        size_text: a?.size_text ?? null, source_url: a?.source_url ?? null, confidence: a?.confidence ?? null,
      });
      if (!a) return;
      if (a.carton) cartons.push({ code: i.code, ...a.carton, from: "web" });
      if (a.jan && f.jan && a.jan !== f.jan) {
        f.note = `Web のJAN(${a.jan})と違います`;
      }
      if (!f.jan && a.jan) [f.jan, f.sources.jan] = [a.jan, "web"];
      if (!f.name && a.name) [f.name, f.sources.name] = [a.name, "web"];
      if (f.weight_g == null && a.weight_g != null) [f.weight_g, f.sources.weight] = [a.weight_g, "web"];
      if (f.width_mm == null && a.width_mm != null) {
        [f.width_mm, f.depth_mm, f.height_mm, f.size_text, f.sources.size] = [a.width_mm, a.depth_mm, a.height_mm, a.size_text, "web"];
      }
      f.source_url ??= a.source_url;
      f.note ??= a.note;
    } catch (e) {
      webError = String((e as Error)?.message ?? e).slice(0, 300);
      f.miss = f.jan ? null : "error";
    }
  };
  for (let k = 0; k < viaAi.length; k += parallel) {
    await Promise.all(viaAi.slice(k, k + parallel).map(one));
  }
  if (keep.length) await deps.rpc("knowledge_save", { p: keep });
  if (cartons.length) await Promise.resolve(deps.rpc("pc_carton_learn", { p: cartons })).catch(() => null);
  for (const f of out.values()) {
    if (f.jan) f.miss = null;
    else if (pending.includes(f.index)) f.miss = "pending";
    else if (noWeb.has(f.index)) f.miss = "gave_up";
    else f.miss ??= "not_found";
  }
  return { results: items.map((i) => out.get(i.index)!), pending, web_error: webError, asked: viaAi.map((i) => i.index) };
}

/** Whether [raw] may be fetched from the server: https, a host name (not
 * an address, not this machine). */
export function fetchableUrl(raw: string): URL | null {
  let u: URL;
  try {
    u = new URL(raw.trim());
  } catch (_) {
    return null;
  }
  if (u.protocol !== "https:") return null;
  const h = u.hostname.toLowerCase();
  if (h === "localhost" || h.endsWith(".local") || h.endsWith(".internal") || /^[0-9.]+$/.test(h) || h.includes(":")) return null;
  if (!h.includes(".")) return null;
  return u;
}
