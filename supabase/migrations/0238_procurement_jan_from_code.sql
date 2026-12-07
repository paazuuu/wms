-- 品番を基準にしたJANの確認 (0238): a file's JAN can be wrong, so the 品番 is
-- what a line is known by. For each line read, the JAN its 品番 has is looked
-- for — our products (sku), the codes suppliers use, what a person confirmed
-- before, the makers' catalogs, and (by the AI, on the web) the maker's site
-- and large shops — and kept beside the JAN the file gave (jan_found). Where
-- the two differ, the line is shown as wrong.
--
-- * jan_found / jan_found_source ('library', 'supplier', 'history',
--   'catalog', 'web') / jan_found_url on the order's lines and the cases'.
-- * The lookups (jans_by_code, and keeping what the web gave: code_jan_save)
--   are open to those who see / manage orders too.

alter table public.pc_lines add column if not exists jan_found text;
alter table public.pc_lines add column if not exists jan_found_source text;
alter table public.pc_lines add column if not exists jan_found_url text;
alter table public.pc_order_lines add column if not exists jan_found text;
alter table public.pc_order_lines add column if not exists jan_found_source text;
alter table public.pc_order_lines add column if not exists jan_found_url text;

do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.jans_by_code(jsonb)'::regprocedure);
  n := replace(d, $a$  if not (public.has_permission('inventory.adjust') or public.has_permission('product.view')
          or public.has_permission('product.manage')) then$a$,
  $b$  if not (public.has_permission('inventory.adjust') or public.has_permission('product.view')
          or public.has_permission('product.manage') or public.pc_can_view()) then$b$);
  if n = d then raise exception 'jans_by_code: permission not found'; end if;
  execute n;

  d := pg_get_functiondef('public.code_jan_save(jsonb)'::regprocedure);
  n := replace(d, $a$  if not (public.has_permission('inventory.adjust') or public.has_permission('product.manage')) then$a$,
  $b$  if not (public.has_permission('inventory.adjust') or public.has_permission('product.manage') or public.pc_can_edit()) then$b$);
  if n = d then raise exception 'code_jan_save: permission not found'; end if;
  execute n;

  -- A new line keeps the JAN found for its 品番.
  d := pg_get_functiondef('public.pc_line_add(bigint,jsonb,text)'::regprocedure);
  n := replace(replace(d,
    $a$wished_qty, added_at_step, note, name_en, order_line_id)$a$,
    $b$wished_qty, added_at_step, note, name_en, order_line_id, jan_found, jan_found_source, jan_found_url)$b$),
    $a$          nullif(e->>'order_line_id', '')::bigint)
  returning id into v_id;$a$,
    $b$          nullif(e->>'order_line_id', '')::bigint,
          nullif(regexp_replace(coalesce(e->>'jan_found', ''), '[^0-9]', '', 'g'), ''),
          nullif(btrim(coalesce(e->>'jan_found_source', '')), ''),
          nullif(btrim(coalesce(e->>'jan_found_url', '')), ''))
  returning id into v_id;$b$);
  if n = d or position('jan_found, jan_found_source, jan_found_url)' in n) = 0 or position($c$e->>'jan_found_url'$c$ in n) = 0 then
    raise exception 'pc_line_add: columns not found';
  end if;
  execute n;

  -- A step's line read from a file brings the JAN found for its 品番.
  d := pg_get_functiondef('public.pc_step_record(jsonb)'::regprocedure);
  n := replace(d, $a$    if nullif(btrim(coalesce(e->>'name_en', '')), '') is not null then$a$,
  $b$    if nullif(regexp_replace(coalesce(e->>'jan_found', ''), '[^0-9]', '', 'g'), '') is not null then
      update public.pc_lines
         set jan_found = regexp_replace(e->>'jan_found', '[^0-9]', '', 'g'),
             jan_found_source = nullif(btrim(coalesce(e->>'jan_found_source', '')), ''),
             jan_found_url = nullif(btrim(coalesce(e->>'jan_found_url', '')), '')
       where id = v_line;
    end if;
    if nullif(btrim(coalesce(e->>'name_en', '')), '') is not null then$b$);
  if n = d then raise exception 'pc_step_record: name_en branch not found'; end if;
  execute n;

  -- An order's lines keep it, and pass it to each supplier's case.
  d := pg_get_functiondef('public.pc_order_create(jsonb)'::regprocedure);
  n := replace(replace(replace(d,
    $a$    insert into public.pc_order_lines (order_id, line_no, jan_code, maker, product_code, name, name_en, class_code,
                                       wished_qty, note)
    values (v_id, i, $a$,
    $b$    insert into public.pc_order_lines (order_id, line_no, jan_code, maker, product_code, name, name_en, class_code,
                                       wished_qty, note, jan_found, jan_found_source, jan_found_url)
    values (v_id, i, $b$),
    $a$            public.pc_int(e->>'wished_qty'), nullif(btrim(coalesce(e->>'note', '')), ''));$a$,
    $b$            public.pc_int(e->>'wished_qty'), nullif(btrim(coalesce(e->>'note', '')), ''),
            nullif(regexp_replace(coalesce(e->>'jan_found', ''), '[^0-9]', '', 'g'), ''),
            nullif(btrim(coalesce(e->>'jan_found_source', '')), ''), nullif(btrim(coalesce(e->>'jan_found_url', '')), ''));$b$),
    $a$                                        'class_code', ol.class_code, 'wished_qty', ol.wished_qty, 'note', ol.note)$a$,
    $b$                                        'class_code', ol.class_code, 'wished_qty', ol.wished_qty, 'note', ol.note,
                                        'jan_found', ol.jan_found, 'jan_found_source', ol.jan_found_source,
                                        'jan_found_url', ol.jan_found_url)$b$);
  if n = d or position('note, jan_found, jan_found_source, jan_found_url)' in n) = 0
     or position($c$'jan_found', ol.jan_found$c$ in n) = 0 or position($c$e->>'jan_found_url'$c$ in n) = 0 then
    raise exception 'pc_order_create: anchors not found';
  end if;
  execute n;

  d := pg_get_functiondef('public.pc_order_add_supplier(jsonb)'::regprocedure);
  n := replace(d, $a$                                      'class_code', ol.class_code, 'wished_qty', ol.wished_qty, 'note', ol.note)$a$,
  $b$                                      'class_code', ol.class_code, 'wished_qty', ol.wished_qty, 'note', ol.note,
                                      'jan_found', ol.jan_found, 'jan_found_source', ol.jan_found_source,
                                      'jan_found_url', ol.jan_found_url)$b$);
  if n = d then raise exception 'pc_order_add_supplier: lines not found'; end if;
  execute n;
end $$;

-- A line's JAN set from the one found for its 品番 (a correction: kept with
-- what it was, as pc_line_save keeps it). The line's id.
create or replace function public.pc_line_take_found_jan(p_id bigint, p_note text default null)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  l public.pc_lines;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into l from public.pc_lines where id = p_id;
  if l.id is null or l.jan_found is null then
    raise exception 'pc_no_found_jan';
  end if;
  return public.pc_line_save((public.pc_line_json(l) - 'product_name' - 'planned_qty' - 'stock_qty')
    || jsonb_build_object('jan_code', l.jan_found,
                          'change_note', coalesce(nullif(btrim(coalesce(p_note, '')), ''), '品番から見つけたJANに修正')));
end;
$$;
grant execute on function public.pc_line_take_found_jan(bigint, text) to authenticated, service_role;
revoke execute on function public.pc_line_take_found_jan(bigint, text) from public, anon;
