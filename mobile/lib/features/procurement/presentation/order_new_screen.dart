import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_result.dart';
import '../../../core/export/save_bytes.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/application/shell_state.dart';
import '../../masters/data/masters_repository.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'code_search_panel.dart';
import 'lines_editor.dart';
import 'order_fill.dart';
import 'pc_file_read.dart';
import 'pc_ui.dart';

/// A new order (発注): for which warehouse under which 識別コード, the 発注日
/// (from the file's name: its 8 digits), the products wished — read from the
/// wish list (Excel, CSV, PDF) or typed — and the suppliers asked, each sent
/// the whole list (one case each, under the one order).
class OrderNewScreen extends ConsumerStatefulWidget {
  const OrderNewScreen({super.key});

  @override
  ConsumerState<OrderNewScreen> createState() => _OrderNewScreenState();
}

class _OrderNewScreenState extends ConsumerState<OrderNewScreen> {
  final _rows = <PcEditRow>[];
  final _cls = TextEditingController();
  final _title = TextEditingController();
  final _note = TextEditingController();
  final List<Named> _suppliers = [];
  late int? _warehouseId = ref.read(selectedWarehouseProvider);
  DateTime? _wish;
  DateTime _at = DateTime.now();
  PcPicked? _file;
  bool _saving = false;

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    for (final c in [_cls, _title, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _read() async {
    final got = await pcPickAndRead(context, ref, PcStepKind.inquiry);
    if (got == null || !mounted) return;
    final suppliers = ref.read(suppliersProvider).valueOrNull ?? const <Named>[];
    setState(() {
      _file = got;
      for (final r in _rows) {
        WidgetsBinding.instance.addPostFrameCallback((_) => r.dispose());
      }
      _rows
        ..clear()
        ..addAll([for (final x in got.read.lines) PcEditRow(x, count: x.wished, fromFile: true, read: x)]);
      _wish = got.read.wishDate ?? wishDateFromFileName(got.name) ?? _wish;
      if (_cls.text.trim().isEmpty && got.read.classCode != null) _cls.text = got.read.classCode!;
      if (_title.text.trim().isEmpty) _title.text = got.read.title ?? got.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
      final name = got.read.supplier?.replaceAll(' ', '');
      if (_suppliers.isEmpty && name != null && name.isNotEmpty) {
        final hit = suppliers.where((s) => s.name.replaceAll(' ', '').contains(name) || name.contains(s.name.replaceAll(' ', ''))).firstOrNull;
        if (hit != null) _suppliers.add(hit);
      }
    });
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final warned = await pcFindJansWithProgress(context, repo, _rows);
    if (!mounted) return;
    // What the file leaves out (a JAN, the maker, the name) filled in.
    final n = await pcFillMissing(repo, _rows, l);
    if (!mounted) return;
    setState(() {});
    pcToast(
        context,
        [
          l.pcReadDone(got.read.lines.length),
          if (n.rows > 0) l.fillDone(n.jan, n.maker, n.name),
          if (warned > 0) l.pcJanWarnings(warned),
          if (got.read.aiFailure != null) '(${got.read.aiFailure})',
        ].join(' '));
  }

  /// 足りない項目を補充: the rows with a 型番 looked up again (the web for
  /// those not known here), then their empty JAN, maker and name filled.
  Future<void> _fill() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    for (final r in _rows) {
      if (r.fixed || r.code.text.trim().isEmpty) continue;
      // Typed rows are looked up by what is typed now.
      r.read ??= PcLine(
          productCode: r.code.text.trim(),
          maker: r.maker.text.trim().isEmpty ? null : r.maker.text.trim(),
          name: r.name.text.trim().isEmpty ? null : r.name.text.trim(),
          janCode: r.jan.text.trim().isEmpty ? null : r.jan.text.trim());
    }
    final needs = [for (final r in _rows) if (r.found == null && r.read != null) r];
    if (needs.isNotEmpty) await pcFindJansWithProgress(context, repo, _rows);
    if (!mounted) return;
    final n = await pcFillMissing(repo, _rows, l);
    if (!mounted) return;
    setState(() {});
    pcToast(context, n.rows == 0 ? l.fillNothing : l.fillDone(n.jan, n.maker, n.name));
  }

  /// A product picked in the 型番 search, as a new line with what is known
  /// of it; a name still missing is looked for (what is known here, then
  /// the web), and a JAN the web gives that differs is marked.
  Future<void> _addHit(PcCodeHit h) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final row = PcEditRow(PcLine(productCode: h.code))
      ..read = PcLine(productCode: h.code, maker: h.maker, name: h.name, janCode: h.jan);
    pcFillRow(row, jan: h.jan, maker: h.maker, name: h.name, from: pcHitSource(l, h));
    setState(() => _rows.add(row));
    if (row.name.text.trim().isNotEmpty && row.maker.text.trim().isNotEmpty) return;
    await pcFillMissing(repo, [row], l);
    if (row.name.text.trim().isEmpty && (h.code ?? '').isNotEmpty) {
      final r = await repo.findJans([(0, h.code!, h.maker, null)]);
      if (r case ApiSuccess(:final data)) {
        row.found = data.$1[0];
        if (row.found?.jan != null && row.found!.jan == row.jan.text.trim()) {
          pcFillRow(row, name: row.found!.name, from: pcJanSourceLabel(l, row.found!.source));
        } else if (row.janMismatch) {
          row.warning = l.pcJanMismatch(row.janNow!, row.found!.jan!, pcJanSourceLabel(l, row.found!.source));
        }
      }
    }
    if (mounted) setState(() {});
  }

  /// The wish list completed: the Excel that came with what was filled in
  /// (yellow, 補充元 beside it), or — for a CSV, a PDF or typed rows — a
  /// sheet of our own.
  Future<void> _saveCompleted() async {
    final l = AppLocalizations.of(context);
    final f = _file;
    final xlsx = f != null && RegExp(r'\.xls[xm]$', caseSensitive: false).hasMatch(f.name);
    final base = (f?.name ?? (_title.text.trim().isEmpty ? l.pcStepInquiry : _title.text.trim())).replaceFirst(RegExp(r'\.[^.]+$'), '');
    try {
      final bytes = xlsx ? pcCompleteWishXlsx(l, f.bytes, _rows) : pcWishListXlsx(l, _rows, classCode: _cls.text.trim());
      await saveBytes('${base}_${l.filledSuffix}.xlsx', bytes);
    } on FormatException {
      await saveBytes('${base}_${l.filledSuffix}.xlsx', pcWishListXlsx(l, _rows, classCode: _cls.text.trim()));
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final lines = [for (final r in _rows) if (!r.isBlank) r.toLine(PcStepKind.inquiry)];
    if (lines.isEmpty) return pcToast(context, l.pcErrNoLines);
    if (_suppliers.isEmpty) return pcToast(context, l.pcNeedSupplier);
    setState(() => _saving = true);
    final repo = ref.read(procurementRepositoryProvider);
    final id = await pcRun(
        context,
        repo.createOrder(PcOrderDraft(
          lines: lines,
          suppliers: [for (final s in _suppliers) (s.id, s.name, null)],
          warehouseId: _warehouseId,
          classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
          wishDate: _wish ?? DateTime.now(),
          title: _title.text.trim().isEmpty ? null : _title.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          fileName: _file?.name,
          at: _at,
        )));
    if (id != null && _file != null) {
      // The wish list kept with the order (its 発注書, version 1).
      await repo.addDoc(PcDocOwner.order(id), 'order_sheet', _file!.name, _file!.bytes, title: l.pcWishListFile);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (id == null) return;
    ref.invalidate(pcOrdersProvider);
    ref.invalidate(pcDashboardProvider);
    context.go(AppRoutes.order(id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final suppliers = ref.watch(suppliersProvider).valueOrNull ?? const <Named>[];
    final warehouses = ref.watch(warehousesProvider).valueOrNull ?? const <Named>[];
    final total = _rows.fold<int>(0, (a, r) => a + (r.count ?? 0));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.pcNewInquiry),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.orders)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              key: const ValueKey('order-save'),
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send_outlined),
              label: Text(l.pcSaveInquiry),
            ),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PcStepChips(key: const ValueKey('order-new-steps'), steps: [
          (l.orderStepFile, _file != null || _rows.isNotEmpty),
          (l.orderStepCheck, _rows.isNotEmpty),
          (l.orderStepSuppliers, _suppliers.isNotEmpty && _warehouseId != null),
          (l.orderStepSave, false),
        ]),
        const SizedBox(height: 12),
        PcSection(
          title: l.pcCaseHeader,
          child: Wrap(spacing: 12, runSpacing: 12, children: [
            SizedBox(
              width: 560,
              child: InputDecorator(
                decoration: InputDecoration(
                    labelText: l.pcSuppliersAsked, helperText: l.pcSuppliersAskedHelp, border: const OutlineInputBorder()),
                child: Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  for (final s in _suppliers)
                    InputChip(
                      label: Text(s.name),
                      onDeleted: () => setState(() => _suppliers.remove(s)),
                    ),
                  PopupMenuButton<Named>(
                    key: const ValueKey('order-supplier-add'),
                    tooltip: l.pcAddSupplier,
                    itemBuilder: (_) => [
                      for (final s in suppliers)
                        if (!_suppliers.contains(s)) PopupMenuItem(value: s, child: Text(s.name)),
                    ],
                    onSelected: (s) => setState(() => _suppliers.add(s)),
                    child: Chip(avatar: const Icon(Icons.add, size: 18), label: Text(l.pcAddSupplier)),
                  ),
                ]),
              ),
            ),
            SizedBox(
              width: 240,
              child: DropdownButtonFormField<int>(
                key: ValueKey('order-warehouse-$_warehouseId'),
                initialValue: _warehouseId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.pcWarehouse, border: const OutlineInputBorder()),
                items: [for (final w in warehouses) DropdownMenuItem(value: w.id, child: Text(w.name, overflow: TextOverflow.ellipsis))],
                onChanged: (v) => setState(() => _warehouseId = v),
              ),
            ),
            SizedBox(
              width: 160,
              child: TextField(
                key: const ValueKey('order-class'),
                controller: _cls,
                decoration: InputDecoration(labelText: l.pcClassCode, helperText: l.pcClassCodeHelp, border: const OutlineInputBorder()),
              ),
            ),
            SizedBox(
              width: 200,
              child: InputDecorator(
                decoration: InputDecoration(labelText: l.pcWishDate, helperText: l.pcWishDateHelp, border: const OutlineInputBorder()),
                child: InkWell(
                  onTap: () async {
                    final d = await pickDay(context, _wish);
                    if (d != null) setState(() => _wish = d);
                  },
                  child: Text(fmtDay(_wish)),
                ),
              ),
            ),
            SizedBox(
              width: 220,
              child: InputDecorator(
                decoration: InputDecoration(labelText: l.pcSentAt, border: const OutlineInputBorder()),
                child: InkWell(
                  onTap: () async {
                    final d = await pickDayTime(context, _at);
                    if (d != null) setState(() => _at = d);
                  },
                  child: Text(fmtAt(_at)),
                ),
              ),
            ),
            SizedBox(
              width: 360,
              child: TextField(controller: _title, decoration: InputDecoration(labelText: l.pcTitle, border: const OutlineInputBorder())),
            ),
            SizedBox(
              width: 420,
              child: TextField(controller: _note, decoration: InputDecoration(labelText: l.pcNote, border: const OutlineInputBorder())),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        PcSection(key: const ValueKey('code-search-section'), title: l.codeSearchTitle, child: PcCodeSearchPanel(onPick: _addHit)),
        const SizedBox(height: 16),
        PcSection(
          title: '${l.pcLines} (${_rows.length}) · ${l.pcColWished} ${fmtQty(total)}',
          trailing: Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
              key: const ValueKey('order-fill'),
              onPressed: _rows.isEmpty ? null : _fill,
              icon: const Icon(Icons.auto_fix_high),
              label: Text(l.fillMissing),
            ),
            OutlinedButton.icon(
              key: const ValueKey('order-save-completed'),
              onPressed: _rows.isEmpty ? null : _saveCompleted,
              icon: const Icon(Icons.file_download_outlined),
              label: Text(l.saveCompleted),
            ),
            OutlinedButton.icon(
              key: const ValueKey('order-read'),
              onPressed: _read,
              icon: const Icon(Icons.upload_file),
              label: Text(l.pcReadFile),
            ),
            OutlinedButton.icon(
              key: const ValueKey('order-add-row'),
              onPressed: () => setState(() => _rows.add(PcEditRow(const PcLine()))),
              icon: const Icon(Icons.add),
              label: Text(l.pcAddRow),
            ),
          ]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_file != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(l.pcFromFile(_file!.name), style: Theme.of(context).textTheme.bodySmall),
              ),
            if (_rows.isEmpty)
              Padding(padding: const EdgeInsets.all(12), child: Text(l.pcLinesEmptyHint))
            else
              PcLinesEditor(rows: _rows, kind: PcStepKind.inquiry, onChanged: () => setState(() {})),
          ]),
        ),
      ]),
    );
  }
}
