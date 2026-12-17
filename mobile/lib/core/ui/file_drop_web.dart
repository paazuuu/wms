import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui';

import 'package:web/web.dart' as web;

import 'file_drop.dart' show DroppedFile;

bool _on = false;

/// Files dragged over the browser window and dropped on it, with where
/// (in the page, as Flutter lays it out): the browser does not open them.
void listenFileDrops({
  required void Function(Offset at, List<DroppedFile> files) onDrop,
  required void Function(Offset? at) onOver,
}) {
  if (_on) return;
  _on = true;
  bool hasFiles(web.DragEvent e) {
    final types = e.dataTransfer?.types.toDart ?? const [];
    return types.any((t) => t.toDart == 'Files');
  }

  web.window.addEventListener(
      'dragover',
      ((web.Event e) {
        final d = e as web.DragEvent;
        if (!hasFiles(d)) return;
        d.preventDefault();
        d.dataTransfer?.dropEffect = 'copy';
        onOver(Offset(d.clientX.toDouble(), d.clientY.toDouble()));
      }).toJS);
  web.window.addEventListener(
      'dragleave',
      ((web.Event e) {
        final d = e as web.DragEvent;
        // Left the window (not one element for another inside it).
        if (d.relatedTarget == null) onOver(null);
      }).toJS);
  web.window.addEventListener(
      'drop',
      ((web.Event e) {
        final d = e as web.DragEvent;
        if (!hasFiles(d)) return;
        d.preventDefault();
        onOver(null);
        final at = Offset(d.clientX.toDouble(), d.clientY.toDouble());
        final list = d.dataTransfer?.files;
        if (list == null || list.length == 0) return;
        final files = [for (var i = 0; i < list.length; i++) list.item(i)!];
        () async {
          final out = <DroppedFile>[];
          for (final f in files) {
            final buf = await f.arrayBuffer().toDart;
            out.add((name: f.name, bytes: Uint8List.view(buf.toDart)));
          }
          onDrop(at, out);
        }();
      }).toJS);
}
