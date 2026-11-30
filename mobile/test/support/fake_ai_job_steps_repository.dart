import 'package:wms_mobile/core/api/api_result.dart';
import 'package:wms_mobile/features/stock_import/data/ai_job_steps_repository.dart';

/// AIの作業ログ in memory (0231): the steps given, for any job.
class FakeAiJobStepsRepository implements AiJobStepsRepository {
  FakeAiJobStepsRepository([List<AiJobStep>? steps]) : steps = steps ?? [];

  final List<AiJobStep> steps;
  final asked = <String>[];

  @override
  Future<ApiResult<List<AiJobStep>>> list(String job, {int after = 0}) async {
    asked.add(job);
    return ApiSuccess([for (final s in steps) if (s.id > after) s]);
  }
}
