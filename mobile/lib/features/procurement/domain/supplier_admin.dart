/// 仕入先の統合・分離 (0306): what the screen of suppliers shows.
library;

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
int? _intOr(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
DateTime? _day(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<String> _strings(Object? v) => [for (final x in (v is List ? v : const [])) if (x != null) '$x'];

/// A supplier like another by name (0..1).
typedef PcSupplierAlike = ({int id, String name, double sim});

/// A supplier with what is its: orders, cases, 請求書, the short names it goes
/// by, whether a file registered it by itself, the one it was made part of.
class PcSupplierRow {
  const PcSupplierRow({
    required this.id,
    required this.name,
    this.active = true,
    this.aliases = const [],
    this.autoFile,
    this.autoFound,
    this.notes,
    this.mergedInto,
    this.mergedIntoName,
    this.cases = 0,
    this.orders = 0,
    this.bills = 0,
    this.lastAt,
    this.files = const [],
    this.alike = const [],
    this.regNo,
  });

  final int id;
  final String name;
  final bool active;
  final List<String> aliases;

  /// Registered by itself from a file: the file, and the name found in it.
  final String? autoFile;
  final String? autoFound;
  final String? notes;
  final int? mergedInto;
  final String? mergedIntoName;
  final int cases;
  final int orders;
  final int bills;
  final DateTime? lastAt;
  final List<String> files;
  final List<PcSupplierAlike> alike;

  /// 適格請求書の登録番号 (T + 13 digits, 0312).
  final String? regNo;

  bool get auto => autoFound != null || autoFile != null;

  factory PcSupplierRow.fromJson(Map<String, dynamic> j) {
    final a = j['auto_from'] is Map ? (j['auto_from'] as Map) : null;
    return PcSupplierRow(
      id: _int(j['id']),
      name: '${j['name'] ?? ''}',
      active: j['status'] == null || j['status'] == 'active',
      aliases: _strings(j['aliases']),
      autoFile: a?['file_name']?.toString(),
      autoFound: a?['found']?.toString(),
      notes: j['notes']?.toString(),
      mergedInto: _intOr(j['merged_into']),
      mergedIntoName: j['merged_into_name']?.toString(),
      cases: _int(j['cases']),
      orders: _int(j['orders']),
      bills: _int(j['bills']),
      lastAt: _day(j['last_at']),
      regNo: j['registration_number']?.toString(),
      files: _strings(j['files']),
      alike: [
        for (final x in (j['alike'] is List ? j['alike'] as List : const []))
          if (x is Map && x['id'] != null)
            (id: _int(x['id']), name: '${x['name'] ?? ''}', sim: (x['sim'] as num?)?.toDouble() ?? 0),
      ],
    );
  }
}

/// One 統合 or 分離 done: from which supplier to which, what moved, whether
/// it was undone.
class PcSupplierChange {
  const PcSupplierChange({
    required this.id,
    required this.split,
    required this.fromId,
    required this.intoId,
    required this.fromName,
    required this.intoName,
    this.moved = 0,
    this.kept = 0,
    this.cases = 0,
    this.aliases = const [],
    this.note,
    this.at,
    this.by,
    this.undoneAt,
  });

  final int id;
  final bool split;
  final int fromId;
  final int intoId;
  final String fromName;
  final String intoName;
  final int moved;
  final int kept;
  final int cases;
  final List<String> aliases;
  final String? note;
  final DateTime? at;
  final String? by;
  final DateTime? undoneAt;

  factory PcSupplierChange.fromJson(Map<String, dynamic> j) => PcSupplierChange(
        id: _int(j['id']),
        split: j['kind'] == 'split',
        fromId: _int(j['from_id']),
        intoId: _int(j['into_id']),
        fromName: '${j['from_name'] ?? ''}',
        intoName: '${j['into_name'] ?? ''}',
        moved: _int(j['moved']),
        kept: _int(j['kept']),
        cases: _int(j['cases']),
        aliases: _strings(j['aliases']),
        note: j['note']?.toString(),
        at: _day(j['created_at']),
        by: j['by']?.toString(),
        undoneAt: _day(j['undone_at']),
      );
}

/// One of a supplier's orders (its cases with it), to choose for 分離.
class PcSupplierOrder {
  const PcSupplierOrder(
      {this.orderId, this.orderNo, this.fileName, this.title, this.wishDate, this.caseIds = const [], this.caseNos = const [], this.lines = 0, this.found});

  final int? orderId;
  final String? orderNo;
  final String? fileName;
  final String? title;
  final DateTime? wishDate;
  final List<int> caseIds;
  final List<String> caseNos;
  final int lines;

  /// The name the file gave for the supplier when it was saved.
  final String? found;

  String get label => [orderNo ?? (caseNos.isEmpty ? '' : caseNos.first), title ?? fileName ?? ''].where((x) => x.isNotEmpty).join(' · ');

  factory PcSupplierOrder.fromJson(Map<String, dynamic> j) => PcSupplierOrder(
        orderId: _intOr(j['order_id']),
        orderNo: j['order_no']?.toString(),
        fileName: j['file_name']?.toString(),
        title: j['title']?.toString(),
        wishDate: _day(j['wish_date']),
        caseIds: [for (final x in (j['case_ids'] is List ? j['case_ids'] as List : const [])) _int(x)],
        caseNos: _strings(j['case_nos']),
        lines: _int(j['lines']),
        found: (j['found']?.toString() ?? '').isEmpty ? null : j['found'].toString(),
      );
}
