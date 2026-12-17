-- 未納の期日 (0285): counted from the first wish — the order's 注文日 (its
-- wish date), else the supplier case's — not from the 正式発注's day. Before
-- the day a product still not delivered may yet come in parts (入荷待ち);
-- from the day on it is 未納, alerted (the 35-day alert and the daily
-- notice to those who order), and offered for cancelling.
do $a$
declare
  v_def text;
  v_pat text;
  v_n integer;
begin
  -- 未納品一覧: its 期日.
  v_def := pg_get_functiondef('public.pc_undelivered(jsonb)'::regprocedure);
  v_pat := $r$'due', coalesce\(\(select max\(s\.happened_at at time zone 'Asia/Tokyo'\)::date from public\.pc_steps s\s+where s\.case_id = c\.id and s\.kind = 'confirm'\),\s+c\.wish_date, o\.wish_date\) \+ public\.pc_due_days\(\)$r$;
  select count(*) into v_n from regexp_matches(v_def, v_pat, 'g');
  if v_n <> 1 then
    raise exception 'pc_undelivered: the part to change was found % times', v_n;
  end if;
  execute regexp_replace(v_def, v_pat,
    $x$'due', coalesce(o.wish_date, c.wish_date, (select max(s.happened_at at time zone 'Asia/Tokyo')::date from public.pc_steps s
                                   where s.case_id = c.id and s.kind = 'confirm')) + public.pc_due_days()$x$);

  -- The 35-day alert (and the daily notice built on it): the same day.
  v_def := pg_get_functiondef('public.pc_alerts_core(integer)'::regprocedure);
  v_pat := $r$coalesce\(\(select max\(s\.happened_at at time zone 'Asia/Tokyo'\)::date from public\.pc_steps s\s+where s\.case_id = c\.id and s\.kind = 'confirm'\), c\.wish_date\)$r$;
  select count(*) into v_n from regexp_matches(v_def, v_pat, 'g');
  if v_n <> 2 then
    raise exception 'pc_alerts_core: the part to change was found % times', v_n;
  end if;
  execute regexp_replace(v_def, v_pat,
    $x$coalesce((select o2.wish_date from public.pc_orders o2 where o2.id = c.order_id), c.wish_date,
             (select max(s.happened_at at time zone 'Asia/Tokyo')::date from public.pc_steps s
               where s.case_id = c.id and s.kind = 'confirm'))$x$, 'g');
end;
$a$;
