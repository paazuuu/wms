import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/ui/menu_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/bill_match.dart';
import '../domain/procurement.dart';
import 'pc_ui.dart';

Color? _color(BuildContext context, PcBillFlag f) => f.isRed
    ? Theme.of(context).colorScheme.error
    : f.isAmber
        ? Colors.amber.shade800
        : Theme.of(context).colorScheme.primary;

String pcBillFlagText(AppLocalizations l, PcBillFlag f, PcBillRow r) => switch (f) {
      PcBillFlag.match => l.bmMatch,
      PcBillFlag.notCome => l.bmNotCome(fmtQty(r.by)),
      PcBillFlag.early => l.bmEarly,
      PcBillFlag.over => l.bmOver(fmtQty(r.by)),
      PcBillFlag.price => l.bmPrice(fmtPrice(r.billed?.orderPrice)),
      PcBillFlag.less => l.bmLess(fmtQty(r.by)),
      PcBillFlag.stray => l.bmStray,
      PcBillFlag.free => l.blFreeItem,
    };

/// A line saying the bills kept do not agree with what came; nothing when
/// they do.
class PcBillIssueLine extends StatelessWidget {
  const PcBillIssueLine(this.c, {super.key});

  final PcCase c;

  @override
  Widget build(BuildContext context) {
    final n = pcCaseBillIssues(c);
    if (n == 0) return const SizedBox.shrink();
    return Text(AppLocalizations.of(context).bmCaseRed('$n'),
        key: ValueKey('bill-issues-${c.id}'),
        style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600));
  }
}

/// 請求書の照合 (0315): each product as ordered, as it came and as billed,
/// side by side, with what is off in words. The count billed and the unit
/// price are changed right here where the reading was wrong.
class PcBillMatchTable extends StatelessWidget {
  const PcBillMatchTable({
    super.key,
    required this.rows,
    required this.qty,
    required this.price,
    required this.mixed,
    required this.onChanged,
    required this.onCountAs,
    required this.onTakeOff,
    this.fills = false,
  });

  /// Fills the height it is given: the headings stay, the rows scroll.
  final bool fills;

  final List<PcBillRow> rows;

  /// Per line of the order: what is typed.
  final Map<int, TextEditingController> qty, price;

  /// Lines the bill gave two prices.
  final Set<int> mixed;
  final void Function(int lineId, {required bool price}) onChanged;

  /// A product on no line of the order: counted as one of them, or taken off.
  final void Function(PcBilled b, PcLine line) onCountAs;
  final void Function(PcBilled b) onTakeOff;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final head = t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant);
    Widget num(String s, {double w = 76, TextStyle? style, Key? key}) =>
        SizedBox(width: w, child: Text(s, key: key, textAlign: TextAlign.end, style: style));

    Widget result(PcBillRow r) {
      final id = r.line?.id;
      final key = r.line == null ? 'stray-${r.billed!.code ?? r.billed!.name}' : '$id';
      return Column(key: ValueKey('bm-$key'), crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        for (final f in r.flags)
          Text.rich(
            TextSpan(children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Icon(f.isRed ? Icons.error_outline : (f.isAmber ? Icons.schedule : Icons.check_circle_outline),
                    size: 16, color: _color(context, f)),
              ),
              TextSpan(text: ' ${pcBillFlagText(l, f, r)}'),
            ]),
            style: TextStyle(color: _color(context, f), fontWeight: FontWeight.w600, fontSize: 13),
          ),
        if (id != null && mixed.contains(id))
          Text(l.bmMixed, style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w600, fontSize: 13)),
        if (r.others > 0) Text(l.bmOthers(fmtQty(r.others)), style: t.textTheme.bodySmall),
      ]);
    }

    Widget field(TextEditingController c, String label, Key key, int id, {required bool isPrice}) => TextField(
          key: key,
          controller: c,
          textAlign: TextAlign.end,
          onChanged: (_) => onChanged(id, price: isPrice),
          keyboardType: TextInputType.numberWithOptions(decimal: isPrice),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(isPrice ? r'[0-9,.]' : r'[0-9,]'))],
          decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              hintText: label,
              border: const OutlineInputBorder()),
        );

    double? amount(PcBillRow r) => r.billed?.price == null || r.billed?.qty == null ? null : r.billed!.price! * r.billed!.qty!;

    Widget name(PcBillRow r) => r.line != null
        ? Text([r.line!.label, if (r.line!.productCode != null) r.line!.productCode!].join(' · '),
            maxLines: 2, overflow: TextOverflow.ellipsis)
        : Row(children: [
            Expanded(child: Text(r.billed!.label, maxLines: 2, overflow: TextOverflow.ellipsis)),
            MenuButton(key: ValueKey('bm-fix-${r.billed!.code ?? r.billed!.name}'), actions: [
              for (final x in rows)
                if (x.line?.id != null && x.billed?.qty == null)
                  MenuAction(l.bmCountAs(x.line!.productCode ?? x.line!.label), () => onCountAs(r.billed!, x.line!), icon: Icons.link),
              MenuAction(l.bmTakeOff, () => onTakeOff(r.billed!), icon: Icons.clear, key: const ValueKey('bm-take-off')),
            ]),
          ]);

    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 820;
      Widget line(PcBillRow r) {
        final id = r.line?.id;
        final q = id == null ? Text(fmtQty(r.billed?.qty), textAlign: TextAlign.end) : field(qty[id]!, l.bmColBilled, ValueKey('billed-$id'), id, isPrice: false);
        final p = id == null ? Text(fmtPrice(r.billed?.price), textAlign: TextAlign.end) : field(price[id]!, l.pcColUnitPrice, ValueKey('price-$id'), id, isPrice: true);
        if (wide) {
          return Row(children: [
            SizedBox(width: 32, child: Text(r.line == null ? '＋' : '${r.line!.lineNo}', style: t.textTheme.bodySmall)),
            Expanded(flex: 3, child: name(r)),
            num(r.line == null ? '—' : fmtQty(r.ordered)),
            num(r.line == null ? '—' : fmtQty(r.line!.delivered)),
            const SizedBox(width: 12),
            SizedBox(width: 88, child: q),
            const SizedBox(width: 8),
            SizedBox(width: 108, child: p),
            num(fmtMoney(amount(r)), w: 100),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: result(r)),
          ]);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          name(r),
          if (r.line != null)
            Text('${l.bmColOrdered} ${fmtQty(r.ordered)}　${l.bmColCame} ${fmtQty(r.line!.delivered)}',
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 6),
          Row(children: [
            Text(l.bmColBilled, style: head),
            const SizedBox(width: 6),
            SizedBox(width: 72, child: q),
            const SizedBox(width: 12),
            Text(l.pcColUnitPrice, style: head),
            const SizedBox(width: 6),
            SizedBox(width: 92, child: p),
          ]),
          const SizedBox(height: 4),
          result(r),
        ]);
      }

      final lines = [
        for (final (i, r) in rows.indexed)
          Container(
            decoration: BoxDecoration(
              color: r.isRed ? t.colorScheme.error.withValues(alpha: 0.08) : null,
              border: i == 0 && !wide ? null : Border(top: BorderSide(color: t.colorScheme.outlineVariant, width: 0.5)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: line(r),
          ),
      ];
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (wide)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              const SizedBox(width: 32),
              Expanded(flex: 3, child: Text(l.pcColName, style: head)),
              num(l.bmColOrdered, style: head),
              num(l.bmColCame, style: head),
              const SizedBox(width: 12),
              num(l.bmColBilled, w: 88, style: head),
              const SizedBox(width: 8),
              num(l.pcColUnitPrice, w: 108, style: head),
              num(l.bmColAmount, w: 100, style: head),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: Text(l.bmColResult, style: head)),
            ]),
          ),
        if (fills)
          Expanded(child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: lines)))
        else
          ...lines,
      ]);
    });
  }
}
