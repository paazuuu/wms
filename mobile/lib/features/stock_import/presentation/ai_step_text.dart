import '../../../core/ui/ai_work_log.dart';
import '../../../l10n/app_localizations.dart';
import '../data/ai_job_steps_repository.dart';

/// A server step (0231) as a line of the work log; null for a step this
/// app does not know (a newer server).
WorkLogLine? aiStepLine(AppLocalizations l10n, AiJobStep s) {
  int n(String k) => s.n(k) ?? 0;
  final (String text, WorkLogState state)? t = switch (s.step) {
    'received' => (l10n.awReceived(s.s('name') ?? ''), WorkLogState.done),
    'kept' => (l10n.awKept, WorkLogState.done),
    'headings_known' => (l10n.awHeadingsKnown(n('count')), WorkLogState.done),
    'pdf_text_try' => (l10n.awPdfTextTry, WorkLogState.running),
    'pdf_text_done' => (l10n.awPdfTextDone(n('lines')), WorkLogState.done),
    'pdf_text_none' => (l10n.awPdfTextNone, WorkLogState.info),
    'sheet_read' => (l10n.awSheetRead(n('lines')), WorkLogState.done),
    'extract_start' => (l10n.awExtractStart, WorkLogState.running),
    'extract_done' => (l10n.awExtractDone(n('lines'), n('secs')), WorkLogState.done),
    'extract_retry' => (
        s.n('expected') != null ? l10n.awExtractRetryExpected(n('expected')) : l10n.awExtractRetry(n('lines')),
        WorkLogState.running
      ),
    'verify_start' => (l10n.awVerifyStart(n('lines')), WorkLogState.running),
    'verify_done' => (l10n.awVerifyDone(n('secs')), WorkLogState.done),
    'verify_skipped' => (l10n.awVerifySkipped, WorkLogState.info),
    'compare_done' => (l10n.awCompareDone(n('disagree'), n('added'), n('dropped')), WorkLogState.done),
    'supplier' => s.s('name') == null ? null : (l10n.awSupplier(s.s('name')!), WorkLogState.done),
    'matching' => (l10n.awMatching(n('lines')), WorkLogState.running),
    'matched' => (l10n.awMatched(n('known'), n('lines'), n('secs')), WorkLogState.done),
    'nothing_read' => (l10n.awNothingRead, WorkLogState.failed),
    'failed' => (l10n.awFailed(s.s('message') ?? ''), WorkLogState.failed),
    _ => null,
  };
  if (t == null) return null;
  return WorkLogLine(s.at, t.$1, state: t.$2, key: 'server-${s.id}');
}
