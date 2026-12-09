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

/// Who may keep catalogs: those who manage orders or products.
final catalogCanEditProvider = Provider<bool>((ref) {
  final u = ref.watch(authControllerProvider).user;
  if (u == null) return false;
  return u.roles.contains('system_admin') || u.permissions.contains('purchase_order.manage') ||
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
    final r = await ref.read(catalogRepositoryProvider).search(q);
    if (!mounted) return;
    setState(() {
      _searching = false;
      _hits = r.when(success: (d) => d, failure: (_) => const []);
    });
  }

  Future<void> _upload(CatalogShelf shelf) async {
    final r = await FilePicker.platform.pickFiles(withData: true, allowMultiple: true);
    final files = [for (final f in r?.files ?? const <PlatformFile>[]) if (f.bytes != null) f];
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
      final id = await pcRun(context,
          repo.keep(year: meta.year, fileName: f.name, bytes: f.bytes!, maker: meta.maker, name: name, note: meta.note));
      if (!mounted) return;
      if (id == null) continue;
      pcToast(context, l.catKept(f.name));
      if (meta.readJans && f.name.toLowerCase().endsWith('.pdf')) {
        await _read(CatalogFile(id: id, year: meta.year, name: name, fileName: f.name, path: '', maker: meta.maker,
            note: meta.note), f.bytes!);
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
          ? FloatingActionButton.extended(
              key: const ValueKey('catalog-upload'),
              onPressed: () => _upload(shelf.value!),
              icon: const Icon(Icons.upload_file),
              label: Text(l.catUpload),
            )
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
                        isDense: true, prefixIcon: const Icon(Icons.manage_search), hintText: l.catSearchHint,
                        border: const OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(onPressed: _search, child: Text(l.search)),
              ]),
              if (_searching) const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator()),
              if (_hits != null && !_searching) ...[
                const SizedBox(height: 8),
                Text(l.catHits(_hits!.length), style: t.textTheme.bodySmall),
                for (final h in _hits!) _HitTile(h),
              ],
            ]),
          ),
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
                    onSubmitted: (v) => setState(() =>
                        _f = CatalogFilter(year: _f.year, maker: _f.maker, q: v.trim().isEmpty ? null : v.trim(), hidden: _f.hidden)),
                    decoration: InputDecoration(isDense: true, prefixIcon: const Icon(Icons.search, size: 18), hintText: l.catFilterHint),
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
                  children: [
                    for (final w in s.web)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.public),
                        title: Text(w.name ?? w.url ?? ''),
                        subtitle: Text([
                          if (w.maker != null) w.maker!,
                          if (w.published != null) w.published!,
                          l.catJans(w.entryCount ?? 0),
                        ].join(' · ')),
                        trailing: const Icon(Icons.open_in_new, size: 18),
                        onTap: w.url == null ? null : () => openExternalUrl(w.url!),
                      ),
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
      onTap: () async {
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
      },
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
          Text(widget.files.join('\n'), style: Theme.of(context).textTheme.bodySmall, maxLines: 6, overflow: TextOverflow.ellipsis),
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
