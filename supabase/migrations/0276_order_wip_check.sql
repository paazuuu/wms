-- 0276: 一時保存と未処理の印.
--  * pc_orders.wip: the new-order table as a person left it (its rows, what
--    was found for each, which were settled) on an order not yet saved
--    (作成中, draft) — kept with 一時保存 and brought back when the draft is
--    opened again; let go when the order is saved.
--  * check_state on the order's lines and the cases' lines: 'unconfirmed'
--    for a line saved while neither its 品番 nor its JAN had shown it right
--    (未処理). It stays until a person fixes the line (pc_order_line_fix).
--  * pc_order_line_fix: an order's line put right after it was saved —
--    the order's line and every case's line made from it, with how (fix).

alter table public.pc_orders add column if not exists wip jsonb;
alter table public.pc_order_lines add column if not exists check_state text;
alter table public.pc_lines add column if not exists check_state text;

comment on column public.pc_orders.wip is
  '一時保存した新しい発注の表（0276）: 行・照合の結果・人が直した印。作成中の注文だけ。保存すると消える。';
comment on column public.pc_order_lines.check_state is
  '未処理の印（0276）: unconfirmed = 品番でも JAN でも確かめられないまま保存された行。人が直すと消える。';
comment on column public.pc_lines.check_state is
  '未処理の印（0276）。注文の明細から写される。';

do $x$
declare
  v_def text;
  v_new text;
begin
  -- pc_order_create: the mark kept on the order's line and given to the cases; the table let go.
  select pg_get_functiondef('public.pc_order_create(jsonb)'::regprocedure) into v_def;
  v_new := replace(v_def,
    $a$code_found_url, extra, fix)
    values (v_id, i,$a$,
    $a$code_found_url, extra, fix, check_state)
    values (v_id, i,$a$);
  v_new := replace(v_new,
    $a$|| jsonb_build_object('by', auth.uid()) end);$a$,
    $a$|| jsonb_build_object('by', auth.uid()) end,
            nullif(btrim(coalesce(e->>'check', '')), ''));$a$);
  v_new := replace(v_new, $a$'fix', ol.fix)$a$, $a$'fix', ol.fix, 'check', ol.check_state)$a$);
  v_new := replace(v_new, $a$updated_by = auth.uid(), updated_at = now(), draft = false$a$,
    $a$updated_by = auth.uid(), updated_at = now(), draft = false, wip = null$a$);
  if (length(v_new) - length(replace(v_new, 'check', ''))) / 5 - (length(v_def) - length(replace(v_def, 'check', ''))) / 5 <> 4
     or position('wip = null' in v_new) = 0 then
    raise exception 'pc_order_create: unexpected definition';
  end if;
  execute v_new;

  -- pc_line_add: the case's line keeps it.
  select pg_get_functiondef('public.pc_line_add(bigint, jsonb, text)'::regprocedure) into v_def;
  v_new := replace(v_def, $a$code_found_url, extra, fix)
  values (p_case,$a$, $a$code_found_url, extra, fix, check_state)
  values (p_case,$a$);
  v_new := replace(v_new, $a$then e->'fix' end)
  returning id into v_id;$a$, $a$then e->'fix' end,
          nullif(btrim(coalesce(e->>'check', '')), ''))
  returning id into v_id;$a$);
  if (length(v_new) - length(replace(v_new, 'check', ''))) / 5 - (length(v_def) - length(replace(v_def, 'check', ''))) / 5 <> 2 then
    raise exception 'pc_line_add: unexpected definition';
  end if;
  execute v_new;

  -- pc_order_add_supplier: a supplier added later gets the same lines.
  select pg_get_functiondef('public.pc_order_add_supplier(jsonb)'::regprocedure) into v_def;
  v_new := replace(v_def, $a$'fix', ol.fix)$a$, $a$'fix', ol.fix, 'check', ol.check_state)$a$);
  if v_new = v_def then
    raise exception 'pc_order_add_supplier: unexpected definition';
  end if;
  execute v_new;
end;
$x$;

-- The new-order table kept as it is (一時保存) on an order not yet saved.
create or replace function public.pc_order_wip_save(p_id bigint, p jsonb)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_orders
     set wip = case when jsonb_typeof(p) = 'object' then p end,
         title = coalesce(nullif(btrim(coalesce(p->>'title', '')), ''), title),
         class_code = coalesce(nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''), class_code),
         warehouse_id = coalesce(nullif(p->>'warehouse_id', '')::bigint, warehouse_id),
         wish_date = coalesce(nullif(p->>'wish_date', '')::date, wish_date),
         updated_at = now(),
         updated_by = auth.uid()
   where id = p_id and draft and closed_at is null;
  if not found then
    raise exception 'pc_order_not_draft';
  end if;
  return true;
end;
$$;

-- An order's line put right after the order was saved: its JAN, 品番, maker
-- and name, on the order's line and on every case's line made from it; the
-- 未処理 mark let go; how it was settled kept (fix). How many case lines.
create or replace function public.pc_order_line_fix(p jsonb)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id bigint := nullif(p->>'order_line_id', '')::bigint;
  v_jan text := nullif(regexp_replace(coalesce(p->>'jan_code', ''), '[^0-9]', '', 'g'), '');
  v_fix jsonb := case when jsonb_typeof(p->'fix') = 'object' then p->'fix' || jsonb_build_object('by', auth.uid()) end;
  v_n integer;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_order_lines
     set jan_code = v_jan,
         product_code = nullif(btrim(coalesce(p->>'product_code', '')), ''),
         maker = nullif(btrim(coalesce(p->>'maker', '')), ''),
         name = nullif(btrim(coalesce(p->>'name', '')), ''),
         jan_found = coalesce(nullif(regexp_replace(coalesce(p->>'jan_found', ''), '[^0-9]', '', 'g'), ''), jan_found),
         fix = coalesce(v_fix, fix),
         check_state = null
   where id = v_id;
  if not found then
    raise exception 'pc_order_line_not_found';
  end if;
  update public.pc_lines
     set jan_code = v_jan,
         product_id = (select pr.id from public.products pr where v_jan is not null and pr.jan_code = v_jan limit 1),
         product_code = nullif(btrim(coalesce(p->>'product_code', '')), ''),
         maker = nullif(btrim(coalesce(p->>'maker', '')), ''),
         name = nullif(btrim(coalesce(p->>'name', '')), ''),
         jan_found = coalesce(nullif(regexp_replace(coalesce(p->>'jan_found', ''), '[^0-9]', '', 'g'), ''), jan_found),
         fix = coalesce(v_fix, fix),
         check_state = null,
         updated_at = now()
   where order_line_id = v_id;
  get diagnostics v_n = row_count;
  return v_n;
end;
$$;

grant execute on function public.pc_order_wip_save(bigint, jsonb) to authenticated;
grant execute on function public.pc_order_line_fix(jsonb) to authenticated;
revoke execute on function public.pc_order_wip_save(bigint, jsonb) from public, anon;
revoke execute on function public.pc_order_line_fix(jsonb) from public, anon;
