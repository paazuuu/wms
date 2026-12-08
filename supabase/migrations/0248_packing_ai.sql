-- パッキングのAI提案 (0248): past orders kept with the packing list that was
-- made for them (examples), the AI's proposal of a packing list for a new
-- order — from the examples most like it, the rules learned so far (a
-- Markdown document, kept in versions) and what the knowledge knows of each
-- product's weight and size — and what a person decided: the proposal taken
-- as it is, taken as changed (the file they made), or not taken. When it was
-- changed, the differences are weighed by the AI and the rules rewritten as
-- a new version; every packing taken becomes an example for the next.
--
-- Files (the order sheets and packing lists) are kept in the bucket
-- knowledge-files: ex/<…> for examples, pp/<…> for proposals.

insert into storage.buckets (id, name, public, file_size_limit)
values ('knowledge-files', 'knowledge-files', false, 104857600)
on conflict (id) do nothing;

create or replace function public.packing_ai_can_edit()
returns boolean language sql stable security definer set search_path = '' as $$
  select public.pc_can_edit() or public.pc_can_ship()
$$;
grant execute on function public.packing_ai_can_edit() to authenticated, service_role;
revoke execute on function public.packing_ai_can_edit() from public, anon;

do $$
begin
  if not exists (select 1 from pg_policies where schemaname = 'storage' and policyname = 'knowledge-files: keepers upload') then
    create policy "knowledge-files: keepers upload" on storage.objects
      for insert to authenticated
      with check (bucket_id = 'knowledge-files' and public.packing_ai_can_edit());
  end if;
  if not exists (select 1 from pg_policies where schemaname = 'storage' and policyname = 'knowledge-files: viewers read') then
    create policy "knowledge-files: viewers read" on storage.objects
      for select to authenticated
      using (bucket_id = 'knowledge-files' and public.pc_can_view());
  end if;
end $$;

create table if not exists public.packing_examples (
  id bigint generated always as identity primary key,
  title text not null,
  note text,
  source text not null default 'upload' check (source in ('upload', 'adopted')),
  order_file_name text,
  order_path text,
  packing_file_name text,
  packing_path text,
  -- [{line_no, product_code, jan_code, name, maker, qty}]
  order_lines jsonb not null default '[]'::jsonb,
  -- [{no, size, weight_kg}]
  pallets jsonb not null default '[]'::jsonb,
  -- [{pallet_no, product_code, jan_code, name, maker, qty, note}]
  packing_lines jsonb not null default '[]'::jsonb,
  code_keys text[] not null default '{}',
  maker_keys text[] not null default '{}',
  proposal_id bigint,
  archived boolean not null default false,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
alter table public.packing_examples enable row level security;

create table if not exists public.packing_rules (
  id bigint generated always as identity primary key,
  version integer not null unique,
  body_md text not null,
  note text,
  proposal_id bigint,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
alter table public.packing_rules enable row level security;

insert into public.packing_rules (version, body_md, note)
values (1, $md$# パッキングの決まり（AI提案用）

この文書は、発注からパッキングリストを作るときの当社のやり方をまとめたものです。
AIはこれを守って提案し、人が直した結果から学んだことをここに書き足します。

## 基本
- 同じ品番は、できるだけ同じパレットにまとめる。
- 重いもの・大きいものを下（先のパレット）に、軽いもの・壊れやすいものを後にする。
- 1パレットの重さ・高さが分からないときは、無理に詰めず、パレットを分けてよい。
- 識別コード（HL・BL など）が違う商品は、パレットを分ける。

## 人が直した結果から学んだこと
（まだありません）
$md$, '最初の版')
on conflict (version) do nothing;

create table if not exists public.packing_proposals (
  id bigint generated always as identity primary key,
  title text not null,
  order_id bigint,
  order_file_name text,
  order_path text,
  -- [{line_no, product_code, jan_code, name, maker, qty, weight_g, size}]
  input_lines jsonb not null default '[]'::jsonb,
  constraints text,
  -- {pallets: [{no, size, est_weight_kg, lines: [{line_no, product_code, jan_code, name, qty, reason}]}], warnings: []}
  proposal jsonb not null default '{}'::jsonb,
  rationale text,
  example_ids bigint[] not null default '{}',
  rules_version integer,
  status text not null default 'proposed' check (status in ('proposed', 'adopted', 'rejected')),
  -- the packing taken: {pallets, lines} as the final file (or the proposal) gave it
  final jsonb,
  final_file_name text,
  final_path text,
  -- the differences between the proposal and what was taken
  diff jsonb,
  -- the AI's weighing of them: {summary, lessons: []}
  review jsonb,
  new_rules_version integer,
  decided_at timestamptz,
  decided_by uuid,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
alter table public.packing_proposals enable row level security;

-- An example kept (a past order with its packing list). p: {id?, title,
-- note, source, order_file_name, order_path, packing_file_name,
-- packing_path, order_lines, pallets, packing_lines, proposal_id}. Its id.
create or replace function public.packing_example_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  v_lines jsonb := coalesce(p->'order_lines', '[]'::jsonb) || coalesce(p->'packing_lines', '[]'::jsonb);
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if nullif(btrim(coalesce(p->>'title', '')), '') is null then
    raise exception 'packing_title_required';
  end if;
  if v_id is null then
    insert into public.packing_examples (title) values (btrim(p->>'title')) returning id into v_id;
  end if;
  update public.packing_examples
     set title = btrim(p->>'title'),
         note = nullif(btrim(coalesce(p->>'note', '')), ''),
         source = coalesce(nullif(p->>'source', ''), source),
         order_file_name = coalesce(nullif(p->>'order_file_name', ''), order_file_name),
         order_path = coalesce(nullif(p->>'order_path', ''), order_path),
         packing_file_name = coalesce(nullif(p->>'packing_file_name', ''), packing_file_name),
         packing_path = coalesce(nullif(p->>'packing_path', ''), packing_path),
         order_lines = coalesce(p->'order_lines', order_lines),
         pallets = coalesce(p->'pallets', pallets),
         packing_lines = coalesce(p->'packing_lines', packing_lines),
         proposal_id = coalesce(nullif(p->>'proposal_id', '')::bigint, proposal_id),
         code_keys = coalesce((select array_agg(distinct public.pc_code_key(e->>'product_code'))
                                 from jsonb_array_elements(v_lines) e
                                where length(public.pc_code_key(e->>'product_code')) >= 3), '{}'),
         maker_keys = coalesce((select array_agg(distinct public.pc_maker_key(e->>'maker'))
                                  from jsonb_array_elements(v_lines) e
                                 where public.pc_maker_key(e->>'maker') <> ''), '{}')
   where id = v_id;
  return v_id;
end;
$$;

create or replace function public.packing_examples_list(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_q text := nullif(btrim(upper(normalize(coalesce(p->>'q', ''), NFKC))), '');
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'id', e.id, 'title', e.title, 'note', e.note, 'source', e.source,
             'order_file_name', e.order_file_name, 'order_path', e.order_path,
             'packing_file_name', e.packing_file_name, 'packing_path', e.packing_path,
             'order_count', jsonb_array_length(e.order_lines), 'packing_count', jsonb_array_length(e.packing_lines),
             'pallet_count', greatest(jsonb_array_length(e.pallets),
                                      (select count(distinct x->>'pallet_no') from jsonb_array_elements(e.packing_lines) x)),
             'proposal_id', e.proposal_id, 'created_at', e.created_at,
             'by', public.user_display_name(e.created_by))
           order by e.created_at desc, e.id desc)
      from public.packing_examples e
     where not e.archived
       and (v_q is null or upper(normalize(concat_ws(' ', e.title, e.note, e.order_file_name, e.packing_file_name,
                                                      array_to_string(e.code_keys, ' ')), NFKC)) like '%' || v_q || '%')), '[]'::jsonb);
end;
$$;

create or replace function public.packing_example_get(p_id bigint)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return (select to_jsonb(e) || jsonb_build_object('by', public.user_display_name(e.created_by))
            from public.packing_examples e where e.id = p_id);
end;
$$;

create or replace function public.packing_example_archive(p_id bigint)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.packing_examples set archived = true where id = p_id;
  return found;
end;
$$;

-- The examples most like an order: sharing the most 品番, then makers, the
-- newest first. p: {codes: [], makers: [], limit}.
create or replace function public.packing_examples_for(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_codes text[] := coalesce((select array_agg(distinct public.pc_code_key(c)) from jsonb_array_elements_text(coalesce(p->'codes', '[]'::jsonb)) c), '{}');
  v_makers text[] := coalesce((select array_agg(distinct public.pc_maker_key(m)) from jsonb_array_elements_text(coalesce(p->'makers', '[]'::jsonb)) m), '{}');
  v_limit integer := least(greatest(coalesce((p->>'limit')::integer, 4), 1), 10);
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by (x->>'score')::int desc, (x->>'id')::bigint desc)
      from (select jsonb_build_object('id', e.id, 'title', e.title, 'note', e.note, 'source', e.source,
                                      'order_lines', e.order_lines, 'pallets', e.pallets, 'packing_lines', e.packing_lines,
                                      'score', cardinality(array(select unnest(e.code_keys) intersect select unnest(v_codes))) * 10
                                               + cardinality(array(select unnest(e.maker_keys) intersect select unnest(v_makers)))) as x
              from public.packing_examples e
             where not e.archived and jsonb_array_length(e.packing_lines) > 0
             order by cardinality(array(select unnest(e.code_keys) intersect select unnest(v_codes))) desc,
                      cardinality(array(select unnest(e.maker_keys) intersect select unnest(v_makers))) desc,
                      e.created_at desc
             limit v_limit) q), '[]'::jsonb);
end;
$$;

create or replace function public.packing_rules_current()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('version', r.version, 'body_md', r.body_md, 'note', r.note, 'created_at', r.created_at,
                            'by', public.user_display_name(r.created_by))
    from public.packing_rules r
   where public.pc_can_view()
   order by r.version desc limit 1
$$;

create or replace function public.packing_rules_list()
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('version', r.version, 'note', r.note, 'proposal_id', r.proposal_id,
                                               'created_at', r.created_at, 'by', public.user_display_name(r.created_by),
                                               'body_md', r.body_md)
                            order by r.version desc), '[]'::jsonb)
    from public.packing_rules r
   where public.pc_can_view()
$$;

-- A new version of the rules (a person's edit, or the AI's after a review).
create or replace function public.packing_rules_save(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v integer;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if length(btrim(coalesce(p->>'body_md', ''))) < 10 then
    raise exception 'packing_rules_empty';
  end if;
  select coalesce(max(version), 0) + 1 into v from public.packing_rules;
  insert into public.packing_rules (version, body_md, note, proposal_id)
  values (v, p->>'body_md', nullif(btrim(coalesce(p->>'note', '')), ''), nullif(p->>'proposal_id', '')::bigint);
  return v;
end;
$$;

-- A proposal kept, or what became of it. p: {id?, title, order_id,
-- order_file_name, order_path, input_lines, constraints, proposal,
-- rationale, example_ids, rules_version, status, final, final_file_name,
-- final_path, diff, review, new_rules_version}. When it is taken
-- (adopted), the packing taken is kept as an example. Its id.
create or replace function public.packing_proposal_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  r public.packing_proposals;
  v_final jsonb;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_id is null then
    insert into public.packing_proposals (title) values (coalesce(nullif(btrim(coalesce(p->>'title', '')), ''), 'パッキング提案'))
    returning id into v_id;
  end if;
  update public.packing_proposals
     set title = coalesce(nullif(btrim(coalesce(p->>'title', '')), ''), title),
         order_id = coalesce(nullif(p->>'order_id', '')::bigint, order_id),
         order_file_name = coalesce(nullif(p->>'order_file_name', ''), order_file_name),
         order_path = coalesce(nullif(p->>'order_path', ''), order_path),
         input_lines = coalesce(p->'input_lines', input_lines),
         constraints = coalesce(nullif(btrim(coalesce(p->>'constraints', '')), ''), constraints),
         proposal = coalesce(p->'proposal', proposal),
         rationale = coalesce(nullif(p->>'rationale', ''), rationale),
         example_ids = coalesce((select array_agg(x::bigint) from jsonb_array_elements_text(p->'example_ids') x), example_ids),
         rules_version = coalesce(nullif(p->>'rules_version', '')::integer, rules_version),
         final = coalesce(p->'final', final),
         final_file_name = coalesce(nullif(p->>'final_file_name', ''), final_file_name),
         final_path = coalesce(nullif(p->>'final_path', ''), final_path),
         diff = coalesce(p->'diff', diff),
         review = coalesce(p->'review', review),
         new_rules_version = coalesce(nullif(p->>'new_rules_version', '')::integer, new_rules_version)
   where id = v_id;
  if coalesce(p->>'status', '') in ('adopted', 'rejected') then
    update public.packing_proposals set status = p->>'status', decided_at = now(), decided_by = auth.uid()
     where id = v_id and status = 'proposed'
    returning * into r;
    if r.id is not null and r.status = 'adopted' then
      v_final := coalesce(r.final, jsonb_build_object(
        'pallets', (select coalesce(jsonb_agg(jsonb_build_object('no', pl->'no', 'size', pl->'size', 'weight_kg', pl->'est_weight_kg')), '[]'::jsonb)
                      from jsonb_array_elements(coalesce(r.proposal->'pallets', '[]'::jsonb)) pl),
        'lines', (select coalesce(jsonb_agg(ln || jsonb_build_object('pallet_no', pl->'no')), '[]'::jsonb)
                    from jsonb_array_elements(coalesce(r.proposal->'pallets', '[]'::jsonb)) pl
                    cross join jsonb_array_elements(coalesce(pl->'lines', '[]'::jsonb)) ln)));
      perform public.packing_example_save(jsonb_build_object(
        'title', r.title, 'source', 'adopted', 'proposal_id', r.id,
        'note', case when r.final is null then 'AI提案をそのまま採用' else '人が直して採用' end,
        'order_file_name', r.order_file_name, 'order_path', r.order_path,
        'packing_file_name', r.final_file_name, 'packing_path', r.final_path,
        'order_lines', r.input_lines, 'pallets', coalesce(v_final->'pallets', '[]'::jsonb),
        'packing_lines', coalesce(v_final->'lines', '[]'::jsonb)));
    end if;
  end if;
  return v_id;
end;
$$;

create or replace function public.packing_proposals_list()
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', r.id, 'title', r.title, 'status', r.status, 'order_id', r.order_id,
           'order_no', (select o.order_no from public.pc_orders o where o.id = r.order_id),
           'order_file_name', r.order_file_name, 'rules_version', r.rules_version, 'new_rules_version', r.new_rules_version,
           'pallet_count', jsonb_array_length(coalesce(r.proposal->'pallets', '[]'::jsonb)),
           'line_count', jsonb_array_length(r.input_lines), 'changed', r.final is not null,
           'created_at', r.created_at, 'decided_at', r.decided_at, 'by', public.user_display_name(r.created_by))
         order by r.created_at desc, r.id desc), '[]'::jsonb)
    from public.packing_proposals r
   where public.pc_can_view()
$$;

create or replace function public.packing_proposal_get(p_id bigint)
returns jsonb language sql stable security definer set search_path = '' as $$
  select to_jsonb(r) || jsonb_build_object(
           'order_no', (select o.order_no from public.pc_orders o where o.id = r.order_id),
           'by', public.user_display_name(r.created_by), 'decided_by_name', public.user_display_name(r.decided_by))
    from public.packing_proposals r
   where r.id = p_id and public.pc_can_view()
$$;

grant execute on function public.packing_example_save(jsonb), public.packing_examples_list(jsonb), public.packing_example_get(bigint),
  public.packing_example_archive(bigint), public.packing_examples_for(jsonb), public.packing_rules_current(),
  public.packing_rules_list(), public.packing_rules_save(jsonb), public.packing_proposal_save(jsonb),
  public.packing_proposals_list(), public.packing_proposal_get(bigint) to authenticated, service_role;
revoke execute on function public.packing_example_save(jsonb), public.packing_examples_list(jsonb), public.packing_example_get(bigint),
  public.packing_example_archive(bigint), public.packing_examples_for(jsonb), public.packing_rules_current(),
  public.packing_rules_list(), public.packing_rules_save(jsonb), public.packing_proposal_save(jsonb),
  public.packing_proposals_list(), public.packing_proposal_get(bigint) from public, anon;
