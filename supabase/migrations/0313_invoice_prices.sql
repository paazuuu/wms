-- 0313: インボイス単価. The INV's unit price of a product is what it was
-- bought at, unless a person set another for this shipment: pc_lines.id →
-- price, kept on the shipment (so saving its lines again leaves them), its
-- changes tracked with the shipment's own (pc_shipments_track). The
-- purchase price itself is never touched. Never rounded.
alter table public.pc_shipments add column if not exists invoice_prices jsonb not null default '{}'::jsonb;

create or replace function public.pc_shipment_prices(p_id bigint, p jsonb)
returns integer
language plpgsql security definer set search_path to ''
as $$
declare
  k text;
  v jsonb;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if jsonb_typeof(p) is distinct from 'object' then
    raise exception 'pc_shipment_prices_object_needed';
  end if;
  if not exists (select 1 from public.pc_shipments where id = p_id and status <> 'cancelled') then
    raise exception 'pc_shipment_not_found';
  end if;
  for k, v in select * from jsonb_each(p) loop
    if not exists (select 1 from public.pc_shipment_lines sl
                    where sl.shipment_id = p_id and sl.replaced_at is null and sl.line_id::text = k) then
      raise exception 'pc_shipment_line_not_found %', k;
    end if;
    if jsonb_typeof(v) not in ('number', 'null') or (jsonb_typeof(v) = 'number' and (v #>> '{}')::numeric <= 0) then
      raise exception 'pc_shipment_price_wrong %', k;
    end if;
  end loop;
  -- null: back to what it was bought at.
  update public.pc_shipments
     set invoice_prices = jsonb_strip_nulls(invoice_prices || p)
   where id = p_id;
  return (select count(*) from jsonb_object_keys(p));
end;
$$;

revoke all on function public.pc_shipment_prices(bigint, jsonb) from public, anon;
grant execute on function public.pc_shipment_prices(bigint, jsonb) to authenticated, service_role;
