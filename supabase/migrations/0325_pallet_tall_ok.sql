-- 高さの上限を超えて積むことを、人が確かめて許可したパレット。
alter table public.pc_pallets
  add column if not exists tall_ok boolean not null default false;
comment on column public.pc_pallets.tall_ok is '高さの上限を超えてよいと、人が確かめて許可した';

do $do$
declare
  v_def text := pg_get_functiondef('public.pc_shipment_save(jsonb)'::regprocedure);
  v_new text;
begin
  if position('tall_ok' in v_def) > 0 then
    return;
  end if;
  v_new := replace(v_def, '(shipment_id, pallet_no, size, weight_kg, note, tare_kg, kg_set)',
                          '(shipment_id, pallet_no, size, weight_kg, note, tare_kg, kg_set, tall_ok)');
  v_new := replace(v_new, $a$case when jsonb_typeof(e->'kg_set') = 'boolean' then (e->>'kg_set')::boolean end)$a$,
                          $a$case when jsonb_typeof(e->'kg_set') = 'boolean' then (e->>'kg_set')::boolean end,
            coalesce(e->'tall_ok' = 'true'::jsonb, false))$a$);
  v_new := replace(v_new, 'tare_kg = excluded.tare_kg, kg_set = excluded.kg_set;',
                          'tare_kg = excluded.tare_kg, kg_set = excluded.kg_set, tall_ok = excluded.tall_ok;');
  if (length(v_new) - length(replace(v_new, 'tall_ok', ''))) / length('tall_ok') <> 4 then
    raise exception '0325: pc_shipment_save is not as expected';
  end if;
  execute v_new;
end;
$do$;
