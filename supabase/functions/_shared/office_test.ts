import { assertEquals } from "jsr:@std/assert";
import {
  callbackBody, docKey, editedName, editorConfig, fromServer, JAN_PLUGIN_GUID, officeKind, parseDocKey, pluginKey, readPluginKey, signJwt,
  verifyJwt, withPluginKey,
} from "./office.ts";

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

Deno.test("the plugin's key: given to one person for 12 hours, not taken for the server's, nor after its time", async () => {
  const now = Date.UTC(2026, 11, 10, 9, 0, 0);
  const user = "c637b0f6-84f5-4ba7-bd1f-5e68e0e5adfc";
  const key = await pluginKey(user, 15, "s3cret", now);
  assertEquals(await readPluginKey(key, "s3cret", now + 11 * 3600_000), { user, doc: 15 });
  assertEquals(await readPluginKey(key, "s3cret", now + 13 * 3600_000), null);
  assertEquals(await readPluginKey(key, "other", now), null);
  // A token the document server would take is not a plugin's key.
  assertEquals(await readPluginKey(await signJwt({ sub: user, exp: now / 1000 + 60 }, "s3cret"), "s3cret", now), null);
  assertEquals(await readPluginKey(await signJwt({ kind: "wms_plugin", sub: user, exp: now / 1000 + 60 }, "s3cret"), "s3cret", now), null);
});

Deno.test("the editor's settings carry the plugin's key; its panel opens for a sheet that may be edited", () => {
  const c = editorConfig({ id: 7, version: 2, file_name: "発注表.xlsx" }, "https://s/f", { id: "u1", name: "山田" }, true,
    "https://x.supabase.co/functions/v1/office-callback", "ja")!;
  const w = withPluginKey(c, "K.E.Y", "https://x.supabase.co/functions/v1/office-jan");
  const ed = w.editorConfig as Record<string, unknown>;
  assertEquals(ed.callbackUrl, "https://x.supabase.co/functions/v1/office-callback?wms=K.E.Y");
  const plugins = ed.plugins as Record<string, unknown>;
  assertEquals(plugins.autostart, [JAN_PLUGIN_GUID]);
  assertEquals((plugins.options as Record<string, Record<string, string>>)[JAN_PLUGIN_GUID].wmsApi,
    "https://x.supabase.co/functions/v1/office-jan");
  const pdf = editorConfig({ id: 8, version: 1, file_name: "a.pdf" }, "u", { id: "u", name: "n" }, true, "https://cb")!;
  assertEquals((withPluginKey(pdf, "k", "a").editorConfig as Record<string, Record<string, unknown>>).plugins.autostart, undefined);
});
