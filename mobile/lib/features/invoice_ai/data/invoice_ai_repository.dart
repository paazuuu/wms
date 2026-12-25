import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../../packing_ai/data/packing_ai_repository.dart' show PkFile;
import '../../packing_ai/domain/packing_ai.dart' show PkReview, PkRules;
import '../../procurement/data/file_rows.dart';
import '../domain/invoice_ai.dart';

/// インボイスのAI提案 (0249): its examples, proposals, decisions and rules.
abstract class InvoiceAiRepository {
  Future<ApiResult<List<IvExample>>> examples({String? q});

  /// A packing list (its lines, optional) kept with the invoice made for it.
  Future<ApiResult<int>> saveExample({
    required String title,
    String? note,
    PkFile? packingFile,
    PkFile? invoiceFile,
    required List<IvLine> sourceLines,
    required IvInvoice invoice,
  });
  Future<ApiResult<bool>> archiveExample(int id);

  /// An invoice file read by the AI.
  Future<ApiResult<IvInvoice>> readInvoice(String fileName, Uint8List bytes);

  Future<ApiResult<List<IvProposal>>> proposals();
  Future<ApiResult<IvProposal>> proposal(int id);

  /// The AI's invoice for [lines] (a shipment, or a packing list read); its id.
  Future<ApiResult<int>> propose({
    required String title,
    required List<IvLine> lines,
    Map<String, Object?> given = const {},
    String? constraints,
    int? shipmentId,
    PkFile? packingFile,
  });

  /// Taken as it is ([taken] null), taken as a person changed it, or not.
  Future<ApiResult<IvDecision>> decide(int id, {required bool adopt, IvInvoice? taken, PkFile? takenFile});

  Future<ApiResult<PkRules>> rules();
  Future<ApiResult<List<PkRules>>> rulesHistory();
  Future<ApiResult<int>> saveRules(String bodyMd, {String? note});
  Future<ApiResult<Uint8List>> fileBytes(String path);
}

class InvoiceAiRepositoryImpl implements InvoiceAiRepository {
  InvoiceAiRepositoryImpl(this._rest, this._functions, this._storage);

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
      final r = await _functions.post('/invoice-ai', data: body, options: Options(receiveTimeout: const Duration(minutes: 4)));
      return ApiSuccess(((r.data as Map)['data'] as Map).cast<String, dynamic>());
    } on DioException catch (e) {
      return mapDioError(e);
    }
  }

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

  List<T> _rows<T>(Object? d, T Function(Map<String, dynamic>) f) => [for (final e in (d is List ? d : const []).whereType<Map>()) f(e.cast())];

  @override
  Future<ApiResult<List<IvExample>>> examples({String? q}) => _rpc('invoice_examples_list', {
        'p': {'q': q},
      }, (d) => _rows(d, IvExample.fromJson));

  @override
  Future<ApiResult<int>> saveExample({
    required String title,
    String? note,
    PkFile? packingFile,
    PkFile? invoiceFile,
    required List<IvLine> sourceLines,
    required IvInvoice invoice,
  }) async {
    String? packingPath, invoicePath;
    if (packingFile != null) {
      final r = await _upload('iv-ex', packingFile);
      if (r case ApiFailure(:final message, :final statusCode)) return ApiFailure(message: message, statusCode: statusCode);
      packingPath = (r as ApiSuccess<String>).data;
    }
    if (invoiceFile != null) {
      final r = await _upload('iv-ex', invoiceFile);
      if (r case ApiFailure(:final message, :final statusCode)) return ApiFailure(message: message, statusCode: statusCode);
      invoicePath = (r as ApiSuccess<String>).data;
    }
    return _rpc('invoice_example_save', {
      'p': {
        'title': title,
        'note': note,
        'packing_file_name': packingFile?.name,
        'packing_path': packingPath,
        'invoice_file_name': invoiceFile?.name,
        'invoice_path': invoicePath,
        'source_lines': [for (final l in sourceLines) l.toJson()],
        'header': invoice.header.toJson(),
        'invoice_lines': [for (final l in invoice.lines) l.toJson()],
      },
    }, (d) => (d as num).toInt());
  }

  @override
  Future<ApiResult<bool>> archiveExample(int id) => _rpc('invoice_example_archive', {'p_id': id}, (d) => d == true);

  @override
  Future<ApiResult<IvInvoice>> readInvoice(String fileName, Uint8List bytes) async {
    final rows = readSheetRows(fileName, bytes, want: SheetWant.invoice);
    final mime = documentMime(fileName);
    if (rows == null && mime == null) return const ApiFailure(message: 'unsupported file');
    final r = await _fn({
      'mode': 'read_invoice',
      'file_name': fileName,
      if (rows != null) 'rows': rows else ...{'mime': mime, 'file_base64': base64Encode(bytes)},
    });
    return switch (r) {
      ApiSuccess(:final data) => ApiSuccess((
          header: IvHeader.fromJson(data['header'] is Map ? (data['header'] as Map).cast() : const {}),
          lines: _rows(data['lines'], IvLine.fromJson),
        )),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<List<IvProposal>>> proposals() => _rpc('invoice_proposals_list', {}, (d) => _rows(d, IvProposal.fromJson));

  @override
  Future<ApiResult<IvProposal>> proposal(int id) =>
      _rpc('invoice_proposal_get', {'p_id': id}, (d) => IvProposal.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<int>> propose({
    required String title,
    required List<IvLine> lines,
    Map<String, Object?> given = const {},
    String? constraints,
    int? shipmentId,
    PkFile? packingFile,
  }) async {
    String? path;
    if (packingFile != null) {
      final r = await _upload('iv-pp', packingFile);
      if (r case ApiSuccess(:final data)) path = data;
    }
    final r = await _fn({
      'mode': 'propose',
      'title': title,
      'lines': [for (final l in lines) l.toJson()],
      'header': given,
      'constraints': constraints,
      'shipment_id': shipmentId,
      'packing_file_name': packingFile?.name,
      'packing_path': path,
    });
    return switch (r) {
      ApiSuccess(:final data) => ApiSuccess((data['id'] as num).toInt()),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<IvDecision>> decide(int id, {required bool adopt, IvInvoice? taken, PkFile? takenFile}) async {
    String? path;
    if (takenFile != null) {
      final r = await _upload('iv-pp', takenFile);
      if (r case ApiSuccess(:final data)) path = data;
    }
    final r = await _fn({
      'mode': 'decide',
      'id': id,
      'status': adopt ? 'adopted' : 'rejected',
      if (taken != null) 'final': {'header': taken.header.toJson(), 'lines': [for (final l in taken.lines) l.toJson()]},
      'final_file_name': takenFile?.name,
      'final_path': path,
    });
    return switch (r) {
      ApiSuccess(:final data) => ApiSuccess((
          diff: data['diff'] is Map ? IvDiff.fromJson((data['diff'] as Map).cast()) : null,
          review: data['review'] is Map ? PkReview.fromJson((data['review'] as Map).cast()) : null,
          rulesVersion: (data['rules_version'] as num?)?.toInt(),
        )),
      ApiFailure(:final message, :final statusCode) => ApiFailure(message: message, statusCode: statusCode),
    };
  }

  @override
  Future<ApiResult<PkRules>> rules() => _rpc('invoice_rules_current', {}, (d) => PkRules.fromJson((d as Map).cast()));

  @override
  Future<ApiResult<List<PkRules>>> rulesHistory() => _rpc('invoice_rules_list', {}, (d) => _rows(d, PkRules.fromJson));

  @override
  Future<ApiResult<int>> saveRules(String bodyMd, {String? note}) => _rpc('invoice_rules_save', {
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

final invoiceAiRepositoryProvider = Provider<InvoiceAiRepository>((ref) =>
    InvoiceAiRepositoryImpl(ref.watch(restDioProvider), ref.watch(functionsDioProvider), ref.watch(storageDioProvider)));

T _or<T>(ApiResult<T> r) => r.when(success: (d) => d, failure: (e) => throw Exception(e.message));

final ivExamplesProvider = FutureProvider.autoDispose<List<IvExample>>((ref) async => _or(await ref.watch(invoiceAiRepositoryProvider).examples()));
final ivProposalsProvider =
    FutureProvider.autoDispose<List<IvProposal>>((ref) async => _or(await ref.watch(invoiceAiRepositoryProvider).proposals()));
final ivProposalProvider =
    FutureProvider.autoDispose.family<IvProposal, int>((ref, id) async => _or(await ref.watch(invoiceAiRepositoryProvider).proposal(id)));
final ivRulesProvider = FutureProvider.autoDispose<PkRules>((ref) async => _or(await ref.watch(invoiceAiRepositoryProvider).rules()));
final ivRulesHistoryProvider =
    FutureProvider.autoDispose<List<PkRules>>((ref) async => _or(await ref.watch(invoiceAiRepositoryProvider).rulesHistory()));
