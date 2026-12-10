import 'dart:typed_data';

import '../../../core/export/xlsx_styled.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/procurement.dart';
import '../presentation/pc_ui.dart';

/// キャンセルのご連絡 (0266, 0267): for the supplier, what did not come and is
/// cancelled — the order sheet's own columns (注番, メーカー, 品番, ジャパンコード),
/// then 確定数, 納品数, キャンセル数 and a note ("全数未納" when nothing came);
/// the reason, the date, the order's and the case's numbers above.
/// [items]: each line as it was before (its 確定数) and the count cancelled.
Uint8List buildCancelNoticeXlsx(AppLocalizations l, PcCase c, List<(PcLine, int)> items,
    {String? orderNo, String? reason, DateTime? at}) {
  final rows = <List<XC?>>[
    [XC(l.cnTitle, XStyle.title, 8)],
    [],
    [XC(l.cnTo(c.supplierName ?? c.caseNo), XStyle.subtitle, 5)],
    [],
    [XC(l.cnDate, XStyle.label, 2), null, XC(fmtDay(at ?? DateTime.now()), XStyle.value, 2)],
    [XC(l.cnRef, XStyle.label, 2), null, XC([orderNo, c.caseNo].whereType<String>().join(' / '), XStyle.value, 2)],
    if ((reason ?? '').trim().isNotEmpty) [XC(l.cnReason, XStyle.label, 2), null, XC(reason!.trim(), XStyle.value, 6)],
    [],
    [XC(l.cnBody, XStyle.plain, 8)],
    [],
  ];
  final heights = <int, double>{0: 30, rows.length - 2: 30};
  heights[rows.length] = 30;
  rows.add([
    for (final h in [l.shColClass, l.shColMaker, l.shColCode, l.shColJan, l.shColConfirmedQty, l.cnDelivered, l.cnCancelled, l.shColNote])
      XC(h, XStyle.head),
  ]);
  var total = 0;
  for (final (x, qty) in items) {
    total += qty;
    rows.add([
      XC(x.classCode ?? c.classCode ?? '', XStyle.center),
      XC(x.maker ?? '', XStyle.text),
      XC(x.productCode ?? '', XStyle.text),
      XC(x.janCode ?? '', XStyle.text),
      XC(x.confirmed, XStyle.int0),
      XC(x.delivered ?? 0, XStyle.int0),
      XC(qty, XStyle.int0),
      XC((x.delivered ?? 0) == 0 && qty >= (x.confirmed ?? 0) ? l.cnWhole : '', XStyle.text),
    ]);
  }
  rows.add([XC(l.cnTotal, XStyle.totalLabel, 6), null, null, null, null, null, XC(total, XStyle.totalInt0), const XC.blank(XStyle.totalLabel)]);
  return buildStyledXlsx([
    XStyledSheet(name: l.cnTitle, widths: const [9, 16, 18, 16, 10, 10, 12, 16], rows: rows, heights: heights),
  ]);
}
