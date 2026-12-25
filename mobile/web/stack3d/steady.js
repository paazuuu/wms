// The steadiest stack: a pallet stacked in several ways, each shaken like in a
// lorry (shake.js), and the one kept of which the fewest cartons move.
//
// One way of placing does not do for all: what holds one load better holds
// another worse. How a load does is known only once it is shaken.

import { arrange, heightOf } from "./stack.js";
import { trial } from "./shake.js";

/** Ways to place (see `arrange`): the usual one first. */
export const TASTES = [
  {},
  { slim: 20, alone: 15 },
  { single: 8, slim: 20, alone: 60 },
  { single: 8 },
  { single: 4, alone: 60 },
  { alone: 15 },
  { single: 4, slim: 20 },
  { single: 2, alone: 15 },
];

/** How hard it is pulled, and what one moved by it counts: one that a light
 * pull moves is worse than one that only a hard pull does. */
const PULLS = [[0.2, 3], [0.3, 2], [0.4, 1]];

/** Shaken: `risk`, and how many `moved` when pulled as a lorry brakes. Given
 * up (risk Infinity) once it is no better than [than]. */
async function shaken(RAPIER, boxes, pallet, than, rest) {
  let risk = 0, moved = 0;
  for (const [pull, counts] of PULLS) {
    const it = trial(RAPIER, boxes, { ...pallet, pull });
    while (it.step());
    const n = it.fell().moved.length;
    it.free();
    await rest();
    risk += n * counts;
    if (pull === 0.3) moved = n;
    if (risk > than) return { risk: Infinity, moved };
  }
  return { risk, moved };
}

/** The steadiest stack found of [boxes] on a pallet { L, W, deck }, as copies
 * (`of`: whose), with `moved`. What passes [maxH] only if nothing else is
 * found; as they stand now, if that is the best. [rest]: awaited now and then,
 * for the page to be drawn; it says false when it is to stop (then null). */
export async function steadiest(RAPIER, boxes, pallet, { maxH = Infinity, rest = async () => true } = {}) {
  let best = null, go = true;
  const pause = async () => (go = (await rest()) !== false);
  const seen = new Set();
  const look = async (put) => {
    const key = put.map((b) => [b.x, b.y, b.z].map(Math.round) + "," + b.r).join(" ");
    if (seen.has(key)) return;
    seen.add(key);
    const height = heightOf(put), over = height + pallet.deck > maxH;
    if (best && over && !best.over) return;
    const { risk, moved } = await shaken(RAPIER, put, pallet, best && over === best.over ? best.risk : Infinity, pause);
    if (!best || over < best.over || risk < best.risk || (risk === best.risk && height < best.height)) best = { put, risk, moved, height, over };
  };
  const copy = () => boxes.map((b) => ({ ...b, of: b }));
  for (const taste of TASTES) {
    await look(arrange(copy(), pallet.L, pallet.W, { taste }));
    if (!go) return null;
    if (best.risk === 0 && !best.over) break;
  }
  await look(copy());
  return go ? best : null;
}
