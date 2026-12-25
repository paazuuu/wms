-- 3Dの積み付け: where each carton stands on its pallet, by the carton's key
-- (as in carton_pallets) → [pallet, x, y, z, turned], in centimetres from
-- the pallet's corner. Only for our own look at it: never on the PL.
alter table public.pc_shipments
  add column if not exists carton_stack jsonb not null default '{}'::jsonb
  check (jsonb_typeof(carton_stack) = 'object');

do $do$
declare
  v_def text := pg_get_functiondef('public.pc_shipment_save(jsonb)'::regprocedure);
  v_old constant text := E'  return v_id;\nend;';
begin
  if position('carton_stack' in v_def) > 0 then
    return;
  end if;
  if (length(v_def) - length(replace(v_def, v_old, ''))) / length(v_old) <> 1 then
    raise exception '0324: pc_shipment_save is not as expected';
  end if;
  -- Only five numbers each; not sent (an app from before): as it was.
  execute replace(v_def, v_old, $new$  if jsonb_typeof(p->'carton_stack') = 'object' then
    update public.pc_shipments
       set carton_stack = coalesce((
             select jsonb_object_agg(x.key, x.value)
               from jsonb_each(p->'carton_stack') x
              where jsonb_typeof(x.value) = 'array'
                and jsonb_array_length(case when jsonb_typeof(x.value) = 'array' then x.value else '[]'::jsonb end) = 5
                and not jsonb_path_exists(x.value, '$[*] ? (@.type() != "number")')), '{}'::jsonb)
     where id = v_id;
  end if;
  return v_id;
end;$new$);
end;
$do$;
