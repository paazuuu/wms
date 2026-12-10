import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wms_mobile/features/procurement/data/procurement_repository.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/procurement/presentation/lines_editor.dart';
import 'package:wms_mobile/features/procurement/presentation/order_new_screen.dart';
import 'package:wms_mobile/features/procurement/presentation/pc_ui.dart';
import 'package:wms_mobile/l10n/app_localizations.dart';

import '../../support/fake_procurement_repository.dart';
import '../../support/pump.dart';

class _Picker extends FilePicker {
  final toPick = <PlatformFile>[];

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      toPick.isEmpty ? null : FilePickerResult([toPick.removeAt(0)]);
}

void main() {
  final picker = _Picker();
  setUpAll(() => FilePicker.platform = picker);

  testWidgets('while reading, a wide screen shows a larger window and the AI\'s steps as the server reports them', (tester) async {
    final done = Completer<void>();
    final repo = FakeProcurementRepository(
      readResult: const PcRead(lines: [PcLine(productCode: 'TN-100B', janCode: '4909999000014', wished: 6)]),
    )
      ..readDelay = done.future
      ..progressLines = [
        (at: DateTime.now(), state: 'done', text: '表を受け取りました（40 行）'),
        (at: DateTime.now(), state: 'running', text: 'AIが表の明細を1行ずつ読み取っています'),
      ];
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1600, 1400));
    picker.toPick.add(PlatformFile(name: '20261127注文_テスト.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('start-read')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('ai-work-log')), findsOneWidget);
    expect(find.textContaining('20261127注文_テスト.pdf（1 KB）を送りました'), findsOneWidget);
    expect(find.textContaining('表を受け取りました（40 行）'), findsOneWidget);
    expect(find.textContaining('AIが表の明細を1行ずつ読み取っています'), findsOneWidget);
    expect(tester.getSize(find.byType(AlertDialog)).width, greaterThan(700));
    expect(repo.jobs.single, startsWith('rd-'));
    done.complete();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byKey(const ValueKey('ai-work-log')), findsNothing);
  });

  testWidgets('an Excel is read at once by its headings: only a bar, no pointers and no log', (tester) async {
    final done = Completer<void>();
    final repo = FakeProcurementRepository(
      readResult: const PcRead(lines: [PcLine(productCode: 'TN-100B', janCode: '4909999000014', wished: 6)]),
    )..readDelay = done.future;
    await pumpPc(tester, const OrderNewScreen(), repo, size: const Size(1600, 1400));
    picker.toPick.add(PlatformFile(name: '20261127注文_テスト.xlsx', size: 3, bytes: Uint8List.fromList([1, 2, 3])));
    await tester.tap(find.byKey(const ValueKey('start-read')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('reading-sheet')), findsOneWidget);
    expect(find.text('表を読み取っています…'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-work-log')), findsNothing);
    expect(find.byKey(const ValueKey('reading-swarm')), findsNothing);
    done.complete();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byKey(const ValueKey('reading-sheet')), findsNothing);
  });

  testWidgets('the JAN window closes itself, not the page, inside the menu shell (its own navigator)', (tester) async {
    final repo = FakeProcurementRepository()..perRound = 1;
    final rows = [PcEditRow(const PcLine(), read: const PcLine(productCode: 'TN-100B')), PcEditRow(const PcLine(), read: const PcLine(productCode: 'TN-200B'))];
    final router = GoRouter(initialLocation: '/orders/new', routes: [
      ShellRoute(
        builder: (_, __, child) => Scaffold(body: child),
        routes: [
          GoRoute(path: '/orders', builder: (_, __) => const Text('orders list')),
          GoRoute(
            path: '/orders/new',
            builder: (_, __) => Consumer(
              builder: (context, ref, _) => Center(
                child: TextButton(
                  onPressed: () => pcFindJansWithProgress(context, repo, rows),
                  child: const Text('find'),
                ),
              ),
            ),
          ),
        ],
      ),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [procurementRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('ja'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('find'));
    await tester.pumpAndSettle();
    expect(repo.findRounds, hasLength(2));
    // The page is still there, and the window is gone.
    expect(find.text('find'), findsOneWidget);
    expect(find.text('orders list'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
