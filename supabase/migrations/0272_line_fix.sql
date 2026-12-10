-- 0272: 人が直した行の印 — a line whose JAN or 品番 a person settled after
-- the check (the 品番 preferred: the JAN found for it taken in place of the
-- file's; the JAN preferred: the 品番 found for it taken; or typed and
-- confirmed by hand). [fix] keeps how ({kind: code | jan | manual | ai,
-- file_jan, file_code, at, by}); it goes with the order's line to each
-- case's line, so every step after (delivery, packing, invoice) works
-- from the corrected line and shows it was corrected.
-- The stronger AI's 30-day rest (0260) is no longer used: a row is asked of
-- it at most once per check of a file (the app's limit), and again when a
-- person asks for that row.

alter table public.pc_order_lines add column if not exists fix jsonb;
alter table public.pc_lines add column if not exists fix jsonb;

comment on column public.pc_order_lines.fix is
  '人が直した印（0272）: {kind: code=品番を優先 | jan=JANを優先 | manual=手で直して確定 | ai=この行をAIで調べ直して採用, file_jan, file_code, at, by}。';
comment on column public.pc_lines.fix is
  '人が直した印（0272）。注文の明細から写される。';
comment on table public.ai_strong_tries is
  '強いAI（書類用のモデル）で調べて見つからなかった品番とJANの記録（0260）。0272 からは調べ直しを止めるためには使わない（記録のみ）。';

do $x$
declare
  v_def text;
  v_new text;
begin
  -- pc_order_create: the mark kept on the order's line and given to the cases.
  select pg_get_functiondef('public.pc_order_create(jsonb)'::regprocedure) into v_def;
  v_new := replace(v_def,
    $a$code_found, code_found_source, code_found_url, extra)
    values (v_id, i,$a$,
    $a$code_found, code_found_source, code_found_url, extra, fix)
    values (v_id, i,$a$);
  v_new := replace(v_new,
    $a$then e->'extra' end);
  end loop;$a$,
    $a$then e->'extra' end,
            case when jsonb_typeof(e->'fix') = 'object' then e->'fix' || jsonb_build_object('by', auth.uid()) end);
  end loop;$a$);
  v_new := replace(v_new, $a$'extra', ol.extra)$a$, $a$'extra', ol.extra, 'fix', ol.fix)$a$);
  if (length(v_new) - length(replace(v_new, 'fix', ''))) / 3 - (length(v_def) - length(replace(v_def, 'fix', ''))) / 3 <> 5 then
    raise exception 'pc_order_create: unexpected definition';
  end if;
  execute v_new;

  -- pc_line_add: the case's line keeps it.
  select pg_get_functiondef('public.pc_line_add(bigint, jsonb, text)'::regprocedure) into v_def;
  v_new := replace(v_def, $a$code_found_url, extra)
  values (p_case,$a$, $a$code_found_url, extra, fix)
  values (p_case,$a$);
  v_new := replace(v_new, $a$then e->'extra' end)
  returning id into v_id;$a$, $a$then e->'extra' end,
          case when jsonb_typeof(e->'fix') = 'object' then e->'fix' end)
  returning id into v_id;$a$);
  if (length(v_new) - length(replace(v_new, 'fix', ''))) / 3 - (length(v_def) - length(replace(v_def, 'fix', ''))) / 3 <> 3 then
    raise exception 'pc_line_add: unexpected definition';
  end if;
  execute v_new;

  -- pc_order_add_supplier: a supplier added later gets the same lines.
  select pg_get_functiondef('public.pc_order_add_supplier(jsonb)'::regprocedure) into v_def;
  v_new := replace(v_def, $a$'extra', ol.extra)$a$, $a$'extra', ol.extra, 'fix', ol.fix)$a$);
  if v_new = v_def then
    raise exception 'pc_order_add_supplier: unexpected definition';
  end if;
  execute v_new;
end;
$x$;

-- What a person settled kept in the knowledge (0246): the 品番 (and maker)
-- has this JAN — marked checked by a person. The name, weight and size it
-- has are left as they are; a name is set only where it had none.
create or replace function public.knowledge_confirm(p jsonb)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_code text := nullif(btrim(coalesce(p->>'code', '')), '');
  v_jan text := nullif(regexp_replace(coalesce(p->>'jan', ''), '[^0-9]', '', 'g'), '');
  v_maker text := nullif(btrim(coalesce(p->>'maker', '')), '');
  v_id bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_code is null or length(public.pc_code_key(v_code)) < 2 then
    raise exception 'knowledge_code_required';
  end if;
  if v_jan is null or not public.jan_check_ok(v_jan) then
    raise exception 'knowledge_bad_jan';
  end if;
  select id into v_id from public.product_knowledge
   where code_key = public.pc_code_key(v_code) and maker_key = public.pc_maker_key(v_maker);
  if v_id is null then
    insert into public.product_knowledge (code, code_key, maker, maker_key, jan, name, source, sources, verified, created_by, updated_by)
    values (v_code, public.pc_code_key(v_code), v_maker, public.pc_maker_key(v_maker), v_jan,
            nullif(btrim(coalesce(p->>'name', '')), ''), 'manual', '{"jan": "manual"}'::jsonb, true, auth.uid(), auth.uid())
    returning id into v_id;
  else
    update public.product_knowledge
       set jan = v_jan,
           name = coalesce(name, nullif(btrim(coalesce(p->>'name', '')), '')),
           sources = sources || '{"jan": "manual"}'::jsonb,
           verified = true,
           archived = false,
           updated_at = now(),
           updated_by = auth.uid()
     where id = v_id;
  end if;
  return v_id;
end;
$$;

grant execute on function public.knowledge_confirm(jsonb) to authenticated;
revoke execute on function public.knowledge_confirm(jsonb) from public, anon;
