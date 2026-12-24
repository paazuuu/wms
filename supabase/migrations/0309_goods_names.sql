-- 0309: Description（英語の一般名称）と商品の樹形図.
-- The English general name of goods (Description of Goods on the PL and the
-- invoice) was empty on every line unless someone pressed a button. Here:
--   goods_kinds  the general names, once each (Ballpoint Pen …), with their
--                Japanese name, the categories above them (the tree) and the
--                other spellings seen on papers
--   goods_rules  the words of a Japanese name that tell its kind
--   goods_codes  which 品番 is which kind: learnt from packing lists made
--                before (pl), the AI (ai) or a person (hand; it wins)
-- A line written without its name_en gets it by itself: the 品番, then the
-- words of its name, then its series. What is left the AI is asked for when
-- the packing list is made, and is remembered.
create table if not exists public.goods_kinds (
  id         bigint generated always as identity primary key,
  name_en    text not null check (length(btrim(name_en)) between 1 and 120),
  name_ja    text,
  path       text[] not null default '{}',
  aka        text[] not null default '{}',
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid()
);
create unique index if not exists goods_kinds_name on public.goods_kinds (lower(name_en));
create table if not exists public.goods_rules (
  id      bigint generated always as identity primary key,
  rank    integer not null,
  pattern text not null unique,
  kind_id bigint not null references public.goods_kinds (id)
);
create table if not exists public.goods_codes (
  code_key     text primary key,
  family_key   text,
  product_code text not null,
  maker        text,
  jan          text,
  name         text,
  kind_id      bigint not null references public.goods_kinds (id),
  source       text not null default 'ai' check (source in ('pl', 'ai', 'hand')),
  seen         integer not null default 1,
  updated_at   timestamptz not null default now(),
  updated_by   uuid default auth.uid()
);
create index if not exists goods_codes_family on public.goods_codes (family_key);
create index if not exists goods_codes_kind on public.goods_codes (kind_id);
alter table public.goods_kinds enable row level security;
alter table public.goods_rules enable row level security;
alter table public.goods_codes enable row level security;

insert into public.goods_kinds (name_en, name_ja, path, aka) values
  ('Ballpoint Pen', 'ボールペン', '{文房具,筆記具,ボールペン}', '{ball pen,ball-point pen,ballpen}'),
  ('Ballpoint Pen Refill', 'ボールペン替芯', '{文房具,筆記具,替芯,ボールペン替芯}', '{ball pen refill,pen refill}'),
  ('Mechanical Pencil', 'シャープペン', '{文房具,筆記具,シャープペン}', '{mechanical pencils}'),
  ('Pencil Lead', 'シャープ替芯', '{文房具,筆記具,替芯,シャープ替芯}', '{lead core,pencil leads}'),
  ('Pencil', '鉛筆', '{文房具,筆記具,鉛筆}', '{pencil(12in1),pencils}'),
  ('Colored Pencil', '色鉛筆', '{文房具,筆記具,色鉛筆}', '{color pencil}'),
  ('Highlighter', '蛍光ペン', '{文房具,筆記具,マーカー,蛍光ペン}', '{highlighter pen,contour pen}'),
  ('Marker', 'マーカー・サインペン', '{文房具,筆記具,マーカー}', '{maker,marker pen}'),
  ('Brush Pen', '筆ペン', '{文房具,筆記具,筆ペン}', '{}'),
  ('Ink', 'インク', '{文房具,筆記具,インク}', '{}'),
  ('Marker Refill', 'マーカーのカートリッジ', '{文房具,筆記具,替芯,マーカー用カートリッジ}', '{marker cartridge}'),
  ('Drawing Compass', 'コンパス', '{文房具,定規・製図,コンパス}', '{compass}'),
  ('Memo Pad', 'メモ帳', '{文房具,紙製品,メモ帳}', '{notepad,memo}'),
  ('Pencil Grip', '鉛筆グリップ', '{文房具,筆記補助具,鉛筆グリップ}', '{}'),
  ('Writing Aid', '筆記補助具', '{文房具,筆記補助具}', '{}'),
  ('Eraser', '消しゴム', '{文房具,消しゴム}', '{erasers}'),
  ('Correction Tape', '修正テープ', '{文房具,修正用品,修正テープ}', '{}'),
  ('Glue Stick', 'スティックのり', '{文房具,接着用品,のり}', '{}'),
  ('Scissors', 'はさみ', '{文房具,切る道具,はさみ}', '{}'),
  ('Cutter Knife', 'カッターナイフ', '{文房具,切る道具,カッター}', '{wallpaper knife,cutter}'),
  ('Pencil Sharpener', '鉛筆削り', '{文房具,鉛筆削り}', '{}'),
  ('Stapler', 'ホッチキス', '{文房具,とじる道具,ホッチキス}', '{}'),
  ('Ruler', '定規', '{文房具,定規・製図,定規}', '{}'),
  ('Notebook', 'ノート・ルーズリーフ', '{文房具,紙製品,ノート}', '{note book,notebooks}'),
  ('File Folder', 'ファイル・バインダー', '{文房具,ファイル・収納,ファイル}', '{file}'),
  ('Pencil Case', 'ペンケース', '{文房具,ファイル・収納,ペンケース}', '{pen case}'),
  ('Crayon', 'クレヨン', '{文房具,画材,クレヨン}', '{}'),
  ('Metal Toy', 'ミニカー（トミカなど）', '{玩具,ミニカー}', '{metal toys}'),
  ('Toy Cars', 'おもちゃの車', '{玩具,ミニカー}', '{toy car}'),
  ('Toy', '玩具', '{玩具}', '{toys}'),
  ('Display Rack', '陳列台', '{什器,陳列台}', '{}')
on conflict (lower(name_en)) do nothing;

-- The words, tried in the order of rank: what a refill, an eraser or a case
-- is called before the pen it is for.
insert into public.goods_rules (rank, pattern, kind_id)
select v.rank, v.pattern, k.id
  from (values
    (10, '(シャープ(ペン|ペンシル)?用?替?芯(?!径)|シャー芯|鉛筆芯|PENCILLEAD)', 'Pencil Lead'),
    (12, '(替え?芯|リフィル|レフィル|REFILL)', 'Ballpoint Pen Refill'),
    (13, '(ボードマスター.*カートリッジ|マーカー.*カートリッジ)', 'Marker Refill'),
    (14, '(ペンケース|筆箱|筆入|PENCILCASE|PENCASE)', 'Pencil Case'),
    (15, '(鉛筆削|シャープナー|SHARPENER)', 'Pencil Sharpener'),
    (16, '(鉛筆グリップ|ペングリップ|えんぴつグリップ|PENCILGRIP)', 'Pencil Grip'),
    (17, '(もちかた|持ち方|プニュグリップ)', 'Writing Aid'),
    (18, '(消しゴム(?!付|つき)|ケシゴム|イレーザー|ERASER)', 'Eraser'),
    (19, '(修正テープ|CORRECTIONTAPE)', 'Correction Tape'),
    (20, '(スティックのり|テープのり|GLUESTICK)', 'Glue Stick'),
    (22, '(蛍光ペン|蛍光マーカー|マイルドライナー|MILDLINER|プロパス|PROPUS|ジャストフィット|HIGHLIGHTER)', 'Highlighter'),
    (24, '(筆ペン|BRUSHPEN)', 'Brush Pen'),
    (26, '(マーカー|サインペン|プロッキー|PROCKEY|クリッカート|CLICKART|ポスカ|POSCA|マッキー|ボードマスター|マイクロパーム|MICROPERM)', 'Marker'),
    (28, '(機能ペン|多色ボールペン|フォープラスワン|ジェットストリーム|JETSTREAM)', 'Ballpoint Pen'),
    (30, '(シャープ(?!ナー)|シャーペン|ノックペンシル|オレンズ|クリフター|クルトガ|KURUTOGA|デルガード|DELGUARD|MECHANICALPENCIL)', 'Mechanical Pencil'),
    (32, '(ボールペン|BALLPOINT|ゲルインキ|ゲルインク|ローラーゲル|ローラーボール|水性BP|油性BP|アクロ[0-9]|ジュースアップ|シグノ|サラサ|SARASA|エナージェル|ENERGEL|アクロボール|ユニボール|UNI-?BALL)', 'Ballpoint Pen'),
    (33, '(モノグラフ|MONOGRAPH)', 'Mechanical Pencil'),
    (34, '(色鉛筆|色えんぴつ|COLOU?REDPENCIL)', 'Colored Pencil'),
    (36, '(えんぴつ|鉛筆)', 'Pencil'),
    (40, '(ボトルインク|インクボトル|インクカートリッジ|カートリッジインク)', 'Ink'),
    (42, '(はさみ|ハサミ|SCISSORS)', 'Scissors'),
    (43, '(カッターナイフ|カッター)', 'Cutter Knife'),
    (44, '(ホッチキス|ステープラー|STAPLER)', 'Stapler'),
    (45, '(定規|ものさし)', 'Ruler'),
    (45, '(コンパス)', 'Drawing Compass'),
    (46, '(ルーズリーフ|ノートブック|ノート(?!パソコン|PC)|NOTEBOOK)', 'Notebook'),
    (47, '(メモ帳|スクエアメモ|ブロックメモ)', 'Memo Pad'),
    (48, '(プリントファイル|クリ[アヤ]ー?ファイル|クリ[アヤ]ー?ブック|クリ[アヤ]ー?ホルダー|リングファイル|フラットファイル|バインダー)', 'File Folder'),
    (49, '(クレヨン|クレパス)', 'Crayon'),
    (50, '(トミカ|TOMICA|ミニカー)', 'Metal Toy'),
    (52, '(プラレール|おもちゃ|ぬいぐるみ|フィギュア|玩具)', 'Toy')
  ) v(rank, pattern, name_en)
  join public.goods_kinds k on k.name_en = v.name_en
on conflict (pattern) do nothing;

-- A name as the words are looked for in: full and half width alike, no
-- spaces, without the makers that are called 〇〇鉛筆 or 〇〇玩具.
create or replace function public.goods_name_key(p text) returns text
language sql immutable set search_path to '' as $$
  select regexp_replace(regexp_replace(upper(normalize(coalesce(p, ''), NFKC)), '\s', '', 'g'),
                        '(トンボ|三菱|北星)鉛筆|(大阪|東京)玩具', '', 'g')
$$;

-- The kind of goods: (kind, how it is known): hand / pl / ai (the 品番),
-- name (the words of its name), family (its series, when it is all one kind).
create or replace function public.goods_kind_of(p_code text, p_name text)
returns table (kind_id bigint, how text)
language plpgsql stable security definer set search_path to '' as $$
declare
  k text := public.pc_carton_key(p_code);
  f text := public.pc_carton_family(p_code);
  n text := public.goods_name_key(coalesce(nullif(btrim(p_name), ''), p_code));
begin
  if length(k) >= 3 then
    return query select c.kind_id, c.source from public.goods_codes c where c.code_key = k;
    if found then return; end if;
  end if;
  if n <> '' then
    return query select r.kind_id, 'name'::text from public.goods_rules r where n ~ r.pattern order by r.rank, r.id limit 1;
    if found then return; end if;
  end if;
  if length(f) >= 3 then
    return query select min(c.kind_id), 'family'::text from public.goods_codes c
                  where c.family_key = f having count(distinct c.kind_id) = 1;
  end if;
end;
$$;
revoke all on function public.goods_kind_of(text, text) from public, anon, authenticated;

create or replace function public.goods_can_view() returns boolean
language sql stable security definer set search_path to '' as $$
  select public.pc_can_view() or public.packing_ai_can_edit() or public.has_permission('product.view')
$$;
create or replace function public.goods_can_edit() returns boolean
language sql stable security definer set search_path to '' as $$
  select public.pc_can_edit() or public.has_permission('product.manage')
$$;

-- The kind called [p_name] (its name or another spelling), made when new.
create or replace function public.goods_kind_ensure(p_name text, p_name_ja text default null, p_path text[] default null)
returns bigint language plpgsql security definer set search_path to '' as $$
declare
  v_name text := left(btrim(regexp_replace(normalize(coalesce(p_name, ''), NFKC), '\s+', ' ', 'g')), 120);
  v_id bigint;
begin
  if v_name !~ '[A-Za-z]{2}' then
    return null;
  end if;
  select id into v_id from public.goods_kinds
   where lower(name_en) = lower(v_name) or lower(v_name) = any(aka)
   order by lower(name_en) = lower(v_name) desc limit 1;
  if v_id is null then
    insert into public.goods_kinds (name_en, name_ja, path)
    values (v_name, nullif(btrim(coalesce(p_name_ja, '')), ''), coalesce(p_path, '{}'))
    on conflict (lower(name_en)) do nothing returning id into v_id;
    if v_id is null then
      select id into v_id from public.goods_kinds where lower(name_en) = lower(v_name);
    end if;
  end if;
  return v_id;
end;
$$;
revoke all on function public.goods_kind_ensure(text, text, text[]) from public, anon, authenticated;

-- What 品番 are called, kept: [{code, name_en, maker, jan, name}] from [p_source]
-- (pl: a packing list made before, ai, hand). A person's stays over the
-- others, a packing list's over the AI's. How many were kept.
create or replace function public.goods_keep(p jsonb, p_source text)
returns integer language plpgsql security definer set search_path to '' as $$
declare
  e jsonb;
  k text;
  v_kind bigint;
  n integer := 0;
begin
  for e in select value from jsonb_array_elements(coalesce(p, '[]'::jsonb)) limit 3000 loop
    k := public.pc_carton_key(e->>'code');
    continue when k is null or length(k) < 3;
    v_kind := public.goods_kind_ensure(e->>'name_en');
    continue when v_kind is null;
    insert into public.goods_codes as c (code_key, family_key, product_code, maker, jan, name, kind_id, source, seen)
    values (k, public.pc_carton_family(e->>'code'), btrim(e->>'code'), nullif(btrim(coalesce(e->>'maker', '')), ''),
            nullif(regexp_replace(coalesce(e->>'jan', ''), '[^0-9]', '', 'g'), ''), nullif(btrim(coalesce(e->>'name', '')), ''),
            v_kind, p_source, greatest(coalesce((e->>'seen')::integer, 1), 1))
    on conflict (code_key) do update set
      kind_id = case when array_position(array['ai', 'pl', 'hand'], p_source) >= array_position(array['ai', 'pl', 'hand'], c.source)
                     then excluded.kind_id else c.kind_id end,
      source = case when array_position(array['ai', 'pl', 'hand'], p_source) >= array_position(array['ai', 'pl', 'hand'], c.source)
                    then p_source else c.source end,
      maker = coalesce(c.maker, excluded.maker), jan = coalesce(c.jan, excluded.jan), name = coalesce(c.name, excluded.name),
      seen = c.seen + 1, updated_at = now(), updated_by = auth.uid();
    n := n + 1;
  end loop;
  return n;
end;
$$;
revoke all on function public.goods_keep(jsonb, text) from public, anon, authenticated;

create or replace function public.goods_learn(p jsonb)
returns integer language plpgsql security definer set search_path to '' as $$
begin
  if not (public.goods_can_edit() or public.packing_ai_can_edit()) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  return public.goods_keep(p->'items', case when p->>'source' = 'pl' then 'pl' else 'ai' end);
end;
$$;

-- A line without its English name gets it by itself; never stops a line
-- from being written.
create or replace function public.goods_line_name() returns trigger
language plpgsql security definer set search_path to '' as $$
begin
  if nullif(btrim(coalesce(new.name_en, '')), '') is null then
    begin
      select k.name_en into new.name_en
        from public.goods_kind_of(new.product_code, new.name) x join public.goods_kinds k on k.id = x.kind_id limit 1;
    exception when others then
      new.name_en := null;
    end;
  end if;
  return new;
end;
$$;
revoke all on function public.goods_line_name() from public, anon, authenticated;
create or replace trigger goods_line_name before insert or update of name_en, name, product_code on public.pc_lines
  for each row execute function public.goods_line_name();
create or replace trigger goods_line_name before insert or update of name_en, name, product_code on public.pc_order_lines
  for each row execute function public.goods_line_name();

-- The names set on lines (the AI's, when the packing list is made) are kept
-- by 品番 too, so they are not asked for again.
create or replace function public.pc_lines_name_en(p jsonb)
returns integer language plpgsql security definer set search_path to '' as $$
declare
  e jsonb;
  v integer := 0;
  l record;
begin
  if not (public.pc_can_edit() or public.packing_ai_can_edit()) then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  for e in select * from jsonb_array_elements(coalesce(p, '[]'::jsonb)) loop
    update public.pc_lines set name_en = nullif(btrim(coalesce(e->>'name_en', '')), ''), updated_at = now()
     where id = nullif(e->>'id', '')::bigint
    returning product_code, maker, coalesce(jan_code, jan_found) as jan, name, name_en into l;
    if found then
      v := v + 1;
      if l.name_en is not null then
        perform public.goods_keep(jsonb_build_array(jsonb_build_object('code', l.product_code, 'maker', l.maker, 'jan', l.jan,
                                                                       'name', l.name, 'name_en', l.name_en)), 'ai');
      end if;
    end if;
  end loop;
  return v;
end;
$$;

-- The tree: the kinds with the categories above them, and every product of
-- the orders, the product master and (past: true) the packing lists before.
-- A product of the master that has its own category keeps that one.
create or replace function public.goods_tree()
returns jsonb language plpgsql stable security definer set search_path to '' as $$
begin
  if not public.goods_can_view() then
    raise exception 'not permitted: product.view required';
  end if;
  return jsonb_build_object(
    'kinds', coalesce((select jsonb_agg(jsonb_build_object('id', k.id, 'name_en', k.name_en, 'name_ja', k.name_ja, 'path', to_jsonb(k.path))
                                        order by k.path, k.name_en) from public.goods_kinds k), '[]'::jsonb),
    'goods', coalesce((
      with raw as (
        select coalesce(nullif(public.pc_carton_key(l.product_code), ''), coalesce(l.jan_code, l.jan_found)) as key,
               l.product_code as code, coalesce(l.jan_code, l.jan_found) as jan, l.maker, l.name, null::bigint as category_id,
               1 as pri, l.case_id, l.id
          from public.pc_lines l join public.pc_cases c on c.id = l.case_id and c.removed_at is null
         where not l.removed
        union all
        select coalesce(nullif(public.pc_carton_key(x.code), ''), p.jan_code), x.code, p.jan_code, p.maker, p.name, p.category_id, 2, null, p.id
          from public.products p
          left join lateral (select l.product_code as code from public.pc_lines l
                              where coalesce(l.jan_code, l.jan_found) = p.jan_code and l.product_code is not null limit 1) x on true
        union all
        select g.code_key, g.product_code, g.jan, g.maker, g.name, null, 3, null, 0 from public.goods_codes g
      ), one as (
        select r.key, (array_agg(r.code order by r.pri, r.id desc) filter (where r.code is not null))[1] as code,
               (array_agg(r.jan order by r.pri, r.id desc) filter (where r.jan is not null))[1] as jan,
               (array_agg(r.maker order by r.pri, r.id desc) filter (where r.maker is not null))[1] as maker,
               (array_agg(r.name order by r.pri, r.id desc) filter (where r.name is not null))[1] as name,
               max(r.category_id) as category_id, count(distinct r.case_id) as cases, bool_and(r.pri = 3) as past
          from raw r where r.key is not null and r.key <> '' and coalesce(r.name, '') !~ '(内金|運賃|送料|値引)' group by r.key
      )
      select jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
               'key', o.key, 'code', o.code, 'jan', o.jan, 'maker', o.maker, 'name', o.name, 'kind_id', k.kind_id, 'how', k.how,
               'path', case when o.category_id is not null then to_jsonb(public.product_category_path(o.category_id)) end,
               'cases', nullif(o.cases, 0), 'past', case when o.past then true end))
               order by o.maker nulls last, o.code nulls last, o.key)
        from one o left join lateral public.goods_kind_of(o.code, o.name) k on true), '[]'::jsonb));
end;
$$;

-- One product: what it is, its carton, weight and size, where it is ordered,
-- which catalogs have it.
create or replace function public.goods_get(p_key text)
returns jsonb language plpgsql stable security definer set search_path to '' as $$
declare
  v_key text := coalesce(public.pc_carton_key(p_key), '');
  v jsonb;
  v_jan text;
  v_code text;
begin
  if not public.goods_can_view() then
    raise exception 'not permitted: product.view required';
  end if;
  select x into v from jsonb_array_elements(public.goods_tree()->'goods') x
   where x->>'key' = v_key or x->>'jan' = v_key order by x->>'key' = v_key desc limit 1;
  if v is null then
    return null;
  end if;
  v_jan := v->>'jan';
  v_code := v->>'code';
  return jsonb_strip_nulls(v || jsonb_build_object(
    'kind', (select jsonb_build_object('id', k.id, 'name_en', k.name_en, 'name_ja', k.name_ja, 'path', to_jsonb(k.path))
               from public.goods_kinds k where k.id = (v->>'kind_id')::bigint),
    'pl_seen', (select c.seen from public.goods_codes c where c.code_key = v->>'key' and c.source = 'pl'),
    'carton', (select jsonb_build_object('pcs', f.pcs_per_carton, 'l', f.l_cm, 'w', f.w_cm, 'h', f.h_cm, 'kg', f.kg, 'source', f.source)
                 from public.pc_carton_facts f where f.code_key = v->>'key'),
    'known', (select jsonb_build_object('weight_g', n.weight_g, 'width_mm', n.width_mm, 'depth_mm', n.depth_mm, 'height_mm', n.height_mm,
                                        'size_text', n.size_text, 'source_url', n.source_url)
                from public.product_knowledge n
               where not n.archived and (n.code_key = public.pc_code_key(v_code) and length(n.code_key) >= 3 or n.jan = v_jan)
               order by n.verified desc, n.weight_g is null, n.updated_at desc limit 1),
    'cases', (select jsonb_agg(jsonb_build_object('case_id', q.case_id, 'order_id', q.order_id, 'order_no', q.order_no,
                                                  'supplier', q.supplier_name, 'made_on', q.made_on, 'qty', q.qty)
                               order by q.made_on desc, q.case_id desc)
                from (select c.id as case_id, c.order_id, o.order_no, c.supplier_name, c.created_at::date as made_on,
                             sum(coalesce(l.confirmed_qty, l.reply_qty, l.wished_qty)) as qty
                        from public.pc_lines l
                        join public.pc_cases c on c.id = l.case_id and c.removed_at is null
                        left join public.pc_orders o on o.id = c.order_id
                       where not l.removed and (public.pc_carton_key(l.product_code) = v->>'key'
                                                or (v_jan is not null and coalesce(l.jan_code, l.jan_found) = v_jan))
                       group by 1, 2, 3, 4, 5 order by 5 desc limit 30) q),
    'catalogs', (select jsonb_agg(jsonb_build_object('name', c.name, 'maker', c.maker, 'page', e.page_number, 'url', c.url))
                   from (select e.* from public.jan_catalog_entries e where e.jan = v_jan limit 8) e
                   join public.jan_catalogs c on c.id = e.catalog_id and c.hidden_at is null)));
end;
$$;

-- A person says what a product is: {code, maker, jan, name, kind_id} or a new
-- kind {name_en, name_ja, path}. Its lines are put right with it.
create or replace function public.goods_set(p jsonb)
returns bigint language plpgsql security definer set search_path to '' as $$
declare
  k text := public.pc_carton_key(p->>'code');
  v_kind bigint := nullif(p->>'kind_id', '')::bigint;
  v_name text;
begin
  if not public.goods_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  if k is null or length(k) < 3 then
    raise exception 'goods_code_required';
  end if;
  if v_kind is null then
    v_kind := public.goods_kind_ensure(p->>'name_en', p->>'name_ja',
      (select array_agg(btrim(x)) from jsonb_array_elements_text(case when jsonb_typeof(p->'path') = 'array' then p->'path' else '[]'::jsonb end) x
        where btrim(x) <> ''));
  end if;
  select name_en into v_name from public.goods_kinds where id = v_kind;
  if v_name is null then
    raise exception 'goods_name_required';
  end if;
  perform public.goods_keep(jsonb_build_array(p || jsonb_build_object('name_en', v_name)), 'hand');
  update public.pc_lines set name_en = v_name, updated_at = now()
   where public.pc_carton_key(product_code) = k and name_en is distinct from v_name;
  update public.pc_order_lines set name_en = v_name
   where public.pc_carton_key(product_code) = k and name_en is distinct from v_name;
  return v_kind;
end;
$$;

-- A kind put right: its English and Japanese names, the categories above it.
-- Lines carrying the old name follow.
create or replace function public.goods_kind_set(p jsonb)
returns boolean language plpgsql security definer set search_path to '' as $$
declare
  v_id bigint := (p->>'id')::bigint;
  v_old text;
  v_new text := left(btrim(regexp_replace(coalesce(p->>'name_en', ''), '\s+', ' ', 'g')), 120);
begin
  if not public.goods_can_edit() then
    raise exception 'not permitted: purchase_order.manage required';
  end if;
  select name_en into v_old from public.goods_kinds where id = v_id for update;
  if v_old is null or v_new !~ '[A-Za-z]{2}' then
    raise exception 'goods_name_required';
  end if;
  if exists (select 1 from public.goods_kinds where id <> v_id and lower(name_en) = lower(v_new)) then
    raise exception 'goods_name_taken';
  end if;
  update public.goods_kinds
     set name_en = v_new, name_ja = nullif(btrim(coalesce(p->>'name_ja', '')), ''),
         path = coalesce((select array_agg(btrim(x) order by o) from jsonb_array_elements_text(coalesce(p->'path', '[]'::jsonb)) with ordinality t(x, o)
                           where btrim(x) <> ''), '{}'),
         aka = case when lower(v_old) <> lower(v_new) and not lower(v_old) = any(aka) then aka || lower(v_old) else aka end
   where id = v_id;
  if v_old <> v_new then
    update public.pc_lines set name_en = v_new, updated_at = now() where name_en = v_old;
    update public.pc_order_lines set name_en = v_new where name_en = v_old;
  end if;
  return true;
end;
$$;

do $$
declare f text;
begin
  foreach f in array array['goods_can_view()', 'goods_can_edit()', 'goods_learn(jsonb)', 'goods_tree()', 'goods_get(text)',
                           'goods_set(jsonb)', 'goods_kind_set(jsonb)', 'pc_lines_name_en(jsonb)'] loop
    execute 'revoke all on function public.' || f || ' from public, anon';
    execute 'grant execute on function public.' || f || ' to authenticated, service_role';
  end loop;
end $$;
