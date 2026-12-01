-- 入出庫履歴 / レポート's category condition (0234): a level of the tree,
-- upper or lower — 筆記具, ボールペン, 筆記具 > ボールペン, or the whole path —
-- takes in every product at it or under it, not only the exact path.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.run_report(text,jsonb,integer)'::regprocedure);
  n := replace(d, '(v_category is null or p.category = v_category)',
    $b$(v_category is null
                or strpos(' > ' || coalesce(p.category, '') || ' > ',
                          ' > ' || regexp_replace(btrim(v_category), '\s*[>＞]\s*', ' > ', 'g') || ' > ') > 0)$b$);
  if n = d then raise exception 'run_report: category condition not found'; end if;
  execute n;
end $$;

-- And 入出庫履歴 (stock_movements), which did not take the condition at all:
-- each movement's product category, and the same level rule.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.run_report(text,jsonb,integer)'::regprocedure);
  n := replace(d, 'm.product_name, pr.sku as product_code,', 'm.product_name, pr.sku as product_code, pr.category,');
  if n = d then raise exception 'run_report: movement columns not found'; end if;
  d := n;
  n := replace(d, 'and (v_jan_code is null or m.jan_code = v_jan_code)',
    $b$and (v_jan_code is null or m.jan_code = v_jan_code)
and (v_category is null
or strpos(' > ' || coalesce(pr.category, '') || ' > ',
' > ' || regexp_replace(btrim(v_category), '\s*[>＞]\s*', ' > ', 'g') || ' > ') > 0)$b$);
  if n = d then raise exception 'run_report: movement conditions not found'; end if;
  execute n;
end $$;
