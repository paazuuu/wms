-- 0266: 未納品のキャンセル（取引を完了させるため）
--
-- A supplier may not deliver some products in time: what came is shipped,
-- and what did not come is cancelled. The cancelled count is taken off the
-- line's 確定数 (so nothing waits for it: alerts, 納品待ち, the order's
-- progress) and kept on the line (cancelled_qty, cancelled_at); each
-- cancellation is a change in 修正履歴 (before → after, who, when, why).
-- A case with nothing left to wait for becomes 納品済み.
--
--   pc_lines_cancel(p) p: {case_id, note, lines: [{line_id, qty}]} → lines cancelled

alter table public.pc_lines add column if not exists cancelled_qty integer;
alter table public.pc_lines add column if not exists cancelled_at timestamptz;
comment on column public.pc_lines.cancelled_qty is
  '納品されずにキャンセルした数（確定数から引いた数の合計）（0266）。';

create or replace function public.pc_lines_cancel(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_case bigint := nullif(p->>'case_id', '')::bigint;
  v_note text := nullif(btrim(coalesce(p->>'note', '')), '');
  e jsonb;
  v_id bigint;
  v_qty integer;
  l public.pc_lines;
  v_before jsonb;
  v_after jsonb;
  n integer := 0;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if not exists (select 1 from public.pc_cases where id = v_case and status <> 'closed') then
    raise exception 'pc_case_closed';
  end if;
  for e in select value from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) loop
    v_id := nullif(e->>'line_id', '')::bigint;
    v_qty := public.pc_int(e->>'qty');
    continue when v_qty is null or v_qty <= 0;
    select * into l from public.pc_lines where id = v_id and case_id = v_case and not removed for update;
    if l.id is null then
      raise exception 'pc line % not found', v_id;
    end if;
    if l.confirmed_qty is null then
      raise exception 'pc_line_not_confirmed';
    end if;
    if v_qty > l.confirmed_qty - coalesce(l.delivered_qty, 0) then
      raise exception 'pc_cancel_too_many';
    end if;
    v_before := to_jsonb(l) - 'updated_at';
    update public.pc_lines
       set confirmed_qty = confirmed_qty - v_qty,
           cancelled_qty = coalesce(cancelled_qty, 0) + v_qty,
           cancelled_at = now(),
           updated_at = now()
     where id = v_id;
    select to_jsonb(x) - 'updated_at' into v_after from public.pc_lines x where x.id = v_id;
    insert into public.pc_line_changes (case_id, line_id, before, after, note)
    values (v_case, v_id, v_before, v_after, 'キャンセル（未納品 ' || v_qty || '）' || coalesce('：' || v_note, ''));
    n := n + 1;
  end loop;
  -- Nothing left to wait for from this supplier: delivered.
  if n > 0 and not exists (select 1 from public.pc_lines x
                            where x.case_id = v_case and not x.removed
                              and coalesce(x.confirmed_qty, 0) > coalesce(x.delivered_qty, 0)) then
    update public.pc_cases set status = 'delivered', updated_at = now()
     where id = v_case and status = 'confirmed';
  end if;
  return n;
end;
$$;
grant execute on function public.pc_lines_cancel(jsonb) to authenticated, service_role;
revoke execute on function public.pc_lines_cancel(jsonb) from public, anon;
