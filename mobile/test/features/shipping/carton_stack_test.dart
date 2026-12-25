import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/shipping/domain/carton_stack.dart';

void main() {
  test('the cartons stand as high here as on the 3D page (tools/stack3d/heights.json)', () {
    final cases = (jsonDecode(File('../tools/stack3d/heights.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
    expect(cases.length, greaterThan(5));
    double d(Object? v) => (v as num).toDouble();
    for (final c in cases) {
      final boxes = [for (final b in c['boxes'] as List) (b as List).map(d).toList()];
      final (L, W) = (d(c['L']), d(c['W']));
      StackBox box(int i, [List<dynamic>? at]) => StackBox(boxes[i][0], boxes[i][1], boxes[i][2], boxes[i][3],
          x: at == null ? 0 : d(at[0]), y: at == null ? 0 : d(at[1]), z: at == null ? 0 : d(at[2]), r: at == null ? 0 : (at[3] as num).toInt());
      expect(arrangeHeight([for (var i = 0; i < boxes.length; i++) box(i)], L, W), closeTo(d(c['height']), 0.01), reason: '${boxes.length} cartons');
      if (c['left'] case final List left) {
        final h = restoreHeight([for (final (i, at) in left.indexed) if (at != null) box(i, at as List)],
            [for (final (i, at) in left.indexed) if (at == null) box(i)], L, W);
        expect(h, closeTo(d(c['restored']), 0.01), reason: '${boxes.length} cartons, left');
      }
    }
  });

  test('a carton that does not go on the pallet, however turned', () {
    expect(StackBox(130, 40, 20, 5).tooBig(110, 110), true);
    expect(StackBox(70, 115, 20, 5).tooBig(120, 80), false);
  });
}
