// AIの作業ログ (0231): the steps of one reading, written as they happen
// under the job id the app sent, for the app to show. Never in the way of
// the reading: a step that cannot be written is let go.

// deno-lint-ignore no-explicit-any
type Admin = any;

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** A job id as the app sends it, or null. */
export function jobId(v: unknown): string | null {
  return typeof v === "string" && UUID.test(v.trim()) ? v.trim().toLowerCase() : null;
}

export type Step = (step: string, detail?: Record<string, unknown>) => void;

/** Writes each step in order; a no-op without a job or a person. */
export function stepWriter(admin: Admin, job: string | null, userId: string | null): Step & { flush(): Promise<void> } {
  let chain: Promise<void> = Promise.resolve();
  const write = ((step: string, detail: Record<string, unknown> = {}) => {
    if (!job || !userId) return;
    chain = chain.then(async () => {
      try {
        await admin.from("ai_job_steps").insert({ job, user_id: userId, step, detail });
      } catch (_) {
        // A log line lost, not the reading.
      }
    });
  }) as Step & { flush(): Promise<void> };
  write.flush = () => chain;
  return write;
}

/** Steps older than a day let go (now and then, when a job starts). */
export async function forgetOldSteps(admin: Admin): Promise<void> {
  try {
    await admin.from("ai_job_steps").delete().lt("at", new Date(Date.now() - 86_400_000).toISOString());
  } catch (_) {
    // Next time.
  }
}
