// AIでパレットに振り分ける, as it goes (0305): the steps of a run, in order,
// reported so the app can show how far it has got; a person's 中止 heard at
// each step; and, when it could not be made, the cause, for the run log.

/** The steps of a proposal, in order. 'harness' only when the first
 * proposal fails a check; 'split' only when a pallet is too tall. */
export const PACKING_STAGES = ["knowledge", "cartons", "examples", "draft", "ai", "check", "harness", "split", "save"] as const;
export type PackingStage = typeof PACKING_STAGES[number];

/** A step's number, from 1. */
export const stageNo = (s: PackingStage) => PACKING_STAGES.indexOf(s) + 1;

/** Thrown at a step when a person has asked to stop the run. */
export class PackingCancelled extends Error {
  constructor() {
    super("cancelled");
    this.name = "PackingCancelled";
  }
}

/** Why a run could not be made, from its error, as the run log groups it:
 * quota (the AI's limit), key (the key refused), timeout, ai_down (the AI
 * busy or down), bad_answer (the AI's answer not read), no_pallets, save,
 * cancelled, other. */
export function packingFailCause(message: string): string {
  const m = String(message ?? "").toLowerCase();
  if (/cancel/.test(m)) return "cancelled";
  if (/\b429\b|resource_exhausted|quota|spending cap|rate limit/.test(m)) return "quota";
  if (/api[ _]?key|permission_denied|unauthenticated|gemini error 40[13]|no key left/.test(m)) return "key";
  if (/time ?out|timed out|deadline|aborted|\b504\b|wall ?clock|cpu time/.test(m)) return "timeout";
  if (/no pallets/.test(m)) return "no_pallets";
  if (/packing_proposal_save/.test(m)) return "save";
  if (/\b50[03]\b|unavailable|overloaded|unreachable|internal/.test(m)) return "ai_down";
  if (/json|unexpected token|schema|parse/.test(m)) return "bad_answer";
  return "other";
}

/** A run's reporter: each step said (and a 中止 heard: PackingCancelled),
 * and its end. Without a job, nothing is said. */
export function packingRun(job: string | null, head: Record<string, unknown>, rpc: (name: string, body: unknown) => Promise<unknown>) {
  let at: PackingStage | null = null;
  return {
    get stage() {
      return at;
    },
    async step(stage: PackingStage, note?: string) {
      at = stage;
      if (!job) return;
      const stop = await rpc("packing_run_step", {
        p: { job, stage, step: stageNo(stage), steps: PACKING_STAGES.length, note: note ?? null, ...head },
      }).catch(() => null);
      if (stop === true) throw new PackingCancelled();
    },
    async end(p: { status: "done" | "failed" | "cancelled"; error?: string; cause?: string; proposal_id?: number; pallets?: number }) {
      if (!job) return;
      await rpc("packing_run_end", { p: { job, ...head, ...p, error_stage: p.status === "failed" ? at : null } }).catch(() => null);
    },
  };
}

/** A job's name as the app sends it; null when not one. */
export const packingJob = (v: unknown) => (typeof v === "string" && /^[A-Za-z0-9_-]{8,64}$/.test(v) ? v : null);

/** The function is cut off at 150 s; the AI is given until this long from
 * the start of a run, so the run can still say why it ended. */
export const PACKING_DEADLINE_MS = 135_000;

/** [work], or a timeout error at [deadline] (ms since the epoch), whichever
 * comes first. */
export function beforeDeadline<T>(work: Promise<T>, deadline: number, now = Date.now()): Promise<T> {
  const left = deadline - now;
  if (left <= 0) return Promise.reject(new Error("timeout: no time left for the AI"));
  let timer: ReturnType<typeof setTimeout> | undefined;
  const late = new Promise<never>((_, reject) => {
    timer = setTimeout(() => reject(new Error("timeout: the AI did not answer before the function's time limit")), left);
  });
  return Promise.race([work, late]).finally(() => clearTimeout(timer));
}
