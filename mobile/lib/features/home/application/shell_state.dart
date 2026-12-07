import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/local_prefs.dart';

/// The screens open as tabs (their locations), the newest last; at most 10.
class OpenTabs extends StateNotifier<List<String>> {
  OpenTabs() : super(const ['/']);

  static const max = 10;

  void visit(String location) {
    if (state.contains(location)) return;
    final next = [...state, location];
    state = next.length > max ? next.sublist(next.length - max) : next;
  }

  /// Closes [location]; where to go when it was the one shown (its
  /// neighbour), or null.
  String? close(String location, String active) {
    final i = state.indexOf(location);
    if (i < 0 || state.length <= 1) return null;
    final next = [...state]..removeAt(i);
    state = next;
    if (location != active) return null;
    return next[i.clamp(0, next.length - 1)];
  }
}

final openTabsProvider = StateNotifierProvider<OpenTabs, List<String>>((ref) => OpenTabs());

/// What a detail screen is called in its tab and the trail (OD-000001,
/// SH-000002 …), set by the screen once it has loaded.
class TabTitles extends StateNotifier<Map<String, String>> {
  TabTitles() : super(const {});

  void set(String location, String title) {
    if (state[location] == title) return;
    state = {...state, location: title};
  }
}

final tabTitlesProvider = StateNotifierProvider<TabTitles, Map<String, String>>((ref) => TabTitles());

/// Names the tab of [location] (an order's 注文番号, a shipment's number)
/// once the frame is drawn.
void nameTab(WidgetRef ref, String location, String title) {
  final titles = ref.read(tabTitlesProvider.notifier);
  if (ref.read(tabTitlesProvider)[location] == title) return;
  WidgetsBinding.instance.addPostFrameCallback((_) => titles.set(location, title));
}

/// The warehouse the lists are narrowed to (null: all), kept on this device.
class SelectedWarehouse extends StateNotifier<int?> {
  SelectedWarehouse() : super(int.tryParse(readLocalPref('shell.warehouse') ?? ''));

  void set(int? id) {
    state = id;
    writeLocalPref('shell.warehouse', id?.toString());
  }
}

final selectedWarehouseProvider = StateNotifierProvider<SelectedWarehouse, int?>((ref) => SelectedWarehouse());

/// The sidebar folded to icons, kept on this device.
class SidebarCollapsed extends StateNotifier<bool> {
  SidebarCollapsed() : super(readLocalPref('shell.sidebar') == 'rail');

  void toggle() {
    state = !state;
    writeLocalPref('shell.sidebar', state ? 'rail' : null);
  }
}

final sidebarCollapsedProvider = StateNotifierProvider<SidebarCollapsed, bool>((ref) => SidebarCollapsed());
