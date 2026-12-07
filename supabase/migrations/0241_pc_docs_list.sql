-- 書類の一覧 (0241): every document made along the way (発注書, 比較表,
-- パッキングリスト, インボイス), newest first — each with what it belongs to
-- (the order, the supplier's case, the shipment) — for the 書類 screen.
-- p: {kind, q, latest}: latest keeps only the newest version of each.
create or replace function public.pc_docs_list(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_kind text := nullif(p->>'kind', '');
  v_q text := nullif(lower(btrim(coalesce(p->>'q', ''))), '');
  v_latest boolean := coalesce((p->>'latest')::boolean, true);
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by (x->>'created_at') desc, (x->>'id')::bigint desc)
      from (
        select to_jsonb(d) || jsonb_build_object(
                 'by', public.user_display_name(d.created_by),
                 'order_no', o.order_no, 'case_no', c.case_no, 'supplier_name', c.supplier_name,
                 'ship_no', s.ship_no,
                 'versions', (select count(*) from public.pc_docs d2
                               where d2.kind = d.kind and d2.case_id is not distinct from d.case_id
                                 and d2.shipment_id is not distinct from d.shipment_id
                                 and d2.order_id is not distinct from d.order_id)) as x
          from public.pc_docs d
          left join public.pc_cases c on c.id = d.case_id
          left join public.pc_orders o on o.id = coalesce(d.order_id, c.order_id)
          left join public.pc_shipments s on s.id = d.shipment_id
         where (v_kind is null or d.kind = v_kind)
           and (not v_latest or not exists (
                  select 1 from public.pc_docs n
                   where n.kind = d.kind and n.case_id is not distinct from d.case_id
                     and n.shipment_id is not distinct from d.shipment_id
                     and n.order_id is not distinct from d.order_id and n.version > d.version))
           and (v_q is null or lower(concat_ws(' ', d.file_name, d.title, o.order_no, c.case_no, c.supplier_name, s.ship_no,
                                               s.destination)) like '%' || v_q || '%')
         limit 500) q), '[]'::jsonb);
end;
$$;
grant execute on function public.pc_docs_list(jsonb) to authenticated, service_role;
revoke execute on function public.pc_docs_list(jsonb) from public, anon;
