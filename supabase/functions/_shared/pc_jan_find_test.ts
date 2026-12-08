import { assertEquals } from "jsr:@std/assert";
import { findJans } from "./pc_jan_find.ts";

Deno.test("known JANs first, recent misses skipped, the web for the rest, a few at a time", async () => {
  const calls: string[] = [];
  const saved: unknown[] = [];
  const deps = {
    rpc: async (name: string, body: unknown) => {
      calls.push(name);
      if (name === "jans_by_code") return [{ key: 0, jan: "4909999000014", source: "library" }];
      if (name === "code_jan_recent_misses") return [2];
      if (name === "maker_jan_prefixes") return [];
      if (name === "code_jan_save") saved.push(...((body as { p: unknown[] }).p));
      return null;
    },
    search: async (prompt: string) =>
      prompt.includes("TN-3") ? '{"jan":"4909999000021","product_name":"テストペン 黒","confidence":0.9,"source_url":"https://e.example/tn3"}' : '{"jan":null}',
  };
  const out = await findJans([
    { index: 0, code: "TN-1" },
    { index: 1, code: "x" },
    { index: 2, code: "TN-2" },
    { index: 3, code: "TN-3", maker: "M" },
    { index: 4, code: "TN-4" },
    { index: 5, code: "TN-5" },
  ], deps, 2);
  const by = new Map(out.results.map((r) => [r.index, r]));
  assertEquals(by.get(0)?.source, "library");
  assertEquals(by.get(1)?.miss, "no_code");
  assertEquals(by.get(2)?.miss, "recent_miss");
  assertEquals([by.get(3)?.jan, by.get(3)?.source, by.get(3)?.url], ["4909999000021", "web", "https://e.example/tn3"]);
  assertEquals(by.get(3)?.name, "テストペン 黒");
  assertEquals(by.get(4)?.miss, "not_found");
  assertEquals(out.pending, [5]);
  assertEquals(saved.length, 2);
});
