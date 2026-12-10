-- 0264: 書類のスロット・ONLYOFFICE で品番から JAN を埋める
--
-- 1. pc_docs.slot: one step's documents (発注表, 問い合わせ, インボイス …) of
--    one order, case or shipment are kept in up to 10 slots side by side —
--    a draft and a final, or one per supplier's version — each with its own
--    versions (v1, v2 … every save kept). The old documents are slot 1.
-- 2. office_known_jans(p_user, p): the JANs already known for 品番 (the
--    knowledge first, then our products, suppliers' codes, earlier files,
--    the catalogs, the web before — jans_by_code), for the ONLYOFFICE
--    plugin's 「品番から JAN を埋める」 button. Called by the office-jan
--    function only (service role), for the person the editor was opened for:
--    their own rights are checked, nothing is written, nothing is asked of
--    the web.

alter table public.pc_docs add column if not exists slot smallint not null default 1;
do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'pc_docs_slot_range') then
    alter table public.pc_docs add constraint pc_docs_slot_range check (slot between 1 and 10);
  end if;
end $$;
comment on column public.pc_docs.slot is
  '同じ段階の書類を並べて置く枠（1〜10）。枠ごとに版（v1, v2 …）を持つ（0264）。';

-- pc_doc_add: the slot asked for (1 when none); versions counted per slot.
do $do$
declare
  src text := pg_get_functiondef('public.pc_doc_add(jsonb)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, $x$  v_version integer;
$x$, $x$  v_version integer;
  v_slot integer := coalesce(nullif(p->>'slot', '')::integer, 1);
$x$);
  dst := replace(dst, $x$    raise exception 'not permitted';
  end if;
$x$, $x$    raise exception 'not permitted';
  end if;
  if v_slot < 1 or v_slot > 10 then
    raise exception 'pc_doc_slot';
  end if;
$x$);
  dst := replace(dst, $x$select coalesce(max(version), 0) + 1 into v_version from public.pc_docs
   where kind = v_kind$x$, $x$select coalesce(max(version), 0) + 1 into v_version from public.pc_docs
   where slot = v_slot and kind = v_kind$x$);
  dst := replace(dst, $x$insert into public.pc_docs (order_id, case_id, shipment_id, kind, version, title, file_name, storage_path, note)
  values (v_order, v_case, v_ship, v_kind, v_version,$x$, $x$insert into public.pc_docs (order_id, case_id, shipment_id, kind, version, title, file_name, storage_path, note, slot)
  values (v_order, v_case, v_ship, v_kind, v_version,$x$);
  dst := replace(dst, $x$          nullif(btrim(coalesce(p->>'note', '')), ''))
  returning id into v_id;$x$, $x$          nullif(btrim(coalesce(p->>'note', '')), ''), v_slot)
  returning id into v_id;$x$);
  dst := replace(dst, $x$return jsonb_build_object('id', v_id, 'version', v_version);$x$,
                      $x$return jsonb_build_object('id', v_id, 'version', v_version, 'slot', v_slot);$x$);
  if dst = src or (length(dst) - length(replace(dst, 'v_slot', ''))) / length('v_slot') <> 6 then
    raise exception 'pc_doc_add not changed as expected';
  end if;
  execute dst;
end $do$;

-- pc_doc_from_office: the edited file is the next version of its own slot.
do $do$
declare
  src text := pg_get_functiondef('public.pc_doc_from_office(bigint,text,text,uuid)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, $x$select coalesce(max(version), 0) + 1 into v_version from public.pc_docs
   where kind = d.kind$x$, $x$select coalesce(max(version), 0) + 1 into v_version from public.pc_docs
   where slot = d.slot and kind = d.kind$x$);
  dst := replace(dst, $x$insert into public.pc_docs (order_id, case_id, shipment_id, kind, version, title, file_name, storage_path, note, created_by)
  values (d.order_id, d.case_id, d.shipment_id, d.kind, v_version,$x$, $x$insert into public.pc_docs (order_id, case_id, shipment_id, kind, version, title, file_name, storage_path, note, created_by, slot)
  values (d.order_id, d.case_id, d.shipment_id, d.kind, v_version,$x$);
  dst := replace(dst, $x$          p_path, 'ONLYOFFICE: v' || d.version || ' を編集', p_user)$x$,
                      $x$          p_path, 'ONLYOFFICE: v' || d.version || ' を編集', p_user, d.slot)$x$);
  dst := replace(dst, $x$return jsonb_build_object('id', v_id, 'version', v_version);$x$,
                      $x$return jsonb_build_object('id', v_id, 'version', v_version, 'slot', d.slot);$x$);
  if dst = src or (length(dst) - length(replace(dst, 'd.slot', ''))) / length('d.slot') <> 3 then
    raise exception 'pc_doc_from_office not changed as expected';
  end if;
  execute dst;
end $do$;

-- pc_docs_list: the latest version and the count of versions per slot.
do $do$
declare
  src text := pg_get_functiondef('public.pc_docs_list(jsonb)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, 'where d2.kind = d.kind', 'where d2.slot = d.slot and d2.kind = d.kind');
  dst := replace(dst, 'where n.kind = d.kind', 'where n.slot = d.slot and n.kind = d.kind');
  if dst = src or (length(dst) - length(replace(dst, '.slot = d.slot', ''))) / length('.slot = d.slot') <> 2 then
    raise exception 'pc_docs_list not changed as expected';
  end if;
  execute dst;
end $do$;

-- The JANs already known for the 品番 of a sheet open in ONLYOFFICE.
create or replace function public.office_known_jans(p_user uuid, p jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_e jsonb;
  v_out jsonb := '[]'::jsonb;
  v_rest jsonb := '[]'::jsonb;
  v_key text;
  v_mkey text;
  v_jan text;
begin
  if p_user is null then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  -- The rights checked are those of the person the editor was opened for.
  perform set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for v_e in select value from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 2000 loop
    v_key := public.pc_code_key(v_e->>'code');
    v_mkey := public.pc_maker_key(v_e->>'maker');
    continue when length(coalesce(v_key, '')) < 3;
    v_jan := null;
    select n.jan into v_jan from public.product_knowledge n
     where not n.archived and n.jan ~ '^[0-9]{8,14}$' and n.code_key = v_key
       and (n.maker_key = v_mkey or n.maker_key = '' or v_mkey = '')
     order by n.verified desc, (n.maker_key = v_mkey) desc, n.updated_at desc
     limit 1;
    if v_jan is not null then
      v_out := v_out || jsonb_build_array(jsonb_build_object('key', v_e->'key', 'jan', v_jan, 'source', 'knowledge'));
    else
      v_rest := v_rest || jsonb_build_array(jsonb_build_object('key', v_e->'key', 'code', v_e->>'code', 'maker', v_e->>'maker'));
    end if;
  end loop;
  if jsonb_array_length(v_rest) > 0 then
    begin
      v_out := v_out || coalesce(public.jans_by_code(v_rest), '[]'::jsonb);
    exception when others then
      -- Without the rights to see products, the knowledge alone answers.
      null;
    end;
  end if;
  return v_out;
end;
$$;
revoke execute on function public.office_known_jans(uuid, jsonb) from public, anon, authenticated;
grant execute on function public.office_known_jans(uuid, jsonb) to service_role;
comment on function public.office_known_jans(uuid, jsonb) is
  'ONLYOFFICE のプラグイン「品番から JAN を埋める」用: 分かっている JAN だけを返す（ナレッジ→自社商品・仕入先コード・過去のファイル・カタログ・以前のWeb結果）。office-jan 関数だけが呼ぶ（0264）。';
