-- 0326: 識別コード（HL・BL など）の違う商品を同じパレットに載せるか。
-- Kept with the pallet settings (pc_settings 'pallet', key mix_codes):
--   'fit'   two pallets of different codes are made one where all of both
--           goes on it (also when nothing is set),
--   'never' different codes are always on different pallets.
-- An app that does not know of it leaves it as it is.
do $patch$
declare
  d text := pg_get_functiondef('public.packing_settings_save(jsonb)'::regprocedure);
  a text := '  insert into public.pc_settings (key, value, updated_at, updated_by) values (''pallet'', v, now(), auth.uid())';
begin
  if position('mix_codes' in d) = 0 then
    if position(a in d) = 0 then
      raise exception 'packing_settings_save is not as expected';
    end if;
    execute replace(d, a,
      '  v := v || jsonb_strip_nulls(jsonb_build_object(''mix_codes'', case when p->>''mix_codes'' in (''fit'', ''never'') then p->>''mix_codes''' || chr(10) ||
      '    else (select s.value->>''mix_codes'' from public.pc_settings s where s.key = ''pallet'') end));' || chr(10) || a);
  end if;
end $patch$;

-- The rules the AI is told said that different codes are always apart: now
-- as set. A new version, only where that line still stands as first written.
insert into public.packing_rules (version, body_md, note)
select r.version + 1,
       replace(r.body_md, '- 識別コード（HL・BL など）が違う商品は、パレットを分ける。',
         '- 識別コード（HL・BL など）が違う商品を同じパレットに載せるかは、「パレット・梱包の設定」のとおりにする。'),
       '識別コードの混載を設定で選べるようにした（0326）'
  from public.packing_rules r
 where r.version = (select max(version) from public.packing_rules)
   and position('- 識別コード（HL・BL など）が違う商品は、パレットを分ける。' in r.body_md) > 0;
