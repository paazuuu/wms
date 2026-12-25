// 仕入れ案件の読み取り (0235): a document of one step — the inquiry, the
// supplier's answer, our reply, the confirmation, the delivery note — read
// into lines with the count that step speaks of.
//
//   POST /procurement-read {kind, file_name, rows?: string[][]}
//        (a spreadsheet the app has read) or {kind, file_name, mime,
//        file_base64} (a PDF or a picture)
//     → {data: {header, lines, wish_date, ai_failure, harness}} — read with
//        the reading harness (0252: rules the AI follows, kept in versions);
//        when the result fails a check, harness² (Propose–Probe–Compose): an
//        edit of the rules in how to work (INV) and in what a practitioner
//        knows (DOM) is proposed and tried on the same file, and the read
//        with the fewest problems kept. [harness]: {version, run_id, chosen,
//        tried, base_score, score, problems}. With [expect] (the case's
//        products: [{no, jan, code, maker, name, qty}], 0253) each line is
//        matched to one of them (match_no) and given what the case knows.
//        With [job] (0256) each step is reported as it is done
//        (ai_progress_add), for the app's work log. A sheet whose headings
//        say what each column is is read by them, without the AI (0257,
//        [source] "table"); otherwise the AI reads it, and the JAN of each
//        line's row is put back when it left it out. Each line keeps its
//        sheet row (row_no); [unread_rows]: rows with a 品番 or a JAN no
//        line came from.
//   POST /procurement-read {kind: "confirm", file_name, mime: "message/rfc822",
//        file_base64, expect: [{no, jan, code, maker, name, cls, note, qty,
//        delivered}]} — a mail downloaded from Gmail (.eml): what it says
//        applied to the case's lines, so every line comes back with its final
//        count; [mail]: {subject, from, to, date, body, summary, unmatched,
//        changed, attachments_unread}.
//   With [strong] (0259) the knowledge and codes_by_jan modes ask the web
//   with AI設定's model for documents (stronger than the light one), and
//   ask again for a 品番 looked for lately and not found. A row is asked of
//   it once per check of a file (the app's limit, so it cannot go round
//   and round), and again only when a person asks for that row; what it
//   did not find is kept as a record (0260) but no longer stops it (0272).
//   Before the AI, the shops' listings are asked
//   (Yahoo!ショッピング, when YAHOO_SHOPPING_APP_ID is set; source "shop").
//   POST /procurement-read {mode: "codes_by_jan", items: [{index, jan, code, maker, name}]}
//     → {data: {results: [{index, code, name, maker, source, url, match, miss}], pending}} —
//        品番（JANから） (0257): the 品番 each JAN belongs to, known first, then
//        the web; [match] the file's 品番 against it.
//   POST /procurement-read {mode: "find_jans", items: [{index, code, maker, name}]}
//     → {data: {results: [{index, jan, source, url, note, miss, name}], pending}} —
//        the JAN each 品番 has (0238), to set beside the JAN the file gave;
//        what is left [pending] is asked for again.
//   POST /procurement-read {mode: "knowledge", items: [{index, code, maker, name, jan, file_jan}]}
//        (0261: [file_jan] the file's JAN — a catalog line found by the name
//        with it shows the file right; the lines found are hints to the AI)
//     → {data: {results: [{index, jan, name, maker, weight_g, width_mm, depth_mm,
//        height_mm, size_text, catalog, page, source_url, sources, note, miss}],
//        pending}} — 商品ナレッジ (0246): what is known, then the catalogs,
//        then the web for what is missing; all of it kept for next time.
//   POST /procurement-read {mode: "fetch_pdf", url, year, maker?, name?}
//     → {data: {catalog_file_id, storage_path, file_name}} — a PDF catalog
//        taken from the web into the catalog folder (0240), and remembered
//        as a source of the knowledge; the app then reads its JANs.
//   POST /procurement-read {mode: "english", names: string[]}
//     → {data: {names: (string | null)[]}} — English general names for the
//        invoice that goes with a shipment.
//
// Reading keeps nothing: the app shows the lines to check, then records the step.
import { callerMay, callerRpc, geminiLight, geminiSearchLight, lightBegin, lightFailure } from "../_shared/ai_light.ts";
import { fetchableUrl, findKnowledge } from "../_shared/knowledge_find.ts";
import { findJans } from "../_shared/pc_jan_find.ts";
import { findCodesByJan } from "../_shared/jan_reverse.ts";
import { shopKey, yahooShop } from "../_shared/shop_jan.ts";
import {
  acceptEdit, type HCandidate, HARNESS_EDIT_SCHEMA, harnessSection, hFailing, hHasError, hScore, pickBest, proposeEditPrompt,
  readChecks,
} from "../_shared/harness.ts";
import {
  COLUMN_PLAN_SCHEMA, columnPlanPrompt, columnProfiles, contentChecks, ENGLISH_SCHEMA, englishPrompt, expectSection, fillFromExpect, guardColumns, hasCount,
  headerByContent, jansFromRows, PC_KINDS, PC_SCHEMA, pcPrompt, rowsToText, sheetBillHeader, sheetRowsOf, tableHeads, tableRead, tidyAnswer, tidyColumnPlan, tidyEnglish,
  wishDateFromName,
} from "../_shared/procurement_read.ts";
import { parseEml } from "../_shared/eml.ts";
import { applyMail, MAIL_SCHEMA, type MailBase, mailPrompt } from "../_shared/pc_mail.ts";
import type { PcExpect, PcKind } from "../_shared/procurement_read.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

const MAX_PDF = 80 * 1024 * 1024;
/** Pictures and PDFs attached to a mail that the AI is shown, at most. */
const MAIL_ATTACHMENTS = 5;

/** A mail (.eml) about the order read as the 正式発注 (ステップ④): every line
 * of the case with its final count, and the mail itself to check against. */
async function readMail(body: Record<string, unknown>, say: (state: "running" | "done" | "info", text: string) => Promise<unknown>) {
  const mail = parseEml(Uint8Array.from(atob(String(body.file_base64)), (c) => c.charCodeAt(0)));
  const base = (Array.isArray(body.expect) ? body.expect : [])
    .filter((e): e is MailBase => !!e && typeof e === "object" && Number.isFinite(Number((e as MailBase).no)))
    .slice(0, 400)
    .map((e) => ({ ...e, no: Number(e.no) }));
  if (!mail.text) return json({ message: "eml_no_text" }, 422);
  if (!base.length) return json({ message: "eml_no_lines" }, 400);
  await say("done", `メールを開きました（件名: ${mail.subject || "なし"}・本文 ${mail.text.length} 字）`);
  const shown = mail.attachments.filter((a) => /^(image\/(png|jpeg|webp|heic)|application\/pdf)$/.test(a.mime)).slice(0, MAIL_ATTACHMENTS);
  const notShown = mail.attachments.filter((a) => !shown.includes(a));
  const parts: unknown[] = [{ text: mailPrompt(mail, base) }];
  for (const a of shown) {
    let bin = "";
    for (let i = 0; i < a.bytes.length; i += 0x8000) bin += String.fromCharCode(...a.bytes.subarray(i, i + 0x8000));
    parts.push({ inline_data: { mime_type: a.mime, data: btoa(bin) } });
  }
  await say("running", `AIがメールの指示を、この案件の明細 ${base.length} 件に当てはめています`);
  const raw = await geminiLight(parts, MAIL_SCHEMA, "pc_mail", true);
  const out = applyMail(base, raw);
  await say("done", `${out.changed} 件の明細に指示がありました（ほかは予定通り）`);
  for (const u of out.unmatched) await say("info", `明細に当てはまらない指示: ${u}`);
  await say("done", "読み取りが終わりました");
  return json({
    data: {
      header: { supplier: null, doc_date: null, class_code: null, title: mail.subject || null, invoice_no: null, amount: null },
      lines: out.lines, wish_date: null, ai_failure: lightFailure(), matched: base.length, source: "mail", unread_rows: [],
      mail: {
        subject: mail.subject, from: mail.from, to: mail.to, date: mail.date, body: mail.text,
        summary: typeof raw.summary === "string" ? raw.summary.slice(0, 600) : null,
        unmatched: out.unmatched, changed: out.changed, attachments_unread: notShown.map((a) => a.name),
      },
    },
  });
}

/** A PDF catalog from the web kept in the catalog folder, as the person
 * calling (who must be allowed to keep catalogs). */
async function fetchPdf(req: Request, body: Record<string, unknown>): Promise<Response> {
  if (!(await callerMay(req, "catalog_can_edit"))) return json({ message: "not permitted: catalog edit required" }, 403);
  const u = fetchableUrl(String(body.url ?? ""));
  if (!u) return json({ message: "knowledge_bad_url" }, 400);
  const year = Number(body.year) >= 2000 && Number(body.year) <= 2100 ? Number(body.year) : new Date().getFullYear();
  let res: Response;
  try {
    res = await fetch(u, { redirect: "follow", signal: AbortSignal.timeout(90_000) });
  } catch (e) {
    return json({ message: `fetch_failed: ${String((e as Error)?.message ?? e).slice(0, 200)}` }, 502);
  }
  if (!res.ok) return json({ message: `fetch_failed: HTTP ${res.status}` }, 502);
  if (Number(res.headers.get("content-length") ?? 0) > MAX_PDF) return json({ message: "pdf_too_large" }, 413);
  const bytes = new Uint8Array(await res.arrayBuffer());
  if (bytes.length > MAX_PDF) return json({ message: "pdf_too_large" }, 413);
  if (!(bytes[0] === 0x25 && bytes[1] === 0x50 && bytes[2] === 0x44 && bytes[3] === 0x46)) return json({ message: "not_a_pdf" }, 415);
  const last = decodeURIComponent(u.pathname.split("/").pop() || "catalog.pdf");
  const fileName = /\.pdf$/i.test(last) ? last : `${last || "catalog"}.pdf`;
  const path = `${year}/${Date.now()}_${fileName.replace(/[^\w.\-]/g, "_")}`;
  const base = Deno.env.get("SUPABASE_URL") ?? "";
  const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
  const up = await fetch(`${base}/storage/v1/object/catalog-files/${path}`, {
    method: "POST",
    headers: { apikey: service, Authorization: `Bearer ${service}`, "Content-Type": "application/pdf" },
    body: bytes,
  });
  if (!up.ok) return json({ message: `upload_failed: ${(await up.text()).slice(0, 200)}` }, 502);
  const id = await callerRpc(req, "catalog_file_save", {
    p: {
      year, maker: body.maker ?? null, name: body.name ?? fileName.replace(/\.pdf$/i, ""), note: `URL: ${u.href}`,
      file_name: fileName, storage_path: path, file_size: bytes.length, content_type: "application/pdf",
    },
  });
  if (typeof id !== "number") return json({ message: "catalog_file_save failed" }, 502);
  await callerRpc(req, "knowledge_source_add", { p: { url: u.href, kind: "pdf", maker: body.maker ?? null, catalog_file_id: id } });
  return json({ data: { catalog_file_id: id, storage_path: path, file_name: fileName } });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ message: "not found" }, 404);
  lightBegin("procurement-read");
  try {
    if (!(await callerMay(req, "pc_can_view"))) return json({ message: "not permitted: purchase_order.view required" }, 403);
    const body = await req.json().catch(() => ({})) as Record<string, unknown>;
    // The rows the light model did not find, asked again of a stronger one (0259).
    const strong = body.strong === true;
    const shop = yahooShop(Deno.env.get("YAHOO_SHOPPING_APP_ID"));
    // For the stronger AI: nothing is held back any more (0272) — the app
    // asks it about a row once per file, and again only when a person asks.
    // What it does not find is still kept as a record (0260).
    const gaveUp = (_kind: "code" | "jan", _keyed: { index: number; key: string }[]) => Promise.resolve(new Set<number>());
    const giveUp = async (kind: "code" | "jan", keys: string[]) => {
      if (strong && keys.length) await callerRpc(req, "ai_strong_mark", { p_kind: kind, p_keys: keys });
    };
    if (body.mode === "find_jans") {
      const items = (Array.isArray(body.items) ? body.items : [])
        .filter((i): i is Record<string, unknown> => !!i && typeof i === "object")
        .map((i, n) => ({
          index: Number.isFinite(Number(i.index)) ? Number(i.index) : n,
          code: String(i.code ?? "").slice(0, 80),
          maker: i.maker ? String(i.maker).slice(0, 80) : null,
          name: i.name ? String(i.name).slice(0, 200) : null,
        }))
        .slice(0, 200);
      const out = await findJans(items, {
        rpc: (name, b) => callerRpc(req, name, b),
        search: (prompt) => geminiSearchLight(prompt, "pc_jan_lookup"),
      });
      return json({ data: { ...out, ai_failure: lightFailure() } });
    }
    if (body.mode === "knowledge") {
      const items = (Array.isArray(body.items) ? body.items : [])
        .filter((i): i is Record<string, unknown> => !!i && typeof i === "object")
        .map((i, n) => ({
          index: Number.isFinite(Number(i.index)) ? Number(i.index) : n,
          code: String(i.code ?? "").slice(0, 80),
          maker: i.maker ? String(i.maker).slice(0, 80) : null,
          name: i.name ? String(i.name).slice(0, 200) : null,
          jan: i.jan ? String(i.jan).replace(/[^0-9]/g, "").slice(0, 14) : null,
          file_jan: i.file_jan ? String(i.file_jan).replace(/[^0-9]/g, "").slice(0, 14) : null,
        }))
        .slice(0, 200);
      const noWeb = await gaveUp("code", items.map((i) => ({ index: i.index, key: shopKey(i.code) })));
      const out = await findKnowledge(items, {
        rpc: (name, b) => callerRpc(req, name, b),
        search: (prompt) => geminiSearchLight(prompt, strong ? "pc_knowledge_strong" : "pc_knowledge", strong),
      }, strong ? 6 : 8, strong ? 6 : 4, strong, { shop, noWeb });
      await giveUp("code", out.results.filter((r) => out.asked.includes(r.index) && !r.jan && r.miss !== "error")
        .map((r) => shopKey(items.find((i) => i.index === r.index)?.code)));
      return json({ data: { ...out, ai_failure: lightFailure() } });
    }
    if (body.mode === "codes_by_jan") {
      const items = (Array.isArray(body.items) ? body.items : [])
        .filter((i): i is Record<string, unknown> => !!i && typeof i === "object")
        .map((i, n) => ({
          index: Number.isFinite(Number(i.index)) ? Number(i.index) : n,
          jan: String(i.jan ?? "").replace(/[^0-9]/g, "").slice(0, 14),
          code: i.code ? String(i.code).slice(0, 80) : null,
          maker: i.maker ? String(i.maker).slice(0, 80) : null,
          name: i.name ? String(i.name).slice(0, 200) : null,
        }))
        .slice(0, 300);
      const noWeb = await gaveUp("jan", items.map((i) => ({ index: i.index, key: i.jan })));
      const out = await findCodesByJan(items, {
        rpc: (name, b) => callerRpc(req, name, b),
        search: (prompt) => geminiSearchLight(prompt, strong ? "pc_code_by_jan_strong" : "pc_code_by_jan", strong),
      }, strong ? 6 : 8, strong ? 6 : 4, { shop, noWeb });
      await giveUp("jan", out.results.filter((r) => out.asked.includes(r.index) && !r.code && r.miss !== "error")
        .map((r) => items.find((i) => i.index === r.index)?.jan ?? "").filter((j) => j));
      return json({ data: { ...out, ai_failure: lightFailure() } });
    }
    if (body.mode === "fetch_pdf") {
      return await fetchPdf(req, body);
    }
    if (body.mode === "english") {
      const names = (Array.isArray(body.names) ? body.names : []).map((v) => String(v ?? "")).slice(0, 300);
      if (names.length === 0) return json({ data: { names: [] } });
      // The names ours are called by already (0309), so one kind of goods has
      // one Description.
      const tree = await callerRpc(req, "goods_tree", {}).catch(() => null) as { kinds?: { name_en?: string }[] } | null;
      const known = (tree?.kinds ?? []).map((k) => String(k.name_en ?? "")).filter(Boolean);
      const raw = await geminiLight([{ text: englishPrompt(names, known) }], ENGLISH_SCHEMA, "pc_english", false);
      return json({ data: { names: tidyEnglish(raw, names.length), ai_failure: lightFailure() } });
    }
    const kind = String(body.kind ?? "") as PcKind;
    if (!PC_KINDS.includes(kind)) return json({ message: "kind is required" }, 400);
    const fileName = String(body.file_name ?? "").slice(0, 300);
    const started = Date.now();
    const rows = Array.isArray(body.rows) ? body.rows as unknown[][] : null;
    const text = rows ? rowsToText(rows) : "";
    if (rows && !text) return json({ message: "rows are empty" }, 400);
    if (!rows && !(typeof body.file_base64 === "string" && body.file_base64.length > 0)) {
      return json({ message: "rows or file_base64 is required" }, 400);
    }
    const mime = String(body.mime ?? "application/pdf");
    // Each step, reported for the app's work log (0256).
    const job = typeof body.job === "string" && /^[A-Za-z0-9_-]{8,64}$/.test(body.job) ? body.job : null;
    const say = (state: "running" | "done" | "failed" | "info", text: string) =>
      job ? callerRpc(req, "ai_progress_add", { p_job: job, p_state: state, p_text: text }) : Promise.resolve(null);
    if (!rows && mime === "message/rfc822") {
      if (kind !== "confirm") return json({ message: "eml_confirm_only" }, 400);
      return await readMail(body, say);
    }
    await say("done", rows ? `表を受け取りました（${rows.length} 行）` : `書類を受け取りました（${mime.includes("pdf") ? "PDF" : "画像"}）`);
    // The products of the case, to match the lines to (0253).
    const expect: PcExpect[] = (Array.isArray(body.expect) ? body.expect : [])
      .filter((e): e is Record<string, unknown> => !!e && typeof e === "object" && Number.isFinite(Number((e as Record<string, unknown>).no)))
      .slice(0, 400)
      .map((e) => ({
        no: Number(e.no),
        jan: e.jan ? String(e.jan).slice(0, 14) : null,
        code: e.code ? String(e.code).slice(0, 80) : null,
        maker: e.maker ? String(e.maker).slice(0, 80) : null,
        name: e.name ? String(e.name).slice(0, 120) : null,
        qty: Number.isFinite(Number(e.qty)) ? Number(e.qty) : null,
      }));
    // The reading harness: the rules the AI follows, learnt over time.
    const harness = await callerRpc(req, "ai_harness_current", { p_kind: "order_read" }) as { version?: number; body_md?: string } | null;
    if (harness?.version) await say("info", `読み取りの決まり v${harness.version} を使います`);
    if (expect.length) await say("info", `照合の候補: この案件で発注した商品 ${expect.length} 件`);
    // A sheet whose headings say what each column is: read by them, at once,
    // nothing left out (0257).
    // Before it is copied, the columns are thought over (0274): the AI looks
    // at each heading and what is under it, and says which is the maker's
    // 品番, which a wholesaler's own code, which the JAN, the count …; a
    // plan that does not hold to what the values are is put right.
    // The heading row by its words, else by what is under it: either way the
    // AI and the checks say what each column is — none by its place.
    const heads = rows ? (tableHeads(rows, kind) ?? headerByContent(rows)) : null;
    let plan = heads;
    if (rows && heads) {
      const profiles = columnProfiles(rows, heads.h);
      await say("running", "AIが見出しと各列の中身（先頭の行）を見て、どの列が何かを判断しています");
      let aiCol: Record<string, number> | null = null;
      try {
        const raw = await geminiLight([{ text: columnPlanPrompt(profiles, kind) }], COLUMN_PLAN_SCHEMA, "pc_column_plan", false);
        const t = tidyColumnPlan(raw, profiles);
        // The AI's plan kept with its count even when it named no 品番 or JAN
        // (a 商品コード of JANs taken for a wholesaler's code): the guard below
        // finds the JAN by what the column holds (0295).
        if (hasCount(t.col)) aiCol = t.col;
        for (const w of t.why) await say("info", w);
      } catch (e) {
        await say("info", `AIで列を判断できなかったので見出しで割り当てます（${String((e as Error)?.message ?? e).slice(0, 120)}）`);
      }
      const g = guardColumns(aiCol ?? heads.col, profiles);
      for (const w of g.notes) await say("info", w);
      if ((g.col.code !== undefined || g.col.jan !== undefined) && hasCount(g.col)) plan = { h: heads.h, col: g.col };
    }
    const table = rows && plan ? tableRead(rows, kind, plan) : null;
    if (rows && table) {
      const word: Record<string, string> = {
        code: "品番", jan: "JAN", maker: "メーカー", name: "品名", cls: "識別", qty: "数量", price: "単価", amount: "金額", pack: "入数", note: "備考", cases: "箱の数",
      };
      const cols = Object.entries(table.columns).map(([k, i]) => `${word[k] ?? k}=${String.fromCharCode(65 + i)}列`).join("・");
      await say("done", `${table.header_row} 行目を見出しとして、判断した列のとおりに写しました（${cols}）`);
      if (table.extra_columns.length) {
        await say("info", `この段階で使わない列は裏に保存します: ${table.extra_columns.slice(0, 8).join("・")}`);
      }
      const judged = contentChecks(fillFromExpect(table.lines, expect));
      const lines = judged.lines;
      const tChecks = [
        ...readChecks(lines, kind, rows),
        // The sheet as a whole (0328): its own total, answers left open …
        ...table.notes.map((message, i) => ({ id: `sheet${i}`, ok: false, severity: "warn" as const, message })),
      ];
      await say("done", `${lines.length} 行を読み取りました（Excel ${lines[0].row_no}〜${lines[lines.length - 1].row_no} 行目）`);
      for (const c of hFailing(tChecks)) await say(c.severity === "error" ? "failed" : "info", `チェック: ${c.message}`);
      if (!hFailing(tChecks).length) await say("done", "チェック: 問題なし（明細・数量・JAN・重なり・読み漏れ）");
      // 中身の判定 (0279): the file's own values, row by row.
      for (const n of judged.notes) await say("failed", n);
      if (!judged.flagged) await say("done", "中身の判定: JANの桁・チェック桁・JANと品番の重なりに問題なし");
      const { unread } = sheetRowsOf(lines, rows);
      await say("done", "読み取りが終わりました");
      return json({
        data: {
          // A bill's number, day and amount asked, by the sheet's labels (0315).
          header: kind === "invoice"
            ? sheetBillHeader(rows, table.header_row - 1, [table.columns.code, table.columns.jan].filter((c) => c !== undefined))
            : { supplier: null, doc_date: null, class_code: null, title: null, invoice_no: null, amount: null },
          lines, wish_date: wishDateFromName(fileName), ai_failure: lightFailure(), source: "table", unread_rows: unread, matched: 0,
          harness: {
            version: harness?.version ?? null, run_id: null, chosen: "base", tried: 0, base_score: hScore(tChecks), score: hScore(tChecks),
            problems: hFailing(tChecks).map((c) => ({ severity: c.severity, message: c.message })),
          },
        },
      });
    }
    let unread: number[] = [];
    const readWith = async (md: string | null) => {
      const prompt = pcPrompt(kind, fileName) + expectSection(expect) + harnessSection(md, harness?.version, "当社の読み取りの決まり");
      // A sheet goes to the model for documents too: a light model drops
      // long numbers (the JANs) from a long table.
      const raw = rows
        ? await geminiLight([{ text: prompt + "\n\n表（タブ区切り）:\n" + text }], PC_SCHEMA, "pc_rows", true)
        : await geminiLight([{ text: prompt }, { inline_data: { mime_type: mime, data: body.file_base64 } }], PC_SCHEMA, "pc_document", true);
      const t = tidyAnswer(raw);
      let ls = fillFromExpect(t.lines, expect);
      if (rows) {
        // Each line's sheet row, the JAN of that row when the AI left it out,
        // and the rows no line came from.
        const located = sheetRowsOf(ls, rows);
        ls = jansFromRows(located.lines, rows);
        unread = located.unread;
      }
      return { header: t.header, lines: ls };
    };
    await say("running", rows ? "AIが表の明細を1行ずつ読み取っています" : "AIが書類（PDF・画像）から明細を読み取っています");
    let read = await readWith(harness?.body_md ?? null);
    const matchedOf = (ls: { match_no?: number | null }[]) => ls.filter((l) => l.match_no != null).length;
    await say("done", `${read.lines.length} 行を読み取りました` +
      (expect.length ? `（発注した商品と照合 ${matchedOf(read.lines)} 行・発注外 ${read.lines.length - matchedOf(read.lines)} 行）` : ""));
    const baseChecks = readChecks(read.lines, kind, rows ?? undefined);
    const baseFailing = hFailing(baseChecks);
    if (!baseFailing.length) await say("done", "チェック: 問題なし（明細・数量・JAN・重なり・読み漏れ）");
    for (const c of baseFailing) await say(c.severity === "error" ? "failed" : "info", `チェック: ${c.message}`);
    let checks = baseChecks;
    let chosen = "base";
    let tried = 0;
    let runId: number | null = null;
    // harness²: only when a check fails, there is a harness to edit, time
    // is left, and the app has not asked not to.
    if (hHasError(baseChecks) && harness?.body_md && body.harness !== false && Date.now() - started < 60000) {
      const evidence = [
        `## このファイル\nファイル名: ${fileName}\n書類の種類: ${kind}`,
        rows ? `## 表（はじめの 80 行・タブ区切り）\n${text.split("\n").slice(0, 80).join("\n")}` : "## 表\n（PDF・画像のため本文は省略）",
        `## いまの決まりで読んだ結果（${read.lines.length} 行のうち はじめの 30 行）\n` +
          read.lines.slice(0, 30).map((l, i) =>
            `${i + 1}. ${[l.jan_code, l.product_code, l.name, l.maker, l.wished_qty ?? l.available_qty ?? l.confirmed_qty ?? l.delivered_qty]
              .map((v) => v ?? "-").join(" / ")}`
          ).join("\n"),
      ].join("\n\n");
      await say("running", "harness²: 決まりの直しを考えています（手順 INV・実務の知識 DOM）");
      const work = `仕入れの書類（${kind}）を読み取り、明細を1行も漏らさず、正しい列から読むこと。`;
      const dims = ["INV", "DOM"] as const;
      const props = await Promise.all(dims.map((dim) =>
        geminiLight([{ text: proposeEditPrompt({ dim, work, harnessMd: harness.body_md!, evidence, failing: hFailing(baseChecks) }) }],
          HARNESS_EDIT_SCHEMA, `harness_${dim.toLowerCase()}`, false).catch(() => ({ keep_base: true }))
      ));
      const edits = props.map((r, i) => ({
        label: (i === 0 ? "inv" : "dom") as "inv" | "dom",
        md: acceptEdit(harness.body_md!, r as Record<string, unknown>),
        keep_base: (r as Record<string, unknown>).keep_base === true,
        rationale: typeof (r as Record<string, unknown>).rationale === "string" ? String((r as Record<string, unknown>).rationale).slice(0, 600) : null,
      }));
      await say("done", `harness²: 直しの案 ${edits.filter((e) => e.md).length} 件（直す必要なし ${edits.filter((e) => e.keep_base).length} 件）`);
      if (edits.some((e) => e.md)) await say("running", "harness²: 直した決まりで同じファイルを読み直しています");
      const probes = await Promise.all(edits.map((e) => (e.md ? readWith(e.md).catch(() => null) : Promise.resolve(null))));
      const cands: (HCandidate & { read?: typeof read })[] = [
        { label: "base", score: hScore(baseChecks), checks: baseChecks, read },
        ...edits.map((e, i) => {
          const r = probes[i];
          const c = r ? readChecks(r.lines, kind, rows ?? undefined) : undefined;
          return { label: e.label, score: c ? hScore(c) : null, checks: c, keep_base: e.keep_base, harness_md: e.md, rationale: e.rationale, read: r ?? undefined };
        }),
      ];
      tried = edits.filter((e) => e.md).length;
      const best = pickBest(cands);
      chosen = best.label;
      if (best.read) read = best.read;
      checks = best.checks ?? baseChecks;
      const id = await callerRpc(req, "ai_harness_run_save", {
        p: {
          kind: "order_read", subject: fileName, harness_version: harness.version ?? null, chosen,
          base_score: hScore(baseChecks), best_score: hScore(checks),
          candidates: cands.map(({ read: _r, ...c }) => c),
        },
      });
      runId = typeof id === "number" ? id : null;
      await say("done", `harness²: ${chosen === "base" ? "今の決まりのままが一番" : `${chosen === "inv" ? "手順（INV）" : "実務の知識（DOM）"}の直しを採用`}` +
        `（問題点 ${hScore(baseChecks)} → ${hScore(checks)}）`);
    }
    // The rows no line came from, for the reading kept (harness² may have
    // read the file more than once).
    if (rows) unread = sheetRowsOf(read.lines, rows).unread;
    if (unread.length) await say("failed", `読み取れなかった行: Excel ${unread.slice(0, 10).join("・")} 行目（計 ${unread.length} 行）`);
    // 中身の判定 (0279): what the AI read, judged the same way.
    const judged = contentChecks(read.lines);
    for (const n of judged.notes) await say("failed", n);
    if (!judged.flagged) await say("done", "中身の判定: JANの桁・チェック桁・JANと品番の重なりに問題なし");
    const priced = read.lines.filter((l) => l.price_read != null).length;
    if (priced) await say("info", `単価: 丸めて読まれた ${priced} 行を、金額÷数量の割り切れる値に直しました（単価は丸めません）`);
    await say("done", "読み取りが終わりました");
    const { header } = read;
    const lines = judged.lines;
    return json({
      data: {
        header, lines, wish_date: wishDateFromName(fileName), ai_failure: lightFailure(),
        matched: lines.filter((l) => l.match_no != null).length, source: "ai", unread_rows: unread,
        harness: {
          version: harness?.version ?? null, run_id: runId, chosen, tried, base_score: hScore(baseChecks), score: hScore(checks),
          problems: hFailing(checks).map((c) => ({ severity: c.severity, message: c.message })),
        },
      },
    });
  } catch (e) {
    return json({ message: String((e as Error)?.message ?? e), ai_failure: lightFailure() }, 502);
  }
});
