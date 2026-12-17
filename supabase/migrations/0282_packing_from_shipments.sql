-- パッキングのAI提案をステップ⑦（在庫整理・パッキング）から (0282).
--
-- 1. Every shipment shipped is a record of how goods were really put on
--    pallets: pc_packing_history shows them beside the examples kept by
--    hand (packing_examples), as examples of their own (id: minus the
--    shipment's), and packing_examples_for picks from both — so the AI
--    learns from what was shipped without anyone keeping an example.
-- 2. A shipment made from a proposal remembers it (packing_proposal_id).
--    Once that proposal is taken it is an example already (as it was
--    taken), so the shipment is not shown twice.

alter table public.pc_shipments
  add column if not exists packing_proposal_id bigint references public.packing_proposals(id);

create or replace view public.pc_packing_history as
  select e.id, e.title, e.note, e.source, e.order_lines, e.pallets, e.packing_lines, e.code_keys, e.maker_keys, e.created_at
    from public.packing_examples e
   where not e.archived
  union all
  select -sh.id, concat_ws(' ', sh.ship_no, sh.destination, sh.class_code),
         '出荷の記録（' || coalesce(to_char(sh.shipped_on, 'YYYY/MM/DD'), '') || '）',
         'shipment',
         coalesce((select jsonb_agg(jsonb_build_object(
                     'line_no', o.n, 'product_code', o.product_code, 'jan_code', o.jan, 'name', o.name,
                     'maker', o.maker, 'qty', o.qty) order by o.n)
                     from (select row_number() over (order by min(sl.id)) as n, l.product_code,
                                  coalesce(l.jan_code, l.jan_found) as jan, l.name, l.maker, sum(sl.qty) as qty
                             from public.pc_shipment_lines sl
                             join public.pc_lines l on l.id = sl.line_id
                            where sl.shipment_id = sh.id and sl.replaced_at is null
                            group by l.id, l.product_code, coalesce(l.jan_code, l.jan_found), l.name, l.maker) o), '[]'::jsonb),
         coalesce((select jsonb_agg(jsonb_build_object('no', pl.pallet_no, 'size', pl.size, 'weight_kg', pl.weight_kg)
                                    order by pl.pallet_no)
                     from public.pc_pallets pl
                    where pl.shipment_id = sh.id and pl.replaced_at is null), '[]'::jsonb),
         coalesce((select jsonb_agg(jsonb_build_object(
                     'pallet_no', sl.pallet_no, 'product_code', l.product_code, 'jan_code', coalesce(l.jan_code, l.jan_found),
                     'name', l.name, 'maker', l.maker, 'qty', sl.qty) order by sl.pallet_no, sl.id)
                     from public.pc_shipment_lines sl
                     join public.pc_lines l on l.id = sl.line_id
                    where sl.shipment_id = sh.id and sl.replaced_at is null), '[]'::jsonb),
         array(select distinct public.pc_code_key(l.product_code)
                 from public.pc_shipment_lines sl join public.pc_lines l on l.id = sl.line_id
                where sl.shipment_id = sh.id and sl.replaced_at is null and public.pc_code_key(l.product_code) <> ''),
         array(select distinct public.pc_maker_key(l.maker)
                 from public.pc_shipment_lines sl join public.pc_lines l on l.id = sl.line_id
                where sl.shipment_id = sh.id and sl.replaced_at is null and public.pc_maker_key(l.maker) <> ''),
         coalesce(sh.shipped_at, sh.created_at)
    from public.pc_shipments sh
   where sh.status = 'shipped'
     and not exists (select 1 from public.packing_proposals pp
                      where pp.id = sh.packing_proposal_id and pp.status = 'adopted');

revoke all on public.pc_packing_history from public, anon, authenticated;
grant select on public.pc_packing_history to service_role;

comment on view public.pc_packing_history is
  'パッキングの事例 (0282): the examples kept (packing_examples) and every shipment shipped (id: minus the shipment''s), for packing_examples_for.';

-- packing_examples_for: from the examples and the shipments alike.
do $a$
declare
  v_def text := pg_get_functiondef('public.packing_examples_for(jsonb)'::regprocedure);
  v_old text := $x$              from public.packing_examples e
             where not e.archived and jsonb_array_length(e.packing_lines) > 0$x$;
  v_new text := $x$              from public.pc_packing_history e
             where jsonb_array_length(e.packing_lines) > 0$x$;
begin
  if (length(v_def) - length(replace(v_def, v_old, ''))) / length(v_old) <> 1 then
    raise exception 'packing_examples_for: the part to change was not found once';
  end if;
  execute replace(v_def, v_old, v_new);
end;
$a$;

-- The proposal a shipment was made from (null: none).
create or replace function public.pc_shipment_packing_link(p_shipment bigint, p_proposal bigint)
returns boolean
language plpgsql
security definer
set search_path to ''
as $f$
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_shipments set packing_proposal_id = p_proposal where id = p_shipment;
  return found;
end;
$f$;

revoke all on function public.pc_shipment_packing_link(bigint, bigint) from public, anon;
grant execute on function public.pc_shipment_packing_link(bigint, bigint) to authenticated, service_role;
