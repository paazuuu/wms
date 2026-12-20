-- 0306: 仕入先 — found in a file and registered by itself, later files put
-- with the supplier they are like, and two suppliers made one (統合) or one
-- made two (分離) when that was wrong, each undone again when asked.
--
-- 1. pc_supplier_guess also takes the file's lines (品番・JAN・メーカー):
--    a name close to a supplier's (大阪玩具 / 大阪玩具店 / おおさか玩具)
--    is that supplier ('similar_name'); a name somewhat close whose file
--    has the same 品番 as that supplier's orders is too
--    ('similar_name_file'); a file with no name at all goes with the
--    supplier whose orders have most of its 品番 ('similar_file'). The
--    suppliers whose orders look like the file are given ('similar'), so
--    a person sees them even when the file's name is new.
-- 2. pc_supplier_add (auto) registers a name found in a file by itself,
--    marked so (auto_from: the file and the name found), and finds the one
--    it was made part of (merged_into) instead of a supplier made one.
-- 3. pc_supplier_merge moves all that is a supplier's (every table that
--    points at it, and the 仕入れ案件・請求書・仕入値 that name it) to
--    another, its names kept as the other's short names; each row moved is
--    written down (pc_supplier_merges), so pc_supplier_unmerge puts them
--    back. A row that cannot move (the other has one like it already) stays.
-- 4. pc_supplier_split moves some of a supplier's orders (their cases, the
--    請求書 only theirs, their prices) and short names to a new supplier (or
--    one there is), undone the same way.
-- 5. pc_supplier_overview / pc_supplier_history / pc_supplier_cases: what
--    the screen of suppliers shows.

alter table public.delivery_suppliers add column if not exists merged_into bigint;
alter table public.delivery_suppliers add column if not exists auto_from jsonb;
comment on column public.delivery_suppliers.merged_into is '統合された先の仕入先（0306）。この仕入先は使わない（status inactive）。';
comment on column public.delivery_suppliers.auto_from is 'ファイルから自動で登録した時のファイル名・見つけた名前（0306）。';

create table if not exists public.pc_supplier_merges (
  id bigint generated always as identity primary key,
  kind text not null check (kind in ('merge', 'split')),
  from_id bigint not null,
  into_id bigint not null,
  from_name text,
  into_name text,
  -- Each row moved: {t: table, c: column, k: its primary key, n: its
  -- supplier_name before, sk: its supplier_key before}.
  moved jsonb not null default '[]'::jsonb,
  -- Rows that could not move (the other has one like it).
  kept jsonb not null default '[]'::jsonb,
  -- Short names given to into_id (merge), or taken from from_id (split).
  aliases text[] not null default '{}',
  created_supplier boolean not null default false,
  note text,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  undone_at timestamptz,
  undone_by uuid
);
create index if not exists pc_supplier_merges_from_idx on public.pc_supplier_merges (from_id);
create index if not exists pc_supplier_merges_into_idx on public.pc_supplier_merges (into_id);
comment on table public.pc_supplier_merges is '仕入先の統合・分離の記録: 動かした行（元に戻すため）（0306）。';
alter table public.pc_supplier_merges enable row level security;
revoke all on public.pc_supplier_merges from public, anon, authenticated;
grant select on public.pc_supplier_merges to authenticated;
create policy pc_supplier_merges_read on public.pc_supplier_merges for select to authenticated using (public.pc_can_view());

-- The two-letter pieces of a name (ひらがな as カタカナ), to say how close
-- two names are.
create or replace function public.pc_name_bigrams(p text)
returns text[]
language sql
immutable
set search_path to ''
as $function$
  select coalesce(array_agg(distinct substr(k, i, 2)), '{}')
    from (select translate(public.pc_name_key(p),
                           'ぁあぃいぅうぇえぉおかがきぎくぐけげこごさざしじすずせぜそぞただちぢっつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめもゃやゅゆょよらりるれろゎわゐゑをんゔ',
                           'ァアィイゥウェエォオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂッツヅテデトドナニヌネノハバパヒビピフブプヘベペホボポマミムメモャヤュユョヨラリルレロヮワヰヱヲンヴ') as k) s,
         generate_series(1, greatest(length(k) - 1, 0)) i
$function$;

-- How close two names are, 0 to 1 (the pieces both have).
create or replace function public.pc_name_sim(a text, b text)
returns numeric
language sql
immutable
set search_path to ''
as $function$
  select case when coalesce(array_length(x, 1), 0) + coalesce(array_length(y, 1), 0) = 0 then 0
              else round(2.0 * (select count(*) from unnest(x) e where e = any(y))
                         / (coalesce(array_length(x, 1), 0) + coalesce(array_length(y, 1), 0)), 3) end
    from (select public.pc_name_bigrams(a) x, public.pc_name_bigrams(b) y) s
$function$;

create or replace function public.pc_supplier_guess(p jsonb)
returns jsonb
language plpgsql
stable security definer
set search_path to ''
as $function$
declare
  v_names jsonb := '[]'::jsonb;
  v_matches jsonb := '[]'::jsonb;
  v_unknown jsonb := '[]'::jsonb;
  v_similar jsonb := '[]'::jsonb;
  v_keys text[];
  v_total int;
  n jsonb;
  v_key text;
  m record;
  f record;
  v_share numeric;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  if nullif(btrim(coalesce(p->>'supplier_text', '')), '') is not null then
    v_names := v_names || jsonb_build_object('name', btrim(p->>'supplier_text'), 'source', 'file_content');
  end if;
  v_names := v_names || coalesce((select jsonb_agg(jsonb_build_object('name', x, 'source', 'file_name'))
                                    from unnest(public.pc_file_name_names(p->>'file_name')) x), '[]'::jsonb);

  -- The file's lines: its 品番 and JANs, against those of each supplier's
  -- orders (the suppliers whose orders look like it).
  select array_agg(distinct k) into v_keys
    from (select 'C' || public.pc_name_key(x) k
            from jsonb_array_elements_text(case when jsonb_typeof(p->'codes') = 'array' then p->'codes' else '[]' end) x
           where length(public.pc_name_key(x)) >= 3
          union
          select 'J' || btrim(x)
            from jsonb_array_elements_text(case when jsonb_typeof(p->'jans') = 'array' then p->'jans' else '[]' end) x
           where btrim(x) ~ '^[0-9]{8,14}$') q;
  v_total := coalesce(array_length(v_keys, 1), 0);
  if v_total > 0 then
    select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'name', s.name, 'same', h.same, 'total', v_total,
                                                  'share', round(h.same::numeric / v_total, 3))
                              order by h.same desc, s.id), '[]'::jsonb)
      into v_similar
      from (select c.supplier_id, count(distinct k.k) same
              from public.pc_cases c
              join public.pc_lines l on l.case_id = c.id
              cross join lateral (values ('C' || public.pc_name_key(l.product_code)), ('J' || l.jan_code)) k(k)
             where c.supplier_id is not null and c.removed_at is null and k.k = any(v_keys)
             group by c.supplier_id) h
      join public.delivery_suppliers s on s.id = h.supplier_id and s.status = 'active' and s.name !~ '^未確認'
     where h.same >= least(3, v_total);
    v_similar := coalesce((select jsonb_agg(x) from (select x from jsonb_array_elements(v_similar) x limit 3) q), '[]'::jsonb);
  end if;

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
      -- Not the name nor inside it: the closest name, and whether the file
      -- is like that supplier's orders.
      select s.id, s.name,
             greatest(public.pc_name_sim(s.name, n->>'name'),
                      coalesce((select max(public.pc_name_sim(a, n->>'name')) from unnest(s.aliases) a), 0)) sim
        into f
        from public.delivery_suppliers s
       where s.status = 'active' and s.name !~ '^未確認'
       order by 3 desc, s.id
       limit 1;
      v_share := coalesce((select (x->>'share')::numeric from jsonb_array_elements(v_similar) x
                            where (x->>'id')::bigint = f.id limit 1), 0);
      if f.id is not null and f.sim >= 0.6 then
        m := null;
        select f.id as id, f.name as name, 85 as score, 'similar_name' as via into m;
      elsif f.id is not null and f.sim >= 0.34 and v_share >= 0.3 then
        m := null;
        select f.id as id, f.name as name, 82 as score, 'similar_name_file' as via into m;
      end if;
      if m.id is not null then
        n := n || jsonb_build_object('sim', f.sim, 'share', v_share);
      end if;
      f := null;
    end if;
    if m.id is null then
      v_unknown := v_unknown || n;
    elsif not exists (select 1 from jsonb_array_elements(v_matches) x where (x->>'id')::bigint = m.id) then
      v_matches := v_matches || (jsonb_build_object('id', m.id, 'name', m.name, 'score', m.score, 'via', m.via,
                                                    'source', n->>'source', 'found', n->>'name')
                                 || case when n ? 'sim' then jsonb_build_object('sim', n->'sim', 'share', n->'share') else '{}'::jsonb end);
    end if;
    m := null;
  end loop;

  -- No name in the file nor in its name: the supplier whose orders have most
  -- of its 品番 (half or more).
  if jsonb_array_length(v_names) = 0 and jsonb_array_length(v_similar) > 0
     and (v_similar->0->>'share')::numeric >= 0.5 then
    v_matches := v_matches || jsonb_build_object('id', (v_similar->0->>'id')::bigint, 'name', v_similar->0->>'name',
                                                 'score', 70, 'via', 'similar_file', 'source', 'file_lines',
                                                 'found', '', 'share', v_similar->0->'share');
  end if;

  return jsonb_build_object(
    'names', v_names,
    'matches', v_matches,
    'best', (select x from jsonb_array_elements(v_matches) x order by (x->>'score')::int desc,
             (x->>'source' = 'file_content') desc limit 1),
    'unknown', v_unknown,
    'similar', v_similar);
end;
$function$;

create or replace function public.pc_supplier_add(p jsonb)
returns bigint
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_name text := nullif(btrim(coalesce(p->>'name', '')), '');
  v_alias text := nullif(btrim(coalesce(p->>'alias', '')), '');
  v_auto boolean := coalesce((p->>'auto')::boolean, false);
  v_id bigint;
  v_into bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_name is null or length(public.pc_name_key(v_name)) < 2 then
    raise exception 'pc_supplier_name_required';
  end if;
  select id, merged_into into v_id, v_into from public.delivery_suppliers
   where (public.pc_name_key(name) = public.pc_name_key(v_name)
          or exists (select 1 from unnest(aliases) a where public.pc_name_key(a) = public.pc_name_key(v_name)))
     and (status = 'active' or merged_into is not null)
   order by (status = 'active') desc, id limit 1;
  -- One made part of another: that one (followed to the end).
  while v_into is not null loop
    v_id := v_into;
    select merged_into into v_into from public.delivery_suppliers where id = v_id;
  end loop;
  if v_id is null then
    insert into public.delivery_suppliers (name, kind, notes, auto_from)
    values (v_name, 'supplier', case when v_auto then 'ファイルから自動登録' else 'ファイルから登録' end,
            case when v_auto then jsonb_build_object('file_name', p->>'file_name', 'found', coalesce(v_alias, v_name),
                                                     'at', now(), 'by', auth.uid()) end)
    returning id into v_id;
  end if;
  if v_alias is not null and public.pc_name_key(v_alias) <> public.pc_name_key(v_name) then
    update public.delivery_suppliers set aliases = array(select distinct x from unnest(aliases || v_alias) x), updated_at = now()
     where id = v_id
       and public.pc_name_key(name) <> public.pc_name_key(v_alias)
       and not exists (select 1 from unnest(aliases) a where public.pc_name_key(a) = public.pc_name_key(v_alias));
  end if;
  return v_id;
end;
$function$;

-- Where a supplier is named: every column that points at it, and those of
-- the 仕入れ案件 that name it without pointing.
create or replace function public.pc_supplier_columns()
returns table (tbl text, col text)
language sql
stable
set search_path to ''
as $function$
  select c.relname::text, a.attname::text
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace s on s.oid = c.relnamespace and s.nspname = 'public'
    join pg_attribute a on a.attrelid = k.conrelid and a.attnum = k.conkey[1]
   where k.contype = 'f' and k.confrelid = 'public.delivery_suppliers'::regclass
     and array_length(k.conkey, 1) = 1 and k.conrelid <> 'public.delivery_suppliers'::regclass
  union
  select x.t, x.c
    from (values ('pc_cases', 'supplier_id'), ('pc_receipts', 'supplier_id'),
                 ('pc_supplier_prices', 'supplier_id'), ('supplier_answers', 'supplier_id')) x(t, c)
   where to_regclass('public.' || x.t) is not null
$function$;

-- The rows of [p_tbl] whose [p_col] is [p_from] (only [p_ids] when given)
-- moved to [p_into], each written down; a row that cannot (one like it is
-- there) kept. {moved: [...], kept: [...]}.
create or replace function public.pc_supplier_move_rows(p_tbl text, p_col text, p_from bigint, p_into bigint, p_ids bigint[] default null)
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_pk text[];
  v_where text;
  v_name boolean;
  v_key boolean;
  v_set text;
  v_into_name text;
  r record;
  e jsonb;
  v_moved jsonb := '[]'::jsonb;
  v_kept jsonb := '[]'::jsonb;
begin
  select array_agg(a.attname::text order by a.attnum),
         string_agg(format('t.%I = ($3->>%L)::%s', a.attname, a.attname, format_type(a.atttypid, a.atttypmod)), ' and ')
    into v_pk, v_where
    from pg_index i join pg_attribute a on a.attrelid = i.indrelid and a.attnum = any(i.indkey)
   where i.indrelid = format('public.%I', p_tbl)::regclass and i.indisprimary;
  if v_pk is null or (p_ids is not null and v_pk <> array['id']) then
    return jsonb_build_object('moved', '[]'::jsonb, 'kept', '[]'::jsonb);
  end if;
  v_name := p_col = 'supplier_id' and exists (select 1 from information_schema.columns
                                               where table_schema = 'public' and table_name = p_tbl and column_name = 'supplier_name');
  v_key := p_col = 'supplier_id' and exists (select 1 from information_schema.columns
                                              where table_schema = 'public' and table_name = p_tbl and column_name = 'supplier_key');
  select name into v_into_name from public.delivery_suppliers where id = p_into;
  v_set := format('%I = $1', p_col)
           || case when v_name then ', supplier_name = $4' else '' end
           || case when v_key then ', supplier_key = public.pc_name_key($4)' else '' end;
  for r in execute format('select to_jsonb(t) as j from public.%I t where t.%I = $1%s', p_tbl, p_col,
                          case when p_ids is null then '' else ' and t.id = any($2)' end)
           using p_from, p_ids loop
    e := jsonb_build_object('t', p_tbl, 'c', p_col, 'k', (select jsonb_object_agg(k, r.j->k) from unnest(v_pk) k));
    if v_name then e := e || jsonb_build_object('n', r.j->'supplier_name'); end if;
    if v_key then e := e || jsonb_build_object('sk', r.j->'supplier_key'); end if;
    begin
      execute format('update public.%I t set %s where t.%I = $2 and %s', p_tbl, v_set, p_col, v_where)
        using p_into, p_from, e->'k', v_into_name;
      v_moved := v_moved || e;
    exception when unique_violation or exclusion_violation then
      v_kept := v_kept || e;
    end;
  end loop;
  return jsonb_build_object('moved', v_moved, 'kept', v_kept);
end;
$function$;

-- The rows written down put back from [p_now] to [p_back] (their names as
-- they were). How many could.
create or replace function public.pc_supplier_put_back(p_moved jsonb, p_now bigint, p_back bigint)
returns int
language plpgsql
security definer
set search_path to ''
as $function$
declare
  e jsonb;
  v_where text;
  v_set text;
  v_n int := 0;
  v_c int;
begin
  for e in select value from jsonb_array_elements(p_moved) loop
    select string_agg(format('t.%I = ($3->>%L)::%s', a.attname, a.attname, format_type(a.atttypid, a.atttypmod)), ' and ')
      into v_where
      from pg_index i join pg_attribute a on a.attrelid = i.indrelid and a.attnum = any(i.indkey)
     where i.indrelid = format('public.%I', e->>'t')::regclass and i.indisprimary;
    continue when v_where is null;
    v_set := format('%I = $1', e->>'c')
             || case when e ? 'n' then ', supplier_name = $4->>''n''' else '' end
             || case when e ? 'sk' then ', supplier_key = $4->>''sk''' else '' end;
    begin
      execute format('update public.%I t set %s where t.%I = $2 and %s', e->>'t', v_set, e->>'c', v_where)
        using p_back, p_now, e->'k', e;
      get diagnostics v_c = row_count;
      v_n := v_n + v_c;
    exception when unique_violation or exclusion_violation then
      null;
    end;
  end loop;
  return v_n;
end;
$function$;

-- 統合: all of [from_id] moved to [into_id], [from_id] made part of it.
-- p: {from_id, into_id, note}. The record's id.
create or replace function public.pc_supplier_merge(p jsonb)
returns bigint
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_from bigint := nullif(p->>'from_id', '')::bigint;
  v_into bigint := nullif(p->>'into_id', '')::bigint;
  f public.delivery_suppliers;
  t public.delivery_suppliers;
  c record;
  r jsonb;
  v_moved jsonb := '[]'::jsonb;
  v_kept jsonb := '[]'::jsonb;
  v_add text[];
  v_id bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_from is null or v_into is null or v_from = v_into then
    raise exception 'pc_supplier_merge_two_needed';
  end if;
  select * into f from public.delivery_suppliers where id = v_from for update;
  select * into t from public.delivery_suppliers where id = v_into for update;
  if f.id is null or t.id is null then
    raise exception 'pc_supplier_not_found';
  end if;
  if f.merged_into is not null or t.merged_into is not null or t.status <> 'active' then
    raise exception 'pc_supplier_merged_already';
  end if;
  for c in select * from public.pc_supplier_columns() loop
    r := public.pc_supplier_move_rows(c.tbl, c.col, v_from, v_into);
    v_moved := v_moved || (r->'moved');
    v_kept := v_kept || (r->'kept');
  end loop;
  -- Its names: the other's short names (so a file by them finds it).
  select coalesce(array_agg(x), '{}') into v_add
    from (select distinct on (public.pc_name_key(x)) x
            from unnest(array[f.name] || f.aliases) x
           where length(public.pc_name_key(x)) >= 2
             and public.pc_name_key(x) <> public.pc_name_key(t.name)
             and not exists (select 1 from unnest(t.aliases) a where public.pc_name_key(a) = public.pc_name_key(x))) q;
  update public.delivery_suppliers set aliases = aliases || v_add, updated_at = now() where id = v_into;
  update public.delivery_suppliers
     set status = 'inactive', merged_into = v_into, updated_at = now()
   where id = v_from;
  insert into public.pc_supplier_merges (kind, from_id, into_id, from_name, into_name, moved, kept, aliases, note)
  values ('merge', v_from, v_into, f.name, t.name, v_moved, v_kept, v_add, nullif(btrim(coalesce(p->>'note', '')), ''))
  returning id into v_id;
  return v_id;
end;
$function$;

-- 分離: some of a supplier's orders moved to a new supplier (or one there
-- is). p: {supplier_id, name | into_id, order_ids, case_ids, aliases, note}.
-- {merge_id, supplier_id, cases}.
create or replace function public.pc_supplier_split(p jsonb)
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_from bigint := nullif(p->>'supplier_id', '')::bigint;
  v_into bigint := nullif(p->>'into_id', '')::bigint;
  v_name text := nullif(btrim(coalesce(p->>'name', '')), '');
  f public.delivery_suppliers;
  v_new boolean := false;
  v_cases bigint[];
  v_orders bigint[];
  v_ids bigint[];
  v_aliases text[];
  r jsonb;
  v_moved jsonb := '[]'::jsonb;
  v_kept jsonb := '[]'::jsonb;
  v_id bigint;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into f from public.delivery_suppliers where id = v_from for update;
  if f.id is null then
    raise exception 'pc_supplier_not_found';
  end if;
  if f.merged_into is not null then
    raise exception 'pc_supplier_merged_already';
  end if;
  select coalesce(array_agg(distinct c.id), '{}') into v_cases
    from public.pc_cases c
   where c.supplier_id = v_from
     and (c.id in (select x::bigint from jsonb_array_elements_text(case when jsonb_typeof(p->'case_ids') = 'array' then p->'case_ids' else '[]' end) x)
          or c.order_id in (select x::bigint from jsonb_array_elements_text(case when jsonb_typeof(p->'order_ids') = 'array' then p->'order_ids' else '[]' end) x));
  select coalesce(array_agg(x), '{}') into v_aliases
    from (select distinct x from jsonb_array_elements_text(case when jsonb_typeof(p->'aliases') = 'array' then p->'aliases' else '[]' end) x
           where public.pc_name_key(x) in (select public.pc_name_key(a) from unnest(f.aliases) a)) q;
  if cardinality(v_cases) = 0 and cardinality(v_aliases) = 0 then
    raise exception 'pc_supplier_split_nothing';
  end if;
  if v_into is null then
    if v_name is null or length(public.pc_name_key(v_name)) < 2 then
      raise exception 'pc_supplier_name_required';
    end if;
    if public.pc_name_key(v_name) = public.pc_name_key(f.name) then
      raise exception 'pc_supplier_split_same_name';
    end if;
    select id into v_into from public.delivery_suppliers
     where status = 'active' and id <> v_from and public.pc_name_key(name) = public.pc_name_key(v_name)
     order by id limit 1;
    if v_into is null then
      insert into public.delivery_suppliers (name, kind, notes)
      values (v_name, coalesce(f.kind, 'supplier'), '分離して登録（' || f.name || ' から）')
      returning id into v_into;
      v_new := true;
    end if;
  end if;
  if v_into = v_from or not exists (select 1 from public.delivery_suppliers where id = v_into and status = 'active') then
    raise exception 'pc_supplier_not_found';
  end if;
  select coalesce(array_agg(distinct order_id), '{}') into v_orders from public.pc_cases where id = any(v_cases) and order_id is not null;

  r := public.pc_supplier_move_rows('pc_cases', 'supplier_id', v_from, v_into, v_cases);
  v_moved := v_moved || (r->'moved'); v_kept := v_kept || (r->'kept');
  select coalesce(array_agg(id), '{}') into v_ids from public.pc_supplier_prices
   where supplier_id = v_from and (case_id = any(v_cases) or order_id = any(v_orders));
  r := public.pc_supplier_move_rows('pc_supplier_prices', 'supplier_id', v_from, v_into, v_ids);
  v_moved := v_moved || (r->'moved'); v_kept := v_kept || (r->'kept');
  -- A 請求書 of only these orders goes with them.
  select coalesce(array_agg(b.id), '{}') into v_ids from public.pc_receipts b
   where b.supplier_id = v_from
     and exists (select 1 from public.pc_invoices i where i.bill_id = b.id and i.case_id = any(v_cases))
     and not exists (select 1 from public.pc_invoices i where i.bill_id = b.id and not (i.case_id = any(v_cases)));
  r := public.pc_supplier_move_rows('pc_receipts', 'supplier_id', v_from, v_into, v_ids);
  v_moved := v_moved || (r->'moved'); v_kept := v_kept || (r->'kept');

  if cardinality(v_aliases) > 0 then
    update public.delivery_suppliers
       set aliases = array(select a from unnest(aliases) a
                            where public.pc_name_key(a) not in (select public.pc_name_key(x) from unnest(v_aliases) x)),
           updated_at = now()
     where id = v_from;
    update public.delivery_suppliers
       set aliases = array(select distinct x from unnest(aliases || v_aliases) x
                            where public.pc_name_key(x) <> public.pc_name_key(name)),
           updated_at = now()
     where id = v_into;
  end if;
  insert into public.pc_supplier_merges (kind, from_id, into_id, from_name, into_name, moved, kept, aliases, created_supplier, note)
  values ('split', v_from, v_into, f.name, (select name from public.delivery_suppliers where id = v_into),
          v_moved, v_kept, v_aliases, v_new, nullif(btrim(coalesce(p->>'note', '')), ''))
  returning id into v_id;
  return jsonb_build_object('merge_id', v_id, 'supplier_id', v_into, 'cases', cardinality(v_cases));
end;
$function$;

-- 元に戻す: a 統合 or 分離 undone (the rows moved put back, the names as
-- they were). p: {merge_id}. How many rows went back.
create or replace function public.pc_supplier_unmerge(p jsonb)
returns int
language plpgsql
security definer
set search_path to ''
as $function$
declare
  g public.pc_supplier_merges;
  v_n int;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select * into g from public.pc_supplier_merges where id = nullif(p->>'merge_id', '')::bigint for update;
  if g.id is null then
    raise exception 'pc_supplier_merge_not_found';
  end if;
  if g.undone_at is not null then
    raise exception 'pc_supplier_merge_undone_already';
  end if;
  -- Undone newest first: one done after it with these suppliers, first.
  if exists (select 1 from public.pc_supplier_merges x
              where x.id > g.id and x.undone_at is null
                and (x.from_id in (g.from_id, g.into_id) or x.into_id in (g.from_id, g.into_id))) then
    raise exception 'pc_supplier_merge_later_first';
  end if;
  v_n := public.pc_supplier_put_back(g.moved, g.into_id, g.from_id);
  if g.kind = 'merge' then
    update public.delivery_suppliers
       set aliases = array(select a from unnest(aliases) a where not (a = any(g.aliases))), updated_at = now()
     where id = g.into_id;
    update public.delivery_suppliers set status = 'active', merged_into = null, updated_at = now() where id = g.from_id;
  else
    update public.delivery_suppliers
       set aliases = array(select a from unnest(aliases) a where not (a = any(g.aliases))), updated_at = now()
     where id = g.into_id;
    update public.delivery_suppliers
       set aliases = array(select distinct x from unnest(aliases || g.aliases) x), updated_at = now()
     where id = g.from_id;
    -- The supplier made for it, nothing left of it: made part of the one it
    -- came from again.
    if g.created_supplier
       and not exists (select 1 from public.pc_cases where supplier_id = g.into_id)
       and not exists (select 1 from public.pc_receipts where supplier_id = g.into_id) then
      update public.delivery_suppliers set status = 'inactive', merged_into = g.from_id, updated_at = now() where id = g.into_id;
    end if;
  end if;
  update public.pc_supplier_merges set undone_at = now(), undone_by = auth.uid() where id = g.id;
  return v_n;
end;
$function$;

-- The suppliers with what is theirs: orders, cases, 請求書, short names,
-- whether found in a file by itself, and those like each other by name.
create or replace function public.pc_supplier_overview()
returns jsonb
language plpgsql
stable security definer
set search_path to ''
as $function$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'id', s.id, 'name', s.name, 'status', s.status, 'aliases', to_jsonb(s.aliases),
             'auto_from', s.auto_from, 'notes', s.notes, 'merged_into', s.merged_into,
             'merged_into_name', (select m.name from public.delivery_suppliers m where m.id = s.merged_into),
             'created_at', s.created_at,
             'cases', (select count(*) from public.pc_cases c where c.supplier_id = s.id and c.removed_at is null),
             'orders', (select count(distinct c.order_id) from public.pc_cases c where c.supplier_id = s.id and c.removed_at is null),
             'bills', (select count(*) from public.pc_receipts b where b.supplier_id = s.id),
             'last_at', (select max(c.created_at) from public.pc_cases c where c.supplier_id = s.id),
             'files', (select coalesce(jsonb_agg(x), '[]'::jsonb) from (
                         select distinct o.file_name x from public.pc_cases c join public.pc_orders o on o.id = c.order_id
                          where c.supplier_id = s.id and o.file_name is not null limit 3) q),
             'alike', (select coalesce(jsonb_agg(jsonb_build_object('id', o.id, 'name', o.name, 'sim', public.pc_name_sim(o.name, s.name))
                                                 order by public.pc_name_sim(o.name, s.name) desc), '[]'::jsonb)
                         from public.delivery_suppliers o
                        where o.id <> s.id and o.status = 'active' and o.name !~ '^未確認'
                          and public.pc_name_sim(o.name, s.name) >= 0.5))
           order by (s.status = 'active') desc, s.name, s.id)
      from public.delivery_suppliers s
     where s.name !~ '^未確認'
       and (s.status = 'active' or s.merged_into is not null)), '[]'::jsonb);
end;
$function$;

-- The 統合・分離 done, newest first.
create or replace function public.pc_supplier_history(p jsonb default '{}'::jsonb)
returns jsonb
language plpgsql
stable security definer
set search_path to ''
as $function$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'id', g.id, 'kind', g.kind, 'from_id', g.from_id, 'into_id', g.into_id,
             'from_name', g.from_name, 'into_name', g.into_name,
             'moved', jsonb_array_length(g.moved), 'kept', jsonb_array_length(g.kept),
             'cases', (select count(*) from jsonb_array_elements(g.moved) e where e->>'t' = 'pc_cases'),
             'aliases', to_jsonb(g.aliases), 'note', g.note, 'created_at', g.created_at,
             'by', (select coalesce(u.raw_user_meta_data->>'name', u.email) from auth.users u where u.id = g.created_by),
             'undone_at', g.undone_at)
           order by g.id desc)
      from (select * from public.pc_supplier_merges
             where nullif(p->>'supplier_id', '') is null
                or from_id = (p->>'supplier_id')::bigint or into_id = (p->>'supplier_id')::bigint
             order by id desc limit 100) g), '[]'::jsonb);
end;
$function$;

-- A supplier's orders, to choose those to move (分離). p: {supplier_id}.
create or replace function public.pc_supplier_cases(p jsonb)
returns jsonb
language plpgsql
stable security definer
set search_path to ''
as $function$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'order_id', q.order_id, 'order_no', q.order_no, 'file_name', q.file_name, 'title', q.title,
             'wish_date', q.wish_date, 'case_ids', q.case_ids, 'case_nos', q.case_nos, 'lines', q.lines,
             'found', q.found)
           order by q.created_at desc)
      from (select c.order_id, o.order_no, o.file_name, coalesce(o.title, max(c.title)) title, o.wish_date,
                   coalesce(o.created_at, min(c.created_at)) created_at,
                   to_jsonb(array_agg(c.id order by c.id)) case_ids, to_jsonb(array_agg(c.case_no order by c.id)) case_nos,
                   (select count(*) from public.pc_lines l where l.case_id = any(array_agg(c.id))) lines,
                   (select x->>'found' from jsonb_array_elements(case when jsonb_typeof(o.supplier_detect->'picked') = 'array'
                                                                      then o.supplier_detect->'picked' else '[]' end) x
                     where (x->>'id')::bigint = (p->>'supplier_id')::bigint limit 1) found
              from public.pc_cases c
              left join public.pc_orders o on o.id = c.order_id
             where c.supplier_id = (p->>'supplier_id')::bigint and c.removed_at is null
             group by c.order_id, o.id) q), '[]'::jsonb);
end;
$function$;

revoke all on function public.pc_supplier_move_rows(text, text, bigint, bigint, bigint[]) from public, anon, authenticated;
revoke all on function public.pc_supplier_put_back(jsonb, bigint, bigint) from public, anon, authenticated;
revoke all on function public.pc_supplier_columns() from public, anon, authenticated;
revoke all on function public.pc_supplier_merge(jsonb) from public, anon;
revoke all on function public.pc_supplier_split(jsonb) from public, anon;
revoke all on function public.pc_supplier_unmerge(jsonb) from public, anon;
revoke all on function public.pc_supplier_overview() from public, anon;
revoke all on function public.pc_supplier_history(jsonb) from public, anon;
revoke all on function public.pc_supplier_cases(jsonb) from public, anon;
grant execute on function public.pc_supplier_merge(jsonb) to authenticated;
grant execute on function public.pc_supplier_split(jsonb) to authenticated;
grant execute on function public.pc_supplier_unmerge(jsonb) to authenticated;
grant execute on function public.pc_supplier_overview() to authenticated;
grant execute on function public.pc_supplier_history(jsonb) to authenticated;
grant execute on function public.pc_supplier_cases(jsonb) to authenticated;
