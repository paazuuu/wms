-- 0273: 強いAIの30日の休みをやめる — ai_strong_tried no longer gives back
-- anything, so the stronger AI is asked again whenever the app asks it:
-- once per check of a file (the app's limit, so it cannot go round and
-- round), and again when a person asks for that row (0272). What it did
-- not find is still recorded by ai_strong_mark.
do $x$
declare
  v_def text;
  v_new text;
begin
  select pg_get_functiondef('public.ai_strong_tried(text, text[], integer)'::regprocedure) into v_def;
  v_new := replace(v_def,
    $a$and t.tried_at > now() - make_interval(days => greatest(coalesce(p_days, 30), 1))$a$,
    $a$and false  -- 0273: no rest any more (the record is kept, not used)$a$);
  if v_new = v_def then
    raise exception 'ai_strong_tried: unexpected definition';
  end if;
  execute v_new;
end;
$x$;

comment on function public.ai_strong_tried(text, text[], integer) is
  '0273 から常に空を返す（強いAIの30日の休みはなし）。記録は ai_strong_tries に残る。';
