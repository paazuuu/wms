-- 0262: カタログの文の検索を速く. Each catalog line kept also as it is
-- compared (NFKC, lower case: line_key), and the maker's catalogs found once
-- per product rather than once per line — 品名からJANの候補 (0261) took
-- seconds for a few products.

alter table public.jan_catalog_entries
  add column if not exists line_key text generated always as (lower(normalize(coalesce(line_text, ''), NFKC))) stored;

create or replace function public.catalog_name_candidates(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  e jsonb;
  v_words text[];
  v_mine bigint[];
  v_out jsonb := '[]'::jsonb;
  v_c jsonb;
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  for e in select * from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 20 loop
    v_words := public.catalog_words(e->>'name');
    if cardinality(v_words) = 0 or (cardinality(v_words) = 1 and length(v_words[1]) < 4) then
      continue;
    end if;
    select coalesce(array_agg(c.id), '{}') into v_mine
      from public.jan_catalogs c
     where c.hidden_at is null and public.catalog_maker_match(e->>'maker', c.maker, c.name);
    select coalesce(jsonb_agg(x), '[]'::jsonb) into v_c
      from (
        select jsonb_build_object('jan', en.jan, 'code', coalesce(en.code_text, en.code_hint), 'line_text', left(en.line_text, 200),
                                  'catalog', c.name, 'catalog_id', c.id, 'maker_match', c.id = any (v_mine)) as x
          from public.jan_catalog_entries en
          join public.jan_catalogs c on c.id = en.catalog_id and c.hidden_at is null
         where (select bool_and(strpos(en.line_key, w) > 0) from unnest(v_words) w)
         order by (c.id = any (v_mine)) desc, c.id desc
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
  src text;
  dst text;
begin
  src := pg_get_functiondef('public.catalog_search_by(jsonb)'::regprocedure);
  dst := replace(src, $x$strpos(lower(normalize(coalesce(e.line_text, ''), NFKC)), w)$x$, $x$strpos(e.line_key, w)$x$);
  if dst = src then raise exception '0262: catalog_search_by unchanged'; end if;
  execute dst;
end $$;
