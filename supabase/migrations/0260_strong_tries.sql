-- 0260: 強いAIは一度だけ — the 品番 and JANs the stronger model (AI設定's
-- model for documents) was asked about and did not find. The app asks it
-- at most twice for a row (its 品番, then its JAN); one it could not find
-- is not asked about again for 30 days, so time and tokens are not spent
-- on it over and over. Found ones need no record: they are in the
-- knowledge (product_knowledge, code_jan_lookups) already.

create table if not exists public.ai_strong_tries (
  kind text not null check (kind in ('code', 'jan')),
  key text not null,
  tried_at timestamptz not null default now(),
  tried_by uuid default auth.uid(),
  primary key (kind, key)
);

comment on table public.ai_strong_tries is
  '強いAI（書類用のモデル）で調べて見つからなかった品番（kind code, key は英数字だけの大文字）とJAN（kind jan）。30日間は強いAIで調べ直さない（0260）。';

alter table public.ai_strong_tries enable row level security;
revoke all on public.ai_strong_tries from anon, authenticated;

-- Of [p_keys], those the stronger model was asked about (and did not find)
-- in the last [p_days] days.
create or replace function public.ai_strong_tried(p_kind text, p_keys text[], p_days int default 30)
returns text[]
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not (public.pc_can_view() or public.has_permission('product.view')) then
    raise exception 'not permitted' using errcode = '42501';
  end if;
  return coalesce((
    select array_agg(t.key)
      from public.ai_strong_tries t
     where t.kind = p_kind
       and t.key = any (p_keys)
       and t.tried_at > now() - make_interval(days => greatest(coalesce(p_days, 30), 1))
  ), '{}'::text[]);
end;
$$;

-- [p_keys] kept as asked of the stronger model and not found (now).
create or replace function public.ai_strong_mark(p_kind text, p_keys text[])
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_n int;
begin
  if not (public.pc_can_view() or public.has_permission('product.view')) then
    raise exception 'not permitted' using errcode = '42501';
  end if;
  if p_kind not in ('code', 'jan') then
    raise exception 'kind must be code or jan' using errcode = '22023';
  end if;
  insert into public.ai_strong_tries (kind, key)
  select p_kind, k from unnest(p_keys) k where coalesce(k, '') <> ''
  on conflict (kind, key) do update set tried_at = now(), tried_by = auth.uid();
  get diagnostics v_n = row_count;
  return v_n;
end;
$$;

grant execute on function public.ai_strong_tried(text, text[], int) to authenticated, service_role;
grant execute on function public.ai_strong_mark(text, text[]) to authenticated, service_role;
revoke execute on function public.ai_strong_tried(text, text[], int) from public, anon;
revoke execute on function public.ai_strong_mark(text, text[]) from public, anon;
