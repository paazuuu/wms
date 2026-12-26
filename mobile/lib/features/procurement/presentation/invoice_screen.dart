
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/table_first.dart';
import '../../../core/ui/file_drop.dart';
import '../../../l10n/app_localizations.dart';
import '../data/doc_name.dart';
import '../data/procurement_repository.dart';
import '../domain/bill_match.dart';
import '../domain/procurement.dart';
import 'bill_match_table.dart';
import 'bill_screen.dart' show pcTaxFitText;
import '../domain/receipt.dart' show PcTaxFit, pcTaxFit;
import 'name_checks.dart';
import 'pc_file_read.dart';
import 'pc_ui.dart';
import 'transfer_read.dart';

/// 請求書・支払: the supplier's invoice (its day, number, amount, file — read
/// for its unit prices) and our payment (its day, amount, the transfer
/// slip). Two documents, each with its own time on the case's timeline.
class InvoiceScreen extends ConsumerStatefulWidget {
  const InvoiceScreen({super.key, required this.pcCase, this.invoice});

  final PcCase pcCase;
  final PcInvoice? invoice;

  @override
  ConsumerState<InvoiceScreen> createState() => _InvoiceScreenState();
}

String _num(double? v) => v == null ? '' : (v == v.truncateToDouble() ? '${v.toInt()}' : '$v');

double? _parse(String s) => double.tryParse(s.replaceAll(RegExp(r'[,，\s円¥]'), ''));

class _InvoiceScreenState extends ConsumerState<InvoiceScreen> {
  late final _no = TextEditingController(text: widget.invoice?.invoiceNo ?? '');
  late final _amount = TextEditingController(text: _num(widget.invoice?.amount));
  late final _paidAmount = TextEditingController(text: _num(widget.invoice?.paidAmount));
  late final _note = TextEditingController(text: widget.invoice?.note ?? '');
  late DateTime? _invoicedAt = widget.invoice == null ? DateTime.now() : widget.invoice!.invoicedAt;
  late DateTime? _paidAt = widget.invoice?.paidAt;
  late final Map<int, TextEditingController> _prices = {
    for (final x in widget.pcCase.lines)
      if (x.id != null) x.id!: TextEditingController(text: _num(x.unitPrice)),
  };

  /// What the bill said (0315): the count of each line, what the order's
  /// price was before it, and the products on no line of the order.
  late final PcBillReading? _kept = widget.invoice?.reading;
  late final Map<int, TextEditingController> _billed = {
    for (final x in widget.pcCase.lines)
      if (x.id != null)
        x.id!: TextEditingController(text: '${_kept?.lines.where((b) => b.lineId == x.id).firstOrNull?.qty ?? ''}'),
  };
  late final Map<int, double?> _orderPrice = {
    for (final x in widget.pcCase.lines)
      if (x.id != null) x.id!: _kept?.lines.where((b) => b.lineId == x.id).firstOrNull?.orderPrice ?? x.unitPrice,
  };
  late List<PcBilled> _stray = [for (final b in _kept?.lines ?? const <PcBilled>[]) if (b.lineId == null) b];
  final _mixed = <int>{};
  late double? _freight = _kept?.freight, _carryOver = _kept?.carryOver;

  int? _qty(int id) => _parse(_billed[id]!.text)?.toInt();
  bool get _hasBill => _stray.isNotEmpty || _billed.keys.any((id) => _qty(id) != null);

  List<PcBilled> get _bill => [
        for (final x in widget.pcCase.lines)
          if (x.id != null && _qty(x.id!) != null)
            PcBilled(lineId: x.id, qty: _qty(x.id!), price: _parse(_prices[x.id]!.text), orderPrice: _orderPrice[x.id]),
        ..._stray,
      ];

  (String, Uint8List)? _invoiceFile;
  (String, Uint8List)? _paymentFile;
  bool _saving = false;

  /// What the AI read and filled in (0284): marked until a person changes it.
  final _byAi = <String>{};

  @override
  void dispose() {
    for (final c in [_no, _amount, _paidAmount, _note, ..._prices.values, ..._billed.values]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The bill chosen (picked or dropped): kept, its name read, then read by
  /// the AI at once — its number, amount, day and unit prices filled in, to
  /// put right by hand where the AI was wrong.
  Future<void> _takeBill((String, Uint8List) f) async {
    setState(() {
      _invoiceFile = f;
      _fromName(f.$1, bill: true);
    });
    final got = await pcReadBytes(context, ref, PcStepKind.invoice, f.$1, f.$2);
    if (got == null || !mounted) return;
    var n = 0;
    setState(() {
      if (got.read.invoiceNo != null) {
        _no.text = got.read.invoiceNo!;
        _byAi.add('no');
      }
      if (got.read.amount != null) {
        _amount.text = _num(got.read.amount);
        _byAi.add('amount');
      }
      if (got.read.docDate != null) {
        _invoicedAt = got.read.docDate;
        _byAi.add('at');
      }
      if (got.read.lines.isNotEmpty) {
        // This paper's counts, in place of an earlier reading's.
        for (final c in _billed.values) {
          c.clear();
        }
        _mixed.clear();
        _stray = [];
        _freight = got.read.freight;
        _carryOver = got.read.carryOver;
      }
      final priced = <int>{};
      int? countIn(PcLine x) => x.confirmed ?? x.delivered ?? x.wished;
      final places = pcPlaceRows(widget.pcCase.lines, got.read.lines,
          counts: [for (final x in got.read.lines) countIn(x)], asked: (c) => c.delivered ?? c.confirmed);
      for (final (i, x) in got.read.lines.indexed) {
        final id = places[i]?.lineId;
        final q = countIn(x);
        if (id == null) {
          _stray.add(PcBilled(qty: q, price: x.unitPrice, code: x.productCode, jan: x.janCode, name: x.name));
          continue;
        }
        // One product on several rows (a delivery note each): added up.
        if (q != null) _billed[id]!.text = '${(_qty(id) ?? 0) + q}';
        if (x.unitPrice == null) continue;
        if (!priced.add(id)) {
          if (_parse(_prices[id]!.text) != x.unitPrice) _mixed.add(id);
          continue;
        }
        _prices[id]!.text = _num(x.unitPrice);
        n++;
      }
    });
    pcToast(context, AppLocalizations.of(context).pcInvoiceRead(n));
  }

  /// The transfer slip chosen: kept, and read by the AI for the amount paid
  /// and the day (the slip's total and date).
  Future<void> _takePayment((String, Uint8List) f) async {
    setState(() {
      _paymentFile = f;
      _fromName(f.$1, bill: false);
    });
    // The slip's own text first (振込金額, not the total with the fee), else the AI.
    final got = await pcReadTransfer(context, ref, f.$1, f.$2);
    if (got == null || !mounted) return;
    setState(() {
      if (got.amount != null) {
        _paidAmount.text = _num(got.amount);
        _byAi.add('paid');
      }
      if (got.day != null) {
        _paidAt = got.day;
        _byAi.add('paidAt');
      }
    });
    pcToast(context, AppLocalizations.of(context).ivPaymentRead);
  }

  /// 支払いは後で: the bill recorded with no payment — shown as 未払い in the
  /// order list until it is paid.
  Future<void> _payLater() async {
    setState(() {
      _paidAt = null;
      _paidAmount.clear();
      _paymentFile = null;
    });
    await _save();
  }

  /// A bill or a transfer chosen: what its name gives (the amount, the day)
  /// fills what is still empty.
  void _fromName(String name, {required bool bill}) {
    final n = parseDocName(name);
    if (n.amount == null && n.date == null) return;
    final amount = bill ? _amount : _paidAmount;
    if (amount.text.trim().isEmpty && n.amount != null && !n.refund) amount.text = _num(n.amount!.abs());
    if (n.date != null) {
      if (bill && (widget.invoice?.invoicedAt == null)) _invoicedAt = n.date;
      if (!bill && _paidAt == null) _paidAt = n.date;
    }
  }

  List<PcNameNote> _nameNotes(AppLocalizations l) {
    final bill = _invoiceFile?.$1 ?? widget.invoice?.invoiceFileName;
    final pay = _paymentFile?.$1 ?? widget.invoice?.paymentFileName;
    if (bill == null && pay == null) return const [];
    return pcBillNameNotes(l,
        bill: bill == null ? null : parseDocName(bill),
        transfer: pay == null ? null : parseDocName(pay),
        billed: _parse(_amount.text),
        paid: _parse(_paidAmount.text),
        supplier: widget.pcCase.supplierName);
  }

  Future<(String, Uint8List)?> _pick() async {
    final r = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: pcFileExtensions);
    final f = r?.files.firstOrNull;
    return f?.bytes == null ? null : (f!.name, f.bytes!);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final repo = ref.read(procurementRepositoryProvider);
    final id = await pcRun(
        context,
        repo.saveInvoice(widget.pcCase.id, {
          if (widget.invoice != null) 'id': widget.invoice!.id,
          'invoice_no': _no.text.trim(),
          'invoiced_at': _invoicedAt?.toUtc().toIso8601String(),
          'amount': _parse(_amount.text),
          'paid_at': _paidAt?.toUtc().toIso8601String(),
          'paid_amount': _parse(_paidAmount.text),
          'note': _note.text.trim(),
          if (_hasBill || _kept != null)
            'reading': _hasBill ? PcBillReading(lines: _bill, freight: _freight, carryOver: _carryOver).toJson() : null,
          'lines': [
            for (final x in widget.pcCase.lines)
              if (x.id != null && _parse(_prices[x.id]!.text) != x.unitPrice && _parse(_prices[x.id]!.text) != null)
                {'line_id': x.id, 'unit_price': _parse(_prices[x.id]!.text)},
          ],
        }));
    if (id != null) {
      if (_invoiceFile != null) await repo.attachInvoiceFile(widget.pcCase.id, id, 'invoice', _invoiceFile!.$1, _invoiceFile!.$2);
      if (_paymentFile != null) await repo.attachInvoiceFile(widget.pcCase.id, id, 'payment', _paymentFile!.$1, _paymentFile!.$2);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (id != null) Navigator.of(context).pop(true);
  }

  /// What is open of the parts folded above the table.
  String? _panel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    // By what the bill counts; with no bill read, by what was ordered.
    final bill = _bill;
    var total = 0.0, unpriced = 0;
    if (_hasBill) {
      for (final x in bill) {
        if (x.price == null && (x.qty ?? 0) > 0) unpriced++;
        total += (x.price ?? 0) * (x.qty ?? 0);
      }
    } else {
      for (final x in widget.pcCase.lines) {
        final p = x.id == null ? null : _parse(_prices[x.id]!.text);
        final q = x.confirmed ?? x.reply ?? x.availableQty ?? x.wished;
        total += p == null || q == null ? 0 : p * q;
      }
    }
    final except = (_freight ?? 0) + (_carryOver ?? 0);
    final asked = _parse(_amount.text);
    final goods = asked == null ? null : asked - except;
    final rows = pcBillRows(widget.pcCase, bill, invoiceId: widget.invoice?.id);
    final fitOff = pcTaxFit(goods, total) == PcTaxFit.off;
    final reds = rows.where((r) => r.isRed).length + _mixed.length;
    bool any(PcBillFlag f) => rows.any((r) => r.flags.contains(f));
    final amber = Colors.amber.shade800;
    final sums = [
      if (!_hasBill) (l.bmWait, t.colorScheme.onSurfaceVariant, Icons.info_outline),
      if (reds > 0) (l.bmSumRed('$reds'), t.colorScheme.error, Icons.error_outline),
      if (fitOff) (l.bmSumAmount, t.colorScheme.error, Icons.error_outline),
      if (_hasBill && any(PcBillFlag.early)) (l.bmSumEarly, amber, Icons.schedule),
      if (_hasBill && any(PcBillFlag.less)) (l.bmSumLess, amber, Icons.schedule),
      if (_hasBill && reds == 0 && !fitOff && !any(PcBillFlag.early) && !any(PcBillFlag.less))
        (l.bmSumOk, t.colorScheme.primary, Icons.check_circle_outline),
    ];
    InputDecoration aiDeco(String label, String k) => InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: _byAi.contains(k),
          fillColor: _byAi.contains(k) ? const Color(0x55FFD54F) : null,
          helperText: _byAi.contains(k) ? l.ivByAi : null,
        );
    Widget when(String label, DateTime? at, ValueChanged<DateTime?> set, {Key? key, String? ai}) => SizedBox(
          width: 240,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              filled: ai != null && _byAi.contains(ai),
              fillColor: ai != null && _byAi.contains(ai) ? const Color(0x55FFD54F) : null,
              helperText: ai != null && _byAi.contains(ai) ? l.ivByAi : null,
              suffixIcon: at == null ? null : IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => set(null)),
            ),
            child: InkWell(
              key: key,
              onTap: () async {
                final d = await pickDayTime(context, at ?? DateTime.now());
                if (d != null) set(d);
              },
              child: Text(at == null ? l.pcNotYet : fmtAt(at)),
            ),
          ),
        );
    Widget fileRow(String label, String? kept, (String, Uint8List)? chosen, VoidCallback onPick,
            {VoidCallback? onRead, String readKey = 'invoice-read', Key? key}) =>
        Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(width: 120, child: Text(label, style: t.textTheme.labelLarge)),
          Text(chosen?.$1 ?? kept ?? l.pcNoFile, style: t.textTheme.bodySmall),
          OutlinedButton.icon(key: key, onPressed: onPick, icon: const Icon(Icons.attach_file, size: 18), label: Text(l.ivChooseAndRead)),
          if (onRead != null)
            TextButton.icon(
              key: ValueKey(readKey),
              onPressed: onRead,
              icon: const Icon(Icons.document_scanner_outlined, size: 18),
              label: Text(l.ivReadAgain),
            ),
        ]);
    Future<void> takeBill() async {
      final f = await _pick();
      if (f != null) await _takeBill(f);
    }
    // Bills for several orders: on the supplier's bill (0294).
    final many = Card(
          key: const ValueKey('invoice-many'),
          child: ListTile(
            dense: true,
            leading: Icon(Icons.info_outline, color: t.colorScheme.primary),
            title: Text(l.blManyOrders),
            trailing: TextButton(
              key: const ValueKey('invoice-to-bills'),
              onPressed: () => context.go(AppRoutes.billNew),
              child: Text(l.blNew),
            ),
          ),
        );
    final billForm = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 12, runSpacing: 12, children: [
              when(l.pcInvoicedAt, _invoicedAt, (d) => setState(() {
                    _invoicedAt = d;
                    _byAi.remove('at');
                  }), key: const ValueKey('invoice-at'), ai: 'at'),
              SizedBox(
                width: 200,
                child: TextField(
                  key: const ValueKey('invoice-no'),
                  controller: _no,
                  onChanged: (_) => setState(() => _byAi.remove('no')),
                  decoration: aiDeco(l.pcInvoiceNo, 'no'),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextField(
                  key: const ValueKey('invoice-amount'),
                  controller: _amount,
                  onChanged: (_) => setState(() => _byAi.remove('amount')),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                  decoration: aiDeco(l.pcInvoiceAmount, 'amount'),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            fileRow(l.pcInvoiceFile, widget.invoice?.invoiceFileName, _invoiceFile, () async {
              final f = await _pick();
              if (f != null) await _takeBill(f);
            }, onRead: _invoiceFile == null ? null : () => _takeBill(_invoiceFile!), key: const ValueKey('invoice-file')),
            Text(l.ivAutoRead, style: t.textTheme.bodySmall),
            if ((_invoiceFile?.$1 ?? widget.invoice?.invoiceFileName) case final name?) PcNameNotes(parseDocName(name), const []),
          ]);
    final result = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (text, color, icon) in sums)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700))),
                ]),
              ),
            if (total > 0 && asked != null) pcTaxFitText(context, goods, total, key: const ValueKey('bill-fit'), unpriced: unpriced),
            if (except != 0) Text(l.bmExcept(fmtMoney(except)), style: t.textTheme.bodySmall),
            if (_hasBill) Text(l.bmHelp, style: t.textTheme.bodySmall),
    ]);
    final table = PcBillMatchTable(
              fills: true,
              rows: rows,
              qty: _billed,
              price: _prices,
              mixed: _mixed,
              onChanged: (id, {required price}) => setState(() {
                if (price) _mixed.remove(id);
              }),
              onCountAs: (b, x) => setState(() {
                _stray = [for (final s in _stray) if (!identical(s, b)) s];
                if (b.qty != null) _billed[x.id!]!.text = '${b.qty}';
                if (b.price != null) _prices[x.id!]!.text = _num(b.price);
              }),
              onTakeOff: (b) => setState(() => _stray = [for (final s in _stray) if (!identical(s, b)) s]),
            );
    final pay = FileDropTarget(
      key: const ValueKey('payment-drop'),
      label: l.dropSlip,
      extensions: pcFileExtensions,
      onFile: (name, bytes) => _takePayment((name, bytes)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 12, runSpacing: 12, children: [
              when(l.pcPaidAt, _paidAt, (d) => setState(() {
                    _paidAt = d;
                    _byAi.remove('paidAt');
                  }), key: const ValueKey('paid-at'), ai: 'paidAt'),
              SizedBox(
                width: 200,
                child: TextField(
                  key: const ValueKey('paid-amount'),
                  controller: _paidAmount,
                  onChanged: (_) => setState(() => _byAi.remove('paid')),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                  decoration: aiDeco(l.pcPaidAmount, 'paid'),
                ),
              ),
              if (_amount.text.isNotEmpty)
                TextButton(
                  onPressed: () => setState(() {
                    _paidAmount.text = _amount.text;
                    _paidAt ??= DateTime.now();
                  }),
                  child: Text(l.pcPaidInFull),
                ),
            ]),
            const SizedBox(height: 12),
            fileRow(l.pcPaymentFile, widget.invoice?.paymentFileName, _paymentFile, () async {
              final f = await _pick();
              if (f != null) await _takePayment(f);
            }, onRead: _paymentFile == null ? null : () => _takePayment(_paymentFile!), readKey: 'payment-read', key: const ValueKey('payment-file')),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              OutlinedButton.icon(
                key: const ValueKey('pay-later'),
                onPressed: _saving ? null : _payLater,
                icon: const Icon(Icons.schedule, size: 18),
                label: Text(l.ivPayLater),
              ),
              Text(l.ivPayLaterHelp, style: t.textTheme.bodySmall),
            ]),
            // The bill and the transfer by their names: one deal, as entered.
            if (_nameNotes(l).isNotEmpty || (_paymentFile?.$1 ?? widget.invoice?.paymentFileName) != null)
              PcNameNotes(parseDocName(_paymentFile?.$1 ?? widget.invoice?.paymentFileName ?? ''), _nameNotes(l)),
            const SizedBox(height: 12),
            SizedBox(
              width: 480,
              child: TextField(controller: _note, decoration: InputDecoration(labelText: l.pcNote, border: const OutlineInputBorder())),
            ),
          ]),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.pcCase.caseNo} · ${l.pcStepInvoice}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              key: const ValueKey('invoice-save'),
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check),
              label: Text(l.pcRecord),
            ),
          ),
        ],
      ),
      body: FileDropTarget(
        key: const ValueKey('invoice-drop'),
        label: l.dropBill,
        extensions: pcFileExtensions,
        onFile: (name, bytes) => _takeBill((name, bytes)),
        child: TableFirst(
          key: const ValueKey('bill-match'),
          title: '${l.bmTitle} · ${l.pcLinesTotal(fmtMoney(total))}',
          trailing: FilledButton.tonalIcon(
            key: const ValueKey('invoice-read-first'),
            onPressed: takeBill,
            icon: const Icon(Icons.document_scanner_outlined, size: 18),
            label: Text(l.fdReadBill),
          ),
          // What the match says, in one line; the rest in its part below.
          note: Row(children: [
            Icon(sums.first.$3, size: 20, color: sums.first.$2),
            const SizedBox(width: 8),
            Expanded(
              child: Text(sums.first.$1,
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: sums.first.$2, fontWeight: FontWeight.w700)),
            ),
          ]),
          open: _panel,
          onOpen: (v) => setState(() => _panel = v),
          items: [
            if (_hasBill || except != 0 || (total > 0 && asked != null))
              FoldItem('result', l.fdResult, sums.first.$3, result, color: sums.first.$2),
            FoldItem(
                'bill',
                [
                  l.fdBill,
                  if (_no.text.trim().isNotEmpty) _no.text.trim(),
                  if (asked != null) '¥${fmtMoney(asked)}',
                ].join('  '),
                Icons.receipt_long_outlined,
                billForm,
                color: const {'at', 'no', 'amount'}.any(_byAi.contains) ? amber : null),
            FoldItem('pay', _paidAt == null ? l.fdPayNot : l.fdPaid(fmtDay(_paidAt)), Icons.payments_outlined, pay,
                color: const {'paidAt', 'paid'}.any(_byAi.contains) ? amber : null),
            FoldItem('many', l.fdMany, Icons.info_outline, many),
          ],
          table: table,
        ),
      ),
    );
  }
}
