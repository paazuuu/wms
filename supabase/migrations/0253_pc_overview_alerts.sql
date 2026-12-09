-- 0253: 発注から納品・出庫までを一目で（在庫の総数・発注と納品の差・
-- 35日アラートへの対応と責任者への知らせ・商品の下調べの進み具合）。
--
-- * pc_overview(p): every line of the open cases (or of one order / one
--   case) with what was ordered (the target of its step), delivered,
--   shipped and put on a planned shipment, and whether the delivery brought
--   it without an order (発注外). The app sums it into the stock of all
--   cases or of one, and shows the differences of order and delivery.
-- * pc_alerts(p_days) now says what kind each alert is (not_delivered,
--   short, unshipped), how many remain, who made the order, and the last
--   thing done about it; an alert a person dealt with (the rest cancelled,
--   ordered again, accepted) or put off (reminded the supplier, waiting
--   until a day) is left out until it comes due again.
-- * pc_alert_act(p): what a person did about alerts, kept in
--   pc_alert_actions.
-- * pc_alerts_notify(): each morning (09:13 JST) the people who manage
--   purchasing are told how many alerts there are (notifications).
-- * pc_order_prep(p_order_id): how much the knowledge already knows of an
--   order's products (JAN, weight), so the app can look up the rest in the
--   background after the order is saved.

create table if not exists public.pc_alert_actions (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.pc_cases(id),
  line_id bigint references public.pc_lines(id),
  alert_kind text,
  action text not null check (action in ('remind', 'wait', 'cancel_rest', 'reorder', 'accept', 'note')),
  until date,
  note text,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
create index if not exists pc_alert_actions_case_idx on public.pc_alert_actions (case_id, line_id, created_at desc);
alter table public.pc_alert_actions enable row level security;

-- The alerts, for anyone (the cron) — not granted; pc_alerts checks rights.
create or replace function public.pc_alerts_core(p_days integer default 35)
returns jsonb language sql stable security definer set search_path = '' as $$
  with today as (select (now() at time zone 'Asia/Tokyo')::date as d),
  base as (
    select c, l, t.target,
           case when coalesce(l.delivered_qty, 0) = 0 and t.target > 0 then 'not_delivered'
                when coalesce(l.delivered_qty, 0) < t.target then 'short'
                else 'unshipped' end as kind
      from public.pc_cases c
      join public.pc_lines l on l.case_id = c.id and not l.removed
      cross join lateral (
        select case when public.pc_status_rank(c.status) >= public.pc_status_rank('confirmed')
                    then greatest(coalesce(l.delivered_qty, 0), coalesce(l.confirmed_qty, 0))
                    else coalesce(l.reply_qty, l.available_qty, l.wished_qty, 0) end as target) t
     where c.status <> 'closed'
       and c.wish_date is not null
       and c.wish_date <= (select d from today) - greatest(coalesce(p_days, 35), 0)
       and l.available is distinct from 'no'
       and t.target > 0
       and l.shipped_qty < t.target
  )
  select coalesce(jsonb_agg(x order by (x->>'days')::integer desc, x->>'case_no', (x->>'line_no')::integer), '[]'::jsonb)
    from (
      select jsonb_build_object(
               'case_id', (b.c).id, 'case_no', (b.c).case_no, 'supplier_name', (b.c).supplier_name,
               'order_id', (b.c).order_id, 'order_no', o.order_no,
               'owner_name', public.user_display_name(coalesce(o.created_by, (b.c).created_by)),
               'class_code', coalesce((b.l).class_code, (b.c).class_code), 'wish_date', (b.c).wish_date,
               'days', (select d from today) - (b.c).wish_date,
               'line_id', (b.l).id, 'line_no', (b.l).line_no, 'jan_code', (b.l).jan_code, 'maker', (b.l).maker,
               'product_code', (b.l).product_code,
               'name', coalesce((b.l).name, (select p.name from public.products p where p.id = (b.l).product_id)),
               'target', b.target, 'delivered', coalesce((b.l).delivered_qty, 0), 'shipped', (b.l).shipped_qty,
               'status', (b.c).status, 'kind', b.kind,
               'remaining', case when b.kind = 'unshipped' then coalesce((b.l).delivered_qty, 0) - (b.l).shipped_qty
                                 else b.target - coalesce((b.l).delivered_qty, 0) end,
               'last_action', (select jsonb_build_object('action', a.action, 'until', a.until, 'note', a.note, 'at', a.created_at,
                                                         'by', public.user_display_name(a.created_by))
                                 from public.pc_alert_actions a
                                where a.case_id = (b.c).id and (a.line_id is null or a.line_id = (b.l).id)
                                order by a.created_at desc, a.id desc limit 1)) as x
        from base b
        left join public.pc_orders o on o.id = (b.c).order_id
       where not exists (
               select 1 from public.pc_alert_actions a
                where a.case_id = (b.c).id and (a.line_id is null or a.line_id = (b.l).id)
                  and (a.alert_kind is null or a.alert_kind = b.kind)
                  and (a.action in ('cancel_rest', 'reorder', 'accept')
                       or (a.action in ('remind', 'wait') and a.until >= (select d from today))))
    ) q
$$;
revoke execute on function public.pc_alerts_core(integer) from public, anon, authenticated;

create or replace function public.pc_alerts(p_days integer default 35)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return public.pc_alerts_core(p_days);
end;
$$;

-- What a person did about alerts. p: {items: [{case_id, line_id, kind}],
-- action, until, note}. How many were kept.
create or replace function public.pc_alert_act(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_action text := p->>'action';
  v_until date := nullif(p->>'until', '')::date;
  v_today date := (now() at time zone 'Asia/Tokyo')::date;
  v_item jsonb;
  v_n integer := 0;
begin
  if not (public.pc_can_edit() or public.pc_can_receive() or public.pc_can_ship()) then
    raise exception 'not permitted';
  end if;
  if v_action is null or v_action not in ('remind', 'wait', 'cancel_rest', 'reorder', 'accept', 'note') then
    raise exception 'pc_alert_bad_action';
  end if;
  if v_action = 'wait' and (v_until is null or v_until < v_today) then
    raise exception 'pc_alert_need_until';
  end if;
  if v_action = 'remind' and v_until is null then
    v_until := v_today + 7;
  end if;
  for v_item in select * from jsonb_array_elements(coalesce(p->'items', '[]'::jsonb)) loop
    if not exists (select 1 from public.pc_cases c where c.id = (v_item->>'case_id')::bigint) then
      continue;
    end if;
    insert into public.pc_alert_actions (case_id, line_id, alert_kind, action, until, note)
    values ((v_item->>'case_id')::bigint, nullif(v_item->>'line_id', '')::bigint, nullif(v_item->>'kind', ''), v_action,
            v_until, nullif(btrim(coalesce(p->>'note', '')), ''));
    v_n := v_n + 1;
  end loop;
  return v_n;
end;
$$;

-- The actions kept for a case, newest first.
create or replace function public.pc_alert_actions_list(p_case_id bigint)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', a.id, 'line_id', a.line_id, 'kind', a.alert_kind, 'action', a.action,
                                               'until', a.until, 'note', a.note, 'at', a.created_at,
                                               'by', public.user_display_name(a.created_by))
                            order by a.created_at desc, a.id desc), '[]'::jsonb)
    from public.pc_alert_actions a
   where a.case_id = p_case_id and public.pc_can_view()
$$;

-- Each morning: the people who manage purchasing are told of the alerts.
create or replace function public.pc_alerts_notify()
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v jsonb := public.pc_alerts_core(35);
  v_n integer := jsonb_array_length(v);
begin
  if v_n = 0 then
    return 0;
  end if;
  return public.notify_users('pc_overdue', array['purchase_order.manage'], null, null,
    jsonb_build_object('count', v_n,
                       'cases', (select count(distinct e->>'case_id') from jsonb_array_elements(v) e),
                       'oldest_days', (select max((e->>'days')::integer) from jsonb_array_elements(v) e),
                       'not_delivered', (select count(*) from jsonb_array_elements(v) e where e->>'kind' in ('not_delivered', 'short'))),
    '/', true);
end;
$$;
revoke execute on function public.pc_alerts_notify() from public, anon, authenticated;

do $$
begin
  if exists (select 1 from cron.job where jobname = 'pc-overdue-notify') then
    perform cron.unschedule('pc-overdue-notify');
  end if;
  perform cron.schedule('pc-overdue-notify', '13 0 * * *', 'select public.pc_alerts_notify();');
end;
$$;

-- Every line of the open cases (or of one order or case, closed or not):
-- ordered (the target of its step), delivered, shipped, on a planned
-- shipment. p: {warehouse_id, class_code, order_id, case_id}.
create or replace function public.pc_overview(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_order bigint := nullif(p->>'order_id', '')::bigint;
  v_case bigint := nullif(p->>'case_id', '')::bigint;
  v_wh bigint := nullif(p->>'warehouse_id', '')::bigint;
  v_cls text := nullif(upper(btrim(coalesce(p->>'class_code', ''))), '');
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by x->>'case_no', (x->>'line_no')::integer)
      from (
        select jsonb_build_object(
                 'id', l.id, 'case_id', c.id, 'case_no', c.case_no, 'supplier_name', c.supplier_name, 'status', c.status,
                 'order_id', c.order_id, 'order_no', o.order_no, 'wish_date', c.wish_date,
                 'days', case when c.wish_date is null then null else (now() at time zone 'Asia/Tokyo')::date - c.wish_date end,
                 'warehouse_id', c.warehouse_id, 'class_code', coalesce(l.class_code, c.class_code),
                 'line_no', l.line_no, 'jan_code', l.jan_code, 'product_code', l.product_code, 'maker', l.maker,
                 'name', coalesce(l.name, (select pr.name from public.products pr where pr.id = l.product_id)),
                 'ordered', t.target, 'delivered', coalesce(l.delivered_qty, 0), 'shipped', l.shipped_qty,
                 'planned', coalesce((select sum(sl.qty) from public.pc_shipment_lines sl
                                        join public.pc_shipments s on s.id = sl.shipment_id
                                       where sl.line_id = l.id and s.status = 'planned' and sl.replaced_at is null), 0),
                 'extra', l.added_at_step = 'delivery',
                 'available', l.available) as x
          from public.pc_lines l
          join public.pc_cases c on c.id = l.case_id
          left join public.pc_orders o on o.id = c.order_id
          cross join lateral (
            select case when l.available = 'no' then 0
                        when public.pc_status_rank(c.status) >= public.pc_status_rank('confirmed')
                        then coalesce(l.confirmed_qty, l.reply_qty, l.available_qty, l.wished_qty, 0)
                        else coalesce(l.reply_qty, l.available_qty, l.wished_qty, 0) end as target) t
         where not l.removed
           and (v_order is null or c.order_id = v_order)
           and (v_case is null or c.id = v_case)
           and (v_wh is null or c.warehouse_id = v_wh)
           and (v_cls is null or coalesce(l.class_code, c.class_code) = v_cls)
           and (v_order is not null or v_case is not null
                or coalesce(l.delivered_qty, 0) > l.shipped_qty
                or (c.status <> 'closed' and t.target > coalesce(l.delivered_qty, 0)))
      ) q), '[]'::jsonb);
end;
$$;

-- How much the knowledge knows of an order's products: per line, whether a
-- JAN and a weight are known, and whether the web was asked already.
create or replace function public.pc_order_prep(p_order_id bigint)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'line_no', ol.line_no, 'product_code', ol.product_code, 'maker', ol.maker, 'name', ol.name,
             'jan_code', coalesce(ol.jan_code, ol.jan_found, k.jan),
             'has_jan', coalesce(ol.jan_code, ol.jan_found, k.jan) is not null,
             'has_weight', k.weight_g is not null,
             'looked', k.web_looked_at is not null) order by ol.line_no)
      from public.pc_order_lines ol
      left join lateral (
        select pk.jan, pk.weight_g, pk.web_looked_at
          from public.product_knowledge pk
         where not coalesce(pk.archived, false)
           and ((public.pc_code_key(ol.product_code) <> '' and pk.code_key = public.pc_code_key(ol.product_code))
                or (ol.jan_code is not null and pk.jan = ol.jan_code))
         order by (pk.jan is not null) desc, (pk.weight_g is not null) desc, pk.updated_at desc nulls last
         limit 1) k on true
     where ol.order_id = p_order_id), '[]'::jsonb);
end;
$$;

grant execute on function public.pc_alerts(integer), public.pc_alert_act(jsonb), public.pc_alert_actions_list(bigint),
  public.pc_overview(jsonb), public.pc_order_prep(bigint) to authenticated;
revoke execute on function public.pc_alert_act(jsonb), public.pc_alert_actions_list(bigint),
  public.pc_overview(jsonb), public.pc_order_prep(bigint) from public, anon;

-- 品番 is the word we use (the comments of two functions said 型番).
do $$
declare
  v_fn text;
  v_def text;
  v_new text;
begin
  foreach v_fn in array array['public.knowledge_lookup(jsonb)', 'public.pc_code_search(jsonb)'] loop
    begin
      v_def := pg_get_functiondef(v_fn::regprocedure);
    exception when undefined_function then
      continue;
    end;
    v_new := replace(v_def, '型番', '品番');
    if v_new <> v_def then
      execute v_new;
    end if;
  end loop;
end;
$$;
