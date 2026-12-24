-- 0318: 運賃の重さ. What is paid for by weight (by sea or by air) leaves the
-- pallet out: each pallet keeps what the pallet and its wrap weigh
-- (tare_kg, within weight_kg), and whether its weight was put in by hand
-- (kg_set) — else it is reckoned again as goods are moved.
alter table public.pc_pallets
  add column if not exists tare_kg numeric check (tare_kg is null or tare_kg >= 0),
  add column if not exists kg_set boolean;

do $patch$
declare
  d text := pg_get_functiondef('public.pc_shipment_save(jsonb)'::regprocedure);
  a text := 'insert into public.pc_pallets (shipment_id, pallet_no, size, weight_kg, note)';
  b text := 'nullif(btrim(coalesce(e->>''note'', '''')), ''''))' || chr(10) || '    on conflict (shipment_id, pallet_no)';
  c text := 'set size = excluded.size, weight_kg = excluded.weight_kg, note = excluded.note;';
begin
  if position('tare_kg' in d) = 0 then
    if position(a in d) = 0 or position(b in d) = 0 or position(c in d) = 0 then
      raise exception 'pc_shipment_save is not as expected';
    end if;
    d := replace(d, a, 'insert into public.pc_pallets (shipment_id, pallet_no, size, weight_kg, note, tare_kg, kg_set)');
    d := replace(d, b,
      'nullif(btrim(coalesce(e->>''note'', '''')), ''''),' || chr(10)
      || '            case when public.pc_num(e->>''tare_kg'') >= 0 then public.pc_num(e->>''tare_kg'') end,' || chr(10)
      || '            case when jsonb_typeof(e->''kg_set'') = ''boolean'' then (e->>''kg_set'')::boolean end)' || chr(10)
      || '    on conflict (shipment_id, pallet_no)');
    d := replace(d, c, 'set size = excluded.size, weight_kg = excluded.weight_kg, note = excluded.note,' || chr(10)
      || '          tare_kg = excluded.tare_kg, kg_set = excluded.kg_set;');
    execute d;
  end if;
end $patch$;
