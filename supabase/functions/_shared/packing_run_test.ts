import { assertEquals, assertRejects } from "jsr:@std/assert";
import { beforeDeadline, PACKING_STAGES, PackingCancelled, packingFailCause, packingJob, packingRun, stageNo } from "./packing_run.ts";

Deno.test("a run's failure: its cause, from what the error says", () => {
  assertEquals(packingFailCause('Gemini error 429: {"error":{"status":"RESOURCE_EXHAUSTED"}}'), "quota");
  assertEquals(packingFailCause("Your project has exceeded its monthly spending cap"), "quota");
  assertEquals(packingFailCause("Gemini error 403: API key not valid"), "key");
  assertEquals(packingFailCause("Gemini error: no key left to try"), "key");
  assertEquals(packingFailCause("The signal has been aborted"), "timeout");
  assertEquals(packingFailCause("Gemini error 503: The model is overloaded"), "ai_down");
  assertEquals(packingFailCause("Gemini unreachable: TypeError"), "ai_down");
  assertEquals(packingFailCause("the AI gave no pallets"), "no_pallets");
  assertEquals(packingFailCause("packing_proposal_save failed"), "save");
  assertEquals(packingFailCause("Unexpected token } in JSON"), "bad_answer");
  assertEquals(packingFailCause("cancelled"), "cancelled");
  assertEquals(packingFailCause("something else"), "other");
});

Deno.test("a run's steps said in order; a 中止 heard at the next step; its end with the step it failed at", async () => {
  const said: [string, Record<string, unknown>][] = [];
  let stop = false;
  const rpc = (name: string, b: unknown) => {
    said.push([name, (b as { p: Record<string, unknown> }).p]);
    return Promise.resolve(name === "packing_run_step" ? stop : true);
  };
  const run = packingRun("job-12345678", { title: "テスト", products: 3 }, rpc);
  await run.step("knowledge");
  await run.step("ai", "3 品目");
  assertEquals(run.stage, "ai");
  assertEquals(said[1][1], { job: "job-12345678", stage: "ai", step: 4, steps: 8, note: "3 品目", title: "テスト", products: 3 });
  stop = true;
  await assertRejects(() => run.step("check"), PackingCancelled);
  await run.end({ status: "failed", error: "x", cause: "other" });
  assertEquals(said.at(-1), ["packing_run_end", { job: "job-12345678", title: "テスト", products: 3, status: "failed", error: "x", cause: "other", error_stage: "check" }]);
  assertEquals([stageNo("knowledge"), stageNo("save"), PACKING_STAGES.length], [1, 8, 8]);

  // Without a job: nothing said, nothing stopped.
  const quiet = packingRun(null, {}, () => Promise.reject(new Error("not to be called")));
  await quiet.step("ai");
  await quiet.end({ status: "done" });
  assertEquals([packingJob("abc"), packingJob("pk-1734567890abc"), packingJob("bad job!")], [null, "pk-1734567890abc", null]);
});

Deno.test("the AI given until the deadline: its answer when in time, else a timeout the run log files as such", async () => {
  assertEquals(await beforeDeadline(Promise.resolve(7), Date.now() + 1000), 7);
  let late: Error | null = null;
  await beforeDeadline(new Promise((r) => setTimeout(() => r(1), 200)), Date.now() + 20).catch((e) => (late = e));
  assertEquals(packingFailCause(late!.message), "timeout");
  await assertRejects(() => beforeDeadline(Promise.resolve(1), Date.now() - 1), Error, "no time left");
});
