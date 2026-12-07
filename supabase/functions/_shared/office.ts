// ONLYOFFICE Docs (0239): the pure parts — the editor's settings for one
// document of a 仕入れ, signed with the secret the document server shares
// (HS256 JWT), and the reading of what the server sends back when an edited
// document is ready. Kept apart so they can be tested without a server.

const enc = new TextEncoder();

function b64url(bytes: Uint8Array): string {
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function fromB64url(s: string): Uint8Array {
  const t = s.replace(/-/g, "+").replace(/_/g, "/");
  const bin = atob(t + "=".repeat((4 - (t.length % 4)) % 4));
  return Uint8Array.from(bin, (c) => c.charCodeAt(0));
}

async function hmac(secret: string, data: string): Promise<Uint8Array> {
  const key = await crypto.subtle.importKey("raw", enc.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  return new Uint8Array(await crypto.subtle.sign("HMAC", key, enc.encode(data)));
}

/** [payload] as an HS256 JWT. */
export async function signJwt(payload: Record<string, unknown>, secret: string): Promise<string> {
  const head = b64url(enc.encode(JSON.stringify({ alg: "HS256", typ: "JWT" })));
  const body = b64url(enc.encode(JSON.stringify(payload)));
  return `${head}.${body}.${b64url(await hmac(secret, `${head}.${body}`))}`;
}

/** The payload of an HS256 JWT signed with [secret]; null when it is not
 * one (wrong signature, another algorithm, out of date). */
export async function verifyJwt(token: string, secret: string, now = Date.now()): Promise<Record<string, unknown> | null> {
  const parts = token.split(".");
  if (parts.length !== 3) return null;
  try {
    const head = JSON.parse(new TextDecoder().decode(fromB64url(parts[0])));
    if (head?.alg !== "HS256") return null;
    const want = b64url(await hmac(secret, `${parts[0]}.${parts[1]}`));
    if (want.length !== parts[2].length) return null;
    let diff = 0;
    for (let i = 0; i < want.length; i++) diff |= want.charCodeAt(i) ^ parts[2].charCodeAt(i);
    if (diff !== 0) return null;
    const payload = JSON.parse(new TextDecoder().decode(fromB64url(parts[1])));
    if (typeof payload?.exp === "number" && payload.exp * 1000 < now) return null;
    return payload;
  } catch (_) {
    return null;
  }
}

/** Which of the editors opens a file (by its extension), and whether it can
 * be edited there (PDF is only looked at). */
export function officeKind(fileName: string): { type: "cell" | "word" | "slide" | "pdf"; ext: string; editable: boolean } | null {
  const ext = (fileName.split(".").pop() ?? "").toLowerCase();
  if (["xlsx", "xlsm", "xls", "csv", "ods"].includes(ext)) return { type: "cell", ext, editable: ext !== "xls" };
  if (["docx", "doc", "odt", "rtf", "txt"].includes(ext)) return { type: "word", ext, editable: ext !== "doc" };
  if (["pptx", "ppt", "odp"].includes(ext)) return { type: "slide", ext, editable: ext !== "ppt" };
  if (ext === "pdf") return { type: "pdf", ext, editable: false };
  return null;
}

/** A document's key: one per version, the same for everyone who opens it
 * (so they edit it together). */
export const docKey = (docId: number, version: number) => `pcdoc-${docId}-v${version}`;

export function parseDocKey(key: unknown): { docId: number; version: number } | null {
  const m = /^pcdoc-(\d+)-v(\d+)$/.exec(String(key ?? ""));
  return m ? { docId: Number(m[1]), version: Number(m[2]) } : null;
}

export type OfficeDoc = { id: number; version: number; file_name: string; title?: string | null };

/** The editor's settings for [doc] (read from [url]), as [user], saved back
 * through [callbackUrl] when [edit]. */
export function editorConfig(doc: OfficeDoc, url: string, user: { id: string; name: string }, edit: boolean,
  callbackUrl: string, lang = "ja"): Record<string, unknown> | null {
  const k = officeKind(doc.file_name);
  if (!k) return null;
  const canEdit = edit && k.editable;
  return {
    document: {
      fileType: k.ext,
      key: docKey(doc.id, doc.version),
      title: doc.file_name,
      url,
      permissions: { edit: canEdit, download: true, print: true, comment: canEdit, review: canEdit },
    },
    documentType: k.type,
    editorConfig: {
      mode: canEdit ? "edit" : "view",
      lang,
      user: { id: user.id, name: user.name },
      callbackUrl,
      customization: { forcesave: true, autosave: true, compactHeader: true },
    },
  };
}

/** The name of an edited file: its own, with the extension the server
 * saved it in. */
export function editedName(fileName: string, fileType: unknown): string {
  const ext = String(fileType ?? "").replace(/[^a-z0-9]/gi, "").toLowerCase();
  const base = fileName.replace(/\.[^.]+$/, "");
  return ext ? `${base}.${ext}` : fileName;
}

/** What the server sends back, once its signature is checked: a token in the
 * body (the whole message) or in the Authorization header ({payload}). */
export async function callbackBody(body: Record<string, unknown>, authorization: string | null, secret: string):
  Promise<Record<string, unknown> | null> {
  if (typeof body.token === "string") return await verifyJwt(body.token, secret);
  const bearer = (authorization ?? "").replace(/^Bearer\s+/i, "");
  if (!bearer) return null;
  const p = await verifyJwt(bearer, secret);
  return p && typeof p.payload === "object" && p.payload ? (p.payload as Record<string, unknown>) : p;
}

/** Whether [url] is on the document server (the only place an edited file
 * is fetched from). */
export function fromServer(url: unknown, server: string): boolean {
  try {
    return new URL(String(url)).host === new URL(server).host;
  } catch (_) {
    return false;
  }
}
