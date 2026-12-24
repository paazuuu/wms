-- 商品の写真の出どころ (0308): a JAN's kept picture may come from the web
-- (0179), from an Excel a wish list or a reply came in (the picture on the
-- JAN's own row), or be put in by a person. A person's is kept over a
-- file's, a file's over the web's (_shared/jan_photo.ts).
alter table public.jan_photos
  add column if not exists source text not null default 'web',
  add column if not exists from_name text,
  add column if not exists kept_by uuid;

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'jan_photos_source_check') then
    alter table public.jan_photos
      add constraint jan_photos_source_check check (source in ('web', 'file', 'hand'));
  end if;
end;
$$;

comment on column public.jan_photos.source is 'web: the page its name was found on; file: an Excel''s picture on the JAN''s row; hand: put in by a person';
comment on column public.jan_photos.from_name is 'The file it came from (source file or hand)';

-- 写真から選ぶ (0308): the JANs with a picture kept, newest first, as the
-- 品番 search gives its hits — the 品番, maker and name from our products,
-- else the last order that had the JAN, else what the web gave.
create or replace function public.pc_photo_gallery(p jsonb default '{}'::jsonb)
 returns jsonb
 language plpgsql
 stable security definer
 set search_path to ''
as $function$
declare
  v_maker text := nullif(btrim(normalize(coalesce(p->>'maker', ''), NFKC)), '');
  v_limit integer := least(greatest(coalesce((p->>'limit')::integer, 60), 1), 200);
begin
  if not (public.pc_can_view() or public.has_permission('product.view')) then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'code', x.code, 'jan', x.jan, 'maker', x.maker, 'name', x.name, 'name_en', x.name_en, 'source', x.source, 'score', 0)
             order by x.looked_at desc, x.jan)
      from (
        select f.jan, f.looked_at, coalesce(pr.sku, l.product_code) as code, coalesce(pr.maker, l.maker, w.maker) as maker,
               coalesce(pr.name, l.name, w.name) as name, coalesce(pr.name_en, l.name_en) as name_en,
               case when pr.id is not null then 'library' when l.product_code is not null then 'history' else 'web' end as source
          from public.jan_photos f
          left join lateral (
            select q.id, q.sku, q.maker, q.name, q.name_en from public.products q where q.jan_code = f.jan order by q.id limit 1) pr on true
          left join lateral (
            select k.product_code, k.maker, k.name, k.name_en from public.pc_lines k
             where not k.removed and coalesce(k.jan_code, k.jan_found) = f.jan and k.product_code is not null
             order by k.id desc limit 1) l on true
          left join public.jan_name_lookups w on w.jan = f.jan
         where f.found
           and (v_maker is null
                or strpos(upper(normalize(coalesce(pr.maker, l.maker, w.maker, ''), NFKC)), upper(v_maker)) > 0)
         order by f.looked_at desc, f.jan
         limit v_limit) x), '[]'::jsonb);
end;
$function$;

revoke all on function public.pc_photo_gallery(jsonb) from public, anon;
grant execute on function public.pc_photo_gallery(jsonb) to authenticated, service_role;
