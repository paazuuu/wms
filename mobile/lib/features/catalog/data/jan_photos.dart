import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../../../core/export/xlsx_pictures.dart';

/// A JAN's picture (0179, 0308): a link to it (good for an hour), and where
/// it came from — web, file (an Excel's row), hand (a person) or product.
class JanPhoto {
  const JanPhoto({required this.jan, this.url, this.source, this.fromName, this.looked = false});

  final String jan;
  final String? url;
  final String? source;
  final String? fromName;

  /// Whether it was looked for already: one looked for and not found is not
  /// looked for on the web again.
  final bool looked;

  factory JanPhoto.fromJson(Map<String, dynamic> j) => JanPhoto(
        jan: '${j['jan']}',
        url: j['url'] as String?,
        source: j['source'] as String?,
        fromName: j['from_name'] as String?,
        looked: j['looked'] == true,
      );
}

abstract class JanPhotoRepository {
  /// The pictures of [jans]; with [look] up to ten of those never looked for
  /// are looked for on the web page their name was found on.
  Future<ApiResult<List<JanPhoto>>> photos(List<String> jans, {bool look = false});

  /// Pictures put in: from an Excel ([hand] false; one there already stays)
  /// or by a person (takes its place). How many were kept.
  Future<ApiResult<int>> keep(Map<String, Uint8List> photos, {required bool hand, String? fromName});
}

class JanPhotoRepositoryImpl implements JanPhotoRepository {
  JanPhotoRepositoryImpl(this._functions);

  final Dio _functions;

  @override
  Future<ApiResult<List<JanPhoto>>> photos(List<String> jans, {bool look = false}) async {
    final out = <JanPhoto>[];
    try {
      for (var i = 0; i < jans.length; i += 60) {
        final r = await _functions.post('/jan-catalog/photos/jans',
            data: {'jans': jans.skip(i).take(60).toList(), 'look': look},
            options: Options(receiveTimeout: const Duration(minutes: 3)));
        for (final e in (((r.data as Map)['data'] as Map)['results'] as List).whereType<Map>()) {
          out.add(JanPhoto.fromJson(e.cast()));
        }
      }
      return ApiSuccess(out);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<int>> keep(Map<String, Uint8List> photos, {required bool hand, String? fromName}) async {
    var kept = 0;
    final all = photos.entries.toList();
    try {
      for (var i = 0; i < all.length; i += 5) {
        final r = await _functions.post('/jan-catalog/photos/keep',
            data: {
              'source': hand ? 'hand' : 'file',
              'from_name': fromName,
              'items': [
                for (final e in all.skip(i).take(5)) {'jan': e.key, 'data': base64Encode(await shrinkPhoto(e.value))}
              ],
            },
            options: Options(receiveTimeout: const Duration(minutes: 2)));
        kept += (((r.data as Map)['data'] as Map)['kept'] as num).toInt();
      }
      return ApiSuccess(kept);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }
}

final janPhotoRepositoryProvider =
    Provider<JanPhotoRepository>((ref) => JanPhotoRepositoryImpl(ref.watch(functionsDioProvider)));

/// Counts up when pictures were kept from Excels, so a grid on show asks
/// for its pictures again.
final janPhotosKeptProvider = StateProvider<int>((ref) => 0);

/// A picture made small enough for a tile (480 wide) when it is a large
/// one; as it is when it cannot be read here.
Future<Uint8List> shrinkPhoto(Uint8List bytes) async {
  if (bytes.length < 150 * 1024) return bytes;
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 480, allowUpscaling: false);
    final image = (await codec.getNextFrame()).image;
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    codec.dispose();
    final small = png?.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
    return small != null && small.length < bytes.length ? small : bytes;
  } catch (_) {
    return bytes;
  }
}

/// A 13-digit JAN whose check digit is right.
bool goodJan(String s) {
  if (!RegExp(r'^\d{13}$').hasMatch(s)) return false;
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    sum += (s.codeUnitAt(i) - 48) * (i.isEven ? 1 : 3);
  }
  return (10 - sum % 10) % 10 == s.codeUnitAt(12) - 48;
}

/// The product pictures in an Excel, by JAN: the picture on a row with just
/// one JAN on it. One picture on more than three JANs' rows is no product's
/// (a mark, a "no image").
Map<String, Uint8List> sheetJanPhotos(Uint8List bytes) {
  final out = <String, Uint8List>{};
  final media = <String, String>{};
  for (final p in readXlsxRowPictures(bytes)) {
    final jans = {for (final c in p.cells) c.replaceAll(RegExp(r'[\s-]'), '')}.where(goodJan).toSet();
    if (jans.length != 1 || out.containsKey(jans.single)) continue;
    out[jans.single] = p.bytes;
    media[jans.single] = p.media;
  }
  final uses = <String, int>{};
  for (final m in media.values) {
    uses[m] = (uses[m] ?? 0) + 1;
  }
  out.removeWhere((jan, _) => uses[media[jan]]! > 3);
  return out;
}

/// The pictures of the Excel [bytes] kept for their JANs, only those with
/// none yet. How many were kept. [repository] is asked for only when there
/// is a picture.
Future<int> keepSheetPhotos(JanPhotoRepository Function() repository, String fileName, Uint8List bytes) async {
  if (!RegExp(r'\.xls[xm]$', caseSensitive: false).hasMatch(fileName)) return 0;
  final found = sheetJanPhotos(bytes);
  if (found.isEmpty) return 0;
  final repo = repository();
  final have = await repo.photos(found.keys.toList());
  if (have case ApiSuccess(:final data)) {
    for (final p in data) {
      // A web picture gives way to the file's; the server decides again.
      if (p.url != null && p.source != 'web') found.remove(p.jan);
    }
  }
  if (found.isEmpty) return 0;
  return (await repo.keep(found, hand: false, fromName: fileName)).when(success: (n) => n, failure: (_) => 0);
}
