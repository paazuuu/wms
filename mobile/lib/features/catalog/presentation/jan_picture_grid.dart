import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../core/ui/local_prefs.dart';
import '../../../l10n/app_localizations.dart';
import '../data/jan_photos.dart';

const _pref = 'search.pictures';

/// Whether a product search shows pictures (画像あり, being tried out) or the
/// list as it was (画像なし): kept in this browser, the same everywhere.
final pictureModeProvider = StateProvider<bool>((ref) => readLocalPref(_pref) == '1');

/// 画像なし / 画像あり.
class PictureModeSwitch extends ConsumerWidget {
  const PictureModeSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SegmentedButton<bool>(
      key: const ValueKey('picture-mode'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: false, icon: const Icon(Icons.view_list_outlined), label: Text(l.picModeOff)),
        ButtonSegment(value: true, icon: const Icon(Icons.image_outlined), label: Text(l.picModeOn)),
      ],
      selected: {ref.watch(pictureModeProvider)},
      onSelectionChanged: (s) {
        writeLocalPref(_pref, s.single ? '1' : null);
        ref.read(pictureModeProvider.notifier).state = s.single;
      },
    );
  }
}

/// One product of the grid: its JAN (null: none known), what is written
/// under its picture, and what a tap does.
class PictureItem {
  const PictureItem({this.jan, required this.title, this.lines = const [], required this.onTap});

  final String? jan;
  final String title;
  final List<String> lines;
  final VoidCallback onTap;
}

String _sourceLabel(AppLocalizations l, String? s) => switch (s) {
      'file' => l.picSrcFile,
      'hand' => l.picSrcHand,
      'product' => l.picSrcProduct,
      'web' => l.picSrcWeb,
      _ => '',
    };

/// Products as pictures: each one's kept picture, those with none marked so.
/// The web is asked only when a person says so; with [canEdit] a person can
/// put a picture in.
class JanPictureGrid extends ConsumerStatefulWidget {
  const JanPictureGrid({super.key, required this.items, required this.canEdit, this.maxHeight = 460});

  final List<PictureItem> items;
  final bool canEdit;
  final double maxHeight;

  @override
  ConsumerState<JanPictureGrid> createState() => _JanPictureGridState();
}

class _JanPictureGridState extends ConsumerState<JanPictureGrid> {
  final _photos = <String, JanPhoto>{};

  /// Asked for on the web in this grid already, found or not.
  final _asked = <String>{};
  bool _loading = false;
  bool _looking = false;
  bool _only = false;
  String? _error;

  JanPhotoRepository get _repo => ref.read(janPhotoRepositoryProvider);

  List<String> get _jans => {
        for (final i in widget.items)
          if (i.jan != null && goodJan(i.jan!)) i.jan!
      }.toList();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(JanPictureGrid old) {
    super.didUpdateWidget(old);
    _load();
  }

  Future<void> _load() async {
    final need = [for (final j in _jans) if (!_photos.containsKey(j)) j];
    if (need.isEmpty) return;
    // Marked now, so a rebuild while they come does not ask again.
    for (final j in need) {
      _photos[j] = JanPhoto(jan: j);
    }
    _loading = true;
    final r = await _repo.photos(need);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _take(r);
      if (r is ApiFailure) _photos.removeWhere((j, p) => need.contains(j) && p.url == null);
    });
  }

  void _take(ApiResult<List<JanPhoto>> r) {
    switch (r) {
      case ApiSuccess(:final data):
        _error = null;
        for (final p in data) {
          _photos[p.jan] = p;
        }
      case ApiFailure(:final message):
        _error = message;
    }
  }

  List<String> get _toLook => [
        for (final j in _jans)
          if (_photos[j] case final p? when p.url == null && !p.looked && !_asked.contains(j)) j
      ];

  Future<void> _look() async {
    final l = AppLocalizations.of(context);
    final jans = _toLook;
    var found = 0;
    setState(() => _looking = true);
    for (var i = 0; i < jans.length; i += 10) {
      final part = jans.skip(i).take(10).toList();
      final r = await _repo.photos(part, look: true);
      if (!mounted) return;
      setState(() {
        _take(r);
        if (r is ApiSuccess) _asked.addAll(part);
      });
      if (r is ApiFailure) break;
      found += part.where((j) => _photos[j]?.url != null).length;
    }
    setState(() => _looking = false);
    if (_error == null) _toast(l.picLookDone('$found'));
  }

  void _toast(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _add(String jan) async {
    final l = AppLocalizations.of(context);
    final got = await FilePicker.platform.pickFiles(withData: true, type: FileType.image);
    final f = got?.files.firstOrNull;
    if (f?.bytes == null || !mounted) return;
    final r = await _repo.keep({jan: f!.bytes!}, hand: true, fromName: f.name);
    if (!mounted) return;
    switch (r) {
      case ApiSuccess(:final data) when data > 0:
        final now = await _repo.photos([jan]);
        if (!mounted) return;
        setState(() => _take(now));
        _toast(l.picSaved);
      case ApiSuccess():
        _toast(l.picNotKept);
      case ApiFailure(:final message):
        _toast(message);
    }
  }

  void _zoom(String url, String title) => showDialog<void>(
        context: context,
        builder: (context) => Dialog(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Flexible(child: InteractiveViewer(child: Image.network(url, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const _NoPicture()))),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).closeButtonLabel)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final shown = [
      for (final i in widget.items)
        if (!_only || _photos[i.jan]?.url != null) i
    ];
    final toLook = _toLook.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        FilterChip(
          key: const ValueKey('picture-only'),
          label: Text(l.picOnly),
          selected: _only,
          onSelected: (v) => setState(() => _only = v),
        ),
        if (widget.canEdit && toLook > 0 && !_loading)
          OutlinedButton.icon(
            key: const ValueKey('picture-look'),
            onPressed: _looking ? null : _look,
            icon: const Icon(Icons.travel_explore),
            label: Text(l.picLookWeb('$toLook')),
          ),
      ]),
      if (_loading || _looking) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: TextStyle(color: t.colorScheme.error))),
      const SizedBox(height: 8),
      if (shown.isEmpty)
        Text(l.picOnlyNone, style: t.textTheme.bodySmall)
      else
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: widget.maxHeight),
          child: GridView.builder(
            key: const ValueKey('picture-grid'),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 190, mainAxisExtent: 262, crossAxisSpacing: 8, mainAxisSpacing: 8),
            itemCount: shown.length,
            itemBuilder: (_, i) => _tile(l, t, shown[i], i),
          ),
        ),
    ]);
  }

  Widget _tile(AppLocalizations l, ThemeData t, PictureItem item, int i) {
    final photo = _photos[item.jan];
    final url = photo?.url;
    final from = [_sourceLabel(l, photo?.source), if (photo?.fromName != null) photo!.fromName!].where((s) => s.isNotEmpty).join(' · ');
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('picture-$i'),
        onTap: item.onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: 140,
            child: Stack(fit: StackFit.expand, children: [
              if (url != null)
                ColoredBox(
                  color: Colors.white,
                  child: Tooltip(
                    message: from,
                    child: Image.network(url,
                        fit: BoxFit.contain,
                        semanticLabel: item.title,
                        errorBuilder: (_, __, ___) => const _NoPicture()),
                  ),
                )
              else
                const _NoPicture(),
              Positioned(
                right: 0,
                bottom: 0,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (url != null)
                    IconButton.filledTonal(
                      key: ValueKey('picture-zoom-$i'),
                      tooltip: l.picZoom,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _zoom(url, item.title),
                      icon: const Icon(Icons.zoom_in, size: 18),
                    ),
                  if (widget.canEdit && item.jan != null && goodJan(item.jan!))
                    IconButton.filledTonal(
                      key: ValueKey('picture-add-$i'),
                      tooltip: l.picAdd,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _add(item.jan!),
                      icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    ),
                ]),
              ),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('JAN ${item.jan ?? '—'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.bodySmall),
                for (final s in item.lines.take(3))
                  Text(s,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _NoPicture extends StatelessWidget {
  const _NoPicture();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ColoredBox(
      color: t.colorScheme.surfaceContainerHighest,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.image_not_supported_outlined, color: t.colorScheme.onSurfaceVariant),
        Text(AppLocalizations.of(context).picNone,
            style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      ]),
    );
  }
}
