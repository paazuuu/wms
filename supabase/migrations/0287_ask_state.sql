-- 0287: 注文を探す — the lines narrowed by where they stand (p->>'state'):
--   owed      未納・入荷待ち   正式発注 > 納品
--   delivered 納品済み         納品 > 0 and 納品 >= 正式発注
--   stock     在庫（未出庫）   納品 > 出庫
--   shipped   出庫済み         出庫 > 0 and 出庫 >= 納品 and 納品 >= 正式発注
-- With a state alone (no 品番, no days) the search runs too: every line in
-- that state. pc_ask_find is changed in place (its other parts as they are).
do $$
declare
  d text := pg_get_functiondef('public.pc_ask_find(jsonb)'::regprocedure);
  n text;
  a1 text := 'v_open boolean := cardinality(v_codes) = 0 and cardinality(v_words) = 0;';
  a2 text := '  if v_open and cardinality(v_sups) = 0 and cardinality(v_orders) = 0 and cardinality(v_ships) = 0';
  a3 text := E'\n  ), dated as (';
begin
  if (length(d) - length(replace(d, a1, ''))) / length(a1) <> 1
     or (length(d) - length(replace(d, a2, ''))) / length(a2) <> 1
     or (length(d) - length(replace(d, a3, ''))) / length(a3) <> 1 then
    raise exception 'pc_ask_find is not as expected';
  end if;
  n := replace(d, a1, a1 || E'\n  v_state text := coalesce(p->>''state'', '''');');
  n := replace(n, a2, a2 || ' and v_state = ''''');
  n := replace(n, a3, E'\n       and (v_state = ''''\n'
    || E'            or (v_state = ''owed'' and coalesce(s.confirmed_qty, 0) > coalesce(s.delivered_qty, 0))\n'
    || E'            or (v_state = ''delivered'' and coalesce(s.delivered_qty, 0) > 0\n'
    || E'                and coalesce(s.delivered_qty, 0) >= coalesce(s.confirmed_qty, 0))\n'
    || E'            or (v_state = ''stock'' and coalesce(s.delivered_qty, 0) > coalesce(s.shipped_qty, 0))\n'
    || E'            or (v_state = ''shipped'' and coalesce(s.shipped_qty, 0) > 0\n'
    || E'                and coalesce(s.shipped_qty, 0) >= coalesce(s.delivered_qty, 0)\n'
    || E'                and coalesce(s.delivered_qty, 0) >= coalesce(s.confirmed_qty, 0)))'
    || a3);
  if n = d then
    raise exception 'pc_ask_find unchanged';
  end if;
  execute n;
end $$;
