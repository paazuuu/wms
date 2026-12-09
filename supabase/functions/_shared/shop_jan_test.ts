import { assertEquals } from "jsr:@std/assert";
import { codeFromHits, codeWords, janFromHits, nameHoldsCode, yahooShop } from "./shop_jan.ts";

const hit = (name: string, jan: string | null, seller = "テスト店") => ({ name, jan, url: `https://shop.example/${jan}`, seller });

Deno.test("a 品番 is found only as a word of its own in an item's name", () => {
  assertEquals(codeWords("パイロット 【TN-200B】 ボールペン(青) tn200b"), ["TN200B", "TN200B"]);
  assertEquals(nameHoldsCode("パイロット TN-200B ブルー", "TN-200B"), true);
  assertEquals(nameHoldsCode("パイロット TN200B", "tn-200b"), true);
  assertEquals(nameHoldsCode("パイロット TN-200BK ブラック", "TN-200B"), false); // another colour
  assertEquals(nameHoldsCode("TN-2", "TN-2"), false); // too short to tell
});

Deno.test("the JAN most items naming the 品番 give; none when two are as common", () => {
  const got = janFromHits("TN-200B", [
    hit("パイロット TN-200B 青", "4909999000021"),
    hit("TN-200B ボールペン", "4909999000021"),
    hit("TN-200BK 黒", "4909999000038"), // another product
    hit("TN-200B", "4909999000025"), // check digit wrong: not counted
    hit("TN-200B 別の店", null),
  ]);
  assertEquals([got?.jan, got?.votes, got?.of], ["4909999000021", 2, 2]);
  assertEquals(janFromHits("TN-200B", [hit("TN-200B", "4909999000021"), hit("TN-200B", "4909999000038")]), null);
  assertEquals(janFromHits("TN-200B", [hit("TN-300B", "4909999000021")]), null);
});

Deno.test("a JAN shows the file's 品番 right when an item with it names that 品番", () => {
  const hits = [hit("パイロット TN-100B 赤", "4909999000014")];
  assertEquals(codeFromHits("4909999000014", "TN-100B", hits)?.name, "パイロット TN-100B 赤");
  assertEquals(codeFromHits("4909999000014", "TN-900Z", hits), null);
  assertEquals(codeFromHits("4909999000014", null, hits), null);
});

Deno.test("Yahoo!ショッピング asked with the key, the maker then the 品番 alone; nothing without a key", async () => {
  assertEquals(yahooShop(null), null);
  const urls: string[] = [];
  const fetchFn = async (u: string) => {
    urls.push(u);
    const q = new URL(u).searchParams.get("query");
    const hits = q === "TN-200B" ? [{ name: "TN-200B ペン", janCode: "4909999000021", url: "https://s/1", seller: { name: "ビックカメラ" } }] : [];
    return new Response(JSON.stringify({ hits }), { status: 200 });
  };
  const shop = yahooShop("KEY", fetchFn, 0)!;
  const got = await shop.janOf("TN-200B", "テスト");
  assertEquals([got?.jan, got?.seller], ["4909999000021", "ビックカメラ"]);
  assertEquals(urls.map((u) => new URL(u).searchParams.get("query")), ["テスト TN-200B", "TN-200B"]);
  assertEquals(new URL(urls[0]).searchParams.get("appid"), "KEY");
});
