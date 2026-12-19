-- 0299: each bill with what of its 繰越 was already paid on the bill
-- before (0298, carry_paid): what is to be paid is its amount without it,
-- and a bill paid so is not short.

do $$
declare
  frag text := $f$select to_jsonb(r) || jsonb_build_object($f$;
  def text;
  fn text;
begin
  foreach fn in array array['public.pc_receipt_get(bigint)', 'public.pc_receipts_list(jsonb)'] loop
    select pg_get_functiondef(fn::regprocedure) into def;
    if (length(def) - length(replace(def, frag, ''))) / length(frag) <> 1 then
      raise exception '%: head not found once', fn;
    end if;
    execute replace(def, frag, $f$select to_jsonb(r) || jsonb_build_object(
                 'carry_paid', case when r.kind = 'invoice' then public.pc_bill_carry_paid(r.id) else 0 end,$f$);
  end loop;
end $$;
