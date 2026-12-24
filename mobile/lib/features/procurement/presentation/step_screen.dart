import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/file_drop.dart';
import '../../../core/ui/menu_button.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'check_report.dart';
import 'delivery_plan.dart';
import 'lines_editor.dart';
import 'pc_file_read.dart';
import '../data/doc_name.dart';
import 'name_checks.dart';
import 'pc_ui.dart';
import 'reply_proposal.dart';

/// One step of a case recorded: the supplier's answer (有無 and 提供可能数),
/// our reply, the settled counts, or a delivery — with its day and time,
/// read from the document that came (Excel, PDF) or typed. Lines the file
/// names that the case lacks are added to it (marked).
class StepScreen extends ConsumerStatefulWidget {
  const StepScreen({super.key, required this.pcCase, required this.kind, this.start});

  /// A file handed over (書類を入れる), read as the screen opens.
  final (String, Uint8List)? start;

  final PcCase pcCase;
  final PcStepKind kind;

  @override
  ConsumerState<StepScreen> createState() => _StepScreenState();
}

class _StepScreenState extends ConsumerState<StepScreen> {
  late final List<PcEditRow> _rows = [for (final x in widget.pcCase.lines) PcEditRow(x)];
  final _note = TextEditingController();
  DateTime _at = DateTime.now();
  PcPicked? _file;
  bool _saving = false;

  /// 最終案: all the supplier can give taken (0284), its proposal shown.
  bool _proposed = false;

  /// Scrolls the rows of a long table (the card's chips go to a row).
  final _rowsCtl = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.start != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _read(dropped: widget.start);
      });
    }
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    _note.dispose();
    _rowsCtl.dispose();
    super.dispose();
  }

  /// What the step before said, to start from.
  int? _previous(PcLine x) => switch (widget.kind) {
        PcStepKind.answer => x.wished,
        PcStepKind.reply => x.availableQty ?? x.wished,
        PcStepKind.confirm => x.reply ?? x.availableQty ?? x.wished,
        PcStepKind.delivery => (x.confirmed ?? x.reply ?? x.availableQty ?? x.wished) == null
            ? null
            : ((x.confirmed ?? x.reply ?? x.availableQty ?? x.wished)! - (x.delivered ?? 0)).clamp(0, 1 << 30),
        _ => null,
      };

  void _fillFromPrevious() {
    setState(() {
      for (final r in _rows.where((r) => r.fixed)) {
        if (widget.kind == PcStepKind.answer && r.base.available == 'no') continue;
        final v = _previous(r.base);
        r.qty.text = v?.toString() ?? '';
        if (widget.kind == PcStepKind.answer && v != null) r.available = v > 0 ? 'yes' : 'no';
      }
    });
  }

  /// 最終案の提案: every count the supplier can give taken as it is; なし
  /// and 未回答 at 0.
  void _acceptAll() {
    final l = AppLocalizations.of(context);
    setState(() {
      for (final r in _rows.where((r) => r.fixed)) {
        r.qty.text = '${pcReplyLine(l, r.base).qty}';
      }
      _proposed = true;
    });
  }

  Future<void> _read({bool fromDocs = false, (String, Uint8List)? dropped}) async {
    // The case's own products go with the file: the AI matches each line to
    // one of them, so little is written and nothing looked up (0253).
    final open = widget.pcCase.lines;
    final got = dropped != null
        ? await pcReadBytes(context, ref, widget.kind, dropped.$1, dropped.$2, expect: open)
        : fromDocs
            ? await pcPickDocAndRead(context, ref, widget.kind, expect: open)
            : await pcPickAndRead(context, ref, widget.kind, expect: open);
    if (got == null || !mounted) return;
    var matched = 0, added = 0;
    setState(() {
      _file = got;
      for (final (i, x) in got.read.lines.indexed) {
        // A mail (③, 0293) gives the counts as the order's last word.
        final count = got.read.mail != null ? x.confirmed ?? x.countOf(widget.kind) : x.countOf(widget.kind);
        final no = got.read.matchOf(i);
        final byAi = no == null ? null : open.where((c) => c.lineNo == no).firstOrNull;
        final lineId = byAi?.id ?? pcMatch(widget.pcCase.lines, x)?.line.id;
        final row = lineId == null ? null : _rows.where((r) => r.base.id == lineId).firstOrNull;
        if (row != null) {
          matched++;
          row.read = x;
          if (count != null) row.qty.text = '$count';
          row.mailNote = got.read.mail == null ? null : x.note;
          // 有無: what the file said of none (キャンセル・欠品 …) kept; else from
          // the count against what was wished — none, a part (一部), all.
          if (widget.kind == PcStepKind.answer) {
            if (x.available == 'no') {
              row.available = 'no';
            } else if (count != null) {
              row.availableFromCount();
            } else {
              row.available = x.available ?? row.available;
            }
          }
        } else {
          added++;
          _rows.add(PcEditRow(x, count: count, available: x.available, fromFile: true, read: x)..rowNo = got.read.rowOf(i));
        }
      }
    });
    final l = AppLocalizations.of(context);
    final mail = got.read.mail;
    if (mail != null) {
      // The step happened when the mail was sent, and is named by it.
      setState(() {
        if (mail.date != null) _at = mail.date!;
        if (_note.text.trim().isEmpty) _note.text = l.pcMailNote(mail.subject ?? got.name);
      });
    }
    // Nothing is looked up on the web here (0279): the file is set against
    // the products ordered, by 品番 and JAN (発注との見比べ).
    pcToast(
        context,
        [
          l.pcReadMatched(matched, added),
          if (got.read.aiFailure != null) '(${got.read.aiFailure})',
        ].join(' '));
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final lines = [
      for (final r in _rows)
        if ((r.fixed && (r.count != null || (widget.kind == PcStepKind.answer && r.available != null))) || (!r.fixed && !r.isBlank))
          r.toLine(widget.kind),
    ];
    if (lines.isEmpty && widget.kind != PcStepKind.note) return pcToast(context, l.pcErrNoLines);
    setState(() => _saving = true);
    final repo = ref.read(procurementRepositoryProvider);
    final id = await pcRun(
        context,
        repo.recordStep(widget.pcCase.id, widget.kind, lines,
            at: _at, note: _note.text.trim().isEmpty ? null : _note.text.trim(), fileName: _file?.name));
    if (id != null && _file != null) {
      await repo.attachFile(widget.pcCase.id, id, _file!.name, _file!.bytes);
    }
    // What a person settled kept in the knowledge, for the next file (0272);
    // what the supplier asks, from its file (0275) — money: 発注・税務 only.
    if (id != null && ref.read(pcRightsProvider).edit) {
      await pcKeepFixes(repo, _rows);
      await pcKeepPrices(repo, _rows,
          supplierId: widget.pcCase.supplierId,
          supplierName: widget.pcCase.supplierName,
          source: widget.kind.name,
          caseId: widget.pcCase.id,
          fileName: _file?.name);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (id != null) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final total = _rows.fold<int>(0, (a, r) => a + (r.count ?? 0));
    final noLines = widget.kind == PcStepKind.note;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.pcCase.caseNo} · ${pcStepLabel(l, widget.kind)}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              key: const ValueKey('step-save'),
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check),
              label: Text(l.pcRecord),
            ),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PcSection(
          title: l.pcStepWhen,
          child: Wrap(spacing: 12, runSpacing: 12, children: [
            SizedBox(
              width: 220,
              child: InputDecorator(
                decoration: InputDecoration(labelText: l.pcHappenedAt, border: const OutlineInputBorder()),
                child: InkWell(
                  key: const ValueKey('step-at'),
                  onTap: () async {
                    final d = await pickDayTime(context, _at);
                    if (d != null) setState(() => _at = d);
                  },
                  child: Text(fmtAt(_at)),
                ),
              ),
            ),
            SizedBox(
              width: 480,
              child: TextField(
                key: const ValueKey('step-note'),
                controller: _note,
                decoration: InputDecoration(labelText: l.pcNote, border: const OutlineInputBorder()),
              ),
            ),
          ]),
        ),
        if (!noLines) ...[
          const SizedBox(height: 16),
          FileDropTarget(
            key: const ValueKey('step-drop'),
            onFile: (name, bytes) => _read(dropped: (name, bytes)),
            child: PcSection(
              title: '${l.pcLines} · ${pcCountLabel(l, widget.kind)} ${fmtQty(total)}',
              trailing: Wrap(spacing: 8, runSpacing: 8, children: [
                if (widget.kind == PcStepKind.reply)
                  FilledButton.tonalIcon(
                    key: const ValueKey('step-accept-all'),
                    onPressed: _acceptAll,
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: Text(l.rpAccept),
                  ),
                MenuButton(key: const ValueKey('step-read-menu'), label: l.mnReadFile, icon: Icons.upload_file, actions: [
                  MenuAction(l.mnFromPc, _read, icon: Icons.upload_file, key: const ValueKey('step-read')),
                  MenuAction(l.pcReadFromDocs, () => _read(fromDocs: true), icon: Icons.folder_open_outlined, key: const ValueKey('step-read-doc')),
                ]),
                OutlinedButton.icon(
                  key: const ValueKey('step-fill'),
                  onPressed: _fillFromPrevious,
                  icon: const Icon(Icons.content_copy_outlined),
                  label: Text(widget.kind == PcStepKind.delivery ? l.pcFillRemaining : l.pcFillPrevious),
                ),
                MenuButton(key: const ValueKey('step-more'), tooltip: l.mnMore, actions: [
                  MenuAction(l.pcAddRow, () => setState(() => _rows.add(PcEditRow(const PcLine()))), icon: Icons.add, key: const ValueKey('step-add-row')),
                ]),
              ]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(widget.kind == PcStepKind.delivery ? l.pcDeliveryHint : l.pcStepHint, style: Theme.of(context).textTheme.bodySmall),
                Text(l.dropHint, style: Theme.of(context).textTheme.bodySmall),
                if (widget.kind == PcStepKind.reply || widget.kind == PcStepKind.confirm) Text(l.pcMailHint, style: Theme.of(context).textTheme.bodySmall),
                if (_file != null) Text(l.pcFromFile(_file!.name), style: Theme.of(context).textTheme.bodySmall),
                if (_proposed) ...[const SizedBox(height: 8), PcReplyProposalCard(widget.pcCase), const SizedBox(height: 8)],
              // 納品予定と納品書の照合 (0285).
              if (widget.kind == PcStepKind.delivery) ...[
                const SizedBox(height: 8),
                PcDeliveryPlanCard(c: widget.pcCase, rows: _rows),
              ],
                // What the file's name says: another step's paper, another supplier,
                // an older version, another order's day — or the same case.
                if (_file != null)
                  PcNameNotes(parseDocName(_file!.name), pcStepNameNotes(l, parseDocName(_file!.name), widget.kind, widget.pcCase)),
                if (_file?.read.mail != null) ...[_MailCard(_file!.read.mail!, rows: _rows), const SizedBox(height: 8)],
                // 納品明細: the order each row is of, by its 注文日.
                if (_file != null && widget.kind == PcStepKind.delivery)
                  PcOrderDaysCard(
                      extras: [for (final r in _rows) r.base.extra],
                      orderDay: pcCaseOrderDay(widget.pcCase),
                      orderCode: pcCaseOrderCode(widget.pcCase)),
                const SizedBox(height: 8),
                if (_file != null) ...[
                  PcUnfinishedCard(
                      rows: _rows,
                      unread: _file!.read.unreadRows,
                      onShow: pcLinesLong(_rows.length) ? (i) => pcShowRow(_rowsCtl, i, _rows.length) : null),
                  // 読み取りと確認の結果 (0279): what was read and found, to show someone.
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const ValueKey('step-save-check'),
                      onPressed: () => pcSaveOrderCheck(l, _rows, widget.kind, fileName: _file!.name, caseNo: widget.pcCase.caseNo),
                      icon: const Icon(Icons.fact_check_outlined),
                      label: Text(l.ocButton),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // 発注との見比べ: the file's 品番 and JAN against the order's.
                  PcOrderCheckCard(rows: _rows, onShow: pcLinesLong(_rows.length) ? (i) => pcShowRow(_rowsCtl, i, _rows.length) : null),
                  const SizedBox(height: 8),
                ],
                PcLinesEditor(
                    rows: _rows,
                    kind: widget.kind,
                    rowsController: _rowsCtl,
                    onChanged: () => setState(() {}),
                    onRecheck: (r) => pcRecheckRow(context, ref.read(procurementRepositoryProvider), _rows, r)),
              ]),
            ),
          ),
        ],
      ]),
    );
  }
}

/// The mail read for the 正式発注: its words beside the counts taken from
/// them, the lines it changed, and what could not be set against any line.
class _MailCard extends StatelessWidget {
  const _MailCard(this.mail, {required this.rows});

  final PcMail mail;
  final List<PcEditRow> rows;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final changed = [
      for (final r in rows)
        if (r.mailNote != null) r
    ];
    return Card(
      key: const ValueKey('step-mail'),
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(mail.subject ?? '', style: t.textTheme.titleSmall),
          Text([if (mail.from != null) mail.from!, if (mail.date != null) fmtAt(mail.date!)].join(' · '), style: t.textTheme.bodySmall),
          const SizedBox(height: 8),
          SelectableText(mail.body ?? ''),
          const Divider(),
          if (mail.summary != null) Text(mail.summary!),
          Text(l.pcMailChanged(mail.changed), style: t.textTheme.bodySmall),
          for (final r in changed) Text('• ${r.code.text.isEmpty ? r.name.text : r.code.text}  ${r.mailNote}'),
          if (mail.unmatched.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l.pcMailUnmatched, style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.bold)),
            for (final u in mail.unmatched) Text('• $u', style: TextStyle(color: t.colorScheme.error)),
          ],
          if (mail.unreadAttachments.isNotEmpty)
            Text(l.pcMailAttachments(mail.unreadAttachments.join(', ')), style: TextStyle(color: t.colorScheme.error)),
        ]),
      ),
    );
  }
}
