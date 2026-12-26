-- 予定外の入荷 (0330). What was promised (wish, answer, order) is never
-- rewritten by what came; what came is always kept as the paper says it,
-- and where the two part it is said how, so it can be seen and looked at.
--
-- 1. A paper's row keeps the row as it was read (raw), and what every
--    supplier writes in its own columns under its own name: 伝票NO, its day,
--    単位, 入数, 金額. Each part put on an order keeps what was promised and
--    what had come at that time.
-- 2. flags: how a row differs from what was planned; seen_*: who looked.
-- 3. Goods for a line said to be out (欠品), for a closed order, or before
--    any answer go to that line as a guess. The same slip on a second paper
--    is kept but not counted twice.
-- 4. A row is the product its 品番 says; its JAN only where no order knows
--    the 品番 (a file whose JAN column slipped by a row filled other goods).
-- 5. pc_integrity: the counts set against the records they come from.

alter table public.pc_receipt_lines
  add column if not exists raw jsonb,
  add column if not exists slip_no text,
  add column if not exists slip_on date,
  add column if not exists unit text,
  add column if not exists pack_qty integer,
  add column if not exists amount numeric,
  add column if not exists flags text[] not null default '{}',
  add column if not exists left_out boolean not null default false,
  add column if not exists seen_at timestamptz,
  add column if not exists seen_by uuid,
  add column if not exists seen_note text;
alter table public.pc_receipt_allocs
  add column if not exists promised integer,
  add column if not exists before_qty integer;
create index if not exists pc_receipt_lines_slip on public.pc_receipt_lines (slip_no) where slip_no is not null;

comment on column public.pc_receipt_lines.raw is 'The row as read from the file, before anyone changed it (0330)';
comment on column public.pc_receipt_lines.left_out is 'Kept but put on no order: the same slip came on an earlier paper (0330)';
comment on column public.pc_receipt_allocs.promised is 'What the order line was to bring when this was recorded; null: no answer yet (0330)';

-- What a supplier's own columns say, under one name.
create or replace function public.pc_row_facts(p_extra jsonb)
returns jsonb language sql immutable set search_path to '' as $function$
  with x as (
    select upper(regexp_replace(normalize(e.key, NFKC), '[\s.:]', '', 'g')) as k, btrim(e.value) as v
      from jsonb_each_text(case when jsonb_typeof(p_extra) = 'object' then p_extra else '{}'::jsonb end) e
     where btrim(coalesce(e.value, '')) <> ''
  ), d as (
    select k, regexp_replace(v, '[^0-9]', '', 'g') as v from x
     where k in ('売上日', '出荷日', '納品日', '伝票日付') and v ~ '^\d{4}[-/.年]?\d{1,2}[-/.月]?\d{1,2}'
  )
  select jsonb_strip_nulls(jsonb_build_object(
    'slip_no', (select v from x where k in ('伝票NO', '伝票番号', '納品書NO', '納品書番号', '売上NO', '売上番号')
                 order by case when k like '伝票%' then 0 when k like '納品書%' then 1 else 2 end, k limit 1),
    'slip_on', (select substr(v, 1, 4) || '-' || substr(v, 5, 2) || '-' || substr(v, 7, 2) from d
                 where v ~ '^20\d\d(0[1-9]|1[0-2])(0[1-9]|1\d|2[0-8])$' order by case k when '売上日' then 0 else 1 end, k limit 1),
    'unit', (select left(v, 20) from x where k = '単位' limit 1),
    'pack_qty', (select public.pc_int(v) from x where k in ('入数', '入り数') and v ~ '^[0-9,]{1,9}$' limit 1),
    'amount', (select replace(v, ',', '')::numeric from x where k in ('金額', '売上金額') and v ~ '^-?[0-9,]{1,12}(\.[0-9]+)?$' limit 1)))
$function$;
revoke execute on function public.pc_row_facts(jsonb) from public, anon, authenticated;

-- An earlier paper that already has this row of this slip.
create or replace function public.pc_same_slip(p_kind text, p_supplier bigint, p_slip text, p_code text, p_jan text,
                                               p_qty integer, p_back boolean, p_except bigint)
returns text language sql stable security definer set search_path to '' as $function$
  select r.receipt_no
    from public.pc_receipt_lines rl join public.pc_receipts r on r.id = rl.receipt_id
   where p_slip is not null and rl.slip_no = p_slip and r.kind = p_kind
     and r.supplier_id is not distinct from p_supplier
     and rl.qty = p_qty and rl.back = p_back and not rl.left_out
     and (p_except is null or r.id <> p_except)
     and case when public.pc_code_key(p_code) <> '' and public.pc_code_key(rl.product_code) <> ''
              then public.pc_code_key(p_code) = public.pc_code_key(rl.product_code)
              else p_jan is not null and rl.jan_code = p_jan end
   order by r.id limit 1
$function$;
revoke execute on function public.pc_same_slip(text, bigint, text, text, text, integer, boolean, bigint) from public, anon, authenticated;

-- Lines of a product that wait for nothing (or for less) but were wished
-- for: out of stock when asked, short, not answered yet, called off, or
-- their order closed. Newest order first, of the last 180 days.
create or replace function public.pc_late_lines(p_supplier bigint, p_code text, p_jan text)
returns table (line_id bigint, case_id bigint, case_no text, order_id bigint, order_no text, ordered_on date, class_code text,
               line_no integer, room integer, why text)
language sql stable security definer set search_path to '' as $function$
  select q.id, q.cid, q.case_no, q.oid, q.order_no, q.ordered_on, q.class_code, q.line_no,
         (greatest(q.wished, q.promised) - greatest(q.delivered, case when q.closed then 0 else q.promised end))::integer,
         case when q.closed then 'late_closed'
              when q.said is null then 'late_early'
              when q.cancelled > 0 then 'late_cancelled'
              else 'late_short' end
    from (select l.id, c.id as cid, c.case_no, o.id as oid, o.order_no, coalesce(o.wish_date, c.wish_date) as ordered_on,
                 upper(coalesce(l.class_code, c.class_code, o.class_code)) as class_code, l.line_no,
                 coalesce(l.wished_qty, 0) as wished, coalesce(l.confirmed_qty, l.reply_qty) as said,
                 coalesce(l.confirmed_qty, l.reply_qty, 0) as promised, coalesce(l.delivered_qty, 0) as delivered,
                 coalesce(l.cancelled_qty, 0) as cancelled,
                 (c.status = 'closed' or o.closed_at is not null) as closed
            from public.pc_lines l
            join public.pc_cases c on c.id = l.case_id
            left join public.pc_orders o on o.id = c.order_id
           where not l.removed and c.removed_at is null and (o.id is null or not o.draft)
             and (p_supplier is null or c.supplier_id = p_supplier)
             and coalesce(o.wish_date, c.wish_date) >= (now() at time zone 'Asia/Tokyo')::date - 180
             and ((public.pc_code_key(p_code) <> '' and public.pc_code_key(l.product_code) = public.pc_code_key(p_code))
                  or (nullif(p_jan, '') is not null and (l.jan_code = p_jan or l.jan_found = p_jan)))) q
   where greatest(q.wished, q.promised) > greatest(q.delivered, case when q.closed then 0 else q.promised end)
   order by q.ordered_on desc nulls last, q.cid desc, q.line_no
$function$;
revoke execute on function public.pc_late_lines(bigint, text, text) from public, anon, authenticated;

-- How a row differs from what was planned. [p_allocs]: line_id and qty.
create or replace function public.pc_row_flags(p_kind text, p_supplier bigint, e jsonb, p_allocs jsonb, p_over integer, p_except bigint)
returns text[] language plpgsql stable security definer set search_path to '' as $function$
declare
  v_qty integer := coalesce(public.pc_int(e->>'qty'), 0);
  v_n integer := abs(coalesce(public.pc_int(e->>'qty'), 0));
  v_back boolean := coalesce(public.pc_int(e->>'qty'), 0) < 0;
  v_price numeric := public.pc_num(e->>'unit_price');
  v_jan text := nullif(regexp_replace(coalesce(e->>'jan_code', ''), '[^0-9]', '', 'g'), '');
  v_facts jsonb := public.pc_row_facts(e->'extra');
  v_read integer := public.pc_int(coalesce(e->'raw'->>'delivered_qty', e->'raw'->>'confirmed_qty', e->'raw'->>'wished_qty'));
  f text[] := '{}';
  a record;
begin
  if v_back then f := f || 'return'::text; end if;
  if v_n = 0 then f := f || 'zero'::text; end if;
  if jsonb_typeof(e->'raw') = 'object' and v_read is not null and v_read <> v_qty then f := f || 'edited'::text; end if;
  if v_price = 0 then f := f || 'free'::text; end if;
  if v_n > 0 and v_price is not null and v_facts ? 'amount'
     and abs(v_n * v_price - abs((v_facts->>'amount')::numeric)) >= 1 then
    f := f || 'amount'::text;
  end if;
  if v_n > 0 and public.pc_same_slip(p_kind, p_supplier, v_facts->>'slip_no', e->>'product_code', v_jan, v_n, v_back, p_except) is not null then
    f := f || 'same_slip'::text;
  end if;
  for a in select l.*, x.qty as put, (c.status = 'closed' or o.closed_at is not null) as shut
             from (select (z->>'line_id')::bigint as line_id, sum(public.pc_int(z->>'qty')) as qty
                     from jsonb_array_elements(coalesce(p_allocs, '[]'::jsonb)) z group by 1) x
             join public.pc_lines l on l.id = x.line_id
             join public.pc_cases c on c.id = l.case_id
             left join public.pc_orders o on o.id = c.order_id loop
    if p_kind = 'delivery' and not v_back then
      if a.shut then f := f || 'closed'::text; end if;
      if coalesce(a.confirmed_qty, a.reply_qty) is null then
        f := f || 'early'::text;
      elsif coalesce(a.confirmed_qty, a.reply_qty) = 0 then
        f := f || case when coalesce(a.cancelled_qty, 0) > 0 then 'cancelled'::text else 'was_none'::text end;
      elsif coalesce(a.delivered_qty, 0) + a.put > coalesce(a.confirmed_qty, a.reply_qty) then
        f := f || 'over_promise'::text;
      end if;
    end if;
    if v_price is not null and v_price <> 0 and a.unit_price is not null and a.unit_price <> v_price then f := f || 'price'::text; end if;
    if v_jan is not null and a.jan_code is not null and a.jan_code <> v_jan and coalesce(a.jan_found, '') <> v_jan then
      f := f || 'jan'::text;
    end if;
    if public.pc_code_key(e->>'product_code') <> '' and public.pc_code_key(a.product_code) <> ''
       and public.pc_code_key(a.product_code) <> public.pc_code_key(e->>'product_code') then
      f := f || 'code'::text;
    end if;
  end loop;
  if p_over > 0 and not (p_kind = 'delivery' and 'same_slip' = any(f)) then
    f := f || case when exists (select 1 from public.pc_lines l join public.pc_cases c on c.id = l.case_id
                                 where not l.removed and c.removed_at is null
                                   and (p_supplier is null or c.supplier_id = p_supplier)
                                   and ((public.pc_code_key(e->>'product_code') <> ''
                                         and public.pc_code_key(l.product_code) = public.pc_code_key(e->>'product_code'))
                                        or (v_jan is not null and (l.jan_code = v_jan or l.jan_found = v_jan))))
                   then 'extra'::text else 'no_order'::text end;
  end if;
  return coalesce((select array_agg(distinct x order by x) from unnest(f) x), '{}');
end;
$function$;
revoke execute on function public.pc_row_flags(text, bigint, jsonb, jsonb, integer, bigint) from public, anon, authenticated;

-- The flags a person has to look at (the others only say what the row is).
create or replace function public.pc_flags_look(p text[])
returns boolean language sql immutable set search_path to '' as $function$
  select coalesce(p, '{}') && array['same_slip', 'jan', 'code', 'amount', 'no_order', 'extra', 'was_none', 'over_promise', 'closed', 'cancelled', 'early', 'price']
$function$;

-- Goods that came can be billed, promised or not.
create or replace function public.pc_billable_lines(p_supplier bigint, p_code text, p_jan text)
returns table (line_id bigint, case_id bigint, case_no text, order_id bigint, order_no text, ordered_on date, class_code text, line_no integer, owed integer)
language sql stable security definer set search_path to '' as $function$
  select q.id, q.cid, q.case_no, q.oid, q.order_no, q.ordered_on, q.class_code, q.line_no, q.ordered - q.billed
    from (select l.id, c.id as cid, c.case_no, o.id as oid, o.order_no, coalesce(o.wish_date, c.wish_date) as ordered_on,
                 upper(coalesce(l.class_code, c.class_code, o.class_code)) as class_code, l.line_no,
                 greatest(coalesce(l.confirmed_qty, l.reply_qty, 0), coalesce(l.delivered_qty, 0)) as ordered,
                 coalesce(l.delivered_qty, 0) as delivered,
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
$function$;

-- A line with no 品番 is not "the same 品番" as another with none.
create or replace function public.pc_line_for(p_case bigint, e jsonb)
returns bigint language sql stable security definer set search_path to '' as $function$
  select coalesce(
    (select l.id from public.pc_lines l
      where l.case_id = p_case and l.id = nullif(e->>'line_id', '')::bigint),
    (select l.id from public.pc_lines l
      where l.case_id = p_case and not l.removed
        and public.pc_code_key(e->>'product_code') <> ''
        and public.pc_code_key(l.product_code) = public.pc_code_key(e->>'product_code')
        and (nullif(btrim(coalesce(e->>'maker', '')), '') is null or l.maker is null
             or replace(l.maker, ' ', '') = replace(btrim(e->>'maker'), ' ', ''))
      order by l.line_no limit 1),
    (select l.id from public.pc_lines l
      where l.case_id = p_case and not l.removed
        and nullif(btrim(coalesce(e->>'jan_code', '')), '') is not null
        and l.jan_code = btrim(e->>'jan_code')
      order by l.line_no limit 1));
$function$;

create or replace function public.pc_receipt_plan(p jsonb)
returns jsonb language plpgsql stable security definer set search_path to '' as $function$
declare
  v_kind text := coalesce(p->>'kind', 'delivery');
  v_sup bigint := nullif(p->>'supplier_id', '')::bigint;
  v_taken jsonb := '{}'::jsonb;
  v_late jsonb := '{}'::jsonb;
  v_out jsonb := '[]'::jsonb;
  e jsonb;
  v_qty integer;
  v_back boolean;
  v_left integer;
  v_jan text;
  v_key text;
  v_date date;
  v_cls text;
  v_oc text;
  v_detail text;
  v_near integer;
  v_cands jsonb;
  v_pick jsonb;
  v_basis text;
  v_sure boolean;
  v_allocs jsonb;
  v_notes jsonb;
  v_known boolean;
  v_same text;
  v_facts jsonb;
  c jsonb;
  w record;
  v_owed integer;
  v_take integer;
  n integer;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for e in select value from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) loop
    v_back := coalesce(public.pc_int(e->>'qty'), 0) < 0;
    v_qty := abs(coalesce(public.pc_int(e->>'qty'), 0));
    v_jan := nullif(regexp_replace(coalesce(e->>'jan_code', ''), '[^0-9]', '', 'g'), '');
    v_key := public.pc_code_key(e->>'product_code');
    v_date := case when coalesce(e->>'order_date', '') ~ '^\d{4}-\d{2}-\d{2}$' then (e->>'order_date')::date end;
    v_cls := nullif(upper(btrim(coalesce(e->>'class_code', ''))), '');
    v_oc := public.pc_order_code_key(e->>'order_code');
    v_notes := '[]'::jsonb;
    v_allocs := '[]'::jsonb;
    -- The same slip on an earlier paper: kept, not counted again (0330).
    v_facts := public.pc_row_facts(e->'extra');
    v_same := case when v_qty > 0 then public.pc_same_slip(v_kind, v_sup, v_facts->>'slip_no', e->>'product_code', v_jan, v_qty, v_back, null) end;
    if v_same is not null and v_kind = 'delivery' and not coalesce((e->>'same_ok')::boolean, false) then
      v_out := v_out || jsonb_build_object('key', e->'key', 'back', v_back, 'allocs', v_allocs, 'over', 0, 'notes', v_notes, 'state', 'same',
                                           'same_as', v_same, 'flags', to_jsonb(public.pc_row_flags(v_kind, v_sup, e, v_allocs, 0, null)));
      continue;
    end if;
    select coalesce(jsonb_agg(x), '[]'::jsonb) into v_cands
      from (select jsonb_build_object('line_id', o.line_id, 'case_id', o.case_id, 'case_no', o.case_no,
                                      'order_id', o.order_id, 'order_no', o.order_no, 'ordered_on', o.ordered_on,
                                      'class_code', o.class_code,
                                      'owed', o.owed - (case when v_back then -1 else 1 end) * coalesce((v_taken->>(o.line_id::text))::integer, 0),
                                      'order_code', public.pc_case_order_code(o.case_id))
                                   || (select jsonb_build_object('confirmed', coalesce(pl.confirmed_qty, pl.reply_qty),
                                                                 'delivered', pl.delivered_qty,
                                                                 'billed', public.pc_line_billed(pl.id),
                                                                 'line_price', pl.unit_price,
                                                                 'by_code', v_key <> '' and public.pc_code_key(pl.product_code) = v_key,
                                                                 'same_code', v_key = '' or public.pc_code_key(pl.product_code) in ('', v_key))
                                         from public.pc_lines pl where pl.id = o.line_id) as x
              from public.pc_paper_lines(case when v_back then 'back:' else '' end || v_kind, v_sup, e->>'product_code', v_jan) o) q
     where (x->>'owed')::integer > 0;
    -- The 品番 says the product; the JAN only where no order knows the 品番
    -- — or where just the JAN's line waits for exactly this many (0330).
    v_known := v_key <> '' and exists (select 1 from public.pc_lines l join public.pc_cases k on k.id = l.case_id
                                        where not l.removed and k.removed_at is null
                                          and (v_sup is null or k.supplier_id = v_sup)
                                          and public.pc_code_key(l.product_code) = v_key);
    if v_known and exists (select 1 from jsonb_array_elements(v_cands) x where not (x->>'by_code')::boolean) then
      if (select count(*) from jsonb_array_elements(v_cands) x where not (x->>'by_code')::boolean and (x->>'owed')::integer = v_qty) = 1
         and not exists (select 1 from jsonb_array_elements(v_cands) x where (x->>'by_code')::boolean and (x->>'owed')::integer = v_qty) then
        select jsonb_agg(x) into v_cands from jsonb_array_elements(v_cands) x where not (x->>'by_code')::boolean and (x->>'owed')::integer = v_qty;
      else
        select coalesce(jsonb_agg(x), '[]'::jsonb) into v_cands from jsonb_array_elements(v_cands) x where (x->>'by_code')::boolean;
      end if;
    end if;
    n := jsonb_array_length(v_cands);
    v_pick := '[]'::jsonb;
    v_basis := null;
    v_detail := null;
    v_sure := false;
    if n > 0 and v_oc is not null then
      select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_cands) x where x->>'order_code' = v_oc;
      if jsonb_array_length(v_pick) > 0 then
        v_basis := 'class_code';
        v_detail := 'order_code';
        v_sure := true;
      else
        v_notes := v_notes || to_jsonb('order_code_unmatched'::text);
      end if;
    end if;
    if v_basis is null and n > 0 and v_cls is not null then
      select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_cands) x where x->>'class_code' = v_cls;
      if jsonb_array_length(v_pick) > 0 then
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
      end if;
    end if;
    if v_basis is null and n > 0 and v_date is not null then
      select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_cands) x where (x->>'ordered_on')::date = v_date;
      if jsonb_array_length(v_pick) > 0 then
        v_basis := 'order_date';
        v_sure := true;
      else
        -- A day or two off (the supplier's day of taking the order in): the nearest within 3 days.
        select min(abs((x->>'ordered_on')::date - v_date)) into v_near
          from jsonb_array_elements(v_cands) x
         where x->>'ordered_on' is not null and abs((x->>'ordered_on')::date - v_date) <= 3;
        if v_near is not null then
          select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_cands) x
           where x->>'ordered_on' is not null and abs((x->>'ordered_on')::date - v_date) = v_near;
          v_basis := 'order_date';
          v_detail := 'near_date';
          v_sure := (select count(distinct x->>'case_id') from jsonb_array_elements(v_cands) x
                      where x->>'ordered_on' is not null and abs((x->>'ordered_on')::date - v_date) <= 3) = 1;
          v_notes := v_notes || to_jsonb(('order_date_near:' || v_near)::text);
        else
          v_notes := v_notes || to_jsonb('order_date_unmatched'::text);
        end if;
      end if;
    end if;
    if v_basis is null and n = 1 then
      v_pick := v_cands;
      v_basis := 'only_one';
      v_sure := not (v_notes ? 'order_date_unmatched');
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
    for c in select value from jsonb_array_elements(v_pick) loop
      exit when v_left <= 0;
      v_owed := (c->>'owed')::integer;
      v_take := least(v_owed, v_left);
      continue when v_take <= 0;
      v_allocs := v_allocs || ((c - 'by_code' - 'same_code') || jsonb_build_object('qty', v_take, 'basis', v_basis, 'sure', v_sure and (c->>'same_code')::boolean,
                                                                     'detail', v_detail, 'back', v_back));
      v_taken := v_taken || jsonb_build_object(c->>'line_id', coalesce((v_taken->>(c->>'line_id'))::integer, 0) + (case when v_back then -v_take else v_take end));
      v_left := v_left - v_take;
    end loop;
    -- More than is waited for: a line that was out, short, not answered yet,
    -- called off or closed, as a guess (0330). What the paper says of the
    -- order must not speak against it.
    if v_left > 0 and not v_back and v_kind = 'delivery' then
      for w in select t.*, l.confirmed_qty, l.reply_qty, l.delivered_qty, l.unit_price
                 from public.pc_late_lines(v_sup, e->>'product_code', v_jan) t join public.pc_lines l on l.id = t.line_id
                where (not v_known or public.pc_code_key(l.product_code) = v_key)
                  and (v_oc is null or coalesce(public.pc_case_order_code(t.case_id), v_oc) = v_oc)
                  and (v_cls is null or coalesce(t.class_code, v_cls) = v_cls)
                  and (v_date is null or t.ordered_on is null or abs(t.ordered_on - v_date) <= 3) loop
        exit when v_left <= 0;
        v_take := least(w.room - coalesce((v_late->>(w.line_id::text))::integer, 0), v_left);
        continue when v_take <= 0;
        v_allocs := v_allocs || jsonb_build_object(
          'line_id', w.line_id, 'case_id', w.case_id, 'case_no', w.case_no, 'order_id', w.order_id, 'order_no', w.order_no,
          'ordered_on', w.ordered_on, 'class_code', w.class_code, 'owed', 0, 'order_code', public.pc_case_order_code(w.case_id),
          'confirmed', coalesce(w.confirmed_qty, w.reply_qty), 'delivered', w.delivered_qty, 'billed', public.pc_line_billed(w.line_id),
          'line_price', w.unit_price, 'qty', v_take, 'basis', 'fifo', 'sure', false, 'detail', w.why, 'back', false);
        v_late := v_late || jsonb_build_object(w.line_id::text, coalesce((v_late->>(w.line_id::text))::integer, 0) + v_take);
        v_left := v_left - v_take;
      end loop;
    end if;
    v_out := v_out || jsonb_build_object(
      'key', e->'key', 'back', v_back, 'allocs', v_allocs, 'over', v_left, 'notes', v_notes, 'same_as', v_same,
      'flags', to_jsonb(public.pc_row_flags(v_kind, v_sup, e, v_allocs, v_left, null)),
      'state', case when v_left > 0 and not v_known and jsonb_array_length(v_allocs) = 0 and n = 0 then 'unknown' when v_left > 0 then 'extra' else 'ok' end);
  end loop;
  return v_out;
end;
$function$;

create or replace function public.pc_receipt_save(p jsonb)
returns bigint language plpgsql security definer set search_path to '' as $function$
declare
  v_id bigint;
  v_no text;
  v_kind text := case when p->>'kind' = 'invoice' then 'invoice' else 'delivery' end;
  v_sup bigint := nullif(p->>'supplier_id', '')::bigint;
  v_rline bigint;
  e jsonb;
  a jsonb;
  v_facts jsonb;
  v_flags text[];
  v_put integer;
  v_line public.pc_lines;
  v_qty integer;
  v_basis text;
  v_case bigint;
  v_step bigint;
  v_unsure integer;
  v_odd integer;
  v_on date := case when coalesce(p->>'received_on', '') ~ '^\d{4}-\d{2}-\d{2}$' then (p->>'received_on')::date
                    else (now() at time zone 'Asia/Tokyo')::date end;
begin
  if not public.pc_can_receive() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  insert into public.pc_receipts (kind, supplier_id, supplier_name, warehouse_id, doc_no, doc_date, received_on,
                                  file_name, storage_path, note)
  values (v_kind, v_sup, nullif(btrim(coalesce(p->>'supplier_name', '')), ''),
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
            abs(coalesce(public.pc_int(e->>'qty'), 0)),
            case when coalesce(e->>'order_date', '') ~ '^\d{4}-\d{2}-\d{2}$' then (e->>'order_date')::date end,
            nullif(upper(btrim(coalesce(e->>'class_code', ''))), ''), public.pc_num(e->>'unit_price'),
            nullif(btrim(coalesce(e->>'note', '')), ''))
    returning id into v_rline;
    -- 0330: the row as read, what its own columns say, how it differs.
    v_facts := public.pc_row_facts(e->'extra');
    select coalesce(sum(public.pc_int(x->>'qty')), 0) into v_put from jsonb_array_elements(coalesce(e->'allocs', '[]'::jsonb)) x;
    v_flags := public.pc_row_flags(v_kind, v_sup, e, e->'allocs', greatest(abs(coalesce(public.pc_int(e->>'qty'), 0)) - v_put, 0), v_id);
    update public.pc_receipt_lines set order_code = public.pc_order_code_key(e->>'order_code'),
           back = coalesce(public.pc_int(e->>'qty'), 0) < 0,
           extra = public.pc_file_extra(e->'extra', null)->'extra',
           raw = case when jsonb_typeof(e->'raw') = 'object' and length((e->'raw')::text) <= 20000 then e->'raw' end,
           slip_no = left(v_facts->>'slip_no', 60), slip_on = (v_facts->>'slip_on')::date, unit = v_facts->>'unit',
           pack_qty = (v_facts->>'pack_qty')::integer, amount = (v_facts->>'amount')::numeric,
           flags = v_flags,
           left_out = v_kind = 'delivery' and v_put = 0 and 'same_slip' = any(v_flags)
     where id = v_rline;
    for a in select value from jsonb_array_elements(coalesce(e->'allocs', '[]'::jsonb)) loop
      v_qty := coalesce(public.pc_int(a->>'qty'), 0);
      continue when v_qty <= 0;
      select * into v_line from public.pc_lines where id = nullif(a->>'line_id', '')::bigint;
      if v_line.id is null or v_line.removed then
        raise exception 'pc_receipt_line_unknown';
      end if;
      v_basis := case when a->>'basis' in ('class_code', 'order_date', 'only_one', 'exact_qty', 'fifo', 'manual')
                      then a->>'basis' else 'manual' end;
      insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure, detail, promised, before_qty)
      values (v_rline, v_line.id, v_line.case_id, v_qty, v_basis,
              coalesce((a->>'sure')::boolean, v_basis in ('class_code', 'order_date', 'only_one', 'manual')),
              nullif(a->>'detail', ''), coalesce(v_line.confirmed_qty, v_line.reply_qty), coalesce(v_line.delivered_qty, 0));
    end loop;
  end loop;
  for v_case in select distinct x.case_id from public.pc_receipt_allocs x
                  join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
                 where rl.receipt_id = v_id and v_kind <> 'invoice' loop
    select coalesce(sum(x.qty) filter (where not x.sure), 0),
           count(distinct rl.id) filter (where rl.flags && array['was_none', 'over_promise', 'closed', 'cancelled', 'early'])
      into v_unsure, v_odd
      from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
     where rl.receipt_id = v_id and x.case_id = v_case;
    v_step := public.pc_step_record(jsonb_build_object(
      'case_id', v_case, 'kind', 'delivery', 'late', true,
      'happened_at', (v_on::timestamp at time zone 'Asia/Tokyo'),
      'file_name', p->>'file_name',
      'note', '入荷 ' || v_no || case when v_unsure > 0 then '（目星 ' || v_unsure || ' 個）' else '' end
              || (select coalesce('（返品 ' || sum(x.qty) || ' 個）', '')
                    from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
                   where rl.receipt_id = v_id and x.case_id = v_case and rl.back)
              || case when v_odd > 0 then '（予定外 ' || v_odd || ' 行）' else '' end,
      'lines', (select jsonb_agg(jsonb_build_object('line_id', x.line_id, 'delivered_qty', case when rl.back then -x.qty else x.qty end,
                                                    'file_extra', public.pc_file_extra(rl.extra, rl.note)->'extra'))
                  from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
                 where rl.receipt_id = v_id and x.case_id = v_case)));
    update public.pc_receipt_allocs x set step_id = v_step
      from public.pc_receipt_lines rl
     where rl.id = x.receipt_line_id and rl.receipt_id = v_id and x.case_id = v_case;
  end loop;
  if v_kind <> 'invoice' and exists (
       select 1 from public.pc_receipt_allocs x
         join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
         join public.pc_lines l on l.id = x.line_id
        where rl.receipt_id = v_id and rl.back and coalesce(l.delivered_qty, 0) < coalesce(l.shipped_qty, 0)) then
    raise exception 'pc_return_too_many';
  end if;
  -- The note's 単価 on the lines that have none (0327), as written.
  if v_kind <> 'invoice' then
    update public.pc_lines l set unit_price = q.price, updated_at = now()
      from (select x.line_id, max(rl.unit_price) as price
              from public.pc_receipt_allocs x join public.pc_receipt_lines rl on rl.id = x.receipt_line_id
             where rl.receipt_id = v_id and rl.unit_price > 0
             group by x.line_id) q
     where l.id = q.line_id and l.unit_price is null;
  end if;
  update public.pc_cases c set order_code = q.oc, updated_at = now()
    from (select rl.order_code as oc, min(x.case_id) as case_id
            from public.pc_receipt_lines rl join public.pc_receipt_allocs x on x.receipt_line_id = rl.id
           where rl.receipt_id = v_id and rl.order_code is not null and x.sure
           group by rl.order_code
          having count(distinct x.case_id) = 1) q
   where c.id = q.case_id and public.pc_case_order_code(c.id) is null
     and not exists (select 1 from public.pc_cases o
                      where o.supplier_id = c.supplier_id and o.id <> c.id and public.pc_order_code_key(o.order_code) = q.oc);
  return v_id;
end;
$function$;

-- Moved to another line, put on one, or put on an order as a new line of it
-- (to_case_id, 0330: goods no order asked for). A person did it: looked at.
create or replace function public.pc_receipt_move(p jsonb)
returns boolean language plpgsql security definer set search_path to '' as $function$
declare
  x public.pc_receipt_allocs;
  v_to public.pc_lines;
  v_rl public.pc_receipt_lines;
  v_no text;
  v_sup bigint;
  v_kind text;
  v_qty integer;
  v_back boolean := false;
  v_left integer;
  v_step bigint;
  v_new bigint := nullif(p->>'to_case_id', '')::bigint;
  v_flags text[];
  v_alloc bigint;
begin
  if not public.pc_can_receive() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if nullif(p->>'alloc_id', '') is not null then
    select * into x from public.pc_receipt_allocs where id = (p->>'alloc_id')::bigint for update;
    if x.id is null then
      raise exception 'pc_receipt_alloc_unknown';
    end if;
  end if;
  select * into v_rl from public.pc_receipt_lines where id = coalesce(x.receipt_line_id, nullif(p->>'receipt_line_id', '')::bigint) for update;
  if v_rl.id is null then
    raise exception 'pc_receipt_line_unknown';
  end if;
  select r.receipt_no, r.supplier_id, r.kind into v_no, v_sup, v_kind from public.pc_receipts r where r.id = v_rl.receipt_id;
  if v_kind = 'invoice' then
    raise exception 'pc_receipt_is_bill';
  end if;
  v_back := v_rl.back;
  if nullif(p->>'to_line_id', '') is not null then
    select * into v_to from public.pc_lines where id = (p->>'to_line_id')::bigint;
    if v_to.id is null or v_to.removed then
      raise exception 'pc_receipt_line_unknown';
    end if;
  elsif v_new is not null then
    if v_back or not exists (select 1 from public.pc_cases c where c.id = v_new and c.removed_at is null
                              and (v_sup is null or c.supplier_id is null or c.supplier_id = v_sup)) then
      raise exception 'pc_receipt_line_unknown';
    end if;
    v_alloc := public.pc_line_add(v_new, to_jsonb(v_rl) - 'extra' - 'raw', 'delivery');
    update public.pc_lines set unit_price = v_rl.unit_price where id = v_alloc and v_rl.unit_price > 0;
    select * into v_to from public.pc_lines where id = v_alloc;
  end if;
  if x.id is not null then
    if v_to.id is null then
      update public.pc_receipt_allocs set sure = coalesce((p->>'sure')::boolean, true), basis = 'manual',
             updated_at = now(), updated_by = auth.uid()
       where id = x.id;
      update public.pc_receipt_lines set seen_at = now(), seen_by = auth.uid() where id = v_rl.id;
      return true;
    end if;
    if v_to.id = x.line_id then
      return true;
    end if;
    v_qty := least(coalesce(public.pc_int(p->>'qty'), x.qty), x.qty);
    if v_qty <= 0 then
      raise exception 'pc_receipt_qty';
    end if;
    if not v_back and exists (select 1 from public.pc_lines l where l.id = x.line_id
                               and coalesce(l.delivered_qty, 0) - v_qty < coalesce(l.shipped_qty, 0)) then
      raise exception 'pc_move_shipped';
    end if;
    update public.pc_lines set delivered_qty = coalesce(delivered_qty, 0) + case when v_back then v_qty else -v_qty end, updated_at = now()
     where id = x.line_id;
    insert into public.pc_steps (case_id, kind, note, snapshot)
    values (x.case_id, 'note', '入荷 ' || v_no || case when v_back then ' の返品 ' else ' の ' end || v_qty || ' 個を別の注文へ付け替え',
            jsonb_build_array(jsonb_build_object('line_id', x.line_id, 'delivered_qty', case when v_back then v_qty else -v_qty end)));
    if v_qty = x.qty then
      update public.pc_receipt_allocs set line_id = v_to.id, case_id = v_to.case_id, basis = 'manual', sure = true, detail = null,
             updated_at = now(), updated_by = auth.uid()
       where id = x.id;
      v_alloc := x.id;
    else
      update public.pc_receipt_allocs set qty = qty - v_qty, updated_at = now(), updated_by = auth.uid() where id = x.id;
      insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure)
      values (x.receipt_line_id, v_to.id, v_to.case_id, v_qty, 'manual', true) returning id into v_alloc;
    end if;
  else
    if v_to.id is null then
      raise exception 'pc_receipt_line_unknown';
    end if;
    select v_rl.qty - coalesce(sum(a.qty), 0) into v_left from public.pc_receipt_allocs a where a.receipt_line_id = v_rl.id;
    v_qty := least(coalesce(public.pc_int(p->>'qty'), v_left), v_left);
    if v_qty <= 0 then
      raise exception 'pc_receipt_qty';
    end if;
    insert into public.pc_receipt_allocs (receipt_line_id, line_id, case_id, qty, basis, sure)
    values (v_rl.id, v_to.id, v_to.case_id, v_qty, 'manual', true) returning id into v_alloc;
  end if;
  update public.pc_receipt_allocs set promised = coalesce(v_to.confirmed_qty, v_to.reply_qty), before_qty = coalesce(v_to.delivered_qty, 0)
   where id = v_alloc;
  select v_rl.qty - coalesce(sum(a.qty), 0) into v_left from public.pc_receipt_allocs a where a.receipt_line_id = v_rl.id;
  -- What the new place says; what the row itself said stays.
  v_flags := public.pc_row_flags('delivery', v_sup,
                                 to_jsonb(v_rl) - 'raw' || jsonb_build_object('qty', case when v_back then -v_rl.qty else v_rl.qty end),
                                 jsonb_build_array(jsonb_build_object('line_id', v_to.id, 'qty', v_qty)), v_left, v_rl.receipt_id);
  if v_new is not null then
    v_flags := array_remove(v_flags, 'early') || 'no_order'::text;
  end if;
  update public.pc_receipt_lines
     set flags = (select coalesce(array_agg(distinct f order by f), '{}')
                    from unnest(v_flags || array(select o from unnest(v_rl.flags) o where o in ('edited', 'same_slip', 'zero', 'free', 'amount', 'return'))) f),
         left_out = false, seen_at = now(), seen_by = auth.uid()
   where id = v_rl.id;
  v_step := public.pc_step_record(jsonb_build_object(
    'case_id', v_to.case_id, 'kind', 'delivery', 'late', true,
    'note', '入荷 ' || v_no || ' から付け替え',
    'lines', jsonb_build_array(jsonb_build_object('line_id', v_to.id, 'delivered_qty', case when v_back then -v_qty else v_qty end))));
  if v_back and exists (select 1 from public.pc_lines l
                         where l.id = v_to.id and coalesce(l.delivered_qty, 0) < coalesce(l.shipped_qty, 0)) then
    raise exception 'pc_return_too_many';
  end if;
  return true;
end;
$function$;

-- Where a paper's line can go: every line of the product, waiting for it or
-- not, and the supplier's orders it can be added to as a new line.
create or replace function public.pc_receipt_targets(p_receipt_line bigint)
returns jsonb language plpgsql stable security definer set search_path to '' as $function$
declare
  rl public.pc_receipt_lines;
  v_sup bigint;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  select * into rl from public.pc_receipt_lines where id = p_receipt_line;
  select supplier_id into v_sup from public.pc_receipts where id = rl.receipt_id;
  return jsonb_build_object(
    'lines', coalesce((select jsonb_agg(jsonb_build_object(
                'line_id', l.id, 'case_id', c.id, 'case_no', c.case_no, 'order_no', o.order_no, 'ordered_on', coalesce(o.wish_date, c.wish_date),
                'class_code', upper(coalesce(l.class_code, c.class_code, o.class_code)), 'wished', l.wished_qty,
                'confirmed', coalesce(l.confirmed_qty, l.reply_qty), 'delivered', l.delivered_qty,
                'closed', c.status = 'closed' or o.closed_at is not null)
              order by (coalesce(l.confirmed_qty, l.reply_qty, 0) > coalesce(l.delivered_qty, 0)) desc,
                       coalesce(o.wish_date, c.wish_date) desc nulls last, l.id)
              from public.pc_lines l join public.pc_cases c on c.id = l.case_id left join public.pc_orders o on o.id = c.order_id
             where not l.removed and c.removed_at is null and (o.id is null or not o.draft)
               and (v_sup is null or c.supplier_id = v_sup)
               and ((public.pc_code_key(rl.product_code) <> '' and public.pc_code_key(l.product_code) = public.pc_code_key(rl.product_code))
                    or (rl.jan_code is not null and (l.jan_code = rl.jan_code or l.jan_found = rl.jan_code)))), '[]'::jsonb),
    'cases', coalesce((select jsonb_agg(x) from (
                select jsonb_build_object('case_id', c.id, 'case_no', c.case_no, 'order_no', o.order_no,
                                          'ordered_on', coalesce(o.wish_date, c.wish_date), 'class_code', upper(coalesce(c.class_code, o.class_code)),
                                          'closed', c.status = 'closed' or o.closed_at is not null) as x
                  from public.pc_cases c left join public.pc_orders o on o.id = c.order_id
                 where c.removed_at is null and (o.id is null or not o.draft) and c.supplier_id = v_sup and not rl.back
                 order by coalesce(o.wish_date, c.wish_date) desc nulls last, c.id desc limit 20) q), '[]'::jsonb));
end;
$function$;

-- Looked at: {receipt_line_id} or a whole paper {receipt_id}; note; undo.
create or replace function public.pc_receipt_seen(p jsonb)
returns integer language plpgsql security definer set search_path to '' as $function$
declare
  n integer;
  v_undo boolean := coalesce((p->>'undo')::boolean, false);
begin
  if not public.pc_can_receive() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_receipt_lines
     set seen_at = case when v_undo then null else now() end, seen_by = case when v_undo then null else auth.uid() end,
         seen_note = case when v_undo then seen_note else coalesce(nullif(left(btrim(coalesce(p->>'note', '')), 300), ''), seen_note) end
   where (id = nullif(p->>'receipt_line_id', '')::bigint
          or (receipt_id = nullif(p->>'receipt_id', '')::bigint and public.pc_flags_look(flags) and seen_at is null));
  get diagnostics n = row_count;
  return n;
end;
$function$;

-- データの照合: each count against the records it comes from. Empty: all agree.
create or replace function public.pc_integrity()
returns jsonb language plpgsql stable security definer set search_path to '' as $function$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return (
    with st as (
      select (e->>'line_id')::bigint as line_id, sum((e->>'delivered_qty')::integer) as n
        from public.pc_steps s, jsonb_array_elements(s.snapshot) e
       where jsonb_typeof(s.snapshot) = 'array' and e ? 'delivered_qty' and e ? 'line_id' group by 1
    ), ch as (
      select line_id, sum(coalesce((after->>'delivered_qty')::integer, 0) - coalesce((before->>'delivered_qty')::integer, 0)) as n
        from public.pc_line_changes group by 1
    ), al as (
      select a.line_id, sum(case when rl.back then -a.qty else a.qty end) as n
        from public.pc_receipt_allocs a join public.pc_receipt_lines rl on rl.id = a.receipt_line_id
        join public.pc_receipts r on r.id = rl.receipt_id where r.kind = 'delivery' group by 1
    ), sh as (
      select sl.line_id, sum(sl.qty) as n from public.pc_shipment_lines sl join public.pc_shipments s on s.id = sl.shipment_id
       where s.status = 'shipped' and sl.replaced_at is null group by 1
    ), li as (
      select l.id, l.case_id, c.case_no, c.order_id, coalesce(l.product_code, l.jan_code, l.name) as label,
             coalesce(l.delivered_qty, 0) as delivered, coalesce(l.shipped_qty, 0) as shipped
        from public.pc_lines l join public.pc_cases c on c.id = l.case_id where c.removed_at is null
    ), bad as (
      select 'delivered' as what, li.case_id, li.case_no, li.order_id, li.label, li.delivered as have, coalesce(st.n, 0) + coalesce(ch.n, 0) as want
        from li left join st on st.line_id = li.id left join ch on ch.line_id = li.id
       where li.delivered <> coalesce(st.n, 0) + coalesce(ch.n, 0)
      union all
      select 'received', li.case_id, li.case_no, li.order_id, li.label, li.delivered, al.n
        from li join al on al.line_id = li.id where al.n > li.delivered
      union all
      select 'shipped', li.case_id, li.case_no, li.order_id, li.label, li.shipped, coalesce(sh.n, 0)
        from li left join sh on sh.line_id = li.id where li.shipped <> coalesce(sh.n, 0)
      union all
      select 'stock', li.case_id, li.case_no, li.order_id, li.label, li.delivered, li.shipped from li where li.shipped > li.delivered
      union all
      select 'paper', null, r.receipt_no, null, coalesce(rl.product_code, rl.jan_code, rl.name), rl.qty, sum(a.qty)
        from public.pc_receipt_lines rl join public.pc_receipts r on r.id = rl.receipt_id
        join public.pc_receipt_allocs a on a.receipt_line_id = rl.id
       group by r.receipt_no, rl.id having sum(a.qty) > rl.qty
      union all
      select 'place', a.case_id, c.case_no, c.order_id, coalesce(l.product_code, l.jan_code, l.name), a.case_id::integer, l.case_id::integer
        from public.pc_receipt_allocs a join public.pc_lines l on l.id = a.line_id join public.pc_cases c on c.id = a.case_id
       where a.case_id <> l.case_id
    )
    select jsonb_build_object('checked', (select count(*) from li),
                              'bad', coalesce((select jsonb_agg(to_jsonb(b)) from (select * from bad order by case_no, label limit 200) b), '[]'::jsonb)));
end;
$function$;

-- For the dashboard: delivery rows no one looked at yet, and counts that
-- do not agree.
create or replace function public.pc_irregular()
returns jsonb language sql stable security definer set search_path to '' as $function$
  select case when public.pc_can_view() then (
    select jsonb_build_object('rows', count(rl.id), 'papers', count(distinct r.id), 'left_out', count(rl.id) filter (where rl.left_out),
                              'bad', jsonb_array_length(public.pc_integrity()->'bad'))
      from public.pc_receipt_lines rl join public.pc_receipts r on r.id = rl.receipt_id
     where r.kind = 'delivery' and rl.seen_at is null and public.pc_flags_look(rl.flags)) else '{}'::jsonb end
$function$;

revoke execute on function public.pc_irregular() from public, anon;
grant execute on function public.pc_irregular() to authenticated;
revoke execute on function public.pc_receipt_targets(bigint) from public, anon;
revoke execute on function public.pc_receipt_seen(jsonb) from public, anon;
revoke execute on function public.pc_integrity() from public, anon;
grant execute on function public.pc_receipt_targets(bigint) to authenticated;
grant execute on function public.pc_receipt_seen(jsonb) to authenticated;
grant execute on function public.pc_integrity() to authenticated;

do $do$
declare
  v_def text;
  v_fn text;
  r record;
begin
  for r in select * from (values
    ('pc_step_record(jsonb)', $a$if c.status = 'closed' then$a$,
     $b$if c.status = 'closed' and not (v_kind = 'delivery' and coalesce((p->>'late')::boolean, false)) then$b$),
    ('pc_step_record(jsonb)', $a$and public.pc_status_rank(s.next) > public.pc_status_rank(status);$a$,
     $b$and status <> 'closed' and public.pc_status_rank(s.next) > public.pc_status_rank(status);$b$),
    ('pc_receipt_get(bigint)', $a$'over', rl.qty - coalesce($a$,
     $b$'look', public.pc_flags_look(rl.flags) and rl.seen_at is null,
                    'seen_name', case when rl.seen_by is not null then public.user_display_name(rl.seen_by) end,
                    'over', (case when rl.left_out then 0 else rl.qty end) - coalesce($b$),
    ('pc_receipt_get(bigint)', $a$'qty', a.qty, 'basis', a.basis$a$, $b$'qty', a.qty, 'promised', a.promised, 'before', a.before_qty, 'basis', a.basis$b$),
    ('pc_receipts_list(jsonb)', $a$from public.pc_receipt_lines rl where rl.receipt_id = r.id),
                 'back'$a$, $b$from public.pc_receipt_lines rl where rl.receipt_id = r.id and not rl.left_out),
                 'look', (select count(*) from public.pc_receipt_lines rl
                           where rl.receipt_id = r.id and public.pc_flags_look(rl.flags) and rl.seen_at is null),
                 'left_out', (select count(*) from public.pc_receipt_lines rl where rl.receipt_id = r.id and rl.left_out),
                 'back'$b$),
    ('pc_receipts_list(jsonb)', $a$from public.pc_receipt_lines rl where rl.receipt_id = r.id),
                 'cases'$a$, $b$from public.pc_receipt_lines rl where rl.receipt_id = r.id and not rl.left_out),
                 'cases'$b$)
  ) t(fn, was, now_is) loop
    v_fn := 'public.' || r.fn;
    v_def := pg_get_functiondef(v_fn::regprocedure);
    if position(r.was in v_def) = 0 then
      raise exception '0330: % has no "%"', r.fn, r.was;
    end if;
    execute replace(v_def, r.was, r.now_is);
  end loop;
end $do$;
