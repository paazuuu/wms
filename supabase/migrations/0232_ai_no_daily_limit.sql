-- AI設定 (0232): no daily limit of our own any more, as asked — what the AI
-- may spend is set in Google's billing for the Gemini API. Both limits are
-- emptied (empty: no limit, as 0151 reads it) and stay empty by default.
-- The calls are still counted, to show today's use.
alter table public.ai_settings alter column daily_limit set default null;
alter table public.ai_settings alter column daily_document_limit set default null;
update public.ai_settings
   set daily_limit = null, daily_document_limit = null, updated_at = now()
 where daily_limit is not null or daily_document_limit is not null;
