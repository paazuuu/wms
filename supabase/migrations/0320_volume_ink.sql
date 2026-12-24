-- 0320 容積の見積もりと、水性・油性.
--
-- The PL is made by carton (box by box), as the past ones were. Two things
-- it needs and the system did not have:
--
-- 1. The volume of a product whose carton size is not known. On the 853
--    different cartons of the past lists, a volume worked out from the
--    weight (kg per m³) is off by 42% (median); the volume a piece of the
--    products with a like 品番 takes, × the pieces, by 4%. So: the size when
--    known; else the like 品番's volume a piece.
-- 2. The ink of a pen: the export schedule has oil-based ballpoint pens
--    (9608.10-100) apart from the others (9608.10-900). Kept by product;
--    else what its name says; else its series'.

create or replace function public.pc_carton_volume(p_key text) returns jsonb
language plpgsql stable security definer set search_path to '' as $$
declare
  v jsonb;
begin
  -- The longest beginning of the 品番 that others share (4 letters or more).
  for n in reverse least(length(coalesce(p_key, '')), 12) .. 4 loop
    select jsonb_build_object('m3', percentile_cont(0.5) within group (order by x.m3), 'n', count(distinct x.code_key),
                              'like', (array_agg(x.product_code order by x.product_code))[1])
      into v
      from (select f.code_key, f.product_code, f.l_cm * f.w_cm * f.h_cm / 1000000 / f.pcs_per_carton as m3
              from public.pc_carton_facts f
             where f.pcs_per_carton > 0 and f.l_cm > 0 and f.w_cm > 0 and f.h_cm > 0 and coalesce(f.dims_from, '') <> 'estimate'
            union
            select s.code_key, s.product_code, s.l_cm * s.w_cm * s.h_cm / 1000000 / s.pcs
              from public.pc_carton_seen s
             where s.pcs > 0 and s.l_cm > 0 and s.w_cm > 0 and s.h_cm > 0) x
     where left(x.code_key, n) = left(p_key, n);
    if (v->>'n')::int > 0 then
      return v;
    end if;
  end loop;
  return null;
end $$;
revoke all on function public.pc_carton_volume(text) from public, anon, authenticated;

do $patch$
declare
  d text := pg_get_functiondef('public.packing_carton_facts(text[])'::regprocedure);
  o text;
begin
  o := d;
  d := replace(d, E'  m text;\nbegin', E'  m text;\n  vol jsonb;\nbegin');
  d := replace(d, E'    continue when not found;\n    v_out := v_out || jsonb_build_object(c, jsonb_build_object(\n',
    E'    if not found then\n'
    || E'      vol := public.pc_carton_volume(public.pc_carton_key(c));\n'
    || E'      if vol is not null then\n'
    || E'        v_out := v_out || jsonb_build_object(c, jsonb_build_object(''match'', ''like'', ''by'', ''[]''::jsonb,\n'
    || E'                                                                   ''m3_pc'', vol->''m3'', ''m3_like'', vol->''like''));\n'
    || E'      end if;\n'
    || E'      continue;\n'
    || E'    end if;\n'
    || E'    vol := case when f.pcs_per_carton is null or f.l_cm is null or f.w_cm is null or f.h_cm is null\n'
    || E'                then public.pc_carton_volume(public.pc_carton_key(c)) end;\n'
    || E'    v_out := v_out || jsonb_build_object(c, jsonb_build_object(\n'
    || E'      ''m3_pc'', vol->''m3'', ''m3_like'', vol->''like'',\n');
  if d = o or d not like '%vol jsonb%' or d not like '%m3_like%' then
    raise exception 'packing_carton_facts is not as expected';
  end if;
  execute d;
end $patch$;

create table if not exists public.goods_ink (
  code_key text primary key,
  product_code text,
  ink text not null check (ink in ('water', 'oil', 'other')),
  source text not null default 'hand' check (source in ('hand', 'pl')),
  updated_at timestamptz not null default now(),
  updated_by uuid
);
alter table public.goods_ink enable row level security;
revoke all on public.goods_ink from anon, authenticated;

-- What ink a product has: {applies, need, ink, how}. applies: it is a pen,
-- a marker, a refill or ink. need: customs or the carrier ask which.
create or replace function public.goods_ink_of(p_code text, p_name text, p_en text) returns jsonb
language plpgsql stable security definer set search_path to '' as $$
declare
  k text := public.pc_carton_key(p_code);
  f text := public.pc_carton_family(p_code);
  n text := public.goods_name_key(coalesce(p_name, ''));
  kind text;
  en text;
  v text;
  h text;
begin
  select g.name_en into kind from public.goods_kind_of(p_code, p_name) x join public.goods_kinds g on g.id = x.kind_id limit 1;
  en := lower(coalesce(kind, p_en, ''));
  if en !~ '(ballpoint|ball pen|gel pen|rollerball|roller ball|fountain pen|marker|highlighter|brush pen|felt|sign pen|^ink$)'
     or en ~ '(mechanical pencil|pencil lead|case|holder)' then
    return jsonb_build_object('applies', false);
  end if;
  if length(k) >= 3 then
    select i.ink, i.source into v, h from public.goods_ink i where i.code_key = k;
  end if;
  if v is null then
    v := case
      when n ~ '油性' then 'oil'
      when n ~ '(水性|ゲル|ジェルボール|GELINK)' then 'water'
      when n ~ '(ジェットストリーム|JETSTREAM|アクロボール|ACROBALL|アクロインキ|アクロ[0-9]|マッキー)' then 'oil'
      when n ~ '(サラサ|SARASA|シグノ|SIGNO|ジュースアップ|エナージェル|ENERGEL|フリクション|FRIXION|ユニボール(ワン|ONE)|UNI-?BALLONE|プロッキー|PROCKEY|ポスカ|POSCA|マイルドライナー|MILDLINER|クリッカート|CLICKART)' then 'water'
    end;
    h := 'name';
  end if;
  if v is null and f is not null then
    select min(i.ink) into v from public.goods_ink i
     where public.pc_carton_family(i.product_code) = f having count(distinct i.ink) = 1;
    h := 'family';
  end if;
  return jsonb_strip_nulls(jsonb_build_object('applies', true, 'need', en !~ 'refill', 'ink', v, 'how', case when v is not null then h end));
end $$;
revoke all on function public.goods_ink_of(text, text, text) from public, anon, authenticated;

-- [{code, name, name_en}] → {code: {applies, need, ink, how}}.
create or replace function public.goods_inks(p jsonb) returns jsonb
language plpgsql stable security definer set search_path to '' as $$
begin
  if not (public.pc_can_view() or public.goods_can_view()) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((select jsonb_object_agg(x.code, public.goods_ink_of(x.code, x.name, x.name_en))
                     from (select distinct on (e->>'code') e->>'code' as code, e->>'name' as name, e->>'name_en' as name_en
                             from jsonb_array_elements(coalesce(p, '[]'::jsonb)) e
                            where coalesce(e->>'code', '') <> '' order by e->>'code' limit 2000) x), '{}'::jsonb);
end $$;
revoke all on function public.goods_inks(jsonb) from public, anon;
grant execute on function public.goods_inks(jsonb) to authenticated;

-- [{code, ink}] put in by hand.
create or replace function public.goods_ink_set(p jsonb) returns integer
language plpgsql security definer set search_path to '' as $$
declare
  n int;
begin
  if not (public.goods_can_edit() or public.packing_ai_can_edit()) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  insert into public.goods_ink as g (code_key, product_code, ink, source, updated_at, updated_by)
  select distinct on (public.pc_carton_key(e->>'code')) public.pc_carton_key(e->>'code'), btrim(e->>'code'), e->>'ink', 'hand', now(), auth.uid()
    from jsonb_array_elements(coalesce(p, '[]'::jsonb)) e
   where length(public.pc_carton_key(e->>'code')) >= 3 and e->>'ink' in ('water', 'oil', 'other')
   order by public.pc_carton_key(e->>'code')
  on conflict (code_key) do update
    set ink = excluded.ink, product_code = excluded.product_code, source = 'hand', updated_at = now(), updated_by = excluded.updated_by;
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.goods_ink_set(jsonb) from public, anon;
grant execute on function public.goods_ink_set(jsonb) to authenticated;

do $patch$
declare
  d text := pg_get_functiondef('public.goods_get(text)'::regprocedure);
  o text;
begin
  o := d;
  d := replace(d, E'    ''carton_by'', public.pc_carton_by(v->>''key''),\n',
    E'    ''carton_by'', public.pc_carton_by(v->>''key''),\n'
    || E'    ''ink'', public.goods_ink_of(v_code, v->>''name'', null),\n');
  if d = o then
    raise exception 'goods_get is not as expected';
  end if;
  execute d;
end $patch$;
