import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_result.dart';
import '../../../core/export/save_bytes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/local_prefs.dart';
import '../../../core/ui/menu_button.dart';
import '../../../core/ui/open_window.dart';
import '../../../core/ui/state_views.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/table_first.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/application/shell_state.dart';
import '../../masters/data/masters_repository.dart';
import '../../packing_ai/data/packing_ai_repository.dart';
import '../../packing_ai/domain/packing_ai.dart';
import '../../packing_ai/presentation/pk_runs.dart';
import '../../procurement/data/export_tax.dart';
import '../../procurement/data/pc_export.dart';
import '../../procurement/data/procurement_repository.dart';
import '../../procurement/domain/carton.dart';
import '../../procurement/domain/order.dart' show PcOrder;
import '../../procurement/domain/procurement.dart';
import '../../procurement/presentation/pc_file_read.dart' show pcFileExtensions, pcPickFiles;
import '../../procurement/presentation/pc_ui.dart';
import '../../goods/data/goods_repository.dart';
import '../data/carton_place_xlsx.dart';
import '../data/house_pl_xlsx.dart';
import '../data/packing_pdf.dart';
import '../domain/carton_place.dart';
import '../domain/house_pl.dart';
import '../domain/invoice_prices.dart';
import '../data/own_pl_file.dart';
import '../domain/own_pl.dart';
import '../domain/pallet_load.dart';
import '../domain/pallet_reason.dart';
import '../domain/pallet_stack.dart';
import '../domain/stack3d.dart';
import 'carton_dialogs.dart';
import 'carton_place_view.dart';
import 'ink_dialog.dart';
import 'invoice_prices_dialog.dart';
import 'packing_agent_view.dart';
import 'packing_ai_step.dart';
import 'shipments_screen.dart';
import '../../trade_qa/presentation/trade_qa_screen.dart';

/// A packing list: what this order's stock sends where, sorted onto
/// pallets (each with its size and weight), then shipped — which takes it
/// out of each case's stock and puts a 出庫 step on each case's timeline.
class ShipmentScreen extends ConsumerStatefulWidget {
  const ShipmentScreen({super.key, this.id, this.classCode, this.ai = false});

  /// A new one opened from step ⑦: the AI proposes the packing at once
  /// (0282).
  final bool ai;

  /// Null for a new one.
  final int? id;

  /// For a new one: the 識別コード whose goods to pick.
  final String? classCode;

  @override
  ConsumerState<ShipmentScreen> createState() => _ShipmentScreenState();
}

class _ShipmentScreenState extends ConsumerState<ShipmentScreen> {
  PcShipment? _loaded;
  bool _loading = true;
  String? _error;

  int? _warehouseId;
  DateTime _day = DateTime.now();
  final _dest = TextEditingController();
  final _cls = TextEditingController();
  final _note = TextEditingController();
  List<PcPallet> _pallets = [const PcPallet(no: 1)];
  List<PcPackLine> _lines = [];
  int _pallet = 1;
  List<PcStockLine> _stock = [];

  /// Orders left out of the stock to ship from (0269): by default every
  /// order of the 識別コード; a chip each, with its wish date.
  final Set<int> _excluded = {};

  /// Only the orders placed (発注日) in this period, when one is chosen (0270).
  DateTimeRange? _period;
  bool _busy = false;
  final _stockQ = TextEditingController();

  /// This shipment's invoice details (0263) and what a new one starts from.
  PcInvoiceTerms _terms = const PcInvoiceTerms();
  PcInvoiceTerms _defaults = const PcInvoiceTerms();

  bool get _editable => _loaded == null || _loaded!.planned;

  /// パッキングのAI提案 (0282), not yet taken: the proposal, the line_no
  /// each stock line was given, and what was packed before it came.
  PkProposal? _ai;
  Map<int, int> _aiLineNo = const {};
  (List<PcPallet>, List<PcPackLine>, int)? _beforeAi;
  bool _aiBusy = false;

  /// The AI's run as it goes, or the last one (0305); how it is stopped.
  PkRun? _aiRun;
  PkStop? _aiStop;
  Timer? _aiPoll;

  /// The part open above the packing list (TableFirst; null: none).
  String? _panel;

  /// The AI's pallets as it figured them (0289), by the pallet's number
  /// here: cartons and height.
  String? _aiConditions;

  /// How the pallets are made (0307): auto, gemini, claude or draft; the
  /// last choice kept for the next time.
  String _aiEngine = 'auto';

  /// 自作のPL read in and not yet kept with the shipment (it is new): kept
  /// as its packing lists once saved (several PLs may make one shipment).
  List<(String, Uint8List)> _ownPls = const [];

  /// The pallets registered (0317), and a new pallet: of the usual size
  /// (1100×1100 mm at first). One with nothing but that is empty still.
  PcPalletSettings _palletSet = const PcPalletSettings();
  PcPallet _newPallet(int no) => PcPallet(no: no, size: _palletSet.standard.label);
  bool _filled(PcPallet p) => (p.typed && p.weightKg != null) || (p.size != null && p.size != _palletSet.standard.label);

  Future<void> _palletSettings() async {
    final s = await pcPalletSettingsDialog(context, ref.read(procurementRepositoryProvider));
    if (s == null || !mounted) return;
    // The pallets still at the old usual size, with nothing on them yet.
    setState(() {
      final was = _palletSet.standard.label;
      final empty = {for (final p in _pallets) if (!_filled(p)) p.no};
      _palletSet = s;
      _pallets = [
        for (final p in _pallets)
          p.size == was && empty.contains(p.no) && !_lines.any((e) => e.pallet == p.no) ? _newPallet(p.no) : p
      ];
    });
  }

  /// What is known of the cartons of the goods here, for the weights.
  Map<String, PcCarton> _facts = const {};

  Future<void> _readFacts() async {
    final codes = {
      for (final x in _stock) (x.line.productCode ?? '').trim(),
      for (final e in _lines) (e.productCode ?? '').trim(),
    }.where((c) => c.isNotEmpty).toList();
    if (codes.isEmpty) return;
    final r = await ref.read(procurementRepositoryProvider).cartonFacts(codes);
    if (mounted && r is ApiSuccess<Map<String, PcCarton>>) setState(() => _facts = {..._facts, ...r.data});
    await _readInks();
  }

  /// The ink of the pens here (0320).
  Map<String, PcPenInk> _inks = const {};

  Future<void> _readInks() async {
    final by = <String, ({String code, String? name, String? nameEn})>{
      for (final x in _stock)
        if ((x.line.productCode ?? '').trim().isNotEmpty)
          x.line.productCode!.trim(): (code: x.line.productCode!.trim(), name: x.line.label, nameEn: x.line.nameEn),
      for (final e in _lines)
        if ((e.productCode ?? '').trim().isNotEmpty) e.productCode!.trim(): (code: e.productCode!.trim(), name: e.label, nameEn: e.nameEn),
    };
    if (by.isEmpty) return;
    final r = await ref.read(procurementRepositoryProvider).inks(by.values.toList());
    if (mounted && r is ApiSuccess<Map<String, PcPenInk>>) setState(() => _inks = {..._inks, ...r.data});
  }

  /// The pens packed whose ink is not known (once each).
  int get _noInk => {
        for (final e in _lines)
          if (_inks[(e.productCode ?? '').trim()]?.missing ?? false) e.productCode!.trim()
      }.length;

  Future<void> _editInks() async {
    final done = await pcInkDialog(
        context,
        ref.read(procurementRepositoryProvider),
        {for (final e in _lines) (e.productCode ?? '').trim(): (code: (e.productCode ?? '').trim(), name: e.label)}.values.toList(),
        _inks);
    if (done && mounted) await _readInks();
  }

  /// The goods packed as cartons, whichever pallets they are on: what the
  /// PL and the INV say.
  HousePl _house() => housePl(_lines, _facts, boardKgM2: _palletSet.boardKgM2);

  /// 箱で見る (0321): the pallets by carton; where each carton was put; the
  /// cartons chosen to be put on another.
  bool _byBox = false;
  Map<String, int> _cartonAt = const {};
  final _pickedBoxes = <String>{};

  /// 3Dの積み付け (0324): where each carton was put on its pallet, and the
  /// tab it is done in.
  Map<String, List<num>> _stackAt = const {};
  PageLink? _stackTab;

  /// What the tab was last told (null: not asked yet); the pallets begun
  /// there; whether it was said here that it puts things in.
  String? _stackSent;
  final _stackNew = <int>{};
  bool _stackSaid = false;

  void _openStack(int? pallet) {
    final l = AppLocalizations.of(context);
    _stackTab?.close();
    _stackSent = null;
    _stackSaid = false;
    final link = _stackTab = ref.read(pageOpenerProvider)('stack3d/index.html', (m) => _fromStack(m, pallet));
    if (link == null) pcToast(context, l.s3NoTab);
  }

  /// What the 3D tab shows of the shipment as it is now.
  Map<String, Object?> _stackNow([int? pallet]) => stackPlan(
        places: _places(),
        pallets: _pallets,
        at: _stackAt,
        set: _palletSet,
        name: _loaded?.shipNo ?? AppLocalizations.of(context).pcNewShipment,
        lang: Localizations.localeOf(context).languageCode,
        dark: Theme.of(context).brightness == Brightness.dark,
        edit: _editable && ref.read(pcRightsProvider).ship,
        // A new one is first saved here, where it gets its number.
        saves: widget.id != null,
        pallet: pallet,
      );

  String _stackSig(Map<String, Object?> plan) => jsonEncode({...plan}..remove('pallet'));

  /// The tab told of the shipment, when it is not what it shows.
  void _tellStack({int? pallet}) {
    final link = _stackTab;
    if (!mounted || link == null || _busy) return;
    final plan = _stackNow(pallet), sig = _stackSig(plan);
    if (sig == _stackSent) return;
    _stackSent = sig;
    link.send({...plan, 'unsaved': _shape() != _shapeSaved});
  }

  /// What is on which pallet and how, and that as last saved.
  String _shapeSaved = '';
  String _shape() => jsonEncode([
        [for (final p in _pallets) [p.no, p.size, p.tallOk]],
        [for (final e in _lines) [e.lineId, e.pallet, e.qty]],
        _stackAt,
        _cartonAt,
      ]);

  Future<void> _fromStack(Map<String, Object?> m, int? pallet) async {
    final link = _stackTab;
    if (!mounted || link == null) return;
    switch (m['type']) {
      case 'stack3d-ready':
        _stackSent = null;
        _tellStack(pallet: pallet);
      case 'stack3d-put':
        if (_busy) return link.send({'type': 'stack3d-taken', 'ok': false, 'busy': true});
        final places = _places();
        final got = _editable ? stackBack(m, places) : null;
        link.send({'type': 'stack3d-taken', 'ok': got != null});
        if (got == null) {
          if (!_editable) return;
          // Not of the cartons there are now: those shown there again.
          _stackSent = '';
          return _tellStack();
        }
        _takeStack(places, got);
      case 'stack3d-save':
        final id = _busy || !_editable || widget.id == null ? null : await _save();
        if (id == null && mounted) link.send({'type': 'stack3d-saved', 'ok': false});
    }
  }

  void _takeStack(List<CartonPlace> places, StackBack got) {
    final used = {for (final e in got.at.values) e.first.toInt()};
    final begun = used.where((no) => !_pallets.any((p) => p.no == no)).toList();
    _stackNew.addAll(begun);
    _pallets = [
      for (final p in [..._pallets, for (final no in begun) _newPallet(no)])
        switch (got.pallets[p.no]) {
          null => p,
          final x => (x.size == null || x.size == p.size ? p : p.withSize(x.size)).withTall(x.tallOk),
        }
    ]..sort((a, b) => a.no.compareTo(b.no));
    _putBoxes(places, got.to);
    setState(() {
      _stackAt = got.at;
      // Begun there and emptied again (undone): gone.
      _pallets = [for (final p in _pallets) if (!_stackNew.contains(p.no) || _lines.any((e) => e.pallet == p.no)) p];
      if (!_pallets.any((p) => p.no == _pallet)) _pallet = _pallets.first.no;
    });
    _stackSent = _stackSig(_stackNow());
    if (_stackSaid) return;
    _stackSaid = true;
    pcToast(context, AppLocalizations.of(context).s3Back);
  }

  /// The pallet changed; of another size, what stands on it is stacked anew
  /// (and a height allowed before is to be looked at again). [say]: whether
  /// the cartons go on it, said at once.
  void _setPallet(int no, PcPallet Function(PcPallet p) f, {bool say = false}) {
    setState(() {
      _pallets = [
        for (final p in _pallets)
          if (p.no != no)
            p
          else
            switch (f(p)) {
              final x when pcPalletDims(x.size, _palletSet) == pcPalletDims(p.size, _palletSet) => x,
              final x => () {
                  _stackAt = {for (final e in _stackAt.entries) if (e.value.first != no) e.key: e.value};
                  return x.withTall(false);
                }(),
            }
      ];
    });
    if (!say || !_lines.any((e) => e.pallet == no)) return;
    final l = AppLocalizations.of(context);
    final p = _pallets.firstWhere((p) => p.no == no), x = _loadOf(p, _places());
    if (x.baseKg == 0) return;
    final (len, wid) = pcPalletDims(p.size, _palletSet);
    final s = PcPalletSize(lCm: len, wCm: wid).label, max = _palletSet.maxHeightCm;
    pcToast(
        context,
        x.over.isNotEmpty
            ? '$s: ${l.pzOver(pcBoxNos(x.over))}'
            : x.heightCm > max + 0.5
                ? l.pzSizeHigh(s, '${x.heightCm}', '${max.round()}')
                : l.pzSizeFits(s, '${x.heightCm}'));
  }

  /// Higher than the limit: looked at by a person, and allowed.
  Future<void> _allowTall(PcPallet p, int cm) async {
    if (p.tallOk) return _setPallet(p.no, (p) => p.withTall(false));
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.pzAllowTitle('${p.no}', '$cm', '${_palletSet.maxHeightCm.round()}')),
        content: SizedBox(width: 420, child: Text(l.pzAllowBody)),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.pcCancel)),
          FilledButton(key: const ValueKey('tall-ok'), onPressed: () => Navigator.of(c).pop(true), child: Text(l.pzAllowYes)),
        ],
      ),
    );
    if (ok == true && mounted) _setPallet(p.no, (p) => p.withTall(true));
  }

  List<CartonPlace> _places() => placeCartons(_house(), _cartonAt);

  /// The cartons of [to] put on their pallets: their pieces go there, and
  /// every other carton stays where it was.
  void _putBoxes(List<CartonPlace> all, Map<CartonPlace, int> to) => setState(() {
        _lines = moveCartons(_lines, to);
        _cartonAt = {...cartonPalletsOf(all), for (final e in to.entries) e.key.key: e.value};
        _pickedBoxes.clear();
        _picked.clear();
      });

  /// The chosen cartons onto pallet [to] (null: a new one).
  void _moveBoxes(int? to) {
    final all = _places();
    final chosen = [for (final c in all) if (_pickedBoxes.contains(c.key)) c];
    if (chosen.isEmpty) return;
    final no = to ?? _pallets.map((p) => p.no).fold(0, (a, b) => a > b ? a : b) + 1;
    if (to == null) _pallets = [..._pallets, _newPallet(no)];
    _putBoxes(all, {for (final c in chosen) c: no});
    pcToast(context, AppLocalizations.of(context).cpMoved('${chosen.fold(0, (a, c) => a + c.box.count)}', '$no'));
  }

  /// パッキング担当 (0322): the proposal the shipment was packed by (saved
  /// before), what was said with the agent, and the pallets whose reasons
  /// are open.
  PkProposal? _made;
  final _talk = AgentTalk();
  final _whyOpen = <int>{};

  Future<void> _readMade(int id) async {
    final r = await ref.read(packingAiRepositoryProvider).proposal(id);
    if (mounted && r is ApiSuccess<PkProposal>) setState(() => _made = r.data);
  }

  /// Why each pallet is as it is ([places], [loads]: as drawn).
  Map<int, List<PalletWhy>> _reasons(List<CartonPlace> places) => palletReasons(
        lines: _lines,
        loads: {
          for (final p in _pallets)
            if (_lines.any((e) => e.pallet == p.no)) p.no: _loadOf(p, places)
        },
        kgOf: (e) => pcLineLoad(e.qty, weightG: e.unitWeightG, carton: _cartonOf(e), set: _palletSet).kg,
        set: _palletSet,
        made: _ai ?? _made,
      );

  /// Asked of the agent: an answer, or goods it would move — shown with
  /// what the pallets come to, and moved only when taken (_takeOffer).
  Future<void> _askAgent(String message) async {
    final l = AppLocalizations.of(context);
    final was = [..._lines];
    // One line to a product line, whichever pallets it is on.
    final ids = {for (final e in was) e.lineId}.toList();
    final no = {for (final (i, id) in ids.indexed) id: i + 1};
    final pallets = <int, Map<int, int>>{};
    for (final e in was) {
      final p = pallets[e.pallet] ??= {};
      p[no[e.lineId]!] = (p[no[e.lineId]!] ?? 0) + e.qty;
    }
    final before = [..._talk.said];
    setState(() {
      _talk
        ..busy = true
        ..error = null
        ..offer = null
        ..lesson = null
        ..skipped = const []
        ..said.add((false, message));
    });
    final r = await ref.read(packingAiRepositoryProvider).ask(message,
        lines: [
          for (final id in ids)
            switch (was.firstWhere((e) => e.lineId == id)) {
              final e => PkLine(
                  lineNo: no[id],
                  code: e.productCode,
                  jan: e.janCode,
                  name: e.label,
                  maker: e.maker,
                  qty: was.where((x) => x.lineId == id).fold<int>(0, (a, x) => a + x.qty).toDouble(),
                  weightG: e.unitWeightG,
                  classCode: e.classCode,
                  supplierId: e.supplierId,
                  supplier: e.supplierName,
                ),
            },
        ],
        pallets: pallets,
        tallOk: {for (final p in _pallets) if (p.tallOk) p.no},
        talk: before.length > 6 ? before.sublist(before.length - 6) : before,
        constraints: (_ai ?? _made)?.constraints ?? _aiConditions,
        made: (_ai ?? _made)?.rationale);
    if (!mounted) return;
    setState(() {
      _talk.busy = false;
      switch (r) {
        case ApiFailure(:final message):
          _talk.error = message;
        case ApiSuccess(:final data):
          _talk
            ..said.add((true, data.reply.isEmpty ? '—' : data.reply))
            ..skipped = data.skipped
            ..lesson = data.lesson;
          if (data.moves.isEmpty) break;
          final after = _afterMoves(was, [
            for (final m in data.moves)
              if (m.lineNo >= 1 && m.lineNo <= ids.length) (lineId: ids[m.lineNo - 1], from: m.from, to: m.to, qty: m.qty)
          ]);
          if (after == null) {
            _talk.error = l.agStale;
            break;
          }
          final a = _loadsOf(was), b = _loadsOf(after);
          String on(List<PcPackLine> ls, int p) => ([for (final e in ls) if (e.pallet == p) '${e.lineId}x${e.qty}']..sort()).join(',');
          _talk.offer = AgentOffer(
            answer: data,
            was: was,
            lines: after,
            products: {for (final m in data.moves) m.lineNo}.length,
            pallets: [
              for (final p in {...a.keys, ...b.keys}.toList()..sort())
                if (on(was, p) != on(after, p)) (no: p, before: a[p], after: b[p])
            ],
          );
      }
    });
  }

  /// [lines] with [moves] made, and each carton the moves cut in two put
  /// whole on the pallet with most of it; null when they cannot be made.
  List<PcPackLine>? _afterMoves(List<PcPackLine> lines, List<LineMove> moves) {
    List<CartonPlace> places(List<PcPackLine> x) => placeCartons(housePl(x, _facts, boardKgM2: _palletSet.boardKgM2), _cartonAt);
    final moved = moveLines(lines, moves);
    if (moved == null) return null;
    final cut = {for (final c in places(lines)) if (c.split) c.key};
    return moveCartons(moved, {for (final c in places(moved)) if (c.split && !cut.contains(c.key)) c: c.pallet});
  }

  Map<int, PcPalletLoad> _loadsOf(List<PcPackLine> lines) {
    final places = placeCartons(housePl(lines, _facts, boardKgM2: _palletSet.boardKgM2), _cartonAt);
    return {
      for (final no in {for (final e in lines) e.pallet})
        no: switch (_pallets.where((p) => p.no == no).firstOrNull?.size ?? _palletSet.standard.label) {
          final size => palletLoadOf(places, no, size, _palletSet, pcPalletLoad(lines.where((e) => e.pallet == no), size, _facts, _palletSet), at: _stackAt),
        }
    };
  }

  /// What the agent would move, moved: the pallets it empties go, a new one
  /// comes. Kept with the shipment when that is saved.
  void _takeOffer() {
    final o = _talk.offer;
    if (o == null || !listEquals(o.was, _lines)) return;
    setState(() {
      final used = {for (final e in o.lines) e.pallet}, before = {for (final e in o.was) e.pallet};
      final have = {for (final p in _pallets) p.no};
      _lines = [...o.lines];
      _pallets = [
        for (final p in _pallets) if (used.contains(p.no) || !before.contains(p.no)) p,
        for (final no in used.toList()..sort()) if (!have.contains(no)) _newPallet(no),
      ]..sort((a, b) => a.no.compareTo(b.no));
      if (!_pallets.any((p) => p.no == _pallet)) _pallet = _pallets.first.no;
      _picked.clear();
      _pickedBoxes.clear();
      _talk.offer = null;
    });
    pcToast(context, AppLocalizations.of(context).agTaken);
  }

  Future<void> _learnLesson(bool yes) async {
    final text = _talk.lesson;
    setState(() => _talk.lesson = null);
    if (!yes || text == null) return;
    final id = await pcRun(context, ref.read(packingAiRepositoryProvider).saveLesson(text: text));
    if (id != null && mounted) pcToast(context, AppLocalizations.of(context).agLearnt);
  }

  /// Shipped: what was moved since the AI's proposal was taken is learnt
  /// from as well.
  Future<void> _learnShipped(int proposal, PkPacking taken) async {
    final l = AppLocalizations.of(context);
    final r = await ref.read(packingAiRepositoryProvider).learn(proposal, taken);
    if (!mounted) return;
    if (r case ApiSuccess(:final data) when data.review != null) pcToast(context, l.paiLearned(data.diff?.changes.length ?? 0));
  }

  /// The lines chosen to be moved together: (line, pallet).
  final _picked = <(int, int)>{};

  List<PcPackLine> get _pickedLines => [for (final e in _lines) if (_picked.contains((e.lineId, e.pallet))) e];

  /// The chosen lines all onto pallet [to] (null: a new one).
  void _movePicked(int? to) {
    final l = AppLocalizations.of(context);
    final moved = _pickedLines;
    if (moved.isEmpty) return;
    final no = to ?? _pallets.map((p) => p.no).fold(0, (a, b) => a > b ? a : b) + 1;
    setState(() {
      if (to == null) _pallets = [..._pallets, _newPallet(no)];
      for (final e in moved) {
        if (e.pallet == no) continue;
        _lines.remove(e);
        // Onto a pallet that already holds the line: one row.
        final j = _lines.indexWhere((x) => x.lineId == e.lineId && x.pallet == no);
        j < 0 ? _lines.add(e.copyWith(pallet: no)) : _lines[j] = _lines[j].copyWith(qty: _lines[j].qty + e.qty);
      }
      _picked.clear();
    });
    pcToast(context, l.mvDone('${moved.length}', '$no'));
  }

  /// The carton of a line, as its supplier sends it (0319).
  PcCarton? _cartonOf(PcPackLine e) => pcCartonOf(_facts, e.productCode, supplierId: e.supplierId, supplier: e.supplierName);

  /// By the cartons of the PL ([places]), so that the pallets come to what
  /// the PL says.
  PcPalletLoad _loadOf(PcPallet p, List<CartonPlace> places) => palletLoadOf(
      places, p.no, p.size, _palletSet, pcPalletLoad(_lines.where((e) => e.pallet == p.no), p.size, _facts, _palletSet), at: _stackAt);

  /// The pallets with their weights as of now (0318): reckoned from what is
  /// on them, unless put in by hand; once shipped, as they were.
  List<PcPallet> get _weighed => _weighedBy(_editable ? _places() : const []);
  List<PcPallet> _weighedBy(List<CartonPlace> places) => !_editable
      ? _pallets
      : [
          for (final p in _pallets)
            if (!_lines.any((e) => e.pallet == p.no))
              p.typed ? p : p.withKg(null, typed: false)
            else
              p.typed
                  ? p.withKg(p.weightKg, tare: pcPalletBaseKg(p.size, _palletSet), typed: true)
                  : switch (_loadOf(p, places)) { final x => p.withKg(x.kg, tare: x.baseKg, typed: false) }
        ];

  /// The cartons not known, looked up by themselves on opening (0292).
  String? _cartonNote;
  bool _cartonBusy = false;

  @override
  void initState() {
    super.initState();
    if (widget.id == null) {
      _warehouseId = ref.read(selectedWarehouseProvider);
      _cls.text = widget.classCode ?? '';
    }
    _load();
  }

  @override
  void dispose() {
    _aiPoll?.cancel();
    _stackTab?.close();
    for (final c in [_dest, _cls, _note, _stockQ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(procurementRepositoryProvider);
    final set = await repo.palletSettings();
    if (!mounted) return;
    if (set is ApiSuccess<PcPalletSettings>) _palletSet = set.data;
    if (widget.id == null) _pallets = [for (final p in _pallets) p.size == null ? _newPallet(p.no) : p];
    if (widget.id != null) {
      final r = await repo.shipment(widget.id!);
      if (!mounted) return;
      r.when(
        success: (s) {
          _loaded = s;
          nameTab(ref, AppRoutes.shipment(widget.id!), s.shipNo);
          _warehouseId = s.warehouseId;
          _day = s.shippedOn ?? DateTime.now();
          _dest.text = s.destination ?? '';
          _cls.text = s.classCode ?? '';
          _note.text = s.note ?? '';
          // Without a size, and still planned: the usual one.
          _pallets = s.pallets.isEmpty
              ? [_newPallet(1)]
              : [for (final p in s.pallets) s.planned && p.size == null ? p.withSize(_palletSet.standard.label) : p];
          _lines = [...s.lines];
          _pallet = _pallets.first.no;
          _terms = s.invoice;
          _cartonAt = s.cartonPallets;
          _stackAt = s.cartonStack;
          _withPallets = s.withPallets;
          _shapeSaved = _shape();
          if (s.packingProposalId != null && s.planned) _readMade(s.packingProposalId!);
        },
        failure: (f) => _error = f.message,
      );
    }
    final d = await repo.invoiceDefaults();
    if (d is ApiSuccess<PcInvoiceTerms>) _defaults = d.data;
    await _loadStock();
    await _readFacts();
    if (!mounted) return;
    setState(() {
      _loading = false;
      // Nothing packed yet: what to pack is open (from step ⑦, the AI's part).
      if (_editable && ref.read(pcRightsProvider).ship && _lines.isEmpty) _panel = widget.ai ? 'ai' : 'stock';
    });
    if (_editable) _autoCartons();
    // From step ⑦ (?ai=1) nothing starts by itself: the packing list may
    // be made by hand or a PL file read in; the AI is asked with its button.
  }

  /// The AI's packing for the stock not yet on a pallet (from past
  /// shipments, the examples and the rules), put on new pallets after the
  /// ones in use; [ask]: the conditions asked for first.
  Future<void> _propose({bool ask = true}) async {
    final l = AppLocalizations.of(context);
    // Asked again: what is left once the last proposal goes (all of it was
    // on the AI's pallets, so nothing would seem left).
    final before = _ai == null ? null : _beforeAi?.$2;
    int packedBefore(int lineId) => (before ?? _lines).where((e) => e.lineId == lineId).fold(0, (a, e) => a + e.qty);
    final left = pcPackingLeft(_shownStock, packedBefore);
    if (left.isEmpty) return pcToast(context, l.paiNothing);
    final repo = ref.read(packingAiRepositoryProvider);
    if (_aiConditions == null) {
      final last = await repo.proposals();
      if (!mounted) return;
      if (last is ApiSuccess<List<PkProposal>>) {
        _aiConditions = last.data.map((p) => p.constraints).whereType<String>().firstOrNull ?? '';
      }
    }
    String? conditions = _aiConditions;
    if (ask) {
      final asked = await pcAskPackingConditions(context,
          products: left.length, qty: left.fold(0, (a, x) => a + x.$2), initial: _aiConditions, engine: _aiEngine);
      if (asked == null || !mounted) return;
      conditions = asked.conditions;
      _aiConditions = conditions;
      _aiEngine = asked.engine;
    }
    // Asked again: the last proposal goes first, as if it never came.
    if (_ai != null) _undoAi(silent: true);
    final again = pcPackingLeft(_shownStock, _packed);
    final input = pcPackingInput(again);
    final orders = {for (final (s, _) in again) s.orderId};
    // 0305: the run named, read as it goes for the progress bar, and
    // stoppable (中止).
    final job = pkNewJob();
    final stop = PkStop();
    setState(() {
      _aiBusy = true;
      // How far it has got, and 中止: seen while it works.
      _panel = 'ai';
      _aiStop = stop;
      _aiRun = PkRun(job: job, products: input.length, startedAt: DateTime.now());
    });
    _aiPoll?.cancel();
    _aiPoll = Timer.periodic(const Duration(milliseconds: 1500), (_) => _readRun(job));
    final made = await repo.propose(
      title: [_loaded?.shipNo ?? l.pcNewShipment, _cls.text.trim(), _dest.text.trim()].where((x) => x.isNotEmpty).join(' '),
      lines: input,
      constraints: (conditions ?? '').isEmpty ? null : conditions,
      orderId: orders.length == 1 ? orders.single : null,
      job: job,
      stop: stop,
      engine: _aiEngine,
    );
    if (stop.stopped) return;
    PkProposal? got;
    if (made is ApiSuccess<int>) {
      final p = await repo.proposal(made.data);
      if (p is ApiSuccess<PkProposal>) got = p.data;
    }
    _aiPoll?.cancel();
    if (!mounted || stop.stopped) return;
    if (got == null) {
      final why = made is ApiFailure<int> ? made.message : '';
      // No word from the function (cut off, the connection): kept in the run
      // log from here; the reason it gave, when it gave one, kept as it is.
      if (made case ApiFailure(:final message, :final statusCode)) {
        await repo.runFailed(job, error: message, cause: pkClientCause(message, statusCode));
      }
      final r = await repo.run(job);
      if (!mounted) return;
      setState(() {
        _aiBusy = false;
        _aiRun = (r is ApiSuccess<PkRun?> ? r.data : null) ??
            PkRun(job: job, products: input.length, status: PkRunStatus.failed, error: why, cause: 'other', stage: _aiRun?.stage);
      });
      return pcToast(context, l.paiFailed(why));
    }
    setState(() {
      _aiBusy = false;
      _aiRun = null;
    });
    final p = got;
    setState(() {
      _beforeAi = ([..._pallets], [..._lines], _pallet);
      final used = {for (final e in _lines) e.pallet};
      final keep = [
        for (final x in _pallets)
          if (used.contains(x.no) || _filled(x)) x
      ];
      final base = keep.map((x) => x.no).fold(0, (a, b) => a > b ? a : b);
      _pallets = keep;
      for (var i = 0; i < p.pallets.length; i++) {
        final no = base + i + 1;
        final pl = p.pallets[i];
        _pallets = [..._pallets, PcPallet(no: no, size: pl.size ?? _palletSet.standard.label)];
        for (final x in pl.lines) {
          final at = (x.lineNo ?? 0) - 1;
          final qty = (x.qty ?? 0).round();
          if (at < 0 || at >= again.length || qty <= 0) continue;
          _add(again[at].$1, qty, pallet: no);
        }
      }
      if (_pallets.isEmpty) _pallets = [_newPallet(1)];
      _pallet = base + 1 <= _pallets.last.no ? base + 1 : _pallets.first.no;
      _ai = p;
      _aiLineNo = {for (var i = 0; i < again.length; i++) again[i].$1.line.id!: i + 1};
    });
  }

  /// The run as it goes, read for the progress bar.
  Future<void> _readRun(String job) async {
    final r = await ref.read(packingAiRepositoryProvider).run(job);
    if (!mounted || !_aiBusy || _aiRun?.job != job) return;
    if (r case ApiSuccess(:final data?)) setState(() => _aiRun = data);
  }

  /// 中止: the call given up on at once, and the function told to stop at
  /// its next step (nothing is kept).
  Future<void> _cancelAi() async {
    final l = AppLocalizations.of(context);
    final job = _aiRun?.job;
    _aiStop?.stop();
    _aiPoll?.cancel();
    setState(() {
      _aiBusy = false;
      _aiRun = _aiRun == null
          ? null
          : PkRun(job: _aiRun!.job, products: _aiRun!.products, status: PkRunStatus.cancelled, stage: _aiRun!.stage, errorStage: _aiRun!.stage);
    });
    pcToast(context, l.prnCancelled);
    if (job == null) return;
    final repo = ref.read(packingAiRepositoryProvider);
    await repo.cancelRun(job);
    final r = await repo.run(job);
    // As kept: stopped, or ended just before (never shown as still running).
    if (r case ApiSuccess(:final data?) when data.status != PkRunStatus.running) {
      if (mounted && !_aiBusy && _aiRun?.job == job) setState(() => _aiRun = data);
    }
  }

  /// The proposal taken back: the pallets as they were before it, and the
  /// AI told it was not taken.
  void _undoAi({bool silent = false}) {
    final p = _ai, before = _beforeAi;
    if (p == null) return;
    setState(() {
      if (before != null) {
        _pallets = before.$1;
        _lines = before.$2;
        _pallet = before.$3;
      }
      _ai = null;
      _beforeAi = null;
      _aiLineNo = const {};
    });
    ref.read(packingAiRepositoryProvider).decide(p.id, adopt: false);
  }

  /// A shipment saved from a proposal: the proposal taken (as the person
  /// left it — what they changed, the AI weighs and learns from), and the
  /// shipment marked as made from it.
  Future<void> _takeAi(int shipmentId) async {
    final p = _ai;
    if (p == null) return;
    final l = AppLocalizations.of(context);
    final taken = pcPackingTaken(_weighed, _lines, _aiLineNo);
    setState(() {
      _made = p;
      _ai = null;
      _beforeAi = null;
      _aiLineNo = const {};
    });
    final r = await ref.read(packingAiRepositoryProvider).decide(p.id, adopt: true, taken: taken);
    await ref.read(procurementRepositoryProvider).linkShipmentPacking(shipmentId, p.id);
    if (!mounted) return;
    if (r is ApiSuccess<PkDecision>) {
      final n = r.data.diff?.changes.length ?? 0;
      pcToast(context, n > 0 ? l.paiLearned(n) : l.paiAdopted);
    }
  }

  Future<void> _loadStock() async {
    if (!_editable) return;
    final r = await ref
        .read(procurementRepositoryProvider)
        .stock(warehouseId: _warehouseId, classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim(), except: widget.id);
    if (!mounted) return;
    setState(() => _stock = r.when(success: (d) => d, failure: (_) => const []));
  }

  /// 品番 (or JAN) typed or scanned in the search, then Enter: the one
  /// line it names goes onto the pallet being loaded, all that is left of it.
  void _pickByCode(String text) {
    final l = AppLocalizations.of(context);
    final key = pcCodeKey(text);
    final hits = [
      for (final g in pcStockGroups(_shownStock))
        if (key != null && g.any((s) => pcCodeKey(s.line.productCode) == key || s.line.janCode == text.trim())) g,
    ];
    if (hits.length != 1) {
      if (hits.length > 1) pcToast(context, l.pcCodeManyHits(hits.length));
      return;
    }
    final left = hits.single.fold<int>(0, (a, s) => a + s.free - _packed(s.line.id!));
    if (left <= 0) return pcToast(context, l.pcNoneLeft);
    _addFifo(hits.single, left);
    setState(_stockQ.clear);
    pcToast(context, l.pcPickedToPallet(hits.single.first.line.label, fmtQty(left), _pallet));
  }

  /// The stock of the orders not left out.
  List<PcStockLine> get _shownStock => [
        for (final s in _stock)
          if (pcStockTaken(s, _excluded, _period)) s
      ];

  /// [qty] of one product of one 識別コード onto the pallet, taken from the
  /// oldest order first (先入れ先出し, 0269).
  void _addFifo(List<PcStockLine> group, int qty) {
    var rest = qty;
    for (final s in group) {
      if (rest <= 0) break;
      final take = (s.free - _packed(s.line.id!)).clamp(0, rest);
      if (take > 0) _add(s, take);
      rest -= take;
    }
  }

  int _packed(int lineId) => _lines.where((e) => e.lineId == lineId).fold(0, (a, e) => a + e.qty);

  void _add(PcStockLine s, int qty, {int? pallet}) {
    if (qty <= 0) return;
    final on = pallet ?? _pallet;
    setState(() {
      final i = _lines.indexWhere((e) => e.lineId == s.line.id && e.pallet == on);
      if (i >= 0) {
        _lines[i] = _lines[i].copyWith(qty: _lines[i].qty + qty);
      } else {
        _lines.add(_packLineOf(s, qty, on));
      }
      _warehouseId ??= s.warehouseId;
    });
  }

  PcPackLine _packLineOf(PcStockLine s, int qty, int pallet) => PcPackLine(
        lineId: s.line.id!,
        pallet: pallet,
        qty: qty,
        caseNo: s.caseNo,
        label: s.line.label,
        janCode: s.line.janCode,
        productCode: s.line.productCode,
        maker: s.line.maker,
        classCode: s.line.classCode ?? s.classCode,
        nameEn: s.line.nameEn,
        unitPrice: s.line.unitPrice,
        orderNo: s.orderNo,
        unitWeightG: s.line.unitWeightG,
        weightSource: s.line.weightSource,
        supplierId: s.supplierId,
        supplierName: s.supplierName,
      );

  /// The total weight with the pallets (0323), as chosen for this shipment.
  bool _withPallets = false;

  Map<String, dynamic> _payload() {
    // Which carton is where; not counted yet: what was kept stays.
    final places = _places();
    return {
        if (places.any((c) => c.box.no != null)) 'carton_pallets': cartonPalletsOf(places),
        if (_stackAt.isNotEmpty) 'carton_stack': stackKept(_stackAt, places),
        if (widget.id != null) 'id': widget.id,
        'weight_with_pallets': _withPallets,
        'warehouse_id': _warehouseId,
        'shipped_on': '${_day.year}-${_day.month.toString().padLeft(2, '0')}-${_day.day.toString().padLeft(2, '0')}',
        'destination': _dest.text.trim().isEmpty ? null : _dest.text.trim(),
        'class_code': _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
        'note': _note.text.trim().isEmpty ? null : _note.text.trim(),
        'pallets': [
          for (final p in _weighed)
            if (_lines.any((e) => e.pallet == p.no) || _filled(p)) p.toJson(),
        ],
        'lines': [for (final e in _lines) e.toJson()],
        if (!_terms.isEmpty) 'invoice': _terms.toJson(),
      };
  }

  void _refreshLists() {
    ref.invalidate(pcShipmentsProvider);
    ref.invalidate(pcDashboardProvider);
    ref.invalidate(pcAlertsProvider);
    ref.invalidate(pcOrdersProvider);
    ref.invalidate(pcOrderProvider);
  }

  Future<int?> _save() async {
    final l = AppLocalizations.of(context);
    if (_lines.isEmpty) {
      pcToast(context, l.pcErrShipmentEmpty);
      return null;
    }
    setState(() => _busy = true);
    final shape = _shape();
    final id = await pcRun(context, ref.read(procurementRepositoryProvider).saveShipment(_payload()));
    if (mounted) setState(() => _busy = false);
    if (id != null) {
      _shapeSaved = shape;
      if (_stackSent != null) _stackTab?.send({'type': 'stack3d-saved', 'ok': true});
      if (_ownPls.isNotEmpty) await _keepOwnPl(id);
      _refreshLists();
      if (_ai != null && mounted) await _takeAi(id);
    }
    return id;
  }

  Future<void> _ship() async {
    final l = AppLocalizations.of(context);
    await _ensureEnglish();
    if (!mounted) return;
    final none = _noEnglish;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.pcShipConfirmTitle),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.pcShipConfirmBody(fmtDay(_day), fmtQty(_lines.fold<int>(0, (a, e) => a + e.qty)))),
          const SizedBox(height: 12),
          Text('${_withPallets ? l.frTitleWith : l.frTitle}: ${_current().totalKg.toStringAsFixed(1)} kg',
              key: const ValueKey('ship-freight'), style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(_withPallets ? l.frNet(_current().freightKg.toStringAsFixed(1)) : l.frGross(_current().palletsKg.toStringAsFixed(1))),
          if (none > 0) ...[
            const SizedBox(height: 12),
            Row(key: const ValueKey('ship-no-english'), crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.warning_amber_rounded, size: 18, color: Colors.amber.shade800),
              const SizedBox(width: 6),
              Flexible(child: Text(l.dscMissing('$none'), style: TextStyle(color: Colors.amber.shade800))),
            ]),
          ],
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.pcCancel)),
          FilledButton(key: const ValueKey('ship-confirm'), onPressed: () => Navigator.of(context).pop(true), child: Text(l.pcShipNow)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    // Taken before now: moved about since, perhaps (taken with this save, it
    // is learnt from there).
    final made = _ai == null ? _made?.id ?? _loaded?.packingProposalId : null;
    final id = await _save();
    if (id == null || !mounted) return;
    final taken = pcPackingTaken(_weighed, _lines, {for (final e in _lines) e.lineId: e.lineId});
    final done = await pcRun(context, ref.read(procurementRepositoryProvider).ship(id, day: _day));
    if (done != null && mounted) {
      if (made != null) unawaited(_learnShipped(made, taken));
      _refreshLists();
      pcToast(context, l.pcShippedToast);
      context.go(AppRoutes.shipment(id));
      if (widget.id == id) {
        setState(() => _loading = true);
        await _load();
      }
    }
  }

  /// A packing list or invoice made: downloaded, and — once the shipment is
  /// saved — kept with it as its next version (on each order's timeline).
  Future<void> _keep(String kind, String fileName, Uint8List bytes, {String? title}) async {
    final id = widget.id ?? _loaded?.id;
    final rights = ref.read(pcRightsProvider);
    await pcKeepDoc(context, ref.read(procurementRepositoryProvider),
        id != null && (rights.ship || rights.receive) ? PcDocOwner.shipment(id) : null, kind, fileName, bytes,
        title: title);
    if (id != null && mounted) {
      final r = await ref.read(procurementRepositoryProvider).shipment(id);
      if (!mounted) return;
      r.when(success: (s) => setState(() => _loaded = s), failure: (_) {});
      _refreshLists();
    }
  }

  /// The packing list opened in ONLYOFFICE (0284): the shipment saved first
  /// when it is new or changed, the PL made from it and kept with it as its
  /// next version, then opened — what is saved there comes back as the
  /// version after. The tab is opened now, from the click.
  Future<void> _openPackingInOffice() async {
    final l = AppLocalizations.of(context);
    final tab = openHtmlTab();
    final repo = ref.read(procurementRepositoryProvider);
    await _ensureEnglish();
    if (!mounted) {
      tab?.close();
      return;
    }
    final id = _editable ? await _save() : (widget.id ?? _loaded?.id);
    if (id == null || !mounted) {
      tab?.close();
      return;
    }
    final name = shipDocName(l, _current(), _terms.over(_defaults), 'PL');
    final bytes = buildPackingListXlsx(l, _current(), _house(), terms: _terms.over(_defaults), inks: _inks);
    final v = await pcRun(context, repo.addDoc(PcDocOwner.shipment(id), 'packing_list', name, bytes));
    if (v == null || !mounted) {
      tab?.close();
      return;
    }
    final doc = PcDoc(id: v.id, kind: 'packing_list', version: v.version, fileName: name, path: '', at: DateTime.now());
    await pcOpenInOffice(context, repo, doc, tab: tab);
    if (!mounted) return;
    final s = await repo.shipment(id);
    if (!mounted) return;
    s.when(success: (x) => setState(() => _loaded = x), failure: (_) {});
    _refreshLists();
    if (widget.id == null) context.go(AppRoutes.shipment(id));
  }

  /// The proposal as it is on the screen, made into a workbook to check
  /// with — the PL as it goes out, the same with our names, and what to put
  /// right — without saving the shipment. In Excel (a download), or in
  /// ONLYOFFICE ([office]: kept as a 作業用の書類, opened in a tab).
  Future<void> _checkPacking({bool office = false}) async {
    final l = AppLocalizations.of(context);
    final tab = office ? openHtmlTab() : null;
    final repo = ref.read(procurementRepositoryProvider);
    await _ensureEnglish();
    if (!mounted) {
      tab?.close();
      return;
    }
    setState(() => _busy = true);
    await _readFacts();
    if (!mounted) {
      tab?.close();
      return;
    }
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final name = '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}_${l.paiCheckFile}.xlsx';
    final bytes = buildPackingCheckXlsx(l, _current(), _house(), terms: _terms.over(_defaults), inks: _inks);
    if (office) {
      final doc = await pcRun(context, repo.addWorkDoc(name, bytes, kind: 'packing_list', title: l.paiCheckFile));
      if (doc == null || !mounted) {
        tab?.close();
      } else {
        await pcOpenInOffice(context, repo, doc, tab: tab);
      }
    } else {
      await saveBytes(name, bytes);
    }
    if (mounted) setState(() => _busy = false);
  }

  /// 外箱 (0292): the products to ship whose outer carton nothing is known
  /// of (not this product, not its series) looked up by themselves — the
  /// web first, the AI's estimate where the web has nothing — so the
  /// packing proposal has them. At most 30 at a time; a product looked up
  /// is not asked again for a week (the browser keeps when).
  Future<void> _autoCartons() async {
    final repo = ref.read(procurementRepositoryProvider);
    final byCode = <String, PcStockLine>{};
    for (final g in pcStockGroups(_stock)) {
      final code = (g.first.line.productCode ?? '').trim();
      if (code.isNotEmpty) byCode.putIfAbsent(code, () => g.first);
    }
    if (byCode.isEmpty) return;
    final facts = await repo.cartonFacts(byCode.keys.toList());
    if (!mounted || facts is! ApiSuccess<Map<String, PcCarton>>) return;
    final now = DateTime.now();
    bool recent(String code) {
      final at = DateTime.tryParse(readLocalPref('carton.asked.${pcCodeKey(code) ?? code}') ?? '');
      return at != null && now.difference(at).inDays < 7;
    }

    final want = [
      for (final e in byCode.entries)
        if (!(facts.data[e.key]?.sized ?? false) && !recent(e.key)) e.value
    ].take(30).toList();
    if (want.isEmpty) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _cartonBusy = true;
      _cartonNote = l.paiCartonAuto(want.length);
    });
    final r = await repo.cartonLookup([
      for (final s in want) (code: s.line.productCode!.trim(), maker: s.line.maker, name: s.line.label),
    ]);
    for (final s in want) {
      final code = s.line.productCode!.trim();
      writeLocalPref('carton.asked.${pcCodeKey(code) ?? code}', now.toIso8601String());
    }
    if (!mounted) return;
    setState(() {
      _cartonBusy = false;
      _cartonNote = r is ApiSuccess<PcCartonLookup> ? l.paiCartonAutoDone(r.data.found, r.data.estimated) : null;
    });
    await _readFacts();
  }

  /// The weights not known looked up (the knowledge, the catalogs, the
  /// web) and set on the lines; the knowledge keeps them for next time.
  Future<void> _findWeights() async {
    final l = AppLocalizations.of(context);
    final want = <int, PcPackLine>{
      for (final e in _lines)
        if (e.unitWeightG == null && ((e.productCode ?? '').isNotEmpty || (e.janCode ?? '').isNotEmpty)) e.lineId: e,
    };
    if (want.isEmpty) return pcToast(context, l.pkWeightsFound(0, 0));
    setState(() => _busy = true);
    final repo = ref.read(procurementRepositoryProvider);
    final found = <int, PcFoundJan>{};
    var todo = want.keys.toList();
    for (var round = 0; round < 20 && todo.isNotEmpty; round++) {
      final r = await repo.findJans([for (final id in todo) (id, want[id]!.productCode ?? want[id]!.janCode!, want[id]!.maker, null)]);
      if (r is! ApiSuccess) break;
      final (got, pending) = (r as ApiSuccess<(Map<int, PcFoundJan>, List<int>)>).data;
      found.addAll({
        for (final e in got.entries)
          if (!pending.contains(e.key)) e.key: e.value
      });
      if (pending.length >= todo.length) break;
      todo = pending;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _lines = [
        for (final e in _lines)
          found[e.lineId]?.weightG != null && e.unitWeightG == null
              ? e.copyWith(unitWeightG: found[e.lineId]!.weightG, weightSource: found[e.lineId]!.sources['weight'])
              : e,
      ];
    });
    pcToast(context, l.pkWeightsFound(found.values.where((f) => f.weightG != null).length, want.length));
  }

  /// The products (not lines) without a Description.
  int get _noEnglish => {for (final e in _lines) if ((e.nameEn ?? '').trim().isEmpty) e.lineId}.length;

  /// Before a paper is made or the goods go: a Description for every line
  /// that has none, asked of the AI — so none goes out without it unseen.
  Future<void> _ensureEnglish() async {
    final n = _noEnglish;
    final rights = ref.read(pcRightsProvider);
    if (n == 0 || !(rights.edit || rights.ship)) return;
    pcToast(context, AppLocalizations.of(context).dscFilling('$n'));
    await _fillEnglish();
  }

  /// English general names for the lines without one (the AI), kept on
  /// the lines (and so on every packing list and invoice after).
  Future<void> _fillEnglish() async {
    final l = AppLocalizations.of(context);
    final want = <int, PcPackLine>{
      for (final e in _lines)
        if ((e.nameEn ?? '').isEmpty) e.lineId: e,
    };
    if (want.isEmpty) return pcToast(context, l.pcEnglishFilled(0));
    setState(() => _busy = true);
    final repo = ref.read(procurementRepositoryProvider);
    final ids = want.keys.toList();
    final names = await pcRun(
        context,
        repo.englishNames([
          for (final id in ids) [want[id]!.maker, want[id]!.label].whereType<String>().join(' ')
        ]));
    var n = 0;
    if (names != null && mounted) {
      final set = {
        for (var i = 0; i < ids.length; i++)
          if (names[i] != null) ids[i]: names[i]
      };
      if (set.isNotEmpty && await pcRun(context, repo.setNamesEn(set)) != null) {
        n = set.length;
        _lines = [
          for (final e in _lines) set.containsKey(e.lineId) ? e.copyWith(nameEn: set[e.lineId]) : e,
        ];
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    pcToast(context, l.pcEnglishFilled(n));
  }

  PcShipment _current() => PcShipment(
        id: widget.id ?? 0,
        shipNo: _loaded?.shipNo ?? '—',
        status: _loaded?.status ?? 'planned',
        warehouseId: _warehouseId,
        warehouseName: (ref.read(warehousesProvider).valueOrNull ?? const <Named>[]).where((w) => w.id == _warehouseId).firstOrNull?.name ??
            _loaded?.warehouseName,
        shippedOn: _day,
        destination: _dest.text.trim().isEmpty ? null : _dest.text.trim(),
        classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
        pallets: _weighed,
        lines: [..._lines]..sort((a, b) => a.pallet.compareTo(b.pallet)),
        totalQty: _lines.fold(0, (a, e) => a + e.qty),
        invoice: _terms,
        invoicePrices: _loaded?.invoicePrices ?? const {},
        withPallets: _withPallets,
      );

  /// The invoice's details asked for (filled from this shipment's own, then
  /// the defaults); kept with the shipment, and as the defaults when asked.
  /// Null when cancelled.
  Future<PcInvoiceTerms?> _editTerms() async {
    final got = await showDialog<(PcInvoiceTerms, bool)>(
      context: context,
      builder: (_) => _InvoiceTermsDialog(initial: _terms.over(_defaults)),
    );
    if (got == null || !mounted) return null;
    final (t, asDefaults) = got;
    setState(() => _terms = t);
    final repo = ref.read(procurementRepositoryProvider);
    if (asDefaults) {
      final saved = await pcRun(context, repo.saveInvoiceDefaults(t));
      if (saved == true) _defaults = t;
    }
    if (_editable && widget.id != null && _lines.isNotEmpty && mounted) await _save();
    return t;
  }

  /// 自作のPL: packing lists made by hand (Excel or CSV) read in — their
  /// rows put on the stock (by JAN or 品番, the oldest order first), on
  /// the pallets their パレット column says (else pallet 1), in place of
  /// what was packed. Several files at once: one shipment of them all (the
  /// pallets numbered on after each other), or a shipment to each file
  /// (an order put out in several shipments: a big product needs pallets
  /// of its own). Each file is kept as its shipment's packing list, and the
  /// cartons (入数, size, weight) learnt for the packing AI. What a file
  /// names that is not in the stock, or more than is left, is said.
  Future<void> _importOwnPl() async {
    final l = AppLocalizations.of(context);
    final files = await pcPickFiles();
    if (files.isEmpty || !mounted) return;
    final read = <((String, Uint8List), PcOwnPl)>[];
    final unread = <String>[];
    for (final f in files) {
      final pl = pcOwnPlOfFile(f.$1, f.$2);
      if (pl == null || pl.rows.isEmpty) {
        unread.add(f.$1);
      } else {
        read.add((f, pl));
      }
    }
    if (read.isEmpty) return pcToast(context, l.oplNoColumns);
    var split = false;
    if (read.length > 1) {
      final m = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          key: const ValueKey('own-pl-how'),
          title: Text(l.oplHowTitle('${read.length}')),
          content: Text(l.oplHowBody),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(l.pcCancel)),
            OutlinedButton(key: const ValueKey('own-pl-merge'), onPressed: () => Navigator.of(c).pop(false), child: Text(l.oplMerge)),
            FilledButton(key: const ValueKey('own-pl-split'), onPressed: () => Navigator.of(c).pop(true), child: Text(l.oplSplit)),
          ],
        ),
      );
      if (m == null || !mounted) return;
      split = m;
    }
    if (_lines.isNotEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.oplReplaceTitle),
          content: Text(l.oplReplaceBody(fmtQty(_lines.fold<int>(0, (a, e) => a + e.qty)))),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.pcCancel)),
            FilledButton(key: const ValueKey('own-pl-replace'), onPressed: () => Navigator.of(c).pop(true), child: Text(l.oplReplace)),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    if (_ai != null) _undoAi(silent: true);
    final groups = pcStockGroups(_shownStock);
    final products = [for (final g in groups) (code: g.first.line.productCode, jan: g.first.line.janCode)];
    final left = [
      for (final g in groups) [for (final s in g) (id: s.line.id!, left: s.free)]
    ];
    final byId = {
      for (final g in groups)
        for (final s in g) s.line.id!: s
    };
    final used = <int, int>{};
    final done = <PcOwnPlDone>[];
    setState(() {
      _lines = [];
      _pallets = [_newPallet(1)];
      _pallet = 1;
    });
    // This shipment: every file (one after another), or the first.
    var base = 0;
    for (final (f, pl) in split ? read.take(1) : read) {
      final p = pcOwnPlPlan(pl, products, left, palletBase: base, used: used);
      final nos = {...p.pallets, if (p.pallets.isEmpty) base + 1};
      setState(() {
        for (final no in nos) {
          if (!_pallets.any((x) => x.no == no)) _pallets = [..._pallets, _newPallet(no)];
        }
        _pallets.sort((a, b) => a.no.compareTo(b.no));
      });
      for (final t in p.takes) {
        _add(byId[t.id]!, t.qty, pallet: t.pallet);
      }
      base = _pallets.last.no;
      done.add((name: f.$1, pl: pl, plan: p, id: null));
    }
    setState(() {
      _pallet = _pallets.first.no;
      _ownPls = [for (final (f, _) in split ? read.take(1) : read) f];
    });
    final repo = ref.read(procurementRepositoryProvider);
    var id = widget.id ?? _loaded?.id;
    final others = <PcOwnPlDone>[];
    if (split) {
      // This one saved first, so the others take only what is left.
      id = _editable ? await _save() : id;
      if (id == null || !mounted) return;
      done[0] = (name: done[0].name, pl: done[0].pl, plan: done[0].plan, id: id);
      for (final (f, pl) in read.skip(1)) {
        final p = pcOwnPlPlan(pl, products, left, used: used);
        int? made;
        if (p.takes.isNotEmpty) {
          final r = await repo.saveShipment({
            'warehouse_id': byId[p.takes.first.id]!.warehouseId ?? _warehouseId,
            'shipped_on': _payload()['shipped_on'],
            'destination': _dest.text.trim().isEmpty ? null : _dest.text.trim(),
            'class_code': _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
            'note': l.oplNoteFile(f.$1),
            'pallets': [
              for (final no in p.pallets.toList()..sort()) _newPallet(no).toJson()
            ],
            'lines': [for (final t in p.takes) _packLineOf(byId[t.id]!, t.qty, t.pallet).toJson()],
          });
          made = r.when(success: (v) => v, failure: (_) => null);
          if (made != null) await repo.addDoc(PcDocOwner.shipment(made), 'packing_list', f.$1, f.$2);
        }
        others.add((name: f.$1, pl: pl, plan: p, id: made));
      }
      _refreshLists();
      await _loadStock();
    }
    final learn = <String, Map<String, dynamic>>{};
    for (final d in [...done, ...others]) {
      for (final e in d.plan.learn.entries) {
        learn.putIfAbsent(e.key, () => e.value);
      }
    }
    if (learn.isNotEmpty) {
      await repo.cartonLearn(learn.values.toList());
      // The same by supplier: each carton with whose goods were in it.
      for (final d in [...done, ...others]) {
        final seen = pcOwnPlSeen(d.plan, (id) => {'supplier_id': byId[id]?.supplierId, 'supplier': byId[id]?.supplierName});
        if (seen.isNotEmpty) await repo.cartonRecord(d.name, seen);
      }
      if (mounted) await _readFacts();
    }
    // What the files call their goods, for the Descriptions after (0309).
    final names = pcOwnPlLearn([for (final d in [...done, ...others]) d.pl]).names;
    if (names.isNotEmpty) await ref.read(goodsRepositoryProvider).learn(names);
    if (!split && id != null && _editable) await _keepOwnPl(id);
    if (!mounted) return;
    if (read.length == 1 && unread.isEmpty) {
      final d = done.single;
      await showDialog<void>(
        context: context,
        builder: (c) => _OwnPlResult(
          pl: d.pl,
          took: d.plan.took,
          missing: d.plan.missing,
          many: d.plan.many,
          short: d.plan.short,
          learnt: learn.length,
          kept: id != null,
        ),
      );
      return;
    }
    final go = await showDialog<int>(
      context: context,
      builder: (c) => _OwnPlFiles(
        files: [...done, ...others],
        split: split,
        unread: unread,
        learnt: learn.length,
        kept: id != null,
      ),
    );
    if (!mounted) return;
    if (go != null) {
      context.go(AppRoutes.shipment(go));
    } else if (split && widget.id == null && id != null) {
      context.go(AppRoutes.shipment(id));
    }
  }

  /// The 自作のPL kept with the shipment as its packing lists.
  Future<void> _keepOwnPl(int id) async {
    final fs = _ownPls;
    if (fs.isEmpty) return;
    _ownPls = const [];
    final repo = ref.read(procurementRepositoryProvider);
    for (final f in fs) {
      await repo.addDoc(PcDocOwner.shipment(id), 'packing_list', f.$1, f.$2);
    }
    final s = await repo.shipment(id);
    if (!mounted) return;
    s.when(success: (x) => setState(() => _loaded = x), failure: (_) {});
  }

  /// A paper from customs or the forwarder (輸出許可通知書, B/L・AWB) kept
  /// with the shipment as its own document (0267), for the order's
  /// documents for export and tax.
  Future<void> _uploadPaper(String kind) async {
    final id = widget.id ?? _loaded?.id;
    if (id == null) return;
    final r = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: pcFileExtensions);
    final f = r?.files.firstOrNull;
    if (f?.bytes == null || !mounted) return;
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final v = await pcRun(context, repo.addDoc(PcDocOwner.shipment(id), kind, f!.name, f.bytes!));
    if (v == null || !mounted) return;
    pcToast(context, l.pcDocKept(pcDocLabel(l, kind), v.version));
    final s = await repo.shipment(id);
    if (!mounted) return;
    s.when(success: (x) => setState(() => _loaded = x), failure: (_) {});
    _refreshLists();
  }

  /// The export's papers in one ZIP, with each line traced to its order and
  /// its supplier's bill: one export holds the goods of several orders.
  Future<void> _exportSet() async {
    final id = _loaded?.id;
    if (id == null) return;
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    setState(() => _busy = true);
    pcToast(context, l.tbMaking);
    try {
      final s = await pcRun(context, repo.shipment(id));
      if (s == null || !mounted) return;
      final orders = <PcOrder>[];
      for (final (oid, _) in s.orders) {
        final o = await pcRun(context, repo.order(oid));
        // Half a trace would look like a whole one: none is made.
        if (o == null || !mounted) return;
        orders.add(o);
      }
      final (zip, files, missing) = await pcExportZip(l, s, orders, (path) async => switch (await repo.fileBytes(path)) {
            ApiSuccess(:final data) => data,
            _ => null,
          });
      await saveBytes('${s.shipNo}_${l.etButton}.zip', zip);
      if (mounted) pcToast(context, missing == 0 ? l.tbDone(files) : l.tbDoneMissing(files, missing));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// インボイス単価 set by hand, one by one or in bulk (0313): what is not
  /// set stays what it was bought at.
  Future<void> _editPrices() async {
    final l = AppLocalizations.of(context);
    final id = widget.id ?? _loaded?.id;
    if (id == null) return;
    // The products as they are packed now, kept first: prices are kept with
    // the shipment's own products.
    if (_editable && ref.read(pcRightsProvider).ship && await _save() == null) return;
    if (!mounted) return;
    final repo = ref.read(procurementRepositoryProvider);
    // As it is kept: with the columns of its papers, the 定価 among them.
    setState(() => _busy = true);
    final now = await pcRun(context, repo.shipment(id));
    // What has none there: from the prices kept. Not found: left so.
    final lists = <int, ListPrice>{};
    final want = <int, PcPackLine>{
      for (final x in now?.lines ?? const <PcPackLine>[])
        if (listPriceOf(x) == null && (x.janCode ?? x.productCode ?? '').isNotEmpty) x.lineId: x,
    }.values.take(60).toList();
    for (var i = 0; i < want.length; i += 6) {
      await Future.wait([
        for (final x in want.skip(i).take(6))
          repo.findPrices(x.janCode ?? x.productCode!).then((r) {
            final p = r is ApiSuccess<List<PcSupplierPrice>> ? listPriceIn(x, r.data) : null;
            if (p != null) lists[x.lineId] = p;
          }),
      ]);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (now == null) return;
    final prices = await showDialog<Map<int, double?>>(context: context, builder: (_) => InvoicePricesDialog(shipment: now, lists: lists));
    if (prices == null || prices.isEmpty || !mounted) return;
    if (await pcRun(context, repo.setInvoicePrices(id, prices)) == null || !mounted) return;
    final s = await pcRun(context, repo.shipment(id));
    if (!mounted) return;
    if (s != null) setState(() => _loaded = s);
    _refreshLists();
    pcToast(context, (_loaded?.docs ?? const <PcDoc>[]).any((d) => d.kind == 'invoice') ? l.inpRemake : l.pcSavedToast);
  }

  Future<void> _makeInvoice() async {
    final l = AppLocalizations.of(context);
    final t = await _editTerms();
    if (t == null || !mounted) return;
    await _ensureEnglish();
    if (!mounted) return;
    final terms = t.over(_defaults);
    await _keep('invoice', shipDocName(l, _current(), terms, 'INV'), buildShipmentInvoiceXlsx(l, _current(), _house(), terms: terms, inks: _inks));
  }

  /// 社内確認 of the PL and the INV: what to put right before they go, and
  /// all their lines with what is ours — kept, never sent.
  Future<void> _makeCheck() async {
    final l = AppLocalizations.of(context);
    final terms = _terms.over(_defaults);
    await _keep('comparison', '${l.lgInternalMark}${shipDocName(l, _current(), terms, 'PL・INV')}',
        buildShipmentCheckXlsx(l, _current(), _house(), terms: terms, inks: _inks),
        title: l.shcTitle);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return ErrorStateView(
          message: _error!,
          onRetry: () => setState(() {
                _error = null;
                _loading = true;
                _load();
              }));
    }
    final rights = ref.watch(pcRightsProvider);
    final can = rights.ship && _editable;
    if (_stackTab != null && _stackSent != null) WidgetsBinding.instance.addPostFrameCallback((_) => _tellStack());
    final warehouses = ref.watch(warehousesProvider).valueOrNull ?? const <Named>[];
    final total = _lines.fold<int>(0, (a, e) => a + e.qty);
    final now = _current();
    final house = can ? _house() : null;
    final places = _lines.isEmpty ? const <CartonPlace>[] : _places();
    final byBox = _byBox && places.isNotEmpty;
    final boxesChosen = byBox && can ? places.where((c) => _pickedBoxes.contains(c.key)).fold(0, (a, c) => a + c.box.count) : 0;
    final loads = can ? [for (final p in _pallets) if (_lines.any((e) => e.pallet == p.no)) _loadOf(p, places)] : const <PcPalletLoad>[];
    final left = can ? pcPackingLeft(_shownStock, _packed) : const <(PcStockLine, int)>[];
    final red = Theme.of(context).colorScheme.error, amber = Colors.amber.shade800;
    final shipHeader = Wrap(spacing: 12, runSpacing: 12, children: [
            SizedBox(
              width: 240,
              child: DropdownButtonFormField<int>(
                key: ValueKey('shipment-warehouse-$_warehouseId-${warehouses.length}'),
                initialValue: warehouses.any((w) => w.id == _warehouseId) ? _warehouseId : null,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.pcWarehouse, border: const OutlineInputBorder()),
                items: [for (final w in warehouses) DropdownMenuItem(value: w.id, child: Text(w.name))],
                onChanged: can
                    ? (v) {
                        setState(() => _warehouseId = v);
                        _loadStock();
                      }
                    : null,
              ),
            ),
            SizedBox(
              width: 160,
              child: TextField(
                key: const ValueKey('shipment-class'),
                controller: _cls,
                enabled: can,
                decoration: InputDecoration(labelText: l.pcClassCode, border: const OutlineInputBorder()),
                onSubmitted: (_) => _loadStock(),
              ),
            ),
            SizedBox(
              width: 180,
              child: InputDecorator(
                decoration: InputDecoration(labelText: l.pcShipDate, border: const OutlineInputBorder()),
                child: InkWell(
                  onTap: can
                      ? () async {
                          final d = await pickDay(context, _day);
                          if (d != null) setState(() => _day = d);
                        }
                      : null,
                  child: Text(fmtDay(_day)),
                ),
              ),
            ),
            SizedBox(
              width: 300,
              child: TextField(
                key: const ValueKey('shipment-dest'),
                controller: _dest,
                enabled: can,
                decoration: InputDecoration(labelText: l.pcDestination, border: const OutlineInputBorder()),
              ),
            ),
            SizedBox(
              width: 360,
              child: TextField(
                controller: _note,
                enabled: can,
                decoration: InputDecoration(labelText: l.pcNote, border: const OutlineInputBorder()),
              ),
            ),
          ]);
    final why = can && _lines.isNotEmpty && (_whyOpen.isNotEmpty || _panel == 'ai') ? _reasons(places) : const <int, List<PalletWhy>>{};
    Widget? aiFold;
    if (can) {
      final sums = <int, ({Set<int> ids, int qty})>{};
      for (final e in _lines) {
        final x = sums[e.pallet] ?? (ids: <int>{}, qty: 0);
        sums[e.pallet] = (ids: {...x.ids, e.lineId}, qty: x.qty + e.qty);
      }
      final panel = PcPackingAiPanel(
        products: left.length,
        qty: left.fold(0, (a, x) => a + x.$2),
        busy: _aiBusy,
        proposal: _ai,
        pallets: [
          for (final p in now.pallets)
            if (sums[p.no] != null)
              (
                no: p.no,
                products: sums[p.no]!.ids.length,
                qty: sums[p.no]!.qty,
                size: p.size,
                kg: p.weightKg,
                cartons: _editable ? _loadOf(p, places).cartons : null,
                heightCm: _editable ? _loadOf(p, places).heightCm : null,
                why: why[p.no] ?? const [],
              ),
        ],
        disabled: _busy,
        run: _aiRun,
        onCancel: _cancelAi,
        onLog: () => context.go('${AppRoutes.packingAi}?tab=runs'),
        onPropose: () => _propose(),
        onUndo: _undoAi,
        onAgain: () => _propose(),
        onSettings: rights.edit ? _palletSettings : null,
        cartonNote: _cartonNote,
        cartonBusy: _cartonBusy,
        onCartons: () async {
          await pcCartonDialog(context, ref.read(procurementRepositoryProvider), [
          // A product of two suppliers: a row for each (0319).
          for (final g in pcStockGroups(_shownStock))
            if ((g.first.line.productCode ?? '').trim().isNotEmpty)
              for (final (id, name) in {for (final s in g) (s.supplierId, s.supplierName)})
                (
                  code: g.first.line.productCode!.trim(),
                  name: g.first.line.label,
                  weightG: g.first.line.unitWeightG,
                  maker: g.first.line.maker,
                  supplierId: id,
                  supplier: name,
                ),
          ]);
          await _readFacts();
        },
        onShowList: () => setState(() => _panel = null),
        onExcel: () => _checkPacking(),
        onOffice: rights.edit ? () => _checkPacking(office: true) : null,
      );
      // Sorted already: asking about it comes first; the goods still to be
      // sorted, when there are any.
      aiFold = _lines.isEmpty || _aiBusy
          ? panel
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              PackingAgentBox(
                talk: _talk,
                made: _ai == null ? _made?.rationale : null,
                onAsk: _askAgent,
                onTake: _takeOffer,
                onLeave: () => setState(() => _talk.offer = null),
                onLearn: _learnLesson,
                fresh: _talk.offer == null || listEquals(_talk.offer!.was, _lines),
                disabled: _busy,
              ),
              const SizedBox(height: 12),
              panel,
            ]);
    }
    // The steps from packing to shipped, those done ticked.
    final docs = _loaded?.docs ?? const <PcDoc>[];
    final steps = [
      (l.shipStepPack, _lines.isNotEmpty),
      (l.shipStepEnglish, _lines.isNotEmpty && _lines.every((e) => (e.nameEn ?? '').isNotEmpty)),
      (l.pcPackingList, docs.any((d) => d.kind == 'packing_list')),
      (l.pcDocInvoice, docs.any((d) => d.kind == 'invoice')),
      (l.pcShipNow, _loaded?.status == 'shipped'),
    ];
    final permits = rights.edit && _loaded != null ? shipmentPermitChecks(l, _loaded!) : const <(bool, String)>[];
    final noPermit = rights.edit && _loaded?.status == 'shipped' && !docs.any((d) => d.kind == 'other:export_permit');
    final guessed = loads.any((x) => x.byCarton + x.typical > 0) || (house != null && !house.sized);
    final headerSays = [warehouses.where((w) => w.id == _warehouseId).firstOrNull?.name, fmtDay(_day), _dest.text.trim()]
        .whereType<String>()
        .where((x) => x.isNotEmpty)
        .join(' · ');
    final status = _loaded?.status ?? 'planned';
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final save = _busy
        ? null
        : () async {
            final id = await _save();
            if (id != null && context.mounted) {
              pcToast(context, l.pcSavedToast);
              if (widget.id == null) context.go(AppRoutes.shipment(id));
            }
          };
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go(AppRoutes.shipments)),
        title: Row(children: [
          Flexible(child: Text(_loaded?.shipNo ?? l.pcNewShipment, overflow: TextOverflow.ellipsis)),
          // On a phone, said on the line under the bar.
          if (!narrow) ...[
            const SizedBox(width: 8),
            StatusPill(tone: shipmentTone(status), label: shipmentStatusLabel(l, status), dense: true),
          ],
        ]),
        actions: [
          if (can) ...[
            // On a phone, its icon alone.
            if (narrow)
              IconButton.outlined(key: const ValueKey('shipment-save'), tooltip: l.pcSavePlan, onPressed: save, icon: const Icon(Icons.save_outlined))
            else
              OutlinedButton(key: const ValueKey('shipment-save'), onPressed: save, child: Text(l.pcSavePlan)),
            const SizedBox(width: 8),
            FilledButton.icon(
              key: const ValueKey('shipment-ship'),
              onPressed: _busy || _lines.isEmpty ? null : _ship,
              icon: const Icon(Icons.local_shipping),
              label: Text(l.pcShipNow),
            ),
            if (_loaded != null)
              MenuButton(key: const ValueKey('shipment-app-more'), tooltip: l.mnMore, actions: [
                MenuAction(l.pcCancelShipment, () async {
                  final ok = await pcRun(context, ref.read(procurementRepositoryProvider).cancelShipment(_loaded!.id));
                  if (ok != null && context.mounted) {
                    _refreshLists();
                    context.go(AppRoutes.shipments);
                  }
                }, icon: Icons.block, key: const ValueKey('shipment-cancel'), color: Theme.of(context).colorScheme.error),
              ]),
          ],
          const SizedBox(width: 12),
        ],
      ),
      // Where the chosen products go: at the foot, seen wherever the list is.
      bottomNavigationBar: !can || (byBox ? boxesChosen == 0 : _pickedLines.isEmpty)
          ? null
          : Material(
              key: const ValueKey('move-bar'),
              elevation: 8,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(byBox ? l.cpPicked('$boxesChosen') : l.mvPicked('${_pickedLines.length}'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  MenuButton(key: const ValueKey('move-to'), label: byBox ? l.cpMove : l.mvMove, icon: Icons.move_down, filled: true, actions: [
                    for (final p in _pallets)
                      MenuAction(l.pcPalletNo(p.no), () => byBox ? _moveBoxes(p.no) : _movePicked(p.no), icon: Icons.view_module_outlined, key: ValueKey('move-to-${p.no}')),
                    MenuAction(l.mvNew, () => byBox ? _moveBoxes(null) : _movePicked(null), icon: Icons.add, key: const ValueKey('move-to-new')),
                  ]),
                  TextButton(key: const ValueKey('move-clear'), onPressed: () => setState(() {
                            _picked.clear();
                            _pickedBoxes.clear();
                          }), child: Text(l.mvClear)),
                ]),
              ),
            ),
      body: TableFirst(
        title: '${narrow ? '${shipmentStatusLabel(l, status)} · ' : ''}${l.pcPackingList} · ${l.pcPalletCountN(_pallets.length)} · ${l.pcColQty} ${fmtQty(total)}',
        trailing: _ShipActions(
          lines: _lines,
          current: now,
          shipment: _loaded,
          busy: _busy,
          canEdit: rights.edit,
          onEnglish: _fillEnglish,
          onPackingXlsx: () async {
            await _ensureEnglish();
            if (!mounted) return;
            await _keep('packing_list', shipDocName(l, _current(), _terms.over(_defaults), 'PL'),
                buildPackingListXlsx(l, _current(), _house(), terms: _terms.over(_defaults), inks: _inks));
          },
          onPackingOffice: can || rights.edit ? _openPackingInOffice : null,
          onPackingPdf: () async {
            await _ensureEnglish();
            if (!mounted) return;
            final pdf = await buildPackingListPdf(_current(), _house(), terms: _terms.over(_defaults), inks: _inks);
            if (mounted) await _keep('packing_list', shipDocName(l, _current(), _terms.over(_defaults), 'PL', ext: 'pdf'), pdf);
          },
          onInvoice: _makeInvoice,
          onPrices: _editPrices,
          onCheck: _makeCheck,
          onExportSet: _exportSet,
          onOwnPl: can && !_busy && !_aiBusy ? _importOwnPl : null,
          noInk: _noInk,
          onInks: rights.edit && _lines.any((e) => _inks[(e.productCode ?? '').trim()]?.applies ?? false) ? _editInks : null,
          onAddPallet: can
              ? () => setState(() {
                    final no = (_pallets.map((p) => p.no).fold(0, (a, b) => a > b ? a : b)) + 1;
                    _pallets = [..._pallets, _newPallet(no)];
                    _pallet = no;
                  })
              : null,
          onPropose: can && !_aiBusy && !_busy ? () => _propose() : null,
        ),
        // What is paid for (0318), seen without opening anything.
        note: _lines.isEmpty
            ? Text(l.plNeedLines, key: const ValueKey('ship-steps-empty'), style: Theme.of(context).textTheme.bodySmall)
            : _FreightTotal(
                shipment: now,
                house: house,
                loads: loads,
                withPallets: _withPallets,
                onWithPallets: can ? (v) => setState(() => _withPallets = v) : null,
                set: can ? _palletSet : null,
                onSettings: _palletSettings,
              ),
        share: _lines.isEmpty ? 0.75 : 0.42,
        open: _panel,
        onOpen: (v) => setState(() => _panel = v),
        items: [
          if (can)
            FoldItem('stock', left.isEmpty ? l.sfStockNone : l.sfStock('${left.length}'), Icons.inventory_2_outlined, _StockSection(
              stock: _stock,
              excluded: _excluded,
              period: _period,
              onPeriod: (p) => setState(() => _period = p),
              onOrder: (id) => setState(() => _excluded.contains(id) ? _excluded.remove(id) : _excluded.add(id)),
              packed: _packed,
              pallet: _pallet,
              query: _stockQ,
              onAdd: _addFifo,
              onReload: _loadStock,
              onQuery: () => setState(() {}),
              onPick: _pickByCode,
              onPallets: (g) {
                final ids = {for (final x in g) x.line.id};
                final by = <int, int>{};
                for (final e in _lines) {
                  if (ids.contains(e.lineId)) by[e.pallet] = (by[e.pallet] ?? 0) + e.qty;
                }
                return [for (final k in by.keys.toList()..sort()) (k, by[k]!)];
              },
            ), fills: true),
          if (aiFold != null)
            FoldItem('ai', _aiBusy ? l.sfAiBusy : l.sfAi, Icons.auto_awesome, aiFold,
                color: _aiBusy ? Theme.of(context).colorScheme.primary : null),
          FoldItem('header', '${l.pcShipmentHeader}: $headerSays', Icons.local_shipping_outlined, shipHeader),
          if (_lines.isNotEmpty)
            FoldItem(
                'weight',
                now.unweighed > 0 ? l.sfWeightN('${now.unweighed}') : l.sfWeight,
                Icons.scale_outlined,
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _Weights(current: now, busy: _busy, onFind: _findWeights),
                  _FreightNotes(loads: loads, house: house),
                ]),
                color: now.unweighed > 0 ? red : (guessed ? amber : null)),
          if (_loaded != null)
            FoldItem(
                'papers',
                noPermit ? l.sfPapersNoPermit : l.sfPapers('${docs.length}'),
                Icons.folder_open,
                _ShipPapers(
                  shipment: _loaded!,
                  canEdit: rights.edit,
                  busy: _busy,
                  permits: permits,
                  noPermit: noPermit,
                  onUpload: _uploadPaper,
                  onChanged: () async {
                    final r = await ref.read(procurementRepositoryProvider).shipment(_loaded!.id);
                    if (mounted) r.when(success: (s) => setState(() => _loaded = s), failure: (_) {});
                  },
                ),
                color: noPermit || permits.any((x) => x.$1) ? red : (permits.isNotEmpty ? amber : null)),
          FoldItem(
              'steps',
              l.sfSteps('${steps.where((x) => x.$2).length}', '${steps.length}'),
              Icons.checklist,
              Column(key: const ValueKey('ship-steps'), crossAxisAlignment: CrossAxisAlignment.start, children: [
                PcStepChips(steps: steps),
                if (_loaded == null && _lines.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(l.shipSaveFirst, style: Theme.of(context).textTheme.bodySmall),
                ],
              ])),
        ],
        table: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_lines.isNotEmpty)
              CartonBar(
                byBox: byBox,
                places: places,
                onView: (v) => setState(() {
                  _byBox = v;
                  _picked.clear();
                  _pickedBoxes.clear();
                }),
                onNos: can ? (nos) => setState(() => _pickedBoxes.addAll([for (final c in places) if (nos.contains(c.box.no)) c.key])) : null,
                onAlign: can ? () => _putBoxes(places, {for (final c in places) if (c.split) c: c.pallet}) : null,
                on3d: () => _openStack(null),
                onSheet: () => saveBytes('${now.shipNo == '—' ? l.pcNewShipment : now.shipNo}_${l.cpSheetName}.xlsx', buildCartonPalletXlsx(l, now, places, why: can ? {for (final e in _reasons(places).entries) e.key: [for (final w in e.value) palletWhyText(l, w)]} : const {})),
              ),
            for (final p in now.pallets)
              _PalletCard(
                key: ValueKey('pallet-${p.no}'),
                boxes: byBox ? [for (final c in places) if (c.pallet == p.no) c] : null,
                pickedBoxes: _pickedBoxes,
                onPickBoxes: (keys, on) => setState(() => on ? _pickedBoxes.addAll(keys) : _pickedBoxes.removeAll(keys)),
                pallet: p,
                lines: _lines.where((e) => e.pallet == p.no).toList(),
                current: can && p.no == _pallet,
                editable: can,
                pallets: _pallets.map((e) => e.no).toList(),
                sizes: _palletSet.choices,
                load: can ? _loadOf(p, places) : null,
                why: _whyOpen.contains(p.no) ? why[p.no] : null,
                onWhy: can ? () => setState(() => _whyOpen.contains(p.no) ? _whyOpen.remove(p.no) : _whyOpen.add(p.no)) : null,
                lineLoad: (e) => pcLineLoad(e.qty, weightG: e.unitWeightG, carton: _cartonOf(e), set: _palletSet),
                cartonBy: (e) => _facts[(e.productCode ?? '').trim()]?.by ?? const [],
                onRegister: ref.watch(pcRightsProvider).edit ? _palletSettings : null,
                onSelect: () => setState(() => _pallet = p.no),
                onPallet: (f) => _setPallet(p.no, f),
                onSize: (v, picked) => _setPallet(p.no, (x) => x.withSize(v), say: picked),
                maxHeightCm: _palletSet.maxHeightCm,
                onTall: (cm) => _allowTall(p, cm),
                onRemovePallet: _pallets.length > 1 && !_lines.any((e) => e.pallet == p.no)
                    ? () => setState(() {
                          _pallets = _pallets.where((x) => x.no != p.no).toList();
                          if (_pallet == p.no) _pallet = _pallets.first.no;
                        })
                    : null,
                picked: {for (final (id, no) in _picked) if (no == p.no) id},
                onPick: (ids, on) => setState(() {
                  for (final id in ids) {
                    on ? _picked.add((id, p.no)) : _picked.remove((id, p.no));
                  }
                }),
                onLine: (old, nw) => setState(() {
                  _picked.remove((old.lineId, old.pallet));
                  final i = _lines.indexOf(old);
                  if (i < 0) return;
                  if (nw == null || nw.qty <= 0) {
                    _lines.removeAt(i);
                    return;
                  }
                  // Moved onto a pallet that already holds the line: one row.
                  final j = _lines.indexWhere((x) => x != old && x.lineId == nw.lineId && x.pallet == nw.pallet);
                  if (j >= 0) {
                    _lines[j] = _lines[j].copyWith(qty: _lines[j].qty + nw.qty);
                    _lines.removeAt(i);
                  } else {
                    _lines[i] = nw;
                  }
                }),
              ),
          ]),
        ),
      ),
    );
  }
}

class _StockSection extends StatelessWidget {
  const _StockSection({
    required this.stock,
    required this.excluded,
    required this.period,
    required this.onPeriod,
    required this.onOrder,
    required this.packed,
    required this.pallet,
    required this.query,
    required this.onAdd,
    required this.onReload,
    required this.onQuery,
    required this.onPick,
    this.onPallets,
  });

  /// The pallets a product went on, and how many on each (0288).
  final List<(int, int)> Function(List<PcStockLine>)? onPallets;

  final List<PcStockLine> stock;

  /// The orders left out, and choosing one in or out (0269).
  final Set<int> excluded;
  final ValueChanged<int> onOrder;

  /// The order period chosen (発注日), and choosing another (null: all).
  final DateTimeRange? period;
  final ValueChanged<DateTimeRange?> onPeriod;
  final int Function(int lineId) packed;
  final int pallet;
  final TextEditingController query;
  final void Function(List<PcStockLine>, int) onAdd;
  final VoidCallback onReload;
  final VoidCallback onQuery;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = query.text.trim().toLowerCase();
    // The orders the stock is from, oldest first, each with its wish date.
    final orders = <int, PcStockLine>{};
    for (final s in stock) {
      if (s.orderId != null && pcStockTaken(s, const {}, period)) orders.putIfAbsent(s.orderId!, () => s);
    }
    final groups = pcStockGroups([
      for (final s in stock)
        if (pcStockTaken(s, excluded, period)) s
    ]);
    final shown = [
      for (final g in groups)
        if (q.isEmpty ||
            g.any((s) => [s.orderNo, s.caseNo, s.line.label, s.line.janCode, s.line.productCode, s.line.maker, s.classCode, s.supplierName]
                .whereType<String>()
                .any((v) => v.toLowerCase().contains(q))))
          g,
    ];
    // The search stays, on one line with the period and the orders; only the
    // products under it scroll.
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
        child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(
            width: 260,
            child: TextField(
              key: const ValueKey('stock-search'),
              controller: query,
              onChanged: (_) => onQuery(),
              onSubmitted: onPick,
              decoration:
                  InputDecoration(isDense: true, prefixIcon: const Icon(Icons.qr_code_scanner, size: 18), hintText: l.pcPickByCodeHint),
            ),
          ),
          IconButton(tooltip: l.retry, onPressed: onReload, icon: const Icon(Icons.refresh)),
          if (stock.any((s) => s.orderId != null)) ...[
              ActionChip(
                key: const ValueKey('stock-period'),
                avatar: const Icon(Icons.date_range, size: 18),
                label: Text(period == null ? l.shipPeriodAll : '${l.shipPeriod}: ${fmtDay(period!.start)} – ${fmtDay(period!.end)}'),
                onPressed: () async {
                  final now = DateTime.now();
                  final r = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(now.year + 1, 12, 31),
                    initialDateRange: period,
                  );
                  onPeriod(r);
                },
              ),
              if (period != null)
                IconButton(
                  key: const ValueKey('stock-period-clear'),
                  tooltip: l.shipPeriodAll,
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => onPeriod(null),
                ),
              if (orders.length > 1)
                for (final s in orders.values)
                  FilterChip(
                    key: ValueKey('stock-order-${s.orderId}'),
                    selected: !excluded.contains(s.orderId),
                    onSelected: (_) => onOrder(s.orderId!),
                    label:
                        Text('${s.orderNo ?? s.caseNo}${s.orderWishDate == null ? '' : '（${l.shipOrderWish(fmtDay(s.orderWishDate))}）'}'),
                  ),
          ],
        ]),
      ),
        if (shown.isEmpty)
          Padding(padding: const EdgeInsets.all(16), child: Text(l.pcNoStock))
        else
          Flexible(
            // A tile paints on the Material nearest: this one, not the panel's.
            child: Material(
              type: MaterialType.transparency,
              child: ListView(shrinkWrap: true, children: [
              for (final g in shown)
                _StockRow(
                    g: g,
                    left: g.fold<int>(0, (a, s) => a + s.free - packed(s.line.id!)),
                    packed: packed,
                    pallet: pallet,
                    onAdd: onAdd,
                    on: onPallets?.call(g) ?? const []),
              ]),
            ),
          ),
    ]);
  }
}

/// Whether a stock line is shipped from: its order not left out, and its
/// order placed (発注日, else made) in [period] when one is chosen (0270).
bool pcStockTaken(PcStockLine s, Set<int> excluded, DateTimeRange? period) {
  if (excluded.contains(s.orderId)) return false;
  if (period == null) return true;
  final d = s.orderWishDate ?? s.orderAt;
  if (d == null) return false;
  final day = DateTime(d.year, d.month, d.day);
  return !day.isBefore(DateTime(period.start.year, period.start.month, period.start.day)) &&
      !day.isAfter(DateTime(period.end.year, period.end.month, period.end.day));
}

/// The stock of one product of one 識別コード, the oldest order first (0269):
/// what is put on the pallet is taken from it in that order.
List<List<PcStockLine>> pcStockGroups(List<PcStockLine> stock) {
  final by = <String, List<PcStockLine>>{};
  for (final s in stock) {
    final cls = (s.line.classCode ?? s.classCode ?? '').toUpperCase();
    final item = s.line.janCode ?? pcCodeKey(s.line.productCode) ?? 'line-${s.line.id}';
    by.putIfAbsent('$cls|$item', () => []).add(s);
  }
  final far = DateTime(9999);
  for (final g in by.values) {
    g.sort((a, b) => (a.orderAt ?? far).compareTo(b.orderAt ?? far));
  }
  return by.values.toList()..sort((a, b) => (a.first.orderAt ?? far).compareTo(b.first.orderAt ?? far));
}

class _StockRow extends StatefulWidget {
  const _StockRow(
      {required this.g, required this.left, required this.packed, required this.pallet, required this.onAdd, this.on = const []});

  /// The pallets it is on: (pallet, pieces).
  final List<(int, int)> on;

  final List<PcStockLine> g;
  final int left;
  final int Function(int lineId) packed;
  final int pallet;
  final void Function(List<PcStockLine>, int) onAdd;

  @override
  State<_StockRow> createState() => _StockRowState();
}

class _StockRowState extends State<_StockRow> {
  final _qty = TextEditingController();

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final g = widget.g;
    final s = g.first;
    final left = widget.left;
    return ListTile(
      key: ValueKey('stock-${s.line.id}'),
      dense: true,
      title: Text(s.line.label),
      subtitle: Text([
        [
          if (s.classCode != null) s.classCode!,
          if (s.line.productCode != null) s.line.productCode!,
          if (s.line.janCode != null) s.line.janCode!,
          if (s.supplierName != null) s.supplierName!,
        ].join(' · '),
        // Each order's part, oldest first: taken in this order.
        [for (final x in g) '${x.orderNo ?? x.caseNo} ${fmtQty(x.free - widget.packed(x.line.id!))}'].join(' → '),
      ].where((x) => x.isNotEmpty).join(' · ')),
      // On which pallets (0288): what the AI (or a person) put where.
      leading: widget.on.isEmpty
          ? null
          : Tooltip(
              message: [for (final (p, n) in widget.on) '${l.pcPalletNo(p)}: ${fmtQty(n)}'].join('\n'),
              child: Container(
                key: ValueKey('stock-pallets-${s.line.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(10)),
                child: Text(widget.on.map((e) => 'P${e.$1}').join('・'),
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onPrimaryContainer)),
              ),
            ),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(l.pcLeft(fmtQty(left))),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          child: TextField(
            key: ValueKey('stock-qty-${s.line.id}'),
            controller: _qty,
            textAlign: TextAlign.end,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(isDense: true, hintText: '$left'),
          ),
        ),
        IconButton(
          key: ValueKey('stock-add-${s.line.id}'),
          tooltip: l.pcAddToPallet(widget.pallet),
          onPressed: left <= 0
              ? null
              : () {
                  final n = int.tryParse(_qty.text) ?? left;
                  widget.onAdd(g, n.clamp(0, left));
                  _qty.clear();
                },
          icon: const Icon(Icons.add_box_outlined),
        ),
      ]),
    );
  }
}

class _PalletCard extends StatelessWidget {
  const _PalletCard({
    super.key,
    required this.pallet,
    required this.lines,
    required this.current,
    required this.editable,
    required this.pallets,
    required this.sizes,
    required this.load,
    required this.lineLoad,
    required this.cartonBy,
    this.onRegister,
    required this.onSelect,
    required this.onPallet,
    required this.onSize,
    required this.maxHeightCm,
    required this.onTall,
    required this.onRemovePallet,
    required this.onLine,
    required this.picked,
    required this.onPick,
    this.boxes,
    this.pickedBoxes = const {},
    this.onPickBoxes,
    this.why,
    this.onWhy,
  });

  /// Why the pallet is as it is, when that is open (0322).
  final List<PalletWhy>? why;
  final VoidCallback? onWhy;

  /// By carton: those standing on it (null: by product), and choosing them.
  final List<CartonPlace>? boxes;
  final Set<String> pickedBoxes;
  final void Function(Iterable<String> keys, bool on)? onPickBoxes;

  /// The lines (ids) chosen to be moved, and choosing some in or out.
  final Set<int> picked;
  final void Function(Iterable<int> ids, bool on) onPick;

  final PcPallet pallet;
  final List<PcPackLine> lines;
  final bool current;
  final bool editable;
  final List<int> pallets;

  /// The sizes to choose from (0317), and registering another.
  final List<PcPalletSize> sizes;
  final VoidCallback? onRegister;

  /// What is on it, reckoned as it stands (null: shipped), and each line's.
  final PcPalletLoad? load;
  final PcLineLoad Function(PcPackLine e) lineLoad;

  /// What each supplier sends the line's product in (0319).
  final List<PcSupplierCarton> Function(PcPackLine e) cartonBy;
  final VoidCallback onSelect;

  /// A change to the pallet, made to it as it is.
  final ValueChanged<PcPallet Function(PcPallet p)> onPallet;

  /// Another size, written in or picked from the list.
  final void Function(String? size, bool picked) onSize;

  /// How high it may be, and a height over that allowed (or no longer).
  final double maxHeightCm;
  final ValueChanged<int> onTall;
  final VoidCallback? onRemovePallet;
  final void Function(PcPackLine old, PcPackLine? nw) onLine;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final total = lines.fold<int>(0, (a, e) => a + e.qty);
    final x = load;
    final split = x == null
        ? l.pkGoodsCalc(_kg(lines.fold(0.0, (a, e) => a + (e.weightKg ?? 0))))
        : pallet.typed
            ? null
            : l.pzLoad('${x.cartons}', _g(x.loadKg), _g(x.baseKg));
    final off = x != null && pallet.typed && (x.kg - (pallet.weightKg ?? 0)).abs() > 0.05;
    final high = x != null && lines.isNotEmpty && x.baseKg > 0 && x.heightCm > maxHeightCm + 0.5;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: current ? t.colorScheme.primary : t.colorScheme.outlineVariant, width: current ? 2 : 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
          onTap: editable ? onSelect : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 8, 4),
            child: Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              if (editable && boxes != null && boxes!.isNotEmpty)
                Checkbox(
                  key: ValueKey('carton-all-${pallet.no}'),
                  tristate: true,
                  value: boxes!.every((c) => pickedBoxes.contains(c.key))
                      ? true
                      : (boxes!.any((c) => pickedBoxes.contains(c.key)) ? null : false),
                  onChanged: (_) => onPickBoxes!(boxes!.map((c) => c.key), !boxes!.every((c) => pickedBoxes.contains(c.key))),
                ),
              if (editable && boxes == null && lines.isNotEmpty)
                Tooltip(
                  message: l.mvAll,
                  child: Checkbox(
                    key: ValueKey('pick-all-${pallet.no}'),
                    tristate: true,
                    value: picked.isEmpty ? false : (lines.every((e) => picked.contains(e.lineId)) ? true : null),
                    onChanged: (_) => onPick(lines.map((e) => e.lineId), !lines.every((e) => picked.contains(e.lineId))),
                  ),
                ),
              Text(l.pcPalletNo(pallet.no), style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              if (current) StatusPill(tone: StatusTone.info, label: l.pcPalletCurrent, dense: true),
              Text([
                '${l.pcColQty} ${fmtQty(total)}',
                if (x != null && lines.isNotEmpty && x.baseKg > 0 && !high) l.pzHeight('${x.heightCm}'),
              ].join('・'), key: ValueKey('pallet-qty-${pallet.no}')),
              if (editable) ...[
                _PalletSizeField(
                  no: pallet.no,
                  size: pallet.size,
                  sizes: sizes,
                  heightCm: lines.isEmpty ? null : x?.heightCm,
                  onRegister: onRegister,
                  onSize: onSize,
                ),
                _PalletKgField(
                  no: pallet.no,
                  kg: pallet.weightKg,
                  typed: pallet.typed,
                  onKg: (v) => onPallet((p) => p.withKg(v, typed: true)),
                  onReckon: lines.isEmpty ? null : () => onPallet((p) => p.withKg(null, typed: false)),
                ),
                if (onRemovePallet != null)
                  IconButton(tooltip: l.pcRemovePallet, onPressed: onRemovePallet, icon: const Icon(Icons.delete_outline)),
              ] else ...[
                if (pallet.size != null) Text(pallet.size!),
                if (pallet.weightKg != null) Text('${pallet.weightKg} kg'),
              ],
              if (lines.isNotEmpty && (split != null || off))
                Text(off ? l.pzTyped(_g(x.kg)) : split!,
                    key: ValueKey('pallet-parts-${pallet.no}'),
                    style: t.textTheme.bodySmall?.copyWith(color: off ? Colors.amber.shade800 : null)),
              if (high)
                Text(pallet.tallOk ? l.pzHighOk('${x.heightCm}', '${maxHeightCm.round()}') : l.pzHigh('${x.heightCm}', '${maxHeightCm.round()}'),
                    key: ValueKey('pallet-height-${pallet.no}'),
                    style: t.textTheme.bodySmall
                        ?.copyWith(color: pallet.tallOk ? Colors.amber.shade800 : t.colorScheme.error, fontWeight: FontWeight.w700)),
              if (high)
                TextButton(
                  key: ValueKey('pallet-tall-${pallet.no}'),
                  onPressed: () => onTall(x.heightCm),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  child: Text(pallet.tallOk ? l.pzAllowOff : l.pzAllow),
                ),
              if (x != null && x.over.isNotEmpty)
                Text(l.pzOver(pcBoxNos(x.over)),
                    key: ValueKey('pallet-over-${pallet.no}'),
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.error, fontWeight: FontWeight.w700)),
              if (lines.isNotEmpty && onWhy != null)
                TextButton.icon(
                  key: ValueKey('pallet-why-${pallet.no}'),
                  onPressed: onWhy,
                  icon: Icon(why == null ? Icons.help_outline : Icons.expand_less, size: 16),
                  label: Text(l.agWhy),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                ),
            ]),
          ),
        ),
        if (why != null)
          Padding(
            key: ValueKey('pallet-why-list-${pallet.no}'),
            padding: const EdgeInsets.fromLTRB(16, 0, 12, 10),
            child: PalletWhyList(why: why!),
          ),
        if (boxes != null)
          CartonRows(places: boxes!, picked: pickedBoxes, onPick: editable ? onPickBoxes : null)
        else if (lines.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(editable ? l.pcPalletEmptyHint : '—', style: t.textTheme.bodySmall),
          ),
        if (boxes == null) for (final e in lines)
          ListTile(
            dense: true,
            selected: picked.contains(e.lineId),
            leading: editable
                ? Checkbox(
                    key: ValueKey('pick-${e.lineId}-${e.pallet}'),
                    value: picked.contains(e.lineId),
                    onChanged: (v) => onPick([e.lineId], v ?? false),
                  )
                : null,
            title: Text(e.label),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text([
                e.caseNo,
                if (e.classCode != null) e.classCode!,
                if (e.productCode != null) e.productCode!,
                if (e.janCode != null) e.janCode!,
                if (e.unitWeightG != null)
                  '${_g(e.unitWeightG!)}g × ${e.qty} = ${_kg(e.weightKg!)} kg'
                else if (lineLoad(e) case (:final cartons, :final kg, m3: _, from: PcLoadFrom.carton))
                  l.pzLineEst('$cartons', _kg1(kg))
                else
                  l.pkNoWeight,
              ].join(' · ')),
              // Only where its suppliers' cartons are not the same.
              if (cartonBy(e) case final by when pcCartonsDiffer(by))
                PcCartonByText(
                    key: ValueKey('pack-by-${e.lineId}-${e.pallet}'), by: by, supplierId: e.supplierId, supplier: e.supplierName),
            ]),
            trailing: editable
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    if (pallets.length > 1)
                      DropdownButton<int>(
                        value: e.pallet,
                        underline: const SizedBox(),
                        items: [for (final n in pallets) DropdownMenuItem(value: n, child: Text(l.pcPalletNo(n)))],
                        onChanged: (n) => onLine(e, e.copyWith(pallet: n)),
                      ),
                    SizedBox(
                      width: 72,
                      child: _PackQtyField(
                        key: ValueKey('pack-qty-${e.lineId}-${e.pallet}'),
                        qty: e.qty,
                        onQty: (n) => onLine(e, e.copyWith(qty: n)),
                      ),
                    ),
                    IconButton(tooltip: l.pcRemoveRow, onPressed: () => onLine(e, null), icon: const Icon(Icons.close, size: 18)),
                  ])
                : Text(fmtQty(e.qty), style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
      ]),
    );
  }
}

/// The shipment's total weight (0318), on one line: without the pallets and
/// their wrap or with them, as chosen; the other, and the volume, beside it.
class _FreightTotal extends StatelessWidget {
  const _FreightTotal(
      {required this.shipment, required this.loads, this.house, required this.withPallets, this.onWithPallets, this.set, this.onSettings});

  /// Which of the two is the total (0323), chosen here (while planned).
  final bool withPallets;
  final ValueChanged<bool>? onWithPallets;

  /// What a pallet is reckoned at, and where that is changed (null: shipped).
  final PcPalletSettings? set;
  final VoidCallback? onSettings;

  /// The goods in cartons, as the PL has them (null: shipped, as it was).
  final HousePl? house;

  final PcShipment shipment;

  /// Of the pallets with goods, as reckoned (none: shipped).
  final List<PcPalletLoad> loads;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    // As the PL says, unless a pallet was weighed by hand.
    final h = shipment.pallets.any((p) => p.typed) ? null : house;
    final m3 = house?.m3 ?? 0;
    final kg = h?.kg ?? shipment.freightKg;
    final gross = h == null ? shipment.palletsKg : h.kg + loads.fold<double>(0, (a, x) => a + x.baseKg);
    return Wrap(key: const ValueKey('freight-total'), spacing: 16, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text(withPallets ? l.frTitleWith : l.frTitle),
      Text('${(withPallets ? gross : kg).toStringAsFixed(1)} kg',
          key: const ValueKey('freight-kg'), style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
      if (house != null)
        Text(l.frCartons('${house!.counted ? '' : l.frAbout}${house!.allCartons}'),
            key: const ValueKey('freight-cartons'), style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      if (onWithPallets case final choose?)
        InkWell(
          key: const ValueKey('freight-with-pallets'),
          onTap: () => choose(!withPallets),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox.square(dimension: 24, child: Checkbox(value: withPallets, onChanged: (v) => choose(v ?? false))),
            const SizedBox(width: 4),
            Flexible(child: Text(l.frWith)),
          ]),
        ),
      Text(withPallets ? l.frNet(kg.toStringAsFixed(1)) : l.frGross(gross.toStringAsFixed(1)), style: t.textTheme.bodySmall),
      if (m3 > 0)
        Text(l.frVol(m3.toStringAsFixed(2), (m3 * 200).toStringAsFixed(0), (m3 * 1000).toStringAsFixed(0)), style: t.textTheme.bodySmall),
      if (set case final x?)
        InkWell(
          key: const ValueKey('freight-pallet-where'),
          onTap: onSettings,
          child: Text(l.frWhere(_g(x.palletKg), _g(x.wrapKg)), style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ),
    ]);
  }
}

/// What of the weight and the volume is only estimated.
class _FreightNotes extends StatelessWidget {
  const _FreightNotes({required this.loads, this.house});

  final HousePl? house;
  final List<PcPalletLoad> loads;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final byCarton = loads.fold<int>(0, (a, x) => a + x.byCarton), typical = loads.fold<int>(0, (a, x) => a + x.typical);
    final amber = Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.amber.shade800);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (byCarton > 0) Text(l.frGuess('$byCarton'), style: amber),
      if (typical > 0) Text(l.frUnknown('$typical'), style: amber),
      if (house != null && !house!.sized) Text(l.shcNoSize('${house!.noSize.length + house!.noPcs.length}'), style: amber),
    ]);
  }
}

String _kg1(double v) => _g((v * 10).roundToDouble() / 10);

/// The pieces of a line on a pallet: typed in, and as they are when cartons
/// were moved from elsewhere (the list of cartons, the 3D, the agent).
class _PackQtyField extends StatefulWidget {
  const _PackQtyField({super.key, required this.qty, required this.onQty});

  final int qty;
  final ValueChanged<int> onQty;

  @override
  State<_PackQtyField> createState() => _PackQtyFieldState();
}

class _PackQtyFieldState extends State<_PackQtyField> {
  late final _c = TextEditingController(text: '${widget.qty}');

  @override
  void didUpdateWidget(_PackQtyField old) {
    super.didUpdateWidget(old);
    // Emptied to type another: left as it is.
    if (old.qty != widget.qty && int.tryParse(_c.text) != widget.qty) _c.text = '${widget.qty}';
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: _c,
        textAlign: TextAlign.end,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(isDense: true),
        onFieldSubmitted: (v) => widget.onQty(int.tryParse(v) ?? widget.qty),
        onChanged: (v) {
          final n = int.tryParse(v);
          if (n != null && n > 0) widget.onQty(n);
        },
      );
}

/// A pallet's weight: reckoned as goods are put on it, or put in by hand
/// (then left as it is, with a way back to the reckoned one).
class _PalletKgField extends StatefulWidget {
  const _PalletKgField({required this.no, required this.kg, required this.typed, required this.onKg, this.onReckon});

  final int no;
  final double? kg;
  final bool typed;
  final ValueChanged<double?> onKg;
  final VoidCallback? onReckon;

  @override
  State<_PalletKgField> createState() => _PalletKgFieldState();
}

class _PalletKgFieldState extends State<_PalletKgField> {
  String get _shown => widget.kg == null ? '' : _g(widget.kg!);
  late final _c = TextEditingController(text: _shown);

  @override
  void didUpdateWidget(_PalletKgField old) {
    super.didUpdateWidget(old);
    if (!widget.typed && _c.text != _shown) _c.text = _shown;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      width: widget.typed && widget.onReckon != null ? 150 : 110,
      child: TextFormField(
        key: ValueKey('pallet-kg-${widget.no}'),
        controller: _c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        decoration: InputDecoration(
          isDense: true,
          labelText: l.pcColWeight,
          suffixIcon: widget.typed && widget.onReckon != null
              ? IconButton(
                  key: ValueKey('pallet-reckon-${widget.no}'),
                  tooltip: l.pzRecalc,
                  onPressed: widget.onReckon,
                  icon: const Icon(Icons.calculate_outlined, size: 20))
              : null,
        ),
        onChanged: (v) => widget.onKg(double.tryParse(v.trim())),
      ),
    );
  }
}

/// A pallet's size: the registered ones in a pull-down, or written in.
class _PalletSizeField extends StatefulWidget {
  const _PalletSizeField(
      {required this.no, required this.size, required this.sizes, required this.onSize, this.heightCm, this.onRegister});

  final int no;
  final String? size;
  final List<PcPalletSize> sizes;

  /// The height the AI reckoned, offered with the usual size.
  final int? heightCm;
  final void Function(String? size, bool picked) onSize;
  final VoidCallback? onRegister;

  @override
  State<_PalletSizeField> createState() => _PalletSizeFieldState();
}

class _PalletSizeFieldState extends State<_PalletSizeField> {
  late final _c = TextEditingController(text: widget.size ?? '');

  @override
  void didUpdateWidget(_PalletSizeField old) {
    super.didUpdateWidget(old);
    // Set from outside (another usual size): shown; not while typing.
    if ((widget.size ?? '') != _c.text.trim()) _c.text = widget.size ?? '';
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _pick(String? v) {
    _c.text = v ?? '';
    widget.onSize(v, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final h = widget.heightCm;
    return SizedBox(
      width: 230,
      child: TextFormField(
        key: ValueKey('pallet-size-${widget.no}'),
        controller: _c,
        decoration: InputDecoration(
          isDense: true,
          labelText: l.pcColPalletSize,
          suffixIcon: MenuButton(
            key: ValueKey('pallet-size-menu-${widget.no}'),
            icon: Icons.arrow_drop_down,
            tooltip: l.pzPick,
            actions: [
              for (final (i, s) in widget.sizes.indexed)
                MenuAction([s.label, if (s.name != null) s.name!].join('  '), () => _pick(s.label), key: ValueKey('pallet-size-${widget.no}-$i')),
              if (h != null && widget.sizes.isNotEmpty)
                MenuAction(l.pzWithHeight(widget.sizes.first.withHeight(h)), () => _pick(widget.sizes.first.withHeight(h)),
                    icon: Icons.height, key: ValueKey('pallet-size-${widget.no}-h')),
              MenuAction(l.pzNone, () => _pick(null), key: ValueKey('pallet-size-${widget.no}-none')),
              if (widget.onRegister != null)
                MenuAction(l.pzRegister, widget.onRegister, icon: Icons.tune, key: ValueKey('pallet-size-${widget.no}-set')),
            ],
          ),
        ),
        onChanged: (v) => widget.onSize(v.trim().isEmpty ? null : v.trim(), false),
      ),
    );
  }
}

/// The papers made from the packing list: a pull-down for each, what is
/// seldom done behind ⋮.
class _ShipActions extends StatelessWidget {
  const _ShipActions({
    required this.lines,
    required this.current,
    required this.shipment,
    required this.busy,
    required this.canEdit,
    required this.onEnglish,
    required this.onPackingXlsx,
    this.onPackingOffice,
    required this.onPackingPdf,
    required this.onInvoice,
    required this.onPrices,
    required this.onCheck,
    required this.onExportSet,
    this.onOwnPl,
    this.noInk = 0,
    this.onInks,
    this.onAddPallet,
    this.onPropose,
  });

  /// Another pallet, and the AI's packing asked again (null: not now).
  final VoidCallback? onAddPallet, onPropose;

  /// 自作のPL read in (null: not allowed now).
  final VoidCallback? onOwnPl;

  /// The pens whose ink is not known, and saying which (null: no pens).
  final int noInk;
  final VoidCallback? onInks;

  /// The export's papers with the trace to its orders and bills.
  final VoidCallback onExportSet;

  final List<PcPackLine> lines;

  /// The packing list as it stands now.
  final PcShipment current;
  final PcShipment? shipment;
  final bool busy;
  final bool canEdit;
  final VoidCallback onEnglish;
  final VoidCallback onPackingXlsx;

  /// The PL opened in ONLYOFFICE (null: not allowed here).
  final VoidCallback? onPackingOffice;
  final VoidCallback onPackingPdf;
  final VoidCallback onInvoice;

  /// The INV's unit prices, by hand and in bulk (0313).
  final VoidCallback onPrices;

  /// The 社内確認 of the PL and the INV.
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final none = lines.isEmpty;
    final priced = {for (final x in lines) if (current.invoicePrices.containsKey(x.lineId)) x.lineId}.length;
    return Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
      if (onAddPallet != null)
        OutlinedButton.icon(
          key: const ValueKey('pallet-add'),
          onPressed: onAddPallet,
          icon: const Icon(Icons.add, size: 18),
          label: Text(l.pcAddPallet),
        ),
      if (canEdit)
        MenuButton(
          key: const ValueKey('invoice-menu'),
          label: l.mnMakeInv,
          icon: Icons.request_page_outlined,
          actions: [
            MenuAction(l.pcExportShipmentInvoice, none ? null : onInvoice, icon: Icons.grid_on, key: const ValueKey('shipment-invoice')),
            if (shipment != null)
              MenuAction(priced == 0 ? l.inpButton : l.inpButtonN('$priced'), none || busy ? null : onPrices,
                  icon: Icons.price_change_outlined, key: const ValueKey('shipment-prices')),
            if (shipment != null)
              MenuAction(l.ivaAiButton, none ? null : () => context.go(AppRoutes.invoiceAiFor(shipment!.id)),
                  icon: Icons.auto_awesome, key: const ValueKey('shipment-invoice-ai')),
            MenuAction(l.shcButton, none ? null : onCheck, icon: Icons.fact_check_outlined, key: const ValueKey('shipment-check')),
          ],
        ),
      MenuButton(
        key: const ValueKey('packing-menu'),
        label: l.mnMakePl,
        icon: Icons.inventory_2_outlined,
        filled: true,
        actions: [
          MenuAction(l.pcExportPackingXlsx, none ? null : onPackingXlsx, icon: Icons.grid_on, key: const ValueKey('packing-xlsx')),
          if (onPackingOffice != null)
            MenuAction(l.plOffice, none || busy ? null : onPackingOffice, icon: Icons.edit_document, key: const ValueKey('packing-office')),
          MenuAction(l.pcExportPackingPdf, none ? null : onPackingPdf, icon: Icons.picture_as_pdf_outlined, key: const ValueKey('packing-pdf')),
          if (onInks != null)
            MenuAction(noInk == 0 ? l.inkMenu : l.inkMenuN('$noInk'), onInks, icon: Icons.water_drop_outlined, key: const ValueKey('packing-inks')),
          if (onOwnPl != null) MenuAction(l.oplButton, onOwnPl, icon: Icons.upload_file, key: const ValueKey('shipment-own-pl')),
        ],
      ),
      MenuButton(key: const ValueKey('shipment-more'), tooltip: l.mnMore, actions: [
          if (onPropose != null) MenuAction(l.paiPropose, onPropose, icon: Icons.auto_awesome, key: const ValueKey('pai-propose')),
          if (canEdit)
            MenuAction(l.pcFillEnglish, none || busy ? null : onEnglish, icon: Icons.translate, key: const ValueKey('shipment-english')),
          if (canEdit && shipment != null)
            MenuAction(l.etButton, busy || none ? null : onExportSet, icon: Icons.folder_zip_outlined, key: const ValueKey('shipment-export-set')),
          // Over the screen: what is not saved yet stays.
          MenuAction(l.tqNav, () => showTradeQa(context), icon: Icons.help_outline, key: const ValueKey('shipment-trade-qa')),
        ]),
    ]);
  }
}

/// The shipment's orders and papers: those kept, those from customs and the
/// forwarder put in (0267: 輸出許可通知書, B/L・AWB), and what does not agree.
class _ShipPapers extends StatelessWidget {
  const _ShipPapers({
    required this.shipment,
    required this.canEdit,
    required this.busy,
    required this.permits,
    required this.noPermit,
    required this.onUpload,
    required this.onChanged,
  });

  final PcShipment shipment;
  final bool canEdit, busy;

  /// The 輸出許可通知書's name against the INV: its amount, its day.
  final List<(bool, String)> permits;

  /// Shipped, and no 輸出許可通知書 kept yet.
  final bool noPermit;
  final void Function(String kind) onUpload;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final docs = shipment.docs;
    bool has(String kind) => docs.any((d) => d.kind == kind);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final (red, text) in permits)
        Padding(
          key: const ValueKey('shipment-permit-check'),
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(text, style: t.textTheme.bodySmall?.copyWith(color: red ? t.colorScheme.error : pcNowColor, fontWeight: FontWeight.w600)),
        ),
      if (noPermit)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(l.tbMissingPermit,
              key: const ValueKey('shipment-permit-missing'), style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.error)),
        ),
      Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
        if (canEdit)
          MenuButton(
            key: const ValueKey('papers-menu'),
            label: l.mnAddPapers,
            icon: Icons.upload_file,
            actions: [
              MenuAction(l.tbUploadPermit, busy ? null : () => onUpload('other:export_permit'),
                  icon: has('other:export_permit') ? Icons.task_alt : Icons.upload_file, key: const ValueKey('shipment-upload-permit')),
              MenuAction(l.tbUploadBl, busy ? null : () => onUpload('other:bl_awb'),
                  icon: has('other:bl_awb') ? Icons.task_alt : Icons.upload_file, key: const ValueKey('shipment-upload-bl')),
            ],
          ),
        for (final (id, no) in shipment.orders)
          ActionChip(
            key: ValueKey('shipment-order-$id'),
            avatar: const Icon(Icons.folder_open, size: 16),
            label: Text(no),
            onPressed: () => context.go(AppRoutes.order(id)),
          ),
      ]),
      for (final d in docs.reversed) PcDocTile(d, onChanged: onChanged),
    ]);
  }
}

String _g(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
String _kg(double v) => v.toStringAsFixed(v >= 100 ? 1 : 2);

/// The weights of the packing list: the goods' (from the weights known), the
/// pallets' (as entered, else their goods'), and the lines whose weight is
/// not known — with the way to look them up.
class _Weights extends StatelessWidget {
  const _Weights({required this.current, required this.busy, required this.onFind});

  final PcShipment current;
  final bool busy;
  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final missing = current.unweighed;
    return Wrap(key: const ValueKey('ship-weights'), spacing: 16, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.scale_outlined, size: 20),
        const SizedBox(width: 6),
        Text('${l.pkGoodsKg}: ${_kg(current.goodsKg)} kg', style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
      ]),
      Text('${l.pkPalletsKg}: ${_kg(current.palletsKg)} kg'),
      if (missing > 0) ...[
        Text(l.pkUnweighedN(missing), style: TextStyle(color: t.colorScheme.error)),
        OutlinedButton.icon(
          key: const ValueKey('ship-find-weights'),
          onPressed: busy ? null : onFind,
          icon: const Icon(Icons.travel_explore, size: 18),
          label: Text(l.pkFindWeights),
        ),
      ],
    ]);
  }
}

/// The invoice's details: its number and date, the shipper, the consignee,
/// the ports, how it goes and on what terms. Returns them and whether they
/// are to be the defaults from now on.
class _InvoiceTermsDialog extends StatefulWidget {
  const _InvoiceTermsDialog({required this.initial});

  final PcInvoiceTerms initial;

  @override
  State<_InvoiceTermsDialog> createState() => _InvoiceTermsDialogState();
}

class _InvoiceTermsDialogState extends State<_InvoiceTermsDialog> {
  late final Map<String, TextEditingController> _c;
  bool _asDefaults = false;

  @override
  void initState() {
    super.initState();
    final j = widget.initial.toJson();
    _c = {for (final k in PcInvoiceTerms.keys) k: TextEditingController(text: '${j[k] ?? ''}')};
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  PcInvoiceTerms _value() => PcInvoiceTerms.fromJson({
        for (final e in _c.entries)
          if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
      });

  Widget _field(String key, String label, {double width = 260, int lines = 1}) => SizedBox(
        width: width,
        child: TextField(
          key: ValueKey('invoice-$key'),
          controller: _c[key],
          minLines: lines,
          maxLines: lines,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
        ),
      );

  Widget _section(String title, List<Widget> fields) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 12, runSpacing: 12, children: fields),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.ivTermsTitle),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            _section('INVOICE', [_field('invoice_no', l.ivInvoiceNo), _field('invoice_date', l.ivInvoiceDate)]),
            _section(l.ivShipper, [
              _field('shipper_name', l.ivName, width: 532),
              _field('shipper_address', l.ivAddress, width: 532, lines: 2),
              _field('shipper_tel', l.ivTel),
            ]),
            _section(l.ivConsignee, [
              _field('consignee_name', l.ivName, width: 532),
              _field('consignee_address', l.ivAddress, width: 532, lines: 2),
              _field('consignee_tel', l.ivTel),
            ]),
            _section(l.ivTransport, [
              _field('port_loading', l.ivPortLoading),
              _field('port_discharge', l.ivPortDischarge),
              _field('mode', l.ivMode),
              _field('vessel', l.ivVessel),
              _field('terms', l.ivTerms),
              _field('payment', l.ivPayment),
              _field('currency', l.ivCurrency),
              _field('origin', l.ivOrigin),
              _field('unit', l.ivUnit),
            ]),
            _field('remarks', l.ivRemarks, width: 532, lines: 2),
            CheckboxListTile(
              key: const ValueKey('invoice-as-defaults'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _asDefaults,
              onChanged: (v) => setState(() => _asDefaults = v ?? false),
              title: Text(l.ivSaveDefaults),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('invoice-make'),
          onPressed: () => Navigator.of(context).pop((_value(), _asDefaults)),
          child: Text(l.ivMake),
        ),
      ],
    );
  }
}

/// What a 自作のPL read in came to: the pieces put on the pallets against
/// the file's own total (blue when they agree), the cartons and their
/// weight, and what could not be put — not in the stock, more than one
/// product to it (red), more than was left (amber).
class _OwnPlResult extends StatelessWidget {
  const _OwnPlResult({
    required this.pl,
    required this.took,
    required this.missing,
    required this.many,
    required this.short,
    required this.learnt,
    required this.kept,
  });

  final PcOwnPl pl;
  final int took, learnt;
  final List<PcOwnPlRow> missing, many;
  final List<(PcOwnPlRow, int)> short;
  final bool kept;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final red = t.colorScheme.error;
    final amber = Colors.amber.shade800;
    final blue = t.colorScheme.primary;
    final all = took == pl.qty && missing.isEmpty && many.isEmpty;
    final totalOff = pl.total != null && pl.total != pl.qty;
    String code(PcOwnPlRow r) => '${l.oplRow('${r.row}')} ${r.code ?? r.jan ?? ''}';
    TextStyle s(Color c) => TextStyle(color: c, fontWeight: FontWeight.w600);
    return AlertDialog(
      key: const ValueKey('own-pl-result'),
      title: Text(l.oplResultTitle),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.oplTook(fmtQty(took), '${pl.rows.length}', fmtQty(pl.qty)),
                key: const ValueKey('own-pl-took'), style: s(all ? blue : amber)),
            if (pl.total != null)
              Text(totalOff ? l.oplTotalOff(fmtQty(pl.total), fmtQty(pl.qty)) : l.oplTotalOk(fmtQty(pl.total)),
                  key: const ValueKey('own-pl-total'), style: s(totalOff ? red : blue)),
            if (pl.hasBox || pl.weightKg != null)
              Text(l.oplBoxes('${pl.boxes}', pl.weightKg == null ? '-' : pl.weightKg!.toStringAsFixed(2))),
            if (!pl.hasPallet) Text(l.oplNoPallet, style: t.textTheme.bodySmall),
            if (pl.fromInvoice > 0) Text(l.oplFromInvoice('${pl.fromInvoice}'), key: const ValueKey('own-pl-from-inv'), style: s(blue)),
            if (pl.unnamed > 0) Text(l.oplUnnamed('${pl.unnamed}'), key: const ValueKey('own-pl-unnamed'), style: s(amber)),
            if (pl.differ.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l.oplDiffer('${pl.differ.length}'), key: const ValueKey('own-pl-differ'), style: s(red)),
              for (final (r, n) in pl.differ.take(30)) Text('・${code(r)}  ${l.oplDifferRow(fmtQty(r.qty), fmtQty(n))}'),
            ],
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l.oplMissing('${missing.length}'), key: const ValueKey('own-pl-missing'), style: s(red)),
              for (final r in missing.take(30)) Text('・${code(r)}  ${fmtQty(r.qty)}'),
            ],
            if (many.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l.oplMany('${many.length}'), key: const ValueKey('own-pl-many'), style: s(red)),
              for (final r in many.take(30)) Text('・${code(r)}  ${fmtQty(r.qty)}'),
            ],
            if (short.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l.oplShort('${short.length}'), key: const ValueKey('own-pl-short'), style: s(amber)),
              for (final (r, n) in short.take(30)) Text('・${code(r)}  ${l.oplShortBy(fmtQty(n))}'),
            ],
            const SizedBox(height: 8),
            Text(kept ? l.oplKept : l.oplKeptOnSave, style: t.textTheme.bodySmall),
            if (learnt > 0) Text(l.oplLearnt('$learnt'), style: t.textTheme.bodySmall),
          ]),
        ),
      ),
      actions: [FilledButton(key: const ValueKey('own-pl-ok'), onPressed: () => Navigator.of(context).pop(), child: Text(l.oplOk))],
    );
  }
}

/// Several 自作のPL read in: each file's pieces put, what was wrong with it,
/// and (a shipment to each file) its shipment to open — the one popped.
class _OwnPlFiles extends StatelessWidget {
  const _OwnPlFiles({required this.files, required this.split, required this.unread, required this.learnt, required this.kept});

  final List<PcOwnPlDone> files;
  final bool split, kept;
  final List<String> unread;
  final int learnt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final red = t.colorScheme.error;
    final amber = Colors.amber.shade800;
    final blue = t.colorScheme.primary;
    TextStyle s(Color c) => TextStyle(color: c, fontWeight: FontWeight.w600);
    final made = files.where((f) => f.id != null).length;
    return AlertDialog(
      key: const ValueKey('own-pl-files'),
      title: Text(l.oplFilesTitle),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (split) Text(l.oplSplitDone('$made'), key: const ValueKey('own-pl-made'), style: s(made == files.length ? blue : amber)),
            for (final (i, f) in files.indexed) ...[
              const Divider(),
              Text(f.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(l.oplFileTook(fmtQty(f.plan.took), fmtQty(f.pl.qty)),
                  key: ValueKey('own-pl-file-$i'), style: s(f.plan.took == f.pl.qty ? blue : amber)),
              if (f.plan.pallets.isNotEmpty)
                Text(l.oplFilePallets('${f.plan.pallets.reduce((a, b) => a < b ? a : b)}',
                    '${f.plan.pallets.reduce((a, b) => a > b ? a : b)}')),
              if (f.plan.missing.isNotEmpty || f.plan.many.isNotEmpty || f.plan.short.isNotEmpty)
                Text(
                    l.oplFileIssues('${f.plan.missing.length}', '${f.plan.many.length}', '${f.plan.short.length}'),
                    style: s(f.plan.missing.isNotEmpty || f.plan.many.isNotEmpty ? red : amber)),
              for (final r in [...f.plan.missing, ...f.plan.many].take(10))
                Text('・${l.oplRow('${r.row}')} ${r.code ?? r.jan ?? ''}  ${fmtQty(r.qty)}', style: t.textTheme.bodySmall),
              if (split && f.id == null) Text(l.oplFileNone, style: s(red)),
              if (split && f.id != null && i > 0)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: ValueKey('own-pl-open-$i'),
                    onPressed: () => Navigator.of(context).pop(f.id),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(l.oplFileOpen('${f.id}')),
                  ),
                ),
              if (split && i == 0) Text(l.oplFileThis, style: t.textTheme.bodySmall),
            ],
            if (unread.isNotEmpty) ...[
              const Divider(),
              Text(l.oplUnread('${unread.length}'), key: const ValueKey('own-pl-unread'), style: s(red)),
              for (final n in unread) Text('・$n'),
            ],
            const SizedBox(height: 8),
            Text(kept ? l.oplKept : l.oplKeptOnSave, style: t.textTheme.bodySmall),
            if (learnt > 0) Text(l.oplLearnt('$learnt'), style: t.textTheme.bodySmall),
          ]),
        ),
      ),
      actions: [FilledButton(key: const ValueKey('own-pl-ok'), onPressed: () => Navigator.of(context).pop(), child: Text(l.oplOk))],
    );
  }
}
