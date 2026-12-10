import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../domain/catalog.dart';
import 'pdf_text.dart';

/// Which catalogs to show.
class CatalogFilter {
  const CatalogFilter({this.year, this.maker, this.q, this.hidden = false});

  final int? year;
  final String? maker;
  final String? q;
  final bool hidden;

  Map<String, dynamic> toJson() => {'year': year, 'maker': maker, 'q': q, 'hidden': hidden};

  @override
  bool operator ==(Object other) =>
      other is CatalogFilter && other.year == year && other.maker == maker && other.q == q && other.hidden == hidden;

  @override
  int get hashCode => Object.hash(year, maker, q, hidden);
}

/// How far a PDF has been read for its JANs.
typedef CatalogReadProgress = ({int page, int pages, int entries});

abstract class CatalogRepository {
  Future<ApiResult<CatalogShelf>> list(CatalogFilter filter);
  Future<ApiResult<List<CatalogHit>>> search(String q);

  /// The search narrowed (0261): by 品名 (every word), 品番 or JAN, a maker,
  /// one catalog.
  Future<ApiResult<List<CatalogHit>>> searchBy(String q, {CatalogField field = CatalogField.all, String? maker, int? catalogId});

  /// A maker's site kept ([id] null) or changed. Its id.
  Future<ApiResult<int>> saveSite({int? id, required String url, String? maker, String? note});

  /// A site put away or brought back.
  Future<ApiResult<bool>> hideSite(int id, bool hidden);

  /// A web catalog's name or maker changed, or it put away / brought back.
  Future<ApiResult<bool>> editWeb(int id, {String? name, String? maker, bool? hidden});

  /// A web catalog forgotten with the JANs read from it.
  Future<ApiResult<bool>> removeWeb(int id);

  /// A maker's web viewer catalog (mediapress iCata, meclib) kept and read.
  Future<ApiResult<bool>> addWebViewer(String url);

  /// A PDF catalog taken from the web into the catalog folder: its file.
  Future<ApiResult<CatalogFile>> fetchPdf(String url, {required int year, String? maker, String? name});

  /// Every site and web catalog asked for its page (0261): how many were
  /// checked, and how many are gone.
  Future<ApiResult<(int, int)>> checkLinks();

  /// The file kept under <year>/, then recorded. Its id.
  Future<ApiResult<int>> keep({
    required int year,
    required String fileName,
    required Uint8List bytes,
    String? maker,
    String? name,
    String? note,
  });
  Future<ApiResult<int>> update(int id, {int? year, String? maker, String? name, String? note, int? janCatalogId});
  Future<ApiResult<bool>> hide(int id, bool hidden);
  Future<ApiResult<Uint8List>> bytes(String path);

  /// A kept PDF read page by page (in the browser) for its JANs, which then
  /// count in the 品番 → JAN lookups. How many JANs it gave.
  Future<ApiResult<int>> readJans(CatalogFile file, Uint8List bytes, PdfTextReader reader,
      {void Function(CatalogReadProgress)? onProgress});
}

String _mime(String name) {
  final n = name.toLowerCase();
  if (n.endsWith('.pdf')) return 'application/pdf';
  if (n.endsWith('.xlsx')) return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
  if (n.endsWith('.xls')) return 'application/vnd.ms-excel';
  if (n.endsWith('.csv')) return 'text/csv';
  if (n.endsWith('.docx')) return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
  if (n.endsWith('.png')) return 'image/png';
  if (n.endsWith('.jpg') || n.endsWith('.jpeg')) return 'image/jpeg';
  return 'application/octet-stream';
}

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._rest, this._functions, this._storage);

  final Dio _rest;
  final Dio _functions;
  final Dio _storage;

  Future<ApiResult<T>> _rpc<T>(String name, Map<String, dynamic> body, T Function(Object? data) read) async {
    try {
      final r = await _rest.post('/rpc/$name', data: body);
      return ApiSuccess(read(r.data));
    } on DioException catch (e) {
      return mapDioError<T>(e);
    }
  }

  @override
  Future<ApiResult<CatalogShelf>> list(CatalogFilter filter) =>
      _rpc('catalog_files_list', {'p': filter.toJson()}, (d) => CatalogShelf.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<List<CatalogHit>>> search(String q) => _rpc('catalog_search', {'p_q': q, 'p_limit': 200},
      (d) => [for (final e in (d is List ? d : const []).whereType<Map>()) CatalogHit.fromJson(e.cast())]);

  @override
  Future<ApiResult<List<CatalogHit>>> searchBy(String q, {CatalogField field = CatalogField.all, String? maker, int? catalogId}) =>
      _rpc('catalog_search_by', {
        'p': {'q': q, 'field': field.name, 'maker': maker, 'catalog_id': catalogId, 'limit': 300}
      }, (d) => [for (final e in (d is List ? d : const []).whereType<Map>()) CatalogHit.fromJson(e.cast())]);

  @override
  Future<ApiResult<int>> saveSite({int? id, required String url, String? maker, String? note}) => _rpc(
      'catalog_site_save', {'p': {'id': id, 'url': url, 'maker': maker, 'note': note}}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> hideSite(int id, bool hidden) =>
      _rpc('catalog_site_hide', {'p_id': id, 'p_hidden': hidden}, (d) => d == true);

  @override
  Future<ApiResult<bool>> editWeb(int id, {String? name, String? maker, bool? hidden}) => _rpc(
      'jan_catalog_edit',
      {
        'p': {'id': id, if (name != null) 'name': name, if (maker != null) 'maker': maker, if (hidden != null) 'hidden': hidden}
      },
      (d) => d == true);

  @override
  Future<ApiResult<bool>> removeWeb(int id) async {
    try {
      await _functions.delete('/jan-catalog/$id');
      return const ApiSuccess(true);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<bool>> addWebViewer(String url) async {
    try {
      await _functions.post('/jan-catalog/sync', data: {'url': url}, options: Options(receiveTimeout: const Duration(minutes: 2)));
      return const ApiSuccess(true);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<CatalogFile>> fetchPdf(String url, {required int year, String? maker, String? name}) async {
    try {
      final r = await _functions.post('/procurement-read',
          data: {'mode': 'fetch_pdf', 'url': url, 'year': year, 'maker': maker, 'name': name},
          options: Options(receiveTimeout: const Duration(minutes: 3)));
      final d = ((r.data as Map)['data'] as Map).cast<String, dynamic>();
      final fileName = d['file_name'] as String? ?? 'catalog.pdf';
      return ApiSuccess(CatalogFile(
          id: (d['catalog_file_id'] as num).toInt(),
          year: year,
          name: name ?? fileName.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), ''),
          fileName: fileName,
          path: d['storage_path'] as String? ?? '',
          maker: maker));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<(int, int)>> checkLinks() async {
    try {
      final r = await _functions.post('/catalog-links', data: const {}, options: Options(receiveTimeout: const Duration(minutes: 3)));
      final d = ((r.data as Map)['data'] as Map).cast<String, dynamic>();
      return ApiSuccess(((d['checked'] as num?)?.toInt() ?? 0, (d['broken'] is List ? (d['broken'] as List).length : 0)));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<int>> keep({
    required int year,
    required String fileName,
    required Uint8List bytes,
    String? maker,
    String? name,
    String? note,
  }) async {
    final safe = fileName.replaceAll(RegExp(r'[^\w.\-]'), '_');
    final path = '$year/${DateTime.now().millisecondsSinceEpoch}_$safe';
    try {
      await _storage.post('/object/catalog-files/$path',
          data: Stream.fromIterable([bytes]),
          options: Options(
            headers: {Headers.contentLengthHeader: bytes.length, 'Content-Type': _mime(fileName)},
            sendTimeout: const Duration(minutes: 10),
            receiveTimeout: const Duration(minutes: 10),
          ));
    } on DioException catch (e) {
      return mapDioError(e);
    }
    return _rpc(
        'catalog_file_save',
        {
          'p': {
            'year': year,
            'maker': maker,
            'name': name,
            'note': note,
            'file_name': fileName,
            'storage_path': path,
            'file_size': bytes.length,
            'content_type': _mime(fileName),
          }
        },
        (d) => (d as num).toInt());
  }

  @override
  Future<ApiResult<int>> update(int id, {int? year, String? maker, String? name, String? note, int? janCatalogId}) => _rpc(
      'catalog_file_save',
      {
        'p': {'id': id, 'year': year, 'maker': maker, 'name': name, 'note': note, 'jan_catalog_id': janCatalogId}
      },
      (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> hide(int id, bool hidden) =>
      _rpc('catalog_file_hide', {'p_id': id, 'p_hidden': hidden}, (d) => d == true);

  @override
  Future<ApiResult<Uint8List>> bytes(String path) async {
    try {
      final r = await _storage.get<List<int>>('/object/catalog-files/$path',
          options: Options(responseType: ResponseType.bytes, receiveTimeout: const Duration(minutes: 10)));
      return ApiSuccess(Uint8List.fromList(r.data ?? const []));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  static const _pagesAtOnce = 10;
  static const _itemsAtOnce = 60000;

  @override
  Future<ApiResult<int>> readJans(CatalogFile file, Uint8List bytes, PdfTextReader reader,
      {void Function(CatalogReadProgress)? onProgress}) async {
    try {
      final pages = await reader.open(bytes);
      final hash = await reader.sha256(bytes);
      final int id;
      try {
        final r = await _functions.post('/jan-catalog/pdf/start', data: {
          'sha256': hash,
          'file_name': file.fileName,
          'page_count': pages,
          'name': file.name,
          if (file.maker != null) 'maker': file.maker,
        });
        id = (((r.data as Map)['data'] as Map)['id'] as num).toInt();
      } on DioException catch (e) {
        return mapDioError(e);
      }
      var entries = 0;
      var batch = <Map<String, dynamic>>[];
      var items = 0;
      Future<ApiFailure<int>?> send() async {
        if (batch.isEmpty) return null;
        try {
          final r = await _functions.post('/jan-catalog/pdf/pages',
              data: {'catalog_id': id, 'pages': batch}, options: Options(receiveTimeout: const Duration(minutes: 2)));
          entries += ((((r.data as Map)['data'] as Map?) ?? const {})['entries'] as num?)?.toInt() ?? 0;
        } on DioException catch (e) {
          return mapDioError(e);
        } finally {
          batch = [];
          items = 0;
        }
        return null;
      }

      for (var n = 1; n <= pages; n++) {
        final runs = await reader.page(n);
        if (runs.isNotEmpty) {
          batch.add({'index': n, 'items': runs});
          items += runs.length;
        }
        if (batch.length >= _pagesAtOnce || items >= _itemsAtOnce) {
          if (await send() case final f?) return f;
        }
        onProgress?.call((page: n, pages: pages, entries: entries));
      }
      if (await send() case final f?) return f;
      try {
        await _functions.post('/jan-catalog/pdf/finish', data: {'catalog_id': id, 'pages_read': pages});
      } on DioException catch (e) {
        return mapDioError(e);
      }
      final linked = await update(file.id, janCatalogId: id, year: file.year, maker: file.maker, name: file.name, note: file.note);
      return switch (linked) {
        ApiSuccess() => ApiSuccess(entries),
        ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
      };
    } catch (e) {
      return ApiFailure(message: 'pdf_unreadable: $e');
    } finally {
      await reader.close();
    }
  }
}

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) => CatalogRepositoryImpl(
    ref.watch(restDioProvider), ref.watch(functionsDioProvider), ref.watch(storageDioProvider)));

final catalogShelfProvider = FutureProvider.autoDispose.family<CatalogShelf, CatalogFilter>((ref, f) async =>
    (await ref.watch(catalogRepositoryProvider).list(f)).when(success: (d) => d, failure: (e) => throw Exception(e.message)));
