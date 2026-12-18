-- 0290: 箱の実績 learnt as it is found. Where each part came from:
--   dims_from (入数・箱サイズ): 'pl' past packing lists, 'web' the maker's
--     catalog or site (found in the 下調べ after an order), 'measured' put in
--     by hand at packing, with the cartons there.
--   kg_from (箱の重さ): 'pl_ratio' (the past lists split a carton's weight
--     by ratio: for reference only), 'web', 'measured', 'piece' (one piece's
--     weight from the knowledge × 入数).
--   tare_kg (ダンボールだけの重さ, the empty carton): put in by hand
--     ('measured'), or found with the carton ('web'); when there is none it is
--     estimated from the carton's size (board area × kg per m²).
-- A carton weighs: one piece (the knowledge, which is right) × 入数 + the
-- empty carton + the packing material (梱包材, pc_settings 'pallet').
-- What is trusted more is not overwritten by what is trusted less:
-- measured > web > pl (pl_ratio last for the weight).
alter table public.pc_carton_facts add column if not exists dims_from text not null default 'pl';
alter table public.pc_carton_facts add column if not exists kg_from text;
alter table public.pc_carton_facts add column if not exists tare_kg numeric;
alter table public.pc_carton_facts add column if not exists tare_from text;
update public.pc_carton_facts set kg_from = 'pl_ratio' where kg is not null and kg_from is null;

create or replace function public.pc_carton_rank(p text) returns integer
language sql immutable set search_path to '' as $$
  select case p when 'measured' then 3 when 'web' then 2 when 'piece' then 1 when 'pl' then 1 else 0 end
$$;

-- Learnt: [{code, pcs, l, w, h, kg, from: web|measured}]; the number kept.
create or replace function public.pc_carton_learn(p jsonb)
returns integer language plpgsql security definer set search_path to '' as $$
declare
  e jsonb;
  k text;
  src text;
  pcs integer;
  l numeric; w numeric; h numeric; kg numeric; tare numeric;
  n integer := 0;
begin
  if not (public.pc_can_view() or public.packing_ai_can_edit()) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for e in select value from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 300 loop
    k := public.pc_carton_key(e->>'code');
    continue when k is null or length(k) < 3;
    src := case when e->>'from' = 'measured' then 'measured' else 'web' end;
    pcs := case when (e->>'pcs') ~ '^\d+$' and (e->>'pcs')::integer between 1 and 100000 then (e->>'pcs')::integer end;
    l := case when (e->>'l') ~ '^\d+(\.\d+)?$' and (e->>'l')::numeric between 1 and 300 then (e->>'l')::numeric end;
    w := case when (e->>'w') ~ '^\d+(\.\d+)?$' and (e->>'w')::numeric between 1 and 300 then (e->>'w')::numeric end;
    h := case when (e->>'h') ~ '^\d+(\.\d+)?$' and (e->>'h')::numeric between 1 and 300 then (e->>'h')::numeric end;
    kg := case when (e->>'kg') ~ '^\d+(\.\d+)?$' and (e->>'kg')::numeric between 0.01 and 1000 then (e->>'kg')::numeric end;
    tare := case when (e->>'tare') ~ '^\d+(\.\d+)?$' and (e->>'tare')::numeric between 0.01 and 50 then (e->>'tare')::numeric end;
    continue when pcs is null and l is null and kg is null and tare is null;
    insert into public.pc_carton_facts as f (code_key, family_key, product_code, pcs_per_carton, l_cm, w_cm, h_cm, kg, seen, source,
                                             dims_from, kg_from, tare_kg, tare_from)
    values (k, public.pc_carton_family(e->>'code'), e->>'code', pcs, l, w, h, kg, 1,
            case src when 'measured' then '出荷時に入れた値' else 'カタログ・Web（下調べ）' end,
            src, case when kg is not null then src end, tare, case when tare is not null then src end)
    on conflict (code_key) do update set
      pcs_per_carton = case when excluded.pcs_per_carton is not null and public.pc_carton_rank(src) >= public.pc_carton_rank(f.dims_from)
                            then excluded.pcs_per_carton else f.pcs_per_carton end,
      l_cm = case when excluded.l_cm is not null and w is not null and h is not null and public.pc_carton_rank(src) >= public.pc_carton_rank(f.dims_from)
                  then excluded.l_cm else f.l_cm end,
      w_cm = case when excluded.l_cm is not null and w is not null and h is not null and public.pc_carton_rank(src) >= public.pc_carton_rank(f.dims_from)
                  then excluded.w_cm else f.w_cm end,
      h_cm = case when excluded.l_cm is not null and w is not null and h is not null and public.pc_carton_rank(src) >= public.pc_carton_rank(f.dims_from)
                  then excluded.h_cm else f.h_cm end,
      dims_from = case when (excluded.pcs_per_carton is not null or excluded.l_cm is not null)
                            and public.pc_carton_rank(src) >= public.pc_carton_rank(f.dims_from) then src else f.dims_from end,
      kg = case when excluded.kg is not null and (f.kg_from is null or f.kg_from = 'pl_ratio'
                     or public.pc_carton_rank(src) >= public.pc_carton_rank(f.kg_from)) then excluded.kg else f.kg end,
      kg_from = case when excluded.kg is not null and (f.kg_from is null or f.kg_from = 'pl_ratio'
                          or public.pc_carton_rank(src) >= public.pc_carton_rank(f.kg_from)) then src else f.kg_from end,
      tare_kg = case when excluded.tare_kg is not null and public.pc_carton_rank(src) >= public.pc_carton_rank(f.tare_from)
                     then excluded.tare_kg else f.tare_kg end,
      tare_from = case when excluded.tare_kg is not null and public.pc_carton_rank(src) >= public.pc_carton_rank(f.tare_from)
                       then src else f.tare_from end,
      updated_at = now();
    n := n + 1;
  end loop;
  return n;
end $$;
revoke all on function public.pc_carton_learn(jsonb) from public, anon;
grant execute on function public.pc_carton_learn(jsonb) to authenticated, service_role;

-- The lookup says where the parts came from too.
create or replace function public.packing_carton_facts(p_codes text[])
returns jsonb language plpgsql stable security definer set search_path to '' as $$
declare
  v_out jsonb := '{}'::jsonb;
  c text;
  f record;
  m text;
begin
  if not (public.pc_can_view() or public.packing_ai_can_edit()) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  foreach c in array coalesce(p_codes, '{}'::text[]) loop
    continue when public.pc_carton_key(c) is null or v_out ? c;
    m := 'exact';
    select * into f from public.pc_carton_facts where code_key = public.pc_carton_key(c);
    if not found then
      m := 'family';
      select * into f from public.pc_carton_facts
       where family_key = public.pc_carton_family(c) and public.pc_carton_family(c) is not null
       order by public.pc_carton_rank(dims_from) desc, seen desc, code_key limit 1;
    end if;
    continue when not found;
    v_out := v_out || jsonb_build_object(c, jsonb_build_object(
      'pcs', f.pcs_per_carton, 'l', f.l_cm, 'w', f.w_cm, 'h', f.h_cm, 'kg', f.kg, 'seen', f.seen,
      'match', m, 'from', f.product_code, 'dims_from', f.dims_from, 'kg_from', f.kg_from,
      'tare', f.tare_kg, 'tare_from', f.tare_from));
  end loop;
  return v_out;
end $$;

-- The pallet and packing settings (pc_settings 'pallet'), saved by those
-- who pack: {max_height_cm, base_l_cm, base_w_cm, deck_cm, max_kg,
-- pallet_kg (the pallet itself), wrap_kg (wrap and bands, per pallet),
-- packing_kg (梱包材 per carton), board_kg_m2 (the board's weight per m², to
-- estimate an empty carton)}. Only numbers in range are kept.
create or replace function public.packing_settings_save(p jsonb)
returns jsonb language plpgsql security definer set search_path to '' as $$
declare
  v jsonb := '{}'::jsonb;
  k text;
  lim numeric[];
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
  insert into public.pc_settings (key, value, updated_at, updated_by) values ('pallet', v, now(), auth.uid())
  on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = auth.uid();
  return v;
end $$;
revoke all on function public.packing_settings_save(jsonb) from public, anon;
grant execute on function public.packing_settings_save(jsonb) to authenticated, service_role;
