-- 仕入れ案件 (0235): the new system's one flow, from asking a supplier to
-- the goods leaving again.
--
--   問い合わせ (inquiry)  what we wish for, sent to the supplier with where it
--                         goes (倉庫) and its 識別コード (HL, BL …)
--   回答 (answer)         what the supplier has: 有無 and 提供可能数, prices
--   返答 (reply)          what we take of it
--   確定 (confirm)        the order as settled
--   納品 (delivery)       what came in (each delivery adds; the order's own
--                         stock is what came in less what left)
--   出庫 (shipment)       what left, on a packing list of pallets
--
-- Every step is kept with when it happened (happened_at — the date on the
-- paper, not only when it was typed), the file it came in and what it said
-- of each line (snapshot), so the timeline can be shown and the wish set
-- beside what the supplier could give.
--
-- * wish_date: the day of the first wish — the 8 digits in the inquiry
--   file's name (YYYYMMDD); 35 days after it, a line not yet out is an
--   alert (pc_alerts).
-- * A delivered case can be ordered again (pc_case_reorder), found by the
--   day it was delivered and its 識別コード.
-- Its own tables (pc_*), beside the earlier system's, which stay as they
-- are. Files in the procurement-files bucket under <case id>/.

-- Who may: see (purchase_order.view / .manage, receiving, shipping), edit
-- (purchase_order.manage), receive (+ receiving.confirm), ship (+ ship.complete).
create or replace function public.pc_can_edit()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.is_system_admin() or public.has_permission('purchase_order.manage');
$$;
create or replace function public.pc_can_receive()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.pc_can_edit() or public.has_permission('receiving.confirm');
$$;
create or replace function public.pc_can_ship()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.pc_can_edit() or public.has_permission('ship.complete');
$$;
create or replace function public.pc_can_view()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.pc_can_edit() or public.pc_can_receive() or public.pc_can_ship()
      or public.has_permission('purchase_order.view');
$$;
grant execute on function public.pc_can_edit(), public.pc_can_receive(), public.pc_can_ship(), public.pc_can_view()
  to authenticated, service_role;
revoke execute on function public.pc_can_edit(), public.pc_can_receive(), public.pc_can_ship(), public.pc_can_view()
  from public, anon;

create table if not exists public.pc_cases (
  id bigint generated always as identity primary key,
  case_no text not null default '',
  supplier_id bigint,
  supplier_name text,
  warehouse_id bigint,
  class_code text,
  wish_date date,
  title text,
  note text,
  status text not null default 'inquiry'
    check (status in ('inquiry', 'answered', 'replied', 'confirmed', 'delivered', 'closed')),
  source_case_id bigint references public.pc_cases (id),
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_at timestamptz not null default now(),
  updated_by uuid,
  closed_at timestamptz
);
create index if not exists pc_cases_status on public.pc_cases (status, wish_date);
alter table public.pc_cases enable row level security;

create table if not exists public.pc_lines (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.pc_cases (id),
  line_no integer not null,
  jan_code text,
  product_id bigint,
  maker text,
  product_code text,
  name text,
  class_code text,
  wished_qty integer,
  available text check (available in ('yes', 'no', 'partial')),
  available_qty integer,
  reply_qty integer,
  confirmed_qty integer,
  delivered_qty integer,
  shipped_qty integer not null default 0,
  unit_price numeric(14, 2),
  added_at_step text,
  note text,
  removed boolean not null default false,
  updated_at timestamptz not null default now()
);
create index if not exists pc_lines_case on public.pc_lines (case_id, line_no);
create index if not exists pc_lines_jan on public.pc_lines (jan_code) where jan_code is not null;
alter table public.pc_lines enable row level security;

create table if not exists public.pc_steps (
  id bigint generated always as identity primary key,
  case_id bigint not null references public.pc_cases (id),
  kind text not null check (kind in ('inquiry', 'answer', 'reply', 'confirm', 'delivery', 'shipment', 'note')),
  happened_at timestamptz not null default now(),
  file_name text,
  storage_path text,
  snapshot jsonb not null default '[]'::jsonb,
  note text,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
create index if not exists pc_steps_case on public.pc_steps (case_id, happened_at);
alter table public.pc_steps enable row level security;

create table if not exists public.pc_shipments (
  id bigint generated always as identity primary key,
  ship_no text not null default '',
  warehouse_id bigint,
  shipped_on date,
  destination text,
  class_code text,
  note text,
  status text not null default 'planned' check (status in ('planned', 'shipped', 'cancelled')),
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  shipped_at timestamptz,
  shipped_by uuid
);
alter table public.pc_shipments enable row level security;

create table if not exists public.pc_pallets (
  id bigint generated always as identity primary key,
  shipment_id bigint not null references public.pc_shipments (id),
  pallet_no integer not null,
  size text,
  weight_kg numeric(10, 2),
  note text,
  replaced_at timestamptz
);
create unique index if not exists pc_pallets_current on public.pc_pallets (shipment_id, pallet_no) where replaced_at is null;
alter table public.pc_pallets enable row level security;

create table if not exists public.pc_shipment_lines (
  id bigint generated always as identity primary key,
  shipment_id bigint not null references public.pc_shipments (id),
  pallet_no integer not null default 1,
  line_id bigint not null references public.pc_lines (id),
  qty integer not null check (qty > 0),
  -- A plan changed: the rows it had are kept, marked replaced.
  replaced_at timestamptz
);
create index if not exists pc_shipment_lines_line on public.pc_shipment_lines (line_id);
alter table public.pc_shipment_lines enable row level security;

insert into storage.buckets (id, name, public, file_size_limit)
values ('procurement-files', 'procurement-files', false, 26214400)
on conflict (id) do nothing;

-- [p_name]: <case id>/<file>.
create or replace function public.pc_file_allowed(p_name text, p_write boolean)
returns boolean language sql stable security definer set search_path = '' as $$
  select split_part(coalesce(p_name, ''), '/', 1) ~ '^[0-9]+$'
     and exists (select 1 from public.pc_cases c where c.id = split_part(p_name, '/', 1)::bigint)
     and case when p_write then public.pc_can_receive() else public.pc_can_view() end;
$$;
grant execute on function public.pc_file_allowed(text, boolean) to authenticated, service_role;
revoke execute on function public.pc_file_allowed(text, boolean) from public, anon;

do $$
begin
  if not exists (select 1 from pg_policies where schemaname = 'storage' and policyname = 'procurement-files: editors upload') then
    create policy "procurement-files: editors upload" on storage.objects
      for insert to authenticated
      with check (bucket_id = 'procurement-files' and public.pc_file_allowed(name, true));
  end if;
  if not exists (select 1 from pg_policies where schemaname = 'storage' and policyname = 'procurement-files: viewers read') then
    create policy "procurement-files: viewers read" on storage.objects
      for select to authenticated
      using (bucket_id = 'procurement-files' and public.pc_file_allowed(name, false));
  end if;
end $$;

-- A 品番 as it can be compared: one case, no spaces, hyphens or dots.
create or replace function public.pc_code_key(p text)
returns text language sql immutable set search_path = '' as $$
  select nullif(upper(regexp_replace(coalesce(p, ''), '[\s\-‐－_.・]', '', 'g')), '');
$$;

create or replace function public.pc_status_rank(p text)
returns integer language sql immutable set search_path = '' as $$
  select coalesce(array_position(array['inquiry', 'answered', 'replied', 'confirmed', 'delivered'], p), 0);
$$;

-- The line of [p_case] an entry speaks of: by its id, its JAN, else its 品番
-- (and maker, when both give one); null when it is new.
create or replace function public.pc_line_for(p_case bigint, e jsonb)
returns bigint language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select l.id from public.pc_lines l
      where l.case_id = p_case and l.id = nullif(e->>'line_id', '')::bigint),
    (select l.id from public.pc_lines l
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
      order by l.line_no limit 1));
$$;

create or replace function public.pc_int(v text)
returns integer language sql immutable set search_path = '' as $$
  select case when regexp_replace(coalesce(v, ''), '[,，\s]', '', 'g') ~ '^-?[0-9]+(\.[0-9]+)?$'
              then round(regexp_replace(v, '[,，\s]', '', 'g')::numeric)::integer end;
$$;
create or replace function public.pc_num(v text)
returns numeric language sql immutable set search_path = '' as $$
  select case when regexp_replace(coalesce(v, ''), '[,，\s¥円]', '', 'g') ~ '^-?[0-9]+(\.[0-9]+)?$'
              then regexp_replace(v, '[,，\s¥円]', '', 'g')::numeric end;
$$;

-- A new line of [p_case] from entry [e], added at [p_step].
create or replace function public.pc_line_add(p_case bigint, e jsonb, p_step text)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint;
  v_jan text := nullif(btrim(coalesce(e->>'jan_code', '')), '');
begin
  insert into public.pc_lines (case_id, line_no, jan_code, product_id, maker, product_code, name, class_code,
                               wished_qty, added_at_step, note)
  values (p_case,
          coalesce((select max(line_no) from public.pc_lines where case_id = p_case), 0) + 1,
          v_jan,
          (select p.id from public.products p where v_jan is not null and p.jan_code = v_jan limit 1),
          nullif(btrim(coalesce(e->>'maker', '')), ''),
          nullif(btrim(coalesce(e->>'product_code', '')), ''),
          nullif(btrim(coalesce(e->>'name', '')), ''),
          nullif(upper(btrim(coalesce(e->>'class_code', ''))), ''),
          case when p_step = 'inquiry' then public.pc_int(e->>'wished_qty') end,
          p_step,
          nullif(btrim(coalesce(e->>'note', '')), ''))
  returning id into v_id;
  return v_id;
end;
$$;

-- 問い合わせ: a new case and its lines, as the first step. p: {supplier_id,
-- supplier_name, warehouse_id, class_code, wish_date, title, note,
-- happened_at, source_case_id, lines: [{jan_code, maker, product_code, name,
-- class_code, wished_qty, note}]}. Its id.
create or replace function public.pc_case_create(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint;
  e jsonb;
  v_snap jsonb := '[]'::jsonb;
  v_line bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if jsonb_array_length(coalesce(p->'lines', '[]'::jsonb)) = 0 then
    raise exception 'pc_no_lines';
  end if;
  insert into public.pc_cases (supplier_id, supplier_name, warehouse_id, class_code, wish_date, title, note,
                               source_case_id, updated_by)
  values (nullif(p->>'supplier_id', '')::bigint,
          coalesce(nullif(btrim(coalesce(p->>'supplier_name', '')), ''),
                   (select s.name from public.delivery_suppliers s where s.id = nullif(p->>'supplier_id', '')::bigint)),
          nullif(p->>'warehouse_id', '')::bigint,
          nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
          coalesce(nullif(p->>'wish_date', '')::date, (now() at time zone 'Asia/Tokyo')::date),
          nullif(btrim(coalesce(p->>'title', '')), ''),
          nullif(btrim(coalesce(p->>'note', '')), ''),
          nullif(p->>'source_case_id', '')::bigint,
          auth.uid())
  returning id into v_id;
  update public.pc_cases set case_no = 'PC-' || lpad(v_id::text, 6, '0') where id = v_id;
  for e in select * from jsonb_array_elements(p->'lines') loop
    v_line := public.pc_line_add(v_id, e, 'inquiry');
    v_snap := v_snap || jsonb_build_object('line_id', v_line, 'wished_qty', public.pc_int(e->>'wished_qty'));
  end loop;
  insert into public.pc_steps (case_id, kind, happened_at, file_name, note, snapshot)
  values (v_id, 'inquiry', coalesce(nullif(p->>'happened_at', '')::timestamptz, now()),
          nullif(p->>'file_name', ''), nullif(btrim(coalesce(p->>'note', '')), ''), v_snap);
  return v_id;
end;
$$;

-- A step on [case_id]: 回答, 返答, 確定, 納品 or a note. p: {case_id, kind,
-- happened_at, file_name, note, lines: [{line_id?, jan_code, maker,
-- product_code, name, available, available_qty, reply_qty, confirmed_qty,
-- delivered_qty, unit_price, note}]}. A line not found is added (the
-- supplier offering something not asked for). A delivery adds to what came
-- in before. Its step id.
create or replace function public.pc_step_record(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_case bigint := nullif(p->>'case_id', '')::bigint;
  v_kind text := coalesce(p->>'kind', '');
  c public.pc_cases;
  e jsonb;
  v_line bigint;
  v_snap jsonb := '[]'::jsonb;
  v_qty integer;
  v_av text;
  v_step bigint;
  v_wished integer;
begin
  if v_kind not in ('answer', 'reply', 'confirm', 'delivery', 'note') then
    raise exception 'pc_step_kind';
  end if;
  if not (case when v_kind = 'delivery' then public.pc_can_receive() else public.pc_can_edit() end) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into c from public.pc_cases where id = v_case for update;
  if c.id is null then
    raise exception 'pc case % not found', v_case;
  end if;
  if c.status = 'closed' then
    raise exception 'pc_case_closed';
  end if;
  for e in select * from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) loop
    v_line := public.pc_line_for(v_case, e);
    if v_line is null then
      if v_kind = 'note' then
        continue;
      end if;
      v_line := public.pc_line_add(v_case, e, v_kind);
    end if;
    if v_kind = 'answer' then
      v_qty := public.pc_int(e->>'available_qty');
      select wished_qty into v_wished from public.pc_lines where id = v_line;
      v_av := case lower(btrim(coalesce(e->>'available', '')))
                when 'yes' then 'yes' when 'no' then 'no' when 'partial' then 'partial'
                else case when v_qty is null then null
                          when v_qty <= 0 then 'no'
                          when v_wished is null or v_qty >= v_wished then 'yes'
                          else 'partial' end
              end;
      update public.pc_lines
         set available = coalesce(v_av, available),
             available_qty = coalesce(v_qty, case when v_av = 'no' then 0 end, available_qty),
             unit_price = coalesce(public.pc_num(e->>'unit_price'), unit_price),
             note = coalesce(nullif(btrim(coalesce(e->>'note', '')), ''), note),
             updated_at = now()
       where id = v_line;
      v_snap := v_snap || jsonb_build_object('line_id', v_line, 'available', v_av, 'available_qty', v_qty,
                                             'unit_price', public.pc_num(e->>'unit_price'));
    elsif v_kind = 'reply' then
      v_qty := public.pc_int(e->>'reply_qty');
      update public.pc_lines set reply_qty = v_qty, updated_at = now() where id = v_line;
      v_snap := v_snap || jsonb_build_object('line_id', v_line, 'reply_qty', v_qty);
    elsif v_kind = 'confirm' then
      v_qty := public.pc_int(e->>'confirmed_qty');
      update public.pc_lines
         set confirmed_qty = v_qty,
             unit_price = coalesce(public.pc_num(e->>'unit_price'), unit_price),
             updated_at = now()
       where id = v_line;
      v_snap := v_snap || jsonb_build_object('line_id', v_line, 'confirmed_qty', v_qty);
    elsif v_kind = 'delivery' then
      v_qty := coalesce(public.pc_int(e->>'delivered_qty'), 0);
      if v_qty = 0 then
        continue;
      end if;
      update public.pc_lines set delivered_qty = coalesce(delivered_qty, 0) + v_qty, updated_at = now()
       where id = v_line;
      v_snap := v_snap || jsonb_build_object('line_id', v_line, 'delivered_qty', v_qty);
    end if;
  end loop;
  insert into public.pc_steps (case_id, kind, happened_at, file_name, note, snapshot)
  values (v_case, v_kind, coalesce(nullif(p->>'happened_at', '')::timestamptz, now()),
          nullif(p->>'file_name', ''), nullif(btrim(coalesce(p->>'note', '')), ''), v_snap)
  returning id into v_step;
  update public.pc_cases set updated_at = now(), updated_by = auth.uid() where id = v_case;
  -- Forward only: 回答 → answered, 返答 → replied, 確定 → confirmed, 納品 → delivered.
  update public.pc_cases
     set status = s.next
    from (select case v_kind when 'answer' then 'answered' when 'reply' then 'replied'
                             when 'confirm' then 'confirmed' when 'delivery' then 'delivered' end as next) s
   where id = v_case and s.next is not null
     and public.pc_status_rank(s.next) > public.pc_status_rank(status);
  return v_step;
end;
$$;

-- The file a step came in (uploaded to procurement-files/<case id>/…).
create or replace function public.pc_step_file(p_step bigint, p_path text, p_name text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_case bigint;
begin
  if not public.pc_can_receive() then
    raise exception 'not permitted';
  end if;
  select case_id into v_case from public.pc_steps where id = p_step;
  if v_case is null then
    raise exception 'pc step % not found', p_step;
  end if;
  if split_part(coalesce(p_path, ''), '/', 1) <> v_case::text then
    raise exception 'pc_file_path';
  end if;
  update public.pc_steps set storage_path = p_path, file_name = coalesce(nullif(p_name, ''), file_name)
   where id = p_step;
  return true;
end;
$$;

-- A line set by hand (id: changed; none: added to [case_id]); removed: off.
create or replace function public.pc_line_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  v_case bigint := nullif(p->>'case_id', '')::bigint;
  v_jan text := nullif(btrim(coalesce(p->>'jan_code', '')), '');
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_id is null then
    if not exists (select 1 from public.pc_cases where id = v_case) then
      raise exception 'pc case % not found', v_case;
    end if;
    v_id := public.pc_line_add(v_case, p, 'inquiry');
  end if;
  update public.pc_lines
     set jan_code = v_jan,
         product_id = (select pr.id from public.products pr where v_jan is not null and pr.jan_code = v_jan limit 1),
         maker = nullif(btrim(coalesce(p->>'maker', '')), ''),
         product_code = nullif(btrim(coalesce(p->>'product_code', '')), ''),
         name = nullif(btrim(coalesce(p->>'name', '')), ''),
         class_code = nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
         wished_qty = public.pc_int(p->>'wished_qty'),
         available = case when p->>'available' in ('yes', 'no', 'partial') then p->>'available' end,
         available_qty = public.pc_int(p->>'available_qty'),
         reply_qty = public.pc_int(p->>'reply_qty'),
         confirmed_qty = public.pc_int(p->>'confirmed_qty'),
         delivered_qty = public.pc_int(p->>'delivered_qty'),
         unit_price = public.pc_num(p->>'unit_price'),
         note = nullif(btrim(coalesce(p->>'note', '')), ''),
         removed = coalesce((p->>'removed')::boolean, false),
         updated_at = now()
   where id = v_id;
  return v_id;
end;
$$;

-- The case's own fields changed (supplier, warehouse, 識別コード, wish date …).
create or replace function public.pc_case_update(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_cases
     set supplier_id = nullif(p->>'supplier_id', '')::bigint,
         supplier_name = coalesce(nullif(btrim(coalesce(p->>'supplier_name', '')), ''),
                                  (select s.name from public.delivery_suppliers s where s.id = nullif(p->>'supplier_id', '')::bigint)),
         warehouse_id = nullif(p->>'warehouse_id', '')::bigint,
         class_code = nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
         wish_date = coalesce(nullif(p->>'wish_date', '')::date, wish_date),
         title = nullif(btrim(coalesce(p->>'title', '')), ''),
         note = nullif(btrim(coalesce(p->>'note', '')), ''),
         updated_at = now(), updated_by = auth.uid()
   where id = nullif(p->>'id', '')::bigint;
  if not found then
    raise exception 'pc case not found';
  end if;
  return true;
end;
$$;

-- 完了 (closed) or open again (back to where its steps had brought it).
create or replace function public.pc_case_set_closed(p_id bigint, p_closed boolean)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_cases
     set status = case when p_closed then 'closed'
                       else coalesce((select case s.kind when 'answer' then 'answered' when 'reply' then 'replied'
                                                         when 'confirm' then 'confirmed' when 'delivery' then 'delivered' end
                                        from public.pc_steps s
                                       where s.case_id = p_id and s.kind in ('answer', 'reply', 'confirm', 'delivery')
                                       order by public.pc_status_rank(case s.kind when 'answer' then 'answered'
                                                  when 'reply' then 'replied' when 'confirm' then 'confirmed'
                                                  else 'delivered' end) desc
                                       limit 1), 'inquiry') end,
         closed_at = case when p_closed then now() end,
         updated_at = now(), updated_by = auth.uid()
   where id = p_id;
  return found;
end;
$$;

-- A line as the screens show it.
create or replace function public.pc_line_json(l public.pc_lines)
returns jsonb language sql stable security definer set search_path = '' as $$
  select to_jsonb(l) || jsonb_build_object(
    'product_name', (select p.name from public.products p where p.id = l.product_id),
    'planned_qty', coalesce((select sum(sl.qty) from public.pc_shipment_lines sl
                               join public.pc_shipments s on s.id = sl.shipment_id
                              where sl.line_id = l.id and s.status = 'planned' and sl.replaced_at is null), 0),
    'stock_qty', coalesce(l.delivered_qty, 0) - l.shipped_qty);
$$;

create or replace function public.pc_case_get(p_id bigint)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  c public.pc_cases;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  select * into c from public.pc_cases where id = p_id;
  if c.id is null then
    raise exception 'pc case % not found', p_id;
  end if;
  return to_jsonb(c) || jsonb_build_object(
    'warehouse_name', (select w.name from public.warehouses w where w.id = c.warehouse_id),
    'source_case_no', (select s.case_no from public.pc_cases s where s.id = c.source_case_id),
    'created_by_name', public.user_display_name(c.created_by),
    'lines', coalesce((select jsonb_agg(public.pc_line_json(l) order by l.line_no)
                         from public.pc_lines l where l.case_id = p_id and not l.removed), '[]'::jsonb),
    'steps', coalesce((select jsonb_agg(to_jsonb(s) || jsonb_build_object('by', public.user_display_name(s.created_by))
                                        order by s.happened_at, s.id)
                         from public.pc_steps s where s.case_id = p_id), '[]'::jsonb));
end;
$$;

-- The cases, newest wish first. p: {status ('open' = all but closed),
-- supplier_id, class_code, delivered_from, delivered_to (the day of a 納品
-- step), q}.
create or replace function public.pc_cases_list(p jsonb default '{}'::jsonb)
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
        select to_jsonb(c) || jsonb_build_object(
                 'warehouse_name', (select w.name from public.warehouses w where w.id = c.warehouse_id),
                 'lines', t.lines, 'wished', t.wished, 'available', t.avail, 'confirmed', t.confirmed,
                 'delivered', t.delivered, 'shipped', t.shipped,
                 'delivered_on', d.last_delivery,
                 'last_step_at', (select max(s.happened_at) from public.pc_steps s where s.case_id = c.id),
                 'days', ((now() at time zone 'Asia/Tokyo')::date - c.wish_date)) as x
          from public.pc_cases c
          cross join lateral (
            select count(*) as lines, sum(l.wished_qty) as wished, sum(l.available_qty) as avail,
                   sum(l.confirmed_qty) as confirmed, sum(l.delivered_qty) as delivered, sum(l.shipped_qty) as shipped
              from public.pc_lines l where l.case_id = c.id and not l.removed) t
          cross join lateral (
            select max((s.happened_at at time zone 'Asia/Tokyo')::date) as last_delivery
              from public.pc_steps s where s.case_id = c.id and s.kind = 'delivery') d
         where (v_status is null or (v_status = 'open' and c.status <> 'closed') or c.status = v_status)
           and (nullif(p->>'supplier_id', '') is null or c.supplier_id = (p->>'supplier_id')::bigint)
           and (v_class is null or c.class_code = v_class
                or exists (select 1 from public.pc_lines l where l.case_id = c.id and l.class_code = v_class))
           and (v_from is null or exists (select 1 from public.pc_steps s where s.case_id = c.id and s.kind = 'delivery'
                                            and (s.happened_at at time zone 'Asia/Tokyo')::date >= v_from))
           and (v_to is null or exists (select 1 from public.pc_steps s where s.case_id = c.id and s.kind = 'delivery'
                                          and (s.happened_at at time zone 'Asia/Tokyo')::date <= v_to))
           and (v_q is null or lower(concat_ws(' ', c.case_no, c.title, c.supplier_name, c.class_code)) like '%' || v_q || '%'
                or exists (select 1 from public.pc_lines l where l.case_id = c.id
                             and lower(concat_ws(' ', l.jan_code, l.maker, l.product_code, l.name)) like '%' || v_q || '%'))
      ) q), '[]'::jsonb);
end;
$$;

-- 再注文: a new inquiry with the lines of [p_id] — as delivered (else as
-- settled, else as wished). Its id.
create or replace function public.pc_case_reorder(p_id bigint, p_wish_date date default null)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  c public.pc_cases;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into c from public.pc_cases where id = p_id;
  if c.id is null then
    raise exception 'pc case % not found', p_id;
  end if;
  return public.pc_case_create(jsonb_build_object(
    'supplier_id', c.supplier_id, 'supplier_name', c.supplier_name, 'warehouse_id', c.warehouse_id,
    'class_code', c.class_code, 'wish_date', coalesce(p_wish_date, (now() at time zone 'Asia/Tokyo')::date),
    'title', c.title, 'source_case_id', c.id,
    'note', '再注文: ' || c.case_no,
    -- What came in, when anything did; else what was settled; else the wish.
    'lines', (select jsonb_agg(jsonb_build_object(
                'jan_code', l.jan_code, 'maker', l.maker, 'product_code', l.product_code, 'name', l.name,
                'class_code', l.class_code, 'wished_qty', q.qty)
                order by l.line_no)
                from public.pc_lines l
                cross join lateral (
                  select case when exists (select 1 from public.pc_lines d where d.case_id = c.id and not d.removed
                                              and coalesce(d.delivered_qty, 0) > 0) then l.delivered_qty
                              when exists (select 1 from public.pc_lines d where d.case_id = c.id and not d.removed
                                              and d.confirmed_qty is not null) then l.confirmed_qty
                              else l.wished_qty end as qty) q
               where l.case_id = c.id and not l.removed and coalesce(q.qty, 0) > 0)));
end;
$$;

-- 35 days (or [p_days]) after the first wish, the lines not yet all out:
-- what was to come (once settled: the settled count, or what came in if
-- more; before: replied, else offered, else wished) more than what left. The supplier's "no" and closed cases
-- left out. Oldest first.
create or replace function public.pc_alerts(p_days integer default 35)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by (x->>'days')::integer desc, x->>'case_no', (x->>'line_no')::integer)
      from (
        select jsonb_build_object(
                 'case_id', c.id, 'case_no', c.case_no, 'supplier_name', c.supplier_name,
                 'class_code', coalesce(l.class_code, c.class_code), 'wish_date', c.wish_date,
                 'days', (now() at time zone 'Asia/Tokyo')::date - c.wish_date,
                 'line_id', l.id, 'line_no', l.line_no, 'jan_code', l.jan_code, 'maker', l.maker,
                 'product_code', l.product_code, 'name', coalesce(l.name, (select p.name from public.products p where p.id = l.product_id)),
                 'target', t.target, 'delivered', coalesce(l.delivered_qty, 0), 'shipped', l.shipped_qty,
                 'status', c.status) as x
          from public.pc_cases c
          join public.pc_lines l on l.case_id = c.id and not l.removed
          -- Settled: what was settled (or came in beyond it); before that:
          -- what was replied, else offered, else wished.
          cross join lateral (
            select case when public.pc_status_rank(c.status) >= public.pc_status_rank('confirmed')
                        then greatest(coalesce(l.delivered_qty, 0), coalesce(l.confirmed_qty, 0))
                        else coalesce(l.reply_qty, l.available_qty, l.wished_qty, 0) end as target) t
         where c.status <> 'closed'
           and c.wish_date is not null
           and c.wish_date <= (now() at time zone 'Asia/Tokyo')::date - greatest(coalesce(p_days, 35), 0)
           and l.available is distinct from 'no'
           and t.target > 0
           and l.shipped_qty < t.target
      ) q), '[]'::jsonb);
end;
$$;

-- The stock each line holds to be shipped: delivered less shipped less what
-- open packing lists already hold (other than [p_except]).
create or replace function public.pc_stock(p_warehouse_id bigint default null, p_class_code text default null,
                                           p_except bigint default null)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by x->>'case_no', (x->>'line_no')::integer)
      from (
        select public.pc_line_json(l) || jsonb_build_object(
                 'case_no', c.case_no, 'supplier_name', c.supplier_name, 'warehouse_id', c.warehouse_id,
                 'case_class_code', c.class_code,
                 'free_qty', coalesce(l.delivered_qty, 0) - l.shipped_qty
                             - coalesce((select sum(sl.qty) from public.pc_shipment_lines sl
                                           join public.pc_shipments s on s.id = sl.shipment_id
                                          where sl.line_id = l.id and s.status = 'planned' and sl.replaced_at is null
                                            and s.id is distinct from p_except), 0)) as x
          from public.pc_lines l
          join public.pc_cases c on c.id = l.case_id
         where not l.removed and coalesce(l.delivered_qty, 0) > l.shipped_qty
           and (p_warehouse_id is null or c.warehouse_id = p_warehouse_id)
           and (nullif(upper(btrim(coalesce(p_class_code, ''))), '') is null
                or coalesce(l.class_code, c.class_code) = upper(btrim(p_class_code)))
      ) q
     where (x->>'free_qty')::integer > 0
        or (p_except is not null and exists (select 1 from public.pc_shipment_lines sl
                                              where sl.shipment_id = p_except and sl.replaced_at is null
                                                and sl.line_id = (x->>'id')::bigint))), '[]'::jsonb);
end;
$$;

-- A packing list (planned shipment) made or changed. p: {id?, warehouse_id,
-- shipped_on, destination, class_code, note, pallets: [{pallet_no, size,
-- weight_kg, note}], lines: [{line_id, pallet_no, qty}]}. Its id.
create or replace function public.pc_shipment_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  e jsonb;
  v_free integer;
  v_line public.pc_lines;
begin
  if not public.pc_can_ship() then
    raise exception 'not permitted: ship.complete required';
  end if;
  if v_id is null then
    insert into public.pc_shipments (warehouse_id, shipped_on, destination, class_code, note)
    values (nullif(p->>'warehouse_id', '')::bigint, nullif(p->>'shipped_on', '')::date,
            nullif(btrim(coalesce(p->>'destination', '')), ''), nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
            nullif(btrim(coalesce(p->>'note', '')), ''))
    returning id into v_id;
    update public.pc_shipments set ship_no = 'SH-' || lpad(v_id::text, 6, '0') where id = v_id;
  else
    if not exists (select 1 from public.pc_shipments where id = v_id and status = 'planned') then
      raise exception 'pc_shipment_not_planned';
    end if;
    update public.pc_shipments
       set warehouse_id = nullif(p->>'warehouse_id', '')::bigint, shipped_on = nullif(p->>'shipped_on', '')::date,
           destination = nullif(btrim(coalesce(p->>'destination', '')), ''),
           class_code = nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
           note = nullif(btrim(coalesce(p->>'note', '')), '')
     where id = v_id;
  end if;
  -- The plan's pallets and lines as they were give way to these (kept, marked replaced).
  update public.pc_pallets set replaced_at = now() where shipment_id = v_id and replaced_at is null;
  update public.pc_shipment_lines set replaced_at = now() where shipment_id = v_id and replaced_at is null;
  for e in select * from jsonb_array_elements(coalesce(p->'pallets', '[]'::jsonb)) loop
    insert into public.pc_pallets (shipment_id, pallet_no, size, weight_kg, note)
    values (v_id, coalesce(public.pc_int(e->>'pallet_no'), 1), nullif(btrim(coalesce(e->>'size', '')), ''),
            public.pc_num(e->>'weight_kg'), nullif(btrim(coalesce(e->>'note', '')), ''))
    on conflict (shipment_id, pallet_no) where replaced_at is null do update
      set size = excluded.size, weight_kg = excluded.weight_kg, note = excluded.note;
  end loop;
  for e in select * from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) loop
    if coalesce(public.pc_int(e->>'qty'), 0) <= 0 then
      continue;
    end if;
    select * into v_line from public.pc_lines where id = nullif(e->>'line_id', '')::bigint;
    if v_line.id is null then
      raise exception 'pc line % not found', e->>'line_id';
    end if;
    insert into public.pc_shipment_lines (shipment_id, pallet_no, line_id, qty)
    values (v_id, coalesce(public.pc_int(e->>'pallet_no'), 1), v_line.id, public.pc_int(e->>'qty'));
  end loop;
  -- No line put out beyond what it holds.
  for v_line in select l.* from public.pc_lines l
                 where l.id in (select line_id from public.pc_shipment_lines
                                 where shipment_id = v_id and replaced_at is null) loop
    v_free := coalesce(v_line.delivered_qty, 0) - v_line.shipped_qty
              - coalesce((select sum(sl.qty) from public.pc_shipment_lines sl
                            join public.pc_shipments s on s.id = sl.shipment_id
                           where sl.line_id = v_line.id and s.status = 'planned' and sl.replaced_at is null), 0);
    if v_free < 0 then
      raise exception 'pc_over_stock %', coalesce(v_line.name, v_line.product_code, v_line.jan_code, v_line.id::text);
    end if;
  end loop;
  return v_id;
end;
$$;

-- 出庫: the packing list goes out — each line's shipped count goes up, and
-- each case gets a 出庫 step (on [p_day], else the planned day, else today).
create or replace function public.pc_shipment_ship(p_id bigint, p_day date default null)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  sh public.pc_shipments;
  v_case bigint;
  v_at timestamptz;
begin
  if not public.pc_can_ship() then
    raise exception 'not permitted: ship.complete required';
  end if;
  select * into sh from public.pc_shipments where id = p_id for update;
  if sh.id is null or sh.status <> 'planned' then
    raise exception 'pc_shipment_not_planned';
  end if;
  if not exists (select 1 from public.pc_shipment_lines where shipment_id = p_id and replaced_at is null) then
    raise exception 'pc_shipment_empty';
  end if;
  -- Today: now; another day: midday of it.
  v_at := case when coalesce(p_day, sh.shipped_on, (now() at time zone 'Asia/Tokyo')::date) = (now() at time zone 'Asia/Tokyo')::date
               then now()
               else (coalesce(p_day, sh.shipped_on)::timestamp + time '12:00') at time zone 'Asia/Tokyo' end;
  update public.pc_lines l
     set shipped_qty = l.shipped_qty + t.qty, updated_at = now()
    from (select line_id, sum(qty) as qty from public.pc_shipment_lines
           where shipment_id = p_id and replaced_at is null group by line_id) t
   where l.id = t.line_id;
  for v_case in select distinct l.case_id from public.pc_shipment_lines sl join public.pc_lines l on l.id = sl.line_id
                 where sl.shipment_id = p_id and sl.replaced_at is null loop
    insert into public.pc_steps (case_id, kind, happened_at, note, snapshot)
    values (v_case, 'shipment', v_at, sh.ship_no || coalesce(' ' || sh.destination, ''),
            (select jsonb_agg(jsonb_build_object('line_id', sl.line_id, 'shipped_qty', sl.qty, 'pallet_no', sl.pallet_no))
               from public.pc_shipment_lines sl join public.pc_lines l on l.id = sl.line_id
              where sl.shipment_id = p_id and sl.replaced_at is null and l.case_id = v_case));
  end loop;
  update public.pc_shipments
     set status = 'shipped', shipped_on = (v_at at time zone 'Asia/Tokyo')::date, shipped_at = now(), shipped_by = auth.uid()
   where id = p_id;
  return true;
end;
$$;

-- A plan not going after all.
create or replace function public.pc_shipment_cancel(p_id bigint)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.pc_can_ship() then
    raise exception 'not permitted: ship.complete required';
  end if;
  update public.pc_shipments set status = 'cancelled' where id = p_id and status = 'planned';
  return found;
end;
$$;

create or replace function public.pc_shipment_json(sh public.pc_shipments)
returns jsonb language sql stable security definer set search_path = '' as $$
  select to_jsonb(sh) || jsonb_build_object(
    'warehouse_name', (select w.name from public.warehouses w where w.id = sh.warehouse_id),
    'by', public.user_display_name(coalesce(sh.shipped_by, sh.created_by)),
    'pallets', coalesce((select jsonb_agg(to_jsonb(pl) order by pl.pallet_no)
                           from public.pc_pallets pl where pl.shipment_id = sh.id and pl.replaced_at is null), '[]'::jsonb),
    'lines', coalesce((select jsonb_agg(jsonb_build_object(
                         'id', sl.id, 'line_id', sl.line_id, 'pallet_no', sl.pallet_no, 'qty', sl.qty,
                         'case_id', l.case_id, 'case_no', c.case_no, 'jan_code', l.jan_code, 'maker', l.maker,
                         'product_code', l.product_code,
                         'name', coalesce(l.name, (select p.name from public.products p where p.id = l.product_id)),
                         'class_code', coalesce(l.class_code, c.class_code))
                         order by sl.pallet_no, c.case_no, l.line_no)
                         from public.pc_shipment_lines sl
                         join public.pc_lines l on l.id = sl.line_id
                         join public.pc_cases c on c.id = l.case_id
                        where sl.shipment_id = sh.id and sl.replaced_at is null), '[]'::jsonb),
    'total_qty', coalesce((select sum(qty) from public.pc_shipment_lines where shipment_id = sh.id and replaced_at is null), 0));
$$;

create or replace function public.pc_shipment_get(p_id bigint)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  sh public.pc_shipments;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  select * into sh from public.pc_shipments where id = p_id;
  if sh.id is null then
    raise exception 'pc shipment % not found', p_id;
  end if;
  return public.pc_shipment_json(sh);
end;
$$;

-- The packing lists, newest first (cancelled ones left out unless asked).
create or replace function public.pc_shipments_list(p_with_cancelled boolean default false)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((select jsonb_agg(public.pc_shipment_json(sh) order by coalesce(sh.shipped_on, sh.created_at::date) desc, sh.id desc)
                     from public.pc_shipments sh
                    where p_with_cancelled or sh.status <> 'cancelled'), '[]'::jsonb);
end;
$$;

-- The dashboard: cases by step, and how many lines are overdue (35 days).
create or replace function public.pc_dashboard(p_days integer default 35)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return jsonb_build_object(
    'by_status', coalesce((select jsonb_object_agg(status, n) from (
                   select status, count(*) as n from public.pc_cases group by status) t), '{}'::jsonb),
    'planned_shipments', (select count(*) from public.pc_shipments where status = 'planned'),
    'stock_lines', (select count(*) from public.pc_lines l join public.pc_cases c on c.id = l.case_id
                     where not l.removed and coalesce(l.delivered_qty, 0) > l.shipped_qty),
    'alerts', jsonb_array_length(public.pc_alerts(p_days)));
end;
$$;

do $$
declare
  f text;
begin
  -- Helpers the functions below use: not to be called on their own.
  foreach f in array array[
    'public.pc_code_key(text)', 'public.pc_status_rank(text)', 'public.pc_line_for(bigint,jsonb)',
    'public.pc_int(text)', 'public.pc_num(text)', 'public.pc_line_add(bigint,jsonb,text)',
    'public.pc_line_json(public.pc_lines)', 'public.pc_shipment_json(public.pc_shipments)'] loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
  foreach f in array array[
    'public.pc_case_create(jsonb)', 'public.pc_step_record(jsonb)', 'public.pc_step_file(bigint,text,text)',
    'public.pc_line_save(jsonb)', 'public.pc_case_update(jsonb)', 'public.pc_case_set_closed(bigint,boolean)',
    'public.pc_case_get(bigint)', 'public.pc_cases_list(jsonb)',
    'public.pc_case_reorder(bigint,date)', 'public.pc_alerts(integer)', 'public.pc_stock(bigint,text,bigint)',
    'public.pc_shipment_save(jsonb)', 'public.pc_shipment_ship(bigint,date)', 'public.pc_shipment_cancel(bigint)',
    'public.pc_shipment_get(bigint)',
    'public.pc_shipments_list(boolean)', 'public.pc_dashboard(integer)'] loop
    execute format('revoke execute on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated, service_role', f);
  end loop;
end $$;
