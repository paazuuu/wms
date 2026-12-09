-- 仕入先をファイルから (0251): the supplier of a 発注 file found without
-- asking — from its name (what is left once the 8-digit date, amounts and
-- words like 注文・回答・請求書 are taken away: 「20261127注文_新東光.xlsx」 →
-- 新東光) and from what the AI read inside it — and matched to the supplier
-- master by a key that ignores 株式会社 and the like, and by the short names
-- the supplier is known by (aliases, learnt as people confirm them). How
-- the suppliers of an order were decided is kept with it.

alter table public.delivery_suppliers add column if not exists aliases text[] not null default '{}';
alter table public.pc_orders add column if not exists supplier_detect jsonb;

-- A company name as a key: full-width folded, upper case, without 株式会社,
-- (株), Co., Ltd. and the like, spaces and punctuation.
create or replace function public.pc_name_key(p text)
returns text language sql immutable set search_path = '' as $$
  select regexp_replace(
           regexp_replace(upper(normalize(coalesce(p, ''), NFKC)),
             '株式会社|有限会社|合同会社|合資会社|\(株\)|\(有\)|㈱|㈲|CO\.?,? ?LTD\.?|CORPORATION|CORP\.?|INC\.?|LIMITED|LTD\.?', '', 'g'),
           '[[:space:][:punct:]・、。「」『』【】〔〕［］（）＿　]', '', 'g')
$$;

-- The names a file's name may hold: its parts without the date, amounts,
-- the extension and the words for what kind of document it is.
create or replace function public.pc_file_name_names(p text)
returns text[] language sql immutable set search_path = '' as $$
  select coalesce(array_agg(distinct t) filter (where length(t) >= 2), '{}')
    from (select btrim(regexp_replace(regexp_replace(part, '^[0-9]{6,8}', ''),
                   '注文回答|注文書|注文|発注希望|発注書|発注|希望リスト|希望|見積書|見積|回答書|回答|請求書|請求|仕入|納品書|納品|出荷|'
                   'パッキングリスト|インボイス|リスト|一覧|確定|返信|最新|修正|コピー|写し|控え', '', 'g')) as t
            from regexp_split_to_table(
                   regexp_replace(normalize(coalesce(p, ''), NFKC), '\.[A-Za-z0-9]{2,5}$', ''),
                   '[_・()（）\[\]［］【】、]+|\s{2,}') as part
           where btrim(part) !~ '^[0-9.,/\- ]+$') q
   where t !~ '^[0-9.,/\- ]*$'
     and t !~* '^(order|orders|invoice|quote|quotation|packing|list|copy|final|revised|draft|v[0-9]+)$'
$$;

-- The suppliers a file may be from. p: {file_name, supplier_text}.
-- {names: [{name, source}], matches: [{id, name, score, source, via}],
--  best: {…} | null, unknown: [{name, source}]}: names found in the file's
-- name (source file_name) or read inside it (file_content); a match by key
-- (100), by a learnt short name (95) or one name inside the other (80).
create or replace function public.pc_supplier_guess(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_names jsonb := '[]'::jsonb;
  v_matches jsonb := '[]'::jsonb;
  v_unknown jsonb := '[]'::jsonb;
  n jsonb;
  v_key text;
  m record;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  if nullif(btrim(coalesce(p->>'supplier_text', '')), '') is not null then
    v_names := v_names || jsonb_build_object('name', btrim(p->>'supplier_text'), 'source', 'file_content');
  end if;
  v_names := v_names || coalesce((select jsonb_agg(jsonb_build_object('name', x, 'source', 'file_name'))
                                    from unnest(public.pc_file_name_names(p->>'file_name')) x), '[]'::jsonb);
  for n in select value from jsonb_array_elements(v_names) loop
    v_key := public.pc_name_key(n->>'name');
    continue when length(v_key) < 2;
    select s.id, s.name,
           case when public.pc_name_key(s.name) = v_key then 100
                when exists (select 1 from unnest(s.aliases) a where public.pc_name_key(a) = v_key) then 95
                else 80 end as score,
           case when public.pc_name_key(s.name) = v_key then 'name'
                when exists (select 1 from unnest(s.aliases) a where public.pc_name_key(a) = v_key) then 'alias'
                else 'part' end as via
      into m
      from public.delivery_suppliers s
     where s.status = 'active' and s.name !~ '^未確認'
       and (public.pc_name_key(s.name) = v_key
            or exists (select 1 from unnest(s.aliases) a where public.pc_name_key(a) = v_key)
            or (length(public.pc_name_key(s.name)) >= 2 and length(v_key) >= 2
                and (position(v_key in public.pc_name_key(s.name)) > 0 or position(public.pc_name_key(s.name) in v_key) > 0)))
     order by 3 desc, length(s.name)
     limit 1;
    if m.id is null then
      v_unknown := v_unknown || n;
    elsif not exists (select 1 from jsonb_array_elements(v_matches) x where (x->>'id')::bigint = m.id) then
      v_matches := v_matches || jsonb_build_object('id', m.id, 'name', m.name, 'score', m.score, 'via', m.via,
                                                   'source', n->>'source', 'found', n->>'name');
    end if;
    m := null;
  end loop;
  return jsonb_build_object(
    'names', v_names,
    'matches', v_matches,
    'best', (select x from jsonb_array_elements(v_matches) x order by (x->>'score')::int desc,
             (x->>'source' = 'file_content') desc limit 1),
    'unknown', v_unknown);
end;
$$;

-- A supplier registered from the name found (or the one already there by
-- that name), the name read also kept as a short name. p: {name, alias}.
-- Its id.
create or replace function public.pc_supplier_add(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_name text := nullif(btrim(coalesce(p->>'name', '')), '');
  v_alias text := nullif(btrim(coalesce(p->>'alias', '')), '');
  v_id bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_name is null or length(public.pc_name_key(v_name)) < 2 then
    raise exception 'pc_supplier_name_required';
  end if;
  select id into v_id from public.delivery_suppliers
   where public.pc_name_key(name) = public.pc_name_key(v_name)
      or exists (select 1 from unnest(aliases) a where public.pc_name_key(a) = public.pc_name_key(v_name))
   order by id limit 1;
  if v_id is null then
    insert into public.delivery_suppliers (name, kind, notes)
    values (v_name, 'supplier', 'ファイルから登録')
    returning id into v_id;
  end if;
  if v_alias is not null and public.pc_name_key(v_alias) <> public.pc_name_key(v_name) then
    update public.delivery_suppliers set aliases = array(select distinct x from unnest(aliases || v_alias) x), updated_at = now()
     where id = v_id;
  end if;
  return v_id;
end;
$$;

-- A short name learnt for a supplier (a person chose it for a file whose
-- name said so). Whether it was added.
create or replace function public.pc_supplier_learn(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'supplier_id', '')::bigint;
  v_alias text := nullif(btrim(coalesce(p->>'alias', '')), '');
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_id is null or v_alias is null or length(public.pc_name_key(v_alias)) < 2 then
    return false;
  end if;
  -- A name another supplier goes by is not taken.
  if exists (select 1 from public.delivery_suppliers s
              where s.id <> v_id and (public.pc_name_key(s.name) = public.pc_name_key(v_alias)
                                      or exists (select 1 from unnest(s.aliases) a where public.pc_name_key(a) = public.pc_name_key(v_alias)))) then
    return false;
  end if;
  update public.delivery_suppliers
     set aliases = array(select distinct x from unnest(aliases || v_alias) x), updated_at = now()
   where id = v_id and public.pc_name_key(name) <> public.pc_name_key(v_alias)
     and not exists (select 1 from unnest(aliases) a where public.pc_name_key(a) = public.pc_name_key(v_alias));
  return found;
end;
$$;

grant execute on function public.pc_name_key(text), public.pc_file_name_names(text) to authenticated, service_role;
grant execute on function public.pc_supplier_guess(jsonb), public.pc_supplier_add(jsonb), public.pc_supplier_learn(jsonb)
  to authenticated, service_role;
revoke execute on function public.pc_supplier_guess(jsonb), public.pc_supplier_add(jsonb), public.pc_supplier_learn(jsonb)
  from public, anon;

-- An order keeps how its suppliers were decided (found in the file, chosen
-- or changed by a person): {file_name, names, matches, picked: [{id, name,
-- how: auto | manual | new}], changed}.
do $$
declare
  v_def text := pg_get_functiondef('public.pc_order_create(jsonb)'::regprocedure);
  v_new text;
begin
  v_new := replace(v_def,
    $a$          auth.uid())
  returning id into v_id;
$a$,
    $b$          auth.uid())
  returning id into v_id;
  if jsonb_typeof(p->'supplier_detect') = 'object' then
    update public.pc_orders set supplier_detect = p->'supplier_detect' where id = v_id;
  end if;
$b$);
  if v_new = v_def then
    raise exception 'pc_order_create: no change';
  end if;
  execute v_new;
end $$;
