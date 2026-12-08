import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../../procurement/data/file_rows.dart';
import '../domain/packing_ai.dart';

/// A file chosen: its name and bytes.
typedef PkFile = ({String name, Uint8List bytes});

abstract class PackingAiRepository {
  Future<ApiResult<List<PkExample>>> examples({String? q});

  /// An example kept: its files put in the knowledge folder, what was read
  /// of them recorded. Its id.
  Future<ApiResult<int>> saveExample({
    required String title,
    String? note,
    PkFile? orderFile,
    PkFile? packingFile,
    required List<PkLine> orderLines,
    required PkPacking packing,
  });
  Future<ApiResult<bool>> archiveExample(int id);

  /// A packing list read by the AI (pallets and lines).
  Future<ApiResult<PkPacking>> readPacking(String fileName, Uint8List bytes);

  Future<ApiResult<List<PkProposal>>> proposals();
  Future<ApiResult<PkProposal>> proposal(int id);

  /// The AI's packing list for [lines]. The proposal's id.
  Future<ApiResult<int>> propose({required String title, required List<PkLine> lines, String? constraints, int? orderId, PkFile? orderFile});

  /// What a person decided: taken as it is ([taken] null), taken as the file
  /// they made, or not taken.
  Future<ApiResult<PkDecision>> decide(int id, {required bool adopt, PkPacking? taken, PkFile? takenFile});

  Future<ApiResult<PkRules>> rules();
  Future<ApiResult<List<PkRules>>> rulesHistory();

  /// A person's edit of the rules: a new version. Its number.
  Future<ApiResult<int>> saveRules(String bodyMd, {String? note});

  Future<ApiResult<Uint8List>> fileBytes(String path);
}

class PackingAiRepositoryImpl implements PackingAiRepository {
  PackingAiRepositoryImpl(this._rest, this._functions, this._storage);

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

  Future<ApiResult<Map<String, dynamic>>> _fn(Map<String, dynamic> body) async {
    try {
      final r = await _functions.post('/packing-ai', data: body, options: Options(receiveTimeout: const Duration(minutes: 4)));
      return ApiSuccess(((r.data as Map)['data'] as Map).cast<String, dynamic>());
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  /// A file put in the knowledge folder under [prefix]. Its path.
  Future<ApiResult<String>> _upload(String prefix, PkFile f) async {
    final safe = f.name.replaceAll(RegExp(r'[^\w.\-]'), '_');
    final path = '$prefix/${DateTime.now().millisecondsSinceEpoch}_$safe';
    try {
      await _storage.post('/object/knowledge-files/$path',
          data: Stream.fromIterable([f.bytes]),
          options: Options(headers: {Headers.contentLengthHeader: f.bytes.length, 'Content-Type': 'application/octet-stream'}));
      return ApiSuccess(path);
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

  @override
  Future<ApiResult<List<PkExample>>> examples({String? q}) => _rpc('packing_examples_list', {
        'p': {'q': q},
      }, (d) => [for (final e in (d is List ? d : const []).whereType<Map>()) PkExample.fromJson(e.cast())]);

  @override
  Future<ApiResult<int>> saveExample({
    required String title,
    String? note,
    PkFile? orderFile,
    PkFile? packingFile,
    required List<PkLine> orderLines,
    required PkPacking packing,
  }) async {
    String? orderPath, packingPath;
    if (orderFile != null) {
      final r = await _upload('ex', orderFile);
      if (r case ApiFailure(:final message, :final statusCode)) return ApiFailure(message: message, statusCode: statusCode);
      orderPath = (r as ApiSuccess<String>).data;
    }
    if (packingFile != null) {
      final r = await _upload('ex', packingFile);
      if (r case ApiFailure(:final message, :final statusCode)) return ApiFailure(message: message, statusCode: statusCode);
      packingPath = (r as ApiSuccess<String>).data;
    }
    return _rpc('packing_example_save', {
      'p': {
        'title': title,
        'note': note,
        'order_file_name': orderFile?.name,
        'order_path': orderPath,
        'packing_file_name': packingFile?.name,
        'packing_path': packingPath,
        'order_lines': [for (final l in orderLines) l.toJson()],
        'pallets': [for (final p in packing.pallets) p.toJson()],
        'packing_lines': [for (final l in packing.lines) l.toJson()],
      },
    }, (d) => (d as num).toInt());
  }

  @override
  Future<ApiResult<bool>> archiveExample(int id) => _rpc('packing_example_archive', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<PkPacking>> readPacking(String fileName, Uint8List bytes) async {
    final rows = readSheetRows(fileName, bytes);
    final mime = documentMime(fileName);
    if (rows == null && mime == null) return const ApiFailure(message: 'unsupported file');
    final r = await _fn({
      'mode': 'read_packing',
      'file_name': fileName,
      if (rows != null) 'rows': rows else ...{'mime': mime, 'file_base64': base64Encode(bytes)},
    });
    return switch (r) {
      ApiSuccess(:final data) => ApiSuccess((
          pallets: [for (final e in (data['pallets'] is List ? data['pallets'] as List : const []).whereType<Map>()) PkPallet.fromJson(e.cast())],
          lines: [for (final e in (data['lines'] is List ? data['lines'] as List : const []).whereType<Map>()) PkLine.fromJson(e.cast())],
        )),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<List<PkProposal>>> proposals() =>
      _rpc('packing_proposals_list', {}, (d) => [for (final e in (d is List ? d : const []).whereType<Map>()) PkProposal.fromJson(e.cast())]);

  @override
  Future<ApiResult<PkProposal>> proposal(int id) =>
      _rpc('packing_proposal_get', {'p_id': id}, (d) => PkProposal.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<int>> propose({required String title, required List<PkLine> lines, String? constraints, int? orderId, PkFile? orderFile}) async {
    String? path;
    if (orderFile != null) {
      final r = await _upload('pp', orderFile);
      if (r case ApiSuccess(:final data)) path = data;
    }
    final r = await _fn({
      'mode': 'propose',
      'title': title,
      'lines': [for (final l in lines) l.toJson()],
      'constraints': constraints,
      'order_id': orderId,
      'order_file_name': orderFile?.name,
      'order_path': path,
    });
    return switch (r) {
      ApiSuccess(:final data) => ApiSuccess((data['id'] as num).toInt()),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<PkDecision>> decide(int id, {required bool adopt, PkPacking? taken, PkFile? takenFile}) async {
    String? path;
    if (takenFile != null) {
      final r = await _upload('pp', takenFile);
      if (r case ApiSuccess(:final data)) path = data;
    }
    final r = await _fn({
      'mode': 'decide',
      'id': id,
      'status': adopt ? 'adopted' : 'rejected',
      if (taken != null)
        'final': {
          'pallets': [for (final p in taken.pallets) p.toJson()],
          'lines': [for (final l in taken.lines) l.toJson()],
        },
      'final_file_name': takenFile?.name,
      'final_path': path,
    });
    return switch (r) {
      ApiSuccess(:final data) => ApiSuccess((
          diff: data['diff'] is Map ? PkDiff.fromJson((data['diff'] as Map).cast()) : null,
          review: data['review'] is Map ? PkReview.fromJson((data['review'] as Map).cast()) : null,
          rulesVersion: (data['rules_version'] as num?)?.toInt(),
        )),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<PkRules>> rules() => _rpc('packing_rules_current', {}, (d) => PkRules.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<List<PkRules>>> rulesHistory() =>
      _rpc('packing_rules_list', {}, (d) => [for (final e in (d is List ? d : const []).whereType<Map>()) PkRules.fromJson(e.cast())]);

  @override
  Future<ApiResult<int>> saveRules(String bodyMd, {String? note}) => _rpc('packing_rules_save', {
        'p': {'body_md': bodyMd, 'note': note},
      }, (d) => (d as num).toInt());

  @override
  Future<ApiResult<Uint8List>> fileBytes(String path) async {
    try {
      final r = await _storage.get<List<int>>('/object/knowledge-files/$path',
          options: Options(responseType: ResponseType.bytes, receiveTimeout: const Duration(minutes: 5)));
      return ApiSuccess(Uint8List.fromList(r.data ?? const []));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }
}

final packingAiRepositoryProvider = Provider<PackingAiRepository>((ref) =>
    PackingAiRepositoryImpl(ref.watch(restDioProvider), ref.watch(functionsDioProvider), ref.watch(storageDioProvider)));

T _or<T>(ApiResult<T> r) => r.when(success: (d) => d, failure: (e) => throw Exception(e.message));

final pkExamplesProvider = FutureProvider.autoDispose<List<PkExample>>((ref) async => _or(await ref.watch(packingAiRepositoryProvider).examples()));
final pkProposalsProvider = FutureProvider.autoDispose<List<PkProposal>>((ref) async => _or(await ref.watch(packingAiRepositoryProvider).proposals()));
final pkProposalProvider =
    FutureProvider.autoDispose.family<PkProposal, int>((ref, id) async => _or(await ref.watch(packingAiRepositoryProvider).proposal(id)));
final pkRulesProvider = FutureProvider.autoDispose<PkRules>((ref) async => _or(await ref.watch(packingAiRepositoryProvider).rules()));
final pkRulesHistoryProvider =
    FutureProvider.autoDispose<List<PkRules>>((ref) async => _or(await ref.watch(packingAiRepositoryProvider).rulesHistory()));
