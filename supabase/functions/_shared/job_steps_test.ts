import { assertEquals } from "jsr:@std/assert";
import { jobId, stepWriter } from "./job_steps.ts";

Deno.test("a job id is a uuid, or none", () => {
  assertEquals(jobId("not"), null);
  assertEquals(jobId("6F1D2C3B-1111-4222-8333-944455556666"), "6f1d2c3b-1111-4222-8333-944455556666");
});

Deno.test("steps are written in order; none without a job; a lost write is let go", async () => {
  const rows: { step: string }[] = [];
  const admin = { from: () => ({ insert: async (r: { step: string }) => void rows.push(r) }) };
  const s = stepWriter(admin, "j", "u");
  s("a");
  s("b");
  await s.flush();
  assertEquals(rows.map((r) => r.step), ["a", "b"]);
  const none = stepWriter(admin, null, "u");
  none("x");
  await none.flush();
  assertEquals(rows.length, 2);
  const bad = stepWriter({ from: () => ({ insert: () => Promise.reject(new Error("db")) }) }, "j", "u");
  bad("x");
  await bad.flush();
});
