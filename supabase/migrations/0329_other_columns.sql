-- 0329 その他の項目: what a file's row said beside the columns a step needs
-- (見積NO, 納品書番号, 出荷予定 …, its 備考, 金額 and 入数). Each step keeps its
-- own in its snapshot, so a later file with the same heading writes over
-- nothing; a delivery note's or bill's lines keep theirs in one column,
-- whatever the headings are. pc_lines.extra stays as it was: the latest.

alter table public.pc_receipt_lines add column if not exists extra jsonb;
comment on column public.pc_receipt_lines.extra is 'その他の項目: the row''s other columns by heading (0329)';

-- {"extra": {heading: value}} of what is written, {} when nothing is:
-- at most 60 headings, 300 letters each. [p_note]: its 備考, added.
create or replace function public.pc_file_extra(p_extra jsonb, p_note text)
returns jsonb language sql immutable set search_path = '' as $$
  with kept as (
    select left(btrim(e.key), 60) as k, left(btrim(e.value), 300) as v
      from jsonb_each_text(case when jsonb_typeof(p_extra) = 'object' then p_extra else '{}'::jsonb end) e
     where btrim(coalesce(e.value, '')) <> '' and btrim(e.key) <> ''
     order by e.key
     limit 60
  ), made as (
    select coalesce((select jsonb_object_agg(k, v) from kept), '{}'::jsonb)
           || case when btrim(coalesce(p_note, '')) = '' then '{}'::jsonb
                   else jsonb_build_object('備考', left(btrim(p_note), 300)) end as x
  )
  select case when x = '{}'::jsonb then '{}'::jsonb else jsonb_build_object('extra', x) end from made
$$;
revoke execute on function public.pc_file_extra(jsonb, text) from public, anon, authenticated;

do $mig$
declare
  def text;
  s record;
begin
  for s in
    select * from (values
      -- The wish.
      (1, 'pc_case_create(jsonb)',
       $f$v_snap := v_snap || jsonb_build_object('line_id', v_line, 'wished_qty', public.pc_int(e->>'wished_qty'));$f$,
       $t$v_snap := v_snap || (jsonb_build_object('line_id', v_line, 'wished_qty', public.pc_int(e->>'wished_qty'))
                         || public.pc_file_extra(e->'extra', e->>'note'));$t$),
      -- The steps after: 'file_extra' is what this file said of the line.
      (11, 'pc_step_record(jsonb)',
       $f$v_snap := v_snap || jsonb_build_object('line_id', v_line, 'available', v_av, 'available_qty', v_qty,
                                             'unit_price', public.pc_num(e->>'unit_price'));$f$,
       $t$v_snap := v_snap || (jsonb_build_object('line_id', v_line, 'available', v_av, 'available_qty', v_qty,
                                              'unit_price', public.pc_num(e->>'unit_price'))
                           || public.pc_file_extra(e->'file_extra', null));$t$),
      (12, 'pc_step_record(jsonb)',
       $f$v_snap := v_snap || jsonb_build_object('line_id', v_line, 'reply_qty', v_qty);$f$,
       $t$v_snap := v_snap || (jsonb_build_object('line_id', v_line, 'reply_qty', v_qty)
                           || public.pc_file_extra(e->'file_extra', null));$t$),
      (13, 'pc_step_record(jsonb)',
       $f$v_snap := v_snap || jsonb_build_object('line_id', v_line, 'confirmed_qty', v_qty);$f$,
       $t$v_snap := v_snap || (jsonb_build_object('line_id', v_line, 'confirmed_qty', v_qty)
                           || public.pc_file_extra(e->'file_extra', null));$t$),
      -- None came, but the paper says why (欠品 …): kept with a count of 0.
      (14, 'pc_step_record(jsonb)',
       $f$      if v_qty = 0 then
        continue;$f$,
       $t$      if v_qty = 0 then
        if public.pc_file_extra(e->'file_extra', null) <> '{}'::jsonb then
          v_snap := v_snap || (jsonb_build_object('line_id', v_line, 'delivered_qty', 0)
                               || public.pc_file_extra(e->'file_extra', null));
        end if;
        continue;$t$),
      (15, 'pc_step_record(jsonb)',
       $f$v_snap := v_snap || jsonb_build_object('line_id', v_line, 'delivered_qty', v_qty);$f$,
       $t$v_snap := v_snap || (jsonb_build_object('line_id', v_line, 'delivered_qty', v_qty)
                           || public.pc_file_extra(e->'file_extra', null));$t$),
      -- A delivery note or a bill: with its line, and with each order's 納品.
      (21, 'pc_receipt_save(jsonb)',
       $f$           back = coalesce(public.pc_int(e->>'qty'), 0) < 0$f$,
       $t$           back = coalesce(public.pc_int(e->>'qty'), 0) < 0,
           extra = public.pc_file_extra(e->'extra', null)->'extra'$t$),
      (22, 'pc_receipt_save(jsonb)',
       $f$'delivered_qty', case when rl.back then -x.qty else x.qty end))$f$,
       $t$'delivered_qty', case when rl.back then -x.qty else x.qty end,
                                                    'file_extra', public.pc_file_extra(rl.extra, rl.note)->'extra'))$t$)
    ) v(n, fn, was, now_is) order by n
  loop
    select pg_get_functiondef(('public.' || s.fn)::regprocedure) into def;
    if position(s.was in def) = 0 then
      raise exception '% (%): not found: %', s.fn, s.n, s.was;
    end if;
    execute replace(def, s.was, s.now_is);
  end loop;
end $mig$;
