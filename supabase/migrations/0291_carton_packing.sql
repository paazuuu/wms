-- 0291: 梱包材 per product (only some need it): a carton weighs the products
-- (the knowledge's weight × 入数) + the empty carton (tare_kg) + its
-- packing (packing_kg, none unless put in). pc_carton_learn takes
-- 'packing' too (0 takes it away).
alter table public.pc_carton_facts add column if not exists packing_kg numeric;

do $$
declare
  d text := pg_get_functiondef('public.pc_carton_learn(jsonb)'::regprocedure);
  n text;
  a1 text := '  l numeric; w numeric; h numeric; kg numeric; tare numeric;';
  a2 text := '    continue when pcs is null and l is null and kg is null and tare is null;';
  a3 text := '      updated_at = now();';
begin
  if (length(d) - length(replace(d, a1, ''))) / length(a1) <> 1
     or (length(d) - length(replace(d, a2, ''))) / length(a2) <> 1
     or (length(d) - length(replace(d, a3, ''))) / length(a3) <> 1 then
    raise exception 'pc_carton_learn is not as expected';
  end if;
  n := replace(d, a1, a1 || E'\n  pk numeric;');
  n := replace(n, a2, E'    pk := case when (e->>''packing'') ~ ''^\\d+(\\.\\d+)?$'' and (e->>''packing'')::numeric between 0 and 50 then (e->>''packing'')::numeric end;\n'
    || replace(a2, 'tare is null;', 'tare is null and pk is null;'));
  n := replace(n, a3, E'      packing_kg = case when pk is null then f.packing_kg when pk = 0 then null else pk end,\n' || a3);
  -- A new row keeps it too.
  n := replace(n, 'dims_from, kg_from, tare_kg, tare_from)', 'dims_from, kg_from, tare_kg, tare_from, packing_kg)');
  n := replace(n, 'tare, case when tare is not null then src end)', 'tare, case when tare is not null then src end, nullif(pk, 0))');
  if n not like '%nullif(pk, 0))%' or n not like '%tare_from, packing_kg)%' then
    raise exception 'pc_carton_learn insert not changed';
  end if;
  execute n;
end $$;

-- The lookup gives it too.
do $$
declare
  d text := pg_get_functiondef('public.packing_carton_facts(text[])'::regprocedure);
  a text := '''tare'', f.tare_kg, ''tare_from'', f.tare_from));';
begin
  if (length(d) - length(replace(d, a, ''))) / length(a) <> 1 then
    raise exception 'packing_carton_facts is not as expected';
  end if;
  execute replace(d, a, '''tare'', f.tare_kg, ''tare_from'', f.tare_from, ''packing'', f.packing_kg));');
end $$;
