import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/menu_button.dart';
import '../../../core/api/api_result.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../masters/data/masters_repository.dart';
import '../data/doc_name.dart';
import '../data/double_pay_pdf.dart';
import '../data/procurement_repository.dart';
import '../domain/double_pay.dart';
import '../domain/money_flow.dart';
import '../domain/procurement.dart';
import '../domain/receipt.dart';
import 'pc_file_read.dart';
import 'pay_reports.dart';
import 'irregular.dart';
import 'line_others.dart';
import 'pc_ui.dart';
import 'receipt_screen.dart';
import 'transfer_dialog.dart';
import 'transfer_read.dart';
import 'undelivered_screen.dart';

// 請求書は仕入先ごと (0294): a supplier's bill for the goods of many orders.
// Its lines are allotted to the orders they bill as a delivery note's are —
// sure by a 識別コード, a 注文日 or there being one order only; else a guess
// (目星, amber): the orders whose goods came and are not billed, then the
// oldest. Each line is set against its order: billed before the goods came
// (amber: the bill may come first), more than ordered or another unit price
// (red). The amount is set against what the lines come to (as it is, with
// 10% or 8% tax). A bill counts nothing as delivered; its amount and its one
// payment are shared among the orders it bills.

final pcBillsProvider = FutureProvider.autoDispose<List<PcReceipt>>((ref) async {
  final r = await ref.watch(procurementRepositoryProvider).bills();
  return r.when(success: (d) => d, failure: (m) => throw m);
});

/// 二重払い (0298): the bills paid twice, or about to be.
final pcDoublePaysProvider = FutureProvider.autoDispose<List<PcDoublePay>>((ref) async {
  final r = await ref.watch(procurementRepositoryProvider).doublePays();
  return r.when(success: (d) => d, failure: (m) => throw m);
});

final pcUnbilledProvider = FutureProvider.autoDispose.family<List<PcUnbilled>, int>((ref, supplierId) async {
  final r = await ref.watch(procurementRepositoryProvider).unbilled(supplierId);
  return r.when(success: (d) => d, failure: (m) => throw m);
});

String _iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

double? _money(String s) =>
    double.tryParse(s.replaceAll(RegExp(r'[,，\s円¥]'), '').replaceFirst(RegExp('^[−－‐▲△]'), '-'));

String _num(double? v) => v == null ? '' : (v == v.truncateToDouble() ? '${v.toInt()}' : '$v');

/// The amount (for the goods: without carriage and what was owed before)
/// against the lines, in words: blue when it fits, red when not; the lines
/// with no price said.
Widget pcTaxFitText(BuildContext context, double? amount, double? value, {Key? key, int unpriced = 0}) {
  final l = AppLocalizations.of(context);
  final t = Theme.of(context);
  final fit = pcTaxFit(amount, value);
  final note = unpriced > 0
      ? Text(l.blUnpriced(unpriced), key: const ValueKey('bl-unpriced'), style: TextStyle(color: Colors.amber.shade800))
      : null;
  Widget withNote(Widget w) => note == null ? w : Wrap(spacing: 12, children: [w, note]);
  if (fit == null) return withNote(value == null ? const SizedBox.shrink() : Text(l.blLinesValue(fmtMoney(value)), key: key));
  final (text, color) = switch (fit) {
    PcTaxFit.exact => (l.blTaxExact, t.colorScheme.primary),
    PcTaxFit.tax10 => (l.blTax10, t.colorScheme.primary),
    PcTaxFit.tax8 => (l.blTax8, t.colorScheme.primary),
    PcTaxFit.off => (l.blTaxOff(fmtMoney(value)), t.colorScheme.error),
  };
  return withNote(Text(text, key: key, style: TextStyle(color: color, fontWeight: FontWeight.w600)));
}

/// What was left of a bill's line on no order: a free extra (price 0, amber)
/// is no mistake; anything else is red.
Widget pcBillOverText(BuildContext context, int over, {required bool unknown, double? price, bool back = false, Key? key}) {
  if (unknown && price == 0 && !back) {
    return Text(AppLocalizations.of(context).blFreeItem,
        key: key, style: TextStyle(color: Colors.amber.shade800, fontWeight: FontWeight.w600, fontSize: 12));
  }
  return pcOverText(context, over, unknown: unknown, back: back, key: key);
}

/// What one allotment says against its order: amber for billed before the
/// goods came, red for more than ordered or another unit price.
List<Widget> pcBillCheckTexts(BuildContext context, PcAlloc a, double? billPrice, {String? keyOf, int less = 0}) {
  final l = AppLocalizations.of(context);
  final red = Theme.of(context).colorScheme.error;
  final amber = Colors.amber.shade800;
  final c = pcBillAllocCheck(a, billPrice, less: less);
  TextStyle s(Color col) => TextStyle(color: col, fontWeight: FontWeight.w600, fontSize: 12);
  return [
    if (c.overOrdered)
      Text(l.blOverOrdered(fmtQty(c.ordered), fmtQty(c.billed)), key: keyOf == null ? null : ValueKey('$keyOf-over'), style: s(red))
    else if (c.beforeGoods)
      Text(l.blBeforeGoods(fmtQty(c.delivered), fmtQty(c.billed)),
          key: keyOf == null ? null : ValueKey('$keyOf-before'), style: s(amber)),
    if (c.priceDiffers)
      Text(l.blPriceDiffers(fmtPrice(a.linePrice)), key: keyOf == null ? null : ValueKey('$keyOf-price'), style: s(red)),
  ];
}

/// 請求書: the supplier bills, newest first — red while not paid.
class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final all = ref.watch(pcBillsProvider);
    final rights = ref.watch(pcRightsProvider);
    final twice = ref.watch(pcDoublePaysProvider).valueOrNull ?? const <PcDoublePay>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.blTitle),
        actions: [IconButton(onPressed: () => ref.invalidate(pcBillsProvider), icon: const Icon(Icons.refresh))],
      ),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcBillsProvider)),
        data: (rows) => ListView(padding: const EdgeInsets.all(16), children: [
          Text(l.blHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          if (rights.edit)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const ValueKey('bl-new'),
                onPressed: () => context.go(AppRoutes.billNew),
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text(l.blNew),
              ),
            ),
          const SizedBox(height: 12),
          for (final d in twice) PcDoublePayCard(d: d),
          if (rows.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.blNone)),
          for (final r in rows)
            Card(
              key: ValueKey('bl-row-${r.id}'),
              shape: r.unpaid
                  ? RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12), side: BorderSide(color: t.colorScheme.error.withValues(alpha: 0.6)))
                  : null,
              child: ListTile(
                onTap: () => context.go(AppRoutes.bill(r.id)),
                title: Text([
                  r.receiptNo,
                  r.supplierName ?? '',
                  fmtDay(r.docDate ?? r.receivedOn),
                  if (r.docNo != null) r.docNo!,
                  if (r.amount != null) '¥${fmtMoney(r.amount)}',
                ].join('  ')),
                subtitle: Wrap(spacing: 12, runSpacing: 4, children: [
                  Text(l.rvSummary(r.lineCount, r.qty, r.unsure, r.over)),
                  Text(l.rvCases(r.cases)),
                  if (r.unpaid)
                    Text(l.blUnpaid, style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w600))
                  else if (r.paidOn != null)
                    Text(l.blPaid(fmtDay(r.paidOn)), style: TextStyle(color: t.colorScheme.primary)),
                  if (r.unsure > 0)
                    Text(l.rvUnsureShort(r.unsure), style: TextStyle(color: Colors.amber.shade800, fontWeight: FontWeight.w600)),
                  if (r.over > 0)
                    Text(l.rvExtra(r.over), style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w600)),
                  if (twice.where((d) => d.involves(r.id)).firstOrNull case final d?)
                    Text(l.dblListTitle,
                        key: ValueKey('bl-twice-${r.id}'),
                        style: TextStyle(color: pcDoublePayColor(context, d), fontWeight: FontWeight.w600)),
                ]),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
        ]),
      ),
    );
  }
}

class _BillRow {
  _BillRow(this.line, {this.rowNo, DateTime? orderDate, this.pack})
      : qty = TextEditingController(text: '${line.confirmed ?? line.delivered ?? line.wished ?? 0}'),
        price = TextEditingController(text: _num(line.unitPrice)),
        date = TextEditingController(text: orderDate == null ? '' : _iso(orderDate));

  final PcLine line;
  final int? rowNo;

  /// 入数: pieces a case holds, when the paper says.
  final int? pack;
  final TextEditingController qty, price, date;
  PcReceiptPlan? plan;

  /// Counted in cases (the order was made in cases); [unitSet]: by hand;
  /// [autoCases]: chosen because the pieces did not fit the order.
  bool cases = false, unitSet = false, autoCases = false;

  /// The count and price as read (pieces).
  int get count => int.tryParse(qty.text.trim()) ?? 0;
  double? get unitPrice => _money(price.text);

  /// Goods are billed, or the paper says something of the row.
  bool get keep => count != 0 || (line.note ?? '').trim().isNotEmpty;

  bool get canCases => (pack ?? 0) > 1 && count != 0 && count % pack! == 0;

  /// The count and price the order is set against: in cases when so chosen.
  int get planQty => cases && canCases ? count ~/ pack! : count;
  double? get planPrice => unitPrice == null ? null : (cases && canCases ? unitPrice! * pack! : unitPrice);

  String? get orderDate {
    final d = DateTime.tryParse(date.text.trim().replaceAll('/', '-'));
    return d == null ? null : _iso(d);
  }

  void dispose() {
    qty.dispose();
    price.dispose();
    date.dispose();
  }

  Map<String, dynamic> toPlan(int key) => {
        'key': key,
        'product_code': line.productCode,
        'jan_code': line.janCode,
        'qty': planQty,
        'order_date': orderDate,
        'class_code': line.classCode,
        'order_code': line.orderCode,
        'unit_price': planPrice,
        'extra': line.paperOthers,
        'raw': line.toRawJson(),
      };

  Map<String, dynamic> toSave({List<PcAlloc>? allocs}) => {
        'row_no': rowNo,
        'product_code': line.productCode,
        'jan_code': line.janCode,
        'name': line.name,
        'maker': line.maker,
        'qty': planQty,
        'order_date': orderDate,
        'class_code': line.classCode,
        'order_code': line.orderCode,
        'unit_price': planPrice,
        'note': [if (cases && canCases) '入数 $pack・ケースで数えた（$count 個）', if ((line.note ?? '').trim().isNotEmpty) line.note!.trim()].join(' / '),
        'extra': line.paperOthers,
        'raw': line.toRawJson(),
        'allocs': [for (final a in allocs ?? plan?.allocs ?? const <PcAlloc>[]) a.toJson()],
      };

  /// The plan does not fit: more than ordered, or on no order.
  bool get misfits =>
      plan != null &&
      (plan!.over > 0 || plan!.allocs.any((a) => pcBillAllocCheck(a, planPrice).overOrdered));
}

/// Flags a bill's row already says in other words.
const _billSays = {PcFlag.returned, PcFlag.extra, PcFlag.noOrder, PcFlag.price, PcFlag.free, PcFlag.zero, PcFlag.edited};

/// What came from the supplier and is not billed yet: to see what a bill
/// leaves out.
class PcUnbilledPanel extends ConsumerWidget {
  const PcUnbilledPanel({super.key, required this.supplierId});

  final int supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rows = ref.watch(pcUnbilledProvider(supplierId)).valueOrNull ?? const <PcUnbilled>[];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Card(
      key: const ValueKey('bl-unbilled'),
      child: ExpansionTile(
        title: Text(l.blUnbilledTitle(rows.length), style: TextStyle(color: Colors.amber.shade800, fontWeight: FontWeight.w600)),
        children: [
          for (final u in rows.take(100))
            ListTile(
              dense: true,
              title: Text(l.blUnbilledRow(
                  l.rvOrderChip(u.orderNo ?? u.caseNo ?? '#${u.caseId}', fmtDay(u.orderedOn)),
                  [u.productCode ?? u.janCode ?? '—', if ((u.name ?? '').isNotEmpty) u.name!].join(' '),
                  fmtQty(u.delivered),
                  fmtQty(u.billed))),
              subtitle: u.unitPrice == null ? null : Text('${l.blColPrice} ${fmtPrice(u.unitPrice)}', style: t.textTheme.bodySmall),
              onTap: u.orderId == null ? null : () => context.go(AppRoutes.order(u.orderId!)),
            ),
        ],
      ),
    );
  }
}

/// A supplier's bill put in: the supplier, the file read (its number,
/// day, amount, lines), each line's allotment and checks shown, kept.
class BillNewScreen extends ConsumerStatefulWidget {
  const BillNewScreen({super.key, this.start});

  /// A file handed over (書類を入れる) with its supplier: read as the screen
  /// opens; the screen then gives back where the record is.
  final PcHandOver? start;

  @override
  ConsumerState<BillNewScreen> createState() => _BillNewScreenState();
}

class _BillNewScreenState extends ConsumerState<BillNewScreen> {
  late Named? _supplier = widget.start?.supplier;
  DateTime _docDate = DateTime.now();
  DateTime? _dueOn;
  final _docNo = TextEditingController();
  final _amount = TextEditingController();
  final _freight = TextEditingController();
  final _carry = TextEditingController();
  PcPicked? _file;
  List<_BillRow> _rows = [];

  /// 前月御請求額, 御入金額 and where on the paper each thing is (0298).
  double? _prev, _received;
  List<PcMark> _marks = const [];
  bool _busy = false;

  /// 請求書兼納品明細: the goods' coming recorded from it as well.
  bool _alsoReceipt = false;

  @override
  void initState() {
    super.initState();
    if (widget.start case final f?) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final got = await pcReadBytes(context, ref, PcStepKind.invoice, f.name, f.bytes);
        if (got != null && mounted) await _fill(got);
      });
    }
  }

  @override
  void dispose() {
    _docNo.dispose();
    _amount.dispose();
    _freight.dispose();
    _carry.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _pick() async {
    final l = AppLocalizations.of(context);
    if (_supplier == null) return pcToast(context, l.rvPickFirst);
    final got = await pcPickAndRead(context, ref, PcStepKind.invoice);
    if (got == null || !mounted) return;
    await _fill(got);
  }

  Future<void> _fill(PcPicked got) async {
    final byName = parseDocName(got.name);
    setState(() {
      _file = got;
      for (final r in _rows) {
        r.dispose();
      }
      _rows = [
        for (final (i, x) in got.read.lines.indexed)
          _BillRow(x, rowNo: got.read.rowOf(i), orderDate: got.read.orderDateOf(i), pack: got.read.packOf(i)),
      ];
      if (got.read.invoiceNo != null) _docNo.text = got.read.invoiceNo!;
      _freight.text = _num(got.read.freight);
      _carry.text = _num(got.read.carryOver);
      _prev = got.read.prevAmount;
      _received = got.read.received;
      _marks = got.read.marks;
      _alsoReceipt = got.name.contains('納品');
      final amount = got.read.amount ?? (byName.refund ? null : byName.amount?.abs());
      if (amount != null) _amount.text = _num(amount);
      final day = got.read.docDate ?? byName.date;
      if (day != null) _docDate = day;
    });
    await _plan();
  }

  Future<List<PcReceiptPlan>?> _ask(String kind) => pcRun(
      context,
      ref.read(procurementRepositoryProvider).receiptPlan(_supplier?.id, [for (final (i, x) in _rows.indexed) x.toPlan(i)], kind: kind, docDate: _docDate));

  void _take(List<PcReceiptPlan>? r) {
    for (final p in r ?? const <PcReceiptPlan>[]) {
      if (p.key >= 0 && p.key < _rows.length) _rows[p.key].plan = p;
    }
  }

  /// Each line put on its orders. A line with 入数 whose pieces do not fit
  /// the order (more than ordered, or on none) is tried in cases — an order
  /// made in cases — and counted so when that fits.
  Future<void> _plan() async {
    if (_rows.isEmpty) return;
    setState(() => _busy = true);
    _take(await _ask('invoice'));
    if (!mounted) return;
    final tryCases = [for (final r in _rows) if (!r.unitSet && !r.cases && r.canCases && r.misfits) r];
    if (tryCases.isNotEmpty) {
      final before = {for (final r in tryCases) r: r.plan};
      for (final r in tryCases) {
        r.cases = true;
      }
      _take(await _ask('invoice'));
      if (!mounted) return;
      var undone = false;
      for (final r in tryCases) {
        if (r.misfits) {
          r.cases = false;
          r.plan = before[r];
          undone = true;
        } else {
          r.autoCases = true;
        }
      }
      // The lines kept in pieces asked again with the others as now counted.
      if (undone) _take(await _ask('invoice'));
      if (!mounted) return;
    }
    setState(() => _busy = false);
  }

  ({double? value, int unpriced}) get _linesValue => pcLinesValue([for (final r in _rows) (r.planQty, r.planPrice)]);

  /// The amount for the goods: without carriage and what was owed before.
  double? get _goods {
    final a = _money(_amount.text);
    return a == null ? null : a - (_money(_freight.text) ?? 0) - (_money(_carry.text) ?? 0);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final id = await pcRun(
      context,
      ref.read(procurementRepositoryProvider).billSave({
        'supplier_id': _supplier?.id,
        'supplier_name': _supplier?.name,
        'doc_no': _docNo.text.trim(),
        'doc_date': _iso(_docDate),
        'received_on': _iso(DateTime.now()),
        'amount': _money(_amount.text),
        'freight': _money(_freight.text),
        'carry_over': _money(_carry.text),
        'prev_amount': _prev,
        'received': _received,
        'marks': [for (final m in _marks) m.toJson()],
        'due_on': _dueOn == null ? null : _iso(_dueOn!),
        'lines': [for (final r in _rows) if (r.keep) r.toSave()],
      }, fileName: _file?.name, bytes: _file?.bytes),
    );
    if (!mounted) return;
    if (id == null) return setState(() => _busy = false);
    // 請求書兼納品明細: the goods that came, put on the orders owed them.
    String? receiptNo;
    if (_alsoReceipt) {
      final dp = await _ask('delivery');
      if (!mounted) return;
      final byKey = {for (final p in dp ?? const <PcReceiptPlan>[]) p.key: p.allocs};
      final rid = await pcRun(
        context,
        ref.read(procurementRepositoryProvider).receiptSave({
          'kind': 'delivery',
          'supplier_id': _supplier?.id,
          'supplier_name': _supplier?.name,
          'received_on': _iso(DateTime.now()),
          'doc_no': _docNo.text.trim(),
          'doc_date': _iso(_docDate),
          'lines': [
            for (final (i, r) in _rows.indexed)
              if (r.keep) r.toSave(allocs: byKey[i] ?? const []),
          ],
        }, fileName: _file?.name, bytes: _file?.bytes),
      );
      if (!mounted) return;
      if (rid != null) receiptNo = 'RC-${rid.toString().padLeft(6, '0')}';
      ref.invalidate(pcReceiptsProvider);
      ref.invalidate(pcDeliverySearchProvider);
    }
    setState(() => _busy = false);
    ref.invalidate(pcBillsProvider);
    ref.invalidate(pcNeedsProvider);
    ref.invalidate(pcOrdersProvider);
    pcToast(context, [l.blSaved('RC-${id.toString().padLeft(6, '0')}'), if (receiptNo != null) l.blAlsoReceiptSaved(receiptNo)].join(' '));
    // The bill checked as it comes in (0303): what it raises shown at once,
    // its 資料 to make there.
    await pcCheckBill(context, ref, id);
    if (!mounted) return;
    if (widget.start != null) return Navigator.of(context).pop(AppRoutes.bill(id));
    context.go(AppRoutes.bill(id));
  }

  Future<DateTime?> _day(DateTime? initial) => showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final suppliers = ref.watch(suppliersProvider).valueOrNull ?? const <Named>[];
    // A paper with no lines (払いすぎ・返金の請求書, 0298) is kept as it is.
    final planned = _rows.every((r) => r.plan != null);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => widget.start != null ? Navigator.of(context).pop() : context.go(AppRoutes.bills)),
        title: Text(l.blNew),
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.blHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(
            width: 280,
            child: DropdownButtonFormField<int>(
              key: const ValueKey('bl-supplier'),
              initialValue: _supplier?.id,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.rvSupplier, border: const OutlineInputBorder()),
              items: [for (final s in suppliers) DropdownMenuItem(value: s.id, child: Text(s.name))],
              onChanged: (v) {
                setState(() => _supplier = suppliers.where((s) => s.id == v).firstOrNull);
                _plan();
              },
            ),
          ),
          FilledButton.tonalIcon(
            key: const ValueKey('bl-file'),
            onPressed: _busy ? null : _pick,
            icon: const Icon(Icons.upload_file),
            label: Text(_file?.name ?? l.blPickFile),
          ),
          OutlinedButton.icon(
            key: const ValueKey('bl-date'),
            onPressed: () async {
              final d = await _day(_docDate);
              if (d != null) setState(() => _docDate = d);
            },
            icon: const Icon(Icons.event, size: 18),
            label: Text('${l.blDocDate} ${fmtDay(_docDate)}'),
          ),
          SizedBox(
            width: 180,
            child: TextField(
              key: const ValueKey('bl-docno'),
              controller: _docNo,
              decoration: InputDecoration(labelText: l.blDocNo, border: const OutlineInputBorder()),
            ),
          ),
          SizedBox(
            width: 180,
            child: TextField(
              key: const ValueKey('bl-amount'),
              controller: _amount,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.blAmount, border: const OutlineInputBorder()),
            ),
          ),
          SizedBox(
            width: 140,
            child: TextField(
              key: const ValueKey('bl-freight'),
              controller: _freight,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.blFreight, border: const OutlineInputBorder()),
            ),
          ),
          SizedBox(
            width: 160,
            child: TextField(
              key: const ValueKey('bl-carry'),
              controller: _carry,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.blCarry, border: const OutlineInputBorder()),
            ),
          ),
          OutlinedButton.icon(
            key: const ValueKey('bl-due'),
            onPressed: () async {
              final d = await _day(_dueOn);
              if (d != null) setState(() => _dueOn = d);
            },
            icon: const Icon(Icons.event_available, size: 18),
            label: Text('${l.blDueOn} ${fmtDay(_dueOn)}'),
          ),
        ]),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        if (_rows.isNotEmpty) ...[
          const SizedBox(height: 12),
          pcTaxFitText(context, _goods, _linesValue.value, key: const ValueKey('bl-taxfit'), unpriced: _linesValue.unpriced),
          if (planned) ...[
            const SizedBox(height: 8),
            PcBillVsDeliveryCard(
              alsoReceipt: _alsoReceipt,
              check: pcBillVsDelivery([for (final r in _rows) (allocs: r.plan!.allocs, price: r.planPrice, over: r.plan!.over)]),
            ),
          ],
          CheckboxListTile(
            key: const ValueKey('bl-also-receipt'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _alsoReceipt,
            onChanged: (v) => setState(() => _alsoReceipt = v ?? false),
            title: Text(l.blAlsoReceipt),
            subtitle: Text(l.blAlsoReceiptHelp),
          ),
        ],
        const SizedBox(height: 12),
        if (_supplier != null) PcUnbilledPanel(supplierId: _supplier!.id),
        const SizedBox(height: 8),
        for (final (i, r) in _rows.indexed) _line(context, i, r),
        if (_rows.isNotEmpty || _file != null) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 12, children: [
            if (_rows.isNotEmpty)
              OutlinedButton.icon(
                key: const ValueKey('bl-replan'),
                onPressed: _busy ? null : _plan,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l.rvReplan),
              ),
            FilledButton.icon(
              key: const ValueKey('bl-save'),
              onPressed: _busy || !planned ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(l.blSave),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _line(BuildContext context, int i, _BillRow r) {
    final back = pcBilledBack([for (final x in _rows) ...?x.plan?.allocs]);
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final p = r.plan;
    return Card(
      key: ValueKey('bl-line-$i'),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 12, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(
              width: 300,
              child: Text(
                  [r.line.productCode ?? r.line.janCode ?? '—', if ((r.line.name ?? '').isNotEmpty) r.line.name!].join('  '),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            SizedBox(
              width: 90,
              child: TextField(
                key: ValueKey('bl-qty-$i'),
                controller: r.qty,
                keyboardType: TextInputType.number,
                inputFormatters: [pcSignedDigits],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(isDense: true, labelText: l.rvColQty, border: const OutlineInputBorder()),
              ),
            ),
            SizedBox(
              width: 110,
              child: TextField(
                key: ValueKey('bl-price-$i'),
                controller: r.price,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(isDense: true, labelText: l.blColPrice, border: const OutlineInputBorder()),
              ),
            ),
            SizedBox(
              width: 150,
              child: TextField(
                key: ValueKey('bl-odate-$i'),
                controller: r.date,
                decoration: InputDecoration(
                    isDense: true, labelText: l.rvColOrderDate, hintText: '2026-10-01', border: const OutlineInputBorder()),
              ),
            ),
            if (r.count < 0) PcReturnTag(key: ValueKey('bl-back-$i'), qty: -r.count),
            if (r.line.classCode != null) Chip(label: Text(r.line.classCode!), visualDensity: VisualDensity.compact),
            if (r.line.orderCode != null)
              Chip(label: Text(l.rvOrderCode(r.line.orderCode!)), visualDensity: VisualDensity.compact, key: ValueKey('bl-ocode-$i')),
            if (r.canCases)
              SegmentedButton<bool>(
                key: ValueKey('bl-unit-$i'),
                segments: [
                  ButtonSegment(value: false, label: Text(l.blUnitPieces)),
                  ButtonSegment(value: true, label: Text(l.blUnitCases(r.pack!))),
                ],
                selected: {r.cases},
                showSelectedIcon: false,
                onSelectionChanged: (v) {
                  setState(() {
                    r.cases = v.first;
                    r.unitSet = true;
                    r.autoCases = false;
                  });
                  _plan();
                },
              ),
          ]),
          // What reading found on the line: a 単価 read rounded and set back
          // to 金額 ÷ 数量 (0297), a JAN that cannot be one.
          for (final (k, n) in r.line.contentNotes.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(n, key: ValueKey('bl-content-$i-$k'), style: TextStyle(color: Colors.amber.shade800, fontSize: 12)),
            ),
          PcRowNote(r.line.note, key: ValueKey('bl-note-$i')),
          PcOthersFold(key: ValueKey('bl-others-$i'), values: r.line.paperOthers),
          PcFlagTags(r.plan?.flags ?? const [], key: ValueKey('bl-flags-$i'), hide: _billSays),
          if (r.autoCases && r.cases)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l.blCasesAuto(fmtQty(r.planQty)),
                  key: ValueKey('bl-cases-auto-$i'), style: TextStyle(color: Colors.amber.shade800, fontSize: 12)),
            ),
          const SizedBox(height: 6),
          if (p != null)
            Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              for (final (k, a) in p.allocs.indexed) ...[
                PcAllocChip(key: ValueKey('bl-alloc-$i-$k'), a: a),
                ...pcBillCheckTexts(context, a, r.planPrice, keyOf: 'bl-check-$i-$k', less: back[a.lineId] ?? 0),
              ],
              if (p.over > 0)
                pcBillOverText(context, p.over,
                    unknown: p.state == PcReceiptState.unknown, price: r.unitPrice, back: r.count < 0, key: ValueKey('bl-over-$i')),
              for (final n in p.notes)
                Text(pcPlanNote(l, n), style: t.textTheme.bodySmall?.copyWith(color: Colors.amber.shade800)),
            ]),
        ]),
      ),
    );
  }
}

/// 納品と請求の照合: what of the bill came, and what did not (未納の品の
/// 請求, amber), more than ordered, another price or on no order (red);
/// blue when all of it came. [alsoReceipt]: the bill records its goods as
/// come (請求書兼納品明細), so nothing of it is waited for.
class PcBillVsDeliveryCard extends StatelessWidget {
  const PcBillVsDeliveryCard({super.key, required this.check, this.alsoReceipt = false});

  final PcBillVsDelivery check;
  final bool alsoReceipt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final red = t.colorScheme.error;
    final amber = Colors.amber.shade800;
    final c = check;
    final waits = !alsoReceipt && c.undeliveredQty > 0;
    Widget row(String key, IconData icon, Color color, String text) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(key: ValueKey(key), crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Expanded(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600))),
          ]),
        );
    final clear = !waits && c.overLines == 0 && c.priceLines == 0 && c.strayQty == 0;
    return Card(
      key: const ValueKey('bvd-card'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.bvdTitle, style: t.textTheme.titleSmall),
          if (clear)
            row('bvd-clear', Icons.task_alt, t.colorScheme.primary,
                alsoReceipt ? l.bvdClearAlso(fmtMoney(c.deliveredValue)) : l.bvdClear(fmtMoney(c.deliveredValue))),
          if (waits)
            row('bvd-undelivered', Icons.local_shipping_outlined, amber,
                l.bvdUndelivered('${c.undeliveredLines}', fmtQty(c.undeliveredQty), fmtMoney(c.undeliveredValue))),
          if (c.overLines > 0) row('bvd-over', Icons.trending_up, red, l.bvdOver('${c.overLines}')),
          if (c.priceLines > 0) row('bvd-price', Icons.currency_yen, red, l.bvdPrice('${c.priceLines}')),
          if (c.strayQty > 0) row('bvd-stray', Icons.help_outline, red, l.bvdStray('${c.strayLines}', fmtQty(c.strayQty))),
          if (waits)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l.bvdPrepaidHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            ),
        ]),
      ),
    );
  }
}

/// A bill kept: its amount against the lines, its one payment, each
/// order's share, and each line against its orders — a guess set right here.
class BillScreen extends ConsumerWidget {
  const BillScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final got = ref.watch(pcReceiptProvider(id));
    final may = ref.watch(pcRightsProvider).edit;
    final repo = ref.read(procurementRepositoryProvider);
    Future<void> after(bool? ok) async {
      if (ok != true) return;
      ref.invalidate(pcReceiptProvider(id));
      ref.invalidate(pcBillsProvider);
      ref.invalidate(pcOrdersProvider);
      ref.invalidate(pcDoublePaysProvider);
      final sup = got.valueOrNull?.supplierId;
      if (sup != null) ref.invalidate(pcUnbilledProvider(sup));
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.bills)),
        title: Text(got.valueOrNull?.receiptNo ?? l.blTitle),
        actions: [IconButton(onPressed: () => ref.invalidate(pcReceiptProvider(id)), icon: const Icon(Icons.refresh))],
      ),
      body: got.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(message: '$e', onRetry: () => ref.invalidate(pcReceiptProvider(id))),
        data: (r) {
          final over = r.lines.fold<int>(0, (a, x) => a + x.over);
          final unsure = [for (final x in r.lines) for (final a in x.allocs) if (!a.sure) a.qty].fold<int>(0, (a, b) => a + b);
          return ListView(padding: const EdgeInsets.all(16), children: [
            Wrap(spacing: 16, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('${r.supplierName ?? ''}  ${l.blDocDate} ${fmtDay(r.docDate ?? r.receivedOn)}', style: t.textTheme.titleMedium),
              if (r.docNo != null) Text('${l.blDocNo} ${r.docNo}'),
              Text('${l.blAmount} ¥${fmtMoney(r.amount)}', style: const TextStyle(fontWeight: FontWeight.w600)),
              if ((r.freight ?? 0) != 0) Text('${l.blFreight} ¥${fmtMoney(r.freight)}', key: const ValueKey('bl-freight-v')),
              if ((r.carryOver ?? 0) != 0) Text('${l.blCarry} ¥${fmtMoney(r.carryOver)}', key: const ValueKey('bl-carry-v')),
              if (r.dueOn != null) Text('${l.blDueOn} ${fmtDay(r.dueOn)}'),
              if (r.fileName != null) Text(r.fileName!, style: t.textTheme.bodySmall),
            ]),
            const SizedBox(height: 6),
            Wrap(spacing: 16, runSpacing: 4, children: [
              pcTaxFitText(context, r.goodsAmount, r.linesValue, key: const ValueKey('bl-taxfit'), unpriced: r.unpricedLines),
              Text(l.rvSummary(r.lines.length, r.lines.fold(0, (a, x) => a + x.signed), unsure, over)),
            ]),
            const SizedBox(height: 12),
            if (r.lines.isNotEmpty)
              PcBillVsDeliveryCard(
                  check: pcBillVsDelivery([for (final x in r.lines) (allocs: x.allocs, price: x.unitPrice, over: x.over)])),
            if (ref.watch(pcDoublePaysProvider).valueOrNull case final checks?)
              if (checks.where((d) => d.involves(r.id)).isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(l.pckClear, key: const ValueKey('bl-check-ok'), style: TextStyle(color: t.colorScheme.primary)),
                )
              else
                for (final d in checks)
                  if (d.involves(r.id)) PcDoublePayCard(d: d, from: r.id),
            _payment(context, ref, r, may, after),
            const SizedBox(height: 12),
            if (r.shares.isNotEmpty)
              Card(
                key: const ValueKey('bl-shares'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.blShares, style: t.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      for (final s in r.shares)
                        ActionChip(
                          key: ValueKey('bl-share-${s.caseId}'),
                          label: Text('${s.orderNo ?? s.caseNo ?? '#${s.caseId}'}  ¥${fmtMoney(s.amount)}'
                              '${s.paidAmount == null ? '' : ' / ${fmtMoney(s.paidAmount)}'}'),
                          onPressed: s.orderId == null ? null : () => context.go(AppRoutes.order(s.orderId!)),
                        ),
                    ]),
                  ]),
                ),
              ),
            if (r.supplierId != null) PcUnbilledPanel(supplierId: r.supplierId!),
            const SizedBox(height: 8),
            for (final x in r.lines)
              Card(
                key: ValueKey('bl-rline-${x.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: 12, children: [
                      Text(x.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (x.back) PcReturnTag(qty: x.qty) else Text('${l.rvColQty} ${fmtQty(x.qty)}'),
                      if (x.unitPrice != null) Text('${l.blColPrice} ${fmtPrice(x.unitPrice)}'),
                      if (x.orderDate != null) Text('${l.rvColOrderDate} ${fmtDay(x.orderDate)}'),
                      if (x.classCode != null) Text(x.classCode!),
                      if (x.orderCode != null) Text(l.rvOrderCode(x.orderCode!)),
                    ]),
                    PcRowNote(x.note, key: ValueKey('bl-rnote-${x.id}')),
                    PcOthersFold(key: ValueKey('bl-rothers-${x.id}'), values: x.extra),
                    PcFlagTags(x.flags, key: ValueKey('bl-rflags-${x.id}'), hide: _billSays),
                    for (final a in x.allocs)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          InkWell(
                            onTap: a.orderId == null ? null : () => context.go(AppRoutes.order(a.orderId!)),
                            child: PcAllocChip(a: a),
                          ),
                          Text(l.blCompare(fmtQty(a.confirmed ?? a.reply), fmtQty(a.delivered), fmtQty(a.billed)),
                              key: ValueKey('bl-compare-${a.id}'), style: t.textTheme.bodySmall),
                          ...pcBillCheckTexts(context, a, x.unitPrice, keyOf: 'bl-check-${a.id}'),
                          if (!a.sure && may)
                            TextButton(
                              key: ValueKey('bl-sure-${a.id}'),
                              onPressed: () async => after(await pcRun(context, repo.billMove({'alloc_id': a.id}))),
                              child: Text(l.rvConfirmGuess),
                            ),
                          if (may)
                            MenuButton(key: ValueKey('bl-more-${a.id}'), tooltip: l.mnMore, actions: [
                              MenuAction(l.rvMove, () async {
                                final to = await _pickBillLine(context, ref, r.supplierId, x, a.qty, except: a.lineId);
                                if (to == null || !context.mounted) return;
                                after(await pcRun(context, repo.billMove({'alloc_id': a.id, 'to_line_id': to.$1, 'qty': to.$2})));
                              }, icon: Icons.swap_horiz, key: ValueKey('bl-move-${a.id}')),
                            ]),
                        ]),
                      ),
                    if (x.over > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          pcBillOverText(context, x.over, unknown: x.allocs.isEmpty, price: x.unitPrice, back: x.back),
                          if (may)
                            TextButton(
                              key: ValueKey('bl-assign-${x.id}'),
                              onPressed: () async {
                                final to = await _pickBillLine(context, ref, r.supplierId, x, x.over);
                                if (to == null || !context.mounted) return;
                                after(await pcRun(
                                    context, repo.billMove({'receipt_line_id': x.id, 'to_line_id': to.$1, 'qty': to.$2})));
                              },
                              child: Text(l.rvAssign),
                            ),
                        ]),
                      ),
                  ]),
                ),
              ),
          ]);
        },
      ),
    );
  }

  /// The one payment: paid (blue) or not (red), recorded or taken off.
  Widget _payment(BuildContext context, WidgetRef ref, PcReceipt r, bool may, Future<void> Function(bool?) after) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final due = r.due;
    final short = due != null && r.paidOn != null && (r.paidAmount ?? 0) < due - 0.5;
    // A bill of what was paid too much, or of nothing (0298): nothing to pay.
    final nothing = due != null && due <= 0.5;
    return Card(
      key: const ValueKey('bl-payment'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (nothing && r.paidOn == null)
            Text(r.amount! < -0.5 ? l.blOverPaid(fmtMoney(-r.amount!)) : l.blNoPayNeeded,
                key: const ValueKey('bl-nothing'), style: TextStyle(color: t.colorScheme.primary, fontWeight: FontWeight.w700))
          else if (r.paidOn == null)
            Text(l.blUnpaid, key: const ValueKey('bl-unpaid'), style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w700))
          else ...[
            Text(l.blPaid(fmtDay(r.paidOn)), key: const ValueKey('bl-paid'), style: TextStyle(color: t.colorScheme.primary, fontWeight: FontWeight.w700)),
            Text('${l.blPayAmount} ¥${fmtMoney(r.paidAmount)}'),
            if (r.paymentFileName != null) Text(r.paymentFileName!, style: t.textTheme.bodySmall),
          ],
          if (short)
            Text(l.blPayShort(fmtMoney(due - (r.paidAmount ?? 0))), style: TextStyle(color: t.colorScheme.error)),
          if (may && !(nothing && r.paidOn == null))
            FilledButton.tonalIcon(
              key: const ValueKey('bl-pay'),
              onPressed: () async {
                final pay = await showDialog<_Pay>(context: context, builder: (_) => _PayDialog(bill: r));
                if (pay == null || !context.mounted) return;
                final before = r.paidOn == null ? 0.0 : (r.paidAmount ?? 0);
                final now = (pay.amount ?? 0) - before;
                bool? ok;
                if (now > 0.5) {
                  // Paid (more): kept as the one transfer it was, with every
                  // bill it paid — each for what was left to pay on it (0314).
                  final sum = now + pay.others.fold(0.0, (a, x) => a + x.$2);
                  final id = await pcSaveTransfer(
                      context,
                      ref,
                      {
                        'supplier_id': r.supplierId,
                        'supplier_name': r.supplierName,
                        'paid_on': _iso(pay.on),
                        'amount': (pay.sent ?? 0) > sum ? pay.sent : sum,
                        if (pay.fileName != null) 'marks': [for (final m in pay.marks) m.toJson()],
                        'items': [
                          {'bill_id': r.id, 'amount': now},
                          for (final (id, amount) in pay.others) {'bill_id': id, 'amount': amount},
                        ],
                      },
                      fileName: pay.fileName,
                      bytes: pay.bytes);
                  ok = id == null ? null : true;
                } else {
                  // A correction of what was put in.
                  ok = await pcRun(
                      context,
                      repo.billUpdate({
                        'id': r.id,
                        'paid_on': _iso(pay.on),
                        'paid_amount': pay.amount,
                        if (pay.fileName != null) 'payment_marks': [for (final m in pay.marks) m.toJson()],
                      }, paymentName: pay.fileName, paymentBytes: pay.bytes));
                }
                await after(ok);
                // The payment checked at once (0303).
                if (ok == true && context.mounted) await pcCheckBill(context, ref, r.id);
              },
              icon: const Icon(Icons.payments_outlined, size: 18),
              label: Text(l.blPay),
            ),
          if (may && r.paidOn != null)
            MenuButton(key: const ValueKey('bl-pay-more'), tooltip: l.mnMore, actions: [
              MenuAction(l.blPayOff, () async => after(await pcRun(context, repo.billUpdate({'id': r.id, 'paid_on': ''}))),
                  icon: Icons.undo, key: const ValueKey('bl-pay-off')),
            ]),
          Text(l.blPayRule, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}

/// [sent]: what the transfer was for, when it was more than this bill.
typedef _Pay = ({DateTime on, double? amount, double? sent, String? fileName, Uint8List? bytes, List<(int, double)> others, List<PcMark> marks});

/// The payment of a bill: its day, the amount, the transfer slip (its own
/// text read for the amount sent and the day, else the AI; its name too).
/// The rest of a bill paid in part is added to what was paid; a transfer
/// for more than this bill is shared with the supplier's other unpaid bills
/// it adds up with.
class _PayDialog extends ConsumerStatefulWidget {
  const _PayDialog({required this.bill});

  final PcReceipt bill;

  @override
  ConsumerState<_PayDialog> createState() => _PayDialogState();
}

class _PayDialogState extends ConsumerState<_PayDialog> {
  late DateTime _on = widget.bill.paidOn ?? DateTime.now();
  // What is due: without the 繰越 already paid on the bill before (0298).
  late final _amount = TextEditingController(text: _num(widget.bill.paidAmount ?? widget.bill.due));
  String? _name;
  List<PcMark> _marks = const [];
  Uint8List? _bytes;
  String? _note;
  bool _fromText = false;

  /// The transfer was for more than this bill: shared with others.
  bool _split = false;
  double? _sent;

  /// The supplier's other unpaid bills, and those this transfer paid too.
  List<PcReceipt> _others = const [];
  final _with = <int>{};

  @override
  void initState() {
    super.initState();
    final b = widget.bill;
    if (b.paidOn == null && b.carryPaid > 0.5) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _note = AppLocalizations.of(context).dblPayNote(fmtMoney(b.carryPaid), fmtMoney(b.due)));
      });
    }
    final sup = widget.bill.supplierId;
    if (sup != null) {
      ref.read(procurementRepositoryProvider).bills(supplierId: sup).then((r) {
        if (!mounted || r is! ApiSuccess<List<PcReceipt>>) return;
        setState(() => _others = [for (final b in r.data) if (b.id != widget.bill.id && b.unpaid && b.amount != null) b]);
      });
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// What was sent set on this bill: the rest added to what was paid; a
  /// transfer for more, shared with the bills it adds up with.
  void _set(double sent) {
    final l = AppLocalizations.of(context);
    final b = widget.bill;
    final paid = b.paidOn != null ? (b.paidAmount ?? 0) : 0.0;
    final due = (b.due ?? sent) - paid;
    _with.clear();
    _note = null;
    _split = false;
    _sent = null;
    if (paid > 0 && b.amount != null && sent <= due + 0.5) {
      _amount.text = _num(paid + sent);
      _note = l.blPayRest(fmtMoney(paid), fmtMoney(sent));
    } else if (b.amount != null && sent > due + 0.5) {
      final fits = pcSumsTo(sent - due, [for (final o in _others) _left(o)]);
      // Several sets of bills come to it: which one is for a person to say.
      if (fits.length == 1) _with.addAll([for (final i in fits.first) _others[i].id]);
      _split = true;
      _sent = sent;
      _amount.text = _num(paid + due);
      _note = [l.blPaySplit(fmtMoney(sent)), if (fits.length > 1) l.mfManyFits('${fits.length}')].join('\n');
    } else {
      _amount.text = _num(sent);
    }
  }

  /// What is left to pay on another bill (not its whole amount: a part may
  /// be paid already, or carried over from a bill paid before).
  double _left(PcReceipt o) => (o.due ?? o.amount!) - (o.paidOn != null ? (o.paidAmount ?? 0) : 0);

  Future<void> _file() async {
    final r = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: pcFileExtensions);
    final f = r?.files.firstOrNull;
    if (f?.bytes == null || !mounted) return;
    final n = parseDocName(f!.name);
    setState(() {
      _name = f.name;
      _bytes = f.bytes;
      if (n.amount != null && !n.refund) _set(n.amount!.abs());
      if (n.date != null) _on = n.date!;
    });
    final got = await pcReadTransfer(context, ref, f.name, f.bytes!);
    if (got == null || !mounted) return;
    setState(() {
      if (got.amount != null) _set(got.amount!);
      if (got.day != null) _on = got.day!;
      _fromText = got.fromText;
      _marks = got.marks;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final shown = _others;
    return AlertDialog(
      title: Text(l.blPay),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            OutlinedButton.icon(
              key: const ValueKey('bl-pay-on'),
              onPressed: () async {
                final d = await showDatePicker(
                    context: context, initialDate: _on, firstDate: DateTime(2020), lastDate: DateTime.now().add(const Duration(days: 30)));
                if (d != null) setState(() => _on = d);
              },
              icon: const Icon(Icons.event, size: 18),
              label: Text('${l.blPayOn} ${fmtDay(_on)}'),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('bl-pay-amount'),
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.blPayAmount, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('bl-pay-file'),
              onPressed: _file,
              icon: const Icon(Icons.upload_file, size: 18),
              label: Text(_name ?? l.blPayFile),
            ),
            if (_fromText) Text(l.blFromText, key: const ValueKey('bl-pay-text'), style: t.textTheme.bodySmall),
            if (_note != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_note!, key: const ValueKey('bl-pay-note'), style: TextStyle(color: Colors.amber.shade800)),
              ),
            if (_split)
              for (final o in shown)
                CheckboxListTile(
                  key: ValueKey('bl-pay-with-${o.id}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _with.contains(o.id),
                  onChanged: (v) => setState(() => v == true ? _with.add(o.id) : _with.remove(o.id)),
                  title: Text(l.blPayWith('${o.receiptNo} ${o.docNo ?? ''}'.trim(), fmtMoney(_left(o)))),
                ),
            const SizedBox(height: 8),
            Text(l.blPayRule, style: t.textTheme.bodySmall),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('bl-pay-ok'),
          onPressed: () => Navigator.of(context).pop((
            on: _on,
            amount: _money(_amount.text),
            sent: _sent,
            fileName: _name,
            bytes: _bytes,
            others: [
              for (final o in _others)
                if (_with.contains(o.id) && _left(o) > 0) (o.id, _left(o)),
            ],
            marks: _marks,
          )),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}

/// The order line a bill's line is for, chosen among the supplier's
/// orders of the product still to be billed, and how many: (line id, qty).
Future<(int, int)?> _pickBillLine(BuildContext context, WidgetRef ref, int? supplierId, PcReceiptLine x, int max,
    {int? except}) async {
  final got = await ref.read(procurementRepositoryProvider).receiptPlan(
      supplierId,
      [
        {'key': 0, 'product_code': x.productCode, 'jan_code': x.janCode, 'qty': x.back ? -(1 << 30) : 1 << 30},
      ],
      kind: 'invoice');
  if (!context.mounted) return null;
  final plan = got is ApiSuccess<List<PcReceiptPlan>> ? got.data.firstOrNull : null;
  final options = [for (final a in plan?.allocs ?? const <PcAlloc>[]) if (a.lineId != except) a];
  return showDialog<(int, int)>(context: context, builder: (_) => _PickBillLine(options: options, max: max));
}

class _PickBillLine extends StatefulWidget {
  const _PickBillLine({required this.options, required this.max});

  final List<PcAlloc> options;
  final int max;

  @override
  State<_PickBillLine> createState() => _PickBillLineState();
}

class _PickBillLineState extends State<_PickBillLine> {
  int? _line;
  late final _qty = TextEditingController(text: '${widget.max}');

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.blPickTitle),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (widget.options.isEmpty) Text(l.blPickNone),
          for (final a in widget.options)
            ListTile(
              key: ValueKey('bl-pick-${a.lineId}'),
              dense: true,
              selected: _line == a.lineId,
              leading: Icon(_line == a.lineId ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text(l.rvOrderChip(a.orderNo ?? a.caseNo ?? '#${a.caseId}', fmtDay(a.orderedOn))),
              subtitle: Text([
                if (a.classCode != null) a.classCode!,
                a.back ? l.rtnLeft(fmtQty(a.owed ?? a.qty)) : l.blOwed(fmtQty(a.owed ?? a.qty)),
                l.blCompare(fmtQty(a.confirmed ?? a.reply), fmtQty(a.delivered), fmtQty(a.billed)),
              ].join(' · ')),
              onTap: () => setState(() => _line = a.lineId),
            ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('bl-pick-qty'),
            controller: _qty,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l.rvColQty, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('bl-pick-ok'),
          onPressed: _line == null
              ? null
              : () {
                  final q = (int.tryParse(_qty.text.trim()) ?? 0).clamp(0, widget.max);
                  if (q > 0) Navigator.of(context).pop((_line!, q));
                },
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}

/// The colour of a bill paid twice: amber before it is paid (pay less),
/// red paid twice, blue given back.
Color pcDoublePayColor(BuildContext context, PcDoublePay d) => switch (d.state) {
      PcDoublePayState.warn => Colors.amber.shade800,
      PcDoublePayState.twice => Theme.of(context).colorScheme.error,
      PcDoublePayState.refunded => Theme.of(context).colorScheme.primary,
    };

/// A bill paid twice (or about to be), said in words, with its bills to
/// open and its 資料 to make. [from]: the bill shown (not offered to open).
class PcDoublePayCard extends ConsumerStatefulWidget {
  const PcDoublePayCard({super.key, required this.d, this.from});

  final PcDoublePay d;
  final int? from;

  @override
  ConsumerState<PcDoublePayCard> createState() => _PcDoublePayCardState();
}

class _PcDoublePayCardState extends ConsumerState<PcDoublePayCard> {
  bool _busy = false;

  /// Set aside as right, after asking (and why, if a person will say).
  Future<void> _setAside() async {
    final l = AppLocalizations.of(context);
    final note = TextEditingController();
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.pckSetAsideTitle),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.pckSetAsideHelp),
          const SizedBox(height: 8),
          TextField(key: const ValueKey('bl-dbl-ok-note'), controller: note, decoration: InputDecoration(labelText: l.pckSetAsideNote)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.pcCancel)),
          FilledButton(key: const ValueKey('bl-dbl-ok-yes'), onPressed: () => Navigator.pop(c, true), child: Text(l.pckSetAside)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    setState(() => _busy = true);
    final ok = await pcRun(context,
        ref.read(procurementRepositoryProvider).payCheckOk(widget.d, note: note.text.trim().isEmpty ? null : note.text.trim()));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      ref.invalidate(pcDoublePaysProvider);
      ref.invalidate(pcPayReportsProvider);
      pcToast(context, l.pckSetAsideDone);
    }
  }

  Future<void> _make() async {
    final l = AppLocalizations.of(context);
    final d = widget.d;
    setState(() => _busy = true);
    // Made in the background already (0304): that one saved.
    if (await pcSaveMadeReport(ref, d)) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (!mounted) return;
    pcToast(context, l.dblMaking);
    final repo = ref.read(procurementRepositoryProvider);
    final files = <String, Uint8List>{};
    for (final p in d.papers) {
      final path = p.path;
      if (path == null || files.containsKey(path)) continue;
      final got = await repo.fileBytes(path);
      if (got case ApiSuccess(:final data)) files[path] = data;
    }
    try {
      final bytes = await buildDoublePayPdf(l, d, files: files);
      final who = (d.supplierName ?? '').replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '');
      await pcSaveOnly('${l.dblTitle}_${who}_${fmtMoney(d.amount)}.pdf', bytes);
    } catch (e) {
      if (mounted) pcToast(context, '$e');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final d = widget.d;
    final color = pcDoublePayColor(context, d);
    final text = pcPayCheckText(l, d);
    final bills = [d.first, if (d.second.id != d.first.id) d.second, ...d.after];
    final may = ref.watch(pcRightsProvider).edit;
    final tag = pcPayCheckTag(d);
    return Card(
      key: ValueKey('bl-dbl-$tag'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: color.withValues(alpha: 0.7))),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text([if (d.supplierName != null) d.supplierName!, text].join('  '),
              key: ValueKey('bl-dbl-text-$tag'), style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          if (d.state == PcDoublePayState.twice && d.refunded > 0.5)
            Text(l.dblCardRefunding(fmtMoney(d.refunded), fmtMoney(d.amount)), style: t.textTheme.bodySmall),
          // What the supplier wrote by hand on its later papers (0302).
          for (final (i, n) in d.notes.indexed)
            Text(
              l.dblCardNote(fmtDay(n.paper.day), n.note, n.amount == null ? '' : '¥${fmtMoney(n.amount)}'),
              key: ValueKey('bl-dbl-note-$tag-$i'),
              style: t.textTheme.bodySmall?.copyWith(color: n.payment == 1 ? t.colorScheme.error : null),
            ),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (final b in bills)
              if (b.id != widget.from)
                ActionChip(
                  key: ValueKey('bl-dbl-open-$tag-${b.id}'),
                  label: Text('${fmtDay(b.day)}  ¥${fmtMoney(b.amount)}'),
                  onPressed: () => context.go(AppRoutes.bill(b.id)),
                ),
            // The 資料 at once, even before anything is paid (0303).
            FilledButton.tonalIcon(
              key: ValueKey('bl-dbl-make-$tag'),
              onPressed: _busy ? null : _make,
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: Text(l.dblMake),
            ),
            if (may && !d.ok)
              TextButton(
                key: ValueKey('bl-dbl-ok-$tag'),
                onPressed: _busy ? null : _setAside,
                child: Text(l.pckSetAside),
              ),
          ]),
        ]),
      ),
    );
  }
}

/// A finding's key part: the 繰越 kind by its second bill (as before 0303),
/// the others by kind too.
String pcPayCheckTag(PcDoublePay d) => d.kind == PcPayCheckKind.carry ? '${d.second.id}' : '${d.kindName}-${d.second.id}';

/// What a finding says, by its kind and state.
String pcPayCheckText(AppLocalizations l, PcDoublePay d) {
  final amount = fmtMoney(d.amount);
  if (d.state == PcDoublePayState.refunded) {
    return d.kind == PcPayCheckKind.carry ? l.dblCardRefunded(amount, fmtDay(d.refund?.day)) : l.pckRefunded(amount, fmtDay(d.refund?.day));
  }
  return switch (d.kind) {
    PcPayCheckKind.carry => d.state == PcDoublePayState.warn
        ? l.dblCardWarn(amount, fmtDay(d.first.day), fmtMoney(d.toPay))
        : l.dblCardTwice(amount, fmtDay(d.first.day)),
    PcPayCheckKind.sameBill =>
      d.state == PcDoublePayState.warn ? l.pckSameWarn(fmtDay(d.first.day), amount) : l.pckSameTwice(fmtDay(d.first.day), amount),
    PcPayCheckKind.overPaid => l.pckOverTwice(fmtDay(d.first.day), amount, fmtMoney(d.toPay)),
    PcPayCheckKind.supplierSays => l.pckSupplierTwice(fmtDay(d.first.day), amount),
  };
}

/// 二重払いの検査 of one bill (0303), as it comes in or is paid: what it
/// raises shown in a dialog, each with its 資料 to make; else said clear.
Future<void> pcCheckBill(BuildContext context, WidgetRef ref, int billId) async {
  final l = AppLocalizations.of(context);
  final got = await ref.read(procurementRepositoryProvider).doublePays(billId: billId);
  ref.invalidate(pcDoublePaysProvider);
  ref.invalidate(pcPayReportsProvider);
  if (!context.mounted) return;
  final found = switch (got) { ApiSuccess(:final data) => data, _ => null };
  if (found == null) return pcToast(context, l.pckFailed);
  if (found.isEmpty) return pcToast(context, l.pckClear);
  // Its 資料 made in the background at once, to be on the dashboard (0304).
  ref.read(pcReportMakerProvider.notifier).run(l);
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      key: const ValueKey('bl-check-dialog'),
      title: Text(l.pckFoundTitle, style: TextStyle(color: Theme.of(c).colorScheme.error)),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.pckFoundHelp),
            const SizedBox(height: 8),
            for (final d in found) PcDoublePayCard(d: d),
          ]),
        ),
      ),
      actions: [TextButton(key: const ValueKey('bl-check-close'), onPressed: () => Navigator.pop(c), child: Text(l.pckClose))],
    ),
  );
}
