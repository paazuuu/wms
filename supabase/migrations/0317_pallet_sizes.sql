-- 0317: パレットのサイズの登録 and 段ボールの種類. The pallets one uses are
-- kept with the packing settings (pc_settings 'pallet', key sizes: name,
-- l_cm, w_cm, kg); the usual one is still base_l_cm × base_w_cm, 1100×1100
-- mm when nothing is set. Whoever packs may also keep the kinds of carton
-- (carton_types, 0115).
create or replace function public.packing_settings_save(p jsonb)
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v jsonb := '{}'::jsonb;
  k text;
  lim numeric[];
  v_sizes jsonb;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  for k, lim in select * from (values
      ('max_height_cm', array[40, 300]::numeric[]), ('base_l_cm', array[30, 300]::numeric[]), ('base_w_cm', array[30, 300]::numeric[]),
      ('deck_cm', array[0, 50]::numeric[]), ('max_kg', array[10, 5000]::numeric[]), ('pallet_kg', array[0, 100]::numeric[]),
      ('wrap_kg', array[0, 20]::numeric[]), ('packing_kg', array[0, 20]::numeric[]), ('board_kg_m2', array[0.1, 3]::numeric[])) x(k, lim) loop
    if jsonb_typeof(p->k) = 'number' and (p->>k)::numeric between lim[1] and lim[2] then
      v := v || jsonb_build_object(k, (p->>k)::numeric);
    end if;
  end loop;
  if jsonb_typeof(p->'sizes') = 'array' then
    -- Each with a length and a width that can be a pallet's; 30 at most.
    select coalesce(jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
             'name', left(public.tidy_text(e->>'name'), 40),
             'l_cm', (e->>'l_cm')::numeric, 'w_cm', (e->>'w_cm')::numeric,
             'kg', case when jsonb_typeof(e->'kg') = 'number' and (e->>'kg')::numeric between 0 and 100 then (e->>'kg')::numeric end)) order by n), '[]'::jsonb)
      into v_sizes
      from jsonb_array_elements(p->'sizes') with ordinality x(e, n)
     where n <= 30
       and case when jsonb_typeof(e->'l_cm') = 'number' and jsonb_typeof(e->'w_cm') = 'number'
                then (e->>'l_cm')::numeric between 30 and 300 and (e->>'w_cm')::numeric between 30 and 300 else false end;
  else
    -- An app that does not know of them: kept as they are.
    select s.value->'sizes' into v_sizes from public.pc_settings s where s.key = 'pallet';
  end if;
  if v_sizes is not null then
    v := v || jsonb_build_object('sizes', v_sizes);
  end if;
  insert into public.pc_settings (key, value, updated_at, updated_by) values ('pallet', v, now(), auth.uid())
  on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = auth.uid();
  return v;
end $function$;

do $patch$
declare
  d text := pg_get_functiondef('public.save_carton_type(jsonb)'::regprocedure);
  a text := 'if not (public.has_permission(''pack.complete'') or public.has_permission(''product.manage'')) then';
begin
  if position('packing_ai_can_edit' in d) = 0 then
    if position(a in d) = 0 then
      raise exception 'save_carton_type is not as expected';
    end if;
    execute replace(d, a, 'if not (public.has_permission(''pack.complete'') or public.has_permission(''product.manage'') or public.packing_ai_can_edit()) then');
  end if;
end $patch$;
