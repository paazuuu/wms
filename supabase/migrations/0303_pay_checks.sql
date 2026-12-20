-- 0303: 二重払いの検査 — every bill checked as it comes in (and as it is
-- paid), so that a payment made twice, or about to be, is seen early and its
-- 資料 can be made at once.
--
-- pc_pay_checks(p) gives what pc_double_pays (0298) finds — a 繰越 that
-- carries a bill already paid (kind 'carry') — and three more kinds:
--   same_bill     the same bill registered twice (the same 請求書番号, the
--                 same file, or the same amount on the same day): paying
--                 both pays it twice;
--   over_paid     a bill paid more than it asks (less what of its 繰越 was
--                 already paid);
--   supplier_says a supplier's paper says it was paid too much (a minus
--                 bill, a minus 繰越, 御入金額 over 前月御請求額) with no
--                 other finding to explain it.
-- Each: kind, state ('warn' not paid yet / 'twice' / 'refunded'), amount,
-- to_pay, refunded, first, second, after (the supplier's later papers), ok.
--
-- A finding a person has looked at and found right (e.g. two bills that do
-- have the same amount and day) can be set aside (pc_pay_check_ok); it is
-- not shown again unless asked (with_ok).

create table if not exists public.pc_pay_check_oks (
  id bigint generated always as identity primary key,
  kind text not null,
  first_id bigint not null,
  second_id bigint not null,
  note text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  unique (kind, first_id, second_id)
);
comment on table public.pc_pay_check_oks is '二重払いの検査で「問題なし」とした見つかり（0303）。';
alter table public.pc_pay_check_oks enable row level security;
revoke all on public.pc_pay_check_oks from public, anon, authenticated;

-- The supplier's papers from [p_from] on that show money given back or paid
-- too much (but [p_except]): {after: [brief + role], back: what was given back}.
create or replace function public.pc_bill_backs(p_supplier bigint, p_from date, p_except bigint[])
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'after', coalesce(jsonb_agg(public.pc_bill_brief(a.id) || jsonb_build_object(
                 'role', case when coalesce(a.received, 0) < 0
                                or (a.received is null and a.prev_amount < 0 and coalesce(a.amount, 0) >= 0)
                              then 'refund' else 'over' end)
               order by coalesce(a.doc_date, a.received_on), a.id), '[]'::jsonb),
    'back', coalesce(sum(case when a.received < 0 then -a.received
                              when a.received is null and a.prev_amount < 0 and coalesce(a.amount, 0) >= 0 then -a.prev_amount
                              else 0 end), 0))
    from (select a.* from public.pc_receipts a
           where a.kind = 'invoice' and a.supplier_id = p_supplier and not (a.id = any (coalesce(p_except, '{}')))
             and coalesce(a.doc_date, a.received_on) >= p_from
             and (a.amount < 0 or a.received < 0 or a.prev_amount < 0 or a.carry_over < 0)
           order by coalesce(a.doc_date, a.received_on), a.id
           limit 6) a
$$;

create or replace function public.pc_pay_checks(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_sup bigint := nullif(p->>'supplier_id', '')::bigint;
  v_bill bigint := nullif(p->>'bill_id', '')::bigint;
  v_with_ok boolean := coalesce((p->>'with_ok')::boolean, false);
  v_found jsonb := '[]'::jsonb;
  v_out jsonb := '[]'::jsonb;
  v_seen bigint[] := '{}';
  v_seconds bigint[] := '{}';
  e jsonb;
  r record;
  v_backs jsonb;
  v_amount numeric;
  v_back numeric;
  v_state text;
  v_ids bigint[];
  v_topay numeric;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;

  -- 繰越 that carries a bill already paid (0298), for all bills: what they
  -- touch is not found again below.
  for e in select x from jsonb_array_elements(public.pc_double_pays(jsonb_build_object('supplier_id', v_sup))) x loop
    v_found := v_found || jsonb_build_array(e || jsonb_build_object('kind', 'carry'));
  end loop;

  -- The same bill registered twice.
  for r in select a.id as a_id, b.id as b_id, a.supplier_id, a.supplier_name,
                  a.paid_on as a_paid_on, b.paid_on as b_paid_on,
                  coalesce(a.paid_amount, 0) as a_paid, coalesce(b.paid_amount, 0) as b_paid, b.amount as b_amount
             from public.pc_receipts a
             join public.pc_receipts b on b.kind = 'invoice' and b.supplier_id = a.supplier_id and b.id > a.id
            where a.kind = 'invoice' and a.supplier_id is not null and coalesce(a.amount, 0) > 0.5
              and (v_sup is null or a.supplier_id = v_sup)
              and ((nullif(btrim(a.doc_no), '') is not null and btrim(a.doc_no) = btrim(b.doc_no))
                   or (nullif(btrim(a.file_name), '') is not null and a.file_name = b.file_name)
                   or (a.amount = b.amount and a.doc_date is not null and a.doc_date = b.doc_date))
            order by a.id, b.id
            limit 200 loop
    if r.a_paid_on is not null and r.b_paid_on is not null then
      v_amount := least(r.a_paid, r.b_paid);
      v_backs := public.pc_bill_backs(r.supplier_id, greatest(r.a_paid_on, r.b_paid_on), array[r.a_id, r.b_id]);
      v_back := (v_backs->>'back')::numeric;
      v_state := case when v_back >= v_amount - 0.5 then 'refunded' else 'twice' end;
      v_topay := 0;
    else
      v_amount := coalesce(r.b_amount, 0);
      v_backs := jsonb_build_object('after', '[]'::jsonb, 'back', 0);
      v_back := 0;
      v_state := 'warn';
      v_topay := 0;
    end if;
    v_found := v_found || jsonb_build_array(jsonb_build_object(
      'kind', 'same_bill', 'state', v_state, 'supplier_id', r.supplier_id, 'supplier_name', r.supplier_name,
      'amount', v_amount, 'to_pay', v_topay, 'refunded', least(v_back, v_amount),
      'first', public.pc_bill_brief(r.a_id), 'second', public.pc_bill_brief(r.b_id), 'after', v_backs->'after'));
  end loop;

  select coalesce(array_agg(distinct x), '{}') into v_seconds
    from (select (e2->'second'->>'id')::bigint x from jsonb_array_elements(v_found) e2
          union all select (e2->'first'->>'id')::bigint from jsonb_array_elements(v_found) e2
           where e2->>'kind' = 'same_bill') s;

  -- A bill paid more than it asks.
  for r in select b.id, b.supplier_id, b.supplier_name, b.paid_on, b.paid_amount,
                  b.amount - public.pc_bill_carry_paid(b.id) as due
             from public.pc_receipts b
            where b.kind = 'invoice' and b.supplier_id is not null and b.paid_on is not null
              and b.paid_amount is not null and coalesce(b.amount, 0) > 0.5
              and (v_sup is null or b.supplier_id = v_sup)
              and not (b.id = any (v_seconds))
            order by b.id
            limit 500 loop
    continue when r.paid_amount <= r.due + 0.5;
    v_amount := r.paid_amount - r.due;
    v_backs := public.pc_bill_backs(r.supplier_id, r.paid_on, array[r.id]);
    v_back := (v_backs->>'back')::numeric;
    v_found := v_found || jsonb_build_array(jsonb_build_object(
      'kind', 'over_paid', 'state', case when v_back >= v_amount - 0.5 then 'refunded' else 'twice' end,
      'supplier_id', r.supplier_id, 'supplier_name', r.supplier_name,
      'amount', v_amount, 'to_pay', r.due, 'refunded', least(v_back, v_amount),
      'first', public.pc_bill_brief(r.id), 'second', public.pc_bill_brief(r.id), 'after', v_backs->'after'));
  end loop;

  -- What the findings so far touch.
  select coalesce(array_agg(distinct x), '{}') into v_seen
    from (select (e2->'first'->>'id')::bigint x from jsonb_array_elements(v_found) e2
          union all select (e2->'second'->>'id')::bigint from jsonb_array_elements(v_found) e2
          union all select (a->>'id')::bigint from jsonb_array_elements(v_found) e2, jsonb_array_elements(e2->'after') a) s;

  -- A supplier's paper that says it was paid too much, nothing else explaining it.
  for r in select s.id, s.supplier_id, s.supplier_name, coalesce(s.doc_date, s.received_on) as day,
                  greatest(coalesce(-s.amount, 0), coalesce(-s.carry_over, 0),
                           case when s.received is not null and s.prev_amount is not null and s.received > 0
                                then s.received - s.prev_amount else 0 end) as over
             from public.pc_receipts s
            where s.kind = 'invoice' and s.supplier_id is not null
              and (v_sup is null or s.supplier_id = v_sup)
              and not (s.id = any (v_seen))
              and (s.amount < -0.5 or s.carry_over < -0.5
                   or (s.received is not null and s.prev_amount is not null and s.received > 0 and s.received > s.prev_amount + 0.5))
            order by s.id
            limit 200 loop
    continue when r.over <= 0.5 or r.id = any (v_seen);
    v_backs := public.pc_bill_backs(r.supplier_id, r.day, array[r.id]);
    v_backs := jsonb_build_object(
      'after', coalesce((select jsonb_agg(a) from jsonb_array_elements(v_backs->'after') a where a->>'role' = 'refund'), '[]'::jsonb),
      'back', v_backs->'back');
    v_back := (v_backs->>'back')::numeric;
    v_seen := v_seen || r.id || coalesce((select array_agg((a->>'id')::bigint) from jsonb_array_elements(v_backs->'after') a), '{}');
    v_found := v_found || jsonb_build_array(jsonb_build_object(
      'kind', 'supplier_says', 'state', case when v_back >= r.over - 0.5 then 'refunded' else 'twice' end,
      'supplier_id', r.supplier_id, 'supplier_name', r.supplier_name,
      'amount', r.over, 'to_pay', null, 'refunded', least(v_back, r.over),
      'first', public.pc_bill_brief(r.id), 'second', public.pc_bill_brief(r.id), 'after', v_backs->'after'));
  end loop;

  -- Those of the bill asked about; each with whether it was set aside.
  for e in select x from jsonb_array_elements(v_found) x loop
    v_ids := array[(e->'first'->>'id')::bigint, (e->'second'->>'id')::bigint]
             || coalesce((select array_agg((a->>'id')::bigint) from jsonb_array_elements(e->'after') a), '{}');
    continue when v_bill is not null and not (v_bill = any (v_ids));
    e := e || jsonb_build_object('ok', exists (
      select 1 from public.pc_pay_check_oks o
       where o.active and o.kind = e->>'kind'
         and o.first_id = (e->'first'->>'id')::bigint and o.second_id = (e->'second'->>'id')::bigint));
    continue when (e->>'ok')::boolean and not v_with_ok;
    v_out := v_out || jsonb_build_array(e);
  end loop;
  return v_out;
end;
$$;

-- A finding set aside as right (ok true) or brought back (ok false).
-- p: {kind, first_id, second_id, ok?, note?}
create or replace function public.pc_pay_check_ok(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_kind text := p->>'kind';
  v_first bigint := nullif(p->>'first_id', '')::bigint;
  v_second bigint := nullif(p->>'second_id', '')::bigint;
  v_ok boolean := coalesce((p->>'ok')::boolean, true);
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_kind not in ('carry', 'same_bill', 'over_paid', 'supplier_says') or v_first is null or v_second is null then
    raise exception 'pc_pay_check_bad';
  end if;
  insert into public.pc_pay_check_oks (kind, first_id, second_id, note, active)
  values (v_kind, v_first, v_second, nullif(btrim(p->>'note'), ''), v_ok)
  on conflict (kind, first_id, second_id)
  do update set active = excluded.active, note = coalesce(excluded.note, public.pc_pay_check_oks.note),
                created_at = now(), created_by = auth.uid();
  return true;
end;
$$;

grant execute on function public.pc_pay_checks(jsonb) to authenticated, service_role;
grant execute on function public.pc_pay_check_ok(jsonb) to authenticated, service_role;
revoke execute on function public.pc_pay_checks(jsonb) from public, anon;
revoke execute on function public.pc_pay_check_ok(jsonb) from public, anon;
revoke execute on function public.pc_bill_backs(bigint, date, bigint[]) from public, anon, authenticated;
