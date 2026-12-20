import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/home/presentation/dashboard_screen.dart';
import 'package:wms_mobile/features/procurement/domain/double_pay.dart';
import 'package:wms_mobile/features/procurement/presentation/pay_reports.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

// 二重払いの資料を裏で作る (0304). Synthetic: テスト商事.

class _Saver extends FilePicker {
  final saved = <(String, Uint8List)>[];

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    saved.add((fileName ?? '', bytes ?? Uint8List(0)));
    return fileName;
  }
}

PcDoublePay _found({String kind = 'same_bill', int second = 9}) => PcDoublePay.fromJson({
      'kind': kind,
      'state': 'warn',
      'supplier_id': 44,
      'supplier_name': 'テスト商事',
      'amount': 3300,
      'to_pay': 0,
      'first': const {
        'id': 7, 'doc_no': 'INV-1', 'doc_date': '2026-11-02', 'amount': 3300, 'paid_on': '2026-11-03', 'paid_amount': 3300,
        'file_name': 'a.pdf', 'storage_path': 'w1/a.pdf', 'payment_file_name': 'b.pdf', 'payment_path': 'w1/b.pdf',
      },
      'second': {'id': second, 'doc_no': 'INV-1', 'doc_date': '2026-11-02', 'amount': 3300, 'file_name': 'c.pdf', 'storage_path': 'w2/c.pdf'},
      'after': const [],
    });

final _built = <String>[];
final _quick = [
  pcReportBuildProvider.overrideWithValue((l, d, files) async {
    _built.add('${d.kindName}:${files.keys.join(',')}');
    return Uint8List.fromList([9, 9]);
  }),
];

void main() {
  final saver = _Saver();
  setUpAll(() => FilePicker.platform = saver);
  setUp(_built.clear);

  testWidgets('a finding with no 資料: made in the background, kept, then shown on the dashboard to save', (tester) async {
    final repo = FakeProcurementRepository()..doublePayList = [_found()];
    await pumpPc(tester, const DashboardScreen(), repo, size: const Size(1400, 1600), overrides: _quick);
    await tester.pumpAndSettle();
    expect(repo.reportClaims, ['same_bill-7-9']);
    expect(_built, ['same_bill:w1/a.pdf,w1/b.pdf,w2/c.pdf']);
    final done = repo.reportsDone.single;
    expect([done.$2, done.$4], ['二重払いの資料_テスト商事_3,300.pdf', null]);
    expect(done.$3?.toList(), [9, 9]);
    expect(find.text('二重払いの資料'), findsOneWidget);
    expect(find.text('テスト商事  同じ請求書（2026/11/02・3,300）が 2 件登録されています。払うのは 1 回だけにしてください'), findsOneWidget);
    expect(find.text('作成済み 2026/11/20 09:30'), findsOneWidget);
    // Looked at again: made already, not made twice.
    expect(repo.reportClaims.length, 1);

    await tester.tap(find.byKey(const ValueKey('pcr-save-same_bill-9')));
    await tester.pumpAndSettle();
    expect(saver.saved.last.$1, '二重払いの資料_テスト商事_3,300.pdf');
    expect(saver.saved.last.$2.toList(), [9, 9]);

    await tester.tap(find.byKey(const ValueKey('pcr-open-same_bill-9')));
    await tester.pumpAndSettle();
    expect(find.text('at /bills/9'), findsOneWidget);
  });

  testWidgets('being made by another: said so, not claimed again; one that failed: why, and made again when asked', (tester) async {
    final other = _found(second: 10);
    final repo = FakeProcurementRepository()
      ..doublePayList = [_found(), other]
      ..payReportsOf['same_bill-7-9'] = const PcPayReport(id: 1, state: PcPayReportState.making)
      ..payReportsOf['same_bill-7-10'] = const PcPayReport(id: 2, state: PcPayReportState.failed, error: 'no file')
      // The server says the failed one is not to be tried yet.
      ..claimGives = false;
    await pumpPc(tester, const DashboardScreen(), repo, size: const Size(1400, 1600), overrides: _quick);
    await tester.pumpAndSettle();
    expect(repo.reportClaims, ['same_bill-7-10']);
    expect(find.text('作成中…'), findsOneWidget);
    expect(find.text('作成できませんでした: no file'), findsOneWidget);
    expect(find.byKey(const ValueKey('pcr-save-same_bill-9')), findsNothing);

    repo.claimGives = true;
    await tester.tap(find.byKey(const ValueKey('pcr-again-same_bill-10')));
    await tester.pumpAndSettle();
    expect(repo.reportClaims.last, 'same_bill-7-10 again');
    expect(find.byKey(const ValueKey('pcr-save-same_bill-10')), findsOneWidget);
  });

  testWidgets('a 資料 made from a finding since changed: made again; one that could not be built said failed', (tester) async {
    final repo = FakeProcurementRepository()
      ..doublePayList = [_found()]
      ..payReportsOf['same_bill-7-9'] = const PcPayReport(id: 1, state: PcPayReportState.ready, path: 'w5/dbl.pdf', current: false);
    await pumpPc(tester, const DashboardScreen(), repo, size: const Size(1400, 1600), overrides: [
      pcReportBuildProvider.overrideWithValue((l, d, files) async => throw StateError('no font')),
    ]);
    await tester.pumpAndSettle();
    // Made once; asked again after, but not to be tried again yet.
    expect(repo.reportClaims.toSet(), {'same_bill-7-9'});
    expect(repo.reportsDone.single.$4, contains('no font'));
    expect(find.textContaining('作成できませんでした'), findsOneWidget);
  });

  testWidgets('without the right to upload: shown, nothing made', (tester) async {
    final repo = FakeProcurementRepository()..doublePayList = [_found()];
    await pumpPc(tester, const DashboardScreen(), repo, size: const Size(1400, 1600), overrides: _quick, rights: const PcRights());
    await tester.pumpAndSettle();
    expect(repo.reportClaims, isEmpty);
    expect(find.text('作成待ち'), findsOneWidget);
  });

  testWidgets('nothing found: no section on the dashboard', (tester) async {
    final repo = FakeProcurementRepository();
    await pumpPc(tester, const DashboardScreen(), repo, overrides: _quick);
    expect(find.byKey(const ValueKey('pcr-section')), findsNothing);
  });

  test('a row: made and ready, to make, being made', () {
    final d = _found();
    expect(PcPayReportRow(finding: d).toMake, isTrue);
    const ready = PcPayReport(id: 1, state: PcPayReportState.ready, path: 'w1/x.pdf');
    expect(PcPayReportRow(finding: d, report: ready).ready, ready);
    expect(PcPayReportRow(finding: d, report: ready).toMake, isFalse);
    const old = PcPayReport(id: 1, state: PcPayReportState.ready, path: 'w1/x.pdf', current: false);
    expect([PcPayReportRow(finding: d, report: old).ready, PcPayReportRow(finding: d, report: old).toMake], [null, true]);
    const stale = PcPayReport(id: 1, state: PcPayReportState.making, stale: true);
    expect([PcPayReportRow(finding: d, report: stale).making, PcPayReportRow(finding: d, report: stale).toMake], [false, true]);
    final r = PcPayReportRow.fromJson(const {
      'finding': {'kind': 'over_paid', 'first': {'id': 3}, 'second': {'id': 3}},
      'report': {'id': 4, 'state': 'ready', 'path': 'w8/dbl.pdf', 'file_name': '資料.pdf', 'size': 10, 'current': true, 'finished_at': '2026-11-20T00:30:00Z'},
    });
    expect((r.finding.kind, r.report?.state, r.ready?.fileName, r.report?.finishedAt?.isUtc), (PcPayCheckKind.overPaid, PcPayReportState.ready, '資料.pdf', false));
  });
}
