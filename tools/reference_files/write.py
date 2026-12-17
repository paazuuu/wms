# Writes 参考ファィル/整理後: each deal in a folder by how many papers it lacks,
# named with what it lacks, and README.md listing them all.
import sys, json, os, shutil, datetime, collections
plan = json.load(open(sys.argv[1]))
ROOT = '/home/user/wms/参考ファィル'
OUT = os.path.join(ROOT, '整理後')
TODAY = datetime.date(2026, 12, 17)
b = os.path.basename
STEP = {'ステップ①': '①', 'ステップ②': '②', 'ステップ③': '③', 'ステップ④': '④', 'ステップ⑤': '⑤', 'ステップ⑥': '⑥',
        'ステップ⑦': '⑦', 'ステップ⑨': '⑨'}
def mark(p):
    rel = os.path.relpath(p, ROOT)
    return STEP.get(rel.split(os.sep)[0], '')
def bucket(n):
    return '0_すべて揃っている' if n == 0 else f'{n}_{n}つ欠けている'
SUPN = {'echomind': 'エコーマインド（echomind）', '新東光': '新東光', '大阪玩具': '大阪玩具', 'fordec': 'fordec', 'マルク': 'マルク'}

if os.path.exists(OUT):
    shutil.rmtree(OUT)
os.makedirs(OUT)
copied = collections.Counter()
used = set()
def put(folder, paths):
    os.makedirs(folder, exist_ok=True)
    for p in paths:
        name = f'{mark(p)}_{b(p)}'
        dst = os.path.join(folder, name)
        k = 2
        while os.path.exists(dst):
            stem, ext = os.path.splitext(name)
            dst = os.path.join(folder, f'{stem}({k}){ext}'); k += 1
        shutil.copy2(p, dst)
        copied[p] += 1
        used.add(p)

# ---- 仕入 ----
PNEED = ['注文', '注文回答', '納品明細', '請求書', '振込受付書']
prow = []
for o in plan['orders']:
    have = {
        '注文': [o['path']] if o['path'] else [],
        '注文回答': o['answers'],
        '納品明細': o['notes'],
        '請求書': o['bills'],
        '振込受付書': o['pays'],
    }
    miss = [k for k in PNEED if not have[k]]
    d = datetime.date.fromisoformat(o['day'])
    recent = (TODAY - d).days <= 30
    title = f"{o['day'].replace('-', '')}_{SUPN.get(o['sup'], o['sup'])}"
    folder_name = title + (f"（欠け：{'・'.join(miss)}）" if miss else '')
    folder = os.path.join(OUT, '仕入（注文ごと）', bucket(len(miss)), folder_name)
    put(folder, [p for k in PNEED for p in have[k]] + o.get('mails', []))
    prow.append(dict(title=title, miss=miss, have={k: len(v) for k, v in have.items()}, recent=recent,
                     only_answer=o['kind'] == 'answer_only', folder=os.path.relpath(folder, OUT),
                     fixes=sum(1 for x in o['answers'] if 'ステップ③' in x)))

# ---- 売上・輸出 ----
SNEED = ['PL', 'INV', '請求書', '輸出許可通知書']
SOPT = ['B/L']  # あれば添付（輸出の証明に要るのは輸出許可通知書）
srow = []
for s in plan['sales']:
    have = {k: s['files'].get(k, []) for k in SNEED + SOPT}
    miss = [k for k in SNEED if not have[k]]
    party = {'柏林': '柏林(天津)', '贝塔乐': '贝塔乐(天津)'}.get(s['party'], '相手不明')
    title = f"{s['day'].replace('-', '')}_{s['amount']:,}_{party}"
    folder_name = title + (f"（欠け：{'・'.join(m.replace('/', '') for m in miss)}）" if miss else '')
    folder = os.path.join(OUT, '売上・輸出（出荷ごと）', bucket(len(miss)), folder_name)
    put(folder, list(dict.fromkeys(p for k in SNEED + SOPT for p in have[k])))
    srow.append(dict(title=title, miss=miss, have={k: len(v) for k, v in have.items()}, notes=s['notes'],
                     folder=os.path.relpath(folder, OUT)))

# ---- そのほか ----
other = os.path.join(OUT, '未分類・共通')
put(os.path.join(other, 'メール（どの注文か特定できない）'), plan['mails'])
put(os.path.join(other, '請求書・振込（納品明細と金額が合わない）'), plan['lone_bills'] + plan['lone_pays'])
put(os.path.join(other, '納品明細（どの注文か特定できない）'), plan['lone_notes'])
procs = [os.path.join(dp, f) for dp, _, fs in os.walk(os.path.join(ROOT, 'ステップ⑨', '輸出許可通知書', '手続きの書類')) for f in fs]
put(os.path.join(other, '消費税還付の手続きの書類'), procs)
everything = [os.path.join(dp, f) for dp, _, fs in os.walk(ROOT) for f in fs
              if not os.path.relpath(dp, ROOT).split(os.sep)[0] == '整理後']
left = [p for p in everything if p not in used]
put(os.path.join(other, 'どこにも入らなかったファイル'), left)

# ---- 案件の流れ（注文 → 正式発注 → インボイス）----
sale_of = {s['amount']: s for s in plan['sales']}
CHAIN = ['①注文', '②返信', '③④正式発注', '⑤請求・振込', '⑥納品', '⑦PL', '⑨インボイス']
crow = []
for o in plan['orders']:
    sales = [sale_of[a] for a in o.get('sales', []) if a in sale_of]
    stages = {
        '①注文': [o['path']] if o['path'] else [],
        '②返信': [a for a in o['answers'] if 'ステップ③' not in a],
        '③④正式発注': [a for a in o['answers'] if 'ステップ③' in a] + o.get('mails', []),
        '⑤請求・振込': o['bills'] + o['pays'],
        '⑥納品': o['notes'],
        '⑦PL': list(dict.fromkeys(p for x in sales for k in ('PL',) for p in x['files'].get(k, []))),
        '⑨インボイス': list(dict.fromkeys(p for x in sales for k in ('INV', '請求書', '輸出許可通知書', 'B/L')
                                         for p in x['files'].get(k, []) if p not in x['files'].get('PL', []) or k == 'INV')),
    }
    has = {k: bool(v) for k, v in stages.items()}
    if not has['①注文']:
        group = '4_注文の書類がない（返信から始まる）'
    elif has['⑨インボイス'] or has['⑦PL']:
        group = '1_注文からインボイスまでつながっている（正式発注の書類あり）' if has['③④正式発注'] else \
                '2_注文からインボイスまでつながっている（正式発注の書類なし）'
    else:
        group = '3_インボイスまで届いていない'
    gaps = [k for k in CHAIN if not has[k]]
    title = f"{o['day'].replace('-', '')}_{SUPN.get(o['sup'], o['sup'])}"
    name = title + (f"（なし：{'・'.join(gaps)}）" if gaps else '')
    folder = os.path.join(OUT, '案件の流れ（注文→正式発注→インボイス）', group, name)
    os.makedirs(folder, exist_ok=True)
    for k in CHAIN:
        if stages[k]: put(os.path.join(folder, k), stages[k])
    crow.append(dict(title=title, group=group, has=has, gaps=gaps, n={k: len(v) for k, v in stages.items()},
                     sales=[f"{x['day'].replace('-', '')} {x['amount']:,}" for x in sales], folder=os.path.relpath(folder, OUT)))
lone_sales = [x for x in plan['sales'] if not x.get('orders')]

# ---- README ----
L = []
w = L.append
w('# 参考ファィル／整理後\n')
w(f'`参考ファィル/` のステップごとのフォルダ（{len(everything)} ファイル）を、**案件ごと**にまとめ直したものです（元のフォルダはそのまま）。'
  '各案件のフォルダ名に、欠けている書類を（欠け：…）で書いています。ファイル名の先頭の①〜⑨は、元のステップです。'
  '1つのファイルが複数の案件に関わるとき（まとめて届いた納品明細、まとめ払いの振込など）は、それぞれの案件に入れています。\n')
w('## 案件のそろうべき書類\n')
w('- **仕入（注文ごと）**: ①注文 → ②注文回答（③修正があれば一緒に）→ ⑥納品明細 → ⑤請求書 → ⑤振込受付書 の5つ。')
w('- **売上・輸出（出荷ごと）**: ⑦PL → INV → ⑨請求書 → ⑨輸出許可通知書 の4つ（「PL+INV」の1ファイルは PL と INV の両方）。'
  'B/L（船荷証券。航空便なら AWB）は「あれば添付」として数えず、ある出荷ではフォルダに一緒に入れ、表の B/L 欄に数を書いています。\n')
w('## 数のまとめ\n')
w('| 欠けている数 | 仕入（注文ごと） | 売上・輸出（出荷ごと） |')
w('|---|---|---|')
for n in range(0, 6):
    a = sum(1 for r in prow if len(r['miss']) == n); c = sum(1 for r in srow if len(r['miss']) == n)
    if a or c: w(f'| {"すべて揃っている" if n == 0 else f"{n}つ欠けている"} | {a} | {c} |')
w(f'| 合計 | {len(prow)} | {len(srow)} |\n')

def table(rows, need, extra):
    for n in range(0, 6):
        rs = [r for r in rows if len(r['miss']) == n]
        if not rs: continue
        w(f'### {"すべて揃っている" if n == 0 else f"{n}つ欠けている"}（{len(rs)} 件）\n')
        w('| 案件 | 欠けている書類 | ' + ' | '.join(need) + ' | メモ |')
        w('|---|---|' + '---|' * len(need) + '---|')
        for r in rs:
            cells = [str(r['have'][k]) if r['have'][k] else '—' for k in need]
            w(f"| [{r['title']}](<{r['folder']}>) | {'・'.join(r['miss']) or 'なし'} | " + ' | '.join(cells) + f" | {extra(r)} |")
        w('')

w('## 仕入（注文ごと）\n')
w('数字はその書類のファイル数。注文日から30日以内の注文は、まだ届いていない・請求が来ていないだけのことがあります（メモに「最近」）。\n')
def pmemo(r):
    m = []
    if r['only_answer']: m.append('注文ファイルがなく、注文回答から案件にした')
    if r['fixes']: m.append(f"修正 {r['fixes']} 件")
    if r['recent']: m.append('最近（30日以内）')
    return '・'.join(m)
table(prow, PNEED, pmemo)
w('## 売上・輸出（出荷ごと）\n')
w('金額（ファイル名の金額）で同じ出荷の書類をまとめています。輸出許可通知書の金額が INV と少し違うものは、近い金額の出荷にまとめて、メモに差を書いています。'
  '輸出許可通知書だけの出荷は、PL・INV・請求書がこのフォルダにないものです。\n')
table(srow, SNEED + SOPT, lambda r: '・'.join(r['notes']))
w('## 案件の流れ（注文 → 正式発注 → インボイス）\n')
w('注文ごとに、①注文 → ②返信 → ③最終案・④正式発注 → ⑤請求・振込 → ⑥納品 → ⑦PL → ⑨インボイス（INV・請求書・輸出許可通知書）の書類が、'
  '同じ案件としてつながっているかを並べました（`案件の流れ（注文→正式発注→インボイス）/` に、段階ごとのフォルダで入れています）。'
  '⑦⑨ は、その注文で納品された商品（品番・JAN）が PL・INV に載っている出荷です。1つの出荷に複数の注文の商品が入るので、同じ PL が複数の注文に入ります。\n')
w('| まとまり | 件数 |')
w('|---|---|')
for g in sorted({r['group'] for r in crow}):
    w(f"| {g.split('_', 1)[1]} | {sum(1 for r in crow if r['group'] == g)} |")
w('')
for g in sorted({r['group'] for r in crow}):
    rs = [r for r in crow if r['group'] == g]
    w(f"### {g.split('_', 1)[1]}（{len(rs)} 件）\n")
    w('| 案件 | ' + ' | '.join(CHAIN) + ' | つながる出荷（日付 金額） |')
    w('|---|' + '---|' * len(CHAIN) + '---|')
    for r in rs:
        w(f"| [{r['title']}](<{r['folder']}>) | " + ' | '.join(str(r['n'][k]) if r['has'][k] else '—' for k in CHAIN) +
          f" | {'、'.join(r['sales']) or '—'} |")
    w('')
w('- 正式発注（③④）の書類があるのは、最終案（注文回答の修正）か、正式発注・キャンセルのメールがある注文だけです。ほかの注文は、返信のまま正式発注したか、書類が参考ファイルにありません。')
w(f"- どの注文にもつながらない出荷 {len(lone_sales)} 件: " + '、'.join(f"{x['day'].replace('-', '')} {x['amount']:,}" for x in lone_sales) +
  '。2026/08/31 より前の出荷は、その注文の書類が参考ファイルにありません。輸出許可通知書だけの出荷は PL・INV がないので商品で照らし合わせられません。\n')
w('## 未分類・共通\n')
if plan['mails']: w('- メール（④）: ' + '、'.join(b(p) for p in plan['mails']) + '。どの注文のものか、ファイルからは決められませんでした。')
if plan['lone_bills'] or plan['lone_pays']:
    w('- 請求書・振込: ' + '、'.join(b(p) for p in plan['lone_bills'] + plan['lone_pays']) +
      '。請求額が、どの納品明細の合計（税込）とも合いませんでした。')
if plan['lone_notes']:
    w('- 納品明細: ' + '、'.join(b(p) for p in plan['lone_notes']) + '。どの注文の商品とも合いませんでした。')
w('- 消費税還付の手続きの書類: そのまま。')
if left: w('- どこにも入らなかったファイル: ' + '、'.join(b(p) for p in left))
w('\n## どうやって案件を決めたか\n')
w('- 注文と注文回答: 同じ仕入先で、同じ日付（ファイル名）のもの。なければ注文の10日以内で、商品（JAN・品番）が重なるもの。'
  'ファイル名に2つの日付がある回答（「AとB注文回答」）は両方の注文に入れた。注文ファイルがない回答は、その回答を1つの案件にした（欠け：注文）。')
w('- 納品明細: 1行ずつ、行備考の注番（新東光の「10D」など）でその注番の注文へ。注番がなければ、その商品を頼んだ注文のうち古い順に、まだ届いていない数のある注文へ。'
  'その注文の行が2行以上（または明細の2割以上）あれば、その注文の納品明細とした。')
w('- 請求書: 同じ仕入先の納品明細の合計×1.1（税込）が請求額と10円以内（または0.05%以内）で合うもの。請求書は納品明細の日付より最大10日早く来ることがある（エコーマインド）。'
  '「請求書及び納品明細」（大阪玩具）はそれまでの納品明細の請求とした。返金の請求書は、返金する元の請求書と一緒にした。')
w('- 振込受付書: 同じ金額の請求書（請求日の7日前〜30日後）、まとめ払いは2〜3件の請求書の合計、「残金」は請求額より少ない振込。')
w('- 売上・輸出: ファイル名の金額が同じもの。B/L は同じ日付フォルダの輸出許可通知書と同じ出荷。')
w('- メール（④）: 本文（引用を除く）の品番（JJ31、EK100J など）を含む、同じ仕入先の、メールの日付以前で一番新しい注文。')
w('- 出荷と注文: PL・INV の品番・JAN のうち、出荷日までにその注文で納品された商品が3つ以上（または2割以上）あれば、その注文の出荷とした。')
w('- 機械的に照らし合わせているので、まとめて届いた納品明細などは関係する注文すべてに入っています。違っているものがあれば教えてください。')
open(os.path.join(OUT, 'README.md'), 'w').write('\n'.join(L) + '\n')
print('copied', sum(copied.values()), 'files from', len(used), 'of', len(everything), 'left', len(left))
print('purchase', collections.Counter(len(r['miss']) for r in prow), 'sales', collections.Counter(len(r['miss']) for r in srow))
