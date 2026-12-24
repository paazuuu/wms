import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/export/save_bytes.dart';
import '../../../core/ui/open_window.dart';
import '../../../core/ui/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../data/catalog_repository.dart';
import '../data/pdf_text.dart';
import '../domain/catalog.dart';
import 'jan_picture_grid.dart';

/// Who may keep catalogs: those who manage orders or products.
final catalogCanEditProvider = Provider<bool>((ref) {
  final u = ref.watch(authControllerProvider).user;
  if (u == null) return false;
  return u.roles.contains('system_admin') ||
      u.permissions.contains('purchase_order.manage') ||
      u.permissions.contains('product.manage');
});

/// カタログ: the makers' catalogs kept in the WMS, by year and maker — this
/// year's PDF 総合カタログ, price lists — with the catalogs read from the
/// makers' web viewers; and a search inside all of them (品番, JAN, a word).
/// A PDF kept is read for its JANs, which the 品番 → JAN checks then use.
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  CatalogFilter _f = const CatalogFilter();
  final _q = TextEditingController();
  final _find = TextEditingController();
  List<CatalogHit>? _hits;
  bool _searching = false;

  /// What the search looks at, and in whose catalogs (0261).
  CatalogField _field = CatalogField.all;
  String? _findMaker;
  int? _findCatalog;
  bool _checking = false;

  @override
  void dispose() {
    _q.dispose();
    _find.dispose();
    super.dispose();
  }

  void _refresh() => ref.invalidate(catalogShelfProvider);

  Future<void> _search() async {
    final q = _find.text.trim();
    if (q.length < 2) return setState(() => _hits = null);
    setState(() => _searching = true);
    final r = await ref.read(catalogRepositoryProvider).searchBy(q, field: _field, maker: _findMaker, catalogId: _findCatalog);
    if (!mounted) return;
    setState(() {
      _searching = false;
      _hits = r.when(success: (d) => d, failure: (_) => const []);
    });
  }

  Future<void> _upload(CatalogShelf shelf) async {
    final r = await FilePicker.platform.pickFiles(withData: true, allowMultiple: true);
    final files = [
      for (final f in r?.files ?? const <PlatformFile>[])
        if (f.bytes != null) f
    ];
    if (files.isEmpty || !mounted) return;
    final meta = await showDialog<_UploadMeta>(
      context: context,
      builder: (_) => _UploadDialog(files: [for (final f in files) f.name], makers: shelf.makers),
    );
    if (meta == null || !mounted) return;
    final l = AppLocalizations.of(context);
    final repo = ref.read(catalogRepositoryProvider);
    for (final f in files) {
      if (!mounted) return;
      final name = files.length == 1 && meta.name.isNotEmpty ? meta.name : f.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
      final id = await pcRun(
          context, repo.keep(year: meta.year, fileName: f.name, bytes: f.bytes!, maker: meta.maker, name: name, note: meta.note));
      if (!mounted) return;
      if (id == null) continue;
      pcToast(context, l.catKept(f.name));
      if (meta.readJans && f.name.toLowerCase().endsWith('.pdf')) {
        await _read(
            CatalogFile(id: id, year: meta.year, name: name, fileName: f.name, path: '', maker: meta.maker, note: meta.note),
            f.bytes!);
      }
    }
    _refresh();
  }

  /// Every site and web catalog asked for its page; those gone are shown.
  Future<void> _checkLinks() async {
    final l = AppLocalizations.of(context);
    setState(() => _checking = true);
    final r = await ref.read(catalogRepositoryProvider).checkLinks();
    if (!mounted) return;
    setState(() => _checking = false);
    r.when(success: (v) => pcToast(context, l.catLinksChecked(v.$1, v.$2)), failure: (f) => pcToast(context, f.message));
    _refresh();
  }

  /// A catalog by its address: a maker's web viewer (read for its JANs every
  /// month), a PDF (taken in and read), or a maker's site (where the web
  /// search looks first).
  Future<void> _addUrl(CatalogShelf shelf) async {
    final got = await showDialog<_UrlMeta>(context: context, builder: (_) => _UrlDialog(makers: shelf.makers));
    if (got == null || !mounted) return;
    final l = AppLocalizations.of(context);
    final repo = ref.read(catalogRepositoryProvider);
    switch (catUrlKind(got.url)) {
      case CatUrlKind.viewer:
        if (await pcRun(context, repo.addWebViewer(got.url)) != null && mounted) pcToast(context, l.catAdded);
      case CatUrlKind.pdf:
        final file = await pcRun(context, repo.fetchPdf(got.url, year: got.year, maker: got.maker, name: got.name));
        if (file != null && mounted) await _read(file, null);
      case CatUrlKind.site:
        if (await pcRun(context, repo.saveSite(url: got.url, maker: got.maker, note: got.note)) != null && mounted) {
          pcToast(context, l.catAdded);
        }
    }
    _refresh();
  }

  Future<void> _read(CatalogFile file, List<int>? given) async {
    await catReadPdf(context, ref, file, given);
    _refresh();
  }

  Future<void> _open(CatalogFile file) async {
    final tab = file.isPdf ? openHtmlTab() : null;
    final b = await pcRun(context, ref.read(catalogRepositoryProvider).bytes(file.path));
    if (b == null) {
      tab?.close();
      return;
    }
    if (tab != null) {
      tab.showBytes(b, 'application/pdf');
    } else {
      await saveBytes(file.fileName, b);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final shelf = ref.watch(catalogShelfProvider(_f));
    final canEdit = ref.watch(catalogCanEditProvider);
    return Scaffold(
      floatingActionButton: canEdit && shelf.hasValue
          ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
              FloatingActionButton.extended(
                heroTag: 'catalog-add-url',
                key: const ValueKey('catalog-add-url'),
                onPressed: () => _addUrl(shelf.value!),
                icon: const Icon(Icons.link),
                label: Text(l.catAddUrl),
              ),
              const SizedBox(height: 10),
              FloatingActionButton.extended(
                heroTag: 'catalog-upload',
                key: const ValueKey('catalog-upload'),
                onPressed: () => _upload(shelf.value!),
                icon: const Icon(Icons.upload_file),
                label: Text(l.catUpload),
              ),
            ])
          : null,
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
          Text(l.catTitle, style: t.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(l.catHint, style: t.textTheme.bodySmall),
          const SizedBox(height: 12),
          PcSection(
            title: l.catSearchTitle,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('catalog-find'),
                    controller: _find,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                        isDense: true,
                        prefixIcon: const Icon(Icons.manage_search),
                        hintText: l.catSearchHint,
                        border: const OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(onPressed: _search, child: Text(l.search)),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                const PictureModeSwitch(),
                for (final f in CatalogField.values)
                  ChoiceChip(
                    key: ValueKey('find-field-${f.name}'),
                    label: Text(catFieldLabel(l, f)),
                    selected: _field == f,
                    onSelected: (_) {
                      setState(() => _field = f);
                      if (_find.text.trim().length >= 2) _search();
                    },
                  ),
                DropdownButton<String?>(
                  key: const ValueKey('find-maker'),
                  value: (shelf.valueOrNull?.makers ?? const <String>[]).contains(_findMaker) ? _findMaker : null,
                  hint: Text(l.catAllMakers),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.catAllMakers)),
                    for (final m in shelf.valueOrNull?.makers ?? const <String>[]) DropdownMenuItem(value: m, child: Text(m)),
                  ],
                  onChanged: (m) {
                    setState(() => _findMaker = m);
                    if (_find.text.trim().length >= 2) _search();
                  },
                ),
                DropdownButton<int?>(
                  key: const ValueKey('find-catalog'),
                  value: _findCatalog,
                  hint: Text(l.catAllCatalogs),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.catAllCatalogs)),
                    for (final c in catSearchableCatalogs(shelf.valueOrNull))
                      DropdownMenuItem(
                          value: c.$1, child: SizedBox(width: 260, child: Text(c.$2, overflow: TextOverflow.ellipsis))),
                  ],
                  onChanged: (v) {
                    setState(() => _findCatalog = v);
                    if (_find.text.trim().length >= 2) _search();
                  },
                ),
              ]),
              if (_searching) const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator()),
              if (_hits != null && !_searching) ...[
                const SizedBox(height: 8),
                Text(l.catHits(_hits!.length), style: t.textTheme.bodySmall),
                if (ref.watch(pictureModeProvider) && _hits!.isNotEmpty) ...[
                  Text(l.picCatHelp, style: t.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  JanPictureGrid(
                    canEdit: canEdit || ref.watch(pcRightsProvider).edit,
                    maxHeight: 640,
                    items: [
                      for (final h in _hits!)
                        PictureItem(
                          jan: h.jan,
                          title: h.lineText ?? h.codeHint ?? h.catalog,
                          lines: [h.catalog, [if (h.year != null) l.catYear(h.year!), if (h.page != null) l.catPage(h.page!)].join(' · ')],
                          onTap: () => _openHit(context, ref, h),
                        ),
                    ],
                  ),
                ] else
                  for (final h in _hits!) _HitTile(h),
              ],
            ]),
          ),
          if (shelf.valueOrNull case final sh? when sh.goneCount > 0) ...[
            const SizedBox(height: 12),
            _GoneAlert(shelf: sh, canEdit: canEdit, onChanged: _refresh),
          ],
          const SizedBox(height: 8),
          Row(children: [
            OutlinedButton.icon(
              key: const ValueKey('catalog-check-links'),
              onPressed: _checking ? null : _checkLinks,
              icon: _checking
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.link_off, size: 18),
              label: Text(_checking ? l.catCheckingLinks : l.catCheckLinks),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(l.catCheckLinksHint, style: t.textTheme.bodySmall)),
          ]),
          const SizedBox(height: 16),
          shelf.when(
            loading: () => const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
            error: (e, _) => SizedBox(height: 300, child: ErrorStateView(message: '$e', onRetry: _refresh)),
            data: (s) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                ChoiceChip(
                  label: Text(l.pcFilterAll),
                  selected: _f.year == null,
                  onSelected: (_) => setState(() => _f = CatalogFilter(maker: _f.maker, q: _f.q, hidden: _f.hidden)),
                ),
                for (final y in s.years)
                  ChoiceChip(
                    key: ValueKey('year-$y'),
                    label: Text(l.catYear(y)),
                    selected: _f.year == y,
                    onSelected: (_) => setState(() => _f = CatalogFilter(year: y, maker: _f.maker, q: _f.q, hidden: _f.hidden)),
                  ),
                DropdownButton<String?>(
                  value: s.makers.contains(_f.maker) ? _f.maker : null,
                  hint: Text(l.catMaker),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.catAllMakers)),
                    for (final m in s.makers) DropdownMenuItem(value: m, child: Text(m)),
                  ],
                  onChanged: (m) => setState(() => _f = CatalogFilter(year: _f.year, maker: m, q: _f.q, hidden: _f.hidden)),
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _q,
                    onSubmitted: (v) => setState(() => _f =
                        CatalogFilter(year: _f.year, maker: _f.maker, q: v.trim().isEmpty ? null : v.trim(), hidden: _f.hidden)),
                    decoration:
                        InputDecoration(isDense: true, prefixIcon: const Icon(Icons.search, size: 18), hintText: l.catFilterHint),
                  ),
                ),
                FilterChip(
                  label: Text(l.catShowHidden),
                  selected: _f.hidden,
                  onSelected: (v) => setState(() => _f = CatalogFilter(year: _f.year, maker: _f.maker, q: _f.q, hidden: v)),
                ),
              ]),
              const SizedBox(height: 12),
              if (s.files.isEmpty)
                Padding(padding: const EdgeInsets.all(16), child: Text(l.catNoFiles))
              else
                for (final y in {for (final f in s.files) f.year})
                  PcSection(
                    key: ValueKey('section-$y'),
                    title: '${l.catYear(y)}  (${s.files.where((f) => f.year == y).length})',
                    padding: false,
                    child: Column(children: [
                      for (final f in s.files.where((f) => f.year == y))
                        _FileTile(f, canEdit: canEdit, onOpen: () => _open(f), onRead: () => _read(f, null), onChanged: _refresh),
                    ]),
                  ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: ExpansionTile(
                  key: const ValueKey('web-catalogs'),
                  title: Text(l.catWebTitle(s.web.length)),
                  subtitle: Text(l.catWebHint, style: t.textTheme.bodySmall),
                  children: [for (final w in s.web) _WebTile(w, canEdit: canEdit, onChanged: _refresh)],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                child: ExpansionTile(
                  key: const ValueKey('catalog-sites'),
                  title: Text(l.catSitesTitle(s.sites.length)),
                  subtitle: Text(l.catSitesHint, style: t.textTheme.bodySmall),
                  children: [
                    if (canEdit)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: TextButton.icon(
                            key: const ValueKey('site-add'),
                            onPressed: () async {
                              final ok = await showDialog<bool>(context: context, builder: (_) => _SiteDialog(makers: s.makers));
                              if (ok == true) _refresh();
                            },
                            icon: const Icon(Icons.add_link),
                            label: Text(l.catAddSite),
                          ),
                        ),
                      ),
                    for (final site in s.sites) _SiteTile(site, makers: s.makers, canEdit: canEdit, onChanged: _refresh),
                  ],
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// What an address added by URL is (0261).
enum CatUrlKind { viewer, pdf, site }

CatUrlKind catUrlKind(String url) {
  final u = Uri.tryParse(url.trim());
  final host = u?.host.toLowerCase() ?? '';
  if (host.endsWith('mediapress-net.com') || host.endsWith('meclib.jp')) return CatUrlKind.viewer;
  if ((u?.path.toLowerCase() ?? '').endsWith('.pdf')) return CatUrlKind.pdf;
  return CatUrlKind.site;
}

String catFieldLabel(AppLocalizations l, CatalogField f) => switch (f) {
      CatalogField.all => l.catFieldAll,
      CatalogField.name => l.catFieldName,
      CatalogField.code => l.catFieldCode,
      CatalogField.jan => l.catFieldJan,
    };

/// The catalogs a search can be narrowed to: web ones, and PDFs read.
List<(int, String)> catSearchableCatalogs(CatalogShelf? s) => [
      for (final w in s?.web ?? const <WebCatalog>[])
        if ((w.entryCount ?? 0) > 0) (w.id, w.name ?? w.url ?? '#${w.id}'),
      for (final f in s?.files ?? const <CatalogFile>[])
        if (f.janCatalogId != null) (f.janCatalogId!, f.name),
    ];

/// The addresses that are gone (404), at the top of the page.
class _GoneAlert extends StatelessWidget {
  const _GoneAlert({required this.shelf, required this.canEdit, required this.onChanged});

  final CatalogShelf shelf;
  final bool canEdit;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final web = shelf.web.where((w) => w.gone).toList();
    final sites = shelf.sites.where((s) => s.gone).toList();
    return Material(
      key: const ValueKey('catalog-gone'),
      color: t.colorScheme.errorContainer,
      shape:
          RoundedRectangleBorder(side: BorderSide(color: t.colorScheme.error, width: 2), borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.warning_amber_rounded, color: t.colorScheme.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l.catLinksGone(shelf.goneCount),
                  style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.onErrorContainer, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 4),
          Text(l.catLinksGoneHint, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onErrorContainer)),
          const SizedBox(height: 6),
          for (final w in web) _WebTile(w, canEdit: canEdit, onChanged: onChanged, dense: true),
          for (final s in sites) _SiteTile(s, makers: shelf.makers, canEdit: canEdit, onChanged: onChanged, dense: true),
        ]),
      ),
    );
  }
}

/// The state of an address, as a small mark.
Widget _linkMark(BuildContext context, {required bool gone, required bool hidden, bool unconfirmed = false}) {
  final l = AppLocalizations.of(context);
  final t = Theme.of(context);
  if (!gone && !hidden && !unconfirmed) return const SizedBox.shrink();
  final (text, color) = gone
      ? (l.catGone, t.colorScheme.error)
      : hidden
          ? (l.catHidden, t.disabledColor)
          : (l.catNoAnswer, Colors.orange.shade800);
  return Container(
    margin: const EdgeInsets.only(left: 6),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(4)),
    child: Text(text, style: t.textTheme.labelSmall?.copyWith(color: color)),
  );
}

class _WebTile extends ConsumerWidget {
  const _WebTile(this.w, {required this.canEdit, required this.onChanged, this.dense = false});

  final WebCatalog w;
  final bool canEdit;
  final VoidCallback onChanged;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repo = ref.read(catalogRepositoryProvider);
    return ListTile(
      key: ValueKey('${dense ? 'gone' : 'web'}-${w.id}'),
      dense: true,
      contentPadding: dense ? EdgeInsets.zero : null,
      leading: Icon(w.gone ? Icons.link_off : Icons.public, color: w.gone ? Theme.of(context).colorScheme.error : null),
      title: Row(children: [
        Flexible(child: Text(w.name ?? w.url ?? '', overflow: TextOverflow.ellipsis)),
        _linkMark(context, gone: w.gone, hidden: w.hidden),
      ]),
      subtitle: Text([
        if (w.maker != null) w.maker!,
        if (w.published != null) w.published!,
        l.catJans(w.entryCount ?? 0),
        if (w.gone && w.url != null) w.url!,
      ].join(' · ')),
      onTap: w.url == null ? null : () => openExternalUrl(w.url!),
      trailing: PopupMenuButton<String>(
        key: ValueKey('web-menu-${w.id}${dense ? '-gone' : ''}'),
        itemBuilder: (_) => [
          PopupMenuItem(value: 'open', child: Text(l.catOpen)),
          if (canEdit) PopupMenuItem(value: 'edit', child: Text(l.catEditWeb)),
          if (canEdit) PopupMenuItem(value: 'hide', child: Text(w.hidden ? l.catUnhide : l.catHide)),
          if (canEdit) PopupMenuItem(value: 'remove', child: Text(l.catRemove)),
        ],
        onSelected: (v) async {
          switch (v) {
            case 'open':
              if (w.url != null) openExternalUrl(w.url!);
            case 'edit':
              final ok = await showDialog<bool>(context: context, builder: (_) => _WebEditDialog(w));
              if (ok == true) onChanged();
            case 'hide':
              if (await pcRun(context, repo.editWeb(w.id, hidden: !w.hidden)) != null) onChanged();
            case 'remove':
              final sure = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  content: Text(l.catRemoveConfirm(w.name ?? w.url ?? '#${w.id}')),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.pcCancel)),
                    FilledButton(
                        key: const ValueKey('web-remove-ok'),
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(l.catRemove)),
                  ],
                ),
              );
              if (sure == true && context.mounted && await pcRun(context, repo.removeWeb(w.id)) != null) onChanged();
          }
        },
      ),
    );
  }
}

class _SiteTile extends ConsumerWidget {
  const _SiteTile(this.s, {required this.makers, required this.canEdit, required this.onChanged, this.dense = false});

  final CatalogSite s;
  final List<String> makers;
  final bool canEdit;
  final VoidCallback onChanged;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repo = ref.read(catalogRepositoryProvider);
    return ListTile(
      key: ValueKey('${dense ? 'gone-site' : 'site'}-${s.id}'),
      dense: true,
      contentPadding: dense ? EdgeInsets.zero : null,
      leading:
          Icon(s.gone ? Icons.link_off : Icons.storefront_outlined, color: s.gone ? Theme.of(context).colorScheme.error : null),
      title: Row(children: [
        Flexible(child: Text(s.maker ?? s.url, overflow: TextOverflow.ellipsis)),
        _linkMark(context, gone: s.gone, hidden: s.hidden, unconfirmed: s.unconfirmed),
      ]),
      subtitle: Text([s.url, if (s.note != null) s.note!].join('\n')),
      isThreeLine: s.note != null,
      onTap: () => openExternalUrl(s.url),
      trailing: PopupMenuButton<String>(
        key: ValueKey('site-menu-${s.id}${dense ? '-gone' : ''}'),
        itemBuilder: (_) => [
          PopupMenuItem(value: 'open', child: Text(l.catOpen)),
          if (canEdit) PopupMenuItem(value: 'edit', child: Text(l.catEditSite)),
          if (canEdit) PopupMenuItem(value: 'hide', child: Text(s.hidden ? l.catUnhide : l.catHide)),
        ],
        onSelected: (v) async {
          switch (v) {
            case 'open':
              openExternalUrl(s.url);
            case 'edit':
              final ok = await showDialog<bool>(context: context, builder: (_) => _SiteDialog(makers: makers, site: s));
              if (ok == true) onChanged();
            case 'hide':
              if (await pcRun(context, repo.hideSite(s.id, !s.hidden)) != null) onChanged();
          }
        },
      ),
    );
  }
}

/// A maker's site added or changed: its address, maker, series.
class _SiteDialog extends ConsumerStatefulWidget {
  const _SiteDialog({required this.makers, this.site});

  final List<String> makers;
  final CatalogSite? site;

  @override
  ConsumerState<_SiteDialog> createState() => _SiteDialogState();
}

class _SiteDialogState extends ConsumerState<_SiteDialog> {
  late final _url = TextEditingController(text: widget.site?.url ?? 'https://');
  late final _maker = TextEditingController(text: widget.site?.maker ?? '');
  late final _note = TextEditingController(text: widget.site?.note ?? '');
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    _maker.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.site == null ? l.catAddSite : l.catEditSite),
      content: SizedBox(
        width: 480,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              key: const ValueKey('site-url'),
              controller: _url,
              decoration: InputDecoration(labelText: l.catUrl, errorText: _error),
              keyboardType: TextInputType.url),
          TextField(key: const ValueKey('site-maker'), controller: _maker, decoration: InputDecoration(labelText: l.catMaker)),
          TextField(controller: _note, decoration: InputDecoration(labelText: l.catSeries), maxLines: 2),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('site-save'),
          onPressed: () async {
            final url = _url.text.trim();
            if (!RegExp(r'^https?://[^/\s]+\.[^/\s]+').hasMatch(url)) return setState(() => _error = l.catUrlBad);
            final ok = await pcRun(
                context,
                ref.read(catalogRepositoryProvider).saveSite(
                    id: widget.site?.id,
                    url: url,
                    maker: _maker.text.trim().isEmpty ? null : _maker.text.trim(),
                    note: _note.text.trim().isEmpty ? null : _note.text.trim()));
            if (ok != null && context.mounted) Navigator.of(context).pop(true);
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}

class _WebEditDialog extends ConsumerStatefulWidget {
  const _WebEditDialog(this.w);

  final WebCatalog w;

  @override
  ConsumerState<_WebEditDialog> createState() => _WebEditDialogState();
}

class _WebEditDialogState extends ConsumerState<_WebEditDialog> {
  late final _name = TextEditingController(text: widget.w.name ?? '');
  late final _maker = TextEditingController(text: widget.w.maker ?? '');

  @override
  void dispose() {
    _name.dispose();
    _maker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.catEditWeb),
      content: SizedBox(
        width: 440,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (widget.w.url != null)
            Align(alignment: Alignment.centerLeft, child: Text(widget.w.url!, style: Theme.of(context).textTheme.bodySmall)),
          TextField(key: const ValueKey('web-name'), controller: _name, decoration: InputDecoration(labelText: l.catName)),
          TextField(key: const ValueKey('web-maker'), controller: _maker, decoration: InputDecoration(labelText: l.catMaker)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('web-save'),
          onPressed: () async {
            final ok = await pcRun(context,
                ref.read(catalogRepositoryProvider).editWeb(widget.w.id, name: _name.text.trim(), maker: _maker.text.trim()));
            if (ok != null && context.mounted) Navigator.of(context).pop(true);
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}

class _UrlMeta {
  const _UrlMeta(this.url, this.year, this.maker, this.name, this.note);

  final String url;
  final int year;
  final String? maker;
  final String? name;
  final String? note;
}

/// A catalog by its address; what it will be kept as is said as it is typed.
class _UrlDialog extends StatefulWidget {
  const _UrlDialog({required this.makers});

  final List<String> makers;

  @override
  State<_UrlDialog> createState() => _UrlDialogState();
}

class _UrlDialogState extends State<_UrlDialog> {
  final _url = TextEditingController(text: 'https://');
  final _maker = TextEditingController();
  final _name = TextEditingController();
  final _note = TextEditingController();
  late int _year = DateTime.now().year;
  String? _error;

  @override
  void dispose() {
    for (final c in [_url, _maker, _name, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kind = catUrlKind(_url.text);
    final now = DateTime.now().year;
    return AlertDialog(
      title: Text(l.catAddUrlTitle),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            key: const ValueKey('url-url'),
            controller: _url,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(labelText: l.catUrl, errorText: _error),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 6),
          Text(
            switch (kind) {
              CatUrlKind.viewer => l.catUrlKindViewer,
              CatUrlKind.pdf => l.catUrlKindPdf,
              CatUrlKind.site => l.catUrlKindSite,
            },
            key: const ValueKey('url-kind'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          TextField(controller: _maker, decoration: InputDecoration(labelText: l.catMaker)),
          if (kind == CatUrlKind.pdf) ...[
            TextField(controller: _name, decoration: InputDecoration(labelText: l.catName)),
            DropdownButtonFormField<int>(
              initialValue: _year,
              decoration: InputDecoration(labelText: l.catYearLabel),
              items: [for (var y = now + 1; y >= now - 5; y--) DropdownMenuItem(value: y, child: Text(l.catYear(y)))],
              onChanged: (v) => setState(() => _year = v ?? _year),
            ),
          ],
          if (kind == CatUrlKind.site) TextField(controller: _note, decoration: InputDecoration(labelText: l.catSeries)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('url-save'),
          onPressed: () {
            final url = _url.text.trim();
            if (!RegExp(r'^https?://[^/\s]+\.[^/\s]+').hasMatch(url)) return setState(() => _error = l.catUrlBad);
            String? t(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
            Navigator.of(context).pop(_UrlMeta(url, _year, t(_maker), t(_name), t(_note)));
          },
          child: Text(l.catAddUrl),
        ),
      ],
    );
  }
}

class _FileTile extends ConsumerWidget {
  const _FileTile(this.f, {required this.canEdit, required this.onOpen, required this.onRead, required this.onChanged});

  final CatalogFile f;
  final bool canEdit;
  final VoidCallback onOpen;
  final VoidCallback onRead;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final repo = ref.read(catalogRepositoryProvider);
    final read = f.janCatalogId != null;
    return ListTile(
      key: ValueKey('catalog-file-${f.id}'),
      leading: Icon(f.isPdf ? Icons.picture_as_pdf_outlined : Icons.insert_drive_file_outlined,
          color: f.hidden ? t.disabledColor : null),
      title: Text(f.name, style: TextStyle(color: f.hidden ? t.disabledColor : null)),
      subtitle: Text([
        if (f.maker != null) f.maker!,
        f.fileName,
        fmtSize(f.size),
        if (f.isPdf) read ? l.catJans(f.entryCount ?? 0) : l.catNotRead,
        if (f.note != null) f.note!,
        if (f.hidden) l.catHidden,
      ].join(' · ')),
      onTap: onOpen,
      trailing: PopupMenuButton<String>(
        key: ValueKey('catalog-menu-${f.id}'),
        itemBuilder: (_) => [
          PopupMenuItem(value: 'open', child: Text(l.catOpen)),
          PopupMenuItem(value: 'download', child: Text(l.pcDownload)),
          if (canEdit && f.isPdf) PopupMenuItem(value: 'read', child: Text(read ? l.catReadAgain : l.catReadJans)),
          if (canEdit) PopupMenuItem(value: 'edit', child: Text(l.catEdit)),
          if (canEdit) PopupMenuItem(value: 'hide', child: Text(f.hidden ? l.catUnhide : l.catHide)),
        ],
        onSelected: (v) async {
          switch (v) {
            case 'open':
              onOpen();
            case 'download':
              final b = await pcRun(context, repo.bytes(f.path));
              if (b != null) await saveBytes(f.fileName, b);
            case 'read':
              onRead();
            case 'edit':
              final ok = await showDialog<bool>(context: context, builder: (_) => _EditDialog(f));
              if (ok == true) onChanged();
            case 'hide':
              if (await pcRun(context, repo.hide(f.id, !f.hidden)) != null) onChanged();
          }
        },
      ),
    );
  }
}

/// The page a hit is on: its PDF opened, or the catalog on the web.
Future<void> _openHit(BuildContext context, WidgetRef ref, CatalogHit h) async {
  if (h.filePath != null) {
    final tab = openHtmlTab();
    final b = await pcRun(context, ref.read(catalogRepositoryProvider).bytes(h.filePath!));
    if (b == null) {
      tab?.close();
    } else if (tab != null) {
      tab.showBytes(b, 'application/pdf');
    } else {
      await saveBytes(h.fileName ?? 'catalog.pdf', b);
    }
  } else if (h.pageUrl != null) {
    openExternalUrl(h.pageUrl!);
  }
}

class _HitTile extends ConsumerWidget {
  const _HitTile(this.h);

  final CatalogHit h;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(h.filePath != null ? Icons.picture_as_pdf_outlined : Icons.public),
      title: Text([if (h.codeHint != null) h.codeHint!, h.jan].join('  ')),
      subtitle: Text([
        if (h.lineText != null) h.lineText!,
        [h.catalog, if (h.year != null) l.catYear(h.year!), if (h.page != null) l.catPage(h.page!)].join(' · '),
      ].join('\n')),
      isThreeLine: h.lineText != null,
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => _openHit(context, ref, h),
    );
  }
}

class _UploadMeta {
  const _UploadMeta(this.year, this.maker, this.name, this.note, this.readJans);

  final int year;
  final String? maker;
  final String name;
  final String? note;
  final bool readJans;
}

class _UploadDialog extends StatefulWidget {
  const _UploadDialog({required this.files, required this.makers});

  final List<String> files;
  final List<String> makers;

  @override
  State<_UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends State<_UploadDialog> {
  late int _year = DateTime.now().year;
  final _maker = TextEditingController();
  late final _name =
      TextEditingController(text: widget.files.length == 1 ? widget.files.first.replaceFirst(RegExp(r'\.[^.]+$'), '') : '');
  final _note = TextEditingController();
  bool _read = true;

  @override
  void dispose() {
    _maker.dispose();
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now().year;
    final pdfs = widget.files.where((f) => f.toLowerCase().endsWith('.pdf')).length;
    return AlertDialog(
      title: Text(l.catUploadTitle(widget.files.length)),
      content: SizedBox(
        width: 460,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.files.join('\n'),
              style: Theme.of(context).textTheme.bodySmall, maxLines: 6, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            key: const ValueKey('upload-year'),
            initialValue: _year,
            decoration: InputDecoration(labelText: l.catYearLabel),
            items: [for (var y = now + 1; y >= now - 5; y--) DropdownMenuItem(value: y, child: Text(l.catYear(y)))],
            onChanged: (v) => setState(() => _year = v ?? _year),
          ),
          Autocomplete<String>(
            optionsBuilder: (v) => widget.makers.where((m) => m.contains(v.text)),
            onSelected: (m) => _maker.text = m,
            fieldViewBuilder: (_, c, focus, __) {
              c.addListener(() => _maker.text = c.text);
              return TextField(
                key: const ValueKey('upload-maker'),
                controller: c,
                focusNode: focus,
                decoration: InputDecoration(labelText: l.catMaker),
              );
            },
          ),
          if (widget.files.length == 1)
            TextField(key: const ValueKey('upload-name'), controller: _name, decoration: InputDecoration(labelText: l.catName)),
          TextField(controller: _note, decoration: InputDecoration(labelText: l.pcNote)),
          if (pdfs > 0)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _read,
              onChanged: (v) => setState(() => _read = v ?? true),
              title: Text(l.catReadJansOnUpload),
              subtitle: Text(l.catReadJansOnUploadHint),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('upload-save'),
          onPressed: () => Navigator.of(context).pop(_UploadMeta(
            _year,
            _maker.text.trim().isEmpty ? null : _maker.text.trim(),
            _name.text.trim(),
            _note.text.trim().isEmpty ? null : _note.text.trim(),
            _read,
          )),
          child: Text(l.catUpload),
        ),
      ],
    );
  }
}

class _EditDialog extends ConsumerStatefulWidget {
  const _EditDialog(this.f);

  final CatalogFile f;

  @override
  ConsumerState<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends ConsumerState<_EditDialog> {
  late int _year = widget.f.year;
  late final _maker = TextEditingController(text: widget.f.maker ?? '');
  late final _name = TextEditingController(text: widget.f.name);
  late final _note = TextEditingController(text: widget.f.note ?? '');

  @override
  void dispose() {
    _maker.dispose();
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now().year;
    return AlertDialog(
      title: Text(l.catEdit),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<int>(
            initialValue: _year,
            decoration: InputDecoration(labelText: l.catYearLabel),
            items: [
              for (var y = now + 1; y >= now - 10; y--) DropdownMenuItem(value: y, child: Text(l.catYear(y))),
              if (_year < now - 10 || _year > now + 1) DropdownMenuItem(value: _year, child: Text(l.catYear(_year))),
            ],
            onChanged: (v) => setState(() => _year = v ?? _year),
          ),
          TextField(controller: _maker, decoration: InputDecoration(labelText: l.catMaker)),
          TextField(controller: _name, decoration: InputDecoration(labelText: l.catName)),
          TextField(controller: _note, decoration: InputDecoration(labelText: l.pcNote)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
        FilledButton(
          onPressed: () async {
            final ok = await pcRun(
                context,
                ref.read(catalogRepositoryProvider).update(widget.f.id,
                    year: _year,
                    maker: _maker.text.trim().isEmpty ? null : _maker.text.trim(),
                    name: _name.text.trim(),
                    note: _note.text.trim().isEmpty ? null : _note.text.trim()));
            if (ok != null && context.mounted) Navigator.of(context).pop(true);
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}

/// A PDF catalog read for its JANs (and weights), with a window showing the
/// pages as they go — from [given] bytes, or fetched from the catalog folder.
Future<void> catReadPdf(BuildContext context, WidgetRef ref, CatalogFile file, List<int>? given) async {
  final l = AppLocalizations.of(context);
  final reader = pdfTextReader();
  if (reader == null) return pcToast(context, l.catReadOnPc);
  final repo = ref.read(catalogRepositoryProvider);
  final bytes = given ?? await pcRun(context, repo.bytes(file.path));
  if (bytes == null || !context.mounted) return;
  final progress = ValueNotifier<CatalogReadProgress>((page: 0, pages: 0, entries: 0));
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: Text(l.catReading(file.name)),
      content: ValueListenableBuilder<CatalogReadProgress>(
        valueListenable: progress,
        builder: (_, p, __) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LinearProgressIndicator(value: p.pages == 0 ? null : p.page / p.pages),
          const SizedBox(height: 8),
          Text(l.catReadingPages(p.page, p.pages, p.entries)),
        ]),
      ),
    ),
  );
  final r = await repo.readJans(file, bytes is Uint8List ? bytes : Uint8List.fromList(bytes), reader,
      onProgress: (p) => progress.value = p);
  if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  progress.dispose();
  if (!context.mounted) return;
  r.when(
    success: (n) => pcToast(context, l.catReadDone(n)),
    failure: (f) => pcToast(context, f.statusCode == 403 ? l.catReadNotPermitted : f.message),
  );
}
