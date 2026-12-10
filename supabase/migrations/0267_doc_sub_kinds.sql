-- 0267: 書類の小分類（キャンセルのご連絡・輸出許可通知書・B/L・AWB）
--
-- pc_docs.sub names what an "other" document is: cancel_notice (the list of
-- what was cancelled, for the supplier), export_permit (輸出許可通知書, from
-- customs or the forwarder), bl_awb (B/L or AWB). Each is its own document
-- with its own versions. The app asks with kind 'other:<sub>' (pc_doc_add)
-- and gets sub back with each document.

alter table public.pc_docs add column if not exists sub text;
do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'pc_docs_sub_known') then
    alter table public.pc_docs add constraint pc_docs_sub_known
      check (sub is null or (kind = 'other' and sub in ('cancel_notice', 'export_permit', 'bl_awb')));
  end if;
end $$;
comment on column public.pc_docs.sub is
  '「その他」の書類の小分類: cancel_notice（キャンセルのご連絡）・export_permit（輸出許可通知書）・bl_awb（B/L・AWB）（0267）。';

do $do$
declare
  src text := pg_get_functiondef('public.pc_doc_add(jsonb)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, $x$  v_kind text := coalesce(p->>'kind', 'other');$x$,
                      $x$  v_kind text := split_part(coalesce(p->>'kind', 'other'), ':', 1);
  v_sub text := nullif(split_part(coalesce(p->>'kind', ''), ':', 2), '');$x$);
  dst := replace(dst, $x$   where slot = v_slot and kind = v_kind$x$,
                      $x$   where slot = v_slot and kind = v_kind and sub is not distinct from v_sub$x$);
  dst := replace(dst, $x$title, file_name, storage_path, note, slot)$x$, $x$title, file_name, storage_path, note, slot, sub)$x$);
  dst := replace(dst, $x$          nullif(btrim(coalesce(p->>'note', '')), ''), v_slot)$x$,
                      $x$          nullif(btrim(coalesce(p->>'note', '')), ''), v_slot, v_sub)$x$);
  if dst = src or (length(dst) - length(replace(dst, 'v_sub', ''))) / length('v_sub') <> 3 then
    raise exception 'pc_doc_add not changed as expected';
  end if;
  execute dst;
end $do$;

do $do$
declare
  src text := pg_get_functiondef('public.pc_doc_from_office(bigint,text,text,uuid)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, $x$   where slot = d.slot and kind = d.kind$x$,
                      $x$   where slot = d.slot and kind = d.kind and sub is not distinct from d.sub$x$);
  dst := replace(dst, $x$note, created_by, slot)$x$, $x$note, created_by, slot, sub)$x$);
  dst := replace(dst, $x$p_user, d.slot)$x$, $x$p_user, d.slot, d.sub)$x$);
  if dst = src or (length(dst) - length(replace(dst, 'd.sub', ''))) / length('d.sub') <> 2 then
    raise exception 'pc_doc_from_office not changed as expected';
  end if;
  execute dst;
end $do$;

do $do$
declare
  src text := pg_get_functiondef('public.pc_docs_list(jsonb)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, 'where d2.slot = d.slot and', 'where d2.slot = d.slot and d2.sub is not distinct from d.sub and');
  dst := replace(dst, 'where n.slot = d.slot and', 'where n.slot = d.slot and n.sub is not distinct from d.sub and');
  if dst = src or (length(dst) - length(replace(dst, 'sub is not distinct from d.sub', ''))) / length('sub is not distinct from d.sub') <> 2 then
    raise exception 'pc_docs_list not changed as expected';
  end if;
  execute dst;
end $do$;
