-- 0314: 振込の記録. A bank transfer (振込控え) kept as what it is — one sum
-- on one day — and which bills it paid, each with its part: a supplier's
-- bills (pc_receipts, kind invoice) and the bills kept on one order's case
-- (pc_invoices with no bill_id). Until now a payment was only a day and a
-- sum on each bill, so what one transfer had paid together was lost.
-- A transfer that fits no bill yet is kept too, its rest shown. An item
-- taken off is marked (replaced_at), a transfer called off too (voided_at).
create table if not exists public.pc_transfers (
  id bigint generated always as identity primary key,
  supplier_id bigint references public.delivery_suppliers (id),
  supplier_name text,
  paid_on date not null,
  amount numeric not null check (amount > 0),
  file_name text,
  path text,
  marks jsonb,
  note text,
  voided_at timestamptz,
  voided_by uuid,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
create table if not exists public.pc_transfer_items (
  id bigint generated always as identity primary key,
  transfer_id bigint not null references public.pc_transfers (id),
  bill_id bigint references public.pc_receipts (id),
  invoice_id bigint references public.pc_invoices (id),
  amount numeric not null check (amount > 0),
  replaced_at timestamptz,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  check ((bill_id is null) <> (invoice_id is null))
);
create index if not exists pc_transfer_items_transfer on public.pc_transfer_items (transfer_id) where replaced_at is null;
create index if not exists pc_transfer_items_bill on public.pc_transfer_items (bill_id) where replaced_at is null;
create index if not exists pc_transfer_items_invoice on public.pc_transfer_items (invoice_id) where replaced_at is null;
comment on table public.pc_transfers is '振込（1回の送金）の記録（0314）。';
comment on table public.pc_transfer_items is '振込がどの請求書をいくら払ったか（0314）。';
alter table public.pc_transfers enable row level security;
alter table public.pc_transfer_items enable row level security;
revoke all on public.pc_transfers, public.pc_transfer_items from public, anon, authenticated;

-- One item put on its bill (p_sign 1) or taken off it (-1, once marked):
-- what the bill was paid follows, and its orders' shares.
create or replace function public.pc_transfer_put(p_item bigint, p_sign integer)
returns void language plpgsql security definer set search_path to '' as $$
declare
  i public.pc_transfer_items;
  t public.pc_transfers;
  v_paid numeric;
  v_name text;
  v_path text;
  v_on date;
  v_marks jsonb;
begin
  select * into i from public.pc_transfer_items where id = p_item;
  -- The transfer whose slip the bill shows: this one, or the last still on it.
  select x.* into t
    from public.pc_transfers x join public.pc_transfer_items y on y.transfer_id = x.id
   where y.replaced_at is null and x.voided_at is null
     and (y.bill_id = i.bill_id or y.invoice_id = i.invoice_id)
   order by x.paid_on desc, x.id desc limit 1;
  if i.bill_id is not null then
    select coalesce(r.paid_amount, 0), r.payment_file_name, r.payment_path, r.paid_on, r.payment_marks
      into v_paid, v_name, v_path, v_on, v_marks from public.pc_receipts r where r.id = i.bill_id for update;
  else
    select coalesce(r.paid_amount, 0), r.payment_file_name, r.payment_path, (r.paid_at at time zone 'Asia/Tokyo')::date
      into v_paid, v_name, v_path, v_on from public.pc_invoices r where r.id = i.invoice_id for update;
  end if;
  v_paid := greatest(v_paid + p_sign * i.amount, 0);
  if t.id is not null then
    v_on := t.paid_on;
    if t.path is not null then
      v_name := t.file_name; v_path := t.path; v_marks := t.marks;
    end if;
  elsif v_paid <= 0.5 then
    v_on := null; v_name := null; v_path := null; v_marks := null; v_paid := null;
  end if;
  if i.bill_id is not null then
    perform public.pc_bill_update(jsonb_build_object('id', i.bill_id, 'paid_on', v_on, 'paid_amount', v_paid,
                                                     'payment_file_name', v_name, 'payment_path', v_path, 'payment_marks', v_marks));
  else
    update public.pc_invoices
       set paid_at = (v_on::timestamp at time zone 'Asia/Tokyo'), paid_amount = v_paid,
           payment_file_name = v_name, payment_path = v_path, updated_at = now(), updated_by = auth.uid()
     where id = i.invoice_id;
    update public.pc_cases c set updated_at = now(), updated_by = auth.uid()
      from public.pc_invoices n where n.id = i.invoice_id and c.id = n.case_id;
  end if;
end;
$$;

-- What a transfer paid, set: [{bill_id | invoice_id, amount}], in place of
-- what it was put on before. How many.
create or replace function public.pc_transfer_items_set(p_id bigint, p_items jsonb)
returns integer language plpgsql security definer set search_path to '' as $$
declare
  t public.pc_transfers;
  i public.pc_transfer_items;
  e jsonb;
  v_id bigint;
  v_bill bigint;
  v_inv bigint;
  v_amt numeric;
  v_sum numeric := 0;
  n integer := 0;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into t from public.pc_transfers where id = p_id for update;
  if t.id is null or t.voided_at is not null then
    raise exception 'pc_transfer_not_found';
  end if;
  for i in select * from public.pc_transfer_items where transfer_id = p_id and replaced_at is null order by id loop
    update public.pc_transfer_items set replaced_at = now() where id = i.id;
    perform public.pc_transfer_put(i.id, -1);
  end loop;
  for e in select * from jsonb_array_elements(case when jsonb_typeof(p_items) = 'array' then p_items else '[]' end) loop
    v_bill := nullif(e->>'bill_id', '')::bigint;
    v_inv := nullif(e->>'invoice_id', '')::bigint;
    v_amt := public.pc_num(e->>'amount');
    if (v_bill is null) = (v_inv is null) or coalesce(v_amt, 0) <= 0 then
      raise exception 'pc_transfer_item_wrong';
    end if;
    if v_bill is not null and not exists (select 1 from public.pc_receipts where id = v_bill and kind = 'invoice') then
      raise exception 'pc_bill_unknown';
    end if;
    -- A share of a supplier's bill is paid on that bill.
    if v_inv is not null and not exists (select 1 from public.pc_invoices where id = v_inv and bill_id is null) then
      raise exception 'pc_invoice_from_bill';
    end if;
    if exists (select 1 from public.pc_transfer_items
                where transfer_id = p_id and replaced_at is null and (bill_id = v_bill or invoice_id = v_inv)) then
      raise exception 'pc_transfer_item_wrong';
    end if;
    v_sum := v_sum + v_amt;
    if v_sum > t.amount + 1 then
      raise exception 'pc_transfer_too_much';
    end if;
    insert into public.pc_transfer_items (transfer_id, bill_id, invoice_id, amount)
    values (p_id, v_bill, v_inv, v_amt) returning id into v_id;
    perform public.pc_transfer_put(v_id, 1);
    n := n + 1;
  end loop;
  return n;
end;
$$;

-- A transfer kept, with what it paid (none: to be put on its bills later).
-- The same sum on the same day by the same file or to the same supplier is
-- asked about first (pc_transfer_twice) unless p.again. Its id.
create or replace function public.pc_transfer_save(p jsonb)
returns bigint language plpgsql security definer set search_path to '' as $$
declare
  v_id bigint;
  v_on date;
  v_amt numeric := public.pc_num(p->>'amount');
  v_sup bigint := nullif(p->>'supplier_id', '')::bigint;
  v_file text := nullif(btrim(coalesce(p->>'file_name', '')), '');
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if coalesce(v_amt, 0) <= 0 or coalesce(p->>'paid_on', '') !~ '^\d{4}-\d{2}-\d{2}$' then
    raise exception 'pc_transfer_amount_day_needed';
  end if;
  v_on := (p->>'paid_on')::date;
  perform pg_advisory_xact_lock(hashtext('pc_transfer_save'));
  if not coalesce((p->>'again')::boolean, false) and exists (
       select 1 from public.pc_transfers t
        where t.voided_at is null and t.amount = v_amt and t.paid_on = v_on
          and (t.supplier_id is not distinct from v_sup or v_sup is null or t.supplier_id is null or t.file_name = v_file)) then
    raise exception 'pc_transfer_twice';
  end if;
  insert into public.pc_transfers (supplier_id, supplier_name, paid_on, amount, file_name, path, marks, note)
  values (v_sup, coalesce((select s.name from public.delivery_suppliers s where s.id = v_sup), nullif(btrim(coalesce(p->>'supplier_name', '')), '')),
          v_on, v_amt, v_file, nullif(p->>'path', ''),
          case when jsonb_typeof(p->'marks') = 'array' then p->'marks' end, nullif(btrim(coalesce(p->>'note', '')), ''))
  returning id into v_id;
  perform public.pc_transfer_items_set(v_id, p->'items');
  return v_id;
end;
$$;

-- A transfer called off (put in by mistake): off its bills, kept marked.
create or replace function public.pc_transfer_void(p_id bigint)
returns boolean language plpgsql security definer set search_path to '' as $$
begin
  perform public.pc_transfer_items_set(p_id, '[]'::jsonb);
  update public.pc_transfers set voided_at = now(), voided_by = auth.uid() where id = p_id;
  return true;
end;
$$;

-- A bill's payment taken off on its own screen: no transfer is on it.
create or replace function public.pc_transfer_items_off()
returns trigger language plpgsql security definer set search_path to '' as $$
begin
  if tg_table_name = 'pc_receipts' then
    update public.pc_transfer_items set replaced_at = now() where bill_id = new.id and replaced_at is null;
  else
    update public.pc_transfer_items set replaced_at = now() where invoice_id = new.id and replaced_at is null;
  end if;
  return null;
end;
$$;
create or replace trigger pc_receipts_transfer_off after update of paid_on on public.pc_receipts
  for each row when (old.paid_on is not null and new.paid_on is null) execute function public.pc_transfer_items_off();
create or replace trigger pc_invoices_transfer_off after update of paid_at on public.pc_invoices
  for each row when (old.paid_at is not null and new.paid_at is null) execute function public.pc_transfer_items_off();

-- お金の流れ: the transfers with what each paid; the suppliers' bills with
-- the orders each is of (their share, the pieces billed that have not come)
-- and what its lines come to; the bills kept on one order's case.
create or replace function public.pc_money_flow(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path to '' as $$
declare
  v_sup bigint := nullif(p->>'supplier_id', '')::bigint;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return jsonb_build_object(
    'transfers', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', t.id, 'supplier_id', t.supplier_id, 'supplier_name', t.supplier_name, 'paid_on', t.paid_on, 'amount', t.amount,
               'file_name', t.file_name, 'path', t.path, 'note', t.note,
               'items', coalesce((select jsonb_agg(jsonb_build_object('bill_id', i.bill_id, 'invoice_id', i.invoice_id, 'amount', i.amount) order by i.id)
                                    from public.pc_transfer_items i where i.transfer_id = t.id and i.replaced_at is null), '[]'::jsonb))
             order by t.paid_on desc, t.id desc)
        from (select * from public.pc_transfers x
               where x.voided_at is null and (v_sup is null or x.supplier_id = v_sup or x.supplier_id is null)
               order by x.paid_on desc, x.id desc limit 500) t), '[]'::jsonb),
    'bills', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'no', r.receipt_no, 'doc_no', r.doc_no, 'supplier_id', r.supplier_id, 'supplier_name', r.supplier_name,
               'day', coalesce(r.doc_date, r.received_on), 'due_on', r.due_on, 'amount', r.amount, 'freight', r.freight,
               'carry_over', r.carry_over, 'carry_paid', public.pc_bill_carry_paid(r.id),
               'paid_on', r.paid_on, 'paid_amount', r.paid_amount, 'payment_file_name', r.payment_file_name,
               'value', (select sum(l.qty * l.unit_price) from public.pc_receipt_lines l where l.receipt_id = r.id),
               'unpriced', (select count(*) from public.pc_receipt_lines l where l.receipt_id = r.id and l.unit_price is null and l.qty > 0),
               'unsure', (select coalesce(sum(a.qty), 0) from public.pc_receipt_allocs a join public.pc_receipt_lines l on l.id = a.receipt_line_id
                           where l.receipt_id = r.id and not a.sure),
               'over', (select coalesce(sum(l.qty - coalesce((select sum(a.qty) from public.pc_receipt_allocs a where a.receipt_line_id = l.id), 0)), 0)
                          from public.pc_receipt_lines l where l.receipt_id = r.id and coalesce(l.unit_price, 1) > 0),
               'orders', coalesce((
                 select jsonb_agg(jsonb_build_object('case_id', c.id, 'case_no', c.case_no, 'order_id', o.id, 'order_no', o.order_no,
                                                     'ordered_on', coalesce(o.wish_date, c.wish_date), 'amount', n.amount, 'paid_amount', n.paid_amount,
                                                     'billed', q.qty, 'short', q.short) order by coalesce(o.wish_date, c.wish_date), c.id)
                   from (select a.case_id, sum(a.qty) as qty,
                                sum(least(a.qty, greatest(public.pc_line_billed(l.id) - coalesce(l.delivered_qty, 0), 0))) as short
                           from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
                           join public.pc_lines l on l.id = a.line_id
                          where rl.receipt_id = r.id group by a.case_id) q
                   join public.pc_cases c on c.id = q.case_id
                   left join public.pc_orders o on o.id = c.order_id
                   left join public.pc_invoices n on n.bill_id = r.id and n.case_id = c.id and not coalesce(n.skipped, false)), '[]'::jsonb))
             order by coalesce(r.doc_date, r.received_on) desc, r.id desc)
        from (select * from public.pc_receipts x
               where x.kind = 'invoice' and (v_sup is null or x.supplier_id = v_sup)
               order by coalesce(x.doc_date, x.received_on) desc, x.id desc limit 500) r), '[]'::jsonb),
    'invoices', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', n.id, 'no', n.invoice_no, 'supplier_id', c.supplier_id, 'supplier_name', c.supplier_name,
               'day', (n.invoiced_at at time zone 'Asia/Tokyo')::date, 'amount', n.amount,
               'paid_on', (n.paid_at at time zone 'Asia/Tokyo')::date, 'paid_amount', n.paid_amount, 'payment_file_name', n.payment_file_name,
               'orders', jsonb_build_array(jsonb_build_object(
                  'case_id', c.id, 'case_no', c.case_no, 'order_id', o.id, 'order_no', o.order_no, 'ordered_on', coalesce(o.wish_date, c.wish_date),
                  'amount', n.amount, 'paid_amount', n.paid_amount,
                  'short', (select coalesce(sum(greatest(coalesce(l.confirmed_qty, l.reply_qty, 0) - coalesce(l.delivered_qty, 0), 0)), 0)
                              from public.pc_lines l where l.case_id = c.id))))
             order by n.invoiced_at desc nulls last, n.id desc)
        from (select * from public.pc_invoices y where y.bill_id is null and not coalesce(y.skipped, false)
               order by y.invoiced_at desc nulls last, y.id desc limit 500) n
        join public.pc_cases c on c.id = n.case_id
        left join public.pc_orders o on o.id = c.order_id
       where c.removed_at is null and (v_sup is null or c.supplier_id = v_sup)), '[]'::jsonb));
end;
$$;

revoke all on function public.pc_transfer_put(bigint, integer), public.pc_transfer_items_off() from public, anon, authenticated;
revoke all on function public.pc_transfer_items_set(bigint, jsonb), public.pc_transfer_save(jsonb), public.pc_transfer_void(bigint),
  public.pc_money_flow(jsonb) from public, anon;
grant execute on function public.pc_transfer_items_set(bigint, jsonb), public.pc_transfer_save(jsonb), public.pc_transfer_void(bigint),
  public.pc_money_flow(jsonb) to authenticated, service_role;
