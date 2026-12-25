import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_result.dart';
import '../../../core/api/clients.dart';
import '../domain/trade_qa.dart';

/// The list, as it comes with the app.
final tradeQaProvider = FutureProvider<List<TradeQa>>((ref) async {
  final b = await rootBundle.load('assets/data/trade_qa.json');
  final list = jsonDecode(utf8.decode(b.buffer.asUint8List(b.offsetInBytes, b.lengthInBytes))) as List;
  return [for (final x in list) TradeQa.fromJson((x as Map).cast())];
});

typedef TradeAsk = Future<ApiResult<TradeAnswer>> Function(String question, String lang);

/// The AI asked (trade-ask): the question alone is sent.
final tradeAskProvider = Provider<TradeAsk>((ref) {
  final functions = ref.watch(functionsDioProvider);
  return (question, lang) async {
    try {
      final r = await functions.post('/trade-ask',
          data: {'question': question, 'lang': lang}, options: Options(receiveTimeout: const Duration(seconds: 120)));
      return ApiSuccess(TradeAnswer.fromJson(((r.data as Map)['data'] as Map).cast<String, dynamic>()));
    } on DioException catch (e) {
      return mapDioError(e);
    }
  };
});
