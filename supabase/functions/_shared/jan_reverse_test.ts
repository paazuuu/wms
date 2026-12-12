import { assert, assertEquals } from "jsr:@std/assert";
import { codeByJanPrompt, codeMatch, findCodesByJan, parseCodeAnswer } from "./jan_reverse.ts";

Deno.test("the 品番 found for a JAN against the file's", () => {
  assertEquals(codeMatch("BLN125-C", "BLN125C"), "same");
  assertEquals(codeMatch("BZN200SLA-A", "BZN200SLA"), "similar");
  assertEquals(codeMatch("XYZ-1", "BZN200SLA"), "different");
  assertEquals(codeMatch(null, "BZN200SLA"), null);
  assertEquals(parseCodeAnswer('答え {"product_code": "TN-100B", "product_name": "テスト商品", "source_url": "https://x.jp/a", "confidence": 0.9}')?.code, "TN-100B");
  assertEquals(parseCodeAnswer('{"product_code": "不明"}')?.code, null);
});

Deno.test("what is known first; the web only for the rest, a few at a time, and what it gave kept", async () => {
  const calls: string[] = [];
  const saved: unknown[] = [];
  const out = await findCodesByJan(
    [
      { index: 0, jan: "4909999000014", code: "TN-100B" },
      { index: 1, jan: "4909999000021", code: "TN-200B" },
      { index: 2, jan: "4909999000038", code: "TN-300B" },
    ],
    {
      rpc: async (name, b) => {
        calls.push(name);
        if (name === "code_jan_save") saved.push(b);
        return name === "pc_codes_by_jan"
          ? [{ key: 0, code: "TN-100B", source: "knowledge", match: "same" }, { key: 1, miss: "not_found" }, { key: 2, miss: "not_found" }]
          : null;
      },
      search: async (p) => (p.includes("4909999000021") ? '{"product_code": "TN-200B", "product_name": "B"}' : '{"product_code": null}'),
    },
    1,
  );
  assertEquals(out.results.map((r) => [r.code, r.source, r.match, r.miss]), [
    ["TN-100B", "knowledge", "same", null],
    ["TN-200B", "web", "same", null],
    [null, null, null, "pending"],
  ]);
  assertEquals(out.pending, [2]);
  assertEquals(saved.length, 1);
});

Deno.test("by the JAN: the shops before the AI; a JAN the stronger AI gave up on is not asked again", async () => {
  const asked: string[] = [];
  const deps = {
    rpc: async (name: string, _b: unknown) => (name === "pc_codes_by_jan" ? [] : null),
    search: async (p: string) => {
      asked.push(p);
      return '{"product_code": null}';
    },
  };
  const shop = {
    janOf: async () => null,
    codeOf: async (jan: string, code?: string | null) =>
      jan === "4909999000014" && code === "TN-100B" ? { name: "TN-100B 赤", jan, url: "https://s/1", seller: "ビックカメラ" } : null,
  };
  const out = await findCodesByJan([
    { index: 0, jan: "4909999000014", code: "TN-100B" },
    { index: 1, jan: "4909999000021", code: "TN-200B" },
    { index: 2, jan: "4909999000038", code: "TN-300B" },
  ], deps, 6, 6, { shop, noWeb: new Set([2]) });
  assertEquals([out.results[0].code, out.results[0].source, out.results[0].match], ["TN-100B", "shop", "same"]);
  assertEquals(out.results[1].miss, "not_found");
  assertEquals(out.results[2].miss, "gave_up");
  assertEquals(out.asked, [1]);
  assertEquals(asked.length, 1);
});

Deno.test("the search for a JAN's 品番 is not told the file's 品番 (it could only echo it back)", () => {
  const p = codeByJanPrompt({ index: 0, jan: "4909999000014", code: "ZZ-404-WR", maker: "ZEBRA" });
  assert(p.includes("4909999000014"));
  assert(!p.includes("ZZ-404-WR"));
});
