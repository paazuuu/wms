-- 箱をどのパレットに置くか: which carton of a shipment stands on which
-- pallet, by what is in the carton (its key) → the pallet's number. What is
-- on each pallet stays pc_shipment_lines; this says which of the like
-- cartons is where. Internal: never on the PL.
alter table public.pc_shipments
  add column if not exists carton_pallets jsonb not null default '{}'::jsonb
  check (jsonb_typeof(carton_pallets) = 'object');

do $do$
declare
  v_def text := pg_get_functiondef('public.pc_shipment_save(jsonb)'::regprocedure);
  v_old constant text := E'  end loop;\n  return v_id;\nend;';
begin
  if position('carton_pallets' in v_def) > 0 then
    return;
  end if;
  if (length(v_def) - length(replace(v_def, v_old, ''))) / length(v_old) <> 1 then
    raise exception '0321: pc_shipment_save is not as expected';
  end if;
  -- Only pallets that hold something; not sent (an app from before): as it was.
  execute replace(v_def, v_old, $new$  end loop;
  if jsonb_typeof(p->'carton_pallets') = 'object' then
    update public.pc_shipments
       set carton_pallets = coalesce((
             select jsonb_object_agg(x.key, x.value)
               from jsonb_each(p->'carton_pallets') x
              where jsonb_typeof(x.value) = 'number'
                and exists (select 1 from public.pc_shipment_lines sl
                             where sl.shipment_id = v_id and sl.replaced_at is null and sl.pallet_no::text = x.value #>> '{}')), '{}'::jsonb)
     where id = v_id;
  end if;
  return v_id;
end;$new$);
end;
$do$;
