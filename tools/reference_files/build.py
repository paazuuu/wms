# Sorts the reference files into deals, each with the papers it should
# have and the ones missing. Writes plan.json (what goes where).
import sys, json, subprocess, collections, itertools
sys.path.insert(0, sys.argv[1])
from load import *

def num(v):
    try: return float(nf(v).replace(',', ''))
    except Exception: return None

def text_keys(p):
    t = subprocess.run(['pdftotext', '-layout', p, '-'], capture_output=True, text=True).stdout
    out = []
    for line in t.splitlines():
        ks = item_keys(re.findall(r'[A-Za-z0-9][A-Za-z0-9.\-]{3,}', line))
        if ks: out.append(ks)
    return out

def sheet_items(p, qty_words=('発注数量', '注文数', '数量', '売上数', '個数', '注文数合計', '回答', '出荷')):
    out = []
    for sh in rows(p):
        hi = next((i for i, r in enumerate(sh[:15]) if sum(1 for c in r if c is not None) >= 3 and
                   any(re.search(r'品番|コード|JAN|商品', nf(c)) for c in r if c)), None)
        if hi is None: continue
        hdr = [nf(c) for c in sh[hi]]
        cq = next((i for i, h in enumerate(hdr) if any(w in h for w in qty_words)), None)
        for r in sh[hi + 1:]:
            r = list(r) + [None] * (len(hdr) - len(r))
            ks = item_keys([c for i, c in enumerate(r) if i < len(hdr) and re.search(r'品番|コード|JAN|商品$', hdr[i])])
            if ks: out.append((ks, num(r[cq]) if cq is not None else None, r, hdr))
    return out

# ---- 仕入 ----
orders = []
for p in files('ステップ①'):
    its = sheet_items(p)
    orders.append(dict(kind='order', path=p, day=day(p), sup=supplier(p), items=[k for k, *_ in its],
                       qty=[q for _, q, *_ in its], codes=set(), answers=[], notes=[], bills=[], pays=[]))

answers = []
for step in ('ステップ②', 'ステップ③'):
    for p in files(step):
        its = [k for k, *_ in sheet_items(p)] if p.endswith('.xlsx') else text_keys(p)
        codes = set()
        if p.endswith('.xlsx'):
            for sh in rows(p):
                for r in sh:
                    for c in r:
                        m = re.fullmatch(r'【?(\d{1,2}[A-Z])】?', nf(c).strip()) if c else None
                        if m: codes.add(m[1])
        answers.append(dict(path=p, day=day(p), sup=supplier(p), items=its, codes=codes, fix=step == 'ステップ③'))
mails = files('ステップ④')

def overlap(a, b):
    ka = set().union(*a) if a else set()
    return sum(1 for ks in b if ks & ka)

for a in answers:
    same = [o for o in orders if o['sup'] == a['sup'] and o['day'] == a['day']]
    cands = [(overlap(o['items'], a['items']), o) for o in (same or [o for o in orders if o['sup'] == a['sup'] and o['day']
             and a['day'] and 0 <= (a['day'] - o['day']).days <= 10])]
    if same: cands = [(max(h, 99), o) for h, o in cands]
    cands = [(h, o) for h, o in cands if h >= max(2, 0.2 * min(len(a['items']), len(o['items'])))]
    # Several orders in one answer (「AとB注文回答」「（合計）」) → all of them.
    named = [int(x) for x in re.findall(r'(\d{8})', os.path.basename(a['path']))]
    a['orders'] = []
    for h, o in sorted(cands, key=lambda x: -x[0]):
        same_day = int(o['day'].strftime('%Y%m%d')) in named
        if same_day or not a['orders'] or h >= 0.5 * len(o['items']):
            a['orders'].append(o)
    for o in orders:  # orders its file name names (「20260918と20260924注文回答」)
        if o['sup'] == a['sup'] and o['day'] and int(o['day'].strftime('%Y%m%d')) in named and o not in a['orders']:
            a['orders'].append(o)
    for o in a['orders']:
        o['answers'].append(a)
        o['codes'] |= a['codes']

# An answer with no order file: a deal of its own (its order is the paper missing).
for a in answers:
    if not a['orders'] and not a['fix']:
        o = dict(kind='answer_only', path=None, day=a['day'], sup=a['sup'], items=a['items'], qty=[None] * len(a['items']),
                 codes=set(a['codes']), answers=[a], notes=[], bills=[], pays=[])
        orders.append(o)
        a['orders'] = [o]
for a in answers:  # a corrected answer with no order: with the answer of its day
    if not a['orders']:
        same = [o for o in orders if o['sup'] == a['sup'] and o['day'] == a['day']]
        if same:
            a['orders'] = same[:1]; same[0]['answers'].append(a)

notes = []
for p in files('ステップ⑥'):
    its = sheet_items(p, ('数量', '売上数', '個数'))
    amount = 0.0
    for ks, q, r, hdr in its:
        ca = next((i for i, h in enumerate(hdr) if h in ('売上金額', '金額')), None)
        cp = next((i for i, h in enumerate(hdr) if h in ('売上単価',)), None)
        if ca is not None and num(r[ca]) is not None: amount += num(r[ca])
        elif cp is not None and q and num(r[cp]): amount += q * num(r[cp])
    lines = []
    for ks, q, r, hdr in its:
        code = None
        for i, h in enumerate(hdr):
            if '備考' in h and r[i]:
                m = re.search(r'(\d{1,2}[A-Z])\s*$', nf(r[i]))
                if m: code = m[1]
        lines.append((ks, q or 0, code))
    notes.append(dict(path=p, day=day(p), sup=supplier(p), lines=lines, amount=round(amount), orders=[], bills=[]))

# Each delivered line to an order: by the supplier's order mark (注番) when
# it has one, else the oldest order (by then) that still waits for it.
left = {}
for o in orders:
    for i, (ks, q) in enumerate(zip(o['items'], o['qty'])):
        left[(id(o), i)] = q if q else 10**9
for n in sorted(notes, key=lambda n: n['day']):
    got = collections.Counter()
    for ks, q, code in n['lines']:
        os_ = [o for o in orders if o['sup'] == n['sup'] and o['day'] and o['day'] <= n['day']]
        if code:
            byc = [o for o in os_ if code in o['codes']]
            if byc:
                got[id(byc[0])] += 1
                continue
        best = None
        for o in sorted(os_, key=lambda o: o['day']):
            for i, oks in enumerate(o['items']):
                if ks & oks and left[(id(o), i)] > 0:
                    best = (o, i); break
            if best: break
        if not best:
            for o in sorted(os_, key=lambda o: o['day'], reverse=True):
                if any(ks & oks for oks in o['items']):
                    best = (o, None); break
        if best:
            o, i = best
            if i is not None: left[(id(o), i)] -= q
            got[id(o)] += 1
    for o in orders:
        h = got.get(id(o), 0)
        if h >= 2 or (h and h >= 0.2 * len(n['lines'])):
            n['orders'].append(o); o['notes'].append(n)

# ---- 請求・振込 ----
bills, pays = [], []
for p in files('ステップ⑤'):
    b = os.path.basename(p)
    rec = dict(path=p, day=day(p), sup=supplier(p), amount=money(b), notes=[], pays=[], bills=[],
               rest='残金' in b, refund='返金' in b)
    (pays if '振込' in b else bills).append(rec)
    if '請求書' in nf(b) and '納品明細' in nf(b):  # a bill that is a delivery note too
        rec['self_note'] = True

def near(a, b):
    return abs(a - b) <= max(10, abs(b) * 0.0005)

for b in sorted(bills, key=lambda x: x['day']):
    if b['amount'] is None or b['amount'] <= 0: continue
    # A bill can come a few days before the note it bills (sent with the goods).
    near_day = lambda n: (n['day'] - b['day']).days <= 10
    every = sorted([n for n in notes if n['sup'] == b['sup'] and near_day(n)], key=lambda n: n['day'])
    ns = [n for n in every if not n['bills']]
    found = None
    for i in range(len(ns)):
        for j in range(i + 1, len(ns) + 1):
            s = sum(n['amount'] for n in ns[i:j])
            if any(near(s * r, b['amount']) for r in (1.1, 1.0)): found = ns[i:j]; break
        if found: break
    if not found:
        for k in (1, 2, 3):
            for combo in itertools.combinations(ns[-12:], k):
                s = sum(n['amount'] for n in combo)
                if any(near(s * r, b['amount']) for r in (1.1, 1.0)): found = list(combo); break
            if found: break
    if not found:  # billed again (a refund usually follows)
        for k in (1, 2):
            for combo in itertools.combinations(every[-12:], k):
                s = sum(n['amount'] for n in combo)
                if any(near(s * r, b['amount']) for r in (1.1, 1.0)): found = list(combo); break
            if found: break
    for n in found or []:
        n['bills'].append(b); b['notes'].append(n)
    if b.get('self_note'):
        # 大阪玩具: the bill lists what it delivered; the notes of that supplier up to then.
        for n in every:
            if n['day'] <= b['day'] and b not in n['bills']: n['bills'].append(b); b['notes'].append(n)

for p in pays:
    cands = [b for b in bills if b['sup'] == p['sup'] and b['amount'] and -7 <= (p['day'] - b['day']).days <= 30]
    one = [b for b in cands if b['amount'] == p['amount'] and not b['pays']]
    if one:
        b = min(one, key=lambda b: abs((p['day'] - b['day']).days)); b['pays'].append(p); p['bills'].append(b); continue
    pos = [b for b in cands if b['amount'] > 0 and not b['pays']]
    hit = None
    for k in (2, 3):
        for combo in itertools.combinations(pos, k):
            if sum(b['amount'] for b in combo) == p['amount']: hit = combo; break
        if hit: break
    if not hit and p['rest']:
        hit = [b for b in pos if b['amount'] > p['amount']][:1]
    for b in hit or []:
        b['pays'].append(p); p['bills'].append(b)
# A refund bill: with the bill it refunds (same amount, same supplier).
for b in bills:
    if b['refund']:
        orig = [x for x in bills if x['sup'] == b['sup'] and x['amount'] == -b['amount'] and x is not b]
        b['bills'] = orig

for o in orders:
    o['bills'] = list({id(b): b for n in o['notes'] for b in n['bills']}.values())
    o['pays'] = list({id(p): p for b in o['bills'] for p in b['pays']}.values())
    for b in o['bills']:  # refunds of its bills
        o['bills'] += [r for r in bills if r['refund'] and b in r['bills'] and r not in o['bills']]

# ---- 売上・輸出 ----
sales = {}
def deal(amount, d):
    for k, v in sales.items():
        if k == amount: return v
    v = sales[amount] = dict(amount=amount, day=d, party=None, files=collections.defaultdict(list))
    return v
for step in ('ステップ⑦', 'ステップ⑨'):
    for p in files(step):
        b = os.path.basename(p)
        if '手続きの書類' in p: continue
        if 'BILL OF LADING' in b.upper():
            continue
        a = money(b)
        if a is None: continue
        d = deal(a, day(p))
        d['day'] = min(d['day'], day(p)) if d['day'] and day(p) else (d['day'] or day(p))
        m = re.search(r'(柏林|贝塔乐)', b)
        if m: d['party'] = m[1]
        u = nf(b).upper()
        if '輸出許可' in b: d['files']['輸出許可通知書'].append(p)
        elif '請求書' in b: d['files']['請求書'].append(p)
        else:
            if 'PL' in u: d['files']['PL'].append(p)
            if 'INV' in u or 'IV+' in u: d['files']['INV'].append(p)
# A permit's amount a little off the INV, or its day well after: one deal.
for a, d in list(sales.items()):
    if set(d['files']) == {'輸出許可通知書'}:
        near_ = [x for x in sales.values() if x is not d and '輸出許可通知書' not in x['files']
                 and abs(x['amount'] - a) <= max(2000, a * 0.001)]
        if len(near_) == 1:
            near_[0]['files']['輸出許可通知書'] += d['files']['輸出許可通知書']
            near_[0].setdefault('notes', []).append(f'輸出許可通知書の金額 {a:,} は INV {near_[0]["amount"]:,} と {a - near_[0]["amount"]:+,} 円の差')
            del sales[a]
# B/L: in the permit's folder.
for p in files('ステップ⑨'):
    if 'BILL OF LADING' in os.path.basename(p).upper():
        folder = os.path.dirname(p)
        for d in sales.values():
            if any(os.path.dirname(x) == folder for x in d['files'].get('輸出許可通知書', [])):
                d['files']['B/L'].append(p)

# ---- 案件の流れ: 正式発注のメール（④）、PL・INV（⑦⑨）を注文へ ----
import email, email.header, email.utils
mail_links = {}
for p in mails:
    m = email.message_from_file(open(p, encoding='utf-8', errors='replace'))
    when = email.utils.parsedate_to_datetime(m['Date']).date() if m['Date'] else None
    text = ''
    for part in m.walk():
        if part.get_content_type() == 'text/plain':
            text += part.get_payload(decode=True).decode(part.get_content_charset() or 'utf-8', 'replace')
    subj = str(email.header.make_header(email.header.decode_header(m['Subject'] or '')))
    own = text.split('\n> ')[0] if '\n> ' in text else text  # what was written, not what is quoted
    sup = supplier(text)
    toks = {key(t) for t in re.findall(r'[A-Za-z][A-Za-z0-9\-]{2,}\d[A-Za-z0-9\-]*', subj + ' ' + own) if len(key(t)) >= 4}
    best = None
    for o in orders:
        if not o['day'] or not when or o['day'] > when: continue
        if sup and o['sup'] != sup: continue
        ks = {k[1:] for its in o['items'] for k in its if k.startswith('C')}
        if any(t in k for t in toks for k in ks):
            if best is None or o['day'] > best['day']: best = o
    if best:
        best.setdefault('mails', []).append(p)
        mail_links[p] = best['path'] or best['answers'][0]['path']

def pl_keys(p):
    out = set()
    for sh in rows(p):
        hi = next((i for i, r in enumerate(sh[:15]) if any(c and re.search(r'品番|JAN|货号|型号', nf(c)) for c in r)), None)
        if hi is None: continue
        hdr = [nf(c) for c in sh[hi]]
        for r in sh[hi + 1:]:
            r = list(r) + [None] * (len(hdr) - len(r))
            for i, h in enumerate(hdr):
                if re.search(r'品番|JAN|货号|型号', h) and r[i]:
                    out |= {k for k in item_keys([r[i]]) if k[0] in 'CJ'}
    return out

note_by_path = {n['path']: n for n in notes}
for d in sales.values():
    pls = [p for k in ('PL', 'INV') for p in d['files'].get(k, []) if p.endswith('.xlsx')]
    keys = set()
    for p in dict.fromkeys(pls): keys |= pl_keys(p)
    d['keys'] = len(keys)
    d['orders'] = []
    if not keys or not d['day']: continue
    for o in orders:
        if not o['day'] or o['day'] > d['day']: continue
        # What had come of the order by then (its delivery notes), by 品番 and JAN.
        came = [n for n in o['notes'] if n['day'] and n['day'] <= d['day']]
        got = set()
        for its in o['items']:
            if any(its & ks for n in came for ks, *_ in n['lines']): got |= its
        hit = len({k for k in keys if k in got})
        if hit >= 3 or (hit and hit >= 0.2 * len(keys)):
            d['orders'].append((o, hit))
    for o, h in d['orders']:
        o.setdefault('sales', []).append(d)

json.dump(dict(
    orders=[dict(kind=o.get('kind', 'order'), path=o['path'], day=str(o['day']), sup=o['sup'], codes=sorted(o['codes']),
                 answers=[a['path'] for a in o['answers']], notes=[n['path'] for n in o['notes']],
                 bills=[b['path'] for b in o['bills']], pays=[p['path'] for p in o['pays']],
                 mails=o.get('mails', []), sales=[d['amount'] for d in o.get('sales', [])]) for o in orders],
    lone_answers=[a['path'] for a in answers if not a['orders']],
    mails=[p for p in mails if p not in mail_links],
    lone_notes=[n['path'] for n in notes if not n['orders']],
    lone_bills=[b['path'] for b in bills if not any(b in o['bills'] for o in orders)],
    lone_pays=[p['path'] for p in pays if not any(p in o['pays'] for o in orders)],
    bill_notes={b['path']: [n['path'] for n in b['notes']] for b in bills},
    pay_bills={p['path']: [b['path'] for b in p['bills']] for p in pays},
    sales=[dict(amount=d['amount'], day=str(d['day']), party=d['party'], files={k: v for k, v in d['files'].items()},
                notes=d.get('notes', []), keys=d.get('keys', 0),
                orders=[(o['path'] or o['answers'][0]['path'], str(o['day']), o['sup'], h) for o, h in d.get('orders', [])])
           for d in sorted(sales.values(), key=lambda d: d['day'])],
    mail_links=mail_links,
), open(sys.argv[2], 'w'), ensure_ascii=False, indent=1)
