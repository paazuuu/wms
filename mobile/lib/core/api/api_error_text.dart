import '../../l10n/app_localizations.dart';

/// Every `has_permission()` guard across the RPCs raises this exact shape
/// (`raise exception 'not permitted: <code> required'`) — see any migration
/// under `supabase/migrations`. It reaches the client as the raw Postgres
/// message, optionally wrapped in `Exception: ...` when a repository
/// rethrows it for a read provider, so this checks containment, not equality.
final _notPermittedPattern = RegExp(r'not permitted: [\w.]+ required');

/// Turns a raw backend error into what the user should actually see (UI spec
/// §34 — no `PostgrestException`-shaped text on screen). Currently handles
/// the one case common enough to hit through the UI itself: a §37 menu entry
/// gated on a "view OR manage" pair lets a view-only user open a screen whose
/// write actions need the stronger permission, so its RPC's own permission
/// check is the first time that gap becomes visible. Anything else passes
/// through unchanged rather than guessing at a translation.
String humanizeApiErrorMessage(AppLocalizations l10n, String rawMessage) {
  if (_notPermittedPattern.hasMatch(rawMessage)) {
    return l10n.errorPermissionDenied;
  }
  // 0095–0097: an inspection is closed once, a receipt whose inspection closed
  // cannot be cancelled, and it takes no more goods for inspection. All are
  // reached by an ordinary tap (a second device, a stale screen), so they get
  // words rather than SQL.
  if (rawMessage.contains('receive these goods as a new receipt')) {
    return l10n.errorInspectionClosedReceiveNew;
  }
  if (rawMessage.contains('has a completed inspection')) {
    return l10n.errorReceiptInspected;
  }
  // 0103/0104: nothing passes under the supplier's writing, and a sample
  // count only applies to a sampling inspection.
  if (rawMessage.contains('not converted to your products') ||
      rawMessage.contains('not converted to one of your products')) {
    return l10n.qcErrorUnconverted;
  }
  if (rawMessage.contains('maker is required')) {
    return l10n.productMakerRequired;
  }
  if (rawMessage.contains('is not a sampling inspection')) {
    return l10n.qcErrorNotSampling;
  }
  if (rawMessage.contains('has no JAN to book the goods under')) {
    return l10n.qcErrorNoJan;
  }
  if (rawMessage.contains('serial-numbered line cannot be converted')) {
    return l10n.qcErrorSerialConvert;
  }
  // The AI (Gemini) refusing for its credits, its limit or its key (0133):
  // what to check, rather than Google's JSON.
  if (RegExp(r'Gemini error (402|429)|credits are depleted|RESOURCE_EXHAUSTED').hasMatch(rawMessage)) {
    return l10n.errorAiCredits;
  }
  if (RegExp(r'Gemini error (401|403)|API key not valid|API_KEY_INVALID|GEMINI_API_KEY is not set').hasMatch(rawMessage)) {
    return l10n.errorAiKey;
  }
  // No answer from the server at all (spec §58): say so plainly.
  if (rawMessage.contains('No connection to the server')) {
    return l10n.errorOffline;
  }
  // 0179: a checked-in line taken back after its stock already went out.
  if (rawMessage.contains('uninspect_below_zero')) {
    return l10n.siUndoBelowZero;
  }
  // 0181: a receipt and the invoice that covered it go together.
  if (rawMessage.contains('uninspect_covered')) return l10n.errUninspectCovered;
  if (rawMessage.contains('uninspect_invoiced') || rawMessage.contains('undo_invoiced')) {
    return l10n.errUninspectInvoiced;
  }
  if (rawMessage.contains('pc_return_too_many')) return l10n.rtnTooMany;
  if (rawMessage.contains('pc_proof_room')) return l10n.ndErrRoom;
  if (rawMessage.contains('unplanned_no_known_products')) return l10n.errUnplannedNoProducts;
  if (rawMessage.contains('cover_line_unavailable')) return l10n.errCoverUnavailable;
  // 0183: one invoice per warehouse; その他 needs its memo.
  if (rawMessage.contains('invoice_mixed_warehouses')) return l10n.errInvoiceMixedWarehouses;
  // 0184: a note needs words, and not too many.
  if (rawMessage.contains('memo_empty')) return l10n.wmErrEmpty;
  if (rawMessage.contains('outbound_duplicate')) return l10n.ofErrDuplicate;
  if (rawMessage.contains('outbound_no_lines')) return l10n.ofErrNoLines;
  if (rawMessage.contains('outbound_already_undone')) return l10n.ofErrUndone;
  if (rawMessage.contains('outbound_not_planned')) return l10n.ofErrNotPlanned;
  if (rawMessage.contains('outbound_not_shipped')) return l10n.ofErrNotShipped;
  if (rawMessage.contains('outbound_not_editable')) return l10n.ofErrNotEditable;
  if (rawMessage.contains('outbound_ship_day_future')) return l10n.ofErrShipDayFuture;
  if (rawMessage.contains('outbound_card_required')) return l10n.ofErrCardRequired;
  if (rawMessage.contains('outbound_costs_locked')) return l10n.ocLocked;
  if (rawMessage.contains('user_role_self_admin')) return l10n.umErrSelfAdmin;
  if (rawMessage.contains('user_role_last_admin')) return l10n.umErrLastAdmin;
  if (rawMessage.contains('outbound_fee_negative')) return l10n.ocErrNegative;
  // 必須項目 (0212): which rows lack what, by their row numbers.
  final req = RegExp(r'requirement_missing:([\w.]+)(?::([\d,?]+))?').firstMatch(rawMessage);
  if (req != null) {
    final rows = (req.group(2) ?? '').replaceAll(',', ', ');
    switch (req.group(1)) {
      case 'receipt.unit_price':
        return l10n.rqErrReceiptPrice(rows);
      case 'shipment.unit_price':
        return l10n.rqErrShipPrice(rows);
      case 'shipment.fx_rate':
        return l10n.rqErrShipRate;
    }
  }
  if (rawMessage.contains('price_required')) return l10n.ppErrPrice;
  if (rawMessage.contains('supplier_required')) return l10n.ppErrSupplier;
  if (rawMessage.contains('memo_too_long')) return l10n.wmErrLong;
  if (rawMessage.contains('memo_date_required')) return l10n.wmErrDate;
  if (rawMessage.contains('no_invoice_note_required')) return l10n.errNoInvoiceNote;
  if (rawMessage.contains('is already completed')) {
    return l10n.errorInspectionCompleted;
  }
  return rawMessage;
}
