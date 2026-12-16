// A mail downloaded from Gmail (.eml), read into what a person wrote: the
// headers, the new words of the body, the quoted past apart, and what was
// attached. Japanese mail: UTF-8, ISO-2022-JP and Shift_JIS; base64 and
// quoted-printable.

export type EmlAttachment = { name: string; mime: string; bytes: Uint8Array };
export type Eml = {
  subject: string;
  from: string;
  to: string;
  /** ISO 8601, or null when the header gives none. */
  date: string | null;
  /** What was written this time. */
  text: string;
  /** What it quotes (the earlier mails). */
  quoted: string;
  attachments: EmlAttachment[];
};

// The file is taken one byte to one character, so that each part's bytes can
// be had back and decoded by its own charset.
const toBinary = (b: Uint8Array) => {
  let s = "";
  for (let i = 0; i < b.length; i += 0x8000) s += String.fromCharCode(...b.subarray(i, i + 0x8000));
  return s;
};
const toBytes = (s: string) => Uint8Array.from(s, (c) => c.charCodeAt(0) & 0xff);

function decode(bytes: Uint8Array, charset: string): string {
  try {
    return new TextDecoder(charset || "utf-8").decode(bytes);
  } catch (_) {
    return new TextDecoder().decode(bytes);
  }
}

function fromBase64(s: string): Uint8Array {
  const clean = s.replace(/[^A-Za-z0-9+/]/g, "");
  try {
    return toBytes(atob(clean.slice(0, clean.length - (clean.length % 4 === 1 ? 1 : 0))));
  } catch (_) {
    return new Uint8Array();
  }
}

const fromQuotedPrintable = (s: string) =>
  toBytes(s.replace(/=\r?\n/g, "").replace(/=([0-9A-Fa-f]{2})/g, (_, h) => String.fromCharCode(parseInt(h, 16))));

/** A header's value: raw UTF-8 and RFC 2047 words ( =?utf-8?B?…?= ). */
function headerText(v: string): string {
  const raw = /[\x80-\xff]/.test(v) ? decode(toBytes(v), "utf-8") : v;
  return raw
    .replace(/(\?=)\s+(?==\?)/g, "$1")
    .replace(/=\?([^?]+)\?([bBqQ])\?([^?]*)\?=/g, (_, cs, enc, data) =>
      decode(enc.toLowerCase() === "b" ? fromBase64(data) : fromQuotedPrintable(data.replace(/_/g, " ")), cs.split("*")[0]))
    .trim();
}

type Part = { headers: Map<string, string>; body: string };

function splitPart(s: string): Part {
  const at = s.search(/\r?\n\r?\n/);
  const head = at < 0 ? s : s.slice(0, at);
  const body = at < 0 ? "" : s.slice(at).replace(/^\r?\n\r?\n/, "");
  const headers = new Map<string, string>();
  for (const line of head.replace(/\r?\n[ \t]+/g, " ").split(/\r?\n/)) {
    const m = line.match(/^([^:\s]+):\s*(.*)$/);
    if (m && !headers.has(m[1].toLowerCase())) headers.set(m[1].toLowerCase(), m[2]);
  }
  return { headers, body };
}

const param = (header: string, name: string): string => {
  const m = header.match(new RegExp(`(?:^|;)\\s*${name}\\s*=\\s*(?:"([^"]*)"|([^;]*))`, "i"));
  return (m?.[1] ?? m?.[2] ?? "").trim();
};

function htmlText(html: string): string {
  return html
    .replace(/<(style|script|head)\b[\s\S]*?<\/\1>/gi, "")
    .replace(/<blockquote\b[^>]*>/gi, "\n> ")
    .replace(/<br\s*\/?>|<\/(p|div|tr|li|h\d)>/gi, "\n")
    .replace(/<\/t[dh]>/gi, "\t")
    .replace(/<[^>]+>/g, "")
    .replace(/&nbsp;/g, " ").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&#39;/g, "'")
    .replace(/&amp;/g, "&")
    .replace(/\n{3,}/g, "\n\n");
}

function walk(s: string, out: { plain: string[]; html: string[]; attachments: EmlAttachment[] }, depth = 0) {
  const { headers, body } = splitPart(s);
  const type = headers.get("content-type") ?? "text/plain";
  const mime = type.split(";")[0].trim().toLowerCase();
  if (mime.startsWith("multipart/") && depth < 8) {
    const boundary = param(type, "boundary");
    if (!boundary) return;
    const pieces = `\n${body}`.split(`\n--${boundary}`);
    for (const p of pieces.slice(1)) {
      if (p.startsWith("--")) break;
      walk(p.replace(/^[^\n]*\n/, "").replace(/\r$/, ""), out, depth + 1);
    }
    return;
  }
  const encoding = (headers.get("content-transfer-encoding") ?? "").trim().toLowerCase();
  const bytes = encoding === "base64" ? fromBase64(body) : encoding === "quoted-printable" ? fromQuotedPrintable(body) : toBytes(body);
  const disposition = headers.get("content-disposition") ?? "";
  const name = headerText(param(disposition, "filename") || param(type, "name"));
  if (/^\s*attachment/i.test(disposition) || !mime.startsWith("text/")) {
    out.attachments.push({ name: name || "attachment", mime, bytes });
    return;
  }
  const text = decode(bytes, param(type, "charset"));
  (mime === "text/html" ? out.html : out.plain).push(text);
}

/** A reply's heading over what it quotes. */
const ATTRIBUTION = [
  /^On .{0,200}(\n.{0,100})?wrote:[ \t]*$/gm,
  /^\d{4}年\d{1,2}月\d{1,2}日.{0,100}@.{0,100}[:：][ \t]*$/gm,
];
/** Below this, everything is the earlier mail (no > marks there). */
const ORIGINAL = /^-{3,}[ \t]*(Original Message|元のメッセージ)[ \t]*-{3,}/m;

/** The new words, and the past apart: quoted lines and reply headings are
 * taken out wherever they are, so answers written between them stay. */
function splitQuoted(whole: string): { text: string; quoted: string } {
  const at = whole.search(ORIGINAL);
  let head = at < 0 ? whole : whole.slice(0, at);
  const past: string[] = [];
  for (const re of ATTRIBUTION) head = head.replace(re, (m) => (past.push(m), ""));
  const own: string[] = [];
  for (const line of head.split("\n")) (line.startsWith(">") ? past : own).push(line);
  if (at >= 0) past.push(whole.slice(at));
  return { text: own.join("\n").replace(/\n{3,}/g, "\n\n").trim(), quoted: past.join("\n").trim() };
}

export function parseEml(bytes: Uint8Array): Eml {
  const s = toBinary(bytes);
  const { headers } = splitPart(s);
  const out = { plain: [] as string[], html: [] as string[], attachments: [] as EmlAttachment[] };
  walk(s, out);
  const whole = (out.plain.length ? out.plain.join("\n") : htmlText(out.html.join("\n")))
    .replace(/\r\n?/g, "\n").replace(/[ \t]+$/gm, "");
  const when = new Date(headers.get("date") ?? "");
  return {
    subject: headerText(headers.get("subject") ?? ""),
    from: headerText(headers.get("from") ?? ""),
    to: headerText(headers.get("to") ?? ""),
    date: Number.isNaN(when.getTime()) ? null : when.toISOString(),
    ...splitQuoted(whole),
    attachments: out.attachments,
  };
}
