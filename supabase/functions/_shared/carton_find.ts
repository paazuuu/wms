// 箱を調べる (0291): the outer carton of products whose carton is not known —
// pieces in it, its size, its weight — asked of the AI with a web search
// (the maker's catalog or site first), then learnt (pc_carton_learn, from
// 'web'). The empty carton's weight is left to the estimate from its size.

import { tareEstimate } from "./pallet_plan.ts";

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

// 見つからなければ AI のおおよその見積もり (0292): for the products whose outer
// carton the web does not show, the AI estimates one from the product's own
// size and weight and what such products usually ship in. Kept with from
// 'estimate', below a past PL, the web and a measured value, with its reason.

export type EstimateAsk = CartonAsk & {
  index: number;
  /** One piece (the knowledge), g. */
  weight_g?: number | null;
  /** One piece (the knowledge): width × depth × height, mm. */
  size_mm?: [number, number, number] | null;
};

export type CartonEstimate = { code: string; pcs: number; l: number; w: number; h: number; kg: number | null; note: string };

export const ESTIMATE_SCHEMA = {
  type: "object",
  properties: {
    cartons: {
      type: "array",
      items: {
        type: "object",
        properties: {
          index: { type: "integer" },
          pcs: { type: "number" },
          l: { type: "number" },
          w: { type: "number" },
          h: { type: "number" },
          kg: { type: "number", nullable: true },
          reason: { type: "string" },
        },
        required: ["index", "pcs", "l", "w", "h"],
      },
    },
  },
  required: ["cartons"],
};

export function estimatePrompt(items: EstimateAsk[]): string {
  return [
    "次の商品は、メーカーのカタログや公式サイトで外箱（ケース・出荷用の段ボール）の情報が見つかりませんでした。",
    "輸出のパレット積みの見積もりに使うので、それぞれの商品がふつう出荷される外箱を見積もってください。",
    "",
    "見積もり方:",
    "- 商品の種類・1個の大きさと重さから、日本の問屋・メーカー出荷でよくある外箱を考える（文具なら入数は 10・12・20・50・100・144・200・240・500 などの区切りが多い）。",
    "- pcs は外箱1つに入る商品の個数。l・w・h は外箱の外寸（cm）。kg は外箱1つの総重量（kg、商品＋段ボール）。",
    "- 外箱は人が持てる大きさ（1辺 20〜70cm、総重量 20kg 以下が目安）。商品の大きさが分かるときは、入数 × 商品の大きさが外箱に収まること。",
    "- reason に、何から見積もったかを日本語で短く（例「ボールペン1本 約17g・14cm。同じような油性ボールペンの外箱は 1,000本・40×30×25cm 程度」）。",
    "- 全ての商品に答える（index は下の番号）。",
    "",
    "商品:",
    ...items.map((i) =>
      [
        `${i.index}.`,
        i.maker ? `メーカー ${i.maker}` : null,
        `品番 ${i.code}`,
        i.name ? `品名 ${i.name}` : null,
        i.weight_g ? `1個 ${i.weight_g}g` : null,
        i.size_mm ? `1個 ${i.size_mm.join("×")}mm` : null,
      ].filter((v) => v !== null).join(" / ")
    ),
  ].join("\n");
}

/** The AI's estimates kept to what can be: a size a person carries, 入数
 * that fit in it (cut down when the pieces would not), a weight at least
 * the goods' (else worked out from them and the empty carton). */
export function parseEstimates(raw: Record<string, unknown>, items: EstimateAsk[]): CartonEstimate[] {
  const byIndex = new Map(items.map((i) => [i.index, i]));
  const out: CartonEstimate[] = [];
  const seen = new Set<number>();
  for (const r of (Array.isArray(raw.cartons) ? raw.cartons : []) as Record<string, unknown>[]) {
    const item = byIndex.get(Number(r?.index));
    if (!item || seen.has(item.index)) continue;
    let pcs = num(r.pcs, 100000);
    const [l, w, h] = [num(r.l, 150), num(r.w, 150), num(r.h, 150)];
    if (pcs === null || l === null || w === null || h === null || l < 5 || w < 5 || h < 5) continue;
    pcs = Math.round(pcs);
    const notes: string[] = [];
    const box = l * w * h;
    const s = item.size_mm;
    if (s && s.every((v) => v > 0)) {
      const piece = (s[0] * s[1] * s[2]) / 1000;
      if (pcs * piece > box) {
        pcs = Math.floor((box * 0.9) / piece);
        notes.push("商品の大きさに合わせて入数を直しました");
      }
    }
    if (pcs < 1) continue;
    let kg = num(r.kg, 60);
    if (item.weight_g && item.weight_g > 0) {
      const goods = (pcs * item.weight_g) / 1000;
      if (kg === null || kg < goods) {
        kg = Math.round((goods + tareEstimate(l, w, h, 0.65)) * 10) / 10;
        notes.push("重さは商品の重さ×入数＋段ボール");
      }
    }
    const reason = typeof r.reason === "string" ? r.reason.trim().slice(0, 200) : "";
    seen.add(item.index);
    out.push({ code: item.code, pcs, l, w, h, kg, note: [`AIの見積もり${reason ? `: ${reason}` : ""}`, ...notes].join("。") });
  }
  return out;
}
