-- 0270: 期日は発注日から 35 日
--
-- The due date of a product ordered and not delivered is its order date
-- (発注日: the case's, else the order's — from the file's name, its cells or
-- typed) plus 35 days, as the 35-day alert counts. pc_undelivered gives both.

do $do$
declare
  src text := pg_get_functiondef('public.pc_undelivered(jsonb)'::regprocedure);
  dst text := src;
begin
  dst := replace(dst, $x$'due', coalesce(c.wish_date, o.wish_date),$x$,
                      $x$'ordered_on', coalesce(c.wish_date, o.wish_date),
                 'due', coalesce(c.wish_date, o.wish_date) + 35,$x$);
  if dst = src then
    raise exception 'pc_undelivered not changed as expected';
  end if;
  execute dst;
end $do$;
