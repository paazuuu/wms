// Where the cartons stand on a pallet: the sums, without a screen.
//
// Centimetres, from the pallet's corner: x along its length, y along its
// width, z up from the boards. A carton is {l, w, h, kg, x, y, z, r}: its
// size, its corner and whether it is turned a quarter (r: 0 or 1). It is
// never laid on its side: the way up of what is in it is not known.

const EPS = 0.05;

export const lenOf = (b) => (b.r ? b.w : b.l);
export const widOf = (b) => (b.r ? b.l : b.w);
export const topOf = (b) => b.z + b.h;

const cross = (a0, a1, b0, b1) => Math.max(0, Math.min(a1, b1) - Math.max(a0, b0));

/** How much of the two stands over one another (cm²). */
export const overlap = (a, b) =>
  cross(a.x, a.x + lenOf(a), b.x, b.x + lenOf(b)) * cross(a.y, a.y + widOf(a), b.y, b.y + widOf(b));
const over = (a, b) =>
  cross(a.x, a.x + lenOf(a), b.x, b.x + lenOf(b)) > EPS && cross(a.y, a.y + widOf(a), b.y, b.y + widOf(b)) > EPS;

/** Two cartons in the same place. */
export const clash = (a, b) => over(a, b) && cross(a.z, topOf(a), b.z, topOf(b)) > EPS;

/** How high a carton comes to stand, put down where [b] is. */
export function restZ(b, others) {
  let z = 0;
  for (const o of others) if (o !== b && topOf(o) > z && over(b, o)) z = topOf(o);
  return z;
}

/** How much of its bottom has something under it (0–1). */
export function support(b, others) {
  if (b.z < EPS) return 1;
  let area = 0;
  for (const o of others) if (o !== b && Math.abs(topOf(o) - b.z) < EPS) area += overlap(b, o);
  return Math.min(1, area / (b.l * b.w));
}

/** What is under [b]: how much of its bottom is on something (cm²), from
 * where to where, and each with its share and the middle of it. */
function under(b, others) {
  const u = { area: 0, x0: Infinity, x1: -Infinity, y0: Infinity, y1: -Infinity, on: [] };
  for (const o of others) {
    if (o === b || Math.abs(topOf(o) - b.z) >= EPS || !over(b, o)) continue;
    const x0 = Math.max(b.x, o.x), x1 = Math.min(b.x + lenOf(b), o.x + lenOf(o));
    const y0 = Math.max(b.y, o.y), y1 = Math.min(b.y + widOf(b), o.y + widOf(o));
    const area = (x1 - x0) * (y1 - y0);
    u.area += area;
    u.on.push({ o, area, x: (x0 + x1) / 2, y: (y0 + y1) / 2 });
    [u.x0, u.x1, u.y0, u.y1] = [Math.min(u.x0, x0), Math.max(u.x1, x1), Math.min(u.y0, y0), Math.max(u.y1, y1)];
  }
  return u;
}

/** Most of its bottom on something, and that on both sides of where its
 * weight is ([cx], [cy]), each way; else it tips. */
function holds(b, u, cx, cy) {
  const dx = lenOf(b) * 0.15, dy = widOf(b) * 0.15;
  return u.area / (b.l * b.w) >= 0.6 && u.x0 < cx - dx && u.x1 > cx + dx && u.y0 < cy - dy && u.y1 > cy + dy;
}

/** Does it stand by itself, with nothing on it? */
export const steady = (b, others) =>
  b.z < EPS || holds(b, under(b, others), b.x + lenOf(b) / 2, b.y + widOf(b) / 2);

/** The cartons that would tip, with what stands on them: a load on the part
 * that sticks out counts too. */
export function tipping(boxes) {
  const load = new Map(boxes.map((b) => [b, { kg: 0, x: 0, y: 0 }]));
  const add = (b, kg, x, y) => {
    const l = load.get(b);
    l.kg += kg;
    l.x += kg * x;
    l.y += kg * y;
  };
  const bad = [];
  for (const b of [...boxes].sort((a, c) => c.z - a.z)) {
    add(b, Math.max(0.1, b.kg), b.x + lenOf(b) / 2, b.y + widOf(b) / 2);
    if (b.z < EPS) continue;
    const l = load.get(b), u = under(b, boxes);
    if (!holds(b, u, l.x / l.kg, l.y / l.kg)) bad.push(b);
    for (const s of u.on) add(s.o, (l.kg * s.area) / u.area, s.x, s.y);
  }
  return bad;
}

/** Each carton let down onto what is under it, the lowest first. */
export function settle(boxes) {
  const done = [];
  for (const b of [...boxes].sort((a, c) => a.z - c.z)) {
    b.z = restZ(b, done);
    done.push(b);
  }
  return boxes;
}

/** Kept on the pallet: a carton as long as it or longer, in its middle. */
export function keepOn(b, L, W) {
  b.x = lenOf(b) >= L ? (L - lenOf(b)) / 2 : Math.min(Math.max(b.x, 0), L - lenOf(b));
  b.y = widOf(b) >= W ? (W - widOf(b)) / 2 : Math.min(Math.max(b.y, 0), W - widOf(b));
  return b;
}

/** Put against the edges near it: the other cartons' and the pallet's. */
export function snap(b, others, L, W, near = 3) {
  const pull = (v, size, edges) => {
    let best = v, d = near;
    for (const e of edges) {
      for (const c of [e, e - size]) if (Math.abs(c - v) < d) [best, d] = [c, Math.abs(c - v)];
    }
    return best;
  };
  const beside = others.filter((o) => o !== b);
  b.x = pull(b.x, lenOf(b), [0, L, ...beside.flatMap((o) => [o.x, o.x + lenOf(o)])]);
  b.y = pull(b.y, widOf(b), [0, W, ...beside.flatMap((o) => [o.y, o.y + widOf(o)])]);
  return keepOn(b, L, W);
}

// What a place costs beside its height (cm): steady before low. Chosen by
// shaking real loads (shake.js): nothing sticks out any more, half as many
// cartons move, and the pallets come out a centimetre or so higher.
const BARE = 400; // all of its bottom over nothing (the first 2% are let be)
const CORNER = 25; // a corner with nothing under it
const TIPS = 80; // it would not stand by itself
const WEAK = 40; // all of it on cartons much lighter than itself
const ALONE = 30; // nothing beside it to lean on
// And two that are only tried (steady.js): on one carton alone, so that
// nothing is bound together; high on a narrow foot with nothing beside it.
const USUAL = { single: 0, slim: 0, alone: ALONE };

/** A pallet being filled, kept as plain rows of numbers: what is tried
 * thousands of times. */
class Pile {
  /** [lean] false: placed without seeking its neighbours' sides, which now
   * and then leaves a layer one short; `risk` says it all the same. */
  constructor(L, W, n, lean = true, taste = {}) {
    [this.L, this.W, this.n, this.lean] = [L, W, 0, lean];
    this.taste = { ...USUAL, ...taste };
    for (const k of ["x0", "x1", "y0", "y1", "top", "h", "kg"]) this[k] = new Float64Array(n);
    this.high = []; // its cartons, the highest top first
    this.xs = [0]; // where one may begin: at the pallet's edge, or another's end
    this.ys = [0];
    this.tried = 0;
  }

  get height() {
    return this.high.length ? this.top[this.high[0]] : 0;
  }

  add(x, y, z, l, w, h, kg) {
    const i = this.n++, top = z + h;
    [this.x0[i], this.x1[i], this.y0[i], this.y1[i], this.top[i]] = [x, x + l, y, y + w, top];
    [this.h[i], this.kg[i]] = [h, kg];
    let k = 0;
    while (k < this.high.length && this.top[this.high[k]] > top) k++;
    this.high.splice(k, 0, i);
    for (const [at, v] of [[this.xs, x], [this.xs, x + l], [this.ys, y], [this.ys, y + w]]) {
      const r = Math.round(v * 10) / 10;
      let k = 0;
      while (k < at.length && at[k] < r) k++;
      if (at[k] !== r) at.splice(k, 0, r);
    }
  }

  /** The best place for one of l × w × h and kg: low, with something as heavy
   * under all of it, against the others. `risk`: what is not so there. */
  place(l0, w0, h, kg) {
    const { L, W, x0, x1, y0, y1, top, high } = this;
    const { single, slim, alone: apart } = this.taste;
    const best = { cost: Infinity, x: 0, y: 0, z: 0, r: 0, risk: 0 };
    for (let r = 0; r < (Math.abs(l0 - w0) < EPS ? 1 : 2); r++) {
      const l = r ? w0 : l0, w = r ? l0 : w0;
      const wide = l > L + EPS || w > W + EPS;
      for (const x of wide ? [(L - l) / 2] : this.xs) {
        if (!wide && x + l > L + EPS) break;
        for (const y of wide ? [(W - w) / 2] : this.ys) {
          if (!wide && y + w > W + EPS) break;
          this.tried++;
          let z = 0;
          for (const i of high) {
            if (Math.min(x + l, x1[i]) - Math.max(x, x0[i]) > EPS && Math.min(y + w, y1[i]) - Math.max(y, y0[i]) > EPS) {
              z = top[i];
              break;
            }
          }
          const low = z + h + (x + y) * 0.01;
          let cost = low;
          if (cost >= best.cost - 1e-9) continue;
          if (z >= EPS) {
            const ex = l * 0.08, ey = w * 0.08;
            let on = 0, light = 0, c00 = false, c10 = false, c01 = false, c11 = false;
            let area = 0, a0 = Infinity, a1 = -Infinity, b0 = Infinity, b1 = -Infinity;
            for (const i of high) {
              if (top[i] < z - EPS) break;
              if (top[i] > z + EPS) continue;
              const u0 = Math.max(x, x0[i]), u1 = Math.min(x + l, x1[i]), v0 = Math.max(y, y0[i]), v1 = Math.min(y + w, y1[i]);
              if (u1 - u0 <= EPS || v1 - v0 <= EPS) continue;
              const a = (u1 - u0) * (v1 - v0);
              area += a;
              on++;
              if (this.kg[i] < kg * 0.8) light += a * (1 - this.kg[i] / kg);
              const west = u0 <= x + ex, east = u1 >= x + l - ex, north = v0 <= y + ey, south = v1 >= y + w - ey;
              c00 ||= west && north;
              c10 ||= east && north;
              c01 ||= west && south;
              c11 ||= east && south;
              [a0, a1, b0, b1] = [Math.min(a0, u0), Math.max(a1, u1), Math.min(b0, v0), Math.max(b1, v1)];
            }
            const s = Math.min(1, area / (l * w)), cx = x + l / 2, cy = y + w / 2;
            if (s < 0.98) cost += (0.98 - s) * BARE;
            if (on < 2) cost += single;
            cost += (light / (l * w)) * WEAK + (4 - c00 - c10 - c01 - c11) * CORNER;
            if (!(s >= 0.6 && a0 < cx - l * 0.15 && a1 > cx + l * 0.15 && b0 < cy - w * 0.15 && b1 > cy + w * 0.15)) cost += TIPS;
          }
          if (cost >= best.cost - 1e-9) continue;
          let beside = 0;
          for (let i = 0; i < this.n; i++) {
            const dz = Math.min(z + h, top[i]) - Math.max(z, top[i] - this.h[i]);
            if (dz <= EPS) continue;
            const dx = Math.min(x + l, x1[i]) - Math.max(x, x0[i]), dy = Math.min(y + w, y1[i]) - Math.max(y, y0[i]);
            if (dy > EPS && (Math.abs(x1[i] - x) < 1 || Math.abs(x0[i] - x - l) < 1)) beside += dy * dz;
            if (dx > EPS && (Math.abs(y1[i] - y) < 1 || Math.abs(y0[i] - y - w) < 1)) beside += dx * dz;
          }
          const bare = 1 - beside / (2 * (l + w) * h);
          const alone = apart * bare;
          if (slim) cost += slim * bare * Math.max(0, (z + h) / Math.min(l, w) - 2);
          const risk = cost - low + alone;
          if (this.lean) cost += alone;
          if (cost < best.cost - 1e-9) [best.cost, best.x, best.y, best.z, best.r, best.risk] = [cost, x, y, z, r, risk];
        }
      }
    }
    return best;
  }
}

/** One more carton put in the best place among the others. */
export function placeOne(b, others, L, W) {
  const pile = new Pile(L, W, others.length);
  for (const o of others) pile.add(o.x, o.y, o.z, lenOf(o), widOf(o), o.h, o.kg);
  const at = pile.place(b.l, b.w, b.h, b.kg);
  [b.x, b.y, b.z, b.r] = [at.x, at.y, at.z, at.r];
  return b;
}

export const heightOf = (boxes) => boxes.reduce((a, b) => Math.max(a, topOf(b)), 0);

/** Bigger first, by the numbers alone: never by the order they came in. */
const bigger = (a, b) => b.l - a.l || b.w - a.w || b.h - a.h || b.kg - a.kg;

/** The whole pallet stacked anew: several orders tried, then the best of them
 * a little changed again and again ([tries]; [work] places looked at; [ms]);
 * the steadiest and lowest kept, with the heavy ones low.
 *
 * Without [ms] the same cartons are always stacked the same way: the app
 * (carton_stack.dart, the same sums) and the AI's side (pallet_plan.ts)
 * reckon a pallet's height by it, and it is what is seen here at first. */
export function arrange(boxes, L, W, { ms = Infinity, tries = 400, work = 300000, taste } = {}) {
  if (!boxes.length) return boxes;
  const m3 = (b) => b.l * b.w * b.h;
  const orders = [
    (a, b) => b.h - a.h || b.l * b.w - a.l * a.w || bigger(a, b),
    (a, b) => m3(b) - m3(a) || bigger(a, b),
    (a, b) => b.l * b.w - a.l * a.w || b.h - a.h || bigger(a, b),
    (a, b) => b.kg - a.kg || bigger(a, b),
    (a, b) => b.kg / m3(b) - a.kg / m3(a) || bigger(a, b),
  ];
  const all = boxes.reduce((a, b) => a + b.kg, 0) || 1;
  let best = null, looked = 0;
  const attempt = (order, lean) => {
    const pile = new Pile(L, W, order.length, lean, taste);
    const at = [];
    let middle = 0, risk = 0;
    for (const b of order) {
      const p = pile.place(b.l, b.w, b.h, b.kg);
      pile.add(p.x, p.y, p.z, p.r ? b.w : b.l, p.r ? b.l : b.w, b.h, b.kg);
      at.push(p);
      middle += (b.kg * (p.z + b.h / 2)) / all;
      risk += p.risk * 0.1;
      if (best && pile.height + middle + risk >= best.cost) break;
    }
    looked += pile.tried;
    let cost = pile.height + middle + risk;
    if (best && cost >= best.cost - 1e-6) return;
    const put = order.map((b, i) => ({ ...b, of: b, x: at[i].x, y: at[i].y, z: at[i].z, r: at[i].r }));
    cost += tipping(put).length * 25;
    if (!best || cost < best.cost - 1e-6) best = { cost, put, order, lean };
  };
  for (const by of orders) for (const lean of [true, false]) attempt([...boxes].sort(by), lean);
  const kinds = new Set(boxes.map((b) => `${b.l}|${b.w}|${b.h}`)).size;
  let n = 11;
  const rnd = (to) => (n = (n * 48271) % 2147483647) % to;
  const until = Date.now() + ms;
  for (let i = 0; kinds > 1 && i < tries && looked < work && Date.now() < until; i++) {
    const order = [...best.order];
    for (let k = rnd(3) + 1; k > 0; k--) {
      const [b] = order.splice(rnd(order.length), 1);
      order.splice(rnd(order.length + 1), 0, b);
    }
    attempt(order, i % 4 ? best.lean : !best.lean);
  }
  // The stack in the middle of the pallet.
  const dx = (L - Math.max(...best.put.map((b) => b.x + lenOf(b))) - Math.min(...best.put.map((b) => b.x))) / 2;
  const dy = (W - Math.max(...best.put.map((b) => b.y + widOf(b))) - Math.min(...best.put.map((b) => b.y))) / 2;
  for (const p of best.put) [p.of.x, p.of.y, p.of.z, p.of.r] = [p.x + dx, p.y + dy, p.z, p.r];
  return boxes;
}

/** The cartons as they were left ([at]: x, y, z, r); those new to the
 * pallet found a place. None left: all stacked anew. */
export function restore(boxes, L, W) {
  const kept = boxes.filter((b) => b.at);
  if (!kept.length) return arrange(boxes, L, W);
  for (const b of kept) {
    [b.x, b.y, b.z, b.r] = b.at;
    keepOn(b, L, W);
  }
  settle(kept);
  const on = [...kept];
  for (const b of boxes.filter((b) => !b.at).sort((a, c) => c.l * c.w - a.l * a.w || bigger(a, c))) on.push(placeOne(b, on, L, W));
  return boxes;
}

/** Longer or wider than the pallet, whichever way it is turned. */
export const tooBig = (b, L, W) => !(b.l <= L + EPS && b.w <= W + EPS) && !(b.w <= L + EPS && b.l <= W + EPS);

/** The cartons that would tip, and those that stick out over nothing by more
 * than a little. */
function loose(boxes) {
  const tips = new Set(tipping(boxes));
  return boxes.filter((b) => tips.has(b) || support(b, boxes) < 0.85);
}

/** What is to be looked at on a pallet: too high (with the pallet, cm), too
 * heavy, cartons bigger than the pallet ([L] × [W]), those that do not stand
 * by themselves, and codes mixed. */
export function check(boxes, { deck, maxH, maxKg, L = Infinity, W = Infinity }) {
  const height = boxes.length ? deck + heightOf(boxes) : 0;
  const kg = boxes.reduce((a, b) => a + b.kg, 0);
  return {
    height,
    kg,
    high: height > maxH + 0.5,
    heavy: kg > maxKg + 0.05,
    wide: boxes.filter((b) => tooBig(b, L, W)),
    loose: loose(boxes),
    codes: [...new Set(boxes.map((b) => b.cls ?? ""))].sort(),
  };
}

/** The order they are put on: from below, and from the back corner. */
export const loadingOrder = (boxes) => [...boxes].sort((a, b) => a.z - b.z || a.y - b.y || a.x - b.x);
