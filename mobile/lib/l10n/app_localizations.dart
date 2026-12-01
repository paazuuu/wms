import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In ja, this message translates to:
  /// **'Chongko'**
  String get appTitle;

  /// No description provided for @search.
  ///
  /// In ja, this message translates to:
  /// **'検索'**
  String get search;

  /// No description provided for @retry.
  ///
  /// In ja, this message translates to:
  /// **'再試行'**
  String get retry;

  /// No description provided for @signOut.
  ///
  /// In ja, this message translates to:
  /// **'サインアウト'**
  String get signOut;

  /// No description provided for @backToMenu.
  ///
  /// In ja, this message translates to:
  /// **'メニューに戻る'**
  String get backToMenu;

  /// No description provided for @somethingWentWrong.
  ///
  /// In ja, this message translates to:
  /// **'問題が発生しました'**
  String get somethingWentWrong;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In ja, this message translates to:
  /// **'この操作を行う権限がありません。'**
  String get errorPermissionDenied;

  /// No description provided for @errorInspectionCompleted.
  ///
  /// In ja, this message translates to:
  /// **'この検品はすでに完了しています。画面を開き直して最新の結果を確認してください。'**
  String get errorInspectionCompleted;

  /// No description provided for @errorReceiptInspected.
  ///
  /// In ja, this message translates to:
  /// **'検品が完了した入荷は取り消せません。在庫を直す場合は在庫調整を使ってください。'**
  String get errorReceiptInspected;

  /// No description provided for @errorInspectionClosedReceiveNew.
  ///
  /// In ja, this message translates to:
  /// **'この入荷の検品はすでに完了しています。追加の商品は、同じ入荷予定の新しい入荷として照合してください。'**
  String get errorInspectionClosedReceiveNew;

  /// No description provided for @languageTooltip.
  ///
  /// In ja, this message translates to:
  /// **'言語を選択'**
  String get languageTooltip;

  /// No description provided for @textSizeMenu.
  ///
  /// In ja, this message translates to:
  /// **'文字サイズ'**
  String get textSizeMenu;

  /// No description provided for @textSizeNormal.
  ///
  /// In ja, this message translates to:
  /// **'標準'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In ja, this message translates to:
  /// **'大'**
  String get textSizeLarge;

  /// No description provided for @textSizeXLarge.
  ///
  /// In ja, this message translates to:
  /// **'特大'**
  String get textSizeXLarge;

  /// No description provided for @textSizeXXLarge.
  ///
  /// In ja, this message translates to:
  /// **'最大'**
  String get textSizeXXLarge;

  /// No description provided for @languageJapanese.
  ///
  /// In ja, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @languageEnglish.
  ///
  /// In ja, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageChinese.
  ///
  /// In ja, this message translates to:
  /// **'中文'**
  String get languageChinese;

  /// No description provided for @navDashboard.
  ///
  /// In ja, this message translates to:
  /// **'ダッシュボード'**
  String get navDashboard;

  /// No description provided for @brandSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'WMS'**
  String get brandSubtitle;

  /// No description provided for @welcomeBack.
  ///
  /// In ja, this message translates to:
  /// **'おかえりなさい'**
  String get welcomeBack;

  /// No description provided for @operatorName.
  ///
  /// In ja, this message translates to:
  /// **'作業者'**
  String get operatorName;

  /// No description provided for @scannerReady.
  ///
  /// In ja, this message translates to:
  /// **'スキャン準備完了'**
  String get scannerReady;

  /// No description provided for @readyToScanTitle.
  ///
  /// In ja, this message translates to:
  /// **'スキャン準備完了'**
  String get readyToScanTitle;

  /// No description provided for @readyToScanBody.
  ///
  /// In ja, this message translates to:
  /// **'どこでもハンディでスキャン、またはタップしてバーコード・SKU・名称で検索。'**
  String get readyToScanBody;

  /// No description provided for @topbarScanHint.
  ///
  /// In ja, this message translates to:
  /// **'バーコード / SKU をスキャンまたは検索'**
  String get topbarScanHint;

  /// No description provided for @menu.
  ///
  /// In ja, this message translates to:
  /// **'メニュー'**
  String get menu;

  /// No description provided for @cameraScan.
  ///
  /// In ja, this message translates to:
  /// **'カメラでスキャン'**
  String get cameraScan;

  /// No description provided for @groupFieldOperations.
  ///
  /// In ja, this message translates to:
  /// **'現場作業'**
  String get groupFieldOperations;

  /// No description provided for @groupManagement.
  ///
  /// In ja, this message translates to:
  /// **'システム管理'**
  String get groupManagement;

  /// No description provided for @featInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get featInspection;

  /// No description provided for @featInspectionDesc.
  ///
  /// In ja, this message translates to:
  /// **'バーコード・数量照合、NG記録'**
  String get featInspectionDesc;

  /// No description provided for @featStockAdjustment.
  ///
  /// In ja, this message translates to:
  /// **'在庫調整'**
  String get featStockAdjustment;

  /// No description provided for @featStockAdjustmentDesc.
  ///
  /// In ja, this message translates to:
  /// **'理由付きでスキャンして増減'**
  String get featStockAdjustmentDesc;

  /// No description provided for @featStockCount.
  ///
  /// In ja, this message translates to:
  /// **'棚卸'**
  String get featStockCount;

  /// No description provided for @featStockCountDesc.
  ///
  /// In ja, this message translates to:
  /// **'ロケーション別の循環棚卸'**
  String get featStockCountDesc;

  /// No description provided for @featPicking.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング'**
  String get featPicking;

  /// No description provided for @featPickingDesc.
  ///
  /// In ja, this message translates to:
  /// **'スキャンで受注を出荷'**
  String get featPickingDesc;

  /// No description provided for @comingSoon.
  ///
  /// In ja, this message translates to:
  /// **'近日対応'**
  String get comingSoon;

  /// No description provided for @comingSoonBody.
  ///
  /// In ja, this message translates to:
  /// **'このサーバーAPIは準備済みです。モバイル画面が次の予定です。'**
  String get comingSoonBody;

  /// No description provided for @signIn.
  ///
  /// In ja, this message translates to:
  /// **'サインイン'**
  String get signIn;

  /// No description provided for @signInSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'検品を始めるにはサインイン'**
  String get signInSubtitle;

  /// No description provided for @email.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレス'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ja, this message translates to:
  /// **'パスワード'**
  String get password;

  /// No description provided for @emailRequired.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスを入力してください'**
  String get emailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In ja, this message translates to:
  /// **'パスワードを入力してください'**
  String get passwordRequired;

  /// No description provided for @show.
  ///
  /// In ja, this message translates to:
  /// **'表示'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In ja, this message translates to:
  /// **'非表示'**
  String get hide;

  /// No description provided for @loading.
  ///
  /// In ja, this message translates to:
  /// **'読み込み中…'**
  String get loading;

  /// No description provided for @lineCount.
  ///
  /// In ja, this message translates to:
  /// **'{count, plural, other{{count}件の明細}}'**
  String lineCount(int count);

  /// No description provided for @fieldPhone.
  ///
  /// In ja, this message translates to:
  /// **'電話'**
  String get fieldPhone;

  /// No description provided for @fieldAddress.
  ///
  /// In ja, this message translates to:
  /// **'住所'**
  String get fieldAddress;

  /// No description provided for @fieldContact.
  ///
  /// In ja, this message translates to:
  /// **'担当者'**
  String get fieldContact;

  /// No description provided for @fieldSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get fieldSupplier;

  /// No description provided for @actionComplete.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get actionComplete;

  /// No description provided for @actionContinue.
  ///
  /// In ja, this message translates to:
  /// **'続ける'**
  String get actionContinue;

  /// No description provided for @filterAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get filterAll;

  /// No description provided for @unknownSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先不明'**
  String get unknownSupplier;

  /// No description provided for @pickingEmpty.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング対象がありません。'**
  String get pickingEmpty;

  /// No description provided for @noLinesToPick.
  ///
  /// In ja, this message translates to:
  /// **'ピッキングする明細がありません。'**
  String get noLinesToPick;

  /// No description provided for @unnamedProduct.
  ///
  /// In ja, this message translates to:
  /// **'名称未設定の商品'**
  String get unnamedProduct;

  /// No description provided for @pickingEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'出荷待ちの受注がここに表示されます。'**
  String get pickingEmptyBody;

  /// No description provided for @pickedProgress.
  ///
  /// In ja, this message translates to:
  /// **'{picked} / {total} ピック済み'**
  String pickedProgress(int picked, int total);

  /// No description provided for @quantity.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get quantity;

  /// No description provided for @actionCancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get actionCancel;

  /// No description provided for @actionRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録'**
  String get actionRecord;

  /// No description provided for @working.
  ///
  /// In ja, this message translates to:
  /// **'処理中…'**
  String get working;

  /// No description provided for @adjustAdd.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get adjustAdd;

  /// No description provided for @adjustRemove.
  ///
  /// In ja, this message translates to:
  /// **'減少'**
  String get adjustRemove;

  /// No description provided for @scanBarcode.
  ///
  /// In ja, this message translates to:
  /// **'バーコードをスキャン'**
  String get scanBarcode;

  /// No description provided for @torchOn.
  ///
  /// In ja, this message translates to:
  /// **'ライトを点灯'**
  String get torchOn;

  /// No description provided for @torchOff.
  ///
  /// In ja, this message translates to:
  /// **'ライトを消灯'**
  String get torchOff;

  /// No description provided for @alignBarcode.
  ///
  /// In ja, this message translates to:
  /// **'枠内にバーコードを合わせてください'**
  String get alignBarcode;

  /// No description provided for @scanOrTypeBarcode.
  ///
  /// In ja, this message translates to:
  /// **'スキャンまたはバーコードを入力'**
  String get scanOrTypeBarcode;

  /// No description provided for @featDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品照合'**
  String get featDelivery;

  /// No description provided for @featDeliveryDesc.
  ///
  /// In ja, this message translates to:
  /// **'納品書とExcel予定を照合し過不足を可視化'**
  String get featDeliveryDesc;

  /// No description provided for @deliveryStatusOpen.
  ///
  /// In ja, this message translates to:
  /// **'未照合'**
  String get deliveryStatusOpen;

  /// No description provided for @deliveryStatusReconciling.
  ///
  /// In ja, this message translates to:
  /// **'照合中'**
  String get deliveryStatusReconciling;

  /// No description provided for @deliveryStatusPartial.
  ///
  /// In ja, this message translates to:
  /// **'部分納品'**
  String get deliveryStatusPartial;

  /// No description provided for @deliveryStatusCompleted.
  ///
  /// In ja, this message translates to:
  /// **'照合済み'**
  String get deliveryStatusCompleted;

  /// No description provided for @reconPending.
  ///
  /// In ja, this message translates to:
  /// **'未確認'**
  String get reconPending;

  /// No description provided for @reconMatched.
  ///
  /// In ja, this message translates to:
  /// **'一致'**
  String get reconMatched;

  /// No description provided for @reconShortfall.
  ///
  /// In ja, this message translates to:
  /// **'不足'**
  String get reconShortfall;

  /// No description provided for @reconOver.
  ///
  /// In ja, this message translates to:
  /// **'過剰'**
  String get reconOver;

  /// No description provided for @reconUnexpected.
  ///
  /// In ja, this message translates to:
  /// **'想定外'**
  String get reconUnexpected;

  /// No description provided for @deliveryPlansTitle.
  ///
  /// In ja, this message translates to:
  /// **'納品照合'**
  String get deliveryPlansTitle;

  /// No description provided for @deliveryPlansEmpty.
  ///
  /// In ja, this message translates to:
  /// **'納品予定がありません。'**
  String get deliveryPlansEmpty;

  /// No description provided for @deliveryPlansEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'バックオフィスで取り込んだ納品予定（Excel）がここに表示されます。'**
  String get deliveryPlansEmptyBody;

  /// No description provided for @deliveryPlansHint.
  ///
  /// In ja, this message translates to:
  /// **'スキャンまたは伝票番号・仕入先で検索'**
  String get deliveryPlansHint;

  /// No description provided for @deliveryNoMatches.
  ///
  /// In ja, this message translates to:
  /// **'一致する納品予定がありません。'**
  String get deliveryNoMatches;

  /// No description provided for @deliverySearchTip.
  ///
  /// In ja, this message translates to:
  /// **'別の伝票番号または仕入先をお試しください。'**
  String get deliverySearchTip;

  /// No description provided for @plannedLines.
  ///
  /// In ja, this message translates to:
  /// **'{count, plural, other{予定明細 {count} 件}}'**
  String plannedLines(int count);

  /// No description provided for @deliveryNumberLabel.
  ///
  /// In ja, this message translates to:
  /// **'伝票番号'**
  String get deliveryNumberLabel;

  /// No description provided for @scanDeliveryHint.
  ///
  /// In ja, this message translates to:
  /// **'品物のJANをスキャン'**
  String get scanDeliveryHint;

  /// No description provided for @ocrAssist.
  ///
  /// In ja, this message translates to:
  /// **'納品書を撮影（OCR補助）'**
  String get ocrAssist;

  /// No description provided for @ocrFound.
  ///
  /// In ja, this message translates to:
  /// **'納品書から {count} 件のJANを検出しました'**
  String ocrFound(int count);

  /// No description provided for @ocrNoneFound.
  ///
  /// In ja, this message translates to:
  /// **'納品書からJANを検出できませんでした。'**
  String get ocrNoneFound;

  /// No description provided for @ocrUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'この端末ではOCRを利用できません。'**
  String get ocrUnavailable;

  /// No description provided for @reconSummaryTitle.
  ///
  /// In ja, this message translates to:
  /// **'照合状況'**
  String get reconSummaryTitle;

  /// No description provided for @deliveryPlanned.
  ///
  /// In ja, this message translates to:
  /// **'予定'**
  String get deliveryPlanned;

  /// No description provided for @reconReceivedPrev.
  ///
  /// In ja, this message translates to:
  /// **'既納'**
  String get reconReceivedPrev;

  /// No description provided for @reconThisTime.
  ///
  /// In ja, this message translates to:
  /// **'今回'**
  String get reconThisTime;

  /// No description provided for @reconRemaining.
  ///
  /// In ja, this message translates to:
  /// **'残'**
  String get reconRemaining;

  /// No description provided for @completeReconcile.
  ///
  /// In ja, this message translates to:
  /// **'照合を完了'**
  String get completeReconcile;

  /// No description provided for @reconcileConfirmQ.
  ///
  /// In ja, this message translates to:
  /// **'照合を完了しますか？'**
  String get reconcileConfirmQ;

  /// No description provided for @reconcileConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'現在の計数結果を送信して照合を完了します。'**
  String get reconcileConfirmBody;

  /// No description provided for @reconcileConfirmDiscrepancy.
  ///
  /// In ja, this message translates to:
  /// **'差異があります（不足・過剰・想定外）。このまま完了しますか？'**
  String get reconcileConfirmDiscrepancy;

  /// No description provided for @reconcilePartialQ.
  ///
  /// In ja, this message translates to:
  /// **'未納の品目が残っています'**
  String get reconcilePartialQ;

  /// No description provided for @reconcilePartialBody.
  ///
  /// In ja, this message translates to:
  /// **'未納が {count} 本残っています。部分納品として保存し残りを未納リストに残しますか？　それとも完了にして残りを欠品として扱いますか？'**
  String reconcilePartialBody(int count);

  /// No description provided for @reconcileKeepOpen.
  ///
  /// In ja, this message translates to:
  /// **'部分納品として保存'**
  String get reconcileKeepOpen;

  /// No description provided for @reconcileFinalizeShort.
  ///
  /// In ja, this message translates to:
  /// **'完了にする（残りは欠品）'**
  String get reconcileFinalizeShort;

  /// No description provided for @reconcilePartialSaved.
  ///
  /// In ja, this message translates to:
  /// **'部分納品として保存しました（未納を継続保持）'**
  String get reconcilePartialSaved;

  /// No description provided for @reconNoteReference.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get reconNoteReference;

  /// No description provided for @reconAlreadyDoneQ.
  ///
  /// In ja, this message translates to:
  /// **'この予定は照合済みです'**
  String get reconAlreadyDoneQ;

  /// No description provided for @reconAlreadyDoneBody.
  ///
  /// In ja, this message translates to:
  /// **'追加で取り込むと在庫にもう一度加算されます。間違いを直す場合は、受領履歴から該当の受領を取り消してください。'**
  String get reconAlreadyDoneBody;

  /// No description provided for @doubleScanWarning.
  ///
  /// In ja, this message translates to:
  /// **'{code} が予定数を超えました（二重スキャン？）'**
  String doubleScanWarning(String code);

  /// No description provided for @receiptHistoryTitle.
  ///
  /// In ja, this message translates to:
  /// **'受領履歴／訂正'**
  String get receiptHistoryTitle;

  /// Receipt detail: no lines and no parcels.
  ///
  /// In ja, this message translates to:
  /// **'明細がありません'**
  String get receiptEmpty;

  /// No description provided for @receiptEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'この予定を照合するたびに、受領がここに記録され、取り消せます。'**
  String get receiptEmptyBody;

  /// No description provided for @receiptCancelAction.
  ///
  /// In ja, this message translates to:
  /// **'受領を取消'**
  String get receiptCancelAction;

  /// No description provided for @receiptCancelledBadge.
  ///
  /// In ja, this message translates to:
  /// **'取消済み'**
  String get receiptCancelledBadge;

  /// No description provided for @receiptCancelQ.
  ///
  /// In ja, this message translates to:
  /// **'この受領を取り消しますか？'**
  String get receiptCancelQ;

  /// No description provided for @receiptCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'この受領で加算した数量と在庫を差し戻します。'**
  String get receiptCancelBody;

  /// No description provided for @receiptCancelledDone.
  ///
  /// In ja, this message translates to:
  /// **'受領を取り消しました'**
  String get receiptCancelledDone;

  /// No description provided for @showCompletedPlans.
  ///
  /// In ja, this message translates to:
  /// **'照合済みも表示'**
  String get showCompletedPlans;

  /// No description provided for @hideCompletedPlans.
  ///
  /// In ja, this message translates to:
  /// **'照合済みを隠す'**
  String get hideCompletedPlans;

  /// No description provided for @reconcileDone.
  ///
  /// In ja, this message translates to:
  /// **'照合を完了しました'**
  String get reconcileDone;

  /// No description provided for @reconcileEmptyCounts.
  ///
  /// In ja, this message translates to:
  /// **'まだ計数がありません。スキャンして開始してください。'**
  String get reconcileEmptyCounts;

  /// No description provided for @unexpectedItem.
  ///
  /// In ja, this message translates to:
  /// **'想定外の品目'**
  String get unexpectedItem;

  /// No description provided for @enterQuantityFor.
  ///
  /// In ja, this message translates to:
  /// **'{code} の数量'**
  String enterQuantityFor(String code);

  /// No description provided for @planImportTitle.
  ///
  /// In ja, this message translates to:
  /// **'予定を取り込む'**
  String get planImportTitle;

  /// No description provided for @planImportHint.
  ///
  /// In ja, this message translates to:
  /// **'Excel / PDF / 画像を選んでアップロードすると、自動で予定に登録します。'**
  String get planImportHint;

  /// No description provided for @planImportChooseFirst.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選び、伝票番号を入力してください。'**
  String get planImportChooseFirst;

  /// No description provided for @planImportedSummary.
  ///
  /// In ja, this message translates to:
  /// **'{count} 品目・合計 {total} 本を取り込みました'**
  String planImportedSummary(int count, int total);

  /// No description provided for @planReadAction.
  ///
  /// In ja, this message translates to:
  /// **'読み取る'**
  String get planReadAction;

  /// No description provided for @planReading.
  ///
  /// In ja, this message translates to:
  /// **'読取中…'**
  String get planReading;

  /// No description provided for @importFormatsHint.
  ///
  /// In ja, this message translates to:
  /// **'Excel / PDF / 画像 に対応'**
  String get importFormatsHint;

  /// No description provided for @importChooseFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選ぶ'**
  String get importChooseFile;

  /// No description provided for @changeFile.
  ///
  /// In ja, this message translates to:
  /// **'変更'**
  String get changeFile;

  /// No description provided for @importHeaderSection.
  ///
  /// In ja, this message translates to:
  /// **'ヘッダー情報'**
  String get importHeaderSection;

  /// No description provided for @importLinesPreview.
  ///
  /// In ja, this message translates to:
  /// **'明細プレビュー'**
  String get importLinesPreview;

  /// No description provided for @importLinesEmpty.
  ///
  /// In ja, this message translates to:
  /// **'明細はまだありません。「行を追加」から入力できます。'**
  String get importLinesEmpty;

  /// No description provided for @importAddLine.
  ///
  /// In ja, this message translates to:
  /// **'行を追加'**
  String get importAddLine;

  /// No description provided for @importEditLine.
  ///
  /// In ja, this message translates to:
  /// **'明細を編集'**
  String get importEditLine;

  /// No description provided for @importLineJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get importLineJan;

  /// No description provided for @importLineProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get importLineProduct;

  /// No description provided for @importLineQuantity.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get importLineQuantity;

  /// No description provided for @importSplitLine.
  ///
  /// In ja, this message translates to:
  /// **'行を分割'**
  String get importSplitLine;

  /// No description provided for @importMergeDuplicates.
  ///
  /// In ja, this message translates to:
  /// **'同じJANをまとめる'**
  String get importMergeDuplicates;

  /// No description provided for @planReviewTitle.
  ///
  /// In ja, this message translates to:
  /// **'ヘッダーの確認'**
  String get planReviewTitle;

  /// No description provided for @planReviewHint.
  ///
  /// In ja, this message translates to:
  /// **'納品書から自動で読み取りました。間違い・空欄は登録前にここで修正できます。'**
  String get planReviewHint;

  /// No description provided for @planCommitAction.
  ///
  /// In ja, this message translates to:
  /// **'登録する'**
  String get planCommitAction;

  /// No description provided for @planRegistering.
  ///
  /// In ja, this message translates to:
  /// **'登録中…'**
  String get planRegistering;

  /// No description provided for @planPreviewCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 品目・{total} 本'**
  String planPreviewCount(int count, int total);

  /// No description provided for @fieldRegistrationNumber.
  ///
  /// In ja, this message translates to:
  /// **'登録番号（T…）'**
  String get fieldRegistrationNumber;

  /// No description provided for @fieldCustomerCode.
  ///
  /// In ja, this message translates to:
  /// **'お客様コード'**
  String get fieldCustomerCode;

  /// No description provided for @fieldDocNumber.
  ///
  /// In ja, this message translates to:
  /// **'納品書番号'**
  String get fieldDocNumber;

  /// No description provided for @headerUnreadHint.
  ///
  /// In ja, this message translates to:
  /// **'読み取れませんでした。入力してください'**
  String get headerUnreadHint;

  /// No description provided for @planNeedsReviewBadge.
  ///
  /// In ja, this message translates to:
  /// **'要確認'**
  String get planNeedsReviewBadge;

  /// No description provided for @planUnidentifiedNote.
  ///
  /// In ja, this message translates to:
  /// **'会社名を読み取れなかったため「UNKNOWN」枠の識別番号を採番しました。仕入先を入力すると正しい会社に付け替えられます。'**
  String get planUnidentifiedNote;

  /// No description provided for @referenceNoLabel.
  ///
  /// In ja, this message translates to:
  /// **'整理番号'**
  String get referenceNoLabel;

  /// No description provided for @companyCode.
  ///
  /// In ja, this message translates to:
  /// **'会社コード'**
  String get companyCode;

  /// No description provided for @totalStockTitle.
  ///
  /// In ja, this message translates to:
  /// **'総在庫（JAN別）'**
  String get totalStockTitle;

  /// No description provided for @sortMenu.
  ///
  /// In ja, this message translates to:
  /// **'並び替え'**
  String get sortMenu;

  /// No description provided for @sortByStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫数順'**
  String get sortByStock;

  /// No description provided for @sortByName.
  ///
  /// In ja, this message translates to:
  /// **'商品名順'**
  String get sortByName;

  /// No description provided for @sortByJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN順'**
  String get sortByJan;

  /// No description provided for @stockOnHandUnit.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get stockOnHandUnit;

  /// No description provided for @stockEmpty.
  ///
  /// In ja, this message translates to:
  /// **'在庫がまだありません。'**
  String get stockEmpty;

  /// No description provided for @stockEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'照合を完了すると、JANごとの総在庫がここに集計されます。'**
  String get stockEmptyBody;

  /// No description provided for @featShipment.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get featShipment;

  /// No description provided for @featShipmentDesc.
  ///
  /// In ja, this message translates to:
  /// **'出庫リストを取り込み、段ボールに小分けして在庫を引く'**
  String get featShipmentDesc;

  /// No description provided for @shipmentListTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get shipmentListTitle;

  /// No description provided for @shipmentImportTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫リストを取り込む'**
  String get shipmentImportTitle;

  /// No description provided for @shipmentEmpty.
  ///
  /// In ja, this message translates to:
  /// **'出庫はありません。'**
  String get shipmentEmpty;

  /// No description provided for @shipmentEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'得意先のExcel / PDF を取り込んで出庫を始めます。'**
  String get shipmentEmptyBody;

  /// No description provided for @shipmentSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'出庫番号・得意先で検索'**
  String get shipmentSearchHint;

  /// No description provided for @shipmentStatusOpen.
  ///
  /// In ja, this message translates to:
  /// **'梱包待ち'**
  String get shipmentStatusOpen;

  /// No description provided for @shipmentStatusPacking.
  ///
  /// In ja, this message translates to:
  /// **'梱包中'**
  String get shipmentStatusPacking;

  /// No description provided for @shipmentStatusShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み'**
  String get shipmentStatusShipped;

  /// No description provided for @shipmentStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get shipmentStatusCancelled;

  /// No description provided for @cartonCountLabel.
  ///
  /// In ja, this message translates to:
  /// **'{count} 箱'**
  String cartonCountLabel(int count);

  /// No description provided for @shipmentLinesSection.
  ///
  /// In ja, this message translates to:
  /// **'出庫リスト'**
  String get shipmentLinesSection;

  /// No description provided for @cartonsSection.
  ///
  /// In ja, this message translates to:
  /// **'段ボール'**
  String get cartonsSection;

  /// No description provided for @packProgress.
  ///
  /// In ja, this message translates to:
  /// **'梱包 {packed} / {total}'**
  String packProgress(int packed, int total);

  /// No description provided for @addCarton.
  ///
  /// In ja, this message translates to:
  /// **'段ボールを追加'**
  String get addCarton;

  /// No description provided for @cartonNoLabel.
  ///
  /// In ja, this message translates to:
  /// **'段ボール #{no}'**
  String cartonNoLabel(int no);

  /// No description provided for @cartonLabelHint.
  ///
  /// In ja, this message translates to:
  /// **'ラベル（任意）例: A-1'**
  String get cartonLabelHint;

  /// No description provided for @cartonEditTitle.
  ///
  /// In ja, this message translates to:
  /// **'段ボールの中身'**
  String get cartonEditTitle;

  /// No description provided for @cartonStatusOpen.
  ///
  /// In ja, this message translates to:
  /// **'梱包中'**
  String get cartonStatusOpen;

  /// No description provided for @cartonStatusPacked.
  ///
  /// In ja, this message translates to:
  /// **'梱包済み'**
  String get cartonStatusPacked;

  /// No description provided for @cartonStatusShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み'**
  String get cartonStatusShipped;

  /// No description provided for @cartonStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get cartonStatusCancelled;

  /// No description provided for @cartonMeasurementsAction.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量を編集'**
  String get cartonMeasurementsAction;

  /// No description provided for @cartonMeasurementsSection.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量'**
  String get cartonMeasurementsSection;

  /// No description provided for @cartonTypeHint.
  ///
  /// In ja, this message translates to:
  /// **'種類（任意）例: 60サイズ'**
  String get cartonTypeHint;

  /// No description provided for @cartonLength.
  ///
  /// In ja, this message translates to:
  /// **'長さ'**
  String get cartonLength;

  /// No description provided for @cartonWidth.
  ///
  /// In ja, this message translates to:
  /// **'幅'**
  String get cartonWidth;

  /// No description provided for @cartonHeight.
  ///
  /// In ja, this message translates to:
  /// **'高さ'**
  String get cartonHeight;

  /// No description provided for @cartonDimensionsCm.
  ///
  /// In ja, this message translates to:
  /// **'{length} × {width} × {height} cm'**
  String cartonDimensionsCm(String length, String width, String height);

  /// No description provided for @cartonClose.
  ///
  /// In ja, this message translates to:
  /// **'箱を閉じる'**
  String get cartonClose;

  /// No description provided for @cartonCloseEmptyHint.
  ///
  /// In ja, this message translates to:
  /// **'空の箱は閉じられません'**
  String get cartonCloseEmptyHint;

  /// No description provided for @cartonClosed.
  ///
  /// In ja, this message translates to:
  /// **'箱を閉じました'**
  String get cartonClosed;

  /// No description provided for @cartonReopen.
  ///
  /// In ja, this message translates to:
  /// **'箱を開け直す'**
  String get cartonReopen;

  /// No description provided for @cartonReopened.
  ///
  /// In ja, this message translates to:
  /// **'箱を開け直しました'**
  String get cartonReopened;

  /// No description provided for @cartonMustReopenToEdit.
  ///
  /// In ja, this message translates to:
  /// **'編集するには箱を開け直してください'**
  String get cartonMustReopenToEdit;

  /// No description provided for @cartonAddParcel.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get cartonAddParcel;

  /// No description provided for @cartonPackQuantity.
  ///
  /// In ja, this message translates to:
  /// **'梱包数'**
  String get cartonPackQuantity;

  /// No description provided for @cartonUnpackedCount.
  ///
  /// In ja, this message translates to:
  /// **'残り {qty}'**
  String cartonUnpackedCount(int qty);

  /// No description provided for @cartonLineDone.
  ///
  /// In ja, this message translates to:
  /// **'梱包完了'**
  String get cartonLineDone;

  /// No description provided for @cartonRenameAction.
  ///
  /// In ja, this message translates to:
  /// **'名前を変更'**
  String get cartonRenameAction;

  /// No description provided for @cartonRenameTitle.
  ///
  /// In ja, this message translates to:
  /// **'段ボールの名前'**
  String get cartonRenameTitle;

  /// No description provided for @cartonSerialNumber.
  ///
  /// In ja, this message translates to:
  /// **'シリアル番号'**
  String get cartonSerialNumber;

  /// No description provided for @cartonContentsSection.
  ///
  /// In ja, this message translates to:
  /// **'この箱の中身'**
  String get cartonContentsSection;

  /// No description provided for @cartonContentsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ何も入っていません'**
  String get cartonContentsEmpty;

  /// No description provided for @packRemaining.
  ///
  /// In ja, this message translates to:
  /// **'未梱包'**
  String get packRemaining;

  /// No description provided for @packThisCarton.
  ///
  /// In ja, this message translates to:
  /// **'この箱'**
  String get packThisCarton;

  /// No description provided for @overpackWarning.
  ///
  /// In ja, this message translates to:
  /// **'梱包数が出庫数を超えています。'**
  String get overpackWarning;

  /// No description provided for @shipConfirmAction.
  ///
  /// In ja, this message translates to:
  /// **'出庫確定'**
  String get shipConfirmAction;

  /// No description provided for @shipConfirmQ.
  ///
  /// In ja, this message translates to:
  /// **'出庫を確定しますか？'**
  String get shipConfirmQ;

  /// No description provided for @shipConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'在庫から数量を引いて出庫を確定します。'**
  String get shipConfirmBody;

  /// No description provided for @shipShortWarning.
  ///
  /// In ja, this message translates to:
  /// **'在庫が不足している品目があります。在庫はマイナスにはなりません。確定しますか？'**
  String get shipShortWarning;

  /// No description provided for @shipDone.
  ///
  /// In ja, this message translates to:
  /// **'出庫を確定しました'**
  String get shipDone;

  /// No description provided for @shipCancelAction.
  ///
  /// In ja, this message translates to:
  /// **'出庫を取消'**
  String get shipCancelAction;

  /// No description provided for @shipCancelQ.
  ///
  /// In ja, this message translates to:
  /// **'この出庫を取り消しますか？'**
  String get shipCancelQ;

  /// No description provided for @shipCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'引いた数量を在庫に戻し、出庫を未確定に戻します。'**
  String get shipCancelBody;

  /// No description provided for @shipCancelledDone.
  ///
  /// In ja, this message translates to:
  /// **'出庫を未確定に戻しました'**
  String get shipCancelledDone;

  /// No description provided for @printOverall.
  ///
  /// In ja, this message translates to:
  /// **'出庫リストを印刷/PDF'**
  String get printOverall;

  /// No description provided for @printAllCartons.
  ///
  /// In ja, this message translates to:
  /// **'段ボール別を印刷/PDF'**
  String get printAllCartons;

  /// No description provided for @printThisCarton.
  ///
  /// In ja, this message translates to:
  /// **'印刷/PDF'**
  String get printThisCarton;

  /// No description provided for @printDeliverySlip.
  ///
  /// In ja, this message translates to:
  /// **'送り状を印刷/PDF'**
  String get printDeliverySlip;

  /// No description provided for @printMenu.
  ///
  /// In ja, this message translates to:
  /// **'印刷/PDF'**
  String get printMenu;

  /// No description provided for @senderSettingsTitle.
  ///
  /// In ja, this message translates to:
  /// **'差出人（自社）設定'**
  String get senderSettingsTitle;

  /// No description provided for @senderSettingsHint.
  ///
  /// In ja, this message translates to:
  /// **'差出人のデフォルトとして保存します。印刷時にどの項目を載せるか毎回選べます。'**
  String get senderSettingsHint;

  /// No description provided for @senderPickTitle.
  ///
  /// In ja, this message translates to:
  /// **'この印刷の差出人'**
  String get senderPickTitle;

  /// No description provided for @senderInclude.
  ///
  /// In ja, this message translates to:
  /// **'差出人を印刷する'**
  String get senderInclude;

  /// No description provided for @senderNoneSet.
  ///
  /// In ja, this message translates to:
  /// **'差出人が未設定です。'**
  String get senderNoneSet;

  /// No description provided for @senderSaved.
  ///
  /// In ja, this message translates to:
  /// **'差出人情報を保存しました'**
  String get senderSaved;

  /// No description provided for @senderPreview.
  ///
  /// In ja, this message translates to:
  /// **'印刷プレビュー'**
  String get senderPreview;

  /// No description provided for @fieldCompanyName.
  ///
  /// In ja, this message translates to:
  /// **'会社名'**
  String get fieldCompanyName;

  /// No description provided for @fieldPostalCode.
  ///
  /// In ja, this message translates to:
  /// **'郵便番号'**
  String get fieldPostalCode;

  /// No description provided for @fieldFax.
  ///
  /// In ja, this message translates to:
  /// **'FAX'**
  String get fieldFax;

  /// No description provided for @fieldNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get fieldNote;

  /// No description provided for @deleteCartonQ.
  ///
  /// In ja, this message translates to:
  /// **'この段ボールを削除しますか？'**
  String get deleteCartonQ;

  /// No description provided for @actionSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get actionDelete;

  /// No description provided for @dashOverview.
  ///
  /// In ja, this message translates to:
  /// **'概況'**
  String get dashOverview;

  /// No description provided for @dashInboundToday.
  ///
  /// In ja, this message translates to:
  /// **'本日の入庫'**
  String get dashInboundToday;

  /// No description provided for @dashOutboundToday.
  ///
  /// In ja, this message translates to:
  /// **'本日の出庫'**
  String get dashOutboundToday;

  /// No description provided for @dashOutstanding.
  ///
  /// In ja, this message translates to:
  /// **'未納'**
  String get dashOutstanding;

  /// No description provided for @dashTotalStock.
  ///
  /// In ja, this message translates to:
  /// **'総在庫'**
  String get dashTotalStock;

  /// No description provided for @dashLowStock.
  ///
  /// In ja, this message translates to:
  /// **'要注意在庫'**
  String get dashLowStock;

  /// No description provided for @dashTrendTitle.
  ///
  /// In ja, this message translates to:
  /// **'入出庫の推移（14日）'**
  String get dashTrendTitle;

  /// No description provided for @dashInbound.
  ///
  /// In ja, this message translates to:
  /// **'入庫'**
  String get dashInbound;

  /// No description provided for @dashOutbound.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get dashOutbound;

  /// No description provided for @dashOutstandingListTitle.
  ///
  /// In ja, this message translates to:
  /// **'未納リスト'**
  String get dashOutstandingListTitle;

  /// No description provided for @dashLowStockListTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫アラート'**
  String get dashLowStockListTitle;

  /// No description provided for @dashNoOutstanding.
  ///
  /// In ja, this message translates to:
  /// **'未納はありません'**
  String get dashNoOutstanding;

  /// No description provided for @dashNoAlerts.
  ///
  /// In ja, this message translates to:
  /// **'在庫アラートはありません'**
  String get dashNoAlerts;

  /// No description provided for @dashCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件'**
  String dashCount(int count);

  /// No description provided for @dashSkuCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} SKU'**
  String dashSkuCount(int count);

  /// No description provided for @dashThreshold.
  ///
  /// In ja, this message translates to:
  /// **'しきい値 {count}'**
  String dashThreshold(int count);

  /// No description provided for @whAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'すべての倉庫'**
  String get whAllWarehouses;

  /// No description provided for @whSwitch.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を切替'**
  String get whSwitch;

  /// No description provided for @whAdd.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を追加'**
  String get whAdd;

  /// No description provided for @whAddTitle.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を追加'**
  String get whAddTitle;

  /// No description provided for @whManage.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を管理'**
  String get whManage;

  /// No description provided for @whOverviewTitle.
  ///
  /// In ja, this message translates to:
  /// **'倉庫一覧'**
  String get whOverviewTitle;

  /// No description provided for @whTotals.
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get whTotals;

  /// No description provided for @whFieldCode.
  ///
  /// In ja, this message translates to:
  /// **'倉庫コード'**
  String get whFieldCode;

  /// No description provided for @whFieldName.
  ///
  /// In ja, this message translates to:
  /// **'倉庫名'**
  String get whFieldName;

  /// No description provided for @whFieldAddress.
  ///
  /// In ja, this message translates to:
  /// **'住所'**
  String get whFieldAddress;

  /// No description provided for @whFieldPhone.
  ///
  /// In ja, this message translates to:
  /// **'電話'**
  String get whFieldPhone;

  /// No description provided for @whFieldTimezone.
  ///
  /// In ja, this message translates to:
  /// **'タイムゾーン'**
  String get whFieldTimezone;

  /// No description provided for @whFieldActive.
  ///
  /// In ja, this message translates to:
  /// **'有効'**
  String get whFieldActive;

  /// No description provided for @whFieldDefaultBins.
  ///
  /// In ja, this message translates to:
  /// **'初期の棚を作成する'**
  String get whFieldDefaultBins;

  /// No description provided for @whFieldDefaultBinsHelp.
  ///
  /// In ja, this message translates to:
  /// **'入荷仮置・検品保留・出荷・通常棚の4つを自動作成します。'**
  String get whFieldDefaultBinsHelp;

  /// No description provided for @whFieldReceivingBin.
  ///
  /// In ja, this message translates to:
  /// **'デフォルト入荷エリア'**
  String get whFieldReceivingBin;

  /// No description provided for @whFieldShippingBin.
  ///
  /// In ja, this message translates to:
  /// **'デフォルト出荷エリア'**
  String get whFieldShippingBin;

  /// No description provided for @whCodeRequired.
  ///
  /// In ja, this message translates to:
  /// **'倉庫コードを入力してください'**
  String get whCodeRequired;

  /// No description provided for @whNameRequired.
  ///
  /// In ja, this message translates to:
  /// **'倉庫名を入力してください'**
  String get whNameRequired;

  /// No description provided for @whCreated.
  ///
  /// In ja, this message translates to:
  /// **'倉庫「{name}」を追加しました'**
  String whCreated(String name);

  /// No description provided for @whInactive.
  ///
  /// In ja, this message translates to:
  /// **'無効'**
  String get whInactive;

  /// No description provided for @whStatInbound.
  ///
  /// In ja, this message translates to:
  /// **'入荷待ち'**
  String get whStatInbound;

  /// No description provided for @whStatOutbound.
  ///
  /// In ja, this message translates to:
  /// **'出荷待ち'**
  String get whStatOutbound;

  /// No description provided for @whStatSku.
  ///
  /// In ja, this message translates to:
  /// **'SKU'**
  String get whStatSku;

  /// No description provided for @whStatOnHand.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get whStatOnHand;

  /// No description provided for @noRoleAssigned.
  ///
  /// In ja, this message translates to:
  /// **'権限がまだ割り当てられていません'**
  String get noRoleAssigned;

  /// No description provided for @noRoleAssignedBody.
  ///
  /// In ja, this message translates to:
  /// **'サインインはできていますが、まだ役割（ロール）が割り当てられていないため、使える機能がありません。システム管理者に権限の割り当てを依頼してください。'**
  String get noRoleAssignedBody;

  /// No description provided for @whNoAssignedWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫が割り当てられていません'**
  String get whNoAssignedWarehouse;

  /// No description provided for @whNoAssignedWarehouseBody.
  ///
  /// In ja, this message translates to:
  /// **'あなたのアカウントはまだどの倉庫にも割り当てられていないため、在庫の閲覧や作業ができません。システム管理者に倉庫の割り当てを依頼してください。'**
  String get whNoAssignedWarehouseBody;

  /// No description provided for @whNoWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'倉庫がまだありません'**
  String get whNoWarehouses;

  /// No description provided for @whBinsTitle.
  ///
  /// In ja, this message translates to:
  /// **'棚（ロケーション）'**
  String get whBinsTitle;

  /// No description provided for @whBinStaging.
  ///
  /// In ja, this message translates to:
  /// **'入荷仮置'**
  String get whBinStaging;

  /// No description provided for @whBinPickable.
  ///
  /// In ja, this message translates to:
  /// **'通常棚'**
  String get whBinPickable;

  /// No description provided for @whBinPickableStaging.
  ///
  /// In ja, this message translates to:
  /// **'仮置(引当可)'**
  String get whBinPickableStaging;

  /// No description provided for @whBinQcHold.
  ///
  /// In ja, this message translates to:
  /// **'検品保留'**
  String get whBinQcHold;

  /// No description provided for @whBinShipping.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get whBinShipping;

  /// No description provided for @whBinReturns.
  ///
  /// In ja, this message translates to:
  /// **'返品'**
  String get whBinReturns;

  /// No description provided for @whBinDamaged.
  ///
  /// In ja, this message translates to:
  /// **'破損'**
  String get whBinDamaged;

  /// No description provided for @whBinVirtual.
  ///
  /// In ja, this message translates to:
  /// **'仮想'**
  String get whBinVirtual;

  /// No description provided for @ledgerTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫履歴'**
  String get ledgerTitle;

  /// No description provided for @ledgerSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'この商品の在庫が動いた理由'**
  String get ledgerSubtitle;

  /// No description provided for @ledgerEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ在庫の動きがありません'**
  String get ledgerEmpty;

  /// No description provided for @ledgerBeforeAfter.
  ///
  /// In ja, this message translates to:
  /// **'変更前 → 変更後'**
  String get ledgerBeforeAfter;

  /// No description provided for @mvOpening.
  ///
  /// In ja, this message translates to:
  /// **'期首'**
  String get mvOpening;

  /// No description provided for @mvReceipt.
  ///
  /// In ja, this message translates to:
  /// **'入庫'**
  String get mvReceipt;

  /// No description provided for @mvReceiptCancel.
  ///
  /// In ja, this message translates to:
  /// **'入庫取消'**
  String get mvReceiptCancel;

  /// No description provided for @mvPutaway.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ'**
  String get mvPutaway;

  /// No description provided for @mvPick.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング'**
  String get mvPick;

  /// No description provided for @mvShip.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get mvShip;

  /// No description provided for @mvShipCancel.
  ///
  /// In ja, this message translates to:
  /// **'出庫取消'**
  String get mvShipCancel;

  /// No description provided for @mvAdjust.
  ///
  /// In ja, this message translates to:
  /// **'在庫調整'**
  String get mvAdjust;

  /// No description provided for @mvCount.
  ///
  /// In ja, this message translates to:
  /// **'棚卸'**
  String get mvCount;

  /// No description provided for @mvTransferIn.
  ///
  /// In ja, this message translates to:
  /// **'移動入庫'**
  String get mvTransferIn;

  /// No description provided for @mvTransferOut.
  ///
  /// In ja, this message translates to:
  /// **'移動出庫'**
  String get mvTransferOut;

  /// No description provided for @qcTitle.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get qcTitle;

  /// No description provided for @qcListEmpty.
  ///
  /// In ja, this message translates to:
  /// **'検品はまだありません'**
  String get qcListEmpty;

  /// No description provided for @qcListEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'受領履歴から検品を開始できます。'**
  String get qcListEmptyBody;

  /// No description provided for @qcStart.
  ///
  /// In ja, this message translates to:
  /// **'検品を開始'**
  String get qcStart;

  /// No description provided for @qcComplete.
  ///
  /// In ja, this message translates to:
  /// **'検品を確定'**
  String get qcComplete;

  /// No description provided for @qcResultPending.
  ///
  /// In ja, this message translates to:
  /// **'未検品'**
  String get qcResultPending;

  /// No description provided for @qcResultPass.
  ///
  /// In ja, this message translates to:
  /// **'合格'**
  String get qcResultPass;

  /// No description provided for @qcResultFail.
  ///
  /// In ja, this message translates to:
  /// **'不合格'**
  String get qcResultFail;

  /// No description provided for @qcResultPartial.
  ///
  /// In ja, this message translates to:
  /// **'一部合格'**
  String get qcResultPartial;

  /// No description provided for @qcResultHold.
  ///
  /// In ja, this message translates to:
  /// **'保留'**
  String get qcResultHold;

  /// No description provided for @qcPassed.
  ///
  /// In ja, this message translates to:
  /// **'合格数'**
  String get qcPassed;

  /// No description provided for @qcFailed.
  ///
  /// In ja, this message translates to:
  /// **'不良数'**
  String get qcFailed;

  /// No description provided for @qcExpected.
  ///
  /// In ja, this message translates to:
  /// **'予定'**
  String get qcExpected;

  /// No description provided for @qcActual.
  ///
  /// In ja, this message translates to:
  /// **'実数'**
  String get qcActual;

  /// No description provided for @qcDiscrepancy.
  ///
  /// In ja, this message translates to:
  /// **'差異'**
  String get qcDiscrepancy;

  /// No description provided for @qcLot.
  ///
  /// In ja, this message translates to:
  /// **'ロット'**
  String get qcLot;

  /// No description provided for @qcNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get qcNote;

  /// No description provided for @qcHold.
  ///
  /// In ja, this message translates to:
  /// **'保留にする'**
  String get qcHold;

  /// No description provided for @qcRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録'**
  String get qcRecord;

  /// No description provided for @qcUnchecked.
  ///
  /// In ja, this message translates to:
  /// **'未検品 {count} 件'**
  String qcUnchecked(int count);

  /// No description provided for @qcCompleteBlocked.
  ///
  /// In ja, this message translates to:
  /// **'未検品の明細があるため確定できません'**
  String get qcCompleteBlocked;

  /// No description provided for @qcCompleted.
  ///
  /// In ja, this message translates to:
  /// **'検品を確定しました（{status}）'**
  String qcCompleted(String status);

  /// No description provided for @qcFailedUnits.
  ///
  /// In ja, this message translates to:
  /// **'不良 {count}'**
  String qcFailedUnits(int count);

  /// No description provided for @qcSplitHint.
  ///
  /// In ja, this message translates to:
  /// **'合格数と不良数を入力してください（合計が実数になります）'**
  String get qcSplitHint;

  /// No description provided for @qcAttachmentsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'写真はまだありません'**
  String get qcAttachmentsEmpty;

  /// No description provided for @qcAttachmentCamera.
  ///
  /// In ja, this message translates to:
  /// **'カメラで撮影'**
  String get qcAttachmentCamera;

  /// No description provided for @qcAttachmentGallery.
  ///
  /// In ja, this message translates to:
  /// **'ギャラリーから選択'**
  String get qcAttachmentGallery;

  /// No description provided for @whFieldUsesLocations.
  ///
  /// In ja, this message translates to:
  /// **'棚（ロケーション）で管理する'**
  String get whFieldUsesLocations;

  /// No description provided for @whFieldUsesLocationsHelp.
  ///
  /// In ja, this message translates to:
  /// **'オフのままなら在庫は倉庫単位で管理します。棚番で管理する場合だけオンにしてください（後から変更できます）。'**
  String get whFieldUsesLocationsHelp;

  /// No description provided for @whLocationsOn.
  ///
  /// In ja, this message translates to:
  /// **'棚管理'**
  String get whLocationsOn;

  /// No description provided for @adjTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫調整'**
  String get adjTitle;

  /// No description provided for @adjNew.
  ///
  /// In ja, this message translates to:
  /// **'在庫を調整'**
  String get adjNew;

  /// No description provided for @adjEmpty.
  ///
  /// In ja, this message translates to:
  /// **'調整履歴はまだありません'**
  String get adjEmpty;

  /// No description provided for @adjEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'破損・紛失・発見などの理由を付けて在庫を補正できます。'**
  String get adjEmptyBody;

  /// No description provided for @adjJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get adjJan;

  /// No description provided for @adjQuantity.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get adjQuantity;

  /// No description provided for @adjReason.
  ///
  /// In ja, this message translates to:
  /// **'理由'**
  String get adjReason;

  /// No description provided for @adjNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get adjNote;

  /// No description provided for @adjApply.
  ///
  /// In ja, this message translates to:
  /// **'調整を確定'**
  String get adjApply;

  /// No description provided for @adjConfirmQ.
  ///
  /// In ja, this message translates to:
  /// **'在庫を調整しますか？'**
  String get adjConfirmQ;

  /// No description provided for @adjConfirmIrreversible.
  ///
  /// In ja, this message translates to:
  /// **'この操作は取り消せません。'**
  String get adjConfirmIrreversible;

  /// No description provided for @adjConfirmAction.
  ///
  /// In ja, this message translates to:
  /// **'調整する'**
  String get adjConfirmAction;

  /// No description provided for @adjDone.
  ///
  /// In ja, this message translates to:
  /// **'在庫を調整しました（{delta}）'**
  String adjDone(String delta);

  /// No description provided for @adjNeedsWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'先に倉庫を選んでください'**
  String get adjNeedsWarehouse;

  /// No description provided for @adjJanRequired.
  ///
  /// In ja, this message translates to:
  /// **'JANコードを入力してください'**
  String get adjJanRequired;

  /// No description provided for @adjDeltaRequired.
  ///
  /// In ja, this message translates to:
  /// **'1以上の数量を入力してください'**
  String get adjDeltaRequired;

  /// No description provided for @reasonDamage.
  ///
  /// In ja, this message translates to:
  /// **'破損'**
  String get reasonDamage;

  /// No description provided for @reasonLoss.
  ///
  /// In ja, this message translates to:
  /// **'紛失'**
  String get reasonLoss;

  /// No description provided for @reasonFound.
  ///
  /// In ja, this message translates to:
  /// **'発見'**
  String get reasonFound;

  /// No description provided for @reasonCorrection.
  ///
  /// In ja, this message translates to:
  /// **'入力訂正'**
  String get reasonCorrection;

  /// No description provided for @reasonReturn.
  ///
  /// In ja, this message translates to:
  /// **'返品戻し'**
  String get reasonReturn;

  /// No description provided for @reasonInternalUse.
  ///
  /// In ja, this message translates to:
  /// **'社内消費'**
  String get reasonInternalUse;

  /// No description provided for @reasonOther.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get reasonOther;

  /// No description provided for @cntTitle.
  ///
  /// In ja, this message translates to:
  /// **'棚卸'**
  String get cntTitle;

  /// No description provided for @cntEmpty.
  ///
  /// In ja, this message translates to:
  /// **'棚卸はまだありません'**
  String get cntEmpty;

  /// No description provided for @cntEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'実地棚卸を開始すると、現在の在庫が控えられます。'**
  String get cntEmptyBody;

  /// No description provided for @cntStart.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を開始'**
  String get cntStart;

  /// No description provided for @cntBlind.
  ///
  /// In ja, this message translates to:
  /// **'ブラインド棚卸'**
  String get cntBlind;

  /// No description provided for @cntBlindHelp.
  ///
  /// In ja, this message translates to:
  /// **'数え終わるまで理論在庫を表示しません。先入観なく数えられます。'**
  String get cntBlindHelp;

  /// No description provided for @cntSystem.
  ///
  /// In ja, this message translates to:
  /// **'理論'**
  String get cntSystem;

  /// No description provided for @cntCounted.
  ///
  /// In ja, this message translates to:
  /// **'実査'**
  String get cntCounted;

  /// No description provided for @cntVariance.
  ///
  /// In ja, this message translates to:
  /// **'差異'**
  String get cntVariance;

  /// No description provided for @cntHidden.
  ///
  /// In ja, this message translates to:
  /// **'確定まで非表示'**
  String get cntHidden;

  /// No description provided for @cntRecord.
  ///
  /// In ja, this message translates to:
  /// **'実査数を入力'**
  String get cntRecord;

  /// No description provided for @cntComplete.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を確定'**
  String get cntComplete;

  /// No description provided for @cntCancel.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を中止'**
  String get cntCancel;

  /// No description provided for @cntCompleteQ.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を確定しますか？'**
  String get cntCompleteQ;

  /// No description provided for @cntCompleteBody.
  ///
  /// In ja, this message translates to:
  /// **'差異のある行だけ在庫を補正し、棚卸として記録します。'**
  String get cntCompleteBody;

  /// No description provided for @cntCancelQ.
  ///
  /// In ja, this message translates to:
  /// **'この棚卸を中止しますか？'**
  String get cntCancelQ;

  /// No description provided for @cntCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'実査した数値は破棄され、在庫は変わりません。'**
  String get cntCancelBody;

  /// No description provided for @cntCancelled.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を中止しました'**
  String get cntCancelled;

  /// No description provided for @cntProgress.
  ///
  /// In ja, this message translates to:
  /// **'{counted}/{total} 実査済み'**
  String cntProgress(int counted, int total);

  /// No description provided for @cntCompleted.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を確定しました（{lines}行を補正・純増減 {net}）'**
  String cntCompleted(int lines, String net);

  /// No description provided for @cntUncountedWarn.
  ///
  /// In ja, this message translates to:
  /// **'未実査 {count} 行はそのまま残ります（0とはみなしません）'**
  String cntUncountedWarn(int count);

  /// No description provided for @cntStatusCounting.
  ///
  /// In ja, this message translates to:
  /// **'実査中'**
  String get cntStatusCounting;

  /// No description provided for @cntStatusCompleted.
  ///
  /// In ja, this message translates to:
  /// **'確定済み'**
  String get cntStatusCompleted;

  /// No description provided for @cntStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'中止'**
  String get cntStatusCancelled;

  /// No description provided for @pickListsTitle.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング'**
  String get pickListsTitle;

  /// No description provided for @pickStart.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング開始'**
  String get pickStart;

  /// No description provided for @pickChooseShipment.
  ///
  /// In ja, this message translates to:
  /// **'出荷を選択'**
  String get pickChooseShipment;

  /// No description provided for @pickNoShipments.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング対象の出荷がありません'**
  String get pickNoShipments;

  /// No description provided for @pickStatusPicking.
  ///
  /// In ja, this message translates to:
  /// **'ピック中'**
  String get pickStatusPicking;

  /// No description provided for @pickStatusPicked.
  ///
  /// In ja, this message translates to:
  /// **'ピック完了'**
  String get pickStatusPicked;

  /// No description provided for @pickStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'中止'**
  String get pickStatusCancelled;

  /// No description provided for @pickTaskPending.
  ///
  /// In ja, this message translates to:
  /// **'未ピック'**
  String get pickTaskPending;

  /// No description provided for @pickTaskPicked.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get pickTaskPicked;

  /// No description provided for @pickTaskShort.
  ///
  /// In ja, this message translates to:
  /// **'不足'**
  String get pickTaskShort;

  /// No description provided for @pickTaskOver.
  ///
  /// In ja, this message translates to:
  /// **'超過'**
  String get pickTaskOver;

  /// No description provided for @pickPlanned.
  ///
  /// In ja, this message translates to:
  /// **'予定'**
  String get pickPlanned;

  /// No description provided for @pickPickedQty.
  ///
  /// In ja, this message translates to:
  /// **'ピック数'**
  String get pickPickedQty;

  /// No description provided for @pickVariance.
  ///
  /// In ja, this message translates to:
  /// **'差異'**
  String get pickVariance;

  /// No description provided for @pickBin.
  ///
  /// In ja, this message translates to:
  /// **'ロケーション'**
  String get pickBin;

  /// No description provided for @pickBinNone.
  ///
  /// In ja, this message translates to:
  /// **'未指定'**
  String get pickBinNone;

  /// No description provided for @pickRecord.
  ///
  /// In ja, this message translates to:
  /// **'ピック数を記録'**
  String get pickRecord;

  /// No description provided for @pickComplete.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング完了'**
  String get pickComplete;

  /// No description provided for @pickCompleteQ.
  ///
  /// In ja, this message translates to:
  /// **'ピッキングを完了しますか？'**
  String get pickCompleteQ;

  /// No description provided for @pickCompleteBody.
  ///
  /// In ja, this message translates to:
  /// **'梱包工程に進みます。出荷はこのあと別に確定します。'**
  String get pickCompleteBody;

  /// No description provided for @pickCancelAction.
  ///
  /// In ja, this message translates to:
  /// **'ピッキングを中止'**
  String get pickCancelAction;

  /// No description provided for @pickCancelQ.
  ///
  /// In ja, this message translates to:
  /// **'このピッキングを中止しますか？'**
  String get pickCancelQ;

  /// No description provided for @pickCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'記録した数量は破棄されます。在庫は変わりません。'**
  String get pickCancelBody;

  /// No description provided for @pickCancelled.
  ///
  /// In ja, this message translates to:
  /// **'ピッキングを中止しました'**
  String get pickCancelled;

  /// No description provided for @pickCompleted.
  ///
  /// In ja, this message translates to:
  /// **'ピッキングを完了しました（{short}件不足・{over}件超過）'**
  String pickCompleted(int short, int over);

  /// No description provided for @pickCompleteBlocked.
  ///
  /// In ja, this message translates to:
  /// **'未ピックの明細があるため完了できません'**
  String get pickCompleteBlocked;

  /// Pick task item: this parcel has no lot or serial recorded.
  ///
  /// In ja, this message translates to:
  /// **'ロット未記録'**
  String get pickItemNoLot;

  /// Pick task item: tooltip on the remove button.
  ///
  /// In ja, this message translates to:
  /// **'この記録を取り消す'**
  String get pickItemRemove;

  /// Pick task: how much of the picked quantity has no parcel recorded.
  ///
  /// In ja, this message translates to:
  /// **'未記録 {qty}'**
  String pickItemUnattributed(int qty);

  /// Record-pick dialog: optional lot code field label.
  ///
  /// In ja, this message translates to:
  /// **'ロット番号'**
  String get pickLotCode;

  /// Record-pick dialog: hint that the lot code field is optional.
  ///
  /// In ja, this message translates to:
  /// **'任意'**
  String get pickLotCodeHint;

  /// No description provided for @transferTitle.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動'**
  String get transferTitle;

  /// No description provided for @transferNew.
  ///
  /// In ja, this message translates to:
  /// **'移動を作成'**
  String get transferNew;

  /// No description provided for @transferEmpty.
  ///
  /// In ja, this message translates to:
  /// **'移動はまだありません'**
  String get transferEmpty;

  /// No description provided for @transferEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間で在庫を移動すると、ここに表示されます。'**
  String get transferEmptyBody;

  /// No description provided for @transferSource.
  ///
  /// In ja, this message translates to:
  /// **'移動元'**
  String get transferSource;

  /// No description provided for @transferDestination.
  ///
  /// In ja, this message translates to:
  /// **'移動先'**
  String get transferDestination;

  /// No description provided for @transferNeedsTwoWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'倉庫が2つ以上必要です'**
  String get transferNeedsTwoWarehouses;

  /// No description provided for @transferLinesTitle.
  ///
  /// In ja, this message translates to:
  /// **'移動する商品'**
  String get transferLinesTitle;

  /// No description provided for @transferAddLine.
  ///
  /// In ja, this message translates to:
  /// **'商品を追加'**
  String get transferAddLine;

  /// No description provided for @transferLineJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get transferLineJan;

  /// No description provided for @transferLineQuantity.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get transferLineQuantity;

  /// No description provided for @transferLineRequired.
  ///
  /// In ja, this message translates to:
  /// **'1件以上の商品を追加してください'**
  String get transferLineRequired;

  /// No description provided for @transferNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get transferNote;

  /// No description provided for @transferCreate.
  ///
  /// In ja, this message translates to:
  /// **'移動を作成'**
  String get transferCreate;

  /// No description provided for @transferCreated.
  ///
  /// In ja, this message translates to:
  /// **'移動 {number} を作成しました'**
  String transferCreated(String number);

  /// No description provided for @transferStatusDraft.
  ///
  /// In ja, this message translates to:
  /// **'下書き'**
  String get transferStatusDraft;

  /// No description provided for @transferStatusPendingApproval.
  ///
  /// In ja, this message translates to:
  /// **'承認待ち'**
  String get transferStatusPendingApproval;

  /// No description provided for @transferStatusApproved.
  ///
  /// In ja, this message translates to:
  /// **'承認済み'**
  String get transferStatusApproved;

  /// No description provided for @transferStatusPicking.
  ///
  /// In ja, this message translates to:
  /// **'ピック中'**
  String get transferStatusPicking;

  /// No description provided for @transferStatusInTransit.
  ///
  /// In ja, this message translates to:
  /// **'輸送中'**
  String get transferStatusInTransit;

  /// No description provided for @transferStatusReceiving.
  ///
  /// In ja, this message translates to:
  /// **'受入中'**
  String get transferStatusReceiving;

  /// No description provided for @transferStatusCompleted.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get transferStatusCompleted;

  /// No description provided for @transferStatusRejected.
  ///
  /// In ja, this message translates to:
  /// **'却下'**
  String get transferStatusRejected;

  /// No description provided for @transferStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'中止'**
  String get transferStatusCancelled;

  /// No description provided for @transferSubmit.
  ///
  /// In ja, this message translates to:
  /// **'承認を申請'**
  String get transferSubmit;

  /// No description provided for @transferSubmitted.
  ///
  /// In ja, this message translates to:
  /// **'承認を申請しました'**
  String get transferSubmitted;

  /// No description provided for @transferApprove.
  ///
  /// In ja, this message translates to:
  /// **'承認する'**
  String get transferApprove;

  /// No description provided for @transferApproveQ.
  ///
  /// In ja, this message translates to:
  /// **'この移動を承認しますか？'**
  String get transferApproveQ;

  /// No description provided for @transferApproved.
  ///
  /// In ja, this message translates to:
  /// **'移動を承認しました'**
  String get transferApproved;

  /// No description provided for @transferReject.
  ///
  /// In ja, this message translates to:
  /// **'却下する'**
  String get transferReject;

  /// No description provided for @transferRejectQ.
  ///
  /// In ja, this message translates to:
  /// **'この移動を却下しますか？'**
  String get transferRejectQ;

  /// No description provided for @transferRejected.
  ///
  /// In ja, this message translates to:
  /// **'移動を却下しました'**
  String get transferRejected;

  /// No description provided for @transferCancelAction.
  ///
  /// In ja, this message translates to:
  /// **'移動を中止'**
  String get transferCancelAction;

  /// No description provided for @transferCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'在庫はまだ動いていないため、中止しても在庫は変わりません。'**
  String get transferCancelBody;

  /// No description provided for @transferCancelled.
  ///
  /// In ja, this message translates to:
  /// **'移動を中止しました'**
  String get transferCancelled;

  /// No description provided for @transferStartPicking.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング開始'**
  String get transferStartPicking;

  /// No description provided for @transferPickQty.
  ///
  /// In ja, this message translates to:
  /// **'ピック数'**
  String get transferPickQty;

  /// No description provided for @transferPickProgress.
  ///
  /// In ja, this message translates to:
  /// **'{picked} / {total} ピック済み'**
  String transferPickProgress(int picked, int total);

  /// No description provided for @transferCompletePicking.
  ///
  /// In ja, this message translates to:
  /// **'出庫を確定'**
  String get transferCompletePicking;

  /// No description provided for @transferCompletePickingBody.
  ///
  /// In ja, this message translates to:
  /// **'{source} の在庫からピック数を引き、輸送中に切り替えます。'**
  String transferCompletePickingBody(String source);

  /// No description provided for @transferPickIncomplete.
  ///
  /// In ja, this message translates to:
  /// **'未ピックの明細があるため出庫を確定できません'**
  String get transferPickIncomplete;

  /// No description provided for @transferStartReceiving.
  ///
  /// In ja, this message translates to:
  /// **'受入を開始'**
  String get transferStartReceiving;

  /// No description provided for @transferReceiveQty.
  ///
  /// In ja, this message translates to:
  /// **'受入数'**
  String get transferReceiveQty;

  /// No description provided for @transferReceiveProgress.
  ///
  /// In ja, this message translates to:
  /// **'{received} / {total} 受入済み'**
  String transferReceiveProgress(int received, int total);

  /// No description provided for @transferCompleteReceiving.
  ///
  /// In ja, this message translates to:
  /// **'受入を確定'**
  String get transferCompleteReceiving;

  /// No description provided for @transferCompleteReceivingBody.
  ///
  /// In ja, this message translates to:
  /// **'{destination} に受入数を加算し、移動を完了します。'**
  String transferCompleteReceivingBody(String destination);

  /// No description provided for @transferReceiveIncomplete.
  ///
  /// In ja, this message translates to:
  /// **'未受入の明細があるため受入を確定できません'**
  String get transferReceiveIncomplete;

  /// No description provided for @transferCompleted.
  ///
  /// In ja, this message translates to:
  /// **'移動が完了しました（{loss}件で数量差異）'**
  String transferCompleted(int loss);

  /// No description provided for @transferPlanned.
  ///
  /// In ja, this message translates to:
  /// **'予定'**
  String get transferPlanned;

  /// No description provided for @transferLineProductName.
  ///
  /// In ja, this message translates to:
  /// **'商品名（任意）'**
  String get transferLineProductName;

  /// No description provided for @featTransfer.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動'**
  String get featTransfer;

  /// No description provided for @featTransferDesc.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間で在庫を移動'**
  String get featTransferDesc;

  /// No description provided for @auditTitle.
  ///
  /// In ja, this message translates to:
  /// **'監査ログ'**
  String get auditTitle;

  /// No description provided for @auditEmpty.
  ///
  /// In ja, this message translates to:
  /// **'監査ログはまだありません'**
  String get auditEmpty;

  /// No description provided for @auditEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'承認・却下・取消などの操作がここに記録されます。'**
  String get auditEmptyBody;

  /// No description provided for @auditExport.
  ///
  /// In ja, this message translates to:
  /// **'CSVを書き出す'**
  String get auditExport;

  /// No description provided for @auditExported.
  ///
  /// In ja, this message translates to:
  /// **'CSVを保存しました'**
  String get auditExported;

  /// No description provided for @auditExportFailed.
  ///
  /// In ja, this message translates to:
  /// **'CSVの書き出しに失敗しました'**
  String get auditExportFailed;

  /// No description provided for @auditEntity.
  ///
  /// In ja, this message translates to:
  /// **'対象'**
  String get auditEntity;

  /// No description provided for @auditActor.
  ///
  /// In ja, this message translates to:
  /// **'実行者'**
  String get auditActor;

  /// No description provided for @auditActorSystem.
  ///
  /// In ja, this message translates to:
  /// **'システム'**
  String get auditActorSystem;

  /// No description provided for @csvExportTitle.
  ///
  /// In ja, this message translates to:
  /// **'CSVエクスポート'**
  String get csvExportTitle;

  /// No description provided for @featAuditLog.
  ///
  /// In ja, this message translates to:
  /// **'監査ログ'**
  String get featAuditLog;

  /// No description provided for @featAuditLogDesc.
  ///
  /// In ja, this message translates to:
  /// **'操作の記録（CSVで出力）と、システムで起きたエラーのログを確認'**
  String get featAuditLogDesc;

  /// No description provided for @featUserManagement.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー管理'**
  String get featUserManagement;

  /// No description provided for @featUserManagementDesc.
  ///
  /// In ja, this message translates to:
  /// **'サインイン済みのメンバーに権限ロールを割り当て'**
  String get featUserManagementDesc;

  /// No description provided for @featConnectors.
  ///
  /// In ja, this message translates to:
  /// **'コネクタ'**
  String get featConnectors;

  /// No description provided for @featConnectorsDesc.
  ///
  /// In ja, this message translates to:
  /// **'将来の外部連携のために登録された外部システム'**
  String get featConnectorsDesc;

  /// No description provided for @featAiReview.
  ///
  /// In ja, this message translates to:
  /// **'AIレビュー'**
  String get featAiReview;

  /// No description provided for @featAiReviewDesc.
  ///
  /// In ja, this message translates to:
  /// **'AIの抽出結果を反映前に承認・却下'**
  String get featAiReviewDesc;

  /// No description provided for @featProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー'**
  String get featProducts;

  /// No description provided for @featProductsDesc.
  ///
  /// In ja, this message translates to:
  /// **'実際に扱う商品。在庫・発注・入荷・出荷はここにつながります'**
  String get featProductsDesc;

  /// Home menu: unlinked_jan_codes / product_id_coverage (0058) — the registration worklist.
  ///
  /// In ja, this message translates to:
  /// **'未紐付けJANコード'**
  String get featUnlinkedJan;

  /// Home menu description for the unlinked JAN worklist.
  ///
  /// In ja, this message translates to:
  /// **'商品が登録されていないJANコードの一覧'**
  String get featUnlinkedJanDesc;

  /// Unlinked JAN screen title.
  ///
  /// In ja, this message translates to:
  /// **'未紐付けJANコード'**
  String get unlinkedJanTitle;

  /// Unlinked JAN screen: the coverage summary line.
  ///
  /// In ja, this message translates to:
  /// **'{linked} / {rows} 件が紐付け済み'**
  String unlinkedJanCoverage(int linked, int rows);

  /// Unlinked JAN screen: product_id_coverage.ready_to_switch is true.
  ///
  /// In ja, this message translates to:
  /// **'すべて商品に紐付いています'**
  String get unlinkedJanReady;

  /// Unlinked JAN screen: empty state (the healthy state).
  ///
  /// In ja, this message translates to:
  /// **'未紐付けのJANコードはありません'**
  String get unlinkedJanEmpty;

  /// Unlinked JAN screen: empty state body.
  ///
  /// In ja, this message translates to:
  /// **'在庫・入荷・出荷などの記録は、すべて商品ライブラリーに紐付いています。'**
  String get unlinkedJanEmptyBody;

  /// Unlinked JAN screen: total row count for one JAN code.
  ///
  /// In ja, this message translates to:
  /// **'{qty} 件'**
  String unlinkedJanRows(int qty);

  /// Unlinked JAN screen: no product_name was ever recorded alongside this code.
  ///
  /// In ja, this message translates to:
  /// **'名称不明'**
  String get unlinkedJanSeenAsUnknown;

  /// No description provided for @featPurchaseOrders.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get featPurchaseOrders;

  /// No description provided for @featPurchaseOrdersDesc.
  ///
  /// In ja, this message translates to:
  /// **'注文ごとに、ファイルのアップロードから送金完了の記録までの進み具合と支払い。発注書の作成・承認・管理もここで'**
  String get featPurchaseOrdersDesc;

  /// No description provided for @featSalesOrders.
  ///
  /// In ja, this message translates to:
  /// **'受注'**
  String get featSalesOrders;

  /// No description provided for @featSalesOrdersDesc.
  ///
  /// In ja, this message translates to:
  /// **'顧客からの受注を作成・承認・管理'**
  String get featSalesOrdersDesc;

  /// No description provided for @featPartners.
  ///
  /// In ja, this message translates to:
  /// **'取引先'**
  String get featPartners;

  /// No description provided for @featPartnersDesc.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・顧客の連絡先や取引条件を管理'**
  String get featPartnersDesc;

  /// No description provided for @featWorkOrders.
  ///
  /// In ja, this message translates to:
  /// **'流通加工（セット組み）'**
  String get featWorkOrders;

  /// No description provided for @featWorkOrdersDesc.
  ///
  /// In ja, this message translates to:
  /// **'バラの商品（部材）を使ってセット品・詰め合わせを作る作業。部材の在庫が減り、セット品の在庫が増える'**
  String get featWorkOrdersDesc;

  /// No description provided for @featReports.
  ///
  /// In ja, this message translates to:
  /// **'レポート'**
  String get featReports;

  /// No description provided for @featReportsDesc.
  ///
  /// In ja, this message translates to:
  /// **'入出庫履歴と入出荷実績を、A4のExcel・PDFで出す'**
  String get featReportsDesc;

  /// No description provided for @reportTitle.
  ///
  /// In ja, this message translates to:
  /// **'レポート作成'**
  String get reportTitle;

  /// No description provided for @reportSource.
  ///
  /// In ja, this message translates to:
  /// **'データソース'**
  String get reportSource;

  /// No description provided for @reportSourceStockMovements.
  ///
  /// In ja, this message translates to:
  /// **'入出庫履歴'**
  String get reportSourceStockMovements;

  /// No description provided for @reportSourceInspections.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get reportSourceInspections;

  /// No description provided for @reportSourceTransfers.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動'**
  String get reportSourceTransfers;

  /// No description provided for @reportSourceShipments.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get reportSourceShipments;

  /// No description provided for @reportSourcePurchaseOrders.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get reportSourcePurchaseOrders;

  /// No description provided for @reportSourceSalesOrders.
  ///
  /// In ja, this message translates to:
  /// **'受注'**
  String get reportSourceSalesOrders;

  /// No description provided for @reportSourceWorkOrders.
  ///
  /// In ja, this message translates to:
  /// **'流通加工'**
  String get reportSourceWorkOrders;

  /// No description provided for @reportSourceAuditLog.
  ///
  /// In ja, this message translates to:
  /// **'監査ログ'**
  String get reportSourceAuditLog;

  /// No description provided for @reportSourceProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー'**
  String get reportSourceProducts;

  /// No description provided for @reportWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫'**
  String get reportWarehouse;

  /// No description provided for @reportAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'すべての倉庫'**
  String get reportAllWarehouses;

  /// No description provided for @reportCountry.
  ///
  /// In ja, this message translates to:
  /// **'国'**
  String get reportCountry;

  /// No description provided for @reportAllCountries.
  ///
  /// In ja, this message translates to:
  /// **'すべての国（行ごとに国を表示）'**
  String get reportAllCountries;

  /// No description provided for @reportFilterStatus.
  ///
  /// In ja, this message translates to:
  /// **'ステータス（任意）'**
  String get reportFilterStatus;

  /// No description provided for @reportFilterJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード（任意）'**
  String get reportFilterJan;

  /// No description provided for @reportFilterCategory.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリ（任意）'**
  String get reportFilterCategory;

  /// No description provided for @reportDateFrom.
  ///
  /// In ja, this message translates to:
  /// **'開始日'**
  String get reportDateFrom;

  /// No description provided for @reportDateTo.
  ///
  /// In ja, this message translates to:
  /// **'終了日'**
  String get reportDateTo;

  /// No description provided for @reportRun.
  ///
  /// In ja, this message translates to:
  /// **'実行'**
  String get reportRun;

  /// No description provided for @reportSave.
  ///
  /// In ja, this message translates to:
  /// **'条件を保存'**
  String get reportSave;

  /// No description provided for @reportSaveTitle.
  ///
  /// In ja, this message translates to:
  /// **'条件に名前を付けて保存'**
  String get reportSaveTitle;

  /// No description provided for @reportName.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get reportName;

  /// No description provided for @reportSaved.
  ///
  /// In ja, this message translates to:
  /// **'条件を保存しました'**
  String get reportSaved;

  /// No description provided for @reportEmpty.
  ///
  /// In ja, this message translates to:
  /// **'該当するデータがありません'**
  String get reportEmpty;

  /// No description provided for @reportRowCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 件'**
  String reportRowCount(int count);

  /// No description provided for @reportSavedTitle.
  ///
  /// In ja, this message translates to:
  /// **'保存した条件'**
  String get reportSavedTitle;

  /// No description provided for @reportSavedEmpty.
  ///
  /// In ja, this message translates to:
  /// **'保存した条件はまだありません。よく使う組み合わせを保存すると、次から一覧で選ぶだけで作れます'**
  String get reportSavedEmpty;

  /// No description provided for @woTitle.
  ///
  /// In ja, this message translates to:
  /// **'流通加工（セット組み）'**
  String get woTitle;

  /// No description provided for @woNew.
  ///
  /// In ja, this message translates to:
  /// **'セット組みを登録'**
  String get woNew;

  /// No description provided for @woEmpty.
  ///
  /// In ja, this message translates to:
  /// **'流通加工の作業はまだありません'**
  String get woEmpty;

  /// No description provided for @woEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'セット組みをするときに、右下のボタンから登録できます。'**
  String get woEmptyBody;

  /// No description provided for @woNeedsWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫がありません'**
  String get woNeedsWarehouse;

  /// No description provided for @woWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'作業倉庫'**
  String get woWarehouse;

  /// No description provided for @woOutputTitle.
  ///
  /// In ja, this message translates to:
  /// **'完成品'**
  String get woOutputTitle;

  /// No description provided for @woOutputQuantity.
  ///
  /// In ja, this message translates to:
  /// **'完成数量'**
  String get woOutputQuantity;

  /// No description provided for @woOutputRequired.
  ///
  /// In ja, this message translates to:
  /// **'完成品のJANコードと数量を入力してください'**
  String get woOutputRequired;

  /// No description provided for @woComponentsTitle.
  ///
  /// In ja, this message translates to:
  /// **'部材'**
  String get woComponentsTitle;

  /// No description provided for @woAddComponent.
  ///
  /// In ja, this message translates to:
  /// **'部材を追加'**
  String get woAddComponent;

  /// No description provided for @woComponentRequired.
  ///
  /// In ja, this message translates to:
  /// **'部材を1件以上追加してください'**
  String get woComponentRequired;

  /// No description provided for @woComponentQuantity.
  ///
  /// In ja, this message translates to:
  /// **'必要数量'**
  String get woComponentQuantity;

  /// No description provided for @woComponentCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 部材'**
  String woComponentCount(int count);

  /// No description provided for @woNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get woNote;

  /// No description provided for @woCreate.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get woCreate;

  /// No description provided for @woLineJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get woLineJan;

  /// No description provided for @woLineProductName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get woLineProductName;

  /// No description provided for @woStart.
  ///
  /// In ja, this message translates to:
  /// **'作業開始'**
  String get woStart;

  /// No description provided for @woStarted.
  ///
  /// In ja, this message translates to:
  /// **'作業を開始しました'**
  String get woStarted;

  /// No description provided for @woComplete.
  ///
  /// In ja, this message translates to:
  /// **'完了にする'**
  String get woComplete;

  /// No description provided for @woCompleteQ.
  ///
  /// In ja, this message translates to:
  /// **'このセット組みを完了にしますか？部材の在庫が減り、セット品の在庫が増えます。'**
  String get woCompleteQ;

  /// No description provided for @woCompleted.
  ///
  /// In ja, this message translates to:
  /// **'セット組みを完了しました（在庫を変更しました）'**
  String get woCompleted;

  /// No description provided for @woCancelAction.
  ///
  /// In ja, this message translates to:
  /// **'セット組みを取消'**
  String get woCancelAction;

  /// No description provided for @woCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'このセット組みを取り消しますか？（在庫は変わりません）'**
  String get woCancelBody;

  /// No description provided for @woCancelled.
  ///
  /// In ja, this message translates to:
  /// **'セット組みを取り消しました'**
  String get woCancelled;

  /// No description provided for @woStatusDraft.
  ///
  /// In ja, this message translates to:
  /// **'下書き'**
  String get woStatusDraft;

  /// No description provided for @woStatusInProgress.
  ///
  /// In ja, this message translates to:
  /// **'作業中'**
  String get woStatusInProgress;

  /// No description provided for @woStatusCompleted.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get woStatusCompleted;

  /// No description provided for @woStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get woStatusCancelled;

  /// No description provided for @partnersTitle.
  ///
  /// In ja, this message translates to:
  /// **'取引先'**
  String get partnersTitle;

  /// No description provided for @partnersSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'取引先名またはコードで検索'**
  String get partnersSearchHint;

  /// No description provided for @partnersEmpty.
  ///
  /// In ja, this message translates to:
  /// **'取引先がまだありません'**
  String get partnersEmpty;

  /// No description provided for @partnersEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'右下の＋から取引先を登録できます。'**
  String get partnersEmptyBody;

  /// No description provided for @partnerKindAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get partnerKindAll;

  /// No description provided for @partnerKindSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get partnerKindSupplier;

  /// No description provided for @partnerKindCustomer.
  ///
  /// In ja, this message translates to:
  /// **'顧客'**
  String get partnerKindCustomer;

  /// No description provided for @partnerKindBoth.
  ///
  /// In ja, this message translates to:
  /// **'仕入先/顧客'**
  String get partnerKindBoth;

  /// No description provided for @partnerNewTitle.
  ///
  /// In ja, this message translates to:
  /// **'取引先を登録'**
  String get partnerNewTitle;

  /// No description provided for @partnerEditTitle.
  ///
  /// In ja, this message translates to:
  /// **'取引先を編集'**
  String get partnerEditTitle;

  /// No description provided for @partnerName.
  ///
  /// In ja, this message translates to:
  /// **'取引先名'**
  String get partnerName;

  /// No description provided for @partnerCode.
  ///
  /// In ja, this message translates to:
  /// **'コード'**
  String get partnerCode;

  /// No description provided for @partnerContactName.
  ///
  /// In ja, this message translates to:
  /// **'担当者名'**
  String get partnerContactName;

  /// No description provided for @partnerPhone.
  ///
  /// In ja, this message translates to:
  /// **'電話番号'**
  String get partnerPhone;

  /// No description provided for @partnerEmail.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレス'**
  String get partnerEmail;

  /// No description provided for @partnerAddress.
  ///
  /// In ja, this message translates to:
  /// **'住所'**
  String get partnerAddress;

  /// No description provided for @partnerPaymentTerms.
  ///
  /// In ja, this message translates to:
  /// **'取引条件'**
  String get partnerPaymentTerms;

  /// No description provided for @partnerNotes.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get partnerNotes;

  /// No description provided for @partnerSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get partnerSave;

  /// No description provided for @partnerValidationRequired.
  ///
  /// In ja, this message translates to:
  /// **'取引先名を入力してください'**
  String get partnerValidationRequired;

  /// No description provided for @soTitle.
  ///
  /// In ja, this message translates to:
  /// **'受注'**
  String get soTitle;

  /// No description provided for @soNew.
  ///
  /// In ja, this message translates to:
  /// **'受注を作成'**
  String get soNew;

  /// No description provided for @soEmpty.
  ///
  /// In ja, this message translates to:
  /// **'受注がまだありません'**
  String get soEmpty;

  /// No description provided for @soEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'右下のボタンから受注を作成できます。'**
  String get soEmptyBody;

  /// No description provided for @soNeedsWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫がありません'**
  String get soNeedsWarehouse;

  /// No description provided for @soCustomerName.
  ///
  /// In ja, this message translates to:
  /// **'顧客名'**
  String get soCustomerName;

  /// No description provided for @soWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'出庫倉庫'**
  String get soWarehouse;

  /// No description provided for @soRequestedShipDate.
  ///
  /// In ja, this message translates to:
  /// **'出荷希望日'**
  String get soRequestedShipDate;

  /// No description provided for @soLinesTitle.
  ///
  /// In ja, this message translates to:
  /// **'明細'**
  String get soLinesTitle;

  /// No description provided for @soAddLine.
  ///
  /// In ja, this message translates to:
  /// **'明細を追加'**
  String get soAddLine;

  /// No description provided for @soNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get soNote;

  /// No description provided for @soCustomerRequired.
  ///
  /// In ja, this message translates to:
  /// **'顧客名を入力してください'**
  String get soCustomerRequired;

  /// No description provided for @soLineRequired.
  ///
  /// In ja, this message translates to:
  /// **'明細を1件以上追加してください'**
  String get soLineRequired;

  /// No description provided for @soCreate.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get soCreate;

  /// No description provided for @soLineJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get soLineJan;

  /// No description provided for @soLineProductName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get soLineProductName;

  /// No description provided for @soLineQuantity.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get soLineQuantity;

  /// No description provided for @soLineUnitPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get soLineUnitPrice;

  /// No description provided for @soTotalAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額'**
  String get soTotalAmount;

  /// No description provided for @soSubmit.
  ///
  /// In ja, this message translates to:
  /// **'提出'**
  String get soSubmit;

  /// No description provided for @soSubmitted.
  ///
  /// In ja, this message translates to:
  /// **'受注を提出しました'**
  String get soSubmitted;

  /// No description provided for @soApprove.
  ///
  /// In ja, this message translates to:
  /// **'承認'**
  String get soApprove;

  /// No description provided for @soApproveQ.
  ///
  /// In ja, this message translates to:
  /// **'この受注を承認しますか？'**
  String get soApproveQ;

  /// No description provided for @soApproved.
  ///
  /// In ja, this message translates to:
  /// **'受注を承認しました'**
  String get soApproved;

  /// No description provided for @soReject.
  ///
  /// In ja, this message translates to:
  /// **'却下'**
  String get soReject;

  /// No description provided for @soRejectQ.
  ///
  /// In ja, this message translates to:
  /// **'この受注を却下しますか？'**
  String get soRejectQ;

  /// No description provided for @soRejected.
  ///
  /// In ja, this message translates to:
  /// **'受注を却下しました'**
  String get soRejected;

  /// No description provided for @soCancelAction.
  ///
  /// In ja, this message translates to:
  /// **'受注を取消'**
  String get soCancelAction;

  /// No description provided for @soCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'この受注を取り消しますか？'**
  String get soCancelBody;

  /// No description provided for @soCancelled.
  ///
  /// In ja, this message translates to:
  /// **'受注を取り消しました'**
  String get soCancelled;

  /// No description provided for @soComplete.
  ///
  /// In ja, this message translates to:
  /// **'完了にする'**
  String get soComplete;

  /// No description provided for @soCompleteQ.
  ///
  /// In ja, this message translates to:
  /// **'この受注を完了にしますか？在庫は移動しません。'**
  String get soCompleteQ;

  /// No description provided for @soCompleted.
  ///
  /// In ja, this message translates to:
  /// **'受注を完了にしました'**
  String get soCompleted;

  /// No description provided for @soStatusDraft.
  ///
  /// In ja, this message translates to:
  /// **'下書き'**
  String get soStatusDraft;

  /// No description provided for @soStatusSubmitted.
  ///
  /// In ja, this message translates to:
  /// **'提出済み'**
  String get soStatusSubmitted;

  /// No description provided for @soStatusApproved.
  ///
  /// In ja, this message translates to:
  /// **'承認済み'**
  String get soStatusApproved;

  /// No description provided for @soStatusRejected.
  ///
  /// In ja, this message translates to:
  /// **'却下'**
  String get soStatusRejected;

  /// No description provided for @soStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get soStatusCancelled;

  /// No description provided for @soStatusCompleted.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get soStatusCompleted;

  /// No description provided for @poTitle.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get poTitle;

  /// No description provided for @poNew.
  ///
  /// In ja, this message translates to:
  /// **'発注を作成'**
  String get poNew;

  /// No description provided for @poEmpty.
  ///
  /// In ja, this message translates to:
  /// **'発注がまだありません'**
  String get poEmpty;

  /// No description provided for @poEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'右下のボタンから発注を作成できます。'**
  String get poEmptyBody;

  /// No description provided for @poNeedsWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫がありません'**
  String get poNeedsWarehouse;

  /// No description provided for @poSupplierName.
  ///
  /// In ja, this message translates to:
  /// **'仕入先名'**
  String get poSupplierName;

  /// No description provided for @poWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'入庫倉庫'**
  String get poWarehouse;

  /// No description provided for @poExpectedDate.
  ///
  /// In ja, this message translates to:
  /// **'納期予定'**
  String get poExpectedDate;

  /// No description provided for @poLinesTitle.
  ///
  /// In ja, this message translates to:
  /// **'明細'**
  String get poLinesTitle;

  /// No description provided for @poAddLine.
  ///
  /// In ja, this message translates to:
  /// **'明細を追加'**
  String get poAddLine;

  /// No description provided for @poNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get poNote;

  /// No description provided for @poSupplierRequired.
  ///
  /// In ja, this message translates to:
  /// **'仕入先名を入力してください'**
  String get poSupplierRequired;

  /// No description provided for @poLineRequired.
  ///
  /// In ja, this message translates to:
  /// **'明細を1件以上追加してください'**
  String get poLineRequired;

  /// No description provided for @poCreate.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get poCreate;

  /// No description provided for @poLineJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get poLineJan;

  /// No description provided for @poLineProductName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get poLineProductName;

  /// No description provided for @poLineQuantity.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get poLineQuantity;

  /// No description provided for @poLineUnitPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get poLineUnitPrice;

  /// No description provided for @poTotalAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額'**
  String get poTotalAmount;

  /// No description provided for @poSubmit.
  ///
  /// In ja, this message translates to:
  /// **'提出'**
  String get poSubmit;

  /// No description provided for @poSubmitted.
  ///
  /// In ja, this message translates to:
  /// **'発注を提出しました'**
  String get poSubmitted;

  /// No description provided for @poApprove.
  ///
  /// In ja, this message translates to:
  /// **'承認'**
  String get poApprove;

  /// No description provided for @poApproveQ.
  ///
  /// In ja, this message translates to:
  /// **'この発注を承認しますか？'**
  String get poApproveQ;

  /// No description provided for @poApproved.
  ///
  /// In ja, this message translates to:
  /// **'発注を承認しました'**
  String get poApproved;

  /// No description provided for @poReject.
  ///
  /// In ja, this message translates to:
  /// **'却下'**
  String get poReject;

  /// No description provided for @poRejectQ.
  ///
  /// In ja, this message translates to:
  /// **'この発注を却下しますか？'**
  String get poRejectQ;

  /// No description provided for @poRejected.
  ///
  /// In ja, this message translates to:
  /// **'発注を却下しました'**
  String get poRejected;

  /// No description provided for @poCancelAction.
  ///
  /// In ja, this message translates to:
  /// **'発注を取消'**
  String get poCancelAction;

  /// No description provided for @poCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'この発注を取り消しますか？'**
  String get poCancelBody;

  /// No description provided for @poCancelled.
  ///
  /// In ja, this message translates to:
  /// **'発注を取り消しました'**
  String get poCancelled;

  /// No description provided for @poComplete.
  ///
  /// In ja, this message translates to:
  /// **'完了にする'**
  String get poComplete;

  /// No description provided for @poCompleteQ.
  ///
  /// In ja, this message translates to:
  /// **'この発注を完了にしますか？在庫は移動しません。'**
  String get poCompleteQ;

  /// No description provided for @poCompleted.
  ///
  /// In ja, this message translates to:
  /// **'発注を完了にしました'**
  String get poCompleted;

  /// No description provided for @poCreateDeliveryPlan.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定を作成'**
  String get poCreateDeliveryPlan;

  /// No description provided for @poCreateDeliveryPlanQ.
  ///
  /// In ja, this message translates to:
  /// **'この発注から入荷予定を作成しますか？'**
  String get poCreateDeliveryPlanQ;

  /// Success message after creating a delivery plan from a purchase order.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定を作成しました（明細 {lines} 件）'**
  String poDeliveryPlanCreated(int lines);

  /// No description provided for @poOpenDeliveryPlan.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定を開く'**
  String get poOpenDeliveryPlan;

  /// No description provided for @poStatusDraft.
  ///
  /// In ja, this message translates to:
  /// **'下書き'**
  String get poStatusDraft;

  /// No description provided for @poStatusSubmitted.
  ///
  /// In ja, this message translates to:
  /// **'提出済み'**
  String get poStatusSubmitted;

  /// No description provided for @poStatusApproved.
  ///
  /// In ja, this message translates to:
  /// **'承認済み'**
  String get poStatusApproved;

  /// No description provided for @poStatusRejected.
  ///
  /// In ja, this message translates to:
  /// **'却下'**
  String get poStatusRejected;

  /// No description provided for @poStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get poStatusCancelled;

  /// No description provided for @poStatusCompleted.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get poStatusCompleted;

  /// No description provided for @productsTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー'**
  String get productsTitle;

  /// No description provided for @productsShowInactive.
  ///
  /// In ja, this message translates to:
  /// **'休眠・提供終了も表示'**
  String get productsShowInactive;

  /// No description provided for @productsSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'商品名またはJANコードで検索'**
  String get productsSearchHint;

  /// No description provided for @productsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'商品がまだありません'**
  String get productsEmpty;

  /// No description provided for @productsEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'「ファイルから登録」（自社のExcelなど）、「価格台帳から取り込む」、または右下の＋から1件ずつ登録できます。'**
  String get productsEmptyBody;

  /// No description provided for @productActive.
  ///
  /// In ja, this message translates to:
  /// **'有効'**
  String get productActive;

  /// No description provided for @productInactive.
  ///
  /// In ja, this message translates to:
  /// **'無効'**
  String get productInactive;

  /// No description provided for @productDeactivateQ.
  ///
  /// In ja, this message translates to:
  /// **'この商品を休眠にしますか？'**
  String get productDeactivateQ;

  /// No description provided for @productDeactivateBody.
  ///
  /// In ja, this message translates to:
  /// **'休眠にすると、入荷・出荷などの操作でこの商品を選べなくなります。いつでも取扱中に戻せます。'**
  String get productDeactivateBody;

  /// No description provided for @productDeactivateAction.
  ///
  /// In ja, this message translates to:
  /// **'休眠にする'**
  String get productDeactivateAction;

  /// No description provided for @productNewTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品を登録'**
  String get productNewTitle;

  /// No description provided for @productEditTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品を編集'**
  String get productEditTitle;

  /// No description provided for @productJanCode.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get productJanCode;

  /// No description provided for @productName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get productName;

  /// No description provided for @productCategory.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリ'**
  String get productCategory;

  /// No description provided for @productPrice.
  ///
  /// In ja, this message translates to:
  /// **'価格'**
  String get productPrice;

  /// No description provided for @productSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get productSave;

  /// No description provided for @productValidationRequired.
  ///
  /// In ja, this message translates to:
  /// **'JANコードと商品名を入力してください'**
  String get productValidationRequired;

  /// No description provided for @dashTodayTasks.
  ///
  /// In ja, this message translates to:
  /// **'今日の作業'**
  String get dashTodayTasks;

  /// No description provided for @taskPackingWait.
  ///
  /// In ja, this message translates to:
  /// **'梱包待ち'**
  String get taskPackingWait;

  /// No description provided for @taskShippingWait.
  ///
  /// In ja, this message translates to:
  /// **'出荷待ち'**
  String get taskShippingWait;

  /// No description provided for @searchTitle.
  ///
  /// In ja, this message translates to:
  /// **'検索'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In ja, this message translates to:
  /// **'JAN・伝票番号・取引先名で検索'**
  String get searchHint;

  /// No description provided for @searchNoQuery.
  ///
  /// In ja, this message translates to:
  /// **'入荷・出荷・移動の番号や商品名で横断検索できます。'**
  String get searchNoQuery;

  /// No description provided for @searchEmpty.
  ///
  /// In ja, this message translates to:
  /// **'一致する結果がありません'**
  String get searchEmpty;

  /// No description provided for @searchEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'別のキーワードでお試しください。'**
  String get searchEmptyBody;

  /// No description provided for @searchKindStock.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get searchKindStock;

  /// No description provided for @searchKindDelivery.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定'**
  String get searchKindDelivery;

  /// No description provided for @searchKindShipment.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get searchKindShipment;

  /// No description provided for @searchKindPickList.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング'**
  String get searchKindPickList;

  /// No description provided for @searchKindTransfer.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動'**
  String get searchKindTransfer;

  /// No description provided for @userMgmtTitle.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー管理'**
  String get userMgmtTitle;

  /// No description provided for @userMgmtEmpty.
  ///
  /// In ja, this message translates to:
  /// **'ユーザーがまだいません'**
  String get userMgmtEmpty;

  /// No description provided for @userMgmtEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'メンバーが初めてサインインすると、ここに表示されます。'**
  String get userMgmtEmptyBody;

  /// No description provided for @userMgmtAddRole.
  ///
  /// In ja, this message translates to:
  /// **'ロールを追加'**
  String get userMgmtAddRole;

  /// No description provided for @userMgmtNoRoles.
  ///
  /// In ja, this message translates to:
  /// **'ロール未割り当て'**
  String get userMgmtNoRoles;

  /// No description provided for @userMgmtAllRolesHeld.
  ///
  /// In ja, this message translates to:
  /// **'このユーザーはすべてのロールを持っています。'**
  String get userMgmtAllRolesHeld;

  /// No description provided for @userMgmtRemoveRoleTitle.
  ///
  /// In ja, this message translates to:
  /// **'ロールを削除しますか？'**
  String get userMgmtRemoveRoleTitle;

  /// No description provided for @userMgmtRemoveRoleBody.
  ///
  /// In ja, this message translates to:
  /// **'{name} から {role} を削除しますか？'**
  String userMgmtRemoveRoleBody(String role, String name);

  /// No description provided for @userMgmtRemoveRoleAction.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get userMgmtRemoveRoleAction;

  /// No description provided for @userMgmtWarehousesLabel.
  ///
  /// In ja, this message translates to:
  /// **'倉庫アクセス'**
  String get userMgmtWarehousesLabel;

  /// No description provided for @userMgmtAddWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を追加'**
  String get userMgmtAddWarehouse;

  /// No description provided for @userMgmtNoWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'倉庫が割り当てられていません（システム管理者は全倉庫、それ以外はどの倉庫にもアクセスできません）'**
  String get userMgmtNoWarehouses;

  /// No description provided for @userMgmtAllWarehousesHeld.
  ///
  /// In ja, this message translates to:
  /// **'このユーザーはすべての倉庫にアクセスできます。'**
  String get userMgmtAllWarehousesHeld;

  /// No description provided for @userMgmtRemoveWarehouseTitle.
  ///
  /// In ja, this message translates to:
  /// **'倉庫アクセスを削除しますか？'**
  String get userMgmtRemoveWarehouseTitle;

  /// No description provided for @userMgmtRemoveWarehouseBody.
  ///
  /// In ja, this message translates to:
  /// **'{name} から {warehouse} を削除しますか？'**
  String userMgmtRemoveWarehouseBody(String warehouse, String name);

  /// No description provided for @userMgmtRemoveWarehouseAction.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get userMgmtRemoveWarehouseAction;

  /// No description provided for @connectorsTitle.
  ///
  /// In ja, this message translates to:
  /// **'コネクタ'**
  String get connectorsTitle;

  /// No description provided for @connectorsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'登録されたコネクタがありません'**
  String get connectorsEmpty;

  /// No description provided for @connectorsEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'登録された外部システムがここに表示されます。'**
  String get connectorsEmptyBody;

  /// No description provided for @connectorNoAdapterYet.
  ///
  /// In ja, this message translates to:
  /// **'まだ連携処理は実装されていません。この登録だけでは同期は行われません。'**
  String get connectorNoAdapterYet;

  /// No description provided for @connectorEnabled.
  ///
  /// In ja, this message translates to:
  /// **'有効'**
  String get connectorEnabled;

  /// No description provided for @connectorDisabled.
  ///
  /// In ja, this message translates to:
  /// **'無効'**
  String get connectorDisabled;

  /// No description provided for @connectorNeverRun.
  ///
  /// In ja, this message translates to:
  /// **'実行履歴なし'**
  String get connectorNeverRun;

  /// No description provided for @aiReviewTitle.
  ///
  /// In ja, this message translates to:
  /// **'AIレビュー'**
  String get aiReviewTitle;

  /// No description provided for @aiReviewEmpty.
  ///
  /// In ja, this message translates to:
  /// **'レビュー待ちはありません'**
  String get aiReviewEmpty;

  /// No description provided for @aiReviewEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'AIが抽出した結果は、承認または却下されるまでここに表示されます。'**
  String get aiReviewEmptyBody;

  /// No description provided for @aiReviewLinesCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 件の明細を抽出'**
  String aiReviewLinesCount(int count);

  /// No description provided for @aiReviewConfidence.
  ///
  /// In ja, this message translates to:
  /// **'信頼度 {percent}%'**
  String aiReviewConfidence(String percent);

  /// No description provided for @aiReviewConfirm.
  ///
  /// In ja, this message translates to:
  /// **'承認'**
  String get aiReviewConfirm;

  /// No description provided for @aiReviewReject.
  ///
  /// In ja, this message translates to:
  /// **'却下'**
  String get aiReviewReject;

  /// No description provided for @aiReviewRejectTitle.
  ///
  /// In ja, this message translates to:
  /// **'この結果を却下しますか？'**
  String get aiReviewRejectTitle;

  /// No description provided for @aiReviewRejectHint.
  ///
  /// In ja, this message translates to:
  /// **'理由（任意）'**
  String get aiReviewRejectHint;

  /// No description provided for @aiReviewConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'承認しました'**
  String get aiReviewConfirmed;

  /// No description provided for @aiReviewRejected.
  ///
  /// In ja, this message translates to:
  /// **'却下しました'**
  String get aiReviewRejected;

  /// No description provided for @featPutaway.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ'**
  String get featPutaway;

  /// No description provided for @featPutawayDesc.
  ///
  /// In ja, this message translates to:
  /// **'入荷済みの在庫をロケーションに割り当てる'**
  String get featPutawayDesc;

  /// No description provided for @nextStepPutaway.
  ///
  /// In ja, this message translates to:
  /// **'棚入れへ'**
  String get nextStepPutaway;

  /// No description provided for @nextStepPacking.
  ///
  /// In ja, this message translates to:
  /// **'梱包へ'**
  String get nextStepPacking;

  /// No description provided for @nextStepInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品へ'**
  String get nextStepInspection;

  /// No description provided for @putawayTitle.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ'**
  String get putawayTitle;

  /// No description provided for @putawayNeedsWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選択してください'**
  String get putawayNeedsWarehouse;

  /// No description provided for @putawayNeedsWarehouseBody.
  ///
  /// In ja, this message translates to:
  /// **'棚入れは1つの倉庫の中で行う作業です。上部の倉庫切替から対象倉庫を選んでください。'**
  String get putawayNeedsWarehouseBody;

  /// No description provided for @putawayLocationsOff.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫はロケーション管理なし'**
  String get putawayLocationsOff;

  /// No description provided for @putawayLocationsOffBody.
  ///
  /// In ja, this message translates to:
  /// **'ロケーション（棚）を使わない倉庫では棚入れ作業はありません。倉庫設定でロケーション管理を有効にすると、この一覧に作業が表示されます。'**
  String get putawayLocationsOffBody;

  /// No description provided for @putawayEmpty.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ待ちはありません'**
  String get putawayEmpty;

  /// No description provided for @putawayEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'入荷した在庫はすべてロケーションに割り当て済みです。'**
  String get putawayEmptyBody;

  /// No description provided for @putawayPendingCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 品目'**
  String putawayPendingCount(int count);

  /// No description provided for @putawayQueueHint.
  ///
  /// In ja, this message translates to:
  /// **'入荷済みでロケーション未割り当ての在庫です。タップして棚をスキャンしてください。'**
  String get putawayQueueHint;

  /// No description provided for @putawayPendingLabel.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ待ち'**
  String get putawayPendingLabel;

  /// No description provided for @putawayNoSuggestion.
  ///
  /// In ja, this message translates to:
  /// **'推奨ロケーションなし'**
  String get putawayNoSuggestion;

  /// No description provided for @putawaySuggested.
  ///
  /// In ja, this message translates to:
  /// **'推奨: {code}'**
  String putawaySuggested(String code);

  /// No description provided for @putawayScanLocation.
  ///
  /// In ja, this message translates to:
  /// **'ロケーションをスキャン'**
  String get putawayScanLocation;

  /// No description provided for @putawayScanLocationHint.
  ///
  /// In ja, this message translates to:
  /// **'棚のバーコードをスキャン'**
  String get putawayScanLocationHint;

  /// No description provided for @putawayBinNotFound.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫に「{code}」というロケーションはありません'**
  String putawayBinNotFound(String code);

  /// No description provided for @putawayBinInactive.
  ///
  /// In ja, this message translates to:
  /// **'{code} は使用停止中のロケーションです'**
  String putawayBinInactive(String code);

  /// No description provided for @putawayBinCurrent.
  ///
  /// In ja, this message translates to:
  /// **'現在の在庫'**
  String get putawayBinCurrent;

  /// No description provided for @putawayBinEmpty.
  ///
  /// In ja, this message translates to:
  /// **'空です'**
  String get putawayBinEmpty;

  /// No description provided for @putawayThisTime.
  ///
  /// In ja, this message translates to:
  /// **'今回入れる数量'**
  String get putawayThisTime;

  /// No description provided for @putawayOfPending.
  ///
  /// In ja, this message translates to:
  /// **'/ 残 {pending}'**
  String putawayOfPending(int pending);

  /// No description provided for @putawayQuantityRequired.
  ///
  /// In ja, this message translates to:
  /// **'数量を1以上で入力してください'**
  String get putawayQuantityRequired;

  /// No description provided for @putawayQuantityTooLarge.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ待ちは {max} までです'**
  String putawayQuantityTooLarge(int max);

  /// No description provided for @putawayConfirm.
  ///
  /// In ja, this message translates to:
  /// **'棚入れを確定'**
  String get putawayConfirm;

  /// No description provided for @putawayConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'{bin} に {quantity} 入れました（残 {pendingAfter}）'**
  String putawayConfirmed(int quantity, String bin, int pendingAfter);

  /// No description provided for @actionOk.
  ///
  /// In ja, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @scanWrongItem.
  ///
  /// In ja, this message translates to:
  /// **'別の商品です（対象: {expected}）'**
  String scanWrongItem(String expected);

  /// No description provided for @scanExpecting.
  ///
  /// In ja, this message translates to:
  /// **'対象: {expected} を枠内に合わせてください'**
  String scanExpecting(String expected);

  /// No description provided for @scanNothingYet.
  ///
  /// In ja, this message translates to:
  /// **'まだ読み取りがありません'**
  String get scanNothingYet;

  /// No description provided for @scanAcceptedCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 件読み取り'**
  String scanAcceptedCount(int count);

  /// No description provided for @scanResultOk.
  ///
  /// In ja, this message translates to:
  /// **'OK'**
  String get scanResultOk;

  /// No description provided for @scanResultDuplicate.
  ///
  /// In ja, this message translates to:
  /// **'重複（無視しました）'**
  String get scanResultDuplicate;

  /// No description provided for @scanResultNg.
  ///
  /// In ja, this message translates to:
  /// **'NG'**
  String get scanResultNg;

  /// No description provided for @scanManualEntry.
  ///
  /// In ja, this message translates to:
  /// **'手動入力'**
  String get scanManualEntry;

  /// No description provided for @scanManualEntryHint.
  ///
  /// In ja, this message translates to:
  /// **'JAN / バーコード'**
  String get scanManualEntryHint;

  /// No description provided for @scanDone.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get scanDone;

  /// No description provided for @pickScanToConfirm.
  ///
  /// In ja, this message translates to:
  /// **'数量を確定するには対象のJANをスキャンしてください'**
  String get pickScanToConfirm;

  /// No description provided for @pickScanned.
  ///
  /// In ja, this message translates to:
  /// **'スキャン確認済み'**
  String get pickScanned;

  /// No description provided for @pickScanAction.
  ///
  /// In ja, this message translates to:
  /// **'スキャン'**
  String get pickScanAction;

  /// No description provided for @taskInboundPlanned.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定'**
  String get taskInboundPlanned;

  /// No description provided for @actionEdit.
  ///
  /// In ja, this message translates to:
  /// **'編集'**
  String get actionEdit;

  /// No description provided for @autopackAction.
  ///
  /// In ja, this message translates to:
  /// **'箱数を自動計算'**
  String get autopackAction;

  /// No description provided for @autopackTotal.
  ///
  /// In ja, this message translates to:
  /// **'総数量 {total}'**
  String autopackTotal(int total);

  /// No description provided for @autopackPerCarton.
  ///
  /// In ja, this message translates to:
  /// **'1箱あたりの数量'**
  String get autopackPerCarton;

  /// No description provided for @autopackHint.
  ///
  /// In ja, this message translates to:
  /// **'1箱に入る数量を入力すると、必要な箱数を計算します。'**
  String get autopackHint;

  /// No description provided for @autopackBoxes.
  ///
  /// In ja, this message translates to:
  /// **'箱数 {boxes}'**
  String autopackBoxes(int boxes);

  /// No description provided for @autopackEven.
  ///
  /// In ja, this message translates to:
  /// **'全箱 {per} 個'**
  String autopackEven(int per);

  /// No description provided for @autopackSplit.
  ///
  /// In ja, this message translates to:
  /// **'{full} 箱 × {per} 個 ＋ 最終箱 {last} 個'**
  String autopackSplit(int full, int per, int last);

  /// No description provided for @autopackConfirm.
  ///
  /// In ja, this message translates to:
  /// **'この箱数で作成'**
  String get autopackConfirm;

  /// No description provided for @autopackDone.
  ///
  /// In ja, this message translates to:
  /// **'{boxes} 箱を作成しました（1箱 {per} 個）'**
  String autopackDone(int boxes, int per);

  /// No description provided for @printCartonLabels.
  ///
  /// In ja, this message translates to:
  /// **'箱ラベルを印刷（全箱）'**
  String get printCartonLabels;

  /// No description provided for @printThisLabel.
  ///
  /// In ja, this message translates to:
  /// **'箱ラベル'**
  String get printThisLabel;

  /// No description provided for @shipmentParcelsAction.
  ///
  /// In ja, this message translates to:
  /// **'出荷ロット履歴'**
  String get shipmentParcelsAction;

  /// No description provided for @shipmentParcelsTitle.
  ///
  /// In ja, this message translates to:
  /// **'出荷ロット履歴'**
  String get shipmentParcelsTitle;

  /// No description provided for @shipmentParcelsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ出荷されていません'**
  String get shipmentParcelsEmpty;

  /// No description provided for @shipmentParcelsEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'出荷を確定すると、実際に出たロット・シリアルがここに表示されます。'**
  String get shipmentParcelsEmptyBody;

  /// No description provided for @shipmentParcelReversalTag.
  ///
  /// In ja, this message translates to:
  /// **'取消分'**
  String get shipmentParcelReversalTag;

  /// No description provided for @shipLogisticsSection.
  ///
  /// In ja, this message translates to:
  /// **'配送情報'**
  String get shipLogisticsSection;

  /// No description provided for @shipLogisticsUnset.
  ///
  /// In ja, this message translates to:
  /// **'未入力'**
  String get shipLogisticsUnset;

  /// No description provided for @shipWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量'**
  String get shipWeight;

  /// No description provided for @shipWeightKg.
  ///
  /// In ja, this message translates to:
  /// **'{kg} kg'**
  String shipWeightKg(double kg);

  /// No description provided for @shipWeightInvalid.
  ///
  /// In ja, this message translates to:
  /// **'重量は0以上の数値で入力してください'**
  String get shipWeightInvalid;

  /// No description provided for @shipCarrier.
  ///
  /// In ja, this message translates to:
  /// **'配送会社'**
  String get shipCarrier;

  /// No description provided for @shipTracking.
  ///
  /// In ja, this message translates to:
  /// **'送り状番号'**
  String get shipTracking;

  /// No description provided for @auditEventAiAnalysisCompleted.
  ///
  /// In ja, this message translates to:
  /// **'AI解析完了'**
  String get auditEventAiAnalysisCompleted;

  /// No description provided for @auditEventAiConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'AI結果を承認'**
  String get auditEventAiConfirmed;

  /// No description provided for @auditEventAiRejected.
  ///
  /// In ja, this message translates to:
  /// **'AI結果を却下'**
  String get auditEventAiRejected;

  /// No description provided for @auditEventAttachmentUploaded.
  ///
  /// In ja, this message translates to:
  /// **'写真を添付'**
  String get auditEventAttachmentUploaded;

  /// No description provided for @auditEventCountCancelled.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を中止'**
  String get auditEventCountCancelled;

  /// No description provided for @auditEventCountCompleted.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を確定'**
  String get auditEventCountCompleted;

  /// No description provided for @auditEventCountStarted.
  ///
  /// In ja, this message translates to:
  /// **'棚卸を開始'**
  String get auditEventCountStarted;

  /// No description provided for @auditEventInspectionConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'検品確定'**
  String get auditEventInspectionConfirmed;

  /// No description provided for @auditEventInspectionStarted.
  ///
  /// In ja, this message translates to:
  /// **'検品開始'**
  String get auditEventInspectionStarted;

  /// No description provided for @auditEventInventoryAdjusted.
  ///
  /// In ja, this message translates to:
  /// **'在庫調整'**
  String get auditEventInventoryAdjusted;

  /// No description provided for @auditEventPartnerCreated.
  ///
  /// In ja, this message translates to:
  /// **'取引先を登録'**
  String get auditEventPartnerCreated;

  /// No description provided for @auditEventPartnerUpdated.
  ///
  /// In ja, this message translates to:
  /// **'取引先を更新'**
  String get auditEventPartnerUpdated;

  /// No description provided for @auditEventPickListCancelled.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング中止'**
  String get auditEventPickListCancelled;

  /// No description provided for @auditEventPickListCompleted.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング完了'**
  String get auditEventPickListCompleted;

  /// No description provided for @auditEventPickListStarted.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング開始'**
  String get auditEventPickListStarted;

  /// No description provided for @auditEventProductCreated.
  ///
  /// In ja, this message translates to:
  /// **'商品を登録'**
  String get auditEventProductCreated;

  /// No description provided for @auditEventProductUpdated.
  ///
  /// In ja, this message translates to:
  /// **'商品を更新'**
  String get auditEventProductUpdated;

  /// No description provided for @auditEventPurchaseOrderApproved.
  ///
  /// In ja, this message translates to:
  /// **'発注を承認'**
  String get auditEventPurchaseOrderApproved;

  /// No description provided for @auditEventPurchaseOrderCancelled.
  ///
  /// In ja, this message translates to:
  /// **'発注をキャンセル'**
  String get auditEventPurchaseOrderCancelled;

  /// No description provided for @auditEventPurchaseOrderCompleted.
  ///
  /// In ja, this message translates to:
  /// **'発注を完了'**
  String get auditEventPurchaseOrderCompleted;

  /// No description provided for @auditEventPurchaseOrderCreated.
  ///
  /// In ja, this message translates to:
  /// **'発注を作成'**
  String get auditEventPurchaseOrderCreated;

  /// No description provided for @auditEventPurchaseOrderRejected.
  ///
  /// In ja, this message translates to:
  /// **'発注を却下'**
  String get auditEventPurchaseOrderRejected;

  /// No description provided for @auditEventPurchaseOrderSubmitted.
  ///
  /// In ja, this message translates to:
  /// **'発注を申請'**
  String get auditEventPurchaseOrderSubmitted;

  /// No description provided for @auditEventPutawayConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ確定'**
  String get auditEventPutawayConfirmed;

  /// No description provided for @auditEventReceivingCancelled.
  ///
  /// In ja, this message translates to:
  /// **'入荷取消'**
  String get auditEventReceivingCancelled;

  /// No description provided for @auditEventReceivingConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'入荷確定'**
  String get auditEventReceivingConfirmed;

  /// No description provided for @auditEventReportDeleted.
  ///
  /// In ja, this message translates to:
  /// **'レポートを削除'**
  String get auditEventReportDeleted;

  /// No description provided for @auditEventReportSaved.
  ///
  /// In ja, this message translates to:
  /// **'レポートを保存'**
  String get auditEventReportSaved;

  /// No description provided for @auditEventSalesOrderApproved.
  ///
  /// In ja, this message translates to:
  /// **'受注を承認'**
  String get auditEventSalesOrderApproved;

  /// No description provided for @auditEventSalesOrderCancelled.
  ///
  /// In ja, this message translates to:
  /// **'受注をキャンセル'**
  String get auditEventSalesOrderCancelled;

  /// No description provided for @auditEventSalesOrderCompleted.
  ///
  /// In ja, this message translates to:
  /// **'受注を完了'**
  String get auditEventSalesOrderCompleted;

  /// No description provided for @auditEventSalesOrderCreated.
  ///
  /// In ja, this message translates to:
  /// **'受注を作成'**
  String get auditEventSalesOrderCreated;

  /// No description provided for @auditEventSalesOrderRejected.
  ///
  /// In ja, this message translates to:
  /// **'受注を却下'**
  String get auditEventSalesOrderRejected;

  /// No description provided for @auditEventSalesOrderSubmitted.
  ///
  /// In ja, this message translates to:
  /// **'受注を申請'**
  String get auditEventSalesOrderSubmitted;

  /// No description provided for @auditEventShipmentAutopacked.
  ///
  /// In ja, this message translates to:
  /// **'箱を自動作成'**
  String get auditEventShipmentAutopacked;

  /// No description provided for @auditEventShipmentCancelled.
  ///
  /// In ja, this message translates to:
  /// **'出荷を取消'**
  String get auditEventShipmentCancelled;

  /// No description provided for @auditEventShipmentCompleted.
  ///
  /// In ja, this message translates to:
  /// **'出荷確定'**
  String get auditEventShipmentCompleted;

  /// No description provided for @auditEventShipmentLogisticsSet.
  ///
  /// In ja, this message translates to:
  /// **'配送情報を設定'**
  String get auditEventShipmentLogisticsSet;

  /// No description provided for @auditEventTransferApproved.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動を承認'**
  String get auditEventTransferApproved;

  /// No description provided for @auditEventTransferCancelled.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動を中止'**
  String get auditEventTransferCancelled;

  /// No description provided for @auditEventTransferCreated.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動を作成'**
  String get auditEventTransferCreated;

  /// No description provided for @auditEventTransferPickingStarted.
  ///
  /// In ja, this message translates to:
  /// **'移動ピッキング開始'**
  String get auditEventTransferPickingStarted;

  /// No description provided for @auditEventTransferReceived.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動を受領'**
  String get auditEventTransferReceived;

  /// No description provided for @auditEventTransferReceivingStarted.
  ///
  /// In ja, this message translates to:
  /// **'移動受入開始'**
  String get auditEventTransferReceivingStarted;

  /// No description provided for @auditEventTransferRejected.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動を却下'**
  String get auditEventTransferRejected;

  /// No description provided for @auditEventTransferShipped.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動を出庫'**
  String get auditEventTransferShipped;

  /// No description provided for @auditEventTransferSubmitted.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動を申請'**
  String get auditEventTransferSubmitted;

  /// No description provided for @auditEventUserRoleAssigned.
  ///
  /// In ja, this message translates to:
  /// **'ロールを付与'**
  String get auditEventUserRoleAssigned;

  /// No description provided for @auditEventUserRoleRevoked.
  ///
  /// In ja, this message translates to:
  /// **'ロールを削除'**
  String get auditEventUserRoleRevoked;

  /// No description provided for @auditEventUserWarehouseAssigned.
  ///
  /// In ja, this message translates to:
  /// **'倉庫アクセスを付与'**
  String get auditEventUserWarehouseAssigned;

  /// No description provided for @auditEventUserWarehouseRevoked.
  ///
  /// In ja, this message translates to:
  /// **'倉庫アクセスを削除'**
  String get auditEventUserWarehouseRevoked;

  /// No description provided for @auditEventWorkOrderCancelled.
  ///
  /// In ja, this message translates to:
  /// **'流通加工を中止'**
  String get auditEventWorkOrderCancelled;

  /// No description provided for @auditEventWorkOrderCompleted.
  ///
  /// In ja, this message translates to:
  /// **'作業指示を完了'**
  String get auditEventWorkOrderCompleted;

  /// No description provided for @auditEventWorkOrderCreated.
  ///
  /// In ja, this message translates to:
  /// **'作業指示を作成'**
  String get auditEventWorkOrderCreated;

  /// No description provided for @auditEventWorkOrderStarted.
  ///
  /// In ja, this message translates to:
  /// **'作業指示を開始'**
  String get auditEventWorkOrderStarted;

  /// No description provided for @dashNotificationsTitle.
  ///
  /// In ja, this message translates to:
  /// **'通知'**
  String get dashNotificationsTitle;

  /// No description provided for @dashNotificationsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'対応が必要な通知はありません'**
  String get dashNotificationsEmpty;

  /// No description provided for @notifCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 件'**
  String notifCount(int count);

  /// No description provided for @notifFailedInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品NG'**
  String get notifFailedInspection;

  /// No description provided for @notifOutstandingPlans.
  ///
  /// In ja, this message translates to:
  /// **'入荷待ち'**
  String get notifOutstandingPlans;

  /// No description provided for @notifPutawayPending.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ待ち'**
  String get notifPutawayPending;

  /// No description provided for @notifOpenPicking.
  ///
  /// In ja, this message translates to:
  /// **'ピック待ち'**
  String get notifOpenPicking;

  /// Tooltip on the sidebar collapse/expand toggle (wide layout only).
  ///
  /// In ja, this message translates to:
  /// **'メニューを折りたたむ'**
  String get sidebarCollapse;

  /// Tooltip on the sidebar collapse/expand toggle (wide layout only).
  ///
  /// In ja, this message translates to:
  /// **'メニューを展開'**
  String get sidebarExpand;

  /// Sidebar menu filter field: hint text, and the empty-result message.
  ///
  /// In ja, this message translates to:
  /// **'メニューを絞り込む'**
  String get menuFilter;

  /// Sidebar menu filter field: hint text, and the empty-result message.
  ///
  /// In ja, this message translates to:
  /// **'該当する項目がありません'**
  String get menuFilterNoMatch;

  /// Shown in a tab whose location this build does not serve.
  ///
  /// In ja, this message translates to:
  /// **'この画面は見つかりませんでした。メニューから選び直してください。'**
  String get unknownLocation;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get close;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'キーボードショートカット'**
  String get shortcutsTitle;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'キーボードショートカットを表示'**
  String get shortcutsHelp;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'スキャン欄にカーソルを移動'**
  String get shortcutFocusScan;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'メニューの折りたたみを切り替え'**
  String get shortcutToggleSidebar;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'横断検索を開く'**
  String get shortcutGlobalSearch;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'N番目のタブに切り替え'**
  String get shortcutSwitchTab;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'この一覧を表示'**
  String get shortcutShowHelp;

  /// Product master: internal code, separate from the JAN barcode (0057).
  ///
  /// In ja, this message translates to:
  /// **'品番（SKU）'**
  String get productSku;

  /// Product master: SKU field helper text.
  ///
  /// In ja, this message translates to:
  /// **'社内品番（任意）'**
  String get productSkuHint;

  /// Product master: what must be recorded about this product (0057/0060).
  ///
  /// In ja, this message translates to:
  /// **'追跡区分'**
  String get productTracking;

  /// Tracking mode UNTRACKED.
  ///
  /// In ja, this message translates to:
  /// **'追跡なし'**
  String get trackUntracked;

  /// Tracking mode LOT.
  ///
  /// In ja, this message translates to:
  /// **'ロット'**
  String get trackLot;

  /// Tracking mode SERIAL.
  ///
  /// In ja, this message translates to:
  /// **'シリアル'**
  String get trackSerial;

  /// Tracking mode LOT_AND_SERIAL.
  ///
  /// In ja, this message translates to:
  /// **'ロット＋シリアル'**
  String get trackLotAndSerial;

  /// Tracking mode EXPIRY: every lot must carry a date.
  ///
  /// In ja, this message translates to:
  /// **'有効期限'**
  String get trackExpiry;

  /// Product master: the unit on-hand quantities are counted in (0059).
  ///
  /// In ja, this message translates to:
  /// **'基本単位'**
  String get productBaseUnit;

  /// Product master: this product's goods arrive held for QC (0068, §13).
  ///
  /// In ja, this message translates to:
  /// **'入荷検品を必須にする'**
  String get productRequiresInspection;

  /// Product master: requires-inspection field helper text.
  ///
  /// In ja, this message translates to:
  /// **'オンにすると、入荷時にこの商品は検品待ち（QC_PENDING）として保留され、検品完了までピッキング・出荷できません。'**
  String get productRequiresInspectionHint;

  /// Product master: the default picking draw order (0074, §16).
  ///
  /// In ja, this message translates to:
  /// **'ピッキング順序'**
  String get productPickingRule;

  /// Product master: picking rule field helper text.
  ///
  /// In ja, this message translates to:
  /// **'在庫からどの順で取るかの初期設定です。倉庫ごとの上書きは別途設定できます。'**
  String get productPickingRuleHint;

  /// Picking rule FIFO.
  ///
  /// In ja, this message translates to:
  /// **'先入先出（FIFO）'**
  String get pickRuleFifo;

  /// Picking rule FEFO.
  ///
  /// In ja, this message translates to:
  /// **'期限が近い順（FEFO）'**
  String get pickRuleFefo;

  /// Picking rule LIFO.
  ///
  /// In ja, this message translates to:
  /// **'後入先出（LIFO）'**
  String get pickRuleLifo;

  /// Picking rule MANUAL: no automatic suggestion.
  ///
  /// In ja, this message translates to:
  /// **'都度選択（MANUAL）'**
  String get pickRuleManual;

  /// Product master: how many barcodes resolve to this product.
  ///
  /// In ja, this message translates to:
  /// **'コード {count} 件'**
  String productCodeCount(int count);

  /// Product master: one pack unit and what it converts to.
  ///
  /// In ja, this message translates to:
  /// **'{code} = {factor}{base}'**
  String productPackUnit(String code, String factor, String base);

  /// Product form: resolve_barcode found the scanned code on another product.
  ///
  /// In ja, this message translates to:
  /// **'このコードは「{name}」に登録済みです'**
  String productScanAlreadyUsed(String name);

  /// Stock: the four numbers §5 keeps apart (0061/0064).
  ///
  /// In ja, this message translates to:
  /// **'在庫内訳'**
  String get stockPositionTitle;

  /// Stock position: usable on-hand less what is reserved.
  ///
  /// In ja, this message translates to:
  /// **'引当可能'**
  String get stockAvailable;

  /// Stock position: promised to orders, not yet shipped.
  ///
  /// In ja, this message translates to:
  /// **'予約済み'**
  String get stockReserved;

  /// Stock position: of the reserved quantity, how much is pinned to parcels.
  ///
  /// In ja, this message translates to:
  /// **'引当済み'**
  String get stockAllocated;

  /// Stock position: on hand but quarantined, damaged or held.
  ///
  /// In ja, this message translates to:
  /// **'出荷不可'**
  String get stockUnavailable;

  /// Stock position: available went negative.
  ///
  /// In ja, this message translates to:
  /// **'予約が引当可能数を超えています'**
  String get stockOverPromised;

  /// Stock: stock_levels row whose product_id is still null (0058).
  ///
  /// In ja, this message translates to:
  /// **'このJANは商品ライブラリーに未登録です'**
  String get stockNotLinkedToProduct;

  /// Stock position: which lot a parcel came from.
  ///
  /// In ja, this message translates to:
  /// **'ロット {code}'**
  String stockPositionLot(String code);

  /// Stock position: the product has no stock_units rows in this warehouse.
  ///
  /// In ja, this message translates to:
  /// **'内訳はまだありません'**
  String get stockPositionNoParcels;

  /// Product detail screen title.
  ///
  /// In ja, this message translates to:
  /// **'商品詳細'**
  String get productDetailTitle;

  /// Product detail: open the edit sheet.
  ///
  /// In ja, this message translates to:
  /// **'編集'**
  String get productEdit;

  /// Product detail: the codes that resolve to this product (0057).
  ///
  /// In ja, this message translates to:
  /// **'バーコード'**
  String get productBarcodesSection;

  /// Product detail: register another barcode.
  ///
  /// In ja, this message translates to:
  /// **'コードを追加'**
  String get productBarcodeAdd;

  /// Product detail: the one code that cannot be removed.
  ///
  /// In ja, this message translates to:
  /// **'主コード'**
  String get productBarcodePrimary;

  /// Product detail: barcode type (JAN/EAN/CASE/…).
  ///
  /// In ja, this message translates to:
  /// **'種別'**
  String get productBarcodeType;

  /// Product detail: naming a unit makes the conversion authoritative (0059).
  ///
  /// In ja, this message translates to:
  /// **'単位（任意）'**
  String get productBarcodeUnit;

  /// Product detail: how much one scan of this code counts.
  ///
  /// In ja, this message translates to:
  /// **'1スキャン = {qty}'**
  String productBarcodeQtyPerScan(String qty);

  /// Product detail: confirm removing a barcode.
  ///
  /// In ja, this message translates to:
  /// **'このコードを削除しますか？'**
  String get productBarcodeRemoveQ;

  /// Product detail: what removing a barcode does.
  ///
  /// In ja, this message translates to:
  /// **'このコードではスキャンできなくなります。商品自体は残ります。'**
  String get productBarcodeRemoveBody;

  /// Product detail: empty barcode list.
  ///
  /// In ja, this message translates to:
  /// **'コードがまだありません'**
  String get productBarcodeEmpty;

  /// Product detail: base unit and pack sizes (0059).
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get productUnitsSection;

  /// Product detail: define a pack size.
  ///
  /// In ja, this message translates to:
  /// **'単位を追加'**
  String get productUnitAdd;

  /// Product detail: how many base units one of this unit is.
  ///
  /// In ja, this message translates to:
  /// **'換算数'**
  String get productUnitFactor;

  /// Product detail: marks the base unit row.
  ///
  /// In ja, this message translates to:
  /// **'基本'**
  String get productUnitBase;

  /// Product detail: confirm removing a pack size (0059).
  ///
  /// In ja, this message translates to:
  /// **'この単位を削除しますか？'**
  String get productUnitRemoveQ;

  /// Product detail: pack-size removal confirmation body.
  ///
  /// In ja, this message translates to:
  /// **'このパック単位は選べなくなります。基本単位、またはバーコードが参照している単位は削除できません。'**
  String get productUnitRemoveBody;

  /// Product detail: lots recorded against this product (0060).
  ///
  /// In ja, this message translates to:
  /// **'ロット'**
  String get productLotsSection;

  /// Product detail: empty lot list.
  ///
  /// In ja, this message translates to:
  /// **'ロットの記録はまだありません'**
  String get productLotsEmpty;

  /// Product detail / expiry list: a lot's expiry date.
  ///
  /// In ja, this message translates to:
  /// **'期限 {date}'**
  String productLotExpiryOn(String date);

  /// Product detail / expiry list: days until a lot expires.
  ///
  /// In ja, this message translates to:
  /// **'あと{days}日'**
  String productLotDaysLeft(int days);

  /// Product detail / expiry list: past its date.
  ///
  /// In ja, this message translates to:
  /// **'期限切れ'**
  String get productLotExpired;

  /// Product detail: how many serials belong to a lot.
  ///
  /// In ja, this message translates to:
  /// **'シリアル {count} 件'**
  String productLotSerialCount(int count);

  /// Product detail: serials recorded against this product (0060).
  ///
  /// In ja, this message translates to:
  /// **'シリアル'**
  String get productSerialsSection;

  /// Product detail: empty serial list.
  ///
  /// In ja, this message translates to:
  /// **'シリアルの記録はまだありません'**
  String get productSerialsEmpty;

  /// Product detail: serial status filter, no filter.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get productSerialFilterAll;

  /// Serial status IN_STOCK.
  ///
  /// In ja, this message translates to:
  /// **'在庫あり'**
  String get serialInStock;

  /// Serial status SHIPPED.
  ///
  /// In ja, this message translates to:
  /// **'出荷済'**
  String get serialShipped;

  /// Serial status RETURNED.
  ///
  /// In ja, this message translates to:
  /// **'返品'**
  String get serialReturned;

  /// Serial status SCRAPPED.
  ///
  /// In ja, this message translates to:
  /// **'廃棄'**
  String get serialScrapped;

  /// Serial status HOLD.
  ///
  /// In ja, this message translates to:
  /// **'保留'**
  String get serialHold;

  /// Product detail: tooltip on the serial status edit button (0060).
  ///
  /// In ja, this message translates to:
  /// **'ステータスを変更'**
  String get productSerialChangeStatus;

  /// Serial status dialog: the dropdown field label.
  ///
  /// In ja, this message translates to:
  /// **'ステータス'**
  String get productSerialStatus;

  /// Serial status dialog: optional note field label.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get productSerialNote;

  /// Product detail: warehouse_products, §22's per-warehouse handling.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫での設定'**
  String get whpSection;

  /// Product detail: no warehouse_products row, which is the normal case.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫には専用の設定がありません'**
  String get whpNone;

  /// Product detail: the settings are per warehouse, and none is active.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選ぶと設定できます'**
  String get whpNoWarehouse;

  /// Product detail: open the warehouse settings sheet.
  ///
  /// In ja, this message translates to:
  /// **'設定する'**
  String get whpEdit;

  /// warehouse_products.default_location_id, named by its code.
  ///
  /// In ja, this message translates to:
  /// **'既定ロケーション'**
  String get whpDefaultLocation;

  /// warehouse_products: how the default location is entered.
  ///
  /// In ja, this message translates to:
  /// **'ラックのコード（空欄で解除）'**
  String get whpDefaultLocationHint;

  /// warehouse_products.min_stock.
  ///
  /// In ja, this message translates to:
  /// **'最小在庫'**
  String get whpMinStock;

  /// warehouse_products.reorder_point, compared against available (§31).
  ///
  /// In ja, this message translates to:
  /// **'発注点'**
  String get whpReorderPoint;

  /// warehouse_products.max_stock, the level a suggestion orders up to.
  ///
  /// In ja, this message translates to:
  /// **'最大在庫'**
  String get whpMaxStock;

  /// warehouse_products.pick_priority, lower picks first.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング優先度'**
  String get whpPickPriority;

  /// warehouse_products.putaway_rule; records the intent, Phase B acts on it.
  ///
  /// In ja, this message translates to:
  /// **'格納ルール'**
  String get whpPutawayRule;

  /// Put-away rule MANUAL.
  ///
  /// In ja, this message translates to:
  /// **'手動'**
  String get putawayManual;

  /// Put-away rule FIXED.
  ///
  /// In ja, this message translates to:
  /// **'固定ロケーション'**
  String get putawayFixed;

  /// Put-away rule CONSOLIDATE.
  ///
  /// In ja, this message translates to:
  /// **'同じ品にまとめる'**
  String get putawayConsolidate;

  /// Put-away rule NEAREST_EMPTY.
  ///
  /// In ja, this message translates to:
  /// **'最も近い空き'**
  String get putawayNearestEmpty;

  /// warehouse_products.lead_time_days.
  ///
  /// In ja, this message translates to:
  /// **'リードタイム（日）'**
  String get whpLeadTime;

  /// warehouse_products.preferred_supplier_id.
  ///
  /// In ja, this message translates to:
  /// **'優先仕入先'**
  String get whpSupplier;

  /// Product detail: clear_warehouse_product.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫の設定を削除'**
  String get whpClear;

  /// Product detail: confirm clearing warehouse_products.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫の設定を削除しますか？'**
  String get whpClearQ;

  /// Product detail: what clearing warehouse_products does.
  ///
  /// In ja, this message translates to:
  /// **'既定ロケーションと発注点がなくなり、補充提案にも出なくなります。'**
  String get whpClearBody;

  /// Product detail: available < reorder_point.
  ///
  /// In ja, this message translates to:
  /// **'発注点を下回っています'**
  String get whpNeedsReorder;

  /// Home menu: lots running out of time (§4).
  ///
  /// In ja, this message translates to:
  /// **'期限管理'**
  String get featExpiringLots;

  /// Home menu description for the expiry watch.
  ///
  /// In ja, this message translates to:
  /// **'期限が近い・切れたロットを一覧'**
  String get featExpiringLotsDesc;

  /// Home menu: promises against stock (§6).
  ///
  /// In ja, this message translates to:
  /// **'予約・引当'**
  String get featReservations;

  /// Home menu description for reservations.
  ///
  /// In ja, this message translates to:
  /// **'受注などのために確保した在庫と、その引当先'**
  String get featReservationsDesc;

  /// Home menu: the location tree (§7/§8).
  ///
  /// In ja, this message translates to:
  /// **'ロケーション'**
  String get featLocations;

  /// Home menu description for locations.
  ///
  /// In ja, this message translates to:
  /// **'ゾーン・通路・ラック・棚の階層と種別'**
  String get featLocationsDesc;

  /// Home menu: products under their reorder point (§31).
  ///
  /// In ja, this message translates to:
  /// **'補充提案'**
  String get featReplenishment;

  /// Home menu description for replenishment.
  ///
  /// In ja, this message translates to:
  /// **'発注点を下回った商品と発注数の目安'**
  String get featReplenishmentDesc;

  /// Home menu: where stock_levels and stock_units disagree (0061).
  ///
  /// In ja, this message translates to:
  /// **'在庫整合性チェック'**
  String get featStockReconciliation;

  /// Home menu description for stock reconciliation.
  ///
  /// In ja, this message translates to:
  /// **'在庫水準と実在庫のズレを確認'**
  String get featStockReconciliationDesc;

  /// Expiry screen title.
  ///
  /// In ja, this message translates to:
  /// **'期限管理'**
  String get expiryTitle;

  /// Expiry screen: how far ahead the list looks.
  ///
  /// In ja, this message translates to:
  /// **'{days}日以内'**
  String expiryHorizon(int days);

  /// Expiry screen: empty state.
  ///
  /// In ja, this message translates to:
  /// **'期限が近いロットはありません'**
  String get expiryEmpty;

  /// Expiry screen: empty state body.
  ///
  /// In ja, this message translates to:
  /// **'この期間に期限を迎えるロットはありません。期間を広げると先の分も確認できます。'**
  String get expiryEmptyBody;

  /// Expiry screen: how many rows are already past their date.
  ///
  /// In ja, this message translates to:
  /// **'期限切れ {count} 件'**
  String expiryExpiredCount(int count);

  /// Expiry screen: how many rows are close to their date.
  ///
  /// In ja, this message translates to:
  /// **'期限間近 {count} 件'**
  String expirySoonCount(int count);

  /// Reservations screen title.
  ///
  /// In ja, this message translates to:
  /// **'予約・引当'**
  String get reservationsTitle;

  /// Reservations screen: empty state.
  ///
  /// In ja, this message translates to:
  /// **'予約はありません'**
  String get reservationsEmpty;

  /// Reservations screen: empty state body.
  ///
  /// In ja, this message translates to:
  /// **'受注や出荷のために確保された在庫がここに並びます。'**
  String get reservationsEmptyBody;

  /// Reservation status ACTIVE.
  ///
  /// In ja, this message translates to:
  /// **'有効'**
  String get reservationStatusActive;

  /// Reservation status FULFILLED.
  ///
  /// In ja, this message translates to:
  /// **'出荷済'**
  String get reservationStatusFulfilled;

  /// Reservation status RELEASED.
  ///
  /// In ja, this message translates to:
  /// **'解放済'**
  String get reservationStatusReleased;

  /// Reservations screen: no status filter.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get reservationStatusAll;

  /// Reservations screen: past expires_at, so it holds nothing.
  ///
  /// In ja, this message translates to:
  /// **'期限切れ'**
  String get reservationLapsed;

  /// Reservations screen: what the promise is for.
  ///
  /// In ja, this message translates to:
  /// **'{type} {id}'**
  String reservationFor(String type, String id);

  /// Reservation reference type sales_order.
  ///
  /// In ja, this message translates to:
  /// **'受注'**
  String get refSalesOrder;

  /// Reservation reference type shipment.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get refShipment;

  /// Reservation reference type transfer.
  ///
  /// In ja, this message translates to:
  /// **'移動'**
  String get refTransfer;

  /// Reservation reference type work_order.
  ///
  /// In ja, this message translates to:
  /// **'作業指示'**
  String get refWorkOrder;

  /// Reservation reference type manual.
  ///
  /// In ja, this message translates to:
  /// **'手動'**
  String get refManual;

  /// Reservations screen: the promised quantity.
  ///
  /// In ja, this message translates to:
  /// **'予約 {qty}'**
  String reservationQuantity(String qty);

  /// Reservations screen: how much is pinned to parcels.
  ///
  /// In ja, this message translates to:
  /// **'引当済 {qty}'**
  String reservationAllocated(String qty);

  /// Reservations screen: promised but not pinned to any parcel yet.
  ///
  /// In ja, this message translates to:
  /// **'未引当 {qty}'**
  String reservationUnallocated(String qty);

  /// Reservations screen: how much of the promise has shipped.
  ///
  /// In ja, this message translates to:
  /// **'出荷済 {qty}'**
  String reservationFulfilled(String qty);

  /// Reservations screen: release_reservation.
  ///
  /// In ja, this message translates to:
  /// **'解放'**
  String get reservationRelease;

  /// Reservations screen: confirm releasing.
  ///
  /// In ja, this message translates to:
  /// **'この予約を解放しますか？'**
  String get reservationReleaseQ;

  /// Reservations screen: what releasing does.
  ///
  /// In ja, this message translates to:
  /// **'確保していた在庫が引当可能に戻り、引当先も取り消されます。記録は残ります。'**
  String get reservationReleaseBody;

  /// Reservations screen: action to record fulfil_reservation.
  ///
  /// In ja, this message translates to:
  /// **'出荷済みにする'**
  String get reservationFulfil;

  /// Reservations screen: fulfil dialog title.
  ///
  /// In ja, this message translates to:
  /// **'出荷済みとして記録する'**
  String get reservationFulfilTitle;

  /// Reservations screen: fulfil dialog explains it moves no stock, mirroring the exception-resolve sheet's same caveat.
  ///
  /// In ja, this message translates to:
  /// **'在庫は動かしません。出荷の記録は別にあり、ここでは約束が果たされたことだけを記録します。'**
  String get reservationFulfilBody;

  /// Reservations screen: fulfil dialog quantity field, prefilled with what is still outstanding.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get reservationFulfilQuantity;

  /// Reservations screen: which parcels will supply this promise.
  ///
  /// In ja, this message translates to:
  /// **'引当先'**
  String get reservationAllocationsTitle;

  /// Reservations screen: a reservation with no allocations, which is a valid state.
  ///
  /// In ja, this message translates to:
  /// **'引当先はまだ決まっていません'**
  String get reservationNoAllocations;

  /// Reservations screen: parcels promised to more than they hold.
  ///
  /// In ja, this message translates to:
  /// **'引当超過'**
  String get overAllocatedTitle;

  /// Reservations screen: why over-allocation happens (an allocation never blocks a movement).
  ///
  /// In ja, this message translates to:
  /// **'在庫が引当より減っています。出荷が先に取ったためで、引当の解放か在庫の補充が必要です。'**
  String get overAllocatedBody;

  /// Reservations screen: one over-allocated parcel.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {quantity} / 引当 {allocated}（超過 {over}）'**
  String overAllocatedRow(String quantity, String allocated, String over);

  /// Stock reconciliation screen title.
  ///
  /// In ja, this message translates to:
  /// **'在庫整合性チェック'**
  String get stockReconciliationTitle;

  /// Stock reconciliation screen: empty state (the healthy state).
  ///
  /// In ja, this message translates to:
  /// **'ズレはありません'**
  String get stockReconciliationEmpty;

  /// Stock reconciliation screen: empty state body.
  ///
  /// In ja, this message translates to:
  /// **'在庫水準と実在庫は一致しています。'**
  String get stockReconciliationEmptyBody;

  /// Stock reconciliation reason: a movement recorded against a barcode with no product.
  ///
  /// In ja, this message translates to:
  /// **'商品に紐付いていないJAN'**
  String get stockReconciliationReasonUnlinked;

  /// Stock reconciliation reason: the ledger and the stock units disagree.
  ///
  /// In ja, this message translates to:
  /// **'数量のズレ'**
  String get stockReconciliationReasonDrift;

  /// Stock reconciliation row: stock_levels.on_hand.
  ///
  /// In ja, this message translates to:
  /// **'在庫水準 {qty}'**
  String stockReconciliationLevels(int qty);

  /// Stock reconciliation row: sum of stock_units.quantity.
  ///
  /// In ja, this message translates to:
  /// **'実在庫 {qty}'**
  String stockReconciliationUnits(int qty);

  /// Stock reconciliation row: the signed gap between the two.
  ///
  /// In ja, this message translates to:
  /// **'差分 {diff}'**
  String stockReconciliationDrift(String diff);

  /// Location tree screen title.
  ///
  /// In ja, this message translates to:
  /// **'ロケーション'**
  String get locationsTitle;

  /// Location tree: empty state.
  ///
  /// In ja, this message translates to:
  /// **'ロケーションがまだありません'**
  String get locationsEmpty;

  /// Location tree: empty state body.
  ///
  /// In ja, this message translates to:
  /// **'ゾーンや棚を登録すると、ここに階層として表示されます。'**
  String get locationsEmptyBody;

  /// Location tree: the tree is per warehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選ぶと表示できます'**
  String get locationsNoWarehouse;

  /// Location tree: create_location.
  ///
  /// In ja, this message translates to:
  /// **'ロケーションを追加'**
  String get locationAdd;

  /// Location: its code, unique within the warehouse.
  ///
  /// In ja, this message translates to:
  /// **'コード'**
  String get locationCode;

  /// Location: a human name beside the code.
  ///
  /// In ja, this message translates to:
  /// **'名称（任意）'**
  String get locationName;

  /// Location: its type, which sets the default flags (§8).
  ///
  /// In ja, this message translates to:
  /// **'種別'**
  String get locationType;

  /// Location: the node above it; empty means directly under the warehouse.
  ///
  /// In ja, this message translates to:
  /// **'親ロケーション（任意）'**
  String get locationParent;

  /// Location: what a scan gun reads off the shelf label.
  ///
  /// In ja, this message translates to:
  /// **'ラベルのバーコード（任意）'**
  String get locationBarcode;

  /// Location tree: include is_active = false nodes.
  ///
  /// In ja, this message translates to:
  /// **'停止中も表示'**
  String get locationShowInactive;

  /// Location tree app bar: opens the bin stock overview (0016).
  ///
  /// In ja, this message translates to:
  /// **'ビン別在庫'**
  String get binStockAction;

  /// Bin stock overview screen title.
  ///
  /// In ja, this message translates to:
  /// **'ビン別在庫'**
  String get binStockTitle;

  /// Bin stock overview: no bins (warehouse does not use locations, or none exist).
  ///
  /// In ja, this message translates to:
  /// **'この倉庫にはロケーションがありません'**
  String get binStockEmpty;

  /// Bin stock overview: a bin with nothing in it.
  ///
  /// In ja, this message translates to:
  /// **'空'**
  String get binStockBinEmpty;

  /// Bin stock overview: total units in one bin.
  ///
  /// In ja, this message translates to:
  /// **'計 {qty} 点'**
  String binStockTotalUnits(int qty);

  /// Location flag pickable.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング可'**
  String get locationPickable;

  /// Location flag receivable.
  ///
  /// In ja, this message translates to:
  /// **'入荷可'**
  String get locationReceivable;

  /// Location flag shipping.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get locationShipping;

  /// Location flag quarantine.
  ///
  /// In ja, this message translates to:
  /// **'隔離'**
  String get locationQuarantine;

  /// Location flag is_virtual.
  ///
  /// In ja, this message translates to:
  /// **'仮想'**
  String get locationVirtual;

  /// Location: is_active = false.
  ///
  /// In ja, this message translates to:
  /// **'停止中'**
  String get locationInactive;

  /// Location tree: bin_stock for a node that is a bin.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {qty}'**
  String locationOnHand(String qty);

  /// Location type STORAGE.
  ///
  /// In ja, this message translates to:
  /// **'保管'**
  String get locTypeStorage;

  /// Location type PICKING.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング'**
  String get locTypePicking;

  /// Location type RECEIVING.
  ///
  /// In ja, this message translates to:
  /// **'入荷'**
  String get locTypeReceiving;

  /// Location type QC.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get locTypeQc;

  /// Location type PACKING.
  ///
  /// In ja, this message translates to:
  /// **'梱包'**
  String get locTypePacking;

  /// Location type SHIPPING.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get locTypeShipping;

  /// Location type QUARANTINE.
  ///
  /// In ja, this message translates to:
  /// **'隔離'**
  String get locTypeQuarantine;

  /// Location type DAMAGED.
  ///
  /// In ja, this message translates to:
  /// **'破損'**
  String get locTypeDamaged;

  /// Location type RETURN.
  ///
  /// In ja, this message translates to:
  /// **'返品'**
  String get locTypeReturn;

  /// Location type TRANSIT.
  ///
  /// In ja, this message translates to:
  /// **'移動中'**
  String get locTypeTransit;

  /// Location type VIRTUAL.
  ///
  /// In ja, this message translates to:
  /// **'仮想'**
  String get locTypeVirtual;

  /// Replenishment screen title.
  ///
  /// In ja, this message translates to:
  /// **'補充提案'**
  String get replenishmentTitle;

  /// Replenishment screen: empty state.
  ///
  /// In ja, this message translates to:
  /// **'補充が必要な商品はありません'**
  String get replenishmentEmpty;

  /// Replenishment screen: empty state body.
  ///
  /// In ja, this message translates to:
  /// **'発注点を設定した商品が、いずれも発注点を上回っています。'**
  String get replenishmentEmptyBody;

  /// Replenishment screen: suggested_quantity.
  ///
  /// In ja, this message translates to:
  /// **'発注目安 {qty}'**
  String replenishmentSuggest(String qty);

  /// Replenishment screen: how far under the reorder point.
  ///
  /// In ja, this message translates to:
  /// **'発注点まで {qty}'**
  String replenishmentShortfall(String qty);

  /// Replenishment screen: on hand but unusable — why a product with stock is listed.
  ///
  /// In ja, this message translates to:
  /// **'うち出荷不可 {qty}'**
  String replenishmentBlocked(String qty);

  /// Replenishment screen: lead_time_days.
  ///
  /// In ja, this message translates to:
  /// **'リードタイム {days}日'**
  String replenishmentLeadTime(int days);

  /// Replenishment screen: the list is per warehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選ぶと表示できます'**
  String get replenishmentNoWarehouse;

  /// Title of the exception queue screen (0071).
  ///
  /// In ja, this message translates to:
  /// **'例外・不一致'**
  String get exceptionsTitle;

  /// Exception queue: nothing open, which is the good state.
  ///
  /// In ja, this message translates to:
  /// **'未処理の例外はありません'**
  String get exceptionsEmpty;

  /// Exception queue: what will appear here.
  ///
  /// In ja, this message translates to:
  /// **'入荷・検品・格納で不一致が出ると、ここに並びます。'**
  String get exceptionsEmptyBody;

  /// Exception queue with no active warehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選ぶと表示できます'**
  String get exceptionsNoWarehouse;

  /// Exception queue filter: every stage.
  ///
  /// In ja, this message translates to:
  /// **'すべての工程'**
  String get exceptionsAllCategories;

  /// Exception category: receiving.
  ///
  /// In ja, this message translates to:
  /// **'入荷'**
  String get exceptionCategoryReceiving;

  /// Exception category: QC.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get exceptionCategoryQc;

  /// Exception category: put-away.
  ///
  /// In ja, this message translates to:
  /// **'格納'**
  String get exceptionCategoryPutaway;

  /// Exception queue toggle: include resolved and cancelled.
  ///
  /// In ja, this message translates to:
  /// **'対応済みも表示'**
  String get exceptionShowClosed;

  /// Exception severity: blocks work.
  ///
  /// In ja, this message translates to:
  /// **'要対応'**
  String get exceptionSeverityBlocker;

  /// Exception severity: worth attention.
  ///
  /// In ja, this message translates to:
  /// **'注意'**
  String get exceptionSeverityWarning;

  /// Exception severity: for information.
  ///
  /// In ja, this message translates to:
  /// **'参考'**
  String get exceptionSeverityInfo;

  /// Exception action: mark as seen.
  ///
  /// In ja, this message translates to:
  /// **'確認した'**
  String get exceptionAcknowledge;

  /// Exception state: seen but not yet dealt with.
  ///
  /// In ja, this message translates to:
  /// **'確認済み'**
  String get exceptionAcknowledged;

  /// Exception action: record what was decided.
  ///
  /// In ja, this message translates to:
  /// **'対応を記録'**
  String get exceptionResolve;

  /// Exception state: dealt with.
  ///
  /// In ja, this message translates to:
  /// **'対応済み'**
  String get exceptionResolved;

  /// Exception state: raised in error.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get exceptionCancelled;

  /// Title of the resolve-exception sheet.
  ///
  /// In ja, this message translates to:
  /// **'対応を記録する'**
  String get exceptionResolveTitle;

  /// Resolve sheet: the decision field.
  ///
  /// In ja, this message translates to:
  /// **'対応'**
  String get exceptionResolutionLabel;

  /// Resolution: accept the discrepancy as it stands.
  ///
  /// In ja, this message translates to:
  /// **'受入（このまま確定）'**
  String get exceptionResolutionAccepted;

  /// Resolution: take it up with the supplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先へ連絡'**
  String get exceptionResolutionSupplierClaim;

  /// Resolution: the goods went back.
  ///
  /// In ja, this message translates to:
  /// **'返送した'**
  String get exceptionResolutionReturned;

  /// Resolution: the goods were scrapped.
  ///
  /// In ja, this message translates to:
  /// **'廃棄した'**
  String get exceptionResolutionScrapped;

  /// Resolution: the entry was wrong and was fixed.
  ///
  /// In ja, this message translates to:
  /// **'入力を訂正した'**
  String get exceptionResolutionCorrected;

  /// Resolution: counted again.
  ///
  /// In ja, this message translates to:
  /// **'再カウントした'**
  String get exceptionResolutionRecounted;

  /// Resolution: nothing to do.
  ///
  /// In ja, this message translates to:
  /// **'対応不要'**
  String get exceptionResolutionNoAction;

  /// Resolve sheet: note field when optional.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get exceptionNoteLabel;

  /// Resolve sheet: note field when the server requires one.
  ///
  /// In ja, this message translates to:
  /// **'メモ（必須）'**
  String get exceptionNoteRequiredLabel;

  /// Resolve sheet: note hint.
  ///
  /// In ja, this message translates to:
  /// **'何をしたかを書く'**
  String get exceptionNoteHint;

  /// Resolve sheet: validation when a required note is empty.
  ///
  /// In ja, this message translates to:
  /// **'この対応にはメモが必要です'**
  String get exceptionNoteRequired;

  /// Resolve sheet: recording a decision does not move stock.
  ///
  /// In ja, this message translates to:
  /// **'ここでは対応の記録だけを残します。在庫を動かす場合は在庫調整から行ってください。'**
  String get exceptionStockNotMovedHint;

  /// Exception card: how much the discrepancy is about.
  ///
  /// In ja, this message translates to:
  /// **'数量 {qty}'**
  String exceptionQuantity(int qty);

  /// Exception card: which lot, and when it expires.
  ///
  /// In ja, this message translates to:
  /// **'ロット {lot} / 期限 {expiry}'**
  String exceptionLot(String lot, String expiry);

  /// Exception card: when the exception was raised.
  ///
  /// In ja, this message translates to:
  /// **'{date} 起票'**
  String exceptionRaisedAt(String date);

  /// Exception summary bar when nothing is blocking.
  ///
  /// In ja, this message translates to:
  /// **'未処理 {count} 件'**
  String exceptionOpenCount(int count);

  /// Exception summary bar when something is blocking work.
  ///
  /// In ja, this message translates to:
  /// **'要対応 {blockers} 件（未処理 {open} 件）'**
  String exceptionBlockerCount(int blockers, int open);

  /// Exceptions screen: FAB and sheet action to manually raise a new exception.
  ///
  /// In ja, this message translates to:
  /// **'例外を起票'**
  String get exceptionRaise;

  /// Raise-exception sheet title.
  ///
  /// In ja, this message translates to:
  /// **'例外を起票する'**
  String get exceptionRaiseTitle;

  /// Raise-exception sheet: which kind of exception.
  ///
  /// In ja, this message translates to:
  /// **'種類'**
  String get exceptionRaiseType;

  /// Raise-exception sheet: optional JAN code field.
  ///
  /// In ja, this message translates to:
  /// **'JANコード（任意）'**
  String get exceptionRaiseJanCode;

  /// Raise-exception sheet: optional quantity field.
  ///
  /// In ja, this message translates to:
  /// **'数量（任意）'**
  String get exceptionRaiseQuantity;

  /// Raise-exception sheet: the type vocabulary came back empty.
  ///
  /// In ja, this message translates to:
  /// **'起票できる種類がありません'**
  String get exceptionRaiseNoTypes;

  /// Action to cancel (withdraw) an exception raised in error, distinct from exceptionCancelled (its resulting status label).
  ///
  /// In ja, this message translates to:
  /// **'取り消す'**
  String get exceptionCancel;

  /// Cancel-exception confirmation dialog title.
  ///
  /// In ja, this message translates to:
  /// **'この例外を取り消しますか？'**
  String get exceptionCancelTitle;

  /// Cancel-exception confirmation dialog body.
  ///
  /// In ja, this message translates to:
  /// **'誤って起票した場合に使います。対応の記録は残りません。'**
  String get exceptionCancelBody;

  /// Cancel-exception dialog: optional reason field.
  ///
  /// In ja, this message translates to:
  /// **'理由（任意）'**
  String get exceptionCancelReasonLabel;

  /// Menu entry: the exception queue (0071).
  ///
  /// In ja, this message translates to:
  /// **'例外対応'**
  String get featExceptions;

  /// Menu entry description for the exception queue.
  ///
  /// In ja, this message translates to:
  /// **'入荷・検品・格納の不一致を確認して対応を記録する'**
  String get featExceptionsDesc;

  /// Title of the held-for-QC stock screen (0068).
  ///
  /// In ja, this message translates to:
  /// **'出荷できない在庫'**
  String get heldStockTitle;

  /// Held-stock screen: nothing held, which is the good state.
  ///
  /// In ja, this message translates to:
  /// **'出荷できない在庫はありません'**
  String get heldStockEmpty;

  /// Held-stock screen: what appears here and why it matters.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち・保留・隔離・破損などの在庫はここに並びます。出荷はできません。'**
  String get heldStockEmptyBody;

  /// Held-stock screen with no active warehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選ぶと表示できます'**
  String get heldStockNoWarehouse;

  /// Inspection detail: heading for what completing moved.
  ///
  /// In ja, this message translates to:
  /// **'在庫への反映'**
  String get qcEffectTitle;

  /// Inspection detail: completing moved no stock at all.
  ///
  /// In ja, this message translates to:
  /// **'検品対象が検品待ち在庫になかったため、在庫は動いていません。'**
  String get qcEffectNothingMoved;

  /// Menu entry: stock held for QC.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち在庫'**
  String get featHeldStock;

  /// Menu entry description for held-for-QC stock.
  ///
  /// In ja, this message translates to:
  /// **'検品が終わるまで出荷できない在庫を確認する'**
  String get featHeldStockDesc;

  /// Held-stock screen: the headline total.
  ///
  /// In ja, this message translates to:
  /// **'合計 {units} 点（{parcels} 明細）が出荷できません'**
  String heldStockTotal(int units, int parcels);

  /// Held-stock card: how much is held.
  ///
  /// In ja, this message translates to:
  /// **'{qty} 点'**
  String heldStockQuantity(int qty);

  /// Held-stock card: which lot.
  ///
  /// In ja, this message translates to:
  /// **'ロット {lot}'**
  String heldStockLot(String lot);

  /// Held-stock card: the expiry date.
  ///
  /// In ja, this message translates to:
  /// **'期限 {date}'**
  String heldStockExpiry(String date);

  /// Held-stock card: how long it has been waiting.
  ///
  /// In ja, this message translates to:
  /// **'{days}日経過'**
  String heldStockDays(int days);

  /// Inspection detail: what completing will do, shown before the operator taps.
  ///
  /// In ja, this message translates to:
  /// **'確定すると不合格 {qty} 点は出荷できない在庫に移ります'**
  String qcWillHold(int qty);

  /// Inspection detail: quantity released to OK.
  ///
  /// In ja, this message translates to:
  /// **'合格 {qty} 点を出荷可能にしました'**
  String qcEffectReleased(int qty);

  /// Inspection detail: quantity held, and which status it went to.
  ///
  /// In ja, this message translates to:
  /// **'不合格 {qty} 点を {status} に移しました'**
  String qcEffectHeld(int qty, String status);

  /// Inspection detail: judged quantity that was never in QC_PENDING.
  ///
  /// In ja, this message translates to:
  /// **'うち {qty} 点は検品待ち在庫に無く、在庫は動いていません'**
  String qcEffectNotHeld(int qty);

  /// Put-away queue: a parcel with no bin available at all.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫に置ける棚が見つかりません'**
  String get putawayNoSuggestionBody;

  /// Put-away queue: held stock with no bin allowed to hold it.
  ///
  /// In ja, this message translates to:
  /// **'出荷できない在庫を置ける棚（検品保留・破損など）がありません'**
  String get putawayNoHeldBin;

  /// Put-away queue: which lot the parcel is on.
  ///
  /// In ja, this message translates to:
  /// **'ロット {lot}'**
  String putawayLot(String lot);

  /// Title of the sheet that records one receiving parcel (§12).
  ///
  /// In ja, this message translates to:
  /// **'パーセルを記録'**
  String get parcelAddTitle;

  /// Action: add a parcel to a receiving line.
  ///
  /// In ja, this message translates to:
  /// **'パーセル追加'**
  String get parcelAdd;

  /// Action: remove a recorded parcel.
  ///
  /// In ja, this message translates to:
  /// **'このパーセルを削除'**
  String get parcelRemove;

  /// Parcel sheet: quantity field.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get parcelQuantity;

  /// Parcel sheet: quantity validation.
  ///
  /// In ja, this message translates to:
  /// **'数量を入力してください'**
  String get parcelQuantityRequired;

  /// Parcel sheet: lot field.
  ///
  /// In ja, this message translates to:
  /// **'ロット番号（任意）'**
  String get parcelLot;

  /// Parcel sheet: lot hint.
  ///
  /// In ja, this message translates to:
  /// **'箱に書かれているロット'**
  String get parcelLotHint;

  /// Parcel sheet: expiry field.
  ///
  /// In ja, this message translates to:
  /// **'期限（任意）'**
  String get parcelExpiry;

  /// Parcel sheet: no expiry entered.
  ///
  /// In ja, this message translates to:
  /// **'未入力'**
  String get parcelExpiryNone;

  /// Parcel sheet: serial field.
  ///
  /// In ja, this message translates to:
  /// **'シリアル番号（任意）'**
  String get parcelSerial;

  /// Parcel sheet: a serial means quantity one.
  ///
  /// In ja, this message translates to:
  /// **'シリアルを入れる場合は数量1'**
  String get parcelSerialHelp;

  /// Parcel sheet: validation when a serial carries more than one.
  ///
  /// In ja, this message translates to:
  /// **'シリアルは1点ごとに記録します'**
  String get parcelSerialIsOne;

  /// Parcel sheet: location field.
  ///
  /// In ja, this message translates to:
  /// **'置いた場所（任意）'**
  String get parcelLocation;

  /// Parcel sheet: location hint.
  ///
  /// In ja, this message translates to:
  /// **'棚やエリアのコード'**
  String get parcelLocationHint;

  /// Parcel sheet: the carton arrived damaged.
  ///
  /// In ja, this message translates to:
  /// **'到着時に破損していた'**
  String get parcelDamaged;

  /// Parcel sheet: what recording damage does.
  ///
  /// In ja, this message translates to:
  /// **'破損として記録します。出荷はできません。'**
  String get parcelDamagedHelp;

  /// Parcel sheet: note field.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get parcelNote;

  /// Receiving line: nothing attributed to a lot or serial yet.
  ///
  /// In ja, this message translates to:
  /// **'ロット・シリアル未記録'**
  String get parcelNoneYet;

  /// Receiving line: every counted unit is on a parcel.
  ///
  /// In ja, this message translates to:
  /// **'全数記録済み'**
  String get parcelAllAttributed;

  /// Receiving line: how much of the count is not yet on a parcel.
  ///
  /// In ja, this message translates to:
  /// **'未記録 {qty}'**
  String parcelUnattributed(int qty);

  /// Receiving line: the disagreement the server refuses.
  ///
  /// In ja, this message translates to:
  /// **'パーセル合計 {parcelled} が計上数 {counted} を超えています'**
  String parcelOverLine(int parcelled, int counted);

  /// Parcel row: compact lot label.
  ///
  /// In ja, this message translates to:
  /// **'L:{lot}'**
  String parcelLotShort(String lot);

  /// Receipt detail screen: tooltip for adding a parcel to an existing line by hand (record_receipt_item).
  ///
  /// In ja, this message translates to:
  /// **'パーセルを追加'**
  String get receiptAddParcelTooltip;

  /// Title of the receipt detail screen (§12, 0067).
  ///
  /// In ja, this message translates to:
  /// **'入荷明細'**
  String get receiptDetailTitle;

  /// Receipt line: nothing was attributed to a lot or serial.
  ///
  /// In ja, this message translates to:
  /// **'ロット・シリアル未記録'**
  String get receiptLineNoParcels;

  /// Receipt parcel: the remainder with no lot recorded.
  ///
  /// In ja, this message translates to:
  /// **'ロット未記録分'**
  String get receiptParcelUnattributed;

  /// Receipt detail: parcels belonging to no ordered line.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get receiptUnlinkedTitle;

  /// Receipt detail: what the unlinked section holds.
  ///
  /// In ja, this message translates to:
  /// **'発注明細に紐づかないパーセルです。'**
  String get receiptUnlinkedBody;

  /// Receipt detail: total units received.
  ///
  /// In ja, this message translates to:
  /// **'合計 {units} 点'**
  String receiptTotalUnits(int units);

  /// Receipt detail: how much of the receipt is held (§13).
  ///
  /// In ja, this message translates to:
  /// **'うち {units} 点は出荷できません'**
  String receiptHeldUnits(int units);

  /// Receipt detail line: planned against received.
  ///
  /// In ja, this message translates to:
  /// **'予定 {planned} / 実績 {actual}'**
  String receiptLinePlannedActual(int planned, int actual);

  /// Receipt parcel: which lot.
  ///
  /// In ja, this message translates to:
  /// **'ロット {lot}'**
  String receiptParcelLot(String lot);

  /// Receipt parcel: the expiry date.
  ///
  /// In ja, this message translates to:
  /// **'期限 {date}'**
  String receiptParcelExpiry(String date);

  /// Receipt parcel: the ledger row this parcel posted (§5).
  ///
  /// In ja, this message translates to:
  /// **'在庫履歴 #{id}'**
  String receiptParcelMovement(int id);

  /// Attachment kind: a plain photo.
  ///
  /// In ja, this message translates to:
  /// **'写真'**
  String get attachmentKindPhoto;

  /// Attachment kind: the supplier's delivery note.
  ///
  /// In ja, this message translates to:
  /// **'納品書'**
  String get attachmentKindDeliveryNote;

  /// Attachment kind: a photo taken during QC.
  ///
  /// In ja, this message translates to:
  /// **'検品写真'**
  String get attachmentKindQcImage;

  /// Attachment kind: evidence of damage.
  ///
  /// In ja, this message translates to:
  /// **'破損写真'**
  String get attachmentKindDamage;

  /// Attachment kind: a document.
  ///
  /// In ja, this message translates to:
  /// **'書類'**
  String get attachmentKindDocument;

  /// Attachment kind: a label or barcode image.
  ///
  /// In ja, this message translates to:
  /// **'ラベル'**
  String get attachmentKindLabel;

  /// Attachment kind: anything else.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get attachmentKindOther;

  /// Attachment action: withdraw the file (not delete).
  ///
  /// In ja, this message translates to:
  /// **'取り下げ'**
  String get attachmentWithdraw;

  /// Attachment withdraw confirmation title.
  ///
  /// In ja, this message translates to:
  /// **'この添付を取り下げますか？'**
  String get attachmentWithdrawQ;

  /// Attachment withdraw confirmation body: withdrawn, not deleted (0070).
  ///
  /// In ja, this message translates to:
  /// **'一覧からは外れますが、記録としては残ります。'**
  String get attachmentWithdrawBody;

  /// Attachment withdraw success message.
  ///
  /// In ja, this message translates to:
  /// **'添付を取り下げました'**
  String get attachmentWithdrawn;

  /// Badge on a withdrawn attachment.
  ///
  /// In ja, this message translates to:
  /// **'取り下げ済み'**
  String get attachmentWithdrawnBadge;

  /// Attachment file size in kilobytes.
  ///
  /// In ja, this message translates to:
  /// **'{kb} KB'**
  String attachmentSize(int kb);

  /// Shown when an attachment has no caption.
  ///
  /// In ja, this message translates to:
  /// **'説明なし'**
  String get attachmentNoCaption;

  /// Sales order approved, all lines reserved.
  ///
  /// In ja, this message translates to:
  /// **'受注を承認しました（引当 {reserved} 件）'**
  String soApprovedWithReservations(int reserved);

  /// Sales order approved, some lines could not be reserved.
  ///
  /// In ja, this message translates to:
  /// **'受注を承認しました（引当 {reserved} 件・未引当 {skipped} 件）'**
  String soApprovedWithSkips(int reserved, int skipped);

  /// Action on the approval snackbar: show which lines were not reserved.
  ///
  /// In ja, this message translates to:
  /// **'詳細'**
  String get soApprovalSkipDetail;

  /// Dialog title listing lines approval could not reserve stock for.
  ///
  /// In ja, this message translates to:
  /// **'引当できなかった明細'**
  String get soSkippedLinesTitle;

  /// Approval skip reason: unlinked_jan_code.
  ///
  /// In ja, this message translates to:
  /// **'商品が未登録です'**
  String get soSkipUnlinkedJan;

  /// Approval skip reason: insufficient_available.
  ///
  /// In ja, this message translates to:
  /// **'在庫が不足しています（在庫 {available} / 必要 {requested}）'**
  String soSkipInsufficientAvailable(int available, int requested);

  /// Section heading: the reservations backing this order (§6).
  ///
  /// In ja, this message translates to:
  /// **'引当状況'**
  String get soReservationsTitle;

  /// Reservation status: fully shipped.
  ///
  /// In ja, this message translates to:
  /// **'出荷済み'**
  String get soReservationFulfilled;

  /// Action: turn an approved sales order into a shipment (0073).
  ///
  /// In ja, this message translates to:
  /// **'出荷を作成'**
  String get soCreateShipment;

  /// Confirmation body for creating a shipment from a sales order.
  ///
  /// In ja, this message translates to:
  /// **'この受注から出荷を作成しますか？'**
  String get soCreateShipmentQ;

  /// Success message after creating a shipment from a sales order.
  ///
  /// In ja, this message translates to:
  /// **'出荷を作成しました（明細 {lines} 件）'**
  String soShipmentCreated(int lines);

  /// Action: open the shipment this sales order already became.
  ///
  /// In ja, this message translates to:
  /// **'出荷を開く'**
  String get soOpenShipment;

  /// Home menu label: pick waves (§15, 0077).
  ///
  /// In ja, this message translates to:
  /// **'ウェーブピッキング'**
  String get featWave;

  /// Home menu one-line description for wave picking.
  ///
  /// In ja, this message translates to:
  /// **'複数の出荷をまとめて1回の巡回でピッキング'**
  String get featWaveDesc;

  /// Wave list screen title.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブピッキング'**
  String get waveListTitle;

  /// Wave list empty state title.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブがまだありません'**
  String get waveEmpty;

  /// Wave list empty state body.
  ///
  /// In ja, this message translates to:
  /// **'複数の出荷をまとめて、一度の巡回でピッキングできます。'**
  String get waveEmptyBody;

  /// Action: build a new pick wave from several shipments.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブを作成'**
  String get waveCreate;

  /// Wave creation: pick which shipments to group.
  ///
  /// In ja, this message translates to:
  /// **'出荷を選択（複数可）'**
  String get waveChooseShipments;

  /// No open shipments available to build a wave from.
  ///
  /// In ja, this message translates to:
  /// **'対象の出荷がありません'**
  String get waveNoShipments;

  /// Wave creation validation: nothing selected.
  ///
  /// In ja, this message translates to:
  /// **'出荷を1件以上選択してください'**
  String get waveSelectAtLeastOne;

  /// Wave created successfully.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブ {code} を作成しました（{lists} 件の出荷）'**
  String waveCreated(String code, int lists);

  /// Wave created, some shipments could not join.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブ {code} を作成しました（{lists} 件・対象外 {skipped} 件）'**
  String waveCreatedWithSkips(String code, int lists, int skipped);

  /// Wave status: OPEN.
  ///
  /// In ja, this message translates to:
  /// **'未着手'**
  String get waveStatusOpen;

  /// Wave status: PICKING.
  ///
  /// In ja, this message translates to:
  /// **'作業中'**
  String get waveStatusPicking;

  /// Wave status: DONE.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get waveStatusDone;

  /// Wave status: CANCELLED.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get waveStatusCancelled;

  /// Wave progress: tasks picked over total.
  ///
  /// In ja, this message translates to:
  /// **'{picked} / {total} 明細'**
  String waveListsProgress(int picked, int total);

  /// No one is assigned to this wave yet.
  ///
  /// In ja, this message translates to:
  /// **'未担当'**
  String get waveUnassigned;

  /// Action: take this wave.
  ///
  /// In ja, this message translates to:
  /// **'自分が担当する'**
  String get waveAssignToMe;

  /// Action: hand the wave back to the pool.
  ///
  /// In ja, this message translates to:
  /// **'担当を解除'**
  String get waveUnassign;

  /// Action: open the aggregated pick sheet for this wave.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング表を見る'**
  String get waveViewSheet;

  /// The aggregated sheet screen title — one stop per place, not per order.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング表'**
  String get waveSheetTitle;

  /// Wave sheet empty state.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング可能な明細がありません'**
  String get waveSheetEmpty;

  /// Total units across the wave's sheet.
  ///
  /// In ja, this message translates to:
  /// **'合計 {total} 点'**
  String waveSheetTotalUnits(int total);

  /// How many distinct orders one stop's units are for.
  ///
  /// In ja, this message translates to:
  /// **'{count} 件の出荷向け'**
  String waveSheetForOrders(int count);

  /// Section heading: what the wave could not cover.
  ///
  /// In ja, this message translates to:
  /// **'不足分'**
  String get waveShortfallTitle;

  /// How many units short one line is.
  ///
  /// In ja, this message translates to:
  /// **'{short} 点不足'**
  String waveShortfallUnits(int short);

  /// Section heading: the shipments' pick lists this wave groups.
  ///
  /// In ja, this message translates to:
  /// **'含まれる出荷'**
  String get waveLists;

  /// Action: close every list in this wave.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブを完了'**
  String get waveComplete;

  /// Confirmation body for completing a wave.
  ///
  /// In ja, this message translates to:
  /// **'このウェーブを完了しますか？含まれる出荷はすべて確定します。'**
  String get waveCompleteQ;

  /// Wave completed successfully.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブを完了しました（{count} 件）'**
  String waveCompleted(int count);

  /// A wave with unpicked tasks cannot be completed.
  ///
  /// In ja, this message translates to:
  /// **'未ピックの明細が残っています'**
  String get waveIncomplete;

  /// Action: cancel the wave, releasing its shipments.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブを取消'**
  String get waveCancelAction;

  /// Confirmation body for cancelling a wave.
  ///
  /// In ja, this message translates to:
  /// **'このウェーブを取り消しますか？含まれる出荷は解放され、記録済みのピックはそのまま残ります。'**
  String get waveCancelQ;

  /// Wave cancelled successfully.
  ///
  /// In ja, this message translates to:
  /// **'ウェーブを取り消しました'**
  String get waveCancelled;

  /// featDemand
  ///
  /// In ja, this message translates to:
  /// **'受注残・発注'**
  String get featDemand;

  /// featDemandDesc
  ///
  /// In ja, this message translates to:
  /// **'注文に在庫を引当て、足りない分をまとめて発注'**
  String get featDemandDesc;

  /// demandTitle
  ///
  /// In ja, this message translates to:
  /// **'受注残・発注'**
  String get demandTitle;

  /// demandEmpty
  ///
  /// In ja, this message translates to:
  /// **'待っている注文はありません'**
  String get demandEmpty;

  /// demandEmptyBody
  ///
  /// In ja, this message translates to:
  /// **'承認済みの受注のうち、在庫が足りずに引当できなかった分がここに集まります。'**
  String get demandEmptyBody;

  /// demandFillAll
  ///
  /// In ja, this message translates to:
  /// **'在庫からすべて引当'**
  String get demandFillAll;

  /// demandFillAllQ
  ///
  /// In ja, this message translates to:
  /// **'空いている在庫を、承認の古い注文から順に引当てます。よろしいですか？'**
  String get demandFillAllQ;

  /// demandNothingToFill
  ///
  /// In ja, this message translates to:
  /// **'引当できる在庫がありません'**
  String get demandNothingToFill;

  /// demandFilled
  ///
  /// In ja, this message translates to:
  /// **'{units} 個を引当しました'**
  String demandFilled(int units);

  /// demandPoCreated
  ///
  /// In ja, this message translates to:
  /// **'発注を作成しました（{links} 件の注文に紐付け）'**
  String demandPoCreated(int links);

  /// demandCreatePo
  ///
  /// In ja, this message translates to:
  /// **'発注を作成（{count} 品目）'**
  String demandCreatePo(int count);

  /// demandBackordered
  ///
  /// In ja, this message translates to:
  /// **'受注残'**
  String get demandBackordered;

  /// demandCanFillNow
  ///
  /// In ja, this message translates to:
  /// **'今すぐ引当可'**
  String get demandCanFillNow;

  /// demandIncoming
  ///
  /// In ja, this message translates to:
  /// **'入荷予定'**
  String get demandIncoming;

  /// demandToPurchase
  ///
  /// In ja, this message translates to:
  /// **'要発注'**
  String get demandToPurchase;

  /// demandAvailable
  ///
  /// In ja, this message translates to:
  /// **'空き在庫'**
  String get demandAvailable;

  /// demandNeedsPurchase
  ///
  /// In ja, this message translates to:
  /// **'要発注 {count}'**
  String demandNeedsPurchase(int count);

  /// demandFillable
  ///
  /// In ja, this message translates to:
  /// **'引当可 {count}'**
  String demandFillable(int count);

  /// demandCovered
  ///
  /// In ja, this message translates to:
  /// **'手配済み'**
  String get demandCovered;

  /// demandFillNow
  ///
  /// In ja, this message translates to:
  /// **'在庫から引当（{count}）'**
  String demandFillNow(int count);

  /// demandWaitingOrders
  ///
  /// In ja, this message translates to:
  /// **'待っている注文 {count} 件'**
  String demandWaitingOrders(int count);

  /// demandLineStatus
  ///
  /// In ja, this message translates to:
  /// **'受注 {ordered} ・引当 {promised} ・残 {backordered} ・発注中 {onOrder}'**
  String demandLineStatus(
      int ordered, int promised, int backordered, int onOrder);

  /// demandLineFill
  ///
  /// In ja, this message translates to:
  /// **'この注文に引当'**
  String get demandLineFill;

  /// demandLineFillQuantity
  ///
  /// In ja, this message translates to:
  /// **'引当数'**
  String get demandLineFillQuantity;

  /// demandLineFillMax
  ///
  /// In ja, this message translates to:
  /// **'最大 {max}'**
  String demandLineFillMax(int max);

  /// demandPoTitle
  ///
  /// In ja, this message translates to:
  /// **'受注残から発注'**
  String get demandPoTitle;

  /// demandPoHint
  ///
  /// In ja, this message translates to:
  /// **'数量は要発注数が初期値です。少なく発注しても構いません — 足りない分は別の手配で補えます。'**
  String get demandPoHint;

  /// demandPoLineHint
  ///
  /// In ja, this message translates to:
  /// **'受注残 {backordered} ・要発注 {toPurchase}'**
  String demandPoLineHint(int backordered, int toPurchase);

  /// demandQuantity
  ///
  /// In ja, this message translates to:
  /// **'発注数'**
  String get demandQuantity;

  /// demandOrdered
  ///
  /// In ja, this message translates to:
  /// **'受注'**
  String get demandOrdered;

  /// demandPromised
  ///
  /// In ja, this message translates to:
  /// **'引当済'**
  String get demandPromised;

  /// demandShipped
  ///
  /// In ja, this message translates to:
  /// **'出荷済'**
  String get demandShipped;

  /// soSkipPartial
  ///
  /// In ja, this message translates to:
  /// **'引当 {reserved} ・受注残 {backordered}'**
  String soSkipPartial(int reserved, int backordered);

  /// soCreateShipmentReadyQ
  ///
  /// In ja, this message translates to:
  /// **'引当済みで未出荷の {units} 個を出荷に載せます。よろしいですか？'**
  String soCreateShipmentReadyQ(int units);

  /// soShipRemaining
  ///
  /// In ja, this message translates to:
  /// **'残りを出荷'**
  String get soShipRemaining;

  /// soFillFromStock
  ///
  /// In ja, this message translates to:
  /// **'在庫から引当'**
  String get soFillFromStock;

  /// soMoreActions
  ///
  /// In ja, this message translates to:
  /// **'その他の操作'**
  String get soMoreActions;

  /// soReadyToShip
  ///
  /// In ja, this message translates to:
  /// **'出荷待ち'**
  String get soReadyToShip;

  /// soShipments
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get soShipments;

  /// soShipmentShipped
  ///
  /// In ja, this message translates to:
  /// **'出荷済み'**
  String get soShipmentShipped;

  /// soShipmentOpen
  ///
  /// In ja, this message translates to:
  /// **'作業中'**
  String get soShipmentOpen;

  /// soLineUnlinked
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー未登録のため引当できません'**
  String get soLineUnlinked;

  /// soLineOnOrder
  ///
  /// In ja, this message translates to:
  /// **'発注中 {count}'**
  String soLineOnOrder(int count);

  /// soFillLine
  ///
  /// In ja, this message translates to:
  /// **'この明細に引当'**
  String get soFillLine;

  /// poCreateRemainingDeliveryPlan
  ///
  /// In ja, this message translates to:
  /// **'残りの入荷予定を作成'**
  String get poCreateRemainingDeliveryPlan;

  /// poDeliveryPlans
  ///
  /// In ja, this message translates to:
  /// **'入荷予定'**
  String get poDeliveryPlans;

  /// poPlanReceived
  ///
  /// In ja, this message translates to:
  /// **'入荷済み'**
  String get poPlanReceived;

  /// poPlanOpen
  ///
  /// In ja, this message translates to:
  /// **'入荷待ち'**
  String get poPlanOpen;

  /// poLinePlanned
  ///
  /// In ja, this message translates to:
  /// **'入荷予定'**
  String get poLinePlanned;

  /// poLineReceived
  ///
  /// In ja, this message translates to:
  /// **'入荷済'**
  String get poLineReceived;

  /// poLineOutstanding
  ///
  /// In ja, this message translates to:
  /// **'未入荷'**
  String get poLineOutstanding;

  /// poLineForOrders
  ///
  /// In ja, this message translates to:
  /// **'この発注の対象の受注'**
  String get poLineForOrders;

  /// reconOpenPurchaseOrder
  ///
  /// In ja, this message translates to:
  /// **'発注を開く'**
  String get reconOpenPurchaseOrder;

  /// reconLinkPurchaseOrder
  ///
  /// In ja, this message translates to:
  /// **'発注に紐付け'**
  String get reconLinkPurchaseOrder;

  /// reconNoPurchaseOrderToLink
  ///
  /// In ja, this message translates to:
  /// **'紐付けできる発注がありません'**
  String get reconNoPurchaseOrderToLink;

  /// reconLinkedPurchaseOrder
  ///
  /// In ja, this message translates to:
  /// **'{number} に紐付けました'**
  String reconLinkedPurchaseOrder(String number);

  /// reservationAllocatedShort
  ///
  /// In ja, this message translates to:
  /// **'{allocated} 個を割当（{short} 個は在庫が見つかりません）'**
  String reservationAllocatedShort(int allocated, int short);

  /// reservationAllocatedDone
  ///
  /// In ja, this message translates to:
  /// **'{allocated} 個を割当しました'**
  String reservationAllocatedDone(int allocated);

  /// reservationManualNoProduct
  ///
  /// In ja, this message translates to:
  /// **'JAN {jan} の商品が見つかりません'**
  String reservationManualNoProduct(String jan);

  /// reservationManualCreated
  ///
  /// In ja, this message translates to:
  /// **'引当を作成しました'**
  String get reservationManualCreated;

  /// reservationManualAdd
  ///
  /// In ja, this message translates to:
  /// **'手動で引当'**
  String get reservationManualAdd;

  /// reservationReleaseAllocation
  ///
  /// In ja, this message translates to:
  /// **'割当を外す'**
  String get reservationReleaseAllocation;

  /// reservationAllocate
  ///
  /// In ja, this message translates to:
  /// **'ロットを割当'**
  String get reservationAllocate;

  /// reservationManualNote
  ///
  /// In ja, this message translates to:
  /// **'用途・メモ'**
  String get reservationManualNote;

  /// reservationManualSubmit
  ///
  /// In ja, this message translates to:
  /// **'引当する'**
  String get reservationManualSubmit;

  /// demandPoNeedSupplier
  ///
  /// In ja, this message translates to:
  /// **'仕入先名を入力してください'**
  String get demandPoNeedSupplier;

  /// demandPoOverLinked
  ///
  /// In ja, this message translates to:
  /// **'紐付け {linked} が発注数 {quantity} を超えています'**
  String demandPoOverLinked(int linked, int quantity);

  /// demandPoLineOverLinked
  ///
  /// In ja, this message translates to:
  /// **'この注文の受注残 {backordered} を超えています'**
  String demandPoLineOverLinked(int backordered);

  /// demandPoCreateN
  ///
  /// In ja, this message translates to:
  /// **'発注を作成（{count} 社）'**
  String demandPoCreateN(int count);

  /// demandPoProductHint
  ///
  /// In ja, this message translates to:
  /// **'受注残 {backordered} ・要発注 {toPurchase} ・入荷予定 {incoming}'**
  String demandPoProductHint(int backordered, int toPurchase, int incoming);

  /// demandPoProductTotal
  ///
  /// In ja, this message translates to:
  /// **'この商品の発注合計 {total}'**
  String demandPoProductTotal(int total);

  /// demandPoSplitSupplier
  ///
  /// In ja, this message translates to:
  /// **'仕入先を分ける'**
  String get demandPoSplitSupplier;

  /// demandPoRemoveRow
  ///
  /// In ja, this message translates to:
  /// **'この仕入先を外す'**
  String get demandPoRemoveRow;

  /// demandPoLinksTitle
  ///
  /// In ja, this message translates to:
  /// **'この発注をどの注文に充てるか'**
  String get demandPoLinksTitle;

  /// demandPoAutoLink
  ///
  /// In ja, this message translates to:
  /// **'古い順に自動で割り振り'**
  String get demandPoAutoLink;

  /// demandPoNoWaiting
  ///
  /// In ja, this message translates to:
  /// **'待っている注文はありません — すべて見込みになります'**
  String get demandPoNoWaiting;

  /// demandPoLineWaiting
  ///
  /// In ja, this message translates to:
  /// **'受注残 {backordered} ・発注中 {onOrder}'**
  String demandPoLineWaiting(int backordered, int onOrder);

  /// demandPoRowSummary
  ///
  /// In ja, this message translates to:
  /// **'紐付け {linked} ・見込み（紐付けなし）{ahead}'**
  String demandPoRowSummary(int linked, int ahead);

  /// demandPosCreated
  ///
  /// In ja, this message translates to:
  /// **'発注を {count} 件作成しました'**
  String demandPosCreated(int count);

  /// demandAheadOnly
  ///
  /// In ja, this message translates to:
  /// **'見込みのみ'**
  String get demandAheadOnly;

  /// demandIncomingBreakdown
  ///
  /// In ja, this message translates to:
  /// **'入荷予定 {incoming}（仕入先別）'**
  String demandIncomingBreakdown(int incoming);

  /// demandIncomingBreakdownAhead
  ///
  /// In ja, this message translates to:
  /// **'入荷予定 {incoming}（うち見込み {ahead}）'**
  String demandIncomingBreakdownAhead(int incoming, int ahead);

  /// demandIncomingPo
  ///
  /// In ja, this message translates to:
  /// **'残 {outstanding}'**
  String demandIncomingPo(int outstanding);

  /// demandIncomingPoAhead
  ///
  /// In ja, this message translates to:
  /// **'残 {outstanding}（見込み {ahead}）'**
  String demandIncomingPoAhead(int outstanding, int ahead);

  /// demandIncomingAhead
  ///
  /// In ja, this message translates to:
  /// **'見込み入荷'**
  String get demandIncomingAhead;

  /// poLinkEditTitle
  ///
  /// In ja, this message translates to:
  /// **'受注との紐付け'**
  String get poLinkEditTitle;

  /// poLinkOverOrdered
  ///
  /// In ja, this message translates to:
  /// **'この注文の受注数 {ordered} を超えています'**
  String poLinkOverOrdered(int ordered);

  /// poLinkSaved
  ///
  /// In ja, this message translates to:
  /// **'紐付けを保存しました（紐付け {linked}・入荷分から引当 {reserved}・解除 {released}）'**
  String poLinkSaved(int linked, int reserved, int released);

  /// poLinkLineSummary
  ///
  /// In ja, this message translates to:
  /// **'発注 {quantity} ・入荷済 {received}'**
  String poLinkLineSummary(int quantity, int received);

  /// poLinkHint
  ///
  /// In ja, this message translates to:
  /// **'入荷した分は紐付けた注文へ自動で引当てます。紐付けを変えると、この発注から引当てた分も移ります。紐付けない分は見込み在庫として、次の注文に回ります。'**
  String get poLinkHint;

  /// poLinkNoCandidates
  ///
  /// In ja, this message translates to:
  /// **'この商品を待っている承認済みの受注はありません'**
  String get poLinkNoCandidates;

  /// poLinkCandidateStatus
  ///
  /// In ja, this message translates to:
  /// **'受注 {ordered} ・引当 {promised} ・残 {backordered} ・発注中 {onOrder}'**
  String poLinkCandidateStatus(
      int ordered, int promised, int backordered, int onOrder);

  /// poLinkFilled
  ///
  /// In ja, this message translates to:
  /// **'この発注の入荷分から引当済 {filled}'**
  String poLinkFilled(int filled);

  /// poLinkQuantity
  ///
  /// In ja, this message translates to:
  /// **'紐付け数'**
  String get poLinkQuantity;

  /// Link editor: a link cut below what has already been promised from this purchase's arrivals
  ///
  /// In ja, this message translates to:
  /// **'保存すると、この注文に引当済みの {count} 個が解除されます'**
  String poLinkReleaseWarning(int count);

  /// Link editor: confirm dialog title before a save that releases promised stock
  ///
  /// In ja, this message translates to:
  /// **'引当を解除しますか？'**
  String get poLinkReleaseTitle;

  /// Link editor: confirm dialog body explaining where released stock goes
  ///
  /// In ja, this message translates to:
  /// **'入荷済みで引当済みの商品を、次の注文から外します。外した分は他の紐付け先に回り、紐付け先がなければ空き在庫に戻ります。'**
  String get poLinkReleaseBody;

  /// Link editor: one order in the release confirm dialog
  ///
  /// In ja, this message translates to:
  /// **'{order}：{count} 個を解除'**
  String poLinkReleaseLine(String order, int count);

  /// Link editor: confirm button that saves and releases promised stock
  ///
  /// In ja, this message translates to:
  /// **'解除して保存'**
  String get poLinkReleaseConfirm;

  /// poLineLinkedAhead
  ///
  /// In ja, this message translates to:
  /// **'受注に紐付け {linked} ・見込み {ahead}'**
  String poLineLinkedAhead(int linked, int ahead);

  /// poLinkEdit
  ///
  /// In ja, this message translates to:
  /// **'紐付けを編集'**
  String get poLinkEdit;

  /// poDemandFilled
  ///
  /// In ja, this message translates to:
  /// **'（入荷分引当 {filled}）'**
  String poDemandFilled(int filled);

  /// transferStatusExported
  ///
  /// In ja, this message translates to:
  /// **'国外へ出庫済み'**
  String get transferStatusExported;

  /// transferExportBadge
  ///
  /// In ja, this message translates to:
  /// **'国外へ出庫'**
  String get transferExportBadge;

  /// transferCrossBorderExport
  ///
  /// In ja, this message translates to:
  /// **'{country}への国をまたぐ転送です。出庫した時点で在庫から除外され、受入はありません。'**
  String transferCrossBorderExport(String country);

  /// transferCrossBorderReceived
  ///
  /// In ja, this message translates to:
  /// **'{country}の倉庫は国外からの受入を行う設定です。通常の転送と同じく受入まで行います。'**
  String transferCrossBorderReceived(String country);

  /// transferExportNotice
  ///
  /// In ja, this message translates to:
  /// **'国をまたぐ転送：出庫した時点で実在庫から除外され、受入はありません。国外のパートナーや支店への出荷は、出庫で出荷先カードを選ぶと「国外の仮想在庫」に出荷先ごとに記録されます。'**
  String get transferExportNotice;

  /// transferCrossBorderReceivedNotice
  ///
  /// In ja, this message translates to:
  /// **'国をまたぐ転送：受け入れ先の倉庫が国外からの受入を行う設定のため、受入まで行います。'**
  String get transferCrossBorderReceivedNotice;

  /// transferCompletePickingExportBody
  ///
  /// In ja, this message translates to:
  /// **'{warehouse}から出庫し、国外へ送った分として在庫から除外します。この転送は受入なしで完了します。'**
  String transferCompletePickingExportBody(String warehouse);

  /// whRoleEdit
  ///
  /// In ja, this message translates to:
  /// **'国・役割'**
  String get whRoleEdit;

  /// whRoleSaved
  ///
  /// In ja, this message translates to:
  /// **'倉庫の国・役割を保存しました'**
  String get whRoleSaved;

  /// whRoleCountry
  ///
  /// In ja, this message translates to:
  /// **'国'**
  String get whRoleCountry;

  /// whRoleCountryCode
  ///
  /// In ja, this message translates to:
  /// **'国コード（2文字）'**
  String get whRoleCountryCode;

  /// whRoleReceivesCrossBorder
  ///
  /// In ja, this message translates to:
  /// **'国外からの転送を受け入れて在庫を持つ'**
  String get whRoleReceivesCrossBorder;

  /// whRoleReceivesCrossBorderHint
  ///
  /// In ja, this message translates to:
  /// **'オフのとき、他国の倉庫からこの倉庫への転送は出庫時点で在庫から除外されます。この倉庫から個別のお客さんへ出荷する場合はオンにします。'**
  String get whRoleReceivesCrossBorderHint;

  /// countryJP
  ///
  /// In ja, this message translates to:
  /// **'日本'**
  String get countryJP;

  /// countryCN
  ///
  /// In ja, this message translates to:
  /// **'中国'**
  String get countryCN;

  /// countryOther
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get countryOther;

  /// supplierNamesSection
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごとの呼び名'**
  String get supplierNamesSection;

  /// supplierNamesHint
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごとの商品名・品番を登録すると、その呼び名で検索でき、納品書の照合にも使われます。出荷伝票には自社の商品名が印字されます。'**
  String get supplierNamesHint;

  /// supplierNamesEmpty
  ///
  /// In ja, this message translates to:
  /// **'まだ登録がありません'**
  String get supplierNamesEmpty;

  /// supplierNameAdd
  ///
  /// In ja, this message translates to:
  /// **'呼び名を追加'**
  String get supplierNameAdd;

  /// supplierNameEdit
  ///
  /// In ja, this message translates to:
  /// **'呼び名を編集'**
  String get supplierNameEdit;

  /// supplierNameSaved
  ///
  /// In ja, this message translates to:
  /// **'呼び名を保存しました'**
  String get supplierNameSaved;

  /// supplierNameNoSuppliers
  ///
  /// In ja, this message translates to:
  /// **'先に取引先（仕入先）を登録してください'**
  String get supplierNameNoSuppliers;

  /// supplierNameSupplier
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get supplierNameSupplier;

  /// supplierNameName
  ///
  /// In ja, this message translates to:
  /// **'仕入先での商品名'**
  String get supplierNameName;

  /// supplierNameCode
  ///
  /// In ja, this message translates to:
  /// **'仕入先での品番（任意）'**
  String get supplierNameCode;

  /// supplierNameNote
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get supplierNameNote;

  /// supplierNameCodeLabel
  ///
  /// In ja, this message translates to:
  /// **'品番 {code}'**
  String supplierNameCodeLabel(String code);

  /// poLineSupplierName
  ///
  /// In ja, this message translates to:
  /// **'仕入先での呼び名：{name}'**
  String poLineSupplierName(String name);

  /// featVirtualStock
  ///
  /// In ja, this message translates to:
  /// **'国外の仮想在庫'**
  String get featVirtualStock;

  /// featVirtualStockDesc
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードごとに、出荷の記録と下流から知らせてもらった在庫数をまとめ、推定在庫と減り具合（月ごと・商品／メーカー別のグラフ）を見る。自社の在庫とは別'**
  String get featVirtualStockDesc;

  /// virtualTitle
  ///
  /// In ja, this message translates to:
  /// **'国外倉庫の仮想在庫'**
  String get virtualTitle;

  /// virtualExplain
  ///
  /// In ja, this message translates to:
  /// **'国外へ送った商品は実在庫からは除外されています。ここは日本からの出荷と手入力の実数による仮想の数で、引当や出荷には使われません。'**
  String get virtualExplain;

  /// virtualNoWarehouse
  ///
  /// In ja, this message translates to:
  /// **'国外の倉庫がありません'**
  String get virtualNoWarehouse;

  /// virtualNoWarehouseBody
  ///
  /// In ja, this message translates to:
  /// **'倉庫の「国・役割」で国を設定すると、ここに表示されます。'**
  String get virtualNoWarehouseBody;

  /// virtualWarehouse
  ///
  /// In ja, this message translates to:
  /// **'倉庫'**
  String get virtualWarehouse;

  /// virtualFromMonth
  ///
  /// In ja, this message translates to:
  /// **'開始月'**
  String get virtualFromMonth;

  /// virtualToMonth
  ///
  /// In ja, this message translates to:
  /// **'終了月'**
  String get virtualToMonth;

  /// virtualRangeTotal
  ///
  /// In ja, this message translates to:
  /// **'{from} 〜 {to} の合計'**
  String virtualRangeTotal(String from, String to);

  /// virtualByMonth
  ///
  /// In ja, this message translates to:
  /// **'月別'**
  String get virtualByMonth;

  /// virtualByProduct
  ///
  /// In ja, this message translates to:
  /// **'商品別'**
  String get virtualByProduct;

  /// virtualEmpty
  ///
  /// In ja, this message translates to:
  /// **'この期間の記録はありません'**
  String get virtualEmpty;

  /// virtualOpening
  ///
  /// In ja, this message translates to:
  /// **'期首'**
  String get virtualOpening;

  /// virtualArrived
  ///
  /// In ja, this message translates to:
  /// **'日本から'**
  String get virtualArrived;

  /// virtualAdjusted
  ///
  /// In ja, this message translates to:
  /// **'手動増減'**
  String get virtualAdjusted;

  /// virtualCountDiff
  ///
  /// In ja, this message translates to:
  /// **'実数との差'**
  String get virtualCountDiff;

  /// virtualClosing
  ///
  /// In ja, this message translates to:
  /// **'期末'**
  String get virtualClosing;

  /// virtualMonth
  ///
  /// In ja, this message translates to:
  /// **'月'**
  String get virtualMonth;

  /// virtualProductLine
  ///
  /// In ja, this message translates to:
  /// **'期首 {opening} ・日本から +{arrived} ・増減 {change}'**
  String virtualProductLine(int opening, int arrived, int change);

  /// virtualLastCount
  ///
  /// In ja, this message translates to:
  /// **'最終実数 {date}：{counted}'**
  String virtualLastCount(String date, int counted);

  /// virtualRecord
  ///
  /// In ja, this message translates to:
  /// **'実数・増減を入力'**
  String get virtualRecord;

  /// virtualRecorded
  ///
  /// In ja, this message translates to:
  /// **'記録しました'**
  String get virtualRecorded;

  /// virtualHistory
  ///
  /// In ja, this message translates to:
  /// **'記録の履歴'**
  String get virtualHistory;

  /// virtualBalanceThatDay
  ///
  /// In ja, this message translates to:
  /// **'その日の数 {balance}'**
  String virtualBalanceThatDay(int balance);

  /// virtualEntryExport
  ///
  /// In ja, this message translates to:
  /// **'日本から +{quantity}（{number}）'**
  String virtualEntryExport(int quantity, String number);

  /// virtualEntryCount
  ///
  /// In ja, this message translates to:
  /// **'実数 {counted}'**
  String virtualEntryCount(int counted);

  /// virtualEntryAdjust
  ///
  /// In ja, this message translates to:
  /// **'増減 {change}'**
  String virtualEntryAdjust(String change);

  /// virtualTypeCount
  ///
  /// In ja, this message translates to:
  /// **'実数'**
  String get virtualTypeCount;

  /// virtualTypeAdjust
  ///
  /// In ja, this message translates to:
  /// **'増減'**
  String get virtualTypeAdjust;

  /// virtualTypeCountHint
  ///
  /// In ja, this message translates to:
  /// **'その日に実際にあった数を入力します。以後の数はこの数から計算されます。'**
  String get virtualTypeCountHint;

  /// virtualTypeAdjustHint
  ///
  /// In ja, this message translates to:
  /// **'分かっている出庫や入庫を入力します。'**
  String get virtualTypeAdjustHint;

  /// virtualAdjustOut
  ///
  /// In ja, this message translates to:
  /// **'出庫（減）'**
  String get virtualAdjustOut;

  /// virtualAdjustIn
  ///
  /// In ja, this message translates to:
  /// **'入庫（増）'**
  String get virtualAdjustIn;

  /// virtualCountedQuantity
  ///
  /// In ja, this message translates to:
  /// **'実数'**
  String get virtualCountedQuantity;

  /// virtualAdjustQuantity
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get virtualAdjustQuantity;

  /// virtualDate
  ///
  /// In ja, this message translates to:
  /// **'日付'**
  String get virtualDate;

  /// virtualNote
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get virtualNote;

  /// chartStockTitle
  ///
  /// In ja, this message translates to:
  /// **'商品在庫の内訳'**
  String get chartStockTitle;

  /// chartByWarehouse
  ///
  /// In ja, this message translates to:
  /// **'倉庫別'**
  String get chartByWarehouse;

  /// chartByState
  ///
  /// In ja, this message translates to:
  /// **'状態別'**
  String get chartByState;

  /// chartShowTable
  ///
  /// In ja, this message translates to:
  /// **'表で見る'**
  String get chartShowTable;

  /// chartShowChart
  ///
  /// In ja, this message translates to:
  /// **'グラフで見る'**
  String get chartShowChart;

  /// chartEmpty
  ///
  /// In ja, this message translates to:
  /// **'在庫のある商品はまだありません'**
  String get chartEmpty;

  /// Dashboard stock chart: stock under JANs with no product record is left out of the bars (0094)
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー未登録のJAN {jans} 件（計 {units} 個）はグラフに含まれていません'**
  String chartUnregisteredNote(int jans, String units);

  /// Dashboard stock chart: opens the unregistered-JAN list
  ///
  /// In ja, this message translates to:
  /// **'登録する'**
  String get chartUnregisteredAction;

  /// chartTopOf
  ///
  /// In ja, this message translates to:
  /// **'在庫の多い上位 {shown} 商品（全 {total} 商品）'**
  String chartTopOf(int shown, int total);

  /// chartFree
  ///
  /// In ja, this message translates to:
  /// **'空き'**
  String get chartFree;

  /// chartReserved
  ///
  /// In ja, this message translates to:
  /// **'引当済'**
  String get chartReserved;

  /// chartUnusable
  ///
  /// In ja, this message translates to:
  /// **'使用不可（保留・検品待ち）'**
  String get chartUnusable;

  /// chartVirtualAbroad
  ///
  /// In ja, this message translates to:
  /// **'国外（仮想）'**
  String get chartVirtualAbroad;

  /// chartWarehouseVirtual
  ///
  /// In ja, this message translates to:
  /// **'{name}（仮想）'**
  String chartWarehouseVirtual(String name);

  /// chartOther
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get chartOther;

  /// chartProduct
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get chartProduct;

  /// chartTotal
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get chartTotal;

  /// recentPoTitle
  ///
  /// In ja, this message translates to:
  /// **'直近の発注'**
  String get recentPoTitle;

  /// recentPoEmpty
  ///
  /// In ja, this message translates to:
  /// **'発注はまだありません'**
  String get recentPoEmpty;

  /// recentPoDestination
  ///
  /// In ja, this message translates to:
  /// **'宛先 {warehouse}{country}'**
  String recentPoDestination(String warehouse, String country);

  /// recentPoExpected
  ///
  /// In ja, this message translates to:
  /// **'納期 {date}'**
  String recentPoExpected(String date);

  /// recentPoReceived
  ///
  /// In ja, this message translates to:
  /// **'入荷 {received} / {ordered}'**
  String recentPoReceived(String received, String ordered);

  /// recentPoOpenAll
  ///
  /// In ja, this message translates to:
  /// **'発注一覧へ'**
  String get recentPoOpenAll;

  /// whTotalsCountry
  ///
  /// In ja, this message translates to:
  /// **'合計（{country}）'**
  String whTotalsCountry(String country);

  /// chartTopOfCountry
  ///
  /// In ja, this message translates to:
  /// **'{country}：在庫の多い上位 {shown} 商品（全 {total} 商品）'**
  String chartTopOfCountry(String country, int shown, int total);

  /// dashOverviewCountry
  ///
  /// In ja, this message translates to:
  /// **'概要（{country}）'**
  String dashOverviewCountry(String country);

  /// Held stock / disposition (0098): heldStatusQcPending
  ///
  /// In ja, this message translates to:
  /// **'検品待ち'**
  String get heldStatusQcPending;

  /// Held stock / disposition (0098): heldStatusHold
  ///
  /// In ja, this message translates to:
  /// **'保留'**
  String get heldStatusHold;

  /// Held stock / disposition (0098): heldStatusQuarantine
  ///
  /// In ja, this message translates to:
  /// **'隔離'**
  String get heldStatusQuarantine;

  /// Held stock / disposition (0098): heldStatusDamaged
  ///
  /// In ja, this message translates to:
  /// **'破損'**
  String get heldStatusDamaged;

  /// Held stock / disposition (0098): heldStatusExpired
  ///
  /// In ja, this message translates to:
  /// **'期限切れ'**
  String get heldStatusExpired;

  /// Held stock / disposition (0098): heldStatusBlocked
  ///
  /// In ja, this message translates to:
  /// **'出荷停止'**
  String get heldStatusBlocked;

  /// Held stock / disposition (0098): heldAwaitsInspection
  ///
  /// In ja, this message translates to:
  /// **'検品で合否を決めます'**
  String get heldAwaitsInspection;

  /// Held stock / disposition (0098): heldDispose
  ///
  /// In ja, this message translates to:
  /// **'処理'**
  String get heldDispose;

  /// Held stock / disposition (0098): dispTitle
  ///
  /// In ja, this message translates to:
  /// **'{name} の処理'**
  String dispTitle(String name);

  /// Held stock / disposition (0098): dispQuantity
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get dispQuantity;

  /// Held stock / disposition (0098): dispMax
  ///
  /// In ja, this message translates to:
  /// **'最大 {qty} 点'**
  String dispMax(int qty);

  /// Held stock / disposition (0098): dispRelease
  ///
  /// In ja, this message translates to:
  /// **'良品に戻す'**
  String get dispRelease;

  /// Held stock / disposition (0098): dispHold
  ///
  /// In ja, this message translates to:
  /// **'保留にする'**
  String get dispHold;

  /// Held stock / disposition (0098): dispQuarantine
  ///
  /// In ja, this message translates to:
  /// **'隔離する'**
  String get dispQuarantine;

  /// Held stock / disposition (0098): dispDamaged
  ///
  /// In ja, this message translates to:
  /// **'破損にする'**
  String get dispDamaged;

  /// Held stock / disposition (0098): dispScrap
  ///
  /// In ja, this message translates to:
  /// **'廃棄する'**
  String get dispScrap;

  /// Held stock / disposition (0098): dispReturn
  ///
  /// In ja, this message translates to:
  /// **'仕入先へ返品'**
  String get dispReturn;

  /// Held stock / disposition (0098): dispReason
  ///
  /// In ja, this message translates to:
  /// **'理由・返品番号など'**
  String get dispReason;

  /// Held stock / disposition (0098): dispReasonRequired
  ///
  /// In ja, this message translates to:
  /// **'廃棄・返品には理由が必要です'**
  String get dispReasonRequired;

  /// Held stock / disposition (0098): dispOverMax
  ///
  /// In ja, this message translates to:
  /// **'{qty} 点までです'**
  String dispOverMax(int qty);

  /// Held stock / disposition (0098): dispConfirm
  ///
  /// In ja, this message translates to:
  /// **'実行'**
  String get dispConfirm;

  /// Held stock / disposition (0098): dispDone
  ///
  /// In ja, this message translates to:
  /// **'{qty} 点を処理しました'**
  String dispDone(int qty);

  /// Held stock / disposition (0098): mvScrap
  ///
  /// In ja, this message translates to:
  /// **'廃棄'**
  String get mvScrap;

  /// Held stock / disposition (0098): mvReturnToSupplier
  ///
  /// In ja, this message translates to:
  /// **'仕入先返品'**
  String get mvReturnToSupplier;

  /// Bulk inspection / arrival date (0099): bulkQcTitle
  ///
  /// In ja, this message translates to:
  /// **'一括検品'**
  String get bulkQcTitle;

  /// Bulk inspection / arrival date (0099): bulkQcGroupDate
  ///
  /// In ja, this message translates to:
  /// **'入荷日'**
  String get bulkQcGroupDate;

  /// Bulk inspection / arrival date (0099): bulkQcGroupPo
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get bulkQcGroupPo;

  /// Bulk inspection / arrival date (0099): bulkQcAllDates
  ///
  /// In ja, this message translates to:
  /// **'すべての入荷日'**
  String get bulkQcAllDates;

  /// Bulk inspection / arrival date (0099): bulkQcAllPos
  ///
  /// In ja, this message translates to:
  /// **'すべての発注'**
  String get bulkQcAllPos;

  /// Bulk inspection / arrival date (0099): bulkQcNoPo
  ///
  /// In ja, this message translates to:
  /// **'発注なし'**
  String get bulkQcNoPo;

  /// Bulk inspection / arrival date (0099): bulkQcProductFilter
  ///
  /// In ja, this message translates to:
  /// **'商品：{name}'**
  String bulkQcProductFilter(String name);

  /// Bulk inspection / arrival date (0099): bulkQcScanHint
  ///
  /// In ja, this message translates to:
  /// **'JANを読み込んで商品で絞り込み'**
  String get bulkQcScanHint;

  /// Bulk inspection / arrival date (0099): bulkQcNoMatch
  ///
  /// In ja, this message translates to:
  /// **'このJANの検品待ちはありません'**
  String get bulkQcNoMatch;

  /// Bulk inspection / arrival date (0099): bulkQcSelectAll
  ///
  /// In ja, this message translates to:
  /// **'すべて選択'**
  String get bulkQcSelectAll;

  /// Bulk inspection / arrival date (0099): bulkQcSelectNone
  ///
  /// In ja, this message translates to:
  /// **'選択解除'**
  String get bulkQcSelectNone;

  /// Bulk inspection / arrival date (0099): bulkQcSummary
  ///
  /// In ja, this message translates to:
  /// **'選択 {lines} 行・計 {units} 点'**
  String bulkQcSummary(int lines, int units);

  /// Bulk inspection / arrival date (0099): bulkQcPass
  ///
  /// In ja, this message translates to:
  /// **'選択した分を良品として検品完了'**
  String get bulkQcPass;

  /// Bulk inspection / arrival date (0099): bulkQcConfirmTitle
  ///
  /// In ja, this message translates to:
  /// **'良品として検品完了しますか？'**
  String get bulkQcConfirmTitle;

  /// Bulk inspection / arrival date (0099): bulkQcConfirmBody
  ///
  /// In ja, this message translates to:
  /// **'{lines} 行・計 {units} 点を良品として確定し、すぐに出荷できる在庫にします。選択しなかった行は検品待ちのまま残ります。'**
  String bulkQcConfirmBody(int lines, int units);

  /// Bulk inspection / arrival date (0099): bulkQcDone
  ///
  /// In ja, this message translates to:
  /// **'{lines} 行（{units} 点）を良品として確定しました'**
  String bulkQcDone(int lines, int units);

  /// Bulk inspection / arrival date (0099): bulkQcEmpty
  ///
  /// In ja, this message translates to:
  /// **'検品待ちの行はありません'**
  String get bulkQcEmpty;

  /// Bulk inspection / arrival date (0099): bulkQcEmptyBody
  ///
  /// In ja, this message translates to:
  /// **'検品が必要な商品を入荷すると、ここに並びます。'**
  String get bulkQcEmptyBody;

  /// Bulk inspection / arrival date (0099): bulkQcArrived
  ///
  /// In ja, this message translates to:
  /// **'入荷 {date}'**
  String bulkQcArrived(String date);

  /// Bulk inspection / arrival date (0099): bulkQcRecordedBadge
  ///
  /// In ja, this message translates to:
  /// **'記録あり'**
  String get bulkQcRecordedBadge;

  /// Bulk inspection / arrival date (0099): qcPassAll
  ///
  /// In ja, this message translates to:
  /// **'全数良品'**
  String get qcPassAll;

  /// Bulk inspection / arrival date (0099): qcPassAllDone
  ///
  /// In ja, this message translates to:
  /// **'{units} 点を良品として確定しました'**
  String qcPassAllDone(int units);

  /// Bulk inspection / arrival date (0099): qcFinalBadge
  ///
  /// In ja, this message translates to:
  /// **'確定済'**
  String get qcFinalBadge;

  /// Bulk inspection / arrival date (0099): qcScanHint
  ///
  /// In ja, this message translates to:
  /// **'JANを読み込むとその商品の行を検品できます'**
  String get qcScanHint;

  /// Bulk inspection / arrival date (0099): qcScanNotInInspection
  ///
  /// In ja, this message translates to:
  /// **'この検品に含まれないJANです'**
  String get qcScanNotInInspection;

  /// Bulk inspection / arrival date (0099): qcScanPrompt
  ///
  /// In ja, this message translates to:
  /// **'{name}：{units} 点'**
  String qcScanPrompt(String name, int units);

  /// Bulk inspection / arrival date (0099): qcScanRecordEach
  ///
  /// In ja, this message translates to:
  /// **'個別に記録'**
  String get qcScanRecordEach;

  /// Bulk inspection / arrival date (0099): receiptArrivedOn
  ///
  /// In ja, this message translates to:
  /// **'入荷日 {date}'**
  String receiptArrivedOn(String date);

  /// Bulk inspection / arrival date (0099): receiptArrivedOnEdit
  ///
  /// In ja, this message translates to:
  /// **'入荷日を変更'**
  String get receiptArrivedOnEdit;

  /// Bulk inspection / arrival date (0099): receiptArrivedOnSaved
  ///
  /// In ja, this message translates to:
  /// **'入荷日を {date} にしました'**
  String receiptArrivedOnSaved(String date);

  /// Home menu: bulk inspection (0099)
  ///
  /// In ja, this message translates to:
  /// **'一括検品'**
  String get featBulkInspection;

  /// Home menu: bulk inspection description
  ///
  /// In ja, this message translates to:
  /// **'入荷日・発注・商品で絞り込み、まとめて良品として検品完了'**
  String get featBulkInspectionDesc;

  /// Inspection count check (0100): qcCountMatch
  ///
  /// In ja, this message translates to:
  /// **'数量一致'**
  String get qcCountMatch;

  /// Inspection count check (0100): qcCountShort
  ///
  /// In ja, this message translates to:
  /// **'不足 {n}'**
  String qcCountShort(int n);

  /// Inspection count check (0100): qcCountOver
  ///
  /// In ja, this message translates to:
  /// **'過剰 {n}'**
  String qcCountOver(int n);

  /// Inspection count check (0100): qcCountNone
  ///
  /// In ja, this message translates to:
  /// **'未カウント'**
  String get qcCountNone;

  /// Inspection count check (0100): qcCountLine
  ///
  /// In ja, this message translates to:
  /// **'検品数 {counted} / 入荷 {received}'**
  String qcCountLine(int counted, int received);

  /// Inspection count check (0100): qcEnterCount
  ///
  /// In ja, this message translates to:
  /// **'数量を入力'**
  String get qcEnterCount;

  /// Inspection count check (0100): qcEnterCountTitle
  ///
  /// In ja, this message translates to:
  /// **'{name} の検品数'**
  String qcEnterCountTitle(String name);

  /// Inspection count check (0100): qcScanCounted
  ///
  /// In ja, this message translates to:
  /// **'{name}：{counted} / {received}'**
  String qcScanCounted(String name, int counted, int received);

  /// Inspection count check (0100): qcScanCountMatched
  ///
  /// In ja, this message translates to:
  /// **'{name} の数量が一致しました（{n} 点）'**
  String qcScanCountMatched(String name, int n);

  /// Inspection count check (0100): qcWrongItemTitle
  ///
  /// In ja, this message translates to:
  /// **'この入荷にない商品です'**
  String get qcWrongItemTitle;

  /// Inspection count check (0100): qcWrongItemBody
  ///
  /// In ja, this message translates to:
  /// **'JAN {jan} は今回の入荷に含まれていません。誤品として記録しますか？'**
  String qcWrongItemBody(String jan);

  /// Inspection count check (0100): qcWrongItemRecord
  ///
  /// In ja, this message translates to:
  /// **'誤品として記録'**
  String get qcWrongItemRecord;

  /// Inspection count check (0100): qcWrongItemDone
  ///
  /// In ja, this message translates to:
  /// **'誤品として記録しました'**
  String get qcWrongItemDone;

  /// Inspection count check (0100): qcMatchedSummary
  ///
  /// In ja, this message translates to:
  /// **'数量一致 {matched} / {total} 行'**
  String qcMatchedSummary(int matched, int total);

  /// Inspection count check (0100): qcCompleteDefaultTitle
  ///
  /// In ja, this message translates to:
  /// **'未チェックの行があります'**
  String get qcCompleteDefaultTitle;

  /// Inspection count check (0100): qcCompleteDefaultBody
  ///
  /// In ja, this message translates to:
  /// **'未チェックの {n} 行は良品として完了します。数量を数えた行は、数えた数で確定します。'**
  String qcCompleteDefaultBody(int n);

  /// Inspection count check (0100): qcCompleteConfirm
  ///
  /// In ja, this message translates to:
  /// **'完了する'**
  String get qcCompleteConfirm;

  /// Inspection count check (0100): qcEffectCountShort
  ///
  /// In ja, this message translates to:
  /// **'数えられなかった {n} 点を保留に移しました'**
  String qcEffectCountShort(int n);

  /// Inspection counting by carton / delivery note (0101): qcScanPieceMode
  ///
  /// In ja, this message translates to:
  /// **'スキャンで1個ずつ数える'**
  String get qcScanPieceMode;

  /// Inspection counting by carton / delivery note (0101): qcScanPieceOn
  ///
  /// In ja, this message translates to:
  /// **'スキャン1回で1個数えます'**
  String get qcScanPieceOn;

  /// Inspection counting by carton / delivery note (0101): qcScanPieceOff
  ///
  /// In ja, this message translates to:
  /// **'スキャンで商品を選び、数量を入力します'**
  String get qcScanPieceOff;

  /// Inspection counting by carton / delivery note (0101): qcReadNote
  ///
  /// In ja, this message translates to:
  /// **'納品書を読み取る'**
  String get qcReadNote;

  /// Inspection counting by carton / delivery note (0101): qcNoteApplied
  ///
  /// In ja, this message translates to:
  /// **'納品書の {matched} 行を検品に反映しました'**
  String qcNoteApplied(int matched);

  /// Inspection counting by carton / delivery note (0101): qcNoteNone
  ///
  /// In ja, this message translates to:
  /// **'納品書から明細を読み取れませんでした'**
  String get qcNoteNone;

  /// Inspection counting by carton / delivery note (0101): qcNoteUnmatchedTitle
  ///
  /// In ja, this message translates to:
  /// **'照合できなかった納品書の行'**
  String get qcNoteUnmatchedTitle;

  /// Inspection counting by carton / delivery note (0101): qcNoteUnmatchedBody
  ///
  /// In ja, this message translates to:
  /// **'次の行は今回の入荷の商品と一致しませんでした。品違いなら誤品として記録してください。'**
  String get qcNoteUnmatchedBody;

  /// Inspection counting by carton / delivery note (0101): qcNoteQuantity
  ///
  /// In ja, this message translates to:
  /// **'納品書 {n}'**
  String qcNoteQuantity(int n);

  /// Inspection counting by carton / delivery note (0101): qcCountRemaining
  ///
  /// In ja, this message translates to:
  /// **'残り {n}'**
  String qcCountRemaining(int n);

  /// Inspection counting by carton / delivery note (0101): qcCountModeAdd
  ///
  /// In ja, this message translates to:
  /// **'追加する'**
  String get qcCountModeAdd;

  /// Inspection counting by carton / delivery note (0101): qcCountModeSet
  ///
  /// In ja, this message translates to:
  /// **'合計を直す'**
  String get qcCountModeSet;

  /// Inspection counting by carton / delivery note (0101): qcCountSoFar
  ///
  /// In ja, this message translates to:
  /// **'これまで {counted} / 入荷 {received}'**
  String qcCountSoFar(int counted, int received);

  /// Inspection counting by carton / delivery note (0101): qcCountAddHint
  ///
  /// In ja, this message translates to:
  /// **'今回数えた数（箱の入数など）'**
  String get qcCountAddHint;

  /// Inspection counting by carton / delivery note (0101): qcCountSetHint
  ///
  /// In ja, this message translates to:
  /// **'数えた合計'**
  String get qcCountSetHint;

  /// Inspection counting by carton / delivery note (0101): qcTick
  ///
  /// In ja, this message translates to:
  /// **'品と数を確認'**
  String get qcTick;

  /// Role dashboards (0102): partnerCountry
  ///
  /// In ja, this message translates to:
  /// **'国'**
  String get partnerCountry;

  /// Role dashboards (0102): dashViewOverview
  ///
  /// In ja, this message translates to:
  /// **'概要'**
  String get dashViewOverview;

  /// Role dashboards (0102): dashViewInspection
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get dashViewInspection;

  /// Role dashboards (0102): dashViewPurchasing
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get dashViewPurchasing;

  /// Role dashboards (0102): dashViewSales
  ///
  /// In ja, this message translates to:
  /// **'受注'**
  String get dashViewSales;

  /// Role dashboards (0102): dashAwaitingInspection
  ///
  /// In ja, this message translates to:
  /// **'検品待ち'**
  String get dashAwaitingInspection;

  /// Role dashboards (0102): dashAwaitingBody
  ///
  /// In ja, this message translates to:
  /// **'{inspections}件・{lines}行・{units}個'**
  String dashAwaitingBody(int inspections, int lines, int units);

  /// Role dashboards (0102): dashAwaitingNone
  ///
  /// In ja, this message translates to:
  /// **'検品待ちはありません'**
  String get dashAwaitingNone;

  /// Role dashboards (0102): dashOpenInspections
  ///
  /// In ja, this message translates to:
  /// **'検品一覧'**
  String get dashOpenInspections;

  /// Role dashboards (0102): dashBulkInspection
  ///
  /// In ja, this message translates to:
  /// **'一括検品'**
  String get dashBulkInspection;

  /// Role dashboards (0102): dashIncomingTitle
  ///
  /// In ja, this message translates to:
  /// **'入荷予定'**
  String get dashIncomingTitle;

  /// Role dashboards (0102): dashIncomingEmpty
  ///
  /// In ja, this message translates to:
  /// **'入荷予定はありません'**
  String get dashIncomingEmpty;

  /// Role dashboards (0102): dashDayToday
  ///
  /// In ja, this message translates to:
  /// **'今日'**
  String get dashDayToday;

  /// Role dashboards (0102): dashDayTomorrow
  ///
  /// In ja, this message translates to:
  /// **'明日'**
  String get dashDayTomorrow;

  /// Role dashboards (0102): dashDayOverdue
  ///
  /// In ja, this message translates to:
  /// **'予定日を過ぎたもの'**
  String get dashDayOverdue;

  /// Role dashboards (0102): dashDayNone
  ///
  /// In ja, this message translates to:
  /// **'日付未定'**
  String get dashDayNone;

  /// Role dashboards (0102): dashManualBadge
  ///
  /// In ja, this message translates to:
  /// **'手動'**
  String get dashManualBadge;

  /// Role dashboards (0102): dashPlanSummary
  ///
  /// In ja, this message translates to:
  /// **'{lines}品目・{units}個'**
  String dashPlanSummary(int lines, int units);

  /// Role dashboards (0102): dashMoreLines
  ///
  /// In ja, this message translates to:
  /// **'ほか{count}品目'**
  String dashMoreLines(int count);

  /// Role dashboards (0102): dashUnplannedTitle
  ///
  /// In ja, this message translates to:
  /// **'出荷表のない発注'**
  String get dashUnplannedTitle;

  /// Role dashboards (0102): dashUnplannedBody
  ///
  /// In ja, this message translates to:
  /// **'仕入先から出荷表が届いていない承認済みの発注です。手動で入荷リストを作れます。'**
  String get dashUnplannedBody;

  /// Role dashboards (0102): dashCreateManualList
  ///
  /// In ja, this message translates to:
  /// **'手動で入荷リストを作成'**
  String get dashCreateManualList;

  /// Role dashboards (0102): manualListTitle
  ///
  /// In ja, this message translates to:
  /// **'入荷リストを手動作成'**
  String get manualListTitle;

  /// Role dashboards (0102): manualListSupplier
  ///
  /// In ja, this message translates to:
  /// **'仕入先名（任意）'**
  String get manualListSupplier;

  /// Role dashboards (0102): manualListExpected
  ///
  /// In ja, this message translates to:
  /// **'入荷予定日'**
  String get manualListExpected;

  /// Role dashboards (0102): manualListNoDate
  ///
  /// In ja, this message translates to:
  /// **'未定'**
  String get manualListNoDate;

  /// Role dashboards (0102): manualListScanHint
  ///
  /// In ja, this message translates to:
  /// **'JANをスキャンまたは入力'**
  String get manualListScanHint;

  /// Role dashboards (0102): manualListQuantity
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get manualListQuantity;

  /// Role dashboards (0102): manualListEmpty
  ///
  /// In ja, this message translates to:
  /// **'入荷する商品のJANをスキャンして追加してください'**
  String get manualListEmpty;

  /// Role dashboards (0102): manualListSave
  ///
  /// In ja, this message translates to:
  /// **'リストを作成'**
  String get manualListSave;

  /// Role dashboards (0102): manualListCreated
  ///
  /// In ja, this message translates to:
  /// **'入荷リスト {number} を作成しました'**
  String manualListCreated(String number);

  /// Role dashboards (0102): manualListNoWarehouse
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選択してから作成してください'**
  String get manualListNoWarehouse;

  /// Role dashboards (0102): manualListBadJan
  ///
  /// In ja, this message translates to:
  /// **'JANは数字8桁または13桁です'**
  String get manualListBadJan;

  /// Role dashboards (0102): dashStockUsable
  ///
  /// In ja, this message translates to:
  /// **'良品'**
  String get dashStockUsable;

  /// Role dashboards (0102): dashStockQcPending
  ///
  /// In ja, this message translates to:
  /// **'検品待ち'**
  String get dashStockQcPending;

  /// Role dashboards (0102): dashStockHeld
  ///
  /// In ja, this message translates to:
  /// **'保留'**
  String get dashStockHeld;

  /// Role dashboards (0102): dashStockReserved
  ///
  /// In ja, this message translates to:
  /// **'引当'**
  String get dashStockReserved;

  /// Role dashboards (0102): dashStockIncoming
  ///
  /// In ja, this message translates to:
  /// **'入荷予定'**
  String get dashStockIncoming;

  /// Role dashboards (0102): dashStockShortfall
  ///
  /// In ja, this message translates to:
  /// **'不足'**
  String get dashStockShortfall;

  /// Role dashboards (0102): dashStockNext
  ///
  /// In ja, this message translates to:
  /// **'次回 {date}'**
  String dashStockNext(String date);

  /// Role dashboards (0102): dashStockSearch
  ///
  /// In ja, this message translates to:
  /// **'商品名・JANで検索'**
  String get dashStockSearch;

  /// Role dashboards (0102): dashStockEmpty
  ///
  /// In ja, this message translates to:
  /// **'該当する商品はありません'**
  String get dashStockEmpty;

  /// Role dashboards (0102): dashStockProducts
  ///
  /// In ja, this message translates to:
  /// **'{count}商品'**
  String dashStockProducts(int count);

  /// Role dashboards (0102): dashOpenDemand
  ///
  /// In ja, this message translates to:
  /// **'受注残・発注を開く'**
  String get dashOpenDemand;

  /// Role dashboards (0102): dashSalesUnits
  ///
  /// In ja, this message translates to:
  /// **'直近{months}か月の受注数'**
  String dashSalesUnits(int months);

  /// Role dashboards (0102): dashSalesVsLastYear
  ///
  /// In ja, this message translates to:
  /// **'前年比 {pct}'**
  String dashSalesVsLastYear(String pct);

  /// Role dashboards (0102): dashSalesNoCompare
  ///
  /// In ja, this message translates to:
  /// **'前年のデータなし'**
  String get dashSalesNoCompare;

  /// Role dashboards (0102): dashSalesOrders
  ///
  /// In ja, this message translates to:
  /// **'受注件数'**
  String get dashSalesOrders;

  /// Role dashboards (0102): dashSalesMonthly
  ///
  /// In ja, this message translates to:
  /// **'月別の受注数'**
  String get dashSalesMonthly;

  /// Role dashboards (0102): dashSalesThisYear
  ///
  /// In ja, this message translates to:
  /// **'今年'**
  String get dashSalesThisYear;

  /// Role dashboards (0102): dashSalesLastYear
  ///
  /// In ja, this message translates to:
  /// **'前年'**
  String get dashSalesLastYear;

  /// Role dashboards (0102): dashSalesTop
  ///
  /// In ja, this message translates to:
  /// **'よく注文される商品'**
  String get dashSalesTop;

  /// Role dashboards (0102): dashSalesToPurchase
  ///
  /// In ja, this message translates to:
  /// **'これから発注が必要な商品'**
  String get dashSalesToPurchase;

  /// Role dashboards (0102): dashSalesToPurchaseEmpty
  ///
  /// In ja, this message translates to:
  /// **'発注が必要な商品はありません'**
  String get dashSalesToPurchaseEmpty;

  /// Role dashboards (0102): dashSalesAllCountries
  ///
  /// In ja, this message translates to:
  /// **'すべての国'**
  String get dashSalesAllCountries;

  /// Role dashboards (0102): dashSalesEmpty
  ///
  /// In ja, this message translates to:
  /// **'この期間の受注はありません'**
  String get dashSalesEmpty;

  /// Role dashboards (0102): dashBackordered
  ///
  /// In ja, this message translates to:
  /// **'受注残'**
  String get dashBackordered;

  /// Role dashboards (0102): dashUnitsCount
  ///
  /// In ja, this message translates to:
  /// **'{count}個'**
  String dashUnitsCount(int count);

  /// Supplier notation / warehouse inspection (0103-0104): productMaker
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get productMaker;

  /// Supplier notation / warehouse inspection (0103-0104): productInspectionByWarehouse
  ///
  /// In ja, this message translates to:
  /// **'入荷検品の要否は倉庫ごとの設定（倉庫画面の「検品方式」）に従います。'**
  String get productInspectionByWarehouse;

  /// Supplier notation / warehouse inspection (0103-0104): supplierNameJan
  ///
  /// In ja, this message translates to:
  /// **'仕入先でのJAN表記（任意）'**
  String get supplierNameJan;

  /// Supplier notation / warehouse inspection (0103-0104): supplierNameMaker
  ///
  /// In ja, this message translates to:
  /// **'仕入先でのメーカー表記（任意）'**
  String get supplierNameMaker;

  /// Supplier notation / warehouse inspection (0103-0104): qcUnconvertedBlock
  ///
  /// In ja, this message translates to:
  /// **'自社商品に変換していない行が{count}行あります。各行の「自社商品に変換」から変換してください。'**
  String qcUnconvertedBlock(int count);

  /// Supplier notation / warehouse inspection (0103-0104): qcSampleDone
  ///
  /// In ja, this message translates to:
  /// **'{name}：抜き取りが済み、この行を合格にしました'**
  String qcSampleDone(String name);

  /// Supplier notation / warehouse inspection (0103-0104): qcSampleProgress
  ///
  /// In ja, this message translates to:
  /// **'{name}：抜き取り {done}/{target}'**
  String qcSampleProgress(String name, int done, int target);

  /// Supplier notation / warehouse inspection (0103-0104): qcConverted
  ///
  /// In ja, this message translates to:
  /// **'「{name}」に変換しました'**
  String qcConverted(String name);

  /// Supplier notation / warehouse inspection (0103-0104): qcSamplingBadge
  ///
  /// In ja, this message translates to:
  /// **'抜き取り検品（{percent}%・最低{min}個）'**
  String qcSamplingBadge(int percent, int min);

  /// Supplier notation / warehouse inspection (0103-0104): qcUnconvertedCount
  ///
  /// In ja, this message translates to:
  /// **'未変換 {count}行'**
  String qcUnconvertedCount(int count);

  /// Supplier notation / warehouse inspection (0103-0104): qcOwnSku
  ///
  /// In ja, this message translates to:
  /// **'品番 {code}'**
  String qcOwnSku(String code);

  /// Supplier notation / warehouse inspection (0103-0104): qcSupplierNotation
  ///
  /// In ja, this message translates to:
  /// **'仕入先表記：{text}'**
  String qcSupplierNotation(String text);

  /// Supplier notation / warehouse inspection (0103-0104): qcUnconverted
  ///
  /// In ja, this message translates to:
  /// **'未変換'**
  String get qcUnconverted;

  /// Supplier notation / warehouse inspection (0103-0104): qcSampleState
  ///
  /// In ja, this message translates to:
  /// **'抜き取り {done}/{target}'**
  String qcSampleState(int done, int target);

  /// Supplier notation / warehouse inspection (0103-0104): qcConvert
  ///
  /// In ja, this message translates to:
  /// **'自社商品に変換'**
  String get qcConvert;

  /// Supplier notation / warehouse inspection (0103-0104): qcConvertChange
  ///
  /// In ja, this message translates to:
  /// **'変換先を変更'**
  String get qcConvertChange;

  /// Supplier notation / warehouse inspection (0103-0104): qcSampleAdd
  ///
  /// In ja, this message translates to:
  /// **'抜き取り +1'**
  String get qcSampleAdd;

  /// Supplier notation / warehouse inspection (0103-0104): qcConvertTitle
  ///
  /// In ja, this message translates to:
  /// **'自社商品に変換'**
  String get qcConvertTitle;

  /// Supplier notation / warehouse inspection (0103-0104): qcConvertSearch
  ///
  /// In ja, this message translates to:
  /// **'自社の商品名・JAN・品番・メーカーで検索'**
  String get qcConvertSearch;

  /// Supplier notation / warehouse inspection (0103-0104): qcConvertRemember
  ///
  /// In ja, this message translates to:
  /// **'この仕入先の表記を記憶し、次回から自動で変換する'**
  String get qcConvertRemember;

  /// Supplier notation / warehouse inspection (0103-0104): qcConvertNone
  ///
  /// In ja, this message translates to:
  /// **'該当する商品がありません'**
  String get qcConvertNone;

  /// Supplier notation / warehouse inspection (0103-0104): qcErrorUnconverted
  ///
  /// In ja, this message translates to:
  /// **'自社商品に変換していない行は合格にできません。先に「自社商品に変換」してください。'**
  String get qcErrorUnconverted;

  /// Supplier notation / warehouse inspection (0103-0104): qcErrorNotSampling
  ///
  /// In ja, this message translates to:
  /// **'この検品は抜き取り検品ではありません'**
  String get qcErrorNotSampling;

  /// Supplier notation / warehouse inspection (0103-0104): qcErrorNoJan
  ///
  /// In ja, this message translates to:
  /// **'変換先の商品にJANが登録されていません'**
  String get qcErrorNoJan;

  /// Supplier notation / warehouse inspection (0103-0104): qcErrorSerialConvert
  ///
  /// In ja, this message translates to:
  /// **'シリアル管理の行は変換できません。入荷を取り消して受け直してください'**
  String get qcErrorSerialConvert;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionEdit
  ///
  /// In ja, this message translates to:
  /// **'検品方式'**
  String get whInspectionEdit;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionFull
  ///
  /// In ja, this message translates to:
  /// **'全数検品'**
  String get whInspectionFull;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionSampleShort
  ///
  /// In ja, this message translates to:
  /// **'抜き取り {percent}%（最低{min}）'**
  String whInspectionSampleShort(int percent, int min);

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionNone
  ///
  /// In ja, this message translates to:
  /// **'検品不要（仕入のみ）'**
  String get whInspectionNone;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionSaved
  ///
  /// In ja, this message translates to:
  /// **'検品方式を保存しました'**
  String get whInspectionSaved;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionTitle
  ///
  /// In ja, this message translates to:
  /// **'{name} の検品方式'**
  String whInspectionTitle(String name);

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionFullBody
  ///
  /// In ja, this message translates to:
  /// **'仕入先からの入荷はすべて検品待ちになり、検品が終わるまで出荷できません。'**
  String get whInspectionFullBody;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionSample
  ///
  /// In ja, this message translates to:
  /// **'抜き取り検品'**
  String get whInspectionSample;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionSampleBody
  ///
  /// In ja, this message translates to:
  /// **'検品待ちになりますが、各行の一部だけを確認します。抜き取り分が済むとその行は合格になります。'**
  String get whInspectionSampleBody;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionSamplePercent
  ///
  /// In ja, this message translates to:
  /// **'抜き取り率'**
  String get whInspectionSamplePercent;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionSampleMin
  ///
  /// In ja, this message translates to:
  /// **'最低個数'**
  String get whInspectionSampleMin;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionNoneBody
  ///
  /// In ja, this message translates to:
  /// **'検品をこのシステムの外（外部に依頼するなど）で行う倉庫向けです。入荷した品はそのまま使える在庫になります。'**
  String get whInspectionNoneBody;

  /// Supplier notation / warehouse inspection (0103-0104): whInspectionApplies
  ///
  /// In ja, this message translates to:
  /// **'仕入先からの入荷に適用されます。倉庫間の移動には影響しません。'**
  String get whInspectionApplies;

  /// Notation dialects / training (0105-0106): productMakerRequired
  ///
  /// In ja, this message translates to:
  /// **'メーカーを入力してください（商品には必ずメーカーが必要です）'**
  String get productMakerRequired;

  /// Notation dialects / training (0105-0106): productPickerTitle
  ///
  /// In ja, this message translates to:
  /// **'自社商品を選ぶ'**
  String get productPickerTitle;

  /// Notation dialects / training (0105-0106): featNotationTraining
  ///
  /// In ja, this message translates to:
  /// **'表記の事前学習'**
  String get featNotationTraining;

  /// Notation dialects / training (0105-0106): featNotationTrainingDesc
  ///
  /// In ja, this message translates to:
  /// **'商社ごとの書き方（方言）を事前にExcel・PDF・写真から学習'**
  String get featNotationTrainingDesc;

  /// Notation dialects / training (0105-0106): ntTitle
  ///
  /// In ja, this message translates to:
  /// **'表記の事前学習'**
  String get ntTitle;

  /// Notation dialects / training (0105-0106): ntTabTrain
  ///
  /// In ja, this message translates to:
  /// **'事前学習'**
  String get ntTabTrain;

  /// Notation dialects / training (0105-0106): ntTabDialects
  ///
  /// In ja, this message translates to:
  /// **'方言辞書'**
  String get ntTabDialects;

  /// Notation dialects / training (0105-0106): ntTabColumns
  ///
  /// In ja, this message translates to:
  /// **'列見出し'**
  String get ntTabColumns;

  /// Notation dialects / training (0105-0106): ntTabHistory
  ///
  /// In ja, this message translates to:
  /// **'履歴・傾向'**
  String get ntTabHistory;

  /// Notation dialects / training (0105-0106): ntPartner
  ///
  /// In ja, this message translates to:
  /// **'商社（取引先）'**
  String get ntPartner;

  /// Notation dialects / training (0105-0106): ntAllPartners
  ///
  /// In ja, this message translates to:
  /// **'すべて（共通）'**
  String get ntAllPartners;

  /// Notation dialects / training (0105-0106): ntChoosePartner
  ///
  /// In ja, this message translates to:
  /// **'商社を選んでください'**
  String get ntChoosePartner;

  /// Notation dialects / training (0105-0106): ntChooseFile
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選んでください'**
  String get ntChooseFile;

  /// Notation dialects / training (0105-0106): ntLearned
  ///
  /// In ja, this message translates to:
  /// **'{learned}件を学習しました（新規{added}・衝突{conflicts}）'**
  String ntLearned(int learned, int added, int conflicts);

  /// Notation dialects / training (0105-0106): ntTrainIntro
  ///
  /// In ja, this message translates to:
  /// **'商社から届くExcel・CSV・PDF・写真の見本を読み込み、実際の入荷と同じ方法（AIで2回読み取り、商品名と品番の分解、自社商品への変換）で試します。登録は一切されません。結果を確認・修正して「学習する」と、その商社の書き方（方言）と列見出しを覚えます。'**
  String get ntTrainIntro;

  /// Notation dialects / training (0105-0106): ntPickFile
  ///
  /// In ja, this message translates to:
  /// **'見本ファイルを選ぶ'**
  String get ntPickFile;

  /// Notation dialects / training (0105-0106): ntRead
  ///
  /// In ja, this message translates to:
  /// **'読み取って試す'**
  String get ntRead;

  /// Notation dialects / training (0105-0106): ntReread
  ///
  /// In ja, this message translates to:
  /// **'直した列で読み直す'**
  String get ntReread;

  /// Notation dialects / training (0105-0106): ntReading
  ///
  /// In ja, this message translates to:
  /// **'読み取り中です（PDF・写真はAIで2回読み取ります）…'**
  String get ntReading;

  /// Notation dialects / training (0105-0106): ntLinesTitle
  ///
  /// In ja, this message translates to:
  /// **'明細 {count}行'**
  String ntLinesTitle(int count);

  /// Notation dialects / training (0105-0106): ntDiscard
  ///
  /// In ja, this message translates to:
  /// **'破棄'**
  String get ntDiscard;

  /// Notation dialects / training (0105-0106): ntLearn
  ///
  /// In ja, this message translates to:
  /// **'{count}行を学習する'**
  String ntLearn(int count);

  /// Notation dialects / training (0105-0106): ntSummaryLines
  ///
  /// In ja, this message translates to:
  /// **'{count}行'**
  String ntSummaryLines(int count);

  /// Notation dialects / training (0105-0106): ntSummaryResolved
  ///
  /// In ja, this message translates to:
  /// **'自社商品に変換 {done}/{total}'**
  String ntSummaryResolved(int done, int total);

  /// Notation dialects / training (0105-0106): ntSummaryReview
  ///
  /// In ja, this message translates to:
  /// **'要確認 {count}行'**
  String ntSummaryReview(int count);

  /// Notation dialects / training (0105-0106): ntReadTwice
  ///
  /// In ja, this message translates to:
  /// **'AIで2回読み取り照合済み'**
  String get ntReadTwice;

  /// Notation dialects / training (0105-0106): ntReadOnce
  ///
  /// In ja, this message translates to:
  /// **'確認の読み取りに失敗（1回のみ）'**
  String get ntReadOnce;

  /// Notation dialects / training (0105-0106): ntReadSheet
  ///
  /// In ja, this message translates to:
  /// **'表から読み取り（列はAIでも確認）'**
  String get ntReadSheet;

  /// Notation dialects / training (0105-0106): ntErrorsTitle
  ///
  /// In ja, this message translates to:
  /// **'見つかった問題'**
  String get ntErrorsTitle;

  /// Notation dialects / training (0105-0106): ntColumnsTitle
  ///
  /// In ja, this message translates to:
  /// **'列の読み方'**
  String get ntColumnsTitle;

  /// Notation dialects / training (0105-0106): ntColumnsHint
  ///
  /// In ja, this message translates to:
  /// **'違っていれば直して「直した列で読み直す」。学習するとこの商社の見出しとして覚えます。'**
  String get ntColumnsHint;

  /// Notation dialects / training (0105-0106): ntNoHeader
  ///
  /// In ja, this message translates to:
  /// **'（見出しなし）'**
  String get ntNoHeader;

  /// Notation dialects / training (0105-0106): ntAiThinks
  ///
  /// In ja, this message translates to:
  /// **'AIの判断：{field}'**
  String ntAiThinks(String field);

  /// Notation dialects / training (0105-0106): ntNotMatched
  ///
  /// In ja, this message translates to:
  /// **'自社商品が見つかりません'**
  String get ntNotMatched;

  /// Notation dialects / training (0105-0106): ntChooseProduct
  ///
  /// In ja, this message translates to:
  /// **'自社商品を選ぶ'**
  String get ntChooseProduct;

  /// Notation dialects / training (0105-0106): ntChangeProduct
  ///
  /// In ja, this message translates to:
  /// **'変更'**
  String get ntChangeProduct;

  /// Notation dialects / training (0105-0106): ntSplitFrom
  ///
  /// In ja, this message translates to:
  /// **'分解前：{text}'**
  String ntSplitFrom(String text);

  /// Notation dialects / training (0105-0106): ntOtherReading
  ///
  /// In ja, this message translates to:
  /// **'もう一方の読み（{field}）：{value}'**
  String ntOtherReading(String field, String value);

  /// Notation dialects / training (0105-0106): ntDialectsIntro
  ///
  /// In ja, this message translates to:
  /// **'商社ごとの書き方（方言）とそれが指す自社の商品・メーカー。それぞれにID（D-000000）が付きます。'**
  String get ntDialectsIntro;

  /// Notation dialects / training (0105-0106): ntAllFields
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get ntAllFields;

  /// Notation dialects / training (0105-0106): ntUnconfirmedOnly
  ///
  /// In ja, this message translates to:
  /// **'未確認のみ'**
  String get ntUnconfirmedOnly;

  /// Notation dialects / training (0105-0106): ntDialectSearch
  ///
  /// In ja, this message translates to:
  /// **'書き方・商品名・JANで検索'**
  String get ntDialectSearch;

  /// Notation dialects / training (0105-0106): ntDialectsEmpty
  ///
  /// In ja, this message translates to:
  /// **'まだ学習した書き方はありません'**
  String get ntDialectsEmpty;

  /// Notation dialects / training (0105-0106): ntSeen
  ///
  /// In ja, this message translates to:
  /// **'{count}回'**
  String ntSeen(int count);

  /// Notation dialects / training (0105-0106): ntConfirm
  ///
  /// In ja, this message translates to:
  /// **'確認済みにする'**
  String get ntConfirm;

  /// Notation dialects / training (0105-0106): ntAddColumn
  ///
  /// In ja, this message translates to:
  /// **'見出しを追加'**
  String get ntAddColumn;

  /// Notation dialects / training (0105-0106): ntColumnHeader
  ///
  /// In ja, this message translates to:
  /// **'見出し（商社の書き方どおり）'**
  String get ntColumnHeader;

  /// Notation dialects / training (0105-0106): ntColumnsIntro
  ///
  /// In ja, this message translates to:
  /// **'表の見出しと意味。日本語（漢字・カナ）や英語の見出しを自社の項目に対応させます。商社を選ぶとその商社専用の見出しも表示します。'**
  String get ntColumnsIntro;

  /// Notation dialects / training (0105-0106): ntCommon
  ///
  /// In ja, this message translates to:
  /// **'共通'**
  String get ntCommon;

  /// Notation dialects / training (0105-0106): ntStatsTitle
  ///
  /// In ja, this message translates to:
  /// **'商社ごとの傾向'**
  String get ntStatsTitle;

  /// Notation dialects / training (0105-0106): ntHistoryEmpty
  ///
  /// In ja, this message translates to:
  /// **'まだ事前学習の記録はありません'**
  String get ntHistoryEmpty;

  /// Notation dialects / training (0105-0106): ntUnknownPartner
  ///
  /// In ja, this message translates to:
  /// **'商社未指定'**
  String get ntUnknownPartner;

  /// Notation dialects / training (0105-0106): ntStatsLine
  ///
  /// In ja, this message translates to:
  /// **'{runs}回・{lines}行・変換率{rate}・方言{dialects}件・見出し{columns}件'**
  String ntStatsLine(
      int runs, int lines, String rate, int dialects, int columns);

  /// Notation dialects / training (0105-0106): ntRunsTitle
  ///
  /// In ja, this message translates to:
  /// **'読み取り履歴'**
  String get ntRunsTitle;

  /// Notation dialects / training (0105-0106): ntStatusLearned
  ///
  /// In ja, this message translates to:
  /// **'学習済み'**
  String get ntStatusLearned;

  /// Notation dialects / training (0105-0106): ntStatusDiscarded
  ///
  /// In ja, this message translates to:
  /// **'破棄'**
  String get ntStatusDiscarded;

  /// Notation dialects / training (0105-0106): ntStatusRead
  ///
  /// In ja, this message translates to:
  /// **'未学習'**
  String get ntStatusRead;

  /// Notation dialects / training (0105-0106): ntFieldJan
  ///
  /// In ja, this message translates to:
  /// **'JAN'**
  String get ntFieldJan;

  /// Notation dialects / training (0105-0106): ntFieldMaker
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get ntFieldMaker;

  /// Notation dialects / training (0105-0106): ntFieldName
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get ntFieldName;

  /// Notation dialects / training (0105-0106): ntFieldCode
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get ntFieldCode;

  /// Notation dialects / training (0105-0106): ntFieldNameCode
  ///
  /// In ja, this message translates to:
  /// **'商品名＋品番（1欄）'**
  String get ntFieldNameCode;

  /// Notation dialects / training (0105-0106): ntFieldQuantity
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get ntFieldQuantity;

  /// Notation dialects / training (0105-0106): ntFieldCaseQuantity
  ///
  /// In ja, this message translates to:
  /// **'入数'**
  String get ntFieldCaseQuantity;

  /// Notation dialects / training (0105-0106): ntFieldCases
  ///
  /// In ja, this message translates to:
  /// **'ケース数'**
  String get ntFieldCases;

  /// Notation dialects / training (0105-0106): ntFieldUnitPrice
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get ntFieldUnitPrice;

  /// Notation dialects / training (0105-0106): ntFieldAmount
  ///
  /// In ja, this message translates to:
  /// **'金額'**
  String get ntFieldAmount;

  /// Notation dialects / training (0105-0106): ntFieldSpec
  ///
  /// In ja, this message translates to:
  /// **'規格'**
  String get ntFieldSpec;

  /// Notation dialects / training (0105-0106): ntFieldTaxRate
  ///
  /// In ja, this message translates to:
  /// **'税率'**
  String get ntFieldTaxRate;

  /// Notation dialects / training (0105-0106): ntFieldDate
  ///
  /// In ja, this message translates to:
  /// **'日付'**
  String get ntFieldDate;

  /// Notation dialects / training (0105-0106): ntFieldIgnore
  ///
  /// In ja, this message translates to:
  /// **'使わない'**
  String get ntFieldIgnore;

  /// Notation dialects / training (0105-0106): ntFieldUnknown
  ///
  /// In ja, this message translates to:
  /// **'不明'**
  String get ntFieldUnknown;

  /// Notation dialects / training (0105-0106): ntSourcePartner
  ///
  /// In ja, this message translates to:
  /// **'この商社で学習済み'**
  String get ntSourcePartner;

  /// Notation dialects / training (0105-0106): ntSourceGlobal
  ///
  /// In ja, this message translates to:
  /// **'共通の見出し'**
  String get ntSourceGlobal;

  /// Notation dialects / training (0105-0106): ntSourceContains
  ///
  /// In ja, this message translates to:
  /// **'見出しの一部から推定'**
  String get ntSourceContains;

  /// Notation dialects / training (0105-0106): ntSourceValues
  ///
  /// In ja, this message translates to:
  /// **'値から判定'**
  String get ntSourceValues;

  /// Notation dialects / training (0105-0106): ntSourceAi
  ///
  /// In ja, this message translates to:
  /// **'AIが判定'**
  String get ntSourceAi;

  /// Notation dialects / training (0105-0106): ntSourceOverride
  ///
  /// In ja, this message translates to:
  /// **'手動で修正'**
  String get ntSourceOverride;

  /// Notation dialects / training (0105-0106): ntSourceNone
  ///
  /// In ja, this message translates to:
  /// **'判定できず'**
  String get ntSourceNone;

  /// Notation dialects / training (0105-0106): ntFlagUnresolved
  ///
  /// In ja, this message translates to:
  /// **'自社商品なし'**
  String get ntFlagUnresolved;

  /// Notation dialects / training (0105-0106): ntFlagJanCheck
  ///
  /// In ja, this message translates to:
  /// **'JANのチェック数字が不正'**
  String get ntFlagJanCheck;

  /// Notation dialects / training (0105-0106): ntFlagNoJan
  ///
  /// In ja, this message translates to:
  /// **'JANなし'**
  String get ntFlagNoJan;

  /// Notation dialects / training (0105-0106): ntFlagNoMaker
  ///
  /// In ja, this message translates to:
  /// **'メーカーなし'**
  String get ntFlagNoMaker;

  /// Notation dialects / training (0105-0106): ntFlagNoQuantity
  ///
  /// In ja, this message translates to:
  /// **'数量なし'**
  String get ntFlagNoQuantity;

  /// Notation dialects / training (0105-0106): ntFlagAmount
  ///
  /// In ja, this message translates to:
  /// **'金額≠数量×単価'**
  String get ntFlagAmount;

  /// Notation dialects / training (0105-0106): ntFlagAiDisagree
  ///
  /// In ja, this message translates to:
  /// **'AIの2回の読みが不一致'**
  String get ntFlagAiDisagree;

  /// Notation dialects / training (0105-0106): ntFlagAiDisagreeOn
  ///
  /// In ja, this message translates to:
  /// **'AIの読みが不一致：{field}'**
  String ntFlagAiDisagreeOn(String field);

  /// Notation dialects / training (0105-0106): ntFlagSplitDisagree
  ///
  /// In ja, this message translates to:
  /// **'商品名と品番の分け方が不一致'**
  String get ntFlagSplitDisagree;

  /// Notation dialects / training (0105-0106): ntFlagSplitSingle
  ///
  /// In ja, this message translates to:
  /// **'商品名と品番を分解（片方の方法のみ）'**
  String get ntFlagSplitSingle;

  /// Notation dialects / training (0105-0106): ntFlagSplitFailed
  ///
  /// In ja, this message translates to:
  /// **'商品名と品番を分けられず'**
  String get ntFlagSplitFailed;

  /// Notation dialects / training (0105-0106): ntFlagAdded
  ///
  /// In ja, this message translates to:
  /// **'確認で追加された行'**
  String get ntFlagAdded;

  /// Notation dialects / training (0105-0106): ntFlagDropped
  ///
  /// In ja, this message translates to:
  /// **'確認で消えた行'**
  String get ntFlagDropped;

  /// Notation dialects / training (0105-0106): ntFlagNotVerified
  ///
  /// In ja, this message translates to:
  /// **'確認の読み取りなし'**
  String get ntFlagNotVerified;

  /// Notation dialects / training (0105-0106): ntFlagQtyFromCases
  ///
  /// In ja, this message translates to:
  /// **'数量＝入数×ケース数'**
  String get ntFlagQtyFromCases;

  /// Notation dialects / training (0105-0106): ntMatchJan
  ///
  /// In ja, this message translates to:
  /// **'JANで一致'**
  String get ntMatchJan;

  /// Notation dialects / training (0105-0106): ntMatchDialect
  ///
  /// In ja, this message translates to:
  /// **'学習済みの方言で一致'**
  String get ntMatchDialect;

  /// Notation dialects / training (0105-0106): ntMatchSku
  ///
  /// In ja, this message translates to:
  /// **'自社品番で一致'**
  String get ntMatchSku;

  /// Notation dialects / training (0105-0106): ntMatchName
  ///
  /// In ja, this message translates to:
  /// **'自社の商品名で一致'**
  String get ntMatchName;

  /// Notation dialects / training (0105-0106): ntMatchManual
  ///
  /// In ja, this message translates to:
  /// **'手動で選択'**
  String get ntMatchManual;

  /// Notation dialects / training (0105-0106): ntMatchNone
  ///
  /// In ja, this message translates to:
  /// **''**
  String get ntMatchNone;

  /// No description provided for @importSupplierWriting.
  ///
  /// In ja, this message translates to:
  /// **'先方の表記：{text}'**
  String importSupplierWriting(String text);

  /// No description provided for @importUnresolvedLines.
  ///
  /// In ja, this message translates to:
  /// **'{count}行が自社商品に未変換です。選ぶか、このまま登録して検品で変換してください。'**
  String importUnresolvedLines(int count);

  /// No description provided for @importColumnsRead.
  ///
  /// In ja, this message translates to:
  /// **'列の読み方'**
  String get importColumnsRead;

  /// No description provided for @importNotVerified.
  ///
  /// In ja, this message translates to:
  /// **'AIの確認の読み取りに失敗しました（1回のみの読み取り）。明細をよく確認してください。'**
  String get importNotVerified;

  /// No description provided for @groupSupplyChain.
  ///
  /// In ja, this message translates to:
  /// **'サプライチェーン'**
  String get groupSupplyChain;

  /// No description provided for @featScDashboard.
  ///
  /// In ja, this message translates to:
  /// **'収益ダッシュボード'**
  String get featScDashboard;

  /// No description provided for @featScDashboardDesc.
  ///
  /// In ja, this message translates to:
  /// **'仕入から販売まで、最終的にいくら残るか'**
  String get featScDashboardDesc;

  /// No description provided for @featScSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先比較'**
  String get featScSuppliers;

  /// No description provided for @featScSuppliersDesc.
  ///
  /// In ja, this message translates to:
  /// **'最安値ではなく最終利益で比べる'**
  String get featScSuppliersDesc;

  /// No description provided for @featScCosts.
  ///
  /// In ja, this message translates to:
  /// **'原価構造'**
  String get featScCosts;

  /// No description provided for @featScCostsDesc.
  ///
  /// In ja, this message translates to:
  /// **'原価の内訳と、原価・関税・為替のルール'**
  String get featScCostsDesc;

  /// No description provided for @featScRoutes.
  ///
  /// In ja, this message translates to:
  /// **'物流ルート'**
  String get featScRoutes;

  /// No description provided for @featScRoutesDesc.
  ///
  /// In ja, this message translates to:
  /// **'船・航空・トラック・通関の経路と費用'**
  String get featScRoutesDesc;

  /// No description provided for @featScSimulation.
  ///
  /// In ja, this message translates to:
  /// **'利益シミュレーション'**
  String get featScSimulation;

  /// No description provided for @featScSimulationDesc.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・掛率・送料・関税・為替などを変えて試算'**
  String get featScSimulationDesc;

  /// No description provided for @featScRisk.
  ///
  /// In ja, this message translates to:
  /// **'リスク分析'**
  String get featScRisk;

  /// No description provided for @featScRiskDesc.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・拠点・ルートのリスクとその理由'**
  String get featScRiskDesc;

  /// No description provided for @featScBottleneck.
  ///
  /// In ja, this message translates to:
  /// **'ボトルネック'**
  String get featScBottleneck;

  /// No description provided for @featScBottleneckDesc.
  ///
  /// In ja, this message translates to:
  /// **'容量の逼迫と、止まった時の影響'**
  String get featScBottleneckDesc;

  /// No description provided for @featScHistory.
  ///
  /// In ja, this message translates to:
  /// **'シナリオ履歴'**
  String get featScHistory;

  /// No description provided for @featScHistoryDesc.
  ///
  /// In ja, this message translates to:
  /// **'保存したシナリオと実行結果'**
  String get featScHistoryDesc;

  /// No description provided for @scRevenue.
  ///
  /// In ja, this message translates to:
  /// **'売上'**
  String get scRevenue;

  /// No description provided for @scPurchase.
  ///
  /// In ja, this message translates to:
  /// **'仕入原価'**
  String get scPurchase;

  /// No description provided for @scFxImpact.
  ///
  /// In ja, this message translates to:
  /// **'為替影響'**
  String get scFxImpact;

  /// No description provided for @scLogistics.
  ///
  /// In ja, this message translates to:
  /// **'物流費'**
  String get scLogistics;

  /// No description provided for @scCustoms.
  ///
  /// In ja, this message translates to:
  /// **'通関・関税'**
  String get scCustoms;

  /// No description provided for @scWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫費'**
  String get scWarehouse;

  /// No description provided for @scLabor.
  ///
  /// In ja, this message translates to:
  /// **'人件費'**
  String get scLabor;

  /// No description provided for @scOther.
  ///
  /// In ja, this message translates to:
  /// **'その他経費'**
  String get scOther;

  /// No description provided for @scTotalCost.
  ///
  /// In ja, this message translates to:
  /// **'総原価'**
  String get scTotalCost;

  /// No description provided for @scProfit.
  ///
  /// In ja, this message translates to:
  /// **'粗利益'**
  String get scProfit;

  /// No description provided for @scMargin.
  ///
  /// In ja, this message translates to:
  /// **'利益率'**
  String get scMargin;

  /// No description provided for @scLeadTime.
  ///
  /// In ja, this message translates to:
  /// **'平均納期'**
  String get scLeadTime;

  /// No description provided for @scSalesRelated.
  ///
  /// In ja, this message translates to:
  /// **'販売関連費'**
  String get scSalesRelated;

  /// No description provided for @scRecoverable.
  ///
  /// In ja, this message translates to:
  /// **'控除・還付対象（原価外）'**
  String get scRecoverable;

  /// No description provided for @scLinePurchase.
  ///
  /// In ja, this message translates to:
  /// **'仕入'**
  String get scLinePurchase;

  /// No description provided for @scLineFx.
  ///
  /// In ja, this message translates to:
  /// **'為替影響'**
  String get scLineFx;

  /// No description provided for @scLineIntlFreight.
  ///
  /// In ja, this message translates to:
  /// **'国際送料'**
  String get scLineIntlFreight;

  /// No description provided for @scLineInsurance.
  ///
  /// In ja, this message translates to:
  /// **'保険'**
  String get scLineInsurance;

  /// No description provided for @scLineDuty.
  ///
  /// In ja, this message translates to:
  /// **'関税'**
  String get scLineDuty;

  /// No description provided for @scLineImportTax.
  ///
  /// In ja, this message translates to:
  /// **'輸入税（控除不可）'**
  String get scLineImportTax;

  /// No description provided for @scLineCustomsFee.
  ///
  /// In ja, this message translates to:
  /// **'通関費'**
  String get scLineCustomsFee;

  /// No description provided for @scLinePortFee.
  ///
  /// In ja, this message translates to:
  /// **'港湾・空港費'**
  String get scLinePortFee;

  /// No description provided for @scLineDomesticFreight.
  ///
  /// In ja, this message translates to:
  /// **'国内送料'**
  String get scLineDomesticFreight;

  /// No description provided for @scLineWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫費'**
  String get scLineWarehouse;

  /// No description provided for @scLineReceiving.
  ///
  /// In ja, this message translates to:
  /// **'入荷作業'**
  String get scLineReceiving;

  /// No description provided for @scLineInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get scLineInspection;

  /// No description provided for @scLinePacking.
  ///
  /// In ja, this message translates to:
  /// **'梱包'**
  String get scLinePacking;

  /// No description provided for @scLineLabor.
  ///
  /// In ja, this message translates to:
  /// **'人件費'**
  String get scLineLabor;

  /// No description provided for @scLineOverhead.
  ///
  /// In ja, this message translates to:
  /// **'共通経費'**
  String get scLineOverhead;

  /// No description provided for @scLineOther.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get scLineOther;

  /// No description provided for @scLineRevenue.
  ///
  /// In ja, this message translates to:
  /// **'売上'**
  String get scLineRevenue;

  /// No description provided for @scLandedCost.
  ///
  /// In ja, this message translates to:
  /// **'最終原価'**
  String get scLandedCost;

  /// No description provided for @scSalesPrice.
  ///
  /// In ja, this message translates to:
  /// **'販売価格'**
  String get scSalesPrice;

  /// No description provided for @scProfitPerUnit.
  ///
  /// In ja, this message translates to:
  /// **'利益/個'**
  String get scProfitPerUnit;

  /// No description provided for @scAnnualProfit.
  ///
  /// In ja, this message translates to:
  /// **'年間利益'**
  String get scAnnualProfit;

  /// No description provided for @scVolume.
  ///
  /// In ja, this message translates to:
  /// **'年間数量'**
  String get scVolume;

  /// No description provided for @scDays.
  ///
  /// In ja, this message translates to:
  /// **'{days}日'**
  String scDays(String days);

  /// No description provided for @scCurrent.
  ///
  /// In ja, this message translates to:
  /// **'現在'**
  String get scCurrent;

  /// No description provided for @scSimulated.
  ///
  /// In ja, this message translates to:
  /// **'シミュレーション'**
  String get scSimulated;

  /// No description provided for @scDifference.
  ///
  /// In ja, this message translates to:
  /// **'現在との差'**
  String get scDifference;

  /// No description provided for @scCurrentValues.
  ///
  /// In ja, this message translates to:
  /// **'現在値'**
  String get scCurrentValues;

  /// No description provided for @scSimulatedValues.
  ///
  /// In ja, this message translates to:
  /// **'シミュレーション値（実データは変わりません）'**
  String get scSimulatedValues;

  /// No description provided for @scDrivers.
  ///
  /// In ja, this message translates to:
  /// **'変動の原因'**
  String get scDrivers;

  /// No description provided for @scNoData.
  ///
  /// In ja, this message translates to:
  /// **'まだ原価を計算できる商品がありません'**
  String get scNoData;

  /// No description provided for @scNoDataBody.
  ///
  /// In ja, this message translates to:
  /// **'商品ごとの仕入条件（仕入先・価格・掛率）を登録すると、原価と利益を計算します。発注や納品書の単価から取り込むこともできます。'**
  String get scNoDataBody;

  /// No description provided for @scSeed.
  ///
  /// In ja, this message translates to:
  /// **'仕入実績から取り込む'**
  String get scSeed;

  /// No description provided for @scSeeded.
  ///
  /// In ja, this message translates to:
  /// **'発注から{po}件、納品書から{doc}件を取り込みました'**
  String scSeeded(int po, int doc);

  /// No description provided for @scSnapshot.
  ///
  /// In ja, this message translates to:
  /// **'スナップショット保存'**
  String get scSnapshot;

  /// No description provided for @scSnapshotSaved.
  ///
  /// In ja, this message translates to:
  /// **'現在の状態を保存しました'**
  String get scSnapshotSaved;

  /// No description provided for @scAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'全倉庫'**
  String get scAllWarehouses;

  /// No description provided for @scAlerts.
  ///
  /// In ja, this message translates to:
  /// **'要注意'**
  String get scAlerts;

  /// No description provided for @scAlertBottlenecks.
  ///
  /// In ja, this message translates to:
  /// **'容量超過・停止 {count}件'**
  String scAlertBottlenecks(int count);

  /// No description provided for @scAlertRisks.
  ///
  /// In ja, this message translates to:
  /// **'高リスク {count}件'**
  String scAlertRisks(int count);

  /// No description provided for @scAlertNoSupply.
  ///
  /// In ja, this message translates to:
  /// **'仕入先のない商品 {count}件'**
  String scAlertNoSupply(int count);

  /// No description provided for @scAlertLoss.
  ///
  /// In ja, this message translates to:
  /// **'赤字の商品 {count}件'**
  String scAlertLoss(int count);

  /// No description provided for @scProductsTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品別の利益'**
  String get scProductsTitle;

  /// No description provided for @scCostBreakdown.
  ///
  /// In ja, this message translates to:
  /// **'原価の内訳'**
  String get scCostBreakdown;

  /// No description provided for @scWaterfall.
  ///
  /// In ja, this message translates to:
  /// **'販売価格から利益まで（1個あたり）'**
  String get scWaterfall;

  /// No description provided for @scChosen.
  ///
  /// In ja, this message translates to:
  /// **'現在の仕入'**
  String get scChosen;

  /// No description provided for @scNoRoute.
  ///
  /// In ja, this message translates to:
  /// **'ルート未登録'**
  String get scNoRoute;

  /// No description provided for @scProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get scProduct;

  /// No description provided for @scChooseProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品を選んでください'**
  String get scChooseProduct;

  /// No description provided for @scQuantity.
  ///
  /// In ja, this message translates to:
  /// **'1回の発注数量'**
  String get scQuantity;

  /// No description provided for @scRates.
  ///
  /// In ja, this message translates to:
  /// **'掛率を比較'**
  String get scRates;

  /// No description provided for @scRatesHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 65,70,75'**
  String get scRatesHint;

  /// No description provided for @scDiscountRate.
  ///
  /// In ja, this message translates to:
  /// **'掛率'**
  String get scDiscountRate;

  /// No description provided for @scUnitPrice.
  ///
  /// In ja, this message translates to:
  /// **'仕入単価'**
  String get scUnitPrice;

  /// No description provided for @scListPrice.
  ///
  /// In ja, this message translates to:
  /// **'定価'**
  String get scListPrice;

  /// No description provided for @scCurrency.
  ///
  /// In ja, this message translates to:
  /// **'通貨'**
  String get scCurrency;

  /// No description provided for @scMoq.
  ///
  /// In ja, this message translates to:
  /// **'MOQ'**
  String get scMoq;

  /// No description provided for @scOrderLot.
  ///
  /// In ja, this message translates to:
  /// **'発注ロット'**
  String get scOrderLot;

  /// No description provided for @scLeadTimeDays.
  ///
  /// In ja, this message translates to:
  /// **'納期（日）'**
  String get scLeadTimeDays;

  /// No description provided for @scPaymentTerms.
  ///
  /// In ja, this message translates to:
  /// **'支払条件'**
  String get scPaymentTerms;

  /// No description provided for @scPrimary.
  ///
  /// In ja, this message translates to:
  /// **'主要仕入先'**
  String get scPrimary;

  /// No description provided for @scDefaultRoute.
  ///
  /// In ja, this message translates to:
  /// **'標準ルート'**
  String get scDefaultRoute;

  /// No description provided for @scSupplyTerms.
  ///
  /// In ja, this message translates to:
  /// **'仕入条件'**
  String get scSupplyTerms;

  /// No description provided for @scAddTerm.
  ///
  /// In ja, this message translates to:
  /// **'仕入条件を追加'**
  String get scAddTerm;

  /// No description provided for @scSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get scSupplier;

  /// No description provided for @scSupplierStats.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の実績'**
  String get scSupplierStats;

  /// No description provided for @scStatLine.
  ///
  /// In ja, this message translates to:
  /// **'{products}品目・単独供給{sole}・発注{orders}件'**
  String scStatLine(int products, int sole, int orders);

  /// No description provided for @scLateRate.
  ///
  /// In ja, this message translates to:
  /// **'遅延率'**
  String get scLateRate;

  /// No description provided for @scDefectRate.
  ///
  /// In ja, this message translates to:
  /// **'不良率'**
  String get scDefectRate;

  /// No description provided for @scPurchased.
  ///
  /// In ja, this message translates to:
  /// **'仕入額'**
  String get scPurchased;

  /// No description provided for @scProfile.
  ///
  /// In ja, this message translates to:
  /// **'商品の前提'**
  String get scProfile;

  /// No description provided for @scEditProfile.
  ///
  /// In ja, this message translates to:
  /// **'前提を編集'**
  String get scEditProfile;

  /// No description provided for @scAnnualVolume.
  ///
  /// In ja, this message translates to:
  /// **'年間販売数量'**
  String get scAnnualVolume;

  /// No description provided for @scAnnualVolumeHint.
  ///
  /// In ja, this message translates to:
  /// **'空欄: 過去12か月の出荷数'**
  String get scAnnualVolumeHint;

  /// No description provided for @scSalesPriceHint.
  ///
  /// In ja, this message translates to:
  /// **'空欄: 商品ライブラリーの価格'**
  String get scSalesPriceHint;

  /// No description provided for @scWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量（kg/個）'**
  String get scWeight;

  /// No description provided for @scUnitsPerCarton.
  ///
  /// In ja, this message translates to:
  /// **'入数（個/箱）'**
  String get scUnitsPerCarton;

  /// No description provided for @scStorageDays.
  ///
  /// In ja, this message translates to:
  /// **'保管日数'**
  String get scStorageDays;

  /// No description provided for @scHsCode.
  ///
  /// In ja, this message translates to:
  /// **'HSコード'**
  String get scHsCode;

  /// No description provided for @scOriginCountry.
  ///
  /// In ja, this message translates to:
  /// **'原産国'**
  String get scOriginCountry;

  /// No description provided for @scCostRules.
  ///
  /// In ja, this message translates to:
  /// **'原価ルール'**
  String get scCostRules;

  /// No description provided for @scTariffRules.
  ///
  /// In ja, this message translates to:
  /// **'関税・輸入税'**
  String get scTariffRules;

  /// No description provided for @scFxRates.
  ///
  /// In ja, this message translates to:
  /// **'為替'**
  String get scFxRates;

  /// No description provided for @scByProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品別'**
  String get scByProduct;

  /// No description provided for @scAddRule.
  ///
  /// In ja, this message translates to:
  /// **'ルールを追加'**
  String get scAddRule;

  /// No description provided for @scRuleName.
  ///
  /// In ja, this message translates to:
  /// **'名称'**
  String get scRuleName;

  /// No description provided for @scCategory.
  ///
  /// In ja, this message translates to:
  /// **'区分'**
  String get scCategory;

  /// No description provided for @scBasis.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get scBasis;

  /// No description provided for @scAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額・率'**
  String get scAmount;

  /// No description provided for @scAmountPercentHint.
  ///
  /// In ja, this message translates to:
  /// **'率は小数で（3% = 0.03）'**
  String get scAmountPercentHint;

  /// No description provided for @scUnitsPerBasis.
  ///
  /// In ja, this message translates to:
  /// **'基準数量'**
  String get scUnitsPerBasis;

  /// No description provided for @scUnitsPerBasisHint.
  ///
  /// In ja, this message translates to:
  /// **'時間あたり処理数・箱の入数・月の配賦数量など'**
  String get scUnitsPerBasisHint;

  /// No description provided for @scExpensed.
  ///
  /// In ja, this message translates to:
  /// **'原価に含める（外すと控除・還付扱い）'**
  String get scExpensed;

  /// No description provided for @scAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get scAll;

  /// No description provided for @scCatStorage.
  ///
  /// In ja, this message translates to:
  /// **'保管'**
  String get scCatStorage;

  /// No description provided for @scCatReceiving.
  ///
  /// In ja, this message translates to:
  /// **'入荷作業'**
  String get scCatReceiving;

  /// No description provided for @scCatInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get scCatInspection;

  /// No description provided for @scCatPacking.
  ///
  /// In ja, this message translates to:
  /// **'梱包'**
  String get scCatPacking;

  /// No description provided for @scCatPicking.
  ///
  /// In ja, this message translates to:
  /// **'ピッキング'**
  String get scCatPicking;

  /// No description provided for @scCatShipping.
  ///
  /// In ja, this message translates to:
  /// **'出荷作業'**
  String get scCatShipping;

  /// No description provided for @scCatLabor.
  ///
  /// In ja, this message translates to:
  /// **'人件費'**
  String get scCatLabor;

  /// No description provided for @scCatOverhead.
  ///
  /// In ja, this message translates to:
  /// **'共通経費'**
  String get scCatOverhead;

  /// No description provided for @scCatDomesticFreight.
  ///
  /// In ja, this message translates to:
  /// **'国内配送'**
  String get scCatDomesticFreight;

  /// No description provided for @scCatSalesRelated.
  ///
  /// In ja, this message translates to:
  /// **'販売関連'**
  String get scCatSalesRelated;

  /// No description provided for @scCatOther.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get scCatOther;

  /// No description provided for @scBasisPerUnit.
  ///
  /// In ja, this message translates to:
  /// **'1個あたり'**
  String get scBasisPerUnit;

  /// No description provided for @scBasisPerUnitMonth.
  ///
  /// In ja, this message translates to:
  /// **'1個・1か月あたり'**
  String get scBasisPerUnitMonth;

  /// No description provided for @scBasisPerCarton.
  ///
  /// In ja, this message translates to:
  /// **'1箱あたり'**
  String get scBasisPerCarton;

  /// No description provided for @scBasisPerLine.
  ///
  /// In ja, this message translates to:
  /// **'1行あたり'**
  String get scBasisPerLine;

  /// No description provided for @scBasisPerOrder.
  ///
  /// In ja, this message translates to:
  /// **'1件あたり'**
  String get scBasisPerOrder;

  /// No description provided for @scBasisPerHour.
  ///
  /// In ja, this message translates to:
  /// **'1時間あたり'**
  String get scBasisPerHour;

  /// No description provided for @scBasisPercentRevenue.
  ///
  /// In ja, this message translates to:
  /// **'売上に対する率'**
  String get scBasisPercentRevenue;

  /// No description provided for @scBasisPercentPurchase.
  ///
  /// In ja, this message translates to:
  /// **'仕入に対する率'**
  String get scBasisPercentPurchase;

  /// No description provided for @scBasisFixedMonthly.
  ///
  /// In ja, this message translates to:
  /// **'月額固定'**
  String get scBasisFixedMonthly;

  /// No description provided for @scTariffRate.
  ///
  /// In ja, this message translates to:
  /// **'関税率'**
  String get scTariffRate;

  /// No description provided for @scImportTaxRate.
  ///
  /// In ja, this message translates to:
  /// **'輸入消費税等の率'**
  String get scImportTaxRate;

  /// No description provided for @scImportTaxRecoverable.
  ///
  /// In ja, this message translates to:
  /// **'輸入消費税等は控除・還付される'**
  String get scImportTaxRecoverable;

  /// No description provided for @scOtherRate.
  ///
  /// In ja, this message translates to:
  /// **'その他の輸入税率'**
  String get scOtherRate;

  /// No description provided for @scValuation.
  ///
  /// In ja, this message translates to:
  /// **'課税価格'**
  String get scValuation;

  /// No description provided for @scHsPrefix.
  ///
  /// In ja, this message translates to:
  /// **'HSコード（前方一致）'**
  String get scHsPrefix;

  /// No description provided for @scDestinationCountry.
  ///
  /// In ja, this message translates to:
  /// **'仕向国'**
  String get scDestinationCountry;

  /// No description provided for @scAddTariff.
  ///
  /// In ja, this message translates to:
  /// **'関税ルールを追加'**
  String get scAddTariff;

  /// No description provided for @scRateToBase.
  ///
  /// In ja, this message translates to:
  /// **'換算レート（1単位あたり）'**
  String get scRateToBase;

  /// No description provided for @scAddFx.
  ///
  /// In ja, this message translates to:
  /// **'通貨を追加'**
  String get scAddFx;

  /// No description provided for @scRoutesTab.
  ///
  /// In ja, this message translates to:
  /// **'ルート'**
  String get scRoutesTab;

  /// No description provided for @scNodesTab.
  ///
  /// In ja, this message translates to:
  /// **'拠点'**
  String get scNodesTab;

  /// No description provided for @scAddRoute.
  ///
  /// In ja, this message translates to:
  /// **'ルートを追加'**
  String get scAddRoute;

  /// No description provided for @scAddNode.
  ///
  /// In ja, this message translates to:
  /// **'拠点を追加'**
  String get scAddNode;

  /// No description provided for @scRouteName.
  ///
  /// In ja, this message translates to:
  /// **'ルート名'**
  String get scRouteName;

  /// No description provided for @scLegs.
  ///
  /// In ja, this message translates to:
  /// **'区間'**
  String get scLegs;

  /// No description provided for @scAddLeg.
  ///
  /// In ja, this message translates to:
  /// **'区間を追加'**
  String get scAddLeg;

  /// No description provided for @scFrom.
  ///
  /// In ja, this message translates to:
  /// **'出発'**
  String get scFrom;

  /// No description provided for @scTo.
  ///
  /// In ja, this message translates to:
  /// **'到着'**
  String get scTo;

  /// No description provided for @scMode.
  ///
  /// In ja, this message translates to:
  /// **'輸送手段'**
  String get scMode;

  /// No description provided for @scBaseCost.
  ///
  /// In ja, this message translates to:
  /// **'基本料金（1便）'**
  String get scBaseCost;

  /// No description provided for @scCostPerKg.
  ///
  /// In ja, this message translates to:
  /// **'kg単価'**
  String get scCostPerKg;

  /// No description provided for @scCostPerUnit.
  ///
  /// In ja, this message translates to:
  /// **'1個あたり'**
  String get scCostPerUnit;

  /// No description provided for @scInsuranceRate.
  ///
  /// In ja, this message translates to:
  /// **'保険料率'**
  String get scInsuranceRate;

  /// No description provided for @scCapacityKg.
  ///
  /// In ja, this message translates to:
  /// **'容量（kg/月）'**
  String get scCapacityKg;

  /// No description provided for @scCapacityUnits.
  ///
  /// In ja, this message translates to:
  /// **'容量（個/月）'**
  String get scCapacityUnits;

  /// No description provided for @scCustomsClearance.
  ///
  /// In ja, this message translates to:
  /// **'この区間で輸入通関'**
  String get scCustomsClearance;

  /// No description provided for @scCustomsCost.
  ///
  /// In ja, this message translates to:
  /// **'通関費（1便）'**
  String get scCustomsCost;

  /// No description provided for @scRisk.
  ///
  /// In ja, this message translates to:
  /// **'リスク'**
  String get scRisk;

  /// No description provided for @scApplyRoute.
  ///
  /// In ja, this message translates to:
  /// **'このルートをシナリオに適用'**
  String get scApplyRoute;

  /// No description provided for @scNoRoutes.
  ///
  /// In ja, this message translates to:
  /// **'まだルートがありません'**
  String get scNoRoutes;

  /// No description provided for @scNoRoutesBody.
  ///
  /// In ja, this message translates to:
  /// **'仕入先から倉庫までの区間（船・航空・トラック・通関）を登録すると、送料・関税・納期が計算に入ります。'**
  String get scNoRoutesBody;

  /// No description provided for @scNodeName.
  ///
  /// In ja, this message translates to:
  /// **'名称'**
  String get scNodeName;

  /// No description provided for @scNodeKind.
  ///
  /// In ja, this message translates to:
  /// **'種類'**
  String get scNodeKind;

  /// No description provided for @scCountry.
  ///
  /// In ja, this message translates to:
  /// **'国コード'**
  String get scCountry;

  /// No description provided for @scDwellDays.
  ///
  /// In ja, this message translates to:
  /// **'滞留日数'**
  String get scDwellDays;

  /// No description provided for @scHandlingPerUnit.
  ///
  /// In ja, this message translates to:
  /// **'荷役費（1個）'**
  String get scHandlingPerUnit;

  /// No description provided for @scKindSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get scKindSupplier;

  /// No description provided for @scKindPort.
  ///
  /// In ja, this message translates to:
  /// **'港'**
  String get scKindPort;

  /// No description provided for @scKindAirport.
  ///
  /// In ja, this message translates to:
  /// **'空港'**
  String get scKindAirport;

  /// No description provided for @scKindCustoms.
  ///
  /// In ja, this message translates to:
  /// **'通関'**
  String get scKindCustoms;

  /// No description provided for @scKindWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫'**
  String get scKindWarehouse;

  /// No description provided for @scKindDc.
  ///
  /// In ja, this message translates to:
  /// **'配送センター'**
  String get scKindDc;

  /// No description provided for @scKindCustomer.
  ///
  /// In ja, this message translates to:
  /// **'顧客'**
  String get scKindCustomer;

  /// No description provided for @scKindHub.
  ///
  /// In ja, this message translates to:
  /// **'中継拠点'**
  String get scKindHub;

  /// No description provided for @scModeSea.
  ///
  /// In ja, this message translates to:
  /// **'船便'**
  String get scModeSea;

  /// No description provided for @scModeAir.
  ///
  /// In ja, this message translates to:
  /// **'航空便'**
  String get scModeAir;

  /// No description provided for @scModeTruck.
  ///
  /// In ja, this message translates to:
  /// **'トラック'**
  String get scModeTruck;

  /// No description provided for @scModeRail.
  ///
  /// In ja, this message translates to:
  /// **'鉄道'**
  String get scModeRail;

  /// No description provided for @scModeCourier.
  ///
  /// In ja, this message translates to:
  /// **'宅配・クーリエ'**
  String get scModeCourier;

  /// No description provided for @scModeInternal.
  ///
  /// In ja, this message translates to:
  /// **'社内移動'**
  String get scModeInternal;

  /// No description provided for @scRiskLow.
  ///
  /// In ja, this message translates to:
  /// **'低'**
  String get scRiskLow;

  /// No description provided for @scRiskMedium.
  ///
  /// In ja, this message translates to:
  /// **'中'**
  String get scRiskMedium;

  /// No description provided for @scRiskHigh.
  ///
  /// In ja, this message translates to:
  /// **'高'**
  String get scRiskHigh;

  /// No description provided for @scRiskCritical.
  ///
  /// In ja, this message translates to:
  /// **'重大'**
  String get scRiskCritical;

  /// No description provided for @scScenario.
  ///
  /// In ja, this message translates to:
  /// **'シナリオ'**
  String get scScenario;

  /// No description provided for @scCurrentConditions.
  ///
  /// In ja, this message translates to:
  /// **'現在条件'**
  String get scCurrentConditions;

  /// No description provided for @scScenarioName.
  ///
  /// In ja, this message translates to:
  /// **'シナリオ名'**
  String get scScenarioName;

  /// No description provided for @scSuppliersUsed.
  ///
  /// In ja, this message translates to:
  /// **'使う仕入先'**
  String get scSuppliersUsed;

  /// No description provided for @scRouteChoice.
  ///
  /// In ja, this message translates to:
  /// **'物流'**
  String get scRouteChoice;

  /// No description provided for @scRouteCurrent.
  ///
  /// In ja, this message translates to:
  /// **'現在のルート'**
  String get scRouteCurrent;

  /// No description provided for @scRouteCheapest.
  ///
  /// In ja, this message translates to:
  /// **'最安'**
  String get scRouteCheapest;

  /// No description provided for @scRouteFastest.
  ///
  /// In ja, this message translates to:
  /// **'最速'**
  String get scRouteFastest;

  /// No description provided for @scSupplierChoice.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の選び方'**
  String get scSupplierChoice;

  /// No description provided for @scChoiceCurrent.
  ///
  /// In ja, this message translates to:
  /// **'現在の仕入先'**
  String get scChoiceCurrent;

  /// No description provided for @scChoiceCheapest.
  ///
  /// In ja, this message translates to:
  /// **'利益が最大'**
  String get scChoiceCheapest;

  /// No description provided for @scChoiceFastest.
  ///
  /// In ja, this message translates to:
  /// **'納期が最短'**
  String get scChoiceFastest;

  /// No description provided for @scChanges.
  ///
  /// In ja, this message translates to:
  /// **'変更する条件（±%）'**
  String get scChanges;

  /// No description provided for @scChangeHint.
  ///
  /// In ja, this message translates to:
  /// **'例: +10 は10%上がる、-5 は5%下がる'**
  String get scChangeHint;

  /// No description provided for @scPriceChange.
  ///
  /// In ja, this message translates to:
  /// **'仕入価格'**
  String get scPriceChange;

  /// No description provided for @scFreightChange.
  ///
  /// In ja, this message translates to:
  /// **'送料（全体）'**
  String get scFreightChange;

  /// No description provided for @scSeaChange.
  ///
  /// In ja, this message translates to:
  /// **'海上運賃'**
  String get scSeaChange;

  /// No description provided for @scAirChange.
  ///
  /// In ja, this message translates to:
  /// **'航空運賃'**
  String get scAirChange;

  /// No description provided for @scTariffChange.
  ///
  /// In ja, this message translates to:
  /// **'関税'**
  String get scTariffChange;

  /// No description provided for @scCustomsChange.
  ///
  /// In ja, this message translates to:
  /// **'通関費'**
  String get scCustomsChange;

  /// No description provided for @scWarehouseChange.
  ///
  /// In ja, this message translates to:
  /// **'倉庫費'**
  String get scWarehouseChange;

  /// No description provided for @scLaborChange.
  ///
  /// In ja, this message translates to:
  /// **'人件費'**
  String get scLaborChange;

  /// No description provided for @scOverheadChange.
  ///
  /// In ja, this message translates to:
  /// **'共通経費'**
  String get scOverheadChange;

  /// No description provided for @scFxChange.
  ///
  /// In ja, this message translates to:
  /// **'為替（外貨高）'**
  String get scFxChange;

  /// No description provided for @scSalesPriceChange.
  ///
  /// In ja, this message translates to:
  /// **'販売価格'**
  String get scSalesPriceChange;

  /// No description provided for @scVolumeChange.
  ///
  /// In ja, this message translates to:
  /// **'販売数量'**
  String get scVolumeChange;

  /// No description provided for @scRatesBySupplier.
  ///
  /// In ja, this message translates to:
  /// **'掛率の変更'**
  String get scRatesBySupplier;

  /// No description provided for @scRateNow.
  ///
  /// In ja, this message translates to:
  /// **'現在 {rate}'**
  String scRateNow(String rate);

  /// No description provided for @scAddSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を追加（試算）'**
  String get scAddSupplier;

  /// No description provided for @scAddedSupplier.
  ///
  /// In ja, this message translates to:
  /// **'追加する仕入先'**
  String get scAddedSupplier;

  /// No description provided for @scApplyRiskEvents.
  ///
  /// In ja, this message translates to:
  /// **'登録済みのリスクを反映'**
  String get scApplyRiskEvents;

  /// No description provided for @scRun.
  ///
  /// In ja, this message translates to:
  /// **'シミュレーション実行'**
  String get scRun;

  /// No description provided for @scSaveScenario.
  ///
  /// In ja, this message translates to:
  /// **'シナリオを保存'**
  String get scSaveScenario;

  /// No description provided for @scScenarioSaved.
  ///
  /// In ja, this message translates to:
  /// **'シナリオを保存しました'**
  String get scScenarioSaved;

  /// No description provided for @scAddToCompare.
  ///
  /// In ja, this message translates to:
  /// **'比較に追加'**
  String get scAddToCompare;

  /// No description provided for @scCompare.
  ///
  /// In ja, this message translates to:
  /// **'比較（最大5件）'**
  String get scCompare;

  /// No description provided for @scRunCompare.
  ///
  /// In ja, this message translates to:
  /// **'比較する'**
  String get scRunCompare;

  /// No description provided for @scClearCompare.
  ///
  /// In ja, this message translates to:
  /// **'クリア'**
  String get scClearCompare;

  /// No description provided for @scCompareFull.
  ///
  /// In ja, this message translates to:
  /// **'比較できるのは5件までです'**
  String get scCompareFull;

  /// No description provided for @scResultTitle.
  ///
  /// In ja, this message translates to:
  /// **'シナリオ: {name}'**
  String scResultTitle(String name);

  /// No description provided for @scProductChanges.
  ///
  /// In ja, this message translates to:
  /// **'商品別の変化'**
  String get scProductChanges;

  /// No description provided for @scNotBest.
  ///
  /// In ja, this message translates to:
  /// **'どれが最良かはシステムでは決めません。利益・納期・リスクを見て判断してください。'**
  String get scNotBest;

  /// No description provided for @scHighRisks.
  ///
  /// In ja, this message translates to:
  /// **'高リスク'**
  String get scHighRisks;

  /// No description provided for @scOverCapacity.
  ///
  /// In ja, this message translates to:
  /// **'容量超過'**
  String get scOverCapacity;

  /// No description provided for @scRiskTitle.
  ///
  /// In ja, this message translates to:
  /// **'リスク一覧'**
  String get scRiskTitle;

  /// No description provided for @scRiskRuleNote.
  ///
  /// In ja, this message translates to:
  /// **'リスク値は設定値・登録リスク・容量・単独供給・遅延率・不良率から計算した説明可能なルールです。'**
  String get scRiskRuleNote;

  /// No description provided for @scRiskEvents.
  ///
  /// In ja, this message translates to:
  /// **'登録済みのリスク'**
  String get scRiskEvents;

  /// No description provided for @scAddRiskEvent.
  ///
  /// In ja, this message translates to:
  /// **'リスクを登録'**
  String get scAddRiskEvent;

  /// No description provided for @scRiskEventTitle.
  ///
  /// In ja, this message translates to:
  /// **'内容'**
  String get scRiskEventTitle;

  /// No description provided for @scRiskKind.
  ///
  /// In ja, this message translates to:
  /// **'種類'**
  String get scRiskKind;

  /// No description provided for @scSeverity.
  ///
  /// In ja, this message translates to:
  /// **'深刻度'**
  String get scSeverity;

  /// No description provided for @scStartsOn.
  ///
  /// In ja, this message translates to:
  /// **'開始日'**
  String get scStartsOn;

  /// No description provided for @scEndsOn.
  ///
  /// In ja, this message translates to:
  /// **'終了日'**
  String get scEndsOn;

  /// No description provided for @scPriceMultiplier.
  ///
  /// In ja, this message translates to:
  /// **'価格倍率'**
  String get scPriceMultiplier;

  /// No description provided for @scCostMultiplier.
  ///
  /// In ja, this message translates to:
  /// **'費用倍率'**
  String get scCostMultiplier;

  /// No description provided for @scCapacityMultiplier.
  ///
  /// In ja, this message translates to:
  /// **'容量倍率'**
  String get scCapacityMultiplier;

  /// No description provided for @scDelayDays.
  ///
  /// In ja, this message translates to:
  /// **'遅延日数'**
  String get scDelayDays;

  /// No description provided for @scTarget.
  ///
  /// In ja, this message translates to:
  /// **'対象'**
  String get scTarget;

  /// No description provided for @scReasonLevel.
  ///
  /// In ja, this message translates to:
  /// **'設定値: {level}'**
  String scReasonLevel(String level);

  /// No description provided for @scReasonSole.
  ///
  /// In ja, this message translates to:
  /// **'単独供給 {count}品目'**
  String scReasonSole(String count);

  /// No description provided for @scReasonEvent.
  ///
  /// In ja, this message translates to:
  /// **'登録リスク: {kind}'**
  String scReasonEvent(String kind);

  /// No description provided for @scReasonLate.
  ///
  /// In ja, this message translates to:
  /// **'遅延率 {rate}%'**
  String scReasonLate(String rate);

  /// No description provided for @scReasonDefect.
  ///
  /// In ja, this message translates to:
  /// **'不良率 {rate}%'**
  String scReasonDefect(String rate);

  /// No description provided for @scReasonLoadExceeded.
  ///
  /// In ja, this message translates to:
  /// **'容量超過'**
  String get scReasonLoadExceeded;

  /// No description provided for @scReasonLoadBusy.
  ///
  /// In ja, this message translates to:
  /// **'容量逼迫'**
  String get scReasonLoadBusy;

  /// No description provided for @scReasonNoAlt.
  ///
  /// In ja, this message translates to:
  /// **'代替経路なし'**
  String get scReasonNoAlt;

  /// No description provided for @scReasonLongLead.
  ///
  /// In ja, this message translates to:
  /// **'長い納期 {days}日'**
  String scReasonLongLead(String days);

  /// No description provided for @scReasonCrossBorder.
  ///
  /// In ja, this message translates to:
  /// **'国境をまたぐ'**
  String get scReasonCrossBorder;

  /// No description provided for @scEvSupplierStop.
  ///
  /// In ja, this message translates to:
  /// **'仕入先停止'**
  String get scEvSupplierStop;

  /// No description provided for @scEvSupplierPrice.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の値上げ'**
  String get scEvSupplierPrice;

  /// No description provided for @scEvSupplierDelay.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の納期遅延'**
  String get scEvSupplierDelay;

  /// No description provided for @scEvRouteStop.
  ///
  /// In ja, this message translates to:
  /// **'ルート停止'**
  String get scEvRouteStop;

  /// No description provided for @scEvModeStop.
  ///
  /// In ja, this message translates to:
  /// **'輸送手段の停止'**
  String get scEvModeStop;

  /// No description provided for @scEvPortStop.
  ///
  /// In ja, this message translates to:
  /// **'港湾停止'**
  String get scEvPortStop;

  /// No description provided for @scEvAirportStop.
  ///
  /// In ja, this message translates to:
  /// **'空港停止'**
  String get scEvAirportStop;

  /// No description provided for @scEvCustomsDelay.
  ///
  /// In ja, this message translates to:
  /// **'通関遅延'**
  String get scEvCustomsDelay;

  /// No description provided for @scEvWarehouseCapacity.
  ///
  /// In ja, this message translates to:
  /// **'倉庫容量不足'**
  String get scEvWarehouseCapacity;

  /// No description provided for @scEvWarehouseStop.
  ///
  /// In ja, this message translates to:
  /// **'倉庫停止'**
  String get scEvWarehouseStop;

  /// No description provided for @scEvDomesticStop.
  ///
  /// In ja, this message translates to:
  /// **'国内配送停止'**
  String get scEvDomesticStop;

  /// No description provided for @scEvStaffShortage.
  ///
  /// In ja, this message translates to:
  /// **'人員不足'**
  String get scEvStaffShortage;

  /// No description provided for @scEvCostSpike.
  ///
  /// In ja, this message translates to:
  /// **'コスト急増'**
  String get scEvCostSpike;

  /// No description provided for @scRiskKindSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get scRiskKindSupplier;

  /// No description provided for @scRiskKindNode.
  ///
  /// In ja, this message translates to:
  /// **'拠点'**
  String get scRiskKindNode;

  /// No description provided for @scRiskKindRoute.
  ///
  /// In ja, this message translates to:
  /// **'ルート'**
  String get scRiskKindRoute;

  /// No description provided for @scNoRisks.
  ///
  /// In ja, this message translates to:
  /// **'リスクの対象がまだありません'**
  String get scNoRisks;

  /// No description provided for @scLoadsTitle.
  ///
  /// In ja, this message translates to:
  /// **'容量と負荷'**
  String get scLoadsTitle;

  /// No description provided for @scStatusOk.
  ///
  /// In ja, this message translates to:
  /// **'余裕'**
  String get scStatusOk;

  /// No description provided for @scStatusBusy.
  ///
  /// In ja, this message translates to:
  /// **'逼迫'**
  String get scStatusBusy;

  /// No description provided for @scStatusExceeded.
  ///
  /// In ja, this message translates to:
  /// **'容量超過'**
  String get scStatusExceeded;

  /// No description provided for @scStatusNoCapacity.
  ///
  /// In ja, this message translates to:
  /// **'容量未設定'**
  String get scStatusNoCapacity;

  /// No description provided for @scStatusStopped.
  ///
  /// In ja, this message translates to:
  /// **'停止'**
  String get scStatusStopped;

  /// No description provided for @scAlternative.
  ///
  /// In ja, this message translates to:
  /// **'代替あり'**
  String get scAlternative;

  /// No description provided for @scNoAlternative.
  ///
  /// In ja, this message translates to:
  /// **'代替なし'**
  String get scNoAlternative;

  /// No description provided for @scPerMonth.
  ///
  /// In ja, this message translates to:
  /// **'{units}個/月'**
  String scPerMonth(String units);

  /// No description provided for @scLoadPercent.
  ///
  /// In ja, this message translates to:
  /// **'負荷 {percent}'**
  String scLoadPercent(String percent);

  /// No description provided for @scDisruptionTitle.
  ///
  /// In ja, this message translates to:
  /// **'障害シミュレーション'**
  String get scDisruptionTitle;

  /// No description provided for @scDisruptionTarget.
  ///
  /// In ja, this message translates to:
  /// **'止まるもの'**
  String get scDisruptionTarget;

  /// No description provided for @scDisruptionDays.
  ///
  /// In ja, this message translates to:
  /// **'日数'**
  String get scDisruptionDays;

  /// No description provided for @scDisruptionKind.
  ///
  /// In ja, this message translates to:
  /// **'障害の種類'**
  String get scDisruptionKind;

  /// No description provided for @scStop.
  ///
  /// In ja, this message translates to:
  /// **'停止'**
  String get scStop;

  /// No description provided for @scDelay.
  ///
  /// In ja, this message translates to:
  /// **'遅延'**
  String get scDelay;

  /// No description provided for @scRunDisruption.
  ///
  /// In ja, this message translates to:
  /// **'影響を計算'**
  String get scRunDisruption;

  /// No description provided for @scImpact.
  ///
  /// In ja, this message translates to:
  /// **'利益への影響'**
  String get scImpact;

  /// No description provided for @scExtraCost.
  ///
  /// In ja, this message translates to:
  /// **'追加費用'**
  String get scExtraCost;

  /// No description provided for @scLostProfit.
  ///
  /// In ja, this message translates to:
  /// **'販売機会損失'**
  String get scLostProfit;

  /// No description provided for @scLostUnits.
  ///
  /// In ja, this message translates to:
  /// **'欠品数'**
  String get scLostUnits;

  /// No description provided for @scRerouted.
  ///
  /// In ja, this message translates to:
  /// **'代替輸送'**
  String get scRerouted;

  /// No description provided for @scCoverage.
  ///
  /// In ja, this message translates to:
  /// **'在庫で{days}日分'**
  String scCoverage(String days);

  /// No description provided for @scNoAlternativeRoute.
  ///
  /// In ja, this message translates to:
  /// **'代替ルートなし'**
  String get scNoAlternativeRoute;

  /// No description provided for @scAlternativeVia.
  ///
  /// In ja, this message translates to:
  /// **'代替: {name}'**
  String scAlternativeVia(String name);

  /// No description provided for @scNoLoads.
  ///
  /// In ja, this message translates to:
  /// **'まだ物の流れがありません。ルートと数量を登録してください。'**
  String get scNoLoads;

  /// No description provided for @scSavedScenarios.
  ///
  /// In ja, this message translates to:
  /// **'保存したシナリオ'**
  String get scSavedScenarios;

  /// No description provided for @scRunHistory.
  ///
  /// In ja, this message translates to:
  /// **'実行履歴'**
  String get scRunHistory;

  /// No description provided for @scRunAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度実行'**
  String get scRunAgain;

  /// No description provided for @scNoScenarios.
  ///
  /// In ja, this message translates to:
  /// **'保存したシナリオはありません'**
  String get scNoScenarios;

  /// No description provided for @scNoRuns.
  ///
  /// In ja, this message translates to:
  /// **'実行履歴はありません'**
  String get scNoRuns;

  /// No description provided for @scRunKindBaseline.
  ///
  /// In ja, this message translates to:
  /// **'現在'**
  String get scRunKindBaseline;

  /// No description provided for @scRunKindScenario.
  ///
  /// In ja, this message translates to:
  /// **'シナリオ'**
  String get scRunKindScenario;

  /// No description provided for @scRunKindCompare.
  ///
  /// In ja, this message translates to:
  /// **'比較'**
  String get scRunKindCompare;

  /// No description provided for @scRunKindDisruption.
  ///
  /// In ja, this message translates to:
  /// **'障害'**
  String get scRunKindDisruption;

  /// No description provided for @scRunKindProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get scRunKindProduct;

  /// No description provided for @scRunKindPurchaseCheck.
  ///
  /// In ja, this message translates to:
  /// **'発注前チェック'**
  String get scRunKindPurchaseCheck;

  /// No description provided for @scProductCard.
  ///
  /// In ja, this message translates to:
  /// **'原価・利益'**
  String get scProductCard;

  /// No description provided for @scOpenComparison.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を比較'**
  String get scOpenComparison;

  /// No description provided for @scNoTerms.
  ///
  /// In ja, this message translates to:
  /// **'この商品の仕入条件がまだありません'**
  String get scNoTerms;

  /// No description provided for @scProfitWarning.
  ///
  /// In ja, this message translates to:
  /// **'利益の警告'**
  String get scProfitWarning;

  /// No description provided for @scProfitWarningBody.
  ///
  /// In ja, this message translates to:
  /// **'今回の条件では利益率が {before} → {after} に変わります。'**
  String scProfitWarningBody(String before, String after);

  /// No description provided for @scWarnMarginLow.
  ///
  /// In ja, this message translates to:
  /// **'利益率が基準を下回ります'**
  String get scWarnMarginLow;

  /// No description provided for @scWarnMarginDrop.
  ///
  /// In ja, this message translates to:
  /// **'利益率が大きく下がります'**
  String get scWarnMarginDrop;

  /// No description provided for @scWarnLoss.
  ///
  /// In ja, this message translates to:
  /// **'赤字です'**
  String get scWarnLoss;

  /// No description provided for @scCauses.
  ///
  /// In ja, this message translates to:
  /// **'原因'**
  String get scCauses;

  /// No description provided for @scContinueOrder.
  ///
  /// In ja, this message translates to:
  /// **'発注を続ける'**
  String get scContinueOrder;

  /// No description provided for @scBackToEdit.
  ///
  /// In ja, this message translates to:
  /// **'戻る'**
  String get scBackToEdit;

  /// No description provided for @scNoteNoRoute.
  ///
  /// In ja, this message translates to:
  /// **'ルート未登録（物流費なし）'**
  String get scNoteNoRoute;

  /// No description provided for @scNoteNoWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量未設定'**
  String get scNoteNoWeight;

  /// No description provided for @scNoteNoVolume.
  ///
  /// In ja, this message translates to:
  /// **'数量なし（1個で計算）'**
  String get scNoteNoVolume;

  /// No description provided for @scNoteNoPrice.
  ///
  /// In ja, this message translates to:
  /// **'仕入価格なし'**
  String get scNoteNoPrice;

  /// No description provided for @scNoteNoFx.
  ///
  /// In ja, this message translates to:
  /// **'為替レートなし'**
  String get scNoteNoFx;

  /// No description provided for @scNoteNoTariff.
  ///
  /// In ja, this message translates to:
  /// **'関税ルールなし'**
  String get scNoteNoTariff;

  /// No description provided for @scNoteFixed.
  ///
  /// In ja, this message translates to:
  /// **'固定費を配賦できません'**
  String get scNoteFixed;

  /// No description provided for @scHypothetical.
  ///
  /// In ja, this message translates to:
  /// **'試算用'**
  String get scHypothetical;

  /// No description provided for @scManageOnly.
  ///
  /// In ja, this message translates to:
  /// **'編集には supply_chain.manage 権限が必要です'**
  String get scManageOnly;

  /// No description provided for @scRecalculate.
  ///
  /// In ja, this message translates to:
  /// **'再計算'**
  String get scRecalculate;

  /// No description provided for @scBlocked.
  ///
  /// In ja, this message translates to:
  /// **'使用不可'**
  String get scBlocked;

  /// No description provided for @scErrorRouteLegs.
  ///
  /// In ja, this message translates to:
  /// **'区間がつながっていません（次の区間は前の到着地から出発してください）'**
  String get scErrorRouteLegs;

  /// No description provided for @scErrorNameRequired.
  ///
  /// In ja, this message translates to:
  /// **'名称を入力してください'**
  String get scErrorNameRequired;

  /// No description provided for @scNoChange.
  ///
  /// In ja, this message translates to:
  /// **'変化はありません'**
  String get scNoChange;

  /// No description provided for @aiFieldProduct.
  ///
  /// In ja, this message translates to:
  /// **'自社商品'**
  String get aiFieldProduct;

  /// No description provided for @aiBandAuto.
  ///
  /// In ja, this message translates to:
  /// **'自動候補'**
  String get aiBandAuto;

  /// No description provided for @aiBandReview.
  ///
  /// In ja, this message translates to:
  /// **'確認推奨'**
  String get aiBandReview;

  /// No description provided for @aiBandHuman.
  ///
  /// In ja, this message translates to:
  /// **'要確認'**
  String get aiBandHuman;

  /// No description provided for @aiSaved.
  ///
  /// In ja, this message translates to:
  /// **'しきい値を保存しました'**
  String get aiSaved;

  /// No description provided for @featAiSettings.
  ///
  /// In ja, this message translates to:
  /// **'AI設定'**
  String get featAiSettings;

  /// No description provided for @featAiSettingsDesc.
  ///
  /// In ja, this message translates to:
  /// **'読み取りの確信度のしきい値'**
  String get featAiSettingsDesc;

  /// No description provided for @aiSettingsIntro.
  ///
  /// In ja, this message translates to:
  /// **'書類の読み取りは項目ごとに確信度を持ちます（AIの2回の読みの一致、JANのチェック数字、商品名と品番の分け方、数量×単価＝金額などから計算）。確信度がどの帯に入るかで、自動候補・確認推奨・要確認に分かれます。'**
  String get aiSettingsIntro;

  /// No description provided for @aiAutoThreshold.
  ///
  /// In ja, this message translates to:
  /// **'自動候補の下限'**
  String get aiAutoThreshold;

  /// No description provided for @aiReviewThreshold.
  ///
  /// In ja, this message translates to:
  /// **'確認推奨の下限（これ未満は要確認）'**
  String get aiReviewThreshold;

  /// No description provided for @aiExample.
  ///
  /// In ja, this message translates to:
  /// **'例'**
  String get aiExample;

  /// No description provided for @featDocExceptions.
  ///
  /// In ja, this message translates to:
  /// **'書類の差異'**
  String get featDocExceptions;

  /// No description provided for @featDocExceptionsDesc.
  ///
  /// In ja, this message translates to:
  /// **'発注・請求書・納品・検品の食い違い'**
  String get featDocExceptionsDesc;

  /// No description provided for @docFlagNotOrdered.
  ///
  /// In ja, this message translates to:
  /// **'発注にない商品'**
  String get docFlagNotOrdered;

  /// No description provided for @docFlagNotInvoiced.
  ///
  /// In ja, this message translates to:
  /// **'請求書にない'**
  String get docFlagNotInvoiced;

  /// No description provided for @docFlagInvoiceQty.
  ///
  /// In ja, this message translates to:
  /// **'請求数量が発注と違う'**
  String get docFlagInvoiceQty;

  /// No description provided for @docFlagInvoicePrice.
  ///
  /// In ja, this message translates to:
  /// **'請求単価が発注と違う'**
  String get docFlagInvoicePrice;

  /// No description provided for @docFlagShortDelivery.
  ///
  /// In ja, this message translates to:
  /// **'請求より受領が少ない'**
  String get docFlagShortDelivery;

  /// No description provided for @docFlagInspectShort.
  ///
  /// In ja, this message translates to:
  /// **'検品数が受領より少ない'**
  String get docFlagInspectShort;

  /// No description provided for @docFlagDefective.
  ///
  /// In ja, this message translates to:
  /// **'不良あり'**
  String get docFlagDefective;

  /// No description provided for @docInvoiceOpen.
  ///
  /// In ja, this message translates to:
  /// **'未照合'**
  String get docInvoiceOpen;

  /// No description provided for @docInvoiceMatched.
  ///
  /// In ja, this message translates to:
  /// **'一致'**
  String get docInvoiceMatched;

  /// No description provided for @docInvoiceMismatch.
  ///
  /// In ja, this message translates to:
  /// **'差異あり'**
  String get docInvoiceMismatch;

  /// No description provided for @docInvoiceApproved.
  ///
  /// In ja, this message translates to:
  /// **'承認済み'**
  String get docInvoiceApproved;

  /// No description provided for @docInvoiceVoid.
  ///
  /// In ja, this message translates to:
  /// **'無効'**
  String get docInvoiceVoid;

  /// No description provided for @docMatchOk.
  ///
  /// In ja, this message translates to:
  /// **'照合OK'**
  String get docMatchOk;

  /// No description provided for @docMatchMismatch.
  ///
  /// In ja, this message translates to:
  /// **'差異あり'**
  String get docMatchMismatch;

  /// No description provided for @docMatchPending.
  ///
  /// In ja, this message translates to:
  /// **'請求書待ち'**
  String get docMatchPending;

  /// No description provided for @docMatchTitle.
  ///
  /// In ja, this message translates to:
  /// **'書類照合'**
  String get docMatchTitle;

  /// No description provided for @docAddInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書を登録'**
  String get docAddInvoice;

  /// No description provided for @docTolerance.
  ///
  /// In ja, this message translates to:
  /// **'許容差'**
  String get docTolerance;

  /// No description provided for @docToleranceQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get docToleranceQty;

  /// No description provided for @docTolerancePrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get docTolerancePrice;

  /// No description provided for @docOrder.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get docOrder;

  /// No description provided for @docInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get docInvoice;

  /// No description provided for @docDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品'**
  String get docDelivery;

  /// No description provided for @docReceived.
  ///
  /// In ja, this message translates to:
  /// **'受領'**
  String get docReceived;

  /// No description provided for @docInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get docInspection;

  /// No description provided for @docOrderAmount.
  ///
  /// In ja, this message translates to:
  /// **'発注額'**
  String get docOrderAmount;

  /// No description provided for @docInvoiceAmount.
  ///
  /// In ja, this message translates to:
  /// **'請求額'**
  String get docInvoiceAmount;

  /// No description provided for @docDifference.
  ///
  /// In ja, this message translates to:
  /// **'差額'**
  String get docDifference;

  /// No description provided for @docFailedShort.
  ///
  /// In ja, this message translates to:
  /// **'不良{n}'**
  String docFailedShort(String n);

  /// No description provided for @docUnitPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get docUnitPrice;

  /// No description provided for @docApproved.
  ///
  /// In ja, this message translates to:
  /// **'承認しました（仕入条件{n}件を更新）'**
  String docApproved(int n);

  /// No description provided for @docInvoices.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get docInvoices;

  /// No description provided for @docNoInvoices.
  ///
  /// In ja, this message translates to:
  /// **'請求書はまだありません'**
  String get docNoInvoices;

  /// No description provided for @docLinesSuffix.
  ///
  /// In ja, this message translates to:
  /// **'行'**
  String get docLinesSuffix;

  /// No description provided for @docReadFromDocument.
  ///
  /// In ja, this message translates to:
  /// **'書類から読取'**
  String get docReadFromDocument;

  /// No description provided for @docApprove.
  ///
  /// In ja, this message translates to:
  /// **'承認'**
  String get docApprove;

  /// No description provided for @docVoid.
  ///
  /// In ja, this message translates to:
  /// **'無効にする'**
  String get docVoid;

  /// No description provided for @docInvoiceNumberRequired.
  ///
  /// In ja, this message translates to:
  /// **'請求書番号を入力してください'**
  String get docInvoiceNumberRequired;

  /// No description provided for @docSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get docSaved;

  /// No description provided for @docReadFromFile.
  ///
  /// In ja, this message translates to:
  /// **'請求書（PDF・写真・Excel）から読み取る'**
  String get docReadFromFile;

  /// No description provided for @docInvoiceNumber.
  ///
  /// In ja, this message translates to:
  /// **'請求書番号'**
  String get docInvoiceNumber;

  /// No description provided for @docInvoiceDate.
  ///
  /// In ja, this message translates to:
  /// **'請求日'**
  String get docInvoiceDate;

  /// No description provided for @docInvoiceTotal.
  ///
  /// In ja, this message translates to:
  /// **'請求合計'**
  String get docInvoiceTotal;

  /// No description provided for @docLines.
  ///
  /// In ja, this message translates to:
  /// **'明細'**
  String get docLines;

  /// No description provided for @docAddLine.
  ///
  /// In ja, this message translates to:
  /// **'明細を追加'**
  String get docAddLine;

  /// No description provided for @docSaveAndMatch.
  ///
  /// In ja, this message translates to:
  /// **'保存して照合'**
  String get docSaveAndMatch;

  /// No description provided for @docExceptionsTitle.
  ///
  /// In ja, this message translates to:
  /// **'書類の差異'**
  String get docExceptionsTitle;

  /// No description provided for @docNoExceptions.
  ///
  /// In ja, this message translates to:
  /// **'差異はありません'**
  String get docNoExceptions;

  /// No description provided for @docExceptionCount.
  ///
  /// In ja, this message translates to:
  /// **'要確認 {count}件'**
  String docExceptionCount(int count);

  /// No description provided for @docDeltaQty.
  ///
  /// In ja, this message translates to:
  /// **'数量 {n}'**
  String docDeltaQty(String n);

  /// No description provided for @docDeltaPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価 {n}'**
  String docDeltaPrice(String n);

  /// No description provided for @poDocumentMatch.
  ///
  /// In ja, this message translates to:
  /// **'書類照合'**
  String get poDocumentMatch;

  /// No description provided for @ntTabVersions.
  ///
  /// In ja, this message translates to:
  /// **'バージョン'**
  String get ntTabVersions;

  /// No description provided for @ntSnapshot.
  ///
  /// In ja, this message translates to:
  /// **'今の状態を保存'**
  String get ntSnapshot;

  /// No description provided for @ntSnapshotNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（例: 新書式対応）'**
  String get ntSnapshotNote;

  /// No description provided for @ntRestored.
  ///
  /// In ja, this message translates to:
  /// **'v{version}を戻しました（方言{dialects}件・見出し{aliases}件、衝突{conflicts}件）'**
  String ntRestored(int version, int dialects, int aliases, int conflicts);

  /// No description provided for @ntVersionTraining.
  ///
  /// In ja, this message translates to:
  /// **'事前学習'**
  String get ntVersionTraining;

  /// No description provided for @ntVersionRestore.
  ///
  /// In ja, this message translates to:
  /// **'復元'**
  String get ntVersionRestore;

  /// No description provided for @ntVersionManual.
  ///
  /// In ja, this message translates to:
  /// **'手動保存'**
  String get ntVersionManual;

  /// No description provided for @ntVersionsIntro.
  ///
  /// In ja, this message translates to:
  /// **'商社ごとの辞書（方言と列見出し）を番号付きで残します。学習するたびに自動で保存され、上書きはされません。古いバージョンを戻すと、今の辞書に足りない分だけを追加します（今と違う意味の書き方は上書きせず衝突として報告）。'**
  String get ntVersionsIntro;

  /// No description provided for @ntNoVersions.
  ///
  /// In ja, this message translates to:
  /// **'まだバージョンはありません'**
  String get ntNoVersions;

  /// No description provided for @ntVersionCounts.
  ///
  /// In ja, this message translates to:
  /// **'方言{dialects}・見出し{aliases}'**
  String ntVersionCounts(int dialects, int aliases);

  /// No description provided for @ntVersionCurrent.
  ///
  /// In ja, this message translates to:
  /// **'現在'**
  String get ntVersionCurrent;

  /// No description provided for @ntRestore.
  ///
  /// In ja, this message translates to:
  /// **'戻す'**
  String get ntRestore;

  /// No description provided for @syncSent.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を送信しました'**
  String syncSent(int count);

  /// No description provided for @syncOffline.
  ///
  /// In ja, this message translates to:
  /// **'オフライン — 記録は端末に保存し、通信が戻ったら送ります（未送信 {count}件）'**
  String syncOffline(int count);

  /// No description provided for @syncPending.
  ///
  /// In ja, this message translates to:
  /// **'未送信の記録 {count}件'**
  String syncPending(int count);

  /// No description provided for @syncNow.
  ///
  /// In ja, this message translates to:
  /// **'今すぐ送信'**
  String get syncNow;

  /// No description provided for @syncRefused.
  ///
  /// In ja, this message translates to:
  /// **'送信できなかった記録: {reason}'**
  String syncRefused(String reason);

  /// No description provided for @syncDismiss.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get syncDismiss;

  /// No description provided for @errorOffline.
  ///
  /// In ja, this message translates to:
  /// **'通信できません。確定は通信が戻ってから行ってください（数え・検品の記録は端末に保存されます）。'**
  String get errorOffline;

  /// No description provided for @featProductLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品の写真'**
  String get featProductLibrary;

  /// No description provided for @featProductLibraryDesc.
  ///
  /// In ja, this message translates to:
  /// **'商品ごとの写真。先頭の写真が商品名の前に表示されます'**
  String get featProductLibraryDesc;

  /// No description provided for @plSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'商品名・JAN・品番・メーカーで検索'**
  String get plSearchHint;

  /// No description provided for @plWithoutImages.
  ///
  /// In ja, this message translates to:
  /// **'写真なしのみ'**
  String get plWithoutImages;

  /// No description provided for @plNoProducts.
  ///
  /// In ja, this message translates to:
  /// **'該当する商品がありません'**
  String get plNoProducts;

  /// No description provided for @plImageCount.
  ///
  /// In ja, this message translates to:
  /// **'写真{count}枚'**
  String plImageCount(int count);

  /// No description provided for @plNoImages.
  ///
  /// In ja, this message translates to:
  /// **'写真がまだありません'**
  String get plNoImages;

  /// No description provided for @plAddPhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真を追加'**
  String get plAddPhoto;

  /// No description provided for @plFromCamera.
  ///
  /// In ja, this message translates to:
  /// **'カメラで撮る'**
  String get plFromCamera;

  /// No description provided for @plFromGallery.
  ///
  /// In ja, this message translates to:
  /// **'写真を選ぶ'**
  String get plFromGallery;

  /// No description provided for @plPutFirst.
  ///
  /// In ja, this message translates to:
  /// **'先頭に置く（商品名の前に表示）'**
  String get plPutFirst;

  /// No description provided for @plFace.
  ///
  /// In ja, this message translates to:
  /// **'表紙'**
  String get plFace;

  /// No description provided for @plMakeFace.
  ///
  /// In ja, this message translates to:
  /// **'先頭にする'**
  String get plMakeFace;

  /// No description provided for @plWithdraw.
  ///
  /// In ja, this message translates to:
  /// **'取り下げ'**
  String get plWithdraw;

  /// No description provided for @plWithdrawConfirm.
  ///
  /// In ja, this message translates to:
  /// **'この写真を取り下げますか？（記録は残ります）'**
  String get plWithdrawConfirm;

  /// No description provided for @plUploaded.
  ///
  /// In ja, this message translates to:
  /// **'写真を追加しました'**
  String get plUploaded;

  /// No description provided for @plReorderHint.
  ///
  /// In ja, this message translates to:
  /// **'ドラッグで並べ替えできます。先頭の写真（表紙）が、入荷・検品・棚入れ・ピッキング・出荷・発注などの画面で商品名の前に表示されます。'**
  String get plReorderHint;

  /// No description provided for @plFaceHint.
  ///
  /// In ja, this message translates to:
  /// **'先頭の写真（表紙）が、各画面で商品名の前に表示されます。'**
  String get plFaceHint;

  /// No description provided for @plGalleryTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品の写真'**
  String get plGalleryTitle;

  /// No description provided for @plOpenLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品の写真'**
  String get plOpenLibrary;

  /// No description provided for @plTabPhotos.
  ///
  /// In ja, this message translates to:
  /// **'写真'**
  String get plTabPhotos;

  /// No description provided for @plTabAttributes.
  ///
  /// In ja, this message translates to:
  /// **'属性'**
  String get plTabAttributes;

  /// No description provided for @plTabSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先別'**
  String get plTabSuppliers;

  /// No description provided for @plAttributesHint.
  ///
  /// In ja, this message translates to:
  /// **'自社の値です。仕入先ごとの書き方（例: カラー「BK」）は「仕入先の呼び名」に並び、読み取りのときに自社の値（色「黒」）に置き換えられます。'**
  String get plAttributesHint;

  /// No description provided for @plAttrNew.
  ///
  /// In ja, this message translates to:
  /// **'属性を追加'**
  String get plAttrNew;

  /// No description provided for @plAttrName.
  ///
  /// In ja, this message translates to:
  /// **'属性名'**
  String get plAttrName;

  /// No description provided for @plAttrUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位（任意）'**
  String get plAttrUnit;

  /// No description provided for @plAttrValue.
  ///
  /// In ja, this message translates to:
  /// **'値'**
  String get plAttrValue;

  /// No description provided for @plAttrHeading.
  ///
  /// In ja, this message translates to:
  /// **'見出し（例: カラー）'**
  String get plAttrHeading;

  /// No description provided for @plSuppliersHint.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごとの呼び名・品番・JAN・メーカーと属性の書き方。事前学習・取込・検品で確認したものが自動でたまります。'**
  String get plSuppliersHint;

  /// No description provided for @plNoSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'まだ仕入先の呼び名はありません'**
  String get plNoSuppliers;

  /// No description provided for @plSupplierAdd.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の呼び名を追加'**
  String get plSupplierAdd;

  /// No description provided for @plSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get plSupplier;

  /// No description provided for @plSupplierSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get plSupplierSaved;

  /// No description provided for @plWritings.
  ///
  /// In ja, this message translates to:
  /// **'これまでの書き方'**
  String get plWritings;

  /// No description provided for @plAdopt.
  ///
  /// In ja, this message translates to:
  /// **'自社の値にする'**
  String get plAdopt;

  /// No description provided for @plRemoveSupplierConfirm.
  ///
  /// In ja, this message translates to:
  /// **'{name} の呼び名と属性を外しますか？（読み取り用の辞書は残ります）'**
  String plRemoveSupplierConfirm(String name);

  /// No description provided for @ntFieldAttr.
  ///
  /// In ja, this message translates to:
  /// **'属性'**
  String get ntFieldAttr;

  /// No description provided for @ntAttr.
  ///
  /// In ja, this message translates to:
  /// **'属性: {name}'**
  String ntAttr(String name);

  /// No description provided for @ntLearnedLibrary.
  ///
  /// In ja, this message translates to:
  /// **'学習済み：仕入先の呼び名{profiles}件・属性{attributes}件'**
  String ntLearnedLibrary(int profiles, int attributes);

  /// No description provided for @featNameFormats.
  ///
  /// In ja, this message translates to:
  /// **'商品様式'**
  String get featNameFormats;

  /// No description provided for @featNameFormatsDesc.
  ///
  /// In ja, this message translates to:
  /// **'表示名の組み立て方（様式）と、メーカー名・色などの呼び方を一括で変更'**
  String get featNameFormatsDesc;

  /// No description provided for @nfTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品様式'**
  String get nfTitle;

  /// No description provided for @nfTabFormats.
  ///
  /// In ja, this message translates to:
  /// **'様式'**
  String get nfTabFormats;

  /// No description provided for @nfTabMakers.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get nfTabMakers;

  /// No description provided for @nfTabValues.
  ///
  /// In ja, this message translates to:
  /// **'属性の値'**
  String get nfTabValues;

  /// No description provided for @nfIntro.
  ///
  /// In ja, this message translates to:
  /// **'表示名は「商品名」とメーカー・品番・サイズ・色などの部品から、選んだ様式で組み立てられます。様式を変えると、その様式を使う表示名がすべて作り直されます。手入力の表示名はそのまま残ります。'**
  String get nfIntro;

  /// No description provided for @nfDefault.
  ///
  /// In ja, this message translates to:
  /// **'既定'**
  String get nfDefault;

  /// No description provided for @nfProducts.
  ///
  /// In ja, this message translates to:
  /// **'{count}件の商品'**
  String nfProducts(int count);

  /// No description provided for @nfNew.
  ///
  /// In ja, this message translates to:
  /// **'様式を追加'**
  String get nfNew;

  /// No description provided for @nfEdit.
  ///
  /// In ja, this message translates to:
  /// **'様式の編集'**
  String get nfEdit;

  /// No description provided for @nfName.
  ///
  /// In ja, this message translates to:
  /// **'様式の名前'**
  String get nfName;

  /// No description provided for @nfTemplate.
  ///
  /// In ja, this message translates to:
  /// **'組み立て方'**
  String get nfTemplate;

  /// No description provided for @nfTemplateHint.
  ///
  /// In ja, this message translates to:
  /// **'「基本名」は必ず入れてください'**
  String get nfTemplateHint;

  /// No description provided for @nfInsert.
  ///
  /// In ja, this message translates to:
  /// **'差し込む項目（タップで追加）'**
  String get nfInsert;

  /// No description provided for @nfPartBase.
  ///
  /// In ja, this message translates to:
  /// **'基本名'**
  String get nfPartBase;

  /// No description provided for @nfPartMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get nfPartMaker;

  /// No description provided for @nfPartCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get nfPartCode;

  /// No description provided for @nfPartJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN'**
  String get nfPartJan;

  /// No description provided for @nfPartUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get nfPartUnit;

  /// No description provided for @nfSample.
  ///
  /// In ja, this message translates to:
  /// **'例'**
  String get nfSample;

  /// No description provided for @nfSampleBase.
  ///
  /// In ja, this message translates to:
  /// **'ボールペン'**
  String get nfSampleBase;

  /// No description provided for @nfSampleMaker.
  ///
  /// In ja, this message translates to:
  /// **'サンプル文具'**
  String get nfSampleMaker;

  /// No description provided for @nfSampleUnit.
  ///
  /// In ja, this message translates to:
  /// **'本'**
  String get nfSampleUnit;

  /// No description provided for @nfSampleColor.
  ///
  /// In ja, this message translates to:
  /// **'赤'**
  String get nfSampleColor;

  /// No description provided for @nfMakeDefault.
  ///
  /// In ja, this message translates to:
  /// **'新しい商品の既定の様式にする'**
  String get nfMakeDefault;

  /// No description provided for @nfPreview.
  ///
  /// In ja, this message translates to:
  /// **'実際の表示名の変わり方'**
  String get nfPreview;

  /// No description provided for @nfPreviewRefresh.
  ///
  /// In ja, this message translates to:
  /// **'確認'**
  String get nfPreviewRefresh;

  /// No description provided for @nfPreviewNone.
  ///
  /// In ja, this message translates to:
  /// **'この様式の商品はまだありません'**
  String get nfPreviewNone;

  /// No description provided for @nfNeedsBase.
  ///
  /// In ja, this message translates to:
  /// **'組み立て方に「基本名」を入れてください'**
  String get nfNeedsBase;

  /// No description provided for @nfNeedsName.
  ///
  /// In ja, this message translates to:
  /// **'様式の名前を入れてください'**
  String get nfNeedsName;

  /// No description provided for @nfSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました。{count}件の表示名を作り直しました'**
  String nfSaved(int count);

  /// No description provided for @nfSearchMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカーを検索（別表記でも可）'**
  String get nfSearchMaker;

  /// No description provided for @nfMakersHint.
  ///
  /// In ja, this message translates to:
  /// **'メーカー名を変えると、そのメーカーの商品名もすべて変わります。旧名は今後も同じメーカーとして読み取ります。'**
  String get nfMakersHint;

  /// No description provided for @nfRename.
  ///
  /// In ja, this message translates to:
  /// **'メーカー名を変える'**
  String get nfRename;

  /// No description provided for @nfNewName.
  ///
  /// In ja, this message translates to:
  /// **'新しい名前'**
  String get nfNewName;

  /// No description provided for @nfDialects.
  ///
  /// In ja, this message translates to:
  /// **'別表記{count}件'**
  String nfDialects(int count);

  /// No description provided for @nfMakerRenamed.
  ///
  /// In ja, this message translates to:
  /// **'{count}件の商品に反映しました'**
  String nfMakerRenamed(int count);

  /// No description provided for @nfValuesHint.
  ///
  /// In ja, this message translates to:
  /// **'属性の値の呼び方を一括で変えます（例：色「赤」→「レッド」）。その値を持つ商品の名前と、仕入先の書き方の対応も変わります。旧い値は今後も新しい値として読み取ります。'**
  String get nfValuesHint;

  /// No description provided for @nfAttribute.
  ///
  /// In ja, this message translates to:
  /// **'属性'**
  String get nfAttribute;

  /// No description provided for @nfFrom.
  ///
  /// In ja, this message translates to:
  /// **'今の値'**
  String get nfFrom;

  /// No description provided for @nfTo.
  ///
  /// In ja, this message translates to:
  /// **'新しい値'**
  String get nfTo;

  /// No description provided for @nfRenameEverywhere.
  ///
  /// In ja, this message translates to:
  /// **'一括で変更'**
  String get nfRenameEverywhere;

  /// No description provided for @nfValueRenamed.
  ///
  /// In ja, this message translates to:
  /// **'{count}件の商品を変更しました'**
  String nfValueRenamed(int count);

  /// No description provided for @pnTitle.
  ///
  /// In ja, this message translates to:
  /// **'表示名の組み立て'**
  String get pnTitle;

  /// No description provided for @pnBaseName.
  ///
  /// In ja, this message translates to:
  /// **'商品名（お店で表示される一般的な名前）'**
  String get pnBaseName;

  /// No description provided for @pnUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get pnUnit;

  /// No description provided for @pnListPrice.
  ///
  /// In ja, this message translates to:
  /// **'定価'**
  String get pnListPrice;

  /// No description provided for @pnFormat.
  ///
  /// In ja, this message translates to:
  /// **'様式'**
  String get pnFormat;

  /// No description provided for @pnFormatDefault.
  ///
  /// In ja, this message translates to:
  /// **'既定の様式（{name}）'**
  String pnFormatDefault(String name);

  /// No description provided for @pnManual.
  ///
  /// In ja, this message translates to:
  /// **'表示名を手入力する（様式を使わない）'**
  String get pnManual;

  /// No description provided for @pnName.
  ///
  /// In ja, this message translates to:
  /// **'表示名'**
  String get pnName;

  /// No description provided for @pnPreview.
  ///
  /// In ja, this message translates to:
  /// **'表示名'**
  String get pnPreview;

  /// No description provided for @pnLegacy.
  ///
  /// In ja, this message translates to:
  /// **'この商品はまだ部品に分かれていません。商品名を入れると様式で表示名が作られます。'**
  String get pnLegacy;

  /// No description provided for @pnAttrsHint.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・色などは商品の写真画面の「属性」タブで設定します'**
  String get pnAttrsHint;

  /// No description provided for @pnNeedsBase.
  ///
  /// In ja, this message translates to:
  /// **'商品名を入れてください'**
  String get pnNeedsBase;

  /// No description provided for @pnSaved.
  ///
  /// In ja, this message translates to:
  /// **'表示名を更新しました'**
  String get pnSaved;

  /// No description provided for @rpOpen.
  ///
  /// In ja, this message translates to:
  /// **'未登録の商品を自社様式で登録（{count}）'**
  String rpOpen(int count);

  /// No description provided for @rpTitle.
  ///
  /// In ja, this message translates to:
  /// **'自社様式で商品登録'**
  String get rpTitle;

  /// No description provided for @rpIntro.
  ///
  /// In ja, this message translates to:
  /// **'書類の行から、自社の様式に整えた商品案を作りました。確認・修正して登録してください。登録すると、この仕入先の書き方も一緒に学習します。'**
  String get rpIntro;

  /// No description provided for @rpNone.
  ///
  /// In ja, this message translates to:
  /// **'登録できる新しい商品はありません（JANの無い行と登録済みの商品は除きます）'**
  String get rpNone;

  /// No description provided for @rpFromCode.
  ///
  /// In ja, this message translates to:
  /// **'書類に商品名がありません。品番を仮の名前にしています'**
  String get rpFromCode;

  /// No description provided for @rpRegister.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を登録'**
  String rpRegister(int count);

  /// No description provided for @rpRegistered.
  ///
  /// In ja, this message translates to:
  /// **'{count}件の商品を登録しました'**
  String rpRegistered(int count);

  /// No description provided for @rpNeedsMaker.
  ///
  /// In ja, this message translates to:
  /// **'選んだ商品にはメーカーと基本名が必要です'**
  String get rpNeedsMaker;

  /// No description provided for @ntFieldListPrice.
  ///
  /// In ja, this message translates to:
  /// **'定価'**
  String get ntFieldListPrice;

  /// No description provided for @ntFieldDiscountRate.
  ///
  /// In ja, this message translates to:
  /// **'掛率'**
  String get ntFieldDiscountRate;

  /// No description provided for @ntFieldUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get ntFieldUnit;

  /// No description provided for @ntFieldSupplierCode.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の商品コード'**
  String get ntFieldSupplierCode;

  /// No description provided for @ntMatchRegistered.
  ///
  /// In ja, this message translates to:
  /// **'自社様式で新規登録'**
  String get ntMatchRegistered;

  /// No description provided for @featFieldLibrary.
  ///
  /// In ja, this message translates to:
  /// **'項目ライブラリー'**
  String get featFieldLibrary;

  /// No description provided for @featFieldLibraryDesc.
  ///
  /// In ja, this message translates to:
  /// **'取引先ごとに違う見出し（JAN・JANコード・ジャパンコード…）をまとめ、システムで表示する名前を決める'**
  String get featFieldLibraryDesc;

  /// No description provided for @flTitle.
  ///
  /// In ja, this message translates to:
  /// **'項目ライブラリー'**
  String get flTitle;

  /// No description provided for @flIntro.
  ///
  /// In ja, this message translates to:
  /// **'書類の列の意味（JAN・メーカー・品番など）ごとに、各社がどんな見出しで書いてくるかをまとめています。見出しは取り込みや事前学習で自動的に増えます。鉛筆のボタンで、このシステムで表示する名前を言語ごとに決められます（空欄は標準の名前）。'**
  String get flIntro;

  /// No description provided for @flBuiltIn.
  ///
  /// In ja, this message translates to:
  /// **'標準の名前：{name}'**
  String flBuiltIn(String name);

  /// No description provided for @flEditNames.
  ///
  /// In ja, this message translates to:
  /// **'表示名を決める'**
  String get flEditNames;

  /// No description provided for @flNamesHint.
  ///
  /// In ja, this message translates to:
  /// **'空欄の言語は標準の名前「{name}」のままです。'**
  String flNamesHint(String name);

  /// No description provided for @flLangJa.
  ///
  /// In ja, this message translates to:
  /// **'日本語'**
  String get flLangJa;

  /// No description provided for @flLangEn.
  ///
  /// In ja, this message translates to:
  /// **'英語'**
  String get flLangEn;

  /// No description provided for @flLangZh.
  ///
  /// In ja, this message translates to:
  /// **'中国語'**
  String get flLangZh;

  /// No description provided for @flSaved.
  ///
  /// In ja, this message translates to:
  /// **'表示名を保存しました'**
  String get flSaved;

  /// No description provided for @flHeadings.
  ///
  /// In ja, this message translates to:
  /// **'各社の見出し {count}件'**
  String flHeadings(int count);

  /// No description provided for @flAddHeading.
  ///
  /// In ja, this message translates to:
  /// **'見出しを追加'**
  String get flAddHeading;

  /// No description provided for @flAddHeadingTo.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」の見出しを追加'**
  String flAddHeadingTo(String name);

  /// No description provided for @flHeading.
  ///
  /// In ja, this message translates to:
  /// **'見出し（書類に書かれているとおり）'**
  String get flHeading;

  /// No description provided for @flEveryone.
  ///
  /// In ja, this message translates to:
  /// **'全社共通'**
  String get flEveryone;

  /// No description provided for @flOnlyFor.
  ///
  /// In ja, this message translates to:
  /// **'{name} だけ'**
  String flOnlyFor(String name);

  /// No description provided for @flHeadingAdded.
  ///
  /// In ja, this message translates to:
  /// **'「{header}」を追加しました'**
  String flHeadingAdded(String header);

  /// No description provided for @flAttributes.
  ///
  /// In ja, this message translates to:
  /// **'商品の属性'**
  String get flAttributes;

  /// No description provided for @flAttributesHint.
  ///
  /// In ja, this message translates to:
  /// **'色・サイズなどの属性の名前は、商品の写真画面の「属性」タブで変えられます。'**
  String get flAttributesHint;

  /// No description provided for @ntFieldUpstreamCode.
  ///
  /// In ja, this message translates to:
  /// **'取引先の仕入先コード'**
  String get ntFieldUpstreamCode;

  /// No description provided for @ntFieldCustomerCode.
  ///
  /// In ja, this message translates to:
  /// **'得意先コード（先方での当社コード）'**
  String get ntFieldCustomerCode;

  /// No description provided for @ntFlagJanExponent.
  ///
  /// In ja, this message translates to:
  /// **'JANが指数表記（4.90E+12など）で桁が失われています'**
  String get ntFlagJanExponent;

  /// No description provided for @pcRulesTitle.
  ///
  /// In ja, this message translates to:
  /// **'取引先コードの採番'**
  String get pcRulesTitle;

  /// No description provided for @pcRulesHint.
  ///
  /// In ja, this message translates to:
  /// **'新しい取引先にコードを入れなかったとき、この規則で自社のコードを振ります。あとから取引先ごとに変更できます。'**
  String get pcRulesHint;

  /// No description provided for @pcPrefix.
  ///
  /// In ja, this message translates to:
  /// **'頭文字'**
  String get pcPrefix;

  /// No description provided for @pcDigits.
  ///
  /// In ja, this message translates to:
  /// **'桁数'**
  String get pcDigits;

  /// No description provided for @pcNext.
  ///
  /// In ja, this message translates to:
  /// **'次の番号'**
  String get pcNext;

  /// No description provided for @pcNextCode.
  ///
  /// In ja, this message translates to:
  /// **'次に振るコード：{code}'**
  String pcNextCode(String code);

  /// No description provided for @pcRulesSaved.
  ///
  /// In ja, this message translates to:
  /// **'採番の規則を保存しました'**
  String get pcRulesSaved;

  /// No description provided for @pcIssueMissing.
  ///
  /// In ja, this message translates to:
  /// **'未採番の取引先に振る'**
  String get pcIssueMissing;

  /// No description provided for @pcIssued.
  ///
  /// In ja, this message translates to:
  /// **'{count}社にコードを振りました'**
  String pcIssued(int count);

  /// No description provided for @pcOurCode.
  ///
  /// In ja, this message translates to:
  /// **'自社の取引先コード'**
  String get pcOurCode;

  /// No description provided for @pcAutoHint.
  ///
  /// In ja, this message translates to:
  /// **'空欄なら採番の規則で自動的に振ります'**
  String get pcAutoHint;

  /// No description provided for @pcTheirCode.
  ///
  /// In ja, this message translates to:
  /// **'先方での当社コード（得意先コード）'**
  String get pcTheirCode;

  /// No description provided for @pcTheirCodeHint.
  ///
  /// In ja, this message translates to:
  /// **'相手の請求書・見積書にある当社の番号。書類から自動で入ることもあります'**
  String get pcTheirCodeHint;

  /// No description provided for @pcOurCodeShort.
  ///
  /// In ja, this message translates to:
  /// **'自社コード {code}'**
  String pcOurCodeShort(String code);

  /// No description provided for @pcTheirCodeShort.
  ///
  /// In ja, this message translates to:
  /// **'先方での当社 {code}'**
  String pcTheirCodeShort(String code);

  /// No description provided for @pcVendorCodesTitle.
  ///
  /// In ja, this message translates to:
  /// **'この取引先の仕入先コード'**
  String get pcVendorCodesTitle;

  /// No description provided for @pcVendorCodesHint.
  ///
  /// In ja, this message translates to:
  /// **'取引先が自分の仕入先（メーカー等）に付けている番号です。自社のコードではありません。'**
  String get pcVendorCodesHint;

  /// No description provided for @ntFlagJanDisplayExponent.
  ///
  /// In ja, this message translates to:
  /// **'JANの表示が指数表記（4.90E+12など）です。中身の13桁で読み取りました'**
  String get ntFlagJanDisplayExponent;

  /// No description provided for @ntFlagJanRestored.
  ///
  /// In ja, this message translates to:
  /// **'JANの桁が失われていたため、品番の商品から補いました（先頭の桁は一致）。確認してください'**
  String get ntFlagJanRestored;

  /// No description provided for @ntFlagJanRestoreMismatch.
  ///
  /// In ja, this message translates to:
  /// **'JANの桁が失われています。品番の商品とJANの先頭の桁が合わないため、補っていません'**
  String get ntFlagJanRestoreMismatch;

  /// No description provided for @ntFlagJanCodeMismatch.
  ///
  /// In ja, this message translates to:
  /// **'JANと品番が別の商品を指しています'**
  String get ntFlagJanCodeMismatch;

  /// No description provided for @ntAltCodeProduct.
  ///
  /// In ja, this message translates to:
  /// **'品番から引いた商品'**
  String get ntAltCodeProduct;

  /// No description provided for @ntMatchJanRestored.
  ///
  /// In ja, this message translates to:
  /// **'品番から補ったJAN'**
  String get ntMatchJanRestored;

  /// No description provided for @importJanWarnings.
  ///
  /// In ja, this message translates to:
  /// **'JANの確認が必要な行が{count}行あります（⚠をタップすると、警告が正しかったか報告できます）'**
  String importJanWarnings(int count);

  /// No description provided for @importJanDisplayExponent.
  ///
  /// In ja, this message translates to:
  /// **'{count}行のJANはファイル上で指数表記（4.90E+12など）で表示されていますが、中身の13桁で正しく読み取りました。CSVで保存し直すと桁が消えるので、Excel（.xlsx）のまま送ってもらってください'**
  String importJanDisplayExponent(int count);

  /// No description provided for @wrTitle.
  ///
  /// In ja, this message translates to:
  /// **'警告の確認'**
  String get wrTitle;

  /// No description provided for @wrQuestion.
  ///
  /// In ja, this message translates to:
  /// **'この警告は正しかったですか？ 答えは警告のルールの見直しに使います。'**
  String get wrQuestion;

  /// No description provided for @wrNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get wrNote;

  /// No description provided for @wrNoteHint.
  ///
  /// In ja, this message translates to:
  /// **'例：ケース品と単品で同じ品番'**
  String get wrNoteHint;

  /// No description provided for @wrRight.
  ///
  /// In ja, this message translates to:
  /// **'正しかった'**
  String get wrRight;

  /// No description provided for @wrWrong.
  ///
  /// In ja, this message translates to:
  /// **'誤り（問題なかった）'**
  String get wrWrong;

  /// No description provided for @wrThanks.
  ///
  /// In ja, this message translates to:
  /// **'報告しました。警告の見直しに使います'**
  String get wrThanks;

  /// No description provided for @wrStatsTitle.
  ///
  /// In ja, this message translates to:
  /// **'警告の正確さ'**
  String get wrStatsTitle;

  /// No description provided for @wrStatsHint.
  ///
  /// In ja, this message translates to:
  /// **'確認した人が「正しかった／誤り」と報告した数です。誤りが多い警告はルールを見直します。'**
  String get wrStatsHint;

  /// No description provided for @wrStatsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ報告はありません。行の⚠をタップすると報告できます'**
  String get wrStatsEmpty;

  /// No description provided for @wrRightCount.
  ///
  /// In ja, this message translates to:
  /// **'正しい {count}'**
  String wrRightCount(int count);

  /// No description provided for @wrWrongCount.
  ///
  /// In ja, this message translates to:
  /// **'誤り {count}'**
  String wrWrongCount(int count);

  /// No description provided for @ntFieldMulti.
  ///
  /// In ja, this message translates to:
  /// **'複数項目（区切って読む）'**
  String get ntFieldMulti;

  /// No description provided for @ntFieldMultiPick.
  ///
  /// In ja, this message translates to:
  /// **'複数項目（区切って読む）…'**
  String get ntFieldMultiPick;

  /// No description provided for @ntMultiOf.
  ///
  /// In ja, this message translates to:
  /// **'複数：{parts}'**
  String ntMultiOf(String parts);

  /// No description provided for @ntPartSkip.
  ///
  /// In ja, this message translates to:
  /// **'読まない'**
  String get ntPartSkip;

  /// No description provided for @ntSepAuto.
  ///
  /// In ja, this message translates to:
  /// **'自動（／か / があればそれで、なければ空白）'**
  String get ntSepAuto;

  /// No description provided for @ntSepSpace.
  ///
  /// In ja, this message translates to:
  /// **'空白'**
  String get ntSepSpace;

  /// No description provided for @ntSepChar.
  ///
  /// In ja, this message translates to:
  /// **'「{sep}」'**
  String ntSepChar(String sep);

  /// No description provided for @ntSeparator.
  ///
  /// In ja, this message translates to:
  /// **'区切り'**
  String get ntSeparator;

  /// No description provided for @ntPartsTitle.
  ///
  /// In ja, this message translates to:
  /// **'「{header}」の分け方'**
  String ntPartsTitle(String header);

  /// No description provided for @ntPartsHint.
  ///
  /// In ja, this message translates to:
  /// **'この欄に入っている項目を、左から順にタップして並べてください。最後の項目には残りがすべて入ります（品番に空白があっても切れません）。'**
  String get ntPartsHint;

  /// No description provided for @ntPartsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ選んでいません'**
  String get ntPartsEmpty;

  /// No description provided for @ntPartsAdd.
  ///
  /// In ja, this message translates to:
  /// **'項目を追加'**
  String get ntPartsAdd;

  /// No description provided for @ntFlagTotalMismatch.
  ///
  /// In ja, this message translates to:
  /// **'明細の合計が書類の合計と合いません'**
  String get ntFlagTotalMismatch;

  /// No description provided for @ntReadPdfText.
  ///
  /// In ja, this message translates to:
  /// **'PDFの文字をそのまま読み取り'**
  String get ntReadPdfText;

  /// No description provided for @ntNotesTitle.
  ///
  /// In ja, this message translates to:
  /// **'書式メモ（AIへの指示）'**
  String get ntNotesTitle;

  /// No description provided for @ntNotesHint.
  ///
  /// In ja, this message translates to:
  /// **'この取引先の書類の読み方を書いておくと、PDFや写真を読むたびにAIに伝えます'**
  String get ntNotesHint;

  /// No description provided for @ntNotesExample.
  ///
  /// In ja, this message translates to:
  /// **'例：JANは「備考」欄にあります。品番の前の「9A」「8E」などの記号は読まない。'**
  String get ntNotesExample;

  /// No description provided for @ntNotesSaved.
  ///
  /// In ja, this message translates to:
  /// **'書式メモを保存しました'**
  String get ntNotesSaved;

  /// No description provided for @totalsOk.
  ///
  /// In ja, this message translates to:
  /// **'明細の合計 {sum} が書類の合計と一致しました'**
  String totalsOk(String sum);

  /// No description provided for @totalsMismatch.
  ///
  /// In ja, this message translates to:
  /// **'明細の合計 {sum} が書類の合計 {expected} と合いません。数量や単価を読み間違えた行がある可能性があります'**
  String totalsMismatch(String sum, String expected);

  /// No description provided for @totalsNotFound.
  ///
  /// In ja, this message translates to:
  /// **'明細の合計 {sum} が、書類のどの合計とも一致しませんでした'**
  String totalsNotFound(String sum);

  /// No description provided for @totalsReport.
  ///
  /// In ja, this message translates to:
  /// **'警告を報告'**
  String get totalsReport;

  /// No description provided for @wtSection.
  ///
  /// In ja, this message translates to:
  /// **'重量'**
  String get wtSection;

  /// No description provided for @wtAdd.
  ///
  /// In ja, this message translates to:
  /// **'重量を入力'**
  String get wtAdd;

  /// No description provided for @wtEdit.
  ///
  /// In ja, this message translates to:
  /// **'重量を変更'**
  String get wtEdit;

  /// No description provided for @wtNone.
  ///
  /// In ja, this message translates to:
  /// **'まだ重量が入っていません。出荷時の総重量には入りません'**
  String get wtNone;

  /// No description provided for @wtPerUnit.
  ///
  /// In ja, this message translates to:
  /// **'{weight} / 1{unit}'**
  String wtPerUnit(String weight, String unit);

  /// No description provided for @wtGramsLabel.
  ///
  /// In ja, this message translates to:
  /// **'{unit}あたりの重さ'**
  String wtGramsLabel(String unit);

  /// No description provided for @wtSourceManual.
  ///
  /// In ja, this message translates to:
  /// **'手入力'**
  String get wtSourceManual;

  /// No description provided for @wtSourceMeasured.
  ///
  /// In ja, this message translates to:
  /// **'実測'**
  String get wtSourceMeasured;

  /// No description provided for @wtSourceWeb.
  ///
  /// In ja, this message translates to:
  /// **'ネットで調べた値'**
  String get wtSourceWeb;

  /// No description provided for @wtUrl.
  ///
  /// In ja, this message translates to:
  /// **'調べたページ（任意）'**
  String get wtUrl;

  /// No description provided for @wtNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get wtNote;

  /// No description provided for @wtClear.
  ///
  /// In ja, this message translates to:
  /// **'重量を消す'**
  String get wtClear;

  /// No description provided for @wtInvalid.
  ///
  /// In ja, this message translates to:
  /// **'重さは0以上の数字で入れてください'**
  String get wtInvalid;

  /// No description provided for @wtPackEdit.
  ///
  /// In ja, this message translates to:
  /// **'単位と重さを変更'**
  String get wtPackEdit;

  /// No description provided for @wtPackageLabel.
  ///
  /// In ja, this message translates to:
  /// **'箱・ケースそのものの重さ（任意）'**
  String get wtPackageLabel;

  /// No description provided for @wtPackageHint.
  ///
  /// In ja, this message translates to:
  /// **'中身の重さ（入数 × 1個の重さ）に足して計算します'**
  String get wtPackageHint;

  /// No description provided for @wtGrossLabel.
  ///
  /// In ja, this message translates to:
  /// **'1ケースを丸ごと量った重さ（任意）'**
  String get wtGrossLabel;

  /// No description provided for @wtGrossHint.
  ///
  /// In ja, this message translates to:
  /// **'入れると、計算よりこちらを優先します'**
  String get wtGrossHint;

  /// No description provided for @wtPackNoUnitWeight.
  ///
  /// In ja, this message translates to:
  /// **'この商品の1個あたりの重さがまだないため、丸ごとの重さを入れない限りケースの重さは計算できません'**
  String get wtPackNoUnitWeight;

  /// No description provided for @swSection.
  ///
  /// In ja, this message translates to:
  /// **'出荷重量の見込み'**
  String get swSection;

  /// No description provided for @swGoods.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get swGoods;

  /// No description provided for @swGoodsLine.
  ///
  /// In ja, this message translates to:
  /// **'商品だけで {weight}'**
  String swGoodsLine(String weight);

  /// No description provided for @swBoxes.
  ///
  /// In ja, this message translates to:
  /// **'ダンボール {count}箱'**
  String swBoxes(int count);

  /// No description provided for @swMaterial.
  ///
  /// In ja, this message translates to:
  /// **'梱包材'**
  String get swMaterial;

  /// No description provided for @swTotal.
  ///
  /// In ja, this message translates to:
  /// **'総重量（見込み）'**
  String get swTotal;

  /// No description provided for @swMeasured.
  ///
  /// In ja, this message translates to:
  /// **'実際に量った重さ'**
  String get swMeasured;

  /// No description provided for @swMissing.
  ///
  /// In ja, this message translates to:
  /// **'{count}件の商品に重量がなく、合計に入っていません'**
  String swMissing(int count);

  /// No description provided for @swNoPlan.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールの数はまだ決めていません'**
  String get swNoPlan;

  /// No description provided for @swPlanned.
  ///
  /// In ja, this message translates to:
  /// **'予定しているダンボール'**
  String get swPlanned;

  /// No description provided for @swSuggest.
  ///
  /// In ja, this message translates to:
  /// **'重さからの目安: {list}'**
  String swSuggest(String list);

  /// No description provided for @swSuggestOne.
  ///
  /// In ja, this message translates to:
  /// **'重さからの目安 {count}箱'**
  String swSuggestOne(int count);

  /// No description provided for @swCarton.
  ///
  /// In ja, this message translates to:
  /// **'{no}箱目 {type}'**
  String swCarton(int no, String type);

  /// No description provided for @swNoType.
  ///
  /// In ja, this message translates to:
  /// **'（種類未設定）'**
  String get swNoType;

  /// No description provided for @swEmpty.
  ///
  /// In ja, this message translates to:
  /// **'箱 {weight}'**
  String swEmpty(String weight);

  /// No description provided for @swMaterialOf.
  ///
  /// In ja, this message translates to:
  /// **'梱包材 {weight}'**
  String swMaterialOf(String weight);

  /// No description provided for @swEstimate.
  ///
  /// In ja, this message translates to:
  /// **'見込み {weight}'**
  String swEstimate(String weight);

  /// No description provided for @swSetBox.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールの種類と重さ'**
  String get swSetBox;

  /// No description provided for @swPlanAction.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールの数を決める'**
  String get swPlanAction;

  /// No description provided for @swBoxType.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールの種類'**
  String get swBoxType;

  /// No description provided for @ctTitle.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールの種類'**
  String get ctTitle;

  /// No description provided for @ctAdd.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールを追加'**
  String get ctAdd;

  /// No description provided for @ctEdit.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールを変更'**
  String get ctEdit;

  /// No description provided for @ctHint.
  ///
  /// In ja, this message translates to:
  /// **'出荷に使うダンボールの大きさと重さです。総重量の見込みはここの値で計算します。使わなくなったものは「使う」を切ってください（過去の出荷が名前を参照しているため消しません）。'**
  String get ctHint;

  /// No description provided for @ctName.
  ///
  /// In ja, this message translates to:
  /// **'名前（例：100サイズ）'**
  String get ctName;

  /// No description provided for @ctLength.
  ///
  /// In ja, this message translates to:
  /// **'縦'**
  String get ctLength;

  /// No description provided for @ctWidth.
  ///
  /// In ja, this message translates to:
  /// **'横'**
  String get ctWidth;

  /// No description provided for @ctHeight.
  ///
  /// In ja, this message translates to:
  /// **'高さ'**
  String get ctHeight;

  /// No description provided for @ctEmptyWeight.
  ///
  /// In ja, this message translates to:
  /// **'空のダンボールの重さ'**
  String get ctEmptyWeight;

  /// No description provided for @ctMaterial.
  ///
  /// In ja, this message translates to:
  /// **'緩衝材など梱包材の重さ'**
  String get ctMaterial;

  /// No description provided for @ctMaxLoad.
  ///
  /// In ja, this message translates to:
  /// **'1箱に入れられる重さの上限'**
  String get ctMaxLoad;

  /// No description provided for @ctMaxLoadOf.
  ///
  /// In ja, this message translates to:
  /// **'上限 {kg} kg'**
  String ctMaxLoadOf(String kg);

  /// No description provided for @ctDefault.
  ///
  /// In ja, this message translates to:
  /// **'いつも使う箱'**
  String get ctDefault;

  /// No description provided for @ctActive.
  ///
  /// In ja, this message translates to:
  /// **'使う'**
  String get ctActive;

  /// No description provided for @ctInactive.
  ///
  /// In ja, this message translates to:
  /// **'使わない'**
  String get ctInactive;

  /// No description provided for @ctSaved.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールを保存しました'**
  String get ctSaved;

  /// No description provided for @groupProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get groupProducts;

  /// No description provided for @planMenu.
  ///
  /// In ja, this message translates to:
  /// **'その他の操作'**
  String get planMenu;

  /// No description provided for @planDelete.
  ///
  /// In ja, this message translates to:
  /// **'この予定を削除'**
  String get planDelete;

  /// No description provided for @planDeleteQ.
  ///
  /// In ja, this message translates to:
  /// **'「{number}」を削除しますか？'**
  String planDeleteQ(String number);

  /// No description provided for @planDeleteBody.
  ///
  /// In ja, this message translates to:
  /// **'予定明細も一緒に消えます。必要になったら「予定を取り込む」からもう一度アップロードできます。入荷を記録したあとの予定は削除できません。'**
  String get planDeleteBody;

  /// No description provided for @planDeleted.
  ///
  /// In ja, this message translates to:
  /// **'「{number}」を削除しました'**
  String planDeleted(String number);

  /// No description provided for @productsListView.
  ///
  /// In ja, this message translates to:
  /// **'一覧'**
  String get productsListView;

  /// No description provided for @productsPhotoView.
  ///
  /// In ja, this message translates to:
  /// **'写真'**
  String get productsPhotoView;

  /// No description provided for @productNameEnTitle.
  ///
  /// In ja, this message translates to:
  /// **'英語名'**
  String get productNameEnTitle;

  /// No description provided for @productNameEnAdd.
  ///
  /// In ja, this message translates to:
  /// **'英語名を入れる'**
  String get productNameEnAdd;

  /// No description provided for @productNameEnLabel.
  ///
  /// In ja, this message translates to:
  /// **'英語名（英語・中国語の画面ではこの名前で表示）'**
  String get productNameEnLabel;

  /// No description provided for @uomPcs.
  ///
  /// In ja, this message translates to:
  /// **'個'**
  String get uomPcs;

  /// No description provided for @uomSet.
  ///
  /// In ja, this message translates to:
  /// **'セット'**
  String get uomSet;

  /// No description provided for @uomPack.
  ///
  /// In ja, this message translates to:
  /// **'パック'**
  String get uomPack;

  /// No description provided for @uomBox.
  ///
  /// In ja, this message translates to:
  /// **'箱'**
  String get uomBox;

  /// No description provided for @uomCase.
  ///
  /// In ja, this message translates to:
  /// **'ケース'**
  String get uomCase;

  /// No description provided for @uomBag.
  ///
  /// In ja, this message translates to:
  /// **'袋'**
  String get uomBag;

  /// No description provided for @uomRoll.
  ///
  /// In ja, this message translates to:
  /// **'巻'**
  String get uomRoll;

  /// No description provided for @uomSheet.
  ///
  /// In ja, this message translates to:
  /// **'枚'**
  String get uomSheet;

  /// No description provided for @uomDozen.
  ///
  /// In ja, this message translates to:
  /// **'ダース'**
  String get uomDozen;

  /// No description provided for @uomPallet.
  ///
  /// In ja, this message translates to:
  /// **'パレット'**
  String get uomPallet;

  /// No description provided for @productNamesTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品名（言語別）'**
  String get productNamesTitle;

  /// No description provided for @productNamesJa.
  ///
  /// In ja, this message translates to:
  /// **'日本語（商品名）'**
  String get productNamesJa;

  /// No description provided for @productNamesEn.
  ///
  /// In ja, this message translates to:
  /// **'English（英語の画面と、中国語名がないときに表示）'**
  String get productNamesEn;

  /// No description provided for @productNamesZh.
  ///
  /// In ja, this message translates to:
  /// **'中文（中国語の画面と、中国語を選んだ印刷物に表示）'**
  String get productNamesZh;

  /// No description provided for @featPrintLanguage.
  ///
  /// In ja, this message translates to:
  /// **'印刷の言語'**
  String get featPrintLanguage;

  /// No description provided for @featPrintLanguageDesc.
  ///
  /// In ja, this message translates to:
  /// **'送り状・内容リスト・箱ラベルを何語で印刷するかと、その用語'**
  String get featPrintLanguageDesc;

  /// No description provided for @plLanguagesTitle.
  ///
  /// In ja, this message translates to:
  /// **'印刷する言語'**
  String get plLanguagesTitle;

  /// No description provided for @plLanguagesHint.
  ///
  /// In ja, this message translates to:
  /// **'押した順に並びます。1番目が大きく、2番目以降がその下に小さく印刷されます。商品名もこの順に、その言語の名前があれば印刷されます。'**
  String get plLanguagesHint;

  /// No description provided for @plPreview.
  ///
  /// In ja, this message translates to:
  /// **'例: {sample}'**
  String plPreview(String sample);

  /// No description provided for @plSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get plSaved;

  /// No description provided for @plWordsTitle.
  ///
  /// In ja, this message translates to:
  /// **'帳票とラベルの用語'**
  String get plWordsTitle;

  /// No description provided for @plWordsHint.
  ///
  /// In ja, this message translates to:
  /// **'押すと日本語・英語・中国語を直せます。'**
  String get plWordsHint;

  /// No description provided for @plWordNeedsAll.
  ///
  /// In ja, this message translates to:
  /// **'3つの言語すべてに入れてください'**
  String get plWordNeedsAll;

  /// No description provided for @productMenu.
  ///
  /// In ja, this message translates to:
  /// **'操作'**
  String get productMenu;

  /// No description provided for @productActivate.
  ///
  /// In ja, this message translates to:
  /// **'有効にする'**
  String get productActivate;

  /// No description provided for @productAddOne.
  ///
  /// In ja, this message translates to:
  /// **'商品を1件追加'**
  String get productAddOne;

  /// No description provided for @productDeleteQ.
  ///
  /// In ja, this message translates to:
  /// **'この商品を削除しますか？'**
  String get productDeleteQ;

  /// No description provided for @productDeleteBody.
  ///
  /// In ja, this message translates to:
  /// **'{name}（JAN {jan}）を削除します。元に戻せません。在庫や取引で使われた商品は削除できないため、その場合は無効にします。'**
  String productDeleteBody(String name, String jan);

  /// No description provided for @productDeleteAction.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get productDeleteAction;

  /// No description provided for @productDeleted.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を削除しました'**
  String productDeleted(String name);

  /// No description provided for @productDeleteInUseTitle.
  ///
  /// In ja, this message translates to:
  /// **'この商品は削除できません'**
  String get productDeleteInUseTitle;

  /// No description provided for @productDeleteInUse.
  ///
  /// In ja, this message translates to:
  /// **'在庫・発注・入荷・出荷・請求のどれかで使われています。履歴が読めるよう、削除ではなく無効にしてください。'**
  String get productDeleteInUse;

  /// No description provided for @productDeleteNotReady.
  ///
  /// In ja, this message translates to:
  /// **'削除の機能がまだデータベースに入っていません（0119 の delete_product）。システム管理者に適用を依頼してください。'**
  String get productDeleteNotReady;

  /// No description provided for @quoteImportTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから一括登録'**
  String get quoteImportTitle;

  /// No description provided for @quoteImportIntro.
  ///
  /// In ja, this message translates to:
  /// **'見積書・請求書・納品書・自社の商品カタログなど、商品が並んだファイル（Excel・PDF・写真）をAIが読み取り、メーカー・商品名・品番・JAN・規格・価格に仕分けます。まだない商品は自社の様式で登録できます。仕入先は選ばなくても読み取れます（ファイルに書かれた会社を探します）。'**
  String get quoteImportIntro;

  /// No description provided for @quoteSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get quoteSupplier;

  /// No description provided for @quoteChooseSupplier.
  ///
  /// In ja, this message translates to:
  /// **'先に仕入先を選んでください'**
  String get quoteChooseSupplier;

  /// No description provided for @quoteChooseFile.
  ///
  /// In ja, this message translates to:
  /// **'見積書のファイルを選ぶ'**
  String get quoteChooseFile;

  /// No description provided for @quoteRead.
  ///
  /// In ja, this message translates to:
  /// **'AIで読み取る'**
  String get quoteRead;

  /// No description provided for @quoteReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取り中です。PDFや写真は1分ほどかかることがあります。'**
  String get quoteReading;

  /// No description provided for @quoteNothingRead.
  ///
  /// In ja, this message translates to:
  /// **'商品の行が読み取れませんでした。表の見出し（JAN・商品名・単価など）があるか確かめてください。'**
  String get quoteNothingRead;

  /// No description provided for @quoteUnverified.
  ///
  /// In ja, this message translates to:
  /// **'AIの2回の読み取りが一部食い違いました。数字を確かめてください'**
  String get quoteUnverified;

  /// No description provided for @quoteSummary.
  ///
  /// In ja, this message translates to:
  /// **'{total}行：登録済み {known}・新しい商品 {fresh}・JANなし {noJan}'**
  String quoteSummary(int total, int known, int fresh, int noJan);

  /// No description provided for @quoteRegister.
  ///
  /// In ja, this message translates to:
  /// **'新しい商品を登録（{count}件）'**
  String quoteRegister(int count);

  /// No description provided for @quoteSave.
  ///
  /// In ja, this message translates to:
  /// **'価格を保存（{count}件）'**
  String quoteSave(int count);

  /// No description provided for @quoteSaved.
  ///
  /// In ja, this message translates to:
  /// **'{prices}件の価格を保存しました（商品 {products}件）'**
  String quoteSaved(int prices, int products);

  /// No description provided for @quoteLineKnown.
  ///
  /// In ja, this message translates to:
  /// **'登録済み'**
  String get quoteLineKnown;

  /// No description provided for @quoteLineRegistered.
  ///
  /// In ja, this message translates to:
  /// **'今回登録'**
  String get quoteLineRegistered;

  /// No description provided for @quoteLineNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい商品'**
  String get quoteLineNew;

  /// No description provided for @quoteLineNoJan.
  ///
  /// In ja, this message translates to:
  /// **'JANなし'**
  String get quoteLineNoJan;

  /// No description provided for @quoteTheirName.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の表記: {name}'**
  String quoteTheirName(String name);

  /// No description provided for @quoteUnitPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価 {price}'**
  String quoteUnitPrice(String price);

  /// No description provided for @quoteListPrice.
  ///
  /// In ja, this message translates to:
  /// **'定価 {price}'**
  String quoteListPrice(String price);

  /// No description provided for @quoteRate.
  ///
  /// In ja, this message translates to:
  /// **'掛率 {rate}'**
  String quoteRate(String rate);

  /// No description provided for @quoteCase.
  ///
  /// In ja, this message translates to:
  /// **'入数 {count}'**
  String quoteCase(String count);

  /// No description provided for @lifecycleActive.
  ///
  /// In ja, this message translates to:
  /// **'取扱中'**
  String get lifecycleActive;

  /// No description provided for @lifecycleDormant.
  ///
  /// In ja, this message translates to:
  /// **'休眠'**
  String get lifecycleDormant;

  /// No description provided for @lifecycleDiscontinued.
  ///
  /// In ja, this message translates to:
  /// **'提供終了'**
  String get lifecycleDiscontinued;

  /// No description provided for @lifecycleArchived.
  ///
  /// In ja, this message translates to:
  /// **'アーカイブ'**
  String get lifecycleArchived;

  /// No description provided for @lifecycleToActive.
  ///
  /// In ja, this message translates to:
  /// **'取扱中に戻す'**
  String get lifecycleToActive;

  /// No description provided for @lifecycleToDormant.
  ///
  /// In ja, this message translates to:
  /// **'休眠にする'**
  String get lifecycleToDormant;

  /// No description provided for @lifecycleToDiscontinued.
  ///
  /// In ja, this message translates to:
  /// **'提供終了にする'**
  String get lifecycleToDiscontinued;

  /// No description provided for @lifecycleToArchived.
  ///
  /// In ja, this message translates to:
  /// **'アーカイブする'**
  String get lifecycleToArchived;

  /// No description provided for @lcSelect.
  ///
  /// In ja, this message translates to:
  /// **'選択して一括操作'**
  String get lcSelect;

  /// No description provided for @lcSelected.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を選択中'**
  String lcSelected(int count);

  /// No description provided for @lcSelectAll.
  ///
  /// In ja, this message translates to:
  /// **'表示中をすべて選択（{count}件）'**
  String lcSelectAll(int count);

  /// No description provided for @lcClear.
  ///
  /// In ja, this message translates to:
  /// **'選択を解除'**
  String get lcClear;

  /// No description provided for @lcChange.
  ///
  /// In ja, this message translates to:
  /// **'状態を変える'**
  String get lcChange;

  /// No description provided for @lcHint.
  ///
  /// In ja, this message translates to:
  /// **'商品を押すと選択／除外を切り替えます。絞り込みで対象を減らしてから「すべて選択」も使えます。'**
  String get lcHint;

  /// No description provided for @lcConfirm.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を「{state}」にしますか？'**
  String lcConfirm(int count, String state);

  /// No description provided for @lcActiveBody.
  ///
  /// In ja, this message translates to:
  /// **'入荷・出荷・発注などで、また選べるようになります。'**
  String get lcActiveBody;

  /// No description provided for @lcDormantBody.
  ///
  /// In ja, this message translates to:
  /// **'しばらく扱わない商品です。入荷・出荷などで選べなくなりますが、いつでも取扱中に戻せます。'**
  String get lcDormantBody;

  /// No description provided for @lcDiscontinuedBody.
  ///
  /// In ja, this message translates to:
  /// **'メーカーの廃番や取扱いの終了です。入荷・出荷などで選べなくなります。履歴と在庫の記録は残ります。'**
  String get lcDiscontinuedBody;

  /// No description provided for @lcArchivedBody.
  ///
  /// In ja, this message translates to:
  /// **'普段の一覧から外して保管します。データ・履歴・在庫の記録はすべて残り、いつでも取扱中に戻せます（「状態」の絞り込みで「アーカイブ」を選ぶと見られます）。'**
  String get lcArchivedBody;

  /// No description provided for @lcReason.
  ///
  /// In ja, this message translates to:
  /// **'理由（任意）　例：メーカー廃番'**
  String get lcReason;

  /// No description provided for @lcDone.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を「{state}」にしました'**
  String lcDone(int count, String state);

  /// No description provided for @pfLifecycle.
  ///
  /// In ja, this message translates to:
  /// **'状態'**
  String get pfLifecycle;

  /// No description provided for @pfMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get pfMaker;

  /// No description provided for @pfSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get pfSupplier;

  /// No description provided for @pfCategory.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリ'**
  String get pfCategory;

  /// No description provided for @pfStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get pfStock;

  /// No description provided for @pfStockAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get pfStockAll;

  /// No description provided for @pfStockIn.
  ///
  /// In ja, this message translates to:
  /// **'在庫あり'**
  String get pfStockIn;

  /// No description provided for @pfStockOut.
  ///
  /// In ja, this message translates to:
  /// **'在庫なし'**
  String get pfStockOut;

  /// No description provided for @pfClear.
  ///
  /// In ja, this message translates to:
  /// **'絞り込みを外す'**
  String get pfClear;

  /// No description provided for @pfShowing.
  ///
  /// In ja, this message translates to:
  /// **'{shown}件を表示（全{total}件）'**
  String pfShowing(int shown, int total);

  /// No description provided for @pfNoneMatch.
  ///
  /// In ja, this message translates to:
  /// **'絞り込みに合う商品がありません。条件を変えるか「絞り込みを解除」を押してください。'**
  String get pfNoneMatch;

  /// No description provided for @stockNone.
  ///
  /// In ja, this message translates to:
  /// **'在庫なし'**
  String get stockNone;

  /// No description provided for @stockLine.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {onHand}'**
  String stockLine(int onHand);

  /// No description provided for @stockLineReserved.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {onHand}・引当 {reserved}・引当可能 {available}'**
  String stockLineReserved(int onHand, int reserved, int available);

  /// No description provided for @stockTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫（倉庫別）'**
  String get stockTitle;

  /// No description provided for @stockWarehouseRow.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {onHand}・引当 {reserved}・引当可能 {available}'**
  String stockWarehouseRow(int onHand, int reserved, int available);

  /// No description provided for @pdBasics.
  ///
  /// In ja, this message translates to:
  /// **'基本情報'**
  String get pdBasics;

  /// No description provided for @pdMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get pdMaker;

  /// No description provided for @pdCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get pdCode;

  /// No description provided for @pdJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get pdJan;

  /// No description provided for @pdCategory.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリ'**
  String get pdCategory;

  /// No description provided for @pdUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get pdUnit;

  /// No description provided for @pdListPrice.
  ///
  /// In ja, this message translates to:
  /// **'定価'**
  String get pdListPrice;

  /// No description provided for @pdPrice.
  ///
  /// In ja, this message translates to:
  /// **'販売価格'**
  String get pdPrice;

  /// No description provided for @pdSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get pdSuppliers;

  /// No description provided for @pdSpec.
  ///
  /// In ja, this message translates to:
  /// **'規格'**
  String get pdSpec;

  /// No description provided for @quoteSupplierOptional.
  ///
  /// In ja, this message translates to:
  /// **'仕入先（任意）'**
  String get quoteSupplierOptional;

  /// No description provided for @quoteSupplierNone.
  ///
  /// In ja, this message translates to:
  /// **'指定しない（ファイルから判断）'**
  String get quoteSupplierNone;

  /// No description provided for @quoteSupplierHint.
  ///
  /// In ja, this message translates to:
  /// **'選ぶと、その仕入先の書き方で読み、価格も保存できます'**
  String get quoteSupplierHint;

  /// No description provided for @quoteSupplierDetected.
  ///
  /// In ja, this message translates to:
  /// **'ファイルに書かれた会社から判断しました'**
  String get quoteSupplierDetected;

  /// No description provided for @quoteSaveNeedsSupplier.
  ///
  /// In ja, this message translates to:
  /// **'価格を保存するには仕入先を選んでください（商品の登録だけなら不要です）'**
  String get quoteSaveNeedsSupplier;

  /// No description provided for @quoteOurProduct.
  ///
  /// In ja, this message translates to:
  /// **'登録済みの自社商品'**
  String get quoteOurProduct;

  /// No description provided for @quoteTheirCode.
  ///
  /// In ja, this message translates to:
  /// **'先方コード'**
  String get quoteTheirCode;

  /// No description provided for @quoteCaseLabel.
  ///
  /// In ja, this message translates to:
  /// **'入数'**
  String get quoteCaseLabel;

  /// No description provided for @quoteUnitPriceLabel.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get quoteUnitPriceLabel;

  /// No description provided for @quoteRateLabel.
  ///
  /// In ja, this message translates to:
  /// **'掛率'**
  String get quoteRateLabel;

  /// No description provided for @quoteLineArchived.
  ///
  /// In ja, this message translates to:
  /// **'アーカイブ中'**
  String get quoteLineArchived;

  /// No description provided for @quoteLineDormant.
  ///
  /// In ja, this message translates to:
  /// **'休眠中'**
  String get quoteLineDormant;

  /// No description provided for @quoteLineDiscontinued.
  ///
  /// In ja, this message translates to:
  /// **'提供終了'**
  String get quoteLineDiscontinued;

  /// No description provided for @quoteInactiveNote.
  ///
  /// In ja, this message translates to:
  /// **'{count}件は登録済みですが取扱中ではありません（アーカイブ・休眠・提供終了）。このままでは商品ライブラリーの一覧に出ません。'**
  String quoteInactiveNote(int count);

  /// No description provided for @quoteRestore.
  ///
  /// In ja, this message translates to:
  /// **'取扱中に戻す（{count}件）'**
  String quoteRestore(int count);

  /// No description provided for @quoteRestored.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を取扱中に戻しました'**
  String quoteRestored(int count);

  /// No description provided for @pfNoneMatchTitle.
  ///
  /// In ja, this message translates to:
  /// **'絞り込みに合う商品がありません'**
  String get pfNoneMatchTitle;

  /// No description provided for @pfHiddenByState.
  ///
  /// In ja, this message translates to:
  /// **'今の「状態」の絞り込みで表示されていない商品があります：{states}'**
  String pfHiddenByState(String states);

  /// No description provided for @pfShowState.
  ///
  /// In ja, this message translates to:
  /// **'{state}の{count}件を表示'**
  String pfShowState(String state, int count);

  /// No description provided for @pfShowEverything.
  ///
  /// In ja, this message translates to:
  /// **'すべての商品を表示'**
  String get pfShowEverything;

  /// No description provided for @quoteWakePolicy.
  ///
  /// In ja, this message translates to:
  /// **'ファイルに載っている商品は扱う予定の商品とみなし、状態ごとに次のように扱います。休眠 → 取扱中に戻す／アーカイブ → 取扱中に戻す（システム管理者のみ）／提供終了 → そのまま（メーカー廃番などのため。戻すときは各行でチェック）。各行のチェックで変えられます。在庫数は入荷で増えるもので、ここでは変わりません。'**
  String get quoteWakePolicy;

  /// No description provided for @quoteWakeCount.
  ///
  /// In ja, this message translates to:
  /// **'取扱中に戻す {wake}件・そのまま {keep}件'**
  String quoteWakeCount(int wake, int keep);

  /// No description provided for @quoteWakeLine.
  ///
  /// In ja, this message translates to:
  /// **'この商品を取扱中に戻す'**
  String get quoteWakeLine;

  /// No description provided for @quoteWakeDiscontinued.
  ///
  /// In ja, this message translates to:
  /// **'提供終了の商品です（メーカー廃番など）。また扱うならチェックしてください'**
  String get quoteWakeDiscontinued;

  /// No description provided for @quoteWakeNeedsAdmin.
  ///
  /// In ja, this message translates to:
  /// **'アーカイブ・提供終了から戻すにはシステム管理者の権限が必要です'**
  String get quoteWakeNeedsAdmin;

  /// No description provided for @quoteSaveAndWake.
  ///
  /// In ja, this message translates to:
  /// **'価格を保存（{count}件）＋取扱中に戻す（{wake}件）'**
  String quoteSaveAndWake(int count, int wake);

  /// No description provided for @quoteRestoredSome.
  ///
  /// In ja, this message translates to:
  /// **'{changed}件を取扱中に戻しました（{skipped}件は権限がないためそのままです）'**
  String quoteRestoredSome(int changed, int skipped);

  /// No description provided for @supTitle.
  ///
  /// In ja, this message translates to:
  /// **'仕入先（{count}社）'**
  String supTitle(int count);

  /// No description provided for @supCount.
  ///
  /// In ja, this message translates to:
  /// **'仕入先 {count}社'**
  String supCount(int count);

  /// No description provided for @supMore.
  ///
  /// In ja, this message translates to:
  /// **'ほか{count}社'**
  String supMore(int count);

  /// No description provided for @supCheapest.
  ///
  /// In ja, this message translates to:
  /// **'最安'**
  String get supCheapest;

  /// No description provided for @supPrimary.
  ///
  /// In ja, this message translates to:
  /// **'主な仕入先'**
  String get supPrimary;

  /// No description provided for @supTheirName.
  ///
  /// In ja, this message translates to:
  /// **'先方表記: {name}'**
  String supTheirName(String name);

  /// No description provided for @supTheirCode.
  ///
  /// In ja, this message translates to:
  /// **'先方コード: {code}'**
  String supTheirCode(String code);

  /// No description provided for @supUpdated.
  ///
  /// In ja, this message translates to:
  /// **'更新 {date}'**
  String supUpdated(String date);

  /// No description provided for @supNoPrice.
  ///
  /// In ja, this message translates to:
  /// **'価格未登録'**
  String get supNoPrice;

  /// No description provided for @pdTabOurs.
  ///
  /// In ja, this message translates to:
  /// **'自社'**
  String get pdTabOurs;

  /// No description provided for @pdSupplierTerms.
  ///
  /// In ja, this message translates to:
  /// **'{name}の取引条件'**
  String pdSupplierTerms(String name);

  /// No description provided for @pdProductId.
  ///
  /// In ja, this message translates to:
  /// **'商品ID'**
  String get pdProductId;

  /// No description provided for @featPriceBook.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳'**
  String get featPriceBook;

  /// No description provided for @featPriceBookDesc.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごとの商品の呼び方・価格・掛率の台帳（支店・時期ごと）。ファイルから取り込み、商品ライブラリーとは別に管理します'**
  String get featPriceBookDesc;

  /// No description provided for @clTitle.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳'**
  String get clTitle;

  /// No description provided for @clSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'商品名・メーカー・品番・JAN・仕入先の表記で検索'**
  String get clSearchHint;

  /// No description provided for @clEmpty.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳は空です'**
  String get clEmpty;

  /// No description provided for @clEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'「ファイルから取り込む」で、見積書・請求書・カタログなどを読み込んでください。'**
  String get clEmptyBody;

  /// No description provided for @clInMaster.
  ///
  /// In ja, this message translates to:
  /// **'ライブラリー登録済み'**
  String get clInMaster;

  /// No description provided for @clNotInMaster.
  ///
  /// In ja, this message translates to:
  /// **'ライブラリー未登録'**
  String get clNotInMaster;

  /// No description provided for @clToMaster.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーに登録'**
  String get clToMaster;

  /// No description provided for @clToMasterDone.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーに登録しました（新規 {created}件・既存とつなげた {linked}件・JANかメーカーがなく登録できない {skipped}件）'**
  String clToMasterDone(int created, int linked, int skipped);

  /// No description provided for @clDelete.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳から削除'**
  String get clDelete;

  /// No description provided for @clDeleteQ.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を価格台帳から削除しますか？'**
  String clDeleteQ(int count);

  /// No description provided for @clDeleteBody.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳の商品と、その仕入先ごとの価格の履歴を削除します。元に戻せません。商品ライブラリー・在庫・発注・入荷などには影響しません。'**
  String get clDeleteBody;

  /// No description provided for @clDeleted.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を価格台帳から削除しました'**
  String clDeleted(int count);

  /// No description provided for @ciTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから取り込む'**
  String get ciTitle;

  /// No description provided for @ciIntro.
  ///
  /// In ja, this message translates to:
  /// **'見積書・請求書・納品書・カタログなどのファイル（Excel・PDF・写真）をAIが読み取り、メーカー・商品名・品番・JAN・規格・価格に仕分けて価格台帳に入れます。同じJANの商品は更新されます。商品ライブラリー・在庫には影響しません。'**
  String get ciIntro;

  /// No description provided for @ciTermsFor.
  ///
  /// In ja, this message translates to:
  /// **'価格の扱い（任意）'**
  String get ciTermsFor;

  /// No description provided for @ciBranch.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の支店'**
  String get ciBranch;

  /// No description provided for @ciBranchHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 大阪支店（空欄なら全支店共通）'**
  String get ciBranchHint;

  /// No description provided for @ciValidFrom.
  ///
  /// In ja, this message translates to:
  /// **'適用開始日: {date}'**
  String ciValidFrom(String date);

  /// No description provided for @ciSummary.
  ///
  /// In ja, this message translates to:
  /// **'{total}行：新しい商品 {fresh}件・価格台帳にある商品の更新 {known}件'**
  String ciSummary(int total, int fresh, int known);

  /// No description provided for @ciNoSupplierNote.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を選ばないと、商品だけが取り込まれ、価格は保存されません。'**
  String get ciNoSupplierNote;

  /// No description provided for @ciImport.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳に取り込む（{count}件）'**
  String ciImport(int count);

  /// No description provided for @ciDone.
  ///
  /// In ja, this message translates to:
  /// **'取り込みました：新規 {created}件・更新 {updated}件・価格 {terms}件'**
  String ciDone(int created, int updated, int terms);

  /// No description provided for @ciLineNew.
  ///
  /// In ja, this message translates to:
  /// **'新規'**
  String get ciLineNew;

  /// No description provided for @ciLineUpdate.
  ///
  /// In ja, this message translates to:
  /// **'更新'**
  String get ciLineUpdate;

  /// No description provided for @citOverview.
  ///
  /// In ja, this message translates to:
  /// **'概要'**
  String get citOverview;

  /// No description provided for @citSourceFile.
  ///
  /// In ja, this message translates to:
  /// **'取り込んだファイル'**
  String get citSourceFile;

  /// No description provided for @citMaster.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー・在庫'**
  String get citMaster;

  /// No description provided for @citFoundByJan.
  ///
  /// In ja, this message translates to:
  /// **'JANが同じ商品ライブラリーの商品です（まだつなげていません）'**
  String get citFoundByJan;

  /// No description provided for @citOpenMaster.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーで開く'**
  String get citOpenMaster;

  /// No description provided for @citNotInMaster.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにはまだありません。一覧で選んで「商品ライブラリーに登録」すると、在庫・発注で使えるようになります。'**
  String get citNotInMaster;

  /// No description provided for @citCurrentTerms.
  ///
  /// In ja, this message translates to:
  /// **'今の取引条件（仕入先・支店ごと）'**
  String get citCurrentTerms;

  /// No description provided for @citNoTerms.
  ///
  /// In ja, this message translates to:
  /// **'価格はまだありません'**
  String get citNoTerms;

  /// No description provided for @citAddTerm.
  ///
  /// In ja, this message translates to:
  /// **'取引条件を追加'**
  String get citAddTerm;

  /// No description provided for @citNewTerm.
  ///
  /// In ja, this message translates to:
  /// **'新しい条件'**
  String get citNewTerm;

  /// No description provided for @citAddBranch.
  ///
  /// In ja, this message translates to:
  /// **'別の支店の条件を追加'**
  String get citAddBranch;

  /// No description provided for @citAllBranches.
  ///
  /// In ja, this message translates to:
  /// **'全支店共通'**
  String get citAllBranches;

  /// No description provided for @citSupplierHint.
  ///
  /// In ja, this message translates to:
  /// **'{name}の取引条件の履歴です。新しい条件を入れると、それまでの条件は前日までで終わり、ここに残ります。'**
  String citSupplierHint(String name);

  /// No description provided for @citFrom.
  ///
  /// In ja, this message translates to:
  /// **'{date}〜'**
  String citFrom(String date);

  /// No description provided for @citPeriod.
  ///
  /// In ja, this message translates to:
  /// **'{from}〜{to}'**
  String citPeriod(String from, String to);

  /// No description provided for @citPast.
  ///
  /// In ja, this message translates to:
  /// **'終了'**
  String get citPast;

  /// No description provided for @citValidFromField.
  ///
  /// In ja, this message translates to:
  /// **'適用開始日（YYYY-MM-DD）'**
  String get citValidFromField;

  /// No description provided for @citRateField.
  ///
  /// In ja, this message translates to:
  /// **'掛率（60 または 0.6）'**
  String get citRateField;

  /// No description provided for @citTheirName.
  ///
  /// In ja, this message translates to:
  /// **'先方の商品名'**
  String get citTheirName;

  /// No description provided for @clOpenPriceBook.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳を開く'**
  String get clOpenPriceBook;

  /// No description provided for @specSizeWeight.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量'**
  String get specSizeWeight;

  /// No description provided for @specWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量'**
  String get specWeight;

  /// No description provided for @specSize.
  ///
  /// In ja, this message translates to:
  /// **'サイズ'**
  String get specSize;

  /// No description provided for @specSizeValue.
  ///
  /// In ja, this message translates to:
  /// **'幅 {w} × 奥行 {d} × 高さ {h} mm'**
  String specSizeValue(String w, String d, String h);

  /// No description provided for @specNotEntered.
  ///
  /// In ja, this message translates to:
  /// **'未登録'**
  String get specNotEntered;

  /// No description provided for @specSizeAdd.
  ///
  /// In ja, this message translates to:
  /// **'サイズを入力'**
  String get specSizeAdd;

  /// No description provided for @specSizeEdit.
  ///
  /// In ja, this message translates to:
  /// **'サイズを変更'**
  String get specSizeEdit;

  /// No description provided for @specWidth.
  ///
  /// In ja, this message translates to:
  /// **'幅'**
  String get specWidth;

  /// No description provided for @specDepth.
  ///
  /// In ja, this message translates to:
  /// **'奥行'**
  String get specDepth;

  /// No description provided for @specHeight.
  ///
  /// In ja, this message translates to:
  /// **'高さ'**
  String get specHeight;

  /// No description provided for @specSizeNote.
  ///
  /// In ja, this message translates to:
  /// **'その他の表記（A4、φ10×140mm など・任意）'**
  String get specSizeNote;

  /// No description provided for @specSizeHint.
  ///
  /// In ja, this message translates to:
  /// **'外箱ではなく商品そのものの外寸を、ミリ単位で入れてください。'**
  String get specSizeHint;

  /// No description provided for @specSizeInvalid.
  ///
  /// In ja, this message translates to:
  /// **'サイズは0以上の数字で入れてください'**
  String get specSizeInvalid;

  /// No description provided for @specSizeClear.
  ///
  /// In ja, this message translates to:
  /// **'サイズを消す'**
  String get specSizeClear;

  /// No description provided for @specSourceFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから'**
  String get specSourceFile;

  /// No description provided for @specWeightField.
  ///
  /// In ja, this message translates to:
  /// **'重量 (g)'**
  String get specWeightField;

  /// No description provided for @citEdit.
  ///
  /// In ja, this message translates to:
  /// **'商品情報を編集'**
  String get citEdit;

  /// No description provided for @citNameField.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get citNameField;

  /// No description provided for @citSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get citSaved;

  /// No description provided for @citSpecFromPriceBook.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量・写真は価格台帳の記録です。商品ライブラリーを変えても、ここは変わりません。'**
  String get citSpecFromPriceBook;

  /// No description provided for @citHowTheyCall.
  ///
  /// In ja, this message translates to:
  /// **'この仕入先での呼び方と今の条件'**
  String get citHowTheyCall;

  /// No description provided for @citRateLabel.
  ///
  /// In ja, this message translates to:
  /// **'掛率'**
  String get citRateLabel;

  /// No description provided for @citTheirCodeLabel.
  ///
  /// In ja, this message translates to:
  /// **'先方の品番'**
  String get citTheirCodeLabel;

  /// No description provided for @citWhere.
  ///
  /// In ja, this message translates to:
  /// **'支店'**
  String get citWhere;

  /// No description provided for @citNoNaming.
  ///
  /// In ja, this message translates to:
  /// **'この仕入先での呼び方はまだ記録されていません'**
  String get citNoNaming;

  /// No description provided for @rmAction.
  ///
  /// In ja, this message translates to:
  /// **'完全に削除'**
  String get rmAction;

  /// No description provided for @rmQ.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を商品ライブラリーから完全に削除しますか？'**
  String rmQ(int count);

  /// No description provided for @rmBody.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーから消え、元に戻せません。商品名・コード・単位・写真の登録も一緒に消えます。\n在庫・入荷・出荷・発注などの記録がある商品は削除されず、そのまま残ります。\n価格台帳の商品は残ります（つながりだけが外れ、同じJANで登録し直すと自動でつながります）。'**
  String get rmBody;

  /// No description provided for @rmConfirmLabel.
  ///
  /// In ja, this message translates to:
  /// **'確認のため「削除」と入力してください'**
  String get rmConfirmLabel;

  /// No description provided for @rmConfirmWord.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get rmConfirmWord;

  /// No description provided for @rmDone.
  ///
  /// In ja, this message translates to:
  /// **'{removed}件を完全に削除しました'**
  String rmDone(int removed);

  /// No description provided for @rmDoneInUse.
  ///
  /// In ja, this message translates to:
  /// **'{removed}件を完全に削除しました。{inUse}件は在庫・入出荷などの記録があるため削除できず、残しています（アーカイブのままにしておけます）'**
  String rmDoneInUse(int removed, int inUse);

  /// No description provided for @ciLineNoMaster.
  ///
  /// In ja, this message translates to:
  /// **'ライブラリー登録不可（JAN・メーカーなし）'**
  String get ciLineNoMaster;

  /// No description provided for @pmImportFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから登録'**
  String get pmImportFile;

  /// No description provided for @pkTitle.
  ///
  /// In ja, this message translates to:
  /// **'梱包・総重量の見積もり'**
  String get pkTitle;

  /// No description provided for @pkIntro.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳にある商品のうち、まだ商品ライブラリーにないものです。仕入れると決めた商品を選んで取り込んでください。同じJANの商品が商品ライブラリーにあれば、新しく作らずにつなぎます。価格台帳の記録はそのまま残ります。'**
  String get pkIntro;

  /// No description provided for @pkEmpty.
  ///
  /// In ja, this message translates to:
  /// **'取り込める商品はありません'**
  String get pkEmpty;

  /// No description provided for @pkEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳の商品は、すべて商品ライブラリーに入っています。価格台帳が空のときは、先に「価格台帳」でファイルを取り込んでください。'**
  String get pkEmptyBody;

  /// No description provided for @pkSelectAll.
  ///
  /// In ja, this message translates to:
  /// **'取り込めるものをすべて選ぶ（{count}件）'**
  String pkSelectAll(int count);

  /// No description provided for @pkImport.
  ///
  /// In ja, this message translates to:
  /// **'選んだ{count}件を商品ライブラリーに取り込む'**
  String pkImport(int count);

  /// No description provided for @pkBlocked.
  ///
  /// In ja, this message translates to:
  /// **'JAN・メーカーなし（取り込めません）'**
  String get pkBlocked;

  /// No description provided for @pmFromPriceBook.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳から取り込む'**
  String get pmFromPriceBook;

  /// No description provided for @libImportTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから商品ライブラリーに登録'**
  String get libImportTitle;

  /// No description provided for @libImportIntro.
  ///
  /// In ja, this message translates to:
  /// **'自社で作ったExcel・CSV・PDF・写真などの商品一覧をAIが読み取り、メーカー・商品名・品番・JAN・属性・サイズ・重量に仕分けて、商品ライブラリーに直接登録します。同じJANの商品は内容を更新します。価格台帳には記録しません（仕入先の見積は「価格台帳」で取り込んでください）。'**
  String get libImportIntro;

  /// No description provided for @libImportSummary.
  ///
  /// In ja, this message translates to:
  /// **'{total}行：新規 {fresh}件・更新 {known}件・登録できない {blocked}件（JANかメーカーがない）'**
  String libImportSummary(int total, int fresh, int known, int blocked);

  /// No description provided for @libImportAction.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーに登録（{count}件）'**
  String libImportAction(int count);

  /// No description provided for @libImportDone.
  ///
  /// In ja, this message translates to:
  /// **'登録しました：新規 {created}件・更新 {updated}件・登録できなかった {skipped}件'**
  String libImportDone(int created, int updated, int skipped);

  /// No description provided for @libImportInactive.
  ///
  /// In ja, this message translates to:
  /// **'更新した商品のうち{count}件はアーカイブ・休眠などのままです。使うときは一覧で選んで「取扱中に戻す」を押してください。'**
  String libImportInactive(int count);

  /// No description provided for @libLineNew.
  ///
  /// In ja, this message translates to:
  /// **'新規'**
  String get libLineNew;

  /// No description provided for @libLineUpdate.
  ///
  /// In ja, this message translates to:
  /// **'更新'**
  String get libLineUpdate;

  /// No description provided for @pmNew.
  ///
  /// In ja, this message translates to:
  /// **'新規登録'**
  String get pmNew;

  /// No description provided for @pmNewTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品の登録方法を選んでください'**
  String get pmNewTitle;

  /// No description provided for @pmNewFileDesc.
  ///
  /// In ja, this message translates to:
  /// **'Excel・CSV・PDF・写真などの商品一覧を価格台帳に読み込み、続けて登録する商品を選びます'**
  String get pmNewFileDesc;

  /// No description provided for @pmNewPriceBookDesc.
  ///
  /// In ja, this message translates to:
  /// **'見積・請求書・商品一覧などのファイルは価格台帳で読み込み、ここで登録する商品を選びます'**
  String get pmNewPriceBookDesc;

  /// No description provided for @pmNewManual.
  ///
  /// In ja, this message translates to:
  /// **'手動で1件追加'**
  String get pmNewManual;

  /// No description provided for @pmNewManualDesc.
  ///
  /// In ja, this message translates to:
  /// **'項目を入力して1件ずつ登録します（必須の項目はありません）'**
  String get pmNewManualDesc;

  /// No description provided for @plTabList.
  ///
  /// In ja, this message translates to:
  /// **'商品一覧'**
  String get plTabList;

  /// No description provided for @plTabAlerts.
  ///
  /// In ja, this message translates to:
  /// **'アラート（{count}）'**
  String plTabAlerts(int count);

  /// No description provided for @alEmpty.
  ///
  /// In ja, this message translates to:
  /// **'アラートはありません'**
  String get alEmpty;

  /// No description provided for @alEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから登録したとき、JANや品番がすでに登録されている行はここに入り、登録されません。'**
  String get alEmptyBody;

  /// No description provided for @alHint.
  ///
  /// In ja, this message translates to:
  /// **'ここにある行は登録されていません。必要なら、登録済みの商品を開いて編集するか、内容を直してから登録し直してください。'**
  String get alHint;

  /// No description provided for @alReasonJanExists.
  ///
  /// In ja, this message translates to:
  /// **'JANがすでに登録されています'**
  String get alReasonJanExists;

  /// No description provided for @alReasonJanInFile.
  ///
  /// In ja, this message translates to:
  /// **'同じファイルの中でJANが重複しています'**
  String get alReasonJanInFile;

  /// No description provided for @alReasonSkuExists.
  ///
  /// In ja, this message translates to:
  /// **'品番がすでに登録されています'**
  String get alReasonSkuExists;

  /// No description provided for @alExisting.
  ///
  /// In ja, this message translates to:
  /// **'登録済みの商品：{name}'**
  String alExisting(String name);

  /// No description provided for @alFrom.
  ///
  /// In ja, this message translates to:
  /// **'{file}　{row}行目'**
  String alFrom(String file, int row);

  /// No description provided for @alOpenExisting.
  ///
  /// In ja, this message translates to:
  /// **'登録済みの商品を開く'**
  String get alOpenExisting;

  /// No description provided for @alDeleteSelected.
  ///
  /// In ja, this message translates to:
  /// **'選んだアラートを削除（{count}件）'**
  String alDeleteSelected(int count);

  /// No description provided for @alDeleteAll.
  ///
  /// In ja, this message translates to:
  /// **'アラートをすべて削除（{count}件）'**
  String alDeleteAll(int count);

  /// No description provided for @alDeleteQ.
  ///
  /// In ja, this message translates to:
  /// **'{count}件のアラートを完全に削除しますか？'**
  String alDeleteQ(int count);

  /// No description provided for @alDeleteBody.
  ///
  /// In ja, this message translates to:
  /// **'アラートの記録だけが消え、元に戻せません。商品ライブラリーの商品には影響しません。'**
  String get alDeleteBody;

  /// No description provided for @alDeleted.
  ///
  /// In ja, this message translates to:
  /// **'{count}件のアラートを削除しました'**
  String alDeleted(int count);

  /// No description provided for @libImportSummary2.
  ///
  /// In ja, this message translates to:
  /// **'{total}行：登録 {fresh}件・アラート {alerts}件（JAN・品番が登録済み、またはファイル内で重複）'**
  String libImportSummary2(int total, int fresh, int alerts);

  /// No description provided for @libImportDone2.
  ///
  /// In ja, this message translates to:
  /// **'登録しました：{created}件・アラート {alerts}件（アラートのタブで確認できます）'**
  String libImportDone2(int created, int alerts);

  /// No description provided for @libLineAlert.
  ///
  /// In ja, this message translates to:
  /// **'アラート（重複）'**
  String get libLineAlert;

  /// No description provided for @pfDupTitle.
  ///
  /// In ja, this message translates to:
  /// **'同じJAN・品番の商品があります'**
  String get pfDupTitle;

  /// No description provided for @pfDupJanBody.
  ///
  /// In ja, this message translates to:
  /// **'このJANは「{name}」で登録済みのため、登録できません。'**
  String pfDupJanBody(String name);

  /// No description provided for @pfDupSkuBody.
  ///
  /// In ja, this message translates to:
  /// **'この品番は「{name}」で登録済みのため、登録できません。'**
  String pfDupSkuBody(String name);

  /// No description provided for @productColor.
  ///
  /// In ja, this message translates to:
  /// **'色'**
  String get productColor;

  /// No description provided for @productNewHint.
  ///
  /// In ja, this message translates to:
  /// **'入力した項目だけで登録できます（必須の項目はありません）。'**
  String get productNewHint;

  /// No description provided for @productNameRequiredEdit.
  ///
  /// In ja, this message translates to:
  /// **'商品名を入力してください'**
  String get productNameRequiredEdit;

  /// No description provided for @ntFlagQtyFromAmount.
  ///
  /// In ja, this message translates to:
  /// **'数量＝金額÷単価（行に数量が無いため計算）'**
  String get ntFlagQtyFromAmount;

  /// No description provided for @featCompanyProfile.
  ///
  /// In ja, this message translates to:
  /// **'自社情報'**
  String get featCompanyProfile;

  /// No description provided for @featCompanyProfileDesc.
  ///
  /// In ja, this message translates to:
  /// **'自社の名前・別名・登録番号。書類の宛先（自社）と発行元（仕入先）を見分けるのに使います'**
  String get featCompanyProfileDesc;

  /// No description provided for @featEvidence.
  ///
  /// In ja, this message translates to:
  /// **'アップロード履歴'**
  String get featEvidence;

  /// No description provided for @featEvidenceDesc.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだ納品書・請求書・見積書などのファイルを証拠として保管し、いつでも再ダウンロード'**
  String get featEvidenceDesc;

  /// No description provided for @cpHint.
  ///
  /// In ja, this message translates to:
  /// **'書類を読むとき、ここの名前（別名を含む）と登録番号の会社は宛先＝自社として扱い、もう一方の会社を仕入先として読み取ります。'**
  String get cpHint;

  /// No description provided for @cpNotSet.
  ///
  /// In ja, this message translates to:
  /// **'自社名がまだ設定されていません。設定すると仕入先の判定がより確実になります（未設定でも、宛名「〇〇御中」や登録番号・住所の位置から判定します）。'**
  String get cpNotSet;

  /// No description provided for @cpName.
  ///
  /// In ja, this message translates to:
  /// **'会社名'**
  String get cpName;

  /// No description provided for @cpNameKana.
  ///
  /// In ja, this message translates to:
  /// **'会社名（カナ）'**
  String get cpNameKana;

  /// No description provided for @cpNameEn.
  ///
  /// In ja, this message translates to:
  /// **'会社名（英語）'**
  String get cpNameEn;

  /// No description provided for @cpAliases.
  ///
  /// In ja, this message translates to:
  /// **'別名・略称・旧社名・支店名（1行に1つ）'**
  String get cpAliases;

  /// No description provided for @cpRegNo.
  ///
  /// In ja, this message translates to:
  /// **'登録番号（T＋13桁）'**
  String get cpRegNo;

  /// No description provided for @cpPostal.
  ///
  /// In ja, this message translates to:
  /// **'郵便番号'**
  String get cpPostal;

  /// No description provided for @cpAddress.
  ///
  /// In ja, this message translates to:
  /// **'住所'**
  String get cpAddress;

  /// No description provided for @cpPhone.
  ///
  /// In ja, this message translates to:
  /// **'電話'**
  String get cpPhone;

  /// No description provided for @cpFax.
  ///
  /// In ja, this message translates to:
  /// **'FAX'**
  String get cpFax;

  /// No description provided for @cpEmail.
  ///
  /// In ja, this message translates to:
  /// **'メール'**
  String get cpEmail;

  /// No description provided for @cpSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get cpSave;

  /// No description provided for @cpSaved.
  ///
  /// In ja, this message translates to:
  /// **'自社情報を保存しました'**
  String get cpSaved;

  /// No description provided for @cpNameRequired.
  ///
  /// In ja, this message translates to:
  /// **'会社名を入力してください'**
  String get cpNameRequired;

  /// No description provided for @cpReadOnly.
  ///
  /// In ja, this message translates to:
  /// **'変更するにはユーザー管理の権限が必要です'**
  String get cpReadOnly;

  /// No description provided for @cpSuggestions.
  ///
  /// In ja, this message translates to:
  /// **'最近の書類の宛先'**
  String get cpSuggestions;

  /// No description provided for @cpSuggestionsHint.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだ書類で「〇〇御中」と書かれていた会社です。自社なら社名か別名に入れてください。'**
  String get cpSuggestionsHint;

  /// No description provided for @cpSuggestionCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件'**
  String cpSuggestionCount(int count);

  /// No description provided for @cpUseAsName.
  ///
  /// In ja, this message translates to:
  /// **'社名にする'**
  String get cpUseAsName;

  /// No description provided for @cpAddAlias.
  ///
  /// In ja, this message translates to:
  /// **'別名に追加'**
  String get cpAddAlias;

  /// No description provided for @evSupplierCandidates.
  ///
  /// In ja, this message translates to:
  /// **'書類にある他の会社:'**
  String get evSupplierCandidates;

  /// No description provided for @evAddressee.
  ///
  /// In ja, this message translates to:
  /// **'宛先（自社）: {name}'**
  String evAddressee(String name);

  /// No description provided for @evSearch.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名・仕入先・伝票番号で検索'**
  String get evSearch;

  /// No description provided for @evAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get evAll;

  /// No description provided for @evPurposePlan.
  ///
  /// In ja, this message translates to:
  /// **'入荷・納品照合'**
  String get evPurposePlan;

  /// No description provided for @evPurposeShipment.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get evPurposeShipment;

  /// No description provided for @evPurposeTraining.
  ///
  /// In ja, this message translates to:
  /// **'事前学習'**
  String get evPurposeTraining;

  /// No description provided for @evPurposeQuote.
  ///
  /// In ja, this message translates to:
  /// **'見積'**
  String get evPurposeQuote;

  /// No description provided for @evPurposePriceBook.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳'**
  String get evPurposePriceBook;

  /// No description provided for @evPurposeLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー'**
  String get evPurposeLibrary;

  /// No description provided for @evPurposeOcr.
  ///
  /// In ja, this message translates to:
  /// **'納品書の写真'**
  String get evPurposeOcr;

  /// No description provided for @evDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get evDownload;

  /// No description provided for @evDownloaded.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを保存しました'**
  String get evDownloaded;

  /// No description provided for @evEmpty.
  ///
  /// In ja, this message translates to:
  /// **'保管されたファイルはまだありません'**
  String get evEmpty;

  /// No description provided for @evEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'納品照合・出荷・見積などでファイルを読み込むと、ここに自動で保管されます。'**
  String get evEmptyBody;

  /// No description provided for @evCommitted.
  ///
  /// In ja, this message translates to:
  /// **'登録済み {ref}'**
  String evCommitted(String ref);

  /// No description provided for @evNotCommitted.
  ///
  /// In ja, this message translates to:
  /// **'読み取りのみ（未登録）'**
  String get evNotCommitted;

  /// No description provided for @evLines.
  ///
  /// In ja, this message translates to:
  /// **'{count}行'**
  String evLines(int count);

  /// No description provided for @evFile.
  ///
  /// In ja, this message translates to:
  /// **'元のファイル'**
  String get evFile;

  /// No description provided for @featAiHealth.
  ///
  /// In ja, this message translates to:
  /// **'AIの稼働状況'**
  String get featAiHealth;

  /// No description provided for @featAiHealthDesc.
  ///
  /// In ja, this message translates to:
  /// **'AIが正しく動いているかを、応答率・応答時間・読み取りの一致率・合計の一致率で判定します'**
  String get featAiHealthDesc;

  /// No description provided for @ahVerdictGood.
  ///
  /// In ja, this message translates to:
  /// **'正常'**
  String get ahVerdictGood;

  /// No description provided for @ahVerdictWarn.
  ///
  /// In ja, this message translates to:
  /// **'注意'**
  String get ahVerdictWarn;

  /// No description provided for @ahVerdictBad.
  ///
  /// In ja, this message translates to:
  /// **'異常'**
  String get ahVerdictBad;

  /// No description provided for @ahVerdictUnknown.
  ///
  /// In ja, this message translates to:
  /// **'データなし'**
  String get ahVerdictUnknown;

  /// No description provided for @ahPeriod24h.
  ///
  /// In ja, this message translates to:
  /// **'24時間'**
  String get ahPeriod24h;

  /// No description provided for @ahPeriod7d.
  ///
  /// In ja, this message translates to:
  /// **'7日間'**
  String get ahPeriod7d;

  /// No description provided for @ahPeriod30d.
  ///
  /// In ja, this message translates to:
  /// **'30日間'**
  String get ahPeriod30d;

  /// No description provided for @ahAvailability.
  ///
  /// In ja, this message translates to:
  /// **'応答率'**
  String get ahAvailability;

  /// No description provided for @ahAvailabilityFormula.
  ///
  /// In ja, this message translates to:
  /// **'正常に返った回数 ÷ 呼び出した回数'**
  String get ahAvailabilityFormula;

  /// No description provided for @ahLatency.
  ///
  /// In ja, this message translates to:
  /// **'応答時間（遅い方の5%）'**
  String get ahLatency;

  /// No description provided for @ahLatencyFormula.
  ///
  /// In ja, this message translates to:
  /// **'応答した呼び出しを速い順に並べて95%目の時間'**
  String get ahLatencyFormula;

  /// No description provided for @ahAgreement.
  ///
  /// In ja, this message translates to:
  /// **'読み取りの一致率'**
  String get ahAgreement;

  /// No description provided for @ahAgreementFormula.
  ///
  /// In ja, this message translates to:
  /// **'1 −（2回の読み取りで食い違った行＋確認で追加・削除された行）÷ AIが読んだ行'**
  String get ahAgreementFormula;

  /// No description provided for @ahTotals.
  ///
  /// In ja, this message translates to:
  /// **'合計の一致率'**
  String get ahTotals;

  /// No description provided for @ahTotalsFormula.
  ///
  /// In ja, this message translates to:
  /// **'明細の合計が書類の合計と合ったファイル ÷ 比べられたファイル'**
  String get ahTotalsFormula;

  /// No description provided for @ahThresholdHigher.
  ///
  /// In ja, this message translates to:
  /// **'正常 {good} 以上・注意 {warn} 以上・それ未満は異常'**
  String ahThresholdHigher(String good, String warn);

  /// No description provided for @ahThresholdLower.
  ///
  /// In ja, this message translates to:
  /// **'正常 {good} 以下・注意 {warn} 以下・それを超えると異常'**
  String ahThresholdLower(String good, String warn);

  /// No description provided for @ahCalls.
  ///
  /// In ja, this message translates to:
  /// **'呼び出し {total}回（成功 {ok}・失敗 {failed}）'**
  String ahCalls(int total, int ok, int failed);

  /// No description provided for @ahTokens.
  ///
  /// In ja, this message translates to:
  /// **'使用トークン 入力 {input}・出力 {output}'**
  String ahTokens(String input, String output);

  /// No description provided for @ahFiles.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだファイル {files}件（うちAIで読んだもの {aiFiles}件）'**
  String ahFiles(int files, int aiFiles);

  /// No description provided for @ahLastCall.
  ///
  /// In ja, this message translates to:
  /// **'最後の呼び出し {when}'**
  String ahLastCall(String when);

  /// No description provided for @ahLastOk.
  ///
  /// In ja, this message translates to:
  /// **'最後に成功 {when}'**
  String ahLastOk(String when);

  /// No description provided for @ahBlockingNoKey.
  ///
  /// In ja, this message translates to:
  /// **'サーバーに GEMINI_API_KEY が設定されていません。Supabase のシークレットに設定してください。'**
  String get ahBlockingNoKey;

  /// No description provided for @ahBlockingAuth.
  ///
  /// In ja, this message translates to:
  /// **'APIキーが拒否されました（無効・削除済み・別のプロジェクト）。Google AI Studio でキーを確認してください。'**
  String get ahBlockingAuth;

  /// No description provided for @ahBlockingQuota.
  ///
  /// In ja, this message translates to:
  /// **'AIの利用枠（前払いクレジット・回数上限）を使い切っています。Google AI Studio（ai.studio/projects）で残高と請求設定を確認してください。'**
  String get ahBlockingQuota;

  /// No description provided for @ahKindNoKey.
  ///
  /// In ja, this message translates to:
  /// **'キー未設定'**
  String get ahKindNoKey;

  /// No description provided for @ahKindAuth.
  ///
  /// In ja, this message translates to:
  /// **'キー拒否'**
  String get ahKindAuth;

  /// No description provided for @ahKindQuota.
  ///
  /// In ja, this message translates to:
  /// **'回数上限'**
  String get ahKindQuota;

  /// No description provided for @ahKindOverload.
  ///
  /// In ja, this message translates to:
  /// **'混雑・障害'**
  String get ahKindOverload;

  /// No description provided for @ahKindBadRequest.
  ///
  /// In ja, this message translates to:
  /// **'要求エラー'**
  String get ahKindBadRequest;

  /// No description provided for @ahKindNetwork.
  ///
  /// In ja, this message translates to:
  /// **'接続できない'**
  String get ahKindNetwork;

  /// No description provided for @ahKindParse.
  ///
  /// In ja, this message translates to:
  /// **'応答の形式違い'**
  String get ahKindParse;

  /// No description provided for @ahKindOther.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get ahKindOther;

  /// No description provided for @ahRecentErrors.
  ///
  /// In ja, this message translates to:
  /// **'最近のエラー'**
  String get ahRecentErrors;

  /// No description provided for @ahNoErrors.
  ///
  /// In ja, this message translates to:
  /// **'この期間のエラーはありません'**
  String get ahNoErrors;

  /// No description provided for @ahPing.
  ///
  /// In ja, this message translates to:
  /// **'接続テスト'**
  String get ahPing;

  /// No description provided for @ahPingOk.
  ///
  /// In ja, this message translates to:
  /// **'接続OK（{ms} ms・{model}）'**
  String ahPingOk(int ms, String model);

  /// No description provided for @ahPingFailed.
  ///
  /// In ja, this message translates to:
  /// **'接続できません: {kind}'**
  String ahPingFailed(String kind);

  /// No description provided for @ahHowJudged.
  ///
  /// In ja, this message translates to:
  /// **'判定のしかた'**
  String get ahHowJudged;

  /// No description provided for @ahHowJudgedBody.
  ///
  /// In ja, this message translates to:
  /// **'4つの指標のうち一番悪い判定が全体の判定です（データのない指標は数えません）。最後の呼び出しがキー未設定・キー拒否・回数上限で失敗していれば、ほかの指標に関係なく「異常」になります。'**
  String get ahHowJudgedBody;

  /// No description provided for @ahRefresh.
  ///
  /// In ja, this message translates to:
  /// **'更新'**
  String get ahRefresh;

  /// No description provided for @errorAiCredits.
  ///
  /// In ja, this message translates to:
  /// **'AIの利用枠（前払いクレジット・回数上限）を使い切っているため、AIで読み取れませんでした。Google AI Studio で残高と請求設定を確認してください。Excel・CSV と文字の入ったPDFはAIなしでも読み取れます。'**
  String get errorAiCredits;

  /// No description provided for @errorAiKey.
  ///
  /// In ja, this message translates to:
  /// **'AIのAPIキーが使えないため、AIで読み取れませんでした。管理 → AIの稼働状況 で接続テストをしてください。'**
  String get errorAiKey;

  /// No description provided for @ibStateDraft.
  ///
  /// In ja, this message translates to:
  /// **'下書き'**
  String get ibStateDraft;

  /// No description provided for @ibStateExpected.
  ///
  /// In ja, this message translates to:
  /// **'入荷待ち'**
  String get ibStateExpected;

  /// No description provided for @ibStatePartial.
  ///
  /// In ja, this message translates to:
  /// **'一部入荷'**
  String get ibStatePartial;

  /// No description provided for @ibStateReceived.
  ///
  /// In ja, this message translates to:
  /// **'入荷済'**
  String get ibStateReceived;

  /// No description provided for @ibStateOver.
  ///
  /// In ja, this message translates to:
  /// **'超過入荷'**
  String get ibStateOver;

  /// No description provided for @ibStateClosed.
  ///
  /// In ja, this message translates to:
  /// **'締め（不足あり）'**
  String get ibStateClosed;

  /// No description provided for @ibStateCancelled.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get ibStateCancelled;

  /// No description provided for @ibStateOnHold.
  ///
  /// In ja, this message translates to:
  /// **'保留'**
  String get ibStateOnHold;

  /// No description provided for @ibDocPurchaseConfirmation.
  ///
  /// In ja, this message translates to:
  /// **'注文確認書'**
  String get ibDocPurchaseConfirmation;

  /// No description provided for @ibDocDeliverySchedule.
  ///
  /// In ja, this message translates to:
  /// **'納品予定表'**
  String get ibDocDeliverySchedule;

  /// No description provided for @ibDocDeliveryNote.
  ///
  /// In ja, this message translates to:
  /// **'納品書'**
  String get ibDocDeliveryNote;

  /// No description provided for @ibDocInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get ibDocInvoice;

  /// No description provided for @ibDocOther.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get ibDocOther;

  /// No description provided for @ibDocType.
  ///
  /// In ja, this message translates to:
  /// **'書類の種類'**
  String get ibDocType;

  /// No description provided for @ibExpectedArrival.
  ///
  /// In ja, this message translates to:
  /// **'予定入荷日'**
  String get ibExpectedArrival;

  /// No description provided for @ibScheduledInspection.
  ///
  /// In ja, this message translates to:
  /// **'予定検品日'**
  String get ibScheduledInspection;

  /// No description provided for @ibUndated.
  ///
  /// In ja, this message translates to:
  /// **'未定'**
  String get ibUndated;

  /// No description provided for @ibSetDate.
  ///
  /// In ja, this message translates to:
  /// **'日付を選ぶ'**
  String get ibSetDate;

  /// No description provided for @ibClearDate.
  ///
  /// In ja, this message translates to:
  /// **'未定にする'**
  String get ibClearDate;

  /// No description provided for @ibChange.
  ///
  /// In ja, this message translates to:
  /// **'変更'**
  String get ibChange;

  /// No description provided for @ibInvoiceNote.
  ///
  /// In ja, this message translates to:
  /// **'請求書の数量は入荷の実績になりません。入荷予定の候補として登録し、実際に届いた数は入荷受付で確定します。'**
  String get ibInvoiceNote;

  /// No description provided for @ibDatesSection.
  ///
  /// In ja, this message translates to:
  /// **'書類と予定'**
  String get ibDatesSection;

  /// No description provided for @ibDatesHint.
  ///
  /// In ja, this message translates to:
  /// **'仕入先から日付をもらっていなければ「未定」のままにしてください。今日や明日を勝手に入れることはありません。'**
  String get ibDatesHint;

  /// No description provided for @ibUseDocDate.
  ///
  /// In ja, this message translates to:
  /// **'書類の日付（{date}）を予定入荷日にする'**
  String ibUseDocDate(String date);

  /// No description provided for @ibDuplicateTitle.
  ///
  /// In ja, this message translates to:
  /// **'この書類は既に登録されています'**
  String get ibDuplicateTitle;

  /// No description provided for @ibDuplicateSameFile.
  ///
  /// In ja, this message translates to:
  /// **'同じファイル'**
  String get ibDuplicateSameFile;

  /// No description provided for @ibDuplicateSameNumber.
  ///
  /// In ja, this message translates to:
  /// **'同じ書類番号'**
  String get ibDuplicateSameNumber;

  /// No description provided for @ibOpenExisting.
  ///
  /// In ja, this message translates to:
  /// **'既存データを開く'**
  String get ibOpenExisting;

  /// No description provided for @ibUpdateExisting.
  ///
  /// In ja, this message translates to:
  /// **'この書類で既存の入荷予定を更新'**
  String get ibUpdateExisting;

  /// No description provided for @ibRegisterSeparately.
  ///
  /// In ja, this message translates to:
  /// **'別書類として登録'**
  String get ibRegisterSeparately;

  /// No description provided for @ibUpdatedExisting.
  ///
  /// In ja, this message translates to:
  /// **'既存の入荷予定を更新しました'**
  String get ibUpdatedExisting;

  /// No description provided for @ibMatchPercent.
  ///
  /// In ja, this message translates to:
  /// **'一致度 {pct}%'**
  String ibMatchPercent(int pct);

  /// No description provided for @ibMatchNeedsCheck.
  ///
  /// In ja, this message translates to:
  /// **'要確認'**
  String get ibMatchNeedsCheck;

  /// No description provided for @ibCandidates.
  ///
  /// In ja, this message translates to:
  /// **'候補'**
  String get ibCandidates;

  /// No description provided for @ibUseCandidate.
  ///
  /// In ja, this message translates to:
  /// **'この商品で確定'**
  String get ibUseCandidate;

  /// No description provided for @ibNewProductCandidate.
  ///
  /// In ja, this message translates to:
  /// **'新商品候補 — 一致する商品がありません'**
  String get ibNewProductCandidate;

  /// No description provided for @ibDetailTitle.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定'**
  String get ibDetailTitle;

  /// No description provided for @ibPlanned.
  ///
  /// In ja, this message translates to:
  /// **'予定'**
  String get ibPlanned;

  /// No description provided for @ibReceivedQty.
  ///
  /// In ja, this message translates to:
  /// **'入荷済'**
  String get ibReceivedQty;

  /// No description provided for @ibRemaining.
  ///
  /// In ja, this message translates to:
  /// **'残'**
  String get ibRemaining;

  /// No description provided for @ibOverQty.
  ///
  /// In ja, this message translates to:
  /// **'超過 {n}'**
  String ibOverQty(int n);

  /// No description provided for @ibPlanTotals.
  ///
  /// In ja, this message translates to:
  /// **'予定 {planned}・入荷済 {received}・残 {remaining}'**
  String ibPlanTotals(int planned, int received, int remaining);

  /// No description provided for @ibExpectedOn.
  ///
  /// In ja, this message translates to:
  /// **'予定日 {date}'**
  String ibExpectedOn(String date);

  /// No description provided for @ibReceiveAction.
  ///
  /// In ja, this message translates to:
  /// **'入荷受付'**
  String get ibReceiveAction;

  /// No description provided for @ibLinesSection.
  ///
  /// In ja, this message translates to:
  /// **'商品ごとの予定と入荷'**
  String get ibLinesSection;

  /// No description provided for @ibReceiptsSection.
  ///
  /// In ja, this message translates to:
  /// **'入荷実績（分納）'**
  String get ibReceiptsSection;

  /// No description provided for @ibReceiptSeq.
  ///
  /// In ja, this message translates to:
  /// **'第{n}回入荷'**
  String ibReceiptSeq(int n);

  /// No description provided for @ibNoReceipts.
  ///
  /// In ja, this message translates to:
  /// **'まだ入荷はありません'**
  String get ibNoReceipts;

  /// No description provided for @ibArrivedOn.
  ///
  /// In ja, this message translates to:
  /// **'実際の入荷日'**
  String get ibArrivedOn;

  /// No description provided for @ibInspectionPending.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち'**
  String get ibInspectionPending;

  /// No description provided for @ibInspectionDone.
  ///
  /// In ja, this message translates to:
  /// **'検品完了'**
  String get ibInspectionDone;

  /// No description provided for @ibInspectionScheduled.
  ///
  /// In ja, this message translates to:
  /// **'検品予定 {date}'**
  String ibInspectionScheduled(String date);

  /// No description provided for @ibInspectionStarted.
  ///
  /// In ja, this message translates to:
  /// **'検品開始 {date}'**
  String ibInspectionStarted(String date);

  /// No description provided for @ibInspectionCompleted.
  ///
  /// In ja, this message translates to:
  /// **'検品完了 {date}'**
  String ibInspectionCompleted(String date);

  /// No description provided for @ibInspectionPassFail.
  ///
  /// In ja, this message translates to:
  /// **'合格 {pass}・不合格 {fail}'**
  String ibInspectionPassFail(int pass, int fail);

  /// No description provided for @ibInspectionProposed.
  ///
  /// In ja, this message translates to:
  /// **'検品予定日は {date} です。'**
  String ibInspectionProposed(String date);

  /// No description provided for @ibMoveInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品予定日を変更'**
  String get ibMoveInspection;

  /// No description provided for @ibDocumentsSection.
  ///
  /// In ja, this message translates to:
  /// **'添付ファイル'**
  String get ibDocumentsSection;

  /// No description provided for @ibNoDocuments.
  ///
  /// In ja, this message translates to:
  /// **'添付ファイルはありません'**
  String get ibNoDocuments;

  /// No description provided for @ibHistorySection.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定の履歴'**
  String get ibHistorySection;

  /// No description provided for @ibDatesSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get ibDatesSaved;

  /// No description provided for @ibHold.
  ///
  /// In ja, this message translates to:
  /// **'保留にする'**
  String get ibHold;

  /// No description provided for @ibUnhold.
  ///
  /// In ja, this message translates to:
  /// **'保留を解除'**
  String get ibUnhold;

  /// No description provided for @ibEvCreated.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定を作成（予定日: {date}）'**
  String ibEvCreated(String date);

  /// No description provided for @ibEvExpectedChanged.
  ///
  /// In ja, this message translates to:
  /// **'予定入荷日: {from} → {to}'**
  String ibEvExpectedChanged(String from, String to);

  /// No description provided for @ibEvInspectionDateChanged.
  ///
  /// In ja, this message translates to:
  /// **'予定検品日: {from} → {to}'**
  String ibEvInspectionDateChanged(String from, String to);

  /// No description provided for @ibEvStateChanged.
  ///
  /// In ja, this message translates to:
  /// **'状態: {from} → {to}'**
  String ibEvStateChanged(String from, String to);

  /// No description provided for @ibEvReceived.
  ///
  /// In ja, this message translates to:
  /// **'入荷を受け付けました'**
  String get ibEvReceived;

  /// No description provided for @ibEvArrivalSet.
  ///
  /// In ja, this message translates to:
  /// **'実際の入荷日: {from} → {to}'**
  String ibEvArrivalSet(String from, String to);

  /// No description provided for @ibEvOverReceipt.
  ///
  /// In ja, this message translates to:
  /// **'予定超過を受付（{choice}）'**
  String ibEvOverReceipt(String choice);

  /// No description provided for @ibEvCancelled.
  ///
  /// In ja, this message translates to:
  /// **'入荷を取り消しました'**
  String get ibEvCancelled;

  /// No description provided for @ibEvItemRecorded.
  ///
  /// In ja, this message translates to:
  /// **'受入 {jan} ×{qty}'**
  String ibEvItemRecorded(String jan, String qty);

  /// No description provided for @ibEvInspectionOpened.
  ///
  /// In ja, this message translates to:
  /// **'検品待ちに登録'**
  String get ibEvInspectionOpened;

  /// No description provided for @ibEvInspectionConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'検品を完了しました'**
  String get ibEvInspectionConfirmed;

  /// No description provided for @ibOverTitle.
  ///
  /// In ja, this message translates to:
  /// **'予定数量を超えています'**
  String get ibOverTitle;

  /// No description provided for @ibOverLine.
  ///
  /// In ja, this message translates to:
  /// **'予定 {planned}・入荷済 {received}・今回 {arriving}・超過 {over}'**
  String ibOverLine(int planned, int received, int arriving, int over);

  /// No description provided for @ibOverAccept.
  ///
  /// In ja, this message translates to:
  /// **'全量受入'**
  String get ibOverAccept;

  /// No description provided for @ibOverCap.
  ///
  /// In ja, this message translates to:
  /// **'予定数のみ受入'**
  String get ibOverCap;

  /// No description provided for @ibOverHold.
  ///
  /// In ja, this message translates to:
  /// **'超過分は保留で受入'**
  String get ibOverHold;

  /// No description provided for @ibOverAcceptNoPermission.
  ///
  /// In ja, this message translates to:
  /// **'全量受入には承認の権限が必要です。保留で受け入れると、権限のある人が後で判断できます。'**
  String get ibOverAcceptNoPermission;

  /// No description provided for @ibCandidatesApplied.
  ///
  /// In ja, this message translates to:
  /// **'納品書の数量 {n} 件を候補として入れました。届いた数を確認してから確定してください。'**
  String ibCandidatesApplied(int n);

  /// No description provided for @ibTodayTitle.
  ///
  /// In ja, this message translates to:
  /// **'今日の入荷'**
  String get ibTodayTitle;

  /// No description provided for @ibTodayDue.
  ///
  /// In ja, this message translates to:
  /// **'今日の入荷予定'**
  String get ibTodayDue;

  /// No description provided for @ibTodayOverdue.
  ///
  /// In ja, this message translates to:
  /// **'遅れ'**
  String get ibTodayOverdue;

  /// No description provided for @ibTodayUndated.
  ///
  /// In ja, this message translates to:
  /// **'予定日未定'**
  String get ibTodayUndated;

  /// No description provided for @ibTodayAwaitingInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち'**
  String get ibTodayAwaitingInspection;

  /// No description provided for @ibTodayPutaway.
  ///
  /// In ja, this message translates to:
  /// **'棚入れ待ち'**
  String get ibTodayPutaway;

  /// No description provided for @ibTodayEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この先1週間の入荷予定はありません'**
  String get ibTodayEmpty;

  /// No description provided for @ibProductHistory.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・入荷・検品の履歴'**
  String get ibProductHistory;

  /// No description provided for @ibSupplierNames.
  ///
  /// In ja, this message translates to:
  /// **'仕入先での呼び名'**
  String get ibSupplierNames;

  /// No description provided for @ibAliases.
  ///
  /// In ja, this message translates to:
  /// **'AI認識用別名'**
  String get ibAliases;

  /// No description provided for @ibOpenPlans.
  ///
  /// In ja, this message translates to:
  /// **'入荷待ちの予定'**
  String get ibOpenPlans;

  /// No description provided for @ibNoHistory.
  ///
  /// In ja, this message translates to:
  /// **'入荷の記録はまだありません'**
  String get ibNoHistory;

  /// No description provided for @ibLastSeen.
  ///
  /// In ja, this message translates to:
  /// **'最終 {date}'**
  String ibLastSeen(String date);

  /// No description provided for @featSupplierProductNames.
  ///
  /// In ja, this message translates to:
  /// **'仕入先商品名'**
  String get featSupplierProductNames;

  /// No description provided for @featSupplierProductNamesDesc.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごとの商品名・コードと、それが指す自社の商品'**
  String get featSupplierProductNamesDesc;

  /// No description provided for @spnSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の商品名・コード・JAN・自社商品名で探す'**
  String get spnSearchHint;

  /// No description provided for @spnEmpty.
  ///
  /// In ja, this message translates to:
  /// **'仕入先商品名はまだありません'**
  String get spnEmpty;

  /// No description provided for @spnEmptyBody.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ファイルの行を自社の商品に紐付けると、ここに自動で登録されます。'**
  String get spnEmptyBody;

  /// No description provided for @rpEnglishName.
  ///
  /// In ja, this message translates to:
  /// **'英語標準名'**
  String get rpEnglishName;

  /// No description provided for @rpSuggestEnglish.
  ///
  /// In ja, this message translates to:
  /// **'AIで英語標準名を提案'**
  String get rpSuggestEnglish;

  /// No description provided for @rpSuggestEnglishHint.
  ///
  /// In ja, this message translates to:
  /// **'提案は確定されません。確認・修正してから登録してください。仕入先名は入りません。'**
  String get rpSuggestEnglishHint;

  /// No description provided for @rpEnglishSuggested.
  ///
  /// In ja, this message translates to:
  /// **'{n} 件の英語名を提案しました'**
  String rpEnglishSuggested(int n);

  /// No description provided for @akTitle.
  ///
  /// In ja, this message translates to:
  /// **'Gemini APIキー'**
  String get akTitle;

  /// No description provided for @akIntro.
  ///
  /// In ja, this message translates to:
  /// **'AIを呼ぶときに使うキーです。登録したキーは暗号化して保存し、画面には末尾4文字だけを表示します。使うキーを選ぶと、1分以内に切り替わります。'**
  String get akIntro;

  /// No description provided for @akAdd.
  ///
  /// In ja, this message translates to:
  /// **'キーを登録'**
  String get akAdd;

  /// No description provided for @akEdit.
  ///
  /// In ja, this message translates to:
  /// **'キーを編集'**
  String get akEdit;

  /// No description provided for @akServerKey.
  ///
  /// In ja, this message translates to:
  /// **'サーバーの設定キー（GEMINI_API_KEY）'**
  String get akServerKey;

  /// No description provided for @akServerKeyHint.
  ///
  /// In ja, this message translates to:
  /// **'キーを選ばないときは、Supabase に設定したキーを使います'**
  String get akServerKeyHint;

  /// No description provided for @akInUse.
  ///
  /// In ja, this message translates to:
  /// **'使用中'**
  String get akInUse;

  /// No description provided for @akTierFree.
  ///
  /// In ja, this message translates to:
  /// **'無料枠'**
  String get akTierFree;

  /// No description provided for @akTierPaid.
  ///
  /// In ja, this message translates to:
  /// **'有料'**
  String get akTierPaid;

  /// No description provided for @akTierUnknown.
  ///
  /// In ja, this message translates to:
  /// **'不明'**
  String get akTierUnknown;

  /// No description provided for @akDefaultModel.
  ///
  /// In ja, this message translates to:
  /// **'モデル: 既定'**
  String get akDefaultModel;

  /// No description provided for @akCalls24h.
  ///
  /// In ja, this message translates to:
  /// **'24時間で {n} 回（失敗 {failed}）'**
  String akCalls24h(int n, int failed);

  /// No description provided for @akNotUsedYet.
  ///
  /// In ja, this message translates to:
  /// **'まだ使われていません'**
  String get akNotUsedYet;

  /// No description provided for @akLastOk.
  ///
  /// In ja, this message translates to:
  /// **'最後の呼び出し: 正常'**
  String get akLastOk;

  /// No description provided for @akLastFailed.
  ///
  /// In ja, this message translates to:
  /// **'最後の呼び出し: {kind}'**
  String akLastFailed(String kind);

  /// No description provided for @akSwitched.
  ///
  /// In ja, this message translates to:
  /// **'使うキーを切り替えました。1分以内に反映されます。'**
  String get akSwitched;

  /// No description provided for @akTesting.
  ///
  /// In ja, this message translates to:
  /// **'接続を確かめています…'**
  String get akTesting;

  /// No description provided for @akRetireQ.
  ///
  /// In ja, this message translates to:
  /// **'「{label}」を削除しますか？'**
  String akRetireQ(String label);

  /// No description provided for @akRetireBody.
  ///
  /// In ja, this message translates to:
  /// **'キーは保存場所から消され、元には戻せません。'**
  String get akRetireBody;

  /// No description provided for @akRetireActiveBody.
  ///
  /// In ja, this message translates to:
  /// **'使用中のキーです。削除するとサーバーの設定キーに戻ります。キーは保存場所から消され、元には戻せません。'**
  String get akRetireActiveBody;

  /// No description provided for @akRetired.
  ///
  /// In ja, this message translates to:
  /// **'キーを削除しました'**
  String get akRetired;

  /// No description provided for @akAdded.
  ///
  /// In ja, this message translates to:
  /// **'キーを登録しました'**
  String get akAdded;

  /// No description provided for @akLabel.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get akLabel;

  /// No description provided for @akLabelHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 無料キー、本番用'**
  String get akLabelHint;

  /// No description provided for @akKey.
  ///
  /// In ja, this message translates to:
  /// **'APIキー'**
  String get akKey;

  /// No description provided for @akKeyHelp.
  ///
  /// In ja, this message translates to:
  /// **'Google AI Studio（ai.studio）の「Get API key」で作ったキーを貼り付けてください。保存後は表示されません。'**
  String get akKeyHelp;

  /// No description provided for @akNewKey.
  ///
  /// In ja, this message translates to:
  /// **'新しいAPIキー（変えるときだけ）'**
  String get akNewKey;

  /// No description provided for @akNewKeyHelp.
  ///
  /// In ja, this message translates to:
  /// **'空欄なら今のキー（{hint}）のままです'**
  String akNewKeyHelp(String hint);

  /// No description provided for @akModel.
  ///
  /// In ja, this message translates to:
  /// **'モデル（任意）'**
  String get akModel;

  /// No description provided for @akModelHint.
  ///
  /// In ja, this message translates to:
  /// **'空欄ならサーバーの既定のモデル'**
  String get akModelHint;

  /// No description provided for @akActivateNow.
  ///
  /// In ja, this message translates to:
  /// **'登録したらすぐにこのキーを使う'**
  String get akActivateNow;

  /// No description provided for @akNeedLabelKey.
  ///
  /// In ja, this message translates to:
  /// **'名前とAPIキーを入れてください'**
  String get akNeedLabelKey;

  /// No description provided for @akFreeTierNote.
  ///
  /// In ja, this message translates to:
  /// **'無料枠のキーは1分・1日の回数に上限があり、超えると時間が経つまで使えません。送った内容は Google のサービス改善に使われることがあります。前払いのクレジットを使い切った有料キーは、補充するまで使えません。'**
  String get akFreeTierNote;

  /// No description provided for @featMasterStockImport.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから商品・在庫登録'**
  String get featMasterStockImport;

  /// No description provided for @featMasterStockImportDesc.
  ///
  /// In ja, this message translates to:
  /// **'1つのファイルで①商品マスタ ②商品ライブラリーの在庫まで登録。問題があれば止めて、手動またはExcelで確認'**
  String get featMasterStockImportDesc;

  /// No description provided for @pmMasterStock.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから商品と在庫を登録（2段階）'**
  String get pmMasterStock;

  /// No description provided for @pmMasterStockDesc.
  ///
  /// In ja, this message translates to:
  /// **'①商品マスタ（仕入先の商品名・英語名など）→ ②在庫数。問題があれば止めて別の方法を案内します'**
  String get pmMasterStockDesc;

  /// No description provided for @miTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから商品と在庫を登録'**
  String get miTitle;

  /// No description provided for @miIntro.
  ///
  /// In ja, this message translates to:
  /// **'倉庫に入れる商品と数量の一覧（Excel・CSV・PDF・写真）を選ぶと、①商品マスタに仕入先の商品名・英語の商品名などを登録し、②商品ライブラリーの在庫にJANコードで数量を足します。読み取りに問題があるときは、何も登録せずに止めて、ほかの方法を案内します。'**
  String get miIntro;

  /// No description provided for @miStepFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get miStepFile;

  /// No description provided for @miStepMaster.
  ///
  /// In ja, this message translates to:
  /// **'①商品マスタ'**
  String get miStepMaster;

  /// No description provided for @miStepStock.
  ///
  /// In ja, this message translates to:
  /// **'②在庫'**
  String get miStepStock;

  /// No description provided for @miPick.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選んで登録'**
  String get miPick;

  /// No description provided for @miReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取っています…'**
  String get miReading;

  /// No description provided for @miRegistering.
  ///
  /// In ja, this message translates to:
  /// **'商品マスタに登録しています…'**
  String get miRegistering;

  /// No description provided for @miApplying.
  ///
  /// In ja, this message translates to:
  /// **'在庫に反映しています…'**
  String get miApplying;

  /// No description provided for @miStoppedTitle.
  ///
  /// In ja, this message translates to:
  /// **'問題があったため、登録を止めました'**
  String get miStoppedTitle;

  /// No description provided for @miStoppedBody.
  ///
  /// In ja, this message translates to:
  /// **'商品マスタにも在庫にも、まだ何も登録していません。次のどちらかの方法で続けられます。'**
  String get miStoppedBody;

  /// No description provided for @miProblemsCount.
  ///
  /// In ja, this message translates to:
  /// **'止めた理由: {n}件'**
  String miProblemsCount(int n);

  /// No description provided for @miLine.
  ///
  /// In ja, this message translates to:
  /// **'{n}行目'**
  String miLine(int n);

  /// No description provided for @miFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル全体'**
  String get miFile;

  /// No description provided for @miPbJanMissing.
  ///
  /// In ja, this message translates to:
  /// **'JANコードがありません'**
  String get miPbJanMissing;

  /// No description provided for @miPbJanInvalid.
  ///
  /// In ja, this message translates to:
  /// **'JANコードが正しくありません（{value}）'**
  String miPbJanInvalid(String value);

  /// No description provided for @miPbJanDuplicate.
  ///
  /// In ja, this message translates to:
  /// **'同じJANコードが2回あります（{value}）'**
  String miPbJanDuplicate(String value);

  /// No description provided for @miPbNameMissing.
  ///
  /// In ja, this message translates to:
  /// **'商品名がありません'**
  String get miPbNameMissing;

  /// No description provided for @miPbQtyInvalid.
  ///
  /// In ja, this message translates to:
  /// **'数量が数字ではありません（{value}）'**
  String miPbQtyInvalid(String value);

  /// No description provided for @miPbQtyMissing.
  ///
  /// In ja, this message translates to:
  /// **'数量がありません（在庫には0を足します）'**
  String get miPbQtyMissing;

  /// No description provided for @miPbAiDisagree.
  ///
  /// In ja, this message translates to:
  /// **'AIの2回の読み取りが一致しません'**
  String get miPbAiDisagree;

  /// No description provided for @miPbTotals.
  ///
  /// In ja, this message translates to:
  /// **'書類の合計と明細の合計が合いません'**
  String get miPbTotals;

  /// No description provided for @miPbUnverified.
  ///
  /// In ja, this message translates to:
  /// **'AIの2回の読み取りが一致しない行があります'**
  String get miPbUnverified;

  /// No description provided for @miPbNoLines.
  ///
  /// In ja, this message translates to:
  /// **'商品の行が見つかりません'**
  String get miPbNoLines;

  /// No description provided for @miPbNameEnMissing.
  ///
  /// In ja, this message translates to:
  /// **'英語の商品名がありません'**
  String get miPbNameEnMissing;

  /// No description provided for @miPbReadFailed.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを読み取れませんでした：{message}'**
  String miPbReadFailed(String message);

  /// No description provided for @miWayManual.
  ///
  /// In ja, this message translates to:
  /// **'手動で見分けて直す'**
  String get miWayManual;

  /// No description provided for @miWayManualDesc.
  ///
  /// In ja, this message translates to:
  /// **'読み取った内容を1行ずつ画面で確認・修正します。行の追加・削除もできます。'**
  String get miWayManualDesc;

  /// No description provided for @miWayExcel.
  ///
  /// In ja, this message translates to:
  /// **'AIでExcelに変換して確認する'**
  String get miWayExcel;

  /// No description provided for @miWayExcelDesc.
  ///
  /// In ja, this message translates to:
  /// **'読み取った内容をExcelにします。確認が必要なセルは黄色です。Excelで直して保存し、「確認したExcelを選ぶ」で選び直してください。元のファイルと変換したExcelはこの取込に保存され、あとからダウンロードできます。'**
  String get miWayExcelDesc;

  /// No description provided for @miWayTemplate.
  ///
  /// In ja, this message translates to:
  /// **'記入用のExcelをダウンロード'**
  String get miWayTemplate;

  /// No description provided for @miWayTemplateDesc.
  ///
  /// In ja, this message translates to:
  /// **'読み取れなかったときは、空のExcelに手で記入して「確認したExcelを選ぶ」で選び直せます。'**
  String get miWayTemplateDesc;

  /// No description provided for @miPickCorrected.
  ///
  /// In ja, this message translates to:
  /// **'確認したExcelを選ぶ'**
  String get miPickCorrected;

  /// No description provided for @miRetryRead.
  ///
  /// In ja, this message translates to:
  /// **'もう一度読み取る'**
  String get miRetryRead;

  /// No description provided for @miCancel.
  ///
  /// In ja, this message translates to:
  /// **'この取込をやめる'**
  String get miCancel;

  /// No description provided for @miExcelSaved.
  ///
  /// In ja, this message translates to:
  /// **'Excelを保存しました。確認して直したら「確認したExcelを選ぶ」から選んでください。'**
  String get miExcelSaved;

  /// No description provided for @miNotOurSheet.
  ///
  /// In ja, this message translates to:
  /// **'このExcelには「JANコード」の列が見つかりません'**
  String get miNotOurSheet;

  /// No description provided for @miDownloadOriginal.
  ///
  /// In ja, this message translates to:
  /// **'元のファイル'**
  String get miDownloadOriginal;

  /// No description provided for @miDownloadConverted.
  ///
  /// In ja, this message translates to:
  /// **'変換したExcel'**
  String get miDownloadConverted;

  /// No description provided for @miDownloadCorrected.
  ///
  /// In ja, this message translates to:
  /// **'確認したExcel'**
  String get miDownloadCorrected;

  /// No description provided for @miDownloaded.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードしました'**
  String get miDownloaded;

  /// No description provided for @miUploadFailed.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを保存できませんでした（登録は続けます）'**
  String get miUploadFailed;

  /// No description provided for @miManualTitle.
  ///
  /// In ja, this message translates to:
  /// **'1行ずつ確認'**
  String get miManualTitle;

  /// No description provided for @miManualHint.
  ///
  /// In ja, this message translates to:
  /// **'色の付いた項目を直してください。JANコードと商品名は必須です。数量は在庫に足す数です。'**
  String get miManualHint;

  /// No description provided for @miSuggestEn.
  ///
  /// In ja, this message translates to:
  /// **'英語名をAIで提案'**
  String get miSuggestEn;

  /// No description provided for @miAddLine.
  ///
  /// In ja, this message translates to:
  /// **'行を追加'**
  String get miAddLine;

  /// No description provided for @miDeleteLine.
  ///
  /// In ja, this message translates to:
  /// **'この行を削除'**
  String get miDeleteLine;

  /// No description provided for @miRegisterChecked.
  ///
  /// In ja, this message translates to:
  /// **'この内容で商品マスタに登録'**
  String get miRegisterChecked;

  /// No description provided for @miBack.
  ///
  /// In ja, this message translates to:
  /// **'戻る'**
  String get miBack;

  /// No description provided for @miFinish.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get miFinish;

  /// No description provided for @miFieldJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get miFieldJan;

  /// No description provided for @miFieldSupplierName.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の商品名'**
  String get miFieldSupplierName;

  /// No description provided for @miFieldName.
  ///
  /// In ja, this message translates to:
  /// **'自社の商品名（空なら仕入先の商品名）'**
  String get miFieldName;

  /// No description provided for @miFieldNameKnown.
  ///
  /// In ja, this message translates to:
  /// **'自社の商品名（今: {name}）'**
  String miFieldNameKnown(String name);

  /// No description provided for @miFieldNameEn.
  ///
  /// In ja, this message translates to:
  /// **'英語の商品名'**
  String get miFieldNameEn;

  /// No description provided for @miFieldMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get miFieldMaker;

  /// No description provided for @miFieldCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get miFieldCode;

  /// No description provided for @miFieldQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get miFieldQty;

  /// No description provided for @miFieldUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get miFieldUnit;

  /// No description provided for @miMasterDone.
  ///
  /// In ja, this message translates to:
  /// **'商品マスタに登録しました（新規 {created}・更新 {updated}・仕入先の商品名 {mapped}）'**
  String miMasterDone(int created, int updated, int mapped);

  /// No description provided for @miMasterSummary.
  ///
  /// In ja, this message translates to:
  /// **'商品マスタ: 新規 {created}・更新 {updated}'**
  String miMasterSummary(int created, int updated);

  /// No description provided for @miStockTitle.
  ///
  /// In ja, this message translates to:
  /// **'②商品ライブラリーの在庫に反映'**
  String get miStockTitle;

  /// No description provided for @miStockIntro.
  ///
  /// In ja, this message translates to:
  /// **'JANコードで商品を探し、今の在庫に数量を足します。今の在庫が違うときは、先に手で直してから足せます。元の数・直した数・足した数・合計は記録に残ります。'**
  String get miStockIntro;

  /// No description provided for @miWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫'**
  String get miWarehouse;

  /// No description provided for @miChooseWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'在庫を入れる倉庫を選んでください'**
  String get miChooseWarehouse;

  /// No description provided for @miNeedAdjust.
  ///
  /// In ja, this message translates to:
  /// **'在庫に反映するには「在庫調整」の権限が必要です'**
  String get miNeedAdjust;

  /// No description provided for @miOnHandNow.
  ///
  /// In ja, this message translates to:
  /// **'今の在庫'**
  String get miOnHandNow;

  /// No description provided for @miOnHandFix.
  ///
  /// In ja, this message translates to:
  /// **'今の在庫を手で直す'**
  String get miOnHandFix;

  /// No description provided for @miAddQty.
  ///
  /// In ja, this message translates to:
  /// **'足す数'**
  String get miAddQty;

  /// No description provided for @miTotal.
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get miTotal;

  /// No description provided for @miSupplierCalls.
  ///
  /// In ja, this message translates to:
  /// **'仕入先: {name}'**
  String miSupplierCalls(String name);

  /// No description provided for @miApplyStock.
  ///
  /// In ja, this message translates to:
  /// **'{n}件を在庫に反映'**
  String miApplyStock(int n);

  /// No description provided for @miLater.
  ///
  /// In ja, this message translates to:
  /// **'あとで反映する'**
  String get miLater;

  /// No description provided for @miStockDone.
  ///
  /// In ja, this message translates to:
  /// **'在庫に反映しました（{lines}件・合計 {added}個を追加）'**
  String miStockDone(int lines, int added);

  /// No description provided for @miResultLine.
  ///
  /// In ja, this message translates to:
  /// **'元の在庫 {before} ＋ 追加 {added} ＝ {after}'**
  String miResultLine(String before, String added, String after);

  /// No description provided for @miResultLineFixed.
  ///
  /// In ja, this message translates to:
  /// **'元の在庫 {before} → 手で直して {set} ＋ 追加 {added} ＝ {after}'**
  String miResultLineFixed(
      String before, String set, String added, String after);

  /// No description provided for @miNew.
  ///
  /// In ja, this message translates to:
  /// **'新規'**
  String get miNew;

  /// No description provided for @miUpdated.
  ///
  /// In ja, this message translates to:
  /// **'既存を更新'**
  String get miUpdated;

  /// No description provided for @miHistory.
  ///
  /// In ja, this message translates to:
  /// **'取込履歴'**
  String get miHistory;

  /// No description provided for @miHistoryEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ取込はありません'**
  String get miHistoryEmpty;

  /// No description provided for @miStatusReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取り中'**
  String get miStatusReading;

  /// No description provided for @miStatusStopped.
  ///
  /// In ja, this message translates to:
  /// **'停止（未登録）'**
  String get miStatusStopped;

  /// No description provided for @miStatusMasterDone.
  ///
  /// In ja, this message translates to:
  /// **'商品マスタ登録済み・在庫は未反映'**
  String get miStatusMasterDone;

  /// No description provided for @miStatusStockDone.
  ///
  /// In ja, this message translates to:
  /// **'在庫まで反映済み'**
  String get miStatusStockDone;

  /// No description provided for @miStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'中止'**
  String get miStatusCancelled;

  /// No description provided for @miOpenStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫に反映する'**
  String get miOpenStock;

  /// No description provided for @miOpenResult.
  ///
  /// In ja, this message translates to:
  /// **'結果を見る'**
  String get miOpenResult;

  /// No description provided for @miLinesCount.
  ///
  /// In ja, this message translates to:
  /// **'{n}行'**
  String miLinesCount(int n);

  /// No description provided for @miSheetName.
  ///
  /// In ja, this message translates to:
  /// **'商品と数量'**
  String get miSheetName;

  /// No description provided for @miSetOnHand.
  ///
  /// In ja, this message translates to:
  /// **'在庫数を変更'**
  String get miSetOnHand;

  /// No description provided for @miSetOnHandTitle.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」の在庫数'**
  String miSetOnHandTitle(String name);

  /// No description provided for @miSetOnHandHint.
  ///
  /// In ja, this message translates to:
  /// **'今ある数を入力します。前との差は「在庫調整（手動修正）」として記録されます。'**
  String get miSetOnHandHint;

  /// No description provided for @miSetOnHandWas.
  ///
  /// In ja, this message translates to:
  /// **'変更前: {n}'**
  String miSetOnHandWas(int n);

  /// No description provided for @miSetOnHandNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get miSetOnHandNote;

  /// No description provided for @miSetOnHandDone.
  ///
  /// In ja, this message translates to:
  /// **'在庫数を {before} → {after} に変更しました'**
  String miSetOnHandDone(int before, int after);

  /// No description provided for @featOutboundProposal.
  ///
  /// In ja, this message translates to:
  /// **'出荷の提案'**
  String get featOutboundProposal;

  /// No description provided for @featOutboundProposalDesc.
  ///
  /// In ja, this message translates to:
  /// **'在庫からパーセントまたは数量で出庫を作り、出荷先と出庫リストをExcelで送れる形にします'**
  String get featOutboundProposalDesc;

  /// No description provided for @featShipDestinations.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カード'**
  String get featShipDestinations;

  /// No description provided for @featShipDestinationsDesc.
  ///
  /// In ja, this message translates to:
  /// **'輸出に必要な相手先の会社・住所・担当者・電話番号などをカードで管理'**
  String get featShipDestinationsDesc;

  /// No description provided for @obIntro.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーの商品から、少ない数ずつでも出荷するものを選びます。チェックで選び（Shiftを押しながらで範囲選択）、一括設定（出せる数の％・在庫の％・一律◯個・出せる数ぜんぶ）か手入力で数量を決めて「出庫リストに追加」します。登録すると「出庫予定」になり、在庫をキープし、出庫カレンダー・梱包・総重量につながります。'**
  String get obIntro;

  /// No description provided for @obDestination.
  ///
  /// In ja, this message translates to:
  /// **'出荷先'**
  String get obDestination;

  /// No description provided for @obChooseDestination.
  ///
  /// In ja, this message translates to:
  /// **'保存した出荷先から選ぶ'**
  String get obChooseDestination;

  /// No description provided for @obDestNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい出荷先'**
  String get obDestNew;

  /// No description provided for @obDestEdit.
  ///
  /// In ja, this message translates to:
  /// **'出荷先を編集'**
  String get obDestEdit;

  /// No description provided for @obDestName.
  ///
  /// In ja, this message translates to:
  /// **'会社名（必須）'**
  String get obDestName;

  /// No description provided for @obDestDepartment.
  ///
  /// In ja, this message translates to:
  /// **'部署'**
  String get obDestDepartment;

  /// No description provided for @obDestContact.
  ///
  /// In ja, this message translates to:
  /// **'担当者'**
  String get obDestContact;

  /// No description provided for @obDestPostal.
  ///
  /// In ja, this message translates to:
  /// **'郵便番号'**
  String get obDestPostal;

  /// No description provided for @obDestCountry.
  ///
  /// In ja, this message translates to:
  /// **'国（JP・US など）'**
  String get obDestCountry;

  /// No description provided for @obDestAddress1.
  ///
  /// In ja, this message translates to:
  /// **'住所'**
  String get obDestAddress1;

  /// No description provided for @obDestAddress2.
  ///
  /// In ja, this message translates to:
  /// **'建物名・部屋番号など'**
  String get obDestAddress2;

  /// No description provided for @obDestPhone.
  ///
  /// In ja, this message translates to:
  /// **'電話番号'**
  String get obDestPhone;

  /// No description provided for @obDestEmail.
  ///
  /// In ja, this message translates to:
  /// **'メール'**
  String get obDestEmail;

  /// No description provided for @obDestNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get obDestNote;

  /// No description provided for @obDestAttn.
  ///
  /// In ja, this message translates to:
  /// **'{name} 様'**
  String obDestAttn(String name);

  /// No description provided for @obDestUsed.
  ///
  /// In ja, this message translates to:
  /// **'使った回数: {n}'**
  String obDestUsed(int n);

  /// No description provided for @obDestEmpty.
  ///
  /// In ja, this message translates to:
  /// **'保存した出荷先はまだありません'**
  String get obDestEmpty;

  /// No description provided for @obDestRetireQ.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を出荷先から外しますか？'**
  String obDestRetireQ(String name);

  /// No description provided for @obDestRetireBody.
  ///
  /// In ja, this message translates to:
  /// **'これまでの出庫に記録された宛先はそのまま残ります。'**
  String get obDestRetireBody;

  /// No description provided for @obNeedName.
  ///
  /// In ja, this message translates to:
  /// **'会社名を入れてください'**
  String get obNeedName;

  /// No description provided for @obShipDate.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日: 未定（押して決める）'**
  String get obShipDate;

  /// No description provided for @obShipDateIs.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日: {date}'**
  String obShipDateIs(String date);

  /// No description provided for @obHowMuch.
  ///
  /// In ja, this message translates to:
  /// **'選んだ商品の数量を一括で入れる'**
  String get obHowMuch;

  /// No description provided for @obModePercent.
  ///
  /// In ja, this message translates to:
  /// **'パーセントで提案'**
  String get obModePercent;

  /// No description provided for @obModeDirect.
  ///
  /// In ja, this message translates to:
  /// **'数量を直接入力'**
  String get obModeDirect;

  /// No description provided for @obPercent.
  ///
  /// In ja, this message translates to:
  /// **'割合'**
  String get obPercent;

  /// No description provided for @obBaseOnHand.
  ///
  /// In ja, this message translates to:
  /// **'全在庫に対して'**
  String get obBaseOnHand;

  /// No description provided for @obBaseFree.
  ///
  /// In ja, this message translates to:
  /// **'出荷可能数に対して'**
  String get obBaseFree;

  /// No description provided for @obRoundDown.
  ///
  /// In ja, this message translates to:
  /// **'端数切り捨て'**
  String get obRoundDown;

  /// No description provided for @obRoundNearest.
  ///
  /// In ja, this message translates to:
  /// **'四捨五入'**
  String get obRoundNearest;

  /// No description provided for @obRoundUp.
  ///
  /// In ja, this message translates to:
  /// **'端数切り上げ'**
  String get obRoundUp;

  /// No description provided for @obPropose.
  ///
  /// In ja, this message translates to:
  /// **'提案する'**
  String get obPropose;

  /// No description provided for @obProposed.
  ///
  /// In ja, this message translates to:
  /// **'{n}品目・合計 {units}個を提案しました。数量は直せます。'**
  String obProposed(int n, int units);

  /// No description provided for @obPercentInvalid.
  ///
  /// In ja, this message translates to:
  /// **'割合は0〜100で入れてください'**
  String get obPercentInvalid;

  /// No description provided for @obDirectHint.
  ///
  /// In ja, this message translates to:
  /// **'商品ごとに出す数を入れてください。チェックを外した商品は出しません。'**
  String get obDirectHint;

  /// No description provided for @obCapNote.
  ///
  /// In ja, this message translates to:
  /// **'出せる数（在庫 − キープ）を超える数も登録できますが、その分は不足として表示され、そろうまで自動で出庫済みになりません。'**
  String get obCapNote;

  /// No description provided for @obSearch.
  ///
  /// In ja, this message translates to:
  /// **'商品名・JAN・メーカーで絞り込み'**
  String get obSearch;

  /// No description provided for @obNoStock.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫に在庫がありません'**
  String get obNoStock;

  /// No description provided for @obStockLine.
  ///
  /// In ja, this message translates to:
  /// **'全在庫 {onHand} ・引当 {reserved} ・出庫予定 {inOpen} ・出荷可能 {free}'**
  String obStockLine(int onHand, int reserved, int inOpen, int free);

  /// No description provided for @obQty.
  ///
  /// In ja, this message translates to:
  /// **'出す数'**
  String get obQty;

  /// No description provided for @obOverShort.
  ///
  /// In ja, this message translates to:
  /// **'最大 {n}'**
  String obOverShort(int n);

  /// No description provided for @obOverFree.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」は出せる数（{free}）を超えています'**
  String obOverFree(String name, int free);

  /// No description provided for @obSummary.
  ///
  /// In ja, this message translates to:
  /// **'{n}品目・合計 {units}個'**
  String obSummary(int n, int units);

  /// No description provided for @obDraftExcel.
  ///
  /// In ja, this message translates to:
  /// **'Excelで確認（下書き）'**
  String get obDraftExcel;

  /// No description provided for @obCreate.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定として登録（{n}品目）'**
  String obCreate(int n);

  /// No description provided for @obNothing.
  ///
  /// In ja, this message translates to:
  /// **'出す商品がありません'**
  String get obNothing;

  /// No description provided for @obNeedDestination.
  ///
  /// In ja, this message translates to:
  /// **'出荷先を選ぶか、新しく登録してください'**
  String get obNeedDestination;

  /// No description provided for @obCreated.
  ///
  /// In ja, this message translates to:
  /// **'出庫 {number} を作成しました（{lines}品目・{units}個）'**
  String obCreated(String number, int lines, int units);

  /// No description provided for @obSheetExcel.
  ///
  /// In ja, this message translates to:
  /// **'出荷先と出庫リストをExcelでダウンロード'**
  String get obSheetExcel;

  /// No description provided for @obOpenShipment.
  ///
  /// In ja, this message translates to:
  /// **'出庫を開く（梱包・出荷へ）'**
  String get obOpenShipment;

  /// No description provided for @obAnother.
  ///
  /// In ja, this message translates to:
  /// **'続けて別の出庫を作る'**
  String get obAnother;

  /// No description provided for @obExcelSaved.
  ///
  /// In ja, this message translates to:
  /// **'Excelを保存しました。そのまま相手に送れます。'**
  String get obExcelSaved;

  /// No description provided for @obStockExcel.
  ///
  /// In ja, this message translates to:
  /// **'全在庫をExcelでダウンロード'**
  String get obStockExcel;

  /// No description provided for @obStockSaved.
  ///
  /// In ja, this message translates to:
  /// **'在庫一覧（{n}件）をExcelで保存しました'**
  String obStockSaved(int n);

  /// No description provided for @featPurchaseRequest.
  ///
  /// In ja, this message translates to:
  /// **'入荷希望リスト'**
  String get featPurchaseRequest;

  /// No description provided for @featPurchaseRequestDesc.
  ///
  /// In ja, this message translates to:
  /// **'エンド客（下流）からの入荷の希望や今後の計画をリストにし、商品ごとのまとめで在庫・キープと比べて足りない数を見る'**
  String get featPurchaseRequestDesc;

  /// No description provided for @prIntro.
  ///
  /// In ja, this message translates to:
  /// **'直送（仕入先から相手先へ直接送る）や出荷代行など、自社の在庫を通さない出荷を記録だけ残します。出荷明細のファイルを読み込むか、「行を追加」で1行ずつ入力してください。商品ライブラリーにない商品でも記録でき、在庫は動きません。'**
  String get prIntro;

  /// No description provided for @prNew.
  ///
  /// In ja, this message translates to:
  /// **'新しいリスト'**
  String get prNew;

  /// No description provided for @prEmpty.
  ///
  /// In ja, this message translates to:
  /// **'保存したリストはまだありません'**
  String get prEmpty;

  /// No description provided for @prRemoveQ.
  ///
  /// In ja, this message translates to:
  /// **'{number} を削除しますか？'**
  String prRemoveQ(String number);

  /// No description provided for @prSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先（任意）'**
  String get prSupplier;

  /// No description provided for @prSupplierNone.
  ///
  /// In ja, this message translates to:
  /// **'指定なし'**
  String get prSupplierNone;

  /// No description provided for @prStockOf.
  ///
  /// In ja, this message translates to:
  /// **'在庫の対象'**
  String get prStockOf;

  /// No description provided for @prAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'すべての倉庫'**
  String get prAllWarehouses;

  /// No description provided for @prTitleField.
  ///
  /// In ja, this message translates to:
  /// **'件名'**
  String get prTitleField;

  /// No description provided for @prReplyBy.
  ///
  /// In ja, this message translates to:
  /// **'回答期限を選ぶ'**
  String get prReplyBy;

  /// No description provided for @prReplyByIs.
  ///
  /// In ja, this message translates to:
  /// **'回答期限: {date}'**
  String prReplyByIs(String date);

  /// No description provided for @prBulkTitle.
  ///
  /// In ja, this message translates to:
  /// **'一括設定'**
  String get prBulkTitle;

  /// No description provided for @prModePercent.
  ///
  /// In ja, this message translates to:
  /// **'在庫の◯%'**
  String get prModePercent;

  /// No description provided for @prModeFixed.
  ///
  /// In ja, this message translates to:
  /// **'一律◯個'**
  String get prModeFixed;

  /// No description provided for @prModeMax.
  ///
  /// In ja, this message translates to:
  /// **'最大在庫まで'**
  String get prModeMax;

  /// No description provided for @prModePercentHint.
  ///
  /// In ja, this message translates to:
  /// **'今の在庫に対する割合です（在庫0の商品は0になります）。'**
  String get prModePercentHint;

  /// No description provided for @prModeFixedHint.
  ///
  /// In ja, this message translates to:
  /// **'選んだ商品すべてに同じ数を入れます。'**
  String get prModeFixedHint;

  /// No description provided for @prModeMaxHint.
  ///
  /// In ja, this message translates to:
  /// **'倉庫の最大在庫（なければ発注点）から今の在庫を引いた数です。'**
  String get prModeMaxHint;

  /// No description provided for @prBulkQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get prBulkQty;

  /// No description provided for @prBulkInvalid.
  ///
  /// In ja, this message translates to:
  /// **'一括設定の数を入れてください'**
  String get prBulkInvalid;

  /// No description provided for @prBulkApplied.
  ///
  /// In ja, this message translates to:
  /// **'{n}品目に数量を入れました'**
  String prBulkApplied(int n);

  /// No description provided for @prApplySelected.
  ///
  /// In ja, this message translates to:
  /// **'選択した{n}件に適用'**
  String prApplySelected(int n);

  /// No description provided for @prApplyVisible.
  ///
  /// In ja, this message translates to:
  /// **'表示中の{n}件に適用'**
  String prApplyVisible(int n);

  /// No description provided for @prOnlyInList.
  ///
  /// In ja, this message translates to:
  /// **'リストに入っている商品だけ'**
  String get prOnlyInList;

  /// No description provided for @prOnlySupplier.
  ///
  /// In ja, this message translates to:
  /// **'この仕入先の商品だけ'**
  String get prOnlySupplier;

  /// No description provided for @prRangeMode.
  ///
  /// In ja, this message translates to:
  /// **'範囲選択'**
  String get prRangeMode;

  /// No description provided for @prRangeHint.
  ///
  /// In ja, this message translates to:
  /// **'範囲選択: 最初の商品と最後の商品をタップすると、その間をすべて選択します。'**
  String get prRangeHint;

  /// No description provided for @prShiftHint.
  ///
  /// In ja, this message translates to:
  /// **'Shiftキーを押しながら選ぶと、前に選んだ商品との間をまとめて選択できます。'**
  String get prShiftHint;

  /// No description provided for @prSelectVisible.
  ///
  /// In ja, this message translates to:
  /// **'表示中をすべて選択'**
  String get prSelectVisible;

  /// No description provided for @prSelectedCount.
  ///
  /// In ja, this message translates to:
  /// **'{n}件選択中'**
  String prSelectedCount(int n);

  /// No description provided for @prInclude.
  ///
  /// In ja, this message translates to:
  /// **'リストに追加'**
  String get prInclude;

  /// No description provided for @prExclude.
  ///
  /// In ja, this message translates to:
  /// **'リストから除外'**
  String get prExclude;

  /// No description provided for @prClearSelection.
  ///
  /// In ja, this message translates to:
  /// **'選択を解除'**
  String get prClearSelection;

  /// No description provided for @prAddManual.
  ///
  /// In ja, this message translates to:
  /// **'手入力で商品を追加'**
  String get prAddManual;

  /// No description provided for @prAddManualOk.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get prAddManualOk;

  /// No description provided for @prManualName.
  ///
  /// In ja, this message translates to:
  /// **'手入力'**
  String get prManualName;

  /// No description provided for @prManualNeed.
  ///
  /// In ja, this message translates to:
  /// **'商品名と1以上の数量を入れてください'**
  String get prManualNeed;

  /// No description provided for @prManualTag.
  ///
  /// In ja, this message translates to:
  /// **'手入力'**
  String get prManualTag;

  /// No description provided for @prNoRows.
  ///
  /// In ja, this message translates to:
  /// **'表示する商品がありません'**
  String get prNoRows;

  /// No description provided for @prOnHand.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {n}'**
  String prOnHand(int n);

  /// No description provided for @prReorder.
  ///
  /// In ja, this message translates to:
  /// **'発注点 {n}'**
  String prReorder(int n);

  /// No description provided for @prMax.
  ///
  /// In ja, this message translates to:
  /// **'最大 {n}'**
  String prMax(int n);

  /// No description provided for @prTheirs.
  ///
  /// In ja, this message translates to:
  /// **'仕入先: {text}'**
  String prTheirs(String text);

  /// No description provided for @prQty.
  ///
  /// In ja, this message translates to:
  /// **'希望数'**
  String get prQty;

  /// No description provided for @prWithStock.
  ///
  /// In ja, this message translates to:
  /// **'Excelに当社在庫を載せる'**
  String get prWithStock;

  /// No description provided for @prExcel.
  ///
  /// In ja, this message translates to:
  /// **'Excelでダウンロード'**
  String get prExcel;

  /// No description provided for @prSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get prSave;

  /// No description provided for @prSaved.
  ///
  /// In ja, this message translates to:
  /// **'{number} を保存しました（{lines}品目・{units}個）'**
  String prSaved(String number, int lines, int units);

  /// No description provided for @prNothing.
  ///
  /// In ja, this message translates to:
  /// **'リストに商品がありません'**
  String get prNothing;

  /// No description provided for @akReadingTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取り用（ファイルの読み取り・商品名など）'**
  String get akReadingTitle;

  /// No description provided for @akSpecTitle.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量の調べもの用'**
  String get akSpecTitle;

  /// No description provided for @akSpecIntro.
  ///
  /// In ja, this message translates to:
  /// **'商品マスタの「AIでサイズ・重量を調べる」で使うキーです。Google検索を使うため、読み取りとは別のキーにすると回数や費用を分けられます。'**
  String get akSpecIntro;

  /// No description provided for @akSpecSameAsReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取り用と同じキーを使う'**
  String get akSpecSameAsReading;

  /// No description provided for @akSpecSameAsReadingHint.
  ///
  /// In ja, this message translates to:
  /// **'調べもの用のキーを選ばないときは、上で使用中のキーで調べます'**
  String get akSpecSameAsReadingHint;

  /// No description provided for @akLookups24h.
  ///
  /// In ja, this message translates to:
  /// **'24時間の調べもの {n} 回'**
  String akLookups24h(int n);

  /// No description provided for @akForLookup.
  ///
  /// In ja, this message translates to:
  /// **'調べもの用'**
  String get akForLookup;

  /// No description provided for @akPurpose.
  ///
  /// In ja, this message translates to:
  /// **'主な用途'**
  String get akPurpose;

  /// No description provided for @akPurposeReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取り用'**
  String get akPurposeReading;

  /// No description provided for @akPurposeLookup.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量の調べもの用'**
  String get akPurposeLookup;

  /// No description provided for @akActivateNowLookup.
  ///
  /// In ja, this message translates to:
  /// **'登録したらすぐ調べもの用に使う'**
  String get akActivateNowLookup;

  /// No description provided for @slButton.
  ///
  /// In ja, this message translates to:
  /// **'AIでサイズ・重量を調べる'**
  String get slButton;

  /// No description provided for @slTitle.
  ///
  /// In ja, this message translates to:
  /// **'AIでサイズ・重量を調べる'**
  String get slTitle;

  /// No description provided for @slSearching.
  ///
  /// In ja, this message translates to:
  /// **'Webで調べています…（数十秒かかることがあります）'**
  String get slSearching;

  /// No description provided for @slRetry.
  ///
  /// In ja, this message translates to:
  /// **'もう一度調べる'**
  String get slRetry;

  /// No description provided for @slNothingFound.
  ///
  /// In ja, this message translates to:
  /// **'確かな値は見つかりませんでした。手入力してください。'**
  String get slNothingFound;

  /// No description provided for @slWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量 {value}'**
  String slWeight(String value);

  /// No description provided for @slWeightNone.
  ///
  /// In ja, this message translates to:
  /// **'重量は見つかりませんでした'**
  String get slWeightNone;

  /// No description provided for @slSize.
  ///
  /// In ja, this message translates to:
  /// **'サイズ 幅{w}×奥行{d}×高さ{h} mm'**
  String slSize(String w, String d, String h);

  /// No description provided for @slSizeNone.
  ///
  /// In ja, this message translates to:
  /// **'サイズは見つかりませんでした'**
  String get slSizeNone;

  /// No description provided for @slBasisProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品本体の値'**
  String get slBasisProduct;

  /// No description provided for @slBasisPackage.
  ///
  /// In ja, this message translates to:
  /// **'パッケージ込みの値'**
  String get slBasisPackage;

  /// No description provided for @slBasisUnknown.
  ///
  /// In ja, this message translates to:
  /// **'本体かパッケージ込みか不明'**
  String get slBasisUnknown;

  /// No description provided for @slConfidence.
  ///
  /// In ja, this message translates to:
  /// **'確からしさ {n}%'**
  String slConfidence(int n);

  /// No description provided for @slCheckPlease.
  ///
  /// In ja, this message translates to:
  /// **'根拠のページを確認してから反映してください'**
  String get slCheckPlease;

  /// No description provided for @slSources.
  ///
  /// In ja, this message translates to:
  /// **'根拠のページ'**
  String get slSources;

  /// No description provided for @slNoSources.
  ///
  /// In ja, this message translates to:
  /// **'根拠のページは返ってきませんでした'**
  String get slNoSources;

  /// No description provided for @slKey.
  ///
  /// In ja, this message translates to:
  /// **'使ったキー: {label}'**
  String slKey(String label);

  /// No description provided for @slKeyFallback.
  ///
  /// In ja, this message translates to:
  /// **'調べもの用のキーが無いため、読み取り用のキー（{label}）で調べました'**
  String slKeyFallback(String label);

  /// No description provided for @slSave.
  ///
  /// In ja, this message translates to:
  /// **'チェックした値を反映'**
  String get slSave;

  /// No description provided for @slSaved.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量を反映しました（出どころ: Web）'**
  String get slSaved;

  /// No description provided for @slSavedNote.
  ///
  /// In ja, this message translates to:
  /// **'AIで調べた値（要確認）'**
  String get slSavedNote;

  /// No description provided for @obPriceTitle.
  ///
  /// In ja, this message translates to:
  /// **'価格（伝票に載せる値段）'**
  String get obPriceTitle;

  /// No description provided for @obPriceBase.
  ///
  /// In ja, this message translates to:
  /// **'基準にする列'**
  String get obPriceBase;

  /// No description provided for @obPriceRate.
  ///
  /// In ja, this message translates to:
  /// **'掛け率'**
  String get obPriceRate;

  /// No description provided for @obPricePercent.
  ///
  /// In ja, this message translates to:
  /// **'％'**
  String get obPricePercent;

  /// No description provided for @obPriceFormula.
  ///
  /// In ja, this message translates to:
  /// **'式'**
  String get obPriceFormula;

  /// No description provided for @obPriceValueInvalid.
  ///
  /// In ja, this message translates to:
  /// **'掛け率・％を数字で入れてください'**
  String get obPriceValueInvalid;

  /// No description provided for @obFormulaError.
  ///
  /// In ja, this message translates to:
  /// **'式が読めません: {err}'**
  String obFormulaError(String err);

  /// No description provided for @obPriceApplied.
  ///
  /// In ja, this message translates to:
  /// **'{n} 件の出荷単価を設定しました'**
  String obPriceApplied(int n);

  /// No description provided for @obPriceAppliedSkipped.
  ///
  /// In ja, this message translates to:
  /// **'{set} 件を設定、{skipped} 件は基準の値が無いため変えていません'**
  String obPriceAppliedSkipped(int set, int skipped);

  /// No description provided for @obStepCent.
  ///
  /// In ja, this message translates to:
  /// **'0.01単位'**
  String get obStepCent;

  /// No description provided for @obStep.
  ///
  /// In ja, this message translates to:
  /// **'{n}円単位'**
  String obStep(int n);

  /// No description provided for @obPriceApplyShipping.
  ///
  /// In ja, this message translates to:
  /// **'出荷する {n} 件に一括設定'**
  String obPriceApplyShipping(int n);

  /// No description provided for @obPriceApplyShown.
  ///
  /// In ja, this message translates to:
  /// **'表示中の {n} 件すべてに一括設定'**
  String obPriceApplyShown(int n);

  /// No description provided for @obPriceRateHint.
  ///
  /// In ja, this message translates to:
  /// **'基準 × 掛け率。例: 原価を基準に 1.3 → 原価の1.3倍、定価を基準に 0.7 → 7掛け'**
  String get obPriceRateHint;

  /// No description provided for @obPricePercentHint.
  ///
  /// In ja, this message translates to:
  /// **'基準 ± ％。例: +20 → 20%上乗せ、-10 → 10%引き'**
  String get obPricePercentHint;

  /// No description provided for @obPriceFormulaHint.
  ///
  /// In ja, this message translates to:
  /// **'使える名前: 原価・定価・販売価格・出荷単価・基準（選んだ列）。関数: ROUND / ROUNDUP / ROUNDDOWN(値, 桁)、CEILING / FLOOR(値, 単位)、MIN / MAX / ABS。例: ROUNDUP(原価*1.3, -1)、MAX(原価*1.2, 定価*0.6)、基準*(1+15%)'**
  String get obPriceFormulaHint;

  /// No description provided for @obSheetColumns.
  ///
  /// In ja, this message translates to:
  /// **'伝票に載せる値段:'**
  String get obSheetColumns;

  /// No description provided for @obColCost.
  ///
  /// In ja, this message translates to:
  /// **'原価'**
  String get obColCost;

  /// No description provided for @obColList.
  ///
  /// In ja, this message translates to:
  /// **'定価'**
  String get obColList;

  /// No description provided for @obColSell.
  ///
  /// In ja, this message translates to:
  /// **'販売価格'**
  String get obColSell;

  /// No description provided for @obColShip.
  ///
  /// In ja, this message translates to:
  /// **'出荷単価'**
  String get obColShip;

  /// No description provided for @obBaseShip.
  ///
  /// In ja, this message translates to:
  /// **'今の出荷単価（掛け率後）'**
  String get obBaseShip;

  /// No description provided for @obBelowCost.
  ///
  /// In ja, this message translates to:
  /// **'原価割れです'**
  String get obBelowCost;

  /// No description provided for @obAmountTotal.
  ///
  /// In ja, this message translates to:
  /// **'出荷金額の合計 ¥{amount}'**
  String obAmountTotal(String amount);

  /// No description provided for @obPricesLine.
  ///
  /// In ja, this message translates to:
  /// **'原価 {cost} · 定価 {list} · 販売価格 {sell}'**
  String obPricesLine(String cost, String list, String sell);

  /// No description provided for @plAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'全倉庫'**
  String get plAllWarehouses;

  /// No description provided for @plShowingWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'表示中の倉庫: {name}'**
  String plShowingWarehouse(String name);

  /// No description provided for @plStockSummary.
  ///
  /// In ja, this message translates to:
  /// **'在庫あり {items}品目・合計 {units}{unit}'**
  String plStockSummary(int items, int units, String unit);

  /// No description provided for @plWarehouseInactive.
  ///
  /// In ja, this message translates to:
  /// **'停止中'**
  String get plWarehouseInactive;

  /// No description provided for @plSplitOn.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を2画面で並べる'**
  String get plSplitOn;

  /// No description provided for @plSplitOff.
  ///
  /// In ja, this message translates to:
  /// **'1画面に戻す'**
  String get plSplitOff;

  /// No description provided for @plStockAll.
  ///
  /// In ja, this message translates to:
  /// **'全商品'**
  String get plStockAll;

  /// No description provided for @plStockIn.
  ///
  /// In ja, this message translates to:
  /// **'在庫あり'**
  String get plStockIn;

  /// No description provided for @plStockOut.
  ///
  /// In ja, this message translates to:
  /// **'在庫なし'**
  String get plStockOut;

  /// No description provided for @plStockLine.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {onHand} · 引当 {reserved} · 出荷可能 {available}'**
  String plStockLine(int onHand, int reserved, int available);

  /// No description provided for @plStockShort.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {onHand}（出荷可能 {available}）'**
  String plStockShort(int onHand, int available);

  /// No description provided for @plNoStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫なし'**
  String get plNoStock;

  /// No description provided for @plNoStockHere.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫に在庫なし'**
  String get plNoStockHere;

  /// No description provided for @plNoneInStock.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫に在庫のある商品はありません'**
  String get plNoneInStock;

  /// No description provided for @plNoneOutOfStock.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫で在庫切れの商品はありません'**
  String get plNoneOutOfStock;

  /// No description provided for @copyAction.
  ///
  /// In ja, this message translates to:
  /// **'コピー'**
  String get copyAction;

  /// No description provided for @copiedValue.
  ///
  /// In ja, this message translates to:
  /// **'「{value}」をコピーしました'**
  String copiedValue(String value);

  /// No description provided for @whFieldCodeOptional.
  ///
  /// In ja, this message translates to:
  /// **'倉庫コード（空欄で自動）'**
  String get whFieldCodeOptional;

  /// No description provided for @whCodeAuto.
  ///
  /// In ja, this message translates to:
  /// **'空欄なら「{code}」で登録します。変えたいときだけ入力してください'**
  String whCodeAuto(String code);

  /// No description provided for @supViewSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごと'**
  String get supViewSuppliers;

  /// No description provided for @supViewNames.
  ///
  /// In ja, this message translates to:
  /// **'商品名の一覧'**
  String get supViewNames;

  /// No description provided for @supSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'仕入先名・コード・よく仕入れる商品で探す'**
  String get supSearchHint;

  /// No description provided for @supEmpty.
  ///
  /// In ja, this message translates to:
  /// **'仕入先がありません'**
  String get supEmpty;

  /// No description provided for @supCardStats.
  ///
  /// In ja, this message translates to:
  /// **'取扱 {products}品目 · 仕入 {purchases}回 · 合計 {units}個'**
  String supCardStats(int products, int purchases, int units);

  /// No description provided for @supLastAt.
  ///
  /// In ja, this message translates to:
  /// **'最終仕入 {date}'**
  String supLastAt(String date);

  /// No description provided for @supNoPurchases.
  ///
  /// In ja, this message translates to:
  /// **'まだ仕入れの記録はありません'**
  String get supNoPurchases;

  /// No description provided for @supTop.
  ///
  /// In ja, this message translates to:
  /// **'よく仕入れる: {names}'**
  String supTop(String names);

  /// No description provided for @supTabProducts.
  ///
  /// In ja, this message translates to:
  /// **'よく仕入れる商品（{n}）'**
  String supTabProducts(int n);

  /// No description provided for @supTabHistory.
  ///
  /// In ja, this message translates to:
  /// **'仕入れの履歴（{n}）'**
  String supTabHistory(int n);

  /// No description provided for @supTotals.
  ///
  /// In ja, this message translates to:
  /// **'仕入 {purchases}回 · 合計 {units}個'**
  String supTotals(int purchases, String units);

  /// No description provided for @supNoProducts.
  ///
  /// In ja, this message translates to:
  /// **'この仕入先の商品はまだありません'**
  String get supNoProducts;

  /// No description provided for @supNoProductsBody.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を付けて請求書・納品書を取り込むか、発注すると、ここに並びます。'**
  String get supNoProductsBody;

  /// No description provided for @supNextOrderHint.
  ///
  /// In ja, this message translates to:
  /// **'前回仕入れた商品はチェック済みで、数量は前回と同じです。確認して「入荷希望リストを作る」を押すと、この仕入先あての入荷希望リストになります（Excelで送れます）。'**
  String get supNextOrderHint;

  /// No description provided for @supQtyLast.
  ///
  /// In ja, this message translates to:
  /// **'数量: 前回と同じ'**
  String get supQtyLast;

  /// No description provided for @supQtyAverage.
  ///
  /// In ja, this message translates to:
  /// **'数量: 平均'**
  String get supQtyAverage;

  /// No description provided for @supQtyNone.
  ///
  /// In ja, this message translates to:
  /// **'数量: 空欄'**
  String get supQtyNone;

  /// No description provided for @supSelectAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて選ぶ'**
  String get supSelectAll;

  /// No description provided for @supSelectDue.
  ///
  /// In ja, this message translates to:
  /// **'次回目安を過ぎたものだけ'**
  String get supSelectDue;

  /// No description provided for @supClear.
  ///
  /// In ja, this message translates to:
  /// **'選択解除'**
  String get supClear;

  /// No description provided for @supStockIn.
  ///
  /// In ja, this message translates to:
  /// **'在庫: {warehouse}'**
  String supStockIn(String warehouse);

  /// No description provided for @supNeverBought.
  ///
  /// In ja, this message translates to:
  /// **'まだ仕入れていません（商品名の対応のみ）'**
  String get supNeverBought;

  /// No description provided for @supBought.
  ///
  /// In ja, this message translates to:
  /// **'仕入 {times}回 · 合計 {total}個'**
  String supBought(int times, String total);

  /// No description provided for @supLast.
  ///
  /// In ja, this message translates to:
  /// **'前回 {qty}個（{date}）'**
  String supLast(String qty, String date);

  /// No description provided for @supAverage.
  ///
  /// In ja, this message translates to:
  /// **'平均 {qty}個'**
  String supAverage(String qty);

  /// No description provided for @supEvery.
  ///
  /// In ja, this message translates to:
  /// **'約{days}日ごと · 次回目安 {date}'**
  String supEvery(int days, String date);

  /// No description provided for @supDue.
  ///
  /// In ja, this message translates to:
  /// **'目安を過ぎています'**
  String get supDue;

  /// No description provided for @supOnHand.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {n}'**
  String supOnHand(String n);

  /// No description provided for @supQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get supQty;

  /// No description provided for @supChosen.
  ///
  /// In ja, this message translates to:
  /// **'{count}品目 · 合計 {units}個'**
  String supChosen(int count, int units);

  /// No description provided for @supMakeRequest.
  ///
  /// In ja, this message translates to:
  /// **'入荷希望リストを作る'**
  String get supMakeRequest;

  /// No description provided for @supNothingChosen.
  ///
  /// In ja, this message translates to:
  /// **'数量の入った商品を選んでください'**
  String get supNothingChosen;

  /// No description provided for @supRequestTitle.
  ///
  /// In ja, this message translates to:
  /// **'{supplier} 次回注文（{date}）'**
  String supRequestTitle(String supplier, String date);

  /// No description provided for @supRequestMade.
  ///
  /// In ja, this message translates to:
  /// **'入荷希望リスト {number} を作りました（{lines}品目・{units}個）'**
  String supRequestMade(String number, int lines, int units);

  /// No description provided for @supSourcePo.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get supSourcePo;

  /// No description provided for @supSourceDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品・請求'**
  String get supSourceDelivery;

  /// No description provided for @supSourceImport.
  ///
  /// In ja, this message translates to:
  /// **'ファイル取込'**
  String get supSourceImport;

  /// No description provided for @supEventLines.
  ///
  /// In ja, this message translates to:
  /// **'{lines}品目 · {units}個'**
  String supEventLines(int lines, String units);

  /// No description provided for @miPbAiQuota.
  ///
  /// In ja, this message translates to:
  /// **'AIの利用残高（クレジット）が足りないため、AIで項目を読み取れませんでした。下の商品名などの不足はそのためです。管理 → AI設定で別のキーに切り替えるか、Google AI Studio で残高を追加してから、もう一度選んでください。'**
  String get miPbAiQuota;

  /// No description provided for @miPbAiAuth.
  ///
  /// In ja, this message translates to:
  /// **'AIのキーが受け付けられませんでした（無効・権限なし）。管理 → AI設定でキーを確かめてください。'**
  String get miPbAiAuth;

  /// No description provided for @miPbAiNoKey.
  ///
  /// In ja, this message translates to:
  /// **'使えるAIのキーがありません。管理 → AI設定でキーを登録して「使用中」にしてください。'**
  String get miPbAiNoKey;

  /// No description provided for @miPbAiDown.
  ///
  /// In ja, this message translates to:
  /// **'AIにつながりませんでした。少し待ってから、もう一度選んでください。'**
  String get miPbAiDown;

  /// No description provided for @xlExport.
  ///
  /// In ja, this message translates to:
  /// **'Excelに出力'**
  String get xlExport;

  /// No description provided for @xlExportShown.
  ///
  /// In ja, this message translates to:
  /// **'表示中の{n}件'**
  String xlExportShown(int n);

  /// No description provided for @xlExportShownHint.
  ///
  /// In ja, this message translates to:
  /// **'検索・絞り込みの結果だけ'**
  String get xlExportShownHint;

  /// No description provided for @xlExportAll.
  ///
  /// In ja, this message translates to:
  /// **'全件'**
  String get xlExportAll;

  /// No description provided for @xlExportAllHint.
  ///
  /// In ja, this message translates to:
  /// **'検索・絞り込みに関係なくすべて'**
  String get xlExportAllHint;

  /// No description provided for @xlSaved.
  ///
  /// In ja, this message translates to:
  /// **'{n}件をExcelで保存しました'**
  String xlSaved(int n);

  /// No description provided for @featStockFileImport.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get featStockFileImport;

  /// No description provided for @featStockFileImportDesc.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書・納品書を取り込んで在庫と商品を登録し、検品・支払い・送金の記録まで注文ごとに確認'**
  String get featStockFileImportDesc;

  /// No description provided for @sfIntro.
  ///
  /// In ja, this message translates to:
  /// **'JANコードと数量の表から在庫を登録します。Excel・CSVは1行目の「JANコード」「数量」の見出しで読み、PDF（文字のPDF・スキャンした画像のPDF）や写真はAIが読み取ります。AIで読んだ内容は反映前に確かめて直せます。商品そのものの登録は、価格台帳でファイルを読み込んで「商品ライブラリーに登録」してください。'**
  String get sfIntro;

  /// No description provided for @sfWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫'**
  String get sfWarehouse;

  /// No description provided for @sfModeAdd.
  ///
  /// In ja, this message translates to:
  /// **'今の在庫に足す'**
  String get sfModeAdd;

  /// No description provided for @sfModeSet.
  ///
  /// In ja, this message translates to:
  /// **'在庫をこの数にする'**
  String get sfModeSet;

  /// No description provided for @sfModeAddHint.
  ///
  /// In ja, this message translates to:
  /// **'入荷した分などを、今ある数に足します。'**
  String get sfModeAddHint;

  /// No description provided for @sfModeSetHint.
  ///
  /// In ja, this message translates to:
  /// **'棚卸の結果などで、在庫をファイルの数に合わせます。差は修正として記録されます。'**
  String get sfModeSetHint;

  /// No description provided for @sfPick.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選ぶ（Excel・CSV・PDF・画像）'**
  String get sfPick;

  /// No description provided for @sfTemplate.
  ///
  /// In ja, this message translates to:
  /// **'記入用のExcel'**
  String get sfTemplate;

  /// No description provided for @sfRead.
  ///
  /// In ja, this message translates to:
  /// **'{name}: {n}商品・合計{units}個'**
  String sfRead(String name, int n, int units);

  /// No description provided for @sfNoHeader.
  ///
  /// In ja, this message translates to:
  /// **'「JANコード」と「数量」の列が見つかりません。上の行にこの見出しを入れてください（記入用のExcelを使うと確実です）。'**
  String get sfNoHeader;

  /// No description provided for @sfProblems.
  ///
  /// In ja, this message translates to:
  /// **'読めなかった行 {n}件（在庫には入れません）'**
  String sfProblems(int n);

  /// No description provided for @sfPbNoJan.
  ///
  /// In ja, this message translates to:
  /// **'{row}行目: JANコードが読めません（{value}）'**
  String sfPbNoJan(int row, String value);

  /// No description provided for @sfPbBadQty.
  ///
  /// In ja, this message translates to:
  /// **'{row}行目: 数量が読めません（{value}）'**
  String sfPbBadQty(int row, String value);

  /// No description provided for @sfUnknown.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにないJAN {n}件 — 在庫には入れません。先に価格台帳から登録してください'**
  String sfUnknown(int n);

  /// No description provided for @sfOpenPriceBook.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳でファイルを読み込む'**
  String get sfOpenPriceBook;

  /// No description provided for @sfMerged.
  ///
  /// In ja, this message translates to:
  /// **'同じJANの{n}行を合計'**
  String sfMerged(int n);

  /// No description provided for @sfApply.
  ///
  /// In ja, this message translates to:
  /// **'在庫に反映（{n}商品）'**
  String sfApply(int n);

  /// No description provided for @sfApplyShort.
  ///
  /// In ja, this message translates to:
  /// **'反映する'**
  String get sfApplyShort;

  /// No description provided for @sfConfirmQ.
  ///
  /// In ja, this message translates to:
  /// **'{warehouse}の在庫に反映しますか？'**
  String sfConfirmQ(String warehouse);

  /// No description provided for @sfConfirmAdd.
  ///
  /// In ja, this message translates to:
  /// **'{n}商品・合計{units}個を今の在庫に足します。'**
  String sfConfirmAdd(int n, int units);

  /// No description provided for @sfConfirmSet.
  ///
  /// In ja, this message translates to:
  /// **'{n}商品の在庫を、ファイルの数にします。差は修正として記録されます。'**
  String sfConfirmSet(int n);

  /// No description provided for @sfDone.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id}: {n}商品を反映しました（増減 {change}個）'**
  String sfDone(int id, int n, int change);

  /// No description provided for @sfSkipped.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにないJAN {n}件は入れていません'**
  String sfSkipped(int n);

  /// No description provided for @sfHistory.
  ///
  /// In ja, this message translates to:
  /// **'取込履歴'**
  String get sfHistory;

  /// No description provided for @sfBadFile.
  ///
  /// In ja, this message translates to:
  /// **'このファイルは読めません。Excel（.xlsx）かCSVを選んでください。'**
  String get sfBadFile;

  /// No description provided for @sfNoPermission.
  ///
  /// In ja, this message translates to:
  /// **'在庫を反映するには「在庫調整」の権限が必要です。'**
  String get sfNoPermission;

  /// No description provided for @miHistoryTitle.
  ///
  /// In ja, this message translates to:
  /// **'取込履歴（商品・在庫）'**
  String get miHistoryTitle;

  /// No description provided for @miStockFileSummary.
  ///
  /// In ja, this message translates to:
  /// **'在庫ファイル: {n}商品・増減 {change}個'**
  String miStockFileSummary(int n, int change);

  /// No description provided for @shFileStock.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから在庫登録'**
  String get shFileStock;

  /// No description provided for @shFileMaster.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから商品・在庫登録'**
  String get shFileMaster;

  /// No description provided for @shReceipt.
  ///
  /// In ja, this message translates to:
  /// **'入荷・検品'**
  String get shReceipt;

  /// No description provided for @shAdjust.
  ///
  /// In ja, this message translates to:
  /// **'手動修正・棚卸'**
  String get shAdjust;

  /// No description provided for @shShip.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get shShip;

  /// No description provided for @shTransfer.
  ///
  /// In ja, this message translates to:
  /// **'倉庫間移動'**
  String get shTransfer;

  /// No description provided for @shOther.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get shOther;

  /// No description provided for @sgFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル取込'**
  String get sgFile;

  /// No description provided for @sgReceipt.
  ///
  /// In ja, this message translates to:
  /// **'入荷・検品'**
  String get sgReceipt;

  /// No description provided for @sgAdjust.
  ///
  /// In ja, this message translates to:
  /// **'手動修正・棚卸'**
  String get sgAdjust;

  /// No description provided for @sgOther.
  ///
  /// In ja, this message translates to:
  /// **'その他（移動など）'**
  String get sgOther;

  /// No description provided for @shDays.
  ///
  /// In ja, this message translates to:
  /// **'{n}日'**
  String shDays(int n);

  /// No description provided for @shProductTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫の推移'**
  String get shProductTitle;

  /// No description provided for @shStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫数'**
  String get shStock;

  /// No description provided for @shFromFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから追加'**
  String get shFromFile;

  /// No description provided for @shNoChanges.
  ///
  /// In ja, this message translates to:
  /// **'この期間に在庫の動きはありません（今の在庫 {n}）'**
  String shNoChanges(int n);

  /// No description provided for @shSummary.
  ///
  /// In ja, this message translates to:
  /// **'期間のはじめ {start} → 今 {now}'**
  String shSummary(int start, int now);

  /// No description provided for @shAfter.
  ///
  /// In ja, this message translates to:
  /// **'→ {n}'**
  String shAfter(int n);

  /// No description provided for @shAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'全倉庫'**
  String get shAllWarehouses;

  /// No description provided for @shUnits.
  ///
  /// In ja, this message translates to:
  /// **'{n}個'**
  String shUnits(String n);

  /// No description provided for @shLibraryChartTitle.
  ///
  /// In ja, this message translates to:
  /// **'追加された数の累計（方法別）'**
  String get shLibraryChartTitle;

  /// No description provided for @shLibraryEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この期間に追加された在庫はありません'**
  String get shLibraryEmpty;

  /// No description provided for @shFilesTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫を変えたファイル（{n}件）'**
  String shFilesTitle(int n);

  /// No description provided for @shNoFiles.
  ///
  /// In ja, this message translates to:
  /// **'この期間にファイルからの在庫登録はありません'**
  String get shNoFiles;

  /// No description provided for @shFileLine.
  ///
  /// In ja, this message translates to:
  /// **'{products}商品・{units}個'**
  String shFileLine(int products, String units);

  /// No description provided for @plTabStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫の推移'**
  String get plTabStock;

  /// No description provided for @sfLineAdd.
  ///
  /// In ja, this message translates to:
  /// **'現在庫 {before} ＋ {qty} ＝ {after}'**
  String sfLineAdd(int before, int qty, int after);

  /// No description provided for @sfLineSet.
  ///
  /// In ja, this message translates to:
  /// **'現在庫 {before} → {qty}（{diff}）'**
  String sfLineSet(int before, int qty, String diff);

  /// No description provided for @sfFileName.
  ///
  /// In ja, this message translates to:
  /// **'ファイルでの表記: {name}'**
  String sfFileName(String name);

  /// No description provided for @sfSetWarning.
  ///
  /// In ja, this message translates to:
  /// **'この方法では今の在庫は消え、ファイルの数に置き換わります。入荷した分を足すときは「今の在庫に足す」を選んでください。'**
  String get sfSetWarning;

  /// No description provided for @sfConfirmTotals.
  ///
  /// In ja, this message translates to:
  /// **'在庫の合計: {before} → {after}'**
  String sfConfirmTotals(int before, int after);

  /// No description provided for @sfInPriceBook.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳にあるJAN {n}件 — 台帳の商品名で商品ライブラリーに登録すれば、在庫に足せます'**
  String sfInPriceBook(int n);

  /// No description provided for @sfRegisterFromBook.
  ///
  /// In ja, this message translates to:
  /// **'台帳の名前で登録（{n}件）'**
  String sfRegisterFromBook(int n);

  /// No description provided for @sfRegistered.
  ///
  /// In ja, this message translates to:
  /// **'{n}件を商品ライブラリーに登録しました'**
  String sfRegistered(int n);

  /// No description provided for @sfNeedManage.
  ///
  /// In ja, this message translates to:
  /// **'登録には「商品管理」の権限が必要です'**
  String get sfNeedManage;

  /// No description provided for @sfAiReading.
  ///
  /// In ja, this message translates to:
  /// **'AIでファイルを読み取っています（PDFは2分以上かかることがあります）…'**
  String get sfAiReading;

  /// No description provided for @sfAiRead.
  ///
  /// In ja, this message translates to:
  /// **'AIで読み取りました。JANコードと数量を確かめてください（行をタップすると数量を直す・外すことができます）。要確認 {n}行'**
  String sfAiRead(int n);

  /// No description provided for @sfAiNothing.
  ///
  /// In ja, this message translates to:
  /// **'AIでもJANコードと数量を読み取れませんでした。記入用のExcelに書き写してから選んでください。'**
  String get sfAiNothing;

  /// No description provided for @sfDoubtful.
  ///
  /// In ja, this message translates to:
  /// **'AIの読み取りに迷いがあった行です（2回の読み取りが違った、JANの検査数字が合わないなど）'**
  String get sfDoubtful;

  /// No description provided for @sfQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get sfQty;

  /// No description provided for @sfRemoveLine.
  ///
  /// In ja, this message translates to:
  /// **'この行を外す'**
  String get sfRemoveLine;

  /// No description provided for @ivOpen.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果を見る'**
  String get ivOpen;

  /// No description provided for @ivWindow.
  ///
  /// In ja, this message translates to:
  /// **'別ウィンドウで開く'**
  String get ivWindow;

  /// No description provided for @ivTitle.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id}'**
  String ivTitle(int id);

  /// No description provided for @ivOriginal.
  ///
  /// In ja, this message translates to:
  /// **'元のファイル'**
  String get ivOriginal;

  /// No description provided for @ivRead.
  ///
  /// In ja, this message translates to:
  /// **'読み取った内容と結果'**
  String get ivRead;

  /// No description provided for @ivNoOriginal.
  ///
  /// In ja, this message translates to:
  /// **'この取込には元のファイルが残っていません'**
  String get ivNoOriginal;

  /// No description provided for @ivSave.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルを保存'**
  String get ivSave;

  /// No description provided for @ivCannotShow.
  ///
  /// In ja, this message translates to:
  /// **'この形式はここでは表示できません。「元のファイルを保存」で開いてください。'**
  String get ivCannotShow;

  /// No description provided for @ivFateIn.
  ///
  /// In ja, this message translates to:
  /// **'→ {name}: 在庫 {before} → {after}（{change}）'**
  String ivFateIn(String name, String before, String after, String change);

  /// No description provided for @ivFateMerged.
  ///
  /// In ja, this message translates to:
  /// **'→ 同じJANの上の行と合計して反映'**
  String get ivFateMerged;

  /// No description provided for @ivFateNoJan.
  ///
  /// In ja, this message translates to:
  /// **'→ 入れていません: JANコードが読めません'**
  String get ivFateNoJan;

  /// No description provided for @ivFateBadQty.
  ///
  /// In ja, this message translates to:
  /// **'→ 入れていません: 数量が読めません'**
  String get ivFateBadQty;

  /// No description provided for @ivFateNotInLibrary.
  ///
  /// In ja, this message translates to:
  /// **'→ 入れていません: 商品ライブラリーにない商品'**
  String get ivFateNotInLibrary;

  /// No description provided for @ivFateRemoved.
  ///
  /// In ja, this message translates to:
  /// **'→ 入れていません: 反映前に外しました'**
  String get ivFateRemoved;

  /// No description provided for @ivByAi.
  ///
  /// In ja, this message translates to:
  /// **'AIで読み取り'**
  String get ivByAi;

  /// No description provided for @ivBySheet.
  ///
  /// In ja, this message translates to:
  /// **'表（Excel・CSV）から読み取り'**
  String get ivBySheet;

  /// No description provided for @ivByOld.
  ///
  /// In ja, this message translates to:
  /// **'読み取った内容は保存されていない取込です（反映した行だけ表示）'**
  String get ivByOld;

  /// No description provided for @ivRows.
  ///
  /// In ja, this message translates to:
  /// **'{n}行'**
  String ivRows(int n);

  /// No description provided for @ivIn.
  ///
  /// In ja, this message translates to:
  /// **'反映 {n}'**
  String ivIn(int n);

  /// No description provided for @ivOut.
  ///
  /// In ja, this message translates to:
  /// **'入れていない {n}'**
  String ivOut(int n);

  /// No description provided for @ivDoubts.
  ///
  /// In ja, this message translates to:
  /// **'要確認 {n}'**
  String ivDoubts(int n);

  /// No description provided for @ivAsRead.
  ///
  /// In ja, this message translates to:
  /// **'ファイル: JAN {jan} ・「{name}」・ 数量 {qty}'**
  String ivAsRead(String jan, String name, String qty);

  /// No description provided for @ivEdited.
  ///
  /// In ja, this message translates to:
  /// **'数量はファイルの {file} から {applied} に直して反映'**
  String ivEdited(String file, String applied);

  /// No description provided for @sfNotInLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにない商品 {n}件'**
  String sfNotInLibrary(int n);

  /// No description provided for @sfRegisterNew.
  ///
  /// In ja, this message translates to:
  /// **'これらも商品ライブラリーに登録して在庫に入れる（{n}件）'**
  String sfRegisterNew(int n);

  /// No description provided for @sfRegisterNewHint.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳にあるJANは台帳の商品名で、ないものはファイルの商品名で、価格台帳と商品ライブラリーに登録します'**
  String get sfRegisterNewHint;

  /// No description provided for @sfCannotRegister.
  ///
  /// In ja, this message translates to:
  /// **'商品名がないため登録できない行 {n}件（在庫には入れません）'**
  String sfCannotRegister(int n);

  /// No description provided for @sfConfirmRegister.
  ///
  /// In ja, this message translates to:
  /// **'うち{n}件は、新しく商品ライブラリーに登録してから在庫に入れます。'**
  String sfConfirmRegister(int n);

  /// No description provided for @sfTooLong.
  ///
  /// In ja, this message translates to:
  /// **'AIの読み取りが時間内に終わりませんでした（ページや商品が多いPDF）。PDFをページごとに分けて選ぶか、記入用のExcelに書き写して選んでください。'**
  String get sfTooLong;

  /// No description provided for @sfReviewXlsx.
  ///
  /// In ja, this message translates to:
  /// **'確認用Excelをダウンロード'**
  String get sfReviewXlsx;

  /// No description provided for @sfReviewHint.
  ///
  /// In ja, this message translates to:
  /// **'全行を確かめ、直したらそのファイルをもう一度「ファイルを選ぶ」で選べます'**
  String get sfReviewHint;

  /// No description provided for @sfReviewSaved.
  ///
  /// In ja, this message translates to:
  /// **'確認用Excelを保存しました'**
  String get sfReviewSaved;

  /// No description provided for @sfCorrectedRows.
  ///
  /// In ja, this message translates to:
  /// **'確認用Excelで直した行: {n}（読み取りと並べて取込履歴に残ります）'**
  String sfCorrectedRows(int n);

  /// No description provided for @sfGoingIn.
  ///
  /// In ja, this message translates to:
  /// **'在庫に入れる行（{n}商品）'**
  String sfGoingIn(int n);

  /// No description provided for @sfNewProduct.
  ///
  /// In ja, this message translates to:
  /// **'新しく登録'**
  String get sfNewProduct;

  /// No description provided for @sfImplausible.
  ///
  /// In ja, this message translates to:
  /// **'数量が大きすぎます（JANや金額を読んだかもしれません）'**
  String get sfImplausible;

  /// No description provided for @sfLeftOut.
  ///
  /// In ja, this message translates to:
  /// **'入れない行（{n}）'**
  String sfLeftOut(int n);

  /// No description provided for @sfNoNameToRegister.
  ///
  /// In ja, this message translates to:
  /// **'商品名がないため登録できません'**
  String get sfNoNameToRegister;

  /// No description provided for @sfNotRegistering.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにないため入れません'**
  String get sfNotRegistering;

  /// No description provided for @sfNotItems.
  ///
  /// In ja, this message translates to:
  /// **'商品ではない行 {n}（支店名・住所・空行など。無視します）'**
  String sfNotItems(int n);

  /// No description provided for @sfCheckedTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取った内容を確認しました'**
  String get sfCheckedTitle;

  /// No description provided for @sfCheckedHint.
  ///
  /// In ja, this message translates to:
  /// **'上の一覧（または確認用Excel）で、JANコードと数量に間違いがないことを確かめてから反映してください'**
  String get sfCheckedHint;

  /// No description provided for @sfDuplicateQ.
  ///
  /// In ja, this message translates to:
  /// **'同じ内容がすでに反映されています'**
  String get sfDuplicateQ;

  /// No description provided for @sfDuplicateAdd.
  ///
  /// In ja, this message translates to:
  /// **'もう一度足すと、在庫が二重になります。直したファイルを入れ直したいときは、先に前の取込を取込履歴から取り消してください。'**
  String get sfDuplicateAdd;

  /// No description provided for @sfDuplicateSet.
  ///
  /// In ja, this message translates to:
  /// **'同じ数に合わせ直すことになります。間違いでなければそのまま進めてください。'**
  String get sfDuplicateSet;

  /// No description provided for @sfDuplicateLine.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id}（{at}・{file}）: {why}'**
  String sfDuplicateLine(int id, String at, String file, String why);

  /// No description provided for @sfSameFile.
  ///
  /// In ja, this message translates to:
  /// **'同じファイル'**
  String get sfSameFile;

  /// No description provided for @sfSameLines.
  ///
  /// In ja, this message translates to:
  /// **'同じJANと数量'**
  String get sfSameLines;

  /// No description provided for @sfDuplicateGo.
  ///
  /// In ja, this message translates to:
  /// **'それでも反映する'**
  String get sfDuplicateGo;

  /// No description provided for @ivUndo.
  ///
  /// In ja, this message translates to:
  /// **'この取込を取り消す'**
  String get ivUndo;

  /// No description provided for @ivUndoQ.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} を取り消しますか？'**
  String ivUndoQ(int id);

  /// No description provided for @ivUndoBody.
  ///
  /// In ja, this message translates to:
  /// **'この取込で増減した数を、それぞれ元に戻します（修正として記録されます）。その後に出荷などで在庫が減っていて0未満になる商品があるときは、取り消せません。'**
  String get ivUndoBody;

  /// No description provided for @ivUndone.
  ///
  /// In ja, this message translates to:
  /// **'取り消し済み'**
  String get ivUndone;

  /// No description provided for @ivUndoDone.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} を取り消しました'**
  String ivUndoDone(int id);

  /// No description provided for @ivCorrected.
  ///
  /// In ja, this message translates to:
  /// **'確認用Excelで直した: JAN {aiJan} → {jan} ・ 数量 {aiQty} → {qty}'**
  String ivCorrected(String aiJan, String jan, String aiQty, String qty);

  /// No description provided for @miStatusAwaiting.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち'**
  String get miStatusAwaiting;

  /// No description provided for @miFiledOn.
  ///
  /// In ja, this message translates to:
  /// **'書類の日付 {date}'**
  String miFiledOn(String date);

  /// No description provided for @sfConfirmStage.
  ///
  /// In ja, this message translates to:
  /// **'検品待ちとして登録します。検品画面で数を確かめて「検品完了」にした分だけ、在庫に入ります。'**
  String get sfConfirmStage;

  /// No description provided for @sfStaged.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id}: {lines}商品を検品待ちにしました（合計 {qty}個）。検品が済むと在庫に入ります。'**
  String sfStaged(int id, int lines, int qty);

  /// No description provided for @sfGoInspect.
  ///
  /// In ja, this message translates to:
  /// **'検品へ'**
  String get sfGoInspect;

  /// No description provided for @sfAddInspection.
  ///
  /// In ja, this message translates to:
  /// **'足す分は「検品未完了」として登録され、検品担当が「取込の検品」で確かめると在庫に入ります。'**
  String get sfAddInspection;

  /// No description provided for @sfSetNoInspection.
  ///
  /// In ja, this message translates to:
  /// **'「在庫をこの数にする」は数合わせなので、検品を待たずにすぐ反映します。'**
  String get sfSetNoInspection;

  /// No description provided for @sfApplyStage.
  ///
  /// In ja, this message translates to:
  /// **'検品待ちとして登録（{n}商品）'**
  String sfApplyStage(int n);

  /// No description provided for @sfDocDate.
  ///
  /// In ja, this message translates to:
  /// **'書類の日付: {date}（{how}）'**
  String sfDocDate(String date, String how);

  /// No description provided for @sfDocDateChange.
  ///
  /// In ja, this message translates to:
  /// **'日付を変える'**
  String get sfDocDateChange;

  /// No description provided for @sfDateContent.
  ///
  /// In ja, this message translates to:
  /// **'ファイルに書かれた日付'**
  String get sfDateContent;

  /// No description provided for @sfDateUploaded.
  ///
  /// In ja, this message translates to:
  /// **'アップロード日'**
  String get sfDateUploaded;

  /// No description provided for @sfDateManual.
  ///
  /// In ja, this message translates to:
  /// **'手で入力'**
  String get sfDateManual;

  /// No description provided for @calTitle.
  ///
  /// In ja, this message translates to:
  /// **'取込カレンダー'**
  String get calTitle;

  /// No description provided for @calToday.
  ///
  /// In ja, this message translates to:
  /// **'今日'**
  String get calToday;

  /// No description provided for @calPrev.
  ///
  /// In ja, this message translates to:
  /// **'前の月'**
  String get calPrev;

  /// No description provided for @calNext.
  ///
  /// In ja, this message translates to:
  /// **'次の月'**
  String get calNext;

  /// No description provided for @calYear.
  ///
  /// In ja, this message translates to:
  /// **'{y}年'**
  String calYear(int y);

  /// No description provided for @calMonth.
  ///
  /// In ja, this message translates to:
  /// **'{m}月'**
  String calMonth(int m);

  /// No description provided for @calKept.
  ///
  /// In ja, this message translates to:
  /// **'取込は書類の日付から{years}年間保存され、過ぎると自動で削除されます（在庫の増減の記録は残ります）。'**
  String calKept(int years);

  /// No description provided for @calMonthList.
  ///
  /// In ja, this message translates to:
  /// **'この月の取込 {n}件'**
  String calMonthList(int n);

  /// No description provided for @calDayList.
  ///
  /// In ja, this message translates to:
  /// **'{date} の取込 {n}件'**
  String calDayList(String date, int n);

  /// No description provided for @calNone.
  ///
  /// In ja, this message translates to:
  /// **'この日の取込はありません'**
  String get calNone;

  /// No description provided for @calCount.
  ///
  /// In ja, this message translates to:
  /// **'{n}件'**
  String calCount(int n);

  /// No description provided for @calSun.
  ///
  /// In ja, this message translates to:
  /// **'日'**
  String get calSun;

  /// No description provided for @calMon.
  ///
  /// In ja, this message translates to:
  /// **'月'**
  String get calMon;

  /// No description provided for @calTue.
  ///
  /// In ja, this message translates to:
  /// **'火'**
  String get calTue;

  /// No description provided for @calWed.
  ///
  /// In ja, this message translates to:
  /// **'水'**
  String get calWed;

  /// No description provided for @calThu.
  ///
  /// In ja, this message translates to:
  /// **'木'**
  String get calThu;

  /// No description provided for @calFri.
  ///
  /// In ja, this message translates to:
  /// **'金'**
  String get calFri;

  /// No description provided for @calSat.
  ///
  /// In ja, this message translates to:
  /// **'土'**
  String get calSat;

  /// No description provided for @calIn.
  ///
  /// In ja, this message translates to:
  /// **'{lines}商品・{change}個'**
  String calIn(int lines, String change);

  /// No description provided for @calPaid.
  ///
  /// In ja, this message translates to:
  /// **'振込済'**
  String get calPaid;

  /// No description provided for @calUnpaid.
  ///
  /// In ja, this message translates to:
  /// **'未払い'**
  String get calUnpaid;

  /// No description provided for @featStockInspection.
  ///
  /// In ja, this message translates to:
  /// **'取込の検品'**
  String get featStockInspection;

  /// No description provided for @featStockInspectionDesc.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから登録した在庫を数えて確かめ、検品完了にして在庫に入れる'**
  String get featStockInspectionDesc;

  /// No description provided for @siEmpty.
  ///
  /// In ja, this message translates to:
  /// **'検品待ちのファイルはありません'**
  String get siEmpty;

  /// No description provided for @siIntro.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから登録した在庫は、ここで数を確かめて「検品完了」にするまで在庫に入りません。'**
  String get siIntro;

  /// No description provided for @siFile.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} · {name}'**
  String siFile(int id, String name);

  /// No description provided for @siLeft.
  ///
  /// In ja, this message translates to:
  /// **'未検品 {left}/{lines}行・{qty}個'**
  String siLeft(int left, int lines, int qty);

  /// No description provided for @siBy.
  ///
  /// In ja, this message translates to:
  /// **'{name}が{at}に登録'**
  String siBy(String name, String at);

  /// No description provided for @siBadCount.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」の数えた数を入れてください'**
  String siBadCount(String name);

  /// No description provided for @siConfirmQ.
  ///
  /// In ja, this message translates to:
  /// **'検品完了にしますか？'**
  String get siConfirmQ;

  /// No description provided for @siConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'{n}行・{units}個を在庫に入れます。ファイルとの差は {diff}個です。'**
  String siConfirmBody(int n, int units, String diff);

  /// No description provided for @siConfirmGo.
  ///
  /// In ja, this message translates to:
  /// **'検品完了'**
  String get siConfirmGo;

  /// No description provided for @siDone.
  ///
  /// In ja, this message translates to:
  /// **'{n}行を在庫に入れました（未検品 残り{left}行）'**
  String siDone(int n, int left);

  /// No description provided for @siTitle.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} の検品'**
  String siTitle(int id);

  /// No description provided for @siOpenLines.
  ///
  /// In ja, this message translates to:
  /// **'未検品 {open}行（全{total}行）'**
  String siOpenLines(int open, int total);

  /// No description provided for @siAllDone.
  ///
  /// In ja, this message translates to:
  /// **'すべて検品済みです'**
  String get siAllDone;

  /// No description provided for @siScan.
  ///
  /// In ja, this message translates to:
  /// **'JANをスキャン（その行に印が付きます）'**
  String get siScan;

  /// No description provided for @siScanMiss.
  ///
  /// In ja, this message translates to:
  /// **'{jan} はこのファイルの未検品の行にありません'**
  String siScanMiss(String jan);

  /// No description provided for @siAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて選ぶ'**
  String get siAll;

  /// No description provided for @siInspected.
  ///
  /// In ja, this message translates to:
  /// **'検品済み {qty}個（{who}）'**
  String siInspected(int qty, String who);

  /// No description provided for @siFileSaid.
  ///
  /// In ja, this message translates to:
  /// **'ファイル {qty}個'**
  String siFileSaid(int qty);

  /// No description provided for @siNoPermission.
  ///
  /// In ja, this message translates to:
  /// **'検品するには「検品の確定」か「在庫調整」の権限が要ります。'**
  String get siNoPermission;

  /// No description provided for @siCheckIn.
  ///
  /// In ja, this message translates to:
  /// **'選んだ{n}行を検品完了にする'**
  String siCheckIn(int n);

  /// No description provided for @siDiff.
  ///
  /// In ja, this message translates to:
  /// **'差 {d}'**
  String siDiff(String d);

  /// No description provided for @siCounted.
  ///
  /// In ja, this message translates to:
  /// **'数えた数'**
  String get siCounted;

  /// No description provided for @ivKeptUntil.
  ///
  /// In ja, this message translates to:
  /// **'{date}まで保存（{years}年）'**
  String ivKeptUntil(String date, int years);

  /// No description provided for @ivPaid.
  ///
  /// In ja, this message translates to:
  /// **'仕入先へ振り込み済み'**
  String get ivPaid;

  /// No description provided for @ivPaidAt.
  ///
  /// In ja, this message translates to:
  /// **'{at} に振込済みにしました'**
  String ivPaidAt(String at);

  /// No description provided for @ivNote.
  ///
  /// In ja, this message translates to:
  /// **'備考（メモ）'**
  String get ivNote;

  /// No description provided for @ivNoteSave.
  ///
  /// In ja, this message translates to:
  /// **'メモを保存'**
  String get ivNoteSave;

  /// No description provided for @ivSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get ivSaved;

  /// No description provided for @ivAwaiting.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち: この取込の在庫は、検品が済むまで在庫に入っていません。'**
  String get ivAwaiting;

  /// No description provided for @ivAwaitingCount.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち {n}'**
  String ivAwaitingCount(int n);

  /// No description provided for @ivFateAwaiting.
  ///
  /// In ja, this message translates to:
  /// **'→ {name}: 検品待ち（ファイル {qty}個）'**
  String ivFateAwaiting(String name, String qty);

  /// No description provided for @ivOpenTab.
  ///
  /// In ja, this message translates to:
  /// **'Excel形式で別タブに開く'**
  String get ivOpenTab;

  /// No description provided for @ivDownloadXlsx.
  ///
  /// In ja, this message translates to:
  /// **'Excelでダウンロード'**
  String get ivDownloadXlsx;

  /// No description provided for @ivTabBlocked.
  ///
  /// In ja, this message translates to:
  /// **'別タブを開けませんでした。代わりにExcelファイルを保存します。'**
  String get ivTabBlocked;

  /// No description provided for @ivTabHint.
  ///
  /// In ja, this message translates to:
  /// **'この表はそのまま選んでコピーできます。Excelで開くには、アプリの「Excelでダウンロード」を使ってください。'**
  String get ivTabHint;

  /// No description provided for @ivXlsxSaved.
  ///
  /// In ja, this message translates to:
  /// **'Excelファイルを保存しました'**
  String get ivXlsxSaved;

  /// No description provided for @plPending.
  ///
  /// In ja, this message translates to:
  /// **'未検品 +{n}'**
  String plPending(int n);

  /// No description provided for @plPendingSummary.
  ///
  /// In ja, this message translates to:
  /// **'未検品 {items}商品・{units}{unit}（在庫と合わせて {total}{unit}）'**
  String plPendingSummary(int items, int units, int total, String unit);

  /// No description provided for @pdStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get pdStock;

  /// No description provided for @pdStockTotal.
  ///
  /// In ja, this message translates to:
  /// **'すべての倉庫'**
  String get pdStockTotal;

  /// No description provided for @pdStockUnit.
  ///
  /// In ja, this message translates to:
  /// **'数は基本単位（{base}）です。未検品は検品が済むまで在庫に入りません。'**
  String pdStockUnit(String base);

  /// No description provided for @pdUnitEquals.
  ///
  /// In ja, this message translates to:
  /// **'{unit}（ファイルの表記。在庫は基本単位で数え、1{unit} = 1{base}）'**
  String pdUnitEquals(String unit, String base);

  /// No description provided for @slEstimated.
  ///
  /// In ja, this message translates to:
  /// **'このキーではWeb検索が使えないため（無料プランの上限）、AIの知識による推定値です。根拠のページはありません。確かめてから、チェックして反映してください。'**
  String get slEstimated;

  /// No description provided for @slQuota.
  ///
  /// In ja, this message translates to:
  /// **'AIの回数上限です。Web検索を使った調べものは、有料プラン（課金を有効にした）のキーで使えます。AI設定で「調べもの用」のキーを選べます。'**
  String get slQuota;

  /// No description provided for @slUsedKey.
  ///
  /// In ja, this message translates to:
  /// **'調べもの用のキーが上限のため「{label}」で調べました'**
  String slUsedKey(String label);

  /// No description provided for @slSavedEstimate.
  ///
  /// In ja, this message translates to:
  /// **'AIの推定値（Web検索なし）を確認して入力'**
  String get slSavedEstimate;

  /// No description provided for @bwTitle.
  ///
  /// In ja, this message translates to:
  /// **'重さをまとめて調べる'**
  String get bwTitle;

  /// No description provided for @bwIntro.
  ///
  /// In ja, this message translates to:
  /// **'重さが未登録の取扱中の商品を、AIが5件ずつ調べます。反映するまで何も保存されません。Webで見つかり確度の高いものは最初からチェックが入り、推定値や確度の低いものは入りません。'**
  String get bwIntro;

  /// No description provided for @bwCount.
  ///
  /// In ja, this message translates to:
  /// **'重さが未登録: {n}件'**
  String bwCount(int n);

  /// No description provided for @bwStart.
  ///
  /// In ja, this message translates to:
  /// **'{n}件を調べる'**
  String bwStart(int n);

  /// No description provided for @bwStop.
  ///
  /// In ja, this message translates to:
  /// **'止める'**
  String get bwStop;

  /// No description provided for @bwProgress.
  ///
  /// In ja, this message translates to:
  /// **'{done}/{total}件 調べました'**
  String bwProgress(int done, int total);

  /// No description provided for @bwEstimates.
  ///
  /// In ja, this message translates to:
  /// **'Web検索が使えないキーのため（無料プランの上限）、見つからなかった分はAIの知識による推定値です。「推定」と付いた値は、確かめてからチェックしてください。'**
  String get bwEstimates;

  /// No description provided for @bwEstimate.
  ///
  /// In ja, this message translates to:
  /// **'推定'**
  String get bwEstimate;

  /// No description provided for @bwWaiting.
  ///
  /// In ja, this message translates to:
  /// **'まだ調べていません'**
  String get bwWaiting;

  /// No description provided for @bwSave.
  ///
  /// In ja, this message translates to:
  /// **'チェックした{n}件を反映'**
  String bwSave(int n);

  /// No description provided for @bwSaved.
  ///
  /// In ja, this message translates to:
  /// **'{n}件の重さを反映しました'**
  String bwSaved(int n);

  /// No description provided for @uomHon.
  ///
  /// In ja, this message translates to:
  /// **'本'**
  String get uomHon;

  /// No description provided for @qcFileWaiting.
  ///
  /// In ja, this message translates to:
  /// **'ファイル取込の検品待ち {n}件'**
  String qcFileWaiting(int n);

  /// No description provided for @qcFileWaitingHint.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから登録した在庫です。検品が済むまで在庫に入りません。'**
  String get qcFileWaitingHint;

  /// No description provided for @qcFileWaitingAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて見る（{n}件）'**
  String qcFileWaitingAll(int n);

  /// No description provided for @qcFileBadge.
  ///
  /// In ja, this message translates to:
  /// **'ファイル取込'**
  String get qcFileBadge;

  /// No description provided for @lgOrderDate.
  ///
  /// In ja, this message translates to:
  /// **'発注日'**
  String get lgOrderDate;

  /// No description provided for @lgDeliveryDate.
  ///
  /// In ja, this message translates to:
  /// **'入荷日'**
  String get lgDeliveryDate;

  /// No description provided for @lgSerial.
  ///
  /// In ja, this message translates to:
  /// **'番号'**
  String get lgSerial;

  /// No description provided for @lgSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get lgSupplier;

  /// No description provided for @lgUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get lgUnit;

  /// No description provided for @lgListPrice.
  ///
  /// In ja, this message translates to:
  /// **'定価（税抜）'**
  String get lgListPrice;

  /// No description provided for @lgUnitPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価（税抜）'**
  String get lgUnitPrice;

  /// No description provided for @lgUnitPriceTax.
  ///
  /// In ja, this message translates to:
  /// **'単価（税込）'**
  String get lgUnitPriceTax;

  /// No description provided for @lgAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額'**
  String get lgAmount;

  /// No description provided for @lgOrderNumber.
  ///
  /// In ja, this message translates to:
  /// **'注番'**
  String get lgOrderNumber;

  /// No description provided for @ntFieldSerial.
  ///
  /// In ja, this message translates to:
  /// **'番号（行の番号）'**
  String get ntFieldSerial;

  /// No description provided for @ntFieldSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先（行ごと）'**
  String get ntFieldSupplier;

  /// No description provided for @ntFieldUnitPriceTax.
  ///
  /// In ja, this message translates to:
  /// **'単価（税込）'**
  String get ntFieldUnitPriceTax;

  /// No description provided for @ntFieldDeliveryDate.
  ///
  /// In ja, this message translates to:
  /// **'入荷日・納品日'**
  String get ntFieldDeliveryDate;

  /// No description provided for @ntFieldOrderNumber.
  ///
  /// In ja, this message translates to:
  /// **'注番・注文番号'**
  String get ntFieldOrderNumber;

  /// No description provided for @plStockHistoryAction.
  ///
  /// In ja, this message translates to:
  /// **'在庫の推移を見る'**
  String get plStockHistoryAction;

  /// No description provided for @plStockHistoryPick.
  ///
  /// In ja, this message translates to:
  /// **'商品を選んで在庫の推移を見る（商品名・JAN・品番）'**
  String get plStockHistoryPick;

  /// No description provided for @plStockHistoryOf.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」の在庫の推移'**
  String plStockHistoryOf(String name);

  /// No description provided for @plStockHistoryAll.
  ///
  /// In ja, this message translates to:
  /// **'全体に戻る'**
  String get plStockHistoryAll;

  /// No description provided for @plStockHistoryPending.
  ///
  /// In ja, this message translates to:
  /// **'このほかに未検品が {n}個あります。検品が済むと在庫に入り、この推移に表れます。'**
  String plStockHistoryPending(int n);

  /// No description provided for @rcTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果の確認'**
  String get rcTitle;

  /// No description provided for @rcIntro.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルと見比べて、違うところを直してください。黄色はAIが迷った欄、または「数量×単価」が金額と合わない行です。行を外す・行を足すこともできます。すべて正しければ「内容は正しい・次へ」を押してください。'**
  String get rcIntro;

  /// No description provided for @rcOriginal.
  ///
  /// In ja, this message translates to:
  /// **'元のファイル'**
  String get rcOriginal;

  /// No description provided for @rcRead.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果'**
  String get rcRead;

  /// No description provided for @rcRow.
  ///
  /// In ja, this message translates to:
  /// **'行'**
  String get rcRow;

  /// No description provided for @rcRemove.
  ///
  /// In ja, this message translates to:
  /// **'チェックを外すと、この行は取り込みません'**
  String get rcRemove;

  /// No description provided for @rcRestore.
  ///
  /// In ja, this message translates to:
  /// **'チェックを入れると、この行を取り込みます'**
  String get rcRestore;

  /// No description provided for @rcAdd.
  ///
  /// In ja, this message translates to:
  /// **'行を追加'**
  String get rcAdd;

  /// No description provided for @rcAllColumns.
  ///
  /// In ja, this message translates to:
  /// **'すべての列を表示'**
  String get rcAllColumns;

  /// No description provided for @rcTotals.
  ///
  /// In ja, this message translates to:
  /// **'{rows}行・数量合計 {qty}・金額合計 {amount}'**
  String rcTotals(int rows, String qty, String amount);

  /// No description provided for @rcMismatch.
  ///
  /// In ja, this message translates to:
  /// **'数量×単価が金額と合わない行 {n}'**
  String rcMismatch(int n);

  /// No description provided for @rcOk.
  ///
  /// In ja, this message translates to:
  /// **'内容は正しい・次へ'**
  String get rcOk;

  /// No description provided for @rcNoFile.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルは表示できません'**
  String get rcNoFile;

  /// No description provided for @rcCheckedMark.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルと照合済み'**
  String get rcCheckedMark;

  /// No description provided for @sfTableNeeded.
  ///
  /// In ja, this message translates to:
  /// **'AIの読み取り結果を、元のファイルと表で見比べて確かめてください。確かめるまで在庫の計算には進みません。'**
  String get sfTableNeeded;

  /// No description provided for @sfOpenTable.
  ///
  /// In ja, this message translates to:
  /// **'表で確かめる・直す'**
  String get sfOpenTable;

  /// No description provided for @sfTableChecked.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルと照合済み（直した行 {n}・外した行 {removed}）'**
  String sfTableChecked(int n, int removed);

  /// No description provided for @sfViewOriginal.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルを見る'**
  String get sfViewOriginal;

  /// No description provided for @rcKeyDoubt.
  ///
  /// In ja, this message translates to:
  /// **'黄色：AIが迷った欄・数量×単価が金額と合わない'**
  String get rcKeyDoubt;

  /// No description provided for @rcKeyChanged.
  ///
  /// In ja, this message translates to:
  /// **'青：直した欄'**
  String get rcKeyChanged;

  /// No description provided for @miPbAiLimit.
  ///
  /// In ja, this message translates to:
  /// **'今日のAIの利用上限に達しました。「AI設定」で上限を変えるか、明日もう一度読み取ってください。'**
  String get miPbAiLimit;

  /// No description provided for @ahKindLimit.
  ///
  /// In ja, this message translates to:
  /// **'今日の上限'**
  String get ahKindLimit;

  /// No description provided for @aiLimitsTitle.
  ///
  /// In ja, this message translates to:
  /// **'モデルと今日の利用'**
  String get aiLimitsTitle;

  /// No description provided for @aiLimitsIntro.
  ///
  /// In ja, this message translates to:
  /// **'PDF・スキャン・写真は精度の高いモデルで、Excel・CSVの見出しなどは安いモデルで読みます。このシステム側に1日の上限はありません。使いすぎの防止は、Google（Gemini API）の請求・予算設定で行ってください。'**
  String get aiLimitsIntro;

  /// No description provided for @aiDocumentModel.
  ///
  /// In ja, this message translates to:
  /// **'PDF・画像の読み取り'**
  String get aiDocumentModel;

  /// No description provided for @aiDocumentModelHint.
  ///
  /// In ja, this message translates to:
  /// **'JANが備考欄や商品名の下にある書類も読めるよう、精度の高いモデルをおすすめします（1枚 数円程度）。'**
  String get aiDocumentModelHint;

  /// No description provided for @aiLightModel.
  ///
  /// In ja, this message translates to:
  /// **'Excel・CSVの見出し、そのほか'**
  String get aiLightModel;

  /// No description provided for @aiLightModelHint.
  ///
  /// In ja, this message translates to:
  /// **'見出しの意味、商品名と品番の分け方、重さ検索など。安いモデルで十分です。'**
  String get aiLightModelHint;

  /// No description provided for @aiDailyLimit.
  ///
  /// In ja, this message translates to:
  /// **'AIを使える回数（1日）'**
  String get aiDailyLimit;

  /// No description provided for @aiDocumentLimit.
  ///
  /// In ja, this message translates to:
  /// **'PDF・画像を読める数（1日）'**
  String get aiDocumentLimit;

  /// No description provided for @aiUsedToday.
  ///
  /// In ja, this message translates to:
  /// **'今日 {n}回'**
  String aiUsedToday(int n);

  /// No description provided for @aiNoLimit.
  ///
  /// In ja, this message translates to:
  /// **'空欄で上限なし'**
  String get aiNoLimit;

  /// No description provided for @aiLimitsHint.
  ///
  /// In ja, this message translates to:
  /// **'PDF・画像1枚の読み取りは、読み取りと見直しで2回と数えます。商品名のWeb検索やカテゴリー分類も1回ずつ数えます。'**
  String get aiLimitsHint;

  /// No description provided for @aiModelStrong.
  ///
  /// In ja, this message translates to:
  /// **'{m}（高精度）'**
  String aiModelStrong(String m);

  /// No description provided for @aiModelMiddle.
  ///
  /// In ja, this message translates to:
  /// **'{m}（標準）'**
  String aiModelMiddle(String m);

  /// No description provided for @aiModelLight.
  ///
  /// In ja, this message translates to:
  /// **'{m}（最安）'**
  String aiModelLight(String m);

  /// No description provided for @rcReadOnlyTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果（表）'**
  String get rcReadOnlyTitle;

  /// No description provided for @rcReadOnlyIntro.
  ///
  /// In ja, this message translates to:
  /// **'取り込んだときに確かめた内容です。青は人が直した欄、取り消し線は外した行です。商品名がある場合はメーカーの後ろに（）で表示します。'**
  String get rcReadOnlyIntro;

  /// No description provided for @ivTable.
  ///
  /// In ja, this message translates to:
  /// **'表で見る'**
  String get ivTable;

  /// No description provided for @sfColProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get sfColProduct;

  /// No description provided for @sfColBefore.
  ///
  /// In ja, this message translates to:
  /// **'現在庫'**
  String get sfColBefore;

  /// No description provided for @sfColChange.
  ///
  /// In ja, this message translates to:
  /// **'増減'**
  String get sfColChange;

  /// No description provided for @sfColAfter.
  ///
  /// In ja, this message translates to:
  /// **'反映後'**
  String get sfColAfter;

  /// No description provided for @sfColNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get sfColNote;

  /// No description provided for @rcCatalog.
  ///
  /// In ja, this message translates to:
  /// **'カタログ照合'**
  String get rcCatalog;

  /// No description provided for @rcCatalogPage.
  ///
  /// In ja, this message translates to:
  /// **'p.{page}'**
  String rcCatalogPage(String page);

  /// No description provided for @rcCatalogMissing.
  ///
  /// In ja, this message translates to:
  /// **'カタログに無し'**
  String get rcCatalogMissing;

  /// No description provided for @rcCatalogMissingHint.
  ///
  /// In ja, this message translates to:
  /// **'{maker}のカタログに載っていないJANです。読み違い・桁違いの可能性があります。元のファイルと見比べてください。'**
  String rcCatalogMissingHint(String maker);

  /// No description provided for @rcCatalogNone.
  ///
  /// In ja, this message translates to:
  /// **'このメーカーのカタログは未登録のため照合していません'**
  String get rcCatalogNone;

  /// No description provided for @rcCatalogFoundHint.
  ///
  /// In ja, this message translates to:
  /// **'{catalog} {page}\n{line}\nクリックでカタログのページを開きます'**
  String rcCatalogFoundHint(String catalog, String page, String line);

  /// No description provided for @rcCatalogMissingCount.
  ///
  /// In ja, this message translates to:
  /// **'カタログに無いJAN {n}'**
  String rcCatalogMissingCount(int n);

  /// No description provided for @rcCatalogCopied.
  ///
  /// In ja, this message translates to:
  /// **'カタログのURLをコピーしました'**
  String get rcCatalogCopied;

  /// No description provided for @jcTitle.
  ///
  /// In ja, this message translates to:
  /// **'JANカタログ'**
  String get jcTitle;

  /// No description provided for @jcIntro.
  ///
  /// In ja, this message translates to:
  /// **'メーカーのWebカタログ（mediapressのiCata、神戸エコールなどのmeclibカタログライブラリ）からJAN・品番・重量を読み込み、AIの読み取り結果を確認する表でJANを照合します。商品ライブラリや仕入価格表は変わりません。毎月2日に自動で読み直します。'**
  String get jcIntro;

  /// No description provided for @jcUrl.
  ///
  /// In ja, this message translates to:
  /// **'カタログのURL'**
  String get jcUrl;

  /// No description provided for @jcUrlHint.
  ///
  /// In ja, this message translates to:
  /// **'iCataの表示URL、またはmeclibの本のURL（例：https://ecole-rg.meclib.jp/zebra2026/book/）'**
  String get jcUrlHint;

  /// No description provided for @jcAdd.
  ///
  /// In ja, this message translates to:
  /// **'読み込む'**
  String get jcAdd;

  /// No description provided for @jcSyncing.
  ///
  /// In ja, this message translates to:
  /// **'カタログを読み込んでいます（1〜2分かかります）…'**
  String get jcSyncing;

  /// No description provided for @jcResync.
  ///
  /// In ja, this message translates to:
  /// **'読み直す'**
  String get jcResync;

  /// No description provided for @jcDelete.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get jcDelete;

  /// No description provided for @jcDeleteConfirm.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」と、読み込んだJANを削除しますか？'**
  String jcDeleteConfirm(String name);

  /// No description provided for @jcCount.
  ///
  /// In ja, this message translates to:
  /// **'JAN {n}件・{pages}ページ'**
  String jcCount(int n, int pages);

  /// No description provided for @jcSynced.
  ///
  /// In ja, this message translates to:
  /// **'読み込み日時 {date}'**
  String jcSynced(String date);

  /// No description provided for @jcError.
  ///
  /// In ja, this message translates to:
  /// **'前回の読み込みに失敗しました：{error}'**
  String jcError(String error);

  /// No description provided for @jcEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだカタログが登録されていません'**
  String get jcEmpty;

  /// No description provided for @jcBadUrl.
  ///
  /// In ja, this message translates to:
  /// **'mediapress（iCata）またはmeclibのカタログURLではありません'**
  String get jcBadUrl;

  /// No description provided for @jcUnreachable.
  ///
  /// In ja, this message translates to:
  /// **'カタログのサイトに接続できませんでした'**
  String get jcUnreachable;

  /// No description provided for @jcNoJan.
  ///
  /// In ja, this message translates to:
  /// **'このカタログにはJANが見つかりませんでした'**
  String get jcNoJan;

  /// No description provided for @jcDone.
  ///
  /// In ja, this message translates to:
  /// **'JAN {n}件を読み込みました'**
  String jcDone(int n);

  /// No description provided for @jcOpen.
  ///
  /// In ja, this message translates to:
  /// **'カタログを開く'**
  String get jcOpen;

  /// No description provided for @jcPdfTitle.
  ///
  /// In ja, this message translates to:
  /// **'PDFのカタログ'**
  String get jcPdfTitle;

  /// No description provided for @jcPdfIntro.
  ///
  /// In ja, this message translates to:
  /// **'メーカーのサイトや卸のカタログライブラリからダウンロードしたPDFを読み込み、JAN・品番・重量を取り出します。文字が画像になっているPDF（スキャン）は読めません。'**
  String get jcPdfIntro;

  /// No description provided for @jcPdfName.
  ///
  /// In ja, this message translates to:
  /// **'カタログ名（空欄ならファイル名）'**
  String get jcPdfName;

  /// No description provided for @jcPdfMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー（任意）'**
  String get jcPdfMaker;

  /// No description provided for @jcPdfUrl.
  ///
  /// In ja, this message translates to:
  /// **'PDFのURL（任意・ページを開くリンクに使います）'**
  String get jcPdfUrl;

  /// No description provided for @jcPdfPick.
  ///
  /// In ja, this message translates to:
  /// **'PDFを選んで読み込む'**
  String get jcPdfPick;

  /// No description provided for @jcPdfProgress.
  ///
  /// In ja, this message translates to:
  /// **'{page}/{pages}ページ・JAN {entries}件・重量 {weights}件'**
  String jcPdfProgress(int page, int pages, int entries, int weights);

  /// No description provided for @jcPdfNeedsBrowser.
  ///
  /// In ja, this message translates to:
  /// **'PDFカタログの読み込みは、PCのブラウザから行ってください。'**
  String get jcPdfNeedsBrowser;

  /// No description provided for @jcPdfBadge.
  ///
  /// In ja, this message translates to:
  /// **'PDF'**
  String get jcPdfBadge;

  /// No description provided for @jcPdfUnreadable.
  ///
  /// In ja, this message translates to:
  /// **'このPDFを読めませんでした（壊れているか、パスワード付きの可能性があります）'**
  String get jcPdfUnreadable;

  /// No description provided for @jcDoneWeights.
  ///
  /// In ja, this message translates to:
  /// **'JAN {n}件（うち重量 {w}件）を読み込みました'**
  String jcDoneWeights(int n, int w);

  /// No description provided for @rcWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量（1単位）'**
  String get rcWeight;

  /// No description provided for @rcWeightCatalog.
  ///
  /// In ja, this message translates to:
  /// **'カタログ'**
  String get rcWeightCatalog;

  /// No description provided for @rcWeightAi.
  ///
  /// In ja, this message translates to:
  /// **'AI'**
  String get rcWeightAi;

  /// No description provided for @rcWeightProduct.
  ///
  /// In ja, this message translates to:
  /// **'登録済み'**
  String get rcWeightProduct;

  /// No description provided for @rcWeightEstimate.
  ///
  /// In ja, this message translates to:
  /// **'推定'**
  String get rcWeightEstimate;

  /// No description provided for @rcWeightLooking.
  ///
  /// In ja, this message translates to:
  /// **'調べています…'**
  String get rcWeightLooking;

  /// No description provided for @rcWeightNone.
  ///
  /// In ja, this message translates to:
  /// **'見つかりませんでした'**
  String get rcWeightNone;

  /// No description provided for @rcWeightCatalogHint.
  ///
  /// In ja, this message translates to:
  /// **'カタログの記載：{text}\n{basis}'**
  String rcWeightCatalogHint(String text, String basis);

  /// No description provided for @rcWeightAiHint.
  ///
  /// In ja, this message translates to:
  /// **'AIがWebで探した値です（カタログに重量がないため）\n{source}'**
  String rcWeightAiHint(String source);

  /// No description provided for @rcWeightProductHint.
  ///
  /// In ja, this message translates to:
  /// **'商品に登録済みの重量（人が入力・計測）'**
  String get rcWeightProductHint;

  /// No description provided for @rcWeightBasisProduct.
  ///
  /// In ja, this message translates to:
  /// **'本体'**
  String get rcWeightBasisProduct;

  /// No description provided for @rcWeightBasisPackage.
  ///
  /// In ja, this message translates to:
  /// **'梱包込み'**
  String get rcWeightBasisPackage;

  /// No description provided for @rcWeightBasisPack.
  ///
  /// In ja, this message translates to:
  /// **'1パックあたり'**
  String get rcWeightBasisPack;

  /// No description provided for @rcWeightAsk.
  ///
  /// In ja, this message translates to:
  /// **'カタログにない重量をAIで探す'**
  String get rcWeightAsk;

  /// No description provided for @rcWeightLimit.
  ///
  /// In ja, this message translates to:
  /// **'AIの1日の上限に達したため、重量の検索を止めました'**
  String get rcWeightLimit;

  /// No description provided for @productWeightSourceCatalog.
  ///
  /// In ja, this message translates to:
  /// **'カタログ'**
  String get productWeightSourceCatalog;

  /// No description provided for @swBreakdown.
  ///
  /// In ja, this message translates to:
  /// **'内訳（数量 × 1単位の重さ）'**
  String get swBreakdown;

  /// No description provided for @swLineCalc.
  ///
  /// In ja, this message translates to:
  /// **'{qty} × {unit} = {total}'**
  String swLineCalc(int qty, String unit, String total);

  /// No description provided for @jcSyncingPages.
  ///
  /// In ja, this message translates to:
  /// **'カタログを読み込んでいます… {page}/{pages}ページ'**
  String jcSyncingPages(int page, int pages);

  /// No description provided for @jcNoPdf.
  ///
  /// In ja, this message translates to:
  /// **'このカタログはページのPDFを出していないため読み込めません'**
  String get jcNoPdf;

  /// No description provided for @jcTabCatalogs.
  ///
  /// In ja, this message translates to:
  /// **'カタログ'**
  String get jcTabCatalogs;

  /// No description provided for @jcTabReference.
  ///
  /// In ja, this message translates to:
  /// **'参照資料'**
  String get jcTabReference;

  /// No description provided for @refIntro.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだカタログと、登録したサイト・PDFを、年度（4月〜3月）ごとに残します。読み込むたびに中身の写しを保存し（変わっていなければ保存しません）、あとから見返せます。表はブラウザの「印刷」→「PDFに保存」でPDFにできます。'**
  String get refIntro;

  /// No description provided for @refUrl.
  ///
  /// In ja, this message translates to:
  /// **'参照するサイト・PDFのURL'**
  String get refUrl;

  /// No description provided for @refTitleField.
  ///
  /// In ja, this message translates to:
  /// **'名前（空欄ならページの題名）'**
  String get refTitleField;

  /// No description provided for @refNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get refNote;

  /// No description provided for @refAdd.
  ///
  /// In ja, this message translates to:
  /// **'追加して保存'**
  String get refAdd;

  /// No description provided for @refSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get refSaved;

  /// No description provided for @refSavedAgain.
  ///
  /// In ja, this message translates to:
  /// **'今の内容を確認しました（変わっていれば新しく保存しました）'**
  String get refSavedAgain;

  /// No description provided for @refDeleteConfirm.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」と、保存した写しをすべて削除しますか？'**
  String refDeleteConfirm(String name);

  /// No description provided for @refYear.
  ///
  /// In ja, this message translates to:
  /// **'{year}年度'**
  String refYear(int year);

  /// No description provided for @refEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この年度に保存した資料はありません'**
  String get refEmpty;

  /// No description provided for @refKindCatalog.
  ///
  /// In ja, this message translates to:
  /// **'カタログ'**
  String get refKindCatalog;

  /// No description provided for @refKindSite.
  ///
  /// In ja, this message translates to:
  /// **'サイト'**
  String get refKindSite;

  /// No description provided for @refCounts.
  ///
  /// In ja, this message translates to:
  /// **'JAN {n}件（重量 {w}件）'**
  String refCounts(String n, String w);

  /// No description provided for @refTable.
  ///
  /// In ja, this message translates to:
  /// **'表で見る'**
  String get refTable;

  /// No description provided for @refExcel.
  ///
  /// In ja, this message translates to:
  /// **'Excel'**
  String get refExcel;

  /// No description provided for @refPdf.
  ///
  /// In ja, this message translates to:
  /// **'PDF'**
  String get refPdf;

  /// No description provided for @refPage.
  ///
  /// In ja, this message translates to:
  /// **'保存したページ'**
  String get refPage;

  /// No description provided for @refText.
  ///
  /// In ja, this message translates to:
  /// **'本文'**
  String get refText;

  /// No description provided for @refFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get refFile;

  /// No description provided for @refNoCopy.
  ///
  /// In ja, this message translates to:
  /// **'まだ写しがありません'**
  String get refNoCopy;

  /// No description provided for @refChecked.
  ///
  /// In ja, this message translates to:
  /// **'最終確認 {date}'**
  String refChecked(String date);

  /// No description provided for @refOpenNow.
  ///
  /// In ja, this message translates to:
  /// **'今のページを開く'**
  String get refOpenNow;

  /// No description provided for @refSaveAgain.
  ///
  /// In ja, this message translates to:
  /// **'今の内容を保存'**
  String get refSaveAgain;

  /// No description provided for @refOpenInBrowser.
  ///
  /// In ja, this message translates to:
  /// **'PCのブラウザで開いてください'**
  String get refOpenInBrowser;

  /// No description provided for @refBadUrl.
  ///
  /// In ja, this message translates to:
  /// **'保存できないURLです（http/httpsの公開されたページのみ）'**
  String get refBadUrl;

  /// No description provided for @refTooLarge.
  ///
  /// In ja, this message translates to:
  /// **'大きすぎるため保存できません（25MBまで）'**
  String get refTooLarge;

  /// No description provided for @refUnreachable.
  ///
  /// In ja, this message translates to:
  /// **'そのページを開けませんでした'**
  String get refUnreachable;

  /// No description provided for @refUnreadable.
  ///
  /// In ja, this message translates to:
  /// **'保存した写しを読めませんでした'**
  String get refUnreadable;

  /// No description provided for @refTabHint.
  ///
  /// In ja, this message translates to:
  /// **'この表は、ブラウザの「印刷」→「PDFに保存」でPDFにできます。'**
  String get refTabHint;

  /// No description provided for @refColTitle.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get refColTitle;

  /// No description provided for @refColMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get refColMaker;

  /// No description provided for @refColEdition.
  ///
  /// In ja, this message translates to:
  /// **'発行'**
  String get refColEdition;

  /// No description provided for @refColUrl.
  ///
  /// In ja, this message translates to:
  /// **'URL'**
  String get refColUrl;

  /// No description provided for @refColTaken.
  ///
  /// In ja, this message translates to:
  /// **'保存日時'**
  String get refColTaken;

  /// No description provided for @refColYear.
  ///
  /// In ja, this message translates to:
  /// **'年度'**
  String get refColYear;

  /// No description provided for @pcJan.
  ///
  /// In ja, this message translates to:
  /// **'JANコード'**
  String get pcJan;

  /// No description provided for @pcCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get pcCode;

  /// No description provided for @pcSpec.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量'**
  String get pcSpec;

  /// No description provided for @pcStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get pcStock;

  /// No description provided for @pcFacts.
  ///
  /// In ja, this message translates to:
  /// **'単位など'**
  String get pcFacts;

  /// No description provided for @pcPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get pcPrice;

  /// No description provided for @pcReset.
  ///
  /// In ja, this message translates to:
  /// **'列の幅を元に戻す'**
  String get pcReset;

  /// No description provided for @sfJudgingHeadings.
  ///
  /// In ja, this message translates to:
  /// **'知らない列見出しの意味をAIで判断しています…'**
  String get sfJudgingHeadings;

  /// No description provided for @sfHeadingsTitle.
  ///
  /// In ja, this message translates to:
  /// **'列見出しの判断'**
  String get sfHeadingsTitle;

  /// No description provided for @sfHeadingMeaning.
  ///
  /// In ja, this message translates to:
  /// **'「{header}」→ {field}（{source}）'**
  String sfHeadingMeaning(String header, String field, String source);

  /// No description provided for @sfHeadingUnused.
  ///
  /// In ja, this message translates to:
  /// **'在庫の読み込みでは使いません'**
  String get sfHeadingUnused;

  /// No description provided for @sfHeadingsHint.
  ///
  /// In ja, this message translates to:
  /// **'アプリが知らない見出しは、この取引先で学習した見出しと共通の見出しで調べ、それでも分からないものはAIが見出しと値から判断しました。違っていたら「読み取り結果の確認」で直してください。'**
  String get sfHeadingsHint;

  /// No description provided for @pcName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get pcName;

  /// No description provided for @plNameMissing.
  ///
  /// In ja, this message translates to:
  /// **'未登録'**
  String get plNameMissing;

  /// No description provided for @plNameMissingHint.
  ///
  /// In ja, this message translates to:
  /// **'取り込んだファイルに商品名がなく、品番だけで登録されています。「商品名をAIで調べる」で、メーカーや通販サイトでの商品名をWebから探せます。'**
  String get plNameMissingHint;

  /// No description provided for @plNameByAi.
  ///
  /// In ja, this message translates to:
  /// **'AIがWebで調べた商品名'**
  String get plNameByAi;

  /// No description provided for @plFindNames.
  ///
  /// In ja, this message translates to:
  /// **'商品名をAIで調べる'**
  String get plFindNames;

  /// No description provided for @plFindNamesNone.
  ///
  /// In ja, this message translates to:
  /// **'商品名が未登録の商品はありません'**
  String get plFindNamesNone;

  /// No description provided for @plFindNamesQ.
  ///
  /// In ja, this message translates to:
  /// **'商品名をWebで調べますか？'**
  String get plFindNamesQ;

  /// No description provided for @plFindNamesBody.
  ///
  /// In ja, this message translates to:
  /// **'商品名が品番だけの{count}件について、JANコードと品番から、メーカーのサイト・カタログ・通販サイトでの商品名をAIが調べます。見つかった名前は商品ライブラリーと価格台帳に入ります（人が入れた名前は変えません）。'**
  String plFindNamesBody(int count);

  /// No description provided for @plFindNamesRun.
  ///
  /// In ja, this message translates to:
  /// **'調べる'**
  String get plFindNamesRun;

  /// No description provided for @plFindNamesProgress.
  ///
  /// In ja, this message translates to:
  /// **'{done} / {total}件を調べました'**
  String plFindNamesProgress(int done, int total);

  /// No description provided for @plFindNamesDone.
  ///
  /// In ja, this message translates to:
  /// **'{total}件中{found}件に商品名を入れました'**
  String plFindNamesDone(int found, int total);

  /// No description provided for @plFindNamesStopped.
  ///
  /// In ja, this message translates to:
  /// **'途中で止まりました（AIの上限・APIキー・Web検索が使えないなど）。AI設定を確認してください。'**
  String get plFindNamesStopped;

  /// No description provided for @plSelectDelete.
  ///
  /// In ja, this message translates to:
  /// **'選択して削除'**
  String get plSelectDelete;

  /// No description provided for @lcExcludeHint.
  ///
  /// In ja, this message translates to:
  /// **'チェックを外した商品は除外されます'**
  String get lcExcludeHint;

  /// No description provided for @sfNamesFinding.
  ///
  /// In ja, this message translates to:
  /// **'新しく登録した{count}件の商品名をWebで調べています…'**
  String sfNamesFinding(int count);

  /// No description provided for @sfNamesFound.
  ///
  /// In ja, this message translates to:
  /// **'新しく登録した{total}件のうち{found}件に、Webで見つけた商品名を入れました'**
  String sfNamesFound(int found, int total);

  /// No description provided for @sfNamesAfterCheck.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果を確かめると、商品名とカタログの掲載ページを調べます（分からない商品名は空欄のまま登録できます）'**
  String get sfNamesAfterCheck;

  /// No description provided for @sfNamesLooking.
  ///
  /// In ja, this message translates to:
  /// **'商品名をカタログ・Webで調べています… {done} / {total}件'**
  String sfNamesLooking(int done, int total);

  /// No description provided for @sfInCatalog.
  ///
  /// In ja, this message translates to:
  /// **'{catalog} p.{page}'**
  String sfInCatalog(String catalog, String page);

  /// No description provided for @sfOnWeb.
  ///
  /// In ja, this message translates to:
  /// **'Webで確認'**
  String get sfOnWeb;

  /// No description provided for @calImportedAt.
  ///
  /// In ja, this message translates to:
  /// **'取込 {at}'**
  String calImportedAt(String at);

  /// No description provided for @calDocumentDate.
  ///
  /// In ja, this message translates to:
  /// **'書類の日付 {date}'**
  String calDocumentDate(String date);

  /// No description provided for @rcResult.
  ///
  /// In ja, this message translates to:
  /// **'反映'**
  String get rcResult;

  /// No description provided for @ivDetails.
  ///
  /// In ja, this message translates to:
  /// **'取込の詳細（メモ・取り消し）'**
  String get ivDetails;

  /// No description provided for @pnmIntro.
  ///
  /// In ja, this message translates to:
  /// **'商品名は、お店やメーカーのサイトで表示されている一般的な名前です。表示名は日本語の商品名から「表示名の組み立て」の様式で作られます。空欄にすると「未登録」に戻ります。'**
  String get pnmIntro;

  /// No description provided for @pnmSearch.
  ///
  /// In ja, this message translates to:
  /// **'Webで探す'**
  String get pnmSearch;

  /// No description provided for @pnmFound.
  ///
  /// In ja, this message translates to:
  /// **'Webで見つけた名前を入れました。確かめてから保存してください'**
  String get pnmFound;

  /// No description provided for @pnmNotFound.
  ///
  /// In ja, this message translates to:
  /// **'Webでは見つかりませんでした'**
  String get pnmNotFound;

  /// No description provided for @pdMarketName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get pdMarketName;

  /// No description provided for @pdDisplayNameHint.
  ///
  /// In ja, this message translates to:
  /// **'表示名（商品名から「表示名の組み立て」の様式で作られます）'**
  String get pdDisplayNameHint;

  /// No description provided for @pdPhotoFind.
  ///
  /// In ja, this message translates to:
  /// **'ネットから写真を探す'**
  String get pdPhotoFind;

  /// No description provided for @pdPhotoFindAnother.
  ///
  /// In ja, this message translates to:
  /// **'ネットで写真を追加'**
  String get pdPhotoFindAnother;

  /// No description provided for @pdPhotoSearching.
  ///
  /// In ja, this message translates to:
  /// **'ネットで写真を探しています…'**
  String get pdPhotoSearching;

  /// No description provided for @pdPhotoAdded.
  ///
  /// In ja, this message translates to:
  /// **'ネットの写真を追加しました。実物と違う場合は「写真」から差し替えてください'**
  String get pdPhotoAdded;

  /// No description provided for @pdPhotoNone.
  ///
  /// In ja, this message translates to:
  /// **'写真が見つかりませんでした（{reason}）。「写真」から手で追加できます'**
  String pdPhotoNone(String reason);

  /// No description provided for @pdReservedHint.
  ///
  /// In ja, this message translates to:
  /// **'引当: 出荷の予定やピッキング中の分として取り置かれた数です。出荷可能 = 在庫 − 引当'**
  String get pdReservedHint;

  /// No description provided for @plPhotosAdded.
  ///
  /// In ja, this message translates to:
  /// **'ネットから写真を{count}件追加しました（実物と違えば各商品の「写真」で差し替えてください）'**
  String plPhotosAdded(int count);

  /// No description provided for @pmkStar.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りにする'**
  String get pmkStar;

  /// No description provided for @pmkUnstar.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りを外す'**
  String get pmkUnstar;

  /// No description provided for @pmkWarn.
  ///
  /// In ja, this message translates to:
  /// **'警告を付ける'**
  String get pmkWarn;

  /// No description provided for @pmkWarning.
  ///
  /// In ja, this message translates to:
  /// **'警告'**
  String get pmkWarning;

  /// No description provided for @pmkNote.
  ///
  /// In ja, this message translates to:
  /// **'警告の内容'**
  String get pmkNote;

  /// No description provided for @pmkNoteHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 色違いと間違えやすい／割れやすい'**
  String get pmkNoteHint;

  /// No description provided for @pmkClearWarning.
  ///
  /// In ja, this message translates to:
  /// **'警告を外す'**
  String get pmkClearWarning;

  /// No description provided for @pfStarred.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り'**
  String get pfStarred;

  /// No description provided for @pfWarned.
  ///
  /// In ja, this message translates to:
  /// **'警告あり'**
  String get pfWarned;

  /// No description provided for @siAllShown.
  ///
  /// In ja, this message translates to:
  /// **'表示中の{count}件をすべて選ぶ'**
  String siAllShown(int count);

  /// No description provided for @siColPhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真'**
  String get siColPhoto;

  /// No description provided for @siColAttrs.
  ///
  /// In ja, this message translates to:
  /// **'色・サイズなど'**
  String get siColAttrs;

  /// No description provided for @siColMarks.
  ///
  /// In ja, this message translates to:
  /// **'マーク'**
  String get siColMarks;

  /// No description provided for @siColFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get siColFile;

  /// No description provided for @siFilterHint.
  ///
  /// In ja, this message translates to:
  /// **'絞り込み（商品名・JAN・品番・メーカー）'**
  String get siFilterHint;

  /// No description provided for @siWhichOpen.
  ///
  /// In ja, this message translates to:
  /// **'未検品'**
  String get siWhichOpen;

  /// No description provided for @siWhichDone.
  ///
  /// In ja, this message translates to:
  /// **'検品済み'**
  String get siWhichDone;

  /// No description provided for @siWhichAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get siWhichAll;

  /// No description provided for @siShown.
  ///
  /// In ja, this message translates to:
  /// **'{shown} / {total}行を表示'**
  String siShown(int shown, int total);

  /// No description provided for @siPhotos.
  ///
  /// In ja, this message translates to:
  /// **'写真を追加・変更'**
  String get siPhotos;

  /// No description provided for @siWeightTitle.
  ///
  /// In ja, this message translates to:
  /// **'重量（1単位）を入れる'**
  String get siWeightTitle;

  /// No description provided for @siWeightField.
  ///
  /// In ja, this message translates to:
  /// **'重量'**
  String get siWeightField;

  /// No description provided for @siWeightHint.
  ///
  /// In ja, this message translates to:
  /// **'量った1個・1本の重さ。空欄で消します'**
  String get siWeightHint;

  /// No description provided for @siWeightNote.
  ///
  /// In ja, this message translates to:
  /// **'検品時に計量'**
  String get siWeightNote;

  /// No description provided for @siWeightSaved.
  ///
  /// In ja, this message translates to:
  /// **'重量を保存しました'**
  String get siWeightSaved;

  /// No description provided for @snTitle.
  ///
  /// In ja, this message translates to:
  /// **'棚メモ'**
  String get snTitle;

  /// No description provided for @snIntro.
  ///
  /// In ja, this message translates to:
  /// **'どの商品をどこに置いたかなどを自由に書き残せます（箇条書きでも可）。場所・内容・商品名・品番・JAN・メーカーで探せます。'**
  String get snIntro;

  /// No description provided for @snSearch.
  ///
  /// In ja, this message translates to:
  /// **'棚メモを探す'**
  String get snSearch;

  /// No description provided for @snAdd.
  ///
  /// In ja, this message translates to:
  /// **'棚メモを追加'**
  String get snAdd;

  /// No description provided for @snEdit.
  ///
  /// In ja, this message translates to:
  /// **'棚メモを編集'**
  String get snEdit;

  /// No description provided for @snRemove.
  ///
  /// In ja, this message translates to:
  /// **'一覧から外す'**
  String get snRemove;

  /// No description provided for @snEmpty.
  ///
  /// In ja, this message translates to:
  /// **'棚メモはまだありません'**
  String get snEmpty;

  /// No description provided for @snNoneMatch.
  ///
  /// In ja, this message translates to:
  /// **'一致する棚メモはありません'**
  String get snNoneMatch;

  /// No description provided for @snNoneForProduct.
  ///
  /// In ja, this message translates to:
  /// **'この商品の棚メモはありません'**
  String get snNoneForProduct;

  /// No description provided for @snNoProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品の指定なし'**
  String get snNoProduct;

  /// No description provided for @snProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品（任意）'**
  String get snProduct;

  /// No description provided for @snProductHint.
  ///
  /// In ja, this message translates to:
  /// **'商品名・品番・JANで選べます。空欄でも書けます'**
  String get snProductHint;

  /// No description provided for @snLocation.
  ///
  /// In ja, this message translates to:
  /// **'置き場所（任意）'**
  String get snLocation;

  /// No description provided for @snLocationHint.
  ///
  /// In ja, this message translates to:
  /// **'例: A棚 上段 / 倉庫奥の青い箱'**
  String get snLocationHint;

  /// No description provided for @snBody.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get snBody;

  /// No description provided for @snBodyHint.
  ///
  /// In ja, this message translates to:
  /// **'・特別な商品をここに置いた\n・割れ物なので下段'**
  String get snBodyHint;

  /// No description provided for @planArrives.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定 {date}'**
  String planArrives(String date);

  /// No description provided for @planDocDate.
  ///
  /// In ja, this message translates to:
  /// **'書類の日付 {date}'**
  String planDocDate(String date);

  /// No description provided for @planEnteredBy.
  ///
  /// In ja, this message translates to:
  /// **'登録 {at}（{who}）'**
  String planEnteredBy(String at, String who);

  /// No description provided for @planEnteredUnknown.
  ///
  /// In ja, this message translates to:
  /// **'登録者不明'**
  String get planEnteredUnknown;

  /// No description provided for @featTaxFiles.
  ///
  /// In ja, this message translates to:
  /// **'税理士用ファイル'**
  String get featTaxFiles;

  /// No description provided for @featTaxFilesDesc.
  ///
  /// In ja, this message translates to:
  /// **'毎月の仕入れ（税抜・消費税・税込、登録番号）をExcelに。請求書の元ファイルも一式で'**
  String get featTaxFilesDesc;

  /// No description provided for @txIntro.
  ///
  /// In ja, this message translates to:
  /// **'「ファイルから在庫登録」で取り込んだ請求書を、書類の日付の月ごとにまとめます。開くたびに今の記録から作るので、取り込み・修正・取り消しがすぐ反映されます。税抜・消費税（10%・8%別）・税込と登録番号を載せ、輸出の消費税還付申請の確認にも使えます。保存は書類の日付から{years}年です。'**
  String txIntro(int years);

  /// No description provided for @txYear.
  ///
  /// In ja, this message translates to:
  /// **'{year}年'**
  String txYear(int year);

  /// No description provided for @txMonth.
  ///
  /// In ja, this message translates to:
  /// **'{year}年{month}月分'**
  String txMonth(int year, int month);

  /// No description provided for @txNone.
  ///
  /// In ja, this message translates to:
  /// **'{year}年の仕入れはありません'**
  String txNone(int year);

  /// No description provided for @txTotals.
  ///
  /// In ja, this message translates to:
  /// **'{count}件　税抜 ¥{net}　消費税 ¥{tax}　税込 ¥{gross}'**
  String txTotals(int count, String net, String tax, String gross);

  /// No description provided for @txInvoiceFigures.
  ///
  /// In ja, this message translates to:
  /// **'税抜 ¥{net} / 税 ¥{tax} / 税込 ¥{gross}'**
  String txInvoiceFigures(String net, String tax, String gross);

  /// No description provided for @txUpdated.
  ///
  /// In ja, this message translates to:
  /// **'最終更新 {at}'**
  String txUpdated(String at);

  /// No description provided for @txKeptTill.
  ///
  /// In ja, this message translates to:
  /// **'保存期限 {date}'**
  String txKeptTill(String date);

  /// No description provided for @txDoubtful.
  ///
  /// In ja, this message translates to:
  /// **'要確認 {count}件'**
  String txDoubtful(int count);

  /// No description provided for @txExcel.
  ///
  /// In ja, this message translates to:
  /// **'Excelをダウンロード'**
  String get txExcel;

  /// No description provided for @txZip.
  ///
  /// In ja, this message translates to:
  /// **'証拠ファイル一式（ZIP）'**
  String get txZip;

  /// No description provided for @txZipDone.
  ///
  /// In ja, this message translates to:
  /// **'Excelと請求書{count}件をZIPにしました'**
  String txZipDone(int count);

  /// No description provided for @txZipMissing.
  ///
  /// In ja, this message translates to:
  /// **'Excelと請求書{count}件をZIPにしました（{missing}件は元ファイルが取れず、ZIP内の「不足.txt」に記載）'**
  String txZipMissing(int count, int missing);

  /// No description provided for @txNoSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先不明'**
  String get txNoSupplier;

  /// No description provided for @txNoRegistration.
  ///
  /// In ja, this message translates to:
  /// **'登録番号なし'**
  String get txNoRegistration;

  /// No description provided for @txDoubtRegistration.
  ///
  /// In ja, this message translates to:
  /// **'登録番号を確認'**
  String get txDoubtRegistration;

  /// No description provided for @txDoubtTotals.
  ///
  /// In ja, this message translates to:
  /// **'書類の合計と不一致'**
  String get txDoubtTotals;

  /// No description provided for @txDoubtAmounts.
  ///
  /// In ja, this message translates to:
  /// **'金額が読めていない'**
  String get txDoubtAmounts;

  /// No description provided for @txDoubtDate.
  ///
  /// In ja, this message translates to:
  /// **'日付は取込日'**
  String get txDoubtDate;

  /// No description provided for @txNoPermission.
  ///
  /// In ja, this message translates to:
  /// **'在庫調整・レポート・ユーザー管理のいずれかの権限が必要です'**
  String get txNoPermission;

  /// No description provided for @supLastPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価 ¥{price}'**
  String supLastPrice(String price);

  /// No description provided for @supListPrice.
  ///
  /// In ja, this message translates to:
  /// **'定価 ¥{price}'**
  String supListPrice(String price);

  /// No description provided for @supRate.
  ///
  /// In ja, this message translates to:
  /// **'掛率 {rate}%'**
  String supRate(String rate);

  /// No description provided for @supPriceRange.
  ///
  /// In ja, this message translates to:
  /// **'単価の幅 ¥{min}〜¥{max}'**
  String supPriceRange(String min, String max);

  /// No description provided for @supAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額 ¥{amount}'**
  String supAmount(String amount);

  /// No description provided for @supUnits.
  ///
  /// In ja, this message translates to:
  /// **'個'**
  String get supUnits;

  /// No description provided for @supBuysToggle.
  ///
  /// In ja, this message translates to:
  /// **'仕入れの記録（{n}回）'**
  String supBuysToggle(int n);

  /// No description provided for @txDoubtDuplicate.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} と同じ請求書（二重取込）'**
  String txDoubtDuplicate(int id);

  /// No description provided for @rdSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get rdSupplier;

  /// No description provided for @rdRegistration.
  ///
  /// In ja, this message translates to:
  /// **'登録番号'**
  String get rdRegistration;

  /// No description provided for @rdDocNumber.
  ///
  /// In ja, this message translates to:
  /// **'請求書番号'**
  String get rdDocNumber;

  /// No description provided for @groupAccounting.
  ///
  /// In ja, this message translates to:
  /// **'会計'**
  String get groupAccounting;

  /// No description provided for @featPayments.
  ///
  /// In ja, this message translates to:
  /// **'支払い'**
  String get featPayments;

  /// No description provided for @featPaymentsDesc.
  ///
  /// In ja, this message translates to:
  /// **'請求書ごとの振込先・金額・元ファイル、支払い済と送金完了の記録'**
  String get featPaymentsDesc;

  /// No description provided for @payIntro.
  ///
  /// In ja, this message translates to:
  /// **'取り込んだ注文ごとに、検品・支払いまでの進み具合です。送金したら「支払い済」にして、送金完了の画面（スクショ・PDF）を残してください。'**
  String get payIntro;

  /// No description provided for @payUnpaidAll.
  ///
  /// In ja, this message translates to:
  /// **'未払いすべて'**
  String get payUnpaidAll;

  /// No description provided for @payByMonth.
  ///
  /// In ja, this message translates to:
  /// **'月ごと'**
  String get payByMonth;

  /// No description provided for @payNone.
  ///
  /// In ja, this message translates to:
  /// **'この月の支払いはありません'**
  String get payNone;

  /// No description provided for @payNoneUnpaid.
  ///
  /// In ja, this message translates to:
  /// **'未払いの請求書はありません'**
  String get payNoneUnpaid;

  /// No description provided for @paySummary.
  ///
  /// In ja, this message translates to:
  /// **'{count}件 · 未払い {unpaid}件 · 未払い合計 ¥{amount}'**
  String paySummary(int count, int unpaid, String amount);

  /// No description provided for @payInvoiceDate.
  ///
  /// In ja, this message translates to:
  /// **'書類の日付 {date}'**
  String payInvoiceDate(String date);

  /// No description provided for @payInvoiceNo.
  ///
  /// In ja, this message translates to:
  /// **'請求書番号 {no}'**
  String payInvoiceNo(String no);

  /// No description provided for @payTaxIncluded.
  ///
  /// In ja, this message translates to:
  /// **'税込'**
  String get payTaxIncluded;

  /// No description provided for @payOpenInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書（元ファイル）'**
  String get payOpenInvoice;

  /// No description provided for @payOpenReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果'**
  String get payOpenReading;

  /// No description provided for @payPaidHint.
  ///
  /// In ja, this message translates to:
  /// **'送金したらチェック（取込の詳細の「支払い済」と同じ）'**
  String get payPaidHint;

  /// No description provided for @payMarkedPaid.
  ///
  /// In ja, this message translates to:
  /// **'支払い済にしました'**
  String get payMarkedPaid;

  /// No description provided for @payMarkedUnpaid.
  ///
  /// In ja, this message translates to:
  /// **'未払いに戻しました'**
  String get payMarkedUnpaid;

  /// No description provided for @payProofs.
  ///
  /// In ja, this message translates to:
  /// **'送金完了の記録（{n}件）'**
  String payProofs(int n);

  /// No description provided for @payAddProof.
  ///
  /// In ja, this message translates to:
  /// **'送金完了の画面を追加'**
  String get payAddProof;

  /// No description provided for @payProofAdded.
  ///
  /// In ja, this message translates to:
  /// **'{name} を追加しました'**
  String payProofAdded(String name);

  /// No description provided for @payProofAddedPaid.
  ///
  /// In ja, this message translates to:
  /// **'{name} を追加し、支払い済にしました'**
  String payProofAddedPaid(String name);

  /// No description provided for @payProofRemove.
  ///
  /// In ja, this message translates to:
  /// **'外す'**
  String get payProofRemove;

  /// No description provided for @payProofRemoveTitle.
  ///
  /// In ja, this message translates to:
  /// **'送金完了の記録を外しますか？'**
  String get payProofRemoveTitle;

  /// No description provided for @payProofRemoveBody.
  ///
  /// In ja, this message translates to:
  /// **'{name} を一覧から外します（ファイルは記録として残ります）。'**
  String payProofRemoveBody(String name);

  /// No description provided for @payDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get payDownload;

  /// No description provided for @payNoPayee.
  ///
  /// In ja, this message translates to:
  /// **'振込先が読めていません'**
  String get payNoPayee;

  /// No description provided for @payPayeeFromInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書から読み取り'**
  String get payPayeeFromInvoice;

  /// No description provided for @payPayeeFromSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先に登録した口座'**
  String get payPayeeFromSupplier;

  /// No description provided for @payPayeeAdd.
  ///
  /// In ja, this message translates to:
  /// **'振込先を登録'**
  String get payPayeeAdd;

  /// No description provided for @payPayeeEdit.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の振込先を直す'**
  String get payPayeeEdit;

  /// No description provided for @payPayeeTitle.
  ///
  /// In ja, this message translates to:
  /// **'{supplier} の振込先'**
  String payPayeeTitle(String supplier);

  /// No description provided for @payPayeeDialogHint.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の口座として登録し、振込先が書かれていない請求書に使います。'**
  String get payPayeeDialogHint;

  /// No description provided for @payBank.
  ///
  /// In ja, this message translates to:
  /// **'銀行名'**
  String get payBank;

  /// No description provided for @payBranch.
  ///
  /// In ja, this message translates to:
  /// **'支店名'**
  String get payBranch;

  /// No description provided for @payAccountType.
  ///
  /// In ja, this message translates to:
  /// **'種別（普通・当座）'**
  String get payAccountType;

  /// No description provided for @payAccountNumber.
  ///
  /// In ja, this message translates to:
  /// **'口座番号'**
  String get payAccountNumber;

  /// No description provided for @payHolder.
  ///
  /// In ja, this message translates to:
  /// **'口座名義'**
  String get payHolder;

  /// No description provided for @ordStepUpload.
  ///
  /// In ja, this message translates to:
  /// **'ファイルをアップロード'**
  String get ordStepUpload;

  /// No description provided for @ordStepCheck.
  ///
  /// In ja, this message translates to:
  /// **'読み取り内容を人間がチェック'**
  String get ordStepCheck;

  /// No description provided for @ordStepLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーに登録'**
  String get ordStepLibrary;

  /// No description provided for @ordStepAi.
  ///
  /// In ja, this message translates to:
  /// **'AIで商品名・重量を書き込み'**
  String get ordStepAi;

  /// No description provided for @ordStepStock.
  ///
  /// In ja, this message translates to:
  /// **'検品して在庫に反映'**
  String get ordStepStock;

  /// No description provided for @ordStepPayee.
  ///
  /// In ja, this message translates to:
  /// **'振込先・振込金額'**
  String get ordStepPayee;

  /// No description provided for @ordStepPaid.
  ///
  /// In ja, this message translates to:
  /// **'送金（支払い済）'**
  String get ordStepPaid;

  /// No description provided for @ordStepProof.
  ///
  /// In ja, this message translates to:
  /// **'送金完了の記録'**
  String get ordStepProof;

  /// No description provided for @ordRows.
  ///
  /// In ja, this message translates to:
  /// **'{n}行'**
  String ordRows(String n);

  /// No description provided for @ordLines.
  ///
  /// In ja, this message translates to:
  /// **'{n}品目'**
  String ordLines(String n);

  /// No description provided for @ordAiDetail.
  ///
  /// In ja, this message translates to:
  /// **'商品名 {named} · 重量 {weighed}'**
  String ordAiDetail(String named, String weighed);

  /// No description provided for @ordAwaiting.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち（検品済み {n}）'**
  String ordAwaiting(String n);

  /// No description provided for @ordAmount.
  ///
  /// In ja, this message translates to:
  /// **'振込金額 ¥{amount}（税込）'**
  String ordAmount(String amount);

  /// No description provided for @ordAllDone.
  ///
  /// In ja, this message translates to:
  /// **'すべて完了'**
  String get ordAllDone;

  /// No description provided for @ordNow.
  ///
  /// In ja, this message translates to:
  /// **'今: {step}'**
  String ordNow(String step);

  /// No description provided for @ordTabProgress.
  ///
  /// In ja, this message translates to:
  /// **'注文の進み具合・支払い'**
  String get ordTabProgress;

  /// No description provided for @ordTabPurchaseOrders.
  ///
  /// In ja, this message translates to:
  /// **'発注書'**
  String get ordTabPurchaseOrders;

  /// No description provided for @payTwinTitle.
  ///
  /// In ja, this message translates to:
  /// **'同じ注文が支払い済かもしれません'**
  String get payTwinTitle;

  /// No description provided for @payTwinBody.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} は同じ注文に見え、すでに支払い済です。二重に振り込んでいないか確かめてください。別の注文なら、このまま支払い済にできます。'**
  String payTwinBody(int id);

  /// No description provided for @payTwinGo.
  ///
  /// In ja, this message translates to:
  /// **'別の注文なので支払い済にする'**
  String get payTwinGo;

  /// No description provided for @payTwin.
  ///
  /// In ja, this message translates to:
  /// **'注意: 取込 #{id}（{day}・{paid}）と{why}'**
  String payTwin(int id, String day, String paid, String why);

  /// No description provided for @payTwinFile.
  ///
  /// In ja, this message translates to:
  /// **'同じファイル'**
  String get payTwinFile;

  /// No description provided for @payTwinLines.
  ///
  /// In ja, this message translates to:
  /// **'同じ明細（JAN・数量）'**
  String get payTwinLines;

  /// No description provided for @payTwinInvoice.
  ///
  /// In ja, this message translates to:
  /// **'同じ請求書番号・日付'**
  String get payTwinInvoice;

  /// No description provided for @payTwinHint.
  ///
  /// In ja, this message translates to:
  /// **'日を変えて、または同じ日に同じものを頼むこともあります。別の注文ならそのままで構いません。同じ注文の取り込み直しなら、片方を取込履歴から取り消してください。'**
  String get payTwinHint;

  /// No description provided for @payPayeeAi.
  ///
  /// In ja, this message translates to:
  /// **'AIで振込先を読む'**
  String get payPayeeAi;

  /// No description provided for @payPayeeFound.
  ///
  /// In ja, this message translates to:
  /// **'振込先を読み取りました: {payee}'**
  String payPayeeFound(String payee);

  /// No description provided for @payPayeeNotFound.
  ///
  /// In ja, this message translates to:
  /// **'請求書に振込先が見つかりませんでした。「振込先を登録」から入れてください'**
  String get payPayeeNotFound;

  /// No description provided for @payOpen.
  ///
  /// In ja, this message translates to:
  /// **'進行中'**
  String get payOpen;

  /// No description provided for @payNoneOpen.
  ///
  /// In ja, this message translates to:
  /// **'進行中の注文はありません'**
  String get payNoneOpen;

  /// No description provided for @ordOpen.
  ///
  /// In ja, this message translates to:
  /// **'くわしく'**
  String get ordOpen;

  /// No description provided for @ordClose.
  ///
  /// In ja, this message translates to:
  /// **'たたむ'**
  String get ordClose;

  /// No description provided for @ordShortUpload.
  ///
  /// In ja, this message translates to:
  /// **'アップロード'**
  String get ordShortUpload;

  /// No description provided for @ordShortCheck.
  ///
  /// In ja, this message translates to:
  /// **'内容チェック'**
  String get ordShortCheck;

  /// No description provided for @ordShortLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品登録'**
  String get ordShortLibrary;

  /// No description provided for @ordShortAi.
  ///
  /// In ja, this message translates to:
  /// **'商品名・重量'**
  String get ordShortAi;

  /// No description provided for @ordShortStock.
  ///
  /// In ja, this message translates to:
  /// **'検品・在庫'**
  String get ordShortStock;

  /// No description provided for @ordShortPayee.
  ///
  /// In ja, this message translates to:
  /// **'振込先'**
  String get ordShortPayee;

  /// No description provided for @ordShortPaid.
  ///
  /// In ja, this message translates to:
  /// **'送金'**
  String get ordShortPaid;

  /// No description provided for @ordShortProof.
  ///
  /// In ja, this message translates to:
  /// **'送金の記録'**
  String get ordShortProof;

  /// No description provided for @sfTabImport.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを取り込む'**
  String get sfTabImport;

  /// No description provided for @sfSeeOrder.
  ///
  /// In ja, this message translates to:
  /// **'この注文の進み具合・支払いを見る'**
  String get sfSeeOrder;

  /// No description provided for @featImportCalendar.
  ///
  /// In ja, this message translates to:
  /// **'カレンダー'**
  String get featImportCalendar;

  /// No description provided for @featImportCalendarDesc.
  ///
  /// In ja, this message translates to:
  /// **'取り込んだ注文を日付ごとに。振込済・送金の記録・検品済がひと目でわかります'**
  String get featImportCalendarDesc;

  /// No description provided for @calProofYes.
  ///
  /// In ja, this message translates to:
  /// **'送金記録あり'**
  String get calProofYes;

  /// No description provided for @calProofNo.
  ///
  /// In ja, this message translates to:
  /// **'送金記録なし'**
  String get calProofNo;

  /// No description provided for @calInStock.
  ///
  /// In ja, this message translates to:
  /// **'検品済（入庫済）'**
  String get calInStock;

  /// No description provided for @plStockAwaiting.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち'**
  String get plStockAwaiting;

  /// No description provided for @plNoneAwaiting.
  ///
  /// In ja, this message translates to:
  /// **'検品待ちの商品はありません'**
  String get plNoneAwaiting;

  /// No description provided for @qcReceiptBadge.
  ///
  /// In ja, this message translates to:
  /// **'受領'**
  String get qcReceiptBadge;

  /// No description provided for @qcReceiptWaiting.
  ///
  /// In ja, this message translates to:
  /// **'受領の検品待ち {count}件'**
  String qcReceiptWaiting(int count);

  /// No description provided for @qcChecked.
  ///
  /// In ja, this message translates to:
  /// **'検品済み {count}件'**
  String qcChecked(int count);

  /// No description provided for @qcNothingBody.
  ///
  /// In ja, this message translates to:
  /// **'発注で取り込んだファイルや受領した荷物が、ここに検品待ちとして並びます。'**
  String get qcNothingBody;

  /// No description provided for @featSystemReset.
  ///
  /// In ja, this message translates to:
  /// **'システムの初期化'**
  String get featSystemReset;

  /// No description provided for @featSystemResetDesc.
  ///
  /// In ja, this message translates to:
  /// **'テストで入れたデータを空にして、最初からやり直す（システム管理者のみ）'**
  String get featSystemResetDesc;

  /// No description provided for @srIntro.
  ///
  /// In ja, this message translates to:
  /// **'この環境に入れた取込・在庫・注文などを空にします。元に戻せません。ユーザー・権限・倉庫・自社情報・AIキー・メーカーのカタログ・各種設定はそのまま残ります。番号（取込 #など）は1から始まります。'**
  String get srIntro;

  /// No description provided for @srAlways.
  ///
  /// In ja, this message translates to:
  /// **'必ず空にするもの'**
  String get srAlways;

  /// No description provided for @srWork.
  ///
  /// In ja, this message translates to:
  /// **'これまでの作業'**
  String get srWork;

  /// No description provided for @srWorkDetail.
  ///
  /// In ja, this message translates to:
  /// **'取込 {imports}件・請求書などの記録 {documents}件・送金の記録 {proofs}件・納品/検品/注文 {orders}件・在庫 {stock}品目・在庫の履歴 {moves}件・保存ファイル {files}件'**
  String srWorkDetail(String imports, String documents, String proofs,
      String orders, String stock, String moves, String files);

  /// No description provided for @srChoose.
  ///
  /// In ja, this message translates to:
  /// **'選んで空にするもの'**
  String get srChoose;

  /// No description provided for @srProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーと価格台帳'**
  String get srProducts;

  /// No description provided for @srProductsDetail.
  ///
  /// In ja, this message translates to:
  /// **'商品 {products}件・価格台帳 {book}件（写真・名前・棚メモなども）'**
  String srProductsDetail(String products, String book);

  /// No description provided for @srSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先と覚えた読み方'**
  String get srSuppliers;

  /// No description provided for @srSuppliersDetail.
  ///
  /// In ja, this message translates to:
  /// **'仕入先 {suppliers}社・覚えた見出しや表記 {learned}件・振込先'**
  String srSuppliersDetail(String suppliers, String learned);

  /// No description provided for @srLookups.
  ///
  /// In ja, this message translates to:
  /// **'AIが調べた商品名・重量・写真'**
  String get srLookups;

  /// No description provided for @srLookupsDetail.
  ///
  /// In ja, this message translates to:
  /// **'{n}件（残すと次に同じJANを入れたとき再び調べずに済みます）'**
  String srLookupsDetail(String n);

  /// No description provided for @srLogs.
  ///
  /// In ja, this message translates to:
  /// **'監査ログとAIの利用履歴'**
  String get srLogs;

  /// No description provided for @srLogsDetail.
  ///
  /// In ja, this message translates to:
  /// **'監査ログ {audit}件・AIの利用 {ai}件（初期化したことは新しい監査ログに残ります）'**
  String srLogsDetail(String audit, String ai);

  /// No description provided for @srKept.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー・権限・倉庫・自社情報・AIキー・メーカーのカタログ・参照資料・表示名の書式などの設定は消えません。'**
  String get srKept;

  /// No description provided for @srTypeWord.
  ///
  /// In ja, this message translates to:
  /// **'確認のため「{word}」と入力'**
  String srTypeWord(String word);

  /// No description provided for @srRun.
  ///
  /// In ja, this message translates to:
  /// **'初期化する'**
  String get srRun;

  /// No description provided for @srConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'本当に初期化しますか？'**
  String get srConfirmTitle;

  /// No description provided for @srConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'選んだデータと保存ファイルが消え、元に戻せません。'**
  String get srConfirmBody;

  /// No description provided for @srDone.
  ///
  /// In ja, this message translates to:
  /// **'初期化しました'**
  String get srDone;

  /// No description provided for @srDoneDetail.
  ///
  /// In ja, this message translates to:
  /// **'取込 {imports}件・商品 {products}件などを空にし、ファイル {removed}件を消しました（消せなかったファイル {failed}件）。画面を再読み込みすると、すべての画面が新しい状態になります。'**
  String srDoneDetail(String imports, String products, int removed, int failed);

  /// No description provided for @srNoPermission.
  ///
  /// In ja, this message translates to:
  /// **'システム管理者のみ使えます'**
  String get srNoPermission;

  /// No description provided for @siScanIn.
  ///
  /// In ja, this message translates to:
  /// **'JANをスキャンすると、その行をそのまま入庫します'**
  String get siScanIn;

  /// No description provided for @siScanCheckIn.
  ///
  /// In ja, this message translates to:
  /// **'スキャンしたら入庫まで'**
  String get siScanCheckIn;

  /// No description provided for @siScanCheckInHint.
  ///
  /// In ja, this message translates to:
  /// **'オン: 読んだJANの行を、数量はファイルどおり（直していればその数）で検品済み・入庫にします。オフ: 印を付けるだけで、最後にまとめて検品完了にします。'**
  String get siScanCheckInHint;

  /// No description provided for @siScannedIn.
  ///
  /// In ja, this message translates to:
  /// **'{name} {qty}個を入庫しました（残り {left}行）'**
  String siScannedIn(String name, int qty, int left);

  /// No description provided for @siCameraTitle.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} をスキャンして入庫'**
  String siCameraTitle(int id);

  /// No description provided for @siScanAlreadyIn.
  ///
  /// In ja, this message translates to:
  /// **'{jan} は入庫済みです'**
  String siScanAlreadyIn(String jan);

  /// No description provided for @dnTitle.
  ///
  /// In ja, this message translates to:
  /// **'納品書を写して見る'**
  String get dnTitle;

  /// No description provided for @dnIntro.
  ///
  /// In ja, this message translates to:
  /// **'手元の納品書をカメラで写すと、AIが読み取り、商品ごとに写真・商品名・JAN・数量を並べます。写真のない商品はそのまま表示します。見終わった行はタップで印を付けられます（記録はされません）。'**
  String get dnIntro;

  /// No description provided for @dnTake.
  ///
  /// In ja, this message translates to:
  /// **'納品書を写す・選ぶ'**
  String get dnTake;

  /// No description provided for @dnTakeAnother.
  ///
  /// In ja, this message translates to:
  /// **'別の納品書を写す・選ぶ'**
  String get dnTakeAnother;

  /// No description provided for @dnTakePhoto.
  ///
  /// In ja, this message translates to:
  /// **'カメラで撮る'**
  String get dnTakePhoto;

  /// No description provided for @dnChooseFile.
  ///
  /// In ja, this message translates to:
  /// **'画像・PDFを選ぶ'**
  String get dnChooseFile;

  /// No description provided for @dnReading.
  ///
  /// In ja, this message translates to:
  /// **'AIが読み取り中…'**
  String get dnReading;

  /// No description provided for @dnNothingRead.
  ///
  /// In ja, this message translates to:
  /// **'商品の行が読み取れませんでした。明るい所で、納品書全体が写るように撮り直してください。'**
  String get dnNothingRead;

  /// No description provided for @dnSummary.
  ///
  /// In ja, this message translates to:
  /// **'{lines}行・合計 {units}個（確認 {seen}行）'**
  String dnSummary(int lines, int units, int seen);

  /// No description provided for @dnNoJan.
  ///
  /// In ja, this message translates to:
  /// **'JANが読めません'**
  String get dnNoJan;

  /// No description provided for @dnNotInLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー未登録'**
  String get dnNotInLibrary;

  /// No description provided for @dnUnits.
  ///
  /// In ja, this message translates to:
  /// **'個'**
  String get dnUnits;

  /// No description provided for @siNoteRead.
  ///
  /// In ja, this message translates to:
  /// **'検品済みの納品書を読み込む'**
  String get siNoteRead;

  /// No description provided for @siNoteTicked.
  ///
  /// In ja, this message translates to:
  /// **'{name} から {n}行にチェックを入れました'**
  String siNoteTicked(String name, int n);

  /// No description provided for @siNoteHint.
  ///
  /// In ja, this message translates to:
  /// **'数量は納品書の数にしています。未発送など届いていない行はチェックを外してから「検品完了」を押してください。'**
  String get siNoteHint;

  /// No description provided for @siNoteMissing.
  ///
  /// In ja, this message translates to:
  /// **'納品書になかった行 {n}行（チェックなし）'**
  String siNoteMissing(int n);

  /// No description provided for @siNoteStranger.
  ///
  /// In ja, this message translates to:
  /// **'この取込にないJAN: {jan} {name}'**
  String siNoteStranger(String jan, String name);

  /// No description provided for @siNoteView.
  ///
  /// In ja, this message translates to:
  /// **'読み取った納品書を写真つきで見る'**
  String get siNoteView;

  /// No description provided for @siUndo.
  ///
  /// In ja, this message translates to:
  /// **'検品を取り消す・開き直す'**
  String get siUndo;

  /// No description provided for @siUndoQ.
  ///
  /// In ja, this message translates to:
  /// **'この行の検品を取り消しますか？'**
  String get siUndoQ;

  /// No description provided for @siUndoBody.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」の検品を取り消します。入庫した {qty}個 を在庫から戻し（修正として記録）、この行はもう一度「検品待ち」になります。'**
  String siUndoBody(String name, int qty);

  /// No description provided for @siUndoGo.
  ///
  /// In ja, this message translates to:
  /// **'取り消す'**
  String get siUndoGo;

  /// No description provided for @siUndone.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」の検品を取り消しました（{qty}個を在庫から戻しました）'**
  String siUndone(String name, int qty);

  /// No description provided for @siUndoBelowZero.
  ///
  /// In ja, this message translates to:
  /// **'この商品はすでに出庫・移動などで在庫が減っているため、検品を取り消すと在庫がマイナスになります。先に在庫を確認してください。'**
  String get siUndoBelowZero;

  /// No description provided for @siFiles.
  ///
  /// In ja, this message translates to:
  /// **'検品時のファイル（{n}件）'**
  String siFiles(int n);

  /// No description provided for @siFileOpen.
  ///
  /// In ja, this message translates to:
  /// **'見る'**
  String get siFileOpen;

  /// No description provided for @siFileDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get siFileDownload;

  /// No description provided for @featInspectionCalendar.
  ///
  /// In ja, this message translates to:
  /// **'検品履歴カレンダー'**
  String get featInspectionCalendar;

  /// No description provided for @featInspectionCalendarDesc.
  ///
  /// In ja, this message translates to:
  /// **'検品した日を自動で記録し、日ごとに何をいつ誰が検品したか、検品時の納品書とともに見返せます'**
  String get featInspectionCalendarDesc;

  /// No description provided for @icTitle.
  ///
  /// In ja, this message translates to:
  /// **'検品履歴カレンダー'**
  String get icTitle;

  /// No description provided for @icIntro.
  ///
  /// In ja, this message translates to:
  /// **'検品した日付と時刻は、検品完了のときに自動で記録されます。数はその日に検品した分だけです（同じ取込を何日かに分けて検品したときは、日ごとに分かれます）。取込を押すと、その日に検品した行だけが開きます。'**
  String get icIntro;

  /// No description provided for @icMonthList.
  ///
  /// In ja, this message translates to:
  /// **'この月の検品 {n}件'**
  String icMonthList(int n);

  /// No description provided for @icDayList.
  ///
  /// In ja, this message translates to:
  /// **'{day} の検品 {n}件'**
  String icDayList(String day, int n);

  /// No description provided for @icNone.
  ///
  /// In ja, this message translates to:
  /// **'この期間に検品はありません'**
  String get icNone;

  /// No description provided for @icDayLines.
  ///
  /// In ja, this message translates to:
  /// **'{n}行'**
  String icDayLines(int n);

  /// No description provided for @icStamped.
  ///
  /// In ja, this message translates to:
  /// **'検品日時 {when}'**
  String icStamped(String when);

  /// No description provided for @icChecked.
  ///
  /// In ja, this message translates to:
  /// **'この日に {lines}行・{units}個を検品（全{total}行中）'**
  String icChecked(int lines, String units, int total);

  /// No description provided for @icNotes.
  ///
  /// In ja, this message translates to:
  /// **'検品時の納品書 {n}件'**
  String icNotes(int n);

  /// No description provided for @icAllDone.
  ///
  /// In ja, this message translates to:
  /// **'検品済み'**
  String get icAllDone;

  /// No description provided for @icSomeLeft.
  ///
  /// In ja, this message translates to:
  /// **'検品待ちあり'**
  String get icSomeLeft;

  /// No description provided for @txOpenTab.
  ///
  /// In ja, this message translates to:
  /// **'別タブで見る'**
  String get txOpenTab;

  /// No description provided for @txTabHint.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードせずに見ている表です。上の「請求書一覧・明細・仕入先別・説明」で切り替えられます。保存するときはアプリの「Excel」ボタンを使ってください。'**
  String get txTabHint;

  /// No description provided for @siMore.
  ///
  /// In ja, this message translates to:
  /// **'その他の操作'**
  String get siMore;

  /// No description provided for @siDayOnly.
  ///
  /// In ja, this message translates to:
  /// **'{day} に検品した行だけを表示しています（{lines}行・{units}個）'**
  String siDayOnly(String day, int lines, int units);

  /// No description provided for @siDayShowAll.
  ///
  /// In ja, this message translates to:
  /// **'すべての行を表示'**
  String get siDayShowAll;

  /// No description provided for @featUnplannedReceipt.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get featUnplannedReceipt;

  /// No description provided for @featUnplannedReceiptDesc.
  ///
  /// In ja, this message translates to:
  /// **'注文や請求書なしで届いた商品を、納品書を撮ってその場で登録・検品し、すぐ入庫します'**
  String get featUnplannedReceiptDesc;

  /// No description provided for @urTitle.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get urTitle;

  /// No description provided for @urIntro.
  ///
  /// In ja, this message translates to:
  /// **'注文や請求書の取込なしで届いた商品を登録して検品します。「発注」と同じ流れです：納品書を撮る（なければJANをスキャン）→ AIが読み取った内容を納品書と並べて確認 → 商品ライブラリーにない商品を登録 → いつもの検品画面（読み取った商品にはすべてチェック済み。届いていないものだけ外して「検品完了」）。後から届く請求書は「発注」で取り込めば、ここで入庫した分と紐付き、在庫は二重に増えません。'**
  String get urIntro;

  /// No description provided for @urSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get urSupplier;

  /// No description provided for @urSupplierHint.
  ///
  /// In ja, this message translates to:
  /// **'納品書から読み取ります。手で直せます'**
  String get urSupplierHint;

  /// No description provided for @urReadNote.
  ///
  /// In ja, this message translates to:
  /// **'納品書を撮る・選ぶ'**
  String get urReadNote;

  /// No description provided for @urNoteKept.
  ///
  /// In ja, this message translates to:
  /// **'納品書 {name} を検品時のファイルとして保存します'**
  String urNoteKept(String name);

  /// No description provided for @urScan.
  ///
  /// In ja, this message translates to:
  /// **'JANをスキャン（1回で1個）'**
  String get urScan;

  /// No description provided for @urNoJanRead.
  ///
  /// In ja, this message translates to:
  /// **'納品書からJANが読み取れませんでした。JANをスキャンして追加できます。'**
  String get urNoJanRead;

  /// No description provided for @urLines.
  ///
  /// In ja, this message translates to:
  /// **'{all}行（入庫する {ticked}行・{units}個）'**
  String urLines(int all, int ticked, int units);

  /// No description provided for @urLinesHint.
  ///
  /// In ja, this message translates to:
  /// **'届いていない行はチェックを外してください。数は現物に合わせて直せます。'**
  String get urLinesHint;

  /// No description provided for @urComplete.
  ///
  /// In ja, this message translates to:
  /// **'検品完了（{lines}行・{units}個を入庫）'**
  String urComplete(int lines, int units);

  /// No description provided for @urConfirmQ.
  ///
  /// In ja, this message translates to:
  /// **'{warehouse} に入庫しますか？'**
  String urConfirmQ(String warehouse);

  /// No description provided for @urConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'{lines}行・{units}個を検品済みとして、すぐに在庫に入れます。'**
  String urConfirmBody(int lines, int units);

  /// No description provided for @urConfirmRegister.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにない {n}件は、納品書の名前で登録してから入庫します。'**
  String urConfirmRegister(int n);

  /// No description provided for @urConfirmSkip.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにない {n}件は登録する権限がないため入庫しません。'**
  String urConfirmSkip(int n);

  /// No description provided for @urConfirmInvoice.
  ///
  /// In ja, this message translates to:
  /// **'後から届く請求書は「発注」で取り込むと、ここで入庫した分と自動で紐付き、在庫は増えません。'**
  String get urConfirmInvoice;

  /// No description provided for @urConfirmGo.
  ///
  /// In ja, this message translates to:
  /// **'入庫する'**
  String get urConfirmGo;

  /// No description provided for @urBadCount.
  ///
  /// In ja, this message translates to:
  /// **'JAN {jan} の数が正しくありません'**
  String urBadCount(String jan);

  /// No description provided for @urNothingKnown.
  ///
  /// In ja, this message translates to:
  /// **'入庫できる商品がありません（商品ライブラリーにない商品だけです）'**
  String get urNothingKnown;

  /// No description provided for @urDone.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} として {lines}行・{units}個を入庫しました'**
  String urDone(int id, int lines, int units);

  /// No description provided for @urDoneHint.
  ///
  /// In ja, this message translates to:
  /// **'検品の中身・納品書の見返し・取り消しは「検品」からもできます'**
  String get urDoneHint;

  /// No description provided for @urDoneOpen.
  ///
  /// In ja, this message translates to:
  /// **'中身を見る'**
  String get urDoneOpen;

  /// No description provided for @urLabel.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get urLabel;

  /// No description provided for @siCovered.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷 #{id} で入庫済み（在庫は増やしていません）'**
  String siCovered(int id);

  /// No description provided for @siInvoiced.
  ///
  /// In ja, this message translates to:
  /// **'請求書 取込 #{id} と紐付け済み'**
  String siInvoiced(int id);

  /// No description provided for @errUninspectCovered.
  ///
  /// In ja, this message translates to:
  /// **'この行は予定外の入荷で入庫済みの分です。取り消すときは、請求書の取込ごと取り消してください。'**
  String get errUninspectCovered;

  /// No description provided for @errUninspectInvoiced.
  ///
  /// In ja, this message translates to:
  /// **'この行はすでに請求書の取込と紐付いています。先に請求書の取込を取り消してください。'**
  String get errUninspectInvoiced;

  /// No description provided for @errUnplannedNoProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにある商品が1つもないため入庫できません'**
  String get errUnplannedNoProducts;

  /// No description provided for @errCoverUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'紐付けようとした予定外の入荷が、すでに別の請求書と紐付いているか取り消されています。画面を読み込み直してください。'**
  String get errCoverUnavailable;

  /// No description provided for @sfUnplannedTitle.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷で入庫済みの商品があります（{n}行）'**
  String sfUnplannedTitle(int n);

  /// No description provided for @sfUnplannedLine.
  ///
  /// In ja, this message translates to:
  /// **'{jan} {name}：予定外の入荷 #{id}（{date}）で {received}個 入庫済み ／ この請求書 {billed}個'**
  String sfUnplannedLine(
      String jan, String name, int id, String date, int received, int billed);

  /// No description provided for @sfUnplannedDiffers.
  ///
  /// In ja, this message translates to:
  /// **'数が違います。足りない分・多い分は、紐付けを外して別に扱ってください。'**
  String get sfUnplannedDiffers;

  /// No description provided for @sfUnplannedTie.
  ///
  /// In ja, this message translates to:
  /// **'入庫済みとして紐付ける（在庫は増やさない）'**
  String get sfUnplannedTie;

  /// No description provided for @sfConfirmCovered.
  ///
  /// In ja, this message translates to:
  /// **'うち {n}行は予定外の入荷で入庫済みのため、在庫は増やしません。'**
  String sfConfirmCovered(int n);

  /// No description provided for @sfCovered.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷と紐付けた行: {n}行'**
  String sfCovered(int n);

  /// No description provided for @urStepInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get urStepInvoice;

  /// No description provided for @urFlowNow.
  ///
  /// In ja, this message translates to:
  /// **'今: {step}'**
  String urFlowNow(String step);

  /// No description provided for @urFlowAllDone.
  ///
  /// In ja, this message translates to:
  /// **'すべて完了'**
  String get urFlowAllDone;

  /// No description provided for @urSent.
  ///
  /// In ja, this message translates to:
  /// **'取込 #{id} を検品に回しました'**
  String urSent(int id);

  /// No description provided for @urTableFirst.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果を確認する（必須）'**
  String get urTableFirst;

  /// No description provided for @urTableAgain.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果（表）を開き直す'**
  String get urTableAgain;

  /// No description provided for @urReady.
  ///
  /// In ja, this message translates to:
  /// **'{lines}行・{units}個を検品に回します'**
  String urReady(int lines, int units);

  /// No description provided for @urWillRegister.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにない {n}件は、納品書の内容で登録します（メーカーが読めないときは「メーカー未確認」）'**
  String urWillRegister(int n);

  /// No description provided for @urNextHint.
  ///
  /// In ja, this message translates to:
  /// **'次の検品画面では、すべての行にチェックが付いています。届いていないものだけ外してください。'**
  String get urNextHint;

  /// No description provided for @urNewProduct.
  ///
  /// In ja, this message translates to:
  /// **'未登録（登録します）'**
  String get urNewProduct;

  /// No description provided for @urNext.
  ///
  /// In ja, this message translates to:
  /// **'商品を登録して検品へ（{n}行）'**
  String urNext(int n);

  /// No description provided for @urOnNote.
  ///
  /// In ja, this message translates to:
  /// **'JAN {jan} は納品書にあります。数は検品画面で直せます。'**
  String urOnNote(String jan);

  /// No description provided for @siCloseLeft.
  ///
  /// In ja, this message translates to:
  /// **'チェックしていない {n}行を「届いていない」として閉じる'**
  String siCloseLeft(int n);

  /// No description provided for @siCloseLeftHint.
  ///
  /// In ja, this message translates to:
  /// **'オフのままなら、チェックしていない行は検品待ちのまま残り、あとで検品できます。閉じた行は在庫に入らず、「…」から開き直せます。'**
  String get siCloseLeftHint;

  /// No description provided for @siNotDelivered.
  ///
  /// In ja, this message translates to:
  /// **'届いていない（閉じました・在庫は増やしていません）'**
  String get siNotDelivered;

  /// No description provided for @urColCount.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get urColCount;

  /// No description provided for @sfUnplannedLines.
  ///
  /// In ja, this message translates to:
  /// **'{jan} {name}：予定外の入荷 {receipts} で 計{received}個 入庫済み ／ この請求書 {billed}個'**
  String sfUnplannedLines(
      String jan, String name, String receipts, int received, int billed);

  /// No description provided for @sfUnplannedOne.
  ///
  /// In ja, this message translates to:
  /// **'#{id}（{date}）{qty}個'**
  String sfUnplannedOne(int id, String date, int qty);

  /// No description provided for @urTabRegister.
  ///
  /// In ja, this message translates to:
  /// **'入荷を登録'**
  String get urTabRegister;

  /// No description provided for @urTabWaiting.
  ///
  /// In ja, this message translates to:
  /// **'請求書待ち（{n}）'**
  String urTabWaiting(int n);

  /// No description provided for @urWaitingIntro.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷のうち、まだ請求書と紐付いていないものです（古い順）。明細つきの請求書は「発注」で取り込めば自動で紐付きます（同じ商品を合計した1行でも、何回分でもまとめて紐付きます）。明細のない合計請求書は、ここで該当する入荷を選んで「請求書を登録」してください。請求書が来ないもの（サンプル・無償・先方の誤送付・返品）は「請求書なしで完了」にします。'**
  String get urWaitingIntro;

  /// No description provided for @urChipWaiting.
  ///
  /// In ja, this message translates to:
  /// **'請求書待ち'**
  String get urChipWaiting;

  /// No description provided for @urChipSettled.
  ///
  /// In ja, this message translates to:
  /// **'請求書なしで完了したもの'**
  String get urChipSettled;

  /// No description provided for @urNoneWaiting.
  ///
  /// In ja, this message translates to:
  /// **'請求書待ちの予定外の入荷はありません'**
  String get urNoneWaiting;

  /// No description provided for @urNoneSettled.
  ///
  /// In ja, this message translates to:
  /// **'請求書なしで完了したものはありません'**
  String get urNoneSettled;

  /// No description provided for @urItemTitle.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷 #{id}'**
  String urItemTitle(int id);

  /// No description provided for @urReceivedOn.
  ///
  /// In ja, this message translates to:
  /// **'入荷 {date}'**
  String urReceivedOn(String date);

  /// No description provided for @urDaysWaiting.
  ///
  /// In ja, this message translates to:
  /// **'{n}日経過'**
  String urDaysWaiting(int n);

  /// No description provided for @urPartlyInvoiced.
  ///
  /// In ja, this message translates to:
  /// **'うち {n}行は請求書と紐付け済み'**
  String urPartlyInvoiced(int n);

  /// No description provided for @urSettledAs.
  ///
  /// In ja, this message translates to:
  /// **'請求書なし：{reason}'**
  String urSettledAs(String reason);

  /// No description provided for @urSettle.
  ///
  /// In ja, this message translates to:
  /// **'請求書なしで完了'**
  String get urSettle;

  /// No description provided for @urReopen.
  ///
  /// In ja, this message translates to:
  /// **'請求書待ちに戻す'**
  String get urReopen;

  /// No description provided for @urSettleQ.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷 #{id} を請求書なしで完了しますか？'**
  String urSettleQ(int id);

  /// No description provided for @urSettleBody.
  ///
  /// In ja, this message translates to:
  /// **'請求書が来ない理由を選んでください。在庫はそのままです（返品した場合は、先に検品画面の「…」から取り消してください）。あとから請求書が来たら「請求書待ちに戻す」で戻せます。'**
  String get urSettleBody;

  /// No description provided for @urSettleNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（「その他」は必須）'**
  String get urSettleNote;

  /// No description provided for @urSettleGo.
  ///
  /// In ja, this message translates to:
  /// **'請求書なしで完了'**
  String get urSettleGo;

  /// No description provided for @urSettled.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷 #{id} を請求書なしで完了しました'**
  String urSettled(int id);

  /// No description provided for @urReopened.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷 #{id} を請求書待ちに戻しました'**
  String urReopened(int id);

  /// No description provided for @urReasonSample.
  ///
  /// In ja, this message translates to:
  /// **'サンプル・見本'**
  String get urReasonSample;

  /// No description provided for @urReasonFree.
  ///
  /// In ja, this message translates to:
  /// **'無償提供'**
  String get urReasonFree;

  /// No description provided for @urReasonSupplierError.
  ///
  /// In ja, this message translates to:
  /// **'先方の誤送付'**
  String get urReasonSupplierError;

  /// No description provided for @urReasonReturned.
  ///
  /// In ja, this message translates to:
  /// **'返品した'**
  String get urReasonReturned;

  /// No description provided for @urReasonOther.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get urReasonOther;

  /// No description provided for @urInvoiceButton.
  ///
  /// In ja, this message translates to:
  /// **'選んだ{n}件の請求書を登録（合計請求書）'**
  String urInvoiceButton(int n);

  /// No description provided for @urInvoiceQ.
  ///
  /// In ja, this message translates to:
  /// **'{n}件を1枚の請求書で紐付けますか？'**
  String urInvoiceQ(int n);

  /// No description provided for @urInvoiceBody.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷 {ids} を、これから選ぶ請求書（合計請求書）1枚と紐付けます。請求書は取込として登録され、支払い・税理士用ファイルに出ます。在庫は増えません。'**
  String urInvoiceBody(String ids);

  /// No description provided for @urInvoiceSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先が混ざっています：{names}。同じ請求書でよいか確認してください。'**
  String urInvoiceSuppliers(String names);

  /// No description provided for @urInvoicePick.
  ///
  /// In ja, this message translates to:
  /// **'請求書を撮る・選ぶ'**
  String get urInvoicePick;

  /// No description provided for @urInvoiced.
  ///
  /// In ja, this message translates to:
  /// **'請求書を取込 #{id} として登録し、{n}件の予定外の入荷と紐付けました（支払い・税理士用ファイルに出ます）'**
  String urInvoiced(int id, int n);

  /// No description provided for @errInvoiceMixedWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'倉庫の違う予定外の入荷は、1枚の請求書でまとめられません。倉庫ごとに分けて登録してください。'**
  String get errInvoiceMixedWarehouses;

  /// No description provided for @errNoInvoiceNote.
  ///
  /// In ja, this message translates to:
  /// **'「その他」を選んだときはメモを入れてください'**
  String get errNoInvoiceNote;

  /// No description provided for @payUnplannedWaiting.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷で請求書待ちが {n}件あります'**
  String payUnplannedWaiting(int n);

  /// No description provided for @payUnplannedWaitingHint.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷 → 請求書待ち で確認できます'**
  String get payUnplannedWaitingHint;

  /// No description provided for @siDoneAndClosed.
  ///
  /// In ja, this message translates to:
  /// **'検品済み {done}行・届いていない（閉じた）{closed}行・検品待ち {open}行'**
  String siDoneAndClosed(int done, int closed, int open);

  /// No description provided for @siWhichClosed.
  ///
  /// In ja, this message translates to:
  /// **'届いていない'**
  String get siWhichClosed;

  /// No description provided for @siCheckedTip.
  ///
  /// In ja, this message translates to:
  /// **'検品済み（チェックを外すと取り消し）'**
  String get siCheckedTip;

  /// No description provided for @siReopenQ.
  ///
  /// In ja, this message translates to:
  /// **'この行を開き直しますか？'**
  String get siReopenQ;

  /// No description provided for @siReopenBody.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」は「届いていない」として閉じています。届いていた場合は開き直すとチェックが入るので、数を確かめて「検品完了」を押してください。'**
  String siReopenBody(String name);

  /// No description provided for @siReopenGo.
  ///
  /// In ja, this message translates to:
  /// **'開き直す'**
  String get siReopenGo;

  /// No description provided for @siReopened.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を開き直しました。数を確かめて「検品完了」を押してください'**
  String siReopened(String name);

  /// No description provided for @siOpenReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取った内容と元のファイル'**
  String get siOpenReading;

  /// No description provided for @featWarehouseMemos.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get featWarehouseMemos;

  /// No description provided for @featWarehouseMemosDesc.
  ///
  /// In ja, this message translates to:
  /// **'倉庫ごとのメモ。書いた日付でカレンダーから見返せて、内容で検索できます'**
  String get featWarehouseMemosDesc;

  /// No description provided for @wmTitle.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get wmTitle;

  /// No description provided for @wmIntro.
  ///
  /// In ja, this message translates to:
  /// **'倉庫ごとにメモを残せます（申し送り・気づいたこと・やること など）。メモは書いた日付でカレンダーに入り、日付を押すとその日のメモが見られます。上の検索では、日付に関係なくメモの内容から探せます。'**
  String get wmIntro;

  /// No description provided for @wmAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'すべての倉庫'**
  String get wmAllWarehouses;

  /// No description provided for @wmSearch.
  ///
  /// In ja, this message translates to:
  /// **'メモの内容・ファイル名を検索（Enter）'**
  String get wmSearch;

  /// No description provided for @wmSearchAllDays.
  ///
  /// In ja, this message translates to:
  /// **'検索中はすべての日付のメモから探しています'**
  String get wmSearchAllDays;

  /// No description provided for @wmWrite.
  ///
  /// In ja, this message translates to:
  /// **'メモを書く'**
  String get wmWrite;

  /// No description provided for @wmEdit.
  ///
  /// In ja, this message translates to:
  /// **'メモを編集する'**
  String get wmEdit;

  /// No description provided for @wmBody.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get wmBody;

  /// No description provided for @wmBodyHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 明日の午前に〇〇商事の入荷あり。棚Bを空けておく'**
  String get wmBodyHint;

  /// No description provided for @wmSaved.
  ///
  /// In ja, this message translates to:
  /// **'メモを残しました'**
  String get wmSaved;

  /// No description provided for @wmChanged.
  ///
  /// In ja, this message translates to:
  /// **'メモを直しました'**
  String get wmChanged;

  /// No description provided for @wmRemoveQ.
  ///
  /// In ja, this message translates to:
  /// **'このメモを消しますか？'**
  String get wmRemoveQ;

  /// No description provided for @wmRemove.
  ///
  /// In ja, this message translates to:
  /// **'消す'**
  String get wmRemove;

  /// No description provided for @wmRemoved.
  ///
  /// In ja, this message translates to:
  /// **'メモを消しました'**
  String get wmRemoved;

  /// No description provided for @wmFound.
  ///
  /// In ja, this message translates to:
  /// **'「{q}」を含むメモ {n}件'**
  String wmFound(String q, int n);

  /// No description provided for @wmMonthList.
  ///
  /// In ja, this message translates to:
  /// **'この月のメモ {n}件（日付順）'**
  String wmMonthList(int n);

  /// No description provided for @wmDayList.
  ///
  /// In ja, this message translates to:
  /// **'{day} のメモ {n}件'**
  String wmDayList(String day, int n);

  /// No description provided for @wmNone.
  ///
  /// In ja, this message translates to:
  /// **'メモはありません'**
  String get wmNone;

  /// No description provided for @wmNoneFound.
  ///
  /// In ja, this message translates to:
  /// **'見つかりませんでした'**
  String get wmNoneFound;

  /// No description provided for @wmUpdated.
  ///
  /// In ja, this message translates to:
  /// **'{at} に {by} が修正'**
  String wmUpdated(String at, String by);

  /// No description provided for @wmErrEmpty.
  ///
  /// In ja, this message translates to:
  /// **'メモを入力してください'**
  String get wmErrEmpty;

  /// No description provided for @wmErrLong.
  ///
  /// In ja, this message translates to:
  /// **'メモは4000文字までです'**
  String get wmErrLong;

  /// No description provided for @wmTabCalendar.
  ///
  /// In ja, this message translates to:
  /// **'カレンダー'**
  String get wmTabCalendar;

  /// No description provided for @wmTabBoard.
  ///
  /// In ja, this message translates to:
  /// **'掲示板'**
  String get wmTabBoard;

  /// No description provided for @wmIntroCalendar.
  ///
  /// In ja, this message translates to:
  /// **'日付を選んで書くメモです（入荷予定・倉庫の予定・その日のアルバイトの人数 など。先の日付も書けます）。メモの一覧はすぐ下に出ます。日付を押すとその日だけに絞れます。'**
  String get wmIntroCalendar;

  /// No description provided for @wmIntroBoard.
  ///
  /// In ja, this message translates to:
  /// **'日付と結び付けない掲示板です（申し送り・共有事項 など）。書いた日時だけが残り、新しい順に並びます。'**
  String get wmIntroBoard;

  /// No description provided for @wmWriteCalendar.
  ///
  /// In ja, this message translates to:
  /// **'カレンダーにメモを書く'**
  String get wmWriteCalendar;

  /// No description provided for @wmWriteBoard.
  ///
  /// In ja, this message translates to:
  /// **'掲示板に書く'**
  String get wmWriteBoard;

  /// No description provided for @wmBodyHintCalendar.
  ///
  /// In ja, this message translates to:
  /// **'例: 〇〇商事 入荷予定（10ケース）／アルバイト3人'**
  String get wmBodyHintCalendar;

  /// No description provided for @wmBodyHintBoard.
  ///
  /// In ja, this message translates to:
  /// **'例: 休憩室の鍵は事務所の棚にあります'**
  String get wmBodyHintBoard;

  /// No description provided for @wmDate.
  ///
  /// In ja, this message translates to:
  /// **'日付: {date}（押して変更）'**
  String wmDate(String date);

  /// No description provided for @wmShowMonth.
  ///
  /// In ja, this message translates to:
  /// **'この月のメモをすべて表示'**
  String get wmShowMonth;

  /// No description provided for @wmBoardList.
  ///
  /// In ja, this message translates to:
  /// **'掲示板のメモ {n}件（新しい順）'**
  String wmBoardList(int n);

  /// No description provided for @wmNoneBoard.
  ///
  /// In ja, this message translates to:
  /// **'掲示板にメモはありません'**
  String get wmNoneBoard;

  /// No description provided for @wmPostedAt.
  ///
  /// In ja, this message translates to:
  /// **'{at} 投稿'**
  String wmPostedAt(String at);

  /// No description provided for @wmAddFiles.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを添付'**
  String get wmAddFiles;

  /// No description provided for @wmFilesAdded.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを {n}件 添付しました'**
  String wmFilesAdded(int n);

  /// No description provided for @wmFilesFailed.
  ///
  /// In ja, this message translates to:
  /// **'{n}件のファイルを添付できませんでした（20MBまで）'**
  String wmFilesFailed(int n);

  /// No description provided for @wmFileView.
  ///
  /// In ja, this message translates to:
  /// **'ブラウザで見る'**
  String get wmFileView;

  /// No description provided for @wmFileDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get wmFileDownload;

  /// No description provided for @wmFileSaved.
  ///
  /// In ja, this message translates to:
  /// **'{name} を保存しました'**
  String wmFileSaved(String name);

  /// No description provided for @wmFileRemoveQ.
  ///
  /// In ja, this message translates to:
  /// **'{name} を消しますか？'**
  String wmFileRemoveQ(String name);

  /// No description provided for @wmErrDate.
  ///
  /// In ja, this message translates to:
  /// **'カレンダーのメモには日付を選んでください'**
  String get wmErrDate;

  /// No description provided for @adjTabProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品から選ぶ'**
  String get adjTabProducts;

  /// No description provided for @adjTabHistory.
  ///
  /// In ja, this message translates to:
  /// **'調整の履歴'**
  String get adjTabHistory;

  /// No description provided for @adjSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'商品名・メーカー・JAN・品番で検索'**
  String get adjSearchHint;

  /// No description provided for @adjAllMakers.
  ///
  /// In ja, this message translates to:
  /// **'すべてのメーカー'**
  String get adjAllMakers;

  /// No description provided for @adjMakerLabel.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get adjMakerLabel;

  /// No description provided for @adjInStockOnly.
  ///
  /// In ja, this message translates to:
  /// **'在庫ありのみ'**
  String get adjInStockOnly;

  /// No description provided for @adjOnHand.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {n}'**
  String adjOnHand(int n);

  /// No description provided for @adjCurrentStock.
  ///
  /// In ja, this message translates to:
  /// **'現在の在庫'**
  String get adjCurrentStock;

  /// No description provided for @adjAfterStock.
  ///
  /// In ja, this message translates to:
  /// **'調整後'**
  String get adjAfterStock;

  /// No description provided for @adjShownCount.
  ///
  /// In ja, this message translates to:
  /// **'{shown} / {total} 件'**
  String adjShownCount(int shown, int total);

  /// No description provided for @adjNoMatch.
  ///
  /// In ja, this message translates to:
  /// **'条件に合う商品がありません'**
  String get adjNoMatch;

  /// No description provided for @adjNoProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーに商品がありません'**
  String get adjNoProducts;

  /// No description provided for @adjTapHint.
  ///
  /// In ja, this message translates to:
  /// **'商品を押すと、その商品の在庫を調整できます'**
  String get adjTapHint;

  /// No description provided for @adjOtherJan.
  ///
  /// In ja, this message translates to:
  /// **'JANで入力'**
  String get adjOtherJan;

  /// No description provided for @adjHistoryTapHint.
  ///
  /// In ja, this message translates to:
  /// **'履歴を押すと、同じ商品をもう一度調整できます'**
  String get adjHistoryTapHint;

  /// No description provided for @adjClearFilters.
  ///
  /// In ja, this message translates to:
  /// **'絞り込みを解除'**
  String get adjClearFilters;

  /// No description provided for @featOutboundFile.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細の取込'**
  String get featOutboundFile;

  /// No description provided for @featOutboundFileDesc.
  ///
  /// In ja, this message translates to:
  /// **'いつもの出荷明細（Excel・CSV）を読み込み、JANで照合して在庫から出庫'**
  String get featOutboundFileDesc;

  /// No description provided for @featOutboundCalendar.
  ///
  /// In ja, this message translates to:
  /// **'出庫カレンダー'**
  String get featOutboundCalendar;

  /// No description provided for @featOutboundCalendarDesc.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細の取込・在庫外出荷で出した日ごとの記録とファイル（倉庫から見た出庫）'**
  String get featOutboundCalendarDesc;

  /// No description provided for @ofTitle.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細の取込'**
  String get ofTitle;

  /// No description provided for @ofTabImport.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細の取込'**
  String get ofTabImport;

  /// No description provided for @ofTabCalendar.
  ///
  /// In ja, this message translates to:
  /// **'出庫カレンダー'**
  String get ofTabCalendar;

  /// No description provided for @ofIntro.
  ///
  /// In ja, this message translates to:
  /// **'いつも使っている出荷明細（品目・数量・単価の一覧。明细シートなど）を、Excel・CSVのまま読み込みます。見出しの言語は問いません。JANを最優先に商品を探し、JANがない行は品番とメーカーで探します。箱ごとの中身・重量・サイズを書いたパッキングリストとは別のものです。（Excel・CSVのほか、PDF・画像もAIが読み取ります）'**
  String get ofIntro;

  /// No description provided for @ofPick.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選ぶ'**
  String get ofPick;

  /// No description provided for @ofPickAgain.
  ///
  /// In ja, this message translates to:
  /// **'別のファイルを選ぶ'**
  String get ofPickAgain;

  /// No description provided for @ofReadFailed.
  ///
  /// In ja, this message translates to:
  /// **'このファイルは読み込めません（.xlsx / .csv）'**
  String get ofReadFailed;

  /// No description provided for @ofSheet.
  ///
  /// In ja, this message translates to:
  /// **'シート'**
  String get ofSheet;

  /// No description provided for @ofHeaderRow.
  ///
  /// In ja, this message translates to:
  /// **'見出し: {n}行目'**
  String ofHeaderRow(int n);

  /// No description provided for @ofColumns.
  ///
  /// In ja, this message translates to:
  /// **'列の割り当て'**
  String get ofColumns;

  /// No description provided for @ofColumnsHint.
  ///
  /// In ja, this message translates to:
  /// **'A, B, C… は読み込んだExcelの列の位置です。「JAN=G: ジャパンコード」は「G列（見出し：ジャパンコード）をJANとして読む」という意味です。割り当てた列はこのシステムの項目（JAN・数量・単価…）として使われ、割り当てていない列も各行の元の内容として一緒に記録されます（元のファイルもそのまま保存）。違うときは選び直してください。'**
  String get ofColumnsHint;

  /// No description provided for @ofColNone.
  ///
  /// In ja, this message translates to:
  /// **'（使わない）'**
  String get ofColNone;

  /// No description provided for @ofRoleJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN'**
  String get ofRoleJan;

  /// No description provided for @ofRoleQuantity.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get ofRoleQuantity;

  /// No description provided for @ofRoleCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get ofRoleCode;

  /// No description provided for @ofRoleMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get ofRoleMaker;

  /// No description provided for @ofRoleName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get ofRoleName;

  /// No description provided for @ofRoleSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get ofRoleSupplier;

  /// No description provided for @ofRoleUnitPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価（税抜）'**
  String get ofRoleUnitPrice;

  /// No description provided for @ofRoleUnitPriceTax.
  ///
  /// In ja, this message translates to:
  /// **'単価（税込）'**
  String get ofRoleUnitPriceTax;

  /// No description provided for @ofRoleListPrice.
  ///
  /// In ja, this message translates to:
  /// **'定価'**
  String get ofRoleListPrice;

  /// No description provided for @ofRoleAmount.
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get ofRoleAmount;

  /// No description provided for @ofRoleTaxRate.
  ///
  /// In ja, this message translates to:
  /// **'税率'**
  String get ofRoleTaxRate;

  /// No description provided for @ofRoleOrderNumber.
  ///
  /// In ja, this message translates to:
  /// **'注番'**
  String get ofRoleOrderNumber;

  /// No description provided for @ofRoleArrival.
  ///
  /// In ja, this message translates to:
  /// **'到着日'**
  String get ofRoleArrival;

  /// No description provided for @ofRoleOrderDate.
  ///
  /// In ja, this message translates to:
  /// **'発注日'**
  String get ofRoleOrderDate;

  /// No description provided for @ofJanGuessed.
  ///
  /// In ja, this message translates to:
  /// **'JANの列は中身（8桁・13桁の数字）から見つけました'**
  String get ofJanGuessed;

  /// No description provided for @ofNotUsable.
  ///
  /// In ja, this message translates to:
  /// **'このシートには、数量と、JANまたは品番の列が見つかりません。列の割り当てを確認するか、別のシートを選んでください。'**
  String get ofNotUsable;

  /// No description provided for @ofShippedOn.
  ///
  /// In ja, this message translates to:
  /// **'出庫日'**
  String get ofShippedOn;

  /// No description provided for @ofDestination.
  ///
  /// In ja, this message translates to:
  /// **'出荷先（任意）'**
  String get ofDestination;

  /// No description provided for @ofNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get ofNote;

  /// No description provided for @ofMatching.
  ///
  /// In ja, this message translates to:
  /// **'商品を照合しています…'**
  String get ofMatching;

  /// No description provided for @ofStOk.
  ///
  /// In ja, this message translates to:
  /// **'出庫できる'**
  String get ofStOk;

  /// No description provided for @ofStShort.
  ///
  /// In ja, this message translates to:
  /// **'在庫不足'**
  String get ofStShort;

  /// No description provided for @ofStUnknownJan.
  ///
  /// In ja, this message translates to:
  /// **'未登録のJAN'**
  String get ofStUnknownJan;

  /// No description provided for @ofStNoJan.
  ///
  /// In ja, this message translates to:
  /// **'JANなし'**
  String get ofStNoJan;

  /// No description provided for @ofStSeveral.
  ///
  /// In ja, this message translates to:
  /// **'候補が複数'**
  String get ofStSeveral;

  /// No description provided for @ofStNoQty.
  ///
  /// In ja, this message translates to:
  /// **'数量なし'**
  String get ofStNoQty;

  /// No description provided for @ofActShip.
  ///
  /// In ja, this message translates to:
  /// **'出庫する'**
  String get ofActShip;

  /// No description provided for @ofActRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録のみ'**
  String get ofActRecord;

  /// No description provided for @ofActSkip.
  ///
  /// In ja, this message translates to:
  /// **'除外'**
  String get ofActSkip;

  /// No description provided for @ofColRow.
  ///
  /// In ja, this message translates to:
  /// **'行'**
  String get ofColRow;

  /// No description provided for @ofColStatus.
  ///
  /// In ja, this message translates to:
  /// **'状態'**
  String get ofColStatus;

  /// No description provided for @ofColAction.
  ///
  /// In ja, this message translates to:
  /// **'対応'**
  String get ofColAction;

  /// No description provided for @ofColProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品（ライブラリー）'**
  String get ofColProduct;

  /// No description provided for @ofColStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get ofColStock;

  /// No description provided for @ofColShip.
  ///
  /// In ja, this message translates to:
  /// **'出庫数'**
  String get ofColShip;

  /// No description provided for @ofColShort.
  ///
  /// In ja, this message translates to:
  /// **'不足'**
  String get ofColShort;

  /// No description provided for @ofColPriceEx.
  ///
  /// In ja, this message translates to:
  /// **'税抜'**
  String get ofColPriceEx;

  /// No description provided for @ofColPriceTax.
  ///
  /// In ja, this message translates to:
  /// **'税込'**
  String get ofColPriceTax;

  /// No description provided for @ofColLastPrice.
  ///
  /// In ja, this message translates to:
  /// **'前回の仕入れ値'**
  String get ofColLastPrice;

  /// No description provided for @ofColWeight.
  ///
  /// In ja, this message translates to:
  /// **'総重量'**
  String get ofColWeight;

  /// No description provided for @ofPickProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品を選ぶ'**
  String get ofPickProduct;

  /// No description provided for @ofPickProductTitle.
  ///
  /// In ja, this message translates to:
  /// **'{row}行目の商品を選ぶ'**
  String ofPickProductTitle(int row);

  /// No description provided for @ofPickSearch.
  ///
  /// In ja, this message translates to:
  /// **'商品名・メーカー・JAN・品番で検索'**
  String get ofPickSearch;

  /// No description provided for @ofMatchedJan.
  ///
  /// In ja, this message translates to:
  /// **'JANで照合'**
  String get ofMatchedJan;

  /// No description provided for @ofMatchedBarcode.
  ///
  /// In ja, this message translates to:
  /// **'別のバーコードで照合'**
  String get ofMatchedBarcode;

  /// No description provided for @ofMatchedCode.
  ///
  /// In ja, this message translates to:
  /// **'品番で照合'**
  String get ofMatchedCode;

  /// No description provided for @ofMatchedPicked.
  ///
  /// In ja, this message translates to:
  /// **'手で選んだ商品'**
  String get ofMatchedPicked;

  /// No description provided for @ofFilterAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて {n}'**
  String ofFilterAll(int n);

  /// No description provided for @ofSummary.
  ///
  /// In ja, this message translates to:
  /// **'{rows}行 · 出庫 {ship}行 · 照合できない {record}行 · 除外 {skip}行'**
  String ofSummary(int rows, int ship, int record, int skip);

  /// No description provided for @ofSummaryShip.
  ///
  /// In ja, this message translates to:
  /// **'在庫から出せる数 {n}個'**
  String ofSummaryShip(int n);

  /// No description provided for @ofSummaryShort.
  ///
  /// In ja, this message translates to:
  /// **'不足 {n}個（{rows}行）'**
  String ofSummaryShort(int n, int rows);

  /// No description provided for @ofSummaryAmount.
  ///
  /// In ja, this message translates to:
  /// **'合計 {amount}'**
  String ofSummaryAmount(String amount);

  /// No description provided for @ofSummaryWeight.
  ///
  /// In ja, this message translates to:
  /// **'総重量 {kg} kg'**
  String ofSummaryWeight(String kg);

  /// No description provided for @ofPost.
  ///
  /// In ja, this message translates to:
  /// **'出庫する'**
  String get ofPost;

  /// No description provided for @ofPostConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'この内容で出庫しますか？'**
  String get ofPostConfirmTitle;

  /// No description provided for @ofPostConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'{ship}行・{n}個を在庫から減らします。照合できない {record}行は在庫を動かさず明細に残ります。除外 {skip}行。'**
  String ofPostConfirmBody(int ship, int n, int record, int skip);

  /// No description provided for @ofPostShortWarn.
  ///
  /// In ja, this message translates to:
  /// **'在庫不足の{rows}行は、在庫にある分だけ出庫し、足りない{n}個を不足として記録します。'**
  String ofPostShortWarn(int rows, int n);

  /// No description provided for @ofPostDone.
  ///
  /// In ja, this message translates to:
  /// **'出庫しました（{n}個）'**
  String ofPostDone(int n);

  /// No description provided for @ofDuplicateQ.
  ///
  /// In ja, this message translates to:
  /// **'同じファイルはすでに出庫済みです。もう一度出庫しますか？'**
  String get ofDuplicateQ;

  /// No description provided for @ofDuplicateAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度出庫する'**
  String get ofDuplicateAgain;

  /// No description provided for @ofUploading.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを保存しています…'**
  String get ofUploading;

  /// No description provided for @ofHelpTitle.
  ///
  /// In ja, this message translates to:
  /// **'JANがない行・在庫と合わない行の扱い'**
  String get ofHelpTitle;

  /// No description provided for @ofHelpNoJan.
  ///
  /// In ja, this message translates to:
  /// **'JANがない行：品番（とメーカー）で、商品ライブラリー・仕入先の品番・価格台帳から探します。見つからなければ「商品を選ぶ」で選んでください。選ばない行は在庫から出さず、全数が不足（入荷が必要）になります。'**
  String get ofHelpNoJan;

  /// No description provided for @ofHelpUnknown.
  ///
  /// In ja, this message translates to:
  /// **'未登録のJAN：商品ライブラリーにない商品なので在庫から出せず、全数が不足（入荷が必要）になります。入荷の前に商品ライブラリーへ登録してください。'**
  String get ofHelpUnknown;

  /// No description provided for @ofHelpShort.
  ///
  /// In ja, this message translates to:
  /// **'在庫不足：在庫にある分だけ出庫し、足りない数を不足として記録します（在庫はマイナスになりません）。不足分は入荷や在庫調整で合わせてください。'**
  String get ofHelpShort;

  /// No description provided for @ofHelpSeveral.
  ///
  /// In ja, this message translates to:
  /// **'候補が複数：同じ品番の商品がいくつかあります。正しい商品を選んでください。'**
  String get ofHelpSeveral;

  /// No description provided for @ofCalEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この月の出庫はありません'**
  String get ofCalEmpty;

  /// No description provided for @ofCalMonthAll.
  ///
  /// In ja, this message translates to:
  /// **'この月の出庫をすべて表示'**
  String get ofCalMonthAll;

  /// No description provided for @ofCardLines.
  ///
  /// In ja, this message translates to:
  /// **'{lines}行 · 出庫 {n}個'**
  String ofCardLines(int lines, int n);

  /// No description provided for @ofCardShort.
  ///
  /// In ja, this message translates to:
  /// **'不足 {n}個'**
  String ofCardShort(int n);

  /// No description provided for @ofUndone.
  ///
  /// In ja, this message translates to:
  /// **'取り消し済み'**
  String get ofUndone;

  /// No description provided for @ofDetailTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫の詳細'**
  String get ofDetailTitle;

  /// No description provided for @ofOpenFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを開く'**
  String get ofOpenFile;

  /// No description provided for @ofDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get ofDownload;

  /// No description provided for @ofFileSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました: {name}'**
  String ofFileSaved(String name);

  /// No description provided for @ofNoFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルは保存されていません'**
  String get ofNoFile;

  /// No description provided for @ofUndo.
  ///
  /// In ja, this message translates to:
  /// **'出庫を取り消す'**
  String get ofUndo;

  /// No description provided for @ofUndoQ.
  ///
  /// In ja, this message translates to:
  /// **'この出庫を取り消しますか？'**
  String get ofUndoQ;

  /// No description provided for @ofUndoBody.
  ///
  /// In ja, this message translates to:
  /// **'出庫した{n}個を在庫に戻します。ファイルと記録は残ります。'**
  String ofUndoBody(int n);

  /// No description provided for @ofUndoDone.
  ///
  /// In ja, this message translates to:
  /// **'取り消しました（{n}個を在庫に戻しました）'**
  String ofUndoDone(int n);

  /// No description provided for @ofBy.
  ///
  /// In ja, this message translates to:
  /// **'{name} · {at}'**
  String ofBy(String name, String at);

  /// No description provided for @ofErrDuplicate.
  ///
  /// In ja, this message translates to:
  /// **'同じファイルはすでに出庫済みです'**
  String get ofErrDuplicate;

  /// No description provided for @ofErrNoLines.
  ///
  /// In ja, this message translates to:
  /// **'出庫する行がありません'**
  String get ofErrNoLines;

  /// No description provided for @ofErrUndone.
  ///
  /// In ja, this message translates to:
  /// **'この出庫はすでに取り消されています'**
  String get ofErrUndone;

  /// No description provided for @ofEmptyDay.
  ///
  /// In ja, this message translates to:
  /// **'この日の出庫はありません'**
  String get ofEmptyDay;

  /// No description provided for @ppTitle.
  ///
  /// In ja, this message translates to:
  /// **'仕入れ値の推移'**
  String get ppTitle;

  /// No description provided for @ppMonthlyAvg.
  ///
  /// In ja, this message translates to:
  /// **'月平均（全仕入先）'**
  String get ppMonthlyAvg;

  /// No description provided for @ppOutbound.
  ///
  /// In ja, this message translates to:
  /// **'出荷リストの単価'**
  String get ppOutbound;

  /// No description provided for @ppOthers.
  ///
  /// In ja, this message translates to:
  /// **'その他の仕入先'**
  String get ppOthers;

  /// No description provided for @ppEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ仕入れ値の記録がありません。取込ファイルの単価や、手で記録した仕入れ値がここに並びます。'**
  String get ppEmpty;

  /// No description provided for @ppRecord.
  ///
  /// In ja, this message translates to:
  /// **'仕入れ値を記録'**
  String get ppRecord;

  /// No description provided for @ppBySupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごと'**
  String get ppBySupplier;

  /// No description provided for @ppSupplierRow.
  ///
  /// In ja, this message translates to:
  /// **'最新 {last}（{day}） · 平均 {avg} · {n}回'**
  String ppSupplierRow(String last, String day, String avg, int n);

  /// No description provided for @ppMonthly.
  ///
  /// In ja, this message translates to:
  /// **'月ごとの平均'**
  String get ppMonthly;

  /// No description provided for @ppMonthRow.
  ///
  /// In ja, this message translates to:
  /// **'平均 {avg}（{min}〜{max}） · {qty}個'**
  String ppMonthRow(String avg, String min, String max, int qty);

  /// No description provided for @ppHistory.
  ///
  /// In ja, this message translates to:
  /// **'記録'**
  String get ppHistory;

  /// No description provided for @ppSourceReceipt.
  ///
  /// In ja, this message translates to:
  /// **'取込'**
  String get ppSourceReceipt;

  /// No description provided for @ppSourceManual.
  ///
  /// In ja, this message translates to:
  /// **'手で記録'**
  String get ppSourceManual;

  /// No description provided for @ppSourceOutbound.
  ///
  /// In ja, this message translates to:
  /// **'出荷リスト'**
  String get ppSourceOutbound;

  /// No description provided for @ppTaxNote.
  ///
  /// In ja, this message translates to:
  /// **'金額は税抜です（括弧内は税込）'**
  String get ppTaxNote;

  /// No description provided for @ppNoSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先なし'**
  String get ppNoSupplier;

  /// No description provided for @ppSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get ppSupplier;

  /// No description provided for @ppSupplierOther.
  ///
  /// In ja, this message translates to:
  /// **'その他（名前を入力）'**
  String get ppSupplierOther;

  /// No description provided for @ppSupplierName.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の名前'**
  String get ppSupplierName;

  /// No description provided for @ppPriceEx.
  ///
  /// In ja, this message translates to:
  /// **'単価（税抜）'**
  String get ppPriceEx;

  /// No description provided for @ppTaxRate.
  ///
  /// In ja, this message translates to:
  /// **'税率（%）'**
  String get ppTaxRate;

  /// No description provided for @ppQty.
  ///
  /// In ja, this message translates to:
  /// **'数量（任意）'**
  String get ppQty;

  /// No description provided for @ppDate.
  ///
  /// In ja, this message translates to:
  /// **'仕入れ日'**
  String get ppDate;

  /// No description provided for @ppNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get ppNote;

  /// No description provided for @ppSave.
  ///
  /// In ja, this message translates to:
  /// **'記録する'**
  String get ppSave;

  /// No description provided for @ppSaved.
  ///
  /// In ja, this message translates to:
  /// **'仕入れ値を記録しました'**
  String get ppSaved;

  /// No description provided for @ppWithdraw.
  ///
  /// In ja, this message translates to:
  /// **'この記録を取り消す'**
  String get ppWithdraw;

  /// No description provided for @ppWithdrawn.
  ///
  /// In ja, this message translates to:
  /// **'記録を取り消しました'**
  String get ppWithdrawn;

  /// No description provided for @ppErrPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価を入れてください'**
  String get ppErrPrice;

  /// No description provided for @ppErrSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を選ぶか名前を入れてください'**
  String get ppErrSupplier;

  /// No description provided for @ppMore.
  ///
  /// In ja, this message translates to:
  /// **'ほか {n}件'**
  String ppMore(int n);

  /// No description provided for @plShippingSaved.
  ///
  /// In ja, this message translates to:
  /// **'出荷用の書式も保存しました'**
  String get plShippingSaved;

  /// No description provided for @featProxyShipment.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷'**
  String get featProxyShipment;

  /// No description provided for @featProxyShipmentDesc.
  ///
  /// In ja, this message translates to:
  /// **'直送・出荷代行など、自社の在庫を通さない出荷を記録だけ残す'**
  String get featProxyShipmentDesc;

  /// No description provided for @prTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷'**
  String get prTitle;

  /// No description provided for @prTabRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録する'**
  String get prTabRecord;

  /// No description provided for @prTabList.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷の記録'**
  String get prTabList;

  /// No description provided for @prPrincipal.
  ///
  /// In ja, this message translates to:
  /// **'委託先（出荷する他社・任意）'**
  String get prPrincipal;

  /// No description provided for @prAddRow.
  ///
  /// In ja, this message translates to:
  /// **'行を追加'**
  String get prAddRow;

  /// No description provided for @prAddRowTitle.
  ///
  /// In ja, this message translates to:
  /// **'代理出荷の行を追加'**
  String get prAddRowTitle;

  /// No description provided for @prName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get prName;

  /// No description provided for @prRemoveRow.
  ///
  /// In ja, this message translates to:
  /// **'この行を消す'**
  String get prRemoveRow;

  /// No description provided for @prManual.
  ///
  /// In ja, this message translates to:
  /// **'手入力'**
  String get prManual;

  /// No description provided for @prStInLibrary.
  ///
  /// In ja, this message translates to:
  /// **'ライブラリーにあり'**
  String get prStInLibrary;

  /// No description provided for @prStNotInLibrary.
  ///
  /// In ja, this message translates to:
  /// **'ライブラリーにない'**
  String get prStNotInLibrary;

  /// No description provided for @prSummary.
  ///
  /// In ja, this message translates to:
  /// **'{rows}行 · 記録 {record}行 · 除外 {skip}行 · 数量 {qty}'**
  String prSummary(int rows, int record, int skip, int qty);

  /// No description provided for @prPost.
  ///
  /// In ja, this message translates to:
  /// **'記録する'**
  String get prPost;

  /// No description provided for @prPostConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷として記録しますか？'**
  String get prPostConfirmTitle;

  /// No description provided for @prPostConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'{record}行（数量 {qty}）を記録します。在庫は動きません。'**
  String prPostConfirmBody(int record, int qty);

  /// No description provided for @prPostDone.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷を記録しました（{n}行）'**
  String prPostDone(int n);

  /// No description provided for @prBadge.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷'**
  String get prBadge;

  /// No description provided for @prUndo.
  ///
  /// In ja, this message translates to:
  /// **'記録を取り消す'**
  String get prUndo;

  /// No description provided for @prUndoQ.
  ///
  /// In ja, this message translates to:
  /// **'この在庫外出荷の記録を取り消しますか？'**
  String get prUndoQ;

  /// No description provided for @prUndoBody.
  ///
  /// In ja, this message translates to:
  /// **'在庫は動きません。記録とファイルは「取り消し済み」として残ります。'**
  String get prUndoBody;

  /// No description provided for @prUndoDone.
  ///
  /// In ja, this message translates to:
  /// **'記録を取り消しました'**
  String get prUndoDone;

  /// No description provided for @prCardLines.
  ///
  /// In ja, this message translates to:
  /// **'{lines}行 · 数量 {n}'**
  String prCardLines(int lines, int n);

  /// No description provided for @prPrincipalLabel.
  ///
  /// In ja, this message translates to:
  /// **'委託先: {name}'**
  String prPrincipalLabel(String name);

  /// No description provided for @prErrQty.
  ///
  /// In ja, this message translates to:
  /// **'数量を入れてください'**
  String get prErrQty;

  /// No description provided for @prErrWhat.
  ///
  /// In ja, this message translates to:
  /// **'商品名・JAN・品番のどれかを入れてください'**
  String get prErrWhat;

  /// No description provided for @ofCalKindAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get ofCalKindAll;

  /// No description provided for @ofCalKindStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫から出庫'**
  String get ofCalKindStock;

  /// No description provided for @ofCalKindProxy.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷'**
  String get ofCalKindProxy;

  /// No description provided for @sdcSecBasic.
  ///
  /// In ja, this message translates to:
  /// **'会社・担当者'**
  String get sdcSecBasic;

  /// No description provided for @sdcSecAddress.
  ///
  /// In ja, this message translates to:
  /// **'住所'**
  String get sdcSecAddress;

  /// No description provided for @sdcSecContact.
  ///
  /// In ja, this message translates to:
  /// **'連絡先'**
  String get sdcSecContact;

  /// No description provided for @sdcSecExport.
  ///
  /// In ja, this message translates to:
  /// **'輸出の情報'**
  String get sdcSecExport;

  /// No description provided for @sdcSecNotify.
  ///
  /// In ja, this message translates to:
  /// **'通知先（Notify Party）'**
  String get sdcSecNotify;

  /// No description provided for @sdcSecForwarder.
  ///
  /// In ja, this message translates to:
  /// **'フォワーダー（通関業者）'**
  String get sdcSecForwarder;

  /// No description provided for @sdcNameEn.
  ///
  /// In ja, this message translates to:
  /// **'会社名（英語表記）'**
  String get sdcNameEn;

  /// No description provided for @sdcAddressEn.
  ///
  /// In ja, this message translates to:
  /// **'住所（英語表記・インボイス用）'**
  String get sdcAddressEn;

  /// No description provided for @sdcPhoneMain.
  ///
  /// In ja, this message translates to:
  /// **'電話番号（代表）'**
  String get sdcPhoneMain;

  /// No description provided for @sdcPhoneLabel.
  ///
  /// In ja, this message translates to:
  /// **'種類（携帯・倉庫など）'**
  String get sdcPhoneLabel;

  /// No description provided for @sdcPhoneNumber.
  ///
  /// In ja, this message translates to:
  /// **'電話番号'**
  String get sdcPhoneNumber;

  /// No description provided for @sdcPhoneAdd.
  ///
  /// In ja, this message translates to:
  /// **'電話番号を追加'**
  String get sdcPhoneAdd;

  /// No description provided for @sdcPhoneRemove.
  ///
  /// In ja, this message translates to:
  /// **'この番号を消す'**
  String get sdcPhoneRemove;

  /// No description provided for @sdcTaxKind.
  ///
  /// In ja, this message translates to:
  /// **'税番号の種類'**
  String get sdcTaxKind;

  /// No description provided for @sdcTaxKindHint.
  ///
  /// In ja, this message translates to:
  /// **'統一社会信用コード・VAT・EORI など'**
  String get sdcTaxKindHint;

  /// No description provided for @sdcTaxId.
  ///
  /// In ja, this message translates to:
  /// **'税番号'**
  String get sdcTaxId;

  /// No description provided for @sdcPort.
  ///
  /// In ja, this message translates to:
  /// **'仕向け港・空港'**
  String get sdcPort;

  /// No description provided for @sdcIncoterms.
  ///
  /// In ja, this message translates to:
  /// **'貿易条件（FOB・CIF など）'**
  String get sdcIncoterms;

  /// No description provided for @sdcTransport.
  ///
  /// In ja, this message translates to:
  /// **'輸送方法'**
  String get sdcTransport;

  /// No description provided for @sdcTrSea.
  ///
  /// In ja, this message translates to:
  /// **'海上'**
  String get sdcTrSea;

  /// No description provided for @sdcTrAir.
  ///
  /// In ja, this message translates to:
  /// **'航空'**
  String get sdcTrAir;

  /// No description provided for @sdcTrCourier.
  ///
  /// In ja, this message translates to:
  /// **'国際宅配（EMS など）'**
  String get sdcTrCourier;

  /// No description provided for @sdcTrTruck.
  ///
  /// In ja, this message translates to:
  /// **'トラック'**
  String get sdcTrTruck;

  /// No description provided for @sdcTrOther.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get sdcTrOther;

  /// No description provided for @sdcNotifySame.
  ///
  /// In ja, this message translates to:
  /// **'通知先は荷受人（この会社）と同じ'**
  String get sdcNotifySame;

  /// No description provided for @sdcNotifyName.
  ///
  /// In ja, this message translates to:
  /// **'通知先の会社名'**
  String get sdcNotifyName;

  /// No description provided for @sdcNotifyAddress.
  ///
  /// In ja, this message translates to:
  /// **'通知先の住所'**
  String get sdcNotifyAddress;

  /// No description provided for @sdcNotifyContact.
  ///
  /// In ja, this message translates to:
  /// **'通知先の担当者'**
  String get sdcNotifyContact;

  /// No description provided for @sdcNotifyPhone.
  ///
  /// In ja, this message translates to:
  /// **'通知先の電話番号'**
  String get sdcNotifyPhone;

  /// No description provided for @sdcFwdName.
  ///
  /// In ja, this message translates to:
  /// **'フォワーダー名'**
  String get sdcFwdName;

  /// No description provided for @sdcFwdContact.
  ///
  /// In ja, this message translates to:
  /// **'フォワーダーの担当者'**
  String get sdcFwdContact;

  /// No description provided for @sdcFwdPhone.
  ///
  /// In ja, this message translates to:
  /// **'フォワーダーの電話番号'**
  String get sdcFwdPhone;

  /// No description provided for @sdcFwdEmail.
  ///
  /// In ja, this message translates to:
  /// **'フォワーダーのメール'**
  String get sdcFwdEmail;

  /// No description provided for @sdcDocuments.
  ///
  /// In ja, this message translates to:
  /// **'必要書類のメモ'**
  String get sdcDocuments;

  /// No description provided for @sdcDocumentsHint.
  ///
  /// In ja, this message translates to:
  /// **'インボイス・パッキングリスト・原産地証明 など'**
  String get sdcDocumentsHint;

  /// No description provided for @sdcCopy.
  ///
  /// In ja, this message translates to:
  /// **'カードの内容をコピー'**
  String get sdcCopy;

  /// No description provided for @sdcCopied.
  ///
  /// In ja, this message translates to:
  /// **'カードの内容をコピーしました'**
  String get sdcCopied;

  /// No description provided for @sdcSearch.
  ///
  /// In ja, this message translates to:
  /// **'会社名・住所・電話・税番号などで検索'**
  String get sdcSearch;

  /// No description provided for @sdcExportTag.
  ///
  /// In ja, this message translates to:
  /// **'輸出'**
  String get sdcExportTag;

  /// No description provided for @ofPickCard.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードを選ぶ'**
  String get ofPickCard;

  /// No description provided for @ofCardChosen.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カード: {name}'**
  String ofCardChosen(String name);

  /// No description provided for @ofCardClear.
  ///
  /// In ja, this message translates to:
  /// **'カードを外す'**
  String get ofCardClear;

  /// No description provided for @ofCardNone.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードがまだありません。「出荷先カード」で作れます。'**
  String get ofCardNone;

  /// No description provided for @ofShipTo.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カード（出庫したときの内容）'**
  String get ofShipTo;

  /// No description provided for @ofShipToChange.
  ///
  /// In ja, this message translates to:
  /// **'カードを選び直す'**
  String get ofShipToChange;

  /// No description provided for @ofShipToSet.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードを付けました'**
  String get ofShipToSet;

  /// No description provided for @featOutboundHub.
  ///
  /// In ja, this message translates to:
  /// **'出荷手配'**
  String get featOutboundHub;

  /// No description provided for @featOutboundHubDesc.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細の取込・在庫外出荷・出荷先カード・出荷指示と梱包・出荷の提案を1か所で'**
  String get featOutboundHubDesc;

  /// No description provided for @obHubFile.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細の取込'**
  String get obHubFile;

  /// No description provided for @obHubProxy.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷'**
  String get obHubProxy;

  /// No description provided for @obHubCalendar.
  ///
  /// In ja, this message translates to:
  /// **'出庫カレンダー'**
  String get obHubCalendar;

  /// No description provided for @obHubCards.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カード'**
  String get obHubCards;

  /// No description provided for @obHubPacking.
  ///
  /// In ja, this message translates to:
  /// **'出荷指示・梱包'**
  String get obHubPacking;

  /// No description provided for @obHubProposal.
  ///
  /// In ja, this message translates to:
  /// **'出荷の提案'**
  String get obHubProposal;

  /// No description provided for @groupShipping.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get groupShipping;

  /// No description provided for @woStockBanner.
  ///
  /// In ja, this message translates to:
  /// **'ここで作業を「完了にする」と在庫が変わります（部材が減り、セット品が増えます）。セット組みをしないときは操作しないでください。'**
  String get woStockBanner;

  /// No description provided for @woStartQ.
  ///
  /// In ja, this message translates to:
  /// **'作業を開始しますか？'**
  String get woStartQ;

  /// No description provided for @woStartBody.
  ///
  /// In ja, this message translates to:
  /// **'まだ在庫は変わりません。「完了にする」を押したときに、部材の在庫が減り、セット品の在庫が増えます。'**
  String get woStartBody;

  /// No description provided for @woCompleteWarnTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫が変わります'**
  String get woCompleteWarnTitle;

  /// No description provided for @woCompleteWarnBody.
  ///
  /// In ja, this message translates to:
  /// **'「{warehouse}」の在庫を次のとおり変更します。あとで戻すには在庫調整が必要です。'**
  String woCompleteWarnBody(String warehouse);

  /// No description provided for @woCompleteOut.
  ///
  /// In ja, this message translates to:
  /// **'減る（部材）'**
  String get woCompleteOut;

  /// No description provided for @woCompleteIn.
  ///
  /// In ja, this message translates to:
  /// **'増える（セット品）'**
  String get woCompleteIn;

  /// No description provided for @woCompleteAck.
  ///
  /// In ja, this message translates to:
  /// **'在庫が変わることを確認しました'**
  String get woCompleteAck;

  /// No description provided for @woCompleteGo.
  ///
  /// In ja, this message translates to:
  /// **'在庫を変更して完了'**
  String get woCompleteGo;

  /// No description provided for @ofModePlan.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定として登録'**
  String get ofModePlan;

  /// No description provided for @ofModeNow.
  ///
  /// In ja, this message translates to:
  /// **'今すぐ出庫'**
  String get ofModeNow;

  /// No description provided for @ofModePlanHint.
  ///
  /// In ja, this message translates to:
  /// **'在庫はまだ動きません。出庫予定日に出庫カレンダーへ載り、倉庫が「出庫を確定」したときに在庫が減ります。'**
  String get ofModePlanHint;

  /// No description provided for @ofPlannedOn.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日'**
  String get ofPlannedOn;

  /// No description provided for @ofPostPlan.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定を登録'**
  String get ofPostPlan;

  /// No description provided for @ofPlanConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'{rows}行（数量 {qty}）を {day} の出庫予定として登録します。在庫はまだ動きません。'**
  String ofPlanConfirmBody(int rows, int qty, String day);

  /// No description provided for @ofPlanDone.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定を登録しました（{day}）'**
  String ofPlanDone(String day);

  /// No description provided for @ofPlanned.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定'**
  String get ofPlanned;

  /// No description provided for @ofPlannedFor.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定 {day}'**
  String ofPlannedFor(String day);

  /// No description provided for @ofCalKindPlanned.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定'**
  String get ofCalKindPlanned;

  /// No description provided for @ofConfirm.
  ///
  /// In ja, this message translates to:
  /// **'出庫した（在庫から引く）'**
  String get ofConfirm;

  /// No description provided for @ofConfirmQ.
  ///
  /// In ja, this message translates to:
  /// **'実際に倉庫から出しましたか？'**
  String get ofConfirmQ;

  /// No description provided for @ofConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'荷物が実際に倉庫を出たあとに押してください。{ship}行（数量 {qty}）を在庫から減らします。在庫が足りない分は不足として記録します。出庫予定日を決めるだけなら「出庫予定日を決める」を使います。'**
  String ofConfirmBody(int ship, int qty);

  /// No description provided for @ofConfirmDay.
  ///
  /// In ja, this message translates to:
  /// **'実際に出した日'**
  String get ofConfirmDay;

  /// No description provided for @ofConfirmDone.
  ///
  /// In ja, this message translates to:
  /// **'出庫済みにしました（{n}個を在庫から減らしました）'**
  String ofConfirmDone(int n);

  /// No description provided for @ofReschedule.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日を変える'**
  String get ofReschedule;

  /// No description provided for @ofRescheduled.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日を {day} にしました（まだ出庫済みではありません）'**
  String ofRescheduled(String day);

  /// No description provided for @ofPlanCancel.
  ///
  /// In ja, this message translates to:
  /// **'予定を取り消す'**
  String get ofPlanCancel;

  /// No description provided for @ofPlanCancelQ.
  ///
  /// In ja, this message translates to:
  /// **'この出庫予定を取り消しますか？'**
  String get ofPlanCancelQ;

  /// No description provided for @ofPlanCancelBody.
  ///
  /// In ja, this message translates to:
  /// **'在庫はまだ動いていません。予定は「取り消し済み」として残ります。'**
  String get ofPlanCancelBody;

  /// No description provided for @ofPlanCancelled.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定を取り消しました'**
  String get ofPlanCancelled;

  /// No description provided for @ofErrNotPlanned.
  ///
  /// In ja, this message translates to:
  /// **'この出庫は予定ではありません（すでに確定・取り消し済み）'**
  String get ofErrNotPlanned;

  /// No description provided for @pkReload.
  ///
  /// In ja, this message translates to:
  /// **'読み込み直す'**
  String get pkReload;

  /// No description provided for @pkNoWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選んでください'**
  String get pkNoWarehouse;

  /// No description provided for @pkReadFailed.
  ///
  /// In ja, this message translates to:
  /// **'読み込めませんでした: {e}'**
  String pkReadFailed(String e);

  /// No description provided for @pkNothingRead.
  ///
  /// In ja, this message translates to:
  /// **'箱番号のある表が見つかりませんでした（AIでも列が分かりませんでした）'**
  String get pkNothingRead;

  /// No description provided for @pkAiNote.
  ///
  /// In ja, this message translates to:
  /// **'AIが列を判断: {sheets}'**
  String pkAiNote(String sheets);

  /// No description provided for @pkImportHint.
  ///
  /// In ja, this message translates to:
  /// **'原本はそのまま残し、見やすい形式（改善版）も作って一緒に保管します。どちらも後から開いたりダウンロードできます。'**
  String get pkImportHint;

  /// No description provided for @pkSheetRead.
  ///
  /// In ja, this message translates to:
  /// **'シート「{sheet}」: {n}箱'**
  String pkSheetRead(String sheet, int n);

  /// No description provided for @pkTotals.
  ///
  /// In ja, this message translates to:
  /// **'{boxes}箱 · 数量 {qty} · {kg} kg · {cbm} m³'**
  String pkTotals(int boxes, int qty, String kg, String cbm);

  /// No description provided for @pkNoJanRows.
  ///
  /// In ja, this message translates to:
  /// **'JANが分からない行: {n}（改善版では黄色）'**
  String pkNoJanRows(int n);

  /// No description provided for @pkLearn.
  ///
  /// In ja, this message translates to:
  /// **'元箱と入数として覚える（{n}品目）'**
  String pkLearn(int n);

  /// No description provided for @pkLearnHint.
  ///
  /// In ja, this message translates to:
  /// **'1箱に1品目だけの箱から、入数・サイズ・重量を覚えます。手で登録した値は上書きしません。'**
  String get pkLearnHint;

  /// No description provided for @pkKeep.
  ///
  /// In ja, this message translates to:
  /// **'保管する'**
  String get pkKeep;

  /// No description provided for @pkKept.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストを保管しました（原本と改善版）'**
  String get pkKept;

  /// No description provided for @pkKeptLearned.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストを保管し、{n}品目の入数を覚えました'**
  String pkKeptLearned(int n);

  /// No description provided for @pkListsTitle.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリスト'**
  String get pkListsTitle;

  /// No description provided for @pkListsHint.
  ///
  /// In ja, this message translates to:
  /// **'個人で作ったパッキングリストをアップすると、AIが列を読み取り、見やすい形式（箱番号・箱種・サイズ・総重量・容積、箱の一覧、品目ごとの集計）に自動で作り直します。原本も残ります。'**
  String get pkListsHint;

  /// No description provided for @pkListsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだパッキングリストはありません'**
  String get pkListsEmpty;

  /// No description provided for @pkUpload.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストをアップ'**
  String get pkUpload;

  /// No description provided for @pkSourceUpload.
  ///
  /// In ja, this message translates to:
  /// **'アップ'**
  String get pkSourceUpload;

  /// No description provided for @pkSourceGenerated.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get pkSourceGenerated;

  /// No description provided for @pkForFile.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細: {name}'**
  String pkForFile(String name);

  /// No description provided for @pkOpenImproved.
  ///
  /// In ja, this message translates to:
  /// **'改善版を開く'**
  String get pkOpenImproved;

  /// No description provided for @pkDownloadImproved.
  ///
  /// In ja, this message translates to:
  /// **'改善版をダウンロード'**
  String get pkDownloadImproved;

  /// No description provided for @pkDownloadOriginal.
  ///
  /// In ja, this message translates to:
  /// **'原本をダウンロード'**
  String get pkDownloadOriginal;

  /// No description provided for @pkWithdraw.
  ///
  /// In ja, this message translates to:
  /// **'一覧から外す'**
  String get pkWithdraw;

  /// No description provided for @pkWithdrawQ.
  ///
  /// In ja, this message translates to:
  /// **'このパッキングリストを一覧から外しますか？'**
  String get pkWithdrawQ;

  /// No description provided for @pkWithdrawBody.
  ///
  /// In ja, this message translates to:
  /// **'ファイルは消えません。一覧に出なくなるだけです。'**
  String get pkWithdrawBody;

  /// No description provided for @pkWithdrawn.
  ///
  /// In ja, this message translates to:
  /// **'一覧から外しました'**
  String get pkWithdrawn;

  /// No description provided for @pkSettingsTitle.
  ///
  /// In ja, this message translates to:
  /// **'段ボール'**
  String get pkSettingsTitle;

  /// No description provided for @pkCasePacks.
  ///
  /// In ja, this message translates to:
  /// **'メーカーの元箱（入数）'**
  String get pkCasePacks;

  /// No description provided for @pkOurCartons.
  ///
  /// In ja, this message translates to:
  /// **'自社の段ボール'**
  String get pkOurCartons;

  /// No description provided for @pkCaseHint.
  ///
  /// In ja, this message translates to:
  /// **'商品ごとに、元箱に何個入るか・箱のサイズ・満杯の重さを登録します。箱詰め案では、入数ぶんはその元箱のまま1箱、残りを自社の段ボールに詰めます。パッキングリストをアップすると自動で覚えます（「学習」）。'**
  String get pkCaseHint;

  /// No description provided for @pkCaseSearch.
  ///
  /// In ja, this message translates to:
  /// **'商品名・メーカー・JAN・品番で検索'**
  String get pkCaseSearch;

  /// No description provided for @pkCaseEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ登録はありません'**
  String get pkCaseEmpty;

  /// No description provided for @pkCaseAdd.
  ///
  /// In ja, this message translates to:
  /// **'元箱を登録'**
  String get pkCaseAdd;

  /// No description provided for @pkCaseSaved.
  ///
  /// In ja, this message translates to:
  /// **'元箱を登録しました'**
  String get pkCaseSaved;

  /// No description provided for @pkCaseRetired.
  ///
  /// In ja, this message translates to:
  /// **'元箱の登録を外しました'**
  String get pkCaseRetired;

  /// No description provided for @pkCaseRetire.
  ///
  /// In ja, this message translates to:
  /// **'登録を外す'**
  String get pkCaseRetire;

  /// No description provided for @pkLearned.
  ///
  /// In ja, this message translates to:
  /// **'学習 ×{n}'**
  String pkLearned(int n);

  /// No description provided for @pkCaseLearnedHint.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストから{n}回学習した値です。保存すると手で登録した値になります。'**
  String pkCaseLearnedHint(int n);

  /// No description provided for @pkCaseQty.
  ///
  /// In ja, this message translates to:
  /// **'入数 {n}'**
  String pkCaseQty(int n);

  /// No description provided for @pkCaseQtyLabel.
  ///
  /// In ja, this message translates to:
  /// **'入数（1箱の個数）'**
  String get pkCaseQtyLabel;

  /// No description provided for @pkLength.
  ///
  /// In ja, this message translates to:
  /// **'縦 cm'**
  String get pkLength;

  /// No description provided for @pkWidth.
  ///
  /// In ja, this message translates to:
  /// **'横 cm'**
  String get pkWidth;

  /// No description provided for @pkHeight.
  ///
  /// In ja, this message translates to:
  /// **'高さ cm'**
  String get pkHeight;

  /// No description provided for @pkCaseKg.
  ///
  /// In ja, this message translates to:
  /// **'満杯の重さ kg'**
  String get pkCaseKg;

  /// No description provided for @pkDemandTotal.
  ///
  /// In ja, this message translates to:
  /// **'{rows}行 · 数量 {qty}'**
  String pkDemandTotal(int rows, int qty);

  /// No description provided for @pkChecked.
  ///
  /// In ja, this message translates to:
  /// **'確認済み {done} / {all} 箱'**
  String pkChecked(int done, int all);

  /// No description provided for @pkNoBoxes.
  ///
  /// In ja, this message translates to:
  /// **'まだ箱詰め案がありません。「箱詰め案を作る」で、元箱の入数と自社の段ボール（重量・容積の上限）から自動で作ります。'**
  String get pkNoBoxes;

  /// No description provided for @pkPlan.
  ///
  /// In ja, this message translates to:
  /// **'箱詰め案を作る'**
  String get pkPlan;

  /// No description provided for @pkReplan.
  ///
  /// In ja, this message translates to:
  /// **'箱詰め案を作り直す'**
  String get pkReplan;

  /// No description provided for @pkReplanQ.
  ///
  /// In ja, this message translates to:
  /// **'箱詰め案を作り直しますか？'**
  String get pkReplanQ;

  /// No description provided for @pkReplanBody.
  ///
  /// In ja, this message translates to:
  /// **'今の箱（確認済みも含む）は外され、新しい案になります。'**
  String get pkReplanBody;

  /// No description provided for @pkPlanned.
  ///
  /// In ja, this message translates to:
  /// **'{n}箱の箱詰め案を作りました'**
  String pkPlanned(int n);

  /// No description provided for @pkLabels.
  ///
  /// In ja, this message translates to:
  /// **'ラベルを印刷'**
  String get pkLabels;

  /// No description provided for @pkLabel.
  ///
  /// In ja, this message translates to:
  /// **'この箱のラベル'**
  String get pkLabel;

  /// No description provided for @pkMakeList.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストを作る'**
  String get pkMakeList;

  /// No description provided for @pkListMade.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストを作りました: {name}'**
  String pkListMade(String name);

  /// No description provided for @pkDiffNone.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細の数量と合っています'**
  String get pkDiffNone;

  /// No description provided for @pkDiffSome.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細と合わない品目: {n}'**
  String pkDiffSome(int n);

  /// No description provided for @pkDiffRow.
  ///
  /// In ja, this message translates to:
  /// **'{name}: 明細 {asked} / 箱 {packed}'**
  String pkDiffRow(String name, int asked, int packed);

  /// No description provided for @pkScan.
  ///
  /// In ja, this message translates to:
  /// **'JANをスキャン'**
  String get pkScan;

  /// No description provided for @pkScanHint.
  ///
  /// In ja, this message translates to:
  /// **'詰めている箱: {box}（箱をタップで切り替え）'**
  String pkScanHint(String box);

  /// No description provided for @pkScanNotHere.
  ///
  /// In ja, this message translates to:
  /// **'JAN {jan} はどの箱にもありません'**
  String pkScanNotHere(String jan);

  /// No description provided for @pkScanOtherBox.
  ///
  /// In ja, this message translates to:
  /// **'{box} の品目です'**
  String pkScanOtherBox(String box);

  /// No description provided for @pkEst.
  ///
  /// In ja, this message translates to:
  /// **'計算 {kg} kg'**
  String pkEst(String kg);

  /// No description provided for @pkBoxDone.
  ///
  /// In ja, this message translates to:
  /// **'確認'**
  String get pkBoxDone;

  /// No description provided for @pkCartonPick.
  ///
  /// In ja, this message translates to:
  /// **'箱を選ぶ'**
  String get pkCartonPick;

  /// No description provided for @pkOwnCase.
  ///
  /// In ja, this message translates to:
  /// **'メーカーの元箱'**
  String get pkOwnCase;

  /// No description provided for @pkWeighed.
  ///
  /// In ja, this message translates to:
  /// **'実測重量'**
  String get pkWeighed;

  /// No description provided for @pkOff.
  ///
  /// In ja, this message translates to:
  /// **'計算と{pct}%違います'**
  String pkOff(int pct);

  /// No description provided for @pkQuantity.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get pkQuantity;

  /// No description provided for @obHubPackingLists.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリスト'**
  String get obHubPackingLists;

  /// No description provided for @obHubBoxes.
  ///
  /// In ja, this message translates to:
  /// **'段ボール'**
  String get obHubBoxes;

  /// No description provided for @ofPacking.
  ///
  /// In ja, this message translates to:
  /// **'梱包・パッキングリスト'**
  String get ofPacking;

  /// No description provided for @pkDetailRead.
  ///
  /// In ja, this message translates to:
  /// **'明細シート「{sheet}」: {n}行（改善版にも明細シートとして入れ、数量を照合します）'**
  String pkDetailRead(String sheet, int n);

  /// No description provided for @featMenuVisibility.
  ///
  /// In ja, this message translates to:
  /// **'表示設定'**
  String get featMenuVisibility;

  /// No description provided for @featMenuVisibilityDesc.
  ///
  /// In ja, this message translates to:
  /// **'システム管理者・責任者・一般ユーザーごとに、見えるメニューと金額の表示を決めます'**
  String get featMenuVisibilityDesc;

  /// No description provided for @tierAdmin.
  ///
  /// In ja, this message translates to:
  /// **'システム管理者'**
  String get tierAdmin;

  /// No description provided for @tierManager.
  ///
  /// In ja, this message translates to:
  /// **'責任者'**
  String get tierManager;

  /// No description provided for @tierUser.
  ///
  /// In ja, this message translates to:
  /// **'一般ユーザー'**
  String get tierUser;

  /// No description provided for @userMgmtTier.
  ///
  /// In ja, this message translates to:
  /// **'区分: {tier}'**
  String userMgmtTier(String tier);

  /// No description provided for @mvSaved.
  ///
  /// In ja, this message translates to:
  /// **'表示設定を保存しました'**
  String get mvSaved;

  /// No description provided for @mvDefaults.
  ///
  /// In ja, this message translates to:
  /// **'おすすめに戻す'**
  String get mvDefaults;

  /// No description provided for @mvHint.
  ///
  /// In ja, this message translates to:
  /// **'チェックしたメニューだけがその区分のユーザーに表示されます。システム管理者には常にすべて表示されます。表示しても、使えるかどうかは役割（権限）で決まります。'**
  String get mvHint;

  /// No description provided for @mvTierAdmin.
  ///
  /// In ja, this message translates to:
  /// **'システム管理者: システム管理者・会社管理者の役割（すべて表示、この設定を変更できる）'**
  String get mvTierAdmin;

  /// No description provided for @mvTierManager.
  ///
  /// In ja, this message translates to:
  /// **'責任者: 倉庫責任者・在庫管理・購買・営業'**
  String get mvTierManager;

  /// No description provided for @mvTierUser.
  ///
  /// In ja, this message translates to:
  /// **'一般ユーザー: それ以外（現場スタッフ・入荷・検品・棚入れ・ピッキング・梱包・出荷・閲覧）— 初期設定は現場作業のみ'**
  String get mvTierUser;

  /// No description provided for @mvContent.
  ///
  /// In ja, this message translates to:
  /// **'内容'**
  String get mvContent;

  /// No description provided for @mvPrices.
  ///
  /// In ja, this message translates to:
  /// **'仕入れ値・金額'**
  String get mvPrices;

  /// No description provided for @mvPricesHint.
  ///
  /// In ja, this message translates to:
  /// **'商品詳細の仕入れ値、出庫カレンダー・出庫詳細の単価と金額'**
  String get mvPricesHint;

  /// No description provided for @umAdd.
  ///
  /// In ja, this message translates to:
  /// **'ユーザーを追加'**
  String get umAdd;

  /// No description provided for @umAddHint.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスと区分（一般ユーザー・責任者・システム管理者）を1行に1人ずつ。表（Excel・スプレッドシート）からそのまま貼り付けられます。区分が無い行は「一般ユーザー」になります。'**
  String get umAddHint;

  /// No description provided for @umAddRoles.
  ///
  /// In ja, this message translates to:
  /// **'一般ユーザー＝現場スタッフ（入荷・検品・棚入れ・ピッキング・梱包・出荷・在庫調整）、責任者＝倉庫責任者など、システム管理者＝すべての機能と設定。倉庫はすべて割り当てます（あとで変更できます）。'**
  String get umAddRoles;

  /// No description provided for @umAddN.
  ///
  /// In ja, this message translates to:
  /// **'{n}人を登録'**
  String umAddN(int n);

  /// No description provided for @umResultsTitle.
  ///
  /// In ja, this message translates to:
  /// **'登録の結果'**
  String get umResultsTitle;

  /// No description provided for @umCreated.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get umCreated;

  /// No description provided for @umExisting.
  ///
  /// In ja, this message translates to:
  /// **'既存（役割を追加）'**
  String get umExisting;

  /// No description provided for @umResetDone.
  ///
  /// In ja, this message translates to:
  /// **'変更'**
  String get umResetDone;

  /// No description provided for @umFailed.
  ///
  /// In ja, this message translates to:
  /// **'失敗: {e}'**
  String umFailed(String e);

  /// No description provided for @umPasswordOnce.
  ///
  /// In ja, this message translates to:
  /// **'仮パスワードはこの画面でしか表示されません。閉じる前にコピーして本人に渡してください。'**
  String get umPasswordOnce;

  /// No description provided for @umAfterHint.
  ///
  /// In ja, this message translates to:
  /// **'本人はメールアドレスと仮パスワードでログインし、左下のアイコン（人のマーク）から自分のパスワードに変更できます。メールは送信されません。'**
  String get umAfterHint;

  /// No description provided for @umCopy.
  ///
  /// In ja, this message translates to:
  /// **'すべてコピー'**
  String get umCopy;

  /// No description provided for @umCopied.
  ///
  /// In ja, this message translates to:
  /// **'コピーしました（メール・区分・仮パスワード）'**
  String get umCopied;

  /// No description provided for @umClose.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get umClose;

  /// No description provided for @umReset.
  ///
  /// In ja, this message translates to:
  /// **'パスワードを変更（システム管理者）'**
  String get umReset;

  /// No description provided for @umResetQ.
  ///
  /// In ja, this message translates to:
  /// **'{email} のパスワードを再発行しますか？'**
  String umResetQ(String email);

  /// No description provided for @umResetBody.
  ///
  /// In ja, this message translates to:
  /// **'保存すると今のパスワードは使えなくなります。新しいパスワードは次の画面でもう一度表示され、コピーできます。'**
  String get umResetBody;

  /// No description provided for @pwChange.
  ///
  /// In ja, this message translates to:
  /// **'パスワードを変更'**
  String get pwChange;

  /// No description provided for @pwNew.
  ///
  /// In ja, this message translates to:
  /// **'新しいパスワード'**
  String get pwNew;

  /// No description provided for @pwAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度'**
  String get pwAgain;

  /// No description provided for @pwRule.
  ///
  /// In ja, this message translates to:
  /// **'8文字以上'**
  String get pwRule;

  /// No description provided for @pwTooShort.
  ///
  /// In ja, this message translates to:
  /// **'8文字以上にしてください'**
  String get pwTooShort;

  /// No description provided for @pwMismatch.
  ///
  /// In ja, this message translates to:
  /// **'2つのパスワードが違います'**
  String get pwMismatch;

  /// No description provided for @pwChanged.
  ///
  /// In ja, this message translates to:
  /// **'パスワードを変更しました'**
  String get pwChanged;

  /// No description provided for @umSetTitle.
  ///
  /// In ja, this message translates to:
  /// **'{email} のパスワード'**
  String umSetTitle(String email);

  /// No description provided for @umSetHint.
  ///
  /// In ja, this message translates to:
  /// **'今のパスワードは安全のため元に戻せない形で保存されていて、システム管理者でも見ることはできません。新しいパスワードを決めて上書きします。'**
  String get umSetHint;

  /// No description provided for @umSetOwn.
  ///
  /// In ja, this message translates to:
  /// **'自分で決める'**
  String get umSetOwn;

  /// No description provided for @umSetAuto.
  ///
  /// In ja, this message translates to:
  /// **'自動で作る'**
  String get umSetAuto;

  /// No description provided for @umSetAutoHint.
  ///
  /// In ja, this message translates to:
  /// **'12文字の仮パスワードを作ります（紛らわしい文字は使いません）。'**
  String get umSetAutoHint;

  /// No description provided for @umSetShow.
  ///
  /// In ja, this message translates to:
  /// **'表示する'**
  String get umSetShow;

  /// No description provided for @umSetHide.
  ///
  /// In ja, this message translates to:
  /// **'隠す'**
  String get umSetHide;

  /// No description provided for @umSetSave.
  ///
  /// In ja, this message translates to:
  /// **'このパスワードにする'**
  String get umSetSave;

  /// No description provided for @shUnplanned.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get shUnplanned;

  /// No description provided for @shNoInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書なし: {reason}'**
  String shNoInvoice(String reason);

  /// No description provided for @shInvoiced.
  ///
  /// In ja, this message translates to:
  /// **'請求書あり'**
  String get shInvoiced;

  /// No description provided for @shWaitingInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書待ち'**
  String get shWaitingInvoice;

  /// No description provided for @tbSource.
  ///
  /// In ja, this message translates to:
  /// **'出庫する倉庫'**
  String get tbSource;

  /// No description provided for @tbDestination.
  ///
  /// In ja, this message translates to:
  /// **'入庫する倉庫'**
  String get tbDestination;

  /// No description provided for @tbSwap.
  ///
  /// In ja, this message translates to:
  /// **'入れ替える'**
  String get tbSwap;

  /// No description provided for @tbHint.
  ///
  /// In ja, this message translates to:
  /// **'左（出庫する倉庫の在庫）から右へ商品をドラッグするか「→」を押すと、移動する商品に入ります。出荷明細などのファイル（JANまたは品番と数量）を読み込んでまとめて入れることもできます。'**
  String get tbHint;

  /// No description provided for @tbSearch.
  ///
  /// In ja, this message translates to:
  /// **'商品名・メーカー・JAN・品番で検索'**
  String get tbSearch;

  /// No description provided for @tbSourceEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この倉庫に在庫のある商品はありません'**
  String get tbSourceEmpty;

  /// No description provided for @tbOnHand.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {n}'**
  String tbOnHand(int n);

  /// No description provided for @tbMoveThis.
  ///
  /// In ja, this message translates to:
  /// **'移動する商品に入れる'**
  String get tbMoveThis;

  /// No description provided for @tbDropHere.
  ///
  /// In ja, this message translates to:
  /// **'ここに商品をドラッグ'**
  String get tbDropHere;

  /// No description provided for @tbSourcePanel.
  ///
  /// In ja, this message translates to:
  /// **'出庫: {name}（在庫）'**
  String tbSourcePanel(String name);

  /// No description provided for @tbDestinationPanel.
  ///
  /// In ja, this message translates to:
  /// **'入庫: {name} へ移動する商品 {lines}品目・{qty}個'**
  String tbDestinationPanel(String name, int lines, int qty);

  /// No description provided for @tbFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから読み込む'**
  String get tbFile;

  /// No description provided for @tbFileFailed.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを読めませんでした: {e}'**
  String tbFileFailed(String e);

  /// No description provided for @tbFileEmpty.
  ///
  /// In ja, this message translates to:
  /// **'JAN（または品番）と数量のある行が見つかりませんでした'**
  String get tbFileEmpty;

  /// No description provided for @tbFileRead.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから{n}行を入れました'**
  String tbFileRead(int n);

  /// No description provided for @tbFileReadMissing.
  ///
  /// In ja, this message translates to:
  /// **'{n}行を入れました。商品が見つからない行: {missing}（{list}）'**
  String tbFileReadMissing(int n, int missing, String list);

  /// No description provided for @tbOver.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {n} を超えています'**
  String tbOver(int n);

  /// No description provided for @tbRemove.
  ///
  /// In ja, this message translates to:
  /// **'外す'**
  String get tbRemove;

  /// No description provided for @tlAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get tlAll;

  /// No description provided for @tlOpen.
  ///
  /// In ja, this message translates to:
  /// **'準備中'**
  String get tlOpen;

  /// No description provided for @tlInTransit.
  ///
  /// In ja, this message translates to:
  /// **'輸送中・入庫中'**
  String get tlInTransit;

  /// No description provided for @tlDone.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get tlDone;

  /// No description provided for @tlClosed.
  ///
  /// In ja, this message translates to:
  /// **'取消・却下'**
  String get tlClosed;

  /// No description provided for @tlSearch.
  ///
  /// In ja, this message translates to:
  /// **'移動番号・倉庫・備考で検索'**
  String get tlSearch;

  /// No description provided for @tlNone.
  ///
  /// In ja, this message translates to:
  /// **'該当する移動はありません'**
  String get tlNone;

  /// No description provided for @tlOutgoing.
  ///
  /// In ja, this message translates to:
  /// **'{name} から出す（出庫）'**
  String tlOutgoing(String name);

  /// No description provided for @tlIncoming.
  ///
  /// In ja, this message translates to:
  /// **'{name} に入る（入庫）'**
  String tlIncoming(String name);

  /// No description provided for @ofUndecided.
  ///
  /// In ja, this message translates to:
  /// **'未定'**
  String get ofUndecided;

  /// No description provided for @ofBackToUndecided.
  ///
  /// In ja, this message translates to:
  /// **'未定に戻す'**
  String get ofBackToUndecided;

  /// No description provided for @ofMadeUndecided.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日を未定にしました'**
  String get ofMadeUndecided;

  /// No description provided for @ofSetDay.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日を決める'**
  String get ofSetDay;

  /// No description provided for @ofUndecidedTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫日 未定 {n}件'**
  String ofUndecidedTitle(int n);

  /// No description provided for @ofUndecidedHint.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日がまだ決まっていない出荷明細です。行をクリックすると開いて、中身・倉庫・出荷先などを編集できます。日が決まったら「出庫予定日を決める」でカレンダーに載ります。'**
  String get ofUndecidedHint;

  /// No description provided for @ofUndecidedMore.
  ///
  /// In ja, this message translates to:
  /// **'ほか {n}件'**
  String ofUndecidedMore(int n);

  /// No description provided for @obHelpFile.
  ///
  /// In ja, this message translates to:
  /// **'営業から届いた出荷明細（明细のExcel）を取り込み、在庫の商品と照合して出庫予定（または今すぐ出庫）として登録します。普段の出荷はここから。'**
  String get obHelpFile;

  /// No description provided for @obHelpProxy.
  ///
  /// In ja, this message translates to:
  /// **'在庫を持たない直送・出荷代行の記録。倉庫の在庫は動かさず、誰の依頼で何を出したかだけ残します。'**
  String get obHelpProxy;

  /// No description provided for @obHelpCards.
  ///
  /// In ja, this message translates to:
  /// **'出荷先の会社名・住所・電話・税番号・港など、輸出書類に必要な情報をカードにして保管。出荷明細を登録するときに選びます。'**
  String get obHelpCards;

  /// No description provided for @obHelpPacking.
  ///
  /// In ja, this message translates to:
  /// **'受注した注文を箱に詰めて送る作業（出荷指示）。箱ごとの中身と重さを記録し、ラベルを印刷します。'**
  String get obHelpPacking;

  /// No description provided for @obHelpPackingLists.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストの保管庫。自分で作ったリストをアップするとAIが見やすい形式に直し、原本と改善版の両方を残します。'**
  String get obHelpPackingLists;

  /// No description provided for @obHelpBoxes.
  ///
  /// In ja, this message translates to:
  /// **'自社の段ボール（S/M/Lなど）のサイズ・空箱の重さ・耐荷重の登録。箱詰め案と総重量の見積もりに使います。'**
  String get obHelpBoxes;

  /// No description provided for @obHelpProposal.
  ///
  /// In ja, this message translates to:
  /// **'在庫から出荷の案を作ります（どの商品をどれだけ出せるか）。'**
  String get obHelpProposal;

  /// No description provided for @sfHelpImport.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書・納品書（Excel・PDF・写真）を読み込み、商品と在庫に登録します。'**
  String get sfHelpImport;

  /// No description provided for @sfHelpOrders.
  ///
  /// In ja, this message translates to:
  /// **'発注ごとの進み具合（入荷・検品・支払い・証憑）を一覧で確認します。'**
  String get sfHelpOrders;

  /// No description provided for @urHelpRegister.
  ///
  /// In ja, this message translates to:
  /// **'発注や請求書がないまま届いた荷物を、納品書の写真から登録してその場で検品・入庫します。'**
  String get urHelpRegister;

  /// No description provided for @urHelpWaiting.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷のうち、まだ請求書と紐付いていないもの。請求書が来ないもの（サンプル等）は「請求書なしで完了」にします。'**
  String get urHelpWaiting;

  /// No description provided for @wmHelpCalendar.
  ///
  /// In ja, this message translates to:
  /// **'日付ごとのメモ。カレンダーで書いた日を見返せます。'**
  String get wmHelpCalendar;

  /// No description provided for @wmHelpBoard.
  ///
  /// In ja, this message translates to:
  /// **'掲示板。全員に知らせたいことを貼っておく場所です。'**
  String get wmHelpBoard;

  /// No description provided for @adjHelpProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品を選んで在庫を増減します（破損・紛失・見つかった等の理由つき）。'**
  String get adjHelpProducts;

  /// No description provided for @adjHelpHistory.
  ///
  /// In ja, this message translates to:
  /// **'これまでの在庫調整の記録（いつ・誰が・何個・理由）。'**
  String get adjHelpHistory;

  /// No description provided for @ofCurrencyJudging.
  ///
  /// In ja, this message translates to:
  /// **'AIが単価の通貨（円・元）を確認しています…'**
  String get ofCurrencyJudging;

  /// No description provided for @ofCurrencyFound.
  ///
  /// In ja, this message translates to:
  /// **'人民元と判断した行: {cny} / {all}'**
  String ofCurrencyFound(int cny, int all);

  /// No description provided for @ofCurrencyUnsure.
  ///
  /// In ja, this message translates to:
  /// **'確信の低い行: {n}'**
  String ofCurrencyUnsure(int n);

  /// No description provided for @ofFxLabel.
  ///
  /// In ja, this message translates to:
  /// **'1元 ='**
  String get ofFxLabel;

  /// No description provided for @ofCurrencyAllJpy.
  ///
  /// In ja, this message translates to:
  /// **'すべて円'**
  String get ofCurrencyAllJpy;

  /// No description provided for @ofCurrencyAllCny.
  ///
  /// In ja, this message translates to:
  /// **'すべて元'**
  String get ofCurrencyAllCny;

  /// No description provided for @ofCurrencyTapHint.
  ///
  /// In ja, this message translates to:
  /// **'単価をタップすると円⇄元を切り替えられます。通貨は行ごとに記録され、損益計算で円か元にそろえて使います。'**
  String get ofCurrencyTapHint;

  /// No description provided for @ofFxShown.
  ///
  /// In ja, this message translates to:
  /// **'1元 = {rate}円'**
  String ofFxShown(String rate);

  /// No description provided for @ofSummaryNeed.
  ///
  /// In ja, this message translates to:
  /// **'不足（入荷が必要） {n}個（{rows}行）'**
  String ofSummaryNeed(int n, int rows);

  /// No description provided for @ofNeedTag.
  ///
  /// In ja, this message translates to:
  /// **'不足 {n}'**
  String ofNeedTag(int n);

  /// No description provided for @ofFilterNeed.
  ///
  /// In ja, this message translates to:
  /// **'不足 {n}'**
  String ofFilterNeed(int n);

  /// No description provided for @ofProposalOpen.
  ///
  /// In ja, this message translates to:
  /// **'入荷の提案を開く'**
  String get ofProposalOpen;

  /// No description provided for @ofProposalDownload.
  ///
  /// In ja, this message translates to:
  /// **'入荷の提案（Excel）'**
  String get ofProposalDownload;

  /// No description provided for @ofIncludeAll.
  ///
  /// In ja, this message translates to:
  /// **'表示中の行をすべて対象にする／すべて外す'**
  String get ofIncludeAll;

  /// No description provided for @ofTableDownload.
  ///
  /// In ja, this message translates to:
  /// **'この表をExcelで保存'**
  String get ofTableDownload;

  /// No description provided for @ofTableDownloadHelp.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだ明細に、照合結果（対象・状態・対応・在庫・出庫数・不足）と式（合計・総重量）を加えた改善版です。手入力の行もそのまま入ります。'**
  String get ofTableDownloadHelp;

  /// No description provided for @ofImprovedSuffix.
  ///
  /// In ja, this message translates to:
  /// **'照合済み'**
  String get ofImprovedSuffix;

  /// No description provided for @sfPbNoJanRow.
  ///
  /// In ja, this message translates to:
  /// **'{row}行目: JANがありません（{detail}）'**
  String sfPbNoJanRow(int row, String detail);

  /// No description provided for @sfLeftOutOpen.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルと並べて見る・直す'**
  String get sfLeftOutOpen;

  /// No description provided for @sfLeftOutHint.
  ///
  /// In ja, this message translates to:
  /// **'入れない行も元のファイルにはそのまま残っています。「元のファイルと並べて見る・直す」で元の表と並べ、JANや数量を書き足すと取り込めます。'**
  String get sfLeftOutHint;

  /// No description provided for @sfDetailCode.
  ///
  /// In ja, this message translates to:
  /// **'品番 {v}'**
  String sfDetailCode(String v);

  /// No description provided for @sfDetailQty.
  ///
  /// In ja, this message translates to:
  /// **'数量 {v}'**
  String sfDetailQty(String v);

  /// No description provided for @sfMarkedOriginal.
  ///
  /// In ja, this message translates to:
  /// **'読めなかった所に印をつけたファイル'**
  String get sfMarkedOriginal;

  /// No description provided for @sfMarkedHelp.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルに、読み込めなかった行の印をつけて返します。Excel・CSVは行を赤く塗って右端に理由を書き、PDFは行を赤い枠で囲みます（点線はAIが場所を推定した行）。'**
  String get sfMarkedHelp;

  /// No description provided for @sfMarkedHeading.
  ///
  /// In ja, this message translates to:
  /// **'取り込めなかった理由'**
  String get sfMarkedHeading;

  /// No description provided for @sfMarkedSaved.
  ///
  /// In ja, this message translates to:
  /// **'{name} を保存しました（読めなかった行を赤く塗り、右端に理由を書きました）'**
  String sfMarkedSaved(String name);

  /// No description provided for @sfMarkedPdfDone.
  ///
  /// In ja, this message translates to:
  /// **'{marked}行を赤い枠で囲みました。場所が分からなかった行: {missing}'**
  String sfMarkedPdfDone(int marked, int missing);

  /// No description provided for @sfMarking.
  ///
  /// In ja, this message translates to:
  /// **'印をつけています…'**
  String get sfMarking;

  /// No description provided for @sfMarkedSuffix.
  ///
  /// In ja, this message translates to:
  /// **'読めなかった行'**
  String get sfMarkedSuffix;

  /// No description provided for @ofOriginal.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだファイル'**
  String get ofOriginal;

  /// No description provided for @ofOriginalHide.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルを隠す'**
  String get ofOriginalHide;

  /// No description provided for @ofOriginalShow.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルを並べて表示'**
  String get ofOriginalShow;

  /// No description provided for @ofOriginalLegend.
  ///
  /// In ja, this message translates to:
  /// **'赤い行：商品ライブラリーと照合できない行（{n}）'**
  String ofOriginalLegend(int n);

  /// No description provided for @ofUndecidedBannerTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日がまだ決まっていません（未定）'**
  String get ofUndecidedBannerTitle;

  /// No description provided for @ofUndecidedBannerBody.
  ///
  /// In ja, this message translates to:
  /// **'「出庫予定日を決める」で出庫カレンダーのその日に載ります。在庫はまだ動きません。実際に倉庫から出したら「出庫した（在庫から引く）」を押します。'**
  String get ofUndecidedBannerBody;

  /// No description provided for @ofUndecidedConfirmNote.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日は未定のままです。下で実際に出した日を選んでください（はじめは今日）。'**
  String get ofUndecidedConfirmNote;

  /// No description provided for @ofUndecidedButtonHint.
  ///
  /// In ja, this message translates to:
  /// **'出庫日はまだ決まっていません。押すと日程を入れられます（あとから入れることもできます）。'**
  String get ofUndecidedButtonHint;

  /// No description provided for @ofStockZeroHint.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーにない商品なので、在庫はありません。数量の全部が不足（入荷が必要）になります。'**
  String get ofStockZeroHint;

  /// No description provided for @ofColCanShip.
  ///
  /// In ja, this message translates to:
  /// **'在庫から出せる数'**
  String get ofColCanShip;

  /// No description provided for @ofPickWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'出庫する倉庫'**
  String get ofPickWarehouse;

  /// No description provided for @ofPickWarehouseHint.
  ///
  /// In ja, this message translates to:
  /// **'選んでください'**
  String get ofPickWarehouseHint;

  /// No description provided for @ofNeedsWarehouseBody.
  ///
  /// In ja, this message translates to:
  /// **'出庫する倉庫を選んでください。選ぶと、その倉庫の商品ライブラリー・在庫と照合し、出庫予定を登録できるようになります（画面右上が「すべての倉庫」のため）。'**
  String get ofNeedsWarehouseBody;

  /// No description provided for @ofCurrencyButton.
  ///
  /// In ja, this message translates to:
  /// **'価格の通貨: {what}'**
  String ofCurrencyButton(String what);

  /// No description provided for @ofCurrencyAllUsd.
  ///
  /// In ja, this message translates to:
  /// **'すべてドル'**
  String get ofCurrencyAllUsd;

  /// No description provided for @ofCurrencyRowHint.
  ///
  /// In ja, this message translates to:
  /// **'1行だけ変えるときは、表の単価を押すと円⇄元が切り替わります。'**
  String get ofCurrencyRowHint;

  /// No description provided for @ofCurrencyCellHint.
  ///
  /// In ja, this message translates to:
  /// **'押すと円⇄元を切り替えます'**
  String get ofCurrencyCellHint;

  /// No description provided for @ofCurrencyTitle.
  ///
  /// In ja, this message translates to:
  /// **'価格の通貨'**
  String get ofCurrencyTitle;

  /// No description provided for @ofCurrencyAllRows.
  ///
  /// In ja, this message translates to:
  /// **'すべての行を'**
  String get ofCurrencyAllRows;

  /// No description provided for @ofCurrencyDone.
  ///
  /// In ja, this message translates to:
  /// **'確定'**
  String get ofCurrencyDone;

  /// No description provided for @ofFxHint.
  ///
  /// In ja, this message translates to:
  /// **'レートを入れると、表の単価・合計の下にもう一方の通貨での金額（≈）が出ます。'**
  String get ofFxHint;

  /// No description provided for @ofWarehouseFrom.
  ///
  /// In ja, this message translates to:
  /// **'出庫元の倉庫: {name}'**
  String ofWarehouseFrom(String name);

  /// No description provided for @ofWarehouseChange.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を変える'**
  String get ofWarehouseChange;

  /// No description provided for @ofWarehouseChangeQ.
  ///
  /// In ja, this message translates to:
  /// **'出庫元の倉庫を選ぶ'**
  String get ofWarehouseChangeQ;

  /// No description provided for @ofWarehouseChangeBody.
  ///
  /// In ja, this message translates to:
  /// **'まだ在庫は動いていないので、倉庫を変えても在庫はそのままです。出庫を確定したときに、選んだ倉庫の在庫から出ます。'**
  String get ofWarehouseChangeBody;

  /// No description provided for @ofWarehouseChanged.
  ///
  /// In ja, this message translates to:
  /// **'出庫元の倉庫を「{name}」にしました'**
  String ofWarehouseChanged(String name);

  /// No description provided for @ofWarehouseFixed.
  ///
  /// In ja, this message translates to:
  /// **'出庫済みのため倉庫は変えられません。変えるときは出庫を取り消してから登録し直してください。'**
  String get ofWarehouseFixed;

  /// No description provided for @pkEstTitle.
  ///
  /// In ja, this message translates to:
  /// **'総重量の見積もり（船便・航空便の連絡用）'**
  String get pkEstTitle;

  /// No description provided for @pkEstHint.
  ///
  /// In ja, this message translates to:
  /// **'商品の重さ × 数量に、ダンボールと梱包材の重さを足した見積もりです。実際のパッキングリストは、梱包が終わってからファイルで追加します。'**
  String get pkEstHint;

  /// No description provided for @pkEstProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品の重量'**
  String get pkEstProducts;

  /// No description provided for @pkEstUnknown.
  ///
  /// In ja, this message translates to:
  /// **'重さが分からない行: {n}（数量 {qty}）。商品ライブラリーに重さを入れると加わります。'**
  String pkEstUnknown(int n, int qty);

  /// No description provided for @pkEstCartonCount.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールの数'**
  String get pkEstCartonCount;

  /// No description provided for @pkEstCartonKg.
  ///
  /// In ja, this message translates to:
  /// **'1箱の重さ'**
  String get pkEstCartonKg;

  /// No description provided for @pkEstMaterialKg.
  ///
  /// In ja, this message translates to:
  /// **'梱包材の重さ（合計）'**
  String get pkEstMaterialKg;

  /// No description provided for @pkEstCartons.
  ///
  /// In ja, this message translates to:
  /// **'ダンボール {n}箱 × {kg} kg'**
  String pkEstCartons(String n, String kg);

  /// No description provided for @pkEstMaterial.
  ///
  /// In ja, this message translates to:
  /// **'梱包材'**
  String get pkEstMaterial;

  /// No description provided for @pkEstTotal.
  ///
  /// In ja, this message translates to:
  /// **'総重量（見積もり）'**
  String get pkEstTotal;

  /// No description provided for @pkEstUndecided.
  ///
  /// In ja, this message translates to:
  /// **'未定'**
  String get pkEstUndecided;

  /// No description provided for @pkEstSave.
  ///
  /// In ja, this message translates to:
  /// **'見積もりを保存'**
  String get pkEstSave;

  /// No description provided for @pkEstSaved.
  ///
  /// In ja, this message translates to:
  /// **'総重量の見積もりを保存しました'**
  String get pkEstSaved;

  /// No description provided for @pkEstClear.
  ///
  /// In ja, this message translates to:
  /// **'未定に戻す'**
  String get pkEstClear;

  /// No description provided for @pkEstSuggest.
  ///
  /// In ja, this message translates to:
  /// **'箱数の目安を出す'**
  String get pkEstSuggest;

  /// No description provided for @pkEstSuggested.
  ///
  /// In ja, this message translates to:
  /// **'目安: {n}箱（元箱の入数と段ボールの大きさ・重さの上限から）'**
  String pkEstSuggested(int n);

  /// No description provided for @pkEstUnsaved.
  ///
  /// In ja, this message translates to:
  /// **'保存されていない変更があります'**
  String get pkEstUnsaved;

  /// No description provided for @pkBoxesTitle.
  ///
  /// In ja, this message translates to:
  /// **'箱詰め（現場での確認・任意）'**
  String get pkBoxesTitle;

  /// No description provided for @pkBoxesUndecided.
  ///
  /// In ja, this message translates to:
  /// **'箱詰め: 未定。実際のパッキングリストは梱包後にファイルで追加してください。現場で箱ごとに中身を確認したいときだけ「箱詰め案を作る」を使います。'**
  String get pkBoxesUndecided;

  /// No description provided for @pkBoxesClear.
  ///
  /// In ja, this message translates to:
  /// **'箱詰め案を外して未定に戻す'**
  String get pkBoxesClear;

  /// No description provided for @pkBoxesClearQ.
  ///
  /// In ja, this message translates to:
  /// **'箱詰め案を外しますか？'**
  String get pkBoxesClearQ;

  /// No description provided for @pkBoxesClearBody.
  ///
  /// In ja, this message translates to:
  /// **'{n}箱の案を外し、箱詰めを未定に戻します。総重量の見積もりはそのまま残ります。'**
  String pkBoxesClearBody(int n);

  /// No description provided for @pkBoxesCleared.
  ///
  /// In ja, this message translates to:
  /// **'箱詰めを未定に戻しました'**
  String get pkBoxesCleared;

  /// No description provided for @ofEstTotal.
  ///
  /// In ja, this message translates to:
  /// **'総重量の見積もり {kg} kg'**
  String ofEstTotal(String kg);

  /// No description provided for @obHubUndecided.
  ///
  /// In ja, this message translates to:
  /// **'出庫日 未定'**
  String get obHubUndecided;

  /// No description provided for @obHelpUndecided.
  ///
  /// In ja, this message translates to:
  /// **'出庫日がまだ決まっていない出荷明細・在庫外出荷の一覧。開いて倉庫・出荷先・総重量の見積もりなどを直したり、日程を入れたりできます。'**
  String get obHelpUndecided;

  /// No description provided for @ofUdTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫日がまだ決まっていない出庫 {n}件'**
  String ofUdTitle(int n);

  /// No description provided for @ofUdEmpty.
  ///
  /// In ja, this message translates to:
  /// **'出庫日が未定の出庫はありません'**
  String get ofUdEmpty;

  /// No description provided for @ofUdAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'すべての倉庫'**
  String get ofUdAllWarehouses;

  /// No description provided for @ofUdKindAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get ofUdKindAll;

  /// No description provided for @ofUdKindStock.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細'**
  String get ofUdKindStock;

  /// No description provided for @ofUdOpen.
  ///
  /// In ja, this message translates to:
  /// **'開いて編集'**
  String get ofUdOpen;

  /// No description provided for @ofUdCreated.
  ///
  /// In ja, this message translates to:
  /// **'{name}・{at} 登録'**
  String ofUdCreated(String name, String at);

  /// No description provided for @ofPackingWeight.
  ///
  /// In ja, this message translates to:
  /// **'梱包・総重量'**
  String get ofPackingWeight;

  /// No description provided for @ofUdPacking.
  ///
  /// In ja, this message translates to:
  /// **'総重量'**
  String get ofUdPacking;

  /// No description provided for @ofConfirmCheck.
  ///
  /// In ja, this message translates to:
  /// **'荷物が倉庫を出たことを確認しました'**
  String get ofConfirmCheck;

  /// No description provided for @ofConfirmEarly.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日（{day}）より前の日です。予定より早く出した場合だけ記録してください。'**
  String ofConfirmEarly(String day);

  /// No description provided for @ofStatusPlanned.
  ///
  /// In ja, this message translates to:
  /// **'まだ倉庫から出ていません'**
  String get ofStatusPlanned;

  /// No description provided for @ofStatusShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み {day}（{name} が {at} に記録）'**
  String ofStatusShipped(String day, String name, String at);

  /// No description provided for @ofErrShipDayFuture.
  ///
  /// In ja, this message translates to:
  /// **'未来の日付では出庫済みにできません。実際に出した日を選んでください。'**
  String get ofErrShipDayFuture;

  /// No description provided for @ofKeptHint.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {onHand} のうち {kept} は、登録済みの出庫予定や受注でキープ（引当）されています。表示しているのは残りの数です。'**
  String ofKeptHint(int onHand, int kept);

  /// No description provided for @ofKeptShort.
  ///
  /// In ja, this message translates to:
  /// **'キープ {kept}'**
  String ofKeptShort(int kept);

  /// No description provided for @ofAutoReady.
  ///
  /// In ja, this message translates to:
  /// **'在庫はそろっています。予定日（{day}）の翌日に自動で出庫済みになり、在庫が減ります。それまでこの数をキープしています。'**
  String ofAutoReady(String day);

  /// No description provided for @ofAutoUndecided.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日が決まるまで、自動では出庫済みになりません。この数はキープしています。'**
  String get ofAutoUndecided;

  /// No description provided for @ofShortTitle.
  ///
  /// In ja, this message translates to:
  /// **'在庫が足りない商品が {n} 品目あります（不足 {qty}）。そろうまで自動で出庫済みになりません。'**
  String ofShortTitle(int n, int qty);

  /// No description provided for @ofShortHeld.
  ///
  /// In ja, this message translates to:
  /// **'予定日（{day}）を過ぎましたが、在庫が足りないため出庫済みにしていません。入荷を待つか、出庫予定日を変えてください。'**
  String ofShortHeld(String day);

  /// No description provided for @ofShortRow.
  ///
  /// In ja, this message translates to:
  /// **'{name}: 必要 {needed} ／ 在庫 {onHand}（先の予定でキープ {kept}）／ 不足 {short}'**
  String ofShortRow(String name, int needed, int onHand, int kept, int short);

  /// No description provided for @ofConfirmShortNote.
  ///
  /// In ja, this message translates to:
  /// **'在庫が足りない商品があります（不足 {qty}）。このまま記録すると、足りない分は不足として残ります。'**
  String ofConfirmShortNote(int qty);

  /// No description provided for @ofStatusAutoShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み {day}（予定日の翌日に自動で記録 {at}）'**
  String ofStatusAutoShipped(String day, String at);

  /// No description provided for @ofBackToPlan.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定に戻す（実際は出ていない）'**
  String get ofBackToPlan;

  /// No description provided for @ofBackToPlanQ.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定に戻しますか？'**
  String get ofBackToPlanQ;

  /// No description provided for @ofBackToPlanBody.
  ///
  /// In ja, this message translates to:
  /// **'実際にはまだ倉庫から出ていない場合に使います。減らした在庫を戻し、出庫予定（出庫予定日は未定）に戻して、またキープします。'**
  String get ofBackToPlanBody;

  /// No description provided for @ofBackToPlanDone.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定に戻しました（{n}個を在庫に戻しました）'**
  String ofBackToPlanDone(int n);

  /// No description provided for @ofErrNotShipped.
  ///
  /// In ja, this message translates to:
  /// **'この出庫は出庫済みではありません'**
  String get ofErrNotShipped;

  /// No description provided for @ofOverdueBadge.
  ///
  /// In ja, this message translates to:
  /// **'要確認'**
  String get ofOverdueBadge;

  /// No description provided for @ofOverdueHint.
  ///
  /// In ja, this message translates to:
  /// **'予定日を過ぎても出庫済みになっていません（在庫不足など）'**
  String get ofOverdueHint;

  /// No description provided for @obHubShipments.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get obHubShipments;

  /// No description provided for @obHelpShipments.
  ///
  /// In ja, this message translates to:
  /// **'出庫の一覧。カレンダーで月と日を選び、出庫済み・出庫予定（日程あり）・出庫予定日 未定で絞り込めます。行をクリックすると開いて、中身・倉庫・出荷先・総重量の見積もりを直したり、日程を決めたりできます。'**
  String get obHelpShipments;

  /// No description provided for @shStateShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み'**
  String get shStateShipped;

  /// No description provided for @shStatePlanned.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定（日程あり）'**
  String get shStatePlanned;

  /// No description provided for @shStateUndecided.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日 未定'**
  String get shStateUndecided;

  /// No description provided for @shStateUndone.
  ///
  /// In ja, this message translates to:
  /// **'取り消し'**
  String get shStateUndone;

  /// No description provided for @shKindAll.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細・在庫外出荷'**
  String get shKindAll;

  /// No description provided for @shUndecidedHeading.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日 未定（日付なし）{n}件'**
  String shUndecidedHeading(int n);

  /// No description provided for @shMonthHeading.
  ///
  /// In ja, this message translates to:
  /// **'{when} の出庫 {n}件'**
  String shMonthHeading(String when, int n);

  /// No description provided for @shEmpty.
  ///
  /// In ja, this message translates to:
  /// **'条件に合う出庫はありません'**
  String get shEmpty;

  /// No description provided for @ofReplaceTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルで差し替える'**
  String get ofReplaceTitle;

  /// No description provided for @ofReplaceIntro.
  ///
  /// In ja, this message translates to:
  /// **'新しい出荷明細のファイルを読み込むと、今の出庫予定の中身と入れ替えます。違い（追加・外れた・数量の変わった商品）を確認してから差し替えます。'**
  String get ofReplaceIntro;

  /// No description provided for @ofReplaceBanner.
  ///
  /// In ja, this message translates to:
  /// **'差し替える出庫予定: {name}（今は {rows}行・数量 {qty}）。出荷先カード・倉庫・日程・総重量の設定はそのまま残ります。'**
  String ofReplaceBanner(String name, int rows, int qty);

  /// No description provided for @ofReplaceDo.
  ///
  /// In ja, this message translates to:
  /// **'この内容で差し替える'**
  String get ofReplaceDo;

  /// No description provided for @ofReplaceQ.
  ///
  /// In ja, this message translates to:
  /// **'出荷内容を差し替えますか？'**
  String get ofReplaceQ;

  /// No description provided for @ofReplaceSummary.
  ///
  /// In ja, this message translates to:
  /// **'追加 {added}品目・外れる {removed}品目・数量が変わる {changed}品目'**
  String ofReplaceSummary(int added, int removed, int changed);

  /// No description provided for @ofReplaceAdded.
  ///
  /// In ja, this message translates to:
  /// **'追加される商品'**
  String get ofReplaceAdded;

  /// No description provided for @ofReplaceRemoved.
  ///
  /// In ja, this message translates to:
  /// **'外れる商品'**
  String get ofReplaceRemoved;

  /// No description provided for @ofReplaceChanged.
  ///
  /// In ja, this message translates to:
  /// **'数量が変わる商品'**
  String get ofReplaceChanged;

  /// No description provided for @ofReplaceKeeps.
  ///
  /// In ja, this message translates to:
  /// **'前の中身は記録として残ります。キープ（引当）と不足の確認は新しい中身で計算し直されます。総重量の商品の重さは自動で変わります。ダンボールの数・梱包材は「梱包・総重量」で見直してください。'**
  String get ofReplaceKeeps;

  /// No description provided for @ofReplaced.
  ///
  /// In ja, this message translates to:
  /// **'出荷内容を差し替えました'**
  String get ofReplaced;

  /// No description provided for @ofEditLines.
  ///
  /// In ja, this message translates to:
  /// **'中身を直す'**
  String get ofEditLines;

  /// No description provided for @ofEditLinesDone.
  ///
  /// In ja, this message translates to:
  /// **'直し終わる'**
  String get ofEditLinesDone;

  /// No description provided for @ofEditHint.
  ///
  /// In ja, this message translates to:
  /// **'変更はすぐ保存されます。「出荷する」のチェックを外すと、その行は出荷もキープもしません（行は残るので戻せます）。数量は数字を押して直します。総重量の商品の重さは自動で変わります。ダンボールの数・梱包材は「梱包・総重量」で見直してください。'**
  String get ofEditHint;

  /// No description provided for @ofLineShip.
  ///
  /// In ja, this message translates to:
  /// **'出荷する'**
  String get ofLineShip;

  /// No description provided for @ofAddLine.
  ///
  /// In ja, this message translates to:
  /// **'商品を追加'**
  String get ofAddLine;

  /// No description provided for @ofAddLineTitle.
  ///
  /// In ja, this message translates to:
  /// **'追加する商品を選ぶ'**
  String get ofAddLineTitle;

  /// No description provided for @ofAddLineQty.
  ///
  /// In ja, this message translates to:
  /// **'{name} の数量'**
  String ofAddLineQty(String name);

  /// No description provided for @ofLineEdited.
  ///
  /// In ja, this message translates to:
  /// **'出荷内容を直しました'**
  String get ofLineEdited;

  /// No description provided for @ofLineQtyTitle.
  ///
  /// In ja, this message translates to:
  /// **'行 {row} の数量'**
  String ofLineQtyTitle(int row);

  /// No description provided for @ofCurrencyEdit.
  ///
  /// In ja, this message translates to:
  /// **'通貨・レート'**
  String get ofCurrencyEdit;

  /// No description provided for @ofCurrencyEditTitle.
  ///
  /// In ja, this message translates to:
  /// **'価格の通貨とレート'**
  String get ofCurrencyEditTitle;

  /// No description provided for @ofCurrencyEditAll.
  ///
  /// In ja, this message translates to:
  /// **'すべての行をこの通貨にする'**
  String get ofCurrencyEditAll;

  /// No description provided for @ofCurrencyEditKeep.
  ///
  /// In ja, this message translates to:
  /// **'行ごとの通貨はそのまま'**
  String get ofCurrencyEditKeep;

  /// No description provided for @ofCurrencyEditRowHint.
  ///
  /// In ja, this message translates to:
  /// **'行ごとに変えるときは「中身を直す」を開き、価格の数字を押すと 円 → 元 → ドル と切り替わります。'**
  String get ofCurrencyEditRowHint;

  /// No description provided for @ofCurrencySaved.
  ///
  /// In ja, this message translates to:
  /// **'通貨とレートを保存しました'**
  String get ofCurrencySaved;

  /// No description provided for @ofErrNotEditable.
  ///
  /// In ja, this message translates to:
  /// **'この出庫は出庫済みか取り消し済みのため、中身を直せません。直すときは「出庫予定に戻す」を使ってください。'**
  String get ofErrNotEditable;

  /// No description provided for @obChooseFirst.
  ///
  /// In ja, this message translates to:
  /// **'先に商品をチェックで選んでください'**
  String get obChooseFirst;

  /// No description provided for @obCreateQ.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定として登録しますか？'**
  String get obCreateQ;

  /// No description provided for @obCreateBody.
  ///
  /// In ja, this message translates to:
  /// **'{n}品目・合計 {qty}個を、出庫予定日「{day}」で登録します。在庫はキープされ、実際に出したときに「出庫した」で在庫から引きます。'**
  String obCreateBody(int n, int qty, String day);

  /// No description provided for @obOverWarn.
  ///
  /// In ja, this message translates to:
  /// **'出せる数を超えている商品が {n} 品目あります（不足として表示されます）'**
  String obOverWarn(int n);

  /// No description provided for @obProposalName.
  ///
  /// In ja, this message translates to:
  /// **'出荷の提案 {when}'**
  String obProposalName(String when);

  /// No description provided for @obCreatedPlan.
  ///
  /// In ja, this message translates to:
  /// **'{n}品目を出庫予定として登録しました'**
  String obCreatedPlan(int n);

  /// No description provided for @obCreatedPlanTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定として登録しました'**
  String get obCreatedPlanTitle;

  /// No description provided for @obCreatedPlanBody.
  ///
  /// In ja, this message translates to:
  /// **'出荷手配 › 出庫 と出庫カレンダーに出ます。開くと、中身の直し・出荷先カード・梱包と総重量・出庫予定日を決められます。'**
  String get obCreatedPlanBody;

  /// No description provided for @obOpenPlan.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定を開く'**
  String get obOpenPlan;

  /// No description provided for @obProposeChosen.
  ///
  /// In ja, this message translates to:
  /// **'選んだ{n}品目に入れる'**
  String obProposeChosen(int n);

  /// No description provided for @obFillFree.
  ///
  /// In ja, this message translates to:
  /// **'出せる数ぜんぶ'**
  String get obFillFree;

  /// No description provided for @obChooseHint.
  ///
  /// In ja, this message translates to:
  /// **'チェックした商品にだけ入ります。数量を手で入れた商品は自動でチェックされます。'**
  String get obChooseHint;

  /// No description provided for @obMakerAll.
  ///
  /// In ja, this message translates to:
  /// **'すべてのメーカー'**
  String get obMakerAll;

  /// No description provided for @obOnlyStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫があるものだけ'**
  String get obOnlyStock;

  /// No description provided for @obOnlySelected.
  ///
  /// In ja, this message translates to:
  /// **'選んだものだけ（{n}）'**
  String obOnlySelected(int n);

  /// No description provided for @obCheckAllHint.
  ///
  /// In ja, this message translates to:
  /// **'表示中の{n}品目をすべて選ぶ／外す（Shiftを押しながらチェックで範囲選択）'**
  String obCheckAllHint(int n);

  /// No description provided for @obNoProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーに商品がありません'**
  String get obNoProducts;

  /// No description provided for @obStockKeepLine.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {onHand}・キープ {kept}・出せる数 {free}'**
  String obStockKeepLine(int onHand, int kept, int free);

  /// No description provided for @wlIntro.
  ///
  /// In ja, this message translates to:
  /// **'エンド客（下流）からの入荷の希望や、今後の計画をリストにします。リストごとに依頼元と希望時期を入れ、エンド客のファイルを読み込むか、商品ライブラリーの商品をチェックで選んで数量を決めます。進行中のリストは「まとめ」で商品ごとに合計され、在庫・キープと比べて足りない数が分かります。'**
  String get wlIntro;

  /// No description provided for @wlTabLists.
  ///
  /// In ja, this message translates to:
  /// **'リスト'**
  String get wlTabLists;

  /// No description provided for @wlTabSummary.
  ///
  /// In ja, this message translates to:
  /// **'まとめ'**
  String get wlTabSummary;

  /// No description provided for @wlShowClosed.
  ///
  /// In ja, this message translates to:
  /// **'完了したものも表示（{n}）'**
  String wlShowClosed(int n);

  /// No description provided for @wlNoCustomer.
  ///
  /// In ja, this message translates to:
  /// **'（依頼元なし）'**
  String get wlNoCustomer;

  /// No description provided for @wlWantedNone.
  ///
  /// In ja, this message translates to:
  /// **'希望時期 未定'**
  String get wlWantedNone;

  /// No description provided for @wlWantedBy.
  ///
  /// In ja, this message translates to:
  /// **'希望時期（押して決める）'**
  String get wlWantedBy;

  /// No description provided for @wlWantedByIs.
  ///
  /// In ja, this message translates to:
  /// **'希望時期 {date}'**
  String wlWantedByIs(String date);

  /// No description provided for @wlClosedBadge.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get wlClosedBadge;

  /// No description provided for @wlCustomer.
  ///
  /// In ja, this message translates to:
  /// **'依頼元（エンド客）'**
  String get wlCustomer;

  /// No description provided for @wlCustomerHint.
  ///
  /// In ja, this message translates to:
  /// **'名前を入れるか、出荷先カードから選ぶ'**
  String get wlCustomerHint;

  /// No description provided for @wlCustomerCard.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードから選ぶ'**
  String get wlCustomerCard;

  /// No description provided for @wlClose.
  ///
  /// In ja, this message translates to:
  /// **'完了にする'**
  String get wlClose;

  /// No description provided for @wlReopen.
  ///
  /// In ja, this message translates to:
  /// **'進行中に戻す'**
  String get wlReopen;

  /// No description provided for @wlClosed.
  ///
  /// In ja, this message translates to:
  /// **'完了にしました（まとめから外れます）'**
  String get wlClosed;

  /// No description provided for @wlReopened.
  ///
  /// In ja, this message translates to:
  /// **'進行中に戻しました'**
  String get wlReopened;

  /// No description provided for @wlSummaryIntro.
  ///
  /// In ja, this message translates to:
  /// **'進行中のリストを商品ごとに合計します。在庫・キープ（出庫予定など）と比べて、足りない数を出します。商品を押すと、どの依頼元がいつまでにいくつ希望しているかが見られます。'**
  String get wlSummaryIntro;

  /// No description provided for @wlShortOnly.
  ///
  /// In ja, this message translates to:
  /// **'足りないものだけ（{n}）'**
  String wlShortOnly(int n);

  /// No description provided for @wlSummaryTotals.
  ///
  /// In ja, this message translates to:
  /// **'{items}品目・希望 合計 {qty}個・足りない {short}品目'**
  String wlSummaryTotals(int items, int qty, int short);

  /// No description provided for @wlSummaryEmpty.
  ///
  /// In ja, this message translates to:
  /// **'進行中の入荷希望はありません'**
  String get wlSummaryEmpty;

  /// No description provided for @wlWanted.
  ///
  /// In ja, this message translates to:
  /// **'希望 {n}'**
  String wlWanted(int n);

  /// No description provided for @wlShort.
  ///
  /// In ja, this message translates to:
  /// **'足りない {n}'**
  String wlShort(int n);

  /// No description provided for @wlEnough.
  ///
  /// In ja, this message translates to:
  /// **'在庫で足りる'**
  String get wlEnough;

  /// No description provided for @wlCustomers.
  ///
  /// In ja, this message translates to:
  /// **'依頼元 {n}件'**
  String wlCustomers(int n);

  /// No description provided for @wlFirstWanted.
  ///
  /// In ja, this message translates to:
  /// **'いちばん早い希望 {date}'**
  String wlFirstWanted(String date);

  /// No description provided for @wlTabFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから読み込む'**
  String get wlTabFile;

  /// No description provided for @wlTabLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリーから選ぶ'**
  String get wlTabLibrary;

  /// No description provided for @wlFileIntro.
  ///
  /// In ja, this message translates to:
  /// **'エンド客からもらった入荷希望のファイル（Excel・CSV・PDF・画像）をそのまま読み込みます。PDF・画像はAIが読み取ります。JAN・品番で商品ライブラリーと照合し、チェックした行がこのリストに入ります。ライブラリーにない商品も、手入力の商品として入ります。元のファイルと読み取り結果（Excel）はリストと一緒に保存されます。このリストは希望を記録するだけで、商品ライブラリーの在庫数は変わりません。'**
  String get wlFileIntro;

  /// No description provided for @wlStFound.
  ///
  /// In ja, this message translates to:
  /// **'ライブラリーにあり'**
  String get wlStFound;

  /// No description provided for @wlStNew.
  ///
  /// In ja, this message translates to:
  /// **'未登録（手入力で入る）'**
  String get wlStNew;

  /// No description provided for @wlStSeveral.
  ///
  /// In ja, this message translates to:
  /// **'候補が複数'**
  String get wlStSeveral;

  /// No description provided for @wlStNoQty.
  ///
  /// In ja, this message translates to:
  /// **'数量なし'**
  String get wlStNoQty;

  /// No description provided for @wlFilterFound.
  ///
  /// In ja, this message translates to:
  /// **'ライブラリーにあり {n}'**
  String wlFilterFound(int n);

  /// No description provided for @wlFilterNew.
  ///
  /// In ja, this message translates to:
  /// **'未登録 {n}'**
  String wlFilterNew(int n);

  /// No description provided for @wlFilterSeveral.
  ///
  /// In ja, this message translates to:
  /// **'要選択 {n}'**
  String wlFilterSeveral(int n);

  /// No description provided for @wlMatchedCode.
  ///
  /// In ja, this message translates to:
  /// **'品番で照合'**
  String get wlMatchedCode;

  /// No description provided for @wlMatchedPicked.
  ///
  /// In ja, this message translates to:
  /// **'選んだ商品'**
  String get wlMatchedPicked;

  /// No description provided for @wlFileSummary.
  ///
  /// In ja, this message translates to:
  /// **'{rows}行を読み込み · リストに入る {items}品目・{units}個（うち未登録 {fresh}品目）'**
  String wlFileSummary(int rows, int items, int units, int fresh);

  /// No description provided for @wlOriginalLegend.
  ///
  /// In ja, this message translates to:
  /// **'赤い行：リストに入らない行（{n}）'**
  String wlOriginalLegend(int n);

  /// No description provided for @wlSavedFile.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだファイル: {name}'**
  String wlSavedFile(String name);

  /// No description provided for @wlSavedFileView.
  ///
  /// In ja, this message translates to:
  /// **'元のファイルを見る'**
  String get wlSavedFileView;

  /// No description provided for @wlSavedFileDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get wlSavedFileDownload;

  /// No description provided for @wlColWish.
  ///
  /// In ja, this message translates to:
  /// **'希望数'**
  String get wlColWish;

  /// No description provided for @wlFileNotKept.
  ///
  /// In ja, this message translates to:
  /// **'ファイルは保存できませんでした: {why}'**
  String wlFileNotKept(String why);

  /// No description provided for @wlFileBadge.
  ///
  /// In ja, this message translates to:
  /// **'ファイル: {name}'**
  String wlFileBadge(String name);

  /// No description provided for @menuMore.
  ///
  /// In ja, this message translates to:
  /// **'その他'**
  String get menuMore;

  /// No description provided for @obModeFreePct.
  ///
  /// In ja, this message translates to:
  /// **'出せる数の◯%'**
  String get obModeFreePct;

  /// No description provided for @obModeStockPct.
  ///
  /// In ja, this message translates to:
  /// **'在庫の◯%'**
  String get obModeStockPct;

  /// No description provided for @obModeFixed.
  ///
  /// In ja, this message translates to:
  /// **'一律◯個'**
  String get obModeFixed;

  /// No description provided for @obModeAllFree.
  ///
  /// In ja, this message translates to:
  /// **'出せる数ぜんぶ'**
  String get obModeAllFree;

  /// No description provided for @obModeFreePctHint.
  ///
  /// In ja, this message translates to:
  /// **'出せる数（在庫 − キープ）に対する割合です。'**
  String get obModeFreePctHint;

  /// No description provided for @obModeStockPctHint.
  ///
  /// In ja, this message translates to:
  /// **'在庫に対する割合です。出せる数を超えません。'**
  String get obModeStockPctHint;

  /// No description provided for @obModeFixedHint.
  ///
  /// In ja, this message translates to:
  /// **'選んだ商品に同じ数を入れます（出せる数が少ない商品はその数まで）。少ロットの出荷に。'**
  String get obModeFixedHint;

  /// No description provided for @obModeAllFreeHint.
  ///
  /// In ja, this message translates to:
  /// **'出せる数をそのまま入れます。'**
  String get obModeAllFreeHint;

  /// No description provided for @obBulkQty.
  ///
  /// In ja, this message translates to:
  /// **'個数'**
  String get obBulkQty;

  /// No description provided for @obInclude.
  ///
  /// In ja, this message translates to:
  /// **'出庫リストに追加'**
  String get obInclude;

  /// No description provided for @obExclude.
  ///
  /// In ja, this message translates to:
  /// **'出庫リストから外す'**
  String get obExclude;

  /// No description provided for @obOnlyInList.
  ///
  /// In ja, this message translates to:
  /// **'出庫リストに入っている商品だけ'**
  String get obOnlyInList;

  /// No description provided for @obBulkApplied.
  ///
  /// In ja, this message translates to:
  /// **'{n}品目を出庫リストに入れました（合計 {units}個）。数量は直せます。'**
  String obBulkApplied(int n, int units);

  /// No description provided for @rnTitle.
  ///
  /// In ja, this message translates to:
  /// **'メモ・添付ファイル'**
  String get rnTitle;

  /// No description provided for @rnHint.
  ///
  /// In ja, this message translates to:
  /// **'メモを書く（電話の内容、条件、気づいたことなど）'**
  String get rnHint;

  /// No description provided for @rnAttach.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを添付'**
  String get rnAttach;

  /// No description provided for @rnAdd.
  ///
  /// In ja, this message translates to:
  /// **'メモを追加'**
  String get rnAdd;

  /// No description provided for @rnEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだメモはありません'**
  String get rnEmpty;

  /// No description provided for @rnEdit.
  ///
  /// In ja, this message translates to:
  /// **'直す'**
  String get rnEdit;

  /// No description provided for @rnRemove.
  ///
  /// In ja, this message translates to:
  /// **'メモを外す'**
  String get rnRemove;

  /// No description provided for @rnRemoveQ.
  ///
  /// In ja, this message translates to:
  /// **'このメモを外しますか？（添付ファイルも一覧から外れます）'**
  String get rnRemoveQ;

  /// No description provided for @rnAddFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを追加'**
  String get rnAddFile;

  /// No description provided for @rnFileRemoveQ.
  ///
  /// In ja, this message translates to:
  /// **'{name} を外しますか？'**
  String rnFileRemoveQ(String name);

  /// No description provided for @rnPending.
  ///
  /// In ja, this message translates to:
  /// **'添付するファイル {n}件'**
  String rnPending(int n);

  /// No description provided for @rnSaved.
  ///
  /// In ja, this message translates to:
  /// **'メモを保存しました'**
  String get rnSaved;

  /// No description provided for @rnNeedText.
  ///
  /// In ja, this message translates to:
  /// **'メモを書くか、ファイルを選んでください'**
  String get rnNeedText;

  /// No description provided for @rnNotSavedYet.
  ///
  /// In ja, this message translates to:
  /// **'保存するとメモやファイルを付けられます'**
  String get rnNotSavedYet;

  /// No description provided for @wlTabNotes.
  ///
  /// In ja, this message translates to:
  /// **'メモ（{n}）'**
  String wlTabNotes(int n);

  /// No description provided for @wlNotesBadge.
  ///
  /// In ja, this message translates to:
  /// **'メモ {n}'**
  String wlNotesBadge(int n);

  /// No description provided for @osTitle.
  ///
  /// In ja, this message translates to:
  /// **'国外の仮想在庫'**
  String get osTitle;

  /// No description provided for @osIntro.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードごとに、弊社が出荷した記録と、出荷先（パートナー・支店など下流）から知らせてもらった最新の在庫数をまとめます。出庫のときに出荷先カードを選ぶと、出庫済みになった時点でその出荷先に記録されます。推定在庫＝最新の報告数＋報告後に出荷した数。自社の在庫とは別のDBで、自社の在庫は動きません。'**
  String get osIntro;

  /// No description provided for @osTabSites.
  ///
  /// In ja, this message translates to:
  /// **'出荷先ごと'**
  String get osTabSites;

  /// No description provided for @osTabOverview.
  ///
  /// In ja, this message translates to:
  /// **'全出荷先の在庫'**
  String get osTabOverview;

  /// No description provided for @osTabTransfers.
  ///
  /// In ja, this message translates to:
  /// **'国外倉庫（転送分）'**
  String get osTabTransfers;

  /// No description provided for @osAddSite.
  ///
  /// In ja, this message translates to:
  /// **'出荷先を追加'**
  String get osAddSite;

  /// No description provided for @osEditSite.
  ///
  /// In ja, this message translates to:
  /// **'拠点を直す'**
  String get osEditSite;

  /// No description provided for @osKindBranch.
  ///
  /// In ja, this message translates to:
  /// **'自社の支店'**
  String get osKindBranch;

  /// No description provided for @osKindPartner.
  ///
  /// In ja, this message translates to:
  /// **'パートナー会社'**
  String get osKindPartner;

  /// No description provided for @osName.
  ///
  /// In ja, this message translates to:
  /// **'拠点名'**
  String get osName;

  /// No description provided for @osCountry.
  ///
  /// In ja, this message translates to:
  /// **'国'**
  String get osCountry;

  /// No description provided for @osCity.
  ///
  /// In ja, this message translates to:
  /// **'都市'**
  String get osCity;

  /// No description provided for @osContact.
  ///
  /// In ja, this message translates to:
  /// **'担当・連絡先'**
  String get osContact;

  /// No description provided for @osNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get osNote;

  /// No description provided for @osNameRequired.
  ///
  /// In ja, this message translates to:
  /// **'拠点名を入れてください'**
  String get osNameRequired;

  /// No description provided for @osNoSites.
  ///
  /// In ja, this message translates to:
  /// **'まだ拠点がありません。「拠点を追加」から始めてください。'**
  String get osNoSites;

  /// No description provided for @osNoStock.
  ///
  /// In ja, this message translates to:
  /// **'まだ在庫の報告がありません'**
  String get osNoStock;

  /// No description provided for @osLatest.
  ///
  /// In ja, this message translates to:
  /// **'{date} 時点 · {n}品目・{units}'**
  String osLatest(String date, int n, String units);

  /// No description provided for @osArchive.
  ///
  /// In ja, this message translates to:
  /// **'使わない拠点にする'**
  String get osArchive;

  /// No description provided for @osUnarchive.
  ///
  /// In ja, this message translates to:
  /// **'使う拠点に戻す'**
  String get osUnarchive;

  /// No description provided for @osShowArchived.
  ///
  /// In ja, this message translates to:
  /// **'使わない拠点も表示'**
  String get osShowArchived;

  /// No description provided for @osArchivedBadge.
  ///
  /// In ja, this message translates to:
  /// **'使っていない'**
  String get osArchivedBadge;

  /// No description provided for @osTabStock.
  ///
  /// In ja, this message translates to:
  /// **'最新の報告'**
  String get osTabStock;

  /// No description provided for @osTabImport.
  ///
  /// In ja, this message translates to:
  /// **'報告を読み込む'**
  String get osTabImport;

  /// No description provided for @osTabHistory.
  ///
  /// In ja, this message translates to:
  /// **'報告の履歴'**
  String get osTabHistory;

  /// No description provided for @osAsOf.
  ///
  /// In ja, this message translates to:
  /// **'在庫の日付'**
  String get osAsOf;

  /// No description provided for @osAsOfIs.
  ///
  /// In ja, this message translates to:
  /// **'在庫の日付: {date}'**
  String osAsOfIs(String date);

  /// No description provided for @osImportIntro.
  ///
  /// In ja, this message translates to:
  /// **'出荷先（下流）から届いた最新の在庫数のファイル（Excel・CSV・PDF・写真）を読み込みます。Excel・CSVは列で読み取り（分からない見出しはAIが判定）、PDF・写真はAIが読み取ります。左の元のファイルと見比べて、チェックした行を「在庫の報告」として登録します。元のファイルと読み取り結果（Excel）は証拠として残ります。報告に載っていない商品は0として扱います。'**
  String get osImportIntro;

  /// No description provided for @osPick.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選ぶ（Excel・CSV・PDF・写真）'**
  String get osPick;

  /// No description provided for @osAiReading.
  ///
  /// In ja, this message translates to:
  /// **'AIが読み取っています…'**
  String get osAiReading;

  /// No description provided for @osAiColumns.
  ///
  /// In ja, this message translates to:
  /// **'AIで列を判定'**
  String get osAiColumns;

  /// No description provided for @osAiColumnsDone.
  ///
  /// In ja, this message translates to:
  /// **'AIが列を判定しました（{n}列）'**
  String osAiColumnsDone(int n);

  /// No description provided for @osReadByAi.
  ///
  /// In ja, this message translates to:
  /// **'AIで読み取り'**
  String get osReadByAi;

  /// No description provided for @osReadBySheet.
  ///
  /// In ja, this message translates to:
  /// **'列で読み取り'**
  String get osReadBySheet;

  /// No description provided for @osAiFailed.
  ///
  /// In ja, this message translates to:
  /// **'AIで読み取れませんでした: {why}'**
  String osAiFailed(String why);

  /// No description provided for @osRows.
  ///
  /// In ja, this message translates to:
  /// **'{n}行を読み取り · 登録する {on}行・合計 {units}'**
  String osRows(int n, int on, String units);

  /// No description provided for @osRegister.
  ///
  /// In ja, this message translates to:
  /// **'在庫の報告として登録（{n}行）'**
  String osRegister(int n);

  /// No description provided for @osRegistered.
  ///
  /// In ja, this message translates to:
  /// **'{site} の在庫を登録しました（{n}行）'**
  String osRegistered(String site, int n);

  /// No description provided for @osOursBadge.
  ///
  /// In ja, this message translates to:
  /// **'自社ライブラリーにあり'**
  String get osOursBadge;

  /// No description provided for @osColName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get osColName;

  /// No description provided for @osColQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get osColQty;

  /// No description provided for @osColSites.
  ///
  /// In ja, this message translates to:
  /// **'拠点ごと'**
  String get osColSites;

  /// No description provided for @osColTotal.
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get osColTotal;

  /// No description provided for @osSearch.
  ///
  /// In ja, this message translates to:
  /// **'商品名・JAN・品番・メーカーで検索'**
  String get osSearch;

  /// No description provided for @osOverviewEmpty.
  ///
  /// In ja, this message translates to:
  /// **'在庫のある拠点がまだありません'**
  String get osOverviewEmpty;

  /// No description provided for @osUndo.
  ///
  /// In ja, this message translates to:
  /// **'この読み込みを取り消す'**
  String get osUndo;

  /// No description provided for @osUndoQ.
  ///
  /// In ja, this message translates to:
  /// **'{date} 時点の読み込みを取り消しますか？（その前の読み込みがこの拠点の在庫に戻ります）'**
  String osUndoQ(String date);

  /// No description provided for @osUndone.
  ///
  /// In ja, this message translates to:
  /// **'取り消し済み'**
  String get osUndone;

  /// No description provided for @osNow.
  ///
  /// In ja, this message translates to:
  /// **'現在の在庫'**
  String get osNow;

  /// No description provided for @osFileView.
  ///
  /// In ja, this message translates to:
  /// **'元のファイル'**
  String get osFileView;

  /// No description provided for @osQtyEdit.
  ///
  /// In ja, this message translates to:
  /// **'数量を直す'**
  String get osQtyEdit;

  /// No description provided for @osSaved.
  ///
  /// In ja, this message translates to:
  /// **'拠点を保存しました'**
  String get osSaved;

  /// No description provided for @rdReadResult.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果（Excel）'**
  String get rdReadResult;

  /// No description provided for @rdSuffix.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果'**
  String get rdSuffix;

  /// No description provided for @rdAiReading.
  ///
  /// In ja, this message translates to:
  /// **'AIがファイルを読み取っています…'**
  String get rdAiReading;

  /// No description provided for @rdAiFailed.
  ///
  /// In ja, this message translates to:
  /// **'AIで読み取れませんでした: {why}'**
  String rdAiFailed(String why);

  /// No description provided for @rdByAi.
  ///
  /// In ja, this message translates to:
  /// **'AIで読み取り（PDF・画像）'**
  String get rdByAi;

  /// No description provided for @rdNotKept.
  ///
  /// In ja, this message translates to:
  /// **'読み取り結果のExcelを保存できませんでした: {why}'**
  String rdNotKept(String why);

  /// No description provided for @wlNoStockChange.
  ///
  /// In ja, this message translates to:
  /// **'このリストは希望を記録するだけです。商品ライブラリーの在庫数や引当は変わりません（在庫の数は参考として表示しています）。'**
  String get wlNoStockChange;

  /// No description provided for @wlReadIncluded.
  ///
  /// In ja, this message translates to:
  /// **'対象'**
  String get wlReadIncluded;

  /// No description provided for @osNoReport.
  ///
  /// In ja, this message translates to:
  /// **'報告なし'**
  String get osNoReport;

  /// No description provided for @osDefaultBadge.
  ///
  /// In ja, this message translates to:
  /// **'デフォルト'**
  String get osDefaultBadge;

  /// No description provided for @osCardIs.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カード: {name}'**
  String osCardIs(String name);

  /// No description provided for @osShippedLine.
  ///
  /// In ja, this message translates to:
  /// **'出荷 {n}回・{units}'**
  String osShippedLine(int n, String units);

  /// No description provided for @osLastShipped.
  ///
  /// In ja, this message translates to:
  /// **'最終出荷 {date}'**
  String osLastShipped(String date);

  /// No description provided for @osEstimateLine.
  ///
  /// In ja, this message translates to:
  /// **'推定在庫 {n}品目・{units}'**
  String osEstimateLine(int n, String units);

  /// No description provided for @osTabEstimate.
  ///
  /// In ja, this message translates to:
  /// **'推定在庫'**
  String get osTabEstimate;

  /// No description provided for @osTabShipments.
  ///
  /// In ja, this message translates to:
  /// **'出荷の記録'**
  String get osTabShipments;

  /// No description provided for @osTabTrend.
  ///
  /// In ja, this message translates to:
  /// **'推移・分析'**
  String get osTabTrend;

  /// No description provided for @osColShippedTotal.
  ///
  /// In ja, this message translates to:
  /// **'出荷累計'**
  String get osColShippedTotal;

  /// No description provided for @osColReported.
  ///
  /// In ja, this message translates to:
  /// **'最終報告'**
  String get osColReported;

  /// No description provided for @osColSince.
  ///
  /// In ja, this message translates to:
  /// **'報告後の出荷'**
  String get osColSince;

  /// No description provided for @osColEstimate.
  ///
  /// In ja, this message translates to:
  /// **'推定在庫'**
  String get osColEstimate;

  /// No description provided for @osEstimateHelp.
  ///
  /// In ja, this message translates to:
  /// **'推定在庫＝最新の報告数＋報告日より後に出荷した数（報告がまだなら出荷累計）。報告に載っていない商品は0として扱います。報告日より後の出荷には、まだ届いていない輸送中の分も入ります。'**
  String get osEstimateHelp;

  /// No description provided for @osEstimateTotal.
  ///
  /// In ja, this message translates to:
  /// **'{n}品目・合計 {units}'**
  String osEstimateTotal(int n, String units);

  /// No description provided for @osNoShipments.
  ///
  /// In ja, this message translates to:
  /// **'この出荷先に出庫済みの出荷はまだありません。出庫のときにこの出荷先カードを選ぶと、出庫済みになった時点でここに記録されます。'**
  String get osNoShipments;

  /// No description provided for @osShipmentsTotal.
  ///
  /// In ja, this message translates to:
  /// **'出荷 {n}回・合計 {units}'**
  String osShipmentsTotal(int n, String units);

  /// No description provided for @osOpenOutbound.
  ///
  /// In ja, this message translates to:
  /// **'出庫を開く'**
  String get osOpenOutbound;

  /// No description provided for @osByProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品別'**
  String get osByProduct;

  /// No description provided for @osByMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー別'**
  String get osByMaker;

  /// No description provided for @osTrendEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ出荷も報告もありません'**
  String get osTrendEmpty;

  /// No description provided for @osTrendHelp.
  ///
  /// In ja, this message translates to:
  /// **'出荷すると在庫が増え、報告があるとその数になります。報告と報告の間で「期首＋出荷−期末」を「減った数」（売れた・使われた数）として計算し、月ごとに日割りで配分します。'**
  String get osTrendHelp;

  /// No description provided for @osTrendLegend.
  ///
  /// In ja, this message translates to:
  /// **'線は推定在庫。オレンジの点は報告のあった日です。'**
  String get osTrendLegend;

  /// No description provided for @osShippedOn.
  ///
  /// In ja, this message translates to:
  /// **'出荷: {name}'**
  String osShippedOn(String name);

  /// No description provided for @osReportedOn.
  ///
  /// In ja, this message translates to:
  /// **'報告: {name}'**
  String osReportedOn(String name);

  /// No description provided for @osPeriods.
  ///
  /// In ja, this message translates to:
  /// **'報告の間に減った数'**
  String get osPeriods;

  /// No description provided for @osPeriodsNone.
  ///
  /// In ja, this message translates to:
  /// **'在庫の報告が入ると計算できます'**
  String get osPeriodsNone;

  /// No description provided for @osPeriod.
  ///
  /// In ja, this message translates to:
  /// **'期間'**
  String get osPeriod;

  /// No description provided for @osColStart.
  ///
  /// In ja, this message translates to:
  /// **'期首'**
  String get osColStart;

  /// No description provided for @osColShippedIn.
  ///
  /// In ja, this message translates to:
  /// **'期間中の出荷'**
  String get osColShippedIn;

  /// No description provided for @osColEnd.
  ///
  /// In ja, this message translates to:
  /// **'期末（報告）'**
  String get osColEnd;

  /// No description provided for @osColUsed.
  ///
  /// In ja, this message translates to:
  /// **'減った数'**
  String get osColUsed;

  /// No description provided for @osColPerMonth.
  ///
  /// In ja, this message translates to:
  /// **'月あたり'**
  String get osColPerMonth;

  /// No description provided for @osMonthly.
  ///
  /// In ja, this message translates to:
  /// **'月ごとの減り（日割り）'**
  String get osMonthly;

  /// No description provided for @themeMenu.
  ///
  /// In ja, this message translates to:
  /// **'デザイン'**
  String get themeMenu;

  /// No description provided for @themeStyleHeader.
  ///
  /// In ja, this message translates to:
  /// **'デザイン'**
  String get themeStyleHeader;

  /// No description provided for @themeModeHeader.
  ///
  /// In ja, this message translates to:
  /// **'明るさ'**
  String get themeModeHeader;

  /// No description provided for @themeNeutral.
  ///
  /// In ja, this message translates to:
  /// **'シンプル'**
  String get themeNeutral;

  /// No description provided for @themeNeutralHint.
  ///
  /// In ja, this message translates to:
  /// **'白黒の落ち着いた画面（Neutral）'**
  String get themeNeutralHint;

  /// No description provided for @themeMatcha.
  ///
  /// In ja, this message translates to:
  /// **'ナチュラル'**
  String get themeMatcha;

  /// No description provided for @themeMatchaHint.
  ///
  /// In ja, this message translates to:
  /// **'抹茶の緑とクリーム色（Matcha）'**
  String get themeMatchaHint;

  /// No description provided for @themeStone.
  ///
  /// In ja, this message translates to:
  /// **'ビジネス'**
  String get themeStone;

  /// No description provided for @themeStoneHint.
  ///
  /// In ja, this message translates to:
  /// **'青みの灰色、角が控えめ（Stone）'**
  String get themeStoneHint;

  /// No description provided for @themeChocolate.
  ///
  /// In ja, this message translates to:
  /// **'あたたか'**
  String get themeChocolate;

  /// No description provided for @themeChocolateHint.
  ///
  /// In ja, this message translates to:
  /// **'茶色とベージュ、見出しは明朝風（Chocolate）'**
  String get themeChocolateHint;

  /// No description provided for @themeY2k.
  ///
  /// In ja, this message translates to:
  /// **'ポップ'**
  String get themeY2k;

  /// No description provided for @themeY2kHint.
  ///
  /// In ja, this message translates to:
  /// **'藤色の背景、角ばった線（Y2K）'**
  String get themeY2kHint;

  /// No description provided for @themeModeSystem.
  ///
  /// In ja, this message translates to:
  /// **'端末に合わせる'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In ja, this message translates to:
  /// **'ライト'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In ja, this message translates to:
  /// **'ダーク'**
  String get themeModeDark;

  /// No description provided for @ofErrCardRequired.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードが選ばれていません。出荷先カードを選んでから出庫してください。'**
  String get ofErrCardRequired;

  /// No description provided for @ofCardRequiredNote.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードを選ぶまで「出庫した」は押せません。夜の自動出庫もしません。'**
  String get ofCardRequiredNote;

  /// No description provided for @ofConfirmCard.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カード'**
  String get ofConfirmCard;

  /// No description provided for @ofConfirmCardNone.
  ///
  /// In ja, this message translates to:
  /// **'未選択（出庫には必須）'**
  String get ofConfirmCardNone;

  /// No description provided for @ofPostNeedsCard.
  ///
  /// In ja, this message translates to:
  /// **'出庫するには出荷先カードを選んでください（出庫予定として登録するなら後で選べます）。'**
  String get ofPostNeedsCard;

  /// No description provided for @ofCardRequiredHint.
  ///
  /// In ja, this message translates to:
  /// **'出庫には出荷先カードが必須です'**
  String get ofCardRequiredHint;

  /// No description provided for @ofEditCardLabel.
  ///
  /// In ja, this message translates to:
  /// **'出荷先'**
  String get ofEditCardLabel;

  /// No description provided for @ofNoCardTag.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カード未選択'**
  String get ofNoCardTag;

  /// No description provided for @pfTitle.
  ///
  /// In ja, this message translates to:
  /// **'月ごとの収益（すべての出荷から）'**
  String get pfTitle;

  /// No description provided for @pfHelp.
  ///
  /// In ja, this message translates to:
  /// **'出庫済みのすべての出荷明細（在庫外出荷も含む）について、出荷した額（税抜）から、その日の仕入値を引いて月ごとに足しています。仕入値は「仕入れ値の履歴」（取り込んだ請求書・手入力）から、出荷日以前で最も新しいもの（なければその後で最初のもの）を使います。元はその出荷明細のレートで円にします。'**
  String get pfHelp;

  /// No description provided for @pfPeriod.
  ///
  /// In ja, this message translates to:
  /// **'{n}か月'**
  String pfPeriod(int n);

  /// No description provided for @pfMeasureProfit.
  ///
  /// In ja, this message translates to:
  /// **'収益'**
  String get pfMeasureProfit;

  /// No description provided for @pfMeasureRevenue.
  ///
  /// In ja, this message translates to:
  /// **'売上'**
  String get pfMeasureRevenue;

  /// No description provided for @pfMeasureCost.
  ///
  /// In ja, this message translates to:
  /// **'費用（仕入＋手数料＋輸送費）'**
  String get pfMeasureCost;

  /// No description provided for @pfAllMakers.
  ///
  /// In ja, this message translates to:
  /// **'すべてのメーカー'**
  String get pfAllMakers;

  /// No description provided for @pfSearch.
  ///
  /// In ja, this message translates to:
  /// **'商品で絞り込む（名前・JAN）'**
  String get pfSearch;

  /// No description provided for @pfTotals.
  ///
  /// In ja, this message translates to:
  /// **'期間の合計　売上 {revenue}　原価 {cost}　収益 {profit}　利益率 {margin}'**
  String pfTotals(String revenue, String cost, String profit, String margin);

  /// No description provided for @pfNoCost.
  ///
  /// In ja, this message translates to:
  /// **'仕入値がわからない {qty}個（売上 {yen}）は収益に入れていません。商品詳細の「仕入れ値の履歴」で仕入値を入れると計算されます。'**
  String pfNoCost(int qty, String yen);

  /// No description provided for @pfNoPrice.
  ///
  /// In ja, this message translates to:
  /// **'レートが決まっていない通貨の {qty}個は円にできず、売上に入っていません（出荷明細の「通貨・レート」で入れられます）。'**
  String pfNoPrice(int qty);

  /// No description provided for @pfColMonth.
  ///
  /// In ja, this message translates to:
  /// **'月'**
  String get pfColMonth;

  /// No description provided for @pfColQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get pfColQty;

  /// No description provided for @pfColMargin.
  ///
  /// In ja, this message translates to:
  /// **'利益率'**
  String get pfColMargin;

  /// No description provided for @pfColNoCost.
  ///
  /// In ja, this message translates to:
  /// **'仕入値なし'**
  String get pfColNoCost;

  /// No description provided for @pfProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品ごと（期間の合計・収益の多い順）'**
  String get pfProducts;

  /// No description provided for @pfEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この期間に出庫済みの出荷はまだありません。'**
  String get pfEmpty;

  /// No description provided for @pfNoPermission.
  ///
  /// In ja, this message translates to:
  /// **'仕入値を見る権限がないため、収益は表示できません。'**
  String get pfNoPermission;

  /// No description provided for @pfTooltip.
  ///
  /// In ja, this message translates to:
  /// **'{month}\n売上 {revenue}\n原価 {cost}\n収益 {profit}'**
  String pfTooltip(String month, String revenue, String cost, String profit);

  /// No description provided for @pfShowMore.
  ///
  /// In ja, this message translates to:
  /// **'ほか {n}商品'**
  String pfShowMore(int n);

  /// No description provided for @rqErrReceiptPrice.
  ///
  /// In ja, this message translates to:
  /// **'仕入単価がない行があります（{rows}行目）。入荷では仕入単価が必須です（システム管理者が「必須項目の設定」で変えられます）。'**
  String rqErrReceiptPrice(String rows);

  /// No description provided for @rqErrShipPrice.
  ///
  /// In ja, this message translates to:
  /// **'出荷単価がない行があります（{rows}行目）。出庫・在庫外出荷では各行の単価が必須です。「中身を直す」で入れてください。'**
  String rqErrShipPrice(String rows);

  /// No description provided for @rqErrShipRate.
  ///
  /// In ja, this message translates to:
  /// **'元の行がありますが、レート（1元＝?円）が決まっていません。「通貨・レート」で入れてください。'**
  String get rqErrShipRate;

  /// No description provided for @featRequirements.
  ///
  /// In ja, this message translates to:
  /// **'必須項目の設定'**
  String get featRequirements;

  /// No description provided for @featRequirementsDesc.
  ///
  /// In ja, this message translates to:
  /// **'入荷・出荷などの作業ごとに何が必須かを一覧し、システム管理者が必須の一部をゆるめられます。'**
  String get featRequirementsDesc;

  /// No description provided for @rqIntro.
  ///
  /// In ja, this message translates to:
  /// **'作業ごとに、登録や出庫の前にそろっている必要があるものです。「固定」はシステムの正しさのために外せないもの、スイッチがあるものはシステム管理者が必須を外せます。外すと、その数字が抜けたまま進めるようになり、月ごとの収益などの計算からその分が漏れます。'**
  String get rqIntro;

  /// No description provided for @rqOnlyAdmin.
  ///
  /// In ja, this message translates to:
  /// **'変更できるのはシステム管理者だけです。'**
  String get rqOnlyAdmin;

  /// No description provided for @rqRequired.
  ///
  /// In ja, this message translates to:
  /// **'必須'**
  String get rqRequired;

  /// No description provided for @rqOptional.
  ///
  /// In ja, this message translates to:
  /// **'任意'**
  String get rqOptional;

  /// No description provided for @rqFixed.
  ///
  /// In ja, this message translates to:
  /// **'固定'**
  String get rqFixed;

  /// No description provided for @rqDefault.
  ///
  /// In ja, this message translates to:
  /// **'初期設定'**
  String get rqDefault;

  /// No description provided for @rqChanged.
  ///
  /// In ja, this message translates to:
  /// **'{name}が{at}に変更'**
  String rqChanged(String name, String at);

  /// No description provided for @rqRelaxQ.
  ///
  /// In ja, this message translates to:
  /// **'「{item}」を必須から外しますか？'**
  String rqRelaxQ(String item);

  /// No description provided for @rqRelaxBody.
  ///
  /// In ja, this message translates to:
  /// **'外すと、この数字がないままでも作業が進みます。月ごとの収益の計算からその分が漏れます。'**
  String get rqRelaxBody;

  /// No description provided for @rqRelax.
  ///
  /// In ja, this message translates to:
  /// **'必須から外す'**
  String get rqRelax;

  /// No description provided for @rqSaved.
  ///
  /// In ja, this message translates to:
  /// **'「{item}」を{state}にしました'**
  String rqSaved(String item, String state);

  /// No description provided for @rqOpReceipt.
  ///
  /// In ja, this message translates to:
  /// **'入荷（仕入先のファイル・発注の取込）'**
  String get rqOpReceipt;

  /// No description provided for @rqOpUnplanned.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get rqOpUnplanned;

  /// No description provided for @rqOpInspection.
  ///
  /// In ja, this message translates to:
  /// **'検品'**
  String get rqOpInspection;

  /// No description provided for @rqOpPlan.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定の登録'**
  String get rqOpPlan;

  /// No description provided for @rqOpShip.
  ///
  /// In ja, this message translates to:
  /// **'出庫（出庫済みにする）'**
  String get rqOpShip;

  /// No description provided for @rqOpProxy.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷'**
  String get rqOpProxy;

  /// No description provided for @rqOpAdjust.
  ///
  /// In ja, this message translates to:
  /// **'在庫調整・棚卸'**
  String get rqOpAdjust;

  /// No description provided for @rqReceiptPrice.
  ///
  /// In ja, this message translates to:
  /// **'各行の仕入単価'**
  String get rqReceiptPrice;

  /// No description provided for @rqReceiptPriceHint.
  ///
  /// In ja, this message translates to:
  /// **'税抜単価（なければ税込単価、金額÷数量）。月ごとの収益の原価になります。'**
  String get rqReceiptPriceHint;

  /// No description provided for @rqShipPrice.
  ///
  /// In ja, this message translates to:
  /// **'各行の出荷単価'**
  String get rqShipPrice;

  /// No description provided for @rqShipPriceHint.
  ///
  /// In ja, this message translates to:
  /// **'出荷明細の単価（なければ金額）。月ごとの収益の売上になります。出庫済みにする時と、在庫外出荷を記録する時に確かめます。'**
  String get rqShipPriceHint;

  /// No description provided for @rqShipRate.
  ///
  /// In ja, this message translates to:
  /// **'元の行のレート（1元＝?円）'**
  String get rqShipRate;

  /// No description provided for @rqShipRateHint.
  ///
  /// In ja, this message translates to:
  /// **'元で書かれた行を円にするため。出荷明細の「通貨・レート」で入れます。'**
  String get rqShipRateHint;

  /// No description provided for @rqShipCard.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カード'**
  String get rqShipCard;

  /// No description provided for @rqShipCardHint.
  ///
  /// In ja, this message translates to:
  /// **'どこへ出したか。国外の仮想在庫やパッキングリスト・輸出書類が使います。'**
  String get rqShipCardHint;

  /// No description provided for @rqFixedWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫'**
  String get rqFixedWarehouse;

  /// No description provided for @rqFixedJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN（商品ライブラリーにある商品だけ在庫に入る・出る）'**
  String get rqFixedJan;

  /// No description provided for @rqFixedQty.
  ///
  /// In ja, this message translates to:
  /// **'数量（0以上）'**
  String get rqFixedQty;

  /// No description provided for @rqFixedUnplannedPrice.
  ///
  /// In ja, this message translates to:
  /// **'仕入単価は後から届く請求書で決まります（請求書待ち）'**
  String get rqFixedUnplannedPrice;

  /// No description provided for @rqFixedInspect.
  ///
  /// In ja, this message translates to:
  /// **'検品完了にした数だけ在庫に入る'**
  String get rqFixedInspect;

  /// No description provided for @rqFixedPlanDay.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定日（未定でも登録できる）'**
  String get rqFixedPlanDay;

  /// No description provided for @rqFixedShipCheck.
  ///
  /// In ja, this message translates to:
  /// **'「実際に倉庫から出した」のチェック'**
  String get rqFixedShipCheck;

  /// No description provided for @rqFixedShipDay.
  ///
  /// In ja, this message translates to:
  /// **'出庫日は今日以前'**
  String get rqFixedShipDay;

  /// No description provided for @rqFixedPrincipal.
  ///
  /// In ja, this message translates to:
  /// **'委託先（他社の倉庫から出荷・自社の在庫は動かない）'**
  String get rqFixedPrincipal;

  /// No description provided for @rqFixedAdjustConfirm.
  ///
  /// In ja, this message translates to:
  /// **'確認してから反映（取り消せない）'**
  String get rqFixedAdjustConfirm;

  /// No description provided for @ofSkippedRows.
  ///
  /// In ja, this message translates to:
  /// **'読み込まなかった行 {n}件（{rows}行目）：数量・JAN・品番のどれもないため（合計・小計・備考の行など）'**
  String ofSkippedRows(int n, String rows);

  /// No description provided for @ofSkippedTip.
  ///
  /// In ja, this message translates to:
  /// **'読み込まなかった行の中身'**
  String get ofSkippedTip;

  /// No description provided for @ofNoHeading.
  ///
  /// In ja, this message translates to:
  /// **'このシートに見出しの行が見つかりません（「JAN」「品番」「数量」などの見出しが必要です）。'**
  String get ofNoHeading;

  /// No description provided for @ofMissingQty.
  ///
  /// In ja, this message translates to:
  /// **'「数量」の列が見つかりません。'**
  String get ofMissingQty;

  /// No description provided for @ofMissingJanCode.
  ///
  /// In ja, this message translates to:
  /// **'「JAN」の列も「品番」の列も見つかりません。'**
  String get ofMissingJanCode;

  /// No description provided for @ofNotUsableTail.
  ///
  /// In ja, this message translates to:
  /// **'列の割り当てで指定するか、別のシートを選んでください。'**
  String get ofNotUsableTail;

  /// No description provided for @ofNoRowsUnder.
  ///
  /// In ja, this message translates to:
  /// **'見出しの下に、数量・JAN・品番のある行がありません。'**
  String get ofNoRowsUnder;

  /// No description provided for @ofFileError.
  ///
  /// In ja, this message translates to:
  /// **'このファイルは読み込めませんでした：{reason}'**
  String ofFileError(String reason);

  /// No description provided for @ofFileErrorSheet.
  ///
  /// In ja, this message translates to:
  /// **'.xlsx・.csv として開けませんでした。壊れているか、パスワードが付いている可能性があります。Excelで開いて .xlsx で保存し直してください。'**
  String get ofFileErrorSheet;

  /// No description provided for @ofUnpricedPlan.
  ///
  /// In ja, this message translates to:
  /// **'出荷単価がない行 {n}件（{rows}行目）：出庫・在庫外出荷までに単価が必要です（必須項目）。'**
  String ofUnpricedPlan(int n, String rows);

  /// No description provided for @ofUnpricedNow.
  ///
  /// In ja, this message translates to:
  /// **'出荷単価がない行 {n}件（{rows}行目）：このままでは出庫・記録できません（必須項目）。'**
  String ofUnpricedNow(int n, String rows);

  /// No description provided for @sfNoPriceRows.
  ///
  /// In ja, this message translates to:
  /// **'仕入単価がない行 {n}件：このままでは反映できません。ファイルに単価の列を入れるか、システム管理者が「必須項目の設定」で任意にできます。'**
  String sfNoPriceRows(int n);

  /// No description provided for @sfNotItemsRows.
  ///
  /// In ja, this message translates to:
  /// **'商品ではない行 {n}（{rows}行目。支店名・住所・空行など。無視します）'**
  String sfNotItemsRows(int n, String rows);

  /// No description provided for @rowLabel.
  ///
  /// In ja, this message translates to:
  /// **'{row}行目　{text}'**
  String rowLabel(int row, String text);

  /// No description provided for @pfKindAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get pfKindAll;

  /// No description provided for @pfKindStock.
  ///
  /// In ja, this message translates to:
  /// **'自社在庫から'**
  String get pfKindStock;

  /// No description provided for @pfKindProxy.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷'**
  String get pfKindProxy;

  /// No description provided for @pfColBuy.
  ///
  /// In ja, this message translates to:
  /// **'仕入原価'**
  String get pfColBuy;

  /// No description provided for @pfColFee.
  ///
  /// In ja, this message translates to:
  /// **'委託手数料'**
  String get pfColFee;

  /// No description provided for @pfTotalsFee.
  ///
  /// In ja, this message translates to:
  /// **'　委託手数料 {fee}（費用に含む）'**
  String pfTotalsFee(String fee);

  /// No description provided for @pfSplit.
  ///
  /// In ja, this message translates to:
  /// **'内訳　自社在庫から {stock}　在庫外出荷 {proxy}（手数料・輸送費を引いた後）'**
  String pfSplit(String stock, String proxy);

  /// No description provided for @pfTooltip2.
  ///
  /// In ja, this message translates to:
  /// **'{month}\n売上 {revenue}\n仕入原価 {cost}\n委託手数料 {fee}\n収益 {profit}'**
  String pfTooltip2(
      String month, String revenue, String cost, String fee, String profit);

  /// No description provided for @prFee.
  ///
  /// In ja, this message translates to:
  /// **'委託手数料（円・任意）'**
  String get prFee;

  /// No description provided for @prFeeLabel.
  ///
  /// In ja, this message translates to:
  /// **'委託手数料: {fee}'**
  String prFeeLabel(String fee);

  /// No description provided for @prFeeNone.
  ///
  /// In ja, this message translates to:
  /// **'委託手数料: 未入力'**
  String get prFeeNone;

  /// No description provided for @prFeeEdit.
  ///
  /// In ja, this message translates to:
  /// **'手数料を入れる'**
  String get prFeeEdit;

  /// No description provided for @prFeeHint.
  ///
  /// In ja, this message translates to:
  /// **'他社に払う出荷の手数料です。月ごとの収益で費用として引かれます（行の売上の割合で商品に振り分け）。'**
  String get prFeeHint;

  /// No description provided for @prFeeSaved.
  ///
  /// In ja, this message translates to:
  /// **'委託手数料を保存しました'**
  String get prFeeSaved;

  /// No description provided for @pfColFreight.
  ///
  /// In ja, this message translates to:
  /// **'輸送費'**
  String get pfColFreight;

  /// No description provided for @pfTotalsFreight.
  ///
  /// In ja, this message translates to:
  /// **'　輸送費 {freight}（費用に含む）'**
  String pfTotalsFreight(String freight);

  /// No description provided for @pfTooltip3.
  ///
  /// In ja, this message translates to:
  /// **'{month}\n売上 {revenue}\n仕入原価 {cost}\n委託手数料 {fee}\n輸送費 {freight}\n収益 {profit}'**
  String pfTooltip3(String month, String revenue, String cost, String fee,
      String freight, String profit);

  /// No description provided for @ocFreightLabel.
  ///
  /// In ja, this message translates to:
  /// **'輸送費: {amount}'**
  String ocFreightLabel(String amount);

  /// No description provided for @ocFreightNone.
  ///
  /// In ja, this message translates to:
  /// **'輸送費: 未入力'**
  String get ocFreightNone;

  /// No description provided for @ocEdit.
  ///
  /// In ja, this message translates to:
  /// **'金額・証拠'**
  String get ocEdit;

  /// No description provided for @ocFreightField.
  ///
  /// In ja, this message translates to:
  /// **'輸送費（円・税抜）'**
  String get ocFreightField;

  /// No description provided for @ocFeeField.
  ///
  /// In ja, this message translates to:
  /// **'委託手数料（円・税抜）'**
  String get ocFeeField;

  /// No description provided for @ocFreightHint.
  ///
  /// In ja, this message translates to:
  /// **'運送会社などに払う出荷の費用です（税抜）。月ごとの収益で費用として引かれます（行の売上の割合で商品に振り分け）。出庫済みになるまでは変更できます。請求書が届いたら金額を直して、証拠を付けてください。'**
  String get ocFreightHint;

  /// No description provided for @ocEvidence.
  ///
  /// In ja, this message translates to:
  /// **'証拠（請求書・見積書など）'**
  String get ocEvidence;

  /// No description provided for @ocEvidenceNone.
  ///
  /// In ja, this message translates to:
  /// **'証拠のファイルはまだありません'**
  String get ocEvidenceNone;

  /// No description provided for @ocAddFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを追加'**
  String get ocAddFile;

  /// No description provided for @ocOpen.
  ///
  /// In ja, this message translates to:
  /// **'開く'**
  String get ocOpen;

  /// No description provided for @ocDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get ocDownload;

  /// No description provided for @ocRead.
  ///
  /// In ja, this message translates to:
  /// **'金額を読み取る'**
  String get ocRead;

  /// No description provided for @ocRemove.
  ///
  /// In ja, this message translates to:
  /// **'外す'**
  String get ocRemove;

  /// No description provided for @ocRemoveConfirm.
  ///
  /// In ja, this message translates to:
  /// **'この証拠を外しますか？（ファイルは記録として残ります）'**
  String get ocRemoveConfirm;

  /// No description provided for @ocReading.
  ///
  /// In ja, this message translates to:
  /// **'金額を読み取っています…'**
  String get ocReading;

  /// No description provided for @ocReadDone.
  ///
  /// In ja, this message translates to:
  /// **'読み取った金額: 税抜 {subtotal}／税込 {total}。{used}を入れました。確認して保存してください。'**
  String ocReadDone(String subtotal, String total, String used);

  /// No description provided for @ocUsedSubtotal.
  ///
  /// In ja, this message translates to:
  /// **'税抜'**
  String get ocUsedSubtotal;

  /// No description provided for @ocUsedTotal.
  ///
  /// In ja, this message translates to:
  /// **'税込（税抜が見つからないため）'**
  String get ocUsedTotal;

  /// No description provided for @ocReadNone.
  ///
  /// In ja, this message translates to:
  /// **'金額を読み取れませんでした。手で入れてください。'**
  String get ocReadNone;

  /// No description provided for @ocLocked.
  ///
  /// In ja, this message translates to:
  /// **'出庫済みのため、費用と証拠を変えられるのはシステム管理者だけです。'**
  String get ocLocked;

  /// No description provided for @ocAdminAfterShip.
  ///
  /// In ja, this message translates to:
  /// **'出庫済みです。システム管理者として変更します（記録に残ります）。'**
  String get ocAdminAfterShip;

  /// No description provided for @ocSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get ocSaved;

  /// No description provided for @ocUploaded.
  ///
  /// In ja, this message translates to:
  /// **'{name} を証拠に追加しました'**
  String ocUploaded(String name);

  /// No description provided for @ocFiles.
  ///
  /// In ja, this message translates to:
  /// **'証拠 {count}件'**
  String ocFiles(int count);

  /// No description provided for @ocErrNegative.
  ///
  /// In ja, this message translates to:
  /// **'マイナスの金額は入れられません'**
  String get ocErrNegative;

  /// No description provided for @ocFreightImport.
  ///
  /// In ja, this message translates to:
  /// **'輸送費（円・税抜・任意）'**
  String get ocFreightImport;

  /// No description provided for @ocFreightImportHint.
  ///
  /// In ja, this message translates to:
  /// **'見積の金額で構いません。出庫済みになるまでは詳細画面で直せます。請求書が届いたら金額を直し、証拠を付けてください。'**
  String get ocFreightImportHint;

  /// No description provided for @ocCosts.
  ///
  /// In ja, this message translates to:
  /// **'費用'**
  String get ocCosts;

  /// No description provided for @pfMonth.
  ///
  /// In ja, this message translates to:
  /// **'月'**
  String get pfMonth;

  /// No description provided for @pfAllMonths.
  ///
  /// In ja, this message translates to:
  /// **'すべての月'**
  String get pfAllMonths;

  /// No description provided for @pfMonthChip.
  ///
  /// In ja, this message translates to:
  /// **'{month} だけ表示中'**
  String pfMonthChip(String month);

  /// No description provided for @pfTotalsMonth.
  ///
  /// In ja, this message translates to:
  /// **'{month}の合計　売上 {revenue}　原価 {cost}　収益 {profit}　利益率 {margin}'**
  String pfTotalsMonth(
      String month, String revenue, String cost, String profit, String margin);

  /// No description provided for @pfMonthHint.
  ///
  /// In ja, this message translates to:
  /// **'グラフの棒や表の月を押すと、その月だけを表示します（もう一度押すと戻ります）'**
  String get pfMonthHint;

  /// No description provided for @pfZeroProfit.
  ///
  /// In ja, this message translates to:
  /// **'仕入値がわかる出荷がまだないため、収益の棒は0のままです。「売上」に切り替えると月ごとの売上が見えます。'**
  String get pfZeroProfit;

  /// No description provided for @groupAdministration.
  ///
  /// In ja, this message translates to:
  /// **'管理'**
  String get groupAdministration;

  /// No description provided for @groupAdminOnly.
  ///
  /// In ja, this message translates to:
  /// **'システム管理者のみ'**
  String get groupAdminOnly;

  /// No description provided for @groupAdminOnlyHint.
  ///
  /// In ja, this message translates to:
  /// **'このカテゴリーはシステム管理者だけに表示され、使えます'**
  String get groupAdminOnlyHint;

  /// No description provided for @mvAdminOnly.
  ///
  /// In ja, this message translates to:
  /// **'システム管理者のみ（変更できません）'**
  String get mvAdminOnly;

  /// No description provided for @reportMonth.
  ///
  /// In ja, this message translates to:
  /// **'月'**
  String get reportMonth;

  /// No description provided for @reportMonthAny.
  ///
  /// In ja, this message translates to:
  /// **'月を指定しない（日付で選ぶ）'**
  String get reportMonthAny;

  /// No description provided for @reportColumnFilter.
  ///
  /// In ja, this message translates to:
  /// **'列で絞り込む'**
  String get reportColumnFilter;

  /// No description provided for @reportFilterAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて選ぶ'**
  String get reportFilterAll;

  /// No description provided for @reportFilterNone.
  ///
  /// In ja, this message translates to:
  /// **'すべて外す'**
  String get reportFilterNone;

  /// No description provided for @reportFilterSearch.
  ///
  /// In ja, this message translates to:
  /// **'値を検索'**
  String get reportFilterSearch;

  /// No description provided for @reportFilterApply.
  ///
  /// In ja, this message translates to:
  /// **'絞り込む'**
  String get reportFilterApply;

  /// No description provided for @reportFilterReset.
  ///
  /// In ja, this message translates to:
  /// **'絞り込みを解除'**
  String get reportFilterReset;

  /// No description provided for @reportFiltered.
  ///
  /// In ja, this message translates to:
  /// **'{shown} / {all} 件（列で絞り込み中）'**
  String reportFiltered(int shown, int all);

  /// No description provided for @reportExcel.
  ///
  /// In ja, this message translates to:
  /// **'Excelでダウンロード'**
  String get reportExcel;

  /// No description provided for @reportPdf.
  ///
  /// In ja, this message translates to:
  /// **'PDFでダウンロード'**
  String get reportPdf;

  /// No description provided for @reportPdfMaking.
  ///
  /// In ja, this message translates to:
  /// **'PDFを作っています…'**
  String get reportPdfMaking;

  /// No description provided for @reportFileSaved.
  ///
  /// In ja, this message translates to:
  /// **'{name} を保存しました'**
  String reportFileSaved(String name);

  /// No description provided for @reportDocTitle.
  ///
  /// In ja, this message translates to:
  /// **'{source}レポート'**
  String reportDocTitle(String source);

  /// No description provided for @reportCondPeriod.
  ///
  /// In ja, this message translates to:
  /// **'期間: {from} 〜 {to}'**
  String reportCondPeriod(String from, String to);

  /// No description provided for @reportCondItem.
  ///
  /// In ja, this message translates to:
  /// **'{label}: {value}'**
  String reportCondItem(String label, String value);

  /// No description provided for @reportCondColumn.
  ///
  /// In ja, this message translates to:
  /// **'絞り込み（{column}）: {values}'**
  String reportCondColumn(String column, String values);

  /// No description provided for @reportPreviewHint.
  ///
  /// In ja, this message translates to:
  /// **'A4横で表示しています。ダウンロードするPDFも同じ形です。'**
  String get reportPreviewHint;

  /// No description provided for @reportPageOf.
  ///
  /// In ja, this message translates to:
  /// **'{page} / {pages}'**
  String reportPageOf(int page, int pages);

  /// No description provided for @reportTotal.
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get reportTotal;

  /// No description provided for @reportMadeAt.
  ///
  /// In ja, this message translates to:
  /// **'作成 {when}'**
  String reportMadeAt(String when);

  /// No description provided for @reportCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件'**
  String reportCount(int count);

  /// No description provided for @featWorkLog.
  ///
  /// In ja, this message translates to:
  /// **'入出荷実績'**
  String get featWorkLog;

  /// No description provided for @featWorkLogDesc.
  ///
  /// In ja, this message translates to:
  /// **'入荷・出庫・メモを月ごとにまとめ、A4のExcel・PDFで出す'**
  String get featWorkLogDesc;

  /// No description provided for @wlDocTitle.
  ///
  /// In ja, this message translates to:
  /// **'入出荷実績 {month}'**
  String wlDocTitle(String month);

  /// No description provided for @wlKinds.
  ///
  /// In ja, this message translates to:
  /// **'区分'**
  String get wlKinds;

  /// No description provided for @wlKindReceipt.
  ///
  /// In ja, this message translates to:
  /// **'入荷'**
  String get wlKindReceipt;

  /// No description provided for @wlKindUnplanned.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get wlKindUnplanned;

  /// No description provided for @wlKindOutbound.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get wlKindOutbound;

  /// No description provided for @wlKindProxy.
  ///
  /// In ja, this message translates to:
  /// **'在庫外出荷'**
  String get wlKindProxy;

  /// No description provided for @wlKindMemo.
  ///
  /// In ja, this message translates to:
  /// **'メモ・指示'**
  String get wlKindMemo;

  /// No description provided for @wlAmounts.
  ///
  /// In ja, this message translates to:
  /// **'金額も載せる'**
  String get wlAmounts;

  /// No description provided for @wlAmountsHint.
  ///
  /// In ja, this message translates to:
  /// **'社外に渡す記録や覚書には、金額を載せないことをおすすめします（金額は会計の画面で確認できます）'**
  String get wlAmountsHint;

  /// No description provided for @wlSummary.
  ///
  /// In ja, this message translates to:
  /// **'入荷 {r}件・出庫 {o}件・在庫外出荷 {p}件・メモ {m}件'**
  String wlSummary(int r, int o, int p, int m);

  /// No description provided for @wlColDay.
  ///
  /// In ja, this message translates to:
  /// **'日付'**
  String get wlColDay;

  /// No description provided for @wlColKind.
  ///
  /// In ja, this message translates to:
  /// **'区分'**
  String get wlColKind;

  /// No description provided for @wlColWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫'**
  String get wlColWarehouse;

  /// No description provided for @wlColPartner.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・出荷先'**
  String get wlColPartner;

  /// No description provided for @wlColFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get wlColFile;

  /// No description provided for @wlColLines.
  ///
  /// In ja, this message translates to:
  /// **'行数'**
  String get wlColLines;

  /// No description provided for @wlColQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get wlColQty;

  /// No description provided for @wlColStatus.
  ///
  /// In ja, this message translates to:
  /// **'状態'**
  String get wlColStatus;

  /// No description provided for @wlColBy.
  ///
  /// In ja, this message translates to:
  /// **'担当'**
  String get wlColBy;

  /// No description provided for @wlColNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ・指示'**
  String get wlColNote;

  /// No description provided for @wlColAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額'**
  String get wlColAmount;

  /// No description provided for @wlStAwaiting.
  ///
  /// In ja, this message translates to:
  /// **'検品待ち'**
  String get wlStAwaiting;

  /// No description provided for @wlStDone.
  ///
  /// In ja, this message translates to:
  /// **'入庫済み'**
  String get wlStDone;

  /// No description provided for @wlStPlanned.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定'**
  String get wlStPlanned;

  /// No description provided for @wlStShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み'**
  String get wlStShipped;

  /// No description provided for @wlStRecorded.
  ///
  /// In ja, this message translates to:
  /// **'出荷済み（記録）'**
  String get wlStRecorded;

  /// No description provided for @wlCartons.
  ///
  /// In ja, this message translates to:
  /// **'{n}箱'**
  String wlCartons(int n);

  /// No description provided for @wlFee.
  ///
  /// In ja, this message translates to:
  /// **'手数料 {v}'**
  String wlFee(String v);

  /// No description provided for @wlFreight.
  ///
  /// In ja, this message translates to:
  /// **'輸送費 {v}'**
  String wlFreight(String v);

  /// No description provided for @wlDocDay.
  ///
  /// In ja, this message translates to:
  /// **'書類日付 {d}'**
  String wlDocDay(String d);

  /// No description provided for @wlEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この月の作業記録はありません'**
  String get wlEmpty;

  /// No description provided for @wlNoKinds.
  ///
  /// In ja, this message translates to:
  /// **'区分を1つ以上選んでください'**
  String get wlNoKinds;

  /// No description provided for @wkShort.
  ///
  /// In ja, this message translates to:
  /// **'不足 {n}'**
  String wkShort(int n);

  /// No description provided for @rpLast.
  ///
  /// In ja, this message translates to:
  /// **'直近{n}か月'**
  String rpLast(int n);

  /// No description provided for @rpMonths.
  ///
  /// In ja, this message translates to:
  /// **'期間を指定（○月〜○月）…'**
  String get rpMonths;

  /// No description provided for @rpDays.
  ///
  /// In ja, this message translates to:
  /// **'日付で指定…'**
  String get rpDays;

  /// No description provided for @rpPeriod.
  ///
  /// In ja, this message translates to:
  /// **'期間'**
  String get rpPeriod;

  /// No description provided for @rpAll.
  ///
  /// In ja, this message translates to:
  /// **'すべての期間'**
  String get rpAll;

  /// No description provided for @rpClear.
  ///
  /// In ja, this message translates to:
  /// **'期間を戻す'**
  String get rpClear;

  /// No description provided for @rpFromMonth.
  ///
  /// In ja, this message translates to:
  /// **'開始月'**
  String get rpFromMonth;

  /// No description provided for @rpToMonth.
  ///
  /// In ja, this message translates to:
  /// **'終了月'**
  String get rpToMonth;

  /// No description provided for @rpApply.
  ///
  /// In ja, this message translates to:
  /// **'決定'**
  String get rpApply;

  /// No description provided for @rpMore.
  ///
  /// In ja, this message translates to:
  /// **'その他の条件'**
  String get rpMore;

  /// No description provided for @rpConditions.
  ///
  /// In ja, this message translates to:
  /// **'絞り込み条件（状態・JAN・カテゴリ）…'**
  String get rpConditions;

  /// No description provided for @rhTabHistory.
  ///
  /// In ja, this message translates to:
  /// **'入出庫履歴'**
  String get rhTabHistory;

  /// No description provided for @rhTabActivity.
  ///
  /// In ja, this message translates to:
  /// **'入出荷実績'**
  String get rhTabActivity;

  /// No description provided for @rhHelpHistory.
  ///
  /// In ja, this message translates to:
  /// **'商品ごとの入荷・出庫・調整の履歴（いつ・どの倉庫で・何個動いたか）。監査ログや商品の一覧も選べます'**
  String get rhHelpHistory;

  /// No description provided for @rhHelpActivity.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・出荷先ごとの入荷と出庫、倉庫のメモ・指示を月ごとにまとめた記録。月報や覚書に'**
  String get rhHelpActivity;

  /// No description provided for @reportSourceHelpStockMovements.
  ///
  /// In ja, this message translates to:
  /// **'在庫の数が変わったすべての記録（入庫・出庫・在庫調整・倉庫間移動・棚卸）。商品ごとに、いつ・どの倉庫で・変更前→変更後が分かります。いちばんよく使う履歴です'**
  String get reportSourceHelpStockMovements;

  /// No description provided for @reportSourceHelpInspections.
  ///
  /// In ja, this message translates to:
  /// **'検品の記録（納品の数と、合格・不合格の数など）'**
  String get reportSourceHelpInspections;

  /// No description provided for @reportSourceHelpTransfers.
  ///
  /// In ja, this message translates to:
  /// **'倉庫から倉庫への移動の指示と、その状態'**
  String get reportSourceHelpTransfers;

  /// No description provided for @reportSourceHelpShipments.
  ///
  /// In ja, this message translates to:
  /// **'出荷指示の記録（以前のしくみ）。出荷明細を取り込んで出庫したものは「入出庫履歴」と「入出荷実績」に出ます'**
  String get reportSourceHelpShipments;

  /// No description provided for @reportSourceHelpPurchaseOrders.
  ///
  /// In ja, this message translates to:
  /// **'発注書の記録。仕入ファイルから取り込んだ入荷は「入出荷実績」に出ます'**
  String get reportSourceHelpPurchaseOrders;

  /// No description provided for @reportSourceHelpSalesOrders.
  ///
  /// In ja, this message translates to:
  /// **'受注の記録（注文を受けた内容と状態）'**
  String get reportSourceHelpSalesOrders;

  /// No description provided for @reportSourceHelpWorkOrders.
  ///
  /// In ja, this message translates to:
  /// **'流通加工（セット組みなど）の作業指示と、その状態'**
  String get reportSourceHelpWorkOrders;

  /// No description provided for @reportSourceHelpAuditLog.
  ///
  /// In ja, this message translates to:
  /// **'誰が・いつ・何をしたかの操作の記録'**
  String get reportSourceHelpAuditLog;

  /// No description provided for @reportSourceHelpProducts.
  ///
  /// In ja, this message translates to:
  /// **'期間内に登録された商品の一覧（JAN・商品名・カテゴリ・状態）'**
  String get reportSourceHelpProducts;

  /// No description provided for @reportSourcesNone.
  ///
  /// In ja, this message translates to:
  /// **'データを1つ以上選んでください'**
  String get reportSourcesNone;

  /// No description provided for @reportSaveHint.
  ///
  /// In ja, this message translates to:
  /// **'データ・倉庫・期間・絞り込みの組み合わせに名前を付けて残します。次からは一覧から選ぶだけで、その時点の最新のデータで作り直せます。ファイルのダウンロードと違い、中身ではなく条件を保存します'**
  String get reportSaveHint;

  /// No description provided for @umTierPick.
  ///
  /// In ja, this message translates to:
  /// **'区分'**
  String get umTierPick;

  /// No description provided for @umTierHelpAdmin.
  ///
  /// In ja, this message translates to:
  /// **'システム管理者：すべての機能と、ユーザー・設定の管理'**
  String get umTierHelpAdmin;

  /// No description provided for @umTierHelpManager.
  ///
  /// In ja, this message translates to:
  /// **'責任者（倉庫責任者など）：入出荷・在庫・商品・取引先・レポート'**
  String get umTierHelpManager;

  /// No description provided for @umTierHelpUser.
  ///
  /// In ja, this message translates to:
  /// **'一般ユーザー（現場スタッフ）：入荷・検品・棚入れ・ピッキング・梱包・出荷・在庫調整'**
  String get umTierHelpUser;

  /// No description provided for @umTierConfirm.
  ///
  /// In ja, this message translates to:
  /// **'区分を変えますか？'**
  String get umTierConfirm;

  /// No description provided for @umTierConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'{name} さんを「{from}」から「{to}」にします。見えるメニューと使える機能が変わります。'**
  String umTierConfirmBody(String name, String from, String to);

  /// No description provided for @umTierChange.
  ///
  /// In ja, this message translates to:
  /// **'変更する'**
  String get umTierChange;

  /// No description provided for @umTierChanged.
  ///
  /// In ja, this message translates to:
  /// **'{name} さんの区分を「{to}」にしました'**
  String umTierChanged(String name, String to);

  /// No description provided for @umTierSelf.
  ///
  /// In ja, this message translates to:
  /// **'ご自身の区分は変えられません（システム管理者がいなくならないように）'**
  String get umTierSelf;

  /// No description provided for @umErrSelfAdmin.
  ///
  /// In ja, this message translates to:
  /// **'ご自身のシステム管理者の権限は外せません'**
  String get umErrSelfAdmin;

  /// No description provided for @umErrLastAdmin.
  ///
  /// In ja, this message translates to:
  /// **'システム管理者が1人もいなくなるため、外せません'**
  String get umErrLastAdmin;

  /// No description provided for @umTierNone.
  ///
  /// In ja, this message translates to:
  /// **'未設定'**
  String get umTierNone;

  /// No description provided for @lgClassCode.
  ///
  /// In ja, this message translates to:
  /// **'識別コード'**
  String get lgClassCode;

  /// No description provided for @ccBulkTitle.
  ///
  /// In ja, this message translates to:
  /// **'識別コードをまとめて入力'**
  String get ccBulkTitle;

  /// No description provided for @ccBulkIntro.
  ///
  /// In ja, this message translates to:
  /// **'仕入先が商品のくくりごとに付けている記号（HL・BL など）を、選んだ行にまとめて入れます。空欄のまま適用すると、選んだ行の識別コードを外します。'**
  String get ccBulkIntro;

  /// No description provided for @ccInvalid.
  ///
  /// In ja, this message translates to:
  /// **'英字（と数字）6文字までで入力してください'**
  String get ccInvalid;

  /// No description provided for @ccSearch.
  ///
  /// In ja, this message translates to:
  /// **'品名・JAN・コードで絞り込み'**
  String get ccSearch;

  /// No description provided for @ccPickEmpty.
  ///
  /// In ja, this message translates to:
  /// **'空欄の行だけ'**
  String get ccPickEmpty;

  /// No description provided for @ccApply.
  ///
  /// In ja, this message translates to:
  /// **'{n}行に入れる'**
  String ccApply(int n);

  /// No description provided for @ccClear.
  ///
  /// In ja, this message translates to:
  /// **'{n}行から外す'**
  String ccClear(int n);

  /// No description provided for @ccSaved.
  ///
  /// In ja, this message translates to:
  /// **'識別コードを{n}行に保存しました'**
  String ccSaved(int n);

  /// No description provided for @reportFilterNote.
  ///
  /// In ja, this message translates to:
  /// **'入荷時メモ'**
  String get reportFilterNote;

  /// No description provided for @reportPick.
  ///
  /// In ja, this message translates to:
  /// **'一覧から選ぶ'**
  String get reportPick;

  /// No description provided for @reportOnlyMovements.
  ///
  /// In ja, this message translates to:
  /// **'入出庫履歴だけに効きます'**
  String get reportOnlyMovements;

  /// No description provided for @reportNoteHelp.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを取り込んだときに書いたメモの一部で絞り込みます（入出庫履歴だけ）'**
  String get reportNoteHelp;

  /// No description provided for @pcTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品カテゴリー'**
  String get pcTitle;

  /// No description provided for @pcIntro.
  ///
  /// In ja, this message translates to:
  /// **'商品を「文房具 > 筆記具 > ボールペン > 油性」のように、大きな分類から細かい分類へ階層で分けます。階層の深さに決まりはありません。ファイルを取り込んで確認が終わると、AIが商品名・重量と一緒にカテゴリーも付けます。人が直したカテゴリーをAIが上書きすることはありません。'**
  String get pcIntro;

  /// No description provided for @pcClassify.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリーのない商品をAIで分類'**
  String get pcClassify;

  /// No description provided for @pcClassifying.
  ///
  /// In ja, this message translates to:
  /// **'分類中 {done}/{total}'**
  String pcClassifying(int done, int total);

  /// No description provided for @pcClassified.
  ///
  /// In ja, this message translates to:
  /// **'{total}件中 {n}件にカテゴリーを付けました'**
  String pcClassified(int n, int total);

  /// No description provided for @pcNothingToDo.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリーのない商品はありません'**
  String get pcNothingToDo;

  /// No description provided for @pcRename.
  ///
  /// In ja, this message translates to:
  /// **'名前を変える'**
  String get pcRename;

  /// No description provided for @pcNodeName.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリー名'**
  String get pcNodeName;

  /// No description provided for @pcEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだカテゴリーがありません。取込の確認後か、上のボタンでAIが分類します。'**
  String get pcEmpty;

  /// No description provided for @pcCount.
  ///
  /// In ja, this message translates to:
  /// **'{n}件'**
  String pcCount(int n);

  /// No description provided for @pcPathHint.
  ///
  /// In ja, this message translates to:
  /// **'大分類 > 中分類 > 小分類（> で区切る。何段でも可）'**
  String get pcPathHint;

  /// No description provided for @pcCategorizing.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリーを分類中 {done}/{total}'**
  String pcCategorizing(int done, int total);

  /// No description provided for @saTab.
  ///
  /// In ja, this message translates to:
  /// **'仕入先回答'**
  String get saTab;

  /// No description provided for @saTabHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先から届いた「供給できるか・数量・納期」の回答書（在庫回答・納期回答）を、ファイルとメモでためておく場所です'**
  String get saTabHelp;

  /// No description provided for @saIntro.
  ///
  /// In ja, this message translates to:
  /// **'仕入先から届いた回答書（在庫回答・納期回答・見積など）を、ファイルとメモでためておきます。ファイルはその場で開いて確認でき、あとからダウンロードできます。どの入荷希望リストへの回答かも付けられます。'**
  String get saIntro;

  /// No description provided for @saAdd.
  ///
  /// In ja, this message translates to:
  /// **'回答を追加'**
  String get saAdd;

  /// No description provided for @saEdit.
  ///
  /// In ja, this message translates to:
  /// **'回答を編集'**
  String get saEdit;

  /// No description provided for @saSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get saSupplier;

  /// No description provided for @saAnsweredOn.
  ///
  /// In ja, this message translates to:
  /// **'回答日'**
  String get saAnsweredOn;

  /// No description provided for @saAnsweredAt.
  ///
  /// In ja, this message translates to:
  /// **'回答 {day}'**
  String saAnsweredAt(String day);

  /// No description provided for @saRequest.
  ///
  /// In ja, this message translates to:
  /// **'対象の入荷希望リスト'**
  String get saRequest;

  /// No description provided for @saNoRequest.
  ///
  /// In ja, this message translates to:
  /// **'指定しない'**
  String get saNoRequest;

  /// No description provided for @saTitleField.
  ///
  /// In ja, this message translates to:
  /// **'件名'**
  String get saTitleField;

  /// No description provided for @saNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（回答の要点・数量・納期など）'**
  String get saNote;

  /// No description provided for @saPickFiles.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選ぶ'**
  String get saPickFiles;

  /// No description provided for @saNeedSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を入力してください'**
  String get saNeedSupplier;

  /// No description provided for @saSaved.
  ///
  /// In ja, this message translates to:
  /// **'回答を保存しました'**
  String get saSaved;

  /// No description provided for @saRemoveQ.
  ///
  /// In ja, this message translates to:
  /// **'{name} の回答を削除しますか？'**
  String saRemoveQ(String name);

  /// No description provided for @saFileRemoveQ.
  ///
  /// In ja, this message translates to:
  /// **'{name} を外しますか？'**
  String saFileRemoveQ(String name);

  /// No description provided for @saSearch.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・件名・メモ・ファイル名で絞り込み'**
  String get saSearch;

  /// No description provided for @saEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ回答がありません。「回答を追加」から、仕入先から届いたファイルを入れてください。'**
  String get saEmpty;

  /// No description provided for @saNoMatch.
  ///
  /// In ja, this message translates to:
  /// **'条件に合う回答はありません'**
  String get saNoMatch;

  /// No description provided for @saView.
  ///
  /// In ja, this message translates to:
  /// **'開いて見る'**
  String get saView;

  /// No description provided for @saDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get saDownload;

  /// No description provided for @saNoFiles.
  ///
  /// In ja, this message translates to:
  /// **'ファイルなし'**
  String get saNoFiles;

  /// No description provided for @ntFlagJanByCode.
  ///
  /// In ja, this message translates to:
  /// **'JANは品番から補いました（{source}）。元の書類と見比べてください'**
  String ntFlagJanByCode(String source);

  /// No description provided for @ntJanFromLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリー'**
  String get ntJanFromLibrary;

  /// No description provided for @ntJanFromSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の品番'**
  String get ntJanFromSupplier;

  /// No description provided for @ntJanFromCatalog.
  ///
  /// In ja, this message translates to:
  /// **'メーカーカタログ'**
  String get ntJanFromCatalog;

  /// No description provided for @ntJanFromHistory.
  ///
  /// In ja, this message translates to:
  /// **'過去に確認した取込'**
  String get ntJanFromHistory;

  /// No description provided for @ntJanFromWeb.
  ///
  /// In ja, this message translates to:
  /// **'AIのネット検索'**
  String get ntJanFromWeb;

  /// No description provided for @sfJanOnWeb.
  ///
  /// In ja, this message translates to:
  /// **'JANが印字されていない品番を、AIがネットで探しています {done}/{total}'**
  String sfJanOnWeb(int done, int total);

  /// No description provided for @jsbWeb.
  ///
  /// In ja, this message translates to:
  /// **'AI'**
  String get jsbWeb;

  /// No description provided for @jsbLibrary.
  ///
  /// In ja, this message translates to:
  /// **'ライブラリ'**
  String get jsbLibrary;

  /// No description provided for @jsbSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get jsbSupplier;

  /// No description provided for @jsbHistory.
  ///
  /// In ja, this message translates to:
  /// **'過去'**
  String get jsbHistory;

  /// No description provided for @jsbCatalog.
  ///
  /// In ja, this message translates to:
  /// **'カタログ'**
  String get jsbCatalog;

  /// No description provided for @featReadingAudit.
  ///
  /// In ja, this message translates to:
  /// **'読み取り検査'**
  String get featReadingAudit;

  /// No description provided for @featReadingAuditDesc.
  ///
  /// In ja, this message translates to:
  /// **'発注・予定外の入荷・出庫で読み取ったファイルの一覧と、読み取れなかった項目・読み間違い・候補が複数出た箇所の記録です（MDで保存・削除できます）。'**
  String get featReadingAuditDesc;

  /// No description provided for @raIntro.
  ///
  /// In ja, this message translates to:
  /// **'発注・予定外の入荷・出庫で読み取ったファイルの一覧です。読み取れなかった項目、読み間違い（人が直したもの）、候補が複数出た箇所、システムの対処で補えたもの（対処の内容つき）と補えなかったものを、ファイルごとに記録します。サーバーに保存するので、別のPCやブラウザーからも見られます。開発・改善のための記録で、商品や在庫のデータとはつながっていません。'**
  String get raIntro;

  /// No description provided for @raEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ記録はありません。ファイルを読み取って問題が見つかると、ここに並びます。'**
  String get raEmpty;

  /// No description provided for @raSaveAll.
  ///
  /// In ja, this message translates to:
  /// **'表示中をMDで保存'**
  String get raSaveAll;

  /// No description provided for @raSaveOne.
  ///
  /// In ja, this message translates to:
  /// **'MDで保存'**
  String get raSaveOne;

  /// No description provided for @raCopy.
  ///
  /// In ja, this message translates to:
  /// **'文章をコピー'**
  String get raCopy;

  /// No description provided for @raCopied.
  ///
  /// In ja, this message translates to:
  /// **'コピーしました'**
  String get raCopied;

  /// No description provided for @raSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました: {name}'**
  String raSaved(String name);

  /// No description provided for @raRemoveOne.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get raRemoveOne;

  /// No description provided for @raAllScreens.
  ///
  /// In ja, this message translates to:
  /// **'すべての画面'**
  String get raAllScreens;

  /// No description provided for @raAllKinds.
  ///
  /// In ja, this message translates to:
  /// **'すべての種類'**
  String get raAllKinds;

  /// No description provided for @raShown.
  ///
  /// In ja, this message translates to:
  /// **'{shown}件 / 全{total}件'**
  String raShown(int shown, int total);

  /// No description provided for @raScreenStock.
  ///
  /// In ja, this message translates to:
  /// **'発注（ファイル取込）'**
  String get raScreenStock;

  /// No description provided for @raScreenUnplanned.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get raScreenUnplanned;

  /// No description provided for @raScreenOutbound.
  ///
  /// In ja, this message translates to:
  /// **'出庫（ファイル取込）'**
  String get raScreenOutbound;

  /// No description provided for @raByAi.
  ///
  /// In ja, this message translates to:
  /// **'AIで読み取り（PDF・画像など）'**
  String get raByAi;

  /// No description provided for @raBySheet.
  ///
  /// In ja, this message translates to:
  /// **'表として読み取り（Excel・CSV）'**
  String get raBySheet;

  /// No description provided for @raKindMissing.
  ///
  /// In ja, this message translates to:
  /// **'読み取れなかった'**
  String get raKindMissing;

  /// No description provided for @raKindMisread.
  ///
  /// In ja, this message translates to:
  /// **'読み間違い'**
  String get raKindMisread;

  /// No description provided for @raKindAmbiguous.
  ///
  /// In ja, this message translates to:
  /// **'候補が複数'**
  String get raKindAmbiguous;

  /// No description provided for @raKindRemedied.
  ///
  /// In ja, this message translates to:
  /// **'対処できた'**
  String get raKindRemedied;

  /// No description provided for @raKindUnresolved.
  ///
  /// In ja, this message translates to:
  /// **'対処できなかった'**
  String get raKindUnresolved;

  /// No description provided for @raKindDoubt.
  ///
  /// In ja, this message translates to:
  /// **'要確認'**
  String get raKindDoubt;

  /// No description provided for @raKindCount.
  ///
  /// In ja, this message translates to:
  /// **'{kind} {count}件'**
  String raKindCount(String kind, int count);

  /// No description provided for @raLine.
  ///
  /// In ja, this message translates to:
  /// **'{no}行目'**
  String raLine(int no);

  /// No description provided for @raRemedy.
  ///
  /// In ja, this message translates to:
  /// **'→ 対処: {text}'**
  String raRemedy(String text);

  /// No description provided for @raFieldHeading.
  ///
  /// In ja, this message translates to:
  /// **'見出し'**
  String get raFieldHeading;

  /// No description provided for @raFieldRows.
  ///
  /// In ja, this message translates to:
  /// **'行の区切り'**
  String get raFieldRows;

  /// No description provided for @raFieldLine.
  ///
  /// In ja, this message translates to:
  /// **'行'**
  String get raFieldLine;

  /// No description provided for @raFieldFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル全体'**
  String get raFieldFile;

  /// No description provided for @raEmptyValue.
  ///
  /// In ja, this message translates to:
  /// **'（空）'**
  String get raEmptyValue;

  /// No description provided for @raRemedyJanByCode.
  ///
  /// In ja, this message translates to:
  /// **'{source}から品番でJANを補った（{jan}）'**
  String raRemedyJanByCode(String source, String jan);

  /// No description provided for @raRemedyJanRestored.
  ///
  /// In ja, this message translates to:
  /// **'崩れたJAN（指数表記など）を元の桁に戻した（{jan}）'**
  String raRemedyJanRestored(String jan);

  /// No description provided for @raRemedyQtyFromAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額 ÷ 単価で数量を出した（{qty}）'**
  String raRemedyQtyFromAmount(String qty);

  /// No description provided for @raRemedyQtyFromCases.
  ///
  /// In ja, this message translates to:
  /// **'ケース数 × 入数で数量を出した（{qty}）'**
  String raRemedyQtyFromCases(String qty);

  /// No description provided for @raJanNotPrinted.
  ///
  /// In ja, this message translates to:
  /// **'書類にJANが印字されていない'**
  String get raJanNotPrinted;

  /// No description provided for @raHumanFilled.
  ///
  /// In ja, this message translates to:
  /// **'人が「{value}」を入力'**
  String raHumanFilled(String value);

  /// No description provided for @raCandidates.
  ///
  /// In ja, this message translates to:
  /// **'読み取り「{read}」／ 別の候補「{other}」'**
  String raCandidates(String read, String other);

  /// No description provided for @raReadAs.
  ///
  /// In ja, this message translates to:
  /// **'読み取り「{value}」'**
  String raReadAs(String value);

  /// No description provided for @raRemovedRow.
  ///
  /// In ja, this message translates to:
  /// **'人がこの行を取り込みから外した（読み取り: {text}）'**
  String raRemovedRow(String text);

  /// No description provided for @raNotRead.
  ///
  /// In ja, this message translates to:
  /// **'読み取れず空のまま'**
  String get raNotRead;

  /// No description provided for @raHumanCleared.
  ///
  /// In ja, this message translates to:
  /// **'読み取り「{read}」を人が消した'**
  String raHumanCleared(String read);

  /// No description provided for @raCorrected.
  ///
  /// In ja, this message translates to:
  /// **'読み取り「{read}」→ 人が「{fixed}」に修正'**
  String raCorrected(String read, String fixed);

  /// No description provided for @raLeftNoJan.
  ///
  /// In ja, this message translates to:
  /// **'JANが無いまま取り込めず（読み取り: {value}）'**
  String raLeftNoJan(String value);

  /// No description provided for @raLeftBadQuantity.
  ///
  /// In ja, this message translates to:
  /// **'数量が読めないまま取り込めず（読み取り: {value}）'**
  String raLeftBadQuantity(String value);

  /// No description provided for @raAddedRow.
  ///
  /// In ja, this message translates to:
  /// **'読み取れなかった行を人が追加（{text}）'**
  String raAddedRow(String text);

  /// No description provided for @raHeadingUnknown.
  ///
  /// In ja, this message translates to:
  /// **'アプリの辞書にない見出し「{heading}」'**
  String raHeadingUnknown(String heading);

  /// No description provided for @raHeadingNotPlaced.
  ///
  /// In ja, this message translates to:
  /// **'見出し「{heading}」の意味を判断できず、この列は読まなかった'**
  String raHeadingNotPlaced(String heading);

  /// No description provided for @raNotReadAtAll.
  ///
  /// In ja, this message translates to:
  /// **'読み取れなかった: {reason}'**
  String raNotReadAtAll(String reason);

  /// No description provided for @raNoColumn.
  ///
  /// In ja, this message translates to:
  /// **'「{column}」の列が見つからない'**
  String raNoColumn(String column);

  /// No description provided for @raJanHeadingMissing.
  ///
  /// In ja, this message translates to:
  /// **'JANの見出しが見つからない'**
  String get raJanHeadingMissing;

  /// No description provided for @raJanColumnGuessed.
  ///
  /// In ja, this message translates to:
  /// **'列の中身からJANの列を推定（{column}列目）'**
  String raJanColumnGuessed(String column);

  /// No description provided for @raSkippedRow.
  ///
  /// In ja, this message translates to:
  /// **'数量・JAN・品番が無いため読まなかった行: {text}'**
  String raSkippedRow(String text);

  /// No description provided for @raJanInvalid.
  ///
  /// In ja, this message translates to:
  /// **'JAN欄「{raw}」をJANとして読めない'**
  String raJanInvalid(String raw);

  /// No description provided for @raFoundByCode.
  ///
  /// In ja, this message translates to:
  /// **'品番「{code}」で商品を特定'**
  String raFoundByCode(String code);

  /// No description provided for @raNoJanNoCode.
  ///
  /// In ja, this message translates to:
  /// **'JANが無く、品番「{code}」に合う商品も無い'**
  String raNoJanNoCode(String code);

  /// No description provided for @raSeveralProducts.
  ///
  /// In ja, this message translates to:
  /// **'品番「{code}」に合う商品が複数ある'**
  String raSeveralProducts(String code);

  /// No description provided for @raMdDate.
  ///
  /// In ja, this message translates to:
  /// **'日時'**
  String get raMdDate;

  /// No description provided for @raMdScreen.
  ///
  /// In ja, this message translates to:
  /// **'画面'**
  String get raMdScreen;

  /// No description provided for @raMdReadBy.
  ///
  /// In ja, this message translates to:
  /// **'読み方'**
  String get raMdReadBy;

  /// No description provided for @raMdSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get raMdSupplier;

  /// No description provided for @raMdLines.
  ///
  /// In ja, this message translates to:
  /// **'読み取った行数'**
  String get raMdLines;

  /// No description provided for @raMdIssues.
  ///
  /// In ja, this message translates to:
  /// **'指摘'**
  String get raMdIssues;

  /// No description provided for @raMdRemedy.
  ///
  /// In ja, this message translates to:
  /// **'対処'**
  String get raMdRemedy;

  /// No description provided for @raMdAllTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取り検査（{count}件）'**
  String raMdAllTitle(int count);

  /// No description provided for @raMdExported.
  ///
  /// In ja, this message translates to:
  /// **'出力日時'**
  String get raMdExported;

  /// No description provided for @raRemoveShown.
  ///
  /// In ja, this message translates to:
  /// **'表示中を削除'**
  String get raRemoveShown;

  /// No description provided for @raRemoveTitle.
  ///
  /// In ja, this message translates to:
  /// **'記録を削除'**
  String get raRemoveTitle;

  /// No description provided for @raRemoveShownConfirm.
  ///
  /// In ja, this message translates to:
  /// **'表示中の{count}件の記録と、読み取ったファイルを完全に削除しますか？元には戻せません。'**
  String raRemoveShownConfirm(int count);

  /// No description provided for @raRemoveConfirm.
  ///
  /// In ja, this message translates to:
  /// **'この記録と読み取ったファイルを完全に削除しますか？元には戻せません。'**
  String get raRemoveConfirm;

  /// No description provided for @raRemoved.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を削除しました'**
  String raRemoved(int count);

  /// No description provided for @raOpenFile.
  ///
  /// In ja, this message translates to:
  /// **'元のファイル'**
  String get raOpenFile;

  /// No description provided for @raBy.
  ///
  /// In ja, this message translates to:
  /// **'読み取った人: {name}'**
  String raBy(String name);

  /// No description provided for @raSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名・仕入先で検索'**
  String get raSearchHint;

  /// No description provided for @ccInFile.
  ///
  /// In ja, this message translates to:
  /// **'このファイルのコード'**
  String get ccInFile;

  /// No description provided for @ccUsedBefore.
  ///
  /// In ja, this message translates to:
  /// **'これまでに登録したコード'**
  String get ccUsedBefore;

  /// No description provided for @raNotVerified.
  ///
  /// In ja, this message translates to:
  /// **'AIの照合の読み取り（2回目）ができず、{count}行が1回だけの読み取りのままです（長いファイルの時間切れ、またはAIの1日の上限）'**
  String raNotVerified(int count);

  /// No description provided for @raPickAll.
  ///
  /// In ja, this message translates to:
  /// **'表示中をすべて選ぶ'**
  String get raPickAll;

  /// No description provided for @raPickNone.
  ///
  /// In ja, this message translates to:
  /// **'選択を外す'**
  String get raPickNone;

  /// No description provided for @raPicked.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を選択中'**
  String raPicked(int count);

  /// No description provided for @raSavePicked.
  ///
  /// In ja, this message translates to:
  /// **'選択をMDで保存'**
  String get raSavePicked;

  /// No description provided for @raRemovePicked.
  ///
  /// In ja, this message translates to:
  /// **'選択を削除'**
  String get raRemovePicked;

  /// No description provided for @raRemovePickedConfirm.
  ///
  /// In ja, this message translates to:
  /// **'選択した{count}件の記録と、読み取ったファイルを完全に削除しますか？元には戻せません。'**
  String raRemovePickedConfirm(int count);

  /// No description provided for @raRemoveOld.
  ///
  /// In ja, this message translates to:
  /// **'古い記録を削除'**
  String get raRemoveOld;

  /// No description provided for @raOlderThan.
  ///
  /// In ja, this message translates to:
  /// **'{days}日より前（{count}件）'**
  String raOlderThan(int days, int count);

  /// No description provided for @raRemoveOldConfirm.
  ///
  /// In ja, this message translates to:
  /// **'{days}日より前の{count}件の記録と、読み取ったファイルを完全に削除しますか？元には戻せません。'**
  String raRemoveOldConfirm(int days, int count);

  /// No description provided for @featErrorLog.
  ///
  /// In ja, this message translates to:
  /// **'エラーログ'**
  String get featErrorLog;

  /// No description provided for @featErrorLogDesc.
  ///
  /// In ja, this message translates to:
  /// **'システムの中で起きたエラー（サーバーとの通信の失敗、画面の表示の失敗、予期しないエラー）を記録し、あとから確認・保存・削除できます。'**
  String get featErrorLogDesc;

  /// No description provided for @elIntro.
  ///
  /// In ja, this message translates to:
  /// **'アプリで起きたエラーを、起きた人・画面・時刻と一緒に自動で記録します。同じ人の同じエラーが10分以内に続いたときは1件にまとめて回数を数えます。ログインしていない間のエラーは記録しません。'**
  String get elIntro;

  /// No description provided for @elEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この期間に記録されたエラーはありません。'**
  String get elEmpty;

  /// No description provided for @elKindApi.
  ///
  /// In ja, this message translates to:
  /// **'通信'**
  String get elKindApi;

  /// No description provided for @elKindFlutter.
  ///
  /// In ja, this message translates to:
  /// **'画面'**
  String get elKindFlutter;

  /// No description provided for @elKindUncaught.
  ///
  /// In ja, this message translates to:
  /// **'予期しない'**
  String get elKindUncaught;

  /// No description provided for @elAllKinds.
  ///
  /// In ja, this message translates to:
  /// **'すべての種類'**
  String get elAllKinds;

  /// No description provided for @elDays.
  ///
  /// In ja, this message translates to:
  /// **'{days}日以内'**
  String elDays(int days);

  /// No description provided for @elAllDays.
  ///
  /// In ja, this message translates to:
  /// **'すべての期間'**
  String get elAllDays;

  /// No description provided for @elSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'内容・画面・人で検索'**
  String get elSearchHint;

  /// No description provided for @elShown.
  ///
  /// In ja, this message translates to:
  /// **'{shown}件 / 全{total}件'**
  String elShown(int shown, int total);

  /// No description provided for @elTimes.
  ///
  /// In ja, this message translates to:
  /// **'{count}回'**
  String elTimes(int count);

  /// No description provided for @elRequest.
  ///
  /// In ja, this message translates to:
  /// **'通信先'**
  String get elRequest;

  /// No description provided for @elPlace.
  ///
  /// In ja, this message translates to:
  /// **'画面'**
  String get elPlace;

  /// No description provided for @elClient.
  ///
  /// In ja, this message translates to:
  /// **'端末'**
  String get elClient;

  /// No description provided for @elFirstAt.
  ///
  /// In ja, this message translates to:
  /// **'最初'**
  String get elFirstAt;

  /// No description provided for @elDetail.
  ///
  /// In ja, this message translates to:
  /// **'詳細'**
  String get elDetail;

  /// No description provided for @elCopy.
  ///
  /// In ja, this message translates to:
  /// **'文章をコピー'**
  String get elCopy;

  /// No description provided for @elCopied.
  ///
  /// In ja, this message translates to:
  /// **'コピーしました'**
  String get elCopied;

  /// No description provided for @elSaveShown.
  ///
  /// In ja, this message translates to:
  /// **'表示中をMDで保存'**
  String get elSaveShown;

  /// No description provided for @elSavePicked.
  ///
  /// In ja, this message translates to:
  /// **'選択をMDで保存'**
  String get elSavePicked;

  /// No description provided for @elSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました: {name}'**
  String elSaved(String name);

  /// No description provided for @elPickAll.
  ///
  /// In ja, this message translates to:
  /// **'表示中をすべて選ぶ'**
  String get elPickAll;

  /// No description provided for @elPickNone.
  ///
  /// In ja, this message translates to:
  /// **'選択を外す'**
  String get elPickNone;

  /// No description provided for @elPicked.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を選択中'**
  String elPicked(int count);

  /// No description provided for @elRemove.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get elRemove;

  /// No description provided for @elRemovePicked.
  ///
  /// In ja, this message translates to:
  /// **'選択を削除'**
  String get elRemovePicked;

  /// No description provided for @elRemoveShown.
  ///
  /// In ja, this message translates to:
  /// **'表示中を削除'**
  String get elRemoveShown;

  /// No description provided for @elRemoveOld.
  ///
  /// In ja, this message translates to:
  /// **'古いエラーを削除'**
  String get elRemoveOld;

  /// No description provided for @elOlderThan.
  ///
  /// In ja, this message translates to:
  /// **'{days}日より前'**
  String elOlderThan(int days);

  /// No description provided for @elRemoveTitle.
  ///
  /// In ja, this message translates to:
  /// **'エラーを削除'**
  String get elRemoveTitle;

  /// No description provided for @elRemoveConfirm.
  ///
  /// In ja, this message translates to:
  /// **'{count}件のエラーを完全に削除しますか？元には戻せません。'**
  String elRemoveConfirm(int count);

  /// No description provided for @elRemoveOldConfirm.
  ///
  /// In ja, this message translates to:
  /// **'{days}日より前のエラーをすべて完全に削除しますか？元には戻せません。'**
  String elRemoveOldConfirm(int days);

  /// No description provided for @elRemoved.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を削除しました'**
  String elRemoved(int count);

  /// No description provided for @elMdTitle.
  ///
  /// In ja, this message translates to:
  /// **'エラーログ（{count}件）'**
  String elMdTitle(int count);

  /// No description provided for @elMdExported.
  ///
  /// In ja, this message translates to:
  /// **'出力日時'**
  String get elMdExported;

  /// No description provided for @caErase.
  ///
  /// In ja, this message translates to:
  /// **'完全に削除'**
  String get caErase;

  /// No description provided for @caEraseTitle.
  ///
  /// In ja, this message translates to:
  /// **'{name} を完全に削除'**
  String caEraseTitle(String name);

  /// No description provided for @caEraseConfirm.
  ///
  /// In ja, this message translates to:
  /// **'この取引先を完全に削除します。元には戻せません。'**
  String get caEraseConfirm;

  /// No description provided for @caEraseDetached.
  ///
  /// In ja, this message translates to:
  /// **'取引先の記載がなくなるもの: {list}'**
  String caEraseDetached(String list);

  /// No description provided for @caEraseWith.
  ///
  /// In ja, this message translates to:
  /// **'一緒に消えるもの: {list}'**
  String caEraseWith(String list);

  /// No description provided for @caInUse.
  ///
  /// In ja, this message translates to:
  /// **'次の記録で使われているため削除できません: {list}。使わなくなった取引先は「無効」にしてください。'**
  String caInUse(String list);

  /// No description provided for @caPlaceholder.
  ///
  /// In ja, this message translates to:
  /// **'「未確認（要手動確認）」はシステムが使うため削除できません。'**
  String get caPlaceholder;

  /// No description provided for @caErased.
  ///
  /// In ja, this message translates to:
  /// **'{name} を削除しました'**
  String caErased(String name);

  /// No description provided for @caCount.
  ///
  /// In ja, this message translates to:
  /// **'{label} {count}件'**
  String caCount(String label, int count);

  /// No description provided for @caAdminOnly.
  ///
  /// In ja, this message translates to:
  /// **'取引先の追加・編集・削除は、システム管理者だけができます。'**
  String get caAdminOnly;

  /// No description provided for @caSupplierAdd.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を追加'**
  String get caSupplierAdd;

  /// No description provided for @caEdit.
  ///
  /// In ja, this message translates to:
  /// **'編集'**
  String get caEdit;

  /// No description provided for @caTDeliveryPlans.
  ///
  /// In ja, this message translates to:
  /// **'納品予定'**
  String get caTDeliveryPlans;

  /// No description provided for @caTDeliveryReconciliations.
  ///
  /// In ja, this message translates to:
  /// **'納品照合'**
  String get caTDeliveryReconciliations;

  /// No description provided for @caTShipmentPlans.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get caTShipmentPlans;

  /// No description provided for @caTPurchaseOrders.
  ///
  /// In ja, this message translates to:
  /// **'発注書'**
  String get caTPurchaseOrders;

  /// No description provided for @caTSalesOrders.
  ///
  /// In ja, this message translates to:
  /// **'受注'**
  String get caTSalesOrders;

  /// No description provided for @caTLots.
  ///
  /// In ja, this message translates to:
  /// **'ロット'**
  String get caTLots;

  /// No description provided for @caTSupplierInvoices.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get caTSupplierInvoices;

  /// No description provided for @caTMasterImports.
  ///
  /// In ja, this message translates to:
  /// **'取込'**
  String get caTMasterImports;

  /// No description provided for @caTImportDocuments.
  ///
  /// In ja, this message translates to:
  /// **'書類'**
  String get caTImportDocuments;

  /// No description provided for @caTPurchaseRequests.
  ///
  /// In ja, this message translates to:
  /// **'入荷希望リスト'**
  String get caTPurchaseRequests;

  /// No description provided for @caTShipDestinations.
  ///
  /// In ja, this message translates to:
  /// **'出荷先'**
  String get caTShipDestinations;

  /// No description provided for @caTOutboundFileLines.
  ///
  /// In ja, this message translates to:
  /// **'出庫明細の行'**
  String get caTOutboundFileLines;

  /// No description provided for @caTWarehouseProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品の優先仕入先'**
  String get caTWarehouseProducts;

  /// No description provided for @caTSupplierProductNames.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の商品名'**
  String get caTSupplierProductNames;

  /// No description provided for @caTPriceBookTerms.
  ///
  /// In ja, this message translates to:
  /// **'価格台帳の条件'**
  String get caTPriceBookTerms;

  /// No description provided for @caTPurchasePriceEntries.
  ///
  /// In ja, this message translates to:
  /// **'仕入価格の履歴'**
  String get caTPurchasePriceEntries;

  /// No description provided for @caTColumnAliases.
  ///
  /// In ja, this message translates to:
  /// **'覚えた見出し'**
  String get caTColumnAliases;

  /// No description provided for @caTNotationDialects.
  ///
  /// In ja, this message translates to:
  /// **'覚えた表記'**
  String get caTNotationDialects;

  /// No description provided for @caTPartnerVendorCodes.
  ///
  /// In ja, this message translates to:
  /// **'先方の仕入先コード'**
  String get caTPartnerVendorCodes;

  /// No description provided for @caOsEraseConfirm.
  ///
  /// In ja, this message translates to:
  /// **'この国外の仮想在庫のカードを完全に削除します。在庫の報告{imports}件・出荷の記録{shipments}件・メモ{notes}件と、そのファイルも消えます。元には戻せません。出荷先カード自体は残り、また出荷すると新しく作られます。'**
  String caOsEraseConfirm(int imports, int shipments, int notes);

  /// No description provided for @caOsSetDefault.
  ///
  /// In ja, this message translates to:
  /// **'デフォルトにする'**
  String get caOsSetDefault;

  /// No description provided for @caOsUnsetDefault.
  ///
  /// In ja, this message translates to:
  /// **'デフォルトを外す'**
  String get caOsUnsetDefault;

  /// No description provided for @caOsDefaultSet.
  ///
  /// In ja, this message translates to:
  /// **'{name} をデフォルトにしました'**
  String caOsDefaultSet(String name);

  /// No description provided for @caOsManagersOnly.
  ///
  /// In ja, this message translates to:
  /// **'出荷先カードの追加・編集・削除・デフォルトの設定は、システム管理者と責任者ができます。'**
  String get caOsManagersOnly;

  /// No description provided for @auditEventPartnerErased.
  ///
  /// In ja, this message translates to:
  /// **'取引先を完全に削除'**
  String get auditEventPartnerErased;

  /// No description provided for @auditEventOverseasSiteErased.
  ///
  /// In ja, this message translates to:
  /// **'国外の仮想在庫のカードを完全に削除'**
  String get auditEventOverseasSiteErased;

  /// No description provided for @auditEventSystemReset.
  ///
  /// In ja, this message translates to:
  /// **'システムの初期化'**
  String get auditEventSystemReset;

  /// No description provided for @auditTabLog.
  ///
  /// In ja, this message translates to:
  /// **'操作の記録'**
  String get auditTabLog;

  /// No description provided for @elKindRefused.
  ///
  /// In ja, this message translates to:
  /// **'操作できず'**
  String get elKindRefused;

  /// No description provided for @caSystemOwned.
  ///
  /// In ja, this message translates to:
  /// **'システム用（削除できません）'**
  String get caSystemOwned;

  /// No description provided for @irTitle.
  ///
  /// In ja, this message translates to:
  /// **'登録番号の確認'**
  String get irTitle;

  /// No description provided for @irRegistered.
  ///
  /// In ja, this message translates to:
  /// **'国税庁に登録あり：{name}'**
  String irRegistered(String name);

  /// No description provided for @irNotFound.
  ///
  /// In ja, this message translates to:
  /// **'国税庁に登録がありません（読み間違い、または登録していない事業者の可能性）'**
  String get irNotFound;

  /// No description provided for @irRevoked.
  ///
  /// In ja, this message translates to:
  /// **'登録が取り消されています（{date}）'**
  String irRevoked(String date);

  /// No description provided for @irExpired.
  ///
  /// In ja, this message translates to:
  /// **'登録が失効しています（{date}）'**
  String irExpired(String date);

  /// No description provided for @irNameDiffers.
  ///
  /// In ja, this message translates to:
  /// **'請求書の会社名「{doc}」と登録の名前が違います'**
  String irNameDiffers(String doc);

  /// No description provided for @irNameMatches.
  ///
  /// In ja, this message translates to:
  /// **'請求書の会社名と一致'**
  String get irNameMatches;

  /// No description provided for @irNotConfigured.
  ///
  /// In ja, this message translates to:
  /// **'自動確認は未設定（国税庁「適格請求書発行事業者公表システム Web-API」のアプリケーションID未設定）'**
  String get irNotConfigured;

  /// No description provided for @irFailed.
  ///
  /// In ja, this message translates to:
  /// **'国税庁に問い合わせできませんでした（{why}）'**
  String irFailed(String why);

  /// No description provided for @irRefresh.
  ///
  /// In ja, this message translates to:
  /// **'国税庁に再確認'**
  String get irRefresh;

  /// No description provided for @irCheckedAt.
  ///
  /// In ja, this message translates to:
  /// **'{date} 確認'**
  String irCheckedAt(String date);

  /// No description provided for @irBadFormat.
  ///
  /// In ja, this message translates to:
  /// **'登録番号の形ではありません（T＋13桁）: {value}'**
  String irBadFormat(String value);

  /// No description provided for @irInputHint.
  ///
  /// In ja, this message translates to:
  /// **'登録番号（T＋13桁）。複数は改行かカンマで区切ります'**
  String get irInputHint;

  /// No description provided for @irCheck.
  ///
  /// In ja, this message translates to:
  /// **'確認する'**
  String get irCheck;

  /// No description provided for @irNotice.
  ///
  /// In ja, this message translates to:
  /// **'このサービスは、国税庁適格請求書発行事業者公表システムのWeb-API機能を利用して取得した情報をもとに作成しているが、サービスの内容は国税庁によって保証されたものではない'**
  String get irNotice;

  /// No description provided for @irKeyTitle.
  ///
  /// In ja, this message translates to:
  /// **'国税庁の登録番号確認（Web-API）'**
  String get irKeyTitle;

  /// No description provided for @irKeyHelp.
  ///
  /// In ja, this message translates to:
  /// **'国税庁の「適格請求書発行事業者公表システム Web-API」のアプリケーションIDを入れると、請求書の登録番号が有効か、どの会社の番号かを自動で確認します。IDは国税庁サイトの利用届出フォームから無料で申し込めます（発行まで数週間かかることがあります）。'**
  String get irKeyHelp;

  /// No description provided for @irKeySet.
  ///
  /// In ja, this message translates to:
  /// **'設定済み（{date}・{name}）'**
  String irKeySet(String date, String name);

  /// No description provided for @irKeyUnset.
  ///
  /// In ja, this message translates to:
  /// **'未設定'**
  String get irKeyUnset;

  /// No description provided for @irKeyField.
  ///
  /// In ja, this message translates to:
  /// **'アプリケーションID'**
  String get irKeyField;

  /// No description provided for @irKeySave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get irKeySave;

  /// No description provided for @irKeyClear.
  ///
  /// In ja, this message translates to:
  /// **'設定を消す'**
  String get irKeyClear;

  /// No description provided for @irKeySaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get irKeySaved;

  /// No description provided for @irIndividual.
  ///
  /// In ja, this message translates to:
  /// **'個人事業者'**
  String get irIndividual;

  /// No description provided for @irCorporation.
  ///
  /// In ja, this message translates to:
  /// **'法人'**
  String get irCorporation;

  /// No description provided for @irAddress.
  ///
  /// In ja, this message translates to:
  /// **'所在地: {address}'**
  String irAddress(String address);

  /// No description provided for @irRegisteredOn.
  ///
  /// In ja, this message translates to:
  /// **'登録日: {date}'**
  String irRegisteredOn(String date);

  /// No description provided for @irOpenSite.
  ///
  /// In ja, this message translates to:
  /// **'国税庁の公表サイトを開く'**
  String get irOpenSite;

  /// No description provided for @ntfTitle.
  ///
  /// In ja, this message translates to:
  /// **'通知'**
  String get ntfTitle;

  /// No description provided for @ntfEmpty.
  ///
  /// In ja, this message translates to:
  /// **'新しい通知はありません'**
  String get ntfEmpty;

  /// No description provided for @ntfMarkAllRead.
  ///
  /// In ja, this message translates to:
  /// **'すべて既読にする'**
  String get ntfMarkAllRead;

  /// No description provided for @ntfSettings.
  ///
  /// In ja, this message translates to:
  /// **'通知の設定'**
  String get ntfSettings;

  /// No description provided for @ntfKindsHeading.
  ///
  /// In ja, this message translates to:
  /// **'受け取る通知'**
  String get ntfKindsHeading;

  /// No description provided for @ntfKindInboundPlan.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定の登録'**
  String get ntfKindInboundPlan;

  /// No description provided for @ntfKindInspectionWaiting.
  ///
  /// In ja, this message translates to:
  /// **'検品待ちのファイル'**
  String get ntfKindInspectionWaiting;

  /// No description provided for @ntfKindOutboundPlanned.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定の登録'**
  String get ntfKindOutboundPlanned;

  /// No description provided for @ntfKindOutboundShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫完了'**
  String get ntfKindOutboundShipped;

  /// No description provided for @ntfKindAppError.
  ///
  /// In ja, this message translates to:
  /// **'エラーの記録（管理者向け）'**
  String get ntfKindAppError;

  /// No description provided for @ntfInboundPlanTitle.
  ///
  /// In ja, this message translates to:
  /// **'入荷予定が登録されました'**
  String get ntfInboundPlanTitle;

  /// No description provided for @ntfInspectionWaitingTitle.
  ///
  /// In ja, this message translates to:
  /// **'検品待ちのファイルがあります'**
  String get ntfInspectionWaitingTitle;

  /// No description provided for @ntfOutboundPlannedTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定が登録されました'**
  String get ntfOutboundPlannedTitle;

  /// No description provided for @ntfOutboundShippedTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫しました'**
  String get ntfOutboundShippedTitle;

  /// No description provided for @ntfAppErrorTitle.
  ///
  /// In ja, this message translates to:
  /// **'エラーが記録されました'**
  String get ntfAppErrorTitle;

  /// No description provided for @ntfMore.
  ///
  /// In ja, this message translates to:
  /// **'他{count}件'**
  String ntfMore(int count);

  /// No description provided for @ntfUnits.
  ///
  /// In ja, this message translates to:
  /// **'{count}点'**
  String ntfUnits(int count);

  /// No description provided for @ntfLines.
  ///
  /// In ja, this message translates to:
  /// **'{count}行'**
  String ntfLines(int count);

  /// No description provided for @ntfShort.
  ///
  /// In ja, this message translates to:
  /// **'不足{count}'**
  String ntfShort(int count);

  /// No description provided for @ntfDevice.
  ///
  /// In ja, this message translates to:
  /// **'この端末にも通知を表示'**
  String get ntfDevice;

  /// No description provided for @ntfDeviceHelp.
  ///
  /// In ja, this message translates to:
  /// **'アプリを開いている間、新しい通知をブラウザやスマホの通知としても表示します。'**
  String get ntfDeviceHelp;

  /// No description provided for @ntfDeviceDenied.
  ///
  /// In ja, this message translates to:
  /// **'この端末で通知がブロックされています。ブラウザまたは端末の設定で許可してください。'**
  String get ntfDeviceDenied;

  /// No description provided for @ntfDeviceUnsupported.
  ///
  /// In ja, this message translates to:
  /// **'この環境では画面外の通知を表示できません（ベルには届きます）。'**
  String get ntfDeviceUnsupported;

  /// No description provided for @ntfOpenSettings.
  ///
  /// In ja, this message translates to:
  /// **'通知の設定を開く'**
  String get ntfOpenSettings;

  /// No description provided for @sfCancelReading.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル（ファイルを選び直す）'**
  String get sfCancelReading;

  /// No description provided for @sfReadCancelled.
  ///
  /// In ja, this message translates to:
  /// **'読み取りを取り消しました。ファイルを選び直してください。'**
  String get sfReadCancelled;

  /// No description provided for @irOpenResult.
  ///
  /// In ja, this message translates to:
  /// **'国税庁のサイトでこの番号を見る'**
  String get irOpenResult;

  /// No description provided for @irCopiedNumber.
  ///
  /// In ja, this message translates to:
  /// **'{number} をコピーしました（サイトの検索欄に貼り付けもできます）'**
  String irCopiedNumber(String number);

  /// No description provided for @awTitle.
  ///
  /// In ja, this message translates to:
  /// **'AIの作業ログ'**
  String get awTitle;

  /// No description provided for @awSending.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを送信しています（{kb}KB）'**
  String awSending(int kb);

  /// No description provided for @awReceived.
  ///
  /// In ja, this message translates to:
  /// **'サーバーがファイルを受け取りました：{name}'**
  String awReceived(String name);

  /// No description provided for @awKept.
  ///
  /// In ja, this message translates to:
  /// **'原本を証拠として保存しました'**
  String get awKept;

  /// No description provided for @awHeadingsKnown.
  ///
  /// In ja, this message translates to:
  /// **'学習済みの見出し・表記を読み込みました（{count}件）'**
  String awHeadingsKnown(int count);

  /// No description provided for @awPdfTextTry.
  ///
  /// In ja, this message translates to:
  /// **'PDFに文字情報があるか確認しています'**
  String get awPdfTextTry;

  /// No description provided for @awPdfTextDone.
  ///
  /// In ja, this message translates to:
  /// **'PDFの文字から{count}行を読み取りました'**
  String awPdfTextDone(int count);

  /// No description provided for @awPdfTextNone.
  ///
  /// In ja, this message translates to:
  /// **'文字情報のないPDF（スキャン）です。AIが画像として読み取ります'**
  String get awPdfTextNone;

  /// No description provided for @awSheetRead.
  ///
  /// In ja, this message translates to:
  /// **'表から{count}行を読み取りました'**
  String awSheetRead(int count);

  /// No description provided for @awExtractStart.
  ///
  /// In ja, this message translates to:
  /// **'AI（1回目）：明細を読み取っています…'**
  String get awExtractStart;

  /// No description provided for @awExtractDone.
  ///
  /// In ja, this message translates to:
  /// **'AI（1回目）：{count}行を読み取りました（{secs}秒）'**
  String awExtractDone(int count, int secs);

  /// No description provided for @awVerifyStart.
  ///
  /// In ja, this message translates to:
  /// **'AI（2回目）：{count}行を原本と照らして確認しています…'**
  String awVerifyStart(int count);

  /// No description provided for @awVerifyDone.
  ///
  /// In ja, this message translates to:
  /// **'AI（2回目）：確認が終わりました（{secs}秒）'**
  String awVerifyDone(int secs);

  /// No description provided for @awVerifySkipped.
  ///
  /// In ja, this message translates to:
  /// **'時間が足りないため2回目の確認を省きました（全行を要確認にします）'**
  String get awVerifySkipped;

  /// No description provided for @awCompareDone.
  ///
  /// In ja, this message translates to:
  /// **'1回目と2回目を比べました：食い違い{disagree}行・追加{added}行・欠落{dropped}行'**
  String awCompareDone(int disagree, int added, int dropped);

  /// No description provided for @awSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先：{name}'**
  String awSupplier(String name);

  /// No description provided for @awMatching.
  ///
  /// In ja, this message translates to:
  /// **'{count}行を商品ライブラリーと照合しています'**
  String awMatching(int count);

  /// No description provided for @awMatched.
  ///
  /// In ja, this message translates to:
  /// **'照合しました：登録済みの商品 {known}/{count}行（ここまで{secs}秒）'**
  String awMatched(int known, int count, int secs);

  /// No description provided for @awNothingRead.
  ///
  /// In ja, this message translates to:
  /// **'明細を読み取れませんでした'**
  String get awNothingRead;

  /// No description provided for @awFailed.
  ///
  /// In ja, this message translates to:
  /// **'止まりました：{message}'**
  String awFailed(String message);

  /// No description provided for @awJudgingHeadings.
  ///
  /// In ja, this message translates to:
  /// **'知らない列見出しの意味をAIに判定させています'**
  String get awJudgingHeadings;

  /// No description provided for @awJansByCode.
  ///
  /// In ja, this message translates to:
  /// **'JANのない品番について、記録済みのJANを探しています'**
  String get awJansByCode;

  /// No description provided for @awJansWeb.
  ///
  /// In ja, this message translates to:
  /// **'JANが印字されていない品番を、AIがネットで探しています {done}/{total}'**
  String awJansWeb(int done, int total);

  /// No description provided for @awDone.
  ///
  /// In ja, this message translates to:
  /// **'読み取りが終わりました：{count}行'**
  String awDone(int count);

  /// No description provided for @rcCategory.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリー（上位 › 下位）'**
  String get rcCategory;

  /// No description provided for @rcNamesFinding.
  ///
  /// In ja, this message translates to:
  /// **'商品名をWebで探しています {done}/{total}'**
  String rcNamesFinding(int done, int total);

  /// No description provided for @rcClassifying.
  ///
  /// In ja, this message translates to:
  /// **'上位・下位カテゴリーをAIで分類しています {done}/{total}'**
  String rcClassifying(int done, int total);

  /// No description provided for @rcClassifyingCell.
  ///
  /// In ja, this message translates to:
  /// **'分類中…'**
  String get rcClassifyingCell;

  /// No description provided for @rcNameWeb.
  ///
  /// In ja, this message translates to:
  /// **'Web'**
  String get rcNameWeb;

  /// No description provided for @rcNameWebHint.
  ///
  /// In ja, this message translates to:
  /// **'Webで見つけた商品名です（出典: {url}）。違っていれば書き直してください'**
  String rcNameWebHint(String url);

  /// No description provided for @aiUsageToday.
  ///
  /// In ja, this message translates to:
  /// **'今日の利用：AI {calls}回・PDF/画像 {documents}件'**
  String aiUsageToday(int calls, int documents);

  /// No description provided for @awExtractRetry.
  ///
  /// In ja, this message translates to:
  /// **'AI：読めた行が少なすぎるため（{count}行）、全行を読み直しています…'**
  String awExtractRetry(int count);

  /// No description provided for @awExtractRetryExpected.
  ///
  /// In ja, this message translates to:
  /// **'AI：確認で約{expected}行あると分かったため、全項目を読み直しています…'**
  String awExtractRetryExpected(int expected);

  /// No description provided for @cfCategory.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリー'**
  String get cfCategory;

  /// No description provided for @cfAll.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリー: すべて'**
  String get cfAll;

  /// No description provided for @cfChosen.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリー: {names}'**
  String cfChosen(String names);

  /// No description provided for @cfSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'上位・下位カテゴリー名で探す（例: 筆記具、ボールペン）'**
  String get cfSearchHint;

  /// No description provided for @cfClear.
  ///
  /// In ja, this message translates to:
  /// **'すべて解除'**
  String get cfClear;

  /// No description provided for @cfNone.
  ///
  /// In ja, this message translates to:
  /// **'一致するカテゴリーはありません'**
  String get cfNone;

  /// No description provided for @cfHelp.
  ///
  /// In ja, this message translates to:
  /// **'選ぶと、その下のカテゴリーもすべて含みます'**
  String get cfHelp;

  /// No description provided for @cfUnplaced.
  ///
  /// In ja, this message translates to:
  /// **'カテゴリーなし'**
  String get cfUnplaced;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
