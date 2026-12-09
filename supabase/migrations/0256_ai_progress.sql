-- 0256: what the AI is doing, as it does it. A reading (procurement-read)
-- given a job id reports each step — the file received, the rules used, the
-- products to match, the AI reading, the lines read, the checks, harness²'s
-- edits — and the app shows them in its work log while it waits. One row
-- per job, its lines appended; only the person who started it reads it.

create table if not exists public.ai_progress (
  job text primary key,
  user_id uuid not null default auth.uid(),
  lines jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);
create index if not exists ai_progress_updated_idx on public.ai_progress (updated_at);
alter table public.ai_progress enable row level security;

-- A step of job [p_job]: state running / done / failed / info.
create or replace function public.ai_progress_add(p_job text, p_state text, p_text text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_line jsonb;
begin
  if auth.uid() is null or coalesce(p_job, '') !~ '^[A-Za-z0-9_-]{8,64}$' then
    return false;
  end if;
  v_line := jsonb_build_object('at', now(), 'state',
              case when p_state in ('running', 'done', 'failed', 'info') then p_state else 'info' end,
              'text', left(coalesce(p_text, ''), 300));
  insert into public.ai_progress (job, user_id, lines) values (p_job, auth.uid(), jsonb_build_array(v_line))
  on conflict (job) do update
    set lines = case when jsonb_array_length(public.ai_progress.lines) < 200
                     then public.ai_progress.lines || v_line else public.ai_progress.lines end,
        updated_at = now()
    where public.ai_progress.user_id = auth.uid();
  return true;
end;
$$;

-- The steps of the caller's job [p_job] so far.
create or replace function public.ai_progress_get(p_job text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce((select a.lines from public.ai_progress a where a.job = p_job and a.user_id = auth.uid()), '[]'::jsonb)
$$;

grant execute on function public.ai_progress_add(text, text, text), public.ai_progress_get(text) to authenticated;
revoke execute on function public.ai_progress_add(text, text, text), public.ai_progress_get(text) from public, anon;
