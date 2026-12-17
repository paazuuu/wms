import 'package:wms_mobile/core/ui/local_prefs.dart';

/// The order screen folds some parts at first (0285); tests that look inside
/// them open every part, as a user would by tapping its heading.
void openAllFolds() {
  for (final k in const ['order-ledger', 'order-products', 'order-prep', 'order-docs', 'order-timeline']) {
    writeLocalPref('fold.$k', '1');
  }
}
