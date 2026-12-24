import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_result.dart';
import '../../../core/export/save_bytes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/table_first.dart';
import '../../../core/ui/file_drop.dart';
import '../../../core/ui/menu_button.dart';
import '../../../core/ui/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../ai_harness/data/ai_harness_repository.dart';
import '../../ai_harness/domain/ai_harness.dart';
import '../../ai_harness/presentation/ai_harness_bar.dart';
import '../../home/application/shell_state.dart';
import '../../masters/data/masters_repository.dart';
import '../data/procurement_repository.dart';
import '../domain/procurement.dart';
import 'check_report.dart';
import 'code_search_panel.dart';
import 'flow_guide.dart';
import 'lines_editor.dart';
import 'order_day.dart';
import 'order_fill.dart';
import 'order_prep.dart';
import 'pc_file_read.dart';
import 'pc_ui.dart';

/// A new order (発注): for which warehouse under which 識別コード, the 発注日
/// (from the file's name: its 8 digits), the products wished — read from the
/// wish list (Excel, CSV, PDF) or typed — and the suppliers asked, each sent
/// the whole list (one case each, under the one order).
class OrderNewScreen extends ConsumerStatefulWidget {
  const OrderNewScreen({super.key, this.draftId, this.start});

  /// A file handed over (書類を入れる): read as the screen opens; the screen
  /// then gives back where the order is.
  final (String, Uint8List)? start;

  /// An order 作成中 (0265) to go on with: its number, its 発注表.
  final int? draftId;

  @override
  ConsumerState<OrderNewScreen> createState() => _OrderNewScreenState();
}

class _OrderNewScreenState extends ConsumerState<OrderNewScreen> {
  final _rows = <PcEditRow>[];
  final _cls = TextEditingController();
  final _title = TextEditingController();
  final _note = TextEditingController();
  final List<Named> _suppliers = [];

  /// How each supplier came to be chosen: file_name, file_content (found by
  /// the AI), manual, new (registered here); and the name it was found by.
  final Map<int, String> _how = {};
  final Map<int, String> _foundAs = {};

  /// What was found in the file for its supplier (0251), and the names found
  /// that are not suppliers yet, until registered or linked.
  PcSupplierGuess? _guess;
  final List<PcFoundName> _unknown = [];

  /// A name found in the file that is no supplier yet (0306): registered by
  /// itself when the order is saved — (name, short name in the file's name).
  (String, String?)? _autoNew;

  /// How a supplier found was matched (name, alias, part, similar_name …).
  final Map<int, String> _via = {};

  /// Whether a person changed what was found.
  bool _changed = false;
  final _searchKey = GlobalKey();
  late int? _warehouseId = ref.read(selectedWarehouseProvider);
  DateTime? _wish;

  /// Where [_wish] came from (null: put in by hand, or the order's own).
  PcOrderDayFrom? _wishFrom;
  DateTime _at = DateTime.now();
  PcPicked? _file;
  bool _saving = false;

  /// What the reading's checks said, and what harness² tried (0252).
  AiHarnessInfo? _harness;

  /// The order this is (0265): made first, when its 発注表 is made in
  /// ONLYOFFICE, so every document of it is its own; its newest 発注表; and
  /// whether the lines were read from it (it is kept already).
  int? _orderId;
  String? _orderNo;
  PcDoc? _sheet;
  bool _fromOwnSheet = false;

  /// 一時保存 (0276): the file kept with the order already (so the order
  /// need not keep it again), and, brought back from the table kept, the
  /// file's name and the rows its reading left out.
  bool _fileKept = false;
  String? _keptFileName;
  List<int> _keptUnread = const [];

  @override
  void initState() {
    super.initState();
    if (widget.draftId != null) _loadOrder(widget.draftId!, fill: true);
    if (widget.start case final f?) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final got = await pcReadBytes(context, ref, PcStepKind.inquiry, f.$1, f.$2);
        if (got != null && mounted) await _apply(got);
      });
    }
  }

  /// The order's newest 発注表 (and, when [fill], its heading put here).
  Future<void> _loadOrder(int id, {bool fill = false}) async {
    final r = await ref.read(procurementRepositoryProvider).order(id);
    if (!mounted) return;
    if (r case ApiSuccess(:final data)) {
      setState(() {
        _orderId = data.id;
        _orderNo = data.orderNo;
        _sheet = data.docs.where((d) => d.kind == 'order_sheet').fold<PcDoc?>(null, (a, d) => a == null || d.version > a.version ? d : a);
        if (fill) {
          if (_title.text.trim().isEmpty && data.title != null) _title.text = data.title!;
          if (_cls.text.trim().isEmpty && data.classCode != null) _cls.text = data.classCode!;
          _warehouseId = data.warehouseId ?? _warehouseId;
          _wish = data.wishDate ?? _wish;
          if (data.wip != null && _rows.isEmpty) _restoreWip(data.wip!);
        }
      });
      if (fill && data.wip != null && mounted) pcToast(context, AppLocalizations.of(context).wipRestored(_rows.length));
    }
  }

  /// The table kept with 一時保存 brought back (0276): its rows as they were
  /// left — what was found, what was settled — the suppliers chosen, the
  /// file it came from.
  void _restoreWip(Map<String, dynamic> w) {
    _rows.addAll([
      for (final e in (w['rows'] is List ? w['rows'] as List : const [])) if (e is Map) PcEditRow.fromWip(e.cast<String, dynamic>()),
    ]);
    pcMarkJanWarnings(_rows, AppLocalizations.of(context));
    if (_note.text.trim().isEmpty) _note.text = '${w['note'] ?? ''}';
    for (final e in (w['suppliers'] is List ? w['suppliers'] as List : const [])) {
      if (e is! Map || e['id'] is! num) continue;
      final id = (e['id'] as num).toInt();
      if (_suppliers.any((x) => x.id == id)) continue;
      _suppliers.add(Named(id, '${e['name'] ?? ''}'));
      if (e['how'] != null) _how[id] = '${e['how']}';
      if (e['found'] != null) _foundAs[id] = '${e['found']}';
    }
    _keptFileName = w['file_name'] as String?;
    _fileKept = w['file_kept'] == true;
    _keptUnread = [for (final v in (w['unread'] is List ? w['unread'] as List : const [])) if (v is num) v.toInt()];
  }

  /// 一時保存 (0276): the table kept as it is — rows not yet shown right
  /// among them — with the order (made now when it is not yet), to come
  /// back to from 注文一覧 (作成中) and finish.
  Future<void> _saveWip() async {
    final l = AppLocalizations.of(context);
    if (_rows.every((r) => r.isBlank)) return pcToast(context, l.pcErrNoLines);
    setState(() => _saving = true);
    final repo = ref.read(procurementRepositoryProvider);
    if (!await _ensureOrder()) {
      if (mounted) setState(() => _saving = false);
      return;
    }
    if (_file != null && !_fileKept && !_fromOwnSheet) {
      final kept = await repo.addDoc(PcDocOwner.order(_orderId!), 'order_sheet', _file!.name, _file!.bytes, title: l.pcWishListFile);
      if (kept is ApiSuccess) _fileKept = true;
    }
    if (!mounted) return;
    String two(int v) => v.toString().padLeft(2, '0');
    final ok = await pcRun(
        context,
        repo.saveOrderWip(_orderId!, {
          'title': _title.text.trim(),
          'class_code': _cls.text.trim(),
          'warehouse_id': _warehouseId,
          if (_wish != null) 'wish_date': '${_wish!.year}-${two(_wish!.month)}-${two(_wish!.day)}',
          'note': _note.text.trim(),
          'file_name': _file?.name ?? _keptFileName,
          'file_kept': _fileKept || _fromOwnSheet,
          'unread': _file?.read.unreadRows ?? _keptUnread,
          'suppliers': [
            for (final s in _suppliers) {'id': s.id, 'name': s.name, 'how': _how[s.id], 'found': _foundAs[s.id]}
          ],
          'rows': [for (final r in _rows) if (!r.isBlank) r.toWip()],
        }));
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok == true) {
      ref.invalidate(pcOrdersProvider);
      pcToast(context, l.wipSaved(_orderNo ?? ''));
    }
  }

  /// The order made now (作成中), when it is not yet: its number at once.
  Future<bool> _ensureOrder() async {
    if (_orderId != null) return true;
    final got = await pcRun(
        context,
        ref.read(procurementRepositoryProvider).startOrder(
              title: _title.text.trim().isEmpty ? null : _title.text.trim(),
              classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
              warehouseId: _warehouseId,
              wishDate: _wish,
            ));
    if (got == null || !mounted) return false;
    setState(() {
      _orderId = got.$1;
      _orderNo = got.$2;
    });
    ref.invalidate(pcOrdersProvider);
    return true;
  }

  /// The order's 発注表 made (the order's own columns, with the rows here)
  /// as its own document and opened in ONLYOFFICE.
  Future<void> _makeSheet() async {
    final l = AppLocalizations.of(context);
    final first = _orderId == null;
    if (!await _ensureOrder() || !mounted) return;
    final repo = ref.read(procurementRepositoryProvider);
    final name = '${l.pcWorkSheetFile}_$_orderNo.xlsx';
    final v = await pcRun(context,
        repo.addDoc(PcDocOwner.order(_orderId!), 'order_sheet', name, pcWishListXlsx(l, _rows, classCode: _cls.text.trim(), orderedOn: _wish, supplier: _supplierText),
            title: l.pcWorkSheetFile));
    if (v == null || !mounted) return;
    final doc = PcDoc(
        id: v.id, kind: 'order_sheet', version: v.version, fileName: name, path: '', at: DateTime.now(), title: l.pcWorkSheetFile,
        orderId: _orderId);
    setState(() => _sheet = doc);
    if (first) pcToast(context, l.ordStarted(_orderNo!));
    await pcOpenInOffice(context, repo, doc);
  }

  /// The suppliers chosen, as the sheet writes them (仕入先).
  String? get _supplierText => _suppliers.isEmpty ? null : _suppliers.map((s) => s.name).join('・');

  /// The order's newest 発注表 opened in ONLYOFFICE.
  Future<void> _openSheet() async {
    await _loadOrder(_orderId!);
    if (!mounted || _sheet == null) return;
    await pcOpenInOffice(context, ref.read(procurementRepositoryProvider), _sheet!);
  }

  /// The order's newest 発注表 read into the lines (it stays the order's).
  Future<void> _readSheet() async {
    final l = AppLocalizations.of(context);
    await _loadOrder(_orderId!);
    if (!mounted) return;
    final sheet = _sheet;
    if (sheet == null) return pcToast(context, l.ordSheetNone);
    final bytes = await pcRun(context, ref.read(procurementRepositoryProvider).fileBytes(sheet.path));
    if (bytes == null || !mounted) return;
    final got = await pcReadBytes(context, ref, PcStepKind.inquiry, sheet.fileName, bytes);
    if (got == null || !mounted) return;
    await _apply(got, ownSheet: true, uploaded: sheet.at);
    if (mounted) pcToast(context, l.ordReadVersion(sheet.version));
  }

  /// The order 作成中 put away (nothing in it; its documents stay).
  Future<void> _closeDraft() async {
    final l = AppLocalizations.of(context);
    final ok = await pcRun(context, ref.read(procurementRepositoryProvider).closeDraftOrder(_orderId!));
    if (ok != true || !mounted) return;
    pcToast(context, l.ordDraftClosed(_orderNo ?? ''));
    ref.invalidate(pcOrdersProvider);
    context.go(AppRoutes.orders);
  }

  /// Scrolls the rows of a long table (the card's chips go to a row).
  final _rowsCtl = ScrollController();

  @override
  void dispose() {
    _rowsCtl.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    for (final c in [_cls, _title, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _read({bool fromDocs = false}) async {
    final got = fromDocs
        ? await pcPickDocAndRead(context, ref, PcStepKind.inquiry)
        : await pcPickAndRead(context, ref, PcStepKind.inquiry);
    if (got == null || !mounted) return;
    await _apply(got);
  }

  /// What a file gave put here: its lines, its date, 識別コード and title,
  /// its supplier; each row checked and what it leaves out filled in.
  Future<void> _apply(PcPicked got, {bool ownSheet = false, DateTime? uploaded}) async {
    _fromOwnSheet = ownSheet;
    // 注文日: the file's name (20261127注文_新東光) first, else what is
    // written in it (our 発注表's 発注日, 0270; a date the reading found),
    // else when the file was made, else the day it was put in.
    final head = pcSheetHead(got.bytes);
    final day = pcOrderDay(
        name: got.name, bytes: got.bytes, sheetDay: head.orderedOn, read: got.read, uploaded: uploaded ?? DateTime.now());
    final suppliers = ref.read(suppliersProvider).valueOrNull ?? const <Named>[];
    setState(() {
      _file = got;
      _harness = got.read.harness;
      for (final r in _rows) {
        WidgetsBinding.instance.addPostFrameCallback((_) => r.dispose());
      }
      _rows
        ..clear()
        ..addAll([
          for (final (i, x) in got.read.lines.indexed) PcEditRow(x, count: x.wished, fromFile: true, read: x)..rowNo = got.read.rowOf(i)
        ]);
      _wish = day.day;
      _wishFrom = day.from;
      if (_cls.text.trim().isEmpty && got.read.classCode != null) _cls.text = got.read.classCode!;
      if (_title.text.trim().isEmpty) _title.text = got.read.title ?? got.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    });
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    await _guessSupplier(repo, got.name, head.supplier ?? got.read.supplier, suppliers, got.read.lines);
    if (!mounted) return;
    // The supplier is left to a person: its part opened.
    if (!_hasSupplier) setState(() => _panel = 'head');
    // Each row checked: by its JAN (the 品番 it belongs to), else by its 品番.
    final warned = await pcVerifyWithProgress(context, repo, _rows);
    if (!mounted) return;
    // What the file leaves out (a JAN, the maker, the name) filled in.
    final n = await pcFillMissing(repo, _rows, l);
    if (!mounted) return;
    setState(() {});
    pcToast(
        context,
        [
          l.pcReadDone(got.read.lines.length),
          if (n.rows > 0) l.fillDone(n.jan, n.maker, n.name),
          if (warned > 0) l.pcJanWarnings(warned),
          if (got.read.aiFailure != null) '(${got.read.aiFailure})',
        ].join(' '));
  }

  /// The supplier the file is from, by its name and what the AI read inside
  /// it: the best match chosen (when none is chosen yet), the names not
  /// known kept to register or link.
  ///
  /// A name close to a supplier's, or a file like a supplier's orders (its
  /// 品番・JAN), is that supplier (0306); a name of no supplier is registered
  /// by itself when the order is saved, so saving does not stop to ask.
  Future<void> _guessSupplier(ProcurementRepository repo, String fileName, String? read, List<Named> suppliers,
      [List<PcLine> lines = const []]) async {
    final r = await repo.supplierGuess(fileName, read,
        codes: {for (final x in lines) if ((x.productCode ?? '').trim().isNotEmpty) x.productCode!.trim()}.toList(),
        jans: {for (final x in lines) if ((x.janCode ?? '').trim().isNotEmpty) x.janCode!.trim()}.toList());
    if (!mounted) return;
    if (r case ApiSuccess(:final data)) {
      setState(() {
        _guess = data;
        _unknown
          ..clear()
          ..addAll(data.unknown);
        final b = data.best;
        if (b != null && _suppliers.isEmpty) {
          final s = suppliers.where((x) => x.id == b.id).firstOrNull ?? Named(b.id, b.name);
          _suppliers.add(s);
          _how[s.id] = b.source == 'file_lines' ? 'file_content' : b.source;
          _foundAs[s.id] = b.found;
          _via[s.id] = b.via;
        }
        _autoNew = _suppliers.isEmpty ? data.newName : null;
        // A name both found and matched is not asked about again.
        _unknown.removeWhere((u) => data.matches.any((m) => m.found == u.name));
      });
    }
  }

  void _pick(Named s, {Named? instead, String how = 'manual'}) {
    setState(() {
      if (instead != null) {
        final i = _suppliers.indexOf(instead);
        if (i >= 0) _suppliers[i] = s;
        if (_how[instead.id] != 'manual') _changed = true;
        _how.remove(instead.id);
      } else if (!_suppliers.contains(s)) {
        _suppliers.add(s);
      }
      _how[s.id] = how;
    });
  }

  void _unpick(Named s) => setState(() {
        if (_how[s.id] == 'file_name' || _how[s.id] == 'file_content') _changed = true;
        _suppliers.remove(s);
        _how.remove(s.id);
        _via.remove(s.id);
      });

  /// The name to register by itself, put right first (not registered yet).
  Future<void> _renameAuto() async {
    final a = _autoNew;
    if (a == null) return;
    final got = await showDialog<(String, String?)>(context: context, builder: (_) => _RegisterDialog(name: a.$1, alias: a.$2 ?? a.$1));
    if (got == null || !mounted) return;
    setState(() => _autoNew = (got.$1, got.$2 ?? a.$2));
  }

  /// The name found registered as a supplier now, by itself (0306). Its id.
  Future<int?> _registerAuto() async {
    final a = _autoNew;
    if (a == null) return null;
    final l = AppLocalizations.of(context);
    final id = await pcRun(context, ref.read(procurementRepositoryProvider).supplierAdd(a.$1, alias: a.$2, auto: true, fileName: _file?.name));
    if (id == null || !mounted) return null;
    ref.invalidate(suppliersProvider);
    setState(() {
      final s = Named(id, a.$1);
      _suppliers.add(s);
      _how[id] = 'auto_new';
      _foundAs[id] = a.$2 ?? a.$1;
      _autoNew = null;
      _unknown.removeWhere((u) => u.name == a.$1 || u.name == a.$2);
    });
    pcToast(context, l.suaRegistered(a.$1));
    return id;
  }

  /// A name found in the file, registered as a new supplier (its full name
  /// as a person writes it; the name found kept as its short name).
  Future<void> _register(String found, {String? full}) async {
    final l = AppLocalizations.of(context);
    final got = await showDialog<(String, String?)>(context: context, builder: (_) => _RegisterDialog(name: full ?? found, alias: found));
    if (got == null || !mounted) return;
    final repo = ref.read(procurementRepositoryProvider);
    final id = await pcRun(context, repo.supplierAdd(got.$1, alias: got.$2));
    if (id == null || !mounted) return;
    ref.invalidate(suppliersProvider);
    _pick(Named(id, got.$1), how: 'new');
    setState(() => _unknown.removeWhere((u) => u.name == found || u.name == full));
    pcToast(context, l.supRegistered(got.$1));
  }

  /// A name found in the file linked to a supplier there is: chosen, and the
  /// name learnt as its short name (so the next file finds it).
  Future<void> _link(String found, Named s) async {
    final l = AppLocalizations.of(context);
    _pick(s);
    setState(() {
      _unknown.removeWhere((u) => u.name == found);
      _autoNew = null;
    });
    final r = await ref.read(procurementRepositoryProvider).supplierLearn(s.id, found);
    if (!mounted) return;
    ref.invalidate(suppliersProvider);
    if (r case ApiSuccess(data: true)) pcToast(context, l.supLinked(found, s.name));
  }

  /// 足りない項目を補充: the rows with a 品番 looked up again (the web for
  /// those not known here), then their empty JAN, maker and name filled.
  Future<void> _fill() async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    for (final r in _rows) {
      if (r.fixed || r.code.text.trim().isEmpty) continue;
      // Typed rows are looked up by what is typed now.
      r.read ??= PcLine(
          productCode: r.code.text.trim(),
          maker: r.maker.text.trim().isEmpty ? null : r.maker.text.trim(),
          name: r.name.text.trim().isEmpty ? null : r.name.text.trim(),
          janCode: r.jan.text.trim().isEmpty ? null : r.jan.text.trim());
    }
    final needs = [
      for (final r in _rows)
        if (r.found == null && r.read != null) r
    ];
    if (needs.isNotEmpty) await pcFindJansWithProgress(context, repo, _rows);
    if (!mounted) return;
    final n = await pcFillMissing(repo, _rows, l);
    if (!mounted) return;
    setState(() {});
    pcToast(context, n.rows == 0 ? l.fillNothing : l.fillDone(n.jan, n.maker, n.name));
  }

  /// A product picked in the 品番 search, as a new line with what is known
  /// of it; a name still missing is looked for (what is known here, then
  /// the web), and a JAN the web gives that differs is marked.
  Future<void> _addHit(PcCodeHit h) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(procurementRepositoryProvider);
    final row = PcEditRow(PcLine(productCode: h.code))..read = PcLine(productCode: h.code, maker: h.maker, name: h.name, janCode: h.jan);
    pcFillRow(row, jan: h.jan, maker: h.maker, name: h.name, from: pcHitSource(l, h));
    setState(() {
      _rows.add(row);
      _panel = 'search';
    });
    if (row.name.text.trim().isNotEmpty && row.maker.text.trim().isNotEmpty) return;
    await pcFillMissing(repo, [row], l);
    if (row.name.text.trim().isEmpty && (h.code ?? '').isNotEmpty) {
      final r = await repo.findJans([(0, h.code!, h.maker, null)]);
      if (r case ApiSuccess(:final data)) {
        row.found = data.$1[0];
        if (row.found?.jan != null && row.found!.jan == row.jan.text.trim()) {
          pcFillRow(row, name: row.found!.name, from: pcJanSourceLabel(l, row.found!.source));
        } else if (row.janMismatch) {
          row.warning = l.pcJanMismatch(row.janNow!, row.found!.jan!, pcJanSourceLabel(l, row.found!.source));
        }
      }
    }
    if (mounted) setState(() {});
  }

  /// The wish list completed: the Excel that came with what was filled in
  /// (yellow, 補充元 beside it), or — for a CSV, a PDF or typed rows — a
  /// sheet of our own.
  Future<void> _saveCompleted() async {
    final l = AppLocalizations.of(context);
    final f = _file;
    final xlsx = f != null && RegExp(r'\.xls[xm]$', caseSensitive: false).hasMatch(f.name);
    final base = (f?.name ?? (_title.text.trim().isEmpty ? l.pcStepInquiry : _title.text.trim())).replaceFirst(RegExp(r'\.[^.]+$'), '');
    try {
      final bytes = xlsx ? pcCompleteWishXlsx(l, f.bytes, _rows) : pcWishListXlsx(l, _rows, classCode: _cls.text.trim(), orderedOn: _wish, supplier: _supplierText);
      await saveBytes('${base}_${l.filledSuffix}.xlsx', bytes);
    } on FormatException {
      await saveBytes('${base}_${l.filledSuffix}.xlsx', pcWishListXlsx(l, _rows, classCode: _cls.text.trim(), orderedOn: _wish, supplier: _supplierText));
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    // Rows no one has looked at yet: kept for later (一時保存), or saved
    // marked 未処理 — red on the order, to be put right there (0276).
    final open = _rows.where((r) => r.needsCheck).length;
    if (open > 0) {
      final go = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          key: const ValueKey('unchecked-ask'),
          icon: Icon(Icons.error_outline, color: Theme.of(ctx).colorScheme.error),
          title: Text(l.uncheckedAskTitle(open)),
          content: Text(l.uncheckedAskBody),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l.pcCancel)),
            OutlinedButton(key: const ValueKey('unchecked-wip'), onPressed: () => Navigator.of(ctx).pop('wip'), child: Text(l.uncheckedAskWip)),
            FilledButton(key: const ValueKey('unchecked-save'), onPressed: () => Navigator.of(ctx).pop('save'), child: Text(l.uncheckedAskSave)),
          ],
        ),
      );
      if (!mounted || go == null) return;
      if (go == 'wip') return _saveWip();
    }
    final lines = [
      for (final r in _rows)
        if (!r.isBlank) r.toLine(PcStepKind.inquiry)
    ];
    if (lines.isEmpty) return pcToast(context, l.pcErrNoLines);
    // A name of no supplier found in the file: registered by itself (0306).
    if (_suppliers.isEmpty && _autoNew != null && await _registerAuto() == null) return;
    if (!mounted) return;
    if (_suppliers.isEmpty) return pcToast(context, l.pcNeedSupplier);
    setState(() => _saving = true);
    final repo = ref.read(procurementRepositoryProvider);
    final id = await pcRun(
        context,
        repo.createOrder(PcOrderDraft(
          orderId: _orderId,
          lines: lines,
          suppliers: [for (final s in _suppliers) (s.id, s.name, null)],
          warehouseId: _warehouseId,
          classCode: _cls.text.trim().isEmpty ? null : _cls.text.trim().toUpperCase(),
          wishDate: _wish ?? DateTime.now(),
          title: _title.text.trim().isEmpty ? null : _title.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          fileName: _file?.name ?? _keptFileName,
          at: _at,
          supplierDetect: {
            'file_name': _file?.name,
            ...?_guess?.toJson(),
            'picked': [
              for (final s in _suppliers) {'id': s.id, 'name': s.name, 'how': _how[s.id] ?? 'manual', 'found': _foundAs[s.id], if (_via[s.id] != null) 'via': _via[s.id]}
            ],
            'changed': _changed,
          },
        )));
    // What a person settled kept in the knowledge, for the next file (0272).
    if (id != null) await pcKeepFixes(repo, _rows);
    // A name close to the supplier's learnt as its short name (0306): the
    // next file by it is that supplier at once.
    if (id != null) {
      for (final s in _suppliers) {
        final f = _foundAs[s.id];
        if ((_via[s.id] ?? '').startsWith('similar_name') && f != null && f.isNotEmpty) await repo.supplierLearn(s.id, f);
      }
    }
    // What the one supplier asks, from its file (0275).
    if (id != null && _suppliers.length == 1) {
      await pcKeepPrices(repo, _rows,
          supplierId: _suppliers.single.id, supplierName: _suppliers.single.name, source: 'order', orderId: id, fileName: _file?.name);
    }
    if (id != null && _file != null && !_fromOwnSheet && !_fileKept) {
      // The wish list kept with the order (its 発注書, its next version);
      // one read from the order's own 発注表 is kept already.
      await repo.addDoc(PcDocOwner.order(id), 'order_sheet', _file!.name, _file!.bytes, title: l.pcWishListFile);
    }
    final run = _harness?.runId;
    if (id != null && run != null) {
      // harness²: the reading was taken; an edit of the rules that won it
      // becomes the rules' next version.
      final got = await ref.read(aiHarnessRepositoryProvider)
          .adopt(run, subjectId: id, corrections: _rows.where((r) => !r.isBlank && r.corrected).length);
      if (got case ApiSuccess(:final data) when data != null && mounted) pcToast(context, l.hxAdopted(data));
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (id == null) return;
    // The order's products looked up in the background, so its delivery
    // is matched against products already known (0253).
    pcStartPrep(ref, id, [
      for (final (i, x) in lines.indexed)
        if ((x.productCode ?? '').trim().isNotEmpty) (i + 1, x.productCode!, x.maker, x.name),
    ]);
    pcToast(context, l.prepStarted);
    ref.invalidate(pcOrdersProvider);
    ref.invalidate(pcDashboardProvider);
    if (widget.start != null) return Navigator.of(context).pop(AppRoutes.order(id));
    context.go(AppRoutes.order(id));
  }

  bool get _hasSupplier => _suppliers.isNotEmpty || _autoNew != null;

  bool get _ready => _rows.any((r) => !r.isBlank) && _hasSupplier && _warehouseId != null;

  /// What is open of the parts folded above the table.
  String? _panel;

  /// What to do next, said in one line.
  String _nextText(AppLocalizations l) {
    final noJan = _rows.where((r) => !r.isBlank && r.jan.text.trim().isEmpty).length;
    if (_rows.every((r) => r.isBlank)) return l.onNextRows;
    if (!_hasSupplier) return _unknown.isNotEmpty ? l.onNextUnknown(_unknown.first.name) : l.onNextSupplier;
    if (_warehouseId == null) return l.onNextWarehouse;
    if (noJan > 0) return l.onNextMissing(noJan);
    return l.onNextReady;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final suppliers = ref.watch(suppliersProvider).valueOrNull ?? const <Named>[];
    final warehouses = ref.watch(warehousesProvider).valueOrNull ?? const <Named>[];
    final total = _rows.fold<int>(0, (a, r) => a + (r.count ?? 0));
    final red = Theme.of(context).colorScheme.error, amber = Colors.amber.shade800;
    final small = Theme.of(context).textTheme.bodySmall;
    final steps = PcStepChips(key: const ValueKey('order-new-steps'), steps: [
          (l.orderStepFile, _file != null || _rows.isNotEmpty),
          (l.orderStepCheck, _rows.isNotEmpty),
          (l.orderStepSuppliers, _hasSupplier && _warehouseId != null),
          (l.orderStepSave, false),
        ]);
    final sheet = _OrderSheetCard(
          orderNo: _orderNo,
          sheet: _sheet,
          busy: _saving,
          onMake: _makeSheet,
          onOpen: _orderId == null ? null : _openSheet,
          onRead: _orderId == null ? null : _readSheet,
          onClose: _orderId == null ? null : _closeDraft,
        );
    final head = Wrap(spacing: 12, runSpacing: 12, children: [
            SizedBox(
              width: 560,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                InputDecorator(
                  decoration: InputDecoration(
                      labelText: l.pcSuppliersAsked, helperText: l.supHelp, helperMaxLines: 2, border: const OutlineInputBorder()),
                  child: Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    for (final s in _suppliers)
                      PopupMenuButton<Named>(
                        key: ValueKey('order-supplier-${s.id}'),
                        tooltip: l.supChange,
                        itemBuilder: (_) => [
                          for (final x in suppliers)
                            if (!_suppliers.contains(x)) PopupMenuItem(value: x, child: Text(x.name)),
                        ],
                        onSelected: (x) => _pick(x, instead: s),
                        child: InputChip(
                          avatar: Icon(
                              const {'file_name', 'file_content', 'auto_new'}.contains(_how[s.id]) ? Icons.auto_awesome : Icons.person_outline,
                              size: 16),
                          label: Text(s.name),
                          tooltip: switch ((_how[s.id], _via[s.id])) {
                            (_, 'similar_name' || 'similar_name_file') => l.suaSimilarTip(_foundAs[s.id] ?? '', s.name),
                            (_, 'similar_file') => l.suaSimilarFileTip(s.name),
                            ('file_name', _) => l.supFromFileName(_foundAs[s.id] ?? ''),
                            ('file_content', _) => l.supFromContent(_foundAs[s.id] ?? ''),
                            ('auto_new', _) => l.suaAutoTip,
                            ('new', _) => l.supNewOne,
                            _ => l.supManual,
                          },
                          onDeleted: () => _unpick(s),
                        ),
                      ),
                    if (_suppliers.isEmpty && _autoNew != null)
                      InputChip(
                        key: const ValueKey('order-supplier-auto'),
                        avatar: Icon(Icons.auto_awesome, size: 16, color: Colors.amber.shade800),
                        label: Text(l.suaAutoChip(_autoNew!.$1)),
                        tooltip: l.suaAutoTip,
                        onPressed: _renameAuto,
                        onDeleted: () => setState(() => _autoNew = null),
                      ),
                    PopupMenuButton<Object>(
                      key: const ValueKey('order-supplier-add'),
                      tooltip: l.pcAddSupplier,
                      itemBuilder: (_) => [
                        for (final s in suppliers)
                          if (!_suppliers.contains(s) && !s.name.startsWith('未確認')) PopupMenuItem<Object>(value: s, child: Text(s.name)),
                        const PopupMenuDivider(),
                        PopupMenuItem<Object>(value: 'new', child: Text(l.supNew)),
                      ],
                      onSelected: (v) => v is Named ? _pick(v) : _register(''),
                      child: Chip(avatar: const Icon(Icons.add, size: 18), label: Text(l.pcAddSupplier)),
                    ),
                  ]),
                ),
                if (_suppliers.isEmpty && _autoNew != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _AutoSupplier(
                      key: const ValueKey('order-supplier-auto-card'),
                      name: _autoNew!.$1,
                      similar: _guess?.similar ?? const [],
                      suppliers: [
                        for (final x in suppliers)
                          if (!x.name.startsWith('未確認')) x
                      ],
                      onRename: _renameAuto,
                      onLink: (s) => _link(_autoNew?.$2 ?? _autoNew!.$1, s),
                      onNoAuto: () => setState(() => _autoNew = null),
                    ),
                  ),
                for (final u in _unknown)
                  // The full name read inside the file goes with the name in
                  // the file's name: one question, not two. Registered by
                  // itself on saving (0306): not asked.
                  if (_autoNew == null && !(u.source == 'file_content' && _unknown.any((x) => x.source == 'file_name')))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _UnknownSupplier(
                        key: ValueKey('order-supplier-unknown-${u.name}'),
                        found: u,
                        full: _unknown.where((x) => x.source == 'file_content').firstOrNull?.name,
                        suppliers: [
                          for (final x in suppliers)
                            if (!x.name.startsWith('未確認')) x
                        ],
                        onRegister: (full) => _register(u.name, full: full),
                        onLink: (s) => _link(u.name, s),
                      ),
                    ),
              ]),
            ),
            SizedBox(
              width: 240,
              child: DropdownButtonFormField<int>(
                key: ValueKey('order-warehouse-$_warehouseId'),
                initialValue: _warehouseId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.pcWarehouse, border: const OutlineInputBorder()),
                items: [for (final w in warehouses) DropdownMenuItem(value: w.id, child: Text(w.name, overflow: TextOverflow.ellipsis))],
                onChanged: (v) => setState(() => _warehouseId = v),
              ),
            ),
            SizedBox(
              width: 160,
              child: TextField(
                key: const ValueKey('order-class'),
                controller: _cls,
                decoration: InputDecoration(labelText: l.pcClassCode, helperText: l.pcClassCodeHelp, border: const OutlineInputBorder()),
              ),
            ),
            SizedBox(
              width: 200,
              child: InputDecorator(
                decoration: InputDecoration(
                    labelText: l.pcWishDate,
                    helperText: _wishFrom == null ? l.pcWishDateHelp : pcOrderDayFromName(l, _wishFrom!),
                    helperMaxLines: 2,
                    border: const OutlineInputBorder()),
                child: InkWell(
                  onTap: () async {
                    final d = await pickDay(context, _wish);
                    if (d != null) {
                      setState(() {
                        _wish = d;
                        _wishFrom = null;
                      });
                    }
                  },
                  child: Text(fmtDay(_wish), key: const ValueKey('order-wish')),
                ),
              ),
            ),
            SizedBox(
              width: 220,
              child: InputDecorator(
                decoration: InputDecoration(labelText: l.pcSentAt, border: const OutlineInputBorder()),
                child: InkWell(
                  onTap: () async {
                    final d = await pickDayTime(context, _at);
                    if (d != null) setState(() => _at = d);
                  },
                  child: Text(fmtAt(_at)),
                ),
              ),
            ),
            SizedBox(
              width: 360,
              child: TextField(controller: _title, decoration: InputDecoration(labelText: l.pcTitle, border: const OutlineInputBorder())),
            ),
            SizedBox(
              width: 420,
              child: TextField(controller: _note, decoration: InputDecoration(labelText: l.pcNote, border: const OutlineInputBorder())),
            ),
          ]);
    final search = PcCodeSearchPanel(key: _searchKey, onPick: _addHit);
    final actions = Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
              key: const ValueKey('order-fill'),
              onPressed: _rows.isEmpty ? null : _fill,
              icon: const Icon(Icons.auto_fix_high),
              label: Text(l.fillMissing),
            ),
            MenuButton(key: const ValueKey('order-read-menu'), label: l.mnReadFile, icon: Icons.upload_file, actions: [
              MenuAction(l.mnFromPc, _read, icon: Icons.upload_file, key: const ValueKey('order-read')),
              MenuAction(l.pcReadFromDocs, () => _read(fromDocs: true), icon: Icons.folder_open_outlined, key: const ValueKey('order-read-doc')),
            ]),
            MenuButton(key: const ValueKey('order-more'), tooltip: l.mnMore, actions: [
              MenuAction(l.pcAddRow, () => setState(() => _rows.add(PcEditRow(const PcLine()))), icon: Icons.add, key: const ValueKey('order-add-row')),
              MenuAction(l.saveCompleted, _rows.isEmpty ? null : _saveCompleted, icon: Icons.file_download_outlined, key: const ValueKey('order-save-completed')),
              // 読み取りと確認の結果 (0279): what was read and found, to show someone.
              MenuAction(l.ckrButton, _rows.isEmpty ? null : () => pcSaveCheckReport(l, _rows, fileName: _file?.name ?? _keptFileName),
                  icon: Icons.fact_check_outlined, key: const ValueKey('order-save-check')),
            ]),
          ]);
    Future<void> dropped(String name, Uint8List bytes) async {
      final got = await pcReadBytes(context, ref, PcStepKind.inquiry, name, bytes);
      if (got != null && mounted) await _apply(got);
    }

    final unread = _file?.read.unreadRows ?? _keptUnread;
    final toCheck = _rows.where((r) => r.needsCheck).length + unread.length;
    final noName = _rows.where(pcNoName).length;
    final fileName = _file?.name ?? _keptFileName;
    final warehouse = warehouses.where((w) => w.id == _warehouseId).firstOrNull;
    void show(int i) => pcShowRow(_rowsCtl, i, _rows.length);
    final withRows = FileDropTarget(
      key: const ValueKey('order-drop'),
      onFile: dropped,
      child: TableFirst(
        title: '${l.pcLines} (${_rows.length}) · ${l.pcColWished} ${fmtQty(total)}',
        trailing: actions,
        note: _NextHint(text: _nextText(l), ready: _ready, onSave: _saving ? null : _save),
        open: _panel,
        onOpen: (v) => setState(() => _panel = v),
        items: [
          FoldItem(
              'head',
              [
                _suppliers.isNotEmpty ? _suppliers.map((x) => x.name).join('、') : (_autoNew?.$1 ?? l.fdNoSupplier),
                warehouse?.name ?? l.fdNoWarehouse,
                if (_wish != null) fmtDay(_wish),
              ].join(' · '),
              Icons.assignment_outlined,
              head,
              color: !_hasSupplier || _warehouseId == null ? red : (_suppliers.isEmpty || _unknown.isNotEmpty ? amber : null)),
          if (toCheck > 0)
            FoldItem('check', l.fdCheck('$toCheck'), Icons.error_outline, PcUnfinishedCard(rows: _rows, unread: unread, onShow: show),
                color: red),
          // 商品名が見つからなかった行: shown for reference, not as an error.
          if (noName > 0)
            FoldItem('no-name', l.fdNoName('$noName'), Icons.info_outline, PcNoNameCard(rows: _rows, onShow: show), color: pcFixColor),
          FoldItem('search', l.codeSearchTitle, Icons.manage_search, search),
          FoldItem('sheet', l.fdSheet, Icons.edit_document, sheet),
          if (_harness != null) FoldItem('ai', l.fdAi, Icons.auto_fix_high, AiHarnessBar(info: _harness!)),
          if (fileName != null) FoldItem('file', l.fdFile, Icons.description_outlined, Text(l.pcFromFile(fileName), style: small)),
          FoldItem('flow', l.fdFlow, Icons.route_outlined,
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [steps, const SizedBox(height: 8), const PcFlowGuide(expanded: false, current: 1)])),
        ],
        table: PcLinesEditor(
            rows: _rows,
            kind: PcStepKind.inquiry,
            lazy: true,
            rowsController: _rowsCtl,
            onChanged: () => setState(() {}),
            onRecheck: (r) => pcRecheckRow(context, ref.read(procurementRepositoryProvider), _rows, r)),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.pcNewInquiry),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => widget.start != null ? Navigator.of(context).pop() : context.go(AppRoutes.orders)),
        actions: [
          // 一時保存: to come back and finish (rows not yet shown right too).
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OutlinedButton.icon(
              key: const ValueKey('order-wip'),
              onPressed: _saving || _rows.isEmpty ? null : _saveWip,
              icon: const Icon(Icons.save_outlined),
              label: Text(l.wipSave),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              key: const ValueKey('order-save'),
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send_outlined),
              label: Text(l.pcSaveInquiry),
            ),
          ),
        ],
      ),
      // Nothing to show yet: how to begin. From the first row on, the table.
      body: _rows.isNotEmpty ? withRows : ListView(padding: const EdgeInsets.all(16), children: [
        const PcFlowGuide(expanded: false, current: 1),
        const SizedBox(height: 12),
        steps,
        const SizedBox(height: 12),
        sheet,
        const SizedBox(height: 12),
        if (_file == null && _rows.isEmpty)
          _StartCard(
            onRead: _read,
            onReadDoc: () => _read(fromDocs: true),
            onSearch: () {
              final c = _searchKey.currentContext;
              if (c != null) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 300));
            },
            onRow: () => setState(() => _rows.add(PcEditRow(const PcLine()))),
          )
        else
          _NextHint(text: _nextText(l), ready: _ready, onSave: _saving ? null : _save),
        if (_harness != null) ...[
          const SizedBox(height: 12),
          AiHarnessBar(info: _harness!),
        ],
        const SizedBox(height: 12),
        PcSection(
          title: l.pcCaseHeader,
          child: head,
        ),
        const SizedBox(height: 16),
        PcSection(
            key: const ValueKey('code-search-section'),
            title: l.codeSearchTitle,
            child: search),
        const SizedBox(height: 16),
        FileDropTarget(
          key: const ValueKey('order-drop'),
          onFile: dropped,
          child: PcSection(
          title: '${l.pcLines} (${_rows.length}) · ${l.pcColWished} ${fmtQty(total)}',
          trailing: actions,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_file != null || _keptFileName != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(l.pcFromFile(_file?.name ?? _keptFileName!), style: Theme.of(context).textTheme.bodySmall),
              ),
            Padding(padding: const EdgeInsets.all(12), child: Text(l.pcLinesEmptyHint)),
          ]),
        ),
        )
      ]),
    );
  }
}

/// 発注の始め方: with a file (read by the AI) or without one (found by 品番
/// and made here).
class _StartCard extends StatelessWidget {
  const _StartCard({required this.onRead, required this.onReadDoc, required this.onSearch, required this.onRow});

  final VoidCallback onRead;

  /// The file from 書類 (one made or edited in ONLYOFFICE).
  final VoidCallback onReadDoc;
  final VoidCallback onSearch;
  final VoidCallback onRow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    Widget way(IconData icon, String title, String body, List<Widget> actions, Key key) => SizedBox(
          width: 460,
          child: Card(
            key: key,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(icon, color: t.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(title, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                ]),
                const SizedBox(height: 8),
                Text(body, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ]),
            ),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.onStartTitle, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Wrap(spacing: 12, runSpacing: 12, children: [
        way(
            Icons.upload_file,
            l.onStartFileTitle,
            l.onStartFileBody,
            [
              FilledButton.icon(
                  key: const ValueKey('start-read'), onPressed: onRead, icon: const Icon(Icons.upload_file), label: Text(l.onStartFileBtn)),
              FilledButton.tonalIcon(
                  key: const ValueKey('start-read-doc'),
                  onPressed: onReadDoc,
                  icon: const Icon(Icons.folder_open_outlined),
                  label: Text(l.pcReadFromDocs)),
            ],
            const ValueKey('start-file')),
        way(
            Icons.manage_search,
            l.onStartMakeTitle,
            l.onStartMakeBody,
            [
              FilledButton.tonalIcon(
                  key: const ValueKey('start-search'),
                  onPressed: onSearch,
                  icon: const Icon(Icons.manage_search),
                  label: Text(l.onStartMakeBtn)),
              TextButton.icon(
                  key: const ValueKey('start-row'), onPressed: onRow, icon: const Icon(Icons.add), label: Text(l.onStartRowBtn)),
            ],
            const ValueKey('start-make')),
      ]),
    ]);
  }
}

/// 次は…: the one thing to do next, and the save button once all is there.
class _NextHint extends StatelessWidget {
  const _NextHint({required this.text, required this.ready, required this.onSave});

  final String text;
  final bool ready;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = AppLocalizations.of(context);
    // A yellow hand pointing at what to do next, the block set in a little.
    return Container(
      key: const ValueKey('order-next-hint'),
      margin: const EdgeInsets.only(left: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        border: const Border(left: BorderSide(color: pcNowColor, width: 4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        ready
            ? const Icon(Icons.check_circle_outline, color: pcNowColor)
            : const RotatedBox(quarterTurns: 1, child: Icon(Icons.pan_tool_alt, color: pcNowColor, size: 28)),
        const SizedBox(width: 16),
        Expanded(child: Text(text)),
        if (ready) ...[
          const SizedBox(width: 12),
          FilledButton.icon(
              key: const ValueKey('order-next-save'),
              onPressed: onSave,
              icon: const Icon(Icons.send_outlined),
              label: Text(l.pcSaveInquiry)),
        ],
      ]),
    );
  }
}

/// A name the file gave for its supplier that is no supplier yet (0306): it
/// is registered by itself when the order is saved. Its name put right, a
/// supplier whose orders look like the file chosen instead, one there is
/// linked, or not registered by itself.
class _AutoSupplier extends StatelessWidget {
  const _AutoSupplier(
      {super.key,
      required this.name,
      required this.similar,
      required this.suppliers,
      required this.onRename,
      required this.onLink,
      required this.onNoAuto});

  final String name;
  final List<PcSupplierLike> similar;
  final List<Named> suppliers;
  final VoidCallback onRename;
  final void Function(Named s) onLink;
  final VoidCallback onNoAuto;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final amber = Colors.amber.shade800;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.10), border: Border.all(color: amber), borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.auto_awesome, size: 18, color: amber),
          const SizedBox(width: 8),
          Expanded(child: Text(l.suaAutoText(name), style: t.textTheme.bodyMedium)),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final x in similar)
            ActionChip(
              key: ValueKey('supplier-like-${x.id}'),
              avatar: Icon(Icons.compare_arrows, size: 18, color: t.colorScheme.primary),
              label: Text(l.suaLike(x.name, '${x.same}', '${x.total}')),
              onPressed: () => onLink(suppliers.where((s) => s.id == x.id).firstOrNull ?? Named(x.id, x.name)),
            ),
          if (suppliers.isNotEmpty)
            PopupMenuButton<Named>(
              key: const ValueKey('supplier-link'),
              tooltip: l.supLink,
              itemBuilder: (_) => [for (final s in suppliers) PopupMenuItem(value: s, child: Text(s.name))],
              onSelected: onLink,
              child: Chip(avatar: const Icon(Icons.link, size: 18), label: Text(l.supLink)),
            ),
          MenuButton(key: const ValueKey('supplier-auto-more'), tooltip: l.mnMore, actions: [
            MenuAction(l.suaRename, onRename, icon: Icons.edit_outlined, key: const ValueKey('supplier-auto-rename')),
            MenuAction(l.suaNoAuto, onNoAuto, icon: Icons.block, key: const ValueKey('supplier-no-auto')),
          ]),
        ]),
      ]),
    );
  }
}

/// A name the file gave for its supplier that is not a supplier yet: to
/// register it, or link it to one there is.
class _UnknownSupplier extends StatelessWidget {
  const _UnknownSupplier(
      {super.key, required this.found, required this.full, required this.suppliers, required this.onRegister, required this.onLink});

  final PcFoundName found;

  /// The full name read inside the file, when there is one.
  final String? full;
  final List<Named> suppliers;
  final void Function(String? full) onRegister;
  final void Function(Named s) onLink;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: t.colorScheme.tertiaryContainer.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_awesome, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(found.source == 'file_name' ? l.supUnknownName(found.name) : l.supUnknownContent(found.name)),
          ),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.tonalIcon(
            key: const ValueKey('supplier-register'),
            onPressed: () => onRegister(full != null && full != found.name ? full : null),
            icon: const Icon(Icons.person_add_alt),
            label: Text(l.supRegister(full != null && full != found.name ? full! : found.name)),
          ),
          if (suppliers.isNotEmpty)
            PopupMenuButton<Named>(
              key: const ValueKey('supplier-link'),
              tooltip: l.supLink,
              itemBuilder: (_) => [for (final s in suppliers) PopupMenuItem(value: s, child: Text(s.name))],
              onSelected: onLink,
              child: Chip(avatar: const Icon(Icons.link, size: 18), label: Text(l.supLink)),
            ),
        ]),
      ]),
    );
  }
}

/// A supplier registered: its name (as written officially) and the short
/// name it goes by in files.
class _RegisterDialog extends StatefulWidget {
  const _RegisterDialog({required this.name, required this.alias});

  final String name;
  final String alias;

  @override
  State<_RegisterDialog> createState() => _RegisterDialogState();
}

class _RegisterDialogState extends State<_RegisterDialog> {
  late final _name = TextEditingController(text: widget.name);
  late final _alias = TextEditingController(text: widget.alias == widget.name ? '' : widget.alias);

  @override
  void dispose() {
    _name.dispose();
    _alias.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.supRegisterTitle),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            key: const ValueKey('supplier-register-name'),
            controller: _name,
            autofocus: true,
            decoration:
                InputDecoration(labelText: l.supRegisterName, helperText: l.supRegisterNameHelp, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('supplier-register-alias'),
            controller: _alias,
            decoration:
                InputDecoration(labelText: l.supRegisterAlias, helperText: l.supRegisterAliasHelp, border: const OutlineInputBorder()),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.pcCancel)),
        FilledButton(
          key: const ValueKey('supplier-register-ok'),
          onPressed: () {
            final n = _name.text.trim();
            if (n.isEmpty) return;
            Navigator.of(context).pop((n, _alias.text.trim().isEmpty ? null : _alias.text.trim()));
          },
          child: Text(l.pcSave),
        ),
      ],
    );
  }
}

/// この注文の発注表 (0265): the order made first — its number, 作成中 — and
/// its own 発注表 made, opened and read back in ONLYOFFICE. Before the order
/// is made: what that means, and the button that makes it.
class _OrderSheetCard extends StatelessWidget {
  const _OrderSheetCard(
      {required this.orderNo, required this.sheet, required this.busy, required this.onMake, this.onOpen, this.onRead, this.onClose});

  final String? orderNo;
  final PcDoc? sheet;
  final bool busy;
  final VoidCallback onMake;
  final VoidCallback? onOpen;
  final VoidCallback? onRead;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final s = sheet;
    return PcSection(
      key: const ValueKey('order-sheet-card'),
      title: l.ordSheetTitle,
      trailing: orderNo == null
          ? null
          : Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(orderNo!, key: const ValueKey('order-instance-no'), style: const TextStyle(fontWeight: FontWeight.w700)),
              StatusPill(tone: StatusTone.warning, label: l.ordDraft, dense: true),
            ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(orderNo == null ? l.ordSheetIntro : (s == null ? l.ordSheetNone : l.ordSheetLatest(s.version, fmtAt(s.at.toLocal()))),
            style: t.textTheme.bodyMedium),
        if (s != null) ...[
          const SizedBox(height: 4),
          Text(l.ordSheetHelp, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (orderNo == null)
            FilledButton.icon(
                key: const ValueKey('order-start-sheet'),
                onPressed: busy ? null : onMake,
                icon: const Icon(Icons.post_add),
                label: Text(l.ordStartSheet))
          else if (s == null)
            FilledButton.icon(
                key: const ValueKey('order-make-sheet'), onPressed: busy ? null : onMake, icon: const Icon(Icons.post_add), label: Text(l.ordMakeSheet))
          else ...[
            FilledButton.tonalIcon(
                key: const ValueKey('order-open-sheet'),
                onPressed: busy ? null : onOpen,
                icon: const Icon(Icons.edit_document),
                label: Text(l.ordOpenSheet)),
            FilledButton.icon(
                key: const ValueKey('order-read-sheet'),
                onPressed: busy ? null : onRead,
                icon: const Icon(Icons.download_done),
                label: Text(l.ordReadSheet)),
          ],
          if (orderNo != null)
            MenuButton(key: const ValueKey('order-draft-more'), tooltip: l.mnMore, actions: [
              MenuAction(l.ordDraftClose, busy ? null : onClose, icon: Icons.close, key: const ValueKey('order-draft-close')),
            ]),
        ]),
      ]),
    );
  }
}
