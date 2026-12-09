import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../core/ui/ai_work_log.dart';
import '../../../core/ui/reading_swarm.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

/// A file chosen and read into lines.
class PcPicked {
  const PcPicked(this.name, this.bytes, this.read);

  final String name;
  final Uint8List bytes;
  final PcRead read;
}

const pcFileExtensions = ['xlsx', 'xlsm', 'csv', 'tsv', 'txt', 'pdf', 'png', 'jpg', 'jpeg', 'webp'];

/// Asks for a file (Excel, CSV, PDF or a picture) and reads it for [kind]:
/// a sheet's rows are sent as they are, a PDF or picture is read by the AI.
/// Null when no file was chosen, the reading was cancelled, or it failed
/// (the person is told).
/// [expect]: the case's lines, for the AI to match what it reads to (0253).
Future<PcPicked?> pcPickAndRead(BuildContext context, WidgetRef ref, PcStepKind kind, {List<PcLine> expect = const []}) async {
  final r = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: pcFileExtensions);
  final f = r?.files.firstOrNull;
  if (f?.bytes == null || !context.mounted) return null;
  final repo = ref.read(procurementRepositoryProvider);
  // The reading reports each step under this id, for the work log (0256).
  final job = 'rd-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 30)}';
  final read = repo.read(kind, f!.name, f.bytes!, expect: expect, job: job);
  final got = await showDialog<PcRead>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ReadingDialog(
      fileName: f.name,
      size: f.bytes!.length,
      expected: expect.length,
      reading: read,
      progress: () => repo.progress(job),
    ),
  );
  if (got == null) return null;
  return PcPicked(f.name, f.bytes!, got);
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

/// The reading under way: the animation (larger on a wide screen), the time
/// it has taken, and — like a terminal — what the AI has done so far, step
/// by step, as the server reports it.
class _ReadingDialogState extends State<_ReadingDialog> {
  final _started = DateTime.now();
  Timer? _tick;
  Timer? _poll;
  bool _asking = false;
  List<WorkLogLine> _server = const [];

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _poll = Timer.periodic(const Duration(milliseconds: 1200), (_) => _askProgress());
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
