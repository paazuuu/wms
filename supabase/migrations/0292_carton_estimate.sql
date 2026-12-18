-- 0292: 外箱が見つからない商品は AI のおおよその見積もり。
--
-- When neither the 下調べ nor the carton search finds a product's outer
-- carton on the web, the AI estimates one (入数・外寸・重さ) from the
-- product's own size and weight and what such products usually ship in.
-- It is kept with from 'estimate': below everything else (a past PL, the
-- web, a measured value all win over it, and it never replaces them), and
-- with the AI's reason (note) so a person can see why.

alter table public.pc_carton_facts add column if not exists note text;

comment on column public.pc_carton_facts.note is
  'Why the values are what they are (the AI''s reason for an estimate).';

create or replace function public.pc_carton_rank(p text)
returns integer
language sql
immutable
set search_path to ''
as $$
  select case p when 'measured' then 3 when 'web' then 2 when 'piece' then 1 when 'pl' then 1
                when 'pl_ratio' then 1 when 'estimate' then 0 else -1 end
$$;

-- pc_carton_learn: 'estimate' accepted; an estimate never replaces an old
-- PL's weight (pl_ratio) either; the reason kept with the size.
do $$
declare
  def text;
  n int := 0;
  frag text;
begin
  select pg_get_functiondef('public.pc_carton_learn(jsonb)'::regprocedure) into def;

  frag := $f$src := case when e->>'from' = 'measured' then 'measured' else 'web' end;$f$;
  if position(frag in def) = 0 then raise exception 'pc_carton_learn: src line not found'; end if;
  def := replace(def, frag,
    $f$src := case e->>'from' when 'measured' then 'measured' when 'estimate' then 'estimate' else 'web' end;$f$);
  n := n + 1;

  frag := $f$case src when 'measured' then '出荷時に入れた値' else 'カタログ・Web（下調べ）' end,$f$;
  if position(frag in def) = 0 then raise exception 'pc_carton_learn: source text not found'; end if;
  def := replace(def, frag,
    $f$case src when 'measured' then '出荷時に入れた値' when 'estimate' then 'AIの見積もり（同じような商品から）' else 'カタログ・Web（下調べ）' end,$f$);
  n := n + 1;

  frag := $f$dims_from, kg_from, tare_kg, tare_from, packing_kg)$f$;
  if position(frag in def) = 0 then raise exception 'pc_carton_learn: column list not found'; end if;
  def := replace(def, frag, $f$dims_from, kg_from, tare_kg, tare_from, packing_kg, note)$f$);
  n := n + 1;

  frag := $f$src, case when kg is not null then src end, tare, case when tare is not null then src end, nullif(pk, 0))$f$;
  if position(frag in def) = 0 then raise exception 'pc_carton_learn: values not found'; end if;
  def := replace(def, frag,
    $f$src, case when kg is not null then src end, tare, case when tare is not null then src end, nullif(pk, 0),
            left(nullif(trim(e->>'note'), ''), 300))$f$);
  n := n + 1;

  -- an estimate's weight never replaces an old PL's (pl_ratio)
  frag := $f$(f.kg_from is null or f.kg_from = 'pl_ratio'$f$;
  if (length(def) - length(replace(def, frag, ''))) / length(frag) <> 2 then
    raise exception 'pc_carton_learn: pl_ratio rule not found twice';
  end if;
  def := replace(def, frag, $f$(f.kg_from is null or (f.kg_from = 'pl_ratio' and src <> 'estimate')$f$);
  n := n + 1;

  frag := $f$packing_kg = case when pk is null then f.packing_kg when pk = 0 then null else pk end,$f$;
  if position(frag in def) = 0 then raise exception 'pc_carton_learn: packing line not found'; end if;
  def := replace(def, frag, frag || $f$
      note = case when (excluded.pcs_per_carton is not null or excluded.l_cm is not null)
                       and public.pc_carton_rank(src) >= public.pc_carton_rank(f.dims_from)
                  then excluded.note else f.note end,$f$);
  n := n + 1;

  if n <> 6 then raise exception 'pc_carton_learn: % of 6 edits', n; end if;
  execute def;
end $$;

-- packing_carton_facts: the reason too.
do $$
declare
  def text;
  frag text := $f$'tare', f.tare_kg, 'tare_from', f.tare_from, 'packing', f.packing_kg));$f$;
begin
  select pg_get_functiondef('public.packing_carton_facts(text[])'::regprocedure) into def;
  if position(frag in def) = 0 then raise exception 'packing_carton_facts: object not found'; end if;
  execute replace(def, frag, $f$'tare', f.tare_kg, 'tare_from', f.tare_from, 'packing', f.packing_kg, 'note', f.note));$f$);
end $$;
