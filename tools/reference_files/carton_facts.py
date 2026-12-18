"""箱の実績 (0289): the packing lists of step ⑦ read for each 品番's carton —
how many pieces went in one carton (入数), its size (cm) and weight (kg) —
printed as SQL for public.pc_carton_facts (run it in the database).

  python -I tools/reference_files/carton_facts.py 参考ファィル/ステップ⑦ > facts.sql

Only cartons holding one product say its 入数; the size and the 入数 most
often seen are kept. Nothing of the files is written to the repository.
"""
import glob, json, re, sys, unicodedata, statistics as st
from collections import Counter, defaultdict

import openpyxl


def key(v):
    return re.sub(r'[^A-Z0-9]', '', unicodedata.normalize('NFKC', str(v or '')).upper())


def num(v):
    if v is None: return None
    if isinstance(v,(int,float)): return float(v)
    m = re.search(r'-?\d+(?:\.\d+)?', str(v).replace(',', ''))
    return float(m.group()) if m else None
def dims(v):
    if v is None: return None
    xs = re.findall(r'\d+(?:\.\d+)?', str(v))
    return [float(x) for x in xs[:3]] if len(xs) >= 3 else None
def boxcount(no, qty):
    q = num(qty)
    if q and q >= 1: return int(q)
    m = re.match(r'\s*(\d+)\s*[-~～]\s*(\d+)', str(no or ''))
    return int(m.group(2)) - int(m.group(1)) + 1 if m else 1
def read_pls(folder):
  out = []
  for f in sorted(glob.glob(folder + '/*PL*.xlsx')):
      wb = openpyxl.load_workbook(f, data_only=True, read_only=True)
      for ws in wb.worksheets:
          rows = list(ws.iter_rows(values_only=True))
          hi = next((i for i, r in enumerate(rows[:15]) if any(re.search(r'箱番号|箱号', str(c or '')) for c in r)), None)
          if hi is None: continue
          h = [str(c or '').strip() for c in rows[hi]]
          def col(*pats, avoid=None):
              for j, x in enumerate(h):
                  if any(re.search(p, x) for p in pats) and not (avoid and re.search(avoid, x)): return j
          cNo = col(r'箱番号|箱号'); cBoxes = col(r'^箱量$|^箱数$')
          cCode = col(r'品番|型番|型号'); cQty = col(r'合計数量', r'^数量$', r'PCS数')
          cSize = col(r'サイズ|縦×横|長さ×幅|长.*宽'); cL = col(r'^长'); cW = col(r'^宽'); cH = col(r'^高')
          cKg = col(r'单箱重量|重量（1箱）|^重量|实重量|実重量', avoid=r'合計|体积|计费|分重量|均重')
          boxes = []
          cur = None
          for r in rows[hi+1:]:
              r = list(r) + [None]*40
              no = r[cNo] if cNo is not None else None
              if no not in (None, '') and re.search(r'\d', str(no)):
                  d = dims(r[cSize]) if cSize is not None else None
                  if d is None and None not in (cL, cW, cH): d = [num(r[cL]), num(r[cW]), num(r[cH])]
                  cur = {'n': boxcount(no, r[cBoxes] if cBoxes is not None else None), 'dims': d,
                         'kg': num(r[cKg]) if cKg is not None else None, 'items': []}
                  boxes.append(cur)
              if cur is not None and cCode is not None and r[cCode] not in (None, ''):
                  cur['items'].append((str(r[cCode]).strip(), num(r[cQty]) if cQty is not None else None))
          boxes = [b for b in boxes if b['dims'] and all(b['dims'])]
          if boxes:
              out.append({'file': f.split('/')[-1][:8], 'sheet': ws.title, 'boxes': boxes})
          break
  return out


def carton_facts(data):
    by = defaultdict(list)
    for s in data:
        for b in s['boxes']:
            items = [(c, q) for c, q in b['items'] if key(c) and q]
            if len(items) != 1 or not b['dims']: continue   # one product in the carton: its 入数
            c, q = items[0]
            d = sorted(b['dims'], reverse=True)
            if max(d) > 120 or q <= 0: continue
            # A row of several cartons gives the quantity of them all.
            pcs = round(q / max(b['n'], 1))
            if pcs <= 0: continue
            by[key(c)].append({'code': c, 'pcs': pcs, 'dims': d, 'kg': b['kg']})
    out = []
    for k, xs in by.items():
        pcs = Counter(x['pcs'] for x in xs).most_common(1)[0][0]
        same = [x for x in xs if x['pcs'] == pcs]
        dims = Counter(tuple(x['dims']) for x in same).most_common(1)[0][0]
        kgs = [x['kg'] for x in same if x['kg']]
        out.append({'code_key': k, 'product_code': xs[0]['code'], 'pcs_per_carton': pcs, 'l': dims[0], 'w': dims[1], 'h': dims[2],
                    'kg': round(st.median(kgs), 2) if kgs else None, 'seen': len(xs)})

    return out


def sql(facts):
    q = lambda v: 'null' if v is None else ("'" + str(v).replace("'", "''") + "'" if isinstance(v, str) else str(v))
    rows = ',\n'.join(
        f"(public.pc_carton_key({q(f['product_code'])}), public.pc_carton_family({q(f['product_code'])}), {q(f['product_code'])}, "
        f"{f['pcs_per_carton']}, {f['l']}, {f['w']}, {f['h']}, {q(f['kg'])}, {f['seen']}, 'PL実績（参考ファィル）')"
        for f in facts)
    return ("insert into public.pc_carton_facts (code_key, family_key, product_code, pcs_per_carton, l_cm, w_cm, h_cm, kg, seen, source)\n"
            f"values\n{rows}\n"
            "on conflict (code_key) do update set family_key = excluded.family_key, product_code = excluded.product_code,\n"
            "  pcs_per_carton = excluded.pcs_per_carton, l_cm = excluded.l_cm, w_cm = excluded.w_cm, h_cm = excluded.h_cm,\n"
            "  kg = excluded.kg, seen = excluded.seen, source = excluded.source, updated_at = now();\n")


if __name__ == '__main__':
    print(sql(carton_facts(read_pls(sys.argv[1]))))
