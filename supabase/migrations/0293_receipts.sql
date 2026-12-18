-- 0293: 入荷は仕入先ごと — one delivery note for many orders.
--
-- A supplier delivers (and bills) the goods of several orders at once. The
-- papers that come in (納品書; later 請求書) are kept per supplier, not per
-- case: each of their lines is allotted to the lines of the orders it
-- fills (pc_receipt_allocs), and each case's 納品 is what was allotted to
-- it — so the case screens, 未納, the 35 days and FIFO stay as they were.
--
-- Which order a line fills, the surest first: the 識別コード written on it;
-- the 注文日 written on it (the order's first wish date: what the suppliers
-- are told); the only order still owed the product; the one order owed
-- exactly that many (目星); else the oldest order first (目星). The goods
-- are in either way — only which order they count for can be a guess
-- (sure = false), set right later. More than is owed, or a product no
-- order is owed, is left unallotted: 過剰 / 注文外, for a person to look at.
--
-- And ③ is the order (④ merged into it): recording the 最終案 records
-- the ordered quantity and makes the case ordered (confirmed); a ④ (an
-- order confirmation from the supplier) can still be recorded over it.

-- ③ = 正式発注.
do $$
declare
  def text;
  frag text;
begin
  select pg_get_functiondef('public.pc_step_record(jsonb)'::regprocedure) into def;
  frag := $f$update public.pc_lines set reply_qty = v_qty, updated_at = now() where id = v_line;$f$;
  if position(frag in def) = 0 then raise exception 'pc_step_record: reply update not found'; end if;
  def := replace(def, frag, $f$update public.pc_lines set reply_qty = v_qty, confirmed_qty = v_qty, updated_at = now() where id = v_line;$f$);
  frag := $f$when 'reply' then 'replied'$f$;
  if position(frag in def) = 0 then raise exception 'pc_step_record: reply status not found'; end if;
  def := replace(def, frag, $f$when 'reply' then 'confirmed'$f$);
  execute def;
end $$;

-- The papers that came in.
create table if not exists public.pc_receipts (
  id bigint generated always as identity primary key,
  receipt_no text not null default '',
  kind text not null default 'delivery' check (kind in ('delivery', 'invoice')),
  supplier_id bigint,
  supplier_name text,
  warehouse_id bigint,
  doc_no text,
  doc_date date,
  received_on date not null default ((now() at time zone 'Asia/Tokyo')::date),
  file_name text,
  storage_path text,
  note text,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
create index if not exists pc_receipts_supplier on public.pc_receipts (supplier_id, received_on desc);
alter table public.pc_receipts enable row level security;

create or replace function public.pc_receipts_number()
returns trigger language plpgsql set search_path = '' as $$
begin
  if coalesce(new.receipt_no, '') = '' then
    new.receipt_no := 'RC-' || lpad(new.id::text, 6, '0');
  end if;
  return new;
end;
$$;
do $$
begin
  if not exists (select 1 from pg_trigger where tgname = 'pc_receipts_number' and tgrelid = 'public.pc_receipts'::regclass) then
    create trigger pc_receipts_number before insert on public.pc_receipts
      for each row execute function public.pc_receipts_number();
  end if;
end $$;

create table if not exists public.pc_receipt_lines (
  id bigint generated always as identity primary key,
  receipt_id bigint not null references public.pc_receipts (id),
  row_no integer,
  product_code text,
  jan_code text,
  name text,
  maker text,
  qty integer not null check (qty >= 0),
  order_date date,
  class_code text,
  unit_price numeric(14, 2),
  note text
);
create index if not exists pc_receipt_lines_receipt on public.pc_receipt_lines (receipt_id);
alter table public.pc_receipt_lines enable row level security;

-- Which order line a receipt line filled, and how sure: basis class_code /
-- order_date / only_one (sure), exact_qty / fifo (目星), manual (a person).
create table if not exists public.pc_receipt_allocs (
  id bigint generated always as identity primary key,
  receipt_line_id bigint not null references public.pc_receipt_lines (id),
  line_id bigint not null references public.pc_lines (id),
  case_id bigint not null references public.pc_cases (id),
  qty integer not null check (qty > 0),
  basis text not null check (basis in ('class_code', 'order_date', 'only_one', 'exact_qty', 'fifo', 'manual')),
  sure boolean not null default false,
  step_id bigint references public.pc_steps (id),
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_at timestamptz,
  updated_by uuid
);
create index if not exists pc_receipt_allocs_line on public.pc_receipt_allocs (line_id);
create index if not exists pc_receipt_allocs_rline on public.pc_receipt_allocs (receipt_line_id);
alter table public.pc_receipt_allocs enable row level security;

-- The order lines a supplier still owes of a product (code or JAN): each
-- with its order, 注文日 (the first wish), 識別コード and what is owed.
create or replace function public.pc_owed_lines(p_supplier bigint, p_code text, p_jan text)
returns table (line_id bigint, case_id bigint, case_no text, order_id bigint, order_no text, ordered_on date,
               class_code text, line_no integer, owed integer)
language sql stable security definer set search_path = '' as $$
  select l.id, c.id, c.case_no, o.id, o.order_no, coalesce(o.wish_date, c.wish_date),
         upper(coalesce(l.class_code, c.class_code, o.class_code)), l.line_no,
         coalesce(l.confirmed_qty, l.reply_qty, 0) - coalesce(l.delivered_qty, 0)
    from public.pc_lines l
    join public.pc_cases c on c.id = l.case_id
    left join public.pc_orders o on o.id = c.order_id
   where not l.removed and c.status <> 'closed' and c.removed_at is null
     and (o.id is null or (o.closed_at is null and not o.draft))
     and (p_supplier is null or c.supplier_id = p_supplier)
     and ((nullif(public.pc_code_key(p_code), '') is not null and public.pc_code_key(l.product_code) = public.pc_code_key(p_code))
          or (nullif(p_jan, '') is not null and (l.jan_code = p_jan or l.jan_found = p_jan)))
     and coalesce(l.confirmed_qty, l.reply_qty, 0) > coalesce(l.delivered_qty, 0)
   order by coalesce(o.wish_date, c.wish_date) nulls last, c.id, l.line_no
$$;

-- 割り当て案: for the lines of a paper, the order lines each fills.
-- p: {supplier_id, lines: [{key, product_code, jan_code, qty, order_date,
-- class_code}]} → [{key, allocs: [{line_id, case_id, case_no, order_id,
-- order_no, ordered_on, class_code, owed, qty, basis, sure}], over, state:
-- ok / extra (過剰) / unknown (注文外), notes}]. Lines earlier in the
-- paper take first.
create or replace function public.pc_receipt_plan(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_sup bigint := nullif(p->>'supplier_id', '')::bigint;
  v_taken jsonb := '{}'::jsonb;
  v_out jsonb := '[]'::jsonb;
  e jsonb;
  v_qty integer;
  v_left integer;
  v_jan text;
  v_date date;
  v_cls text;
  v_cands jsonb;
  v_pick jsonb;
  v_basis text;
  v_sure boolean;
  v_allocs jsonb;
  v_notes jsonb;
  c jsonb;
  v_owed integer;
  v_take integer;
  n integer;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for e in select value from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) loop
    v_qty := greatest(coalesce(public.pc_int(e->>'qty'), 0), 0);
    v_jan := nullif(regexp_replace(coalesce(e->>'jan_code', ''), '[^0-9]', '', 'g'), '');
    v_date := case when coalesce(e->>'order_date', '') ~ '^\d{4}-\d{2}-\d{2}$' then (e->>'order_date')::date end;
    v_cls := nullif(upper(btrim(coalesce(e->>'class_code', ''))), '');
    v_notes := '[]'::jsonb;
    select coalesce(jsonb_agg(x), '[]'::jsonb) into v_cands
      from (select jsonb_build_object('line_id', o.line_id, 'case_id', o.case_id, 'case_no', o.case_no,
                                      'order_id', o.order_id, 'order_no', o.order_no, 'ordered_on', o.ordered_on,
                                      'class_code', o.class_code,
                                      'owed', o.owed - coalesce((v_taken->>(o.line_id::text))::integer, 0)) as x
              from public.pc_owed_lines(v_sup, e->>'product_code', v_jan) o) q
     where (x->>'owed')::integer > 0;
    n := jsonb_array_length(v_cands);
    v_pick := '[]'::jsonb;
    v_basis := null;
    v_sure := false;
    if n > 0 and v_cls is not null then
      select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_cands) x where x->>'class_code' = v_cls;
      if jsonb_array_length(v_pick) > 0 then
        v_basis := 'class_code';
        v_sure := true;
      else
        v_notes := v_notes || to_jsonb('class_code_unmatched'::text);
      end if;
    end if;
    if v_basis is null and n > 0 and v_date is not null then
      select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_cands) x where (x->>'ordered_on')::date = v_date;
      if jsonb_array_length(v_pick) > 0 then
        v_basis := 'order_date';
        v_sure := true;
      else
        v_notes := v_notes || to_jsonb('order_date_unmatched'::text);
      end if;
    end if;
    if v_basis is null and n = 1 then
      v_pick := v_cands;
      v_basis := 'only_one';
      v_sure := true;
    end if;
    if v_basis is null and n > 1 then
      select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_cands) x where (x->>'owed')::integer = v_qty;
      if jsonb_array_length(v_pick) = 1 then
        v_basis := 'exact_qty';
      else
        v_pick := v_cands;
        v_basis := 'fifo';
      end if;
    end if;
    v_left := v_qty;
    v_allocs := '[]'::jsonb;
    for c in select value from jsonb_array_elements(v_pick) loop
      exit when v_left <= 0;
      v_owed := (c->>'owed')::integer;
      v_take := least(v_owed, v_left);
      continue when v_take <= 0;
      v_allocs := v_allocs || (c || jsonb_build_object('qty', v_take, 'basis', v_basis, 'sure', v_sure));
      v_taken := v_taken || jsonb_build_object(c->>'line_id', coalesce((v_taken->>(c->>'line_id'))::integer, 0) + v_take);
      v_left := v_left - v_take;
    end loop;
    v_out := v_out || jsonb_build_object(
      'key', e->'key', 'allocs', v_allocs, 'over', v_left, 'notes', v_notes,
      'state', case when n = 0 and v_qty > 0 then 'unknown' when v_left > 0 then 'extra' else 'ok' end);
  end loop;
  return v_out;
end;
$$;

-- A paper kept, its lines allotted as decided, and each order's 納品
-- recorded (one 納品 step per case, the paper's number in its note). p:
-- {kind, supplier_id, supplier_name, warehouse_id, doc_no, doc_date,
-- received_on, file_name, storage_path, note, lines: [{row_no,
-- product_code, jan_code, name, maker, qty, order_date, class_code,
-- unit_price, note, allocs: [{line_id, qty, basis, sure}]}]}. Its id.
create or replace function public.pc_receipt_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint;
  v_no text;
  v_rline bigint;
  e jsonb;
  a jsonb;
  v_line public.pc_lines;
  v_qty integer;
  v_basis text;
  v_case bigint;
  v_step bigint;
  v_unsure integer;
  v_on date := case when coalesce(p->>'received_on', '') ~ '^\d{4}-\d{2}-\d{2}$' then (p->>'received_on')::date
                    else (now() at time zone 'Asia/Tokyo')::date end;
begin
  if not public.pc_can_receive() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  insert into public.pc_receipts (kind, supplier_id, supplier_name, warehouse_id, doc_no, doc_date, received_on,
                                  file_name, storage_path, note)
  values (case when p->>'kind' = 'invoice' then 'invoice' else 'delivery' end,
          nullif(p->>'supplier_id', '')::bigint, nullif(btrim(coalesce(p->>'supplier_name', '')), ''),
          nullif(p->>'warehouse_id', '')::bigint, nullif(btrim(coalesce(p->>'doc_no', '')), ''),
          case when coalesce(p->>'doc_date', '') ~ '^\d{4}-\d{2}-\d{2}$' then (p->>'doc_date')::date end,
          v_on, nullif(p->>'file_name', ''), nullif(p->>'storage_path', ''), nullif(btrim(coalesce(p->>'note', '')), ''))
  returning id, receipt_no into v_id, v_no;
  for e in select value from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) limit 1000 loop
    insert into public.pc_receipt_lines (receipt_id, row_no, product_code, jan_code, name, maker, qty, order_date, class_code,
                                         unit_price, note)
    values (v_id, public.pc_int(e->>'row_no'), nullif(btrim(coalesce(e->>'product_code', '')), ''),
            nullif(regexp_replace(coalesce(e->>'jan_code', ''), '[^0-9]', '', 'g'), ''),
            nullif(btrim(coalesce(e->>'name', '')), ''), nullif(btrim(coalesce(e->>'maker', '')), ''),
            greatest(coalesce(public.pc_int(e->>'qty'), 0), 0),
            case when coalesce(e->>'order_date', '') ~ '^\d{4}-\d{2}-\d{2}$' then (e->>'order_date')::date end,
            nullif(upper(btrim(coalesce(e->>'class_code', ''))), ''), public.pc_num(e->>'unit_price'),
            nullif(btrim(coalesce(e->>'note', '')), ''))
    returning id into v_rline;
    for a in select value from jsonb_array_elements(coalesce(e->'allocs', '[]'::jsonb)) loop
      v_qty := coalesce(public.pc_int(a->>'qty'), 0);
      continue when v_qty <= 0;
      select * into v_line from public.pc_lines where id = nullif(a->>'line_id', '')::bigint;
      if v_line.id is null or v_line.removed then
        raise exception 'pc_receipt_line_unknown';
      end if;
      v_basis := case when a->>'basis' in ('class_code', 'order_date', 'only_one', 'exact_qty', 'fifo', 'manual')
                      then a->>'basis' else 'manual' end;
      insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure)
      values (v_rline, v_line.id, v_line.case_id, v_qty, v_basis,
              coalesce((a->>'sure')::boolean, v_basis in ('class_code', 'order_date', 'only_one', 'manual')));
    end loop;
  end loop;
  -- Each order's 納品, as one step.
  for v_case in select distinct x.case_id from public.pc_receipt_allocs x
                  join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
                 where rl.receipt_id = v_id loop
    select coalesce(sum(x.qty) filter (where not x.sure), 0) into v_unsure
      from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
     where rl.receipt_id = v_id and x.case_id = v_case;
    v_step := public.pc_step_record(jsonb_build_object(
      'case_id', v_case, 'kind', 'delivery',
      'happened_at', (v_on::timestamp at time zone 'Asia/Tokyo'),
      'file_name', p->>'file_name',
      'note', '入荷 ' || v_no || case when v_unsure > 0 then '（目星 ' || v_unsure || ' 個）' else '' end,
      'lines', (select jsonb_agg(jsonb_build_object('line_id', x.line_id, 'delivered_qty', x.qty))
                  from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
                 where rl.receipt_id = v_id and x.case_id = v_case)));
    update public.pc_receipt_allocs x set step_id = v_step
      from public.pc_receipt_lines rl
     where rl.id = x.receipt_line_id and rl.receipt_id = v_id and x.case_id = v_case;
  end loop;
  return v_id;
end;
$$;

-- A guess set right: an allotment confirmed as it is (sure), moved (all
-- or part) to another order's line, or what was left over (過剰・注文外)
-- given to an order line. p: {alloc_id, sure?} | {alloc_id, to_line_id,
-- qty?} | {receipt_line_id, to_line_id, qty}. The 納品 of both orders
-- follows; each change noted on the case.
create or replace function public.pc_receipt_move(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  x public.pc_receipt_allocs;
  v_to public.pc_lines;
  v_rl public.pc_receipt_lines;
  v_no text;
  v_qty integer;
  v_left integer;
  v_step bigint;
begin
  if not public.pc_can_receive() then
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
    if x.id is null then
      raise exception 'pc_receipt_alloc_unknown';
    end if;
    select r.receipt_no into v_no from public.pc_receipts r join public.pc_receipt_lines rl on rl.receipt_id = r.id
     where rl.id = x.receipt_line_id;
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
    -- Taken off where it was.
    update public.pc_lines set delivered_qty = greatest(coalesce(delivered_qty, 0) - v_qty, 0), updated_at = now()
     where id = x.line_id;
    insert into public.pc_steps (case_id, kind, note, snapshot)
    values (x.case_id, 'note', '入荷 ' || v_no || ' の ' || v_qty || ' 個を別の注文へ付け替え',
            jsonb_build_array(jsonb_build_object('line_id', x.line_id, 'delivered_qty', -v_qty)));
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
    select * into v_rl from public.pc_receipt_lines where id = nullif(p->>'receipt_line_id', '')::bigint;
    if v_rl.id is null or v_to.id is null then
      raise exception 'pc_receipt_line_unknown';
    end if;
    select r.receipt_no into v_no from public.pc_receipts r where r.id = v_rl.receipt_id;
    select v_rl.qty - coalesce(sum(a.qty), 0) into v_left from public.pc_receipt_allocs a where a.receipt_line_id = v_rl.id;
    v_qty := least(coalesce(public.pc_int(p->>'qty'), v_left), v_left);
    if v_qty <= 0 then
      raise exception 'pc_receipt_qty';
    end if;
    insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure)
    values (v_rl.id, v_to.id, v_to.case_id, v_qty, 'manual', true);
  end if;
  -- Put on the order it now counts for.
  v_step := public.pc_step_record(jsonb_build_object(
    'case_id', v_to.case_id, 'kind', 'delivery',
    'note', '入荷 ' || v_no || ' から付け替え',
    'lines', jsonb_build_array(jsonb_build_object('line_id', v_to.id, 'delivered_qty', v_qty))));
  return true;
end;
$$;

-- The papers that came in, newest first. p: {supplier_id?, limit?}.
create or replace function public.pc_receipts_list(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by (x->>'received_on') desc, (x->>'id')::bigint desc)
      from (
        select to_jsonb(r) || jsonb_build_object(
                 'lines', (select count(*) from public.pc_receipt_lines rl where rl.receipt_id = r.id),
                 'qty', (select coalesce(sum(rl.qty), 0) from public.pc_receipt_lines rl where rl.receipt_id = r.id),
                 'unsure', (select coalesce(sum(a.qty), 0) from public.pc_receipt_allocs a
                              join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
                             where rl.receipt_id = r.id and not a.sure),
                 'over', (select coalesce(sum(rl.qty - coalesce((select sum(a.qty) from public.pc_receipt_allocs a
                                                                   where a.receipt_line_id = rl.id), 0)), 0)
                            from public.pc_receipt_lines rl where rl.receipt_id = r.id),
                 'cases', (select count(distinct a.case_id) from public.pc_receipt_allocs a
                             join public.pc_receipt_lines rl on rl.id = a.receipt_line_id where rl.receipt_id = r.id)) as x
          from public.pc_receipts r
         where nullif(p->>'supplier_id', '') is null or r.supplier_id = (p->>'supplier_id')::bigint
         order by r.received_on desc, r.id desc
         limit greatest(1, least(coalesce(public.pc_int(p->>'limit'), 100), 500))
      ) q), '[]'::jsonb);
end;
$$;

-- One paper: its lines, each with where it went and, for each order line,
-- the order's numbers side by side (要望・返信・最終案・正式発注・納品済み).
create or replace function public.pc_receipt_get(p_id bigint)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v jsonb;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  select to_jsonb(r) || jsonb_build_object('lines', coalesce((
           select jsonb_agg(to_jsonb(rl) || jsonb_build_object(
                    'over', rl.qty - coalesce((select sum(a.qty) from public.pc_receipt_allocs a where a.receipt_line_id = rl.id), 0),
                    'allocs', coalesce((
                      select jsonb_agg(jsonb_build_object(
                               'id', a.id, 'line_id', a.line_id, 'case_id', a.case_id, 'qty', a.qty, 'basis', a.basis, 'sure', a.sure,
                               'case_no', c.case_no, 'order_id', o.id, 'order_no', o.order_no,
                               'ordered_on', coalesce(o.wish_date, c.wish_date),
                               'class_code', upper(coalesce(l.class_code, c.class_code, o.class_code)),
                               'wished', l.wished_qty, 'available', l.available_qty, 'reply', l.reply_qty,
                               'confirmed', l.confirmed_qty, 'delivered', l.delivered_qty, 'cancelled', l.cancelled_qty)
                             order by a.id)
                        from public.pc_receipt_allocs a
                        join public.pc_lines l on l.id = a.line_id
                        join public.pc_cases c on c.id = a.case_id
                        left join public.pc_orders o on o.id = c.order_id
                       where a.receipt_line_id = rl.id), '[]'::jsonb))
                  order by rl.row_no nulls last, rl.id)
             from public.pc_receipt_lines rl where rl.receipt_id = r.id), '[]'::jsonb))
    into v
    from public.pc_receipts r where r.id = p_id;
  return v;
end;
$$;

-- On a case's lines: how much of what came is only a guess (目星).
do $$
declare
  def text;
  frag text := $f$'stock_qty', coalesce(l.delivered_qty, 0) - l.shipped_qty,$f$;
begin
  select pg_get_functiondef('public.pc_line_json(public.pc_lines)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_line_json: stock_qty not found'; end if;
  execute replace(def, frag, frag || $f$
    'unsure_qty', coalesce((select sum(a.qty) from public.pc_receipt_allocs a where a.line_id = l.id and not a.sure), 0),$f$);
end $$;

grant execute on function public.pc_receipt_plan(jsonb) to authenticated, service_role;
grant execute on function public.pc_receipt_save(jsonb) to authenticated, service_role;
grant execute on function public.pc_receipt_move(jsonb) to authenticated, service_role;
grant execute on function public.pc_receipts_list(jsonb) to authenticated, service_role;
grant execute on function public.pc_receipt_get(bigint) to authenticated, service_role;
revoke execute on function public.pc_receipt_plan(jsonb) from public, anon;
revoke execute on function public.pc_receipt_save(jsonb) from public, anon;
revoke execute on function public.pc_receipt_move(jsonb) from public, anon;
revoke execute on function public.pc_receipts_list(jsonb) from public, anon;
revoke execute on function public.pc_receipt_get(bigint) from public, anon;
revoke execute on function public.pc_owed_lines(bigint, text, text) from public, anon, authenticated;
