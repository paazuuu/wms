-- 0254: 仕入れの知らせ（責任者への警告）. The notifications table of the
-- warehouse app takes only its own kinds, so purchasing keeps its own: each
-- morning pc_alerts_notify() leaves, for each person who manages purchasing
-- (purchase_order.manage, or a system admin), one notice of the alerts past
-- 35 days; the app shows it under the bell until they mark it seen.

create table if not exists public.pc_notices (
  id bigint generated always as identity primary key,
  user_id uuid not null,
  kind text not null,
  params jsonb not null default '{}'::jsonb,
  link text,
  created_at timestamptz not null default now(),
  read_at timestamptz
);
create index if not exists pc_notices_user_idx on public.pc_notices (user_id, read_at, created_at desc);
alter table public.pc_notices enable row level security;

create or replace function public.pc_alerts_notify()
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v jsonb := public.pc_alerts_core(35);
  v_n integer := jsonb_array_length(v);
  v_params jsonb;
  v_users integer := 0;
begin
  if v_n = 0 then
    return 0;
  end if;
  v_params := jsonb_build_object(
    'count', v_n,
    'cases', (select count(distinct e->>'case_id') from jsonb_array_elements(v) e),
    'oldest_days', (select max((e->>'days')::integer) from jsonb_array_elements(v) e),
    'not_delivered', (select count(*) from jsonb_array_elements(v) e where e->>'kind' in ('not_delivered', 'short')),
    'unshipped', (select count(*) from jsonb_array_elements(v) e where e->>'kind' = 'unshipped'));
  -- Yesterday's notice not seen yet is brought up to date, not repeated.
  update public.pc_notices n
     set params = v_params, created_at = now()
   where n.kind = 'overdue' and n.read_at is null;
  insert into public.pc_notices (user_id, kind, params, link)
  select u.id, 'overdue', v_params, '/'
    from public.app_users u
   where coalesce(u.status, 'active') = 'active'
     and (exists (select 1 from public.user_roles ur
                    join public.role_permissions rp on rp.role_id = ur.role_id
                    join public.permissions pm on pm.id = rp.permission_id
                   where ur.user_id = u.id and pm.code = 'purchase_order.manage')
          or exists (select 1 from public.user_roles ur join public.roles r on r.id = ur.role_id
                      where ur.user_id = u.id and r.code = 'system_admin'))
     and not exists (select 1 from public.pc_notices n where n.user_id = u.id and n.kind = 'overdue' and n.read_at is null);
  get diagnostics v_users = row_count;
  return v_users;
end;
$$;
revoke execute on function public.pc_alerts_notify() from public, anon, authenticated;

-- The caller's notices not yet seen (and the last few seen), newest first.
create or replace function public.pc_notices_list()
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', n.id, 'kind', n.kind, 'params', n.params, 'link', n.link,
                                               'at', n.created_at, 'read_at', n.read_at)
                            order by n.read_at is not null, n.created_at desc), '[]'::jsonb)
    from (select * from public.pc_notices n
           where n.user_id = auth.uid()
             and (n.read_at is null or n.read_at > now() - interval '7 days')
           order by n.created_at desc limit 20) n
$$;

-- A notice marked seen.
create or replace function public.pc_notice_read(p_id bigint)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  update public.pc_notices set read_at = now() where id = p_id and user_id = auth.uid() and read_at is null;
  return found;
end;
$$;

grant execute on function public.pc_notices_list(), public.pc_notice_read(bigint) to authenticated;
revoke execute on function public.pc_notices_list(), public.pc_notice_read(bigint) from public, anon;
