import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/procurement.dart';
import 'line_others.dart';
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

  /// More rows of the file added to this one (the same product again).
  List<PcLine> more = const [];

  /// その他の項目 of the row, and of those added to it (0329).
  Map<String, String> get others {
    final out = {...?read?.others};
    for (final x in more) {
      for (final e in x.others.entries) {
        final v = out[e.key];
        out[e.key] = v == null || v == e.value ? e.value : '$v / ${e.value}';
      }
    }
    return out;
  }

  /// What a mail said of this row, kept in its note.
  String? mailNote;

  /// Something to look at before saving (a JAN that is not the 品番's).
  String? warning;

  /// What was found for its 品番 (0238): the JAN and where from, or why none.
  PcFoundJan? found;

  /// What was found for its JAN (0257): the 品番 it belongs to, or why none.
  PcFoundCode? foundCode;

  /// The sheet row it came from, as Excel numbers it (0257).
  int? rowNo;

  /// Whether the JAN and the 品番 have been checked (so a row neither
  /// confirms is marked).
  bool checked = false;

  /// How a person settled it after the check (0272): kept with the line to
  /// the end of the case, and shown as 手動.
  PcLineFix? fix;

  /// What it was before a person settled it, to put back ([undoFix]).
  ({String jan, String code, String name, String maker, PcFoundJan? found, PcFoundCode? foundCode})? _before;

  /// Shown right by what was found: the JAN its 品番 has, or the 品番 its
  /// JAN belongs to — or settled by a person.
  bool get confirmed =>
      fix != null ||
      (found?.jan != null && !janMismatch) ||
      (foundCode?.confirms ?? false) ||
      // The 品番 filled in from what its JAN belongs to (0274).
      (filled['code'] != null && foundCode?.code != null && foundCode!.code == _t(code)) ||
      (fixed && base.janCode != null);

  void _settle(PcFixKind kind) {
    _before ??= (jan: jan.text, code: code.text, name: name.text, maker: maker.text, found: found, foundCode: foundCode);
    fix = PcLineFix(kind,
        fileJan: fix?.fileJan ?? read?.janCode ?? _t(jan),
        fileCode: fix?.fileCode ?? read?.productCode ?? _t(code),
        fileName: fix?.fileName ?? read?.name ?? _t(name),
        at: DateTime.now());
    warning = null;
  }

  /// 品番を優先: the JAN found for its 品番 taken in place of the one read,
  /// with the name (and maker, where none) found with it; what was found
  /// from the JAN read no longer applies.
  void preferCode() {
    final f = found;
    if (f?.jan == null) return;
    _settle(PcFixKind.code);
    jan.text = f!.jan!;
    if ((f.name ?? '').trim().isNotEmpty) name.text = f.name!.trim();
    if (maker.text.trim().isEmpty && (f.maker ?? '').trim().isNotEmpty) maker.text = f.maker!.trim();
    filled.remove('jan');
    foundCode = null;
  }

  /// JANを優先: the 品番 found for its JAN taken in place of the one read,
  /// with its name and maker; what was found for the old 品番 no longer
  /// applies (look it up again for the new one: [pcRecheckRow]).
  void preferJan() {
    final c = foundCode;
    if (c?.code == null) return;
    _settle(PcFixKind.jan);
    code.text = c!.code!;
    if ((c.name ?? '').trim().isNotEmpty) name.text = c.name!.trim();
    if ((c.maker ?? '').trim().isNotEmpty) maker.text = c.maker!.trim();
    found = null;
  }

  /// What is in the row now taken as right (typed by hand).
  void confirmManual() => _settle(PcFixKind.manual);

  /// Back to what it was before a person settled it.
  void undoFix() {
    final b = _before;
    if (b == null) return;
    jan.text = b.jan;
    code.text = b.code;
    name.text = b.name;
    maker.text = b.maker;
    found = b.found;
    foundCode = b.foundCode;
    fix = null;
    _before = null;
  }

  /// Checked, and neither its 品番 nor its JAN could show it right: to look
  /// at by hand.
  bool get unconfirmed => checked && !isBlank && !confirmed;

  /// What judging the file's own values found (中身の判定, 0279), while the
  /// row still says what the file said (typing the right JAN or 品番 lets
  /// it go).
  List<String> get contentNotes {
    final r = read;
    if (r == null || r.contentNotes.isEmpty || fixed) return const [];
    String n(String? v) => (v ?? '').trim().toUpperCase();
    return n(jan.text) == n(r.janCode) && n(code.text) == n(r.productCode) ? r.contentNotes : const [];
  }

  /// 発注との見比べ (a supplier's answer and the steps after): the file's 品番
  /// and JAN set against those of the product ordered it was matched to.
  bool get codeDiffersFromOrder {
    String k(String? v) => (v ?? '').toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final f = k(read?.productCode), o = k(base.productCode);
    return fixed && f.isNotEmpty && o.isNotEmpty && f != o;
  }

  bool get janDiffersFromOrder {
    String d(String? v) => (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    final f = d(read?.janCode), o = d(base.janCode);
    return fixed && f.isNotEmpty && o.isNotEmpty && f != o;
  }

  bool get differsFromOrder => codeDiffersFromOrder || janDiffersFromOrder;

  /// 有無 from the count against what was wished (0279): none, a part (一部),
  /// or all of it.
  void availableFromCount() {
    final c = count;
    if (c == null) return;
    final w = base.wished;
    available = c <= 0 ? 'no' : (w != null && c < w ? 'partial' : 'yes');
  }

  /// Still to be looked at by a person: not shown right, its JAN not its
  /// 品番's, or the file's own values wrong — and not settled by one (0276).
  bool get needsCheck => !fixed && fix == null && !isBlank && (unconfirmed || warning != null || contentNotes.isNotEmpty);

  /// The row as the new-order table keeps it (一時保存, 0276).
  Map<String, dynamic> toWip() => {
        'read': read?.toWipJson(),
        'base': base.toWipJson(),
        'jan': jan.text, 'maker': maker.text, 'code': code.text, 'name': name.text, 'cls': cls.text, 'qty': qty.text,
        'available': available,
        'from_file': fromFile,
        'row_no': rowNo,
        'checked': checked,
        'filled': filled,
        if (fix != null) 'fix': fix!.toJson(),
        if (found != null) 'found': found!.toJson(),
        if (foundCode != null) 'found_code': foundCode!.toJson(),
      };

  /// A row brought back from the new-order table kept (一時保存, 0276).
  static PcEditRow fromWip(Map<String, dynamic> j) {
    Map<String, dynamic>? m(Object? v) => v is Map ? v.cast<String, dynamic>() : null;
    final read = m(j['read']) == null ? null : PcLine.fromJson(m(j['read'])!);
    final r = PcEditRow(PcLine.fromJson(m(j['base']) ?? const {}), available: j['available'] as String?, fromFile: j['from_file'] == true, read: read);
    for (final (c, k) in [(r.jan, 'jan'), (r.maker, 'maker'), (r.code, 'code'), (r.name, 'name'), (r.cls, 'cls'), (r.qty, 'qty')]) {
      c.text = '${j[k] ?? ''}';
    }
    r.rowNo = (j['row_no'] as num?)?.toInt();
    r.checked = j['checked'] == true;
    for (final e in (m(j['filled']) ?? const {}).entries) {
      r.filled[e.key] = '${e.value}';
    }
    r.fix = PcLineFix.fromJson(j['fix']);
    if (m(j['found']) != null) r.found = PcFoundJan.fromJson(m(j['found'])!);
    if (m(j['found_code']) != null) r.foundCode = PcFoundCode.fromJson(m(j['found_code'])!);
    return r;
  }

  /// Fields filled in here, not given (jan / maker / name → where from).
  final Map<String, String> filled = {};

  /// The JAN shown for it: typed (a new row) or the case's.
  String? get janNow => fixed ? base.janCode : _t(jan);

  /// The JAN it has and the one its 品番 has differ.
  bool get janMismatch => found?.jan != null && janNow != null && janNow != found!.jan;

  bool get fixed => base.id != null;

  int? get count => int.tryParse(qty.text.replaceAll(RegExp(r'[,，\s]'), ''));

  String? _t(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  /// A row from the file that a person changed (or one they added): what
  /// the reading got wrong or left out (harness², 0252).
  bool get corrected {
    final r = read;
    if (r == null) return !fixed && !isBlank;
    String? n(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    return (n(jan.text) != n(r.janCode) && filled['jan'] == null) ||
        (n(code.text) != n(r.productCode) && filled['code'] == null) ||
        (n(maker.text) != n(r.maker) && filled['maker'] == null) ||
        (n(name.text) != n(r.name) && filled['name'] == null) ||
        count != r.wished;
  }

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
      janFound: found?.jan,
      janFoundSource: found?.jan == null ? null : found?.source,
      janFoundUrl: found?.jan == null ? null : found?.url,
      codeFound: foundCode?.code,
      codeFoundSource: foundCode?.code == null ? null : foundCode?.source,
      codeFoundUrl: foundCode?.code == null ? null : foundCode?.url,
      // A wish keeps all its file said on the line; a step after, with the
      // step (0329).
      extra: {...base.extra, ...?(kind == PcStepKind.inquiry ? read?.paperOthers : read?.extra)},
      fileExtra: kind == PcStepKind.inquiry ? const {} : others,
      fix: fix ?? base.fix,
      // Saved before a person put it right: 未処理 (0276), shown red on the order.
      checkState: needsCheck ? 'unconfirmed' : base.checkState,
      classCode: fixed ? base.classCode : _t(cls)?.toUpperCase(),
      wished: base.wished,
      available: base.available,
      availableQty: base.availableQty,
      reply: base.reply,
      confirmed: base.confirmed,
      delivered: base.delivered,
      unitPrice: base.unitPrice,
      note: mailNote == null || (base.note?.contains(mailNote!) ?? false)
          ? base.note
          : [if (base.note != null) base.note!, mailNote!].join(' / '),
    ).withCount(kind, count);
    if (kind != PcStepKind.answer || available == null) return l;
    return PcLine(
      id: l.id, lineNo: l.lineNo, janCode: l.janCode, maker: l.maker, productCode: l.productCode, name: l.name,
      nameEn: l.nameEn, janFound: l.janFound, janFoundSource: l.janFoundSource, janFoundUrl: l.janFoundUrl,
      codeFound: l.codeFound, codeFoundSource: l.codeFoundSource, codeFoundUrl: l.codeFoundUrl, extra: l.extra, fileExtra: l.fileExtra, fix: l.fix, classCode: l.classCode, wished: l.wished, available: available, availableQty: available == 'no' ? 0 : l.availableQty,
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
  const PcLinesEditor(
      {super.key, required this.rows, required this.kind, required this.onChanged, this.onRecheck, this.lazy = false, this.rowsController});

  /// Scrolls the rows of a long table (to bring one into view: [pcShowRow]).
  final ScrollController? rowsController;

  /// Fills the height it is given and builds only the rows in sight (a long
  /// table on a screen of its own).
  final bool lazy;

  final List<PcEditRow> rows;
  final PcStepKind kind;
  final VoidCallback onChanged;

  /// One row asked of the AI again (0272); the menu offers it when given.
  final Future<void> Function(PcEditRow row)? onRecheck;

  @override
  State<PcLinesEditor> createState() => _PcLinesEditorState();
}

/// How a line has moved from what was wished, by the steps before [kind]
/// (0284): not ordered (nothing offered, nothing in the final, 正式発注 0 —
/// drawn through), fewer (↘ red), more or added (↗ blue), or as wished.
enum PcTrend { same, notOrdered, down, up }

PcTrend pcLineTrend(PcLine x, PcStepKind kind) {
  final decided = switch (kind) {
    PcStepKind.reply => x.available == 'no' ? 0 : x.availableQty,
    PcStepKind.confirm => x.reply ?? (x.available == 'no' ? 0 : x.availableQty),
    PcStepKind.invoice || PcStepKind.delivery || PcStepKind.shipment =>
      x.confirmed ?? x.reply ?? (x.available == 'no' ? 0 : x.availableQty),
    _ => null,
  };
  if (decided == null) return PcTrend.same;
  final wished = x.wished ?? 0;
  if (decided <= 0) return wished > 0 || kind.index >= PcStepKind.confirm.index ? PcTrend.notOrdered : PcTrend.same;
  if (decided < wished) return PcTrend.down;
  if (decided > wished) return PcTrend.up;
  return PcTrend.same;
}

const pcUpColor = Color(0xFF1E88E5);

/// How the count this step gives stands against the step before it (0306):
/// more (↗ blue), fewer (↘ red), none of it — 0 or ない (欠品, red), the
/// file said nothing of it (回答なし, amber), the same, or nothing to say.
enum PcVsBefore { none, same, up, down, zero, unanswered }

/// What the step before [kind] said of a line: what was wished (返信), what
/// the supplier could give (最終案), what was replied (正式発注), the order
/// (請求・出庫), what is left to deliver (納品).
int? pcBeforeCount(PcLine x, PcStepKind kind) {
  int? offered() => x.available == 'no' ? 0 : (x.availableQty ?? x.wished);
  return switch (kind) {
    PcStepKind.answer => x.wished,
    PcStepKind.reply => offered(),
    PcStepKind.confirm => x.reply ?? offered(),
    PcStepKind.invoice || PcStepKind.shipment => x.confirmed ?? x.reply ?? offered(),
    PcStepKind.delivery => (() {
        final o = x.confirmed ?? x.reply ?? offered();
        return o == null ? null : (o - (x.delivered ?? 0)).clamp(0, o);
      })(),
    _ => null,
  };
}

/// [count] (this step's, from the file or typed) against [before].
/// [available] (返信's 有無) and [answered] (any row was given a count) say
/// whether nothing written is 回答なし.
PcVsBefore pcVsBefore(PcStepKind kind, {int? before, int? count, String? available, bool answered = true}) {
  if (kind == PcStepKind.inquiry || !answered) return PcVsBefore.none;
  final now = kind == PcStepKind.answer && available == 'no' ? 0 : count;
  final b = before ?? 0;
  if (now == null) {
    final asks = kind == PcStepKind.answer || kind == PcStepKind.reply || kind == PcStepKind.confirm;
    return asks && b > 0 && available == null ? PcVsBefore.unanswered : PcVsBefore.none;
  }
  if (now <= 0) return b > 0 ? PcVsBefore.zero : PcVsBefore.none;
  if (before == null) return PcVsBefore.up;
  if (now > b) return PcVsBefore.up;
  if (now < b) return PcVsBefore.down;
  return PcVsBefore.same;
}

/// The mark of [v]: its icon, colour and what it says.
(IconData, Color, String)? pcVsMark(BuildContext context, PcVsBefore v, int? before, int? now) {
  final l = AppLocalizations.of(context);
  final t = Theme.of(context);
  final b = before == null ? '—' : '$before', n = now == null ? '—' : '$now';
  return switch (v) {
    PcVsBefore.up => (Icons.trending_up, pcUpColor, l.vsUpTip(b, n)),
    PcVsBefore.down => (Icons.trending_down, t.colorScheme.error, l.vsDownTip(b, n)),
    PcVsBefore.zero => (Icons.remove_shopping_cart_outlined, t.colorScheme.error, l.vsZeroTip(b)),
    PcVsBefore.unanswered => (Icons.help_outline, Colors.amber.shade800, l.vsNoneTip(b)),
    _ => null,
  };
}

/// How many rows against the step before have each mark, each a chip that
/// goes to the next of them (0306).
class PcVsLegend extends StatelessWidget {
  const PcVsLegend({super.key, required this.marks, this.onGo});

  final List<PcVsBefore> marks;
  final void Function(String mark)? onGo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final n = {for (final k in PcVsBefore.values) k: marks.where((x) => x == k).length};
    final shown = [PcVsBefore.up, PcVsBefore.down, PcVsBefore.zero, PcVsBefore.unanswered].where((k) => n[k]! > 0).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    final s = t.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700);
    return Padding(
      key: const ValueKey('vs-legend'),
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(l.vsTitle, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        for (final k in shown)
          Builder(builder: (context) {
            final (icon, color, _) = pcVsMark(context, k, null, null)!;
            final text = switch (k) {
              PcVsBefore.up => l.vsUp('${n[k]}'),
              PcVsBefore.down => l.vsDown('${n[k]}'),
              PcVsBefore.zero => l.vsZero('${n[k]}'),
              _ => l.vsNone('${n[k]}'),
            };
            return ActionChip(
              key: ValueKey('mark-vs-${k.name}'),
              avatar: Icon(icon, size: 18, color: color),
              label: Text(text, style: s?.copyWith(color: color)),
              side: BorderSide(color: color.withValues(alpha: 0.6)),
              backgroundColor: color.withValues(alpha: 0.08),
              visualDensity: VisualDensity.compact,
              tooltip: l.trGoNext,
              onPressed: onGo == null ? null : () => onGo!('vs-${k.name}'),
            );
          }),
      ]),
    );
  }
}

/// Two lines through a row not ordered.
class _StrikePainter extends CustomPainter {
  const _StrikePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    final y = size.height / 2;
    canvas.drawLine(Offset(0, y - 2), Offset(size.width, y - 2), p);
    canvas.drawLine(Offset(0, y + 2), Offset(size.width, y + 2), p);
  }

  @override
  bool shouldRepaint(_StrikePainter old) => old.color != color;
}

/// What the marks on the rows mean, when any row has one: each a chip with
/// how many rows, which goes to the next of them when pressed (0288).
/// [unanswered]: rows the supplier did not answer (未回答).
class PcTrendLegend extends StatelessWidget {
  const PcTrendLegend({super.key, required this.trends, this.unanswered = const [], this.onGo});

  final List<PcTrend> trends;
  final List<bool> unanswered;

  /// Goes to the next row with that mark ('unanswered' or a [PcTrend] name).
  final void Function(String mark)? onGo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = t.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700);
    final n = {for (final k in PcTrend.values) k: trends.where((x) => x == k).length};
    final nUn = unanswered.where((x) => x).length;
    if (nUn == 0 && n[PcTrend.notOrdered] == 0 && n[PcTrend.down] == 0 && n[PcTrend.up] == 0) return const SizedBox.shrink();
    Widget chip(String mark, Widget icon, String text, Color color) => ActionChip(
          key: ValueKey('mark-$mark'),
          avatar: icon,
          label: Text(text, style: s?.copyWith(color: color)),
          side: BorderSide(color: color.withValues(alpha: 0.6)),
          backgroundColor: color.withValues(alpha: 0.08),
          visualDensity: VisualDensity.compact,
          tooltip: l.trGoNext,
          onPressed: onGo == null ? null : () => onGo!(mark),
        );
    final amber = Colors.amber.shade800;
    return Padding(
      key: const ValueKey('trend-legend'),
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
        if (nUn > 0) chip('unanswered', Icon(Icons.help_outline, size: 18, color: amber), l.trUnanswered(nUn), amber),
        if (n[PcTrend.notOrdered]! > 0)
          chip(
              PcTrend.notOrdered.name,
              Icon(Icons.block, size: 18, color: t.colorScheme.error),
              l.trNotOrdered(n[PcTrend.notOrdered]!),
              t.colorScheme.error),
        if (n[PcTrend.down]! > 0)
          chip(PcTrend.down.name, Icon(Icons.trending_down, size: 18, color: t.colorScheme.error), l.trDown(n[PcTrend.down]!),
              t.colorScheme.error),
        if (n[PcTrend.up]! > 0)
          chip(PcTrend.up.name, const Icon(Icons.trending_up, size: 18, color: pcUpColor), l.trUp(n[PcTrend.up]!), pcUpColor),
      ]),
    );
  }
}

/// From this many rows a table in a page builds only the rows in sight.
const _lazyFrom = 30;

/// Whether a table of [n] rows in a page scrolls in a box of its own.
bool pcLinesLong(int n) => n > _lazyFrom;

/// Row [i] of a long table brought into view through its [c].
void pcShowRow(ScrollController c, int i, int count) {
  if (!c.hasClients || count == 0) return;
  final p = c.position;
  final each = (p.maxScrollExtent + p.viewportDimension) / count;
  c.animateTo((each * i - each).clamp(0.0, p.maxScrollExtent), duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
}

class _PcLinesEditorState extends State<PcLinesEditor> {
  final _h = ScrollController();

  /// Each row's place, to bring it into view from the marks above (0288).
  final _rowKeys = Expando<GlobalKey>();

  /// The row last gone to, by mark: the next press goes on from it.
  final _went = <String, int>{};
  late final ScrollController _v = widget.rowsController ?? ScrollController();

  @override
  void dispose() {
    _h.dispose();
    if (widget.rowsController == null) _v.dispose();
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
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _table(context, box.maxWidth));

  Widget _table(BuildContext context, double room) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final before = _before(l);
    final answer = widget.kind == PcStepKind.answer;
    final head = t.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: t.colorScheme.onSurfaceVariant);
    Widget cell(double w, Widget c) => SizedBox(width: w, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: c));
    Widget field(TextEditingController c,
        {bool number = false, bool enabled = true, String? key, String? filledBy, PcLineFix? fix, VoidCallback? onEdit}) {
      final box = TextField(
        key: key == null ? null : ValueKey(key),
        controller: c,
        enabled: enabled,
        onChanged: (_) {
          onEdit?.call();
          widget.onChanged();
        },
        keyboardType: number ? TextInputType.number : null,
        inputFormatters: number ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))] : null,
        textAlign: number ? TextAlign.end : TextAlign.start,
        style: t.textTheme.bodyMedium,
        decoration: InputDecoration(
          isDense: true,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          // Filled in here (補充): yellow, as in the completed file; settled
          // by a person (手動, 0272): blue.
          filled: filledBy != null || fix != null,
          fillColor: fix != null ? pcFixColor.withValues(alpha: 0.16) : (filledBy != null ? const Color(0x55FFD54F) : null),
        ),
      );
      if (fix != null) return Tooltip(message: pcFixText(l, fix), child: box);
      return filledBy == null ? box : Tooltip(message: l.filledFrom(filledBy), child: box);
    }

    /// この行を直す (0272): 品番を優先, JAN を優先, as it is now, the AI again,
    /// or back to what was read.
    Widget fixMenu(int i, PcEditRow r) {
      final f = r.found?.jan, c = r.foundCode?.code;
      return PopupMenuButton<String>(
        key: ValueKey('row-fix-$i'),
        tooltip: l.fixMenu,
        icon: Icon(Icons.build_circle_outlined, size: 20, color: r.unconfirmed || r.warning != null ? t.colorScheme.error : null),
        padding: EdgeInsets.zero,
        onSelected: (v) async {
          switch (v) {
            case 'code':
              setState(r.preferCode);
            case 'jan':
              setState(r.preferJan);
              // The new 品番's JAN, name, weight and size looked up.
              if (widget.onRecheck != null) await widget.onRecheck!(r);
            case 'manual':
              setState(r.confirmManual);
            case 'ai':
              await widget.onRecheck?.call(r);
            case 'undo':
              setState(r.undoFix);
          }
          if (mounted) setState(() {});
          widget.onChanged();
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            key: ValueKey('fix-code-$i'),
            value: 'code',
            enabled: f != null && f != r.jan.text.trim(),
            child: Text(f == null ? l.fixPreferCodeOff : l.fixPreferCode(f)),
          ),
          PopupMenuItem(
            key: ValueKey('fix-jan-$i'),
            value: 'jan',
            enabled: c != null && c != r.code.text.trim(),
            child: Text(c == null ? l.fixPreferJanOff : l.fixPreferJan(c)),
          ),
          PopupMenuItem(key: ValueKey('fix-manual-$i'), value: 'manual', enabled: !r.isBlank, child: Text(l.fixManual)),
          if (widget.onRecheck != null)
            PopupMenuItem(key: ValueKey('fix-ai-$i'), value: 'ai', child: Text(l.fixRecheck)),
          if (r.fix != null) PopupMenuItem(key: ValueKey('fix-undo-$i'), value: 'undo', child: Text(l.fixUndo)),
        ],
      );
    }
    // No wider than what the rows hold: 見つからず needs little, a JAN that
    // is not the row's needs its button too.
    final wFound = widget.rows.any((r) => r.found?.jan != null && (r.janMismatch || r.janNow == null))
        ? 190.0
        : (widget.rows.any((r) => r.found?.jan != null) ? 152.0 : 100.0);
    final wCodeFound = widget.rows.any((r) => r.foundCode?.code != null) ? 160.0 : 100.0;
    final wFix = widget.rows.any((r) => r.fix != null) ? 116.0 : 60.0;
    // Room for the mark of a row's other columns (0329) when a file gave any.
    final wNo = widget.rows.any((r) => r.others.isNotEmpty) ? 78.0 : 56.0;
    const wJan = 150.0, wMaker = 110.0, wCode = 130.0, wCls = 90.0, wRef = 76.0,
        wAvail = 110.0, wQty = 96.0, wGap = 112.0, wDel = 44.0;
    // Columns with nothing in any row take no room (all the rows are the
    // order's, and nothing was looked up): the count typed stays in sight.
    final added = widget.rows.any((r) => !r.fixed);
    // A delivery is set against the order, not against the JAN of the web:
    // the two JAN／品番 found columns are never shown there.
    final lookup = widget.kind != PcStepKind.delivery;
    final showFound = lookup && widget.rows.any((r) => r.found != null);
    final showCodeFound = lookup && widget.rows.any((r) => r.foundCode != null);
    final showMaker = added || widget.rows.any((r) => r.maker.text.trim().isNotEmpty);
    final showCls = added || widget.rows.any((r) => r.cls.text.trim().isNotEmpty);
    final others = wNo + (added ? wFix : 0) + wJan + (showFound ? wFound : 0) + (showMaker ? wMaker : 0) + wCode +
        (showCodeFound ? wCodeFound : 0) + (showCls ? wCls : 0) + before.length * wRef + (answer ? wAvail : 0);
    // The counts' own columns, and the room of the scroll bar at the right.
    final right = wQty + (widget.kind == PcStepKind.inquiry ? 0 : wGap) + (added ? wDel : 0) + 14;
    // A narrow window: the name gives way first, so the counts stay in sight.
    final wName = (room - others - right).clamp(150.0, 240.0);
    final left = others + wName;
    final width = left + right;
    final gapRef = switch (widget.kind) {
      PcStepKind.answer || PcStepKind.reply || PcStepKind.confirm => (PcLine x) => x.wished,
      PcStepKind.delivery => (PcLine x) => x.confirmed ?? x.reply ?? x.availableQty ?? x.wished,
      _ => (PcLine x) => null,
    };
    // 0 in the count (最終案・正式発注 0): not ordered, whatever came before
    // (0288). 未回答: the supplier said nothing of a row that was asked for.
    final judged = widget.kind != PcStepKind.inquiry && widget.kind != PcStepKind.answer && widget.kind != PcStepKind.delivery;
    bool zero(PcEditRow r) => judged && r.fixed && r.count == 0 && (r.base.wished ?? 0) > 0;
    bool unanswered(PcEditRow r) =>
        (widget.kind == PcStepKind.reply || widget.kind == PcStepKind.confirm) &&
        r.fixed &&
        r.base.available == null &&
        r.base.availableQty == null &&
        (r.base.wished ?? 0) > 0;
    PcTrend trendOf(PcEditRow r) => zero(r) ? PcTrend.notOrdered : (r.fixed ? pcLineTrend(r.base, widget.kind) : PcTrend.same);
    // This step's count against the step before (0306), once any row has
    // one (a file read, or typed).
    final answered = widget.rows.any((r) => r.count != null || (answer && r.available != null));
    int? beforeOf(PcEditRow r) => r.fixed ? pcBeforeCount(r.base, widget.kind) : null;
    PcVsBefore vsOf(PcEditRow r) => r.isBlank
        ? PcVsBefore.none
        : pcVsBefore(widget.kind, before: beforeOf(r), count: r.count, available: answer ? r.available : null, answered: answered);
    final amber = Colors.amber.shade800;
    Widget rowBody(int i, PcEditRow r, PcTrend trend) => Container(
      key: ObjectKey(r),
      // Neither its 品番 nor its JAN could show it right: a red frame.
      decoration: BoxDecoration(
        color: r.warning != null || r.unconfirmed || (r.fix == null && r.contentNotes.isNotEmpty) || r.differsFromOrder
            ? t.colorScheme.errorContainer.withValues(alpha: 0.45)
            : (r.fromFile && !r.fixed
                ? t.colorScheme.tertiaryContainer.withValues(alpha: 0.35)
                : switch (trend) {
                    PcTrend.down => t.colorScheme.error.withValues(alpha: 0.07),
                    PcTrend.up => pcUpColor.withValues(alpha: 0.08),
                    _ => unanswered(r) ? Colors.amber.withValues(alpha: 0.10) : null,
                  }),
      ),
      // Drawn over the row, so it takes no room from it.
      // Always there (only its colour changes), so typing that turns
      // the frame on or off keeps the field and its focus.
      foregroundDecoration:
          BoxDecoration(
              border: Border.all(
                  color: r.unconfirmed || (r.fix == null && r.contentNotes.isNotEmpty) || r.differsFromOrder
                      ? t.colorScheme.error
                      : Colors.transparent,
                  width: 2)),
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        cell(
          wNo,
          Tooltip(
            message: [
              if (r.rowNo != null) l.pcExcelRow(r.rowNo!),
              ...r.contentNotes,
              if (r.codeDiffersFromOrder) l.ocRowCode(r.base.productCode ?? '', r.read?.productCode ?? ''),
              if (r.janDiffersFromOrder) l.ocRowJan(r.base.janCode ?? '', r.read?.janCode ?? ''),
            ].join('\n'),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(r.fixed ? '${r.base.lineNo}' : (r.rowNo == null ? '+' : '${r.rowNo}'),
                  key: ValueKey('row-no-$i'),
                  style: t.textTheme.bodySmall?.copyWith(
                      color: r.unconfirmed ? t.colorScheme.error : null, fontWeight: r.unconfirmed ? FontWeight.w700 : null)),
              if (trend == PcTrend.down)
                Icon(Icons.trending_down, size: 16, color: t.colorScheme.error, key: ValueKey('row-down-$i')),
              if (trend == PcTrend.up) Icon(Icons.trending_up, size: 16, color: pcUpColor, key: ValueKey('row-up-$i')),
              if (trend == PcTrend.notOrdered)
                Icon(Icons.block, size: 15, color: t.colorScheme.error, key: ValueKey('row-zero-$i')),
              if (unanswered(r) && trend != PcTrend.notOrdered)
                Icon(Icons.help_outline, size: 15, color: amber, key: ValueKey('row-unanswered-$i')),
              if (r.read != null)
                PcOthersMark(
                  key: ValueKey('row-others-$i'),
                  all: [(kind: widget.kind, at: null, who: null, values: r.others)],
                  title: r.read!.label,
                ),
            ]),
          ),
        ),
        if (added) cell(
          wFix,
          r.fixed
              ? const SizedBox()
              : Row(children: [
                  fixMenu(i, r),
                  if (r.fix != null) PcFixMark(r.fix!, key: ValueKey('fix-mark-$i')),
                ]),
        ),
        cell(
          wJan,
          r.warning == null
              ? field(r.jan, enabled: !r.fixed, filledBy: r.filled['jan'], key: 'pc-jan-$i', fix: r.fix)
              : Row(children: [
                  Tooltip(
                    message: r.warning!,
                    child: Icon(Icons.warning_amber_rounded, size: 18, color: t.colorScheme.error,
                        key: ValueKey('jan-warning-$i')),
                  ),
                  const SizedBox(width: 2),
                  Expanded(child: field(r.jan, enabled: !r.fixed, filledBy: r.filled['jan'], key: 'pc-jan-$i')),
                ]),
        ),
        // «: 品番を優先 at once (the JAN found for the 品番 taken, 0272).
        if (showFound) cell(wFound, PcFoundJanCell(r, onTake: r.fixed ? null : () {
          setState(r.preferCode);
          widget.onChanged();
        }, key: ValueKey('found-$i'))),
        if (showMaker) cell(wMaker, field(r.maker, enabled: !r.fixed, filledBy: r.filled['maker'], key: 'pc-maker-$i')),
        cell(wCode, field(r.code, enabled: !r.fixed, filledBy: r.filled['code'], key: 'pc-code-$i', fix: r.fix)),
        if (showCodeFound) cell(wCodeFound, PcFoundCodeCell(r, key: ValueKey('code-found-$i'))),
        cell(wName,
            r.fixed ? Text(r.base.label, maxLines: 2, overflow: TextOverflow.ellipsis) : field(r.name, filledBy: r.filled['name'], key: 'pc-name-$i', fix: r.fix)),
        if (showCls) cell(wCls, field(r.cls, enabled: !r.fixed)),
        for (final (h, f) in before)
          cell(
              wRef,
              h == l.pcColAvailableQty && unanswered(r)
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        key: ValueKey('row-unanswered-tag-$i'),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.18),
                            border: Border.all(color: amber),
                            borderRadius: BorderRadius.circular(10)),
                        child: Text(l.pcAvailNone, style: TextStyle(color: amber, fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    )
                  : Text(fmtQty(f(r.base)), textAlign: TextAlign.end)),
        if (answer)
          cell(
            wAvail,
            DropdownButton<String?>(
              isDense: true,
              isExpanded: true,
              value: r.available,
              items: [
                // No line of the file answered it: 未回答.
                DropdownMenuItem(value: null, child: Text(l.pcAvailNone)),
                for (final a in const ['yes', 'partial', 'no'])
                  DropdownMenuItem(value: a, child: Text(pcAvailableLabel(l, a))),
              ],
              onChanged: (v) {
                setState(() => r.available = v);
                widget.onChanged();
              },
            ),
          ),
        cell(wQty, field(r.qty, number: true, key: 'pc-qty-$i', onEdit: answer ? r.availableFromCount : null)),
        if (widget.kind != PcStepKind.inquiry)
          cell(
            wGap,
            Align(
              alignment: Alignment.centerRight,
              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (pcVsMark(context, vsOf(r), beforeOf(r), answer && r.available == 'no' ? 0 : r.count) case (final icon, final color, final tip))
                  Tooltip(
                    message: tip,
                    child: Icon(icon, size: 18, color: color, key: ValueKey('vs-${vsOf(r).name}-$i')),
                  ),
                const SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: GapText(r.count == null || gapRef(r.base) == null
                        ? null
                        : (widget.kind == PcStepKind.delivery ? (r.base.delivered ?? 0) + r.count! : r.count!) - gapRef(r.base)!),
                  ),
                ),
              ]),
            ),
          ),
        if (added) cell(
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
    );

    Widget rowAt(int i, PcEditRow r) {
      final trend = trendOf(r);
      final row = rowBody(i, r, trend);
      final place = _rowKeys[r] ??= GlobalKey();
      if (trend != PcTrend.notOrdered) return KeyedSubtree(key: place, child: row);
      // Not ordered: faded, with two lines through it, and said in words
      // (0288) where the count is.
      return KeyedSubtree(
        key: place,
        child: Stack(key: ValueKey('row-not-ordered-$i'), children: [
          Opacity(opacity: 0.5, child: row),
          Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _StrikePainter(t.colorScheme.error.withValues(alpha: 0.7))))),
          Positioned(
            left: left - 6,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  key: ValueKey('row-zero-tag-$i'),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: t.colorScheme.error, borderRadius: BorderRadius.circular(10)),
                  child: Text(l.trZeroTag, style: TextStyle(color: t.colorScheme.onError, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ]),
      );
    }

    // The next row with [mark] after the one gone to last, brought into view.
    void goNext(String mark) {
      bool has(PcEditRow r) => mark.startsWith('vs-')
          ? vsOf(r).name == mark.substring(3)
          : (mark == 'unanswered' ? unanswered(r) && trendOf(r) != PcTrend.notOrdered : trendOf(r).name == mark);
      final rows = widget.rows;
      final from = (_went[mark] ?? -1) + 1;
      final order = [for (var k = 0; k < rows.length; k++) (from + k) % rows.length];
      final i = order.where((k) => has(rows[k])).firstOrNull;
      if (i == null) return;
      _went[mark] = i;
      final c = _rowKeys[rows[i]]?.currentContext;
      if (c != null && c.mounted) {
        Scrollable.ensureVisible(c, alignment: 0.3, duration: const Duration(milliseconds: 250));
      } else {
        pcShowRow(_v, i, rows.length);
      }
    }

    final top = <Widget>[
      PcTrendLegend(
        trends: [for (final r in widget.rows) trendOf(r)],
        unanswered: [for (final r in widget.rows) unanswered(r) && trendOf(r) != PcTrend.notOrdered],
        onGo: goNext,
      ),
      PcVsLegend(marks: [for (final r in widget.rows) vsOf(r)], onGo: goNext),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          cell(wNo, Text(l.pcColNo, style: head)),
          if (added) cell(wFix, const SizedBox()),
          cell(wJan, Text(l.pcColJan, style: head)),
          if (showFound) cell(wFound, Text(l.pcColJanFound, style: head)),
          if (showMaker) cell(wMaker, Text(l.pcColMaker, style: head)),
          cell(wCode, Text(l.pcColProductCode, style: head)),
          if (showCodeFound) cell(wCodeFound, Text(l.pcColCodeFound, style: head)),
          cell(wName, Text(l.pcColName, style: head)),
          if (showCls) cell(wCls, Text(l.pcClassCode, style: head)),
          for (final (h, _) in before) cell(wRef, Text(h, style: head, textAlign: TextAlign.end)),
          if (answer) cell(wAvail, Text(l.pcColAvailable, style: head)),
          cell(wQty, Text(widget.kind == PcStepKind.delivery ? l.pcColDeliveredNow : pcCountLabel(l, widget.kind),
              style: head?.copyWith(color: t.colorScheme.primary), textAlign: TextAlign.end)),
          if (widget.kind != PcStepKind.inquiry) cell(wGap, Text(l.pcColGap, style: head, textAlign: TextAlign.end)),
          if (added) cell(wDel, const SizedBox()),
        ]),
      ),
      const Divider(height: 1),
    ];
    // Many rows (an order of a hundred products): only those in sight are
    // built, so opening, typing and going back stay quick.
    // A long table inside a page (the new order, a step): a box of its own
    // that scrolls, most of the screen high.
    final long = !widget.lazy && widget.rows.length > _lazyFrom;
    if (widget.lazy || long) {
      final table = Scrollbar(
        controller: _h,
        thumbVisibility: true,
        notificationPredicate: (n) => n.depth == 0 && n.metrics.axis == Axis.horizontal,
        child: SingleChildScrollView(
          controller: _h,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ...top,
              Expanded(
                child: Scrollbar(
                  controller: _v,
                  thumbVisibility: true,
                  child: ListView.builder(
                    key: const ValueKey('pc-rows'),
                    controller: _v,
                    itemCount: widget.rows.length,
                    itemBuilder: (_, i) => rowAt(i, widget.rows[i]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
      return long ? SizedBox(height: MediaQuery.sizeOf(context).height * 0.72, child: table) : table;
    }
    return Scrollbar(
      controller: _h,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _h,
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ...top,
            for (final (i, r) in widget.rows.indexed) rowAt(i, r),
          ]),
        ),
      ),
    );
  }
}

/// The JAN found for a row's 品番, beside the JAN it has: the same (a tick),
/// different (red, with a button to take it), or none found (and why).
class PcFoundJanCell extends StatelessWidget {
  const PcFoundJanCell(this.row, {super.key, this.onTake});

  final PcEditRow row;
  final VoidCallback? onTake;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final f = row.found;
    if (f == null) return Text('', style: t.textTheme.bodySmall);
    if (f.jan == null) {
      return Text(pcMissLabel(l, f.miss), style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant));
    }
    final bad = row.janMismatch;
    final same = !bad && row.janNow != null;
    return Tooltip(
      message: [pcJanSourceLabel(l, f.source), if (f.note != null) f.note!, if (f.url != null) f.url!].join('\n'),
      child: Row(children: [
        Icon(bad ? Icons.error : (same ? Icons.check_circle : Icons.search), size: 16,
            color: bad ? t.colorScheme.error : (same ? t.colorScheme.primary : t.colorScheme.onSurfaceVariant)),
        const SizedBox(width: 4),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(f.jan!, style: t.textTheme.bodyMedium?.copyWith(
                color: bad ? t.colorScheme.error : null, fontWeight: bad ? FontWeight.w700 : null)),
            Text(
                [
                  pcJanSourceLabel(l, f.source),
                  if (f.weightG != null) '${PcFoundJan.fmtNum(f.weightG!)}g',
                  if (f.size != null) f.size!,
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ]),
        ),
        if (onTake != null && (bad || row.janNow == null))
          IconButton(
            tooltip: l.pcTakeFoundJan,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.keyboard_double_arrow_left, size: 18),
            onPressed: onTake,
          ),
      ]),
    );
  }
}

/// The 品番 found for a row's JAN, beside the 品番 it has: the same (a tick),
/// close (the same family), another product (red), or none found.
class PcFoundCodeCell extends StatelessWidget {
  const PcFoundCodeCell(this.row, {super.key});

  final PcEditRow row;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final f = row.foundCode;
    if (f == null) return const SizedBox();
    if (f.code == null) {
      return Text(f.miss == 'no_jan' ? '' : pcMissLabel(l, f.miss),
          style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant));
    }
    final bad = f.differs;
    return Tooltip(
      message: [pcJanSourceLabel(l, f.source), if (f.name != null) f.name!, if (f.url != null) f.url!].join('\n'),
      child: Row(children: [
        Icon(bad ? Icons.error : (f.match == 'same' ? Icons.check_circle : Icons.check_circle_outline), size: 16,
            color: bad ? t.colorScheme.error : t.colorScheme.primary),
        const SizedBox(width: 4),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(f.code!, style: t.textTheme.bodyMedium?.copyWith(
                color: bad ? t.colorScheme.error : null, fontWeight: bad ? FontWeight.w700 : null)),
            Text(pcJanSourceLabel(l, f.source),
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ]),
        ),
      ]),
    );
  }
}

/// 商品名が見つからなかった行 (for reference, not an error): rows with a 品番
/// or JAN but no name, from the file or from any lookup — in blue, each
/// going to its row when tapped.
class PcNoNameCard extends StatelessWidget {
  const PcNoNameCard({super.key, required this.rows, this.onShow});

  final List<PcEditRow> rows;
  final void Function(int i)? onShow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final none = [for (final (i, r) in rows.indexed) if (pcNoName(r)) (i, r)];
    if (none.isEmpty) return const SizedBox();
    return Container(
      key: const ValueKey('no-name-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pcFixColor.withValues(alpha: 0.08),
        border: Border.all(color: pcFixColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.info_outline, size: 18, color: pcFixColor),
          const SizedBox(width: 6),
          Expanded(
            child: Text(l.nnTitle(none.length),
                key: const ValueKey('no-name-count'), style: t.textTheme.titleSmall?.copyWith(color: pcFixColor, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 2),
        Text(l.nnHelp, style: t.textTheme.bodySmall),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final (i, r) in none)
            ActionChip(
              key: ValueKey('no-name-$i'),
              side: const BorderSide(color: pcFixColor),
              label: Text([
                r.rowNo == null ? l.pcLineNoShort(i + 1) : l.pcExcelRow(r.rowNo!),
                if (r.code.text.trim().isNotEmpty) r.code.text.trim(),
                if (r.jan.text.trim().isNotEmpty) r.jan.text.trim(),
              ].join(' · ')),
              onPressed: onShow == null ? null : () => onShow!(i),
            ),
        ]),
      ]),
    );
  }
}

/// How a file read stands against the order: its rows off from it, and
/// whether it may be another order's file.
({int off, bool wrongFile}) pcOrderCheckOf(List<PcEditRow> rows) {
  final extra = rows.where((r) => !r.fixed && r.fromFile && !r.isBlank).length;
  final matched = rows.where((r) => r.fixed && r.read != null).length;
  return (
    off: extra + rows.where((r) => r.differsFromOrder).length,
    wrongFile: extra > 0 && matched < (matched + extra) * 0.3,
  );
}

/// 発注との見比べ (a supplier's answer and the steps after, 0279): the file
/// set against the products ordered, by 品番 and JAN only — nothing looked
/// up on the web. Rows whose 品番 or JAN is not the order's, rows only in
/// the file, and the products ordered the file did not speak of.
class PcOrderCheckCard extends StatelessWidget {
  const PcOrderCheckCard({super.key, required this.rows, this.onShow});

  final List<PcEditRow> rows;
  final void Function(int i)? onShow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final red = t.colorScheme.error;
    final code = [for (final (i, r) in rows.indexed) if (r.codeDiffersFromOrder) (i, r)];
    final jan = [for (final (i, r) in rows.indexed) if (r.janDiffersFromOrder && !r.codeDiffersFromOrder) (i, r)];
    final extra = [for (final (i, r) in rows.indexed) if (!r.fixed && r.fromFile && !r.isBlank) (i, r)];
    final missing = [for (final (i, r) in rows.indexed) if (r.fixed && r.read == null) (i, r)];
    final same = rows.where((r) => r.fixed && r.read != null && !r.differsFromOrder).length;
    // Few of the file's lines are this order's: maybe another order's file.
    final matched = rows.where((r) => r.fixed && r.read != null).length;
    final wrongFile = pcOrderCheckOf(rows).wrongFile;
    final bad = code.isNotEmpty || jan.isNotEmpty || extra.isNotEmpty;
    final ink = bad ? red : pcFixColor;
    String label(int i, PcEditRow r) => [
          r.fixed ? l.pcLineNoShort(r.base.lineNo) : (r.rowNo == null ? l.pcLineNoShort(i + 1) : l.pcExcelRow(r.rowNo!)),
          (r.fixed ? r.base.productCode : r.code.text.trim()) ?? '',
          (r.fixed ? r.base.janCode : r.jan.text.trim()) ?? '',
        ].where((x) => x.isNotEmpty).join(' · ');
    Widget group(String key, String head, List<(int, PcEditRow)> xs, String Function(int, PcEditRow) text, Color c) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(head, key: ValueKey('order-check-$key'), style: t.textTheme.labelLarge?.copyWith(color: c, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final (i, r) in xs)
                ActionChip(
                  key: ValueKey('order-check-$key-$i'),
                  side: BorderSide(color: c),
                  label: Text(text(i, r)),
                  onPressed: onShow == null ? null : () => onShow!(i),
                ),
            ]),
          ],
        );
    return Container(
      key: const ValueKey('order-check-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: bad ? 0.12 : 0.08),
        border: Border.all(color: ink, width: bad ? 2 : 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.ocTitle, style: t.textTheme.titleSmall?.copyWith(color: ink, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(l.ocHelp, style: t.textTheme.bodySmall),
        if (wrongFile) ...[
          const SizedBox(height: 6),
          Row(key: const ValueKey('order-check-wrong-file'), crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.report_outlined, color: red, size: 20),
            const SizedBox(width: 6),
            Expanded(
              child: Text(l.ocWrongFile(matched, matched + extra.length),
                  style: t.textTheme.bodyMedium?.copyWith(color: red, fontWeight: FontWeight.w700)),
            ),
          ]),
        ],
        if (!bad) ...[
          const SizedBox(height: 6),
          Text(l.ocAllSame(same), key: const ValueKey('order-check-same'), style: t.textTheme.bodyMedium?.copyWith(color: pcFixColor)),
        ],
        if (code.isNotEmpty)
          group('code', l.ocCodeDiff(code.length), code,
              (i, r) => '${l.pcLineNoShort(r.base.lineNo)} · ${l.ocOrder} ${r.base.productCode} → ${l.ocFile} ${r.read?.productCode}', red),
        if (jan.isNotEmpty)
          group('jan', l.ocJanDiff(jan.length), jan,
              (i, r) => '${l.pcLineNoShort(r.base.lineNo)} · ${r.base.productCode ?? ''} · ${l.ocOrder} ${r.base.janCode} → ${l.ocFile} ${r.read?.janCode}',
              red),
        if (extra.isNotEmpty) group('extra', l.ocExtra(extra.length), extra, label, red),
        if (missing.isNotEmpty) group('missing', l.ocMissing(missing.length), missing, label, t.colorScheme.onSurfaceVariant),
      ]),
    );
  }
}

/// A row that says what it is (品番 or JAN) but has no name — and is not
/// already among the rows to check (listed there in red).
bool pcNoName(PcEditRow r) =>
    !r.isBlank && !r.needsCheck && (r.code.text.trim().isNotEmpty || r.jan.text.trim().isNotEmpty) &&
    (r.fixed ? (r.base.name ?? '').trim().isEmpty : r.name.text.trim().isEmpty);

/// Why a row is still to look at.
enum PcCheckKind { content, mismatch, codeDiff, notFound }

/// The file's own values are wrong (a JAN that cannot be one …); its JAN is
/// not the one its 品番 has; the JAN belongs to another 品番; or neither
/// could be found.
PcCheckKind pcCheckKind(PcEditRow r) {
  if (r.contentNotes.isNotEmpty) return PcCheckKind.content;
  if (r.warning != null || r.janMismatch) return PcCheckKind.mismatch;
  if (r.foundCode?.match == 'different') return PcCheckKind.codeDiff;
  return PcCheckKind.notFound;
}

/// What reading and checking a file could not finish, before anyone saves:
/// the rows neither the 品番 nor the JAN could show right (by line and Excel
/// row), and the sheet rows the reading left out — how many, and which.
class PcUnfinishedCard extends StatelessWidget {
  const PcUnfinishedCard({super.key, required this.rows, this.unread = const [], this.onShow});

  final List<PcEditRow> rows;
  final List<int> unread;

  /// Brings row [i] of the table into view.
  final void Function(int i)? onShow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    // Every row still to look at — the same rows the table shows red — in
    // three kinds, so what went wrong reads at a glance.
    final bad = [for (final (i, r) in rows.indexed) if (r.needsCheck) (i, r)];
    if (bad.isEmpty && unread.isEmpty) return const SizedBox();
    final kinds = <(String, List<(int, PcEditRow)>)>[
      (l.ufContent(0), [for (final x in bad) if (pcCheckKind(x.$2) == PcCheckKind.content) x]),
      (l.ufMismatch(0), [for (final x in bad) if (pcCheckKind(x.$2) == PcCheckKind.mismatch) x]),
      (l.ufCodeDiff(0), [for (final x in bad) if (pcCheckKind(x.$2) == PcCheckKind.codeDiff) x]),
      (l.ufNotFound(0), [for (final x in bad) if (pcCheckKind(x.$2) == PcCheckKind.notFound) x]),
    ];
    String head(int k, int n) => switch (k) { 0 => l.ufContent(n), 1 => l.ufMismatch(n), 2 => l.ufCodeDiff(n), _ => l.ufNotFound(n) };
    return Container(
      key: const ValueKey('unfinished-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.colorScheme.errorContainer.withValues(alpha: 0.25),
        border: Border.all(color: t.colorScheme.error, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (bad.isNotEmpty) ...[
          Text(l.pcUnconfirmedTitle(bad.length),
              key: const ValueKey('unconfirmed-count'), style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.error, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(l.pcUnconfirmedHelp, style: t.textTheme.bodySmall),
          for (final (k, (_, xs)) in kinds.indexed)
            if (xs.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(head(k, xs.length), key: ValueKey('unconfirmed-kind-$k'),
                  style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.error, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final (i, r) in xs)
                  ActionChip(
                    key: ValueKey('unconfirmed-$i'),
                    avatar: Icon(Icons.crop_square, size: 16, color: t.colorScheme.error),
                    side: BorderSide(color: t.colorScheme.error),
                    label: Text([
                      r.rowNo == null ? l.pcLineNoShort(i + 1) : l.pcExcelRow(r.rowNo!),
                      if (r.code.text.trim().isNotEmpty) r.code.text.trim(),
                      if (r.jan.text.trim().isNotEmpty) r.jan.text.trim(),
                      // What the lookup gave, beside what the file says.
                      if (k == 0) r.contentNotes.first,
                      if (k <= 1 && r.found?.jan != null) '→ ${r.found!.jan}',
                      if (k == 2 && r.foundCode?.code != null) '→ ${r.foundCode!.code}',
                    ].join(' · ')),
                    onPressed: onShow == null ? null : () => onShow!(i),
                  ),
              ]),
            ],
        ],
        if (unread.isNotEmpty) ...[
          if (bad.isNotEmpty) const SizedBox(height: 10),
          Text(l.pcUnreadTitle(unread.length),
              key: const ValueKey('unread-count'), style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.error, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(l.pcUnreadRows(unread.take(30).join('・') + (unread.length > 30 ? ' …' : '')), style: t.textTheme.bodySmall),
        ],
      ]),
    );
  }
}
