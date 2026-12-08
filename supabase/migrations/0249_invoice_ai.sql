-- インボイスのAI提案 (0249): the same loop as the packing AI (0248), for the
-- invoice that goes with a shipment. Past packing lists kept with the
-- invoice that was made for them (examples); the AI's proposal of an invoice
-- for a new shipment (or packing list) — each product's English description,
-- HS code, origin, unit and unit price, and the invoice's terms — from the
-- examples most like it, what was written for the same 品番 before (the code
-- history), the rules learned so far (Markdown, in versions) and the
-- knowledge (names, weights); and what a person decided: taken as it is,
-- taken as changed (the file they made), or not taken. When changed, the
-- differences are weighed by the AI and the rules rewritten as a new
-- version; every invoice taken becomes an example for the next.
--
-- Files go in the bucket knowledge-files (0248): iv-ex/<…> for examples,
-- iv-pp/<…> for proposals.

create table if not exists public.invoice_examples (
  id bigint generated always as identity primary key,
  title text not null,
  note text,
  source text not null default 'upload' check (source in ('upload', 'adopted')),
  packing_file_name text,
  packing_path text,
  invoice_file_name text,
  invoice_path text,
  -- what was shipped (the packing list): [{line_no, pallet_no, product_code, jan_code, name, maker, qty}]
  source_lines jsonb not null default '[]'::jsonb,
  -- {invoice_no, invoice_date, currency, incoterms, payment_terms, origin, shipper, consignee, marks, remarks}
  header jsonb not null default '{}'::jsonb,
  -- [{line_no, product_code, jan_code, name, maker, description_en, hs_code, origin, qty, unit, unit_price, amount, net_kg}]
  invoice_lines jsonb not null default '[]'::jsonb,
  code_keys text[] not null default '{}',
  maker_keys text[] not null default '{}',
  proposal_id bigint,
  archived boolean not null default false,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
alter table public.invoice_examples enable row level security;

create table if not exists public.invoice_rules (
  id bigint generated always as identity primary key,
  version integer not null unique,
  body_md text not null,
  note text,
  proposal_id bigint,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
alter table public.invoice_rules enable row level security;

insert into public.invoice_rules (version, body_md, note)
values (1, $md$# インボイスの決まり（AI提案用）

この文書は、出庫（パッキングリスト）からインボイスを作るときの当社のやり方をまとめたものです。
AIはこれを守って提案し、人が直した結果から学んだことをここに書き足します。

## 基本
- 品名（Description）は英語の一般名称で書く（ブランド名・型番だけにしない）。例: Ballpoint pen, Notebook, Eraser。
- 同じ品番には、過去のインボイスと同じ英語品名・HSコード・原産国を使う。
- HSコードは分かる範囲で6桁以上。自信がないときは空欄にし、確認事項に書く。
- 原産国（Origin）が分からないときは JAPAN とせず空欄にし、確認事項に書く。
- 単価は、仕入の単価（入力にあるもの）を基本にする。通貨は特に決まりがなければ JPY。
- 数量は出庫の数量と同じにする（変えない）。

## 人が直した結果から学んだこと
（まだありません）
$md$, '最初の版')
on conflict (version) do nothing;

create table if not exists public.invoice_proposals (
  id bigint generated always as identity primary key,
  title text not null,
  shipment_id bigint,
  packing_file_name text,
  packing_path text,
  -- [{line_no, product_code, jan_code, name, maker, name_en, qty, unit_price, weight_g, pallets, class_code}]
  input_lines jsonb not null default '[]'::jsonb,
  -- what the shipment says: {ship_no, shipped_on, destination, pallet_count, gross_kg}
  input_header jsonb not null default '{}'::jsonb,
  constraints text,
  -- {header: {…}, lines: [{line_no, …, description_en, hs_code, origin, unit, unit_price, amount, net_kg, reason}], warnings: []}
  proposal jsonb not null default '{}'::jsonb,
  rationale text,
  example_ids bigint[] not null default '{}',
  rules_version integer,
  status text not null default 'proposed' check (status in ('proposed', 'adopted', 'rejected')),
  -- the invoice taken: {header, lines}
  final jsonb,
  final_file_name text,
  final_path text,
  diff jsonb,
  review jsonb,
  new_rules_version integer,
  decided_at timestamptz,
  decided_by uuid,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
alter table public.invoice_proposals enable row level security;

-- An example kept (a packing list with its invoice). Its id.
create or replace function public.invoice_example_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  v_lines jsonb := coalesce(p->'source_lines', '[]'::jsonb) || coalesce(p->'invoice_lines', '[]'::jsonb);
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if nullif(btrim(coalesce(p->>'title', '')), '') is null then
    raise exception 'invoice_title_required';
  end if;
  if v_id is null then
    insert into public.invoice_examples (title) values (btrim(p->>'title')) returning id into v_id;
  end if;
  update public.invoice_examples
     set title = btrim(p->>'title'),
         note = nullif(btrim(coalesce(p->>'note', '')), ''),
         source = coalesce(nullif(p->>'source', ''), source),
         packing_file_name = coalesce(nullif(p->>'packing_file_name', ''), packing_file_name),
         packing_path = coalesce(nullif(p->>'packing_path', ''), packing_path),
         invoice_file_name = coalesce(nullif(p->>'invoice_file_name', ''), invoice_file_name),
         invoice_path = coalesce(nullif(p->>'invoice_path', ''), invoice_path),
         source_lines = coalesce(p->'source_lines', source_lines),
         header = coalesce(p->'header', header),
         invoice_lines = coalesce(p->'invoice_lines', invoice_lines),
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

create or replace function public.invoice_examples_list(p jsonb default '{}'::jsonb)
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
             'packing_file_name', e.packing_file_name, 'packing_path', e.packing_path,
             'invoice_file_name', e.invoice_file_name, 'invoice_path', e.invoice_path,
             'source_count', jsonb_array_length(e.source_lines), 'invoice_count', jsonb_array_length(e.invoice_lines),
             'currency', e.header->>'currency', 'incoterms', e.header->>'incoterms',
             'proposal_id', e.proposal_id, 'created_at', e.created_at,
             'by', public.user_display_name(e.created_by))
           order by e.created_at desc, e.id desc)
      from public.invoice_examples e
     where not e.archived
       and (v_q is null or upper(normalize(concat_ws(' ', e.title, e.note, e.packing_file_name, e.invoice_file_name,
                                                      array_to_string(e.code_keys, ' ')), NFKC)) like '%' || v_q || '%')), '[]'::jsonb);
end;
$$;

create or replace function public.invoice_example_archive(p_id bigint)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.invoice_examples set archived = true where id = p_id;
  return found;
end;
$$;

-- The examples most like a shipment: sharing the most 品番, then makers,
-- the newest first. p: {codes: [], makers: [], limit}.
create or replace function public.invoice_examples_for(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_codes text[] := coalesce((select array_agg(distinct public.pc_code_key(c)) from jsonb_array_elements_text(coalesce(p->'codes', '[]'::jsonb)) c), '{}');
  v_makers text[] := coalesce((select array_agg(distinct public.pc_maker_key(m)) from jsonb_array_elements_text(coalesce(p->'makers', '[]'::jsonb)) m), '{}');
  v_limit integer := least(greatest(coalesce((p->>'limit')::integer, 3), 1), 10);
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((
    select jsonb_agg(x order by (x->>'score')::int desc, (x->>'id')::bigint desc)
      from (select jsonb_build_object('id', e.id, 'title', e.title, 'note', e.note, 'source', e.source,
                                      'header', e.header, 'invoice_lines', e.invoice_lines,
                                      'score', cardinality(array(select unnest(e.code_keys) intersect select unnest(v_codes))) * 10
                                               + cardinality(array(select unnest(e.maker_keys) intersect select unnest(v_makers)))) as x
              from public.invoice_examples e
             where not e.archived and jsonb_array_length(e.invoice_lines) > 0
             order by cardinality(array(select unnest(e.code_keys) intersect select unnest(v_codes))) desc,
                      cardinality(array(select unnest(e.maker_keys) intersect select unnest(v_makers))) desc,
                      e.created_at desc
             limit v_limit) q), '[]'::jsonb);
end;
$$;

-- What was written on past invoices for each 品番 (the newest example
-- first): its English description, HS code, origin, unit, unit price and
-- currency. p: {codes: []}.
create or replace function public.invoice_code_history(p jsonb)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_codes text[] := coalesce((select array_agg(distinct public.pc_code_key(c)) from jsonb_array_elements_text(coalesce(p->'codes', '[]'::jsonb)) c
                               where length(public.pc_code_key(c)) >= 3), '{}');
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  if cardinality(v_codes) = 0 then
    return '[]'::jsonb;
  end if;
  return coalesce((
    select jsonb_agg(h order by h->>'code_key')
      from (select distinct on (public.pc_code_key(x->>'product_code'))
                   jsonb_build_object('code_key', public.pc_code_key(x->>'product_code'), 'product_code', x->>'product_code',
                                      'description_en', x->>'description_en', 'hs_code', x->>'hs_code', 'origin', x->>'origin',
                                      'unit', x->>'unit', 'unit_price', x->'unit_price', 'currency', e.header->>'currency',
                                      'example_id', e.id, 'title', e.title, 'at', e.created_at) as h
              from public.invoice_examples e
              cross join jsonb_array_elements(e.invoice_lines) x
             where not e.archived and e.code_keys && v_codes
               and public.pc_code_key(x->>'product_code') = any (v_codes)
               and coalesce(x->>'description_en', x->>'hs_code') is not null
             order by public.pc_code_key(x->>'product_code'), e.created_at desc, e.id desc) q), '[]'::jsonb);
end;
$$;

create or replace function public.invoice_rules_current()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('version', r.version, 'body_md', r.body_md, 'note', r.note, 'created_at', r.created_at,
                            'by', public.user_display_name(r.created_by))
    from public.invoice_rules r
   where public.pc_can_view()
   order by r.version desc limit 1
$$;

create or replace function public.invoice_rules_list()
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('version', r.version, 'note', r.note, 'proposal_id', r.proposal_id,
                                               'created_at', r.created_at, 'by', public.user_display_name(r.created_by),
                                               'body_md', r.body_md)
                            order by r.version desc), '[]'::jsonb)
    from public.invoice_rules r
   where public.pc_can_view()
$$;

create or replace function public.invoice_rules_save(p jsonb)
returns integer language plpgsql security definer set search_path = '' as $$
declare
  v integer;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if length(btrim(coalesce(p->>'body_md', ''))) < 10 then
    raise exception 'invoice_rules_empty';
  end if;
  select coalesce(max(version), 0) + 1 into v from public.invoice_rules;
  insert into public.invoice_rules (version, body_md, note, proposal_id)
  values (v, p->>'body_md', nullif(btrim(coalesce(p->>'note', '')), ''), nullif(p->>'proposal_id', '')::bigint);
  return v;
end;
$$;

-- A proposal kept, or what became of it. When it is taken (adopted), the
-- invoice taken (the person's file, or the proposal) is kept as an example.
create or replace function public.invoice_proposal_save(p jsonb)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint := nullif(p->>'id', '')::bigint;
  r public.invoice_proposals;
  v_final jsonb;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if v_id is null then
    insert into public.invoice_proposals (title) values (coalesce(nullif(btrim(coalesce(p->>'title', '')), ''), 'インボイス提案'))
    returning id into v_id;
  end if;
  update public.invoice_proposals
     set title = coalesce(nullif(btrim(coalesce(p->>'title', '')), ''), title),
         shipment_id = coalesce(nullif(p->>'shipment_id', '')::bigint, shipment_id),
         packing_file_name = coalesce(nullif(p->>'packing_file_name', ''), packing_file_name),
         packing_path = coalesce(nullif(p->>'packing_path', ''), packing_path),
         input_lines = coalesce(p->'input_lines', input_lines),
         input_header = coalesce(p->'input_header', input_header),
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
    update public.invoice_proposals set status = p->>'status', decided_at = now(), decided_by = auth.uid()
     where id = v_id and status = 'proposed'
    returning * into r;
    if r.id is not null and r.status = 'adopted' then
      v_final := coalesce(r.final, jsonb_build_object('header', coalesce(r.proposal->'header', '{}'::jsonb),
                                                      'lines', coalesce(r.proposal->'lines', '[]'::jsonb)));
      perform public.invoice_example_save(jsonb_build_object(
        'title', r.title, 'source', 'adopted', 'proposal_id', r.id,
        'note', case when r.final is null then 'AI提案をそのまま採用' else '人が直して採用' end,
        'packing_file_name', r.packing_file_name, 'packing_path', r.packing_path,
        'invoice_file_name', r.final_file_name, 'invoice_path', r.final_path,
        'source_lines', r.input_lines, 'header', coalesce(v_final->'header', '{}'::jsonb),
        'invoice_lines', coalesce(v_final->'lines', '[]'::jsonb)));
    end if;
  end if;
  return v_id;
end;
$$;

create or replace function public.invoice_proposals_list()
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', r.id, 'title', r.title, 'status', r.status, 'shipment_id', r.shipment_id,
           'ship_no', (select s.ship_no from public.pc_shipments s where s.id = r.shipment_id),
           'packing_file_name', r.packing_file_name, 'rules_version', r.rules_version, 'new_rules_version', r.new_rules_version,
           'line_count', jsonb_array_length(coalesce(r.proposal->'lines', '[]'::jsonb)),
           'currency', r.proposal->'header'->>'currency',
           'total', (select sum((x->>'amount')::numeric) from jsonb_array_elements(coalesce(r.proposal->'lines', '[]'::jsonb)) x
                      where jsonb_typeof(x->'amount') = 'number'),
           'changed', r.final is not null,
           'created_at', r.created_at, 'decided_at', r.decided_at, 'by', public.user_display_name(r.created_by))
         order by r.created_at desc, r.id desc), '[]'::jsonb)
    from public.invoice_proposals r
   where public.pc_can_view()
$$;

create or replace function public.invoice_proposal_get(p_id bigint)
returns jsonb language sql stable security definer set search_path = '' as $$
  select to_jsonb(r) || jsonb_build_object(
           'ship_no', (select s.ship_no from public.pc_shipments s where s.id = r.shipment_id),
           'by', public.user_display_name(r.created_by), 'decided_by_name', public.user_display_name(r.decided_by))
    from public.invoice_proposals r
   where r.id = p_id and public.pc_can_view()
$$;

grant execute on function public.invoice_example_save(jsonb), public.invoice_examples_list(jsonb),
  public.invoice_example_archive(bigint), public.invoice_examples_for(jsonb), public.invoice_code_history(jsonb),
  public.invoice_rules_current(), public.invoice_rules_list(), public.invoice_rules_save(jsonb),
  public.invoice_proposal_save(jsonb), public.invoice_proposals_list(), public.invoice_proposal_get(bigint)
  to authenticated, service_role;
revoke execute on function public.invoice_example_save(jsonb), public.invoice_examples_list(jsonb),
  public.invoice_example_archive(bigint), public.invoice_examples_for(jsonb), public.invoice_code_history(jsonb),
  public.invoice_rules_current(), public.invoice_rules_list(), public.invoice_rules_save(jsonb),
  public.invoice_proposal_save(jsonb), public.invoice_proposals_list(), public.invoice_proposal_get(bigint)
  from public, anon;
