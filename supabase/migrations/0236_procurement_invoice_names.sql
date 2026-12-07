-- 仕入れ案件 (0236), from the flow drawn by hand:
-- 発注 → 回信 → 回信修正（最終案）→ 正式発注 → 請求書・支払 → 納品 → 在庫整理（パレット）
-- → 出庫 → 国内配送（インボイスに英語の一般名称）.
--
-- * 請求書・支払 (pc_invoices): the supplier's invoice (its day, number,
--   amount, file) and our payment (its day, amount, the transfer slip's
--   file) — two documents, each with its own time on the case's timeline.
--   The invoice's unit prices go onto the lines.
-- * 英語の一般名称 (pc_lines.name_en): for the invoice that goes with a
--   shipment; the product master's name_en when the line has none.
-- * 修正 (pc_line_changes): a line corrected by hand (a misread file) is
--   kept before and after, with who and when, and shown on the timeline.
--   Only those who manage orders (pc_can_edit) may correct.
-- * 照合: a read line is matched by 品番 first, then by JAN; and
--   pc_check_codes tells where the JAN given is not the one the product
--   master has for that 品番 (a maker's mistake caught before it is used).

alter table public.pc_lines add column if not exists name_en text;

create table if not exists public.pc_invoices (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.pc_cases (id),
  invoice_no text,
  invoiced_at timestamptz,
  amount numeric(14, 2),
  invoice_file_name text,
  invoice_path text,
  paid_at timestamptz,
  paid_amount numeric(14, 2),
  payment_file_name text,
  payment_path text,
  note text,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_at timestamptz not null default now(),
  updated_by uuid
);
create index if not exists pc_invoices_case on public.pc_invoices (case_id);
alter table public.pc_invoices enable row level security;

create table if not exists public.pc_line_changes (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.pc_cases (id),
  line_id bigint not null references public.pc_lines (id),
  at timestamptz not null default now(),
  by_user uuid default auth.uid(),
  before jsonb not null,
  after jsonb not null,
  note text
);
create index if not exists pc_line_changes_case on public.pc_line_changes (case_id, at);
alter table public.pc_line_changes enable row level security;

-- 照合: 品番 first (and maker, when both have one), then JAN.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_line_for(bigint,jsonb)'::regprocedure);
  n := replace(d, $a$    (select l.id from public.pc_lines l
      where l.case_id = p_case and not l.removed
        and nullif(btrim(coalesce(e->>'jan_code', '')), '') is not null
        and l.jan_code = btrim(e->>'jan_code')
      order by l.line_no limit 1),
    (select l.id from public.pc_lines l
      where l.case_id = p_case and not l.removed
        and public.pc_code_key(e->>'product_code') is not null
        and public.pc_code_key(l.product_code) = public.pc_code_key(e->>'product_code')
        and (nullif(btrim(coalesce(e->>'maker', '')), '') is null or l.maker is null
             or replace(l.maker, ' ', '') = replace(btrim(e->>'maker'), ' ', ''))
      order by l.line_no limit 1));$a$,
  $b$    (select l.id from public.pc_lines l
      where l.case_id = p_case and not l.removed
        and public.pc_code_key(e->>'product_code') is not null
        and public.pc_code_key(l.product_code) = public.pc_code_key(e->>'product_code')
        and (nullif(btrim(coalesce(e->>'maker', '')), '') is null or l.maker is null
             or replace(l.maker, ' ', '') = replace(btrim(e->>'maker'), ' ', ''))
      order by l.line_no limit 1),
    (select l.id from public.pc_lines l
      where l.case_id = p_case and not l.removed
        and nullif(btrim(coalesce(e->>'jan_code', '')), '') is not null
        and l.jan_code = btrim(e->>'jan_code')
      order by l.line_no limit 1));$b$);
  if n = d then raise exception 'pc_line_for: match order not found'; end if;
  execute n;
end $$;

-- A new line keeps its English name.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_line_add(bigint,jsonb,text)'::regprocedure);
  n := replace(replace(d,
    $a$wished_qty, added_at_step, note)$a$,
    $b$wished_qty, added_at_step, note, name_en)$b$),
    $a$          nullif(btrim(coalesce(e->>'note', '')), ''))
  returning id into v_id;$a$,
    $b$          nullif(btrim(coalesce(e->>'note', '')), ''),
          nullif(btrim(coalesce(e->>'name_en', '')), ''))
  returning id into v_id;$b$);
  if n = d or position('name_en)' in n) = 0 then raise exception 'pc_line_add: columns not found'; end if;
  execute n;
end $$;

-- A step's line with an English name fills the line's, if it has none.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_step_record(jsonb)'::regprocedure);
  n := replace(d, $a$    if v_kind = 'answer' then
      v_qty := public.pc_int(e->>'available_qty');$a$,
  $b$    if nullif(btrim(coalesce(e->>'name_en', '')), '') is not null then
      update public.pc_lines set name_en = coalesce(name_en, btrim(e->>'name_en')) where id = v_line;
    end if;
    if v_kind = 'answer' then
      v_qty := public.pc_int(e->>'available_qty');$b$);
  if n = d then raise exception 'pc_step_record: answer branch not found'; end if;
  execute n;
end $$;

-- 修正: a line set by hand keeps what it was, and its English name.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_line_save(jsonb)'::regprocedure);
  n := replace(d, $a$    v_id := public.pc_line_add(v_case, p, 'inquiry');
  end if;
  update public.pc_lines
     set jan_code = v_jan,$a$,
  $b$    v_id := public.pc_line_add(v_case, p, 'inquiry');
    v_new := true;
  end if;
  select to_jsonb(l) - 'updated_at' into v_before from public.pc_lines l where l.id = v_id;
  if v_before is null then
    raise exception 'pc line % not found', v_id;
  end if;
  update public.pc_lines
     set jan_code = v_jan,
         name_en = nullif(btrim(coalesce(p->>'name_en', '')), ''),$b$);
  n := replace(n, $a$         updated_at = now()
   where id = v_id;
  return v_id;$a$,
  $b$         updated_at = now()
   where id = v_id;
  if not v_new then
    select to_jsonb(l) - 'updated_at' into v_after from public.pc_lines l where l.id = v_id;
    if v_after is distinct from v_before then
      insert into public.pc_line_changes (case_id, line_id, before, after, note)
      values ((v_before->>'case_id')::bigint, v_id, v_before, v_after, nullif(btrim(coalesce(p->>'change_note', '')), ''));
    end if;
  end if;
  return v_id;$b$);
  n := replace(n, $a$  v_jan text := nullif(btrim(coalesce(p->>'jan_code', '')), '');
begin$a$,
  $b$  v_jan text := nullif(btrim(coalesce(p->>'jan_code', '')), '');
  v_new boolean := false;
  v_before jsonb;
  v_after jsonb;
begin$b$);
  if n = d or position('pc_line_changes' in n) = 0 or position('v_new boolean' in n) = 0 then
    raise exception 'pc_line_save: body not found';
  end if;
  execute n;
end $$;

-- The English name of a line: its own, else the product master's.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_line_json(public.pc_lines)'::regprocedure);
  n := replace(d, $a$    'product_name', (select p.name from public.products p where p.id = l.product_id),$a$,
  $b$    'product_name', (select p.name from public.products p where p.id = l.product_id),
    'name_en', coalesce(l.name_en, (select p.name_en from public.products p where p.id = l.product_id)),$b$);
  if n = d then raise exception 'pc_line_json: product_name not found'; end if;
  execute n;
end $$;

-- A packing list's lines carry the English name and the unit price (for
-- the invoice that goes with the goods).
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_shipment_json(public.pc_shipments)'::regprocedure);
  n := replace(d, $a$                         'class_code', coalesce(l.class_code, c.class_code))$a$,
  $b$                         'class_code', coalesce(l.class_code, c.class_code),
                         'name_en', coalesce(l.name_en, (select p.name_en from public.products p where p.id = l.product_id)),
                         'unit_price', l.unit_price)$b$);
  if n = d then raise exception 'pc_shipment_json: class_code not found'; end if;
  execute n;
end $$;

-- A case with its invoices and its corrections.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_case_get(bigint)'::regprocedure);
  n := replace(d, $a$                         from public.pc_steps s where s.case_id = p_id), '[]'::jsonb));$a$,
  $b$                         from public.pc_steps s where s.case_id = p_id), '[]'::jsonb),
    'invoices', coalesce((select jsonb_agg(to_jsonb(i) || jsonb_build_object('by', public.user_display_name(i.created_by))
                                           order by coalesce(i.invoiced_at, i.paid_at, i.created_at), i.id)
                            from public.pc_invoices i where i.case_id = p_id), '[]'::jsonb),
    'changes', coalesce((select jsonb_agg(jsonb_build_object('id', ch.id, 'line_id', ch.line_id, 'at', ch.at,
                                            'by', public.user_display_name(ch.by_user), 'note', ch.note,
                                            'before', ch.before, 'after', ch.after) order by ch.at, ch.id)
                           from public.pc_line_changes ch where ch.case_id = p_id), '[]'::jsonb));$b$);
  if n = d then raise exception 'pc_case_get: steps not found'; end if;
  execute n;
end $$;

-- The list says whether the invoice came and whether it is paid.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_cases_list(jsonb)'::regprocedure);
  n := replace(d, $a$                 'days', ((now() at time zone 'Asia/Tokyo')::date - c.wish_date)) as x$a$,
  $b$                 'days', ((now() at time zone 'Asia/Tokyo')::date - c.wish_date),
                 'invoiced', exists (select 1 from public.pc_invoices i where i.case_id = c.id and i.invoiced_at is not null),
                 'paid', exists (select 1 from public.pc_invoices i where i.case_id = c.id and i.paid_at is not null)) as x$b$);
  if n = d then raise exception 'pc_cases_list: days not found'; end if;
  execute n;
end $$;

-- 請求書・支払: made or changed. p: {id?, case_id, invoice_no, invoiced_at,
-- amount, paid_at, paid_amount, note, lines: [{line_id, unit_price}]}.
-- Its id.
create or replace function public.pc_invoice_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  v_case bigint := nullif(p->>'case_id', '')::bigint;
  e jsonb;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if not exists (select 1 from public.pc_cases where id = v_case) then
    raise exception 'pc case % not found', v_case;
  end if;
  if v_id is null then
    insert into public.pc_invoices (case_id) values (v_case) returning id into v_id;
  elsif not exists (select 1 from public.pc_invoices where id = v_id and case_id = v_case) then
    raise exception 'pc invoice % not found', v_id;
  end if;
  update public.pc_invoices
     set invoice_no = nullif(btrim(coalesce(p->>'invoice_no', '')), ''),
         invoiced_at = nullif(p->>'invoiced_at', '')::timestamptz,
         amount = public.pc_num(p->>'amount'),
         paid_at = nullif(p->>'paid_at', '')::timestamptz,
         paid_amount = public.pc_num(p->>'paid_amount'),
         note = nullif(btrim(coalesce(p->>'note', '')), ''),
         updated_at = now(),
         updated_by = auth.uid()
   where id = v_id;
  for e in select * from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) loop
    update public.pc_lines
       set unit_price = coalesce(public.pc_num(e->>'unit_price'), unit_price), updated_at = now()
     where id = nullif(e->>'line_id', '')::bigint and case_id = v_case;
  end loop;
  update public.pc_cases set updated_at = now(), updated_by = auth.uid() where id = v_case;
  return v_id;
end;
$$;

-- The invoice's file (role 'invoice') or the transfer slip (role 'payment'),
-- uploaded to procurement-files/<case id>/….
create or replace function public.pc_invoice_file(p_invoice bigint, p_role text, p_path text, p_name text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_case bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select case_id into v_case from public.pc_invoices where id = p_invoice;
  if v_case is null then
    raise exception 'pc invoice % not found', p_invoice;
  end if;
  if split_part(coalesce(p_path, ''), '/', 1) <> v_case::text then
    raise exception 'pc_file_path';
  end if;
  if p_role = 'invoice' then
    update public.pc_invoices set invoice_path = p_path, invoice_file_name = nullif(p_name, '') where id = p_invoice;
  elsif p_role = 'payment' then
    update public.pc_invoices set payment_path = p_path, payment_file_name = nullif(p_name, '') where id = p_invoice;
  else
    raise exception 'pc_file_role';
  end if;
  return true;
end;
$$;

-- English names set at once (from the AI, or by hand). p: [{id, name_en}].
-- How many were set.
create or replace function public.pc_lines_name_en(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  e jsonb;
  v integer := 0;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  for e in select * from jsonb_array_elements(coalesce(p, '[]'::jsonb)) loop
    update public.pc_lines set name_en = nullif(btrim(coalesce(e->>'name_en', '')), ''), updated_at = now()
     where id = nullif(e->>'id', '')::bigint;
    if found then
      v := v + 1;
    end if;
  end loop;
  return v;
end;
$$;

-- 品番 → JAN: for each item {product_code, maker, jan_code}, the products of
-- the master with that 品番 (sku, compared as pc_code_key; maker too when
-- both have one) and whether the JAN given is theirs. In the order given:
-- [{product_code, jan_code, master_jans: [...], name, name_en, status:
-- 'ok' | 'jan_mismatch' | 'not_found' | 'no_code'}].
create or replace function public.pc_check_codes(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(r order by o)
      from (
        select x.o, jsonb_build_object(
                 'product_code', x.e->>'product_code',
                 'jan_code', x.e->>'jan_code',
                 'master_jans', coalesce(m.jans, '[]'::jsonb),
                 'name', m.name,
                 'name_en', m.name_en,
                 'status', case when public.pc_code_key(x.e->>'product_code') is null then 'no_code'
                                when m.jans is null then 'not_found'
                                when nullif(btrim(coalesce(x.e->>'jan_code', '')), '') is null then 'ok'
                                when m.jans ? btrim(x.e->>'jan_code') then 'ok'
                                else 'jan_mismatch' end) as r
          from jsonb_array_elements(coalesce(p, '[]'::jsonb)) with ordinality as x(e, o)
          left join lateral (
            select jsonb_agg(distinct pr.jan_code) filter (where pr.jan_code is not null) as jans,
                   min(pr.name) as name, min(pr.name_en) as name_en
              from public.products pr
             where public.pc_code_key(x.e->>'product_code') is not null
               and public.pc_code_key(pr.sku) = public.pc_code_key(x.e->>'product_code')
               and (nullif(btrim(coalesce(x.e->>'maker', '')), '') is null or pr.maker is null
                    or replace(pr.maker, ' ', '') = replace(btrim(x.e->>'maker'), ' ', ''))
            having count(*) > 0) m on true
      ) q), '[]'::jsonb);
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'public.pc_invoice_save(jsonb)', 'public.pc_invoice_file(bigint,text,text,text)',
    'public.pc_lines_name_en(jsonb)', 'public.pc_check_codes(jsonb)'] loop
    execute format('grant execute on function %s to authenticated, service_role', f);
    execute format('revoke execute on function %s from public, anon', f);
  end loop;
end $$;
