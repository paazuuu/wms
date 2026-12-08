-- 商品ナレッジ (0246): what the system has learned of a product, by its 品番
-- (and maker) — its JAN, name, English name, weight and size — gathered
-- once from wherever it was found (our products, the makers' catalogs, the
-- web) or set by a person, so the next order with the same 品番 needs no
-- catalog or web search. A person's entry (manual) is trusted over the rest;
-- what was found later only fills what is still empty.
--
-- knowledge_lookup(p [{key, code, maker, jan}]): for each 品番, what is known
--   — the knowledge first, then our products and the catalogs (the JAN by
--   jans_by_code; its weight and size from the catalog lines) — kept back
--   into the knowledge, with need_web where the JAN or the weight is still
--   missing and the web was not asked in the last 30 days.
-- knowledge_save(p [...]): what the web gave (the edge function), kept.
-- knowledge_list / knowledge_set / knowledge_archive: the screen.
-- knowledge_sources: the catalog URLs, PDF catalogs and sites a person
--   taught it (the web search is told to look there first).

create table if not exists public.product_knowledge (
  id bigint generated always as identity primary key,
  code text not null,
  code_key text not null,
  maker text,
  maker_key text not null default '',
  jan text,
  name text,
  name_en text,
  weight_g numeric(12, 2),
  width_mm numeric(10, 1),
  depth_mm numeric(10, 1),
  height_mm numeric(10, 1),
  size_text text,
  source text not null default 'catalog' check (source in ('manual', 'library', 'catalog', 'web', 'order')),
  sources jsonb not null default '{}'::jsonb,
  source_url text,
  catalog text,
  page text,
  confidence numeric(3, 2),
  verified boolean not null default false,
  archived boolean not null default false,
  note text,
  web_looked_at timestamptz,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_at timestamptz not null default now(),
  updated_by uuid
);
create unique index if not exists product_knowledge_code on public.product_knowledge (code_key, maker_key);
create index if not exists product_knowledge_jan on public.product_knowledge (jan);
alter table public.product_knowledge enable row level security;

create table if not exists public.knowledge_sources (
  id bigint generated always as identity primary key,
  url text not null unique,
  host text,
  kind text not null check (kind in ('viewer', 'pdf', 'site')),
  maker text,
  note text,
  jan_catalog_id bigint,
  catalog_file_id bigint,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
alter table public.knowledge_sources enable row level security;

create or replace function public.pc_maker_key(p text)
returns text language sql immutable set search_path = '' as $$
  select lower(regexp_replace(normalize(coalesce(p, ''), NFKC), '\s|株式会社|\(株\)|㈱|有限会社', '', 'g'))
$$;

-- A size printed near a JAN in a catalog line: 幅47×厚さ18×全長174mm,
-- W30×H45×D4mm, 286×65×340mm (cm read as ×10). {w, d, h, text} in the
-- order printed; null when there is none.
create or replace function public.pc_size_from_text(p_text text, p_jan text default null)
returns jsonb language plpgsql immutable set search_path = '' as $$
declare
  t text := normalize(coalesce(p_text, ''), NFKC);
  at integer;
  m text[];
  f numeric := 1;
begin
  if p_jan is not null then
    at := strpos(t, p_jan);
    if at > 0 then
      t := substr(t, greatest(at - 160, 1), 340);
    end if;
  end if;
  -- The product's own size first (本体・商品サイズ), not its box's.
  m := regexp_match(t,
    '(?:本体サイズ|商品サイズ|製品サイズ|本体寸法|本体|サイズ)[^0-9外梱包箱]{0,6}([0-9]+(?:\.[0-9]+)?)\s*(?:mm)?\s*[×xX*]\s*[^0-9×xX*]{0,4}?([0-9]+(?:\.[0-9]+)?)\s*(?:mm)?\s*[×xX*]\s*[^0-9×xX*]{0,4}?([0-9]+(?:\.[0-9]+)?)\s*(mm|cm|㎜|㎝)');
  if m is null then
    m := regexp_match(t,
      '([0-9]+(?:\.[0-9]+)?)\s*(?:mm)?\s*[×xX*]\s*[^0-9×xX*]{0,4}?([0-9]+(?:\.[0-9]+)?)\s*(?:mm)?\s*[×xX*]\s*[^0-9×xX*]{0,4}?([0-9]+(?:\.[0-9]+)?)\s*(mm|cm|㎜|㎝)');
  end if;
  if m is null then
    return null;
  end if;
  if m[4] in ('cm', '㎝') then
    f := 10;
  end if;
  return jsonb_build_object('w', m[1]::numeric * f, 'd', m[2]::numeric * f, 'h', m[3]::numeric * f,
                            'text', m[1] || '×' || m[2] || '×' || m[3] || m[4]);
end;
$$;

create or replace function public.knowledge_lookup(p jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_e jsonb;
  v_out jsonb := '[]'::jsonb;
  v_code text;
  v_key text;
  v_maker text;
  v_mkey text;
  v_jan text;
  v_src jsonb;
  k public.product_knowledge;
  lib record;
  cat record;
  v_size jsonb;
  v_found text;
  v_n integer;
  v_gap integer;
  v_row jsonb;
begin
  if not (public.pc_can_view() or public.has_permission('product.view')) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for v_e in select value from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 300 loop
    v_code := nullif(btrim(coalesce(v_e->>'code', '')), '');
    v_key := public.pc_code_key(v_code);
    v_maker := nullif(btrim(coalesce(v_e->>'maker', '')), '');
    v_mkey := public.pc_maker_key(v_maker);
    v_jan := nullif(regexp_replace(coalesce(v_e->>'jan', ''), '[^0-9]', '', 'g'), '');
    v_src := '{}'::jsonb;
    k := null;
    v_size := null;
    if length(v_key) < 3 and v_jan is null then
      v_out := v_out || jsonb_build_object('key', v_e->'key', 'miss', 'no_code');
      continue;
    end if;
    -- 1. What is known already.
    select * into k from public.product_knowledge n
     where not n.archived
       and ((length(v_key) >= 3 and n.code_key = v_key and (n.maker_key = v_mkey or n.maker_key = '' or v_mkey = ''))
            or (v_jan is not null and n.jan = v_jan))
     order by n.verified desc, (n.code_key = v_key) desc, (n.maker_key = v_mkey) desc, n.updated_at desc
     limit 1;
    if k.id is not null and k.jan is not null then
      v_jan := coalesce(v_jan, k.jan);
      v_src := v_src || jsonb_build_object('jan', k.source);
    end if;
    -- 2. The JAN from our products, suppliers' codes, earlier files, the
    -- catalogs, the web before.
    if v_jan is null and length(v_key) >= 3 then
      begin
        select r->>'jan', r->>'source' into v_jan, v_found
          from jsonb_array_elements(public.jans_by_code(jsonb_build_array(
                 jsonb_build_object('key', 0, 'code', v_code, 'maker', v_maker)))) r
         limit 1;
        if v_jan is not null then
          v_src := v_src || jsonb_build_object('jan', v_found);
        end if;
      exception when others then
        v_jan := null;
      end;
    elsif v_jan is not null and not v_src ? 'jan' then
      v_src := v_src || jsonb_build_object('jan', 'order');
    end if;
    -- 2b. The catalogs read more loosely (the 型番 near a JAN, 0243): taken
    -- only when it is clear — one JAN for the exact 品番, or one well ahead.
    if v_jan is null and length(v_key) >= 3 then
      begin
        select (array_agg(h->>'jan' order by (h->>'score')::int desc))[1],
               (array_agg(h->>'source' order by (h->>'score')::int desc))[1],
               count(distinct h->>'jan'),
               (array_agg((h->>'score')::int order by (h->>'score')::int desc))[1]
                 - coalesce((array_agg((h->>'score')::int order by (h->>'score')::int desc))[2], -100)
          into v_jan, v_found, v_n, v_gap
          from jsonb_array_elements(public.pc_code_search(jsonb_build_object('q', v_code, 'maker', v_maker, 'limit', 10))) h
         where public.pc_code_key(h->>'code') = v_key and coalesce(h->>'jan', '') <> '';
        if v_jan is not null and (v_n = 1 or v_gap >= 5) then
          v_src := v_src || jsonb_build_object('jan', v_found);
        else
          v_jan := null;
        end if;
      exception when others then
        v_jan := null;
      end;
    end if;
    -- 3. What our products and the catalogs say of that JAN (nothing when
    -- there is none).
    begin
      select pr.name, pr.name_en, pr.maker, pr.unit_weight_g, pr.width_mm, pr.depth_mm, pr.height_mm into lib
        from public.products pr where pr.jan_code = v_jan order by pr.id limit 1;
      select max(e.weight_g) as weight_g,
             (array_agg(public.pc_catalog_maker(c.maker, c.name)))[1] as maker,
             (array_agg(c.name order by e.weight_g is null, c.id))[1] as catalog,
             (array_agg(e.page_number order by e.weight_g is null, c.id))[1] as page,
             (array_agg(public.pc_size_from_text(e.line_text, v_jan)) filter (where public.pc_size_from_text(e.line_text, v_jan) is not null))[1] as size
        into cat
        from public.jan_catalog_entries e
        join public.jan_catalogs c on c.id = e.catalog_id
       where e.jan = v_jan;
      v_size := cat.size;
    end;
    v_row := jsonb_strip_nulls(jsonb_build_object(
      'jan', v_jan,
      'name', coalesce(k.name, lib.name),
      'name_en', coalesce(k.name_en, lib.name_en),
      'maker', coalesce(k.maker, v_maker, lib.maker, cat.maker),
      'weight_g', coalesce(k.weight_g, lib.unit_weight_g, cat.weight_g),
      'width_mm', coalesce(k.width_mm, lib.width_mm, (v_size->>'w')::numeric),
      'depth_mm', coalesce(k.depth_mm, lib.depth_mm, (v_size->>'d')::numeric),
      'height_mm', coalesce(k.height_mm, lib.height_mm, (v_size->>'h')::numeric),
      'size_text', coalesce(k.size_text, v_size->>'text'),
      'catalog', coalesce(k.catalog, cat.catalog),
      'page', coalesce(k.page, cat.page),
      'source_url', k.source_url));
    v_src := v_src
      || case when k.name is not null then jsonb_build_object('name', k.source)
              when lib.name is not null then '{"name": "library"}'::jsonb else '{}'::jsonb end
      || case when k.weight_g is not null then jsonb_build_object('weight', k.source)
              when lib.unit_weight_g is not null then '{"weight": "library"}'::jsonb
              when cat.weight_g is not null then '{"weight": "catalog"}'::jsonb else '{}'::jsonb end
      || case when k.width_mm is not null or k.size_text is not null then jsonb_build_object('size', k.source)
              when lib.width_mm is not null then '{"size": "library"}'::jsonb
              when v_size is not null then '{"size": "catalog"}'::jsonb else '{}'::jsonb end;
    -- 4. Kept back, for next time (what is there stays).
    if length(v_key) >= 3 and (v_row ?| array['jan', 'name', 'weight_g', 'width_mm']) then
      insert into public.product_knowledge (code, code_key, maker, maker_key, jan, name, name_en, weight_g, width_mm, depth_mm,
                                            height_mm, size_text, source, sources, catalog, page, updated_by)
      values (v_code, v_key, v_row->>'maker', public.pc_maker_key(v_row->>'maker'), v_row->>'jan', v_row->>'name', v_row->>'name_en',
              (v_row->>'weight_g')::numeric, (v_row->>'width_mm')::numeric, (v_row->>'depth_mm')::numeric,
              (v_row->>'height_mm')::numeric, v_row->>'size_text',
              case coalesce(v_src->>'jan', v_src->>'weight', 'catalog')
                when 'library' then 'library' when 'supplier' then 'library' when 'history' then 'order'
                when 'order' then 'order' when 'web' then 'web' when 'manual' then 'manual' else 'catalog' end,
              v_src, v_row->>'catalog', v_row->>'page', auth.uid())
      on conflict (code_key, maker_key) do update
        set jan = coalesce(product_knowledge.jan, excluded.jan),
            name = coalesce(product_knowledge.name, excluded.name),
            name_en = coalesce(product_knowledge.name_en, excluded.name_en),
            maker = coalesce(product_knowledge.maker, excluded.maker),
            weight_g = coalesce(product_knowledge.weight_g, excluded.weight_g),
            width_mm = coalesce(product_knowledge.width_mm, excluded.width_mm),
            depth_mm = coalesce(product_knowledge.depth_mm, excluded.depth_mm),
            height_mm = coalesce(product_knowledge.height_mm, excluded.height_mm),
            size_text = coalesce(product_knowledge.size_text, excluded.size_text),
            catalog = coalesce(product_knowledge.catalog, excluded.catalog),
            page = coalesce(product_knowledge.page, excluded.page),
            sources = excluded.sources || product_knowledge.sources,
            updated_at = now(),
            updated_by = auth.uid()
      returning * into k;
    end if;
    v_out := v_out || (v_row || jsonb_build_object(
      'key', v_e->'key', 'code', v_code, 'knowledge_id', k.id, 'sources', v_src,
      'verified', coalesce(k.verified, false),
      'need_web', (v_row->>'jan' is null or v_row->>'weight_g' is null)
                  and (k.web_looked_at is null or k.web_looked_at < now() - interval '30 days')
                  and length(v_key) >= 3));
  end loop;
  return v_out;
end;
$$;

-- What the web gave for each 品番 (or that it gave nothing: web_looked_at
-- is kept either way, so it is not asked again for 30 days).
create or replace function public.knowledge_save(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_e jsonb;
  v_key text;
  v_jan text;
  n integer := 0;
begin
  if not (public.pc_can_view() or public.has_permission('product.view')) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for v_e in select value from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 300 loop
    v_key := public.pc_code_key(v_e->>'code');
    continue when length(v_key) < 3;
    v_jan := nullif(regexp_replace(coalesce(v_e->>'jan', ''), '[^0-9]', '', 'g'), '');
    if v_jan is not null and not public.jan_check_ok(v_jan) then
      v_jan := null;
    end if;
    insert into public.product_knowledge (code, code_key, maker, maker_key, jan, name, weight_g, width_mm, depth_mm, height_mm,
                                          size_text, source, sources, source_url, confidence, web_looked_at, updated_by)
    values (btrim(v_e->>'code'), v_key, nullif(btrim(coalesce(v_e->>'maker', '')), ''), public.pc_maker_key(v_e->>'maker'), v_jan,
            nullif(btrim(coalesce(v_e->>'name', '')), ''), public.pc_num(v_e->>'weight_g'), public.pc_num(v_e->>'width_mm'),
            public.pc_num(v_e->>'depth_mm'), public.pc_num(v_e->>'height_mm'), nullif(btrim(coalesce(v_e->>'size_text', '')), ''),
            'web',
            jsonb_strip_nulls(jsonb_build_object('jan', case when v_jan is not null then 'web' end,
                                                 'weight', case when public.pc_num(v_e->>'weight_g') is not null then 'web' end,
                                                 'size', case when public.pc_num(v_e->>'width_mm') is not null then 'web' end,
                                                 'name', case when coalesce(v_e->>'name', '') <> '' then 'web' end)),
            nullif(btrim(coalesce(v_e->>'source_url', '')), ''), public.pc_num(v_e->>'confidence'), now(), auth.uid())
    on conflict (code_key, maker_key) do update
      set jan = coalesce(product_knowledge.jan, excluded.jan),
          name = coalesce(product_knowledge.name, excluded.name),
          weight_g = coalesce(product_knowledge.weight_g, excluded.weight_g),
          width_mm = coalesce(product_knowledge.width_mm, excluded.width_mm),
          depth_mm = coalesce(product_knowledge.depth_mm, excluded.depth_mm),
          height_mm = coalesce(product_knowledge.height_mm, excluded.height_mm),
          size_text = coalesce(product_knowledge.size_text, excluded.size_text),
          source_url = coalesce(product_knowledge.source_url, excluded.source_url),
          confidence = coalesce(product_knowledge.confidence, excluded.confidence),
          sources = excluded.sources || product_knowledge.sources,
          web_looked_at = now(),
          updated_at = now(),
          updated_by = auth.uid();
    n := n + 1;
  end loop;
  return n;
end;
$$;

create or replace function public.knowledge_list(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_q text := nullif(btrim(upper(normalize(coalesce(p->>'q', ''), NFKC))), '');
  v_missing text := nullif(p->>'missing', '');
  v_limit integer := least(greatest(coalesce((p->>'limit')::integer, 200), 1), 1000);
begin
  if not (public.pc_can_view() or public.has_permission('product.view')) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return jsonb_build_object(
    'rows', coalesce((
      select jsonb_agg(to_jsonb(n) || jsonb_build_object('by', public.user_display_name(coalesce(n.updated_by, n.created_by)))
                       order by n.updated_at desc, n.id desc)
        from (select * from public.product_knowledge n
               where not n.archived
                 and (v_q is null or n.code_key like '%' || public.pc_code_key(v_q) || '%' and length(public.pc_code_key(v_q)) >= 2
                      or n.jan like '%' || v_q || '%'
                      or upper(normalize(concat_ws(' ', n.name, n.maker, n.catalog), NFKC)) like '%' || v_q || '%')
                 and (v_missing is null
                      or (v_missing = 'jan' and n.jan is null)
                      or (v_missing = 'weight' and n.weight_g is null)
                      or (v_missing = 'size' and n.width_mm is null and n.size_text is null))
               order by n.updated_at desc, n.id desc
               limit v_limit) n), '[]'::jsonb),
    'counts', (select jsonb_build_object('all', count(*), 'jan', count(*) filter (where jan is null),
                                         'weight', count(*) filter (where weight_g is null),
                                         'size', count(*) filter (where width_mm is null and size_text is null))
                 from public.product_knowledge where not archived),
    'sources', coalesce((select jsonb_agg(to_jsonb(s) order by s.created_at desc) from public.knowledge_sources s), '[]'::jsonb));
end;
$$;

-- A person's entry (new, or a row put right): trusted over what was found.
create or replace function public.knowledge_set(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  v_code text := nullif(btrim(coalesce(p->>'code', '')), '');
  v_jan text := nullif(regexp_replace(coalesce(p->>'jan', ''), '[^0-9]', '', 'g'), '');
begin
  if not (public.pc_can_edit() or public.has_permission('product.manage')) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_code is null or length(public.pc_code_key(v_code)) < 2 then
    raise exception 'knowledge_code_required';
  end if;
  if v_jan is not null and not public.jan_check_ok(v_jan) then
    raise exception 'knowledge_bad_jan';
  end if;
  if v_id is null then
    select id into v_id from public.product_knowledge
     where code_key = public.pc_code_key(v_code) and maker_key = public.pc_maker_key(p->>'maker');
  end if;
  if v_id is null then
    insert into public.product_knowledge (code, code_key, maker, maker_key, source)
    values (v_code, public.pc_code_key(v_code), nullif(btrim(coalesce(p->>'maker', '')), ''), public.pc_maker_key(p->>'maker'), 'manual')
    returning id into v_id;
  end if;
  update public.product_knowledge
     set code = v_code,
         code_key = public.pc_code_key(v_code),
         maker = nullif(btrim(coalesce(p->>'maker', '')), ''),
         maker_key = public.pc_maker_key(p->>'maker'),
         jan = v_jan,
         name = nullif(btrim(coalesce(p->>'name', '')), ''),
         name_en = nullif(btrim(coalesce(p->>'name_en', '')), ''),
         weight_g = public.pc_num(p->>'weight_g'),
         width_mm = public.pc_num(p->>'width_mm'),
         depth_mm = public.pc_num(p->>'depth_mm'),
         height_mm = public.pc_num(p->>'height_mm'),
         size_text = nullif(btrim(coalesce(p->>'size_text', '')), ''),
         source_url = nullif(btrim(coalesce(p->>'source_url', '')), ''),
         note = nullif(btrim(coalesce(p->>'note', '')), ''),
         sources = '{"jan": "manual", "name": "manual", "weight": "manual", "size": "manual"}'::jsonb,
         verified = true,
         archived = false,
         updated_at = now(),
         updated_by = auth.uid()
   where id = v_id;
  return v_id;
end;
$$;

create or replace function public.knowledge_archive(p_id bigint, p_archived boolean default true)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not (public.pc_can_edit() or public.has_permission('product.manage')) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.product_knowledge set archived = p_archived, updated_at = now(), updated_by = auth.uid() where id = p_id;
  return found;
end;
$$;

-- A catalog URL, PDF catalog or site taught by a person.
create or replace function public.knowledge_source_add(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_url text := btrim(coalesce(p->>'url', ''));
  v_id bigint;
begin
  if not (public.pc_can_edit() or public.has_permission('product.manage')) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_url !~ '^https?://[^/\s]+' then
    raise exception 'knowledge_bad_url';
  end if;
  insert into public.knowledge_sources (url, host, kind, maker, note, jan_catalog_id, catalog_file_id)
  values (v_url, lower(substring(v_url from '^https?://([^/:?#]+)')), coalesce(p->>'kind', 'site'),
          nullif(btrim(coalesce(p->>'maker', '')), ''), nullif(btrim(coalesce(p->>'note', '')), ''),
          nullif(p->>'jan_catalog_id', '')::bigint, nullif(p->>'catalog_file_id', '')::bigint)
  on conflict (url) do update
    set kind = excluded.kind, maker = coalesce(excluded.maker, knowledge_sources.maker),
        note = coalesce(excluded.note, knowledge_sources.note),
        jan_catalog_id = coalesce(excluded.jan_catalog_id, knowledge_sources.jan_catalog_id),
        catalog_file_id = coalesce(excluded.catalog_file_id, knowledge_sources.catalog_file_id)
  returning id into v_id;
  return v_id;
end;
$$;

-- The sites taught for a maker (any maker when it is not known): where the
-- web search is told to look first.
create or replace function public.knowledge_sites(p_maker text default null)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(distinct s.url), '[]'::jsonb)
    from public.knowledge_sources s
   where s.kind = 'site'
     and (s.maker is null or p_maker is null
          or strpos(public.pc_maker_key(p_maker), public.pc_maker_key(s.maker)) > 0
          or strpos(public.pc_maker_key(s.maker), public.pc_maker_key(p_maker)) > 0)
$$;

grant execute on function public.knowledge_lookup(jsonb) to authenticated, service_role;
grant execute on function public.knowledge_save(jsonb) to authenticated, service_role;
grant execute on function public.knowledge_list(jsonb) to authenticated, service_role;
grant execute on function public.knowledge_set(jsonb) to authenticated, service_role;
grant execute on function public.knowledge_archive(bigint, boolean) to authenticated, service_role;
grant execute on function public.knowledge_source_add(jsonb) to authenticated, service_role;
grant execute on function public.knowledge_sites(text) to authenticated, service_role;
revoke execute on function public.knowledge_lookup(jsonb) from public, anon;
revoke execute on function public.knowledge_save(jsonb) from public, anon;
revoke execute on function public.knowledge_list(jsonb) from public, anon;
revoke execute on function public.knowledge_set(jsonb) from public, anon;
revoke execute on function public.knowledge_archive(bigint, boolean) from public, anon;
revoke execute on function public.knowledge_source_add(jsonb) from public, anon;
revoke execute on function public.knowledge_sites(text) from public, anon;
grant execute on function public.pc_maker_key(text) to authenticated, service_role;
grant execute on function public.pc_size_from_text(text, text) to authenticated, service_role;
