import 'dart:ui';

import 'file_drop.dart' show DroppedFile;

/// No files are dropped onto the phone and desktop builds' windows.
void listenFileDrops({
  required void Function(Offset at, List<DroppedFile> files) onDrop,
  required void Function(Offset? at) onOver,
}) {}
