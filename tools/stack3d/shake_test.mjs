import { test } from "node:test";
import assert from "node:assert/strict";
import RAPIER from "../../mobile/web/stack3d/rapier.js";
import { arrange } from "../../mobile/web/stack3d/stack.js";
import { trial } from "../../mobile/web/stack3d/shake.js";

await RAPIER.init();
const box = (l, w, h, kg, x = {}) => ({ l, w, h, kg, x: 0, y: 0, z: 0, r: 0, ...x });
function run(boxes, pull) {
  const t = trial(RAPIER, boxes, { L: 110, W: 110, deck: 15, pull });
  while (t.step());
  const r = t.fell();
  t.free();
  return r;
}

test("a low, full stack stands a lorry braking, and slides when pulled harder than it grips", () => {
  const bs = arrange(Array.from({ length: 12 }, () => box(55, 36, 30, 8)), 110, 110);
  assert.deepEqual(run(bs, 0.3), { moved: [], alone: [] });
  const hard = run(bs, 0.6);
  assert.ok(hard.moved.length > 0 && hard.alone.length === 0);
});

test("one mostly over nothing falls by itself", () => {
  const r = run([box(40, 40, 30, 8), box(40, 40, 30, 8, { x: 25, z: 30 })], 0);
  assert.deepEqual(r, { moved: [1], alone: [1] });
});

test("a thin tower falls when pulled, not when let be", () => {
  const tower = Array.from({ length: 5 }, (_, i) => box(30, 30, 40, 5, { x: 40, y: 40, z: i * 40 }));
  assert.deepEqual(run(tower, 0).moved, []);
  assert.ok(run(tower, 0.3).moved.length > 0);
});
