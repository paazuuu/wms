// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Chongko';

  @override
  String get search => 'Search';

  @override
  String get retry => 'Retry';

  @override
  String get signOut => 'Sign out';

  @override
  String get backToMenu => 'Back to menu';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get errorPermissionDenied => 'You don\'t have permission to do that.';

  @override
  String get errorInspectionCompleted =>
      'This inspection is already completed. Reopen it to see the latest result.';

  @override
  String get errorReceiptInspected =>
      'A receipt whose inspection is completed cannot be cancelled. Use a stock adjustment to correct the stock.';

  @override
  String get errorInspectionClosedReceiveNew =>
      'This receipt\'s inspection is already closed. Receive the extra goods as a new receipt for the same delivery.';

  @override
  String get languageTooltip => 'Select language';

  @override
  String get textSizeMenu => 'Text size';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeXLarge => 'Extra large';

  @override
  String get textSizeXXLarge => 'Max';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '中文';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get brandSubtitle => 'WMS';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get operatorName => 'Operator';

  @override
  String get scannerReady => 'Scanner ready';

  @override
  String get readyToScanTitle => 'Ready to scan';

  @override
  String get readyToScanBody =>
      'Fire a handheld scanner anywhere, or tap to search by barcode, SKU or name.';

  @override
  String get topbarScanHint => 'Scan or search a barcode / SKU';

  @override
  String get menu => 'Menu';

  @override
  String get cameraScan => 'Scan with camera';

  @override
  String get groupFieldOperations => 'Field Operations';

  @override
  String get groupManagement => 'System administration';

  @override
  String get featInspection => 'Inspection';

  @override
  String get featInspectionDesc => 'Barcode & quantity checks, NG records';

  @override
  String get featStockAdjustment => 'Stock Adjustment';

  @override
  String get featStockAdjustmentDesc => 'Scan to add or remove with a reason';

  @override
  String get featStockCount => 'Stock Count';

  @override
  String get featStockCountDesc => 'Cycle count by location';

  @override
  String get featPicking => 'Picking';

  @override
  String get featPickingDesc => 'Fulfil sales orders by scan';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonBody =>
      'The server API for this is ready — the mobile screen is next on the roadmap.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInSubtitle => 'Sign in to start inspecting';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get loading => 'Loading…';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '$count line',
    );
    return '$_temp0';
  }

  @override
  String get fieldPhone => 'Phone';

  @override
  String get fieldAddress => 'Address';

  @override
  String get fieldContact => 'Contact';

  @override
  String get fieldSupplier => 'Supplier';

  @override
  String get actionComplete => 'Complete';

  @override
  String get actionContinue => 'Continue';

  @override
  String get filterAll => 'All';

  @override
  String get unknownSupplier => 'Unknown supplier';

  @override
  String get pickingEmpty => 'Nothing to pick.';

  @override
  String get noLinesToPick => 'No lines to pick.';

  @override
  String get unnamedProduct => 'Unnamed product';

  @override
  String get pickingEmptyBody =>
      'Open sales orders awaiting fulfilment appear here.';

  @override
  String pickedProgress(int picked, int total) {
    return '$picked / $total picked';
  }

  @override
  String get quantity => 'Quantity';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRecord => 'Record';

  @override
  String get working => 'Working…';

  @override
  String get adjustAdd => 'Add';

  @override
  String get adjustRemove => 'Remove';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get torchOn => 'Torch on';

  @override
  String get torchOff => 'Torch off';

  @override
  String get alignBarcode => 'Align the barcode within the frame';

  @override
  String get scanOrTypeBarcode => 'Scan or type a barcode';

  @override
  String get featDelivery => 'Delivery Check';

  @override
  String get featDeliveryDesc =>
      'Reconcile the delivery note against the Excel plan';

  @override
  String get deliveryStatusOpen => 'Not checked';

  @override
  String get deliveryStatusReconciling => 'Reconciling';

  @override
  String get deliveryStatusPartial => 'Partial';

  @override
  String get deliveryStatusCompleted => 'Reconciled';

  @override
  String get reconPending => 'Pending';

  @override
  String get reconMatched => 'Matched';

  @override
  String get reconShortfall => 'Short';

  @override
  String get reconOver => 'Over';

  @override
  String get reconUnexpected => 'Unexpected';

  @override
  String get deliveryPlansTitle => 'Delivery Check';

  @override
  String get deliveryPlansEmpty => 'No delivery plans.';

  @override
  String get deliveryPlansEmptyBody =>
      'Delivery plans imported from Excel on the back office appear here.';

  @override
  String get deliveryPlansHint => 'Scan or search by voucher no. or supplier';

  @override
  String get deliveryNoMatches => 'No matching delivery plans.';

  @override
  String get deliverySearchTip => 'Try a different voucher number or supplier.';

  @override
  String plannedLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planned lines',
      one: '$count planned line',
    );
    return '$_temp0';
  }

  @override
  String get deliveryNumberLabel => 'Voucher no.';

  @override
  String get scanDeliveryHint => 'Scan the item JAN';

  @override
  String get ocrAssist => 'Scan note (OCR)';

  @override
  String ocrFound(int count) {
    return 'Detected $count JAN code(s) on the note';
  }

  @override
  String get ocrNoneFound => 'No JAN codes were found on the note.';

  @override
  String get ocrUnavailable => 'OCR is not available on this device.';

  @override
  String get reconSummaryTitle => 'Reconciliation';

  @override
  String get deliveryPlanned => 'Planned';

  @override
  String get reconReceivedPrev => 'Received';

  @override
  String get reconThisTime => 'This time';

  @override
  String get reconRemaining => 'Left';

  @override
  String get completeReconcile => 'Complete check';

  @override
  String get reconcileConfirmQ => 'Complete this reconciliation?';

  @override
  String get reconcileConfirmBody =>
      'Submit the current counts and close this reconciliation.';

  @override
  String get reconcileConfirmDiscrepancy =>
      'There are discrepancies (short, over or unexpected). Complete anyway?';

  @override
  String get reconcilePartialQ => 'Some items are still outstanding';

  @override
  String reconcilePartialBody(int count) {
    return '$count unit(s) are still outstanding. Save as a partial delivery and keep the rest on the outstanding list, or finalize now and treat the rest as short?';
  }

  @override
  String get reconcileKeepOpen => 'Save as partial';

  @override
  String get reconcileFinalizeShort => 'Finalize (rest short)';

  @override
  String get reconcilePartialSaved =>
      'Saved as partial — the outstanding items are kept';

  @override
  String get reconNoteReference => 'Note';

  @override
  String get reconAlreadyDoneQ => 'This plan is already reconciled';

  @override
  String get reconAlreadyDoneBody =>
      'Recording another receipt will add to stock again. To fix a mistake, cancel the receipt from the history instead.';

  @override
  String doubleScanWarning(String code) {
    return '$code exceeds the planned quantity — double scan?';
  }

  @override
  String get receiptHistoryTitle => 'Receipts / correct';

  @override
  String get receiptEmpty => 'Nothing on this receipt';

  @override
  String get receiptEmptyBody =>
      'Each time this plan is reconciled, the receipt is recorded here and can be cancelled.';

  @override
  String get receiptCancelAction => 'Cancel receipt';

  @override
  String get receiptCancelledBadge => 'Cancelled';

  @override
  String get receiptCancelQ => 'Cancel this receipt?';

  @override
  String get receiptCancelBody =>
      'The quantities and stock this receipt added will be reversed.';

  @override
  String get receiptCancelledDone => 'Receipt cancelled';

  @override
  String get showCompletedPlans => 'Show reconciled';

  @override
  String get hideCompletedPlans => 'Hide reconciled';

  @override
  String get reconcileDone => 'Reconciliation completed';

  @override
  String get reconcileEmptyCounts => 'Nothing counted yet. Scan to start.';

  @override
  String get unexpectedItem => 'Unexpected item';

  @override
  String enterQuantityFor(String code) {
    return 'Quantity for $code';
  }

  @override
  String get planImportTitle => 'Import plan';

  @override
  String get planImportHint =>
      'Pick an Excel / PDF / image to upload — it is parsed and registered as a plan automatically.';

  @override
  String get planImportChooseFirst =>
      'Choose a file and enter a voucher number.';

  @override
  String planImportedSummary(int count, int total) {
    return 'Imported $count items, $total units total';
  }

  @override
  String get planReadAction => 'Read note';

  @override
  String get planReading => 'Reading…';

  @override
  String get importFormatsHint => 'Excel / PDF / image';

  @override
  String get importChooseFile => 'Choose a file';

  @override
  String get changeFile => 'Change';

  @override
  String get importHeaderSection => 'Header';

  @override
  String get importLinesPreview => 'Line preview';

  @override
  String get importLinesEmpty => 'No lines yet. Use \"Add line\" to enter one.';

  @override
  String get importAddLine => 'Add line';

  @override
  String get importEditLine => 'Edit line';

  @override
  String get importLineJan => 'JAN code';

  @override
  String get importLineProduct => 'Product name';

  @override
  String get importLineQuantity => 'Quantity';

  @override
  String get importSplitLine => 'Split line';

  @override
  String get importMergeDuplicates => 'Merge duplicate JANs';

  @override
  String get planReviewTitle => 'Check the header';

  @override
  String get planReviewHint =>
      'Fields were auto-read from the note. Anything wrong or blank can be edited here before you register it.';

  @override
  String get planCommitAction => 'Register';

  @override
  String get planRegistering => 'Registering…';

  @override
  String planPreviewCount(int count, int total) {
    return '$count items · $total units';
  }

  @override
  String get fieldRegistrationNumber => 'Registration no. (T…)';

  @override
  String get fieldCustomerCode => 'Customer code';

  @override
  String get fieldDocNumber => 'Delivery-note no.';

  @override
  String get headerUnreadHint => 'Could not read — please enter';

  @override
  String get planNeedsReviewBadge => 'Needs check';

  @override
  String get planUnidentifiedNote =>
      'The company could not be read, so this was filed under the “UNKNOWN” series. Enter the supplier to reassign it.';

  @override
  String get referenceNoLabel => 'Ref. no.';

  @override
  String get companyCode => 'Company code';

  @override
  String get totalStockTitle => 'Total stock (by JAN)';

  @override
  String get sortMenu => 'Sort';

  @override
  String get sortByStock => 'By stock';

  @override
  String get sortByName => 'By name';

  @override
  String get sortByJan => 'By JAN';

  @override
  String get stockOnHandUnit => 'on hand';

  @override
  String get stockEmpty => 'No stock yet.';

  @override
  String get stockEmptyBody =>
      'Completed reconciliations accumulate per-JAN stock here.';

  @override
  String get featShipment => 'Shipping';

  @override
  String get featShipmentDesc =>
      'Import a shipping list, pack into cartons, deduct stock';

  @override
  String get shipmentListTitle => 'Shipping';

  @override
  String get shipmentImportTitle => 'Import shipping list';

  @override
  String get shipmentEmpty => 'No shipments.';

  @override
  String get shipmentEmptyBody =>
      'Import a customer\'s Excel / PDF to start a shipment.';

  @override
  String get shipmentSearchHint => 'Search by shipment no. or customer';

  @override
  String get shipmentStatusOpen => 'To pack';

  @override
  String get shipmentStatusPacking => 'Packing';

  @override
  String get shipmentStatusShipped => 'Shipped';

  @override
  String get shipmentStatusCancelled => 'Cancelled';

  @override
  String cartonCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartons',
      one: '$count carton',
    );
    return '$_temp0';
  }

  @override
  String get shipmentLinesSection => 'Shipment list';

  @override
  String get cartonsSection => 'Cartons';

  @override
  String packProgress(int packed, int total) {
    return 'Packed $packed / $total';
  }

  @override
  String get addCarton => 'Add carton';

  @override
  String cartonNoLabel(int no) {
    return 'Carton #$no';
  }

  @override
  String get cartonLabelHint => 'Label (optional), e.g. A-1';

  @override
  String get cartonEditTitle => 'Carton contents';

  @override
  String get cartonStatusOpen => 'Packing';

  @override
  String get cartonStatusPacked => 'Packed';

  @override
  String get cartonStatusShipped => 'Shipped';

  @override
  String get cartonStatusCancelled => 'Cancelled';

  @override
  String get cartonMeasurementsAction => 'Edit size / weight';

  @override
  String get cartonMeasurementsSection => 'Size / weight';

  @override
  String get cartonTypeHint => 'Type (optional), e.g. size 60';

  @override
  String get cartonLength => 'Length';

  @override
  String get cartonWidth => 'Width';

  @override
  String get cartonHeight => 'Height';

  @override
  String cartonDimensionsCm(String length, String width, String height) {
    return '$length × $width × $height cm';
  }

  @override
  String get cartonClose => 'Close box';

  @override
  String get cartonCloseEmptyHint => 'An empty box cannot be closed';

  @override
  String get cartonClosed => 'Box closed';

  @override
  String get cartonReopen => 'Reopen box';

  @override
  String get cartonReopened => 'Box reopened';

  @override
  String get cartonMustReopenToEdit => 'Reopen the box to edit it';

  @override
  String get cartonAddParcel => 'Add';

  @override
  String get cartonPackQuantity => 'Quantity';

  @override
  String cartonUnpackedCount(int qty) {
    return '$qty left';
  }

  @override
  String get cartonLineDone => 'Fully packed';

  @override
  String get cartonRenameAction => 'Rename';

  @override
  String get cartonRenameTitle => 'Carton name';

  @override
  String get cartonSerialNumber => 'Serial number';

  @override
  String get cartonContentsSection => 'In this box';

  @override
  String get cartonContentsEmpty => 'Nothing packed yet';

  @override
  String get packRemaining => 'Unpacked';

  @override
  String get packThisCarton => 'This carton';

  @override
  String get overpackWarning => 'Packed more than the shipment quantity.';

  @override
  String get shipConfirmAction => 'Confirm shipment';

  @override
  String get shipConfirmQ => 'Confirm this shipment?';

  @override
  String get shipConfirmBody => 'The quantities will be deducted from stock.';

  @override
  String get shipShortWarning =>
      'Some items exceed stock on hand. Stock will not go below zero. Confirm anyway?';

  @override
  String get shipDone => 'Shipment confirmed';

  @override
  String get shipCancelAction => 'Undo shipment';

  @override
  String get shipCancelQ => 'Undo this shipment?';

  @override
  String get shipCancelBody =>
      'The deducted quantities will be added back to stock and the shipment reopened.';

  @override
  String get shipCancelledDone => 'Shipment reopened';

  @override
  String get printOverall => 'Print / PDF list';

  @override
  String get printAllCartons => 'Print / PDF cartons';

  @override
  String get printThisCarton => 'Print / PDF';

  @override
  String get printDeliverySlip => 'Print / PDF delivery slip';

  @override
  String get printMenu => 'Print / PDF';

  @override
  String get senderSettingsTitle => 'Sender (your company)';

  @override
  String get senderSettingsHint =>
      'Saved as the default sender. You can pick which fields to include each time you print.';

  @override
  String get senderPickTitle => 'Sender on this print';

  @override
  String get senderInclude => 'Print the sender block';

  @override
  String get senderNoneSet => 'No sender saved yet.';

  @override
  String get senderSaved => 'Sender saved';

  @override
  String get senderPreview => 'Print preview';

  @override
  String get fieldCompanyName => 'Company name';

  @override
  String get fieldPostalCode => 'Postal code';

  @override
  String get fieldFax => 'Fax';

  @override
  String get fieldNote => 'Note';

  @override
  String get deleteCartonQ => 'Delete this carton?';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get dashOverview => 'Overview';

  @override
  String get dashInboundToday => 'Received today';

  @override
  String get dashOutboundToday => 'Shipped today';

  @override
  String get dashOutstanding => 'Outstanding';

  @override
  String get dashTotalStock => 'Total stock';

  @override
  String get dashLowStock => 'Low stock';

  @override
  String get dashTrendTitle => 'Inbound / outbound (14 days)';

  @override
  String get dashInbound => 'In';

  @override
  String get dashOutbound => 'Out';

  @override
  String get dashOutstandingListTitle => 'Outstanding list';

  @override
  String get dashLowStockListTitle => 'Stock alerts';

  @override
  String get dashNoOutstanding => 'Nothing outstanding';

  @override
  String get dashNoAlerts => 'No stock alerts';

  @override
  String dashCount(int count) {
    return '$count entries';
  }

  @override
  String dashSkuCount(int count) {
    return '$count SKUs';
  }

  @override
  String dashThreshold(int count) {
    return 'Threshold $count';
  }

  @override
  String get whAllWarehouses => 'All warehouses';

  @override
  String get whSwitch => 'Switch warehouse';

  @override
  String get whAdd => 'Add warehouse';

  @override
  String get whAddTitle => 'Add warehouse';

  @override
  String get whManage => 'Manage warehouses';

  @override
  String get whOverviewTitle => 'Warehouses';

  @override
  String get whTotals => 'Total';

  @override
  String get whFieldCode => 'Warehouse code';

  @override
  String get whFieldName => 'Warehouse name';

  @override
  String get whFieldAddress => 'Address';

  @override
  String get whFieldPhone => 'Phone';

  @override
  String get whFieldTimezone => 'Timezone';

  @override
  String get whFieldActive => 'Active';

  @override
  String get whFieldDefaultBins => 'Create starter bins';

  @override
  String get whFieldDefaultBinsHelp =>
      'Creates staging, QC hold, shipping and a pickable bin.';

  @override
  String get whFieldReceivingBin => 'Default receiving area';

  @override
  String get whFieldShippingBin => 'Default shipping area';

  @override
  String get whCodeRequired => 'Enter a warehouse code';

  @override
  String get whNameRequired => 'Enter a warehouse name';

  @override
  String whCreated(String name) {
    return 'Added warehouse “$name”';
  }

  @override
  String get whInactive => 'Inactive';

  @override
  String get whStatInbound => 'Inbound';

  @override
  String get whStatOutbound => 'Outbound';

  @override
  String get whStatSku => 'SKU';

  @override
  String get whStatOnHand => 'On hand';

  @override
  String get noRoleAssigned => 'No role assigned yet';

  @override
  String get noRoleAssignedBody =>
      'You are signed in, but no role has been assigned to your account yet, so there is nothing you can open. Ask an administrator to assign you one.';

  @override
  String get whNoAssignedWarehouse => 'No warehouse assigned to you';

  @override
  String get whNoAssignedWarehouseBody =>
      'Your account is not assigned to any warehouse yet, so there is nothing to view or work in. Ask an administrator to assign you one.';

  @override
  String get whNoWarehouses => 'No warehouses yet';

  @override
  String get whBinsTitle => 'Bins';

  @override
  String get whBinStaging => 'Staging';

  @override
  String get whBinPickable => 'Pickable';

  @override
  String get whBinPickableStaging => 'Pickable staging';

  @override
  String get whBinQcHold => 'QC hold';

  @override
  String get whBinShipping => 'Shipping';

  @override
  String get whBinReturns => 'Returns';

  @override
  String get whBinDamaged => 'Damaged';

  @override
  String get whBinVirtual => 'Virtual';

  @override
  String get ledgerTitle => 'Stock history';

  @override
  String get ledgerSubtitle => 'Why this item\'s stock changed';

  @override
  String get ledgerEmpty => 'No stock movements yet';

  @override
  String get ledgerBeforeAfter => 'before → after';

  @override
  String get mvOpening => 'Opening';

  @override
  String get mvReceipt => 'Received';

  @override
  String get mvReceiptCancel => 'Receipt cancelled';

  @override
  String get mvPutaway => 'Put-away';

  @override
  String get mvPick => 'Picked';

  @override
  String get mvShip => 'Shipped';

  @override
  String get mvShipCancel => 'Shipment cancelled';

  @override
  String get mvAdjust => 'Adjustment';

  @override
  String get mvCount => 'Cycle count';

  @override
  String get mvTransferIn => 'Transfer in';

  @override
  String get mvTransferOut => 'Transfer out';

  @override
  String get qcTitle => 'Inspection';

  @override
  String get qcListEmpty => 'No inspections yet';

  @override
  String get qcListEmptyBody =>
      'Start one from a receipt in the receipt history.';

  @override
  String get qcStart => 'Start inspection';

  @override
  String get qcComplete => 'Complete inspection';

  @override
  String get qcResultPending => 'Unchecked';

  @override
  String get qcResultPass => 'Pass';

  @override
  String get qcResultFail => 'Fail';

  @override
  String get qcResultPartial => 'Partial';

  @override
  String get qcResultHold => 'Hold';

  @override
  String get qcPassed => 'Passed';

  @override
  String get qcFailed => 'Failed';

  @override
  String get qcExpected => 'Expected';

  @override
  String get qcActual => 'Actual';

  @override
  String get qcDiscrepancy => 'Discrepancy';

  @override
  String get qcLot => 'Lot';

  @override
  String get qcNote => 'Note';

  @override
  String get qcHold => 'Put on hold';

  @override
  String get qcRecord => 'Record';

  @override
  String qcUnchecked(int count) {
    return '$count unchecked';
  }

  @override
  String get qcCompleteBlocked => 'Cannot complete while lines are unchecked';

  @override
  String qcCompleted(String status) {
    return 'Inspection completed ($status)';
  }

  @override
  String qcFailedUnits(int count) {
    return '$count failed';
  }

  @override
  String get qcSplitHint =>
      'Enter passed and failed counts (they add up to the actual).';

  @override
  String get qcAttachmentsEmpty => 'No photos yet';

  @override
  String get qcAttachmentCamera => 'Take a photo';

  @override
  String get qcAttachmentGallery => 'Choose from gallery';

  @override
  String get whFieldUsesLocations => 'Manage stock by location';

  @override
  String get whFieldUsesLocationsHelp =>
      'Leave off to keep one balance per warehouse. Turn on only if you track stock by shelf — you can change this later.';

  @override
  String get whLocationsOn => 'Locations';

  @override
  String get adjTitle => 'Stock adjustment';

  @override
  String get adjNew => 'Adjust stock';

  @override
  String get adjEmpty => 'No adjustments yet';

  @override
  String get adjEmptyBody =>
      'Correct stock with a reason: damage, loss, found and so on.';

  @override
  String get adjJan => 'JAN code';

  @override
  String get adjQuantity => 'Quantity';

  @override
  String get adjReason => 'Reason';

  @override
  String get adjNote => 'Note';

  @override
  String get adjApply => 'Apply adjustment';

  @override
  String get adjConfirmQ => 'Apply this adjustment?';

  @override
  String get adjConfirmIrreversible => 'This cannot be undone.';

  @override
  String get adjConfirmAction => 'Adjust';

  @override
  String adjDone(String delta) {
    return 'Stock adjusted ($delta)';
  }

  @override
  String get adjNeedsWarehouse => 'Choose a warehouse first';

  @override
  String get adjJanRequired => 'Enter a JAN code';

  @override
  String get adjDeltaRequired => 'Enter a quantity of 1 or more';

  @override
  String get reasonDamage => 'Damage';

  @override
  String get reasonLoss => 'Loss';

  @override
  String get reasonFound => 'Found';

  @override
  String get reasonCorrection => 'Correction';

  @override
  String get reasonReturn => 'Return';

  @override
  String get reasonInternalUse => 'Internal use';

  @override
  String get reasonOther => 'Other';

  @override
  String get cntTitle => 'Stock count';

  @override
  String get cntEmpty => 'No counts yet';

  @override
  String get cntEmptyBody =>
      'Starting a count freezes the current balance into its lines.';

  @override
  String get cntStart => 'Start count';

  @override
  String get cntBlind => 'Blind count';

  @override
  String get cntBlindHelp =>
      'Hides the system quantity until the count is completed, so nobody anchors on it.';

  @override
  String get cntSystem => 'System';

  @override
  String get cntCounted => 'Counted';

  @override
  String get cntVariance => 'Variance';

  @override
  String get cntHidden => 'Hidden until completed';

  @override
  String get cntRecord => 'Enter counted quantity';

  @override
  String get cntComplete => 'Complete count';

  @override
  String get cntCancel => 'Cancel count';

  @override
  String get cntCompleteQ => 'Complete this count?';

  @override
  String get cntCompleteBody =>
      'Only lines with a variance are corrected, and each correction is recorded as a count movement.';

  @override
  String get cntCancelQ => 'Cancel this count?';

  @override
  String get cntCancelBody =>
      'Counted figures are discarded and stock is left unchanged.';

  @override
  String get cntCancelled => 'Count cancelled';

  @override
  String cntProgress(int counted, int total) {
    return '$counted/$total counted';
  }

  @override
  String cntCompleted(int lines, String net) {
    return 'Count completed ($lines lines adjusted, net $net)';
  }

  @override
  String cntUncountedWarn(int count) {
    return '$count uncounted lines are left as they are (not treated as zero)';
  }

  @override
  String get cntStatusCounting => 'Counting';

  @override
  String get cntStatusCompleted => 'Completed';

  @override
  String get cntStatusCancelled => 'Cancelled';

  @override
  String get pickListsTitle => 'Picking';

  @override
  String get pickStart => 'Start picking';

  @override
  String get pickChooseShipment => 'Choose a shipment';

  @override
  String get pickNoShipments => 'No shipments are waiting to be picked';

  @override
  String get pickStatusPicking => 'Picking';

  @override
  String get pickStatusPicked => 'Picked';

  @override
  String get pickStatusCancelled => 'Cancelled';

  @override
  String get pickTaskPending => 'Pending';

  @override
  String get pickTaskPicked => 'Done';

  @override
  String get pickTaskShort => 'Short';

  @override
  String get pickTaskOver => 'Over';

  @override
  String get pickPlanned => 'Planned';

  @override
  String get pickPickedQty => 'Picked';

  @override
  String get pickVariance => 'Variance';

  @override
  String get pickBin => 'Location';

  @override
  String get pickBinNone => 'None';

  @override
  String get pickRecord => 'Record pick';

  @override
  String get pickComplete => 'Complete picking';

  @override
  String get pickCompleteQ => 'Complete this pick list?';

  @override
  String get pickCompleteBody =>
      'The order moves on to packing. Shipping is confirmed separately afterward.';

  @override
  String get pickCancelAction => 'Cancel picking';

  @override
  String get pickCancelQ => 'Cancel this pick list?';

  @override
  String get pickCancelBody =>
      'Recorded quantities are discarded. Stock is left unchanged.';

  @override
  String get pickCancelled => 'Picking cancelled';

  @override
  String pickCompleted(int short, int over) {
    return 'Picking completed ($short short, $over over)';
  }

  @override
  String get pickCompleteBlocked =>
      'Cannot complete: some lines are still unpicked';

  @override
  String get pickItemNoLot => 'No lot recorded';

  @override
  String get pickItemRemove => 'Undo this record';

  @override
  String pickItemUnattributed(int qty) {
    return '$qty unattributed';
  }

  @override
  String get pickLotCode => 'Lot code';

  @override
  String get pickLotCodeHint => 'Optional';

  @override
  String get transferTitle => 'Transfers';

  @override
  String get transferNew => 'New transfer';

  @override
  String get transferEmpty => 'No transfers yet';

  @override
  String get transferEmptyBody =>
      'Transfers between warehouses will appear here.';

  @override
  String get transferSource => 'From';

  @override
  String get transferDestination => 'To';

  @override
  String get transferNeedsTwoWarehouses => 'At least two warehouses are needed';

  @override
  String get transferLinesTitle => 'Items to move';

  @override
  String get transferAddLine => 'Add item';

  @override
  String get transferLineJan => 'JAN code';

  @override
  String get transferLineQuantity => 'Quantity';

  @override
  String get transferLineRequired => 'Add at least one item';

  @override
  String get transferNote => 'Note';

  @override
  String get transferCreate => 'Create transfer';

  @override
  String transferCreated(String number) {
    return 'Created transfer $number';
  }

  @override
  String get transferStatusDraft => 'Draft';

  @override
  String get transferStatusPendingApproval => 'Pending approval';

  @override
  String get transferStatusApproved => 'Approved';

  @override
  String get transferStatusPicking => 'Picking';

  @override
  String get transferStatusInTransit => 'In transit';

  @override
  String get transferStatusReceiving => 'Receiving';

  @override
  String get transferStatusCompleted => 'Completed';

  @override
  String get transferStatusRejected => 'Rejected';

  @override
  String get transferStatusCancelled => 'Cancelled';

  @override
  String get transferSubmit => 'Submit for approval';

  @override
  String get transferSubmitted => 'Submitted for approval';

  @override
  String get transferApprove => 'Approve';

  @override
  String get transferApproveQ => 'Approve this transfer?';

  @override
  String get transferApproved => 'Transfer approved';

  @override
  String get transferReject => 'Reject';

  @override
  String get transferRejectQ => 'Reject this transfer?';

  @override
  String get transferRejected => 'Transfer rejected';

  @override
  String get transferCancelAction => 'Cancel transfer';

  @override
  String get transferCancelBody =>
      'No stock has moved yet, so cancelling changes nothing.';

  @override
  String get transferCancelled => 'Transfer cancelled';

  @override
  String get transferStartPicking => 'Start picking';

  @override
  String get transferPickQty => 'Picked';

  @override
  String transferPickProgress(int picked, int total) {
    return '$picked / $total picked';
  }

  @override
  String get transferCompletePicking => 'Confirm shipment';

  @override
  String transferCompletePickingBody(String source) {
    return 'Deducts the picked quantities from $source and switches to in-transit.';
  }

  @override
  String get transferPickIncomplete =>
      'Cannot confirm shipment: some lines are still unpicked';

  @override
  String get transferStartReceiving => 'Start receiving';

  @override
  String get transferReceiveQty => 'Received';

  @override
  String transferReceiveProgress(int received, int total) {
    return '$received / $total received';
  }

  @override
  String get transferCompleteReceiving => 'Confirm receipt';

  @override
  String transferCompleteReceivingBody(String destination) {
    return 'Adds the received quantities to $destination and completes the transfer.';
  }

  @override
  String get transferReceiveIncomplete =>
      'Cannot confirm receipt: some lines are still unreceived';

  @override
  String transferCompleted(int loss) {
    return 'Transfer completed ($loss line(s) with a quantity variance)';
  }

  @override
  String get transferPlanned => 'Planned';

  @override
  String get transferLineProductName => 'Product name (optional)';

  @override
  String get featTransfer => 'Transfers';

  @override
  String get featTransferDesc => 'Move stock between warehouses';

  @override
  String get auditTitle => 'Audit log';

  @override
  String get auditEmpty => 'No audit entries yet';

  @override
  String get auditEmptyBody =>
      'Approvals, rejections and cancellations are recorded here.';

  @override
  String get auditExport => 'Export CSV';

  @override
  String get auditExported => 'Saved the CSV';

  @override
  String get auditExportFailed => 'Could not export the CSV';

  @override
  String get auditEntity => 'Entity';

  @override
  String get auditActor => 'Actor';

  @override
  String get auditActorSystem => 'System';

  @override
  String get csvExportTitle => 'Export CSV';

  @override
  String get featAuditLog => 'Audit log';

  @override
  String get featAuditLogDesc =>
      'Actions taken (export as CSV) and the errors the system ran into';

  @override
  String get featUserManagement => 'User management';

  @override
  String get featUserManagementDesc =>
      'Assign roles to teammates who have signed in';

  @override
  String get featConnectors => 'Connectors';

  @override
  String get featConnectorsDesc =>
      'External systems registered for future integration';

  @override
  String get featAiReview => 'AI review';

  @override
  String get featAiReviewDesc =>
      'Confirm or reject AI-extracted results before they count';

  @override
  String get featProducts => 'Product library';

  @override
  String get featProductsDesc =>
      'The products we handle: stock, orders, receipts and shipments hang off these';

  @override
  String get featUnlinkedJan => 'Unlinked JAN codes';

  @override
  String get featUnlinkedJanDesc =>
      'JAN codes in use with no product registered';

  @override
  String get unlinkedJanTitle => 'Unlinked JAN codes';

  @override
  String unlinkedJanCoverage(int linked, int rows) {
    return '$linked / $rows linked';
  }

  @override
  String get unlinkedJanReady => 'Every code is linked to a product';

  @override
  String get unlinkedJanEmpty => 'No unlinked JAN codes';

  @override
  String get unlinkedJanEmptyBody =>
      'Stock, receiving, and shipment records are all linked to a product.';

  @override
  String unlinkedJanRows(int qty) {
    return '$qty rows';
  }

  @override
  String get unlinkedJanSeenAsUnknown => 'Name unknown';

  @override
  String get featPurchaseOrders => 'Purchase orders';

  @override
  String get featPurchaseOrdersDesc =>
      'Each order from the file to the proof of the transfer, with its payment; and purchase orders to create, approve and manage';

  @override
  String get featSalesOrders => 'Sales orders';

  @override
  String get featSalesOrdersDesc =>
      'Create, approve and manage orders from customers';

  @override
  String get featPartners => 'Trading partners';

  @override
  String get featPartnersDesc =>
      'Contacts and terms for suppliers and customers';

  @override
  String get featWorkOrders => 'Kitting (set assembly)';

  @override
  String get featWorkOrdersDesc =>
      'Make sets or assortments from single items: the parts\' stock goes down, the set\'s goes up';

  @override
  String get featReports => 'Reports';

  @override
  String get featReportsDesc =>
      'Stock movements and receipts & shipments, as A4 Excel and PDF';

  @override
  String get reportTitle => 'Report builder';

  @override
  String get reportSource => 'Data source';

  @override
  String get reportSourceStockMovements => 'Stock movements';

  @override
  String get reportSourceInspections => 'Inspections';

  @override
  String get reportSourceTransfers => 'Transfers';

  @override
  String get reportSourceShipments => 'Shipments';

  @override
  String get reportSourcePurchaseOrders => 'Purchase orders';

  @override
  String get reportSourceSalesOrders => 'Sales orders';

  @override
  String get reportSourceWorkOrders => 'Kitting';

  @override
  String get reportSourceAuditLog => 'Audit log';

  @override
  String get reportSourceProducts => 'Product library';

  @override
  String get reportWarehouse => 'Warehouse';

  @override
  String get reportAllWarehouses => 'All warehouses';

  @override
  String get reportCountry => 'Country';

  @override
  String get reportAllCountries => 'All countries (each row shows its country)';

  @override
  String get reportFilterStatus => 'Status (optional)';

  @override
  String get reportFilterJan => 'JAN code (optional)';

  @override
  String get reportFilterCategory => 'Category (optional)';

  @override
  String get reportDateFrom => 'From';

  @override
  String get reportDateTo => 'To';

  @override
  String get reportRun => 'Run';

  @override
  String get reportSave => 'Save conditions';

  @override
  String get reportSaveTitle => 'Save these conditions';

  @override
  String get reportName => 'Name';

  @override
  String get reportSaved => 'Conditions saved';

  @override
  String get reportEmpty => 'No matching data';

  @override
  String reportRowCount(int count) {
    return '$count rows';
  }

  @override
  String get reportSavedTitle => 'Saved conditions';

  @override
  String get reportSavedEmpty =>
      'No saved conditions yet. Save a combination you use often to run it again from this list';

  @override
  String get woTitle => 'Kitting (set assembly)';

  @override
  String get woNew => 'New kitting job';

  @override
  String get woEmpty => 'No kitting jobs yet';

  @override
  String get woEmptyBody =>
      'When sets are made, register one with the button at the bottom right.';

  @override
  String get woNeedsWarehouse => 'No warehouse exists';

  @override
  String get woWarehouse => 'Warehouse';

  @override
  String get woOutputTitle => 'Output';

  @override
  String get woOutputQuantity => 'Output quantity';

  @override
  String get woOutputRequired => 'Enter the output JAN code and quantity';

  @override
  String get woComponentsTitle => 'Components';

  @override
  String get woAddComponent => 'Add component';

  @override
  String get woComponentRequired => 'Add at least one component';

  @override
  String get woComponentQuantity => 'Required quantity';

  @override
  String woComponentCount(int count) {
    return '$count components';
  }

  @override
  String get woNote => 'Note';

  @override
  String get woCreate => 'Create';

  @override
  String get woLineJan => 'JAN code';

  @override
  String get woLineProductName => 'Product name';

  @override
  String get woStart => 'Start';

  @override
  String get woStarted => 'Work order started';

  @override
  String get woComplete => 'Mark complete';

  @override
  String get woCompleteQ =>
      'Complete this job? Parts go down, the set goes up.';

  @override
  String get woCompleted => 'Job completed (stock changed)';

  @override
  String get woCancelAction => 'Cancel the job';

  @override
  String get woCancelBody => 'Cancel this job? (No stock changes.)';

  @override
  String get woCancelled => 'Job cancelled';

  @override
  String get woStatusDraft => 'Draft';

  @override
  String get woStatusInProgress => 'In progress';

  @override
  String get woStatusCompleted => 'Completed';

  @override
  String get woStatusCancelled => 'Cancelled';

  @override
  String get partnersTitle => 'Trading partners';

  @override
  String get partnersSearchHint => 'Search by name or code';

  @override
  String get partnersEmpty => 'No trading partners yet';

  @override
  String get partnersEmptyBody => 'Add one with the + button.';

  @override
  String get partnerKindAll => 'All';

  @override
  String get partnerKindSupplier => 'Supplier';

  @override
  String get partnerKindCustomer => 'Customer';

  @override
  String get partnerKindBoth => 'Supplier/Customer';

  @override
  String get partnerNewTitle => 'New trading partner';

  @override
  String get partnerEditTitle => 'Edit trading partner';

  @override
  String get partnerName => 'Name';

  @override
  String get partnerCode => 'Code';

  @override
  String get partnerContactName => 'Contact name';

  @override
  String get partnerPhone => 'Phone';

  @override
  String get partnerEmail => 'Email';

  @override
  String get partnerAddress => 'Address';

  @override
  String get partnerPaymentTerms => 'Payment terms';

  @override
  String get partnerNotes => 'Notes';

  @override
  String get partnerSave => 'Save';

  @override
  String get partnerValidationRequired => 'Enter a name';

  @override
  String get soTitle => 'Sales orders';

  @override
  String get soNew => 'New sales order';

  @override
  String get soEmpty => 'No sales orders yet';

  @override
  String get soEmptyBody => 'Create one with the button below.';

  @override
  String get soNeedsWarehouse => 'No warehouse exists';

  @override
  String get soCustomerName => 'Customer name';

  @override
  String get soWarehouse => 'Source warehouse';

  @override
  String get soRequestedShipDate => 'Requested ship date';

  @override
  String get soLinesTitle => 'Lines';

  @override
  String get soAddLine => 'Add line';

  @override
  String get soNote => 'Note';

  @override
  String get soCustomerRequired => 'Enter a customer name';

  @override
  String get soLineRequired => 'Add at least one line';

  @override
  String get soCreate => 'Create';

  @override
  String get soLineJan => 'JAN code';

  @override
  String get soLineProductName => 'Product name';

  @override
  String get soLineQuantity => 'Quantity';

  @override
  String get soLineUnitPrice => 'Unit price';

  @override
  String get soTotalAmount => 'Amount';

  @override
  String get soSubmit => 'Submit';

  @override
  String get soSubmitted => 'Sales order submitted';

  @override
  String get soApprove => 'Approve';

  @override
  String get soApproveQ => 'Approve this sales order?';

  @override
  String get soApproved => 'Sales order approved';

  @override
  String get soReject => 'Reject';

  @override
  String get soRejectQ => 'Reject this sales order?';

  @override
  String get soRejected => 'Sales order rejected';

  @override
  String get soCancelAction => 'Cancel order';

  @override
  String get soCancelBody => 'Cancel this sales order?';

  @override
  String get soCancelled => 'Sales order cancelled';

  @override
  String get soComplete => 'Mark complete';

  @override
  String get soCompleteQ =>
      'Mark this sales order complete? Stock does not move.';

  @override
  String get soCompleted => 'Sales order completed';

  @override
  String get soStatusDraft => 'Draft';

  @override
  String get soStatusSubmitted => 'Submitted';

  @override
  String get soStatusApproved => 'Approved';

  @override
  String get soStatusRejected => 'Rejected';

  @override
  String get soStatusCancelled => 'Cancelled';

  @override
  String get soStatusCompleted => 'Completed';

  @override
  String get poTitle => 'Purchase orders';

  @override
  String get poNew => 'New purchase order';

  @override
  String get poEmpty => 'No purchase orders yet';

  @override
  String get poEmptyBody => 'Create one with the button below.';

  @override
  String get poNeedsWarehouse => 'No warehouse exists';

  @override
  String get poSupplierName => 'Supplier name';

  @override
  String get poWarehouse => 'Destination warehouse';

  @override
  String get poExpectedDate => 'Expected date';

  @override
  String get poLinesTitle => 'Lines';

  @override
  String get poAddLine => 'Add line';

  @override
  String get poNote => 'Note';

  @override
  String get poSupplierRequired => 'Enter a supplier name';

  @override
  String get poLineRequired => 'Add at least one line';

  @override
  String get poCreate => 'Create';

  @override
  String get poLineJan => 'JAN code';

  @override
  String get poLineProductName => 'Product name';

  @override
  String get poLineQuantity => 'Quantity';

  @override
  String get poLineUnitPrice => 'Unit price';

  @override
  String get poTotalAmount => 'Amount';

  @override
  String get poSubmit => 'Submit';

  @override
  String get poSubmitted => 'Purchase order submitted';

  @override
  String get poApprove => 'Approve';

  @override
  String get poApproveQ => 'Approve this purchase order?';

  @override
  String get poApproved => 'Purchase order approved';

  @override
  String get poReject => 'Reject';

  @override
  String get poRejectQ => 'Reject this purchase order?';

  @override
  String get poRejected => 'Purchase order rejected';

  @override
  String get poCancelAction => 'Cancel order';

  @override
  String get poCancelBody => 'Cancel this purchase order?';

  @override
  String get poCancelled => 'Purchase order cancelled';

  @override
  String get poComplete => 'Mark complete';

  @override
  String get poCompleteQ =>
      'Mark this purchase order complete? Stock does not move.';

  @override
  String get poCompleted => 'Purchase order completed';

  @override
  String get poCreateDeliveryPlan => 'Create delivery plan';

  @override
  String get poCreateDeliveryPlanQ =>
      'Create a delivery plan from this purchase order?';

  @override
  String poDeliveryPlanCreated(int lines) {
    return 'Delivery plan created ($lines lines)';
  }

  @override
  String get poOpenDeliveryPlan => 'Open delivery plan';

  @override
  String get poStatusDraft => 'Draft';

  @override
  String get poStatusSubmitted => 'Submitted';

  @override
  String get poStatusApproved => 'Approved';

  @override
  String get poStatusRejected => 'Rejected';

  @override
  String get poStatusCancelled => 'Cancelled';

  @override
  String get poStatusCompleted => 'Completed';

  @override
  String get productsTitle => 'Product library';

  @override
  String get productsShowInactive => 'Show dormant and discontinued too';

  @override
  String get productsSearchHint => 'Search by name or JAN code';

  @override
  String get productsEmpty => 'No products yet';

  @override
  String get productsEmptyBody =>
      'Register products from a file of your own, take them in from the price book, or add one at a time with + at the bottom right.';

  @override
  String get productActive => 'Active';

  @override
  String get productInactive => 'Inactive';

  @override
  String get productDeactivateQ => 'Make this product dormant?';

  @override
  String get productDeactivateBody =>
      'A dormant product cannot be chosen for receiving, shipping and the like. It can be made active again at any time.';

  @override
  String get productDeactivateAction => 'Make dormant';

  @override
  String get productNewTitle => 'New product';

  @override
  String get productEditTitle => 'Edit product';

  @override
  String get productJanCode => 'JAN code';

  @override
  String get productName => 'Name';

  @override
  String get productCategory => 'Category';

  @override
  String get productPrice => 'Price';

  @override
  String get productSave => 'Save';

  @override
  String get productValidationRequired => 'Enter a JAN code and a name';

  @override
  String get dashTodayTasks => 'Today\'s work';

  @override
  String get taskPackingWait => 'To pack';

  @override
  String get taskShippingWait => 'To ship';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search by JAN, document number, or party name';

  @override
  String get searchNoQuery =>
      'Search across deliveries, shipments, transfers and products.';

  @override
  String get searchEmpty => 'No matches';

  @override
  String get searchEmptyBody => 'Try a different keyword.';

  @override
  String get searchKindStock => 'Product';

  @override
  String get searchKindDelivery => 'Delivery';

  @override
  String get searchKindShipment => 'Shipment';

  @override
  String get searchKindPickList => 'Picking';

  @override
  String get searchKindTransfer => 'Transfer';

  @override
  String get userMgmtTitle => 'User Management';

  @override
  String get userMgmtEmpty => 'No users yet';

  @override
  String get userMgmtEmptyBody =>
      'Users appear here once they sign in for the first time.';

  @override
  String get userMgmtAddRole => 'Add role';

  @override
  String get userMgmtNoRoles => 'No role assigned';

  @override
  String get userMgmtAllRolesHeld => 'This user already holds every role.';

  @override
  String get userMgmtRemoveRoleTitle => 'Remove role?';

  @override
  String userMgmtRemoveRoleBody(String role, String name) {
    return 'Remove $role from $name?';
  }

  @override
  String get userMgmtRemoveRoleAction => 'Remove';

  @override
  String get userMgmtWarehousesLabel => 'Warehouse access';

  @override
  String get userMgmtAddWarehouse => 'Add warehouse';

  @override
  String get userMgmtNoWarehouses =>
      'No warehouse assigned (the administrator still sees every warehouse; anyone else sees none)';

  @override
  String get userMgmtAllWarehousesHeld =>
      'This user already has every warehouse.';

  @override
  String get userMgmtRemoveWarehouseTitle => 'Remove warehouse access?';

  @override
  String userMgmtRemoveWarehouseBody(String warehouse, String name) {
    return 'Remove $warehouse from $name?';
  }

  @override
  String get userMgmtRemoveWarehouseAction => 'Remove';

  @override
  String get connectorsTitle => 'Connectors';

  @override
  String get connectorsEmpty => 'No connectors registered';

  @override
  String get connectorsEmptyBody =>
      'External systems will appear here once registered.';

  @override
  String get connectorNoAdapterYet =>
      'No adapter implemented yet — this only registers the connection, nothing syncs.';

  @override
  String get connectorEnabled => 'Enabled';

  @override
  String get connectorDisabled => 'Disabled';

  @override
  String get connectorNeverRun => 'Never run';

  @override
  String get aiReviewTitle => 'AI Review';

  @override
  String get aiReviewEmpty => 'Nothing waiting for review';

  @override
  String get aiReviewEmptyBody =>
      'AI-extracted results appear here until a person confirms or rejects them.';

  @override
  String aiReviewLinesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines extracted',
      one: '$count line extracted',
    );
    return '$_temp0';
  }

  @override
  String aiReviewConfidence(String percent) {
    return 'Confidence $percent%';
  }

  @override
  String get aiReviewConfirm => 'Confirm';

  @override
  String get aiReviewReject => 'Reject';

  @override
  String get aiReviewRejectTitle => 'Reject this result?';

  @override
  String get aiReviewRejectHint => 'Reason (optional)';

  @override
  String get aiReviewConfirmed => 'Confirmed';

  @override
  String get aiReviewRejected => 'Rejected';

  @override
  String get featPutaway => 'Put-away';

  @override
  String get featPutawayDesc => 'Assign received stock to shelf locations';

  @override
  String get nextStepPutaway => 'Put-away';

  @override
  String get nextStepPacking => 'Packing';

  @override
  String get nextStepInspection => 'Inspection';

  @override
  String get putawayTitle => 'Put-away';

  @override
  String get putawayNeedsWarehouse => 'Pick a warehouse first';

  @override
  String get putawayNeedsWarehouseBody =>
      'Put-away happens inside a single warehouse. Choose one with the warehouse switcher above.';

  @override
  String get putawayLocationsOff => 'This warehouse does not use locations';

  @override
  String get putawayLocationsOffBody =>
      'There is no put-away step without shelves. Enable location management in the warehouse settings and work will show up here.';

  @override
  String get putawayEmpty => 'Nothing awaits put-away';

  @override
  String get putawayEmptyBody =>
      'Every received item is already assigned to a location.';

  @override
  String putawayPendingCount(int count) {
    return '$count items';
  }

  @override
  String get putawayQueueHint =>
      'Received stock with no location yet. Tap an item and scan the shelf.';

  @override
  String get putawayPendingLabel => 'to put away';

  @override
  String get putawayNoSuggestion => 'No suggested location';

  @override
  String putawaySuggested(String code) {
    return 'Suggested: $code';
  }

  @override
  String get putawayScanLocation => 'Scan the location';

  @override
  String get putawayScanLocationHint => 'Scan the shelf barcode';

  @override
  String putawayBinNotFound(String code) {
    return 'No location \"$code\" in this warehouse';
  }

  @override
  String putawayBinInactive(String code) {
    return '$code is an inactive location';
  }

  @override
  String get putawayBinCurrent => 'Currently on this shelf';

  @override
  String get putawayBinEmpty => 'Empty';

  @override
  String get putawayThisTime => 'Quantity going in';

  @override
  String putawayOfPending(int pending) {
    return '/ $pending left';
  }

  @override
  String get putawayQuantityRequired => 'Enter a quantity of 1 or more';

  @override
  String putawayQuantityTooLarge(int max) {
    return 'Only $max awaits put-away';
  }

  @override
  String get putawayConfirm => 'Confirm put-away';

  @override
  String putawayConfirmed(int quantity, String bin, int pendingAfter) {
    return 'Put $quantity into $bin ($pendingAfter left)';
  }

  @override
  String get actionOk => 'OK';

  @override
  String scanWrongItem(String expected) {
    return 'Different item (expected $expected)';
  }

  @override
  String scanExpecting(String expected) {
    return 'Expecting $expected — line it up in the frame';
  }

  @override
  String get scanNothingYet => 'Nothing scanned yet';

  @override
  String scanAcceptedCount(int count) {
    return '$count scanned';
  }

  @override
  String get scanResultOk => 'OK';

  @override
  String get scanResultDuplicate => 'Duplicate (ignored)';

  @override
  String get scanResultNg => 'NG';

  @override
  String get scanManualEntry => 'Type it in';

  @override
  String get scanManualEntryHint => 'JAN / barcode';

  @override
  String get scanDone => 'Done';

  @override
  String get pickScanToConfirm => 'Scan this item\'s JAN to confirm a quantity';

  @override
  String get pickScanned => 'Scan confirmed';

  @override
  String get pickScanAction => 'Scan';

  @override
  String get taskInboundPlanned => 'Inbound due';

  @override
  String get actionEdit => 'Edit';

  @override
  String get autopackAction => 'Calculate cartons';

  @override
  String autopackTotal(int total) {
    return '$total units in total';
  }

  @override
  String get autopackPerCarton => 'Units per carton';

  @override
  String get autopackHint =>
      'Enter how many fit in one carton and the box count is worked out for you.';

  @override
  String autopackBoxes(int boxes) {
    return '$boxes cartons';
  }

  @override
  String autopackEven(int per) {
    return '$per per carton';
  }

  @override
  String autopackSplit(int full, int per, int last) {
    return '$full × $per plus $last in the last carton';
  }

  @override
  String get autopackConfirm => 'Create these cartons';

  @override
  String autopackDone(int boxes, int per) {
    return 'Created $boxes cartons ($per each)';
  }

  @override
  String get printCartonLabels => 'Print every carton label';

  @override
  String get printThisLabel => 'Label';

  @override
  String get shipmentParcelsAction => 'Lot history';

  @override
  String get shipmentParcelsTitle => 'Lot history';

  @override
  String get shipmentParcelsEmpty => 'Not shipped yet';

  @override
  String get shipmentParcelsEmptyBody =>
      'Once shipping is confirmed, the lots and serials that actually left will show up here.';

  @override
  String get shipmentParcelReversalTag => 'Reversed';

  @override
  String get shipLogisticsSection => 'Shipping details';

  @override
  String get shipLogisticsUnset => 'Not set';

  @override
  String get shipWeight => 'Weight';

  @override
  String shipWeightKg(double kg) {
    final intl.NumberFormat kgNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString kg';
  }

  @override
  String get shipWeightInvalid => 'Enter a weight of 0 or more';

  @override
  String get shipCarrier => 'Carrier';

  @override
  String get shipTracking => 'Tracking number';

  @override
  String get auditEventAiAnalysisCompleted => 'AI analysis completed';

  @override
  String get auditEventAiConfirmed => 'AI result confirmed';

  @override
  String get auditEventAiRejected => 'AI result rejected';

  @override
  String get auditEventAttachmentUploaded => 'Photo attached';

  @override
  String get auditEventCountCancelled => 'Cycle count cancelled';

  @override
  String get auditEventCountCompleted => 'Cycle count completed';

  @override
  String get auditEventCountStarted => 'Cycle count started';

  @override
  String get auditEventInspectionConfirmed => 'Inspection confirmed';

  @override
  String get auditEventInspectionStarted => 'Inspection started';

  @override
  String get auditEventInventoryAdjusted => 'Stock adjusted';

  @override
  String get auditEventPartnerCreated => 'Partner created';

  @override
  String get auditEventPartnerUpdated => 'Partner updated';

  @override
  String get auditEventPickListCancelled => 'Picking cancelled';

  @override
  String get auditEventPickListCompleted => 'Picking completed';

  @override
  String get auditEventPickListStarted => 'Picking started';

  @override
  String get auditEventProductCreated => 'Product created';

  @override
  String get auditEventProductUpdated => 'Product updated';

  @override
  String get auditEventPurchaseOrderApproved => 'Purchase order approved';

  @override
  String get auditEventPurchaseOrderCancelled => 'Purchase order cancelled';

  @override
  String get auditEventPurchaseOrderCompleted => 'Purchase order completed';

  @override
  String get auditEventPurchaseOrderCreated => 'Purchase order created';

  @override
  String get auditEventPurchaseOrderRejected => 'Purchase order rejected';

  @override
  String get auditEventPurchaseOrderSubmitted => 'Purchase order submitted';

  @override
  String get auditEventPutawayConfirmed => 'Put-away confirmed';

  @override
  String get auditEventReceivingCancelled => 'Receipt cancelled';

  @override
  String get auditEventReceivingConfirmed => 'Receipt confirmed';

  @override
  String get auditEventReportDeleted => 'Report deleted';

  @override
  String get auditEventReportSaved => 'Report saved';

  @override
  String get auditEventSalesOrderApproved => 'Sales order approved';

  @override
  String get auditEventSalesOrderCancelled => 'Sales order cancelled';

  @override
  String get auditEventSalesOrderCompleted => 'Sales order completed';

  @override
  String get auditEventSalesOrderCreated => 'Sales order created';

  @override
  String get auditEventSalesOrderRejected => 'Sales order rejected';

  @override
  String get auditEventSalesOrderSubmitted => 'Sales order submitted';

  @override
  String get auditEventShipmentAutopacked => 'Cartons auto-packed';

  @override
  String get auditEventShipmentCancelled => 'Shipment cancelled';

  @override
  String get auditEventShipmentCompleted => 'Shipment completed';

  @override
  String get auditEventShipmentLogisticsSet => 'Shipping details set';

  @override
  String get auditEventTransferApproved => 'Transfer approved';

  @override
  String get auditEventTransferCancelled => 'Transfer cancelled';

  @override
  String get auditEventTransferCreated => 'Transfer created';

  @override
  String get auditEventTransferPickingStarted => 'Transfer picking started';

  @override
  String get auditEventTransferReceived => 'Transfer received';

  @override
  String get auditEventTransferReceivingStarted => 'Transfer receiving started';

  @override
  String get auditEventTransferRejected => 'Transfer rejected';

  @override
  String get auditEventTransferShipped => 'Transfer shipped';

  @override
  String get auditEventTransferSubmitted => 'Transfer submitted';

  @override
  String get auditEventUserRoleAssigned => 'Role assigned';

  @override
  String get auditEventUserRoleRevoked => 'Role revoked';

  @override
  String get auditEventUserWarehouseAssigned => 'Warehouse access granted';

  @override
  String get auditEventUserWarehouseRevoked => 'Warehouse access revoked';

  @override
  String get auditEventWorkOrderCancelled => 'Kitting cancelled';

  @override
  String get auditEventWorkOrderCompleted => 'Work order completed';

  @override
  String get auditEventWorkOrderCreated => 'Work order created';

  @override
  String get auditEventWorkOrderStarted => 'Work order started';

  @override
  String get dashNotificationsTitle => 'Notifications';

  @override
  String get dashNotificationsEmpty => 'Nothing needs attention right now';

  @override
  String notifCount(int count) {
    return '$count';
  }

  @override
  String get notifFailedInspection => 'Failed inspections';

  @override
  String get notifOutstandingPlans => 'Inbound outstanding';

  @override
  String get notifPutawayPending => 'Awaiting put-away';

  @override
  String get notifOpenPicking => 'Open picking';

  @override
  String get sidebarCollapse => 'Collapse menu';

  @override
  String get sidebarExpand => 'Expand menu';

  @override
  String get menuFilter => 'Filter menu';

  @override
  String get menuFilterNoMatch => 'No matching menu item';

  @override
  String get unknownLocation =>
      'That screen could not be found. Pick one from the menu instead.';

  @override
  String get close => 'Close';

  @override
  String get shortcutsTitle => 'Keyboard shortcuts';

  @override
  String get shortcutsHelp => 'Show keyboard shortcuts';

  @override
  String get shortcutFocusScan => 'Focus the scan box';

  @override
  String get shortcutToggleSidebar => 'Collapse or expand the menu';

  @override
  String get shortcutGlobalSearch => 'Open cross-entity search';

  @override
  String get shortcutSwitchTab => 'Switch to the Nth tab';

  @override
  String get shortcutShowHelp => 'Show this list';

  @override
  String get productSku => 'SKU';

  @override
  String get productSkuHint => 'Internal code (optional)';

  @override
  String get productTracking => 'Tracking';

  @override
  String get trackUntracked => 'Untracked';

  @override
  String get trackLot => 'Lot';

  @override
  String get trackSerial => 'Serial';

  @override
  String get trackLotAndSerial => 'Lot + serial';

  @override
  String get trackExpiry => 'Expiry';

  @override
  String get productBaseUnit => 'Base unit';

  @override
  String get productRequiresInspection => 'Require inspection on arrival';

  @override
  String get productRequiresInspectionHint =>
      'When on, goods of this product arrive held for QC (QC_PENDING) and cannot be picked or shipped until inspection is complete.';

  @override
  String get productPickingRule => 'Picking order';

  @override
  String get productPickingRuleHint =>
      'The default order stock is drawn from. A warehouse can override this separately.';

  @override
  String get pickRuleFifo => 'First in, first out (FIFO)';

  @override
  String get pickRuleFefo => 'Soonest expiry first (FEFO)';

  @override
  String get pickRuleLifo => 'Last in, first out (LIFO)';

  @override
  String get pickRuleManual => 'Chosen each time (MANUAL)';

  @override
  String productCodeCount(int count) {
    return '$count codes';
  }

  @override
  String productPackUnit(String code, String factor, String base) {
    return '$code = $factor $base';
  }

  @override
  String productScanAlreadyUsed(String name) {
    return 'This code already belongs to \"$name\"';
  }

  @override
  String get stockPositionTitle => 'Stock position';

  @override
  String get stockAvailable => 'Available';

  @override
  String get stockReserved => 'Reserved';

  @override
  String get stockAllocated => 'Allocated';

  @override
  String get stockUnavailable => 'Unavailable';

  @override
  String get stockOverPromised => 'More is promised than can ship';

  @override
  String get stockNotLinkedToProduct =>
      'This JAN is not in the product library yet';

  @override
  String stockPositionLot(String code) {
    return 'Lot $code';
  }

  @override
  String get stockPositionNoParcels => 'No parcels yet';

  @override
  String get productDetailTitle => 'Product';

  @override
  String get productEdit => 'Edit';

  @override
  String get productBarcodesSection => 'Barcodes';

  @override
  String get productBarcodeAdd => 'Add a code';

  @override
  String get productBarcodePrimary => 'Primary';

  @override
  String get productBarcodeType => 'Type';

  @override
  String get productBarcodeUnit => 'Unit (optional)';

  @override
  String productBarcodeQtyPerScan(String qty) {
    return '1 scan = $qty';
  }

  @override
  String get productBarcodeRemoveQ => 'Remove this code?';

  @override
  String get productBarcodeRemoveBody =>
      'Scanning this code will no longer find the product. The product itself stays.';

  @override
  String get productBarcodeEmpty => 'No codes yet';

  @override
  String get productUnitsSection => 'Units';

  @override
  String get productUnitAdd => 'Add a unit';

  @override
  String get productUnitFactor => 'Conversion';

  @override
  String get productUnitBase => 'Base';

  @override
  String get productUnitRemoveQ => 'Remove this unit?';

  @override
  String get productUnitRemoveBody =>
      'This pack size will no longer be selectable. The base unit, or a unit still named by a barcode, cannot be removed.';

  @override
  String get productLotsSection => 'Lots';

  @override
  String get productLotsEmpty => 'No lots recorded yet';

  @override
  String productLotExpiryOn(String date) {
    return 'Expires $date';
  }

  @override
  String productLotDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String get productLotExpired => 'Expired';

  @override
  String productLotSerialCount(int count) {
    return '$count serials';
  }

  @override
  String get productSerialsSection => 'Serial numbers';

  @override
  String get productSerialsEmpty => 'No serial numbers recorded yet';

  @override
  String get productSerialFilterAll => 'All';

  @override
  String get serialInStock => 'In stock';

  @override
  String get serialShipped => 'Shipped';

  @override
  String get serialReturned => 'Returned';

  @override
  String get serialScrapped => 'Scrapped';

  @override
  String get serialHold => 'Hold';

  @override
  String get productSerialChangeStatus => 'Change status';

  @override
  String get productSerialStatus => 'Status';

  @override
  String get productSerialNote => 'Note (optional)';

  @override
  String get whpSection => 'In this warehouse';

  @override
  String get whpNone => 'No special handling in this warehouse';

  @override
  String get whpNoWarehouse => 'Pick a warehouse to set this';

  @override
  String get whpEdit => 'Set up';

  @override
  String get whpDefaultLocation => 'Default location';

  @override
  String get whpDefaultLocationHint => 'The code on the rack (empty to clear)';

  @override
  String get whpMinStock => 'Min stock';

  @override
  String get whpReorderPoint => 'Reorder point';

  @override
  String get whpMaxStock => 'Max stock';

  @override
  String get whpPickPriority => 'Pick priority';

  @override
  String get whpPutawayRule => 'Put-away rule';

  @override
  String get putawayManual => 'Manual';

  @override
  String get putawayFixed => 'Fixed location';

  @override
  String get putawayConsolidate => 'Consolidate';

  @override
  String get putawayNearestEmpty => 'Nearest empty';

  @override
  String get whpLeadTime => 'Lead time (days)';

  @override
  String get whpSupplier => 'Preferred supplier';

  @override
  String get whpClear => 'Remove these settings';

  @override
  String get whpClearQ => 'Remove this warehouse\'s settings?';

  @override
  String get whpClearBody =>
      'The default location and reorder point go, and it drops off the replenishment list.';

  @override
  String get whpNeedsReorder => 'Below the reorder point';

  @override
  String get featExpiringLots => 'Expiry watch';

  @override
  String get featExpiringLotsDesc =>
      'Lots that are expiring or already past their date';

  @override
  String get featReservations => 'Reservations';

  @override
  String get featReservationsDesc =>
      'Stock promised to orders, and which parcels will supply it';

  @override
  String get featLocations => 'Locations';

  @override
  String get featLocationsDesc =>
      'The zone / aisle / rack / shelf tree and what each is for';

  @override
  String get featReplenishment => 'Replenishment';

  @override
  String get featReplenishmentDesc =>
      'Products below their reorder point, and how much to order';

  @override
  String get featStockReconciliation => 'Stock reconciliation';

  @override
  String get featStockReconciliationDesc =>
      'Where stock levels and stock units disagree';

  @override
  String get expiryTitle => 'Expiry watch';

  @override
  String expiryHorizon(int days) {
    return 'Within $days days';
  }

  @override
  String get expiryEmpty => 'Nothing is expiring';

  @override
  String get expiryEmptyBody =>
      'No lot reaches its date in this window. Widen it to look further ahead.';

  @override
  String expiryExpiredCount(int count) {
    return '$count expired';
  }

  @override
  String expirySoonCount(int count) {
    return '$count expiring soon';
  }

  @override
  String get reservationsTitle => 'Reservations';

  @override
  String get reservationsEmpty => 'No reservations';

  @override
  String get reservationsEmptyBody =>
      'Stock promised to orders and shipments appears here.';

  @override
  String get reservationStatusActive => 'Active';

  @override
  String get reservationStatusFulfilled => 'Fulfilled';

  @override
  String get reservationStatusReleased => 'Released';

  @override
  String get reservationStatusAll => 'All';

  @override
  String get reservationLapsed => 'Lapsed';

  @override
  String reservationFor(String type, String id) {
    return '$type $id';
  }

  @override
  String get refSalesOrder => 'Sales order';

  @override
  String get refShipment => 'Shipment';

  @override
  String get refTransfer => 'Transfer';

  @override
  String get refWorkOrder => 'Work order';

  @override
  String get refManual => 'Manual';

  @override
  String reservationQuantity(String qty) {
    return 'Reserved $qty';
  }

  @override
  String reservationAllocated(String qty) {
    return 'Allocated $qty';
  }

  @override
  String reservationUnallocated(String qty) {
    return '$qty unallocated';
  }

  @override
  String reservationFulfilled(String qty) {
    return 'Shipped $qty';
  }

  @override
  String get reservationRelease => 'Release';

  @override
  String get reservationReleaseQ => 'Release this reservation?';

  @override
  String get reservationReleaseBody =>
      'The held stock becomes available again and its allocations are dropped. The record stays.';

  @override
  String get reservationFulfil => 'Mark as fulfilled';

  @override
  String get reservationFulfilTitle => 'Record it as fulfilled';

  @override
  String get reservationFulfilBody =>
      'This moves no stock. The shipment recorded that separately — this only records that the promise was kept.';

  @override
  String get reservationFulfilQuantity => 'Quantity';

  @override
  String get reservationAllocationsTitle => 'Allocated from';

  @override
  String get reservationNoAllocations => 'No parcels chosen yet';

  @override
  String get overAllocatedTitle => 'Over-allocated';

  @override
  String get overAllocatedBody =>
      'Stock fell below what was allocated — a shipment took it first. Release an allocation or replace the stock.';

  @override
  String overAllocatedRow(String quantity, String allocated, String over) {
    return '$quantity on hand / $allocated allocated ($over over)';
  }

  @override
  String get stockReconciliationTitle => 'Stock reconciliation';

  @override
  String get stockReconciliationEmpty => 'No discrepancies';

  @override
  String get stockReconciliationEmptyBody =>
      'Stock levels and stock units agree.';

  @override
  String get stockReconciliationReasonUnlinked => 'JAN not linked to a product';

  @override
  String get stockReconciliationReasonDrift => 'Quantity drift';

  @override
  String stockReconciliationLevels(int qty) {
    return 'Stock level $qty';
  }

  @override
  String stockReconciliationUnits(int qty) {
    return 'Stock units $qty';
  }

  @override
  String stockReconciliationDrift(String diff) {
    return 'Diff $diff';
  }

  @override
  String get locationsTitle => 'Locations';

  @override
  String get locationsEmpty => 'No locations yet';

  @override
  String get locationsEmptyBody =>
      'Zones and shelves appear here as a tree once they exist.';

  @override
  String get locationsNoWarehouse => 'Pick a warehouse to see its locations';

  @override
  String get locationAdd => 'Add a location';

  @override
  String get locationCode => 'Code';

  @override
  String get locationName => 'Name (optional)';

  @override
  String get locationType => 'Type';

  @override
  String get locationParent => 'Parent (optional)';

  @override
  String get locationBarcode => 'Label barcode (optional)';

  @override
  String get locationShowInactive => 'Show inactive';

  @override
  String get binStockAction => 'Stock by bin';

  @override
  String get binStockTitle => 'Stock by bin';

  @override
  String get binStockEmpty => 'This warehouse has no locations';

  @override
  String get binStockBinEmpty => 'Empty';

  @override
  String binStockTotalUnits(int qty) {
    return '$qty total';
  }

  @override
  String get locationPickable => 'Pickable';

  @override
  String get locationReceivable => 'Receivable';

  @override
  String get locationShipping => 'Shipping';

  @override
  String get locationQuarantine => 'Quarantine';

  @override
  String get locationVirtual => 'Virtual';

  @override
  String get locationInactive => 'Inactive';

  @override
  String locationOnHand(String qty) {
    return '$qty on hand';
  }

  @override
  String get locTypeStorage => 'Storage';

  @override
  String get locTypePicking => 'Picking';

  @override
  String get locTypeReceiving => 'Receiving';

  @override
  String get locTypeQc => 'QC';

  @override
  String get locTypePacking => 'Packing';

  @override
  String get locTypeShipping => 'Shipping';

  @override
  String get locTypeQuarantine => 'Quarantine';

  @override
  String get locTypeDamaged => 'Damaged';

  @override
  String get locTypeReturn => 'Return';

  @override
  String get locTypeTransit => 'Transit';

  @override
  String get locTypeVirtual => 'Virtual';

  @override
  String get replenishmentTitle => 'Replenishment';

  @override
  String get replenishmentEmpty => 'Nothing needs reordering';

  @override
  String get replenishmentEmptyBody =>
      'Every product with a reorder point is above it.';

  @override
  String replenishmentSuggest(String qty) {
    return 'Order $qty';
  }

  @override
  String replenishmentShortfall(String qty) {
    return '$qty below the line';
  }

  @override
  String replenishmentBlocked(String qty) {
    return '$qty of it blocked';
  }

  @override
  String replenishmentLeadTime(int days) {
    return '$days days lead time';
  }

  @override
  String get replenishmentNoWarehouse =>
      'Pick a warehouse to see its suggestions';

  @override
  String get exceptionsTitle => 'Exceptions';

  @override
  String get exceptionsEmpty => 'No open exceptions';

  @override
  String get exceptionsEmptyBody =>
      'Discrepancies found during receiving, QC or put-away appear here.';

  @override
  String get exceptionsNoWarehouse => 'Choose a warehouse to see this';

  @override
  String get exceptionsAllCategories => 'All stages';

  @override
  String get exceptionCategoryReceiving => 'Receiving';

  @override
  String get exceptionCategoryQc => 'QC';

  @override
  String get exceptionCategoryPutaway => 'Put-away';

  @override
  String get exceptionShowClosed => 'Show closed as well';

  @override
  String get exceptionSeverityBlocker => 'Blocker';

  @override
  String get exceptionSeverityWarning => 'Warning';

  @override
  String get exceptionSeverityInfo => 'Info';

  @override
  String get exceptionAcknowledge => 'Acknowledge';

  @override
  String get exceptionAcknowledged => 'Acknowledged';

  @override
  String get exceptionResolve => 'Record decision';

  @override
  String get exceptionResolved => 'Resolved';

  @override
  String get exceptionCancelled => 'Cancelled';

  @override
  String get exceptionResolveTitle => 'Record what was decided';

  @override
  String get exceptionResolutionLabel => 'Decision';

  @override
  String get exceptionResolutionAccepted => 'Accept as received';

  @override
  String get exceptionResolutionSupplierClaim => 'Raise with the supplier';

  @override
  String get exceptionResolutionReturned => 'Returned to supplier';

  @override
  String get exceptionResolutionScrapped => 'Scrapped';

  @override
  String get exceptionResolutionCorrected => 'Corrected the entry';

  @override
  String get exceptionResolutionRecounted => 'Recounted';

  @override
  String get exceptionResolutionNoAction => 'No action needed';

  @override
  String get exceptionNoteLabel => 'Note (optional)';

  @override
  String get exceptionNoteRequiredLabel => 'Note (required)';

  @override
  String get exceptionNoteHint => 'Say what was done';

  @override
  String get exceptionNoteRequired => 'This decision needs a note';

  @override
  String get exceptionStockNotMovedHint =>
      'This records the decision only. Moving stock is a separate adjustment.';

  @override
  String exceptionQuantity(int qty) {
    return 'Qty $qty';
  }

  @override
  String exceptionLot(String lot, String expiry) {
    return 'Lot $lot / expires $expiry';
  }

  @override
  String exceptionRaisedAt(String date) {
    return 'Raised $date';
  }

  @override
  String exceptionOpenCount(int count) {
    return '$count open';
  }

  @override
  String exceptionBlockerCount(int blockers, int open) {
    return '$blockers blocking, $open open in total';
  }

  @override
  String get exceptionRaise => 'Raise exception';

  @override
  String get exceptionRaiseTitle => 'Raise an exception';

  @override
  String get exceptionRaiseType => 'Type';

  @override
  String get exceptionRaiseJanCode => 'JAN code (optional)';

  @override
  String get exceptionRaiseQuantity => 'Quantity (optional)';

  @override
  String get exceptionRaiseNoTypes => 'No exception types to raise';

  @override
  String get exceptionCancel => 'Cancel it';

  @override
  String get exceptionCancelTitle => 'Cancel this exception?';

  @override
  String get exceptionCancelBody =>
      'For one raised by mistake. No resolution is recorded.';

  @override
  String get exceptionCancelReasonLabel => 'Reason (optional)';

  @override
  String get featExceptions => 'Exceptions';

  @override
  String get featExceptionsDesc =>
      'Work through discrepancies from receiving, QC and put-away';

  @override
  String get heldStockTitle => 'Stock that cannot ship';

  @override
  String get heldStockEmpty => 'Nothing is held';

  @override
  String get heldStockEmptyBody =>
      'Stock awaiting inspection, on hold, quarantined or damaged is listed here. It cannot ship.';

  @override
  String get heldStockNoWarehouse => 'Choose a warehouse to see this';

  @override
  String get qcEffectTitle => 'What moved';

  @override
  String get qcEffectNothingMoved =>
      'Nothing moved: what was judged was not sitting in QC-pending stock.';

  @override
  String get featHeldStock => 'Held for QC';

  @override
  String get featHeldStockDesc =>
      'See the stock that cannot ship until QC releases it';

  @override
  String heldStockTotal(int units, int parcels) {
    return '$units units in $parcels parcels cannot ship';
  }

  @override
  String heldStockQuantity(int qty) {
    return '$qty';
  }

  @override
  String heldStockLot(String lot) {
    return 'Lot $lot';
  }

  @override
  String heldStockExpiry(String date) {
    return 'Expires $date';
  }

  @override
  String heldStockDays(int days) {
    return 'held ${days}d';
  }

  @override
  String qcWillHold(int qty) {
    return 'Completing this moves $qty failed units out of shippable stock';
  }

  @override
  String qcEffectReleased(int qty) {
    return '$qty units released and now shippable';
  }

  @override
  String qcEffectHeld(int qty, String status) {
    return '$qty units held as $status';
  }

  @override
  String qcEffectNotHeld(int qty) {
    return '$qty of those were not held, so nothing moved for them';
  }

  @override
  String get putawayNoSuggestionBody => 'No bin in this warehouse can take it';

  @override
  String get putawayNoHeldBin =>
      'No bin here can hold stock that cannot ship (QC hold, damaged, …)';

  @override
  String putawayLot(String lot) {
    return 'Lot $lot';
  }

  @override
  String get parcelAddTitle => 'Record a parcel';

  @override
  String get parcelAdd => 'Add parcel';

  @override
  String get parcelRemove => 'Remove this parcel';

  @override
  String get parcelQuantity => 'Quantity';

  @override
  String get parcelQuantityRequired => 'Enter a quantity';

  @override
  String get parcelLot => 'Lot (optional)';

  @override
  String get parcelLotHint => 'The lot printed on the carton';

  @override
  String get parcelExpiry => 'Expiry (optional)';

  @override
  String get parcelExpiryNone => 'Not entered';

  @override
  String get parcelSerial => 'Serial (optional)';

  @override
  String get parcelSerialHelp => 'A serial is one unit';

  @override
  String get parcelSerialIsOne => 'A serial is recorded one unit at a time';

  @override
  String get parcelLocation => 'Location (optional)';

  @override
  String get parcelLocationHint => 'The code on the rack or area';

  @override
  String get parcelDamaged => 'Arrived damaged';

  @override
  String get parcelDamagedHelp => 'Recorded as damaged, and cannot ship.';

  @override
  String get parcelNote => 'Note (optional)';

  @override
  String get parcelNoneYet => 'No lot or serial recorded';

  @override
  String get parcelAllAttributed => 'All attributed';

  @override
  String parcelUnattributed(int qty) {
    return '$qty unattributed';
  }

  @override
  String parcelOverLine(int parcelled, int counted) {
    return 'Parcels total $parcelled, more than the $counted counted';
  }

  @override
  String parcelLotShort(String lot) {
    return 'L:$lot';
  }

  @override
  String get receiptAddParcelTooltip => 'Add a parcel';

  @override
  String get receiptDetailTitle => 'Receipt';

  @override
  String get receiptLineNoParcels => 'No lot or serial recorded';

  @override
  String get receiptParcelUnattributed => 'Unattributed';

  @override
  String get receiptUnlinkedTitle => 'Not on the order';

  @override
  String get receiptUnlinkedBody => 'Parcels that belong to no ordered line.';

  @override
  String receiptTotalUnits(int units) {
    return '$units units';
  }

  @override
  String receiptHeldUnits(int units) {
    return '$units of them cannot ship';
  }

  @override
  String receiptLinePlannedActual(int planned, int actual) {
    return '$planned planned / $actual received';
  }

  @override
  String receiptParcelLot(String lot) {
    return 'Lot $lot';
  }

  @override
  String receiptParcelExpiry(String date) {
    return 'exp $date';
  }

  @override
  String receiptParcelMovement(int id) {
    return 'ledger #$id';
  }

  @override
  String get attachmentKindPhoto => 'Photo';

  @override
  String get attachmentKindDeliveryNote => 'Delivery note';

  @override
  String get attachmentKindQcImage => 'QC photo';

  @override
  String get attachmentKindDamage => 'Damage photo';

  @override
  String get attachmentKindDocument => 'Document';

  @override
  String get attachmentKindLabel => 'Label';

  @override
  String get attachmentKindOther => 'Other';

  @override
  String get attachmentWithdraw => 'Withdraw';

  @override
  String get attachmentWithdrawQ => 'Withdraw this attachment?';

  @override
  String get attachmentWithdrawBody =>
      'It leaves the list but stays on the record.';

  @override
  String get attachmentWithdrawn => 'Attachment withdrawn';

  @override
  String get attachmentWithdrawnBadge => 'Withdrawn';

  @override
  String attachmentSize(int kb) {
    return '$kb KB';
  }

  @override
  String get attachmentNoCaption => 'No caption';

  @override
  String soApprovedWithReservations(int reserved) {
    return 'Sales order approved ($reserved reserved)';
  }

  @override
  String soApprovedWithSkips(int reserved, int skipped) {
    return 'Sales order approved ($reserved reserved, $skipped not reserved)';
  }

  @override
  String get soApprovalSkipDetail => 'Details';

  @override
  String get soSkippedLinesTitle => 'Lines not reserved';

  @override
  String get soSkipUnlinkedJan => 'No product is registered for this JAN';

  @override
  String soSkipInsufficientAvailable(int available, int requested) {
    return 'Not enough available ($available of $requested)';
  }

  @override
  String get soReservationsTitle => 'Reservations';

  @override
  String get soReservationFulfilled => 'Shipped';

  @override
  String get soCreateShipment => 'Create shipment';

  @override
  String get soCreateShipmentQ => 'Create a shipment from this sales order?';

  @override
  String soShipmentCreated(int lines) {
    return 'Shipment created ($lines lines)';
  }

  @override
  String get soOpenShipment => 'Open shipment';

  @override
  String get featWave => 'Wave picking';

  @override
  String get featWaveDesc => 'Group several shipments into one walk';

  @override
  String get waveListTitle => 'Wave picking';

  @override
  String get waveEmpty => 'No waves yet';

  @override
  String get waveEmptyBody =>
      'Group several shipments so they can be picked in one walk.';

  @override
  String get waveCreate => 'Create wave';

  @override
  String get waveChooseShipments => 'Choose shipments (multiple)';

  @override
  String get waveNoShipments => 'No shipments available';

  @override
  String get waveSelectAtLeastOne => 'Select at least one shipment';

  @override
  String waveCreated(String code, int lists) {
    return 'Wave $code created ($lists shipments)';
  }

  @override
  String waveCreatedWithSkips(String code, int lists, int skipped) {
    return 'Wave $code created ($lists joined, $skipped skipped)';
  }

  @override
  String get waveStatusOpen => 'Open';

  @override
  String get waveStatusPicking => 'In progress';

  @override
  String get waveStatusDone => 'Done';

  @override
  String get waveStatusCancelled => 'Cancelled';

  @override
  String waveListsProgress(int picked, int total) {
    return '$picked / $total lines';
  }

  @override
  String get waveUnassigned => 'Unassigned';

  @override
  String get waveAssignToMe => 'Take this wave';

  @override
  String get waveUnassign => 'Hand back';

  @override
  String get waveViewSheet => 'View pick sheet';

  @override
  String get waveSheetTitle => 'Pick sheet';

  @override
  String get waveSheetEmpty => 'Nothing pickable';

  @override
  String waveSheetTotalUnits(int total) {
    return '$total units total';
  }

  @override
  String waveSheetForOrders(int count) {
    return 'for $count shipments';
  }

  @override
  String get waveShortfallTitle => 'Shortfall';

  @override
  String waveShortfallUnits(int short) {
    return '$short short';
  }

  @override
  String get waveLists => 'Shipments in this wave';

  @override
  String get waveComplete => 'Complete wave';

  @override
  String get waveCompleteQ =>
      'Complete this wave? Every shipment in it will be closed out.';

  @override
  String waveCompleted(int count) {
    return 'Wave completed ($count)';
  }

  @override
  String get waveIncomplete => 'Some lines are still unpicked';

  @override
  String get waveCancelAction => 'Cancel wave';

  @override
  String get waveCancelQ =>
      'Cancel this wave? Its shipments are released; any picking already recorded stays.';

  @override
  String get waveCancelled => 'Wave cancelled';

  @override
  String get featDemand => 'Backorders & purchasing';

  @override
  String get featDemandDesc =>
      'Fill waiting orders from stock and buy what is short';

  @override
  String get demandTitle => 'Backorders & purchasing';

  @override
  String get demandEmpty => 'No orders are waiting';

  @override
  String get demandEmptyBody =>
      'Approved sales orders that stock could not cover gather here.';

  @override
  String get demandFillAll => 'Fill all from stock';

  @override
  String get demandFillAllQ =>
      'Free stock will be reserved for waiting orders, oldest approval first. Continue?';

  @override
  String get demandNothingToFill => 'There is no free stock to reserve';

  @override
  String demandFilled(int units) {
    return 'Reserved $units units';
  }

  @override
  String demandPoCreated(int links) {
    return 'Purchase order created (linked to $links order lines)';
  }

  @override
  String demandCreatePo(int count) {
    return 'Create purchase order ($count items)';
  }

  @override
  String get demandBackordered => 'Backordered';

  @override
  String get demandCanFillNow => 'Can fill now';

  @override
  String get demandIncoming => 'Incoming';

  @override
  String get demandToPurchase => 'To buy';

  @override
  String get demandAvailable => 'Free stock';

  @override
  String demandNeedsPurchase(int count) {
    return 'Buy $count';
  }

  @override
  String demandFillable(int count) {
    return 'Can fill $count';
  }

  @override
  String get demandCovered => 'Covered';

  @override
  String demandFillNow(int count) {
    return 'Fill from stock ($count)';
  }

  @override
  String demandWaitingOrders(int count) {
    return '$count waiting orders';
  }

  @override
  String demandLineStatus(
      int ordered, int promised, int backordered, int onOrder) {
    return 'Ordered $ordered · reserved $promised · waiting $backordered · on order $onOrder';
  }

  @override
  String get demandLineFill => 'Reserve for this order';

  @override
  String get demandLineFillQuantity => 'Quantity to reserve';

  @override
  String demandLineFillMax(int max) {
    return 'Up to $max';
  }

  @override
  String get demandPoTitle => 'Purchase for backorders';

  @override
  String get demandPoHint =>
      'Quantities start at what is still to buy. Ordering less is fine — the rest can be supplied from elsewhere.';

  @override
  String demandPoLineHint(int backordered, int toPurchase) {
    return 'Backordered $backordered · to buy $toPurchase';
  }

  @override
  String get demandQuantity => 'Quantity';

  @override
  String get demandOrdered => 'Ordered';

  @override
  String get demandPromised => 'Reserved';

  @override
  String get demandShipped => 'Shipped';

  @override
  String soSkipPartial(int reserved, int backordered) {
    return 'Reserved $reserved · backordered $backordered';
  }

  @override
  String soCreateShipmentReadyQ(int units) {
    return 'The $units reserved units not yet shipped will go on the shipment. Continue?';
  }

  @override
  String get soShipRemaining => 'Ship the rest';

  @override
  String get soFillFromStock => 'Fill from stock';

  @override
  String get soMoreActions => 'More actions';

  @override
  String get soReadyToShip => 'Ready to ship';

  @override
  String get soShipments => 'Shipments';

  @override
  String get soShipmentShipped => 'Shipped';

  @override
  String get soShipmentOpen => 'In progress';

  @override
  String get soLineUnlinked =>
      'No product record for this JAN, so nothing can be reserved';

  @override
  String soLineOnOrder(int count) {
    return 'On order $count';
  }

  @override
  String get soFillLine => 'Reserve for this line';

  @override
  String get poCreateRemainingDeliveryPlan => 'Plan the rest of the delivery';

  @override
  String get poDeliveryPlans => 'Delivery plans';

  @override
  String get poPlanReceived => 'Received';

  @override
  String get poPlanOpen => 'Awaiting';

  @override
  String get poLinePlanned => 'Planned';

  @override
  String get poLineReceived => 'Received';

  @override
  String get poLineOutstanding => 'Outstanding';

  @override
  String get poLineForOrders => 'Bought for these orders';

  @override
  String get reconOpenPurchaseOrder => 'Open purchase order';

  @override
  String get reconLinkPurchaseOrder => 'Link to purchase order';

  @override
  String get reconNoPurchaseOrderToLink => 'There is no purchase order to link';

  @override
  String reconLinkedPurchaseOrder(String number) {
    return 'Linked to $number';
  }

  @override
  String reservationAllocatedShort(int allocated, int short) {
    return 'Allocated $allocated ($short could not be found)';
  }

  @override
  String reservationAllocatedDone(int allocated) {
    return 'Allocated $allocated';
  }

  @override
  String reservationManualNoProduct(String jan) {
    return 'No product with JAN $jan';
  }

  @override
  String get reservationManualCreated => 'Reservation created';

  @override
  String get reservationManualAdd => 'Reserve manually';

  @override
  String get reservationReleaseAllocation => 'Remove allocation';

  @override
  String get reservationAllocate => 'Allocate parcels';

  @override
  String get reservationManualNote => 'Purpose / note';

  @override
  String get reservationManualSubmit => 'Reserve';

  @override
  String get demandPoNeedSupplier => 'Enter a supplier';

  @override
  String demandPoOverLinked(int linked, int quantity) {
    return 'Linked $linked is more than the $quantity ordered';
  }

  @override
  String demandPoLineOverLinked(int backordered) {
    return 'More than the $backordered this order is waiting for';
  }

  @override
  String demandPoCreateN(int count) {
    return 'Create purchase orders ($count suppliers)';
  }

  @override
  String demandPoProductHint(int backordered, int toPurchase, int incoming) {
    return 'Backordered $backordered · to buy $toPurchase · incoming $incoming';
  }

  @override
  String demandPoProductTotal(int total) {
    return 'Total for this product $total';
  }

  @override
  String get demandPoSplitSupplier => 'Split to another supplier';

  @override
  String get demandPoRemoveRow => 'Remove this supplier';

  @override
  String get demandPoLinksTitle => 'Which orders this purchase is for';

  @override
  String get demandPoAutoLink => 'Split oldest first';

  @override
  String get demandPoNoWaiting =>
      'No order is waiting — all of it is bought ahead';

  @override
  String demandPoLineWaiting(int backordered, int onOrder) {
    return 'Waiting $backordered · on order $onOrder';
  }

  @override
  String demandPoRowSummary(int linked, int ahead) {
    return 'Linked $linked · bought ahead $ahead';
  }

  @override
  String demandPosCreated(int count) {
    return 'Created $count purchase orders';
  }

  @override
  String get demandAheadOnly => 'Bought ahead only';

  @override
  String demandIncomingBreakdown(int incoming) {
    return 'Incoming $incoming (by supplier)';
  }

  @override
  String demandIncomingBreakdownAhead(int incoming, int ahead) {
    return 'Incoming $incoming ($ahead bought ahead)';
  }

  @override
  String demandIncomingPo(int outstanding) {
    return '$outstanding to come';
  }

  @override
  String demandIncomingPoAhead(int outstanding, int ahead) {
    return '$outstanding to come ($ahead ahead)';
  }

  @override
  String get demandIncomingAhead => 'Bought ahead';

  @override
  String get poLinkEditTitle => 'Link to sales orders';

  @override
  String poLinkOverOrdered(int ordered) {
    return 'More than the $ordered this order asked for';
  }

  @override
  String poLinkSaved(int linked, int reserved, int released) {
    return 'Links saved (linked $linked, reserved from arrivals $reserved, released $released)';
  }

  @override
  String poLinkLineSummary(int quantity, int received) {
    return 'Ordered $quantity · received $received';
  }

  @override
  String get poLinkHint =>
      'Arrived goods are reserved to the linked orders automatically. Changing a link moves what this purchase reserved. Unlinked quantity is bought-ahead stock for whichever order comes next.';

  @override
  String get poLinkNoCandidates =>
      'No approved order is waiting for this product';

  @override
  String poLinkCandidateStatus(
      int ordered, int promised, int backordered, int onOrder) {
    return 'Ordered $ordered · reserved $promised · waiting $backordered · on order $onOrder';
  }

  @override
  String poLinkFilled(int filled) {
    return '$filled reserved from this purchase\'s arrivals';
  }

  @override
  String get poLinkQuantity => 'Linked';

  @override
  String poLinkReleaseWarning(int count) {
    return 'Saving releases $count already reserved for this order';
  }

  @override
  String get poLinkReleaseTitle => 'Release reserved stock?';

  @override
  String get poLinkReleaseBody =>
      'Goods that already arrived and were reserved will be taken off these orders. They go to the other linked orders, or back to free stock if there are none.';

  @override
  String poLinkReleaseLine(String order, int count) {
    return '$order: release $count';
  }

  @override
  String get poLinkReleaseConfirm => 'Release and save';

  @override
  String poLineLinkedAhead(int linked, int ahead) {
    return 'Linked to orders $linked · bought ahead $ahead';
  }

  @override
  String get poLinkEdit => 'Edit links';

  @override
  String poDemandFilled(int filled) {
    return '($filled reserved on arrival)';
  }

  @override
  String get transferStatusExported => 'Exported';

  @override
  String get transferExportBadge => 'Export';

  @override
  String transferCrossBorderExport(String country) {
    return 'This crosses into $country. The goods leave stock when they ship and are not received anywhere.';
  }

  @override
  String transferCrossBorderReceived(String country) {
    return 'The warehouse in $country is set to receive cross-border goods, so this is received like any transfer.';
  }

  @override
  String get transferExportNotice =>
      'A cross-border transfer: it leaves real stock when shipped and is not received. Shipments to partners or branches abroad are recorded in “Stock abroad”, by destination card, when the card is chosen on the outbound list.';

  @override
  String get transferCrossBorderReceivedNotice =>
      'Cross-border: the destination receives cross-border goods, so this is received.';

  @override
  String transferCompletePickingExportBody(String warehouse) {
    return 'The goods leave $warehouse and are removed from stock as exported. This transfer closes without receiving.';
  }

  @override
  String get whRoleEdit => 'Country and role';

  @override
  String get whRoleSaved => 'Warehouse role saved';

  @override
  String get whRoleCountry => 'Country';

  @override
  String get whRoleCountryCode => 'Country code (2 letters)';

  @override
  String get whRoleReceivesCrossBorder =>
      'Receive cross-border transfers and hold the stock';

  @override
  String get whRoleReceivesCrossBorderHint =>
      'When off, a transfer here from another country leaves stock at the source. Turn on to ship to customers from this warehouse.';

  @override
  String get countryJP => 'Japan';

  @override
  String get countryCN => 'China';

  @override
  String get countryOther => 'Other';

  @override
  String get supplierNamesSection => 'Supplier names';

  @override
  String get supplierNamesHint =>
      'Record each supplier\'s name and code for this product to search by them and match their delivery notes. Downstream slips print our own name.';

  @override
  String get supplierNamesEmpty => 'None recorded yet';

  @override
  String get supplierNameAdd => 'Add supplier name';

  @override
  String get supplierNameEdit => 'Edit supplier name';

  @override
  String get supplierNameSaved => 'Supplier name saved';

  @override
  String get supplierNameNoSuppliers => 'Register a supplier first';

  @override
  String get supplierNameSupplier => 'Supplier';

  @override
  String get supplierNameName => 'Supplier\'s product name';

  @override
  String get supplierNameCode => 'Supplier\'s code (optional)';

  @override
  String get supplierNameNote => 'Note (optional)';

  @override
  String supplierNameCodeLabel(String code) {
    return 'Code $code';
  }

  @override
  String poLineSupplierName(String name) {
    return 'Supplier calls it: $name';
  }

  @override
  String get featVirtualStock => 'Stock abroad';

  @override
  String get featVirtualStockDesc =>
      'By destination card: what we shipped and the counts the destination gives, the estimate and how fast goods go (by month, by product or maker). Apart from our stock';

  @override
  String get virtualTitle => 'Stock abroad (virtual)';

  @override
  String get virtualExplain =>
      'Goods sent abroad have left real stock. This is a virtual figure from what Japan sent and counts typed in; it is never reserved or shipped.';

  @override
  String get virtualNoWarehouse => 'No warehouse abroad';

  @override
  String get virtualNoWarehouseBody =>
      'Set a warehouse\'s country under 国・役割 and it appears here.';

  @override
  String get virtualWarehouse => 'Warehouse';

  @override
  String get virtualFromMonth => 'From month';

  @override
  String get virtualToMonth => 'To month';

  @override
  String virtualRangeTotal(String from, String to) {
    return 'Total $from – $to';
  }

  @override
  String get virtualByMonth => 'By month';

  @override
  String get virtualByProduct => 'By product';

  @override
  String get virtualEmpty => 'Nothing recorded in this range';

  @override
  String get virtualOpening => 'Opening';

  @override
  String get virtualArrived => 'From Japan';

  @override
  String get virtualAdjusted => 'Typed in';

  @override
  String get virtualCountDiff => 'Count gap';

  @override
  String get virtualClosing => 'Closing';

  @override
  String get virtualMonth => 'Month';

  @override
  String virtualProductLine(int opening, int arrived, int change) {
    return 'Opening $opening · from Japan +$arrived · change $change';
  }

  @override
  String virtualLastCount(String date, int counted) {
    return 'Last count $date: $counted';
  }

  @override
  String get virtualRecord => 'Enter count or change';

  @override
  String get virtualRecorded => 'Recorded';

  @override
  String get virtualHistory => 'History';

  @override
  String virtualBalanceThatDay(int balance) {
    return 'That day $balance';
  }

  @override
  String virtualEntryExport(int quantity, String number) {
    return 'From Japan +$quantity ($number)';
  }

  @override
  String virtualEntryCount(int counted) {
    return 'Counted $counted';
  }

  @override
  String virtualEntryAdjust(String change) {
    return 'Change $change';
  }

  @override
  String get virtualTypeCount => 'Count';

  @override
  String get virtualTypeAdjust => 'Change';

  @override
  String get virtualTypeCountHint =>
      'The number actually there on that day. The figure is counted on from it.';

  @override
  String get virtualTypeAdjustHint =>
      'A shipment out or in that you know about.';

  @override
  String get virtualAdjustOut => 'Out (−)';

  @override
  String get virtualAdjustIn => 'In (+)';

  @override
  String get virtualCountedQuantity => 'Counted';

  @override
  String get virtualAdjustQuantity => 'Quantity';

  @override
  String get virtualDate => 'Date';

  @override
  String get virtualNote => 'Note (optional)';

  @override
  String get chartStockTitle => 'Stock by product';

  @override
  String get chartByWarehouse => 'By warehouse';

  @override
  String get chartByState => 'By state';

  @override
  String get chartShowTable => 'Show as table';

  @override
  String get chartShowChart => 'Show as chart';

  @override
  String get chartEmpty => 'No product holds stock yet';

  @override
  String chartUnregisteredNote(int jans, String units) {
    return '$jans JANs with no product record ($units units) are not in the chart';
  }

  @override
  String get chartUnregisteredAction => 'Register';

  @override
  String chartTopOf(int shown, int total) {
    return 'Top $shown of $total products by stock';
  }

  @override
  String get chartFree => 'Free';

  @override
  String get chartReserved => 'Reserved';

  @override
  String get chartUnusable => 'Not usable (held / QC)';

  @override
  String get chartVirtualAbroad => 'Abroad (virtual)';

  @override
  String chartWarehouseVirtual(String name) {
    return '$name (virtual)';
  }

  @override
  String get chartOther => 'Other';

  @override
  String get chartProduct => 'Product';

  @override
  String get chartTotal => 'Total';

  @override
  String get recentPoTitle => 'Recent purchase orders';

  @override
  String get recentPoEmpty => 'No purchase orders yet';

  @override
  String recentPoDestination(String warehouse, String country) {
    return 'To $warehouse$country';
  }

  @override
  String recentPoExpected(String date) {
    return 'Due $date';
  }

  @override
  String recentPoReceived(String received, String ordered) {
    return 'Received $received / $ordered';
  }

  @override
  String get recentPoOpenAll => 'All purchase orders';

  @override
  String whTotalsCountry(String country) {
    return 'Total ($country)';
  }

  @override
  String chartTopOfCountry(String country, int shown, int total) {
    return '$country: top $shown of $total products by stock';
  }

  @override
  String dashOverviewCountry(String country) {
    return 'Overview ($country)';
  }

  @override
  String get heldStatusQcPending => 'Awaiting inspection';

  @override
  String get heldStatusHold => 'On hold';

  @override
  String get heldStatusQuarantine => 'Quarantined';

  @override
  String get heldStatusDamaged => 'Damaged';

  @override
  String get heldStatusExpired => 'Expired';

  @override
  String get heldStatusBlocked => 'Blocked';

  @override
  String get heldAwaitsInspection => 'Decided by its inspection';

  @override
  String get heldDispose => 'Resolve';

  @override
  String dispTitle(String name) {
    return 'Resolve $name';
  }

  @override
  String get dispQuantity => 'Quantity';

  @override
  String dispMax(int qty) {
    return 'Up to $qty';
  }

  @override
  String get dispRelease => 'Release as good';

  @override
  String get dispHold => 'Put on hold';

  @override
  String get dispQuarantine => 'Quarantine';

  @override
  String get dispDamaged => 'Mark damaged';

  @override
  String get dispScrap => 'Write off';

  @override
  String get dispReturn => 'Return to supplier';

  @override
  String get dispReason => 'Reason, return number…';

  @override
  String get dispReasonRequired =>
      'A reason is required to write off or return';

  @override
  String dispOverMax(int qty) {
    return 'No more than $qty';
  }

  @override
  String get dispConfirm => 'Apply';

  @override
  String dispDone(int qty) {
    return '$qty resolved';
  }

  @override
  String get mvScrap => 'Write-off';

  @override
  String get mvReturnToSupplier => 'Return to supplier';

  @override
  String get bulkQcTitle => 'Bulk inspection';

  @override
  String get bulkQcGroupDate => 'Arrival date';

  @override
  String get bulkQcGroupPo => 'Purchase order';

  @override
  String get bulkQcAllDates => 'All arrival dates';

  @override
  String get bulkQcAllPos => 'All purchase orders';

  @override
  String get bulkQcNoPo => 'No purchase order';

  @override
  String bulkQcProductFilter(String name) {
    return 'Product: $name';
  }

  @override
  String get bulkQcScanHint => 'Scan a JAN to narrow to one product';

  @override
  String get bulkQcNoMatch => 'Nothing awaits inspection for this JAN';

  @override
  String get bulkQcSelectAll => 'Select all';

  @override
  String get bulkQcSelectNone => 'Clear selection';

  @override
  String bulkQcSummary(int lines, int units) {
    return '$lines lines selected · $units units';
  }

  @override
  String get bulkQcPass => 'Pass the selection as good';

  @override
  String get bulkQcConfirmTitle => 'Pass these as good?';

  @override
  String bulkQcConfirmBody(int lines, int units) {
    return '$lines lines ($units units) will be settled as good and become shippable at once. Lines you did not select stay waiting for inspection.';
  }

  @override
  String bulkQcDone(int lines, int units) {
    return '$lines lines ($units units) passed as good';
  }

  @override
  String get bulkQcEmpty => 'Nothing is waiting for inspection';

  @override
  String get bulkQcEmptyBody =>
      'Goods that need inspection are listed here once received.';

  @override
  String bulkQcArrived(String date) {
    return 'Arrived $date';
  }

  @override
  String get bulkQcRecordedBadge => 'Finding recorded';

  @override
  String get qcPassAll => 'All good';

  @override
  String qcPassAllDone(int units) {
    return '$units passed as good';
  }

  @override
  String get qcFinalBadge => 'Settled';

  @override
  String get qcScanHint => 'Scan a JAN to inspect its line';

  @override
  String get qcScanNotInInspection => 'This JAN is not in this inspection';

  @override
  String qcScanPrompt(String name, int units) {
    return '$name: $units';
  }

  @override
  String get qcScanRecordEach => 'Record findings';

  @override
  String receiptArrivedOn(String date) {
    return 'Arrived $date';
  }

  @override
  String get receiptArrivedOnEdit => 'Change arrival date';

  @override
  String receiptArrivedOnSaved(String date) {
    return 'Arrival date set to $date';
  }

  @override
  String get featBulkInspection => 'Bulk inspection';

  @override
  String get featBulkInspectionDesc =>
      'Narrow by arrival date, PO or product and pass them as good in one go';

  @override
  String get qcCountMatch => 'Count matches';

  @override
  String qcCountShort(int n) {
    return 'Short $n';
  }

  @override
  String qcCountOver(int n) {
    return 'Over $n';
  }

  @override
  String get qcCountNone => 'Not counted';

  @override
  String qcCountLine(int counted, int received) {
    return 'Counted $counted / received $received';
  }

  @override
  String get qcEnterCount => 'Enter count';

  @override
  String qcEnterCountTitle(String name) {
    return 'Count for $name';
  }

  @override
  String qcScanCounted(String name, int counted, int received) {
    return '$name: $counted / $received';
  }

  @override
  String qcScanCountMatched(String name, int n) {
    return '$name matches ($n)';
  }

  @override
  String get qcWrongItemTitle => 'Not on this delivery';

  @override
  String qcWrongItemBody(String jan) {
    return 'JAN $jan is not on this delivery. Record it as a wrong item?';
  }

  @override
  String get qcWrongItemRecord => 'Record as wrong item';

  @override
  String get qcWrongItemDone => 'Recorded as a wrong item';

  @override
  String qcMatchedSummary(int matched, int total) {
    return '$matched of $total lines match';
  }

  @override
  String get qcCompleteDefaultTitle => 'Some lines are unchecked';

  @override
  String qcCompleteDefaultBody(int n) {
    return '$n unchecked lines will be completed as good. Counted lines settle at their count.';
  }

  @override
  String get qcCompleteConfirm => 'Complete';

  @override
  String qcEffectCountShort(int n) {
    return '$n that could not be counted went on hold';
  }

  @override
  String get qcScanPieceMode => 'Each scan counts one piece';

  @override
  String get qcScanPieceOn => 'Each scan now counts one piece';

  @override
  String get qcScanPieceOff =>
      'A scan now picks the line to enter its quantity';

  @override
  String get qcReadNote => 'Read delivery note';

  @override
  String qcNoteApplied(int matched) {
    return '$matched delivery-note lines applied';
  }

  @override
  String get qcNoteNone => 'No lines could be read from the delivery note';

  @override
  String get qcNoteUnmatchedTitle => 'Delivery-note lines with no match';

  @override
  String get qcNoteUnmatchedBody =>
      'These lines match nothing on this delivery. Record any wrong goods as a wrong item.';

  @override
  String qcNoteQuantity(int n) {
    return 'Note $n';
  }

  @override
  String qcCountRemaining(int n) {
    return '$n to go';
  }

  @override
  String get qcCountModeAdd => 'Add';

  @override
  String get qcCountModeSet => 'Set total';

  @override
  String qcCountSoFar(int counted, int received) {
    return 'So far $counted / received $received';
  }

  @override
  String get qcCountAddHint => 'Counted this time (e.g. one carton)';

  @override
  String get qcCountSetHint => 'Total counted';

  @override
  String get qcTick => 'Goods and count checked';

  @override
  String get partnerCountry => 'Country';

  @override
  String get dashViewOverview => 'Overview';

  @override
  String get dashViewInspection => 'Inspection';

  @override
  String get dashViewPurchasing => 'Purchasing';

  @override
  String get dashViewSales => 'Sales orders';

  @override
  String get dashAwaitingInspection => 'Awaiting inspection';

  @override
  String dashAwaitingBody(int inspections, int lines, int units) {
    return '$inspections inspections · $lines lines · $units units';
  }

  @override
  String get dashAwaitingNone => 'Nothing awaiting inspection';

  @override
  String get dashOpenInspections => 'Inspections';

  @override
  String get dashBulkInspection => 'Bulk inspection';

  @override
  String get dashIncomingTitle => 'Incoming';

  @override
  String get dashIncomingEmpty => 'Nothing is due in';

  @override
  String get dashDayToday => 'Today';

  @override
  String get dashDayTomorrow => 'Tomorrow';

  @override
  String get dashDayOverdue => 'Overdue';

  @override
  String get dashDayNone => 'No date yet';

  @override
  String get dashManualBadge => 'Manual';

  @override
  String dashPlanSummary(int lines, int units) {
    return '$lines items · $units units';
  }

  @override
  String dashMoreLines(int count) {
    return '$count more';
  }

  @override
  String get dashUnplannedTitle => 'Orders with no delivery list';

  @override
  String get dashUnplannedBody =>
      'Approved orders the supplier sent no delivery list for. You can write one by hand.';

  @override
  String get dashCreateManualList => 'Create an inbound list by hand';

  @override
  String get manualListTitle => 'New inbound list';

  @override
  String get manualListSupplier => 'Supplier (optional)';

  @override
  String get manualListExpected => 'Expected on';

  @override
  String get manualListNoDate => 'Not set';

  @override
  String get manualListScanHint => 'Scan or type a JAN';

  @override
  String get manualListQuantity => 'Quantity';

  @override
  String get manualListEmpty => 'Scan the JAN of each product that is coming';

  @override
  String get manualListSave => 'Create list';

  @override
  String manualListCreated(String number) {
    return 'Inbound list $number created';
  }

  @override
  String get manualListNoWarehouse => 'Pick a warehouse first';

  @override
  String get manualListBadJan => 'A JAN is 8 or 13 digits';

  @override
  String get dashStockUsable => 'Usable';

  @override
  String get dashStockQcPending => 'Awaiting QC';

  @override
  String get dashStockHeld => 'Held';

  @override
  String get dashStockReserved => 'Reserved';

  @override
  String get dashStockIncoming => 'Incoming';

  @override
  String get dashStockShortfall => 'Short';

  @override
  String dashStockNext(String date) {
    return 'Next $date';
  }

  @override
  String get dashStockSearch => 'Search by name or JAN';

  @override
  String get dashStockEmpty => 'No products match';

  @override
  String dashStockProducts(int count) {
    return '$count products';
  }

  @override
  String get dashOpenDemand => 'Open orders to purchase';

  @override
  String dashSalesUnits(int months) {
    return 'Units ordered, last $months months';
  }

  @override
  String dashSalesVsLastYear(String pct) {
    return '$pct vs last year';
  }

  @override
  String get dashSalesNoCompare => 'Nothing to compare with last year';

  @override
  String get dashSalesOrders => 'Orders';

  @override
  String get dashSalesMonthly => 'Units ordered by month';

  @override
  String get dashSalesThisYear => 'This year';

  @override
  String get dashSalesLastYear => 'Last year';

  @override
  String get dashSalesTop => 'Most ordered';

  @override
  String get dashSalesToPurchase => 'Still to purchase';

  @override
  String get dashSalesToPurchaseEmpty => 'Nothing left to purchase';

  @override
  String get dashSalesAllCountries => 'All countries';

  @override
  String get dashSalesEmpty => 'No orders in this period';

  @override
  String get dashBackordered => 'Backordered';

  @override
  String dashUnitsCount(int count) {
    return '$count units';
  }

  @override
  String get productMaker => 'Maker';

  @override
  String get productInspectionByWarehouse =>
      'Whether arrivals are inspected is set per warehouse (Warehouses → Inspection).';

  @override
  String get supplierNameJan => 'Supplier\'s JAN (optional)';

  @override
  String get supplierNameMaker => 'Supplier\'s maker name (optional)';

  @override
  String qcUnconvertedBlock(int count) {
    return '$count lines are not converted to your products yet. Use \"Convert to our product\" on each.';
  }

  @override
  String qcSampleDone(String name) {
    return '$name: sample done, the line passed';
  }

  @override
  String qcSampleProgress(String name, int done, int target) {
    return '$name: sample $done/$target';
  }

  @override
  String qcConverted(String name) {
    return 'Converted to \"$name\"';
  }

  @override
  String qcSamplingBadge(int percent, int min) {
    return 'Sampling ($percent%, at least $min)';
  }

  @override
  String qcUnconvertedCount(int count) {
    return '$count not converted';
  }

  @override
  String qcOwnSku(String code) {
    return 'Code $code';
  }

  @override
  String qcSupplierNotation(String text) {
    return 'Supplier wrote: $text';
  }

  @override
  String get qcUnconverted => 'Not converted';

  @override
  String qcSampleState(int done, int target) {
    return 'Sample $done/$target';
  }

  @override
  String get qcConvert => 'Convert to our product';

  @override
  String get qcConvertChange => 'Change product';

  @override
  String get qcSampleAdd => 'Sample +1';

  @override
  String get qcConvertTitle => 'Convert to our product';

  @override
  String get qcConvertSearch => 'Search our name, JAN, code or maker';

  @override
  String get qcConvertRemember =>
      'Remember this supplier\'s writing and convert it automatically next time';

  @override
  String get qcConvertNone => 'No products match';

  @override
  String get qcErrorUnconverted =>
      'A line not converted to one of your products cannot pass. Convert it first.';

  @override
  String get qcErrorNotSampling => 'This is not a sampling inspection';

  @override
  String get qcErrorNoJan => 'The chosen product has no JAN';

  @override
  String get qcErrorSerialConvert =>
      'A serial-numbered line cannot be converted; cancel the receipt and receive it again';

  @override
  String get whInspectionEdit => 'Inspection';

  @override
  String get whInspectionFull => 'Inspect everything';

  @override
  String whInspectionSampleShort(int percent, int min) {
    return 'Sample $percent% (min $min)';
  }

  @override
  String get whInspectionNone => 'No inspection (receive only)';

  @override
  String get whInspectionSaved => 'Inspection setting saved';

  @override
  String whInspectionTitle(String name) {
    return 'Inspection at $name';
  }

  @override
  String get whInspectionFullBody =>
      'Everything from suppliers waits for inspection and cannot ship until inspected.';

  @override
  String get whInspectionSample => 'Sampling';

  @override
  String get whInspectionSampleBody =>
      'Arrivals wait for inspection, but each line is checked on a sample; once the sample is done the line passes.';

  @override
  String get whInspectionSamplePercent => 'Sample rate';

  @override
  String get whInspectionSampleMin => 'At least';

  @override
  String get whInspectionNoneBody =>
      'For a warehouse that inspects outside this system (e.g. by another company). Arrivals go straight to usable stock.';

  @override
  String get whInspectionApplies =>
      'Applies to arrivals from suppliers, not transfers between warehouses.';

  @override
  String get productMakerRequired =>
      'Enter the maker (every product needs one)';

  @override
  String get productPickerTitle => 'Choose our product';

  @override
  String get featNotationTraining => 'Notation training';

  @override
  String get featNotationTrainingDesc =>
      'Teach each trading company\'s way of writing from sample files';

  @override
  String get ntTitle => 'Notation training';

  @override
  String get ntTabTrain => 'Train';

  @override
  String get ntTabDialects => 'Dialects';

  @override
  String get ntTabColumns => 'Column headings';

  @override
  String get ntTabHistory => 'History';

  @override
  String get ntPartner => 'Trading company';

  @override
  String get ntAllPartners => 'All (shared)';

  @override
  String get ntChoosePartner => 'Choose the trading company';

  @override
  String get ntChooseFile => 'Choose a file';

  @override
  String ntLearned(int learned, int added, int conflicts) {
    return 'Learned $learned (new $added, conflicts $conflicts)';
  }

  @override
  String get ntTrainIntro =>
      'Read a sample Excel, CSV, PDF or photo from a trading company exactly as a real import would (read twice by AI, name and code split, matched to our products) without booking anything. Check and correct it, then teach it.';

  @override
  String get ntPickFile => 'Choose a sample file';

  @override
  String get ntRead => 'Read and check';

  @override
  String get ntReread => 'Read again with the corrected columns';

  @override
  String get ntReading => 'Reading (a PDF or photo is read twice by the AI)…';

  @override
  String ntLinesTitle(int count) {
    return '$count lines';
  }

  @override
  String get ntDiscard => 'Discard';

  @override
  String ntLearn(int count) {
    return 'Teach $count lines';
  }

  @override
  String ntSummaryLines(int count) {
    return '$count lines';
  }

  @override
  String ntSummaryResolved(int done, int total) {
    return 'Matched $done/$total';
  }

  @override
  String ntSummaryReview(int count) {
    return '$count to check';
  }

  @override
  String get ntReadTwice => 'Read twice by the AI and compared';

  @override
  String get ntReadOnce => 'The check reading failed (read once)';

  @override
  String get ntReadSheet => 'Read from the sheet (columns checked by the AI)';

  @override
  String get ntErrorsTitle => 'Problems found';

  @override
  String get ntColumnsTitle => 'How the columns were read';

  @override
  String get ntColumnsHint =>
      'Correct any that are wrong and read again. Teaching remembers them as this company\'s headings.';

  @override
  String get ntNoHeader => '(no heading)';

  @override
  String ntAiThinks(String field) {
    return 'The AI thinks: $field';
  }

  @override
  String get ntNotMatched => 'No product of ours matched';

  @override
  String get ntChooseProduct => 'Choose ours';

  @override
  String get ntChangeProduct => 'Change';

  @override
  String ntSplitFrom(String text) {
    return 'Split from: $text';
  }

  @override
  String ntOtherReading(String field, String value) {
    return 'Other reading ($field): $value';
  }

  @override
  String get ntDialectsIntro =>
      'Each company\'s ways of writing and the product or maker of ours they mean, each with its own id (D-000000).';

  @override
  String get ntAllFields => 'All';

  @override
  String get ntUnconfirmedOnly => 'Unconfirmed only';

  @override
  String get ntDialectSearch => 'Search by writing, name or JAN';

  @override
  String get ntDialectsEmpty => 'Nothing learned yet';

  @override
  String ntSeen(int count) {
    return 'seen $count×';
  }

  @override
  String get ntConfirm => 'Confirm';

  @override
  String get ntAddColumn => 'Add heading';

  @override
  String get ntColumnHeader => 'Heading (as the company writes it)';

  @override
  String get ntColumnsIntro =>
      'Column headings and what they mean — Japanese (kanji, kana) or English, mapped to our fields. Choose a company to see its own.';

  @override
  String get ntCommon => 'Shared';

  @override
  String get ntStatsTitle => 'By trading company';

  @override
  String get ntHistoryEmpty => 'No training runs yet';

  @override
  String get ntUnknownPartner => 'No company';

  @override
  String ntStatsLine(
      int runs, int lines, String rate, int dialects, int columns) {
    return '$runs runs · $lines lines · $rate matched · $dialects dialects · $columns headings';
  }

  @override
  String get ntRunsTitle => 'Runs';

  @override
  String get ntStatusLearned => 'Learned';

  @override
  String get ntStatusDiscarded => 'Discarded';

  @override
  String get ntStatusRead => 'Not taught';

  @override
  String get ntFieldJan => 'JAN';

  @override
  String get ntFieldMaker => 'Maker';

  @override
  String get ntFieldName => 'Name';

  @override
  String get ntFieldCode => 'Code';

  @override
  String get ntFieldNameCode => 'Name + code (one column)';

  @override
  String get ntFieldQuantity => 'Quantity';

  @override
  String get ntFieldCaseQuantity => 'Per case';

  @override
  String get ntFieldCases => 'Cases';

  @override
  String get ntFieldUnitPrice => 'Unit price';

  @override
  String get ntFieldAmount => 'Amount';

  @override
  String get ntFieldSpec => 'Spec';

  @override
  String get ntFieldTaxRate => 'Tax rate';

  @override
  String get ntFieldDate => 'Date';

  @override
  String get ntFieldIgnore => 'Ignore';

  @override
  String get ntFieldUnknown => 'Unknown';

  @override
  String get ntSourcePartner => 'Learned for this company';

  @override
  String get ntSourceGlobal => 'Shared heading';

  @override
  String get ntSourceContains => 'Guessed from part of the heading';

  @override
  String get ntSourceValues => 'Judged from the values';

  @override
  String get ntSourceAi => 'Judged by the AI';

  @override
  String get ntSourceOverride => 'Corrected by hand';

  @override
  String get ntSourceNone => 'Not recognised';

  @override
  String get ntFlagUnresolved => 'No product of ours';

  @override
  String get ntFlagJanCheck => 'JAN check digit wrong';

  @override
  String get ntFlagNoJan => 'No JAN';

  @override
  String get ntFlagNoMaker => 'No maker';

  @override
  String get ntFlagNoQuantity => 'No quantity';

  @override
  String get ntFlagAmount => 'Amount ≠ qty × price';

  @override
  String get ntFlagAiDisagree => 'The two AI readings differ';

  @override
  String ntFlagAiDisagreeOn(String field) {
    return 'AI readings differ: $field';
  }

  @override
  String get ntFlagSplitDisagree => 'Name/code split disagrees';

  @override
  String get ntFlagSplitSingle => 'Name/code split (one method only)';

  @override
  String get ntFlagSplitFailed => 'Could not split name/code';

  @override
  String get ntFlagAdded => 'Line added by the check';

  @override
  String get ntFlagDropped => 'Line dropped by the check';

  @override
  String get ntFlagNotVerified => 'Not checked';

  @override
  String get ntFlagQtyFromCases => 'Qty = per case × cases';

  @override
  String get ntMatchJan => 'Matched by JAN';

  @override
  String get ntMatchDialect => 'Matched by a learned dialect';

  @override
  String get ntMatchSku => 'Matched by our code';

  @override
  String get ntMatchName => 'Matched by our name';

  @override
  String get ntMatchManual => 'Chosen by hand';

  @override
  String get ntMatchNone => '';

  @override
  String importSupplierWriting(String text) {
    return 'Supplier wrote: $text';
  }

  @override
  String importUnresolvedLines(int count) {
    return '$count lines are not yet your products. Pick them, or register now and convert them at inspection.';
  }

  @override
  String get importColumnsRead => 'How the columns were read';

  @override
  String get importNotVerified =>
      'The AI\'s checking read failed (read once only). Check the lines carefully.';

  @override
  String get groupSupplyChain => 'Supply chain';

  @override
  String get featScDashboard => 'Profit dashboard';

  @override
  String get featScDashboardDesc =>
      'What is left after every cost from purchase to sale';

  @override
  String get featScSuppliers => 'Supplier comparison';

  @override
  String get featScSuppliersDesc =>
      'Compare by final profit, not the lowest price';

  @override
  String get featScCosts => 'Cost structure';

  @override
  String get featScCostsDesc =>
      'Cost breakdown and the cost, duty and FX rules';

  @override
  String get featScRoutes => 'Logistics routes';

  @override
  String get featScRoutesDesc =>
      'Sea, air, truck and customs legs and their costs';

  @override
  String get featScSimulation => 'Profit simulation';

  @override
  String get featScSimulationDesc =>
      'What if the supplier, rate, freight, duty or FX changes';

  @override
  String get featScRisk => 'Risk analysis';

  @override
  String get featScRiskDesc =>
      'Risk of suppliers, sites and routes, with reasons';

  @override
  String get featScBottleneck => 'Bottlenecks';

  @override
  String get featScBottleneckDesc =>
      'Capacity pressure and what a stoppage costs';

  @override
  String get featScHistory => 'Scenario history';

  @override
  String get featScHistoryDesc => 'Saved scenarios and their results';

  @override
  String get scRevenue => 'Revenue';

  @override
  String get scPurchase => 'Purchase cost';

  @override
  String get scFxImpact => 'FX impact';

  @override
  String get scLogistics => 'Logistics';

  @override
  String get scCustoms => 'Customs & duty';

  @override
  String get scWarehouse => 'Warehouse';

  @override
  String get scLabor => 'Labor';

  @override
  String get scOther => 'Other costs';

  @override
  String get scTotalCost => 'Total cost';

  @override
  String get scProfit => 'Gross profit';

  @override
  String get scMargin => 'Margin';

  @override
  String get scLeadTime => 'Avg lead time';

  @override
  String get scSalesRelated => 'Sales-related costs';

  @override
  String get scRecoverable => 'Recoverable (not in cost)';

  @override
  String get scLinePurchase => 'Purchase';

  @override
  String get scLineFx => 'FX impact';

  @override
  String get scLineIntlFreight => 'International freight';

  @override
  String get scLineInsurance => 'Insurance';

  @override
  String get scLineDuty => 'Duty';

  @override
  String get scLineImportTax => 'Import tax (not recoverable)';

  @override
  String get scLineCustomsFee => 'Customs fee';

  @override
  String get scLinePortFee => 'Port / airport';

  @override
  String get scLineDomesticFreight => 'Domestic freight';

  @override
  String get scLineWarehouse => 'Warehouse';

  @override
  String get scLineReceiving => 'Receiving';

  @override
  String get scLineInspection => 'Inspection';

  @override
  String get scLinePacking => 'Packing';

  @override
  String get scLineLabor => 'Labor';

  @override
  String get scLineOverhead => 'Overhead';

  @override
  String get scLineOther => 'Other';

  @override
  String get scLineRevenue => 'Revenue';

  @override
  String get scLandedCost => 'Landed cost';

  @override
  String get scSalesPrice => 'Sales price';

  @override
  String get scProfitPerUnit => 'Profit / unit';

  @override
  String get scAnnualProfit => 'Annual profit';

  @override
  String get scVolume => 'Annual volume';

  @override
  String scDays(String days) {
    return '$days d';
  }

  @override
  String get scCurrent => 'Current';

  @override
  String get scSimulated => 'Simulated';

  @override
  String get scDifference => 'Change vs current';

  @override
  String get scCurrentValues => 'Current values';

  @override
  String get scSimulatedValues => 'Simulated values (nothing real changes)';

  @override
  String get scDrivers => 'What changed it';

  @override
  String get scNoData => 'No products can be costed yet';

  @override
  String get scNoDataBody =>
      'Register each product\'s supply terms (supplier, price, rate) to see its cost and profit. They can also be taken from purchase orders and delivery notes.';

  @override
  String get scSeed => 'Take terms from purchase history';

  @override
  String scSeeded(int po, int doc) {
    return 'Took $po from purchase orders and $doc from delivery notes';
  }

  @override
  String get scSnapshot => 'Save snapshot';

  @override
  String get scSnapshotSaved => 'Current state saved';

  @override
  String get scAllWarehouses => 'All warehouses';

  @override
  String get scAlerts => 'Needs attention';

  @override
  String scAlertBottlenecks(int count) {
    return '$count over capacity or stopped';
  }

  @override
  String scAlertRisks(int count) {
    return '$count high risks';
  }

  @override
  String scAlertNoSupply(int count) {
    return '$count products without a supplier';
  }

  @override
  String scAlertLoss(int count) {
    return '$count products at a loss';
  }

  @override
  String get scProductsTitle => 'Profit by product';

  @override
  String get scCostBreakdown => 'Cost breakdown';

  @override
  String get scWaterfall => 'From sales price to profit (per unit)';

  @override
  String get scChosen => 'Current source';

  @override
  String get scNoRoute => 'No route';

  @override
  String get scProduct => 'Product';

  @override
  String get scChooseProduct => 'Choose a product';

  @override
  String get scQuantity => 'Quantity per order';

  @override
  String get scRates => 'Compare rates';

  @override
  String get scRatesHint => 'e.g. 65,70,75';

  @override
  String get scDiscountRate => 'Rate';

  @override
  String get scUnitPrice => 'Unit price';

  @override
  String get scListPrice => 'List price';

  @override
  String get scCurrency => 'Currency';

  @override
  String get scMoq => 'MOQ';

  @override
  String get scOrderLot => 'Order lot';

  @override
  String get scLeadTimeDays => 'Lead time (days)';

  @override
  String get scPaymentTerms => 'Payment terms';

  @override
  String get scPrimary => 'Primary';

  @override
  String get scDefaultRoute => 'Default route';

  @override
  String get scSupplyTerms => 'Supply terms';

  @override
  String get scAddTerm => 'Add supply term';

  @override
  String get scSupplier => 'Supplier';

  @override
  String get scSupplierStats => 'Supplier record';

  @override
  String scStatLine(int products, int sole, int orders) {
    return '$products items · $sole sole-sourced · $orders orders';
  }

  @override
  String get scLateRate => 'Late rate';

  @override
  String get scDefectRate => 'Defect rate';

  @override
  String get scPurchased => 'Purchased';

  @override
  String get scProfile => 'Product assumptions';

  @override
  String get scEditProfile => 'Edit assumptions';

  @override
  String get scAnnualVolume => 'Annual volume';

  @override
  String get scAnnualVolumeHint => 'Blank: last 12 months shipped';

  @override
  String get scSalesPriceHint => 'Blank: the product library price';

  @override
  String get scWeight => 'Weight (kg/unit)';

  @override
  String get scUnitsPerCarton => 'Units per carton';

  @override
  String get scStorageDays => 'Storage days';

  @override
  String get scHsCode => 'HS code';

  @override
  String get scOriginCountry => 'Origin country';

  @override
  String get scCostRules => 'Cost rules';

  @override
  String get scTariffRules => 'Duty & import tax';

  @override
  String get scFxRates => 'FX rates';

  @override
  String get scByProduct => 'By product';

  @override
  String get scAddRule => 'Add rule';

  @override
  String get scRuleName => 'Name';

  @override
  String get scCategory => 'Category';

  @override
  String get scBasis => 'Basis';

  @override
  String get scAmount => 'Amount / rate';

  @override
  String get scAmountPercentHint => 'Rates as decimals (3% = 0.03)';

  @override
  String get scUnitsPerBasis => 'Units per basis';

  @override
  String get scUnitsPerBasisHint =>
      'Units per hour, per carton, or the monthly volume to spread over';

  @override
  String get scExpensed => 'Count as cost (off: recoverable)';

  @override
  String get scAll => 'All';

  @override
  String get scCatStorage => 'Storage';

  @override
  String get scCatReceiving => 'Receiving';

  @override
  String get scCatInspection => 'Inspection';

  @override
  String get scCatPacking => 'Packing';

  @override
  String get scCatPicking => 'Picking';

  @override
  String get scCatShipping => 'Shipping';

  @override
  String get scCatLabor => 'Labor';

  @override
  String get scCatOverhead => 'Overhead';

  @override
  String get scCatDomesticFreight => 'Domestic freight';

  @override
  String get scCatSalesRelated => 'Sales-related';

  @override
  String get scCatOther => 'Other';

  @override
  String get scBasisPerUnit => 'Per unit';

  @override
  String get scBasisPerUnitMonth => 'Per unit per month';

  @override
  String get scBasisPerCarton => 'Per carton';

  @override
  String get scBasisPerLine => 'Per line';

  @override
  String get scBasisPerOrder => 'Per order';

  @override
  String get scBasisPerHour => 'Per hour';

  @override
  String get scBasisPercentRevenue => 'Rate of revenue';

  @override
  String get scBasisPercentPurchase => 'Rate of purchase';

  @override
  String get scBasisFixedMonthly => 'Fixed per month';

  @override
  String get scTariffRate => 'Duty rate';

  @override
  String get scImportTaxRate => 'Import tax rate';

  @override
  String get scImportTaxRecoverable => 'Import tax is recoverable';

  @override
  String get scOtherRate => 'Other import duty rate';

  @override
  String get scValuation => 'Valuation';

  @override
  String get scHsPrefix => 'HS code (prefix)';

  @override
  String get scDestinationCountry => 'Destination country';

  @override
  String get scAddTariff => 'Add duty rule';

  @override
  String get scRateToBase => 'Rate (per unit of currency)';

  @override
  String get scAddFx => 'Add currency';

  @override
  String get scRoutesTab => 'Routes';

  @override
  String get scNodesTab => 'Sites';

  @override
  String get scAddRoute => 'Add route';

  @override
  String get scAddNode => 'Add site';

  @override
  String get scRouteName => 'Route name';

  @override
  String get scLegs => 'Legs';

  @override
  String get scAddLeg => 'Add leg';

  @override
  String get scFrom => 'From';

  @override
  String get scTo => 'To';

  @override
  String get scMode => 'Mode';

  @override
  String get scBaseCost => 'Base cost (per shipment)';

  @override
  String get scCostPerKg => 'Per kg';

  @override
  String get scCostPerUnit => 'Per unit';

  @override
  String get scInsuranceRate => 'Insurance rate';

  @override
  String get scCapacityKg => 'Capacity (kg/month)';

  @override
  String get scCapacityUnits => 'Capacity (units/month)';

  @override
  String get scCustomsClearance => 'Clears import customs here';

  @override
  String get scCustomsCost => 'Customs fee (per shipment)';

  @override
  String get scRisk => 'Risk';

  @override
  String get scApplyRoute => 'Use this route in a scenario';

  @override
  String get scNoRoutes => 'No routes yet';

  @override
  String get scNoRoutesBody =>
      'Register the legs from a supplier to a warehouse (sea, air, truck, customs) to bring freight, duty and lead time into the numbers.';

  @override
  String get scNodeName => 'Name';

  @override
  String get scNodeKind => 'Kind';

  @override
  String get scCountry => 'Country code';

  @override
  String get scDwellDays => 'Dwell days';

  @override
  String get scHandlingPerUnit => 'Handling (per unit)';

  @override
  String get scKindSupplier => 'Supplier';

  @override
  String get scKindPort => 'Port';

  @override
  String get scKindAirport => 'Airport';

  @override
  String get scKindCustoms => 'Customs';

  @override
  String get scKindWarehouse => 'Warehouse';

  @override
  String get scKindDc => 'Distribution center';

  @override
  String get scKindCustomer => 'Customer';

  @override
  String get scKindHub => 'Hub';

  @override
  String get scModeSea => 'Sea';

  @override
  String get scModeAir => 'Air';

  @override
  String get scModeTruck => 'Truck';

  @override
  String get scModeRail => 'Rail';

  @override
  String get scModeCourier => 'Courier';

  @override
  String get scModeInternal => 'Internal transfer';

  @override
  String get scRiskLow => 'Low';

  @override
  String get scRiskMedium => 'Medium';

  @override
  String get scRiskHigh => 'High';

  @override
  String get scRiskCritical => 'Critical';

  @override
  String get scScenario => 'Scenario';

  @override
  String get scCurrentConditions => 'Current conditions';

  @override
  String get scScenarioName => 'Scenario name';

  @override
  String get scSuppliersUsed => 'Suppliers to use';

  @override
  String get scRouteChoice => 'Logistics';

  @override
  String get scRouteCurrent => 'Current route';

  @override
  String get scRouteCheapest => 'Cheapest';

  @override
  String get scRouteFastest => 'Fastest';

  @override
  String get scSupplierChoice => 'Which supplier';

  @override
  String get scChoiceCurrent => 'Current supplier';

  @override
  String get scChoiceCheapest => 'Most profit';

  @override
  String get scChoiceFastest => 'Shortest lead time';

  @override
  String get scChanges => 'What changes (±%)';

  @override
  String get scChangeHint => 'e.g. +10 is 10% more, -5 is 5% less';

  @override
  String get scPriceChange => 'Purchase price';

  @override
  String get scFreightChange => 'Freight (all)';

  @override
  String get scSeaChange => 'Sea freight';

  @override
  String get scAirChange => 'Air freight';

  @override
  String get scTariffChange => 'Duty';

  @override
  String get scCustomsChange => 'Customs fee';

  @override
  String get scWarehouseChange => 'Warehouse';

  @override
  String get scLaborChange => 'Labor';

  @override
  String get scOverheadChange => 'Overhead';

  @override
  String get scFxChange => 'FX (foreign currency up)';

  @override
  String get scSalesPriceChange => 'Sales price';

  @override
  String get scVolumeChange => 'Sales volume';

  @override
  String get scRatesBySupplier => 'Rate changes';

  @override
  String scRateNow(String rate) {
    return 'now $rate';
  }

  @override
  String get scAddSupplier => 'Add a supplier (what-if)';

  @override
  String get scAddedSupplier => 'Supplier to add';

  @override
  String get scApplyRiskEvents => 'Apply the registered risks';

  @override
  String get scRun => 'Run simulation';

  @override
  String get scSaveScenario => 'Save scenario';

  @override
  String get scScenarioSaved => 'Scenario saved';

  @override
  String get scAddToCompare => 'Add to comparison';

  @override
  String get scCompare => 'Comparison (up to 5)';

  @override
  String get scRunCompare => 'Compare';

  @override
  String get scClearCompare => 'Clear';

  @override
  String get scCompareFull => 'Up to 5 scenarios can be compared';

  @override
  String scResultTitle(String name) {
    return 'Scenario: $name';
  }

  @override
  String get scProductChanges => 'Changes by product';

  @override
  String get scNotBest =>
      'The system does not pick a winner: weigh profit, lead time and risk yourself.';

  @override
  String get scHighRisks => 'High risks';

  @override
  String get scOverCapacity => 'Over capacity';

  @override
  String get scRiskTitle => 'Risks';

  @override
  String get scRiskRuleNote =>
      'Risk scores come from explainable rules: set levels, registered risks, capacity, sole sourcing, late and defect rates.';

  @override
  String get scRiskEvents => 'Registered risks';

  @override
  String get scAddRiskEvent => 'Register a risk';

  @override
  String get scRiskEventTitle => 'Title';

  @override
  String get scRiskKind => 'Kind';

  @override
  String get scSeverity => 'Severity';

  @override
  String get scStartsOn => 'Starts';

  @override
  String get scEndsOn => 'Ends';

  @override
  String get scPriceMultiplier => 'Price multiplier';

  @override
  String get scCostMultiplier => 'Cost multiplier';

  @override
  String get scCapacityMultiplier => 'Capacity multiplier';

  @override
  String get scDelayDays => 'Delay (days)';

  @override
  String get scTarget => 'Target';

  @override
  String scReasonLevel(String level) {
    return 'Set level: $level';
  }

  @override
  String scReasonSole(String count) {
    return 'Sole source of $count items';
  }

  @override
  String scReasonEvent(String kind) {
    return 'Registered risk: $kind';
  }

  @override
  String scReasonLate(String rate) {
    return 'Late $rate%';
  }

  @override
  String scReasonDefect(String rate) {
    return 'Defects $rate%';
  }

  @override
  String get scReasonLoadExceeded => 'Over capacity';

  @override
  String get scReasonLoadBusy => 'Near capacity';

  @override
  String get scReasonNoAlt => 'No alternative';

  @override
  String scReasonLongLead(String days) {
    return 'Long lead time $days d';
  }

  @override
  String get scReasonCrossBorder => 'Crosses a border';

  @override
  String get scEvSupplierStop => 'Supplier stops';

  @override
  String get scEvSupplierPrice => 'Supplier price rise';

  @override
  String get scEvSupplierDelay => 'Supplier delay';

  @override
  String get scEvRouteStop => 'Route stops';

  @override
  String get scEvModeStop => 'Transport mode stops';

  @override
  String get scEvPortStop => 'Port closed';

  @override
  String get scEvAirportStop => 'Airport closed';

  @override
  String get scEvCustomsDelay => 'Customs delay';

  @override
  String get scEvWarehouseCapacity => 'Warehouse capacity short';

  @override
  String get scEvWarehouseStop => 'Warehouse stops';

  @override
  String get scEvDomesticStop => 'Domestic delivery stops';

  @override
  String get scEvStaffShortage => 'Staff shortage';

  @override
  String get scEvCostSpike => 'Cost spike';

  @override
  String get scRiskKindSupplier => 'Supplier';

  @override
  String get scRiskKindNode => 'Site';

  @override
  String get scRiskKindRoute => 'Route';

  @override
  String get scNoRisks => 'Nothing to assess yet';

  @override
  String get scLoadsTitle => 'Capacity and load';

  @override
  String get scStatusOk => 'OK';

  @override
  String get scStatusBusy => 'Near capacity';

  @override
  String get scStatusExceeded => 'Capacity exceeded';

  @override
  String get scStatusNoCapacity => 'No capacity set';

  @override
  String get scStatusStopped => 'Stopped';

  @override
  String get scAlternative => 'Has alternative';

  @override
  String get scNoAlternative => 'No alternative';

  @override
  String scPerMonth(String units) {
    return '$units units/month';
  }

  @override
  String scLoadPercent(String percent) {
    return 'Load $percent';
  }

  @override
  String get scDisruptionTitle => 'Disruption simulation';

  @override
  String get scDisruptionTarget => 'What stops';

  @override
  String get scDisruptionDays => 'Days';

  @override
  String get scDisruptionKind => 'Kind';

  @override
  String get scStop => 'Stop';

  @override
  String get scDelay => 'Delay';

  @override
  String get scRunDisruption => 'Work out the impact';

  @override
  String get scImpact => 'Impact on profit';

  @override
  String get scExtraCost => 'Extra cost';

  @override
  String get scLostProfit => 'Lost profit';

  @override
  String get scLostUnits => 'Units short';

  @override
  String get scRerouted => 'Rerouted';

  @override
  String scCoverage(String days) {
    return '$days days of stock';
  }

  @override
  String get scNoAlternativeRoute => 'No alternative route';

  @override
  String scAlternativeVia(String name) {
    return 'Via: $name';
  }

  @override
  String get scNoLoads => 'No flows yet: register routes and volumes.';

  @override
  String get scSavedScenarios => 'Saved scenarios';

  @override
  String get scRunHistory => 'Run history';

  @override
  String get scRunAgain => 'Run again';

  @override
  String get scNoScenarios => 'No saved scenarios';

  @override
  String get scNoRuns => 'No runs yet';

  @override
  String get scRunKindBaseline => 'Current';

  @override
  String get scRunKindScenario => 'Scenario';

  @override
  String get scRunKindCompare => 'Comparison';

  @override
  String get scRunKindDisruption => 'Disruption';

  @override
  String get scRunKindProduct => 'Product';

  @override
  String get scRunKindPurchaseCheck => 'Pre-order check';

  @override
  String get scProductCard => 'Cost & profit';

  @override
  String get scOpenComparison => 'Compare suppliers';

  @override
  String get scNoTerms => 'No supply terms for this product yet';

  @override
  String get scProfitWarning => 'Profit warning';

  @override
  String scProfitWarningBody(String before, String after) {
    return 'On these terms the margin goes from $before to $after.';
  }

  @override
  String get scWarnMarginLow => 'Margin below the threshold';

  @override
  String get scWarnMarginDrop => 'Margin drops sharply';

  @override
  String get scWarnLoss => 'Sold at a loss';

  @override
  String get scCauses => 'Causes';

  @override
  String get scContinueOrder => 'Place the order';

  @override
  String get scBackToEdit => 'Back';

  @override
  String get scNoteNoRoute => 'No route (no freight counted)';

  @override
  String get scNoteNoWeight => 'No weight set';

  @override
  String get scNoteNoVolume => 'No volume (costed per 1)';

  @override
  String get scNoteNoPrice => 'No purchase price';

  @override
  String get scNoteNoFx => 'No FX rate';

  @override
  String get scNoteNoTariff => 'No duty rule';

  @override
  String get scNoteFixed => 'Fixed cost not allocated';

  @override
  String get scHypothetical => 'What-if';

  @override
  String get scManageOnly => 'Editing needs supply_chain.manage';

  @override
  String get scRecalculate => 'Recalculate';

  @override
  String get scBlocked => 'Unavailable';

  @override
  String get scErrorRouteLegs =>
      'The legs don\'t join up (each must start where the last ended)';

  @override
  String get scErrorNameRequired => 'Enter a name';

  @override
  String get scNoChange => 'No change';

  @override
  String get aiFieldProduct => 'Our product';

  @override
  String get aiBandAuto => 'Auto candidate';

  @override
  String get aiBandReview => 'Check recommended';

  @override
  String get aiBandHuman => 'Human review';

  @override
  String get aiSaved => 'Thresholds saved';

  @override
  String get featAiSettings => 'AI settings';

  @override
  String get featAiSettingsDesc => 'Confidence thresholds for document reading';

  @override
  String get aiSettingsIntro =>
      'Each field of a reading has a confidence (from whether the AI\'s two reads agreed, the JAN check digit, the name/品番 split, and quantity × price = amount). Its band decides whether it is an automatic candidate, check recommended, or needs a person.';

  @override
  String get aiAutoThreshold => 'Automatic from';

  @override
  String get aiReviewThreshold =>
      'Check recommended from (below: human review)';

  @override
  String get aiExample => 'Examples';

  @override
  String get featDocExceptions => 'Document differences';

  @override
  String get featDocExceptionsDesc =>
      'Where order, invoice, delivery and inspection disagree';

  @override
  String get docFlagNotOrdered => 'Not on the order';

  @override
  String get docFlagNotInvoiced => 'Not invoiced';

  @override
  String get docFlagInvoiceQty => 'Invoiced quantity differs';

  @override
  String get docFlagInvoicePrice => 'Invoiced price differs';

  @override
  String get docFlagShortDelivery => 'Less received than invoiced';

  @override
  String get docFlagInspectShort => 'Less inspected than received';

  @override
  String get docFlagDefective => 'Defects found';

  @override
  String get docInvoiceOpen => 'Open';

  @override
  String get docInvoiceMatched => 'Matched';

  @override
  String get docInvoiceMismatch => 'Differences';

  @override
  String get docInvoiceApproved => 'Approved';

  @override
  String get docInvoiceVoid => 'Void';

  @override
  String get docMatchOk => 'All match';

  @override
  String get docMatchMismatch => 'Differences';

  @override
  String get docMatchPending => 'Awaiting invoice';

  @override
  String get docMatchTitle => 'Document match';

  @override
  String get docAddInvoice => 'Add invoice';

  @override
  String get docTolerance => 'Tolerance';

  @override
  String get docToleranceQty => 'Quantity';

  @override
  String get docTolerancePrice => 'Price';

  @override
  String get docOrder => 'Order';

  @override
  String get docInvoice => 'Invoice';

  @override
  String get docDelivery => 'Delivery';

  @override
  String get docReceived => 'Received';

  @override
  String get docInspection => 'Inspection';

  @override
  String get docOrderAmount => 'Ordered';

  @override
  String get docInvoiceAmount => 'Invoiced';

  @override
  String get docDifference => 'Difference';

  @override
  String docFailedShort(String n) {
    return '$n defective';
  }

  @override
  String get docUnitPrice => 'Unit price';

  @override
  String docApproved(int n) {
    return 'Approved ($n supply terms updated)';
  }

  @override
  String get docInvoices => 'Invoices';

  @override
  String get docNoInvoices => 'No invoices yet';

  @override
  String get docLinesSuffix => 'lines';

  @override
  String get docReadFromDocument => 'Read from document';

  @override
  String get docApprove => 'Approve';

  @override
  String get docVoid => 'Void';

  @override
  String get docInvoiceNumberRequired => 'Enter the invoice number';

  @override
  String get docSaved => 'Saved';

  @override
  String get docReadFromFile => 'Read from the invoice (PDF, photo, Excel)';

  @override
  String get docInvoiceNumber => 'Invoice number';

  @override
  String get docInvoiceDate => 'Invoice date';

  @override
  String get docInvoiceTotal => 'Invoice total';

  @override
  String get docLines => 'Lines';

  @override
  String get docAddLine => 'Add line';

  @override
  String get docSaveAndMatch => 'Save and match';

  @override
  String get docExceptionsTitle => 'Document differences';

  @override
  String get docNoExceptions => 'No differences';

  @override
  String docExceptionCount(int count) {
    return '$count to check';
  }

  @override
  String docDeltaQty(String n) {
    return 'qty $n';
  }

  @override
  String docDeltaPrice(String n) {
    return 'price $n';
  }

  @override
  String get poDocumentMatch => 'Document match';

  @override
  String get ntTabVersions => 'Versions';

  @override
  String get ntSnapshot => 'Save current version';

  @override
  String get ntSnapshotNote => 'Note (e.g. new layout)';

  @override
  String ntRestored(int version, int dialects, int aliases, int conflicts) {
    return 'Brought back v$version ($dialects writings, $aliases headings, $conflicts conflicts)';
  }

  @override
  String get ntVersionTraining => 'From training';

  @override
  String get ntVersionRestore => 'Restored';

  @override
  String get ntVersionManual => 'Saved by hand';

  @override
  String get ntVersionsIntro =>
      'Each company\'s dictionary (writings and headings) is kept as numbered versions — saved each time a sample is learned, never overwritten. Bringing an old version back only adds what is missing now; a writing that now means something else is reported, not overwritten.';

  @override
  String get ntNoVersions => 'No versions yet';

  @override
  String ntVersionCounts(int dialects, int aliases) {
    return '$dialects writings · $aliases headings';
  }

  @override
  String get ntVersionCurrent => 'Current';

  @override
  String get ntRestore => 'Bring back';

  @override
  String syncSent(int count) {
    return 'Sent $count';
  }

  @override
  String syncOffline(int count) {
    return 'Offline — records are kept on the device and sent when the network is back ($count waiting)';
  }

  @override
  String syncPending(int count) {
    return '$count records waiting to send';
  }

  @override
  String get syncNow => 'Send now';

  @override
  String syncRefused(String reason) {
    return 'Not accepted: $reason';
  }

  @override
  String get syncDismiss => 'Dismiss';

  @override
  String get errorOffline =>
      'No connection. Confirm once the network is back (counts and findings are kept on the device).';

  @override
  String get featProductLibrary => 'Product photos';

  @override
  String get featProductLibraryDesc =>
      'Pictures of each product; the first is shown in front of its name';

  @override
  String get plSearchHint => 'Search name, JAN, code or maker';

  @override
  String get plWithoutImages => 'Without pictures only';

  @override
  String get plNoProducts => 'No matching products';

  @override
  String plImageCount(int count) {
    return '$count pictures';
  }

  @override
  String get plNoImages => 'No pictures yet';

  @override
  String get plAddPhoto => 'Add picture';

  @override
  String get plFromCamera => 'Take a photo';

  @override
  String get plFromGallery => 'Choose a picture';

  @override
  String get plPutFirst => 'Put first (shown in front of the name)';

  @override
  String get plFace => 'Face';

  @override
  String get plMakeFace => 'Make it first';

  @override
  String get plWithdraw => 'Take down';

  @override
  String get plWithdrawConfirm =>
      'Take this picture down? (It is kept on record.)';

  @override
  String get plUploaded => 'Picture added';

  @override
  String get plReorderHint =>
      'Drag to reorder. The first picture (the face) is shown in front of the product name on receiving, inspection, putaway, picking, shipping and order screens.';

  @override
  String get plFaceHint =>
      'The first picture (the face) is shown in front of the product name on every screen.';

  @override
  String get plGalleryTitle => 'Product pictures';

  @override
  String get plOpenLibrary => 'Product pictures';

  @override
  String get plTabPhotos => 'Pictures';

  @override
  String get plTabAttributes => 'Attributes';

  @override
  String get plTabSuppliers => 'By supplier';

  @override
  String get plAttributesHint =>
      'Our values. Each supplier\'s way of writing them (e.g. カラー \'BK\') is listed under Supplier names and read as ours (色 \'黒\').';

  @override
  String get plAttrNew => 'Add attribute';

  @override
  String get plAttrName => 'Attribute name';

  @override
  String get plAttrUnit => 'Unit (optional)';

  @override
  String get plAttrValue => 'Value';

  @override
  String get plAttrHeading => 'Heading (e.g. Colour)';

  @override
  String get plSuppliersHint =>
      'How each supplier calls this product — name, code, JAN, maker and attributes. Filled automatically by pre-training, imports and inspection.';

  @override
  String get plNoSuppliers => 'No supplier names yet';

  @override
  String get plSupplierAdd => 'Add supplier name';

  @override
  String get plSupplier => 'Supplier';

  @override
  String get plSupplierSaved => 'Saved';

  @override
  String get plWritings => 'Spellings seen';

  @override
  String get plAdopt => 'Use as ours';

  @override
  String plRemoveSupplierConfirm(String name) {
    return 'Remove $name\'s names and attributes for this product? (The reading dictionary keeps them.)';
  }

  @override
  String get ntFieldAttr => 'Attribute';

  @override
  String ntAttr(String name) {
    return 'Attribute: $name';
  }

  @override
  String ntLearnedLibrary(int profiles, int attributes) {
    return 'Learned: $profiles supplier names, $attributes attributes';
  }

  @override
  String get featNameFormats => 'Product format';

  @override
  String get featNameFormatsDesc =>
      'How display names are built (formats), and what makers and colours are called';

  @override
  String get nfTitle => 'Product format';

  @override
  String get nfTabFormats => 'Formats';

  @override
  String get nfTabMakers => 'Makers';

  @override
  String get nfTabValues => 'Attribute values';

  @override
  String get nfIntro =>
      'The display name is built from the name and its parts (maker, code, size, colour…) in the chosen format. Changing a format rebuilds every display name that uses it; names typed by hand stay.';

  @override
  String get nfDefault => 'Default';

  @override
  String nfProducts(int count) {
    return '$count products';
  }

  @override
  String get nfNew => 'Add format';

  @override
  String get nfEdit => 'Edit format';

  @override
  String get nfName => 'Format name';

  @override
  String get nfTemplate => 'Template';

  @override
  String get nfTemplateHint => 'The base name must be in it';

  @override
  String get nfInsert => 'Parts (tap to add)';

  @override
  String get nfPartBase => 'Base name';

  @override
  String get nfPartMaker => 'Maker';

  @override
  String get nfPartCode => 'Code';

  @override
  String get nfPartJan => 'JAN';

  @override
  String get nfPartUnit => 'Unit';

  @override
  String get nfSample => 'Example';

  @override
  String get nfSampleBase => 'Ballpoint pen';

  @override
  String get nfSampleMaker => 'Sample Stationery';

  @override
  String get nfSampleUnit => 'pc';

  @override
  String get nfSampleColor => 'red';

  @override
  String get nfMakeDefault => 'Default for new products';

  @override
  String get nfPreview => 'How the display names change';

  @override
  String get nfPreviewRefresh => 'Check';

  @override
  String get nfPreviewNone => 'No products use this format yet';

  @override
  String get nfNeedsBase => 'Put the base name in the template';

  @override
  String get nfNeedsName => 'Give the format a name';

  @override
  String nfSaved(int count) {
    return 'Saved. $count display names rebuilt';
  }

  @override
  String get nfSearchMaker => 'Search makers (any spelling)';

  @override
  String get nfMakersHint =>
      'Renaming a maker renames all its products. The old name keeps reading as the same maker.';

  @override
  String get nfRename => 'Rename maker';

  @override
  String get nfNewName => 'New name';

  @override
  String nfDialects(int count) {
    return '$count other spellings';
  }

  @override
  String nfMakerRenamed(int count) {
    return 'Applied to $count products';
  }

  @override
  String get nfValuesHint =>
      'Call an attribute value something else everywhere (e.g. colour 赤 → レッド). Product names with it and the suppliers’ words for it follow. The old value keeps reading as the new one.';

  @override
  String get nfAttribute => 'Attribute';

  @override
  String get nfFrom => 'Current value';

  @override
  String get nfTo => 'New value';

  @override
  String get nfRenameEverywhere => 'Rename everywhere';

  @override
  String nfValueRenamed(int count) {
    return '$count products changed';
  }

  @override
  String get pnTitle => 'Display name';

  @override
  String get pnBaseName => 'Name (as shops show it)';

  @override
  String get pnUnit => 'Unit';

  @override
  String get pnListPrice => 'List price';

  @override
  String get pnFormat => 'Format';

  @override
  String pnFormatDefault(String name) {
    return 'Default format ($name)';
  }

  @override
  String get pnManual => 'Type the display name by hand (no format)';

  @override
  String get pnName => 'Display name';

  @override
  String get pnPreview => 'Display name';

  @override
  String get pnLegacy =>
      'This product is not in parts yet. Enter its name and the format builds the display name.';

  @override
  String get pnAttrsHint =>
      'Size, colour and so on are set on the Attributes tab of the product pictures screen';

  @override
  String get pnNeedsBase => 'Enter the name';

  @override
  String get pnSaved => 'Display name updated';

  @override
  String rpOpen(int count) {
    return 'Register new products in our format ($count)';
  }

  @override
  String get rpTitle => 'Register in our format';

  @override
  String get rpIntro =>
      'These are the document’s new lines as products in our format. Check and correct them, then register. Registering also learns this supplier’s way of writing them.';

  @override
  String get rpNone =>
      'Nothing new to register (lines without a JAN and products we have are left out)';

  @override
  String get rpFromCode =>
      'The document has no name for it; the code stands in for now';

  @override
  String rpRegister(int count) {
    return 'Register $count';
  }

  @override
  String rpRegistered(int count) {
    return '$count products registered';
  }

  @override
  String get rpNeedsMaker =>
      'Every chosen product needs a maker and a base name';

  @override
  String get ntFieldListPrice => 'List price';

  @override
  String get ntFieldDiscountRate => 'Rate';

  @override
  String get ntFieldUnit => 'Unit';

  @override
  String get ntFieldSupplierCode => 'Supplier’s own code';

  @override
  String get ntMatchRegistered => 'Registered in our format';

  @override
  String get featFieldLibrary => 'Field library';

  @override
  String get featFieldLibraryDesc =>
      'Every heading companies use (JAN, JANコード, ジャパンコード…) in one place, and the names this system shows';

  @override
  String get flTitle => 'Field library';

  @override
  String get flIntro =>
      'Each thing a document column can mean (JAN, maker, code…) with every heading companies use for it. Headings are added by imports and pre-training. Use the pencil to choose the name this system shows, per language (empty = the built-in name).';

  @override
  String flBuiltIn(String name) {
    return 'Built-in name: $name';
  }

  @override
  String get flEditNames => 'Choose the names shown';

  @override
  String flNamesHint(String name) {
    return 'A language left empty keeps the built-in name \"$name\".';
  }

  @override
  String get flLangJa => 'Japanese';

  @override
  String get flLangEn => 'English';

  @override
  String get flLangZh => 'Chinese';

  @override
  String get flSaved => 'Names saved';

  @override
  String flHeadings(int count) {
    return '$count headings';
  }

  @override
  String get flAddHeading => 'Add a heading';

  @override
  String flAddHeadingTo(String name) {
    return 'Add a heading for \"$name\"';
  }

  @override
  String get flHeading => 'Heading (as the document writes it)';

  @override
  String get flEveryone => 'Everyone';

  @override
  String flOnlyFor(String name) {
    return 'Only $name';
  }

  @override
  String flHeadingAdded(String header) {
    return 'Added \"$header\"';
  }

  @override
  String get flAttributes => 'Product attributes';

  @override
  String get flAttributesHint =>
      'Attribute names (colour, size…) are changed on the Attributes tab of the product pictures screen.';

  @override
  String get ntFieldUpstreamCode => 'The company’s supplier code';

  @override
  String get ntFieldCustomerCode => 'Their code for us';

  @override
  String get ntFlagJanExponent =>
      'The JAN lost its digits to exponent form (e.g. 4.90E+12)';

  @override
  String get pcRulesTitle => 'Numbering our partner codes';

  @override
  String get pcRulesHint =>
      'When a new company is added without a code, ours is numbered by this rule. Each company’s code can be changed later.';

  @override
  String get pcPrefix => 'Prefix';

  @override
  String get pcDigits => 'Digits';

  @override
  String get pcNext => 'Next number';

  @override
  String pcNextCode(String code) {
    return 'Next code: $code';
  }

  @override
  String get pcRulesSaved => 'Numbering saved';

  @override
  String get pcIssueMissing => 'Number those without a code';

  @override
  String pcIssued(int count) {
    return '$count companies numbered';
  }

  @override
  String get pcOurCode => 'Our code for this company';

  @override
  String get pcAutoHint => 'Left empty, it is numbered by our rule';

  @override
  String get pcTheirCode => 'Their code for us';

  @override
  String get pcTheirCodeHint =>
      'Our number on their invoices and quotes; filled from their documents when seen';

  @override
  String pcOurCodeShort(String code) {
    return 'Ours $code';
  }

  @override
  String pcTheirCodeShort(String code) {
    return 'Theirs for us $code';
  }

  @override
  String get pcVendorCodesTitle => 'This company’s supplier codes';

  @override
  String get pcVendorCodesHint =>
      'Numbers this company gives its own suppliers (makers). They are not our codes.';

  @override
  String get ntFlagJanDisplayExponent =>
      'The JAN is shown in exponent form (e.g. 4.90E+12); read from the full 13 digits it holds';

  @override
  String get ntFlagJanRestored =>
      'The JAN had lost its digits; taken from the product the 品番 names (its leading digits agree). Please check';

  @override
  String get ntFlagJanRestoreMismatch =>
      'The JAN lost its digits, and the 品番’s product does not match what is left, so nothing was filled in';

  @override
  String get ntFlagJanCodeMismatch =>
      'The JAN and the 品番 point to different products';

  @override
  String get ntAltCodeProduct => 'The product the 品番 names';

  @override
  String get ntMatchJanRestored => 'JAN taken from the 品番';

  @override
  String importJanWarnings(int count) {
    return '$count lines need their JAN checked (tap ⚠ to say whether the warning was right)';
  }

  @override
  String importJanDisplayExponent(int count) {
    return '$count JANs are shown in exponent form in the file (e.g. 4.90E+12) but were read right from their full digits. Saving the file as CSV would lose the digits, so ask for the Excel file as it is';
  }

  @override
  String get wrTitle => 'Check the warning';

  @override
  String get wrQuestion =>
      'Was this warning right? Your answer is used to tune the warning rules.';

  @override
  String get wrNote => 'Note (optional)';

  @override
  String get wrNoteHint => 'e.g. the case and the single item share a 品番';

  @override
  String get wrRight => 'It was right';

  @override
  String get wrWrong => 'Wrong (nothing was amiss)';

  @override
  String get wrThanks => 'Reported; it will be used to tune the warnings';

  @override
  String get wrStatsTitle => 'How right the warnings were';

  @override
  String get wrStatsHint =>
      'What the people checking reported. Warnings often wrong get their rules reviewed.';

  @override
  String get wrStatsEmpty => 'No reports yet. Tap ⚠ on a line to report';

  @override
  String wrRightCount(int count) {
    return 'Right $count';
  }

  @override
  String wrWrongCount(int count) {
    return 'Wrong $count';
  }

  @override
  String get ntFieldMulti => 'Several fields in one cell';

  @override
  String get ntFieldMultiPick => 'Several fields in one cell…';

  @override
  String ntMultiOf(String parts) {
    return 'Combined: $parts';
  }

  @override
  String get ntPartSkip => 'Skip';

  @override
  String get ntSepAuto => 'Automatic (／ or / when present, else spaces)';

  @override
  String get ntSepSpace => 'Spaces';

  @override
  String ntSepChar(String sep) {
    return '\"$sep\"';
  }

  @override
  String get ntSeparator => 'Separator';

  @override
  String ntPartsTitle(String header) {
    return 'How \"$header\" splits';
  }

  @override
  String get ntPartsHint =>
      'Tap the fields this cell holds, left to right. The last one takes whatever is left, so a 品番 with a space stays whole.';

  @override
  String get ntPartsEmpty => 'None chosen yet';

  @override
  String get ntPartsAdd => 'Add a field';

  @override
  String get ntFlagTotalMismatch =>
      'The lines do not add up to the document’s total';

  @override
  String get ntReadPdfText => 'Read from the PDF’s own text';

  @override
  String get ntNotesTitle => 'Reading notes (for the AI)';

  @override
  String get ntNotesHint =>
      'Written here, it is given to the AI with every PDF or photo from this company';

  @override
  String get ntNotesExample =>
      'e.g. The JAN is in the 備考 column. Skip the codes like 9A or 8E before the 品番.';

  @override
  String get ntNotesSaved => 'Reading notes saved';

  @override
  String totalsOk(String sum) {
    return 'The lines come to $sum, as the document says';
  }

  @override
  String totalsMismatch(String sum, String expected) {
    return 'The lines come to $sum but the document says $expected; a quantity or price may be misread';
  }

  @override
  String totalsNotFound(String sum) {
    return 'The lines come to $sum, which matches none of the document’s totals';
  }

  @override
  String get totalsReport => 'Report';

  @override
  String get wtSection => 'Weight';

  @override
  String get wtAdd => 'Enter weight';

  @override
  String get wtEdit => 'Change weight';

  @override
  String get wtNone => 'No weight yet; it is left out of shipping weights';

  @override
  String wtPerUnit(String weight, String unit) {
    return '$weight per $unit';
  }

  @override
  String wtGramsLabel(String unit) {
    return 'Weight of $unit';
  }

  @override
  String get wtSourceManual => 'Entered';

  @override
  String get wtSourceMeasured => 'Weighed here';

  @override
  String get wtSourceWeb => 'From the web';

  @override
  String get wtUrl => 'Page it came from (optional)';

  @override
  String get wtNote => 'Note (optional)';

  @override
  String get wtClear => 'Clear weight';

  @override
  String get wtInvalid => 'Enter a weight of 0 or more';

  @override
  String get wtPackEdit => 'Change pack and weight';

  @override
  String get wtPackageLabel => 'Weight of the empty box or case (optional)';

  @override
  String get wtPackageHint => 'Added to the pieces (count × unit weight)';

  @override
  String get wtGrossLabel => 'One whole pack, weighed (optional)';

  @override
  String get wtGrossHint => 'When given, it wins over the calculation';

  @override
  String get wtPackNoUnitWeight =>
      'This product has no unit weight yet, so a pack weighs nothing unless weighed whole';

  @override
  String get swSection => 'Expected shipping weight';

  @override
  String get swGoods => 'Goods';

  @override
  String swGoodsLine(String weight) {
    return '$weight of goods';
  }

  @override
  String swBoxes(int count) {
    return '$count boxes';
  }

  @override
  String get swMaterial => 'Packing material';

  @override
  String get swTotal => 'Total (expected)';

  @override
  String get swMeasured => 'Weighed';

  @override
  String swMissing(int count) {
    return '$count products have no weight and are left out';
  }

  @override
  String get swNoPlan => 'No boxes planned yet';

  @override
  String get swPlanned => 'Boxes planned';

  @override
  String swSuggest(String list) {
    return 'By weight: $list';
  }

  @override
  String swSuggestOne(int count) {
    return 'By weight: $count';
  }

  @override
  String swCarton(int no, String type) {
    return 'Box $no $type';
  }

  @override
  String get swNoType => '(no type)';

  @override
  String swEmpty(String weight) {
    return 'box $weight';
  }

  @override
  String swMaterialOf(String weight) {
    return 'packing $weight';
  }

  @override
  String swEstimate(String weight) {
    return 'about $weight';
  }

  @override
  String get swSetBox => 'Box type and weight';

  @override
  String get swPlanAction => 'Plan boxes';

  @override
  String get swBoxType => 'Box type';

  @override
  String get ctTitle => 'Box types';

  @override
  String get ctAdd => 'Add a box';

  @override
  String get ctEdit => 'Change box';

  @override
  String get ctHint =>
      'The boxes you ship in. Expected weights use these figures. Turn off \"In use\" for a box you no longer use; past shipments still name it.';

  @override
  String get ctName => 'Name (e.g. 100 size)';

  @override
  String get ctLength => 'Length';

  @override
  String get ctWidth => 'Width';

  @override
  String get ctHeight => 'Height';

  @override
  String get ctEmptyWeight => 'Empty box weight';

  @override
  String get ctMaterial => 'Packing material weight';

  @override
  String get ctMaxLoad => 'Most a box takes';

  @override
  String ctMaxLoadOf(String kg) {
    return 'up to $kg kg';
  }

  @override
  String get ctDefault => 'Usual box';

  @override
  String get ctActive => 'In use';

  @override
  String get ctInactive => 'Retired';

  @override
  String get ctSaved => 'Box saved';

  @override
  String get groupProducts => 'Products';

  @override
  String get planMenu => 'More';

  @override
  String get planDelete => 'Delete this plan';

  @override
  String planDeleteQ(String number) {
    return 'Delete \"$number\"?';
  }

  @override
  String get planDeleteBody =>
      'Its lines go with it. Upload it again with Import plan when it is needed. A plan with a recorded receipt cannot be deleted.';

  @override
  String planDeleted(String number) {
    return 'Deleted \"$number\"';
  }

  @override
  String get productsListView => 'List';

  @override
  String get productsPhotoView => 'Photos';

  @override
  String get productNameEnTitle => 'English name';

  @override
  String get productNameEnAdd => 'Add English name';

  @override
  String get productNameEnLabel =>
      'English name (shown on English and Chinese screens)';

  @override
  String get uomPcs => 'pc';

  @override
  String get uomSet => 'set';

  @override
  String get uomPack => 'pack';

  @override
  String get uomBox => 'box';

  @override
  String get uomCase => 'case';

  @override
  String get uomBag => 'bag';

  @override
  String get uomRoll => 'roll';

  @override
  String get uomSheet => 'sheet';

  @override
  String get uomDozen => 'dozen';

  @override
  String get uomPallet => 'pallet';

  @override
  String get productNamesTitle => 'Names by language';

  @override
  String get productNamesJa => 'Japanese (name)';

  @override
  String get productNamesEn =>
      'English (shown on English screens, and when there is no Chinese name)';

  @override
  String get productNamesZh =>
      'Chinese (shown on Chinese screens and on prints in Chinese)';

  @override
  String get featPrintLanguage => 'Print languages';

  @override
  String get featPrintLanguageDesc =>
      'Which languages delivery notes, packing lists and carton labels print in, and their words';

  @override
  String get plLanguagesTitle => 'Languages to print';

  @override
  String get plLanguagesHint =>
      'In the order you tap them. The first prints large and the rest smaller beneath it. Product names print in the same order where the product has a name in that language.';

  @override
  String plPreview(String sample) {
    return 'e.g. $sample';
  }

  @override
  String get plSaved => 'Saved';

  @override
  String get plWordsTitle => 'Words on documents and labels';

  @override
  String get plWordsHint =>
      'Tap a word to change its Japanese, English and Chinese.';

  @override
  String get plWordNeedsAll => 'Fill in all three languages';

  @override
  String get productMenu => 'Actions';

  @override
  String get productActivate => 'Activate';

  @override
  String get productAddOne => 'Add a product';

  @override
  String get productDeleteQ => 'Delete this product?';

  @override
  String productDeleteBody(String name, String jan) {
    return '$name (JAN $jan) will be deleted. This cannot be undone. A product used in stock or a transaction cannot be deleted; deactivate it instead.';
  }

  @override
  String get productDeleteAction => 'Delete';

  @override
  String productDeleted(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String get productDeleteInUseTitle => 'This product cannot be deleted';

  @override
  String get productDeleteInUse =>
      'It is used by stock, an order, a receipt, a shipment or an invoice. Deactivate it instead, so its history stays readable.';

  @override
  String get productDeleteNotReady =>
      'Deleting is not set up in the database yet (delete_product in 0119). Ask an administrator to apply it.';

  @override
  String get quoteImportTitle => 'Register from a file';

  @override
  String get quoteImportIntro =>
      'The AI reads any file listing products (Excel, PDF or a photo): a quotation, an invoice, a delivery note or our own catalogue. It sorts each line into maker, name, item code, JAN, spec and prices. Products we do not have yet can be registered in our format. Choosing the supplier is optional: the company named on the file is looked for.';

  @override
  String get quoteSupplier => 'Supplier';

  @override
  String get quoteChooseSupplier => 'Choose the supplier first';

  @override
  String get quoteChooseFile => 'Choose the quotation file';

  @override
  String get quoteRead => 'Read with AI';

  @override
  String get quoteReading => 'Reading. A PDF or photo can take about a minute.';

  @override
  String get quoteNothingRead =>
      'No product lines could be read. Check that the table has headings (JAN, name, price…).';

  @override
  String get quoteUnverified =>
      'The AI\'s two readings disagreed in places; check the figures';

  @override
  String quoteSummary(int total, int known, int fresh, int noJan) {
    return '$total lines: $known known, $fresh new, $noJan without a JAN';
  }

  @override
  String quoteRegister(int count) {
    return 'Register new products ($count)';
  }

  @override
  String quoteSave(int count) {
    return 'Save prices ($count)';
  }

  @override
  String quoteSaved(int prices, int products) {
    return 'Saved $prices prices ($products products)';
  }

  @override
  String get quoteLineKnown => 'Known';

  @override
  String get quoteLineRegistered => 'Registered now';

  @override
  String get quoteLineNew => 'New';

  @override
  String get quoteLineNoJan => 'No JAN';

  @override
  String quoteTheirName(String name) {
    return 'Their name: $name';
  }

  @override
  String quoteUnitPrice(String price) {
    return 'Unit $price';
  }

  @override
  String quoteListPrice(String price) {
    return 'List $price';
  }

  @override
  String quoteRate(String rate) {
    return 'Rate $rate';
  }

  @override
  String quoteCase(String count) {
    return 'Case $count';
  }

  @override
  String get lifecycleActive => 'Active';

  @override
  String get lifecycleDormant => 'Dormant';

  @override
  String get lifecycleDiscontinued => 'Discontinued';

  @override
  String get lifecycleArchived => 'Archived';

  @override
  String get lifecycleToActive => 'Make active';

  @override
  String get lifecycleToDormant => 'Make dormant';

  @override
  String get lifecycleToDiscontinued => 'Discontinue';

  @override
  String get lifecycleToArchived => 'Archive';

  @override
  String get lcSelect => 'Choose and change';

  @override
  String lcSelected(int count) {
    return '$count chosen';
  }

  @override
  String lcSelectAll(int count) {
    return 'Choose all shown ($count)';
  }

  @override
  String get lcClear => 'Clear';

  @override
  String get lcChange => 'Change state';

  @override
  String get lcHint =>
      'Tap a product to choose or exclude it. Narrow the list with the filters first to choose all of them at once.';

  @override
  String lcConfirm(int count, String state) {
    return 'Make $count products \"$state\"?';
  }

  @override
  String get lcActiveBody =>
      'They can be chosen again for receiving, shipping and orders.';

  @override
  String get lcDormantBody =>
      'Not handled for now: they cannot be chosen for receiving or shipping, and can be made active again at any time.';

  @override
  String get lcDiscontinuedBody =>
      'Ended by the maker or by us: they cannot be chosen for receiving or shipping. Their history and stock records stay.';

  @override
  String get lcArchivedBody =>
      'Kept out of the everyday list. Its data, history and stock records all stay, and it can be made active again at any time (choose \"Archived\" in the state filter to see it).';

  @override
  String get lcReason => 'Reason (optional), e.g. ended by the maker';

  @override
  String lcDone(int count, String state) {
    return '$count products are now \"$state\"';
  }

  @override
  String get pfLifecycle => 'State';

  @override
  String get pfMaker => 'Maker';

  @override
  String get pfSupplier => 'Supplier';

  @override
  String get pfCategory => 'Category';

  @override
  String get pfStock => 'Stock';

  @override
  String get pfStockAll => 'All';

  @override
  String get pfStockIn => 'In stock';

  @override
  String get pfStockOut => 'Out of stock';

  @override
  String get pfClear => 'Clear filter';

  @override
  String pfShowing(int shown, int total) {
    return 'Showing $shown of $total';
  }

  @override
  String get pfNoneMatch =>
      'No product matches the filters. Change them or clear them.';

  @override
  String get stockNone => 'No stock';

  @override
  String stockLine(int onHand) {
    return 'Stock $onHand';
  }

  @override
  String stockLineReserved(int onHand, int reserved, int available) {
    return 'Stock $onHand, reserved $reserved, available $available';
  }

  @override
  String get stockTitle => 'Stock by warehouse';

  @override
  String stockWarehouseRow(int onHand, int reserved, int available) {
    return 'On hand $onHand, reserved $reserved, available $available';
  }

  @override
  String get pdBasics => 'Details';

  @override
  String get pdMaker => 'Maker';

  @override
  String get pdCode => 'Item code';

  @override
  String get pdJan => 'JAN';

  @override
  String get pdCategory => 'Category';

  @override
  String get pdUnit => 'Unit';

  @override
  String get pdListPrice => 'List price';

  @override
  String get pdPrice => 'Price';

  @override
  String get pdSuppliers => 'Suppliers';

  @override
  String get pdSpec => 'Spec';

  @override
  String get quoteSupplierOptional => 'Supplier (optional)';

  @override
  String get quoteSupplierNone => 'None (look on the file)';

  @override
  String get quoteSupplierHint =>
      'Choosing one reads the file in its way of writing, and lets its prices be saved';

  @override
  String get quoteSupplierDetected =>
      'Found from the company named on the file';

  @override
  String get quoteSaveNeedsSupplier =>
      'Choose the supplier to save prices (not needed to register products)';

  @override
  String get quoteOurProduct => 'Our product';

  @override
  String get quoteTheirCode => 'Their code';

  @override
  String get quoteCaseLabel => 'Case';

  @override
  String get quoteUnitPriceLabel => 'Unit price';

  @override
  String get quoteRateLabel => 'Rate';

  @override
  String get quoteLineArchived => 'Archived';

  @override
  String get quoteLineDormant => 'Dormant';

  @override
  String get quoteLineDiscontinued => 'Discontinued';

  @override
  String quoteInactiveNote(int count) {
    return '$count are registered but not active (archived, dormant or discontinued), so the library\'s list does not show them.';
  }

  @override
  String quoteRestore(int count) {
    return 'Make active ($count)';
  }

  @override
  String quoteRestored(int count) {
    return '$count made active';
  }

  @override
  String get pfNoneMatchTitle => 'No product matches the filters';

  @override
  String pfHiddenByState(String states) {
    return 'Some products are hidden by the state filter: $states';
  }

  @override
  String pfShowState(String state, int count) {
    return 'Show $count $state';
  }

  @override
  String get pfShowEverything => 'Show every product';

  @override
  String get quoteWakePolicy =>
      'Products on a file are taken to be ones we mean to handle, so by state: dormant → made active; archived → made active (administrator only); discontinued → left as it is (ended by the maker; tick its line to bring it back). Each line\'s tick changes it. Stock comes from receiving and does not change here.';

  @override
  String quoteWakeCount(int wake, int keep) {
    return 'Make active: $wake, leave as is: $keep';
  }

  @override
  String get quoteWakeLine => 'Make this product active';

  @override
  String get quoteWakeDiscontinued =>
      'This product is discontinued (e.g. ended by the maker). Tick to handle it again';

  @override
  String get quoteWakeNeedsAdmin =>
      'Bringing back archived or discontinued products needs the administrator';

  @override
  String quoteSaveAndWake(int count, int wake) {
    return 'Save prices ($count) and make active ($wake)';
  }

  @override
  String quoteRestoredSome(int changed, int skipped) {
    return '$changed made active ($skipped left: not permitted)';
  }

  @override
  String supTitle(int count) {
    return 'Suppliers ($count)';
  }

  @override
  String supCount(int count) {
    return '$count suppliers';
  }

  @override
  String supMore(int count) {
    return '+$count more';
  }

  @override
  String get supCheapest => 'Cheapest';

  @override
  String get supPrimary => 'Main';

  @override
  String supTheirName(String name) {
    return 'Their name: $name';
  }

  @override
  String supTheirCode(String code) {
    return 'Their code: $code';
  }

  @override
  String supUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get supNoPrice => 'No price yet';

  @override
  String get pdTabOurs => 'Ours';

  @override
  String pdSupplierTerms(String name) {
    return 'Terms with $name';
  }

  @override
  String get pdProductId => 'Product ID';

  @override
  String get featPriceBook => 'Price book';

  @override
  String get featPriceBookDesc =>
      'Each supplier\'s names, prices and rates for products, by branch and period — read from files and kept apart from the product library';

  @override
  String get clTitle => 'Price book';

  @override
  String get clSearchHint =>
      'Search by name, maker, item code, JAN or a supplier\'s writing';

  @override
  String get clEmpty => 'The price book is empty';

  @override
  String get clEmptyBody =>
      'Use \"Import from a file\" to read a quotation, invoice or catalogue.';

  @override
  String get clInMaster => 'In the library';

  @override
  String get clNotInMaster => 'Not in the library';

  @override
  String get clToMaster => 'Add to the product library';

  @override
  String clToMasterDone(int created, int linked, int skipped) {
    return 'Added to the product library: $created new, $linked linked to existing, $skipped skipped (no JAN or maker)';
  }

  @override
  String get clDelete => 'Delete from the price book';

  @override
  String clDeleteQ(int count) {
    return 'Delete $count from the price book?';
  }

  @override
  String get clDeleteBody =>
      'The price book items and their price history by supplier are deleted, for good. The product library, stock, orders and receipts are not touched.';

  @override
  String clDeleted(int count) {
    return '$count deleted from the price book';
  }

  @override
  String get ciTitle => 'Import from a file';

  @override
  String get ciIntro =>
      'The AI reads a quotation, invoice, delivery note or catalogue (Excel, PDF or a photo), sorts each line into maker, name, item code, JAN, spec and prices, and puts it into the price book. An item with the same JAN is updated. The master and stock are not touched.';

  @override
  String get ciTermsFor => 'Prices (optional)';

  @override
  String get ciBranch => 'Supplier branch';

  @override
  String get ciBranchHint => 'e.g. Osaka branch (blank: all branches)';

  @override
  String ciValidFrom(String date) {
    return 'From $date';
  }

  @override
  String ciSummary(int total, int fresh, int known) {
    return '$total lines: $fresh new, $known updating items in the price book';
  }

  @override
  String get ciNoSupplierNote =>
      'Without a supplier only the products go in; their prices are not kept.';

  @override
  String ciImport(int count) {
    return 'Import into the price book ($count)';
  }

  @override
  String ciDone(int created, int updated, int terms) {
    return 'Imported: $created new, $updated updated, $terms prices';
  }

  @override
  String get ciLineNew => 'New';

  @override
  String get ciLineUpdate => 'Update';

  @override
  String get citOverview => 'Overview';

  @override
  String get citSourceFile => 'From file';

  @override
  String get citMaster => 'Library and stock';

  @override
  String get citFoundByJan =>
      'A library product with the same JAN (not linked yet)';

  @override
  String get citOpenMaster => 'Open in the product library';

  @override
  String get citNotInMaster =>
      'Not in the library yet. Choose it in the list and add it to the product library to use it for stock and orders.';

  @override
  String get citCurrentTerms => 'Current terms (by supplier and branch)';

  @override
  String get citNoTerms => 'No prices yet';

  @override
  String get citAddTerm => 'Add terms';

  @override
  String get citNewTerm => 'New terms';

  @override
  String get citAddBranch => 'Add terms for another branch';

  @override
  String get citAllBranches => 'All branches';

  @override
  String citSupplierHint(String name) {
    return 'The history of terms with $name. New terms end the earlier ones the day before, which stay here.';
  }

  @override
  String citFrom(String date) {
    return '$date –';
  }

  @override
  String citPeriod(String from, String to) {
    return '$from – $to';
  }

  @override
  String get citPast => 'Ended';

  @override
  String get citValidFromField => 'From (YYYY-MM-DD)';

  @override
  String get citRateField => 'Rate (60 or 0.6)';

  @override
  String get citTheirName => 'Their name';

  @override
  String get clOpenPriceBook => 'Open the price book';

  @override
  String get specSizeWeight => 'Size and weight';

  @override
  String get specWeight => 'Weight';

  @override
  String get specSize => 'Size';

  @override
  String specSizeValue(String w, String d, String h) {
    return 'W $w × D $d × H $h mm';
  }

  @override
  String get specNotEntered => 'Not entered';

  @override
  String get specSizeAdd => 'Enter the size';

  @override
  String get specSizeEdit => 'Change the size';

  @override
  String get specWidth => 'Width';

  @override
  String get specDepth => 'Depth';

  @override
  String get specHeight => 'Height';

  @override
  String get specSizeNote => 'Other notation (A4, φ10×140mm … optional)';

  @override
  String get specSizeHint =>
      'The product\'s own outer size, not its box, in millimetres.';

  @override
  String get specSizeInvalid => 'Enter the size as numbers of 0 or more';

  @override
  String get specSizeClear => 'Clear the size';

  @override
  String get specSourceFile => 'From a file';

  @override
  String get specWeightField => 'Weight (g)';

  @override
  String get citEdit => 'Edit the item';

  @override
  String get citNameField => 'Product name';

  @override
  String get citSaved => 'Saved';

  @override
  String get citSpecFromPriceBook =>
      'The size, weight and pictures here are the price book\'s own record; changing the product library does not change them.';

  @override
  String get citHowTheyCall => 'How this supplier calls it, and its terms now';

  @override
  String get citRateLabel => 'Rate';

  @override
  String get citTheirCodeLabel => 'Their item code';

  @override
  String get citWhere => 'Branch';

  @override
  String get citNoNaming => 'No name from this supplier yet';

  @override
  String get rmAction => 'Remove for good';

  @override
  String rmQ(int count) {
    return 'Remove $count from the product library for good?';
  }

  @override
  String get rmBody =>
      'They leave the product library for good, with their names, codes, units and picture records.\nProducts with stock, receipts, shipments or orders are not removed and stay as they are.\nThe price book keeps its items: only the link goes, and comes back by JAN if the product is added again.';

  @override
  String get rmConfirmLabel => 'Type 削除 to confirm';

  @override
  String get rmConfirmWord => '削除';

  @override
  String rmDone(int removed) {
    return '$removed removed for good';
  }

  @override
  String rmDoneInUse(int removed, int inUse) {
    return '$removed removed for good. $inUse have stock, receipt or shipment records and were kept (they can stay archived)';
  }

  @override
  String get ciLineNoMaster => 'Not for the library (no JAN or maker)';

  @override
  String get pmImportFile => 'Register from a file';

  @override
  String get pkTitle => 'Packing and gross weight';

  @override
  String get pkIntro =>
      'Price book items not in the product library yet. Choose the ones you will buy and take them in. An item whose JAN is already in the library is linked rather than made again. The price book keeps its records.';

  @override
  String get pkEmpty => 'Nothing to take in';

  @override
  String get pkEmptyBody =>
      'Every price book item is already in the library. If the price book is empty, read a file into it first.';

  @override
  String pkSelectAll(int count) {
    return 'Choose all that can come in ($count)';
  }

  @override
  String pkImport(int count) {
    return 'Take $count into the library';
  }

  @override
  String get pkBlocked => 'No JAN or maker (cannot come in)';

  @override
  String get pmFromPriceBook => 'From the price book';

  @override
  String get libImportTitle => 'Register in the library from a file';

  @override
  String get libImportIntro =>
      'The AI reads a product list of your own (Excel, CSV, PDF or a photo), sorts each line into maker, name, item code, JAN, attributes, size and weight, and registers it straight in the product library. A product with the same JAN is updated. Nothing goes into the price book (read suppliers\' quotations there).';

  @override
  String libImportSummary(int total, int fresh, int known, int blocked) {
    return '$total lines: $fresh new, $known updates, $blocked cannot be registered (no JAN or maker)';
  }

  @override
  String libImportAction(int count) {
    return 'Register in the library ($count)';
  }

  @override
  String libImportDone(int created, int updated, int skipped) {
    return 'Registered: $created new, $updated updated, $skipped not registered';
  }

  @override
  String libImportInactive(int count) {
    return '$count of the updated products are still archived, dormant or discontinued. To use them, choose them in the list and bring them back.';
  }

  @override
  String get libLineNew => 'New';

  @override
  String get libLineUpdate => 'Update';

  @override
  String get pmNew => 'Register';

  @override
  String get pmNewTitle => 'How do you want to register products?';

  @override
  String get pmNewFileDesc =>
      'Read a product list (Excel, CSV, PDF or a photo) into the price book, then choose the products to register';

  @override
  String get pmNewPriceBookDesc =>
      'Files (quotations, invoices, product lists) are read in the price book; choose here the products to register';

  @override
  String get pmNewManual => 'Add one by hand';

  @override
  String get pmNewManualDesc =>
      'Enter the fields and register one product (nothing is required)';

  @override
  String get plTabList => 'Products';

  @override
  String plTabAlerts(int count) {
    return 'Alerts ($count)';
  }

  @override
  String get alEmpty => 'No alerts';

  @override
  String get alEmptyBody =>
      'When a file is registered, lines whose JAN or item code is already registered come here instead of being registered.';

  @override
  String get alHint =>
      'These lines were not registered. If needed, open the registered product and edit it, or correct the line and register it again.';

  @override
  String get alReasonJanExists => 'JAN already registered';

  @override
  String get alReasonJanInFile => 'JAN repeated in the same file';

  @override
  String get alReasonSkuExists => 'Item code already registered';

  @override
  String alExisting(String name) {
    return 'Registered product: $name';
  }

  @override
  String alFrom(String file, int row) {
    return '$file, row $row';
  }

  @override
  String get alOpenExisting => 'Open the registered product';

  @override
  String alDeleteSelected(int count) {
    return 'Delete chosen alerts ($count)';
  }

  @override
  String alDeleteAll(int count) {
    return 'Delete all alerts ($count)';
  }

  @override
  String alDeleteQ(int count) {
    return 'Delete $count alerts for good?';
  }

  @override
  String get alDeleteBody =>
      'Only the alert records go, for good. Products in the library are not touched.';

  @override
  String alDeleted(int count) {
    return '$count alerts deleted';
  }

  @override
  String libImportSummary2(int total, int fresh, int alerts) {
    return '$total lines: $fresh to register, $alerts alerts (JAN or item code already registered, or repeated in the file)';
  }

  @override
  String libImportDone2(int created, int alerts) {
    return 'Registered $created; $alerts alerts (see the Alerts tab)';
  }

  @override
  String get libLineAlert => 'Alert (duplicate)';

  @override
  String get pfDupTitle => 'A product with this JAN or item code exists';

  @override
  String pfDupJanBody(String name) {
    return 'This JAN is already registered as “$name”, so it cannot be registered again.';
  }

  @override
  String pfDupSkuBody(String name) {
    return 'This item code is already registered as “$name”, so it cannot be registered again.';
  }

  @override
  String get productColor => 'Colour';

  @override
  String get productNewHint =>
      'Only what you enter is registered; nothing is required.';

  @override
  String get productNameRequiredEdit => 'Enter a name';

  @override
  String get ntFlagQtyFromAmount =>
      'Quantity = amount ÷ unit price (none printed on the line)';

  @override
  String get featCompanyProfile => 'Our company';

  @override
  String get featCompanyProfileDesc =>
      'Our name, other names and registration number — used to tell us (the addressee) from the supplier on documents';

  @override
  String get featEvidence => 'Upload history';

  @override
  String get featEvidenceDesc =>
      'Every delivery note, invoice or quote read is kept as evidence and can be downloaded again';

  @override
  String get cpHint =>
      'When a document is read, the company with these names or this registration number is taken as us (the addressee), and the other company as the supplier.';

  @override
  String get cpNotSet =>
      'Our name is not set yet. Setting it makes the supplier reading surer (without it, the reader still goes by \"〇〇御中\" and where the registration number and address stand).';

  @override
  String get cpName => 'Company name';

  @override
  String get cpNameKana => 'Name in kana';

  @override
  String get cpNameEn => 'Name in English';

  @override
  String get cpAliases =>
      'Other names, short names, former names, branches (one per line)';

  @override
  String get cpRegNo => 'Registration number (T + 13 digits)';

  @override
  String get cpPostal => 'Postal code';

  @override
  String get cpAddress => 'Address';

  @override
  String get cpPhone => 'Phone';

  @override
  String get cpFax => 'Fax';

  @override
  String get cpEmail => 'Email';

  @override
  String get cpSave => 'Save';

  @override
  String get cpSaved => 'Our company saved';

  @override
  String get cpNameRequired => 'Enter the company name';

  @override
  String get cpReadOnly => 'Changing this needs user management permission';

  @override
  String get cpSuggestions => 'Recent documents were addressed to';

  @override
  String get cpSuggestionsHint =>
      'Companies written \"〇〇御中\" on documents read. If it is us, use it as the name or add it as another name.';

  @override
  String cpSuggestionCount(int count) {
    return '$count documents';
  }

  @override
  String get cpUseAsName => 'Use as name';

  @override
  String get cpAddAlias => 'Add as other name';

  @override
  String get evSupplierCandidates => 'Other companies on the document:';

  @override
  String evAddressee(String name) {
    return 'Addressed to (us): $name';
  }

  @override
  String get evSearch => 'Search by file, supplier or number';

  @override
  String get evAll => 'All';

  @override
  String get evPurposePlan => 'Inbound';

  @override
  String get evPurposeShipment => 'Outbound';

  @override
  String get evPurposeTraining => 'Training';

  @override
  String get evPurposeQuote => 'Quote';

  @override
  String get evPurposePriceBook => 'Price book';

  @override
  String get evPurposeLibrary => 'Product library';

  @override
  String get evPurposeOcr => 'Delivery note photo';

  @override
  String get evDownload => 'Download';

  @override
  String get evDownloaded => 'File saved';

  @override
  String get evEmpty => 'No files kept yet';

  @override
  String get evEmptyBody =>
      'Files read for inbound, outbound, quotes and more are kept here automatically.';

  @override
  String evCommitted(String ref) {
    return 'Saved as $ref';
  }

  @override
  String get evNotCommitted => 'Read only, not saved as a plan';

  @override
  String evLines(int count) {
    return '$count lines';
  }

  @override
  String get evFile => 'Original file';

  @override
  String get featAiHealth => 'AI status';

  @override
  String get featAiHealthDesc =>
      'Whether the AI is working, judged by answer rate, response time, reading agreement and totals match';

  @override
  String get ahVerdictGood => 'Working';

  @override
  String get ahVerdictWarn => 'Needs attention';

  @override
  String get ahVerdictBad => 'Not working';

  @override
  String get ahVerdictUnknown => 'No data yet';

  @override
  String get ahPeriod24h => '24 hours';

  @override
  String get ahPeriod7d => '7 days';

  @override
  String get ahPeriod30d => '30 days';

  @override
  String get ahAvailability => 'Answer rate';

  @override
  String get ahAvailabilityFormula => 'Calls answered ÷ calls made';

  @override
  String get ahLatency => 'Response time (slowest 5%)';

  @override
  String get ahLatencyFormula =>
      'The time 95% of answered calls came back within';

  @override
  String get ahAgreement => 'Reading agreement';

  @override
  String get ahAgreementFormula =>
      '1 − (lines the two readings disagreed on + lines the check added or removed) ÷ lines the AI read';

  @override
  String get ahTotals => 'Totals match';

  @override
  String get ahTotalsFormula =>
      'Files whose lines add up to the document total ÷ files that could be compared';

  @override
  String ahThresholdHigher(String good, String warn) {
    return 'Working at $good or more, attention at $warn or more, below that not working';
  }

  @override
  String ahThresholdLower(String good, String warn) {
    return 'Working at $good or less, attention at $warn or less, above that not working';
  }

  @override
  String ahCalls(int total, int ok, int failed) {
    return '$total calls ($ok answered, $failed failed)';
  }

  @override
  String ahTokens(String input, String output) {
    return 'Tokens used: $input in, $output out';
  }

  @override
  String ahFiles(int files, int aiFiles) {
    return '$files files read ($aiFiles by the AI)';
  }

  @override
  String ahLastCall(String when) {
    return 'Last call $when';
  }

  @override
  String ahLastOk(String when) {
    return 'Last answered $when';
  }

  @override
  String get ahBlockingNoKey =>
      'GEMINI_API_KEY is not set on the server. Add it to the Supabase secrets.';

  @override
  String get ahBlockingAuth =>
      'The API key was refused (invalid, deleted or from another project). Check the key in Google AI Studio.';

  @override
  String get ahBlockingQuota =>
      'The AI\'s prepaid credits or request limit are used up. Check the balance and billing in Google AI Studio (ai.studio/projects).';

  @override
  String get ahKindNoKey => 'No key';

  @override
  String get ahKindAuth => 'Key refused';

  @override
  String get ahKindQuota => 'Limit reached';

  @override
  String get ahKindOverload => 'Busy or failing';

  @override
  String get ahKindBadRequest => 'Request refused';

  @override
  String get ahKindNetwork => 'Unreachable';

  @override
  String get ahKindParse => 'Malformed answer';

  @override
  String get ahKindOther => 'Other';

  @override
  String get ahRecentErrors => 'Recent errors';

  @override
  String get ahNoErrors => 'No errors in this period';

  @override
  String get ahPing => 'Connection test';

  @override
  String ahPingOk(int ms, String model) {
    return 'Connected ($ms ms, $model)';
  }

  @override
  String ahPingFailed(String kind) {
    return 'Not connected: $kind';
  }

  @override
  String get ahHowJudged => 'How it is judged';

  @override
  String get ahHowJudgedBody =>
      'The overall verdict is the worst of the four measures (a measure with no data does not count). If the last call failed for a missing or refused key, or the request limit, it is \"not working\" whatever the others say.';

  @override
  String get ahRefresh => 'Refresh';

  @override
  String get errorAiCredits =>
      'The AI could not read this: its prepaid credits or request limit are used up. Check the balance and billing in Google AI Studio. Excel, CSV and PDFs with text can still be read without the AI.';

  @override
  String get errorAiKey =>
      'The AI key could not be used, so the AI could not read this. Run the connection test in Management → AI status.';

  @override
  String get ibStateDraft => 'Draft';

  @override
  String get ibStateExpected => 'Expected';

  @override
  String get ibStatePartial => 'Partly received';

  @override
  String get ibStateReceived => 'Received';

  @override
  String get ibStateOver => 'Over-received';

  @override
  String get ibStateClosed => 'Closed short';

  @override
  String get ibStateCancelled => 'Cancelled';

  @override
  String get ibStateOnHold => 'On hold';

  @override
  String get ibDocPurchaseConfirmation => 'Order confirmation';

  @override
  String get ibDocDeliverySchedule => 'Delivery schedule';

  @override
  String get ibDocDeliveryNote => 'Delivery note';

  @override
  String get ibDocInvoice => 'Invoice';

  @override
  String get ibDocOther => 'Other';

  @override
  String get ibDocType => 'Document type';

  @override
  String get ibExpectedArrival => 'Expected arrival';

  @override
  String get ibScheduledInspection => 'Planned inspection';

  @override
  String get ibUndated => 'Not set';

  @override
  String get ibSetDate => 'Pick a date';

  @override
  String get ibClearDate => 'Set to not set';

  @override
  String get ibChange => 'Change';

  @override
  String get ibInvoiceNote =>
      'An invoice\'s quantities are not goods received. They are registered as expected; what actually arrives is confirmed at receiving.';

  @override
  String get ibDatesSection => 'Document and dates';

  @override
  String get ibDatesHint =>
      'Leave it as not set if the supplier gave no date; it is never filled with today or tomorrow.';

  @override
  String ibUseDocDate(String date) {
    return 'Use the document date ($date) as expected arrival';
  }

  @override
  String get ibDuplicateTitle => 'This document is already registered';

  @override
  String get ibDuplicateSameFile => 'Same file';

  @override
  String get ibDuplicateSameNumber => 'Same document number';

  @override
  String get ibOpenExisting => 'Open existing';

  @override
  String get ibUpdateExisting => 'Update the existing plan with this document';

  @override
  String get ibRegisterSeparately => 'Register as a separate document';

  @override
  String get ibUpdatedExisting => 'The existing plan was updated';

  @override
  String ibMatchPercent(int pct) {
    return 'Match $pct%';
  }

  @override
  String get ibMatchNeedsCheck => 'Check';

  @override
  String get ibCandidates => 'Candidates';

  @override
  String get ibUseCandidate => 'Use this product';

  @override
  String get ibNewProductCandidate => 'New product candidate — nothing matches';

  @override
  String get ibDetailTitle => 'Expected receipt';

  @override
  String get ibPlanned => 'Expected';

  @override
  String get ibReceivedQty => 'Received';

  @override
  String get ibRemaining => 'Left';

  @override
  String ibOverQty(int n) {
    return 'Over $n';
  }

  @override
  String ibPlanTotals(int planned, int received, int remaining) {
    return 'Expected $planned · received $received · left $remaining';
  }

  @override
  String ibExpectedOn(String date) {
    return 'Expected $date';
  }

  @override
  String get ibReceiveAction => 'Receive';

  @override
  String get ibLinesSection => 'Expected and received per product';

  @override
  String get ibReceiptsSection => 'Receipts (split deliveries)';

  @override
  String ibReceiptSeq(int n) {
    return 'Delivery $n';
  }

  @override
  String get ibNoReceipts => 'Nothing has arrived yet';

  @override
  String get ibArrivedOn => 'Actual arrival';

  @override
  String get ibInspectionPending => 'Awaiting inspection';

  @override
  String get ibInspectionDone => 'Inspected';

  @override
  String ibInspectionScheduled(String date) {
    return 'Inspection planned $date';
  }

  @override
  String ibInspectionStarted(String date) {
    return 'Started $date';
  }

  @override
  String ibInspectionCompleted(String date) {
    return 'Completed $date';
  }

  @override
  String ibInspectionPassFail(int pass, int fail) {
    return 'Passed $pass · failed $fail';
  }

  @override
  String ibInspectionProposed(String date) {
    return 'Inspection planned for $date.';
  }

  @override
  String get ibMoveInspection => 'Move the inspection date';

  @override
  String get ibDocumentsSection => 'Files';

  @override
  String get ibNoDocuments => 'No files';

  @override
  String get ibHistorySection => 'History';

  @override
  String get ibDatesSaved => 'Saved';

  @override
  String get ibHold => 'Put on hold';

  @override
  String get ibUnhold => 'Release hold';

  @override
  String ibEvCreated(String date) {
    return 'Created (expected $date)';
  }

  @override
  String ibEvExpectedChanged(String from, String to) {
    return 'Expected arrival: $from → $to';
  }

  @override
  String ibEvInspectionDateChanged(String from, String to) {
    return 'Planned inspection: $from → $to';
  }

  @override
  String ibEvStateChanged(String from, String to) {
    return 'State: $from → $to';
  }

  @override
  String get ibEvReceived => 'Delivery received';

  @override
  String ibEvArrivalSet(String from, String to) {
    return 'Actual arrival: $from → $to';
  }

  @override
  String ibEvOverReceipt(String choice) {
    return 'Over-receipt taken ($choice)';
  }

  @override
  String get ibEvCancelled => 'Receipt cancelled';

  @override
  String ibEvItemRecorded(String jan, String qty) {
    return 'Received $jan ×$qty';
  }

  @override
  String get ibEvInspectionOpened => 'Queued for inspection';

  @override
  String get ibEvInspectionConfirmed => 'Inspection completed';

  @override
  String get ibOverTitle => 'More than expected';

  @override
  String ibOverLine(int planned, int received, int arriving, int over) {
    return 'Expected $planned · received $received · now $arriving · over $over';
  }

  @override
  String get ibOverAccept => 'Accept all';

  @override
  String get ibOverCap => 'Only what was expected';

  @override
  String get ibOverHold => 'Excess on hold';

  @override
  String get ibOverAcceptNoPermission =>
      'Accepting everything needs approval rights. Take the excess on hold and someone with the right can decide later.';

  @override
  String ibCandidatesApplied(int n) {
    return '$n quantities from the delivery note were put in as candidates. Check what arrived before confirming.';
  }

  @override
  String get ibTodayTitle => 'Today\'s inbound';

  @override
  String get ibTodayDue => 'Due today';

  @override
  String get ibTodayOverdue => 'Overdue';

  @override
  String get ibTodayUndated => 'Not dated';

  @override
  String get ibTodayAwaitingInspection => 'Awaiting inspection';

  @override
  String get ibTodayPutaway => 'Waiting for put-away';

  @override
  String get ibTodayEmpty => 'Nothing is due in the next week';

  @override
  String get ibProductHistory => 'Suppliers, receipts and inspections';

  @override
  String get ibSupplierNames => 'What suppliers call it';

  @override
  String get ibAliases => 'Names learned for matching';

  @override
  String get ibOpenPlans => 'Still expected';

  @override
  String get ibNoHistory => 'Nothing has come in for this product yet';

  @override
  String ibLastSeen(String date) {
    return 'Last $date';
  }

  @override
  String get featSupplierProductNames => 'Supplier product names';

  @override
  String get featSupplierProductNamesDesc =>
      'What each supplier calls our products, and which product each name points to';

  @override
  String get spnSearchHint =>
      'Search by supplier name, code, JAN or our product';

  @override
  String get spnEmpty => 'No supplier names yet';

  @override
  String get spnEmptyBody =>
      'They are added here on their own when a line of a supplier file is tied to one of our products.';

  @override
  String get rpEnglishName => 'English standard name';

  @override
  String get rpSuggestEnglish => 'Suggest English names with AI';

  @override
  String get rpSuggestEnglishHint =>
      'Proposals are not saved on their own: check and correct them before registering. The supplier\'s name is never included.';

  @override
  String rpEnglishSuggested(int n) {
    return '$n English names proposed';
  }

  @override
  String get akTitle => 'Gemini API keys';

  @override
  String get akIntro =>
      'The keys the AI is called with. A registered key is stored encrypted and only its last four characters are shown. Choosing a key switches to it within a minute.';

  @override
  String get akAdd => 'Add a key';

  @override
  String get akEdit => 'Edit key';

  @override
  String get akServerKey => 'Server key (GEMINI_API_KEY)';

  @override
  String get akServerKeyHint =>
      'Used when no key is chosen here: the key set in Supabase';

  @override
  String get akInUse => 'In use';

  @override
  String get akTierFree => 'Free tier';

  @override
  String get akTierPaid => 'Paid';

  @override
  String get akTierUnknown => 'Not set';

  @override
  String get akDefaultModel => 'Model: default';

  @override
  String akCalls24h(int n, int failed) {
    return '$n calls in 24 h ($failed failed)';
  }

  @override
  String get akNotUsedYet => 'Not used yet';

  @override
  String get akLastOk => 'Last call: OK';

  @override
  String akLastFailed(String kind) {
    return 'Last call: $kind';
  }

  @override
  String get akSwitched => 'Switched. It takes effect within a minute.';

  @override
  String get akTesting => 'Testing the connection…';

  @override
  String akRetireQ(String label) {
    return 'Delete \"$label\"?';
  }

  @override
  String get akRetireBody =>
      'The key is erased from storage and cannot be recovered.';

  @override
  String get akRetireActiveBody =>
      'This key is in use. Deleting it goes back to the server key. The key is erased from storage and cannot be recovered.';

  @override
  String get akRetired => 'Key deleted';

  @override
  String get akAdded => 'Key added';

  @override
  String get akLabel => 'Name';

  @override
  String get akLabelHint => 'e.g. Free key, Production';

  @override
  String get akKey => 'API key';

  @override
  String get akKeyHelp =>
      'Paste a key made with \"Get API key\" in Google AI Studio (ai.studio). It is not shown again after saving.';

  @override
  String get akNewKey => 'New API key (only to replace it)';

  @override
  String akNewKeyHelp(String hint) {
    return 'Leave empty to keep the current key ($hint)';
  }

  @override
  String get akModel => 'Model (optional)';

  @override
  String get akModelHint => 'Empty for the server\'s default model';

  @override
  String get akActivateNow => 'Use this key right away';

  @override
  String get akNeedLabelKey => 'Enter a name and the API key';

  @override
  String get akFreeTierNote =>
      'A free-tier key has per-minute and per-day limits and stops until the limit resets. What is sent may be used to improve Google\'s services. A paid key whose prepaid credits are used up stops until they are topped up.';

  @override
  String get featMasterStockImport => 'Products and stock from a file';

  @override
  String get featMasterStockImportDesc =>
      'One file into ① the product master and ② the stock in the product library. Stops on any problem, to check by hand or in Excel';

  @override
  String get pmMasterStock => 'Products and stock from a file (2 steps)';

  @override
  String get pmMasterStockDesc =>
      '① product master (supplier names, English names…) → ② stock. Stops on any problem and offers other ways';

  @override
  String get miTitle => 'Products and stock from a file';

  @override
  String get miIntro =>
      'Choose a list of the goods and quantities going into the warehouse (Excel, CSV, PDF or a photo): ① the products go into the product master with the supplier\'s and English names, then ② the quantities are added to the stock in the product library by JAN. If the reading has any problem, nothing is registered and other ways are offered.';

  @override
  String get miStepFile => 'File';

  @override
  String get miStepMaster => '① Product master';

  @override
  String get miStepStock => '② Stock';

  @override
  String get miPick => 'Choose a file';

  @override
  String get miReading => 'Reading…';

  @override
  String get miRegistering => 'Registering in the product master…';

  @override
  String get miApplying => 'Adding to the stock…';

  @override
  String get miStoppedTitle => 'Stopped: the file has problems';

  @override
  String get miStoppedBody =>
      'Nothing has been registered in the product master or the stock. Carry on in one of these ways.';

  @override
  String miProblemsCount(int n) {
    return '$n problems stopped it';
  }

  @override
  String miLine(int n) {
    return 'Line $n';
  }

  @override
  String get miFile => 'The whole file';

  @override
  String get miPbJanMissing => 'No JAN';

  @override
  String miPbJanInvalid(String value) {
    return 'The JAN is not valid ($value)';
  }

  @override
  String miPbJanDuplicate(String value) {
    return 'The same JAN appears twice ($value)';
  }

  @override
  String get miPbNameMissing => 'No product name';

  @override
  String miPbQtyInvalid(String value) {
    return 'The quantity is not a whole number ($value)';
  }

  @override
  String get miPbQtyMissing => 'No quantity (0 is added to the stock)';

  @override
  String get miPbAiDisagree => 'The AI read this line two different ways';

  @override
  String get miPbTotals => 'The document\'s total does not match its lines';

  @override
  String get miPbUnverified =>
      'Some lines were read two different ways by the AI';

  @override
  String get miPbNoLines => 'No product lines were found';

  @override
  String get miPbNameEnMissing => 'No English name';

  @override
  String miPbReadFailed(String message) {
    return 'The file could not be read: $message';
  }

  @override
  String get miWayManual => 'Check and correct by hand';

  @override
  String get miWayManualDesc =>
      'Go through the reading line by line on screen and correct it. Lines can be added or removed.';

  @override
  String get miWayExcel => 'Turn the reading into Excel and check it';

  @override
  String get miWayExcelDesc =>
      'The reading becomes an Excel sheet, with the cells to check in yellow. Correct and save it in Excel, then choose it with \"Choose the checked Excel\". The original file and the sheet are kept with this import and can be downloaded later.';

  @override
  String get miWayTemplate => 'Download an Excel sheet to fill in';

  @override
  String get miWayTemplateDesc =>
      'When nothing could be read, fill in an empty sheet by hand and choose it with \"Choose the checked Excel\".';

  @override
  String get miPickCorrected => 'Choose the checked Excel';

  @override
  String get miRetryRead => 'Read again';

  @override
  String get miCancel => 'Cancel this import';

  @override
  String get miExcelSaved =>
      'The Excel sheet is saved. Once checked and corrected, choose it with \"Choose the checked Excel\".';

  @override
  String get miNotOurSheet => 'This sheet has no \"JANコード\" column';

  @override
  String get miDownloadOriginal => 'Original file';

  @override
  String get miDownloadConverted => 'Converted Excel';

  @override
  String get miDownloadCorrected => 'Checked Excel';

  @override
  String get miDownloaded => 'Downloaded';

  @override
  String get miUploadFailed =>
      'The file could not be kept (registration carries on)';

  @override
  String get miManualTitle => 'Line by line';

  @override
  String get miManualHint =>
      'Correct the highlighted fields. A JAN and a name are required. The quantity is what is added to the stock.';

  @override
  String get miSuggestEn => 'Suggest English names';

  @override
  String get miAddLine => 'Add a line';

  @override
  String get miDeleteLine => 'Remove this line';

  @override
  String get miRegisterChecked => 'Register these in the product master';

  @override
  String get miBack => 'Back';

  @override
  String get miFinish => 'Done';

  @override
  String get miFieldJan => 'JAN';

  @override
  String get miFieldSupplierName => 'Supplier\'s product name';

  @override
  String get miFieldName => 'Our product name (blank: the supplier\'s)';

  @override
  String miFieldNameKnown(String name) {
    return 'Our product name (now: $name)';
  }

  @override
  String get miFieldNameEn => 'English name';

  @override
  String get miFieldMaker => 'Maker';

  @override
  String get miFieldCode => 'Item code';

  @override
  String get miFieldQty => 'Quantity';

  @override
  String get miFieldUnit => 'Unit';

  @override
  String miMasterDone(int created, int updated, int mapped) {
    return 'Registered in the product master ($created new, $updated updated, $mapped supplier names)';
  }

  @override
  String miMasterSummary(int created, int updated) {
    return 'Product master: $created new, $updated updated';
  }

  @override
  String get miStockTitle => '② Into the stock of the product library';

  @override
  String get miStockIntro =>
      'Each product is found by JAN and its quantity added to the stock there now. If the stock now is wrong, correct it first. The stock found, the corrected figure, what was added and the total are all kept.';

  @override
  String get miWarehouse => 'Warehouse';

  @override
  String get miChooseWarehouse => 'Choose the warehouse for the stock';

  @override
  String get miNeedAdjust =>
      'Adding to the stock needs the stock adjustment permission';

  @override
  String get miOnHandNow => 'Stock now';

  @override
  String get miOnHandFix => 'Correct the stock now';

  @override
  String get miAddQty => 'Add';

  @override
  String get miTotal => 'Total';

  @override
  String miSupplierCalls(String name) {
    return 'Supplier: $name';
  }

  @override
  String miApplyStock(int n) {
    return 'Add $n lines to the stock';
  }

  @override
  String get miLater => 'Later';

  @override
  String miStockDone(int lines, int added) {
    return 'Added to the stock ($lines lines, $added in all)';
  }

  @override
  String miResultLine(String before, String added, String after) {
    return 'Was $before + $added added = $after';
  }

  @override
  String miResultLineFixed(
      String before, String set, String added, String after) {
    return 'Was $before → corrected to $set + $added added = $after';
  }

  @override
  String get miNew => 'New';

  @override
  String get miUpdated => 'Updated';

  @override
  String get miHistory => 'Imports';

  @override
  String get miHistoryEmpty => 'No imports yet';

  @override
  String get miStatusReading => 'Reading';

  @override
  String get miStatusStopped => 'Stopped (nothing registered)';

  @override
  String get miStatusMasterDone => 'In the master; stock not yet added';

  @override
  String get miStatusStockDone => 'Stock added';

  @override
  String get miStatusCancelled => 'Cancelled';

  @override
  String get miOpenStock => 'Add to the stock';

  @override
  String get miOpenResult => 'See the result';

  @override
  String miLinesCount(int n) {
    return '$n lines';
  }

  @override
  String get miSheetName => 'Products';

  @override
  String get miSetOnHand => 'Change the stock';

  @override
  String miSetOnHandTitle(String name) {
    return 'Stock of $name';
  }

  @override
  String get miSetOnHandHint =>
      'Enter the count there is now. The difference is booked as a stock adjustment (correction).';

  @override
  String miSetOnHandWas(int n) {
    return 'Was $n';
  }

  @override
  String get miSetOnHandNote => 'Note (optional)';

  @override
  String miSetOnHandDone(int before, int after) {
    return 'Stock changed from $before to $after';
  }

  @override
  String get featOutboundProposal => 'Shipment proposal';

  @override
  String get featOutboundProposalDesc =>
      'Work out a shipment from the stock by percentage or quantity, and send the destination and list as Excel';

  @override
  String get featShipDestinations => 'Destination cards';

  @override
  String get featShipDestinationsDesc =>
      'Keep each consignee\'s company, address, contact and phones — all an export needs — as a card';

  @override
  String get obIntro =>
      'Choose what to ship from the product library, small lots included. Tick products (Shift for a range), give them quantities in bulk (a % of what is free, a % of stock, the same number each, or everything free) or by hand, and add them to the outbound list. Registered, it becomes a planned outbound: stock is kept, and it goes on the outbound calendar, to packing and the gross weight.';

  @override
  String get obDestination => 'Ship to';

  @override
  String get obChooseDestination => 'Choose a saved destination';

  @override
  String get obDestNew => 'New destination';

  @override
  String get obDestEdit => 'Edit destination';

  @override
  String get obDestName => 'Company name (required)';

  @override
  String get obDestDepartment => 'Department';

  @override
  String get obDestContact => 'Contact';

  @override
  String get obDestPostal => 'Postal code';

  @override
  String get obDestCountry => 'Country (JP, US…)';

  @override
  String get obDestAddress1 => 'Address';

  @override
  String get obDestAddress2 => 'Building, room…';

  @override
  String get obDestPhone => 'Phone';

  @override
  String get obDestEmail => 'Email';

  @override
  String get obDestNote => 'Note';

  @override
  String obDestAttn(String name) {
    return 'Attn. $name';
  }

  @override
  String obDestUsed(int n) {
    return 'Used $n times';
  }

  @override
  String get obDestEmpty => 'No destinations saved yet';

  @override
  String obDestRetireQ(String name) {
    return 'Remove \"$name\" from the destinations?';
  }

  @override
  String get obDestRetireBody =>
      'Shipments already made keep the address they had.';

  @override
  String get obNeedName => 'Enter the company name';

  @override
  String get obShipDate => 'Planned day: not set (tap to set)';

  @override
  String obShipDateIs(String date) {
    return 'Planned day: $date';
  }

  @override
  String get obHowMuch => 'Quantities for the products chosen';

  @override
  String get obModePercent => 'By percentage';

  @override
  String get obModeDirect => 'By quantity';

  @override
  String get obPercent => 'Share';

  @override
  String get obBaseOnHand => 'Of all stock';

  @override
  String get obBaseFree => 'Of what is free';

  @override
  String get obRoundDown => 'Round down';

  @override
  String get obRoundNearest => 'Round';

  @override
  String get obRoundUp => 'Round up';

  @override
  String get obPropose => 'Propose';

  @override
  String obProposed(int n, int units) {
    return 'Proposed $n products, $units in all. Each can be changed.';
  }

  @override
  String get obPercentInvalid => 'Enter a share from 0 to 100';

  @override
  String get obDirectHint =>
      'Type how many of each product go. Unticked products stay.';

  @override
  String get obCapNote =>
      'More than is free can be registered: it shows as short, and is not shipped automatically until all is there.';

  @override
  String get obSearch => 'Filter by name, JAN, maker';

  @override
  String get obNoStock => 'No stock in this warehouse';

  @override
  String obStockLine(int onHand, int reserved, int inOpen, int free) {
    return 'Stock $onHand · reserved $reserved · on shipments $inOpen · free $free';
  }

  @override
  String get obQty => 'Qty';

  @override
  String obOverShort(int n) {
    return 'Max $n';
  }

  @override
  String obOverFree(String name, int free) {
    return '“$name” is over what is free ($free)';
  }

  @override
  String obSummary(int n, int units) {
    return '$n products, $units in all';
  }

  @override
  String get obDraftExcel => 'Draft as Excel';

  @override
  String obCreate(int n) {
    return 'Register as a planned shipment ($n)';
  }

  @override
  String get obNothing => 'Nothing to ship';

  @override
  String get obNeedDestination => 'Choose a destination or add one';

  @override
  String obCreated(String number, int lines, int units) {
    return 'Shipment $number made ($lines products, $units in all)';
  }

  @override
  String get obSheetExcel => 'Destination and list as Excel';

  @override
  String get obOpenShipment => 'Open the shipment';

  @override
  String get obAnother => 'Make another';

  @override
  String get obExcelSaved => 'The Excel file is saved, ready to send.';

  @override
  String get obStockExcel => 'All stock as Excel';

  @override
  String obStockSaved(int n) {
    return 'The stock list ($n rows) is saved as Excel';
  }

  @override
  String get featPurchaseRequest => 'Purchase requests';

  @override
  String get featPurchaseRequestDesc =>
      'Wishes from customers downstream and plans, as lists; the summary by product shows what is short against the stock and keep';

  @override
  String get prIntro =>
      'Records shipments that do not pass through your stock — drop shipments from a supplier, shipping done for others. Read a shipping list, or add rows one by one. Products need not be in the library; no stock moves.';

  @override
  String get prNew => 'New list';

  @override
  String get prEmpty => 'No lists saved yet';

  @override
  String prRemoveQ(String number) {
    return 'Remove $number?';
  }

  @override
  String get prSupplier => 'Supplier (optional)';

  @override
  String get prSupplierNone => 'None';

  @override
  String get prStockOf => 'Stock of';

  @override
  String get prAllWarehouses => 'All warehouses';

  @override
  String get prTitleField => 'Subject';

  @override
  String get prReplyBy => 'Reply by';

  @override
  String prReplyByIs(String date) {
    return 'Reply by $date';
  }

  @override
  String get prBulkTitle => 'Set in bulk';

  @override
  String get prModePercent => '% of stock';

  @override
  String get prModeFixed => 'Same number';

  @override
  String get prModeMax => 'Up to max stock';

  @override
  String get prModePercentHint =>
      'A share of the stock there now (0 for a product with none).';

  @override
  String get prModeFixedHint => 'The same number for every product chosen.';

  @override
  String get prModeMaxHint =>
      'The warehouse\'s maximum stock (or reorder point) less what is there.';

  @override
  String get prBulkQty => 'Quantity';

  @override
  String get prBulkInvalid => 'Enter the bulk number';

  @override
  String prBulkApplied(int n) {
    return 'Quantities set on $n products';
  }

  @override
  String prApplySelected(int n) {
    return 'Apply to $n chosen';
  }

  @override
  String prApplyVisible(int n) {
    return 'Apply to $n shown';
  }

  @override
  String get prOnlyInList => 'Only those in the list';

  @override
  String get prOnlySupplier => 'Only this supplier\'s';

  @override
  String get prRangeMode => 'Range';

  @override
  String get prRangeHint =>
      'Range: tap the first and the last product to choose everything between.';

  @override
  String get prShiftHint =>
      'Hold Shift to choose everything between this and the last one chosen.';

  @override
  String get prSelectVisible => 'Choose all shown';

  @override
  String prSelectedCount(int n) {
    return '$n chosen';
  }

  @override
  String get prInclude => 'Add to the list';

  @override
  String get prExclude => 'Take out of the list';

  @override
  String get prClearSelection => 'Clear';

  @override
  String get prAddManual => 'Add a product by hand';

  @override
  String get prAddManualOk => 'Add';

  @override
  String get prManualName => 'Typed in';

  @override
  String get prManualNeed => 'Enter a name and a quantity of 1 or more';

  @override
  String get prManualTag => 'by hand';

  @override
  String get prNoRows => 'Nothing to show';

  @override
  String prOnHand(int n) {
    return 'Stock $n';
  }

  @override
  String prReorder(int n) {
    return 'Reorder at $n';
  }

  @override
  String prMax(int n) {
    return 'Max $n';
  }

  @override
  String prTheirs(String text) {
    return 'Theirs: $text';
  }

  @override
  String get prQty => 'Qty';

  @override
  String get prWithStock => 'Our stock in the sheet';

  @override
  String get prExcel => 'Download as Excel';

  @override
  String get prSave => 'Save';

  @override
  String prSaved(String number, int lines, int units) {
    return '$number saved ($lines products, $units in all)';
  }

  @override
  String get prNothing => 'The list is empty';

  @override
  String get akReadingTitle => 'For reading (files, names…)';

  @override
  String get akSpecTitle => 'For looking up size and weight';

  @override
  String get akSpecIntro =>
      'The key 商品マスタ\'s \"look up size and weight\" uses. It searches Google, so a separate key keeps its quota and cost apart from reading.';

  @override
  String get akSpecSameAsReading => 'Use the reading key';

  @override
  String get akSpecSameAsReadingHint =>
      'With none chosen here, the key in use above looks things up';

  @override
  String akLookups24h(int n) {
    return '$n lookups in 24 hours';
  }

  @override
  String get akForLookup => 'for lookups';

  @override
  String get akPurpose => 'Used for';

  @override
  String get akPurposeReading => 'Reading';

  @override
  String get akPurposeLookup => 'Size and weight lookup';

  @override
  String get akActivateNowLookup => 'Use it for lookups at once';

  @override
  String get slButton => 'Look up size and weight';

  @override
  String get slTitle => 'Size and weight from the web';

  @override
  String get slSearching => 'Searching the web… (it can take tens of seconds)';

  @override
  String get slRetry => 'Try again';

  @override
  String get slNothingFound => 'Nothing reliable was found. Enter it by hand.';

  @override
  String slWeight(String value) {
    return 'Weight $value';
  }

  @override
  String get slWeightNone => 'No weight found';

  @override
  String slSize(String w, String d, String h) {
    return 'Size $w × $d × $h mm';
  }

  @override
  String get slSizeNone => 'No size found';

  @override
  String get slBasisProduct => 'The product itself';

  @override
  String get slBasisPackage => 'With its packaging';

  @override
  String get slBasisUnknown => 'Product or package: not said';

  @override
  String slConfidence(int n) {
    return 'Confidence $n%';
  }

  @override
  String get slCheckPlease => 'Check the page before keeping it';

  @override
  String get slSources => 'Sources';

  @override
  String get slNoSources => 'No pages came back';

  @override
  String slKey(String label) {
    return 'Key used: $label';
  }

  @override
  String slKeyFallback(String label) {
    return 'No lookup key is chosen, so the reading key ($label) was used';
  }

  @override
  String get slSave => 'Keep the ticked values';

  @override
  String get slSaved => 'Size and weight kept (source: web)';

  @override
  String get slSavedNote => 'Looked up by AI (to check)';

  @override
  String get obPriceTitle => 'Prices (on the slip)';

  @override
  String get obPriceBase => 'Base column';

  @override
  String get obPriceRate => 'Rate';

  @override
  String get obPricePercent => '%';

  @override
  String get obPriceFormula => 'Formula';

  @override
  String get obPriceValueInvalid => 'Enter the rate or percentage as a number';

  @override
  String obFormulaError(String err) {
    return 'The formula does not read: $err';
  }

  @override
  String obPriceApplied(int n) {
    return 'Set the price of $n products';
  }

  @override
  String obPriceAppliedSkipped(int set, int skipped) {
    return 'Set $set; $skipped have no base price and were left as they were';
  }

  @override
  String get obStepCent => 'To 0.01';

  @override
  String obStep(int n) {
    return 'To ¥$n';
  }

  @override
  String obPriceApplyShipping(int n) {
    return 'Set for the $n going out';
  }

  @override
  String obPriceApplyShown(int n) {
    return 'Set for all $n shown';
  }

  @override
  String get obPriceRateHint =>
      'Base × rate. E.g. cost × 1.3, or list price × 0.7';

  @override
  String get obPricePercentHint =>
      'Base ± %. E.g. +20 adds 20%, -10 takes 10% off';

  @override
  String get obPriceFormulaHint =>
      'Names: 原価 (cost), 定価 (list), 販売価格 (sell), 出荷単価 (ship), 基準 (the base column). Functions: ROUND / ROUNDUP / ROUNDDOWN(x, digits), CEILING / FLOOR(x, step), MIN / MAX / ABS. E.g. ROUNDUP(cost*1.3, -1), MAX(cost*1.2, list*0.6), base*(1+15%)';

  @override
  String get obSheetColumns => 'Prices on the slip:';

  @override
  String get obColCost => 'Cost';

  @override
  String get obColList => 'List price';

  @override
  String get obColSell => 'Selling price';

  @override
  String get obColShip => 'Unit price';

  @override
  String get obBaseShip => 'Current unit price (after a rate)';

  @override
  String get obBelowCost => 'Below cost';

  @override
  String obAmountTotal(String amount) {
    return 'Total ¥$amount';
  }

  @override
  String obPricesLine(String cost, String list, String sell) {
    return 'Cost $cost · List $list · Selling $sell';
  }

  @override
  String get plAllWarehouses => 'All warehouses';

  @override
  String plShowingWarehouse(String name) {
    return 'Showing: $name';
  }

  @override
  String plStockSummary(int items, int units, String unit) {
    return '$items in stock · $units $unit';
  }

  @override
  String get plWarehouseInactive => 'inactive';

  @override
  String get plSplitOn => 'Two warehouses side by side';

  @override
  String get plSplitOff => 'Back to one view';

  @override
  String get plStockAll => 'All';

  @override
  String get plStockIn => 'In stock';

  @override
  String get plStockOut => 'Out of stock';

  @override
  String plStockLine(int onHand, int reserved, int available) {
    return 'On hand $onHand · reserved $reserved · free $available';
  }

  @override
  String plStockShort(int onHand, int available) {
    return '$onHand on hand ($available free)';
  }

  @override
  String get plNoStock => 'No stock';

  @override
  String get plNoStockHere => 'None in this warehouse';

  @override
  String get plNoneInStock => 'Nothing in stock in this warehouse';

  @override
  String get plNoneOutOfStock => 'Nothing out of stock in this warehouse';

  @override
  String get copyAction => 'Copy';

  @override
  String copiedValue(String value) {
    return 'Copied \"$value\"';
  }

  @override
  String get whFieldCodeOptional => 'Warehouse code (blank: automatic)';

  @override
  String whCodeAuto(String code) {
    return 'Left blank, it will be $code. Type one only to choose your own';
  }

  @override
  String get supViewSuppliers => 'By supplier';

  @override
  String get supViewNames => 'All names';

  @override
  String get supSearchHint => 'Find a supplier by name, code or what you buy';

  @override
  String get supEmpty => 'No suppliers';

  @override
  String supCardStats(int products, int purchases, int units) {
    return '$products products · $purchases purchases · $units units';
  }

  @override
  String supLastAt(String date) {
    return 'Last bought $date';
  }

  @override
  String get supNoPurchases => 'No purchases recorded yet';

  @override
  String supTop(String names) {
    return 'Bought most: $names';
  }

  @override
  String supTabProducts(int n) {
    return 'Products ($n)';
  }

  @override
  String supTabHistory(int n) {
    return 'Purchases ($n)';
  }

  @override
  String supTotals(int purchases, String units) {
    return '$purchases purchases · $units units';
  }

  @override
  String get supNoProducts => 'No products from this supplier yet';

  @override
  String get supNoProductsBody =>
      'Read in an invoice or delivery note with this supplier, or order from them, and the products appear here.';

  @override
  String get supNextOrderHint =>
      'What was bought before is ticked with last time\'s quantity. Check it and press 「入荷希望リストを作る」 to make a request to this supplier (it downloads as Excel).';

  @override
  String get supQtyLast => 'Quantity: as last time';

  @override
  String get supQtyAverage => 'Quantity: average';

  @override
  String get supQtyNone => 'Quantity: blank';

  @override
  String get supSelectAll => 'Select all';

  @override
  String get supSelectDue => 'Only those due';

  @override
  String get supClear => 'Clear';

  @override
  String supStockIn(String warehouse) {
    return 'Stock: $warehouse';
  }

  @override
  String get supNeverBought => 'Not bought yet (name on file only)';

  @override
  String supBought(int times, String total) {
    return '$times times · $total in all';
  }

  @override
  String supLast(String qty, String date) {
    return 'Last $qty ($date)';
  }

  @override
  String supAverage(String qty) {
    return 'Average $qty';
  }

  @override
  String supEvery(int days, String date) {
    return 'About every $days days · next around $date';
  }

  @override
  String get supDue => 'Due';

  @override
  String supOnHand(String n) {
    return 'On hand $n';
  }

  @override
  String get supQty => 'Qty';

  @override
  String supChosen(int count, int units) {
    return '$count products · $units units';
  }

  @override
  String get supMakeRequest => 'Make a request';

  @override
  String get supNothingChosen => 'Choose products with a quantity';

  @override
  String supRequestTitle(String supplier, String date) {
    return '$supplier next order ($date)';
  }

  @override
  String supRequestMade(String number, int lines, int units) {
    return 'Made request $number ($lines products, $units units)';
  }

  @override
  String get supSourcePo => 'Order';

  @override
  String get supSourceDelivery => 'Delivery / invoice';

  @override
  String get supSourceImport => 'File import';

  @override
  String supEventLines(int lines, String units) {
    return '$lines products · $units units';
  }

  @override
  String get miPbAiQuota =>
      'The AI had no credits left, so it could not read the columns; that is why names are missing below. Switch to another key in 管理 → AI設定, or add credits in Google AI Studio, then choose the file again.';

  @override
  String get miPbAiAuth =>
      'The AI key was refused (invalid or not allowed). Check it in 管理 → AI設定.';

  @override
  String get miPbAiNoKey =>
      'No AI key is in use. Add one in 管理 → AI設定 and set it in use.';

  @override
  String get miPbAiDown =>
      'The AI could not be reached. Wait a little and choose the file again.';

  @override
  String get xlExport => 'Export to Excel';

  @override
  String xlExportShown(int n) {
    return 'The $n shown';
  }

  @override
  String get xlExportShownHint => 'Only what the search and filters show';

  @override
  String get xlExportAll => 'Everything';

  @override
  String get xlExportAllHint => 'All of it, whatever the search and filters';

  @override
  String xlSaved(int n) {
    return '$n rows saved as Excel';
  }

  @override
  String get featStockFileImport => 'Orders';

  @override
  String get featStockFileImportDesc =>
      'Take in a supplier\'s invoice or delivery note into stock and products, and follow each order to inspection, payment and its proof';

  @override
  String get sfIntro =>
      'Puts stock in from JAN codes and quantities. Excel and CSV are read by their JANコード and 数量 headings; PDFs (text or scanned) and photos are read by the AI, and what it read can be checked and corrected before anything goes in. Products themselves are registered through the price book.';

  @override
  String get sfWarehouse => 'Warehouse';

  @override
  String get sfModeAdd => 'Add to the stock';

  @override
  String get sfModeSet => 'Set the stock to this';

  @override
  String get sfModeAddHint =>
      'Adds each quantity to what the warehouse has, as for goods that arrived.';

  @override
  String get sfModeSetHint =>
      'Sets the stock to each quantity, as after a count. The difference is booked as a correction.';

  @override
  String get sfPick => 'Choose a file (Excel, CSV, PDF, picture)';

  @override
  String get sfTemplate => 'Blank sheet to fill in';

  @override
  String sfRead(String name, int n, int units) {
    return '$name: $n products, $units units in all';
  }

  @override
  String get sfNoHeader =>
      'No JANコード and 数量 columns were found. Put these headings in the top row (the blank sheet has them).';

  @override
  String sfProblems(int n) {
    return '$n rows could not be read (left out)';
  }

  @override
  String sfPbNoJan(int row, String value) {
    return 'Row $row: no JAN code ($value)';
  }

  @override
  String sfPbBadQty(int row, String value) {
    return 'Row $row: the quantity cannot be read ($value)';
  }

  @override
  String sfUnknown(int n) {
    return '$n JAN codes are not in the product library and are left out. Register them through the price book first';
  }

  @override
  String get sfOpenPriceBook => 'Read a file into the price book';

  @override
  String sfMerged(int n) {
    return '$n rows of this JAN added up';
  }

  @override
  String sfApply(int n) {
    return 'Put into stock ($n products)';
  }

  @override
  String get sfApplyShort => 'Put in';

  @override
  String sfConfirmQ(String warehouse) {
    return 'Put this into $warehouse\'s stock?';
  }

  @override
  String sfConfirmAdd(int n, int units) {
    return '$n products, $units units in all, are added to the stock.';
  }

  @override
  String sfConfirmSet(int n) {
    return 'The stock of $n products is set to the file\'s figures. The differences are booked as corrections.';
  }

  @override
  String sfDone(int id, int n, int change) {
    return 'Import #$id: $n products put in (change $change)';
  }

  @override
  String sfSkipped(int n) {
    return '$n JAN codes not in the product library were left out';
  }

  @override
  String get sfHistory => 'Import history';

  @override
  String get sfBadFile =>
      'This file cannot be read. Choose an Excel (.xlsx) or CSV file.';

  @override
  String get sfNoPermission =>
      'Putting stock in needs the stock adjustment permission.';

  @override
  String get miHistoryTitle => 'Import history (products and stock)';

  @override
  String miStockFileSummary(int n, int change) {
    return 'Stock file: $n products, change $change';
  }

  @override
  String get shFileStock => 'Stock from a file';

  @override
  String get shFileMaster => 'Products and stock from a file';

  @override
  String get shReceipt => 'Receiving';

  @override
  String get shAdjust => 'Correction or count';

  @override
  String get shShip => 'Shipping';

  @override
  String get shTransfer => 'Transfer';

  @override
  String get shOther => 'Other';

  @override
  String get sgFile => 'From files';

  @override
  String get sgReceipt => 'Receiving';

  @override
  String get sgAdjust => 'Corrections and counts';

  @override
  String get sgOther => 'Other (transfers etc.)';

  @override
  String shDays(int n) {
    return '$n days';
  }

  @override
  String get shProductTitle => 'Stock over time';

  @override
  String get shStock => 'Stock';

  @override
  String get shFromFile => 'Added from a file';

  @override
  String shNoChanges(int n) {
    return 'No stock changes in this period (stock now: $n)';
  }

  @override
  String shSummary(int start, int now) {
    return 'Start of period $start → now $now';
  }

  @override
  String shAfter(int n) {
    return '→ $n';
  }

  @override
  String get shAllWarehouses => 'All warehouses';

  @override
  String shUnits(String n) {
    return '$n units';
  }

  @override
  String get shLibraryChartTitle => 'Units added so far, by how they came in';

  @override
  String get shLibraryEmpty => 'No stock was added in this period';

  @override
  String shFilesTitle(int n) {
    return 'Files that changed stock ($n)';
  }

  @override
  String get shNoFiles => 'No stock came from files in this period';

  @override
  String shFileLine(int products, String units) {
    return '$products products, $units units';
  }

  @override
  String get plTabStock => 'Stock over time';

  @override
  String sfLineAdd(int before, int qty, int after) {
    return 'Now $before + $qty = $after';
  }

  @override
  String sfLineSet(int before, int qty, String diff) {
    return 'Now $before → $qty ($diff)';
  }

  @override
  String sfFileName(String name) {
    return 'In the file: $name';
  }

  @override
  String get sfSetWarning =>
      'This replaces the stock with the file\'s figures. To add goods that arrived, choose “Add to the stock”.';

  @override
  String sfConfirmTotals(int before, int after) {
    return 'Stock in all: $before → $after';
  }

  @override
  String sfInPriceBook(int n) {
    return '$n JAN codes are in the price book — register them in the product library under the price book\'s names to add their stock';
  }

  @override
  String sfRegisterFromBook(int n) {
    return 'Register under the price book names ($n)';
  }

  @override
  String sfRegistered(int n) {
    return '$n registered in the product library';
  }

  @override
  String get sfNeedManage =>
      'Registering needs the product management permission';

  @override
  String get sfAiReading =>
      'The AI is reading the file (a PDF can take 2 minutes or more)…';

  @override
  String sfAiRead(int n) {
    return 'Read by the AI. Check the JAN codes and quantities (tap a line to correct its quantity or leave it out). $n to check';
  }

  @override
  String get sfAiNothing =>
      'The AI could not read JAN codes and quantities either. Copy them into the blank sheet and choose that.';

  @override
  String get sfDoubtful =>
      'The AI was not sure of this line (its two readings differed, or the JAN check digit failed)';

  @override
  String get sfQty => 'Quantity';

  @override
  String get sfRemoveLine => 'Leave this line out';

  @override
  String get ivOpen => 'See what was read';

  @override
  String get ivWindow => 'Open in a new window';

  @override
  String ivTitle(int id) {
    return 'Import #$id';
  }

  @override
  String get ivOriginal => 'The original';

  @override
  String get ivRead => 'What was read, and what became of it';

  @override
  String get ivNoOriginal => 'This import has no original file kept';

  @override
  String get ivSave => 'Save the original';

  @override
  String get ivCannotShow =>
      'This kind of file cannot be shown here. Save the original to open it.';

  @override
  String ivFateIn(String name, String before, String after, String change) {
    return '→ $name: stock $before → $after ($change)';
  }

  @override
  String get ivFateMerged =>
      '→ Added up with the row above that has the same JAN';

  @override
  String get ivFateNoJan => '→ Not put in: no JAN code could be read';

  @override
  String get ivFateBadQty => '→ Not put in: no quantity could be read';

  @override
  String get ivFateNotInLibrary => '→ Not put in: not in the product library';

  @override
  String get ivFateRemoved => '→ Not put in: left out before the stock went in';

  @override
  String get ivByAi => 'Read by the AI';

  @override
  String get ivBySheet => 'Read from the sheet (Excel, CSV)';

  @override
  String get ivByOld =>
      'The reading of this import was not kept (only the lines put in are shown)';

  @override
  String ivRows(int n) {
    return '$n rows';
  }

  @override
  String ivIn(int n) {
    return 'Put in $n';
  }

  @override
  String ivOut(int n) {
    return 'Not put in $n';
  }

  @override
  String ivDoubts(int n) {
    return 'To check $n';
  }

  @override
  String ivAsRead(String jan, String name, String qty) {
    return 'In the file: JAN $jan · “$name” · quantity $qty';
  }

  @override
  String ivEdited(String file, String applied) {
    return 'Quantity corrected from the file\'s $file to $applied';
  }

  @override
  String sfNotInLibrary(int n) {
    return '$n products not in the product library';
  }

  @override
  String sfRegisterNew(int n) {
    return 'Register these in the product library too, and put their stock in ($n)';
  }

  @override
  String get sfRegisterNewHint =>
      'A JAN in the price book is registered under its name there; the others under the file\'s name, in the price book and the product library';

  @override
  String sfCannotRegister(int n) {
    return '$n lines have no product name and cannot be registered (left out)';
  }

  @override
  String sfConfirmRegister(int n) {
    return '$n of them are first registered as new products in the product library.';
  }

  @override
  String get sfTooLong =>
      'The AI could not finish reading in time (a PDF with many pages or items). Choose the PDF a few pages at a time, or copy it into the blank sheet.';

  @override
  String get sfReviewXlsx => 'Download the sheet to check';

  @override
  String get sfReviewHint =>
      'Check every row there; once corrected, choose that file again';

  @override
  String get sfReviewSaved => 'The sheet to check is saved';

  @override
  String sfCorrectedRows(int n) {
    return 'Rows corrected on the sheet: $n (kept beside the reading in the history)';
  }

  @override
  String sfGoingIn(int n) {
    return 'Going into stock ($n products)';
  }

  @override
  String get sfNewProduct => 'To be registered';

  @override
  String get sfImplausible =>
      'The quantity is too large (a JAN or an amount may have been read)';

  @override
  String sfLeftOut(int n) {
    return 'Not going in ($n)';
  }

  @override
  String get sfNoNameToRegister => 'No product name to register it under';

  @override
  String get sfNotRegistering => 'Not in the product library, so not put in';

  @override
  String sfNotItems(int n) {
    return '$n rows are not products (a branch, an address, a blank; ignored)';
  }

  @override
  String get sfCheckedTitle => 'I have checked what was read';

  @override
  String get sfCheckedHint =>
      'Make sure of the JAN codes and quantities in the list above (or the sheet to check) before putting them in';

  @override
  String get sfDuplicateQ => 'The same has already been put in';

  @override
  String get sfDuplicateAdd =>
      'Adding it again counts the stock twice. To put a corrected file in instead, first undo the earlier import from the history.';

  @override
  String get sfDuplicateSet =>
      'This sets the stock to the same figures again. Go on if that is what you mean.';

  @override
  String sfDuplicateLine(int id, String at, String file, String why) {
    return 'Import #$id ($at, $file): $why';
  }

  @override
  String get sfSameFile => 'the same file';

  @override
  String get sfSameLines => 'the same JANs and quantities';

  @override
  String get sfDuplicateGo => 'Put it in anyway';

  @override
  String get ivUndo => 'Undo this import';

  @override
  String ivUndoQ(int id) {
    return 'Undo import #$id?';
  }

  @override
  String get ivUndoBody =>
      'Each change this import made is booked back (as a correction). If stock has since gone out so that a product would go below zero, it cannot be undone.';

  @override
  String get ivUndone => 'Undone';

  @override
  String ivUndoDone(int id) {
    return 'Import #$id undone';
  }

  @override
  String ivCorrected(String aiJan, String jan, String aiQty, String qty) {
    return 'Corrected on the sheet: JAN $aiJan → $jan, quantity $aiQty → $qty';
  }

  @override
  String get miStatusAwaiting => 'Awaiting inspection';

  @override
  String miFiledOn(String date) {
    return 'Dated $date';
  }

  @override
  String get sfConfirmStage =>
      'These lines are kept as awaiting inspection. Only what is counted and checked in on the inspection screen goes into stock.';

  @override
  String sfStaged(int id, int lines, int qty) {
    return 'Import #$id: $lines products are awaiting inspection ($qty units). They go into stock once inspected.';
  }

  @override
  String get sfGoInspect => 'Go to inspection';

  @override
  String get sfAddInspection =>
      'Added stock is registered as not yet inspected; it goes into stock when someone checks it in on “Inspect imports”.';

  @override
  String get sfSetNoInspection =>
      '“Set the stock to this” is a count correction: it goes in at once, without inspection.';

  @override
  String sfApplyStage(int n) {
    return 'Register for inspection ($n products)';
  }

  @override
  String sfDocDate(String date, String how) {
    return 'Document date: $date ($how)';
  }

  @override
  String get sfDocDateChange => 'Change date';

  @override
  String get sfDateContent => 'printed in the file';

  @override
  String get sfDateUploaded => 'upload date';

  @override
  String get sfDateManual => 'entered by hand';

  @override
  String get calTitle => 'Import calendar';

  @override
  String get calToday => 'Today';

  @override
  String get calPrev => 'Previous month';

  @override
  String get calNext => 'Next month';

  @override
  String calYear(int y) {
    return '$y';
  }

  @override
  String calMonth(int m) {
    return 'Month $m';
  }

  @override
  String calKept(int years) {
    return 'Imports are kept for $years years from the document date and then deleted automatically (the stock movements stay).';
  }

  @override
  String calMonthList(int n) {
    return '$n imports this month';
  }

  @override
  String calDayList(String date, int n) {
    return '$n imports on $date';
  }

  @override
  String get calNone => 'No imports on this day';

  @override
  String calCount(int n) {
    return '$n';
  }

  @override
  String get calSun => 'Su';

  @override
  String get calMon => 'Mo';

  @override
  String get calTue => 'Tu';

  @override
  String get calWed => 'We';

  @override
  String get calThu => 'Th';

  @override
  String get calFri => 'Fr';

  @override
  String get calSat => 'Sa';

  @override
  String calIn(int lines, String change) {
    return '$lines products · $change units';
  }

  @override
  String get calPaid => 'Paid';

  @override
  String get calUnpaid => 'Unpaid';

  @override
  String get featStockInspection => 'Inspect imports';

  @override
  String get featStockInspectionDesc =>
      'Count stock read in from files and check it in to stock';

  @override
  String get siEmpty => 'No files are waiting for inspection';

  @override
  String get siIntro =>
      'Stock read in from files does not count until it is counted and checked in here.';

  @override
  String siFile(int id, String name) {
    return 'Import #$id · $name';
  }

  @override
  String siLeft(int left, int lines, int qty) {
    return '$left/$lines lines not inspected · $qty units';
  }

  @override
  String siBy(String name, String at) {
    return 'registered by $name at $at';
  }

  @override
  String siBadCount(String name) {
    return 'Enter the counted quantity for “$name”';
  }

  @override
  String get siConfirmQ => 'Check these in?';

  @override
  String siConfirmBody(int n, int units, String diff) {
    return '$n lines, $units units go into stock. Difference from the file: $diff.';
  }

  @override
  String get siConfirmGo => 'Check in';

  @override
  String siDone(int n, int left) {
    return '$n lines went into stock ($left still to inspect)';
  }

  @override
  String siTitle(int id) {
    return 'Inspect import #$id';
  }

  @override
  String siOpenLines(int open, int total) {
    return '$open of $total lines not inspected';
  }

  @override
  String get siAllDone => 'All lines are inspected';

  @override
  String get siScan => 'Scan a JAN (ticks its line)';

  @override
  String siScanMiss(String jan) {
    return '$jan is not among this file’s lines to inspect';
  }

  @override
  String get siAll => 'Select all';

  @override
  String siInspected(int qty, String who) {
    return 'Inspected: $qty ($who)';
  }

  @override
  String siFileSaid(int qty) {
    return 'file: $qty';
  }

  @override
  String get siNoPermission =>
      'Checking in needs the inspection-confirm or stock-adjust permission.';

  @override
  String siCheckIn(int n) {
    return 'Check in the $n selected lines';
  }

  @override
  String siDiff(String d) {
    return 'difference $d';
  }

  @override
  String get siCounted => 'Counted';

  @override
  String ivKeptUntil(String date, int years) {
    return 'Kept until $date ($years years)';
  }

  @override
  String get ivPaid => 'Supplier paid';

  @override
  String ivPaidAt(String at) {
    return 'Marked paid at $at';
  }

  @override
  String get ivNote => 'Notes';

  @override
  String get ivNoteSave => 'Save notes';

  @override
  String get ivSaved => 'Saved';

  @override
  String get ivAwaiting =>
      'Awaiting inspection: this import’s stock is not in stock until it is inspected.';

  @override
  String ivAwaitingCount(int n) {
    return 'Awaiting $n';
  }

  @override
  String ivFateAwaiting(String name, String qty) {
    return '→ $name: awaiting inspection (file: $qty)';
  }

  @override
  String get ivOpenTab => 'Open as a sheet in a new tab';

  @override
  String get ivDownloadXlsx => 'Download as Excel';

  @override
  String get ivTabBlocked =>
      'Could not open a new tab; saving the Excel file instead.';

  @override
  String get ivTabHint =>
      'Select and copy anything in this table. To open it in Excel, use “Download as Excel” in the app.';

  @override
  String get ivXlsxSaved => 'Saved the Excel file';

  @override
  String plPending(int n) {
    return 'not inspected +$n';
  }

  @override
  String plPendingSummary(int items, int units, int total, String unit) {
    return 'Not inspected: $items products, $units $unit ($total with stock)';
  }

  @override
  String get pdStock => 'Stock';

  @override
  String get pdStockTotal => 'All warehouses';

  @override
  String pdStockUnit(String base) {
    return 'Counted in the base unit ($base). Not-inspected units are not in stock until inspected.';
  }

  @override
  String pdUnitEquals(String unit, String base) {
    return '$unit (as the file writes it; stock is counted in the base unit, 1 $unit = 1 $base)';
  }

  @override
  String get slEstimated =>
      'Web search is not available with this key (free-tier limit), so this is the AI’s own estimate with no page behind it. Check it, then tick to keep it.';

  @override
  String get slQuota =>
      'The AI quota is used up. Web-search lookups need a key on a paid (billing-enabled) plan; choose one for lookups in AI settings.';

  @override
  String slUsedKey(String label) {
    return 'The lookup key was at its limit, so “$label” was used';
  }

  @override
  String get slSavedEstimate =>
      'Entered after checking the AI’s estimate (no web search)';

  @override
  String get bwTitle => 'Look up missing weights';

  @override
  String get bwIntro =>
      'The AI looks up products in use that have no weight, five at a time. Nothing is saved until you keep it. Web finds with high confidence come ticked; estimates and doubtful ones do not.';

  @override
  String bwCount(int n) {
    return 'No weight yet: $n';
  }

  @override
  String bwStart(int n) {
    return 'Look up $n';
  }

  @override
  String get bwStop => 'Stop';

  @override
  String bwProgress(int done, int total) {
    return '$done of $total looked up';
  }

  @override
  String get bwEstimates =>
      'Web search was not available (free-tier limit), so values marked “estimate” are the AI’s own estimates. Check them before ticking.';

  @override
  String get bwEstimate => 'Estimate';

  @override
  String get bwWaiting => 'Not looked up yet';

  @override
  String bwSave(int n) {
    return 'Keep the $n ticked';
  }

  @override
  String bwSaved(int n) {
    return 'Kept $n weights';
  }

  @override
  String get uomHon => 'pc';

  @override
  String qcFileWaiting(int n) {
    return 'Stock files waiting for inspection: $n';
  }

  @override
  String get qcFileWaitingHint =>
      'Stock registered from a file. It goes into stock once inspected.';

  @override
  String qcFileWaitingAll(int n) {
    return 'See all ($n)';
  }

  @override
  String get qcFileBadge => 'Stock file';

  @override
  String get lgOrderDate => 'Ordered';

  @override
  String get lgDeliveryDate => 'Arrived';

  @override
  String get lgSerial => 'No.';

  @override
  String get lgSupplier => 'Supplier';

  @override
  String get lgUnit => 'Unit';

  @override
  String get lgListPrice => 'List price (excl. tax)';

  @override
  String get lgUnitPrice => 'Unit price (excl. tax)';

  @override
  String get lgUnitPriceTax => 'Unit price (incl. tax)';

  @override
  String get lgAmount => 'Amount';

  @override
  String get lgOrderNumber => 'Order no.';

  @override
  String get ntFieldSerial => 'Line number';

  @override
  String get ntFieldSupplier => 'Supplier (per line)';

  @override
  String get ntFieldUnitPriceTax => 'Unit price (incl. tax)';

  @override
  String get ntFieldDeliveryDate => 'Arrival date';

  @override
  String get ntFieldOrderNumber => 'Order number';

  @override
  String get plStockHistoryAction => 'Stock over time';

  @override
  String get plStockHistoryPick =>
      'Choose a product to see its stock over time (name, JAN, code)';

  @override
  String plStockHistoryOf(String name) {
    return 'Stock over time: $name';
  }

  @override
  String get plStockHistoryAll => 'Back to all';

  @override
  String plStockHistoryPending(int n) {
    return '$n more are waiting for inspection. They join the stock, and this chart, once inspected.';
  }

  @override
  String get rcTitle => 'Check the reading';

  @override
  String get rcIntro =>
      'Set it beside the original and correct anything that differs. Yellow cells are where the AI was unsure, or where quantity × price does not make the amount. Rows can be left out or added. When all is right, press \"Correct — next\".';

  @override
  String get rcOriginal => 'Original';

  @override
  String get rcRead => 'Reading';

  @override
  String get rcRow => 'Row';

  @override
  String get rcRemove => 'Untick to leave this row out';

  @override
  String get rcRestore => 'Tick to take this row in';

  @override
  String get rcAdd => 'Add a row';

  @override
  String get rcAllColumns => 'All columns';

  @override
  String rcTotals(int rows, String qty, String amount) {
    return '$rows rows · quantity $qty · amount $amount';
  }

  @override
  String rcMismatch(int n) {
    return '$n rows where quantity × price is not the amount';
  }

  @override
  String get rcOk => 'Correct — next';

  @override
  String get rcNoFile => 'The original cannot be shown';

  @override
  String get rcCheckedMark => 'Checked against the original';

  @override
  String get sfTableNeeded =>
      'Check what the AI read against the original, in the table. Stock is worked out once that is done.';

  @override
  String get sfOpenTable => 'Check and correct in the table';

  @override
  String sfTableChecked(int n, int removed) {
    return 'Checked against the original ($n corrected, $removed left out)';
  }

  @override
  String get sfViewOriginal => 'View the original';

  @override
  String get rcKeyDoubt =>
      'Yellow: the AI was unsure, or quantity × price is not the amount';

  @override
  String get rcKeyChanged => 'Blue: corrected';

  @override
  String get miPbAiLimit =>
      'Today\'s AI limit is reached. Raise it in AI settings, or read the file again tomorrow.';

  @override
  String get ahKindLimit => 'Daily limit';

  @override
  String get aiLimitsTitle => 'Models and today\'s use';

  @override
  String get aiLimitsIntro =>
      'PDFs, scans and photos are read with the more accurate model; spreadsheet headings and the like with the cheaper one. This system sets no daily limit of its own: control spending with Google\'s billing and budget settings for the Gemini API.';

  @override
  String get aiDocumentModel => 'PDFs and pictures';

  @override
  String get aiDocumentModelHint =>
      'An accurate model is recommended, so a JAN in a 備考 column or under a name is found (a few yen a page).';

  @override
  String get aiLightModel => 'Sheet headings and the rest';

  @override
  String get aiLightModelHint =>
      'What headings mean, splitting names and 品番, weight lookups: a cheap model is enough.';

  @override
  String get aiDailyLimit => 'AI calls a day';

  @override
  String get aiDocumentLimit => 'Documents read a day';

  @override
  String aiUsedToday(int n) {
    return '$n today';
  }

  @override
  String get aiNoLimit => 'Empty: no limit';

  @override
  String get aiLimitsHint =>
      'Reading one PDF or picture counts as two calls (the reading and its check). Each web name lookup and category placing also counts.';

  @override
  String aiModelStrong(String m) {
    return '$m (accurate)';
  }

  @override
  String aiModelMiddle(String m) {
    return '$m (standard)';
  }

  @override
  String aiModelLight(String m) {
    return '$m (cheapest)';
  }

  @override
  String get rcReadOnlyTitle => 'Reading (table)';

  @override
  String get rcReadOnlyIntro =>
      'What was checked when it was taken in. Blue: corrected by a person; struck through: left out. A name, when there is one, follows the maker in brackets.';

  @override
  String get ivTable => 'View as a table';

  @override
  String get sfColProduct => 'Name';

  @override
  String get sfColBefore => 'Now';

  @override
  String get sfColChange => 'Change';

  @override
  String get sfColAfter => 'After';

  @override
  String get sfColNote => 'Notes';

  @override
  String get rcCatalog => 'Catalog';

  @override
  String rcCatalogPage(String page) {
    return 'p.$page';
  }

  @override
  String get rcCatalogMissing => 'Not in catalog';

  @override
  String rcCatalogMissingHint(String maker) {
    return 'The $maker catalog does not list this JAN: it may have been misread. Compare it with the original.';
  }

  @override
  String get rcCatalogNone =>
      'No catalog of this maker is registered, so not checked';

  @override
  String rcCatalogFoundHint(String catalog, String page, String line) {
    return '$catalog $page\n$line\nClick to open the catalog page';
  }

  @override
  String rcCatalogMissingCount(int n) {
    return 'JANs not in the catalog: $n';
  }

  @override
  String get rcCatalogCopied => 'Catalog URL copied';

  @override
  String get jcTitle => 'JAN catalogs';

  @override
  String get jcIntro =>
      'Reads JAN codes, part numbers and weights from makers\' web catalogs (mediapress iCata, or a meclib catalog library such as Kobe Ecole\'s) and checks the JANs in the table where an AI reading is checked. Products and the price book are not changed. Read again automatically on the 2nd of each month.';

  @override
  String get jcUrl => 'Catalog URL';

  @override
  String get jcUrlHint =>
      'An iCata viewer URL, or a meclib book URL (e.g. https://ecole-rg.meclib.jp/zebra2026/book/)';

  @override
  String get jcAdd => 'Read';

  @override
  String get jcSyncing => 'Reading the catalog (takes a minute or two)…';

  @override
  String get jcResync => 'Read again';

  @override
  String get jcDelete => 'Delete';

  @override
  String jcDeleteConfirm(String name) {
    return 'Delete “$name” and the JANs read from it?';
  }

  @override
  String jcCount(int n, int pages) {
    return '$n JANs · $pages pages';
  }

  @override
  String jcSynced(String date) {
    return 'Read $date';
  }

  @override
  String jcError(String error) {
    return 'The last read failed: $error';
  }

  @override
  String get jcEmpty => 'No catalog yet';

  @override
  String get jcBadUrl => 'Not a mediapress (iCata) or meclib catalog URL';

  @override
  String get jcUnreachable => 'Could not reach the catalog site';

  @override
  String get jcNoJan => 'No JAN found in this catalog';

  @override
  String jcDone(int n) {
    return '$n JANs read';
  }

  @override
  String get jcOpen => 'Open the catalog';

  @override
  String get jcPdfTitle => 'PDF catalogs';

  @override
  String get jcPdfIntro =>
      'Reads a PDF downloaded from a maker\'s site or a wholesaler\'s catalog library for its JANs, part numbers and weights. A scanned PDF (text as pictures) cannot be read.';

  @override
  String get jcPdfName => 'Catalog name (the file name if empty)';

  @override
  String get jcPdfMaker => 'Maker (optional)';

  @override
  String get jcPdfUrl => 'PDF URL (optional, for links to a page)';

  @override
  String get jcPdfPick => 'Choose a PDF and read it';

  @override
  String jcPdfProgress(int page, int pages, int entries, int weights) {
    return 'Page $page/$pages · $entries JANs · $weights weights';
  }

  @override
  String get jcPdfNeedsBrowser => 'Read a PDF catalog from a PC browser.';

  @override
  String get jcPdfBadge => 'PDF';

  @override
  String get jcPdfUnreadable =>
      'Could not read this PDF (it may be damaged or password-protected)';

  @override
  String jcDoneWeights(int n, int w) {
    return '$n JANs read ($w with a weight)';
  }

  @override
  String get rcWeight => 'Weight (one unit)';

  @override
  String get rcWeightCatalog => 'Catalog';

  @override
  String get rcWeightAi => 'AI';

  @override
  String get rcWeightProduct => 'Recorded';

  @override
  String get rcWeightEstimate => 'Estimate';

  @override
  String get rcWeightLooking => 'Looking…';

  @override
  String get rcWeightNone => 'Not found';

  @override
  String rcWeightCatalogHint(String text, String basis) {
    return 'In the catalog: $text\n$basis';
  }

  @override
  String rcWeightAiHint(String source) {
    return 'Found on the web by the AI (the catalog gives no weight)\n$source';
  }

  @override
  String get rcWeightProductHint =>
      'The product\'s recorded weight (entered or measured by a person)';

  @override
  String get rcWeightBasisProduct => 'Item';

  @override
  String get rcWeightBasisPackage => 'With packaging';

  @override
  String get rcWeightBasisPack => 'A pack';

  @override
  String get rcWeightAsk => 'Find missing weights with the AI';

  @override
  String get rcWeightLimit =>
      'The AI\'s daily limit was reached; the weight search stopped';

  @override
  String get productWeightSourceCatalog => 'Catalog';

  @override
  String get swBreakdown => 'Breakdown (quantity × one unit)';

  @override
  String swLineCalc(int qty, String unit, String total) {
    return '$qty × $unit = $total';
  }

  @override
  String jcSyncingPages(int page, int pages) {
    return 'Reading the catalog… page $page/$pages';
  }

  @override
  String get jcNoPdf =>
      'This catalog offers no page PDFs, so it cannot be read';

  @override
  String get jcTabCatalogs => 'Catalogs';

  @override
  String get jcTabReference => 'References';

  @override
  String get refIntro =>
      'Keeps the catalogs read and the sites and PDFs you add, by fiscal year (April to March). Each read saves a copy of what was there (only when it changed), to look back on. A table becomes a PDF with the browser\'s Print → Save as PDF.';

  @override
  String get refUrl => 'URL of a site or PDF';

  @override
  String get refTitleField => 'Name (the page title if empty)';

  @override
  String get refNote => 'Note (optional)';

  @override
  String get refAdd => 'Add and save';

  @override
  String get refSaved => 'Saved';

  @override
  String get refSavedAgain => 'Checked now (saved anew if it had changed)';

  @override
  String refDeleteConfirm(String name) {
    return 'Delete “$name” and every copy kept of it?';
  }

  @override
  String refYear(int year) {
    return 'FY$year';
  }

  @override
  String get refEmpty => 'Nothing kept in this year';

  @override
  String get refKindCatalog => 'Catalog';

  @override
  String get refKindSite => 'Site';

  @override
  String refCounts(String n, String w) {
    return '$n JANs ($w with a weight)';
  }

  @override
  String get refTable => 'View as a table';

  @override
  String get refExcel => 'Excel';

  @override
  String get refPdf => 'PDF';

  @override
  String get refPage => 'Saved page';

  @override
  String get refText => 'Text';

  @override
  String get refFile => 'File';

  @override
  String get refNoCopy => 'No copy yet';

  @override
  String refChecked(String date) {
    return 'Last checked $date';
  }

  @override
  String get refOpenNow => 'Open it now';

  @override
  String get refSaveAgain => 'Save it now';

  @override
  String get refOpenInBrowser => 'Open it in a PC browser';

  @override
  String get refBadUrl =>
      'This URL cannot be saved (public http/https pages only)';

  @override
  String get refTooLarge => 'Too large to save (up to 25 MB)';

  @override
  String get refUnreachable => 'Could not open that page';

  @override
  String get refUnreadable => 'Could not read the kept copy';

  @override
  String get refTabHint =>
      'Print → Save as PDF in the browser makes this table a PDF.';

  @override
  String get refColTitle => 'Name';

  @override
  String get refColMaker => 'Maker';

  @override
  String get refColEdition => 'Published';

  @override
  String get refColUrl => 'URL';

  @override
  String get refColTaken => 'Saved';

  @override
  String get refColYear => 'Fiscal year';

  @override
  String get pcJan => 'JAN';

  @override
  String get pcCode => 'Part no.';

  @override
  String get pcSpec => 'Size / weight';

  @override
  String get pcStock => 'Stock';

  @override
  String get pcFacts => 'Units';

  @override
  String get pcPrice => 'Price';

  @override
  String get pcReset => 'Reset column widths';

  @override
  String get sfJudgingHeadings =>
      'Asking the AI what the unknown column headings mean…';

  @override
  String get sfHeadingsTitle => 'Column headings judged';

  @override
  String sfHeadingMeaning(String header, String field, String source) {
    return '“$header” → $field ($source)';
  }

  @override
  String get sfHeadingUnused => 'not used for stock';

  @override
  String get sfHeadingsHint =>
      'Headings the app did not know were looked up among those learned for this company and the shared ones; the rest were judged by the AI from the heading and the values. If one is wrong, correct it in the reading check.';

  @override
  String get pcName => 'Name';

  @override
  String get plNameMissing => 'Not yet named';

  @override
  String get plNameMissingHint =>
      'The file gave no name, so the product was registered by its code only. “Find names with AI” looks up the name shops and the maker use.';

  @override
  String get plNameByAi => 'Name found on the web by the AI';

  @override
  String get plFindNames => 'Find names with AI';

  @override
  String get plFindNamesNone => 'Every product has a name';

  @override
  String get plFindNamesQ => 'Look the names up on the web?';

  @override
  String plFindNamesBody(int count) {
    return 'For the $count products named only by their code, the AI looks up by JAN and code the name the maker, catalogues and shops use. Names found go into the library and the price book (names a person entered are kept).';
  }

  @override
  String get plFindNamesRun => 'Look up';

  @override
  String plFindNamesProgress(int done, int total) {
    return 'Looked up $done of $total';
  }

  @override
  String plFindNamesDone(int found, int total) {
    return 'Named $found of $total products';
  }

  @override
  String get plFindNamesStopped =>
      'Stopped early (an AI limit, the key, or no web search). Check the AI settings.';

  @override
  String get plSelectDelete => 'Choose and remove';

  @override
  String get lcExcludeHint => 'Unticked products are left out';

  @override
  String sfNamesFinding(int count) {
    return 'Looking up the names of the $count new products on the web…';
  }

  @override
  String sfNamesFound(int found, int total) {
    return 'Named $found of the $total new products from the web';
  }

  @override
  String get sfNamesAfterCheck =>
      'Once the reading is checked, the names and catalogue pages are looked up (a name not found can stay blank).';

  @override
  String sfNamesLooking(int done, int total) {
    return 'Looking up names in the catalogues and on the web… $done of $total';
  }

  @override
  String sfInCatalog(String catalog, String page) {
    return '$catalog p.$page';
  }

  @override
  String get sfOnWeb => 'Found on the web';

  @override
  String calImportedAt(String at) {
    return 'Taken in $at';
  }

  @override
  String calDocumentDate(String date) {
    return 'Document date $date';
  }

  @override
  String get rcResult => 'Result';

  @override
  String get ivDetails => 'Import details (memo, undo)';

  @override
  String get pnmIntro =>
      'The name is what shops and the maker call it. The display name is built from the Japanese name by its format. Left blank, it is not yet named again.';

  @override
  String get pnmSearch => 'Search the web';

  @override
  String get pnmFound => 'The name found on the web is in; check it, then save';

  @override
  String get pnmNotFound => 'Not found on the web';

  @override
  String get pdMarketName => 'Name';

  @override
  String get pdDisplayNameHint =>
      'Display name (built from the name by its format)';

  @override
  String get pdPhotoFind => 'Find a picture on the web';

  @override
  String get pdPhotoFindAnother => 'Add a picture from the web';

  @override
  String get pdPhotoSearching => 'Looking for a picture on the web…';

  @override
  String get pdPhotoAdded =>
      'A picture from the web was added. If it is not the real thing, change it under Photos';

  @override
  String pdPhotoNone(String reason) {
    return 'No picture found ($reason). You can add one by hand under Photos';
  }

  @override
  String get pdReservedHint =>
      'Reserved: set aside for planned shipments and picking. Available = on hand − reserved';

  @override
  String plPhotosAdded(int count) {
    return 'Added $count pictures from the web (change any that are not the real thing under Photos)';
  }

  @override
  String get pmkStar => 'Star';

  @override
  String get pmkUnstar => 'Unstar';

  @override
  String get pmkWarn => 'Add a warning';

  @override
  String get pmkWarning => 'Warning';

  @override
  String get pmkNote => 'What to watch out for';

  @override
  String get pmkNoteHint => 'e.g. easily mistaken for another colour / fragile';

  @override
  String get pmkClearWarning => 'Remove the warning';

  @override
  String get pfStarred => 'Starred';

  @override
  String get pfWarned => 'With a warning';

  @override
  String siAllShown(int count) {
    return 'Choose all $count shown';
  }

  @override
  String get siColPhoto => 'Photo';

  @override
  String get siColAttrs => 'Colour, size…';

  @override
  String get siColMarks => 'Marks';

  @override
  String get siColFile => 'File';

  @override
  String get siFilterHint => 'Narrow down (name, JAN, code, maker)';

  @override
  String get siWhichOpen => 'To check';

  @override
  String get siWhichDone => 'Checked';

  @override
  String get siWhichAll => 'All';

  @override
  String siShown(int shown, int total) {
    return '$shown of $total lines';
  }

  @override
  String get siPhotos => 'Add or change photos';

  @override
  String get siWeightTitle => 'Weight of one unit';

  @override
  String get siWeightField => 'Weight';

  @override
  String get siWeightHint => 'One piece as weighed; blank clears it';

  @override
  String get siWeightNote => 'Weighed at inspection';

  @override
  String get siWeightSaved => 'Weight saved';

  @override
  String get snTitle => 'Shelf notes';

  @override
  String get snIntro =>
      'Write freely where things were put (bullets are fine). Search by place, note, name, code, JAN or maker.';

  @override
  String get snSearch => 'Search the notes';

  @override
  String get snAdd => 'Add a shelf note';

  @override
  String get snEdit => 'Edit the shelf note';

  @override
  String get snRemove => 'Take off the list';

  @override
  String get snEmpty => 'No shelf notes yet';

  @override
  String get snNoneMatch => 'No note matches';

  @override
  String get snNoneForProduct => 'No shelf note for this product';

  @override
  String get snNoProduct => 'No product';

  @override
  String get snProduct => 'Product (optional)';

  @override
  String get snProductHint => 'Pick by name, code or JAN; may be left blank';

  @override
  String get snLocation => 'Place (optional)';

  @override
  String get snLocationHint => 'e.g. shelf A top / blue box at the back';

  @override
  String get snBody => 'Note';

  @override
  String get snBodyHint =>
      '・special item put here\n・fragile, so the lower shelf';

  @override
  String planArrives(String date) {
    return 'Arrives $date';
  }

  @override
  String planDocDate(String date) {
    return 'Document date $date';
  }

  @override
  String planEnteredBy(String at, String who) {
    return 'Entered $at by $who';
  }

  @override
  String get planEnteredUnknown => 'unknown';

  @override
  String get featTaxFiles => 'Files for the accountant';

  @override
  String get featTaxFilesDesc =>
      'Each month\'s purchases (net, tax, gross, registration numbers) as Excel, with the invoices';

  @override
  String txIntro(int years) {
    return 'Invoices taken in with “stock from a file”, by the month of their date. Made from the records each time, so an import, a correction or an undo shows at once. Net, tax (10% / 8%), gross and registration numbers — for export tax refund claims too. Kept $years years from the document\'s date.';
  }

  @override
  String txYear(int year) {
    return '$year';
  }

  @override
  String txMonth(int year, int month) {
    return '$year-$month';
  }

  @override
  String txNone(int year) {
    return 'No purchases in $year';
  }

  @override
  String txTotals(int count, String net, String tax, String gross) {
    return '$count invoices  net ¥$net  tax ¥$tax  gross ¥$gross';
  }

  @override
  String txInvoiceFigures(String net, String tax, String gross) {
    return 'net ¥$net / tax ¥$tax / gross ¥$gross';
  }

  @override
  String txUpdated(String at) {
    return 'Updated $at';
  }

  @override
  String txKeptTill(String date) {
    return 'Kept until $date';
  }

  @override
  String txDoubtful(int count) {
    return '$count to check';
  }

  @override
  String get txExcel => 'Download Excel';

  @override
  String get txZip => 'Excel and invoices (ZIP)';

  @override
  String txZipDone(int count) {
    return 'Zipped the Excel and $count invoices';
  }

  @override
  String txZipMissing(int count, int missing) {
    return 'Zipped the Excel and $count invoices ($missing originals could not be fetched; see 不足.txt)';
  }

  @override
  String get txNoSupplier => 'Supplier unknown';

  @override
  String get txNoRegistration => 'No registration number';

  @override
  String get txDoubtRegistration => 'check the registration number';

  @override
  String get txDoubtTotals => 'differs from the document\'s total';

  @override
  String get txDoubtAmounts => 'amounts not read';

  @override
  String get txDoubtDate => 'dated by the import';

  @override
  String get txNoPermission =>
      'Needs stock adjustment, reports or user management';

  @override
  String supLastPrice(String price) {
    return 'unit ¥$price';
  }

  @override
  String supListPrice(String price) {
    return 'list ¥$price';
  }

  @override
  String supRate(String rate) {
    return 'rate $rate%';
  }

  @override
  String supPriceRange(String min, String max) {
    return 'paid ¥$min–¥$max';
  }

  @override
  String supAmount(String amount) {
    return '¥$amount';
  }

  @override
  String get supUnits => ' pcs';

  @override
  String supBuysToggle(int n) {
    return 'Purchases ($n)';
  }

  @override
  String txDoubtDuplicate(int id) {
    return 'same invoice as import #$id (taken in twice)';
  }

  @override
  String get rdSupplier => 'Supplier';

  @override
  String get rdRegistration => 'Registration number';

  @override
  String get rdDocNumber => 'Invoice number';

  @override
  String get groupAccounting => 'Accounting';

  @override
  String get featPayments => 'Payments';

  @override
  String get featPaymentsDesc =>
      'Each invoice: where to pay, how much, the file, paid and the transfer proof';

  @override
  String get payIntro =>
      'Each order taken in, up to inspection and payment. After the transfer, tick 支払い済 and keep its proof (a screenshot or PDF).';

  @override
  String get payUnpaidAll => 'All unpaid';

  @override
  String get payByMonth => 'By month';

  @override
  String get payNone => 'No payments this month';

  @override
  String get payNoneUnpaid => 'Nothing unpaid';

  @override
  String paySummary(int count, int unpaid, String amount) {
    return '$count · $unpaid unpaid · ¥$amount due';
  }

  @override
  String payInvoiceDate(String date) {
    return 'dated $date';
  }

  @override
  String payInvoiceNo(String no) {
    return 'No. $no';
  }

  @override
  String get payTaxIncluded => 'incl. tax';

  @override
  String get payOpenInvoice => 'Invoice (original)';

  @override
  String get payOpenReading => 'Reading';

  @override
  String get payPaidHint => 'Tick once transferred (the same as on the import)';

  @override
  String get payMarkedPaid => 'Marked paid';

  @override
  String get payMarkedUnpaid => 'Marked unpaid';

  @override
  String payProofs(int n) {
    return 'Transfer proofs ($n)';
  }

  @override
  String get payAddProof => 'Add the transfer proof';

  @override
  String payProofAdded(String name) {
    return 'Added $name';
  }

  @override
  String payProofAddedPaid(String name) {
    return 'Added $name and marked paid';
  }

  @override
  String get payProofRemove => 'Remove';

  @override
  String get payProofRemoveTitle => 'Remove this proof?';

  @override
  String payProofRemoveBody(String name) {
    return '$name is taken off the list (the file is kept on record).';
  }

  @override
  String get payDownload => 'Download';

  @override
  String get payNoPayee => 'No account read';

  @override
  String get payPayeeFromInvoice => 'read from the invoice';

  @override
  String get payPayeeFromSupplier => 'the supplier\'s account on file';

  @override
  String get payPayeeAdd => 'Add account';

  @override
  String get payPayeeEdit => 'Edit the supplier\'s account';

  @override
  String payPayeeTitle(String supplier) {
    return '$supplier\'s account';
  }

  @override
  String get payPayeeDialogHint =>
      'Kept as the supplier\'s account, used for invoices that print none.';

  @override
  String get payBank => 'Bank';

  @override
  String get payBranch => 'Branch';

  @override
  String get payAccountType => 'Type';

  @override
  String get payAccountNumber => 'Account number';

  @override
  String get payHolder => 'Account holder';

  @override
  String get ordStepUpload => 'File uploaded';

  @override
  String get ordStepCheck => 'Reading checked by a person';

  @override
  String get ordStepLibrary => 'In the product library';

  @override
  String get ordStepAi => 'Names and weights by the AI';

  @override
  String get ordStepStock => 'Inspected and in stock';

  @override
  String get ordStepPayee => 'Account and amount to pay';

  @override
  String get ordStepPaid => 'Transferred (paid)';

  @override
  String get ordStepProof => 'Proof of the transfer';

  @override
  String ordRows(String n) {
    return '$n rows';
  }

  @override
  String ordLines(String n) {
    return '$n lines';
  }

  @override
  String ordAiDetail(String named, String weighed) {
    return 'names $named · weights $weighed';
  }

  @override
  String ordAwaiting(String n) {
    return 'awaiting inspection ($n inspected)';
  }

  @override
  String ordAmount(String amount) {
    return 'to pay ¥$amount (incl. tax)';
  }

  @override
  String get ordAllDone => 'All done';

  @override
  String ordNow(String step) {
    return 'Now: $step';
  }

  @override
  String get ordTabProgress => 'Orders and payments';

  @override
  String get ordTabPurchaseOrders => 'Purchase orders';

  @override
  String get payTwinTitle => 'The same order may be paid already';

  @override
  String payTwinBody(int id) {
    return 'Import #$id looks like the same order and is paid already. Check it is not paid twice; if it is another order, mark this one paid.';
  }

  @override
  String get payTwinGo => 'Another order: mark paid';

  @override
  String payTwin(int id, String day, String paid, String why) {
    return 'Note: like import #$id ($day, $paid): $why';
  }

  @override
  String get payTwinFile => 'the same file';

  @override
  String get payTwinLines => 'the same lines (JAN, quantity)';

  @override
  String get payTwinInvoice => 'the same invoice number and date';

  @override
  String get payTwinHint =>
      'The same goods are ordered again, on another day or the same one. If it is another order, leave it; if it is the same one taken in twice, undo one in the import history.';

  @override
  String get payPayeeAi => 'Read the account with AI';

  @override
  String payPayeeFound(String payee) {
    return 'Account read: $payee';
  }

  @override
  String get payPayeeNotFound => 'No account on the invoice; add one by hand';

  @override
  String get payOpen => 'Under way';

  @override
  String get payNoneOpen => 'No orders under way';

  @override
  String get ordOpen => 'Details';

  @override
  String get ordClose => 'Fold';

  @override
  String get ordShortUpload => 'Upload';

  @override
  String get ordShortCheck => 'Check';

  @override
  String get ordShortLibrary => 'Products';

  @override
  String get ordShortAi => 'Names, weights';

  @override
  String get ordShortStock => 'Inspection';

  @override
  String get ordShortPayee => 'Account';

  @override
  String get ordShortPaid => 'Paid';

  @override
  String get ordShortProof => 'Proof';

  @override
  String get sfTabImport => 'Take in a file';

  @override
  String get sfSeeOrder => 'See this order\'s progress and payment';

  @override
  String get featImportCalendar => 'Calendar';

  @override
  String get featImportCalendarDesc =>
      'Orders taken in, by day: paid, proof and inspection at a glance';

  @override
  String get calProofYes => 'Proof kept';

  @override
  String get calProofNo => 'No proof';

  @override
  String get calInStock => 'Inspected (in stock)';

  @override
  String get plStockAwaiting => 'Awaiting inspection';

  @override
  String get plNoneAwaiting => 'Nothing awaiting inspection';

  @override
  String get qcReceiptBadge => 'Received';

  @override
  String qcReceiptWaiting(int count) {
    return '$count received, awaiting inspection';
  }

  @override
  String qcChecked(int count) {
    return '$count inspected';
  }

  @override
  String get qcNothingBody =>
      'Files taken in under 発注 and goods received are listed here to inspect.';

  @override
  String get featSystemReset => 'Reset the system';

  @override
  String get featSystemResetDesc =>
      'Empty what was entered while testing and start again (system administrators only)';

  @override
  String get srIntro =>
      'Empties the imports, stock, orders and the rest entered here. It cannot be undone. Users, permissions, warehouses, the company, AI keys, makers\' catalogs and settings stay. Numbers (import # …) start again at 1.';

  @override
  String get srAlways => 'Always emptied';

  @override
  String get srWork => 'What was done';

  @override
  String srWorkDetail(String imports, String documents, String proofs,
      String orders, String stock, String moves, String files) {
    return 'imports $imports · documents $documents · transfer proofs $proofs · deliveries/inspections/orders $orders · stock $stock items · stock history $moves · stored files $files';
  }

  @override
  String get srChoose => 'Emptied if ticked';

  @override
  String get srProducts => 'Product library and price book';

  @override
  String srProductsDetail(String products, String book) {
    return '$products products · $book price book items (with pictures, names, shelf notes)';
  }

  @override
  String get srSuppliers => 'Suppliers and what was learned';

  @override
  String srSuppliersDetail(String suppliers, String learned) {
    return '$suppliers suppliers · $learned learned headings and writings · their accounts';
  }

  @override
  String get srLookups => 'The AI\'s names, weights and pictures by JAN';

  @override
  String srLookupsDetail(String n) {
    return '$n (kept, the same JAN needs no new lookup)';
  }

  @override
  String get srLogs => 'Audit log and AI usage';

  @override
  String srLogsDetail(String audit, String ai) {
    return 'audit $audit · AI calls $ai (the reset itself is the first new line)';
  }

  @override
  String get srKept =>
      'Users, permissions, warehouses, the company, AI keys, catalogs, references and settings are never emptied.';

  @override
  String srTypeWord(String word) {
    return 'Type “$word” to confirm';
  }

  @override
  String get srRun => 'Reset';

  @override
  String get srConfirmTitle => 'Really reset?';

  @override
  String get srConfirmBody =>
      'The chosen data and stored files are removed and cannot be brought back.';

  @override
  String get srDone => 'Reset done';

  @override
  String srDoneDetail(
      String imports, String products, int removed, int failed) {
    return 'Emptied $imports imports, $products products and the rest; removed $removed files ($failed could not be). Reload to see every screen fresh.';
  }

  @override
  String get srNoPermission => 'System administrators only';

  @override
  String get siScanIn => 'Scan a JAN to check its line in at once';

  @override
  String get siScanCheckIn => 'Scanning checks the line in';

  @override
  String get siScanCheckInHint =>
      'On: the line read is checked in with its count (the file\'s unless changed). Off: it is only ticked, to check in together at the end.';

  @override
  String siScannedIn(String name, int qty, int left) {
    return '$name: $qty checked in ($left lines left)';
  }

  @override
  String siCameraTitle(int id) {
    return 'Scan to check in import #$id';
  }

  @override
  String siScanAlreadyIn(String jan) {
    return '$jan is already checked in';
  }

  @override
  String get dnTitle => 'Photograph a delivery note';

  @override
  String get dnIntro =>
      'Photograph the delivery note in hand: the AI reads it and lists each good with its picture, name, JAN and count. Goods with no picture are shown without one. Tap a line to mark it seen (not recorded).';

  @override
  String get dnTake => 'Photograph or choose a note';

  @override
  String get dnTakeAnother => 'Another note';

  @override
  String get dnTakePhoto => 'Take a photo';

  @override
  String get dnChooseFile => 'Choose an image or PDF';

  @override
  String get dnReading => 'The AI is reading…';

  @override
  String get dnNothingRead =>
      'No lines could be read. Retake it in good light with the whole note in view.';

  @override
  String dnSummary(int lines, int units, int seen) {
    return '$lines lines · $units in all ($seen seen)';
  }

  @override
  String get dnNoJan => 'No JAN read';

  @override
  String get dnNotInLibrary => 'Not in the product library';

  @override
  String get dnUnits => 'pcs';

  @override
  String get siNoteRead => 'Read the checked delivery note';

  @override
  String siNoteTicked(String name, int n) {
    return 'Ticked $n lines from $name';
  }

  @override
  String get siNoteHint =>
      'Counts are the note\'s. Untick lines not delivered (not yet shipped) before checking in.';

  @override
  String siNoteMissing(int n) {
    return '$n lines not on the note (not ticked)';
  }

  @override
  String siNoteStranger(String jan, String name) {
    return 'Not in this import: $jan $name';
  }

  @override
  String get siNoteView => 'See the note with pictures';

  @override
  String get siUndo => 'Take back / open again';

  @override
  String get siUndoQ => 'Take this line\'s check-in back?';

  @override
  String siUndoBody(String name, int qty) {
    return 'The check-in of \"$name\" is taken back: the $qty put into stock come out again (booked as a correction) and the line waits to be checked in again.';
  }

  @override
  String get siUndoGo => 'Take back';

  @override
  String siUndone(String name, int qty) {
    return 'Took back the check-in of \"$name\" ($qty out of stock again)';
  }

  @override
  String get siUndoBelowZero =>
      'This product\'s stock has already gone down (shipped or moved): taking the check-in back would leave it below zero. Check the stock first.';

  @override
  String siFiles(int n) {
    return 'Files from this inspection ($n)';
  }

  @override
  String get siFileOpen => 'View';

  @override
  String get siFileDownload => 'Download';

  @override
  String get featInspectionCalendar => 'Inspection calendar';

  @override
  String get featInspectionCalendarDesc =>
      'The days goods were inspected, stamped automatically: what was checked in, when and by whom, with the delivery notes used';

  @override
  String get icTitle => 'Inspection calendar';

  @override
  String get icIntro =>
      'The day and time are stamped automatically on each check-in. Counts are that day\'s only (an import inspected over several days is split by day). Tap an import to see the lines checked in that day.';

  @override
  String icMonthList(int n) {
    return '$n inspections this month';
  }

  @override
  String icDayList(String day, int n) {
    return '$n inspections on $day';
  }

  @override
  String get icNone => 'No inspections in this period';

  @override
  String icDayLines(int n) {
    return '$n lines';
  }

  @override
  String icStamped(String when) {
    return 'Checked in $when';
  }

  @override
  String icChecked(int lines, String units, int total) {
    return 'This day: $lines lines · $units checked in (of $total)';
  }

  @override
  String icNotes(int n) {
    return '$n delivery notes kept';
  }

  @override
  String get icAllDone => 'All checked';

  @override
  String get icSomeLeft => 'Some left';

  @override
  String get txOpenTab => 'Open in a new tab';

  @override
  String get txTabHint =>
      'This is the table without a download: switch sheets at the top. To keep it, use the Excel button in the app.';

  @override
  String get siMore => 'More';

  @override
  String siDayOnly(String day, int lines, int units) {
    return 'Only the lines checked in on $day ($lines lines · $units)';
  }

  @override
  String get siDayShowAll => 'Show all lines';

  @override
  String get featUnplannedReceipt => 'Unplanned receipt';

  @override
  String get featUnplannedReceiptDesc =>
      'Goods that came without an order or invoice: photograph the delivery note, check them and put them in stock on the spot';

  @override
  String get urTitle => 'Unplanned receipt';

  @override
  String get urIntro =>
      'Register and check goods that came with no order or invoice imported. It goes as 発注 does: photograph the note (or scan the JANs) → check what the AI read beside the note → register products the library lacks → the usual 検品 screen (every line read ticked; untick what did not come and press 検品完了). The invoice imported later through 発注 is tied to what came here: no stock is added twice.';

  @override
  String get urSupplier => 'Supplier';

  @override
  String get urSupplierHint => 'Read from the note; can be changed by hand';

  @override
  String get urReadNote => 'Photograph or choose the note';

  @override
  String urNoteKept(String name) {
    return 'The note $name is kept with the inspection';
  }

  @override
  String get urScan => 'Scan a JAN (one scan, one piece)';

  @override
  String get urNoJanRead =>
      'No JAN could be read from the note. Scan the JANs to add them.';

  @override
  String urLines(int all, int ticked, int units) {
    return '$all lines ($ticked lines · $units to put in)';
  }

  @override
  String get urLinesHint =>
      'Untick what did not come. Counts can be put right to what is in hand.';

  @override
  String urComplete(int lines, int units) {
    return 'Checked: put $lines lines · $units in stock';
  }

  @override
  String urConfirmQ(String warehouse) {
    return 'Put in stock at $warehouse?';
  }

  @override
  String urConfirmBody(int lines, int units) {
    return '$lines lines · $units go into stock at once, checked.';
  }

  @override
  String urConfirmRegister(int n) {
    return '$n not in the product library are registered under the note\'s names first.';
  }

  @override
  String urConfirmSkip(int n) {
    return '$n not in the product library are left out: you may not register products.';
  }

  @override
  String get urConfirmInvoice =>
      'The invoice imported later through 発注 is tied to this receipt; the stock is not added again.';

  @override
  String get urConfirmGo => 'Put in stock';

  @override
  String urBadCount(String jan) {
    return 'The count of JAN $jan is not right';
  }

  @override
  String get urNothingKnown =>
      'Nothing can go in: none of the goods is in the product library';

  @override
  String urDone(int id, int lines, int units) {
    return 'Put $lines lines · $units in stock as 取込 #$id';
  }

  @override
  String get urDoneHint =>
      'Its lines, its note and taking a line back are in 検品 too';

  @override
  String get urDoneOpen => 'Open';

  @override
  String get urLabel => 'Unplanned';

  @override
  String siCovered(int id) {
    return 'Received earlier as unplanned #$id (no stock added)';
  }

  @override
  String siInvoiced(int id) {
    return 'Tied to the invoice 取込 #$id';
  }

  @override
  String get errUninspectCovered =>
      'This line was received earlier as an unplanned receipt. To take it back, undo the invoice import.';

  @override
  String get errUninspectInvoiced =>
      'This line is already tied to an invoice import. Undo the invoice import first.';

  @override
  String get errUnplannedNoProducts =>
      'None of the goods is in the product library: nothing can go in';

  @override
  String get errCoverUnavailable =>
      'The unplanned receipt to tie to is already tied to another invoice or was taken back. Reload and try again.';

  @override
  String sfUnplannedTitle(int n) {
    return 'Already received as unplanned receipts ($n lines)';
  }

  @override
  String sfUnplannedLine(
      String jan, String name, int id, String date, int received, int billed) {
    return '$jan $name: received $received as unplanned #$id ($date) / this invoice $billed';
  }

  @override
  String get sfUnplannedDiffers =>
      'The counts differ. Untie it to handle the difference apart.';

  @override
  String get sfUnplannedTie => 'Tie as already received (no stock added)';

  @override
  String sfConfirmCovered(int n) {
    return '$n of them were received earlier (unplanned): no stock is added for them.';
  }

  @override
  String sfCovered(int n) {
    return 'Tied to unplanned receipts: $n lines';
  }

  @override
  String get urStepInvoice => 'Invoice';

  @override
  String urFlowNow(String step) {
    return 'Now: $step';
  }

  @override
  String get urFlowAllDone => 'All done';

  @override
  String urSent(int id) {
    return '取込 #$id sent to 検品';
  }

  @override
  String get urTableFirst => 'Check what was read (required)';

  @override
  String get urTableAgain => 'Open the reading again';

  @override
  String urReady(int lines, int units) {
    return '$lines lines · $units go to 検品';
  }

  @override
  String urWillRegister(int n) {
    return '$n not in the product library are registered from the note (maker 「メーカー未確認」 when none was read)';
  }

  @override
  String get urNextHint =>
      'On the 検品 screen every line is ticked: untick only what did not come.';

  @override
  String get urNewProduct => 'Not registered (will be)';

  @override
  String urNext(int n) {
    return 'Register and go to 検品 ($n lines)';
  }

  @override
  String urOnNote(String jan) {
    return 'JAN $jan is on the note: its count is put right on the 検品 screen.';
  }

  @override
  String siCloseLeft(int n) {
    return 'Close the $n unticked lines as not delivered';
  }

  @override
  String get siCloseLeftHint =>
      'Left off, the unticked lines keep waiting to be checked in later. Closed lines go into no stock and can be opened again from ⋯.';

  @override
  String get siNotDelivered => 'Not delivered (closed, no stock added)';

  @override
  String get urColCount => 'Count';

  @override
  String sfUnplannedLines(
      String jan, String name, String receipts, int received, int billed) {
    return '$jan $name: received $received in all as unplanned $receipts / this invoice $billed';
  }

  @override
  String sfUnplannedOne(int id, String date, int qty) {
    return '#$id ($date) $qty';
  }

  @override
  String get urTabRegister => 'Register goods';

  @override
  String urTabWaiting(int n) {
    return 'Awaiting invoice ($n)';
  }

  @override
  String get urWaitingIntro =>
      'Unplanned receipts no invoice covers yet, oldest first. An invoice with lines imported through 発注 is tied by itself (a line summing several receipts too). For a summary invoice with no lines, choose the receipts here and register it. Close with 請求書なしで完了 those no invoice will come for (sample, free, the supplier\'s mistake, returned).';

  @override
  String get urChipWaiting => 'Awaiting invoice';

  @override
  String get urChipSettled => 'Closed without invoice';

  @override
  String get urNoneWaiting => 'No unplanned receipt is waiting for an invoice';

  @override
  String get urNoneSettled => 'None closed without an invoice';

  @override
  String urItemTitle(int id) {
    return 'Unplanned #$id';
  }

  @override
  String urReceivedOn(String date) {
    return 'Received $date';
  }

  @override
  String urDaysWaiting(int n) {
    return '$n days';
  }

  @override
  String urPartlyInvoiced(int n) {
    return '$n lines already tied to an invoice';
  }

  @override
  String urSettledAs(String reason) {
    return 'No invoice: $reason';
  }

  @override
  String get urSettle => 'Close without invoice';

  @override
  String get urReopen => 'Back to awaiting invoice';

  @override
  String urSettleQ(int id) {
    return 'Close unplanned #$id without an invoice?';
  }

  @override
  String get urSettleBody =>
      'Choose why no invoice will come. The stock stays (if returned, take it back first from ⋯ on the 検品 screen). If an invoice comes after all, it can be put back to waiting.';

  @override
  String get urSettleNote => 'Memo (required for その他)';

  @override
  String get urSettleGo => 'Close';

  @override
  String urSettled(int id) {
    return 'Unplanned #$id closed without an invoice';
  }

  @override
  String urReopened(int id) {
    return 'Unplanned #$id is awaiting its invoice again';
  }

  @override
  String get urReasonSample => 'Sample';

  @override
  String get urReasonFree => 'Given free';

  @override
  String get urReasonSupplierError => 'The supplier\'s mistake';

  @override
  String get urReasonReturned => 'Returned';

  @override
  String get urReasonOther => 'Other';

  @override
  String urInvoiceButton(int n) {
    return 'Register the invoice for the $n chosen (summary invoice)';
  }

  @override
  String urInvoiceQ(int n) {
    return 'Tie $n receipts to one invoice?';
  }

  @override
  String urInvoiceBody(String ids) {
    return 'Unplanned $ids are tied to the one invoice chosen next (a summary invoice). It is registered as an import and appears in 支払い and 税理士用ファイル. No stock is added.';
  }

  @override
  String urInvoiceSuppliers(String names) {
    return 'Different suppliers: $names. Check they are on the same invoice.';
  }

  @override
  String get urInvoicePick => 'Photograph or choose the invoice';

  @override
  String urInvoiced(int id, int n) {
    return 'The invoice is 取込 #$id, tied to $n unplanned receipts (it appears in 支払い and 税理士用ファイル)';
  }

  @override
  String get errInvoiceMixedWarehouses =>
      'Receipts of different warehouses cannot share one invoice here. Register them per warehouse.';

  @override
  String get errNoInvoiceNote => 'With その他, write a memo';

  @override
  String payUnplannedWaiting(int n) {
    return '$n unplanned receipts are awaiting their invoice';
  }

  @override
  String get payUnplannedWaitingHint => 'See 予定外の入荷 → 請求書待ち';

  @override
  String siDoneAndClosed(int done, int closed, int open) {
    return '$done checked in · $closed not delivered (closed) · $open waiting';
  }

  @override
  String get siWhichClosed => 'Not delivered';

  @override
  String get siCheckedTip => 'Checked in (untick to take it back)';

  @override
  String get siReopenQ => 'Open this line again?';

  @override
  String siReopenBody(String name) {
    return '\"$name\" was closed as not delivered. If it did come, open it again: it is ticked — check the count and press 検品完了.';
  }

  @override
  String get siReopenGo => 'Open again';

  @override
  String siReopened(String name) {
    return 'Opened \"$name\" again: check the count and press 検品完了';
  }

  @override
  String get siOpenReading => 'What was read, beside the file';

  @override
  String get featWarehouseMemos => 'Notes';

  @override
  String get featWarehouseMemosDesc =>
      'Notes per warehouse: seen again by the day written on a calendar, and found by their words';

  @override
  String get wmTitle => 'Notes';

  @override
  String get wmIntro =>
      'Keep notes per warehouse (handovers, what was noticed, what to do). Each goes on the calendar on the day it was written: tap a day for its notes. Search finds notes by their words, whatever the day.';

  @override
  String get wmAllWarehouses => 'All warehouses';

  @override
  String get wmSearch => 'Search notes and file names (Enter)';

  @override
  String get wmSearchAllDays => 'Searching notes of every day';

  @override
  String get wmWrite => 'Write a note';

  @override
  String get wmEdit => 'Edit the note';

  @override
  String get wmBody => 'Note';

  @override
  String get wmBodyHint =>
      'e.g. Goods from … tomorrow morning: keep shelf B free';

  @override
  String get wmSaved => 'Note kept';

  @override
  String get wmChanged => 'Note changed';

  @override
  String get wmRemoveQ => 'Remove this note?';

  @override
  String get wmRemove => 'Remove';

  @override
  String get wmRemoved => 'Note removed';

  @override
  String wmFound(String q, int n) {
    return '$n notes with \"$q\"';
  }

  @override
  String wmMonthList(int n) {
    return '$n notes this month (by day)';
  }

  @override
  String wmDayList(String day, int n) {
    return '$n notes on $day';
  }

  @override
  String get wmNone => 'No notes';

  @override
  String get wmNoneFound => 'Nothing found';

  @override
  String wmUpdated(String at, String by) {
    return 'Changed $at by $by';
  }

  @override
  String get wmErrEmpty => 'Write the note first';

  @override
  String get wmErrLong => 'A note is at most 4000 characters';

  @override
  String get wmTabCalendar => 'Calendar';

  @override
  String get wmTabBoard => 'Board';

  @override
  String get wmIntroCalendar =>
      'Notes put on a day you choose (goods due, the warehouse\'s plans, how many part-timers that day — days ahead too). They are listed below at once; tap a day to see only that day.';

  @override
  String get wmIntroBoard =>
      'A board tied to no day (handovers, things to share). Only when it was written is kept; the newest first.';

  @override
  String get wmWriteCalendar => 'Write on the calendar';

  @override
  String get wmWriteBoard => 'Write on the board';

  @override
  String get wmBodyHintCalendar =>
      'e.g. goods due from … (10 cases) / 3 part-timers';

  @override
  String get wmBodyHintBoard => 'e.g. The rest room key is on the office shelf';

  @override
  String wmDate(String date) {
    return 'Day: $date (tap to change)';
  }

  @override
  String get wmShowMonth => 'Show all notes of the month';

  @override
  String wmBoardList(int n) {
    return '$n notes on the board (newest first)';
  }

  @override
  String get wmNoneBoard => 'Nothing on the board';

  @override
  String wmPostedAt(String at) {
    return 'Posted $at';
  }

  @override
  String get wmAddFiles => 'Attach files';

  @override
  String wmFilesAdded(int n) {
    return '$n files attached';
  }

  @override
  String wmFilesFailed(int n) {
    return '$n files could not be attached (20 MB at most)';
  }

  @override
  String get wmFileView => 'View in the browser';

  @override
  String get wmFileDownload => 'Download';

  @override
  String wmFileSaved(String name) {
    return 'Saved $name';
  }

  @override
  String wmFileRemoveQ(String name) {
    return 'Remove $name?';
  }

  @override
  String get wmErrDate => 'Choose the day for a calendar note';

  @override
  String get adjTabProducts => 'Pick a product';

  @override
  String get adjTabHistory => 'History';

  @override
  String get adjSearchHint => 'Search by name, maker, JAN or part no.';

  @override
  String get adjAllMakers => 'All makers';

  @override
  String get adjMakerLabel => 'Maker';

  @override
  String get adjInStockOnly => 'In stock only';

  @override
  String adjOnHand(int n) {
    return 'Stock $n';
  }

  @override
  String get adjCurrentStock => 'Current stock';

  @override
  String get adjAfterStock => 'After';

  @override
  String adjShownCount(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get adjNoMatch => 'No product matches';

  @override
  String get adjNoProducts => 'The product library is empty';

  @override
  String get adjTapHint => 'Tap a product to adjust its stock';

  @override
  String get adjOtherJan => 'Enter a JAN';

  @override
  String get adjHistoryTapHint => 'Tap an entry to adjust that product again';

  @override
  String get adjClearFilters => 'Clear filters';

  @override
  String get featOutboundFile => 'Read a shipping list';

  @override
  String get featOutboundFileDesc =>
      'Read your usual shipping list (Excel/CSV), match by JAN, take it out of stock';

  @override
  String get featOutboundCalendar => 'Shipping calendar';

  @override
  String get featOutboundCalendarDesc =>
      'Each day\'s shipments, with their files — the warehouse\'s view of goods going out';

  @override
  String get ofTitle => 'Read a shipping list';

  @override
  String get ofTabImport => 'Read a shipping list';

  @override
  String get ofTabCalendar => 'Calendar';

  @override
  String get ofIntro =>
      'Read the shipping list you already keep (items, quantities, prices — such as the 明细 sheet) as Excel or CSV, in any language. Products are found by JAN first, else by part number and maker. This is not the packing list (contents, weight and size per carton). (Excel and CSV; PDFs and images are read by the AI)';

  @override
  String get ofPick => 'Choose a file';

  @override
  String get ofPickAgain => 'Choose another file';

  @override
  String get ofReadFailed => 'This file cannot be read (.xlsx / .csv)';

  @override
  String get ofSheet => 'Sheet';

  @override
  String ofHeaderRow(int n) {
    return 'Headings on row $n';
  }

  @override
  String get ofColumns => 'Columns';

  @override
  String get ofColumnsHint =>
      'A, B, C… are the columns of the file read. \"JAN=G: ジャパンコード\" means column G (headed ジャパンコード) is read as the JAN. Assigned columns become this system\'s fields (JAN, quantity, price…); the other columns are kept too, with each row as it was (and the file itself is kept). Choose again if one is wrong.';

  @override
  String get ofColNone => '(not used)';

  @override
  String get ofRoleJan => 'JAN';

  @override
  String get ofRoleQuantity => 'Quantity';

  @override
  String get ofRoleCode => 'Part no.';

  @override
  String get ofRoleMaker => 'Maker';

  @override
  String get ofRoleName => 'Name';

  @override
  String get ofRoleSupplier => 'Supplier';

  @override
  String get ofRoleUnitPrice => 'Unit price (excl. tax)';

  @override
  String get ofRoleUnitPriceTax => 'Unit price (incl. tax)';

  @override
  String get ofRoleListPrice => 'List price';

  @override
  String get ofRoleAmount => 'Amount';

  @override
  String get ofRoleTaxRate => 'Tax rate';

  @override
  String get ofRoleOrderNumber => 'Order no.';

  @override
  String get ofRoleArrival => 'Arrival';

  @override
  String get ofRoleOrderDate => 'Order date';

  @override
  String get ofJanGuessed =>
      'The JAN column was found by its contents (8 or 13 digits)';

  @override
  String get ofNotUsable =>
      'No quantity and JAN or part-number column on this sheet. Check the columns or choose another sheet.';

  @override
  String get ofShippedOn => 'Shipped on';

  @override
  String get ofDestination => 'Destination (optional)';

  @override
  String get ofNote => 'Note (optional)';

  @override
  String get ofMatching => 'Matching products…';

  @override
  String get ofStOk => 'Ready';

  @override
  String get ofStShort => 'Short';

  @override
  String get ofStUnknownJan => 'JAN not registered';

  @override
  String get ofStNoJan => 'No JAN';

  @override
  String get ofStSeveral => 'Several candidates';

  @override
  String get ofStNoQty => 'No quantity';

  @override
  String get ofActShip => 'Ship';

  @override
  String get ofActRecord => 'Record only';

  @override
  String get ofActSkip => 'Leave out';

  @override
  String get ofColRow => 'Row';

  @override
  String get ofColStatus => 'Status';

  @override
  String get ofColAction => 'Action';

  @override
  String get ofColProduct => 'Product (library)';

  @override
  String get ofColStock => 'Stock';

  @override
  String get ofColShip => 'Out';

  @override
  String get ofColShort => 'Short';

  @override
  String get ofColPriceEx => 'Excl.';

  @override
  String get ofColPriceTax => 'Incl.';

  @override
  String get ofColLastPrice => 'Last purchase price';

  @override
  String get ofColWeight => 'Weight';

  @override
  String get ofPickProduct => 'Choose product';

  @override
  String ofPickProductTitle(int row) {
    return 'Product for row $row';
  }

  @override
  String get ofPickSearch => 'Search by name, maker, JAN or part no.';

  @override
  String get ofMatchedJan => 'By JAN';

  @override
  String get ofMatchedBarcode => 'By another barcode';

  @override
  String get ofMatchedCode => 'By part no.';

  @override
  String get ofMatchedPicked => 'Chosen by hand';

  @override
  String ofFilterAll(int n) {
    return 'All $n';
  }

  @override
  String ofSummary(int rows, int ship, int record, int skip) {
    return '$rows rows · $ship out · $record not matched · $skip left out';
  }

  @override
  String ofSummaryShip(int n) {
    return 'From stock: $n';
  }

  @override
  String ofSummaryShort(int n, int rows) {
    return '$n short ($rows rows)';
  }

  @override
  String ofSummaryAmount(String amount) {
    return 'Total $amount';
  }

  @override
  String ofSummaryWeight(String kg) {
    return 'Weight $kg kg';
  }

  @override
  String get ofPost => 'Ship';

  @override
  String get ofPostConfirmTitle => 'Ship these?';

  @override
  String ofPostConfirmBody(int ship, int n, int record, int skip) {
    return '$ship rows, $n pcs taken out of stock. $record rows not matched stay on the list without moving stock. $skip left out.';
  }

  @override
  String ofPostShortWarn(int rows, int n) {
    return 'On the $rows short rows only what is in stock goes out; the $n missing are recorded as short.';
  }

  @override
  String ofPostDone(int n) {
    return 'Shipped ($n)';
  }

  @override
  String get ofDuplicateQ => 'This file was already shipped. Ship it again?';

  @override
  String get ofDuplicateAgain => 'Ship again';

  @override
  String get ofUploading => 'Saving the file…';

  @override
  String get ofHelpTitle =>
      'Rows without a JAN, or that do not match the stock';

  @override
  String get ofHelpNoJan =>
      'Rows with no JAN: looked up by 品番 (and maker) in the library, supplier codes and price lists. If not found, choose one with \"Choose a product\"; otherwise the row takes nothing from stock and is short (to come in) in full.';

  @override
  String get ofHelpUnknown =>
      'JAN not in the library: nothing to take from stock, so the whole quantity is short (to come in). Register the product before it comes in.';

  @override
  String get ofHelpShort =>
      'Short: only what is in stock goes out and the rest is recorded as short (stock never goes below zero). Settle it later by a receipt or an adjustment.';

  @override
  String get ofHelpSeveral =>
      'Several candidates: more than one product has this part number. Choose the right one.';

  @override
  String get ofCalEmpty => 'Nothing shipped this month';

  @override
  String get ofCalMonthAll => 'Show the whole month';

  @override
  String ofCardLines(int lines, int n) {
    return '$lines rows · $n out';
  }

  @override
  String ofCardShort(int n) {
    return '$n short';
  }

  @override
  String get ofUndone => 'Undone';

  @override
  String get ofDetailTitle => 'Shipment';

  @override
  String get ofOpenFile => 'Open the file';

  @override
  String get ofDownload => 'Download';

  @override
  String ofFileSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String get ofNoFile => 'No file was kept';

  @override
  String get ofUndo => 'Undo the shipment';

  @override
  String get ofUndoQ => 'Undo this shipment?';

  @override
  String ofUndoBody(int n) {
    return 'The $n units go back into stock. The file and record stay.';
  }

  @override
  String ofUndoDone(int n) {
    return 'Undone ($n back in stock)';
  }

  @override
  String ofBy(String name, String at) {
    return '$name · $at';
  }

  @override
  String get ofErrDuplicate => 'This file was already shipped';

  @override
  String get ofErrNoLines => 'There are no rows to ship';

  @override
  String get ofErrUndone => 'This shipment was already undone';

  @override
  String get ofEmptyDay => 'Nothing shipped on this day';

  @override
  String get ppTitle => 'Purchase prices';

  @override
  String get ppMonthlyAvg => 'Monthly average (all suppliers)';

  @override
  String get ppOutbound => 'Shipping-list price';

  @override
  String get ppOthers => 'Other suppliers';

  @override
  String get ppEmpty =>
      'No purchase prices yet. Prices from imported files and those recorded by hand appear here.';

  @override
  String get ppRecord => 'Record a price';

  @override
  String get ppBySupplier => 'By supplier';

  @override
  String ppSupplierRow(String last, String day, String avg, int n) {
    return 'Last $last ($day) · avg $avg · $n times';
  }

  @override
  String get ppMonthly => 'By month';

  @override
  String ppMonthRow(String avg, String min, String max, int qty) {
    return 'avg $avg ($min–$max) · $qty units';
  }

  @override
  String get ppHistory => 'Records';

  @override
  String get ppSourceReceipt => 'Import';

  @override
  String get ppSourceManual => 'By hand';

  @override
  String get ppSourceOutbound => 'Shipping list';

  @override
  String get ppTaxNote => 'Prices excl. tax (incl. tax in brackets)';

  @override
  String get ppNoSupplier => 'No supplier';

  @override
  String get ppSupplier => 'Supplier';

  @override
  String get ppSupplierOther => 'Other (type the name)';

  @override
  String get ppSupplierName => 'Supplier name';

  @override
  String get ppPriceEx => 'Unit price (excl. tax)';

  @override
  String get ppTaxRate => 'Tax rate (%)';

  @override
  String get ppQty => 'Quantity (optional)';

  @override
  String get ppDate => 'Bought on';

  @override
  String get ppNote => 'Note (optional)';

  @override
  String get ppSave => 'Record';

  @override
  String get ppSaved => 'Price recorded';

  @override
  String get ppWithdraw => 'Withdraw this record';

  @override
  String get ppWithdrawn => 'Record withdrawn';

  @override
  String get ppErrPrice => 'Enter the price';

  @override
  String get ppErrSupplier => 'Choose or name the supplier';

  @override
  String ppMore(int n) {
    return '$n more';
  }

  @override
  String get plShippingSaved => 'The shipping-format file was saved too';

  @override
  String get featProxyShipment => 'Shipment outside stock';

  @override
  String get featProxyShipmentDesc =>
      'Drop shipments and shipments for others: kept as a record, no stock moved';

  @override
  String get prTitle => 'Shipment outside stock';

  @override
  String get prTabRecord => 'Record';

  @override
  String get prTabList => 'Records';

  @override
  String get prPrincipal => 'Shipping partner (the other company; optional)';

  @override
  String get prAddRow => 'Add a row';

  @override
  String get prAddRowTitle => 'Add a row';

  @override
  String get prName => 'Product name';

  @override
  String get prRemoveRow => 'Remove this row';

  @override
  String get prManual => 'typed';

  @override
  String get prStInLibrary => 'In the library';

  @override
  String get prStNotInLibrary => 'Not in the library';

  @override
  String prSummary(int rows, int record, int skip, int qty) {
    return '$rows rows · record $record · leave out $skip · quantity $qty';
  }

  @override
  String get prPost => 'Record';

  @override
  String get prPostConfirmTitle => 'Record as a shipment outside stock?';

  @override
  String prPostConfirmBody(int record, int qty) {
    return '$record rows ($qty units) are recorded. No stock moves.';
  }

  @override
  String prPostDone(int n) {
    return 'Shipment outside stock recorded ($n rows)';
  }

  @override
  String get prBadge => 'Outside stock';

  @override
  String get prUndo => 'Withdraw the record';

  @override
  String get prUndoQ => 'Withdraw this shipment outside stock?';

  @override
  String get prUndoBody =>
      'No stock moves. The record and file stay, marked undone.';

  @override
  String get prUndoDone => 'Record withdrawn';

  @override
  String prCardLines(int lines, int n) {
    return '$lines rows · $n units';
  }

  @override
  String prPrincipalLabel(String name) {
    return 'Shipped by: $name';
  }

  @override
  String get prErrQty => 'Enter the quantity';

  @override
  String get prErrWhat => 'Enter a name, JAN or part no.';

  @override
  String get ofCalKindAll => 'All';

  @override
  String get ofCalKindStock => 'From stock';

  @override
  String get ofCalKindProxy => 'Outside stock';

  @override
  String get sdcSecBasic => 'Company and contact';

  @override
  String get sdcSecAddress => 'Address';

  @override
  String get sdcSecContact => 'Phones and e-mail';

  @override
  String get sdcSecExport => 'Export';

  @override
  String get sdcSecNotify => 'Notify Party';

  @override
  String get sdcSecForwarder => 'Forwarder';

  @override
  String get sdcNameEn => 'Company name in English';

  @override
  String get sdcAddressEn => 'Address in English (for the invoice)';

  @override
  String get sdcPhoneMain => 'Main phone';

  @override
  String get sdcPhoneLabel => 'Whose (mobile, warehouse…)';

  @override
  String get sdcPhoneNumber => 'Number';

  @override
  String get sdcPhoneAdd => 'Add a phone';

  @override
  String get sdcPhoneRemove => 'Remove this number';

  @override
  String get sdcTaxKind => 'Tax number kind';

  @override
  String get sdcTaxKindHint => 'USCC, VAT, EORI …';

  @override
  String get sdcTaxId => 'Tax number';

  @override
  String get sdcPort => 'Port / airport of destination';

  @override
  String get sdcIncoterms => 'Trade term (FOB, CIF …)';

  @override
  String get sdcTransport => 'Transport';

  @override
  String get sdcTrSea => 'Sea';

  @override
  String get sdcTrAir => 'Air';

  @override
  String get sdcTrCourier => 'Courier (EMS …)';

  @override
  String get sdcTrTruck => 'Truck';

  @override
  String get sdcTrOther => 'Other';

  @override
  String get sdcNotifySame => 'Notify Party is the consignee itself';

  @override
  String get sdcNotifyName => 'Notify Party company';

  @override
  String get sdcNotifyAddress => 'Notify Party address';

  @override
  String get sdcNotifyContact => 'Notify Party contact';

  @override
  String get sdcNotifyPhone => 'Notify Party phone';

  @override
  String get sdcFwdName => 'Forwarder';

  @override
  String get sdcFwdContact => 'Forwarder contact';

  @override
  String get sdcFwdPhone => 'Forwarder phone';

  @override
  String get sdcFwdEmail => 'Forwarder e-mail';

  @override
  String get sdcDocuments => 'Documents needed';

  @override
  String get sdcDocumentsHint =>
      'Invoice, packing list, certificate of origin …';

  @override
  String get sdcCopy => 'Copy the card';

  @override
  String get sdcCopied => 'Card copied';

  @override
  String get sdcSearch => 'Search by name, address, phone, tax number…';

  @override
  String get sdcExportTag => 'Export';

  @override
  String get ofPickCard => 'Choose a destination card';

  @override
  String ofCardChosen(String name) {
    return 'Destination card: $name';
  }

  @override
  String get ofCardClear => 'Remove the card';

  @override
  String get ofCardNone =>
      'No destination cards yet. Make one in Destination cards.';

  @override
  String get ofShipTo => 'Destination card (as it was when shipped)';

  @override
  String get ofShipToChange => 'Choose another card';

  @override
  String get ofShipToSet => 'Destination card set';

  @override
  String get featOutboundHub => 'Arrange shipments';

  @override
  String get featOutboundHubDesc =>
      'Shipping lists, shipments outside stock, destination cards, packing and proposals in one place';

  @override
  String get obHubFile => 'Shipping list';

  @override
  String get obHubProxy => 'Outside stock';

  @override
  String get obHubCalendar => 'Calendar';

  @override
  String get obHubCards => 'Destination cards';

  @override
  String get obHubPacking => 'Orders and packing';

  @override
  String get obHubProposal => 'Proposals';

  @override
  String get groupShipping => 'Shipping';

  @override
  String get woStockBanner =>
      'Completing a job here changes the stock (parts go down, the set goes up). Leave it alone when no sets are being made.';

  @override
  String get woStartQ => 'Start this job?';

  @override
  String get woStartBody =>
      'No stock changes yet. It changes when the job is completed: parts go down, the set goes up.';

  @override
  String get woCompleteWarnTitle => 'The stock will change';

  @override
  String woCompleteWarnBody(String warehouse) {
    return 'The stock in $warehouse changes as below. Undoing it takes a stock adjustment.';
  }

  @override
  String get woCompleteOut => 'Goes down (parts)';

  @override
  String get woCompleteIn => 'Goes up (set)';

  @override
  String get woCompleteAck => 'I understand the stock will change';

  @override
  String get woCompleteGo => 'Change the stock and complete';

  @override
  String get ofModePlan => 'Register as planned';

  @override
  String get ofModeNow => 'Ship now';

  @override
  String get ofModePlanHint =>
      'No stock moves yet. It goes on the calendar on that day; the stock goes down when the warehouse confirms it.';

  @override
  String get ofPlannedOn => 'Planned for';

  @override
  String get ofPostPlan => 'Register the plan';

  @override
  String ofPlanConfirmBody(int rows, int qty, String day) {
    return '$rows rows ($qty units) are planned for $day. No stock moves yet.';
  }

  @override
  String ofPlanDone(String day) {
    return 'Planned for $day';
  }

  @override
  String get ofPlanned => 'Planned';

  @override
  String ofPlannedFor(String day) {
    return 'Planned for $day';
  }

  @override
  String get ofCalKindPlanned => 'Planned';

  @override
  String get ofConfirm => 'Shipped (take out of stock)';

  @override
  String get ofConfirmQ => 'Has it actually left the warehouse?';

  @override
  String ofConfirmBody(int ship, int qty) {
    return 'Press this once the goods have actually left the warehouse. $ship rows (quantity $qty) come out of stock; what is missing is recorded as short. To only set the day it should ship, use “Set the planned day”.';
  }

  @override
  String get ofConfirmDay => 'Day it left';

  @override
  String ofConfirmDone(int n) {
    return 'Recorded as shipped ($n taken out of stock)';
  }

  @override
  String get ofReschedule => 'Change the planned day';

  @override
  String ofRescheduled(String day) {
    return 'Planned for $day (not shipped yet)';
  }

  @override
  String get ofPlanCancel => 'Cancel the plan';

  @override
  String get ofPlanCancelQ => 'Cancel this plan?';

  @override
  String get ofPlanCancelBody =>
      'No stock has moved. The plan stays, marked undone.';

  @override
  String get ofPlanCancelled => 'Plan cancelled';

  @override
  String get ofErrNotPlanned =>
      'This is not a planned shipment (already confirmed or undone)';

  @override
  String get pkReload => 'Reload';

  @override
  String get pkNoWarehouse => 'Choose a warehouse first';

  @override
  String pkReadFailed(String e) {
    return 'Could not read it: $e';
  }

  @override
  String get pkNothingRead =>
      'No table with box numbers was found (the AI could not tell the columns either)';

  @override
  String pkAiNote(String sheets) {
    return 'Columns named by the AI: $sheets';
  }

  @override
  String get pkImportHint =>
      'The file is kept as it is, and an improved version easier to read is made and kept with it. Both can be opened or downloaded later.';

  @override
  String pkSheetRead(String sheet, int n) {
    return 'Sheet \"$sheet\": $n boxes';
  }

  @override
  String pkTotals(int boxes, int qty, String kg, String cbm) {
    return '$boxes boxes · $qty units · $kg kg · $cbm m³';
  }

  @override
  String pkNoJanRows(int n) {
    return 'Rows without a JAN: $n (yellow in the improved file)';
  }

  @override
  String pkLearn(int n) {
    return 'Remember as their own cases ($n products)';
  }

  @override
  String get pkLearnHint =>
      'From boxes holding one product: how many, size and weight. Values set by hand are not overwritten.';

  @override
  String get pkKeep => 'Keep it';

  @override
  String get pkKept => 'Packing list kept (original and improved)';

  @override
  String pkKeptLearned(int n) {
    return 'Packing list kept; $n case quantities learned';
  }

  @override
  String get pkListsTitle => 'Packing lists';

  @override
  String get pkListsHint =>
      'Upload a packing list made by hand: the AI reads its columns and it is remade in the improved layout (box no., box type, size, gross weight, CBM, a sheet of boxes, totals by product). The original is kept too.';

  @override
  String get pkListsEmpty => 'No packing lists yet';

  @override
  String get pkUpload => 'Upload a packing list';

  @override
  String get pkSourceUpload => 'Uploaded';

  @override
  String get pkSourceGenerated => 'Made here';

  @override
  String pkForFile(String name) {
    return 'Shipping list: $name';
  }

  @override
  String get pkOpenImproved => 'Open the improved one';

  @override
  String get pkDownloadImproved => 'Download the improved one';

  @override
  String get pkDownloadOriginal => 'Download the original';

  @override
  String get pkWithdraw => 'Take off the list';

  @override
  String get pkWithdrawQ => 'Take this packing list off the list?';

  @override
  String get pkWithdrawBody => 'The files stay; it is only no longer listed.';

  @override
  String get pkWithdrawn => 'Taken off the list';

  @override
  String get pkSettingsTitle => 'Cartons';

  @override
  String get pkCasePacks => 'Makers\' own cases';

  @override
  String get pkOurCartons => 'Our cartons';

  @override
  String get pkCaseHint =>
      'For each product: how many go in its own case, the case size and the weight when full. A packing plan ships full cases as they are and puts the rest in our cartons. Uploading packing lists teaches these (\"learned\").';

  @override
  String get pkCaseSearch => 'Search by name, maker, JAN or item no.';

  @override
  String get pkCaseEmpty => 'None yet';

  @override
  String get pkCaseAdd => 'Add a case';

  @override
  String get pkCaseSaved => 'Case saved';

  @override
  String get pkCaseRetired => 'Case taken off';

  @override
  String get pkCaseRetire => 'Take it off';

  @override
  String pkLearned(int n) {
    return 'Learned ×$n';
  }

  @override
  String pkCaseLearnedHint(int n) {
    return 'Learned from $n packing lists. Saving makes it a value set by hand.';
  }

  @override
  String pkCaseQty(int n) {
    return '$n per case';
  }

  @override
  String get pkCaseQtyLabel => 'Per case';

  @override
  String get pkLength => 'L cm';

  @override
  String get pkWidth => 'W cm';

  @override
  String get pkHeight => 'H cm';

  @override
  String get pkCaseKg => 'Full case kg';

  @override
  String pkDemandTotal(int rows, int qty) {
    return '$rows rows · $qty units';
  }

  @override
  String pkChecked(int done, int all) {
    return '$done of $all boxes checked';
  }

  @override
  String get pkNoBoxes =>
      'No boxes yet. \"Work out the boxes\" makes them from the cases and our cartons (weight and volume limits).';

  @override
  String get pkPlan => 'Work out the boxes';

  @override
  String get pkReplan => 'Work them out again';

  @override
  String get pkReplanQ => 'Work the boxes out again?';

  @override
  String get pkReplanBody =>
      'The boxes there are now (checked ones too) are put aside for a new plan.';

  @override
  String pkPlanned(int n) {
    return '$n boxes worked out';
  }

  @override
  String get pkLabels => 'Print labels';

  @override
  String get pkLabel => 'This box\'s label';

  @override
  String get pkMakeList => 'Make the packing list';

  @override
  String pkListMade(String name) {
    return 'Packing list made: $name';
  }

  @override
  String get pkDiffNone => 'Matches the shipping list';

  @override
  String pkDiffSome(int n) {
    return 'Products not matching the shipping list: $n';
  }

  @override
  String pkDiffRow(String name, int asked, int packed) {
    return '$name: list $asked / boxes $packed';
  }

  @override
  String get pkScan => 'Scan a JAN';

  @override
  String pkScanHint(String box) {
    return 'Packing box $box (tap a box to switch)';
  }

  @override
  String pkScanNotHere(String jan) {
    return 'JAN $jan is in no box';
  }

  @override
  String pkScanOtherBox(String box) {
    return 'It belongs in $box';
  }

  @override
  String pkEst(String kg) {
    return 'Worked out $kg kg';
  }

  @override
  String get pkBoxDone => 'Checked';

  @override
  String get pkCartonPick => 'Choose a box';

  @override
  String get pkOwnCase => 'Maker\'s own case';

  @override
  String get pkWeighed => 'Weighed';

  @override
  String pkOff(int pct) {
    return '$pct% off the worked-out weight';
  }

  @override
  String get pkQuantity => 'Quantity';

  @override
  String get obHubPackingLists => 'Packing lists';

  @override
  String get obHubBoxes => 'Cartons';

  @override
  String get ofPacking => 'Packing / packing list';

  @override
  String pkDetailRead(String sheet, int n) {
    return 'Detail sheet \"$sheet\": $n rows (put in the improved file as 明細, quantities checked)';
  }

  @override
  String get featMenuVisibility => 'What each user sees';

  @override
  String get featMenuVisibilityDesc =>
      'Choose which menus and prices the administrator, managers and users see';

  @override
  String get tierAdmin => 'Administrator';

  @override
  String get tierManager => 'Manager';

  @override
  String get tierUser => 'User';

  @override
  String userMgmtTier(String tier) {
    return 'Kind: $tier';
  }

  @override
  String get mvSaved => 'Saved';

  @override
  String get mvDefaults => 'Back to the defaults';

  @override
  String get mvHint =>
      'Only the menus ticked are shown to that kind of user. The administrator always sees everything. Being shown does not grant use: that is still the role\'s permission.';

  @override
  String get mvTierAdmin =>
      'Administrator: the system and company administrator roles (see everything, change this)';

  @override
  String get mvTierManager =>
      'Manager: warehouse manager, inventory controller, purchasing, sales';

  @override
  String get mvTierUser =>
      'User: everyone else (floor staff, receiving, inspection, put-away, picking, packing, shipping, viewing) — the floor\'s work only by default';

  @override
  String get mvContent => 'Content';

  @override
  String get mvPrices => 'Prices and amounts';

  @override
  String get mvPricesHint =>
      'Purchase prices in a product\'s page; prices and amounts in the outbound calendar and detail';

  @override
  String get umAdd => 'Add users';

  @override
  String get umAddHint =>
      'One person a line: the email and the kind (User / Manager / Administrator). Paste straight from a sheet. A line without a kind becomes a user.';

  @override
  String get umAddRoles =>
      'User: floor staff (receiving, inspection, put-away, picking, packing, shipping, stock adjustment); Manager: warehouse lead and the like; Administrator: everything and the settings. Every warehouse is assigned (change it later).';

  @override
  String umAddN(int n) {
    return 'Add $n';
  }

  @override
  String get umResultsTitle => 'Done';

  @override
  String get umCreated => 'Created';

  @override
  String get umExisting => 'Existed (roles added)';

  @override
  String get umResetDone => 'Set';

  @override
  String umFailed(String e) {
    return 'Failed: $e';
  }

  @override
  String get umPasswordOnce =>
      'Temporary passwords are shown only here. Copy them before closing and hand them over.';

  @override
  String get umAfterHint =>
      'They sign in with the email and the temporary password, then change it from the person icon at the bottom left. No mail is sent.';

  @override
  String get umCopy => 'Copy all';

  @override
  String get umCopied => 'Copied (email, kind, temporary password)';

  @override
  String get umClose => 'Close';

  @override
  String get umReset => 'Set the password (administrator)';

  @override
  String umResetQ(String email) {
    return 'Reissue the password of $email?';
  }

  @override
  String get umResetBody =>
      'Once set, the current password stops working. The new one is shown again next, to copy.';

  @override
  String get pwChange => 'Change password';

  @override
  String get pwNew => 'New password';

  @override
  String get pwAgain => 'Again';

  @override
  String get pwRule => '8 characters or more';

  @override
  String get pwTooShort => 'Use 8 characters or more';

  @override
  String get pwMismatch => 'The two do not match';

  @override
  String get pwChanged => 'Password changed';

  @override
  String umSetTitle(String email) {
    return 'Password of $email';
  }

  @override
  String get umSetHint =>
      'The current password is kept only in a form that cannot be turned back, so not even the administrator can see it. Set a new one in its place.';

  @override
  String get umSetOwn => 'Type one';

  @override
  String get umSetAuto => 'Make one up';

  @override
  String get umSetAutoHint =>
      'A 12-character temporary password is made (no look-alike characters).';

  @override
  String get umSetShow => 'Show';

  @override
  String get umSetHide => 'Hide';

  @override
  String get umSetSave => 'Set it';

  @override
  String get shUnplanned => 'Unplanned receipt';

  @override
  String shNoInvoice(String reason) {
    return 'No invoice: $reason';
  }

  @override
  String get shInvoiced => 'Invoiced';

  @override
  String get shWaitingInvoice => 'Waiting for the invoice';

  @override
  String get tbSource => 'Leaves from';

  @override
  String get tbDestination => 'Goes to';

  @override
  String get tbSwap => 'Swap';

  @override
  String get tbHint =>
      'Drag a product from the left (what the leaving warehouse holds) to the right, or press →. Or read a file (JAN or item no. and quantity) to fill it at once.';

  @override
  String get tbSearch => 'Search by name, maker, JAN or item no.';

  @override
  String get tbSourceEmpty => 'Nothing in stock here';

  @override
  String tbOnHand(int n) {
    return 'On hand $n';
  }

  @override
  String get tbMoveThis => 'Move this';

  @override
  String get tbDropHere => 'Drag products here';

  @override
  String tbSourcePanel(String name) {
    return 'From $name (stock)';
  }

  @override
  String tbDestinationPanel(String name, int lines, int qty) {
    return 'To $name: $lines products, $qty units';
  }

  @override
  String get tbFile => 'Read a file';

  @override
  String tbFileFailed(String e) {
    return 'Could not read the file: $e';
  }

  @override
  String get tbFileEmpty => 'No row with a JAN (or item no.) and a quantity';

  @override
  String tbFileRead(int n) {
    return '$n rows put in from the file';
  }

  @override
  String tbFileReadMissing(int n, int missing, String list) {
    return '$n rows put in; not found: $missing ($list)';
  }

  @override
  String tbOver(int n) {
    return 'More than the $n on hand';
  }

  @override
  String get tbRemove => 'Take off';

  @override
  String get tlAll => 'All';

  @override
  String get tlOpen => 'Being prepared';

  @override
  String get tlInTransit => 'In transit';

  @override
  String get tlDone => 'Done';

  @override
  String get tlClosed => 'Cancelled';

  @override
  String get tlSearch => 'Search number, warehouse, note';

  @override
  String get tlNone => 'None';

  @override
  String tlOutgoing(String name) {
    return 'Leaving $name';
  }

  @override
  String tlIncoming(String name) {
    return 'Coming to $name';
  }

  @override
  String get ofUndecided => 'Not decided';

  @override
  String get ofBackToUndecided => 'Back to not decided';

  @override
  String get ofMadeUndecided => 'The day is now not decided';

  @override
  String get ofSetDay => 'Set the planned day';

  @override
  String ofUndecidedTitle(int n) {
    return 'Shipping day not decided: $n';
  }

  @override
  String get ofUndecidedHint =>
      'Lists with no planned day yet. Click a row to open and edit it (rows, warehouse, destination…). Once the day is known, “Set the planned day” puts it on the calendar.';

  @override
  String ofUndecidedMore(int n) {
    return '$n more';
  }

  @override
  String get obHelpFile =>
      'Read the shipping list from sales (the Excel), match it with the stock and register it as planned (or ship now). Everyday shipping starts here.';

  @override
  String get obHelpProxy =>
      'Drop shipping and shipping on behalf of others: kept as a record, no stock moved.';

  @override
  String get obHelpCards =>
      'Each consignee with what export papers need (name, address, phone, tax number, port). Chosen when registering a list.';

  @override
  String get obHelpPacking =>
      'Packing a customer order into cartons and shipping it: each box\'s contents and weight, and its labels.';

  @override
  String get obHelpPackingLists =>
      'Packing lists kept: one uploaded is remade in the improved layout by the AI, the original kept beside it.';

  @override
  String get obHelpBoxes =>
      'Our cartons (S/M/L…): size, empty weight and load. Used by the box plan and the gross weight estimate.';

  @override
  String get obHelpProposal =>
      'Work out a shipment from the stock: what can go and how many.';

  @override
  String get sfHelpImport =>
      'Read a supplier\'s invoice or delivery note (Excel, PDF, photo) into products and stock.';

  @override
  String get sfHelpOrders =>
      'Each order\'s progress: received, inspected, paid, proof.';

  @override
  String get urHelpRegister =>
      'Goods that came without an order: register from the delivery note photo, check and put in stock on the spot.';

  @override
  String get urHelpWaiting =>
      'Unplanned receipts no invoice covers yet. One that will get none (a sample …) is closed without one.';

  @override
  String get wmHelpCalendar => 'Notes by day, seen again on a calendar.';

  @override
  String get wmHelpBoard => 'The board: what everyone should know, pinned.';

  @override
  String get adjHelpProducts =>
      'Choose a product and add or take away stock, with a reason (damaged, lost, found …).';

  @override
  String get adjHelpHistory =>
      'Adjustments made so far: when, who, how many, why.';

  @override
  String get ofCurrencyJudging =>
      'The AI is checking the price currency (円 or 元)…';

  @override
  String ofCurrencyFound(int cny, int all) {
    return 'Rows judged to be in 元: $cny of $all';
  }

  @override
  String ofCurrencyUnsure(int n) {
    return 'Not sure: $n';
  }

  @override
  String get ofFxLabel => '1 元 =';

  @override
  String get ofCurrencyAllJpy => 'All 円';

  @override
  String get ofCurrencyAllCny => 'All 元';

  @override
  String get ofCurrencyTapHint =>
      'Tap a price to switch 円 ⇄ 元. Each row\'s currency is kept, to put the profit and loss in one currency later.';

  @override
  String ofFxShown(String rate) {
    return '1 元 = $rate 円';
  }

  @override
  String ofSummaryNeed(int n, int rows) {
    return 'Short (to come in): $n ($rows rows)';
  }

  @override
  String ofNeedTag(int n) {
    return 'Short $n';
  }

  @override
  String ofFilterNeed(int n) {
    return 'Short $n';
  }

  @override
  String get ofProposalOpen => 'Open what to bring in';

  @override
  String get ofProposalDownload => 'What to bring in (Excel)';

  @override
  String get ofIncludeAll => 'Tick or untick every row shown';

  @override
  String get ofTableDownload => 'Save this table as Excel';

  @override
  String get ofTableDownloadHelp =>
      'The list as read, improved: what was found for each row (tick, state, action, stock, out, short) and formulas for the amount and weight. Rows typed in are included.';

  @override
  String get ofImprovedSuffix => 'checked';

  @override
  String sfPbNoJanRow(int row, String detail) {
    return 'Row $row: no JAN ($detail)';
  }

  @override
  String get sfLeftOutOpen => 'See beside the original and fix';

  @override
  String get sfLeftOutHint =>
      'Rows left out are still in the original file. Open it beside the reading with \"See beside the original and fix\" and add the JAN or quantity to take them in.';

  @override
  String sfDetailCode(String v) {
    return '品番 $v';
  }

  @override
  String sfDetailQty(String v) {
    return 'qty $v';
  }

  @override
  String get sfMarkedOriginal => 'The file with what was not read marked';

  @override
  String get sfMarkedHelp =>
      'The original file with the rows not read marked: in Excel / CSV the rows are filled red with the reason at the right; in a PDF they are framed in red (dashed where the AI placed them).';

  @override
  String get sfMarkedHeading => 'Why not taken in';

  @override
  String sfMarkedSaved(String name) {
    return 'Saved $name (rows not read filled red, the reason at the right)';
  }

  @override
  String sfMarkedPdfDone(int marked, int missing) {
    return '$marked rows framed in red. Rows that could not be placed: $missing';
  }

  @override
  String get sfMarking => 'Marking…';

  @override
  String get sfMarkedSuffix => 'not_read';

  @override
  String get ofOriginal => 'The file read';

  @override
  String get ofOriginalHide => 'Hide the original';

  @override
  String get ofOriginalShow => 'Show the original beside';

  @override
  String ofOriginalLegend(int n) {
    return 'Red: rows not matched to the library ($n)';
  }

  @override
  String get ofUndecidedBannerTitle => 'No planned day yet';

  @override
  String get ofUndecidedBannerBody =>
      'Setting the planned day puts it on the calendar; no stock moves. Once it has actually left, press “Shipped (take out of stock)”.';

  @override
  String get ofUndecidedConfirmNote =>
      'No planned day was set. Choose below the day it actually left (today to start with).';

  @override
  String get ofUndecidedButtonHint =>
      'No day yet. Tap to set one (it can also be set later).';

  @override
  String get ofStockZeroHint =>
      'Not a product of the library: none in stock, so all of the quantity is short (to come in).';

  @override
  String get ofColCanShip => 'From stock';

  @override
  String get ofPickWarehouse => 'Warehouse';

  @override
  String get ofPickWarehouseHint => 'Choose';

  @override
  String get ofNeedsWarehouseBody =>
      'Choose the warehouse it goes out of. The rows are then checked against its library and stock, and the list can be registered (the app is on \"all warehouses\").';

  @override
  String ofCurrencyButton(String what) {
    return 'Price currency: $what';
  }

  @override
  String get ofCurrencyAllUsd => 'All in dollars';

  @override
  String get ofCurrencyRowHint =>
      'To change one row, tap its price in the table (円 ⇄ 元).';

  @override
  String get ofCurrencyCellHint => 'Tap to switch 円 ⇄ 元';

  @override
  String get ofCurrencyTitle => 'Price currency';

  @override
  String get ofCurrencyAllRows => 'Every row in';

  @override
  String get ofCurrencyDone => 'Done';

  @override
  String get ofFxHint =>
      'With a rate, each price and the total show the other currency (≈) too.';

  @override
  String ofWarehouseFrom(String name) {
    return 'Ships from: $name';
  }

  @override
  String get ofWarehouseChange => 'Change warehouse';

  @override
  String get ofWarehouseChangeQ => 'Warehouse it ships from';

  @override
  String get ofWarehouseChangeBody =>
      'No stock has moved yet, so changing the warehouse moves nothing. When it is confirmed, the stock comes out of the warehouse chosen here.';

  @override
  String ofWarehouseChanged(String name) {
    return 'Now ships from $name';
  }

  @override
  String get ofWarehouseFixed =>
      'Already shipped: the warehouse stays. To change it, undo the shipment and register it again.';

  @override
  String get pkEstTitle => 'Gross weight estimate (for sea / air freight)';

  @override
  String get pkEstHint =>
      'The products by their weight and quantity, plus the cartons and the packing material. The real packing list is added as a file once it is packed.';

  @override
  String get pkEstProducts => 'Products';

  @override
  String pkEstUnknown(int n, int qty) {
    return 'Rows with no weight: $n (quantity $qty). They are added once the product library has their weight.';
  }

  @override
  String get pkEstCartonCount => 'Cartons';

  @override
  String get pkEstCartonKg => 'One empty carton';

  @override
  String get pkEstMaterialKg => 'Packing material (all)';

  @override
  String pkEstCartons(String n, String kg) {
    return 'Cartons $n × $kg kg';
  }

  @override
  String get pkEstMaterial => 'Packing material';

  @override
  String get pkEstTotal => 'Gross weight (estimate)';

  @override
  String get pkEstUndecided => 'not set';

  @override
  String get pkEstSave => 'Save estimate';

  @override
  String get pkEstSaved => 'Gross weight estimate saved';

  @override
  String get pkEstClear => 'Back to not set';

  @override
  String get pkEstSuggest => 'Suggest a carton count';

  @override
  String pkEstSuggested(int n) {
    return 'About $n cartons (from the case quantities and our cartons\' size and weight limit)';
  }

  @override
  String get pkEstUnsaved => 'Not saved yet';

  @override
  String get pkBoxesTitle => 'Boxes (checked on the floor, optional)';

  @override
  String get pkBoxesUndecided =>
      'Boxes: not set. Add the real packing list as a file once it is packed. Use “Plan the boxes” only to check each box on the floor.';

  @override
  String get pkBoxesClear => 'Put the boxes aside (back to not set)';

  @override
  String get pkBoxesClearQ => 'Put the boxes aside?';

  @override
  String pkBoxesClearBody(int n) {
    return 'The $n boxes are put aside and the boxes are not set again. The gross weight estimate stays.';
  }

  @override
  String get pkBoxesCleared => 'Boxes back to not set';

  @override
  String ofEstTotal(String kg) {
    return 'Gross weight estimate $kg kg';
  }

  @override
  String get obHubUndecided => 'No day yet';

  @override
  String get obHelpUndecided =>
      'Shipping lists and outside-stock shipments with no day yet: open one to change its warehouse, destination or gross weight estimate, or give it a day.';

  @override
  String ofUdTitle(int n) {
    return 'Shipments with no day yet: $n';
  }

  @override
  String get ofUdEmpty => 'No shipment is waiting for a day';

  @override
  String get ofUdAllWarehouses => 'All warehouses';

  @override
  String get ofUdKindAll => 'All';

  @override
  String get ofUdKindStock => 'Shipping lists';

  @override
  String get ofUdOpen => 'Open and edit';

  @override
  String ofUdCreated(String name, String at) {
    return 'registered by $name, $at';
  }

  @override
  String get ofPackingWeight => 'Packing / gross weight';

  @override
  String get ofUdPacking => 'Gross weight';

  @override
  String get ofConfirmCheck =>
      'I have checked that the goods left the warehouse';

  @override
  String ofConfirmEarly(String day) {
    return 'This is before the planned day ($day). Record it only if it really left early.';
  }

  @override
  String get ofStatusPlanned => 'Not left the warehouse yet';

  @override
  String ofStatusShipped(String day, String name, String at) {
    return 'Shipped $day (recorded by $name, $at)';
  }

  @override
  String get ofErrShipDayFuture =>
      'A shipment cannot be dated in the future: choose the day it actually left.';

  @override
  String ofKeptHint(int onHand, int kept) {
    return 'Of $onHand in stock, $kept is kept for planned shipments or orders already registered; what is left is shown.';
  }

  @override
  String ofKeptShort(int kept) {
    return 'kept $kept';
  }

  @override
  String ofAutoReady(String day) {
    return 'All is in stock. It is recorded as shipped automatically the day after $day, and stock goes down then. Until then these are kept for it.';
  }

  @override
  String get ofAutoUndecided =>
      'With no planned day it is never shipped automatically. These are kept for it.';

  @override
  String ofShortTitle(int n, int qty) {
    return '$n products are short ($qty in all). It is not shipped automatically until all is there.';
  }

  @override
  String ofShortHeld(String day) {
    return 'Its day ($day) has passed, but it was not shipped: stock is short. Wait for the goods or change the planned day.';
  }

  @override
  String ofShortRow(String name, int needed, int onHand, int kept, int short) {
    return '$name: needs $needed / in stock $onHand (kept by earlier plans $kept) / short $short';
  }

  @override
  String ofConfirmShortNote(int qty) {
    return 'Some products are short ($qty). Recorded now, what is missing stays as short.';
  }

  @override
  String ofStatusAutoShipped(String day, String at) {
    return 'Shipped $day (recorded automatically the next day, $at)';
  }

  @override
  String get ofBackToPlan => 'Back to planned (it has not left)';

  @override
  String get ofBackToPlanQ => 'Back to planned?';

  @override
  String get ofBackToPlanBody =>
      'Use this when it has not actually left. The stock comes back, it is planned again (no day yet) and kept again.';

  @override
  String ofBackToPlanDone(int n) {
    return 'Back to planned ($n back in stock)';
  }

  @override
  String get ofErrNotShipped => 'This shipment has not been shipped';

  @override
  String get ofOverdueBadge => 'Check';

  @override
  String get ofOverdueHint =>
      'Its day has passed and it has not shipped (stock short, or similar)';

  @override
  String get obHubShipments => 'Shipments';

  @override
  String get obHelpShipments =>
      'All shipments: pick a month or day on the calendar and narrow to shipped, planned (with a day) or no day yet. Click a row to open it and change its rows, warehouse, destination or gross weight estimate, or set its day.';

  @override
  String get shStateShipped => 'Shipped';

  @override
  String get shStatePlanned => 'Planned (with a day)';

  @override
  String get shStateUndecided => 'No day yet';

  @override
  String get shStateUndone => 'Taken back';

  @override
  String get shKindAll => 'Shipping lists and outside stock';

  @override
  String shUndecidedHeading(int n) {
    return 'No day yet: $n';
  }

  @override
  String shMonthHeading(String when, int n) {
    return 'Shipments in $when: $n';
  }

  @override
  String get shEmpty => 'No shipment matches';

  @override
  String get ofReplaceTitle => 'Replace by file';

  @override
  String get ofReplaceIntro =>
      'Read the new shipping list file: it replaces the rows of this list, after you have seen what changes (added, left out, changed in quantity).';

  @override
  String ofReplaceBanner(String name, int rows, int qty) {
    return 'Replacing: $name (now $rows rows, quantity $qty). Its destination card, warehouse, day and gross weight numbers stay.';
  }

  @override
  String get ofReplaceDo => 'Replace with these rows';

  @override
  String get ofReplaceQ => 'Replace the rows?';

  @override
  String ofReplaceSummary(int added, int removed, int changed) {
    return '$added added, $removed left out, $changed changed in quantity';
  }

  @override
  String get ofReplaceAdded => 'Added';

  @override
  String get ofReplaceRemoved => 'Left out';

  @override
  String get ofReplaceChanged => 'Quantity changed';

  @override
  String get ofReplaceKeeps =>
      'The rows there were are kept on record. キープ and shortages are worked out from the new rows; the products’ weight in the gross weight follows. Check the cartons and packing material in Packing / gross weight.';

  @override
  String get ofReplaced => 'The rows were replaced';

  @override
  String get ofEditLines => 'Change the rows';

  @override
  String get ofEditLinesDone => 'Done';

  @override
  String get ofEditHint =>
      'Changes are saved at once. Untick “Ship” and the row ships nothing and keeps nothing (it stays, to be ticked again). Tap a quantity to change it. The products’ weight in the gross weight follows; check the cartons and packing material in Packing / gross weight.';

  @override
  String get ofLineShip => 'Ship';

  @override
  String get ofAddLine => 'Add a product';

  @override
  String get ofAddLineTitle => 'Choose the product to add';

  @override
  String ofAddLineQty(String name) {
    return 'Quantity of $name';
  }

  @override
  String get ofLineEdited => 'Rows changed';

  @override
  String ofLineQtyTitle(int row) {
    return 'Quantity of row $row';
  }

  @override
  String get ofCurrencyEdit => 'Currency / rate';

  @override
  String get ofCurrencyEditTitle => 'Price currency and rate';

  @override
  String get ofCurrencyEditAll => 'Every row in this currency';

  @override
  String get ofCurrencyEditKeep => 'Keep each row’s currency';

  @override
  String get ofCurrencyEditRowHint =>
      'To change one row, open “Change the rows” and tap its price: 円 → 元 → \$ in turn.';

  @override
  String get ofCurrencySaved => 'Currency and rate saved';

  @override
  String get ofErrNotEditable =>
      'Shipped or taken back: its rows cannot be changed. Put it back to planned first.';

  @override
  String get obChooseFirst => 'Tick the products first';

  @override
  String get obCreateQ => 'Register as a planned shipment?';

  @override
  String obCreateBody(int n, int qty, String day) {
    return '$n products, $qty in all, planned for $day. The stock is kept and comes out when it is recorded as shipped.';
  }

  @override
  String obOverWarn(int n) {
    return '$n products are over what is free (shown as short)';
  }

  @override
  String obProposalName(String when) {
    return 'Proposal $when';
  }

  @override
  String obCreatedPlan(int n) {
    return '$n products registered as a planned shipment';
  }

  @override
  String get obCreatedPlanTitle => 'Registered as a planned shipment';

  @override
  String get obCreatedPlanBody =>
      'It is in 出荷手配 › 出庫 and on the calendar. Open it to change rows, choose the destination card, pack and weigh, or set the day.';

  @override
  String get obOpenPlan => 'Open the planned shipment';

  @override
  String obProposeChosen(int n) {
    return 'Fill the $n chosen';
  }

  @override
  String get obFillFree => 'All that is free';

  @override
  String get obChooseHint =>
      'Only the ticked products are filled. A product given a quantity by hand is ticked.';

  @override
  String get obMakerAll => 'All makers';

  @override
  String get obOnlyStock => 'In stock only';

  @override
  String obOnlySelected(int n) {
    return 'Chosen only ($n)';
  }

  @override
  String obCheckAllHint(int n) {
    return 'Tick or untick all $n shown (Shift-tick for a range)';
  }

  @override
  String get obNoProducts => 'No products in the library';

  @override
  String obStockKeepLine(int onHand, int kept, int free) {
    return 'In stock $onHand · kept $kept · free $free';
  }

  @override
  String get wlIntro =>
      'Wishes from customers downstream, or our own plans: each list with whose it is and by when, read from the customer\'s file or ticked from the library with quantities. The open lists add up by product in the summary, against the stock and what is kept.';

  @override
  String get wlTabLists => 'Lists';

  @override
  String get wlTabSummary => 'Summary';

  @override
  String wlShowClosed(int n) {
    return 'Show closed ($n)';
  }

  @override
  String get wlNoCustomer => '(no customer)';

  @override
  String get wlWantedNone => 'no date wanted';

  @override
  String get wlWantedBy => 'Wanted by (tap to set)';

  @override
  String wlWantedByIs(String date) {
    return 'Wanted by $date';
  }

  @override
  String get wlClosedBadge => 'closed';

  @override
  String get wlCustomer => 'Customer (downstream)';

  @override
  String get wlCustomerHint => 'Type a name or pick a destination card';

  @override
  String get wlCustomerCard => 'Pick a destination card';

  @override
  String get wlClose => 'Close';

  @override
  String get wlReopen => 'Open again';

  @override
  String get wlClosed => 'Closed (out of the summary)';

  @override
  String get wlReopened => 'Open again';

  @override
  String get wlSummaryIntro =>
      'The open lists added up by product, against the stock and what is kept (planned shipments and the like). Tap a product to see who wishes how many by when.';

  @override
  String wlShortOnly(int n) {
    return 'Short only ($n)';
  }

  @override
  String wlSummaryTotals(int items, int qty, int short) {
    return '$items products, $qty wished, $short short';
  }

  @override
  String get wlSummaryEmpty => 'No open wishes';

  @override
  String wlWanted(int n) {
    return 'wished $n';
  }

  @override
  String wlShort(int n) {
    return 'short $n';
  }

  @override
  String get wlEnough => 'enough in stock';

  @override
  String wlCustomers(int n) {
    return '$n customers';
  }

  @override
  String wlFirstWanted(String date) {
    return 'earliest $date';
  }

  @override
  String get wlTabFile => 'From a file';

  @override
  String get wlTabLibrary => 'From the library';

  @override
  String get wlFileIntro =>
      'Read the wish list a customer sent (Excel, CSV, PDF, image) as it is; PDFs and images are read by the AI. Rows are matched to the library by JAN or part number, and the ticked rows go into this list. Products not in the library go in as typed-in products. The file and the reading (Excel) are kept with the list. The list only records wishes: the library\'s stock does not change.';

  @override
  String get wlStFound => 'In the library';

  @override
  String get wlStNew => 'Not in the library (typed in)';

  @override
  String get wlStSeveral => 'Several match';

  @override
  String get wlStNoQty => 'No quantity';

  @override
  String wlFilterFound(int n) {
    return 'In the library $n';
  }

  @override
  String wlFilterNew(int n) {
    return 'Not in the library $n';
  }

  @override
  String wlFilterSeveral(int n) {
    return 'To choose $n';
  }

  @override
  String get wlMatchedCode => 'Matched by part number';

  @override
  String get wlMatchedPicked => 'Chosen by hand';

  @override
  String wlFileSummary(int rows, int items, int units, int fresh) {
    return '$rows rows read · $items items, $units units go in ($fresh not in the library)';
  }

  @override
  String wlOriginalLegend(int n) {
    return 'Red rows: not going into the list ($n)';
  }

  @override
  String wlSavedFile(String name) {
    return 'File read: $name';
  }

  @override
  String get wlSavedFileView => 'View the file';

  @override
  String get wlSavedFileDownload => 'Download';

  @override
  String get wlColWish => 'Wanted';

  @override
  String wlFileNotKept(String why) {
    return 'The file was not kept: $why';
  }

  @override
  String wlFileBadge(String name) {
    return 'File: $name';
  }

  @override
  String get menuMore => 'More';

  @override
  String get obModeFreePct => '% of free';

  @override
  String get obModeStockPct => '% of stock';

  @override
  String get obModeFixed => 'Same number';

  @override
  String get obModeAllFree => 'All free';

  @override
  String get obModeFreePctHint =>
      'A share of what is free to ship (stock − kept).';

  @override
  String get obModeStockPctHint =>
      'A share of the stock, never more than is free.';

  @override
  String get obModeFixedHint =>
      'The same number for each (up to what is free). For small lots.';

  @override
  String get obModeAllFreeHint => 'Everything free to ship.';

  @override
  String get obBulkQty => 'Units';

  @override
  String get obInclude => 'Add to outbound list';

  @override
  String get obExclude => 'Take off the outbound list';

  @override
  String get obOnlyInList => 'Only those on the outbound list';

  @override
  String obBulkApplied(int n, int units) {
    return '$n items on the outbound list ($units units). Quantities can be changed.';
  }

  @override
  String get rnTitle => 'Notes and files';

  @override
  String get rnHint => 'Write a note (a call, terms, anything noticed)';

  @override
  String get rnAttach => 'Attach files';

  @override
  String get rnAdd => 'Add note';

  @override
  String get rnEmpty => 'No notes yet';

  @override
  String get rnEdit => 'Edit';

  @override
  String get rnRemove => 'Remove note';

  @override
  String get rnRemoveQ => 'Remove this note? (Its files leave the list too.)';

  @override
  String get rnAddFile => 'Add files';

  @override
  String rnFileRemoveQ(String name) {
    return 'Remove $name?';
  }

  @override
  String rnPending(int n) {
    return '$n files to attach';
  }

  @override
  String get rnSaved => 'Note saved';

  @override
  String get rnNeedText => 'Write a note or choose files';

  @override
  String get rnNotSavedYet => 'Save first to add notes and files';

  @override
  String wlTabNotes(int n) {
    return 'Notes ($n)';
  }

  @override
  String wlNotesBadge(int n) {
    return 'Notes $n';
  }

  @override
  String get osTitle => 'Stock abroad';

  @override
  String get osIntro =>
      'By 出荷先カード: what we shipped there and the latest stock counts the destination (a partner or branch downstream) tells us. Choose the card when shipping, and the list is recorded here once it is shipped. Estimate = latest count + what we shipped after it. Kept apart from our own stock, which does not move.';

  @override
  String get osTabSites => 'By destination';

  @override
  String get osTabOverview => 'All destinations';

  @override
  String get osTabTransfers => 'Warehouses abroad (transfers)';

  @override
  String get osAddSite => 'Add destination';

  @override
  String get osEditSite => 'Edit site';

  @override
  String get osKindBranch => 'Our branch';

  @override
  String get osKindPartner => 'Partner';

  @override
  String get osName => 'Name';

  @override
  String get osCountry => 'Country';

  @override
  String get osCity => 'City';

  @override
  String get osContact => 'Contact';

  @override
  String get osNote => 'Note';

  @override
  String get osNameRequired => 'Enter a name';

  @override
  String get osNoSites => 'No sites yet. Start with “Add site”.';

  @override
  String get osNoStock => 'No count given yet';

  @override
  String osLatest(String date, int n, String units) {
    return 'As of $date · $n items, $units';
  }

  @override
  String get osArchive => 'Archive site';

  @override
  String get osUnarchive => 'Restore site';

  @override
  String get osShowArchived => 'Show archived';

  @override
  String get osArchivedBadge => 'Archived';

  @override
  String get osTabStock => 'Latest count';

  @override
  String get osTabImport => 'Read a count';

  @override
  String get osTabHistory => 'Counts given';

  @override
  String get osAsOf => 'Stock as of';

  @override
  String osAsOfIs(String date) {
    return 'Stock as of $date';
  }

  @override
  String get osImportIntro =>
      'Read the latest stock counts a destination (downstream) sent (Excel, CSV, PDF, photo). Excel and CSV are read by their columns (the AI judges headings it does not know); PDFs and photos by the AI. Check against the original on the left and register the ticked rows as a count. The file and the reading (Excel) are kept as evidence. Products not in the count are taken as 0.';

  @override
  String get osPick => 'Choose a file (Excel, CSV, PDF, photo)';

  @override
  String get osAiReading => 'The AI is reading…';

  @override
  String get osAiColumns => 'Judge columns by AI';

  @override
  String osAiColumnsDone(int n) {
    return 'The AI judged $n columns';
  }

  @override
  String get osReadByAi => 'Read by the AI';

  @override
  String get osReadBySheet => 'Read by columns';

  @override
  String osAiFailed(String why) {
    return 'The AI could not read it: $why';
  }

  @override
  String osRows(int n, int on, String units) {
    return '$n rows read · $on to register, $units in all';
  }

  @override
  String osRegister(int n) {
    return 'Register as a count ($n rows)';
  }

  @override
  String osRegistered(String site, int n) {
    return '$site: stock registered ($n rows)';
  }

  @override
  String get osOursBadge => 'In our library';

  @override
  String get osColName => 'Name';

  @override
  String get osColQty => 'Qty';

  @override
  String get osColSites => 'By site';

  @override
  String get osColTotal => 'Total';

  @override
  String get osSearch => 'Search name, JAN, code, maker';

  @override
  String get osOverviewEmpty => 'No site stock yet';

  @override
  String get osUndo => 'Take this file back';

  @override
  String osUndoQ(String date) {
    return 'Take back the file as of $date? (The one before it becomes this site’s stock again.)';
  }

  @override
  String get osUndone => 'Taken back';

  @override
  String get osNow => 'Stock now';

  @override
  String get osFileView => 'Original file';

  @override
  String get osQtyEdit => 'Change quantity';

  @override
  String get osSaved => 'Site saved';

  @override
  String get rdReadResult => 'Reading (Excel)';

  @override
  String get rdSuffix => 'reading';

  @override
  String get rdAiReading => 'The AI is reading the file…';

  @override
  String rdAiFailed(String why) {
    return 'The AI could not read it: $why';
  }

  @override
  String get rdByAi => 'Read by the AI (PDF, image)';

  @override
  String rdNotKept(String why) {
    return 'The reading was not kept as Excel: $why';
  }

  @override
  String get wlNoStockChange =>
      'This list only records wishes. The library’s stock and what is kept do not change (stock is shown for reference).';

  @override
  String get wlReadIncluded => 'In';

  @override
  String get osNoReport => 'No count yet';

  @override
  String get osDefaultBadge => 'Default';

  @override
  String osCardIs(String name) {
    return 'Card: $name';
  }

  @override
  String osShippedLine(int n, String units) {
    return 'Shipped $n times, $units';
  }

  @override
  String osLastShipped(String date) {
    return 'Last shipped $date';
  }

  @override
  String osEstimateLine(int n, String units) {
    return 'Estimate $n items, $units';
  }

  @override
  String get osTabEstimate => 'Estimate';

  @override
  String get osTabShipments => 'Shipments';

  @override
  String get osTabTrend => 'Trend';

  @override
  String get osColShippedTotal => 'Shipped';

  @override
  String get osColReported => 'Last count';

  @override
  String get osColSince => 'Shipped since';

  @override
  String get osColEstimate => 'Estimate';

  @override
  String get osEstimateHelp =>
      'Estimate = the latest count + what was shipped after its day (everything shipped, before any count). A product not in the count is taken as 0. What was shipped after the count includes goods still on the way.';

  @override
  String osEstimateTotal(int n, String units) {
    return '$n items, $units in all';
  }

  @override
  String get osNoShipments =>
      'Nothing shipped to this destination yet. Choose its card when shipping; the list is recorded here once it is shipped.';

  @override
  String osShipmentsTotal(int n, String units) {
    return '$n shipments, $units in all';
  }

  @override
  String get osOpenOutbound => 'Open';

  @override
  String get osByProduct => 'By product';

  @override
  String get osByMaker => 'By maker';

  @override
  String get osTrendEmpty => 'Nothing shipped or counted yet';

  @override
  String get osTrendHelp =>
      'A shipment adds to the stock; a count sets it. Between two counts, start + shipped − end is what was used (sold or used), spread over the months by day.';

  @override
  String get osTrendLegend =>
      'The line is the estimate; the orange dots are the days a count was given.';

  @override
  String osShippedOn(String name) {
    return 'Shipped: $name';
  }

  @override
  String osReportedOn(String name) {
    return 'Count: $name';
  }

  @override
  String get osPeriods => 'Used between counts';

  @override
  String get osPeriodsNone => 'Shown once a count is given';

  @override
  String get osPeriod => 'Period';

  @override
  String get osColStart => 'Start';

  @override
  String get osColShippedIn => 'Shipped';

  @override
  String get osColEnd => 'End (count)';

  @override
  String get osColUsed => 'Used';

  @override
  String get osColPerMonth => 'Per month';

  @override
  String get osMonthly => 'Used by month (by day)';

  @override
  String get themeMenu => 'Design';

  @override
  String get themeStyleHeader => 'Design';

  @override
  String get themeModeHeader => 'Brightness';

  @override
  String get themeNeutral => 'Simple';

  @override
  String get themeNeutralHint => 'Calm black and white (Neutral)';

  @override
  String get themeMatcha => 'Natural';

  @override
  String get themeMatchaHint => 'Matcha green and cream (Matcha)';

  @override
  String get themeStone => 'Business';

  @override
  String get themeStoneHint => 'Cool slate, tighter corners (Stone)';

  @override
  String get themeChocolate => 'Warm';

  @override
  String get themeChocolateHint =>
      'Brown and beige, serif headings (Chocolate)';

  @override
  String get themeY2k => 'Pop';

  @override
  String get themeY2kHint => 'Periwinkle page, square edges (Y2K)';

  @override
  String get themeModeSystem => 'Match device';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get ofErrCardRequired =>
      'No destination card is chosen. Choose one before shipping.';

  @override
  String get ofCardRequiredNote =>
      'Until a destination card is chosen, it cannot be marked shipped, and the nightly run passes it over.';

  @override
  String get ofConfirmCard => 'Destination card';

  @override
  String get ofConfirmCardNone => 'Not chosen (required to ship)';

  @override
  String get ofPostNeedsCard =>
      'Choose a destination card to ship (a planned list can have it chosen later).';

  @override
  String get ofCardRequiredHint => 'A destination card is required to ship';

  @override
  String get ofEditCardLabel => 'Ship to';

  @override
  String get ofNoCardTag => 'No destination card';

  @override
  String get pfTitle => 'Monthly profit (from every shipment)';

  @override
  String get pfHelp =>
      'For every shipped list (shipments outside stock included), what each line sold for (excl. tax) less the purchase price of the day, added up by month. The purchase price is the latest one on or before the shipping day from the purchase price history (invoices read in and prices entered by hand), else the first one after. Yuan are put in yen at the list\'s rate.';

  @override
  String pfPeriod(int n) {
    return '$n months';
  }

  @override
  String get pfMeasureProfit => 'Profit';

  @override
  String get pfMeasureRevenue => 'Sales';

  @override
  String get pfMeasureCost => 'Cost (purchase + fee + freight)';

  @override
  String get pfAllMakers => 'All makers';

  @override
  String get pfSearch => 'Filter by product (name, JAN)';

  @override
  String pfTotals(String revenue, String cost, String profit, String margin) {
    return 'Period total  sales $revenue  cost $cost  profit $profit  margin $margin';
  }

  @override
  String pfNoCost(int qty, String yen) {
    return '$qty pcs with no known purchase price (sales $yen) are left out of the profit. Enter a price in the product\'s purchase price history to count them.';
  }

  @override
  String pfNoPrice(int qty) {
    return '$qty pcs in a currency with no rate could not be put in yen and are left out of sales (set it under the list\'s currency and rate).';
  }

  @override
  String get pfColMonth => 'Month';

  @override
  String get pfColQty => 'Qty';

  @override
  String get pfColMargin => 'Margin';

  @override
  String get pfColNoCost => 'No cost';

  @override
  String get pfProducts => 'By product (period total, most profit first)';

  @override
  String get pfEmpty => 'Nothing has shipped in this period yet.';

  @override
  String get pfNoPermission =>
      'You cannot see purchase prices, so profit is not shown.';

  @override
  String pfTooltip(String month, String revenue, String cost, String profit) {
    return '$month\nSales $revenue\nCost $cost\nProfit $profit';
  }

  @override
  String pfShowMore(int n) {
    return '$n more products';
  }

  @override
  String rqErrReceiptPrice(String rows) {
    return 'Some rows have no purchase price (rows $rows). A receipt needs one (the system administrator can change this in Required items).';
  }

  @override
  String rqErrShipPrice(String rows) {
    return 'Some rows have no selling price (rows $rows). Each row needs one to ship. Add it under Edit contents.';
  }

  @override
  String get rqErrShipRate =>
      'Some rows are in yuan but no rate is set. Set it under Currency and rate.';

  @override
  String get featRequirements => 'Required items';

  @override
  String get featRequirementsDesc =>
      'See what each step needs, and let the system administrator relax some of it.';

  @override
  String get rqIntro =>
      'What each step needs before it goes through. Fixed items keep the system correct and cannot be turned off; the system administrator can turn off the ones with a switch. Turned off, a step goes through without that number, and the profit by month leaves those lines out.';

  @override
  String get rqOnlyAdmin => 'Only the system administrator can change these.';

  @override
  String get rqRequired => 'Required';

  @override
  String get rqOptional => 'Optional';

  @override
  String get rqFixed => 'Fixed';

  @override
  String get rqDefault => 'Default';

  @override
  String rqChanged(String name, String at) {
    return 'Changed by $name on $at';
  }

  @override
  String rqRelaxQ(String item) {
    return 'Make \"$item\" optional?';
  }

  @override
  String get rqRelaxBody =>
      'Steps will go through without it, and the profit by month will leave those lines out.';

  @override
  String get rqRelax => 'Make optional';

  @override
  String rqSaved(String item, String state) {
    return '\"$item\" is now $state';
  }

  @override
  String get rqOpReceipt => 'Receiving (supplier files, orders)';

  @override
  String get rqOpUnplanned => 'Unplanned receipts';

  @override
  String get rqOpInspection => 'Inspection';

  @override
  String get rqOpPlan => 'Planned shipments';

  @override
  String get rqOpShip => 'Shipping (marking shipped)';

  @override
  String get rqOpProxy => 'Shipments outside stock';

  @override
  String get rqOpAdjust => 'Stock adjustment, counts';

  @override
  String get rqReceiptPrice => 'Each row\'s purchase price';

  @override
  String get rqReceiptPriceHint =>
      'Excl. tax (else incl. tax, or amount ÷ qty). The cost in the profit by month.';

  @override
  String get rqShipPrice => 'Each row\'s selling price';

  @override
  String get rqShipPriceHint =>
      'The list\'s unit price (else amount). The sales in the profit by month. Checked when marked shipped and when a shipment outside stock is recorded.';

  @override
  String get rqShipRate => 'Rate for rows in yuan';

  @override
  String get rqShipRateHint =>
      'To put yuan in yen; set under the list\'s currency and rate.';

  @override
  String get rqShipCard => 'Destination card';

  @override
  String get rqShipCardHint =>
      'Where it went; used by overseas stock, packing lists and export papers.';

  @override
  String get rqFixedWarehouse => 'Warehouse';

  @override
  String get rqFixedJan => 'JAN (only library products enter or leave stock)';

  @override
  String get rqFixedQty => 'Quantity (0 or more)';

  @override
  String get rqFixedUnplannedPrice =>
      'The purchase price comes later, with the invoice it waits for';

  @override
  String get rqFixedInspect => 'Only what is marked inspected enters stock';

  @override
  String get rqFixedPlanDay => 'Planned day (may be undecided)';

  @override
  String get rqFixedShipCheck => 'The \"it has actually left\" tick';

  @override
  String get rqFixedShipDay => 'Shipping day today or earlier';

  @override
  String get rqFixedPrincipal =>
      'Shipping partner (shipped from another company\'s warehouse; our stock does not move)';

  @override
  String get rqFixedAdjustConfirm =>
      'Confirmed before it applies (cannot be undone)';

  @override
  String ofSkippedRows(int n, String rows) {
    return '$n rows not read (rows $rows): no quantity, JAN or item code (totals, subtotals, notes…)';
  }

  @override
  String get ofSkippedTip => 'What the rows not read said';

  @override
  String get ofNoHeading =>
      'No heading row was found on this sheet (headings such as JAN, item code, quantity are needed).';

  @override
  String get ofMissingQty => 'No quantity column was found.';

  @override
  String get ofMissingJanCode =>
      'Neither a JAN nor an item code column was found.';

  @override
  String get ofNotUsableTail =>
      'Set the columns by hand, or choose another sheet.';

  @override
  String get ofNoRowsUnder =>
      'There are no rows with a quantity, JAN or item code under the headings.';

  @override
  String ofFileError(String reason) {
    return 'This file could not be read: $reason';
  }

  @override
  String get ofFileErrorSheet =>
      'It could not be opened as .xlsx or .csv: it may be damaged or password-protected. Open it in Excel and save it again as .xlsx.';

  @override
  String ofUnpricedPlan(int n, String rows) {
    return '$n rows have no selling price (rows $rows): each needs one before it ships (required item).';
  }

  @override
  String ofUnpricedNow(int n, String rows) {
    return '$n rows have no selling price (rows $rows): they cannot ship or be recorded as they are (required item).';
  }

  @override
  String sfNoPriceRows(int n) {
    return '$n rows have no purchase price: they cannot go in as they are. Add a price column to the file, or the system administrator can make it optional in Required items.';
  }

  @override
  String sfNotItemsRows(int n, String rows) {
    return '$n rows are not products (rows $rows: branch names, addresses, blanks… left out)';
  }

  @override
  String rowLabel(int row, String text) {
    return 'Row $row  $text';
  }

  @override
  String get pfKindAll => 'All';

  @override
  String get pfKindStock => 'From our stock';

  @override
  String get pfKindProxy => 'Shipped by others';

  @override
  String get pfColBuy => 'Purchase cost';

  @override
  String get pfColFee => 'Shipping fee';

  @override
  String pfTotalsFee(String fee) {
    return '  shipping fee $fee (in the cost)';
  }

  @override
  String pfSplit(String stock, String proxy) {
    return 'Of which: from our stock $stock, shipped by others $proxy (after fees and freight)';
  }

  @override
  String pfTooltip2(
      String month, String revenue, String cost, String fee, String profit) {
    return '$month\nSales $revenue\nPurchase cost $cost\nShipping fee $fee\nProfit $profit';
  }

  @override
  String get prFee => 'Shipping fee (yen; optional)';

  @override
  String prFeeLabel(String fee) {
    return 'Shipping fee: $fee';
  }

  @override
  String get prFeeNone => 'Shipping fee: not entered';

  @override
  String get prFeeEdit => 'Enter fee';

  @override
  String get prFeeHint =>
      'What is paid to the other company for shipping; taken off as a cost in the profit by month (shared out by each row\'s sales).';

  @override
  String get prFeeSaved => 'Shipping fee saved';

  @override
  String get pfColFreight => 'Freight';

  @override
  String pfTotalsFreight(String freight) {
    return '  freight $freight (in the cost)';
  }

  @override
  String pfTooltip3(String month, String revenue, String cost, String fee,
      String freight, String profit) {
    return '$month\nSales $revenue\nPurchase cost $cost\nShipping fee $fee\nFreight $freight\nProfit $profit';
  }

  @override
  String ocFreightLabel(String amount) {
    return 'Freight: $amount';
  }

  @override
  String get ocFreightNone => 'Freight: not entered';

  @override
  String get ocEdit => 'Amount & evidence';

  @override
  String get ocFreightField => 'Freight (yen, before tax)';

  @override
  String get ocFeeField => 'Shipping fee (yen, before tax)';

  @override
  String get ocFreightHint =>
      'What shipping costs, paid to the carrier (before tax). Taken off as a cost in the profit by month (shared out by each row\'s sales). It can be changed until the list is shipped; when the bill comes, correct the amount and attach it.';

  @override
  String get ocEvidence => 'Evidence (bills, quotes …)';

  @override
  String get ocEvidenceNone => 'No evidence yet';

  @override
  String get ocAddFile => 'Add a file';

  @override
  String get ocOpen => 'Open';

  @override
  String get ocDownload => 'Download';

  @override
  String get ocRead => 'Read the amount';

  @override
  String get ocRemove => 'Remove';

  @override
  String get ocRemoveConfirm =>
      'Take this evidence off? (The file stays on record.)';

  @override
  String get ocReading => 'Reading the amount…';

  @override
  String ocReadDone(String subtotal, String total, String used) {
    return 'Read: before tax $subtotal / with tax $total. Filled in $used; check it and save.';
  }

  @override
  String get ocUsedSubtotal => 'the amount before tax';

  @override
  String get ocUsedTotal => 'the amount with tax (none before tax was found)';

  @override
  String get ocReadNone => 'No amount could be read; please type it.';

  @override
  String get ocLocked =>
      'The list is shipped: only a system admin can change its costs and evidence.';

  @override
  String get ocAdminAfterShip =>
      'Already shipped: you change it as a system admin (it is recorded).';

  @override
  String get ocSaved => 'Saved';

  @override
  String ocUploaded(String name) {
    return '$name added as evidence';
  }

  @override
  String ocFiles(int count) {
    return '$count evidence files';
  }

  @override
  String get ocErrNegative => 'The amount cannot be negative';

  @override
  String get ocFreightImport => 'Freight (yen, before tax; optional)';

  @override
  String get ocFreightImportHint =>
      'An estimate is fine. It can be corrected in the detail until the list is shipped; when the bill comes, correct it and attach the bill.';

  @override
  String get ocCosts => 'Costs';

  @override
  String get pfMonth => 'Month';

  @override
  String get pfAllMonths => 'All months';

  @override
  String pfMonthChip(String month) {
    return 'Showing $month only';
  }

  @override
  String pfTotalsMonth(
      String month, String revenue, String cost, String profit, String margin) {
    return '$month total  sales $revenue  cost $cost  profit $profit  margin $margin';
  }

  @override
  String get pfMonthHint =>
      'Click a bar or a month in the table to show that month only (click again to go back)';

  @override
  String get pfZeroProfit =>
      'No shipment has a known purchase price yet, so the profit bars stay at 0. Switch to \"Sales\" to see each month’s sales.';

  @override
  String get groupAdministration => 'Administration';

  @override
  String get groupAdminOnly => 'System admin only';

  @override
  String get groupAdminOnlyHint =>
      'Only the system administrator sees and uses this category';

  @override
  String get mvAdminOnly => 'System admin only (fixed)';

  @override
  String get reportMonth => 'Month';

  @override
  String get reportMonthAny => 'No month (pick dates)';

  @override
  String get reportColumnFilter => 'Filter by column';

  @override
  String get reportFilterAll => 'Select all';

  @override
  String get reportFilterNone => 'Clear all';

  @override
  String get reportFilterSearch => 'Search values';

  @override
  String get reportFilterApply => 'Apply';

  @override
  String get reportFilterReset => 'Clear filters';

  @override
  String reportFiltered(int shown, int all) {
    return '$shown of $all rows (filtered by column)';
  }

  @override
  String get reportExcel => 'Download Excel';

  @override
  String get reportPdf => 'Download PDF';

  @override
  String get reportPdfMaking => 'Making the PDF…';

  @override
  String reportFileSaved(String name) {
    return 'Saved $name';
  }

  @override
  String reportDocTitle(String source) {
    return '$source report';
  }

  @override
  String reportCondPeriod(String from, String to) {
    return 'Period: $from – $to';
  }

  @override
  String reportCondItem(String label, String value) {
    return '$label: $value';
  }

  @override
  String reportCondColumn(String column, String values) {
    return 'Filter ($column): $values';
  }

  @override
  String get reportPreviewHint =>
      'Shown as A4 landscape pages; the PDF is laid out the same way.';

  @override
  String reportPageOf(int page, int pages) {
    return '$page / $pages';
  }

  @override
  String get reportTotal => 'Total';

  @override
  String reportMadeAt(String when) {
    return 'Made $when';
  }

  @override
  String reportCount(int count) {
    return '$count rows';
  }

  @override
  String get featWorkLog => 'Receipts & shipments';

  @override
  String get featWorkLogDesc =>
      'Each month’s receipts, shipments and memos, as A4 Excel and PDF';

  @override
  String wlDocTitle(String month) {
    return 'Receipts & shipments $month';
  }

  @override
  String get wlKinds => 'Kinds';

  @override
  String get wlKindReceipt => 'Receipt';

  @override
  String get wlKindUnplanned => 'Unplanned receipt';

  @override
  String get wlKindOutbound => 'Shipment';

  @override
  String get wlKindProxy => 'Shipped by others';

  @override
  String get wlKindMemo => 'Memo / instruction';

  @override
  String get wlAmounts => 'Include amounts';

  @override
  String get wlAmountsHint =>
      'For records and memoranda given outside the company, leaving amounts out is recommended (they are in the accounting screens)';

  @override
  String wlSummary(int r, int o, int p, int m) {
    return 'Receipts $r, shipments $o, shipped by others $p, memos $m';
  }

  @override
  String get wlColDay => 'Date';

  @override
  String get wlColKind => 'Kind';

  @override
  String get wlColWarehouse => 'Warehouse';

  @override
  String get wlColPartner => 'Supplier / ship-to';

  @override
  String get wlColFile => 'File';

  @override
  String get wlColLines => 'Lines';

  @override
  String get wlColQty => 'Qty';

  @override
  String get wlColStatus => 'Status';

  @override
  String get wlColBy => 'By';

  @override
  String get wlColNote => 'Memo / instructions';

  @override
  String get wlColAmount => 'Amount';

  @override
  String get wlStAwaiting => 'Awaiting inspection';

  @override
  String get wlStDone => 'In stock';

  @override
  String get wlStPlanned => 'Planned';

  @override
  String get wlStShipped => 'Shipped';

  @override
  String get wlStRecorded => 'Shipped (recorded)';

  @override
  String wlCartons(int n) {
    return '$n cartons';
  }

  @override
  String wlFee(String v) {
    return 'fee $v';
  }

  @override
  String wlFreight(String v) {
    return 'freight $v';
  }

  @override
  String wlDocDay(String d) {
    return 'document dated $d';
  }

  @override
  String get wlEmpty => 'No work recorded this month';

  @override
  String get wlNoKinds => 'Pick at least one kind';

  @override
  String wkShort(int n) {
    return 'short $n';
  }

  @override
  String rpLast(int n) {
    return 'Last $n months';
  }

  @override
  String get rpMonths => 'Choose months (from – to)…';

  @override
  String get rpDays => 'Choose days…';

  @override
  String get rpPeriod => 'Period';

  @override
  String get rpAll => 'All time';

  @override
  String get rpClear => 'Reset the period';

  @override
  String get rpFromMonth => 'From';

  @override
  String get rpToMonth => 'To';

  @override
  String get rpApply => 'Apply';

  @override
  String get rpMore => 'More conditions';

  @override
  String get rpConditions => 'Filters (status, JAN, category)…';

  @override
  String get rhTabHistory => 'Stock movements';

  @override
  String get rhTabActivity => 'Receipts & shipments';

  @override
  String get rhHelpHistory =>
      'Each product’s movements: when, where and how many. The audit log and the product list can be chosen too';

  @override
  String get rhHelpActivity =>
      'Receipts by supplier, shipments by destination and the warehouse memos, month by month — for monthly reports and memoranda';

  @override
  String get reportSourceHelpStockMovements =>
      'Every change in stock (in, out, adjustment, transfer, count): per product, when, where, before and after. The history used most';

  @override
  String get reportSourceHelpInspections =>
      'Inspection records (delivered, passed and failed quantities)';

  @override
  String get reportSourceHelpTransfers =>
      'Transfers from one warehouse to another, and where each stands';

  @override
  String get reportSourceHelpShipments =>
      'Shipment orders (the earlier way). Lists shipped from a shipping file are in 入出庫履歴 and 入出荷実績';

  @override
  String get reportSourceHelpPurchaseOrders =>
      'Purchase orders. Receipts read from a supplier’s file are in 入出荷実績';

  @override
  String get reportSourceHelpSalesOrders =>
      'Sales orders received, and where each stands';

  @override
  String get reportSourceHelpWorkOrders =>
      'Work orders (kitting and the like), and where each stands';

  @override
  String get reportSourceHelpAuditLog => 'Who did what, and when';

  @override
  String get reportSourceHelpProducts =>
      'Products registered in the period (JAN, name, category, status)';

  @override
  String get reportSourcesNone => 'Pick at least one kind of data';

  @override
  String get reportSaveHint =>
      'Keeps this choice of data, warehouse, period and filters under a name, to run again with one click on the latest data. Unlike a download, it keeps the conditions, not the contents';

  @override
  String get umTierPick => 'Tier';

  @override
  String get umTierHelpAdmin =>
      'Administrator: everything, users and settings included';

  @override
  String get umTierHelpManager =>
      'Manager (warehouse lead and the like): receipts, shipments, stock, products, partners, reports';

  @override
  String get umTierHelpUser =>
      'User (floor staff): receiving, inspection, put-away, picking, packing, shipping, adjustments';

  @override
  String get umTierConfirm => 'Change the tier?';

  @override
  String umTierConfirmBody(String name, String from, String to) {
    return '$name goes from $from to $to; the menus and what they may do change.';
  }

  @override
  String get umTierChange => 'Change';

  @override
  String umTierChanged(String name, String to) {
    return '$name is now $to';
  }

  @override
  String get umTierSelf =>
      'You cannot change your own tier (so the system always has an administrator)';

  @override
  String get umErrSelfAdmin =>
      'You cannot take away your own system administrator rights';

  @override
  String get umErrLastAdmin => 'This would leave no system administrator';

  @override
  String get umTierNone => 'Not set';

  @override
  String get lgClassCode => 'Class code';

  @override
  String get ccBulkTitle => 'Set class codes';

  @override
  String get ccBulkIntro =>
      'The supplier\'s code for a group of goods (HL, BL …), set on the lines you tick. Applying it empty takes the code off those lines.';

  @override
  String get ccInvalid => 'Up to 6 letters (and digits)';

  @override
  String get ccSearch => 'Filter by name, JAN or code';

  @override
  String get ccPickEmpty => 'Empty ones only';

  @override
  String ccApply(int n) {
    return 'Set on $n lines';
  }

  @override
  String ccClear(int n) {
    return 'Take off $n lines';
  }

  @override
  String ccSaved(int n) {
    return 'Class code saved on $n lines';
  }

  @override
  String get reportFilterNote => 'Upload memo';

  @override
  String get reportPick => 'Pick from the list';

  @override
  String get reportOnlyMovements => 'Applies to 入出庫履歴 only';

  @override
  String get reportNoteHelp =>
      'Words of the memo written when the file was taken in (入出庫履歴 only)';

  @override
  String get pcTitle => 'Product categories';

  @override
  String get pcIntro =>
      'Products sorted from broad to narrow, as in 文房具 > 筆記具 > ボールペン > 油性, as deep as needed. When a file is taken in and checked, the AI adds the category along with the name and weight. The AI never overwrites a category a person set.';

  @override
  String get pcClassify => 'Classify products with no category';

  @override
  String pcClassifying(int done, int total) {
    return 'Classifying $done/$total';
  }

  @override
  String pcClassified(int n, int total) {
    return 'Categories set on $n of $total';
  }

  @override
  String get pcNothingToDo => 'Every product has a category';

  @override
  String get pcRename => 'Rename';

  @override
  String get pcNodeName => 'Category name';

  @override
  String get pcEmpty =>
      'No categories yet. The AI sorts products after a file is checked, or with the button above.';

  @override
  String pcCount(int n) {
    return '$n';
  }

  @override
  String get pcPathHint =>
      'Broad > narrower > narrowest (split by >, any depth)';

  @override
  String pcCategorizing(int done, int total) {
    return 'Categorising $done/$total';
  }

  @override
  String get saTab => 'Supplier answers';

  @override
  String get saTabHelp =>
      'Where the answers suppliers send back — what they can supply, how many and by when — are kept as files with a memo';

  @override
  String get saIntro =>
      'Answers from suppliers (stock, lead times, quotes) kept as files with a memo: opened on the spot, downloaded again later, tied to the wish list they answer.';

  @override
  String get saAdd => 'Add an answer';

  @override
  String get saEdit => 'Edit the answer';

  @override
  String get saSupplier => 'Supplier';

  @override
  String get saAnsweredOn => 'Answered on';

  @override
  String saAnsweredAt(String day) {
    return 'Answered $day';
  }

  @override
  String get saRequest => 'Wish list it answers';

  @override
  String get saNoRequest => 'None';

  @override
  String get saTitleField => 'Subject';

  @override
  String get saNote => 'Memo (what was answered: quantities, dates …)';

  @override
  String get saPickFiles => 'Choose files';

  @override
  String get saNeedSupplier => 'Enter the supplier';

  @override
  String get saSaved => 'Answer saved';

  @override
  String saRemoveQ(String name) {
    return 'Remove the answer from $name?';
  }

  @override
  String saFileRemoveQ(String name) {
    return 'Take $name off?';
  }

  @override
  String get saSearch => 'Filter by supplier, subject, memo or file';

  @override
  String get saEmpty =>
      'No answers yet. Add the files suppliers sent with “Add an answer”.';

  @override
  String get saNoMatch => 'No answer matches';

  @override
  String get saView => 'Open to view';

  @override
  String get saDownload => 'Download';

  @override
  String get saNoFiles => 'No files';

  @override
  String ntFlagJanByCode(String source) {
    return 'JAN found from the 品番 ($source); check it against the original';
  }

  @override
  String get ntJanFromLibrary => 'product library';

  @override
  String get ntJanFromSupplier => 'the supplier\'s code';

  @override
  String get ntJanFromCatalog => 'maker catalog';

  @override
  String get ntJanFromHistory => 'an earlier file a person checked';

  @override
  String get ntJanFromWeb => 'the AI\'s web search';

  @override
  String sfJanOnWeb(int done, int total) {
    return 'The AI is looking up JANs the invoice does not print $done/$total';
  }

  @override
  String get jsbWeb => 'AI';

  @override
  String get jsbLibrary => 'Library';

  @override
  String get jsbSupplier => 'Supplier';

  @override
  String get jsbHistory => 'Earlier';

  @override
  String get jsbCatalog => 'Catalog';

  @override
  String get featReadingAudit => 'Reading audit';

  @override
  String get featReadingAuditDesc =>
      'The files read in ordering, unplanned arrivals and shipping, with what could not be read, was misread or had several readings (save as Markdown, remove).';

  @override
  String get raIntro =>
      'A list of the files read in ordering, unplanned arrivals and shipping. For each file it records the items that could not be read, misreadings (what a person corrected), places with several possible readings, and what the system\'s own remedies covered (with the remedy) or could not. Kept on the server, so other PCs and browsers see it too. It is for development and improvement, and is not connected to product or stock data.';

  @override
  String get raEmpty =>
      'Nothing recorded yet. Files whose reading runs into trouble are listed here.';

  @override
  String get raSaveAll => 'Save shown as Markdown';

  @override
  String get raSaveOne => 'Save as Markdown';

  @override
  String get raCopy => 'Copy text';

  @override
  String get raCopied => 'Copied';

  @override
  String raSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String get raRemoveOne => 'Remove';

  @override
  String get raAllScreens => 'All screens';

  @override
  String get raAllKinds => 'All kinds';

  @override
  String raShown(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get raScreenStock => 'Ordering (file import)';

  @override
  String get raScreenUnplanned => 'Unplanned arrival';

  @override
  String get raScreenOutbound => 'Shipping (file import)';

  @override
  String get raByAi => 'Read by the AI (PDF, image …)';

  @override
  String get raBySheet => 'Read as a sheet (Excel, CSV)';

  @override
  String get raKindMissing => 'Not read';

  @override
  String get raKindMisread => 'Misread';

  @override
  String get raKindAmbiguous => 'Several readings';

  @override
  String get raKindRemedied => 'Covered';

  @override
  String get raKindUnresolved => 'Not covered';

  @override
  String get raKindDoubt => 'To check';

  @override
  String raKindCount(String kind, int count) {
    return '$kind $count';
  }

  @override
  String raLine(int no) {
    return 'Row $no';
  }

  @override
  String raRemedy(String text) {
    return '→ Remedy: $text';
  }

  @override
  String get raFieldHeading => 'Heading';

  @override
  String get raFieldRows => 'Row split';

  @override
  String get raFieldLine => 'Row';

  @override
  String get raFieldFile => 'Whole file';

  @override
  String get raEmptyValue => '(empty)';

  @override
  String raRemedyJanByCode(String source, String jan) {
    return 'JAN found by the product code in $source ($jan)';
  }

  @override
  String raRemedyJanRestored(String jan) {
    return 'Restored a broken JAN (exponent notation …) to its digits ($jan)';
  }

  @override
  String raRemedyQtyFromAmount(String qty) {
    return 'Quantity worked out as amount ÷ unit price ($qty)';
  }

  @override
  String raRemedyQtyFromCases(String qty) {
    return 'Quantity worked out as cases × per case ($qty)';
  }

  @override
  String get raJanNotPrinted => 'The document does not print a JAN';

  @override
  String raHumanFilled(String value) {
    return 'A person entered \"$value\"';
  }

  @override
  String raCandidates(String read, String other) {
    return 'Read \"$read\" / other reading \"$other\"';
  }

  @override
  String raReadAs(String value) {
    return 'Read \"$value\"';
  }

  @override
  String raRemovedRow(String text) {
    return 'A person took this row out (read: $text)';
  }

  @override
  String get raNotRead => 'Not read: left empty';

  @override
  String raHumanCleared(String read) {
    return 'A person cleared \"$read\"';
  }

  @override
  String raCorrected(String read, String fixed) {
    return 'Read \"$read\" → corrected to \"$fixed\"';
  }

  @override
  String raLeftNoJan(String value) {
    return 'Left out: still no JAN (read: $value)';
  }

  @override
  String raLeftBadQuantity(String value) {
    return 'Left out: quantity still unreadable (read: $value)';
  }

  @override
  String raAddedRow(String text) {
    return 'A row the reading missed, added by a person ($text)';
  }

  @override
  String raHeadingUnknown(String heading) {
    return 'A heading the app does not know: \"$heading\"';
  }

  @override
  String raHeadingNotPlaced(String heading) {
    return 'Could not tell what the heading \"$heading\" means; the column was not read';
  }

  @override
  String raNotReadAtAll(String reason) {
    return 'Could not be read: $reason';
  }

  @override
  String raNoColumn(String column) {
    return 'No \"$column\" column found';
  }

  @override
  String get raJanHeadingMissing => 'No JAN heading found';

  @override
  String raJanColumnGuessed(String column) {
    return 'JAN column guessed from what it holds (column $column)';
  }

  @override
  String raSkippedRow(String text) {
    return 'Row not read (no quantity, JAN or product code): $text';
  }

  @override
  String raJanInvalid(String raw) {
    return 'The JAN cell \"$raw\" does not read as a JAN';
  }

  @override
  String raFoundByCode(String code) {
    return 'Product found by its code \"$code\"';
  }

  @override
  String raNoJanNoCode(String code) {
    return 'No JAN, and no product has the code \"$code\"';
  }

  @override
  String raSeveralProducts(String code) {
    return 'Several products have the code \"$code\"';
  }

  @override
  String get raMdDate => 'Date';

  @override
  String get raMdScreen => 'Screen';

  @override
  String get raMdReadBy => 'Read by';

  @override
  String get raMdSupplier => 'Supplier';

  @override
  String get raMdLines => 'Rows read';

  @override
  String get raMdIssues => 'Findings';

  @override
  String get raMdRemedy => 'Remedy';

  @override
  String raMdAllTitle(int count) {
    return 'Reading audit ($count)';
  }

  @override
  String get raMdExported => 'Exported';

  @override
  String get raRemoveShown => 'Remove shown';

  @override
  String get raRemoveTitle => 'Remove records';

  @override
  String raRemoveShownConfirm(int count) {
    return 'Erase the $count records shown and the files read for good? This cannot be undone.';
  }

  @override
  String get raRemoveConfirm =>
      'Erase this record and the file read for good? This cannot be undone.';

  @override
  String raRemoved(int count) {
    return 'Removed $count';
  }

  @override
  String get raOpenFile => 'Original file';

  @override
  String raBy(String name) {
    return 'Read by $name';
  }

  @override
  String get raSearchHint => 'Search by file name or supplier';

  @override
  String get ccInFile => 'Codes in this file';

  @override
  String get ccUsedBefore => 'Codes registered before';

  @override
  String raNotVerified(int count) {
    return 'The AI\'s check reading (the second) could not be done: $count rows were read only once (a long file ran out of time, or the AI\'s daily limit)';
  }

  @override
  String get raPickAll => 'Select all shown';

  @override
  String get raPickNone => 'Clear selection';

  @override
  String raPicked(int count) {
    return '$count selected';
  }

  @override
  String get raSavePicked => 'Save selected as Markdown';

  @override
  String get raRemovePicked => 'Remove selected';

  @override
  String raRemovePickedConfirm(int count) {
    return 'Erase the $count selected records and the files read for good? This cannot be undone.';
  }

  @override
  String get raRemoveOld => 'Remove old records';

  @override
  String raOlderThan(int days, int count) {
    return 'Older than $days days ($count)';
  }

  @override
  String raRemoveOldConfirm(int days, int count) {
    return 'Erase the $count records older than $days days and the files read for good? This cannot be undone.';
  }

  @override
  String get featErrorLog => 'Error log';

  @override
  String get featErrorLogDesc =>
      'Errors that happened in the system — failed requests, screens that could not be drawn, unexpected errors — kept to look into, save and remove.';

  @override
  String get elIntro =>
      'Errors in the app are kept automatically, with who met them, the screen and the time. The same error from the same person within ten minutes is counted on one entry. Nothing is kept before sign-in.';

  @override
  String get elEmpty => 'No errors were recorded in this period.';

  @override
  String get elKindApi => 'Request';

  @override
  String get elKindFlutter => 'Screen';

  @override
  String get elKindUncaught => 'Unexpected';

  @override
  String get elAllKinds => 'All kinds';

  @override
  String elDays(int days) {
    return 'Last $days days';
  }

  @override
  String get elAllDays => 'All time';

  @override
  String get elSearchHint => 'Search by text, screen or person';

  @override
  String elShown(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String elTimes(int count) {
    return '$count times';
  }

  @override
  String get elRequest => 'Request';

  @override
  String get elPlace => 'Screen';

  @override
  String get elClient => 'Device';

  @override
  String get elFirstAt => 'First';

  @override
  String get elDetail => 'Details';

  @override
  String get elCopy => 'Copy text';

  @override
  String get elCopied => 'Copied';

  @override
  String get elSaveShown => 'Save shown as Markdown';

  @override
  String get elSavePicked => 'Save selected as Markdown';

  @override
  String elSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String get elPickAll => 'Select all shown';

  @override
  String get elPickNone => 'Clear selection';

  @override
  String elPicked(int count) {
    return '$count selected';
  }

  @override
  String get elRemove => 'Remove';

  @override
  String get elRemovePicked => 'Remove selected';

  @override
  String get elRemoveShown => 'Remove shown';

  @override
  String get elRemoveOld => 'Remove old errors';

  @override
  String elOlderThan(int days) {
    return 'Older than $days days';
  }

  @override
  String get elRemoveTitle => 'Remove errors';

  @override
  String elRemoveConfirm(int count) {
    return 'Erase $count errors for good? This cannot be undone.';
  }

  @override
  String elRemoveOldConfirm(int days) {
    return 'Erase every error older than $days days for good? This cannot be undone.';
  }

  @override
  String elRemoved(int count) {
    return 'Removed $count';
  }

  @override
  String elMdTitle(int count) {
    return 'Error log ($count)';
  }

  @override
  String get elMdExported => 'Exported';

  @override
  String get caErase => 'Erase for good';

  @override
  String caEraseTitle(String name) {
    return 'Erase $name for good';
  }

  @override
  String get caEraseConfirm =>
      'This partner will be erased for good. This cannot be undone.';

  @override
  String caEraseDetached(String list) {
    return 'These keep themselves without it: $list';
  }

  @override
  String caEraseWith(String list) {
    return 'Erased with it: $list';
  }

  @override
  String caInUse(String list) {
    return 'It cannot be erased while these use it: $list. Switch it off instead when it is no longer used.';
  }

  @override
  String get caPlaceholder =>
      '「未確認（要手動確認）」 is the system\'s own and cannot be erased.';

  @override
  String caErased(String name) {
    return '$name was erased';
  }

  @override
  String caCount(String label, int count) {
    return '$label $count';
  }

  @override
  String get caAdminOnly =>
      'Only the system administrator adds, changes and erases partners.';

  @override
  String get caSupplierAdd => 'Add supplier';

  @override
  String get caEdit => 'Edit';

  @override
  String get caTDeliveryPlans => 'Delivery plans';

  @override
  String get caTDeliveryReconciliations => 'Delivery checks';

  @override
  String get caTShipmentPlans => 'Shipments';

  @override
  String get caTPurchaseOrders => 'Purchase orders';

  @override
  String get caTSalesOrders => 'Sales orders';

  @override
  String get caTLots => 'Lots';

  @override
  String get caTSupplierInvoices => 'Invoices';

  @override
  String get caTMasterImports => 'Imports';

  @override
  String get caTImportDocuments => 'Documents';

  @override
  String get caTPurchaseRequests => 'Wish lists';

  @override
  String get caTShipDestinations => 'Destinations';

  @override
  String get caTOutboundFileLines => 'Shipping list rows';

  @override
  String get caTWarehouseProducts => 'Preferred supplier of products';

  @override
  String get caTSupplierProductNames => 'Supplier product names';

  @override
  String get caTPriceBookTerms => 'Price book terms';

  @override
  String get caTPurchasePriceEntries => 'Purchase price history';

  @override
  String get caTColumnAliases => 'Learned headings';

  @override
  String get caTNotationDialects => 'Learned writings';

  @override
  String get caTPartnerVendorCodes => 'Their supplier codes';

  @override
  String caOsEraseConfirm(int imports, int shipments, int notes) {
    return 'This overseas card will be erased for good, with its $imports stock reports, $shipments shipment records, $notes notes and their files. This cannot be undone. The destination card itself stays; shipping to it again makes a new one.';
  }

  @override
  String get caOsSetDefault => 'Make default';

  @override
  String get caOsUnsetDefault => 'Clear default';

  @override
  String caOsDefaultSet(String name) {
    return '$name is now the default';
  }

  @override
  String get caOsManagersOnly =>
      'Administrators and managers add, change, erase and set the default of these cards.';

  @override
  String get auditEventPartnerErased => 'Partner erased';

  @override
  String get auditEventOverseasSiteErased => 'Overseas card erased';

  @override
  String get auditEventSystemReset => 'System reset';

  @override
  String get auditTabLog => 'Actions';

  @override
  String get elKindRefused => 'Refused';

  @override
  String get caSystemOwned => 'The system\'s own (cannot be erased)';

  @override
  String get irTitle => 'Registration number check';

  @override
  String irRegistered(String name) {
    return 'Registered with the NTA: $name';
  }

  @override
  String get irNotFound =>
      'Not registered with the NTA (misread, or a business that is not registered)';

  @override
  String irRevoked(String date) {
    return 'The registration was revoked ($date)';
  }

  @override
  String irExpired(String date) {
    return 'The registration has lapsed ($date)';
  }

  @override
  String irNameDiffers(String doc) {
    return 'The invoice names \"$doc\", which differs from the registered name';
  }

  @override
  String get irNameMatches => 'Matches the invoice\'s company';

  @override
  String get irNotConfigured =>
      'Automatic check not set up (no application ID for the NTA Qualified Invoice Issuer Publication System Web-API)';

  @override
  String irFailed(String why) {
    return 'The NTA could not be asked ($why)';
  }

  @override
  String get irRefresh => 'Ask the NTA again';

  @override
  String irCheckedAt(String date) {
    return 'Checked $date';
  }

  @override
  String irBadFormat(String value) {
    return 'Not a registration number (T + 13 digits): $value';
  }

  @override
  String get irInputHint =>
      'Registration numbers (T + 13 digits), one a line or comma-separated';

  @override
  String get irCheck => 'Check';

  @override
  String get irNotice =>
      'This service uses information obtained through the Web-API of the NTA\'s Qualified Invoice Issuer Publication System, but its content is not guaranteed by the NTA.';

  @override
  String get irKeyTitle => 'NTA registration number check (Web-API)';

  @override
  String get irKeyHelp =>
      'With the application ID of the NTA\'s Qualified Invoice Issuer Publication System Web-API, invoices\' registration numbers are checked automatically: in force or not, and whose they are. Apply for the ID free with the usage notification form on the NTA site (it can take a few weeks to arrive).';

  @override
  String irKeySet(String date, String name) {
    return 'Set ($date, $name)';
  }

  @override
  String get irKeyUnset => 'Not set';

  @override
  String get irKeyField => 'Application ID';

  @override
  String get irKeySave => 'Save';

  @override
  String get irKeyClear => 'Clear';

  @override
  String get irKeySaved => 'Saved';

  @override
  String get irIndividual => 'Sole proprietor';

  @override
  String get irCorporation => 'Corporation';

  @override
  String irAddress(String address) {
    return 'Address: $address';
  }

  @override
  String irRegisteredOn(String date) {
    return 'Registered: $date';
  }

  @override
  String get irOpenSite => 'Open the NTA\'s publication site';

  @override
  String get ntfTitle => 'Notifications';

  @override
  String get ntfEmpty => 'No notifications';

  @override
  String get ntfMarkAllRead => 'Mark all as read';

  @override
  String get ntfSettings => 'Notification settings';

  @override
  String get ntfKindsHeading => 'Notify me about';

  @override
  String get ntfKindInboundPlan => 'New inbound plans';

  @override
  String get ntfKindInspectionWaiting => 'Files awaiting inspection';

  @override
  String get ntfKindOutboundPlanned => 'New outbound plans';

  @override
  String get ntfKindOutboundShipped => 'Shipments completed';

  @override
  String get ntfKindAppError => 'Errors recorded (for administrators)';

  @override
  String get ntfInboundPlanTitle => 'A new inbound plan was registered';

  @override
  String get ntfInspectionWaitingTitle => 'A file is waiting for inspection';

  @override
  String get ntfOutboundPlannedTitle => 'A new outbound plan was registered';

  @override
  String get ntfOutboundShippedTitle => 'Shipped';

  @override
  String get ntfAppErrorTitle => 'An error was recorded';

  @override
  String ntfMore(int count) {
    return '+$count more';
  }

  @override
  String ntfUnits(int count) {
    return '$count pcs';
  }

  @override
  String ntfLines(int count) {
    return '$count lines';
  }

  @override
  String ntfShort(int count) {
    return '$count short';
  }

  @override
  String get ntfDevice => 'Also show on this device';

  @override
  String get ntfDeviceHelp =>
      'While the app is open, new notifications also appear as browser or phone notifications.';

  @override
  String get ntfDeviceDenied =>
      'Notifications are blocked on this device. Allow them in the browser or device settings.';

  @override
  String get ntfDeviceUnsupported =>
      'This environment cannot show notifications outside the app (the bell still gets them).';

  @override
  String get ntfOpenSettings => 'Open notification settings';

  @override
  String get sfCancelReading => 'Cancel (choose another file)';

  @override
  String get sfReadCancelled => 'Reading cancelled. Choose the file again.';

  @override
  String get irOpenResult => 'See this number on the NTA site';

  @override
  String irCopiedNumber(String number) {
    return '$number copied (you can also paste it into the site\'s search box)';
  }

  @override
  String get awTitle => 'AI work log';

  @override
  String awSending(int kb) {
    return 'Sending the file ($kb KB)';
  }

  @override
  String awReceived(String name) {
    return 'The server received the file: $name';
  }

  @override
  String get awKept => 'Original kept as evidence';

  @override
  String awHeadingsKnown(int count) {
    return 'Learned headings and notations loaded ($count)';
  }

  @override
  String get awPdfTextTry => 'Checking whether the PDF carries text';

  @override
  String awPdfTextDone(int count) {
    return 'Read $count lines from the PDF\'s text';
  }

  @override
  String get awPdfTextNone =>
      'A scanned PDF with no text: the AI reads it as an image';

  @override
  String awSheetRead(int count) {
    return 'Read $count lines from the sheet';
  }

  @override
  String get awExtractStart => 'AI (1st pass): reading the lines…';

  @override
  String awExtractDone(int count, int secs) {
    return 'AI (1st pass): $count lines read (${secs}s)';
  }

  @override
  String awVerifyStart(int count) {
    return 'AI (2nd pass): checking $count lines against the original…';
  }

  @override
  String awVerifyDone(int secs) {
    return 'AI (2nd pass): check done (${secs}s)';
  }

  @override
  String get awVerifySkipped =>
      'No time left for the 2nd pass: every line is marked to check';

  @override
  String awCompareDone(int disagree, int added, int dropped) {
    return 'Compared the two passes: $disagree differ, $added added, $dropped missing';
  }

  @override
  String awSupplier(String name) {
    return 'Supplier: $name';
  }

  @override
  String awMatching(int count) {
    return 'Matching $count lines with the product library';
  }

  @override
  String awMatched(int known, int count, int secs) {
    return 'Matched: $known/$count lines already in the library (${secs}s so far)';
  }

  @override
  String get awNothingRead => 'No lines could be read';

  @override
  String awFailed(String message) {
    return 'Stopped: $message';
  }

  @override
  String get awJudgingHeadings => 'Asking the AI what unknown headings mean';

  @override
  String get awJansByCode =>
      'Looking up JANs already found for codes without one';

  @override
  String awJansWeb(int done, int total) {
    return 'The AI is searching the web for JANs of codes without one $done/$total';
  }

  @override
  String awDone(int count) {
    return 'Reading done: $count lines';
  }

  @override
  String get rcCategory => 'Category (upper › lower)';

  @override
  String rcNamesFinding(int done, int total) {
    return 'Looking up product names on the web $done/$total';
  }

  @override
  String rcClassifying(int done, int total) {
    return 'The AI is placing products in categories $done/$total';
  }

  @override
  String get rcClassifyingCell => 'Placing…';

  @override
  String get rcNameWeb => 'Web';

  @override
  String rcNameWebHint(String url) {
    return 'Product name found on the web (source: $url). Rewrite it if it is wrong';
  }

  @override
  String aiUsageToday(int calls, int documents) {
    return 'Today: $calls AI calls, $documents PDFs/pictures';
  }

  @override
  String awExtractRetry(int count) {
    return 'AI: too few lines read ($count); reading every line again…';
  }

  @override
  String awExtractRetryExpected(int expected) {
    return 'AI: the check found about $expected lines; reading every field again…';
  }

  @override
  String get cfCategory => 'Category';

  @override
  String get cfAll => 'Category: all';

  @override
  String cfChosen(String names) {
    return 'Category: $names';
  }

  @override
  String get cfSearchHint => 'Find an upper or lower category (e.g. pens)';

  @override
  String get cfClear => 'Clear all';

  @override
  String get cfNone => 'No category matches';

  @override
  String get cfHelp => 'Choosing one takes in everything under it';

  @override
  String get cfUnplaced => 'No category';
}
