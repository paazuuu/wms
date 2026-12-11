-- 0275: 仕入先ごとの価格の記録 — for each product, what each supplier asks
-- for it: 単価, 定価, 掛率, 単位 (and the supplier's own code for it), read
-- from the files they send (回答・見積・注文請書・請求書). A row is kept
-- only when it differs from the supplier's last for that product, so the
-- rows are the changes: the newest is what holds now, and the ones before
-- (前回・前々回 …) can be looked at when wanted. A product is known by its
-- JAN, else by its 品番 (and maker). Money: purchase_order.manage only.

create table if not exists public.pc_supplier_prices (
  id bigserial primary key,
  supplier_id bigint,
  supplier_name text,
  supplier_key text not null,
  jan text,
  code text,
  code_key text,
  maker text,
  maker_key text,
  product_key text not null,
  name text,
  supplier_code text,
  unit text,
  list_price numeric,
  unit_price numeric,
  rate numeric,
  qty integer,
  source text,
  case_id bigint,
  order_id bigint,
  file_name text,
  observed_on date not null default (now() at time zone 'Asia/Tokyo')::date,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);

comment on table public.pc_supplier_prices is
  '仕入先ごとの価格の変化（0275）: 商品（JAN、なければ品番+メーカー）ごとに、仕入先の単価・定価・掛率・単位が前と変わったときだけ1行。最新が今の値、前の行が前回・前々回。';

create index if not exists pc_supplier_prices_product on public.pc_supplier_prices (product_key, supplier_key, id desc);
create index if not exists pc_supplier_prices_code on public.pc_supplier_prices (code_key);
create index if not exists pc_supplier_prices_scode on public.pc_supplier_prices (supplier_code);

alter table public.pc_supplier_prices enable row level security;
revoke all on public.pc_supplier_prices from anon, authenticated;

-- 0.49 / 49 / 49% → 0.49; a word (在庫なし) → null.
create or replace function public.pc_rate_of(v text)
returns numeric
language sql
immutable
set search_path = ''
as $$
  select case
    when x is null then null
    when x > 1 and x <= 100 then round(x / 100, 4)
    when x > 0 and x <= 1 then round(x, 4)
  end
  from (select public.pc_num(replace(coalesce(v, ''), '%', '')) as x) t;
$$;

-- The lines of a file a supplier sent, their prices kept where they
-- changed. p: {supplier_id, supplier_name, source, case_id, order_id,
-- file_name, lines: [{jan, code, maker, name, supplier_code, unit,
-- list_price, unit_price, rate, qty}]}. How many were kept.
create or replace function public.pc_prices_record(p jsonb)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  e jsonb;
  v_n integer := 0;
  v_supplier text := nullif(btrim(coalesce(p->>'supplier_name', '')), '');
  v_skey text;
  v_jan text;
  v_code text;
  v_maker text;
  v_pkey text;
  v_unit numeric;
  v_list numeric;
  v_rate numeric;
  v_last public.pc_supplier_prices;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  v_skey := coalesce(nullif(p->>'supplier_id', ''), 'n:' || public.pc_maker_key(v_supplier));
  if v_skey = 'n:' then
    raise exception 'pc_price_no_supplier';
  end if;
  for e in select * from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) loop
    v_jan := nullif(regexp_replace(coalesce(e->>'jan', ''), '[^0-9]', '', 'g'), '');
    v_code := nullif(btrim(coalesce(e->>'code', '')), '');
    v_maker := nullif(btrim(coalesce(e->>'maker', '')), '');
    v_unit := public.pc_num(e->>'unit_price');
    v_list := public.pc_num(e->>'list_price');
    v_rate := public.pc_rate_of(e->>'rate');
    if v_rate is null and v_unit is not null and coalesce(v_list, 0) > 0 then
      v_rate := round(v_unit / v_list, 4);
    end if;
    if v_unit is null and v_list is null and v_rate is null then
      continue;
    end if;
    if v_jan is not null and length(v_jan) in (8, 13) then
      v_pkey := 'j:' || v_jan;
    elsif v_code is not null and length(public.pc_code_key(v_code)) >= 2 then
      v_pkey := 'c:' || public.pc_code_key(v_code) || '|' || public.pc_maker_key(v_maker);
    else
      continue;
    end if;
    select * into v_last from public.pc_supplier_prices
     where product_key = v_pkey and supplier_key = v_skey
     order by id desc limit 1;
    if found and v_last.unit_price is not distinct from v_unit and v_last.list_price is not distinct from v_list
       and v_last.rate is not distinct from v_rate then
      continue;
    end if;
    insert into public.pc_supplier_prices (supplier_id, supplier_name, supplier_key, jan, code, code_key, maker, maker_key,
                                           product_key, name, supplier_code, unit, list_price, unit_price, rate, qty, source,
                                           case_id, order_id, file_name)
    values (nullif(p->>'supplier_id', '')::bigint, v_supplier, v_skey, v_jan, v_code, public.pc_code_key(v_code), v_maker,
            public.pc_maker_key(v_maker), v_pkey, nullif(btrim(coalesce(e->>'name', '')), ''),
            nullif(btrim(coalesce(e->>'supplier_code', '')), ''), nullif(btrim(coalesce(e->>'unit', '')), ''),
            v_list, v_unit, v_rate, public.pc_int(e->>'qty'), nullif(btrim(coalesce(p->>'source', '')), ''),
            nullif(p->>'case_id', '')::bigint, nullif(p->>'order_id', '')::bigint, nullif(btrim(coalesce(p->>'file_name', '')), ''));
    v_n := v_n + 1;
  end loop;
  return v_n;
end;
$$;

-- What each supplier asks for the products found by [q] (品番, JAN, 品名 or
-- the supplier's own code): per product and supplier, the newest first and
-- up to [history] changes before it. p: {q, history (default 2), limit}.
create or replace function public.pc_prices_find(p jsonb)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_q text := nullif(btrim(coalesce(p->>'q', '')), '');
  v_hist integer := least(greatest(coalesce(public.pc_int(p->>'history'), 2), 0), 50);
  v_limit integer := least(greatest(coalesce(public.pc_int(p->>'limit'), 50), 1), 200);
  v_key text;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_q is null then
    return '[]'::jsonb;
  end if;
  v_key := public.pc_code_key(v_q);
  return coalesce((
    with hit as (
      select distinct product_key
        from public.pc_supplier_prices s
       where s.jan = regexp_replace(v_q, '[^0-9]', '', 'g')
          or (length(v_key) >= 2 and s.code_key like v_key || '%')
          or s.supplier_code = v_q
          or s.name ilike '%' || v_q || '%'
       limit v_limit
    ),
    ranked as (
      select s.*, row_number() over (partition by s.product_key, s.supplier_key order by s.id desc) as nth
        from public.pc_supplier_prices s
        join hit h on h.product_key = s.product_key
    )
    select jsonb_agg(g order by g->>'code', g->>'supplier_name')
      from (
        select jsonb_build_object(
                 'product_key', r.product_key,
                 'supplier_id', max(r.supplier_id),
                 'supplier_name', (array_agg(r.supplier_name order by r.nth))[1],
                 'jan', (array_agg(r.jan order by r.nth))[1],
                 'code', (array_agg(r.code order by r.nth))[1],
                 'maker', (array_agg(r.maker order by r.nth))[1],
                 'name', (array_agg(r.name order by r.nth) filter (where r.name is not null))[1],
                 'supplier_code', (array_agg(r.supplier_code order by r.nth) filter (where r.supplier_code is not null))[1],
                 'history', jsonb_agg(jsonb_build_object(
                     'on', r.observed_on, 'unit_price', r.unit_price, 'list_price', r.list_price, 'rate', r.rate,
                     'unit', r.unit, 'qty', r.qty, 'source', r.source, 'file_name', r.file_name, 'case_id', r.case_id)
                   order by r.nth) filter (where r.nth <= v_hist + 1),
                 'total', max(r.nth)) as g
          from ranked r
         group by r.product_key, r.supplier_key
      ) x
  ), '[]'::jsonb);
end;
$$;

grant execute on function public.pc_rate_of(text) to authenticated;
grant execute on function public.pc_prices_record(jsonb) to authenticated;
grant execute on function public.pc_prices_find(jsonb) to authenticated;
revoke execute on function public.pc_prices_record(jsonb) from public, anon;
revoke execute on function public.pc_prices_find(jsonb) from public, anon;
