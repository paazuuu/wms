-- 0271: 期日の日数を設定に・期日は正式発注日から・設定はシステム管理者だけ
--
-- 1. pc_settings: values a system administrator sets (system.settings):
--    due_days (期日: 発注日 + n 日, 35 at first) and due_warn_days (赤にする
--    残り日数, 7). pc_settings_get() for everyone who sees orders,
--    pc_settings_set(p) for the administrator only.
-- 2. 発注日 is the day of the 正式発注 (the case's confirm step); before it
--    the order sheet's day is its 作成日 (wish_date). The due date counts
--    from 発注日, else 作成日 — in pc_undelivered and in the alerts.

insert into public.permissions (code, description)
select 'system.settings', 'システムの設定（期日の日数など）を変える'
 where not exists (select 1 from public.permissions where code = 'system.settings');
insert into public.role_permissions (role_id, permission_id)
select r.id, p.id from public.roles r, public.permissions p
 where r.code = 'system_admin' and p.code = 'system.settings'
   and not exists (select 1 from public.role_permissions x where x.role_id = r.id and x.permission_id = p.id);

create table if not exists public.pc_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid
);
alter table public.pc_settings enable row level security;
revoke all on public.pc_settings from anon, authenticated;
insert into public.pc_settings (key, value) values ('due_days', '35'::jsonb), ('due_warn_days', '7'::jsonb)
on conflict (key) do nothing;
comment on table public.pc_settings is
  'システム管理者が変える設定（due_days: 期日＝発注日＋n日、due_warn_days: 赤にする残り日数）（0271）。';

create or replace function public.pc_due_days()
returns integer language sql stable security definer set search_path = '' as $$
  select least(greatest(coalesce((select (value #>> '{}')::integer from public.pc_settings where key = 'due_days'), 35), 1), 365)
$$;
grant execute on function public.pc_due_days() to authenticated, service_role;
revoke execute on function public.pc_due_days() from public, anon;

create or replace function public.pc_settings_get()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((select jsonb_object_agg(key, value) from public.pc_settings), '{}'::jsonb);
end;
$$;
grant execute on function public.pc_settings_get() to authenticated, service_role;
revoke execute on function public.pc_settings_get() from public, anon;

create or replace function public.pc_settings_set(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_days integer := nullif(p->>'due_days', '')::integer;
  v_warn integer := nullif(p->>'due_warn_days', '')::integer;
begin
  if auth.uid() is null or not public.has_permission('system.settings') then
    raise exception 'not permitted: system.settings required';
  end if;
  if v_days is not null then
    if v_days < 1 or v_days > 365 then
      raise exception 'pc_setting_range';
    end if;
    insert into public.pc_settings (key, value, updated_at, updated_by) values ('due_days', to_jsonb(v_days), now(), auth.uid())
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = auth.uid();
  end if;
  if v_warn is not null then
    if v_warn < 0 or v_warn > 90 then
      raise exception 'pc_setting_range';
    end if;
    insert into public.pc_settings (key, value, updated_at, updated_by) values ('due_warn_days', to_jsonb(v_warn), now(), auth.uid())
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = auth.uid();
  end if;
  return true;
end;
$$;
grant execute on function public.pc_settings_set(jsonb) to authenticated, service_role;
revoke execute on function public.pc_settings_set(jsonb) from public, anon;

-- pc_undelivered: 発注日 = the 正式発注's day, else 作成日; due by the setting.
do $do$
declare
  src text := pg_get_functiondef('public.pc_undelivered(jsonb)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, $x$'ordered_on', coalesce(c.wish_date, o.wish_date),
                 'due', coalesce(c.wish_date, o.wish_date) + 35,$x$,
                      $x$'made_on', coalesce(c.wish_date, o.wish_date),
                 'ordered_on', (select max(s.happened_at at time zone 'Asia/Tokyo')::date from public.pc_steps s
                                 where s.case_id = c.id and s.kind = 'confirm'),
                 'due', coalesce((select max(s.happened_at at time zone 'Asia/Tokyo')::date from public.pc_steps s
                                   where s.case_id = c.id and s.kind = 'confirm'),
                                 c.wish_date, o.wish_date) + public.pc_due_days(),$x$);
  if dst = src then
    raise exception 'pc_undelivered not changed as expected';
  end if;
  execute dst;
end $do$;

-- pc_alerts_core: the same day counted from, and the setting's days.
do $do$
declare
  src text := pg_get_functiondef('public.pc_alerts_core(integer)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, $x$    select c, l, t.target,$x$,
                      $x$    select c, l, t.target,
           coalesce((select max(s.happened_at at time zone 'Asia/Tokyo')::date from public.pc_steps s
                      where s.case_id = c.id and s.kind = 'confirm'), c.wish_date) as base_day,$x$);
  dst := replace(dst, $x$       and c.wish_date is not null
       and c.wish_date <= (select d from today) - greatest(coalesce(p_days, 35), 0)$x$,
                      $x$       and coalesce((select max(s.happened_at at time zone 'Asia/Tokyo')::date from public.pc_steps s
                      where s.case_id = c.id and s.kind = 'confirm'), c.wish_date)
           <= (select d from today) - public.pc_due_days()$x$);
  dst := replace(dst, $x$'days', (select d from today) - (b.c).wish_date,$x$,
                      $x$'days', (select d from today) - b.base_day,$x$);
  if dst = src or position('b.base_day' in dst) = 0 or position('pc_due_days()' in dst) = 0 then
    raise exception 'pc_alerts_core not changed as expected';
  end if;
  execute dst;
end $do$;
