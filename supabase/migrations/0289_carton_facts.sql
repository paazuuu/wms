-- 0289: 箱の実績 (carton facts) learnt from past packing lists: for each 品番,
-- how many pieces went in one carton (入数), the carton's size (cm) and
-- weight (kg), how often it was seen. The packing AI estimates cartons,
-- volume and each pallet's height from them, to keep pallets low.
-- Rows are learnt from the PLs of step ⑦ (参考ファィル) and later from the
-- packing lists people keep.
create table if not exists public.pc_carton_facts (
  code_key       text primary key,
  family_key     text,
  product_code   text,
  pcs_per_carton integer,
  l_cm           numeric,
  w_cm           numeric,
  h_cm           numeric,
  kg             numeric,
  seen           integer not null default 1,
  source         text,
  updated_at     timestamptz not null default now()
);
alter table public.pc_carton_facts enable row level security;
create index if not exists pc_carton_facts_family on public.pc_carton_facts (family_key);

-- The keys a 品番 is matched by: the whole of it (letters and digits only),
-- and its series (without the last part after - . # or a space).
create or replace function public.pc_carton_key(p text) returns text
language sql immutable set search_path to '' as $$
  select nullif(regexp_replace(upper(normalize(coalesce(p, ''), NFKC)), '[^A-Z0-9]', '', 'g'), '')
$$;
create or replace function public.pc_carton_family(p text) returns text
language sql immutable set search_path to '' as $$
  select case when length(k) >= 3 then k end
    from (select public.pc_carton_key(substring(upper(normalize(coalesce(p, ''), NFKC)) from '^(.*)[-.#\s][^-.#\s]+$')) as k) x
$$;

-- What is known of each 品番 asked: {code: {pcs, l, w, h, kg, seen, match}},
-- match 'exact', or 'family' (another of the same series, the most seen).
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
       order by seen desc, code_key limit 1;
    end if;
    continue when not found;
    v_out := v_out || jsonb_build_object(c, jsonb_build_object(
      'pcs', f.pcs_per_carton, 'l', f.l_cm, 'w', f.w_cm, 'h', f.h_cm, 'kg', f.kg, 'seen', f.seen,
      'match', m, 'from', f.product_code));
  end loop;
  return v_out;
end $$;
revoke all on function public.packing_carton_facts(text[]) from public, anon;
grant execute on function public.packing_carton_facts(text[]) to authenticated, service_role;

-- The pallet the packing is planned for (pc_settings 'pallet'): base, deck,
-- the height not to pass (with the pallet), the weight; null: the defaults
-- (110×110 cm, deck 15 cm, 140 cm, 800 kg).
create or replace function public.packing_pallet_settings()
returns jsonb language sql stable security definer set search_path to '' as $$
  select value from public.pc_settings where key = 'pallet'
$$;
revoke all on function public.packing_pallet_settings() from public, anon;
grant execute on function public.packing_pallet_settings() to authenticated, service_role;
