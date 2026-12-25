import { test } from "node:test";
import assert from "node:assert/strict";
import { texts } from "../../mobile/web/stack3d/texts.js";

test("every text in the three languages, with the same places to fill", () => {
  const holes = (s) => (s.match(/\{\w\}/g) ?? []).sort().join();
  for (const lang of ["en", "zh"]) {
    assert.deepEqual(Object.keys(texts[lang]), Object.keys(texts.ja));
    for (const k of Object.keys(texts.ja)) assert.equal(holes(texts[lang][k]), holes(texts.ja[k]), `${lang} ${k}`);
  }
});
