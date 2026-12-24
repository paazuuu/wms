-- 0319: cartons by supplier. The same 品番 may come in another carton (入数,
-- size) from another supplier. Each carton seen — on a past packing list, in
-- a supplier's answer, or put in by hand — is kept with its supplier; what is
-- usual for each supplier is read from them (pc_carton_by), beside the
-- product's own figures in pc_carton_facts, which stay as the general ones.
create table if not exists public.pc_carton_seen (
  id            bigint generated always as identity primary key,
  code_key      text not null,
  product_code  text,
  supplier_id   bigint references public.delivery_suppliers(id),
  supplier_name text,
  pcs           integer,
  l_cm          numeric,
  w_cm          numeric,
  h_cm          numeric,
  kg            numeric,
  cartons       integer not null default 1,
  seen_on       date,
  source        text not null default 'pl' check (source in ('pl', 'supplier', 'typed')),
  ref           text not null default '',
  created_at    timestamptz not null default now(),
  created_by    uuid default auth.uid()
);
alter table public.pc_carton_seen enable row level security;
create index if not exists pc_carton_seen_code on public.pc_carton_seen (code_key);
create index if not exists pc_carton_seen_supplier on public.pc_carton_seen (supplier_id);
-- The same carton of the same paper is kept once.
create unique index if not exists pc_carton_seen_once on public.pc_carton_seen
  (code_key, source, ref, coalesce(supplier_id, 0), coalesce(supplier_name, ''), coalesce(pcs, 0),
   coalesce(l_cm, 0), coalesce(w_cm, 0), coalesce(h_cm, 0));

-- A supplier by its name or another name of it; null: not registered.
create or replace function public.pc_supplier_by_name(p_name text) returns bigint
language sql stable security definer set search_path to '' as $$
  select s.id from public.delivery_suppliers s
   where length(public.pc_name_key(p_name)) >= 2 and s.status = 'active' and s.name !~ '^未確認'
     and (public.pc_name_key(s.name) = public.pc_name_key(p_name)
          or exists (select 1 from unnest(s.aliases) a where public.pc_name_key(a) = public.pc_name_key(p_name)))
   order by public.pc_name_key(s.name) = public.pc_name_key(p_name) desc, s.id limit 1
$$;
revoke all on function public.pc_supplier_by_name(text) from public, anon, authenticated;

-- What each supplier usually sends a 品番 in: [{supplier_id, supplier, pcs, l,
-- w, h, kg, cartons, last, typed, others: [{pcs, l, w, h, cartons}]}]. Put in
-- by hand comes first, then the 入数 seen in the most cartons. An entry with
-- no supplier: the paper does not say whose it was (more than one sends it).
create or replace function public.pc_carton_by(p_key text) returns jsonb
language sql stable security definer set search_path to '' as $$
  with r as materialized (
    select coalesce(c.supplier_id, public.pc_supplier_by_name(c.supplier_name)) as sid, c.*
      from public.pc_carton_seen c
     where c.code_key = p_key
  ), g as (
    select r.sid, coalesce(s.name, r.supplier_name) as sname, r.source = 'typed' as typed, r.pcs, r.l_cm, r.w_cm, r.h_cm,
           sum(r.cartons) as n, max(r.seen_on) as last, max(r.created_at) as at,
           sum(r.kg * r.cartons) filter (where r.kg is not null) / nullif(sum(r.cartons) filter (where r.kg is not null), 0) as kg
      from r left join public.delivery_suppliers s on s.id = r.sid
     group by 1, 2, 3, 4, 5, 6, 7
  ), o as (
    select g.*, row_number() over (partition by sid, sname
             order by typed desc, case when typed then at end desc, same desc, pcs desc nulls last,
                      l_cm is not null desc, n desc, last desc nulls last) as k
      from (select g.*, sum(n) over (partition by sid, sname, typed, pcs) as same from g) g
  )
  select coalesce(jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
           'supplier_id', a.sid, 'supplier', a.sname, 'pcs', a.pcs, 'l', a.l_cm, 'w', a.w_cm, 'h', a.h_cm,
           'kg', round(a.kg, 3), 'cartons', a.n, 'last', a.last, 'typed', a.typed,
           'others', (select jsonb_agg(jsonb_strip_nulls(jsonb_build_object('pcs', b.pcs, 'l', b.l_cm, 'w', b.w_cm, 'h', b.h_cm,
                                                                            'cartons', b.n)) order by b.k)
                        from o b where b.sid is not distinct from a.sid and b.sname is not distinct from a.sname
                                   and b.k between 2 and 6))) order by a.n desc, a.sname), '[]'::jsonb)
    from o a where a.k = 1
$$;
revoke all on function public.pc_carton_by(text) from public, anon, authenticated;

-- Cartons seen, kept: {ref, on, source, items: [{code, supplier_id?,
-- supplier?, pcs, l, w, h, kg, cartons}]}. With no supplier said, the one
-- supplier that has delivered the 品番 (when there is just one). A product
-- with no carton yet (or only the AI's estimate) takes it as its own.
create or replace function public.pc_carton_record(p jsonb) returns integer
language plpgsql security definer set search_path to '' as $$
declare
  e jsonb;
  k text;
  v_src text := case p->>'source' when 'supplier' then 'supplier' when 'typed' then 'typed' else 'pl' end;
  v_ref text := left(coalesce(p->>'ref', ''), 200);
  v_on date := case when (p->>'on') ~ '^\d{4}-\d{2}-\d{2}$' then (p->>'on')::date else current_date end;
  v_sid bigint;
  v_name text;
  v_pcs integer;
  d numeric[];
  v_kg numeric;
  v_n integer;
  n integer := 0;
begin
  if not public.packing_ai_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  for e in select value from jsonb_array_elements(case when jsonb_typeof(p->'items') = 'array' then p->'items' else '[]' end) limit 1000 loop
    k := public.pc_carton_key(e->>'code');
    continue when k is null or length(k) < 3;
    v_pcs := case when (e->>'pcs') ~ '^\d{1,6}$' then nullif((e->>'pcs')::integer, 0) end;
    d := array[case when (e->>'l') ~ '^\d+(\.\d+)?$' then (e->>'l')::numeric end,
               case when (e->>'w') ~ '^\d+(\.\d+)?$' then (e->>'w')::numeric end,
               case when (e->>'h') ~ '^\d+(\.\d+)?$' then (e->>'h')::numeric end];
    if array_position(d, null) is not null or 1 > any(d) or 300 < any(d) then
      d := array[null, null, null]::numeric[];
    end if;
    continue when v_pcs is null and d[1] is null;
    v_kg := case when (e->>'kg') ~ '^\d+(\.\d+)?$' and (e->>'kg')::numeric between 0.01 and 1000 then (e->>'kg')::numeric end;
    v_n := case when (e->>'cartons') ~ '^\d{1,5}$' then greatest((e->>'cartons')::integer, 1) else 1 end;
    v_name := nullif(btrim(e->>'supplier'), '');
    select s.id into v_sid from public.delivery_suppliers s
     where (e->>'supplier_id') ~ '^\d{1,15}$' and s.id = (e->>'supplier_id')::bigint;
    v_sid := coalesce(v_sid, public.pc_supplier_by_name(v_name));
    if v_sid is null and v_name is null then
      select min(q.supplier_id) into v_sid
        from (select distinct c.supplier_id from public.pc_lines l join public.pc_cases c on c.id = l.case_id and c.removed_at is null
               where public.pc_carton_key(l.product_code) = k and not l.removed and coalesce(l.delivered_qty, 0) > 0
                 and c.supplier_id is not null) q
      having count(*) = 1;
    end if;
    if v_sid is not null then
      v_name := (select s.name from public.delivery_suppliers s where s.id = v_sid);
    end if;
    insert into public.pc_carton_seen as f (code_key, product_code, supplier_id, supplier_name, pcs, l_cm, w_cm, h_cm, kg, cartons, seen_on, source, ref)
    values (k, e->>'code', v_sid, v_name, v_pcs, d[1], d[2], d[3], v_kg, v_n, v_on, v_src, v_ref)
    on conflict (code_key, source, ref, coalesce(supplier_id, 0), coalesce(supplier_name, ''), coalesce(pcs, 0),
                 coalesce(l_cm, 0), coalesce(w_cm, 0), coalesce(h_cm, 0))
    do update set cartons = excluded.cartons, kg = coalesce(excluded.kg, f.kg), seen_on = excluded.seen_on, created_at = now();
    if v_src = 'pl' and v_pcs is not null and d[1] is not null then
      insert into public.pc_carton_facts as f (code_key, family_key, product_code, pcs_per_carton, l_cm, w_cm, h_cm, kg, seen, source, dims_from, kg_from)
      values (k, public.pc_carton_family(e->>'code'), e->>'code', v_pcs, d[1], d[2], d[3], v_kg, v_n, 'PL実績', 'pl',
              case when v_kg is not null then 'pl' end)
      on conflict (code_key) do update set
        pcs_per_carton = excluded.pcs_per_carton, l_cm = excluded.l_cm, w_cm = excluded.w_cm, h_cm = excluded.h_cm,
        kg = coalesce(excluded.kg, f.kg), kg_from = coalesce(excluded.kg_from, f.kg_from), dims_from = 'pl',
        source = excluded.source, note = null, updated_at = now()
      where public.pc_carton_rank(f.dims_from) < 1;
    end if;
    n := n + 1;
  end loop;
  return n;
end $$;
revoke all on function public.pc_carton_record(jsonb) from public, anon;
grant execute on function public.pc_carton_record(jsonb) to authenticated, service_role;

-- The readers and the stock carry it (guarded: each text must be there once).
do $do$
declare
  v text;
  x record;
begin
  for x in select * from (values
    ('public.packing_carton_facts(text[])',
     $a$'packing', f.packing_kg, 'note', f.note));$a$,
     $b$'packing', f.packing_kg, 'note', f.note,
      'by', case when m = 'exact' then public.pc_carton_by(f.code_key) else '[]'::jsonb end));$b$),
    ('public.goods_get(text)',
     $a$    'known', (select jsonb_build_object('weight_g'$a$,
     $b$    'carton_by', public.pc_carton_by(v->>'key'),
    'known', (select jsonb_build_object('weight_g'$b$),
    ('public.pc_stock(bigint,text,bigint)',
     $a$'supplier_name', c.supplier_name, 'warehouse_id'$a$,
     $b$'supplier_name', c.supplier_name, 'supplier_id', c.supplier_id, 'warehouse_id'$b$),
    ('public.pc_shipment_json(public.pc_shipments)',
     $a$'case_id', l.case_id, 'case_no', c.case_no,$a$,
     $b$'case_id', l.case_id, 'case_no', c.case_no, 'supplier_id', c.supplier_id, 'supplier_name', c.supplier_name,$b$),
    ('public.pc_carton_learn(jsonb)',
     $a$    n := n + 1;$a$,
     $b$    -- Put in by hand for one supplier's goods: kept as that supplier's.
    if src = 'measured' and (nullif(e->>'supplier_id', '') is not null or nullif(btrim(e->>'supplier'), '') is not null)
       and public.packing_ai_can_edit() then
      perform public.pc_carton_record(jsonb_build_object('source', 'typed', 'items', jsonb_build_array(e)));
    end if;
    n := n + 1;$b$)
  ) q(fn, a, b) loop
    v := pg_get_functiondef(x.fn::regprocedure);
    if position('pc_carton_by' in v) > 0 and x.b like '%pc_carton_by%' or position('''supplier_id'', c.supplier_id' in v) > 0
       or position('pc_carton_record' in v) > 0 then
      continue;
    end if;
    if (length(v) - length(replace(v, x.a, ''))) <> length(x.a) then
      raise exception '0319: % is not as expected', x.fn;
    end if;
    execute replace(v, x.a, x.b);
  end loop;
end $do$;
