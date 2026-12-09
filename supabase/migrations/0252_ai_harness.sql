-- harness² の方法 (0252): the AI's way of working made better in two loops,
-- after "Harness²: Recursive Agent Harnessing for an Open World" (Google
-- Research, Apache-2.0) — its method, not its code.
--
--  * In one task (Propose–Probe–Compose): the result of the current harness
--    is checked by rules a machine can apply (no answer key); when a check
--    fails, the AI proposes two edits of the harness — how to work (INV)
--    and what a practitioner knows (DOM) —, each is tried on the same task,
--    and the result with the fewest problems is kept (the unchanged harness
--    wins a tie: keeping it is a valid answer).
--  * Across tasks: the harness (Markdown, in versions) is the "improvement
--    harness"; an edit that won is written into it only when a person takes
--    the result (adopted), so what is learnt is what people stood behind.
--
-- Kinds: order_read (reading 発注・回答 files; its harness here), packing
-- (the packing AI; its harness is packing_rules, 0248).

create table if not exists public.ai_harnesses (
  id bigint generated always as identity primary key,
  kind text not null,
  version integer not null,
  body_md text not null,
  note text,
  run_id bigint,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  unique (kind, version)
);
alter table public.ai_harnesses enable row level security;

insert into public.ai_harnesses (kind, version, body_md, note)
values ('order_read', 1, $md$# 発注ファイル読み取りの決まり（改善ハーネス）

AI が発注希望・回答・正式発注・請求書・納品書を読むときに従う決まりです。
読み取りの結果が機械のチェックに通らなかったとき、AI が手順（INV）と業務の知識（DOM）の直しを試し、
良くなった直しは、人がその読み取りを使って保存したときにここへ書き足されます。

## 手順（INV）
- まず表の見出しの行を見つけ、どの列が品番・JAN・品名・メーカー・数量かを決めてから、1行ずつ読む。
- 明細は1行も漏らさない。表の途中の空行や区切りの行の後も、最後の行まで読む。
- 合計・小計・消費税・送料・振込先・備考だけの行は明細に入れない。
- 数量の欄が空の行は、空のまま（推測しない）。

## 業務の知識（DOM）
- JAN は 8 桁か 13 桁の数字（45・49 で始まることが多い）。品番は英字・数字・ハイフンの組み合わせ。
- ファイル名の先頭の 8 桁は日付（例 20261127）。日付の後の名前は仕入先のことが多い。

## 検証で分かったこと（ファイルの事実）
（まだありません）
$md$, '最初の版')
on conflict (kind, version) do nothing;

create table if not exists public.ai_harness_runs (
  id bigint generated always as identity primary key,
  kind text not null,
  subject text,
  subject_id bigint,
  harness_version integer,
  -- [{label: base | inv | dom, score, checks: [{id, ok, severity, message}], keep_base, harness_md?, rationale?}]
  candidates jsonb not null default '[]'::jsonb,
  chosen text not null default 'base',
  base_score integer,
  best_score integer,
  adopted boolean not null default false,
  adopted_at timestamptz,
  new_version integer,
  corrections integer,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
alter table public.ai_harness_runs enable row level security;
create index if not exists ai_harness_runs_subject on public.ai_harness_runs (kind, subject_id);

create or replace function public.ai_harness_current(p_kind text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select case when p_kind = 'packing'
              then public.packing_rules_current()
              else (select jsonb_build_object('version', h.version, 'body_md', h.body_md, 'note', h.note, 'created_at', h.created_at,
                                              'by', public.user_display_name(h.created_by))
                      from public.ai_harnesses h
                     where h.kind = p_kind and public.pc_can_view()
                     order by h.version desc limit 1) end
$$;

create or replace function public.ai_harness_list(p_kind text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select case when p_kind = 'packing'
              then public.packing_rules_list()
              else coalesce((select jsonb_agg(jsonb_build_object('version', h.version, 'note', h.note, 'body_md', h.body_md,
                                                                 'created_at', h.created_at, 'by', public.user_display_name(h.created_by))
                                              order by h.version desc)
                               from public.ai_harnesses h where h.kind = p_kind and public.pc_can_view()), '[]'::jsonb) end
$$;

-- A new version of a harness (a person's edit, or an edit that won and was
-- adopted). p: {kind, body_md, note, run_id}. Its version.
create or replace function public.ai_harness_save(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_kind text := coalesce(nullif(p->>'kind', ''), 'order_read');
  v integer;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if length(btrim(coalesce(p->>'body_md', ''))) < 10 then
    raise exception 'ai_harness_empty';
  end if;
  if v_kind = 'packing' then
    return public.packing_rules_save(jsonb_build_object('body_md', p->>'body_md', 'note', p->>'note'));
  end if;
  select coalesce(max(version), 0) + 1 into v from public.ai_harnesses where kind = v_kind;
  insert into public.ai_harnesses (kind, version, body_md, note, run_id)
  values (v_kind, v, p->>'body_md', nullif(btrim(coalesce(p->>'note', '')), ''), nullif(p->>'run_id', '')::bigint);
  return v;
end;
$$;

-- A run kept: what was tried and what was chosen. Its id.
create or replace function public.ai_harness_run_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  insert into public.ai_harness_runs (kind, subject, subject_id, harness_version, candidates, chosen, base_score, best_score)
  values (coalesce(nullif(p->>'kind', ''), 'order_read'), left(p->>'subject', 300), nullif(p->>'subject_id', '')::bigint,
          nullif(p->>'harness_version', '')::integer, coalesce(p->'candidates', '[]'::jsonb), coalesce(nullif(p->>'chosen', ''), 'base'),
          nullif(p->>'base_score', '')::integer, nullif(p->>'best_score', '')::integer)
  returning id into v_id;
  return v_id;
end;
$$;

-- What a run is for, once known (the packing proposal it made).
create or replace function public.ai_harness_run_link(p_id bigint, p_subject_id bigint)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  update public.ai_harness_runs set subject_id = p_subject_id where id = p_id and subject_id is null;
  return found;
end;
$$;

-- A person took the result of a run (saved the order read, adopted the
-- packing proposal): the run is marked adopted, and when an edit of the
-- harness won it, the edit becomes the harness's next version. p: {run_id,
-- corrections} (how many lines the person changed before taking it).
-- {adopted, version}.
create or replace function public.ai_harness_adopt(p jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  r public.ai_harness_runs;
  v_md text;
  v integer;
begin
  if not (public.pc_can_edit() or public.pc_can_ship() or public.pc_can_receive()) then
    raise exception 'not permitted';
  end if;
  select * into r from public.ai_harness_runs where id = nullif(p->>'run_id', '')::bigint;
  if r.id is null or r.adopted then
    return jsonb_build_object('adopted', false, 'version', null);
  end if;
  if r.chosen <> 'base' then
    select c->>'harness_md' into v_md from jsonb_array_elements(r.candidates) c where c->>'label' = r.chosen limit 1;
  end if;
  if v_md is not null and length(btrim(v_md)) >= 10 then
    if r.kind = 'packing' then
      v := public.packing_rules_save(jsonb_build_object('body_md', v_md,
             'note', format('harness² %s：%s', upper(r.chosen), coalesce(r.subject, '')), 'proposal_id', r.subject_id));
    else
      select coalesce(max(version), 0) + 1 into v from public.ai_harnesses where kind = r.kind;
      insert into public.ai_harnesses (kind, version, body_md, note, run_id)
      values (r.kind, v, v_md, format('harness² %s：%s', upper(r.chosen), coalesce(r.subject, '')), r.id);
    end if;
  end if;
  update public.ai_harness_runs
     set adopted = true, adopted_at = now(), new_version = v, corrections = nullif(p->>'corrections', '')::integer
   where id = r.id;
  return jsonb_build_object('adopted', true, 'version', v);
end;
$$;

create or replace function public.ai_harness_runs_list(p jsonb default '{}'::jsonb)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', r.id, 'kind', r.kind, 'subject', r.subject, 'subject_id', r.subject_id, 'harness_version', r.harness_version,
           'chosen', r.chosen, 'base_score', r.base_score, 'best_score', r.best_score, 'adopted', r.adopted,
           'new_version', r.new_version, 'corrections', r.corrections, 'created_at', r.created_at,
           'candidates', (select jsonb_agg(c - 'harness_md') from jsonb_array_elements(r.candidates) c),
           'by', public.user_display_name(r.created_by))
         order by r.created_at desc, r.id desc), '[]'::jsonb)
    from (select * from public.ai_harness_runs r
           where public.pc_can_view() and (nullif(p->>'kind', '') is null or r.kind = p->>'kind')
           order by r.created_at desc limit least(greatest(coalesce((p->>'limit')::integer, 50), 1), 200)) r
$$;

grant execute on function public.ai_harness_current(text), public.ai_harness_list(text), public.ai_harness_save(jsonb),
  public.ai_harness_run_save(jsonb), public.ai_harness_run_link(bigint, bigint), public.ai_harness_adopt(jsonb),
  public.ai_harness_runs_list(jsonb) to authenticated, service_role;
revoke execute on function public.ai_harness_current(text), public.ai_harness_list(text), public.ai_harness_save(jsonb),
  public.ai_harness_run_save(jsonb), public.ai_harness_run_link(bigint, bigint), public.ai_harness_adopt(jsonb),
  public.ai_harness_runs_list(jsonb) from public, anon;
