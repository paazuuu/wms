-- 0322: パッキング担当エージェント — what it has learnt, one sentence each
-- (覚えたこと), instead of the rules rewritten whole: from what a person put
-- right (packing-ai, modes decide and learn) or told it. Seen once it is a
-- 候補; seen on two proposals it is used by itself; a person may take it up
-- at once, reword it, or put it aside. The rules (Markdown) stay what a
-- person writes. And how it does: how much of each proposal was left as it
-- was (packing_agent_stats).

create table if not exists public.packing_lessons (
  id bigint generated always as identity primary key,
  text text not null check (length(btrim(text)) between 4 and 300),
  -- candidate: seen once; active: told to the agent; off: put aside.
  status text not null default 'candidate' check (status in ('candidate', 'active', 'off')),
  -- change: from what a person put right; person: told by a person.
  origin text not null default 'change' check (origin in ('change', 'person')),
  -- The proposals it was seen on, and those where a person did otherwise.
  proposal_ids bigint[] not null default '{}',
  against_ids bigint[] not null default '{}',
  decided_at timestamptz,
  decided_by uuid,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_at timestamptz not null default now()
);
create index if not exists packing_lessons_status_idx on public.packing_lessons (status);
comment on table public.packing_lessons is 'パッキング担当エージェントが覚えたこと（0322）。';
alter table public.packing_lessons enable row level security;
revoke all on public.packing_lessons from public, anon, authenticated;

-- What the agent is told; p_all: the candidates and those put aside as well
-- (so that the same thing is not learnt twice).
create or replace function public.packing_lessons_active(p_all boolean default false)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', q.id, 'text', q.text, 'seen', q.seen) order by q.seen desc, q.id desc), '[]'::jsonb)
    from (select x.id, x.text, cardinality(x.proposal_ids) as seen
            from public.packing_lessons x
           where public.pc_can_view() and (x.status = 'active' or p_all)
           order by (x.status = 'active') desc, cardinality(x.proposal_ids) desc, x.id desc
           limit case when p_all then 120 else 40 end) q
$$;

create or replace function public.packing_lessons_list()
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', x.id, 'text', x.text, 'status', x.status, 'origin', x.origin,
           'seen', cardinality(x.proposal_ids), 'against', cardinality(x.against_ids),
           'created_at', x.created_at, 'by', public.user_display_name(x.created_by),
           'decided_at', x.decided_at, 'decided_by', public.user_display_name(x.decided_by))
         order by case x.status when 'candidate' then 0 when 'active' then 1 else 2 end, cardinality(x.proposal_ids) desc, x.id desc), '[]'::jsonb)
    from public.packing_lessons x
   where public.pc_can_view()
$$;

-- What was learnt from a proposal: {proposal_id, lessons: [{text, same_as,
-- against}]}. The same proposal counts once. How many were new.
create or replace function public.packing_lessons_learn(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_pid bigint := nullif(p->>'proposal_id', '')::bigint;
  x jsonb;
  v_text text;
  v_same bigint;
  v_new integer := 0;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_pid is null or not exists (select 1 from public.packing_proposals r where r.id = v_pid) then
    raise exception 'packing_proposal_not_found';
  end if;
  for x in select e from jsonb_array_elements(coalesce(p->'lessons', '[]'::jsonb)) e limit 8 loop
    v_text := left(btrim(coalesce(x->>'text', '')), 300);
    v_same := nullif(x->>'same_as', '')::bigint;
    if v_same is null then
      select l.id into v_same from public.packing_lessons l where btrim(l.text) = v_text limit 1;
    end if;
    if v_same is not null then
      update public.packing_lessons l
         set proposal_ids = case when v_pid = any(l.proposal_ids) then l.proposal_ids else l.proposal_ids || v_pid end,
             updated_at = now()
       where l.id = v_same;
    elsif length(v_text) >= 4 then
      insert into public.packing_lessons (text, proposal_ids) values (v_text, array[v_pid]);
      v_new := v_new + 1;
    end if;
    -- A person did otherwise.
    update public.packing_lessons l
       set against_ids = l.against_ids || v_pid, updated_at = now()
     where l.id = nullif(x->>'against', '')::bigint and l.id is distinct from v_same and not v_pid = any(l.against_ids);
  end loop;
  -- Seen on two proposals: used by itself. Gone against as often as seen
  -- (twice at least): a candidate again, for a person to say. Neither
  -- touches what a person decided.
  update public.packing_lessons l set status = 'active', updated_at = now()
   where l.status = 'candidate' and l.decided_at is null and cardinality(l.proposal_ids) >= 2
     and cardinality(l.proposal_ids) > cardinality(l.against_ids);
  update public.packing_lessons l set status = 'candidate', updated_at = now()
   where l.status = 'active' and l.decided_at is null and cardinality(l.against_ids) >= 2
     and cardinality(l.against_ids) >= cardinality(l.proposal_ids);
  return v_new;
end $$;

-- A person's: a new one ({text}: used at once), reworded or its state
-- changed ({id, text?, status?}).
create or replace function public.packing_lesson_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  v_text text := nullif(left(btrim(coalesce(p->>'text', '')), 300), '');
  v_status text := nullif(p->>'status', '');
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_status is not null and v_status not in ('candidate', 'active', 'off') then
    raise exception 'packing_lesson_status';
  end if;
  if (v_id is null and v_text is null) or length(v_text) < 4 then
    raise exception 'packing_lesson_empty';
  end if;
  if v_id is null then
    -- Said before: that one, taken up.
    select l.id into v_id from public.packing_lessons l where btrim(l.text) = v_text limit 1;
    if v_id is null then
      insert into public.packing_lessons (text, status, origin, decided_at, decided_by)
      values (v_text, coalesce(v_status, 'active'), 'person', now(), auth.uid())
      returning id into v_id;
      return v_id;
    end if;
    v_status := coalesce(v_status, 'active');
  end if;
  update public.packing_lessons l
     set text = coalesce(v_text, l.text), status = coalesce(v_status, l.status),
         decided_at = now(), decided_by = auth.uid(), updated_at = now()
   where l.id = v_id;
  if not found then
    raise exception 'packing_lesson_not_found';
  end if;
  return v_id;
end $$;

-- A proposal taken before, as the shipment went out in the end: what was
-- taken, the differences and the example made of it put right.
create or replace function public.packing_proposal_learnt(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.packing_proposals r
     set final = coalesce(p->'final', r.final), diff = coalesce(p->'diff', r.diff),
         review = case when jsonb_typeof(p->'review') = 'object' then p->'review' else r.review end
   where r.id = v_id and r.status = 'adopted';
  if not found then
    return false;
  end if;
  update public.packing_examples e
     set pallets = coalesce(p->'final'->'pallets', e.pallets), packing_lines = coalesce(p->'final'->'lines', e.packing_lines),
         note = '人が直して採用'
   where e.proposal_id = v_id and jsonb_array_length(coalesce(p->'final'->'lines', '[]'::jsonb)) > 0;
  return true;
end $$;

-- How the agent does: each proposal taken, how much of it was left as it
-- was (by pieces), the newest first; what it has to go by.
create or replace function public.packing_agent_stats()
returns jsonb language sql stable security definer set search_path = '' as $$
  select case when public.pc_can_view() then jsonb_build_object(
    'taken', coalesce((select jsonb_agg(jsonb_build_object('id', q.id, 'title', q.title, 'at', q.decided_at, 'kept', q.kept,
                                                           'moved', q.moved) order by q.decided_at desc)
                         from (select r.id, r.title, r.decided_at,
                                      -- Before 0322 not counted: all of it, when nothing was changed.
                                      coalesce((r.diff->>'kept')::numeric, case when r.final is null or r.diff->'changes' = '[]'::jsonb then 1 end) as kept,
                                      coalesce(jsonb_array_length(r.diff->'changes'), 0) as moved
                                 from public.packing_proposals r
                                where r.status = 'adopted' order by r.decided_at desc limit 20) q), '[]'::jsonb),
    'active', (select count(*) from public.packing_lessons x where x.status = 'active'),
    'candidates', (select count(*) from public.packing_lessons x where x.status = 'candidate'),
    'examples', (select count(*) from public.packing_examples e where not e.archived)) end
$$;

do $$
declare
  f text;
begin
  foreach f in array array['packing_lessons_active(boolean)', 'packing_lessons_list()', 'packing_lessons_learn(jsonb)',
                           'packing_lesson_save(jsonb)', 'packing_proposal_learnt(jsonb)', 'packing_agent_stats()'] loop
    execute format('revoke all on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end $$;
