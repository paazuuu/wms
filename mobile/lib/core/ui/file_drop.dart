import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'file_drop_io.dart' if (dart.library.js_interop) 'file_drop_web.dart' as impl;

/// A file dropped on the window: its name and bytes.
typedef DroppedFile = ({String name, Uint8List bytes});

/// A place a file can be dropped on (0284): a file dragged from a folder
/// of the computer and let go over [child] is given to [onFile], as if it
/// had been chosen with the button. While a file is dragged over the
/// window, each place shows itself (the one under the pointer strongest).
/// Let go elsewhere, the file goes to the only place on the screen, if
/// there is one. Browsers only; elsewhere it is [child] as it is.
class FileDropTarget extends StatefulWidget {
  const FileDropTarget({super.key, required this.onFile, required this.child, this.extensions, this.label, this.onFiles});

  final void Function(String name, Uint8List bytes) onFile;
  final Widget child;

  /// Takes all the files of a drop at once (else [onFile] the first).
  final void Function(List<DroppedFile> files)? onFiles;

  /// The kinds of file taken (by extension, lower case); null: any.
  final List<String>? extensions;

  /// What is said over it while a file is dragged.
  final String? label;

  @override
  State<FileDropTarget> createState() => _FileDropTargetState();

  /// Where a file is being dragged (null: none), for the places to show
  /// themselves; given by hand in tests.
  static final dragging = ValueNotifier<Offset?>(null);

  /// A drop at [at] handed to the place under it (or the only one). True
  /// when a place took it.
  static bool drop(Offset at, List<DroppedFile> files) {
    _FileDropTargetState? best;
    double? area;
    for (final s in _targets) {
      final r = s._rect;
      if (r == null || !r.contains(at)) continue;
      final a = r.width * r.height;
      if (area == null || a < area) (best, area) = (s, a);
    }
    best ??= _targets.length == 1 ? _targets.single : null;
    if (best == null) return false;
    final ext = best.widget.extensions;
    final taken = [for (final f in files) if (ext == null || ext.contains(f.name.split('.').last.toLowerCase())) f];
    if (taken.isEmpty) return false;
    if (best.widget.onFiles case final all?) {
      all(taken);
    } else {
      best.widget.onFile(taken.first.name, taken.first.bytes);
    }
    return true;
  }
}

final _targets = <_FileDropTargetState>[];

void _listen() => impl.listenFileDrops(
      onOver: (at) => FileDropTarget.dragging.value = at,
      onDrop: (at, files) => FileDropTarget.drop(at, files),
    );

class _FileDropTargetState extends State<FileDropTarget> {
  final _key = GlobalKey();

  Rect? get _rect {
    final box = _key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void initState() {
    super.initState();
    _targets.add(this);
    _listen();
  }

  @override
  void dispose() {
    _targets.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Theme.of(context).colorScheme;
    return ValueListenableBuilder<Offset?>(
      valueListenable: FileDropTarget.dragging,
      builder: (context, at, child) {
        final over = at != null && (_rect?.contains(at) ?? false);
        return Stack(key: _key, children: [
          child!,
          if (at != null)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    color: s.primary.withValues(alpha: over ? 0.18 : 0.06),
                    border: Border.all(color: s.primary, width: over ? 3 : 1.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: over
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: s.primary, borderRadius: BorderRadius.circular(16)),
                          child: Text(widget.label ?? l.dropHere,
                              style: TextStyle(color: s.onPrimary, fontWeight: FontWeight.w700)),
                        )
                      : null,
                ),
              ),
            ),
        ]);
      },
      child: widget.child,
    );
  }
}
