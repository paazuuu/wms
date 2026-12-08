-- 発注ファイル作りの手助け (0243): 型番の曖昧検索と、足りない項目の補充。
--
-- pc_code_search(p {q, maker, limit}): candidates for a 型番 typed in part —
-- from our products (品番 / 名前), the codes suppliers use, earlier orders,
-- what the web gave before, and the makers' catalogs (the code found in a
-- catalog line near a JAN: the nearer, the likelier; a bit of the line is
-- given to judge by). Each: {code, jan, maker, name, name_en, source,
-- catalog, page, snippet, url, score}, best first.
--
-- pc_code_fill(p [{key, code, maker, jan}]): for each line, what is known of
-- it by its exact 型番 (or its JAN): {key, jan, maker, name, name_en, source}
-- — to fill in what a wish list leaves out.

create or replace function public.pc_code_key(p text)
returns text language sql immutable set search_path = '' as $$
  select regexp_replace(upper(normalize(coalesce(p, ''), NFKC)), '[^A-Z0-9]', '', 'g')
$$;

-- A maker's name from its catalog: the maker set on it, or the catalog's
-- name without "総合カタログ2026" and the like.
create or replace function public.pc_catalog_maker(p_maker text, p_name text)
returns text language sql immutable set search_path = '' as $$
  select coalesce(nullif(btrim(p_maker), ''),
                  nullif(btrim(regexp_replace(
                    regexp_replace(normalize(coalesce(p_name, ''), NFKC),
                                   '(総合|製品|ステーショナリー|オリジナル文具|文具事務用品総合|パソコン関連用品総合)?カタログ.*$', ''),
                    '^(LOOK UP)?[0-9/ ]*', '')), ''))
$$;

create or replace function public.pc_code_search(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_raw text := btrim(upper(normalize(coalesce(p->>'q', ''), NFKC)));
  v_key text := public.pc_code_key(p->>'q');
  v_maker text := nullif(btrim(normalize(coalesce(p->>'maker', ''), NFKC)), '');
  v_limit integer := least(greatest(coalesce((p->>'limit')::integer, 30), 1), 100);
  v_pat text;
begin
  if not (public.pc_can_view() or public.has_permission('product.view')) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  if length(v_key) < 2 and length(v_raw) < 2 then
    return '[]'::jsonb;
  end if;
  -- The 型番 as written in a catalog: its letters and digits, maybe with a
  -- hyphen, space, dot or slash between.
  v_pat := (select string_agg(regexp_replace(ch, '([.^$*+?()\[\]{}|\\-])', '\\\1', 'g'), '[-‐－ ./]?' order by i)
              from regexp_split_to_table(v_key, '') with ordinality as t(ch, i));
  return coalesce((
    with hits as (
      -- 1. Our products: by 品番, or by name.
      select pr.sku as code, pr.jan_code as jan, pr.maker, pr.name, pr.name_en, 'library' as source,
             null::text as catalog, null::text as page, null::text as snippet, null::text as url,
             case when public.pc_code_key(pr.sku) = v_key then 100
                  when public.pc_code_key(pr.sku) like v_key || '%' then 85
                  when length(v_key) >= 2 and public.pc_code_key(pr.sku) like '%' || v_key || '%' then 70
                  else 45 end as score
        from public.products pr
       where (length(v_key) >= 2 and public.pc_code_key(pr.sku) like '%' || v_key || '%')
          or (length(v_raw) >= 2 and upper(normalize(coalesce(pr.name, ''), NFKC)) like '%' || v_raw || '%')
      union all
      -- 2. The codes suppliers use for our products.
      select coalesce(s.supplier_model_number, s.supplier_code), pr.jan_code, coalesce(pr.maker, s.supplier_maker),
             coalesce(pr.name, s.supplier_name), pr.name_en, 'supplier', null, null, null, null,
             case when v_key in (public.pc_code_key(s.supplier_code), public.pc_code_key(s.supplier_model_number)) then 95 else 65 end
        from public.supplier_product_names s
        join public.products pr on pr.id = s.product_id
       where s.is_active is not false and length(v_key) >= 2
         and (public.pc_code_key(s.supplier_code) like '%' || v_key || '%'
              or public.pc_code_key(s.supplier_model_number) like '%' || v_key || '%')
      union all
      -- 3. Earlier orders.
      select distinct on (public.pc_code_key(l.product_code), coalesce(l.jan_code, l.jan_found))
             l.product_code, coalesce(l.jan_code, l.jan_found), l.maker, l.name, l.name_en, 'history', null, null, null, null,
             case when public.pc_code_key(l.product_code) = v_key then 90
                  when public.pc_code_key(l.product_code) like v_key || '%' then 75 else 60 end
        from public.pc_lines l
       where not l.removed and length(v_key) >= 2 and public.pc_code_key(l.product_code) like '%' || v_key || '%'
         and coalesce(l.jan_code, l.jan_found) is not null
      union all
      -- 4. What the web gave before.
      select w.code, w.jan, w.maker, w.product_name, null, 'web', null, null, null, w.source_url,
             case when w.code_key = v_key then 85 else 55 end
        from public.code_jan_lookups w
       where w.jan is not null and coalesce(w.confidence, 0) >= 0.7 and length(v_key) >= 2 and w.code_key like '%' || v_key || '%'
      union all
      -- 5. The makers' catalogs: the line holds the 型番, the entry's JAN
      -- near it.
      select * from (
        select m.code, e.jan, public.pc_catalog_maker(c.maker, c.name), null::text, null::text, 'catalog', c.name, e.page_number,
               substr(t.txt, greatest(m.at - 30, 1), 90),
               case when c.kind = 'icata' then c.url else null end,
               (case when public.pc_code_key(m.code) = v_key then 80 else 62 end)
                 - least(abs(t.jat - t.kat), 200) / 8 as score
          from public.jan_catalog_entries e
          join public.jan_catalogs c on c.id = e.catalog_id
          cross join lateral (
            select upper(normalize(e.line_text, NFKC)) as txt,
                   strpos(public.pc_code_key(e.line_text), v_key) as kat,
                   coalesce(nullif(strpos(public.pc_code_key(e.line_text), e.jan), 0),
                            nullif(strpos(public.pc_code_key(e.line_text), right(e.jan, 6)), 0), 10000) as jat
          ) t
          cross join lateral (
            select regexp_replace(substring(substr(t.txt, x.at) from '^[A-Z0-9][A-Z0-9./-]*'), '(45|49)[0-9]{11}.*$', '') as code, x.at
              from (select coalesce(nullif(strpos(t.txt, substring(t.txt from v_pat)), 0), 1) as at) x
          ) m
         where length(v_key) >= 3
           and e.jan ~ '^[0-9]{13}$'
           and public.pc_code_key(e.line_text) like '%' || v_key || '%'
           and (v_maker is null or public.pc_catalog_maker(c.maker, c.name) is null
                or strpos(public.pc_catalog_maker(c.maker, c.name), v_maker) > 0
                or strpos(v_maker, public.pc_catalog_maker(c.maker, c.name)) > 0)
         order by 11 desc
         limit 60) cat
    ), best as (
      select distinct on (coalesce(h.jan, ''), public.pc_code_key(h.code)) h.*
        from hits h
       where (v_maker is null or h.maker is null or strpos(normalize(h.maker, NFKC), v_maker) > 0
              or strpos(v_maker, normalize(h.maker, NFKC)) > 0)
       order by coalesce(h.jan, ''), public.pc_code_key(h.code), h.score desc
    )
    select jsonb_agg(to_jsonb(b) order by b.score desc, b.code)
      from (select * from best order by score desc, code limit v_limit) b), '[]'::jsonb);
end;
$$;

create or replace function public.pc_code_fill(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_e jsonb;
  v_key text;
  v_jan text;
  v_out jsonb := '[]'::jsonb;
  r record;
begin
  if not (public.pc_can_view() or public.has_permission('product.view')) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  for v_e in select value from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 500 loop
    v_key := public.pc_code_key(v_e->>'code');
    v_jan := nullif(regexp_replace(coalesce(v_e->>'jan', ''), '[^0-9]', '', 'g'), '');
    r := null;
    -- Our products: by JAN, else by 品番 (one only).
    select pr.jan_code as jan, pr.maker, pr.name, pr.name_en, 'library' as source into r
      from public.products pr
     where (v_jan is not null and pr.jan_code = v_jan)
        or (v_jan is null and length(v_key) >= 3 and public.pc_code_key(pr.sku) = v_key)
     order by (pr.jan_code = v_jan) desc nulls last, pr.id
     limit 1;
    if r.source is null then
      select coalesce(l.jan_code, l.jan_found) as jan, l.maker, l.name, l.name_en, 'history' as source into r
        from public.pc_lines l
       where not l.removed and coalesce(l.name, '') <> ''
         and ((v_jan is not null and coalesce(l.jan_code, l.jan_found) = v_jan)
              or (length(v_key) >= 3 and public.pc_code_key(l.product_code) = v_key))
       order by l.updated_at desc
       limit 1;
    end if;
    if r.source is null then
      select w.jan, w.maker, w.product_name as name, null::text as name_en, 'web' as source into r
        from public.code_jan_lookups w
       where w.jan is not null and coalesce(w.product_name, '') <> ''
         and ((v_jan is not null and w.jan = v_jan) or (length(v_key) >= 3 and w.code_key = v_key))
       order by w.looked_at desc
       limit 1;
    end if;
    if r.source is null and v_jan is not null then
      -- A catalog that lists the JAN gives at least the maker.
      select v_jan as jan, public.pc_catalog_maker(c.maker, c.name) as maker, null::text as name, null::text as name_en,
             'catalog' as source into r
        from public.jan_catalog_entries e
        join public.jan_catalogs c on c.id = e.catalog_id
       where e.jan = v_jan
       limit 1;
    end if;
    if r.source is not null then
      v_out := v_out || jsonb_strip_nulls(jsonb_build_object('key', v_e->'key', 'jan', r.jan, 'maker', r.maker,
                                                             'name', r.name, 'name_en', r.name_en, 'source', r.source));
    end if;
  end loop;
  return v_out;
end;
$$;

grant execute on function public.pc_code_search(jsonb) to authenticated, service_role;
grant execute on function public.pc_code_fill(jsonb) to authenticated, service_role;
revoke execute on function public.pc_code_search(jsonb) from public, anon;
revoke execute on function public.pc_code_fill(jsonb) from public, anon;
grant execute on function public.pc_code_key(text) to authenticated, service_role;
grant execute on function public.pc_catalog_maker(text, text) to authenticated, service_role;
