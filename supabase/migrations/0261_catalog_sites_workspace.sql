-- 0261: カタログの強化と、ONLYOFFICE の作業用の書類.
--
-- 1. 作業用の書類 (ONLYOFFICE): a sheet that belongs to no order, case or
--    shipment yet — a new 発注表 made in ONLYOFFICE, or a file from the
--    computer put in 書類 to edit there — kept in its own folder w<n>/. Its
--    versions are counted within that folder (pc_doc_add, pc_doc_from_office,
--    pc_docs_list); 書類から読み込む then reads its newest version.
-- 2. メーカーの公式サイト・製品一覧 (knowledge_sources, kind site): kept,
--    edited, put away (hidden_at); the web search is told to look there
--    first (knowledge_sites, only those not put away).
-- 3. リンクの確認: each site's and web catalog's address asked for (by the
--    catalog-links function) and its answer kept (last_status, checked_at,
--    check_error), so a page that is gone (404) is shown on the catalog page.
-- 4. Webカタログの手入れ: name and maker edited, put away (jan_catalog_edit).
-- 5. カタログの中を探す, narrowed: by 品名 (every word), 品番, JAN, maker and
--    catalog (catalog_search_by).
-- 6. 品名からJANの候補 (catalog_name_candidates): the catalog lines whose
--    text holds every word of a product's name, the maker's own catalogs
--    first — for the JAN lookup to take one surely (or to tell the AI).
--    Makers written in letters (PILOT, TOMBOW …) are matched to their
--    catalogs through maker_aliases.

-- ---- 1. 作業用の書類 ----

create sequence if not exists public.pc_workspace_seq;

-- A folder for one new 作業用の書類: w<n>.
create or replace function public.pc_workspace_new()
returns text language plpgsql security definer set search_path = '' as $$
begin
  if not (public.pc_can_receive() or public.pc_can_ship()) then
    raise exception 'not permitted';
  end if;
  return 'w' || nextval('public.pc_workspace_seq');
end;
$$;
grant execute on function public.pc_workspace_new() to authenticated, service_role;
revoke execute on function public.pc_workspace_new() from public, anon;

do $$
declare
  src text;
  dst text;
begin
  -- Files in a w<n>/ folder: read by those who see orders, written by those
  -- who receive or ship.
  src := pg_get_functiondef('public.pc_file_allowed(text,boolean)'::regprocedure);
  dst := replace(src,
    $x$           else false end$x$,
    $x$           when split_part(coalesce(p_name, ''), '/', 1) ~ '^w[0-9]+$'
             then true
           else false end$x$);
  if dst = src then raise exception '0261: pc_file_allowed unchanged'; end if;
  execute dst;

  -- A document of no order, case or shipment: in a w<n>/ folder, its
  -- versions counted within it.
  src := pg_get_functiondef('public.pc_doc_add(jsonb)'::regprocedure);
  dst := replace(src,
    $x$and split_part(v_path, '/', 1) = 'o' || v_order)) then$x$,
    $x$and split_part(v_path, '/', 1) = 'o' || v_order)
          or (v_case is null and v_ship is null and v_order is null and split_part(v_path, '/', 1) ~ '^w[0-9]+$')) then$x$);
  dst := replace(dst,
    $x$or order_id is not distinct from v_order);$x$,
    $x$or order_id is not distinct from v_order)
     and (v_case is not null or v_ship is not null or v_order is not null
          or split_part(storage_path, '/', 1) = split_part(v_path, '/', 1));$x$);
  if dst = src or position('^w[0-9]+$' in dst) = 0 or position('split_part(storage_path' in dst) = 0 then
    raise exception '0261: pc_doc_add unchanged';
  end if;
  execute dst;

  src := pg_get_functiondef('public.pc_doc_from_office(bigint,text,text,uuid)'::regprocedure);
  dst := replace(src,
    $x$or order_id is not distinct from d.order_id);$x$,
    $x$or order_id is not distinct from d.order_id)
     and (d.case_id is not null or d.shipment_id is not null or d.order_id is not null
          or split_part(storage_path, '/', 1) = split_part(d.storage_path, '/', 1));$x$);
  if dst = src then raise exception '0261: pc_doc_from_office unchanged'; end if;
  execute dst;

  src := pg_get_functiondef('public.pc_docs_list(jsonb)'::regprocedure);
  dst := replace(src,
    $x$and d2.order_id is not distinct from d.order_id)) as x$x$,
    $x$and d2.order_id is not distinct from d.order_id
                                  and (d.case_id is not null or d.shipment_id is not null or d.order_id is not null
                                       or split_part(d2.storage_path, '/', 1) = split_part(d.storage_path, '/', 1)))) as x$x$);
  dst := replace(dst,
    $x$and n.order_id is not distinct from d.order_id and n.version > d.version))$x$,
    $x$and n.order_id is not distinct from d.order_id and n.version > d.version
                      and (d.case_id is not null or d.shipment_id is not null or d.order_id is not null
                           or split_part(n.storage_path, '/', 1) = split_part(d.storage_path, '/', 1))))$x$);
  if dst = src or position('split_part(d2.storage_path' in dst) = 0 or position('split_part(n.storage_path' in dst) = 0 then
    raise exception '0261: pc_docs_list unchanged';
  end if;
  execute dst;
end $$;

-- ---- 2–4. Sites, web catalogs: kept, checked, put away ----

alter table public.knowledge_sources
  add column if not exists hidden_at timestamptz,
  add column if not exists last_status integer,
  add column if not exists checked_at timestamptz,
  add column if not exists check_error text,
  add column if not exists updated_at timestamptz;

alter table public.jan_catalogs
  add column if not exists hidden_at timestamptz,
  add column if not exists last_status integer,
  add column if not exists checked_at timestamptz,
  add column if not exists check_error text;

do $$
declare
  src text;
  dst text;
begin
  src := pg_get_functiondef('public.knowledge_sites(text)'::regprocedure);
  dst := replace(src, $x$where s.kind = 'site'$x$, $x$where s.kind = 'site' and s.hidden_at is null$x$);
  if dst = src then raise exception '0261: knowledge_sites unchanged'; end if;
  execute dst;
end $$;

-- Makers written in letters, and the names their catalogs carry.
create table if not exists public.maker_aliases (
  alias_key text primary key,
  name text not null
);
alter table public.maker_aliases enable row level security;
revoke all on public.maker_aliases from anon, authenticated;
comment on table public.maker_aliases is
  'メーカーの英字の書き方（小文字・記号なし）と、カタログに載る名前（0261）。品名からJANの候補を探すときに使う。';

insert into public.maker_aliases (alias_key, name) values
  ('pilot', 'パイロット'), ('pentel', 'ぺんてる'), ('uni', '三菱鉛筆'), ('mitsubishi', '三菱鉛筆'),
  ('mpuni', '三菱鉛筆'), ('zebra', 'ゼブラ'), ('tombow', 'トンボ'), ('sakura', 'サクラクレパス'),
  ('craypas', 'サクラクレパス'), ('sailor', 'セーラー'), ('platinum', 'プラチナ'), ('kokuyo', 'コクヨ'),
  ('kingjim', 'キングジム'), ('plus', 'プラス'), ('lihit', 'リヒトラブ'), ('lihitlab', 'リヒトラブ'),
  ('nakabayashi', 'ナカバヤシ'), ('maruman', 'マルマン'), ('midori', 'ミドリ'), ('designphil', 'デザインフィル'),
  ('nichiban', 'ニチバン'), ('3m', 'スリーエム'), ('shachihata', 'シヤチハタ'), ('olfa', 'オルファ'),
  ('nt', 'NT'), ('ntcutter', 'NT'), ('max', 'マックス'), ('carl', 'カール'), ('sonic', 'ソニック'),
  ('kutsuwa', 'クツワ'), ('raymay', 'レイメイ'), ('sanx', 'サンエックス'), ('sunstar', 'サンスター'),
  ('staedtler', 'ステッドラー'), ('sanwa', 'サンワサプライ'), ('sekisei', 'セキセイ'), ('hisago', 'ヒサゴ'),
  ('yamato', 'ヤマト'), ('aone', 'エーワン'), ('sasagawa', 'ササガワ'), ('maxell', 'マクセル')
on conflict (alias_key) do nothing;

-- Whether a catalog (its maker and name) is [p_maker]'s: by the maker's
-- name, or by the name its letters stand for.
create or replace function public.catalog_maker_match(p_maker text, p_cat_maker text, p_cat_name text)
returns boolean language sql stable security definer set search_path = '' as $$
  select case
    when coalesce(btrim(p_maker), '') = '' then true
    else (
      with k as (select public.pc_maker_key(p_maker) as m,
                        public.pc_maker_key(concat_ws(' ', p_cat_maker, p_cat_name)) as c)
      select strpos(k.c, k.m) > 0
          or (length(k.m) >= 3 and exists (
                select 1 from public.knowledge_sources s
                 where s.maker is not null and s.hidden_at is null
                   and strpos(public.pc_maker_key(s.maker), k.m) > 0
                   and strpos(k.c, split_part(public.pc_maker_key(s.maker), '(', 1)) > 0))
          or exists (select 1 from public.maker_aliases a
                      where a.alias_key = regexp_replace(k.m, '[^a-z0-9]', '', 'g')
                        and strpos(k.c, public.pc_maker_key(a.name)) > 0)
        from k)
  end
$$;
grant execute on function public.catalog_maker_match(text, text, text) to authenticated, service_role;
revoke execute on function public.catalog_maker_match(text, text, text) from public, anon;

-- The sites and pages kept: maker, the address, the series (note), whether
-- it answered when last asked.
create or replace function public.catalog_sites_list(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_maker text := nullif(btrim(coalesce(p->>'maker', '')), '');
  v_q text := nullif(lower(btrim(coalesce(p->>'q', ''))), '');
  v_hidden boolean := coalesce((p->>'hidden')::boolean, false);
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'id', s.id, 'url', s.url, 'host', s.host, 'kind', s.kind, 'maker', s.maker, 'note', s.note,
             'hidden', s.hidden_at is not null, 'last_status', s.last_status, 'checked_at', s.checked_at,
             'check_error', s.check_error, 'created_at', s.created_at)
           order by s.maker nulls last, s.url)
      from public.knowledge_sources s
     where s.kind in ('site', 'page')
       and (v_hidden or s.hidden_at is null)
       and (v_maker is null or public.catalog_maker_match(v_maker, s.maker, null))
       and (v_q is null or lower(concat_ws(' ', s.maker, s.url, s.note)) like '%' || v_q || '%')), '[]'::jsonb);
end;
$$;

-- A site kept, or one changed ([id]): its address, maker, series.
create or replace function public.catalog_site_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  v_url text := btrim(coalesce(p->>'url', ''));
  v_out bigint;
begin
  if not public.catalog_can_edit() then
    raise exception 'not permitted: catalog edit required';
  end if;
  if v_url !~ '^https?://[^/\s]+' then
    raise exception 'knowledge_bad_url';
  end if;
  if v_id is null then
    insert into public.knowledge_sources (url, host, kind, maker, note, created_by)
    values (v_url, lower(substring(v_url from '^https?://([^/:?#]+)')), coalesce(nullif(p->>'kind', ''), 'site'),
            nullif(btrim(coalesce(p->>'maker', '')), ''), nullif(btrim(coalesce(p->>'note', '')), ''), auth.uid())
    on conflict (url) do update
      set maker = coalesce(excluded.maker, knowledge_sources.maker), note = coalesce(excluded.note, knowledge_sources.note),
          hidden_at = null, updated_at = now()
    returning id into v_out;
  else
    update public.knowledge_sources
       set url = v_url, host = lower(substring(v_url from '^https?://([^/:?#]+)')),
           kind = coalesce(nullif(p->>'kind', ''), kind),
           maker = nullif(btrim(coalesce(p->>'maker', '')), ''), note = nullif(btrim(coalesce(p->>'note', '')), ''),
           last_status = case when url = v_url then last_status end,
           checked_at = case when url = v_url then checked_at end,
           check_error = case when url = v_url then check_error end,
           updated_at = now()
     where id = v_id
    returning id into v_out;
    if v_out is null then raise exception 'site % not found', v_id; end if;
  end if;
  return v_out;
end;
$$;

-- A site put away (not used, not shown) or brought back.
create or replace function public.catalog_site_hide(p_id bigint, p_hidden boolean)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.catalog_can_edit() then
    raise exception 'not permitted: catalog edit required';
  end if;
  update public.knowledge_sources
     set hidden_at = case when p_hidden then now() end, updated_at = now()
   where id = p_id;
  return found;
end;
$$;

-- A web catalog's name or maker changed, or it put away / brought back.
create or replace function public.jan_catalog_edit(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := (p->>'id')::bigint;
begin
  if not public.catalog_can_edit() then
    raise exception 'not permitted: catalog edit required';
  end if;
  update public.jan_catalogs
     set name = case when p ? 'name' then nullif(btrim(coalesce(p->>'name', '')), '') else name end,
         maker = case when p ? 'maker' then nullif(btrim(coalesce(p->>'maker', '')), '') else maker end,
         hidden_at = case when p ? 'hidden' then case when (p->>'hidden')::boolean then now() end else hidden_at end
   where id = v_id;
  return found;
end;
$$;

-- The addresses to check: the sites and web catalogs not put away.
create or replace function public.catalog_links()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  return coalesce((
    select jsonb_agg(x) from (
      select jsonb_build_object('type', 'site', 'id', s.id, 'url', s.url) as x
        from public.knowledge_sources s where s.kind in ('site', 'page') and s.hidden_at is null
      union all
      select jsonb_build_object('type', 'web', 'id', c.id, 'url', c.url)
        from public.jan_catalogs c where c.kind <> 'pdf' and c.hidden_at is null and c.url is not null) q), '[]'::jsonb);
end;
$$;

-- What each address answered: [{type: site | web, id, status, error}].
create or replace function public.catalog_link_status_save(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  e jsonb;
  n integer := 0;
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  for e in select * from jsonb_array_elements(coalesce(p, '[]'::jsonb)) loop
    if e->>'type' = 'site' then
      update public.knowledge_sources
         set last_status = nullif(e->>'status', '')::integer, checked_at = now(),
             check_error = nullif(left(coalesce(e->>'error', ''), 300), '')
       where id = (e->>'id')::bigint;
    elsif e->>'type' = 'web' then
      update public.jan_catalogs
         set last_status = nullif(e->>'status', '')::integer, checked_at = now(),
             check_error = nullif(left(coalesce(e->>'error', ''), 300), '')
       where id = (e->>'id')::bigint;
    end if;
    if found then n := n + 1; end if;
  end loop;
  return n;
end;
$$;

-- The shelf: PDFs, web catalogs (with what their address answered and
-- whether put away), the sites, years and makers.
create or replace function public.catalog_files_list(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_year integer := nullif(p->>'year', '')::integer;
  v_maker text := nullif(btrim(coalesce(p->>'maker', '')), '');
  v_q text := nullif(lower(btrim(coalesce(p->>'q', ''))), '');
  v_hidden boolean := coalesce((p->>'hidden')::boolean, false);
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  return jsonb_build_object(
    'files', coalesce((
      select jsonb_agg(to_jsonb(f) || jsonb_build_object(
               'by', public.user_display_name(f.created_by),
               'entry_count', jc.entry_count, 'page_count', jc.page_count, 'pages_read', jc.pages_read,
               'read_error', jc.sync_error)
             order by f.year desc, f.maker nulls last, f.name)
        from public.catalog_files f
        left join public.jan_catalogs jc on jc.id = f.jan_catalog_id
       where (v_hidden or f.hidden_at is null)
         and (v_year is null or f.year = v_year)
         and (v_maker is null or f.maker = v_maker)
         and (v_q is null or lower(concat_ws(' ', f.name, f.maker, f.file_name, f.note)) like '%' || v_q || '%')), '[]'::jsonb),
    'web', coalesce((
      select jsonb_agg(jsonb_build_object('id', c.id, 'kind', c.kind, 'name', c.name, 'maker', c.maker,
                                          'published', c.published, 'url', c.url, 'entry_count', c.entry_count,
                                          'page_count', c.page_count, 'synced_at', c.synced_at,
                                          'sync_error', c.sync_error, 'hidden', c.hidden_at is not null,
                                          'last_status', c.last_status, 'checked_at', c.checked_at,
                                          'check_error', c.check_error)
             order by c.maker nulls last, c.name nulls last, c.id)
        from public.jan_catalogs c
       where c.kind <> 'pdf'
         and (v_hidden or c.hidden_at is null)
         and (v_maker is null or public.catalog_maker_match(v_maker, c.maker, c.name))
         and (v_q is null or lower(concat_ws(' ', c.name, c.maker, c.published, c.url)) like '%' || v_q || '%')), '[]'::jsonb),
    'sites', public.catalog_sites_list(jsonb_build_object('maker', v_maker, 'q', v_q, 'hidden', v_hidden)),
    'years', coalesce((select jsonb_agg(distinct f.year) from public.catalog_files f where f.hidden_at is null), '[]'::jsonb),
    'makers', coalesce((select jsonb_agg(distinct m) from (
                select f.maker as m from public.catalog_files f where f.maker is not null and f.hidden_at is null
                union select c.maker from public.jan_catalogs c where c.maker is not null and c.hidden_at is null
                union select s.maker from public.knowledge_sources s where s.maker is not null and s.hidden_at is null) x), '[]'::jsonb));
end;
$$;

-- ---- 5. カタログの中を探す, narrowed ----

-- The words of a name (NFKC, lower case), each two letters or more.
create or replace function public.catalog_words(p text)
returns text[] language sql immutable set search_path = '' as $$
  select coalesce(array_agg(w), '{}'::text[])
    from (select w from regexp_split_to_table(lower(normalize(coalesce(p, ''), NFKC)), '[\s/・,、。()（）「」【】\[\]]+') w
           where length(w) >= 2 limit 6) x
$$;

-- [p]: {q, field: all | name | code | jan, maker, catalog_id, limit}.
create or replace function public.catalog_search_by(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_q text := btrim(normalize(coalesce(p->>'q', ''), NFKC));
  v_field text := coalesce(nullif(p->>'field', ''), 'all');
  v_maker text := nullif(btrim(coalesce(p->>'maker', '')), '');
  v_cat bigint := nullif(p->>'catalog_id', '')::bigint;
  v_limit integer := least(greatest(coalesce(nullif(p->>'limit', '')::integer, 200), 1), 500);
  v_digits text := regexp_replace(v_q, '[^0-9]', '', 'g');
  v_key text := regexp_replace(upper(v_q), '[^A-Z0-9]', '', 'g');
  v_words text[] := public.catalog_words(v_q);
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  if length(v_q) < 2 then
    return '[]'::jsonb;
  end if;
  return coalesce((
    select jsonb_agg(x)
      from (
        select jsonb_build_object(
                 'jan', e.jan, 'code_hint', coalesce(e.code_text, e.code_hint), 'line_text', e.line_text, 'page', e.page_number,
                 'catalog_id', c.id, 'catalog', c.name, 'maker', c.maker, 'kind', c.kind,
                 'page_url', case when c.kind = 'icata' then public.jan_catalog_page_url(c, e.page_group) else c.url end,
                 'file_id', f.id, 'file_path', f.storage_path, 'file_name', f.file_name, 'year', f.year) as x
          from public.jan_catalog_entries e
          join public.jan_catalogs c on c.id = e.catalog_id
          left join public.catalog_files f on f.jan_catalog_id = c.id and f.hidden_at is null
         where c.hidden_at is null
           and (v_cat is null or c.id = v_cat)
           and (v_maker is null or public.catalog_maker_match(v_maker, coalesce(c.maker, f.maker), c.name))
           and (
             (v_field in ('all', 'jan') and length(v_digits) >= 8 and e.jan = v_digits)
             or (v_field in ('all', 'code') and length(v_key) >= 3
                 and (regexp_replace(upper(coalesce(e.code_text, e.code_hint, '')), '[^A-Z0-9]', '', 'g') like v_key || '%'))
             or (v_field in ('all', 'name') and cardinality(v_words) > 0
                 and (select bool_and(strpos(lower(normalize(coalesce(e.line_text, ''), NFKC)), w) > 0) from unnest(v_words) w)))
         order by (e.jan = v_digits) desc, c.maker nulls last, c.name, e.page_number
         limit v_limit) q), '[]'::jsonb);
end;
$$;

-- ---- 6. 品名からJANの候補 ----

-- [p]: [{key, name, maker, code}] → [{key, candidates: [{jan, code, line_text, catalog, maker_match}]}]:
-- up to 5 catalog lines holding every word of the name (two words at least,
-- or one of four letters), the maker's own catalogs first.
create or replace function public.catalog_name_candidates(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  e jsonb;
  v_words text[];
  v_out jsonb := '[]'::jsonb;
  v_c jsonb;
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  for e in select * from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 50 loop
    v_words := public.catalog_words(e->>'name');
    if cardinality(v_words) = 0 or (cardinality(v_words) = 1 and length(v_words[1]) < 4) then
      continue;
    end if;
    select coalesce(jsonb_agg(x), '[]'::jsonb) into v_c
      from (
        select jsonb_build_object('jan', en.jan, 'code', coalesce(en.code_text, en.code_hint), 'line_text', left(en.line_text, 200),
                                  'catalog', c.name, 'catalog_id', c.id,
                                  'maker_match', public.catalog_maker_match(e->>'maker', c.maker, c.name)) as x
          from public.jan_catalog_entries en
          join public.jan_catalogs c on c.id = en.catalog_id and c.hidden_at is null
         where (select bool_and(strpos(lower(normalize(coalesce(en.line_text, ''), NFKC)), w) > 0) from unnest(v_words) w)
         order by public.catalog_maker_match(e->>'maker', c.maker, c.name) desc, c.id desc
         limit 5) q;
    if jsonb_array_length(v_c) > 0 then
      v_out := v_out || jsonb_build_object('key', e->'key', 'candidates', v_c);
    end if;
  end loop;
  return v_out;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array['public.catalog_sites_list(jsonb)', 'public.catalog_site_save(jsonb)',
                           'public.catalog_site_hide(bigint,boolean)', 'public.jan_catalog_edit(jsonb)',
                           'public.catalog_links()', 'public.catalog_link_status_save(jsonb)',
                           'public.catalog_files_list(jsonb)', 'public.catalog_words(text)',
                           'public.catalog_search_by(jsonb)', 'public.catalog_name_candidates(jsonb)'] loop
    execute format('grant execute on function %s to authenticated, service_role', f);
    execute format('revoke execute on function %s from public, anon', f);
  end loop;
end $$;

-- ---- メーカーの公式サイト・製品一覧（主要文具メーカー） ----
-- The web search looks at these first for the maker; the catalog page
-- lists them and shows any that no longer answers.

insert into public.knowledge_sources (url, host, kind, maker, note)
select v.url, lower(substring(v.url from '^https?://([^/:?#]+)')), 'site', v.maker, v.note
  from (values
    ('https://webcatalog.pilot.co.jp/', 'パイロット（PILOT）', 'フリクション、アクロボール、ドクターグリップ、4+1 ウッド（パック品PDF含む）'),
    ('https://www.pentel.co.jp/products/', 'ぺんてる（Pentel）', 'エナージェル、フローチューン、ビクーニャ、オレンズ、グラフ1000'),
    ('https://www.mpuni.co.jp/products/', '三菱鉛筆（uni）', 'ジェットストリーム、クルトガ、ユニボール ワン、ポスカ'),
    ('https://www.zebra.co.jp/pro/', 'ゼブラ（ZEBRA）', 'サラサクリップ、ブレン、デルガード、マッキー、マイルドライナー'),
    ('https://www.tombow.com/products/', 'トンボ鉛筆（Tombow）', 'MONO（モノ）、PiT（ピット）、プレイカラー、ZOOM'),
    ('https://www.craypas.co.jp/products/', 'サクラクレパス（SAKURA）', 'ボールサインiD、クーピー、クレパス、マイネーム'),
    ('https://sailor.co.jp/product/', 'セーラー万年筆（SAILOR）', 'プロフィット、四季織、ふでDEまんねん'),
    ('https://www.platinum-pen.co.jp/products/', 'プラチナ万年筆（PLATINUM）', 'プレピー、プロシオン、センチュリー、オ・レーヌ'),
    ('https://www.kokuyo-st.co.jp/stationery/', 'コクヨ（KOKUYO）', 'キャンパスノート、ハリナックス、カドケシ、ファイル・帳簿類'),
    ('https://www.kingjim.co.jp/products/', 'キングジム（KING JIM）', 'キングファイル、テプラ（TEPRA）、クリアーファイル、HITOTOKI'),
    ('https://bungu.plus.co.jp/', 'プラス（PLUS）', 'フィットカットカーブ、ホワイパー、ノリノ、フラットファイル'),
    ('https://www.lihit-lab.com/products/', 'リヒトラブ（LIHIT LAB.）', 'ツイストノート、AQUA DROPs、バッグインバッグ'),
    ('https://www.nakabayashi.co.jp/product/', 'ナカバヤシ（Nakabayashi）', 'ロジカルノート、フエルアルバム、シュレッダー'),
    ('https://www.e-maruman.co.jp/products/', 'マルマン（maruman）', 'クロッキーブック、図案スケッチブック、ルーズリーフ、ニーモシネ'),
    ('https://www.midori-japan.co.jp/products/', 'デザインフィル（ミドリ / MD）', 'MDノート、トラベラーズノート、レターセット・祝儀袋'),
    ('https://www.nichiban.co.jp/stationery/', 'ニチバン（NICHIBAN）', 'セロテープ、ナイスタック、製本テープ'),
    ('https://www.post-it.jp/', 'スリーエム（3M）', 'ポスト・イット（付箋）、スコッチ（テープ・はさみ）'),
    ('https://www.shachihata.co.jp/products/', 'シヤチハタ（Shachihata）', 'ネーム9、Xスタンパー、スタンプ台'),
    ('https://www.olfa.co.jp/products/', 'オルファ（OLFA）', 'カッターナイフ、カッターマット、替刃'),
    ('https://www.ntcutter.co.jp/products/', 'エヌティー（NTカッター）', 'NTカッター、デザインナイフ'),
    ('https://www.max-ltd.co.jp/product/op/', 'マックス（MAX）', 'ホッチキス、バイモ11、ナンバリング'),
    ('https://www.carl.co.jp/products/', 'カール事務器（CARL）', '穴あけパンチ、ディスクカッター、鉛筆削り'),
    ('https://www.sonic-s.co.jp/product/', 'ソニック（SONiC）', 'クリップ、コンパス、トキ・サポ（学習文具）'),
    ('https://www.kutsuwa.co.jp/items/', 'クツワ（KUTSUWA）', '筆箱、定規、工作・学童文具'),
    ('https://www.raymay.co.jp/stationery/', 'レイメイ藤井（RAYMAY）', 'ダ・ヴィンチ（システム手帳）、ケプト（Kept）、双眼鏡・地球儀'),
    ('https://www.san-x.co.jp/goods/', 'サンエックス（San-X）', 'すみっコぐらし、リラックマ（キャラクター文具）'),
    ('https://www.sun-star-st.jp/', 'サンスター文具（SUNSTAR）', 'キャラクター文具、アイデア文具（ウカンムリクリップ等）')
  ) as v(url, maker, note)
on conflict (url) do nothing;
