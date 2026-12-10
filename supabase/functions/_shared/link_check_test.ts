import { assertEquals } from "jsr:@std/assert";
import { askable, checkLink, linkBroken } from "./link_check.ts";

Deno.test("only web addresses of a host name are asked", () => {
  assertEquals(askable("https://www.zebra.co.jp/pro/"), true);
  assertEquals(askable("http://example.com"), true);
  assertEquals(askable("ftp://example.com"), false);
  assertEquals(askable("https://127.0.0.1/"), false);
  assertEquals(askable("https://localhost/"), false);
  assertEquals(askable("not a url"), false);
});

Deno.test("a page gone is 404 or 410; one that does not answer is not counted as gone", async () => {
  const fetchFn = async (u: string) => {
    if (u.includes("gone")) return new Response("x", { status: 404 });
    if (u.includes("down")) throw new Error("connection refused");
    return new Response("ok", { status: 200 });
  };
  assertEquals(await checkLink("https://a.example/ok", fetchFn), { status: 200, error: null });
  const gone = await checkLink("https://a.example/gone", fetchFn);
  assertEquals([gone.status, linkBroken(gone.status)], [404, true]);
  const down = await checkLink("https://a.example/down", fetchFn);
  assertEquals([down.status, down.error, linkBroken(down.status, down.error)], [null, "connection refused", false]);
  assertEquals(linkBroken(410), true);
  assertEquals(await checkLink("https://127.0.0.1/", fetchFn), { status: null, error: "bad_url" });
});
