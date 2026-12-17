-- 案件の通し番号 (0284): every file kept with an order — its own, its
-- suppliers' (each step's file, the bill, the transfer slip, the documents
-- made) and its shipments' — given a number of its own within the order,
-- in the order they came: OD-000037-001, OD-000037-002 … Whatever a file
-- was called, it is downloaded as 「OD-000037-012_its name」, so the papers
-- of one deal sort together and each is told apart.
--
-- A file is known by where it is kept (its storage path): 「<case id>/…」 a
-- supplier's, 「o<order id>/…」 the order's, 「s<shipment id>/…」 a
-- shipment's (numbered in the first order it ships from). 作業用の書類
-- 「w…」 belong to no order and get none.

alter table public.pc_orders add column if not exists file_seq integer not null default 0;

create table if not exists public.pc_file_numbers (
  storage_path text primary key,
  order_id bigint not null references public.pc_orders(id),
  seq integer not null,
  label text not null,
  created_at timestamptz not null default now(),
  unique (order_id, seq)
);
alter table public.pc_file_numbers enable row level security;
revoke all on public.pc_file_numbers from public, anon, authenticated;

comment on table public.pc_file_numbers is
  '案件の通し番号 (0284): each file kept with an order (by storage path), its number within the order and label (OD-000037-012).';

-- The order a stored file belongs to (null: none).
create or replace function public.pc_path_order(p_path text)
returns bigint
language sql
stable
security definer
set search_path to ''
as $f$
  select case
    when split_part(p_path, '/', 1) ~ '^[0-9]+$' then
      (select c.order_id from public.pc_cases c where c.id = split_part(p_path, '/', 1)::bigint)
    when split_part(p_path, '/', 1) ~ '^o[0-9]+$' then
      (select o.id from public.pc_orders o where o.id = substr(split_part(p_path, '/', 1), 2)::bigint)
    when split_part(p_path, '/', 1) ~ '^s[0-9]+$' then
      (select min(c.order_id) from public.pc_shipment_lines sl
         join public.pc_lines l on l.id = sl.line_id
         join public.pc_cases c on c.id = l.case_id
        where sl.shipment_id = substr(split_part(p_path, '/', 1), 2)::bigint)
  end
$f$;

-- The label of a stored file: the one it has, or the next of its order.
-- For the functions below only.
create or replace function public.pc_file_no_assign(p_path text)
returns text
language plpgsql
security definer
set search_path to ''
as $f$
declare
  v_label text;
  v_order bigint;
  v_seq integer;
  v_no text;
begin
  if coalesce(p_path, '') = '' then
    return null;
  end if;
  select label into v_label from public.pc_file_numbers where storage_path = p_path;
  if v_label is not null then
    return v_label;
  end if;
  v_order := public.pc_path_order(p_path);
  if v_order is null then
    return null;
  end if;
  update public.pc_orders set file_seq = file_seq + 1 where id = v_order returning file_seq, order_no into v_seq, v_no;
  v_label := coalesce(nullif(v_no, ''), 'OD' || v_order) || '-' || lpad(v_seq::text, 3, '0');
  insert into public.pc_file_numbers (storage_path, order_id, seq, label) values (p_path, v_order, v_seq, v_label)
  on conflict (storage_path) do nothing;
  select label into v_label from public.pc_file_numbers where storage_path = p_path;
  return v_label;
end;
$f$;
revoke all on function public.pc_file_no_assign(text) from public, anon, authenticated;

-- The labels of [p_paths] (numbered now when they have none): {path: label}.
create or replace function public.pc_file_labels(p_paths text[])
returns jsonb
language plpgsql
security definer
set search_path to ''
as $f$
declare
  v_out jsonb := '{}'::jsonb;
  v_path text;
  v_label text;
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  foreach v_path in array coalesce(p_paths, '{}') loop
    v_label := public.pc_file_no_assign(v_path);
    if v_label is not null then
      v_out := v_out || jsonb_build_object(v_path, v_label);
    end if;
  end loop;
  return v_out;
end;
$f$;
revoke all on function public.pc_file_labels(text[]) from public, anon;
grant execute on function public.pc_file_labels(text[]) to authenticated, service_role;

-- The files already kept, numbered in the order they came.
do $b$
declare
  r record;
begin
  for r in
    select x.path from (
      select d.storage_path as path, d.created_at as at, 1 as k from public.pc_docs d
      union all
      select s.storage_path, coalesce(s.happened_at, s.created_at), 2 from public.pc_steps s where s.storage_path is not null
      union all
      select i.invoice_path, coalesce(i.invoiced_at, i.created_at), 3 from public.pc_invoices i where i.invoice_path is not null
      union all
      select i.payment_path, coalesce(i.paid_at, i.updated_at, i.created_at), 4 from public.pc_invoices i where i.payment_path is not null
    ) x
    where coalesce(x.path, '') <> ''
    order by x.at, x.k, x.path
  loop
    perform public.pc_file_no_assign(r.path);
  end loop;
end;
$b$;

-- A document kept is numbered at once: pc_doc_add gives its label.
do $a$
declare
  v_def text := pg_get_functiondef('public.pc_doc_add(jsonb)'::regprocedure);
  v_old text := $x$return jsonb_build_object('id', v_id, 'version', v_version, 'slot', v_slot);$x$;
  v_new text := $x$return jsonb_build_object('id', v_id, 'version', v_version, 'slot', v_slot,
                            'label', public.pc_file_no_assign(v_path));$x$;
begin
  if (length(v_def) - length(replace(v_def, v_old, ''))) / length(v_old) <> 1 then
    raise exception 'pc_doc_add: the part to change was not found once';
  end if;
  execute replace(v_def, v_old, v_new);
end;
$a$;
