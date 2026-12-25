-- 0327: what a run of one past case from end to end showed.
--
-- 1. A bill holding lines of orders not kept here gave its whole sum to the
--    orders it does know (one order of a bill of three was asked the three).
--    Now an order is given its own lines' share; the rest stays with no order.
-- 2. A delivery note's 単価 is put on the order's line that has none yet, as
--    it is written (never rounded), and not only a bill's.
-- 3. A paper line with both 識別コード and 注文日 goes to the order of that
--    day among those of the code, not to the oldest. When the day is of no
--    order here, the line is still put, but as 目星 (to be looked at).
do $mig$
declare
  d text;
  n text;
begin
  -- 1. pc_bill_cases
  d := pg_get_functiondef('public.pc_bill_cases(bigint)'::regprocedure);
  if position('v_all numeric' in d) = 0 then
    n := replace(d, '  v_topay numeric;' || chr(10) || 'begin',
$a$  v_topay numeric;
  v_all numeric := 0;
  v_rest numeric := 0;
begin$a$);
    n := replace(n, '  select count(distinct a.case_id) into v_cnt',
$a$  -- The lines (or the pieces of them) on no order here.
  select coalesce(sum(greatest(rl.qty - coalesce(t.on_orders, 0), 0) * case when v_by_qty then 1 else coalesce(rl.unit_price, 0) end), 0)
    into v_rest
    from public.pc_receipt_lines rl
    left join lateral (select sum(a.qty) as on_orders from public.pc_receipt_allocs a where a.receipt_line_id = rl.id) t on true
   where rl.receipt_id = p_bill;
  v_all := v_total + v_rest;
  select count(distinct a.case_id) into v_cnt$a$);
    n := replace(n, 'elsif n = v_cnt then', 'elsif n = v_cnt and v_rest <= 0 then');
    n := replace(n, 'nullif(v_total, 0)', 'nullif(v_all, 0)');
    n := replace(n, $a$|| ' 件の注文に按分）'$a$,
                    $a$|| ' 件の注文に按分' || case when v_rest > 0 then '・注文にない行の分は除く' else '' end || '）'$a$);
    if (length(n) - length(replace(n, 'v_rest <= 0', ''))) / length('v_rest <= 0') <> 2
       or (length(n) - length(replace(n, 'nullif(v_all, 0)', ''))) / length('nullif(v_all, 0)') <> 2
       or position('v_all := v_total' in n) = 0 or position('注文にない行の分は除く' in n) = 0 or position('v_rest numeric' in n) = 0 then
      raise exception '0327: % is not as expected', 'pc_bill_cases';
    end if;
    execute n;
  end if;

  -- 2. pc_receipt_save
  d := pg_get_functiondef('public.pc_receipt_save(jsonb)'::regprocedure);
  if position('0327' in d) = 0 then
    n := replace(d, '  update public.pc_cases c set order_code = q.oc',
$a$  -- The note's 単価 on the lines that have none (0327), as written.
  if coalesce(p->>'kind', 'delivery') <> 'invoice' then
    update public.pc_lines l set unit_price = q.price, updated_at = now()
      from (select a.line_id, max(rl.unit_price) as price
              from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
             where rl.receipt_id = v_id and rl.unit_price > 0
             group by a.line_id) q
     where l.id = q.line_id and l.unit_price is null;
  end if;
  update public.pc_cases c set order_code = q.oc$a$);
    if position('0327' in n) = 0 then
      raise exception '0327: % is not as expected', 'pc_receipt_save';
    end if;
    execute n;
  end if;

  -- 3. pc_receipt_plan
  d := pg_get_functiondef('public.pc_receipt_plan(jsonb)'::regprocedure);
  if position('0327' in d) = 0 then
    n := replace(d,
$a$      if jsonb_array_length(v_pick) > 0 then
        v_basis := 'class_code';
        v_sure := true;
      else
        v_notes := v_notes || to_jsonb('class_code_unmatched'::text);
      end if;$a$,
$a$      if jsonb_array_length(v_pick) > 0 then
        v_basis := 'class_code';
        v_sure := true;
        -- The 注文日 beside the code says which of its orders (0327).
        if v_date is not null then
          if exists (select 1 from jsonb_array_elements(v_pick) x where (x->>'ordered_on')::date = v_date) then
            select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_pick) x
             where (x->>'ordered_on')::date = v_date;
          else
            -- A day or two off: the nearest within 3 days; else a guess.
            select min(abs((x->>'ordered_on')::date - v_date)) into v_near
              from jsonb_array_elements(v_pick) x
             where x->>'ordered_on' is not null and abs((x->>'ordered_on')::date - v_date) <= 3;
            if v_near is not null then
              select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_pick) x
               where x->>'ordered_on' is not null and abs((x->>'ordered_on')::date - v_date) = v_near;
              v_notes := v_notes || to_jsonb(('order_date_near:' || v_near)::text);
            else
              v_sure := false;
              v_notes := v_notes || to_jsonb('order_date_unmatched'::text);
            end if;
          end if;
        end if;
      else
        v_notes := v_notes || to_jsonb('class_code_unmatched'::text);
      end if;$a$);
    n := replace(n,
$a$      v_basis := 'only_one';
      v_sure := true;$a$,
$a$      v_basis := 'only_one';
      v_sure := not (v_notes ? 'order_date_unmatched');$a$);
    if position('0327' in n) = 0 or position($a$v_notes ? 'order_date_unmatched'$a$ in n) = 0 then
      raise exception '0327: % is not as expected', 'pc_receipt_plan';
    end if;
    execute n;
  end if;
end $mig$;
