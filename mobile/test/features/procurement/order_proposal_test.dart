import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/core/export/xlsx.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/order_proposal.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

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
    expect(find.byKey(const ValueKey('proposal-screen')), findsNothing);
  });
}
