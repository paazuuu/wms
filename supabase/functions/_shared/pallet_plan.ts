// パレットの高さと重さの見積もり (0289–0291), the pure parts. A carton
// weighs the products in it (one piece's weight from the knowledge, which
// is right × 入数) + the empty carton (ダンボールだけ: put in by hand, else
// estimated from its size) + its packing (梱包材, only when put in). The
// cartons of each line, their volume and weight, give how many pallets are
// needed to stay under the height; a pallet the AI made too tall is split.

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
  /** How much of the space cartons fill (gaps between them). */
  fill: number;
};

export const PALLET_DEFAULTS: PalletSpec = {
  max_height_cm: 140,
  base_l_cm: 110,
  base_w_cm: 110,
  deck_cm: 15,
  max_kg: 800,
  pallet_kg: 20,
  wrap_kg: 0.5,
  packing_kg: 0.1,
  board_kg_m2: 0.65,
  fill: 0.85,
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

export type LineEst = {
  cartons: number;
  vol_m3: number;
  /** Goods + cartons + packing (null: not known). */
  kg: number | null;
  /** How it was found: carton (its 入数 and size), weight (only one piece's
   * weight: typical cartons), typical (nothing known). */
  basis: "carton" | "weight" | "typical";
  tare_kg: number | null;
  tare_estimated: boolean;
};

export type PlanLine = { line_no?: number | null; qty: number | null; weight_g?: number | null; carton?: CartonFact | null };

/** One line's cartons, volume and weight. */
export function estimateLine(l: PlanLine, spec: PalletSpec): LineEst {
  const qty = Math.max(0, l.qty ?? 0);
  const c = l.carton ?? null;
  const pcs = c?.pcs && c.pcs > 0 ? c.pcs : null;
  const dims = c?.l && c?.w && c?.h ? [c.l, c.w, c.h] : null;
  if (pcs && dims) {
    const cartons = Math.ceil(qty / pcs);
    const tareKnown = c?.tare != null;
    const tare = tareKnown ? c!.tare! : tareEstimate(dims[0], dims[1], dims[2], spec.board_kg_m2);
    const packing = c?.packing ?? 0;
    let kg: number | null = null;
    if (l.weight_g != null) kg = (qty * l.weight_g) / 1000 + cartons * (tare + packing);
    // A whole carton's weight (an old PL's, or estimated: for reference):
    // the last carton, part full, weighs only what is in it.
    else if (c?.kg != null) kg = (qty / pcs) * Math.max(0, c.kg - tare - packing) + cartons * Math.min(c.kg, tare + packing);
    return {
      cartons,
      vol_m3: (cartons * dims[0] * dims[1] * dims[2]) / 1e6,
      kg: kg === null ? null : Math.round(kg * 10) / 10,
      basis: "carton",
      tare_kg: tare,
      tare_estimated: !tareKnown,
    };
  }
  // The size not known: the volume by the like 品番s (0320), else a typical
  // carton's. The app reckons the same (pcLineLoad).
  const by = c?.m3_pc ? qty * c.m3_pc : null;
  if (pcs) {
    const cartons = Math.ceil(qty / pcs);
    const tare = c?.tare ?? tareEstimate(40, 30, 25, spec.board_kg_m2);
    const empty = tare + (c?.packing ?? 0);
    const kg = l.weight_g != null
      ? (qty * l.weight_g) / 1000 + cartons * empty
      : c?.kg != null
      ? (qty / pcs) * Math.max(0, c.kg - empty) + cartons * Math.min(c.kg, empty)
      : null;
    return {
      cartons,
      vol_m3: cartons * (c?.m3_pc ? c.m3_pc * pcs : TYPICAL_CARTON.m3),
      kg: kg === null ? null : Math.round(kg * 10) / 10,
      basis: "carton",
      tare_kg: tare,
      tare_estimated: c?.tare == null,
    };
  }
  const likely = by === null ? null : Math.max(1, Math.ceil(by / TYPICAL_CARTON.m3));
  if (l.weight_g != null && l.weight_g > 0) {
    const goods = (qty * l.weight_g) / 1000;
    const cartons = likely ?? Math.max(1, Math.ceil(goods / TYPICAL_CARTON.goods_kg));
    const tare = tareEstimate(40, 30, 25, spec.board_kg_m2);
    return {
      cartons,
      vol_m3: by ?? cartons * TYPICAL_CARTON.m3,
      kg: Math.round((goods + cartons * tare) * 10) / 10,
      basis: "weight",
      tare_kg: tare,
      tare_estimated: true,
    };
  }
  const cartons = likely ?? Math.max(1, Math.ceil(qty / TYPICAL_CARTON.pcs));
  return { cartons, vol_m3: by ?? cartons * TYPICAL_CARTON.m3, kg: null, basis: "typical", tare_kg: null, tare_estimated: true };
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
  return {
    per,
    total_m3: Math.round(m3 * 100) / 100,
    total_kg: Math.round(kg),
    cap_m3: Math.round(cap_m3 * 100) / 100,
    cap_kg,
    min_pallets: Math.max(1, Math.ceil(m3 / cap_m3), Math.ceil(kg / cap_kg)),
    known,
  };
}

/** A pallet as packed: its lines (line_no, qty). */
export type PalletLines = { lines: { line_no?: number | null; qty?: number | null }[] };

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
    kg += (e.kg ?? e.cartons * TYPICAL_CARTON.goods_kg) * share;
  }
  const area = (spec.base_l_cm * spec.base_w_cm) / 1e4;
  const height = spec.deck_cm + (m3 / (area * spec.fill)) * 100;
  return {
    cartons: Math.ceil(cartons - 1e-9),
    m3: Math.round(m3 * 100) / 100,
    kg: Math.round(kg + spec.pallet_kg + spec.wrap_kg),
    height_cm: Math.round(height),
  };
}

type SplitLine = { line_no?: number | null; qty?: number | null } & Record<string, unknown>;
type SplitPallet = { no: number; lines: SplitLine[] } & Record<string, unknown>;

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
  const capM3 = plan.cap_m3 * 1.02, capKg = plan.cap_kg * 1.02;
  for (const p of pallets) {
    const f = palletFigures(p, plan, lineQty, spec);
    if (f.m3 <= capM3 && f.kg - spec.pallet_kg - spec.wrap_kg <= capKg) {
      out.push(p);
      continue;
    }
    split.push(p.no);
    let cur: SplitLine[] = [];
    let m3 = 0, kg = 0;
    const flush = () => {
      if (cur.length) out.push({ ...p, lines: cur });
      cur = [];
      m3 = 0;
      kg = 0;
    };
    for (const l of p.lines) {
      const e = plan.per.get(l.line_no ?? -1);
      const all = lineQty.get(l.line_no ?? -1) ?? 0;
      let left = l.qty ?? 0;
      if (!e || !all || e.cartons <= 0) {
        cur.push(l);
        continue;
      }
      const perPiece = { m3: e.vol_m3 / all, kg: (e.kg ?? e.cartons * TYPICAL_CARTON.goods_kg) / all };
      const step = Math.max(1, Math.round(all / e.cartons)); // one carton's pieces
      while (left > 0) {
        const roomM3 = plan.cap_m3 - m3, roomKg = plan.cap_kg - kg;
        let fit = Math.floor(Math.min(roomM3 / perPiece.m3, roomKg / Math.max(perPiece.kg, 1e-9)));
        fit = Math.floor(fit / step) * step;
        if (fit <= 0) {
          if (cur.length) {
            flush();
            continue;
          }
          fit = step; // a single carton bigger than a pallet: on its own
        }
        const take = Math.min(left, fit);
        cur.push({ ...l, qty: take });
        m3 += take * perPiece.m3;
        kg += take * perPiece.kg;
        left -= take;
      }
    }
    flush();
  }
  return { pallets: out.map((p, i) => ({ ...p, no: i + 1 })), split };
}

/** A line for the draft: its 識別コード (HL, BL …) and maker as well. */
export type DraftLine = PlanLine & { line_no: number; product_code?: string | null; maker?: string | null; class_code?: string | null };
export type DraftPallet = { no: number; class_code: string | null; lines: { line_no: number; qty: number }[] };

/** 計算での振り分け (the draft, no AI): every piece put, always. One
 * 識別コード to a pallet (the rules: different codes on different
 * pallets); within it the makers with the most weight first, and each
 * maker's heaviest lines first (heavy at the bottom, the first pallets).
 * Pallets are filled to the volume under the height and to the weight; a
 * line is cut at whole cartons only when it must be — when the room left
 * is small and the whole line fits on a pallet of its own, it starts the
 * next pallet instead (the same 品番 kept together). */
export function packDraft(lines: DraftLine[], plan: Plan, spec: PalletSpec): DraftPallet[] {
  void spec;
  const kgOf = (e: LineEst) => e.kg ?? e.cartons * TYPICAL_CARTON.goods_kg;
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
    let cur: DraftPallet = { no: 0, class_code: ck || null, lines: [] };
    let m3 = 0, kg = 0;
    const open = () => {
      cur = { no: out.length + 1, class_code: ck || null, lines: [] };
      out.push(cur);
      m3 = 0;
      kg = 0;
    };
    const put = (line_no: number, qty: number) => {
      const at = cur.lines.find((x) => x.line_no === line_no);
      if (at) at.qty += qty;
      else cur.lines.push({ line_no, qty });
    };
    open();
    for (const l of g) {
      const all = l.qty ?? 0;
      const e = plan.per.get(l.line_no);
      if (!e || e.cartons <= 0) {
        put(l.line_no, all);
        continue;
      }
      const pm3 = e.vol_m3 / all, pkg = kgOf(e) / all;
      const step = Math.max(1, Math.round(all / e.cartons)); // one carton's pieces
      const roomM3 = plan.cap_m3 - m3, roomKg = plan.cap_kg - kg;
      const fitsHere = all * pm3 <= roomM3 && all * pkg <= roomKg;
      const fitsAlone = all * pm3 <= plan.cap_m3 && all * pkg <= plan.cap_kg;
      if (!fitsHere && fitsAlone && cur.lines.length && (roomM3 < plan.cap_m3 * 0.2 || roomKg < plan.cap_kg * 0.2)) open();
      let left = all;
      while (left > 0) {
        let fit = Math.floor(Math.min((plan.cap_m3 - m3) / pm3, (plan.cap_kg - kg) / Math.max(pkg, 1e-9)) + 1e-9);
        fit = Math.floor(fit / step) * step;
        if (fit <= 0) {
          if (cur.lines.length) {
            open();
            continue;
          }
          fit = step; // one carton bigger than a pallet: on its own
        }
        const take = Math.min(left, fit);
        put(l.line_no, take);
        m3 += take * pm3;
        kg += take * pkg;
        left -= take;
      }
    }
  }
  return out.filter((p) => p.lines.length).map((p, i) => ({ ...p, no: i + 1 }));
}
