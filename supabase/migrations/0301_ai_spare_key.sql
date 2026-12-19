-- 0301 — the spare key: when the key in use is refused (not valid, auth
-- error) or limited (spending cap, quota, rate limit), the AI goes on with
-- the spare key instead.
--
-- * `is_fallback` marks the spare (one at a time). The system administrator
--   chooses it on the settings screen (ai_key_spare); the key that ends in
--   …mivA (id 5) is the spare to begin with, as asked.
-- * ai_key_tripped(id): the key's last call, in the last 10 minutes, was
--   refused or limited. For those 10 minutes ai_active_key /
--   ai_active_key_for hand out the spare instead (unless the spare is
--   tripped too); then the chosen key is tried again.
-- * ai_fallback_key(except): for the edge functions (service role) — the
--   spare, so a call refused with the chosen key is made again at once with
--   the spare. Null when the spare is the key that failed, or there is none.
-- * A connection test names one key (p_id) and is never given the spare.

alter table public.ai_api_keys
  add column if not exists is_fallback boolean not null default false;
create unique index if not exists ai_api_keys_one_fallback
  on public.ai_api_keys (provider) where is_fallback;

create or replace function public.ai_key_tripped(p_id bigint)
returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce((select k.last_ok = false and k.last_error_kind in ('auth', 'quota')
                          and k.last_used_at > now() - interval '10 minutes'
                     from public.ai_api_keys k where k.id = p_id), false);
$$;

create or replace function public.ai_fallback_key(p_except bigint default null)
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_row public.ai_api_keys;
  v_key text;
begin
  select * into v_row from public.ai_api_keys
   where status = 'active' and is_fallback and id is distinct from p_except
   limit 1;
  if v_row.id is null or v_row.vault_secret_id is null then
    return null;
  end if;
  select decrypted_secret into v_key from vault.decrypted_secrets where id = v_row.vault_secret_id;
  if nullif(v_key, '') is null then
    return null;
  end if;
  return jsonb_build_object('key_id', v_row.id, 'key', v_key, 'model', v_row.model, 'tier', v_row.tier,
                            'label', v_row.label, 'spare', true);
end;
$$;

-- Choose the spare; null: no spare.
create or replace function public.ai_key_spare(p_id bigint)
returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  v_label text;
begin
  if not public.ai_keys_allowed() then
    raise exception 'not permitted: ai.key_manage required';
  end if;
  if p_id is not null then
    select label into v_label from public.ai_api_keys where id = p_id and status = 'active';
    if v_label is null then
      raise exception 'key % not found', p_id;
    end if;
  end if;
  update public.ai_api_keys set is_fallback = false, updated_at = now()
   where is_fallback and id is distinct from p_id;
  if p_id is not null then
    update public.ai_api_keys set is_fallback = true, updated_at = now() where id = p_id;
  end if;
  perform public.log_audit('ai.key_spare', 'ai_api_key', coalesce(p_id::text, 'none'), null,
    jsonb_build_object('label', v_label));
  return true;
end;
$$;

-- The key in use hands over to the spare while it is tripped.
do $$
declare
  v_fn text;
  v_old_decl constant text := E'  v_key text;\n';
  v_new_decl constant text := E'  v_key text;\n  v_spare public.ai_api_keys;\n';
  v_anchor constant text := E'  if v_row.id is null or v_row.vault_secret_id is null then';
  v_swap constant text := E'  -- 0301: the chosen key was refused or limited a moment ago: the spare.\n'
    || E'  if p_id is null and v_row.id is not null and public.ai_key_tripped(v_row.id) then\n'
    || E'    select * into v_spare from public.ai_api_keys\n'
    || E'     where status = ''active'' and is_fallback and id <> v_row.id limit 1;\n'
    || E'    if v_spare.id is not null and not public.ai_key_tripped(v_spare.id) then\n'
    || E'      v_row := v_spare;\n'
    || E'    end if;\n'
    || E'  end if;\n';
  v_sig text;
begin
  foreach v_sig in array array['public.ai_active_key(bigint)', 'public.ai_active_key_for(text,bigint)'] loop
    v_fn := pg_get_functiondef(v_sig::regprocedure);
    if position('0301:' in v_fn) > 0 then
      continue;
    end if;
    if (length(v_fn) - length(replace(v_fn, v_old_decl, ''))) / length(v_old_decl) <> 1 then
      raise exception '% declare not found exactly once', v_sig;
    end if;
    if (length(v_fn) - length(replace(v_fn, v_anchor, ''))) / length(v_anchor) <> 1 then
      raise exception '% anchor not found exactly once', v_sig;
    end if;
    v_fn := replace(v_fn, v_old_decl, v_new_decl);
    v_fn := replace(v_fn, v_anchor, v_swap || v_anchor);
    execute v_fn;
  end loop;
end $$;

-- The screen: which key is the spare, and which is resting after a refusal.
do $$
declare
  v_fn text := pg_get_functiondef('public.ai_keys_list()'::regprocedure);
  v_old constant text := $q$'spec_active', k.spec_active,$q$;
  v_new constant text := $q$'spec_active', k.spec_active, 'is_fallback', k.is_fallback, 'tripped', public.ai_key_tripped(k.id),$q$;
begin
  if position('is_fallback' in v_fn) = 0 then
    if (length(v_fn) - length(replace(v_fn, v_old, ''))) / length(v_old) <> 1 then
      raise exception 'ai_keys_list: anchor not found exactly once';
    end if;
    execute replace(v_fn, v_old, v_new);
  end if;
end $$;

-- The key that ends in …mivA is the spare, as asked.
update public.ai_api_keys set is_fallback = true, updated_at = now()
 where id = 5 and status = 'active' and key_hint = '…mivA'
   and not exists (select 1 from public.ai_api_keys where is_fallback);

revoke all on function public.ai_key_tripped(bigint) from public, anon;
revoke all on function public.ai_fallback_key(bigint) from public, anon, authenticated;
revoke all on function public.ai_key_spare(bigint) from public, anon;
grant execute on function public.ai_key_tripped(bigint) to authenticated, service_role;
grant execute on function public.ai_fallback_key(bigint) to service_role;
grant execute on function public.ai_key_spare(bigint) to authenticated, service_role;
