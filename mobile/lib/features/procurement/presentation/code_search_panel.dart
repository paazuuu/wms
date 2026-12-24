import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/jan_photos.dart';
import '../../catalog/presentation/jan_picture_grid.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'order_fill.dart';
import 'pc_ui.dart';

IconData _sourceIcon(String? s) => switch (s) {
      'library' => Icons.inventory_2_outlined,
      'supplier' => Icons.storefront_outlined,
      'history' => Icons.history,
      'web' => Icons.public,
      'catalog' => Icons.menu_book_outlined,
      _ => Icons.search,
    };

/// 品番で探して追加: a 品番 typed in part (and a maker, if known) looked up
/// as one types — in our products, the codes suppliers use, earlier orders,
/// what the web gave before and the makers' catalogs — each candidate with
/// its JAN, maker, name and where it came from (a bit of the catalog line to
/// judge by); the one picked becomes a line with all that filled in.
/// 画像なし is that list; 画像あり (0308, being tried out) shows the same
/// candidates as pictures — and, with nothing typed, every product that has
/// a picture.
class PcCodeSearchPanel extends ConsumerStatefulWidget {
  const PcCodeSearchPanel({super.key, required this.onPick});

  final void Function(PcCodeHit hit) onPick;

  @override
  ConsumerState<PcCodeSearchPanel> createState() => _PcCodeSearchPanelState();
}

class _PcCodeSearchPanelState extends ConsumerState<PcCodeSearchPanel> {
  final _q = TextEditingController();
  final _maker = TextEditingController();
  Timer? _wait;
  List<PcCodeHit>? _hits;
  String? _error;
  bool _busy = false;
  int _asked = 0;

  /// The products with a picture (画像あり, nothing typed).
  List<PcCodeHit>? _gallery;

  /// How far the kept Excels are read for their pictures.
  (int, int)? _collecting;

  @override
  void initState() {
    super.initState();
    if (ref.read(pictureModeProvider)) _loadGallery();
  }

  String? get _makerText => _maker.text.trim().isEmpty ? null : _maker.text.trim();

  Future<void> _loadGallery() async {
    final maker = _makerText;
    final r = await ref.read(procurementRepositoryProvider).photoGallery(maker: maker);
    if (!mounted || maker != _makerText) return;
    setState(() => _gallery = r.when(success: (d) => d, failure: (_) => const []));
  }

  /// The Excels kept in 書類 (wish lists, and what suppliers sent) read for
  /// the pictures on their rows, one after another.
  Future<void> _collect() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final photos = ref.read(janPhotoRepositoryProvider);
    final docs = await pcRun(context, repo.docsList());
    if (docs == null || !mounted) return;
    final xlsx = [
      for (final d in docs)
        if ((d.received || d.doc.kind == 'order_sheet') && RegExp(r'\.xls[xm]$', caseSensitive: false).hasMatch(d.doc.fileName)) d.doc
    ];
    var kept = 0, failed = 0;
    for (final (i, d) in xlsx.indexed) {
      setState(() => _collecting = (i + 1, xlsx.length));
      switch (await repo.fileBytes(d.path)) {
        case ApiSuccess(:final data):
          kept += await keepSheetPhotos(() => photos, d.fileName, data);
        case ApiFailure():
          failed++;
      }
      if (!mounted) return;
    }
    setState(() => _collecting = null);
    pcToast(context, [l.picFromDocsDone('${xlsx.length - failed}', '$kept'), if (failed > 0) l.picFromDocsFailed('$failed')].join('\n'));
    if (kept > 0) ref.read(janPhotosKeptProvider.notifier).state++;
  }

  @override
  void dispose() {
    _wait?.cancel();
    _q.dispose();
    _maker.dispose();
    super.dispose();
  }

  void _later() {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() async {
    final q = _q.text.trim();
    if (q.replaceAll(RegExp(r'[^A-Za-z0-9ぁ-んァ-ヶ一-龠]'), '').length < 2) {
      // An answer still on its way is for what was typed before.
      _asked++;
      setState(() {
        _hits = null;
        _busy = false;
      });
      if (ref.read(pictureModeProvider)) await _loadGallery();
      return;
    }
    final n = ++_asked;
    setState(() => _busy = true);
    final r = await ref
        .read(procurementRepositoryProvider)
        .codeSearch(q, maker: _makerText, limit: ref.read(pictureModeProvider) ? 60 : 20);
    if (!mounted || n != _asked) return;
    setState(() {
      _busy = false;
      switch (r) {
        case ApiSuccess(:final data):
          _hits = data;
          _error = null;
        case ApiFailure(:final message):
          _error = message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final hits = _hits;
    final pictures = ref.watch(pictureModeProvider);
    final canEdit = ref.watch(pcRightsProvider).edit;
    ref.listen(pictureModeProvider, (_, on) {
      if (on) _search();
    });
    ref.listen(janPhotosKeptProvider, (_, __) {
      if (ref.read(pictureModeProvider) && _hits == null) _loadGallery();
    });
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Align(alignment: Alignment.centerLeft, child: PictureModeSwitch()),
      const SizedBox(height: 8),
      Text(pictures ? '${l.codeSearchHelp}\n${l.picHelp}' : l.codeSearchHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        SizedBox(
          width: 320,
          child: TextField(
            key: const ValueKey('code-search'),
            controller: _q,
            onChanged: (_) => _later(),
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.manage_search),
              hintText: l.codeSearchHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        SizedBox(
          width: 180,
          child: TextField(
            key: const ValueKey('code-search-maker'),
            controller: _maker,
            onChanged: (_) => _later(),
            decoration: InputDecoration(isDense: true, hintText: l.codeSearchMaker, border: const OutlineInputBorder()),
          ),
        ),
      ]),
      if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: TextStyle(color: t.colorScheme.error))),
      if (hits != null && hits.isEmpty && !_busy)
        Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.codeSearchNone, style: t.textTheme.bodySmall)),
      if (pictures) ...[
        if (canEdit) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const ValueKey('picture-collect'),
              onPressed: _collecting == null ? _collect : null,
              icon: const Icon(Icons.table_view_outlined),
              label: Text(_collecting == null ? l.picFromDocs : l.picFromDocsAt('${_collecting!.$1}', '${_collecting!.$2}')),
            ),
          ),
        ],
        const SizedBox(height: 8),
        if (hits == null && _gallery != null && _gallery!.isEmpty)
          Text(l.picGalleryNone, style: t.textTheme.bodySmall)
        else if ((hits ?? _gallery ?? const <PcCodeHit>[]) case final show when show.isNotEmpty)
          JanPictureGrid(
            key: ValueKey(('pictures', ref.watch(janPhotosKeptProvider))),
            canEdit: canEdit,
            items: [
              for (final h in show)
                PictureItem(
                  jan: h.jan,
                  title: h.code ?? h.name ?? '—',
                  lines: [if (h.maker != null) h.maker!, if (h.name != null) h.name!, pcHitSource(l, h)],
                  onTap: () => widget.onPick(h),
                ),
            ],
          ),
      ] else if (hits != null && hits.isNotEmpty)
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 340),
          child: ListView.separated(
            key: const ValueKey('code-hits'),
            shrinkWrap: true,
            padding: const EdgeInsets.only(top: 8),
            itemCount: hits.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final h = hits[i];
              return ListTile(
                key: ValueKey('code-hit-$i'),
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Tooltip(message: pcHitSource(l, h), child: Icon(_sourceIcon(h.source), size: 20)),
                title: Text([h.code ?? '—', if (h.maker != null) h.maker!].join('  ·  '),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (h.name != null) Text(h.name!, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(['JAN ${h.jan ?? '—'}', pcHitSource(l, h)].join('  ·  '), style: t.textTheme.bodySmall),
                  if (h.snippet != null)
                    Text(h.snippet!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                ]),
                trailing: FilledButton.tonal(
                  key: ValueKey('code-hit-add-$i'),
                  onPressed: () => widget.onPick(h),
                  child: Text(l.codeSearchAdd),
                ),
              );
            },
          ),
        ),
    ]);
  }
}
