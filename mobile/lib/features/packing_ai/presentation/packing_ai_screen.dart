import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../core/export/save_bytes.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_file_read.dart' show pcPickFile;
import '../../procurement/presentation/pc_ui.dart';
import '../data/packing_ai_export.dart';
import '../data/packing_ai_repository.dart';
import '../domain/packing_ai.dart';

/// パッキングAI: the AI proposes a packing list for an order from the past
/// examples most like it and the rules learned so far; a person looks at the
/// file and decides — taken as it is, taken as they changed it (their file),
/// or not taken. What they changed is weighed by the AI and written into the
/// rules (Markdown, in versions); every packing taken becomes an example.
class PackingAiScreen extends ConsumerWidget {
  const PackingAiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.pkaNav, style: t.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(l.pkaHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            ]),
          ),
          TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
            Tab(key: const ValueKey('pka-tab-proposals'), text: l.pkaTabProposals),
            Tab(key: const ValueKey('pka-tab-examples'), text: l.pkaTabExamples),
            Tab(key: const ValueKey('pka-tab-rules'), text: l.pkaTabRules),
          ]),
          const Divider(height: 1),
          const Expanded(child: TabBarView(children: [_Proposals(), _Examples(), _Rules()])),
        ]),
      ),
    );
  }
}

/// A long piece of work with a window saying what is going on.
Future<T?> _working<T>(BuildContext context, String what, Future<T> Function() work) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      content: Row(children: [
        const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3)),
        const SizedBox(width: 16),
        Expanded(child: Text(what)),
      ]),
    ),
  );
  try {
    return await work();
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
}

String _statusLabel(AppLocalizations l, PkProposal p) => switch (p.status) {
      'adopted' => p.changed ? l.pkaAdoptedChanged : l.pkaAdopted,
      'rejected' => l.pkaRejected,
      _ => l.pkaProposed,
    };

StatusTone _statusTone(String s) => switch (s) {
      'adopted' => StatusTone.success,
      'rejected' => StatusTone.neutral,
      _ => StatusTone.info,
    };

String _q(double? v) => v == null ? '' : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

// ── 提案 ──────────────────────────────────────────────────────────────

class _Proposals extends ConsumerWidget {
  const _Proposals();

  Future<void> _new(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ask = await showDialog<_ProposeAsk>(context: context, builder: (_) => const _ProposeDialog());
    if (ask == null || !context.mounted) return;
    final repo = ref.read(packingAiRepositoryProvider);
    final r = await _working(context, l.pkaProposing,
        () => repo.propose(title: ask.title, lines: ask.lines, constraints: ask.constraints, orderId: ask.orderId, orderFile: ask.file));
    if (r == null || !context.mounted) return;
    switch (r) {
      case ApiSuccess(:final data):
        ref.invalidate(pkProposalsProvider);
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PkProposalScreen(id: data)));
        ref.invalidate(pkProposalsProvider);
      case ApiFailure(:final message):
        pcToast(context, message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    final list = ref.watch(pkProposalsProvider);
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (rights.edit || rights.ship)
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const ValueKey('pka-new'),
            onPressed: () => _new(context, ref),
            icon: const Icon(Icons.auto_awesome),
            label: Text(l.pkaNew),
          ),
        ),
      const SizedBox(height: 12),
      list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
        data: (ps) => ps.isEmpty
            ? Text(l.pkaNoProposals, style: t.textTheme.bodyMedium)
            : Column(children: [
                for (final p in ps)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      key: ValueKey('pka-proposal-${p.id}'),
                      leading: const Icon(Icons.auto_awesome),
                      title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text([
                        '#${p.id}',
                        if (p.orderNo != null) p.orderNo!,
                        l.pkaCounts(p.palletCount, p.lineCount),
                        if (p.rulesVersion != null) '${l.pkaRulesUsed} v${p.rulesVersion}',
                        if (p.newRulesVersion != null) l.pkaRulesUpdated(p.newRulesVersion!),
                        if (p.at != null) fmtAt(p.at),
                      ].join(' · ')),
                      trailing: StatusPill(tone: _statusTone(p.status), label: _statusLabel(l, p), dense: true),
                      onTap: () async {
                        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PkProposalScreen(id: p.id)));
                        ref.invalidate(pkProposalsProvider);
                      },
                    ),
                  ),
              ]),
      ),
    ]);
  }
}

typedef _ProposeAsk = ({String title, List<PkLine> lines, String? constraints, int? orderId, PkFile? file});

/// What to propose for: an order in the system, or an order file; and what
/// to keep to this time.
class _ProposeDialog extends ConsumerStatefulWidget {
  const _ProposeDialog();

  @override
  ConsumerState<_ProposeDialog> createState() => _ProposeDialogState();
}

class _ProposeDialogState extends ConsumerState<_ProposeDialog> {
  bool _fromOrder = true;
  int? _orderId;
  String? _orderNo;
  List<PkLine> _lines = const [];
  PkFile? _file;
  bool _busy = false;
  final _title = TextEditingController();
  final _constraints = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _constraints.dispose();
    super.dispose();
  }

  /// An order's lines: what is in stock for it, else what was ordered.
  Future<void> _pickOrder(int id) async {
    setState(() => _busy = true);
    final r = await ref.read(procurementRepositoryProvider).order(id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (r case ApiSuccess(:final data)) {
        _orderId = id;
        _orderNo = data.orderNo;
        if (_title.text.trim().isEmpty) _title.text = data.orderNo;
        _lines = [
          for (final x in data.lines)
            PkLine(
              lineNo: x.lineNo,
              code: x.productCode,
              jan: x.janCode ?? x.janFound,
              name: x.name,
              maker: x.maker,
              qty: (x.stock > 0 ? x.stock : (x.confirmed ?? x.wished ?? 0)).toDouble(),
            ),
        ];
      }
    });
  }

  Future<void> _pickFile() async {
    final f = await pcPickFile();
    if (f == null || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(procurementRepositoryProvider).read(PcStepKind.inquiry, f.$1, f.$2);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (r case ApiSuccess(:final data)) {
        _file = (name: f.$1, bytes: f.$2);
        if (_title.text.trim().isEmpty) _title.text = f.$1.replaceFirst(RegExp(r'\.[^.]+$'), '');
        _lines = [
          for (final (i, x) in data.lines.indexed)
            PkLine(lineNo: i + 1, code: x.productCode, jan: x.janCode, name: x.name, maker: x.maker, qty: x.wished?.toDouble()),
        ];
      }
    });
    if (r case ApiFailure(:final message)) pcToast(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final orders = ref.watch(pcOrdersProvider(const PcFilter())).valueOrNull ?? const [];
    return AlertDialog(
      title: Text(l.pkaNew),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.pkaFromOrder), icon: const Icon(Icons.request_quote_outlined)),
              ButtonSegment(value: false, label: Text(l.pkaFromFile), icon: const Icon(Icons.upload_file)),
            ],
            selected: {_fromOrder},
            onSelectionChanged: (v) => setState(() {
              _fromOrder = v.first;
              _lines = const [];
            }),
          ),
          const SizedBox(height: 12),
          if (_fromOrder)
            DropdownButtonFormField<int>(
              key: const ValueKey('pka-order'),
              initialValue: _orderId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.pcOrderNo, border: const OutlineInputBorder()),
              items: [
                for (final o in orders)
                  DropdownMenuItem(value: o.id, child: Text([o.orderNo, if (o.title != null) o.title!].join('  '), overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => v == null ? null : _pickOrder(v),
            )
          else
            OutlinedButton.icon(
              key: const ValueKey('pka-file'),
              onPressed: _busy ? null : _pickFile,
              icon: const Icon(Icons.upload_file),
              label: Text(_file?.name ?? l.pkaPickOrderFile),
            ),
          if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
          if (_lines.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.pkaLinesRead(_lines.length, _q(_lines.fold<double>(0, (a, x) => a + (x.qty ?? 0)))),
                  key: const ValueKey('pka-lines-read')),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _title,
            decoration: InputDecoration(isDense: true, labelText: l.pkaTitle, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('pka-constraints'),
            controller: _constraints,
            maxLines: 3,
            decoration: InputDecoration(
                isDense: true, labelText: l.pkaConstraints, hintText: l.pkaConstraintsHint, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton.icon(
          key: const ValueKey('pka-propose'),
          onPressed: _lines.isEmpty || _busy
              ? null
              : () => Navigator.of(context).pop((
                    title: _title.text.trim().isEmpty ? (_orderNo ?? l.pkaSheet) : _title.text.trim(),
                    lines: _lines,
                    constraints: _constraints.text.trim().isEmpty ? null : _constraints.text.trim(),
                    orderId: _fromOrder ? _orderId : null,
                    file: _fromOrder ? null : _file,
                  )),
          icon: const Icon(Icons.auto_awesome),
          label: Text(l.pkaPropose),
        ),
      ],
    );
  }
}

/// One proposal: its pallets and why, what to watch, and — once decided —
/// what was changed and what the AI learned from it.
class PkProposalScreen extends ConsumerWidget {
  const PkProposalScreen({super.key, required this.id});

  final int id;

  Future<void> _decide(BuildContext context, WidgetRef ref, PkProposal p, String how) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(packingAiRepositoryProvider);
    PkPacking? taken;
    PkFile? file;
    if (how == 'changed') {
      final f = await pcPickFile();
      if (f == null || !context.mounted) return;
      final read = await _working(context, l.pkaReadingFile, () => repo.readPacking(f.$1, f.$2));
      if (read == null || !context.mounted) return;
      if (read case ApiFailure(:final message)) return pcToast(context, message);
      taken = (read as ApiSuccess<PkPacking>).data;
      file = (name: f.$1, bytes: f.$2);
      if (taken.lines.isEmpty) return pcToast(context, l.pkaNothingRead);
    } else {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(how == 'adopt' ? l.pkaAdoptAsk : l.pkaRejectAsk),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.pcCancel)),
            FilledButton(key: const ValueKey('pka-confirm'), onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.pkaYes)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    }
    final r = await _working(context, how == 'changed' ? l.pkaReviewing : l.pkaSaving,
        () => repo.decide(p.id, adopt: how != 'reject', taken: taken, takenFile: file));
    if (r == null || !context.mounted) return;
    switch (r) {
      case ApiSuccess(:final data):
        ref.invalidate(pkProposalProvider(p.id));
        ref.invalidate(pkRulesProvider);
        ref.invalidate(pkRulesHistoryProvider);
        ref.invalidate(pkExamplesProvider);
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
    final pr = ref.watch(pkProposalProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text('${l.pkaSheet} #$id')),
      body: pr.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (p) => ListView(padding: const EdgeInsets.all(16), children: [
          Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(p.title, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            StatusPill(tone: _statusTone(p.status), label: _statusLabel(l, p)),
            if (p.orderNo != null) Chip(label: Text(p.orderNo!)),
            if (p.orderFileName != null) Chip(avatar: const Icon(Icons.description_outlined, size: 16), label: Text(p.orderFileName!)),
          ]),
          const SizedBox(height: 8),
          Text([
            l.pkaCounts(p.pallets.length, p.inputLines.length),
            if (p.rulesVersion != null) '${l.pkaRulesUsed} v${p.rulesVersion}',
            l.pkaExamplesUsed(p.exampleIds.length),
            if (p.constraints != null) '${l.pkaConstraints}: ${p.constraints}',
          ].join(' · '), style: t.textTheme.bodySmall),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
              key: const ValueKey('pka-save-xlsx'),
              onPressed: () => saveBytes('${p.title}_${l.pkaSheet}.xlsx', buildProposalXlsx(l, p)),
              icon: const Icon(Icons.file_download_outlined),
              label: Text(l.pkaSaveXlsx),
            ),
            if (p.status == 'proposed' && (rights.edit || rights.ship)) ...[
              FilledButton.icon(
                key: const ValueKey('pka-adopt'),
                onPressed: () => _decide(context, ref, p, 'adopt'),
                icon: const Icon(Icons.check),
                label: Text(l.pkaAdopt),
              ),
              FilledButton.tonalIcon(
                key: const ValueKey('pka-adopt-changed'),
                onPressed: () => _decide(context, ref, p, 'changed'),
                icon: const Icon(Icons.upload_file),
                label: Text(l.pkaAdoptChanged),
              ),
              TextButton.icon(
                key: const ValueKey('pka-reject'),
                onPressed: () => _decide(context, ref, p, 'reject'),
                icon: const Icon(Icons.close),
                label: Text(l.pkaReject),
              ),
            ],
          ]),
          if (p.status == 'proposed')
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.pkaDecideHint, style: t.textTheme.bodySmall)),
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
          for (final pl in p.pallets) _PalletCard(pl),
        ]),
      ),
    );
  }
}

class _PalletCard extends StatelessWidget {
  const _PalletCard(this.p);

  final PkPallet p;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return Card(
      key: ValueKey('pka-pallet-${p.no}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text([
            l.pcPalletNo(p.no),
            if (p.size != null) p.size!,
            '${l.pcColQty} ${_q(p.lines.fold<double>(0, (a, x) => a + (x.qty ?? 0)))}',
            if (p.weightKg != null) l.pkaEstKg(_q(p.weightKg)),
          ].join('   '), style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          for (final x in p.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 60, child: Text('×${_q(x.qty)}', style: const TextStyle(fontWeight: FontWeight.w700))),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text([x.label, if (x.code != null && x.code != x.label) x.code!].join('  ')),
                    if (x.reason != null)
                      Text(x.reason!, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                  ]),
                ),
              ]),
            ),
        ]),
      ),
    );
  }
}

/// What a person changed, and what the AI made of it.
class _DiffCard extends StatelessWidget {
  const _DiffCard(this.p);

  final PkProposal p;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final d = p.diff!;
    String at(Map<String, double> m) => m.isEmpty ? '—' : m.entries.map((e) => 'P${e.key}×${_q(e.value)}').join(' ');
    String kind(String k) => switch (k) {
          'moved' => l.pkaKindMoved,
          'qty' => l.pkaKindQty,
          'added' => l.pkaKindAdded,
          _ => l.pkaKindRemoved,
        };
    return PcSection(
      key: const ValueKey('pka-diff'),
      title: l.pkaDiffTitle,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.pkaDiffSummary(d.palletsProposed, d.palletsTaken, d.same, d.changes.length)),
        if (d.changes.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(columns: [
              DataColumn(label: Text(l.pcColProductCode)),
              DataColumn(label: Text(l.pkaKind)),
              DataColumn(label: Text(l.pkaProposedCol)),
              DataColumn(label: Text(l.pkaTakenCol)),
            ], rows: [
              for (final c in d.changes)
                DataRow(cells: [DataCell(Text(c.label)), DataCell(Text(kind(c.kind))), DataCell(Text(at(c.proposed))), DataCell(Text(at(c.taken)))]),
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
    final list = ref.watch(pkExamplesProvider);
    final repo = ref.read(packingAiRepositoryProvider);
    Future<void> open(String? path, String? name) async {
      if (path == null) return;
      final b = await pcRun(context, repo.fileBytes(path));
      if (b != null) await saveBytes(name ?? path.split('/').last, b);
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.pkaExamplesHelp, style: t.textTheme.bodySmall),
      const SizedBox(height: 8),
      if (rights.edit || rights.ship)
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const ValueKey('pka-add-example'),
            onPressed: () async {
              final ok = await showDialog<bool>(context: context, builder: (_) => const _ExampleDialog());
              if (ok == true) ref.invalidate(pkExamplesProvider);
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
                      key: ValueKey('pka-example-${e.id}'),
                      leading: Icon(e.source == 'adopted' ? Icons.auto_awesome : Icons.inventory_2_outlined),
                      title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text([
                        e.source == 'adopted' ? l.pkaFromProposal : l.pkaUploaded,
                        l.pkaExampleCounts(e.orderCount, e.packingCount, e.palletCount),
                        if (e.note != null) e.note!,
                        if (e.at != null) fmtDay(e.at),
                      ].join(' · ')),
                      trailing: Wrap(children: [
                        if (e.orderPath != null)
                          IconButton(tooltip: e.orderFileName, icon: const Icon(Icons.description_outlined), onPressed: () => open(e.orderPath, e.orderFileName)),
                        if (e.packingPath != null)
                          IconButton(tooltip: e.packingFileName, icon: const Icon(Icons.pallet), onPressed: () => open(e.packingPath, e.packingFileName)),
                        if (rights.edit || rights.ship)
                          IconButton(
                            tooltip: l.pkaArchiveExample,
                            icon: const Icon(Icons.archive_outlined),
                            onPressed: () async {
                              if (await pcRun(context, repo.archiveExample(e.id)) != null) ref.invalidate(pkExamplesProvider);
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

/// A past order and the packing list made for it, kept as an example.
class _ExampleDialog extends ConsumerStatefulWidget {
  const _ExampleDialog();

  @override
  ConsumerState<_ExampleDialog> createState() => _ExampleDialogState();
}

class _ExampleDialogState extends ConsumerState<_ExampleDialog> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  (String, Uint8List)? _order;
  (String, Uint8List)? _packing;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(packingAiRepositoryProvider);
    setState(() => _busy = true);
    var orderLines = <PkLine>[];
    if (_order != null) {
      final r = await ref.read(procurementRepositoryProvider).read(PcStepKind.inquiry, _order!.$1, _order!.$2);
      if (r case ApiSuccess(:final data)) {
        orderLines = [
          for (final (i, x) in data.lines.indexed)
            PkLine(lineNo: i + 1, code: x.productCode, jan: x.janCode, name: x.name, maker: x.maker, qty: x.wished?.toDouble()),
        ];
      }
    }
    final packing = await repo.readPacking(_packing!.$1, _packing!.$2);
    if (!mounted) return;
    if (packing case ApiFailure(:final message)) {
      setState(() => _busy = false);
      return pcToast(context, message);
    }
    final pk = (packing as ApiSuccess<PkPacking>).data;
    final id = await pcRun(
        context,
        repo.saveExample(
          title: _title.text.trim().isEmpty ? _packing!.$1 : _title.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          orderFile: _order == null ? null : (name: _order!.$1, bytes: _order!.$2),
          packingFile: (name: _packing!.$1, bytes: _packing!.$2),
          orderLines: orderLines,
          packing: pk,
        ));
    if (!mounted) return;
    setState(() => _busy = false);
    if (id == null) return;
    pcToast(context, l.pkaExampleSaved(orderLines.length, pk.lines.length, pk.pallets.length));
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
          Text(l.pkaAddExampleHelp, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('pka-example-order'),
            onPressed: _busy
                ? null
                : () async {
                    final f = await pcPickFile();
                    if (f != null) setState(() => _order = f);
                  },
            icon: const Icon(Icons.description_outlined),
            label: Text(_order?.$1 ?? l.pkaPickOrderFile),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('pka-example-packing'),
            onPressed: _busy
                ? null
                : () async {
                    final f = await pcPickFile();
                    if (f != null) setState(() => _packing = f);
                  },
            icon: const Icon(Icons.pallet),
            label: Text(_packing?.$1 ?? l.pkaPickPackingFile),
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
          key: const ValueKey('pka-example-save'),
          onPressed: _busy || _packing == null ? null : _save,
          child: Text(l.pkaReadAndKeep),
        ),
      ],
    );
  }
}

// ── ルール（MD） ───────────────────────────────────────────────────────

class _Rules extends ConsumerWidget {
  const _Rules();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final rights = ref.watch(pcRightsProvider);
    final cur = ref.watch(pkRulesProvider);
    final hist = ref.watch(pkRulesHistoryProvider).valueOrNull ?? const <PkRules>[];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.pkaRulesHelp, style: t.textTheme.bodySmall),
      const SizedBox(height: 8),
      cur.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e', style: TextStyle(color: t.colorScheme.error)),
        data: (r) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('v${r.version}', key: const ValueKey('pka-rules-version'), style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            if (r.note != null) Text(r.note!, style: t.textTheme.bodySmall),
            if (r.at != null) Text(fmtAt(r.at), style: t.textTheme.bodySmall),
            if (rights.edit || rights.ship)
              OutlinedButton.icon(
                key: const ValueKey('pka-rules-edit'),
                onPressed: () async {
                  final saved = await showDialog<bool>(context: context, builder: (_) => _RulesEditDialog(r));
                  if (saved == true) {
                    ref.invalidate(pkRulesProvider);
                    ref.invalidate(pkRulesHistoryProvider);
                  }
                },
                icon: const Icon(Icons.edit_outlined),
                label: Text(l.pkaEditRules),
              ),
            OutlinedButton.icon(
              key: const ValueKey('pka-rules-md'),
              onPressed: () => saveBytes('packing_rules_v${r.version}.md', Uint8List.fromList(utf8.encode(r.bodyMd))),
              icon: const Icon(Icons.file_download_outlined),
              label: Text(l.pkaSaveMd),
            ),
          ]),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(r.bodyMd, key: const ValueKey('pka-rules-body'), style: t.textTheme.bodyMedium?.copyWith(height: 1.5)),
            ),
          ),
        ]),
      ),
      if (hist.length > 1) ...[
        const SizedBox(height: 16),
        Text(l.pkaRulesHistory, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        for (final h in hist.skip(1))
          ExpansionTile(
            title: Text('v${h.version}  ${h.note ?? ''}'),
            subtitle: Text([if (h.at != null) fmtAt(h.at), if (h.by != null) h.by!].join(' · ')),
            children: [Padding(padding: const EdgeInsets.all(12), child: SelectableText(h.bodyMd))],
          ),
      ],
    ]);
  }
}

class _RulesEditDialog extends ConsumerStatefulWidget {
  const _RulesEditDialog(this.rules);

  final PkRules rules;

  @override
  ConsumerState<_RulesEditDialog> createState() => _RulesEditDialogState();
}

class _RulesEditDialogState extends ConsumerState<_RulesEditDialog> {
  late final _body = TextEditingController(text: widget.rules.bodyMd);
  final _note = TextEditingController();

  @override
  void dispose() {
    _body.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.pkaEditRules),
      content: SizedBox(
        width: 720,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            key: const ValueKey('pka-rules-text'),
            controller: _body,
            minLines: 14,
            maxLines: 24,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          TextField(controller: _note, decoration: InputDecoration(isDense: true, labelText: l.pkaRulesNote, border: const OutlineInputBorder())),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('pka-rules-save'),
          onPressed: () async {
            final v = await pcRun(context,
                ref.read(packingAiRepositoryProvider).saveRules(_body.text, note: _note.text.trim().isEmpty ? l.pkaEditedByHand : _note.text.trim()));
            if (v != null && context.mounted) Navigator.of(context).pop(true);
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}
