-- AIの作業ログ (0231): what the reading of a file is doing, step by step, as
-- it does it — the file received, the text of the PDF taken, the AI's first
-- reading and its check, the supplier settled, the products matched — so
-- the app can show it as it happens (a log in a terminal-like box).
--
-- * Written only by the import-plan function (service role), under the job
--   id the app sent with the file and the person who sent it.
-- * Read by that person only (ai_job_steps_list), the steps after the last
--   one seen.
-- * A row holds a step's code and its facts; the words are the app's.
-- * Kept a day; the function lets older ones go. Joined to nothing.

create table if not exists public.ai_job_steps (
  id bigint generated always as identity primary key,
  job uuid not null,
  user_id uuid not null,
  at timestamptz not null default now(),
  step text not null,
  detail jsonb not null default '{}'::jsonb
);
create index if not exists ai_job_steps_job on public.ai_job_steps (job, id);
create index if not exists ai_job_steps_at on public.ai_job_steps (at);
alter table public.ai_job_steps enable row level security;

-- The steps of [p_job] after [p_after] (the last id seen), oldest first.
create or replace function public.ai_job_steps_list(p_job uuid, p_after bigint default 0)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'at', s.at, 'step', s.step, 'detail', s.detail)
                            order by s.id), '[]'::jsonb)
    from public.ai_job_steps s
   where s.job = p_job and s.user_id = auth.uid() and s.id > coalesce(p_after, 0);
$$;
grant execute on function public.ai_job_steps_list(uuid, bigint) to authenticated, service_role;
revoke execute on function public.ai_job_steps_list(uuid, bigint) from public, anon;
