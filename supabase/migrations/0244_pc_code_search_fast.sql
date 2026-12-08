-- 0244: the catalog lines' letters and digits kept beside them (code_text),
-- so a 型番 search reads one column instead of normalizing every line each
-- time; pc_code_search reads it.
alter table public.jan_catalog_entries
  add column if not exists code_text text generated always as (public.pc_code_key(line_text)) stored;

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
                   strpos(e.code_text, v_key) as kat,
                   coalesce(nullif(strpos(e.code_text, e.jan), 0),
                            nullif(strpos(e.code_text, right(e.jan, 6)), 0), 10000) as jat
          ) t
          cross join lateral (
            select regexp_replace(substring(substr(t.txt, x.at) from '^[A-Z0-9][A-Z0-9./-]*'), '(45|49)[0-9]{11}.*$', '') as code, x.at
              from (select coalesce(nullif(strpos(t.txt, substring(t.txt from v_pat)), 0), 1) as at) x
          ) m
         where length(v_key) >= 3
           and e.jan ~ '^[0-9]{13}$'
           and e.code_text like '%' || v_key || '%'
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
