import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../masters/data/masters_repository.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'lines_editor.dart';
import 'pc_file_read.dart';
import 'pc_ui.dart';

/// A new inquiry to a supplier: to whom, for which warehouse under which
/// 識別コード, the first wish's day (from the file's name: its 8 digits), and
/// the products wished — read from the wish list (Excel, CSV, PDF) or typed.
class CaseNewScreen extends ConsumerStatefulWidget {
  const CaseNewScreen({super.key});

  @override
  ConsumerState<CaseNewScreen> createState() => _CaseNewScreenState();
}

class _CaseNewScreenState extends ConsumerState<CaseNewScreen> {
  final _rows = <PcEditRow>[];
  final _cls = TextEditingController();
  final _title = TextEditingController();
  final _note = TextEditingController();
  Named? _supplier;
  int? _warehouseId;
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
      if (_supplier == null && name != null && name.isNotEmpty) {
        _supplier = suppliers.where((s) => s.name.replaceAll(' ', '').contains(name) || name.contains(s.name.replaceAll(' ', ''))).firstOrNull;
      }
    });
    final l = AppLocalizations.of(context);
    final warned = await pcCheckReadRows(ref.read(procurementRepositoryProvider), _rows, l);
    if (!mounted) return;
    setState(() {});
    pcToast(
        context,
        [
          l.pcReadDone(got.read.lines.length),
          if (warned > 0) l.pcJanWarnings(warned),
          if (got.read.aiFailure != null) '(${got.read.aiFailure})',
        ].join(' '));
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final lines = [for (final r in _rows) if (!r.isBlank) r.toLine(PcStepKind.inquiry)];
    if (lines.isEmpty) return pcToast(context, l.pcErrNoLines);
    if (_supplier == null) return pcToast(context, l.pcNeedSupplier);
    setState(() => _saving = true);
    final repo = ref.read(procurementRepositoryProvider);
    final id = await pcRun(
        context,
        repo.create(PcDraft(
          lines: lines,
          supplierId: _supplier!.id,
          supplierName: _supplier!.name,
          warehouseId: _warehouseId,
          classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
          wishDate: _wish ?? DateTime.now(),
          title: _title.text.trim().isEmpty ? null : _title.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          fileName: _file?.name,
          at: _at,
        )));
    if (id != null && _file != null) {
      // The wish list kept with the inquiry step.
      final c = await repo.get(id);
      final step = c.when(success: (c) => c.steps.where((s) => s.kind == PcStepKind.inquiry).firstOrNull, failure: (_) => null);
      if (step != null) await repo.attachFile(id, step.id, _file!.name, _file!.bytes);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (id == null) return;
    ref.invalidate(pcCasesProvider);
    ref.invalidate(pcDashboardProvider);
    context.go(AppRoutes.caseDetail(id));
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
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.cases)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              key: const ValueKey('case-save'),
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
        PcSection(
          title: l.pcCaseHeader,
          child: Wrap(spacing: 12, runSpacing: 12, children: [
            SizedBox(
              width: 280,
              child: DropdownButtonFormField<int>(
                key: ValueKey('case-supplier-${_supplier?.id}'),
                initialValue: _supplier?.id,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.pcSupplier, border: const OutlineInputBorder()),
                items: [for (final s in suppliers) DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))],
                onChanged: (v) => setState(() => _supplier = suppliers.firstWhere((s) => s.id == v)),
              ),
            ),
            SizedBox(
              width: 240,
              child: DropdownButtonFormField<int>(
                key: ValueKey('case-warehouse-$_warehouseId'),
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
                key: const ValueKey('case-class'),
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
        PcSection(
          title: '${l.pcLines} (${_rows.length}) · ${l.pcColWished} ${fmtQty(total)}',
          trailing: Wrap(spacing: 8, children: [
            OutlinedButton.icon(
              key: const ValueKey('case-read'),
              onPressed: _read,
              icon: const Icon(Icons.upload_file),
              label: Text(l.pcReadFile),
            ),
            OutlinedButton.icon(
              key: const ValueKey('case-add-row'),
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
