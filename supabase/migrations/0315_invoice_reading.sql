-- 0315: 請求書の照合. What a bill recorded on one order's case said, line by
-- line — the count billed, its unit price as written, and the price the
-- order had before — kept with the invoice, so it can be set against what
-- was ordered and what came at any time: a bill recorded before the goods
-- is compared again once they come.
-- reading: {"lines": [{"line_id", "qty", "price", "order_price", "code",
-- "jan", "name"}], "freight", "carry_over"}; line_id null: on no line of
-- the order. pc_case_get gives it with the invoice (to_jsonb).
alter table public.pc_invoices add column if not exists reading jsonb;

do $do$
declare
  v text := pg_get_functiondef('public.pc_invoice_save(jsonb)'::regprocedure);
  w text;
begin
  if position('reading = case' in v) > 0 then return; end if;
  w := replace(v, $a$         note = nullif(btrim(coalesce(p->>'note', '')), ''),
$a$, $b$         note = nullif(btrim(coalesce(p->>'note', '')), ''),
         reading = case when jsonb_typeof(p->'reading') = 'object' then p->'reading'
                        when p ? 'reading' then null else reading end,
$b$);
  if w = v then raise exception 'pc_invoice_save not as expected'; end if;
  execute w;
end;
$do$;
