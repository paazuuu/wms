// Does the stack stand? The cartons as solid boxes on a pallet that does not
// move, and what a lorry does to them (braking, turning) as a pull sideways:
// the same to them as the pallet being driven off under them.
//
// Not known, so not in it: the wrap, how a carton gives under a load, tape
// that slips. It is a guide.

import { lenOf, widOf } from "./stack.js";

const CM = 0.01;
const FRICTION = 0.45; // cardboard on cardboard
const STEP = 1 / 60;
const REST = 1; // seconds left alone at first
const PULL = 1; // seconds pulled each way
const CALM = 0.3; // and let be between
const WAYS = [[1, 0], [-1, 0], [0, 1], [0, -1]];

export const SECONDS = REST + WAYS.length * (PULL + CALM);

/** A trial of [boxes] on a pallet L × W (cm), [deck] high; [pull]: how hard,
 * as a part of gravity (0.3: a lorry braking). `step()` once per 1/60 s, till
 * it says it is over; `at(i)`: where carton i is; `fell()`: which moved. */
export function trial(RAPIER, boxes, { L, W, deck, pull }) {
  const world = new RAPIER.World({ x: 0, y: -9.81, z: 0 });
  world.timestep = STEP;
  const fixed = (x, y, z, hx, hy, hz) =>
    world.createCollider(RAPIER.ColliderDesc.cuboid(hx, hy, hz).setTranslation(x, y, z).setFriction(FRICTION));
  fixed((L / 2) * CM, (-deck / 2) * CM, (W / 2) * CM, (L / 2) * CM, (deck / 2) * CM, (W / 2) * CM);
  fixed(0, -deck * CM - 0.5, 0, 20, 0.5, 20);
  const bodies = boxes.map((b) => {
    const body = world.createRigidBody(
      RAPIER.RigidBodyDesc.dynamic().setTranslation((b.x + lenOf(b) / 2) * CM, (b.z + b.h / 2) * CM, (b.y + widOf(b) / 2) * CM).setCanSleep(false),
    );
    // Half a millimetre of air at the sides, or tight ones push one another away.
    const half = (v, air) => Math.max(0.005, (v / 2) * CM - air);
    world.createCollider(
      RAPIER.ColliderDesc.cuboid(half(lenOf(b), 0.0005), half(b.h, 0), half(widOf(b), 0.0005)).setFriction(FRICTION).setRestitution(0).setMass(Math.max(0.2, b.kg)),
      body,
    );
    return body;
  });
  const from = bodies.map((b) => ({ ...b.translation() }));
  const moved = () => bodies.flatMap((b, i) => {
    const p = b.translation(), q = b.rotation(), a = from[i];
    const upright = 1 - 2 * (q.x * q.x + q.z * q.z); // cosine of how far it leans
    const off = Math.hypot(p.x - a.x, p.z - a.z) > 0.05 || a.y - p.y > 0.03 || upright < 0.985;
    return off ? [i] : [];
  });
  let n = 0;
  const alone = new Set();
  return {
    step() {
      const t = n * STEP;
      if (t >= SECONDS) return false;
      const k = Math.floor((t - REST) / (PULL + CALM));
      const on = t >= REST && (t - REST) % (PULL + CALM) < PULL;
      const [x, z] = on ? WAYS[Math.min(k, WAYS.length - 1)] : [0, 0];
      world.gravity = { x: x * pull * 9.81, y: -9.81, z: z * pull * 9.81 };
      world.step();
      n++;
      if (n === Math.round(REST / STEP)) for (const i of moved()) alone.add(i);
      return true;
    },
    get done() { return Math.min(1, (n * STEP) / SECONDS); },
    at: (i) => ({ p: bodies[i].translation(), q: bodies[i].rotation() }),
    /** alone: moved before anything pulled at them. */
    fell: () => ({ moved: moved(), alone: [...alone] }),
    free: () => world.free(),
  };
}
