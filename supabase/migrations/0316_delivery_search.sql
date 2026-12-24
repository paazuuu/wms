-- 0316: 未納・納品の確認. Every product ordered, with what came of it and
-- when, to be searched at any time: a product left over at the first
-- delivery stayed on the 未納品 page only until the rest came, and then was
-- nowhere to be found.
-- p: q (words, each in 品番, JAN, name, maker, supplier, order or case no.),
--    state: open (ordered more than came), later (short at the case's first
--    delivery, all come since), cancelled, all; past (open and past the day
--    to ask by); limit.
-- counts are by the same words, for each state.
create or replace function public.pc_delivery_search(p jsonb default '{}'::jsonb)
returns jsonb
language plpgsql
stable security definer
set search_path to ''
as $function$
declare
  v_state text := coalesce(nullif(p->>'state', ''), 'open');
  v_past boolean := coalesce((p->>'past')::boolean, false);
  v_limit integer := least(greatest(coalesce(public.pc_int(p->>'limit'), 300), 1), 1000);
  v_words text[] := array(select w from regexp_split_to_table(upper(normalize(coalesce(p->>'q', ''), nfkc)), '\s+') w where w <> '');
  v_today date := (now() at time zone 'Asia/Tokyo')::date;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return (
    with base as materialized (
      select l.id, l.line_no, l.jan_code, l.product_code, l.maker,
             coalesce(l.name, (select pr.name from public.products pr where pr.id = l.product_id)) as name,
             coalesce(l.confirmed_qty, 0) as confirmed, coalesce(l.delivered_qty, 0) as delivered,
             coalesce(l.cancelled_qty, 0) as cancelled,
             c.id as case_id, c.case_no, c.supplier_name, coalesce(l.class_code, c.class_code) as class_code,
             o.id as order_id, o.order_no, coalesce(c.wish_date, o.wish_date) as made_on,
             (c.status <> 'closed' and o.closed_at is null) as active,
             conf.day as ordered_on,
             coalesce(o.wish_date, c.wish_date, conf.day) + public.pc_due_days() as due,
             (select s.id from public.pc_steps s where s.case_id = c.id and s.kind = 'delivery'
               order by s.happened_at, s.id limit 1) as first_step
        from public.pc_lines l
        join public.pc_cases c on c.id = l.case_id
        left join public.pc_orders o on o.id = c.order_id
        left join lateral (select max(s.happened_at at time zone 'Asia/Tokyo')::date as day from public.pc_steps s
                            where s.case_id = c.id and s.kind = 'confirm') conf on true
       where not l.removed and c.removed_at is null and o.removed_at is null and not coalesce(o.draft, false)
         and (coalesce(l.confirmed_qty, 0) > 0 or coalesce(l.cancelled_qty, 0) > 0)
    ), found as materialized (
      select b.* from base b
       cross join lateral (select upper(normalize(concat_ws(' ', b.product_code, b.jan_code, b.name, b.maker, b.supplier_name,
                                                            b.order_no, b.case_no, b.class_code), nfkc)) as t) h
       where not exists (select 1 from unnest(v_words) w
                          where position(w in h.t) = 0
                            and (regexp_replace(w, '[-‐－._・]', '', 'g') = ''
                                 or position(regexp_replace(w, '[-‐－._・]', '', 'g')
                                             in regexp_replace(h.t, '[-‐－._・]', '', 'g')) = 0))
    ), came as materialized (
      select f.id as line_id, s.id as step_id, s.happened_at, sum(public.pc_int(e->>'delivered_qty')) as qty
        from (select distinct case_id from found) fc
        join public.pc_steps s on s.case_id = fc.case_id and s.kind in ('delivery', 'note')
        cross join lateral jsonb_array_elements(case when jsonb_typeof(s.snapshot) = 'array' then s.snapshot else '[]'::jsonb end) e
        join found f on f.id = public.pc_int(e->>'line_id') and f.case_id = s.case_id
       where coalesce(public.pc_int(e->>'delivered_qty'), 0) <> 0
       group by f.id, s.id, s.happened_at
    ), judged as materialized (
      select f.*,
             case when f.confirmed = 0 then 'cancelled'
                  when f.confirmed > f.delivered then case when f.active then 'open' else 'stopped' end
                  when f.first_step is not null
                       and coalesce((select k.qty from came k where k.line_id = f.id and k.step_id = f.first_step), 0) < f.confirmed
                       then 'later'
                  else 'done' end as state,
             (select max(k.happened_at) from came k where k.line_id = f.id) as last_at
        from found f
    ), shown as (
      select j.* from judged j
       where case v_state
               when 'open' then j.state = 'open' and (not v_past or j.due <= v_today)
               when 'later' then j.state = 'later'
               when 'cancelled' then j.cancelled > 0
               else true end
       order by case when v_state = 'open' then j.due end nulls last,
                case when v_state <> 'open' then j.case_id end desc nulls last,
                j.supplier_name, j.order_no, j.case_id, j.line_no
       limit v_limit
    )
    select jsonb_build_object(
      'counts', (select jsonb_build_object(
                   'open', count(*) filter (where state = 'open'),
                   'past', count(*) filter (where state = 'open' and due <= v_today),
                   'later', count(*) filter (where state = 'later'),
                   'cancelled', count(*) filter (where cancelled > 0),
                   'all', count(*)) from judged),
      'rows', coalesce((select jsonb_agg(jsonb_build_object(
          'id', x.id, 'line_no', x.line_no, 'jan_code', x.jan_code, 'product_code', x.product_code, 'maker', x.maker, 'name', x.name,
          'class_code', x.class_code, 'confirmed_qty', x.confirmed, 'delivered_qty', x.delivered,
          'cancelled_qty', nullif(x.cancelled, 0), 'state', x.state,
          'case_id', x.case_id, 'case_no', x.case_no, 'supplier_name', x.supplier_name,
          'order_id', x.order_id, 'order_no', x.order_no, 'made_on', x.made_on, 'ordered_on', x.ordered_on, 'due', x.due,
          'deliveries', coalesce((select jsonb_agg(jsonb_build_object('at', k.happened_at, 'qty', k.qty) order by k.happened_at, k.step_id)
                                    from came k where k.line_id = x.id), '[]'::jsonb),
          'asked', (select jsonb_build_object('action', a.action, 'at', a.created_at, 'until', a.until, 'note', a.note,
                                              'by', public.user_display_name(a.created_by))
                      from public.pc_alert_actions a
                     where a.case_id = x.case_id and (a.line_id is null or a.line_id = x.id)
                       and a.action in ('remind', 'wait', 'note')
                     order by a.created_at desc, a.id desc limit 1))
          order by case when v_state = 'open' then x.due end nulls last,
                   case when v_state <> 'open' then x.case_id end desc nulls last,
                   x.supplier_name, x.order_no, x.case_id, x.line_no) from shown x), '[]'::jsonb)));
end;
$function$;

revoke all on function public.pc_delivery_search(jsonb) from public, anon;
grant execute on function public.pc_delivery_search(jsonb) to authenticated, service_role;
