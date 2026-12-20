-- 0304: 二重払いの資料を裏で作る — the 資料 (PDF) of each finding of
-- pc_pay_checks (0303) made in the background, kept in procurement-files,
-- and shown on the dashboard once it is made.
--
-- The PDF is made by the app (its pages, fonts and boxes are drawn there),
-- by whoever has it open with the right to upload: it claims a finding
-- (pc_pay_report_claim), makes the PDF, puts it in its folder and says so
-- (pc_pay_report_done). A claim not finished in 10 minutes (the app closed)
-- may be taken by another. A finding whose content changes (paid now,
-- refunded, a new paper) gets a new 資料: each report keeps the signature of
-- what it was made from (sig).
--
-- pc_pay_reports() gives each finding now open with its latest report.

create table if not exists public.pc_pay_reports (
  id bigint generated always as identity primary key,
  kind text not null,
  first_id bigint not null,
  second_id bigint not null,
  sig text not null,
  state text not null default 'making' check (state in ('making', 'ready', 'failed')),
  folder text not null,
  path text,
  file_name text,
  size bigint,
  error text,
  tries int not null default 1,
  started_at timestamptz not null default now(),
  started_by uuid default auth.uid(),
  finished_at timestamptz,
  unique (kind, first_id, second_id, sig)
);
comment on table public.pc_pay_reports is '二重払いの資料（PDF）を裏で作った記録（0304）。';
alter table public.pc_pay_reports enable row level security;
revoke all on public.pc_pay_reports from public, anon, authenticated;

-- What a finding is made from, for its report: all of it but whether it was
-- set aside.
create or replace function public.pc_pay_check_sig(p_finding jsonb)
returns text language sql immutable set search_path = '' as $$
  select md5((p_finding - 'ok')::text)
$$;

-- Each finding now open (not set aside) with its latest report:
-- [{finding, report: {id, state, path, file_name, size, error, started_at,
--   finished_at, current}}]. current: made from the finding as it is now.
create or replace function public.pc_pay_reports(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_out jsonb := '[]'::jsonb;
  f jsonb;
  v_sig text;
  r public.pc_pay_reports;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for f in select * from jsonb_array_elements(public.pc_pay_checks('{}'::jsonb)) loop
    v_sig := public.pc_pay_check_sig(f);
    select * into r from public.pc_pay_reports x
     where x.kind = f->>'kind' and x.first_id = (f#>>'{first,id}')::bigint and x.second_id = (f#>>'{second,id}')::bigint
     order by (x.sig = v_sig) desc, (x.state = 'ready') desc, x.started_at desc, x.id desc
     limit 1;
    v_out := v_out || jsonb_build_array(jsonb_build_object(
      'finding', f,
      'report', case when r.id is null then null else jsonb_build_object(
        'id', r.id, 'state', r.state, 'path', r.path, 'file_name', r.file_name, 'size', r.size, 'error', r.error,
        'started_at', r.started_at, 'finished_at', r.finished_at, 'current', r.sig = v_sig,
        -- A claim left unfinished for 10 minutes: its maker has gone.
        'stale', r.state = 'making' and r.started_at < now() - interval '10 minutes') end));
  end loop;
  return v_out;
end $$;

-- Claim a finding to make its 資料: {kind, first_id, second_id} →
-- {id, folder, sig} when this caller is to make it now, or null when it is
-- made or being made (or the finding is not open).
create or replace function public.pc_pay_report_claim(p jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_kind text := p->>'kind';
  v_first bigint := nullif(p->>'first_id', '')::bigint;
  v_second bigint := nullif(p->>'second_id', '')::bigint;
  f jsonb;
  v_sig text;
  r public.pc_pay_reports;
begin
  if not (public.pc_can_receive() or public.pc_can_ship()) then
    raise exception 'not permitted: receiving.confirm or ship.complete required';
  end if;
  select e into f from jsonb_array_elements(public.pc_pay_checks('{}'::jsonb)) e
   where e->>'kind' = v_kind and (e#>>'{first,id}')::bigint = v_first and (e#>>'{second,id}')::bigint = v_second
   limit 1;
  if f is null then
    return null;
  end if;
  v_sig := public.pc_pay_check_sig(f);
  select * into r from public.pc_pay_reports x
   where x.kind = v_kind and x.first_id = v_first and x.second_id = v_second and x.sig = v_sig
   for update;
  if r.id is null then
    insert into public.pc_pay_reports (kind, first_id, second_id, sig, folder)
    values (v_kind, v_first, v_second, v_sig, 'w' || nextval('public.pc_workspace_seq'))
    on conflict (kind, first_id, second_id, sig) do nothing
    returning * into r;
    if r.id is null then
      return null;
    end if;
    return jsonb_build_object('id', r.id, 'folder', r.folder, 'sig', r.sig);
  end if;
  if r.state = 'ready' or (r.state = 'making' and r.started_at >= now() - interval '10 minutes')
     -- A 資料 that could not be made is tried again at most 3 times, each
     -- after 10 minutes, unless a person asks (p.again).
     or (r.state = 'failed' and not coalesce((p->>'again')::boolean, false)
         and (r.tries >= 3 or r.finished_at >= now() - interval '10 minutes')) then
    return null;
  end if;
  update public.pc_pay_reports
     set state = 'making', started_at = now(), started_by = auth.uid(), finished_at = null, error = null,
         tries = case when r.state = 'failed' then r.tries + 1 else r.tries end
   where id = r.id;
  return jsonb_build_object('id', r.id, 'folder', r.folder, 'sig', r.sig);
end $$;

-- Say a claimed 資料 made ({id, path, file_name, size}) or not ({id, error}).
create or replace function public.pc_pay_report_done(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  v_path text := nullif(p->>'path', '');
  r public.pc_pay_reports;
begin
  if not (public.pc_can_receive() or public.pc_can_ship()) then
    raise exception 'not permitted: receiving.confirm or ship.complete required';
  end if;
  select * into r from public.pc_pay_reports where id = v_id for update;
  if r.id is null then
    raise exception 'pc_pay_report_unknown';
  end if;
  -- Only a file in the report's own folder.
  if v_path is not null and split_part(v_path, '/', 1) <> r.folder then
    raise exception 'pc_pay_report_bad_path';
  end if;
  update public.pc_pay_reports
     set state = case when v_path is null then 'failed' else 'ready' end,
         path = v_path,
         file_name = nullif(p->>'file_name', ''),
         size = nullif(p->>'size', '')::bigint,
         error = case when v_path is null then left(coalesce(nullif(p->>'error', ''), 'failed'), 300) end,
         finished_at = now()
   where id = v_id;
  return true;
end $$;

revoke all on function public.pc_pay_check_sig(jsonb) from public, anon;
revoke all on function public.pc_pay_reports(jsonb) from public, anon;
revoke all on function public.pc_pay_report_claim(jsonb) from public, anon;
revoke all on function public.pc_pay_report_done(jsonb) from public, anon;
grant execute on function public.pc_pay_check_sig(jsonb) to authenticated;
grant execute on function public.pc_pay_reports(jsonb) to authenticated;
grant execute on function public.pc_pay_report_claim(jsonb) to authenticated;
grant execute on function public.pc_pay_report_done(jsonb) to authenticated;
