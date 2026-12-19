-- 0298: 二重払い — a bill paid twice, found and shown with its papers.
--
-- A supplier's bill can carry what was owed before (繰越, 0295). When the
-- payment of the bill before is not yet in the supplier's books at the cut
-- (御入金額 0), the next bill carries that amount again: paying the next
-- bill in full pays it twice (エコーマインド 11/02 and 11/06, 参考ファイル⑤).
--
-- The bill before is the supplier's latest bill dated before. Of the next
-- bill's 繰越, the part already paid is what was paid on the bill before
-- beyond what the 繰越 leaves of it:
--     already = clamp(prev.paid_amount + carry − prev.amount, 0, carry)
-- Not yet paid: the next bill is to be paid without it (warn). Paid: the
-- part of the payment beyond the goods that went to the 繰越, less what of
-- the 繰越 was still owed, was paid twice. The supplier's later papers
-- (a minus bill: 払いすぎ; 御入金額 minus: 返金) show it given back.
--
-- What a bill says beside its amount is kept too (前月御請求額, 御入金額),
-- and where on the paper the reader saw each thing (marks: the boxes the
-- 資料 draws), for the bill and for its transfer slip.

alter table public.pc_receipts add column if not exists prev_amount numeric(14, 2);
alter table public.pc_receipts add column if not exists received numeric(14, 2);
alter table public.pc_receipts add column if not exists marks jsonb;
alter table public.pc_receipts add column if not exists payment_marks jsonb;
comment on column public.pc_receipts.prev_amount is '前月御請求額（請求書に書かれた前回の請求額）（0298）。';
comment on column public.pc_receipts.received is '御入金額（仕入先が受け取った額。マイナスは仕入先からの返金）（0298）。';
comment on column public.pc_receipts.marks is '書類のどこに何が書かれていたか: [{field, page, box: [x0, y0, x1, y1] 0..1000}]（0298）。';
comment on column public.pc_receipts.payment_marks is '振込の書類のどこに何が書かれていたか（marks と同じ形）（0298）。';

-- The bill head takes them too.
do $$
declare
  def text;
  frag text := $f$         carry_over = case when p ? 'carry_over' then public.pc_num(p->>'carry_over') else carry_over end,$f$;
begin
  select pg_get_functiondef('public.pc_bill_update(jsonb)'::regprocedure) into def;
  if (length(def) - length(replace(def, frag, ''))) / length(frag) <> 1 then
    raise exception 'pc_bill_update: carry_over not found once';
  end if;
  execute replace(def, frag, frag || $f$
         prev_amount = case when p ? 'prev_amount' then public.pc_num(p->>'prev_amount') else prev_amount end,
         received = case when p ? 'received' then public.pc_num(p->>'received') else received end,
         marks = case when p ? 'marks' then case when jsonb_typeof(p->'marks') = 'array' then p->'marks' end else marks end,
         payment_marks = case when p ? 'payment_marks'
                              then case when jsonb_typeof(p->'payment_marks') = 'array' then p->'payment_marks' end
                              else payment_marks end,$f$);
end $$;

-- The supplier's bill before this one (the latest dated before it).
create or replace function public.pc_bill_prev(p_bill bigint)
returns bigint language sql stable security definer set search_path = '' as $$
  select p.id
    from public.pc_receipts b
    join public.pc_receipts p on p.kind = 'invoice' and p.supplier_id = b.supplier_id and p.id <> b.id
         and (coalesce(p.doc_date, p.received_on), p.id) < (coalesce(b.doc_date, b.received_on), b.id)
   where b.id = p_bill and b.kind = 'invoice' and b.supplier_id is not null
   order by coalesce(p.doc_date, p.received_on) desc, p.id desc
   limit 1
$$;

-- Of a bill's 繰越, what was already paid on the bill before.
create or replace function public.pc_bill_carry_paid(p_bill bigint)
returns numeric language sql stable security definer set search_path = '' as $$
  select coalesce((
    select greatest(least(coalesce(p.paid_amount, 0) + b.carry_over - p.amount, b.carry_over), 0)
      from public.pc_receipts b
      join public.pc_receipts p on p.id = public.pc_bill_prev(b.id)
     where b.id = p_bill and b.carry_over > 0 and p.amount is not null and p.paid_on is not null), 0)
$$;

-- Each order's share of what was paid: the 繰越 already paid on the bill
-- before is not owed again, and what was paid twice is not the orders'.
do $$
declare
  def text;
  parts text[] := array[
    $f$  v_cases bigint[] := '{}';
begin$f$,
    $f$    raise exception 'pc_bill_unknown';
  end if;$f$,
    $f$v_paid := greatest(b.paid_amount - coalesce(b.carry_over, 0), 0) - v_pacc;$f$,
    $f$v_paid := round(greatest(b.paid_amount - coalesce(b.carry_over, 0), 0) * r.w / nullif(v_total, 0));$f$];
  repl text[] := array[
    $f$  v_cases bigint[] := '{}';
  v_cp numeric := 0;
  v_topay numeric;
begin$f$,
    $f$    raise exception 'pc_bill_unknown';
  end if;
  v_cp := public.pc_bill_carry_paid(p_bill);
  v_topay := greatest(coalesce(b.paid_amount, 0) - (coalesce(b.carry_over, 0) - v_cp), 0);
  if v_cp > 0 and b.amount is not null then
    v_topay := least(v_topay, greatest(b.amount - coalesce(b.carry_over, 0), 0));
  end if;$f$,
    $f$v_paid := v_topay - v_pacc;$f$,
    $f$v_paid := round(v_topay * r.w / nullif(v_total, 0));$f$];
  i integer;
begin
  select pg_get_functiondef('public.pc_bill_cases(bigint)'::regprocedure) into def;
  for i in 1 .. array_length(parts, 1) loop
    if (length(def) - length(replace(def, parts[i], ''))) / length(parts[i]) <> 1 then
      raise exception 'pc_bill_cases: part % not found once', i;
    end if;
    def := replace(def, parts[i], repl[i]);
  end loop;
  execute def;
end $$;

-- A bill's payment set: the supplier's next bill, whose 繰越 it may pay,
-- has its shares set again.
do $$
declare
  def text;
  frag text := $f$  perform public.pc_bill_cases(v_id);
  return true;$f$;
begin
  select pg_get_functiondef('public.pc_bill_update(jsonb)'::regprocedure) into def;
  if (length(def) - length(replace(def, frag, ''))) / length(frag) <> 1 then
    raise exception 'pc_bill_update: shares call not found once';
  end if;
  execute replace(def, frag, $f$  perform public.pc_bill_cases(v_id);
  perform public.pc_bill_cases(n.id)
     from public.pc_receipts n
    where n.kind = 'invoice' and n.carry_over > 0 and public.pc_bill_prev(n.id) = v_id;
  return true;$f$);
end $$;

-- A bill as the 資料 shows it.
create or replace function public.pc_bill_brief(p_bill bigint)
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('id', r.id, 'receipt_no', r.receipt_no, 'supplier_id', r.supplier_id,
                            'supplier_name', r.supplier_name, 'doc_no', r.doc_no, 'doc_date', r.doc_date,
                            'received_on', r.received_on, 'amount', r.amount, 'tax_amount', r.tax_amount,
                            'freight', r.freight, 'carry_over', r.carry_over, 'prev_amount', r.prev_amount,
                            'received', r.received, 'paid_on', r.paid_on, 'paid_amount', r.paid_amount,
                            'file_name', r.file_name, 'storage_path', r.storage_path,
                            'payment_file_name', r.payment_file_name, 'payment_path', r.payment_path,
                            'marks', r.marks, 'payment_marks', r.payment_marks)
    from public.pc_receipts r where r.id = p_bill
$$;

-- The bills paid twice (or about to be). p: {supplier_id?, bill_id?} — a
-- bill_id gives those it is one of the papers of. Each:
--   state  'warn' (the next bill not paid yet: pay it without what is
--          already paid), 'twice' (paid twice, not all given back),
--          'refunded' (given back);
--   amount what is (or would be) paid twice; to_pay what the next bill
--          asks without it; refunded what the supplier gave back;
--   first  the bill paid; second the bill that carried it again; after the
--          supplier's later papers that show it (role 'over': 払いすぎ,
--          'refund': 返金).
create or replace function public.pc_double_pays(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_sup bigint := nullif(p->>'supplier_id', '')::bigint;
  v_bill bigint := nullif(p->>'bill_id', '')::bigint;
  b record;
  v_out jsonb := '[]'::jsonb;
  v_already numeric;
  v_goods numeric;
  v_paidcarry numeric;
  v_amount numeric;
  v_after jsonb;
  v_back numeric;
  v_ids bigint[];
  v_state text;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for b in select n.*, public.pc_bill_prev(n.id) as prev_id
             from public.pc_receipts n
            where n.kind = 'invoice' and n.carry_over > 0 and n.supplier_id is not null
              and (v_sup is null or n.supplier_id = v_sup)
            order by coalesce(n.doc_date, n.received_on), n.id
            limit 500 loop
    continue when b.prev_id is null;
    v_already := public.pc_bill_carry_paid(b.id);
    continue when v_already <= 0.5;
    v_goods := coalesce(b.amount, 0) - b.carry_over;
    if b.paid_on is null then
      v_state := 'warn';
      v_amount := v_already;
      v_after := '[]'::jsonb;
      v_back := 0;
    else
      v_paidcarry := least(greatest(coalesce(b.paid_amount, 0) - v_goods, 0), b.carry_over);
      v_amount := v_paidcarry - (b.carry_over - v_already);
      continue when v_amount <= 0.5;
      -- The supplier's later papers that show it.
      select coalesce(jsonb_agg(public.pc_bill_brief(a.id) || jsonb_build_object(
                        'role', case when coalesce(a.received, 0) < 0
                                       or (a.received is null and a.prev_amount < 0 and coalesce(a.amount, 0) >= 0)
                                     then 'refund' else 'over' end)
                      order by coalesce(a.doc_date, a.received_on), a.id), '[]'::jsonb),
             coalesce(sum(case when a.received < 0 then -a.received
                               when a.received is null and a.prev_amount < 0 and coalesce(a.amount, 0) >= 0 then -a.prev_amount
                               else 0 end), 0)
        into v_after, v_back
        from (select a.* from public.pc_receipts a
               where a.kind = 'invoice' and a.supplier_id = b.supplier_id and a.id not in (b.id, b.prev_id)
                 and coalesce(a.doc_date, a.received_on) >= b.paid_on
                 and (a.amount < 0 or a.received < 0 or a.prev_amount < 0 or a.carry_over < 0)
               order by coalesce(a.doc_date, a.received_on), a.id
               limit 6) a;
      v_state := case when v_back >= v_amount - 0.5 then 'refunded' else 'twice' end;
    end if;
    v_ids := array[b.id, b.prev_id] || coalesce((select array_agg((e->>'id')::bigint) from jsonb_array_elements(v_after) e), '{}');
    continue when v_bill is not null and not (v_bill = any (v_ids));
    v_out := v_out || jsonb_build_array(jsonb_build_object(
      'state', v_state, 'supplier_id', b.supplier_id, 'supplier_name', b.supplier_name,
      'amount', v_amount, 'to_pay', coalesce(b.amount, 0) - v_already, 'refunded', least(v_back, v_amount),
      'first', public.pc_bill_brief(b.prev_id), 'second', public.pc_bill_brief(b.id), 'after', v_after));
  end loop;
  return v_out;
end;
$$;

grant execute on function public.pc_double_pays(jsonb) to authenticated, service_role;
revoke execute on function public.pc_double_pays(jsonb) from public, anon;
revoke execute on function public.pc_bill_prev(bigint) from public, anon, authenticated;
revoke execute on function public.pc_bill_carry_paid(bigint) from public, anon, authenticated;
revoke execute on function public.pc_bill_brief(bigint) from public, anon, authenticated;
