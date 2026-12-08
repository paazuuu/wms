-- ステップを飛ばす (0245): a step of a supplier's case passed without a
-- file — the supplier answered by phone, nothing was sent back to correct,
-- the order was confirmed by word, no invoice came, the goods came without
-- a delivery note. The step is recorded all the same, the counts carried on
-- from the step before (回信: as wished; 最終案: as answered; 正式発注: as
-- the final offer; 納品: what is still to come), and marked skipped so the
-- timeline says so. 請求・支払 skipped is a payment row marked skipped.
-- p: {case_id, kind: answer / reply / confirm / invoice / delivery,
--     happened_at, note}. The step's (or the invoice row's) id.

alter table public.pc_steps add column if not exists skipped boolean not null default false;
alter table public.pc_invoices add column if not exists skipped boolean not null default false;

create or replace function public.pc_step_skip(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_case bigint := nullif(p->>'case_id', '')::bigint;
  v_kind text := coalesce(p->>'kind', '');
  v_at timestamptz := coalesce(nullif(p->>'happened_at', '')::timestamptz, now());
  v_note text := coalesce(nullif(btrim(coalesce(p->>'note', '')), ''), 'スキップ（ファイルなし）');
  c public.pc_cases;
  v_lines jsonb;
  v_id bigint;
begin
  if v_kind not in ('answer', 'reply', 'confirm', 'invoice', 'delivery') then
    raise exception 'pc_step_kind';
  end if;
  if not (case when v_kind = 'delivery' then public.pc_can_receive() else public.pc_can_edit() end) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into c from public.pc_cases where id = v_case;
  if c.id is null then
    raise exception 'pc case % not found', v_case;
  end if;
  if c.status = 'closed' then
    raise exception 'pc_case_closed';
  end if;
  if v_kind = 'invoice' then
    insert into public.pc_invoices (case_id, paid_at, note, skipped, created_by, updated_at, updated_by)
    values (v_case, v_at, v_note, true, auth.uid(), now(), auth.uid())
    returning id into v_id;
    update public.pc_cases set updated_at = now(), updated_by = auth.uid() where id = v_case;
    return v_id;
  end if;
  select coalesce(jsonb_agg(case v_kind
           when 'answer' then jsonb_build_object('line_id', l.id, 'available_qty', coalesce(l.available_qty, l.wished_qty))
           when 'reply' then jsonb_build_object('line_id', l.id, 'reply_qty', coalesce(l.reply_qty, l.available_qty, l.wished_qty))
           when 'confirm' then jsonb_build_object('line_id', l.id,
                                 'confirmed_qty', coalesce(l.confirmed_qty, l.reply_qty, l.available_qty, l.wished_qty))
           else jsonb_build_object('line_id', l.id, 'delivered_qty',
                  greatest(coalesce(l.confirmed_qty, l.reply_qty, l.available_qty, l.wished_qty, 0) - coalesce(l.delivered_qty, 0), 0))
         end order by l.line_no), '[]'::jsonb)
    into v_lines
    from public.pc_lines l
   where l.case_id = v_case and not l.removed;
  v_id := public.pc_step_record(jsonb_build_object('case_id', v_case, 'kind', v_kind, 'lines', v_lines,
                                                   'happened_at', v_at, 'note', v_note));
  update public.pc_steps set skipped = true where id = v_id;
  return v_id;
end;
$$;
grant execute on function public.pc_step_skip(jsonb) to authenticated, service_role;
revoke execute on function public.pc_step_skip(jsonb) from public, anon;
