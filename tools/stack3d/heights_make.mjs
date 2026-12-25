// heights.json anew: made-up pallets and how high stack.js stacks them. The
// app's own sums (carton_stack.dart) must come to the same.
//   node tools/stack3d/heights_make.mjs
import { writeFileSync } from "node:fs";
import { arrange, heightOf, restore } from "../../mobile/web/stack3d/stack.js";

let n = 5;
const rnd = (a, b) => a + (n = (n * 16807) % 2147483647) % (b - a);
const tenth = (v) => Math.round(v * 10) / 10;
const out = [];
for (const [L, W, count, kinds] of [[110, 110, 12, 1], [110, 110, 30, 4], [110, 110, 45, 9], [120, 80, 26, 6], [120, 100, 38, 38], [110, 110, 3, 3]]) {
  const sizes = Array.from({ length: kinds }, () => [tenth(rnd(280, 560) / 10), tenth(rnd(200, 420) / 10), tenth(rnd(150, 380) / 10)]);
  const boxes = Array.from({ length: count }, (_, i) => [...sizes[i % kinds], tenth(rnd(30, 180) / 10)]);
  const make = () => boxes.map(([l, w, h, kg]) => ({ l, w, h, kg, x: 0, y: 0, z: 0, r: 0 }));
  const all = arrange(make(), L, W);
  // Two of three left where they were, the others found a place.
  const left = all.map((b, i) => (i % 3 ? [b.x, b.y, b.z, b.r].map(tenth) : null));
  const back = restore(make().map((b, i) => ({ ...b, at: left[i] })), L, W);
  out.push({ L, W, boxes, height: heightOf(all), left, restored: heightOf(back) });
}
// One longer than the pallet.
const wide = [[130, 40, 20, 9], [60, 40, 20, 5]];
out.push({ L: 110, W: 110, boxes: wide, height: heightOf(arrange(wide.map(([l, w, h, kg]) => ({ l, w, h, kg, x: 0, y: 0, z: 0, r: 0 })), 110, 110)) });
writeFileSync(new URL("./heights.json", import.meta.url), "[\n" + out.map((o) => JSON.stringify(o)).join(",\n") + "\n]\n");
console.log(out.map((o) => [o.boxes.length, o.height, o.restored]));
