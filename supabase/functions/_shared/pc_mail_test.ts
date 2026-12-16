import { assert, assertEquals } from "jsr:@std/assert";
import { parseEml } from "./eml.ts";
import { applyMail, mailPrompt, type MailBase } from "./pc_mail.ts";

const enc = new TextEncoder();
const b64 = (s: string) => btoa(String.fromCharCode(...enc.encode(s)));
const word = (s: string) => `=?UTF-8?B?${b64(s)}?=`;
const eml = (lines: string[]) => enc.encode(lines.join("\r\n"));

const gmail = eml([
  `From: ${word("山田 太郎")} <taro@example.com>`,
  `To: ${word("テスト商事")} <info@example.co.jp>`,
  `Subject: ${word("Re: 見積書の")}`,
  ` ${word("ご返事")}`,
  "Date: Fri, 04 Dec 2026 12:23:32 +0900",
  'Content-Type: multipart/mixed; boundary="outer"',
  "",
  "--outer",
  'Content-Type: multipart/alternative; boundary="inner"',
  "",
  "--inner",
  'Content-Type: text/plain; charset="UTF-8"',
  "Content-Transfer-Encoding: base64",
  "",
  b64("ABC100の600本はキャンセルでお願いします。\r\n残りは予定通りです。\r\n\r\nOn Fri, Dec 4, 2026 at 9:56 AM 佐藤 <sato@example.co.jp>\r\nwrote:\r\n\r\n> 見積書を送ります。\r\n"),
  "--inner",
  "Content-Type: text/html; charset=UTF-8",
  "",
  "<p>html</p>",
  "--inner--",
  "--outer",
  'Content-Type: image/jpeg; name="photo.jpg"',
  'Content-Disposition: attachment; filename="photo.jpg"',
  "Content-Transfer-Encoding: base64",
  "",
  "/9j/4AAQ",
  "--outer--",
  "",
]);

Deno.test("a Gmail download: headers, the new words, the quoted past, attachments", () => {
  const m = parseEml(gmail);
  assertEquals(m.subject, "Re: 見積書のご返事");
  assertEquals(m.from, "山田 太郎 <taro@example.com>");
  assertEquals(m.date, "2026-12-04T03:23:32.000Z");
  assertEquals(m.text, "ABC100の600本はキャンセルでお願いします。\n残りは予定通りです。");
  assert(m.quoted.includes("見積書を送ります"));
  assertEquals(m.attachments.map((a) => [a.name, a.mime, a.bytes.length]), [["photo.jpg", "image/jpeg", 6]]);
});

Deno.test("ISO-2022-JP and quoted-printable bodies are read", () => {
  // 「中止」 in ISO-2022-JP, as older Japanese mailers send it.
  const jis = eml(["Content-Type: text/plain; charset=ISO-2022-JP", "", "\x1b$BCf;_\x1b(B"]);
  assertEquals(parseEml(jis).text, "中止");
  const qp = eml(["Content-Type: text/plain; charset=UTF-8", "Content-Transfer-Encoding: quoted-printable", "", "=E4=B8=AD=\r\n=E6=AD=A2"]);
  assertEquals(parseEml(qp).text, "中止");
});

Deno.test("an HTML-only mail is read as text", () => {
  const m = parseEml(eml(["Content-Type: text/html; charset=UTF-8", "", "<div>A&amp;B</div><div>中止<br></div>"]));
  assertEquals(m.text, "A&B\n中止");
});

const base: MailBase[] = [
  { no: 1, code: "ABC100", qty: 600, delivered: 0 },
  { no: 2, code: "DEF200", qty: 50, delivered: 0 },
  { no: 3, code: "GHI300", qty: 30, delivered: 10, note: "納期未定" },
];
const qtys = (r: ReturnType<typeof applyMail>) => r.lines.map((l) => l.confirmed_qty);

Deno.test("every ordered line gets its final count: what is not spoken of stays", () => {
  const r = applyMail(base, { rest: "as_planned", changes: [{ match_no: 1, action: "cancel", qty: 600 }, { match_no: 3, action: "hold" }] });
  assertEquals(qtys(r), [0, 50, 30]);
  assertEquals(r.lines[0].note, "メール: キャンセル 600（600 → 0）");
  assertEquals(r.lines[1].note, null);
  assertEquals(r.lines[2].note, "メール: 注残として保留");
  assertEquals(r.changed, 2);
});

Deno.test("cancelling all that is still to come keeps what already arrived", () => {
  assertEquals(qtys(applyMail(base, { rest: "cancel_all", changes: [] })), [0, 0, 10]);
  assertEquals(qtys(applyMail(base, { rest: "as_planned", changes: [{ match_no: 3, action: "cancel" }] })), [600, 50, 10]);
});

Deno.test("set, add, a new product, and what cannot be placed", () => {
  const r = applyMail(base, {
    rest: "as_planned",
    changes: [{ match_no: 2, action: "set", qty: 80 }, { match_no: 1, action: "add", qty: 5 }, { match_no: 9, action: "cancel" }, { match_no: 2, action: "set" }],
    added: [{ product_code: "NEW-1", name: "追加品", qty: 3 }],
    unmatched: ["XYZの件"],
  });
  assertEquals(qtys(r), [605, 80, 30, 3]);
  assertEquals(r.lines[3].match_no, null);
  assertEquals(r.unmatched.length, 3);
});

Deno.test("the prompt carries the mail and the lines with their counts", () => {
  const p = mailPrompt(parseEml(gmail), base);
  assert(p.includes("ABC100") && p.includes("600") && p.includes("残りは予定通り") && p.includes("見積書を送ります"));
});

Deno.test("answers between quoted lines stay; a dated sentence is not a reply heading", () => {
  const m = parseEml(eml(["Content-Type: text/plain; charset=UTF-8", "", "2026年12月4日の件です:", "> 納期は？", "来週で結構です。", "-----Original Message-----", "古い指示"]));
  assertEquals(m.text, "2026年12月4日の件です:\n来週で結構です。");
  assert(m.quoted.includes("納期は？") && m.quoted.includes("古い指示"));
});
