# Reads the reference files: orders (①), answers (②③④), bills and
# transfers (⑤), delivery notes (⑥), and the export side (⑦⑨).
import os, re, unicodedata, datetime, openpyxl, warnings
warnings.filterwarnings('ignore')
ROOT = '/home/user/wms/参考ファィル'
nf = lambda s: unicodedata.normalize('NFKC', str(s or ''))
key = lambda s: re.sub(r'[^A-Z0-9]', '', nf(s).upper())

SUP = [('echomind', ['echomind', 'エコーマインド']), ('新東光', ['新東光']), ('大阪玩具', ['大阪玩具']),
       ('fordec', ['fordec']), ('マルク', ['マルク'])]
def supplier(name):
    n = nf(name).lower()
    for k, words in SUP:
        if any(w.lower() in n for w in words): return k
    return None

def day(s):
    m = re.match(r'(\d{8})', os.path.basename(s))
    return datetime.date(int(m[1][:4]), int(m[1][4:6]), int(m[1][6:8])) if m else None

def money(name):
    m = re.search(r'[_₋＿\-−](-?[\d,]{3,})[_₋＿\-−]', nf(name))
    return int(m[1].replace(',', '')) if m else None

def rows(p):
    wb = openpyxl.load_workbook(p, data_only=True, read_only=True)
    out = []
    for ws in wb.worksheets:
        out.append([list(r) for r in ws.iter_rows(values_only=True)])
    return out

def item_keys(cells):
    """Keys an item can be known by: JANs, codes, long digit runs."""
    ks = set()
    for c in cells:
        if c is None: continue
        s = nf(c).strip()
        if isinstance(c, float) and c.is_integer(): s = str(int(c))
        k = key(s)
        if not k: continue
        if re.fullmatch(r'\d{13}', k): ks.add('J' + k); ks.add('D' + k[-6:])
        elif re.fullmatch(r'\d{6,12}', k): ks.add('D' + k[-6:])
        elif re.search(r'[A-Z]', k) and re.search(r'\d', k) and len(k) >= 4: ks.add('C' + k)
        for d in re.findall(r'\d{6,}', s.replace('-', '')):
            if len(d) <= 7: ks.add('D' + d[-6:])
    return ks

def files(step):
    base = os.path.join(ROOT, step)
    return sorted(os.path.join(dp, f) for dp, _, fs in os.walk(base) for f in fs)
