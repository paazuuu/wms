-- 0307: a Claude (Anthropic) API key, for trying Claude where Gemini fails.
-- Packing AI tries Gemini first; when Gemini gives nothing usable it tries
-- Claude (an experiment: which one packs well). Claude keys live in their
-- own small table, so the Gemini keys (active, spec, spare) are untouched:
-- kept in the vault, only the last 4 characters shown, managed by the same
-- people (ai.key_manage / user.manage), read only by the server functions.

create table if not exists public.ai_claude_keys (
  id bigint generated always as identity primary key,
  label text not null,
  key_hint text not null,
  vault_secret_id uuid,
  model text,
  note text,
  status text not null default 'active' check (status in ('active', 'retired')),
  last_used_at timestamptz,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);

alter table public.ai_claude_keys enable row level security;
revoke all on public.ai_claude_keys from public, anon, authenticated;

-- Register a Claude key (stored in the vault). → its id.
create or replace function public.ai_claude_key_add(p_label text, p_key text, p_model text default null, p_note text default null)
returns bigint
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_key text := btrim(coalesce(p_key, ''));
  v_label text := nullif(btrim(coalesce(p_label, '')), '');
  v_id bigint;
  v_sec uuid;
begin
  if not public.ai_keys_allowed() then
    raise exception 'not permitted: ai.key_manage required';
  end if;
  if v_label is null then
    raise exception 'a name for the key is required';
  end if;
  if length(v_key) < 20 or v_key ~ '\s' then
    raise exception 'this does not look like an API key';
  end if;
  insert into public.ai_claude_keys (label, key_hint, model, note)
  values (v_label, '…' || right(v_key, 4), nullif(btrim(coalesce(p_model, '')), ''),
          nullif(btrim(coalesce(p_note, '')), ''))
  returning id into v_id;
  v_sec := vault.create_secret(v_key, 'ai_claude_key_' || v_id, 'Claude API key: ' || v_label);
  update public.ai_claude_keys set vault_secret_id = v_sec where id = v_id;
  perform public.log_audit('ai.claude_key_added', 'ai_claude_key', v_id::text, null,
    jsonb_build_object('label', v_label, 'key_hint', '…' || right(v_key, 4)));
  return v_id;
end;
$function$;

-- No longer used (the vault secret is kept; the key is never read again).
create or replace function public.ai_claude_key_retire(p_id bigint)
returns boolean
language plpgsql
security definer
set search_path to ''
as $function$
begin
  if not public.ai_keys_allowed() then
    raise exception 'not permitted: ai.key_manage required';
  end if;
  update public.ai_claude_keys set status = 'retired' where id = p_id and status = 'active';
  if not found then
    raise exception 'key % not found', p_id;
  end if;
  perform public.log_audit('ai.claude_key_retired', 'ai_claude_key', p_id::text, null, '{}'::jsonb);
  return true;
end;
$function$;

-- For the server functions only: the newest Claude key in use.
-- {key_id, key, model, label} or null.
create or replace function public.ai_claude_key()
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_row public.ai_claude_keys;
  v_key text;
begin
  select * into v_row from public.ai_claude_keys
   where status = 'active' and vault_secret_id is not null
   order by created_at desc, id desc limit 1;
  if v_row.id is null then
    return null;
  end if;
  select decrypted_secret into v_key from vault.decrypted_secrets where id = v_row.vault_secret_id;
  if nullif(v_key, '') is null then
    return null;
  end if;
  update public.ai_claude_keys set last_used_at = now() where id = v_row.id;
  return jsonb_build_object('key_id', v_row.id, 'key', v_key, 'model', v_row.model, 'label', v_row.label);
end;
$function$;

-- What AI設定 shows: the Gemini keys as before, and the Claude keys (never
-- the key) with how Claude's calls went in the last 24 hours.
create or replace function public.ai_keys_list()
returns jsonb
language plpgsql
stable security definer
set search_path to ''
as $function$
begin
  if not public.ai_keys_allowed() then
    raise exception 'not permitted: ai.key_manage required';
  end if;
  return jsonb_build_object(
    'keys', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', k.id, 'provider', k.provider, 'purpose', k.purpose, 'label', k.label, 'key_hint', k.key_hint,
               'tier', k.tier, 'model', k.model, 'is_active', k.is_active, 'spec_active', k.spec_active, 'is_fallback', k.is_fallback, 'tripped', public.ai_key_tripped(k.id),
               'note', k.note, 'last_used_at', k.last_used_at, 'last_ok', k.last_ok,
               'last_error_kind', k.last_error_kind, 'created_at', k.created_at,
               'created_by_name', (select coalesce(u.name, u.email) from public.app_users u where u.id = k.created_by),
               'calls_24h', (select count(*) from public.ai_calls c
                              where c.key_id = k.id and c.called_at > now() - interval '24 hours'),
               'failed_24h', (select count(*) from public.ai_calls c
                               where c.key_id = k.id and not c.ok and c.called_at > now() - interval '24 hours'),
               'lookups_24h', (select count(*) from public.ai_calls c
                                where c.key_id = k.id and c.task = 'spec_lookup'
                                  and c.called_at > now() - interval '24 hours'))
             order by k.is_active desc, k.spec_active desc, k.created_at desc)
        from public.ai_api_keys k
       where k.status = 'active'), '[]'::jsonb),
    'using_server_key', not exists (select 1 from public.ai_api_keys where is_active and status = 'active'),
    'spec_uses_general', not exists (select 1 from public.ai_api_keys where spec_active and status = 'active'),
    'claude_keys', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', k.id, 'label', k.label, 'key_hint', k.key_hint, 'model', k.model, 'note', k.note,
               'last_used_at', k.last_used_at, 'created_at', k.created_at,
               'created_by_name', (select coalesce(u.name, u.email) from public.app_users u where u.id = k.created_by))
             order by k.created_at desc, k.id desc)
        from public.ai_claude_keys k
       where k.status = 'active'), '[]'::jsonb),
    'claude_calls_24h', (select count(*) from public.ai_calls c
                          where c.model like 'claude%' and c.called_at > now() - interval '24 hours'),
    'claude_failed_24h', (select count(*) from public.ai_calls c
                           where c.model like 'claude%' and not c.ok and c.called_at > now() - interval '24 hours'));
end;
$function$;

revoke all on function public.ai_claude_key_add(text, text, text, text) from public, anon;
revoke all on function public.ai_claude_key_retire(bigint) from public, anon;
revoke all on function public.ai_claude_key() from public, anon, authenticated;
grant execute on function public.ai_claude_key_add(text, text, text, text) to authenticated;
grant execute on function public.ai_claude_key_retire(bigint) to authenticated;
grant execute on function public.ai_claude_key() to service_role;
