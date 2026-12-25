import { assert, assertEquals, assertRejects } from "jsr:@std/assert";
import {
  type AgentPallet, applyActions, askAgentPrompt, draftAgentPrompt, learnPrompt, type Looked, mayMix, netMoves, runAgent, tidyLessons,
} from "./packing_agent.ts";
import { palletSpec, planPallets } from "./pallet_plan.ts";

const start: AgentPallet[] = [
  { no: 1, class_code: "BL", lines: [{ line_no: 1, qty: 100 }, { line_no: 2, qty: 40 }] },
  { no: 2, class_code: "BL", lines: [{ line_no: 3, qty: 60 }] },
  { no: 3, class_code: "HL", lines: [{ line_no: 4, qty: 10 }] },
];
const total = (ps: AgentPallet[]) => ps.flatMap((p) => p.lines).reduce((a, l) => a + l.qty, 0);
const act = (x: Record<string, unknown>) => ({ do: "move", line_no: 0, from: 0, to: 0, qty: 0, reason: "", ...x });

Deno.test("the agent's actions: good ones done, wrong ones left with a reason, no piece lost, the numbers kept", () => {
  const r = applyActions(start, [
    act({ line_no: 2, from: 1, to: 2, reason: "同じメーカーをまとめる" }), // 0: all of it
    act({ line_no: 1, from: 1, to: 2, qty: 500 }), // more than there
    act({ line_no: 3, from: 2, to: 3, qty: 10 }), // into another 識別コード
    act({ line_no: 4, from: 3, to: 99, qty: 1 }), // nowhere
    { line_no: "x", from: 1, to: 2, qty: 1 },
    act({ line_no: 3, from: 2, to: 1, qty: -5 }),
    act({ line_no: 1, from: 1, to: 5, qty: 50 }), // a new pallet
    act({ do: "merge", from: 2, to: 1 }),
  ]);
  assertEquals([r.done.length, r.skipped.length], [4, 5]);
  assertEquals(r.pallets, [
    { no: 1, class_code: "BL", lines: [{ line_no: 1, qty: 50 }, { line_no: 3, qty: 60 }, { line_no: 2, qty: 40 }] },
    { no: 3, class_code: "HL", lines: [{ line_no: 4, qty: 10 }] },
    { no: 5, class_code: "BL", lines: [{ line_no: 1, qty: 50 }] },
  ]);
  assertEquals([total(r.pallets), total(start), start[0].lines[1].qty], [210, 210, 40]);
  assertEquals(applyActions(start, null).pallets, start);
  // Mixed only when a person said so.
  assertEquals(applyActions(start, [act({ do: "merge", from: 3, to: 2 })], true).pallets.length, 2);
  // The settings let a whole pallet go onto one of another code, not a part.
  const m = applyActions(start, [act({ line_no: 3, from: 2, to: 3, qty: 10 }), act({ do: "merge", from: 3, to: 2 }), act({ line_no: 2, from: 1, to: 2, qty: 5 })], "merge");
  assertEquals([m.skipped.length, m.pallets.map((p) => p.class_code), total(m.pallets)], [1, ["BL", "BL+HL"], 210]);
  assertEquals(["混ぜてもいいのでまとめて", "混載OK", "混ぜないで", "P5とP7をまとめて", "混ぜていい？"].map(mayMix), [true, true, false, false, true]);
});

/** Too much on a pallet: over 150 pieces. */
const look = (ps: AgentPallet[]): Looked => {
  const over = ps.filter((p) => total([p]) > 150);
  return { text: ps.map((p) => `P${p.no}=${total([p])}`).join(" "), score: over.length * 10, problems: over.map((p) => `P${p.no} が重すぎます`) };
};

Deno.test("the agent goes on by what came of its moves: too heavy is put back, then done another way", async () => {
  const told: string[] = [];
  const answers = [
    { actions: [act({ do: "merge", from: 2, to: 1, reason: "減らす" })], done: true, reply: "まとめました", lesson: "" },
    { actions: [act({ do: "merge", from: 2, to: 1 }), act({ line_no: 1, from: 1, to: 6, qty: 50, reason: "重さを分ける" })], done: false, reply: "分けてまとめました", lesson: "" },
    { actions: [], done: true, reply: "重さを分けながらまとめました", lesson: "" },
  ];
  const rounds: string[] = [];
  const r = await runAgent({
    prompt: "頼みごと", start, look,
    ask: (p) => (told.push(p), Promise.resolve(answers[told.length - 1])),
    onRound: (n, note) => (rounds.push(`${n} ${note}`), Promise.resolve()),
  });
  assertEquals(told[0], "頼みごと");
  assert(told[1].includes("P1 が重すぎます") && told[1].includes("元に戻しました") && told[1].includes("P1=140 P2=60 P3=10"), told[1]);
  assert(told[2].includes("### 2回目: 2 件動かしました"), told[2]);
  assertEquals([r.rounds, r.reply, r.skipped, r.unusable], [3, "重さを分けながらまとめました", [], false]);
  assertEquals(r.moves, [
    { line_no: 1, from: 1, to: 6, qty: 50, reason: "重さを分ける" },
    { line_no: 3, from: 2, to: 1, qty: 60, reason: null },
  ]);
  assertEquals([total(r.pallets), rounds.length], [210, 2]);
});

Deno.test("the agent: a question is only answered; a broken answer is an error at first, later what was done stands", async () => {
  const only = await runAgent({ prompt: "", start, look, ask: () => Promise.resolve({ actions: [], done: true, reply: "軽い商品だけだからです", lesson: "null" }) });
  assertEquals([only.moves, only.pallets, only.reply, only.lesson, only.rounds], [[], start, "軽い商品だけだからです", null, 1]);
  await assertRejects(() => runAgent({ prompt: "", start, look, ask: () => Promise.resolve({}) }), Error, "bad answer");
  let n = 0;
  const late = await runAgent({
    prompt: "", start, look,
    ask: () => n++ ? Promise.reject(new Error("timeout")) : Promise.resolve({ actions: [act({ line_no: 2, from: 1, to: 2 })], done: false, reply: "移しました" }),
  });
  assertEquals([late.moves.length, late.reply], [1, "移しました"]);
  // Never usable: said, so that the other AI is tried.
  const bad = await runAgent({ prompt: "", start, look, rounds: 2, ask: () => Promise.resolve({ actions: [act({ line_no: 9, from: 1, to: 2 })], done: true, reply: "x" }) });
  assertEquals([bad.unusable, bad.moves.length, bad.rounds, bad.skipped.length], [true, 0, 2, 1]);
  // Stopped by a person: stopped.
  const stop = Object.assign(new Error("cancelled"), { name: "PackingCancelled" });
  await assertRejects(() => runAgent({
    prompt: "", start, look, onRound: () => Promise.reject(stop),
    ask: () => Promise.resolve({ actions: [act({ line_no: 2, from: 1, to: 2 })], done: false, reply: "a" }),
  }), Error, "cancelled");
});

Deno.test("there and back again is no move", () => {
  assertEquals(netMoves(start, start, [{ line_no: 1, from: 1, to: 2, qty: 5, reason: "a" }, { line_no: 1, from: 2, to: 1, qty: 5, reason: "b" }]), []);
});

Deno.test("what the agent is told: the rules, what it has learnt, the pallets as they are, what was asked", () => {
  const lines = [{ line_no: 1, product_code: "TN-1", jan_code: null, name: "ペン", maker: "テスト玩具", qty: 140, class_code: "BL" }];
  const spec = palletSpec({}, null);
  const base = {
    lines, now: "P1［BL］: #1×140", rulesMd: "# 決まり", examples: [], constraints: "高さ120cmまで", pallet: { spec, plan: planPallets(lines, spec) },
    lessons: [{ id: 3, text: "テスト玩具は1枚にまとめる", seen: 2 }],
  };
  const d = draftAgentPrompt(base);
  for (const x of ["# 決まり", "テスト玩具は1枚にまとめる（2回）", "［BL］#1 / TN-1", "高さ120cmまで", "P1［BL］: #1×140"]) assert(d.includes(x), x);
  assert(d.includes("同じパレットに混ぜない") && !draftAgentPrompt({ ...base, mix: true }).includes("同じパレットに混ぜない"));
  assert(draftAgentPrompt({ ...base, mix: true }).includes("1枚に収まるときだけ merge"));
  const a = askAgentPrompt({ ...base, message: "なぜP1だけ？", talk: [{ role: "person", text: "前の話" }], made: "重い順" });
  for (const x of ["## 担当者から\nなぜP1だけ？", "担当者: 前の話", "重い順"]) assert(a.includes(x), x);
});

Deno.test("what is learnt: at most four, each once; the numbers only of what is known", () => {
  const known = [{ id: 3, text: "テスト玩具は1枚にまとめる" }];
  assertEquals(
    tidyLessons([
      { text: "テスト玩具は分けない", same_as: 3, against: 0 }, { text: "軽い箱は上に置く", same_as: 0, against: 77 },
      { text: "軽い箱は上に置く", same_as: 0, against: 3 }, { text: "", same_as: 3 }, { text: "五つ目は読まない" },
    ], known),
    [{ text: "テスト玩具は分けない", same_as: 3, against: null }, { text: "軽い箱は上に置く", same_as: null, against: null }],
  );
  assertEquals(tidyLessons("x", known), []);
  const p = learnPrompt({ diff: { changes: [], same: 1, pallets_proposed: 2, pallets_final: 1 }, rulesMd: "# 決まり", lessons: known, lines: [], final: [] });
  assert(p.includes("3: テスト玩具は1枚にまとめる") && p.includes("提案 2 → 採用 1"));
});
