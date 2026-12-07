import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

/// One row being edited: a line of the case ([base] with an id, its name
/// fixed) or a new one, typed in or read from a file.
class PcEditRow {
  PcEditRow(this.base, {int? count, String? available, this.fromFile = false, this.read})
      : jan = TextEditingController(text: base.janCode ?? ''),
        maker = TextEditingController(text: base.maker ?? ''),
        code = TextEditingController(text: base.productCode ?? ''),
        name = TextEditingController(text: base.name ?? ''),
        cls = TextEditingController(text: base.classCode ?? ''),
        qty = TextEditingController(text: count?.toString() ?? ''),
        available = available ?? base.available;

  final PcLine base;

  /// Came from the file just read (shown marked).
  final bool fromFile;
  final TextEditingController jan, maker, code, name, cls, qty;
  String? available;

  /// What the file said of this row (to check its 品番 against its JAN).
  PcLine? read;

  /// Something to look at before saving (a JAN that is not the 品番's).
  String? warning;

  bool get fixed => base.id != null;

  int? get count => int.tryParse(qty.text.replaceAll(RegExp(r'[,，\s]'), ''));

  String? _t(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  bool get isBlank =>
      !fixed && [jan, maker, code, name].every((c) => c.text.trim().isEmpty) && qty.text.trim().isEmpty;

  PcLine toLine(PcStepKind kind) {
    final l = PcLine(
      id: base.id,
      lineNo: base.lineNo,
      janCode: fixed ? base.janCode : _t(jan),
      maker: fixed ? base.maker : _t(maker),
      productCode: fixed ? base.productCode : _t(code),
      name: fixed ? base.name : _t(name),
      nameEn: base.nameEn ?? read?.nameEn,
      classCode: fixed ? base.classCode : _t(cls)?.toUpperCase(),
      wished: base.wished,
      available: base.available,
      availableQty: base.availableQty,
      reply: base.reply,
      confirmed: base.confirmed,
      delivered: base.delivered,
      unitPrice: base.unitPrice,
      note: base.note,
    ).withCount(kind, count);
    if (kind != PcStepKind.answer || available == null) return l;
    return PcLine(
      id: l.id, lineNo: l.lineNo, janCode: l.janCode, maker: l.maker, productCode: l.productCode, name: l.name,
      nameEn: l.nameEn, classCode: l.classCode, wished: l.wished, available: available, availableQty: available == 'no' ? 0 : l.availableQty,
      reply: l.reply, confirmed: l.confirmed, delivered: l.delivered, unitPrice: l.unitPrice, note: l.note,
    );
  }

  void dispose() {
    for (final c in [jan, maker, code, name, cls, qty]) {
      c.dispose();
    }
  }
}

/// The table of rows: who each is, what the steps before said, and the
/// count this step gives (with 有無 for an answer).
class PcLinesEditor extends StatefulWidget {
  const PcLinesEditor({super.key, required this.rows, required this.kind, required this.onChanged});

  final List<PcEditRow> rows;
  final PcStepKind kind;
  final VoidCallback onChanged;

  @override
  State<PcLinesEditor> createState() => _PcLinesEditorState();
}

class _PcLinesEditorState extends State<PcLinesEditor> {
  final _h = ScrollController();

  @override
  void dispose() {
    _h.dispose();
    super.dispose();
  }

  /// The counts of the steps before this one, shown for reference.
  List<(String, int? Function(PcLine))> _before(AppLocalizations l) => [
        if (widget.kind.index > PcStepKind.inquiry.index) (l.pcColWished, (x) => x.wished),
        if (widget.kind.index > PcStepKind.answer.index) (l.pcColAvailableQty, (x) => x.availableQty),
        if (widget.kind.index > PcStepKind.reply.index) (l.pcColReply, (x) => x.reply),
        if (widget.kind.index > PcStepKind.confirm.index) (l.pcColConfirmed, (x) => x.confirmed),
        if (widget.kind == PcStepKind.delivery) (l.pcColDeliveredSoFar, (x) => x.delivered),
      ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final before = _before(l);
    final answer = widget.kind == PcStepKind.answer;
    final head = t.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: t.colorScheme.onSurfaceVariant);
    Widget cell(double w, Widget c) => SizedBox(width: w, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: c));
    Widget field(TextEditingController c, {bool number = false, bool enabled = true, String? key}) => TextField(
          key: key == null ? null : ValueKey(key),
          controller: c,
          enabled: enabled,
          onChanged: (_) => widget.onChanged(),
          keyboardType: number ? TextInputType.number : null,
          inputFormatters: number ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))] : null,
          textAlign: number ? TextAlign.end : TextAlign.start,
          style: t.textTheme.bodyMedium,
          decoration: const InputDecoration(isDense: true, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
        );
    const wNo = 40.0, wJan = 150.0, wMaker = 110.0, wCode = 130.0, wName = 240.0, wCls = 90.0, wRef = 76.0,
        wAvail = 110.0, wQty = 96.0, wGap = 64.0, wDel = 44.0;
    final width = wNo + wJan + wMaker + wCode + wName + wCls + before.length * wRef + (answer ? wAvail : 0) + wQty +
        (widget.kind == PcStepKind.inquiry ? 0 : wGap) + wDel;
    final gapRef = switch (widget.kind) {
      PcStepKind.answer || PcStepKind.reply || PcStepKind.confirm => (PcLine x) => x.wished,
      PcStepKind.delivery => (PcLine x) => x.confirmed ?? x.reply ?? x.availableQty ?? x.wished,
      _ => (PcLine x) => null,
    };
    return Scrollbar(
      controller: _h,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _h,
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                cell(wNo, Text(l.pcColNo, style: head)),
                cell(wJan, Text(l.pcColJan, style: head)),
                cell(wMaker, Text(l.pcColMaker, style: head)),
                cell(wCode, Text(l.pcColProductCode, style: head)),
                cell(wName, Text(l.pcColName, style: head)),
                cell(wCls, Text(l.pcClassCode, style: head)),
                for (final (h, _) in before) cell(wRef, Text(h, style: head, textAlign: TextAlign.end)),
                if (answer) cell(wAvail, Text(l.pcColAvailable, style: head)),
                cell(wQty, Text(widget.kind == PcStepKind.delivery ? l.pcColDeliveredNow : pcCountLabel(l, widget.kind),
                    style: head?.copyWith(color: t.colorScheme.primary), textAlign: TextAlign.end)),
                if (widget.kind != PcStepKind.inquiry) cell(wGap, Text(l.pcColGap, style: head, textAlign: TextAlign.end)),
                cell(wDel, const SizedBox()),
              ]),
            ),
            const Divider(height: 1),
            for (final (i, r) in widget.rows.indexed)
              Container(
                key: ObjectKey(r),
                color: r.warning != null
                    ? t.colorScheme.errorContainer.withValues(alpha: 0.45)
                    : (r.fromFile && !r.fixed ? t.colorScheme.tertiaryContainer.withValues(alpha: 0.35) : null),
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  cell(wNo, Text(r.fixed ? '${r.base.lineNo}' : '+', style: t.textTheme.bodySmall)),
                  cell(
                    wJan,
                    r.warning == null
                        ? field(r.jan, enabled: !r.fixed)
                        : Row(children: [
                            Tooltip(
                              message: r.warning!,
                              child: Icon(Icons.warning_amber_rounded, size: 18, color: t.colorScheme.error,
                                  key: ValueKey('jan-warning-$i')),
                            ),
                            const SizedBox(width: 2),
                            Expanded(child: field(r.jan, enabled: !r.fixed)),
                          ]),
                  ),
                  cell(wMaker, field(r.maker, enabled: !r.fixed)),
                  cell(wCode, field(r.code, enabled: !r.fixed)),
                  cell(wName, r.fixed ? Text(r.base.label, maxLines: 2, overflow: TextOverflow.ellipsis) : field(r.name)),
                  cell(wCls, field(r.cls, enabled: !r.fixed)),
                  for (final (_, f) in before) cell(wRef, Text(fmtQty(f(r.base)), textAlign: TextAlign.end)),
                  if (answer)
                    cell(
                      wAvail,
                      DropdownButton<String?>(
                        isDense: true,
                        isExpanded: true,
                        value: r.available,
                        items: [
                          const DropdownMenuItem(value: null, child: Text('—')),
                          for (final a in const ['yes', 'partial', 'no'])
                            DropdownMenuItem(value: a, child: Text(pcAvailableLabel(l, a))),
                        ],
                        onChanged: (v) {
                          setState(() => r.available = v);
                          widget.onChanged();
                        },
                      ),
                    ),
                  cell(wQty, field(r.qty, number: true, key: 'pc-qty-$i')),
                  if (widget.kind != PcStepKind.inquiry)
                    cell(
                      wGap,
                      Align(
                        alignment: Alignment.centerRight,
                        child: GapText(r.count == null || gapRef(r.base) == null
                            ? null
                            : (widget.kind == PcStepKind.delivery ? (r.base.delivered ?? 0) + r.count! : r.count!) -
                                gapRef(r.base)!),
                      ),
                    ),
                  cell(
                    wDel,
                    r.fixed
                        ? const SizedBox()
                        : IconButton(
                            tooltip: l.pcRemoveRow,
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              final gone = widget.rows.removeAt(i);
                              setState(() {});
                              widget.onChanged();
                              WidgetsBinding.instance.addPostFrameCallback((_) => gone.dispose());
                            },
                          ),
                  ),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}
