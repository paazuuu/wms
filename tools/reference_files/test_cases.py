"""試験用の案件 (TEST-001, TEST-002): a file for each stage of an order, made
up from nothing real, to try the system with and to say how each stage is
understood. TEST-001 ends as it should; TEST-002 has what goes wrong (a short
delivery billed in full, the same delivery billed twice).

  python3 tools/reference_files/test_cases.py '参考ファィル/試験用（TEST）'

The formulas have no values until the files are recalculated (LibreOffice).
"""
import os, sys
from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter as L

FONT = 'Arial'
THIN = Border(*[Side(style='thin', color='BFBFBF')] * 4)
HEAD, INPUT = PatternFill('solid', fgColor='DDEBF7'), PatternFill('solid', fgColor='FFF2CC')


def jan(n):
    d = f'49099990{n:04d}'
    s = sum(int(c) * (3 if i % 2 else 1) for i, c in enumerate(d))
    return d + str((10 - s % 10) % 10)


# code: name, maker, Description, 上代, 単価, 入数, (箱 cm), 1個 g, 空箱 kg, 識別, カテゴリー, 材質, 用途, HS (6 digits)
P = {c: dict(code=c, jan=jan(200 + i), name=v[0], maker=v[1], en=v[2], retail=v[3], price=v[4], pcs=v[5], dims=v[6], g=v[7], tare=v[8],
             cls=v[9], path=v[10], mat=v[11], use=v[12], hs=v[13])
     for i, (c, v) in enumerate({
         'TST-BP05-BK': ('テストボールペン 0.5 黒', 'テスト文具', 'Ballpoint Pen', 120, 58.8, 500, (40, 30, 25), 11, 0.5, 'HL', '文房具>筆記具>ボールペン', 'Plastic, ink', 'Writing', '960810'),
         'TST-BP05-R': ('テストボールペン 0.5 赤', 'テスト文具', 'Ballpoint Pen', 120, 58.8, 500, (40, 30, 25), 11, 0.5, 'HL', '文房具>筆記具>ボールペン', 'Plastic, ink', 'Writing', '960810'),
         'TST-RF05-BK': ('テスト替芯 0.5 黒', 'テスト文具', 'Ballpoint Pen Refill', 80, 39.2, 1000, (35, 25, 20), 3, 0.35, 'HL', '文房具>筆記具>替芯', 'Plastic, ink', 'Refill for pen', '960860'),
         'TST-MP05-W': ('テストシャープ 0.5 白', 'テスト文具', 'Mechanical Pencil', 550, 275, 200, (38, 28, 22), 14, 0.45, 'BL', '文房具>筆記具>シャープペン', 'Plastic, metal', 'Writing', '960840'),
         'TST-NB-A5': ('テストノート A5', 'テスト紙工', 'Notebook', 250, 125, 60, (45, 32, 24), 180, 0.6, 'BL', '文房具>紙製品>ノート', 'Paper', 'Writing', '482010'),
         'TST-ER-01': ('テスト消しゴム', 'テスト紙工', 'Eraser', 100, 49, 400, (30, 25, 20), 18, 0.3, 'BL', '文房具>消しゴム', 'Plastic', 'Erasing', '392610'),
         'TST-CAR-001': ('テストミニカー 001', 'テスト玩具', 'Metal Toy', 540, 340, 36, (26.5, 26, 10.5), 45, 0.2, 'BL', '玩具>ミニカー', 'Metal, plastic', 'Toy', '950300'),
         'TST-CAR-002': ('テストミニカー 002', 'テスト玩具', 'Metal Toy', 540, 340, 36, (26.5, 26, 10.5), 42, 0.2, 'BL', '玩具>ミニカー', 'Metal, plastic', 'Toy', '950300'),
         'TST-CAR-003': ('テストミニカー 003', 'テスト玩具', 'Metal Toy', 1500, 945, 24, (35, 27.5, 15), 110, 0.35, 'BL', '玩具>ミニカー', 'Metal, plastic', 'Toy', '950300'),
     }.items())}

# 品番: 希望, 回答 (数 or 言葉), 最終
T1 = {'TST-BP05-BK': (2000, 2000, 2000), 'TST-BP05-R': (900, 1000, 1000), 'TST-RF05-BK': (3000, 2500, 2500),
      'TST-MP05-W': (400, 400, 400), 'TST-NB-A5': (150, 0, 0), 'TST-ER-01': (500, '廃番', 0)}
T1_IN = [('2026-12-08', {'TST-BP05-BK': 2000, 'TST-RF05-BK': 1500}), ('2026-12-10', {'TST-BP05-R': 1000, 'TST-RF05-BK': 1000, 'TST-MP05-W': 400})]
T2 = {'TST-CAR-001': (144, 144, 144), 'TST-CAR-002': (72, 72, 72), 'TST-CAR-003': (60, 60, 60)}
T2_IN = [('2026-12-09', {'TST-CAR-001': 144, 'TST-CAR-002': 36, 'TST-CAR-003': 60})]


class Sheet:
    def __init__(self, title, wb=None):
        self.new = wb is None
        self.wb = wb or Workbook()
        self.ws = self.wb.active if self.new else self.wb.create_sheet()
        self.ws.title = title
        self.r = 0

    def row(self, vals, head=False, fmt=None, bold=False, box=True, fill=None):
        self.r += 1
        for i, v in enumerate(vals, 1):
            c = self.ws.cell(self.r, i, v)
            c.font = Font(name=FONT, size=10, bold=head or bold)
            c.alignment = Alignment(vertical='center', wrap_text=True, horizontal='center' if head else None)
            if box and (v is not None or head):
                c.border = THIN
            if head:
                c.fill = HEAD
            if fill:
                c.fill = fill
            if fmt and fmt.get(i):
                c.number_format = fmt[i]
        return self.r

    def widths(self, *w):
        for i, x in enumerate(w, 1):
            self.ws.column_dimensions[L(i)].width = x
        return self

    def save(self, path):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        self.wb.save(path)


N, Y = '#,##0', '#,##0.00'


def wish(no, case, day, path):
    s = Sheet('注文').widths(12, 18, 16, 30, 10, 10, 10)
    s.row(['メーカー', '品番', 'JANコード', '商品名', '注文数', '上代', '識別コード'], head=True)
    for c, (q, _, _) in case.items():
        p = P[c]
        s.row([p['maker'], c, p['jan'], p['name'], q, p['retail'], p['cls']], fmt={5: N, 6: N})
    s.save(path)


def reply(no, case, col, path, note=None):
    s = Sheet('回答').widths(12, 18, 16, 30, 10, 10, 12, 10, 16)
    s.row(['メーカー', '品番', 'JANコード', '商品名', '注文数', '回答数', '入数', '単価', '備考'], head=True)
    for c, v in case.items():
        p, a = P[c], v[col]
        why = {0: '欠品'}.get(a, '') if not isinstance(a, str) else a
        if col == 1 and not isinstance(a, str) and a > v[0]:
            why = '箱単位に増やしました'
        elif col == 1 and not isinstance(a, str) and 0 < a < v[0]:
            why = '在庫分のみ'
        s.row([p['maker'], c, p['jan'], p['name'], v[0], a if not isinstance(a, str) else 0, p['pcs'], p['price'], why], fmt={5: N, 6: N, 7: N, 8: Y})
    s.save(path)


def final(no, case, path):
    s = Sheet('正式発注').widths(12, 18, 16, 30, 10, 10, 14, 10)
    s.row(['メーカー', '品番', 'JANコード', '商品名', '発注数', '単価', '金額', '識別コード'], head=True)
    first = s.r + 1
    for c, v in case.items():
        if v[2]:
            p = P[c]
            r = s.r + 1
            s.row([p['maker'], c, p['jan'], p['name'], v[2], p['price'], f'=E{r}*F{r}', p['cls']], fmt={5: N, 6: Y, 7: N})
    s.row([None, None, None, '合計', f'=SUM(E{first}:E{s.r})', None, f'=SUM(G{first}:G{s.r})', None], bold=True, fmt={5: N, 7: N})
    s.save(path)


def delivery(no, day, items, slip, path):
    s = Sheet('納品明細').widths(12, 14, 12, 18, 16, 30, 10, 10, 14, 12)
    s.row(['納品日', '納品書番号', 'メーカー', '品番', 'JANコード', '商品名', '納品数', '単価', '金額', '注文NO'], head=True)
    first = s.r + 1
    for c, q in items.items():
        p, r = P[c], s.r + 1
        s.row([day, slip, p['maker'], c, p['jan'], p['name'], q, p['price'], f'=G{r}*H{r}', no], fmt={7: N, 8: Y, 9: N})
    s.row([None] * 5 + ['合計', f'=SUM(G{first}:G{s.r})', None, f'=SUM(I{first}:I{s.r})', None], bold=True, fmt={7: N, 9: N})
    s.save(path)


def bill(no, supplier, inv, day, due, blocks, path, note=None):
    s = Sheet('請求書').widths(14, 14, 18, 30, 10, 10, 14)
    s.row([None, None, None, '請求書'], bold=True, box=False)
    for k, v in (('請求書番号', inv), ('請求日', day), ('支払期限', due), ('請求元', supplier), ('請求先', 'アルファ株式会社'), ('注文NO', no)):
        s.row([k, v], box=False)
    s.row([], box=False)
    s.row(['納品日', '納品書番号', '品番', '商品名', '数量', '単価', '金額'], head=True)
    first = s.r + 1
    for d, slip, items in blocks:
        for c, q in items.items():
            r = s.r + 1
            s.row([d, slip, c, P[c]['name'], q, P[c]['price'], f'=E{r}*F{r}'], fmt={5: N, 6: Y, 7: N})
    last = s.r
    s.row([None, None, None, '小計（税抜）', None, None, f'=SUM(G{first}:G{last})'], bold=True, fmt={7: N})
    s.row([None, None, None, '消費税（10%）', None, None, f'=ROUNDDOWN(G{s.r}*0.1,0)'], fmt={7: N})
    s.row([None, None, None, 'ご請求額（税込）', None, None, f'=G{s.r - 1}+G{s.r}'], bold=True, fmt={7: N})
    if note:
        s.row([note], box=False)
    s.save(path)


def paid(supplier, day, amount, inv, path):
    s = Sheet('振込受付書').widths(18, 34)
    s.row(['振込受付書（見本）'], bold=True, box=False)
    for k, v in (('振込日', day), ('振込先', supplier), ('振込人', 'アルファ株式会社'), ('振込金額', amount), ('摘要', inv)):
        s.row([k, v], fmt={2: N})
    s.save(path)


def kg(p, q):
    return round(q * p['g'] / 1000 + p['tare'], 2)


def cartons(pallets):
    """箱: each pallet's full cartons, then the remainders put together."""
    out, no = [], 0
    for pal, items in pallets:
        rest = []
        for c, q in items.items():
            p = P[c]
            for _ in range(q // p['pcs']):
                no += 1
                out.append((no, pal, p['dims'], kg(p, p['pcs']), [(c, p['pcs'])]))
            if q % p['pcs']:
                rest.append((c, q % p['pcs']))
        if rest:
            no += 1
            big = max((P[c] for c, _ in rest), key=lambda p: p['dims'][0] * p['dims'][1] * p['dims'][2])
            out.append((no, pal, big['dims'], round(sum(q * P[c]['g'] for c, q in rest) / 1000 + big['tare'], 2), rest))
    return out


def packing(boxes, path):
    s = Sheet('PL').widths(9, 7, 9, 24, 14, 20, 10, 16, 12, 12)
    s.row(['箱番号', '箱量', 'パレット', '品名', 'メーカー', '品番', '数量', 'サイズ', '容積（m³）', '重量（kg）'], head=True)
    for no, pal, d, w, items in boxes:
        for i, (c, q) in enumerate(items):
            p = P[c]
            size = '*'.join(f'{x:g}' for x in d)
            s.row([no, 1, pal, p['en'], p['maker'], c, q, size, f'={size}/1000000', w] if i == 0 else
                  [None, None, pal, p['en'], p['maker'], c, q, None, None, None], fmt={7: N, 9: '0.000', 10: Y})
    last = s.r
    s.row(['合計', f'=SUM(B2:B{last})', None, None, None, None, f'=SUM(G2:G{last})', None, f'=SUM(I2:I{last})', f'=SUM(J2:J{last})'],
          bold=True, fmt={2: N, 7: N, 9: '0.000', 10: Y})
    t = Sheet('パレット', s.wb).widths(12, 10, 12, 14, 14, 16, 16, 44)
    t.row(['パレット', '箱数', '容積（m³）', '荷物（kg）', '台と包装（kg）', '総重量（kg）', '高さの目安（cm）', '計算'], head=True)
    for pal in sorted({b[1] for b in boxes}):
        r = t.r + 1
        t.row([pal, f'=SUMIF(PL!C$2:C${last},A{r},PL!B$2:B${last})', f'=SUMIF(PL!C$2:C${last},A{r},PL!I$2:I${last})',
               f'=SUMIF(PL!C$2:C${last},A{r},PL!J$2:J${last})', 20.5, f'=D{r}+E{r}', f'=15+C{r}/(1.1*1.1*0.85)*100',
               '高さ = 台15cm ＋ 容積 ÷（1.1m×1.1m×すき間0.85）'], fmt={3: '0.000', 4: Y, 5: Y, 6: Y, 7: '0'})
    s.save(path)


def invoice(items, path):
    s = Sheet('INV').widths(14, 24, 12, 12, 10, 10, 14, 12, 18, 18)
    s.row(['Invoice No.', 'TEST-INV-001', None, 'Date', '2026-12-15'], box=False)
    s.row(['From', 'ALPHA Co., Ltd. (TEST)', None, 'To', '天津テスト贸易有限公司'], box=False)
    s.row([], box=False)
    s.row(['Brand', 'Description', 'HS (6桁・例)', '原産国', "Q'TY", '単価(JPY)', '金額(JPY)', '件数', 'Material', 'Use'], head=True)
    first, by = s.r + 1, {}
    for c, q in items.items():
        p = P[c]
        k = (p['maker'], p['en'], p['hs'], round(p['price'] * 1.1, 2), p['mat'], p['use'])
        by.setdefault(k, []).append(q)
    for (m, en, hs, pr, mat, use), qs in by.items():
        r = s.r + 1
        s.row([m, en, hs, 'JAPAN', sum(qs), pr, f'=E{r}*F{r}', len(qs), mat, use], fmt={5: N, 6: Y, 7: N})
    s.row(['TOTAL', None, None, None, f'=SUM(E{first}:E{s.r})', None, f'=SUM(G{first}:G{s.r})'], bold=True, fmt={5: N, 7: N})
    s.save(path)


def master(path):
    s = Sheet('商品と箱').widths(18, 16, 28, 12, 22, 14, 14, 16, 8, 8, 8, 8, 10, 10, 14, 14, 10, 12)
    s.row(['品番', 'JANコード', '商品名', 'メーカー', 'Description（英語の一般名称）', '上位カテゴリー1', '上位カテゴリー2', '上位カテゴリー3', '入数',
           '箱 長さcm', '箱 幅cm', '箱 高さcm', '1個の重さg', '空箱kg', '材質（英語）', '用途（英語）', '原産国', 'HS 6桁（例・要確認）'], head=True)
    for p in P.values():
        path3 = (p['path'].split('>') + [None] * 3)[:3]
        s.row([p['code'], p['jan'], p['name'], p['maker'], p['en'], *path3, p['pcs'], *p['dims'], p['g'], p['tare'], p['mat'], p['use'], 'JAPAN', p['hs']],
              fmt={9: N})
    s.ws.freeze_panes = 'B2'
    s.save(path)


def table(path, title, head, rows, widths, fmt=None, note=None, fill=None):
    s = Sheet(title).widths(*widths)
    s.row(head, head=True)
    for r in rows:
        s.row(r, fmt=fmt)
        for i in fill or ():
            s.ws.cell(s.r, i).fill = INPUT
    s.ws.freeze_panes = 'A2'
    if note:
        n = Sheet('書き方', s.wb).widths(100)
        for t in note:
            n.row([t], box=False)
    s.save(path)


def wanted(j):
    """あればいい: what no real file says yet, one sample for each stage."""
    bp, rf, car = P['TST-BP05-BK'], P['TST-RF05-BK'], P['TST-CAR-001']
    table(j('①発注', 'あればいい_注文希望（Description・希望納期つき）.xlsx'), '注文',
          ['案件番号', 'お客様の注文番号', 'メーカー', '品番', 'JANコード', '商品名', 'Description', '注文数', '希望納期', '欠品のとき'],
          [['TEST-001', 'C-001', p['maker'], p['code'], p['jan'], p['name'], p['en'], q, '2026-12-10', w]
           for p, q, w in ((bp, 2000, '残りはキャンセル'), (rf, 3000, '残りは後から納品'))],
          (12, 16, 12, 18, 16, 28, 22, 10, 12, 20), {8: N},
          ['欠品のとき: キャンセルか、後から納品（注残）か。後の段階で未納品の扱いを自動で決められます。'])
    table(j('②返信', 'あればいい_回答（納期・入数・箱サイズつき）.xlsx'), '回答',
          ['案件番号', '品番', 'JANコード', '注文数', '回答数', '出荷予定日', '単価', '入数', '箱サイズ（cm）', '1箱の重さ（kg）', '備考'],
          [['TEST-001', p['code'], p['jan'], q, a, d, p['price'], p['pcs'], '*'.join(f'{x:g}' for x in p['dims']), kg(p, p['pcs']), w]
           for p, q, a, d, w in ((bp, 2000, 2000, '2026-12-08', ''), (rf, 3000, 2500, '2026-12-10', '在庫分のみ'))],
          (12, 18, 16, 10, 10, 14, 10, 10, 16, 14, 18), {4: N, 5: N, 7: Y, 8: N, 10: Y},
          ['入数・箱サイズ・重さを仕入先に書いてもらえると、箱の見積もりが実際の値になります。'])
    table(j('③最終案・正式発注', 'あればいい_確定の記録（どれが最終か）.xlsx'), '確定の記録',
          ['案件番号', 'ファイル名', '何回目の修正', '最終版か', '決めた人', '決めた日', '変えたところ'],
          [['TEST-001', 'TEST-001_20261201注文回答_テスト通商.xlsx', 1, 'いいえ', '担当A', '2026-12-02', ''],
           ['TEST-001', 'TEST-001_20261201正式発注_テスト通商.xlsx', 2, 'はい', '担当A', '2026-12-03', '欠品と廃番の2品を外した']],
          (12, 48, 12, 10, 12, 14, 40))
    table(j('⑤請求・支払', 'あればいい_請求と振込の対応表.xlsx'), '請求と振込',
          ['案件番号', '仕入先', '請求書番号', '請求日', '請求額（税込）', '種類', '振込日', '振込額', '差額', '対象の納品書番号'],
          [['TEST-001', 'テスト通商', 'TEST-R-001', '2026-12-11', 422840, '全額', '2026-12-25', 422840, '=E2-H2', 'TN-101, TN-102'],
           ['TEST-002', 'テスト玩具', 'TEST-R-201', '2026-12-10', 143154, '内金', '2026-12-25', 100000, '=E3-H3', 'TN-201']],
          (12, 14, 16, 12, 16, 10, 12, 14, 12, 22), {5: N, 8: N, 9: N},
          ['種類: 全額・内金・残金・返金。1回の振込で2枚以上の請求書を払ったときは、請求書ごとに1行ずつ書きます。'])
    table(j('⑥入荷', 'あればいい_入荷の検品表（箱数・実際の数）.xlsx'), '検品',
          ['案件番号', '納品書番号', '品番', 'JANコード', '納品書の数', '実際に数えた数', '差', '箱数', '不良', '置き場所', '検品した日'],
          [['TEST-001', 'TN-101', bp['code'], bp['jan'], 2000, 2000, '=F2-E2', 4, 0, 'A-1', '2026-12-08'],
           ['TEST-001', 'TN-101', rf['code'], rf['jan'], 1500, 1490, '=F3-E3', 2, 0, 'A-2', '2026-12-08']],
          (12, 14, 18, 16, 12, 14, 8, 8, 8, 12, 14), {5: N, 6: N})
    table(j('⑦在庫整理・PL', 'あればいい_パレットの記録（実際に積んだ結果）.xlsx'), 'パレットの記録',
          ['案件番号', 'パレット番号', '箱番号（から）', '箱番号（まで）', '箱数', '台のサイズ（cm）', '実際の高さ（cm）', '実際の総重量（kg）', '写真のファイル名', '分けた理由'],
          [['TEST-001・002', 1, 1, 9, '=D2-C2+1', '110*110', 38, 65.1, 'P1.jpg', '識別コード HL だけ'],
           ['TEST-001・002', 2, 10, 19, '=D3-C3+1', '110*110', 28, 43.6, 'P2.jpg', '識別コード BL だけ']],
          (16, 12, 14, 14, 8, 16, 16, 18, 18, 30), {8: Y},
          ['PL に「パレット」の列を足すのでも同じです（TEST-001・002 の PL が見本）。',
           'これがあると、AIは「どの箱を同じパレットに積むか」を実際の例から学べます。'])
    table(j('⑨インボイス', 'あればいい_インボイスの単価表.xlsx'), '単価表',
          ['お客様', 'Description', 'メーカー', '品番（空欄＝全部）', '仕入単価', 'インボイスの単価', '単価の決め方', 'HSコード', '材質', '用途', '原産国'],
          [['天津テスト貿易有限公司', p['en'], p['maker'], '', p['price'], '=E%d*1.1' % r, '仕入単価 × 1.1（例）', p['hs'], p['mat'], p['use'], 'JAPAN']
           for r, p in enumerate((bp, rf, car), 2)],
          (26, 22, 14, 18, 12, 16, 24, 12, 18, 16, 10), {5: Y, 6: Y},
          ['「単価の決め方」をお客様ごとに決めてもらえれば、インボイスの単価を自動で入れられます。', 'HSコードは例です。通関業者に確かめた番号を入れてください。'])


def answers(path):
    s = Sheet('この見本の答え').widths(12, 24, 60, 50)
    s.row(['案件番号', '段階', 'システムがこう出れば正しい', 'なぜ'], head=True)
    for r in [
        ('TEST-001', '②返信', 'TST-BP05-R は 900→1,000（右上がり）、TST-RF05-BK は 3,000→2,500（右下がり）、TST-NB-A5 は 0（欠品）、TST-ER-01 は廃番', '返信が注文と違うところだけ印が付く'),
        ('TEST-001', '③最終案', '4品・5,900個（欠品と廃番は入らない）', '返信をそのまま受けた数'),
        ('TEST-001', '⑥入荷', '2回の納品（3,500個・2,400個）で全部そろう。未納なし', '分けて届いても注文ごとに足し算'),
        ('TEST-001', '⑤請求・支払', '請求は納品2回分と一致。請求額と振込額も一致。問題なし', '請求 = 納品の合計 × 1.1（端数切り捨て）'),
        ('TEST-002', '⑥入荷', 'TST-CAR-002 が 36個 足りない（未納 36個）', '72個の注文に 36個の納品'),
        ('TEST-002', '⑤請求・支払', '1枚目: 納品していない 36個 も請求されている。2枚目: 1枚目と同じ納品分をもう一度請求（二重請求の疑い）', '請求書番号が違っても、納品書番号・品番・数が同じ'),
        ('両方', '⑦出庫・PL', 'TEST-001 と TEST-002 の在庫を1つの出庫にまとめる。識別コード HL と BL は別のパレット', '1つの PL に2つの注文が入る'),
        ('両方', '⑨インボイス', 'メーカー・Description・単価ごとに1行にまとめる。数量の合計は PL と同じ 6,140個', '過去の INV がこのまとめ方（要確認）'),
    ]:
        s.row(r)
    s.save(path)


def build(out):
    t1, t2 = 'TEST-001', 'TEST-002'
    a, b = 'テスト通商', 'テスト玩具'
    j = lambda *x: os.path.join(out, *x)
    for no, case, day, sup in ((t1, T1, '20261201', a), (t2, T2, '20261202', b)):
        wish(no, case, day, j('①発注', f'{no}_{day}注文_{sup}.xlsx'))
        reply(no, case, 1, j('②返信', f'{no}_{day}注文回答_{sup}.xlsx'))
        final(no, case, j('③最終案・正式発注', f'{no}_{day}正式発注_{sup}.xlsx'))
    for i, (d, items) in enumerate(T1_IN, 1):
        delivery(t1, d, items, f'TN-10{i}', j('⑥入荷', f'{t1}_{d.replace("-", "")}納品明細_{a}.xlsx'))
    delivery(t2, T2_IN[0][0], T2_IN[0][1], 'TN-201', j('⑥入荷', f'{t2}_20261209納品明細_{b}.xlsx'))
    bill(t1, a, 'TEST-R-001', '2026-12-11', '2026-12-31', [(d, f'TN-10{i}', x) for i, (d, x) in enumerate(T1_IN, 1)],
         j('⑤請求・支払', f'{t1}_20261211請求書_{a}.xlsx'))
    total = round(sum(q * P[c]['price'] for _, x in T1_IN for c, q in x.items()), 2)
    paid(a, '2026-12-25', int(total) + int(total * 0.1 + 1e-6), 'TEST-R-001', j('⑤請求・支払', f'{t1}_20261225振込受付書_{a}.xlsx'))
    full = {c: v[2] for c, v in T2.items()}
    bill(t2, b, 'TEST-R-201', '2026-12-10', '2026-12-31', [('2026-12-09', 'TN-201', full)], j('⑤請求・支払', f'{t2}_20261210請求書（未納も請求）_{b}.xlsx'))
    bill(t2, b, 'TEST-R-215', '2026-12-20', '2027-01-31', [('2026-12-09', 'TN-201', full)], j('⑤請求・支払', f'{t2}_20261220請求書（二重請求）_{b}.xlsx'))
    hl = {c: v[2] for c, v in T1.items() if v[2] and P[c]['cls'] == 'HL'}
    bl = {**{c: v[2] for c, v in T1.items() if v[2] and P[c]['cls'] == 'BL'}, **T2_IN[0][1]}
    packing(cartons([(1, hl), (2, bl)]), j('⑦在庫整理・PL', 'TEST-001・002_20261215_PL（パレットの列あり）.xlsx'))
    invoice({**hl, **bl}, j('⑨インボイス', 'TEST-001・002_20261215_INV.xlsx'))
    master(j('その他', 'TEST_商品と箱の一覧（あればいい見本）.xlsx'))
    wanted(j)
    answers(j('TEST_答え.xlsx'))


if __name__ == '__main__':
    build(sys.argv[1])
