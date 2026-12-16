import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/app_localizations_ja.dart';
import '../data/ledger.dart';
import '../data/pc_export.dart';
import '../data/procurement_repository.dart';
import '../domain/order.dart';
import 'ledger_screen.dart';
import 'pc_ui.dart';

/// AIの記憶 (Hindsight, order-memory): each order's record — how it went and
/// where it ended — kept as a memory, so that anyone can ask the AI how a
/// case turned out. The record is written in Japanese whatever the screen's
/// language, so every memory reads alike; the AI answers in the question's.

String _q(int? v) => v == null ? '—' : fmtQty(v);

/// The order's record for the memory: its suppliers and their steps, every
/// product through the steps and where it ended, what does not add up, the
/// money, the shipments and the papers.
String pcOrderMemoryText(PcOrder o) {
  final l = AppLocalizationsJa();
  final g = pcLedger(o);
  final b = StringBuffer();
  b.writeln('注文 ${o.orderNo}'
      '${[if (o.classCode != null) '識別コード ${o.classCode}', if (o.warehouseName != null) '到着倉庫 ${o.warehouseName}'].isEmpty ? '' : '（${[if (o.classCode != null) '識別コード ${o.classCode}', if (o.warehouseName != null) '到着倉庫 ${o.warehouseName}'].join('・')}）'}');
  if ((o.title ?? '').isNotEmpty) b.writeln('件名: ${o.title}');
  b.writeln([
    if (o.createdAt != null) '作成日 ${fmtDay(o.createdAt)}',
    if (o.wishDate != null) '注文日 ${fmtDay(o.wishDate)}',
    if (o.fileName != null) '注文ファイル ${o.fileName}',
    o.removedAt != null ? '取り下げ ${fmtDay(o.removedAt)}${o.removedReason == null ? '' : '（${o.removedReason}）'}' : (o.closed ? '完了 ${fmtDay(o.closedAt)}' : '進行中'),
  ].join('・'));
  b.writeln('段階: ${[
    for (final s in pcOrderStages(o))
      '${pcStageLabel(l, s.stage)} ${switch (s.state) {
        PcStageState.done => '済',
        PcStageState.partial => '途中',
        PcStageState.none => '未',
      }}${s.last == null ? '' : ' ${fmtDay(s.last)}'}${s.skipped ? '（ファイルなしで進めた）' : ''}',
  ].join('、')}');
  b.writeln(l.lgSummary(g.products, g.closedProducts, g.red, g.yellow));
  b.writeln();
  b.writeln('■ 仕入先');
  for (final c in o.cases) {
    b.writeln('- ${c.supplierName ?? '仕入先未定'}（${c.caseNo}）: ${pcStatusLabel(l, c.status)}');
    for (final s in [...c.steps]..sort((a, b) => a.at.compareTo(b.at))) {
      b.writeln('  ${fmtDay(s.at)} ${pcStepLabel(l, s.kind)}${s.skipped ? '（ファイルなし）' : ''}'
          '${(s.fileName ?? '').isEmpty ? '' : ' ファイル: ${s.fileName}'}${(s.note ?? '').isEmpty ? '' : ' メモ: ${s.note}'}');
    }
    for (final i in c.invoices.where((i) => !i.skipped)) {
      b.writeln('  請求 ${fmtDay(i.invoicedAt)} ${i.amount == null ? '' : '${fmtMoney(i.amount)} 円'}'
          '${i.invoiceNo == null ? '' : '（請求書番号 ${i.invoiceNo}）'}'
          '・支払 ${i.paidAt == null ? '未払い' : '${fmtDay(i.paidAt)} ${fmtMoney(i.paidAmount)} 円'}');
    }
  }
  final money = g.money;
  if (money.isNotEmpty) {
    b.writeln();
    b.writeln('■ 金額の照合');
    for (final m in money) {
      b.writeln('- ${m.pcCase.supplierName ?? m.pcCase.caseNo}: 正式発注 ${fmtMoney(m.ordered)} 円（税抜）・請求 ${m.billed == null ? 'なし' : '${fmtMoney(m.billed)} 円'}'
          '（${m.billMatches == null ? '照合できず' : (m.billMatches! ? '一致' : '合わない')}）'
          '・支払 ${m.paid == null ? 'なし' : '${fmtMoney(m.paid)} 円'}（${m.billed == null || m.paid == null ? '照合できず' : (m.paidOff ? '合わない' : '一致')}）');
    }
  }
  b.writeln();
  b.writeln('■ 商品ごと（希望→返信→最終案→正式発注→納品→出庫）');
  for (final r in g.rows.take(400)) {
    final head = r.first
        ? '${r.line.lineNo}. ${[r.line.productCode, if (r.line.janCode != null) 'JAN ${r.line.janCode}', r.line.name, r.line.maker].whereType<String>().join('・')}'
        : '   〃';
    b.writeln('- $head／${r.supplier ?? '仕入先なし'}: '
        '希望 ${_q(r.wished ?? r.line.wished)}・返信 ${r.pcCase == null ? '—' : (r.available == null && r.availableQty == null ? '未回答' : '${pcAvailableLabel(l, r.available)} ${_q(r.availableQty)}')}'
        '・最終案 ${_q(r.reply)}・正式 ${_q(r.confirmed)}${r.cancelled > 0 ? '・キャンセル ${_q(r.cancelled)}' : ''}'
        '・納品 ${_q(r.delivered)}・出庫 ${_q(r.shipped)}${r.planned > 0 ? '・パレット予定 ${_q(r.planned)}' : ''}'
        '${r.unitPrice == null ? '' : '・単価 ${fmtMoney(r.unitPrice)}'} → ${pcLedgerStateText(l, r)}'
        '${r.issues.isEmpty ? '' : '【確認: ${r.issues.map((i) => pcLedgerIssueText(l, i)).join('／')}】'}');
  }
  if (g.rows.length > 400) b.writeln('（ほか ${g.rows.length - 400} 行）');
  if (o.shipments.isNotEmpty) {
    b.writeln();
    b.writeln('■ 出荷');
    for (final s in o.shipments) {
      b.writeln('- ${s.shipNo}: ${s.status == 'shipped' ? '出荷済み ${fmtDay(s.shippedOn)}' : (s.status == 'cancelled' ? '取り消し' : '出荷予定')}'
          '${(s.destination ?? '').isEmpty ? '' : '・宛先 ${s.destination}'}・${s.totalQty} 個・INV 合計 ${fmtMoney(shipmentAmount(s))}'
          '${s.docs.isEmpty ? '' : '・書類: ${s.docs.map((d) => d.fileName).join('、')}'}');
    }
  }
  final docs = [...o.docs, for (final c in o.cases) ...c.docs];
  if (docs.isNotEmpty) {
    b.writeln();
    b.writeln('■ 書類');
    for (final d in docs) {
      b.writeln('- ${fmtDay(d.at)} ${pcDocLabel(l, d.kind)} v${d.version}: ${d.fileName}');
    }
  }
  final changes = [
    for (final c in o.cases)
      for (final ch in c.changes)
        for (final f in ch.fields.entries)
          '- ${fmtDay(ch.at)} ${c.supplierName ?? c.caseNo} ${c.lines.where((x) => x.id == ch.lineId).firstOrNull?.productCode ?? ''} '
              '${pcFieldLabel(l, f.key)}: ${f.value.$1 ?? '—'} → ${f.value.$2 ?? '—'}${ch.note == null ? '' : '（${ch.note}）'}',
  ];
  if (changes.isNotEmpty) {
    b.writeln();
    b.writeln('■ 変更履歴');
    changes.take(200).forEach(b.writeln);
  }
  final text = b.toString();
  return text.length > 60000 ? text.substring(0, 60000) : text;
}

/// The tags kept with the memory: its suppliers, its 識別コード.
List<String> pcOrderMemoryTags(PcOrder o) => [
      for (final c in o.cases)
        if ((c.supplierName ?? '').isNotEmpty) 'supplier:${c.supplierName}',
      if ((o.classCode ?? '').isNotEmpty) 'class:${o.classCode}',
    ];

/// What was sent last, per order, in this session: the same record is not
/// sent again.
final pcMemorySentProvider = StateProvider<Map<int, int>>((ref) => {});

/// Whether the memory is set up on the server.
final pcMemoryOnProvider = FutureProvider<bool>((ref) async {
  final r = await ref.read(procurementRepositoryProvider).memoryStatus();
  return r is ApiSuccess<bool> && r.data;
});

/// Keeps [o]'s record as its memory when it changed since it was last sent
/// (or when [force]); quietly — a memory not kept is kept next time.
/// [box]: the app's providers (not a screen's, which may be gone by then).
Future<bool> pcRememberOrder(ProviderContainer box, PcOrder o, {bool force = false}) async {
  final text = pcOrderMemoryText(o);
  if (!force && box.read(pcMemorySentProvider)[o.id] == text.hashCode) return true;
  final r = await box.read(procurementRepositoryProvider).rememberOrder(o.id, o.orderNo, text, tags: pcOrderMemoryTags(o));
  if (r is ApiSuccess) box.read(pcMemorySentProvider.notifier).state = {...box.read(pcMemorySentProvider), o.id: text.hashCode};
  return r is ApiSuccess;
}

/// Kept by itself once the server says the memory is there.
Future<void> _rememberIfOn(ProviderContainer box, PcOrder o) async {
  final on = await box.read(pcMemoryOnProvider.future);
  if (on) await pcRememberOrder(box, o);
}

/// On the order: ask the AI how it went (from the memories), and keep its
/// record up to date — sent by itself when the order changed.
class PcMemoryCard extends ConsumerStatefulWidget {
  const PcMemoryCard(this.o, {super.key});

  final PcOrder o;

  @override
  ConsumerState<PcMemoryCard> createState() => _PcMemoryCardState();
}

class _PcMemoryCardState extends ConsumerState<PcMemoryCard> {
  late final ProviderContainer _box;

  @override
  void initState() {
    super.initState();
    _box = ProviderScope.containerOf(context, listen: false);
    // Kept by itself, once the server says the memory is there.
    WidgetsBinding.instance.addPostFrameCallback((_) => _rememberIfOn(_box, widget.o));
  }

  @override
  void didUpdateWidget(PcMemoryCard old) {
    super.didUpdateWidget(old);
    if (old.o != widget.o) _rememberIfOn(_box, widget.o);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final on = ref.watch(pcMemoryOnProvider).valueOrNull;
    return PcSection(
      key: const ValueKey('order-memory'),
      title: l.memTitle,
      trailing: on == true
          ? TextButton.icon(
              key: const ValueKey('memory-update'),
              onPressed: () async {
                final ok = await pcRememberOrder(_box, widget.o, force: true);
                if (context.mounted) pcToast(context, ok ? l.memKept : l.memNotKept);
              },
              icon: const Icon(Icons.psychology_outlined),
              label: Text(l.memUpdate),
            )
          : null,
      child: on == false ? Text(l.memNotSetUp) : PcAskMemory(orderNo: widget.o.orderNo),
    );
  }
}

/// A question to the memory, and its answer with the records it went by.
class PcAskMemory extends ConsumerStatefulWidget {
  const PcAskMemory({super.key, this.orderNo});

  /// Ask of this order only; null: of all.
  final String? orderNo;

  @override
  ConsumerState<PcAskMemory> createState() => _PcAskMemoryState();
}

class _PcAskMemoryState extends ConsumerState<PcAskMemory> {
  final _q = TextEditingController();
  PcMemoryAnswer? _answer;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final q = _q.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref.read(procurementRepositoryProvider).askMemory(q, orderNo: widget.orderNo);
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (r) {
        case ApiSuccess(:final data):
          _answer = data;
        case ApiFailure(:final message):
          _error = message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(widget.orderNo == null ? l.memHintAll : l.memHintOrder, style: t.textTheme.bodySmall),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(
          child: TextField(
            key: const ValueKey('memory-q'),
            controller: _q,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              isDense: true,
              hintText: widget.orderNo == null ? l.memExampleAll : l.memExampleOrder,
            ),
            onSubmitted: (_) => _ask(),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          key: const ValueKey('memory-ask'),
          onPressed: _busy ? null : _ask,
          icon: _busy
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.question_answer_outlined),
          label: Text(l.memAsk),
        ),
      ]),
      if (_error != null) ...[
        const SizedBox(height: 8),
        Text(_error == 'memory_not_configured' ? l.memNotSetUp : _error!, style: TextStyle(color: t.colorScheme.error)),
      ],
      if (_answer != null) ...[
        const SizedBox(height: 12),
        SelectableText(_answer!.answer.isEmpty ? l.memNoAnswer : _answer!.answer, key: const ValueKey('memory-answer')),
        if (_answer!.facts.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l.memFacts, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          for (final f in _answer!.facts.take(8))
            Text('・$f', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
      ],
    ]);
  }
}

/// From the orders: ask of every order, and keep every order's record.
Future<void> pcOpenAskAll(BuildContext context, WidgetRef ref) => showDialog<void>(
      context: context,
      builder: (ctx) {
        final l = AppLocalizations.of(ctx);
        return AlertDialog(
          key: const ValueKey('memory-dialog'),
          title: Text(l.memTitleAll),
          content: const SizedBox(width: 640, child: SingleChildScrollView(child: PcAskMemory())),
          actions: [
            TextButton.icon(
              key: const ValueKey('memory-keep-all'),
              onPressed: () => pcRememberAll(ctx, ProviderScope.containerOf(ctx, listen: false)),
              icon: const Icon(Icons.psychology_outlined),
              label: Text(l.memKeepAll),
            ),
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l.close)),
          ],
        );
      },
    );

/// Every order's record kept (those changed since they were last sent).
Future<void> pcRememberAll(BuildContext context, ProviderContainer box) async {
  final l = AppLocalizations.of(context);
  final repo = box.read(procurementRepositoryProvider);
  final list = await repo.orders(const PcFilter(status: null));
  if (list is! ApiSuccess<List<PcOrderRow>>) {
    if (context.mounted) pcToast(context, l.memNotKept);
    return;
  }
  var kept = 0;
  for (final (i, row) in list.data.indexed) {
    // A little apart: the AI's free tier counts requests a minute.
    if (i > 0) await Future<void>.delayed(const Duration(seconds: 3));
    final o = await repo.order(row.id);
    if (o is ApiSuccess<PcOrder> && await pcRememberOrder(box, o.data)) kept++;
  }
  if (context.mounted) pcToast(context, l.memKeptAll(kept, list.data.length));
}
