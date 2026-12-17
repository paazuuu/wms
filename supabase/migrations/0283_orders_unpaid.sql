-- 注文一覧の未払い (0283): for each supplier of an order, what is billed and
-- not paid (a bill with no payment, or paid less than billed; a bill marked
-- skipped is left out), how many such bills, whether goods have come
-- (delivery recorded) and whether any bill or payment is recorded at all —
-- so the list can colour an order with money still owed.
do $a$
declare
  v_def text := pg_get_functiondef('public.pc_orders_list(jsonb)'::regprocedure);
  v_old text := $x$'paid', exists (select 1 from public.pc_invoices i where i.case_id = c.id and i.paid_at is not null))$x$;
  v_new text := $x$'paid', exists (select 1 from public.pc_invoices i where i.case_id = c.id and i.paid_at is not null),
                                 'unpaid', (select sum(greatest(i.amount - coalesce(i.paid_amount,
                                                case when i.paid_at is null then 0 else i.amount end), 0))
                                              from public.pc_invoices i
                                             where i.case_id = c.id and i.invoiced_at is not null and not coalesce(i.skipped, false)),
                                 'unpaid_bills', (select count(*) from public.pc_invoices i
                                                   where i.case_id = c.id and i.invoiced_at is not null and not coalesce(i.skipped, false)
                                                     and (i.paid_at is null or coalesce(i.paid_amount, i.amount) < i.amount)),
                                 'delivered', exists (select 1 from public.pc_steps s where s.case_id = c.id and s.kind = 'delivery'),
                                 'pay_recorded', exists (select 1 from public.pc_invoices i where i.case_id = c.id),
                                 'removed', c.removed_at is not null)$x$;
begin
  if (length(v_def) - length(replace(v_def, v_old, ''))) / length(v_old) <> 1 then
    raise exception 'pc_orders_list: the part to change was not found once';
  end if;
  execute replace(v_def, v_old, v_new);
end;
$a$;
