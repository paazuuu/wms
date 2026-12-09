import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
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
  final read = ref.read(procurementRepositoryProvider).read(kind, f!.name, f.bytes!, expect: expect);
  final got = await showDialog<PcRead>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ReadingDialog(fileName: f.name, reading: read),
  );
  if (got == null) return null;
  return PcPicked(f.name, f.bytes!, got);
}

class _ReadingDialog extends StatefulWidget {
  const _ReadingDialog({required this.fileName, required this.reading});

  final String fileName;
  final Future<ApiResult<PcRead>> reading;

  @override
  State<_ReadingDialog> createState() => _ReadingDialogState();
}

class _ReadingDialogState extends State<_ReadingDialog> {
  final _started = DateTime.now();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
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

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = DateTime.now().difference(_started).inSeconds;
    return AlertDialog(
      title: Text(l.pcReadingTitle),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.fileName, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          const ClipRRect(borderRadius: BorderRadius.all(Radius.circular(10)), child: ReadingSwarm(height: 180)),
          const SizedBox(height: 8),
          Text(l.pcReadingElapsed('${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}')),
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
