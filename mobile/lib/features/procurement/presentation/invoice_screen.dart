
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../data/doc_name.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'name_checks.dart';
import 'pc_file_read.dart';
import 'pc_ui.dart';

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
  (String, Uint8List)? _invoiceFile;
  (String, Uint8List)? _paymentFile;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_no, _amount, _paidAmount, _note, ..._prices.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _readInvoice() async {
    final got = await pcPickAndRead(context, ref, PcStepKind.invoice);
    if (got == null || !mounted) return;
    var n = 0;
    setState(() {
      _invoiceFile = (got.name, got.bytes);
      _fromName(got.name, bill: true);
      if (got.read.invoiceNo != null) _no.text = got.read.invoiceNo!;
      if (got.read.amount != null) _amount.text = _num(got.read.amount);
      if (got.read.docDate != null) _invoicedAt = got.read.docDate;
      for (final x in got.read.lines) {
        final m = pcMatch(widget.pcCase.lines, x);
        if (m == null || x.unitPrice == null) continue;
        _prices[m.line.id!]?.text = _num(x.unitPrice);
        n++;
      }
    });
    pcToast(context, AppLocalizations.of(context).pcInvoiceRead(n));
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final total = widget.pcCase.lines.fold<double>(0, (a, x) {
      final p = x.id == null ? null : _parse(_prices[x.id]!.text);
      final q = x.confirmed ?? x.reply ?? x.availableQty ?? x.wished;
      return a + (p == null || q == null ? 0 : p * q);
    });
    Widget when(String label, DateTime? at, ValueChanged<DateTime?> set, {Key? key}) => SizedBox(
          width: 240,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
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
    Widget fileRow(String label, String? kept, (String, Uint8List)? chosen, VoidCallback onPick, {VoidCallback? onRead, Key? key}) =>
        Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(width: 120, child: Text(label, style: t.textTheme.labelLarge)),
          Text(chosen?.$1 ?? kept ?? l.pcNoFile, style: t.textTheme.bodySmall),
          OutlinedButton.icon(key: key, onPressed: onPick, icon: const Icon(Icons.attach_file, size: 18), label: Text(l.pcChooseFile)),
          if (onRead != null)
            OutlinedButton.icon(
              key: const ValueKey('invoice-read'),
              onPressed: onRead,
              icon: const Icon(Icons.document_scanner_outlined, size: 18),
              label: Text(l.pcReadInvoice),
            ),
        ]);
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
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PcSection(
          title: l.pcInvoiceSection,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 12, runSpacing: 12, children: [
              when(l.pcInvoicedAt, _invoicedAt, (d) => setState(() => _invoicedAt = d), key: const ValueKey('invoice-at')),
              SizedBox(
                width: 200,
                child: TextField(
                  key: const ValueKey('invoice-no'),
                  controller: _no,
                  decoration: InputDecoration(labelText: l.pcInvoiceNo, border: const OutlineInputBorder()),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextField(
                  key: const ValueKey('invoice-amount'),
                  controller: _amount,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                  decoration: InputDecoration(labelText: l.pcInvoiceAmount, border: const OutlineInputBorder()),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            fileRow(l.pcInvoiceFile, widget.invoice?.invoiceFileName, _invoiceFile, () async {
              final f = await _pick();
              if (f != null) {
                setState(() {
                  _invoiceFile = f;
                  _fromName(f.$1, bill: true);
                });
              }
            }, onRead: _readInvoice, key: const ValueKey('invoice-file')),
            if ((_invoiceFile?.$1 ?? widget.invoice?.invoiceFileName) case final name?) PcNameNotes(parseDocName(name), const []),
          ]),
        ),
        const SizedBox(height: 16),
        PcSection(
          title: l.pcPaymentSection,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 12, runSpacing: 12, children: [
              when(l.pcPaidAt, _paidAt, (d) => setState(() => _paidAt = d), key: const ValueKey('paid-at')),
              SizedBox(
                width: 200,
                child: TextField(
                  key: const ValueKey('paid-amount'),
                  controller: _paidAmount,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                  decoration: InputDecoration(labelText: l.pcPaidAmount, border: const OutlineInputBorder()),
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
              if (f != null) {
                setState(() {
                  _paymentFile = f;
                  _fromName(f.$1, bill: false);
                });
              }
            }, key: const ValueKey('payment-file')),
            // The bill and the transfer by their names: one deal, as entered.
            if (_nameNotes(l).isNotEmpty || (_paymentFile?.$1 ?? widget.invoice?.paymentFileName) != null)
              PcNameNotes(parseDocName(_paymentFile?.$1 ?? widget.invoice?.paymentFileName ?? ''), _nameNotes(l)),
            const SizedBox(height: 12),
            SizedBox(
              width: 480,
              child: TextField(controller: _note, decoration: InputDecoration(labelText: l.pcNote, border: const OutlineInputBorder())),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        PcSection(
          title: '${l.pcUnitPrices} · ${l.pcLinesTotal(fmtMoney(total))}',
          child: Column(children: [
            for (final x in widget.pcCase.lines)
              if (x.id != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    SizedBox(width: 32, child: Text('${x.lineNo}', style: t.textTheme.bodySmall)),
                    Expanded(
                      child: Text([x.label, if (x.productCode != null) x.productCode!].join(' · '),
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text('× ${fmtQty(x.confirmed ?? x.reply ?? x.availableQty ?? x.wished)}', textAlign: TextAlign.end),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        key: ValueKey('price-${x.id}'),
                        controller: _prices[x.id],
                        textAlign: TextAlign.end,
                        onChanged: (_) => setState(() {}),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                        decoration: InputDecoration(isDense: true, hintText: l.pcColUnitPrice, border: const OutlineInputBorder()),
                      ),
                    ),
                  ]),
                ),
          ]),
        ),
      ]),
    );
  }
}
