// A JAN's picture put in (0308): from an Excel's row or by a person. What
// is taken, and which picture stays when there is one already.
import { validJan } from "./jan_catalog.ts";

export type PhotoSource = "web" | "file" | "hand";
export type PhotoIn = { jan: string; body: Uint8Array; ctype: string };

export const PHOTO_EXT: Record<string, string> = { "image/jpeg": "jpg", "image/png": "png", "image/webp": "webp", "image/gif": "gif" };
/** The app shrinks a picture before it sends it. */
export const PHOTO_IN_MAX = 2_000_000;

/** What the bytes are, whatever the sender calls them. */
export function photoType(b: Uint8Array): string | null {
  const ascii = (at: number, s: string) => [...s].every((c, i) => b[at + i] === c.charCodeAt(0));
  if (b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff) return "image/jpeg";
  if (b[0] === 0x89 && ascii(1, "PNG")) return "image/png";
  if (ascii(0, "RIFF") && ascii(8, "WEBP")) return "image/webp";
  if (ascii(0, "GIF8")) return "image/gif";
  return null;
}

/** One picture as sent {jan, data (base64)}, or why it is not taken. */
export function photoIn(raw: unknown): PhotoIn | { reason: string } {
  const r = (raw ?? {}) as Record<string, unknown>;
  const jan = String(r.jan ?? "");
  if (!/^[0-9]{13}$/.test(jan) || !validJan(jan)) return { reason: "bad_jan" };
  const data = String(r.data ?? "");
  if (!data || data.length > PHOTO_IN_MAX * 1.4) return { reason: "image_size" };
  let body: Uint8Array;
  try {
    body = Uint8Array.from(atob(data), (c) => c.charCodeAt(0));
  } catch {
    return { reason: "not_an_image" };
  }
  const ctype = photoType(body);
  if (!ctype) return { reason: "not_an_image" };
  if (body.length > PHOTO_IN_MAX) return { reason: "image_size" };
  return { jan, body, ctype };
}

const RANK: Record<string, number> = { web: 1, file: 2, hand: 3 };

/** Whether a picture from [source] takes the place of the one [kept]: a
 * person's always; a file's only where there is none or the web's; the
 * web's only where there is none. */
export function photoReplaces(kept: { found: boolean; source?: string | null } | null, source: PhotoSource): boolean {
  if (!kept?.found || source === "hand") return true;
  return RANK[source] > (RANK[kept.source ?? "web"] ?? 1);
}
