// パッキング担当エージェント (0322), the pure parts. Not one answer but a
// worker: it is given the pallets as they stand, moves goods, is told what
// came of it (heights, weights, what could not be done) and goes on until
// it is content — for a proposal from the calculated draft, or for what a
// person asks of it (減らして・まとめて・なぜ?). What it may do is checked
// here, not left to it: no piece is ever lost, and moves that break the
// height or the weight are put back.
//
// It grows by its 覚えたこと (packing_lessons): one sentence each, from what
// a person put right or told it, each counted by how often it was seen.

import { type Diff, diffText, type Example, exampleText, lineText, type PLine, palletText } from "./packing_ai.ts";
import { codesOf, type PalletSpec, type Plan } from "./pallet_plan.ts";

export type AgentLine = PLine & { class_code?: string | null };
export type AgentPallet = { no: number; class_code?: string | null; lines: { line_no: number; qty: number }[] };
export type Lesson = { id: number; text: string; seen?: number };

/** A move made: [qty] of line [line_no] from [from] to [to], and why. */
export type AgentMove = { line_no: number; from: number; to: number; qty: number; reason: string | null };

// Every number is asked for: with nullable fields the model once answered
// {"from":2,"to":1e-322} and nothing else.
const actionProps = {
  do: { type: "string", enum: ["move", "merge"] },
  line_no: { type: "integer" },
  from: { type: "integer" },
  to: { type: "integer" },
  qty: { type: "integer" },
  reason: { type: "string" },
};
const agentProps = {
  actions: { type: "array", items: { type: "object", properties: actionProps, required: Object.keys(actionProps) } },
  done: { type: "boolean" },
  reply: { type: "string" },
  lesson: { type: "string" },
};

export const AGENT_SCHEMA = { type: "object", properties: agentProps, required: Object.keys(agentProps) };

/** The same for Claude's structured outputs (no other properties). */
export const AGENT_JSON_SCHEMA = {
  type: "object",
  additionalProperties: false,
  required: Object.keys(agentProps),
  properties: {
    ...agentProps,
    actions: { type: "array", items: { type: "object", additionalProperties: false, properties: actionProps, required: Object.keys(actionProps) } },
  },
};

const text = (v: unknown, max: number) => {
  const t = String(v ?? "").trim();
  return t === "" || t.toLowerCase() === "null" ? null : t.slice(0, max);
};

/** How far goods of different 識別コード may share a pallet. */
export type Mix = boolean | "merge";

/** The actions done on a copy of [pallets], each checked: the line must be
 * on [from] with as many; [to] an existing pallet or one just after the
 * last. qty 0 (or a merge): all of it. Goods of another 識別コード only
 * when [mix]: true, a person asked for it; "merge", the settings let a whole
 * pallet go onto one of another code. The numbers stay as they are, so that
 * the next round means the same pallets. */
export function applyActions(pallets: AgentPallet[], raw: unknown, mix: Mix = false): { pallets: AgentPallet[]; done: AgentMove[]; skipped: string[] } {
  const ps = pallets.map((p) => ({ ...p, lines: p.lines.map((l) => ({ ...l })) }));
  const done: AgentMove[] = [];
  const skipped: string[] = [];
  const last = Math.max(0, ...ps.map((p) => p.no));
  for (const a of (Array.isArray(raw) ? raw : []).slice(0, 300) as Record<string, unknown>[]) {
    const from = Number(a?.from), to = Number(a?.to), qty = Math.floor(Number(a?.qty ?? 0));
    const merge = a?.do === "merge";
    const what = merge ? `P${a?.from}→P${a?.to}` : `#${a?.line_no}`;
    if (![from, to, qty].every(Number.isSafeInteger) || qty < 0 || from === to || (!merge && !Number.isSafeInteger(Number(a?.line_no)))) {
      skipped.push(`${what}: 書き方が正しくない`);
      continue;
    }
    const src = ps.find((p) => p.no === from);
    const lines = merge ? (src?.lines ?? []) : (src?.lines ?? []).filter((l) => l.line_no === Number(a.line_no));
    if (!src || !lines.length || (!merge && lines[0].qty < qty)) {
      skipped.push(`${what}: P${from} に${merge ? "荷物" : "その数"}がない`);
      continue;
    }
    let dst = ps.find((p) => p.no === to);
    if (!dst && (to < 1 || to > last + 5)) {
      skipped.push(`${what}: 移す先 P${to} がない`);
      continue;
    }
    const both = dst?.lines.length ? codesOf([src.class_code, dst.class_code]) : null;
    const other = !!dst?.lines.length && both !== codesOf([dst.class_code]);
    const same = (src.class_code ?? null) === (dst?.class_code ?? null);
    if (dst?.lines.length && !same && !mix || other && mix === "merge" && !merge) {
      skipped.push(`${what}: 識別コードの違うパレットには移さない`);
      continue;
    }
    if (!dst) ps.push(dst = { no: to, class_code: src.class_code, lines: [] });
    else dst.class_code = dst.lines.length ? both : src.class_code;
    for (const l of lines) {
      const q = merge || qty === 0 ? l.qty : qty;
      l.qty -= q;
      const there = dst.lines.find((x) => x.line_no === l.line_no);
      if (there) there.qty += q;
      else dst.lines.push({ line_no: l.line_no, qty: q });
      done.push({ line_no: l.line_no, from, to, qty: q, reason: text(a.reason, 200) });
    }
    src.lines = src.lines.filter((l) => l.qty > 0);
  }
  return { pallets: ps.filter((p) => p.lines.length).sort((x, y) => x.no - y.no), done, skipped };
}

/** Numbered from 1 again. */
export const renumber = (ps: AgentPallet[]) => ps.map((p, i) => ({ ...p, no: i + 1 }));

/** What came of a layout: said to the agent, and how bad it is (the
 * checks' score: over the height or the weight counts most). */
export type Looked = { text: string; score: number; problems: string[] };

export type AgentResult = {
  pallets: AgentPallet[];
  moves: AgentMove[];
  skipped: string[];
  reply: string;
  lesson: string | null;
  rounds: number;
  /** Its answers were read and none could be used. */
  unusable: boolean;
};

export const AGENT_ROUNDS = 4;

/** The agent at work: asked, its actions tried and looked at, told what
 * came of them, until it is done, [rounds] are used or the time is up. A
 * round that makes things worse than they were at the start is put back.
 * An error in the first round is the caller's; later, what was done so far
 * stands. */
export async function runAgent(p: {
  prompt: string;
  start: AgentPallet[];
  ask: (prompt: string) => Promise<Record<string, unknown>>;
  look: (pallets: AgentPallet[]) => Looked;
  mix?: Mix;
  rounds?: number;
  /** No new round after this (ms since the epoch). */
  until?: number;
  onRound?: (round: number, note: string) => Promise<void>;
}): Promise<AgentResult> {
  const first = p.look(p.start);
  let cur = p.start;
  const moves: AgentMove[] = [], log: string[] = [];
  // What the last round that moved anything could not do.
  let skipped: string[] = [];
  let reply = "", lesson: string | null = null, round = 0, bad = 0;
  while (round < (p.rounds ?? AGENT_ROUNDS)) {
    if (round > 0 && p.until && Date.now() > p.until) break;
    let raw: Record<string, unknown>;
    try {
      if (round > 0) await p.onRound?.(round + 1, log[log.length - 1].split("\n")[0]);
      raw = await p.ask(log.length ? `${p.prompt}\n\n## ここまでにしたこと\n${log.join("\n\n")}\n\n続けて直すか、よければ actions を空にして done を true にしてください。` : p.prompt);
    } catch (e) {
      // A stop asked for by a person is not an answer that failed.
      if (round === 0 || (e as Error)?.name === "PackingCancelled") throw e;
      break;
    }
    if (!Array.isArray(raw.actions) && !text(raw.reply, 10)) {
      if (round === 0) throw new Error("bad answer: neither actions nor a reply");
      break;
    }
    round++;
    reply = text(raw.reply, 1500) ?? reply;
    lesson = text(raw.lesson, 200) ?? lesson;
    const asked = Array.isArray(raw.actions) ? raw.actions.length : 0;
    if (!asked) break;
    const got = applyActions(cur, raw.actions, p.mix);
    const now = p.look(got.pallets);
    const worse = now.score > first.score;
    log.push([
      `### ${round}回目: ${worse ? "上限を超えたため元に戻しました" : `${got.done.length} 件動かしました`}`,
      ...now.problems.map((x) => `- ${x}`),
      got.skipped.length ? `- できなかったこと: ${got.skipped.slice(0, 12).join(" / ")}` : null,
      `今の状態:\n${worse ? p.look(cur).text : now.text}`,
    ].filter((x) => x !== null).join("\n"));
    skipped = got.skipped;
    if (worse || !got.done.length) {
      bad++;
      if (worse) skipped = [...skipped, ...now.problems];
      continue;
    }
    cur = got.pallets;
    moves.push(...got.done);
    if (raw.done === true && !got.skipped.length) break;
  }
  return { pallets: cur, moves: netMoves(p.start, cur, moves), skipped, reply, lesson, rounds: round, unusable: bad > 0 && !moves.length };
}

/** The moves that count in the end: there and back again is no move; the
 * reason the last one given for the line. */
export function netMoves(start: AgentPallet[], end: AgentPallet[], moves: AgentMove[]): AgentMove[] {
  const at = (ps: AgentPallet[]) => {
    const m = new Map<number, Map<number, number>>();
    for (const p of ps) {
      for (const l of p.lines) {
        const by = m.get(l.line_no) ?? new Map<number, number>();
        by.set(p.no, (by.get(p.no) ?? 0) + l.qty);
        m.set(l.line_no, by);
      }
    }
    return m;
  };
  const a = at(start), b = at(end);
  const out: AgentMove[] = [];
  for (const [line_no, was] of a) {
    const is = b.get(line_no) ?? new Map<number, number>();
    const less = [...was].map(([p, q]) => [p, q - (is.get(p) ?? 0)]).filter((x) => x[1] > 0);
    const more = [...is].map(([p, q]) => [p, q - (was.get(p) ?? 0)]).filter((x) => x[1] > 0);
    for (const l of less) {
      for (const m of more) {
        const q = Math.min(l[1], m[1]);
        if (q <= 0) continue;
        l[1] -= q;
        m[1] -= q;
        const why = moves.findLast((x) => x.line_no === line_no && x.to === m[0] && x.reason) ?? moves.findLast((x) => x.line_no === line_no && x.reason);
        out.push({ line_no, from: l[0], to: m[0], qty: q, reason: why?.reason ?? null });
      }
    }
  }
  return out;
}

/** 覚えたこと, as the agent is told them. */
export function lessonsText(ls: Lesson[]): string {
  return ls.length ? ls.map((x) => `- ${x.text}${(x.seen ?? 1) > 1 ? `（${x.seen}回）` : ""}`).join("\n") : "（まだありません）";
}

type Told = {
  lines: AgentLine[];
  /** The pallets as they stand, as text (draftText). */
  now: string;
  rulesMd: string;
  lessons: Lesson[];
  examples: Example[];
  constraints?: string | null;
  pallet: { spec: PalletSpec; plan: Plan };
  /** The settings let two pallets of different 識別コード be made one. */
  mix?: boolean;
};

function known(p: Told): (string | null)[] {
  return [
    "## 当社のパッキングの決まり（必ず守る）",
    p.rulesMd.trim() || "（まだありません）",
    "",
    "## 覚えたこと（人が直した結果や、人に言われたことから。決まりの次に大事にする）",
    lessonsText(p.lessons),
    "",
    p.constraints?.trim() ? `## 今回の条件（いちばん優先）\n${p.constraints.trim()}\n` : null,
    "## 参考: 過去の似た発注と、そのとき実際に作ったパッキングリスト",
    p.examples.length ? p.examples.map((e) => exampleText(e)).join("\n\n") : "（まだ事例はありません）",
    "",
    "## 商品（#の番号は line_no。［］は識別コード）",
    p.lines.map((l) => (l.class_code ? `［${l.class_code}］` : "") + lineText(l)).join("\n"),
    "",
    palletText(p.pallet.spec, p.pallet.plan, p.lines),
    "",
    "## 今のパレット",
    p.now,
    "",
  ];
}

const HOW = [
  "- actions に動かすことを並べる。do が move なら商品 line_no を from のパレットから to へ qty 個（0 は全部）。do が merge なら from のパレットの荷物を全部 to へ（line_no と qty は 0）。",
  "- to は今あるパレットの番号。新しいパレットは最後の番号の次。",
  "- 数を分けるときは1箱の入数の倍数で。数を増やしたり減らしたりはできない。",
  "- 動かすたびに、高さ・重さを確かめた結果を知らせます。それを見て直せます。上限を超える動かし方は元に戻されます。",
  "- reason は、なぜそうするかを短く（例: 同じメーカーをまとめる）。",
  "- これでよければ done を true にする。",
];

/** Told to better the calculated draft of a proposal. */
export function draftAgentPrompt(p: Told): string {
  return [
    "あなたは倉庫の「パッキング担当」です。計算で商品をパレットに振り分けた下書きがあります。",
    "当社の決まり・覚えたこと・今回の条件・過去の事例に照らして、下書きを良くしてください。直す必要がなければ actions は空でかまいません。",
    "",
    ...known(p),
    "## 答え方",
    ...HOW,
    p.mix
      ? "- 識別コードの違うパレットは、荷物を全部合わせて1枚に収まるときだけ merge で一緒にする（少ない箱だけのパレットを残さない）。収まらないときは分けたままにし、move で一部だけ混ぜない。もう混ざっているパレットは分け直さない。"
      : "- 識別コードの違う商品は同じパレットに混ぜない。",
    "- reply に、全体をどう考えて分けたか（直したこと、直さなかった理由、どの「覚えたこと」を使ったか）を日本語で2〜4文。書いてあることと計算の数字だけを使い、推測は書かない。",
    "- lesson は空文字にする。",
  ].filter((l) => l !== null).join("\n");
}

export type Talk = { role: "person" | "agent"; text: string };

/** Told to do, or answer, what a person asks of the pallets on the screen. */
export function askAgentPrompt(p: Told & { message: string; talk: Talk[]; made?: string | null }): string {
  return [
    "あなたは倉庫の「パッキング担当」です。出庫の画面で、担当者から頼みごとや質問を受けました。",
    "質問なら、下の情報だけを根拠に答えてください（actions は空）。頼みごとなら、actions で動かしてください。人が画面で確かめてから取り入れます。",
    "",
    ...known(p),
    p.made?.trim() ? `## 最初に分けたときの考え方\n${p.made.trim()}\n` : null,
    p.talk.length ? `## これまでのやりとり\n${p.talk.map((t) => `${t.role === "person" ? "担当者" : "あなた"}: ${t.text}`).join("\n")}\n` : null,
    `## 担当者から\n${p.message}`,
    "",
    "## 答え方",
    ...HOW,
    "- 頼まれていないところは動かさない。",
    p.mix
      ? "- 識別コードの違うパレットは、荷物を全部合わせて1枚に収まるなら merge で一緒にしてよい。一部だけ混ぜるのは、担当者がはっきり「混ぜてよい」と言ったときだけ。"
      : "- 識別コードの違う商品は、担当者がはっきり「混ぜてよい」と言ったときだけ混ぜる。",
    "- reply は担当者への返事。日本語で1〜4文、何をどうしたか・なぜか。質問には数字を挙げて理由を答える。情報にないことは「分かりません」と書く。できなかったことは正直に書く。",
    "- lesson は、担当者が今後もずっと守ってほしいことを言ったとき（「いつも」「今後は」「〜は混ぜないで」など）だけ、次から使える1文にする。今回だけのこと・質問には空文字。",
  ].filter((l) => l !== null).join("\n");
}

/** Whether a person said outright that different 識別コード may be mixed. */
export const mayMix = (message: string) => /混ぜて(も|よい|いい|良い|ください|OK|ok)|混載(して|OK|ok|で(も)?(よ|い|良))|一緒に(して|載せて).{0,8}(も)?(よい|いい|良い)/.test(message.normalize("NFKC"));

// ── What is learnt from a person's changes ──────────────────────────────

export const LEARN_SCHEMA = {
  type: "object",
  properties: {
    summary: { type: "string" },
    lessons: {
      type: "array",
      items: {
        type: "object",
        properties: { text: { type: "string" }, same_as: { type: "integer" }, against: { type: "integer" } },
        required: ["text", "same_as", "against"],
      },
    },
  },
  required: ["summary", "lessons"],
};

/** Told to say what is to be learnt from what a person changed. */
export function learnPrompt(p: { diff: Diff; rulesMd: string; lessons: Lesson[]; rationale?: string | null; lines: PLine[]; final: PLine[] }): string {
  return [
    "あなたは倉庫の「パッキング担当」です。あなたが分けたパレットを、人が直して使いました。",
    "違いを吟味し、なぜ人がそう直したのかを考え、次から生かせることを取り出してください。",
    "",
    "## 当社の決まり",
    p.rulesMd.trim() || "（まだありません）",
    "",
    "## すでに覚えていること（番号: 内容）",
    p.lessons.length ? p.lessons.map((x) => `${x.id}: ${x.text}`).join("\n") : "（まだありません）",
    "",
    p.rationale ? `## あなたが分けたときの考え方\n${p.rationale}\n` : null,
    "## 商品（#の番号は line_no）",
    p.lines.map((l) => lineText(l)).join("\n"),
    "",
    "## あなたの案と、人が使ったものの違い",
    diffText(p.diff),
    "",
    "## 人が使ったパッキング",
    p.final.map((l) => lineText(l)).join("\n"),
    "",
    "## 答え方",
    "- summary: 人が何をどう直したか、考えられる理由（日本語で2〜4文。確かでないことは「〜と思われる」と書く）。",
    "- lessons: 次から生かすこと。最大4つ、1つ1文で具体的に。メーカーや商品の種類など、どんなときの話かを必ず入れる。パレット番号など今回だけのことは書かない。はっきりした傾向が読み取れなければ空にする。",
    "- same_as: すでに覚えていることと同じなら、その番号。なければ 0。",
    "- against: すでに覚えていることと食い違うなら、その番号。なければ 0。",
  ].filter((l) => l !== null).join("\n");
}

export type LearntLesson = { text: string; same_as: number | null; against: number | null };

/** The answer read: at most four, each a sentence; numbers only of lessons
 * there are. */
export function tidyLessons(raw: unknown, known: Lesson[]): LearntLesson[] {
  const id = (v: unknown) => known.some((x) => x.id === Number(v)) ? Number(v) : null;
  const seen = new Set<string>();
  return (Array.isArray(raw) ? raw : []).slice(0, 4).map((r) => r as Record<string, unknown>)
    .map((r) => ({ text: text(r?.text, 200) ?? "", same_as: id(r?.same_as), against: id(r?.against) }))
    .filter((x) => x.text.length >= 4 && !seen.has(x.text) && !!seen.add(x.text));
}
