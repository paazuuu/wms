-- 0288: 注文を探す — one more state (p->>'state' = 'asking'): 手配中, lines
-- with no 正式発注 yet and nothing delivered. pc_ask_find changed in place.
do $$
declare
  d text := pg_get_functiondef('public.pc_ask_find(jsonb)'::regprocedure);
  n text;
  a text := E'            or (v_state = ''stock''';
begin
  if (length(d) - length(replace(d, a, ''))) / length(a) <> 1 then
    raise exception 'pc_ask_find is not as expected';
  end if;
  n := replace(d, a, E'            or (v_state = ''asking'' and coalesce(s.confirmed_qty, 0) = 0 and coalesce(s.delivered_qty, 0) = 0)\n' || a);
  execute n;
end $$;
