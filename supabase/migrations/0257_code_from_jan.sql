-- 0257: 品番（JANから）. When a file gives a JAN, the 品番 that JAN belongs to
-- is looked up — what the system knows first (the knowledge, what the web
-- gave before, suppliers' codes, past orders, a catalog line holding the
-- JAN and the 品番), then the web — and kept beside the line, as 「JAN（品番
-- から）」 is: so a line whose 品番 the web does not know is still shown to be
-- right by its JAN, and one whose JAN belongs to another 品番 is shown.

alter table public.pc_order_lines
  add column if not exists code_found text,
  add column if not exists code_found_source text,
  add column if not exists code_found_url text;
alter table public.pc_lines
  add column if not exists code_found text,
  add column if not exists code_found_source text,
  add column if not exists code_found_url text;

-- The 品番 of each JAN, from what is known here. p: [{key, jan, code}] →
-- [{key, code, name, maker, source, match, catalog_line}]; match: the
-- file's 品番 (code) is the one found (same) or written in the same catalog
-- line as the JAN.
create or replace function public.pc_codes_by_jan(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  e jsonb;
  v_jan text;
  v_key text;
  v_out jsonb := '[]'::jsonb;
  v_code text;
  v_name text;
  v_maker text;
  v_src text;
  v_line text;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for e in select value from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 300 loop
    v_jan := nullif(regexp_replace(coalesce(e->>'jan', ''), '[^0-9]', '', 'g'), '');
    v_key := public.pc_code_key(e->>'code');
    v_code := null; v_name := null; v_maker := null; v_src := null; v_line := null;
    if v_jan is null then
      v_out := v_out || jsonb_build_object('key', e->'key', 'miss', 'no_jan');
      continue;
    end if;
    select k.code, k.name, k.maker, 'knowledge' into v_code, v_name, v_maker, v_src
      from public.product_knowledge k where k.jan = v_jan and not k.archived and coalesce(k.code, '') <> ''
     order by (k.code_key = v_key) desc, k.verified desc, k.updated_at desc limit 1;
    if v_code is null then
      select c.code, c.product_name, c.maker, 'web' into v_code, v_name, v_maker, v_src
        from public.code_jan_lookups c where c.jan = v_jan and coalesce(c.code, '') <> ''
       order by (c.code_key = v_key) desc, c.looked_at desc limit 1;
    end if;
    if v_code is null then
      select coalesce(nullif(s.supplier_model_number, ''), s.supplier_code), s.supplier_name, s.supplier_maker, 'supplier'
        into v_code, v_name, v_maker, v_src
        from public.supplier_product_names s
       where s.supplier_jan_code = v_jan and coalesce(nullif(s.supplier_model_number, ''), s.supplier_code, '') <> ''
       order by s.last_seen_at desc nulls last limit 1;
    end if;
    if v_code is null then
      select l.product_code, l.name, l.maker, 'order' into v_code, v_name, v_maker, v_src
        from public.pc_lines l where l.jan_code = v_jan and coalesce(l.product_code, '') <> '' and not l.removed
       order by l.id desc limit 1;
    end if;
    -- A maker's catalog line holding the JAN: it shows the 品番 written by it.
    select ce.line_text into v_line
      from public.jan_catalog_entries ce where ce.jan = v_jan
     order by (length(v_key) >= 4 and public.pc_code_key(ce.line_text) like '%' || v_key || '%') desc, ce.id limit 1;
    if v_code is null and v_line is not null and length(v_key) >= 4 and public.pc_code_key(v_line) like '%' || v_key || '%' then
      v_code := e->>'code';
      v_src := 'catalog';
    end if;
    if v_name is null then
      select pr.name into v_name from public.products pr where pr.jan_code = v_jan order by pr.id limit 1;
    end if;
    v_out := v_out || jsonb_strip_nulls(jsonb_build_object(
      'key', e->'key', 'code', v_code, 'name', v_name, 'maker', v_maker, 'source', v_src,
      'catalog_line', left(v_line, 200),
      'match', case when v_code is null then null
                    when public.pc_code_key(v_code) = v_key then 'same'
                    when length(v_key) >= 4 and (public.pc_code_key(v_code) like '%' || v_key || '%'
                                                 or v_key like '%' || public.pc_code_key(v_code) || '%') then 'similar'
                    else 'different' end,
      'miss', case when v_code is null then 'not_found' end));
  end loop;
  return v_out;
end;
$$;
grant execute on function public.pc_codes_by_jan(jsonb) to authenticated;
revoke execute on function public.pc_codes_by_jan(jsonb) from public, anon;

-- The 品番 found from the JAN kept with the line, as the JAN found is.
do $$
declare
  v_def text;
  v_new text;
begin
  -- pc_order_create: the order's lines, and what each case is given.
  v_def := pg_get_functiondef('public.pc_order_create(jsonb)'::regprocedure);
  v_new := replace(v_def, 'wished_qty, note, jan_found, jan_found_source, jan_found_url)',
                          'wished_qty, note, jan_found, jan_found_source, jan_found_url, code_found, code_found_source, code_found_url)');
  v_new := replace(v_new, E'nullif(btrim(coalesce(e->>''jan_found_source'', '''')), ''''), nullif(btrim(coalesce(e->>''jan_found_url'', '''')), ''''));',
                          E'nullif(btrim(coalesce(e->>''jan_found_source'', '''')), ''''), nullif(btrim(coalesce(e->>''jan_found_url'', '''')), ''''),\n            nullif(btrim(coalesce(e->>''code_found'', '''')), ''''), nullif(btrim(coalesce(e->>''code_found_source'', '''')), ''''),\n            nullif(btrim(coalesce(e->>''code_found_url'', '''')), ''''));');
  v_new := replace(v_new, E'''jan_found_url'', ol.jan_found_url)',
                          E'''jan_found_url'', ol.jan_found_url, ''code_found'', ol.code_found,\n                                        ''code_found_source'', ol.code_found_source, ''code_found_url'', ol.code_found_url)');
  if v_new = v_def or (length(v_new) - length(replace(v_new, 'code_found_url', ''))) / length('code_found_url') <> 4 then
    raise exception 'pc_order_create: not changed as expected';
  end if;
  execute v_new;

  -- pc_order_add_supplier: a supplier added later is given the same.
  v_def := pg_get_functiondef('public.pc_order_add_supplier'::regproc);
  v_new := replace(v_def, E'''jan_found_url'', ol.jan_found_url)',
                          E'''jan_found_url'', ol.jan_found_url, ''code_found'', ol.code_found,\n                                      ''code_found_source'', ol.code_found_source, ''code_found_url'', ol.code_found_url)');
  if v_new = v_def then
    raise exception 'pc_order_add_supplier: not changed as expected';
  end if;
  execute v_new;

  -- pc_line_add: a case's new line keeps it.
  v_def := pg_get_functiondef('public.pc_line_add'::regproc);
  v_new := replace(v_def, 'order_line_id, jan_found, jan_found_source, jan_found_url)',
                          'order_line_id, jan_found, jan_found_source, jan_found_url, code_found, code_found_source, code_found_url)');
  v_new := replace(v_new, E'nullif(btrim(coalesce(e->>''jan_found_url'', '''')), ''''))',
                          E'nullif(btrim(coalesce(e->>''jan_found_url'', '''')), ''''),\n          nullif(btrim(coalesce(e->>''code_found'', '''')), ''''), nullif(btrim(coalesce(e->>''code_found_source'', '''')), ''''),\n          nullif(btrim(coalesce(e->>''code_found_url'', '''')), ''''))');
  if v_new = v_def or (length(v_new) - length(replace(v_new, 'code_found_url', ''))) / length('code_found_url') <> 2 then
    raise exception 'pc_line_add: not changed as expected';
  end if;
  execute v_new;

  -- pc_step_record: a step that found it for a line there is.
  v_def := pg_get_functiondef('public.pc_step_record'::regproc);
  v_new := replace(v_def, E'    if nullif(btrim(coalesce(e->>''name_en'', '''')), '''') is not null then',
                          E'    if nullif(btrim(coalesce(e->>''code_found'', '''')), '''') is not null then\n      update public.pc_lines\n         set code_found = btrim(e->>''code_found''),\n             code_found_source = nullif(btrim(coalesce(e->>''code_found_source'', '''')), ''''),\n             code_found_url = nullif(btrim(coalesce(e->>''code_found_url'', '''')), '''')\n       where id = v_line;\n    end if;\n    if nullif(btrim(coalesce(e->>''name_en'', '''')), '''') is not null then');
  if v_new = v_def then
    raise exception 'pc_step_record: not changed as expected';
  end if;
  execute v_new;
end;
$$;
