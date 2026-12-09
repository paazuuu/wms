import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'order_fill.dart';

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
      setState(() => _hits = null);
      return;
    }
    final n = ++_asked;
    setState(() => _busy = true);
    final r = await ref
        .read(procurementRepositoryProvider)
        .codeSearch(q, maker: _maker.text.trim().isEmpty ? null : _maker.text.trim(), limit: 20);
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
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l.codeSearchHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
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
      if (hits != null && hits.isNotEmpty)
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
