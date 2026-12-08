// インボイスのAI提案 (0249).
//
//   POST /invoice-ai {mode: "read_invoice", file_name, rows?: string[][]} or
//        {mode: "read_invoice", file_name, mime, file_base64}
//     → {data: {header, lines}} — an invoice read (an example's, or the file
//        a person made from a proposal).
//   POST /invoice-ai {mode: "propose", title, lines, header?, constraints?,
//        shipment_id?, packing_file_name?, packing_path?}
//     → {data: {id, proposal: {header, lines, warnings}, rationale,
//        example_ids, rules_version}} — the AI's invoice for a shipment, from
//        what was written for the same 品番 before, the examples most like
//        it, the rules (Markdown, latest version) and the knowledge (names,
//        weights); kept as a proposal.
//   POST /invoice-ai {mode: "decide", id, status: "adopted" | "rejected",
//        final?: {header, lines}, final_file_name?, final_path?}
//     → {data: {diff, review, rules_version}} — what a person decided. Taken
//        as changed: the differences weighed by the AI and the rules rewritten
//        as a new version; taken at all: kept as an example for the next.
import { callerMay, callerRpc, geminiLight, lightBegin, lightFailure } from "../_shared/ai_light.ts";
import {
  diffInvoice, type IExample, type IHeader, type IHistory, type ILine, INVOICE_PROPOSAL_SCHEMA, INVOICE_SCHEMA,
  invoiceProposePrompt, invoiceReviewPrompt, readInvoicePrompt, tidyInvoice, tidyInvoiceProposal,
} from "../_shared/invoice_ai.ts";
import { nextRules, REVIEW_SCHEMA } from "../_shared/packing_ai.ts";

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

const str = (v: unknown, max: number) => (v === null || v === undefined || v === "" ? null : String(v).slice(0, max));
const num = (v: unknown) => (v === null || v === undefined || v === "" || !Number.isFinite(Number(v)) ? null : Number(v));

function lines(v: unknown): ILine[] {
  return (Array.isArray(v) ? v : []).filter((x) => x && typeof x === "object").slice(0, 400).map((x, i) => {
    const r = x as Record<string, unknown>;
    return {
      line_no: num(r.line_no) ?? i + 1,
      product_code: str(r.product_code, 80),
      jan_code: r.jan_code ? String(r.jan_code).replace(/[^0-9]/g, "").slice(0, 14) || null : null,
      name: str(r.name, 200),
      maker: str(r.maker, 80),
      name_en: str(r.name_en, 200),
      description_en: str(r.description_en, 200),
      hs_code: str(r.hs_code, 20),
      origin: str(r.origin, 40),
      qty: num(r.qty),
      unit: str(r.unit, 12),
      unit_price: num(r.unit_price),
      amount: num(r.amount),
      weight_g: num(r.weight_g),
      net_kg: num(r.net_kg),
      pallets: str(r.pallets, 60),
      class_code: str(r.class_code, 20),
    };
  });
}

function headerOf(v: unknown): IHeader {
  const h = (v && typeof v === "object" ? v : {}) as Record<string, unknown>;
  const out: Record<string, string | null> = {};
  for (const [k, x] of Object.entries(h)) out[k] = str(x, 300);
  return out as IHeader;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ message: "not found" }, 404);
  lightBegin("invoice-ai");
  try {
    if (!(await callerMay(req, "pc_can_view"))) return json({ message: "not permitted: purchase_order.view required" }, 403);
    const body = await req.json().catch(() => ({})) as Record<string, unknown>;
    const rpc = (name: string, b: unknown) => callerRpc(req, name, b);

    if (body.mode === "read_invoice") {
      const fileName = String(body.file_name ?? "").slice(0, 300);
      let raw: Record<string, unknown>;
      if (Array.isArray(body.rows)) {
        const text = rowsText(body.rows as unknown[][]);
        if (!text) return json({ message: "rows are empty" }, 400);
        raw = await geminiLight([{ text: readInvoicePrompt(fileName) + "\n\n表（タブ区切り）:\n" + text }], INVOICE_SCHEMA, "invoice_read", false);
      } else if (typeof body.file_base64 === "string" && body.file_base64.length > 0) {
        raw = await geminiLight([{ text: readInvoicePrompt(fileName) },
          { inline_data: { mime_type: String(body.mime ?? "application/pdf"), data: body.file_base64 } }], INVOICE_SCHEMA, "invoice_read", true);
      } else {
        return json({ message: "rows or file_base64 is required" }, 400);
      }
      return json({ data: { ...tidyInvoice(raw), ai_failure: lightFailure() } });
    }

    if (!(await callerMay(req, "packing_ai_can_edit"))) return json({ message: "not permitted: purchase_order.manage required" }, 403);

    if (body.mode === "propose") {
      const input = lines(body.lines).filter((l) => (l.qty ?? 0) > 0);
      if (!input.length) return json({ message: "lines are required" }, 400);
      // What the knowledge knows of each product: its name, weight, JAN, and
      // (from invoices taken, or a person) its English name, HS code, origin.
      const facts = await rpc("knowledge_lookup", {
        p: input.filter((l) => l.product_code || l.jan_code)
          .map((l) => ({ key: l.line_no, code: l.product_code ?? l.jan_code, maker: l.maker, jan: l.jan_code })),
      });
      for (const f of (Array.isArray(facts) ? facts : []) as Record<string, unknown>[]) {
        const l = input.find((x) => x.line_no === Number(f.key));
        if (!l) continue;
        l.weight_g ??= f.weight_g == null ? null : Number(f.weight_g);
        l.name ??= (f.name as string) ?? null;
        l.jan_code ??= (f.jan as string) ?? null;
        l.name_en ??= (f.name_en as string) ?? null;
        l.hs_code ??= (f.hs_code as string) ?? null;
        l.origin ??= (f.origin as string) ?? null;
      }
      const codes = input.map((l) => l.product_code).filter(Boolean);
      const history = (await rpc("invoice_code_history", { p: { codes } }) ?? []) as IHistory[];
      const examples = (await rpc("invoice_examples_for", {
        p: { codes, makers: input.map((l) => l.maker).filter(Boolean), limit: 3 },
      }) ?? []) as IExample[];
      const rules = (await rpc("invoice_rules_current", {}) ?? {}) as { version?: number; body_md?: string };
      const constraints = body.constraints ? String(body.constraints).slice(0, 1000) : null;
      const given = headerOf(body.header) as Record<string, unknown>;
      const raw = await geminiLight([{
        text: invoiceProposePrompt({ lines: input, given, examples, history, rulesMd: rules.body_md ?? "", constraints }),
      }], INVOICE_PROPOSAL_SCHEMA, "invoice_propose", true);
      const fallback: IHeader = { consignee: (given.destination as string) ?? null };
      const proposal = tidyInvoiceProposal(raw, input, fallback);
      const id = await rpc("invoice_proposal_save", {
        p: {
          title: String(body.title ?? "").slice(0, 200) || "インボイス提案",
          shipment_id: body.shipment_id ?? null, packing_file_name: body.packing_file_name ?? null, packing_path: body.packing_path ?? null,
          input_lines: input, input_header: given, constraints, rationale: proposal.rationale,
          proposal: { header: proposal.header, lines: proposal.lines, warnings: proposal.warnings },
          example_ids: examples.map((e) => e.id), rules_version: rules.version ?? null,
        },
      });
      if (typeof id !== "number") return json({ message: "invoice_proposal_save failed" }, 502);
      return json({
        data: {
          id, proposal: { header: proposal.header, lines: proposal.lines, warnings: proposal.warnings }, rationale: proposal.rationale,
          example_ids: examples.map((e) => e.id), rules_version: rules.version ?? null, ai_failure: lightFailure(),
        },
      });
    }

    if (body.mode === "decide") {
      const id = Number(body.id);
      const status = String(body.status ?? "");
      if (!Number.isFinite(id) || !["adopted", "rejected"].includes(status)) return json({ message: "id and status are required" }, 400);
      const got = await rpc("invoice_proposal_get", { p_id: id }) as Record<string, unknown> | null;
      if (!got) return json({ message: "proposal not found" }, 404);
      if (got.status !== "proposed") return json({ message: "invoice_already_decided" }, 409);
      const finalBody = body.final && typeof body.final === "object" ? body.final as Record<string, unknown> : null;
      if (status === "rejected" || !finalBody) {
        await rpc("invoice_proposal_save", { p: { id, status } });
        return json({ data: { diff: null, review: null, rules_version: null } });
      }
      const final = { header: headerOf(finalBody.header), lines: lines(finalBody.lines) };
      const prop = (got.proposal ?? {}) as Record<string, unknown>;
      const proposed = { header: headerOf(prop.header), lines: lines(prop.lines) };
      const diff = diffInvoice(proposed, final);
      let review: { summary: string; lessons: string[] } | null = null;
      let version: number | null = null;
      if (diff.changes.length > 0) {
        const rules = (await rpc("invoice_rules_current", {}) ?? {}) as { version?: number; body_md?: string };
        const raw = await geminiLight([{
          text: invoiceReviewPrompt({ diff, rulesMd: rules.body_md ?? "", rationale: got.rationale as string | null, final }),
        }], REVIEW_SCHEMA, "invoice_review", true);
        const lessons = (Array.isArray(raw.lessons) ? raw.lessons : []).map((x) => String(x).trim()).filter(Boolean).slice(0, 12);
        review = { summary: String(raw.summary ?? "").trim(), lessons };
        const md = nextRules(rules.body_md ?? "", raw.rules_md, lessons, `提案#${id}（${got.title}）から`);
        if (md !== (rules.body_md ?? "")) {
          const v = await rpc("invoice_rules_save", { p: { body_md: md, note: `提案#${id}「${got.title}」の見直しから`, proposal_id: id } });
          version = typeof v === "number" ? v : null;
        }
      }
      await rpc("invoice_proposal_save", {
        p: {
          id, status, final, final_file_name: body.final_file_name ?? null, final_path: body.final_path ?? null,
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
