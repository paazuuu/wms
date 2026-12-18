import { assertEquals } from "jsr:@std/assert";
import { fetchableUrl, findKnowledge, knowledgePrompt, parseKnowledgeAnswer } from "./knowledge_find.ts";

Deno.test("what is known first; the web only for what is missing, and what it gave kept", async () => {
  const saved: Record<string, unknown>[] = [];
  const asked: string[] = [];
  const deps = {
    rpc: async (name: string, body: unknown) => {
      if (name === "knowledge_lookup") {
        return [
          { key: 0, code: "TN-1", jan: "4909999000014", weight_g: 12, sources: { jan: "knowledge", weight: "catalog" }, need_web: false },
          { key: 1, code: "TN-2", jan: "4909999000021", sources: { jan: "catalog" }, need_web: true },
          { key: 2, code: "TN-3", sources: {}, need_web: true },
          { key: 3, code: "TN-4", sources: {}, need_web: true },
          { key: 4, miss: "no_code" },
        ];
      }
      if (name === "knowledge_sites") return ["https://maker.example/products"];
      if (name === "knowledge_save") saved.push(...((body as { p: Record<string, unknown>[] }).p));
      return null;
    },
    search: async (prompt: string) => {
      asked.push(prompt);
      if (prompt.includes("品番: TN-2")) return '{"jan":"4909999000021","product_name":"ペン","weight_g":"8.5g","width_mm":10,"depth_mm":12,"height_mm":140}';
      if (prompt.includes("品番: TN-3")) return '{"jan":"4909999000038","product_name":"消しゴム","weight_g":null}';
      return '{"jan":null}';
    },
  };
  const out = await findKnowledge(
    [{ index: 0, code: "TN-1" }, { index: 1, code: "TN-2" }, { index: 2, code: "TN-3" }, { index: 3, code: "TN-4" }, { index: 4, code: "x" }],
    deps, 2);
  const by = new Map(out.results.map((r) => [r.index, r]));
  assertEquals([by.get(0)?.jan, by.get(0)?.sources.jan, by.get(0)?.weight_g], ["4909999000014", "knowledge", 12]);
  assertEquals([by.get(1)?.weight_g, by.get(1)?.size_text, by.get(1)?.sources.weight, by.get(1)?.sources.jan], [8.5, "10×12×140mm", "web", "catalog"]);
  assertEquals([by.get(2)?.jan, by.get(2)?.name, by.get(2)?.sources.jan], ["4909999000038", "消しゴム", "web"]);
  assertEquals(by.get(3)?.miss, "pending"); // over the limit: next call
  assertEquals(by.get(4)?.miss, "no_code");
  assertEquals(out.pending, [3]);
  assertEquals(asked.length, 2);
  assertEquals(asked[0].includes("https://maker.example/products"), true);
  assertEquals(asked[0].includes("JANコード（分かっている）: 4909999000021"), true);
  assertEquals(saved.map((s) => s.code), ["TN-2", "TN-3"]);
});

Deno.test("the AI's answer kept to what can be trusted", () => {
  assertEquals(parseKnowledgeAnswer('x {"jan":"4909999000015","weight_g":"abc"} y')?.jan, null);
  const a = parseKnowledgeAnswer('{"jan":"4909999000014","product_name":"ペン","weight_g":12.34,"width_mm":"10mm","depth_mm":5,"height_mm":140}');
  assertEquals([a?.jan, a?.weight_g, a?.size_text], ["4909999000014", 12.3, "10×5×140mm"]);
  assertEquals(parseKnowledgeAnswer("no json"), null);
  assertEquals(knowledgePrompt({ index: 0, code: "AB-1", maker: "M" }).includes("メーカー: M"), true);
});

Deno.test("only public https pages are fetched", () => {
  assertEquals(fetchableUrl("https://maker.example/catalog.pdf")?.hostname, "maker.example");
  assertEquals(fetchableUrl("http://maker.example/a.pdf"), null);
  assertEquals(fetchableUrl("https://127.0.0.1/a.pdf"), null);
  assertEquals(fetchableUrl("https://localhost/a.pdf"), null);
  assertEquals(fetchableUrl("not a url"), null);
});

Deno.test("asked again (a stronger model): a 品番 asked lately and not found goes to the web once more", async () => {
  const asked: string[] = [];
  const deps = {
    rpc: async (name: string, _b: unknown) => {
      if (name === "knowledge_lookup") {
        // TN-5 was asked of the web lately (need_web false) and has no JAN; TN-1 is known.
        return [
          { key: 0, code: "TN-5", jan: null, need_web: false },
          { key: 1, code: "TN-1", jan: "4909999000014", need_web: false },
        ];
      }
      if (name === "knowledge_sites") return [];
      return null;
    },
    search: async (prompt: string) => {
      asked.push(prompt);
      return '{"jan":"4909999000021"}';
    },
  };
  const items = [{ index: 0, code: "TN-5" }, { index: 1, code: "TN-1" }];
  const first = await findKnowledge(items, deps);
  assertEquals([asked.length, first.results[0].miss], [0, "not_found"]);
  const again = await findKnowledge(items, deps, 6, 3, true);
  assertEquals(asked.length, 1);
  assertEquals(asked[0].includes("品番: TN-5"), true);
  assertEquals([again.results[0].jan, again.results[0].sources.jan, again.results[1].jan], ["4909999000021", "web", "4909999000014"]);
});

Deno.test("the shops before the AI; an item the stronger AI gave up on is not asked again", async () => {
  const asked: string[] = [];
  const saved: Record<string, unknown>[] = [];
  const deps = {
    rpc: async (name: string, b: unknown) => {
      if (name === "knowledge_lookup") {
        return [{ key: 0, code: "TN-6", need_web: true }, { key: 1, code: "TN-7", need_web: true }, { key: 2, code: "TN-8", need_web: false }];
      }
      if (name === "knowledge_save") saved.push(...(b as { p: Record<string, unknown>[] }).p);
      if (name === "knowledge_sites") return [];
      return null;
    },
    search: async (prompt: string) => {
      asked.push(prompt);
      return '{"jan":null}';
    },
  };
  const shop = {
    janOf: async (code: string) =>
      code === "TN-6" ? { jan: "4909999000014", name: "ペン TN-6", url: "https://s/6", seller: "ビックカメラ", votes: 2, of: 2 } : null,
    codeOf: async () => null,
  };
  const out = await findKnowledge(
    [{ index: 0, code: "TN-6" }, { index: 1, code: "TN-7" }, { index: 2, code: "TN-8" }], deps, 6, 6, true, { shop, noWeb: new Set([2]) });
  const by = new Map(out.results.map((r) => [r.index, r]));
  assertEquals([by.get(0)?.jan, by.get(0)?.sources.jan], ["4909999000014", "shop"]);
  assertEquals(by.get(1)?.miss, "not_found");
  assertEquals(by.get(2)?.miss, "gave_up");
  assertEquals(asked.length, 1); // only TN-7 went to the AI
  assertEquals(asked[0].includes("品番: TN-7"), true);
  assertEquals(out.asked, [1]);
  assertEquals(saved.map((s) => [s.code, s.jan]), [["TN-6", "4909999000014"], ["TN-7", null]]);
});

Deno.test("the makers' catalogs by the name: the file's JAN on a line holding the name shows it right; other lines are hints", async () => {
  const asked: string[] = [];
  const deps = {
    rpc: async (name: string, _b: unknown) => {
      if (name === "knowledge_lookup") return [{ key: 0, code: "TN-9", need_web: true }, { key: 1, code: "TN-8", need_web: true }];
      if (name === "catalog_name_candidates") {
        return [
          { key: 0, candidates: [{ jan: "4909999000014", code: "TN9", line_text: "ペン 黒 0.5 TN9", catalog: "テスト総合カタログ", maker_match: true }] },
          { key: 1, candidates: [{ jan: "4909999000038", code: null, line_text: "ノート A5 青", catalog: "ノートカタログ", maker_match: true }] },
        ];
      }
      if (name === "knowledge_sites") return [];
      return null;
    },
    search: async (prompt: string) => {
      asked.push(prompt);
      return '{"jan":null}';
    },
  };
  const out = await findKnowledge([
    { index: 0, code: "TN-9", name: "ペン 黒 0.5", file_jan: "4909999000014" },
    { index: 1, code: "TN-8", name: "ノート A5 青", file_jan: "4909999000021" },
  ], deps);
  assertEquals([out.results[0].jan, out.results[0].sources.jan, out.results[0].catalog], ["4909999000014", "catalog", "テスト総合カタログ"]);
  assertEquals(out.results[1].jan, null);
  assertEquals(asked.length, 1); // only the second goes to the AI, with the catalog line as a hint
  assertEquals(asked[0].includes("JAN 4909999000038"), true);
  assertEquals(out.asked, [1]);
});

Deno.test("the outer carton is read when the catalog gives it (0290)", () => {
  const a = parseKnowledgeAnswer('{"jan": null, "carton": {"pcs": 1000, "l": 36.5, "w": 32, "h": "31cm", "kg": 12.3}, "confidence": 0.8}');
  assertEquals(a?.carton, { pcs: 1000, l: 36.5, w: 32, h: 31, kg: 12.3 });
  assertEquals(parseKnowledgeAnswer('{"jan": null, "carton": {"pcs": null, "l": null}}')?.carton, null);
  assertEquals(parseKnowledgeAnswer('{"jan": null}')?.carton, null);
});
