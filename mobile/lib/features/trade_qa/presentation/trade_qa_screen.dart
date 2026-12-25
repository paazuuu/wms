import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/open_window.dart';
import '../../../l10n/app_localizations.dart';
import '../../procurement/presentation/pc_ui.dart';
import '../data/trade_qa_repository.dart';
import '../domain/trade_qa.dart';

/// 輸出入のQ&A over the screen in use (its work is left as it is).
Future<void> showTradeQa(BuildContext context) => showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860, maxHeight: 760),
          child: Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(key: const ValueKey('tq-close'), onPressed: () => Navigator.of(ctx).pop(), icon: const Icon(Icons.close)),
            ),
            const Expanded(child: TradeQaView()),
          ]),
        ),
      ),
    );

class TradeQaScreen extends StatelessWidget {
  const TradeQaScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(body: TradeQaView());
}

/// Exporting and importing, asked and answered: a word typed finds the
/// questions, the headings open and close, and the AI answers from the same
/// list only. Every answer has its page (JETRO, the customs) and who has the
/// last word.
class TradeQaView extends ConsumerStatefulWidget {
  const TradeQaView({super.key});

  @override
  ConsumerState<TradeQaView> createState() => _TradeQaViewState();
}

class _TradeQaViewState extends ConsumerState<TradeQaView> {
  final _q = TextEditingController();
  bool _busy = false;
  String _asked = '';
  TradeAnswer? _answer;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final q = _q.text.trim();
    if (q.isEmpty || _busy) return;
    setState(() => _busy = true);
    final r = await pcRun(context, ref.read(tradeAskProvider)(q, Localizations.localeOf(context).languageCode));
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (r == null) return;
      _asked = q;
      _answer = r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final all = ref.watch(tradeQaProvider).valueOrNull;
    // Asking the AI is tried out by the system administrator, as it is for
    // orders (0286).
    final ai = ref.watch(pcRightsProvider).systemAdmin;
    final typed = _q.text.trim();
    final small = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 48), children: [
          Text(l.tqNav, style: t.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(l.tqHint, style: small),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                key: const ValueKey('tq-q'),
                controller: _q,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                onSubmitted: ai ? (_) => _ask() : null,
                decoration: InputDecoration(
                  hintText: l.tqAskHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: typed.isEmpty
                      ? null
                      : IconButton(
                          key: const ValueKey('tq-clear'),
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() {
                            _q.clear();
                            _answer = null;
                          }),
                        ),
                ),
              ),
            ),
            if (ai) ...[
              const SizedBox(width: 8),
              FilledButton.icon(
                key: const ValueKey('tq-ask'),
                onPressed: typed.isEmpty || _busy ? null : _ask,
                icon: _busy
                    ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.auto_awesome, size: 18),
                label: Text(l.tqAsk),
              ),
            ],
          ]),
          const SizedBox(height: 12),
          if (all == null)
            const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else ...[
            if (_answer != null) _AnswerCard(question: _asked, answer: _answer!, all: all),
            ..._list(l, t, all, typed),
          ],
        ]),
      ),
    );
  }

  List<Widget> _list(AppLocalizations l, ThemeData t, List<TradeQa> all, String typed) {
    if (typed.isEmpty) {
      return [
        for (final g in tradeGroups)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              key: ValueKey('tq-group-$g'),
              title: Text('${_groupName(l, g)}（${all.where((x) => x.group == g).length}）', style: t.textTheme.titleMedium),
              subtitle: Text(_groupHelp(l, g), style: t.textTheme.bodySmall),
              shape: const Border(),
              children: [for (final x in all) if (x.group == g) _QaTile(x)],
            ),
          ),
      ];
    }
    final hits = tradeFind(all, typed);
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(hits.isEmpty ? l.tqNone : l.tqFound('${hits.length}'), key: const ValueKey('tq-found'), style: t.textTheme.titleSmall),
      ),
      if (hits.isNotEmpty) Card(clipBehavior: Clip.antiAlias, child: Column(children: [for (final x in hits) _QaTile(x)])),
    ];
  }
}

/// One question: opened, its points, how this app does it, its page.
class _QaTile extends StatelessWidget {
  const _QaTile(this.x);

  final TradeQa x;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final small = t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant);
    return ExpansionTile(
      key: ValueKey('tq-${x.id}'),
      title: Text(x.q),
      shape: const Border(),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final a in x.a) _Point(a),
        if (x.ours != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: pcFixColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.laptop_mac, size: 18, color: pcFixColor),
                const SizedBox(width: 8),
                Expanded(child: Text(l.tqOurs(x.ours!))),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        Text(l.tqLast(x.ask), style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          _Source(x),
          Text([if (x.updated != null) l.tqUpdated(x.updated!.replaceAll('-', '/')), l.tqChecked('${x.checked.year}/${'${x.checked.month}'.padLeft(2, '0')}/${'${x.checked.day}'.padLeft(2, '0')}')].join(' · '), style: small),
        ]),
        if (x.old(DateTime.now()))
          Text(l.tqOld, key: ValueKey('tq-old-${x.id}'), style: t.textTheme.bodySmall?.copyWith(color: Colors.amber.shade800, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.text, {this.after});

  final String text;
  final String? after;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('・'),
          Expanded(
            child: Text.rich(TextSpan(text: text, children: [
              if (after != null) TextSpan(text: ' $after', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
            ])),
          ),
        ]),
      );
}

/// The page itself, in a tab beside.
class _Source extends StatelessWidget {
  const _Source(this.x, {this.no});

  final TradeQa x;
  final int? no;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final org = x.org == 'customs' ? l.tqCustoms : l.tqJetro;
    return TextButton.icon(
      onPressed: () => openExternalUrl(x.url),
      icon: const Icon(Icons.open_in_new, size: 16),
      label: Text(no == null ? l.tqOpen(org) : '[$no] $org「${x.q}」', overflow: TextOverflow.ellipsis),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.question, required this.answer, required this.all});

  final String question;
  final TradeAnswer answer;
  final List<TradeQa> all;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final byId = {for (final x in all) x.id: x};
    final from = <TradeQa>[
      for (final i in {for (final p in answer.points) ...p.ids}) if (byId[i] != null) byId[i]!,
    ];
    String marks(List<String> ids) => [for (final i in ids) if (byId[i] != null) '[${from.indexOf(byId[i]!) + 1}]'].join();
    final who = {for (final x in from) ...x.ask.split('・')}.join('・');
    final reason = switch (answer.aiError) { 'quota' => l.askAiQuota, 'no_key' => l.askAiNoKey, final e => e ?? '?' };
    return Card(
      key: const ValueKey('tq-answer'),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.auto_awesome, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(question, style: t.textTheme.titleMedium)),
          ]),
          const SizedBox(height: 10),
          if (!answer.ai)
            Text(l.tqNoAi(reason), key: const ValueKey('tq-no-ai'))
          else if (answer.points.isEmpty)
            Text(l.tqNotSaid, key: const ValueKey('tq-not-said')),
          for (final p in answer.points) _Point(p.text, after: marks(p.ids)),
          if (answer.missing != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.info_outline, size: 18, color: Colors.amber.shade800),
                const SizedBox(width: 6),
                Expanded(child: Text(answer.missing!)),
              ]),
            ),
          if (from.isNotEmpty) ...[
            const Divider(),
            for (final (i, x) in from.indexed) _Source(x, no: i + 1),
          ],
          if (answer.ai) ...[
            const SizedBox(height: 6),
            Text(l.tqLast(who.isEmpty ? l.tqWho : who), style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ]),
      ),
    );
  }
}

String _groupName(AppLocalizations l, String g) => switch (g) {
      'papers' => l.tqPapers,
      'packing' => l.tqPacking,
      'rules' => l.tqRules,
      'china' => l.tqChina,
      'origin' => l.tqOrigin,
      'terms' => l.tqTerms,
      'money' => l.tqMoney,
      _ => l.tqImport,
    };

String _groupHelp(AppLocalizations l, String g) => switch (g) {
      'papers' => l.tqPapersHelp,
      'packing' => l.tqPackingHelp,
      'rules' => l.tqRulesHelp,
      'china' => l.tqChinaHelp,
      'origin' => l.tqOriginHelp,
      'terms' => l.tqTermsHelp,
      'money' => l.tqMoneyHelp,
      _ => l.tqImportHelp,
    };
