-- 0280: 正式発注のあとに、ある仕入先の案件だけに商品を足す。
--
-- pc_case_lines_add(p) p: {case_id, lines: [{jan_code, product_code, maker, name, class_code, wished_qty, note}]}
--   → 足した案件の行の id（配列）。
--   注文に属する案件なら、注文の行（pc_order_lines）も足して結び付ける（注文の商品表・集計に出る）。
--   ほかの仕入先の案件には足さない。確定数はアプリが正式発注の段階として続けて記録する。

create or replace function public.pc_case_lines_add(p jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $a$
declare
  c public.pc_cases;
  e jsonb;
  v_ol bigint;
  v_id bigint;
  v_out jsonb := '[]'::jsonb;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into c from public.pc_cases where id = nullif(p->>'case_id', '')::bigint;
  if c.id is null then
    raise exception 'pc case not found';
  end if;
  if c.status = 'closed' then
    raise exception 'pc_case_closed';
  end if;
  for e in
    select x from jsonb_array_elements(case when jsonb_typeof(p->'lines') = 'array' then p->'lines' else '[]'::jsonb end) x
  loop
    if nullif(regexp_replace(coalesce(e->>'jan_code', ''), '[^0-9]', '', 'g'), '') is null
       and nullif(btrim(coalesce(e->>'product_code', '')), '') is null
       and nullif(btrim(coalesce(e->>'name', '')), '') is null then
      continue;
    end if;
    v_ol := null;
    if c.order_id is not null then
      insert into public.pc_order_lines (order_id, line_no, jan_code, maker, product_code, name, class_code, wished_qty, note)
      values (c.order_id,
              coalesce((select max(line_no) from public.pc_order_lines where order_id = c.order_id), 0) + 1,
              nullif(regexp_replace(coalesce(e->>'jan_code', ''), '[^0-9]', '', 'g'), ''),
              nullif(btrim(coalesce(e->>'maker', '')), ''),
              nullif(btrim(coalesce(e->>'product_code', '')), ''),
              nullif(btrim(coalesce(e->>'name', '')), ''),
              nullif(upper(btrim(coalesce(e->>'class_code', ''))), ''),
              public.pc_int(e->>'wished_qty'),
              nullif(btrim(coalesce(e->>'note', '')), ''))
      returning id into v_ol;
    end if;
    v_id := public.pc_line_add(c.id, e || jsonb_build_object('order_line_id', v_ol), 'inquiry');
    v_out := v_out || to_jsonb(v_id);
  end loop;
  update public.pc_cases set updated_at = now(), updated_by = auth.uid() where id = c.id;
  return v_out;
end;
$a$;

revoke all on function public.pc_case_lines_add(jsonb) from public, anon;
grant execute on function public.pc_case_lines_add(jsonb) to authenticated;
