-- 0268: 裏の変更記録（注文の見出し・注文明細・出庫とインボイスの項目）
--
-- What a person changes on an order (its title, 識別コード, warehouse, wish
-- date …), on its lines (counts, codes, names …) and on a shipment (its
-- date, destination, invoice's details …) is kept behind: who, when, and
-- only the fields that changed, before → after. Nothing of it is shown on
-- the screens; it goes into the order's records (pc_order_changes), as the
-- case's lines' 修正履歴 (pc_line_changes) already does.

create table if not exists public.pc_changes (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  by_user uuid default auth.uid(),
  order_id bigint,
  shipment_id bigint,
  tbl text not null,
  row_id bigint not null,
  op text not null check (op in ('insert', 'update')),
  before jsonb,
  after jsonb
);
create index if not exists pc_changes_order on public.pc_changes (order_id, at);
create index if not exists pc_changes_shipment on public.pc_changes (shipment_id, at);
alter table public.pc_changes enable row level security;
revoke all on public.pc_changes from anon, authenticated;
comment on table public.pc_changes is
  '注文・注文明細・出庫（インボイスの項目を含む）の変更記録。誰が・いつ・変わった項目だけを前→後で残す（画面には出さない）（0268）。';

-- The fields of [a] and [b] that differ (but [skip]), as they were and are.
create or replace function public.pc_jsonb_changed(a jsonb, b jsonb, skip text[] default '{}')
returns table (before jsonb, after jsonb) language sql immutable set search_path = '' as $$
  select coalesce(jsonb_object_agg(k, a -> k), '{}'::jsonb), coalesce(jsonb_object_agg(k, b -> k), '{}'::jsonb)
    from (select distinct k from jsonb_object_keys(coalesce(a, '{}'::jsonb) || coalesce(b, '{}'::jsonb)) k
           where not (k = any (skip)) and (a -> k) is distinct from (b -> k)) s
$$;

create or replace function public.pc_changes_track()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  b jsonb := to_jsonb(new);
  a jsonb := case when tg_op = 'UPDATE' then to_jsonb(old) end;
  bf jsonb;
  af jsonb;
begin
  select x.before, x.after into bf, af
    from public.pc_jsonb_changed(a, b, array['updated_at', 'updated_by', 'created_at', 'created_by']) x;
  if tg_op = 'UPDATE' and af = '{}'::jsonb then
    return null;
  end if;
  insert into public.pc_changes (order_id, shipment_id, tbl, row_id, op, before, after)
  values (case tg_table_name when 'pc_orders' then (b->>'id')::bigint when 'pc_order_lines' then (b->>'order_id')::bigint end,
          case tg_table_name when 'pc_shipments' then (b->>'id')::bigint end,
          tg_table_name, (b->>'id')::bigint, lower(tg_op),
          case when tg_op = 'UPDATE' then bf end, af);
  return null;
end;
$$;

do $$
begin
  if not exists (select 1 from pg_trigger where tgname = 'pc_orders_track') then
    create trigger pc_orders_track after insert or update on public.pc_orders
      for each row execute function public.pc_changes_track();
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'pc_order_lines_track') then
    create trigger pc_order_lines_track after insert or update on public.pc_order_lines
      for each row execute function public.pc_changes_track();
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'pc_shipments_track') then
    create trigger pc_shipments_track after insert or update on public.pc_shipments
      for each row execute function public.pc_changes_track();
  end if;
end $$;

-- Everything changed on an order, oldest first: the order and its lines,
-- the shipments that carry its goods, its cases' lines (修正履歴).
create or replace function public.pc_order_changes(p_id bigint)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by x->>'at', x->>'id')
      from (
        select jsonb_build_object('id', 'c' || ch.id, 'at', ch.at, 'by', public.user_display_name(ch.by_user),
                                  'what', ch.tbl, 'row_id', ch.row_id, 'op', ch.op, 'before', ch.before, 'after', ch.after) as x
          from public.pc_changes ch
         where ch.order_id = p_id
            or ch.shipment_id in (select sl.shipment_id from public.pc_shipment_lines sl
                                    join public.pc_lines l on l.id = sl.line_id
                                    join public.pc_cases c on c.id = l.case_id
                                   where c.order_id = p_id)
        union all
        select jsonb_build_object('id', 'l' || lc.id, 'at', lc.at, 'by', public.user_display_name(lc.by_user),
                                  'what', 'pc_lines', 'row_id', lc.line_id, 'op', 'update',
                                  'before', d.before, 'after', d.after, 'note', lc.note)
          from public.pc_line_changes lc
          join public.pc_cases c on c.id = lc.case_id
          cross join lateral public.pc_jsonb_changed(lc.before, lc.after, array['updated_at']) d
         where c.order_id = p_id
      ) q), '[]'::jsonb);
end;
$$;
grant execute on function public.pc_order_changes(bigint) to authenticated, service_role;
revoke execute on function public.pc_order_changes(bigint) from public, anon;
