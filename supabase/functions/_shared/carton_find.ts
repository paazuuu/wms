// 箱を調べる (0291): the outer carton of products whose carton is not known —
// pieces in it, its size, its weight — asked of the AI with a web search
// (the maker's catalog or site first), then learnt (pc_carton_learn, from
// 'web'). The empty carton's weight is left to the estimate from its size.

export type CartonAsk = { code: string; maker?: string | null; name?: string | null };
export type CartonFound = { code: string; pcs: number | null; l: number | null; w: number | null; h: number | null; kg: number | null; url: string | null };

export function cartonPrompt(item: CartonAsk): string {
  return [
    "次の商品の「外箱（ケース・カートン・出荷用の段ボール）」について、Google検索でメーカー公式サイト・メーカーのカタログ・卸の商品ページを調べて答えてください。",
    "",
    item.maker ? `メーカー: ${item.maker}` : null,
    `品番: ${item.code}`,
    item.name ? `品名: ${item.name}` : null,
    "",
    "ルール:",
    "- pcs は1ケース（外箱）に入る商品の個数。小箱・内箱（10本入りなど）の数と取り違えない。ケース入数が書かれていなければ null。",
    "- l・w・h は外箱の外寸（cm、数値のみ）。kg は外箱1つの総重量（kg）。書かれていなければ null。",
    "- 品番が完全に一致する商品の情報だけ。推測しない。",
    "",
    "次のJSONだけを返す（説明文は不要）:",
    '{"pcs": 数値またはnull, "l": 数値またはnull, "w": 数値またはnull, "h": 数値またはnull, "kg": 数値またはnull, "source_url": "根拠のURL"またはnull}',
  ].filter((l) => l !== null).join("\n");
}

function num(v: unknown, max: number): number | null {
  const n = typeof v === "number" ? v : Number(String(v ?? "").normalize("NFKC").replace(/[^0-9.]/g, ""));
  return Number.isFinite(n) && n > 0 && n <= max && String(v ?? "").trim() !== "" ? Math.round(n * 10) / 10 : null;
}

/** The AI's answer kept to numbers that make sense; null when nothing. */
export function parseCarton(code: string, text: string): CartonFound | null {
  const a = text.indexOf("{"), b = text.lastIndexOf("}");
  if (a < 0 || b <= a) return null;
  let j: Record<string, unknown>;
  try {
    j = JSON.parse(text.slice(a, b + 1));
  } catch (_) {
    return null;
  }
  const f: CartonFound = {
    code,
    pcs: num(j.pcs, 100000),
    l: num(j.l, 300),
    w: num(j.w, 300),
    h: num(j.h, 300),
    kg: num(j.kg, 1000),
    url: typeof j.source_url === "string" && /^https?:\/\//.test(j.source_url) ? j.source_url : null,
  };
  if (f.pcs !== null) f.pcs = Math.round(f.pcs);
  const sized = f.l !== null && f.w !== null && f.h !== null;
  if (!sized) [f.l, f.w, f.h] = [null, null, null];
  return f.pcs !== null || sized ? f : null;
}
