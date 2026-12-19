-- 0300 — the Gemini keys are the system administrator's alone.
--
-- 0137 let whoever held ai.key_manage (system_admin and company_admin) or
-- user.manage register, choose, edit and retire the keys. The keys cost
-- money and reach every reading, so only the system administrator does it
-- now: every key function asks ai_keys_allowed(), which now asks
-- is_system_admin(). The screen is システム設定 → AI のキー.
--
-- The edge functions read the key with the service role through
-- ai_active_key / ai_active_key_for, which do not ask this and are unchanged.

create or replace function public.ai_keys_allowed()
returns boolean
language sql stable security definer set search_path = '' as $$
  select public.is_system_admin();
$$;

revoke all on function public.ai_keys_allowed() from public, anon;
grant execute on function public.ai_keys_allowed() to authenticated, service_role;
