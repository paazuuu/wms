import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../masters/data/masters_repository.dart';
import '../data/doc_name.dart';
import '../data/procurement_repository.dart';
import '../domain/double_pay.dart';
import '../domain/money_flow.dart';
import 'bill_screen.dart';
import 'pc_file_read.dart';
import 'pc_ui.dart';
import 'transfer_read.dart';

/// お金の流れ (0314): the transfers, the bills, the orders they are of.
final pcMoneyFlowProvider = FutureProvider.autoDispose<PcMoneyFlow>((ref) async {
  final r = await ref.watch(procurementRepositoryProvider).moneyFlow();
  return r.when(success: (d) => d, failure: (f) => throw f.message);
});

String _iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void _refresh(WidgetRef ref) {
  ref.invalidate(pcMoneyFlowProvider);
  ref.invalidate(pcBillsProvider);
  ref.invalidate(pcOrdersProvider);
}

/// A transfer kept with what it paid. One of the same day and sum kept
/// already is asked about first; its id, or null.
Future<int?> pcSaveTransfer(BuildContext context, WidgetRef ref, Map<String, dynamic> p, {String? fileName, Uint8List? bytes}) async {
  final repo = ref.read(procurementRepositoryProvider);
  final r = await repo.transferSave(p, fileName: fileName, bytes: bytes);
  if (!context.mounted) return null;
  if (r is ApiFailure<int> && r.message.contains('pc_transfer_twice')) {
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        key: const ValueKey('mf-twice'),
        content: Text(l.mfTwiceAsk),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.pcCancel)),
          FilledButton(key: const ValueKey('mf-twice-yes'), onPressed: () => Navigator.pop(c, true), child: Text(l.mfTwiceYes)),
        ],
      ),
    );
    if (yes != true || !context.mounted) return null;
    final id = await pcRun(context, repo.transferSave({...p, 'again': true}, fileName: fileName, bytes: bytes));
    if (id != null) _refresh(ref);
    return id;
  }
  final id = await pcRun(context, Future.value(r));
  if (id != null) _refresh(ref);
  return id;
}

/// A transfer put in ([file]: its slip), or [transfer]'s bills chosen
/// again. True when it was kept; each bill it paid is then checked (0303).
Future<bool> pcOpenTransfer(BuildContext context, WidgetRef ref, {(String, Uint8List)? file, PcFlowTransfer? transfer}) async {
  final paid = await showDialog<List<int>>(
      context: context, barrierDismissible: false, builder: (_) => PcTransferDialog(file: file, transfer: transfer));
  if (paid == null) return false;
  for (final id in paid) {
    if (!context.mounted) break;
    await pcCheckBill(context, ref, id);
  }
  return true;
}

/// One transfer: its slip, sum and day, and every set of unpaid bills that
/// comes to it. One set is chosen as it is; of several a person says which.
/// Gives the suppliers' bills it paid.
class PcTransferDialog extends ConsumerStatefulWidget {
  const PcTransferDialog({super.key, this.file, this.transfer});

  final (String, Uint8List)? file;
  final PcFlowTransfer? transfer;

  @override
  ConsumerState<PcTransferDialog> createState() => _PcTransferDialogState();
}

class _PcTransferDialogState extends ConsumerState<PcTransferDialog> {
  static const _most = 8;

  late DateTime _on = widget.transfer?.paidOn ?? DateTime.now();
  late final _amount = TextEditingController(text: _num(widget.transfer?.amount));
  late int? _supplier = widget.transfer?.supplierId;
  String? _name;
  Uint8List? _bytes;
  List<PcMark> _marks = const [];
  bool _fromText = false, _refund = false, _busy = false, _ready = false;

  PcMoneyFlow _flow = const PcMoneyFlow();
  List<PcFlowBill> _open = const [];
  List<List<PcFlowBill>> _fits = const [];
  final _chosen = <String>{};

  /// The bills were chosen by the person: not chosen again for them.
  bool _byHand = false;

  static String _num(double? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.toInt()}' : '$v');
  double? get _sum => double.tryParse(_amount.text.replaceAll(RegExp(r'[,，¥￥円\s]'), ''));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _load();
      if (widget.file case final f? when mounted) await _slip(f.$1, f.$2);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final got = await pcRun(context, ref.read(procurementRepositoryProvider).moneyFlow());
    if (!mounted) return;
    // Its own part taken back first: what it paid can be chosen again.
    final mine = {for (final (k, a) in widget.transfer?.items ?? const <(String, double)>[]) k: a};
    _flow = got ?? const PcMoneyFlow();
    _open = PcMoneyFlow(bills: [for (final b in _flow.bills) mine[b.key] == null ? b : b.less(mine[b.key]!)]).open;
    if (mine.isNotEmpty) {
      _chosen.addAll(mine.keys);
      _byHand = true;
    }
    setState(() {
      _ready = true;
      _fit();
    });
  }

  void _fit() {
    final sum = _sum;
    _fits = sum == null || sum <= 0 ? const [] : pcTransferFits(sum, _open, supplierId: _supplier, day: _on);
    if (_byHand) return;
    _chosen.clear();
    if (_fits.length == 1) _chosen.addAll([for (final b in _fits.first) b.key]);
  }

  Future<void> _slip(String name, Uint8List bytes) async {
    final n = parseDocName(name);
    setState(() {
      _name = name;
      _bytes = bytes;
      _refund = n.refund;
      if (n.amount != null && !n.refund) _amount.text = _num(n.amount);
      if (n.date != null) _on = n.date!;
      _fit();
    });
    final guess = await ref.read(procurementRepositoryProvider).supplierGuess(name, null);
    if (!mounted) return;
    if (guess case ApiSuccess(:final data) when data.best != null && _supplier == null) {
      final known = ref.read(suppliersProvider).valueOrNull ?? const <Named>[];
      if (known.any((s) => s.id == data.best!.id)) {
        setState(() {
          _supplier = data.best!.id;
          _fit();
        });
      }
    }
    final got = await pcReadTransfer(context, ref, name, bytes);
    if (got == null || !mounted) return;
    setState(() {
      if (got.amount != null && !_refund) _amount.text = _num(got.amount);
      if (got.day != null) _on = got.day!;
      _fromText = got.fromText;
      _marks = got.marks;
      _fit();
    });
  }

  List<(PcFlowBill, double)> get _parts => pcSpread(_sum ?? 0, [for (final b in _open) if (_chosen.contains(b.key)) b]);

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final sum = _sum;
    if (sum == null || sum <= 0) return pcToast(context, l.mfErrAmountDay);
    final parts = _parts;
    final items = [for (final (b, a) in parts) b.toItem(a)];
    setState(() => _busy = true);
    final bool ok;
    if (widget.transfer case final t?) {
      ok = await pcRun(context, ref.read(procurementRepositoryProvider).transferItems(t.id, items)) == true;
      if (ok) _refresh(ref);
    } else {
      ok = await pcSaveTransfer(
              context,
              ref,
              {
                'supplier_id': _supplier ?? parts.firstOrNull?.$1.supplierId,
                'supplier_name': parts.firstOrNull?.$1.supplierName ?? (_name == null ? null : parseDocName(_name!).partner),
                'paid_on': _iso(_on),
                'amount': sum,
                if (_marks.isNotEmpty) 'marks': [for (final m in _marks) m.toJson()],
                'items': items,
              },
              fileName: _name,
              bytes: _bytes) !=
          null;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    pcToast(context, l.mfRecorded(fmtMoney(sum)));
    Navigator.of(context).pop([for (final (b, _) in parts) if (!b.onCase) b.id]);
  }

  String _orders(AppLocalizations l, Iterable<PcFlowBill> bs) =>
      l.mfOrdersOf({for (final b in bs) for (final o in b.orders) o.label}.join('、'));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final amber = Colors.amber.shade800;
    final small = t.textTheme.bodySmall;
    final suppliers = ref.watch(suppliersProvider).valueOrNull ?? const <Named>[];
    final sum = _sum;
    final fixed = widget.transfer != null;
    final parts = _parts;
    final left = (sum ?? 0) - parts.fold(0.0, (a, x) => a + x.$2);
    final same = sum == null ? null : _flow.same(sum, _on, fileName: _name, supplierId: _supplier, except: widget.transfer?.id);
    final byHand = [for (final b in _open) if (_supplier == null || b.supplierId == _supplier) b];
    return AlertDialog(
      key: const ValueKey('mf-dialog'),
      title: Text(fixed ? l.mfRechoose : l.mfAdd),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (!fixed) ...[
              OutlinedButton.icon(
                key: const ValueKey('mf-file'),
                onPressed: _busy
                    ? null
                    : () async {
                        final f = await pcPickFile();
                        if (f != null && mounted) await _slip(f.$1, f.$2);
                      },
                icon: const Icon(Icons.upload_file, size: 18),
                label: Text(_name ?? l.mfPick, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(height: 12),
            ],
            Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
              SizedBox(
                width: 180,
                child: TextField(
                  key: const ValueKey('mf-amount'),
                  controller: _amount,
                  enabled: !fixed,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(_fit),
                  decoration: InputDecoration(labelText: l.mfAmount, prefixText: '¥ ', border: const OutlineInputBorder()),
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey('mf-day'),
                onPressed: fixed
                    ? null
                    : () async {
                        final d = await showDatePicker(
                            context: context, initialDate: _on, firstDate: DateTime(2020), lastDate: DateTime.now().add(const Duration(days: 60)));
                        if (d == null) return;
                        setState(() {
                          _on = d;
                          _fit();
                        });
                      },
                icon: const Icon(Icons.event, size: 18),
                label: Text('${l.mfDay} ${fmtDay(_on)}'),
              ),
              SizedBox(
                width: 260,
                child: DropdownButtonFormField<int?>(
                  key: ValueKey('mf-supplier-$_supplier-${suppliers.length}'),
                  initialValue: suppliers.any((s) => s.id == _supplier) ? _supplier : null,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.ibxSupplier, border: const OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.mfAnySupplier)),
                    for (final s in suppliers) DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: fixed
                      ? null
                      : (v) => setState(() {
                            _supplier = v;
                            _byHand = false;
                            _fit();
                          }),
                ),
              ),
            ]),
            if (_fromText) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.blFromText, style: small)),
            if (_refund)
              Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.mfRefund, key: const ValueKey('mf-refund'), style: TextStyle(color: amber))),
            if (same != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l.mfTwiceNote, key: const ValueKey('mf-same'), style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w600))),
            const Divider(height: 28),
            Text(l.mfWhich, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            if (!_ready)
              const LinearProgressIndicator()
            else ...[
              if (sum != null && sum > 0)
                Text(_fits.isEmpty ? l.mfNoFit : (_fits.length == 1 ? l.mfOneFit : l.mfManyFits('${_fits.length}')),
                    key: ValueKey(_fits.isEmpty ? 'mf-no-fit' : (_fits.length == 1 ? 'mf-one-fit' : 'mf-many-fits')),
                    style: TextStyle(color: _fits.length == 1 ? t.colorScheme.primary : amber, fontWeight: FontWeight.w600)),
              for (final (i, fit) in _fits.take(_most).indexed)
                () {
                  final on = _chosen.length == fit.length && fit.every((b) => _chosen.contains(b.key));
                  return ListTile(
                    key: ValueKey('mf-fit-$i'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    selected: on,
                    leading: Icon(on ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                    title: Text([for (final b in fit) '${b.label} ¥${fmtMoney(b.rest)}'].join(' ＋ ')),
                    subtitle: Text([
                      if (fit.first.supplierName != null) fit.first.supplierName!,
                      [for (final b in fit) if (b.day != null) fmtDay(b.day)].join('、'),
                      if (fit.any((b) => b.orders.isNotEmpty)) _orders(l, fit),
                    ].join(' · ')),
                    onTap: () => setState(() {
                      _byHand = true;
                      _chosen
                        ..clear()
                        ..addAll([for (final b in fit) b.key]);
                    }),
                  );
                }(),
              if (_fits.length > _most) Text(l.mfFitsShown('$_most'), style: small),
              if (byHand.isNotEmpty)
                ExpansionTile(
                  key: ValueKey('mf-by-hand-${_fits.isEmpty}'),
                  initiallyExpanded: _fits.isEmpty,
                  tilePadding: EdgeInsets.zero,
                  title: Text(l.mfByHand('${byHand.length}'), style: t.textTheme.bodyMedium),
                  children: [
                    for (final b in byHand.take(60))
                      CheckboxListTile(
                        key: ValueKey('mf-bill-${b.key}'),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _chosen.contains(b.key),
                        title: Text('${b.label}  ¥${fmtMoney(b.rest)}'),
                        subtitle: Text([
                          if (b.supplierName != null) b.supplierName!,
                          if (b.day != null) fmtDay(b.day),
                          if (b.orders.isNotEmpty) _orders(l, [b]),
                        ].join(' · ')),
                        onChanged: (v) => setState(() {
                          _byHand = true;
                          if (v == true) {
                            // One transfer goes to one supplier.
                            _chosen.removeWhere((k) => _open.any((x) => x.key == k && x.supplierId != b.supplierId));
                            _chosen.add(b.key);
                          } else {
                            _chosen.remove(b.key);
                          }
                        }),
                      ),
                  ],
                ),
              for (final (b, a) in parts) Text(l.mfSpread(b.label, fmtMoney(a)), key: ValueKey('mf-part-${b.key}'), style: small),
              if (sum != null && left > 1)
                Text(l.mfLeft(fmtMoney(left)), key: const ValueKey('mf-left'), style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w600)),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('mf-save'),
          onPressed: _busy || !_ready || sum == null || sum <= 0 ? null : _save,
          child: Text(_chosen.isEmpty ? l.mfKeepNoBill : l.mfRecord),
        ),
      ],
    );
  }
}
