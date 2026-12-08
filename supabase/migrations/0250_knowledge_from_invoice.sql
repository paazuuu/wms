-- インボイスの採用結果を商品ナレッジへ (0250): when an invoice proposal is
-- taken (0249), each product's English description, HS code and origin as
-- taken go into the product knowledge (0246) by its 品番 — so they are known
-- the next time, wherever the knowledge is asked (the invoice AI among
-- them). What a person set by hand in the knowledge is not overwritten.
--
-- The knowledge gets two fields, hs_code and origin; its sources say where
-- each came from ("invoice" for an invoice taken; "manual" for a person's).

alter table public.product_knowledge add column if not exists hs_code text;
alter table public.product_knowledge add column if not exists origin text;
alter table public.invoice_proposals add column if not exists knowledge_count integer;

-- The lines of an invoice taken, into the knowledge. p: {lines:
-- [{product_code, maker, jan_code, name, description_en, hs_code, origin}],
-- proposal_id}. {saved, kept_manual}: how many products were written, and
-- how many fields were left as a person had set them.
create or replace function public.knowledge_from_invoice(p jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_e jsonb;
  v_code text;
  v_key text;
  v_maker text;
  v_mkey text;
  v_jan text;
  v_name text;
  v_en text;
  v_hs text;
  v_org text;
  v_id bigint;
  v_src jsonb;
  v_verified boolean;
  v_cur_en text;
  v_cur_hs text;
  v_cur_org text;
  v_note text := 'インボイス提案#' || coalesce(p->>'proposal_id', '?') || 'の採用から';
  n integer := 0;
  kept integer := 0;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  for v_e in select value from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) limit 400 loop
    v_code := nullif(btrim(coalesce(v_e->>'product_code', '')), '');
    v_key := coalesce(public.pc_code_key(v_code), '');
    continue when length(v_key) < 3;
    v_en := nullif(btrim(coalesce(v_e->>'description_en', '')), '');
    v_hs := nullif(regexp_replace(coalesce(v_e->>'hs_code', ''), '[^0-9.]', '', 'g'), '');
    if v_hs is not null and length(replace(v_hs, '.', '')) not between 4 and 10 then
      v_hs := null;
    end if;
    v_org := nullif(upper(btrim(coalesce(v_e->>'origin', ''))), '');
    continue when v_en is null and v_hs is null and v_org is null;
    v_maker := nullif(btrim(coalesce(v_e->>'maker', '')), '');
    v_mkey := public.pc_maker_key(v_maker);
    v_jan := nullif(regexp_replace(coalesce(v_e->>'jan_code', ''), '[^0-9]', '', 'g'), '');
    if v_jan is not null and not public.jan_check_ok(v_jan) then
      v_jan := null;
    end if;
    v_name := nullif(btrim(coalesce(v_e->>'name', '')), '');
    v_id := null;
    select k.id, k.sources, k.verified, k.name_en, k.hs_code, k.origin into v_id, v_src, v_verified, v_cur_en, v_cur_hs, v_cur_org
      from public.product_knowledge k
     where k.code_key = v_key and (k.maker_key = v_mkey or k.maker_key = '' or v_mkey = '')
     order by k.archived, k.verified desc, (k.maker_key = v_mkey) desc, k.updated_at desc
     limit 1;
    if v_id is null then
      insert into public.product_knowledge (code, code_key, maker, maker_key, jan, name, name_en, hs_code, origin, source, sources, note,
                                            updated_by)
      values (v_code, v_key, v_maker, v_mkey, v_jan, v_name, v_en, v_hs, v_org, 'order',
              jsonb_strip_nulls(jsonb_build_object('name_en', case when v_en is not null then 'invoice' end,
                                                   'hs', case when v_hs is not null then 'invoice' end,
                                                   'origin', case when v_org is not null then 'invoice' end)),
              v_note, auth.uid())
      on conflict (code_key, maker_key) do nothing;
      n := n + 1;
      continue;
    end if;
    -- A person's value stays: set by hand (its source "manual"), or on a
    -- row a person put right before the fields had their own sources.
    if v_en is not null and (v_src->>'name_en' = 'manual' or (v_verified and v_src->>'name_en' is null and v_cur_en is not null))
       and v_en is distinct from v_cur_en then
      v_en := null;
      kept := kept + 1;
    end if;
    if v_hs is not null and v_src->>'hs' = 'manual' and v_hs is distinct from v_cur_hs then
      v_hs := null;
      kept := kept + 1;
    end if;
    if v_org is not null and v_src->>'origin' = 'manual' and v_org is distinct from v_cur_org then
      v_org := null;
      kept := kept + 1;
    end if;
    update public.product_knowledge k
       set name_en = coalesce(v_en, k.name_en),
           hs_code = coalesce(v_hs, k.hs_code),
           origin = coalesce(v_org, k.origin),
           jan = coalesce(k.jan, v_jan),
           name = coalesce(k.name, v_name),
           sources = k.sources || jsonb_strip_nulls(jsonb_build_object(
             'name_en', case when v_en is not null and coalesce(k.sources->>'name_en', '') <> 'manual' then 'invoice' end,
             'hs', case when v_hs is not null and coalesce(k.sources->>'hs', '') <> 'manual' then 'invoice' end,
             'origin', case when v_org is not null and coalesce(k.sources->>'origin', '') <> 'manual' then 'invoice' end)),
           updated_at = now(),
           updated_by = auth.uid()
     where k.id = v_id;
    n := n + 1;
  end loop;
  return jsonb_build_object('saved', n, 'kept_manual', kept);
end;
$$;
grant execute on function public.knowledge_from_invoice(jsonb) to authenticated, service_role;
revoke execute on function public.knowledge_from_invoice(jsonb) from public, anon;

-- An invoice taken: its lines into the knowledge as well.
do $$
declare
  v_def text := pg_get_functiondef('public.invoice_proposal_save(jsonb)'::regprocedure);
  v_new text;
begin
  v_new := replace(v_def,
    $a$        'invoice_lines', coalesce(v_final->'lines', '[]'::jsonb)));
$a$,
    $b$        'invoice_lines', coalesce(v_final->'lines', '[]'::jsonb)));
      -- Each product's English description, HS code and origin as taken,
      -- into the product knowledge (0250).
      update public.invoice_proposals
         set knowledge_count = (public.knowledge_from_invoice(jsonb_build_object(
               'lines', coalesce(v_final->'lines', '[]'::jsonb), 'proposal_id', r.id))->>'saved')::integer
       where id = r.id;
$b$);
  if v_new = v_def then
    raise exception 'invoice_proposal_save: no change';
  end if;
  execute v_new;
end $$;

-- The knowledge's HS code and origin, wherever it is asked.
do $$
declare
  v_def text := pg_get_functiondef('public.knowledge_lookup(jsonb)'::regprocedure);
  v_new text;
begin
  v_new := replace(v_def, $a$'source_url', k.source_url));$a$,
                          $b$'source_url', k.source_url, 'hs_code', k.hs_code, 'origin', k.origin));$b$);
  if v_new = v_def then
    raise exception 'knowledge_lookup: no change';
  end if;
  execute v_new;
end $$;

-- A person's entry sets the HS code and origin too (when given), and each
-- field a person filled is marked theirs, so an invoice does not overwrite it.
do $$
declare
  v_def text := pg_get_functiondef('public.knowledge_set(jsonb)'::regprocedure);
  v_new text;
begin
  v_new := replace(v_def,
    $a$         name_en = nullif(btrim(coalesce(p->>'name_en', '')), ''),
$a$,
    $b$         name_en = nullif(btrim(coalesce(p->>'name_en', '')), ''),
         hs_code = case when p ? 'hs_code' then nullif(btrim(coalesce(p->>'hs_code', '')), '') else hs_code end,
         origin = case when p ? 'origin' then nullif(upper(btrim(coalesce(p->>'origin', ''))), '') else origin end,
$b$);
  v_new := replace(v_new,
    $a$sources = '{"jan": "manual", "name": "manual", "weight": "manual", "size": "manual"}'::jsonb,$a$,
    $b$sources = sources || '{"jan": "manual", "name": "manual", "weight": "manual", "size": "manual"}'::jsonb
                   || jsonb_strip_nulls(jsonb_build_object(
                        'name_en', case when nullif(btrim(coalesce(p->>'name_en', '')), '') is not null then 'manual' end,
                        'hs', case when nullif(btrim(coalesce(p->>'hs_code', '')), '') is not null then 'manual' end,
                        'origin', case when nullif(btrim(coalesce(p->>'origin', '')), '') is not null then 'manual' end)),$b$);
  if v_new = v_def or position('hs_code = case' in v_new) = 0 or position('sources = sources ||' in v_new) = 0 then
    raise exception 'knowledge_set: no change';
  end if;
  execute v_new;
end $$;
