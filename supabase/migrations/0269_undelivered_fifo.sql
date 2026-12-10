-- 0269: 未納品の一覧（期日つき）・在庫は注文の古い順に（先入れ先出し）
--
-- 1. pc_undelivered(): every product ordered (確定) and not all delivered,
--    across the open orders, with its due date (the case's wish date, else
--    the order's), when it was ordered, and the last time someone asked the
--    supplier about it (pc_alert_actions) — so the person in charge can ask,
--    then cancel what will not come.
-- 2. pc_stock: each line with its order's time and wish date, the oldest
--    order first, so the same product of one 識別コード is shipped from the
--    oldest order first.

create or replace function public.pc_undelivered(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by x->>'due' nulls last, x->>'supplier_name', x->>'order_no', (x->>'line_no')::integer)
      from (
        select public.pc_line_json(l) || jsonb_build_object(
                 'case_id', c.id, 'case_no', c.case_no, 'supplier_name', c.supplier_name, 'case_status', c.status,
                 'order_id', o.id, 'order_no', o.order_no, 'case_class_code', c.class_code,
                 'due', coalesce(c.wish_date, o.wish_date),
                 'ordered_at', (select max(s.happened_at) from public.pc_steps s where s.case_id = c.id and s.kind = 'confirm'),
                 'asked', (select jsonb_build_object('action', a.action, 'at', a.created_at, 'until', a.until, 'note', a.note,
                                                     'by', public.user_display_name(a.created_by))
                             from public.pc_alert_actions a
                            where a.case_id = c.id and (a.line_id is null or a.line_id = l.id)
                              and a.action in ('remind', 'wait', 'note')
                            order by a.created_at desc, a.id desc limit 1)) as x
          from public.pc_lines l
          join public.pc_cases c on c.id = l.case_id
          left join public.pc_orders o on o.id = c.order_id
         where not l.removed and c.status <> 'closed'
           and coalesce(l.confirmed_qty, 0) > coalesce(l.delivered_qty, 0)
           and (o.id is null or (o.closed_at is null and not o.draft))
      ) q), '[]'::jsonb);
end;
$$;
grant execute on function public.pc_undelivered(jsonb) to authenticated, service_role;
revoke execute on function public.pc_undelivered(jsonb) from public, anon;

do $do$
declare
  src text := pg_get_functiondef('public.pc_stock(bigint,text,bigint)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, $x$'order_id', c.order_id, 'order_no', (select o.order_no from public.pc_orders o where o.id = c.order_id),$x$,
                      $x$'order_id', c.order_id, 'order_no', (select o.order_no from public.pc_orders o where o.id = c.order_id),
                 'order_at', (select o.created_at from public.pc_orders o where o.id = c.order_id),
                 'order_wish_date', (select o.wish_date from public.pc_orders o where o.id = c.order_id),$x$);
  dst := replace(dst, $x$jsonb_agg(x order by x->>'case_no', (x->>'line_no')::integer)$x$,
                      $x$jsonb_agg(x order by x->>'order_at' nulls last, x->>'case_no', (x->>'line_no')::integer)$x$);
  if dst = src or position('order_wish_date' in dst) = 0 or position($x$x->>'order_at' nulls last$x$ in dst) = 0 then
    raise exception 'pc_stock not changed as expected';
  end if;
  execute dst;
end $do$;
