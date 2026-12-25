-- 0328 返品: goods sent back, as a delivery note (or a bill) writes them —
-- a count below nothing. The line is kept with its count and marked back;
-- its allotments come off the 納品 (or the billed count) of the orders the
-- goods had come for, never below what was already shipped. The order is
-- owed them again; when none are to come instead, it is cancelled there
-- (pc_lines_cancel) as any other.

alter table public.pc_receipt_lines add column if not exists back boolean not null default false;
comment on column public.pc_receipt_lines.back is '返品: qty pieces sent back (0328)';

-- The order lines of a product that goods can come off: for a delivery
-- note what came and was not shipped, for a bill what was billed. The
-- latest to come first. Those with nothing yet stand too: the same paper
-- may bring them and take them back.
create or replace function public.pc_returnable_lines(p_kind text, p_supplier bigint, p_code text, p_jan text)
returns table (line_id bigint, case_id bigint, case_no text, order_id bigint, order_no text, ordered_on date,
               class_code text, line_no integer, owed integer)
language sql stable security definer set search_path = '' as $$
  select l.id, c.id, c.case_no, o.id, o.order_no, coalesce(o.wish_date, c.wish_date),
         upper(coalesce(l.class_code, c.class_code, o.class_code)), l.line_no,
         case when p_kind = 'invoice' then public.pc_line_billed(l.id)
              else coalesce(l.delivered_qty, 0) - coalesce(l.shipped_qty, 0) end
    from public.pc_lines l
    join public.pc_cases c on c.id = l.case_id
    left join public.pc_orders o on o.id = c.order_id
   where not l.removed and c.removed_at is null
     and (p_kind = 'invoice' or c.status <> 'closed')
     and (o.id is null or not o.draft)
     and (p_supplier is null or c.supplier_id = p_supplier)
     and ((nullif(public.pc_code_key(p_code), '') is not null and public.pc_code_key(l.product_code) = public.pc_code_key(p_code))
          or (nullif(p_jan, '') is not null and (l.jan_code = p_jan or l.jan_found = p_jan)))
   order by (select max(s.happened_at) from public.pc_steps s where s.case_id = c.id and s.kind = 'delivery') desc nulls last,
            coalesce(o.wish_date, c.wish_date) desc nulls last, c.id desc, l.line_no
$$;
revoke execute on function public.pc_returnable_lines(text, bigint, text, text) from public, anon, authenticated;

-- 'back:delivery' / 'back:invoice': the lines goods can come off.
create or replace function public.pc_paper_lines(p_kind text, p_supplier bigint, p_code text, p_jan text)
returns table (line_id bigint, case_id bigint, case_no text, order_id bigint, order_no text, ordered_on date,
               class_code text, line_no integer, owed integer)
language plpgsql stable security definer set search_path = '' as $$
begin
  if p_kind like 'back:%' then
    return query select * from public.pc_returnable_lines(substr(p_kind, 6), p_supplier, p_code, p_jan);
  elsif p_kind = 'invoice' then
    return query select * from public.pc_billable_lines(p_supplier, p_code, p_jan);
  else
    return query select * from public.pc_owed_lines(p_supplier, p_code, p_jan);
  end if;
end;
$$;

-- What was billed of a line, without what was billed back.
create or replace function public.pc_line_billed(p_line bigint)
returns integer language sql stable security definer set search_path = '' as $$
  select coalesce(sum(case when rl.back then -a.qty else a.qty end), 0)::integer
    from public.pc_receipt_allocs a
    join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
    join public.pc_receipts r on r.id = rl.receipt_id
   where a.line_id = p_line and r.kind = 'invoice'
$$;

do $mig$
declare
  def text;
  s record;
begin
  for s in
    select * from (values
      -- 割り当て案: a count below nothing is taken off what came.
      (1, 'pc_receipt_plan(jsonb)', '  v_qty integer;', E'  v_qty integer;\n  v_back boolean;'),
      (2, 'pc_receipt_plan(jsonb)', $f$    v_qty := greatest(coalesce(public.pc_int(e->>'qty'), 0), 0);$f$,
       $t$    v_back := coalesce(public.pc_int(e->>'qty'), 0) < 0;
    v_qty := abs(coalesce(public.pc_int(e->>'qty'), 0));$t$),
      (3, 'pc_receipt_plan(jsonb)', $f$'owed', o.owed - coalesce((v_taken$f$,
       $t$'owed', o.owed - (case when v_back then -1 else 1 end) * coalesce((v_taken$t$),
      (4, 'pc_receipt_plan(jsonb)', $f$public.pc_paper_lines(coalesce(p->>'kind', 'delivery'),$f$,
       $t$public.pc_paper_lines(case when v_back then 'back:' else '' end || coalesce(p->>'kind', 'delivery'),$t$),
      (5, 'pc_receipt_plan(jsonb)', $f$'sure', v_sure, 'detail', v_detail$f$, $t$'sure', v_sure, 'detail', v_detail, 'back', v_back$t$),
      (6, 'pc_receipt_plan(jsonb)', $f$coalesce((v_taken->>(c->>'line_id'))::integer, 0) + v_take)$f$,
       $t$coalesce((v_taken->>(c->>'line_id'))::integer, 0) + (case when v_back then -v_take else v_take end))$t$),
      (7, 'pc_receipt_plan(jsonb)', $f$'key', e->'key', 'allocs', v_allocs,$f$, $t$'key', e->'key', 'back', v_back, 'allocs', v_allocs,$t$),
      -- A paper kept.
      (11, 'pc_receipt_save(jsonb)', $f$            greatest(coalesce(public.pc_int(e->>'qty'), 0), 0),$f$,
       $t$            abs(coalesce(public.pc_int(e->>'qty'), 0)),$t$),
      (12, 'pc_receipt_save(jsonb)', $f$    update public.pc_receipt_lines set order_code = public.pc_order_code_key(e->>'order_code') where id = v_rline;$f$,
       $t$    update public.pc_receipt_lines set order_code = public.pc_order_code_key(e->>'order_code'),
           back = coalesce(public.pc_int(e->>'qty'), 0) < 0
     where id = v_rline;$t$),
      (13, 'pc_receipt_save(jsonb)', $f$'delivered_qty', x.qty))$f$,
       $t$'delivered_qty', case when rl.back then -x.qty else x.qty end))$t$),
      (14, 'pc_receipt_save(jsonb)', $f$|| v_unsure || ' 個）' else '' end,$f$,
       $t$|| v_unsure || ' 個）' else '' end
              || (select coalesce('（返品 ' || sum(x.qty) || ' 個）', '')
                    from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
                   where rl.receipt_id = v_id and x.case_id = v_case and rl.back),$t$),
      (15, 'pc_receipt_save(jsonb)', $f$  -- The note's 単価 on the lines that have none (0327), as written.$f$,
       $t$  if coalesce(p->>'kind', 'delivery') <> 'invoice' and exists (
       select 1 from public.pc_receipt_allocs x
         join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
         join public.pc_lines l on l.id = x.line_id
        where rl.receipt_id = v_id and rl.back and coalesce(l.delivered_qty, 0) < coalesce(l.shipped_qty, 0)) then
    raise exception 'pc_return_too_many';
  end if;
  -- The note's 単価 on the lines that have none (0327), as written.$t$),
      -- An allotment set right.
      (21, 'pc_receipt_move(jsonb)', '  v_qty integer;', E'  v_qty integer;\n  v_back boolean := false;'),
      (22, 'pc_receipt_move(jsonb)', $f$    if v_to.id is null then
      update$f$, $t$    select rl.back into v_back from public.pc_receipt_lines rl where rl.id = x.receipt_line_id;
    if v_to.id is null then
      update$t$),
      (23, 'pc_receipt_move(jsonb)', $f$set delivered_qty = greatest(coalesce(delivered_qty, 0) - v_qty, 0),$f$,
       $t$set delivered_qty = case when v_back then coalesce(delivered_qty, 0) + v_qty
                                                         else greatest(coalesce(delivered_qty, 0) - v_qty, 0) end,$t$),
      (24, 'pc_receipt_move(jsonb)', $f$' の ' || v_qty$f$, $t$case when v_back then ' の返品 ' else ' の ' end || v_qty$t$),
      (25, 'pc_receipt_move(jsonb)', $f$'delivered_qty', -v_qty)$f$, $t$'delivered_qty', case when v_back then v_qty else -v_qty end)$t$),
      (26, 'pc_receipt_move(jsonb)', $f$    select r.receipt_no into v_no from public.pc_receipts r where r.id = v_rl.receipt_id;$f$,
       $t$    v_back := v_rl.back;
    select r.receipt_no into v_no from public.pc_receipts r where r.id = v_rl.receipt_id;$t$),
      (27, 'pc_receipt_move(jsonb)', $f$'delivered_qty', v_qty))));$f$,
       $t$'delivered_qty', case when v_back then -v_qty else v_qty end))));
  if v_back and exists (select 1 from public.pc_lines l
                         where l.id = v_to.id and coalesce(l.delivered_qty, 0) < coalesce(l.shipped_qty, 0)) then
    raise exception 'pc_return_too_many';
  end if;$t$),
      -- Each order's share of a bill: what was sent back comes off it.
      (31, 'pc_bill_cases(bigint)', $f$coalesce(sum(a.qty * coalesce(rl.unit_price, l.unit_price, 0)), 0) into v_total$f$,
       $t$coalesce(sum((case when rl.back then -a.qty else a.qty end) * coalesce(rl.unit_price, l.unit_price, 0)), 0) into v_total$t$),
      (32, 'pc_bill_cases(bigint)', 'v_by_qty := v_total <= 0;', 'v_by_qty := v_total = 0;'),
      (33, 'pc_bill_cases(bigint)', $f$coalesce(sum(a.qty), 0) into v_total$f$,
       $t$coalesce(sum(case when rl.back then -a.qty else a.qty end), 0) into v_total$t$),
      (34, 'pc_bill_cases(bigint)', $f$greatest(rl.qty - coalesce(t.on_orders, 0), 0) * case$f$,
       $t$greatest(rl.qty - coalesce(t.on_orders, 0), 0) * (case when rl.back then -1 else 1 end) * case$t$),
      (35, 'pc_bill_cases(bigint)', $f$sum(case when v_by_qty then a.qty else a.qty * coalesce(rl.unit_price, l.unit_price, 0) end) as w,$f$,
       $t$sum((case when rl.back then -a.qty else a.qty end)
                      * case when v_by_qty then 1 else coalesce(rl.unit_price, l.unit_price, 0) end) as w,$t$),
      (36, 'pc_bill_cases(bigint)', $f$sum(a.qty * coalesce(rl.unit_price, l.unit_price, 0)) as value$f$,
       $t$sum((case when rl.back then -a.qty else a.qty end) * coalesce(rl.unit_price, l.unit_price, 0)) as value$t$),
      (37, 'pc_bill_cases(bigint)', 'v_rest <= 0', 'v_rest = 0'),
      (38, 'pc_bill_cases(bigint)', 'case when v_rest > 0', 'case when v_rest <> 0'),
      -- お金の流れ.
      (41, 'pc_money_flow(jsonb)', $f$(select sum(l.qty * l.unit_price)$f$,
       $t$(select sum((case when l.back then -l.qty else l.qty end) * l.unit_price)$t$),
      (42, 'pc_money_flow(jsonb)', $f$(select a.case_id, sum(a.qty) as qty,$f$,
       $t$(select a.case_id, sum(case when rl.back then -a.qty else a.qty end) as qty,$t$),
      (43, 'pc_money_flow(jsonb)', $f$sum(least(a.qty, greatest(public.pc_line_billed(l.id) - coalesce(l.delivered_qty, 0), 0)))$f$,
       $t$sum(case when rl.back then 0
                                         else least(a.qty, greatest(public.pc_line_billed(l.id) - coalesce(l.delivered_qty, 0), 0)) end)$t$),
      -- The list of papers.
      (51, 'pc_receipts_list(jsonb)', $f$'qty', (select coalesce(sum(rl.qty), 0) from public.pc_receipt_lines rl where rl.receipt_id = r.id),$f$,
       $t$'qty', (select coalesce(sum(case when rl.back then -rl.qty else rl.qty end), 0) from public.pc_receipt_lines rl where rl.receipt_id = r.id),
                 'back', (select coalesce(sum(rl.qty), 0) from public.pc_receipt_lines rl where rl.receipt_id = r.id and rl.back),$t$)
    ) v(n, fn, was, now_is) order by n
  loop
    select pg_get_functiondef(('public.' || s.fn)::regprocedure) into def;
    if position(s.was in def) = 0 then
      raise exception '% (%): not found: %', s.fn, s.n, s.was;
    end if;
    execute replace(def, s.was, s.now_is);
  end loop;
end $mig$;
