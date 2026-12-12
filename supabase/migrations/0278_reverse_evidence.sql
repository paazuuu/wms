-- 0278: JAN → 品番 の見比べに、書き写しそのものを根拠として使わない。
--
-- pc_codes_by_jan は、ナレッジ・Web・仕入先の品番で見つからないとき、過去の注文の行
-- （pc_lines）から品番を探していた。同じファイルを前に保存していると、そのファイルの
-- 書き写し（まだ確かめていない JAN と品番）がそのまま「正しい」根拠になってしまう。
-- 過去の注文の行は、人が確定したもの（fix）か、品番から調べた JAN と一致したもの
-- （jan_found = jan_code）だけを根拠にする。取り下げた注文（0277）の行は使わない。
-- ナレッジでも、JAN の出どころが注文ファイル（'order'）のものは根拠にしない。

do $x$
declare
  r record;
  v_def text;
  v_n integer;
begin
  for r in
    select * from (values
      ('from public.pc_lines l where l.jan_code = v_jan and coalesce(l.product_code, '''') <> '''' and not l.removed',
       'from public.pc_lines l where l.jan_code = v_jan and coalesce(l.product_code, '''') <> '''' and not l.removed
          and (l.fix is not null or l.jan_found = l.jan_code)
          and not exists (select 1 from public.pc_cases c2 join public.pc_orders o2 on o2.id = c2.order_id
                           where c2.id = l.case_id and o2.removed_at is not null)'),
      ('from public.product_knowledge k where k.jan = v_jan and not k.archived and coalesce(k.code, '''') <> ''''',
       'from public.product_knowledge k where k.jan = v_jan and not k.archived and coalesce(k.code, '''') <> ''''
        and coalesce(k.sources->>''jan'', '''') <> ''order''')
    ) t(old_text, new_text)
  loop
    v_def := pg_get_functiondef('public.pc_codes_by_jan(jsonb)'::regprocedure);
    v_n := (length(v_def) - length(replace(v_def, r.old_text, ''))) / length(r.old_text);
    if v_n <> 1 then
      raise exception '0278: pc_codes_by_jan expected 1 match, found %', v_n;
    end if;
    execute replace(v_def, r.old_text, r.new_text);
  end loop;
end;
$x$;
