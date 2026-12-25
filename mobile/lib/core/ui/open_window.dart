import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'open_window_io.dart' if (dart.library.js_interop) 'open_window_web.dart' as impl;

/// Opens this app at [hashPath] (e.g. `/import-view/12`) in a new browser
/// window, to keep beside the one in use. False where there are no windows
/// (the desktop and phone builds), so the caller opens it in place instead.
bool openAppWindow(String hashPath) => impl.openAppWindow(hashPath);

/// A browser tab opened for a page of our own (not the app).
abstract class HtmlTab {
  /// Shows [html] in the tab.
  void show(String html);

  /// Closes the tab (when there turned out to be nothing to show).
  void close();

  /// Shows a file as the browser shows it (a picture, a PDF, text …).
  void showBytes(List<int> bytes, String contentType);
}

/// A new, empty browser tab — to be called straight from the click, before
/// anything is awaited, or the browser blocks it as a pop-up. Null where
/// there are no tabs, or when the browser blocked it: the caller then offers
/// the file to download instead.
HtmlTab? openHtmlTab() => impl.openHtmlTab();

/// Opens [url] (a page elsewhere: a maker's catalog) in a new browser tab.
/// False where there are no tabs, so the caller offers to copy it instead.
bool openExternalUrl(String url) => impl.openExternalUrl(url);

/// A page of our own (in web/) in a tab beside the app, that the app talks
/// with: what is said stays in the browser.
abstract class PageLink {
  void send(Map<String, Object?> message);

  /// Listens no longer; the tab stays.
  void close();
}

typedef PageOpener = PageLink? Function(String path, void Function(Map<String, Object?> message) onMessage);

/// Opens such a page — to be called straight from the click, as
/// [openHtmlTab]. Null where there are no tabs, or when it was blocked.
final pageOpenerProvider = Provider<PageOpener>((_) => impl.openPage);
