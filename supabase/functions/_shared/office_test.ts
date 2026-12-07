import { assertEquals } from "jsr:@std/assert";
import { callbackBody, docKey, editedName, editorConfig, fromServer, officeKind, parseDocKey, signJwt, verifyJwt } from "./office.ts";

Deno.test("a token signed is read back; a wrong secret, a changed body or an old one are not", async () => {
  const t = await signJwt({ a: 1, exp: Math.floor(Date.now() / 1000) + 60 }, "s3cret");
  assertEquals((await verifyJwt(t, "s3cret"))?.a, 1);
  assertEquals(await verifyJwt(t, "other"), null);
  const [h, b, s] = t.split(".");
  assertEquals(await verifyJwt(`${h}.${b.slice(0, -2)}xx.${s}`, "s3cret"), null);
  const old = await signJwt({ exp: 1 }, "s3cret");
  assertEquals(await verifyJwt(old, "s3cret"), null);
});

Deno.test("the editor's settings: Excel edited by those who may, PDF only looked at", () => {
  const c = editorConfig({ id: 7, version: 2, file_name: "SH-000001_packing.xlsx" }, "https://s/f", { id: "u1", name: "山田" }, true,
    "https://cb", "ja")!;
  const doc = c.document as Record<string, unknown>;
  const ed = c.editorConfig as Record<string, unknown>;
  assertEquals([c.documentType, doc.fileType, doc.key, ed.mode, ed.callbackUrl], ["cell", "xlsx", "pcdoc-7-v2", "edit", "https://cb"]);
  const pdf = editorConfig({ id: 8, version: 1, file_name: "a.pdf" }, "https://s/f", { id: "u1", name: "x" }, true, "https://cb")!;
  assertEquals([pdf.documentType, (pdf.editorConfig as Record<string, unknown>).mode], ["pdf", "view"]);
  assertEquals(editorConfig({ id: 9, version: 1, file_name: "a.zip" }, "u", { id: "u", name: "n" }, true, "c"), null);
  assertEquals(officeKind("x.XLSX")?.type, "cell");
});

Deno.test("keys, names, where a file may come from", () => {
  assertEquals(parseDocKey(docKey(12, 3)), { docId: 12, version: 3 });
  assertEquals(parseDocKey("other-1"), null);
  assertEquals(editedName("SH-1_インボイス.xlsx", "xlsx"), "SH-1_インボイス.xlsx");
  assertEquals(editedName("a.csv", "xlsx"), "a.xlsx");
  assertEquals(fromServer("https://office.warakutrade.com/cache/files/x", "https://office.warakutrade.com"), true);
  assertEquals(fromServer("https://evil.example/x", "https://office.warakutrade.com"), false);
});

Deno.test("what the server sends back is believed only when signed", async () => {
  const msg = { key: "pcdoc-1-v1", status: 2, url: "https://o/x" };
  const inBody = await signJwt(msg, "k");
  assertEquals((await callbackBody({ ...msg, token: inBody }, null, "k"))?.status, 2);
  assertEquals(await callbackBody({ ...msg, token: inBody }, null, "wrong"), null);
  const inHeader = await signJwt({ payload: msg }, "k");
  assertEquals((await callbackBody(msg, `Bearer ${inHeader}`, "k"))?.key, "pcdoc-1-v1");
  assertEquals(await callbackBody(msg, null, "k"), null);
});
