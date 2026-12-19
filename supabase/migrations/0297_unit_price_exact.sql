-- 0297: unit prices kept exactly as written.
--
-- A supplier's 単価 can carry more decimals than two (58.8, 609.5, or a
-- price per piece such as 12.345). numeric(14,2) rounded the third decimal
-- on save, so both columns that hold a procurement line's unit price become
-- plain numeric: whatever was read or typed is what is stored. Widening the
-- type keeps every value already there unchanged.

alter table public.pc_lines alter column unit_price type numeric;
alter table public.pc_receipt_lines alter column unit_price type numeric;

comment on column public.pc_lines.unit_price is
  '単価: as written on the paper or typed, never rounded (0297).';
comment on column public.pc_receipt_lines.unit_price is
  '単価: as written on the paper or typed, never rounded (0297).';
