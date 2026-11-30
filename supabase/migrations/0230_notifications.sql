-- 通知 (0230): what happened that someone should know about — 入荷予定が
-- 登録された, 検品待ちになった, 出庫予定が登録された / 出庫した, エラーが
-- 記録された — kept per person, shown under the bell in the app (and, while
-- the app is open, as a browser or phone notification).
--
-- * Written only by the triggers below (never by the app), each guarded so a
--   notification that cannot be made never stops the work that caused it.
-- * Who hears of what: those whose roles carry one of the kind's permissions
--   and who may see the warehouse it happened in (system / company
--   administrators see every warehouse) — but never the person who did it.
-- * The same kind arriving again for someone, unread, within ten minutes
--   (an hour for errors) is counted on the same row: a file of fifty plans is
--   one notification "and 49 more", not fifty.
-- * Each person may switch kinds off (notification_prefs).
-- * The words are the app's (in the reader's language): a row keeps the kind
--   and its facts (params), never a sentence.
-- Its own tables, joined to nothing; emptied with the work on システムの初期化.

create table if not exists public.notifications (
  id bigint generated always as identity primary key,
  user_id uuid not null,
  kind text not null check (kind in ('inbound_plan', 'inspection_waiting', 'outbound_planned',
                                     'outbound_shipped', 'app_error')),
  params jsonb not null default '{}'::jsonb,
  link text,
  warehouse_id bigint,
  times integer not null default 1,
  created_at timestamptz not null default now(),
  read_at timestamptz
);
create index if not exists notifications_user on public.notifications (user_id, created_at desc);
create index if not exists notifications_unread on public.notifications (user_id, kind, created_at desc) where read_at is null;
alter table public.notifications enable row level security;

create table if not exists public.notification_prefs (
  user_id uuid primary key,
  off_kinds text[] not null default '{}',
  updated_at timestamptz not null default now()
);
alter table public.notification_prefs enable row level security;

-- Tell [kind] to everyone it concerns (see the head of this file). Never
-- raises.
create or replace function public.notify_users(
  p_kind text, p_perms text[], p_warehouse_id bigint, p_actor uuid,
  p_params jsonb, p_link text, p_admins boolean default false)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid;
  v_id bigint;
  v_n integer := 0;
  v_window interval := case when p_kind = 'app_error' then interval '1 hour' else interval '10 minutes' end;
begin
  for v_user in
    select u.id from public.app_users u
     where coalesce(u.status, 'active') = 'active'
       and u.id is distinct from p_actor
       and (exists (select 1 from public.user_roles ur
                      join public.role_permissions rp on rp.role_id = ur.role_id
                      join public.permissions pm on pm.id = rp.permission_id
                     where ur.user_id = u.id and pm.code = any(p_perms))
            or (p_admins and exists (select 1 from public.user_roles ur join public.roles r on r.id = ur.role_id
                                      where ur.user_id = u.id and r.code = 'system_admin')))
       and (p_warehouse_id is null
            or exists (select 1 from public.user_roles ur join public.roles r on r.id = ur.role_id
                        where ur.user_id = u.id and r.code in ('system_admin', 'company_admin'))
            or exists (select 1 from public.user_warehouses uw
                        where uw.user_id = u.id and uw.warehouse_id = p_warehouse_id))
       and not exists (select 1 from public.notification_prefs np
                        where np.user_id = u.id and p_kind = any(np.off_kinds))
  loop
    select id into v_id from public.notifications
     where user_id = v_user and kind = p_kind and read_at is null
       and created_at > now() - v_window
     order by created_at desc limit 1;
    if v_id is not null then
      update public.notifications
         set times = times + 1, params = coalesce(p_params, '{}'::jsonb), link = p_link,
             warehouse_id = p_warehouse_id, created_at = now()
       where id = v_id;
    else
      insert into public.notifications (user_id, kind, params, link, warehouse_id)
      values (v_user, p_kind, coalesce(p_params, '{}'::jsonb), p_link, p_warehouse_id);
    end if;
    v_n := v_n + 1;
  end loop;
  return v_n;
exception when others then
  return 0;
end;
$$;
revoke execute on function public.notify_users(text, text[], bigint, uuid, jsonb, text, boolean) from public, anon, authenticated;
grant execute on function public.notify_users(text, text[], bigint, uuid, jsonb, text, boolean) to service_role;

-- 入荷予定が登録された.
create or replace function public.notify_on_delivery_plan()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  begin
    perform public.notify_users('inbound_plan', array['receiving.view', 'receiving.confirm', 'inspection.confirm'],
      new.warehouse_id, coalesce(new.created_by, auth.uid()),
      jsonb_strip_nulls(jsonb_build_object('id', new.id, 'supplier', new.supplier_name,
        'number', coalesce(new.delivery_number, new.doc_number), 'date', new.expected_arrival_date)),
      'delivery');
  exception when others then
    null;
  end;
  return null;
end;
$$;
revoke execute on function public.notify_on_delivery_plan() from public, anon, authenticated;
create or replace trigger delivery_plans_notify after insert on public.delivery_plans
  for each row execute function public.notify_on_delivery_plan();

-- 検品待ちになった (a stock file sent to inspection).
create or replace function public.notify_on_master_import()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  begin
    if new.status = 'awaiting_inspection'
       and (tg_op = 'INSERT' or old.status is distinct from new.status) then
      perform public.notify_users('inspection_waiting', array['inspection.view', 'inspection.confirm'],
        new.warehouse_id, coalesce(new.stock_by, new.created_by, auth.uid()),
        jsonb_strip_nulls(jsonb_build_object('id', new.id, 'file', new.original_name,
          'supplier', new.note_supplier, 'lines', new.line_count)),
        'stock_inspection');
    end if;
  exception when others then
    null;
  end;
  return null;
end;
$$;
revoke execute on function public.notify_on_master_import() from public, anon, authenticated;
create or replace trigger master_imports_notify after insert or update of status on public.master_imports
  for each row execute function public.notify_on_master_import();

-- 出庫予定が登録された / 出庫した.
create or replace function public.notify_on_outbound_file()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_params jsonb;
begin
  begin
    v_params := jsonb_strip_nulls(jsonb_build_object('id', new.id, 'file', new.file_name,
      'destination', new.destination, 'quantity', new.quantity_total,
      'date', coalesce(new.planned_on, new.shipped_on)));
    if new.undone_at is null and new.status = 'planned' and tg_op = 'INSERT' then
      perform public.notify_users('outbound_planned', array['pick.confirm', 'pack.complete', 'ship.complete'],
        new.warehouse_id, coalesce(new.created_by, auth.uid()), v_params, 'outbound_file');
    elsif new.undone_at is null and new.status = 'shipped'
          and (tg_op = 'INSERT' or old.status is distinct from new.status) then
      perform public.notify_users('outbound_shipped', array['ship.complete', 'sales_order.view', 'report.view'],
        new.warehouse_id, coalesce(new.shipped_by, new.created_by, auth.uid()),
        v_params || jsonb_strip_nulls(jsonb_build_object('shipped', new.shipped_total, 'short', nullif(new.short_total, 0))),
        'outbound_file');
    end if;
  exception when others then
    null;
  end;
  return null;
end;
$$;
revoke execute on function public.notify_on_outbound_file() from public, anon, authenticated;
create or replace trigger outbound_files_notify after insert or update of status on public.outbound_files
  for each row execute function public.notify_on_outbound_file();

-- エラーが記録された: to those who read the エラーログ (not to whoever met it).
create or replace function public.notify_on_app_error()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  begin
    perform public.notify_users('app_error', array['audit.view', 'user.manage'], null, new.user_id,
      jsonb_strip_nulls(jsonb_build_object('id', new.id, 'message', left(new.message, 200),
        'status', new.status, 'place', new.place, 'by', public.user_display_name(new.user_id))),
      'error_log', true);
  exception when others then
    null;
  end;
  return null;
end;
$$;
revoke execute on function public.notify_on_app_error() from public, anon, authenticated;
create or replace trigger app_error_logs_notify after insert on public.app_error_logs
  for each row execute function public.notify_on_app_error();

-- The signed-in person's notifications, newest first (the last 30 days), and
-- how many are unread.
create or replace function public.notifications_list(p_limit integer default 50)
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'unread', (select count(*) from public.notifications
                where user_id = auth.uid() and read_at is null and created_at > now() - interval '30 days'),
    'items', coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc, x.id desc) from (
       select n.id, n.kind, n.params, n.link, n.warehouse_id, n.times, n.created_at, n.read_at,
              (select w.name from public.warehouses w where w.id = n.warehouse_id) as warehouse_name
         from public.notifications n
        where n.user_id = auth.uid() and n.created_at > now() - interval '30 days'
        order by n.created_at desc, n.id desc
        limit least(greatest(coalesce(p_limit, 50), 1), 200)) x), '[]'::jsonb))
   where auth.uid() is not null;
$$;
grant execute on function public.notifications_list(integer) to authenticated, service_role;
revoke execute on function public.notifications_list(integer) from public, anon;

-- Read: those in [p_ids], or all of them when null. How many were marked.
create or replace function public.notifications_mark_read(p_ids bigint[] default null)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v integer;
begin
  if auth.uid() is null then
    raise exception 'not signed in';
  end if;
  update public.notifications set read_at = now()
   where user_id = auth.uid() and read_at is null
     and (p_ids is null or id = any(p_ids));
  get diagnostics v = row_count;
  return v;
end;
$$;
grant execute on function public.notifications_mark_read(bigint[]) to authenticated, service_role;
revoke execute on function public.notifications_mark_read(bigint[]) from public, anon;

create or replace function public.notification_prefs_get()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('off', coalesce((select to_jsonb(off_kinds) from public.notification_prefs
                                              where user_id = auth.uid()), '[]'::jsonb))
   where auth.uid() is not null;
$$;
grant execute on function public.notification_prefs_get() to authenticated, service_role;
revoke execute on function public.notification_prefs_get() from public, anon;

create or replace function public.notification_prefs_set(p_off text[])
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'not signed in';
  end if;
  insert into public.notification_prefs (user_id, off_kinds, updated_at)
  values (auth.uid(),
          array(select distinct k from unnest(coalesce(p_off, '{}')) k
                 where k in ('inbound_plan', 'inspection_waiting', 'outbound_planned', 'outbound_shipped', 'app_error')),
          now())
  on conflict (user_id) do update set off_kinds = excluded.off_kinds, updated_at = now();
  return true;
end;
$$;
grant execute on function public.notification_prefs_set(text[]) to authenticated, service_role;
revoke execute on function public.notification_prefs_set(text[]) from public, anon;

-- システムの初期化 empties the notifications with the work they tell of.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.system_reset(text,jsonb)'::regprocedure);
  n := replace(d, $a$'supplier_answers', 'supplier_answer_files'];$a$,
                  $b$'supplier_answers', 'supplier_answer_files', 'notifications'];$b$);
  if n = d then raise exception 'system_reset: work list not found'; end if;
  execute n;
end $$;
