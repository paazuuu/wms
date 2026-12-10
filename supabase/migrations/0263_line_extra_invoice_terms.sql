-- 0263: 各段階は最小限、残りは裏に.
--
-- 1. extra (pc_order_lines, pc_lines): the columns a file read in had beyond
--    what the step needs (色, 入数, 単価, 備考の欄 …), kept by their heading,
--    so nothing a person wrote is lost though the sheets the app writes show
--    only what each step needs. Carried from the order to its cases, and
--    added to by each step read.
-- 2. The invoice's terms: pc_shipments.invoice (shipper, consignee, ports,
--    vessel, mode, terms, currency, origin, unit, invoice no and date …) for
--    one shipment, and pc_invoice_defaults — what a new shipment's invoice
--    starts from (who we are, who we usually send to).

alter table public.pc_order_lines add column if not exists extra jsonb;
alter table public.pc_lines add column if not exists extra jsonb;
alter table public.pc_shipments add column if not exists invoice jsonb;

create table if not exists public.pc_invoice_defaults (
  id integer primary key default 1 check (id = 1),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid
);
alter table public.pc_invoice_defaults enable row level security;
revoke all on public.pc_invoice_defaults from anon, authenticated;
comment on table public.pc_invoice_defaults is
  'インボイスの既定の項目（出荷者・宛先・積出港・仕向港・輸送手段・条件・通貨・原産国・単位）。新しい出庫のインボイスはここから始まる（0263）。';

create or replace function public.pc_invoice_defaults_get()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.pc_can_view() then
    raise exception 'not permitted: purchase_order.view required';
  end if;
  return coalesce((select data from public.pc_invoice_defaults where id = 1), '{}'::jsonb);
end;
$$;

create or replace function public.pc_invoice_defaults_set(p jsonb)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if not (public.pc_can_ship() or public.pc_can_edit()) then
    raise exception 'not permitted: ship.complete required';
  end if;
  if jsonb_typeof(p) is distinct from 'object' then
    raise exception 'invoice defaults must be an object';
  end if;
  insert into public.pc_invoice_defaults (id, data, updated_at, updated_by)
  values (1, jsonb_strip_nulls(p), now(), auth.uid())
  on conflict (id) do update set data = excluded.data, updated_at = now(), updated_by = auth.uid();
  return true;
end;
$$;

grant execute on function public.pc_invoice_defaults_get() to authenticated, service_role;
grant execute on function public.pc_invoice_defaults_set(jsonb) to authenticated, service_role;
revoke execute on function public.pc_invoice_defaults_get() from public, anon;
revoke execute on function public.pc_invoice_defaults_set(jsonb) from public, anon;

do $$
declare
  v_def text;
  v_new text;
  v_extra constant text := $x$case when jsonb_typeof(e->'extra') = 'object' and e->'extra' <> '{}'::jsonb then e->'extra' end$x$;
begin
  -- pc_order_create: the order's lines keep it, and give it to each case.
  v_def := pg_get_functiondef('public.pc_order_create(jsonb)'::regprocedure);
  v_new := replace(v_def, 'jan_found_url, code_found, code_found_source, code_found_url)',
                          'jan_found_url, code_found, code_found_source, code_found_url, extra)');
  v_new := replace(v_new, $x$nullif(btrim(coalesce(e->>'code_found_url', '')), ''));$x$,
                          $x$nullif(btrim(coalesce(e->>'code_found_url', '')), ''), $x$ || v_extra || ');');
  v_new := replace(v_new, $x$'code_found_url', ol.code_found_url)$x$, $x$'code_found_url', ol.code_found_url, 'extra', ol.extra)$x$);
  if v_new = v_def or (length(v_new) - length(replace(v_new, 'extra', ''))) / length('extra') <> 6 then
    raise exception '0263: pc_order_create not changed as expected';
  end if;
  execute v_new;

  v_def := pg_get_functiondef('public.pc_order_add_supplier'::regproc);
  v_new := replace(v_def, $x$'code_found_url', ol.code_found_url)$x$, $x$'code_found_url', ol.code_found_url, 'extra', ol.extra)$x$);
  if v_new = v_def then raise exception '0263: pc_order_add_supplier unchanged'; end if;
  execute v_new;

  v_def := pg_get_functiondef('public.pc_line_add'::regproc);
  v_new := replace(v_def, 'jan_found_url, code_found, code_found_source, code_found_url)',
                          'jan_found_url, code_found, code_found_source, code_found_url, extra)');
  v_new := replace(v_new, $x$nullif(btrim(coalesce(e->>'code_found_url', '')), ''))$x$,
                          $x$nullif(btrim(coalesce(e->>'code_found_url', '')), ''), $x$ || v_extra || ')');
  if v_new = v_def or (length(v_new) - length(replace(v_new, 'extra', ''))) / length('extra') <> 4 then
    raise exception '0263: pc_line_add not changed as expected';
  end if;
  execute v_new;

  -- pc_step_record: a step read adds what its file had to the line's.
  v_def := pg_get_functiondef('public.pc_step_record'::regproc);
  v_new := replace(v_def, $x$    if nullif(btrim(coalesce(e->>'code_found', '')), '') is not null then$x$,
    $x$    if jsonb_typeof(e->'extra') = 'object' and e->'extra' <> '{}'::jsonb then
      update public.pc_lines set extra = coalesce(extra, '{}'::jsonb) || (e->'extra') where id = v_line;
    end if;
    if nullif(btrim(coalesce(e->>'code_found', '')), '') is not null then$x$);
  if v_new = v_def then raise exception '0263: pc_step_record unchanged'; end if;
  execute v_new;

  -- pc_shipment_save: the invoice's terms kept with the shipment.
  v_def := pg_get_functiondef('public.pc_shipment_save(jsonb)'::regprocedure);
  v_new := replace(v_def, 'insert into public.pc_shipments (warehouse_id, shipped_on, destination, class_code, note)',
                          'insert into public.pc_shipments (warehouse_id, shipped_on, destination, class_code, note, invoice)');
  v_new := replace(v_new, $x$            nullif(btrim(coalesce(p->>'note', '')), ''))
    returning id into v_id;$x$,
    $x$            nullif(btrim(coalesce(p->>'note', '')), ''),
            case when jsonb_typeof(p->'invoice') = 'object' then p->'invoice' end)
    returning id into v_id;$x$);
  v_new := replace(v_new, $x$           note = nullif(btrim(coalesce(p->>'note', '')), '')
     where id = v_id;$x$,
    $x$           note = nullif(btrim(coalesce(p->>'note', '')), ''),
           invoice = case when jsonb_typeof(p->'invoice') = 'object' then p->'invoice' else invoice end
     where id = v_id;$x$);
  if v_new = v_def or (length(v_new) - length(replace(v_new, 'invoice', ''))) / length('invoice') <> 7 then
    raise exception '0263: pc_shipment_save not changed as expected';
  end if;
  execute v_new;

  -- pc_shipment_json: each line's extra, for the invoice (原産国, HS …).
  v_def := pg_get_functiondef('public.pc_shipment_json(public.pc_shipments)'::regprocedure);
  v_new := replace(v_def, $x$'unit_price', l.unit_price,$x$, $x$'unit_price', l.unit_price, 'extra', l.extra,$x$);
  if v_new = v_def then raise exception '0263: pc_shipment_json unchanged'; end if;
  execute v_new;
end $$;
