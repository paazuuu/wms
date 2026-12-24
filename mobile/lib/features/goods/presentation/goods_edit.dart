import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../data/goods_repository.dart';
import '../domain/goods.dart';

/// How a product's Description is known, in words.
String goodsHow(AppLocalizations l, String? how) => switch (how) {
      'hand' => l.gdsHowHand,
      'pl' => l.gdsHowPl,
      'ai' => l.gdsHowAi,
      'name' => l.gdsHowName,
      'family' => l.gdsHowFamily,
      _ => '',
    };

List<String> goodsPathOf(String text) =>
    [for (final p in text.split(RegExp('[>＞]'))) if (p.trim().isNotEmpty) p.trim()];

bool _nameOk(String v) => RegExp('[A-Za-z]{2}').hasMatch(v);

/// What product [g] is: one of [kinds], or a new one. True when kept.
Future<bool> goodsFixDialog(BuildContext context, Good g, List<GoodsKind> kinds) async =>
    await showDialog<bool>(context: context, builder: (_) => _FixDialog(good: g, kinds: kinds)) ?? false;

/// Kind [k] put right for all its products. True when kept.
Future<bool> goodsKindDialog(BuildContext context, GoodsKind k) async =>
    await showDialog<bool>(context: context, builder: (_) => _FixDialog(kind: k)) ?? false;

class _FixDialog extends ConsumerStatefulWidget {
  const _FixDialog({this.good, this.kinds = const [], this.kind});

  final Good? good;
  final List<GoodsKind> kinds;
  final GoodsKind? kind;

  @override
  ConsumerState<_FixDialog> createState() => _FixDialogState();
}

class _FixDialogState extends ConsumerState<_FixDialog> {
  late final _en = TextEditingController(text: widget.kind?.nameEn);
  late final _ja = TextEditingController(text: widget.kind?.nameJa);
  late final _path = TextEditingController(text: widget.kind?.path.join(' > '));
  late int? _kind = widget.good?.kindId;
  late bool _new = widget.good == null;
  bool _busy = false;

  @override
  void dispose() {
    _en.dispose();
    _ja.dispose();
    _path.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(goodsRepositoryProvider);
    setState(() => _busy = true);
    final en = _en.text.trim(), ja = _ja.text.trim();
    final path = goodsPathOf(_path.text);
    final Object? ok;
    if (widget.kind != null) {
      ok = await pcRun(context, repo.saveKind(GoodsKind(id: widget.kind!.id, nameEn: en, nameJa: ja.isEmpty ? null : ja, path: path)));
    } else if (_new) {
      ok = await pcRun(context, repo.setKind(widget.good!, nameEn: en, nameJa: ja.isEmpty ? null : ja, path: path));
    } else {
      ok = await pcRun(context, repo.setKind(widget.good!, kindId: _kind));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == null) return;
    pcToast(context, l.gdsSaved);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final ready = _new ? _nameOk(_en.text) : _kind != null;
    return AlertDialog(
      title: Text(widget.kind == null ? l.gdsFixTitle : l.gdsKindTitle),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (widget.good != null) Text([widget.good!.maker, widget.good!.code, widget.good!.name].whereType<String>().join('  ')),
            const SizedBox(height: 4),
            Text(widget.kind == null ? l.gdsFixHelp : l.gdsKindHelp, style: t.textTheme.bodySmall),
            const SizedBox(height: 12),
            if (widget.good != null) ...[
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l.gdsPick)),
                  ButtonSegment(value: true, label: Text(l.gdsNew)),
                ],
                selected: {_new},
                onSelectionChanged: (s) => setState(() => _new = s.single),
              ),
              const SizedBox(height: 12),
            ],
            if (!_new)
              DropdownButtonFormField<int>(
                key: const ValueKey('goods-kind'),
                initialValue: widget.kinds.any((k) => k.id == _kind) ? _kind : null,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.gdsDescription, border: const OutlineInputBorder()),
                items: [
                  for (final k in widget.kinds)
                    DropdownMenuItem(value: k.id, child: Text([k.nameEn, if (k.nameJa != null) k.nameJa!].join('  '), overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _kind = v),
              )
            else ...[
              TextField(
                key: const ValueKey('goods-name-en'),
                controller: _en,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.gdsNameEn, hintText: 'Ballpoint Pen', border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _ja,
                decoration: InputDecoration(labelText: l.gdsNameJa, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('goods-path'),
                controller: _path,
                decoration: InputDecoration(labelText: l.gdsPath, hintText: l.gdsPathHint, border: const OutlineInputBorder()),
              ),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
        FilledButton(key: const ValueKey('goods-save'), onPressed: _busy || !ready ? null : _save, child: Text(l.pcSave)),
      ],
    );
  }
}
