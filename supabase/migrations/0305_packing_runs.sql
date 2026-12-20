-- 0305: AIでパレットに振り分ける — each run kept: how far it has got (for
-- the app's progress bar), whether a person asked to stop it, and, when it
-- could not be made, why and at which step (the run log, looked back on to
-- make it better).
--
-- packing-ai (mode propose, with a job) reports each step
-- (packing_run_step), which answers whether the run is to stop; and its end
-- (packing_run_end): done with its proposal, failed with the error and its
-- cause, or stopped. The app reads a run as it goes (packing_run_get), asks
-- to stop it (packing_run_cancel), says a run failed when it heard nothing
-- back (packing_run_end from the app), and lists the runs (packing_runs).

create table if not exists public.packing_ai_runs (
  id bigint generated always as identity primary key,
  job text not null unique check (job ~ '^[A-Za-z0-9_-]{8,64}$'),
  user_id uuid not null default auth.uid(),
  title text,
  products int,
  pieces numeric,
  constraints text,
  status text not null default 'running' check (status in ('running', 'done', 'failed', 'cancelled')),
  stage text,
  step int not null default 0,
  steps int not null default 0,
  -- Each step as it was reached: [{stage, step, at, note}].
  stages jsonb not null default '[]'::jsonb,
  error text,
  error_stage text,
  cause text,
  proposal_id bigint,
  pallets int,
  cancel_asked boolean not null default false,
  started_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  finished_at timestamptz
);
create index if not exists packing_ai_runs_started_idx on public.packing_ai_runs (started_at desc);
comment on table public.packing_ai_runs is 'AIでパレットに振り分けた実行の記録: 進み具合・中止・作れなかった理由（0305）。';
alter table public.packing_ai_runs enable row level security;
revoke all on public.packing_ai_runs from public, anon, authenticated;

-- A run as the app sees it.
create or replace function public.packing_run_json(r public.packing_ai_runs)
returns jsonb language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'id', r.id, 'job', r.job, 'title', r.title, 'products', r.products, 'pieces', r.pieces, 'constraints', r.constraints,
    -- Running but not heard from for 5 minutes: it was cut off (the
    -- function's time ran out, or the app was closed).
    'status', case when r.status = 'running' and r.updated_at < now() - interval '5 minutes' then 'lost' else r.status end,
    'stage', r.stage, 'step', r.step, 'steps', r.steps, 'stages', r.stages,
    'error', r.error, 'error_stage', r.error_stage, 'cause', r.cause,
    'proposal_id', r.proposal_id, 'pallets', r.pallets, 'cancel_asked', r.cancel_asked,
    'started_at', r.started_at, 'updated_at', r.updated_at, 'finished_at', r.finished_at,
    'ms', (extract(epoch from (coalesce(r.finished_at, now()) - r.started_at)) * 1000)::bigint,
    'user_email', (select u.email from auth.users u where u.id = r.user_id))
$$;
revoke all on function public.packing_run_json(public.packing_ai_runs) from public, anon, authenticated;

-- A step reached: {job, stage, step, steps, note?; the first also title,
-- products, pieces, constraints}. → true when the run is to stop.
create or replace function public.packing_run_step(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_job text := p->>'job';
  r public.packing_ai_runs;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  insert into public.packing_ai_runs (job, title, products, pieces, constraints)
  values (v_job, left(p->>'title', 200), nullif(p->>'products', '')::int, nullif(p->>'pieces', '')::numeric,
          left(p->>'constraints', 1000))
  on conflict (job) do nothing;
  select * into r from public.packing_ai_runs where job = v_job for update;
  if r.user_id <> auth.uid() then
    raise exception 'not permitted: not your run';
  end if;
  if r.status <> 'running' then
    return true;
  end if;
  update public.packing_ai_runs
     set stage = left(p->>'stage', 40),
         step = coalesce(nullif(p->>'step', '')::int, step),
         steps = coalesce(nullif(p->>'steps', '')::int, steps),
         stages = case when jsonb_array_length(stages) < 40 then stages || jsonb_build_array(jsonb_build_object(
                    'stage', left(p->>'stage', 40), 'step', nullif(p->>'step', '')::int, 'at', now(),
                    'note', left(p->>'note', 300))) else stages end,
         title = coalesce(title, left(p->>'title', 200)),
         updated_at = now()
   where id = r.id;
  return r.cancel_asked;
end $$;

-- The end of a run: {job, status: done | failed | cancelled, error?, cause?,
-- proposal_id?, pallets?}. A run already ended keeps its end, but a failure
-- the app heard of after the function said nothing (cut off) is kept.
create or replace function public.packing_run_end(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_job text := p->>'job';
  v_status text := p->>'status';
  r public.packing_ai_runs;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_status is null or v_status not in ('done', 'failed', 'cancelled') then
    raise exception 'packing_run_bad_status';
  end if;
  insert into public.packing_ai_runs (job, title, products, pieces, constraints)
  values (v_job, left(p->>'title', 200), nullif(p->>'products', '')::int, nullif(p->>'pieces', '')::numeric,
          left(p->>'constraints', 1000))
  on conflict (job) do nothing;
  select * into r from public.packing_ai_runs where job = v_job for update;
  if r.user_id <> auth.uid() then
    raise exception 'not permitted: not your run';
  end if;
  if r.status <> 'running' then
    return false;
  end if;
  update public.packing_ai_runs
     set status = case when v_status <> 'done' and r.cancel_asked then 'cancelled' else v_status end,
         error = left(p->>'error', 1000),
         error_stage = case when v_status = 'failed' then coalesce(left(p->>'error_stage', 40), r.stage) end,
         cause = left(p->>'cause', 40),
         proposal_id = nullif(p->>'proposal_id', '')::bigint,
         pallets = nullif(p->>'pallets', '')::int,
         updated_at = now(),
         finished_at = now()
   where id = r.id;
  return true;
end $$;

-- Stop a run: asked of the function at its next step, and said stopped at
-- once (the app stops waiting). A run not yet begun is kept as stopped.
create or replace function public.packing_run_cancel(p_job text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  r public.packing_ai_runs;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  insert into public.packing_ai_runs (job, status, cancel_asked, finished_at)
  values (p_job, 'cancelled', true, now())
  on conflict (job) do nothing;
  select * into r from public.packing_ai_runs where job = p_job for update;
  if r.user_id <> auth.uid() then
    raise exception 'not permitted: not your run';
  end if;
  if r.status = 'running' then
    update public.packing_ai_runs
       set cancel_asked = true, status = 'cancelled', cause = 'cancelled', error_stage = r.stage,
           updated_at = now(), finished_at = now()
     where id = r.id;
  end if;
  return true;
end $$;

-- A run, as it goes (one's own); null when not known yet.
create or replace function public.packing_run_get(p_job text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select public.packing_run_json(r) from public.packing_ai_runs r where r.job = p_job and r.user_id = auth.uid()
$$;

-- The runs, newest first: {status?: 'failed' (failed, cut off), limit?}.
create or replace function public.packing_runs(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_only text := nullif(p->>'status', '');
  v_limit int := least(greatest(coalesce(nullif(p->>'limit', '')::int, 100), 1), 300);
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  return coalesce((
    select jsonb_agg(x.j order by x.started_at desc, x.id desc)
      from (select public.packing_run_json(r) j, r.started_at, r.id
              from public.packing_ai_runs r
             where v_only is null
                or (v_only = 'failed' and (r.status = 'failed'
                    or (r.status = 'running' and r.updated_at < now() - interval '5 minutes')))
             order by r.started_at desc, r.id desc
             limit v_limit) x), '[]'::jsonb);
end $$;

revoke all on function public.packing_run_step(jsonb) from public, anon;
revoke all on function public.packing_run_end(jsonb) from public, anon;
revoke all on function public.packing_run_cancel(text) from public, anon;
revoke all on function public.packing_run_get(text) from public, anon;
revoke all on function public.packing_runs(jsonb) from public, anon;
grant execute on function public.packing_run_step(jsonb) to authenticated;
grant execute on function public.packing_run_end(jsonb) to authenticated;
grant execute on function public.packing_run_cancel(text) to authenticated;
grant execute on function public.packing_run_get(text) to authenticated;
grant execute on function public.packing_runs(jsonb) to authenticated;
