-- 0296: 注番 and a 注文日 a few days off (what real papers showed).
--
-- 新東光 writes its own order number (注番 10E・11A …) on each line of its
-- bills and delivery notes — the surest key to the order — and a 月日 that
-- is its day of taking the order in, a day or two off ours. So:
--   * an order (case) keeps the supplier's 注番 (pc_cases.order_code: set by
--     hand, else the 【10E】 of its answer's 件名 kept with its lines, else
--     learnt: a line with a 注番 that went surely to one order teaches that
--     order its 注番);
--   * a paper's line with a 注番 goes to the order with that 注番 first (sure);
--   * a 注文日 that matches no order goes to the nearest order within 3 days:
--     sure when it is the only order in those days, else a guess.
-- The basis stays one of the six (class_code for a code written on the
-- paper, order_date for a day); what exactly matched is kept in detail
-- (order_code, near_date).

alter table public.pc_cases add column if not exists order_code text;
comment on column public.pc_cases.order_code is '仕入先の注番（10E など）（0296）。';
alter table public.pc_receipt_lines add column if not exists order_code text;
alter table public.pc_receipt_allocs add column if not exists detail text;
comment on column public.pc_receipt_allocs.detail is '割り当ての詳しい根拠: order_code（注番）・near_date（注文日が数日ずれ）（0296）。';

-- A 注番 as compared: no spaces, upper case.
create or replace function public.pc_order_code_key(p text)
returns text language sql immutable set search_path = '' as $$
  select nullif(upper(regexp_replace(normalize(coalesce(p, ''), NFKC), '[\s　]', '', 'g')), '')
$$;

-- An order's 注番: set on it, else the 【10E】 its lines keep (the answer's 件名).
create or replace function public.pc_case_order_code(p_case bigint)
returns text language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select public.pc_order_code_key(c.order_code) from public.pc_cases c where c.id = p_case),
    (select upper(substring(normalize(v.value, NFKC) from '【([0-9]{1,2}[A-Za-z])】'))
       from public.pc_lines l, jsonb_each_text(coalesce(l.extra, '{}'::jsonb)) v
      where l.case_id = p_case and normalize(v.value, NFKC) ~ '【[0-9]{1,2}[A-Za-z]】'
      limit 1))
$$;

-- An order's 注番 set by hand ('' takes it off).
create or replace function public.pc_case_set_order_code(p_case bigint, p_code text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_cases set order_code = public.pc_order_code_key(p_code), updated_at = now(), updated_by = auth.uid()
   where id = p_case;
  return found;
end;
$$;

-- The case read with its 注番 as found.
do $$
declare
  def text;
  frag text := $f$return to_jsonb(c) || jsonb_build_object($f$;
begin
  select pg_get_functiondef('public.pc_case_get(bigint)'::regprocedure) into def;
  if (length(def) - length(replace(def, frag, ''))) / length(frag) <> 1 then raise exception 'pc_case_get: head not found once'; end if;
  execute replace(def, frag, frag || $f$
    'order_code_found', public.pc_case_order_code(c.id),$f$);
end $$;

-- 割り当て案: 注番 first, then 識別コード, the 注文日 (or the nearest within 3 days), …
do $$
declare
  def text;
  parts text[] := array[
    $f$  v_cls text;$f$,
    $f$    v_cls := nullif(upper(btrim(coalesce(e->>'class_code', ''))), '');$f$,
    $f$'owed', o.owed - coalesce((v_taken->>(o.line_id::text))::integer, 0))$f$,
    $f$    v_basis := null;
    v_sure := false;$f$,
    $f$    if n > 0 and v_cls is not null then$f$,
    $f$        v_notes := v_notes || to_jsonb('order_date_unmatched'::text);$f$,
    $f$v_allocs := v_allocs || (c || jsonb_build_object('qty', v_take, 'basis', v_basis, 'sure', v_sure));$f$];
  repl text[] := array[
    $f$  v_cls text;
  v_oc text;
  v_detail text;
  v_near integer;$f$,
    $f$    v_cls := nullif(upper(btrim(coalesce(e->>'class_code', ''))), '');
    v_oc := public.pc_order_code_key(e->>'order_code');$f$,
    $f$'owed', o.owed - coalesce((v_taken->>(o.line_id::text))::integer, 0),
                                      'order_code', public.pc_case_order_code(o.case_id))$f$,
    $f$    v_basis := null;
    v_detail := null;
    v_sure := false;$f$,
    $f$    if n > 0 and v_oc is not null then
      select coalesce(jsonb_agg(x), '[]'::jsonb) into v_pick from jsonb_array_elements(v_cands) x where x->>'order_code' = v_oc;
      if jsonb_array_length(v_pick) > 0 then
        v_basis := 'class_code';
        v_detail := 'order_code';
        v_sure := true;
      else
        v_notes := v_notes || to_jsonb('order_code_unmatched'::text);
      end if;
    end if;
    if v_basis is null and n > 0 and v_cls is not null then$f$,
    $f$        -- A day or two off (the supplier's day of taking the order in): the nearest within 3 days.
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
        end if;$f$,
    $f$v_allocs := v_allocs || (c || jsonb_build_object('qty', v_take, 'basis', v_basis, 'sure', v_sure, 'detail', v_detail));$f$];
  i integer;
begin
  select pg_get_functiondef('public.pc_receipt_plan(jsonb)'::regprocedure) into def;
  for i in 1 .. array_length(parts, 1) loop
    if (length(def) - length(replace(def, parts[i], ''))) / length(parts[i]) <> 1 then
      raise exception 'pc_receipt_plan: part % not found once', i;
    end if;
    def := replace(def, parts[i], repl[i]);
  end loop;
  execute def;
end $$;

-- A paper kept: each line's 注番, each allotment's detail; and a 注番 that
-- went surely to one order learnt by that order (when it has none and no
-- other order of the supplier has it).
do $$
declare
  def text;
  parts text[] := array[
    $f$    returning id into v_rline;$f$,
    $f$              coalesce((a->>'sure')::boolean, v_basis in ('class_code', 'order_date', 'only_one', 'manual')));$f$,
    $f$  return v_id;$f$];
  repl text[] := array[
    $f$    returning id into v_rline;
    update public.pc_receipt_lines set order_code = public.pc_order_code_key(e->>'order_code') where id = v_rline;$f$,
    $f$              coalesce((a->>'sure')::boolean, v_basis in ('class_code', 'order_date', 'only_one', 'manual')));
      update public.pc_receipt_allocs set detail = nullif(a->>'detail', '') where id = lastval();$f$,
    $f$  update public.pc_cases c set order_code = q.oc, updated_at = now()
    from (select rl.order_code as oc, min(x.case_id) as case_id
            from public.pc_receipt_lines rl join public.pc_receipt_allocs x on x.receipt_line_id = rl.id
           where rl.receipt_id = v_id and rl.order_code is not null and x.sure
           group by rl.order_code
          having count(distinct x.case_id) = 1) q
   where c.id = q.case_id and public.pc_case_order_code(c.id) is null
     and not exists (select 1 from public.pc_cases o
                      where o.supplier_id = c.supplier_id and o.id <> c.id and public.pc_order_code_key(o.order_code) = q.oc);
  return v_id;$f$];
  i integer;
begin
  select pg_get_functiondef('public.pc_receipt_save(jsonb)'::regprocedure) into def;
  for i in 1 .. array_length(parts, 1) loop
    if (length(def) - length(replace(def, parts[i], ''))) / length(parts[i]) <> 1 then
      raise exception 'pc_receipt_save: part % not found once', i;
    end if;
    def := replace(def, parts[i], repl[i]);
  end loop;
  execute def;
end $$;

-- One paper: each allotment's detail too.
do $$
declare
  def text;
  frag text := $f$'id', a.id, 'line_id', a.line_id,$f$;
begin
  select pg_get_functiondef('public.pc_receipt_get(bigint)'::regprocedure) into def;
  if (length(def) - length(replace(def, frag, ''))) / length(frag) <> 1 then raise exception 'pc_receipt_get: alloc head not found once'; end if;
  execute replace(def, frag, $f$'id', a.id, 'detail', a.detail, 'line_id', a.line_id,$f$);
end $$;

grant execute on function public.pc_case_set_order_code(bigint, text) to authenticated, service_role;
revoke execute on function public.pc_case_set_order_code(bigint, text) from public, anon;
revoke execute on function public.pc_case_order_code(bigint) from public, anon, authenticated;
