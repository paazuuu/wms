-- 総重量にパレットを含めるか: chosen for each shipment on its screen
-- (without at first: freight is not paid for the pallets). The PL and the
-- INV go by the cartons either way.
alter table public.pc_shipments
  add column if not exists weight_with_pallets boolean not null default false;

do $do$
declare
  v_def text := pg_get_functiondef('public.pc_shipment_save(jsonb)'::regprocedure);
  v_old constant text := E'  return v_id;\nend;';
begin
  if position('weight_with_pallets' in v_def) > 0 then
    return;
  end if;
  if (length(v_def) - length(replace(v_def, v_old, ''))) / length(v_old) <> 1 then
    raise exception '0323: pc_shipment_save is not as expected';
  end if;
  -- Not sent (an app from before): as it was.
  execute replace(v_def, v_old, $new$  if jsonb_typeof(p->'weight_with_pallets') = 'boolean' then
    update public.pc_shipments
       set weight_with_pallets = (p->>'weight_with_pallets')::boolean
     where id = v_id;
  end if;
  return v_id;
end;$new$);
end;
$do$;
