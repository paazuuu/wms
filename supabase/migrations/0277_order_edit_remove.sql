-- 0277: 発注のあとも注文の商品を直せるようにし、要らなくなった注文を取り下げる（元に戻せる）。
--
-- 1. pc_order_lines.removed_at: 注文から外した商品。行そのものは残し、表と集計から外す。
-- 2. pc_order_lines_edit(p): 保存済みの注文の商品を直す・足す・外す。
--      直した品番・JAN・数量などは仕入先ごとの案件の行にも写す。
--      足した商品は、閉じていない案件すべてに「問い合わせ」の段階の行として加わる。
--      入荷・出荷が済んだ商品は外せない（pc_line_has_goods）。
-- 3. pc_orders.removed_at / removed_by / removed_reason, pc_cases.removed_at:
--      pc_order_remove(p_id, p_reason) で注文を取り下げる。注文と案件は閉じ、一覧から消える。
--      入荷・出荷が済んだ注文は取り下げられない（pc_order_has_goods）。
--      pc_order_restore(p_id) で元に戻す。取り下げで閉じたものだけを開け直す。
-- 4. 一覧（pc_orders_list, pc_cases_list）は取り下げた注文を出さない。status = 'removed' で取り下げた注文だけを出す。

alter table public.pc_order_lines add column if not exists removed_at timestamptz;
alter table public.pc_orders add column if not exists removed_at timestamptz;
alter table public.pc_orders add column if not exists removed_by uuid;
alter table public.pc_orders add column if not exists removed_reason text;
alter table public.pc_cases add column if not exists removed_at timestamptz;

-- 外した商品を表と集計から外す
do $x$
declare
  r record;
  v_def text;
  v_new text;
  v_n integer;
begin
  for r in
    select * from (values
      ('pc_order_get(bigint)',
       'where ol.order_id = o.id), ''[]''::jsonb),',
       'where ol.order_id = o.id and ol.removed_at is null), ''[]''::jsonb),', 1),
      ('pc_orders_list(jsonb)',
       'from public.pc_order_lines ol where ol.order_id = o.id)',
       'from public.pc_order_lines ol where ol.order_id = o.id and ol.removed_at is null)', 2),
      ('pc_orders_list(jsonb)',
       'where (v_status is null or (v_status = ''open'' and o.closed_at is null) or (v_status = ''closed'' and o.closed_at is not null))',
       'where (coalesce(v_status, '''') = ''removed'') = (o.removed_at is not null)
           and (v_status is null or v_status = ''removed'' or (v_status = ''open'' and o.closed_at is null) or (v_status = ''closed'' and o.closed_at is not null))', 1),
      ('pc_cases_list(jsonb)',
       'where (v_status is null or (v_status = ''open'' and c.status <> ''closed'') or c.status = v_status)',
       'where (coalesce(v_status, '''') = ''removed'') = (c.removed_at is not null)
           and (v_status is null or v_status = ''removed'' or (v_status = ''open'' and c.status <> ''closed'') or c.status = v_status)', 1),
      ('pc_order_add_supplier(jsonb)',
       'where ol.order_id = o.id
     and (jsonb_typeof',
       'where ol.order_id = o.id and ol.removed_at is null
     and (jsonb_typeof', 1),
      ('pc_order_prep(bigint)',
       'where ol.order_id = p_order_id), ''[]''::jsonb);',
       'where ol.order_id = p_order_id and ol.removed_at is null), ''[]''::jsonb);', 1),
      ('pc_order_reorder(bigint,date)',
       'from public.pc_order_lines ol where ol.order_id = o.id
    union all',
       'from public.pc_order_lines ol where ol.order_id = o.id and ol.removed_at is null
    union all', 1),
      ('pc_lines_order_line()',
       'where ol.order_id = v_order
     and public.pc_code_key',
       'where ol.order_id = v_order and ol.removed_at is null
     and public.pc_code_key', 1),
      ('pc_lines_order_line()',
       'where ol.order_id = v_order and ol.jan_code = new.jan_code',
       'where ol.order_id = v_order and ol.removed_at is null and ol.jan_code = new.jan_code', 1)
    ) t(fn, old_text, new_text, expect)
  loop
    v_def := pg_get_functiondef(to_regprocedure('public.' || r.fn));
    if v_def is null then
      raise exception '0277: % not found', r.fn;
    end if;
    v_n := (length(v_def) - length(replace(v_def, r.old_text, ''))) / length(r.old_text);
    if v_n <> r.expect then
      raise exception '0277: % expected % match(es), found %', r.fn, r.expect, v_n;
    end if;
    v_new := replace(v_def, r.old_text, r.new_text);
    execute v_new;
  end loop;
end;
$x$;

-- 保存済みの注文の商品を直す・足す・外す
create or replace function public.pc_order_lines_edit(p jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $a$
declare
  o public.pc_orders;
  e jsonb;
  v_ol bigint;
  c bigint;
  v_jan text;
  v_qty integer;
  v_fix jsonb;
  n_up integer := 0;
  n_add integer := 0;
  n_out integer := 0;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into o from public.pc_orders where id = nullif(p->>'order_id', '')::bigint;
  if o.id is null then
    raise exception 'pc order not found';
  end if;
  if o.removed_at is not null then
    raise exception 'pc_order_removed';
  end if;

  for v_ol in
    select n::bigint from jsonb_array_elements_text(case when jsonb_typeof(p->'removed') = 'array' then p->'removed' else '[]'::jsonb end) n
  loop
    if not exists (select 1 from public.pc_order_lines where id = v_ol and order_id = o.id and removed_at is null) then
      continue;
    end if;
    if exists (select 1 from public.pc_lines l
                where l.order_line_id = v_ol and not l.removed
                  and (coalesce(l.delivered_qty, 0) > 0 or coalesce(l.shipped_qty, 0) > 0)) then
      raise exception 'pc_line_has_goods';
    end if;
    update public.pc_order_lines set removed_at = now() where id = v_ol;
    update public.pc_lines set removed = true, updated_at = now() where order_line_id = v_ol and not removed;
    n_out := n_out + 1;
  end loop;

  for e in
    select x from jsonb_array_elements(case when jsonb_typeof(p->'lines') = 'array' then p->'lines' else '[]'::jsonb end) x
  loop
    v_jan := nullif(regexp_replace(coalesce(e->>'jan_code', ''), '[^0-9]', '', 'g'), '');
    v_qty := public.pc_int(e->>'wished_qty');
    v_fix := case when jsonb_typeof(e->'fix') = 'object' then e->'fix' end;
    v_ol := nullif(e->>'order_line_id', '')::bigint;
    if v_ol is not null then
      update public.pc_order_lines
         set jan_code = v_jan,
             product_code = nullif(btrim(coalesce(e->>'product_code', '')), ''),
             maker = nullif(btrim(coalesce(e->>'maker', '')), ''),
             name = nullif(btrim(coalesce(e->>'name', '')), ''),
             class_code = nullif(upper(btrim(coalesce(e->>'class_code', ''))), ''),
             wished_qty = v_qty,
             note = nullif(btrim(coalesce(e->>'note', '')), ''),
             fix = coalesce(v_fix, fix),
             check_state = case when e ? 'check' then nullif(btrim(coalesce(e->>'check', '')), '') else check_state end
       where id = v_ol and order_id = o.id and removed_at is null;
      if found then
        update public.pc_lines
           set jan_code = v_jan,
               product_id = (select pr.id from public.products pr where v_jan is not null and pr.jan_code = v_jan limit 1),
               product_code = nullif(btrim(coalesce(e->>'product_code', '')), ''),
               maker = nullif(btrim(coalesce(e->>'maker', '')), ''),
               name = nullif(btrim(coalesce(e->>'name', '')), ''),
               class_code = nullif(upper(btrim(coalesce(e->>'class_code', ''))), ''),
               wished_qty = case when added_at_step = 'inquiry' then v_qty else wished_qty end,
               fix = coalesce(v_fix, fix),
               check_state = case when e ? 'check' then nullif(btrim(coalesce(e->>'check', '')), '') else check_state end,
               updated_at = now()
         where order_line_id = v_ol and not removed;
        n_up := n_up + 1;
      end if;
    else
      if v_jan is null and nullif(btrim(coalesce(e->>'product_code', '')), '') is null
         and nullif(btrim(coalesce(e->>'name', '')), '') is null then
        continue;
      end if;
      insert into public.pc_order_lines (order_id, line_no, jan_code, maker, product_code, name, name_en, class_code,
                                         wished_qty, note, jan_found, jan_found_source, jan_found_url,
                                         code_found, code_found_source, code_found_url, extra, fix, check_state)
      values (o.id,
              coalesce((select max(line_no) from public.pc_order_lines where order_id = o.id), 0) + 1,
              v_jan,
              nullif(btrim(coalesce(e->>'maker', '')), ''),
              nullif(btrim(coalesce(e->>'product_code', '')), ''),
              nullif(btrim(coalesce(e->>'name', '')), ''),
              nullif(btrim(coalesce(e->>'name_en', '')), ''),
              nullif(upper(btrim(coalesce(e->>'class_code', ''))), ''),
              v_qty,
              nullif(btrim(coalesce(e->>'note', '')), ''),
              nullif(regexp_replace(coalesce(e->>'jan_found', ''), '[^0-9]', '', 'g'), ''),
              nullif(btrim(coalesce(e->>'jan_found_source', '')), ''),
              nullif(btrim(coalesce(e->>'jan_found_url', '')), ''),
              nullif(btrim(coalesce(e->>'code_found', '')), ''),
              nullif(btrim(coalesce(e->>'code_found_source', '')), ''),
              nullif(btrim(coalesce(e->>'code_found_url', '')), ''),
              case when jsonb_typeof(e->'extra') = 'object' and e->'extra' <> '{}'::jsonb then e->'extra' end,
              v_fix,
              nullif(btrim(coalesce(e->>'check', '')), ''))
      returning id into v_ol;
      for c in select id from public.pc_cases where order_id = o.id and status <> 'closed' order by id loop
        perform public.pc_line_add(c, e || jsonb_build_object('order_line_id', v_ol), 'inquiry');
      end loop;
      n_add := n_add + 1;
    end if;
  end loop;

  update public.pc_orders set updated_at = now(), updated_by = auth.uid() where id = o.id;
  return jsonb_build_object('updated', n_up, 'added', n_add, 'removed', n_out);
end;
$a$;

-- 注文を取り下げる
create or replace function public.pc_order_remove(p_id bigint, p_reason text default null)
returns boolean
language plpgsql
security definer
set search_path = ''
as $a$
declare
  o public.pc_orders;
  c bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into o from public.pc_orders where id = p_id;
  if o.id is null then
    return false;
  end if;
  if o.removed_at is not null then
    return true;
  end if;
  if exists (select 1 from public.pc_lines l join public.pc_cases cs on cs.id = l.case_id
              where cs.order_id = p_id and not l.removed
                and (coalesce(l.delivered_qty, 0) > 0 or coalesce(l.shipped_qty, 0) > 0))
     or exists (select 1 from public.pc_shipment_lines sl
                  join public.pc_shipments sh on sh.id = sl.shipment_id
                  join public.pc_lines l on l.id = sl.line_id
                  join public.pc_cases cs on cs.id = l.case_id
                 where cs.order_id = p_id and sl.replaced_at is null and sh.status <> 'cancelled') then
    raise exception 'pc_order_has_goods';
  end if;
  update public.pc_orders
     set removed_at = now(), removed_by = auth.uid(),
         removed_reason = nullif(btrim(coalesce(p_reason, '')), ''),
         closed_at = coalesce(closed_at, now()),
         updated_at = now(), updated_by = auth.uid()
   where id = p_id;
  for c in select id from public.pc_cases where order_id = p_id and status <> 'closed' loop
    perform public.pc_case_set_closed(c, true);
  end loop;
  update public.pc_cases set removed_at = now() where order_id = p_id;
  return true;
end;
$a$;

-- 取り下げた注文を元に戻す（取り下げで閉じたものだけ開け直す）
create or replace function public.pc_order_restore(p_id bigint)
returns boolean
language plpgsql
security definer
set search_path = ''
as $a$
declare
  o public.pc_orders;
  c bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into o from public.pc_orders where id = p_id;
  if o.id is null or o.removed_at is null then
    return false;
  end if;
  for c in select id from public.pc_cases where order_id = p_id and closed_at = o.removed_at loop
    perform public.pc_case_set_closed(c, false);
  end loop;
  update public.pc_cases set removed_at = null where order_id = p_id;
  update public.pc_orders
     set removed_at = null, removed_by = null, removed_reason = null,
         closed_at = case when closed_at = o.removed_at then null else closed_at end,
         updated_at = now(), updated_by = auth.uid()
   where id = p_id;
  return true;
end;
$a$;

revoke all on function public.pc_order_lines_edit(jsonb) from public, anon;
revoke all on function public.pc_order_remove(bigint, text) from public, anon;
revoke all on function public.pc_order_restore(bigint) from public, anon;
grant execute on function public.pc_order_lines_edit(jsonb) to authenticated;
grant execute on function public.pc_order_remove(bigint, text) to authenticated;
grant execute on function public.pc_order_restore(bigint) to authenticated;
