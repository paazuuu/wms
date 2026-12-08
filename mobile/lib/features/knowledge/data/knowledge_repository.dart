import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../domain/knowledge.dart';

/// Which rows of the knowledge to list: a word, and what they lack.
typedef KnowledgeFilter = ({String? q, String? missing});

abstract class KnowledgeRepository {
  Future<ApiResult<KnowledgePage>> list(KnowledgeFilter f);

  /// A person's entry (new, or a row put right). Its id.
  Future<ApiResult<int>> save(KnowledgeEntry e);
  Future<ApiResult<bool>> archive(int id);

  /// A source taught: an e-book catalog (read page by page by the system),
  /// a PDF (taken into the catalog folder), or a site the web search is told
  /// to look at first.
  Future<ApiResult<int>> addSource(String url, String kind, {String? maker, String? note, int? janCatalogId, int? catalogFileId});

  /// An e-book catalog registered to be read (jan-catalog/sync). Its id.
  Future<ApiResult<int>> syncViewer(String url);

  /// A PDF catalog taken from the web into the catalog folder:
  /// (catalog file id, storage path, file name).
  Future<ApiResult<(int, String, String)>> fetchPdf(String url, {required int year, String? maker, String? name});
}

class KnowledgeRepositoryImpl implements KnowledgeRepository {
  KnowledgeRepositoryImpl(this._rest, this._functions);

  final Dio _rest;
  final Dio _functions;

  Future<ApiResult<T>> _rpc<T>(String name, Map<String, dynamic> body, T Function(Object? data) read) async {
    try {
      final r = await _rest.post('/rpc/$name', data: body);
      return ApiSuccess(read(r.data));
    } on DioException catch (e) {
      return mapDioError<T>(e);
    }
  }

  @override
  Future<ApiResult<KnowledgePage>> list(KnowledgeFilter f) => _rpc('knowledge_list', {
        'p': {'q': f.q, 'missing': f.missing, 'limit': 500},
      }, (d) => KnowledgePage.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<int>> save(KnowledgeEntry e) => _rpc('knowledge_set', {'p': e.toJson()}, (d) => (d as num).toInt());

  @override
  Future<ApiResult<bool>> archive(int id) => _rpc('knowledge_archive', {'p_id': id, 'p_archived': true}, (d) => d == true);

  @override
  Future<ApiResult<int>> addSource(String url, String kind, {String? maker, String? note, int? janCatalogId, int? catalogFileId}) =>
      _rpc('knowledge_source_add', {
        'p': {
          'url': url.trim(),
          'kind': kind,
          'maker': maker,
          'note': note,
          'jan_catalog_id': janCatalogId,
          'catalog_file_id': catalogFileId,
        },
      }, (d) => (d as num).toInt());

  @override
  Future<ApiResult<int>> syncViewer(String url) async {
    try {
      final r = await _functions.post('/jan-catalog/sync', data: {'url': url.trim()});
      return ApiSuccess((((r.data as Map)['data'] as Map)['id'] as num).toInt());
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<(int, String, String)>> fetchPdf(String url, {required int year, String? maker, String? name}) async {
    try {
      final r = await _functions.post('/procurement-read',
          data: {'mode': 'fetch_pdf', 'url': url.trim(), 'year': year, 'maker': maker, 'name': name},
          options: Options(receiveTimeout: const Duration(minutes: 3)));
      final d = ((r.data as Map)['data'] as Map).cast<String, dynamic>();
      return ApiSuccess(((d['catalog_file_id'] as num).toInt(), '${d['storage_path']}', '${d['file_name']}'));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }
}

final knowledgeRepositoryProvider =
    Provider<KnowledgeRepository>((ref) => KnowledgeRepositoryImpl(ref.watch(restDioProvider), ref.watch(functionsDioProvider)));

final knowledgePageProvider = FutureProvider.autoDispose.family<KnowledgePage, KnowledgeFilter>((ref, f) async =>
    (await ref.watch(knowledgeRepositoryProvider).list(f)).when(success: (d) => d, failure: (e) => throw Exception(e.message)));
