-- カタログの置き場 (0240): the makers' catalogs kept in the WMS — this year's
-- PDF 総合カタログ, price lists, leaflets — in a folder of their own, by
-- year and maker, beside the catalogs read from the makers' web viewers
-- (jan_catalogs: icata, meclib).
--
-- * catalog_files: one file kept (bucket catalog-files, <year>/…), its year,
--   maker and name. A PDF is also read for its JANs (by the jan-catalog
--   function, into jan_catalogs / jan_catalog_entries, as before): then
--   jan_catalog_id names that reading, and the 品番 → JAN lookups
--   (jans_by_code) find what it lists.
-- * catalog_files_list: the files (with what their reading found) and the
--   web catalogs; catalog_search: a 品番, JAN or word looked for inside every
--   catalog, with the catalog and page it is on.
-- * Seen by those who see orders or products; kept by those who manage
--   orders or products. A file is put away (hidden_at), not erased.

create table if not exists public.catalog_files (
  id bigint generated always as identity primary key,
  year integer not null check (year between 2000 and 2100),
  maker text,
  name text not null,
  file_name text not null,
  storage_path text not null unique,
  file_size bigint,
  content_type text,
  note text,
  jan_catalog_id bigint,
  hidden_at timestamptz,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_at timestamptz not null default now()
);
create index if not exists catalog_files_year on public.catalog_files (year, maker);
alter table public.catalog_files enable row level security;

create or replace function public.catalog_can_view()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.pc_can_view() or public.has_permission('product.view') or public.has_permission('product.manage');
$$;
create or replace function public.catalog_can_edit()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.is_system_admin() or public.pc_can_edit() or public.has_permission('product.manage');
$$;
grant execute on function public.catalog_can_view(), public.catalog_can_edit() to authenticated, service_role;
revoke execute on function public.catalog_can_view(), public.catalog_can_edit() from public, anon;

insert into storage.buckets (id, name, public, file_size_limit)
values ('catalog-files', 'catalog-files', false, 104857600)
on conflict (id) do nothing;

do $$
begin
  if not exists (select 1 from pg_policies where schemaname = 'storage' and policyname = 'catalog-files: keepers upload') then
    create policy "catalog-files: keepers upload" on storage.objects
      for insert to authenticated
      with check (bucket_id = 'catalog-files' and public.catalog_can_edit());
  end if;
  if not exists (select 1 from pg_policies where schemaname = 'storage' and policyname = 'catalog-files: viewers read') then
    create policy "catalog-files: viewers read" on storage.objects
      for select to authenticated
      using (bucket_id = 'catalog-files' and public.catalog_can_view());
  end if;
end $$;

-- A file kept, or its details changed. p: {id?, year, maker, name, file_name,
-- storage_path, file_size, content_type, note, jan_catalog_id}. Its id.
create or replace function public.catalog_file_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
begin
  if not public.catalog_can_edit() then
    raise exception 'not permitted: purchase_order.manage or product.manage required';
  end if;
  if v_id is null then
    insert into public.catalog_files (year, maker, name, file_name, storage_path, file_size, content_type, note, jan_catalog_id)
    values (coalesce(nullif(p->>'year', '')::integer, extract(year from now() at time zone 'Asia/Tokyo')::integer),
            nullif(btrim(coalesce(p->>'maker', '')), ''),
            coalesce(nullif(btrim(coalesce(p->>'name', '')), ''), p->>'file_name'),
            p->>'file_name', p->>'storage_path', nullif(p->>'file_size', '')::bigint,
            nullif(p->>'content_type', ''), nullif(btrim(coalesce(p->>'note', '')), ''),
            nullif(p->>'jan_catalog_id', '')::bigint)
    returning id into v_id;
  else
    update public.catalog_files
       set year = coalesce(nullif(p->>'year', '')::integer, year),
           maker = nullif(btrim(coalesce(p->>'maker', '')), ''),
           name = coalesce(nullif(btrim(coalesce(p->>'name', '')), ''), name),
           note = nullif(btrim(coalesce(p->>'note', '')), ''),
           jan_catalog_id = coalesce(nullif(p->>'jan_catalog_id', '')::bigint, jan_catalog_id),
           updated_at = now()
     where id = v_id;
    if not found then
      raise exception 'catalog file % not found', v_id;
    end if;
  end if;
  return v_id;
end;
$$;

-- Put away (or back).
create or replace function public.catalog_file_hide(p_id bigint, p_hidden boolean)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.catalog_can_edit() then
    raise exception 'not permitted: purchase_order.manage or product.manage required';
  end if;
  update public.catalog_files set hidden_at = case when p_hidden then now() end, updated_at = now() where id = p_id;
  return found;
end;
$$;

-- The files (newest year first; put away ones only when asked), what their
-- reading found, and the catalogs read from the makers' web viewers. p:
-- {year, maker, q, hidden}.
create or replace function public.catalog_files_list(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_year integer := nullif(p->>'year', '')::integer;
  v_maker text := nullif(btrim(coalesce(p->>'maker', '')), '');
  v_q text := nullif(lower(btrim(coalesce(p->>'q', ''))), '');
  v_hidden boolean := coalesce((p->>'hidden')::boolean, false);
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  return jsonb_build_object(
    'files', coalesce((
      select jsonb_agg(to_jsonb(f) || jsonb_build_object(
               'by', public.user_display_name(f.created_by),
               'entry_count', jc.entry_count, 'page_count', jc.page_count, 'pages_read', jc.pages_read,
               'read_error', jc.sync_error)
             order by f.year desc, f.maker nulls last, f.name)
        from public.catalog_files f
        left join public.jan_catalogs jc on jc.id = f.jan_catalog_id
       where (v_hidden or f.hidden_at is null)
         and (v_year is null or f.year = v_year)
         and (v_maker is null or f.maker = v_maker)
         and (v_q is null or lower(concat_ws(' ', f.name, f.maker, f.file_name, f.note)) like '%' || v_q || '%')), '[]'::jsonb),
    'web', coalesce((
      select jsonb_agg(jsonb_build_object('id', c.id, 'kind', c.kind, 'name', c.name, 'maker', c.maker,
                                          'published', c.published, 'url', c.url, 'entry_count', c.entry_count,
                                          'page_count', c.page_count, 'synced_at', c.synced_at)
             order by c.maker nulls last, c.name)
        from public.jan_catalogs c
       where c.kind <> 'pdf'
         and (v_maker is null or c.maker = v_maker)
         and (v_q is null or lower(concat_ws(' ', c.name, c.maker, c.published)) like '%' || v_q || '%')), '[]'::jsonb),
    'years', coalesce((select jsonb_agg(distinct f.year) from public.catalog_files f where f.hidden_at is null), '[]'::jsonb),
    'makers', coalesce((select jsonb_agg(distinct m) from (
                select f.maker as m from public.catalog_files f where f.maker is not null and f.hidden_at is null
                union select c.maker from public.jan_catalogs c where c.maker is not null) x), '[]'::jsonb));
end;
$$;

-- A 品番, JAN or word looked for in every catalog: what is printed with it,
-- the catalog and page (and the kept file, or the maker's viewer page).
create or replace function public.catalog_search(p_q text, p_limit integer default 100)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_q text := btrim(normalize(coalesce(p_q, ''), NFKC));
  v_digits text := regexp_replace(v_q, '[^0-9]', '', 'g');
  v_key text := regexp_replace(upper(v_q), '[^A-Z0-9]', '', 'g');
begin
  if not public.catalog_can_view() then
    raise exception 'not permitted: purchase_order.view or product.view required';
  end if;
  if length(v_q) < 2 then
    return '[]'::jsonb;
  end if;
  return coalesce((
    select jsonb_agg(x)
      from (
        select jsonb_build_object(
                 'jan', e.jan, 'code_hint', e.code_hint, 'line_text', e.line_text, 'page', e.page_number,
                 'catalog_id', c.id, 'catalog', c.name, 'maker', c.maker, 'kind', c.kind,
                 'page_url', case when c.kind = 'icata' then public.jan_catalog_page_url(c, e.page_group) else c.url end,
                 'file_id', f.id, 'file_path', f.storage_path, 'file_name', f.file_name, 'year', f.year) as x
          from public.jan_catalog_entries e
          join public.jan_catalogs c on c.id = e.catalog_id
          left join public.catalog_files f on f.jan_catalog_id = c.id and f.hidden_at is null
         where (length(v_digits) >= 8 and e.jan = v_digits)
            or (length(v_key) >= 3 and regexp_replace(upper(coalesce(e.code_hint, '')), '[^A-Z0-9]', '', 'g') like v_key || '%')
            or lower(coalesce(e.line_text, '')) like '%' || lower(v_q) || '%'
         order by (e.jan = v_digits) desc, c.maker, c.name, e.page_number
         limit least(greatest(coalesce(p_limit, 100), 1), 300)) q), '[]'::jsonb);
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array['public.catalog_file_save(jsonb)', 'public.catalog_file_hide(bigint,boolean)',
                           'public.catalog_files_list(jsonb)', 'public.catalog_search(text,integer)'] loop
    execute format('grant execute on function %s to authenticated, service_role', f);
    execute format('revoke execute on function %s from public, anon', f);
  end loop;
end $$;
