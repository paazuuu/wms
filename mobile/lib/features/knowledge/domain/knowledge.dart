import 'package:equatable/equatable.dart';

String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
DateTime? _at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();

String knNum(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// What the system knows of one product, by its 品番 (and maker) — 0246.
class KnowledgeEntry extends Equatable {
  const KnowledgeEntry({
    this.id,
    required this.code,
    this.maker,
    this.jan,
    this.name,
    this.nameEn,
    this.hsCode,
    this.origin,
    this.weightG,
    this.widthMm,
    this.depthMm,
    this.heightMm,
    this.sizeText,
    this.source,
    this.sources = const {},
    this.sourceUrl,
    this.catalog,
    this.page,
    this.verified = false,
    this.note,
    this.at,
    this.by,
  });

  final int? id;
  final String code;
  final String? maker;
  final String? jan;
  final String? name;
  final String? nameEn;

  /// From invoices taken (0250), or a person.
  final String? hsCode;
  final String? origin;
  final double? weightG;
  final double? widthMm;
  final double? depthMm;
  final double? heightMm;
  final String? sizeText;

  /// Where it was first found: manual, library, catalog, web, order.
  final String? source;

  /// Where each was found: jan / name / weight / size / name_en / hs /
  /// origin.
  final Map<String, String> sources;
  final String? sourceUrl;
  final String? catalog;
  final String? page;

  /// Set (or put right) by a person.
  final bool verified;
  final String? note;
  final DateTime? at;
  final String? by;

  String? get size => sizeText ??
      (widthMm != null && depthMm != null && heightMm != null ? '${knNum(widthMm!)}×${knNum(depthMm!)}×${knNum(heightMm!)}mm' : null);

  factory KnowledgeEntry.fromJson(Map<String, dynamic> j) => KnowledgeEntry(
        id: _i(j['id']),
        code: _s(j['code']) ?? '',
        maker: _s(j['maker']),
        jan: _s(j['jan']),
        name: _s(j['name']),
        nameEn: _s(j['name_en']),
        hsCode: _s(j['hs_code']),
        origin: _s(j['origin']),
        weightG: _d(j['weight_g']),
        widthMm: _d(j['width_mm']),
        depthMm: _d(j['depth_mm']),
        heightMm: _d(j['height_mm']),
        sizeText: _s(j['size_text']),
        source: _s(j['source']),
        sources: (j['sources'] is Map ? j['sources'] as Map : const {}).map((k, v) => MapEntry('$k', '$v')),
        sourceUrl: _s(j['source_url']),
        catalog: _s(j['catalog']),
        page: _s(j['page']),
        verified: j['verified'] == true,
        note: _s(j['note']),
        at: _at(j['updated_at']),
        by: _s(j['by']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'maker': maker,
        'jan': jan,
        'name': name,
        'name_en': nameEn,
        'hs_code': hsCode,
        'origin': origin,
        'weight_g': weightG,
        'width_mm': widthMm,
        'depth_mm': depthMm,
        'height_mm': heightMm,
        'size_text': sizeText,
        'source_url': sourceUrl,
        'note': note,
      };

  @override
  List<Object?> get props => [id, code, maker, jan, name, nameEn, hsCode, origin, weightG, widthMm, depthMm, heightMm, sizeText, source, sources,
        sourceUrl, catalog, page, verified, note, at, by];
}

/// A catalog URL, PDF catalog or site a person taught the knowledge.
class KnowledgeSource extends Equatable {
  const KnowledgeSource({required this.id, required this.url, required this.kind, this.host, this.maker, this.note, this.at});

  final int id;
  final String url;

  /// viewer (an e-book catalog read page by page), pdf, site.
  final String kind;
  final String? host;
  final String? maker;
  final String? note;
  final DateTime? at;

  factory KnowledgeSource.fromJson(Map<String, dynamic> j) => KnowledgeSource(
        id: _i(j['id']) ?? 0,
        url: _s(j['url']) ?? '',
        kind: _s(j['kind']) ?? 'site',
        host: _s(j['host']),
        maker: _s(j['maker']),
        note: _s(j['note']),
        at: _at(j['created_at']),
      );

  @override
  List<Object?> get props => [id, url, kind, host, maker, note, at];
}

/// The knowledge as listed: the rows, how many lack each thing, and the
/// sources taught.
class KnowledgePage extends Equatable {
  const KnowledgePage({this.rows = const [], this.total = 0, this.noJan = 0, this.noWeight = 0, this.noSize = 0, this.sources = const []});

  final List<KnowledgeEntry> rows;
  final int total;
  final int noJan;
  final int noWeight;
  final int noSize;
  final List<KnowledgeSource> sources;

  factory KnowledgePage.fromJson(Map<String, dynamic> j) {
    final c = (j['counts'] is Map ? j['counts'] as Map : const {});
    return KnowledgePage(
      rows: [for (final e in (j['rows'] is List ? j['rows'] as List : const []).whereType<Map>()) KnowledgeEntry.fromJson(e.cast())],
      total: _i(c['all']) ?? 0,
      noJan: _i(c['jan']) ?? 0,
      noWeight: _i(c['weight']) ?? 0,
      noSize: _i(c['size']) ?? 0,
      sources: [for (final e in (j['sources'] is List ? j['sources'] as List : const []).whereType<Map>()) KnowledgeSource.fromJson(e.cast())],
    );
  }

  @override
  List<Object?> get props => [rows, total, noJan, noWeight, noSize, sources];
}

/// What kind of address a URL is: an e-book catalog the system can read page
/// by page (mediapress iCata, meclib), a PDF file, or another site.
String knowledgeUrlKind(String url) {
  final u = Uri.tryParse(url.trim());
  if (u == null || !u.hasScheme) return 'bad';
  final host = u.host.toLowerCase();
  if (host.endsWith('.mediapress-net.com') || host.endsWith('.meclib.jp')) return 'viewer';
  if (u.path.toLowerCase().endsWith('.pdf')) return 'pdf';
  return 'site';
}
