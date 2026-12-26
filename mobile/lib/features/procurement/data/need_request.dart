import 'dart:typed_data';

import '../../../core/export/xlsx.dart';
import '../domain/needs.dart';

// 不足の書類 (0331): what is sent to ask for them. In Japanese whatever the
// app is set to: the suppliers and the forwarder are.

String _d(DateTime? d) => d == null ? '' : '${d.year}/${d.month}/${d.day}';
String _n(int v) => '$v'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

String pcNeedPaper(PcNeedKind k) => switch (k) {
      PcNeedKind.slip => '納品明細（納品書）',
      PcNeedKind.bill || PcNeedKind.billFile || PcNeedKind.invoiceFile => '請求書',
      PcNeedKind.payProof || PcNeedKind.invoicePay => '振込控え',
      PcNeedKind.permit => '輸出許可書',
      PcNeedKind.bl => 'B/L または AWB',
    };

String _what(PcNeed n) {
  if (n.export) return ['出庫 ${n.paperNo ?? ''}'.trim(), if (n.since != null) '（${_d(n.since)} 出荷）'].join();
  if (n.caseId == null || n.kind == PcNeedKind.invoiceFile) {
    return [if (n.paperNo != null) '請求番号 ${n.paperNo}', if (n.since != null) '${_d(n.since)} 付', if (n.amount != null) '${_n(n.amount!.round())}円'].join('　');
  }
  return [
    '${n.orderedOn == null ? '' : '${_d(n.orderedOn)} の'}ご注文${n.orderNo == null ? '' : '（当社番号 ${n.orderNo}）'}',
    if (n.qty > 0) '${n.lines}品目・数量 ${_n(n.qty)}',
  ].join('　');
}

/// The words to send for [needs]; the products themselves when few, else in
/// the Excel beside it. [until]: the day we would like an answer by.
String buildNeedRequest(String? to, List<PcNeed> needs, List<PcNeedLine> lines, DateTime until) {
  final b = StringBuffer()
    ..writeln('${to ?? 'ご担当者'} ${to == null ? '様' : '御中'}')
    ..writeln()
    ..writeln('いつもお世話になっております。')
    ..writeln('下記の書類が当社で確認できておりません。')
    ..writeln('お手数ですが、${_d(until)} までにお送りいただけますでしょうか。');
  final kinds = <String, List<PcNeed>>{};
  for (final n in needs) {
    kinds.putIfAbsent(pcNeedPaper(n.kind), () => []).add(n);
  }
  var sheet = false;
  for (final e in kinds.entries) {
    b
      ..writeln()
      ..writeln('■ ${e.key}');
    for (final n in e.value) {
      b.writeln('・${_what(n)}');
      final own = [for (final x in lines) if (x.need == n.need) x];
      if (own.length > 10) {
        sheet = true;
      } else {
        for (final x in own) {
          b.writeln('　　${x.productCode ?? x.janCode ?? x.name ?? ''}　${_n(x.qty)}');
        }
      }
    }
  }
  if (sheet) {
    b
      ..writeln()
      ..writeln('対象の商品は添付の Excel をご覧ください。');
  }
  b
    ..writeln()
    ..writeln('すでにお送りいただいている場合や、発行がない場合は、その旨お知らせください。')
    ..writeln('よろしくお願いいたします。');
  return b.toString();
}

/// The products the papers are asked for: what came, what a paper says, and
/// what is left without one.
Uint8List buildNeedXlsx(String? to, List<PcNeed> needs, List<PcNeedLine> lines) {
  final by = {for (final n in needs) n.need: n};
  return buildXlsx(
    sheetName: '不足の書類',
    top: [
      ['書類のご確認のお願い'],
      if (to != null) ['$to 御中'],
      [],
    ],
    headers: const ['書類', 'ご注文日', '当社番号', '注番', 'メーカー', '品番', 'JAN', '品名', '届いた数', '書類で確認できた数', '書類がない数'],
    rows: [
      for (final x in lines)
        if (by[x.need] case final n?)
          [pcNeedPaper(n.kind), _d(n.orderedOn), n.orderNo ?? n.caseNo ?? '', x.classCode ?? '', x.maker ?? '', x.productCode ?? '', x.janCode ?? '',
            x.name ?? '', x.came, x.has, x.qty],
      for (final n in needs)
        if (!lines.any((x) => x.need == n.need))
          [pcNeedPaper(n.kind), _d(n.orderedOn), n.orderNo ?? n.paperNo ?? n.caseNo ?? '', '', '', '', '', _what(n), '', '', ''],
    ],
    widths: const [20, 12, 14, 8, 14, 20, 16, 30, 10, 14, 12],
    landscape: true,
  );
}
