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
  String get brandSubtitle => 'WMS';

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
  String get actionCancel => 'Cancel';

  @override
  String get working => 'Working…';

  @override
  String get actionOk => 'OK';

  @override
  String get close => 'Close';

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
  String get productMakerRequired =>
      'Enter the maker (every product needs one)';

  @override
  String get errorOffline =>
      'No connection. Confirm once the network is back (counts and findings are kept on the device).';

  @override
  String get errorAiCredits =>
      'The AI could not read this: its prepaid credits or request limit are used up. Check the balance and billing in Google AI Studio. Excel, CSV and PDFs with text can still be read without the AI.';

  @override
  String get errorAiKey =>
      'The AI key could not be used, so the AI could not read this. Run the connection test in Management → AI status.';

  @override
  String get copyAction => 'Copy';

  @override
  String copiedValue(String value) {
    return 'Copied \"$value\"';
  }

  @override
  String get siUndoBelowZero =>
      'This product\'s stock has already gone down (shipped or moved): taking the check-in back would leave it below zero. Check the stock first.';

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
  String get errInvoiceMixedWarehouses =>
      'Receipts of different warehouses cannot share one invoice here. Register them per warehouse.';

  @override
  String get errNoInvoiceNote => 'With その他, write a memo';

  @override
  String get wmErrEmpty => 'Write the note first';

  @override
  String get wmErrLong => 'A note is at most 4000 characters';

  @override
  String get wmErrDate => 'Choose the day for a calendar note';

  @override
  String get ofErrDuplicate => 'This file was already shipped';

  @override
  String get ofErrNoLines => 'There are no rows to ship';

  @override
  String get ofErrUndone => 'This shipment was already undone';

  @override
  String get ppErrPrice => 'Enter the price';

  @override
  String get ppErrSupplier => 'Choose or name the supplier';

  @override
  String get ofErrNotPlanned =>
      'This is not a planned shipment (already confirmed or undone)';

  @override
  String get ofErrShipDayFuture =>
      'A shipment cannot be dated in the future: choose the day it actually left.';

  @override
  String get ofErrNotShipped => 'This shipment has not been shipped';

  @override
  String get ofErrNotEditable =>
      'Shipped or taken back: its rows cannot be changed. Put it back to planned first.';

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
  String get ocLocked =>
      'The list is shipped: only a system admin can change its costs and evidence.';

  @override
  String get ocErrNegative => 'The amount cannot be negative';

  @override
  String get umErrSelfAdmin =>
      'You cannot take away your own system administrator rights';

  @override
  String get umErrLastAdmin => 'This would leave no system administrator';

  @override
  String get pcNavDashboard => 'Dashboard';

  @override
  String get pcNavCases => 'Orders';

  @override
  String get pcNavShipments => 'Shipping & packing';

  @override
  String get pcStatusInquiry => 'Awaiting reply';

  @override
  String get pcStatusAnswered => 'Replied by supplier';

  @override
  String get pcStatusReplied => 'Final plan sent';

  @override
  String get pcStatusConfirmed => 'Ordered';

  @override
  String get pcStatusDelivered => 'Delivered';

  @override
  String get pcStatusClosed => 'Closed';

  @override
  String get pcStepInquiry => 'Order (inquiry)';

  @override
  String get pcStepAnswer => 'Supplier reply';

  @override
  String get pcStepReply => 'Revised reply (final)';

  @override
  String get pcStepConfirm => 'Formal order';

  @override
  String get pcStepDelivery => 'Delivery';

  @override
  String get pcStepShipment => 'Shipment';

  @override
  String get pcStepNote => 'Note';

  @override
  String get pcColNo => 'No';

  @override
  String get pcColJan => 'JAN';

  @override
  String get pcColMaker => 'Maker';

  @override
  String get pcColProductCode => 'Item code';

  @override
  String get pcColName => 'Product name';

  @override
  String get pcColNote => 'Note';

  @override
  String get pcColWished => 'Wished';

  @override
  String get pcColAvailable => 'Available';

  @override
  String get pcColAvailableQty => 'Can supply';

  @override
  String get pcColOfferGap => 'Gap (supply − wish)';

  @override
  String get pcColReply => 'Final plan';

  @override
  String get pcColConfirmed => 'Ordered';

  @override
  String get pcColDelivered => 'Delivered';

  @override
  String get pcColDeliveredSoFar => 'Delivered so far';

  @override
  String get pcColDeliveredNow => 'This delivery';

  @override
  String get pcColDeliveryGap => 'Gap (delivered − confirmed)';

  @override
  String get pcColShipped => 'Shipped';

  @override
  String get pcColStock => 'Stock';

  @override
  String get pcColGap => 'Gap';

  @override
  String get pcColQty => 'Qty';

  @override
  String get pcColPallet => 'Pallet';

  @override
  String get pcColPalletSize => 'Size';

  @override
  String get pcColWeight => 'Weight (kg)';

  @override
  String get pcAvailYes => 'Yes';

  @override
  String get pcAvailNo => 'No';

  @override
  String get pcAvailPartial => 'Partly';

  @override
  String get pcErrOverStock => 'More than this order holds in stock';

  @override
  String get pcErrCaseClosed => 'This case is closed (reopen it first)';

  @override
  String get pcErrNoLines => 'There are no product lines';

  @override
  String get pcErrShipmentEmpty => 'The packing list is empty';

  @override
  String get pcErrShipmentNotPlanned => 'Already shipped or cancelled';

  @override
  String get pcErrFileKind =>
      'Cannot read this file (Excel, CSV, PDF or image)';

  @override
  String get pcErrNotPermitted => 'You are not permitted to do this';

  @override
  String get pcSupplier => 'Supplier';

  @override
  String get pcWarehouse => 'Delivery warehouse';

  @override
  String get pcClassCode => 'ID code';

  @override
  String get pcClassCodeHelp => 'The delivery ID';

  @override
  String get pcWishDate => 'Made on';

  @override
  String get pcWishDateHelp => 'From the 8 digits in the file name';

  @override
  String pcWishDateShort(String s) {
    return 'Made $s';
  }

  @override
  String get pcCaseNo => 'Case no.';

  @override
  String get pcStatus => 'Status';

  @override
  String get pcTotal => 'Total';

  @override
  String get pcTitle => 'Title';

  @override
  String get pcNote => 'Note';

  @override
  String get pcSentAt => 'Sent at';

  @override
  String get pcHappenedAt => 'Date and time';

  @override
  String get pcCaseHeader => 'Case';

  @override
  String get pcLines => 'Products';

  @override
  String pcLinesCount(int n) {
    return '$n lines';
  }

  @override
  String pcDaysSince(int n) {
    return '$n days';
  }

  @override
  String pcAfterDays(int n) {
    return '+$n d';
  }

  @override
  String pcDeliveredOn(String s) {
    return 'Delivered $s';
  }

  @override
  String get pcInquiryHeading => 'Order: availability and quantities';

  @override
  String get pcComparisonHeading => 'Wished / answered / confirmed / delivered';

  @override
  String get pcComparison => 'Comparison';

  @override
  String get pcPackingList => 'Packing list';

  @override
  String get pcShipNo => 'Shipment no.';

  @override
  String get pcShipDate => 'Ship date';

  @override
  String get pcDestination => 'Destination';

  @override
  String get pcPalletCount => 'Pallets';

  @override
  String pcPalletCountN(int n) {
    return '$n pallets';
  }

  @override
  String pcPalletNo(int n) {
    return 'Pallet $n';
  }

  @override
  String pcPalletTotal(int n) {
    return 'Pallet $n subtotal';
  }

  @override
  String pcAlertsTitle(int n) {
    return 'Not shipped $n+ days after the order date';
  }

  @override
  String get pcAlertsNone => 'Nothing overdue';

  @override
  String get pcAlertsTile => 'Unshipped 35+ days';

  @override
  String pcAlertQty(String shipped, String target, String held) {
    return 'Shipped $shipped / $target\nIn stock $held';
  }

  @override
  String get pcOpenCases => 'Open cases';

  @override
  String get pcStockLines => 'Stock lines to ship';

  @override
  String get pcPlannedShipments => 'Planned shipments';

  @override
  String get pcFilterOpen => 'Open';

  @override
  String get pcFilterAll => 'All';

  @override
  String get pcSearchHint => 'Case, supplier, JAN, code, name';

  @override
  String get pcDeliveredRange => 'Delivered between';

  @override
  String get pcClearDates => 'Clear dates';

  @override
  String get pcNoCases => 'No orders';

  @override
  String get pcNewInquiry => 'New order';

  @override
  String pcCasesShown(int n) {
    return '$n orders';
  }

  @override
  String get pcReorder => 'Reorder';

  @override
  String pcReorderAll(int n) {
    return 'Reorder these $n';
  }

  @override
  String pcReorderAllConfirm(int n, String s) {
    return 'Reorder $n orders with the delivered quantities (order date $s).';
  }

  @override
  String pcReorderedN(int n) {
    return '$n orders created';
  }

  @override
  String pcReorderOf(String s) {
    return 'Reorder of $s';
  }

  @override
  String get pcSaveInquiry => 'Save order';

  @override
  String get pcNeedSupplier => 'Choose a supplier';

  @override
  String get pcReadFile => 'Read from a file';

  @override
  String get pcAddRow => 'Add a line';

  @override
  String get pcRemoveRow => 'Remove';

  @override
  String pcFromFile(String s) {
    return 'From file: $s';
  }

  @override
  String get pcLinesEmptyHint =>
      'Read the wish list (Excel, CSV, PDF) or add lines.';

  @override
  String pcReadDone(int n) {
    return '$n lines read';
  }

  @override
  String pcReadMatched(int a, int b) {
    return '$a lines matched, $b added';
  }

  @override
  String get pcReadingTitle => 'Reading';

  @override
  String pcReadingElapsed(String s) {
    return '$s elapsed (a PDF takes 1–3 minutes)';
  }

  @override
  String get pcCancel => 'Cancel';

  @override
  String get pcSave => 'Save';

  @override
  String get pcRecord => 'Record';

  @override
  String pcRecordStep(String s) {
    return 'Record $s';
  }

  @override
  String get pcStepWhen => 'When';

  @override
  String get pcStepHint =>
      'Blank lines are not sent. Fill from the previous step, then correct.';

  @override
  String get pcDeliveryHint =>
      'Enter what came this time (added to earlier deliveries).';

  @override
  String get pcFillPrevious => 'Fill from previous';

  @override
  String get pcFillRemaining => 'Fill with the rest';

  @override
  String get pcTimeline => 'Timeline';

  @override
  String get pcNoSteps => 'Nothing recorded yet';

  @override
  String get pcFile => 'File';

  @override
  String get pcExportInquiry => 'Order sheet (Excel)';

  @override
  String get pcExportComparison => 'Comparison (Excel)';

  @override
  String get pcEditHeader => 'Edit case';

  @override
  String get pcClose => 'Close';

  @override
  String get pcReopen => 'Reopen';

  @override
  String get pcClosedHint =>
      'This case is closed. Reopen it from the menu to record.';

  @override
  String get pcNoShipments => 'No packing lists';

  @override
  String get pcNewShipment => 'New packing list';

  @override
  String get pcShipPlanned => 'Planned';

  @override
  String get pcShipShipped => 'Shipped';

  @override
  String get pcShipCancelled => 'Cancelled';

  @override
  String get pcShipmentHeader => 'Shipment';

  @override
  String pcStockToShip(int n) {
    return 'Stock of these orders ($n lines)';
  }

  @override
  String get pcNoStock => 'No stock to ship';

  @override
  String pcLeft(String s) {
    return '$s left';
  }

  @override
  String pcAddToPallet(int n) {
    return 'Put on pallet $n';
  }

  @override
  String get pcAddPallet => 'Add a pallet';

  @override
  String get pcRemovePallet => 'Remove pallet';

  @override
  String get pcPalletCurrent => 'Loading';

  @override
  String get pcPalletEmptyHint => 'Use “put on” in the stock above';

  @override
  String get pcSavePlan => 'Save plan';

  @override
  String get pcShipNow => 'Ship';

  @override
  String get pcCancelShipment => 'Cancel plan';

  @override
  String get pcShipConfirmTitle => 'Ship now?';

  @override
  String pcShipConfirmBody(String day, String qty) {
    return 'Ship $qty in all on $day, taken from each case’s stock.';
  }

  @override
  String get pcShippedToast => 'Shipped';

  @override
  String get pcSavedToast => 'Saved';

  @override
  String get pcExportPackingXlsx => 'Download the packing list (Excel)';

  @override
  String get pcExportPackingPdf => 'Packing list (PDF, to print)';

  @override
  String get pcStepInvoice => 'Invoice & payment';

  @override
  String get pcColUnitPrice => 'Unit price';

  @override
  String get pcColNameEn => 'English name';

  @override
  String get pcColDescriptionEn => 'Description (English)';

  @override
  String get pcColAmount => 'Amount';

  @override
  String get pcInvoiced => 'Invoiced';

  @override
  String get pcPaid => 'Paid';

  @override
  String get pcInvoiceSection => 'Invoice';

  @override
  String get pcPaymentSection => 'Payment (transfer)';

  @override
  String get pcInvoicedAt => 'Invoice received';

  @override
  String get pcInvoiceNo => 'Invoice no.';

  @override
  String get pcInvoiceAmount => 'Invoice amount';

  @override
  String get pcInvoiceFile => 'Invoice file';

  @override
  String get pcPaidAt => 'Paid at';

  @override
  String get pcPaidAmount => 'Amount paid';

  @override
  String get pcPaymentFile => 'Transfer slip';

  @override
  String get pcPaidInFull => 'Paid in full';

  @override
  String get pcNotYet => 'Not yet';

  @override
  String get pcNoFile => 'No file';

  @override
  String get pcChooseFile => 'Choose a file';

  @override
  String get pcReadInvoice => 'Read the invoice';

  @override
  String pcInvoiceRead(int n) {
    return '$n unit prices read';
  }

  @override
  String get pcUnitPrices => 'Unit prices';

  @override
  String pcLinesTotal(String s) {
    return 'Total $s';
  }

  @override
  String get pcEventInvoice => 'Invoice received';

  @override
  String get pcEventPayment => 'Paid (transfer)';

  @override
  String get pcEventCorrection => 'Corrected';

  @override
  String get pcTapToCorrect =>
      'Tap a line to correct a misreading (before and after are kept on the timeline).';

  @override
  String get pcCorrected => 'Corrected';

  @override
  String pcCorrectLine(int n) {
    return 'Correct line $n';
  }

  @override
  String get pcCorrectHint =>
      'Only those who manage orders may correct. What it was and why are kept on the timeline.';

  @override
  String get pcCorrectWhy => 'Why (e.g. misread)';

  @override
  String get pcRemoveLine => 'Take this line out';

  @override
  String get pcFillEnglish => 'Fill English names (AI)';

  @override
  String pcEnglishFilled(int n) {
    return '$n English names set';
  }

  @override
  String pcJanDiffersCase(String a, String b) {
    return 'Matched by item code, but the file’s JAN $a differs from the case’s $b';
  }

  @override
  String pcJanWarnings(int n) {
    return 'Check $n JAN mismatches (red rows)';
  }

  @override
  String get pcExportShipmentInvoice => 'Invoice for delivery (Excel)';

  @override
  String get pcPickByCodeHint =>
      'Type or scan an item code / JAN, Enter to load';

  @override
  String pcCodeManyHits(int n) {
    return '$n match; narrow it down';
  }

  @override
  String get pcNoneLeft => 'Nothing left';

  @override
  String pcPickedToPallet(String name, String qty, int n) {
    return 'Loaded $qty of $name on pallet $n';
  }

  @override
  String get pcStageOrder => 'Order';

  @override
  String get pcStageAnswer => 'Reply';

  @override
  String get pcStageReply => 'Final offer = order';

  @override
  String get pcStageConfirm => 'Formal order';

  @override
  String get pcStageInvoice => 'Invoice & pay';

  @override
  String get pcStageDelivery => 'Delivery';

  @override
  String get pcStagePacking => 'Palletising';

  @override
  String get pcStageShipment => 'Shipment';

  @override
  String get pcStageShipmentInvoice => 'Invoice made';

  @override
  String get pcStageDone => 'Done';

  @override
  String get pcStagePartial => 'Under way';

  @override
  String get pcStageNone => 'Not yet';

  @override
  String get pcOrderFlow => 'Order flow';

  @override
  String get pcOrderHeader => 'Order';

  @override
  String get pcOrderNo => 'Order no.';

  @override
  String pcSuppliersSection(int n) {
    return 'Suppliers ($n)';
  }

  @override
  String get pcAddSupplier => 'Add a supplier';

  @override
  String get pcSuppliersAsked => 'Suppliers to ask';

  @override
  String get pcSuppliersAskedHelp => 'Each gets the same list';

  @override
  String get pcAskForLines => 'Products to ask for';

  @override
  String get pcSendInquiry => 'Create the inquiry';

  @override
  String get pcShipmentsSection => 'Shipping & packing';

  @override
  String get pcNoShipmentsForOrder => 'No shipments yet';

  @override
  String pcWithOtherOrders(int n) {
    return 'With $n other orders';
  }

  @override
  String get pcDocsSection => 'Documents';

  @override
  String get pcNoDocs => 'No documents yet';

  @override
  String get pcDownload => 'Download';

  @override
  String get pcDocOrderSheet => 'Order sheet';

  @override
  String get pcDocComparison => 'Comparison';

  @override
  String get pcDocPackingList => 'Packing list';

  @override
  String get pcDocInvoice => 'Invoice';

  @override
  String get pcDocOther => 'Document';

  @override
  String pcDocKept(String kind, int v) {
    return '$kind kept (v$v)';
  }

  @override
  String pcEventDoc(String kind, int v) {
    return '$kind made (v$v)';
  }

  @override
  String pcEventPacking(String s) {
    return 'Palletised $s';
  }

  @override
  String pcEventShipped(String s) {
    return 'Shipped $s';
  }

  @override
  String get pcEditOrder => 'Edit order';

  @override
  String get pcEditOrderHint =>
      'The ID code, warehouse and order date go to every supplier’s case too';

  @override
  String get pcColOrderGap => 'Gap (ordered − wished)';

  @override
  String get pcPerSupplierHint => 'Supplier columns: can supply / ordered';

  @override
  String get pcExtrasTitle => 'Offered by suppliers (not asked for)';

  @override
  String get pcWishListFile => 'Wish list (original file)';

  @override
  String get pcOpenOrders => 'Open orders';

  @override
  String get pcShipmentOrdersDocs => 'Orders and documents';

  @override
  String get pcColJanFound => 'JAN (from item code)';

  @override
  String get pcTakeFoundJan => 'Use this JAN';

  @override
  String get pcTookFoundJanNote =>
      'Corrected to the JAN found from the item code';

  @override
  String get pcJanSrcLibrary => 'Product master';

  @override
  String get pcJanSrcSupplier => 'Supplier code';

  @override
  String get pcJanSrcHistory => 'Confirmed before';

  @override
  String get pcJanSrcCatalog => 'Maker catalog';

  @override
  String get pcJanSrcWeb => 'AI web search';

  @override
  String get pcJanMissNotFound => 'Not found';

  @override
  String get pcJanMissRecent => 'Not found lately';

  @override
  String get pcJanMissNoCode => 'No item code';

  @override
  String get pcJanMissError => 'Search failed';

  @override
  String pcJanMismatch(String jan, String found, String src) {
    return 'JAN $jan is not the item code’s JAN $found ($src)';
  }

  @override
  String pcJanMismatchBanner(int n) {
    return '$n lines have a JAN that is not their item code’s (red). Tap a line to check and correct.';
  }

  @override
  String get pcFindingJans => 'Checking JANs by item code';

  @override
  String get pcFindingJansHint =>
      'Our records and catalogs first, then the AI searches the web for the rest (10–20 s each).';

  @override
  String pcFindingJansCount(int a, int b) {
    return '$a / $b';
  }

  @override
  String get pcStopHere => 'Stop here';

  @override
  String get pcCheckJans => 'Check JANs by item code';

  @override
  String pcCheckedJansNote(int n, int bad) {
    return 'Checked JANs by item code: $n found, $bad mismatched';
  }

  @override
  String get pcTakeAllFound => 'Use the item codes’ JANs';

  @override
  String pcTakeAllFoundConfirm(int n) {
    return 'Correct $n JANs to the ones found from their item codes (kept in the history).';
  }

  @override
  String get pcOpenInOffice => 'Open in ONLYOFFICE';

  @override
  String get pcOfficeOpened =>
      'Opened in ONLYOFFICE. Saving brings it back as a new version.';

  @override
  String get pcOfficeNotConfigured =>
      'ONLYOFFICE is not set up yet (its address and secret)';

  @override
  String get pcOfficeFileKind => 'ONLYOFFICE cannot open this kind of file';

  @override
  String get pcOfficeCannotOpen => 'Could not open the browser';

  @override
  String get pcUploadVersion => 'Upload a new version';

  @override
  String get catNav => 'Catalogs';

  @override
  String get catTitle => 'Catalogs';

  @override
  String get catHint =>
      'Makers’ catalogs (PDF, price lists…) kept by year and maker. A PDF is read for its JANs, used when checking JANs by item code.';

  @override
  String get catUpload => 'Add catalogs';

  @override
  String catUploadTitle(int n) {
    return 'Add catalogs ($n)';
  }

  @override
  String catYear(int n) {
    return '$n';
  }

  @override
  String get catYearLabel => 'Year';

  @override
  String get catMaker => 'Maker';

  @override
  String get catAllMakers => 'All makers';

  @override
  String get catName => 'Catalog name';

  @override
  String get catFilterHint => 'Filter by name or maker';

  @override
  String get catShowHidden => 'Show put-away ones';

  @override
  String get catNoFiles => 'No catalogs yet. Use “Add catalogs”.';

  @override
  String catJans(int n) {
    return '$n JANs';
  }

  @override
  String get catNotRead => 'JANs not read';

  @override
  String get catHidden => 'Put away';

  @override
  String get catOpen => 'Open';

  @override
  String get catReadJans => 'Read JANs';

  @override
  String get catReadAgain => 'Read JANs again';

  @override
  String get catEdit => 'Edit details';

  @override
  String get catHide => 'Put away';

  @override
  String get catUnhide => 'Bring back';

  @override
  String catKept(String s) {
    return '$s kept';
  }

  @override
  String get catReadOnPc => 'Read JANs in the browser on a PC';

  @override
  String catReading(String s) {
    return 'Reading $s';
  }

  @override
  String catReadingPages(int page, int pages, int entries) {
    return 'Page $page / $pages · $entries JANs';
  }

  @override
  String catReadDone(int n) {
    return '$n JANs read; used when checking JANs by item code.';
  }

  @override
  String get catReadNotPermitted =>
      'Reading JANs needs the product management right (the file is kept)';

  @override
  String get catReadJansOnUpload => 'Read the PDFs’ JANs';

  @override
  String get catReadJansOnUploadHint =>
      'Takes out item code–JAN pairs for the JAN checks (may take minutes)';

  @override
  String get catSearchTitle => 'Search inside the catalogs';

  @override
  String get catSearchHint => 'Name (words separated by spaces), code or JAN';

  @override
  String catHits(int n) {
    return '$n found';
  }

  @override
  String catPage(String s) {
    return 'p. $s';
  }

  @override
  String catWebTitle(int n) {
    return 'Makers’ web catalogs ($n)';
  }

  @override
  String get catWebHint =>
      'Read from the makers’ online catalogs (re-read monthly)';

  @override
  String get navGroupOrders => 'Orders';

  @override
  String get navOrders => 'All orders';

  @override
  String get navOrdersHelp =>
      'Every order and how far it has come, from order to shipping';

  @override
  String get navOrderNewHelp => 'Read an order sheet and start an order';

  @override
  String get navWaitAnswer => 'Waiting for answers';

  @override
  String get navWaitAnswerHelp => 'Orders no supplier has answered yet';

  @override
  String get navWaitConfirm => 'Awaiting the final offer';

  @override
  String get navWaitConfirmHelp =>
      'Answered, but the final offer (the order) is not decided yet';

  @override
  String get navWaitPay => 'Waiting for payment';

  @override
  String get navWaitPayHelp => 'Ordered from a supplier not paid yet';

  @override
  String get navGroupWarehouse => 'Warehouse';

  @override
  String get navWaitDelivery => 'Waiting for delivery';

  @override
  String get navWaitDeliveryHelp => 'Ordered, nothing delivered yet';

  @override
  String get navPacking => 'Packing';

  @override
  String get navPackingHelp =>
      'Put delivered goods on pallets and make a shipment';

  @override
  String get navShipments => 'Shipments & invoices';

  @override
  String get navShipmentsHelp => 'Shipments and their invoices';

  @override
  String get navGroupLibrary => 'Library';

  @override
  String get navDocuments => 'Documents';

  @override
  String get navDocumentsHelp =>
      'All order sheets, answers, invoices and packing lists';

  @override
  String get navCatalogsHelp => 'Web and PDF catalogs';

  @override
  String get navDashboardHelp => 'What to do today and the 35-day alerts';

  @override
  String get navOrderDetail => 'Order';

  @override
  String get navCaseDetail => 'Supplier';

  @override
  String get navShipmentDetail => 'Shipment';

  @override
  String get navExpand => 'Expand menu';

  @override
  String get navCollapse => 'Collapse menu';

  @override
  String get navFilter => 'Filter menu';

  @override
  String get navMenu => 'Menu';

  @override
  String get navSearchHint => 'Search by order no., item code, JAN, supplier';

  @override
  String get navAllAlerts => 'See all alerts';

  @override
  String get navAllWarehouses => 'All warehouses';

  @override
  String get docsSearchHint => 'File, order no., supplier, shipment no.';

  @override
  String get docsAllVersions => 'Show older versions';

  @override
  String get docsNone => 'No documents yet';

  @override
  String docsVersions(int n) {
    return '$n versions';
  }

  @override
  String get orderStepFile => 'Order file';

  @override
  String get orderStepCheck => 'Check lines & JAN';

  @override
  String get orderStepSuppliers => 'Suppliers & warehouse';

  @override
  String get orderStepSave => 'Save';

  @override
  String stepNow(String step) {
    return 'Now: $step';
  }

  @override
  String get nextWorkTitle => 'Next to do';

  @override
  String get nextWorkNone => 'Nothing to do now';

  @override
  String get nextWorkDone => 'All done with this supplier';

  @override
  String get hintInquiry =>
      'Send the order sheet (Excel ①) and record the answer (Excel ②) when it comes';

  @override
  String get hintAnswered =>
      'Check the answer and the comparison, then record the final offer';

  @override
  String get hintReplied =>
      'Send the final offer; once agreed, use \"Order as the final offer\" to record the formal order';

  @override
  String get hintPay =>
      'When the bill comes, record it and see that it agrees with the delivery. The payment can be recorded later';

  @override
  String get hintWaitDelivery =>
      'Record the delivery when the supplier\'s packing list comes';

  @override
  String get hintDelivered =>
      'Delivered — pack it and ship it from the warehouse';

  @override
  String get docSendOrderSheet => 'Order sheet (Excel ①)';

  @override
  String get docSendComparison => 'Comparison sheet';

  @override
  String get docSendFinalOffer => 'Final offer sheet';

  @override
  String get docSendPurchaseOrder => 'Purchase order';

  @override
  String get finalOfferHeading => 'Final offer';

  @override
  String get purchaseOrderHeading => 'Purchase order';

  @override
  String get otherRecords => 'Other records:';

  @override
  String packingHint(int n) {
    return '$n delivered, not shipped';
  }

  @override
  String plannedShipments(int n) {
    return '$n packing lists in progress';
  }

  @override
  String get goPacking => 'Go to packing';

  @override
  String get docReceived => 'Received';

  @override
  String get shipStepPack => 'Put on pallets';

  @override
  String get shipStepEnglish => 'English names';

  @override
  String get shipSaveFirst =>
      'Press \"Save plan\" first to keep the papers with the shipment';

  @override
  String get codeSearchTitle => 'Find by product code';

  @override
  String get codeSearchHelp =>
      'Searches the product library, earlier orders, makers\' catalogs and earlier web lookups. Picking one fills in the JAN, maker and name (yellow: filled in).';

  @override
  String get codeSearchHint => 'Part of a product code (e.g. AW-165)';

  @override
  String get codeSearchMaker => 'Maker (optional)';

  @override
  String get codeSearchNone =>
      'Nothing found. Add the row and press \"Fill in what is missing\" to look on the web too.';

  @override
  String get codeSearchAdd => 'Add';

  @override
  String get fillMissing => 'Fill in what is missing';

  @override
  String fillDone(int jan, int maker, int name) {
    return 'Filled in: $jan JANs, $maker makers, $name names';
  }

  @override
  String get fillNothing => 'Nothing could be filled in';

  @override
  String get saveCompleted => 'Save the completed file';

  @override
  String get filledSuffix => 'completed';

  @override
  String filledFrom(String from) {
    return 'Filled in from $from';
  }

  @override
  String filledHeading(String field) {
    return '$field (filled in)';
  }

  @override
  String get filledFromHeading => 'Filled in from';

  @override
  String get flowOrderTitle => 'The way of this order (wish list → invoice)';

  @override
  String get flowCaseTitle => 'This supplier\'s way';

  @override
  String get flowNow => 'Now';

  @override
  String get flowSkipped => 'Skipped';

  @override
  String stepDoneTitle(String step) {
    return '\"$step\" is done';
  }

  @override
  String stepSkippedTitle(String step) {
    return '\"$step\" was skipped';
  }

  @override
  String nextIs(String step) {
    return 'Next: $step';
  }

  @override
  String goRecord(String step) {
    return 'Next: record $step';
  }

  @override
  String get later => 'Later';

  @override
  String get skipShort => 'Skip';

  @override
  String get skipNoFile => 'Go on without a file (skip)';

  @override
  String skipTitle(String step) {
    return 'Skip \"$step\"?';
  }

  @override
  String get skipDo => 'Skip and go on';

  @override
  String get skipWhen => 'Recorded as of';

  @override
  String get skipNoteDefault => 'No file (by phone, in person …)';

  @override
  String get skipAnswer =>
      'Goes on without the answer file: each line can be had as wished (or as already answered).';

  @override
  String get skipReply =>
      'Goes on without corrections: the final offer is the answer as it stands.';

  @override
  String get skipConfirm =>
      'Goes on without a purchase-order file: ordered as in the final offer.';

  @override
  String get skipInvoice =>
      'Goes on without an invoice or slip: recorded as paid (no amount).';

  @override
  String get skipDelivery =>
      'Goes on without a delivery note: everything still to come has come.';

  @override
  String get knNav => 'Product knowledge';

  @override
  String get knNavHelp => 'JAN, name, weight and size learned per item code';

  @override
  String get knHelp =>
      'What was found for each item code — JAN, name, weight, size — is kept and used next time without searching catalogs or the web. What is missing is looked for in the knowledge, then the catalogs, then trusted web pages.';

  @override
  String get knLookup => 'Look up item codes';

  @override
  String get knLookupGo => 'Look up and keep';

  @override
  String get knLookupHint =>
      'One item code a line (\"maker<tab>code\" or \"maker,code\" also).';

  @override
  String get knMakerAll => 'Maker for all lines (optional)';

  @override
  String get knLooking => 'Looking up item codes';

  @override
  String get knLookingHint =>
      'Knowledge first, then catalogs, then the web (a few at a time); all found is kept.';

  @override
  String knLookupDone(int n, int jan, int weight) {
    return '$n looked up ($jan JANs, $weight weights)';
  }

  @override
  String get knAdd => 'Add by hand';

  @override
  String get knTeach => 'Teach a catalog or site';

  @override
  String get knTeachHelp =>
      'An e-book catalog URL is read page by page by the system; a PDF URL is kept in the catalog folder and read; any other page is looked at first when that maker is searched on the web.';

  @override
  String get knTeachGo => 'Teach';

  @override
  String get knTaught => 'Taught';

  @override
  String get knKindViewer => 'E-book catalog (the system reads its pages)';

  @override
  String get knKindPdf => 'PDF catalog (kept in the catalog folder and read)';

  @override
  String get knKindSite => 'Site (looked at first on the web)';

  @override
  String get knKindBad => 'Enter a URL starting with https://';

  @override
  String get knPdfShelf => 'PDF catalog folder';

  @override
  String get knSearchHint => 'Item code, JAN, name, maker';

  @override
  String get knNoJan => 'No JAN';

  @override
  String get knNoWeight => 'No weight';

  @override
  String get knNoSize => 'No size';

  @override
  String get knWeight => 'Weight';

  @override
  String get knSize => 'Size';

  @override
  String get knWeightG => 'Weight (g)';

  @override
  String get knSizeMm => 'Size (mm)';

  @override
  String get knWidth => 'Width (mm)';

  @override
  String get knDepth => 'Depth (mm)';

  @override
  String get knHeight => 'Height (mm)';

  @override
  String get knSource => 'Source';

  @override
  String get knSourceUrl => 'Source URL';

  @override
  String get knUpdated => 'Updated';

  @override
  String get knVerified => 'Checked (by hand)';

  @override
  String get knEmpty =>
      'Nothing learned yet. Reading an order file or \"Look up item codes\" adds to it.';

  @override
  String get knSources => 'Catalogs and sites taught';

  @override
  String get knSourcesEmpty => 'None yet';

  @override
  String get knArchive => 'Stop using this';

  @override
  String get knCodeRequired => 'Enter the item code';

  @override
  String get knYear => 'Year';

  @override
  String get knSrcKnowledge => 'Knowledge';

  @override
  String get knSrcManual => 'By hand (checked)';

  @override
  String get knSrcOrder => 'Order file';

  @override
  String get knRetry => 'Retry';

  @override
  String get pkGoodsKg => 'Goods weight, total';

  @override
  String get pkPalletsKg => 'Pallets weight, total';

  @override
  String get pkUnweighed => 'Lines with no weight';

  @override
  String pkUnweighedN(int n) {
    return '$n lines without weight';
  }

  @override
  String get pkUnitG => 'Unit weight (g)';

  @override
  String get pkLineKg => 'Weight (kg)';

  @override
  String get pkGoods => 'Goods';

  @override
  String pkGoodsCalc(String kg) {
    return 'Goods $kg kg (worked out)';
  }

  @override
  String get pkNoWeight => 'Weight unknown';

  @override
  String get pkFindWeights => 'Look up weights';

  @override
  String pkWeightsFound(int found, int asked) {
    return 'Weights found: $found of $asked lines';
  }

  @override
  String get pkNetKg => 'Net weight (kg)';

  @override
  String get pkGrossKg => 'Gross weight (kg)';

  @override
  String get pkaNav => 'Packing AI';

  @override
  String get pkaHelp =>
      'The packing agent (AI): it sorts the goods of an order or a shipment onto pallets, going by past examples, our rules and what it has learnt from what people put right. A person decides.';

  @override
  String get pkaTabProposals => 'Proposals';

  @override
  String get pkaTabExamples => 'Examples (order + packing)';

  @override
  String get pkaTabRules => 'Learnt & rules';

  @override
  String get pkaSheet => 'AI packing list proposal';

  @override
  String get pkaProposalNo => 'Proposal no.';

  @override
  String get pkaTitle => 'Title';

  @override
  String get pkaRulesUsed => 'Rules used';

  @override
  String get pkaConstraints => 'Conditions this time';

  @override
  String get pkaConstraintsHint =>
      'e.g. pallets 1100×1100, up to 1.5 m high, 500 kg each';

  @override
  String get pkaRationale => 'How the AI decided';

  @override
  String get pkaWarning => 'Please check';

  @override
  String get pkaEditHint =>
      'To change it, edit this file and upload it with \"Adopt my changed file\".';

  @override
  String get pkaReason => 'Reason';

  @override
  String pkaEstKg(String kg) {
    return 'about $kg kg';
  }

  @override
  String get pkaProposed => 'Proposed';

  @override
  String get pkaAdopted => 'Adopted';

  @override
  String get pkaAdoptedChanged => 'Adopted (changed)';

  @override
  String get pkaRejected => 'Rejected';

  @override
  String get pkaNew => 'New proposal';

  @override
  String get pkaNoProposals => 'No proposals yet.';

  @override
  String pkaCounts(int pallets, int lines) {
    return '$pallets pallets · $lines lines';
  }

  @override
  String pkaRulesUpdated(int n) {
    return 'Rules updated to v$n';
  }

  @override
  String get pkaProposing =>
      'The AI is making a proposal from past examples and the rules…';

  @override
  String get pkaFromOrder => 'From an order';

  @override
  String get pkaFromFile => 'From an order file';

  @override
  String get pkaPickOrderFile => 'Choose the order file';

  @override
  String get pkaPickPackingFile => 'Choose the packing list (required)';

  @override
  String pkaLinesRead(int n, String qty) {
    return 'Read $n lines, $qty pcs in all';
  }

  @override
  String get pkaPropose => 'Ask the AI';

  @override
  String get pkaReadingFile => 'Reading the file…';

  @override
  String get pkaNothingRead => 'No packing lines could be read.';

  @override
  String get pkaAdoptAsk =>
      'Adopt this proposal as it is? It will be kept as an example for the next.';

  @override
  String get pkaRejectAsk => 'Reject this proposal?';

  @override
  String get pkaYes => 'Yes';

  @override
  String get pkaReviewing => 'The AI is weighing what you changed…';

  @override
  String get pkaSaving => 'Saving…';

  @override
  String get pkaDecided => 'Decision saved';

  @override
  String pkaExamplesUsed(int n) {
    return '$n examples used';
  }

  @override
  String get pkaSaveXlsx => 'Save the proposal (Excel)';

  @override
  String get pkaAdopt => 'Adopt as it is';

  @override
  String get pkaAdoptChanged => 'Adopt my changed file';

  @override
  String get pkaReject => 'Reject';

  @override
  String get pkaDecideHint =>
      'Save the Excel file and check it; if you changed it, upload it with “Adopt my changed file”. The AI weighs the differences, adds to what it has learnt, and uses it next time.';

  @override
  String get pkaDiffTitle => 'Proposal vs. what was adopted';

  @override
  String pkaDiffSummary(int p, int t, int same, int n) {
    return 'Pallets proposed $p → adopted $t · $same same · $n changed';
  }

  @override
  String get pkaKind => 'Change';

  @override
  String get pkaKindMoved => 'Moved';

  @override
  String get pkaKindQty => 'Quantity';

  @override
  String get pkaKindAdded => 'Added';

  @override
  String get pkaKindRemoved => 'Removed';

  @override
  String get pkaProposedCol => 'Proposed';

  @override
  String get pkaTakenCol => 'Adopted';

  @override
  String get pkaAiReview => 'AI review';

  @override
  String get pkaLessons => 'What was learnt';

  @override
  String get pkaExamplesHelp =>
      'Register past order files together with their packing lists; the AI refers to them for similar orders. Adopted proposals become examples too.';

  @override
  String get pkaAddExample => 'Add an example';

  @override
  String get pkaAddExampleHelp =>
      'Choose the order file (optional) and the packing list (required). The AI reads them and keeps them as an example.';

  @override
  String get pkaReadAndKeep => 'Read and keep';

  @override
  String pkaExampleSaved(int o, int p, int n) {
    return 'Example kept ($o order lines, $p packing lines, $n pallets)';
  }

  @override
  String get pkaNoExamples => 'No examples yet.';

  @override
  String get pkaFromProposal => 'From an adopted proposal';

  @override
  String get pkaUploaded => 'Uploaded';

  @override
  String pkaExampleCounts(int o, int p, int n) {
    return '$o order lines · $p packing lines · $n pallets';
  }

  @override
  String get pkaArchiveExample => 'Archive';

  @override
  String get pkaRulesHelp =>
      'The rules always kept to. A new version comes only when a person rewrites them, or takes a proposal made with a change the AI thought of. What it learns from what people put right goes one by one into “What it has learnt” above.';

  @override
  String get pkaEditRules => 'Edit';

  @override
  String get pkaSaveMd => 'Save as .md';

  @override
  String get pkaRulesHistory => 'Earlier versions';

  @override
  String get pkaRulesNote => 'Change note';

  @override
  String get pkaEditedByHand => 'Edited by hand';

  @override
  String get pkaNavLink => 'Packing AI (packing lists from orders)';

  @override
  String get pkaNavHelp =>
      'The AI proposes packing lists from orders and learns from what people change';

  @override
  String get ivaNav => 'Invoice AI';

  @override
  String get ivaNavHelp =>
      'The AI proposes invoices from shipments and learns from what people change';

  @override
  String get ivaHelp =>
      'The AI proposes an invoice for a shipment from past packing list + invoice examples, from what was written for the same product before (English name, HS code, origin, price) and from rules (Markdown) that grow from what people changed. A person looks at the file and decides.';

  @override
  String get ivaTabExamples => 'Examples (packing + invoice)';

  @override
  String get ivaSheet => 'AI invoice proposal';

  @override
  String get ivaProposing =>
      'The AI is making a proposal from past invoices and the rules…';

  @override
  String get ivaReviewing =>
      'The AI is weighing your changes and updating the rules…';

  @override
  String get ivaFromShipment => 'From a shipment';

  @override
  String get ivaFromPacking => 'From a packing list file';

  @override
  String get ivaShipment => 'Shipment';

  @override
  String get ivaPickPackingFile => 'Choose the packing list';

  @override
  String get ivaPickPackingOptional => 'Choose the packing list (optional)';

  @override
  String get ivaPickInvoiceFile => 'Choose the invoice (required)';

  @override
  String ivaLinesRead(int n, String qty) {
    return '$n lines, $qty pcs in all';
  }

  @override
  String get ivaConstraintsHint => 'e.g. in USD, FOB, consignee Test Trading';

  @override
  String get ivaEditHint =>
      'To change it, edit this file and upload it with \"Adopt my changed file\".';

  @override
  String get ivaDecideHint =>
      'Save the Excel and check it. If you change it, upload it with \"Adopt my changed file\": the AI weighs the differences and writes them into the rules (MD), and each product\'s English name and HS code are used next time.';

  @override
  String get ivaNothingRead => 'No invoice lines could be read.';

  @override
  String get ivaExamplesHelp =>
      'Register past packing lists together with their invoices; the AI refers to them for similar shipments and for each product\'s English name, HS code, origin and price. Adopted proposals become examples too.';

  @override
  String get ivaAddExampleHelp =>
      'Choose the packing list (optional) and the invoice (required). The AI reads them and keeps them as an example.';

  @override
  String ivaExampleSaved(int p, int i) {
    return 'Example kept ($p packing lines, $i invoice lines)';
  }

  @override
  String ivaExampleCounts(int p, int i) {
    return '$p packing lines · $i invoice lines';
  }

  @override
  String get ivaRulesHelp =>
      'The rules the AI follows when proposing an invoice. Each time the AI weighs what a person changed, a new version is made. You can edit it by hand too.';

  @override
  String ivaLineCount(int n) {
    return '$n lines';
  }

  @override
  String ivaTotal(String amount, String currency) {
    return 'Total $amount $currency';
  }

  @override
  String ivaDiffSummary(int p, int t, int same, int n) {
    return 'Lines proposed $p → adopted $t · $same same · $n changes';
  }

  @override
  String get ivaKindField => 'Changed';

  @override
  String get ivaKindHeader => 'Terms changed';

  @override
  String get ivaField => 'Field';

  @override
  String get ivaHeader => 'Invoice terms';

  @override
  String get ivaHs => 'HS code';

  @override
  String get ivaOrigin => 'Origin';

  @override
  String get ivaUnit => 'Unit';

  @override
  String get ivaHInvoiceNo => 'Invoice no.';

  @override
  String get ivaHDate => 'Date';

  @override
  String get ivaHCurrency => 'Currency';

  @override
  String get ivaHIncoterms => 'Incoterms';

  @override
  String get ivaHPayment => 'Payment terms';

  @override
  String get ivaHShipper => 'Shipper';

  @override
  String get ivaHConsignee => 'Consignee';

  @override
  String get ivaHMarks => 'Marks';

  @override
  String get ivaHRemarks => 'Remarks';

  @override
  String get ivaAiButton => 'Invoice by AI';

  @override
  String get knSrcInvoice => 'Invoice (adopted)';

  @override
  String ivaKnowledgeSaved(int n) {
    return 'English names, HS codes and origins of $n products saved to the product knowledge';
  }

  @override
  String get tlJustNow => 'just now';

  @override
  String tlMinutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String tlHoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String tlDaysAgo(int n) {
    return '$n days ago';
  }

  @override
  String tlMonthsAgo(int n) {
    return '$n months ago';
  }

  @override
  String tlYearsAgo(int n) {
    return '$n years ago';
  }

  @override
  String tlShowAll(int n) {
    return 'Show all ($n) →';
  }

  @override
  String get tlShowLess => 'Show the latest 5';

  @override
  String get ofcPanelTitle => 'Editing documents (ONLYOFFICE)';

  @override
  String get ofcPanelBody =>
      'Documents made here (wish lists, comparisons, packing lists, invoices…) open in the browser with \"Edit in ONLYOFFICE\" on each one. What you save comes back here as a new version. There is no need to open the editing server\'s address yourself.';

  @override
  String get ofcStep1 => 'Make a document (order or shipment)';

  @override
  String get ofcStep2 => 'Edit in ONLYOFFICE';

  @override
  String get ofcStep3 => 'Close the tab: a new version comes back';

  @override
  String ofcConnected(String server) {
    return 'Connected ($server)';
  }

  @override
  String ofcUnreachable(String server) {
    return 'Cannot reach the editing server ($server)';
  }

  @override
  String get ofcNotConfigured => 'The editing server is not set up yet';

  @override
  String get ofcChecking => 'Checking…';

  @override
  String get ofcUnknown => 'Could not check the connection';

  @override
  String get ofcEdit => 'Edit in ONLYOFFICE';

  @override
  String get ofcView => 'View in ONLYOFFICE';

  @override
  String ofcKeptEdit(String kind, int n) {
    return '$kind v$n saved to documents. You can edit it now';
  }

  @override
  String get ofcHint =>
      'Excel and Word documents can be edited here with \"Edit in ONLYOFFICE\" (saving makes a new version)';

  @override
  String get ofcBarNote =>
      'Edits are saved as you go. Close this tab and they come back to Chongko as a new version.';

  @override
  String get ofcBarView => 'Opened to view only (no editing).';

  @override
  String get ofcBarBack => 'Back to Chongko (close tab)';

  @override
  String get docsNoneHelp =>
      'Documents made on an order (wish list, comparison) or a shipment (packing list, invoice) appear here, ready to edit in ONLYOFFICE.';

  @override
  String get flowGuideTitle => 'From order to invoice';

  @override
  String get flowGuideSub => 'Which work is done where (tap to go there)';

  @override
  String get flowG1 =>
      'Read the order file (the AI reads product codes, quantities, JANs, the supplier and the date) or make one by finding products by code. Saving makes one case per supplier.';

  @override
  String get flowG2 =>
      'From \"Next\" on the order, make and send the order sheet to the supplier, then read the reply file that comes back.';

  @override
  String get flowG3 =>
      'Check the quantities replied (ask another supplier for what is short) and record the confirmed order.';

  @override
  String get flowG4 => 'Read the supplier\'s invoice and record the payment.';

  @override
  String get flowG5 => 'Record what arrived (inspection).';

  @override
  String get flowG6 =>
      'Put what arrived on pallets. The packing AI proposes a packing list from past ways.';

  @override
  String get flowG7 =>
      'Make the shipment, print the packing list (Excel, PDF) and record it shipped.';

  @override
  String get flowG8 =>
      'The invoice AI proposes the invoice from the shipment. Documents can be edited in ONLYOFFICE.';

  @override
  String get onStartTitle => 'How to start an order';

  @override
  String get onStartFileTitle => 'I have an order file';

  @override
  String get onStartFileBody =>
      'Read an Excel, CSV or PDF: the AI reads the product codes, quantities, JANs and date, and picks the supplier from the file\'s name or what is written inside.';

  @override
  String get onStartFileBtn => 'Choose a file to read';

  @override
  String get onStartMakeTitle => 'No file yet — make one here';

  @override
  String get onStartMakeBody =>
      'Find products by code, fill in what is missing (JAN, maker, name) and make the order file to send to the supplier.';

  @override
  String get onStartMakeBtn => 'Find by product code';

  @override
  String get onStartRowBtn => 'Add a row by hand';

  @override
  String get onNextRows => 'Next: add products (read a file or find by code)';

  @override
  String onNextUnknown(String name) {
    return 'Next: register the supplier \"$name\" or link it to one you have';
  }

  @override
  String get onNextSupplier => 'Next: choose the supplier (\"Add supplier\")';

  @override
  String get onNextWarehouse => 'Next: choose the warehouse to deliver to';

  @override
  String onNextMissing(int n) {
    return 'Next: $n rows have no JAN. \"Fill in what is missing\" looks for them (you can also save as is)';
  }

  @override
  String get onNextReady =>
      'Ready. Saving makes one case per supplier; next, on the order, make and send the order sheet to the supplier.';

  @override
  String get supHelp =>
      'The AI picks it from the file\'s name or the supplier written inside. Tap to change it, × to remove it.';

  @override
  String supFromFileName(String name) {
    return 'Picked from \"$name\" in the file\'s name';
  }

  @override
  String supFromContent(String name) {
    return 'Picked from \"$name\" inside the file';
  }

  @override
  String get supManual => 'Chosen by hand';

  @override
  String get supNewOne => 'Registered here';

  @override
  String get supChange => 'Change the supplier';

  @override
  String get supNew => 'Register a new supplier…';

  @override
  String supUnknownName(String name) {
    return 'The file\'s name says \"$name\", which is not a supplier yet.';
  }

  @override
  String supUnknownContent(String name) {
    return 'The file says the supplier is \"$name\", which is not registered yet.';
  }

  @override
  String supRegister(String name) {
    return 'Register \"$name\" and use it';
  }

  @override
  String get supLink => 'Link to a supplier you have';

  @override
  String supLinked(String found, String supplier) {
    return 'Learnt \"$found\" as a name for $supplier';
  }

  @override
  String supRegistered(String name) {
    return 'Supplier \"$name\" registered';
  }

  @override
  String get supRegisterTitle => 'Register a supplier';

  @override
  String get supRegisterName => 'Supplier name (official)';

  @override
  String get supRegisterNameHelp => 'e.g. Shintoko Tsusho Co., Ltd.';

  @override
  String get supRegisterAlias => 'Name used in files (short)';

  @override
  String get supRegisterAliasHelp =>
      'e.g. Shintoko (files with this name pick it from now on)';

  @override
  String get hxNav => 'AI improvement (harness²)';

  @override
  String get hxHelp =>
      'The rules the AI follows (the improvement harness) and how they improved. The AI\'s result is checked by machine; when a check fails, an edit of the rules is proposed in two directions — how to work (INV) and what a practitioner knows (DOM) — tried on the same work, and the one with fewer problems is used. When a person takes that result, the edited rules become the next version (the method of google-research/harness2).';

  @override
  String get hxTabRead => 'Reading order files';

  @override
  String get hxTabPacking => 'Packing';

  @override
  String get hxTabRuns => 'Runs';

  @override
  String get hxReadRulesHelp =>
      'The rules the AI follows when reading order files (wish lists, answers, order sheets…). When the reading fails a check (no lines, empty counts, JAN check digits, lines read twice, JANs in the sheet left out), the AI proposes an edit of the rules and reads again. Saving that order makes the edit the next version. You can also rewrite the rules by hand.';

  @override
  String get hxPackingRulesHelp =>
      'The rules the AI follows for packing proposals (the same as Packing AI\'s rules). When a proposal fails a check (counts against the order, the weight the conditions allow), the AI proposes an edit of the rules and proposes again. Adopting that proposal makes the edit the next version.';

  @override
  String hxClean(String v) {
    return 'AI check: no problems (rules v$v)';
  }

  @override
  String hxProblems(int n, String v) {
    return 'AI check: $n points to look at (rules v$v)';
  }

  @override
  String hxImproved(String dim, int base, int score) {
    return 'harness²: a check failed, so the rules were edited and the work done again ($dim taken, problems $base → $score). Saving or adopting this result makes the edited rules the next version.';
  }

  @override
  String hxKept(int n) {
    return 'harness²: $n edits of the rules were tried, but the rules as they are did best. Please check the points below.';
  }

  @override
  String get hxNoEdit =>
      'harness²: there were problems, but no edit of the rules was proposed (judged not worth it). Please check the points below.';

  @override
  String get hxDimInv => 'how to work (INV)';

  @override
  String get hxDimDom => 'practitioner knowledge (DOM)';

  @override
  String get hxDimBase => 'the rules as they were';

  @override
  String hxAdopted(int v) {
    return 'The AI\'s rules are now v$v (harness²)';
  }

  @override
  String get hxRunsEmpty =>
      'No runs yet. When an AI result fails a check, the edits tried and the one chosen are kept here.';

  @override
  String hxRunAdopted(int v) {
    return 'Taken → rules v$v';
  }

  @override
  String get hxRunAdoptedSame => 'Taken (rules unchanged)';

  @override
  String get hxRunPending => 'Not taken yet';

  @override
  String hxRunScore(int base, int best) {
    return 'Problems $base → $best';
  }

  @override
  String get hxKindRead => 'Reading';

  @override
  String get hxKindPacking => 'Packing';

  @override
  String hxCorrections(int n) {
    return 'Lines a person changed: $n';
  }

  @override
  String get hxNotTried => 'not tried';

  @override
  String get hxKeepBase => 'no edit needed';

  @override
  String get hxAll => 'All';

  @override
  String get hxNavHelp =>
      'The rules the AI follows (reading, packing) and the edits tried when a check failed';

  @override
  String get stNav => 'Stock & deliveries';

  @override
  String get stNavHelp =>
      'Stock of all cases (or one order) and the differences between order and delivery';

  @override
  String get stHelp =>
      'Stock is what was delivered less what was shipped. The same product is added up across cases; open a row to see each case. \"Order vs delivery\" shows what has not come, came in part, came over, or was not ordered.';

  @override
  String get stTabStock => 'Stock (by product)';

  @override
  String get stTabDiff => 'Order vs delivery';

  @override
  String get stAllOrders => 'All cases';

  @override
  String stForOrder(String no) {
    return 'Order $no';
  }

  @override
  String get stSearch => 'Filter by product code, JAN, name';

  @override
  String get stOnlyInStock => 'In stock only';

  @override
  String get stColProduct => 'Product';

  @override
  String get stColOrdered => 'Ordered';

  @override
  String get stColDelivered => 'Delivered';

  @override
  String get stColAwaiting => 'To come';

  @override
  String get stColShipped => 'Shipped';

  @override
  String get stColStock => 'Stock';

  @override
  String get stColPlanned => 'Planned';

  @override
  String get stColFree => 'Free';

  @override
  String stTotals(int stock, int awaiting, int n) {
    return 'Total: stock $stock · to come $awaiting · $n products';
  }

  @override
  String get stEmpty => 'No products';

  @override
  String stDiffSummary(
      int waiting, int partial, int over, int extra, int complete) {
    return 'Not come $waiting · part $partial · over $over · not ordered $extra · complete $complete';
  }

  @override
  String get stDiffAllDone => 'Everything ordered has come';

  @override
  String get stShowComplete => 'Show complete too';

  @override
  String get dsWaiting => 'Not come';

  @override
  String get dsPartial => 'Part came';

  @override
  String get dsComplete => 'Complete';

  @override
  String get dsOver => 'Over';

  @override
  String get dsExtra => 'Not ordered';

  @override
  String stDiffDetail(int ordered, int delivered, int rest) {
    return 'Ordered $ordered / delivered $delivered (rest $rest)';
  }

  @override
  String get stDiffSection => 'Order vs delivery';

  @override
  String get stOpenStock => 'See stock & deliveries';

  @override
  String stDays(int n) {
    return '$n days since the order';
  }

  @override
  String get alKindNotDelivered => 'Not come';

  @override
  String get alKindShort => 'Part came';

  @override
  String get alKindUnshipped => 'Not shipped';

  @override
  String get alGuideNotDelivered =>
      'Nothing has come 35 days after the order. First ask the supplier when it comes (remind). If it will not come, cancel the rest or order it again elsewhere.';

  @override
  String get alGuideShort =>
      'Only part has come — the supplier may have left it out or be sending it later. Ask them; if the rest will not come, cancel the rest or order it again.';

  @override
  String get alGuideUnshipped =>
      'It has come but is still not shipped 35 days after the order. Put it on a packing list and ship it, or note why it stays.';

  @override
  String alRemaining(int n) {
    return '$n left';
  }

  @override
  String alOwner(String name) {
    return 'By $name';
  }

  @override
  String alLast(String action, String by, String at) {
    return '$action ($by, $at)';
  }

  @override
  String alUntil(String day) {
    return 'until $day';
  }

  @override
  String get alWhat => 'Act';

  @override
  String get alActRemind => 'Reminded the supplier (tell me again in a week)';

  @override
  String get alActWait => 'Wait until a day';

  @override
  String get alActCancelRest => 'Cancel the rest (it will not come)';

  @override
  String get alActReorder => 'Order it again';

  @override
  String get alActAccept => 'Fine as it is (done)';

  @override
  String get alActNote => 'Write a note';

  @override
  String get alActNoteHint => 'The supplier\'s answer, the reason…';

  @override
  String get alActDone => 'Recorded';

  @override
  String get alActOk => 'Record';

  @override
  String get alActName_remind => 'Reminded';

  @override
  String get alActName_wait => 'Waiting';

  @override
  String get alActName_cancel_rest => 'Rest cancelled';

  @override
  String get alActName_reorder => 'Reordered';

  @override
  String get alActName_accept => 'Done';

  @override
  String get alActName_note => 'Note';

  @override
  String get alHistory => 'What was done';

  @override
  String ntOverdue(int n, int cases, int days) {
    return 'To the manager: $n products are not finished 35 days after their order ($cases cases, the oldest $days days). Decide what to do on the dashboard.';
  }

  @override
  String get ntSeen => 'Seen';

  @override
  String get prepTitle => 'Products looked up (knowledge)';

  @override
  String prepStatus(int jan, int weight, int n) {
    return 'JAN $jan/$n · weight $weight/$n';
  }

  @override
  String get prepHelp =>
      'The JAN, name, weight and size of the products ordered are looked up in the background (knowledge, catalogs, then the web) and kept. Delivery notes are then matched to this order\'s products — quicker and surer.';

  @override
  String get prepRun => 'Look up the rest';

  @override
  String prepRunning(int done, int n) {
    return 'Looking up in the background… $done/$n';
  }

  @override
  String get prepStarted =>
      'Order saved. Looking up its products in the background';

  @override
  String pcReadMatchedAi(int n) {
    return 'Matched to the products ordered: $n lines';
  }

  @override
  String rdSent(String name, int kb) {
    return 'Sent $name ($kb KB)';
  }

  @override
  String rdExpect(int n) {
    return 'Sent with this case\'s $n products to match against';
  }

  @override
  String get rdWaiting => 'Waiting for the server';

  @override
  String get rdLogTitle => 'AI work log';

  @override
  String get pcColCodeFound => 'Code (from JAN)';

  @override
  String pcExcelRow(int n) {
    return 'Excel row $n';
  }

  @override
  String pcLineNoShort(int n) {
    return 'line $n';
  }

  @override
  String pcUnconfirmedTitle(int n) {
    return 'Rows to check: $n in all';
  }

  @override
  String get pcUnconfirmedHelp =>
      'Each row\'s 品番 was looked up for its JAN (knowledge → catalogs → web) and set against the file\'s JAN; where the 品番 gave none, the file\'s JAN was looked up for its 品番 and set against the file\'s. These rows disagree or were found by neither (red in the table). Tap one to go to it.';

  @override
  String pcUnreadTitle(int n) {
    return 'Sheet rows not read: $n';
  }

  @override
  String pcUnreadRows(String rows) {
    return 'Rows $rows (they hold a code or a JAN but became no line)';
  }

  @override
  String get pcVerifyByJan => 'Checking codes from the JANs';

  @override
  String get pcVerifyHint =>
      'First the JAN of each code is looked up (knowledge, catalogs and shops (Yahoo! Shopping), then the AI on the web) and set against the file\'s JAN. Only rows that do not match are checked by their JAN. Rows still not found are asked of a stronger AI at most twice each (code, JAN), for up to 3 minutes in all, then given up on.';

  @override
  String get pcReadByTable =>
      'Read straight from the sheet\'s headings (no AI)';

  @override
  String pcVerifyStrong(int n) {
    return 'Asking a stronger AI again for the $n rows not found';
  }

  @override
  String get pcReadFromDocs => 'Read from documents (ONLYOFFICE)';

  @override
  String get pcFromDocsTitle => 'Read from documents';

  @override
  String get pcFromDocsHint =>
      'Reads a document in 書類 (made or edited in ONLYOFFICE, newest version). To start one: \"Make a new order sheet in ONLYOFFICE\" → fill it in and save (Ctrl+S) → come back and choose it here (reload if it is not listed).';

  @override
  String get pcFromDocsSearch => 'Search by file name, order no. or supplier';

  @override
  String get pcFromDocsNone =>
      'No documents to read yet (Excel, CSV, PDF, pictures). Start with \"Make a new order sheet in ONLYOFFICE\" or \"Put a file from the computer in 書類\" above.';

  @override
  String get pcJanSrcShop => 'Yahoo! Shopping (Web Services by Yahoo! JAPAN)';

  @override
  String get pcJanMissGaveUp => 'Not found even by the stronger AI';

  @override
  String catLinksGone(int n) {
    return '$n catalogs or sites can no longer be reached (page not found: 404)';
  }

  @override
  String get catLinksGoneHint =>
      'The maker removed or moved the page. Correct its address, put it away, or remove it.';

  @override
  String get catCheckLinks => 'Check links';

  @override
  String get catCheckingLinks => 'Checking…';

  @override
  String get catCheckLinksHint =>
      'Visits every web catalog and maker site kept and shows those whose page is gone (404) at the top.';

  @override
  String catLinksChecked(int n, int gone) {
    return 'Checked $n (page gone: $gone)';
  }

  @override
  String get catGone => 'Page gone (404)';

  @override
  String get catNoAnswer => 'No answer (not confirmed)';

  @override
  String catSitesTitle(int n) {
    return 'Makers\' sites and product lists ($n)';
  }

  @override
  String get catSitesHint =>
      'When the AI looks up a JAN, it looks at the maker\'s site here first';

  @override
  String get catAddUrl => 'Add by URL';

  @override
  String get catAddUrlTitle => 'Add a catalog by its URL';

  @override
  String get catUrl => 'URL';

  @override
  String get catUrlKindViewer =>
      'Kept as a web catalog (viewer) and read for its JANs (again every month)';

  @override
  String get catUrlKindPdf => 'Taken in as a PDF catalog and read for its JANs';

  @override
  String get catUrlKindSite =>
      'Kept as a maker\'s site or product list (searched first by the AI)';

  @override
  String get catUrlBad => 'Enter an address starting with https://';

  @override
  String get catSeries => 'Main series / note';

  @override
  String get catAddSite => 'Add a site';

  @override
  String get catEditSite => 'Edit the site';

  @override
  String get catEditWeb => 'Edit the web catalog';

  @override
  String get catRemove => 'Remove';

  @override
  String catRemoveConfirm(String name) {
    return 'Remove \"$name\" and the JANs read from it? This cannot be undone.';
  }

  @override
  String get catAdded => 'Added';

  @override
  String get catFieldAll => 'All';

  @override
  String get catFieldName => 'Name';

  @override
  String get catFieldCode => 'Code';

  @override
  String get catFieldJan => 'JAN';

  @override
  String get catAllCatalogs => 'All catalogs';

  @override
  String get pcWorkSheetFile => 'Order sheet';

  @override
  String get pcWorkSheetNew => 'Make a new order sheet in ONLYOFFICE';

  @override
  String get pcWorkDocUpload => 'Put a file from the computer in 書類';

  @override
  String get pcReload => 'Reload';

  @override
  String pcWorkDocKept(String name) {
    return '\"$name\" is now in 書類';
  }

  @override
  String get shColClass => 'Order mark';

  @override
  String get shColMaker => 'Maker';

  @override
  String get shColCode => 'Item code';

  @override
  String get shColJan => 'JAN';

  @override
  String get shColOrderQty => 'Order qty';

  @override
  String get shColStock => 'In stock';

  @override
  String get shColAvailableQty => 'Can supply';

  @override
  String get shColReplyQty => 'Reply qty';

  @override
  String get shColConfirmedQty => 'Confirmed qty';

  @override
  String get shColNote => 'Note';

  @override
  String get ivInternalSheet => 'Details (internal)';

  @override
  String get ivColExtra => 'Other columns (kept behind)';

  @override
  String get ivTermsTitle => 'Invoice details';

  @override
  String get ivInvoiceNo => 'Invoice No. (empty: the shipment No.)';

  @override
  String get ivInvoiceDate => 'Date YYYY-MM-DD (empty: the ship date)';

  @override
  String get ivShipper => 'Shipper';

  @override
  String get ivConsignee => 'Consignee';

  @override
  String get ivName => 'Name';

  @override
  String get ivAddress => 'Address';

  @override
  String get ivTel => 'Tel';

  @override
  String get ivTransport => 'Transport and terms';

  @override
  String get ivPortLoading => 'Port of loading';

  @override
  String get ivPortDischarge => 'Port of discharge';

  @override
  String get ivVessel => 'Flight / vessel';

  @override
  String get ivMode => 'Mode of transport (BY AIR / BY SEA / COURIER)';

  @override
  String get ivTerms => 'Terms of delivery (FOB, CIF, EXW …)';

  @override
  String get ivPayment => 'Payment (T/T …)';

  @override
  String get ivCurrency => 'Currency (JPY …)';

  @override
  String get ivOrigin => 'Country of origin (when a line has none)';

  @override
  String get ivUnit => 'Unit (when a line has none)';

  @override
  String get ivRemarks => 'Remarks';

  @override
  String get ivSaveDefaults =>
      'Use as the defaults from now on (not the number or date)';

  @override
  String get ivMake => 'Make';

  @override
  String get ivEditTerms => 'Invoice details';

  @override
  String get ordSheetTitle => 'This order\'s order sheet (ONLYOFFICE)';

  @override
  String get ordSheetIntro =>
      'To make the order sheet in ONLYOFFICE, the order is made first: it gets its number, and every document (order sheet, inquiry, invoice …) is kept as this order\'s own — one per step, every version kept.';

  @override
  String get ordStartSheet => 'Start the order and make its sheet (ONLYOFFICE)';

  @override
  String ordStarted(String no) {
    return 'Order $no made (in progress). Opening its sheet in ONLYOFFICE.';
  }

  @override
  String get ordDraft => 'In progress';

  @override
  String get ordSheetNone => 'No order sheet yet.';

  @override
  String ordSheetLatest(int v, String at) {
    return 'Order sheet v$v ($at)';
  }

  @override
  String get ordSheetHelp =>
      'Type in ONLYOFFICE and close the tab: a few seconds later it is this order\'s next version of the sheet. Then press “Read this sheet”.';

  @override
  String get ordMakeSheet => 'Make the sheet (ONLYOFFICE)';

  @override
  String get ordOpenSheet => 'Open in ONLYOFFICE (latest)';

  @override
  String get ordReadSheet => 'Read this sheet';

  @override
  String ordReadVersion(int v) {
    return 'Order sheet v$v read';
  }

  @override
  String get ordDraftClose => 'Put away this order in progress';

  @override
  String ordDraftClosed(String no) {
    return 'Order $no put away (its documents stay)';
  }

  @override
  String ordDraftBanner(String no) {
    return 'Order $no is in progress (nothing in it yet). It is continued on the new order\'s screen.';
  }

  @override
  String get ordContinue => 'Continue';

  @override
  String crTitle(int n) {
    return 'Not delivered ($n lines)';
  }

  @override
  String crLine(int c, int d, int r) {
    return 'Ordered $c · delivered $d · left $r';
  }

  @override
  String get crCancelBtn => 'Cancel what did not come';

  @override
  String crDialogTitle(String supplier) {
    return 'Cancel what did not come from $supplier';
  }

  @override
  String get crDialogHelp =>
      'The counts that did not come are cancelled: taken off the ordered count, no longer waited for or alerted on, and kept in the change history (who, when, before → after, why).';

  @override
  String get crQty => 'Cancel';

  @override
  String get crNote => 'Why (e.g. not delivered in time)';

  @override
  String crDone(int n) {
    return '$n lines cancelled';
  }

  @override
  String crCancelled(int n) {
    return 'Cancelled $n';
  }

  @override
  String get crCompleteBanner =>
      'Everything is shipped or cancelled. This order can be completed (its documents and records stay).';

  @override
  String get crComplete => 'Complete';

  @override
  String get crCompleted => 'This order is completed';

  @override
  String get crErrTooMany =>
      'More is cancelled than is left (ordered − delivered)';

  @override
  String get ordErrNotDraft =>
      'This order is not in progress any more (it has lines)';

  @override
  String get docCancelNotice => 'Cancellation notice';

  @override
  String get docExportPermit => 'Export permit';

  @override
  String get docBlAwb => 'B/L / AWB';

  @override
  String get cnTitle => 'Notice of cancellation';

  @override
  String cnTo(String name) {
    return 'To: $name';
  }

  @override
  String get cnBody =>
      'The products below were not delivered by the due date; what was not delivered is cancelled. Thank you for confirming.';

  @override
  String get cnDate => 'Date';

  @override
  String get cnRef => 'Order / case no.';

  @override
  String get cnReason => 'Reason';

  @override
  String get cnDelivered => 'Delivered';

  @override
  String get cnCancelled => 'Cancelled';

  @override
  String get cnWhole => 'Nothing came';

  @override
  String get cnTotal => 'Total';

  @override
  String get tbButton => 'All documents (export, tax)';

  @override
  String get tbMaking => 'Gathering the documents…';

  @override
  String tbDone(int n) {
    return 'The documents are gathered ($n files)';
  }

  @override
  String tbDoneMissing(int n, int m) {
    return 'The documents are gathered ($n files). $m missing are listed in the index';
  }

  @override
  String get tbSheetIndex => 'Index';

  @override
  String get tbSheetSummary => 'Summary';

  @override
  String get tbSheetMissing => 'Missing';

  @override
  String get tbSheetChanges => 'Changes';

  @override
  String get tbSheetAbout => 'On keeping';

  @override
  String get tbColGroup => 'Group';

  @override
  String get tbColDoc => 'Document';

  @override
  String get tbColDate => 'Date';

  @override
  String get tbColParty => 'Counterparty';

  @override
  String get tbColAmount => 'Amount';

  @override
  String get tbColNumber => 'Number';

  @override
  String get tbColFile => 'File';

  @override
  String get tbColWhere => 'For';

  @override
  String get tbColWhen => 'When';

  @override
  String get tbColWho => 'Who';

  @override
  String get tbColWhat => 'What';

  @override
  String get tbColField => 'Field';

  @override
  String get tbColBefore => 'Before';

  @override
  String get tbColAfter => 'After';

  @override
  String get tbColNote => 'Note';

  @override
  String get tbGroupOrder => 'Order';

  @override
  String get tbGroupPurchase => 'Purchase';

  @override
  String get tbGroupExport => 'Export';

  @override
  String get tbSupplierInvoice => 'Supplier\'s invoice';

  @override
  String get tbPayment => 'Payment record';

  @override
  String get tbAbout1 =>
      'This file holds the documents and records of one order, from the order to the invoice.';

  @override
  String get tbAbout2 =>
      'For the consumption tax exemption and refund on exports, keep customs\' export permit (proof of export) and the purchase books and qualified invoices. They are kept for 7 years as a rule.';

  @override
  String get tbAbout3 =>
      'Invoices received by e-mail and the like are kept as they came, findable by date, amount and counterparty (the index\'s columns).';

  @override
  String get tbAbout4 =>
      'Check the details with your tax accountant or the tax office.';

  @override
  String get tbUploadPermit => 'Add the export permit';

  @override
  String get tbUploadBl => 'Add the B/L or AWB';

  @override
  String get tbPermitNo => 'Permit no. (optional)';

  @override
  String get tbMissingPermit => 'No export permit yet (shipped)';

  @override
  String get unTitle => 'Deliveries: find what has not come';

  @override
  String get unHelp =>
      'Look up whether what was ordered has come, by product code or supplier: what has not come yet, and what came later.';

  @override
  String get unButton => 'Deliveries (not come)';

  @override
  String get unNone => 'Nothing matches';

  @override
  String unDue(String date) {
    return 'Ask the supplier by $date';
  }

  @override
  String unDaysLeft(int n) {
    return '$n days left';
  }

  @override
  String unDaysOver(int n) {
    return '$n days late';
  }

  @override
  String get unDueToday => 'today';

  @override
  String unAsked(String date, String by, String note) {
    return 'Memo $date $by: $note';
  }

  @override
  String get unAsk => 'Memo';

  @override
  String unAskTitle(String supplier) {
    return 'Memo on $supplier';
  }

  @override
  String get unAskNote => 'Memo (e.g. phoned: in on 12/20)';

  @override
  String get unAskUntil => 'Check again on';

  @override
  String get unAskSave => 'Keep';

  @override
  String get unAskDone => 'Memo kept';

  @override
  String get unNotAsked => 'Not asked yet';

  @override
  String shipOrderWish(String date) {
    return 'made $date';
  }

  @override
  String unOrderedOn(String date) {
    return 'Ordered $date';
  }

  @override
  String get shipPeriod => 'Order period';

  @override
  String get shipPeriodAll => 'Order period: all';

  @override
  String get shSupplier => 'Supplier';

  @override
  String get shOrderedOn => 'Made on';

  @override
  String unMadeOn(String date) {
    return 'Made $date';
  }

  @override
  String get setNav => 'System settings';

  @override
  String get setNavHelp =>
      'When to ask about what has not come, the AI keys and the like (system administrators only)';

  @override
  String get setDueDays => 'Ask the supplier (days after the order date)';

  @override
  String get setDueDaysHelp =>
      'Not a forecast of the arrival: what has not come this many days after the first order date is shown in red.';

  @override
  String get setWarnDays => 'Red when this many days are left';

  @override
  String get setSave => 'Save';

  @override
  String get setSaved => 'Settings saved';

  @override
  String get setOnlyAdmin => 'Only system administrators can use this screen';

  @override
  String get setRange => 'Out of range (days to ask 1–365, red 0–90)';

  @override
  String get fixMenu => 'Fix this row';

  @override
  String fixPreferCode(String jan) {
    return 'Trust the 品番 (set the JAN to $jan)';
  }

  @override
  String get fixPreferCodeOff => 'Trust the 品番 (no JAN found for it yet)';

  @override
  String fixPreferJan(String code) {
    return 'Trust the JAN (set the 品番 to $code)';
  }

  @override
  String get fixPreferJanOff => 'Trust the JAN (no 品番 found for it yet)';

  @override
  String get fixManual => 'Confirm as it is now (fixed by hand)';

  @override
  String get fixRecheck => 'Ask the AI about this row again';

  @override
  String get fixUndo => 'Undo (back to what was read)';

  @override
  String get fixKindCode => 'Updated by hand: the 品番 trusted';

  @override
  String get fixKindJan => 'Updated by hand: the JAN trusted';

  @override
  String get fixKindManual => 'Updated by hand: fixed and confirmed';

  @override
  String fixWas(String jan, String code) {
    return 'As read: JAN $jan, 品番 $code';
  }

  @override
  String get fixBadge => 'Manual';

  @override
  String get rcTitle => 'Looking at this row again';

  @override
  String rcStart(String row, String code, String jan) {
    return 'Row $row (品番 $code, JAN $jan) looked at again';
  }

  @override
  String rcByCode(String code) {
    return 'Asking the stronger AI for the JAN, name, weight and size of 品番 $code (catalogs, the web)';
  }

  @override
  String rcCodeFound(String jan, String src) {
    return 'From the 品番: JAN $jan ($src)';
  }

  @override
  String rcCodeMiss(String why) {
    return 'No JAN found from the 品番 ($why)';
  }

  @override
  String rcByJan(String jan) {
    return 'Asking the stronger AI for the 品番 of JAN $jan';
  }

  @override
  String rcJanFound(String code, String src) {
    return 'From the JAN: 品番 $code ($src)';
  }

  @override
  String rcJanMiss(String why) {
    return 'No 品番 found from the JAN ($why)';
  }

  @override
  String get rcSame => 'The 品番 and the JAN agree';

  @override
  String get rcDiffer =>
      'The 品番 and the JAN disagree — choose 「Trust the 品番」 or 「Trust the JAN」 in 「Fix this row」';

  @override
  String get rcNone =>
      'Neither could show it right — fix it by hand and confirm it';

  @override
  String get rcClose => 'Close';

  @override
  String vfStart(int n) {
    return 'Checking $n rows (by 品番, then JAN, then the stronger AI)';
  }

  @override
  String vfByCode(int n) {
    return 'Looking up the JAN of each 品番 ($n)';
  }

  @override
  String vfRound(int done, int total) {
    return '$done/$total looked up';
  }

  @override
  String vfByJan(int n) {
    return 'Looking up the 品番 of the JAN for the $n rows the 品番 did not show right';
  }

  @override
  String vfStrong(int n, String list) {
    return 'Asking the stronger AI about the $n rows left: $list';
  }

  @override
  String vfRowMiss(String row) {
    return 'Row $row: not found';
  }

  @override
  String vfRowOk(String row) {
    return 'Row $row: shown right';
  }

  @override
  String vfDone(int n) {
    return 'Checked ($n rows to look at)';
  }

  @override
  String get rdTable => 'Reading the sheet…';

  @override
  String get prSection => 'What each supplier asks (price, rate)';

  @override
  String get prHelp =>
      'The price, list price and rate read from each supplier\'s files (answers, quotes, invoices), kept when they change. The newest is what holds now; the ones before can be seen too.';

  @override
  String get prNoQuery =>
      'Type a 品番, JAN or name in the search above to see what each supplier asks';

  @override
  String get prEmpty => 'No supplier prices are kept for this yet';

  @override
  String get prColSupplier => 'Supplier';

  @override
  String get prColList => 'List price';

  @override
  String get prColRate => 'Rate';

  @override
  String get prColUnit => 'Unit';

  @override
  String get prColOn => 'Date';

  @override
  String get prLatest => 'Newest';

  @override
  String get prPrev => 'Previous';

  @override
  String get prPrev2 => 'The one before';

  @override
  String prOlder(int n) {
    return '$n before';
  }

  @override
  String prShowHistory(int n) {
    return 'Before ($n)';
  }

  @override
  String get prHideHistory => 'Hide';

  @override
  String get prAll => 'Every change so far';

  @override
  String get wipSave => 'Save for later';

  @override
  String wipSaved(String no) {
    return 'Saved for later ($no). Carry on from 作成中 in the orders';
  }

  @override
  String wipRestored(int n) {
    return 'The table saved for later is open ($n rows): carry on';
  }

  @override
  String uncheckedAskTitle(int n) {
    return '$n rows are not shown right yet';
  }

  @override
  String get uncheckedAskBody =>
      'Saved as they are, they show red as 未処理 on the order (put right later with 直す there). To finish later, save for later.';

  @override
  String get uncheckedAskWip => 'Save for later';

  @override
  String get uncheckedAskSave => 'Save the order as it is';

  @override
  String ordUnchecked(int n) {
    return 'Not yet put right ($n rows)';
  }

  @override
  String get ordUncheckedHelp =>
      'Saved before their 品番 or JAN showed them right. Choose a row to fix; the cases\' lines change with it.';

  @override
  String get ordUncheckedMark => 'Unchecked';

  @override
  String get ordFixLine => 'Fix';

  @override
  String ordFixTitle(int no) {
    return 'Fix row $no';
  }

  @override
  String get ordFixSave => 'Save as fixed';

  @override
  String ordFixed(int n) {
    return 'Row fixed ($n case lines too)';
  }

  @override
  String get oeEditLines => 'Edit products';

  @override
  String oeTitle(String no) {
    return 'Edit the products of order $no';
  }

  @override
  String get oeHelp =>
      'Changes to 品番, JAN and quantities also go to each supplier\'s case. Added products join every open supplier as an inquiry. Products already received or shipped (lock mark) cannot be taken off.';

  @override
  String get oeSave => 'Save';

  @override
  String oeSaved(int up, int add, int out) {
    return '$up changed, $add added, $out taken off';
  }

  @override
  String get oeNothing => 'Nothing changed';

  @override
  String get oeVerify => 'Check JAN and 品番';

  @override
  String get oeGoodsLocked => 'Received or shipped (cannot be taken off)';

  @override
  String get oeErrHasGoods =>
      'Products already received or shipped cannot be taken off.';

  @override
  String get orRemove => 'Remove order';

  @override
  String orRemoveTitle(String no) {
    return 'Remove order $no?';
  }

  @override
  String get orRemoveHelp =>
      'The order no longer needed leaves the lists and its suppliers\' cases are closed. The records stay, so you can put it back any time from \"Removed orders\".';

  @override
  String get orRemoveReason => 'Reason (optional)';

  @override
  String get orRemoveDo => 'Remove';

  @override
  String get orRemoved => 'The order was removed';

  @override
  String get orErrHasGoods =>
      'It cannot be removed: goods have been received or shipped. Close a finished order instead.';

  @override
  String orRemovedBanner(String date) {
    return 'This order was removed on $date and is not in the lists.';
  }

  @override
  String orRemovedReason(String r) {
    return 'Reason: $r';
  }

  @override
  String get orRestore => 'Put back';

  @override
  String get orRestored => 'The order was put back';

  @override
  String get pcFilterRemoved => 'Removed orders';

  @override
  String get nwMore => 'Record or fix another step';

  @override
  String get nwAgainHint =>
      'Answers, orders, deliveries and the rest can be recorded as many times as needed: record each part as it comes, and record a step again to fix it.';

  @override
  String get nwAllDone => 'All steps for this supplier are done';

  @override
  String ordShowAllLines(int n) {
    return 'Show the other $n rows';
  }

  @override
  String ufMismatch(int n) {
    return 'JAN is not the one its 品番 has: $n';
  }

  @override
  String ufCodeDiff(int n) {
    return 'The JAN belongs to another 品番: $n';
  }

  @override
  String ufNotFound(int n) {
    return 'Found by neither 品番 nor JAN: $n';
  }

  @override
  String ufContent(int n) {
    return 'The file\'s own values are wrong (JAN digits, repeats): $n';
  }

  @override
  String get ckrButton => 'Save the check as Excel';

  @override
  String get ckrTitle => 'Reading and check';

  @override
  String get ckrSheetAll => 'All rows';

  @override
  String get ckrSheetNeeds => 'Rows to check';

  @override
  String get ckrFile => 'File';

  @override
  String get ckrAt => 'Made';

  @override
  String get ckrRows => 'Rows';

  @override
  String get ckrHow => 'How it was checked';

  @override
  String get ckrHowText =>
      'The file\'s own values judged (JAN digits, check digit, repeats) → each 品番 looked up for its JAN and set against the file\'s → where none, the JAN looked up for its 品番 and set against the file\'s';

  @override
  String get ckrLegend =>
      'Yellow: changed from the file, disagreeing, or to check';

  @override
  String get ckrColNo => 'No';

  @override
  String get ckrColRow => 'Sheet row';

  @override
  String get ckrColStatus => 'Verdict';

  @override
  String get ckrColWhy => 'Kind and reason';

  @override
  String get ckrColCodeFile => '品番 (file)';

  @override
  String get ckrColCodeNow => '品番 (now)';

  @override
  String get ckrColJanFile => 'JAN (file)';

  @override
  String get ckrColJanNow => 'JAN (now)';

  @override
  String get ckrColJanFound => 'JAN (from 品番)';

  @override
  String get ckrColCodeFound => '品番 (from JAN)';

  @override
  String get ckrColSource => 'Source';

  @override
  String get ckrColContent => 'Content check';

  @override
  String get ckrColFix => 'Settled by a person';

  @override
  String get ckrColFilled => 'Filled in';

  @override
  String get ckrOk => 'Shown right';

  @override
  String get ckrNeeds => 'To check';

  @override
  String get ckrFixed => 'Settled by hand';

  @override
  String get ckrUnchecked => 'Not looked up yet';

  @override
  String get ckrKindContent => 'File values wrong';

  @override
  String get ckrKindMismatch => 'JAN is not the 品番\'s';

  @override
  String get ckrKindCodeDiff => 'JAN belongs to another 品番';

  @override
  String get ckrKindNotFound => 'Found by neither';

  @override
  String nnTitle(int n) {
    return 'Rows with no product name found (for reference): $n';
  }

  @override
  String get nnHelp =>
      'The file gave no name, and none was found by 品番 or JAN in the knowledge, catalogs or the web. Saving is not affected. Type one in, or use \"Fix this row → ask the AI again\" (the web is not asked again on its own for a 品番 it was asked about).';

  @override
  String get nnCount => 'No name';

  @override
  String get ocTitle => 'Against the order';

  @override
  String get ocHelp =>
      'The file\'s 品番 and JAN were set against those of the products ordered (nothing looked up on the web). Tap one to go to its row.';

  @override
  String ocAllSame(int n) {
    return 'Every 品番 and JAN is the order\'s ($n rows)';
  }

  @override
  String ocCodeDiff(int n) {
    return '品番 not the order\'s: $n';
  }

  @override
  String ocJanDiff(int n) {
    return 'JAN not the order\'s: $n';
  }

  @override
  String ocExtra(int n) {
    return 'Not in this order (only in the file): $n lines';
  }

  @override
  String ocMissing(int n) {
    return 'This order\'s products the file does not list: $n lines';
  }

  @override
  String get ocOrder => 'order';

  @override
  String get ocFile => 'file';

  @override
  String ocRowCode(String o, String f) {
    return '品番 not the order\'s (order $o / file $f)';
  }

  @override
  String ocRowJan(String o, String f) {
    return 'JAN not the order\'s (order $o / file $f)';
  }

  @override
  String get pcAvailNone => 'No answer';

  @override
  String get ocButton => 'Save the comparison as Excel';

  @override
  String get ocSheetAll => 'Comparison';

  @override
  String get ocSheetDiff => 'Rows that differ';

  @override
  String get ocDiffCount => 'Rows that differ';

  @override
  String get ocColResult => 'Result';

  @override
  String get ocColCodeOrder => '品番 (order)';

  @override
  String get ocColCodeFile => '品番 (file)';

  @override
  String get ocColJanOrder => 'JAN (order)';

  @override
  String get ocColJanFile => 'JAN (file)';

  @override
  String get ocColDiff => 'Difference';

  @override
  String get ocSame => 'Same';

  @override
  String get ocResCode => '品番 not the order\'s';

  @override
  String get ocResJan => 'JAN not the order\'s';

  @override
  String get ocResBoth => '品番 and JAN not the order\'s';

  @override
  String get ocResExtra => 'Not in the order';

  @override
  String get ocResMissing => 'Not in the file (no answer)';

  @override
  String get ppButton => 'Propose the final offer (the order)';

  @override
  String ppTitle(String no) {
    return '$no · Proposed purchase order';
  }

  @override
  String get ppHelp =>
      'Made from the supplier\'s answer: in stock as wished, part of it up to what can be given, none and no answer struck through below. The counts can be changed (0 moves a row down; a count moves one up).';

  @override
  String ppOrderSection(int n, String qty) {
    return 'To order: $n rows, $qty in all';
  }

  @override
  String ppCancelSection(int n) {
    return 'Not ordered (none, no answer, cancelled): $n';
  }

  @override
  String get ppSave => 'Save as Excel (to send)';

  @override
  String get ppRecord => 'Register as the purchase order';

  @override
  String get ppRecorded => 'Registered as the purchase order';

  @override
  String get ppNone => 'Nothing to order';

  @override
  String get ppWhyYes => 'In stock';

  @override
  String ppWhyPartial(String a, String w) {
    return 'Part (can give $a of $w)';
  }

  @override
  String get ppWhyNo => 'None';

  @override
  String get ppWhyNone => 'No answer';

  @override
  String get ppWhyZero => 'Set to 0';

  @override
  String get ppWhyHand => 'Count typed';

  @override
  String get ppColQty => 'Order qty';

  @override
  String get ppColWhy => 'Why';

  @override
  String get ppCancelHeading => 'Not ordered (cancelled)';

  @override
  String get ppSheetNote =>
      'Products given in part are ordered as far as they can be given. Struck-through products are not ordered.';

  @override
  String get ppOrderedOn => 'Ordered on';

  @override
  String get chButton => 'Change the order (add, cancel)';

  @override
  String chTitle(String no) {
    return '$no · Change the order';
  }

  @override
  String get chHelp =>
      'Lowering a count cancels that much (a part); 0 cancels the product, struck through below. Counts can go up and products can be added. A count cannot go below what was delivered. Saving gives the changed purchase order and, for a cancellation, the notice (both Excel), kept with the case.';

  @override
  String chOrderSection(int n, String qty) {
    return 'Ordered: $n rows, $qty in all';
  }

  @override
  String chCancelSection(int n) {
    return 'Cancelled: $n';
  }

  @override
  String get chAdd => 'Add a product';

  @override
  String get chNote => 'Why cancelled (optional, e.g. not in time)';

  @override
  String get chSave => 'Save the changes';

  @override
  String get chSaved => 'The order was changed';

  @override
  String chErrBelow(String code, int n) {
    return '$code: not below the $n delivered';
  }

  @override
  String get chNoChange => 'Nothing changed';

  @override
  String chCancelQty(String n) {
    return 'Cancel $n';
  }

  @override
  String get chCancelAll => 'Cancel the product';

  @override
  String chUp(String n) {
    return 'Up +$n';
  }

  @override
  String get chAddedRow => 'Added';

  @override
  String chCancelledBefore(String n) {
    return 'Cancelled before: $n';
  }

  @override
  String get chColNow => 'Ordered';

  @override
  String get chColDelivered => 'Delivered';

  @override
  String get chColNew => 'New count';

  @override
  String get foButton => 'Order as the final offer';

  @override
  String get foTitle => 'Order as the final offer';

  @override
  String foBody(int rows, String total) {
    return 'The final offer\'s counts are recorded as the order ($rows rows, $total pieces). Products at 0 in the final offer are not ordered and are listed struck through below on the purchase order. The purchase order (Excel) is saved and kept with this step.';
  }

  @override
  String get foDo => 'Record';

  @override
  String get foNone => 'The final offer has nothing to order';

  @override
  String get foDone =>
      'Recorded the final offer as the order and saved the purchase order';

  @override
  String get foWhyFinal => 'As in the final offer';

  @override
  String get foWhyZero => '0 in the final offer (not ordered)';

  @override
  String get pcMailHint =>
      'A mail downloaded from Gmail (.eml) can be read too: its instructions are applied to the final offer\'s counts (which is the order).';

  @override
  String pcMailNote(String subject) {
    return 'Mail: $subject';
  }

  @override
  String pcMailChanged(int count) {
    return 'Products the mail speaks of: $count (the rest as planned)';
  }

  @override
  String get pcMailUnmatched =>
      'Instructions that match no product (please check)';

  @override
  String pcMailAttachments(String names) {
    return 'Attachments not read: $names';
  }

  @override
  String get pcErrMailEmpty => 'The mail has no text';

  @override
  String get lgTitle => 'Product ledger (internal check)';

  @override
  String get lgHint =>
      'Each product and supplier from order to shipping, side by side: what does not add up, and what has ended nowhere (left out). For internal use, not sent out.';

  @override
  String lgSummary(int products, int closed, int red, int yellow) {
    return '$closed of $products products done · $red rows to fix · $yellow to check';
  }

  @override
  String get lgAllGood => 'Nothing left out, nothing that does not add up';

  @override
  String get lgOpen => 'Open the ledger';

  @override
  String get lgSaveXlsx => 'Save the internal check (Excel)';

  @override
  String get lgOnlyIssues => 'To check only';

  @override
  String get lgColSupplier => 'Supplier';

  @override
  String get lgColState => 'State';

  @override
  String get lgColLevel => 'Verdict';

  @override
  String get lgColCheck => 'To check';

  @override
  String get lgColOwed => 'Owed';

  @override
  String get lgColPlanned => 'On pallets (planned)';

  @override
  String get lgLevelRed => 'Fix';

  @override
  String get lgLevelYellow => 'Check';

  @override
  String get lgStAsking => 'Being asked';

  @override
  String lgStWaiting(String n) {
    return '$n owed';
  }

  @override
  String lgStInStock(String n) {
    return '$n in stock (not shipped)';
  }

  @override
  String get lgStShipped => 'Shipped';

  @override
  String get lgStCancelled => 'Cancelled';

  @override
  String get lgStNotOrdered => 'Not ordered';

  @override
  String get lgStNowhere => 'Not arranged';

  @override
  String get lgIsNotAsked => 'Asked of no supplier';

  @override
  String get lgIsNoAnswer => 'Not in the answer (no answer)';

  @override
  String lgIsShort(String n) {
    return 'Ordered $n less than wished, and asked of no other supplier';
  }

  @override
  String lgIsOfferedNotOrdered(String n) {
    return 'The answer offered $n, and none was ordered';
  }

  @override
  String lgIsOverDelivered(String n) {
    return '$n more came than was ordered';
  }

  @override
  String lgIsDeliveredNotOrdered(String n) {
    return '$n came of a product not ordered';
  }

  @override
  String lgIsOverShipped(String n) {
    return '$n more shipped (or on pallets) than came';
  }

  @override
  String get lgIsNoPrice => 'No unit price: cannot be checked against the bill';

  @override
  String get lgIsJanMismatch => 'The JAN is not the one its item number has';

  @override
  String get lgIsUnconfirmed => 'Saved with its item number or JAN unconfirmed';

  @override
  String get lgSheetIssues => 'To check';

  @override
  String get lgSheetAll => 'All lines';

  @override
  String get lgSheetTotals => 'Totals and money';

  @override
  String get lgSheetChanges => 'Changes';

  @override
  String get lgStage => 'Step';

  @override
  String get lgCount => 'Total quantity';

  @override
  String get lgOrderedAmount => 'Ordered amount (before tax)';

  @override
  String get lgUnpriced => 'Rows without price';

  @override
  String get lgBilled => 'Billed';

  @override
  String get lgBillCheck => 'Bill vs order';

  @override
  String get lgPaid => 'Paid';

  @override
  String get lgPaidCheck => 'Paid vs billed';

  @override
  String get lgMatch => 'Matches';

  @override
  String get lgNoMatch => 'Does not match';

  @override
  String get lgCannot => 'Cannot check';

  @override
  String get lgFile => 'Product ledger';

  @override
  String get lgInternalMark => '[Internal]';

  @override
  String get lgChangeAt => 'When';

  @override
  String get lgChangeBy => 'By';

  @override
  String get lgChangeField => 'Field';

  @override
  String get lgChangeBefore => 'Before';

  @override
  String get lgChangeAfter => 'After';

  @override
  String get lgColCancelled => 'Cancelled';

  @override
  String get shcTitle => 'Shipping papers (PL, INV): internal check';

  @override
  String get shcButton => 'Internal check (Excel)';

  @override
  String get shcSheet => 'To check';

  @override
  String get shcInvDetail => 'INV lines';

  @override
  String get shcPlDetail => 'PL lines';

  @override
  String shcNoEnglish(int n) {
    return '$n rows have no English name (the INV and PL show none)';
  }

  @override
  String shcNoPrice(int n) {
    return '$n rows have no unit price (the INV cannot be totalled)';
  }

  @override
  String shcNoWeight(int n) {
    return '$n rows have no weight';
  }

  @override
  String shcBoxNoSize(int n) {
    return '$n boxes have no full size (L×W×H) or weight';
  }

  @override
  String shcBoxGap(String nos) {
    return 'Box numbers skip ($nos missing)';
  }

  @override
  String get shcNoConsignee => 'No consignee (TO)';

  @override
  String get shcNoTerms =>
      'Terms, transport, port of loading or discharge is empty';

  @override
  String shcTotals(int qty, int boxes, String amount) {
    return 'PL and INV: $qty pcs, $boxes boxes, amount $amount';
  }

  @override
  String get shcAllGood => 'Nothing to put right before sending';

  @override
  String get shcSales => 'Sales';

  @override
  String get docAudOut => 'To send';

  @override
  String get docAudIn => 'Internal (not sent)';

  @override
  String get docAudReceived => 'Received';

  @override
  String nmFromName(String what) {
    return 'From the file name: $what';
  }

  @override
  String get nmOrder => 'Order';

  @override
  String get nmAnswer => 'Answer';

  @override
  String get nmAnswerFix => 'Revised answer';

  @override
  String get nmDelivery => 'Delivery note';

  @override
  String get nmBill => 'Bill';

  @override
  String get nmTransfer => 'Transfer receipt';

  @override
  String get nmQuote => 'Quotation';

  @override
  String get nmPl => 'PL';

  @override
  String get nmInv => 'INV';

  @override
  String get nmPermit => 'Export permit';

  @override
  String get nmBl => 'B/L';

  @override
  String nmVersion(int n) {
    return 'version $n';
  }

  @override
  String nmRefund(String day) {
    return 'refund of the payment of $day';
  }

  @override
  String get nmRest => 'the rest';

  @override
  String nmKindOther(String kind, String step) {
    return 'The name says $kind: is it a file of this step ($step)?';
  }

  @override
  String nmPartyOther(String name, String supplier) {
    return 'The name\'s party \"$name\" is not this supplier \"$supplier\"';
  }

  @override
  String nmOlderVersion(String file) {
    return 'The same or an older version than \"$file\", already recorded';
  }

  @override
  String nmDateOther(String day) {
    return 'Not the order\'s day ($day): it may be of another order';
  }

  @override
  String nmSameCase(String day) {
    return 'The order\'s day ($day) and party: the same case';
  }

  @override
  String get nmBillIsTransfer => 'A transfer receipt is chosen as the bill';

  @override
  String get nmTransferIsBill => 'A bill is chosen as the transfer receipt';

  @override
  String nmBillAmount(String name, String entered) {
    return 'The name\'s amount $name is not the amount billed $entered';
  }

  @override
  String nmPaidAmount(String name, String entered) {
    return 'The name\'s amount $name is not the amount paid $entered';
  }

  @override
  String get nmSameDeal =>
      'The bill and the transfer are one deal (amount and party agree)';

  @override
  String nmRestPaid(String bill, String paid) {
    return 'A transfer of the rest (billed $bill, now $paid)';
  }

  @override
  String nmDealOther(String bill, String paid) {
    return 'The bill and the transfer differ (billed $bill, paid $paid): if several bills were paid at once, or the rest, check how';
  }

  @override
  String nmRefundNote(String what) {
    return 'A refund ($what)';
  }

  @override
  String nmPermitAmount(String permit, String inv) {
    return 'The export permit\'s amount $permit is not the INV total $inv';
  }

  @override
  String nmPermitLate(int n) {
    return 'The export permit is $n days from the INV';
  }

  @override
  String get nmPermitOk => 'The export permit\'s amount is the INV total';

  @override
  String docSameDeal(int n) {
    return '$n papers of the same deal';
  }

  @override
  String get docSameDealOnly => 'Showing the papers of one deal';

  @override
  String get docSameDealHelp =>
      'Papers whose names share the day, amount and party, and differ only in the last word (bill, transfer, PL, INV, export permit …)';

  @override
  String get odTitle => 'The orders in this delivery note (by order day)';

  @override
  String odThis(String day, int n) {
    return '$day: $n rows (this order)';
  }

  @override
  String odOther(String day, int n) {
    return '$day: $n rows (another order)';
  }

  @override
  String odNone(int n) {
    return 'No order day: $n rows';
  }

  @override
  String get odHint =>
      'Each row\'s order day and the order number in its note (10E in \"BL 10E\") tell which order it is of: record another order\'s rows with that order.';

  @override
  String odCode(String code) {
    return '(order no. $code)';
  }

  @override
  String get askTitle => 'Ask the AI about orders';

  @override
  String get askHint =>
      'Ask with what you know: product code, JAN, name, supplier, when';

  @override
  String get askExample =>
      'e.g. When did ABC-123, ordered in October, ship? / What did 4909999000014 cost last time? / Which of テスト通商\'s plush toys have not arrived?';

  @override
  String get askGo => 'Ask';

  @override
  String get askAsking => 'Looking through the orders…';

  @override
  String get askSearched => 'Searched for';

  @override
  String get askGoTo => 'Go and look';

  @override
  String askLines(int n) {
    return '$n lines found';
  }

  @override
  String askLinesShown(int shown, int total) {
    return 'Showing the top $shown of $total';
  }

  @override
  String get askPrices => 'Prices seen before';

  @override
  String get askNothing =>
      'Nothing was found. Try another product code, JAN, name or time.';

  @override
  String askNoAi(String reason) {
    return 'The AI could not be used, so only what the question\'s words found is shown ($reason)';
  }

  @override
  String get askAiQuota => 'the AI\'s free limit';

  @override
  String get askAiNoKey => 'no AI key is set';

  @override
  String get askWidenDays => 'Nothing in that time, so the dates were left out';

  @override
  String get askWidenSupplier =>
      'Nothing from that supplier, so the supplier was left out';

  @override
  String get askWidenCodes =>
      'The name\'s words were also tried as product codes';

  @override
  String get askCodes => 'Code / JAN';

  @override
  String get askWords => 'Name words';

  @override
  String get askSuppliers => 'Supplier';

  @override
  String get askOrderNos => 'Order';

  @override
  String get askShipNos => 'Shipment';

  @override
  String askDays(String range, String on) {
    return '$range ($on)';
  }

  @override
  String get askOnOrder => 'order date';

  @override
  String get askOnAnswer => 'answer date';

  @override
  String get askOnConfirm => 'final order date';

  @override
  String get askOnDelivery => 'delivery date';

  @override
  String get askOnInvoice => 'bill or payment date';

  @override
  String get askOnShipment => 'shipment date';

  @override
  String get askOnAny => 'any date';

  @override
  String askNums(
      String wished, String confirmed, String delivered, String shipped) {
    return 'Wished $wished · final $confirmed · delivered $delivered · shipped $shipped';
  }

  @override
  String askShipLine(String no, String day, String to, String qty) {
    return '$no $day $to $qty pcs';
  }

  @override
  String get askPlanned => 'planned';

  @override
  String get askNotSent => 'not sent';

  @override
  String get askKindOrder => 'Order';

  @override
  String get askKindCase => 'Case';

  @override
  String get askKindShipment => 'Shipment';

  @override
  String get paiPropose => 'AI packing proposal';

  @override
  String get paiProposing =>
      'The AI is sorting the goods onto pallets from past shipments, examples and the rules…';

  @override
  String get paiNothing => 'No stock is left to put on pallets';

  @override
  String get paiAskTitle => 'Have the AI propose the packing';

  @override
  String paiAskBody(int n, String qty) {
    return 'The $n products ($qty pieces) not yet on a pallet are sorted onto pallets, following past shipments, packing examples and the rules.';
  }

  @override
  String get paiConditions => 'This time\'s conditions (optional)';

  @override
  String get paiConditionsHint =>
      'e.g. at most 500 kg and 150 cm a pallet, heavy goods below, one product together';

  @override
  String get paiGo => 'Propose';

  @override
  String get paiTitle => 'The AI\'s proposal (not yet taken)';

  @override
  String get paiSaveHint =>
      'Saved as it is or changed, it is recorded as taken. The AI weighs what you changed, adds it to what it has learnt, and uses it next time.';

  @override
  String paiExamples(int n) {
    return '$n examples followed';
  }

  @override
  String get paiNoExamples =>
      'No examples yet, so only the rules were followed (each shipment adds one)';

  @override
  String paiRules(int v) {
    return 'Rules v$v';
  }

  @override
  String get paiUndo => 'Discard the proposal';

  @override
  String get paiAgain => 'Again, with other conditions';

  @override
  String get paiAdopted => 'The AI\'s proposal was kept as taken';

  @override
  String paiLearned(int n) {
    return 'The AI weighs the $n changes you made, for next time';
  }

  @override
  String get paiWarnings => 'Please check';

  @override
  String paiFailed(String reason) {
    return 'The AI could not propose: $reason';
  }

  @override
  String paiPallets(int n) {
    return 'Put on $n pallets';
  }

  @override
  String upUnpaid(String amount, String who) {
    return 'Unpaid ¥$amount ($who)';
  }

  @override
  String upUnpaidNoAmount(int n, String who) {
    return '$n unpaid bills ($who)';
  }

  @override
  String upUnrecorded(String who) {
    return 'Goods came, no bill or payment recorded ($who)';
  }

  @override
  String upOnly(int n) {
    return '$n unpaid';
  }

  @override
  String get upOnlyTip => 'Show only the orders with something unpaid';

  @override
  String get plOffice => 'Open the packing list in ONLYOFFICE';

  @override
  String get plNeedLines =>
      'Put goods on a pallet to download the packing list or open it in ONLYOFFICE (or use the AI packing proposal)';

  @override
  String ocWrongFile(int n, int total) {
    return 'Only $n of the file\'s $total lines match this order\'s products. Check that it is not another order\'s or another supplier\'s file.';
  }

  @override
  String trNotOrdered(int n) {
    return 'Not ordered (quantity 0, not available): $n rows';
  }

  @override
  String trDown(int n) {
    return 'Fewer than wished: $n';
  }

  @override
  String trUp(int n) {
    return 'More than wished or added: $n';
  }

  @override
  String get crPickHelp =>
      'Tick the products to cancel (the counts can be changed)';

  @override
  String crPicked(int n, int total) {
    return '$n of $total chosen';
  }

  @override
  String get crPickAll => 'Choose all';

  @override
  String get crPickWhole => 'Choose those none of which came';

  @override
  String get crPickNone => 'Clear';

  @override
  String get crSearch => 'Filter by code, JAN, name';

  @override
  String crCancelPicked(int n) {
    return 'Cancel the $n chosen';
  }

  @override
  String get rpTitle => 'Final proposal';

  @override
  String rpShort(String n) {
    return '$n short';
  }

  @override
  String rpMore(String n) {
    return '$n more than wished';
  }

  @override
  String rpJan(String jan, String found) {
    return 'JAN differs ($jan / by the code $found)';
  }

  @override
  String rpCode(String code, String found) {
    return 'Code differs ($code / by the JAN $found)';
  }

  @override
  String get rpAdded => 'Added in the answer (not ordered)';

  @override
  String get rpSecAll => '■ Can give, all';

  @override
  String get rpSecShort => '■ Only a part (short)';

  @override
  String get rpSecNo =>
      '■ Cannot give (struck through; take them out together)';

  @override
  String get rpSecNone => '■ Not answered (struck through)';

  @override
  String rpSummary(int all, int short, int no, int none) {
    return 'Can give $all · a part $short · cannot $no · not answered $none';
  }

  @override
  String get rpSheetNote =>
      'Every count the supplier can give, taken. Yellow: less than wished; red: what did not agree when read; struck through: cannot give or not answered (the rows below can be taken out together).';

  @override
  String get rpColQty => 'Final (proposed)';

  @override
  String get rpColNotes => 'What did not agree · notes';

  @override
  String get rpCardTitle => 'Proposal: take all the supplier can give';

  @override
  String get rpCardHelp =>
      'The final counts in the table are now all the supplier can give (0 where it cannot or did not answer). Record it as it is, or change it first.';

  @override
  String rpCountAll(int n) {
    return 'Can give, all: $n';
  }

  @override
  String rpCountShort(int n) {
    return 'Only a part: $n';
  }

  @override
  String rpCountNo(int n) {
    return 'Cannot give: $n';
  }

  @override
  String rpCountNone(int n) {
    return 'Not answered: $n';
  }

  @override
  String rpOdd(int n) {
    return '$n that did not agree when read';
  }

  @override
  String get rpDownload => 'Download the proposal (Excel)';

  @override
  String get rpOffice => 'Open the proposal in ONLYOFFICE';

  @override
  String get rpAccept => 'Take all it can give (AI proposal)';

  @override
  String get ivChooseAndRead => 'Choose a file (the AI reads it)';

  @override
  String get ivReadAgain => 'Read again';

  @override
  String get ivAutoRead =>
      'Choose the bill\'s file and the AI fills in its number, amount, day and unit prices. Put right by hand what is wrong.';

  @override
  String get ivByAi => 'Read by the AI (change it if wrong)';

  @override
  String get ivPaymentRead =>
      'The transfer slip was read (amount and day paid). Put right what is wrong.';

  @override
  String get ivPayLater => 'Pay later (record the bill only)';

  @override
  String get ivPayLaterHelp =>
      'The order list shows it in red as unpaid. Record the payment here once paid.';

  @override
  String get dropHere => 'Drop here to read it';

  @override
  String get dropBill => 'Drop the bill here';

  @override
  String get dropSlip => 'Drop the transfer slip here';

  @override
  String get dropHint =>
      'Choose a file with the button, or drag it from a folder onto this box.';

  @override
  String unRule(int days) {
    return 'Nobody knows when the rest will come. $days days after the order date is only our own day to ask the supplier; past it, this turns red.';
  }

  @override
  String get unWaiting => 'Not here yet (no date known)';

  @override
  String get unPast => 'Not here yet (past our day: ask the supplier)';

  @override
  String get unCancelPast => 'Cancel what did not come';

  @override
  String get unCancelEarly => 'Cancel before our day to ask';

  @override
  String get unPickPast =>
      'All that has not come past our day is chosen. Untick what the supplier says will be sent.';

  @override
  String get unPickEarly =>
      'Our day to ask has not come, and the rest may still arrive. Choose only what is to be cancelled now.';

  @override
  String get dpTitle => 'Delivery check list';

  @override
  String get dpFull => 'All came';

  @override
  String get dpMore => 'More than was left';

  @override
  String get dpSheetNote =>
      'What has not come yet: the final order less what came before (not a forecast of when). Check it against the delivery note and write this delivery\'s counts. Yellow: not here yet; red: not here past our day to ask.';

  @override
  String get dpColLeft => 'Not here yet';

  @override
  String get dpColNow => 'This delivery';

  @override
  String get dpColState => 'State';

  @override
  String dpHead(int n, String qty) {
    return 'Not here yet: $n products, $qty pieces (the final order less what came before)';
  }

  @override
  String get dpSave => 'Save the check list (Excel)';

  @override
  String get dpHelp =>
      'When the delivery note comes, read it or type this delivery\'s counts: what came is set apart from what has not.';

  @override
  String get dpHelpRead => 'The delivery note against what was still to come';

  @override
  String dpCountFull(int n) {
    return 'All: $n';
  }

  @override
  String dpCountPart(int n) {
    return 'Part: $n';
  }

  @override
  String dpCountNone(int n) {
    return 'None this time: $n';
  }

  @override
  String dpCountMore(int n) {
    return 'More: $n';
  }

  @override
  String dpRestWaiting(int n, String due) {
    return '$n products stay as not here yet; when they come is not known. If they are not here after $due, they turn red.';
  }

  @override
  String dpRestPast(int n) {
    return '$n products are not here past our day to ask. Ask the supplier.';
  }

  @override
  String dpLeftNow(String left, String now, String rest) {
    return 'left $left · now $now · still $rest';
  }

  @override
  String get grpNow => 'Where it stands';

  @override
  String get grpCheck => 'Checks (internal)';

  @override
  String get grpContent => 'The order';

  @override
  String get grpShipDocs => 'Shipments, documents, history';

  @override
  String get navFoldHint => 'Tap to fold or open';

  @override
  String get askFilterTitle => 'Narrow by product code and order date';

  @override
  String get askCodesField =>
      'Product codes (any number, space or comma separated)';

  @override
  String get askFrom => 'Ordered from';

  @override
  String get askTo => 'Ordered until';

  @override
  String get askAnyDay => 'Any';

  @override
  String get askClearFilter => 'Clear';

  @override
  String get askFilterHelp =>
      'You can search without a question. The product codes and order dates are always kept; open the order from any line found.';

  @override
  String get askXlsx => 'Save the lines as Excel';

  @override
  String get askXlsxName => 'Order lines';

  @override
  String get askColOrder => 'Order';

  @override
  String get askColCase => 'Case';

  @override
  String get askColSupplier => 'Supplier';

  @override
  String get askColCode => 'Product code';

  @override
  String get askColName => 'Name';

  @override
  String get askColWished => 'Wished';

  @override
  String get askColConfirmed => 'Confirmed';

  @override
  String get askColDelivered => 'Delivered';

  @override
  String get askColShipped => 'Shipped';

  @override
  String get askColPrice => 'Unit price';

  @override
  String get askColShips => 'Shipments';

  @override
  String alDays(int n) {
    return '$n d';
  }

  @override
  String alMore(int n) {
    return 'Show $n more';
  }

  @override
  String get askTitleTrial =>
      'Ask the AI about orders (trial, system administrator only)';

  @override
  String get askFindTitle => 'Find orders (product code, order date)';

  @override
  String get askFind => 'Find';

  @override
  String get askFindHelp =>
      'Finds order lines by product code, order date and state (arranging, owed, delivered, in stock, shipped). Tap a line to open its order.';

  @override
  String trUnanswered(int n) {
    return 'Not answered by the supplier: $n rows';
  }

  @override
  String get trZeroTag => '0 · not ordered';

  @override
  String get trGoNext => 'Press to go to the next such row';

  @override
  String get askState => 'State:';

  @override
  String get askStateAny => 'All';

  @override
  String get askStateAsking => 'Being arranged (before the final order)';

  @override
  String get askStateOwed => 'Not here yet';

  @override
  String get askStateDelivered => 'Delivered';

  @override
  String get askStateStock => 'In stock (not shipped)';

  @override
  String get askStateShipped => 'Shipped';

  @override
  String get paiPanelTitle => 'Let the AI sort onto pallets';

  @override
  String get paiProposeTop => 'Ask the AI for a packing';

  @override
  String paiToSort(int n, String qty) {
    return 'The AI sorts the $n products ($qty pieces) not yet on a pallet, from past shipments, examples and rules (a minute or two for many products).';
  }

  @override
  String paiBusyFor(int n, int s) {
    return 'The AI is sorting $n products… $s s';
  }

  @override
  String get paiBusyHint =>
      'Stay on this screen; the pallets appear here when done.';

  @override
  String paiPalletSum(int n, String qty) {
    return '$n products · $qty pcs';
  }

  @override
  String get paiShowList => 'See (and change) the packing list';

  @override
  String get cbSettingsTitle => 'Pallet and packing settings';

  @override
  String get cbSettingsSaved => 'Saved the pallet and packing settings';

  @override
  String get cbMaxHeight => 'Highest a pallet may be (with the pallet)';

  @override
  String get cbMaxHeightHelp =>
      'The AI keeps under this height; a pallet over it is split.';

  @override
  String get cbMaxKg => 'Heaviest a pallet may be';

  @override
  String get cbPalletKg => 'The pallet itself';

  @override
  String get cbWrapKg => 'Wrap and bands (per pallet)';

  @override
  String get cbPackingKg =>
      'Packing material, usual (per carton, only when needed)';

  @override
  String get cbPackingKgHelp => 'The ＋ in the carton list puts this value in.';

  @override
  String get cbBoard => 'Carton board weight (per m²)';

  @override
  String get cbBoardHelp =>
      'An empty carton not put in is estimated from its size and this (about 0.5 kg for 48×27×23 cm).';

  @override
  String get cbSave => 'Save';

  @override
  String cbSaved(int n) {
    return 'Saved $n cartons';
  }

  @override
  String get cbTitle => 'Cartons (pieces, size, carton, packing)';

  @override
  String get cbHelp =>
      'One carton = the product\'s weight (knowledge) × pieces + the empty carton + packing (only when needed). A blank carton weight is estimated from its size. What you put in is used from now on, before the catalog\'s.';

  @override
  String cbCount(int known, int total) {
    return 'Cartons known: $known of $total';
  }

  @override
  String cbOnlyMissing(int n) {
    return 'Only missing ($n)';
  }

  @override
  String get cbProduct => 'Code · name';

  @override
  String get cbPcs => 'Pieces';

  @override
  String get cbSize => 'Carton size (cm)';

  @override
  String get cbTare => 'Carton (kg)';

  @override
  String get cbPacking => 'Packing (kg)';

  @override
  String get cbCartonKg => 'One carton';

  @override
  String get cbFrom => 'From';

  @override
  String get cbFromNone => 'Not known';

  @override
  String get cbFromMeasured => 'Put in';

  @override
  String get cbFromWeb => 'Catalog / web';

  @override
  String get cbFromPl => 'Past PLs';

  @override
  String get cbFromFamily => 'same series';

  @override
  String cbEstimate(String v) {
    return 'est. $v';
  }

  @override
  String cbPackingStd(String v) {
    return 'Put in the usual packing ($v kg)';
  }

  @override
  String get paiSettings => 'Pallet and packing settings';

  @override
  String get paiCartons => 'Cartons (pieces, size, carton)';

  @override
  String paiPlan(String m3, String kg, int n, int h) {
    return 'About $m3 m³ · $kg kg in all → at least $n pallets (up to $h cm high)';
  }

  @override
  String paiPlanKnown(int known, int unknown) {
    return 'Cartons known for $known products; $unknown estimated with a typical carton';
  }

  @override
  String paiPalletFig(int c, int h) {
    return 'about $c cartons · about $h cm high';
  }

  @override
  String cbAiLookup(int n) {
    return 'Ask the AI for the missing ($n)';
  }

  @override
  String cbAiFound(int n, int of) {
    return 'The AI found $n cartons (looked for $of)';
  }

  @override
  String get cbFromEstimate => 'AI estimate';

  @override
  String cbAiResult(int n, int e, int of) {
    return 'Cartons: $n found on the web, $e estimated by the AI ($of looked up)';
  }

  @override
  String paiCartonAuto(int n) {
    return 'Looking up the cartons of $n products (the web, else the AI estimates)';
  }

  @override
  String paiCartonAutoDone(int n, int e) {
    return 'Cartons: $n from the web, $e estimated by the AI (check and correct them in “Cartons”)';
  }

  @override
  String get rvNav => 'Deliveries in';

  @override
  String get rvNavHelp =>
      'Put in a supplier\'s delivery note and allot each line to the order it is for (several orders at once too)';

  @override
  String get rvTitle => 'Deliveries in (supplier delivery notes)';

  @override
  String get rvHelp =>
      'Even when a supplier delivers several orders at once, each line of the delivery note is allotted to the order it is for: sure when a class code or order date is written on it, else a guess (amber) from the orders still owed it. Check a guess later: keep it, or move it to another order. More than ordered, or not ordered at all (red), is held back.';

  @override
  String get rvNew => 'Put in a delivery note';

  @override
  String get rvNone => 'No deliveries recorded yet';

  @override
  String get rvSupplier => 'Supplier';

  @override
  String get rvReceivedOn => 'Received on';

  @override
  String get rvDocNo => 'Delivery note no.';

  @override
  String get rvPickFile => 'Choose the delivery note (Excel, PDF, picture)';

  @override
  String get rvPickFirst => 'Choose the supplier first';

  @override
  String get rvColProduct => 'Product';

  @override
  String get rvColQty => 'Qty';

  @override
  String get rvColOrderDate => 'Order date (on the paper)';

  @override
  String get rvColWhere => 'For which order';

  @override
  String get rvSure => 'Sure';

  @override
  String get rvGuess => 'Guess';

  @override
  String get rvBasisClassCode => 'Class code';

  @override
  String get rvBasisOrderDate => 'Order date';

  @override
  String get rvBasisOnlyOne => 'The only order owed it';

  @override
  String get rvBasisExactQty => 'Count matches what is owed';

  @override
  String get rvBasisFifo => 'Oldest order first';

  @override
  String get rvBasisManual => 'Chosen by a person';

  @override
  String rvExtra(int n) {
    return 'Extra $n (more than ordered)';
  }

  @override
  String rvUnknown(int n) {
    return 'Not ordered $n (on no order)';
  }

  @override
  String get rvNoteClass => 'No order matches the class code on the paper';

  @override
  String get rvNoteDate => 'No order matches the order date on the paper';

  @override
  String get rvReplan => 'Allot again';

  @override
  String get rvSave => 'Record the delivery';

  @override
  String rvSaved(String no) {
    return '$no recorded';
  }

  @override
  String rvSummary(int lines, int qty, int unsure, int over) {
    return '$lines lines, $qty pcs (guess $unsure, extra/not ordered $over)';
  }

  @override
  String rvCases(int n) {
    return '$n orders';
  }

  @override
  String rvOrderChip(String no, String date) {
    return '$no (ordered $date)';
  }

  @override
  String rvCompare(String wished, String available, String reply,
      String delivered, String left) {
    return 'Wished $wished · answered $available · final $reply · in $delivered · left $left';
  }

  @override
  String rvThis(int n) {
    return 'This time $n';
  }

  @override
  String get rvConfirmGuess => 'Keep as it is';

  @override
  String get rvMove => 'To another order';

  @override
  String get rvAssign => 'Put on an order';

  @override
  String get rvMoveTitle => 'Which order is it for?';

  @override
  String get rvMoveNone => 'No order is waiting for this product';

  @override
  String rvUnsureShort(int n) {
    return 'guess $n';
  }

  @override
  String rvOwedLeft(int n) {
    return '$n left';
  }

  @override
  String get odayFromName => 'From the date in the file name';

  @override
  String get odayFromFile => 'From a date in the file (none in its name)';

  @override
  String get odayFromMade =>
      'From when the file was made (no date in its name or content)';

  @override
  String get odayFromUpload => 'The day the file was put in (no date found)';

  @override
  String get blNav => 'Supplier bills';

  @override
  String get blNavHelp =>
      'Record supplier bills, allot them to orders, and check them against what came, the prices and the amount. Record payments here too.';

  @override
  String get blTitle => 'Bills by supplier';

  @override
  String get blHelp =>
      'A supplier may bill many orders on one bill. Reading it allots each line to an order (sure by 識別コード, order date or a single order; otherwise a guess: orders whose goods came and are not billed, oldest first). A bill counts nothing as delivered. Its amount is shared among the orders by the value of their goods and shows on each order as billed / unpaid.';

  @override
  String get blNew => 'Record a bill';

  @override
  String get blNone => 'No bills yet';

  @override
  String get blDocDate => 'Bill date';

  @override
  String get blDocNo => 'Bill no.';

  @override
  String get blAmount => 'Amount (incl. tax)';

  @override
  String get blDueOn => 'Due date';

  @override
  String get blPickFile => 'Choose the bill file';

  @override
  String get blColPrice => 'Unit price';

  @override
  String blLinesValue(String v) {
    return 'Lines total $v';
  }

  @override
  String get blTaxExact => 'Amount = lines total';

  @override
  String get blTax10 => 'Amount = lines total + 10% tax';

  @override
  String get blTax8 => 'Amount = lines total + 8% tax';

  @override
  String blTaxOff(String v) {
    return 'The amount does not match the lines (lines $v)';
  }

  @override
  String blBeforeGoods(String d, String b) {
    return 'Billed before the goods came (came $d, billed $b)';
  }

  @override
  String blOverOrdered(String o, String b) {
    return 'Billed more than ordered (ordered $o, billed $b)';
  }

  @override
  String blPriceDiffers(String p) {
    return 'Differs from the order price $p';
  }

  @override
  String blCompare(String o, String d, String b) {
    return 'Ordered $o · came $d · billed $b';
  }

  @override
  String get blSave => 'Save the bill';

  @override
  String blSaved(String no) {
    return 'Bill $no saved';
  }

  @override
  String get blUnpaid => 'Unpaid';

  @override
  String blPaid(String date) {
    return 'Paid $date';
  }

  @override
  String get blShares => 'Share per order';

  @override
  String get blPay => 'Record the payment';

  @override
  String get blPayOn => 'Paid on';

  @override
  String get blPayAmount => 'Amount paid';

  @override
  String get blPayFile => 'Choose the transfer slip';

  @override
  String get blPayOff => 'Take the payment off';

  @override
  String get blPayRule =>
      'One payment per bill. If you paid in parts, enter the total.';

  @override
  String blPayShort(String v) {
    return 'Paid $v less than billed';
  }

  @override
  String blUnbilledTitle(int n) {
    return 'Came and not billed yet ($n)';
  }

  @override
  String blUnbilledRow(String order, String code, String d, String b) {
    return '$order  $code  came $d · billed $b';
  }

  @override
  String blFromBill(String no) {
    return 'This is a share of the supplier bill $no. Change it on the bill.';
  }

  @override
  String get blOpenBill => 'Open the bill';

  @override
  String get blManyOrders =>
      'A bill for several orders is best recorded under “Supplier bills”: it is allotted and shared per order.';

  @override
  String get blPickTitle => 'Choose the order';

  @override
  String get blPickNone => 'No order of this product is left to bill';

  @override
  String blOwed(String n) {
    return '$n left to bill';
  }

  @override
  String get blFreight => 'Carriage';

  @override
  String get blCarry => 'Carried over';

  @override
  String blUnpriced(int n) {
    return '$n lines with no price are left out of the total';
  }

  @override
  String get blUnitPieces => 'Pieces';

  @override
  String blUnitCases(int n) {
    return 'Cases ($n each)';
  }

  @override
  String blCasesAuto(String n) {
    return 'The pieces did not fit the order: counted in cases ($n)';
  }

  @override
  String get blFreeItem => 'Free item (not ordered)';

  @override
  String get blAlsoReceipt => 'Record the goods received from this paper too';

  @override
  String get blAlsoReceiptHelp =>
      'For a bill that is also the delivery note: the counts go to the orders as received.';

  @override
  String blAlsoReceiptSaved(String no) {
    return 'Receipt $no recorded too';
  }

  @override
  String blPayRest(String prev, String now) {
    return 'Added $now to the $prev paid before (the rest)';
  }

  @override
  String blPaySplit(String total) {
    return 'The transfer of $total is more than this bill: it is recorded on the bills chosen below too';
  }

  @override
  String blPayWith(String no, String amount) {
    return '$no ($amount) paid by the same transfer';
  }

  @override
  String get blFromText => 'Read from the slip\'s text (no AI)';

  @override
  String get rvBasisOrderCode => 'Order no. (注番)';

  @override
  String get rvBasisNearDate => 'Order date close';

  @override
  String get rvNoteOrderCode => 'No order has the 注番 on the paper';

  @override
  String rvNoteNear(int n) {
    return 'Put on the order $n days off the date';
  }

  @override
  String rvOrderCode(String code) {
    return '注番 $code';
  }

  @override
  String get pcOrderCode => 'Supplier order no. (注番)';

  @override
  String get pcOrderCodeHelp =>
      'e.g. 10E. Papers with this 注番 go to this order. Left empty, it is learnt from the answer\'s subject 【10E】 or from receipts.';

  @override
  String get dblTitle => 'Double payment report';

  @override
  String dblSubtitle(String supplier, String day, String amount) {
    return '$supplier: the bill of $day ($amount) was paid twice';
  }

  @override
  String dblFooter(String supplier, String amount) {
    return 'Double payment report — $supplier $amount';
  }

  @override
  String get dblTwiceAmount => 'Paid twice';

  @override
  String get dblNow => 'Now';

  @override
  String dblStateRefunded(String day) {
    return 'Refunded on $day → nothing left (settled)';
  }

  @override
  String dblStateTwice(String refunded, String amount) {
    return 'Not refunded yet ($refunded of $amount)';
  }

  @override
  String dblSeeEvidence(String n) {
    return 'See evidence $n';
  }

  @override
  String get dblWhat => 'What happened';

  @override
  String dblWhat1(String day, String amount, String paidOn) {
    return 'The bill of $day ($amount) was paid on $paidOn.';
  }

  @override
  String dblWhat2(String day, String carry, String amount) {
    return 'The bill of $day did not have that payment yet: $carry was carried over into its amount $amount.';
  }

  @override
  String dblWhat3(String paidOn, String paid, String twice, String goods) {
    return '$paid was paid on $paidOn, so the carried-over $twice was paid twice (only this bill\'s $goods was due).';
  }

  @override
  String dblWhat4(String day, String amount) {
    return 'The supplier\'s bill of $day shows $amount (paid too much).';
  }

  @override
  String dblWhat5(String day, String amount) {
    return '$amount was refunded on $day.';
  }

  @override
  String get dblCalc => 'The sums';

  @override
  String get dblCalcPaid => 'Paid in all';

  @override
  String get dblCalcBilled => 'Truly billed';

  @override
  String get dblCalcOver => 'Paid too much';

  @override
  String get dblCalcRefund => 'Refunded';

  @override
  String get dblCalcLeft => 'Left';

  @override
  String get dblLegend => 'Colours';

  @override
  String get dblLegendRed => 'Red: what was paid twice';

  @override
  String get dblLegendBlue => 'Blue: the second bill and its goods';

  @override
  String get dblLegendYellow => 'Yellow: day, payee, done (when, to whom)';

  @override
  String get dblLegendName => 'File names are boxed in the same colours.';

  @override
  String get dblFlow => 'Flow';

  @override
  String get dblFlowHelp =>
      'Left to right. The numbers are the evidence numbers.';

  @override
  String get dblFlowBill1 => 'The bill came';

  @override
  String get dblFlowPay1 => 'First payment';

  @override
  String dblFlowBill2(String carry, String goods) {
    return 'The bill came without the payment before: carried over $carry + this bill $goods';
  }

  @override
  String dblFlowPay2(String twice) {
    return 'Paid as billed → the carried-over $twice paid a second time';
  }

  @override
  String get dblFlowOver => 'The supplier\'s bill shows it paid too much';

  @override
  String get dblFlowRefund => 'Refunded by the supplier';

  @override
  String dblEvidence(String n) {
    return 'Evidence $n';
  }

  @override
  String get dblWhere => 'Where it was paid twice';

  @override
  String dblWhere1(String evidence) {
    return 'The second bill ($evidence) did not have the payment before yet: what was paid stayed in its carry-over.';
  }

  @override
  String dblWhere2(String day, String goods) {
    return 'Had the carry-over been seen as paid, only $goods of the bill of $day was to be paid.';
  }

  @override
  String get dblNoFile => 'No file of this paper';

  @override
  String dblEvBill(String day, String amount) {
    return 'Bill of $day ($amount)';
  }

  @override
  String dblEvBillCarry(String day, String amount) {
    return 'Bill of $day ($amount, with the carry-over)';
  }

  @override
  String dblEvPay1(String day, String amount) {
    return 'Transfer of $day ($amount, the first payment)';
  }

  @override
  String dblEvPay2(String day, String amount) {
    return 'Transfer of $day ($amount, carry-over and all)';
  }

  @override
  String dblEvOver(String day, String amount) {
    return 'Bill of $day ($amount, paid too much)';
  }

  @override
  String dblEvRefund(String day) {
    return 'Bill of $day (after the refund)';
  }

  @override
  String get dblFileName => 'File';

  @override
  String get dblNoImage => 'This kind of file cannot be shown as a page';

  @override
  String get dblLook => 'What to look at';

  @override
  String dblOnPage(String n) {
    return '(page $n)';
  }

  @override
  String get dblNoBoxes =>
      'Where these are written is not known, so they are not boxed. As read:';

  @override
  String dblFPayDay(String day) {
    return 'Transfer day $day';
  }

  @override
  String dblFDocDate(String day) {
    return 'Bill day $day';
  }

  @override
  String get dblFPayee => 'Payee (the supplier)';

  @override
  String get dblFStatus => 'Status (done)';

  @override
  String dblFSent(String v) {
    return 'Sent $v';
  }

  @override
  String get dblNoteOnce => 'the first time';

  @override
  String dblNoteTwice(String amount, String day) {
    return '$amount of it paid already on $day → the second time';
  }

  @override
  String dblFAmount(String v) {
    return 'Billed $v';
  }

  @override
  String dblNoteFirstPaid(String day, String evidence) {
    return 'paid in full on $day $evidence';
  }

  @override
  String dblNoteCarryPlus(String carry, String goods) {
    return 'carried over $carry + this bill $goods';
  }

  @override
  String get dblNoteOver => 'paid too much';

  @override
  String get dblNoteLeft => 'what is left';

  @override
  String dblFPrev(String v) {
    return 'Billed before $v';
  }

  @override
  String dblNoteBillOf(String day) {
    return 'the bill of $day';
  }

  @override
  String dblFReceived(String v) {
    return 'Received $v';
  }

  @override
  String get dblNoteNotIn => 'the payment before is not in yet';

  @override
  String get dblNoteSum => 'all that was paid';

  @override
  String get dblNoteRefund => 'refunded by the supplier';

  @override
  String dblFCarry(String v) {
    return 'Carried over $v';
  }

  @override
  String get dblNoteStillCarried => 'what was paid still carried';

  @override
  String dblFPurchase(String v) {
    return 'This bill\'s goods $v';
  }

  @override
  String dblFTax(String v) {
    return 'Tax $v';
  }

  @override
  String dblFPayment(String v) {
    return 'Payment $v';
  }

  @override
  String dblCardTwice(String amount, String day) {
    return 'Paid twice: $amount (the bill of $day)';
  }

  @override
  String dblCardWarn(String carry, String day, String toPay) {
    return 'The carry-over $carry was paid with the bill of $day: pay $toPay now';
  }

  @override
  String dblCardRefunded(String amount, String day) {
    return 'The double payment of $amount was refunded on $day';
  }

  @override
  String dblCardRefunding(String refunded, String amount) {
    return 'Refunded $refunded of $amount';
  }

  @override
  String get dblMake => 'Make the report';

  @override
  String get dblMaking => 'Making the report…';

  @override
  String get dblListTitle => 'Paid twice';

  @override
  String dblPayNote(String already, String toPay) {
    return 'The carry-over $already is paid already: set to $toPay';
  }

  @override
  String get blNoPayNeeded => 'Nothing to pay';

  @override
  String blOverPaid(String v) {
    return 'Paid too much: $v (to be given back)';
  }

  @override
  String get aikTitle => 'AI (Gemini) keys';

  @override
  String get aikHelp =>
      'Keys are kept encrypted on the server; once registered, only the name and the last four characters are shown. The spending cap is set in Google AI Studio. Only the system administrator can use this part.';

  @override
  String get aikAdd => 'Add a key';

  @override
  String aikReadingNow(String name) {
    return 'Key for reading: $name';
  }

  @override
  String aikLookupNow(String name) {
    return 'Key for size and weight lookups: $name';
  }

  @override
  String get aikServerKey => 'the server\'s key (GEMINI_API_KEY)';

  @override
  String get aikSameAsReading => 'the same as reading';

  @override
  String get aikBackToServer => 'Back to the server\'s key';

  @override
  String get aikLookupSame => 'Same as reading';

  @override
  String get aikNone => 'No key is registered yet';

  @override
  String get aikInReading => 'Used for reading';

  @override
  String get aikInLookup => 'Used for lookups';

  @override
  String get aikTierFree => 'Free tier';

  @override
  String get aikTierPaid => 'Paid';

  @override
  String get aikTierUnknown => 'Tier unknown';

  @override
  String aikModel(String model) {
    return 'Model: $model';
  }

  @override
  String aikLast(String at, String result) {
    return 'Last call $at: $result';
  }

  @override
  String get aikLastOk => 'succeeded';

  @override
  String get aikErrQuota => 'cap or quota reached';

  @override
  String get aikErrAuth => 'key not valid (auth error)';

  @override
  String get aikErrOverload => 'overloaded';

  @override
  String get aikErrNetwork => 'network error';

  @override
  String get aikErrNoKey => 'no key';

  @override
  String get aikErrOther => 'error';

  @override
  String aikDay(String calls, String failed) {
    return 'Last 24 hours: $calls calls ($failed failed)';
  }

  @override
  String get aikPing => 'Test connection';

  @override
  String aikPingOk(String model, String ms) {
    return 'Connected ($model, $ms ms)';
  }

  @override
  String aikPingNg(String reason) {
    return 'Could not connect: $reason';
  }

  @override
  String get aikUseReading => 'Use for reading';

  @override
  String get aikUseLookup => 'Use for lookups';

  @override
  String get aikEdit => 'Edit';

  @override
  String get aikRetire => 'Remove';

  @override
  String aikRetireAsk(String name) {
    return 'Remove \"$name\"? The key kept on the server is erased too and cannot be brought back. If it is in use, reading goes back to the server\'s key and lookups to the reading key.';
  }

  @override
  String get aikAddTitle => 'Add a key';

  @override
  String get aikEditTitle => 'Edit the key';

  @override
  String get aikFLabel => 'Name';

  @override
  String get aikFKey => 'API key';

  @override
  String get aikFNewKey => 'New key (only to replace it)';

  @override
  String get aikFTier => 'Tier';

  @override
  String get aikFModel => 'Model (blank: the usual one)';

  @override
  String get aikFNote => 'Note';

  @override
  String get aikFPurpose => 'Use';

  @override
  String get aikPurposeReading => 'Reading files';

  @override
  String get aikPurposeLookup => 'Size and weight lookups';

  @override
  String get aikFUse => 'Use it for this now';

  @override
  String get aikNeedLabel => 'Enter a name';

  @override
  String get aikBadKey =>
      'This does not look like an API key (20 characters or more, no spaces)';

  @override
  String get aikKeyNote =>
      'The key is not shown again after saving. Do not paste it in chats or emails.';

  @override
  String get aikSave => 'Save';

  @override
  String get aikCancel => 'Cancel';

  @override
  String get aikSaved => 'Saved';

  @override
  String get aikSwitched => 'Switched';

  @override
  String get aikRetired => 'Removed';

  @override
  String aikLoadFailed(String message) {
    return 'Could not load the keys: $message';
  }

  @override
  String aikSpareNow(String name) {
    return 'Spare key: $name';
  }

  @override
  String get aikNoSpare => 'none';

  @override
  String get aikSpareHelp =>
      'When the key in use is refused, limited or invalid, the same call is made again at once with the spare key. After 10 minutes the chosen key is tried again. A connection test never uses the spare.';

  @override
  String get aikIsSpare => 'Spare';

  @override
  String get aikMakeSpare => 'Make spare';

  @override
  String get aikUnspare => 'Stop using as spare';

  @override
  String get aikTripped => 'Refused or limited (10 min)';

  @override
  String aikSpareInUse(String name, String spare) {
    return '$name was refused or limited, so the spare $spare is in use for now';
  }

  @override
  String get aikSpareSet => 'Spare key changed';

  @override
  String dblFMemo(String note) {
    return 'Handwritten: \"$note\"';
  }

  @override
  String dblFMemoBeside(String note, String v) {
    return 'Handwritten: \"$note\" (row of $v)';
  }

  @override
  String dblNoteWritten(String note) {
    return 'Remark: \"$note\"';
  }

  @override
  String dblNoteNamesPay1(String day, String ev) {
    return '= the first transfer on $day $ev';
  }

  @override
  String dblNoteNamesPay2(String day, String ev) {
    return '= the second transfer on $day $ev';
  }

  @override
  String dblWhatNotes(String day, String notes) {
    return 'The supplier\'s bill of $day has, by hand: $notes.';
  }

  @override
  String dblWhatNotesBoth(String day, String notes) {
    return 'The supplier\'s bill of $day has, by hand: $notes. The supplier received both transfers too.';
  }

  @override
  String dblCardNote(String day, String note, String amount) {
    return 'Handwritten on the bill of $day: \"$note\" $amount';
  }

  @override
  String get pckSetAside => 'Mark as fine';

  @override
  String get pckSetAsideTitle => 'Mark this as fine?';

  @override
  String get pckSetAsideHelp =>
      'Only when you checked and it is not a double payment. A reason helps later.';

  @override
  String get pckSetAsideNote => 'Reason (optional)';

  @override
  String get pckSetAsideDone => 'Marked as fine';

  @override
  String get pckClear => 'Double payment check: clear';

  @override
  String get pckFailed => 'The double payment check could not run';

  @override
  String get pckFoundTitle => 'Possible double payment';

  @override
  String get pckFoundHelp =>
      'The paper just added was checked. Make the report below (the flow, the sums, where to look on each paper) right away.';

  @override
  String get pckClose => 'Close';

  @override
  String pckRefunded(String amount, String day) {
    return 'The $amount paid too much was given back on $day';
  }

  @override
  String pckSameWarn(String day, String amount) {
    return 'The same bill ($day, $amount) is registered twice. Pay it only once';
  }

  @override
  String pckSameTwice(String day, String amount) {
    return 'The same bill ($day) may have been paid twice: $amount';
  }

  @override
  String pckOverTwice(String day, String amount, String due) {
    return 'The bill of $day may have been paid $amount too much (it asks $due)';
  }

  @override
  String pckSupplierTwice(String day, String amount) {
    return 'The supplier\'s paper of $day shows $amount paid too much';
  }

  @override
  String pckSubCarryWarn(String supplier, String day, String amount) {
    return '$supplier: the bill of $day, $amount, about to be paid twice (not paid yet)';
  }

  @override
  String pckSubSame(String supplier, String day, String amount) {
    return '$supplier: the same bill ($day, $amount) twice';
  }

  @override
  String pckSubOver(String supplier, String day, String amount) {
    return '$supplier: the bill of $day paid $amount too much';
  }

  @override
  String pckSubSupplier(String supplier, String day, String amount) {
    return '$supplier: the supplier\'s paper of $day shows $amount paid too much';
  }

  @override
  String get pckAtRisk => 'At risk of being paid twice';

  @override
  String pckStateWarn(String toPay) {
    return 'Not paid yet → pay only $toPay';
  }

  @override
  String get pckStateWarnSame => 'Not paid yet → do not pay the second';

  @override
  String pckHowNo(String no) {
    return 'the same bill number $no';
  }

  @override
  String get pckHowFile => 'the same file';

  @override
  String get pckHowDayAmount => 'the same day and amount';

  @override
  String pckWhatCarryWarn(String toPay) {
    return 'Not paid yet. Pay only $toPay (not the 繰越 already paid).';
  }

  @override
  String pckWhatSame1(String day, String amount) {
    return 'The bill of $day, $amount, was registered.';
  }

  @override
  String pckWhatSame2(String how) {
    return 'The same bill was registered again ($how).';
  }

  @override
  String pckWhatSamePaid(String paidOn, String paid) {
    return 'On $paidOn the second was paid too: $paid.';
  }

  @override
  String get pckWhatSameWarn => 'The second is not paid yet. Do not pay it.';

  @override
  String pckWhatOver1(String day, String amount, String due) {
    return 'The bill of $day, $amount (to pay: $due).';
  }

  @override
  String pckWhatOver2(String paidOn, String paid, String over) {
    return 'On $paidOn, $paid was paid: $over too much.';
  }

  @override
  String pckWhatSupplier(String day, String amount) {
    return 'The supplier\'s paper of $day shows $amount paid too much (a minus bill or 繰越, or more received than last month\'s bill).';
  }

  @override
  String get pckWhatSupplierAsk =>
      'Ask the supplier which payment was too much.';

  @override
  String get pckCalcBill => 'This bill';

  @override
  String get pckCalcAlready => 'Of it, 繰越 already paid';

  @override
  String get pckCalcToPay => 'To pay';

  @override
  String get pckCalcFirst => 'First';

  @override
  String get pckCalcSecond => 'Second (the same bill)';

  @override
  String get pckCalcOnce => 'Truly to pay';

  @override
  String pckFlowPayOver(String over) {
    return 'Paid $over more than asked';
  }

  @override
  String get pckFlowSameAgain => 'The same bill again';

  @override
  String get pckFlowPayAgain => 'The same bill paid a second time';

  @override
  String get pckFlowSupplier => 'Paid too much, says the supplier';

  @override
  String pckWhereSame(String how) {
    return 'The same bill ($how) was registered twice. Pay one only and set the other right.';
  }

  @override
  String pckWhereOver(String due, String paid) {
    return '$due was to be paid, but $paid was paid.';
  }

  @override
  String get pckWhereSupplier =>
      'Only the supplier\'s paper shows it. Check it against our payments.';

  @override
  String get pcrTitle => 'Double-payment reports';

  @override
  String get pcrHelp =>
      'When registering or paying a bill raises a possible double payment, its report (PDF) is made automatically in the background. Save the finished ones here.';

  @override
  String pcrReady(String at) {
    return 'Made $at';
  }

  @override
  String get pcrMaking => 'Making…';

  @override
  String get pcrWaiting => 'Waiting to be made';

  @override
  String get pcrRemaking => 'Changed since; being made again';

  @override
  String pcrFailed(String error) {
    return 'Could not be made: $error';
  }

  @override
  String get pcrSave => 'Save report';

  @override
  String get pcrAgain => 'Make again';

  @override
  String get pcrOpenBill => 'Open bill';

  @override
  String pcrMade(String who) {
    return 'Double-payment report ready ($who)';
  }

  @override
  String get pcrSee => 'See on dashboard';

  @override
  String get prnStKnowledge => 'Look up weights and sizes';

  @override
  String get prnStCartons => 'Cartons and pallet limits';

  @override
  String get prnStExamples => 'Gather past examples and rules';

  @override
  String get prnStAi => 'The AI sorts onto pallets';

  @override
  String get prnStCheck => 'Check counts, weight, height';

  @override
  String get prnStHarness => 'Mend the rules and retry';

  @override
  String get prnStSplit => 'Split pallets too tall';

  @override
  String get prnStSave => 'Save';

  @override
  String prnProgress(
      String pct, String step, String steps, String stage, String secs) {
    return '$pct% of the whole ($step/$steps $stage) · $secs s';
  }

  @override
  String prnStarting(String secs) {
    return 'Starting… ($secs s)';
  }

  @override
  String get prnCancel => 'Stop';

  @override
  String get prnCancelled => 'Stopped the AI\'s sorting';

  @override
  String prnLastFailed(String stage, String cause) {
    return 'Last run could not be made (at $stage): $cause';
  }

  @override
  String prnLastCancelled(String stage) {
    return 'Last run was stopped (at $stage)';
  }

  @override
  String prnFix(String fix) {
    return 'What to do: $fix';
  }

  @override
  String get prnSeeLog => 'See run log';

  @override
  String get prnTab => 'Run log';

  @override
  String get prnLogHelp =>
      'Each run of sorting onto pallets by the AI. When one could not be made: at which step, why, and what to do.';

  @override
  String get prnOnlyFailed => 'Failed only';

  @override
  String get prnNone => 'No runs yet';

  @override
  String prnSummary(String n, String done, String failed, String cancelled) {
    return 'Last $n: done $done · failed $failed · stopped $cancelled';
  }

  @override
  String get prnImprove => 'To improve (most frequent causes first)';

  @override
  String prnImproveRow(String cause, String n, String fix) {
    return '$cause × $n → $fix';
  }

  @override
  String get prnStatusRunning => 'Running';

  @override
  String get prnStatusDone => 'Done';

  @override
  String get prnStatusFailed => 'Failed';

  @override
  String get prnStatusCancelled => 'Stopped';

  @override
  String get prnStatusLost => 'Cut off';

  @override
  String prnRunDone(String pallets, String secs) {
    return '$pallets pallets · $secs s';
  }

  @override
  String prnRunAt(String stage, String cause) {
    return 'At $stage: $cause';
  }

  @override
  String prnRunProducts(String n) {
    return '$n products';
  }

  @override
  String get prnError => 'The error';

  @override
  String get prnCauseQuota => 'The AI\'s usage limit was reached';

  @override
  String get prnCauseKey => 'The AI key was refused';

  @override
  String get prnCauseTimeout => 'It ran out of time';

  @override
  String get prnCauseAiDown => 'The AI is busy or not answering';

  @override
  String get prnCauseBadAnswer => 'The AI\'s answer could not be read';

  @override
  String get prnCauseNoPallets => 'The AI gave no pallets';

  @override
  String get prnCauseSave => 'The proposal could not be saved';

  @override
  String get prnCauseNetwork => 'The connection was lost';

  @override
  String get prnCauseLost =>
      'Cut off part way (likely the server\'s time limit)';

  @override
  String get prnCauseCancelled => 'Stopped';

  @override
  String get prnCauseOther => 'Another error';

  @override
  String get prnFixQuota =>
      'Switch to the spare key in AI settings, or raise the limit in Google AI Studio.';

  @override
  String get prnFixKey =>
      'Check the key in AI settings (invalid, expired or restricted).';

  @override
  String get prnFixTimeout =>
      'Many products take long: narrow by period or order and sort in two goes; shorter conditions help too.';

  @override
  String get prnFixAiDown => 'Wait a few minutes and try again.';

  @override
  String get prnFixBadAnswer =>
      'Try again; if it keeps happening, sort the products in parts.';

  @override
  String get prnFixNoPallets =>
      'Add carton details (pieces, size) to help it; check the conditions are not too strict.';

  @override
  String get prnFixSave => 'Check rights and the connection, then try again.';

  @override
  String get prnFixNetwork =>
      'Check the connection and try again; keep the screen open until it ends.';

  @override
  String get prnFixLost =>
      'Sort the products in parts; if it continues, show the run log to an administrator.';

  @override
  String get prnFixOther => 'Pass the error on to an administrator.';

  @override
  String suaAutoChip(String name) {
    return '$name (new supplier, registered on save)';
  }

  @override
  String suaAutoText(String name) {
    return '\"$name\" is not a supplier yet. It is registered as a new supplier when you save (if wrong, merge or split it later on the Suppliers screen).';
  }

  @override
  String get suaRename => 'Fix the name';

  @override
  String get suaNoAuto => 'Don\'t register automatically';

  @override
  String suaLike(String name, String same, String total) {
    return '$same/$total part numbers match $name\'s orders — use $name';
  }

  @override
  String get suaAutoTip => 'Supplier registered automatically from a file';

  @override
  String suaSimilarTip(String found, String name) {
    return '\"$found\" in the file is close to $name, so $name was chosen';
  }

  @override
  String suaSimilarFileTip(String name) {
    return 'No supplier name in the file, but most part numbers match $name\'s orders, so $name was chosen';
  }

  @override
  String suaRegistered(String name) {
    return 'Supplier \"$name\" registered automatically';
  }

  @override
  String get suaNav => 'Suppliers';

  @override
  String get suaNavHelp =>
      'Suppliers: check those registered from files, merge, split, undo';

  @override
  String get suaTitle => 'Suppliers';

  @override
  String get suaReload => 'Reload';

  @override
  String get suaHelp =>
      'Suppliers found in file names or contents are registered automatically (yellow frame). Merge when one company became two; split when another company\'s orders got mixed in. Both can be undone from the history below.';

  @override
  String get suaNoRight => 'Only people who manage orders can merge or split';

  @override
  String get suaSearch => 'Filter by name, alias or file name';

  @override
  String get suaShowMerged => 'Show merged';

  @override
  String suaAutoCount(String n) {
    return '$n registered automatically';
  }

  @override
  String get suaEmpty => 'No suppliers yet';

  @override
  String get suaHistory => 'Merge and split history';

  @override
  String get suaHistoryNone => 'No merges or splits yet';

  @override
  String suaHistMerge(String from, String into) {
    return 'Merged \"$from\" into \"$into\"';
  }

  @override
  String suaHistSplit(String from, String into, String cases) {
    return 'Split from \"$from\" to \"$into\" ($cases cases)';
  }

  @override
  String suaMoved(String n) {
    return '$n rows moved';
  }

  @override
  String suaAliasesMoved(String names) {
    return 'Aliases: $names';
  }

  @override
  String suaKept(String n) {
    return '$n rows stayed (the target has the same already)';
  }

  @override
  String suaUndoneAt(String day) {
    return 'Undone on $day';
  }

  @override
  String get suaUndo => 'Undo';

  @override
  String suaUndoAsk(String kind) {
    return 'Undo this $kind? The orders, bills, prices and aliases moved go back to where they were.';
  }

  @override
  String get suaKindMerge => 'merge';

  @override
  String get suaKindSplit => 'split';

  @override
  String get suaUndone => 'Undone';

  @override
  String get suaActions => 'Merge or split';

  @override
  String get suaMerge => 'Merge';

  @override
  String get suaSplit => 'Split';

  @override
  String get suaAutoBadge => 'Auto-registered';

  @override
  String suaAutoFrom(String found, String file) {
    return '\"$found\" registered from $file';
  }

  @override
  String suaMergedBadge(String name) {
    return 'Merged into $name';
  }

  @override
  String suaCounts(String orders, String cases, String bills) {
    return '$orders orders · $cases cases · $bills bills';
  }

  @override
  String get suaAliases => 'Aliases';

  @override
  String suaAlike(String name) {
    return 'Similar name: $name';
  }

  @override
  String suaAlikeMerge(String name) {
    return 'Similar name: $name — merge';
  }

  @override
  String suaMergeTitle(String name) {
    return 'Merge \"$name\"';
  }

  @override
  String get suaMergeTarget => 'Merge into (the supplier kept)';

  @override
  String suaMergeAsk(String from, String into) {
    return 'Everything of \"$from\" (orders, bills, prices…) moves to \"$into\"; \"$from\" becomes an alias of \"$into\" and is no longer used. You can undo it from the history.';
  }

  @override
  String suaMergeDone(String from, String into) {
    return 'Merged \"$from\" into \"$into\"';
  }

  @override
  String suaSplitTitle(String name) {
    return 'Split from \"$name\"';
  }

  @override
  String get suaSplitHelp =>
      'Choose another company\'s orders and move them to a new (or existing) supplier. Bills and prices of only those orders move with them.';

  @override
  String get suaSplitOrders => 'Orders to move';

  @override
  String get suaSplitAliases => 'Aliases to move';

  @override
  String get suaSplitInto => 'Move to';

  @override
  String get suaSplitNew => 'A new supplier';

  @override
  String get suaSplitName => 'Name of the new supplier';

  @override
  String suaSplitDone(String n, String name) {
    return 'Moved $n orders to \"$name\"';
  }

  @override
  String get suaSplitNothing => 'Choose orders or aliases to move';

  @override
  String suaLines(String n) {
    return '$n lines';
  }

  @override
  String suaFoundAs(String name) {
    return 'Named \"$name\" in the file';
  }

  @override
  String get suaErrLaterFirst => 'Undo the later merge or split first';

  @override
  String get suaErrSameName => 'The new supplier needs a different name';

  @override
  String get suaErrMerged => 'This supplier is merged already';

  @override
  String get vsTitle => 'Against the step before:';

  @override
  String vsUp(String n) {
    return 'More $n';
  }

  @override
  String vsDown(String n) {
    return 'Fewer $n';
  }

  @override
  String vsZero(String n) {
    return 'Out / 0 $n';
  }

  @override
  String vsNone(String n) {
    return 'No answer $n';
  }

  @override
  String vsUpTip(String before, String now) {
    return 'Step before $before → $now (more)';
  }

  @override
  String vsDownTip(String before, String now) {
    return 'Step before $before → $now (fewer)';
  }

  @override
  String vsZeroTip(String before) {
    return 'Step before $before → 0 / none (out)';
  }

  @override
  String vsNoneTip(String before) {
    return 'Step before $before → no answer in the file';
  }

  @override
  String get bvdTitle => 'Bill against deliveries';

  @override
  String bvdClear(String value) {
    return 'Everything billed has been delivered; nothing undelivered is billed (delivered ¥$value before tax)';
  }

  @override
  String bvdClearAlso(String value) {
    return 'Recorded as delivered from this bill (bill and delivery note in one): ¥$value before tax';
  }

  @override
  String bvdUndelivered(String lines, String qty, String value) {
    return 'Billed but not delivered: $lines items, $qty pcs, ¥$value before tax';
  }

  @override
  String bvdOver(String lines) {
    return 'Billed more than ordered: $lines items';
  }

  @override
  String bvdPrice(String lines) {
    return 'Unit price differs from the order: $lines items';
  }

  @override
  String bvdStray(String lines, String qty) {
    return 'Billed for goods on no order: $lines items, $qty pcs';
  }

  @override
  String get bvdPrepaidHelp =>
      'A supplier paid in advance may bill everything before it arrives. Once the goods are recorded as delivered, this turns blue.';

  @override
  String get oplButton => 'Load your own PL';

  @override
  String get oplNoColumns =>
      'No PL columns found (code or JAN, and quantity). Use Excel (.xlsx) or CSV with a header row.';

  @override
  String get oplReplaceTitle => 'Replace the current packing?';

  @override
  String oplReplaceBody(String qty) {
    return 'The $qty pcs on the pallets are taken off and packed as the PL says.';
  }

  @override
  String get oplReplace => 'Replace';

  @override
  String get oplResultTitle => 'Your PL was loaded';

  @override
  String oplTook(String took, String rows, String qty) {
    return 'Packed: $took pcs (of $qty pcs in $rows PL rows)';
  }

  @override
  String oplTotalOk(String total) {
    return 'The PL total $total pcs matches its rows';
  }

  @override
  String oplTotalOff(String total, String rows) {
    return 'The PL total $total pcs does not match its rows ($rows pcs)';
  }

  @override
  String oplBoxes(String boxes, String kg) {
    return '$boxes cartons, $kg kg together';
  }

  @override
  String get oplNoPallet =>
      'The PL has no pallet column, so everything is on pallet 1. Move lines below if needed.';

  @override
  String oplMissing(String n) {
    return 'Not in the stock: $n rows (not packed)';
  }

  @override
  String oplMany(String n) {
    return 'Could not tell which product: $n rows (several similar codes)';
  }

  @override
  String oplShort(String n) {
    return 'More than is left in stock: $n rows (packed what there is)';
  }

  @override
  String oplShortBy(String qty) {
    return '$qty pcs short';
  }

  @override
  String oplRow(String row) {
    return 'row $row';
  }

  @override
  String get oplKept => 'The file is kept as this shipment\'s PL.';

  @override
  String get oplKeptOnSave =>
      'The file will be kept as this shipment\'s PL when you save it.';

  @override
  String oplLearnt(String n) {
    return 'The packing AI learnt the cartons of $n products (pieces, size, weight).';
  }

  @override
  String get oplOk => 'OK';

  @override
  String get prnStDraft => 'Work out a draft by calculation';

  @override
  String get paeEngine => 'How to sort (trial)';

  @override
  String get paeAuto => 'Auto';

  @override
  String get paeAutoHint =>
      'A draft by calculation, bettered by Gemini; if that fails, by Claude; if both fail, the draft itself.';

  @override
  String get paeGemini => 'Gemini';

  @override
  String get paeClaude => 'Claude';

  @override
  String get paeDraft => 'Calculation only';

  @override
  String get paeDraftHint =>
      'No AI: sorted by calculation from the class code, weight and height (a few seconds).';

  @override
  String get paeSourceDraft => 'Sorted by calculation (the draft)';

  @override
  String get paeSourceGemini => 'The draft bettered by Gemini';

  @override
  String get paeSourceClaude => 'The draft bettered by Claude';

  @override
  String paeTriedOk(String ai, String secs, String moves) {
    return '$ai: ${secs}s, $moves moves';
  }

  @override
  String paeTriedNg(String ai, String why) {
    return '$ai: not used ($why)';
  }

  @override
  String paeMade(String source) {
    return 'Made by: $source';
  }

  @override
  String get ackTitle => 'Claude keys (trial)';

  @override
  String get ackHelp =>
      'Where Gemini cannot do the packing, Claude is tried (a trial of which does better). The newest key is used. Make the key in Anthropic\'s Console and enter it only here.';

  @override
  String get ackAdd => 'Register a Claude key';

  @override
  String get ackNone =>
      'No Claude key yet (packing uses Gemini and calculation only)';

  @override
  String get ackInUse => 'In use';

  @override
  String ackDay(String calls, String failed) {
    return 'Claude in 24 hours: $calls calls ($failed failed)';
  }

  @override
  String ackRetireAsk(String name) {
    return 'Stop using the Claude key “$name”?';
  }

  @override
  String get ackStop => 'Stop using';

  @override
  String get ackStopped => 'No longer used';

  @override
  String get ackModelHint => 'Model (blank: claude-opus-5-5)';

  @override
  String oplHowTitle(String n) {
    return '$n packing list files';
  }

  @override
  String get oplHowBody =>
      'Put them all in one shipment, or make a shipment for each file?\nChoose “A shipment per file” when one order goes out in two or more shipments (large products, for example). When they are put together, the pallets are numbered on, file after file.';

  @override
  String get oplMerge => 'One shipment';

  @override
  String get oplSplit => 'A shipment per file';

  @override
  String oplNoteFile(String file) {
    return 'Own packing list: $file';
  }

  @override
  String get oplFilesTitle => 'Packing lists read in';

  @override
  String oplFileTook(String took, String qty) {
    return '$took pieces put (the list has $qty)';
  }

  @override
  String oplFilePallets(String from, String to) {
    return 'Pallets $from–$to';
  }

  @override
  String oplFileIssues(String missing, String many, String short) {
    return '$missing rows not in stock, $many rows unclear, $short rows more than is left';
  }

  @override
  String oplFileOpen(String id) {
    return 'Open shipment #$id';
  }

  @override
  String get oplFileThis => 'This is the shipment on this screen.';

  @override
  String get oplFileNone => 'No stock left to put, so no shipment was made.';

  @override
  String oplUnread(String n) {
    return 'Files not read: $n (no 品番 or JAN and quantity columns)';
  }

  @override
  String oplSplitDone(String n) {
    return '$n planned shipments made; each holds its stock.';
  }

  @override
  String get picModeOff => 'Without pictures';

  @override
  String get picModeOn => 'With pictures (trial)';

  @override
  String get picHelp =>
      'Tap a picture to add that product as a line. With no code typed, the products that have a picture are shown, newest first.';

  @override
  String get picCatHelp => 'Tap a picture to open its catalog.';

  @override
  String get picGalleryNone =>
      'No product has a picture yet. Collect them from the Excel files kept, or search by code and add one.';

  @override
  String get picNone => 'No picture';

  @override
  String get picOnly => 'Only with a picture';

  @override
  String get picOnlyNone => 'None of these has a picture.';

  @override
  String picLookWeb(String n) {
    return 'Look for pictures on the web ($n)';
  }

  @override
  String picLookDone(String n) {
    return '$n pictures found on the web';
  }

  @override
  String get picFromDocs => 'Collect pictures from the Excel files kept';

  @override
  String picFromDocsAt(String at, String of) {
    return 'Reading Excel files $at/$of';
  }

  @override
  String picFromDocsDone(String files, String n) {
    return '$files Excel files read, $n pictures kept';
  }

  @override
  String picFromDocsFailed(String n) {
    return '$n Excel files could not be opened';
  }

  @override
  String picFromFile(String n) {
    return '$n pictures from the Excel kept as product pictures';
  }

  @override
  String get picAdd => 'Add or replace the picture';

  @override
  String get picZoom => 'Enlarge';

  @override
  String get picSaved => 'Picture kept';

  @override
  String get picNotKept =>
      'The picture was not kept (check the JAN, and that it is under 2 MB)';

  @override
  String get picSrcWeb => 'From the web';

  @override
  String get picSrcFile => 'From an Excel';

  @override
  String get picSrcHand => 'Added by hand';

  @override
  String get picSrcProduct => 'From the product';

  @override
  String get gdsNav => 'Product tree';

  @override
  String get gdsNavHelp => 'Category → kind (Description) → product';

  @override
  String get gdsHelp =>
      'Tap a product to open its page (picture, carton, orders, catalogs). A kind\'s English name is the Description of Goods on the PL and the invoice.';

  @override
  String get gdsSearch => 'Filter by code, JAN, name or Description';

  @override
  String get gdsOpenAll => 'Open all';

  @override
  String get gdsCloseAll => 'Close all';

  @override
  String get gdsPast => 'Also products only on past packing lists';

  @override
  String get gdsExcel => 'Export to Excel';

  @override
  String get gdsUnknown => 'Kind not known (no Description)';

  @override
  String gdsCount(String n) {
    return '$n products';
  }

  @override
  String get gdsNone => 'No product matches.';

  @override
  String get gdsBack => 'Back to the tree';

  @override
  String get gdsNotFound => 'This product was not found.';

  @override
  String get gdsDescription => 'Description (general name)';

  @override
  String get gdsNoDescription => 'None yet';

  @override
  String get gdsHowHand => 'Set by a person';

  @override
  String get gdsHowPl => 'From past packing lists';

  @override
  String get gdsHowAi => 'Given by the AI';

  @override
  String get gdsHowName => 'From the words of its name';

  @override
  String get gdsHowFamily => 'From its series';

  @override
  String get gdsFix => 'Change its kind';

  @override
  String get gdsFixTitle => 'This product\'s kind (Description)';

  @override
  String get gdsFixHelp =>
      'Kept for the next orders. The Description on this code\'s order lines is changed too.';

  @override
  String get gdsPick => 'Choose a kind';

  @override
  String get gdsNew => 'Make a new kind';

  @override
  String get gdsNameEn => 'English name (Description)';

  @override
  String get gdsNameJa => 'Japanese name';

  @override
  String get gdsPath => 'Categories above it (from the top, separated by >)';

  @override
  String get gdsPathHint => 'Stationery > Writing';

  @override
  String get gdsKindTitle => 'Change this kind (all its products)';

  @override
  String get gdsKindHelp =>
      'Changing the English name changes the Description of every order line of this kind.';

  @override
  String get gdsSaved => 'Changed';

  @override
  String get gdsCarton => 'Outer carton';

  @override
  String gdsCartonPcs(String n) {
    return '$n per carton';
  }

  @override
  String get gdsWeight => 'Weight and size (one piece)';

  @override
  String get gdsUnknownValue => 'Not known';

  @override
  String get gdsOrders => 'Orders with this product';

  @override
  String get gdsNoOrders =>
      'In no order of the system yet (found on a past packing list).';

  @override
  String get gdsCatalogs => 'Catalogs that have it';

  @override
  String gdsPlSeen(String n) {
    return '$n times on past packing lists';
  }

  @override
  String get gdsSame => 'See the products of this kind in the tree';

  @override
  String get gdsCategory => 'Category';

  @override
  String dscMissing(String n) {
    return '$n lines have no Description (English general name)';
  }

  @override
  String dscFilling(String n) {
    return 'Giving $n lines without a Description an English name (AI)…';
  }

  @override
  String get paiExcel => 'Check in Excel';

  @override
  String get paiOffice => 'Check in ONLYOFFICE';

  @override
  String get paiCheckNote =>
      'A file to check with: opening it does not save the shipment. The house-format sheet lists carton by carton, as the past packing lists do.';

  @override
  String get paiCheckFile => 'PL-check';

  @override
  String get hplSheet => 'By carton (house format)';

  @override
  String get hplTodoSheet => 'To check';

  @override
  String get hplMixed => 'Mixed carton of remainders';

  @override
  String get hplPart => 'Remainder';

  @override
  String get hplNoPcs => 'Pieces per carton not known (cartons not counted)';

  @override
  String get hplFamily => 'Carton taken from its series';

  @override
  String get hplEstimate => 'Carton estimated by the AI';

  @override
  String get hplBox => 'Carton No.';

  @override
  String get hplBoxes => 'Cartons';

  @override
  String get hplName => 'Description';

  @override
  String get hplVolume => 'Volume (m³)';

  @override
  String get hplWeight => 'Weight (kg)';

  @override
  String get hplNameJa => 'Product name';

  @override
  String get hplNote => 'Note';

  @override
  String get hplTodoWhat => 'What';

  @override
  String get hplTodoWhere => 'Which product';

  @override
  String get hplTodoFix => 'How to put it right';

  @override
  String get hplTodoDesc => 'No Description';

  @override
  String get hplTodoDescFix =>
      'Set its kind in the product tree, or press the English names button';

  @override
  String get hplTodoPcs => 'Carton not known';

  @override
  String get hplTodoPcsFix =>
      'Enter the pieces, size and weight of a carton under Outer cartons';

  @override
  String get hplTodoWeight => 'Weight not known';

  @override
  String get hplTodoWeightFix =>
      'Look the weights up, or enter the carton\'s weight under Outer cartons';

  @override
  String get hplTodoOk => 'Nothing to check';

  @override
  String get plkLearn => 'Learn from finished packing lists';

  @override
  String get plkLearnHelp =>
      'Choose any number of finished packing lists (Excel). The pieces, size and weight of a carton, the Descriptions and how the cartons were made up are learnt for the next proposals.';

  @override
  String plkBusy(String n, String total) {
    return 'Reading… $n / $total';
  }

  @override
  String plkDone(String files) {
    return 'Learnt from $files packing lists';
  }

  @override
  String plkDoneBody(String cartons, String names) {
    return 'Cartons of $cartons codes, Descriptions of $names codes';
  }

  @override
  String plkBad(String files) {
    return 'Not read (no code and quantity headings found): $files';
  }

  @override
  String plkNoPallet(String n) {
    return 'No pallets given, $n cartons';
  }

  @override
  String get etButton => 'Export documents (with orders and bills)';

  @override
  String get etPeriodButton => 'Tax refund list (period)';

  @override
  String get etPeriodPick => 'Choose the taxable period';

  @override
  String get etPeriodDone => 'The refund list was made';

  @override
  String etPeriod(String from, String to) {
    return 'Period $from – $to';
  }

  @override
  String get etSheetExport => 'Export';

  @override
  String get etSheetTrace => 'Trace';

  @override
  String get etSheetByOrder => 'By order';

  @override
  String get etSheetBySupplier => 'By supplier';

  @override
  String get etSheetExports => 'Exports';

  @override
  String get etSheetByCustomer => 'By customer';

  @override
  String get etSheetPurchases => 'Purchases';

  @override
  String get etSheetPurchasesBy => 'Purchases by supplier';

  @override
  String get etColValue => 'Value';

  @override
  String get etShipNo => 'Shipment No.';

  @override
  String get etInvNo => 'Invoice No.';

  @override
  String get etShippedOn => 'Shipped on';

  @override
  String get etConsignee => 'Consignee';

  @override
  String get etOrders => 'Orders in it';

  @override
  String get etInvTotal => 'Invoice total (JPY)';

  @override
  String get etPermitTotal => 'Export permit amount (JPY)';

  @override
  String get etCost => 'Purchase total (excl. tax, JPY)';

  @override
  String get etNotKnown => 'Not known (no amount in the file name, or no file)';

  @override
  String get etPermitLow =>
      'The export permit\'s amount is below the purchase total. Keep papers that explain why';

  @override
  String get etPermitDiffers =>
      'The export permit\'s amount differs from the invoice total';

  @override
  String get etTotal => 'Total';

  @override
  String get etNone => 'None';

  @override
  String get etColDescription => 'Description';

  @override
  String get etColCode => 'Product code';

  @override
  String get etColName => 'Name';

  @override
  String get etColQty => 'Shipped';

  @override
  String get etColOrder => 'Order No.';

  @override
  String get etColCase => 'Case No.';

  @override
  String get etColSupplier => 'Supplier';

  @override
  String get etColBill => 'Supplier\'s bill No.';

  @override
  String get etColBillDay => 'Billed on';

  @override
  String get etColPaidDay => 'Paid on';

  @override
  String get etColPrice => 'Purchase price (excl. tax)';

  @override
  String get etColAmount => 'Purchase amount (excl. tax)';

  @override
  String get etColAmountTax => 'Billed (incl. tax)';

  @override
  String get etColLines => 'Lines';

  @override
  String get etColCount => 'Count';

  @override
  String get etColRegNo => 'Registration No. (T + 13 digits)';

  @override
  String get etColFile => 'Bill\'s file';

  @override
  String get etNoOrigin => 'Goods whose order was not found';

  @override
  String get etNoRegNo =>
      'The supplier\'s registration No. (check on the bill)';

  @override
  String get etNoDay => 'No bill date (check whether it is of the period)';

  @override
  String get etNoAmount => 'No billed amount';

  @override
  String get etAbout1 =>
      'The papers of one export (invoice, packing list, export permit, B/L) and the purchase papers of every order in it.';

  @override
  String get etAbout2 =>
      'The bill numbers in the trace are those entered on the case; where a case has several, all are given.';

  @override
  String get etAbout3 =>
      'The refund is claimed by taxable period, not by order. The purchases include goods not exported yet.';

  @override
  String get etAbout4 =>
      'The purchases are put in the period by the bill\'s date. The deduction goes by the day the goods were received as a rule: check the delivery day of bills near the ends of the period.';

  @override
  String get etAbout5 =>
      'Only bills and shipments entered in this system. Freight, rent, customs brokers\' fees and other expenses are not in it.';

  @override
  String get etAlsoOrders =>
      'This export also holds goods of other orders (the invoice amount is for all of them). See the shipment\'s export documents for each order\'s part';

  @override
  String get suaRegNo => 'Set registration No.';

  @override
  String get suaRegNoLabel => 'Registration No. (T + 13 digits)';

  @override
  String get suaRegNoHelp =>
      'It is on the supplier\'s bill. Leave empty to clear it';

  @override
  String get suaRegNoWrong => 'It does not have 13 digits';

  @override
  String suaRegNoShow(String no) {
    return 'Registration No. $no';
  }

  @override
  String get inpButton => 'Edit invoice prices';

  @override
  String inpButtonN(String n) {
    return 'Edit invoice prices ($n changed)';
  }

  @override
  String get inpTitle => 'Invoice prices';

  @override
  String get inpAbout =>
      'Empty: the same as the purchase price. The purchase price itself is not changed here.';

  @override
  String get inpSearch => 'Filter by name, code, JAN or case';

  @override
  String get inpAll => 'All';

  @override
  String get inpNoName => 'No English name';

  @override
  String inpTargetShown(String n) {
    return 'Applies to: the $n shown';
  }

  @override
  String inpTargetPicked(String n) {
    return 'Applies to: the $n picked';
  }

  @override
  String get inpPrice => 'Price';

  @override
  String get inpSetPrice => 'Set this price';

  @override
  String get inpRate => 'Rate';

  @override
  String get inpSetRate => 'Purchase price × rate';

  @override
  String get inpReset => 'Back to purchase price';

  @override
  String get inpPaste => 'Paste from Excel';

  @override
  String get inpPasteAbout =>
      'Copy the columns of the product code (or JAN) and the price in Excel, and paste them here.';

  @override
  String get inpPasteOk => 'Fill in prices';

  @override
  String inpPasted(String n) {
    return 'Prices filled in for $n';
  }

  @override
  String inpNotFound(String t) {
    return 'Lines not found or not read: $t';
  }

  @override
  String inpNoCost(String n) {
    return '$n have no purchase price and were left as they are';
  }

  @override
  String get inpUndo => 'Undo';

  @override
  String inpCost(String p) {
    return 'Purchase price $p';
  }

  @override
  String inpAmount(String p) {
    return 'Amount $p';
  }

  @override
  String get inpWrong => 'Check the number';

  @override
  String inpTotals(String inv, String cost) {
    return 'Invoice total JPY $inv / purchase total JPY $cost';
  }

  @override
  String inpBelow(String n) {
    return '$n products are below the purchase price. Keep papers that explain why';
  }

  @override
  String get inpRemake => 'Invoice prices saved. Make the invoice again';

  @override
  String get etColInvPrice => 'Invoice price';

  @override
  String get etColInvAmount => 'Invoice amount';

  @override
  String get mnMakePl => 'Packing list';

  @override
  String get mnMakeInv => 'Invoice';

  @override
  String get mnAddPapers => 'Add papers received';

  @override
  String get mnReadFile => 'Read a file';

  @override
  String get mnFromPc => 'From this computer';

  @override
  String get mnMore => 'More';

  @override
  String get mfTrialGroup => 'Trial';

  @override
  String get mfNav => 'Money flow';

  @override
  String get mfNavHelp =>
      'Each transfer, the bills it paid and their orders in one table (trial)';

  @override
  String get mfTrial =>
      'Trial. The current bill screens still work; both keep the same records.';

  @override
  String get mfAdd => 'Add a transfer';

  @override
  String get mfAddDrop => 'Drop the transfer slip here';

  @override
  String get mfAll => 'All';

  @override
  String mfLook(String n) {
    return 'To check $n';
  }

  @override
  String mfUnpaid(String n) {
    return 'Unpaid $n';
  }

  @override
  String mfUnpaidTotal(String amount) {
    return 'Unpaid total ¥$amount';
  }

  @override
  String get mfAnySupplier => 'All suppliers';

  @override
  String get mfSearch => 'Amount, number, supplier, file name';

  @override
  String get mfColTransfer => 'Transfer';

  @override
  String get mfColBill => 'Bill';

  @override
  String get mfColOrder => 'Orders';

  @override
  String get mfColState => 'State';

  @override
  String get mfNotPaid => 'Not paid yet';

  @override
  String get mfNoSlip => 'Paid (no transfer kept)';

  @override
  String mfLeft(String amount) {
    return '¥$amount on no bill yet';
  }

  @override
  String get mfNoBill => 'Not put on any bill yet';

  @override
  String mfPart(String part) {
    return 'of which ¥$part';
  }

  @override
  String mfTogether(String n) {
    return '$n bills paid together';
  }

  @override
  String get mfOverPaid => 'Paid too much';

  @override
  String get mfLate => 'Overdue';

  @override
  String get mfTaxOff => 'Lines and amount differ';

  @override
  String mfStray(String n) {
    return '$n pcs on no order';
  }

  @override
  String get mfNoAmount => 'No amount';

  @override
  String mfRest(String amount) {
    return 'Unpaid ¥$amount';
  }

  @override
  String mfShort(String n) {
    return '$n pcs billed, not delivered';
  }

  @override
  String mfUnsure(String n) {
    return '$n pcs guessed';
  }

  @override
  String get mfNoOrder => 'On no order';

  @override
  String get mfFine => 'Matches';

  @override
  String get mfNothing => 'Nothing here';

  @override
  String get mfRechoose => 'Choose the bills again';

  @override
  String get mfSlip => 'Save the slip';

  @override
  String get mfVoid => 'Undo this transfer';

  @override
  String mfVoidAsk(String amount) {
    return 'Undo the ¥$amount transfer and mark its bills unpaid?';
  }

  @override
  String get mfVoided => 'Transfer undone';

  @override
  String get mfPick => 'Choose the slip (optional)';

  @override
  String get mfAmount => 'Amount sent';

  @override
  String get mfDay => 'Sent on';

  @override
  String get mfWhich => 'Which bills does it pay?';

  @override
  String get mfOneFit => 'Bills that match the amount exactly';

  @override
  String mfManyFits(String n) {
    return 'Several candidates ($n). Choose the right one';
  }

  @override
  String mfFitsShown(String n) {
    return 'Only the nearest $n are shown';
  }

  @override
  String get mfNoFit =>
      'No exact match. Choose below, or keep it without a bill';

  @override
  String mfByHand(String n) {
    return 'Choose by hand ($n unpaid)';
  }

  @override
  String mfOrdersOf(String orders) {
    return 'Orders $orders';
  }

  @override
  String mfSpread(String bill, String amount) {
    return '¥$amount on $bill';
  }

  @override
  String get mfRecord => 'Record';

  @override
  String get mfKeepNoBill => 'Keep without a bill';

  @override
  String mfRecorded(String amount) {
    return 'Transfer of ¥$amount recorded';
  }

  @override
  String get mfTwiceAsk =>
      'A transfer of the same day and amount is recorded already. Record it as another one?';

  @override
  String get mfTwiceYes => 'Record as another';

  @override
  String get mfTwiceNote => 'The same day and amount is recorded already';

  @override
  String get mfRefund =>
      'The file name says a refund. Do not record a refund here';

  @override
  String get mfErrTooMuch => 'The bills come to more than was sent';

  @override
  String get mfErrGone => 'This transfer was undone';

  @override
  String get mfErrAmountDay => 'Enter the amount and the day';

  @override
  String get ibxNav => 'Add papers';

  @override
  String get ibxNavHelp =>
      'Put in any papers at once; each goes to its place (trial)';

  @override
  String get ibxTrial =>
      'Trial. The current ways still work. Here each file is only given a likely place; it is saved after you check it on the next screen.';

  @override
  String get ibxDrop => 'Drop files here (any number)';

  @override
  String get ibxPick => 'Choose files';

  @override
  String get ibxKinds =>
      'Orders, answers, deliveries, bills, slips, PL, INV, permits, B/L';

  @override
  String get ibxKind => 'Kind';

  @override
  String get ibxOrder => 'Order';

  @override
  String get ibxAnswer => 'Supplier\'s answer';

  @override
  String get ibxReply => 'Our reply';

  @override
  String get ibxConfirm => 'Final order';

  @override
  String get ibxDelivery => 'Delivery note';

  @override
  String get ibxBill => 'Bill';

  @override
  String get ibxTransfer => 'Transfer slip';

  @override
  String get ibxPl => 'Packing list';

  @override
  String get ibxInv => 'Invoice';

  @override
  String get ibxPermit => 'Export permit';

  @override
  String get ibxBl => 'B/L, AWB';

  @override
  String get ibxSupplier => 'Supplier';

  @override
  String get ibxCase => 'Which order';

  @override
  String get ibxShipment => 'Which shipment';

  @override
  String get ibxGuess => 'A guess. Please check';

  @override
  String get ibxNoKind => 'Kind unknown. Please choose';

  @override
  String get ibxNoCase => 'No order found';

  @override
  String get ibxNoShipment => 'No shipment yet';

  @override
  String get ibxGoRead => 'Read and check';

  @override
  String get ibxGoPay => 'Match with bills';

  @override
  String get ibxGoKeep => 'Keep with the shipment';

  @override
  String get ibxSorting => 'Finding the kind';

  @override
  String get ibxDone => 'Recorded';

  @override
  String get ibxOpen => 'Open';

  @override
  String get ibxRemove => 'Take off this list';

  @override
  String get ibxClearDone => 'Take off the done ones';

  @override
  String ibxLeft(String n) {
    return '$n left';
  }

  @override
  String get mfChoose => 'Choose the bills';

  @override
  String get mnRegister => 'Register';

  @override
  String get mnSelect => 'Select many';

  @override
  String get mnUseFor => 'Change its use';

  @override
  String get mnAudience => 'For whom';

  @override
  String get odtTodo => 'To do';

  @override
  String odtProducts(String n) {
    return 'Products $n';
  }

  @override
  String get odtSuppliers => 'Suppliers and order';

  @override
  String get odtShip => 'Shipping and papers';

  @override
  String get odtFixRow => 'Choose a row to fix';

  @override
  String get bmTitle => 'Checking the bill';

  @override
  String get bmHelp =>
      'Beside the order and the delivery. Where the reading is wrong, put the count and the price right here.';

  @override
  String get bmWait =>
      'Choose the bill\'s file and it is set against the order and the delivery here.';

  @override
  String get bmColOrdered => 'Ordered';

  @override
  String get bmColCame => 'Delivered';

  @override
  String get bmColBilled => 'Billed';

  @override
  String get bmColAmount => 'Amount';

  @override
  String get bmColResult => 'Result';

  @override
  String get bmMatch => 'Agrees';

  @override
  String bmNotCome(String n) {
    return '$n billed that have not come';
  }

  @override
  String get bmEarly => 'Billed before delivery';

  @override
  String bmOver(String n) {
    return '$n more than ordered';
  }

  @override
  String bmPrice(String p) {
    return 'The order\'s price is $p';
  }

  @override
  String bmLess(String n) {
    return '$n fewer than came';
  }

  @override
  String get bmStray => 'Not on the order';

  @override
  String get bmMixed => 'Two prices for one product';

  @override
  String bmOthers(String n) {
    return '$n on other bills';
  }

  @override
  String bmSumRed(String n) {
    return '$n to look into. Ask the supplier before paying.';
  }

  @override
  String get bmSumEarly =>
      'No delivery recorded yet. Once it is, the bill is set against what came too.';

  @override
  String get bmSumLess =>
      'Some of what came is not billed (another bill may follow).';

  @override
  String get bmSumOk => 'The bill agrees with the order and the delivery.';

  @override
  String get bmSumAmount =>
      'The amount billed and the lines do not agree: a wrong reading, or a wrong bill.';

  @override
  String bmCountAs(String x) {
    return 'Count as \"$x\"';
  }

  @override
  String get bmTakeOff => 'Misread: take this row off';

  @override
  String bmExcept(String v) {
    return 'Compared without carriage and what was owed before ($v)';
  }

  @override
  String bmCaseRed(String n) {
    return '$n where the bill and the delivery do not agree (see the bill)';
  }

  @override
  String get hintOrdered =>
      'Send the purchase order, and record the delivery when the delivery note comes. A bill that comes first can be recorded from \"Record or fix another step\"';

  @override
  String get unSetTitle => 'What has not come';

  @override
  String get unSearchHint => 'Product code, JAN, name, supplier or order no.';

  @override
  String get unFOpen => 'Not here yet';

  @override
  String get unFPast => 'Past our day to ask';

  @override
  String get unFLater => 'Came later';

  @override
  String get unFCancelled => 'Cancelled';

  @override
  String get unFAll => 'All';

  @override
  String get unFDone => 'Came';

  @override
  String get unFStopped => 'Closed without coming';

  @override
  String get unROpen =>
      'Fewer came than were ordered: none, or only a part. Orders already closed are left out.';

  @override
  String unRPast(String days) {
    return 'Of what is not here yet, what was ordered $days days ago or more. Ask the supplier.';
  }

  @override
  String get unRLater => 'Short at the first delivery, and all here since.';

  @override
  String get unRCancelled =>
      'Products with a count cancelled because it did not come.';

  @override
  String get unRAll =>
      'Every product ordered. See by its state and delivery days whether it came.';

  @override
  String unLineCame(String date, String qty) {
    return '$qty on $date';
  }

  @override
  String get unLineNever => 'No delivery recorded';

  @override
  String unElsewhere(String n) {
    return '$n found under other states';
  }

  @override
  String get unShowAll => 'Show all';

  @override
  String unFirst(String n) {
    return 'The first $n are shown. Narrow by code or name.';
  }

  @override
  String get unOpenOrder => 'Open the order';

  @override
  String get unFindHere => 'Check what came';

  @override
  String unDoneLeft(String n) {
    return '$n products are not here yet (no date known). When the rest comes, record it as a delivery again.';
  }

  @override
  String get unFPart => 'Only a part came';

  @override
  String fdWhen(String at) {
    return 'Day, note: $at';
  }

  @override
  String get fdHelp => 'How to';

  @override
  String get fdFile => 'The file read';

  @override
  String get fdMail => 'The mail';

  @override
  String get fdDays => 'Orders in it';

  @override
  String fdCheck(String n) {
    return 'To check $n';
  }

  @override
  String get fdOrderOk => 'As ordered';

  @override
  String fdOrderOff(String n) {
    return 'Not as ordered $n';
  }

  @override
  String get fdWrongFile => 'Maybe another order\'s file';

  @override
  String get fdProposal => 'The final\'s summary';

  @override
  String fdPlan(String n) {
    return 'Not here yet $n';
  }

  @override
  String get fdPlanAll => 'All came';

  @override
  String get fdNoSupplier => 'Choose the supplier';

  @override
  String get fdNoWarehouse => 'Choose the warehouse';

  @override
  String get fdSheet => 'Order sheet';

  @override
  String fdNoName(String n) {
    return 'No name $n';
  }

  @override
  String get fdAi => 'AI settings';

  @override
  String get fdFlow => 'The steps';

  @override
  String get fdBill => 'The bill';

  @override
  String get fdReadBill => 'Choose and read the bill';

  @override
  String get fdPayNot => 'Payment (not yet)';

  @override
  String fdPaid(String date) {
    return 'Paid $date';
  }

  @override
  String get fdResult => 'The result';

  @override
  String get fdMany => 'A bill for several orders';

  @override
  String fdItems(String n, String qty) {
    return '$n products, $qty left';
  }

  @override
  String fdItemsOnly(String n) {
    return '$n products';
  }

  @override
  String get unColCame => 'Came';

  @override
  String get unColLeft => 'Left';

  @override
  String get hoOwed => 'Orders with goods to come';

  @override
  String hoOwedTitle(String n) {
    return '$n orders with goods not here yet';
  }

  @override
  String hoOwedPast(String n) {
    return '$n past the day to ask';
  }

  @override
  String get hoOwedNone => 'Everything ordered has come';

  @override
  String get hoOwedAll => 'See all';

  @override
  String hoOwedMore(String n) {
    return '$n more';
  }

  @override
  String hoOwedCases(String n) {
    return 'See $n more';
  }

  @override
  String get pzSizes => 'Pallet sizes';

  @override
  String get pzSizesHelp =>
      'The size marked on the left is the usual one: new pallets and the AI use it. The others can be chosen in the size field of a shipment.';

  @override
  String get pzDefault => 'Make it the usual size';

  @override
  String get pzName => 'Name (optional)';

  @override
  String get pzLength => 'Length mm';

  @override
  String get pzWidth => 'Width mm';

  @override
  String get pzKg => 'Weight kg';

  @override
  String get pzAdd => 'Add a size';

  @override
  String get pzRemove => 'Remove';

  @override
  String get pzBad => 'Length and width must be 300–3000 mm';

  @override
  String get pzPick => 'Choose a registered size';

  @override
  String pzWithHeight(String s) {
    return '$s (height estimated)';
  }

  @override
  String get pzNone => 'No size';

  @override
  String get pzRegister => 'Register or change sizes';

  @override
  String pzLoad(String n, String kg, String base) {
    return 'Load about $n cartons $kg kg + pallet and wrap $base kg';
  }

  @override
  String pzLineEst(String n, String kg) {
    return 'No piece weight · about $n cartons $kg kg (estimated from the carton)';
  }

  @override
  String get ctTitle => 'Kinds of carton';

  @override
  String get ctHelp =>
      'Register the cartons you often use: choosing one in the carton details fills in its size and weight. This is optional. A blank weight is estimated from the size.';

  @override
  String get ctName => 'Name';

  @override
  String get ctSize => 'L × W × H (cm)';

  @override
  String get ctTare => 'Weight kg';

  @override
  String get ctAdd => 'Add a kind';

  @override
  String get ctNeedName => 'Enter a name and the length, width and height';

  @override
  String get ctPick => 'Choose a registered carton';

  @override
  String get ctSaved => 'Kinds of carton saved';

  @override
  String get psTitle => 'Pallets and cartons';

  @override
  String psNow(String s) {
    return 'Usual pallet: $s';
  }

  @override
  String psOthers(String s) {
    return 'Other sizes: $s';
  }

  @override
  String psCartons(String n) {
    return 'Kinds of carton: $n';
  }

  @override
  String get psPallet => 'Pallet settings';

  @override
  String get frTitle => 'Total weight (without pallets)';

  @override
  String frGross(String kg) {
    return 'With pallets $kg kg';
  }

  @override
  String frVol(String m, String air, String sea) {
    return 'Volume $m m³ (volume weight: by air $air kg, by sea $sea kg)';
  }

  @override
  String frGuess(String n) {
    return '$n products without a piece weight are estimated from their cartons';
  }

  @override
  String frUnknown(String n) {
    return '$n products with neither weight nor carton known are counted at 5 kg a carton';
  }

  @override
  String frList(String kg) {
    return 'total weight $kg kg';
  }

  @override
  String pzTyped(String kg) {
    return 'Put in by hand (reckoned: $kg kg)';
  }

  @override
  String get pzRecalc => 'Back to the reckoned weight';

  @override
  String cbyFrom(String supplier, String n) {
    return '$supplier: past PLs ($n cartons)';
  }

  @override
  String get cbyNoSupplier => 'Supplier not known';

  @override
  String cbyPcs(String n) {
    return '$n pcs';
  }

  @override
  String cbyCartons(String n) {
    return '$n cartons';
  }

  @override
  String cbyDiffer(String list) {
    return 'Other carton: $list';
  }

  @override
  String get cbyTitle => 'Cartons by supplier';

  @override
  String get hplNoSize =>
      'Carton size not known (volume from like products or a typical carton)';

  @override
  String get hplTodoSize => 'Carton size not known';

  @override
  String get hplTodoSizeFix => 'Measure the carton and enter it under Cartons';

  @override
  String get hplTodoInk => 'Ink not known';

  @override
  String get hplTodoInkFix => 'Choose it under PL > Ink';

  @override
  String get inkWater => 'Water-based';

  @override
  String get inkOil => 'Oil-based';

  @override
  String get inkOther => 'Other (alcohol etc.)';

  @override
  String get inkUnknown => 'Not known';

  @override
  String get inkHowHand => 'Put in by hand';

  @override
  String get inkHowPl => 'From a past PL';

  @override
  String get inkHowName => 'From its name';

  @override
  String get inkHowFamily => 'From its series';

  @override
  String get inkTitle => 'Ink of the pens';

  @override
  String get inkBody =>
      'Japan\'s export statistics count oil-based ballpoint pens apart from others. Choose water-based for gel ink. What you choose is kept for the product.';

  @override
  String get inkNone => 'No pens, markers or refills';

  @override
  String inkMissingN(String n) {
    return '$n pens whose ink is not known';
  }

  @override
  String get inkMenu => 'Ink (water/oil)';

  @override
  String inkMenuN(String n) {
    return 'Ink (water/oil): $n not known';
  }

  @override
  String shcNoPcs(String n) {
    return '$n products whose cartons cannot be counted';
  }

  @override
  String shcNoSize(String n) {
    return '$n products whose carton size is not known';
  }

  @override
  String mvPicked(String n) {
    return '$n products chosen';
  }

  @override
  String get mvMove => 'Move to pallet';

  @override
  String get mvNew => 'A new pallet';

  @override
  String get mvClear => 'Clear';

  @override
  String get mvAll => 'Choose all on this pallet';

  @override
  String mvDone(String n, String p) {
    return '$n products moved to pallet $p';
  }

  @override
  String frCartons(String n) {
    return '$n cartons';
  }

  @override
  String get frAbout => 'about ';

  @override
  String get inkRow => 'Ink';

  @override
  String sfStock(String n) {
    return 'Pack from stock ($n left)';
  }

  @override
  String get sfStockNone => 'Stock (all packed)';

  @override
  String get sfAi => 'Packing agent (AI)';

  @override
  String get sfAiBusy => 'The AI is sorting…';

  @override
  String get sfWeight => 'Weight and volume';

  @override
  String sfWeightN(String n) {
    return 'Weight not known: $n';
  }

  @override
  String sfPapers(String n) {
    return 'Orders and papers: $n';
  }

  @override
  String get sfPapersNoPermit => 'No export permit yet';

  @override
  String sfSteps(String a, String b) {
    return 'Steps $a/$b';
  }

  @override
  String get cpGoods => 'By product';

  @override
  String cpBoxes(String n) {
    return 'By carton ($n)';
  }

  @override
  String get cpNosHint => 'Carton nos. (e.g. 1-9, 12)';

  @override
  String get cpPick => 'Select';

  @override
  String get cpNosWrong => 'No such carton number';

  @override
  String cpPicked(String n) {
    return '$n cartons selected';
  }

  @override
  String get cpMove => 'Choose the pallet';

  @override
  String cpMoved(String n, String p) {
    return '$n cartons put on pallet $p';
  }

  @override
  String cpSplit(String n, String nos) {
    return '$n cartons are spread over pallets (nos. $nos)';
  }

  @override
  String get cpAlign => 'Put each on the pallet with most of it';

  @override
  String cpSplitOn(String p) {
    return 'Spread over $p';
  }

  @override
  String cpNoCount(String n) {
    return 'Pieces per carton not known (about $n)';
  }

  @override
  String cpNos(String nos, String n) {
    return 'Cartons $nos ($n)';
  }

  @override
  String cpEach(String n, String q) {
    return '$n ctn × $q';
  }

  @override
  String get cpSheet => 'Internal sheet (Excel)';

  @override
  String get cpSheetName => 'Cartons by pallet (internal)';

  @override
  String get cpOnlyUs => 'For our own use: not on the PL or INV.';

  @override
  String get cpEmpty =>
      'No cartons here. Select cartons, then choose the pallet below.';

  @override
  String cpKgEach(String kg) {
    return '$kg kg each';
  }

  @override
  String get agTitle => 'Ask the packing agent (AI)';

  @override
  String get agHelp =>
      'Ask why the pallets are as they are, or ask for goods to be moved. Nothing changes until you look at it and press “Move them so”.';

  @override
  String agMade(String why) {
    return 'How they were first sorted: $why';
  }

  @override
  String get agHint => 'e.g. Put P5 and P7 together';

  @override
  String get agSend => 'Send';

  @override
  String get agAskWhy => 'Why sorted like this?';

  @override
  String get agAskFewer => 'Can there be fewer pallets?';

  @override
  String get agAskEven => 'Even out the weights';

  @override
  String get agBusy =>
      'Thinking… It also checks the heights and weights after moving, so it may take about a minute.';

  @override
  String agFailed(String why) {
    return 'No answer came: $why';
  }

  @override
  String agOffer(String n) {
    return 'It would move $n products (not moved yet)';
  }

  @override
  String agLoad(String n, String kg, String cm) {
    return '$n cartons, $kg kg, $cm cm high';
  }

  @override
  String get agEmpty => 'empty';

  @override
  String get agTake => 'Move them so';

  @override
  String get agLeave => 'Leave as is';

  @override
  String get agTaken => 'Moved. Save the plan to keep it.';

  @override
  String get agStale =>
      'The pallets have changed since you asked, so this can no longer be used. Please ask again.';

  @override
  String agSkipped(String what) {
    return 'Not possible: $what';
  }

  @override
  String agLearnAsk(String text) {
    return 'Keep to this from now on? “$text”';
  }

  @override
  String get agLearn => 'Have it remember';

  @override
  String get agLearnNo => 'Only this time';

  @override
  String get agLearnt => 'Remembered. It is used from the next sorting.';

  @override
  String get agWhy => 'Why';

  @override
  String get agWhyAll => 'Why this pallet';

  @override
  String agOneClass(String c) {
    return 'Only goods of code $c (different codes go on different pallets)';
  }

  @override
  String get agNoClass => 'Only goods without a code';

  @override
  String agMixed(String c) {
    return 'Codes are mixed: $c';
  }

  @override
  String agMaker(String m) {
    return 'One maker only: $m';
  }

  @override
  String agMakers(String n, String m) {
    return '$n makers. By weight: $m';
  }

  @override
  String agHeavy(String a, String b) {
    return 'It is heavy because its goods are heavy for their size ($a kg per m³; $b kg over all)';
  }

  @override
  String agLight(String a, String b) {
    return 'It is light because its goods are light for their size ($a kg per m³; $b kg over all)';
  }

  @override
  String agFull(String cm, String max) {
    return '$cm cm high, near the limit of $max cm, so the rest is on another pallet';
  }

  @override
  String agRoom(String cm) {
    return 'About $cm cm of height is left';
  }

  @override
  String agApart(String no) {
    return 'It would fit on one with P$no, but the codes are different';
  }

  @override
  String agJoins(String no, String cm, String kg) {
    return 'With P$no it would fit on one pallet (about $cm cm high, $kg kg)';
  }

  @override
  String agShared(String n, String nos, String what) {
    return '$n products are also on $nos: $what';
  }

  @override
  String agMoved(String what, String why) {
    return 'The AI moved $what here: $why';
  }

  @override
  String agAfter(String n, String what) {
    return '$n products put here after the AI\'s proposal: $what';
  }

  @override
  String get agLessons => 'What it has learnt';

  @override
  String get agLessonsHelp =>
      'Each comes from what a person put right or asked for. Those seen twice, or taken up by a person, are used from the next sorting.';

  @override
  String get agNoLessons =>
      'None yet. They come as you change the sorting and ship.';

  @override
  String get agCandidate => 'Candidate';

  @override
  String get agActive => 'In use';

  @override
  String get agOff => 'Not used';

  @override
  String get agUse => 'Use it';

  @override
  String get agStop => 'Do not use';

  @override
  String get agEdit => 'Reword';

  @override
  String get agAdd => 'Teach it';

  @override
  String get agAddHint => 'e.g. Keep one maker\'s goods on one pallet';

  @override
  String agSeen(String n) {
    return '$n×';
  }

  @override
  String agAgainst(String n) {
    return 'done otherwise $n×';
  }

  @override
  String get agFromPerson => 'Told by a person';

  @override
  String get agFromChange => 'From what was put right';

  @override
  String agStats(String n, String p) {
    return 'Last $n: $p% of the AI\'s proposals was used as it was';
  }

  @override
  String agStatsBefore(String p) {
    return '($p% before that)';
  }

  @override
  String get agStatsNone => 'No proposal taken yet, so nothing to show';

  @override
  String agStatsHas(String a, String c, String e) {
    return 'Learnt and in use: $a · candidates: $c · examples: $e';
  }

  @override
  String get frTitleWith => 'Total weight (with pallets)';

  @override
  String frNet(String kg) {
    return 'Without pallets $kg kg';
  }

  @override
  String get frWith => 'Include the pallets\' weight';

  @override
  String frListWith(String kg) {
    return 'total weight $kg kg (with pallets)';
  }

  @override
  String frWhere(String p, String w) {
    return '$p kg a pallet + $w kg wrap (change it here, or in System settings → Pallets and cartons)';
  }

  @override
  String get s3Open => 'Move in 3D';

  @override
  String get s3NoTab =>
      'The 3D page could not be opened. Use the browser version and allow pop-ups.';

  @override
  String get s3Back =>
      'What you move in 3D comes in here at once. “Save plan” here, or “Save” there, keeps it.';

  @override
  String pzHeight(String h) {
    return 'About $h cm high';
  }

  @override
  String pzHigh(String h, String max) {
    return 'About $h cm high (over the limit of $max cm)';
  }

  @override
  String pzHighOk(String h, String max) {
    return 'About $h cm high (over the limit of $max cm, allowed)';
  }

  @override
  String get pzAllow => 'Check and allow';

  @override
  String get pzAllowOff => 'No longer allow';

  @override
  String pzAllowTitle(String n, String h, String max) {
    return 'P$n: about $h cm high (limit $max cm)';
  }

  @override
  String get pzAllowBody =>
      'Have you checked that it goes into the truck, the container and the place it stands in?\nOnce allowed, this pallet alone may be higher than the limit. The line of the limit stays in the 3D view.';

  @override
  String get pzAllowYes => 'Checked: allow it';

  @override
  String pzOver(String n) {
    return 'Cartons bigger than the pallet, sticking out: $n';
  }

  @override
  String pzSizeFits(String s, String h) {
    return '$s: they fit (about $h cm high)';
  }

  @override
  String pzSizeHigh(String s, String h, String max) {
    return '$s: about $h cm high, over the limit of $max cm';
  }

  @override
  String get pzCodes => 'Goods with different codes (HL, BL …)';

  @override
  String get pzCodesFit => 'Together if they fit on one pallet';

  @override
  String get pzCodesNever => 'Always apart';

  @override
  String get pzCodesFitHelp =>
      'Two pallets are made one when all of both fits on it; otherwise they stay apart.';

  @override
  String get pzCodesNeverHelp =>
      'Even a single carton gets a pallet of its own.';

  @override
  String psCodes(String s) {
    return 'Goods with different codes: $s';
  }

  @override
  String agShares(String c) {
    return 'Codes $c are together (as set: together if they fit on one pallet)';
  }

  @override
  String agOnlyClass(String c) {
    return 'Only goods with code $c';
  }

  @override
  String get inpOfList => '% of list price';

  @override
  String inpList(String p) {
    return 'List price $p';
  }

  @override
  String inpNoList(String n) {
    return '$n products have no known list price and stay as they are';
  }

  @override
  String inpListPacks(String n, String t) {
    return '$n products have a list price per box, dozen or pack. Check that the price is for one piece: $t';
  }

  @override
  String get inpPack => 'Per box or dozen';

  @override
  String get inpPiece => 'Per piece';

  @override
  String get inpPackWhen =>
      'Per box or dozen (the quantity counts boxes or dozens)';

  @override
  String get inpPieceWhen => 'Per piece (the quantity counts pieces)';

  @override
  String inpPiecesDone(String n, String t) {
    return '$n products were priced per piece. If the quantity counts dozens or boxes, the amount is far too low. Check the quantity: $t';
  }

  @override
  String inpPiecesLeft(String n, String t) {
    return '$n products were left as they were: the price does not divide evenly, or the count per pack is not known (prices are not rounded): $t';
  }

  @override
  String shcUnitOdd(String n, String t) {
    return '$n products are counted in dozens or boxes, not pieces ($t). Check that quantity and price are for the same unit';
  }

  @override
  String shcUnitUnknown(String t) {
    return 'Units not known in English: $t';
  }

  @override
  String get tqNav => 'Trade Q&A';

  @override
  String get tqNavHelp =>
      'Points from JETRO and customs pages: papers, cartons, rules, China, tax';

  @override
  String get tqHint =>
      'Only what JETRO and customs pages say, kept short (in Japanese). For the last word, ask who is named.';

  @override
  String get tqAskHint => 'e.g. Can pens go by air?';

  @override
  String get tqAsk => 'Ask the AI';

  @override
  String tqFound(String n) {
    return '$n found';
  }

  @override
  String get tqNone => 'No question matches. Try other words.';

  @override
  String tqOurs(String t) {
    return 'In this app: $t';
  }

  @override
  String tqLast(String t) {
    return 'Last word: $t';
  }

  @override
  String get tqWho => 'customs broker, customs';

  @override
  String tqUpdated(String t) {
    return 'page updated $t';
  }

  @override
  String tqChecked(String t) {
    return 'read $t';
  }

  @override
  String get tqOld => 'Read over half a year ago. Check the page for changes.';

  @override
  String tqOpen(String t) {
    return 'Open the $t page';
  }

  @override
  String get tqJetro => 'JETRO';

  @override
  String get tqCustoms => 'Customs';

  @override
  String tqNoAi(String t) {
    return 'The AI could not be used ($t). Look in the questions below.';
  }

  @override
  String get tqNotSaid => 'The pages we have do not answer this.';

  @override
  String get tqPapers => 'Papers and declaration';

  @override
  String get tqPapersHelp => 'INV, PL, declaration, keeping';

  @override
  String get tqPacking => 'Cartons and transport';

  @override
  String get tqPackingHelp => 'marks, wood, freight, air, dangerous goods';

  @override
  String get tqRules => 'Export rules';

  @override
  String get tqRulesHelp => 'banned goods, brands, permits, security';

  @override
  String get tqChina => 'Rules in China';

  @override
  String get tqChinaHelp => 'CCC, labels, VAT, chemicals';

  @override
  String get tqOrigin => 'HS code and origin';

  @override
  String get tqOriginHelp => 'classification, certificates, foreign-made goods';

  @override
  String get tqTerms => 'Terms, insurance, B/L';

  @override
  String get tqTermsHelp => 'FOB, CIF, insurance, surrendered B/L';

  @override
  String get tqMoney => 'Payment and tax';

  @override
  String get tqMoneyHelp =>
      'refund, transfer, netting, prices to a sister company';

  @override
  String get tqImport => 'Imports and returns';

  @override
  String get tqImportHelp => 'returns, defects, papers, toys, samples';

  @override
  String get rdnTitle => 'Check what was read';

  @override
  String get rdnSheet => 'Sheet read (choose another to read it instead)';

  @override
  String get rdnLook => 'Please look at';

  @override
  String get rdnOk => 'Checked';

  @override
  String oplFromInvoice(String n) {
    return 'The PL names no items: taken from the invoice in the same file ($n rows, matched by order and count)';
  }

  @override
  String oplDiffer(String n) {
    return 'Rows whose count is not the invoice\'s: $n';
  }

  @override
  String oplDifferRow(String pl, String inv) {
    return 'PL $pl / invoice $inv';
  }

  @override
  String oplUnnamed(String n) {
    return 'Rows with no item number: $n (cartons and counts only)';
  }

  @override
  String rtnTag(String n) {
    return 'Returned $n';
  }

  @override
  String rtnNone(String n) {
    return 'Returned $n (no order it came for)';
  }

  @override
  String get rtnBasisOnly => 'only one order had it';

  @override
  String get rtnBasisExact => 'same count as came';

  @override
  String get rtnBasisLatest => 'latest delivery first';

  @override
  String get rtnHelp =>
      'Returned goods (a count below zero) are taken off what came for the order. The order is then owed them again: if no replacement is to come, cancel them on the order.';

  @override
  String rtnLeft(String n) {
    return 'can take off $n';
  }

  @override
  String get rtnPickNone =>
      'No order has these goods (what was shipped cannot be taken off)';

  @override
  String get rtnTooMany =>
      'More is returned than is here (without what was shipped). Allot it again.';

  @override
  String othTitle(String n) {
    return 'Other items $n';
  }

  @override
  String get othBefore => 'Read before (which step is not recorded)';

  @override
  String get othClose => 'Close';

  @override
  String agnHeldTitle(String n) {
    return '$n more row(s) of the same product (not put in)';
  }

  @override
  String agnAddedTitle(String n) {
    return '$n row(s) of the same product added up';
  }

  @override
  String get agnHelp =>
      'The file has more rows than the order, and adding them would pass what was asked. See if they are of another order; if not, set the count by hand.';

  @override
  String get agnHeld => 'Not put in';

  @override
  String get agnAdded => 'Added';

  @override
  String get irTitle => 'Off plan, to check';

  @override
  String get irWasNone => 'Was out of stock, came';

  @override
  String get irOverPromise => 'More than promised';

  @override
  String get irClosed => 'Came for a closed order';

  @override
  String get irCancelled => 'Came after cancelling';

  @override
  String get irEarly => 'Came before any answer';

  @override
  String get irNoOrder => 'Not on any order';

  @override
  String get irExtra => 'More than ordered';

  @override
  String get irSameSlip => 'Slip already recorded';

  @override
  String get irJan => 'JAN differs from order';

  @override
  String get irCode => 'Code differs from order';

  @override
  String get irAmount => 'Amount is not qty × price';

  @override
  String get irPrice => 'Price differs from order';

  @override
  String get irFree => 'Free (0)';

  @override
  String get irZero => 'Count 0 (reason only)';

  @override
  String get irEdited => 'Count changed from the file';

  @override
  String get irReturn => 'Return';

  @override
  String irShowAll(String n) {
    return 'All rows ($n)';
  }

  @override
  String irShowLook(String n) {
    return 'To check ($n)';
  }

  @override
  String irShowFlag(String what, String n) {
    return '$what ($n)';
  }

  @override
  String irSame(String no) {
    return 'This slip is already in $no: kept, not counted';
  }

  @override
  String get irLeftOut => 'The slip came on an earlier paper: not counted';

  @override
  String get irCount => 'Count it as another delivery';

  @override
  String get irSeen => 'Mark as checked';

  @override
  String irSeenAll(String n) {
    return 'Mark all as checked ($n rows)';
  }

  @override
  String get irSeenNote => 'Note (optional)';

  @override
  String irSeenBy(String who) {
    return 'Checked $who';
  }

  @override
  String irLook(String n) {
    return '$n to check';
  }

  @override
  String get irOnlyLook => 'Only papers to check';

  @override
  String irSlip(String no) {
    return 'Slip $no';
  }

  @override
  String irThen(String n) {
    return 'Promised then $n';
  }

  @override
  String get irAddTitle => 'Add to an order as a new line';

  @override
  String get irAddHelp =>
      'The goods no order asked for are added to the order chosen. What was ordered does not change.';

  @override
  String irLineState(String promised, String came) {
    return 'Promised $promised, came $came';
  }

  @override
  String get irStateNone => 'Out of stock';

  @override
  String get irStateClosed => 'Closed';

  @override
  String get irCheck => 'Check the counts';

  @override
  String get irCheckHelp =>
      'The delivered, received and shipped counts are worked out again from the records they come from and compared. Nothing is changed.';

  @override
  String irCheckOk(String n) {
    return 'All $n lines agree';
  }

  @override
  String irCheckBad(String n) {
    return '$n do not agree';
  }

  @override
  String irBadRow(String what, String have, String want) {
    return '$what: now $have, from records $want';
  }

  @override
  String get irBadDelivered => 'Delivered';

  @override
  String get irBadReceived => 'Papers say more than delivered';

  @override
  String get irBadShipped => 'Shipped';

  @override
  String get irBadStock => 'Shipped more than came';

  @override
  String get irBadPaper => 'More allotted than the paper';

  @override
  String get irBadPlace => 'Case of the allotment';

  @override
  String get irTile => 'Off-plan arrivals';

  @override
  String irTilePapers(String n) {
    return '$n papers';
  }

  @override
  String get irCame => 'Was out, came';

  @override
  String irCameMore(String n) {
    return '+$n over plan';
  }

  @override
  String get ndNav => 'Missing papers';

  @override
  String get ndNavHelp => 'Records with no paper, and asking for it';

  @override
  String get ndHelp =>
      'Records with no paper to show for them. They go by themselves once the paper is in.';

  @override
  String get ndNone => 'No papers are missing';

  @override
  String ndCount(String n) {
    return '$n';
  }

  @override
  String ndDoneCount(String n) {
    return 'Agreed without a paper ($n)';
  }

  @override
  String get ndExport => 'Export papers (forwarder)';

  @override
  String get ndSlip => 'Delivery note';

  @override
  String get ndBill => 'Bill';

  @override
  String get ndPay => 'Transfer slip';

  @override
  String get ndPermit => 'Export permit';

  @override
  String get ndBl => 'B/L or AWB';

  @override
  String ndWhySlip(String total, String qty) {
    return '$qty of the $total that came are on no note';
  }

  @override
  String ndWhyBill(String qty) {
    return '$qty that came are on no bill yet';
  }

  @override
  String get ndWhyFile => 'Recorded, but no file';

  @override
  String get ndWhyPay => 'Paid, but no slip kept';

  @override
  String get ndWhyShip => 'Shipped, but no file';

  @override
  String get ndOpen => 'Not asked';

  @override
  String ndAsked(String day) {
    return 'Asked (by $day)';
  }

  @override
  String ndLate(String day) {
    return 'Past $day';
  }

  @override
  String get ndAccepted => 'Agreed without';

  @override
  String ndOrdered(String day) {
    return 'Ordered $day';
  }

  @override
  String ndSince(String day) {
    return 'Since $day';
  }

  @override
  String ndTimes(String n) {
    return 'Asked $n times';
  }

  @override
  String get ndAsk => 'Write a request';

  @override
  String get ndPut => 'Put the paper in';

  @override
  String get ndPutDone => 'The paper is in';

  @override
  String get ndOpenRecord => 'Open the record';

  @override
  String get ndAccept => 'Go without it';

  @override
  String get ndAcceptAll => 'Go without all of them';

  @override
  String ndAcceptTitle(String n) {
    return 'Go without $n';
  }

  @override
  String get ndAcceptHelp =>
      'They leave the list; no count changes. A paper can still be put in later, and they show again if more comes without one.';

  @override
  String get ndReason => 'Reason (optional)';

  @override
  String get ndReasonHint => 'e.g. an old case, nothing kept';

  @override
  String get ndReopen => 'Back to not asked';

  @override
  String ndAskTitle(String who) {
    return 'Request to $who';
  }

  @override
  String ndUntil(String day) {
    return 'Answer wanted by $day';
  }

  @override
  String get ndExcel => 'Products in Excel';

  @override
  String get ndAskHelp =>
      'Change the words as you like, then paste them into your mail (nothing is sent by itself). Past the day, it turns red.';

  @override
  String get ndCopy => 'Copy and mark as asked';

  @override
  String get ndCopied => 'Copied, and marked as asked';

  @override
  String ndHomeTitle(String n) {
    return 'Missing papers: $n';
  }

  @override
  String ndHomeLate(String n) {
    return '$n past the day';
  }

  @override
  String get ndHomeAll => 'See all';

  @override
  String ndNotice(String n, String late) {
    return '$n records lack a paper ($late past the day)';
  }

  @override
  String get ndNoPaper =>
      'Recorded. With no delivery note, it is now on Missing papers';

  @override
  String get ndProof => 'note for goods already counted; adds nothing';

  @override
  String get ndCountAs => 'How to count this note';

  @override
  String get ndCountAuto => 'Automatic (by the slip\'s day)';

  @override
  String get ndCountAllNew => 'All newly arrived';

  @override
  String get ndCountAllProof => 'All already counted (adds nothing)';

  @override
  String ndCountSum(String proof, String fresh) {
    return 'Already counted $proof / newly arrived $fresh';
  }

  @override
  String get ndToNew => 'Count as newly arrived';

  @override
  String get ndToProof => 'It was already counted (take it back)';

  @override
  String get ndErrRoom =>
      'More than the goods that have no note; it cannot be put on goods already counted';
}
