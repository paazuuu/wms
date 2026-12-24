-- 0312: 仕入先の登録番号（T＋13桁）を仕入先の画面で入れる. The refund list
-- (0311) shows it beside each purchase; it is read off the supplier's bill.
create or replace function public.pc_supplier_reg_no(p_id bigint, p_no text)
returns text
language plpgsql security definer set search_path to ''
as $$
declare
  v text := nullif(btrim(coalesce(p_no, '')), '');
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v is not null then
    v := public.normalize_registration_number(v);
    if v !~ '^T[0-9]{13}$' then
      raise exception 'pc_supplier_reg_no_wrong';
    end if;
  end if;
  update public.delivery_suppliers set registration_number = v, updated_at = now() where id = p_id;
  if not found then
    raise exception 'pc_supplier_not_found';
  end if;
  return v;
end;
$$;

revoke all on function public.pc_supplier_reg_no(bigint, text) from public, anon;
grant execute on function public.pc_supplier_reg_no(bigint, text) to authenticated, service_role;

do $do$
declare
  d text := pg_get_functiondef('public.pc_supplier_overview'::regproc);
begin
  if position('registration_number' in d) = 0 then
    if position('''created_at'', s.created_at,' in d) = 0 then
      raise exception 'pc_supplier_overview: not as expected';
    end if;
    execute replace(d, '''created_at'', s.created_at,', '''created_at'', s.created_at, ''registration_number'', s.registration_number,');
  end if;
end
$do$;
