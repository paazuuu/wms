-- 入出荷実績 by category (0233): each file's row carries the categories of
-- the products on it (their 上位 › 下位 paths), so the report can be
-- narrowed to a category. Patched in place, each change checked.
do $$
declare
  d text;
  n text;
begin
  d := pg_get_functiondef('public.work_log(date,date,bigint,boolean)'::regprocedure);
  n := replace(d, $a$'lines', m.line_count,$a$,
    $b$'lines', m.line_count,
        'categories', (select coalesce(jsonb_agg(distinct p.category), '[]'::jsonb)
                         from public.master_import_lines li
                         join public.products p on p.id = li.product_id or (li.product_id is null and p.jan_code = li.jan_code)
                        where li.import_id = m.id and coalesce(p.category, '') <> ''),$b$);
  if n = d then raise exception 'work_log: receipt lines not found'; end if;
  d := n;
  n := replace(d, $a$'lines', f.line_count,$a$,
    $b$'lines', f.line_count,
        'categories', (select coalesce(jsonb_agg(distinct p.category), '[]'::jsonb)
                         from public.outbound_file_lines li
                         join public.products p on p.id = li.product_id or (li.product_id is null and p.jan_code = li.jan_code)
                        where li.file_id = f.id and coalesce(p.category, '') <> ''),$b$);
  if n = d then raise exception 'work_log: outbound lines not found'; end if;
  execute n;
end $$;
