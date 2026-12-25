import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../core/ui/ai_work_log.dart';
import '../../../core/ui/reading_swarm.dart';
import '../../../core/ui/file_drop.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/jan_photos.dart';
import '../../masters/data/masters_repository.dart';
import '../../ai_harness/domain/ai_harness.dart';
import '../data/file_rows.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'order_fill.dart';
import 'pc_ui.dart';

/// A file chosen and read into lines.
class PcPicked {
  const PcPicked(this.name, this.bytes, this.read);

  final String name;
  final Uint8List bytes;
  final PcRead read;
}

/// A file handed over to the screen that records it (書類を入れる).
typedef PcHandOver = ({String name, Uint8List bytes, Named? supplier});

const pcFileExtensions = ['xlsx', 'xlsm', 'csv', 'tsv', 'txt', 'pdf', 'png', 'jpg', 'jpeg', 'webp'];

/// Asks for a file (Excel, CSV, PDF or a picture) and reads it for [kind]:
/// a sheet's rows are sent as they are, a PDF or picture is read by the AI.
/// Null when no file was chosen, the reading was cancelled, or it failed
/// (the person is told).
/// [expect]: the case's lines, for the AI to match what it reads to (0253).
Future<PcPicked?> pcPickAndRead(BuildContext context, WidgetRef ref, PcStepKind kind, {List<PcLine> expect = const []}) async {
  final r = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      // The 正式発注 may be the mail itself, as downloaded from Gmail.
      allowedExtensions:
          kind == PcStepKind.reply || kind == PcStepKind.confirm ? [...pcFileExtensions, 'eml'] : pcFileExtensions);
  final f = r?.files.firstOrNull;
  if (f?.bytes == null || !context.mounted) return null;
  return pcReadBytes(context, ref, kind, f!.name, f.bytes!, expect: expect);
}

/// [bytes] (a file named [name]) read for [kind], with the reading window.
Future<PcPicked?> pcReadBytes(BuildContext context, WidgetRef ref, PcStepKind kind, String name, Uint8List bytes,
    {List<PcLine> expect = const []}) async {
  final repo = ref.read(procurementRepositoryProvider);
  // The sheets of a workbook that hold a table, and the one read (0328).
  var sheets = const <String>[];
  String? sheet;
  try {
    final book = readBook(name, bytes);
    if (book != null && book.sheets.isNotEmpty) {
      sheets = [for (final (i, s) in book.sheets.indexed) if (i == book.pick || sheetHeads(s.rows) != null) s.name];
      sheet = book.sheets[book.pick].name;
    }
  } catch (_) {
    // No workbook it can open: the reading says so.
  }
  while (true) {
    if (!context.mounted) return null;
    final got = await _readOnce(context, repo, kind, name, bytes, expect, sheets.length > 1 ? sheet : null);
    if (got == null) return null;
    // A new order shows its checks on its own screen; the others here.
    final look = kind == PcStepKind.inquiry ? const <AiProblem>[] : got.harness?.problems ?? const <AiProblem>[];
    if (context.mounted && (sheets.length > 1 || look.isNotEmpty)) {
      final other = await showDialog<String>(
        context: context,
        builder: (_) => PcReadNotes(sheets: sheets, sheet: sheet, problems: look),
      );
      if (other != null && other != sheet) {
        sheet = other;
        continue;
      }
    }
    if (context.mounted && ref.read(pcRightsProvider).edit) unawaited(_keepPhotos(context, ref, name, bytes));
    return PcPicked(name, bytes, got);
  }
}

/// What a person should look at in a file just read: which sheet of the
/// workbook it was (another can be chosen: its name is given back), and
/// what the checks said.
class PcReadNotes extends StatelessWidget {
  const PcReadNotes({super.key, required this.sheets, required this.sheet, required this.problems});

  final List<String> sheets;
  final String? sheet;
  final List<AiProblem> problems;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return AlertDialog(
      key: const ValueKey('read-notes'),
      title: Text(l.rdnTitle),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (sheets.length > 1) ...[
              DropdownButtonFormField<String>(
                key: const ValueKey('read-sheet'),
                initialValue: sheet,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.rdnSheet),
                items: [for (final s in sheets) DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))],
                onChanged: (v) {
                  if (v != null && v != sheet) Navigator.of(context).pop(v);
                },
              ),
              const SizedBox(height: 12),
            ],
            if (problems.isNotEmpty) ...[
              Text(l.rdnLook, style: t.textTheme.titleSmall),
              for (final p in problems)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(p.severity == 'error' ? Icons.error_outline : Icons.warning_amber,
                        size: 18, color: p.severity == 'error' ? t.colorScheme.error : Colors.amber.shade800),
                    const SizedBox(width: 6),
                    Expanded(child: Text(p.message)),
                  ]),
                ),
            ],
          ]),
        ),
      ),
      actions: [FilledButton(key: const ValueKey('read-notes-ok'), onPressed: () => Navigator.of(context).pop(), child: Text(l.rdnOk))],
    );
  }
}

/// One reading of [bytes], with its window; null when cancelled or failed.
Future<PcRead?> _readOnce(BuildContext context, ProcurementRepository repo, PcStepKind kind, String name, Uint8List bytes,
    List<PcLine> expect, String? sheet) {
  // The reading reports each step under this id, for the work log (0256).
  final job = 'rd-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 30)}';
  final read = repo.read(kind, name, bytes, expect: expect, job: job, sheet: sheet);
  return showDialog<PcRead>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ReadingDialog(
      fileName: name,
      size: bytes.length,
      expected: expect.length,
      reading: read,
      progress: () => repo.progress(job),
    ),
  );
}

/// The product pictures on the rows of an Excel just read, kept for the
/// search with pictures (0308) — behind the work, saying so when some were.
Future<void> _keepPhotos(BuildContext context, WidgetRef ref, String name, Uint8List bytes) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final version = ref.read(janPhotosKeptProvider.notifier);
  final n = await keepSheetPhotos(() => ref.read(janPhotoRepositoryProvider), name, bytes);
  if (n == 0) return;
  if (version.mounted) version.state++;
  if (messenger != null && messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(l.picFromFile('$n'))));
}

/// A document kept in 書類 — one made or edited in ONLYOFFICE, its newest
/// version — chosen and read for [kind], as a file from the computer would
/// be. Null when none was chosen or the reading did not finish.
Future<PcPicked?> pcPickDocAndRead(BuildContext context, WidgetRef ref, PcStepKind kind, {List<PcLine> expect = const []}) async {
  final doc = await showDialog<PcDoc>(
    context: context,
    useRootNavigator: true,
    builder: (_) => const PcDocPickDialog(),
  );
  if (doc == null || !context.mounted) return null;
  final bytes = await pcRun(context, ref.read(procurementRepositoryProvider).fileBytes(doc.path));
  if (bytes == null || !context.mounted) return null;
  return pcReadBytes(context, ref, kind, doc.fileName, bytes, expect: expect);
}

/// Whether a document can be read (a sheet, a PDF or a picture).
bool pcDocReadable(PcDoc d) => pcFileExtensions.contains(d.fileName.split('.').last.toLowerCase());

/// The documents in 書類 that can be read, newest first, narrowed by a word;
/// the one tapped is given back.
class PcDocPickDialog extends ConsumerStatefulWidget {
  const PcDocPickDialog({super.key});

  @override
  ConsumerState<PcDocPickDialog> createState() => _PcDocPickDialogState();
}

class _PcDocPickDialogState extends ConsumerState<PcDocPickDialog> {
  String _q = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _reload() => ref.invalidate(pcDocsProvider);

  /// A new 発注表 (the headings the reading knows) kept as a 作業用の書類 and
  /// opened in ONLYOFFICE; once saved there, it is chosen here.
  Future<void> _newSheet() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final name = '${l.pcWorkSheetFile}_${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}.xlsx';
    final doc = await pcRun(context, repo.addWorkDoc(name, pcWishListXlsx(l, const [], orderedOn: now), title: l.pcWorkSheetFile));
    if (doc == null || !mounted) return;
    _reload();
    await pcOpenInOffice(context, repo, doc);
  }

  /// A file from the computer kept as a 作業用の書類 (to edit in ONLYOFFICE,
  /// or to read from here).
  Future<void> _upload() async {
    final r = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: pcFileExtensions);
    final f = r?.files.firstOrNull;
    if (f?.bytes == null || !mounted) return;
    await _keepWork(f!.name, f.bytes!);
  }

  /// A file (chosen or dropped) kept as a 作業用の書類.
  Future<void> _keepWork(String name, Uint8List bytes) async {
    final repo = ref.read(procurementRepositoryProvider);
    final doc = await pcRun(context, repo.addWorkDoc(name, bytes));
    if (doc == null || !mounted) return;
    _reload();
    pcToast(context, AppLocalizations.of(context).pcWorkDocKept(name));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final docs = ref.watch(pcDocsProvider((null, _q.trim().isEmpty ? null : _q.trim(), true)));
    return AlertDialog(
      title: Text(l.pcFromDocsTitle),
      content: SizedBox(
        width: 640,
        height: 460,
        child: FileDropTarget(
          key: const ValueKey('doc-drop'),
          extensions: pcFileExtensions,
          onFile: _keepWork,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.pcFromDocsHint, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton.tonalIcon(
              key: const ValueKey('doc-new-sheet'),
              onPressed: _newSheet,
              icon: const Icon(Icons.post_add),
              label: Text(l.pcWorkSheetNew),
            ),
            OutlinedButton.icon(
              key: const ValueKey('doc-upload'),
              onPressed: _upload,
              icon: const Icon(Icons.upload_file),
              label: Text(l.pcWorkDocUpload),
            ),
            IconButton(key: const ValueKey('doc-reload'), tooltip: l.pcReload, onPressed: _reload, icon: const Icon(Icons.refresh)),
          ]),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('doc-pick-q'),
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.pcFromDocsSearch, isDense: true),
            onChanged: (v) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 300), () {
                if (mounted) setState(() => _q = v);
              });
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: docs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (rows) {
                final list = [for (final r in rows) if (pcDocReadable(r.doc)) r];
                if (list.isEmpty) return Center(child: Text(l.pcFromDocsNone));
                return ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final r = list[i];
                    final sheet = RegExp(r'\.(xlsx|xlsm|csv|tsv)$', caseSensitive: false).hasMatch(r.doc.fileName);
                    return ListTile(
                      key: ValueKey('doc-pick-${r.doc.id}'),
                      dense: true,
                      leading: Icon(sheet ? Icons.table_chart_outlined : Icons.description_outlined, color: sheet ? Colors.green.shade700 : null),
                      title: Text(r.doc.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        [
                          pcDocLabel(l, r.doc.kind),
                          'v${r.doc.version}',
                          if (r.orderNo != null) r.orderNo!,
                          if (r.supplierName != null) r.supplierName!,
                          fmtAt(r.doc.at),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => Navigator.of(context).pop(r.doc),
                    );
                  },
                );
              },
            ),
          ),
        ]),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel))],
    );
  }
}

class _ReadingDialog extends StatefulWidget {
  const _ReadingDialog({
    required this.fileName,
    required this.size,
    required this.expected,
    required this.reading,
    required this.progress,
  });

  final String fileName;
  final int size;

  /// How many of the case's products were given to match to.
  final int expected;
  final Future<ApiResult<PcRead>> reading;
  final Future<ApiResult<List<PcProgressLine>>> Function() progress;

  @override
  State<_ReadingDialog> createState() => _ReadingDialogState();
}

/// Whether a file is a sheet (Excel, CSV): read at once by its headings —
/// no AI, so no moving pointers and no work log while it is read (0272).
bool pcIsSheetFile(String name) => RegExp(r'\.(xlsx|xlsm|csv|tsv|txt)$', caseSensitive: false).hasMatch(name);

/// The reading under way: for a PDF or a picture (the AI reads it), the
/// animation (larger on a wide screen), the time it has taken, and — like a
/// terminal — what the AI has done so far, step by step, as the server
/// reports it; for a sheet, which is read at once, only a bar.
class _ReadingDialogState extends State<_ReadingDialog> {
  late final bool _sheet = pcIsSheetFile(widget.fileName);

  final _started = DateTime.now();
  Timer? _tick;
  Timer? _poll;
  bool _asking = false;
  List<WorkLogLine> _server = const [];

  @override
  void initState() {
    super.initState();
    if (!_sheet) {
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
      _poll = Timer.periodic(const Duration(milliseconds: 1200), (_) => _askProgress());
    }
    widget.reading.then((r) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      r.when(
        success: (d) => Navigator.of(context).pop(d),
        failure: (f) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pcErrorText(l, f.message))));
          Navigator.of(context).pop();
        },
      );
    });
  }

  Future<void> _askProgress() async {
    if (_asking || !mounted) return;
    _asking = true;
    final r = await widget.progress();
    _asking = false;
    if (!mounted) return;
    if (r case ApiSuccess(:final data) when data.length != _server.length) {
      setState(() => _server = [
            for (final (i, x) in data.indexed)
              WorkLogLine(
                x.at,
                x.text,
                // Only the newest step can still be under way.
                state: switch (x.state) {
                  'running' => i == data.length - 1 ? WorkLogState.running : WorkLogState.done,
                  'failed' => WorkLogState.failed,
                  'info' => WorkLogState.info,
                  _ => WorkLogState.done,
                },
              ),
          ]);
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_sheet) {
      return AlertDialog(
        key: const ValueKey('reading-sheet'),
        title: Text(l.pcReadingTitle),
        content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.fileName, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(l.rdTable),
          ]),
        ),
        actions: [
          TextButton(key: const ValueKey('reading-cancel'), onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        ],
      );
    }
    final s = DateTime.now().difference(_started).inSeconds;
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final kb = (widget.size / 1024).ceil();
    final lines = [
      WorkLogLine(_started, l.rdSent(widget.fileName, kb), state: WorkLogState.done),
      if (widget.expected > 0) WorkLogLine(_started, l.rdExpect(widget.expected), state: WorkLogState.info),
      if (_server.isEmpty) WorkLogLine(_started, l.rdWaiting, state: WorkLogState.running),
      ..._server,
    ];
    return AlertDialog(
      title: Text(l.pcReadingTitle),
      content: SizedBox(
        width: wide ? 760 : 420,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.fileName, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            child: ReadingSwarm(height: wide ? 300 : 180, cursors: wide ? 22 : 16),
          ),
          const SizedBox(height: 8),
          Text(l.pcReadingElapsed('${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}')),
          const SizedBox(height: 8),
          AiWorkLog(lines: lines, started: _started, title: l.rdLogTitle, height: wide ? 200 : 150),
        ]),
      ),
      actions: [
        TextButton(key: const ValueKey('reading-cancel'), onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
      ],
    );
  }
}

/// A file chosen (any of the kinds a document may be): its name and bytes.
Future<(String, Uint8List)?> pcPickFile() async {
  final r = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: pcFileExtensions);
  final f = r?.files.firstOrNull;
  return f?.bytes == null ? null : (f!.name, f.bytes!);
}

/// Several files chosen at once (自作のPL, one to a pallet group or a
/// shipment): each one's name and bytes.
Future<List<(String, Uint8List)>> pcPickFiles() async {
  final r = await FilePicker.platform
      .pickFiles(withData: true, allowMultiple: true, type: FileType.custom, allowedExtensions: pcFileExtensions);
  return [
    for (final f in r?.files ?? const <PlatformFile>[])
      if (f.bytes != null) (f.name, f.bytes!)
  ];
}
