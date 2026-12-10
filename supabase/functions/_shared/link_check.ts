// One address asked for (0261): the HTTP status it answered with, or why it
// did not answer. Kept apart so it can be tested without the network.

export type LinkResult = { status: number | null; error: string | null };

/** Whether [raw] is an address that may be asked: http(s), a host name. */
export function askable(raw: string): boolean {
  try {
    const u = new URL(raw);
    const h = u.hostname.toLowerCase();
    return (u.protocol === "https:" || u.protocol === "http:") && h.includes(".") && !/^[0-9.]+$/.test(h) &&
      h !== "localhost" && !h.endsWith(".local") && !h.endsWith(".internal");
  } catch (_) {
    return false;
  }
}

/** A page gone (404, 410) — the alert on the catalog page; a site that
 * refuses or does not answer is "not confirmed", not gone. */
export function linkBroken(status: number | null, _error?: string | null): boolean {
  return status === 404 || status === 410;
}

export async function checkLink(
  url: string,
  fetchFn: (u: string, init: RequestInit) => Promise<Response> = fetch,
  timeoutMs = 12_000,
): Promise<LinkResult> {
  if (!askable(url)) return { status: null, error: "bad_url" };
  try {
    const res = await fetchFn(url, {
      method: "GET",
      redirect: "follow",
      signal: AbortSignal.timeout(timeoutMs),
      headers: { "User-Agent": "Mozilla/5.0 (compatible; ChongkoWMS link check)", "Accept": "text/html,application/pdf,*/*" },
    });
    await res.body?.cancel().catch(() => {});
    return { status: res.status, error: null };
  } catch (e) {
    return { status: null, error: String((e as Error)?.message ?? e).slice(0, 200) };
  }
}
