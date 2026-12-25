// The cartons of a shipment on their pallets, in 3D: moved by hand, stacked
// anew, tried whether they stand, and put back into the shipment.
//
// The shipment's screen opens this in a tab of its own and hands the cartons
// over by postMessage: nothing is read from or sent to a server, and all the
// reckoning is done here in the browser. Kept only by 「予定を保存」 there.

import * as T from "./three.js";
import { arrange, check, heightOf, keepOn, lenOf, loadingOrder, placeOne, restore, restZ, settle, snap, support, widOf } from "./stack.js";
import { trial } from "./shake.js";
import { texts } from "./texts.js";

const $ = (id) => document.getElementById(id);
const CM = 0.01;
const GAP = 70; // between pallets, cm

let lang = (navigator.language || "ja").slice(0, 2);
const t = (key, n, m) => ((texts[lang] ?? texts.ja)[key]).replace("{n}", n).replace("{m}", m);
const el = (tag, props = {}, ...kids) => {
  const e = Object.assign(document.createElement(tag), props);
  e.append(...kids);
  return e;
};
const kgText = (v) => (Math.round(v * 10) / 10).toString();
/** Their numbers written short: 1-3, 7. */
function names(bs) {
  const nos = bs.map((b) => b.no).filter((n) => n != null).sort((a, b) => a - b);
  const out = [];
  for (let i = 0, j; i < nos.length; i = j + 1) {
    for (j = i; nos[j + 1] === nos[j] + 1; j++);
    out.push(i === j ? `${nos[i]}` : `${nos[i]}-${nos[j]}`);
  }
  if (nos.length < bs.length) out.push("?");
  return out.join(", ");
}

/** What is shown: the plan as handed over, the cartons (their pallet and
 * place change), the pallet looked at (0: all), and what is being done. */
let plan = null;
let boxes = [];
let now = 0;
let picked = null;
let mode = ""; // "", "order", "test"
let shown = 0; // in "order": how many cartons
let pull = 0.3;
let run = null; // in "test": the trial
let result = null;
let dirty = false;
const past = [];

const on = (no) => boxes.filter((b) => b.pallet === no);
const palletOf = (no) => plan.pallets.find((p) => p.no === no);
const limits = () => ({ deck: plan.deck, maxH: plan.maxH, maxKg: plan.maxKg });

// ── The picture ──────────────────────────────────────────────────────────

let renderer, scene, camera, controls, wanted = false;
const meshes = new Map(); // carton id → mesh
const bases = new Map(); // pallet no → its group
const unit = new T.BoxGeometry(1, 1, 1);
const unitEdges = new T.EdgesGeometry(unit);
const faces = new Map(); // drawn sides of cartons, used again
const css = (name) => getComputedStyle(document.documentElement).getPropertyValue(name).trim();
const line = (color, opacity = 1) => new T.LineBasicMaterial({ color, transparent: opacity < 1, opacity });
const tint = (color, opacity) => new T.MeshLambertMaterial({ color, transparent: true, opacity, depthWrite: false });
const edge = line("#4a3520", 0.8);
let marks, pick;

function start3d() {
  renderer = new T.WebGLRenderer({ antialias: true });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  $("view").append(renderer.domElement);
  scene = new T.Scene();
  scene.background = new T.Color(css("--bg"));
  camera = new T.PerspectiveCamera(40, 1, 0.05, 100);
  camera.position.set(3, 3, 4);
  scene.add(new T.AmbientLight("#ffffff", 1.7));
  const sun = new T.DirectionalLight("#ffffff", 2);
  sun.position.set(3, 6, 4);
  scene.add(sun);
  const floor = new T.GridHelper(40, 80, css("--line"), css("--line"));
  scene.add(floor);
  listen(renderer.domElement);
  controls = new T.OrbitControls(camera, renderer.domElement);
  controls.maxPolarAngle = Math.PI * 0.48;
  controls.addEventListener("change", draw);
  marks = tint(css("--red"), 0.45);
  pick = tint(css("--blue"), 0.55);
  new ResizeObserver(resize).observe($("view"));
  resize();
}

function resize() {
  const { clientWidth: w, clientHeight: h } = $("view");
  if (!w || !h) return;
  renderer.setSize(w, h);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
  draw();
}

/** Drawn only when something changed: nothing to do for the machine else. */
function draw() {
  if (wanted) return;
  wanted = true;
  requestAnimationFrame(() => {
    wanted = false;
    renderer.render(scene, camera);
  });
}

/** One side of a carton: cardboard, the darker the heavier, its number. */
function face(text, wide, high, shade, guess) {
  const ratio = Math.min(4, Math.max(0.25, Math.round((wide / high) * 4) / 4));
  const key = `${text}|${ratio}|${shade}|${guess}`;
  let m = faces.get(key);
  if (m) return m;
  const c = document.createElement("canvas");
  c.width = ratio >= 1 ? 160 : Math.max(40, Math.round(160 * ratio));
  c.height = ratio >= 1 ? Math.max(40, Math.round(160 / ratio)) : 160;
  const g = c.getContext("2d");
  g.fillStyle = `hsl(31 ${46 + shade * 3}% ${76 - shade * 7}%)`;
  g.fillRect(0, 0, c.width, c.height);
  const size = Math.min(c.height * 0.6, (c.width * 1.35) / Math.max(2, text.length), 64);
  g.font = `700 ${size}px system-ui, sans-serif`;
  g.textAlign = "center";
  g.textBaseline = "middle";
  if (guess) {
    g.setLineDash([8, 6]);
    g.lineWidth = 5;
    g.strokeStyle = "#8a5200";
    g.strokeRect(5, 5, c.width - 10, c.height - 10);
  }
  g.fillStyle = shade > 3 ? "#fff" : "#2a1d0f";
  g.fillText(text, c.width / 2, c.height / 2);
  const map = new T.CanvasTexture(c);
  map.colorSpace = T.SRGBColorSpace;
  m = new T.MeshLambertMaterial({ map });
  faces.set(key, m);
  return m;
}

/** 0–5: how heavy for the biggest in the shipment. */
const shadeOf = (b) => Math.min(5, Math.floor((b.kg / Math.max(0.1, plan.heaviest)) * 5.99));

function dress(b) {
  const m = meshes.get(b.id);
  const [l, w, s] = [lenOf(b), widOf(b), shadeOf(b)];
  const text = b.no == null ? "?" : String(b.no);
  const side = face(text, w, b.h, s, b.guess), front = face(text, l, b.h, s, b.guess), top = face(text, l, w, s, b.guess);
  m.material = [side, side, top, top, front, front];
  m.scale.set(l * CM, b.h * CM, w * CM);
}

function put(b) {
  const m = meshes.get(b.id), g = bases.get(b.pallet);
  if (m.parent !== g) g.add(m);
  m.quaternion.set(0, 0, 0, 1);
  m.position.set((b.x + lenOf(b) / 2) * CM, (plan.deck + b.z + b.h / 2) * CM, (b.y + widOf(b) / 2) * CM);
}

function cover(m, material) {
  const c = new T.Mesh(unit, material);
  c.scale.setScalar(1.012);
  c.raycast = () => {};
  c.userData.cover = true;
  m.add(c);
}

/** The pallets in rows, and every carton where it stands. */
function build() {
  for (const g of bases.values()) scene.remove(g);
  bases.clear();
  const cols = Math.ceil(Math.sqrt(plan.pallets.length * 1.6));
  const L = Math.max(...plan.pallets.map((p) => p.l)) + GAP, W = Math.max(...plan.pallets.map((p) => p.w)) + GAP;
  plan.pallets.forEach((p, i) => {
    const g = new T.Group();
    [p.ox, p.oy] = [(i % cols) * L, Math.floor(i / cols) * W];
    g.position.set(p.ox * CM, 0, p.oy * CM);
    const deck = new T.Mesh(unit, new T.MeshLambertMaterial({ color: "#8d98a5" }));
    deck.scale.set(p.l * CM, plan.deck * CM, p.w * CM);
    deck.position.set((p.l / 2) * CM, (plan.deck / 2) * CM, (p.w / 2) * CM);
    g.add(deck);
    p.frame = new T.LineSegments(unitEdges, line(css("--soft"), 0.45));
    p.frame.scale.set(p.l * CM, (plan.maxH - plan.deck) * CM, p.w * CM);
    p.frame.position.set((p.l / 2) * CM, ((plan.maxH + plan.deck) / 2) * CM, (p.w / 2) * CM);
    p.frame.raycast = () => {};
    g.add(p.frame);
    const c = document.createElement("canvas");
    [c.width, c.height] = [256, 96];
    const x = c.getContext("2d");
    x.font = "700 80px system-ui, sans-serif";
    x.fillStyle = css("--ink");
    x.textBaseline = "middle";
    x.fillText(`P${p.no}`, 6, 50);
    const map = new T.CanvasTexture(c);
    map.colorSpace = T.SRGBColorSpace;
    const name = new T.Mesh(new T.PlaneGeometry(0.72, 0.27), new T.MeshLambertMaterial({ map, transparent: true }));
    name.rotation.x = -Math.PI / 2;
    name.position.set(0.38, 0.004, p.w * CM + 0.18);
    name.raycast = () => {};
    g.add(name);
    scene.add(g);
    bases.set(p.no, g);
  });
  for (const b of boxes) {
    if (!meshes.has(b.id)) {
      const m = new T.Mesh(unit, []);
      m.userData.box = b;
      const e = new T.LineSegments(unitEdges, edge);
      e.raycast = () => {};
      m.add(e);
      meshes.set(b.id, m);
    }
    dress(b);
    put(b);
  }
}

/** The camera on the pallet looked at, or on all of them. */
function look() {
  const ps = now ? [palletOf(now)] : plan.pallets;
  const x0 = Math.min(...ps.map((p) => p.ox)), x1 = Math.max(...ps.map((p) => p.ox + p.l));
  const y0 = Math.min(...ps.map((p) => p.oy)), y1 = Math.max(...ps.map((p) => p.oy + p.w));
  // The corners of what is to be seen; the pallets' names in front of them.
  const top = Math.max(plan.maxH, ...ps.map((p) => plan.deck + heightOf(on(p.no))));
  const corners = [x0, x1].flatMap((x) => [0, top].flatMap((z) => [y0, y1 + 30].map((y) => new T.Vector3(x * CM, z * CM, y * CM))));
  const target = new T.Vector3(((x0 + x1) / 2) * CM, top * 0.45 * CM, ((y0 + y1) / 2) * CM);
  const from = new T.Vector3(0.4, 0.6, 0.85).normalize();
  let near = 0.5, far = 60;
  for (let i = 0; i < 24; i++) {
    const d = (near + far) / 2;
    camera.position.copy(target).addScaledVector(from, d);
    camera.lookAt(target);
    camera.updateMatrixWorld();
    const fits = corners.every((c) => {
      const v = c.clone().project(camera);
      return Math.abs(v.x) < 0.9 && Math.abs(v.y) < 0.88 && v.z < 1;
    });
    fits ? (far = d) : (near = d);
  }
  camera.position.copy(target).addScaledVector(from, far);
  controls.target.copy(target);
  controls.update();
  draw();
}

// ── What is changed ──────────────────────────────────────────────────────

const places = () => boxes.map((b) => [b, b.pallet, b.x, b.y, b.z, b.r]);
function back(kept) {
  for (const [b, pallet, x, y, z, r] of kept) Object.assign(b, { pallet, x, y, z, r });
}
function remember(kept = places()) {
  past.push(kept);
  if (past.length > 60) past.shift();
}

function undo() {
  const kept = past.pop();
  if (!kept) return;
  back(kept);
  changed();
}

function changed() {
  dirty = true;
  if (mode) leave();
  for (const b of boxes) {
    dress(b);
    put(b);
  }
  show();
}

/** Its likes that are not numbered go with it: which of them is which is not
 * known, so they stand on one pallet. */
function bringGroup(b) {
  if (!b.group) return;
  const p = palletOf(b.pallet);
  for (const o of boxes) {
    if (o === b || o.group !== b.group || o.pallet === b.pallet) continue;
    const from = o.pallet;
    placeOne(o, on(b.pallet), p.l, p.w);
    o.pallet = b.pallet;
    settle(on(from));
  }
}

function moveTo(b, no) {
  remember();
  if (no === 0) no = addPallet();
  const from = b.pallet, p = palletOf(no);
  placeOne(b, on(no), p.l, p.w);
  b.pallet = no;
  settle(on(from));
  bringGroup(b);
  if (now) now = no;
  changed();
  if (now) look();
}

function addPallet() {
  const no = Math.max(...plan.pallets.map((p) => p.no)) + 1;
  plan.pallets.push({ no, l: plan.usual.l, w: plan.usual.w, added: true });
  build();
  return no;
}

function turn(b) {
  remember();
  const p = palletOf(b.pallet);
  const [cx, cy] = [b.x + lenOf(b) / 2, b.y + widOf(b) / 2];
  b.r = b.r ? 0 : 1;
  [b.x, b.y] = [cx - lenOf(b) / 2, cy - widOf(b) / 2];
  drop(b, p);
  changed();
}

/** Let down where it is held: onto what is there, the others first. */
function drop(b, p) {
  const others = on(p.no).filter((o) => o !== b);
  settle(others);
  snap(b, others, p.l, p.w);
  b.z = restZ(b, others);
}

function restack() {
  remember();
  for (const p of plan.pallets) {
    if (now && p.no !== now) continue;
    arrange(on(p.no), p.l, p.w, now ? { ms: 1500, tries: 5000 } : {});
  }
  changed();
}

// ── By hand ──────────────────────────────────────────────────────────────

const ray = new T.Raycaster();
function hitAt(e) {
  const r = renderer.domElement.getBoundingClientRect();
  ray.setFromCamera(new T.Vector2(((e.clientX - r.left) / r.width) * 2 - 1, 1 - ((e.clientY - r.top) / r.height) * 2), camera);
  return ray.intersectObjects([...meshes.values()].filter((m) => m.visible && m.parent.visible), false)[0];
}

let hold = null;
function listen(canvas) {
  canvas.addEventListener("pointerdown", (e) => {
    if (hold || e.button !== 0 || !e.isPrimary) return;
    $("view").focus({ preventScroll: true });
    const hit = hitAt(e);
    const b = hit?.object.userData.box;
    hold = { id: e.pointerId, b, sx: e.clientX, sy: e.clientY, moving: false, point: hit?.point };
    // By finger a carton is moved once it is chosen: the view must turn too.
    hold.grab = !!b && !mode && (e.pointerType === "mouse" || b === picked);
    if (hold.grab) {
      controls.enabled = false;
      canvas.setPointerCapture(e.pointerId);
    }
  }, { capture: true });
  canvas.addEventListener("pointermove", (e) => {
    if (!hold || e.pointerId !== hold.id) return;
    if (!hold.moving && Math.hypot(e.clientX - hold.sx, e.clientY - hold.sy) < 5) return;
    if (!hold.moving) {
      hold.moving = true;
      if (hold.grab) lift();
    }
    if (hold.grab) carry(e);
  });
  const end = (e) => {
    if (!hold || e.pointerId !== hold.id) return;
    const h = hold;
    hold = null;
    controls.enabled = true;
    if (!h.moving) {
      if (mode !== "test") choose(h.b ?? null);
      return;
    }
    if (!h.grab) return;
    if (h.out || e.type === "pointercancel") {
      back(h.kept);
      for (const b of boxes) put(b);
      if (h.out) toast(t("outside"));
      show();
      return;
    }
    remember(h.kept);
    bringGroup(h.b);
    changed();
  };
  canvas.addEventListener("pointerup", end);
  canvas.addEventListener("pointercancel", end);
}

function lift() {
  const b = hold.b, p = palletOf(b.pallet);
  hold.kept = places();
  hold.plane = new T.Plane(new T.Vector3(0, 1, 0), -hold.point.y);
  hold.dx = hold.point.x / CM - p.ox - b.x;
  hold.dy = hold.point.z / CM - p.oy - b.y;
  // What stood on it comes down.
  settle(on(b.pallet).filter((o) => o !== b));
  for (const o of on(b.pallet)) put(o);
  choose(b);
}

function carry(e) {
  const r = renderer.domElement.getBoundingClientRect();
  ray.setFromCamera(new T.Vector2(((e.clientX - r.left) / r.width) * 2 - 1, 1 - ((e.clientY - r.top) / r.height) * 2), camera);
  const at = ray.ray.intersectPlane(hold.plane, new T.Vector3());
  if (!at) return;
  const b = hold.b;
  const gx = at.x / CM - hold.dx, gy = at.z / CM - hold.dy;
  const [cx, cy] = [gx + lenOf(b) / 2, gy + widOf(b) / 2];
  const edgeOf = 15; // a little past the edge still counts as on it
  const p = plan.pallets.find((p) => (!now || p.no === now) && cx > p.ox - edgeOf && cx < p.ox + p.l + edgeOf && cy > p.oy - edgeOf && cy < p.oy + p.w + edgeOf);
  hold.out = !p;
  if (p) {
    b.pallet = p.no;
    [b.x, b.y] = [gx - p.ox, gy - p.oy];
    drop(b, p);
    for (const o of on(p.no)) put(o);
  } else {
    const q = palletOf(b.pallet);
    [b.x, b.y] = [gx - q.ox, gy - q.oy];
    put(b);
    meshes.get(b.id).position.y = Math.max(hold.point.y, (b.h / 2) * CM);
  }
  paint();
  bar();
  notes();
  draw();
}

function choose(b) {
  picked = b;
  if (mode === "order" && b) mode = "";
  show();
}

function keys(e) {
  if (e.target instanceof HTMLInputElement || e.target instanceof HTMLSelectElement) return;
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "z") {
    e.preventDefault();
    if (!hold) undo();
    return;
  }
  if (e.key === "Escape") return mode ? (leave(), show()) : choose(null);
  if (!picked || mode || hold || e.ctrlKey || e.metaKey || e.altKey) return;
  if (e.key.toLowerCase() === "r") return turn(picked);
  const way = { ArrowRight: [1, 0], ArrowLeft: [-1, 0], ArrowDown: [0, 1], ArrowUp: [0, -1] }[e.key];
  if (!way) return;
  e.preventDefault();
  remember();
  // As seen from where one looks.
  const q = Math.round(controls.getAzimuthalAngle() / (Math.PI / 2));
  let [x, y] = way;
  for (let i = 0; i < ((q % 4) + 4) % 4; i++) [x, y] = [y, -x];
  const p = palletOf(picked.pallet);
  picked.x += x;
  picked.y += y;
  keepOn(picked, p.l, p.w);
  const others = on(p.no).filter((o) => o !== picked);
  settle(others);
  picked.z = restZ(picked, others);
  changed();
}

// ── The order they are put on; the trial ─────────────────────────────────

/** The pallet to try or to go through: the one looked at, or the only one. */
function one() {
  if (now && on(now).length) return now;
  const full = plan.pallets.filter((p) => on(p.no).length);
  return now === 0 && full.length === 1 ? full[0].no : 0;
}

function leave() {
  run?.free();
  run = null;
  result = null;
  mode = "";
  for (const b of boxes) {
    meshes.get(b.id).visible = true;
    put(b);
  }
}

function order() {
  if (mode === "order") return leave(), show();
  const no = one();
  if (!no) return toast(t("pickOne"));
  leave();
  goTo(no);
  mode = "order";
  picked = null;
  shown = 1;
  show();
}

let RAPIER = null;
async function test() {
  if (mode === "test") return leave(), show();
  const no = one();
  if (!no) return toast(t("testOne"));
  leave();
  goTo(no);
  mode = "test";
  picked = null;
  show();
  if (!RAPIER) {
    const m = await import("./rapier.js");
    await m.default.init();
    RAPIER = m.default;
  }
  if (mode === "test") shake();
}

function shake() {
  run?.free();
  result = null;
  const bs = on(now), p = palletOf(now);
  for (const b of bs) put(b);
  const it = (run = trial(RAPIER, bs, { L: p.l, W: p.w, deck: plan.deck, pull }));
  show();
  const place = () => {
    bs.forEach((b, i) => {
      const { p, q } = it.at(i), m = meshes.get(b.id);
      m.position.set(p.x, p.y + plan.deck * CM, p.z);
      m.quaternion.set(q.x, q.y, q.z, q.w);
    });
    draw();
  };
  const over = () => {
    const f = it.fell();
    result = { moved: f.moved.map((i) => bs[i]), alone: f.alone.map((i) => bs[i]) };
    place();
    show();
  };
  if (matchMedia("(prefers-reduced-motion: reduce)").matches) {
    while (it.step());
    return over();
  }
  let last = performance.now(), owed = 0;
  const frame = (at) => {
    if (run !== it) return;
    owed = Math.min(owed + (at - last) / 1000, 0.1);
    last = at;
    let more = true;
    for (; more && owed >= 1 / 60; owed -= 1 / 60) more = it.step();
    if (!more) return over();
    place();
    requestAnimationFrame(frame);
  };
  requestAnimationFrame(frame);
}

function goTo(no) {
  if (now === no) return;
  now = no;
  look();
}

// ── The words round it ───────────────────────────────────────────────────

function show() {
  bar();
  paint();
  notes();
  panel();
  draw();
}

/** What is chosen, next to be put on, over nothing, or fallen. */
function paint() {
  const seq = mode === "order" ? loadingOrder(on(now)) : [];
  const red = new Set(mode === "test" ? (result?.moved ?? []) : mode ? [] : plan.pallets.flatMap((p) => check(on(p.no), limits()).loose));
  const blue = mode === "order" ? seq[shown - 1] : picked;
  for (const b of boxes) {
    const m = meshes.get(b.id);
    for (const c of m.children.filter((c) => c.userData.cover)) m.remove(c);
    if (red.has(b)) cover(m, marks);
    if (b === blue) cover(m, pick);
  }
  if (mode === "order") seq.forEach((b, i) => (meshes.get(b.id).visible = i < shown));
  for (const p of plan.pallets) {
    const high = check(on(p.no), limits()).high;
    p.frame.material.color.set(css(high ? "--red" : "--soft"));
    p.frame.material.opacity = high ? 1 : 0.45;
  }
}

function bar() {
  $("name").textContent = plan.name;
  // One pallet looked at: only that one, so that none stands before it.
  for (const [no, g] of bases) g.visible = !now || no === now;
  const tabs = plan.pallets.map((p) => {
    const c = check(on(p.no), limits());
    const small = c.height ? `${t("boxes", on(p.no).length)}・${kgText(c.kg)}kg・${Math.round(c.height)}cm` : t("empty");
    const b = el("button", { className: c.high || c.heavy ? "bad" : "" }, el("span", { textContent: t("pallet", p.no) }), el("small", { textContent: small }));
    b.setAttribute("aria-pressed", String(now === p.no));
    b.dataset.pallet = p.no;
    return [b, p.no];
  });
  const all = el("button", {}, el("span", { textContent: t("all") }), el("small", { textContent: t("boxes", boxes.length) }));
  all.setAttribute("aria-pressed", String(now === 0));
  const had = document.activeElement?.dataset?.pallet;
  $("pallets").replaceChildren(...[[all, 0], ...tabs].map(([b, no]) => {
    b.onclick = () => {
      if (mode) leave();
      picked = null;
      now = no;
      look();
      show();
    };
    return b;
  }));
  if (had) $("pallets").querySelector(`[data-pallet="${had}"]`)?.focus();
  for (const [id, key] of [["undo", "undo"], ["restack", "restack"], ["order", "order"], ["send", "send"]]) $(id).textContent = t(key);
  $("test").textContent = t(mode === "test" ? "stop" : "test");
  $("order").setAttribute("aria-pressed", String(mode === "order"));
  $("undo").disabled = !past.length || !!mode;
  $("restack").disabled = !!mode;
  $("send").hidden = !plan.edit;
  $("send").disabled = !dirty || !!mode;
}

function notes() {
  const out = [];
  if (!plan.edit) out.push(["", t("readOnly")]);
  if (mode === "test") {
    if (result) {
      const { moved, alone } = result;
      if (alone.length) out.push(["bad", t("fellAlone", 0, names(alone))]);
      if (moved.length) out.push(["bad", t("fell", moved.length, names(moved))]);
      else out.push(["ok", t("stood")]);
    } else out.push(["", t(run ? "testing" : "preparing")]);
  } else {
    for (const p of plan.pallets) {
      if (now && p.no !== now) continue;
      const c = check(on(p.no), limits());
      const who = now ? "" : `${t("pallet", p.no)}: `;
      if (c.high) out.push(["bad", who + t("high", plan.maxH)]);
      if (c.heavy) out.push(["bad", who + t("heavy", plan.maxKg)]);
      if (c.codes.length > 1) out.push(["bad", who + t("mixed", c.codes.map((x) => x || "—").join(", "))]);
      if (c.loose.length) out.push(["bad", who + t("loose", names(c.loose))]);
    }
  }
  $("notes").replaceChildren(...out.map(([className, textContent]) => el("div", { className, textContent })));
}

function about(b) {
  const size = [b.l, b.w, b.h].map((v) => Math.round(v * 10) / 10).join("×");
  return [
    el("h2", { textContent: b.no == null ? t("noNo") : t("box", b.no) }),
    el("p", { textContent: `${size} cm・${kgText(b.kg)} kg${b.cls ? `・${b.cls}` : ""}` }),
    ...(b.guess ? [el("p", { className: "guess", textContent: t("guessed"), title: t("sizeFrom") })] : []),
    el("ul", {}, ...b.items.map((i) => el("li", {}, el("span", { textContent: i.name }), el("span", { textContent: t("pcs", i.qty) })))),
  ];
}

function panel() {
  const box = $("panel");
  box.hidden = !mode && !picked;
  if (box.hidden) return box.replaceChildren();
  if (mode === "order") {
    const seq = loadingOrder(on(now));
    const range = el("input", { type: "range", min: 1, max: seq.length, value: shown });
    range.setAttribute("aria-label", t("order"));
    const words = el("div");
    const fill = () => words.replaceChildren(el("p", { textContent: t("stepOf", shown, seq.length) }), ...about(seq[shown - 1]));
    const to = (n) => {
      shown = Math.min(seq.length, Math.max(1, n));
      range.value = shown;
      fill();
      paint();
      draw();
    };
    range.oninput = () => to(Number(range.value));
    const step = (by, label, name) => {
      const b = el("button", { textContent: label, onclick: () => to(shown + by) });
      b.setAttribute("aria-label", name);
      return b;
    };
    fill();
    return box.replaceChildren(words, el("div", { className: "row" }, step(-1, "◀", "-1"), range, step(1, "▶", "+1")));
  }
  if (mode === "test") {
    const s = el("select", { id: "pull" }, ...[[0.15, "soft"], [0.3, "middle"], [0.5, "hard"]].map(([v, k]) => el("option", { value: v, textContent: t(k), selected: v === pull })));
    s.onchange = () => {
      pull = Number(s.value);
      if (RAPIER) shake();
    };
    return box.replaceChildren(
      el("div", { className: "row" }, el("label", { htmlFor: "pull", textContent: t("pull") }), s),
      el("p", { textContent: t("guide"), style: "margin:8px 0 0" }),
    );
  }
  const b = picked;
  const s = el("select", { id: "to" }, el("option", { value: "", textContent: `${t("moveTo")}…` }),
    ...plan.pallets.filter((p) => p.no !== b.pallet).map((p) => el("option", { value: p.no, textContent: t("pallet", p.no) })),
    el("option", { value: 0, textContent: t("newPallet") }));
  s.setAttribute("aria-label", t("moveTo"));
  s.onchange = () => s.value !== "" && moveTo(b, Number(s.value));
  box.replaceChildren(...about(b), el("div", { className: "row" }, el("button", { textContent: t("turn"), onclick: () => turn(b) }), s));
}

let toastOff = 0;
function toast(text) {
  $("toast").textContent = text;
  $("toast").hidden = false;
  clearTimeout(toastOff);
  toastOff = setTimeout(() => ($("toast").hidden = true), 5000);
}

// ── With the shipment's screen ───────────────────────────────────────────

let waiting = 0;
function send() {
  if (!window.opener || window.opener.closed) return toast(t("noAnswer"));
  window.opener.postMessage({
    type: "stack3d-put",
    id: plan.id,
    added: plan.pallets.filter((p) => p.added && on(p.no).length).map((p) => p.no),
    at: Object.fromEntries(boxes.map((b) => [b.id, [b.pallet, ...[b.x, b.y, b.z].map((v) => Math.round(v * 10) / 10), b.r]])),
  }, location.origin);
  clearTimeout(waiting);
  waiting = setTimeout(() => toast(t("noAnswer")), 3000);
}

function open(d) {
  plan = d;
  lang = texts[d.lang] ? d.lang : "ja";
  document.documentElement.lang = lang;
  document.documentElement.classList.toggle("dark", !!d.dark);
  document.title = `${d.name} · 3D`;
  boxes = d.cartons.map((c) => ({ x: 0, y: 0, z: 0, r: 0, ...c }));
  plan.heaviest = Math.max(0, ...boxes.map((b) => b.kg));
  try {
    start3d();
  } catch {
    return void ($("msg").textContent = t("noGl"));
  }
  for (const p of plan.pallets) restore(on(p.no), p.l, p.w);
  now = d.pallet && palletOf(d.pallet) ? d.pallet : 0;
  $("msg").textContent = "";
  $("bar").hidden = $("help").hidden = false;
  $("help").textContent = t("help");
  build();
  show();
  look();
}

addEventListener("message", (e) => {
  if (e.origin !== location.origin || e.source !== window.opener) return;
  if (e.data?.type === "stack3d-plan" && !plan) open(e.data);
  if (e.data?.type === "stack3d-taken" && waiting) {
    clearTimeout(waiting);
    waiting = 0;
    if (e.data.ok) {
      dirty = false;
      for (const p of plan.pallets) p.added = false;
      bar();
    }
    toast(t(e.data.ok ? "sent" : "changed"));
  }
});
addEventListener("beforeunload", (e) => {
  if (dirty && plan?.edit) e.preventDefault();
});
addEventListener("keydown", keys);
$("undo").onclick = undo;
$("restack").onclick = restack;
$("order").onclick = order;
$("test").onclick = test;
$("send").onclick = send;

$("msg").textContent = t("loading");
if (window.opener) {
  window.opener.postMessage({ type: "stack3d-ready" }, location.origin);
  setTimeout(() => plan || ($("msg").textContent = t("alone")), 8000);
} else $("msg").textContent = t("alone");

/** For its tests: where a carton is on the screen. */
window.stack3d = {
  boxes: () => boxes,
  pallets: () => plan.pallets,
  screenOf(id, dx = 0, dy = 0) {
    const b = boxes.find((b) => b.id === id), p = palletOf(b.pallet);
    return this.screenAt(p.ox + b.x + lenOf(b) / 2 + dx, plan.deck + b.z + b.h, p.oy + b.y + widOf(b) / 2 + dy);
  },
  screenAt(x, up, y) {
    const v = new T.Vector3(x * CM, up * CM, y * CM).project(camera), r = renderer.domElement.getBoundingClientRect();
    return [r.left + ((v.x + 1) / 2) * r.width, r.top + ((1 - v.y) / 2) * r.height];
  },
  heightOf: (no) => plan.deck + heightOf(on(no)),
  support: (id) => { const b = boxes.find((b) => b.id === id); return support(b, on(b.pallet)); },
};
