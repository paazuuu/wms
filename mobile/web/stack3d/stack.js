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

/** The best place on the pallet for one more carton: as low as can be, with
 * something under all of it, against the others. */
export function placeOne(b, others, L, W) {
  const xs = new Set([0]), ys = new Set([0]);
  for (const o of others) {
    for (const v of [o.x, o.x + lenOf(o)]) xs.add(Math.round(v * 10) / 10);
    for (const v of [o.y, o.y + widOf(o)]) ys.add(Math.round(v * 10) / 10);
  }
  const at = { ...b };
  let best = null;
  for (const r of Math.abs(b.l - b.w) < EPS ? [0] : [0, 1]) {
    at.r = r;
    const l = lenOf(at), w = widOf(at);
    const wide = l > L + EPS || w > W + EPS;
    for (const x of wide ? [(L - l) / 2] : xs) {
      if (!wide && x + l > L + EPS) continue;
      for (const y of wide ? [(W - w) / 2] : ys) {
        if (!wide && y + w > W + EPS) continue;
        [at.x, at.y] = [x, y];
        at.z = restZ(at, others);
        // Half over nothing counts as much as standing 60 cm higher.
        const s = support(at, others);
        const cost = topOf(at) + (s < 0.95 ? (1 - s) * 120 : 0) + (steady(at, others) ? 0 : 40) + (x + y) * 0.01;
        if (!best || cost < best.cost - 1e-9) best = { cost, x, y, z: at.z, r };
      }
    }
  }
  [b.x, b.y, b.z, b.r] = [best.x, best.y, best.z, best.r];
  return b;
}

export const heightOf = (boxes) => boxes.reduce((a, b) => Math.max(a, topOf(b)), 0);

/** The whole pallet stacked anew: several orders tried, then the best of them
 * a little changed again and again while there is time ([ms], [tries]); the
 * lowest kept (of two alike, the one with the heavy ones lower). */
export function arrange(boxes, L, W, { ms = 400, tries = 400 } = {}) {
  const key = (b) => `${b.l}|${b.w}|${b.h}`;
  const groups = new Map();
  for (const b of boxes) {
    const g = groups.get(key(b)) ?? { kg: 0, n: 0 };
    g.kg += b.kg;
    g.n++;
    groups.set(key(b), g);
  }
  const each = (b) => groups.get(key(b)).kg / groups.get(key(b)).n;
  const dense = (b) => each(b) / (b.l * b.w * b.h);
  const same = (a, b) => key(a).localeCompare(key(b)) || b.kg - a.kg;
  const orders = [
    (a, b) => each(b) - each(a) || same(a, b),
    (a, b) => dense(b) - dense(a) || same(a, b),
    (a, b) => b.l * b.w - a.l * a.w || same(a, b),
    (a, b) => b.h - a.h || each(b) - each(a) || same(a, b),
    (a, b) => b.l * b.w * b.h - a.l * a.w * a.h || same(a, b),
  ];
  let best = null;
  const attempt = (order) => {
    const put = [];
    for (const b of order) put.push(placeOne({ ...b, of: b }, put, L, W));
    const kg = put.reduce((a, b) => a + b.kg, 0) || 1;
    const middle = put.reduce((a, b) => a + b.kg * (b.z + b.h / 2), 0) / kg;
    const loose = tipping(put).length;
    const cost = heightOf(put) + middle * 0.3 + loose * 25;
    if (!best || cost < best.cost - 1e-6) best = { cost, put, order };
  };
  for (const by of orders) attempt([...boxes].sort(by));
  // Always the same numbers: the same cartons are stacked the same way.
  let n = 11;
  const rnd = (to) => (n = (n * 48271) % 2147483647) % to;
  const until = Date.now() + ms;
  for (let i = 0; groups.size > 1 && i < tries && Date.now() < until; i++) {
    const order = [...best.order];
    for (let k = rnd(3) + 1; k > 0; k--) {
      const [b] = order.splice(rnd(order.length), 1);
      order.splice(rnd(order.length + 1), 0, b);
    }
    attempt(order);
  }
  if (!best || !best.put.length) return boxes;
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
  for (const b of boxes.filter((b) => !b.at).sort((a, c) => c.l * c.w - a.l * a.w)) on.push(placeOne(b, on, L, W));
  return boxes;
}

/** What is to be looked at on a pallet: too high (with the pallet, cm), too
 * heavy, cartons that do not stand by themselves, and codes mixed. */
export function check(boxes, { deck, maxH, maxKg }) {
  const height = boxes.length ? deck + heightOf(boxes) : 0;
  const kg = boxes.reduce((a, b) => a + b.kg, 0);
  return {
    height,
    kg,
    high: height > maxH + 0.5,
    heavy: kg > maxKg + 0.05,
    loose: tipping(boxes),
    codes: [...new Set(boxes.map((b) => b.cls ?? ""))].sort(),
  };
}

/** The order they are put on: from below, and from the back corner. */
export const loadingOrder = (boxes) => [...boxes].sort((a, b) => a.z - b.z || a.y - b.y || a.x - b.x);
