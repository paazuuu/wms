-- 0295: what real bills showed (参考ファイル⑤).
--
-- A bill's amount may hold carriage (運賃・送料: 大阪玩具) and what was owed
-- before (前月からの繰越: エコーマインド's 当月御請求額 = 繰越 + this month).
-- Both are kept on the bill, the amount is set against its lines without
-- them, and only the goods' part is shared among the orders it bills: what
-- was owed before belongs to the bills before, and a payment goes to it
-- first.

alter table public.pc_receipts add column if not exists freight numeric(14, 2);
alter table public.pc_receipts add column if not exists carry_over numeric(14, 2);
comment on column public.pc_receipts.freight is '請求額に含まれる運賃・送料（0295）。';
comment on column public.pc_receipts.carry_over is '請求額に含まれる前回からの繰越（0295）。注文には按分しない。';

do $$
declare
  def text;
  frag text := $f$         tax_amount = case when p ? 'tax_amount' then public.pc_num(p->>'tax_amount') else tax_amount end,$f$;
begin
  select pg_get_functiondef('public.pc_bill_update(jsonb)'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'pc_bill_update: tax_amount not found'; end if;
  execute replace(def, frag, frag || $f$
         freight = case when p ? 'freight' then public.pc_num(p->>'freight') else freight end,
         carry_over = case when p ? 'carry_over' then public.pc_num(p->>'carry_over') else carry_over end,$f$);
end $$;

-- The shares: of the amount without what was owed before; a payment pays that first.
do $$
declare
  def text;
  parts text[] := array[
    $f$v_share := b.amount - v_acc;$f$,
    $f$v_share := round(b.amount * r.w / nullif(v_total, 0));$f$,
    $f$v_paid := b.paid_amount - v_pacc;$f$,
    $f$v_paid := round(b.paid_amount * r.w / nullif(v_total, 0));$f$];
  repl text[] := array[
    $f$v_share := (b.amount - coalesce(b.carry_over, 0)) - v_acc;$f$,
    $f$v_share := round((b.amount - coalesce(b.carry_over, 0)) * r.w / nullif(v_total, 0));$f$,
    $f$v_paid := greatest(b.paid_amount - coalesce(b.carry_over, 0), 0) - v_pacc;$f$,
    $f$v_paid := round(greatest(b.paid_amount - coalesce(b.carry_over, 0), 0) * r.w / nullif(v_total, 0));$f$];
  i integer;
begin
  select pg_get_functiondef('public.pc_bill_cases(bigint)'::regprocedure) into def;
  for i in 1 .. array_length(parts, 1) loop
    if position(parts[i] in def) = 0 then raise exception 'pc_bill_cases: part % not found', i; end if;
    def := replace(def, parts[i], repl[i]);
  end loop;
  execute def;
end $$;
