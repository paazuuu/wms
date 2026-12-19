-- 0294: 請求書は仕入先ごと — one bill for the goods of many orders.
--
-- A supplier bills several orders on one paper. The bill is kept as a
-- paper of kind 'invoice' (pc_receipts, 0293), its lines allotted to the
-- order lines they bill the same way as a delivery note (識別コード,
-- 注文日, the only order, the one order with exactly that many, else the
-- oldest) — but against what is ordered and not yet billed, with the
-- orders whose goods came and are not yet billed tried first. A bill
-- counts nothing as delivered.
--
-- The bill keeps its amount and its one payment (一つの請求に一つの支払い).
-- Each order it touches gets its share as a case bill (pc_invoices, with
-- bill_id), split by the value of the goods (by quantity when there are
-- no prices), so the order list's 未払い and each case's 請求・支払 stay
-- as they were. Those shares are set from the bill; the bill is what a
-- person changes.

alter table public.pc_receipts add column if not exists amount numeric(14, 2);
alter table public.pc_receipts add column if not exists tax_amount numeric(14, 2);
alter table public.pc_receipts add column if not exists due_on date;
alter table public.pc_receipts add column if not exists paid_on date;
alter table public.pc_receipts add column if not exists paid_amount numeric(14, 2);
alter table public.pc_receipts add column if not exists payment_file_name text;
alter table public.pc_receipts add column if not exists payment_path text;
alter table public.pc_receipts add column if not exists updated_at timestamptz;
alter table public.pc_receipts add column if not exists updated_by uuid;
comment on column public.pc_receipts.amount is '請求額（税込、kind invoice のとき）（0294）。';
comment on column public.pc_receipts.paid_amount is '支払額（一つの請求に一つの支払い）（0294）。';

alter table public.pc_invoices add column if not exists bill_id bigint references public.pc_receipts (id);
create index if not exists pc_invoices_bill on public.pc_invoices (bill_id);
comment on column public.pc_invoices.bill_id is '仕入先の請求書（pc_receipts kind invoice）からの按分（0294）。';

-- How many of an order line are billed (on all bills).
create or replace function public.pc_line_billed(p_line bigint)
returns integer language sql stable security definer set search_path = '' as $$
  select coalesce(sum(a.qty), 0)::integer
    from public.pc_receipt_allocs a
    join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
    join public.pc_receipts r on r.id = rl.receipt_id
   where a.line_id = p_line and r.kind = 'invoice'
$$;

-- The order lines of a supplier's product still to be billed: ordered and
-- not yet billed. Those whose goods came and are not billed first, then
-- the oldest order first.
create or replace function public.pc_billable_lines(p_supplier bigint, p_code text, p_jan text)
returns table (line_id bigint, case_id bigint, case_no text, order_id bigint, order_no text, ordered_on date,
               class_code text, line_no integer, owed integer)
language sql stable security definer set search_path = '' as $$
  select q.id, q.cid, q.case_no, q.oid, q.order_no, q.ordered_on, q.class_code, q.line_no, q.ordered - q.billed
    from (select l.id, c.id as cid, c.case_no, o.id as oid, o.order_no, coalesce(o.wish_date, c.wish_date) as ordered_on,
                 upper(coalesce(l.class_code, c.class_code, o.class_code)) as class_code, l.line_no,
                 coalesce(l.confirmed_qty, l.reply_qty, 0) as ordered, coalesce(l.delivered_qty, 0) as delivered,
                 public.pc_line_billed(l.id) as billed
            from public.pc_lines l
            join public.pc_cases c on c.id = l.case_id
            left join public.pc_orders o on o.id = c.order_id
           where not l.removed and c.removed_at is null
             and (o.id is null or not o.draft)
             and (p_supplier is null or c.supplier_id = p_supplier)
             and ((nullif(public.pc_code_key(p_code), '') is not null and public.pc_code_key(l.product_code) = public.pc_code_key(p_code))
                  or (nullif(p_jan, '') is not null and (l.jan_code = p_jan or l.jan_found = p_jan)))) q
   where q.ordered > q.billed
   order by (q.delivered > q.billed) desc, q.ordered_on nulls last, q.cid, q.line_no
$$;

-- What a paper's line can go to: owed goods (納品書) or unbilled orders (請求書).
create or replace function public.pc_paper_lines(p_kind text, p_supplier bigint, p_code text, p_jan text)
returns table (line_id bigint, case_id bigint, case_no text, order_id bigint, order_no text, ordered_on date,
               class_code text, line_no integer, owed integer)
language plpgsql stable security definer set search_path = '' as $$
begin
  if p_kind = 'invoice' then
    return query select * from public.pc_billable_lines(p_supplier, p_code, p_jan);
  else
    return query select * from public.pc_owed_lines(p_supplier, p_code, p_jan);
  end if;
end;
$$;

-- 割り当て案 for a bill too (p.kind 'invoice').
do $$
declare
  def text;
  frag text := $f$from public.pc_owed_lines(v_sup, e->>'product_code', v_jan) o$f$;
begin
  select pg_get_functiondef('public.pc_receipt_plan(jsonb)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_receipt_plan: owed lines not found'; end if;
  execute replace(def, frag,
    $f$from public.pc_paper_lines(coalesce(p->>'kind', 'delivery'), v_sup, e->>'product_code', v_jan) o$f$);
end $$;

-- A bill kept counts nothing as delivered.
do $$
declare
  def text;
  frag text := $f$where rl.receipt_id = v_id loop$f$;
begin
  select pg_get_functiondef('public.pc_receipt_save(jsonb)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_receipt_save: case loop not found'; end if;
  execute replace(def, frag, $f$where rl.receipt_id = v_id and coalesce(p->>'kind', 'delivery') <> 'invoice' loop$f$);
end $$;

-- A bill's lines are moved with pc_bill_move (no 納品 changes).
do $$
declare
  def text;
  frag text := $f$  if nullif(p->>'to_line_id', '') is not null then
    select * into v_to$f$;
begin
  select pg_get_functiondef('public.pc_receipt_move(jsonb)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_receipt_move: start not found'; end if;
  execute replace(def, frag, $f$  if exists (select 1 from public.pc_receipt_allocs a
               join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
               join public.pc_receipts r on r.id = rl.receipt_id
              where a.id = nullif(p->>'alloc_id', '')::bigint and r.kind = 'invoice')
     or exists (select 1 from public.pc_receipt_lines rl join public.pc_receipts r on r.id = rl.receipt_id
                 where rl.id = nullif(p->>'receipt_line_id', '')::bigint and r.kind = 'invoice') then
    raise exception 'pc_receipt_is_bill';
  end if;
$f$ || frag);
end $$;

-- The papers listed by kind (納品書 unless asked for 請求書).
do $$
declare
  def text;
  frag text := $f$where nullif(p->>'supplier_id', '') is null or r.supplier_id = (p->>'supplier_id')::bigint$f$;
begin
  select pg_get_functiondef('public.pc_receipts_list(jsonb)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_receipts_list: filter not found'; end if;
  execute replace(def, frag, $f$where (nullif(p->>'supplier_id', '') is null or r.supplier_id = (p->>'supplier_id')::bigint)
           and r.kind = coalesce(nullif(p->>'kind', ''), 'delivery')$f$);
end $$;

-- One paper: each order line also with what is billed and its unit price;
-- a bill also with each order's share.
do $$
declare
  def text;
  frag text := $f$'confirmed', l.confirmed_qty, 'delivered', l.delivered_qty, 'cancelled', l.cancelled_qty)$f$;
  frag2 text := $f$select to_jsonb(r) || jsonb_build_object('lines', coalesce(($f$;
begin
  select pg_get_functiondef('public.pc_receipt_get(bigint)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_receipt_get: alloc fields not found'; end if;
  if position(frag2 in def) = 0 then raise exception 'pc_receipt_get: head not found'; end if;
  def := replace(def, frag, $f$'confirmed', l.confirmed_qty, 'delivered', l.delivered_qty, 'cancelled', l.cancelled_qty,
                               'billed', public.pc_line_billed(l.id), 'line_price', l.unit_price)$f$);
  def := replace(def, frag2, $f$select to_jsonb(r) || jsonb_build_object(
           'shares', coalesce((select jsonb_agg(jsonb_build_object('invoice_id', i.id, 'case_id', i.case_id, 'case_no', c.case_no,
                                                                  'order_id', o.id, 'order_no', o.order_no,
                                                                  'amount', i.amount, 'paid_amount', i.paid_amount)
                                                order by c.id)
                                 from public.pc_invoices i join public.pc_cases c on c.id = i.case_id
                                 left join public.pc_orders o on o.id = c.order_id
                                where i.bill_id = r.id and not coalesce(i.skipped, false)), '[]'::jsonb),
           'lines', coalesce(($f$);
  execute def;
end $$;

-- Each order's share of a bill, as its case bill (made, set, or — when no
-- longer on the bill — put aside). The share follows the value of what is
-- billed to it (the bill's unit price, else the order's; by quantity when
-- there are none); the last order takes what rounding leaves. The order
-- lines with no unit price take the bill's.
create or replace function public.pc_bill_cases(p_bill bigint)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  b public.pc_receipts;
  v_total numeric;
  v_by_qty boolean;
  r record;
  n integer := 0;
  v_cnt integer;
  v_acc numeric := 0;
  v_pacc numeric := 0;
  v_share numeric;
  v_paid numeric;
  v_inv bigint;
  v_cases bigint[] := '{}';
begin
  select * into b from public.pc_receipts where id = p_bill and kind = 'invoice';
  if b.id is null then
    raise exception 'pc_bill_unknown';
  end if;
  update public.pc_lines l set unit_price = q.price, updated_at = now()
    from (select a.line_id, max(rl.unit_price) as price
            from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
           where rl.receipt_id = p_bill and rl.unit_price is not null
           group by a.line_id) q
   where l.id = q.line_id and l.unit_price is null;
  select coalesce(sum(a.qty * coalesce(rl.unit_price, l.unit_price, 0)), 0) into v_total
    from public.pc_receipt_allocs a
    join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
    join public.pc_lines l on l.id = a.line_id
   where rl.receipt_id = p_bill;
  v_by_qty := v_total <= 0;
  if v_by_qty then
    select coalesce(sum(a.qty), 0) into v_total
      from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
     where rl.receipt_id = p_bill;
  end if;
  select count(distinct a.case_id) into v_cnt
    from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
   where rl.receipt_id = p_bill;
  for r in select a.case_id,
                  sum(case when v_by_qty then a.qty else a.qty * coalesce(rl.unit_price, l.unit_price, 0) end) as w,
                  sum(a.qty * coalesce(rl.unit_price, l.unit_price, 0)) as value
             from public.pc_receipt_allocs a
             join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
             join public.pc_lines l on l.id = a.line_id
            where rl.receipt_id = p_bill
            group by a.case_id
            order by a.case_id loop
    n := n + 1;
    v_cases := v_cases || r.case_id;
    if b.amount is null then
      v_share := nullif(r.value, 0);
    elsif n = v_cnt then
      v_share := b.amount - v_acc;
    else
      v_share := round(b.amount * r.w / nullif(v_total, 0));
    end if;
    v_acc := v_acc + coalesce(v_share, 0);
    if b.paid_amount is null then
      v_paid := null;
    elsif n = v_cnt then
      v_paid := b.paid_amount - v_pacc;
    else
      v_paid := round(b.paid_amount * r.w / nullif(v_total, 0));
    end if;
    v_pacc := v_pacc + coalesce(v_paid, 0);
    select id into v_inv from public.pc_invoices where bill_id = p_bill and case_id = r.case_id;
    if v_inv is null then
      insert into public.pc_invoices (case_id, bill_id) values (r.case_id, p_bill) returning id into v_inv;
    end if;
    update public.pc_invoices
       set invoice_no = coalesce(b.doc_no, b.receipt_no),
           invoiced_at = (coalesce(b.doc_date, b.received_on)::timestamp at time zone 'Asia/Tokyo'),
           amount = v_share,
           invoice_file_name = b.file_name,
           paid_at = case when b.paid_on is null then null else (b.paid_on::timestamp at time zone 'Asia/Tokyo') end,
           paid_amount = case when b.paid_on is null then null else v_paid end,
           payment_file_name = b.payment_file_name,
           skipped = false,
           note = '請求書 ' || b.receipt_no || ' から（' || v_cnt || ' 件の注文に按分）',
           updated_at = now(),
           updated_by = auth.uid()
     where id = v_inv;
    update public.pc_cases set updated_at = now(), updated_by = auth.uid() where id = r.case_id;
  end loop;
  update public.pc_invoices
     set skipped = true, amount = 0, paid_amount = null, paid_at = null,
         note = '請求書 ' || b.receipt_no || ' から外れた', updated_at = now(), updated_by = auth.uid()
   where bill_id = p_bill and not (case_id = any (v_cases)) and not coalesce(skipped, false);
  return n;
end;
$$;

-- A bill kept: its lines allotted (as pc_receipt_save), its amount, its
-- payment when there is one, and each order's share. p: as
-- pc_receipt_save, with {amount, tax_amount, due_on, paid_on,
-- paid_amount, payment_file_name, payment_path}. Its id.
create or replace function public.pc_bill_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  v_id := public.pc_receipt_save(p || jsonb_build_object('kind', 'invoice'));
  perform public.pc_bill_update(p || jsonb_build_object('id', v_id));
  return v_id;
end;
$$;

-- A bill's head set: what p has of amount, tax_amount, due_on, doc_no,
-- doc_date, note and its payment (paid_on, paid_amount, payment_file_name,
-- payment_path; paid_on '' takes the payment off). Each order's share
-- follows.
create or replace function public.pc_bill_update(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  function_day text := '^\d{4}-\d{2}-\d{2}$';
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if not exists (select 1 from public.pc_receipts where id = v_id and kind = 'invoice') then
    raise exception 'pc_bill_unknown';
  end if;
  update public.pc_receipts
     set amount = case when p ? 'amount' then public.pc_num(p->>'amount') else amount end,
         tax_amount = case when p ? 'tax_amount' then public.pc_num(p->>'tax_amount') else tax_amount end,
         due_on = case when p ? 'due_on' then case when coalesce(p->>'due_on', '') ~ function_day then (p->>'due_on')::date end
                       else due_on end,
         doc_no = case when p ? 'doc_no' then nullif(btrim(coalesce(p->>'doc_no', '')), '') else doc_no end,
         doc_date = case when p ? 'doc_date' then case when coalesce(p->>'doc_date', '') ~ function_day then (p->>'doc_date')::date end
                         else doc_date end,
         note = case when p ? 'note' then nullif(btrim(coalesce(p->>'note', '')), '') else note end,
         paid_on = case when p ? 'paid_on' then case when coalesce(p->>'paid_on', '') ~ function_day then (p->>'paid_on')::date end
                        else paid_on end,
         paid_amount = case when p ? 'paid_amount' then public.pc_num(p->>'paid_amount') else paid_amount end,
         payment_file_name = case when p ? 'payment_file_name' then nullif(p->>'payment_file_name', '') else payment_file_name end,
         payment_path = case when p ? 'payment_path' then nullif(p->>'payment_path', '') else payment_path end,
         updated_at = now(),
         updated_by = auth.uid()
   where id = v_id;
  -- No payment day: no payment.
  update public.pc_receipts set paid_amount = null where id = v_id and paid_on is null;
  perform public.pc_bill_cases(v_id);
  return true;
end;
$$;

-- A bill's line set right: an allotment confirmed (sure), moved (all or
-- part) to another order line, or what was left (過剰・注文外) given to an
-- order line. p as pc_receipt_move. The orders' shares follow.
create or replace function public.pc_bill_move(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  x public.pc_receipt_allocs;
  v_to public.pc_lines;
  v_rl public.pc_receipt_lines;
  v_bill bigint;
  v_qty integer;
  v_left integer;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if nullif(p->>'to_line_id', '') is not null then
    select * into v_to from public.pc_lines where id = (p->>'to_line_id')::bigint;
    if v_to.id is null or v_to.removed then
      raise exception 'pc_receipt_line_unknown';
    end if;
  end if;
  if nullif(p->>'alloc_id', '') is not null then
    select * into x from public.pc_receipt_allocs where id = (p->>'alloc_id')::bigint for update;
    select rl.receipt_id into v_bill from public.pc_receipt_lines rl where rl.id = x.receipt_line_id;
  else
    select * into v_rl from public.pc_receipt_lines where id = nullif(p->>'receipt_line_id', '')::bigint;
    v_bill := v_rl.receipt_id;
  end if;
  if not exists (select 1 from public.pc_receipts where id = v_bill and kind = 'invoice') then
    raise exception 'pc_bill_unknown';
  end if;
  if x.id is not null then
    if v_to.id is null then
      update public.pc_receipt_allocs set sure = coalesce((p->>'sure')::boolean, true), basis = 'manual',
             updated_at = now(), updated_by = auth.uid()
       where id = x.id;
      return true;
    end if;
    if v_to.id = x.line_id then
      return true;
    end if;
    v_qty := least(coalesce(public.pc_int(p->>'qty'), x.qty), x.qty);
    if v_qty <= 0 then
      raise exception 'pc_receipt_qty';
    end if;
    if v_qty = x.qty then
      update public.pc_receipt_allocs set line_id = v_to.id, case_id = v_to.case_id, basis = 'manual', sure = true,
             updated_at = now(), updated_by = auth.uid()
       where id = x.id;
    else
      update public.pc_receipt_allocs set qty = qty - v_qty, updated_at = now(), updated_by = auth.uid() where id = x.id;
      insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure)
      values (x.receipt_line_id, v_to.id, v_to.case_id, v_qty, 'manual', true);
    end if;
  else
    if v_rl.id is null or v_to.id is null then
      raise exception 'pc_receipt_line_unknown';
    end if;
    select v_rl.qty - coalesce(sum(a.qty), 0) into v_left from public.pc_receipt_allocs a where a.receipt_line_id = v_rl.id;
    v_qty := least(coalesce(public.pc_int(p->>'qty'), v_left), v_left);
    if v_qty <= 0 then
      raise exception 'pc_receipt_qty';
    end if;
    insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure)
    values (v_rl.id, v_to.id, v_to.case_id, v_qty, 'manual', true);
  end if;
  perform public.pc_bill_cases(v_bill);
  return true;
end;
$$;

-- What came from a supplier and is not billed yet (納品済み・未請求), oldest
-- order first. p: {supplier_id}.
create or replace function public.pc_unbilled(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by (x->>'ordered_on') nulls last, (x->>'case_id')::bigint, (x->>'line_no')::integer)
      from (select jsonb_build_object('line_id', l.id, 'case_id', c.id, 'case_no', c.case_no, 'order_id', o.id,
                                      'order_no', o.order_no, 'ordered_on', coalesce(o.wish_date, c.wish_date),
                                      'line_no', l.line_no, 'product_code', l.product_code, 'jan_code', l.jan_code,
                                      'name', l.name, 'confirmed', l.confirmed_qty, 'delivered', l.delivered_qty,
                                      'billed', public.pc_line_billed(l.id), 'unit_price', l.unit_price) as x
              from public.pc_lines l
              join public.pc_cases c on c.id = l.case_id
              left join public.pc_orders o on o.id = c.order_id
             where not l.removed and c.removed_at is null
               and c.supplier_id = nullif(p->>'supplier_id', '')::bigint
               and coalesce(l.delivered_qty, 0) > public.pc_line_billed(l.id)
             limit 500) q), '[]'::jsonb);
end;
$$;

-- A case bill made from a supplier's bill is set from that bill.
do $$
declare
  def text;
  frag text := $f$    raise exception 'pc invoice % not found', v_id;
  end if;$f$;
begin
  select pg_get_functiondef('public.pc_invoice_save(jsonb)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_invoice_save: check not found'; end if;
  execute replace(def, frag, frag || $f$
  if exists (select 1 from public.pc_invoices where id = v_id and bill_id is not null) then
    raise exception 'pc_invoice_from_bill';
  end if;$f$);
end $$;

grant execute on function public.pc_bill_save(jsonb) to authenticated, service_role;
grant execute on function public.pc_bill_update(jsonb) to authenticated, service_role;
grant execute on function public.pc_bill_move(jsonb) to authenticated, service_role;
grant execute on function public.pc_unbilled(jsonb) to authenticated, service_role;
revoke execute on function public.pc_bill_save(jsonb) from public, anon;
revoke execute on function public.pc_bill_update(jsonb) from public, anon;
revoke execute on function public.pc_bill_move(jsonb) from public, anon;
revoke execute on function public.pc_unbilled(jsonb) from public, anon;
revoke execute on function public.pc_bill_cases(bigint) from public, anon, authenticated;
revoke execute on function public.pc_line_billed(bigint) from public, anon, authenticated;
revoke execute on function public.pc_billable_lines(bigint, text, text) from public, anon, authenticated;
revoke execute on function public.pc_paper_lines(text, bigint, text, text) from public, anon, authenticated;

-- 割り当て案 also with each order line's numbers (正式・届いた・請求済み・単価),
-- so a bill can be checked before it is kept.
do $$
declare
  def text;
  frag text := $f$'owed', o.owed - coalesce((v_taken->>(o.line_id::text))::integer, 0)) as x$f$;
begin
  select pg_get_functiondef('public.pc_receipt_plan(jsonb)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_receipt_plan: owed field not found'; end if;
  execute replace(def, frag, $f$'owed', o.owed - coalesce((v_taken->>(o.line_id::text))::integer, 0))
                                   || (select jsonb_build_object('confirmed', coalesce(pl.confirmed_qty, pl.reply_qty),
                                                                 'delivered', pl.delivered_qty,
                                                                 'billed', public.pc_line_billed(pl.id),
                                                                 'line_price', pl.unit_price)
                                         from public.pc_lines pl where pl.id = o.line_id) as x$f$);
end $$;
