import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_result.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/catalog.dart';
import '../../catalog/presentation/catalog_screen.dart' show catReadPdf;
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/procurement.dart' show PcFoundJan;
import '../../procurement/presentation/pc_ui.dart';
import '../../procurement/presentation/price_panel.dart';
import '../data/knowledge_repository.dart';
import '../domain/knowledge.dart';

/// 商品ナレッジ: what the system has learned of each 品番 — JAN, name, weight,
/// size — and where from. Filled as orders are read (what is known first,
/// then the catalogs, then trusted web pages), looked up here for a list of
/// 品番, set or put right by hand; and taught new catalogs (an e-book URL, a
/// PDF) and sites to look at first.
class KnowledgeScreen extends ConsumerStatefulWidget {
  const KnowledgeScreen({super.key});

  @override
  ConsumerState<KnowledgeScreen> createState() => _KnowledgeScreenState();
}

class _KnowledgeScreenState extends ConsumerState<KnowledgeScreen> {
  final _q = TextEditingController();
  KnowledgeFilter _f = (q: null, missing: null);

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _refresh() => ref.invalidate(knowledgePageProvider);

  Future<void> _edit([KnowledgeEntry? e]) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => _EditDialog(entry: e));
    if (ok == true) _refresh();
  }

  Future<void> _teach() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const _TeachDialog());
    if (ok == true) _refresh();
  }

  /// A list of 品番 looked up — what is known, then the catalogs, then the
  /// web — and kept; a few at a time, with how far it has come.
  Future<void> _lookup() async {
    final l = AppLocalizations.of(context);
    final asked = await showDialog<List<(String, String?)>>(context: context, builder: (_) => const _LookupDialog());
    if (asked == null || asked.isEmpty || !mounted) return;
    final repo = ref.read(procurementRepositoryProvider);
    final done = ValueNotifier<(int, int)>((0, asked.length));
    var stop = false;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l.knLooking),
        content: ValueListenableBuilder<(int, int)>(
          valueListenable: done,
          builder: (_, v, __) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.knLookingHint),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: v.$2 == 0 ? null : v.$1 / v.$2),
            const SizedBox(height: 6),
            Text(l.pcFindingJansCount(v.$1, v.$2)),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () {
              stop = true;
              Navigator.of(ctx).pop();
            },
            child: Text(l.pcStopHere),
          ),
        ],
      ),
    );
    var todo = [for (var i = 0; i < asked.length; i++) i];
    var jan = 0, weight = 0;
    for (var round = 0; round < 40 && todo.isNotEmpty && !stop; round++) {
      final r = await repo.findJans([for (final i in todo) (i, asked[i].$1, asked[i].$2, null)]);
      if (r is! ApiSuccess) break;
      final (found, pending) = (r as ApiSuccess<(Map<int, PcFoundJan>, List<int>)>).data;
      for (final e in found.entries) {
        if (pending.contains(e.key)) continue;
        if (e.value.jan != null) jan++;
        if (e.value.weightG != null) weight++;
      }
      if (pending.length >= todo.length) break;
      todo = pending;
      done.value = (asked.length - todo.length, asked.length);
    }
    if (!stop && mounted) Navigator.of(context, rootNavigator: true).pop();
    done.dispose();
    if (!mounted) return;
    pcToast(context, l.knLookupDone(asked.length, jan, weight));
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final page = ref.watch(knowledgePageProvider(_f));
    final rights = ref.watch(pcRightsProvider);
    final p = page.valueOrNull;
    Widget chip(String? missing, String label, int? n) => ChoiceChip(
          key: ValueKey('kn-filter-${missing ?? 'all'}'),
          label: Text(n == null ? label : '$label $n'),
          selected: _f.missing == missing,
          onSelected: (_) => setState(() => _f = (q: _f.q, missing: missing)),
        );
    return Scaffold(
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.knNav, style: t.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(l.knHelp, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(
            key: const ValueKey('kn-lookup'),
            onPressed: _lookup,
            icon: const Icon(Icons.travel_explore),
            label: Text(l.knLookup),
          ),
          if (rights.edit) ...[
            OutlinedButton.icon(
              key: const ValueKey('kn-teach'),
              onPressed: _teach,
              icon: const Icon(Icons.add_link),
              label: Text(l.knTeach),
            ),
            OutlinedButton.icon(
              key: const ValueKey('kn-add'),
              onPressed: () => _edit(),
              icon: const Icon(Icons.add),
              label: Text(l.knAdd),
            ),
          ],
          TextButton.icon(
            onPressed: () => context.go(AppRoutes.catalogs),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(l.knPdfShelf),
          ),
          TextButton.icon(
            key: const ValueKey('kn-packing-ai'),
            onPressed: () => context.go(AppRoutes.packingAi),
            icon: const Icon(Icons.auto_awesome),
            label: Text(l.pkaNavLink),
          ),
          TextButton.icon(
            key: const ValueKey('kn-invoice-ai'),
            onPressed: () => context.go(AppRoutes.invoiceAi),
            icon: const Icon(Icons.request_page_outlined),
            label: Text(l.ivaNav),
          ),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(
            width: 300,
            child: TextField(
              key: const ValueKey('kn-q'),
              controller: _q,
              onSubmitted: (v) => setState(() => _f = (q: v.trim().isEmpty ? null : v.trim(), missing: _f.missing)),
              decoration: InputDecoration(
                  isDense: true, prefixIcon: const Icon(Icons.search), hintText: l.knSearchHint, border: const OutlineInputBorder()),
            ),
          ),
          chip(null, l.pcFilterAll, p?.total),
          chip('jan', l.knNoJan, p?.noJan),
          chip('weight', l.knNoWeight, p?.noWeight),
          chip('size', l.knNoSize, p?.noSize),
        ]),
        const SizedBox(height: 8),
        // What each supplier asks for what was searched (0275): 発注・税務 only.
        if (rights.edit) ...[PcPricePanel(q: _f.q), const SizedBox(height: 12)],
        page.when(
          loading: () => const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Text('$e', style: TextStyle(color: t.colorScheme.error)),
              TextButton(onPressed: _refresh, child: Text(l.knRetry)),
            ]),
          ),
          data: (p) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (p.rows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  Icon(Icons.lightbulb_outline, size: 40, color: t.colorScheme.outline),
                  const SizedBox(height: 8),
                  Text(l.knEmpty, textAlign: TextAlign.center, style: t.textTheme.bodyMedium),
                ]),
              )
            else
              PcSection(title: '${l.knNav} (${p.rows.length})', padding: false, child: _Table(p.rows, onTap: rights.edit ? _edit : null)),
            const SizedBox(height: 16),
            PcSection(
              key: const ValueKey('kn-sources'),
              title: '${l.knSources} (${p.sources.length})',
              child: p.sources.isEmpty
                  ? Text(l.knSourcesEmpty, style: t.textTheme.bodySmall)
                  : Column(children: [
                      for (final s in p.sources)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(switch (s.kind) {
                            'viewer' => Icons.menu_book_outlined,
                            'pdf' => Icons.picture_as_pdf_outlined,
                            _ => Icons.public,
                          }),
                          title: Text(s.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text([_kindLabel(l, s.kind), if (s.maker != null) s.maker!, if (s.note != null) s.note!].join(' · ')),
                        ),
                    ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

String _kindLabel(AppLocalizations l, String kind) => switch (kind) {
      'viewer' => l.knKindViewer,
      'pdf' => l.knKindPdf,
      'site' => l.knKindSite,
      _ => l.knKindBad,
    };

class _Table extends StatelessWidget {
  const _Table(this.rows, {this.onTap});

  final List<KnowledgeEntry> rows;
  final void Function(KnowledgeEntry)? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    String from(KnowledgeEntry e, String k) => pcJanSourceLabel(l, e.sources[k] ?? (e.verified ? 'manual' : e.source));
    Widget cell(String? v, {String? tip}) {
      final text = Text(v ?? '—', style: v == null ? TextStyle(color: t.colorScheme.outline) : null);
      return tip == null || v == null ? text : Tooltip(message: tip, child: text);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        key: const ValueKey('kn-table'),
        showCheckboxColumn: false,
        columnSpacing: 18,
        columns: [
          DataColumn(label: Text(l.pcColProductCode)),
          DataColumn(label: Text(l.pcColMaker)),
          DataColumn(label: Text(l.pcColJan)),
          DataColumn(label: Text(l.pcColName)),
          DataColumn(label: Text(l.knWeightG), numeric: true),
          DataColumn(label: Text(l.knSizeMm)),
          DataColumn(label: Text(l.pcColNameEn)),
          DataColumn(label: Text(l.ivaHs)),
          DataColumn(label: Text(l.ivaOrigin)),
          DataColumn(label: Text(l.knSource)),
          DataColumn(label: Text(l.knUpdated)),
        ],
        rows: [
          for (final e in rows)
            DataRow(
              key: ValueKey('kn-row-${e.id}'),
              onSelectChanged: onTap == null ? null : (_) => onTap!(e),
              cells: [
                DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(e.code, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (e.verified) ...[
                    const SizedBox(width: 4),
                    Tooltip(message: l.knVerified, child: Icon(Icons.verified, size: 16, color: t.colorScheme.primary)),
                  ],
                ])),
                DataCell(cell(e.maker)),
                DataCell(cell(e.jan, tip: from(e, 'jan'))),
                DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 260), child: cell(e.name, tip: from(e, 'name')))),
                DataCell(cell(e.weightG == null ? null : knNum(e.weightG!), tip: from(e, 'weight'))),
                DataCell(cell(e.size, tip: from(e, 'size'))),
                DataCell(ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200), child: cell(e.nameEn, tip: from(e, 'name_en')))),
                DataCell(cell(e.hsCode, tip: from(e, 'hs'))),
                DataCell(cell(e.origin, tip: from(e, 'origin'))),
                DataCell(Text([
                  pcJanSourceLabel(l, e.verified ? 'manual' : e.source),
                  if (e.catalog != null) e.catalog!,
                  if (e.page != null) 'p.${e.page}',
                ].join(' '), style: t.textTheme.bodySmall)),
                DataCell(Text(e.at == null ? '' : fmtDay(e.at), style: t.textTheme.bodySmall)),
              ],
            ),
        ],
      ),
    );
  }
}

/// 品番 to look up: one a line ("メーカー<TAB>品番" or "メーカー,品番" also).
class _LookupDialog extends StatefulWidget {
  const _LookupDialog();

  @override
  State<_LookupDialog> createState() => _LookupDialogState();
}

class _LookupDialogState extends State<_LookupDialog> {
  final _codes = TextEditingController();
  final _maker = TextEditingController();

  @override
  void dispose() {
    _codes.dispose();
    _maker.dispose();
    super.dispose();
  }

  List<(String, String?)> _parse() {
    final maker = _maker.text.trim().isEmpty ? null : _maker.text.trim();
    return [
      for (final line in _codes.text.split(RegExp(r'[\r\n]+')))
        if (line.trim().isNotEmpty)
          if (line.split(RegExp(r'[\t,]')) case [final m, final c, ...] when c.trim().isNotEmpty)
            (c.trim(), m.trim().isEmpty ? maker : m.trim())
          else
            (line.trim(), maker),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.knLookup),
      content: SizedBox(
        width: 460,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.knLookupHint),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('kn-lookup-codes'),
            controller: _codes,
            minLines: 5,
            maxLines: 12,
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'AW-165HB-E\nSBS-1500M'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _maker,
            decoration: InputDecoration(isDense: true, labelText: l.knMakerAll, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('kn-lookup-go'),
          onPressed: () => Navigator.of(context).pop(_parse()),
          child: Text(l.knLookupGo),
        ),
      ],
    );
  }
}

/// One product set or put right by hand (trusted over what was found).
class _EditDialog extends ConsumerStatefulWidget {
  const _EditDialog({this.entry});

  final KnowledgeEntry? entry;

  @override
  ConsumerState<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends ConsumerState<_EditDialog> {
  late final e = widget.entry;
  late final _code = TextEditingController(text: e?.code ?? '');
  late final _maker = TextEditingController(text: e?.maker ?? '');
  late final _jan = TextEditingController(text: e?.jan ?? '');
  late final _name = TextEditingController(text: e?.name ?? '');
  late final _nameEn = TextEditingController(text: e?.nameEn ?? '');
  late final _hs = TextEditingController(text: e?.hsCode ?? '');
  late final _origin = TextEditingController(text: e?.origin ?? '');
  late final _weight = TextEditingController(text: e?.weightG == null ? '' : knNum(e!.weightG!));
  late final _w = TextEditingController(text: e?.widthMm == null ? '' : knNum(e!.widthMm!));
  late final _d = TextEditingController(text: e?.depthMm == null ? '' : knNum(e!.depthMm!));
  late final _h = TextEditingController(text: e?.heightMm == null ? '' : knNum(e!.heightMm!));
  late final _url = TextEditingController(text: e?.sourceUrl ?? '');
  late final _note = TextEditingController(text: e?.note ?? '');

  @override
  void dispose() {
    for (final c in [_code, _maker, _jan, _name, _nameEn, _hs, _origin, _weight, _w, _d, _h, _url, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _t(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
  double? _n(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', ''));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final repo = ref.read(knowledgeRepositoryProvider);
    Widget f(TextEditingController c, String label, {double width = 220, bool number = false, Key? key}) => SizedBox(
          width: width,
          child: TextField(
            key: key,
            controller: c,
            keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
            decoration: InputDecoration(isDense: true, labelText: label, border: const OutlineInputBorder()),
          ),
        );
    return AlertDialog(
      title: Text(e == null ? l.knAdd : '${e!.code} ${e!.maker ?? ''}'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Wrap(spacing: 8, runSpacing: 10, children: [
            f(_code, '${l.pcColProductCode} *', key: const ValueKey('kn-edit-code')),
            f(_maker, l.pcColMaker),
            f(_jan, l.pcColJan, key: const ValueKey('kn-edit-jan')),
            f(_weight, l.knWeightG, width: 140, number: true, key: const ValueKey('kn-edit-weight')),
            f(_name, l.pcColName, width: 448),
            f(_nameEn, l.pcColNameEn, width: 448),
            f(_hs, l.ivaHs, key: const ValueKey('kn-edit-hs')),
            f(_origin, l.ivaOrigin, key: const ValueKey('kn-edit-origin')),
            f(_w, l.knWidth, width: 140, number: true),
            f(_d, l.knDepth, width: 140, number: true),
            f(_h, l.knHeight, width: 140, number: true),
            f(_url, l.knSourceUrl, width: 448),
            f(_note, l.pcNote, width: 448),
          ]),
        ),
      ),
      actions: [
        if (e?.id != null)
          TextButton(
            onPressed: () async {
              final ok = await pcRun(context, repo.archive(e!.id!));
              if (ok != null && context.mounted) Navigator.of(context).pop(true);
            },
            child: Text(l.knArchive),
          ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('kn-edit-save'),
          onPressed: () async {
            if (_t(_code) == null) return pcToast(context, l.knCodeRequired);
            final id = await pcRun(
                context,
                repo.save(KnowledgeEntry(
                  id: e?.id,
                  code: _t(_code)!,
                  maker: _t(_maker),
                  jan: _t(_jan),
                  name: _t(_name),
                  nameEn: _t(_nameEn),
                  hsCode: _t(_hs),
                  origin: _t(_origin),
                  weightG: _n(_weight),
                  widthMm: _n(_w),
                  depthMm: _n(_d),
                  heightMm: _n(_h),
                  sourceUrl: _t(_url),
                  note: _t(_note),
                )));
            if (id != null && context.mounted) Navigator.of(context).pop(true);
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}

/// A catalog or site taught: an e-book URL (read page by page by the
/// system), a PDF URL (taken into the catalog folder and read here), or any
/// other page (the web search looks there first for that maker).
class _TeachDialog extends ConsumerStatefulWidget {
  const _TeachDialog();

  @override
  ConsumerState<_TeachDialog> createState() => _TeachDialogState();
}

class _TeachDialogState extends ConsumerState<_TeachDialog> {
  final _url = TextEditingController();
  final _maker = TextEditingController();
  final _note = TextEditingController();
  int _year = DateTime.now().year;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_url, _maker, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _go() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(knowledgeRepositoryProvider);
    final url = _url.text.trim();
    final maker = _maker.text.trim().isEmpty ? null : _maker.text.trim();
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final kind = knowledgeUrlKind(url);
    if (kind == 'bad') return pcToast(context, l.knKindBad);
    setState(() => _busy = true);
    switch (kind) {
      case 'viewer':
        final id = await pcRun(context, repo.syncViewer(url));
        if (id != null && mounted) await pcRun(context, repo.addSource(url, 'viewer', maker: maker, note: note, janCatalogId: id));
      case 'pdf':
        final got = await pcRun(context, repo.fetchPdf(url, year: _year, maker: maker));
        if (got != null && mounted) {
          final (id, path, fileName) = got;
          await catReadPdf(context, ref,
              CatalogFile(id: id, year: _year, name: fileName.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), ''),
                  fileName: fileName, path: path, maker: maker),
              null);
        }
      default:
        await pcRun(context, repo.addSource(url, 'site', maker: maker, note: note));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    pcToast(context, l.knTaught);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final kind = _url.text.trim().isEmpty ? null : knowledgeUrlKind(_url.text);
    return AlertDialog(
      title: Text(l.knTeach),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.knTeachHelp, style: t.textTheme.bodySmall),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('kn-teach-url'),
            controller: _url,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(isDense: true, labelText: 'URL', border: OutlineInputBorder(), hintText: 'https://…'),
          ),
          if (kind != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                Icon(kind == 'bad' ? Icons.error_outline : Icons.info_outline, size: 16,
                    color: kind == 'bad' ? t.colorScheme.error : t.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(child: Text(_kindLabel(l, kind), key: const ValueKey('kn-teach-kind'), style: t.textTheme.bodySmall)),
              ]),
            ),
          const SizedBox(height: 10),
          TextField(
            controller: _maker,
            decoration: InputDecoration(isDense: true, labelText: l.pcColMaker, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          if (kind == 'pdf')
            DropdownButtonFormField<int>(
              initialValue: _year,
              decoration: InputDecoration(isDense: true, labelText: l.knYear, border: const OutlineInputBorder()),
              items: [for (var y = DateTime.now().year + 1; y >= DateTime.now().year - 5; y--) DropdownMenuItem(value: y, child: Text('$y'))],
              onChanged: (v) => setState(() => _year = v ?? _year),
            )
          else
            TextField(
              controller: _note,
              decoration: InputDecoration(isDense: true, labelText: l.pcNote, border: const OutlineInputBorder()),
            ),
          if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        ]),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('kn-teach-go'),
          onPressed: _busy || kind == null || kind == 'bad' ? null : _go,
          child: Text(l.knTeachGo),
        ),
      ],
    );
  }
}
