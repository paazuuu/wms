// パッキングのAI提案 (0248).
//
//   POST /packing-ai {mode: "read_packing", file_name, rows?: string[][]} or
//        {mode: "read_packing", file_name, mime, file_base64}
//     → {data: {pallets, lines}} — a packing list read (an example's, or the
//        file a person made from a proposal).
//   POST /packing-ai {mode: "propose", title, lines, constraints?, order_id?,
//        order_file_name?, order_path?}
//     → {data: {id, proposal: {pallets, warnings}, rationale, example_ids,
//        rules_version}} — the AI's packing list for an order, from the
//        examples most like it, the rules (Markdown, latest version) and each
//        product's weight and size (the knowledge); kept as a proposal. When
//        the proposal fails a check (counts that do not add up, a pallet over
//        the weight the conditions allow), harness² (0252): an edit of the
//        rules in how to work (INV) and what a practitioner knows (DOM) is
//        tried on the same order and the proposal with the fewest problems
//        kept; proposal.harness says what was tried.
//   POST /packing-ai {mode: "cartons", items: [{code, maker?, name?}]}
//     → {data: {found: [{code, pcs, l, w, h, kg, url}], estimated: [{code,
//        pcs, l, w, h, kg, note}], asked}} — the outer cartons looked for on
//        the web (0291) and learnt; those not found and not known at all
//        estimated by the AI (0292, from 'estimate'; estimate: false skips).
//   POST /packing-ai {mode: "decide", id, status: "adopted" | "rejected",
//        final?: {pallets, lines}, final_file_name?, final_path?}
//     → {data: {diff, review, rules_version}} — what a person decided. Taken
//        as changed: the differences weighed by the AI and what is to be
//        learnt kept as 覚えたこと (0322); taken at all: kept as an example.
//   POST /packing-ai {mode: "learn", id, final: {pallets, lines}}
//     → {data: {diff, review}} — a proposal taken before, as the shipment
//        went out in the end (moved about since): learnt from again, and
//        the example put right.
//   POST /packing-ai {mode: "ask", message, lines, pallets: [{no, lines:
//        [{line_no, qty}]}], talk?, constraints?, made?}
//     → {data: {reply, moves, pallets, skipped, lesson, rounds}} — a
//        person asks the agent something about the pallets on the screen,
//        or to move goods; nothing is kept: the app shows it to be taken.
import { callerMay, callerRpc, geminiLight, geminiSearchLight, lightBegin, lightFailure } from "../_shared/ai_light.ts";
import { claudeJson, claudeKey } from "../_shared/claude_light.ts";
import {
  type CartonEstimate, type CartonFound, cartonPrompt, ESTIMATE_SCHEMA, type EstimateAsk, estimatePrompt, parseCarton, parseEstimates,
} from "../_shared/carton_find.ts";
import {
  diffPacking, draftText, type Example, keyOf, PACKING_SCHEMA, type PLine, type Proposal, proposalLines, readPackingPrompt, tidyPacking,
  tidyProposal, type ProposalPallet,
} from "../_shared/packing_ai.ts";
import {
  AGENT_JSON_SCHEMA, AGENT_ROUNDS, AGENT_SCHEMA, type AgentLine, type AgentMove, type AgentPallet, askAgentPrompt, draftAgentPrompt,
  LEARN_SCHEMA, learnPrompt, type Lesson, type Looked, mayMix, renumber, runAgent, type Talk, tidyLessons,
} from "../_shared/packing_agent.ts";
import {
  acceptEdit, type HCandidate, HARNESS_EDIT_SCHEMA, hFailing, hHasError, hScore, maxPalletKg, packingChecks, pickBest, proposeEditPrompt,
} from "../_shared/harness.ts";
import { cartonFor, type CartonFact, codesOf, mixesCodes, packDraft, palletFigures, palletSpec, planPallets, splitTall } from "../_shared/pallet_plan.ts";
import { beforeDeadline, PACKING_DEADLINE_MS, PackingCancelled, packingFailCause, packingJob, packingRun } from "../_shared/packing_run.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

function rowsText(rows: unknown[][]): string {
  return rows.slice(0, 500)
    .map((r) => (Array.isArray(r) ? r : []).map((c) => String(c ?? "").replace(/[\t\r\n]+/g, " ").trim()).join("\t"))
    .filter((t) => t.replace(/\t/g, "").trim() !== "")
    .map((t) => t.slice(0, 1000))
    .join("\n");
}

function lines(v: unknown): (PLine & { class_code?: string | null; supplier_id?: number | null; supplier?: string | null })[] {
  return (Array.isArray(v) ? v : []).filter((x) => x && typeof x === "object").slice(0, 400).map((x, i) => {
    const r = x as Record<string, unknown>;
    const num = (k: string) => (r[k] == null || r[k] === "" ? null : Number(r[k]));
    return {
      line_no: num("line_no") ?? i + 1,
      pallet_no: num("pallet_no"),
      product_code: r.product_code ? String(r.product_code).slice(0, 80) : null,
      jan_code: r.jan_code ? String(r.jan_code).replace(/[^0-9]/g, "").slice(0, 14) : null,
      name: r.name ? String(r.name).slice(0, 200) : null,
      maker: r.maker ? String(r.maker).slice(0, 80) : null,
      qty: num("qty"),
      note: r.note ? String(r.note).slice(0, 200) : null,
      weight_g: num("weight_g"),
      size: r.size ? String(r.size).slice(0, 60) : null,
      // 0307: the 識別コード (HL, BL …): one to a pallet.
      class_code: r.class_code ? String(r.class_code).slice(0, 20) : null,
      // 0319: whose goods: the cartons are as that supplier sends them.
      supplier_id: num("supplier_id"),
      supplier: r.supplier ? String(r.supplier).slice(0, 80) : null,
    };
  });
}

type Rpc = (name: string, body: unknown) => Promise<unknown>;

/** What the knowledge knows of each product's weight and size (put on the
 * lines), and its carton as its supplier sends it. */
async function readFacts(rpc: Rpc, input: AgentLine[] & { supplier_id?: number | null; supplier?: string | null }[]) {
  const facts = await rpc("knowledge_lookup", {
    p: input.filter((l) => l.product_code || l.jan_code)
      .map((l) => ({ key: l.line_no, code: l.product_code ?? l.jan_code, maker: l.maker, jan: l.jan_code })),
  });
  for (const f of (Array.isArray(facts) ? facts : []) as Record<string, unknown>[]) {
    const l = input.find((x) => x.line_no === Number(f.key));
    if (!l) continue;
    l.weight_g ??= f.weight_g == null ? null : Number(f.weight_g);
    l.size ??= (f.size_text as string) ?? null;
    l.name ??= (f.name as string) ?? null;
    l.jan_code ??= (f.jan as string) ?? null;
  }
}

async function readCartons(rpc: Rpc, input: ReturnType<typeof lines>) {
  const cartons = (await rpc("packing_carton_facts", {
    p_codes: [...new Set(input.map((l) => l.product_code).filter((c): c is string => !!c))],
  }) ?? {}) as Record<string, CartonFact>;
  for (const l of input) l.carton = l.product_code ? cartonFor(cartons[l.product_code] ?? null, l.supplier_id, l.supplier) : null;
}

/** The examples most like it, the rules, and 覚えたこと. */
async function readKnown(rpc: Rpc, input: PLine[]) {
  const [examples, rules, lessons] = await Promise.all([
    rpc("packing_examples_for", {
      p: { codes: input.map((l) => l.product_code).filter(Boolean), makers: input.map((l) => l.maker).filter(Boolean), limit: 4 },
    }),
    rpc("packing_rules_current", {}),
    rpc("packing_lessons_active", {}),
  ]);
  return {
    examples: (examples ?? []) as Example[],
    rules: (rules ?? {}) as { version?: number; body_md?: string },
    lessons: (Array.isArray(lessons) ? lessons : []) as Lesson[],
  };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ message: "not found" }, 404);
  lightBegin("packing-ai");
  try {
    if (!(await callerMay(req, "pc_can_view"))) return json({ message: "not permitted: purchase_order.view required" }, 403);
    const body = await req.json().catch(() => ({})) as Record<string, unknown>;
    const rpc = (name: string, b: unknown) => callerRpc(req, name, b);

    if (body.mode === "read_packing") {
      const fileName = String(body.file_name ?? "").slice(0, 300);
      let raw: Record<string, unknown>;
      if (Array.isArray(body.rows)) {
        const text = rowsText(body.rows as unknown[][]);
        if (!text) return json({ message: "rows are empty" }, 400);
        raw = await geminiLight([{ text: readPackingPrompt(fileName) + "\n\n表（タブ区切り）:\n" + text }], PACKING_SCHEMA, "packing_read", false);
      } else if (typeof body.file_base64 === "string" && body.file_base64.length > 0) {
        raw = await geminiLight([{ text: readPackingPrompt(fileName) },
          { inline_data: { mime_type: String(body.mime ?? "application/pdf"), data: body.file_base64 } }], PACKING_SCHEMA, "packing_read", true);
      } else {
        return json({ message: "rows or file_base64 is required" }, 400);
      }
      return json({ data: { ...tidyPacking(raw), ai_failure: lightFailure() } });
    }

    if (!(await callerMay(req, "packing_ai_can_edit"))) return json({ message: "not permitted: purchase_order.manage required" }, 403);

    if (body.mode === "propose") {
      const started = Date.now();
      const input = lines(body.lines).filter((l) => (l.qty ?? 0) > 0);
      if (!input.length) return json({ message: "lines are required" }, 400);
      // 0305: each step said for the app's progress bar; a 中止 heard at the
      // next step; why it could not be made kept in the run log.
      const run = packingRun(packingJob(body.job), {
        title: String(body.title ?? "").slice(0, 200) || null, products: input.length,
        pieces: input.reduce((a, l) => a + (l.qty ?? 0), 0), constraints: body.constraints ? String(body.constraints).slice(0, 1000) : null,
      }, rpc);
      try {
      await run.step("knowledge", `${input.length} 品目`);
      await readFacts(rpc, input);
      // The cartons (0289): 入数, size, the empty carton and packing; the
      // pallet's height and weight to stay under; the fewest pallets.
      await run.step("cartons");
      await readCartons(rpc, input);
      const set = await rpc("packing_pallet_settings", {});
      const spec = palletSpec(set, body.constraints ? String(body.constraints) : null), mix = mixesCodes(set);
      const plan = planPallets(input, spec);
      const lineQty = new Map(input.map((l) => [l.line_no ?? 0, l.qty ?? 0]));
      const figured = <T extends { pallets: ProposalPallet[] }>(p: T): T => {
        for (const pl of p.pallets) {
          const f = palletFigures(pl, plan, lineQty, spec);
          [pl.est_cartons, pl.est_volume_m3, pl.est_height_cm, pl.est_weight_kg] = [f.cartons, f.m3, f.height_cm, f.kg];
        }
        return p;
      };
      await run.step("examples");
      const { examples, rules, lessons } = await readKnown(rpc, input);
      const constraints = body.constraints ? String(body.constraints).slice(0, 1000) : null;
      // The function is cut off at 150 s (HTTP 546), with nothing kept: the
      // AI given until 135 s from the start, so a run that will not finish
      // ends itself and says why (0305).
      //
      // 0307: the draft first (計算での振り分け: every piece put, the height
      // and the weight kept), then the AI — the packing agent (0322): moves
      // it asks for are made, looked at and told back to it, round by round. Gemini first; Claude when Gemini could
      // not (or when chosen: engine 'claude'); the draft itself when neither
      // could, or when no AI is wanted (engine 'draft'). Never "no pallets".
      await run.step("draft");
      const classOf = (pl: { lines: { line_no?: number | null }[] }) =>
        codesOf(pl.lines.map((x) => input.find((l) => l.line_no === x.line_no)?.class_code));
      // A line the agent moved says why.
      const asProposal = (ps: { no: number; lines: { line_no?: number | null; qty?: number | null }[] }[], rationale: string, moves: AgentMove[] = []) =>
        figured(tidyProposal({
          pallets: ps.map((p) => ({
            no: p.no,
            lines: p.lines.map((l) => ({ line_no: l.line_no, qty: l.qty, reason: moves.find((m) => m.line_no === l.line_no && m.reason)?.reason ?? null })),
          })),
          rationale,
        }, input));
      const withClass = (p: Proposal) => p.pallets.map((pl) => ({ ...pl, class_code: classOf(pl) }));
      const draft = asProposal(packDraft(input.map((l) => ({ ...l, line_no: l.line_no ?? 0 })), plan, spec, mix),
        "計算での振り分け（下書き）: 識別コードごとに、重いメーカー・重い商品から順に、高さと重さの上限まで積みました。" +
          (mix ? "識別コードが違っても、全部が1枚に収まるパレットはまとめています。" : "識別コードが違う商品は、別のパレットにしています。"));
      const engine = ["gemini", "claude", "draft"].includes(String(body.engine)) ? String(body.engine) : "auto";
      const claude = engine === "auto" || engine === "claude" ? await claudeKey() : null;
      const start = withClass(draft) as unknown as AgentPallet[];
      const look = (ps: AgentPallet[]): Looked => {
        const p = asProposal(ps, "");
        const cs = packingChecks(p, constraints, spec.max_height_cm);
        const tall = p.pallets.reduce((a, x) => a + Math.max(0, (x.est_height_cm ?? 0) - spec.max_height_cm - 2), 0);
        return { text: draftText(withClass(p)), score: hScore(cs) + tall, problems: hFailing(cs).filter((c) => c.severity === "error").map((c) => c.message) };
      };
      const refineWith = async (md: string, ai: "gemini" | "claude", until: number, rounds = AGENT_ROUNDS) => {
        const got = await runAgent({
          prompt: draftAgentPrompt({ mix, lines: input, now: draftText(withClass(draft)), examples, rulesMd: md, lessons, constraints, pallet: { spec, plan } }),
          start, look, rounds, mix: mix && "merge",
          // A round takes some 5–40 seconds: none begun that would not end.
          until: until - 30_000,
          ask: (prompt) => beforeDeadline(
            ai === "gemini"
              ? geminiLight([{ text: prompt }], AGENT_SCHEMA, "packing_agent", true)
              : claudeJson(claude!, prompt, AGENT_JSON_SCHEMA, "packing_agent", until - Date.now()),
            until,
          ),
          onRound: (n, note) => run.step("ai", `${n}回目の見直し（${note.replace(/^#+\s*/, "")}）`.slice(0, 280)),
        });
        return { ...got, p: asProposal(renumber(got.pallets), got.reply || "下書きのままでよいと判断しました。", got.moves), done: got.moves };
      };
      type Tried = { ai: string; ok: boolean; ms: number; moves?: number; skipped?: number; rounds?: number; error?: string };
      const tried: Tried[] = [];
      const attempt = async (ai: "gemini" | "claude", until: number, md: string) => {
        const t = Date.now();
        try {
          const r = await refineWith(md, ai, until);
          if (r.unusable) {
            // Moves, but none that could be made (a broken answer): not a
            // refinement — the next AI is tried.
            tried.push({ ai, ok: false, ms: Date.now() - t, skipped: r.skipped.length, error: `moves unusable: ${r.skipped.slice(0, 3).join(" / ")}`.slice(0, 300) });
            return null;
          }
          tried.push({ ai, ok: true, ms: Date.now() - t, moves: r.done.length, skipped: r.skipped.length, rounds: r.rounds });
          return r;
        } catch (e) {
          if (e instanceof PackingCancelled) throw e;
          const f = lightFailure();
          tried.push({ ai, ok: false, ms: Date.now() - t, error: [String((e as Error)?.message ?? e), f ? `(${f.kind} ${f.status ?? ""})` : ""].join(" ").trim().slice(0, 300) });
          return null;
        }
      };
      let proposal = draft;
      let source = "draft";
      let skippedMoves: string[] = [];
      if (engine !== "draft") {
        // Claude chosen with no key for it: Gemini instead, and said so —
        // before, no AI was asked at all.
        const claudeOnly = engine === "claude" && !!claude;
        await run.step("ai", `${input.length} 品目・下書き ${draft.pallets.length} 枚を ${claudeOnly ? "Claude" : "Gemini"} で手直し`);
        let got = claudeOnly ? null : await attempt("gemini", started + (claude ? 80_000 : PACKING_DEADLINE_MS), rules.body_md ?? "");
        let by = "gemini";
        if (!got && claude) {
          if (!claudeOnly) await run.step("ai", "Gemini で手直しできなかったため Claude で手直し");
          got = await attempt("claude", started + PACKING_DEADLINE_MS, rules.body_md ?? "");
          by = "claude";
        }
        if (got) {
          const dScore = hScore(packingChecks(draft, constraints, spec.max_height_cm));
          const rScore = hScore(packingChecks(got.p, constraints, spec.max_height_cm));
          if (got.p.pallets.length && rScore <= dScore) {
            proposal = got.p;
            source = by;
            skippedMoves = got.skipped;
          } else {
            tried.push({ ai: by, ok: false, ms: 0, error: "手直しで決まりに合わなくなったため、下書きを使いました" });
          }
        }
      }
      await run.step("check", `${proposal.pallets.length} 枚`);
      const baseChecks = packingChecks(proposal, constraints, spec.max_height_cm);
      let checks = baseChecks;
      let chosen = "base";
      let triedEdits = 0;
      let runId: number | null = null;
      if (hHasError(baseChecks) && rules.body_md && body.harness !== false && engine !== "draft" && Date.now() - started < 60000) {
        await run.step("harness", hFailing(baseChecks).map((c) => c.message).join(" / ").slice(0, 280));
        const evidence = [
          `## 今回の発注（${input.length} 行）\n` + input.slice(0, 60).map((l) =>
            `#${l.line_no} ${[l.product_code, l.name, l.qty, l.weight_g == null ? "重さ?" : `${l.weight_g}g`].map((v) => v ?? "-").join(" / ")}`
          ).join("\n"),
          constraints ? `## 今回の条件\n${constraints}` : "",
          `## いまの決まりでの提案\n` + proposal.pallets.map((pl) =>
            `P${pl.no}（約${pl.est_weight_kg ?? "?"}kg）: ` + pl.lines.map((l) => `#${l.line_no}×${l.qty}`).join(", ")
          ).join("\n"),
        ].filter(Boolean).join("\n\n");
        const work = "発注の商品をパレットに積み分けるパッキングリストを提案すること（数量は発注どおり、条件の重さを超えない）。";
        const props = await Promise.all((["INV", "DOM"] as const).map((dim) =>
          geminiLight([{ text: proposeEditPrompt({ dim, work, harnessMd: rules.body_md!, evidence, failing: hFailing(baseChecks) }) }],
            HARNESS_EDIT_SCHEMA, `harness_${dim.toLowerCase()}`, false).catch(() => ({ keep_base: true }))
        ));
        const edits = props.map((r, i) => ({
          label: (i === 0 ? "inv" : "dom") as "inv" | "dom",
          md: acceptEdit(rules.body_md!, r as Record<string, unknown>),
          keep_base: (r as Record<string, unknown>).keep_base === true,
          rationale: typeof (r as Record<string, unknown>).rationale === "string" ? String((r as Record<string, unknown>).rationale).slice(0, 600) : null,
        }));
        const probes = await Promise.all(edits.map((e) =>
          e.md ? refineWith(e.md, "gemini", started + PACKING_DEADLINE_MS, 1).then((r) => r.p).catch(() => null) : Promise.resolve(null)
        ));
        const cands: (HCandidate & { p?: typeof proposal })[] = [
          { label: "base", score: hScore(baseChecks), checks: baseChecks, p: proposal },
          ...edits.map((e, i) => {
            const pr = probes[i];
            const c = pr && pr.pallets.length ? packingChecks(pr, constraints, spec.max_height_cm) : undefined;
            return { label: e.label, score: c ? hScore(c) : null, checks: c, keep_base: e.keep_base, harness_md: e.md, rationale: e.rationale, p: pr ?? undefined };
          }),
        ];
        triedEdits = edits.filter((e) => e.md).length;
        const best = pickBest(cands);
        chosen = best.label;
        if (best.p) proposal = best.p;
        checks = best.checks ?? baseChecks;
        const id = await rpc("ai_harness_run_save", {
          p: {
            kind: "packing", subject: String(body.title ?? "").slice(0, 200), harness_version: rules.version ?? null, chosen,
            base_score: hScore(baseChecks), best_score: hScore(checks), candidates: cands.map(({ p: _p, ...c }) => c),
          },
        });
        runId = typeof id === "number" ? id : null;
      }
      if (source === "draft" && engine !== "draft") {
        const why = tried.filter((t) => !t.ok).map((t) => `${t.ai === "claude" ? "Claude" : "Gemini"}: ${t.error ?? ""}`).join(" / ");
        proposal.warnings.push(`AIで手直しできなかったため、計算での振り分け（下書き）を出しました${why ? `（${why.slice(0, 200)}）` : ""}`);
        if (!claude && engine !== "gemini") proposal.warnings.push("Claude のキーが AI設定 にないため、Claude では試していません");
      } else if (engine === "claude" && !claude) {
        proposal.warnings.push("Claude のキーが AI設定 にないため、Gemini で手直ししました（システム管理者が AI設定 で登録できます）");
      }
      if (skippedMoves.length) proposal.warnings.push(`AIの移動のうち ${skippedMoves.length} 件は守れないため行いませんでした: ${skippedMoves.slice(0, 3).join(" / ")}`);
      if (!proposal.pallets.length) {
        await run.end({ status: "failed", error: "no pallets: nothing to pack", cause: "no_pallets" });
        return json({ message: "the AI gave no pallets", ai_failure: lightFailure() }, 502);
      }
      // Still too tall: split at whole cartons, so no pallet passes the height.
      await run.step("split");
      const tall = splitTall(proposal.pallets, plan, lineQty, spec);
      if (tall.split.length) {
        proposal = figured({ ...proposal, pallets: tall.pallets });
        proposal.warnings.push(`高さ ${spec.max_height_cm}cm を超えたため P${tall.split.join(", P")} を分けて ${proposal.pallets.length} 枚にしました`);
      }
      const unknown = plan.known.typical + plan.known.weight;
      if (unknown) proposal.warnings.push(`入数・箱サイズの分からない商品 ${unknown} 件は標準的な箱で見積もりました（実際の箱で直してください）`);
      const packingPlan = {
        max_height_cm: spec.max_height_cm, total_m3: plan.total_m3, total_kg: plan.total_kg, min_pallets: plan.min_pallets,
        cap_m3: plan.cap_m3, known: plan.known,
      };
      const used = source === "draft" ? [] : lessons.map((x) => x.id);
      const harnessInfo = {
        version: rules.version ?? null, run_id: runId, chosen, tried: triedEdits, base_score: hScore(baseChecks), score: hScore(checks),
        problems: hFailing(checks).map((c) => ({ severity: c.severity, message: c.message })),
      };
      await run.step("save");
      const id = await rpc("packing_proposal_save", {
        p: {
          title: String(body.title ?? "").slice(0, 200) || "パッキング提案",
          order_id: body.order_id ?? null, order_file_name: body.order_file_name ?? null, order_path: body.order_path ?? null,
          input_lines: input, constraints, rationale: proposal.rationale,
          proposal: {
            pallets: proposal.pallets, warnings: proposal.warnings, harness: harnessInfo, plan: packingPlan,
            source, engine, tried, draft_pallets: draft.pallets.length, lessons: used,
          },
          example_ids: examples.map((e) => e.id), rules_version: rules.version ?? null,
        },
      });
      if (typeof id !== "number") {
        await run.end({ status: "failed", error: "packing_proposal_save failed", cause: "save" });
        return json({ message: "packing_proposal_save failed" }, 502);
      }
      if (runId) await rpc("ai_harness_run_link", { p_id: runId, p_subject_id: id });
      await run.end({ status: "done", proposal_id: id, pallets: proposal.pallets.length });
      return json({
        data: {
          id,
          proposal: {
            pallets: proposal.pallets, warnings: proposal.warnings, harness: harnessInfo, plan: packingPlan,
            source, engine, tried, draft_pallets: draft.pallets.length, lessons: used,
          },
          rationale: proposal.rationale,
          example_ids: examples.map((e) => e.id), rules_version: rules.version ?? null, ai_failure: lightFailure(),
        },
      });
      } catch (e) {
        if (e instanceof PackingCancelled) {
          await run.end({ status: "cancelled", cause: "cancelled" });
          return json({ message: "packing_cancelled" }, 409);
        }
        const message = String((e as Error)?.message ?? e);
        const failure = lightFailure();
        await run.end({
          status: "failed", error: [message, failure ? `(${failure.kind} ${failure.status ?? ""} ${failure.message})` : ""].join(" ").trim(),
          cause: packingFailCause(`${message} ${failure?.message ?? ""} ${failure?.status ?? ""}`),
        });
        return json({ message, ai_failure: failure }, 502);
      }
    }

    if (body.mode === "cartons") {
      const items = (Array.isArray(body.items) ? body.items : [])
        .filter((i): i is Record<string, unknown> => !!i && typeof i === "object" && !!i.code)
        .map((i) => ({ code: String(i.code).slice(0, 80), maker: i.maker ? String(i.maker).slice(0, 80) : null, name: i.name ? String(i.name).slice(0, 200) : null }))
        .slice(0, 30);
      const found: CartonFound[] = [];
      for (let k = 0; k < items.length; k += 5) {
        const got = await Promise.all(items.slice(k, k + 5).map((i) =>
          geminiSearchLight(cartonPrompt(i), "packing_carton").then((t) => parseCarton(i.code, t)).catch(() => null)
        ));
        for (const f of got) if (f) found.push(f);
      }
      if (found.length) {
        await rpc("pc_carton_learn", { p: found.map((f) => ({ code: f.code, pcs: f.pcs, l: f.l, w: f.w, h: f.h, kg: f.kg, from: "web" })) });
      }
      // 0292: not on the web and nothing known (not this product, not its
      // series): the AI's estimate from the product's size and weight.
      let estimated: CartonEstimate[] = [];
      if (body.estimate !== false) {
        const facts = (await rpc("packing_carton_facts", { p_codes: items.map((i) => i.code) }) ?? {}) as Record<string, { pcs?: number; l?: number }>;
        const webCodes = new Set(found.filter((f) => f.pcs !== null && f.l !== null).map((f) => f.code));
        const want = items.filter((i) => !webCodes.has(i.code) && !(facts[i.code]?.pcs && facts[i.code]?.l));
        if (want.length) {
          const known = await rpc("knowledge_lookup", { p: want.map((i, k) => ({ key: k, code: i.code, maker: i.maker, jan: null })) });
          const byKey = new Map((Array.isArray(known) ? known : []).map((r: Record<string, unknown>) => [Number(r.key), r]));
          const n = (v: unknown) => (v == null || v === "" || !Number.isFinite(Number(v)) || Number(v) <= 0 ? null : Number(v));
          const asks: EstimateAsk[] = want.map((i, k) => {
            const r = byKey.get(k) ?? {};
            const size = [n(r.width_mm), n(r.depth_mm), n(r.height_mm)];
            return {
              ...i, index: k, name: i.name ?? (typeof r.name === "string" ? r.name : null),
              weight_g: n(r.weight_g), size_mm: size.every((v) => v !== null) ? size as [number, number, number] : null,
            };
          });
          try {
            estimated = parseEstimates(await geminiLight([{ text: estimatePrompt(asks) }], ESTIMATE_SCHEMA, "packing_carton_estimate", false), asks);
          } catch (_) {
            estimated = [];
          }
          if (estimated.length) {
            await rpc("pc_carton_learn", { p: estimated.map((e) => ({ code: e.code, pcs: e.pcs, l: e.l, w: e.w, h: e.h, kg: e.kg, note: e.note, from: "estimate" })) });
          }
        }
      }
      return json({ data: { found, estimated, asked: items.length, ai_failure: lightFailure() } });
    }

    /** What a person made of proposal [got], against what was proposed: the
     * differences weighed, and what is to be learnt kept. */
    const learnFrom = async (got: Record<string, unknown>, final: ReturnType<typeof lines>) => {
      const diff = diffPacking(proposalLines((got.proposal ?? {}) as { pallets?: never[] }), final);
      if (!diff.changes.length && diff.pallets_final === diff.pallets_proposed) return { diff, review: null };
      const [rules, known] = await Promise.all([rpc("packing_rules_current", {}), rpc("packing_lessons_active", { p_all: true })]);
      const lessons = (Array.isArray(known) ? known : []) as Lesson[];
      // Not weighed (no answer from the AI): what was taken is kept all the
      // same, and learnt from when the shipment goes out.
      const raw = await geminiLight([{
        text: learnPrompt({
          diff, rulesMd: (rules as { body_md?: string } | null)?.body_md ?? "", lessons, rationale: got.rationale as string | null,
          lines: lines(got.input_lines), final,
        }),
      }], LEARN_SCHEMA, "packing_learn", true).catch(() => null);
      if (!raw) return { diff, review: null };
      const learnt = tidyLessons(raw.lessons, lessons);
      if (learnt.length) await rpc("packing_lessons_learn", { p: { proposal_id: got.id, lessons: learnt } });
      return { diff, review: { summary: String(raw.summary ?? "").trim(), lessons: learnt.map((x) => x.text) } };
    };

    if (body.mode === "decide") {
      const id = Number(body.id);
      const status = String(body.status ?? "");
      if (!Number.isFinite(id) || !["adopted", "rejected"].includes(status)) return json({ message: "id and status are required" }, 400);
      const got = await rpc("packing_proposal_get", { p_id: id }) as Record<string, unknown> | null;
      if (!got) return json({ message: "proposal not found" }, 404);
      if (got.status !== "proposed") return json({ message: "packing_already_decided" }, 409);
      const finalBody = body.final && typeof body.final === "object" ? body.final as Record<string, unknown> : null;
      // harness²: an edit of the rules that won this proposal becomes the
      // rules' next version once the proposal is taken.
      const hRun = ((got.proposal ?? {}) as { harness?: { run_id?: number } }).harness?.run_id;
      if (status === "adopted" && hRun) await rpc("ai_harness_adopt", { p: { run_id: hRun } });
      if (status === "rejected" || !finalBody) {
        await rpc("packing_proposal_save", { p: { id, status } });
        return json({ data: { diff: null, review: null, rules_version: null } });
      }
      const final = lines(finalBody.lines);
      const { diff, review } = await learnFrom(got, final);
      await rpc("packing_proposal_save", {
        p: {
          id, status, final: { pallets: finalBody.pallets ?? [], lines: final },
          final_file_name: body.final_file_name ?? null, final_path: body.final_path ?? null, diff, review,
        },
      });
      return json({ data: { diff, review, rules_version: null, ai_failure: lightFailure() } });
    }

    // As it went out in the end (0322): what was moved since the proposal
    // was taken is learnt from as well.
    if (body.mode === "learn") {
      const id = Number(body.id);
      const finalBody = body.final && typeof body.final === "object" ? body.final as Record<string, unknown> : null;
      const sent = lines(finalBody?.lines);
      if (!Number.isFinite(id) || !sent.length) return json({ message: "id and final are required" }, 400);
      const got = await rpc("packing_proposal_get", { p_id: id }) as Record<string, unknown> | null;
      if (!got) return json({ message: "proposal not found" }, 404);
      // Only the goods it was asked about: others were packed by a person.
      const asked = new Set(lines(got.input_lines).map(keyOf));
      const final = sent.filter((l) => asked.has(keyOf(l)));
      if (!final.length) return json({ data: { diff: null, review: null, rules_version: null } });
      if (got.status !== "adopted") return json({ message: "the proposal was not taken" }, 409);
      const proposed = proposalLines((got.proposal ?? {}) as { pallets?: never[] });
      const was = JSON.stringify((got.diff as { changes?: unknown } | null)?.changes ?? []);
      const now = diffPacking(proposed, final);
      // As it was when it was taken, and weighed then: nothing new.
      if (JSON.stringify(now.changes) === was && (!now.changes.length || got.review)) return json({ data: { diff: now, review: null, rules_version: null } });
      const { diff, review } = await learnFrom(got, final);
      await rpc("packing_proposal_learnt", { p: { id, final: { pallets: finalBody?.pallets ?? [], lines: final }, diff, review } });
      return json({ data: { diff, review, rules_version: null, ai_failure: lightFailure() } });
    }

    if (body.mode === "ask") {
      const started = Date.now();
      const message = String(body.message ?? "").trim().slice(0, 1000);
      const input = lines(body.lines);
      if (!message || !input.length) return json({ message: "message and lines are required" }, 400);
      const nos = new Set(input.map((l) => l.line_no));
      const put: AgentPallet[] = (Array.isArray(body.pallets) ? body.pallets : []).slice(0, 100).map((p: Record<string, unknown>) => ({
        no: Number(p?.no),
        lines: (Array.isArray(p?.lines) ? p.lines : []).map((l: Record<string, unknown>) => ({ line_no: Number(l?.line_no), qty: Number(l?.qty) }))
          .filter((l: { line_no: number; qty: number }) => nos.has(l.line_no) && l.qty > 0),
      })).filter((p) => Number.isSafeInteger(p.no) && p.lines.length);
      if (!put.length) return json({ message: "pallets are required" }, 400);
      for (const p of put) {
        p.class_code = codesOf(p.lines.map((l) => input.find((x) => x.line_no === l.line_no)?.class_code));
      }
      // Those a person let be higher than the limit (0325).
      const tallOk = new Set((Array.isArray(body.pallets) ? body.pallets : []).filter((p: Record<string, unknown>) => p?.tall_ok === true).map((p: Record<string, unknown>) => Number(p.no)));
      const constraints = body.constraints ? String(body.constraints).slice(0, 1000) : null;
      const [known, , settings] = await Promise.all([
        readKnown(rpc, input), readFacts(rpc, input).then(() => readCartons(rpc, input)), rpc("packing_pallet_settings", {}),
      ]);
      const spec = palletSpec(settings, constraints);
      const plan = planPallets(input, spec);
      const lineQty = new Map(input.map((l) => [l.line_no ?? 0, l.qty ?? 0]));
      const max = Math.min(maxPalletKg(constraints) ?? Infinity, plan.cap_kg);
      const look = (ps: AgentPallet[]): Looked => {
        const fs = ps.map((p) => ({ ...p, f: palletFigures(p, plan, lineQty, spec) }));
        const over = fs.filter((p) => (p.f.height_cm > spec.max_height_cm + 2 && !tallOk.has(p.no)) || p.f.kg > max + spec.pallet_kg + spec.wrap_kg);
        return {
          text: draftText(fs.map((p) => ({ ...p, est_height_cm: p.f.height_cm, est_weight_kg: p.f.kg, est_volume_m3: p.f.m3 }))),
          score: over.reduce((a, p) => a + 10 + Math.max(0, p.f.height_cm - spec.max_height_cm), 0),
          problems: over.map((p) => `P${p.no} は高さ約${p.f.height_cm}cm・${p.f.kg}kg で、上限（${spec.max_height_cm}cm・${max}kg）を超えます`),
        };
      };
      const talk: Talk[] = (Array.isArray(body.talk) ? body.talk : []).slice(-6).map((t: Record<string, unknown>) => ({
        role: t?.role === "agent" ? "agent" as const : "person" as const, text: String(t?.text ?? "").slice(0, 600),
      })).filter((t) => t.text);
      const mix = mixesCodes(settings);
      const prompt = askAgentPrompt({
        mix,
        message, talk, made: body.made ? String(body.made).slice(0, 1500) : null, lines: input, now: look(put).text,
        rulesMd: known.rules.body_md ?? "", lessons: known.lessons, examples: known.examples.slice(0, 2), constraints, pallet: { spec, plan },
      });
      const work = (ai: "gemini" | "claude", key: Awaited<ReturnType<typeof claudeKey>>, until: number) =>
        runAgent({
          prompt, start: put, look, mix: mayMix(message) || (mix && "merge"), until: until - 30_000,
          ask: (t) => beforeDeadline(
            ai === "gemini"
              ? geminiLight([{ text: t }], AGENT_SCHEMA, "packing_ask", true)
              : claudeJson(key!, t, AGENT_JSON_SCHEMA, "packing_ask", until - Date.now()),
            until,
          ),
        });
      // Gemini first; Claude when it could not and there is a key for it.
      let got: Awaited<ReturnType<typeof work>>;
      try {
        got = await work("gemini", null, started + 80_000);
      } catch (e) {
        const key = await claudeKey();
        if (!key) throw e;
        got = await work("claude", key, started + PACKING_DEADLINE_MS);
      }
      return json({
        data: {
          reply: got.reply, moves: got.moves, skipped: got.skipped, lesson: got.lesson, rounds: got.rounds,
          pallets: got.pallets.map((p) => ({ no: p.no, lines: p.lines })),
        },
      });
    }

    return json({ message: "mode is required" }, 400);
  } catch (e) {
    return json({ message: String((e as Error)?.message ?? e), ai_failure: lightFailure() }, 502);
  }
});
