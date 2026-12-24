import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/menu_button.dart';
import '../../../core/api/api_result.dart';
import '../../../core/config/app_config.dart';
import '../../../core/ui/ai_work_log.dart';
import '../../../core/ui/local_prefs.dart';
import '../../../core/ui/open_window.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../data/doc_name.dart' show pcNumbered;
import '../data/procurement_repository.dart';
import '../../../core/export/save_bytes.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import 'lines_editor.dart';
import 'pc_ai_work.dart';
import 'pc_file_read.dart' show pcPickFile;

String pcStatusLabel(AppLocalizations l, PcStatus s) => switch (s) {
      PcStatus.inquiry => l.pcStatusInquiry,
      PcStatus.answered => l.pcStatusAnswered,
      PcStatus.replied => l.pcStatusReplied,
      PcStatus.confirmed => l.pcStatusConfirmed,
      PcStatus.delivered => l.pcStatusDelivered,
      PcStatus.closed => l.pcStatusClosed,
    };

StatusTone pcStatusTone(PcStatus s) => switch (s) {
      PcStatus.inquiry => StatusTone.neutral,
      PcStatus.answered || PcStatus.replied => StatusTone.info,
      PcStatus.confirmed => StatusTone.warning,
      PcStatus.delivered => StatusTone.success,
      PcStatus.closed => StatusTone.neutral,
    };

String pcStepLabel(AppLocalizations l, PcStepKind k) => switch (k) {
      PcStepKind.inquiry => l.pcStepInquiry,
      PcStepKind.answer => l.pcStepAnswer,
      PcStepKind.reply => l.pcStepReply,
      PcStepKind.confirm => l.pcStepConfirm,
      PcStepKind.invoice => l.pcStepInvoice,
      PcStepKind.delivery => l.pcStepDelivery,
      PcStepKind.shipment => l.pcStepShipment,
      PcStepKind.note => l.pcStepNote,
    };

IconData pcStepIcon(PcStepKind k) => switch (k) {
      PcStepKind.inquiry => Icons.outgoing_mail,
      PcStepKind.answer => Icons.mark_email_read_outlined,
      PcStepKind.reply => Icons.reply_outlined,
      PcStepKind.confirm => Icons.verified_outlined,
      PcStepKind.invoice => Icons.receipt_long_outlined,
      PcStepKind.delivery => Icons.inventory_2_outlined,
      PcStepKind.shipment => Icons.local_shipping_outlined,
      PcStepKind.note => Icons.sticky_note_2_outlined,
    };

/// The column a step fills, as its heading.
String pcCountLabel(AppLocalizations l, PcStepKind k) => switch (k) {
      PcStepKind.inquiry => l.pcColWished,
      PcStepKind.answer => l.pcColAvailableQty,
      PcStepKind.reply => l.pcColReply,
      PcStepKind.confirm => l.pcColConfirmed,
      PcStepKind.invoice => l.pcColUnitPrice,
      PcStepKind.delivery => l.pcColDelivered,
      PcStepKind.shipment => l.pcColShipped,
      PcStepKind.note => '',
    };

String pcAvailableLabel(AppLocalizations l, String? a) => switch (a) {
      'yes' => l.pcAvailYes,
      'no' => l.pcAvailNo,
      'partial' => l.pcAvailPartial,
      _ => '—',
    };

String _two(int v) => v.toString().padLeft(2, '0');

/// 2026/11/13.
String fmtDay(DateTime? d) => d == null ? '—' : '${d.year}/${_two(d.month)}/${_two(d.day)}';

/// 2026/11/13 14:05.
String fmtAt(DateTime? d) => d == null ? '—' : '${fmtDay(d)} ${_two(d.hour)}:${_two(d.minute)}';

/// 1,234; '—' for nothing.
String fmtQty(int? v) {
  if (v == null) return '—';
  final s = v.abs().toString();
  final b = StringBuffer(v < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// +12 / -3 / ±0; '—' for nothing.
String fmtGap(int? v) => v == null ? '—' : (v > 0 ? '+${fmtQty(v)}' : (v == 0 ? '±0' : fmtQty(v)));

class PcStatusPill extends StatelessWidget {
  const PcStatusPill(this.status, {super.key});

  final PcStatus status;

  @override
  Widget build(BuildContext context) =>
      StatusPill(tone: pcStatusTone(status), label: pcStatusLabel(AppLocalizations.of(context), status), dense: true);
}

/// A gap shown in color: short in red, over in blue, even in grey.
class GapText extends StatelessWidget {
  const GapText(this.gap, {super.key});

  final int? gap;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final g = gap;
    return Text(fmtGap(g),
        style: TextStyle(
            fontWeight: g != null && g != 0 ? FontWeight.w600 : null,
            color: g == null || g == 0 ? s.onSurfaceVariant : (g < 0 ? s.error : s.primary)));
  }
}

/// Who may do what (the server checks too), in three steps (0271):
/// 現場（倉庫）— see the orders' products and dates, receive, pack and
/// ship; 発注・税務 ([edit]: purchase_order.manage) — make and confirm
/// orders, prices, invoices and payments, cancelling, the export and tax
/// documents; システム管理者 ([admin]) — all of it and the settings.
class PcRights {
  const PcRights({this.edit = false, this.receive = false, this.ship = false, this.admin = false, this.systemAdmin = false});

  final bool edit;
  final bool receive;
  final bool ship;
  final bool admin;

  /// The system administrator only (not 編集者・倉庫管理者): what is still being
  /// tried out, such as asking the AI about orders (0286).
  final bool systemAdmin;
}

final pcRightsProvider = Provider<PcRights>((ref) {
  final u = ref.watch(authControllerProvider).user;
  if (u == null) return const PcRights();
  final admin = u.roles.contains('system_admin');
  bool has(String p) => admin || u.permissions.contains(p);
  return PcRights(
    edit: has('purchase_order.manage'),
    receive: has('purchase_order.manage') || has('receiving.confirm'),
    ship: has('purchase_order.manage') || has('ship.complete'),
    admin: admin || u.permissions.contains('system.settings'),
    systemAdmin: admin,
  );
});

/// The server's word for what went wrong, in the reader's language.
String pcErrorText(AppLocalizations l, String message) {
  if (message.contains('pc_over_stock')) return l.pcErrOverStock;
  if (message.contains('pc_case_closed')) return l.pcErrCaseClosed;
  if (message.contains('pc_no_lines')) return l.pcErrNoLines;
  if (message.contains('pc_cancel_too_many')) return l.crErrTooMany;
  if (message.contains('pc_order_not_draft')) return l.ordErrNotDraft;
  if (message.contains('pc_order_has_goods')) return l.orErrHasGoods;
  if (message.contains('pc_line_has_goods')) return l.oeErrHasGoods;
  if (message.contains('pc_order_removed')) return l.orRemoved;
  if (message.contains('pc_shipment_empty')) return l.pcErrShipmentEmpty;
  if (message.contains('pc_shipment_not_planned')) return l.pcErrShipmentNotPlanned;
  if (message.contains('pc_file_kind')) return l.pcErrFileKind;
  if (message.contains('eml_no_text')) return l.pcErrMailEmpty;
  if (message.contains('eml_no_lines')) return l.pcErrNoLines;
  if (message.contains('office_not_configured')) return l.pcOfficeNotConfigured;
  if (message.contains('office_file_kind')) return l.pcOfficeFileKind;
  if (message.contains('pc_supplier_merge_later_first')) return l.suaErrLaterFirst;
  if (message.contains('pc_supplier_split_nothing')) return l.suaSplitNothing;
  if (message.contains('pc_supplier_split_same_name')) return l.suaErrSameName;
  if (message.contains('pc_supplier_merged_already')) return l.suaErrMerged;
  if (message.contains('pc_transfer_twice')) return l.mfTwiceNote;
  if (message.contains('pc_transfer_too_much')) return l.mfErrTooMuch;
  if (message.contains('pc_transfer_not_found')) return l.mfErrGone;
  if (message.contains('pc_transfer_amount_day_needed')) return l.mfErrAmountDay;
  if (message.contains('not permitted')) return l.pcErrNotPermitted;
  return message;
}

/// Runs [call]; on failure tells the person (a snack bar) and gives null.
Future<T?> pcRun<T>(BuildContext context, Future<ApiResult<T>> call) async {
  final r = await call;
  return r.when(
    success: (d) => d,
    failure: (f) {
      if (context.mounted) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pcErrorText(l, f.message))));
      }
      return null;
    },
  );
}

void pcToast(BuildContext context, String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// A card with a heading, for sections of a screen. With [foldKey] it folds
/// (アコーディオン, 0285): its heading opened and closed with a tap, and
/// kept so in this browser; [open] is how it starts the first time.
class PcSection extends StatefulWidget {
  const PcSection(
      {super.key, required this.title, required this.child, this.trailing, this.padding = true, this.foldKey, this.open = true});

  final String title;
  final Widget child;
  final Widget? trailing;
  final bool padding;
  final String? foldKey;
  final bool open;

  @override
  State<PcSection> createState() => _PcSectionState();
}

class _PcSectionState extends State<PcSection> {
  late bool _open = switch (widget.foldKey == null ? null : readLocalPref('fold.${widget.foldKey}')) {
    '1' => true,
    '0' => false,
    _ => widget.open,
  };

  void _toggle() {
    setState(() => _open = !_open);
    writeLocalPref('fold.${widget.foldKey}', _open ? '1' : '0');
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final folds = widget.foldKey != null;
    final title = Text(widget.title, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700));
    final heading = !folds
        ? title
        : InkWell(
            key: ValueKey('fold-${widget.foldKey}'),
            onTap: _toggle,
            borderRadius: BorderRadius.circular(6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(_open ? Icons.expand_more : Icons.chevron_right, size: 22, color: t.colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Flexible(child: title),
            ]),
          );
    final shown = !folds || _open;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: EdgeInsets.fromLTRB(folds ? 8 : 16, 12, 12, shown ? 8 : 12),
          // The title and the buttons side by side; when they do not fit, the
          // buttons go below and wrap (a narrow window, many buttons).
          child: widget.trailing == null || !shown
              ? Align(alignment: Alignment.centerLeft, child: heading)
              : Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 6,
                  spacing: 12,
                  children: [heading, widget.trailing!],
                ),
        ),
        if (shown)
          if (widget.padding) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: widget.child) else widget.child,
      ]),
    );
  }
}

/// A heading over sections that go together (いまの状況, 注文の内容 …).
class PcGroupLabel extends StatelessWidget {
  const PcGroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Row(children: [
        Text(text,
            style: t.textTheme.labelLarge
                ?.copyWith(color: t.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: t.colorScheme.outlineVariant)),
      ]),
    );
  }
}

/// Picks a day (a date dialog).
Future<DateTime?> pickDay(BuildContext context, DateTime? initial) => showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

/// Picks a day and a time.
Future<DateTime?> pickDayTime(BuildContext context, DateTime initial) async {
  final d = await pickDay(context, initial);
  if (d == null || !context.mounted) return null;
  final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
  return DateTime(d.year, d.month, d.day, t?.hour ?? initial.hour, t?.minute ?? initial.minute);
}

/// 12,000 (money; decimals only when there are some).
String fmtMoney(double? v) {
  if (v == null) return '—';
  final whole = v.truncate();
  final cents = ((v - whole).abs() * 100).round();
  return cents == 0 ? fmtQty(whole) : '${fmtQty(whole)}.${cents.toString().padLeft(2, '0')}';
}

/// A unit price as it is stored: every decimal shown, none rounded (0297):
/// 58.8, 609.5, 12.345, 1,200.
String fmtPrice(double? v) {
  if (v == null) return '—';
  final s = v.abs().toString();
  final m = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(s);
  if (m == null) return v.toString();
  final frac = m.group(2);
  return '${v < 0 ? '-' : ''}${fmtQty(int.parse(m.group(1)!))}${frac == null || frac == '0' ? '' : '.$frac'}';
}

String pcJanSourceLabel(AppLocalizations l, String? source) => switch (source) {
      'library' => l.pcJanSrcLibrary,
      'supplier' => l.pcJanSrcSupplier,
      'history' => l.pcJanSrcHistory,
      'catalog' => l.pcJanSrcCatalog,
      'web' => l.pcJanSrcWeb,
      'knowledge' => l.knSrcKnowledge,
      'manual' => l.knSrcManual,
      'order' => l.knSrcOrder,
      'invoice' => l.knSrcInvoice,
      'shop' => l.pcJanSrcShop,
      _ => '',
    };

/// How a person settled a line (0272), and what was read before.
String pcFixText(AppLocalizations l, PcLineFix f) => [
      switch (f.kind) {
        PcFixKind.code => l.fixKindCode,
        PcFixKind.jan => l.fixKindJan,
        PcFixKind.manual => l.fixKindManual,
      },
      l.fixWas(f.fileJan ?? '—', f.fileCode ?? '—'),
      if (f.at != null) fmtAt(f.at!),
    ].join('\n');

/// 手動: the mark of a line a person settled (0272), what was read before
/// in its tooltip.
class PcFixMark extends StatelessWidget {
  const PcFixMark(this.fix, {super.key});

  final PcLineFix fix;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return Tooltip(
      message: pcFixText(l, fix),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(color: pcFixColor.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(6), border: Border.all(color: pcFixColor)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.edit_note, size: 14, color: pcFixColor),
          const SizedBox(width: 2),
          Text(l.fixBadge, style: t.textTheme.labelSmall?.copyWith(color: pcFixColor, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

/// The colour of what a person settled by hand (0272).
const pcFixColor = Color(0xFF1E88E5);

/// Where the person is and what to do next (今ここ, 次にやること): yellow —
/// with red (what is wrong) and blue (settled by hand), the only colours
/// marking the screens.
const pcNowColor = Color(0xFFFFC107);
const pcNowInk = Color(0xFF3A2A00);

String pcMissLabel(AppLocalizations l, String? miss) => switch (miss) {
      'recent_miss' => l.pcJanMissRecent,
      'no_code' => l.pcJanMissNoCode,
      'error' => l.pcJanMissError,
      'gave_up' => l.pcJanMissGaveUp,
      _ => l.pcJanMissNotFound,
    };

/// The JAN each row read from a file has for its 品番 (0238), asked of the
/// server in rounds (the web a few at a time) — [progress] told after each
/// round, stopped when [cancelled] says so. Each row gets what was found,
/// and a warning where its JAN is not the 品番's (or, for a line of the
/// case, the file's JAN is not the case's). How many were marked. [strong]
/// (0259): the stronger model, for rows the light one did not find; what it
/// does not find leaves what was found before.
Future<int> pcApplyFoundJans(ProcurementRepository repo, List<PcEditRow> rows, AppLocalizations l,
    {void Function(int done, int total)? progress, bool Function()? cancelled, bool strong = false}) async {
  // What the row says now (a 品番 a person changed is the one asked about).
  String? codeOf(PcEditRow r) => _orNull(r.code.text) ?? r.read!.productCode ?? r.base.productCode;
  final ask = <int, PcEditRow>{
    for (final (i, r) in rows.indexed)
      if (r.read != null && (codeOf(r) ?? '').trim().isNotEmpty) i: r,
  };
  var todo = ask.keys.toList();
  final total = todo.length;
  var rounds = 0;
  while (todo.isNotEmpty && rounds < 30 && !(cancelled?.call() ?? false)) {
    rounds++;
    final res = await repo.findJans([
      for (final i in todo)
        (
          i,
          codeOf(ask[i]!)!,
          _orNull(ask[i]!.maker.text) ?? ask[i]!.read!.maker ?? ask[i]!.base.maker,
          ask[i]!.read!.name ?? ask[i]!.base.name
        ),
    ], strong: strong, fileJans: {
      for (final i in todo)
        if (RegExp(r'^\d{8,14}$').hasMatch(ask[i]!.jan.text.trim())) i: ask[i]!.jan.text.trim(),
    });
    final next = switch (res) {
      ApiSuccess(:final data) => () {
          for (final e in data.$1.entries) {
            final r = ask[e.key];
            if (r != null && (e.value.jan != null || r.found?.jan == null)) r.found = e.value;
          }
          return data.$2;
        }(),
      ApiFailure() => const <int>[],
    };
    if (next.length >= todo.length) break;
    todo = next;
    progress?.call(total - todo.length, total);
  }
  return pcMarkJanWarnings(rows, l);
}

/// Each row given a warning where its JAN is not the one found for its 品番
/// (or, for a line of the case, the file's JAN is not the case's). How many.
int pcMarkJanWarnings(List<PcEditRow> rows, AppLocalizations l) {
  var marked = 0;
  for (final r in rows) {
    r.warning = null;
    // Settled by a person (0272): nothing more to say of it.
    if (r.fix != null) continue;
    final fileJan = r.read?.janCode;
    if (r.janMismatch) {
      r.warning = l.pcJanMismatch(r.janNow!, r.found!.jan!, pcJanSourceLabel(l, r.found!.source));
    } else if (r.fixed && fileJan != null && r.base.janCode != null && fileJan != r.base.janCode) {
      r.warning = l.pcJanDiffersCase(fileJan, r.base.janCode!);
    } else if (!r.fixed && fileJan != null && r.found?.jan != null && fileJan != r.found!.jan) {
      r.warning = l.pcJanMismatch(fileJan, r.found!.jan!, pcJanSourceLabel(l, r.found!.source));
    }
    if (r.warning != null) marked++;
  }
  return marked;
}

/// [pcApplyFoundJans] with the AI's work window (how far it has come, what
/// it is doing), which can be stopped (what was found so far is kept).
Future<int> pcFindJansWithProgress(BuildContext context, ProcurementRepository repo, List<PcEditRow> rows) async {
  final l = AppLocalizations.of(context);
  final w = PcAiWork.open(context, title: l.pcFindingJans, hint: l.pcFindingJansHint);
  w.say(l.vfByCode(rows.where((r) => r.read != null).length));
  final n = await pcApplyFoundJans(repo, rows, l, progress: (a, b) {
    w.progress.value = (a, b);
    w.say(l.vfRound(a, b), key: 'round');
  }, cancelled: () => w.stopped);
  w.close();
  return n;
}

/// The row's number as the person sees it: its Excel row, else its place.
String pcRowLabel(List<PcEditRow> rows, PcEditRow r) => r.rowNo != null ? '${r.rowNo}' : '${rows.indexOf(r) + 1}';

/// Each row read from a file checked, with the AI's work window — the
/// pointers moving, what it is doing now (0257, 0259, 0272). A 品番 is
/// written wrong less often than a JAN, so first by the 品番 (the JAN it
/// has: known ones at once, the web for the rest); then, only for a row
/// that did not show right that way, by the JAN the file gives (the 品番 it
/// belongs to); and the rows still not shown right asked once more of a
/// stronger model, the same two ways — once for this file, within a few
/// minutes, so it cannot go round and round (a person can ask again for a
/// row: [pcRecheckRow]). Every row is marked checked, so one nothing shows
/// right is framed red. How many to look at.
Future<int> pcVerifyWithProgress(BuildContext context, ProcurementRepository repo, List<PcEditRow> rows) async {
  final l = AppLocalizations.of(context);
  final w = PcAiWork.open(context, title: l.pcFindingJans, hint: l.pcVerifyHint);
  final open = [for (final r in rows) if (!r.fixed && r.fix == null) r];
  List<PcEditRow> notShown() => [for (final r in open) if (!r.confirmed) r];
  void round(int a, int b) {
    w.progress.value = (a, b);
    w.say(l.vfRound(a, b), key: 'round-${w.title.value}');
  }

  w.say(l.vfStart(open.length), state: WorkLogState.info);
  // 1. By the 品番.
  w.say(l.vfByCode(open.where((r) => r.read != null).length));
  await pcApplyFoundJans(repo, open, l, progress: round, cancelled: () => w.stopped);
  // 2. By the JAN, only for the rows the 品番 did not show right.
  if (!w.stopped && notShown().isNotEmpty) {
    w.title.value = l.pcVerifyByJan;
    w.say(l.vfByJan(notShown().length));
    await _codesByJanRounds(repo, notShown(), w.progress, () => w.stopped, onRound: round, from: (s) => pcJanSourceLabel(l, s));
  }
  // 3. The rows still not shown right, asked of a stronger model — once by
  // the 品番 and once by the JAN at most, within a few minutes.
  final left = notShown();
  if (!w.stopped && left.isNotEmpty) {
    w.title.value = l.pcVerifyStrong(left.length);
    w.say(l.vfStrong(left.length, [
      for (final r in left.take(6)) [pcRowLabel(rows, r), r.code.text.trim()].where((x) => x.isNotEmpty).join(' '),
      if (left.length > 6) '…',
    ].join('、')));
    final until = DateTime.now().add(pcStrongBudget);
    bool over() => w.stopped || DateTime.now().isAfter(until);
    await pcApplyFoundJans(repo, left, l, progress: round, cancelled: over, strong: true);
    if (!over()) {
      await _codesByJanRounds(repo, notShown(), w.progress, over, strong: true, onRound: round, from: (s) => pcJanSourceLabel(l, s));
    }
    for (final r in left) {
      w.say(r.confirmed ? l.vfRowOk(pcRowLabel(rows, r)) : l.vfRowMiss(pcRowLabel(rows, r)),
          state: r.confirmed ? WorkLogState.done : WorkLogState.failed);
    }
  }
  final warned = pcMarkJanWarnings(open, l);
  for (final r in open) {
    r.checked = true;
  }
  final n = warned + rows.where((r) => r.foundCode?.differs ?? false).length;
  w.finish(l.vfDone(notShown().length));
  w.close();
  return n;
}

/// One row looked at again, on a person's word (0272): its 品番 asked of the
/// stronger AI (the JAN, name, weight and size — kept in the knowledge),
/// then its JAN (the 品番 it belongs to), in the AI's work window, which
/// stays to read what was found. Whether it now shows right.
Future<bool> pcRecheckRow(BuildContext context, ProcurementRepository repo, List<PcEditRow> rows, PcEditRow r) async {
  final l = AppLocalizations.of(context);
  final w = PcAiWork.open(context, title: l.rcTitle, canStop: false);
  final code = r.code.text.trim(), jan = r.jan.text.trim();
  String why(String? miss) => pcMissLabel(l, miss);
  w.say(l.rcStart(pcRowLabel(rows, r), code.isEmpty ? '—' : code, jan.isEmpty ? '—' : jan), state: WorkLogState.info);
  if (code.isNotEmpty) {
    w.say(l.rcByCode(code));
    r.read ??= PcLine(productCode: code, maker: _orNull(r.maker.text), name: _orNull(r.name.text), janCode: _orNull(jan));
    final before = r.found;
    r.found = null;
    await pcApplyFoundJans(repo, [r], l, strong: true);
    r.found ??= before;
    final f = r.found;
    if (f?.jan != null) {
      w.say(l.rcCodeFound(f!.jan!, pcJanSourceLabel(l, f.source)), state: WorkLogState.done);
    } else {
      w.say(l.rcCodeMiss(why(f?.miss)), state: WorkLogState.failed);
    }
  }
  if (RegExp(r'^\d{8,14}$').hasMatch(jan)) {
    w.say(l.rcByJan(jan));
    await _codesByJanRounds(repo, [r], w.progress, () => false, strong: true, from: (s) => pcJanSourceLabel(l, s));
    final c = r.foundCode;
    if (c?.code != null) {
      w.say(l.rcJanFound(c!.code!, pcJanSourceLabel(l, c.source)), state: WorkLogState.done);
    } else {
      w.say(l.rcJanMiss(why(c?.miss)), state: WorkLogState.failed);
    }
  }
  pcMarkJanWarnings([r], l);
  r.checked = true;
  final ok = r.confirmed && r.warning == null && !(r.foundCode?.differs ?? false);
  final mixed = r.warning != null || (r.foundCode?.differs ?? false);
  w.finish(ok ? l.rcSame : (mixed ? l.rcDiffer : l.rcNone));
  await w.closed();
  return ok;
}

String? _orNull(String v) => v.trim().isEmpty ? null : v.trim();

/// The prices the supplier's file gave (単価, 定価, 掛率, 単位; 0275) kept for
/// each product, where they changed — so what each supplier asks can be
/// looked up, with the 掛率 before. How many were kept (0 when the file gave
/// none, or there is no one supplier to keep them for).
Future<int> pcKeepPrices(ProcurementRepository repo, List<PcEditRow> rows,
    {int? supplierId, String? supplierName, required String source, int? caseId, int? orderId, String? fileName}) async {
  if (supplierId == null && (supplierName ?? '').trim().isEmpty) return 0;
  final lines = [
    for (final r in rows)
      if (r.read != null && !r.isBlank && (r.read!.unitPrice != null || r.read!.priceInfo.isNotEmpty))
        () {
          final x = r.toLine(PcStepKind.inquiry);
          final p = r.read!.priceInfo;
          return {
            'jan': x.janCode, 'code': x.productCode, 'maker': x.maker, 'name': x.name, 'qty': r.count,
            'unit_price': r.read!.unitPrice, 'list_price': p['list_price'], 'rate': p['rate'], 'unit': p['unit'],
          };
        }(),
  ];
  if (lines.isEmpty) return 0;
  final res = await repo.recordPrices({
    'supplier_id': supplierId, 'supplier_name': supplierName, 'source': source, 'case_id': caseId, 'order_id': orderId,
    'file_name': fileName, 'lines': lines,
  });
  return res is ApiSuccess<int> ? res.data : 0;
}

/// The rows a person settled (0272) kept in the knowledge: each 品番 has the
/// JAN it was given, checked by a person — so the next file finds it.
Future<void> pcKeepFixes(ProcurementRepository repo, List<PcEditRow> rows) async {
  for (final r in rows) {
    final code = r.code.text.trim(), jan = r.jan.text.trim();
    if (r.fix == null || code.isEmpty || !RegExp(r'^(\d{8}|\d{13})$').hasMatch(jan)) continue;
    await repo.knowledgeConfirm(code, jan, maker: _orNull(r.maker.text), name: _orNull(r.name.text));
  }
}

/// How long the stronger AI may take over the rows left, at most (0260).
const pcStrongBudget = Duration(minutes: 3);

/// The 品番 each row's JAN belongs to (0257), asked in rounds; a row with no
/// JAN of 8–14 digits is left. What is not found leaves what was before.
Future<void> _codesByJanRounds(ProcurementRepository repo, List<PcEditRow> rows, ValueNotifier<(int, int)> done, bool Function() cancelled,
    {bool strong = false, void Function(int done, int total)? onRound, String Function(String? source)? from}) async {
  final byJan = <int, PcEditRow>{
    for (final (i, r) in rows.indexed)
      if (RegExp(r'^\d{8,14}$').hasMatch(r.jan.text.trim())) i: r,
  };
  var todo = byJan.keys.toList();
  var rounds = 0;
  done.value = (0, todo.length);
  while (todo.isNotEmpty && rounds < 30 && !cancelled()) {
    rounds++;
    final res = await repo.codesByJan([
      for (final i in todo) (i, byJan[i]!.jan.text.trim(), byJan[i]!.code.text.trim(), byJan[i]!.maker.text.trim()),
    ], strong: strong);
    final next = switch (res) {
      ApiSuccess(:final data) => () {
          for (final e in data.$1.entries) {
            final r = byJan[e.key];
            if (r != null && !data.$2.contains(e.key) && (e.value.code != null || r.foundCode?.code == null)) {
              r.foundCode = e.value;
              // A row with no 品番 (the file gave a wholesaler's own code, or
              // none): the 品番 its JAN belongs to filled in (0274).
              final c = e.value.code;
              if (c != null && r.code.text.trim().isEmpty && !r.fixed) {
                r.code.text = c;
                r.filled['code'] = from?.call(e.value.source) ?? '';
              }
            }
          }
          return data.$2;
        }(),
      ApiFailure() => const <int>[],
    };
    done.value = (byJan.length - next.length, byJan.length);
    onRound?.call(byJan.length - next.length, byJan.length);
    if (next.length >= todo.length) break;
    todo = next;
  }
}

/// A line's field, as a correction names it.
String pcFieldLabel(AppLocalizations l, String field) => switch (field) {
      'jan_code' => l.pcColJan,
      'maker' => l.pcColMaker,
      'product_code' => l.pcColProductCode,
      'name' => l.pcColName,
      'name_en' => l.pcColNameEn,
      'class_code' => l.pcClassCode,
      'wished_qty' => l.pcColWished,
      'available' => l.pcColAvailable,
      'available_qty' => l.pcColAvailableQty,
      'reply_qty' => l.pcColReply,
      'confirmed_qty' => l.pcColConfirmed,
      'delivered_qty' => l.pcColDelivered,
      'unit_price' => l.pcColUnitPrice,
      'note' => l.pcColNote,
      'removed' => l.pcRemoveLine,
      _ => field,
    };

String pcStageLabel(AppLocalizations l, PcStage s) => switch (s) {
      PcStage.order => l.pcStageOrder,
      PcStage.answer => l.pcStageAnswer,
      PcStage.reply => l.pcStageReply,
      PcStage.confirm => l.pcStageConfirm,
      PcStage.invoice => l.pcStageInvoice,
      PcStage.delivery => l.pcStageDelivery,
      PcStage.packing => l.pcStagePacking,
      PcStage.shipment => l.pcStageShipment,
      PcStage.shipmentInvoice => l.pcStageShipmentInvoice,
    };

IconData pcStageIcon(PcStage s) => switch (s) {
      PcStage.order => Icons.outgoing_mail,
      PcStage.answer => Icons.mark_email_read_outlined,
      PcStage.reply => Icons.reply_outlined,
      PcStage.confirm => Icons.verified_outlined,
      PcStage.invoice => Icons.receipt_long_outlined,
      PcStage.delivery => Icons.inventory_2_outlined,
      PcStage.packing => Icons.pallet,
      PcStage.shipment => Icons.local_shipping_outlined,
      PcStage.shipmentInvoice => Icons.request_page_outlined,
    };

String pcDocLabel(AppLocalizations l, String kind) => switch (kind) {
      'order_sheet' => l.pcDocOrderSheet,
      'comparison' => l.pcDocComparison,
      'packing_list' => l.pcDocPackingList,
      'invoice' => l.pcDocInvoice,
      'received' => l.docReceived,
      'other:cancel_notice' => l.docCancelNotice,
      'other:export_permit' => l.docExportPermit,
      'other:bl_awb' => l.docBlAwb,
      _ => l.pcDocOther,
    };

/// Who a document is for: 社外用 (made to send — 発注書, 正式発注書, PL,
/// INV, キャンセルのご連絡), 社内用 (比較表 and every 社内確認: never sent), or
/// 受け取り (what came from the supplier, customs or the forwarder).
enum PcAudience { outward, inward, received }

PcAudience pcDocAudience(String kind, {bool received = false}) {
  if (received || kind == 'received' || kind == 'other:export_permit' || kind == 'other:bl_awb') return PcAudience.received;
  if (kind == 'comparison') return PcAudience.inward;
  return PcAudience.outward;
}

String pcAudienceLabel(AppLocalizations l, PcAudience a) => switch (a) {
      PcAudience.outward => l.docAudOut,
      PcAudience.inward => l.docAudIn,
      PcAudience.received => l.docAudReceived,
    };

/// The audience as a small mark: blue to send, yellow ours, grey received.
class PcAudienceMark extends StatelessWidget {
  const PcAudienceMark(this.audience, {super.key});

  final PcAudience audience;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final color = switch (audience) {
      PcAudience.outward => t.colorScheme.primary,
      PcAudience.inward => pcNowColor,
      PcAudience.received => t.colorScheme.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(10)),
      child: Text(pcAudienceLabel(AppLocalizations.of(context), audience),
          style: t.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
    );
  }
}

/// What a file that came from the supplier is: by the step it came with.
String pcReceivedLabel(AppLocalizations l, String? sub) => switch (sub) {
      'invoice_file' => l.pcInvoiceFile,
      'payment_file' => l.pcPaymentFile,
      null => l.docReceived,
      _ => pcStepLabel(l, pcStepKindFrom(sub)),
    };

/// A document made here: saved for the person (a download), and kept with
/// what it belongs to as its next version (for the order's timeline, and
/// for editing in the office later). Says which version it became.
Future<void> pcKeepDoc(BuildContext context, ProcurementRepository repo, PcDocOwner? owner, String kind, String fileName, Uint8List bytes,
    {String? title, int? slot}) async {
  if (owner == null) {
    await saveBytes(fileName, bytes);
    return;
  }
  // Kept first, so it is downloaded under its number in the order (0284).
  final v = await pcRun(context, repo.addDoc(owner, kind, fileName, bytes, title: title, slot: slot));
  await saveBytes(pcNumbered(v?.label, fileName), bytes);
  // Only on the screen it was made from: a slow save may end on the next.
  if (v != null && context.mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
    final l = AppLocalizations.of(context);
    final doc = PcDoc(id: v.id, kind: kind, version: v.version, fileName: fileName, path: '', at: DateTime.now(), title: title);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          pcOfficeKind(fileName) == null ? l.pcDocKept(pcDocLabel(l, kind), v.version) : l.ofcKeptEdit(pcDocLabel(l, kind), v.version)),
      duration: const Duration(seconds: 6),
      // With a button, a notice stays for good unless told not to.
      persist: false,
      action: pcOfficeKind(fileName) == null ? null : SnackBarAction(label: l.ofcEdit, onPressed: () => pcOpenInOffice(context, repo, doc)),
    ));
  }
}

/// A stored file of an order downloaded under its number in the order
/// (0284): 「OD-000037-012_its name」.
Future<void> pcSaveStored(BuildContext context, ProcurementRepository repo, String path, String fileName) async {
  final b = await pcRun(context, repo.fileBytes(path));
  if (b == null) return;
  final got = await repo.fileLabels([path]);
  final label = got is ApiSuccess<Map<String, String>> ? got.data[path] : null;
  await saveBytes(pcNumbered(label, fileName), b);
}

/// Whether ONLYOFFICE opens a file (by its extension): 'edit', 'view' (PDF),
/// or null.
String? pcOfficeKind(String fileName) {
  final ext = fileName.split('.').last.toLowerCase();
  if (const ['xlsx', 'xlsm', 'csv', 'docx', 'pptx'].contains(ext)) return 'edit';
  if (ext == 'pdf') return 'view';
  return null;
}

/// A row of a stage: its icon in the colour of how far it has gone.
class PcStageDot extends StatelessWidget {
  const PcStageDot(this.info, {super.key, this.size = 30});

  final PcStageInfo info;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final (bg, fg) = switch (info.state) {
      PcStageState.done => (s.primary, s.onPrimary),
      PcStageState.partial => (s.tertiaryContainer, s.onTertiaryContainer),
      PcStageState.none => (s.surfaceContainerHighest, s.onSurfaceVariant),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: info.state == PcStageState.partial ? Border.all(color: s.tertiary, width: 2) : null,
      ),
      child: Icon(info.state == PcStageState.done ? Icons.check : pcStageIcon(info.stage), size: size * 0.55, color: fg),
    );
  }
}

/// A file saved for the person only (a download).
Future<void> pcSaveOnly(String fileName, Uint8List bytes) => saveBytes(fileName, bytes);

/// A line's JAN found for its 品番, in red when it is not the line's JAN.
class PcFoundJanText extends StatelessWidget {
  const PcFoundJanText(this.line, {super.key});

  final PcLine line;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    if (line.janFound == null) return const Text('—');
    return Tooltip(
      message: [pcJanSourceLabel(l, line.janFoundSource), if (line.janFoundUrl != null) line.janFoundUrl!].join('\n'),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(line.janMismatch ? Icons.error : Icons.check_circle,
            size: 14, color: line.janMismatch ? t.colorScheme.error : t.colorScheme.primary),
        const SizedBox(width: 4),
        Text(line.janFound!,
            style: TextStyle(color: line.janMismatch ? t.colorScheme.error : null, fontWeight: line.janMismatch ? FontWeight.w700 : null)),
      ]),
    );
  }
}

/// The page that opens one document in ONLYOFFICE: the server's editor,
/// given its signed settings.
String pcOfficeHtml(String server, Map<String, dynamic> config, {PcOfficeBar? bar}) {
  final b = base64Encode(utf8.encode(jsonEncode({'server': server, 'config': config})));
  const esc = HtmlEscape();
  final title = esc.convert('${(config['document'] as Map?)?['title'] ?? ''} · Chongko');
  final top = bar == null
      ? ''
      : '<div id="bar"><b>Chongko WMS</b><span class="doc">${esc.convert(bar.title)}</span>'
          '<span class="note">${esc.convert(bar.note)}</span>'
          '<a href="#" onclick="window.close();return false">${esc.convert(bar.back)}</a></div>';
  return '<!DOCTYPE html><html lang="ja"><head><meta charset="UTF-8"><title>$title</title>'
      '<style>html,body{margin:0;height:100%;font-family:system-ui,sans-serif}body{display:flex;flex-direction:column}'
      '#bar{display:flex;gap:16px;align-items:center;padding:8px 16px;background:#1f2328;color:#e6edf3;font-size:13px;flex:none}'
      '#bar .doc{font-weight:600}#bar .note{color:#9198a1;flex:1}#bar a{color:#4493f8}'
      '#ed{flex:1;min-height:0}#msg{padding:24px}</style></head>'
      '<body>$top<div id="ed"><p id="msg">…</p></div><script>(function(){'
      'var c=JSON.parse(new TextDecoder().decode(Uint8Array.from(atob("$b"),function(x){return x.charCodeAt(0)})));'
      'var s=document.createElement("script");s.src=c.server+"/web-apps/apps/api/documents/api.js";'
      's.onload=function(){new DocsAPI.DocEditor("ed",Object.assign({width:"100%",height:"100%"},c.config))};'
      's.onerror=function(){document.getElementById("msg").textContent="ONLYOFFICE ("+c.server+") に接続できません"};'
      'document.head.appendChild(s)})()</script></body></html>';
}

/// What the bar over the editor says: which document, that what is saved
/// comes back to Chongko, and the way back.
typedef PcOfficeBar = ({String title, String note, String back});

/// The address of office.html with a document's settings after the # (for
/// the phone and desktop apps, which open it in the browser).
String pcOfficeUrl(String server, Map<String, dynamic> config, {PcOfficeBar? bar}) {
  final b = base64Url
      .encode(utf8.encode(jsonEncode({
        'server': server,
        'config': config,
        if (bar != null) 'bar': {'title': bar.title, 'note': bar.note, 'back': bar.back}
      })))
      .replaceAll('=', '');
  return '${AppConfig.webAppUrl}/office.html#c=$b';
}

/// Opens [doc] in ONLYOFFICE: in a new tab of the browser (opened now, from
/// the click, so it is not blocked), or the phone's browser. What is saved
/// there comes back as the document's next version.
///
/// [tab]: one opened already from the click, when the document was made
/// (and kept) after it.
Future<void> pcOpenInOffice(BuildContext context, ProcurementRepository repo, PcDoc doc, {HtmlTab? tab}) async {
  tab ??= openHtmlTab();
  final lang = Localizations.localeOf(context).languageCode;
  final r = await pcRun(context, repo.officeConfig(doc.id, lang: lang));
  if (r == null) {
    tab?.close();
    return;
  }
  final (server, config) = r;
  if (!context.mounted) {
    tab?.close();
    return;
  }
  final l = AppLocalizations.of(context);
  final view = (config['editorConfig'] as Map?)?['mode'] == 'view';
  final bar = (
    title: '${pcDocLabel(l, doc.kind)}${doc.title == null ? '' : '（${doc.title}）'} v${doc.version}',
    note: view ? l.ofcBarView : l.ofcBarNote,
    back: l.ofcBarBack,
  );
  if (tab != null) {
    tab.show(pcOfficeHtml(server, config, bar: bar));
  } else if (!openExternalUrl(pcOfficeUrl(server, config, bar: bar)) && context.mounted) {
    pcToast(context, AppLocalizations.of(context).pcOfficeCannotOpen);
  }
  if (context.mounted) pcToast(context, AppLocalizations.of(context).pcOfficeOpened);
}

/// A new version of [doc] from a file (edited elsewhere: Excel, the
/// ONLYOFFICE desktop app). Its version, or null.
Future<int?> pcUploadVersion(BuildContext context, ProcurementRepository repo, PcDoc doc, String fileName, Uint8List bytes) {
  final owner = doc.caseId != null
      ? PcDocOwner.pcCase(doc.caseId!)
      : (doc.shipmentId != null ? PcDocOwner.shipment(doc.shipmentId!) : PcDocOwner.order(doc.orderId!));
  return pcRun(context, repo.addDoc(owner, doc.kind, fileName, bytes, title: doc.title)).then((v) => v?.version);
}

/// One document in a list: its kind and version, and what can be done with it
/// — open in ONLYOFFICE, download, upload a new version.
class PcDocTile extends ConsumerWidget {
  const PcDocTile(this.doc, {super.key, this.who, this.onChanged, this.label, this.readOnly = false});

  final PcDoc doc;
  final String? who;
  final VoidCallback? onChanged;

  /// What it is, when not one of the kinds made here.
  final String? label;

  /// A file only to download (one that came from the supplier).
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final rights = ref.watch(pcRightsProvider);
    final ext = doc.fileName.split('.').last.toLowerCase();
    final office = !readOnly && const ['xlsx', 'xlsm', 'csv', 'docx', 'pptx', 'pdf'].contains(ext);
    final canEdit = (rights.edit || rights.ship || rights.receive) && pcOfficeKind(doc.fileName) == 'edit';
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final name = label ?? pcDocLabel(l, doc.kind);
    return ListTile(
      key: ValueKey(readOnly ? 'doc-in-${doc.path}' : 'doc-${doc.id}'),
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(readOnly ? Icons.move_to_inbox_outlined : Icons.description_outlined),
      title: Text(readOnly
          ? '$name${who == null ? '' : '  · $who'}'
          : '$name${doc.title == null || doc.title == name ? '' : '（${doc.title}）'}  v${doc.version}${who == null ? '' : '  · $who'}'),
      subtitle: Text([doc.fileName, fmtAt(doc.at), if (doc.by != null) doc.by!].join(' · ')),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (office && wide)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: FilledButton.tonalIcon(
              key: ValueKey('doc-office-${doc.id}'),
              onPressed: () => pcOpenInOffice(context, repo, doc),
              icon: const Icon(Icons.edit_document, size: 18),
              label: Text(canEdit ? l.ofcEdit : l.ofcView),
            ),
          )
        else if (office)
          IconButton(
            key: ValueKey('doc-office-${doc.id}'),
            tooltip: canEdit ? l.ofcEdit : l.ofcView,
            icon: const Icon(Icons.edit_document),
            onPressed: () => pcOpenInOffice(context, repo, doc),
          ),
        // Opened in ONLYOFFICE: the download goes behind ⋮ too.
        if (!office)
          IconButton(
            tooltip: l.pcDownload,
            icon: const Icon(Icons.download),
            onPressed: () => pcSaveStored(context, repo, doc.path, doc.fileName),
          ),
        if (office || (!readOnly && (rights.edit || rights.ship || rights.receive)))
          MenuButton(key: ValueKey('doc-more-${doc.id}'), tooltip: l.mnMore, actions: [
          if (office)
            MenuAction(l.pcDownload, () => pcSaveStored(context, repo, doc.path, doc.fileName),
                icon: Icons.download, key: ValueKey('doc-download-${doc.id}')),
          if (!readOnly && (rights.edit || rights.ship || rights.receive))
            MenuAction(l.pcUploadVersion, () async {
              final f = await pcPickFile();
              if (f == null || !context.mounted) return;
              final v = await pcUploadVersion(context, repo, doc, f.$1, f.$2);
              if (v != null && context.mounted) {
                pcToast(context, l.pcDocKept(pcDocLabel(l, doc.kind), v));
                onChanged?.call();
              }
            }, icon: Icons.upload_file, key: ValueKey('doc-upload-${doc.id}')),
        ]),
      ]),
    );
  }
}

/// The steps of a piece of work as chips — done ones ticked, the first not
/// done marked as where one is now (今: …).
class PcStepChips extends StatelessWidget {
  const PcStepChips({super.key, required this.steps});

  final List<(String, bool)> steps;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = Theme.of(context).colorScheme;
    final now = steps.indexWhere((e) => !e.$2);
    return Wrap(spacing: 4, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
      if (now >= 0)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text(l.stepNow(steps[now].$1),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: s.primary, fontWeight: FontWeight.w700)),
        ),
      for (final (i, (label, done)) in steps.indexed) ...[
        if (i > 0) Icon(Icons.chevron_right, size: 18, color: s.onSurfaceVariant),
        Chip(
          visualDensity: VisualDensity.compact,
          avatar: CircleAvatar(
            radius: 10,
            backgroundColor: done ? s.primary : (i == now ? s.primaryContainer : s.surfaceContainerHighest),
            child: done
                ? Icon(Icons.check, size: 13, color: s.onPrimary)
                : Text('${i + 1}', style: TextStyle(fontSize: 11, color: i == now ? s.onPrimaryContainer : s.onSurfaceVariant)),
          ),
          label: Text(label, style: TextStyle(fontWeight: i == now ? FontWeight.w700 : FontWeight.w500)),
          side: BorderSide(color: i == now ? s.primary : s.outlineVariant),
        ),
      ],
    ]);
  }
}

/// 書類の編集（ONLYOFFICE）: that what is made here is edited in ONLYOFFICE
/// from here, and comes back as a new version — with whether the editor
/// (its address) answers now. Folded to its title and state on a phone.
class PcOfficePanel extends ConsumerWidget {
  const PcOfficePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final st = ref.watch(pcOfficeStatusProvider);
    final (StatusTone tone, IconData icon, String text) = st.when(
      loading: () => (StatusTone.neutral, Icons.hourglass_empty, l.ofcChecking),
      error: (e, _) => (StatusTone.warning, Icons.help_outline, l.ofcUnknown),
      data: (s) => !s.configured
          ? (StatusTone.warning, Icons.link_off, l.ofcNotConfigured)
          : s.ok
              ? (StatusTone.success, Icons.check_circle_outline, l.ofcConnected(Uri.tryParse(s.server ?? '')?.host ?? s.server ?? ''))
              : (StatusTone.danger, Icons.cloud_off, l.ofcUnreachable(Uri.tryParse(s.server ?? '')?.host ?? s.server ?? '')),
    );
    Widget step(int n, IconData i, String s) => Row(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(radius: 11, child: Text('$n', style: const TextStyle(fontSize: 12))),
          const SizedBox(width: 6),
          Icon(i, size: 18, color: t.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Flexible(child: Text(s)),
        ]);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Card(
      key: const ValueKey('office-panel'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: wide,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Wrap(spacing: 12, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(l.ofcPanelTitle, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          StatusPill(key: const ValueKey('office-status'), tone: tone, icon: icon, label: text, dense: true),
        ]),
        children: [
          Text(l.ofcPanelBody, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            step(1, Icons.note_add_outlined, l.ofcStep1),
            Icon(Icons.arrow_forward, size: 16, color: t.colorScheme.outline),
            step(2, Icons.edit_document, l.ofcStep2),
            Icon(Icons.arrow_forward, size: 16, color: t.colorScheme.outline),
            step(3, Icons.history, l.ofcStep3),
          ]),
        ],
      ),
    );
  }
}
