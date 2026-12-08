-- パッキングリストの重量 (0247): each line's weight for one piece, from what
-- the system knows — the knowledge (0246, a person's entry first), our
-- products, the makers' catalogs — so a packing list can give each line's
-- weight, each pallet's and the shipment's. {g, source} or null.
create or replace function public.pc_unit_weight(p_jan text, p_code text, p_maker text, p_product_id bigint default null)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select jsonb_build_object('g', k.weight_g, 'source', case when k.verified then 'manual' else coalesce(k.sources->>'weight', k.source) end)
       from public.product_knowledge k
      where not k.archived and k.weight_g is not null
        and ((length(public.pc_code_key(p_code)) >= 3 and k.code_key = public.pc_code_key(p_code)
              and (k.maker_key = '' or public.pc_maker_key(p_maker) = '' or k.maker_key = public.pc_maker_key(p_maker)))
             or (nullif(p_jan, '') is not null and k.jan = p_jan))
      order by k.verified desc, (k.code_key = public.pc_code_key(p_code)) desc, k.updated_at desc
      limit 1),
    (select jsonb_build_object('g', pr.unit_weight_g, 'source', 'library')
       from public.products pr
      where pr.unit_weight_g is not null and (pr.id = p_product_id or (nullif(p_jan, '') is not null and pr.jan_code = p_jan))
      order by (pr.id = p_product_id) desc nulls last
      limit 1),
    (select jsonb_build_object('g', max(e.weight_g), 'source', 'catalog')
       from public.jan_catalog_entries e
      where nullif(p_jan, '') is not null and e.jan = p_jan and e.weight_g is not null
     having max(e.weight_g) is not null))
$$;
grant execute on function public.pc_unit_weight(text, text, text, bigint) to authenticated, service_role;
revoke execute on function public.pc_unit_weight(text, text, text, bigint) from public, anon;

-- The lines (a case's, the stock) and the shipment's lines say it.
do $do$
declare
  d text := pg_get_functiondef('public.pc_line_json(public.pc_lines)'::regprocedure);
  n text;
begin
  n := replace(d, $a$    'stock_qty', coalesce(l.delivered_qty, 0) - l.shipped_qty);$a$,
    $b$    'stock_qty', coalesce(l.delivered_qty, 0) - l.shipped_qty,
    'unit_weight', public.pc_unit_weight(coalesce(l.jan_code, l.jan_found), l.product_code, l.maker, l.product_id));$b$);
  if n = d then
    raise exception 'pc_line_json: nothing replaced';
  end if;
  execute n;
  d := pg_get_functiondef('public.pc_shipment_json(public.pc_shipments)'::regprocedure);
  n := replace(d, $a$                         'unit_price', l.unit_price)$a$,
    $b$                         'unit_price', l.unit_price,
                         'unit_weight', public.pc_unit_weight(coalesce(l.jan_code, l.jan_found), l.product_code, l.maker, l.product_id))$b$);
  if n = d then
    raise exception 'pc_shipment_json: nothing replaced';
  end if;
  execute n;
end
$do$;
