import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_result.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../data/double_pay_pdf.dart';
import '../data/procurement_repository.dart';
import '../domain/double_pay.dart';
import 'bill_screen.dart';
import 'pc_ui.dart';

// 二重払いの資料を裏で作る (0304): each finding of the 二重払いの検査 gets its
// 資料 (PDF) made in the background — by the app of whoever has the right to
// upload, while they work on — kept, and shown on the dashboard once made.

/// Each finding now open with its latest 資料.
final pcPayReportsProvider = FutureProvider.autoDispose<List<PcPayReportRow>>((ref) async {
  final r = await ref.watch(procurementRepositoryProvider).payReports();
  return r.when(success: (d) => d, failure: (m) => throw m);
});

/// How a finding's 資料 is made: its papers' files to the PDF. A test puts
/// a quick one in its place.
typedef PcReportBuild = Future<Uint8List> Function(AppLocalizations l, PcDoublePay d, Map<String, Uint8List> files);

final pcReportBuildProvider = Provider<PcReportBuild>((ref) => (l, d, files) => buildDoublePayPdf(l, d, files: files));

/// A finding's 資料, its file's name: 二重払いの資料_テスト商事_2,200.pdf.
String pcPayReportName(AppLocalizations l, PcDoublePay d) {
  final who = (d.supplierName ?? '').replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '');
  return '${l.dblTitle}_${who}_${fmtMoney(d.amount)}.pdf';
}

/// A finding's 資料 made now: its papers' files fetched, the PDF built.
Future<Uint8List> pcPayReportBytes(Ref ref, AppLocalizations l, PcDoublePay d) async {
  final repo = ref.read(procurementRepositoryProvider);
  final files = <String, Uint8List>{};
  for (final p in d.papers) {
    final path = p.path;
    if (path == null || files.containsKey(path)) continue;
    final got = await repo.fileBytes(path);
    if (got case ApiSuccess(:final data)) files[path] = data;
  }
  return ref.read(pcReportBuildProvider)(l, d, files);
}

bool _same(PcDoublePay a, PcDoublePay b) => a.kind == b.kind && a.first.id == b.first.id && a.second.id == b.second.id;

/// Makes the 資料 in the background, one at a time: each finding with none
/// (or one made before it changed) is claimed, made, kept and said made.
/// Its state: the tags of the 資料 being made here now.
class PcReportMaker extends Notifier<Set<String>> {
  bool _running = false;
  bool _more = false;

  /// Told of each 資料 made here (the app shell says so on screen).
  void Function(PcDoublePay d)? onMade;

  @override
  Set<String> build() => const {};

  /// Look for 資料 to make, and make them. [again]: a finding whose 資料 could
  /// not be made, asked again by a person. Nothing without the right to
  /// upload; asked while running, it looks again once done.
  Future<void> run(AppLocalizations l, {PcDoublePay? again}) async {
    final rights = ref.read(pcRightsProvider);
    if (!(rights.receive || rights.ship)) return;
    if (_running) {
      _more = true;
      return;
    }
    _running = true;
    try {
      var asked = again;
      do {
        _more = false;
        final repo = ref.read(procurementRepositoryProvider);
        final rows = switch (await repo.payReports()) { ApiSuccess(:final data) => data, _ => const <PcPayReportRow>[] };
        for (final row in rows) {
          final d = row.finding;
          final mine = asked != null && _same(asked, d);
          if (!row.toMake && !mine) continue;
          final claim = switch (await repo.payReportClaim(d, again: mine)) { ApiSuccess(:final data) => data, _ => null };
          if (claim == null) continue;
          final tag = pcPayCheckTag(d);
          state = {...state, tag};
          ref.invalidate(pcPayReportsProvider);
          var made = false;
          try {
            final bytes = await pcPayReportBytes(ref, l, d);
            final done = await repo.payReportDone(claim.id, folder: claim.folder, fileName: pcPayReportName(l, d), bytes: bytes);
            made = done is ApiSuccess<bool>;
          } catch (e) {
            await repo.payReportDone(claim.id, error: '$e');
          }
          state = {...state}..remove(tag);
          ref.invalidate(pcPayReportsProvider);
          if (made) onMade?.call(d);
        }
        asked = null;
      } while (_more);
    } finally {
      _running = false;
    }
  }
}

final pcReportMakerProvider = NotifierProvider<PcReportMaker, Set<String>>(PcReportMaker.new);

/// A finding's 資料 saved: the one made in the background when there is
/// one made from it as it is now; null when there is none (to be made here).
Future<bool> pcSaveMadeReport(WidgetRef ref, PcDoublePay d) async {
  final rows = ref.read(pcPayReportsProvider).valueOrNull ?? const <PcPayReportRow>[];
  final r = rows.where((x) => _same(x.finding, d)).firstOrNull?.ready;
  if (r == null) return false;
  final got = await ref.read(procurementRepositoryProvider).fileBytes(r.path!);
  if (got case ApiSuccess(:final data)) {
    await pcSaveOnly(r.fileName ?? 'report.pdf', data);
    return true;
  }
  return false;
}

/// The dashboard's 二重払いの資料: each finding open, its 資料 made (to save),
/// being made, waiting or failed (to make again). Nothing when none is open.
class PcPayReportsSection extends ConsumerWidget {
  const PcPayReportsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Each time the list is looked at, what is still to make is made.
    ref.listen(pcPayReportsProvider, (_, next) {
      if (next.valueOrNull?.any((r) => r.toMake) ?? false) ref.read(pcReportMakerProvider.notifier).run(l);
    });
    final rows = ref.watch(pcPayReportsProvider).valueOrNull ?? const <PcPayReportRow>[];
    if (rows.isEmpty) return const SizedBox.shrink();
    final here = ref.watch(pcReportMakerProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PcSection(
        key: const ValueKey('pcr-section'),
        title: l.pcrTitle,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.pcrHelp, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          for (final row in rows) _ReportRow(row: row, makingHere: here.contains(pcPayCheckTag(row.finding))),
        ]),
      ),
    );
  }
}

class _ReportRow extends ConsumerStatefulWidget {
  const _ReportRow({required this.row, required this.makingHere});

  final PcPayReportRow row;
  final bool makingHere;

  @override
  ConsumerState<_ReportRow> createState() => _ReportRowState();
}

class _ReportRowState extends ConsumerState<_ReportRow> {
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await pcSaveMadeReport(ref, widget.row.finding);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) pcToast(context, AppLocalizations.of(context).pckFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final row = widget.row;
    final d = row.finding;
    final r = row.report;
    final tag = pcPayCheckTag(d);
    final color = pcDoublePayColor(context, d);
    final ready = row.ready;
    final making = widget.makingHere || row.making;
    final failed = !making && r != null && r.current && r.state == PcPayReportState.failed;
    final (String status, Color statusColor) = ready != null
        ? (l.pcrReady(fmtAt(ready.finishedAt)), t.colorScheme.primary)
        : making
            ? (l.pcrMaking, Colors.amber.shade800)
            : failed
                ? (l.pcrFailed(r.error ?? ''), t.colorScheme.error)
                : r != null && !r.current
                    ? (l.pcrRemaking, Colors.amber.shade800)
                    : (l.pcrWaiting, Colors.amber.shade800);
    return Padding(
      key: ValueKey('pcr-$tag'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(Icons.picture_as_pdf_outlined, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text([if (d.supplierName != null) d.supplierName!, pcPayCheckText(l, d)].join('  '),
                style: TextStyle(color: color, fontWeight: FontWeight.w700)),
            Row(children: [
              if (making) ...[
                Icon(Icons.hourglass_top, size: 14, color: Colors.amber.shade800),
                const SizedBox(width: 6),
              ],
              Flexible(child: Text(status, key: ValueKey('pcr-state-$tag'), style: t.textTheme.bodySmall?.copyWith(color: statusColor))),
            ]),
          ]),
        ),
        const SizedBox(width: 8),
        Wrap(spacing: 6, children: [
          if (ready != null)
            FilledButton.tonalIcon(
              key: ValueKey('pcr-save-$tag'),
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.download_outlined, size: 18),
              label: Text(l.pcrSave),
            ),
          if (failed && (ref.watch(pcRightsProvider).receive || ref.watch(pcRightsProvider).ship))
            TextButton(
              key: ValueKey('pcr-again-$tag'),
              onPressed: () => ref.read(pcReportMakerProvider.notifier).run(l, again: d),
              child: Text(l.pcrAgain),
            ),
          TextButton(
            key: ValueKey('pcr-open-$tag'),
            onPressed: () => context.go(AppRoutes.bill(d.second.id)),
            child: Text(l.pcrOpenBill),
          ),
        ]),
      ]),
    );
  }
}
