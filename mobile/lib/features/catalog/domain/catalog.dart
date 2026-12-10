import 'package:equatable/equatable.dart';

int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();
DateTime? _at(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<Map<String, dynamic>> _list(Object? v) =>
    [for (final e in (v is List ? v : const []).whereType<Map>()) e.cast<String, dynamic>()];

/// A catalog file kept in the WMS (0240): a maker's PDF 総合カタログ of a
/// year, a price list, a leaflet — and, for a PDF, what reading it for JANs
/// found.
class CatalogFile extends Equatable {
  const CatalogFile({
    required this.id,
    required this.year,
    required this.name,
    required this.fileName,
    required this.path,
    this.maker,
    this.size,
    this.contentType,
    this.note,
    this.janCatalogId,
    this.entryCount,
    this.pageCount,
    this.pagesRead,
    this.readError,
    this.hidden = false,
    this.at,
    this.by,
  });

  final int id;
  final int year;
  final String name;
  final String fileName;
  final String path;
  final String? maker;
  final int? size;
  final String? contentType;
  final String? note;

  /// The reading of its JANs (jan_catalogs), when it was read.
  final int? janCatalogId;
  final int? entryCount;
  final int? pageCount;
  final int? pagesRead;
  final String? readError;
  final bool hidden;
  final DateTime? at;
  final String? by;

  bool get isPdf => fileName.toLowerCase().endsWith('.pdf');

  factory CatalogFile.fromJson(Map<String, dynamic> j) => CatalogFile(
        id: _i(j['id']) ?? 0,
        year: _i(j['year']) ?? 0,
        name: _s(j['name']) ?? '',
        fileName: _s(j['file_name']) ?? '',
        path: _s(j['storage_path']) ?? '',
        maker: _s(j['maker']),
        size: _i(j['file_size']),
        contentType: _s(j['content_type']),
        note: _s(j['note']),
        janCatalogId: _i(j['jan_catalog_id']),
        entryCount: _i(j['entry_count']),
        pageCount: _i(j['page_count']),
        pagesRead: _i(j['pages_read']),
        readError: _s(j['read_error']),
        hidden: j['hidden_at'] != null,
        at: _at(j['created_at']),
        by: _s(j['by']),
      );

  @override
  List<Object?> get props => [id, year, name, fileName, path, maker, size, contentType, note, janCatalogId, entryCount,
        pageCount, pagesRead, readError, hidden, at, by];
}

/// A catalog read from a maker's web viewer (icata, meclib).
class WebCatalog extends Equatable {
  const WebCatalog({required this.id, required this.kind, this.name, this.maker, this.published, this.url, this.entryCount,
      this.pageCount, this.syncedAt, this.syncError, this.hidden = false, this.lastStatus, this.checkedAt, this.checkError});

  final int id;
  final String kind;
  final String? name;
  final String? maker;
  final String? published;
  final String? url;
  final int? entryCount;
  final int? pageCount;
  final DateTime? syncedAt;

  /// Why the last reading failed (HTTP 404, no JAN found …).
  final String? syncError;

  /// Put away: not searched, not read again (0261).
  final bool hidden;

  /// What its address answered when last checked (0261), and why it did not.
  final int? lastStatus;
  final DateTime? checkedAt;
  final String? checkError;

  /// The page is gone (404 / 410): when checked, or when last read.
  bool get gone => lastStatus == 404 || lastStatus == 410 || (lastStatus == null && (syncError ?? '').contains('404'));

  factory WebCatalog.fromJson(Map<String, dynamic> j) => WebCatalog(
        id: _i(j['id']) ?? 0,
        kind: _s(j['kind']) ?? '',
        name: _s(j['name']),
        maker: _s(j['maker']),
        published: _s(j['published']),
        url: _s(j['url']),
        entryCount: _i(j['entry_count']),
        pageCount: _i(j['page_count']),
        syncedAt: _at(j['synced_at']),
        syncError: _s(j['sync_error']),
        hidden: j['hidden'] == true,
        lastStatus: _i(j['last_status']),
        checkedAt: _at(j['checked_at']),
        checkError: _s(j['check_error']),
      );

  @override
  List<Object?> get props =>
      [id, kind, name, maker, published, url, entryCount, pageCount, syncedAt, syncError, hidden, lastStatus, checkedAt, checkError];
}

/// A maker's official site or product list (0261): where the web search
/// looks first for that maker; checked like the web catalogs.
class CatalogSite extends Equatable {
  const CatalogSite({required this.id, required this.url, this.maker, this.note, this.kind = 'site', this.hidden = false,
      this.lastStatus, this.checkedAt, this.checkError});

  final int id;
  final String url;
  final String? maker;

  /// The series it carries, or any note.
  final String? note;
  final String kind;
  final bool hidden;
  final int? lastStatus;
  final DateTime? checkedAt;
  final String? checkError;

  bool get gone => lastStatus == 404 || lastStatus == 410;

  /// Checked, and it did not answer (refused, timed out) — not gone, not confirmed.
  bool get unconfirmed => checkedAt != null && lastStatus == null;

  factory CatalogSite.fromJson(Map<String, dynamic> j) => CatalogSite(
        id: _i(j['id']) ?? 0,
        url: _s(j['url']) ?? '',
        maker: _s(j['maker']),
        note: _s(j['note']),
        kind: _s(j['kind']) ?? 'site',
        hidden: j['hidden'] == true,
        lastStatus: _i(j['last_status']),
        checkedAt: _at(j['checked_at']),
        checkError: _s(j['check_error']),
      );

  @override
  List<Object?> get props => [id, url, maker, note, kind, hidden, lastStatus, checkedAt, checkError];
}

/// Which part of a catalog line a search looks at (0261).
enum CatalogField { all, name, code, jan }

/// The catalogs: the files kept, the web ones, and the years and makers.
class CatalogShelf extends Equatable {
  const CatalogShelf(
      {this.files = const [], this.web = const [], this.sites = const [], this.years = const [], this.makers = const []});

  final List<CatalogFile> files;
  final List<WebCatalog> web;
  final List<CatalogSite> sites;
  final List<int> years;
  final List<String> makers;

  factory CatalogShelf.fromJson(Map<String, dynamic> j) => CatalogShelf(
        files: [for (final e in _list(j['files'])) CatalogFile.fromJson(e)],
        web: [for (final e in _list(j['web'])) WebCatalog.fromJson(e)],
        sites: [for (final e in _list(j['sites'])) CatalogSite.fromJson(e)],
        years: [for (final v in (j['years'] is List ? j['years'] as List : const [])) if (_i(v) != null) _i(v)!]
          ..sort((a, b) => b.compareTo(a)),
        makers: [for (final v in (j['makers'] is List ? j['makers'] as List : const [])) if (_s(v) != null) _s(v)!]..sort(),
      );

  @override
  List<Object?> get props => [files, web, sites, years, makers];

  /// The addresses that are gone (404): web catalogs and sites.
  int get goneCount => web.where((w) => w.gone).length + sites.where((s) => s.gone).length;
}

/// Where a 品番, JAN or word stands in a catalog.
class CatalogHit extends Equatable {
  const CatalogHit({required this.jan, required this.catalog, this.codeHint, this.lineText, this.page, this.maker,
      this.kind, this.pageUrl, this.fileId, this.filePath, this.fileName, this.year});

  final String jan;
  final String catalog;
  final String? codeHint;
  final String? lineText;
  final String? page;
  final String? maker;
  final String? kind;
  final String? pageUrl;
  final int? fileId;
  final String? filePath;
  final String? fileName;
  final int? year;

  factory CatalogHit.fromJson(Map<String, dynamic> j) => CatalogHit(
        jan: _s(j['jan']) ?? '',
        catalog: _s(j['catalog']) ?? '',
        codeHint: _s(j['code_hint']),
        lineText: _s(j['line_text']),
        page: _s(j['page']),
        maker: _s(j['maker']),
        kind: _s(j['kind']),
        pageUrl: _s(j['page_url']),
        fileId: _i(j['file_id']),
        filePath: _s(j['file_path']),
        fileName: _s(j['file_name']),
        year: _i(j['year']),
      );

  @override
  List<Object?> get props => [jan, catalog, codeHint, lineText, page, maker, kind, pageUrl, fileId, filePath, fileName, year];
}

/// 1.2 MB, 340 KB.
String fmtSize(int? bytes) {
  if (bytes == null) return '';
  if (bytes >= 1024 * 1024) return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  return '${(bytes / 1024).ceil()} KB';
}
