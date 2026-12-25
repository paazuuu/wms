// 輸出入のQ&A: mobile/assets/data/trade_qa.json is the one list. The app
// shows it; the AI (trade-ask) answers from the copy made here.
//
//   node tools/trade_qa/sync.mjs          writes _shared/trade_qa_data.ts
//   node tools/trade_qa/sync.mjs --check  opens every source page: gone, or
//                                         put right (最終更新) since it was read
import { readFileSync, writeFileSync } from "node:fs";

const at = (p) => new URL(p, import.meta.url);
const list = JSON.parse(readFileSync(at("../../mobile/assets/data/trade_qa.json"), "utf8"));

if (process.argv.includes("--check")) {
  const pages = [...new Map(list.map((x) => [x.url, x])).values()];
  const said = [];
  const next = async () => {
    for (let x; (x = pages.pop());) {
      try {
        const r = await fetch(x.url, { signal: AbortSignal.timeout(20000) });
        if (!r.ok) said.push(`${x.id}: ${r.status} ${x.url}`);
        else if (x.updated) {
          const t = (await r.text()).replace(/<[^>]+>/g, "");
          const m = [...t.matchAll(/最終更新[:：]\s*(\d{4})年(\d+)月/g)].pop() ?? [...t.matchAll(/調査時点[:：]\s*(\d{4})年(\d+)月/g)].pop();
          const day = m ? `${m[1]}-${m[2].padStart(2, "0")}` : null;
          if (day !== x.updated) said.push(`${x.id}: ${x.updated} → ${day} ${x.url}`);
        }
      } catch (e) {
        said.push(`${x.id}: ${e} ${x.url}`);
      }
    }
  };
  await Promise.all([next(), next(), next(), next()]);
  console.log(said.length ? said.join("\n") : "all sources as they were read");
  process.exit(said.length ? 1 : 0);
}

writeFileSync(
  at("../../supabase/functions/_shared/trade_qa_data.ts"),
  `// Made by tools/trade_qa/sync.mjs from mobile/assets/data/trade_qa.json: change that.\nexport const TRADE_QA = ${JSON.stringify(list, null, 1)};\n`,
);
console.log(`${list.length} questions`);
