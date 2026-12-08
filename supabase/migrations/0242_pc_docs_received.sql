-- 書類の一覧に「受け取った書類」も (0242): the files that came from the
-- suppliers — 回信 (Excel②), 納品書 / パッキングリスト, 請求書, 振込控え — kept
-- with the steps and invoices, listed beside the documents made here so
-- the whole history of an order's papers is in one place. They are read
-- only (no versions): {received: true, sub: answer / reply / confirm /
-- delivery / note / invoice_file / payment_file}.
-- p: {kind, q, latest}: kind 'received' lists only these; another kind only
-- the documents made here; none lists both.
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
    select jsonb_agg(x order by (x->>'created_at') desc, coalesce((x->>'id')::bigint, 0) desc)
      from (
        (select to_jsonb(d) || jsonb_build_object(
                  'by', public.user_display_name(d.created_by),
                  'order_no', o.order_no, 'case_no', c.case_no, 'supplier_name', c.supplier_name,
                  'ship_no', s.ship_no, 'received', false,
                  'versions', (select count(*) from public.pc_docs d2
                                where d2.kind = d.kind and d2.case_id is not distinct from d.case_id
                                  and d2.shipment_id is not distinct from d.shipment_id
                                  and d2.order_id is not distinct from d.order_id)) as x
           from public.pc_docs d
           left join public.pc_cases c on c.id = d.case_id
           left join public.pc_orders o on o.id = coalesce(d.order_id, c.order_id)
           left join public.pc_shipments s on s.id = d.shipment_id
          where (v_kind is null or (v_kind <> 'received' and d.kind = v_kind))
            and (not v_latest or not exists (
                   select 1 from public.pc_docs n
                    where n.kind = d.kind and n.case_id is not distinct from d.case_id
                      and n.shipment_id is not distinct from d.shipment_id
                      and n.order_id is not distinct from d.order_id and n.version > d.version))
            and (v_q is null or lower(concat_ws(' ', d.file_name, d.title, o.order_no, c.case_no, c.supplier_name, s.ship_no,
                                                s.destination)) like '%' || v_q || '%')
          limit 500)
        union all
        (select jsonb_build_object(
                  'id', null, 'received', true, 'kind', 'received', 'sub', r.sub, 'version', 1,
                  'file_name', r.file_name, 'storage_path', r.path, 'created_at', r.at,
                  'by', public.user_display_name(r.who), 'case_id', c.id, 'order_id', c.order_id,
                  'order_no', o.order_no, 'case_no', c.case_no, 'supplier_name', c.supplier_name, 'versions', 1) as x
           from (
             select st.case_id, st.kind as sub, coalesce(st.file_name, split_part(st.storage_path, '/', 3)) as file_name,
                    st.storage_path as path, st.happened_at as at, st.created_by as who
               from public.pc_steps st where st.storage_path is not null
             union all
             select i.case_id, 'invoice_file', i.invoice_file_name, i.invoice_path, coalesce(i.invoiced_at, i.created_at), i.created_by
               from public.pc_invoices i where i.invoice_path is not null
             union all
             select i.case_id, 'payment_file', i.payment_file_name, i.payment_path, coalesce(i.paid_at, i.updated_at),
                    coalesce(i.updated_by, i.created_by)
               from public.pc_invoices i where i.payment_path is not null
           ) r
           join public.pc_cases c on c.id = r.case_id
           left join public.pc_orders o on o.id = c.order_id
          where (v_kind is null or v_kind = 'received')
            and (v_q is null or lower(concat_ws(' ', r.file_name, o.order_no, c.case_no, c.supplier_name)) like '%' || v_q || '%')
          limit 500)
      ) q), '[]'::jsonb);
end;
$$;
grant execute on function public.pc_docs_list(jsonb) to authenticated, service_role;
revoke execute on function public.pc_docs_list(jsonb) from public, anon;
