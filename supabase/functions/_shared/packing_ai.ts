// パッキングのAI提案 (0248), the pure parts: a packing list read into
// pallets and lines; what the AI is told to propose a packing list for an
// order (the examples most like it, the rules learned so far, each
// product's weight and size) and its answer checked against the order; and
// the differences between the proposal and what a person took. How it goes
// about it, and what it learns, is packing_agent.ts (0322).

import type { CartonFact, PalletSpec, Plan } from "./pallet_plan.ts";

export type PLine = {
  line_no?: number | null;
  pallet_no?: number | null;
  product_code: string | null;
  jan_code: string | null;
  name: string | null;
  maker: string | null;
  qty: number | null;
  note?: string | null;
  reason?: string | null;
  weight_g?: number | null;
  size?: string | null;
  /** The product's carton (0289): 入数, size, the empty carton, packing. */
  carton?: CartonFact | null;
};
export type PPallet = { no: number; size: string | null; weight_kg: number | null };
export type Packing = { pallets: PPallet[]; lines: PLine[] };
export type ProposalPallet = {
  no: number;
  size: string | null;
  est_weight_kg: number | null;
  lines: PLine[];
  /** From the cartons (0289): how many, their volume, the pallet's height. */
  est_cartons?: number | null;
  est_volume_m3?: number | null;
  est_height_cm?: number | null;
};
export type Proposal = { pallets: ProposalPallet[]; rationale: string; warnings: string[] };

const str = { type: "string", nullable: true };
const num = { type: "number", nullable: true };

function s(v: unknown): string | null {
  if (v === null || v === undefined) return null;
  const t = String(v).replace(/　/g, " ").trim();
  return t === "" || t.toLowerCase() === "null" ? null : t;
}
function n(v: unknown): number | null {
  if (typeof v === "number") return Number.isFinite(v) ? v : null;
  const t = s(v);
  if (!t) return null;
  const c = t.normalize("NFKC").replace(/[,\s]|kg|g|個|本|箱/gi, "");
  return /^-?\d+(\.\d+)?$/.test(c) ? Number(c) : null;
}
function jan(v: unknown): string | null {
  const d = (s(v) ?? "").normalize("NFKC").replace(/[^0-9]/g, "");
  return d.length >= 8 && d.length <= 14 ? d : null;
}
export const codeKey = (v: unknown) => String(v ?? "").normalize("NFKC").toUpperCase().replace(/[^A-Z0-9]/g, "");

/** What a packing list is read into. */
export const PACKING_SCHEMA = {
  type: "object",
  properties: {
    pallets: { type: "array", items: { type: "object", properties: { no: num, size: str, weight_kg: num } } },
    lines: {
      type: "array",
      items: {
        type: "object",
        properties: { pallet_no: num, product_code: str, jan_code: str, name: str, maker: str, qty: num, note: str },
      },
    },
  },
  required: ["lines"],
};

export function readPackingPrompt(fileName: string): string {
  return "添付の書類（または表）はパッキングリスト（パレットごとの積み付け表）です。\n" +
    `ファイル名: ${fileName}\n` +
    "各行について: pallet_no（何番目のパレットか。パレット番号・P1・No.1 など。書かれていなければ 1）、product_code（品番）、" +
    "jan_code（JAN 8〜13桁）、name（品名）、maker（メーカー）、qty（数量・個数）、note（備考）。\n" +
    "pallets には各パレットの no、size（サイズ。例 1100×1100×1500）、weight_kg（重量 kg）。\n" +
    "小計・合計・見出しの行は lines に入れない。書かれていない項目は null。1行も漏らさないこと。";
}

export function tidyPacking(raw: Record<string, unknown>): Packing {
  const lines: PLine[] = [];
  for (const r of (Array.isArray(raw.lines) ? raw.lines : []) as Record<string, unknown>[]) {
    const line: PLine = {
      pallet_no: n(r.pallet_no) ?? 1,
      product_code: s(r.product_code),
      jan_code: jan(r.jan_code),
      name: s(r.name),
      maker: s(r.maker),
      qty: n(r.qty),
      note: s(r.note),
    };
    if ((line.product_code || line.jan_code || line.name) && line.qty !== null) lines.push(line);
  }
  const pallets: PPallet[] = [];
  for (const p of (Array.isArray(raw.pallets) ? raw.pallets : []) as Record<string, unknown>[]) {
    const no = n(p.no);
    if (no !== null && !pallets.some((x) => x.no === no)) pallets.push({ no, size: s(p.size), weight_kg: n(p.weight_kg) });
  }
  for (const no of new Set(lines.map((l) => l.pallet_no ?? 1))) {
    if (!pallets.some((p) => p.no === no)) pallets.push({ no, size: null, weight_kg: null });
  }
  pallets.sort((a, b) => a.no - b.no);
  return { pallets, lines };
}

/** What the AI answers a proposal in. */
export const PROPOSAL_SCHEMA = {
  type: "object",
  properties: {
    pallets: {
      type: "array",
      items: {
        type: "object",
        properties: {
          no: num,
          size: str,
          est_weight_kg: num,
          lines: {
            type: "array",
            items: { type: "object", properties: { line_no: num, product_code: str, jan_code: str, name: str, qty: num, reason: str } },
          },
        },
      },
    },
    rationale: str,
  },
  required: ["pallets"],
};

export type Example = { id: number; title: string; note?: string | null; order_lines: PLine[]; pallets: PPallet[]; packing_lines: PLine[] };

export function lineText(l: PLine): string {
  return [
    l.line_no != null ? `#${l.line_no}` : null,
    l.pallet_no != null ? `P${l.pallet_no}` : null,
    l.product_code, l.jan_code, l.name, l.maker,
    l.qty != null ? `数量${l.qty}` : null,
    l.weight_g != null ? `1個${l.weight_g}g` : null,
    l.size ? `サイズ${l.size}` : null,
    cartonText(l.carton),
    l.note,
  ].filter((v) => v !== null && v !== undefined && v !== "").join(" / ");
}

/** A product's carton, for the AI: 入数, size, the empty carton. */
function cartonText(c: CartonFact | null | undefined): string | null {
  if (!c || !c.pcs || !c.l || !c.w || !c.h) return null;
  return `1箱${c.pcs}個入・箱${c.l}×${c.w}×${c.h}cm${c.tare != null ? `・空箱${c.tare}kg` : ""}${c.packing ? `・梱包材${c.packing}kg` : ""}` +
    (c.match === "family" ? "（同じシリーズの箱）" : "") + (c.dims_from === "estimate" ? "（AIの見積もり・目安）" : "");
}

/** What the AI is told of the pallet and the cartons (0289): the height
 * not to pass, what one pallet takes, how much there is, the fewest
 * pallets, each line's cartons. */
export function palletText(spec: PalletSpec, plan: Plan, lines: PLine[]): string {
  const per = lines.map((l) => {
    const e = plan.per.get(l.line_no ?? -1);
    if (!e) return null;
    const how = e.basis === "carton" ? "" : e.basis === "weight" ? "（入数不明: 重さから推定）" : "（入数・重さ不明: 標準的な箱で推定）";
    return `#${l.line_no}: 約${Math.round(e.cartons * 10) / 10}箱・${Math.round(e.vol_m3 * 100) / 100}m³${e.kg != null ? `・${e.kg}kg` : ""}${how}`;
  }).filter(Boolean);
  return [
    "## パレットの大きさと高さ（必ず守る）",
    `- パレットは ${spec.base_l_cm}×${spec.base_w_cm}cm。高さはパレット込みで ${spec.max_height_cm}cm まで（荷物は約 ${spec.max_height_cm - spec.deck_cm}cm）。高くしすぎない。`,
    `- 1枚に積める目安: 箱の体積で約 ${plan.cap_m3}m³、荷物の重さで ${plan.cap_kg}kg まで。`,
    `- 今回の荷物は合計 約 ${plan.total_m3}m³・${plan.total_kg}kg。パレットは少なくとも ${plan.min_pallets} 枚にする。`,
    "- 1つの発注行の数は、なるべく1箱の入数の倍数で分ける。",
    "- 箱の重さ = 商品の重さ × 入数 + 空箱（ダンボール）+ 梱包材（ある商品だけ）。",
    "## 各行の箱の見積もり",
    per.join("\n"),
  ].join("\n");
}

/** An example, short: what was ordered, and how it was packed. */
export function exampleText(e: Example, max = 60): string {
  const order = e.order_lines.slice(0, max).map(lineText).join("\n");
  const pallets = e.pallets.map((p) => `P${p.no}${p.size ? ` ${p.size}` : ""}${p.weight_kg ? ` ${p.weight_kg}kg` : ""}`).join(", ");
  const packing = e.packing_lines.slice(0, max).map(lineText).join("\n");
  // A finished packing list by the carton (ours have no pallets): only what
  // went together in a carton is to be learnt from it.
  if (!e.pallets.length && !order) {
    return `### 事例（箱ごとのPL・パレットの分け方は書かれていない。同じ箱に入れた商品の組み合わせと並び順だけを参考にする）: ${e.title}\n${packing}`;
  }
  return `### 事例: ${e.title}${e.note ? `（${e.note}）` : ""}\n発注:\n${order || "（なし）"}\nパレット: ${pallets || "（記載なし）"}\n` +
    `パッキング:\n${packing}`;
}

/** What the AI is told to propose a packing list for [lines]. */
export function proposePrompt(
  p: { lines: PLine[]; examples: Example[]; rulesMd: string; constraints?: string | null; pallet?: { spec: PalletSpec; plan: Plan } },
): string {
  return [
    "あなたは倉庫のパッキング担当のアシスタントです。次の発注の商品を、パレットに積み分けるパッキングリストを提案してください。",
    "",
    "## 当社のパッキングの決まり（必ず守る。人が直した結果から学んだことも含む）",
    p.rulesMd.trim(),
    "",
    p.constraints?.trim() ? `## 今回の条件\n${p.constraints.trim()}\n` : null,
    "## 参考: 過去の似た発注と、そのとき実際に作ったパッキングリスト",
    p.examples.length ? p.examples.map((e) => exampleText(e)).join("\n\n") : "（まだ事例はありません。決まりに沿って考えてください）",
    "",
    "## 今回の発注（#の番号は line_no）",
    p.lines.map(lineText).join("\n"),
    p.pallet ? "\n" + palletText(p.pallet.spec, p.pallet.plan, p.lines) + "\n" : null,
    "",
    "## 答え方",
    "- pallets に、パレットごとの no（1から）、size（分かれば）、est_weight_kg（商品の重量から見積もった重さ。分からなければ null）、lines。",
    "- lines には line_no（今回の発注の # の番号）、product_code、jan_code、name、qty（そのパレットに積む数）、reason（なぜそのパレットにしたか、短く）。",
    "- 1つの発注行を複数のパレットに分けてよいが、各行の qty の合計は発注の数量と同じにすること。",
    "- rationale に、全体の考え方（何を参考にしたか、どの決まりを使ったか）を日本語で短く。",
  ].filter((l) => l !== null).join("\n");
}

/** The AI's proposal made tidy and checked: each order line's quantity put
 * on the pallets as ordered (or a warning), the pallets' weights from the
 * products' where all are known. */
export function tidyProposal(raw: Record<string, unknown>, input: PLine[]): Proposal {
  const pallets: ProposalPallet[] = [];
  for (const p of (Array.isArray(raw.pallets) ? raw.pallets : []) as Record<string, unknown>[]) {
    const lines: PLine[] = [];
    for (const r of (Array.isArray(p.lines) ? p.lines : []) as Record<string, unknown>[]) {
      const no = n(r.line_no);
      const src = input.find((x) => x.line_no === no) ??
        input.find((x) => codeKey(x.product_code) && codeKey(x.product_code) === codeKey(r.product_code));
      const qty = n(r.qty);
      if (!qty || qty <= 0) continue;
      lines.push({
        line_no: src?.line_no ?? no,
        product_code: src?.product_code ?? s(r.product_code),
        jan_code: src?.jan_code ?? jan(r.jan_code),
        name: src?.name ?? s(r.name),
        maker: src?.maker ?? null,
        qty,
        reason: s(r.reason),
        weight_g: src?.weight_g ?? null,
      });
    }
    if (!lines.length) continue;
    const known = lines.every((l) => l.weight_g != null);
    const est = known ? Math.round(lines.reduce((a, l) => a + (l.weight_g ?? 0) * (l.qty ?? 0), 0) / 10) / 100 : n(p.est_weight_kg);
    pallets.push({ no: pallets.length + 1, size: s(p.size), est_weight_kg: est, lines });
  }
  const warnings: string[] = [];
  for (const x of input) {
    const put = pallets.flatMap((p) => p.lines).filter((l) => l.line_no === x.line_no).reduce((a, l) => a + (l.qty ?? 0), 0);
    if (x.qty != null && put !== x.qty) {
      warnings.push(`${x.product_code ?? x.name ?? `#${x.line_no}`}: 提案 ${put} / 発注 ${x.qty}`);
    }
  }
  return { pallets, rationale: s(raw.rationale) ?? "", warnings };
}

/** A packing as lines with their pallet (a proposal's flattened). */
export function proposalLines(p: { pallets?: ProposalPallet[] }): PLine[] {
  return (p.pallets ?? []).flatMap((pl) => pl.lines.map((l) => ({ ...l, pallet_no: pl.no })));
}

export type Change = {
  kind: "moved" | "qty" | "added" | "removed";
  key: string;
  label: string;
  proposed: Record<string, number>;
  final: Record<string, number>;
};
export type Diff = {
  changes: Change[];
  same: number;
  pallets_proposed: number;
  pallets_final: number;
  /** How much of the proposal was left as it was, by pieces (0–1). */
  kept?: number;
};

/** The product a line is of. */
export function keyOf(l: PLine): string {
  return codeKey(l.product_code) || l.jan_code || (l.name ?? "").trim() || `#${l.line_no ?? "?"}`;
}

/** The final pallets numbered as the proposal's they are most like: a
 * pallet with another number but the same goods is the same pallet (a
 * shipment that had pallets already puts the AI's after them). Those like
 * none get the numbers after. */
export function samePallets(proposed: PLine[], final: PLine[]): PLine[] {
  const at = (ls: PLine[]) => {
    const m = new Map<number, Map<string, number>>();
    for (const l of ls) {
      const by = m.get(l.pallet_no ?? 1) ?? new Map<string, number>();
      by.set(keyOf(l), (by.get(keyOf(l)) ?? 0) + (l.qty ?? 0));
      m.set(l.pallet_no ?? 1, by);
    }
    return m;
  };
  const a = at(proposed), b = at(final);
  const pairs: [number, number, number][] = [];
  for (const [f, fm] of b) {
    for (const [p, pm] of a) {
      let same = 0;
      for (const [k, q] of fm) same += Math.min(q, pm.get(k) ?? 0);
      if (same > 0) pairs.push([f, p, same]);
    }
  }
  pairs.sort((x, y) => y[2] - x[2] || Number(y[0] === y[1]) - Number(x[0] === x[1]) || x[0] - y[0] || x[1] - y[1]);
  const to = new Map<number, number>();
  for (const [f, p] of pairs) if (!to.has(f) && ![...to.values()].includes(p)) to.set(f, p);
  let next = Math.max(0, ...a.keys());
  for (const f of [...b.keys()].sort((x, y) => x - y)) if (!to.has(f)) to.set(f, ++next);
  return final.map((l) => ({ ...l, pallet_no: to.get(l.pallet_no ?? 1)! }));
}

/** The differences between what was proposed and what a person took: per
 * product, on which pallets and how many — moved, a count changed, added,
 * left out — and how many pallets each had. */
export function diffPacking(proposed: PLine[], taken: PLine[]): Diff {
  const final = samePallets(proposed, taken);
  const side = (ls: PLine[]) => {
    const m = new Map<string, { label: string; at: Record<string, number> }>();
    for (const l of ls) {
      const k = keyOf(l);
      const e = m.get(k) ?? { label: l.product_code ?? l.name ?? l.jan_code ?? k, at: {} };
      const p = String(l.pallet_no ?? 1);
      e.at[p] = (e.at[p] ?? 0) + (l.qty ?? 0);
      m.set(k, e);
    }
    return m;
  };
  const a = side(proposed), b = side(final);
  const changes: Change[] = [];
  let same = 0;
  const total = (r: Record<string, number>) => Object.values(r).reduce((x, y) => x + y, 0);
  const sameAt = (x: Record<string, number>, y: Record<string, number>) =>
    Object.keys({ ...x, ...y }).every((k) => (x[k] ?? 0) === (y[k] ?? 0));
  for (const [k, e] of a) {
    const f = b.get(k);
    if (!f) changes.push({ kind: "removed", key: k, label: e.label, proposed: e.at, final: {} });
    else if (sameAt(e.at, f.at)) same++;
    else changes.push({ kind: total(e.at) === total(f.at) ? "moved" : "qty", key: k, label: e.label, proposed: e.at, final: f.at });
  }
  for (const [k, f] of b) if (!a.has(k)) changes.push({ kind: "added", key: k, label: f.label, proposed: {}, final: f.at });
  const pallets = (ls: PLine[]) => new Set(ls.map((l) => l.pallet_no ?? 1)).size;
  let stayed = 0, all = 0;
  for (const [k, e] of a) {
    for (const [p, q] of Object.entries(e.at)) {
      all += q;
      stayed += Math.min(q, b.get(k)?.at[p] ?? 0);
    }
  }
  return {
    changes, same, pallets_proposed: pallets(proposed), pallets_final: pallets(final),
    kept: all > 0 ? Math.round((stayed / all) * 1000) / 1000 : 0,
  };
}

export function diffText(d: Diff): string {
  const at = (r: Record<string, number>) => Object.entries(r).map(([p, q]) => `P${p}×${q}`).join(" ") || "なし";
  const word = { moved: "パレットを移した", qty: "数量を変えた", added: "人が足した", removed: "人が外した" };
  return [
    `パレット数: 提案 ${d.pallets_proposed} → 採用 ${d.pallets_final}`,
    `変更なしの商品: ${d.same}`,
    ...d.changes.map((c) => `- ${c.label}: ${word[c.kind]}（提案 ${at(c.proposed)} → 採用 ${at(c.final)}）`),
  ].join("\n");
}

// The rules rewritten whole: invoice-ai's (packing learns by the sentence,
// packing_agent.ts).
export const REVIEW_SCHEMA = {
  type: "object",
  properties: {
    summary: str,
    lessons: { type: "array", items: { type: "string" } },
    rules_md: str,
  },
  required: ["summary", "lessons", "rules_md"],
};

/** The rules the AI rewrote, when they can be trusted (a Markdown document
 * of a sensible length); else the old rules with the lessons added. */
export function nextRules(oldMd: string, rewritten: unknown, lessons: string[], stamp: string): string {
  const md = typeof rewritten === "string" ? rewritten.trim() : "";
  if (md.startsWith("#") && md.length >= Math.min(oldMd.length * 0.5, 200) && md.length <= 30000) return md;
  if (!lessons.length) return oldMd;
  return `${oldMd.trim()}\n\n### ${stamp}\n${lessons.map((x) => `- ${x}`).join("\n")}\n`;
}

type DraftIn = { no: number; class_code?: string | null; lines: { line_no?: number | null; qty?: number | null }[] };

/** The draft as the AI is shown it: each pallet's 識別コード, size and
 * weight, then its lines (#line × qty). */
export function draftText(pallets: (DraftIn & { est_height_cm?: number | null; est_weight_kg?: number | null; est_volume_m3?: number | null })[]): string {
  return pallets.map((p) =>
    `P${p.no}${p.class_code ? `［${p.class_code}］` : ""}（約${p.est_volume_m3 ?? "?"}m³・${p.est_weight_kg ?? "?"}kg・高さ${p.est_height_cm ?? "?"}cm）: ` +
    p.lines.map((l) => `#${l.line_no}×${l.qty}`).join(", ")
  ).join("\n");
}
