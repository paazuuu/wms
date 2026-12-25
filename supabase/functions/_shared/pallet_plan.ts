// パレットの高さと重さの見積もり (0289–0291), the pure parts. A carton
// weighs the products in it (one piece's weight from the knowledge, which
// is right × 入数) + the empty carton (ダンボールだけ: put in by hand, else
// estimated from its size) + its packing (梱包材, only when put in). The
// cartons of each line, their volume and weight, give how many pallets are
// needed to stay under the height; a pallet the AI made too tall is split.
//
// How high a pallet stands is found by stacking its cartons one by one, by
// the very sums of the 3D page (3Dで動かす) — not by their volume, which came
// out 10–25 cm too low. The app does the same (carton_stack.dart).

import { arrange, heightOf } from "../../../mobile/web/stack3d/stack.js";

/** What is known of a product's carton (packing_carton_facts). */
export type CartonFact = {
  pcs?: number | null;
  l?: number | null;
  w?: number | null;
  h?: number | null;
  /** A whole carton's weight; 'pl_ratio' when split by ratio in an old PL. */
  kg?: number | null;
  kg_from?: string | null;
  tare?: number | null;
  packing?: number | null;
  match?: string | null;
  dims_from?: string | null;
  /** What each supplier sends it in (0319). */
  by?: SupplierCarton[] | null;
  /** Its size not known: the volume (m³) a piece of the products with a
   * like 品番 takes in its carton (0320). */
  m3_pc?: number | null;
};

export type SupplierCarton = {
  supplier_id?: number | null;
  supplier?: string | null;
  pcs?: number | null;
  l?: number | null;
  w?: number | null;
  h?: number | null;
  kg?: number | null;
  typed?: boolean | null;
};

/** The carton as this supplier sends it: its 入数, size and weight where
 * known, the rest as the product's own. The app does the same
 * (PcCarton.forSupplier). */
export function cartonFor(c: CartonFact | null, id?: number | null, name?: string | null): CartonFact | null {
  const x = (c?.by ?? []).find((e) =>
    (id != null && e.supplier_id === id) || (e.supplier_id == null && e.supplier != null && e.supplier === name)
  );
  const sized = x != null && x.l != null && x.w != null && x.h != null;
  if (!c || !x || x.pcs == null || (!sized && x.pcs !== c.pcs)) return c;
  const same = x.pcs === c.pcs;
  return {
    ...c,
    pcs: x.pcs,
    ...(sized ? { l: x.l, w: x.w, h: x.h, dims_from: x.typed ? "measured" : "pl" } : {}),
    kg: x.kg ?? (same ? c.kg : null),
    kg_from: x.kg != null ? (x.typed ? "measured" : "pl") : same ? c.kg_from : null,
  };
}

/** The pallet packed for (pc_settings 'pallet', over the defaults). */
export type PalletSpec = {
  max_height_cm: number;
  base_l_cm: number;
  base_w_cm: number;
  deck_cm: number;
  max_kg: number;
  pallet_kg: number;
  wrap_kg: number;
  packing_kg: number;
  board_kg_m2: number;
  /** How much of the space cartons usually fill (gaps between them): only
   * for how much there is in all, and for a pallet of very many cartons. */
  fill: number;
};

export const PALLET_DEFAULTS: PalletSpec = {
  max_height_cm: 140,
  base_l_cm: 110,
  base_w_cm: 110,
  deck_cm: 15,
  max_kg: 800,
  pallet_kg: 2,
  wrap_kg: 0.5,
  packing_kg: 0.1,
  board_kg_m2: 0.65,
  fill: 0.72,
};

/** A typical carton of the past packing lists (27 lists, 2,938 cartons):
 * about 0.03 m³ and 200 pieces; for products nothing is known of. */
export const TYPICAL_CARTON = { m3: 0.03, pcs: 200, goods_kg: 5 };

const num = (v: unknown) => (typeof v === "number" && Number.isFinite(v) ? v : null);

/** The settings over the defaults; a height in the conditions
 * ("高さ120cmまで", "120cm以下") wins. */
export function palletSpec(raw: unknown, constraints?: string | null): PalletSpec {
  const r = (raw && typeof raw === "object" ? raw : {}) as Record<string, unknown>;
  const spec = { ...PALLET_DEFAULTS };
  for (const k of Object.keys(PALLET_DEFAULTS) as (keyof PalletSpec)[]) {
    const v = num(r[k]);
    if (v !== null && v >= 0) spec[k] = v;
  }
  const t = (constraints ?? "").normalize("NFKC");
  const m = t.match(/高さ[^0-9]{0,6}(\d{2,3})\s*cm/i) ?? t.match(/(\d{2,3})\s*cm\s*(?:以下|まで|以内)/i);
  if (m) spec.max_height_cm = Number(m[1]);
  return spec;
}

/** An empty carton's weight from its size (cm): the board of a regular
 * carton (two lengths, two widths and a flap, by its height and width) ×
 * the board's weight per m². */
export function tareEstimate(l: number, w: number, h: number, boardKgM2: number): number {
  const area = ((2 * l + 2 * w + 3) * (h + w)) / 10000;
  return Math.round(area * boardKgM2 * 100) / 100;
}

type Size = [number, number, number];

/** A carton of this volume in the shape of a usual one (4 : 3 : 2.5). */
export function likelySize(m3: number): Size {
  const k = Math.cbrt((Math.max(m3, 0.001) * 1e6) / 30);
  return [r1(4 * k), r1(3 * k), r1(2.5 * k)];
}

export type LineEst = {
  /** What it takes in cartons: a part-full one counts as its part, since
   * what is left of several products goes into one carton (as the app's PL
   * does), not into one each. */
  cartons: number;
  /** The pieces in one carton: where a line is cut. */
  step: number;
  vol_m3: number;
  /** One carton, L × W × H in cm (not known: of its volume, in the shape of
   * a usual one, as the 3D page draws it). */
  size: Size;
  /** Goods + cartons + packing (null: not known). */
  kg: number | null;
  /** How it was found: carton (its 入数 and size), weight (only one piece's
   * weight: typical cartons), typical (nothing known). */
  basis: "carton" | "weight" | "typical";
  tare_kg: number | null;
  tare_estimated: boolean;
};

export type PlanLine = { line_no?: number | null; qty: number | null; weight_g?: number | null; carton?: CartonFact | null };

const r1 = (v: number) => Math.round(v * 10) / 10;

/** One line's cartons, volume and weight. */
export function estimateLine(l: PlanLine, spec: PalletSpec): LineEst {
  const qty = Math.max(0, l.qty ?? 0);
  const c = l.carton ?? null;
  const pcs = c?.pcs && c.pcs > 0 ? c.pcs : null;
  const dims = c?.l && c?.w && c?.h ? [c.l, c.w, c.h] : null;
  if (pcs) {
    const cartons = qty / pcs;
    const tare = c?.tare ?? (dims ? tareEstimate(dims[0], dims[1], dims[2], spec.board_kg_m2) : tareEstimate(40, 30, 25, spec.board_kg_m2));
    const empty = tare + (c?.packing ?? 0);
    // A carton weighed before (a PL's) weighs that; what is left over, by
    // the piece where that is known. The app's PL does the same (housePl).
    const full = c?.kg ?? (l.weight_g != null ? (pcs * l.weight_g) / 1000 + empty : null);
    const n = Math.floor(cartons + 1e-9);
    const rest = qty - n * pcs;
    const kg = full === null
      ? null
      : n * full + (rest * (l.weight_g != null ? l.weight_g / 1000 : Math.max(0, full - empty) / pcs)) + (rest / pcs) * empty;
    // The size not known: the volume by the like 品番s (0320), else a
    // typical carton's.
    const m3 = dims ? (dims[0] * dims[1] * dims[2]) / 1e6 : c?.m3_pc ? c.m3_pc * pcs : TYPICAL_CARTON.m3;
    return { cartons, step: pcs, vol_m3: cartons * m3, size: dims ? [dims[0], dims[1], dims[2]] : likelySize(m3), kg: kg === null ? null : r1(kg), basis: "carton", tare_kg: tare, tare_estimated: c?.tare == null };
  }
  const by = c?.m3_pc ? qty * c.m3_pc : null;
  const likely = by === null ? null : Math.max(1, Math.ceil(by / TYPICAL_CARTON.m3));
  const step = (cartons: number) => Math.max(1, Math.round(qty / cartons));
  if (l.weight_g != null && l.weight_g > 0) {
    const goods = (qty * l.weight_g) / 1000;
    const cartons = likely ?? Math.max(1, Math.ceil(goods / TYPICAL_CARTON.goods_kg));
    const tare = tareEstimate(40, 30, 25, spec.board_kg_m2);
    return {
      cartons,
      step: step(cartons),
      vol_m3: by ?? cartons * TYPICAL_CARTON.m3,
      size: likelySize((by ?? cartons * TYPICAL_CARTON.m3) / cartons),
      kg: r1(goods + cartons * tare),
      basis: "weight",
      tare_kg: tare,
      tare_estimated: true,
    };
  }
  const cartons = likely ?? Math.max(1, Math.ceil(qty / TYPICAL_CARTON.pcs));
  return { cartons, step: step(cartons), vol_m3: by ?? cartons * TYPICAL_CARTON.m3, size: likelySize((by ?? cartons * TYPICAL_CARTON.m3) / cartons), kg: null, basis: "typical", tare_kg: null, tare_estimated: true };
}

export type Plan = {
  per: Map<number, LineEst>;
  total_m3: number;
  total_kg: number;
  /** What one pallet takes: volume (under the height) and goods' weight. */
  cap_m3: number;
  cap_kg: number;
  min_pallets: number;
  known: { carton: number; weight: number; typical: number };
  /** The heights found so far, by the cartons; how many were searched long. */
  stacked: { heights: Map<string, number>; long: number };
};

/** All lines: how much there is, and the fewest pallets that keep it low. */
export function planPallets(lines: PlanLine[], spec: PalletSpec): Plan {
  const per = new Map<number, LineEst>();
  let m3 = 0, kg = 0;
  const known = { carton: 0, weight: 0, typical: 0 };
  for (const l of lines) {
    const e = estimateLine(l, spec);
    per.set(l.line_no ?? per.size + 1, e);
    m3 += e.vol_m3;
    kg += e.kg ?? e.cartons * TYPICAL_CARTON.goods_kg;
    known[e.basis]++;
  }
  const cap_m3 = ((spec.base_l_cm * spec.base_w_cm * Math.max(10, spec.max_height_cm - spec.deck_cm)) / 1e6) * spec.fill;
  const cap_kg = Math.max(10, spec.max_kg - spec.pallet_kg - spec.wrap_kg);
  // The fewest there can be: cartons that happen to fit well fill this much.
  const best_m3 = (cap_m3 / spec.fill) * 0.88;
  return {
    per,
    total_m3: Math.round(m3 * 100) / 100,
    total_kg: Math.round(kg),
    cap_m3: Math.round(cap_m3 * 100) / 100,
    cap_kg,
    min_pallets: Math.max(1, Math.ceil(m3 / best_m3), Math.ceil(kg / cap_kg)),
    known,
    stacked: { heights: new Map(), long: 0 },
  };
}

/** A pallet as packed: its lines (line_no, qty). */
export type PalletLines = { lines: { line_no?: number | null; qty?: number | null }[] };

type Box = { l: number; w: number; h: number; kg: number };

const kgOf = (e: LineEst) => e.kg ?? e.cartons * TYPICAL_CARTON.goods_kg;

/** The cartons on a pallet: the full ones, then what is left over of each
 * product together in as few as hold it (each as big as the biggest of
 * theirs), as the app's PL packs them. */
export function cartonsOn(p: PalletLines, plan: Plan, lineQty: Map<number, number>): Box[] {
  const out: Box[] = [];
  const rest: { size: Size; m3: number; part: number; kg: number }[] = [];
  for (const l of p.lines) {
    const e = plan.per.get(l.line_no ?? -1);
    const all = lineQty.get(l.line_no ?? -1) ?? 0;
    if (!e || !all || e.cartons <= 0) continue;
    const n = e.cartons * Math.min(1, (l.qty ?? 0) / all);
    const full = Math.floor(n + 1e-9), part = n - full;
    const [cl, cw, ch] = e.size, kg = kgOf(e) / e.cartons;
    for (let i = 0; i < full; i++) out.push({ l: cl, w: cw, h: ch, kg });
    if (part > 1e-6) rest.push({ size: e.size, m3: cl * cw * ch, part, kg });
  }
  rest.sort((a, b) => b.m3 - a.m3 || b.kg - a.kg);
  const open: { box: Box; left: number }[] = [];
  for (const r of rest) {
    const need = r.part * r.m3;
    let to = open.find((o) => o.left >= need - 1e-6);
    if (!to) open.push(to = { box: { l: r.size[0], w: r.size[1], h: r.size[2], kg: 0 }, left: r.m3 });
    to.left -= need;
    to.box.kg += r.part * r.kg;
  }
  return [...out, ...open.map((o) => o.box)];
}

/** More cartons than this on one pallet are not stacked one by one. */
const MOST = 200;
/** Searched as long as the 3D page does, at most so many times for one
 * request (each some 60 ms, of the 2 s a function may reckon); then short. */
const LONG = 16;

/** How high these cartons stand, with the pallet (cm). [short]: a quick look,
 * never lower than the real one by much. */
function stackedHeight(boxes: Box[], plan: Plan, spec: PalletSpec, short = false): number {
  if (!boxes.length) return spec.deck_cm;
  const [L, W] = [spec.base_l_cm, spec.base_w_cm];
  if (boxes.length > MOST) {
    return spec.deck_cm + boxes.reduce((a, b) => a + b.l * b.w * b.h, 0) / (L * W * spec.fill);
  }
  const by = boxes.map((b) => `${b.l}x${b.w}x${b.h}/${Math.round(b.kg * 100)}`).sort().join();
  const { heights } = plan.stacked;
  const long = heights.get(by);
  if (long !== undefined) return long;
  if (!short && plan.stacked.long >= LONG) short = true;
  const key = short ? `short ${by}` : by;
  const had = heights.get(key);
  if (had !== undefined) return had;
  const at = boxes.map((b) => ({ ...b, x: 0, y: 0, z: 0, r: 0 }));
  arrange(at, L, W, short ? { tries: 40, work: 50000 } : {});
  const h = spec.deck_cm + Number(heightOf(at));
  heights.set(key, h);
  if (!short) plan.stacked.long++;
  return h;
}

/** Not over the height: a quick look first, a longer one when it is near. */
function low(p: PalletLines, plan: Plan, lineQty: Map<number, number>, spec: PalletSpec): boolean {
  const boxes = cartonsOn(p, plan, lineQty);
  const h = stackedHeight(boxes, plan, spec, true);
  return h <= spec.max_height_cm || (h <= spec.max_height_cm + 12 && stackedHeight(boxes, plan, spec) <= spec.max_height_cm);
}

/** What is on one pallet: cartons, volume, weight (with the pallet and its
 * wrap) and height (with the pallet). */
export function palletFigures(p: PalletLines, plan: Plan, lineQty: Map<number, number>, spec: PalletSpec) {
  let cartons = 0, m3 = 0, kg = 0;
  for (const l of p.lines) {
    const e = plan.per.get(l.line_no ?? -1);
    const all = lineQty.get(l.line_no ?? -1) ?? 0;
    if (!e || !all) continue;
    const share = Math.min(1, (l.qty ?? 0) / all);
    cartons += e.cartons * share;
    m3 += e.vol_m3 * share;
    kg += kgOf(e) * share;
  }
  const height = stackedHeight(cartonsOn(p, plan, lineQty), plan, spec);
  return {
    cartons: Math.ceil(cartons - 1e-9),
    m3: Math.round(m3 * 100) / 100,
    kg: Math.round(kg + spec.pallet_kg + spec.wrap_kg),
    height_cm: Math.round(height),
  };
}

type SplitLine = { line_no?: number | null; qty?: number | null } & Record<string, unknown>;
type SplitPallet = { no: number; lines: SplitLine[] } & Record<string, unknown>;

/** How full, by volume, a pallet is tried: the fullest first. */
const FILLS = [0.88, 0.82, 0.77, 0.72, 0.67, 0.62, 0.57, 0.5];

type Rest<T> = { l: T; left: number }[];

/** One pallet filled from [rest], in its order, up to [m3] and the weight; a
 * line is cut at whole cartons. [whole]: a line that has a pallet of its own
 * to fit on is not begun where little room is left. */
function fillOne<T extends { line_no?: number | null }>(rest: Rest<T>, plan: Plan, lineQty: Map<number, number>, capM3: number, whole: boolean): { on: (T & { qty: number })[]; rest: Rest<T> } {
  const on: (T & { qty: number })[] = [];
  const capKg = plan.cap_kg;
  let m3 = 0, kg = 0;
  for (let i = 0; i < rest.length; i++) {
    const { l, left } = rest[i];
    const e = plan.per.get(l.line_no ?? -1);
    const all = lineQty.get(l.line_no ?? -1) ?? 0;
    if (!e || !all || e.cartons <= 0) {
      on.push({ ...l, qty: left });
      continue;
    }
    const pm3 = e.vol_m3 / all, pkg = Math.max(kgOf(e) / all, 1e-9);
    const roomM3 = capM3 - m3, roomKg = capKg - kg;
    const fits = left * pm3 <= roomM3 + 1e-9 && left * pkg <= roomKg + 1e-9;
    if (!fits && whole && on.length && left === all && all * pm3 <= capM3 && all * pkg <= capKg && (roomM3 < capM3 * 0.2 || roomKg < capKg * 0.2)) {
      return { on, rest: rest.slice(i) };
    }
    let take = left;
    if (!fits) {
      take = Math.floor(Math.floor(Math.min(roomM3 / pm3, roomKg / pkg) + 1e-9) / e.step) * e.step;
      if (take <= 0) {
        if (on.length) return { on, rest: rest.slice(i) };
        take = e.step; // one carton bigger than a pallet: on its own
      }
      take = Math.min(take, left);
    }
    on.push({ ...l, qty: take });
    m3 += take * pm3;
    kg += take * pkg;
    if (take < left) return { on, rest: [{ l, left: left - take }, ...rest.slice(i + 1)] };
  }
  return { on, rest: [] };
}

/** [lines] on as many pallets as needed, each as full as it can be without
 * standing too high: filled, stacked, and with less on it when too high. */
function fillAll<T extends { line_no?: number | null }>(lines: (T & { qty?: number | null })[], plan: Plan, lineQty: Map<number, number>, spec: PalletSpec, whole: boolean): (T & { qty: number })[][] {
  const space = (spec.base_l_cm * spec.base_w_cm * Math.max(10, spec.max_height_cm - spec.deck_cm)) / 1e6;
  const out: (T & { qty: number })[][] = [];
  let rest: Rest<T> = lines.filter((l) => (l.qty ?? 0) > 0).map((l) => ({ l, left: l.qty! }));
  while (rest.length) {
    let got = fillOne(rest, plan, lineQty, space * FILLS[0], whole);
    let was = got;
    for (const f of FILLS.slice(1)) {
      if (low({ lines: got.on }, plan, lineQty, spec)) break;
      was = got;
      got = fillOne(rest, plan, lineQty, space * f, whole);
      // Not less than one carton of one product.
      if (!got.on.length) {
        got = was;
        break;
      }
    }
    out.push(got.on);
    rest = got.rest;
  }
  return out;
}

/** Pallets over the height or the weight split into as many as needed, the
 * lines kept in the AI's order and cut at whole cartons; the others as
 * they are. The pallets numbered again; what was split, said. */
export function splitTall<P extends SplitPallet>(
  pallets: P[],
  plan: Plan,
  lineQty: Map<number, number>,
  spec: PalletSpec,
): { pallets: P[]; split: number[] } {
  const out: P[] = [];
  const split: number[] = [];
  for (const p of pallets) {
    const f = palletFigures(p, plan, lineQty, spec);
    const parts = f.height_cm <= spec.max_height_cm + 2 && f.kg - spec.pallet_kg - spec.wrap_kg <= plan.cap_kg * 1.02
      ? [p.lines]
      : fillAll(p.lines, plan, lineQty, spec, false);
    if (parts.length > 1) split.push(p.no);
    for (const lines of parts) out.push(parts.length > 1 ? { ...p, lines } : p);
  }
  return { pallets: out.map((p, i) => ({ ...p, no: i + 1 })), split };
}

/** A line for the draft: its 識別コード (HL, BL …) and maker as well. */
export type DraftLine = PlanLine & { line_no: number; product_code?: string | null; maker?: string | null; class_code?: string | null };
export type DraftPallet = { no: number; class_code: string | null; lines: { line_no: number; qty: number }[] };

/** Whether goods of different 識別コード may share a pallet, as set in the
 * pallet settings (0326): yes, where that makes one pallet of two, unless
 * set to 'never'. */
export const mixesCodes = (raw: unknown) => !(raw && typeof raw === "object" && (raw as Record<string, unknown>).mix_codes === "never");

/** The 識別コード of what is on a pallet in a word: "BL", "BL+HL"; those with
 * none are told ("なし") only beside others. Null: none has one. */
export function codesOf(codes: Iterable<string | null | undefined>): string | null {
  const all = new Set([...codes].flatMap((c) => (String(c ?? "").trim().toUpperCase() || "なし").split("+")));
  if (all.size === 1 && all.has("なし")) return null;
  return [...all].sort((a, b) => (a === "なし" ? 1 : b === "なし" ? -1 : a.localeCompare(b))).join("+");
}

/** Two pallets of different 識別コード made one, again and again, where all
 * that is on both goes on one (height as stacked, and weight): the emptiest
 * first, onto the fullest that takes it. So a few cartons do not get a
 * pallet to themselves. */
function shareCodes(pallets: DraftPallet[], plan: Plan, lineQty: Map<number, number>, spec: PalletSpec): DraftPallet[] {
  const space = (spec.base_l_cm * spec.base_w_cm * Math.max(10, spec.max_height_cm - spec.deck_cm)) / 1e6;
  const size = (p: DraftPallet) => {
    let m3 = 0, kg = 0;
    for (const l of p.lines) {
      const e = plan.per.get(l.line_no), all = lineQty.get(l.line_no) ?? 0;
      if (e && all) [m3, kg] = [m3 + (e.vol_m3 * l.qty) / all, kg + (kgOf(e) * l.qty) / all];
    }
    return { m3, kg };
  };
  let ps = pallets.map((p) => ({ p, ...size(p) }));
  const pair = () => {
    for (const a of [...ps].sort((x, y) => x.m3 - y.m3)) {
      for (const b of [...ps].sort((x, y) => y.m3 - x.m3)) {
        if (a === b || a.p.class_code === b.p.class_code) continue;
        if (a.m3 + b.m3 > space * FILLS[0] || a.kg + b.kg > plan.cap_kg) continue;
        const lines = [...b.p.lines.map((l) => ({ ...l }))];
        for (const l of a.p.lines) {
          const there = lines.find((x) => x.line_no === l.line_no);
          if (there) there.qty += l.qty;
          else lines.push({ ...l });
        }
        if (low({ lines }, plan, lineQty, spec)) return { a, b, lines };
      }
    }
    return null;
  };
  for (let got = pair(); got; got = pair()) {
    const { a, b, lines } = got;
    const one = { p: { ...b.p, class_code: codesOf([a.p.class_code, b.p.class_code]), lines }, m3: a.m3 + b.m3, kg: a.kg + b.kg };
    // Where the first of the two stood.
    const at = Math.min(ps.indexOf(a), ps.indexOf(b));
    ps = ps.flatMap((x, i) => (i === at ? [one] : x === a || x === b ? [] : [x]));
  }
  return ps.map((x) => x.p);
}

/** 計算での振り分け (the draft, no AI): every piece put, always. One
 * 識別コード to a pallet, but where two such pallets go on one ([mix], as
 * set); within it the makers with the most weight first, and each
 * maker's heaviest lines first (heavy at the bottom, the first pallets).
 * Pallets are filled up to the height (as stacked) and to the weight; a
 * line is cut at whole cartons only when it must be — when the room left
 * is small and the whole line fits on a pallet of its own, it starts the
 * next pallet instead (the same 品番 kept together). */
export function packDraft(lines: DraftLine[], plan: Plan, spec: PalletSpec, mix = false): DraftPallet[] {
  const lineQty = new Map(lines.map((l) => [l.line_no, l.qty ?? 0]));
  const classes = new Map<string, DraftLine[]>();
  for (const l of lines) {
    if ((l.qty ?? 0) <= 0) continue;
    const k = String(l.class_code ?? "").trim().toUpperCase();
    classes.set(k, [...(classes.get(k) ?? []), l]);
  }
  const order = [...classes.keys()].sort((a, b) => (a === "" ? 1 : b === "" ? -1 : a.localeCompare(b)));
  const out: DraftPallet[] = [];
  for (const ck of order) {
    const g = classes.get(ck)!;
    const makerKg = new Map<string, number>();
    const maker = (l: DraftLine) => String(l.maker ?? "").trim().toUpperCase();
    const lineKg = (l: DraftLine) => {
      const e = plan.per.get(l.line_no);
      return e ? kgOf(e) : 0;
    };
    for (const l of g) makerKg.set(maker(l), (makerKg.get(maker(l)) ?? 0) + lineKg(l));
    g.sort((a, b) =>
      (makerKg.get(maker(b)) ?? 0) - (makerKg.get(maker(a)) ?? 0) || maker(a).localeCompare(maker(b)) ||
      lineKg(b) - lineKg(a) || a.line_no - b.line_no
    );
    for (const on of fillAll(g, plan, lineQty, spec, true)) {
      const put = new Map<number, number>();
      for (const l of on) put.set(l.line_no, (put.get(l.line_no) ?? 0) + l.qty);
      out.push({ no: 0, class_code: ck || null, lines: [...put].map(([line_no, qty]) => ({ line_no, qty })) });
    }
  }
  const put = out.filter((p) => p.lines.length);
  return (mix ? shareCodes(put, plan, lineQty, spec) : put).map((p, i) => ({ ...p, no: i + 1 }));
}
