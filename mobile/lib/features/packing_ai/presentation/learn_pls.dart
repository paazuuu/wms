import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../goods/data/goods_repository.dart';
import '../../procurement/data/file_rows.dart' show readSheetRows;
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/presentation/pc_file_read.dart' show pcPickFiles;
import '../../procurement/presentation/pc_ui.dart';
import '../../shipping/domain/own_pl.dart';
import '../data/packing_ai_repository.dart';
import '../domain/packing_ai.dart';

/// A finished packing list as an example: its pallets when it says them;
/// else what went into which carton (each line's note its 箱番号).
PkPacking exampleOfPl(PcOwnPl pl) {
  final lines = <PkLine>[];
  var box = '';
  for (final (i, r) in pl.rows.indexed) {
    if (r.box != null) box = r.box!;
    lines.add(PkLine(
      lineNo: i + 1,
      palletNo: pl.hasPallet ? r.palletNo : null,
      code: r.code,
      jan: r.jan,
      name: r.name,
      qty: r.qty.toDouble(),
      note: box.isEmpty ? null : '箱$box',
    ));
  }
  final nos = {for (final x in lines) if (x.palletNo != null) x.palletNo!}.toList()..sort();
  return (pallets: [for (final n in nos) PkPallet(no: n)], lines: lines);
}

/// 完了した PL をまとめて学習: any number of finished packing lists, read by
/// their headings (no AI): each product's carton, what the goods are called
/// (Description), and the list itself as an example — one of the same name
/// already there is not put in twice.
Future<void> learnPackingLists(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final files = await pcPickFiles();
  if (files.isEmpty || !context.mounted) return;
  final packing = ref.read(packingAiRepositoryProvider);
  final nav = Navigator.of(context, rootNavigator: true);
  final at = ValueNotifier<int>(0);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      content: ValueListenableBuilder<int>(
        valueListenable: at,
        builder: (_, n, __) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.plkBusy('$n', '${files.length}')),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: n / files.length),
        ]),
      ),
    ),
  );
  final had = {
    for (final e in (await packing.examples()).when(success: (d) => d, failure: (_) => const <PkExample>[])) e.packingFileName,
  };
  final read = <PcOwnPl>[];
  final fileNames = <String>[];
  final bad = <String>[];
  String? error;
  for (final f in files) {
    PcOwnPl? pl;
    try {
      final rows = readSheetRows(f.$1, f.$2);
      pl = rows == null ? null : pcReadOwnPl(rows);
    } catch (_) {
      pl = null;
    }
    if (pl == null || pl.rows.isEmpty) {
      bad.add(f.$1);
    } else {
      read.add(pl);
      fileNames.add(f.$1);
      if (had.add(f.$1)) {
        final r = await packing.saveExample(
          title: f.$1.replaceFirst(RegExp(r'\.[A-Za-z]+$'), ''),
          note: pl.hasPallet ? null : l.plkNoPallet('${pl.boxes}'),
          packingFile: (name: f.$1, bytes: f.$2),
          orderLines: const [],
          packing: exampleOfPl(pl),
        );
        if (r case ApiFailure(:final message)) error ??= message;
      }
    }
    at.value++;
  }
  final got = pcOwnPlLearn(read);
  var cartons = 0, names = 0;
  void keep(ApiResult<int> r, void Function(int) ok) => r.when(success: ok, failure: (e) => error ??= e.message);
  if (got.cartons.isNotEmpty) {
    keep(await ref.read(procurementRepositoryProvider).cartonLearn(got.cartons), (n) => cartons = n);
    // By supplier (0319): the one that delivered it, when there is just one.
    for (final (i, pl) in read.indexed) {
      final seen = pcOwnPlCartons(pl);
      if (seen.isNotEmpty) keep(await ref.read(procurementRepositoryProvider).cartonRecord(fileNames[i], seen), (_) {});
    }
  }
  if (got.names.isNotEmpty) keep(await ref.read(goodsRepositoryProvider).learn(got.names), (n) => names = n);
  nav.pop();
  if (!context.mounted) return;
  ref.invalidate(pkExamplesProvider);
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      key: const ValueKey('learn-pls-done'),
      title: Text(l.plkDone('${read.length}')),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.plkDoneBody('$cartons', '$names')),
          if (bad.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l.plkBad(bad.join('、')), style: TextStyle(color: Colors.amber.shade800)),
          ],
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(pcErrorText(l, error!), style: TextStyle(color: Theme.of(c).colorScheme.error)),
          ],
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(MaterialLocalizations.of(c).closeButtonLabel))],
    ),
  );
}
