import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'open_window.dart' show HtmlTab, PageLink;

bool openAppWindow(String hashPath) {
  final here = Uri.base;
  final url = '${here.origin}${here.path}#$hashPath';
  web.window.open(url, '_blank', 'popup=yes,width=1400,height=900');
  return true;
}

class _Tab implements HtmlTab {
  _Tab(this._w);

  final web.Window _w;

  @override
  void show(String html) {
    final blob = web.Blob([html.toJS].toJS, web.BlobPropertyBag(type: 'text/html;charset=utf-8'));
    _w.location.href = web.URL.createObjectURL(blob);
  }

  @override
  void close() => _w.close();

  @override
  void showBytes(List<int> bytes, String contentType) {
    final data = Uint8List.fromList(bytes).toJS;
    final blob = web.Blob([data].toJS, web.BlobPropertyBag(type: contentType));
    _w.location.href = web.URL.createObjectURL(blob);
  }
}

HtmlTab? openHtmlTab() {
  final w = web.window.open('', '_blank');
  return w == null ? null : _Tab(w);
}

bool openExternalUrl(String url) {
  final u = Uri.tryParse(url);
  if (u == null || u.scheme != 'https') return false;
  // With noopener the browser gives no window back; the tab opens all the same.
  web.window.open(url, '_blank', 'noopener');
  return true;
}

class _Page implements PageLink {
  _Page(this._w, void Function(Map<String, Object?>) onMessage) {
    // Only from the tab opened here, and only while it shows a page of ours.
    _on = (web.MessageEvent e) {
      if (e.origin != web.window.location.origin || !(e.source?.strictEquals(_w).toDart ?? false)) return;
      if (e.data.dartify() case final Map m) onMessage({for (final x in m.entries) '${x.key}': x.value});
    }.toJS;
    web.window.addEventListener('message', _on);
  }

  final web.Window _w;
  late final JSFunction _on;

  @override
  void send(Map<String, Object?> message) => _w.postMessage(message.jsify(), web.window.location.origin.toJS);

  @override
  void close() => web.window.removeEventListener('message', _on);
}

PageLink? openPage(String path, void Function(Map<String, Object?> message) onMessage) {
  final here = Uri.base;
  final w = web.window.open('${here.origin}${here.path}$path', '_blank');
  return w == null ? null : _Page(w, onMessage);
}
