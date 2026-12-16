-- 注文AI (order-ask): the rows a question about orders points at.
--
-- The AI turns a loose question ("10月ごろ頼んだ 4909999000014 はいつ出荷した？",
-- "去年の秋 テスト通商のぬいぐるみ") into what to look for; this finds it,
-- as the person asking (pc_can_view), reading only:
--   codes     品番 or JAN (a 品番 matched loosely: exact, prefix, inside)
--   words     words of the product's name (any language), maker
--   suppliers 仕入先 (legal form and punctuation ignored)
--   orders    注文番号 / 案件番号 / 注番 (10E) / words of the order's title
--   ships     出荷番号
--   from, to  a day range, on date_of: order (注文日), answer, confirm,
--             delivery, invoice (請求・支払), shipment, or any of them
-- Each line comes with its order, supplier, numbers, the days of each step,
-- its bills and the shipments it went out on; and, for the 品番/JAN asked,
-- the prices seen before (pc_supplier_prices).
create or replace function public.pc_ask_find(p jsonb)
returns jsonb
language plpgsql
stable
security definer
set search_path to ''
as $f$
declare
  v_codes text[] := array(select distinct public.pc_code_key(x)
                            from jsonb_array_elements_text(coalesce(p->'codes', '[]')) x
                           where length(public.pc_code_key(x)) >= 2);
  v_jans text[] := array(select distinct public.normalize_jan(x)
                           from jsonb_array_elements_text(coalesce(p->'codes', '[]')) x
                          where public.pc_code_key(x) ~ '^([0-9]{8}|[0-9]{12,14})$');
  v_words text[] := array(select distinct upper(normalize(btrim(x), NFKC))
                            from jsonb_array_elements_text(coalesce(p->'words', '[]')) x
                           where length(btrim(x)) >= 1);
  v_sups text[] := array(select distinct public.pc_name_key(x)
                           from jsonb_array_elements_text(coalesce(p->'suppliers', '[]')) x
                          where public.pc_name_key(x) <> '');
  v_orders text[] := array(select distinct upper(normalize(btrim(x), NFKC))
                             from jsonb_array_elements_text(coalesce(p->'orders', '[]')) x
                            where btrim(x) <> '');
  v_ships text[] := array(select distinct upper(normalize(btrim(x), NFKC))
                            from jsonb_array_elements_text(coalesce(p->'ships', '[]')) x
                           where btrim(x) <> '');
  v_from date := case when coalesce(p->>'from', '') ~ '^\d{4}-\d{2}-\d{2}$' then (p->>'from')::date end;
  v_to date := case when coalesce(p->>'to', '') ~ '^\d{4}-\d{2}-\d{2}$' then (p->>'to')::date end;
  v_on text := coalesce(nullif(p->>'date_of', ''), 'any');
  v_limit integer := least(greatest(coalesce(public.pc_int(p->>'limit'), 60), 1), 200);
  v_open boolean := cardinality(v_codes) = 0 and cardinality(v_words) = 0;
  v_out jsonb;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  if v_open and cardinality(v_sups) = 0 and cardinality(v_orders) = 0 and cardinality(v_ships) = 0
     and v_from is null and v_to is null then
    return jsonb_build_object('lines', '[]'::jsonb, 'orders', '[]'::jsonb, 'prices', '[]'::jsonb, 'total', 0);
  end if;

  with base as (
    -- Lines sent to a supplier.
    select l.id as line_id, o.id as order_id, o.order_no, coalesce(o.title, c.title) as title,
           coalesce(o.draft, false) as draft, coalesce(o.closed_at, c.closed_at) is not null as closed,
           coalesce(o.wish_date, c.wish_date, (coalesce(o.created_at, c.created_at) at time zone 'Asia/Tokyo')::date) as order_day,
           c.id as case_id, c.case_no, c.supplier_name, c.status,
           l.product_code, coalesce(l.jan_code, l.jan_found) as jan, l.name, l.name_en, l.maker,
           l.wished_qty, l.reply_qty, l.confirmed_qty, l.cancelled_qty, l.delivered_qty, l.shipped_qty, l.unit_price,
           l.extra->>'注番' as order_code
      from public.pc_lines l
      join public.pc_cases c on c.id = l.case_id and c.removed_at is null
      left join public.pc_orders o on o.id = c.order_id
     where not l.removed and (o.id is null or o.removed_at is null)
    union all
    -- An order's lines not sent to any supplier yet.
    select null, o.id, o.order_no, o.title, coalesce(o.draft, false), o.closed_at is not null,
           coalesce(o.wish_date, (o.created_at at time zone 'Asia/Tokyo')::date),
           null, null, null, 'not_sent',
           ol.product_code, coalesce(ol.jan_code, ol.jan_found), ol.name, ol.name_en, ol.maker,
           ol.wished_qty, null, null, null, null, null, null, ol.extra->>'注番'
      from public.pc_order_lines ol
      join public.pc_orders o on o.id = ol.order_id and o.removed_at is null
     where ol.removed_at is null
       and not exists (select 1 from public.pc_lines l2 where l2.order_line_id = ol.id and not l2.removed)
  ), scored as (
    select b.*,
           case when v_open then 1 else greatest(
             case when b.jan is not null and b.jan = any(v_jans) then 100 else 0 end,
             coalesce((select max(case when k = public.pc_code_key(b.product_code) then 95
                                       when public.pc_code_key(b.product_code) like k || '%' then 80
                                       when length(k) >= 3 and public.pc_code_key(b.product_code) like '%' || k || '%' then 65
                                       when length(k) >= 4 and k ~ '^[0-9]+$' and coalesce(b.jan, '') like '%' || k then 60
                                       else 0 end)
                         from unnest(v_codes) k), 0),
             coalesce((select case when count(*) filter (where hit) = 0 then 0
                                   else 30 + (50 * count(*) filter (where hit) / count(*))::integer end
                         from (select strpos(upper(normalize(concat_ws(' ', b.name, b.name_en, b.maker, b.product_code), NFKC)), w) > 0 as hit
                                 from unnest(v_words) w) x), 0)
           ) end as score
      from base b
  ), kept as (
    select s.* from scored s
     where s.score > 0
       and (cardinality(v_sups) = 0 or (public.pc_name_key(s.supplier_name) <> '' and exists (
             select 1 from unnest(v_sups) k
              where public.pc_name_key(s.supplier_name) like '%' || k || '%'
                 or k like '%' || public.pc_name_key(s.supplier_name) || '%')))
       and (cardinality(v_orders) = 0 or exists (
             select 1 from unnest(v_orders) t
              where upper(coalesce(s.order_no, '')) like '%' || t || '%'
                 or upper(coalesce(s.case_no, '')) like '%' || t || '%'
                 or upper(coalesce(s.order_code, '')) = t
                 or upper(normalize(coalesce(s.title, ''), NFKC)) like '%' || t || '%'))
  ), dated as (
    select k.*, st.steps, iv.bills, sh.ships,
           array_remove(
             case when v_on in ('order', 'any') then array[k.order_day] else '{}'::date[] end
             || case when v_on in ('answer', 'confirm', 'delivery', 'any') then
                  array(select (e.value #>> '{}')::date from jsonb_each(coalesce(st.steps, '{}')) e
                         where v_on = 'any' or e.key = v_on) else '{}'::date[] end
             || case when v_on in ('invoice', 'any') then
                  array(select d from jsonb_array_elements(coalesce(iv.bills, '[]')) bb,
                                      lateral (values ((bb->>'billed')::date), ((bb->>'paid')::date)) v(d)) else '{}'::date[] end
             || case when v_on in ('shipment', 'any') then
                  array(select (x->>'on')::date from jsonb_array_elements(coalesce(sh.ships, '[]')) x) else '{}'::date[] end,
             null) as days
      from kept k
      left join lateral (
        select jsonb_object_agg(x.kind, x.d) as steps
          from (select ps.kind, min((ps.happened_at at time zone 'Asia/Tokyo')::date) as d
                  from public.pc_steps ps
                 where ps.case_id = k.case_id and not coalesce(ps.skipped, false) and ps.kind <> 'note'
                 group by ps.kind) x
      ) st on true
      left join lateral (
        select jsonb_agg(jsonb_build_object(
                 'billed', (i.invoiced_at at time zone 'Asia/Tokyo')::date, 'amount', i.amount,
                 'paid', (i.paid_at at time zone 'Asia/Tokyo')::date, 'paid_amount', i.paid_amount) order by i.id) as bills
          from public.pc_invoices i
         where i.case_id = k.case_id and not coalesce(i.skipped, false)
      ) iv on true
      left join lateral (
        select jsonb_agg(jsonb_build_object(
                 'id', h.id, 'no', h.ship_no, 'status', h.status,
                 'on', coalesce(h.shipped_on, (h.shipped_at at time zone 'Asia/Tokyo')::date),
                 'to', h.destination, 'consignee', h.invoice->>'consignee_name', 'qty', sl.qty) order by h.id) as ships
          from public.pc_shipment_lines sl
          join public.pc_shipments h on h.id = sl.shipment_id
         where sl.line_id = k.line_id and sl.replaced_at is null and h.status <> 'cancelled'
      ) sh on true
  ), found as (
    select d.* from dated d
     where (v_from is null and v_to is null
            or exists (select 1 from unnest(d.days) x
                        where x >= coalesce(v_from, '-infinity'::date) and x <= coalesce(v_to, 'infinity'::date)))
       and (cardinality(v_ships) = 0 or exists (
             select 1 from jsonb_array_elements(coalesce(d.ships, '[]')) x, unnest(v_ships) t
              where upper(coalesce(x->>'no', '')) like '%' || t || '%'))
  )
  select jsonb_build_object(
    'total', (select count(*) from found),
    'lines', coalesce((
      select jsonb_agg(to_jsonb(r) - 'days' - 'title' - 'draft' - 'closed' order by r.score desc, r.order_day desc nulls last, r.line_id)
        from (select * from found order by score desc, order_day desc nulls last, line_id limit v_limit) r), '[]'::jsonb),
    'orders', coalesce((
      select jsonb_agg(to_jsonb(g) order by g.order_day desc nulls last)
        from (select f.order_id, max(f.order_no) as order_no, max(f.title) as title, bool_or(f.draft) as draft,
                     bool_and(f.closed) as closed, max(f.order_day) as order_day,
                     array_remove(array_agg(distinct f.supplier_name), null) as suppliers,
                     count(*) as lines, sum(f.wished_qty) as wished, sum(f.confirmed_qty) as confirmed,
                     sum(f.delivered_qty) as delivered, sum(f.shipped_qty) as shipped
                from found f
               where f.order_id is not null
               group by f.order_id
               order by max(f.order_day) desc nulls last
               limit 30) g), '[]'::jsonb),
    'prices', case when cardinality(v_codes) = 0 then '[]'::jsonb else coalesce((
      select jsonb_agg(to_jsonb(q) order by q.observed_on desc nulls last)
        from (select sp.supplier_name, sp.code, sp.jan, sp.name, sp.unit_price, sp.list_price, sp.rate, sp.qty,
                     sp.observed_on, sp.file_name, sp.order_id
                from public.pc_supplier_prices sp
               where sp.code_key = any(v_codes) or sp.jan = any(v_jans)
               order by sp.observed_on desc nulls last, sp.id desc
               limit 20) q), '[]'::jsonb) end
  ) into v_out;
  return v_out;
end;
$f$;

revoke all on function public.pc_ask_find(jsonb) from public, anon;
grant execute on function public.pc_ask_find(jsonb) to authenticated, service_role;

comment on function public.pc_ask_find(jsonb) is
  '注文AI (order-ask): order lines found by 品番/JAN, name words, 仕入先, 注文番号/注番, 出荷番号 and a day range (on 注文日, a step, a bill or a shipment), with their steps, bills, shipments and the prices seen before.';
