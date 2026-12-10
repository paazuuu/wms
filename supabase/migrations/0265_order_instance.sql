-- 0265: 注文をインスタンスとして先に作る
--
-- A new order is made first — its number at once, nothing in it yet
-- (pc_orders.draft, 作成中) — and everything after belongs to it: its
-- 発注表 made and edited in ONLYOFFICE as the order's own document (one slot,
-- its versions v1, v2 …), read back, and the lines and suppliers given
-- when it is saved (pc_order_create with order_id). One order, one set of
-- documents: no slots to choose.
--
--   pc_order_start(p) → {id, order_no}: an order 作成中 (title, 識別コード,
--     warehouse, wish date may be given now or later).
--   pc_order_create(p) with p.order_id: that order filled (lines, suppliers'
--     cases) and no longer 作成中. Without it, a new order as before.
--   pc_order_draft_close(p_id): an order 作成中 with nothing in it put away
--     (closed); its documents stay.

alter table public.pc_orders add column if not exists draft boolean not null default false;
comment on column public.pc_orders.draft is
  '作成中の注文（番号だけ先に取り、発注表などの書類をこの注文のものとして作る。保存で false）（0265）。';

create or replace function public.pc_order_start(p jsonb default '{}'::jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_id bigint;
  v_no text;
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  insert into public.pc_orders (class_code, warehouse_id, wish_date, title, note, updated_by, draft)
  values (nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
          nullif(p->>'warehouse_id', '')::bigint,
          coalesce(nullif(p->>'wish_date', '')::date, (now() at time zone 'Asia/Tokyo')::date),
          nullif(btrim(coalesce(p->>'title', '')), ''),
          nullif(btrim(coalesce(p->>'note', '')), ''),
          auth.uid(), true)
  returning id into v_id;
  select order_no into v_no from public.pc_orders where id = v_id;
  return jsonb_build_object('id', v_id, 'order_no', v_no);
end;
$$;
grant execute on function public.pc_order_start(jsonb) to authenticated, service_role;
revoke execute on function public.pc_order_start(jsonb) from public, anon;

create or replace function public.pc_order_draft_close(p_id bigint)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not public.pc_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  update public.pc_orders set closed_at = now(), updated_at = now(), updated_by = auth.uid()
   where id = p_id and draft and closed_at is null
     and not exists (select 1 from public.pc_order_lines l where l.order_id = p_id);
  return found;
end;
$$;
grant execute on function public.pc_order_draft_close(bigint) to authenticated, service_role;
revoke execute on function public.pc_order_draft_close(bigint) from public, anon;

-- pc_order_create: with order_id, the order started before is filled.
do $do$
declare
  src text := pg_get_functiondef('public.pc_order_create(jsonb)'::regprocedure);
  dst text;
  ins text := $x$  insert into public.pc_orders (class_code, warehouse_id, wish_date, title, note, file_name, updated_by)
  values (nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''),
          nullif(p->>'warehouse_id', '')::bigint,
          coalesce(nullif(p->>'wish_date', '')::date, (now() at time zone 'Asia/Tokyo')::date),
          nullif(btrim(coalesce(p->>'title', '')), ''),
          nullif(btrim(coalesce(p->>'note', '')), ''),
          nullif(btrim(coalesce(p->>'file_name', '')), ''),
          auth.uid())
  returning id into v_id;
$x$;
begin
  if position(ins in src) = 0 then
    raise exception 'pc_order_create: the insert was not found';
  end if;
  dst := replace(src, ins, $x$  v_id := nullif(p->>'order_id', '')::bigint;
  if v_id is not null then
    -- The order started before (0265): its lines and suppliers given now.
    if not exists (select 1 from public.pc_orders where id = v_id and draft and closed_at is null)
       or exists (select 1 from public.pc_order_lines where order_id = v_id) then
      raise exception 'pc_order_not_draft';
    end if;
    update public.pc_orders set
      class_code = coalesce(nullif(upper(btrim(coalesce(p->>'class_code', ''))), ''), class_code),
      warehouse_id = coalesce(nullif(p->>'warehouse_id', '')::bigint, warehouse_id),
      wish_date = coalesce(nullif(p->>'wish_date', '')::date, wish_date, (now() at time zone 'Asia/Tokyo')::date),
      title = coalesce(nullif(btrim(coalesce(p->>'title', '')), ''), title),
      note = coalesce(nullif(btrim(coalesce(p->>'note', '')), ''), note),
      file_name = coalesce(nullif(btrim(coalesce(p->>'file_name', '')), ''), file_name),
      updated_by = auth.uid(), updated_at = now(), draft = false
     where id = v_id;
  else
$x$ || ins || $x$  end if;
$x$);
  if dst = src then
    raise exception 'pc_order_create not changed as expected';
  end if;
  execute dst;
end $do$;
