import { test } from "node:test";
import assert from "node:assert/strict";
import RAPIER from "../../mobile/web/stack3d/rapier.js";
import { arrange, check, heightOf } from "../../mobile/web/stack3d/stack.js";
import { trial } from "../../mobile/web/stack3d/shake.js";
import { steadiest } from "../../mobile/web/stack3d/steady.js";

await RAPIER.init();
const pallet = { L: 110, W: 110, deck: 15 };
const box = (l, w, h, kg) => ({ l, w, h, kg, x: 0, y: 0, z: 0, r: 0 });
const moved = (bs, pull) => {
  const it = trial(RAPIER, bs, { ...pallet, pull });
  while (it.step());
  const n = it.fell().moved.length;
  it.free();
  return n;
};
/** 24 cartons of four kinds, mixed by [n]. */
function load(n) {
  const kinds = [[48, 23, 27, 5.5], [40, 30, 25, 7], [36.5, 33, 31, 12], [39, 27, 23, 8]];
  return Array.from({ length: 24 }, () => box(...kinds[(n = (n * 16807) % 2147483647) % 4]));
}

test("never less steady than the usual way, and at times much more", async () => {
  const sum = (bs) => 3 * moved(bs, 0.2) + 2 * moved(bs, 0.3) + moved(bs, 0.4);
  let usual = 0, now = 0;
  for (const n of [3, 5, 8]) {
    const bs = load(n), a = sum(arrange(load(n), 110, 110)), best = await steadiest(RAPIER, bs, pallet);
    assert.equal(best.risk, sum(best.put));
    assert.equal(best.moved, moved(best.put, 0.3));
    assert.ok(best.risk <= a, `${best.risk} of ${a}`);
    assert.deepEqual(check(best.put, { deck: 15, maxH: 999, maxKg: 999 }).loose, []);
    assert.ok(bs.every((b) => b.z === 0), "nothing touched till it is taken");
    [usual, now] = [usual + a, now + best.risk];
  }
  assert.ok(now < usual, `${now} of ${usual}`);
});

test("the limit is kept to when it can be; stopped, there is nothing", async () => {
  const bs = load(3), low = heightOf(arrange(load(3), 110, 110)) + 15;
  assert.ok((await steadiest(RAPIER, bs, pallet, { maxH: low })).height + 15 <= low + 0.01);
  assert.ok(await steadiest(RAPIER, bs, pallet, { maxH: 30 }), "too high every way: still the best of them");
  assert.equal(await steadiest(RAPIER, bs, pallet, { rest: async () => false }), null);
});
