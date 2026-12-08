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
//        product's weight and size (the knowledge); kept as a proposal.
//   POST /packing-ai {mode: "decide", id, status: "adopted" | "rejected",
//        final?: {pallets, lines}, final_file_name?, final_path?}
//     → {data: {diff, review, rules_version}} — what a person decided. Taken
//        as changed: the differences weighed by the AI and the rules rewritten
//        as a new version; taken at all: kept as an example for the next.
import { callerMay, callerRpc, geminiLight, lightBegin, lightFailure } from "../_shared/ai_light.ts";
import {
  diffPacking, type Example, nextRules, PACKING_SCHEMA, type PLine, PROPOSAL_SCHEMA, proposalLines, proposePrompt,
  readPackingPrompt, REVIEW_SCHEMA, reviewPrompt, tidyPacking, tidyProposal,
} from "../_shared/packing_ai.ts";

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

function lines(v: unknown): PLine[] {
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
    };
  });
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
      const input = lines(body.lines).filter((l) => (l.qty ?? 0) > 0);
      if (!input.length) return json({ message: "lines are required" }, 400);
      // What the knowledge knows of each product's weight and size.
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
      const examples = (await rpc("packing_examples_for", {
        p: { codes: input.map((l) => l.product_code).filter(Boolean), makers: input.map((l) => l.maker).filter(Boolean), limit: 4 },
      }) ?? []) as Example[];
      const rules = (await rpc("packing_rules_current", {}) ?? {}) as { version?: number; body_md?: string };
      const constraints = body.constraints ? String(body.constraints).slice(0, 1000) : null;
      const raw = await geminiLight([{ text: proposePrompt({ lines: input, examples, rulesMd: rules.body_md ?? "", constraints }) }],
        PROPOSAL_SCHEMA, "packing_propose", true);
      const proposal = tidyProposal(raw, input);
      if (!proposal.pallets.length) return json({ message: "the AI gave no pallets", ai_failure: lightFailure() }, 502);
      const id = await rpc("packing_proposal_save", {
        p: {
          title: String(body.title ?? "").slice(0, 200) || "パッキング提案",
          order_id: body.order_id ?? null, order_file_name: body.order_file_name ?? null, order_path: body.order_path ?? null,
          input_lines: input, constraints, rationale: proposal.rationale,
          proposal: { pallets: proposal.pallets, warnings: proposal.warnings },
          example_ids: examples.map((e) => e.id), rules_version: rules.version ?? null,
        },
      });
      if (typeof id !== "number") return json({ message: "packing_proposal_save failed" }, 502);
      return json({
        data: {
          id, proposal: { pallets: proposal.pallets, warnings: proposal.warnings }, rationale: proposal.rationale,
          example_ids: examples.map((e) => e.id), rules_version: rules.version ?? null, ai_failure: lightFailure(),
        },
      });
    }

    if (body.mode === "decide") {
      const id = Number(body.id);
      const status = String(body.status ?? "");
      if (!Number.isFinite(id) || !["adopted", "rejected"].includes(status)) return json({ message: "id and status are required" }, 400);
      const got = await rpc("packing_proposal_get", { p_id: id }) as Record<string, unknown> | null;
      if (!got) return json({ message: "proposal not found" }, 404);
      if (got.status !== "proposed") return json({ message: "packing_already_decided" }, 409);
      const finalBody = body.final && typeof body.final === "object" ? body.final as Record<string, unknown> : null;
      if (status === "rejected" || !finalBody) {
        await rpc("packing_proposal_save", { p: { id, status } });
        return json({ data: { diff: null, review: null, rules_version: null } });
      }
      const final = lines(finalBody.lines);
      const proposed = proposalLines((got.proposal ?? {}) as { pallets?: never[] });
      const diff = diffPacking(proposed, final);
      let review: { summary: string; lessons: string[] } | null = null;
      let version: number | null = null;
      if (diff.changes.length > 0 || diff.pallets_final !== diff.pallets_proposed) {
        const rules = (await rpc("packing_rules_current", {}) ?? {}) as { version?: number; body_md?: string };
        const raw = await geminiLight([{
          text: reviewPrompt({
            diff, rulesMd: rules.body_md ?? "", rationale: got.rationale as string | null,
            lines: lines(got.input_lines), final,
          }),
        }], REVIEW_SCHEMA, "packing_review", true);
        const lessons = (Array.isArray(raw.lessons) ? raw.lessons : []).map((x) => String(x).trim()).filter(Boolean).slice(0, 12);
        review = { summary: String(raw.summary ?? "").trim(), lessons };
        const md = nextRules(rules.body_md ?? "", raw.rules_md, lessons, `提案#${id}（${got.title}）から`);
        if (md !== (rules.body_md ?? "")) {
          const v = await rpc("packing_rules_save", { p: { body_md: md, note: `提案#${id}「${got.title}」の見直しから`, proposal_id: id } });
          version = typeof v === "number" ? v : null;
        }
      }
      await rpc("packing_proposal_save", {
        p: {
          id, status, final: { pallets: finalBody.pallets ?? [], lines: final },
          final_file_name: body.final_file_name ?? null, final_path: body.final_path ?? null,
          diff, review, new_rules_version: version,
        },
      });
      return json({ data: { diff, review, rules_version: version, ai_failure: lightFailure() } });
    }

    return json({ message: "mode is required" }, 400);
  } catch (e) {
    return json({ message: String((e as Error)?.message ?? e), ai_failure: lightFailure() }, 502);
  }
});
