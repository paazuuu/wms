import { assert, assertEquals } from "jsr:@std/assert@1";
import { tidyAnswer, tradePrompt, type TradeQa } from "./trade_qa.ts";
import { TRADE_QA } from "./trade_qa_data.ts";

const list = TRADE_QA as TradeQa[];

Deno.test("the AI's copy is the app's list; every question has its points, source and the day it was read", async () => {
  assertEquals(list, JSON.parse(await Deno.readTextFile(new URL("../../../mobile/assets/data/trade_qa.json", import.meta.url))));
  assertEquals(new Set(list.map((x) => x.id)).size, list.length);
  for (const x of list) {
    assert(x.q && x.a.length && x.a.every((a) => a.trim()) && x.ask, x.id);
    assert(/^https:\/\/www\.(jetro|customs)\.go\.jp\//.test(x.url), x.id);
    assertEquals(x.url.includes("customs"), x.org === "customs");
    assert(/^\d{4}-\d{2}-\d{2}$/.test(x.checked) && (x.updated === null || /^\d{4}-\d{2}$/.test(x.updated)), x.id);
  }
});

Deno.test("what no source bears out is left out: no id, an id not known, a number of its own", () => {
  const got = tidyAnswer({
    points: [
      { text: "書類は5年間とっておきます。", ids: ["keep", "keep", "nowhere"] },
      { text: "書類は10年間とっておきます。", ids: ["keep"] },
      { text: "だいたい大丈夫です。", ids: [] },
      { text: "３０００万円を超える相殺は報告します。", ids: ["netting"] },
      { text: "20箱でも申告は要ります。", ids: ["declare"] },
    ],
    missing: " 関税率は書かれていません。 ",
  }, list, "20箱を送るときの書類は？");
  assertEquals(got.points.map((p) => p.ids), [["keep"], ["netting"], ["declare"]]);
  assertEquals([got.dropped, got.missing], [2, "関税率は書かれていません。"]);
  assertEquals(tidyAnswer({}, list, "x"), { points: [], missing: null, dropped: 0 });
});

Deno.test("the prompt holds every point, and the language asked for", () => {
  const p = tradePrompt("FOBとは？", list, "zh");
  for (const x of list) assert(p.includes(`[${x.id}] ${x.q}`));
  assert(p.includes("中文") && p.trimEnd().endsWith("FOBとは？"));
});
