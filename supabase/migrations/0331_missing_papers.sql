-- 不足の書類 (0331). What a record has no paper for is worked out from the
-- records themselves — never a list someone has to keep — so it shows as
-- soon as it is so, and goes as soon as the paper is in.
--
-- 1. pc_unproved_lines: goods said to have come that no delivery note says.
-- 2. pc_needs: each paper missing (納品明細・請求書・振込控え・輸出許可書・
--    B/L), from whom, since when, and what a person did about it: asked for
--    (with our own day to ask again), or agreed to go without.
-- 3. A note that comes later for goods already counted proves them (proof)
--    and adds nothing to the count; what it says beyond them is new goods.
-- 4. pc_receipt_file: a file put on a paper kept without one.

alter table public.pc_receipt_allocs add column if not exists proof boolean not null default false;
comment on column public.pc_receipt_allocs.proof is 'The paper is for goods already counted: it proves them and adds nothing (0331)';

create table if not exists public.pc_need_acts (
  id bigint generated always as identity primary key,
  need text not null,
  kind text not null,
  case_id bigint references public.pc_cases (id),
  receipt_id bigint references public.pc_receipts (id),
  invoice_id bigint references public.pc_invoices (id),
  shipment_id bigint references public.pc_shipments (id),
  action text not null check (action in ('ask', 'accept', 'reopen')),
  qty integer,
  until date,
  note text,
  data jsonb,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
create index if not exists pc_need_acts_need on public.pc_need_acts (need, id);
alter table public.pc_need_acts enable row level security;
revoke all on public.pc_need_acts from public, anon, authenticated;
comment on column public.pc_need_acts.qty is 'How many were without a paper when this was done: more since then opens it again (0331)';

-- Of each line: how many came, how many of them a kept paper says, and the
-- last day a count was put in with no paper.
create or replace function public.pc_unproved_lines(p_supplier bigint, p_case bigint)
returns table (line_id bigint, case_id bigint, delivered integer, papers integer, unproved integer, typed_on date)
language sql stable security definer set search_path to '' as $function$
  with li as materialized (
    select l.id, l.case_id, coalesce(l.delivered_qty, 0) as delivered
      from public.pc_lines l join public.pc_cases c on c.id = l.case_id
     where not l.removed and c.removed_at is null and coalesce(l.delivered_qty, 0) > 0
       and (p_supplier is null or c.supplier_id = p_supplier) and (p_case is null or c.id = p_case)
  ), st as materialized (
    select (e->>'line_id')::bigint as line_id, (e->>'delivered_qty')::integer as n, s.id as step_id,
           s.kind = 'delivery' and s.file_name is not null as filed, s.kind = 'delivery' as came,
           -- A part set right by hand (付け替え) is not a count put in.
           coalesce(s.note, '') !~ '^入荷 .*(付け替え|新しい納品として数えました)$' as typed,
           (s.happened_at at time zone 'Asia/Tokyo')::date as on_day
      from public.pc_steps s, jsonb_array_elements(case when jsonb_typeof(s.snapshot) = 'array' then s.snapshot else '[]'::jsonb end) e
     where s.case_id in (select li.case_id from li) and e ? 'delivered_qty' and e ? 'line_id'
  ), al as materialized (
    select a.line_id, a.step_id, case when rl.back then -a.qty else a.qty end as n, r.file_name is not null as filed
      from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
      join public.pc_receipts r on r.id = rl.receipt_id
     where r.kind = 'delivery' and a.case_id in (select li.case_id from li)
  ), pa as (
    select x.line_id, sum(x.n) as n from (
      select al.line_id, al.n from al where al.filed
      union all
      select st.line_id, st.n from st
       where st.filed and not exists (select 1 from public.pc_receipt_allocs a where a.step_id = st.step_id)) x
     group by x.line_id
  ), ty as (
    select x.line_id, max(x.d) as d from (
      select st.line_id, st.on_day as d from st where st.came and st.typed and not st.filed and st.n > 0
      union all
      select ch.line_id, (ch.at at time zone 'Asia/Tokyo')::date from public.pc_line_changes ch
       where ch.case_id in (select li.case_id from li)
         and coalesce((ch.after->>'delivered_qty')::integer, 0) > coalesce((ch.before->>'delivered_qty')::integer, 0)) x
     group by x.line_id
  )
  , cd as (select st.line_id, max(st.on_day) as d from st where st.came and st.n > 0 group by st.line_id)
  select li.id, li.case_id, li.delivered, greatest(coalesce(pa.n, 0), 0)::integer,
         greatest(li.delivered - greatest(coalesce(pa.n, 0), 0), 0)::integer, coalesce(ty.d, cd.d)
    from li left join pa on pa.line_id = li.id left join ty on ty.line_id = li.id left join cd on cd.line_id = li.id
$function$;
revoke execute on function public.pc_unproved_lines(bigint, bigint) from public, anon, authenticated;

-- Every paper missing. For the server's own use (the daily notice too).
create or replace function public.pc_needs_core()
returns jsonb language sql stable security definer set search_path to '' as $function$
  with day as (select (now() at time zone 'Asia/Tokyo')::date as today),
  un as materialized (select * from public.pc_unproved_lines(null, null)),
  bi as materialized (
    select a.line_id, sum(case when rl.back then -a.qty else a.qty end) as n
      from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
      join public.pc_receipts r on r.id = rl.receipt_id where r.kind = 'invoice' group by a.line_id
  ), came as materialized (
    select s.case_id, min((s.happened_at at time zone 'Asia/Tokyo')::date) as first_on, max((s.happened_at at time zone 'Asia/Tokyo')::date) as last_on
      from public.pc_steps s where s.kind = 'delivery' group by s.case_id
  ), n as (
    -- 納品明細: goods counted, no note says them.
    select 'slip' as kind, un.case_id as ref, un.case_id, null::bigint as receipt_id, null::bigint as invoice_id, null::bigint as shipment_id,
           count(*)::integer as lines, sum(un.unproved)::integer as qty, sum(un.delivered)::integer as total, null::numeric as amount,
           coalesce(max(un.typed_on), max(came.last_on)) as since
      from un left join came on came.case_id = un.case_id where un.unproved > 0 group by un.case_id
    union all
    -- 請求書: goods that came and are on no bill, once the bill is due by our own days.
    select 'bill', un.case_id, un.case_id, null, null, null,
           count(*)::integer, sum(un.delivered - coalesce(bi.n, 0))::integer, sum(un.delivered)::integer,
           sum((un.delivered - coalesce(bi.n, 0)) * l.unit_price), max(came.last_on)
      from un join public.pc_lines l on l.id = un.line_id left join bi on bi.line_id = un.line_id
      left join came on came.case_id = un.case_id, day
     where un.delivered > coalesce(bi.n, 0)
       and not exists (select 1 from public.pc_invoices i where i.case_id = un.case_id and i.bill_id is null)
     group by un.case_id, day.today
    having max(came.last_on) + public.pc_due_days() <= day.today
    union all
    -- A bill put in by hand, its paper not kept.
    select 'bill_file', r.id, null, r.id, null, null, 0, 0, 0, r.amount, coalesce(r.doc_date, r.received_on)
      from public.pc_receipts r where r.kind = 'invoice' and r.file_name is null
    union all
    select 'invoice_file', i.id, i.case_id, null, i.id, null, 0, 0, 0, i.amount, coalesce(i.invoiced_at, i.created_at)::date
      from public.pc_invoices i
     where i.bill_id is null and not coalesce(i.skipped, false) and i.invoice_file_name is null and (i.amount is not null or i.invoice_no is not null)
    union all
    -- 振込控え: paid, nothing to show for it.
    select 'pay_proof', r.id, null, r.id, null, null, 0, 0, 0, r.paid_amount, r.paid_on
      from public.pc_receipts r
     where r.kind = 'invoice' and r.paid_on is not null and r.payment_file_name is null
       and not exists (select 1 from public.pc_transfer_items ti join public.pc_transfers t on t.id = ti.transfer_id
                        where ti.bill_id = r.id and ti.replaced_at is null and t.voided_at is null and t.file_name is not null)
    union all
    select 'invoice_pay', i.id, i.case_id, null, i.id, null, 0, 0, 0, i.paid_amount, i.paid_at::date
      from public.pc_invoices i
     where i.bill_id is null and not coalesce(i.skipped, false) and i.paid_at is not null and i.payment_file_name is null
       and not exists (select 1 from public.pc_transfer_items ti join public.pc_transfers t on t.id = ti.transfer_id
                        where ti.invoice_id = i.id and ti.replaced_at is null and t.voided_at is null and t.file_name is not null)
    union all
    -- 輸出: what the forwarder gives back once the goods went out.
    select k.kind, s.id, null, null, null, s.id, 0, 0, 0, null, coalesce(s.shipped_on, (s.shipped_at at time zone 'Asia/Tokyo')::date)
      from public.pc_shipments s cross join (values ('permit', 'export_permit'), ('bl', 'bl_awb')) k(kind, sub), day
     where s.status = 'shipped' and coalesce(s.shipped_on, (s.shipped_at at time zone 'Asia/Tokyo')::date) + 7 <= day.today
       and not exists (select 1 from public.pc_docs d where d.shipment_id = s.id and d.sub = k.sub)
  ), j as (
    select n.*, n.kind || ':' || n.ref as need, a.action, a.qty as act_qty, a.until, a.note, a.created_at as act_at, a.created_by as act_by,
           (select count(*) from public.pc_need_acts z where z.need = n.kind || ':' || n.ref and z.action = 'ask') as asked
      from n left join lateral (select * from public.pc_need_acts x where x.need = n.kind || ':' || n.ref order by x.id desc limit 1) a on true
  )
  select coalesce(jsonb_agg(x order by x->>'supplier_name' nulls last, x->>'since', x->>'need'), '[]'::jsonb) from (
    select jsonb_strip_nulls(jsonb_build_object(
             'need', j.need, 'kind', j.kind, 'case_id', j.case_id, 'case_no', c.case_no, 'order_id', o.id, 'order_no', o.order_no,
             'ordered_on', coalesce(o.wish_date, c.wish_date), 'receipt_id', j.receipt_id, 'invoice_id', j.invoice_id, 'shipment_id', j.shipment_id,
             'supplier_id', coalesce(c.supplier_id, r.supplier_id), 'supplier_name', coalesce(c.supplier_name, r.supplier_name),
             'paper_no', coalesce(r.doc_no, i.invoice_no, r.receipt_no, s.ship_no), 'lines', j.lines, 'qty', j.qty, 'total', j.total,
             'amount', j.amount, 'since', j.since, 'asked', j.asked, 'act_at', j.act_at, 'until', j.until, 'note', j.note,
             'by', case when j.act_by is not null then public.user_display_name(j.act_by) end,
             'state', case when j.action = 'accept' and j.qty <= coalesce(j.act_qty, 0) then 'accepted'
                           when j.action = 'ask' and j.until < day.today then 'late'
                           when j.action = 'ask' then 'asked' else 'open' end)) as x
      from j cross join day
      left join public.pc_cases c on c.id = j.case_id
      left join public.pc_orders o on o.id = c.order_id
      left join public.pc_receipts r on r.id = j.receipt_id
      left join public.pc_invoices i on i.id = j.invoice_id
      left join public.pc_shipments s on s.id = j.shipment_id
     where (o.id is null or not o.draft) and c.removed_at is null) q
$function$;
revoke execute on function public.pc_needs_core() from public, anon, authenticated;

create or replace function public.pc_needs()
returns jsonb language plpgsql stable security definer set search_path to '' as $function$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return public.pc_needs_core();
end;
$function$;

-- The products a missing 納品明細 or 請求書 is for, to ask with.
create or replace function public.pc_need_lines(p_needs text[])
returns jsonb language plpgsql stable security definer set search_path to '' as $function$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('need', q.need, 'line_id', l.id, 'product_code', l.product_code, 'jan_code', coalesce(l.jan_code, l.jan_found),
                                        'name', l.name, 'maker', l.maker, 'class_code', upper(coalesce(l.class_code, c.class_code, o.class_code)),
                                        'came', q.came, 'has', q.has, 'qty', q.qty) order by q.need, l.line_no, l.id)
      from (select k.need, u.line_id, u.delivered as came, case k.kind when 'slip' then u.papers else public.pc_line_billed(u.line_id) end as has,
                   case k.kind when 'slip' then u.unproved else u.delivered - public.pc_line_billed(u.line_id) end as qty
              from (select x as need, split_part(x, ':', 1) as kind, split_part(x, ':', 2)::bigint as ref
                      from unnest(p_needs[1:200]) x where x ~ '^(slip|bill):[0-9]{1,15}$') k
              cross join lateral public.pc_unproved_lines(null, k.ref) u) q
      join public.pc_lines l on l.id = q.line_id
      join public.pc_cases c on c.id = l.case_id
      left join public.pc_orders o on o.id = c.order_id
     where q.qty > 0), '[]'::jsonb);
end;
$function$;

-- {needs: [..], action: ask | accept | reopen, until, note}. How many done.
create or replace function public.pc_need_act(p jsonb)
returns integer language plpgsql security definer set search_path to '' as $function$
declare
  n integer;
begin
  if not public.pc_can_receive() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  insert into public.pc_need_acts (need, kind, case_id, receipt_id, invoice_id, shipment_id, action, qty, until, note)
  select x->>'need', x->>'kind', (x->>'case_id')::bigint, (x->>'receipt_id')::bigint, (x->>'invoice_id')::bigint, (x->>'shipment_id')::bigint,
         p->>'action', (x->>'qty')::integer,
         case when p->>'action' = 'ask' then case when coalesce(p->>'until', '') ~ '^\d{4}-\d{2}-\d{2}$' then (p->>'until')::date
                                                  else (now() at time zone 'Asia/Tokyo')::date + 7 end end,
         nullif(left(btrim(coalesce(p->>'note', '')), 300), '')
    from jsonb_array_elements(public.pc_needs_core()) x
   where coalesce(p->'needs', '[]'::jsonb) ? (x->>'need');
  get diagnostics n = row_count;
  return n;
end;
$function$;

-- Once a day, to those who buy: said again only when something changed or
-- the day to ask again has come.
create or replace function public.pc_needs_notify()
returns integer language plpgsql security definer set search_path to '' as $function$
declare
  v_params jsonb;
  v_users integer := 0;
begin
  select jsonb_build_object('count', count(*), 'late', count(*) filter (where e->>'state' = 'late')) into v_params
    from jsonb_array_elements(public.pc_needs_core()) e where e->>'state' in ('open', 'late');
  if (v_params->>'count')::integer = 0 then
    return 0;
  end if;
  update public.pc_notices set params = v_params, created_at = now() where kind = 'needs' and read_at is null;
  insert into public.pc_notices (user_id, kind, params, link)
  select u.id, 'needs', v_params, '/needs'
    from public.app_users u
   where coalesce(u.status, 'active') = 'active'
     and (exists (select 1 from public.user_roles ur
                    join public.role_permissions rp on rp.role_id = ur.role_id
                    join public.permissions pm on pm.id = rp.permission_id
                   where ur.user_id = u.id and pm.code = 'purchase_order.manage')
          or exists (select 1 from public.user_roles ur join public.roles r on r.id = ur.role_id
                      where ur.user_id = u.id and r.code = 'system_admin'))
     and not exists (select 1 from public.pc_notices n
                      where n.user_id = u.id and n.kind = 'needs'
                        and (n.read_at is null
                             or (n.params = v_params and n.id = (select max(z.id) from public.pc_notices z where z.user_id = u.id and z.kind = 'needs'))));
  get diagnostics v_users = row_count;
  return v_users;
end;
$function$;
revoke execute on function public.pc_needs_notify() from public, anon, authenticated;

-- A file put on a delivery note or a bill kept without one.
create or replace function public.pc_receipt_file(p_id bigint, p_path text, p_name text)
returns boolean language plpgsql security definer set search_path to '' as $function$
declare
  r public.pc_receipts;
begin
  select * into r from public.pc_receipts where id = p_id for update;
  if r.id is null then
    raise exception 'pc_receipt_line_unknown';
  end if;
  if not (case when r.kind = 'invoice' then public.pc_can_edit() else public.pc_can_receive() end) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if r.storage_path is not null then
    raise exception 'pc_file_there';
  end if;
  if split_part(coalesce(p_path, ''), '/', 1) !~ '^w[0-9]+$' or nullif(btrim(coalesce(p_name, '')), '') is null then
    raise exception 'pc_file_path';
  end if;
  update public.pc_receipts set storage_path = p_path, file_name = btrim(p_name), updated_at = now(), updated_by = auth.uid() where id = p_id;
  if r.kind <> 'invoice' then
    update public.pc_steps s set file_name = btrim(p_name)
     where s.file_name is null
       and s.id in (select a.step_id from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id where rl.receipt_id = p_id);
  end if;
  return true;
end;
$function$;

-- Set right after: a part taken as new goods was already counted (proof
-- true: the count goes back by it), or the other way round (false).
create or replace function public.pc_receipt_proof(p_alloc bigint, p_proof boolean)
returns boolean language plpgsql security definer set search_path to '' as $function$
declare
  a public.pc_receipt_allocs;
  r record;
  l public.pc_lines;
begin
  if not public.pc_can_receive() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into a from public.pc_receipt_allocs where id = p_alloc for update;
  select x.receipt_no, x.kind, x.file_name, rl.back into r from public.pc_receipt_lines rl join public.pc_receipts x on x.id = rl.receipt_id where rl.id = a.receipt_line_id;
  if a.id is null or r.kind <> 'delivery' or r.back then
    raise exception 'pc_receipt_alloc_unknown';
  end if;
  if a.proof = p_proof then
    return true;
  end if;
  select * into l from public.pc_lines where id = a.line_id for update;
  if p_proof then
    if r.file_name is null or coalesce((select u.unproved from public.pc_unproved_lines(null, a.case_id) u where u.line_id = a.line_id), 0) < a.qty then
      raise exception 'pc_proof_room';
    end if;
    if coalesce(l.delivered_qty, 0) - a.qty < coalesce(l.shipped_qty, 0) then
      raise exception 'pc_move_shipped';
    end if;
    update public.pc_lines set delivered_qty = coalesce(delivered_qty, 0) - a.qty, updated_at = now() where id = a.line_id;
    insert into public.pc_steps (case_id, kind, note, snapshot)
    values (a.case_id, 'note', '入荷 ' || r.receipt_no || ' の ' || a.qty || ' 個は入力済みの分の明細（数を戻しました）',
            jsonb_build_array(jsonb_build_object('line_id', a.line_id, 'delivered_qty', -a.qty)));
  else
    perform public.pc_step_record(jsonb_build_object('case_id', a.case_id, 'kind', 'delivery', 'late', true,
      'note', '入荷 ' || r.receipt_no || ' の ' || a.qty || ' 個を新しい納品として数えました',
      'lines', jsonb_build_array(jsonb_build_object('line_id', a.line_id, 'delivered_qty', a.qty))));
  end if;
  update public.pc_receipt_allocs set proof = p_proof, sure = true, basis = 'manual', updated_at = now(), updated_by = auth.uid() where id = a.id;
  return true;
end;
$function$;

revoke execute on function public.pc_needs() from public, anon;
revoke execute on function public.pc_need_lines(text[]) from public, anon;
revoke execute on function public.pc_need_act(jsonb) from public, anon;
revoke execute on function public.pc_receipt_file(bigint, text, text) from public, anon;
revoke execute on function public.pc_receipt_proof(bigint, boolean) from public, anon;
grant execute on function public.pc_needs() to authenticated;
grant execute on function public.pc_need_lines(text[]) to authenticated;
grant execute on function public.pc_need_act(jsonb) to authenticated;
grant execute on function public.pc_receipt_file(bigint, text, text) to authenticated;
grant execute on function public.pc_receipt_proof(bigint, boolean) to authenticated;

do $do$
declare
  v_def text;
  v_fn text;
  r record;
begin
  for r in select * from (values
    -- Which part of a row is for goods already counted. p.count: 'auto' (by
    -- the paper's own day), 'new', 'proof'. Not said: 'new', as an app
    -- that does not know of proofs would count them.
    (1, 'pc_receipt_plan(jsonb)', $a$  n integer;
begin$a$, $b$  n integer;
  v_count text := coalesce(nullif(p->>'count', ''), 'new');
  v_day date;
  v_proofs jsonb;
  v_proved jsonb := '{}'::jsonb;
  v_un jsonb := '{}'::jsonb;
  v_n integer;
begin
  if v_kind = 'delivery' and v_count <> 'new' and coalesce((p->>'filed')::boolean, true) then
    select coalesce(jsonb_object_agg(u.line_id::text, jsonb_build_object('n', u.unproved, 'on', u.typed_on)), '{}'::jsonb) into v_un
      from public.pc_unproved_lines(v_sup, null) u where u.unproved > 0;
  end if;$b$),
    (2, 'pc_receipt_plan(jsonb)', $a$    select coalesce(jsonb_agg(x), '[]'::jsonb) into v_cands
      from (select$a$, $b$    -- Goods already counted with no paper: this is their note (0331).
    v_proofs := '[]'::jsonb;
    if v_kind = 'delivery' and not v_back and v_qty > 0 and v_un <> '{}'::jsonb then
      v_day := coalesce(nullif(v_facts->>'slip_on', '')::date,
                        case when coalesce(p->>'doc_date', '') ~ '^\d{4}-\d{2}-\d{2}$' then (p->>'doc_date')::date end);
      v_known := v_key <> '' and exists (select 1 from public.pc_lines l join public.pc_cases k on k.id = l.case_id
                                          where not l.removed and k.removed_at is null
                                            and (v_sup is null or k.supplier_id = v_sup)
                                            and public.pc_code_key(l.product_code) = v_key);
      select count(*) into v_n from public.pc_owed_lines(v_sup, e->>'product_code', v_jan);
      for w in
        select q.*, count(*) over () as many from (
          select l.id as line_id, k.id as case_id, k.case_no, o.id as order_id, o.order_no, coalesce(o.wish_date, k.wish_date) as ordered_on,
                 upper(coalesce(l.class_code, k.class_code, o.class_code)) as class_code, l.confirmed_qty, l.reply_qty, l.delivered_qty, l.unit_price,
                 (v_un->(l.id::text)->>'n')::integer - coalesce((v_proved->>(l.id::text))::integer, 0) as room
            from public.pc_lines l join public.pc_cases k on k.id = l.case_id left join public.pc_orders o on o.id = k.order_id
           where v_un ? (l.id::text)
             and case when v_known then public.pc_code_key(l.product_code) = v_key else v_jan is not null and (l.jan_code = v_jan or l.jan_found = v_jan) end
             and (v_count = 'proof' or case when v_day is not null then v_day <= (v_un->(l.id::text)->>'on')::date else v_n = 0 end)) q
         where q.room > 0
           and (v_oc is null or coalesce(public.pc_case_order_code(q.case_id), v_oc) = v_oc)
           and (v_cls is null or coalesce(q.class_code, v_cls) = v_cls)
           and (v_date is null or q.ordered_on is null or abs(q.ordered_on - v_date) <= 3)
         order by (q.room = v_qty) desc, q.ordered_on nulls last, q.case_id, q.line_id loop
        exit when v_qty <= 0;
        v_take := least(w.room, v_qty);
        v_proofs := v_proofs || jsonb_build_object(
          'line_id', w.line_id, 'case_id', w.case_id, 'case_no', w.case_no, 'order_id', w.order_id, 'order_no', w.order_no,
          'ordered_on', w.ordered_on, 'class_code', w.class_code, 'owed', 0, 'order_code', public.pc_case_order_code(w.case_id),
          'confirmed', coalesce(w.confirmed_qty, w.reply_qty), 'delivered', w.delivered_qty, 'billed', public.pc_line_billed(w.line_id),
          'line_price', w.unit_price, 'qty', v_take, 'detail', 'proof', 'back', false, 'proof', true,
          'basis', case when v_oc is not null or v_cls is not null then 'class_code' when v_date is not null then 'order_date'
                        when w.many = 1 then 'only_one' when w.room = v_qty then 'exact_qty' else 'fifo' end,
          'sure', w.many = 1 or v_oc is not null or v_cls is not null or v_date is not null);
        v_proved := v_proved || jsonb_build_object(w.line_id::text, coalesce((v_proved->>(w.line_id::text))::integer, 0) + v_take);
        v_qty := v_qty - v_take;
      end loop;
      if v_qty = 0 then
        v_out := v_out || jsonb_build_object('key', e->'key', 'back', false, 'allocs', v_proofs, 'over', 0, 'notes', v_notes, 'state', 'ok',
                                             'same_as', v_same, 'flags', to_jsonb(public.pc_row_flags(v_kind, v_sup, e, v_proofs, 0, null)));
        continue;
      end if;
      v_allocs := v_proofs;
    end if;
    select coalesce(jsonb_agg(x), '[]'::jsonb) into v_cands
      from (select$b$),
    -- What only proves adds nothing to what came.
    (3, 'pc_row_flags(text, bigint, jsonb, jsonb, integer, bigint)', $a$sum(public.pc_int(z->>'qty')) as qty$a$,
     $b$sum(case when coalesce((z->>'proof')::boolean, false) then 0 else public.pc_int(z->>'qty') end) as qty$b$),
    (4, 'pc_row_flags(text, bigint, jsonb, jsonb, integer, bigint)', $a$if p_kind = 'delivery' and not v_back then$a$,
     $b$if p_kind = 'delivery' and not v_back and a.put > 0 then$b$),
    (5, 'pc_receipt_save(jsonb)', $a$  v_odd integer;$a$, $b$  v_odd integer;
  v_proof boolean;$b$),
    (6, 'pc_receipt_save(jsonb)', $a$      insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure, detail, promised, before_qty)$a$,
     $b$      v_proof := v_kind = 'delivery' and coalesce((a->>'proof')::boolean, false);
      if v_proof and nullif(p->>'file_name', '') is null then
        raise exception 'pc_proof_room';
      end if;
      insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure, detail, promised, before_qty, proof)$b$),
    (7, 'pc_receipt_save(jsonb)', $a$coalesce(v_line.confirmed_qty, v_line.reply_qty), coalesce(v_line.delivered_qty, 0));$a$,
     $b$coalesce(v_line.confirmed_qty, v_line.reply_qty), coalesce(v_line.delivered_qty, 0), v_proof);$b$),
    (8, 'pc_receipt_save(jsonb)', $a$where rl.receipt_id = v_id and v_kind <> 'invoice' loop$a$,
     $b$where rl.receipt_id = v_id and v_kind <> 'invoice' and not x.proof loop$b$),
    (9, 'pc_receipt_save(jsonb)', $a$                  from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
                 where rl.receipt_id = v_id and x.case_id = v_case)));$a$,
     $b$                  from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
                 where rl.receipt_id = v_id and x.case_id = v_case and not x.proof)));$b$),
    (10, 'pc_receipt_save(jsonb)', $a$     where rl.id = x.receipt_line_id and rl.receipt_id = v_id and x.case_id = v_case;
  end loop;$a$,
     $b$     where rl.id = x.receipt_line_id and rl.receipt_id = v_id and x.case_id = v_case and not x.proof;
  end loop;
  -- The note of goods counted before: said on their order, the count as it was.
  insert into public.pc_steps (case_id, kind, happened_at, file_name, note, snapshot)
  select x.case_id, 'note', (v_on::timestamp at time zone 'Asia/Tokyo'), nullif(p->>'file_name', ''),
         '入荷 ' || v_no || ' の明細で入力済みの ' || sum(x.qty) || ' 個を確認（数は変えていません）',
         jsonb_agg(jsonb_build_object('line_id', x.line_id, 'proved_qty', x.qty))
    from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
   where rl.receipt_id = v_id and x.proof group by x.case_id;
  -- The papers never say more than came: a part proved goods with a paper already.
  if exists (select 1 from (select distinct x.line_id, x.case_id from public.pc_receipt_allocs x
                              join public.pc_receipt_lines rl on rl.id = x.receipt_line_id where rl.receipt_id = v_id and x.proof) q
              cross join lateral public.pc_unproved_lines(null, q.case_id) u
              where u.line_id = q.line_id and u.papers > u.delivered) then
    raise exception 'pc_proof_room';
  end if;$b$),
    -- Moved: a part that only proves changes no count at either end.
    (11, 'pc_receipt_move(jsonb)', $a$    if not v_back and exists (select 1 from public.pc_lines l where l.id = x.line_id$a$,
     $b$    if x.proof then
      if v_new is not null or coalesce((select u.unproved from public.pc_unproved_lines(null, v_to.case_id) u where u.line_id = v_to.id), 0) < v_qty then
        raise exception 'pc_proof_room';
      end if;
      if v_qty < x.qty then
        update public.pc_receipt_allocs set qty = qty - v_qty, updated_at = now(), updated_by = auth.uid() where id = x.id;
        insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure, detail, promised, before_qty, proof)
        values (x.receipt_line_id, v_to.id, v_to.case_id, v_qty, 'manual', true, 'proof', coalesce(v_to.confirmed_qty, v_to.reply_qty), v_to.delivered_qty, true);
      else
        update public.pc_receipt_allocs set line_id = v_to.id, case_id = v_to.case_id, basis = 'manual', sure = true,
               promised = coalesce(v_to.confirmed_qty, v_to.reply_qty), before_qty = v_to.delivered_qty, updated_at = now(), updated_by = auth.uid()
         where id = x.id;
      end if;
      update public.pc_receipt_lines set seen_at = now(), seen_by = auth.uid() where id = v_rl.id;
      return true;
    end if;
    if not v_back and exists (select 1 from public.pc_lines l where l.id = x.line_id$b$),
    (12, 'pc_receipt_get(bigint)', $a$'promised', a.promised, 'before', a.before_qty,$a$, $b$'promised', a.promised, 'before', a.before_qty, 'proof', a.proof,$b$),
    (13, 'pc_receipts_list(jsonb)', $a$                 'cases', (select count(distinct a.case_id)$a$,
     $b$                 'proved', (select coalesce(sum(a.qty), 0) from public.pc_receipt_allocs a
                              join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
                             where rl.receipt_id = r.id and a.proof),
                 'cases', (select count(distinct a.case_id)$b$),
    -- Goods counted through a paper, and the papers themselves, each no more than came.
    (14, 'pc_integrity()', $a$join public.pc_receipts r on r.id = rl.receipt_id where r.kind = 'delivery' group by 1$a$,
     $b$join public.pc_receipts r on r.id = rl.receipt_id where r.kind = 'delivery' and not a.proof group by 1
    ), pr as (
      select u.line_id, u.papers as n from public.pc_unproved_lines(null, null) u
       where exists (select 1 from public.pc_receipt_allocs a where a.line_id = u.line_id and a.proof)$b$),
    (15, 'pc_integrity()', $a$        from li join al on al.line_id = li.id where al.n > li.delivered$a$,
     $b$        from li join al on al.line_id = li.id where al.n > li.delivered
      union all
      select 'papers', li.case_id, li.case_no, li.order_id, li.label, li.delivered, pr.n
        from li join pr on pr.line_id = li.id where pr.n > li.delivered$b$)
  ) t(no, fn, was, now_is) order by no loop
    v_fn := 'public.' || r.fn;
    v_def := pg_get_functiondef(v_fn::regprocedure);
    if position(r.now_is in v_def) > 0 then
      continue;
    end if;
    if position(r.was in v_def) = 0 then
      raise exception '0331: % has no "%"', r.fn, r.was;
    end if;
    execute replace(v_def, r.was, r.now_is);
  end loop;
end $do$;

do $do$
begin
  if exists (select 1 from cron.job where jobname = 'pc-needs-notify') then
    perform cron.unschedule('pc-needs-notify');
  end if;
  perform cron.schedule('pc-needs-notify', '23 0 * * *', 'select public.pc_needs_notify();');
end $do$;
