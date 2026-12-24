-- 0310: spellings met in the packing lists made before, for the same goods:
-- "MAKER" is a slip for Marker. They are read as that kind, not as a new one.
update public.goods_kinds
   set aka = (select array_agg(distinct a) from unnest(aka || array['maker', 'marker pen', 'markers']) a)
 where name_en = 'Marker';
update public.goods_kinds
   set aka = (select array_agg(distinct a) from unnest(aka || array['metal toys']) a)
 where name_en = 'Metal Toy';
