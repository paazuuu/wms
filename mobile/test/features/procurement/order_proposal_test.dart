import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/next_work.dart';
import 'package:wms_mobile/features/procurement/presentation/order_change.dart';
import 'package:wms_mobile/features/procurement/presentation/order_proposal.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

/// Saved files: their names.
class _Picker extends FilePicker {
  final saved = <String>[];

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
    saved.add(fileName ?? '');
    return fileName;
  }
}

// After the supplier's answer: one in stock, one in part, one none, one not answered.
const _c = PcCase(
  id: 1,
  caseNo: 'PC-000038',
  supplierName: '新東光',
  status: PcStatus.answered,
  lines: [
    PcLine(id: 11, lineNo: 1, productCode: 'TN-100B', janCode: '4909999000014', wished: 50, available: 'yes', availableQty: 50),
    PcLine(id: 12, lineNo: 2, productCode: 'TN-200B', janCode: '4909999000021', wished: 7000, available: 'partial', availableQty: 1400),
    PcLine(id: 13, lineNo: 3, productCode: 'TN-300B', janCode: '4909999000038', wished: 30, available: 'no', availableQty: 0),
    PcLine(id: 14, lineNo: 4, productCode: 'TN-400B', janCode: '4909999000045', wished: 50),
  ],
);

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);
  test('what to order after the answer: all of what is in stock, all it can give of a part, nothing of none or no answer', () {
    expect(_c.lines.map((x) => pcPropose(x).qty), [50, 1400, 0, 0]);
    expect(_c.lines.map((x) => pcPropose(x).why),
        [PcProposeWhy.yes, PcProposeWhy.partial, PcProposeWhy.no, PcProposeWhy.none]);
    // An answer of あり with less than wished (before 一部 was set) is a part.
    expect(pcPropose(const PcLine(wished: 10, available: 'yes', availableQty: 4)).why, PcProposeWhy.partial);
  });

  test('the proposal as the 正式発注書: those ordered above with their total, those not ordered below their own heading', () {
    final l = AppLocalizationsJa();
    final lines = [
      for (final x in _c.lines) (line: x, qty: pcPropose(x).qty, why: pcPropose(x).why.name, partial: pcPropose(x).why == PcProposeWhy.partial),
    ];
    final rows = readXlsxSheets(pcProposalXlsx(l, _c, lines), keepRowNumbers: false).single.rows.map((r) => r.join('|')).toList();
    final total = rows.indexWhere((r) => r.contains('合計'));
    final cancel = rows.indexWhere((r) => r.startsWith('発注しない商品（取り消し）'));
    expect(rows.indexWhere((r) => r.contains('TN-100B')) < total, isTrue);
    expect(rows.indexWhere((r) => r.contains('TN-200B')) < total, isTrue);
    expect(rows[total], contains('7050|||1450'));
    expect(cancel > total, isTrue);
    expect(rows.indexWhere((r) => r.contains('TN-300B')) > cancel, isTrue);
    expect(rows.indexWhere((r) => r.contains('TN-400B')) > cancel, isTrue);
    expect(rows.firstWhere((r) => r.contains('TN-400B')), contains('未回答'));
  });

  testWidgets('the proposal is changed by hand, saved as Excel, and recorded as the order', (tester) async {
    final repo = FakeProcurementRepository(cases: [_c]);
    var recorded = false;
    await pumpPc(
        tester,
        Builder(
          builder: (context) => Center(
            child: TextButton(onPressed: () async => recorded = await pcOpenProposal(context, _c), child: const Text('open')),
          ),
        ),
        repo,
        size: const Size(1700, 1200));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('発注する商品：2 行・計 1,450 個'), findsOneWidget);
    expect(find.text('発注しない商品（なし・未回答・取り消し）：2 行'), findsOneWidget);
    // A count typed on a row below moves it up; 0 moves one down.
    await tester.enterText(find.byKey(const ValueKey('pp-qty-14')), '20');
    await tester.enterText(find.byKey(const ValueKey('pp-qty-11')), '0');
    await tester.pump();
    expect(find.text('発注する商品：2 行・計 1,420 個'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pp-record')));
    await tester.pumpAndSettle();
    final (caseId, kind, lines, _) = repo.steps.single;
    expect((caseId, kind), (1, PcStepKind.confirm));
    expect(lines.map((x) => (x.id, x.confirmed)), [(11, 0), (12, 1400), (13, 0), (14, 20)]);
    expect(recorded, isTrue);
    // Registered as the 正式発注書: its Excel, named by today, kept with the step.
    expect(repo.attached.single.$3, matches(RegExp(r'^\d{8}_正式発注書\.xlsx$')));
    expect(find.byKey(const ValueKey('proposal-screen')), findsNothing);
  });

  test('the 正式発注書 is named by today', () {
    expect(pcPurchaseOrderFileName(AppLocalizationsJa(), DateTime(2026, 12, 14)), '20261214_正式発注書.xlsx');
  });

  testWidgets('after the order: a part cancelled, a product cancelled whole, a product added — never below what came', (tester) async {
    const c = PcCase(
      id: 2,
      caseNo: 'PC-000040',
      supplierName: '新東光',
      status: PcStatus.confirmed,
      lines: [
        PcLine(id: 21, lineNo: 1, productCode: 'TN-100B', janCode: '4909999000014', wished: 100, confirmed: 100),
        PcLine(id: 22, lineNo: 2, productCode: 'TN-200B', janCode: '4909999000021', wished: 50, confirmed: 50, delivered: 20),
        PcLine(id: 23, lineNo: 3, productCode: 'TN-300B', janCode: '4909999000038', wished: 30, confirmed: 30),
      ],
    );
    final repo = FakeProcurementRepository(cases: [c]);
    await pumpPc(
        tester,
        Builder(
          builder: (context) => Center(child: TextButton(onPressed: () => pcOpenOrderChange(context, c), child: const Text('open'))),
        ),
        repo,
        size: const Size(1700, 1400));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('正式発注する商品：3 行・計 180 個'), findsOneWidget);
    // Not below the 20 delivered.
    await tester.enterText(find.byKey(const ValueKey('ch-qty-22')), '10');
    await tester.tap(find.byKey(const ValueKey('ch-save')));
    await tester.pump();
    expect(find.text('TN-200B は納品済み 20 より少なくできません'), findsOneWidget);
    expect(repo.cancelled, isEmpty);
    // A part of line 1, line 3 whole, and a product added.
    await tester.enterText(find.byKey(const ValueKey('ch-qty-22')), '50');
    await tester.enterText(find.byKey(const ValueKey('ch-qty-21')), '60');
    await tester.enterText(find.byKey(const ValueKey('ch-qty-23')), '0');
    await tester.enterText(find.byKey(const ValueKey('ch-note')), '納期に間に合わない');
    await tester.tap(find.byKey(const ValueKey('ch-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('ch-add-code-0')), 'ZZ-1');
    await tester.enterText(find.byKey(const ValueKey('ch-add-qty-0')), '5');
    await tester.pump();
    expect(find.text('取り消した商品（キャンセル）：1 行'), findsOneWidget);
    expect(find.text('キャンセル 40'), findsOneWidget);
    expect(find.text('商品ごとキャンセル'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ch-save')));
    await tester.pumpAndSettle();
    final (caseId, cuts, note) = repo.cancelled.single;
    expect((caseId, note), (2, '納期に間に合わない'));
    expect(cuts, [(21, 40), (23, 30)]);
    expect(repo.addedCaseLines.single.$2.single.productCode, 'ZZ-1');
    final (_, kind, lines, _) = repo.steps.single;
    expect(kind, PcStepKind.confirm);
    expect(lines.map((x) => (x.id, x.confirmed)), [(900, 5)]);
    expect(repo.attached.single.$3, matches(RegExp(r'^\d{8}_正式発注書\.xlsx$')));
    expect(find.byKey(const ValueKey('order-change-screen')), findsNothing);
    // Given to send: the 正式発注書 as it now stands, and the cancellation notice.
    // Kept with the case, so saved under its number in the order (0284).
    expect(picker.saved.any((n) => RegExp(r'^OD-\d{6}-\d{3}_\d{8}_正式発注書\.xlsx$').hasMatch(n)), isTrue);
    expect(picker.saved.any((n) => n.endsWith('_キャンセルのご連絡.xlsx')), isTrue);
  });
  testWidgets('the 最終案 is recorded as the 正式発注 in one go: its counts, those at 0 struck below, the 正式発注書 kept and saved', (tester) async {
    const c = PcCase(
      id: 3,
      caseNo: 'PC-000041',
      supplierName: '新東光',
      status: PcStatus.replied,
      lines: [
        PcLine(id: 31, lineNo: 1, productCode: 'TN-100B', janCode: '4909999000014', wished: 50, available: 'yes', availableQty: 50, reply: 50),
        PcLine(id: 32, lineNo: 2, productCode: 'TN-200B', janCode: '4909999000021', wished: 7000, available: 'partial', availableQty: 1400, reply: 1400),
        PcLine(id: 33, lineNo: 3, productCode: 'TN-300B', janCode: '4909999000038', wished: 30, available: 'no', availableQty: 0, reply: 0),
      ],
    );
    expect(pcCanOrderFinal(c), isTrue);
    expect(pcCanOrderFinal(_c), isFalse);
    final l = AppLocalizationsJa();
    final rows = readXlsxSheets(pcProposalXlsx(l, c, pcFinalOrderLines(l, c)), keepRowNumbers: false).single.rows.map((r) => r.join('|')).toList();
    final cancel = rows.indexWhere((r) => r.startsWith('発注しない商品（取り消し）'));
    expect(rows.indexWhere((r) => r.contains('TN-300B')) > cancel, isTrue);
    expect(rows.firstWhere((r) => r.contains('TN-100B')), contains('最終案のとおり'));

    final repo = FakeProcurementRepository(cases: [c]);
    var recorded = false;
    picker.saved.clear();
    await pumpPc(
        tester,
        Builder(
          builder: (context) => Scaffold(
              body: Center(
                  child: TextButton(onPressed: () async => recorded = await pcOrderFinal(context, c), child: const Text('open')))),
        ),
        repo,
        size: const Size(1400, 1000));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 行・計 1,450 個'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('final-order-do')));
    await tester.pumpAndSettle();
    final (caseId, kind, lines, _) = repo.steps.single;
    expect((caseId, kind), (3, PcStepKind.confirm));
    expect(lines.map((x) => (x.id, x.confirmed)), [(31, 50), (32, 1400), (33, 0)]);
    expect(repo.attached.single.$3, matches(RegExp(r'^\d{8}_正式発注書\.xlsx$')));
    expect(picker.saved.single, matches(RegExp(r'^\d{8}_正式発注書\.xlsx$')));
    expect(recorded, isTrue);
    expect(find.text('最終案を正式発注として登録しました。正式発注書を保存しました'), findsOneWidget);
  });
  testWidgets('the case shows the one button once the 最終案 is recorded, and goes on to the next step after it', (tester) async {
    const c = PcCase(
      id: 4,
      caseNo: 'PC-000042',
      supplierName: '新東光',
      status: PcStatus.replied,
      lines: [PcLine(id: 41, lineNo: 1, productCode: 'TN-100B', janCode: '4909999000014', wished: 50, reply: 40)],
    );
    final repo = FakeProcurementRepository(cases: [c]);
    var changed = 0;
    await pumpPc(tester, Scaffold(body: SingleChildScrollView(child: PcCaseNextWork(c, onChanged: () => changed++))), repo,
        size: const Size(1600, 1000));
    expect(find.byKey(const ValueKey('final-order')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('final-order')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('final-order-do')));
    await tester.pumpAndSettle();
    expect(repo.steps.single.$3.single.confirmed, 40);
    expect(find.byKey(const ValueKey('step-done-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('guide-later')));
    await tester.pumpAndSettle();
    expect(changed, greaterThan(0));
  });
}
