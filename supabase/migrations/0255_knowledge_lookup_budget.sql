-- 0255: knowledge_lookup within the time a call is given. Each 品番 not known
-- yet is looked for in the catalogs (about 0.2 s each), so a file of 50 or
-- more products ran past the 8 seconds the database allows a call and the
-- whole lookup failed. Now, after 5 seconds, the remaining products are
-- answered from what is known already (the knowledge, the JAN's catalog
-- entries) without the slower search by 品番; the callers also ask a few at
-- a time.
do $$
declare
  v_def text := pg_get_functiondef('public.knowledge_lookup(jsonb)'::regprocedure);
  v_new text;
begin
  v_new := replace(v_def, E'  v_row jsonb;\nbegin', E'  v_row jsonb;\n  v_t0 timestamptz := clock_timestamp();\nbegin');
  v_new := replace(v_new, E'    if v_jan is null and length(v_key) >= 3 then',
                          E'    if v_jan is null and length(v_key) >= 3 and clock_timestamp() - v_t0 < interval ''5 seconds'' then');
  if v_new = v_def or position('v_t0 timestamptz' in v_new) = 0
     or (length(v_new) - length(replace(v_new, 'clock_timestamp() - v_t0', ''))) / length('clock_timestamp() - v_t0') <> 2 then
    raise exception 'knowledge_lookup: not changed as expected';
  end if;
  execute v_new;
end;
$$;
