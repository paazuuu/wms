import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../core/export/save_bytes.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../packing_ai/data/packing_ai_repository.dart';
import '../../packing_ai/domain/packing_ai.dart';
import '../../packing_ai/presentation/ai_common.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_file_read.dart' show pcPickFile;
import '../../procurement/presentation/pc_ui.dart';
import '../data/invoice_ai_export.dart';
import '../data/invoice_ai_repository.dart';
import '../domain/invoice_ai.dart';

/// インボイスAI: the AI proposes the invoice for a shipment (or a packing
/// list) from past invoices — what was written for the same 品番, the
/// examples most like it — and the rules learned so far; a person looks at
/// the file and decides: taken as it is, taken as they changed it, or not.
/// What they changed is weighed by the AI and written into the rules
/// (Markdown, in versions); every invoice taken becomes an example.
class InvoiceAiScreen extends ConsumerStatefulWidget {
  const InvoiceAiScreen({super.key, this.shipmentId});

  /// A shipment to propose for at once (from the shipment's screen).
  final int? shipmentId;

  @override
  ConsumerState<InvoiceAiScreen> createState() => _InvoiceAiScreenState();
}

class _InvoiceAiScreenState extends ConsumerState<InvoiceAiScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.shipmentId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ivNewProposal(context, ref, shipmentId: widget.shipmentId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.ivaNav, style: t.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(l.ivaHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            ]),
          ),
          TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
            Tab(key: const ValueKey('iva-tab-proposals'), text: l.pkaTabProposals),
            Tab(key: const ValueKey('iva-tab-examples'), text: l.ivaTabExamples),
            Tab(key: const ValueKey('iva-tab-rules'), text: l.pkaTabRules),
          ]),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(children: [
              const _Proposals(),
              const _Examples(),
              AiRulesTab(
                keyPrefix: 'iva',
                help: l.ivaRulesHelp,
                current: ivRulesProvider,
                history: ivRulesHistoryProvider,
                save: (ref, body, note) => ref.read(invoiceAiRepositoryProvider).saveRules(body, note: note),
                refresh: (ref) {
                  ref.invalidate(ivRulesProvider);
                  ref.invalidate(ivRulesHistoryProvider);
                },
                fileStem: 'invoice_rules',
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

String _q(double? v) => v == null ? '' : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());
String _money(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

String _statusLabel(AppLocalizations l, IvProposal p) => switch (p.status) {
      'adopted' => p.changed ? l.pkaAdoptedChanged : l.pkaAdopted,
      'rejected' => l.pkaRejected,
      _ => l.pkaProposed,
    };

StatusTone _statusTone(String s) => switch (s) {
      'adopted' => StatusTone.success,
      'rejected' => StatusTone.neutral,
      _ => StatusTone.info,
    };

/// A shipment's lines as the invoice is made from them: one per product
/// (its quantity over all pallets), with its English name, price, weight.
List<IvLine> ivLinesFromShipment(PcShipment s) {
  final by = <int, List<PcPackLine>>{};
  for (final x in s.lines) {
    by.putIfAbsent(x.lineId, () => []).add(x);
  }
  return [
    for (final (i, e) in by.entries.indexed)
      IvLine(
        lineNo: i + 1,
        code: e.value.first.productCode,
        jan: e.value.first.janCode,
        name: e.value.first.label,
        maker: e.value.first.maker,
        nameEn: e.value.first.nameEn,
        qty: e.value.fold<int>(0, (a, p) => a + p.qty).toDouble(),
        unitPrice: s.invoicePriceOf(e.value.first),
        weightG: e.value.first.unitWeightG,
        pallets: ({for (final p in e.value) p.pallet}.toList()..sort()).join(', '),
        classCode: e.value.first.classCode,
      ),
  ];
}

/// Asks what to propose for, has the AI propose, and opens the proposal.
Future<void> ivNewProposal(BuildContext context, WidgetRef ref, {int? shipmentId}) async {
  final l = AppLocalizations.of(context);
  final ask = await showDialog<_ProposeAsk>(context: context, builder: (_) => _ProposeDialog(shipmentId: shipmentId));
  if (ask == null || !context.mounted) return;
  final repo = ref.read(invoiceAiRepositoryProvider);
  final r = await aiWorking(context, l.ivaProposing, () => repo.propose(
        title: ask.title,
        lines: ask.lines,
        given: ask.given,
        constraints: ask.constraints,
        shipmentId: ask.shipmentId,
        packingFile: ask.file,
      ));
  if (r == null || !context.mounted) return;
  switch (r) {
    case ApiSuccess(:final data):
      ref.invalidate(ivProposalsProvider);
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => IvProposalScreen(id: data)));
      ref.invalidate(ivProposalsProvider);
    case ApiFailure(:final message):
      pcToast(context, message);
  }
}

// ── 提案 ──────────────────────────────────────────────────────────────

class _Proposals extends ConsumerWidget {
  const _Proposals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    final list = ref.watch(ivProposalsProvider);
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (rights.edit || rights.ship)
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const ValueKey('iva-new'),
            onPressed: () => ivNewProposal(context, ref),
            icon: const Icon(Icons.auto_awesome),
            label: Text(l.pkaNew),
          ),
        ),
      const SizedBox(height: 12),
      list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
        data: (ps) => ps.isEmpty
            ? Text(l.pkaNoProposals)
            : Column(children: [
                for (final p in ps)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      key: ValueKey('iva-proposal-${p.id}'),
                      leading: const Icon(Icons.request_page_outlined),
                      title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text([
                        '#${p.id}',
                        if (p.shipNo != null) p.shipNo!,
                        l.ivaLineCount(p.lineCount),
                        if (p.listTotal != null) l.ivaTotal(_money(p.listTotal!), p.listCurrency ?? ''),
                        if (p.rulesVersion != null) '${l.pkaRulesUsed} v${p.rulesVersion}',
                        if (p.newRulesVersion != null) l.pkaRulesUpdated(p.newRulesVersion!),
                        if (p.at != null) fmtAt(p.at),
                      ].join(' · ')),
                      trailing: StatusPill(tone: _statusTone(p.status), label: _statusLabel(l, p), dense: true),
                      onTap: () async {
                        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => IvProposalScreen(id: p.id)));
                        ref.invalidate(ivProposalsProvider);
                      },
                    ),
                  ),
              ]),
      ),
    ]);
  }
}

typedef _ProposeAsk = ({
  String title,
  List<IvLine> lines,
  Map<String, Object?> given,
  String? constraints,
  int? shipmentId,
  PkFile? file,
});

class _ProposeDialog extends ConsumerStatefulWidget {
  const _ProposeDialog({this.shipmentId});

  final int? shipmentId;

  @override
  ConsumerState<_ProposeDialog> createState() => _ProposeDialogState();
}

class _ProposeDialogState extends ConsumerState<_ProposeDialog> {
  bool _fromShipment = true;
  int? _shipmentId;
  List<IvLine> _lines = const [];
  Map<String, Object?> _given = const {};
  PkFile? _file;
  bool _busy = false;
  final _title = TextEditingController();
  final _constraints = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.shipmentId != null) WidgetsBinding.instance.addPostFrameCallback((_) => _pickShipment(widget.shipmentId!));
  }

  @override
  void dispose() {
    _title.dispose();
    _constraints.dispose();
    super.dispose();
  }

  Future<void> _pickShipment(int id) async {
    setState(() {
      _busy = true;
      _shipmentId = id;
    });
    final r = await ref.read(procurementRepositoryProvider).shipment(id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (r case ApiSuccess(:final data)) {
        _lines = ivLinesFromShipment(data);
        _given = {
          'ship_no': data.shipNo,
          'shipped_on': data.shippedOn?.toIso8601String().substring(0, 10),
          'destination': data.destination,
          'class_code': data.classCode,
          'pallet_count': {...data.pallets.map((p) => p.no), ...data.lines.map((e) => e.pallet)}.length,
          if (data.palletsKg > 0) 'gross_kg': (data.palletsKg * 100).roundToDouble() / 100,
        };
        if (_title.text.trim().isEmpty) _title.text = data.shipNo;
      }
    });
    if (r case ApiFailure(:final message)) pcToast(context, message);
  }

  Future<void> _pickPacking() async {
    final f = await pcPickFile();
    if (f == null || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(packingAiRepositoryProvider).readPacking(f.$1, f.$2);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (r case ApiSuccess(:final data)) {
        _file = (name: f.$1, bytes: f.$2);
        _given = const {};
        if (_title.text.trim().isEmpty) _title.text = f.$1.replaceFirst(RegExp(r'\.[^.]+$'), '');
        // One line per product, its quantity over all pallets.
        final by = <String, List<PkLine>>{};
        for (final x in data.lines) {
          by.putIfAbsent(x.code ?? x.jan ?? x.name ?? '${x.lineNo}', () => []).add(x);
        }
        _lines = [
          for (final (i, e) in by.entries.indexed)
            IvLine(
              lineNo: i + 1,
              code: e.value.first.code,
              jan: e.value.first.jan,
              name: e.value.first.name,
              maker: e.value.first.maker,
              qty: e.value.fold<double>(0, (a, x) => a + (x.qty ?? 0)),
              pallets: ({for (final x in e.value) x.palletNo ?? 1}.toList()..sort()).join(', '),
            ),
        ];
      }
    });
    if (r case ApiFailure(:final message)) pcToast(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ships = ref.watch(pcShipmentsProvider).valueOrNull ?? const <PcShipment>[];
    return AlertDialog(
      title: Text(l.pkaNew),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.ivaFromShipment), icon: const Icon(Icons.local_shipping_outlined)),
              ButtonSegment(value: false, label: Text(l.ivaFromPacking), icon: const Icon(Icons.upload_file)),
            ],
            selected: {_fromShipment},
            onSelectionChanged: (v) => setState(() {
              _fromShipment = v.first;
              _lines = const [];
            }),
          ),
          const SizedBox(height: 12),
          if (_fromShipment)
            DropdownButtonFormField<int>(
              key: const ValueKey('iva-shipment'),
              initialValue: ships.any((s) => s.id == _shipmentId) ? _shipmentId : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.ivaShipment, border: const OutlineInputBorder()),
              items: [
                for (final s in ships)
                  DropdownMenuItem(
                    value: s.id,
                    child: Text([s.shipNo, if (s.destination != null) s.destination!].join('  '), overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => v == null ? null : _pickShipment(v),
            )
          else
            OutlinedButton.icon(
              key: const ValueKey('iva-packing-file'),
              onPressed: _busy ? null : _pickPacking,
              icon: const Icon(Icons.upload_file),
              label: Text(_file?.name ?? l.ivaPickPackingFile),
            ),
          if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
          if (_lines.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.ivaLinesRead(_lines.length, _q(_lines.fold<double>(0, (a, x) => a + (x.qty ?? 0)))),
                  key: const ValueKey('iva-lines-read')),
            ),
          const SizedBox(height: 12),
          TextField(controller: _title, decoration: InputDecoration(isDense: true, labelText: l.pkaTitle, border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('iva-constraints'),
            controller: _constraints,
            maxLines: 3,
            decoration: InputDecoration(
                isDense: true, labelText: l.pkaConstraints, hintText: l.ivaConstraintsHint, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton.icon(
          key: const ValueKey('iva-propose'),
          onPressed: _lines.isEmpty || _busy
              ? null
              : () => Navigator.of(context).pop((
                    title: _title.text.trim().isEmpty ? l.ivaSheet : _title.text.trim(),
                    lines: _lines,
                    given: _given,
                    constraints: _constraints.text.trim().isEmpty ? null : _constraints.text.trim(),
                    shipmentId: _fromShipment ? _shipmentId : null,
                    file: _fromShipment ? null : _file,
                  )),
          icon: const Icon(Icons.auto_awesome),
          label: Text(l.pkaPropose),
        ),
      ],
    );
  }
}

/// One proposal: the invoice's terms and lines, why, what to watch, and —
/// once decided — what was changed and what the AI learned from it.
class IvProposalScreen extends ConsumerWidget {
  const IvProposalScreen({super.key, required this.id});

  final int id;

  Future<void> _decide(BuildContext context, WidgetRef ref, IvProposal p, String how) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(invoiceAiRepositoryProvider);
    IvInvoice? taken;
    PkFile? file;
    if (how == 'changed') {
      final f = await pcPickFile();
      if (f == null || !context.mounted) return;
      final read = await aiWorking(context, l.pkaReadingFile, () => repo.readInvoice(f.$1, f.$2));
      if (read == null || !context.mounted) return;
      if (read case ApiFailure(:final message)) return pcToast(context, message);
      taken = (read as ApiSuccess<IvInvoice>).data;
      file = (name: f.$1, bytes: f.$2);
      if (taken.lines.isEmpty) return pcToast(context, l.ivaNothingRead);
    } else {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(how == 'adopt' ? l.pkaAdoptAsk : l.pkaRejectAsk),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.pcCancel)),
            FilledButton(key: const ValueKey('iva-confirm'), onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.pkaYes)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    }
    final r = await aiWorking(context, how == 'changed' ? l.ivaReviewing : l.pkaSaving,
        () => repo.decide(p.id, adopt: how != 'reject', taken: taken, takenFile: file));
    if (r == null || !context.mounted) return;
    switch (r) {
      case ApiSuccess(:final data):
        ref.invalidate(ivProposalProvider(p.id));
        ref.invalidate(ivRulesProvider);
        ref.invalidate(ivRulesHistoryProvider);
        ref.invalidate(ivExamplesProvider);
        pcToast(context, data.rulesVersion != null ? l.pkaRulesUpdated(data.rulesVersion!) : l.pkaDecided);
      case ApiFailure(:final message):
        pcToast(context, message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    final pr = ref.watch(ivProposalProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text('${l.ivaSheet} #$id')),
      body: pr.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (p) => ListView(padding: const EdgeInsets.all(16), children: [
          Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(p.title, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            StatusPill(tone: _statusTone(p.status), label: _statusLabel(l, p)),
            if (p.shipNo != null) Chip(avatar: const Icon(Icons.local_shipping_outlined, size: 16), label: Text(p.shipNo!)),
            if (p.packingFileName != null) Chip(avatar: const Icon(Icons.description_outlined, size: 16), label: Text(p.packingFileName!)),
          ]),
          const SizedBox(height: 8),
          Text([
            l.ivaLineCount(p.lines.length),
            l.ivaTotal(_money(p.total), p.header.currency ?? ''),
            if (p.netKg > 0) '${l.pkNetKg} ${_money(p.netKg)}',
            if (p.rulesVersion != null) '${l.pkaRulesUsed} v${p.rulesVersion}',
            l.pkaExamplesUsed(p.exampleIds.length),
            if (p.constraints != null) '${l.pkaConstraints}: ${p.constraints}',
          ].join(' · '), key: const ValueKey('iva-summary'), style: t.textTheme.bodySmall),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
              key: const ValueKey('iva-save-xlsx'),
              onPressed: () => saveBytes('${p.title}_${l.ivaSheet}.xlsx', buildInvoiceProposalXlsx(l, p)),
              icon: const Icon(Icons.file_download_outlined),
              label: Text(l.pkaSaveXlsx),
            ),
            if (p.status == 'proposed' && (rights.edit || rights.ship)) ...[
              FilledButton.icon(
                key: const ValueKey('iva-adopt'),
                onPressed: () => _decide(context, ref, p, 'adopt'),
                icon: const Icon(Icons.check),
                label: Text(l.pkaAdopt),
              ),
              FilledButton.tonalIcon(
                key: const ValueKey('iva-adopt-changed'),
                onPressed: () => _decide(context, ref, p, 'changed'),
                icon: const Icon(Icons.upload_file),
                label: Text(l.pkaAdoptChanged),
              ),
              TextButton.icon(
                key: const ValueKey('iva-reject'),
                onPressed: () => _decide(context, ref, p, 'reject'),
                icon: const Icon(Icons.close),
                label: Text(l.pkaReject),
              ),
            ],
          ]),
          if (p.status == 'proposed')
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.ivaDecideHint, style: t.textTheme.bodySmall)),
          if ((p.knowledgeCount ?? 0) > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                Icon(Icons.lightbulb_outline, size: 18, color: t.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(child: Text(l.ivaKnowledgeSaved(p.knowledgeCount!), key: const ValueKey('iva-knowledge-saved'))),
              ]),
            ),
          if (p.diff != null) ...[const SizedBox(height: 16), _DiffCard(p)],
          if (p.warnings.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              color: t.colorScheme.errorContainer.withValues(alpha: 0.5),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.pkaWarning, style: const TextStyle(fontWeight: FontWeight.w700)),
                  for (final w in p.warnings) Text('・$w'),
                ]),
              ),
            ),
          ],
          if (p.rationale != null) ...[
            const SizedBox(height: 16),
            PcSection(title: l.pkaRationale, child: Text(p.rationale!)),
          ],
          const SizedBox(height: 16),
          PcSection(
            title: l.ivaHeader,
            child: Wrap(spacing: 24, runSpacing: 8, children: [
              for (final k in IvHeader.keys)
                if (p.header[k] != null)
                  Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(ivHeaderLabel(l, k), style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                    Text(p.header[k]!, key: ValueKey('iva-h-$k')),
                  ]),
            ]),
          ),
          const SizedBox(height: 16),
          PcSection(title: l.pcDocInvoice, padding: false, child: _LinesTable(p.lines)),
        ]),
      ),
    );
  }
}

class _LinesTable extends StatelessWidget {
  const _LinesTable(this.lines);

  final List<IvLine> lines;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    Widget cell(String? v) => Text(v ?? '—', style: v == null ? TextStyle(color: t.colorScheme.error) : null);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        key: const ValueKey('iva-lines'),
        columnSpacing: 16,
        columns: [
          DataColumn(label: Text(l.pcColDescriptionEn)),
          DataColumn(label: Text(l.pcColName)),
          DataColumn(label: Text(l.pcColProductCode)),
          DataColumn(label: Text(l.ivaHs)),
          DataColumn(label: Text(l.ivaOrigin)),
          DataColumn(label: Text(l.pcColQty), numeric: true),
          DataColumn(label: Text(l.pcColUnitPrice), numeric: true),
          DataColumn(label: Text(l.pcColAmount), numeric: true),
          DataColumn(label: Text(l.pkNetKg), numeric: true),
          DataColumn(label: Text(l.pkaReason)),
        ],
        rows: [
          for (final x in lines)
            DataRow(cells: [
              DataCell(cell(x.descriptionEn)),
              DataCell(Text(x.name ?? '')),
              DataCell(Text(x.code ?? '')),
              DataCell(cell(x.hsCode)),
              DataCell(cell(x.origin)),
              DataCell(Text('${_q(x.qty)} ${x.unit ?? ''}')),
              DataCell(cell(x.unitPrice == null ? null : _money(x.unitPrice!))),
              DataCell(Text(x.amount == null ? '' : _money(x.amount!))),
              DataCell(Text(x.netKg == null ? '' : _money(x.netKg!))),
              DataCell(ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Text(x.reason ?? '', style: t.textTheme.bodySmall, overflow: TextOverflow.ellipsis, maxLines: 2),
              )),
            ]),
        ],
      ),
    );
  }
}

/// What a person changed, and what the AI made of it.
class _DiffCard extends StatelessWidget {
  const _DiffCard(this.p);

  final IvProposal p;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final d = p.diff!;
    String kind(String k) => switch (k) {
          'field' => l.ivaKindField,
          'header' => l.ivaKindHeader,
          'added' => l.pkaKindAdded,
          _ => l.pkaKindRemoved,
        };
    return PcSection(
      key: const ValueKey('iva-diff'),
      title: l.pkaDiffTitle,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.ivaDiffSummary(d.linesProposed, d.linesTaken, d.same, d.changes.length)),
        if (d.changes.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(columns: [
              DataColumn(label: Text(l.pcColProductCode)),
              DataColumn(label: Text(l.pkaKind)),
              DataColumn(label: Text(l.ivaField)),
              DataColumn(label: Text(l.pkaProposedCol)),
              DataColumn(label: Text(l.pkaTakenCol)),
            ], rows: [
              for (final c in d.changes)
                DataRow(cells: [
                  DataCell(Text(c.kind == 'header' ? l.ivaHeader : c.label)),
                  DataCell(Text(kind(c.kind))),
                  DataCell(Text(ivFieldLabel(l, c.field))),
                  DataCell(Text(c.proposed ?? '—')),
                  DataCell(Text(c.taken ?? '—')),
                ]),
            ]),
          ),
        if (p.review != null) ...[
          const SizedBox(height: 12),
          Text(l.pkaAiReview, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(p.review!.summary),
          if (p.review!.lessons.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l.pkaLessons, style: const TextStyle(fontWeight: FontWeight.w700)),
            for (final x in p.review!.lessons) Text('・$x'),
          ],
        ],
        if (p.newRulesVersion != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l.pkaRulesUpdated(p.newRulesVersion!), style: TextStyle(color: t.colorScheme.primary, fontWeight: FontWeight.w700)),
          ),
      ]),
    );
  }
}

// ── 事例 ──────────────────────────────────────────────────────────────

class _Examples extends ConsumerWidget {
  const _Examples();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    final list = ref.watch(ivExamplesProvider);
    final repo = ref.read(invoiceAiRepositoryProvider);
    Future<void> open(String? path, String? name) async {
      if (path == null) return;
      final b = await pcRun(context, repo.fileBytes(path));
      if (b != null) await saveBytes(name ?? path.split('/').last, b);
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.ivaExamplesHelp, style: t.textTheme.bodySmall),
      const SizedBox(height: 8),
      if (rights.edit || rights.ship)
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const ValueKey('iva-add-example'),
            onPressed: () async {
              final ok = await showDialog<bool>(context: context, builder: (_) => const _ExampleDialog());
              if (ok == true) ref.invalidate(ivExamplesProvider);
            },
            icon: const Icon(Icons.library_add_outlined),
            label: Text(l.pkaAddExample),
          ),
        ),
      const SizedBox(height: 12),
      list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
        data: (xs) => xs.isEmpty
            ? Text(l.pkaNoExamples)
            : Column(children: [
                for (final e in xs)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      key: ValueKey('iva-example-${e.id}'),
                      leading: Icon(e.source == 'adopted' ? Icons.auto_awesome : Icons.request_page_outlined),
                      title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text([
                        e.source == 'adopted' ? l.pkaFromProposal : l.pkaUploaded,
                        l.ivaExampleCounts(e.sourceCount, e.invoiceCount),
                        if (e.currency != null) e.currency!,
                        if (e.incoterms != null) e.incoterms!,
                        if (e.note != null) e.note!,
                        if (e.at != null) fmtDay(e.at),
                      ].join(' · ')),
                      trailing: Wrap(children: [
                        if (e.packingPath != null)
                          IconButton(tooltip: e.packingFileName, icon: const Icon(Icons.pallet), onPressed: () => open(e.packingPath, e.packingFileName)),
                        if (e.invoicePath != null)
                          IconButton(
                              tooltip: e.invoiceFileName,
                              icon: const Icon(Icons.request_page_outlined),
                              onPressed: () => open(e.invoicePath, e.invoiceFileName)),
                        if (rights.edit || rights.ship)
                          IconButton(
                            tooltip: l.pkaArchiveExample,
                            icon: const Icon(Icons.archive_outlined),
                            onPressed: () async {
                              if (await pcRun(context, repo.archiveExample(e.id)) != null) ref.invalidate(ivExamplesProvider);
                            },
                          ),
                      ]),
                    ),
                  ),
              ]),
      ),
    ]);
  }
}

/// A past packing list and the invoice made for it, kept as an example.
class _ExampleDialog extends ConsumerStatefulWidget {
  const _ExampleDialog();

  @override
  ConsumerState<_ExampleDialog> createState() => _ExampleDialogState();
}

class _ExampleDialogState extends ConsumerState<_ExampleDialog> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  (String, Uint8List)? _packing;
  (String, Uint8List)? _invoice;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(invoiceAiRepositoryProvider);
    setState(() => _busy = true);
    var source = <IvLine>[];
    if (_packing != null) {
      final r = await ref.read(packingAiRepositoryProvider).readPacking(_packing!.$1, _packing!.$2);
      if (r case ApiSuccess(:final data)) {
        source = [
          for (final (i, x) in data.lines.indexed)
            IvLine(lineNo: i + 1, code: x.code, jan: x.jan, name: x.name, maker: x.maker, qty: x.qty, pallets: x.palletNo?.toString()),
        ];
      }
    }
    final inv = await repo.readInvoice(_invoice!.$1, _invoice!.$2);
    if (!mounted) return;
    if (inv case ApiFailure(:final message)) {
      setState(() => _busy = false);
      return pcToast(context, message);
    }
    final invoice = (inv as ApiSuccess<IvInvoice>).data;
    if (invoice.lines.isEmpty) {
      setState(() => _busy = false);
      return pcToast(context, l.ivaNothingRead);
    }
    final id = await pcRun(
        context,
        repo.saveExample(
          title: _title.text.trim().isEmpty ? _invoice!.$1 : _title.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          packingFile: _packing == null ? null : (name: _packing!.$1, bytes: _packing!.$2),
          invoiceFile: (name: _invoice!.$1, bytes: _invoice!.$2),
          sourceLines: source,
          invoice: invoice,
        ));
    if (!mounted) return;
    setState(() => _busy = false);
    if (id == null) return;
    pcToast(context, l.ivaExampleSaved(source.length, invoice.lines.length));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.pkaAddExample),
      content: SizedBox(
        width: 480,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.ivaAddExampleHelp, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('iva-example-packing'),
            onPressed: _busy
                ? null
                : () async {
                    final f = await pcPickFile();
                    if (f != null) setState(() => _packing = f);
                  },
            icon: const Icon(Icons.pallet),
            label: Text(_packing?.$1 ?? l.ivaPickPackingOptional),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('iva-example-invoice'),
            onPressed: _busy
                ? null
                : () async {
                    final f = await pcPickFile();
                    if (f != null) setState(() => _invoice = f);
                  },
            icon: const Icon(Icons.request_page_outlined),
            label: Text(_invoice?.$1 ?? l.ivaPickInvoiceFile),
          ),
          const SizedBox(height: 12),
          TextField(controller: _title, decoration: InputDecoration(isDense: true, labelText: l.pkaTitle, border: const OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: _note, decoration: InputDecoration(isDense: true, labelText: l.pcNote, border: const OutlineInputBorder())),
          if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        ]),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('iva-example-save'),
          onPressed: _busy || _invoice == null ? null : _save,
          child: Text(l.pkaReadAndKeep),
        ),
      ],
    );
  }
}
