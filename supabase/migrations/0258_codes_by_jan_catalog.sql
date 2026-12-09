-- 0258: pc_codes_by_jan reads the catalogs right: an entry has no id, and
-- holds the 品番 printed by the JAN (code_text, else code_hint) — taken as
-- the 品番 the catalog gives; failing that, a catalog line that holds both
-- the JAN and the file's 品番 still shows the file is right.
do $$
declare
  v_def text := pg_get_functiondef('public.pc_codes_by_jan(jsonb)'::regprocedure);
  v_new text;
begin
  v_new := replace(v_def,
    E'    select ce.line_text into v_line\n      from public.jan_catalog_entries ce where ce.jan = v_jan\n     order by (length(v_key) >= 4 and public.pc_code_key(ce.line_text) like ''%'' || v_key || ''%'') desc, ce.id limit 1;\n    if v_code is null and v_line is not null',
    E'    select ce.line_text into v_line\n      from public.jan_catalog_entries ce where ce.jan = v_jan\n     order by (length(v_key) >= 4 and public.pc_code_key(ce.line_text) like ''%'' || v_key || ''%'') desc, ce.page_number limit 1;\n    if v_code is null then\n      select coalesce(nullif(btrim(ce.code_text), ''''), nullif(btrim(ce.code_hint), '''')), ''catalog'' into v_code, v_src\n        from public.jan_catalog_entries ce\n       where ce.jan = v_jan and coalesce(nullif(btrim(ce.code_text), ''''), nullif(btrim(ce.code_hint), '''')) is not null\n       order by (public.pc_code_key(coalesce(ce.code_text, ce.code_hint)) = v_key) desc, ce.page_number limit 1;\n    end if;\n    if v_code is null and v_line is not null');
  if v_new = v_def then
    raise exception 'pc_codes_by_jan: not changed as expected';
  end if;
  execute v_new;
end;
$$;
