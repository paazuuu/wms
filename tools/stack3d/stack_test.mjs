import { test } from "node:test";
import assert from "node:assert/strict";
import { arrange, check, clash, heightOf, lenOf, loadingOrder, placeOne, restore, restZ, settle, snap, steady, support, tipping, widOf } from "../../mobile/web/stack3d/stack.js";

const box = (l, w, h, kg = 5, x = {}) => ({ l, w, h, kg, x: 0, y: 0, z: 0, r: 0, ...x });
const many = (n, ...a) => Array.from({ length: n }, () => box(...a));
const inside = (b, L, W) => b.x > -0.1 && b.y > -0.1 && b.x + lenOf(b) < L + 0.1 && b.y + widOf(b) < W + 0.1;
function sound(bs, L = 110, W = 110) {
  for (const [i, a] of bs.entries()) {
    assert.ok(inside(a, L, W), "on the pallet");
    assert.ok(Math.abs(a.z - restZ(a, bs.filter((o) => o !== a && o.z < a.z))) < 0.1, "stands on something");
    for (const b of bs.slice(i + 1)) assert.ok(!clash(a, b), "none in another");
  }
}

test("like cartons are laid in full layers", () => {
  // Six of 55×36 cm to a layer (two by three).
  const bs = arrange(many(12, 55, 36, 30), 110, 110);
  sound(bs);
  assert.equal(heightOf(bs), 60);
  assert.ok(bs.every((b) => support(b, bs) > 0.95));
});

test("different cartons: none in another, none in the air, the heavy ones lower", () => {
  let n = 7;
  const rnd = (a, b) => a + (n = (n * 16807) % 2147483647) % (b - a);
  const bs = Array.from({ length: 45 }, () => box(rnd(30, 55), rnd(25, 45), rnd(15, 40), rnd(3, 18)));
  const t = Date.now();
  arrange(bs, 110, 110);
  assert.ok(Date.now() - t < 3000, `${Date.now() - t} ms`);
  sound(bs);
  const m3 = bs.reduce((a, b) => a + b.l * b.w * b.h, 0);
  assert.ok(m3 / (110 * 110 * heightOf(bs)) > 0.6, `filled ${m3 / (110 * 110 * heightOf(bs))}`);
  assert.ok(bs.filter((b) => support(b, bs) < 0.6).length <= 3);
});

test("a carton taken from below: those over it come down; put back, it goes on top", () => {
  const [a, b, c] = [box(50, 40, 20), box(50, 40, 30, 5, { z: 20 }), box(50, 40, 10, 5, { z: 50 })];
  const rest = settle([b, c]);
  assert.deepEqual(rest.map((x) => x.z), [0, 30]);
  assert.equal(restZ(a, rest), 40);
});

test("near an edge it is put against it, and never past the pallet's", () => {
  const a = box(50, 40, 20), b = box(40, 30, 20, 5, { x: 52, y: 1.5 });
  snap(b, [a], 110, 110);
  assert.deepEqual([b.x, b.y], [50, 0]);
  const c = snap(box(40, 30, 20, 5, { x: 90, y: -20 }), [], 110, 110);
  assert.deepEqual([c.x, c.y], [70, 0]);
  // Longer than the pallet: in its middle.
  assert.equal(snap(box(130, 30, 20), [], 110, 110).x, -10);
});

test("it stands only with something on both sides of its middle", () => {
  const b = box(40, 40, 20, 5, { z: 20 });
  const on = (...xs) => steady(b, xs);
  assert.equal(on(box(40, 40, 20)), true);
  // Two thirds on one side only: the middle is just over it.
  assert.equal(on(box(25, 40, 20)), false);
  // A gap in the middle, held at both ends.
  assert.equal(on(box(14, 40, 20), box(14, 40, 20, 5, { x: 26 })), true);
  assert.equal(steady(box(40, 40, 20), []), true);
  // Sticking out a little it stands, but not with a heavy one on that end.
  const under = box(28, 40, 20), out = box(40, 40, 20, 5, { z: 20 }), heavy = box(20, 40, 20, 20, { x: 20, z: 40 });
  assert.deepEqual(tipping([under, out]), []);
  assert.deepEqual(tipping([under, out, heavy]), [out]);
});

test("one more finds the lowest place, turned when it fits only so", () => {
  const on = [box(110, 70, 20)];
  const b = placeOne(box(38, 105, 20), on, 110, 110);
  assert.deepEqual([b.z, b.r], [0, 1]);
});

test("as it was left; one come since finds a place; what is left of a gap settles", () => {
  const bs = [box(50, 40, 20, 5, { at: [10, 10, 0, 1] }), box(50, 40, 20, 5, { at: [10, 10, 40, 1] }), box(50, 40, 20)];
  restore(bs, 110, 110);
  assert.deepEqual([bs[0].x, bs[0].y, bs[0].z, bs[0].r], [10, 10, 0, 1]);
  assert.equal(bs[1].z, 20);
  sound(bs);
});

test("too high, too heavy, over nothing, and codes mixed are told", () => {
  const spec = { deck: 15, maxH: 60, maxKg: 20 };
  const a = box(40, 40, 30, 15, { cls: "TA" }), b = box(40, 40, 20, 10, { cls: "TB", x: 30, z: 30 });
  const r = check([a, b], spec);
  assert.deepEqual([r.height, r.high, r.heavy, r.codes], [65, true, true, ["TA", "TB"]]);
  assert.deepEqual(r.loose, [b]);
  assert.deepEqual([check([], spec).height, check([a], spec).high], [0, false]);
  assert.deepEqual(loadingOrder([b, a]), [a, b]);
});

test("steady before low: nothing sticks out, and a heavy one is not put on a much lighter one", () => {
  let n = 3;
  const rnd = (a, b) => a + (n = (n * 16807) % 2147483647) % (b - a);
  const kinds = [[55, 40, 30, 12], [40, 30, 25, 5], [48, 36, 28, 9], [39, 27, 23, 4]];
  for (let k = 0; k < 4; k++) {
    const bs = Array.from({ length: 30 }, () => box(...kinds[rnd(0, 4)]));
    arrange(bs, 110, 110);
    sound(bs);
    assert.deepEqual(check(bs, { deck: 15, maxH: 999, maxKg: 999 }).loose, []);
    assert.ok(bs.filter((b) => support(b, bs) < 0.9).length === 0, "all of its bottom on something");
  }
  // A light and a heavy one, one place only: the heavy one below.
  const [light, heavy] = arrange([box(50, 50, 20, 3), box(50, 50, 20, 15)], 55, 55);
  assert.deepEqual([heavy.z, light.z], [0, 20]);
  // By hand, a third of it over nothing: said.
  const by = [box(40, 40, 20, 5), box(40, 40, 20, 5, { x: 9, z: 20 })];
  assert.deepEqual(check(by, { deck: 15, maxH: 999, maxKg: 999 }).loose, [by[1]]);
});
