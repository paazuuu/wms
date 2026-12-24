-- 0311: 還付用の一覧（期間）. The refund of consumption tax is claimed for a
-- taxable period, not for an order: every purchase of the period, and every
-- export. The exports come from pc_shipments_list; this gives the other half
-- — each supplier's bill of the period (a bill of several orders once, not
-- by its shares), those entered on a case by hand, and the suppliers' 登録番号.
create or replace function public.pc_tax_purchases(p_from date, p_to date)
returns jsonb
language plpgsql stable security definer set search_path to ''
as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(to_jsonb(q) order by q.day nulls first, q.supplier_name, q.no)
      from (
        select 'bill' as source, r.id, r.supplier_id, coalesce(r.supplier_name, s.name) as supplier_name,
               s.registration_number, coalesce(nullif(r.doc_no, ''), r.receipt_no) as no,
               r.doc_date as day,
               r.amount - coalesce(r.carry_over, 0) as amount, r.tax_amount, coalesce(r.carry_over, 0) as carry_over,
               r.storage_path is not null as has_file, r.paid_on, r.paid_amount, r.payment_path is not null as has_payment,
               (select string_agg(distinct coalesce(o.order_no, c.case_no), '・')
                  from public.pc_invoices i
                  join public.pc_cases c on c.id = i.case_id
                  left join public.pc_orders o on o.id = c.order_id
                 where i.bill_id = r.id and not coalesce(i.skipped, false)) as orders
          from public.pc_receipts r
          left join public.delivery_suppliers s on s.id = r.supplier_id
         where r.kind = 'invoice'
           and (r.doc_date is null or r.doc_date between p_from and p_to)
        union all
        select 'case', i.id, c.supplier_id, coalesce(c.supplier_name, s.name), s.registration_number, i.invoice_no,
               (i.invoiced_at at time zone 'Asia/Tokyo')::date,
               i.amount, null, 0, i.invoice_path is not null,
               (i.paid_at at time zone 'Asia/Tokyo')::date, i.paid_amount, i.payment_path is not null,
               coalesce(o.order_no, c.case_no)
          from public.pc_invoices i
          join public.pc_cases c on c.id = i.case_id
          left join public.pc_orders o on o.id = c.order_id
          left join public.delivery_suppliers s on s.id = c.supplier_id
         where i.bill_id is null and not coalesce(i.skipped, false)
           and (i.invoiced_at is null or (i.invoiced_at at time zone 'Asia/Tokyo')::date between p_from and p_to)
      ) q), '[]'::jsonb);
end;
$$;

revoke all on function public.pc_tax_purchases(date, date) from public, anon;
grant execute on function public.pc_tax_purchases(date, date) to authenticated, service_role;
