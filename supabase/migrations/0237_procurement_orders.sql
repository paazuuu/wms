-- 注文 (0237): one order from 発注 to the invoice that goes with the goods,
-- each step on one line of time.
--
-- * An order (pc_orders, OD-000001) holds what was wished (pc_order_lines)
--   and the inquiries sent for it — one case (pc_cases) per supplier asked.
--   Each case goes its own way (回信 → 回信修正 → 正式発注 → 請求・支払 → 納品);
--   the order shows them side by side and in time.
-- * A case made on its own (a re-order of one case, the earlier screens)
--   gets an order of its own; its lines become the order's lines.
-- * A case's line is tied to the order's line it answers (order_line_id):
--   given when the case is made from the order, else found by 品番 (then
--   JAN); a product a supplier offered unasked stays untied (追加提案).
-- * Shipments may hold the goods of several orders: each order sees the
--   shipments that hold its lines.
-- * 書類 (pc_docs): the documents made along the way — 発注書, 比較表,
--   パッキングリスト, インボイス — kept in procurement-files with their
--   versions (o<order>/…, s<shipment>/…, <case>/…), and shown on the
--   order's timeline. ONLYOFFICE will save its edits here as new versions.

create table if not exists public.pc_orders (
  id bigint generated always as identity primary key,
  order_no text not null default '',
  class_code text,
  warehouse_id bigint,
  wish_date date,
  title text,
  note text,
  file_name text,
  source_order_id bigint references public.pc_orders (id),
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_at timestamptz not null default now(),
  updated_by uuid,
  closed_at timestamptz
);
create index if not exists pc_orders_wish on public.pc_orders (wish_date);
alter table public.pc_orders enable row level security;

create or replace function public.pc_orders_number()
returns trigger language plpgsql set search_path = '' as $$
begin
  if coalesce(new.order_no, '') = '' then
    new.order_no := 'OD-' || lpad(new.id::text, 6, '0');
  end if;
  return new;
end;
$$;
revoke execute on function public.pc_orders_number() from public, anon, authenticated;
create or replace trigger pc_orders_number before insert on public.pc_orders
  for each row execute function public.pc_orders_number();

create table if not exists public.pc_order_lines (
  id bigint generated always as identity primary key,
  order_id bigint not null references public.pc_orders (id),
  line_no integer not null,
  jan_code text,
  maker text,
  product_code text,
  name text,
  name_en text,
  class_code text,
  wished_qty integer,
  note text,
  created_at timestamptz not null default now()
);
create index if not exists pc_order_lines_order on public.pc_order_lines (order_id, line_no);
alter table public.pc_order_lines enable row level security;

alter table public.pc_cases add column if not exists order_id bigint references public.pc_orders (id);
create index if not exists pc_cases_order on public.pc_cases (order_id);
alter table public.pc_lines add column if not exists order_line_id bigint references public.pc_order_lines (id);
create index if not exists pc_lines_order_line on public.pc_lines (order_line_id);

create table if not exists public.pc_docs (
  id bigint generated always as identity primary key,
  order_id bigint references public.pc_orders (id),
  case_id bigint references public.pc_cases (id),
  shipment_id bigint references public.pc_shipments (id),
  kind text not null check (kind in ('order_sheet', 'comparison', 'packing_list', 'invoice', 'other')),
  version integer not null default 1,
  title text,
  file_name text not null,
  storage_path text not null,
  note text,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
create index if not exists pc_docs_order on public.pc_docs (order_id);
create index if not exists pc_docs_case on public.pc_docs (case_id);
create index if not exists pc_docs_shipment on public.pc_docs (shipment_id);
alter table public.pc_docs enable row level security;

-- A case made without an order gets one of its own.
create or replace function public.pc_cases_order()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.order_id is null then
    insert into public.pc_orders (class_code, warehouse_id, wish_date, title, note, created_by)
    values (new.class_code, new.warehouse_id, new.wish_date, new.title, new.note, coalesce(new.created_by, auth.uid()))
    returning id into new.order_id;
  end if;
  return new;
end;
$$;
revoke execute on function public.pc_cases_order() from public, anon, authenticated;
create or replace trigger pc_cases_order before insert on public.pc_cases
  for each row execute function public.pc_cases_order();

-- A case's line tied to its order's line: the one given (if it is the
-- order's), else the one with its 品番 (then JAN); a line of the inquiry
-- with neither becomes a new line of the order.
create or replace function public.pc_lines_order_line()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_order bigint;
  v_ol bigint;
begin
  select order_id into v_order from public.pc_cases where id = new.case_id;
  if v_order is null then
    return new;
  end if;
  if new.order_line_id is not null
     and not exists (select 1 from public.pc_order_lines where id = new.order_line_id and order_id = v_order) then
    new.order_line_id := null;
  end if;
  if new.order_line_id is not null then
    return new;
  end if;
  select ol.id into v_ol from public.pc_order_lines ol
   where ol.order_id = v_order
     and public.pc_code_key(new.product_code) is not null
     and public.pc_code_key(ol.product_code) = public.pc_code_key(new.product_code)
     and (new.maker is null or ol.maker is null or replace(ol.maker, ' ', '') = replace(new.maker, ' ', ''))
   order by ol.line_no limit 1;
  if v_ol is null and new.jan_code is not null then
    select ol.id into v_ol from public.pc_order_lines ol
     where ol.order_id = v_order and ol.jan_code = new.jan_code
     order by ol.line_no limit 1;
  end if;
  if v_ol is null and new.added_at_step = 'inquiry' then
    insert into public.pc_order_lines (order_id, line_no, jan_code, maker, product_code, name, name_en, class_code,
                                       wished_qty, note)
    values (v_order, coalesce((select max(line_no) from public.pc_order_lines where order_id = v_order), 0) + 1,
            new.jan_code, new.maker, new.product_code, new.name, new.name_en, new.class_code, new.wished_qty, new.note)
    returning id into v_ol;
  end if;
  new.order_line_id := v_ol;
  return new;
end;
$$;
revoke execute on function public.pc_lines_order_line() from public, anon, authenticated;
create or replace trigger pc_lines_order_line before insert on public.pc_lines
  for each row execute function public.pc_lines_order_line();

-- Cases made before orders: each gets its own (none are expected).
do $$
declare
  c record;
  v bigint;
begin
  for c in select * from public.pc_cases where order_id is null loop
    insert into public.pc_orders (class_code, warehouse_id, wish_date, title, note, created_by, created_at)
    values (c.class_code, c.warehouse_id, c.wish_date, c.title, c.note, c.created_by, c.created_at)
    returning id into v;
    update public.pc_cases set order_id = v where id = c.id;
    insert into public.pc_order_lines (order_id, line_no, jan_code, maker, product_code, name, name_en, class_code, wished_qty, note)
    select v, l.line_no, l.jan_code, l.maker, l.product_code, l.name, l.name_en, l.class_code, l.wished_qty, l.note
      from public.pc_lines l where l.case_id = c.id and l.added_at_step = 'inquiry';
    update public.pc_lines l set order_line_id = ol.id
      from public.pc_order_lines ol
     where l.case_id = c.id and ol.order_id = v and ol.line_no = l.line_no and l.added_at_step = 'inquiry';
  end loop;
end $$;

-- A case made for an order; its lines may name the order's lines.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_case_create(jsonb)'::regprocedure);
  n := replace(replace(d,
    $a$                               source_case_id, updated_by)$a$,
    $b$                               source_case_id, updated_by, order_id)$b$),
    $a$          nullif(p->>'source_case_id', '')::bigint,
          auth.uid())$a$,
    $b$          nullif(p->>'source_case_id', '')::bigint,
          auth.uid(),
          nullif(p->>'order_id', '')::bigint)$b$);
  if n = d or position('updated_by, order_id)' in n) = 0 or position($c$nullif(p->>'order_id', '')::bigint)$c$ in n) = 0 then
    raise exception 'pc_case_create: insert not found';
  end if;
  execute n;
end $$;

do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_line_add(bigint,jsonb,text)'::regprocedure);
  n := replace(replace(d,
    $a$wished_qty, added_at_step, note, name_en)$a$,
    $b$wished_qty, added_at_step, note, name_en, order_line_id)$b$),
    $a$          nullif(btrim(coalesce(e->>'name_en', '')), ''))
  returning id into v_id;$a$,
    $b$          nullif(btrim(coalesce(e->>'name_en', '')), ''),
          nullif(e->>'order_line_id', '')::bigint)
  returning id into v_id;$b$);
  if n = d or position('name_en, order_line_id)' in n) = 0 or position($c$nullif(e->>'order_line_id', '')::bigint)$c$ in n) = 0 then
    raise exception 'pc_line_add: columns not found';
  end if;
  execute n;
end $$;

-- Files also under o<order>/ and s<shipment>/; written by those who
-- receive or ship.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_file_allowed(text,boolean)'::regprocedure);
  n := replace(d, $a$  select split_part(coalesce(p_name, ''), '/', 1) ~ '^[0-9]+$'
     and exists (select 1 from public.pc_cases c where c.id = split_part(p_name, '/', 1)::bigint)
     and case when p_write then public.pc_can_receive() else public.pc_can_view() end;$a$,
  $b$  select case
           when split_part(coalesce(p_name, ''), '/', 1) ~ '^[0-9]+$'
             then exists (select 1 from public.pc_cases c where c.id = split_part(p_name, '/', 1)::bigint)
           when split_part(coalesce(p_name, ''), '/', 1) ~ '^o[0-9]+$'
             then exists (select 1 from public.pc_orders o where o.id = substr(split_part(p_name, '/', 1), 2)::bigint)
           when split_part(coalesce(p_name, ''), '/', 1) ~ '^s[0-9]+$'
             then exists (select 1 from public.pc_shipments s where s.id = substr(split_part(p_name, '/', 1), 2)::bigint)
           else false end
     and case when p_write then public.pc_can_receive() or public.pc_can_ship() else public.pc_can_view() end;$b$);
  if n = d then raise exception 'pc_file_allowed: body not found'; end if;
  execute n;
end $$;

-- The order a case, a stock line, an alert and a shipment's line belong to.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.pc_case_get(bigint)'::regprocedure);
  n := replace(d, $a$    'source_case_no', (select s.case_no from public.pc_cases s where s.id = c.source_case_id),$a$,
  $b$    'source_case_no', (select s.case_no from public.pc_cases s where s.id = c.source_case_id),
    'order_no', (select o.order_no from public.pc_orders o where o.id = c.order_id),
    'docs', coalesce((select jsonb_agg(to_jsonb(dc) || jsonb_build_object('by', public.user_display_name(dc.created_by))
                                       order by dc.created_at, dc.id)
                        from public.pc_docs dc where dc.case_id = c.id), '[]'::jsonb),$b$);
  if n = d then raise exception 'pc_case_get: source_case_no not found'; end if;
  execute n;

  d := pg_get_functiondef('public.pc_stock(bigint,text,bigint)'::regprocedure);
  n := replace(d, $a$'case_no', c.case_no, 'supplier_name', c.supplier_name, 'warehouse_id', c.warehouse_id,$a$,
  $b$'case_no', c.case_no, 'supplier_name', c.supplier_name, 'warehouse_id', c.warehouse_id,
                 'order_id', c.order_id, 'order_no', (select o.order_no from public.pc_orders o where o.id = c.order_id),$b$);
  if n = d then raise exception 'pc_stock: case_no not found'; end if;
  execute n;

  d := pg_get_functiondef('public.pc_alerts(integer)'::regprocedure);
  n := replace(d, $a$'case_id', c.id, 'case_no', c.case_no, 'supplier_name', c.supplier_name,$a$,
  $b$'case_id', c.id, 'case_no', c.case_no, 'supplier_name', c.supplier_name,
                 'order_id', c.order_id, 'order_no', (select o.order_no from public.pc_orders o where o.id = c.order_id),$b$);
  if n = d then raise exception 'pc_alerts: case_id not found'; end if;
  execute n;

  d := pg_get_functiondef('public.pc_shipment_json(public.pc_shipments)'::regprocedure);
  n := replace(d, $a$'case_id', l.case_id, 'case_no', c.case_no,$a$,
  $b$'case_id', l.case_id, 'case_no', c.case_no,
                         'order_id', c.order_id, 'order_no', (select o.order_no from public.pc_orders o where o.id = c.order_id),$b$);
  n := replace(n, $a$    'total_qty', coalesce((select sum(qty) from public.pc_shipment_lines where shipment_id = sh.id and replaced_at is null), 0));$a$,
  $b$    'total_qty', coalesce((select sum(qty) from public.pc_shipment_lines where shipment_id = sh.id and replaced_at is null), 0),
    'orders', coalesce((select jsonb_agg(distinct jsonb_build_object('id', o.id, 'order_no', o.order_no))
                          from public.pc_shipment_lines sl
                          join public.pc_lines l on l.id = sl.line_id
                          join public.pc_cases c on c.id = l.case_id
                          join public.pc_orders o on o.id = c.order_id
                         where sl.shipment_id = sh.id and sl.replaced_at is null), '[]'::jsonb),
    'docs', coalesce((select jsonb_agg(to_jsonb(dc) || jsonb_build_object('by', public.user_display_name(dc.created_by))
                                       order by dc.created_at, dc.id)
                        from public.pc_docs dc where dc.shipment_id = sh.id), '[]'::jsonb));$b$);
  if n = d or position('''orders''' in n) = 0 or position('order_no'', (select' in n) = 0 then
    raise exception 'pc_shipment_json: anchors not found';
  end if;
  execute n;

  d := pg_get_functiondef('public.pc_dashboard(integer)'::regprocedure);
  n := replace(d, $a$    'planned_shipments', (select count(*) from public.pc_shipments where status = 'planned'),$a$,
  $b$    'planned_shipments', (select count(*) from public.pc_shipments where status = 'planned'),
    'open_orders', (select count(*) from public.pc_orders where closed_at is null),$b$);
  if n = d then raise exception 'pc_dashboard: planned_shipments not found'; end if;
  execute n;
end $$;

-- A new order: what is wished, and an inquiry to each supplier asked.
-- p: {class_code, warehouse_id, wish_date, title, note, file_name,
-- happened_at, lines: [{jan_code, maker, product_code, name, name_en,
-- class_code, wished_qty, note}], suppliers: [{supplier_id, supplier_name,
-- line_nos?: [int]}]}. Its id.
create or replace function public.pc_order_create(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint;
  e jsonb;
  s jsonb;
  i bigint;
  v_lines jsonb;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if jsonb_array_length(coalesce(p->'lines', '[]'::jsonb)) = 0 then
    raise exception 'pc_no_lines';
  end if;
  if jsonb_array_length(coalesce(p->'suppliers', '[]'::jsonb)) = 0 then
    raise exception 'pc_no_supplier';
  end if;
  insert into public.pc_orders (class_code, warehouse_id, wish_date, title, note, file_name, updated_by)
  values (nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
          nullif(p->>'warehouse_id', '')::bigint,
          coalesce(nullif(p->>'wish_date', '')::date, (now() at time zone 'Asia/Tokyo')::date),
          nullif(btrim(coalesce(p->>'title', '')), ''),
          nullif(btrim(coalesce(p->>'note', '')), ''),
          nullif(btrim(coalesce(p->>'file_name', '')), ''),
          auth.uid())
  returning id into v_id;
  for e, i in select x, o from jsonb_array_elements(p->'lines') with ordinality as t(x, o) loop
    insert into public.pc_order_lines (order_id, line_no, jan_code, maker, product_code, name, name_en, class_code,
                                       wished_qty, note)
    values (v_id, i, nullif(btrim(coalesce(e->>'jan_code', '')), ''), nullif(btrim(coalesce(e->>'maker', '')), ''),
            nullif(btrim(coalesce(e->>'product_code', '')), ''), nullif(btrim(coalesce(e->>'name', '')), ''),
            nullif(btrim(coalesce(e->>'name_en', '')), ''), nullif(upper(btrim(coalesce(e->>'class_code', ''))), ''),
            public.pc_int(e->>'wished_qty'), nullif(btrim(coalesce(e->>'note', '')), ''));
  end loop;
  for s in select * from jsonb_array_elements(p->'suppliers') loop
    select jsonb_agg(jsonb_build_object('order_line_id', ol.id, 'jan_code', ol.jan_code, 'maker', ol.maker,
                                        'product_code', ol.product_code, 'name', ol.name, 'name_en', ol.name_en,
                                        'class_code', ol.class_code, 'wished_qty', ol.wished_qty, 'note', ol.note)
                     order by ol.line_no)
      into v_lines
      from public.pc_order_lines ol
     where ol.order_id = v_id
       and (jsonb_typeof(s->'line_nos') is distinct from 'array'
            or exists (select 1 from jsonb_array_elements_text(s->'line_nos') n where n::integer = ol.line_no));
    if v_lines is null then
      continue;
    end if;
    perform public.pc_case_create(jsonb_build_object(
      'order_id', v_id, 'supplier_id', s->'supplier_id', 'supplier_name', s->>'supplier_name',
      'warehouse_id', p->'warehouse_id', 'class_code', p->>'class_code',
      'wish_date', coalesce(nullif(p->>'wish_date', ''), (now() at time zone 'Asia/Tokyo')::date::text),
      'title', p->>'title', 'note', p->>'note', 'file_name', p->>'file_name', 'happened_at', p->>'happened_at',
      'lines', v_lines));
  end loop;
  return v_id;
end;
$$;

-- Another supplier asked for an order's lines (all, or those named). p:
-- {order_id, supplier_id, supplier_name, order_line_ids?: [id],
-- happened_at, note, file_name}. The case's id.
create or replace function public.pc_order_add_supplier(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  o public.pc_orders;
  v_lines jsonb;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into o from public.pc_orders where id = nullif(p->>'order_id', '')::bigint;
  if o.id is null then
    raise exception 'pc order not found';
  end if;
  select jsonb_agg(jsonb_build_object('order_line_id', ol.id, 'jan_code', ol.jan_code, 'maker', ol.maker,
                                      'product_code', ol.product_code, 'name', ol.name, 'name_en', ol.name_en,
                                      'class_code', ol.class_code, 'wished_qty', ol.wished_qty, 'note', ol.note)
                   order by ol.line_no)
    into v_lines
    from public.pc_order_lines ol
   where ol.order_id = o.id
     and (jsonb_typeof(p->'order_line_ids') is distinct from 'array'
          or exists (select 1 from jsonb_array_elements_text(p->'order_line_ids') n where n::bigint = ol.id));
  if v_lines is null then
    raise exception 'pc_no_lines';
  end if;
  return public.pc_case_create(jsonb_build_object(
    'order_id', o.id, 'supplier_id', p->'supplier_id', 'supplier_name', p->>'supplier_name',
    'warehouse_id', o.warehouse_id, 'class_code', o.class_code, 'wish_date', o.wish_date, 'title', o.title,
    'note', p->>'note', 'file_name', p->>'file_name', 'happened_at', p->>'happened_at', 'lines', v_lines));
end;
$$;

-- The order's own fields; the 識別コード, warehouse and 発注日 go to its
-- cases too.
create or replace function public.pc_order_update(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_orders
     set class_code = nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
         warehouse_id = nullif(p->>'warehouse_id', '')::bigint,
         wish_date = coalesce(nullif(p->>'wish_date', '')::date, wish_date),
         title = nullif(btrim(coalesce(p->>'title', '')), ''),
         note = nullif(btrim(coalesce(p->>'note', '')), ''),
         updated_at = now(), updated_by = auth.uid()
   where id = v_id;
  if not found then
    raise exception 'pc order not found';
  end if;
  update public.pc_cases c
     set class_code = o.class_code, warehouse_id = o.warehouse_id, wish_date = o.wish_date,
         updated_at = now(), updated_by = auth.uid()
    from public.pc_orders o
   where o.id = v_id and c.order_id = o.id;
  return true;
end;
$$;

-- 完了 (and every case of it), or open again.
create or replace function public.pc_order_set_closed(p_id bigint, p_closed boolean)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  c bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_orders set closed_at = case when p_closed then now() end, updated_at = now(), updated_by = auth.uid()
   where id = p_id;
  if not found then
    return false;
  end if;
  for c in select id from public.pc_cases where order_id = p_id loop
    perform public.pc_case_set_closed(c, p_closed);
  end loop;
  return true;
end;
$$;

-- A document made for an order, a case or a shipment (its file already in
-- procurement-files under o<order>/, <case>/ or s<shipment>/). p:
-- {order_id?, case_id?, shipment_id?, kind, title, file_name, storage_path,
-- note}. {id, version}.
create or replace function public.pc_doc_add(p jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_order bigint := nullif(p->>'order_id', '')::bigint;
  v_case bigint := nullif(p->>'case_id', '')::bigint;
  v_ship bigint := nullif(p->>'shipment_id', '')::bigint;
  v_path text := coalesce(p->>'storage_path', '');
  v_kind text := coalesce(p->>'kind', 'other');
  v_version integer;
  v_id bigint;
begin
  if not (public.pc_can_receive() or public.pc_can_ship()) then
    raise exception 'not permitted';
  end if;
  if v_case is not null then
    select order_id into v_order from public.pc_cases where id = v_case;
  end if;
  if not ((v_case is not null and split_part(v_path, '/', 1) = v_case::text)
          or (v_case is null and v_ship is not null and split_part(v_path, '/', 1) = 's' || v_ship)
          or (v_case is null and v_ship is null and v_order is not null and split_part(v_path, '/', 1) = 'o' || v_order)) then
    raise exception 'pc_file_path';
  end if;
  select coalesce(max(version), 0) + 1 into v_version from public.pc_docs
   where kind = v_kind and case_id is not distinct from v_case and shipment_id is not distinct from v_ship
     and (v_case is not null or v_ship is not null or order_id is not distinct from v_order);
  insert into public.pc_docs (order_id, case_id, shipment_id, kind, version, title, file_name, storage_path, note)
  values (v_order, v_case, v_ship, v_kind, v_version, nullif(btrim(coalesce(p->>'title', '')), ''),
          coalesce(nullif(btrim(coalesce(p->>'file_name', '')), ''), split_part(v_path, '/', 2)), v_path,
          nullif(btrim(coalesce(p->>'note', '')), ''))
  returning id into v_id;
  return jsonb_build_object('id', v_id, 'version', v_version);
end;
$$;

-- One order whole: its wish line by line with what each supplier said and
-- what came, its cases (each as pc_case_get gives it), the shipments that
-- hold its goods, and its documents.
create or replace function public.pc_order_get(p_id bigint)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  o public.pc_orders;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  select * into o from public.pc_orders where id = p_id;
  if o.id is null then
    raise exception 'pc order % not found', p_id;
  end if;
  return to_jsonb(o) || jsonb_build_object(
    'warehouse_name', (select w.name from public.warehouses w where w.id = o.warehouse_id),
    'source_order_no', (select s.order_no from public.pc_orders s where s.id = o.source_order_id),
    'created_by_name', public.user_display_name(o.created_by),
    'lines', coalesce((
      select jsonb_agg(to_jsonb(ol) || jsonb_build_object(
               'available_qty', t.avail, 'confirmed_qty', t.confirmed, 'delivered_qty', t.delivered,
               'shipped_qty', t.shipped, 'stock_qty', t.delivered - t.shipped, 'per', t.per)
               order by ol.line_no)
        from public.pc_order_lines ol
        cross join lateral (
          select sum(l.available_qty) filter (where c.status <> 'closed' or l.confirmed_qty is not null) as avail,
                 sum(l.confirmed_qty) as confirmed,
                 coalesce(sum(l.delivered_qty), 0) as delivered,
                 coalesce(sum(l.shipped_qty), 0) as shipped,
                 coalesce(jsonb_agg(jsonb_build_object(
                   'case_id', c.id, 'line_id', l.id, 'supplier_name', c.supplier_name, 'status', c.status,
                   'available', l.available, 'available_qty', l.available_qty, 'reply_qty', l.reply_qty,
                   'confirmed_qty', l.confirmed_qty, 'delivered_qty', l.delivered_qty, 'shipped_qty', l.shipped_qty,
                   'unit_price', l.unit_price) order by c.id) filter (where l.id is not null), '[]'::jsonb) as per
            from public.pc_lines l
            join public.pc_cases c on c.id = l.case_id
           where l.order_line_id = ol.id and not l.removed) t
       where ol.order_id = o.id), '[]'::jsonb),
    'extras', coalesce((
      select jsonb_agg(public.pc_line_json(l) || jsonb_build_object('case_id', c.id, 'supplier_name', c.supplier_name)
                       order by c.id, l.line_no)
        from public.pc_lines l join public.pc_cases c on c.id = l.case_id
       where c.order_id = o.id and l.order_line_id is null and not l.removed), '[]'::jsonb),
    'cases', coalesce((select jsonb_agg(public.pc_case_get(c.id) order by c.id)
                         from public.pc_cases c where c.order_id = o.id), '[]'::jsonb),
    'shipments', coalesce((
      select jsonb_agg(public.pc_shipment_json(sh) || jsonb_build_object('order_qty', q.qty)
                       order by sh.created_at, sh.id)
        from public.pc_shipments sh
        cross join lateral (
          select sum(sl.qty) as qty
            from public.pc_shipment_lines sl
            join public.pc_lines l on l.id = sl.line_id
            join public.pc_cases c on c.id = l.case_id
           where sl.shipment_id = sh.id and sl.replaced_at is null and c.order_id = o.id) q
       where sh.status <> 'cancelled' and q.qty is not null), '[]'::jsonb),
    'docs', coalesce((select jsonb_agg(to_jsonb(dc) || jsonb_build_object('by', public.user_display_name(dc.created_by))
                                       order by dc.created_at, dc.id)
                        from public.pc_docs dc
                       where dc.order_id = o.id and dc.case_id is null and dc.shipment_id is null), '[]'::jsonb));
end;
$$;

-- The orders, newest wish first, with where each stands: its suppliers
-- (and theirs), its sums, and which steps it has reached. p: {status:
-- 'open' | 'closed' | null, class_code, delivered_from, delivered_to, q}.
create or replace function public.pc_orders_list(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_status text := nullif(p->>'status', '');
  v_from date := nullif(p->>'delivered_from', '')::date;
  v_to date := nullif(p->>'delivered_to', '')::date;
  v_class text := nullif(upper(btrim(coalesce(p->>'class_code', ''))), '');
  v_q text := nullif(lower(btrim(coalesce(p->>'q', ''))), '');
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by x->>'wish_date' desc, (x->>'id')::bigint desc)
      from (
        select to_jsonb(o) || jsonb_build_object(
                 'warehouse_name', (select w.name from public.warehouses w where w.id = o.warehouse_id),
                 'suppliers', coalesce((select jsonb_agg(jsonb_build_object(
                                 'case_id', c.id, 'case_no', c.case_no, 'supplier_name', c.supplier_name, 'status', c.status,
                                 'invoiced', exists (select 1 from public.pc_invoices i where i.case_id = c.id and i.invoiced_at is not null),
                                 'paid', exists (select 1 from public.pc_invoices i where i.case_id = c.id and i.paid_at is not null))
                                 order by c.id)
                               from public.pc_cases c where c.order_id = o.id), '[]'::jsonb),
                 'lines', (select count(*) from public.pc_order_lines ol where ol.order_id = o.id),
                 'wished', (select sum(ol.wished_qty) from public.pc_order_lines ol where ol.order_id = o.id),
                 'confirmed', t.confirmed, 'delivered', t.delivered, 'shipped', t.shipped,
                 'delivered_on', (select max((s.happened_at at time zone 'Asia/Tokyo')::date) from public.pc_steps s
                                    join public.pc_cases c on c.id = s.case_id
                                   where c.order_id = o.id and s.kind = 'delivery'),
                 'last_at', (select max(s.happened_at) from public.pc_steps s join public.pc_cases c on c.id = s.case_id
                              where c.order_id = o.id),
                 'days', ((now() at time zone 'Asia/Tokyo')::date - o.wish_date),
                 'reached', jsonb_build_object(
                   'answer', exists (select 1 from public.pc_steps s join public.pc_cases c on c.id = s.case_id
                                      where c.order_id = o.id and s.kind = 'answer'),
                   'reply', exists (select 1 from public.pc_steps s join public.pc_cases c on c.id = s.case_id
                                     where c.order_id = o.id and s.kind = 'reply'),
                   'confirm', exists (select 1 from public.pc_steps s join public.pc_cases c on c.id = s.case_id
                                       where c.order_id = o.id and s.kind = 'confirm'),
                   'invoice', exists (select 1 from public.pc_invoices i join public.pc_cases c on c.id = i.case_id
                                       where c.order_id = o.id and (i.invoiced_at is not null or i.paid_at is not null)),
                   'delivery', exists (select 1 from public.pc_steps s join public.pc_cases c on c.id = s.case_id
                                        where c.order_id = o.id and s.kind = 'delivery'),
                   'packing', exists (select 1 from public.pc_shipment_lines sl join public.pc_shipments sh on sh.id = sl.shipment_id
                                        join public.pc_lines l on l.id = sl.line_id join public.pc_cases c on c.id = l.case_id
                                       where c.order_id = o.id and sl.replaced_at is null and sh.status <> 'cancelled'),
                   'shipment', exists (select 1 from public.pc_steps s join public.pc_cases c on c.id = s.case_id
                                        where c.order_id = o.id and s.kind = 'shipment'),
                   'shipment_invoice', exists (
                     select 1 from public.pc_docs dc
                      where dc.kind = 'invoice' and dc.shipment_id in (
                        select sl.shipment_id from public.pc_shipment_lines sl join public.pc_lines l on l.id = sl.line_id
                          join public.pc_cases c on c.id = l.case_id
                         where c.order_id = o.id and sl.replaced_at is null)))) as x
          from public.pc_orders o
          cross join lateral (
            select sum(l.confirmed_qty) as confirmed, sum(l.delivered_qty) as delivered, sum(l.shipped_qty) as shipped
              from public.pc_lines l join public.pc_cases c on c.id = l.case_id
             where c.order_id = o.id and not l.removed) t
         where (v_status is null or (v_status = 'open' and o.closed_at is null) or (v_status = 'closed' and o.closed_at is not null))
           and (v_class is null or o.class_code = v_class
                or exists (select 1 from public.pc_order_lines ol where ol.order_id = o.id and ol.class_code = v_class))
           and (v_from is null or exists (select 1 from public.pc_steps s join public.pc_cases c on c.id = s.case_id
                                           where c.order_id = o.id and s.kind = 'delivery'
                                             and (s.happened_at at time zone 'Asia/Tokyo')::date >= v_from))
           and (v_to is null or exists (select 1 from public.pc_steps s join public.pc_cases c on c.id = s.case_id
                                         where c.order_id = o.id and s.kind = 'delivery'
                                           and (s.happened_at at time zone 'Asia/Tokyo')::date <= v_to))
           and (v_q is null
                or lower(concat_ws(' ', o.order_no, o.title, o.class_code, o.file_name)) like '%' || v_q || '%'
                or exists (select 1 from public.pc_cases c where c.order_id = o.id
                             and lower(concat_ws(' ', c.case_no, c.supplier_name)) like '%' || v_q || '%')
                or exists (select 1 from public.pc_order_lines ol where ol.order_id = o.id
                             and lower(concat_ws(' ', ol.jan_code, ol.maker, ol.product_code, ol.name)) like '%' || v_q || '%'))
      ) q), '[]'::jsonb);
end;
$$;

-- 再注文 of a whole order: a new order with what came in (else what was
-- ordered, else what was wished), asked of the same suppliers for what
-- each gave. Its id.
create or replace function public.pc_order_reorder(p_id bigint, p_wish_date date default null)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  o public.pc_orders;
  v_mode text;
  v_new bigint;
  v_map jsonb := '{}'::jsonb;
  r record;
  v_ol bigint;
  c public.pc_cases;
  v_lines jsonb;
  v_day date := coalesce(p_wish_date, (now() at time zone 'Asia/Tokyo')::date);
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into o from public.pc_orders where id = p_id;
  if o.id is null then
    raise exception 'pc order % not found', p_id;
  end if;
  v_mode := case when exists (select 1 from public.pc_lines l join public.pc_cases cc on cc.id = l.case_id
                               where cc.order_id = o.id and not l.removed and coalesce(l.delivered_qty, 0) > 0) then 'delivered'
                 when exists (select 1 from public.pc_lines l join public.pc_cases cc on cc.id = l.case_id
                               where cc.order_id = o.id and not l.removed and l.confirmed_qty is not null) then 'confirmed'
                 else 'wished' end;
  insert into public.pc_orders (class_code, warehouse_id, wish_date, title, note, source_order_id, updated_by)
  values (o.class_code, o.warehouse_id, v_day, o.title, '再注文: ' || o.order_no, o.id, auth.uid())
  returning id into v_new;
  -- The new order's lines: per line of the old, the sum the mode takes;
  -- lines offered unasked that came (or were ordered) become lines too.
  for r in
    select ol.id as old_id, 'o' || ol.id as k, ol.jan_code, ol.maker, ol.product_code, ol.name, ol.name_en, ol.class_code, ol.note,
           case v_mode when 'wished' then ol.wished_qty
                       else (select sum(case v_mode when 'delivered' then l.delivered_qty else l.confirmed_qty end)
                               from public.pc_lines l where l.order_line_id = ol.id and not l.removed) end as qty,
           ol.line_no as sort1, 0 as sort2
      from public.pc_order_lines ol where ol.order_id = o.id
    union all
    select l.id, 'x' || l.id, l.jan_code, l.maker, l.product_code, l.name, l.name_en, l.class_code, l.note,
           case v_mode when 'delivered' then l.delivered_qty when 'confirmed' then l.confirmed_qty end,
           100000 + l.case_id::integer, l.line_no
      from public.pc_lines l join public.pc_cases cc on cc.id = l.case_id
     where cc.order_id = o.id and l.order_line_id is null and not l.removed
    order by sort1, sort2
  loop
    if coalesce(r.qty, 0) <= 0 then
      continue;
    end if;
    insert into public.pc_order_lines (order_id, line_no, jan_code, maker, product_code, name, name_en, class_code, wished_qty, note)
    values (v_new, coalesce((select max(line_no) from public.pc_order_lines where order_id = v_new), 0) + 1,
            r.jan_code, r.maker, r.product_code, r.name, r.name_en, r.class_code, r.qty, r.note)
    returning id into v_ol;
    v_map := v_map || jsonb_build_object(r.k, v_ol);
  end loop;
  -- Each supplier asked again for what it gave (in the wished mode: what it was asked).
  for c in select * from public.pc_cases where order_id = o.id order by id loop
    select jsonb_agg(jsonb_build_object(
             'order_line_id', coalesce(v_map->>('o' || l.order_line_id), v_map->>('x' || l.id)),
             'jan_code', l.jan_code, 'maker', l.maker, 'product_code', l.product_code, 'name', l.name,
             'name_en', l.name_en, 'class_code', l.class_code,
             'wished_qty', case v_mode when 'delivered' then l.delivered_qty when 'confirmed' then l.confirmed_qty
                                       else l.wished_qty end)
             order by l.line_no)
      into v_lines
      from public.pc_lines l
     where l.case_id = c.id and not l.removed
       and coalesce(case v_mode when 'delivered' then l.delivered_qty when 'confirmed' then l.confirmed_qty
                                else l.wished_qty end, 0) > 0;
    if v_lines is null then
      continue;
    end if;
    perform public.pc_case_create(jsonb_build_object(
      'order_id', v_new, 'supplier_id', c.supplier_id, 'supplier_name', c.supplier_name,
      'warehouse_id', o.warehouse_id, 'class_code', o.class_code, 'wish_date', v_day, 'title', o.title,
      'source_case_id', c.id, 'note', '再注文: ' || c.case_no, 'lines', v_lines));
  end loop;
  return v_new;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'public.pc_order_create(jsonb)', 'public.pc_order_add_supplier(jsonb)', 'public.pc_order_update(jsonb)',
    'public.pc_order_set_closed(bigint,boolean)', 'public.pc_doc_add(jsonb)', 'public.pc_order_get(bigint)',
    'public.pc_orders_list(jsonb)', 'public.pc_order_reorder(bigint,date)'] loop
    execute format('grant execute on function %s to authenticated, service_role', f);
    execute format('revoke execute on function %s from public, anon', f);
  end loop;
  foreach f in array array['public.pc_cases_order()', 'public.pc_lines_order_line()', 'public.pc_orders_number()'] loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
  end loop;
end $$;
