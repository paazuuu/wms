import { assertEquals } from "jsr:@std/assert";
import { cartonPrompt, parseCarton } from "./carton_find.ts";

Deno.test("the outer carton asked for: the case, not the inner box", () => {
  const p = cartonPrompt({ code: "ABC-1", maker: "テスト文具", name: "テストペン" });
  for (const s of ["ABC-1", "テスト文具", "外箱", "内箱"]) assertEquals(p.includes(s), true, s);
});

Deno.test("only numbers that make sense are kept", () => {
  assertEquals(parseCarton("ABC-1", 'x {"pcs": "1000本", "l": 36.5, "w": "32", "h": 31, "kg": 12.3, "source_url": "https://example.com/a"} y'),
    { code: "ABC-1", pcs: 1000, l: 36.5, w: 32, h: 31, kg: 12.3, url: "https://example.com/a" });
  // A size without all three sides is no size.
  assertEquals(parseCarton("ABC-1", '{"pcs": 200, "l": 40, "w": null, "h": 30}'),
    { code: "ABC-1", pcs: 200, l: null, w: null, h: null, kg: null, url: null });
  assertEquals(parseCarton("ABC-1", '{"pcs": null, "l": null}'), null);
  assertEquals(parseCarton("ABC-1", "わかりません"), null);
});
