import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_result.dart';
import '../../../core/export/xlsx.dart' show XlsxSheetRows;
import '../data/file_rows.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/file_drop.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/pdf_text.dart';
import '../../masters/data/masters_repository.dart';
import '../data/doc_name.dart';
import '../data/procurement_repository.dart';
import '../domain/inbox.dart';
import '../domain/order.dart';
import '../domain/procurement.dart';
import '../domain/transfer.dart';
import 'bill_screen.dart';
import 'order_fill.dart';
import 'order_new_screen.dart';
import 'pc_file_read.dart';
import 'pc_ui.dart';
import 'receipt_screen.dart';
import 'step_screen.dart';
import 'transfer_dialog.dart';

/// A file put in: where it seems to go, and — once recorded — where it is.
class PcInboxItem {
  PcInboxItem(this.id, this.name, this.bytes) : says = parseDocName(name);

  final int id;
  final String name;

  /// Let go once recorded.
  Uint8List bytes;
  final PcDocName says;
  PcInboxKind? kind;
  int? supplierId;

  /// Chosen by a person (null: the likeliest).
  int? caseId, shipmentId;
  bool sorting = true;
  String? doneAt;
}

/// The files put in and not taken off, kept while the app is open (the
/// screens that record them are gone to and come back from).
class PcInbox extends ChangeNotifier {
  final items = <PcInboxItem>[];
  int _next = 1;

  PcInboxItem add(String name, Uint8List bytes) {
    final x = PcInboxItem(_next++, name, bytes);
    items.add(x);
    notifyListeners();
    return x;
  }

  void change(PcInboxItem x, void Function() f) {
    f();
    notifyListeners();
  }

  void remove(bool Function(PcInboxItem) which) {
    items.removeWhere(which);
    notifyListeners();
  }
}

final pcInboxProvider = ChangeNotifierProvider<PcInbox>((ref) => PcInbox());

final _shipmentsProvider = FutureProvider.autoDispose<List<PcShipment>>((ref) async {
  final r = await ref.watch(procurementRepositoryProvider).shipments();
  return r.when(success: (d) => d, failure: (_) => const []);
});

/// The first words of a file as it is, for its kind: a sheet's first rows,
/// a PDF's first page. No AI. '' when it cannot be told here (a picture).
Future<String> pcFirstWords(String name, Uint8List bytes, {PdfTextReader? reader}) async {
  final ext = name.split('.').last.toLowerCase();
  try {
    switch (ext) {
      case 'xlsx' || 'xlsm':
        // The sheet that holds something, not a first one left empty (0328).
        final book = readBook(name, bytes);
        if (book == null || book.sheets.isEmpty) return '';
        final first = book.sheets[book.pick];
        String of(XlsxSheetRows s) => [for (final r in s.rows.take(40)) r.join(' ')].join('\n');
        // A PL and its INV in one book: the PL's own words told as well.
        final two = book.sheets.length == 2 ? book.sheets.where((s) => !identical(s, first)).map(of) : const <String>[];
        return [if (book.sheets.length > 1) first.name, of(first), ...two].join('\n');
      case 'csv' || 'tsv' || 'txt':
        final s = utf8.decode(bytes, allowMalformed: true);
        return s.length > 2000 ? s.substring(0, 2000) : s;
      case 'pdf':
        final r = reader ?? pdfTextReader();
        if (r == null) return '';
        try {
          await r.open(bytes);
          return pcTextLines(await r.page(1)).join('\n');
        } finally {
          await r.close();
        }
    }
  } catch (_) {
    // Not readable here: the person chooses its kind.
  }
  return '';
}

/// 書類を入れる（試験版, 0314）: any papers, any number, put in at one
/// place. Each is shown with its likely kind, supplier and order, which a
/// person can change; its one button opens the screen that reads and records
/// it — so nothing is read by the AI, or kept, before that.
class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  Future<void> _add(WidgetRef ref, List<(String, Uint8List)> files) async {
    final box = ref.read(pcInboxProvider);
    final repo = ref.read(procurementRepositoryProvider);
    final known = await ref.read(suppliersProvider.future);
    final items = [for (final (n, b) in files) box.add(n, b)];
    for (final x in items) {
      var kind = pcInboxKindOfName(x.name);
      kind ??= pcInboxKindOfText(await pcFirstWords(x.name, x.bytes));
      int? supplier;
      final g = await repo.supplierGuess(x.name, _sheetSupplier(x));
      if (g case ApiSuccess(:final data) when known.any((s) => s.id == data.best?.id)) supplier = data.best!.id;
      box.change(x, () {
        x
          ..kind ??= kind
          ..supplierId ??= supplier
          ..sorting = false;
      });
    }
  }

  static String? _sheetSupplier(PcInboxItem x) {
    if (!pcIsSheetFile(x.name)) return null;
    try {
      return pcSheetHead(x.bytes).supplier;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final box = ref.watch(pcInboxProvider);
    final edit = ref.watch(pcRightsProvider).edit;
    final left = box.items.where((x) => x.doneAt == null).length;
    return Scaffold(
      appBar: AppBar(title: Text(l.ibxNav), actions: [
        if (box.items.length > left)
          TextButton(key: const ValueKey('ibx-clear'), onPressed: () => box.remove((x) => x.doneAt != null), child: Text(l.ibxClearDone)),
        const SizedBox(width: 12),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.ibxTrial, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        if (edit)
          FileDropTarget(
            key: const ValueKey('ibx-drop'),
            extensions: pcFileExtensions,
            onFile: (name, bytes) => _add(ref, [(name, bytes)]),
            onFiles: (files) => _add(ref, [for (final f in files) (f.name, f.bytes)]),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: box.items.isEmpty ? 40 : 16, horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: t.colorScheme.primary, width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(children: [
                Text(l.ibxDrop, textAlign: TextAlign.center, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(l.ibxKinds, textAlign: TextAlign.center, style: t.textTheme.bodySmall),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const ValueKey('ibx-pick'),
                  onPressed: () async => _add(ref, await pcPickFiles()),
                  icon: const Icon(Icons.upload_file),
                  label: Text(l.ibxPick),
                ),
              ]),
            ),
          ),
        if (box.items.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l.ibxLeft('$left'), key: const ValueKey('ibx-left'), style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final x in box.items) _ItemCard(x, key: ValueKey('ibx-item-${x.id}')),
        ],
      ]),
    );
  }
}

String pcInboxKindLabel(AppLocalizations l, PcInboxKind k) => switch (k) {
      PcInboxKind.order => l.ibxOrder,
      PcInboxKind.answer => l.ibxAnswer,
      PcInboxKind.reply => l.ibxReply,
      PcInboxKind.confirm => l.ibxConfirm,
      PcInboxKind.delivery => l.ibxDelivery,
      PcInboxKind.bill => l.ibxBill,
      PcInboxKind.transfer => l.ibxTransfer,
      PcInboxKind.packing => l.ibxPl,
      PcInboxKind.invoice => l.ibxInv,
      PcInboxKind.permit => l.ibxPermit,
      PcInboxKind.bl => l.ibxBl,
    };

class _ItemCard extends ConsumerStatefulWidget {
  const _ItemCard(this.x, {super.key});

  final PcInboxItem x;

  @override
  ConsumerState<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends ConsumerState<_ItemCard> {
  bool _busy = false;

  PcInboxItem get x => widget.x;

  Future<void> _go({Named? supplier, PcInboxCase? to, int? shipment}) async {
    final repo = ref.read(procurementRepositoryProvider);
    final box = ref.read(pcInboxProvider);
    final nav = Navigator.of(context);
    final kind = x.kind!;
    final file = (x.name, x.bytes);
    String? at;
    setState(() => _busy = true);
    try {
      Future<String?> open(Widget w) => nav.push<String>(MaterialPageRoute(builder: (_) => w));
      switch (kind) {
        case PcInboxKind.order:
          at = await open(OrderNewScreen(start: file));
        case PcInboxKind.bill:
          at = await open(BillNewScreen(start: (name: x.name, bytes: x.bytes, supplier: supplier)));
        case PcInboxKind.delivery:
          at = await open(ReceiptNewScreen(start: (name: x.name, bytes: x.bytes, supplier: supplier)));
        case PcInboxKind.transfer:
          if (await pcOpenTransfer(context, ref, file: file)) at = AppRoutes.money;
        case PcInboxKind.answer || PcInboxKind.reply || PcInboxKind.confirm:
          final c = await pcRun(context, repo.get(to!.caseId));
          if (c == null) return;
          final ok = await nav.push<bool>(MaterialPageRoute(builder: (_) => StepScreen(pcCase: c, kind: kind.step!, start: file)));
          if (ok == true) {
            at = AppRoutes.order(to.orderId);
            ref.invalidate(pcOrdersProvider);
          }
        case PcInboxKind.packing || PcInboxKind.invoice || PcInboxKind.permit || PcInboxKind.bl:
          final v = await pcRun(context, repo.addDoc(PcDocOwner.shipment(shipment!), kind.docKind!, x.name, x.bytes));
          if (v != null) at = AppRoutes.shipment(shipment);
      }
    } finally {
      if (at != null) {
        box.change(x, () {
          x
            ..doneAt = at
            ..bytes = Uint8List(0);
        });
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final box = ref.watch(pcInboxProvider);
    final amber = TextStyle(color: Colors.amber.shade800);
    final done = x.doneAt != null;
    final suppliers = ref.watch(suppliersProvider).valueOrNull ?? const <Named>[];
    final supplier = suppliers.where((s) => s.id == x.supplierId).firstOrNull;
    final kind = x.kind;

    var cases = const <PcInboxCase>[];
    PcInboxCase? to;
    if (!done && kind != null && kind.onCase) {
      final rows = ref.watch(pcOrdersProvider(const PcFilter())).valueOrNull ?? const <PcOrderRow>[];
      cases = pcInboxCases(rows, kind, supplier: supplier?.name ?? x.says.partner, dates: x.says.dates);
      to = cases.where((c) => c.caseId == x.caseId).firstOrNull ?? cases.firstOrNull;
    }
    var ships = const <PcShipment>[];
    PcShipment? ship;
    if (!done && kind != null && kind.onShipment) {
      ships = ref.watch(_shipmentsProvider).valueOrNull ?? const [];
      ship = ships.where((s) => s.id == x.shipmentId).firstOrNull ?? ships.firstOrNull;
    }
    final guess = (to != null && x.caseId == null && !pcInboxSure(cases)) || (ship != null && x.shipmentId == null && ships.length > 1);
    final ready = !x.sorting &&
        !_busy &&
        kind != null &&
        (!kind.needsSupplier || supplier != null) &&
        (!kind.onCase || to != null) &&
        (!kind.onShipment || ship != null);

    Widget box0(double w, Widget child) => SizedBox(width: w, child: child);
    InputDecoration deco(String label) => InputDecoration(labelText: label, isDense: true, border: const OutlineInputBorder());
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(done ? Icons.check_circle : Icons.description_outlined, color: done ? t.colorScheme.primary : t.colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(x.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                if (done)
                  Text([if (kind != null) pcInboxKindLabel(l, kind), l.ibxDone].join(' · '), style: TextStyle(color: t.colorScheme.primary)),
              ]),
            ),
            if (done) TextButton(key: ValueKey('ibx-open-${x.id}'), onPressed: () => context.go(x.doneAt!), child: Text(l.ibxOpen)),
            IconButton(
                key: ValueKey('ibx-remove-${x.id}'),
                tooltip: l.ibxRemove,
                onPressed: _busy ? null : () => box.remove((i) => i == x),
                icon: const Icon(Icons.close, size: 18)),
          ]),
          if (!done && x.sorting)
            Padding(padding: const EdgeInsets.only(top: 4, right: 8), child: Text(l.ibxSorting, style: t.textTheme.bodySmall))
          else if (!done) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
              box0(
                220,
                DropdownButtonFormField<PcInboxKind>(
                  key: ValueKey('ibx-kind-${x.id}'),
                  initialValue: kind,
                  isExpanded: true,
                  decoration: deco(l.ibxKind),
                  items: [for (final k in PcInboxKind.values) DropdownMenuItem(value: k, child: Text(pcInboxKindLabel(l, k), overflow: TextOverflow.ellipsis))],
                  onChanged: (v) => box.change(x, () => x.kind = v),
                ),
              ),
              if (kind != null && (kind.needsSupplier || kind.onCase))
                box0(
                  240,
                  DropdownButtonFormField<int>(
                    key: ValueKey('ibx-supplier-${x.id}-${suppliers.length}'),
                    initialValue: supplier?.id,
                    isExpanded: true,
                    decoration: deco(l.ibxSupplier),
                    items: [for (final s in suppliers) DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))],
                    onChanged: (v) => box.change(x, () {
                      x
                        ..supplierId = v
                        ..caseId = null;
                    }),
                  ),
                ),
              if (kind != null && kind.onCase && cases.isNotEmpty)
                box0(
                  300,
                  DropdownButtonFormField<int>(
                    key: ValueKey('ibx-case-${x.id}-${kind.name}-${to?.caseId}-${cases.length}'),
                    initialValue: to?.caseId,
                    isExpanded: true,
                    decoration: deco(l.ibxCase),
                    items: [
                      for (final c in cases)
                        DropdownMenuItem(
                            value: c.caseId,
                            child: Text([c.orderNo, if (c.wishDate != null) fmtDay(c.wishDate), c.supplier].join(' '), overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) => box.change(x, () => x.caseId = v),
                  ),
                ),
              if (kind != null && kind.onShipment && ships.isNotEmpty)
                box0(
                  300,
                  DropdownButtonFormField<int>(
                    key: ValueKey('ibx-shipment-${x.id}-${ship?.id}-${ships.length}'),
                    initialValue: ship?.id,
                    isExpanded: true,
                    decoration: deco(l.ibxShipment),
                    items: [
                      for (final s in ships)
                        DropdownMenuItem(
                            value: s.id,
                            child: Text([s.shipNo, if (s.createdAt != null) fmtDay(s.createdAt)].join(' '), overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) => box.change(x, () => x.shipmentId = v),
                  ),
                ),
              FilledButton(
                key: ValueKey('ibx-go-${x.id}'),
                onPressed: ready ? () => _go(supplier: supplier, to: to, shipment: ship?.id) : null,
                child: Text(kind == PcInboxKind.transfer ? l.ibxGoPay : (kind?.onShipment ?? false) ? l.ibxGoKeep : l.ibxGoRead),
              ),
            ]),
            if (kind == null)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.ibxNoKind, key: ValueKey('ibx-nokind-${x.id}'), style: amber))
            else if (kind.needsSupplier && supplier == null)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.rvPickFirst, style: amber))
            else if (kind.onCase && cases.isEmpty)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.ibxNoCase, key: ValueKey('ibx-nocase-${x.id}'), style: amber))
            else if (kind.onShipment && ships.isEmpty)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.ibxNoShipment, style: amber))
            else if (guess)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.ibxGuess, key: ValueKey('ibx-guess-${x.id}'), style: amber)),
          ],
        ]),
      ),
    );
  }
}
