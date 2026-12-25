import 'package:equatable/equatable.dart';
import '../../procurement/domain/units.dart';

import '../../packing_ai/domain/packing_ai.dart' show PkReview;

String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
DateTime? _at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<Map<String, dynamic>> _list(Object? v) => [for (final e in (v is List ? v : const [])) if (e is Map) e.cast<String, dynamic>()];
Map<String, dynamic> _map(Object? v) => v is Map ? v.cast<String, dynamic>() : const {};

/// The invoice's terms (0249), by their keys on the server.
class IvHeader extends Equatable {
  const IvHeader([this.values = const {}]);

  static const keys = ['invoice_no', 'invoice_date', 'currency', 'incoterms', 'payment_terms', 'origin', 'shipper', 'consignee', 'marks', 'remarks'];

  final Map<String, String?> values;

  String? operator [](String k) => values[k];
  String? get currency => values['currency'];

  factory IvHeader.fromJson(Map<String, dynamic> j) => IvHeader({for (final k in keys) k: _s(j[k])});

  Map<String, dynamic> toJson() => {for (final k in keys) k: values[k]};

  bool get isEmpty => values.values.every((v) => v == null);

  @override
  List<Object?> get props => [for (final k in keys) values[k]];
}

/// One line of a shipment (what goes in) or of an invoice (what came out).
class IvLine extends Equatable {
  const IvLine({
    this.lineNo,
    this.code,
    this.jan,
    this.name,
    this.maker,
    this.nameEn,
    this.descriptionEn,
    this.hsCode,
    this.origin,
    this.qty,
    this.unit,
    this.unitPrice,
    this.amount,
    this.weightG,
    this.netKg,
    this.pallets,
    this.classCode,
    this.reason,
  });

  final int? lineNo;
  final String? code;
  final String? jan;
  final String? name;
  final String? maker;

  /// The English name the system has for it (what goes in).
  final String? nameEn;
  final String? descriptionEn;
  final String? hsCode;
  final String? origin;
  final double? qty;
  final String? unit;
  final double? unitPrice;
  final double? amount;
  final double? weightG;
  final double? netKg;
  final String? pallets;
  final String? classCode;

  /// What the AI went by.
  final String? reason;

  String get label => code ?? name ?? descriptionEn ?? jan ?? (lineNo == null ? '—' : '#$lineNo');

  factory IvLine.fromJson(Map<String, dynamic> j) => IvLine(
        lineNo: _i(j['line_no']),
        code: _s(j['product_code']),
        jan: _s(j['jan_code']),
        name: _s(j['name']),
        maker: _s(j['maker']),
        nameEn: _s(j['name_en']),
        descriptionEn: _s(j['description_en']),
        hsCode: _s(j['hs_code']),
        origin: _s(j['origin']),
        qty: _d(j['qty']),
        unit: _s(j['unit']) == null ? null : unitWord(_s(j['unit'])!),
        unitPrice: _d(j['unit_price']),
        amount: _d(j['amount']),
        weightG: _d(j['weight_g']),
        netKg: _d(j['net_kg']),
        pallets: _s(j['pallets']),
        classCode: _s(j['class_code']),
        reason: _s(j['reason']),
      );

  Map<String, dynamic> toJson() => {
        'line_no': lineNo,
        'product_code': code,
        'jan_code': jan,
        'name': name,
        'maker': maker,
        'name_en': nameEn,
        'description_en': descriptionEn,
        'hs_code': hsCode,
        'origin': origin,
        'qty': qty,
        'unit': unit,
        'unit_price': unitPrice,
        'amount': amount,
        'weight_g': weightG,
        'net_kg': netKg,
        'pallets': pallets,
        'class_code': classCode,
      };

  @override
  List<Object?> get props => [lineNo, code, jan, name, maker, nameEn, descriptionEn, hsCode, origin, qty, unit, unitPrice, amount, weightG,
        netKg, pallets, classCode, reason];
}

/// An invoice as read: its terms and its lines.
typedef IvInvoice = ({IvHeader header, List<IvLine> lines});

/// A past packing list kept with the invoice made for it.
class IvExample extends Equatable {
  const IvExample({
    required this.id,
    required this.title,
    this.note,
    this.source = 'upload',
    this.packingFileName,
    this.packingPath,
    this.invoiceFileName,
    this.invoicePath,
    this.sourceCount = 0,
    this.invoiceCount = 0,
    this.currency,
    this.incoterms,
    this.at,
  });

  final int id;
  final String title;
  final String? note;
  final String source;
  final String? packingFileName;
  final String? packingPath;
  final String? invoiceFileName;
  final String? invoicePath;
  final int sourceCount;
  final int invoiceCount;
  final String? currency;
  final String? incoterms;
  final DateTime? at;

  factory IvExample.fromJson(Map<String, dynamic> j) => IvExample(
        id: _i(j['id']) ?? 0,
        title: _s(j['title']) ?? '',
        note: _s(j['note']),
        source: _s(j['source']) ?? 'upload',
        packingFileName: _s(j['packing_file_name']),
        packingPath: _s(j['packing_path']),
        invoiceFileName: _s(j['invoice_file_name']),
        invoicePath: _s(j['invoice_path']),
        sourceCount: _i(j['source_count']) ?? 0,
        invoiceCount: _i(j['invoice_count']) ?? 0,
        currency: _s(j['currency']),
        incoterms: _s(j['incoterms']),
        at: _at(j['created_at']),
      );

  @override
  List<Object?> get props => [id, title, note, source, packingFileName, packingPath, invoiceFileName, invoicePath, sourceCount, invoiceCount,
        currency, incoterms, at];
}

/// One thing a person changed: a field of a product, a term of the
/// invoice, a product added or left out.
class IvChange extends Equatable {
  const IvChange({required this.kind, required this.label, this.field, this.proposed, this.taken});

  /// field, header, added, removed.
  final String kind;
  final String label;
  final String? field;
  final String? proposed;
  final String? taken;

  factory IvChange.fromJson(Map<String, dynamic> j) => IvChange(
      kind: _s(j['kind']) ?? 'field', label: _s(j['label']) ?? '', field: _s(j['field']), proposed: _s(j['proposed']), taken: _s(j['final']));

  @override
  List<Object?> get props => [kind, label, field, proposed, taken];
}

class IvDiff extends Equatable {
  const IvDiff({this.changes = const [], this.same = 0, this.linesProposed = 0, this.linesTaken = 0});

  final List<IvChange> changes;
  final int same;
  final int linesProposed;
  final int linesTaken;

  factory IvDiff.fromJson(Map<String, dynamic> j) => IvDiff(
        changes: [for (final e in _list(j['changes'])) IvChange.fromJson(e)],
        same: _i(j['same']) ?? 0,
        linesProposed: _i(j['lines_proposed']) ?? 0,
        linesTaken: _i(j['lines_final']) ?? 0,
      );

  @override
  List<Object?> get props => [changes, same, linesProposed, linesTaken];
}

/// The AI's proposal of an invoice, and what became of it.
class IvProposal extends Equatable {
  const IvProposal({
    required this.id,
    required this.title,
    this.status = 'proposed',
    this.shipmentId,
    this.shipNo,
    this.packingFileName,
    this.inputLines = const [],
    this.constraints,
    this.header = const IvHeader(),
    this.lines = const [],
    this.warnings = const [],
    this.rationale,
    this.rulesVersion,
    this.exampleIds = const [],
    this.takenHeader,
    this.takenLines = const [],
    this.finalFileName,
    this.diff,
    this.review,
    this.newRulesVersion,
    this.knowledgeCount,
    this.at,
    this.lineCount = 0,
    this.listTotal,
    this.listCurrency,
    this.changed = false,
  });

  final int id;
  final String title;
  final String status;
  final int? shipmentId;
  final String? shipNo;
  final String? packingFileName;
  final List<IvLine> inputLines;
  final String? constraints;
  final IvHeader header;
  final List<IvLine> lines;
  final List<String> warnings;
  final String? rationale;
  final int? rulesVersion;
  final List<int> exampleIds;
  final IvHeader? takenHeader;
  final List<IvLine> takenLines;
  final String? finalFileName;
  final IvDiff? diff;
  final PkReview? review;
  final int? newRulesVersion;

  /// How many products went into the product knowledge when it was taken.
  final int? knowledgeCount;
  final DateTime? at;

  /// For the list.
  final int lineCount;
  final double? listTotal;
  final String? listCurrency;
  final bool changed;

  double get total => lines.fold<double>(0, (a, x) => a + (x.amount ?? 0));
  double get netKg => lines.fold<double>(0, (a, x) => a + (x.netKg ?? 0));
  double get qty => lines.fold<double>(0, (a, x) => a + (x.qty ?? 0));

  factory IvProposal.fromJson(Map<String, dynamic> j) {
    final p = _map(j['proposal']);
    final f = j['final'] is Map ? _map(j['final']) : null;
    return IvProposal(
      id: _i(j['id']) ?? 0,
      title: _s(j['title']) ?? '',
      status: _s(j['status']) ?? 'proposed',
      shipmentId: _i(j['shipment_id']),
      shipNo: _s(j['ship_no']),
      packingFileName: _s(j['packing_file_name']),
      inputLines: [for (final e in _list(j['input_lines'])) IvLine.fromJson(e)],
      constraints: _s(j['constraints']),
      header: IvHeader.fromJson(_map(p['header'])),
      lines: [for (final e in _list(p['lines'])) IvLine.fromJson(e)],
      warnings: [for (final x in (p['warnings'] is List ? p['warnings'] as List : const [])) '$x'],
      rationale: _s(j['rationale']),
      rulesVersion: _i(j['rules_version']),
      exampleIds: [for (final x in (j['example_ids'] is List ? j['example_ids'] as List : const [])) if (_i(x) != null) _i(x)!],
      takenHeader: f == null ? null : IvHeader.fromJson(_map(f['header'])),
      takenLines: [for (final e in _list(f?['lines'])) IvLine.fromJson(e)],
      finalFileName: _s(j['final_file_name']),
      diff: j['diff'] is Map ? IvDiff.fromJson(_map(j['diff'])) : null,
      review: j['review'] is Map ? PkReview.fromJson(_map(j['review'])) : null,
      newRulesVersion: _i(j['new_rules_version']),
      knowledgeCount: _i(j['knowledge_count']),
      at: _at(j['created_at']),
      lineCount: _i(j['line_count']) ?? _list(p['lines']).length,
      listTotal: _d(j['total']),
      listCurrency: _s(j['currency']),
      changed: j['changed'] == true || f != null,
    );
  }

  @override
  List<Object?> get props => [id, title, status, shipmentId, shipNo, packingFileName, inputLines, constraints, header, lines, warnings,
        rationale, rulesVersion, exampleIds, takenHeader, takenLines, finalFileName, diff, review, newRulesVersion, knowledgeCount, at, lineCount, listTotal,
        listCurrency, changed];
}

/// What a decision gave back.
typedef IvDecision = ({IvDiff? diff, PkReview? review, int? rulesVersion});
