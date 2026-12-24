import { photoIn, photoReplaces, photoType } from "./jan_photo.ts";

function eq(a: unknown, b: unknown) {
  if (JSON.stringify(a) !== JSON.stringify(b)) throw new Error(`${JSON.stringify(a)} != ${JSON.stringify(b)}`);
}
const PNG = new Uint8Array([0x89, 0x50, 0x4e, 0x47, 13, 10, 26, 10, 1, 2, 3]);
const b64 = (b: Uint8Array) => btoa(String.fromCharCode(...b));

Deno.test("a picture sent: its JAN and its bytes checked", () => {
  const ok = photoIn({ jan: "4909999000014", data: b64(PNG) });
  if ("reason" in ok) throw new Error(ok.reason);
  eq([ok.jan, ok.ctype, ok.body.length], ["4909999000014", "image/png", 11]);
  eq(photoIn({ jan: "4909999000015", data: b64(PNG) }), { reason: "bad_jan" });
  eq(photoIn({ jan: "../x", data: b64(PNG) }), { reason: "bad_jan" });
  eq(photoIn({ jan: "4909999000014", data: btoa("<svg onload=1>") }), { reason: "not_an_image" });
  eq(photoIn({ jan: "4909999000014", data: "***" }), { reason: "not_an_image" });
  eq(photoIn(null), { reason: "bad_jan" });
  eq(photoType(new Uint8Array([0xff, 0xd8, 0xff, 0])), "image/jpeg");
  eq(photoType(new Uint8Array()), null);
});

Deno.test("which picture stays: a person's over a file's over the web's", () => {
  eq(photoReplaces(null, "web"), true);
  eq(photoReplaces({ found: false, source: "web" }, "file"), true);
  eq(photoReplaces({ found: true, source: "web" }, "file"), true);
  eq(photoReplaces({ found: true, source: "file" }, "file"), false);
  eq(photoReplaces({ found: true, source: "hand" }, "file"), false);
  eq(photoReplaces({ found: true, source: "hand" }, "web"), false);
  eq(photoReplaces({ found: true, source: "hand" }, "hand"), true);
});
