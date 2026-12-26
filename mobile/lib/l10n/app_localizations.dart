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

  /// No description provided for @brandSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'WMS'**
  String get brandSubtitle;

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

  /// No description provided for @lineCount.
  ///
  /// In ja, this message translates to:
  /// **'{count, plural, other{{count}件の明細}}'**
  String lineCount(int count);

  /// No description provided for @actionCancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get actionCancel;

  /// No description provided for @working.
  ///
  /// In ja, this message translates to:
  /// **'処理中…'**
  String get working;

  /// No description provided for @actionOk.
  ///
  /// In ja, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// Keyboard shortcut help sheet.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get close;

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

  /// Notation dialects / training (0105-0106): productMakerRequired
  ///
  /// In ja, this message translates to:
  /// **'メーカーを入力してください（商品には必ずメーカーが必要です）'**
  String get productMakerRequired;

  /// No description provided for @errorOffline.
  ///
  /// In ja, this message translates to:
  /// **'通信できません。確定は通信が戻ってから行ってください（数え・検品の記録は端末に保存されます）。'**
  String get errorOffline;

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

  /// No description provided for @siUndoBelowZero.
  ///
  /// In ja, this message translates to:
  /// **'この商品はすでに出庫・移動などで在庫が減っているため、検品を取り消すと在庫がマイナスになります。先に在庫を確認してください。'**
  String get siUndoBelowZero;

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

  /// No description provided for @wmErrDate.
  ///
  /// In ja, this message translates to:
  /// **'カレンダーのメモには日付を選んでください'**
  String get wmErrDate;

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

  /// No description provided for @ofErrNotPlanned.
  ///
  /// In ja, this message translates to:
  /// **'この出庫は予定ではありません（すでに確定・取り消し済み）'**
  String get ofErrNotPlanned;

  /// No description provided for @ofErrShipDayFuture.
  ///
  /// In ja, this message translates to:
  /// **'未来の日付では出庫済みにできません。実際に出した日を選んでください。'**
  String get ofErrShipDayFuture;

  /// No description provided for @ofErrNotShipped.
  ///
  /// In ja, this message translates to:
  /// **'この出庫は出庫済みではありません'**
  String get ofErrNotShipped;

  /// No description provided for @ofErrNotEditable.
  ///
  /// In ja, this message translates to:
  /// **'この出庫は出庫済みか取り消し済みのため、中身を直せません。直すときは「出庫予定に戻す」を使ってください。'**
  String get ofErrNotEditable;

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

  /// No description provided for @ocLocked.
  ///
  /// In ja, this message translates to:
  /// **'出庫済みのため、費用と証拠を変えられるのはシステム管理者だけです。'**
  String get ocLocked;

  /// No description provided for @ocErrNegative.
  ///
  /// In ja, this message translates to:
  /// **'マイナスの金額は入れられません'**
  String get ocErrNegative;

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

  /// No description provided for @pcNavDashboard.
  ///
  /// In ja, this message translates to:
  /// **'ダッシュボード'**
  String get pcNavDashboard;

  /// No description provided for @pcNavCases.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get pcNavCases;

  /// No description provided for @pcNavShipments.
  ///
  /// In ja, this message translates to:
  /// **'出庫・パッキング'**
  String get pcNavShipments;

  /// No description provided for @pcStatusInquiry.
  ///
  /// In ja, this message translates to:
  /// **'返信待ち'**
  String get pcStatusInquiry;

  /// No description provided for @pcStatusAnswered.
  ///
  /// In ja, this message translates to:
  /// **'返信あり'**
  String get pcStatusAnswered;

  /// No description provided for @pcStatusReplied.
  ///
  /// In ja, this message translates to:
  /// **'最終案を送付'**
  String get pcStatusReplied;

  /// No description provided for @pcStatusConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'正式発注済み'**
  String get pcStatusConfirmed;

  /// No description provided for @pcStatusDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品あり'**
  String get pcStatusDelivered;

  /// No description provided for @pcStatusClosed.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get pcStatusClosed;

  /// No description provided for @pcStepInquiry.
  ///
  /// In ja, this message translates to:
  /// **'発注（問い合わせ）'**
  String get pcStepInquiry;

  /// No description provided for @pcStepAnswer.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の返信'**
  String get pcStepAnswer;

  /// No description provided for @pcStepReply.
  ///
  /// In ja, this message translates to:
  /// **'最終案（数量の調整）'**
  String get pcStepReply;

  /// No description provided for @pcStepConfirm.
  ///
  /// In ja, this message translates to:
  /// **'正式発注'**
  String get pcStepConfirm;

  /// No description provided for @pcStepDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品'**
  String get pcStepDelivery;

  /// No description provided for @pcStepShipment.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get pcStepShipment;

  /// No description provided for @pcStepNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get pcStepNote;

  /// No description provided for @pcColNo.
  ///
  /// In ja, this message translates to:
  /// **'No'**
  String get pcColNo;

  /// No description provided for @pcColJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN'**
  String get pcColJan;

  /// No description provided for @pcColMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get pcColMaker;

  /// No description provided for @pcColProductCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get pcColProductCode;

  /// No description provided for @pcColName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get pcColName;

  /// No description provided for @pcColNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get pcColNote;

  /// No description provided for @pcColWished.
  ///
  /// In ja, this message translates to:
  /// **'希望'**
  String get pcColWished;

  /// No description provided for @pcColAvailable.
  ///
  /// In ja, this message translates to:
  /// **'有無'**
  String get pcColAvailable;

  /// No description provided for @pcColAvailableQty.
  ///
  /// In ja, this message translates to:
  /// **'提供可能'**
  String get pcColAvailableQty;

  /// No description provided for @pcColOfferGap.
  ///
  /// In ja, this message translates to:
  /// **'差(提供−希望)'**
  String get pcColOfferGap;

  /// No description provided for @pcColReply.
  ///
  /// In ja, this message translates to:
  /// **'最終案'**
  String get pcColReply;

  /// No description provided for @pcColConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'正式発注'**
  String get pcColConfirmed;

  /// No description provided for @pcColDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品'**
  String get pcColDelivered;

  /// No description provided for @pcColDeliveredSoFar.
  ///
  /// In ja, this message translates to:
  /// **'納品済'**
  String get pcColDeliveredSoFar;

  /// No description provided for @pcColDeliveredNow.
  ///
  /// In ja, this message translates to:
  /// **'今回納品'**
  String get pcColDeliveredNow;

  /// No description provided for @pcColDeliveryGap.
  ///
  /// In ja, this message translates to:
  /// **'差(納品−確定)'**
  String get pcColDeliveryGap;

  /// No description provided for @pcColShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get pcColShipped;

  /// No description provided for @pcColStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get pcColStock;

  /// No description provided for @pcColGap.
  ///
  /// In ja, this message translates to:
  /// **'差'**
  String get pcColGap;

  /// No description provided for @pcColQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get pcColQty;

  /// No description provided for @pcColPallet.
  ///
  /// In ja, this message translates to:
  /// **'パレット'**
  String get pcColPallet;

  /// No description provided for @pcColPalletSize.
  ///
  /// In ja, this message translates to:
  /// **'サイズ'**
  String get pcColPalletSize;

  /// No description provided for @pcColWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量(kg)'**
  String get pcColWeight;

  /// No description provided for @pcAvailYes.
  ///
  /// In ja, this message translates to:
  /// **'あり'**
  String get pcAvailYes;

  /// No description provided for @pcAvailNo.
  ///
  /// In ja, this message translates to:
  /// **'なし'**
  String get pcAvailNo;

  /// No description provided for @pcAvailPartial.
  ///
  /// In ja, this message translates to:
  /// **'一部'**
  String get pcAvailPartial;

  /// No description provided for @pcErrOverStock.
  ///
  /// In ja, this message translates to:
  /// **'この注文の在庫を超えています'**
  String get pcErrOverStock;

  /// No description provided for @pcErrCaseClosed.
  ///
  /// In ja, this message translates to:
  /// **'完了した案件です（再開してから記録してください）'**
  String get pcErrCaseClosed;

  /// No description provided for @pcErrNoLines.
  ///
  /// In ja, this message translates to:
  /// **'商品の行がありません'**
  String get pcErrNoLines;

  /// No description provided for @pcErrShipmentEmpty.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストに商品がありません'**
  String get pcErrShipmentEmpty;

  /// No description provided for @pcErrShipmentNotPlanned.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み・取消済みのため変更できません'**
  String get pcErrShipmentNotPlanned;

  /// No description provided for @pcErrFileKind.
  ///
  /// In ja, this message translates to:
  /// **'読めないファイルです（Excel・CSV・PDF・画像）'**
  String get pcErrFileKind;

  /// No description provided for @pcErrNotPermitted.
  ///
  /// In ja, this message translates to:
  /// **'この操作の権限がありません'**
  String get pcErrNotPermitted;

  /// No description provided for @pcSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get pcSupplier;

  /// No description provided for @pcWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'納品先倉庫'**
  String get pcWarehouse;

  /// No description provided for @pcClassCode.
  ///
  /// In ja, this message translates to:
  /// **'識別コード'**
  String get pcClassCode;

  /// No description provided for @pcClassCodeHelp.
  ///
  /// In ja, this message translates to:
  /// **'納品先の識別番号'**
  String get pcClassCodeHelp;

  /// No description provided for @pcWishDate.
  ///
  /// In ja, this message translates to:
  /// **'作成日'**
  String get pcWishDate;

  /// No description provided for @pcWishDateHelp.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名の8桁から自動'**
  String get pcWishDateHelp;

  /// No description provided for @pcWishDateShort.
  ///
  /// In ja, this message translates to:
  /// **'作成日 {s}'**
  String pcWishDateShort(String s);

  /// No description provided for @pcCaseNo.
  ///
  /// In ja, this message translates to:
  /// **'案件番号'**
  String get pcCaseNo;

  /// No description provided for @pcStatus.
  ///
  /// In ja, this message translates to:
  /// **'状態'**
  String get pcStatus;

  /// No description provided for @pcTotal.
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get pcTotal;

  /// No description provided for @pcTitle.
  ///
  /// In ja, this message translates to:
  /// **'件名'**
  String get pcTitle;

  /// No description provided for @pcNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get pcNote;

  /// No description provided for @pcSentAt.
  ///
  /// In ja, this message translates to:
  /// **'送信日時'**
  String get pcSentAt;

  /// No description provided for @pcHappenedAt.
  ///
  /// In ja, this message translates to:
  /// **'日時'**
  String get pcHappenedAt;

  /// No description provided for @pcCaseHeader.
  ///
  /// In ja, this message translates to:
  /// **'案件'**
  String get pcCaseHeader;

  /// No description provided for @pcLines.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get pcLines;

  /// No description provided for @pcLinesCount.
  ///
  /// In ja, this message translates to:
  /// **'{n}行'**
  String pcLinesCount(int n);

  /// No description provided for @pcDaysSince.
  ///
  /// In ja, this message translates to:
  /// **'{n}日経過'**
  String pcDaysSince(int n);

  /// No description provided for @pcAfterDays.
  ///
  /// In ja, this message translates to:
  /// **'+{n}日'**
  String pcAfterDays(int n);

  /// No description provided for @pcDeliveredOn.
  ///
  /// In ja, this message translates to:
  /// **'納品日 {s}'**
  String pcDeliveredOn(String s);

  /// No description provided for @pcInquiryHeading.
  ///
  /// In ja, this message translates to:
  /// **'発注（在庫・供給可否のお問い合わせ）'**
  String get pcInquiryHeading;

  /// No description provided for @pcComparisonHeading.
  ///
  /// In ja, this message translates to:
  /// **'希望・回答・確定・納品の比較'**
  String get pcComparisonHeading;

  /// No description provided for @pcComparison.
  ///
  /// In ja, this message translates to:
  /// **'比較表'**
  String get pcComparison;

  /// No description provided for @pcPackingList.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリスト'**
  String get pcPackingList;

  /// No description provided for @pcShipNo.
  ///
  /// In ja, this message translates to:
  /// **'出庫番号'**
  String get pcShipNo;

  /// No description provided for @pcShipDate.
  ///
  /// In ja, this message translates to:
  /// **'出庫日'**
  String get pcShipDate;

  /// No description provided for @pcDestination.
  ///
  /// In ja, this message translates to:
  /// **'送り先'**
  String get pcDestination;

  /// No description provided for @pcPalletCount.
  ///
  /// In ja, this message translates to:
  /// **'パレット数'**
  String get pcPalletCount;

  /// No description provided for @pcPalletCountN.
  ///
  /// In ja, this message translates to:
  /// **'{n}パレット'**
  String pcPalletCountN(int n);

  /// No description provided for @pcPalletNo.
  ///
  /// In ja, this message translates to:
  /// **'パレット {n}'**
  String pcPalletNo(int n);

  /// No description provided for @pcPalletTotal.
  ///
  /// In ja, this message translates to:
  /// **'パレット {n} 小計'**
  String pcPalletTotal(int n);

  /// No description provided for @pcAlertsTitle.
  ///
  /// In ja, this message translates to:
  /// **'発注日から{n}日以上出庫していない商品'**
  String pcAlertsTitle(int n);

  /// No description provided for @pcAlertsNone.
  ///
  /// In ja, this message translates to:
  /// **'該当する商品はありません'**
  String get pcAlertsNone;

  /// No description provided for @pcAlertsTile.
  ///
  /// In ja, this message translates to:
  /// **'35日超 未出庫'**
  String get pcAlertsTile;

  /// No description provided for @pcAlertQty.
  ///
  /// In ja, this message translates to:
  /// **'出庫 {shipped} / {target}\n在庫 {held}'**
  String pcAlertQty(String shipped, String target, String held);

  /// No description provided for @pcOpenCases.
  ///
  /// In ja, this message translates to:
  /// **'進行中の案件'**
  String get pcOpenCases;

  /// No description provided for @pcStockLines.
  ///
  /// In ja, this message translates to:
  /// **'出庫待ちの在庫(行)'**
  String get pcStockLines;

  /// No description provided for @pcPlannedShipments.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定'**
  String get pcPlannedShipments;

  /// No description provided for @pcFilterOpen.
  ///
  /// In ja, this message translates to:
  /// **'進行中'**
  String get pcFilterOpen;

  /// No description provided for @pcFilterAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get pcFilterAll;

  /// No description provided for @pcSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'案件番号・仕入先・JAN・品番・商品名'**
  String get pcSearchHint;

  /// No description provided for @pcDeliveredRange.
  ///
  /// In ja, this message translates to:
  /// **'納品日'**
  String get pcDeliveredRange;

  /// No description provided for @pcClearDates.
  ///
  /// In ja, this message translates to:
  /// **'日付を解除'**
  String get pcClearDates;

  /// No description provided for @pcNoCases.
  ///
  /// In ja, this message translates to:
  /// **'注文はありません'**
  String get pcNoCases;

  /// No description provided for @pcNewInquiry.
  ///
  /// In ja, this message translates to:
  /// **'新しい発注'**
  String get pcNewInquiry;

  /// No description provided for @pcCasesShown.
  ///
  /// In ja, this message translates to:
  /// **'{n}件'**
  String pcCasesShown(int n);

  /// No description provided for @pcReorder.
  ///
  /// In ja, this message translates to:
  /// **'再注文'**
  String get pcReorder;

  /// No description provided for @pcReorderAll.
  ///
  /// In ja, this message translates to:
  /// **'表示中の{n}件を再注文'**
  String pcReorderAll(int n);

  /// No description provided for @pcReorderAllConfirm.
  ///
  /// In ja, this message translates to:
  /// **'{n}件の注文を、納品された数で再注文します（発注日 {s}）。'**
  String pcReorderAllConfirm(int n, String s);

  /// No description provided for @pcReorderedN.
  ///
  /// In ja, this message translates to:
  /// **'{n}件の注文を作成しました'**
  String pcReorderedN(int n);

  /// No description provided for @pcReorderOf.
  ///
  /// In ja, this message translates to:
  /// **'再注文元: {s}'**
  String pcReorderOf(String s);

  /// No description provided for @pcSaveInquiry.
  ///
  /// In ja, this message translates to:
  /// **'発注を保存'**
  String get pcSaveInquiry;

  /// No description provided for @pcNeedSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を選んでください'**
  String get pcNeedSupplier;

  /// No description provided for @pcReadFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから読み込む'**
  String get pcReadFile;

  /// No description provided for @pcAddRow.
  ///
  /// In ja, this message translates to:
  /// **'行を追加'**
  String get pcAddRow;

  /// No description provided for @pcRemoveRow.
  ///
  /// In ja, this message translates to:
  /// **'行を外す'**
  String get pcRemoveRow;

  /// No description provided for @pcFromFile.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだファイル: {s}'**
  String pcFromFile(String s);

  /// No description provided for @pcLinesEmptyHint.
  ///
  /// In ja, this message translates to:
  /// **'希望リスト（Excel・CSV・PDF）を読み込むか、行を追加してください。'**
  String get pcLinesEmptyHint;

  /// No description provided for @pcReadDone.
  ///
  /// In ja, this message translates to:
  /// **'{n}行を読み取りました'**
  String pcReadDone(int n);

  /// No description provided for @pcReadMatched.
  ///
  /// In ja, this message translates to:
  /// **'{a}行を案件の商品に反映、{b}行を新しく追加'**
  String pcReadMatched(int a, int b);

  /// No description provided for @pcReadingTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取り中'**
  String get pcReadingTitle;

  /// No description provided for @pcReadingElapsed.
  ///
  /// In ja, this message translates to:
  /// **'経過 {s}（PDFは1〜3分ほどかかります）'**
  String pcReadingElapsed(String s);

  /// No description provided for @pcCancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get pcCancel;

  /// No description provided for @pcSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get pcSave;

  /// No description provided for @pcRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録する'**
  String get pcRecord;

  /// No description provided for @pcRecordStep.
  ///
  /// In ja, this message translates to:
  /// **'{s}を記録'**
  String pcRecordStep(String s);

  /// No description provided for @pcStepWhen.
  ///
  /// In ja, this message translates to:
  /// **'いつ'**
  String get pcStepWhen;

  /// No description provided for @pcStepHint.
  ///
  /// In ja, this message translates to:
  /// **'空欄の行は送りません。「前の数で埋める」で前のステップの数を入れてから直せます。'**
  String get pcStepHint;

  /// No description provided for @pcDeliveryHint.
  ///
  /// In ja, this message translates to:
  /// **'今回届いた数を入れます（前回までの納品に足されます）。'**
  String get pcDeliveryHint;

  /// No description provided for @pcFillPrevious.
  ///
  /// In ja, this message translates to:
  /// **'前の数で埋める'**
  String get pcFillPrevious;

  /// No description provided for @pcFillRemaining.
  ///
  /// In ja, this message translates to:
  /// **'残りの数で埋める'**
  String get pcFillRemaining;

  /// No description provided for @pcTimeline.
  ///
  /// In ja, this message translates to:
  /// **'経過'**
  String get pcTimeline;

  /// No description provided for @pcNoSteps.
  ///
  /// In ja, this message translates to:
  /// **'まだ記録はありません'**
  String get pcNoSteps;

  /// No description provided for @pcFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get pcFile;

  /// No description provided for @pcExportInquiry.
  ///
  /// In ja, this message translates to:
  /// **'発注用Excel'**
  String get pcExportInquiry;

  /// No description provided for @pcExportComparison.
  ///
  /// In ja, this message translates to:
  /// **'比較表Excel'**
  String get pcExportComparison;

  /// No description provided for @pcEditHeader.
  ///
  /// In ja, this message translates to:
  /// **'案件を編集'**
  String get pcEditHeader;

  /// No description provided for @pcClose.
  ///
  /// In ja, this message translates to:
  /// **'完了にする'**
  String get pcClose;

  /// No description provided for @pcReopen.
  ///
  /// In ja, this message translates to:
  /// **'再開する'**
  String get pcReopen;

  /// No description provided for @pcClosedHint.
  ///
  /// In ja, this message translates to:
  /// **'完了した案件です。記録するにはメニューから再開してください。'**
  String get pcClosedHint;

  /// No description provided for @pcNoShipments.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストはありません'**
  String get pcNoShipments;

  /// No description provided for @pcNewShipment.
  ///
  /// In ja, this message translates to:
  /// **'新しいパッキングリスト'**
  String get pcNewShipment;

  /// No description provided for @pcShipPlanned.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定'**
  String get pcShipPlanned;

  /// No description provided for @pcShipShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み'**
  String get pcShipShipped;

  /// No description provided for @pcShipCancelled.
  ///
  /// In ja, this message translates to:
  /// **'取消'**
  String get pcShipCancelled;

  /// No description provided for @pcShipmentHeader.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get pcShipmentHeader;

  /// No description provided for @pcStockToShip.
  ///
  /// In ja, this message translates to:
  /// **'この注文の在庫（{n}行）'**
  String pcStockToShip(int n);

  /// No description provided for @pcNoStock.
  ///
  /// In ja, this message translates to:
  /// **'出庫できる在庫はありません'**
  String get pcNoStock;

  /// No description provided for @pcLeft.
  ///
  /// In ja, this message translates to:
  /// **'残 {s}'**
  String pcLeft(String s);

  /// No description provided for @pcAddToPallet.
  ///
  /// In ja, this message translates to:
  /// **'パレット {n} に積む'**
  String pcAddToPallet(int n);

  /// No description provided for @pcAddPallet.
  ///
  /// In ja, this message translates to:
  /// **'パレットを追加'**
  String get pcAddPallet;

  /// No description provided for @pcRemovePallet.
  ///
  /// In ja, this message translates to:
  /// **'パレットを外す'**
  String get pcRemovePallet;

  /// No description provided for @pcPalletCurrent.
  ///
  /// In ja, this message translates to:
  /// **'積み先'**
  String get pcPalletCurrent;

  /// No description provided for @pcPalletEmptyHint.
  ///
  /// In ja, this message translates to:
  /// **'上の在庫から「積む」で載せます'**
  String get pcPalletEmptyHint;

  /// No description provided for @pcSavePlan.
  ///
  /// In ja, this message translates to:
  /// **'予定を保存'**
  String get pcSavePlan;

  /// No description provided for @pcShipNow.
  ///
  /// In ja, this message translates to:
  /// **'出庫する'**
  String get pcShipNow;

  /// No description provided for @pcCancelShipment.
  ///
  /// In ja, this message translates to:
  /// **'予定を取り消す'**
  String get pcCancelShipment;

  /// No description provided for @pcShipConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'出庫しますか？'**
  String get pcShipConfirmTitle;

  /// No description provided for @pcShipConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'{day} に合計 {qty} を出庫し、各案件の在庫から引きます。'**
  String pcShipConfirmBody(String day, String qty);

  /// No description provided for @pcShippedToast.
  ///
  /// In ja, this message translates to:
  /// **'出庫しました'**
  String get pcShippedToast;

  /// No description provided for @pcSavedToast.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get pcSavedToast;

  /// No description provided for @pcExportPackingXlsx.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストをダウンロード（Excel）'**
  String get pcExportPackingXlsx;

  /// No description provided for @pcExportPackingPdf.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリスト（PDF・印刷用）'**
  String get pcExportPackingPdf;

  /// No description provided for @pcStepInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書・支払'**
  String get pcStepInvoice;

  /// No description provided for @pcColUnitPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get pcColUnitPrice;

  /// No description provided for @pcColNameEn.
  ///
  /// In ja, this message translates to:
  /// **'英語名（一般名称）'**
  String get pcColNameEn;

  /// No description provided for @pcColDescriptionEn.
  ///
  /// In ja, this message translates to:
  /// **'Description（英語の一般名称）'**
  String get pcColDescriptionEn;

  /// No description provided for @pcColAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額'**
  String get pcColAmount;

  /// No description provided for @pcInvoiced.
  ///
  /// In ja, this message translates to:
  /// **'請求書あり'**
  String get pcInvoiced;

  /// No description provided for @pcPaid.
  ///
  /// In ja, this message translates to:
  /// **'支払済み'**
  String get pcPaid;

  /// No description provided for @pcInvoiceSection.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get pcInvoiceSection;

  /// No description provided for @pcPaymentSection.
  ///
  /// In ja, this message translates to:
  /// **'支払（振込）'**
  String get pcPaymentSection;

  /// No description provided for @pcInvoicedAt.
  ///
  /// In ja, this message translates to:
  /// **'請求書の受領日時'**
  String get pcInvoicedAt;

  /// No description provided for @pcInvoiceNo.
  ///
  /// In ja, this message translates to:
  /// **'請求書番号'**
  String get pcInvoiceNo;

  /// No description provided for @pcInvoiceAmount.
  ///
  /// In ja, this message translates to:
  /// **'請求金額'**
  String get pcInvoiceAmount;

  /// No description provided for @pcInvoiceFile.
  ///
  /// In ja, this message translates to:
  /// **'請求書ファイル'**
  String get pcInvoiceFile;

  /// No description provided for @pcPaidAt.
  ///
  /// In ja, this message translates to:
  /// **'支払日時'**
  String get pcPaidAt;

  /// No description provided for @pcPaidAmount.
  ///
  /// In ja, this message translates to:
  /// **'支払金額'**
  String get pcPaidAmount;

  /// No description provided for @pcPaymentFile.
  ///
  /// In ja, this message translates to:
  /// **'振込控え'**
  String get pcPaymentFile;

  /// No description provided for @pcPaidInFull.
  ///
  /// In ja, this message translates to:
  /// **'請求金額どおり支払'**
  String get pcPaidInFull;

  /// No description provided for @pcNotYet.
  ///
  /// In ja, this message translates to:
  /// **'未'**
  String get pcNotYet;

  /// No description provided for @pcNoFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルなし'**
  String get pcNoFile;

  /// No description provided for @pcChooseFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選ぶ'**
  String get pcChooseFile;

  /// No description provided for @pcReadInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書を読み取る'**
  String get pcReadInvoice;

  /// No description provided for @pcInvoiceRead.
  ///
  /// In ja, this message translates to:
  /// **'{n}行の単価を読み取りました'**
  String pcInvoiceRead(int n);

  /// No description provided for @pcUnitPrices.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get pcUnitPrices;

  /// No description provided for @pcLinesTotal.
  ///
  /// In ja, this message translates to:
  /// **'合計 {s}'**
  String pcLinesTotal(String s);

  /// No description provided for @pcEventInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書を受領'**
  String get pcEventInvoice;

  /// No description provided for @pcEventPayment.
  ///
  /// In ja, this message translates to:
  /// **'支払（振込）'**
  String get pcEventPayment;

  /// No description provided for @pcEventCorrection.
  ///
  /// In ja, this message translates to:
  /// **'修正'**
  String get pcEventCorrection;

  /// No description provided for @pcTapToCorrect.
  ///
  /// In ja, this message translates to:
  /// **'読み取りの誤りは行をタップして修正できます（修正の前後は経過に残ります）。'**
  String get pcTapToCorrect;

  /// No description provided for @pcCorrected.
  ///
  /// In ja, this message translates to:
  /// **'修正あり'**
  String get pcCorrected;

  /// No description provided for @pcCorrectLine.
  ///
  /// In ja, this message translates to:
  /// **'{n}行目を修正'**
  String pcCorrectLine(int n);

  /// No description provided for @pcCorrectHint.
  ///
  /// In ja, this message translates to:
  /// **'修正できるのは発注管理の権限がある人だけです。修正前の内容と理由は経過に残ります。'**
  String get pcCorrectHint;

  /// No description provided for @pcCorrectWhy.
  ///
  /// In ja, this message translates to:
  /// **'修正の理由（例: 読み取り違い）'**
  String get pcCorrectWhy;

  /// No description provided for @pcRemoveLine.
  ///
  /// In ja, this message translates to:
  /// **'この行を外す'**
  String get pcRemoveLine;

  /// No description provided for @pcFillEnglish.
  ///
  /// In ja, this message translates to:
  /// **'英語名をAIで付ける'**
  String get pcFillEnglish;

  /// No description provided for @pcEnglishFilled.
  ///
  /// In ja, this message translates to:
  /// **'{n}件の英語名を付けました'**
  String pcEnglishFilled(int n);

  /// No description provided for @pcJanDiffersCase.
  ///
  /// In ja, this message translates to:
  /// **'品番で照合しましたが、ファイルのJAN {a} が案件のJAN {b} と違います'**
  String pcJanDiffersCase(String a, String b);

  /// No description provided for @pcJanWarnings.
  ///
  /// In ja, this message translates to:
  /// **'JANの不一致 {n}件（赤い行）を確認してください'**
  String pcJanWarnings(int n);

  /// No description provided for @pcExportShipmentInvoice.
  ///
  /// In ja, this message translates to:
  /// **'インボイス（国内配送・Excel）'**
  String get pcExportShipmentInvoice;

  /// No description provided for @pcPickByCodeHint.
  ///
  /// In ja, this message translates to:
  /// **'品番・JANを入力/スキャンしてEnterで積む'**
  String get pcPickByCodeHint;

  /// No description provided for @pcCodeManyHits.
  ///
  /// In ja, this message translates to:
  /// **'{n}件あります。絞り込んで選んでください'**
  String pcCodeManyHits(int n);

  /// No description provided for @pcNoneLeft.
  ///
  /// In ja, this message translates to:
  /// **'残りがありません'**
  String get pcNoneLeft;

  /// No description provided for @pcPickedToPallet.
  ///
  /// In ja, this message translates to:
  /// **'{name} を {qty} パレット {n} に積みました'**
  String pcPickedToPallet(String name, String qty, int n);

  /// No description provided for @pcStageOrder.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get pcStageOrder;

  /// No description provided for @pcStageAnswer.
  ///
  /// In ja, this message translates to:
  /// **'返信'**
  String get pcStageAnswer;

  /// No description provided for @pcStageReply.
  ///
  /// In ja, this message translates to:
  /// **'最終案・正式発注'**
  String get pcStageReply;

  /// No description provided for @pcStageConfirm.
  ///
  /// In ja, this message translates to:
  /// **'正式発注'**
  String get pcStageConfirm;

  /// No description provided for @pcStageInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求・支払'**
  String get pcStageInvoice;

  /// No description provided for @pcStageDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品'**
  String get pcStageDelivery;

  /// No description provided for @pcStagePacking.
  ///
  /// In ja, this message translates to:
  /// **'在庫整理（パレット）'**
  String get pcStagePacking;

  /// No description provided for @pcStageShipment.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get pcStageShipment;

  /// No description provided for @pcStageShipmentInvoice.
  ///
  /// In ja, this message translates to:
  /// **'インボイス作成'**
  String get pcStageShipmentInvoice;

  /// No description provided for @pcStageDone.
  ///
  /// In ja, this message translates to:
  /// **'済'**
  String get pcStageDone;

  /// No description provided for @pcStagePartial.
  ///
  /// In ja, this message translates to:
  /// **'進行中'**
  String get pcStagePartial;

  /// No description provided for @pcStageNone.
  ///
  /// In ja, this message translates to:
  /// **'未'**
  String get pcStageNone;

  /// No description provided for @pcOrderFlow.
  ///
  /// In ja, this message translates to:
  /// **'注文の流れ'**
  String get pcOrderFlow;

  /// No description provided for @pcOrderHeader.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get pcOrderHeader;

  /// No description provided for @pcOrderNo.
  ///
  /// In ja, this message translates to:
  /// **'注文番号'**
  String get pcOrderNo;

  /// No description provided for @pcSuppliersSection.
  ///
  /// In ja, this message translates to:
  /// **'仕入先（{n}社）'**
  String pcSuppliersSection(int n);

  /// No description provided for @pcAddSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を追加'**
  String get pcAddSupplier;

  /// No description provided for @pcSuppliersAsked.
  ///
  /// In ja, this message translates to:
  /// **'問い合わせる仕入先'**
  String get pcSuppliersAsked;

  /// No description provided for @pcSuppliersAskedHelp.
  ///
  /// In ja, this message translates to:
  /// **'選んだ仕入先それぞれに同じ発注リストを送ります'**
  String get pcSuppliersAskedHelp;

  /// No description provided for @pcAskForLines.
  ///
  /// In ja, this message translates to:
  /// **'問い合わせる商品'**
  String get pcAskForLines;

  /// No description provided for @pcSendInquiry.
  ///
  /// In ja, this message translates to:
  /// **'発注（問い合わせ）を作成'**
  String get pcSendInquiry;

  /// No description provided for @pcShipmentsSection.
  ///
  /// In ja, this message translates to:
  /// **'出庫・パッキング'**
  String get pcShipmentsSection;

  /// No description provided for @pcNoShipmentsForOrder.
  ///
  /// In ja, this message translates to:
  /// **'まだ出庫はありません'**
  String get pcNoShipmentsForOrder;

  /// No description provided for @pcWithOtherOrders.
  ///
  /// In ja, this message translates to:
  /// **'他{n}件の注文と同梱'**
  String pcWithOtherOrders(int n);

  /// No description provided for @pcDocsSection.
  ///
  /// In ja, this message translates to:
  /// **'書類'**
  String get pcDocsSection;

  /// No description provided for @pcNoDocs.
  ///
  /// In ja, this message translates to:
  /// **'書類はまだありません'**
  String get pcNoDocs;

  /// No description provided for @pcDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get pcDownload;

  /// No description provided for @pcDocOrderSheet.
  ///
  /// In ja, this message translates to:
  /// **'発注書'**
  String get pcDocOrderSheet;

  /// No description provided for @pcDocComparison.
  ///
  /// In ja, this message translates to:
  /// **'比較表'**
  String get pcDocComparison;

  /// No description provided for @pcDocPackingList.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリスト'**
  String get pcDocPackingList;

  /// No description provided for @pcDocInvoice.
  ///
  /// In ja, this message translates to:
  /// **'インボイス'**
  String get pcDocInvoice;

  /// No description provided for @pcDocOther.
  ///
  /// In ja, this message translates to:
  /// **'書類'**
  String get pcDocOther;

  /// No description provided for @pcDocKept.
  ///
  /// In ja, this message translates to:
  /// **'{kind}を保存しました（v{v}）'**
  String pcDocKept(String kind, int v);

  /// No description provided for @pcEventDoc.
  ///
  /// In ja, this message translates to:
  /// **'{kind} 作成（v{v}）'**
  String pcEventDoc(String kind, int v);

  /// No description provided for @pcEventPacking.
  ///
  /// In ja, this message translates to:
  /// **'在庫整理（パレット） {s}'**
  String pcEventPacking(String s);

  /// No description provided for @pcEventShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫 {s}'**
  String pcEventShipped(String s);

  /// No description provided for @pcEditOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文を編集'**
  String get pcEditOrder;

  /// No description provided for @pcEditOrderHint.
  ///
  /// In ja, this message translates to:
  /// **'識別コード・倉庫・発注日は各仕入先の案件にも反映されます'**
  String get pcEditOrderHint;

  /// No description provided for @pcColOrderGap.
  ///
  /// In ja, this message translates to:
  /// **'差(正式発注−発注)'**
  String get pcColOrderGap;

  /// No description provided for @pcPerSupplierHint.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の列: 提供可能 / 正式発注'**
  String get pcPerSupplierHint;

  /// No description provided for @pcExtrasTitle.
  ///
  /// In ja, this message translates to:
  /// **'仕入先からの追加提案（発注になかった商品）'**
  String get pcExtrasTitle;

  /// No description provided for @pcWishListFile.
  ///
  /// In ja, this message translates to:
  /// **'発注リスト（元ファイル）'**
  String get pcWishListFile;

  /// No description provided for @pcOpenOrders.
  ///
  /// In ja, this message translates to:
  /// **'進行中の注文'**
  String get pcOpenOrders;

  /// No description provided for @pcShipmentOrdersDocs.
  ///
  /// In ja, this message translates to:
  /// **'注文と書類'**
  String get pcShipmentOrdersDocs;

  /// No description provided for @pcColJanFound.
  ///
  /// In ja, this message translates to:
  /// **'JAN（品番から）'**
  String get pcColJanFound;

  /// No description provided for @pcTakeFoundJan.
  ///
  /// In ja, this message translates to:
  /// **'このJANにする'**
  String get pcTakeFoundJan;

  /// No description provided for @pcTookFoundJanNote.
  ///
  /// In ja, this message translates to:
  /// **'品番から見つけたJANに修正'**
  String get pcTookFoundJanNote;

  /// No description provided for @pcJanSrcLibrary.
  ///
  /// In ja, this message translates to:
  /// **'商品マスター'**
  String get pcJanSrcLibrary;

  /// No description provided for @pcJanSrcSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先コード'**
  String get pcJanSrcSupplier;

  /// No description provided for @pcJanSrcHistory.
  ///
  /// In ja, this message translates to:
  /// **'過去の確認'**
  String get pcJanSrcHistory;

  /// No description provided for @pcJanSrcCatalog.
  ///
  /// In ja, this message translates to:
  /// **'メーカーカタログ'**
  String get pcJanSrcCatalog;

  /// No description provided for @pcJanSrcWeb.
  ///
  /// In ja, this message translates to:
  /// **'AI検索（ネット）'**
  String get pcJanSrcWeb;

  /// No description provided for @pcJanMissNotFound.
  ///
  /// In ja, this message translates to:
  /// **'見つからず'**
  String get pcJanMissNotFound;

  /// No description provided for @pcJanMissRecent.
  ///
  /// In ja, this message translates to:
  /// **'最近探して見つからず'**
  String get pcJanMissRecent;

  /// No description provided for @pcJanMissNoCode.
  ///
  /// In ja, this message translates to:
  /// **'品番なし'**
  String get pcJanMissNoCode;

  /// No description provided for @pcJanMissError.
  ///
  /// In ja, this message translates to:
  /// **'検索できず'**
  String get pcJanMissError;

  /// No description provided for @pcJanMismatch.
  ///
  /// In ja, this message translates to:
  /// **'JAN {jan} は品番のJAN {found}（{src}）と違います'**
  String pcJanMismatch(String jan, String found, String src);

  /// No description provided for @pcJanMismatchBanner.
  ///
  /// In ja, this message translates to:
  /// **'JANが品番のJANと違う商品が{n}件あります（赤い行）。行をタップして確認・修正してください。'**
  String pcJanMismatchBanner(int n);

  /// No description provided for @pcFindingJans.
  ///
  /// In ja, this message translates to:
  /// **'品番からJANを確認中'**
  String get pcFindingJans;

  /// No description provided for @pcFindingJansHint.
  ///
  /// In ja, this message translates to:
  /// **'商品マスター・仕入先コード・カタログを見たあと、残りをAIがネットで探します（1件10〜20秒ほど）。'**
  String get pcFindingJansHint;

  /// No description provided for @pcFindingJansCount.
  ///
  /// In ja, this message translates to:
  /// **'{a} / {b} 件'**
  String pcFindingJansCount(int a, int b);

  /// No description provided for @pcStopHere.
  ///
  /// In ja, this message translates to:
  /// **'ここで止める'**
  String get pcStopHere;

  /// No description provided for @pcCheckJans.
  ///
  /// In ja, this message translates to:
  /// **'品番からJANを確認'**
  String get pcCheckJans;

  /// No description provided for @pcCheckedJansNote.
  ///
  /// In ja, this message translates to:
  /// **'品番からJANを確認: {n}件見つかり、不一致 {bad}件'**
  String pcCheckedJansNote(int n, int bad);

  /// No description provided for @pcTakeAllFound.
  ///
  /// In ja, this message translates to:
  /// **'品番のJANにそろえる'**
  String get pcTakeAllFound;

  /// No description provided for @pcTakeAllFoundConfirm.
  ///
  /// In ja, this message translates to:
  /// **'{n}件のJANを品番から見つけたJANに修正します（修正履歴に残ります）。'**
  String pcTakeAllFoundConfirm(int n);

  /// No description provided for @pcOpenInOffice.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICEで開く（編集）'**
  String get pcOpenInOffice;

  /// No description provided for @pcOfficeOpened.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICEで開きました。保存すると新しい版として戻ります。'**
  String get pcOfficeOpened;

  /// No description provided for @pcOfficeNotConfigured.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICEがまだ設定されていません（サーバーの場所と合言葉）'**
  String get pcOfficeNotConfigured;

  /// No description provided for @pcOfficeFileKind.
  ///
  /// In ja, this message translates to:
  /// **'この形式はONLYOFFICEで開けません'**
  String get pcOfficeFileKind;

  /// No description provided for @pcOfficeCannotOpen.
  ///
  /// In ja, this message translates to:
  /// **'ブラウザを開けませんでした'**
  String get pcOfficeCannotOpen;

  /// No description provided for @pcUploadVersion.
  ///
  /// In ja, this message translates to:
  /// **'新しい版をアップロード'**
  String get pcUploadVersion;

  /// No description provided for @catNav.
  ///
  /// In ja, this message translates to:
  /// **'カタログ'**
  String get catNav;

  /// No description provided for @catTitle.
  ///
  /// In ja, this message translates to:
  /// **'カタログ'**
  String get catTitle;

  /// No description provided for @catHint.
  ///
  /// In ja, this message translates to:
  /// **'メーカーのカタログ（PDF・価格表など）を年度とメーカーごとに置く場所です。PDFはJANを読み取り、品番からのJAN確認に使います。'**
  String get catHint;

  /// No description provided for @catUpload.
  ///
  /// In ja, this message translates to:
  /// **'カタログを追加'**
  String get catUpload;

  /// No description provided for @catUploadTitle.
  ///
  /// In ja, this message translates to:
  /// **'カタログを追加（{n}件）'**
  String catUploadTitle(int n);

  /// No description provided for @catYear.
  ///
  /// In ja, this message translates to:
  /// **'{n}年'**
  String catYear(int n);

  /// No description provided for @catYearLabel.
  ///
  /// In ja, this message translates to:
  /// **'年度'**
  String get catYearLabel;

  /// No description provided for @catMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get catMaker;

  /// No description provided for @catAllMakers.
  ///
  /// In ja, this message translates to:
  /// **'すべてのメーカー'**
  String get catAllMakers;

  /// No description provided for @catName.
  ///
  /// In ja, this message translates to:
  /// **'カタログ名'**
  String get catName;

  /// No description provided for @catFilterHint.
  ///
  /// In ja, this message translates to:
  /// **'カタログ名・メーカーで絞り込み'**
  String get catFilterHint;

  /// No description provided for @catShowHidden.
  ///
  /// In ja, this message translates to:
  /// **'しまったものも表示'**
  String get catShowHidden;

  /// No description provided for @catNoFiles.
  ///
  /// In ja, this message translates to:
  /// **'まだカタログはありません。「カタログを追加」から入れてください。'**
  String get catNoFiles;

  /// No description provided for @catJans.
  ///
  /// In ja, this message translates to:
  /// **'JAN {n}件'**
  String catJans(int n);

  /// No description provided for @catNotRead.
  ///
  /// In ja, this message translates to:
  /// **'JAN未読み取り'**
  String get catNotRead;

  /// No description provided for @catHidden.
  ///
  /// In ja, this message translates to:
  /// **'しまったもの'**
  String get catHidden;

  /// No description provided for @catOpen.
  ///
  /// In ja, this message translates to:
  /// **'開く'**
  String get catOpen;

  /// No description provided for @catReadJans.
  ///
  /// In ja, this message translates to:
  /// **'JANを読み取る'**
  String get catReadJans;

  /// No description provided for @catReadAgain.
  ///
  /// In ja, this message translates to:
  /// **'JANを読み取り直す'**
  String get catReadAgain;

  /// No description provided for @catEdit.
  ///
  /// In ja, this message translates to:
  /// **'カタログの情報を編集'**
  String get catEdit;

  /// No description provided for @catHide.
  ///
  /// In ja, this message translates to:
  /// **'しまう（一覧から外す）'**
  String get catHide;

  /// No description provided for @catUnhide.
  ///
  /// In ja, this message translates to:
  /// **'一覧に戻す'**
  String get catUnhide;

  /// No description provided for @catKept.
  ///
  /// In ja, this message translates to:
  /// **'{s} を保存しました'**
  String catKept(String s);

  /// No description provided for @catReadOnPc.
  ///
  /// In ja, this message translates to:
  /// **'JANの読み取りはパソコンのブラウザ版で行います'**
  String get catReadOnPc;

  /// No description provided for @catReading.
  ///
  /// In ja, this message translates to:
  /// **'{s} を読み取り中'**
  String catReading(String s);

  /// No description provided for @catReadingPages.
  ///
  /// In ja, this message translates to:
  /// **'{page} / {pages} ページ · JAN {entries}件'**
  String catReadingPages(int page, int pages, int entries);

  /// No description provided for @catReadDone.
  ///
  /// In ja, this message translates to:
  /// **'JANを{n}件読み取りました。品番からのJAN確認に使われます。'**
  String catReadDone(int n);

  /// No description provided for @catReadNotPermitted.
  ///
  /// In ja, this message translates to:
  /// **'JANの読み取りには商品管理の権限が必要です（ファイルは保存済み）'**
  String get catReadNotPermitted;

  /// No description provided for @catReadJansOnUpload.
  ///
  /// In ja, this message translates to:
  /// **'PDFのJANを読み取る'**
  String get catReadJansOnUpload;

  /// No description provided for @catReadJansOnUploadHint.
  ///
  /// In ja, this message translates to:
  /// **'品番とJANの組を取り出し、品番からのJAN確認に使います（数分かかることがあります）'**
  String get catReadJansOnUploadHint;

  /// No description provided for @catSearchTitle.
  ///
  /// In ja, this message translates to:
  /// **'カタログの中を探す'**
  String get catSearchTitle;

  /// No description provided for @catSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'品名（語をスペースで区切る）・品番・JAN'**
  String get catSearchHint;

  /// No description provided for @catHits.
  ///
  /// In ja, this message translates to:
  /// **'{n}件'**
  String catHits(int n);

  /// No description provided for @catPage.
  ///
  /// In ja, this message translates to:
  /// **'{s}ページ'**
  String catPage(String s);

  /// No description provided for @catWebTitle.
  ///
  /// In ja, this message translates to:
  /// **'メーカーのWebカタログ（{n}件）'**
  String catWebTitle(int n);

  /// No description provided for @catWebHint.
  ///
  /// In ja, this message translates to:
  /// **'メーカーのサイトのカタログから読み取ったもの（毎月読み直し）'**
  String get catWebHint;

  /// No description provided for @navGroupOrders.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get navGroupOrders;

  /// No description provided for @navOrders.
  ///
  /// In ja, this message translates to:
  /// **'注文一覧'**
  String get navOrders;

  /// No description provided for @navOrdersHelp.
  ///
  /// In ja, this message translates to:
  /// **'発注から支払・出庫まで、注文ごとの進み具合'**
  String get navOrdersHelp;

  /// No description provided for @navOrderNewHelp.
  ///
  /// In ja, this message translates to:
  /// **'発注Excelを読み込み、注文を作る'**
  String get navOrderNewHelp;

  /// No description provided for @navWaitAnswer.
  ///
  /// In ja, this message translates to:
  /// **'返信待ち'**
  String get navWaitAnswer;

  /// No description provided for @navWaitAnswerHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先からの返信（Excel②）がまだの注文'**
  String get navWaitAnswerHelp;

  /// No description provided for @navWaitConfirm.
  ///
  /// In ja, this message translates to:
  /// **'最終案待ち'**
  String get navWaitConfirm;

  /// No description provided for @navWaitConfirmHelp.
  ///
  /// In ja, this message translates to:
  /// **'返信は来たが、まだ最終案（＝正式発注）を決めていない注文'**
  String get navWaitConfirmHelp;

  /// No description provided for @navWaitPay.
  ///
  /// In ja, this message translates to:
  /// **'支払待ち'**
  String get navWaitPay;

  /// No description provided for @navWaitPayHelp.
  ///
  /// In ja, this message translates to:
  /// **'正式発注したが、まだ支払っていない仕入先のある注文'**
  String get navWaitPayHelp;

  /// No description provided for @navGroupWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫作業'**
  String get navGroupWarehouse;

  /// No description provided for @navWaitDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品待ち'**
  String get navWaitDelivery;

  /// No description provided for @navWaitDeliveryHelp.
  ///
  /// In ja, this message translates to:
  /// **'正式発注したが、まだ納品のない仕入先のある注文'**
  String get navWaitDeliveryHelp;

  /// No description provided for @navPacking.
  ///
  /// In ja, this message translates to:
  /// **'在庫整理・パッキング'**
  String get navPacking;

  /// No description provided for @navPackingHelp.
  ///
  /// In ja, this message translates to:
  /// **'納品された商品をパレットにまとめ、出庫を作る'**
  String get navPackingHelp;

  /// No description provided for @navShipments.
  ///
  /// In ja, this message translates to:
  /// **'出庫・インボイス'**
  String get navShipments;

  /// No description provided for @navShipmentsHelp.
  ///
  /// In ja, this message translates to:
  /// **'出庫と国内配送のインボイス'**
  String get navShipmentsHelp;

  /// No description provided for @navGroupLibrary.
  ///
  /// In ja, this message translates to:
  /// **'資料'**
  String get navGroupLibrary;

  /// No description provided for @navDocuments.
  ///
  /// In ja, this message translates to:
  /// **'書類'**
  String get navDocuments;

  /// No description provided for @navDocumentsHelp.
  ///
  /// In ja, this message translates to:
  /// **'注文書・返信・請求書・パッキングリストなど全ての書類'**
  String get navDocumentsHelp;

  /// No description provided for @navCatalogsHelp.
  ///
  /// In ja, this message translates to:
  /// **'Webカタログと PDF カタログ'**
  String get navCatalogsHelp;

  /// No description provided for @navDashboardHelp.
  ///
  /// In ja, this message translates to:
  /// **'今日やること・35日アラート'**
  String get navDashboardHelp;

  /// No description provided for @navOrderDetail.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get navOrderDetail;

  /// No description provided for @navCaseDetail.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get navCaseDetail;

  /// No description provided for @navShipmentDetail.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get navShipmentDetail;

  /// No description provided for @navExpand.
  ///
  /// In ja, this message translates to:
  /// **'メニューを広げる'**
  String get navExpand;

  /// No description provided for @navCollapse.
  ///
  /// In ja, this message translates to:
  /// **'メニューを畳む'**
  String get navCollapse;

  /// No description provided for @navFilter.
  ///
  /// In ja, this message translates to:
  /// **'メニューを絞り込む'**
  String get navFilter;

  /// No description provided for @navMenu.
  ///
  /// In ja, this message translates to:
  /// **'メニュー'**
  String get navMenu;

  /// No description provided for @navSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'注文番号・品番・JAN・仕入先で検索'**
  String get navSearchHint;

  /// No description provided for @navAllAlerts.
  ///
  /// In ja, this message translates to:
  /// **'すべてのアラートを見る'**
  String get navAllAlerts;

  /// No description provided for @navAllWarehouses.
  ///
  /// In ja, this message translates to:
  /// **'すべての倉庫'**
  String get navAllWarehouses;

  /// No description provided for @docsSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名・注文番号・仕入先・出庫番号'**
  String get docsSearchHint;

  /// No description provided for @docsAllVersions.
  ///
  /// In ja, this message translates to:
  /// **'古い版も表示'**
  String get docsAllVersions;

  /// No description provided for @docsNone.
  ///
  /// In ja, this message translates to:
  /// **'書類はまだありません'**
  String get docsNone;

  /// No description provided for @docsVersions.
  ///
  /// In ja, this message translates to:
  /// **'全{n}版'**
  String docsVersions(int n);

  /// No description provided for @orderStepFile.
  ///
  /// In ja, this message translates to:
  /// **'発注ファイル'**
  String get orderStepFile;

  /// No description provided for @orderStepCheck.
  ///
  /// In ja, this message translates to:
  /// **'内容・JANの確認'**
  String get orderStepCheck;

  /// No description provided for @orderStepSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・倉庫'**
  String get orderStepSuppliers;

  /// No description provided for @orderStepSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get orderStepSave;

  /// No description provided for @stepNow.
  ///
  /// In ja, this message translates to:
  /// **'今: {step}'**
  String stepNow(String step);

  /// No description provided for @nextWorkTitle.
  ///
  /// In ja, this message translates to:
  /// **'次にやること'**
  String get nextWorkTitle;

  /// No description provided for @nextWorkNone.
  ///
  /// In ja, this message translates to:
  /// **'今やることはありません'**
  String get nextWorkNone;

  /// No description provided for @nextWorkDone.
  ///
  /// In ja, this message translates to:
  /// **'この仕入先の作業は済みました'**
  String get nextWorkDone;

  /// No description provided for @hintInquiry.
  ///
  /// In ja, this message translates to:
  /// **'発注書（Excel①）を出力して仕入先へ送り、返信（Excel②）が来たら記録します'**
  String get hintInquiry;

  /// No description provided for @hintAnswered.
  ///
  /// In ja, this message translates to:
  /// **'返信と比較表を確かめ、数量を直して最終案を記録します'**
  String get hintAnswered;

  /// No description provided for @hintReplied.
  ///
  /// In ja, this message translates to:
  /// **'最終案を出力して仕入先へ送り、了承されたら「最終案のまま正式発注に登録」で正式発注にします'**
  String get hintReplied;

  /// No description provided for @hintPay.
  ///
  /// In ja, this message translates to:
  /// **'請求書が届いたら請求・支払を記録し、納品と合っているか確かめます。支払いは後からでも記録できます'**
  String get hintPay;

  /// No description provided for @hintWaitDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品書（パッキングリスト）が来たら納品を記録します'**
  String get hintWaitDelivery;

  /// No description provided for @hintDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品済み。倉庫作業でパッキングして出庫します'**
  String get hintDelivered;

  /// No description provided for @docSendOrderSheet.
  ///
  /// In ja, this message translates to:
  /// **'発注書（Excel①）を出力'**
  String get docSendOrderSheet;

  /// No description provided for @docSendComparison.
  ///
  /// In ja, this message translates to:
  /// **'比較表を出力'**
  String get docSendComparison;

  /// No description provided for @docSendFinalOffer.
  ///
  /// In ja, this message translates to:
  /// **'最終案を出力'**
  String get docSendFinalOffer;

  /// No description provided for @docSendPurchaseOrder.
  ///
  /// In ja, this message translates to:
  /// **'正式発注書を出力'**
  String get docSendPurchaseOrder;

  /// No description provided for @finalOfferHeading.
  ///
  /// In ja, this message translates to:
  /// **'最終案（数量の調整）'**
  String get finalOfferHeading;

  /// No description provided for @purchaseOrderHeading.
  ///
  /// In ja, this message translates to:
  /// **'正式発注書'**
  String get purchaseOrderHeading;

  /// No description provided for @otherRecords.
  ///
  /// In ja, this message translates to:
  /// **'ほかの記録:'**
  String get otherRecords;

  /// No description provided for @packingHint.
  ///
  /// In ja, this message translates to:
  /// **'納品済みで未出庫 {n} 点'**
  String packingHint(int n);

  /// No description provided for @plannedShipments.
  ///
  /// In ja, this message translates to:
  /// **'作成中のパッキングリスト {n} 件'**
  String plannedShipments(int n);

  /// No description provided for @goPacking.
  ///
  /// In ja, this message translates to:
  /// **'パッキングへ'**
  String get goPacking;

  /// No description provided for @docReceived.
  ///
  /// In ja, this message translates to:
  /// **'受け取った書類'**
  String get docReceived;

  /// No description provided for @shipStepPack.
  ///
  /// In ja, this message translates to:
  /// **'パレットに積む'**
  String get shipStepPack;

  /// No description provided for @shipStepEnglish.
  ///
  /// In ja, this message translates to:
  /// **'英語名'**
  String get shipStepEnglish;

  /// No description provided for @shipSaveFirst.
  ///
  /// In ja, this message translates to:
  /// **'書類を出庫の履歴に残すには、先に「予定を保存」を押してください'**
  String get shipSaveFirst;

  /// No description provided for @codeSearchTitle.
  ///
  /// In ja, this message translates to:
  /// **'品番で探して追加'**
  String get codeSearchTitle;

  /// No description provided for @codeSearchHelp.
  ///
  /// In ja, this message translates to:
  /// **'商品ライブラリ・過去の注文・メーカーのカタログ・Webで調べた結果から探します。選ぶと JAN・メーカー・品名が入ります（黄色は補充した項目）。'**
  String get codeSearchHelp;

  /// No description provided for @codeSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'品番の一部（例: AW-165）'**
  String get codeSearchHint;

  /// No description provided for @codeSearchMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー（任意）'**
  String get codeSearchMaker;

  /// No description provided for @codeSearchNone.
  ///
  /// In ja, this message translates to:
  /// **'見つかりません。行を追加して「足りない項目を補充」を押すと Web でも探します。'**
  String get codeSearchNone;

  /// No description provided for @codeSearchAdd.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get codeSearchAdd;

  /// No description provided for @fillMissing.
  ///
  /// In ja, this message translates to:
  /// **'足りない項目を補充'**
  String get fillMissing;

  /// No description provided for @fillDone.
  ///
  /// In ja, this message translates to:
  /// **'補充しました: JAN {jan}件・メーカー {maker}件・品名 {name}件'**
  String fillDone(int jan, int maker, int name);

  /// No description provided for @fillNothing.
  ///
  /// In ja, this message translates to:
  /// **'補充できる項目はありませんでした'**
  String get fillNothing;

  /// No description provided for @saveCompleted.
  ///
  /// In ja, this message translates to:
  /// **'完成ファイルを保存'**
  String get saveCompleted;

  /// No description provided for @filledSuffix.
  ///
  /// In ja, this message translates to:
  /// **'補充済み'**
  String get filledSuffix;

  /// No description provided for @filledFrom.
  ///
  /// In ja, this message translates to:
  /// **'補充: {from}'**
  String filledFrom(String from);

  /// No description provided for @filledHeading.
  ///
  /// In ja, this message translates to:
  /// **'{field}（補充）'**
  String filledHeading(String field);

  /// No description provided for @filledFromHeading.
  ///
  /// In ja, this message translates to:
  /// **'補充元'**
  String get filledFromHeading;

  /// No description provided for @flowOrderTitle.
  ///
  /// In ja, this message translates to:
  /// **'案件の流れ（発注希望 → インボイス）'**
  String get flowOrderTitle;

  /// No description provided for @flowCaseTitle.
  ///
  /// In ja, this message translates to:
  /// **'この仕入先の流れ'**
  String get flowCaseTitle;

  /// No description provided for @flowNow.
  ///
  /// In ja, this message translates to:
  /// **'今ここ'**
  String get flowNow;

  /// No description provided for @flowSkipped.
  ///
  /// In ja, this message translates to:
  /// **'スキップ'**
  String get flowSkipped;

  /// No description provided for @stepDoneTitle.
  ///
  /// In ja, this message translates to:
  /// **'「{step}」が終わりました'**
  String stepDoneTitle(String step);

  /// No description provided for @stepSkippedTitle.
  ///
  /// In ja, this message translates to:
  /// **'「{step}」を飛ばしました'**
  String stepSkippedTitle(String step);

  /// No description provided for @nextIs.
  ///
  /// In ja, this message translates to:
  /// **'次は「{step}」です'**
  String nextIs(String step);

  /// No description provided for @goRecord.
  ///
  /// In ja, this message translates to:
  /// **'次へ：{step}を記録'**
  String goRecord(String step);

  /// No description provided for @later.
  ///
  /// In ja, this message translates to:
  /// **'あとで'**
  String get later;

  /// No description provided for @skipShort.
  ///
  /// In ja, this message translates to:
  /// **'飛ばす'**
  String get skipShort;

  /// No description provided for @skipNoFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルなしで進める（飛ばす）'**
  String get skipNoFile;

  /// No description provided for @skipTitle.
  ///
  /// In ja, this message translates to:
  /// **'「{step}」を飛ばしますか？'**
  String skipTitle(String step);

  /// No description provided for @skipDo.
  ///
  /// In ja, this message translates to:
  /// **'飛ばして次へ'**
  String get skipDo;

  /// No description provided for @skipWhen.
  ///
  /// In ja, this message translates to:
  /// **'いつのこととして記録するか'**
  String get skipWhen;

  /// No description provided for @skipNoteDefault.
  ///
  /// In ja, this message translates to:
  /// **'ファイルなし（電話・口頭など）'**
  String get skipNoteDefault;

  /// No description provided for @skipAnswer.
  ///
  /// In ja, this message translates to:
  /// **'返信のファイルなしで進めます。提供可能数は、返信で数が入っている行はその数、ほかは希望数のままとして記録します。'**
  String get skipAnswer;

  /// No description provided for @skipReply.
  ///
  /// In ja, this message translates to:
  /// **'数量の調整なしで進めます。最終案は返信の数量のままとして記録します。'**
  String get skipReply;

  /// No description provided for @skipConfirm.
  ///
  /// In ja, this message translates to:
  /// **'正式発注のファイルなしで進めます。最終案の数量で正式発注したとして記録します。'**
  String get skipConfirm;

  /// No description provided for @skipInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求書・振込控えなしで進めます。支払済みとして記録します（金額なし）。'**
  String get skipInvoice;

  /// No description provided for @skipDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品書なしで進めます。残りの数量がすべて届いたとして記録します。'**
  String get skipDelivery;

  /// No description provided for @knNav.
  ///
  /// In ja, this message translates to:
  /// **'商品ナレッジ'**
  String get knNav;

  /// No description provided for @knNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'品番ごとに覚えたJAN・品名・重量・サイズ'**
  String get knNavHelp;

  /// No description provided for @knHelp.
  ///
  /// In ja, this message translates to:
  /// **'注文ファイルの品番から調べたJAN・品名・重量・サイズを覚えておき、次からはカタログやWebを探さずに使います。足りないものは「ナレッジ → カタログ → Web（信頼できるサイト）」の順に調べて追加します。'**
  String get knHelp;

  /// No description provided for @knLookup.
  ///
  /// In ja, this message translates to:
  /// **'品番から調べる'**
  String get knLookup;

  /// No description provided for @knLookupGo.
  ///
  /// In ja, this message translates to:
  /// **'調べて覚える'**
  String get knLookupGo;

  /// No description provided for @knLookupHint.
  ///
  /// In ja, this message translates to:
  /// **'品番を1行に1つ入れてください（「メーカー<タブ>品番」「メーカー,品番」も可）。'**
  String get knLookupHint;

  /// No description provided for @knMakerAll.
  ///
  /// In ja, this message translates to:
  /// **'メーカー（全行に共通・任意）'**
  String get knMakerAll;

  /// No description provided for @knLooking.
  ///
  /// In ja, this message translates to:
  /// **'品番を調べています'**
  String get knLooking;

  /// No description provided for @knLookingHint.
  ///
  /// In ja, this message translates to:
  /// **'ナレッジ → カタログ → Web の順に調べ、見つかったものを覚えます。Web は数件ずつ調べます。'**
  String get knLookingHint;

  /// No description provided for @knLookupDone.
  ///
  /// In ja, this message translates to:
  /// **'{n}件を調べました（JAN {jan}件・重量 {weight}件）'**
  String knLookupDone(int n, int jan, int weight);

  /// No description provided for @knAdd.
  ///
  /// In ja, this message translates to:
  /// **'手で登録'**
  String get knAdd;

  /// No description provided for @knTeach.
  ///
  /// In ja, this message translates to:
  /// **'カタログ・サイトを覚えさせる'**
  String get knTeach;

  /// No description provided for @knTeachHelp.
  ///
  /// In ja, this message translates to:
  /// **'電子カタログのURL（ecatalog・meclib など）はシステムが順にページを読み取ります。PDFのURLはカタログ置き場に保存して読み取ります。その他のページは、そのメーカーをWebで調べるときに優先して見るサイトとして覚えます。'**
  String get knTeachHelp;

  /// No description provided for @knTeachGo.
  ///
  /// In ja, this message translates to:
  /// **'覚えさせる'**
  String get knTeachGo;

  /// No description provided for @knTaught.
  ///
  /// In ja, this message translates to:
  /// **'覚えさせました'**
  String get knTaught;

  /// No description provided for @knKindViewer.
  ///
  /// In ja, this message translates to:
  /// **'電子カタログ（システムが順にページを読み取ります）'**
  String get knKindViewer;

  /// No description provided for @knKindPdf.
  ///
  /// In ja, this message translates to:
  /// **'PDFカタログ（カタログ置き場に保存して読み取ります）'**
  String get knKindPdf;

  /// No description provided for @knKindSite.
  ///
  /// In ja, this message translates to:
  /// **'サイト（Webで調べるとき優先して見ます）'**
  String get knKindSite;

  /// No description provided for @knKindBad.
  ///
  /// In ja, this message translates to:
  /// **'https:// から始まるURLを入れてください'**
  String get knKindBad;

  /// No description provided for @knPdfShelf.
  ///
  /// In ja, this message translates to:
  /// **'PDFカタログの置き場'**
  String get knPdfShelf;

  /// No description provided for @knSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'品番・JAN・品名・メーカー'**
  String get knSearchHint;

  /// No description provided for @knNoJan.
  ///
  /// In ja, this message translates to:
  /// **'JANなし'**
  String get knNoJan;

  /// No description provided for @knNoWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量なし'**
  String get knNoWeight;

  /// No description provided for @knNoSize.
  ///
  /// In ja, this message translates to:
  /// **'サイズなし'**
  String get knNoSize;

  /// No description provided for @knWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量'**
  String get knWeight;

  /// No description provided for @knSize.
  ///
  /// In ja, this message translates to:
  /// **'サイズ'**
  String get knSize;

  /// No description provided for @knWeightG.
  ///
  /// In ja, this message translates to:
  /// **'重量(g)'**
  String get knWeightG;

  /// No description provided for @knSizeMm.
  ///
  /// In ja, this message translates to:
  /// **'サイズ(mm)'**
  String get knSizeMm;

  /// No description provided for @knWidth.
  ///
  /// In ja, this message translates to:
  /// **'幅(mm)'**
  String get knWidth;

  /// No description provided for @knDepth.
  ///
  /// In ja, this message translates to:
  /// **'奥行(mm)'**
  String get knDepth;

  /// No description provided for @knHeight.
  ///
  /// In ja, this message translates to:
  /// **'高さ(mm)'**
  String get knHeight;

  /// No description provided for @knSource.
  ///
  /// In ja, this message translates to:
  /// **'出典'**
  String get knSource;

  /// No description provided for @knSourceUrl.
  ///
  /// In ja, this message translates to:
  /// **'出典URL'**
  String get knSourceUrl;

  /// No description provided for @knUpdated.
  ///
  /// In ja, this message translates to:
  /// **'更新'**
  String get knUpdated;

  /// No description provided for @knVerified.
  ///
  /// In ja, this message translates to:
  /// **'確認済み（手入力）'**
  String get knVerified;

  /// No description provided for @knEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ覚えた商品はありません。注文ファイルを読み込むか「品番から調べる」で増えます。'**
  String get knEmpty;

  /// No description provided for @knSources.
  ///
  /// In ja, this message translates to:
  /// **'覚えさせたカタログ・サイト'**
  String get knSources;

  /// No description provided for @knSourcesEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだありません'**
  String get knSourcesEmpty;

  /// No description provided for @knArchive.
  ///
  /// In ja, this message translates to:
  /// **'このナレッジを使わない'**
  String get knArchive;

  /// No description provided for @knCodeRequired.
  ///
  /// In ja, this message translates to:
  /// **'品番を入れてください'**
  String get knCodeRequired;

  /// No description provided for @knYear.
  ///
  /// In ja, this message translates to:
  /// **'年度'**
  String get knYear;

  /// No description provided for @knSrcKnowledge.
  ///
  /// In ja, this message translates to:
  /// **'ナレッジ'**
  String get knSrcKnowledge;

  /// No description provided for @knSrcManual.
  ///
  /// In ja, this message translates to:
  /// **'手入力（確認済み）'**
  String get knSrcManual;

  /// No description provided for @knSrcOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文ファイル'**
  String get knSrcOrder;

  /// No description provided for @knRetry.
  ///
  /// In ja, this message translates to:
  /// **'もう一度'**
  String get knRetry;

  /// No description provided for @pkGoodsKg.
  ///
  /// In ja, this message translates to:
  /// **'商品重量 合計'**
  String get pkGoodsKg;

  /// No description provided for @pkPalletsKg.
  ///
  /// In ja, this message translates to:
  /// **'パレット重量 合計'**
  String get pkPalletsKg;

  /// No description provided for @pkUnweighed.
  ///
  /// In ja, this message translates to:
  /// **'重量不明の行'**
  String get pkUnweighed;

  /// No description provided for @pkUnweighedN.
  ///
  /// In ja, this message translates to:
  /// **'重量不明 {n}行'**
  String pkUnweighedN(int n);

  /// No description provided for @pkUnitG.
  ///
  /// In ja, this message translates to:
  /// **'単位重量(g)'**
  String get pkUnitG;

  /// No description provided for @pkLineKg.
  ///
  /// In ja, this message translates to:
  /// **'重量(kg)'**
  String get pkLineKg;

  /// No description provided for @pkGoods.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get pkGoods;

  /// No description provided for @pkGoodsCalc.
  ///
  /// In ja, this message translates to:
  /// **'商品 {kg} kg（計算）'**
  String pkGoodsCalc(String kg);

  /// No description provided for @pkNoWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量不明'**
  String get pkNoWeight;

  /// No description provided for @pkFindWeights.
  ///
  /// In ja, this message translates to:
  /// **'重量を調べる'**
  String get pkFindWeights;

  /// No description provided for @pkWeightsFound.
  ///
  /// In ja, this message translates to:
  /// **'重量が分かりました: {found} / {asked}行'**
  String pkWeightsFound(int found, int asked);

  /// No description provided for @pkNetKg.
  ///
  /// In ja, this message translates to:
  /// **'正味重量(kg)'**
  String get pkNetKg;

  /// No description provided for @pkGrossKg.
  ///
  /// In ja, this message translates to:
  /// **'総重量(kg)'**
  String get pkGrossKg;

  /// No description provided for @pkaNav.
  ///
  /// In ja, this message translates to:
  /// **'パッキングAI'**
  String get pkaNav;

  /// No description provided for @pkaHelp.
  ///
  /// In ja, this message translates to:
  /// **'発注や出庫の商品をパレットに分ける「パッキング担当（AI）」です。過去の事例、当社の決まり、人が直した所から覚えたことを見て提案します。採用するかは人が決めます。'**
  String get pkaHelp;

  /// No description provided for @pkaTabProposals.
  ///
  /// In ja, this message translates to:
  /// **'提案'**
  String get pkaTabProposals;

  /// No description provided for @pkaTabExamples.
  ///
  /// In ja, this message translates to:
  /// **'事例（発注＋パッキング）'**
  String get pkaTabExamples;

  /// No description provided for @pkaTabRules.
  ///
  /// In ja, this message translates to:
  /// **'覚えたこと・決まり'**
  String get pkaTabRules;

  /// No description provided for @pkaSheet.
  ///
  /// In ja, this message translates to:
  /// **'AI提案パッキングリスト'**
  String get pkaSheet;

  /// No description provided for @pkaProposalNo.
  ///
  /// In ja, this message translates to:
  /// **'提案番号'**
  String get pkaProposalNo;

  /// No description provided for @pkaTitle.
  ///
  /// In ja, this message translates to:
  /// **'件名'**
  String get pkaTitle;

  /// No description provided for @pkaRulesUsed.
  ///
  /// In ja, this message translates to:
  /// **'使ったルール'**
  String get pkaRulesUsed;

  /// No description provided for @pkaConstraints.
  ///
  /// In ja, this message translates to:
  /// **'今回の条件'**
  String get pkaConstraints;

  /// No description provided for @pkaConstraintsHint.
  ///
  /// In ja, this message translates to:
  /// **'例: パレットは1100×1100、高さ1.5mまで、1パレット500kgまで'**
  String get pkaConstraintsHint;

  /// No description provided for @pkaRationale.
  ///
  /// In ja, this message translates to:
  /// **'AIの考え方'**
  String get pkaRationale;

  /// No description provided for @pkaWarning.
  ///
  /// In ja, this message translates to:
  /// **'確認してほしいこと'**
  String get pkaWarning;

  /// No description provided for @pkaEditHint.
  ///
  /// In ja, this message translates to:
  /// **'直す場合はこのファイルを直して、画面の「直したファイルで採用」からアップロードしてください。'**
  String get pkaEditHint;

  /// No description provided for @pkaReason.
  ///
  /// In ja, this message translates to:
  /// **'理由'**
  String get pkaReason;

  /// No description provided for @pkaEstKg.
  ///
  /// In ja, this message translates to:
  /// **'約{kg}kg'**
  String pkaEstKg(String kg);

  /// No description provided for @pkaProposed.
  ///
  /// In ja, this message translates to:
  /// **'提案中'**
  String get pkaProposed;

  /// No description provided for @pkaAdopted.
  ///
  /// In ja, this message translates to:
  /// **'採用'**
  String get pkaAdopted;

  /// No description provided for @pkaAdoptedChanged.
  ///
  /// In ja, this message translates to:
  /// **'採用（修正あり）'**
  String get pkaAdoptedChanged;

  /// No description provided for @pkaRejected.
  ///
  /// In ja, this message translates to:
  /// **'不採用'**
  String get pkaRejected;

  /// No description provided for @pkaNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい提案'**
  String get pkaNew;

  /// No description provided for @pkaNoProposals.
  ///
  /// In ja, this message translates to:
  /// **'まだ提案はありません。'**
  String get pkaNoProposals;

  /// No description provided for @pkaCounts.
  ///
  /// In ja, this message translates to:
  /// **'{pallets}パレット・{lines}行'**
  String pkaCounts(int pallets, int lines);

  /// No description provided for @pkaRulesUpdated.
  ///
  /// In ja, this message translates to:
  /// **'ルールを v{n} に更新しました'**
  String pkaRulesUpdated(int n);

  /// No description provided for @pkaProposing.
  ///
  /// In ja, this message translates to:
  /// **'AIが過去の事例とルールを見て提案を作っています…'**
  String get pkaProposing;

  /// No description provided for @pkaFromOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文から'**
  String get pkaFromOrder;

  /// No description provided for @pkaFromFile.
  ///
  /// In ja, this message translates to:
  /// **'発注ファイルから'**
  String get pkaFromFile;

  /// No description provided for @pkaPickOrderFile.
  ///
  /// In ja, this message translates to:
  /// **'発注ファイルを選ぶ'**
  String get pkaPickOrderFile;

  /// No description provided for @pkaPickPackingFile.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストを選ぶ（必須）'**
  String get pkaPickPackingFile;

  /// No description provided for @pkaLinesRead.
  ///
  /// In ja, this message translates to:
  /// **'{n}行・合計{qty}個を読み取りました'**
  String pkaLinesRead(int n, String qty);

  /// No description provided for @pkaPropose.
  ///
  /// In ja, this message translates to:
  /// **'AIに提案させる'**
  String get pkaPropose;

  /// No description provided for @pkaReadingFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを読み取っています…'**
  String get pkaReadingFile;

  /// No description provided for @pkaNothingRead.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストの行を読み取れませんでした。'**
  String get pkaNothingRead;

  /// No description provided for @pkaAdoptAsk.
  ///
  /// In ja, this message translates to:
  /// **'この提案をそのまま採用しますか？事例として次の提案に使われます。'**
  String get pkaAdoptAsk;

  /// No description provided for @pkaRejectAsk.
  ///
  /// In ja, this message translates to:
  /// **'この提案を不採用にしますか？'**
  String get pkaRejectAsk;

  /// No description provided for @pkaYes.
  ///
  /// In ja, this message translates to:
  /// **'はい'**
  String get pkaYes;

  /// No description provided for @pkaReviewing.
  ///
  /// In ja, this message translates to:
  /// **'直したところをAIが吟味し、学べることを取り出しています…'**
  String get pkaReviewing;

  /// No description provided for @pkaSaving.
  ///
  /// In ja, this message translates to:
  /// **'保存しています…'**
  String get pkaSaving;

  /// No description provided for @pkaDecided.
  ///
  /// In ja, this message translates to:
  /// **'決定を記録しました'**
  String get pkaDecided;

  /// No description provided for @pkaExamplesUsed.
  ///
  /// In ja, this message translates to:
  /// **'参考にした事例 {n}件'**
  String pkaExamplesUsed(int n);

  /// No description provided for @pkaSaveXlsx.
  ///
  /// In ja, this message translates to:
  /// **'提案ファイル（Excel）を保存'**
  String get pkaSaveXlsx;

  /// No description provided for @pkaAdopt.
  ///
  /// In ja, this message translates to:
  /// **'そのまま採用'**
  String get pkaAdopt;

  /// No description provided for @pkaAdoptChanged.
  ///
  /// In ja, this message translates to:
  /// **'直したファイルで採用'**
  String get pkaAdoptChanged;

  /// No description provided for @pkaReject.
  ///
  /// In ja, this message translates to:
  /// **'不採用'**
  String get pkaReject;

  /// No description provided for @pkaDecideHint.
  ///
  /// In ja, this message translates to:
  /// **'Excelを保存して確認し、直した場合は「直したファイルで採用」からアップロードしてください。違いをAIが吟味して「覚えたこと」に加え、次の提案に生かします。'**
  String get pkaDecideHint;

  /// No description provided for @pkaDiffTitle.
  ///
  /// In ja, this message translates to:
  /// **'提案と採用したものの違い'**
  String get pkaDiffTitle;

  /// No description provided for @pkaDiffSummary.
  ///
  /// In ja, this message translates to:
  /// **'パレット数 提案{p}→採用{t}・同じ{same}品・違い{n}品'**
  String pkaDiffSummary(int p, int t, int same, int n);

  /// No description provided for @pkaKind.
  ///
  /// In ja, this message translates to:
  /// **'違い'**
  String get pkaKind;

  /// No description provided for @pkaKindMoved.
  ///
  /// In ja, this message translates to:
  /// **'別のパレットへ'**
  String get pkaKindMoved;

  /// No description provided for @pkaKindQty.
  ///
  /// In ja, this message translates to:
  /// **'数量が違う'**
  String get pkaKindQty;

  /// No description provided for @pkaKindAdded.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get pkaKindAdded;

  /// No description provided for @pkaKindRemoved.
  ///
  /// In ja, this message translates to:
  /// **'外した'**
  String get pkaKindRemoved;

  /// No description provided for @pkaProposedCol.
  ///
  /// In ja, this message translates to:
  /// **'提案'**
  String get pkaProposedCol;

  /// No description provided for @pkaTakenCol.
  ///
  /// In ja, this message translates to:
  /// **'採用'**
  String get pkaTakenCol;

  /// No description provided for @pkaAiReview.
  ///
  /// In ja, this message translates to:
  /// **'AIの見直し'**
  String get pkaAiReview;

  /// No description provided for @pkaLessons.
  ///
  /// In ja, this message translates to:
  /// **'学んだこと'**
  String get pkaLessons;

  /// No description provided for @pkaExamplesHelp.
  ///
  /// In ja, this message translates to:
  /// **'過去の発注ファイルとそのパッキングリストをセットで登録すると、AIが似た発注の提案で参考にします。採用された提案も自動で事例になります。'**
  String get pkaExamplesHelp;

  /// No description provided for @pkaAddExample.
  ///
  /// In ja, this message translates to:
  /// **'事例を追加'**
  String get pkaAddExample;

  /// No description provided for @pkaAddExampleHelp.
  ///
  /// In ja, this message translates to:
  /// **'発注ファイル（任意）とパッキングリスト（必須）を選んでください。AIが読み取って事例として覚えます。'**
  String get pkaAddExampleHelp;

  /// No description provided for @pkaReadAndKeep.
  ///
  /// In ja, this message translates to:
  /// **'読み取って登録'**
  String get pkaReadAndKeep;

  /// No description provided for @pkaExampleSaved.
  ///
  /// In ja, this message translates to:
  /// **'事例を登録しました（発注{o}行・パッキング{p}行・{n}パレット）'**
  String pkaExampleSaved(int o, int p, int n);

  /// No description provided for @pkaNoExamples.
  ///
  /// In ja, this message translates to:
  /// **'まだ事例はありません。'**
  String get pkaNoExamples;

  /// No description provided for @pkaFromProposal.
  ///
  /// In ja, this message translates to:
  /// **'採用した提案から'**
  String get pkaFromProposal;

  /// No description provided for @pkaUploaded.
  ///
  /// In ja, this message translates to:
  /// **'登録した事例'**
  String get pkaUploaded;

  /// No description provided for @pkaExampleCounts.
  ///
  /// In ja, this message translates to:
  /// **'発注{o}行・パッキング{p}行・{n}パレット'**
  String pkaExampleCounts(int o, int p, int n);

  /// No description provided for @pkaArchiveExample.
  ///
  /// In ja, this message translates to:
  /// **'事例から外す'**
  String get pkaArchiveExample;

  /// No description provided for @pkaRulesHelp.
  ///
  /// In ja, this message translates to:
  /// **'いつも守る決まりです。新しい版になるのは、人が書き直したときと、AIが考えた直しで作った案を人が採用したときだけです。人が直した所から学んだことは、上の「覚えたこと」に1つずつ入ります。'**
  String get pkaRulesHelp;

  /// No description provided for @pkaEditRules.
  ///
  /// In ja, this message translates to:
  /// **'編集'**
  String get pkaEditRules;

  /// No description provided for @pkaSaveMd.
  ///
  /// In ja, this message translates to:
  /// **'MDファイルを保存'**
  String get pkaSaveMd;

  /// No description provided for @pkaRulesHistory.
  ///
  /// In ja, this message translates to:
  /// **'これまでの版'**
  String get pkaRulesHistory;

  /// No description provided for @pkaRulesNote.
  ///
  /// In ja, this message translates to:
  /// **'変更のメモ'**
  String get pkaRulesNote;

  /// No description provided for @pkaEditedByHand.
  ///
  /// In ja, this message translates to:
  /// **'手で編集'**
  String get pkaEditedByHand;

  /// No description provided for @pkaNavLink.
  ///
  /// In ja, this message translates to:
  /// **'パッキングAI（発注からパッキングリストを提案）'**
  String get pkaNavLink;

  /// No description provided for @pkaNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'発注からパッキングリストをAIが提案。人が直した結果から学びます'**
  String get pkaNavHelp;

  /// No description provided for @ivaNav.
  ///
  /// In ja, this message translates to:
  /// **'インボイスAI'**
  String get ivaNav;

  /// No description provided for @ivaNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'出庫からインボイスをAIが提案。人が直した結果から学びます'**
  String get ivaNavHelp;

  /// No description provided for @ivaHelp.
  ///
  /// In ja, this message translates to:
  /// **'過去のパッキングリストとインボイスの事例、同じ品番で過去に書いた英語品名・HSコード・原産国・単価、人が直した結果から育つルール（MD）を見て、AIが出庫からインボイスを提案します。採用するかは人がファイルを見て決めます。'**
  String get ivaHelp;

  /// No description provided for @ivaTabExamples.
  ///
  /// In ja, this message translates to:
  /// **'事例（パッキング＋インボイス）'**
  String get ivaTabExamples;

  /// No description provided for @ivaSheet.
  ///
  /// In ja, this message translates to:
  /// **'AI提案インボイス'**
  String get ivaSheet;

  /// No description provided for @ivaProposing.
  ///
  /// In ja, this message translates to:
  /// **'AIが過去のインボイスとルールを見て提案を作っています…'**
  String get ivaProposing;

  /// No description provided for @ivaReviewing.
  ///
  /// In ja, this message translates to:
  /// **'直したところをAIが吟味し、ルールを更新しています…'**
  String get ivaReviewing;

  /// No description provided for @ivaFromShipment.
  ///
  /// In ja, this message translates to:
  /// **'出庫から'**
  String get ivaFromShipment;

  /// No description provided for @ivaFromPacking.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストのファイルから'**
  String get ivaFromPacking;

  /// No description provided for @ivaShipment.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get ivaShipment;

  /// No description provided for @ivaPickPackingFile.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストを選ぶ'**
  String get ivaPickPackingFile;

  /// No description provided for @ivaPickPackingOptional.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストを選ぶ（任意）'**
  String get ivaPickPackingOptional;

  /// No description provided for @ivaPickInvoiceFile.
  ///
  /// In ja, this message translates to:
  /// **'インボイスを選ぶ（必須）'**
  String get ivaPickInvoiceFile;

  /// No description provided for @ivaLinesRead.
  ///
  /// In ja, this message translates to:
  /// **'{n}行・合計{qty}個'**
  String ivaLinesRead(int n, String qty);

  /// No description provided for @ivaConstraintsHint.
  ///
  /// In ja, this message translates to:
  /// **'例: USD建て、FOB、仕向け先はテスト商事'**
  String get ivaConstraintsHint;

  /// No description provided for @ivaEditHint.
  ///
  /// In ja, this message translates to:
  /// **'直す場合はこのファイルを直して、画面の「直したファイルで採用」からアップロードしてください。'**
  String get ivaEditHint;

  /// No description provided for @ivaDecideHint.
  ///
  /// In ja, this message translates to:
  /// **'Excelを保存して確認し、直した場合は「直したファイルで採用」からアップロードしてください。違いをAIが吟味してルール（MD）に反映し、品番ごとの英語品名・HSコードも次から使います。'**
  String get ivaDecideHint;

  /// No description provided for @ivaNothingRead.
  ///
  /// In ja, this message translates to:
  /// **'インボイスの行を読み取れませんでした。'**
  String get ivaNothingRead;

  /// No description provided for @ivaExamplesHelp.
  ///
  /// In ja, this message translates to:
  /// **'過去のパッキングリストとそのインボイスをセットで登録すると、AIが似た出庫の提案や、同じ品番の英語品名・HSコード・原産国・単価の参考にします。採用された提案も自動で事例になります。'**
  String get ivaExamplesHelp;

  /// No description provided for @ivaAddExampleHelp.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリスト（任意）とインボイス（必須）を選んでください。AIが読み取って事例として覚えます。'**
  String get ivaAddExampleHelp;

  /// No description provided for @ivaExampleSaved.
  ///
  /// In ja, this message translates to:
  /// **'事例を登録しました（パッキング{p}行・インボイス{i}行）'**
  String ivaExampleSaved(int p, int i);

  /// No description provided for @ivaExampleCounts.
  ///
  /// In ja, this message translates to:
  /// **'パッキング{p}行・インボイス{i}行'**
  String ivaExampleCounts(int p, int i);

  /// No description provided for @ivaRulesHelp.
  ///
  /// In ja, this message translates to:
  /// **'AIがインボイスを提案するときに従うルールです。人が直した結果をAIが吟味するたびに新しい版が作られます。手で直すこともできます。'**
  String get ivaRulesHelp;

  /// No description provided for @ivaLineCount.
  ///
  /// In ja, this message translates to:
  /// **'{n}行'**
  String ivaLineCount(int n);

  /// No description provided for @ivaTotal.
  ///
  /// In ja, this message translates to:
  /// **'合計 {amount} {currency}'**
  String ivaTotal(String amount, String currency);

  /// No description provided for @ivaDiffSummary.
  ///
  /// In ja, this message translates to:
  /// **'行数 提案{p}→採用{t}・同じ{same}品・違い{n}件'**
  String ivaDiffSummary(int p, int t, int same, int n);

  /// No description provided for @ivaKindField.
  ///
  /// In ja, this message translates to:
  /// **'項目を変更'**
  String get ivaKindField;

  /// No description provided for @ivaKindHeader.
  ///
  /// In ja, this message translates to:
  /// **'条件を変更'**
  String get ivaKindHeader;

  /// No description provided for @ivaField.
  ///
  /// In ja, this message translates to:
  /// **'項目'**
  String get ivaField;

  /// No description provided for @ivaHeader.
  ///
  /// In ja, this message translates to:
  /// **'インボイスの条件'**
  String get ivaHeader;

  /// No description provided for @ivaHs.
  ///
  /// In ja, this message translates to:
  /// **'HSコード'**
  String get ivaHs;

  /// No description provided for @ivaOrigin.
  ///
  /// In ja, this message translates to:
  /// **'原産国'**
  String get ivaOrigin;

  /// No description provided for @ivaUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get ivaUnit;

  /// No description provided for @ivaHInvoiceNo.
  ///
  /// In ja, this message translates to:
  /// **'インボイス番号'**
  String get ivaHInvoiceNo;

  /// No description provided for @ivaHDate.
  ///
  /// In ja, this message translates to:
  /// **'日付'**
  String get ivaHDate;

  /// No description provided for @ivaHCurrency.
  ///
  /// In ja, this message translates to:
  /// **'通貨'**
  String get ivaHCurrency;

  /// No description provided for @ivaHIncoterms.
  ///
  /// In ja, this message translates to:
  /// **'貿易条件'**
  String get ivaHIncoterms;

  /// No description provided for @ivaHPayment.
  ///
  /// In ja, this message translates to:
  /// **'支払条件'**
  String get ivaHPayment;

  /// No description provided for @ivaHShipper.
  ///
  /// In ja, this message translates to:
  /// **'荷送人'**
  String get ivaHShipper;

  /// No description provided for @ivaHConsignee.
  ///
  /// In ja, this message translates to:
  /// **'荷受人'**
  String get ivaHConsignee;

  /// No description provided for @ivaHMarks.
  ///
  /// In ja, this message translates to:
  /// **'荷印'**
  String get ivaHMarks;

  /// No description provided for @ivaHRemarks.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get ivaHRemarks;

  /// No description provided for @ivaAiButton.
  ///
  /// In ja, this message translates to:
  /// **'AIでインボイス案'**
  String get ivaAiButton;

  /// No description provided for @knSrcInvoice.
  ///
  /// In ja, this message translates to:
  /// **'インボイス（採用）'**
  String get knSrcInvoice;

  /// No description provided for @ivaKnowledgeSaved.
  ///
  /// In ja, this message translates to:
  /// **'商品ナレッジに{n}品の英語品名・HSコード・原産国を反映しました'**
  String ivaKnowledgeSaved(int n);

  /// No description provided for @tlJustNow.
  ///
  /// In ja, this message translates to:
  /// **'たった今'**
  String get tlJustNow;

  /// No description provided for @tlMinutesAgo.
  ///
  /// In ja, this message translates to:
  /// **'{n}分前'**
  String tlMinutesAgo(int n);

  /// No description provided for @tlHoursAgo.
  ///
  /// In ja, this message translates to:
  /// **'{n}時間前'**
  String tlHoursAgo(int n);

  /// No description provided for @tlDaysAgo.
  ///
  /// In ja, this message translates to:
  /// **'{n}日前'**
  String tlDaysAgo(int n);

  /// No description provided for @tlMonthsAgo.
  ///
  /// In ja, this message translates to:
  /// **'{n}か月前'**
  String tlMonthsAgo(int n);

  /// No description provided for @tlYearsAgo.
  ///
  /// In ja, this message translates to:
  /// **'{n}年前'**
  String tlYearsAgo(int n);

  /// No description provided for @tlShowAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて表示（{n}件） →'**
  String tlShowAll(int n);

  /// No description provided for @tlShowLess.
  ///
  /// In ja, this message translates to:
  /// **'新しい5件だけ表示'**
  String get tlShowLess;

  /// No description provided for @ofcPanelTitle.
  ///
  /// In ja, this message translates to:
  /// **'書類の編集（ONLYOFFICE）'**
  String get ofcPanelTitle;

  /// No description provided for @ofcPanelBody.
  ///
  /// In ja, this message translates to:
  /// **'このシステムで作った書類（発注希望・比較表・パッキングリスト・インボイスなど）は、各書類の「ONLYOFFICEで編集」からブラウザでそのまま編集できます。保存すると、このシステムに新しい版として戻ります。編集サーバーのアドレスを直接開く必要はありません。'**
  String get ofcPanelBody;

  /// No description provided for @ofcStep1.
  ///
  /// In ja, this message translates to:
  /// **'書類を作る（注文・出庫の画面）'**
  String get ofcStep1;

  /// No description provided for @ofcStep2.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICEで編集'**
  String get ofcStep2;

  /// No description provided for @ofcStep3.
  ///
  /// In ja, this message translates to:
  /// **'タブを閉じると新しい版が戻る'**
  String get ofcStep3;

  /// No description provided for @ofcConnected.
  ///
  /// In ja, this message translates to:
  /// **'つながっています（{server}）'**
  String ofcConnected(String server);

  /// No description provided for @ofcUnreachable.
  ///
  /// In ja, this message translates to:
  /// **'編集サーバー（{server}）につながりません'**
  String ofcUnreachable(String server);

  /// No description provided for @ofcNotConfigured.
  ///
  /// In ja, this message translates to:
  /// **'編集サーバーがまだ設定されていません'**
  String get ofcNotConfigured;

  /// No description provided for @ofcChecking.
  ///
  /// In ja, this message translates to:
  /// **'確認しています…'**
  String get ofcChecking;

  /// No description provided for @ofcUnknown.
  ///
  /// In ja, this message translates to:
  /// **'つながりを確認できません'**
  String get ofcUnknown;

  /// No description provided for @ofcEdit.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICEで編集'**
  String get ofcEdit;

  /// No description provided for @ofcView.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICEで見る'**
  String get ofcView;

  /// No description provided for @ofcKeptEdit.
  ///
  /// In ja, this message translates to:
  /// **'{kind} v{n} を書類に保存しました。このまま編集できます'**
  String ofcKeptEdit(String kind, int n);

  /// No description provided for @ofcHint.
  ///
  /// In ja, this message translates to:
  /// **'Excel・Word の書類は「ONLYOFFICEで編集」でこのまま編集できます（保存すると新しい版になります）'**
  String get ofcHint;

  /// No description provided for @ofcBarNote.
  ///
  /// In ja, this message translates to:
  /// **'編集は自動で保存されます。このタブを閉じると、Chongko の書類に新しい版として戻ります。'**
  String get ofcBarNote;

  /// No description provided for @ofcBarView.
  ///
  /// In ja, this message translates to:
  /// **'見るだけで開いています（編集はできません）。'**
  String get ofcBarView;

  /// No description provided for @ofcBarBack.
  ///
  /// In ja, this message translates to:
  /// **'Chongko に戻る（タブを閉じる）'**
  String get ofcBarBack;

  /// No description provided for @docsNoneHelp.
  ///
  /// In ja, this message translates to:
  /// **'注文の画面（発注希望・比較表）や出庫の画面（パッキングリスト・インボイス）で作った書類がここに並び、ONLYOFFICEで編集できます。'**
  String get docsNoneHelp;

  /// No description provided for @flowGuideTitle.
  ///
  /// In ja, this message translates to:
  /// **'発注からインボイスまでの流れ'**
  String get flowGuideTitle;

  /// No description provided for @flowGuideSub.
  ///
  /// In ja, this message translates to:
  /// **'どの作業をどの画面でするか（押すとその画面へ）'**
  String get flowGuideSub;

  /// No description provided for @flowG1.
  ///
  /// In ja, this message translates to:
  /// **'発注ファイルを読み込む（AIが品番・数量・JAN・仕入先・発注日を読み取ります）か、品番で探して発注ファイルを作ります。保存すると仕入先ごとの案件ができます。'**
  String get flowG1;

  /// No description provided for @flowG2.
  ///
  /// In ja, this message translates to:
  /// **'注文の画面の「次にやること」から仕入先に送る発注書を作って送り、届いた返信のファイルを読み込みます。'**
  String get flowG2;

  /// No description provided for @flowG3.
  ///
  /// In ja, this message translates to:
  /// **'返信の数量を確かめ（足りない分は他の仕入先へ）、正式発注を記録します。'**
  String get flowG3;

  /// No description provided for @flowG4.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書を読み込み、支払（振込）を記録します。'**
  String get flowG4;

  /// No description provided for @flowG5.
  ///
  /// In ja, this message translates to:
  /// **'届いた数を記録します（検品）。'**
  String get flowG5;

  /// No description provided for @flowG6.
  ///
  /// In ja, this message translates to:
  /// **'届いた商品をパレットにまとめます。パッキングAIが過去のやり方からパッキングリストを提案します。'**
  String get flowG6;

  /// No description provided for @flowG7.
  ///
  /// In ja, this message translates to:
  /// **'出庫を作り、パッキングリスト（Excel・PDF）を出し、出荷を記録します。'**
  String get flowG7;

  /// No description provided for @flowG8.
  ///
  /// In ja, this message translates to:
  /// **'インボイスAIが出庫からインボイスを提案します。書類はONLYOFFICEでそのまま編集できます。'**
  String get flowG8;

  /// No description provided for @onStartTitle.
  ///
  /// In ja, this message translates to:
  /// **'発注の始め方'**
  String get onStartTitle;

  /// No description provided for @onStartFileTitle.
  ///
  /// In ja, this message translates to:
  /// **'発注ファイルがある'**
  String get onStartFileTitle;

  /// No description provided for @onStartFileBody.
  ///
  /// In ja, this message translates to:
  /// **'Excel・CSV・PDF を読み込むと、AIが品番・数量・JAN・発注日を読み取り、ファイル名やファイルの中の名前から仕入先も選びます。'**
  String get onStartFileBody;

  /// No description provided for @onStartFileBtn.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選んで読み込む'**
  String get onStartFileBtn;

  /// No description provided for @onStartMakeTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルがない・これから作る'**
  String get onStartMakeTitle;

  /// No description provided for @onStartMakeBody.
  ///
  /// In ja, this message translates to:
  /// **'品番で探して商品を追加し、足りない項目（JAN・メーカー・品名）を補充して、仕入先に送る発注ファイルを作ります。'**
  String get onStartMakeBody;

  /// No description provided for @onStartMakeBtn.
  ///
  /// In ja, this message translates to:
  /// **'品番で探す'**
  String get onStartMakeBtn;

  /// No description provided for @onStartRowBtn.
  ///
  /// In ja, this message translates to:
  /// **'行を手で追加'**
  String get onStartRowBtn;

  /// No description provided for @onNextRows.
  ///
  /// In ja, this message translates to:
  /// **'次は：商品を追加してください（ファイルを読み込むか、品番で探す）'**
  String get onNextRows;

  /// No description provided for @onNextUnknown.
  ///
  /// In ja, this message translates to:
  /// **'次は：仕入先「{name}」を登録するか、登録済みの仕入先に結びつけてください'**
  String onNextUnknown(String name);

  /// No description provided for @onNextSupplier.
  ///
  /// In ja, this message translates to:
  /// **'次は：仕入先を選んでください（「仕入先を追加」）'**
  String get onNextSupplier;

  /// No description provided for @onNextWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'次は：納品先の倉庫を選んでください'**
  String get onNextWarehouse;

  /// No description provided for @onNextMissing.
  ///
  /// In ja, this message translates to:
  /// **'次は：JANが空の行が{n}行あります。「足りない項目を補充」で探せます（空のままでも保存できます）'**
  String onNextMissing(int n);

  /// No description provided for @onNextReady.
  ///
  /// In ja, this message translates to:
  /// **'準備ができました。「発注を保存」すると仕入先ごとの案件ができ、次は注文の画面で仕入先に送る発注書を作って送ります。'**
  String get onNextReady;

  /// No description provided for @supHelp.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名やファイルの中の仕入先名からAIが選びます。違うときはタップで変更、×で外せます。'**
  String get supHelp;

  /// No description provided for @supFromFileName.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名の「{name}」から選びました'**
  String supFromFileName(String name);

  /// No description provided for @supFromContent.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの中の「{name}」から選びました'**
  String supFromContent(String name);

  /// No description provided for @supManual.
  ///
  /// In ja, this message translates to:
  /// **'手で選びました'**
  String get supManual;

  /// No description provided for @supNewOne.
  ///
  /// In ja, this message translates to:
  /// **'ここで登録しました'**
  String get supNewOne;

  /// No description provided for @supChange.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を変える'**
  String get supChange;

  /// No description provided for @supNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい仕入先を登録…'**
  String get supNew;

  /// No description provided for @supUnknownName.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名に「{name}」とありますが、仕入先にまだ登録されていません。'**
  String supUnknownName(String name);

  /// No description provided for @supUnknownContent.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの中に仕入先「{name}」とありますが、まだ登録されていません。'**
  String supUnknownContent(String name);

  /// No description provided for @supRegister.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を登録して使う'**
  String supRegister(String name);

  /// No description provided for @supLink.
  ///
  /// In ja, this message translates to:
  /// **'登録済みの仕入先に結びつける'**
  String get supLink;

  /// No description provided for @supLinked.
  ///
  /// In ja, this message translates to:
  /// **'「{found}」を {supplier} の呼び方として覚えました'**
  String supLinked(String found, String supplier);

  /// No description provided for @supRegistered.
  ///
  /// In ja, this message translates to:
  /// **'仕入先「{name}」を登録しました'**
  String supRegistered(String name);

  /// No description provided for @supRegisterTitle.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を登録'**
  String get supRegisterTitle;

  /// No description provided for @supRegisterName.
  ///
  /// In ja, this message translates to:
  /// **'仕入先名（正式名）'**
  String get supRegisterName;

  /// No description provided for @supRegisterNameHelp.
  ///
  /// In ja, this message translates to:
  /// **'例: 新東光通商株式会社'**
  String get supRegisterNameHelp;

  /// No description provided for @supRegisterAlias.
  ///
  /// In ja, this message translates to:
  /// **'ファイルでの呼び方（略称）'**
  String get supRegisterAlias;

  /// No description provided for @supRegisterAliasHelp.
  ///
  /// In ja, this message translates to:
  /// **'例: 新東光（次からこの名前のファイルで自動で選ばれます）'**
  String get supRegisterAliasHelp;

  /// No description provided for @hxNav.
  ///
  /// In ja, this message translates to:
  /// **'AIの改善（harness²）'**
  String get hxNav;

  /// No description provided for @hxHelp.
  ///
  /// In ja, this message translates to:
  /// **'AIが仕事をするときに守る「決まり」（改善ハーネス）と、その改善の記録です。AIの結果を機械でチェックし、問題があれば「手順（INV）」と「実務の知識（DOM）」の2つの方向で決まりの直しを考え、同じ仕事で試して問題の少ない方を使います。人がその結果を採用すると、直した決まりが次の版になります（google-research/harness2 の方法）。'**
  String get hxHelp;

  /// No description provided for @hxTabRead.
  ///
  /// In ja, this message translates to:
  /// **'発注ファイルの読み取り'**
  String get hxTabRead;

  /// No description provided for @hxTabPacking.
  ///
  /// In ja, this message translates to:
  /// **'パッキング'**
  String get hxTabPacking;

  /// No description provided for @hxTabRuns.
  ///
  /// In ja, this message translates to:
  /// **'改善の記録'**
  String get hxTabRuns;

  /// No description provided for @hxReadRulesHelp.
  ///
  /// In ja, this message translates to:
  /// **'発注ファイル（希望リスト・回答・注文書など）を読むときにAIが守る決まりです。読み取りのチェック（明細が読めたか・数量の空き・JANのチェック桁・重なり・表にあるJANの読み漏れ）で問題が出たとき、AIが決まりの直しを考えて読み直します。その発注を保存すると直しが次の版になります。手で書き直すこともできます。'**
  String get hxReadRulesHelp;

  /// No description provided for @hxPackingRulesHelp.
  ///
  /// In ja, this message translates to:
  /// **'パッキング提案でAIが守る決まり（パッキングAIの決まりと同じものです）。提案のチェック（発注の数とパレットの数・条件の重さ）で問題が出たとき、AIが決まりの直しを考えて提案し直します。その提案を採用すると直しが次の版になります。'**
  String get hxPackingRulesHelp;

  /// No description provided for @hxClean.
  ///
  /// In ja, this message translates to:
  /// **'AIのチェック: 問題なし（決まり v{v}）'**
  String hxClean(String v);

  /// No description provided for @hxProblems.
  ///
  /// In ja, this message translates to:
  /// **'AIのチェック: 確かめてほしい点 {n} 件（決まり v{v}）'**
  String hxProblems(int n, String v);

  /// No description provided for @hxImproved.
  ///
  /// In ja, this message translates to:
  /// **'harness²: チェックで問題が見つかったので、決まりを直してやり直しました（{dim}を採用・問題点 {base} → {score}）。この結果を保存・採用すると、直した決まりが次の版になります。'**
  String hxImproved(String dim, int base, int score);

  /// No description provided for @hxKept.
  ///
  /// In ja, this message translates to:
  /// **'harness²: 決まりの直しを {n} 案試しましたが、今の決まりのままが一番でした。下の点を確かめてください。'**
  String hxKept(int n);

  /// No description provided for @hxNoEdit.
  ///
  /// In ja, this message translates to:
  /// **'harness²: 問題がありましたが、決まりを直す案は出ませんでした（直す必要なしと判断）。下の点を確かめてください。'**
  String get hxNoEdit;

  /// No description provided for @hxDimInv.
  ///
  /// In ja, this message translates to:
  /// **'手順（INV）'**
  String get hxDimInv;

  /// No description provided for @hxDimDom.
  ///
  /// In ja, this message translates to:
  /// **'実務の知識（DOM）'**
  String get hxDimDom;

  /// No description provided for @hxDimBase.
  ///
  /// In ja, this message translates to:
  /// **'今の決まり'**
  String get hxDimBase;

  /// No description provided for @hxAdopted.
  ///
  /// In ja, this message translates to:
  /// **'AIの決まりを v{v} に更新しました（harness²）'**
  String hxAdopted(int v);

  /// No description provided for @hxRunsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ記録はありません。AIの結果がチェックを通らなかったときに、試した直しと選んだものがここに残ります。'**
  String get hxRunsEmpty;

  /// No description provided for @hxRunAdopted.
  ///
  /// In ja, this message translates to:
  /// **'採用 → 決まり v{v}'**
  String hxRunAdopted(int v);

  /// No description provided for @hxRunAdoptedSame.
  ///
  /// In ja, this message translates to:
  /// **'採用（決まりは変わらず）'**
  String get hxRunAdoptedSame;

  /// No description provided for @hxRunPending.
  ///
  /// In ja, this message translates to:
  /// **'まだ採用されていません'**
  String get hxRunPending;

  /// No description provided for @hxRunScore.
  ///
  /// In ja, this message translates to:
  /// **'問題点 {base} → {best}'**
  String hxRunScore(int base, int best);

  /// No description provided for @hxKindRead.
  ///
  /// In ja, this message translates to:
  /// **'読み取り'**
  String get hxKindRead;

  /// No description provided for @hxKindPacking.
  ///
  /// In ja, this message translates to:
  /// **'パッキング'**
  String get hxKindPacking;

  /// No description provided for @hxCorrections.
  ///
  /// In ja, this message translates to:
  /// **'人が直した行 {n}'**
  String hxCorrections(int n);

  /// No description provided for @hxNotTried.
  ///
  /// In ja, this message translates to:
  /// **'試せず'**
  String get hxNotTried;

  /// No description provided for @hxKeepBase.
  ///
  /// In ja, this message translates to:
  /// **'直す必要なし'**
  String get hxKeepBase;

  /// No description provided for @hxAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get hxAll;

  /// No description provided for @hxNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'AIが守る決まり（読み取り・パッキング）と、チェックで問題が出たときに試した直しの記録'**
  String get hxNavHelp;

  /// No description provided for @stNav.
  ///
  /// In ja, this message translates to:
  /// **'在庫と納品の差'**
  String get stNav;

  /// No description provided for @stNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'全案件（または1つの注文）の在庫数と、発注と納品の差（未納・一部・過剰・発注外）'**
  String get stNavHelp;

  /// No description provided for @stHelp.
  ///
  /// In ja, this message translates to:
  /// **'届いた数から出庫した数を引いたものが在庫です。同じ商品は案件をまたいで合計し、行を開くと案件ごとの内訳が見られます。「発注と納品の差」では、届いていない・一部だけ・多く届いた・発注していない商品を一目で確かめられます。'**
  String get stHelp;

  /// No description provided for @stTabStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫（商品ごと）'**
  String get stTabStock;

  /// No description provided for @stTabDiff.
  ///
  /// In ja, this message translates to:
  /// **'発注と納品の差'**
  String get stTabDiff;

  /// No description provided for @stAllOrders.
  ///
  /// In ja, this message translates to:
  /// **'全案件'**
  String get stAllOrders;

  /// No description provided for @stForOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文 {no}'**
  String stForOrder(String no);

  /// No description provided for @stSearch.
  ///
  /// In ja, this message translates to:
  /// **'品番・JAN・品名で絞り込み'**
  String get stSearch;

  /// No description provided for @stOnlyInStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫があるものだけ'**
  String get stOnlyInStock;

  /// No description provided for @stColProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get stColProduct;

  /// No description provided for @stColOrdered.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get stColOrdered;

  /// No description provided for @stColDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品'**
  String get stColDelivered;

  /// No description provided for @stColAwaiting.
  ///
  /// In ja, this message translates to:
  /// **'未納'**
  String get stColAwaiting;

  /// No description provided for @stColShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫'**
  String get stColShipped;

  /// No description provided for @stColStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get stColStock;

  /// No description provided for @stColPlanned.
  ///
  /// In ja, this message translates to:
  /// **'出庫予定'**
  String get stColPlanned;

  /// No description provided for @stColFree.
  ///
  /// In ja, this message translates to:
  /// **'引当前'**
  String get stColFree;

  /// No description provided for @stTotals.
  ///
  /// In ja, this message translates to:
  /// **'合計: 在庫 {stock}・未納 {awaiting}・商品 {n} 種'**
  String stTotals(int stock, int awaiting, int n);

  /// No description provided for @stEmpty.
  ///
  /// In ja, this message translates to:
  /// **'該当する商品はありません'**
  String get stEmpty;

  /// No description provided for @stDiffSummary.
  ///
  /// In ja, this message translates to:
  /// **'未納 {waiting}・一部 {partial}・過剰 {over}・発注外 {extra}・完納 {complete}'**
  String stDiffSummary(
      int waiting, int partial, int over, int extra, int complete);

  /// No description provided for @stDiffAllDone.
  ///
  /// In ja, this message translates to:
  /// **'発注した商品はすべて届いています'**
  String get stDiffAllDone;

  /// No description provided for @stShowComplete.
  ///
  /// In ja, this message translates to:
  /// **'完納も表示'**
  String get stShowComplete;

  /// No description provided for @dsWaiting.
  ///
  /// In ja, this message translates to:
  /// **'未納'**
  String get dsWaiting;

  /// No description provided for @dsPartial.
  ///
  /// In ja, this message translates to:
  /// **'一部納品'**
  String get dsPartial;

  /// No description provided for @dsComplete.
  ///
  /// In ja, this message translates to:
  /// **'完納'**
  String get dsComplete;

  /// No description provided for @dsOver.
  ///
  /// In ja, this message translates to:
  /// **'過剰'**
  String get dsOver;

  /// No description provided for @dsExtra.
  ///
  /// In ja, this message translates to:
  /// **'発注外'**
  String get dsExtra;

  /// No description provided for @stDiffDetail.
  ///
  /// In ja, this message translates to:
  /// **'発注 {ordered} / 納品 {delivered}（残 {rest}）'**
  String stDiffDetail(int ordered, int delivered, int rest);

  /// No description provided for @stDiffSection.
  ///
  /// In ja, this message translates to:
  /// **'発注と納品の差'**
  String get stDiffSection;

  /// No description provided for @stOpenStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫と納品の差を見る'**
  String get stOpenStock;

  /// No description provided for @stDays.
  ///
  /// In ja, this message translates to:
  /// **'発注から {n} 日'**
  String stDays(int n);

  /// No description provided for @alKindNotDelivered.
  ///
  /// In ja, this message translates to:
  /// **'未納'**
  String get alKindNotDelivered;

  /// No description provided for @alKindShort.
  ///
  /// In ja, this message translates to:
  /// **'一部だけ納品'**
  String get alKindShort;

  /// No description provided for @alKindUnshipped.
  ///
  /// In ja, this message translates to:
  /// **'未出庫'**
  String get alKindUnshipped;

  /// No description provided for @alGuideNotDelivered.
  ///
  /// In ja, this message translates to:
  /// **'発注から35日を過ぎても1つも届いていません。まず仕入先に納期を確認（催促）してください。入らないと分かったら「残を取り消す」か、別の仕入先へ「再発注」してください。'**
  String get alGuideNotDelivered;

  /// No description provided for @alGuideShort.
  ///
  /// In ja, this message translates to:
  /// **'一部しか届いていません。仕入先の入れ忘れ・分納の可能性があります。残りが後から来るか仕入先に確認し、来ない場合は「残を取り消す」か「再発注」してください。'**
  String get alGuideShort;

  /// No description provided for @alGuideUnshipped.
  ///
  /// In ja, this message translates to:
  /// **'届いているのに、発注から35日を過ぎても出庫されていません。パッキングリストに入れて出庫するか、出さない理由をメモに残してください。'**
  String get alGuideUnshipped;

  /// No description provided for @alRemaining.
  ///
  /// In ja, this message translates to:
  /// **'残 {n}'**
  String alRemaining(int n);

  /// No description provided for @alOwner.
  ///
  /// In ja, this message translates to:
  /// **'担当 {name}'**
  String alOwner(String name);

  /// No description provided for @alLast.
  ///
  /// In ja, this message translates to:
  /// **'{action}（{by}・{at}）'**
  String alLast(String action, String by, String at);

  /// No description provided for @alUntil.
  ///
  /// In ja, this message translates to:
  /// **'{day} まで'**
  String alUntil(String day);

  /// No description provided for @alWhat.
  ///
  /// In ja, this message translates to:
  /// **'対応する'**
  String get alWhat;

  /// No description provided for @alActRemind.
  ///
  /// In ja, this message translates to:
  /// **'仕入先に催促した（1週間後にもう一度知らせる）'**
  String get alActRemind;

  /// No description provided for @alActWait.
  ///
  /// In ja, this message translates to:
  /// **'日付まで待つ'**
  String get alActWait;

  /// No description provided for @alActCancelRest.
  ///
  /// In ja, this message translates to:
  /// **'残を取り消す（もう来ない）'**
  String get alActCancelRest;

  /// No description provided for @alActReorder.
  ///
  /// In ja, this message translates to:
  /// **'再発注する'**
  String get alActReorder;

  /// No description provided for @alActAccept.
  ///
  /// In ja, this message translates to:
  /// **'このままでよい（対応済み）'**
  String get alActAccept;

  /// No description provided for @alActNote.
  ///
  /// In ja, this message translates to:
  /// **'メモを残す'**
  String get alActNote;

  /// No description provided for @alActNoteHint.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の回答・理由など'**
  String get alActNoteHint;

  /// No description provided for @alActDone.
  ///
  /// In ja, this message translates to:
  /// **'対応を記録しました'**
  String get alActDone;

  /// No description provided for @alActOk.
  ///
  /// In ja, this message translates to:
  /// **'記録する'**
  String get alActOk;

  /// No description provided for @alActName_remind.
  ///
  /// In ja, this message translates to:
  /// **'催促'**
  String get alActName_remind;

  /// No description provided for @alActName_wait.
  ///
  /// In ja, this message translates to:
  /// **'待機'**
  String get alActName_wait;

  /// No description provided for @alActName_cancel_rest.
  ///
  /// In ja, this message translates to:
  /// **'残取消'**
  String get alActName_cancel_rest;

  /// No description provided for @alActName_reorder.
  ///
  /// In ja, this message translates to:
  /// **'再発注'**
  String get alActName_reorder;

  /// No description provided for @alActName_accept.
  ///
  /// In ja, this message translates to:
  /// **'対応済み'**
  String get alActName_accept;

  /// No description provided for @alActName_note.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get alActName_note;

  /// No description provided for @alHistory.
  ///
  /// In ja, this message translates to:
  /// **'対応の記録'**
  String get alHistory;

  /// No description provided for @ntOverdue.
  ///
  /// In ja, this message translates to:
  /// **'【責任者へ】発注から35日を過ぎて終わっていない商品が {n} 件あります（{cases} 案件・最も古いもので {days} 日）。ダッシュボードで対応を決めてください。'**
  String ntOverdue(int n, int cases, int days);

  /// No description provided for @ntSeen.
  ///
  /// In ja, this message translates to:
  /// **'確認しました'**
  String get ntSeen;

  /// No description provided for @prepTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品の下調べ（ナレッジ）'**
  String get prepTitle;

  /// No description provided for @prepStatus.
  ///
  /// In ja, this message translates to:
  /// **'JAN {jan}/{n}・重さ {weight}/{n}'**
  String prepStatus(int jan, int weight, int n);

  /// No description provided for @prepHelp.
  ///
  /// In ja, this message translates to:
  /// **'発注した商品のJAN・品名・重さ・サイズを、ナレッジ→カタログ→Webの順に裏で調べて覚えておきます。納品書を読むときはこの案件の商品から照合するので、速く正確になります。'**
  String get prepHelp;

  /// No description provided for @prepRun.
  ///
  /// In ja, this message translates to:
  /// **'残りを調べる'**
  String get prepRun;

  /// No description provided for @prepRunning.
  ///
  /// In ja, this message translates to:
  /// **'裏で調べています… {done}/{n}'**
  String prepRunning(int done, int n);

  /// No description provided for @prepStarted.
  ///
  /// In ja, this message translates to:
  /// **'発注を保存しました。商品の下調べを裏で始めました'**
  String get prepStarted;

  /// No description provided for @pcReadMatchedAi.
  ///
  /// In ja, this message translates to:
  /// **'発注した商品と照合: {n} 行'**
  String pcReadMatchedAi(int n);

  /// No description provided for @rdSent.
  ///
  /// In ja, this message translates to:
  /// **'{name}（{kb} KB）を送りました'**
  String rdSent(String name, int kb);

  /// No description provided for @rdExpect.
  ///
  /// In ja, this message translates to:
  /// **'照合の候補として、この案件の商品 {n} 件を一緒に送りました'**
  String rdExpect(int n);

  /// No description provided for @rdWaiting.
  ///
  /// In ja, this message translates to:
  /// **'サーバーの応答を待っています'**
  String get rdWaiting;

  /// No description provided for @rdLogTitle.
  ///
  /// In ja, this message translates to:
  /// **'AIの作業ログ'**
  String get rdLogTitle;

  /// No description provided for @pcColCodeFound.
  ///
  /// In ja, this message translates to:
  /// **'品番（JANから）'**
  String get pcColCodeFound;

  /// No description provided for @pcExcelRow.
  ///
  /// In ja, this message translates to:
  /// **'Excel {n} 行目'**
  String pcExcelRow(int n);

  /// No description provided for @pcLineNoShort.
  ///
  /// In ja, this message translates to:
  /// **'{n} 行目'**
  String pcLineNoShort(int n);

  /// No description provided for @pcUnconfirmedTitle.
  ///
  /// In ja, this message translates to:
  /// **'確認が必要な行：計 {n} 行'**
  String pcUnconfirmedTitle(int n);

  /// No description provided for @pcUnconfirmedHelp.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの品番からJANを調べ（ナレッジ → カタログ → Web）、ファイルのJANと見比べました。品番から見つからない行は、ファイルのJANから品番を調べ、ファイルの品番と見比べました。食い違う行・どちらからも見つからない行です（表では赤）。押すとその行へ移ります。'**
  String get pcUnconfirmedHelp;

  /// No description provided for @pcUnreadTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取れなかった Excel の行：計 {n} 行'**
  String pcUnreadTitle(int n);

  /// No description provided for @pcUnreadRows.
  ///
  /// In ja, this message translates to:
  /// **'{rows} 行目（品番かJANがあるのに明細になっていません）'**
  String pcUnreadRows(String rows);

  /// No description provided for @pcVerifyByJan.
  ///
  /// In ja, this message translates to:
  /// **'JANから品番を確認中'**
  String get pcVerifyByJan;

  /// No description provided for @pcVerifyHint.
  ///
  /// In ja, this message translates to:
  /// **'まず品番からJANを調べてファイルのJANと照らし合わせます（ナレッジ・カタログ・ショップ（Yahoo!ショッピング）を見たあと、残りをAIがネットで）。合わなかった行だけ、JANから品番を調べます。それでも見つからない行は、より強いAIで1行につき最大2回（品番・JAN）、全体で3分まで調べ、見つからなければ諦めます。'**
  String get pcVerifyHint;

  /// No description provided for @pcReadByTable.
  ///
  /// In ja, this message translates to:
  /// **'見出しから表を直接読み取りました（AIを使わず）'**
  String get pcReadByTable;

  /// No description provided for @pcVerifyStrong.
  ///
  /// In ja, this message translates to:
  /// **'見つからなかった {n} 行を、より強いAIで調べ直しています'**
  String pcVerifyStrong(int n);

  /// No description provided for @pcReadFromDocs.
  ///
  /// In ja, this message translates to:
  /// **'書類（ONLYOFFICE）から読み込む'**
  String get pcReadFromDocs;

  /// No description provided for @pcFromDocsTitle.
  ///
  /// In ja, this message translates to:
  /// **'書類から読み込む'**
  String get pcFromDocsTitle;

  /// No description provided for @pcFromDocsHint.
  ///
  /// In ja, this message translates to:
  /// **'書類（ONLYOFFICE で作った・直したもの、最新の版）から読み込みます。新しく作るときは「新しい発注表をONLYOFFICEで作る」→ ONLYOFFICE で入力して保存（Ctrl+S）→ ここに戻って一覧から選んでください（出てこないときは再読み込み）。'**
  String get pcFromDocsHint;

  /// No description provided for @pcFromDocsSearch.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名・注文番号・仕入先で探す'**
  String get pcFromDocsSearch;

  /// No description provided for @pcFromDocsNone.
  ///
  /// In ja, this message translates to:
  /// **'まだ読み込める書類（Excel・CSV・PDF・画像）がありません。上の「新しい発注表をONLYOFFICEで作る」か「PCのファイルを書類に入れる」から始めてください。'**
  String get pcFromDocsNone;

  /// No description provided for @pcJanSrcShop.
  ///
  /// In ja, this message translates to:
  /// **'Yahoo!ショッピング（Webサービス by Yahoo! JAPAN）'**
  String get pcJanSrcShop;

  /// No description provided for @pcJanMissGaveUp.
  ///
  /// In ja, this message translates to:
  /// **'強いAIでも見つかりませんでした'**
  String get pcJanMissGaveUp;

  /// No description provided for @catLinksGone.
  ///
  /// In ja, this message translates to:
  /// **'アクセスできないカタログ・サイトが {n} 件あります（ページが見つかりません：404）'**
  String catLinksGone(int n);

  /// No description provided for @catLinksGoneHint.
  ///
  /// In ja, this message translates to:
  /// **'メーカー側でページが消えたか移動しました。新しいURLに直すか、しまうか、削除してください。'**
  String get catLinksGoneHint;

  /// No description provided for @catCheckLinks.
  ///
  /// In ja, this message translates to:
  /// **'リンクを確認'**
  String get catCheckLinks;

  /// No description provided for @catCheckingLinks.
  ///
  /// In ja, this message translates to:
  /// **'確認しています…'**
  String get catCheckingLinks;

  /// No description provided for @catCheckLinksHint.
  ///
  /// In ja, this message translates to:
  /// **'登録したWebカタログとメーカーのサイトに実際にアクセスし、ページがなくなったもの（404）を上に表示します。'**
  String get catCheckLinksHint;

  /// No description provided for @catLinksChecked.
  ///
  /// In ja, this message translates to:
  /// **'{n} 件を確認しました（ページがないもの {gone} 件）'**
  String catLinksChecked(int n, int gone);

  /// No description provided for @catGone.
  ///
  /// In ja, this message translates to:
  /// **'ページがありません（404）'**
  String get catGone;

  /// No description provided for @catNoAnswer.
  ///
  /// In ja, this message translates to:
  /// **'応答なし（確認できず）'**
  String get catNoAnswer;

  /// No description provided for @catSitesTitle.
  ///
  /// In ja, this message translates to:
  /// **'メーカーの公式サイト・製品一覧（{n}件）'**
  String catSitesTitle(int n);

  /// No description provided for @catSitesHint.
  ///
  /// In ja, this message translates to:
  /// **'AIがJANを調べるとき、そのメーカーのこのサイトを先に見ます'**
  String get catSitesHint;

  /// No description provided for @catAddUrl.
  ///
  /// In ja, this message translates to:
  /// **'URLで追加'**
  String get catAddUrl;

  /// No description provided for @catAddUrlTitle.
  ///
  /// In ja, this message translates to:
  /// **'URLでカタログを追加'**
  String get catAddUrlTitle;

  /// No description provided for @catUrl.
  ///
  /// In ja, this message translates to:
  /// **'URL'**
  String get catUrl;

  /// No description provided for @catUrlKindViewer.
  ///
  /// In ja, this message translates to:
  /// **'Webカタログ（閲覧ページ）として登録し、JANを読み取ります（毎月読み直し）'**
  String get catUrlKindViewer;

  /// No description provided for @catUrlKindPdf.
  ///
  /// In ja, this message translates to:
  /// **'PDFカタログとして取り込み、JANを読み取ります'**
  String get catUrlKindPdf;

  /// No description provided for @catUrlKindSite.
  ///
  /// In ja, this message translates to:
  /// **'メーカーの公式サイト・製品一覧として登録します（AIの検索で優先）'**
  String get catUrlKindSite;

  /// No description provided for @catUrlBad.
  ///
  /// In ja, this message translates to:
  /// **'https:// で始まるURLを入れてください'**
  String get catUrlBad;

  /// No description provided for @catSeries.
  ///
  /// In ja, this message translates to:
  /// **'主なシリーズ・メモ'**
  String get catSeries;

  /// No description provided for @catAddSite.
  ///
  /// In ja, this message translates to:
  /// **'サイトを追加'**
  String get catAddSite;

  /// No description provided for @catEditSite.
  ///
  /// In ja, this message translates to:
  /// **'サイトを編集'**
  String get catEditSite;

  /// No description provided for @catEditWeb.
  ///
  /// In ja, this message translates to:
  /// **'Webカタログを編集'**
  String get catEditWeb;

  /// No description provided for @catRemove.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get catRemove;

  /// No description provided for @catRemoveConfirm.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」と、そこから読み取ったJANを削除しますか？元に戻せません。'**
  String catRemoveConfirm(String name);

  /// No description provided for @catAdded.
  ///
  /// In ja, this message translates to:
  /// **'追加しました'**
  String get catAdded;

  /// No description provided for @catFieldAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get catFieldAll;

  /// No description provided for @catFieldName.
  ///
  /// In ja, this message translates to:
  /// **'品名'**
  String get catFieldName;

  /// No description provided for @catFieldCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get catFieldCode;

  /// No description provided for @catFieldJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN'**
  String get catFieldJan;

  /// No description provided for @catAllCatalogs.
  ///
  /// In ja, this message translates to:
  /// **'すべてのカタログ'**
  String get catAllCatalogs;

  /// No description provided for @pcWorkSheetFile.
  ///
  /// In ja, this message translates to:
  /// **'発注表'**
  String get pcWorkSheetFile;

  /// No description provided for @pcWorkSheetNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい発注表をONLYOFFICEで作る'**
  String get pcWorkSheetNew;

  /// No description provided for @pcWorkDocUpload.
  ///
  /// In ja, this message translates to:
  /// **'PCのファイルを書類に入れる'**
  String get pcWorkDocUpload;

  /// No description provided for @pcReload.
  ///
  /// In ja, this message translates to:
  /// **'再読み込み'**
  String get pcReload;

  /// No description provided for @pcWorkDocKept.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を書類に入れました'**
  String pcWorkDocKept(String name);

  /// No description provided for @shColClass.
  ///
  /// In ja, this message translates to:
  /// **'注番'**
  String get shColClass;

  /// No description provided for @shColMaker.
  ///
  /// In ja, this message translates to:
  /// **'メーカー'**
  String get shColMaker;

  /// No description provided for @shColCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get shColCode;

  /// No description provided for @shColJan.
  ///
  /// In ja, this message translates to:
  /// **'ジャパンコード'**
  String get shColJan;

  /// No description provided for @shColOrderQty.
  ///
  /// In ja, this message translates to:
  /// **'発注数量'**
  String get shColOrderQty;

  /// No description provided for @shColStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫'**
  String get shColStock;

  /// No description provided for @shColAvailableQty.
  ///
  /// In ja, this message translates to:
  /// **'提供可能数'**
  String get shColAvailableQty;

  /// No description provided for @shColReplyQty.
  ///
  /// In ja, this message translates to:
  /// **'返答数'**
  String get shColReplyQty;

  /// No description provided for @shColConfirmedQty.
  ///
  /// In ja, this message translates to:
  /// **'確定数'**
  String get shColConfirmedQty;

  /// No description provided for @shColNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get shColNote;

  /// No description provided for @ivInternalSheet.
  ///
  /// In ja, this message translates to:
  /// **'明細（社内用）'**
  String get ivInternalSheet;

  /// No description provided for @ivColExtra.
  ///
  /// In ja, this message translates to:
  /// **'その他の項目（裏に保存）'**
  String get ivColExtra;

  /// No description provided for @ivTermsTitle.
  ///
  /// In ja, this message translates to:
  /// **'インボイスの項目'**
  String get ivTermsTitle;

  /// No description provided for @ivInvoiceNo.
  ///
  /// In ja, this message translates to:
  /// **'インボイス番号（空欄は出庫番号）'**
  String get ivInvoiceNo;

  /// No description provided for @ivInvoiceDate.
  ///
  /// In ja, this message translates to:
  /// **'日付 YYYY-MM-DD（空欄は出庫日）'**
  String get ivInvoiceDate;

  /// No description provided for @ivShipper.
  ///
  /// In ja, this message translates to:
  /// **'荷送人（Shipper）'**
  String get ivShipper;

  /// No description provided for @ivConsignee.
  ///
  /// In ja, this message translates to:
  /// **'荷受人（Consignee）'**
  String get ivConsignee;

  /// No description provided for @ivName.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get ivName;

  /// No description provided for @ivAddress.
  ///
  /// In ja, this message translates to:
  /// **'住所'**
  String get ivAddress;

  /// No description provided for @ivTel.
  ///
  /// In ja, this message translates to:
  /// **'電話'**
  String get ivTel;

  /// No description provided for @ivTransport.
  ///
  /// In ja, this message translates to:
  /// **'輸送と条件'**
  String get ivTransport;

  /// No description provided for @ivPortLoading.
  ///
  /// In ja, this message translates to:
  /// **'積出港'**
  String get ivPortLoading;

  /// No description provided for @ivPortDischarge.
  ///
  /// In ja, this message translates to:
  /// **'仕向港'**
  String get ivPortDischarge;

  /// No description provided for @ivVessel.
  ///
  /// In ja, this message translates to:
  /// **'便名・船名'**
  String get ivVessel;

  /// No description provided for @ivMode.
  ///
  /// In ja, this message translates to:
  /// **'輸送手段（BY AIR / BY SEA / COURIER）'**
  String get ivMode;

  /// No description provided for @ivTerms.
  ///
  /// In ja, this message translates to:
  /// **'貿易条件（FOB・CIF・EXW など）'**
  String get ivTerms;

  /// No description provided for @ivPayment.
  ///
  /// In ja, this message translates to:
  /// **'支払条件（T/T など）'**
  String get ivPayment;

  /// No description provided for @ivCurrency.
  ///
  /// In ja, this message translates to:
  /// **'通貨（JPY など）'**
  String get ivCurrency;

  /// No description provided for @ivOrigin.
  ///
  /// In ja, this message translates to:
  /// **'原産国（行に無いとき）'**
  String get ivOrigin;

  /// No description provided for @ivUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位（行に無いとき）'**
  String get ivUnit;

  /// No description provided for @ivRemarks.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get ivRemarks;

  /// No description provided for @ivSaveDefaults.
  ///
  /// In ja, this message translates to:
  /// **'次回からの既定にする（番号・日付以外）'**
  String get ivSaveDefaults;

  /// No description provided for @ivMake.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get ivMake;

  /// No description provided for @ivEditTerms.
  ///
  /// In ja, this message translates to:
  /// **'インボイスの項目'**
  String get ivEditTerms;

  /// No description provided for @ordSheetTitle.
  ///
  /// In ja, this message translates to:
  /// **'この注文の発注表（ONLYOFFICE）'**
  String get ordSheetTitle;

  /// No description provided for @ordSheetIntro.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICE で発注表を作るときは、先に注文を作ります。番号が付き、発注表・問い合わせ・インボイスなどの書類はすべてこの注文のものとして保存されます（段階ごとに1つ・版 v1, v2 … はすべて残ります）。'**
  String get ordSheetIntro;

  /// No description provided for @ordStartSheet.
  ///
  /// In ja, this message translates to:
  /// **'注文を始めて発注表を作る（ONLYOFFICE）'**
  String get ordStartSheet;

  /// No description provided for @ordStarted.
  ///
  /// In ja, this message translates to:
  /// **'注文 {no} を作りました（作成中）。発注表を ONLYOFFICE で開きます。'**
  String ordStarted(String no);

  /// No description provided for @ordDraft.
  ///
  /// In ja, this message translates to:
  /// **'作成中'**
  String get ordDraft;

  /// No description provided for @ordSheetNone.
  ///
  /// In ja, this message translates to:
  /// **'発注表はまだありません。'**
  String get ordSheetNone;

  /// No description provided for @ordSheetLatest.
  ///
  /// In ja, this message translates to:
  /// **'発注表 v{v}（{at}）'**
  String ordSheetLatest(int v, String at);

  /// No description provided for @ordSheetHelp.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICE で入力してタブを閉じると、数秒後にこの注文の発注表の次の版になります。それから「この発注表を読み込む」を押してください。'**
  String get ordSheetHelp;

  /// No description provided for @ordMakeSheet.
  ///
  /// In ja, this message translates to:
  /// **'発注表を作る（ONLYOFFICE）'**
  String get ordMakeSheet;

  /// No description provided for @ordOpenSheet.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICEで開く（最新版）'**
  String get ordOpenSheet;

  /// No description provided for @ordReadSheet.
  ///
  /// In ja, this message translates to:
  /// **'この発注表を読み込む'**
  String get ordReadSheet;

  /// No description provided for @ordReadVersion.
  ///
  /// In ja, this message translates to:
  /// **'発注表 v{v} を読み込みました'**
  String ordReadVersion(int v);

  /// No description provided for @ordDraftClose.
  ///
  /// In ja, this message translates to:
  /// **'作成中の注文を取り消す'**
  String get ordDraftClose;

  /// No description provided for @ordDraftClosed.
  ///
  /// In ja, this message translates to:
  /// **'注文 {no} を取り消しました（書類は残ります）'**
  String ordDraftClosed(String no);

  /// No description provided for @ordDraftBanner.
  ///
  /// In ja, this message translates to:
  /// **'注文 {no} は作成中です（中身がまだありません）。続きは「新しい注文」の画面で作ります。'**
  String ordDraftBanner(String no);

  /// No description provided for @ordContinue.
  ///
  /// In ja, this message translates to:
  /// **'続きを作る'**
  String get ordContinue;

  /// No description provided for @crTitle.
  ///
  /// In ja, this message translates to:
  /// **'未納品（{n} 行）'**
  String crTitle(int n);

  /// No description provided for @crLine.
  ///
  /// In ja, this message translates to:
  /// **'確定 {c}・納品 {d}・残り {r}'**
  String crLine(int c, int d, int r);

  /// No description provided for @crCancelBtn.
  ///
  /// In ja, this message translates to:
  /// **'未納品をキャンセル'**
  String get crCancelBtn;

  /// No description provided for @crDialogTitle.
  ///
  /// In ja, this message translates to:
  /// **'{supplier} の未納品をキャンセル'**
  String crDialogTitle(String supplier);

  /// No description provided for @crDialogHelp.
  ///
  /// In ja, this message translates to:
  /// **'届かなかった数をキャンセルします。確定数から引かれ、納品待ちやアラートの対象から外れます。修正履歴に「誰が・いつ・前→後・理由」が残ります。'**
  String get crDialogHelp;

  /// No description provided for @crQty.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル数'**
  String get crQty;

  /// No description provided for @crNote.
  ///
  /// In ja, this message translates to:
  /// **'理由（例: 期限内に納品できず）'**
  String get crNote;

  /// No description provided for @crDone.
  ///
  /// In ja, this message translates to:
  /// **'{n} 行をキャンセルしました'**
  String crDone(int n);

  /// No description provided for @crCancelled.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル {n}'**
  String crCancelled(int n);

  /// No description provided for @crCompleteBanner.
  ///
  /// In ja, this message translates to:
  /// **'出荷済みとキャンセルで全数がそろいました。この取引を完了にできます（書類と記録はそのまま残ります）。'**
  String get crCompleteBanner;

  /// No description provided for @crComplete.
  ///
  /// In ja, this message translates to:
  /// **'完了にする'**
  String get crComplete;

  /// No description provided for @crCompleted.
  ///
  /// In ja, this message translates to:
  /// **'この取引を完了にしました'**
  String get crCompleted;

  /// No description provided for @crErrTooMany.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル数が残り（確定数−納品数）より多いです'**
  String get crErrTooMany;

  /// No description provided for @ordErrNotDraft.
  ///
  /// In ja, this message translates to:
  /// **'この注文は作成中ではありません（すでに中身があります）'**
  String get ordErrNotDraft;

  /// No description provided for @docCancelNotice.
  ///
  /// In ja, this message translates to:
  /// **'キャンセルのご連絡'**
  String get docCancelNotice;

  /// No description provided for @docExportPermit.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書'**
  String get docExportPermit;

  /// No description provided for @docBlAwb.
  ///
  /// In ja, this message translates to:
  /// **'B/L・AWB'**
  String get docBlAwb;

  /// No description provided for @cnTitle.
  ///
  /// In ja, this message translates to:
  /// **'キャンセルのご連絡'**
  String get cnTitle;

  /// No description provided for @cnTo.
  ///
  /// In ja, this message translates to:
  /// **'{name} 御中'**
  String cnTo(String name);

  /// No description provided for @cnBody.
  ///
  /// In ja, this message translates to:
  /// **'下記の商品は納品期限までに納品されませんでしたので、未納分をキャンセルいたします。ご確認のほどよろしくお願いいたします。'**
  String get cnBody;

  /// No description provided for @cnDate.
  ///
  /// In ja, this message translates to:
  /// **'日付'**
  String get cnDate;

  /// No description provided for @cnRef.
  ///
  /// In ja, this message translates to:
  /// **'注文番号・案件番号'**
  String get cnRef;

  /// No description provided for @cnReason.
  ///
  /// In ja, this message translates to:
  /// **'理由'**
  String get cnReason;

  /// No description provided for @cnDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品数'**
  String get cnDelivered;

  /// No description provided for @cnCancelled.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル数'**
  String get cnCancelled;

  /// No description provided for @cnWhole.
  ///
  /// In ja, this message translates to:
  /// **'全数未納'**
  String get cnWhole;

  /// No description provided for @cnTotal.
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get cnTotal;

  /// No description provided for @tbButton.
  ///
  /// In ja, this message translates to:
  /// **'書類一式（輸出・税務）'**
  String get tbButton;

  /// No description provided for @tbMaking.
  ///
  /// In ja, this message translates to:
  /// **'書類一式を作っています…'**
  String get tbMaking;

  /// No description provided for @tbDone.
  ///
  /// In ja, this message translates to:
  /// **'書類一式を作りました（{n} ファイル）'**
  String tbDone(int n);

  /// No description provided for @tbDoneMissing.
  ///
  /// In ja, this message translates to:
  /// **'書類一式を作りました（{n} ファイル）。足りない書類 {m} 件は目録に書いてあります'**
  String tbDoneMissing(int n, int m);

  /// No description provided for @tbSheetIndex.
  ///
  /// In ja, this message translates to:
  /// **'目録'**
  String get tbSheetIndex;

  /// No description provided for @tbSheetSummary.
  ///
  /// In ja, this message translates to:
  /// **'要約'**
  String get tbSheetSummary;

  /// No description provided for @tbSheetMissing.
  ///
  /// In ja, this message translates to:
  /// **'足りない書類'**
  String get tbSheetMissing;

  /// No description provided for @tbSheetChanges.
  ///
  /// In ja, this message translates to:
  /// **'変更記録'**
  String get tbSheetChanges;

  /// No description provided for @tbSheetAbout.
  ///
  /// In ja, this message translates to:
  /// **'保存について'**
  String get tbSheetAbout;

  /// No description provided for @tbColGroup.
  ///
  /// In ja, this message translates to:
  /// **'区分'**
  String get tbColGroup;

  /// No description provided for @tbColDoc.
  ///
  /// In ja, this message translates to:
  /// **'書類'**
  String get tbColDoc;

  /// No description provided for @tbColDate.
  ///
  /// In ja, this message translates to:
  /// **'日付'**
  String get tbColDate;

  /// No description provided for @tbColParty.
  ///
  /// In ja, this message translates to:
  /// **'取引先'**
  String get tbColParty;

  /// No description provided for @tbColAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額'**
  String get tbColAmount;

  /// No description provided for @tbColNumber.
  ///
  /// In ja, this message translates to:
  /// **'番号'**
  String get tbColNumber;

  /// No description provided for @tbColFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get tbColFile;

  /// No description provided for @tbColWhere.
  ///
  /// In ja, this message translates to:
  /// **'どこの'**
  String get tbColWhere;

  /// No description provided for @tbColWhen.
  ///
  /// In ja, this message translates to:
  /// **'日時'**
  String get tbColWhen;

  /// No description provided for @tbColWho.
  ///
  /// In ja, this message translates to:
  /// **'誰が'**
  String get tbColWho;

  /// No description provided for @tbColWhat.
  ///
  /// In ja, this message translates to:
  /// **'対象'**
  String get tbColWhat;

  /// No description provided for @tbColField.
  ///
  /// In ja, this message translates to:
  /// **'項目'**
  String get tbColField;

  /// No description provided for @tbColBefore.
  ///
  /// In ja, this message translates to:
  /// **'前'**
  String get tbColBefore;

  /// No description provided for @tbColAfter.
  ///
  /// In ja, this message translates to:
  /// **'後'**
  String get tbColAfter;

  /// No description provided for @tbColNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get tbColNote;

  /// No description provided for @tbGroupOrder.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get tbGroupOrder;

  /// No description provided for @tbGroupPurchase.
  ///
  /// In ja, this message translates to:
  /// **'仕入'**
  String get tbGroupPurchase;

  /// No description provided for @tbGroupExport.
  ///
  /// In ja, this message translates to:
  /// **'輸出'**
  String get tbGroupExport;

  /// No description provided for @tbSupplierInvoice.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書'**
  String get tbSupplierInvoice;

  /// No description provided for @tbPayment.
  ///
  /// In ja, this message translates to:
  /// **'支払の記録'**
  String get tbPayment;

  /// No description provided for @tbAbout1.
  ///
  /// In ja, this message translates to:
  /// **'このファイルは1件の取引（発注〜インボイス）の書類と記録をまとめたものです。'**
  String get tbAbout1;

  /// No description provided for @tbAbout2.
  ///
  /// In ja, this message translates to:
  /// **'輸出の消費税の免税・還付を受けるには、税関の輸出許可通知書（輸出の証明）と、仕入の帳簿・適格請求書（インボイス）を保存します。保存期間は原則 7 年です。'**
  String get tbAbout2;

  /// No description provided for @tbAbout3.
  ///
  /// In ja, this message translates to:
  /// **'メールなどで受け取った請求書は電子のまま保存し、日付・金額・取引先で探せるようにします（目録の列）。'**
  String get tbAbout3;

  /// No description provided for @tbAbout4.
  ///
  /// In ja, this message translates to:
  /// **'詳しい要件は税理士・税務署に確認してください。'**
  String get tbAbout4;

  /// No description provided for @tbUploadPermit.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書を入れる'**
  String get tbUploadPermit;

  /// No description provided for @tbUploadBl.
  ///
  /// In ja, this message translates to:
  /// **'B/L・AWBを入れる'**
  String get tbUploadBl;

  /// No description provided for @tbPermitNo.
  ///
  /// In ja, this message translates to:
  /// **'許可番号（任意）'**
  String get tbPermitNo;

  /// No description provided for @tbMissingPermit.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書がまだありません（出荷済み）'**
  String get tbMissingPermit;

  /// No description provided for @unTitle.
  ///
  /// In ja, this message translates to:
  /// **'納品の確認（未納を探す）'**
  String get unTitle;

  /// No description provided for @unHelp.
  ///
  /// In ja, this message translates to:
  /// **'注文した商品が届いたかを、品番や仕入先で探せます。まだ届いていない商品も、あとから届いた商品も出ます。'**
  String get unHelp;

  /// No description provided for @unButton.
  ///
  /// In ja, this message translates to:
  /// **'納品の確認（未納）'**
  String get unButton;

  /// No description provided for @unNone.
  ///
  /// In ja, this message translates to:
  /// **'当てはまる商品はありません'**
  String get unNone;

  /// No description provided for @unDue.
  ///
  /// In ja, this message translates to:
  /// **'確認の目安日 {date}'**
  String unDue(String date);

  /// No description provided for @unDaysLeft.
  ///
  /// In ja, this message translates to:
  /// **'あと {n} 日'**
  String unDaysLeft(int n);

  /// No description provided for @unDaysOver.
  ///
  /// In ja, this message translates to:
  /// **'{n} 日超過'**
  String unDaysOver(int n);

  /// No description provided for @unDueToday.
  ///
  /// In ja, this message translates to:
  /// **'今日'**
  String get unDueToday;

  /// No description provided for @unAsked.
  ///
  /// In ja, this message translates to:
  /// **'メモ {date} {by}: {note}'**
  String unAsked(String date, String by, String note);

  /// No description provided for @unAsk.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get unAsk;

  /// No description provided for @unAskTitle.
  ///
  /// In ja, this message translates to:
  /// **'{supplier} のメモ'**
  String unAskTitle(String supplier);

  /// No description provided for @unAskNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（例: 12/20 入荷予定と電話で確認）'**
  String get unAskNote;

  /// No description provided for @unAskUntil.
  ///
  /// In ja, this message translates to:
  /// **'次に確かめる日'**
  String get unAskUntil;

  /// No description provided for @unAskSave.
  ///
  /// In ja, this message translates to:
  /// **'残す'**
  String get unAskSave;

  /// No description provided for @unAskDone.
  ///
  /// In ja, this message translates to:
  /// **'メモを残しました'**
  String get unAskDone;

  /// No description provided for @unNotAsked.
  ///
  /// In ja, this message translates to:
  /// **'まだ問い合わせていません'**
  String get unNotAsked;

  /// No description provided for @shipOrderWish.
  ///
  /// In ja, this message translates to:
  /// **'作成日 {date}'**
  String shipOrderWish(String date);

  /// No description provided for @unOrderedOn.
  ///
  /// In ja, this message translates to:
  /// **'発注日 {date}'**
  String unOrderedOn(String date);

  /// No description provided for @shipPeriod.
  ///
  /// In ja, this message translates to:
  /// **'注文期間'**
  String get shipPeriod;

  /// No description provided for @shipPeriodAll.
  ///
  /// In ja, this message translates to:
  /// **'注文期間: すべて'**
  String get shipPeriodAll;

  /// No description provided for @shSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get shSupplier;

  /// No description provided for @shOrderedOn.
  ///
  /// In ja, this message translates to:
  /// **'作成日'**
  String get shOrderedOn;

  /// No description provided for @unMadeOn.
  ///
  /// In ja, this message translates to:
  /// **'作成日 {date}'**
  String unMadeOn(String date);

  /// No description provided for @setNav.
  ///
  /// In ja, this message translates to:
  /// **'システム設定'**
  String get setNav;

  /// No description provided for @setNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'未納を確認する目安の日数・AI のキーなど（システム管理者だけ）'**
  String get setNavHelp;

  /// No description provided for @setDueDays.
  ///
  /// In ja, this message translates to:
  /// **'仕入先に確認する目安（注文日から何日）'**
  String get setDueDays;

  /// No description provided for @setDueDaysHelp.
  ///
  /// In ja, this message translates to:
  /// **'届く日の予告ではありません。最初の注文日からこの日数が過ぎても届いていない商品を赤で知らせます。'**
  String get setDueDaysHelp;

  /// No description provided for @setWarnDays.
  ///
  /// In ja, this message translates to:
  /// **'赤にする残り日数'**
  String get setWarnDays;

  /// No description provided for @setSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get setSave;

  /// No description provided for @setSaved.
  ///
  /// In ja, this message translates to:
  /// **'設定を保存しました'**
  String get setSaved;

  /// No description provided for @setOnlyAdmin.
  ///
  /// In ja, this message translates to:
  /// **'この画面はシステム管理者だけが使えます'**
  String get setOnlyAdmin;

  /// No description provided for @setRange.
  ///
  /// In ja, this message translates to:
  /// **'日数が範囲外です（目安 1〜365、赤 0〜90）'**
  String get setRange;

  /// No description provided for @fixMenu.
  ///
  /// In ja, this message translates to:
  /// **'この行を直す'**
  String get fixMenu;

  /// No description provided for @fixPreferCode.
  ///
  /// In ja, this message translates to:
  /// **'品番を優先（JAN を {jan} に書き換え）'**
  String fixPreferCode(String jan);

  /// No description provided for @fixPreferCodeOff.
  ///
  /// In ja, this message translates to:
  /// **'品番を優先（品番の JAN がまだ見つかっていません）'**
  String get fixPreferCodeOff;

  /// No description provided for @fixPreferJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN を優先（品番を {code} に書き換え）'**
  String fixPreferJan(String code);

  /// No description provided for @fixPreferJanOff.
  ///
  /// In ja, this message translates to:
  /// **'JAN を優先（JAN の品番がまだ見つかっていません）'**
  String get fixPreferJanOff;

  /// No description provided for @fixManual.
  ///
  /// In ja, this message translates to:
  /// **'いま入っている内容で確定（手で直した）'**
  String get fixManual;

  /// No description provided for @fixRecheck.
  ///
  /// In ja, this message translates to:
  /// **'この行を AI で調べ直す'**
  String get fixRecheck;

  /// No description provided for @fixUndo.
  ///
  /// In ja, this message translates to:
  /// **'元に戻す（読み取った値）'**
  String get fixUndo;

  /// No description provided for @fixKindCode.
  ///
  /// In ja, this message translates to:
  /// **'手動で更新: 品番を優先'**
  String get fixKindCode;

  /// No description provided for @fixKindJan.
  ///
  /// In ja, this message translates to:
  /// **'手動で更新: JAN を優先'**
  String get fixKindJan;

  /// No description provided for @fixKindManual.
  ///
  /// In ja, this message translates to:
  /// **'手動で更新: 手で直して確定'**
  String get fixKindManual;

  /// No description provided for @fixWas.
  ///
  /// In ja, this message translates to:
  /// **'読み取った値: JAN {jan}・品番 {code}'**
  String fixWas(String jan, String code);

  /// No description provided for @fixBadge.
  ///
  /// In ja, this message translates to:
  /// **'手動'**
  String get fixBadge;

  /// No description provided for @rcTitle.
  ///
  /// In ja, this message translates to:
  /// **'この行を調べ直しています'**
  String get rcTitle;

  /// No description provided for @rcStart.
  ///
  /// In ja, this message translates to:
  /// **'行 {row}（品番 {code}・JAN {jan}）を調べ直します'**
  String rcStart(String row, String code, String jan);

  /// No description provided for @rcByCode.
  ///
  /// In ja, this message translates to:
  /// **'品番 {code} の JAN・品名・重さ・サイズを強いAIで調べています（カタログ・ネット）'**
  String rcByCode(String code);

  /// No description provided for @rcCodeFound.
  ///
  /// In ja, this message translates to:
  /// **'品番から JAN {jan} が見つかりました（{src}）'**
  String rcCodeFound(String jan, String src);

  /// No description provided for @rcCodeMiss.
  ///
  /// In ja, this message translates to:
  /// **'品番から JAN は見つかりませんでした（{why}）'**
  String rcCodeMiss(String why);

  /// No description provided for @rcByJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN {jan} の品番を強いAIで調べています'**
  String rcByJan(String jan);

  /// No description provided for @rcJanFound.
  ///
  /// In ja, this message translates to:
  /// **'JAN から品番 {code} が見つかりました（{src}）'**
  String rcJanFound(String code, String src);

  /// No description provided for @rcJanMiss.
  ///
  /// In ja, this message translates to:
  /// **'JAN から品番は見つかりませんでした（{why}）'**
  String rcJanMiss(String why);

  /// No description provided for @rcSame.
  ///
  /// In ja, this message translates to:
  /// **'品番と JAN が合っています'**
  String get rcSame;

  /// No description provided for @rcDiffer.
  ///
  /// In ja, this message translates to:
  /// **'品番と JAN が合っていません — 行の「この行を直す」で「品番を優先」か「JAN を優先」を選んでください'**
  String get rcDiffer;

  /// No description provided for @rcNone.
  ///
  /// In ja, this message translates to:
  /// **'どちらからも確かめられませんでした — 手で直して「確定」してください'**
  String get rcNone;

  /// No description provided for @rcClose.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get rcClose;

  /// No description provided for @vfStart.
  ///
  /// In ja, this message translates to:
  /// **'{n} 行を確かめます（品番 → JAN → 強いAI の順）'**
  String vfStart(int n);

  /// No description provided for @vfByCode.
  ///
  /// In ja, this message translates to:
  /// **'品番から JAN を調べています（{n} 件）'**
  String vfByCode(int n);

  /// No description provided for @vfRound.
  ///
  /// In ja, this message translates to:
  /// **'{done}/{total} 件 調べ終わりました'**
  String vfRound(int done, int total);

  /// No description provided for @vfByJan.
  ///
  /// In ja, this message translates to:
  /// **'品番で確かめられなかった {n} 行を JAN から調べています'**
  String vfByJan(int n);

  /// No description provided for @vfStrong.
  ///
  /// In ja, this message translates to:
  /// **'まだ確かめられない {n} 行を強いAIで調べ直しています: {list}'**
  String vfStrong(int n, String list);

  /// No description provided for @vfRowMiss.
  ///
  /// In ja, this message translates to:
  /// **'行 {row}: 見つかりませんでした'**
  String vfRowMiss(String row);

  /// No description provided for @vfRowOk.
  ///
  /// In ja, this message translates to:
  /// **'行 {row}: 確かめられました'**
  String vfRowOk(String row);

  /// No description provided for @vfDone.
  ///
  /// In ja, this message translates to:
  /// **'確かめ終わりました（要確認 {n} 行）'**
  String vfDone(int n);

  /// No description provided for @rdTable.
  ///
  /// In ja, this message translates to:
  /// **'表を読み取っています…'**
  String get rdTable;

  /// No description provided for @prSection.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごとの単価・掛率'**
  String get prSection;

  /// No description provided for @prHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先のファイル（回答・見積・請求書など）から読んだ単価・定価・掛率を、変わったときだけ記録しています。最新が今の値で、前回・前々回も見られます。'**
  String get prHelp;

  /// No description provided for @prNoQuery.
  ///
  /// In ja, this message translates to:
  /// **'上の検索欄に品番・JAN・品名を入れると、仕入先ごとの単価・掛率が出ます'**
  String get prNoQuery;

  /// No description provided for @prEmpty.
  ///
  /// In ja, this message translates to:
  /// **'この商品の仕入先の単価・掛率はまだ記録がありません'**
  String get prEmpty;

  /// No description provided for @prColSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get prColSupplier;

  /// No description provided for @prColList.
  ///
  /// In ja, this message translates to:
  /// **'定価'**
  String get prColList;

  /// No description provided for @prColRate.
  ///
  /// In ja, this message translates to:
  /// **'掛率'**
  String get prColRate;

  /// No description provided for @prColUnit.
  ///
  /// In ja, this message translates to:
  /// **'単位'**
  String get prColUnit;

  /// No description provided for @prColOn.
  ///
  /// In ja, this message translates to:
  /// **'日付'**
  String get prColOn;

  /// No description provided for @prLatest.
  ///
  /// In ja, this message translates to:
  /// **'最新'**
  String get prLatest;

  /// No description provided for @prPrev.
  ///
  /// In ja, this message translates to:
  /// **'前回'**
  String get prPrev;

  /// No description provided for @prPrev2.
  ///
  /// In ja, this message translates to:
  /// **'前々回'**
  String get prPrev2;

  /// No description provided for @prOlder.
  ///
  /// In ja, this message translates to:
  /// **'{n} 回前'**
  String prOlder(int n);

  /// No description provided for @prShowHistory.
  ///
  /// In ja, this message translates to:
  /// **'前回・前々回 ({n})'**
  String prShowHistory(int n);

  /// No description provided for @prHideHistory.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get prHideHistory;

  /// No description provided for @prAll.
  ///
  /// In ja, this message translates to:
  /// **'これまでの変化をすべて'**
  String get prAll;

  /// No description provided for @wipSave.
  ///
  /// In ja, this message translates to:
  /// **'一時保存'**
  String get wipSave;

  /// No description provided for @wipSaved.
  ///
  /// In ja, this message translates to:
  /// **'一時保存しました（{no}）。注文一覧の「作成中」から続きができます'**
  String wipSaved(String no);

  /// No description provided for @wipRestored.
  ///
  /// In ja, this message translates to:
  /// **'一時保存した表を開きました（{n} 行）。続きから直せます'**
  String wipRestored(int n);

  /// No description provided for @uncheckedAskTitle.
  ///
  /// In ja, this message translates to:
  /// **'確認できていない行が {n} 行あります'**
  String uncheckedAskTitle(int n);

  /// No description provided for @uncheckedAskBody.
  ///
  /// In ja, this message translates to:
  /// **'このまま保存すると、注文の画面に赤で「未処理」と出ます（あとから注文の画面の「直す」で直せます）。あとで直すなら「一時保存」してください。'**
  String get uncheckedAskBody;

  /// No description provided for @uncheckedAskWip.
  ///
  /// In ja, this message translates to:
  /// **'一時保存する'**
  String get uncheckedAskWip;

  /// No description provided for @uncheckedAskSave.
  ///
  /// In ja, this message translates to:
  /// **'このまま発注を保存'**
  String get uncheckedAskSave;

  /// No description provided for @ordUnchecked.
  ///
  /// In ja, this message translates to:
  /// **'未処理項目あり（{n} 行）'**
  String ordUnchecked(int n);

  /// No description provided for @ordUncheckedHelp.
  ///
  /// In ja, this message translates to:
  /// **'品番でも JAN でも確かめられないまま保存された行です。「直す行を選ぶ」から JAN・品番を確かめてください。直すと案件の明細にも反映されます。'**
  String get ordUncheckedHelp;

  /// No description provided for @ordUncheckedMark.
  ///
  /// In ja, this message translates to:
  /// **'未処理'**
  String get ordUncheckedMark;

  /// No description provided for @ordFixLine.
  ///
  /// In ja, this message translates to:
  /// **'直す'**
  String get ordFixLine;

  /// No description provided for @ordFixTitle.
  ///
  /// In ja, this message translates to:
  /// **'行 {no} を直す'**
  String ordFixTitle(int no);

  /// No description provided for @ordFixSave.
  ///
  /// In ja, this message translates to:
  /// **'直した内容で保存'**
  String get ordFixSave;

  /// No description provided for @ordFixed.
  ///
  /// In ja, this message translates to:
  /// **'行を直しました（案件の明細 {n} 件にも反映）'**
  String ordFixed(int n);

  /// No description provided for @oeEditLines.
  ///
  /// In ja, this message translates to:
  /// **'商品を編集'**
  String get oeEditLines;

  /// No description provided for @oeTitle.
  ///
  /// In ja, this message translates to:
  /// **'注文 {no} の商品を編集'**
  String oeTitle(String no);

  /// No description provided for @oeHelp.
  ///
  /// In ja, this message translates to:
  /// **'直した品番・JAN・数量などは仕入先ごとの案件にも写ります。足した商品は、閉じていない各仕入先に「問い合わせ」として加わります。入荷・出荷が済んだ商品（鍵の印）は外せません。'**
  String get oeHelp;

  /// No description provided for @oeSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get oeSave;

  /// No description provided for @oeSaved.
  ///
  /// In ja, this message translates to:
  /// **'直した {up} 件・足した {add} 件・外した {out} 件'**
  String oeSaved(int up, int add, int out);

  /// No description provided for @oeNothing.
  ///
  /// In ja, this message translates to:
  /// **'変更はありません'**
  String get oeNothing;

  /// No description provided for @oeVerify.
  ///
  /// In ja, this message translates to:
  /// **'JANと品番を確かめる'**
  String get oeVerify;

  /// No description provided for @oeGoodsLocked.
  ///
  /// In ja, this message translates to:
  /// **'入荷・出荷済み（外せません）'**
  String get oeGoodsLocked;

  /// No description provided for @oeErrHasGoods.
  ///
  /// In ja, this message translates to:
  /// **'入荷・出荷が済んだ商品は外せません。'**
  String get oeErrHasGoods;

  /// No description provided for @orRemove.
  ///
  /// In ja, this message translates to:
  /// **'注文を削除'**
  String get orRemove;

  /// No description provided for @orRemoveTitle.
  ///
  /// In ja, this message translates to:
  /// **'注文 {no} を削除しますか？'**
  String orRemoveTitle(String no);

  /// No description provided for @orRemoveHelp.
  ///
  /// In ja, this message translates to:
  /// **'要らなくなった注文を一覧から外し、仕入先ごとの案件も閉じます。記録は残るので、「削除した注文」からいつでも元に戻せます。'**
  String get orRemoveHelp;

  /// No description provided for @orRemoveReason.
  ///
  /// In ja, this message translates to:
  /// **'理由（任意）'**
  String get orRemoveReason;

  /// No description provided for @orRemoveDo.
  ///
  /// In ja, this message translates to:
  /// **'削除する'**
  String get orRemoveDo;

  /// No description provided for @orRemoved.
  ///
  /// In ja, this message translates to:
  /// **'注文を削除しました'**
  String get orRemoved;

  /// No description provided for @orErrHasGoods.
  ///
  /// In ja, this message translates to:
  /// **'入荷・出荷が済んだ商品があるため削除できません。終わった注文は「完了にする」で閉じてください。'**
  String get orErrHasGoods;

  /// No description provided for @orRemovedBanner.
  ///
  /// In ja, this message translates to:
  /// **'この注文は {date} に削除されています。一覧には出ません。'**
  String orRemovedBanner(String date);

  /// No description provided for @orRemovedReason.
  ///
  /// In ja, this message translates to:
  /// **'理由: {r}'**
  String orRemovedReason(String r);

  /// No description provided for @orRestore.
  ///
  /// In ja, this message translates to:
  /// **'元に戻す'**
  String get orRestore;

  /// No description provided for @orRestored.
  ///
  /// In ja, this message translates to:
  /// **'注文を元に戻しました'**
  String get orRestored;

  /// No description provided for @pcFilterRemoved.
  ///
  /// In ja, this message translates to:
  /// **'削除した注文'**
  String get pcFilterRemoved;

  /// No description provided for @nwMore.
  ///
  /// In ja, this message translates to:
  /// **'ほかの段階を記録・直す'**
  String get nwMore;

  /// No description provided for @nwAgainHint.
  ///
  /// In ja, this message translates to:
  /// **'回答・正式発注・納品などは何回でも記録できます。分けて届いたときは届いた分ずつ記録し、間違えたときは同じ段階をもう一度記録して直せます。'**
  String get nwAgainHint;

  /// No description provided for @nwAllDone.
  ///
  /// In ja, this message translates to:
  /// **'この仕入先の段階はすべて済んでいます'**
  String get nwAllDone;

  /// No description provided for @ordShowAllLines.
  ///
  /// In ja, this message translates to:
  /// **'残り {n} 行を表示'**
  String ordShowAllLines(int n);

  /// No description provided for @ufMismatch.
  ///
  /// In ja, this message translates to:
  /// **'JANが品番から調べたJANと違う：{n} 行'**
  String ufMismatch(int n);

  /// No description provided for @ufCodeDiff.
  ///
  /// In ja, this message translates to:
  /// **'JANから調べた品番がファイルの品番と違う：{n} 行'**
  String ufCodeDiff(int n);

  /// No description provided for @ufNotFound.
  ///
  /// In ja, this message translates to:
  /// **'品番からもJANからも見つからない：{n} 行'**
  String ufNotFound(int n);

  /// No description provided for @ufContent.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの中身がおかしい（JANの桁・重なり）：{n} 行'**
  String ufContent(int n);

  /// No description provided for @ckrButton.
  ///
  /// In ja, this message translates to:
  /// **'確認結果をExcelで保存'**
  String get ckrButton;

  /// No description provided for @ckrTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取りと確認の結果'**
  String get ckrTitle;

  /// No description provided for @ckrSheetAll.
  ///
  /// In ja, this message translates to:
  /// **'全行'**
  String get ckrSheetAll;

  /// No description provided for @ckrSheetNeeds.
  ///
  /// In ja, this message translates to:
  /// **'要確認の行'**
  String get ckrSheetNeeds;

  /// No description provided for @ckrFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get ckrFile;

  /// No description provided for @ckrAt.
  ///
  /// In ja, this message translates to:
  /// **'作成日時'**
  String get ckrAt;

  /// No description provided for @ckrRows.
  ///
  /// In ja, this message translates to:
  /// **'行数'**
  String get ckrRows;

  /// No description provided for @ckrHow.
  ///
  /// In ja, this message translates to:
  /// **'見比べ方'**
  String get ckrHow;

  /// No description provided for @ckrHowText.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの中身を判定（JANの桁・チェック桁・重なり）→ 品番からJANを調べてファイルのJANと見比べ → 品番から見つからない行はJANから品番を調べてファイルの品番と見比べ'**
  String get ckrHowText;

  /// No description provided for @ckrLegend.
  ///
  /// In ja, this message translates to:
  /// **'黄色: ファイルから変わった値・食い違う値・要確認の判定'**
  String get ckrLegend;

  /// No description provided for @ckrColNo.
  ///
  /// In ja, this message translates to:
  /// **'No'**
  String get ckrColNo;

  /// No description provided for @ckrColRow.
  ///
  /// In ja, this message translates to:
  /// **'Excel行'**
  String get ckrColRow;

  /// No description provided for @ckrColStatus.
  ///
  /// In ja, this message translates to:
  /// **'判定'**
  String get ckrColStatus;

  /// No description provided for @ckrColWhy.
  ///
  /// In ja, this message translates to:
  /// **'分類・理由'**
  String get ckrColWhy;

  /// No description provided for @ckrColCodeFile.
  ///
  /// In ja, this message translates to:
  /// **'品番（ファイル）'**
  String get ckrColCodeFile;

  /// No description provided for @ckrColCodeNow.
  ///
  /// In ja, this message translates to:
  /// **'品番（いま）'**
  String get ckrColCodeNow;

  /// No description provided for @ckrColJanFile.
  ///
  /// In ja, this message translates to:
  /// **'JAN（ファイル）'**
  String get ckrColJanFile;

  /// No description provided for @ckrColJanNow.
  ///
  /// In ja, this message translates to:
  /// **'JAN（いま）'**
  String get ckrColJanNow;

  /// No description provided for @ckrColJanFound.
  ///
  /// In ja, this message translates to:
  /// **'JAN（品番から調べた）'**
  String get ckrColJanFound;

  /// No description provided for @ckrColCodeFound.
  ///
  /// In ja, this message translates to:
  /// **'品番（JANから調べた）'**
  String get ckrColCodeFound;

  /// No description provided for @ckrColSource.
  ///
  /// In ja, this message translates to:
  /// **'出どころ'**
  String get ckrColSource;

  /// No description provided for @ckrColContent.
  ///
  /// In ja, this message translates to:
  /// **'中身の判定'**
  String get ckrColContent;

  /// No description provided for @ckrColFix.
  ///
  /// In ja, this message translates to:
  /// **'人が確定した内容'**
  String get ckrColFix;

  /// No description provided for @ckrColFilled.
  ///
  /// In ja, this message translates to:
  /// **'補充した項目'**
  String get ckrColFilled;

  /// No description provided for @ckrOk.
  ///
  /// In ja, this message translates to:
  /// **'確認済み'**
  String get ckrOk;

  /// No description provided for @ckrNeeds.
  ///
  /// In ja, this message translates to:
  /// **'要確認'**
  String get ckrNeeds;

  /// No description provided for @ckrFixed.
  ///
  /// In ja, this message translates to:
  /// **'手動で確定'**
  String get ckrFixed;

  /// No description provided for @ckrUnchecked.
  ///
  /// In ja, this message translates to:
  /// **'未確認（まだ調べていない）'**
  String get ckrUnchecked;

  /// No description provided for @ckrKindContent.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの中身がおかしい'**
  String get ckrKindContent;

  /// No description provided for @ckrKindMismatch.
  ///
  /// In ja, this message translates to:
  /// **'JANが品番のJANと違う'**
  String get ckrKindMismatch;

  /// No description provided for @ckrKindCodeDiff.
  ///
  /// In ja, this message translates to:
  /// **'JANの品番がファイルと違う'**
  String get ckrKindCodeDiff;

  /// No description provided for @ckrKindNotFound.
  ///
  /// In ja, this message translates to:
  /// **'品番からもJANからも見つからない'**
  String get ckrKindNotFound;

  /// No description provided for @nnTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品名が見つからなかった行（参考）：{n} 行'**
  String nnTitle(int n);

  /// No description provided for @nnHelp.
  ///
  /// In ja, this message translates to:
  /// **'ファイルに商品名がなく、品番・JANからナレッジ・カタログ・Webでも見つからなかった行です。保存には影響しません。必要なら商品名の欄に入力するか、行の左の「この行を直す → AIでもう一度」で探し直せます（Webは一度調べた品番を自動では繰り返し調べません）。'**
  String get nnHelp;

  /// No description provided for @nnCount.
  ///
  /// In ja, this message translates to:
  /// **'商品名なし'**
  String get nnCount;

  /// No description provided for @ocTitle.
  ///
  /// In ja, this message translates to:
  /// **'発注との見比べ'**
  String get ocTitle;

  /// No description provided for @ocHelp.
  ///
  /// In ja, this message translates to:
  /// **'読み込んだファイルの品番・JANを、発注した商品の品番・JANと見比べました（Webでは調べません）。押すとその行へ移ります。'**
  String get ocHelp;

  /// No description provided for @ocAllSame.
  ///
  /// In ja, this message translates to:
  /// **'発注した商品と、品番・JANがすべて一致しました（{n} 行）'**
  String ocAllSame(int n);

  /// No description provided for @ocCodeDiff.
  ///
  /// In ja, this message translates to:
  /// **'品番が発注と違う：{n} 行'**
  String ocCodeDiff(int n);

  /// No description provided for @ocJanDiff.
  ///
  /// In ja, this message translates to:
  /// **'JANが発注と違う：{n} 行'**
  String ocJanDiff(int n);

  /// No description provided for @ocExtra.
  ///
  /// In ja, this message translates to:
  /// **'この注文にない商品（ファイルにだけある行）：{n} 行'**
  String ocExtra(int n);

  /// No description provided for @ocMissing.
  ///
  /// In ja, this message translates to:
  /// **'この注文の商品で、ファイルに載っていないもの：{n} 行'**
  String ocMissing(int n);

  /// No description provided for @ocOrder.
  ///
  /// In ja, this message translates to:
  /// **'発注'**
  String get ocOrder;

  /// No description provided for @ocFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get ocFile;

  /// No description provided for @ocRowCode.
  ///
  /// In ja, this message translates to:
  /// **'品番が発注と違う（発注 {o} / ファイル {f}）'**
  String ocRowCode(String o, String f);

  /// No description provided for @ocRowJan.
  ///
  /// In ja, this message translates to:
  /// **'JANが発注と違う（発注 {o} / ファイル {f}）'**
  String ocRowJan(String o, String f);

  /// No description provided for @pcAvailNone.
  ///
  /// In ja, this message translates to:
  /// **'未回答'**
  String get pcAvailNone;

  /// No description provided for @ocButton.
  ///
  /// In ja, this message translates to:
  /// **'見比べの結果をExcelで保存'**
  String get ocButton;

  /// No description provided for @ocSheetAll.
  ///
  /// In ja, this message translates to:
  /// **'見比べ'**
  String get ocSheetAll;

  /// No description provided for @ocSheetDiff.
  ///
  /// In ja, this message translates to:
  /// **'違いのある行'**
  String get ocSheetDiff;

  /// No description provided for @ocDiffCount.
  ///
  /// In ja, this message translates to:
  /// **'違いのある行'**
  String get ocDiffCount;

  /// No description provided for @ocColResult.
  ///
  /// In ja, this message translates to:
  /// **'見比べの結果'**
  String get ocColResult;

  /// No description provided for @ocColCodeOrder.
  ///
  /// In ja, this message translates to:
  /// **'品番（発注）'**
  String get ocColCodeOrder;

  /// No description provided for @ocColCodeFile.
  ///
  /// In ja, this message translates to:
  /// **'品番（ファイル）'**
  String get ocColCodeFile;

  /// No description provided for @ocColJanOrder.
  ///
  /// In ja, this message translates to:
  /// **'JAN（発注）'**
  String get ocColJanOrder;

  /// No description provided for @ocColJanFile.
  ///
  /// In ja, this message translates to:
  /// **'JAN（ファイル）'**
  String get ocColJanFile;

  /// No description provided for @ocColDiff.
  ///
  /// In ja, this message translates to:
  /// **'差'**
  String get ocColDiff;

  /// No description provided for @ocSame.
  ///
  /// In ja, this message translates to:
  /// **'一致'**
  String get ocSame;

  /// No description provided for @ocResCode.
  ///
  /// In ja, this message translates to:
  /// **'品番が発注と違う'**
  String get ocResCode;

  /// No description provided for @ocResJan.
  ///
  /// In ja, this message translates to:
  /// **'JANが発注と違う'**
  String get ocResJan;

  /// No description provided for @ocResBoth.
  ///
  /// In ja, this message translates to:
  /// **'品番とJANが発注と違う'**
  String get ocResBoth;

  /// No description provided for @ocResExtra.
  ///
  /// In ja, this message translates to:
  /// **'発注にない商品'**
  String get ocResExtra;

  /// No description provided for @ocResMissing.
  ///
  /// In ja, this message translates to:
  /// **'ファイルになかった（未回答）'**
  String get ocResMissing;

  /// No description provided for @ppButton.
  ///
  /// In ja, this message translates to:
  /// **'最終案（＝正式発注）の提案'**
  String get ppButton;

  /// No description provided for @ppTitle.
  ///
  /// In ja, this message translates to:
  /// **'{no} · 正式発注の提案'**
  String ppTitle(String no);

  /// No description provided for @ppHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の回答から作りました。「あり」は希望数のまま、「一部」は提供可能な数まで、「なし」と「未回答」は取り消し線を引いて下に分けています。数は直せます（0 にすると下へ、下の行に数を入れると上へ移ります）。'**
  String get ppHelp;

  /// No description provided for @ppOrderSection.
  ///
  /// In ja, this message translates to:
  /// **'発注する商品：{n} 行・計 {qty} 個'**
  String ppOrderSection(int n, String qty);

  /// No description provided for @ppCancelSection.
  ///
  /// In ja, this message translates to:
  /// **'発注しない商品（なし・未回答・取り消し）：{n} 行'**
  String ppCancelSection(int n);

  /// No description provided for @ppSave.
  ///
  /// In ja, this message translates to:
  /// **'Excelで保存（仕入先へ送る）'**
  String get ppSave;

  /// No description provided for @ppRecord.
  ///
  /// In ja, this message translates to:
  /// **'正式発注書として登録'**
  String get ppRecord;

  /// No description provided for @ppRecorded.
  ///
  /// In ja, this message translates to:
  /// **'正式発注書として登録しました'**
  String get ppRecorded;

  /// No description provided for @ppNone.
  ///
  /// In ja, this message translates to:
  /// **'発注する商品がありません'**
  String get ppNone;

  /// No description provided for @ppWhyYes.
  ///
  /// In ja, this message translates to:
  /// **'あり'**
  String get ppWhyYes;

  /// No description provided for @ppWhyPartial.
  ///
  /// In ja, this message translates to:
  /// **'一部（提供可能 {a} / 希望 {w}）'**
  String ppWhyPartial(String a, String w);

  /// No description provided for @ppWhyNo.
  ///
  /// In ja, this message translates to:
  /// **'なし'**
  String get ppWhyNo;

  /// No description provided for @ppWhyNone.
  ///
  /// In ja, this message translates to:
  /// **'未回答'**
  String get ppWhyNone;

  /// No description provided for @ppWhyZero.
  ///
  /// In ja, this message translates to:
  /// **'0 に直した'**
  String get ppWhyZero;

  /// No description provided for @ppWhyHand.
  ///
  /// In ja, this message translates to:
  /// **'数を入れた'**
  String get ppWhyHand;

  /// No description provided for @ppColQty.
  ///
  /// In ja, this message translates to:
  /// **'正式発注数'**
  String get ppColQty;

  /// No description provided for @ppColWhy.
  ///
  /// In ja, this message translates to:
  /// **'理由'**
  String get ppColWhy;

  /// No description provided for @ppCancelHeading.
  ///
  /// In ja, this message translates to:
  /// **'発注しない商品（取り消し）'**
  String get ppCancelHeading;

  /// No description provided for @ppSheetNote.
  ///
  /// In ja, this message translates to:
  /// **'一部の商品は提供可能な数で発注します。取り消し線の商品は発注しません。'**
  String get ppSheetNote;

  /// No description provided for @ppOrderedOn.
  ///
  /// In ja, this message translates to:
  /// **'発注日'**
  String get ppOrderedOn;

  /// No description provided for @chButton.
  ///
  /// In ja, this message translates to:
  /// **'正式発注を直す（追加・取り消し）'**
  String get chButton;

  /// No description provided for @chTitle.
  ///
  /// In ja, this message translates to:
  /// **'{no} · 正式発注を直す'**
  String chTitle(String no);

  /// No description provided for @chHelp.
  ///
  /// In ja, this message translates to:
  /// **'数を減らすと、その分がキャンセル（一部キャンセル）になります。0 にすると商品ごとキャンセルになり、取り消し線で下に移ります。数を増やすことも、商品を足すこともできます。納品済みの数より少なくはできません。保存すると、直した正式発注書と、キャンセルがあればキャンセルのお知らせ（どちらも Excel）を出し、案件の書類に残します。'**
  String get chHelp;

  /// No description provided for @chOrderSection.
  ///
  /// In ja, this message translates to:
  /// **'正式発注する商品：{n} 行・計 {qty} 個'**
  String chOrderSection(int n, String qty);

  /// No description provided for @chCancelSection.
  ///
  /// In ja, this message translates to:
  /// **'取り消した商品（キャンセル）：{n} 行'**
  String chCancelSection(int n);

  /// No description provided for @chAdd.
  ///
  /// In ja, this message translates to:
  /// **'商品を追加'**
  String get chAdd;

  /// No description provided for @chNote.
  ///
  /// In ja, this message translates to:
  /// **'キャンセルの理由（任意・例: 納期に間に合わない）'**
  String get chNote;

  /// No description provided for @chSave.
  ///
  /// In ja, this message translates to:
  /// **'変更を保存'**
  String get chSave;

  /// No description provided for @chSaved.
  ///
  /// In ja, this message translates to:
  /// **'正式発注を直しました'**
  String get chSaved;

  /// No description provided for @chErrBelow.
  ///
  /// In ja, this message translates to:
  /// **'{code} は納品済み {n} より少なくできません'**
  String chErrBelow(String code, int n);

  /// No description provided for @chNoChange.
  ///
  /// In ja, this message translates to:
  /// **'変更はありません'**
  String get chNoChange;

  /// No description provided for @chCancelQty.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル {n}'**
  String chCancelQty(String n);

  /// No description provided for @chCancelAll.
  ///
  /// In ja, this message translates to:
  /// **'商品ごとキャンセル'**
  String get chCancelAll;

  /// No description provided for @chUp.
  ///
  /// In ja, this message translates to:
  /// **'増やす +{n}'**
  String chUp(String n);

  /// No description provided for @chAddedRow.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get chAddedRow;

  /// No description provided for @chCancelledBefore.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル済み {n}'**
  String chCancelledBefore(String n);

  /// No description provided for @chColNow.
  ///
  /// In ja, this message translates to:
  /// **'確定数'**
  String get chColNow;

  /// No description provided for @chColDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品済み'**
  String get chColDelivered;

  /// No description provided for @chColNew.
  ///
  /// In ja, this message translates to:
  /// **'正式発注数'**
  String get chColNew;

  /// No description provided for @foButton.
  ///
  /// In ja, this message translates to:
  /// **'最終案のまま正式発注に登録'**
  String get foButton;

  /// No description provided for @foTitle.
  ///
  /// In ja, this message translates to:
  /// **'最終案を正式発注に登録'**
  String get foTitle;

  /// No description provided for @foBody.
  ///
  /// In ja, this message translates to:
  /// **'最終案の数量のまま、正式発注として登録します（{rows} 行・計 {total} 個）。最終案で 0 の商品は発注せず、正式発注書の下側に取り消し線で載せます。正式発注書（Excel）は保存し、この段階の書類として残します。'**
  String foBody(int rows, String total);

  /// No description provided for @foDo.
  ///
  /// In ja, this message translates to:
  /// **'登録する'**
  String get foDo;

  /// No description provided for @foNone.
  ///
  /// In ja, this message translates to:
  /// **'最終案に発注する数量がありません'**
  String get foNone;

  /// No description provided for @foDone.
  ///
  /// In ja, this message translates to:
  /// **'最終案を正式発注として登録しました。正式発注書を保存しました'**
  String get foDone;

  /// No description provided for @foWhyFinal.
  ///
  /// In ja, this message translates to:
  /// **'最終案のとおり'**
  String get foWhyFinal;

  /// No description provided for @foWhyZero.
  ///
  /// In ja, this message translates to:
  /// **'最終案で 0（発注しない）'**
  String get foWhyZero;

  /// No description provided for @pcMailHint.
  ///
  /// In ja, this message translates to:
  /// **'Gmail からダウンロードしたメール（.eml）も読めます。メールの指示を最終案の数量に当てはめます（これがそのまま正式発注になります）。'**
  String get pcMailHint;

  /// No description provided for @pcMailNote.
  ///
  /// In ja, this message translates to:
  /// **'メール: {subject}'**
  String pcMailNote(String subject);

  /// No description provided for @pcMailChanged.
  ///
  /// In ja, this message translates to:
  /// **'メールで指示のあった商品: {count} 件（ほかは予定通り）'**
  String pcMailChanged(int count);

  /// No description provided for @pcMailUnmatched.
  ///
  /// In ja, this message translates to:
  /// **'どの商品にも当てはめられなかった指示（確かめてください）'**
  String get pcMailUnmatched;

  /// No description provided for @pcMailAttachments.
  ///
  /// In ja, this message translates to:
  /// **'読んでいない添付ファイル: {names}'**
  String pcMailAttachments(String names);

  /// No description provided for @pcErrMailEmpty.
  ///
  /// In ja, this message translates to:
  /// **'メールの本文がありません'**
  String get pcErrMailEmpty;

  /// No description provided for @lgTitle.
  ///
  /// In ja, this message translates to:
  /// **'商品台帳（社内確認）'**
  String get lgTitle;

  /// No description provided for @lgHint.
  ///
  /// In ja, this message translates to:
  /// **'発注から出庫まで、商品ごと・仕入先ごとに数を並べ、合わない所と、どこにも行き着いていない商品（抜け落ち）を出します。社外には送らない社内用です。'**
  String get lgHint;

  /// No description provided for @lgSummary.
  ///
  /// In ja, this message translates to:
  /// **'商品 {products} 件のうち完了 {closed} 件・要修正 {red} 行・確認 {yellow} 行'**
  String lgSummary(int products, int closed, int red, int yellow);

  /// No description provided for @lgAllGood.
  ///
  /// In ja, this message translates to:
  /// **'抜け落ち・食い違いはありません'**
  String get lgAllGood;

  /// No description provided for @lgOpen.
  ///
  /// In ja, this message translates to:
  /// **'台帳を開く'**
  String get lgOpen;

  /// No description provided for @lgSaveXlsx.
  ///
  /// In ja, this message translates to:
  /// **'社内確認Excelを保存'**
  String get lgSaveXlsx;

  /// No description provided for @lgOnlyIssues.
  ///
  /// In ja, this message translates to:
  /// **'要確認だけ'**
  String get lgOnlyIssues;

  /// No description provided for @lgColSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get lgColSupplier;

  /// No description provided for @lgColState.
  ///
  /// In ja, this message translates to:
  /// **'状態'**
  String get lgColState;

  /// No description provided for @lgColLevel.
  ///
  /// In ja, this message translates to:
  /// **'判定'**
  String get lgColLevel;

  /// No description provided for @lgColCheck.
  ///
  /// In ja, this message translates to:
  /// **'確認すること'**
  String get lgColCheck;

  /// No description provided for @lgColOwed.
  ///
  /// In ja, this message translates to:
  /// **'未納'**
  String get lgColOwed;

  /// No description provided for @lgColPlanned.
  ///
  /// In ja, this message translates to:
  /// **'パレット（予定）'**
  String get lgColPlanned;

  /// No description provided for @lgLevelRed.
  ///
  /// In ja, this message translates to:
  /// **'要修正'**
  String get lgLevelRed;

  /// No description provided for @lgLevelYellow.
  ///
  /// In ja, this message translates to:
  /// **'確認'**
  String get lgLevelYellow;

  /// No description provided for @lgStAsking.
  ///
  /// In ja, this message translates to:
  /// **'手配中'**
  String get lgStAsking;

  /// No description provided for @lgStWaiting.
  ///
  /// In ja, this message translates to:
  /// **'未納 {n}'**
  String lgStWaiting(String n);

  /// No description provided for @lgStInStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫 {n}（未出庫）'**
  String lgStInStock(String n);

  /// No description provided for @lgStShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み'**
  String get lgStShipped;

  /// No description provided for @lgStCancelled.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get lgStCancelled;

  /// No description provided for @lgStNotOrdered.
  ///
  /// In ja, this message translates to:
  /// **'発注せず'**
  String get lgStNotOrdered;

  /// No description provided for @lgStNowhere.
  ///
  /// In ja, this message translates to:
  /// **'未手配'**
  String get lgStNowhere;

  /// No description provided for @lgIsNotAsked.
  ///
  /// In ja, this message translates to:
  /// **'どの仕入先にも出していません'**
  String get lgIsNotAsked;

  /// No description provided for @lgIsNoAnswer.
  ///
  /// In ja, this message translates to:
  /// **'返信に載っていません（未回答）'**
  String get lgIsNoAnswer;

  /// No description provided for @lgIsShort.
  ///
  /// In ja, this message translates to:
  /// **'正式発注が希望数より {n} 少なく、ほかの仕入先にも出していません'**
  String lgIsShort(String n);

  /// No description provided for @lgIsOfferedNotOrdered.
  ///
  /// In ja, this message translates to:
  /// **'返信では {n} 出せるのに、発注していません'**
  String lgIsOfferedNotOrdered(String n);

  /// No description provided for @lgIsOverDelivered.
  ///
  /// In ja, this message translates to:
  /// **'正式発注より {n} 多く納品されています'**
  String lgIsOverDelivered(String n);

  /// No description provided for @lgIsDeliveredNotOrdered.
  ///
  /// In ja, this message translates to:
  /// **'発注していない商品が {n} 納品されています'**
  String lgIsDeliveredNotOrdered(String n);

  /// No description provided for @lgIsOverShipped.
  ///
  /// In ja, this message translates to:
  /// **'納品より {n} 多く出庫（パレットの予定を含む）しています'**
  String lgIsOverShipped(String n);

  /// No description provided for @lgIsNoPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価がなく、請求書と照合できません'**
  String get lgIsNoPrice;

  /// No description provided for @lgIsJanMismatch.
  ///
  /// In ja, this message translates to:
  /// **'JANが品番のJANと違います'**
  String get lgIsJanMismatch;

  /// No description provided for @lgIsUnconfirmed.
  ///
  /// In ja, this message translates to:
  /// **'品番・JANが未確認のまま保存されています'**
  String get lgIsUnconfirmed;

  /// No description provided for @lgSheetIssues.
  ///
  /// In ja, this message translates to:
  /// **'要確認'**
  String get lgSheetIssues;

  /// No description provided for @lgSheetAll.
  ///
  /// In ja, this message translates to:
  /// **'全明細'**
  String get lgSheetAll;

  /// No description provided for @lgSheetTotals.
  ///
  /// In ja, this message translates to:
  /// **'合計と金額'**
  String get lgSheetTotals;

  /// No description provided for @lgSheetChanges.
  ///
  /// In ja, this message translates to:
  /// **'変更履歴'**
  String get lgSheetChanges;

  /// No description provided for @lgStage.
  ///
  /// In ja, this message translates to:
  /// **'段階'**
  String get lgStage;

  /// No description provided for @lgCount.
  ///
  /// In ja, this message translates to:
  /// **'数量の合計'**
  String get lgCount;

  /// No description provided for @lgOrderedAmount.
  ///
  /// In ja, this message translates to:
  /// **'正式発注の金額（税抜）'**
  String get lgOrderedAmount;

  /// No description provided for @lgUnpriced.
  ///
  /// In ja, this message translates to:
  /// **'単価なしの行'**
  String get lgUnpriced;

  /// No description provided for @lgBilled.
  ///
  /// In ja, this message translates to:
  /// **'請求額'**
  String get lgBilled;

  /// No description provided for @lgBillCheck.
  ///
  /// In ja, this message translates to:
  /// **'請求と発注'**
  String get lgBillCheck;

  /// No description provided for @lgPaid.
  ///
  /// In ja, this message translates to:
  /// **'支払額'**
  String get lgPaid;

  /// No description provided for @lgPaidCheck.
  ///
  /// In ja, this message translates to:
  /// **'支払と請求'**
  String get lgPaidCheck;

  /// No description provided for @lgMatch.
  ///
  /// In ja, this message translates to:
  /// **'一致'**
  String get lgMatch;

  /// No description provided for @lgNoMatch.
  ///
  /// In ja, this message translates to:
  /// **'合わない'**
  String get lgNoMatch;

  /// No description provided for @lgCannot.
  ///
  /// In ja, this message translates to:
  /// **'照合できず'**
  String get lgCannot;

  /// No description provided for @lgFile.
  ///
  /// In ja, this message translates to:
  /// **'商品台帳'**
  String get lgFile;

  /// No description provided for @lgInternalMark.
  ///
  /// In ja, this message translates to:
  /// **'【社内確認】'**
  String get lgInternalMark;

  /// No description provided for @lgChangeAt.
  ///
  /// In ja, this message translates to:
  /// **'日時'**
  String get lgChangeAt;

  /// No description provided for @lgChangeBy.
  ///
  /// In ja, this message translates to:
  /// **'担当'**
  String get lgChangeBy;

  /// No description provided for @lgChangeField.
  ///
  /// In ja, this message translates to:
  /// **'項目'**
  String get lgChangeField;

  /// No description provided for @lgChangeBefore.
  ///
  /// In ja, this message translates to:
  /// **'変更前'**
  String get lgChangeBefore;

  /// No description provided for @lgChangeAfter.
  ///
  /// In ja, this message translates to:
  /// **'変更後'**
  String get lgChangeAfter;

  /// No description provided for @lgColCancelled.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get lgColCancelled;

  /// No description provided for @shcTitle.
  ///
  /// In ja, this message translates to:
  /// **'出荷書類（PL・INV）の社内確認'**
  String get shcTitle;

  /// No description provided for @shcButton.
  ///
  /// In ja, this message translates to:
  /// **'社内確認Excel'**
  String get shcButton;

  /// No description provided for @shcSheet.
  ///
  /// In ja, this message translates to:
  /// **'要確認'**
  String get shcSheet;

  /// No description provided for @shcInvDetail.
  ///
  /// In ja, this message translates to:
  /// **'INVの明細'**
  String get shcInvDetail;

  /// No description provided for @shcPlDetail.
  ///
  /// In ja, this message translates to:
  /// **'PLの明細'**
  String get shcPlDetail;

  /// No description provided for @shcNoEnglish.
  ///
  /// In ja, this message translates to:
  /// **'英語名のない商品が {n} 行あります（INVとPLの品名が空になります）'**
  String shcNoEnglish(int n);

  /// No description provided for @shcNoPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価のない商品が {n} 行あります（INVの金額が出せません）'**
  String shcNoPrice(int n);

  /// No description provided for @shcNoWeight.
  ///
  /// In ja, this message translates to:
  /// **'重さの分からない商品が {n} 行あります'**
  String shcNoWeight(int n);

  /// No description provided for @shcBoxNoSize.
  ///
  /// In ja, this message translates to:
  /// **'サイズ（縦×横×高さ）か重さのない箱が {n} 個あります'**
  String shcBoxNoSize(int n);

  /// No description provided for @shcBoxGap.
  ///
  /// In ja, this message translates to:
  /// **'箱番号が飛んでいます（{nos} がありません）'**
  String shcBoxGap(String nos);

  /// No description provided for @shcNoConsignee.
  ///
  /// In ja, this message translates to:
  /// **'宛先（TO）が入っていません'**
  String get shcNoConsignee;

  /// No description provided for @shcNoTerms.
  ///
  /// In ja, this message translates to:
  /// **'取引条件・輸送方法・積地・揚地のどれかが空です'**
  String get shcNoTerms;

  /// No description provided for @shcTotals.
  ///
  /// In ja, this message translates to:
  /// **'PL・INV の合計: {qty} 個・{boxes} 箱・金額 {amount}'**
  String shcTotals(int qty, int boxes, String amount);

  /// No description provided for @shcAllGood.
  ///
  /// In ja, this message translates to:
  /// **'送る前に直すところはありません'**
  String get shcAllGood;

  /// No description provided for @shcSales.
  ///
  /// In ja, this message translates to:
  /// **'売上高'**
  String get shcSales;

  /// No description provided for @docAudOut.
  ///
  /// In ja, this message translates to:
  /// **'社外用'**
  String get docAudOut;

  /// No description provided for @docAudIn.
  ///
  /// In ja, this message translates to:
  /// **'社内用（送らない）'**
  String get docAudIn;

  /// No description provided for @docAudReceived.
  ///
  /// In ja, this message translates to:
  /// **'受け取り'**
  String get docAudReceived;

  /// No description provided for @nmFromName.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名から: {what}'**
  String nmFromName(String what);

  /// No description provided for @nmOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get nmOrder;

  /// No description provided for @nmAnswer.
  ///
  /// In ja, this message translates to:
  /// **'注文回答'**
  String get nmAnswer;

  /// No description provided for @nmAnswerFix.
  ///
  /// In ja, this message translates to:
  /// **'注文回答の修正'**
  String get nmAnswerFix;

  /// No description provided for @nmDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品明細'**
  String get nmDelivery;

  /// No description provided for @nmBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get nmBill;

  /// No description provided for @nmTransfer.
  ///
  /// In ja, this message translates to:
  /// **'振込受付書'**
  String get nmTransfer;

  /// No description provided for @nmQuote.
  ///
  /// In ja, this message translates to:
  /// **'見積書'**
  String get nmQuote;

  /// No description provided for @nmPl.
  ///
  /// In ja, this message translates to:
  /// **'PL'**
  String get nmPl;

  /// No description provided for @nmInv.
  ///
  /// In ja, this message translates to:
  /// **'INV'**
  String get nmInv;

  /// No description provided for @nmPermit.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書'**
  String get nmPermit;

  /// No description provided for @nmBl.
  ///
  /// In ja, this message translates to:
  /// **'B/L'**
  String get nmBl;

  /// No description provided for @nmVersion.
  ///
  /// In ja, this message translates to:
  /// **'版 {n}'**
  String nmVersion(int n);

  /// No description provided for @nmRefund.
  ///
  /// In ja, this message translates to:
  /// **'{day} の支払いの返金'**
  String nmRefund(String day);

  /// No description provided for @nmRest.
  ///
  /// In ja, this message translates to:
  /// **'残金'**
  String get nmRest;

  /// No description provided for @nmKindOther.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名は「{kind}」です。この段階（{step}）のファイルか確かめてください'**
  String nmKindOther(String kind, String step);

  /// No description provided for @nmPartyOther.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名の相手「{name}」が、この仕入先「{supplier}」と違います'**
  String nmPartyOther(String name, String supplier);

  /// No description provided for @nmOlderVersion.
  ///
  /// In ja, this message translates to:
  /// **'すでに記録した「{file}」と同じか古い版です'**
  String nmOlderVersion(String file);

  /// No description provided for @nmDateOther.
  ///
  /// In ja, this message translates to:
  /// **'注文（{day}）と日付が違います。別の注文のファイルかもしれません'**
  String nmDateOther(String day);

  /// No description provided for @nmSameCase.
  ///
  /// In ja, this message translates to:
  /// **'注文（{day}）と同じ日付・同じ相手です（同じ案件）'**
  String nmSameCase(String day);

  /// No description provided for @nmBillIsTransfer.
  ///
  /// In ja, this message translates to:
  /// **'請求書の欄に振込受付書が選ばれています'**
  String get nmBillIsTransfer;

  /// No description provided for @nmTransferIsBill.
  ///
  /// In ja, this message translates to:
  /// **'振込受付書の欄に請求書が選ばれています'**
  String get nmTransferIsBill;

  /// No description provided for @nmBillAmount.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名の金額 {name} と請求額 {entered} が違います'**
  String nmBillAmount(String name, String entered);

  /// No description provided for @nmPaidAmount.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名の金額 {name} と支払額 {entered} が違います'**
  String nmPaidAmount(String name, String entered);

  /// No description provided for @nmSameDeal.
  ///
  /// In ja, this message translates to:
  /// **'請求書と振込受付書は同じ取引です（金額・相手が一致）'**
  String get nmSameDeal;

  /// No description provided for @nmRestPaid.
  ///
  /// In ja, this message translates to:
  /// **'残金の振込です（請求 {bill}・今回 {paid}）'**
  String nmRestPaid(String bill, String paid);

  /// No description provided for @nmDealOther.
  ///
  /// In ja, this message translates to:
  /// **'請求書と振込受付書の金額が違います（請求 {bill}・振込 {paid}）。まとめての振込や残金なら、その内訳を確かめてください'**
  String nmDealOther(String bill, String paid);

  /// No description provided for @nmRefundNote.
  ///
  /// In ja, this message translates to:
  /// **'返金のファイルです（{what}）'**
  String nmRefundNote(String what);

  /// No description provided for @nmPermitAmount.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書の金額 {permit} が INV の合計 {inv} と違います'**
  String nmPermitAmount(String permit, String inv);

  /// No description provided for @nmPermitLate.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書の日付が INV から {n} 日離れています'**
  String nmPermitLate(int n);

  /// No description provided for @nmPermitOk.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書の金額が INV の合計と一致しています'**
  String get nmPermitOk;

  /// No description provided for @docSameDeal.
  ///
  /// In ja, this message translates to:
  /// **'同じ案件の書類 {n}'**
  String docSameDeal(int n);

  /// No description provided for @docSameDealOnly.
  ///
  /// In ja, this message translates to:
  /// **'同じ案件の書類だけを表示中'**
  String get docSameDealOnly;

  /// No description provided for @docSameDealHelp.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名の日付・金額・相手が同じで、語尾（請求書・振込受付書・PL・INV・輸出許可通知書…）だけが違う書類です'**
  String get docSameDealHelp;

  /// No description provided for @odTitle.
  ///
  /// In ja, this message translates to:
  /// **'この納品明細に入っている注文（注文日ごと）'**
  String get odTitle;

  /// No description provided for @odThis.
  ///
  /// In ja, this message translates to:
  /// **'{day}: {n} 行（この注文）'**
  String odThis(String day, int n);

  /// No description provided for @odOther.
  ///
  /// In ja, this message translates to:
  /// **'{day}: {n} 行（別の注文の分）'**
  String odOther(String day, int n);

  /// No description provided for @odNone.
  ///
  /// In ja, this message translates to:
  /// **'注文日のない行: {n} 行'**
  String odNone(int n);

  /// No description provided for @odHint.
  ///
  /// In ja, this message translates to:
  /// **'行ごとの「注文日」と行備考の注番（「BL 10E」の 10E）で、どの注文の分かを見分けます。別の注文の分は、その注文の納品として記録してください。'**
  String get odHint;

  /// No description provided for @odCode.
  ///
  /// In ja, this message translates to:
  /// **'（注番 {code}）'**
  String odCode(String code);

  /// No description provided for @askTitle.
  ///
  /// In ja, this message translates to:
  /// **'AIに注文を聞く'**
  String get askTitle;

  /// No description provided for @askHint.
  ///
  /// In ja, this message translates to:
  /// **'品番・JAN・品名・仕入先・時期など、わかることだけで聞けます'**
  String get askHint;

  /// No description provided for @askExample.
  ///
  /// In ja, this message translates to:
  /// **'例: 10月に頼んだ ABC-123 はいつ出荷した？／4909999000014 の前回の単価は？／テスト通商のぬいぐるみ、まだ届いていないのは？'**
  String get askExample;

  /// No description provided for @askGo.
  ///
  /// In ja, this message translates to:
  /// **'聞く'**
  String get askGo;

  /// No description provided for @askAsking.
  ///
  /// In ja, this message translates to:
  /// **'注文のデータを探しています…'**
  String get askAsking;

  /// No description provided for @askSearched.
  ///
  /// In ja, this message translates to:
  /// **'探した条件'**
  String get askSearched;

  /// No description provided for @askGoTo.
  ///
  /// In ja, this message translates to:
  /// **'見に行く'**
  String get askGoTo;

  /// No description provided for @askLines.
  ///
  /// In ja, this message translates to:
  /// **'見つかった明細 {n} 件'**
  String askLines(int n);

  /// No description provided for @askLinesShown.
  ///
  /// In ja, this message translates to:
  /// **'上位 {shown} 件を表示（全 {total} 件）'**
  String askLinesShown(int shown, int total);

  /// No description provided for @askPrices.
  ///
  /// In ja, this message translates to:
  /// **'過去の単価'**
  String get askPrices;

  /// No description provided for @askNothing.
  ///
  /// In ja, this message translates to:
  /// **'見つかりませんでした。品番・JAN・品名・時期を変えて聞いてみてください。'**
  String get askNothing;

  /// No description provided for @askNoAi.
  ///
  /// In ja, this message translates to:
  /// **'AIが使えなかったため、質問の語で探した結果だけを表示しています（{reason}）'**
  String askNoAi(String reason);

  /// No description provided for @askAiQuota.
  ///
  /// In ja, this message translates to:
  /// **'AIの無料枠の上限'**
  String get askAiQuota;

  /// No description provided for @askAiNoKey.
  ///
  /// In ja, this message translates to:
  /// **'AIのキーが未設定'**
  String get askAiNoKey;

  /// No description provided for @askWidenDays.
  ///
  /// In ja, this message translates to:
  /// **'その期間には見つからなかったため、日付の条件を外して探しました'**
  String get askWidenDays;

  /// No description provided for @askWidenSupplier.
  ///
  /// In ja, this message translates to:
  /// **'その仕入先では見つからなかったため、仕入先の条件を外して探しました'**
  String get askWidenSupplier;

  /// No description provided for @askWidenCodes.
  ///
  /// In ja, this message translates to:
  /// **'品名の語を品番としても探しました'**
  String get askWidenCodes;

  /// No description provided for @askCodes.
  ///
  /// In ja, this message translates to:
  /// **'品番・JAN'**
  String get askCodes;

  /// No description provided for @askWords.
  ///
  /// In ja, this message translates to:
  /// **'品名の語'**
  String get askWords;

  /// No description provided for @askSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get askSuppliers;

  /// No description provided for @askOrderNos.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get askOrderNos;

  /// No description provided for @askShipNos.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get askShipNos;

  /// No description provided for @askDays.
  ///
  /// In ja, this message translates to:
  /// **'{range}（{on}）'**
  String askDays(String range, String on);

  /// No description provided for @askOnOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文日'**
  String get askOnOrder;

  /// No description provided for @askOnAnswer.
  ///
  /// In ja, this message translates to:
  /// **'返信日'**
  String get askOnAnswer;

  /// No description provided for @askOnConfirm.
  ///
  /// In ja, this message translates to:
  /// **'正式発注日'**
  String get askOnConfirm;

  /// No description provided for @askOnDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品日'**
  String get askOnDelivery;

  /// No description provided for @askOnInvoice.
  ///
  /// In ja, this message translates to:
  /// **'請求・支払日'**
  String get askOnInvoice;

  /// No description provided for @askOnShipment.
  ///
  /// In ja, this message translates to:
  /// **'出荷日'**
  String get askOnShipment;

  /// No description provided for @askOnAny.
  ///
  /// In ja, this message translates to:
  /// **'いずれかの日付'**
  String get askOnAny;

  /// No description provided for @askNums.
  ///
  /// In ja, this message translates to:
  /// **'希望 {wished}・正式 {confirmed}・納品 {delivered}・出荷 {shipped}'**
  String askNums(
      String wished, String confirmed, String delivered, String shipped);

  /// No description provided for @askShipLine.
  ///
  /// In ja, this message translates to:
  /// **'{no} {day} {to} {qty} 個'**
  String askShipLine(String no, String day, String to, String qty);

  /// No description provided for @askPlanned.
  ///
  /// In ja, this message translates to:
  /// **'予定'**
  String get askPlanned;

  /// No description provided for @askNotSent.
  ///
  /// In ja, this message translates to:
  /// **'未発注'**
  String get askNotSent;

  /// No description provided for @askKindOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get askKindOrder;

  /// No description provided for @askKindCase.
  ///
  /// In ja, this message translates to:
  /// **'案件'**
  String get askKindCase;

  /// No description provided for @askKindShipment.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get askKindShipment;

  /// No description provided for @paiPropose.
  ///
  /// In ja, this message translates to:
  /// **'AIでパッキングを提案'**
  String get paiPropose;

  /// No description provided for @paiProposing.
  ///
  /// In ja, this message translates to:
  /// **'AIが過去の出荷・事例・決まりから積み分けを考えています…'**
  String get paiProposing;

  /// No description provided for @paiNothing.
  ///
  /// In ja, this message translates to:
  /// **'まだパレットに積んでいない在庫がありません'**
  String get paiNothing;

  /// No description provided for @paiAskTitle.
  ///
  /// In ja, this message translates to:
  /// **'AIにパッキングを提案してもらう'**
  String get paiAskTitle;

  /// No description provided for @paiAskBody.
  ///
  /// In ja, this message translates to:
  /// **'まだパレットに積んでいない在庫 {n} 品目・{qty} 点を、過去の出荷とパッキングの事例、決まりを参考に積み分けます。'**
  String paiAskBody(int n, String qty);

  /// No description provided for @paiConditions.
  ///
  /// In ja, this message translates to:
  /// **'今回の条件（任意）'**
  String get paiConditions;

  /// No description provided for @paiConditionsHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 1パレット500kgまで・高さ150cmまで・重い物は下・同じ品番はまとめる'**
  String get paiConditionsHint;

  /// No description provided for @paiGo.
  ///
  /// In ja, this message translates to:
  /// **'提案する'**
  String get paiGo;

  /// No description provided for @paiTitle.
  ///
  /// In ja, this message translates to:
  /// **'AIの提案（未確定）'**
  String get paiTitle;

  /// No description provided for @paiSaveHint.
  ///
  /// In ja, this message translates to:
  /// **'このまま、または直して保存すると採用として記録します。直した所はAIが見直し、「覚えたこと」に加えて次の提案に生かします。'**
  String get paiSaveHint;

  /// No description provided for @paiExamples.
  ///
  /// In ja, this message translates to:
  /// **'参考にした事例 {n} 件'**
  String paiExamples(int n);

  /// No description provided for @paiNoExamples.
  ///
  /// In ja, this message translates to:
  /// **'まだ事例がないため、決まりだけで考えました（出荷するたびに事例が増えます）'**
  String get paiNoExamples;

  /// No description provided for @paiRules.
  ///
  /// In ja, this message translates to:
  /// **'決まり v{v}'**
  String paiRules(int v);

  /// No description provided for @paiUndo.
  ///
  /// In ja, this message translates to:
  /// **'提案を取り消す'**
  String get paiUndo;

  /// No description provided for @paiAgain.
  ///
  /// In ja, this message translates to:
  /// **'条件を変えてもう一度'**
  String get paiAgain;

  /// No description provided for @paiAdopted.
  ///
  /// In ja, this message translates to:
  /// **'AIの提案をそのまま採用として記録しました'**
  String get paiAdopted;

  /// No description provided for @paiLearned.
  ///
  /// In ja, this message translates to:
  /// **'直した {n} か所をAIが見直し、次の提案に生かします'**
  String paiLearned(int n);

  /// No description provided for @paiWarnings.
  ///
  /// In ja, this message translates to:
  /// **'確認してください'**
  String get paiWarnings;

  /// No description provided for @paiFailed.
  ///
  /// In ja, this message translates to:
  /// **'AIの提案を作れませんでした: {reason}'**
  String paiFailed(String reason);

  /// No description provided for @paiPallets.
  ///
  /// In ja, this message translates to:
  /// **'パレット {n} 枚に積み分けました'**
  String paiPallets(int n);

  /// No description provided for @upUnpaid.
  ///
  /// In ja, this message translates to:
  /// **'未払い {amount}円（{who}）'**
  String upUnpaid(String amount, String who);

  /// No description provided for @upUnpaidNoAmount.
  ///
  /// In ja, this message translates to:
  /// **'未払いの請求 {n} 件（{who}）'**
  String upUnpaidNoAmount(int n, String who);

  /// No description provided for @upUnrecorded.
  ///
  /// In ja, this message translates to:
  /// **'納品あり・請求と支払が未記録（{who}）'**
  String upUnrecorded(String who);

  /// No description provided for @upOnly.
  ///
  /// In ja, this message translates to:
  /// **'未払い {n} 件'**
  String upOnly(int n);

  /// No description provided for @upOnlyTip.
  ///
  /// In ja, this message translates to:
  /// **'未払いのある注文だけを表示'**
  String get upOnlyTip;

  /// No description provided for @plOffice.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストをONLYOFFICEで開く'**
  String get plOffice;

  /// No description provided for @plNeedLines.
  ///
  /// In ja, this message translates to:
  /// **'パレットに商品を積むと、パッキングリストのダウンロードとONLYOFFICEで開くことができます（「AIでパッキングを提案」も使えます）'**
  String get plNeedLines;

  /// No description provided for @ocWrongFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの {total} 行のうち、この注文の商品と合ったのは {n} 行だけです。別の注文や別の仕入先のファイルを選んでいないか確かめてください。'**
  String ocWrongFile(int n, int total);

  /// No description provided for @trNotOrdered.
  ///
  /// In ja, this message translates to:
  /// **'注文しない（数量0・提供不可）{n} 行'**
  String trNotOrdered(int n);

  /// No description provided for @trDown.
  ///
  /// In ja, this message translates to:
  /// **'希望より減った {n} 行'**
  String trDown(int n);

  /// No description provided for @trUp.
  ///
  /// In ja, this message translates to:
  /// **'希望より増えた・追加 {n} 行'**
  String trUp(int n);

  /// No description provided for @crPickHelp.
  ///
  /// In ja, this message translates to:
  /// **'キャンセルする商品にチェックを入れてください（数は変えられます）'**
  String get crPickHelp;

  /// No description provided for @crPicked.
  ///
  /// In ja, this message translates to:
  /// **'選んだ商品 {n} / {total}'**
  String crPicked(int n, int total);

  /// No description provided for @crPickAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて選ぶ'**
  String get crPickAll;

  /// No description provided for @crPickWhole.
  ///
  /// In ja, this message translates to:
  /// **'全数未納だけ選ぶ'**
  String get crPickWhole;

  /// No description provided for @crPickNone.
  ///
  /// In ja, this message translates to:
  /// **'選択を外す'**
  String get crPickNone;

  /// No description provided for @crSearch.
  ///
  /// In ja, this message translates to:
  /// **'品番・JAN・品名で絞る'**
  String get crSearch;

  /// No description provided for @crCancelPicked.
  ///
  /// In ja, this message translates to:
  /// **'選んだ {n} 件をキャンセル'**
  String crCancelPicked(int n);

  /// No description provided for @rpTitle.
  ///
  /// In ja, this message translates to:
  /// **'最終案の提案'**
  String get rpTitle;

  /// No description provided for @rpShort.
  ///
  /// In ja, this message translates to:
  /// **'{n} 足りない'**
  String rpShort(String n);

  /// No description provided for @rpMore.
  ///
  /// In ja, this message translates to:
  /// **'希望より {n} 多い'**
  String rpMore(String n);

  /// No description provided for @rpJan.
  ///
  /// In ja, this message translates to:
  /// **'JAN の食い違い（{jan} ／ 品番からは {found}）'**
  String rpJan(String jan, String found);

  /// No description provided for @rpCode.
  ///
  /// In ja, this message translates to:
  /// **'品番の食い違い（{code} ／ JANからは {found}）'**
  String rpCode(String code, String found);

  /// No description provided for @rpAdded.
  ///
  /// In ja, this message translates to:
  /// **'返信で増えた商品（発注になかった）'**
  String get rpAdded;

  /// No description provided for @rpSecAll.
  ///
  /// In ja, this message translates to:
  /// **'■ 提供可能（全数）'**
  String get rpSecAll;

  /// No description provided for @rpSecShort.
  ///
  /// In ja, this message translates to:
  /// **'■ 一部のみ（数量が足りない）'**
  String get rpSecShort;

  /// No description provided for @rpSecNo.
  ///
  /// In ja, this message translates to:
  /// **'■ 提供不可（取り消し線。まとめて削除できます）'**
  String get rpSecNo;

  /// No description provided for @rpSecNone.
  ///
  /// In ja, this message translates to:
  /// **'■ 未回答（取り消し線）'**
  String get rpSecNone;

  /// No description provided for @rpSummary.
  ///
  /// In ja, this message translates to:
  /// **'提供可能 {all} 品目・一部のみ {short} 品目・提供不可 {no} 品目・未回答 {none} 品目'**
  String rpSummary(int all, int short, int no, int none);

  /// No description provided for @rpSheetNote.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の返信で提供可能な数をすべて受け入れた案です。黄色は希望より少ない数、赤は読み取り・照合で食い違ったところ、取り消し線は提供不可・未回答（下の行はまとめて削除できます）。'**
  String get rpSheetNote;

  /// No description provided for @rpColQty.
  ///
  /// In ja, this message translates to:
  /// **'最終案（提案）'**
  String get rpColQty;

  /// No description provided for @rpColNotes.
  ///
  /// In ja, this message translates to:
  /// **'食い違い・メモ'**
  String get rpColNotes;

  /// No description provided for @rpCardTitle.
  ///
  /// In ja, this message translates to:
  /// **'最終案の提案（提供可能をすべて受け入れる）'**
  String get rpCardTitle;

  /// No description provided for @rpCardHelp.
  ///
  /// In ja, this message translates to:
  /// **'表の最終案に、提供可能な数をすべて入れました（提供不可・未回答は 0）。このまま記録するか、直してから記録してください。'**
  String get rpCardHelp;

  /// No description provided for @rpCountAll.
  ///
  /// In ja, this message translates to:
  /// **'提供可能（全数）{n}'**
  String rpCountAll(int n);

  /// No description provided for @rpCountShort.
  ///
  /// In ja, this message translates to:
  /// **'一部のみ（不足）{n}'**
  String rpCountShort(int n);

  /// No description provided for @rpCountNo.
  ///
  /// In ja, this message translates to:
  /// **'提供不可 {n}'**
  String rpCountNo(int n);

  /// No description provided for @rpCountNone.
  ///
  /// In ja, this message translates to:
  /// **'未回答 {n}'**
  String rpCountNone(int n);

  /// No description provided for @rpOdd.
  ///
  /// In ja, this message translates to:
  /// **'読み取り・照合の食い違い {n} 件'**
  String rpOdd(int n);

  /// No description provided for @rpDownload.
  ///
  /// In ja, this message translates to:
  /// **'提案をダウンロード（Excel）'**
  String get rpDownload;

  /// No description provided for @rpOffice.
  ///
  /// In ja, this message translates to:
  /// **'提案をONLYOFFICEで開く'**
  String get rpOffice;

  /// No description provided for @rpAccept.
  ///
  /// In ja, this message translates to:
  /// **'提供可能をすべて受け入れる（AI提案）'**
  String get rpAccept;

  /// No description provided for @ivChooseAndRead.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選ぶ（AIが読み取り）'**
  String get ivChooseAndRead;

  /// No description provided for @ivReadAgain.
  ///
  /// In ja, this message translates to:
  /// **'読み直す'**
  String get ivReadAgain;

  /// No description provided for @ivAutoRead.
  ///
  /// In ja, this message translates to:
  /// **'請求書のファイルを選ぶと、AIが請求書番号・金額・日付・単価を読み取って入れます。違っていれば手で直してください。'**
  String get ivAutoRead;

  /// No description provided for @ivByAi.
  ///
  /// In ja, this message translates to:
  /// **'AIが読み取り（違えば直す）'**
  String get ivByAi;

  /// No description provided for @ivPaymentRead.
  ///
  /// In ja, this message translates to:
  /// **'振込控えを読み取りました（支払金額・支払日）。違っていれば直してください。'**
  String get ivPaymentRead;

  /// No description provided for @ivPayLater.
  ///
  /// In ja, this message translates to:
  /// **'支払いは後で（請求だけ記録）'**
  String get ivPayLater;

  /// No description provided for @ivPayLaterHelp.
  ///
  /// In ja, this message translates to:
  /// **'注文一覧では「未払い」として赤く表示されます。払ったら、ここで支払いを記録してください。'**
  String get ivPayLaterHelp;

  /// No description provided for @dropHere.
  ///
  /// In ja, this message translates to:
  /// **'ここにドロップして読み込む'**
  String get dropHere;

  /// No description provided for @dropBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書をここにドロップ'**
  String get dropBill;

  /// No description provided for @dropSlip.
  ///
  /// In ja, this message translates to:
  /// **'振込控えをここにドロップ'**
  String get dropSlip;

  /// No description provided for @dropHint.
  ///
  /// In ja, this message translates to:
  /// **'ファイルはボタンで選ぶほか、フォルダからこの枠へドラッグ＆ドロップでも入れられます。'**
  String get dropHint;

  /// No description provided for @unRule.
  ///
  /// In ja, this message translates to:
  /// **'残りがいつ届くかは分かりません。注文日から {days} 日を、社内で仕入先に確認する目安日にしています。過ぎると赤になります。'**
  String unRule(int days);

  /// No description provided for @unWaiting.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない（次の入荷日は未定）'**
  String get unWaiting;

  /// No description provided for @unPast.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない（目安日を過ぎました。仕入先に確認）'**
  String get unPast;

  /// No description provided for @unCancelPast.
  ///
  /// In ja, this message translates to:
  /// **'未納品をキャンセル'**
  String get unCancelPast;

  /// No description provided for @unCancelEarly.
  ///
  /// In ja, this message translates to:
  /// **'目安日前にキャンセル'**
  String get unCancelEarly;

  /// No description provided for @unPickPast.
  ///
  /// In ja, this message translates to:
  /// **'目安日を過ぎても届いていない商品をすべて選んでいます。仕入先が送ると答えた商品は外してください。'**
  String get unPickPast;

  /// No description provided for @unPickEarly.
  ///
  /// In ja, this message translates to:
  /// **'まだ目安日の前で、残りがあとから届くかもしれません。今キャンセルする商品だけ選んでください。'**
  String get unPickEarly;

  /// No description provided for @dpTitle.
  ///
  /// In ja, this message translates to:
  /// **'納品照合リスト'**
  String get dpTitle;

  /// No description provided for @dpFull.
  ///
  /// In ja, this message translates to:
  /// **'全数届いた'**
  String get dpFull;

  /// No description provided for @dpMore.
  ///
  /// In ja, this message translates to:
  /// **'残りより多い'**
  String get dpMore;

  /// No description provided for @dpSheetNote.
  ///
  /// In ja, this message translates to:
  /// **'正式発注からこれまでの納品を引いた、まだ届いていない商品の一覧です（届く日の予告ではありません）。納品書と照らし合わせ、今回の納品数を書き込んでください。黄色はまだ届いていない商品、赤は確認の目安日を過ぎても届いていない商品です。'**
  String get dpSheetNote;

  /// No description provided for @dpColLeft.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない数'**
  String get dpColLeft;

  /// No description provided for @dpColNow.
  ///
  /// In ja, this message translates to:
  /// **'今回の納品'**
  String get dpColNow;

  /// No description provided for @dpColState.
  ///
  /// In ja, this message translates to:
  /// **'状態'**
  String get dpColState;

  /// No description provided for @dpHead.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない {n} 品目・{qty} 点（正式発注 − これまでの納品）'**
  String dpHead(int n, String qty);

  /// No description provided for @dpSave.
  ///
  /// In ja, this message translates to:
  /// **'納品照合リストを保存（Excel）'**
  String get dpSave;

  /// No description provided for @dpHelp.
  ///
  /// In ja, this message translates to:
  /// **'納品書が来たら、ファイルを読み込むか今回の数を入れてください。届いた商品と、まだ届いていない商品に分けます。'**
  String get dpHelp;

  /// No description provided for @dpHelpRead.
  ///
  /// In ja, this message translates to:
  /// **'納品書と、まだ届いていない数の照合'**
  String get dpHelpRead;

  /// No description provided for @dpCountFull.
  ///
  /// In ja, this message translates to:
  /// **'全数 {n}'**
  String dpCountFull(int n);

  /// No description provided for @dpCountPart.
  ///
  /// In ja, this message translates to:
  /// **'一部 {n}'**
  String dpCountPart(int n);

  /// No description provided for @dpCountNone.
  ///
  /// In ja, this message translates to:
  /// **'今回なし {n}'**
  String dpCountNone(int n);

  /// No description provided for @dpCountMore.
  ///
  /// In ja, this message translates to:
  /// **'残りより多い {n}'**
  String dpCountMore(int n);

  /// No description provided for @dpRestWaiting.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない {n} 品目を残します。次の入荷日は未定です。{due} を過ぎても届かなければ、赤で知らせます。'**
  String dpRestWaiting(int n, String due);

  /// No description provided for @dpRestPast.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない {n} 品目は、確認の目安日を過ぎています。仕入先に確認してください。'**
  String dpRestPast(int n);

  /// No description provided for @dpLeftNow.
  ///
  /// In ja, this message translates to:
  /// **'残り {left}・今回 {now}・まだ {rest}'**
  String dpLeftNow(String left, String now, String rest);

  /// No description provided for @grpNow.
  ///
  /// In ja, this message translates to:
  /// **'いまの状況'**
  String get grpNow;

  /// No description provided for @grpCheck.
  ///
  /// In ja, this message translates to:
  /// **'確認（社内用）'**
  String get grpCheck;

  /// No description provided for @grpContent.
  ///
  /// In ja, this message translates to:
  /// **'注文の内容'**
  String get grpContent;

  /// No description provided for @grpShipDocs.
  ///
  /// In ja, this message translates to:
  /// **'出荷・書類・記録'**
  String get grpShipDocs;

  /// No description provided for @navFoldHint.
  ///
  /// In ja, this message translates to:
  /// **'押すと畳む・開く'**
  String get navFoldHint;

  /// No description provided for @askFilterTitle.
  ///
  /// In ja, this message translates to:
  /// **'品番・注文日で絞り込む'**
  String get askFilterTitle;

  /// No description provided for @askCodesField.
  ///
  /// In ja, this message translates to:
  /// **'品番（いくつでも。スペース・カンマ区切り）'**
  String get askCodesField;

  /// No description provided for @askFrom.
  ///
  /// In ja, this message translates to:
  /// **'注文日 から'**
  String get askFrom;

  /// No description provided for @askTo.
  ///
  /// In ja, this message translates to:
  /// **'注文日 まで'**
  String get askTo;

  /// No description provided for @askAnyDay.
  ///
  /// In ja, this message translates to:
  /// **'指定なし'**
  String get askAnyDay;

  /// No description provided for @askClearFilter.
  ///
  /// In ja, this message translates to:
  /// **'絞り込みを外す'**
  String get askClearFilter;

  /// No description provided for @askFilterHelp.
  ///
  /// In ja, this message translates to:
  /// **'質問を書かなくても探せます。品番と注文日は外さずに探し、見つかった明細から注文を開けます。'**
  String get askFilterHelp;

  /// No description provided for @askXlsx.
  ///
  /// In ja, this message translates to:
  /// **'明細をExcelで保存'**
  String get askXlsx;

  /// No description provided for @askXlsxName.
  ///
  /// In ja, this message translates to:
  /// **'注文の明細'**
  String get askXlsxName;

  /// No description provided for @askColOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get askColOrder;

  /// No description provided for @askColCase.
  ///
  /// In ja, this message translates to:
  /// **'案件'**
  String get askColCase;

  /// No description provided for @askColSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get askColSupplier;

  /// No description provided for @askColCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get askColCode;

  /// No description provided for @askColName.
  ///
  /// In ja, this message translates to:
  /// **'品名'**
  String get askColName;

  /// No description provided for @askColWished.
  ///
  /// In ja, this message translates to:
  /// **'希望'**
  String get askColWished;

  /// No description provided for @askColConfirmed.
  ///
  /// In ja, this message translates to:
  /// **'正式'**
  String get askColConfirmed;

  /// No description provided for @askColDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品'**
  String get askColDelivered;

  /// No description provided for @askColShipped.
  ///
  /// In ja, this message translates to:
  /// **'出荷'**
  String get askColShipped;

  /// No description provided for @askColPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get askColPrice;

  /// No description provided for @askColShips.
  ///
  /// In ja, this message translates to:
  /// **'出荷の記録'**
  String get askColShips;

  /// No description provided for @alDays.
  ///
  /// In ja, this message translates to:
  /// **'{n}日'**
  String alDays(int n);

  /// No description provided for @alMore.
  ///
  /// In ja, this message translates to:
  /// **'ほか {n} 件を表示'**
  String alMore(int n);

  /// No description provided for @askTitleTrial.
  ///
  /// In ja, this message translates to:
  /// **'AIに注文を聞く（試験中・システム管理者のみ）'**
  String get askTitleTrial;

  /// No description provided for @askFindTitle.
  ///
  /// In ja, this message translates to:
  /// **'注文を探す（品番・注文日）'**
  String get askFindTitle;

  /// No description provided for @askFind.
  ///
  /// In ja, this message translates to:
  /// **'探す'**
  String get askFind;

  /// No description provided for @askFindHelp.
  ///
  /// In ja, this message translates to:
  /// **'品番・注文日・状態（手配中・未納・納品済み・在庫・出庫済み）で注文の明細を探します。見つかった行を押すとその注文を開けます。'**
  String get askFindHelp;

  /// No description provided for @trUnanswered.
  ///
  /// In ja, this message translates to:
  /// **'未回答（仕入先の返事なし）{n} 行'**
  String trUnanswered(int n);

  /// No description provided for @trZeroTag.
  ///
  /// In ja, this message translates to:
  /// **'0・注文しない'**
  String get trZeroTag;

  /// No description provided for @trGoNext.
  ///
  /// In ja, this message translates to:
  /// **'押すと次の行へ移ります'**
  String get trGoNext;

  /// No description provided for @askState.
  ///
  /// In ja, this message translates to:
  /// **'状態:'**
  String get askState;

  /// No description provided for @askStateAny.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get askStateAny;

  /// No description provided for @askStateAsking.
  ///
  /// In ja, this message translates to:
  /// **'手配中（正式発注前）'**
  String get askStateAsking;

  /// No description provided for @askStateOwed.
  ///
  /// In ja, this message translates to:
  /// **'未納（まだ届いていない）'**
  String get askStateOwed;

  /// No description provided for @askStateDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品済み'**
  String get askStateDelivered;

  /// No description provided for @askStateStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫（未出庫）'**
  String get askStateStock;

  /// No description provided for @askStateShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫済み'**
  String get askStateShipped;

  /// No description provided for @paiPanelTitle.
  ///
  /// In ja, this message translates to:
  /// **'AIでパレットに振り分ける'**
  String get paiPanelTitle;

  /// No description provided for @paiProposeTop.
  ///
  /// In ja, this message translates to:
  /// **'AIに振り分けを提案してもらう'**
  String get paiProposeTop;

  /// No description provided for @paiToSort.
  ///
  /// In ja, this message translates to:
  /// **'まだパレットに積んでいない {n} 品目・合計 {qty} 個を、過去の出荷・事例・決まりからAIがパレットに振り分けます（品目が多いと1〜2分かかります）。'**
  String paiToSort(int n, String qty);

  /// No description provided for @paiBusyFor.
  ///
  /// In ja, this message translates to:
  /// **'AIが {n} 品目を振り分けています… {s} 秒'**
  String paiBusyFor(int n, int s);

  /// No description provided for @paiBusyHint.
  ///
  /// In ja, this message translates to:
  /// **'この画面のまま待ってください。終わると、ここにパレットごとの振り分けが出ます。'**
  String get paiBusyHint;

  /// No description provided for @paiPalletSum.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品目・{qty} 個'**
  String paiPalletSum(int n, String qty);

  /// No description provided for @paiShowList.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリストを見る（直す）'**
  String get paiShowList;

  /// No description provided for @cbSettingsTitle.
  ///
  /// In ja, this message translates to:
  /// **'パレット・梱包の設定'**
  String get cbSettingsTitle;

  /// No description provided for @cbSettingsSaved.
  ///
  /// In ja, this message translates to:
  /// **'パレット・梱包の設定を保存しました'**
  String get cbSettingsSaved;

  /// No description provided for @cbMaxHeight.
  ///
  /// In ja, this message translates to:
  /// **'パレットの高さの上限（パレット込み）'**
  String get cbMaxHeight;

  /// No description provided for @cbMaxHeightHelp.
  ///
  /// In ja, this message translates to:
  /// **'AIはこの高さを超えないように振り分けます。超えたパレットは自動で分けます。'**
  String get cbMaxHeightHelp;

  /// No description provided for @cbMaxKg.
  ///
  /// In ja, this message translates to:
  /// **'1パレットの重さの上限'**
  String get cbMaxKg;

  /// No description provided for @cbPalletKg.
  ///
  /// In ja, this message translates to:
  /// **'パレット自体の重さ'**
  String get cbPalletKg;

  /// No description provided for @cbWrapKg.
  ///
  /// In ja, this message translates to:
  /// **'ラップ・バンドなど（1パレット）'**
  String get cbWrapKg;

  /// No description provided for @cbPackingKg.
  ///
  /// In ja, this message translates to:
  /// **'梱包材の標準（1箱、必要な商品だけ）'**
  String get cbPackingKg;

  /// No description provided for @cbPackingKgHelp.
  ///
  /// In ja, this message translates to:
  /// **'箱の情報で「＋」を押すと、この値を梱包材に入れます。'**
  String get cbPackingKgHelp;

  /// No description provided for @cbBoard.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールの重さ（1m²あたり）'**
  String get cbBoard;

  /// No description provided for @cbBoardHelp.
  ///
  /// In ja, this message translates to:
  /// **'ダンボールだけの重さを入れていない箱は、箱のサイズとこの値から見積もります（48×27×23cmで約0.5kg）。'**
  String get cbBoardHelp;

  /// No description provided for @cbSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get cbSave;

  /// No description provided for @cbSaved.
  ///
  /// In ja, this message translates to:
  /// **'箱の情報を {n} 件保存しました'**
  String cbSaved(int n);

  /// No description provided for @cbTitle.
  ///
  /// In ja, this message translates to:
  /// **'箱の情報（入数・サイズ・ダンボール・梱包材）'**
  String get cbTitle;

  /// No description provided for @cbHelp.
  ///
  /// In ja, this message translates to:
  /// **'1箱の重さ = 商品の重さ（ナレッジ）× 入数 ＋ ダンボールだけの重さ ＋ 梱包材（必要な商品だけ）。ダンボールが空欄ならサイズから見積もります。入れた値は次から使われ、カタログ・Webの値より優先されます。'**
  String get cbHelp;

  /// No description provided for @cbCount.
  ///
  /// In ja, this message translates to:
  /// **'箱の分かっている商品 {known} / {total}'**
  String cbCount(int known, int total);

  /// No description provided for @cbOnlyMissing.
  ///
  /// In ja, this message translates to:
  /// **'足りない商品だけ（{n}）'**
  String cbOnlyMissing(int n);

  /// No description provided for @cbProduct.
  ///
  /// In ja, this message translates to:
  /// **'品番・品名'**
  String get cbProduct;

  /// No description provided for @cbPcs.
  ///
  /// In ja, this message translates to:
  /// **'入数'**
  String get cbPcs;

  /// No description provided for @cbSize.
  ///
  /// In ja, this message translates to:
  /// **'箱のサイズ（cm）'**
  String get cbSize;

  /// No description provided for @cbTare.
  ///
  /// In ja, this message translates to:
  /// **'ダンボール（kg）'**
  String get cbTare;

  /// No description provided for @cbPacking.
  ///
  /// In ja, this message translates to:
  /// **'梱包材（kg）'**
  String get cbPacking;

  /// No description provided for @cbCartonKg.
  ///
  /// In ja, this message translates to:
  /// **'1箱の重さ'**
  String get cbCartonKg;

  /// No description provided for @cbFrom.
  ///
  /// In ja, this message translates to:
  /// **'出どころ'**
  String get cbFrom;

  /// No description provided for @cbFromNone.
  ///
  /// In ja, this message translates to:
  /// **'分からない'**
  String get cbFromNone;

  /// No description provided for @cbFromMeasured.
  ///
  /// In ja, this message translates to:
  /// **'入力済み'**
  String get cbFromMeasured;

  /// No description provided for @cbFromWeb.
  ///
  /// In ja, this message translates to:
  /// **'カタログ・Web'**
  String get cbFromWeb;

  /// No description provided for @cbFromPl.
  ///
  /// In ja, this message translates to:
  /// **'過去のPL'**
  String get cbFromPl;

  /// No description provided for @cbFromFamily.
  ///
  /// In ja, this message translates to:
  /// **'同じシリーズ'**
  String get cbFromFamily;

  /// No description provided for @cbEstimate.
  ///
  /// In ja, this message translates to:
  /// **'推定{v}'**
  String cbEstimate(String v);

  /// No description provided for @cbPackingStd.
  ///
  /// In ja, this message translates to:
  /// **'標準の梱包材（{v}kg）を入れる'**
  String cbPackingStd(String v);

  /// No description provided for @paiSettings.
  ///
  /// In ja, this message translates to:
  /// **'パレット・梱包の設定'**
  String get paiSettings;

  /// No description provided for @paiCartons.
  ///
  /// In ja, this message translates to:
  /// **'箱の情報（入数・サイズ・ダンボール）'**
  String get paiCartons;

  /// No description provided for @paiPlan.
  ///
  /// In ja, this message translates to:
  /// **'合計 約 {m3} m³・{kg} kg → パレット {n} 枚以上（高さ {h} cm まで）'**
  String paiPlan(String m3, String kg, int n, int h);

  /// No description provided for @paiPlanKnown.
  ///
  /// In ja, this message translates to:
  /// **'箱の分かっている商品 {known} 件・標準的な箱で見積もった商品 {unknown} 件'**
  String paiPlanKnown(int known, int unknown);

  /// No description provided for @paiPalletFig.
  ///
  /// In ja, this message translates to:
  /// **'箱 約{c}・高さ 約{h} cm'**
  String paiPalletFig(int c, int h);

  /// No description provided for @cbAiLookup.
  ///
  /// In ja, this message translates to:
  /// **'足りない分をAIで調べる（{n} 件）'**
  String cbAiLookup(int n);

  /// No description provided for @cbAiFound.
  ///
  /// In ja, this message translates to:
  /// **'AIが {n} 件の外箱を見つけました（{of} 件を調べました）'**
  String cbAiFound(int n, int of);

  /// No description provided for @cbFromEstimate.
  ///
  /// In ja, this message translates to:
  /// **'AIの見積もり'**
  String get cbFromEstimate;

  /// No description provided for @cbAiResult.
  ///
  /// In ja, this message translates to:
  /// **'外箱: Webで {n} 件見つかり、{e} 件はAIが見積もりました（{of} 件を調べました）'**
  String cbAiResult(int n, int e, int of);

  /// No description provided for @paiCartonAuto.
  ///
  /// In ja, this message translates to:
  /// **'外箱が分からない商品 {n} 件を調べています（Web → 見つからなければAIの見積もり）'**
  String paiCartonAuto(int n);

  /// No description provided for @paiCartonAutoDone.
  ///
  /// In ja, this message translates to:
  /// **'外箱: Webで {n} 件・AIの見積もり {e} 件を入れました（「外箱」で確かめて直せます）'**
  String paiCartonAutoDone(int n, int e);

  /// No description provided for @rvNav.
  ///
  /// In ja, this message translates to:
  /// **'入荷（納品書）'**
  String get rvNav;

  /// No description provided for @rvNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の納品書を入れ、各行がどの注文の分かを割り当てる（まとめ納品にも対応）'**
  String get rvNavHelp;

  /// No description provided for @rvTitle.
  ///
  /// In ja, this message translates to:
  /// **'入荷（仕入先の納品書）'**
  String get rvTitle;

  /// No description provided for @rvHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先が複数の注文をまとめて納品しても、納品書の各行がどの注文の分かを割り当てます。識別コードか注文日が書いてあれば確定、なければ未納の注文から目星（黄色）をつけます。目星はあとで確かめて「このまま確定」か「別の注文へ」。過剰・注文外（赤）はどの注文にも入れずに止めます。'**
  String get rvHelp;

  /// No description provided for @rvNew.
  ///
  /// In ja, this message translates to:
  /// **'納品書を入れる'**
  String get rvNew;

  /// No description provided for @rvNone.
  ///
  /// In ja, this message translates to:
  /// **'まだ入荷の記録はありません'**
  String get rvNone;

  /// No description provided for @rvSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get rvSupplier;

  /// No description provided for @rvReceivedOn.
  ///
  /// In ja, this message translates to:
  /// **'入荷日'**
  String get rvReceivedOn;

  /// No description provided for @rvDocNo.
  ///
  /// In ja, this message translates to:
  /// **'納品書番号'**
  String get rvDocNo;

  /// No description provided for @rvPickFile.
  ///
  /// In ja, this message translates to:
  /// **'納品書を選ぶ（Excel・PDF・画像）'**
  String get rvPickFile;

  /// No description provided for @rvPickFirst.
  ///
  /// In ja, this message translates to:
  /// **'先に仕入先を選んでください'**
  String get rvPickFirst;

  /// No description provided for @rvColProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品'**
  String get rvColProduct;

  /// No description provided for @rvColQty.
  ///
  /// In ja, this message translates to:
  /// **'数量'**
  String get rvColQty;

  /// No description provided for @rvColOrderDate.
  ///
  /// In ja, this message translates to:
  /// **'注文日（書類）'**
  String get rvColOrderDate;

  /// No description provided for @rvColWhere.
  ///
  /// In ja, this message translates to:
  /// **'どの注文の分か'**
  String get rvColWhere;

  /// No description provided for @rvSure.
  ///
  /// In ja, this message translates to:
  /// **'確定'**
  String get rvSure;

  /// No description provided for @rvGuess.
  ///
  /// In ja, this message translates to:
  /// **'目星'**
  String get rvGuess;

  /// No description provided for @rvBasisClassCode.
  ///
  /// In ja, this message translates to:
  /// **'識別コード'**
  String get rvBasisClassCode;

  /// No description provided for @rvBasisOrderDate.
  ///
  /// In ja, this message translates to:
  /// **'注文日'**
  String get rvBasisOrderDate;

  /// No description provided for @rvBasisOnlyOne.
  ///
  /// In ja, this message translates to:
  /// **'待っている注文は1つだけ'**
  String get rvBasisOnlyOne;

  /// No description provided for @rvBasisExactQty.
  ///
  /// In ja, this message translates to:
  /// **'数量が未納と一致'**
  String get rvBasisExactQty;

  /// No description provided for @rvBasisFifo.
  ///
  /// In ja, this message translates to:
  /// **'古い注文から'**
  String get rvBasisFifo;

  /// No description provided for @rvBasisManual.
  ///
  /// In ja, this message translates to:
  /// **'人が決めた'**
  String get rvBasisManual;

  /// No description provided for @rvExtra.
  ///
  /// In ja, this message translates to:
  /// **'過剰 {n}（注文より多い）'**
  String rvExtra(int n);

  /// No description provided for @rvUnknown.
  ///
  /// In ja, this message translates to:
  /// **'注文外 {n}（どの注文にもない）'**
  String rvUnknown(int n);

  /// No description provided for @rvNoteClass.
  ///
  /// In ja, this message translates to:
  /// **'書類の識別コードに合う注文がありません'**
  String get rvNoteClass;

  /// No description provided for @rvNoteDate.
  ///
  /// In ja, this message translates to:
  /// **'書類の注文日に合う注文がありません'**
  String get rvNoteDate;

  /// No description provided for @rvReplan.
  ///
  /// In ja, this message translates to:
  /// **'割り当て直す'**
  String get rvReplan;

  /// No description provided for @rvSave.
  ///
  /// In ja, this message translates to:
  /// **'入荷を記録'**
  String get rvSave;

  /// No description provided for @rvSaved.
  ///
  /// In ja, this message translates to:
  /// **'{no} を記録しました'**
  String rvSaved(String no);

  /// No description provided for @rvSummary.
  ///
  /// In ja, this message translates to:
  /// **'{lines} 行・{qty} 個（目星 {unsure}・過剰/注文外 {over}）'**
  String rvSummary(int lines, int qty, int unsure, int over);

  /// No description provided for @rvCases.
  ///
  /// In ja, this message translates to:
  /// **'注文 {n} 件'**
  String rvCases(int n);

  /// No description provided for @rvOrderChip.
  ///
  /// In ja, this message translates to:
  /// **'{no}（{date} 注文）'**
  String rvOrderChip(String no, String date);

  /// No description provided for @rvCompare.
  ///
  /// In ja, this message translates to:
  /// **'要望 {wished}・返信 {available}・最終案 {reply}・届いた分 {delivered}・残り {left}'**
  String rvCompare(String wished, String available, String reply,
      String delivered, String left);

  /// No description provided for @rvThis.
  ///
  /// In ja, this message translates to:
  /// **'今回 {n}'**
  String rvThis(int n);

  /// No description provided for @rvConfirmGuess.
  ///
  /// In ja, this message translates to:
  /// **'このまま確定'**
  String get rvConfirmGuess;

  /// No description provided for @rvMove.
  ///
  /// In ja, this message translates to:
  /// **'別の注文へ'**
  String get rvMove;

  /// No description provided for @rvAssign.
  ///
  /// In ja, this message translates to:
  /// **'注文に入れる'**
  String get rvAssign;

  /// No description provided for @rvMoveTitle.
  ///
  /// In ja, this message translates to:
  /// **'どの注文の分にしますか'**
  String get rvMoveTitle;

  /// No description provided for @rvMoveNone.
  ///
  /// In ja, this message translates to:
  /// **'この商品を待っている注文はありません'**
  String get rvMoveNone;

  /// No description provided for @rvUnsureShort.
  ///
  /// In ja, this message translates to:
  /// **'目星 {n}'**
  String rvUnsureShort(int n);

  /// No description provided for @rvOwedLeft.
  ///
  /// In ja, this message translates to:
  /// **'残り {n}'**
  String rvOwedLeft(int n);

  /// No description provided for @odayFromName.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名の日付から'**
  String get odayFromName;

  /// No description provided for @odayFromFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの中の日付から（ファイル名に日付なし）'**
  String get odayFromFile;

  /// No description provided for @odayFromMade.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの作成日から（名前にも中にも日付なし）'**
  String get odayFromMade;

  /// No description provided for @odayFromUpload.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを上げた日（日付が見つからない）'**
  String get odayFromUpload;

  /// No description provided for @blNav.
  ///
  /// In ja, this message translates to:
  /// **'請求書（仕入先）'**
  String get blNav;

  /// No description provided for @blNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書を記録し、どの注文の分かを割り当てて、届いた数・単価・請求額を照らし合わせる。支払いもここで。'**
  String get blNavHelp;

  /// No description provided for @blTitle.
  ///
  /// In ja, this message translates to:
  /// **'請求書（仕入先ごと）'**
  String get blTitle;

  /// No description provided for @blHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書は複数の注文をまとめて請求してくることがあります。請求書を読み込むと、各行がどの注文の分かを割り当てます（識別コード・注文日・1つだけの注文は確定、それ以外は届いていてまだ請求されていない注文、古い注文の順で目星）。請求書は納品には数えません。請求額は注文ごとに商品の金額で按分され、各注文の「請求・支払」と未払いに出ます。'**
  String get blHelp;

  /// No description provided for @blNew.
  ///
  /// In ja, this message translates to:
  /// **'請求書を記録'**
  String get blNew;

  /// No description provided for @blNone.
  ///
  /// In ja, this message translates to:
  /// **'請求書はまだありません'**
  String get blNone;

  /// No description provided for @blDocDate.
  ///
  /// In ja, this message translates to:
  /// **'請求日'**
  String get blDocDate;

  /// No description provided for @blDocNo.
  ///
  /// In ja, this message translates to:
  /// **'請求書番号'**
  String get blDocNo;

  /// No description provided for @blAmount.
  ///
  /// In ja, this message translates to:
  /// **'請求額（税込）'**
  String get blAmount;

  /// No description provided for @blDueOn.
  ///
  /// In ja, this message translates to:
  /// **'支払期日'**
  String get blDueOn;

  /// No description provided for @blPickFile.
  ///
  /// In ja, this message translates to:
  /// **'請求書のファイルを選ぶ'**
  String get blPickFile;

  /// No description provided for @blColPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get blColPrice;

  /// No description provided for @blLinesValue.
  ///
  /// In ja, this message translates to:
  /// **'明細の合計 {v}'**
  String blLinesValue(String v);

  /// No description provided for @blTaxExact.
  ///
  /// In ja, this message translates to:
  /// **'請求額＝明細の合計'**
  String get blTaxExact;

  /// No description provided for @blTax10.
  ///
  /// In ja, this message translates to:
  /// **'請求額＝明細の合計＋消費税10%'**
  String get blTax10;

  /// No description provided for @blTax8.
  ///
  /// In ja, this message translates to:
  /// **'請求額＝明細の合計＋消費税8%'**
  String get blTax8;

  /// No description provided for @blTaxOff.
  ///
  /// In ja, this message translates to:
  /// **'請求額が明細の合計と合いません（明細 {v}）'**
  String blTaxOff(String v);

  /// No description provided for @blBeforeGoods.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない分の請求（届いた {d}・請求 {b}）'**
  String blBeforeGoods(String d, String b);

  /// No description provided for @blOverOrdered.
  ///
  /// In ja, this message translates to:
  /// **'正式発注より多い請求（正式 {o}・請求 {b}）'**
  String blOverOrdered(String o, String b);

  /// No description provided for @blPriceDiffers.
  ///
  /// In ja, this message translates to:
  /// **'注文の単価 {p} と違います'**
  String blPriceDiffers(String p);

  /// No description provided for @blCompare.
  ///
  /// In ja, this message translates to:
  /// **'正式 {o}・届いた {d}・請求済み {b}'**
  String blCompare(String o, String d, String b);

  /// No description provided for @blSave.
  ///
  /// In ja, this message translates to:
  /// **'請求書を保存'**
  String get blSave;

  /// No description provided for @blSaved.
  ///
  /// In ja, this message translates to:
  /// **'請求書 {no} を保存しました'**
  String blSaved(String no);

  /// No description provided for @blUnpaid.
  ///
  /// In ja, this message translates to:
  /// **'未払い'**
  String get blUnpaid;

  /// No description provided for @blPaid.
  ///
  /// In ja, this message translates to:
  /// **'支払済み {date}'**
  String blPaid(String date);

  /// No description provided for @blShares.
  ///
  /// In ja, this message translates to:
  /// **'注文ごとの按分'**
  String get blShares;

  /// No description provided for @blPay.
  ///
  /// In ja, this message translates to:
  /// **'支払いを記録'**
  String get blPay;

  /// No description provided for @blPayOn.
  ///
  /// In ja, this message translates to:
  /// **'支払日'**
  String get blPayOn;

  /// No description provided for @blPayAmount.
  ///
  /// In ja, this message translates to:
  /// **'支払額'**
  String get blPayAmount;

  /// No description provided for @blPayFile.
  ///
  /// In ja, this message translates to:
  /// **'振込控えを選ぶ'**
  String get blPayFile;

  /// No description provided for @blPayOff.
  ///
  /// In ja, this message translates to:
  /// **'支払いを外す'**
  String get blPayOff;

  /// No description provided for @blPayRule.
  ///
  /// In ja, this message translates to:
  /// **'一つの請求に一つの支払い。分けて払ったときは合計を入れてください。'**
  String get blPayRule;

  /// No description provided for @blPayShort.
  ///
  /// In ja, this message translates to:
  /// **'支払額が請求額より {v} 少ない'**
  String blPayShort(String v);

  /// No description provided for @blUnbilledTitle.
  ///
  /// In ja, this message translates to:
  /// **'届いていてまだ請求されていない商品（{n} 件）'**
  String blUnbilledTitle(int n);

  /// No description provided for @blUnbilledRow.
  ///
  /// In ja, this message translates to:
  /// **'{order}  {code}  届いた {d}・請求済み {b}'**
  String blUnbilledRow(String order, String code, String d, String b);

  /// No description provided for @blFromBill.
  ///
  /// In ja, this message translates to:
  /// **'この請求は仕入先の請求書 {no} から按分されています。直すときは請求書の画面で直してください。'**
  String blFromBill(String no);

  /// No description provided for @blOpenBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書を開く'**
  String get blOpenBill;

  /// No description provided for @blManyOrders.
  ///
  /// In ja, this message translates to:
  /// **'複数の注文をまとめた請求書は「請求書（仕入先）」から記録すると、注文ごとに割り当てて按分します。'**
  String get blManyOrders;

  /// No description provided for @blPickTitle.
  ///
  /// In ja, this message translates to:
  /// **'どの注文の分か選ぶ'**
  String get blPickTitle;

  /// No description provided for @blPickNone.
  ///
  /// In ja, this message translates to:
  /// **'この商品でまだ請求されていない注文はありません'**
  String get blPickNone;

  /// No description provided for @blOwed.
  ///
  /// In ja, this message translates to:
  /// **'請求できる残り {n}'**
  String blOwed(String n);

  /// No description provided for @blFreight.
  ///
  /// In ja, this message translates to:
  /// **'運賃・送料'**
  String get blFreight;

  /// No description provided for @blCarry.
  ///
  /// In ja, this message translates to:
  /// **'前回からの繰越'**
  String get blCarry;

  /// No description provided for @blUnpriced.
  ///
  /// In ja, this message translates to:
  /// **'単価のない行 {n} 行は合計に入れていません'**
  String blUnpriced(int n);

  /// No description provided for @blUnitPieces.
  ///
  /// In ja, this message translates to:
  /// **'個'**
  String get blUnitPieces;

  /// No description provided for @blUnitCases.
  ///
  /// In ja, this message translates to:
  /// **'ケース（入数 {n}）'**
  String blUnitCases(int n);

  /// No description provided for @blCasesAuto.
  ///
  /// In ja, this message translates to:
  /// **'個数では注文と合わないため、ケースで数えました（{n} ケース）'**
  String blCasesAuto(String n);

  /// No description provided for @blFreeItem.
  ///
  /// In ja, this message translates to:
  /// **'無償の品（注文にない）'**
  String get blFreeItem;

  /// No description provided for @blAlsoReceipt.
  ///
  /// In ja, this message translates to:
  /// **'この書類で入荷（納品）も記録する'**
  String get blAlsoReceipt;

  /// No description provided for @blAlsoReceiptHelp.
  ///
  /// In ja, this message translates to:
  /// **'請求書兼納品明細のとき。届いた数も注文に入ります。'**
  String get blAlsoReceiptHelp;

  /// No description provided for @blAlsoReceiptSaved.
  ///
  /// In ja, this message translates to:
  /// **'入荷 {no} も記録しました'**
  String blAlsoReceiptSaved(String no);

  /// No description provided for @blPayRest.
  ///
  /// In ja, this message translates to:
  /// **'前回の支払い {prev} に今回の {now} を足しました（残金）'**
  String blPayRest(String prev, String now);

  /// No description provided for @blPaySplit.
  ///
  /// In ja, this message translates to:
  /// **'振込金額 {total} はこの請求書より多いため、下で選んだ請求書にも分けて記録します'**
  String blPaySplit(String total);

  /// No description provided for @blPayWith.
  ///
  /// In ja, this message translates to:
  /// **'{no}（{amount}）も同じ振込で払った'**
  String blPayWith(String no, String amount);

  /// No description provided for @blFromText.
  ///
  /// In ja, this message translates to:
  /// **'振込控えの文字から読み取りました（AIは使っていません）'**
  String get blFromText;

  /// No description provided for @rvBasisOrderCode.
  ///
  /// In ja, this message translates to:
  /// **'注番'**
  String get rvBasisOrderCode;

  /// No description provided for @rvBasisNearDate.
  ///
  /// In ja, this message translates to:
  /// **'注文日が近い'**
  String get rvBasisNearDate;

  /// No description provided for @rvNoteOrderCode.
  ///
  /// In ja, this message translates to:
  /// **'書類の注番に合う注文がありません'**
  String get rvNoteOrderCode;

  /// No description provided for @rvNoteNear.
  ///
  /// In ja, this message translates to:
  /// **'注文日が {n} 日ずれた注文に当てました'**
  String rvNoteNear(int n);

  /// No description provided for @rvOrderCode.
  ///
  /// In ja, this message translates to:
  /// **'注番 {code}'**
  String rvOrderCode(String code);

  /// No description provided for @pcOrderCode.
  ///
  /// In ja, this message translates to:
  /// **'注番（仕入先の注文番号）'**
  String get pcOrderCode;

  /// No description provided for @pcOrderCodeHelp.
  ///
  /// In ja, this message translates to:
  /// **'10E など。納品書・請求書の注番でこの注文に当てます。空なら注文回答の件名【10E】や入荷から覚えます。'**
  String get pcOrderCodeHelp;

  /// No description provided for @dblTitle.
  ///
  /// In ja, this message translates to:
  /// **'二重払いの資料'**
  String get dblTitle;

  /// No description provided for @dblSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'{supplier}　{day} の請求 {amount} を 2 回払った'**
  String dblSubtitle(String supplier, String day, String amount);

  /// No description provided for @dblFooter.
  ///
  /// In ja, this message translates to:
  /// **'二重払いの資料 — {supplier} {amount}'**
  String dblFooter(String supplier, String amount);

  /// No description provided for @dblTwiceAmount.
  ///
  /// In ja, this message translates to:
  /// **'二重に払った額'**
  String get dblTwiceAmount;

  /// No description provided for @dblNow.
  ///
  /// In ja, this message translates to:
  /// **'いまの状態'**
  String get dblNow;

  /// No description provided for @dblStateRefunded.
  ///
  /// In ja, this message translates to:
  /// **'{day} に返金を受けた → 差し引き 0（解決）'**
  String dblStateRefunded(String day);

  /// No description provided for @dblStateTwice.
  ///
  /// In ja, this message translates to:
  /// **'返金はまだ（返金 {refunded} / {amount}）'**
  String dblStateTwice(String refunded, String amount);

  /// No description provided for @dblSeeEvidence.
  ///
  /// In ja, this message translates to:
  /// **'エビデンス {n} を見てください'**
  String dblSeeEvidence(String n);

  /// No description provided for @dblWhat.
  ///
  /// In ja, this message translates to:
  /// **'何が起きたか'**
  String get dblWhat;

  /// No description provided for @dblWhat1.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書 {amount} を {paidOn} に払った。'**
  String dblWhat1(String day, String amount, String paidOn);

  /// No description provided for @dblWhat2.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書では、その支払いがまだ入っておらず、{carry} が繰越として請求額 {amount} に入っていた。'**
  String dblWhat2(String day, String carry, String amount);

  /// No description provided for @dblWhat3.
  ///
  /// In ja, this message translates to:
  /// **'{paidOn} に {paid} を払ったため、繰越の {twice} を 2 回払った（本当に払うのは今回の {goods} だけ）。'**
  String dblWhat3(String paidOn, String paid, String twice, String goods);

  /// No description provided for @dblWhat4.
  ///
  /// In ja, this message translates to:
  /// **'{day} の仕入先の請求書で {amount}（払いすぎ）になった。'**
  String dblWhat4(String day, String amount);

  /// No description provided for @dblWhat5.
  ///
  /// In ja, this message translates to:
  /// **'{day} に {amount} の返金を受けた。'**
  String dblWhat5(String day, String amount);

  /// No description provided for @dblCalc.
  ///
  /// In ja, this message translates to:
  /// **'計算'**
  String get dblCalc;

  /// No description provided for @dblCalcPaid.
  ///
  /// In ja, this message translates to:
  /// **'払った合計'**
  String get dblCalcPaid;

  /// No description provided for @dblCalcBilled.
  ///
  /// In ja, this message translates to:
  /// **'本当の請求の合計'**
  String get dblCalcBilled;

  /// No description provided for @dblCalcOver.
  ///
  /// In ja, this message translates to:
  /// **'払いすぎ'**
  String get dblCalcOver;

  /// No description provided for @dblCalcRefund.
  ///
  /// In ja, this message translates to:
  /// **'返金'**
  String get dblCalcRefund;

  /// No description provided for @dblCalcLeft.
  ///
  /// In ja, this message translates to:
  /// **'残り'**
  String get dblCalcLeft;

  /// No description provided for @dblLegend.
  ///
  /// In ja, this message translates to:
  /// **'色の見方'**
  String get dblLegend;

  /// No description provided for @dblLegendRed.
  ///
  /// In ja, this message translates to:
  /// **'赤: 二重に払った額に関わるところ'**
  String get dblLegendRed;

  /// No description provided for @dblLegendBlue.
  ///
  /// In ja, this message translates to:
  /// **'青: 2 つ目の請求とその仕入'**
  String get dblLegendBlue;

  /// No description provided for @dblLegendYellow.
  ///
  /// In ja, this message translates to:
  /// **'黄: 日付・受取人・手続済（いつ・だれに）'**
  String get dblLegendYellow;

  /// No description provided for @dblLegendName.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名も同じ色で枠を付けています。'**
  String get dblLegendName;

  /// No description provided for @dblFlow.
  ///
  /// In ja, this message translates to:
  /// **'流れ'**
  String get dblFlow;

  /// No description provided for @dblFlowHelp.
  ///
  /// In ja, this message translates to:
  /// **'左から順に。番号はエビデンスの番号です。'**
  String get dblFlowHelp;

  /// No description provided for @dblFlowBill1.
  ///
  /// In ja, this message translates to:
  /// **'請求書が来た'**
  String get dblFlowBill1;

  /// No description provided for @dblFlowPay1.
  ///
  /// In ja, this message translates to:
  /// **'1 回目の支払い'**
  String get dblFlowPay1;

  /// No description provided for @dblFlowBill2.
  ///
  /// In ja, this message translates to:
  /// **'請求書が来た。前の支払いが入っておらず、繰越 {carry} ＋ 今回 {goods}'**
  String dblFlowBill2(String carry, String goods);

  /// No description provided for @dblFlowPay2.
  ///
  /// In ja, this message translates to:
  /// **'請求額どおりに支払い → 繰越の {twice} を 2 回目として払った'**
  String dblFlowPay2(String twice);

  /// No description provided for @dblFlowOver.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書で払いすぎ'**
  String get dblFlowOver;

  /// No description provided for @dblFlowRefund.
  ///
  /// In ja, this message translates to:
  /// **'仕入先から返金'**
  String get dblFlowRefund;

  /// No description provided for @dblEvidence.
  ///
  /// In ja, this message translates to:
  /// **'エビデンス {n}'**
  String dblEvidence(String n);

  /// No description provided for @dblWhere.
  ///
  /// In ja, this message translates to:
  /// **'どこで二重になったか'**
  String get dblWhere;

  /// No description provided for @dblWhere1.
  ///
  /// In ja, this message translates to:
  /// **'2 つ目の請求書（{evidence}）は前の支払いがまだ入っておらず、払った額が繰越に残っていた。'**
  String dblWhere1(String evidence);

  /// No description provided for @dblWhere2.
  ///
  /// In ja, this message translates to:
  /// **'支払うときに「繰越の分はもう払った」と気付けば、{day} の請求書は今回の {goods} だけ払えばよかった。'**
  String dblWhere2(String day, String goods);

  /// No description provided for @dblNoFile.
  ///
  /// In ja, this message translates to:
  /// **'書類のファイルがありません'**
  String get dblNoFile;

  /// No description provided for @dblEvBill.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書（{amount}）'**
  String dblEvBill(String day, String amount);

  /// No description provided for @dblEvBillCarry.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書（{amount} … 繰越を含む）'**
  String dblEvBillCarry(String day, String amount);

  /// No description provided for @dblEvPay1.
  ///
  /// In ja, this message translates to:
  /// **'{day} の振込（{amount} … 1 回目の支払い）'**
  String dblEvPay1(String day, String amount);

  /// No description provided for @dblEvPay2.
  ///
  /// In ja, this message translates to:
  /// **'{day} の振込（{amount} … 繰越ごと払った）'**
  String dblEvPay2(String day, String amount);

  /// No description provided for @dblEvOver.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書（{amount} … 払いすぎ）'**
  String dblEvOver(String day, String amount);

  /// No description provided for @dblEvRefund.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書（返金を受けて）'**
  String dblEvRefund(String day);

  /// No description provided for @dblFileName.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名'**
  String get dblFileName;

  /// No description provided for @dblNoImage.
  ///
  /// In ja, this message translates to:
  /// **'この形式の書類は画像にできません'**
  String get dblNoImage;

  /// No description provided for @dblLook.
  ///
  /// In ja, this message translates to:
  /// **'見るところ'**
  String get dblLook;

  /// No description provided for @dblOnPage.
  ///
  /// In ja, this message translates to:
  /// **'（{n} ページ目）'**
  String dblOnPage(String n);

  /// No description provided for @dblNoBoxes.
  ///
  /// In ja, this message translates to:
  /// **'書かれた場所が分からないため、枠は付けていません。読み取った値:'**
  String get dblNoBoxes;

  /// No description provided for @dblFPayDay.
  ///
  /// In ja, this message translates to:
  /// **'指定日 {day}'**
  String dblFPayDay(String day);

  /// No description provided for @dblFDocDate.
  ///
  /// In ja, this message translates to:
  /// **'請求日 {day}'**
  String dblFDocDate(String day);

  /// No description provided for @dblFPayee.
  ///
  /// In ja, this message translates to:
  /// **'受取人（仕入先）'**
  String get dblFPayee;

  /// No description provided for @dblFStatus.
  ///
  /// In ja, this message translates to:
  /// **'手続状況（手続済）'**
  String get dblFStatus;

  /// No description provided for @dblFSent.
  ///
  /// In ja, this message translates to:
  /// **'振込金額 {v}'**
  String dblFSent(String v);

  /// No description provided for @dblNoteOnce.
  ///
  /// In ja, this message translates to:
  /// **'1 回目'**
  String get dblNoteOnce;

  /// No description provided for @dblNoteTwice.
  ///
  /// In ja, this message translates to:
  /// **'うち {amount} は {day} に払い済み → 2 回目'**
  String dblNoteTwice(String amount, String day);

  /// No description provided for @dblFAmount.
  ///
  /// In ja, this message translates to:
  /// **'請求額 {v}'**
  String dblFAmount(String v);

  /// No description provided for @dblNoteFirstPaid.
  ///
  /// In ja, this message translates to:
  /// **'{day} に全額払った {evidence}'**
  String dblNoteFirstPaid(String day, String evidence);

  /// No description provided for @dblNoteCarryPlus.
  ///
  /// In ja, this message translates to:
  /// **'繰越 {carry} ＋ 今回 {goods}'**
  String dblNoteCarryPlus(String carry, String goods);

  /// No description provided for @dblNoteOver.
  ///
  /// In ja, this message translates to:
  /// **'払いすぎ'**
  String get dblNoteOver;

  /// No description provided for @dblNoteLeft.
  ///
  /// In ja, this message translates to:
  /// **'差し引き'**
  String get dblNoteLeft;

  /// No description provided for @dblFPrev.
  ///
  /// In ja, this message translates to:
  /// **'前月御請求額 {v}'**
  String dblFPrev(String v);

  /// No description provided for @dblNoteBillOf.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求'**
  String dblNoteBillOf(String day);

  /// No description provided for @dblFReceived.
  ///
  /// In ja, this message translates to:
  /// **'御入金額 {v}'**
  String dblFReceived(String v);

  /// No description provided for @dblNoteNotIn.
  ///
  /// In ja, this message translates to:
  /// **'前の支払いがまだ入っていない'**
  String get dblNoteNotIn;

  /// No description provided for @dblNoteSum.
  ///
  /// In ja, this message translates to:
  /// **'払った額の合計'**
  String get dblNoteSum;

  /// No description provided for @dblNoteRefund.
  ///
  /// In ja, this message translates to:
  /// **'仕入先からの返金'**
  String get dblNoteRefund;

  /// No description provided for @dblFCarry.
  ///
  /// In ja, this message translates to:
  /// **'繰越金額 {v}'**
  String dblFCarry(String v);

  /// No description provided for @dblNoteStillCarried.
  ///
  /// In ja, this message translates to:
  /// **'払った分が残ったまま'**
  String get dblNoteStillCarried;

  /// No description provided for @dblFPurchase.
  ///
  /// In ja, this message translates to:
  /// **'今回の仕入 {v}'**
  String dblFPurchase(String v);

  /// No description provided for @dblFTax.
  ///
  /// In ja, this message translates to:
  /// **'消費税 {v}'**
  String dblFTax(String v);

  /// No description provided for @dblFPayment.
  ///
  /// In ja, this message translates to:
  /// **'入金 {v}'**
  String dblFPayment(String v);

  /// No description provided for @dblCardTwice.
  ///
  /// In ja, this message translates to:
  /// **'二重払い {amount}（{day} の請求を 2 回払いました）'**
  String dblCardTwice(String amount, String day);

  /// No description provided for @dblCardWarn.
  ///
  /// In ja, this message translates to:
  /// **'繰越 {carry} は {day} の請求書で支払済みです。今回払うのは {toPay} です'**
  String dblCardWarn(String carry, String day, String toPay);

  /// No description provided for @dblCardRefunded.
  ///
  /// In ja, this message translates to:
  /// **'二重払い {amount} は {day} に返金を受けました'**
  String dblCardRefunded(String amount, String day);

  /// No description provided for @dblCardRefunding.
  ///
  /// In ja, this message translates to:
  /// **'返金 {refunded} / {amount}'**
  String dblCardRefunding(String refunded, String amount);

  /// No description provided for @dblMake.
  ///
  /// In ja, this message translates to:
  /// **'資料を作る'**
  String get dblMake;

  /// No description provided for @dblMaking.
  ///
  /// In ja, this message translates to:
  /// **'資料を作っています…'**
  String get dblMaking;

  /// No description provided for @dblListTitle.
  ///
  /// In ja, this message translates to:
  /// **'二重払い'**
  String get dblListTitle;

  /// No description provided for @dblPayNote.
  ///
  /// In ja, this message translates to:
  /// **'繰越 {already} は支払済みなので、{toPay} にしました'**
  String dblPayNote(String already, String toPay);

  /// No description provided for @blNoPayNeeded.
  ///
  /// In ja, this message translates to:
  /// **'支払いはいりません'**
  String get blNoPayNeeded;

  /// No description provided for @blOverPaid.
  ///
  /// In ja, this message translates to:
  /// **'払いすぎ {v}（仕入先から返してもらう額）'**
  String blOverPaid(String v);

  /// No description provided for @aikTitle.
  ///
  /// In ja, this message translates to:
  /// **'AI（Gemini）のキー'**
  String get aikTitle;

  /// No description provided for @aikHelp.
  ///
  /// In ja, this message translates to:
  /// **'キーはサーバーで暗号化して保管し、登録したあとは名前と末尾4文字だけを表示します。費用の上限は Google AI Studio の「費用の上限」で決めます。この欄はシステム管理者だけが使えます。'**
  String get aikHelp;

  /// No description provided for @aikAdd.
  ///
  /// In ja, this message translates to:
  /// **'キーを登録'**
  String get aikAdd;

  /// No description provided for @aikReadingNow.
  ///
  /// In ja, this message translates to:
  /// **'読み取りに使うキー: {name}'**
  String aikReadingNow(String name);

  /// No description provided for @aikLookupNow.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量の調べものに使うキー: {name}'**
  String aikLookupNow(String name);

  /// No description provided for @aikServerKey.
  ///
  /// In ja, this message translates to:
  /// **'サーバーのキー（GEMINI_API_KEY）'**
  String get aikServerKey;

  /// No description provided for @aikSameAsReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取りと同じキー'**
  String get aikSameAsReading;

  /// No description provided for @aikBackToServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーのキーに戻す'**
  String get aikBackToServer;

  /// No description provided for @aikLookupSame.
  ///
  /// In ja, this message translates to:
  /// **'読み取りと同じにする'**
  String get aikLookupSame;

  /// No description provided for @aikNone.
  ///
  /// In ja, this message translates to:
  /// **'キーはまだ登録されていません'**
  String get aikNone;

  /// No description provided for @aikInReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取りに使用中'**
  String get aikInReading;

  /// No description provided for @aikInLookup.
  ///
  /// In ja, this message translates to:
  /// **'調べものに使用中'**
  String get aikInLookup;

  /// No description provided for @aikTierFree.
  ///
  /// In ja, this message translates to:
  /// **'無料枠'**
  String get aikTierFree;

  /// No description provided for @aikTierPaid.
  ///
  /// In ja, this message translates to:
  /// **'有料'**
  String get aikTierPaid;

  /// No description provided for @aikTierUnknown.
  ///
  /// In ja, this message translates to:
  /// **'区分不明'**
  String get aikTierUnknown;

  /// No description provided for @aikModel.
  ///
  /// In ja, this message translates to:
  /// **'モデル: {model}'**
  String aikModel(String model);

  /// No description provided for @aikLast.
  ///
  /// In ja, this message translates to:
  /// **'最後の呼び出し {at}: {result}'**
  String aikLast(String at, String result);

  /// No description provided for @aikLastOk.
  ///
  /// In ja, this message translates to:
  /// **'成功'**
  String get aikLastOk;

  /// No description provided for @aikErrQuota.
  ///
  /// In ja, this message translates to:
  /// **'上限・回数切れ'**
  String get aikErrQuota;

  /// No description provided for @aikErrAuth.
  ///
  /// In ja, this message translates to:
  /// **'キーが無効（認証エラー）'**
  String get aikErrAuth;

  /// No description provided for @aikErrOverload.
  ///
  /// In ja, this message translates to:
  /// **'混雑中'**
  String get aikErrOverload;

  /// No description provided for @aikErrNetwork.
  ///
  /// In ja, this message translates to:
  /// **'通信エラー'**
  String get aikErrNetwork;

  /// No description provided for @aikErrNoKey.
  ///
  /// In ja, this message translates to:
  /// **'キーがない'**
  String get aikErrNoKey;

  /// No description provided for @aikErrOther.
  ///
  /// In ja, this message translates to:
  /// **'エラー'**
  String get aikErrOther;

  /// No description provided for @aikDay.
  ///
  /// In ja, this message translates to:
  /// **'24時間: {calls} 回（失敗 {failed} 回）'**
  String aikDay(String calls, String failed);

  /// No description provided for @aikPing.
  ///
  /// In ja, this message translates to:
  /// **'接続テスト'**
  String get aikPing;

  /// No description provided for @aikPingOk.
  ///
  /// In ja, this message translates to:
  /// **'接続できました（{model}・{ms} ミリ秒）'**
  String aikPingOk(String model, String ms);

  /// No description provided for @aikPingNg.
  ///
  /// In ja, this message translates to:
  /// **'接続できません: {reason}'**
  String aikPingNg(String reason);

  /// No description provided for @aikUseReading.
  ///
  /// In ja, this message translates to:
  /// **'読み取りに使う'**
  String get aikUseReading;

  /// No description provided for @aikUseLookup.
  ///
  /// In ja, this message translates to:
  /// **'調べものに使う'**
  String get aikUseLookup;

  /// No description provided for @aikEdit.
  ///
  /// In ja, this message translates to:
  /// **'編集'**
  String get aikEdit;

  /// No description provided for @aikRetire.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get aikRetire;

  /// No description provided for @aikRetireAsk.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を削除しますか？サーバーに保管したキーも消え、元に戻せません。使用中なら、読み取りはサーバーのキーに、調べものは読み取りのキーに戻ります。'**
  String aikRetireAsk(String name);

  /// No description provided for @aikAddTitle.
  ///
  /// In ja, this message translates to:
  /// **'キーを登録'**
  String get aikAddTitle;

  /// No description provided for @aikEditTitle.
  ///
  /// In ja, this message translates to:
  /// **'キーを編集'**
  String get aikEditTitle;

  /// No description provided for @aikFLabel.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get aikFLabel;

  /// No description provided for @aikFKey.
  ///
  /// In ja, this message translates to:
  /// **'API キー'**
  String get aikFKey;

  /// No description provided for @aikFNewKey.
  ///
  /// In ja, this message translates to:
  /// **'新しいキー（替えるときだけ）'**
  String get aikFNewKey;

  /// No description provided for @aikFTier.
  ///
  /// In ja, this message translates to:
  /// **'区分'**
  String get aikFTier;

  /// No description provided for @aikFModel.
  ///
  /// In ja, this message translates to:
  /// **'モデル（空欄なら通常のモデル）'**
  String get aikFModel;

  /// No description provided for @aikFNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ'**
  String get aikFNote;

  /// No description provided for @aikFPurpose.
  ///
  /// In ja, this message translates to:
  /// **'用途'**
  String get aikFPurpose;

  /// No description provided for @aikPurposeReading.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの読み取り'**
  String get aikPurposeReading;

  /// No description provided for @aikPurposeLookup.
  ///
  /// In ja, this message translates to:
  /// **'サイズ・重量の調べもの'**
  String get aikPurposeLookup;

  /// No description provided for @aikFUse.
  ///
  /// In ja, this message translates to:
  /// **'すぐこの用途に使う'**
  String get aikFUse;

  /// No description provided for @aikNeedLabel.
  ///
  /// In ja, this message translates to:
  /// **'名前を入れてください'**
  String get aikNeedLabel;

  /// No description provided for @aikBadKey.
  ///
  /// In ja, this message translates to:
  /// **'API キーの形ではありません（20文字以上・空白なし）'**
  String get aikBadKey;

  /// No description provided for @aikKeyNote.
  ///
  /// In ja, this message translates to:
  /// **'キーは保存したあと表示されません。チャットやメールには貼らないでください。'**
  String get aikKeyNote;

  /// No description provided for @aikSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get aikSave;

  /// No description provided for @aikCancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get aikCancel;

  /// No description provided for @aikSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get aikSaved;

  /// No description provided for @aikSwitched.
  ///
  /// In ja, this message translates to:
  /// **'切り替えました'**
  String get aikSwitched;

  /// No description provided for @aikRetired.
  ///
  /// In ja, this message translates to:
  /// **'削除しました'**
  String get aikRetired;

  /// No description provided for @aikLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'キーを読み込めませんでした: {message}'**
  String aikLoadFailed(String message);

  /// No description provided for @aikSpareNow.
  ///
  /// In ja, this message translates to:
  /// **'予備のキー：{name}'**
  String aikSpareNow(String name);

  /// No description provided for @aikNoSpare.
  ///
  /// In ja, this message translates to:
  /// **'なし'**
  String get aikNoSpare;

  /// No description provided for @aikSpareHelp.
  ///
  /// In ja, this message translates to:
  /// **'使っているキーがエラー・上限・無効で動かないときは、予備のキーで同じ処理をすぐにやり直します。10分たつと元のキーをまた試します。接続テストは予備を使いません。'**
  String get aikSpareHelp;

  /// No description provided for @aikIsSpare.
  ///
  /// In ja, this message translates to:
  /// **'予備'**
  String get aikIsSpare;

  /// No description provided for @aikMakeSpare.
  ///
  /// In ja, this message translates to:
  /// **'予備にする'**
  String get aikMakeSpare;

  /// No description provided for @aikUnspare.
  ///
  /// In ja, this message translates to:
  /// **'予備をやめる'**
  String get aikUnspare;

  /// No description provided for @aikTripped.
  ///
  /// In ja, this message translates to:
  /// **'エラー・上限中（10分）'**
  String get aikTripped;

  /// No description provided for @aikSpareInUse.
  ///
  /// In ja, this message translates to:
  /// **'{name} がエラー・上限のため、いまは予備の {spare} を使っています'**
  String aikSpareInUse(String name, String spare);

  /// No description provided for @aikSpareSet.
  ///
  /// In ja, this message translates to:
  /// **'予備のキーを変えました'**
  String get aikSpareSet;

  /// No description provided for @dblFMemo.
  ///
  /// In ja, this message translates to:
  /// **'手書きの書き込み「{note}」'**
  String dblFMemo(String note);

  /// No description provided for @dblFMemoBeside.
  ///
  /// In ja, this message translates to:
  /// **'手書きの書き込み「{note}」（{v} の行）'**
  String dblFMemoBeside(String note, String v);

  /// No description provided for @dblNoteWritten.
  ///
  /// In ja, this message translates to:
  /// **'備考「{note}」'**
  String dblNoteWritten(String note);

  /// No description provided for @dblNoteNamesPay1.
  ///
  /// In ja, this message translates to:
  /// **'＝ {day} の 1 回目の振込 {ev}'**
  String dblNoteNamesPay1(String day, String ev);

  /// No description provided for @dblNoteNamesPay2.
  ///
  /// In ja, this message translates to:
  /// **'＝ {day} の 2 回目の振込 {ev}'**
  String dblNoteNamesPay2(String day, String ev);

  /// No description provided for @dblWhatNotes.
  ///
  /// In ja, this message translates to:
  /// **'{day} の仕入先の請求書に、手書きで {notes} と書かれている。'**
  String dblWhatNotes(String day, String notes);

  /// No description provided for @dblWhatNotesBoth.
  ///
  /// In ja, this message translates to:
  /// **'{day} の仕入先の請求書に、手書きで {notes} と書かれている。仕入先も 2 回の振込を両方とも受け取っている。'**
  String dblWhatNotesBoth(String day, String notes);

  /// No description provided for @dblCardNote.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書の手書き: 「{note}」 {amount}'**
  String dblCardNote(String day, String note, String amount);

  /// No description provided for @pckSetAside.
  ///
  /// In ja, this message translates to:
  /// **'問題なしにする'**
  String get pckSetAside;

  /// No description provided for @pckSetAsideTitle.
  ///
  /// In ja, this message translates to:
  /// **'この疑いを「問題なし」にしますか？'**
  String get pckSetAsideTitle;

  /// No description provided for @pckSetAsideHelp.
  ///
  /// In ja, this message translates to:
  /// **'確かめて二重払いではなかったときだけ。理由を書いておくと後で分かります。'**
  String get pckSetAsideHelp;

  /// No description provided for @pckSetAsideNote.
  ///
  /// In ja, this message translates to:
  /// **'理由（任意）'**
  String get pckSetAsideNote;

  /// No description provided for @pckSetAsideDone.
  ///
  /// In ja, this message translates to:
  /// **'「問題なし」にしました'**
  String get pckSetAsideDone;

  /// No description provided for @pckClear.
  ///
  /// In ja, this message translates to:
  /// **'二重払いの検査: 問題なし'**
  String get pckClear;

  /// No description provided for @pckFailed.
  ///
  /// In ja, this message translates to:
  /// **'二重払いの検査ができませんでした'**
  String get pckFailed;

  /// No description provided for @pckFoundTitle.
  ///
  /// In ja, this message translates to:
  /// **'二重払いの疑いがあります'**
  String get pckFoundTitle;

  /// No description provided for @pckFoundHelp.
  ///
  /// In ja, this message translates to:
  /// **'登録した書類を検査しました。下の「資料を作る」で、すぐに資料（流れ・計算・書類のどこを見るか）を作れます。'**
  String get pckFoundHelp;

  /// No description provided for @pckClose.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get pckClose;

  /// No description provided for @pckRefunded.
  ///
  /// In ja, this message translates to:
  /// **'払いすぎ {amount} は {day} に返金を受けました'**
  String pckRefunded(String amount, String day);

  /// No description provided for @pckSameWarn.
  ///
  /// In ja, this message translates to:
  /// **'同じ請求書（{day}・{amount}）が 2 件登録されています。払うのは 1 回だけにしてください'**
  String pckSameWarn(String day, String amount);

  /// No description provided for @pckSameTwice.
  ///
  /// In ja, this message translates to:
  /// **'同じ請求書（{day}）を 2 回払った疑い {amount}'**
  String pckSameTwice(String day, String amount);

  /// No description provided for @pckOverTwice.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書を {amount} 多く払った疑い（払う額は {due}）'**
  String pckOverTwice(String day, String amount, String due);

  /// No description provided for @pckSupplierTwice.
  ///
  /// In ja, this message translates to:
  /// **'{day} の仕入先の書類が {amount} の払いすぎを示しています'**
  String pckSupplierTwice(String day, String amount);

  /// No description provided for @pckSubCarryWarn.
  ///
  /// In ja, this message translates to:
  /// **'{supplier}　{day} の請求 {amount} を 2 回払うおそれ（まだ払っていない）'**
  String pckSubCarryWarn(String supplier, String day, String amount);

  /// No description provided for @pckSubSame.
  ///
  /// In ja, this message translates to:
  /// **'{supplier}　同じ請求書（{day}・{amount}）が 2 件'**
  String pckSubSame(String supplier, String day, String amount);

  /// No description provided for @pckSubOver.
  ///
  /// In ja, this message translates to:
  /// **'{supplier}　{day} の請求書を {amount} 多く払った'**
  String pckSubOver(String supplier, String day, String amount);

  /// No description provided for @pckSubSupplier.
  ///
  /// In ja, this message translates to:
  /// **'{supplier}　{day} の仕入先の書類が {amount} の払いすぎを示す'**
  String pckSubSupplier(String supplier, String day, String amount);

  /// No description provided for @pckAtRisk.
  ///
  /// In ja, this message translates to:
  /// **'二重に払うおそれのある額'**
  String get pckAtRisk;

  /// No description provided for @pckStateWarn.
  ///
  /// In ja, this message translates to:
  /// **'まだ払っていません → 払うのは {toPay} だけ'**
  String pckStateWarn(String toPay);

  /// No description provided for @pckStateWarnSame.
  ///
  /// In ja, this message translates to:
  /// **'まだ払っていません → 2 件目は払わない'**
  String get pckStateWarnSame;

  /// No description provided for @pckHowNo.
  ///
  /// In ja, this message translates to:
  /// **'同じ請求書番号 {no}'**
  String pckHowNo(String no);

  /// No description provided for @pckHowFile.
  ///
  /// In ja, this message translates to:
  /// **'同じファイル'**
  String get pckHowFile;

  /// No description provided for @pckHowDayAmount.
  ///
  /// In ja, this message translates to:
  /// **'同じ日付・同じ金額'**
  String get pckHowDayAmount;

  /// No description provided for @pckWhatCarryWarn.
  ///
  /// In ja, this message translates to:
  /// **'まだ払っていない。今回払うのは {toPay} だけ（繰越の分は払わない）。'**
  String pckWhatCarryWarn(String toPay);

  /// No description provided for @pckWhatSame1.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書 {amount} が登録された。'**
  String pckWhatSame1(String day, String amount);

  /// No description provided for @pckWhatSame2.
  ///
  /// In ja, this message translates to:
  /// **'同じ請求書がもう一度登録された（{how}）。'**
  String pckWhatSame2(String how);

  /// No description provided for @pckWhatSamePaid.
  ///
  /// In ja, this message translates to:
  /// **'{paidOn} に 2 件目も {paid} 払った。'**
  String pckWhatSamePaid(String paidOn, String paid);

  /// No description provided for @pckWhatSameWarn.
  ///
  /// In ja, this message translates to:
  /// **'2 件目はまだ払っていない。払わないこと。'**
  String get pckWhatSameWarn;

  /// No description provided for @pckWhatOver1.
  ///
  /// In ja, this message translates to:
  /// **'{day} の請求書 {amount}（払う額は {due}）。'**
  String pckWhatOver1(String day, String amount, String due);

  /// No description provided for @pckWhatOver2.
  ///
  /// In ja, this message translates to:
  /// **'{paidOn} に {paid} を払い、{over} 多かった。'**
  String pckWhatOver2(String paidOn, String paid, String over);

  /// No description provided for @pckWhatSupplier.
  ///
  /// In ja, this message translates to:
  /// **'{day} の仕入先の書類が {amount} の払いすぎを示している（マイナスの請求・繰越、または前月の請求より多い入金）。'**
  String pckWhatSupplier(String day, String amount);

  /// No description provided for @pckWhatSupplierAsk.
  ///
  /// In ja, this message translates to:
  /// **'どの支払いが多かったかを仕入先に確かめる。'**
  String get pckWhatSupplierAsk;

  /// No description provided for @pckCalcBill.
  ///
  /// In ja, this message translates to:
  /// **'今回の請求額'**
  String get pckCalcBill;

  /// No description provided for @pckCalcAlready.
  ///
  /// In ja, this message translates to:
  /// **'うち支払済みの繰越'**
  String get pckCalcAlready;

  /// No description provided for @pckCalcToPay.
  ///
  /// In ja, this message translates to:
  /// **'払う額'**
  String get pckCalcToPay;

  /// No description provided for @pckCalcFirst.
  ///
  /// In ja, this message translates to:
  /// **'1 件目'**
  String get pckCalcFirst;

  /// No description provided for @pckCalcSecond.
  ///
  /// In ja, this message translates to:
  /// **'2 件目（同じ請求書）'**
  String get pckCalcSecond;

  /// No description provided for @pckCalcOnce.
  ///
  /// In ja, this message translates to:
  /// **'本当に払う額'**
  String get pckCalcOnce;

  /// No description provided for @pckFlowPayOver.
  ///
  /// In ja, this message translates to:
  /// **'請求額より {over} 多く払った'**
  String pckFlowPayOver(String over);

  /// No description provided for @pckFlowSameAgain.
  ///
  /// In ja, this message translates to:
  /// **'同じ請求書がもう一度'**
  String get pckFlowSameAgain;

  /// No description provided for @pckFlowPayAgain.
  ///
  /// In ja, this message translates to:
  /// **'同じ請求書を 2 回目として払った'**
  String get pckFlowPayAgain;

  /// No description provided for @pckFlowSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の書類で払いすぎ'**
  String get pckFlowSupplier;

  /// No description provided for @pckWhereSame.
  ///
  /// In ja, this message translates to:
  /// **'同じ請求書（{how}）が 2 件登録されていた。1 件だけ払い、もう 1 件は登録を直す。'**
  String pckWhereSame(String how);

  /// No description provided for @pckWhereOver.
  ///
  /// In ja, this message translates to:
  /// **'払う額は {due} だったが、{paid} を払っていた。'**
  String pckWhereOver(String due, String paid);

  /// No description provided for @pckWhereSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の書類だけが払いすぎを示している。こちらの支払いの記録と照らし合わせる。'**
  String get pckWhereSupplier;

  /// No description provided for @pcrTitle.
  ///
  /// In ja, this message translates to:
  /// **'二重払いの資料'**
  String get pcrTitle;

  /// No description provided for @pcrHelp.
  ///
  /// In ja, this message translates to:
  /// **'請求書の登録や支払いで二重払いの疑いが見つかると、その資料（PDF）を裏で自動で作ります。できたものはここから保存できます。'**
  String get pcrHelp;

  /// No description provided for @pcrReady.
  ///
  /// In ja, this message translates to:
  /// **'作成済み {at}'**
  String pcrReady(String at);

  /// No description provided for @pcrMaking.
  ///
  /// In ja, this message translates to:
  /// **'作成中…'**
  String get pcrMaking;

  /// No description provided for @pcrWaiting.
  ///
  /// In ja, this message translates to:
  /// **'作成待ち'**
  String get pcrWaiting;

  /// No description provided for @pcrRemaking.
  ///
  /// In ja, this message translates to:
  /// **'内容が変わったので作り直しています'**
  String get pcrRemaking;

  /// No description provided for @pcrFailed.
  ///
  /// In ja, this message translates to:
  /// **'作成できませんでした: {error}'**
  String pcrFailed(String error);

  /// No description provided for @pcrSave.
  ///
  /// In ja, this message translates to:
  /// **'資料を保存'**
  String get pcrSave;

  /// No description provided for @pcrAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度作る'**
  String get pcrAgain;

  /// No description provided for @pcrOpenBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書を開く'**
  String get pcrOpenBill;

  /// No description provided for @pcrMade.
  ///
  /// In ja, this message translates to:
  /// **'二重払いの資料ができました（{who}）'**
  String pcrMade(String who);

  /// No description provided for @pcrSee.
  ///
  /// In ja, this message translates to:
  /// **'ダッシュボードで見る'**
  String get pcrSee;

  /// No description provided for @prnStKnowledge.
  ///
  /// In ja, this message translates to:
  /// **'商品の重さ・サイズを調べる'**
  String get prnStKnowledge;

  /// No description provided for @prnStCartons.
  ///
  /// In ja, this message translates to:
  /// **'箱の情報とパレットの条件'**
  String get prnStCartons;

  /// No description provided for @prnStExamples.
  ///
  /// In ja, this message translates to:
  /// **'過去の例と決まりを集める'**
  String get prnStExamples;

  /// No description provided for @prnStAi.
  ///
  /// In ja, this message translates to:
  /// **'AIが振り分ける'**
  String get prnStAi;

  /// No description provided for @prnStCheck.
  ///
  /// In ja, this message translates to:
  /// **'数・重さ・高さを確かめる'**
  String get prnStCheck;

  /// No description provided for @prnStHarness.
  ///
  /// In ja, this message translates to:
  /// **'決まりを直して試す'**
  String get prnStHarness;

  /// No description provided for @prnStSplit.
  ///
  /// In ja, this message translates to:
  /// **'高すぎるパレットを分ける'**
  String get prnStSplit;

  /// No description provided for @prnStSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get prnStSave;

  /// No description provided for @prnProgress.
  ///
  /// In ja, this message translates to:
  /// **'全体の {pct}%（{step}/{steps} {stage}）・{secs} 秒'**
  String prnProgress(
      String pct, String step, String steps, String stage, String secs);

  /// No description provided for @prnStarting.
  ///
  /// In ja, this message translates to:
  /// **'始めています…（{secs} 秒）'**
  String prnStarting(String secs);

  /// No description provided for @prnCancel.
  ///
  /// In ja, this message translates to:
  /// **'中止'**
  String get prnCancel;

  /// No description provided for @prnCancelled.
  ///
  /// In ja, this message translates to:
  /// **'AIの振り分けを中止しました'**
  String get prnCancelled;

  /// No description provided for @prnLastFailed.
  ///
  /// In ja, this message translates to:
  /// **'前回は作れませんでした（{stage} の段階）: {cause}'**
  String prnLastFailed(String stage, String cause);

  /// No description provided for @prnLastCancelled.
  ///
  /// In ja, this message translates to:
  /// **'前回は中止しました（{stage} の段階）'**
  String prnLastCancelled(String stage);

  /// No description provided for @prnFix.
  ///
  /// In ja, this message translates to:
  /// **'対処: {fix}'**
  String prnFix(String fix);

  /// No description provided for @prnSeeLog.
  ///
  /// In ja, this message translates to:
  /// **'実行ログを見る'**
  String get prnSeeLog;

  /// No description provided for @prnTab.
  ///
  /// In ja, this message translates to:
  /// **'実行ログ'**
  String get prnTab;

  /// No description provided for @prnLogHelp.
  ///
  /// In ja, this message translates to:
  /// **'AIでパレットに振り分けた実行の記録です。作れなかったときは、どの段階で・なぜ止まったかと対処を残します。'**
  String get prnLogHelp;

  /// No description provided for @prnOnlyFailed.
  ///
  /// In ja, this message translates to:
  /// **'作れなかったものだけ'**
  String get prnOnlyFailed;

  /// No description provided for @prnNone.
  ///
  /// In ja, this message translates to:
  /// **'まだ記録はありません'**
  String get prnNone;

  /// No description provided for @prnSummary.
  ///
  /// In ja, this message translates to:
  /// **'直近 {n} 回: 完了 {done}・作れなかった {failed}・中止 {cancelled}'**
  String prnSummary(String n, String done, String failed, String cancelled);

  /// No description provided for @prnImprove.
  ///
  /// In ja, this message translates to:
  /// **'改善案（多い原因から）'**
  String get prnImprove;

  /// No description provided for @prnImproveRow.
  ///
  /// In ja, this message translates to:
  /// **'{cause} × {n} 回 → {fix}'**
  String prnImproveRow(String cause, String n, String fix);

  /// No description provided for @prnStatusRunning.
  ///
  /// In ja, this message translates to:
  /// **'実行中'**
  String get prnStatusRunning;

  /// No description provided for @prnStatusDone.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get prnStatusDone;

  /// No description provided for @prnStatusFailed.
  ///
  /// In ja, this message translates to:
  /// **'作れなかった'**
  String get prnStatusFailed;

  /// No description provided for @prnStatusCancelled.
  ///
  /// In ja, this message translates to:
  /// **'中止'**
  String get prnStatusCancelled;

  /// No description provided for @prnStatusLost.
  ///
  /// In ja, this message translates to:
  /// **'途中で止まった'**
  String get prnStatusLost;

  /// No description provided for @prnRunDone.
  ///
  /// In ja, this message translates to:
  /// **'{pallets} 枚・{secs} 秒'**
  String prnRunDone(String pallets, String secs);

  /// No description provided for @prnRunAt.
  ///
  /// In ja, this message translates to:
  /// **'{stage} の段階で: {cause}'**
  String prnRunAt(String stage, String cause);

  /// No description provided for @prnRunProducts.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品目'**
  String prnRunProducts(String n);

  /// No description provided for @prnError.
  ///
  /// In ja, this message translates to:
  /// **'エラーの内容'**
  String get prnError;

  /// No description provided for @prnCauseQuota.
  ///
  /// In ja, this message translates to:
  /// **'AIの利用上限に達しました'**
  String get prnCauseQuota;

  /// No description provided for @prnCauseKey.
  ///
  /// In ja, this message translates to:
  /// **'AIのキーが使えません'**
  String get prnCauseKey;

  /// No description provided for @prnCauseTimeout.
  ///
  /// In ja, this message translates to:
  /// **'時間内に終わりませんでした'**
  String get prnCauseTimeout;

  /// No description provided for @prnCauseAiDown.
  ///
  /// In ja, this message translates to:
  /// **'AIが混み合っている・応答しません'**
  String get prnCauseAiDown;

  /// No description provided for @prnCauseBadAnswer.
  ///
  /// In ja, this message translates to:
  /// **'AIの答えを読めませんでした'**
  String get prnCauseBadAnswer;

  /// No description provided for @prnCauseNoPallets.
  ///
  /// In ja, this message translates to:
  /// **'AIがパレットを返しませんでした'**
  String get prnCauseNoPallets;

  /// No description provided for @prnCauseSave.
  ///
  /// In ja, this message translates to:
  /// **'提案を保存できませんでした'**
  String get prnCauseSave;

  /// No description provided for @prnCauseNetwork.
  ///
  /// In ja, this message translates to:
  /// **'通信が切れました'**
  String get prnCauseNetwork;

  /// No description provided for @prnCauseLost.
  ///
  /// In ja, this message translates to:
  /// **'途中で止まりました（サーバーの時間制限の可能性）'**
  String get prnCauseLost;

  /// No description provided for @prnCauseCancelled.
  ///
  /// In ja, this message translates to:
  /// **'中止しました'**
  String get prnCauseCancelled;

  /// No description provided for @prnCauseOther.
  ///
  /// In ja, this message translates to:
  /// **'その他のエラー'**
  String get prnCauseOther;

  /// No description provided for @prnFixQuota.
  ///
  /// In ja, this message translates to:
  /// **'AI設定で予備のキーに切り替えるか、Google AI Studio で利用上限を上げてください。'**
  String get prnFixQuota;

  /// No description provided for @prnFixKey.
  ///
  /// In ja, this message translates to:
  /// **'AI設定でキーを確かめてください（無効・期限切れ・制限）。'**
  String get prnFixKey;

  /// No description provided for @prnFixTimeout.
  ///
  /// In ja, this message translates to:
  /// **'品目が多いと時間がかかります。注文期間や注文で絞り、2 回に分けて振り分けてください。条件の文を短くするのも効きます。'**
  String get prnFixTimeout;

  /// No description provided for @prnFixAiDown.
  ///
  /// In ja, this message translates to:
  /// **'数分おいてから、もう一度試してください。'**
  String get prnFixAiDown;

  /// No description provided for @prnFixBadAnswer.
  ///
  /// In ja, this message translates to:
  /// **'もう一度試してください。続くときは品目を分けて振り分けてください。'**
  String get prnFixBadAnswer;

  /// No description provided for @prnFixNoPallets.
  ///
  /// In ja, this message translates to:
  /// **'箱の情報（入数・サイズ）を足すと見積もりやすくなります。条件が厳しすぎないかも見てください。'**
  String get prnFixNoPallets;

  /// No description provided for @prnFixSave.
  ///
  /// In ja, this message translates to:
  /// **'権限と通信を確かめて、もう一度試してください。'**
  String get prnFixSave;

  /// No description provided for @prnFixNetwork.
  ///
  /// In ja, this message translates to:
  /// **'通信を確かめて、もう一度試してください。終わるまで画面を閉じないでください。'**
  String get prnFixNetwork;

  /// No description provided for @prnFixLost.
  ///
  /// In ja, this message translates to:
  /// **'品目を分けて振り分けてください。続くときは管理者に実行ログを見せてください。'**
  String get prnFixLost;

  /// No description provided for @prnFixOther.
  ///
  /// In ja, this message translates to:
  /// **'エラーの内容を管理者に伝えてください。'**
  String get prnFixOther;

  /// No description provided for @suaAutoChip.
  ///
  /// In ja, this message translates to:
  /// **'{name}（新しい仕入先・保存時に自動登録）'**
  String suaAutoChip(String name);

  /// No description provided for @suaAutoText.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」はまだ仕入先にありません。保存するときに新しい仕入先として自動で登録します（間違っていたら、あとで「仕入先」画面から統合・分離できます）。'**
  String suaAutoText(String name);

  /// No description provided for @suaRename.
  ///
  /// In ja, this message translates to:
  /// **'名前を直す'**
  String get suaRename;

  /// No description provided for @suaNoAuto.
  ///
  /// In ja, this message translates to:
  /// **'自動で登録しない'**
  String get suaNoAuto;

  /// No description provided for @suaLike.
  ///
  /// In ja, this message translates to:
  /// **'{name} の注文と同じ品番が {same}/{total} 件 — {name} にする'**
  String suaLike(String name, String same, String total);

  /// No description provided for @suaAutoTip.
  ///
  /// In ja, this message translates to:
  /// **'ファイルから自動で登録した仕入先'**
  String get suaAutoTip;

  /// No description provided for @suaSimilarTip.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの「{found}」は {name} に近い名前のため {name} にしました'**
  String suaSimilarTip(String found, String name);

  /// No description provided for @suaSimilarFileTip.
  ///
  /// In ja, this message translates to:
  /// **'ファイルに仕入先名はありませんが、{name} の注文と同じ品番が多いため {name} にしました'**
  String suaSimilarFileTip(String name);

  /// No description provided for @suaRegistered.
  ///
  /// In ja, this message translates to:
  /// **'仕入先「{name}」を自動で登録しました'**
  String suaRegistered(String name);

  /// No description provided for @suaNav.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get suaNav;

  /// No description provided for @suaNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の一覧。ファイルから自動で登録した仕入先の確認、統合・分離、元に戻す'**
  String get suaNavHelp;

  /// No description provided for @suaTitle.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get suaTitle;

  /// No description provided for @suaReload.
  ///
  /// In ja, this message translates to:
  /// **'再読み込み'**
  String get suaReload;

  /// No description provided for @suaHelp.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの名前や中身から見つけた仕入先は自動で登録されます（黄色の枠）。同じ会社が2つに分かれたときは「統合」、別の会社の注文が混ざったときは「分離」。どちらも下の履歴から元に戻せます。'**
  String get suaHelp;

  /// No description provided for @suaNoRight.
  ///
  /// In ja, this message translates to:
  /// **'統合・分離は発注を管理できる人だけが行えます'**
  String get suaNoRight;

  /// No description provided for @suaSearch.
  ///
  /// In ja, this message translates to:
  /// **'名前・別名・ファイル名で絞り込む'**
  String get suaSearch;

  /// No description provided for @suaShowMerged.
  ///
  /// In ja, this message translates to:
  /// **'統合済みも表示'**
  String get suaShowMerged;

  /// No description provided for @suaAutoCount.
  ///
  /// In ja, this message translates to:
  /// **'自動登録 {n} 件'**
  String suaAutoCount(String n);

  /// No description provided for @suaEmpty.
  ///
  /// In ja, this message translates to:
  /// **'仕入先はまだありません'**
  String get suaEmpty;

  /// No description provided for @suaHistory.
  ///
  /// In ja, this message translates to:
  /// **'統合・分離の履歴'**
  String get suaHistory;

  /// No description provided for @suaHistoryNone.
  ///
  /// In ja, this message translates to:
  /// **'まだ統合・分離はありません'**
  String get suaHistoryNone;

  /// No description provided for @suaHistMerge.
  ///
  /// In ja, this message translates to:
  /// **'「{from}」を「{into}」に統合'**
  String suaHistMerge(String from, String into);

  /// No description provided for @suaHistSplit.
  ///
  /// In ja, this message translates to:
  /// **'「{from}」から「{into}」へ分離（注文の案件 {cases}）'**
  String suaHistSplit(String from, String into, String cases);

  /// No description provided for @suaMoved.
  ///
  /// In ja, this message translates to:
  /// **'動かした行 {n}'**
  String suaMoved(String n);

  /// No description provided for @suaAliasesMoved.
  ///
  /// In ja, this message translates to:
  /// **'別名: {names}'**
  String suaAliasesMoved(String names);

  /// No description provided for @suaKept.
  ///
  /// In ja, this message translates to:
  /// **'{n} 行は移せず元のまま（移し先に同じものがあるため）'**
  String suaKept(String n);

  /// No description provided for @suaUndoneAt.
  ///
  /// In ja, this message translates to:
  /// **'{day} に元に戻し済み'**
  String suaUndoneAt(String day);

  /// No description provided for @suaUndo.
  ///
  /// In ja, this message translates to:
  /// **'元に戻す'**
  String get suaUndo;

  /// No description provided for @suaUndoAsk.
  ///
  /// In ja, this message translates to:
  /// **'この{kind}を元に戻しますか？動かした注文・請求書・仕入値・別名を元の仕入先に戻します。'**
  String suaUndoAsk(String kind);

  /// No description provided for @suaKindMerge.
  ///
  /// In ja, this message translates to:
  /// **'統合'**
  String get suaKindMerge;

  /// No description provided for @suaKindSplit.
  ///
  /// In ja, this message translates to:
  /// **'分離'**
  String get suaKindSplit;

  /// No description provided for @suaUndone.
  ///
  /// In ja, this message translates to:
  /// **'元に戻しました'**
  String get suaUndone;

  /// No description provided for @suaActions.
  ///
  /// In ja, this message translates to:
  /// **'統合・分離'**
  String get suaActions;

  /// No description provided for @suaMerge.
  ///
  /// In ja, this message translates to:
  /// **'統合する'**
  String get suaMerge;

  /// No description provided for @suaSplit.
  ///
  /// In ja, this message translates to:
  /// **'分離する'**
  String get suaSplit;

  /// No description provided for @suaAutoBadge.
  ///
  /// In ja, this message translates to:
  /// **'自動登録'**
  String get suaAutoBadge;

  /// No description provided for @suaAutoFrom.
  ///
  /// In ja, this message translates to:
  /// **'「{found}」を {file} から登録'**
  String suaAutoFrom(String found, String file);

  /// No description provided for @suaMergedBadge.
  ///
  /// In ja, this message translates to:
  /// **'{name} に統合済み'**
  String suaMergedBadge(String name);

  /// No description provided for @suaCounts.
  ///
  /// In ja, this message translates to:
  /// **'注文 {orders} · 案件 {cases} · 請求書 {bills}'**
  String suaCounts(String orders, String cases, String bills);

  /// No description provided for @suaAliases.
  ///
  /// In ja, this message translates to:
  /// **'別名'**
  String get suaAliases;

  /// No description provided for @suaAlike.
  ///
  /// In ja, this message translates to:
  /// **'似た名前: {name}'**
  String suaAlike(String name);

  /// No description provided for @suaAlikeMerge.
  ///
  /// In ja, this message translates to:
  /// **'似た名前: {name} — 統合する'**
  String suaAlikeMerge(String name);

  /// No description provided for @suaMergeTitle.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を統合'**
  String suaMergeTitle(String name);

  /// No description provided for @suaMergeTarget.
  ///
  /// In ja, this message translates to:
  /// **'統合先（残す仕入先）'**
  String get suaMergeTarget;

  /// No description provided for @suaMergeAsk.
  ///
  /// In ja, this message translates to:
  /// **'「{from}」の注文・請求書・仕入値などをすべて「{into}」に移し、「{from}」は「{into}」の別名にして使わなくします。あとで履歴から元に戻せます。'**
  String suaMergeAsk(String from, String into);

  /// No description provided for @suaMergeDone.
  ///
  /// In ja, this message translates to:
  /// **'「{from}」を「{into}」に統合しました'**
  String suaMergeDone(String from, String into);

  /// No description provided for @suaSplitTitle.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」から分離'**
  String suaSplitTitle(String name);

  /// No description provided for @suaSplitHelp.
  ///
  /// In ja, this message translates to:
  /// **'別の会社の注文を選んで、新しい仕入先（または登録済みの仕入先）に移します。その注文だけの請求書・仕入値も一緒に移ります。'**
  String get suaSplitHelp;

  /// No description provided for @suaSplitOrders.
  ///
  /// In ja, this message translates to:
  /// **'移す注文'**
  String get suaSplitOrders;

  /// No description provided for @suaSplitAliases.
  ///
  /// In ja, this message translates to:
  /// **'移す別名'**
  String get suaSplitAliases;

  /// No description provided for @suaSplitInto.
  ///
  /// In ja, this message translates to:
  /// **'移し先'**
  String get suaSplitInto;

  /// No description provided for @suaSplitNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい仕入先を作る'**
  String get suaSplitNew;

  /// No description provided for @suaSplitName.
  ///
  /// In ja, this message translates to:
  /// **'新しい仕入先の名前'**
  String get suaSplitName;

  /// No description provided for @suaSplitDone.
  ///
  /// In ja, this message translates to:
  /// **'{n} 件の注文を「{name}」に移しました'**
  String suaSplitDone(String n, String name);

  /// No description provided for @suaSplitNothing.
  ///
  /// In ja, this message translates to:
  /// **'移す注文か別名を選んでください'**
  String get suaSplitNothing;

  /// No description provided for @suaLines.
  ///
  /// In ja, this message translates to:
  /// **'{n} 行'**
  String suaLines(String n);

  /// No description provided for @suaFoundAs.
  ///
  /// In ja, this message translates to:
  /// **'ファイルでの名前「{name}」'**
  String suaFoundAs(String name);

  /// No description provided for @suaErrLaterFirst.
  ///
  /// In ja, this message translates to:
  /// **'あとで行った統合・分離を先に元に戻してください'**
  String get suaErrLaterFirst;

  /// No description provided for @suaErrSameName.
  ///
  /// In ja, this message translates to:
  /// **'元と同じ名前では分離できません'**
  String get suaErrSameName;

  /// No description provided for @suaErrMerged.
  ///
  /// In ja, this message translates to:
  /// **'この仕入先はすでに統合されています'**
  String get suaErrMerged;

  /// No description provided for @vsTitle.
  ///
  /// In ja, this message translates to:
  /// **'前のステップと比べて:'**
  String get vsTitle;

  /// No description provided for @vsUp.
  ///
  /// In ja, this message translates to:
  /// **'増えた {n}'**
  String vsUp(String n);

  /// No description provided for @vsDown.
  ///
  /// In ja, this message translates to:
  /// **'減った {n}'**
  String vsDown(String n);

  /// No description provided for @vsZero.
  ///
  /// In ja, this message translates to:
  /// **'欠品・0 {n}'**
  String vsZero(String n);

  /// No description provided for @vsNone.
  ///
  /// In ja, this message translates to:
  /// **'回答なし {n}'**
  String vsNone(String n);

  /// No description provided for @vsUpTip.
  ///
  /// In ja, this message translates to:
  /// **'前のステップ {before} → {now}（増えた）'**
  String vsUpTip(String before, String now);

  /// No description provided for @vsDownTip.
  ///
  /// In ja, this message translates to:
  /// **'前のステップ {before} → {now}（減った）'**
  String vsDownTip(String before, String now);

  /// No description provided for @vsZeroTip.
  ///
  /// In ja, this message translates to:
  /// **'前のステップ {before} → 0・なし（欠品）'**
  String vsZeroTip(String before);

  /// No description provided for @vsNoneTip.
  ///
  /// In ja, this message translates to:
  /// **'前のステップ {before} → ファイルに回答なし'**
  String vsNoneTip(String before);

  /// No description provided for @bvdTitle.
  ///
  /// In ja, this message translates to:
  /// **'納品と請求の照合'**
  String get bvdTitle;

  /// No description provided for @bvdClear.
  ///
  /// In ja, this message translates to:
  /// **'請求の品はすべて納品済みです。未納の品は請求されていません（納品済みの分 ¥{value}・税抜）'**
  String bvdClear(String value);

  /// No description provided for @bvdClearAlso.
  ///
  /// In ja, this message translates to:
  /// **'請求書兼納品明細として、この請求の品を納品として記録します（¥{value}・税抜）'**
  String bvdClearAlso(String value);

  /// No description provided for @bvdUndelivered.
  ///
  /// In ja, this message translates to:
  /// **'未納の品の請求：{lines} 品 {qty} 個・¥{value}（税抜）'**
  String bvdUndelivered(String lines, String qty, String value);

  /// No description provided for @bvdOver.
  ///
  /// In ja, this message translates to:
  /// **'注文より多い請求：{lines} 品'**
  String bvdOver(String lines);

  /// No description provided for @bvdPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価が注文と違う：{lines} 品'**
  String bvdPrice(String lines);

  /// No description provided for @bvdStray.
  ///
  /// In ja, this message translates to:
  /// **'どの注文にもない品の請求：{lines} 品 {qty} 個'**
  String bvdStray(String lines, String qty);

  /// No description provided for @bvdPrepaidHelp.
  ///
  /// In ja, this message translates to:
  /// **'前払いの仕入先は、届く前に全数を請求することがあります。届いたら納品として記録すると、ここが青に変わります。'**
  String get bvdPrepaidHelp;

  /// No description provided for @oplButton.
  ///
  /// In ja, this message translates to:
  /// **'自作のPLを読み込む'**
  String get oplButton;

  /// No description provided for @oplNoColumns.
  ///
  /// In ja, this message translates to:
  /// **'PLの列（品番またはJANと数量）が見つかりません。Excel（.xlsx）かCSVで、見出しの行を入れてください。'**
  String get oplNoColumns;

  /// No description provided for @oplReplaceTitle.
  ///
  /// In ja, this message translates to:
  /// **'今の振り分けを置き換えますか？'**
  String get oplReplaceTitle;

  /// No description provided for @oplReplaceBody.
  ///
  /// In ja, this message translates to:
  /// **'パレットに載っている {qty} 個を外し、読み込んだPLのとおりに載せ直します。'**
  String oplReplaceBody(String qty);

  /// No description provided for @oplReplace.
  ///
  /// In ja, this message translates to:
  /// **'置き換える'**
  String get oplReplace;

  /// No description provided for @oplResultTitle.
  ///
  /// In ja, this message translates to:
  /// **'自作のPLを読み込みました'**
  String get oplResultTitle;

  /// No description provided for @oplTook.
  ///
  /// In ja, this message translates to:
  /// **'パレットに載せた数：{took} 個（PLの {rows} 行・{qty} 個のうち）'**
  String oplTook(String took, String rows, String qty);

  /// No description provided for @oplTotalOk.
  ///
  /// In ja, this message translates to:
  /// **'PLの合計 {total} 個と行の合計が一致しています'**
  String oplTotalOk(String total);

  /// No description provided for @oplTotalOff.
  ///
  /// In ja, this message translates to:
  /// **'PLの合計 {total} 個と行の合計 {rows} 個が合いません'**
  String oplTotalOff(String total, String rows);

  /// No description provided for @oplBoxes.
  ///
  /// In ja, this message translates to:
  /// **'箱 {boxes} 個・箱の重さの合計 {kg} kg'**
  String oplBoxes(String boxes, String kg);

  /// No description provided for @oplNoPallet.
  ///
  /// In ja, this message translates to:
  /// **'PLにパレットの列がないため、すべてパレット1に載せました。必要なら下で移してください。'**
  String get oplNoPallet;

  /// No description provided for @oplMissing.
  ///
  /// In ja, this message translates to:
  /// **'在庫にない品番：{n} 行（載せていません）'**
  String oplMissing(String n);

  /// No description provided for @oplMany.
  ///
  /// In ja, this message translates to:
  /// **'どの品か決まらない品番：{n} 行（似た品番が複数あります）'**
  String oplMany(String n);

  /// No description provided for @oplShort.
  ///
  /// In ja, this message translates to:
  /// **'在庫の残りより多い：{n} 行（あるだけ載せました）'**
  String oplShort(String n);

  /// No description provided for @oplShortBy.
  ///
  /// In ja, this message translates to:
  /// **'{qty} 個たりない'**
  String oplShortBy(String qty);

  /// No description provided for @oplRow.
  ///
  /// In ja, this message translates to:
  /// **'{row} 行目'**
  String oplRow(String row);

  /// No description provided for @oplKept.
  ///
  /// In ja, this message translates to:
  /// **'ファイルはこの出庫のPLとして保存しました。'**
  String get oplKept;

  /// No description provided for @oplKeptOnSave.
  ///
  /// In ja, this message translates to:
  /// **'ファイルは出庫を保存したときに、この出庫のPLとして保存します。'**
  String get oplKeptOnSave;

  /// No description provided for @oplLearnt.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品の箱（入数・サイズ・重さ）をパッキングAIが覚えました。'**
  String oplLearnt(String n);

  /// No description provided for @oplOk.
  ///
  /// In ja, this message translates to:
  /// **'OK'**
  String get oplOk;

  /// No description provided for @prnStDraft.
  ///
  /// In ja, this message translates to:
  /// **'計算で下書きを作る'**
  String get prnStDraft;

  /// No description provided for @paeEngine.
  ///
  /// In ja, this message translates to:
  /// **'振り分ける方法（試験中）'**
  String get paeEngine;

  /// No description provided for @paeAuto.
  ///
  /// In ja, this message translates to:
  /// **'おまかせ'**
  String get paeAuto;

  /// No description provided for @paeAutoHint.
  ///
  /// In ja, this message translates to:
  /// **'計算で下書きを作り、Geminiで手直し。うまく行かなければClaudeで手直し。どちらもだめなら下書きを出します。'**
  String get paeAutoHint;

  /// No description provided for @paeGemini.
  ///
  /// In ja, this message translates to:
  /// **'Gemini'**
  String get paeGemini;

  /// No description provided for @paeClaude.
  ///
  /// In ja, this message translates to:
  /// **'Claude'**
  String get paeClaude;

  /// No description provided for @paeDraft.
  ///
  /// In ja, this message translates to:
  /// **'計算のみ'**
  String get paeDraft;

  /// No description provided for @paeDraftHint.
  ///
  /// In ja, this message translates to:
  /// **'AIを使わず、識別コード・重さ・高さから計算で振り分けます（数秒）。'**
  String get paeDraftHint;

  /// No description provided for @paeSourceDraft.
  ///
  /// In ja, this message translates to:
  /// **'計算での振り分け（下書き）'**
  String get paeSourceDraft;

  /// No description provided for @paeSourceGemini.
  ///
  /// In ja, this message translates to:
  /// **'下書きをGeminiが手直し'**
  String get paeSourceGemini;

  /// No description provided for @paeSourceClaude.
  ///
  /// In ja, this message translates to:
  /// **'下書きをClaudeが手直し'**
  String get paeSourceClaude;

  /// No description provided for @paeTriedOk.
  ///
  /// In ja, this message translates to:
  /// **'{ai}: {secs}秒・移動 {moves} 件'**
  String paeTriedOk(String ai, String secs, String moves);

  /// No description provided for @paeTriedNg.
  ///
  /// In ja, this message translates to:
  /// **'{ai}: 使えませんでした（{why}）'**
  String paeTriedNg(String ai, String why);

  /// No description provided for @paeMade.
  ///
  /// In ja, this message translates to:
  /// **'作り方: {source}'**
  String paeMade(String source);

  /// No description provided for @ackTitle.
  ///
  /// In ja, this message translates to:
  /// **'Claude のキー（試験中）'**
  String get ackTitle;

  /// No description provided for @ackHelp.
  ///
  /// In ja, this message translates to:
  /// **'パッキングAIで Gemini がうまく行かないとき、Claude で試します（どちらがうまく行くかの試験）。いちばん新しいキーを使います。キーは Anthropic の Console で作り、ここにだけ入れてください。'**
  String get ackHelp;

  /// No description provided for @ackAdd.
  ///
  /// In ja, this message translates to:
  /// **'Claude のキーを登録'**
  String get ackAdd;

  /// No description provided for @ackNone.
  ///
  /// In ja, this message translates to:
  /// **'Claude のキーはまだありません（パッキングは Gemini と計算だけで行います）'**
  String get ackNone;

  /// No description provided for @ackInUse.
  ///
  /// In ja, this message translates to:
  /// **'使用中'**
  String get ackInUse;

  /// No description provided for @ackDay.
  ///
  /// In ja, this message translates to:
  /// **'Claude の24時間: {calls} 回（失敗 {failed} 回）'**
  String ackDay(String calls, String failed);

  /// No description provided for @ackRetireAsk.
  ///
  /// In ja, this message translates to:
  /// **'Claude のキー「{name}」を使わないようにしますか？'**
  String ackRetireAsk(String name);

  /// No description provided for @ackStop.
  ///
  /// In ja, this message translates to:
  /// **'使わない'**
  String get ackStop;

  /// No description provided for @ackStopped.
  ///
  /// In ja, this message translates to:
  /// **'使わないようにしました'**
  String get ackStopped;

  /// No description provided for @ackModelHint.
  ///
  /// In ja, this message translates to:
  /// **'モデル（空欄なら claude-opus-5-5）'**
  String get ackModelHint;

  /// No description provided for @oplHowTitle.
  ///
  /// In ja, this message translates to:
  /// **'PLファイルが {n} 個あります'**
  String oplHowTitle(String n);

  /// No description provided for @oplHowBody.
  ///
  /// In ja, this message translates to:
  /// **'1つの出庫にまとめますか？ それともファイルごとに別の出庫にしますか？\n大きな商品などで、1つの発注を2つ以上のパレット・出庫に分けるときは「ファイルごとに出庫」を選んでください。まとめるときは、パレット番号をファイルの順に続けて付けます。'**
  String get oplHowBody;

  /// No description provided for @oplMerge.
  ///
  /// In ja, this message translates to:
  /// **'1つの出庫にまとめる'**
  String get oplMerge;

  /// No description provided for @oplSplit.
  ///
  /// In ja, this message translates to:
  /// **'ファイルごとに出庫'**
  String get oplSplit;

  /// No description provided for @oplNoteFile.
  ///
  /// In ja, this message translates to:
  /// **'自作のPL：{file}'**
  String oplNoteFile(String file);

  /// No description provided for @oplFilesTitle.
  ///
  /// In ja, this message translates to:
  /// **'PLファイルを読み込みました'**
  String get oplFilesTitle;

  /// No description provided for @oplFileTook.
  ///
  /// In ja, this message translates to:
  /// **'{took} 個を載せました（PLは {qty} 個）'**
  String oplFileTook(String took, String qty);

  /// No description provided for @oplFilePallets.
  ///
  /// In ja, this message translates to:
  /// **'パレット {from}〜{to}'**
  String oplFilePallets(String from, String to);

  /// No description provided for @oplFileIssues.
  ///
  /// In ja, this message translates to:
  /// **'在庫にない {missing} 行・品が決まらない {many} 行・残りより多い {short} 行'**
  String oplFileIssues(String missing, String many, String short);

  /// No description provided for @oplFileOpen.
  ///
  /// In ja, this message translates to:
  /// **'出庫 #{id} を開く'**
  String oplFileOpen(String id);

  /// No description provided for @oplFileThis.
  ///
  /// In ja, this message translates to:
  /// **'この画面の出庫です。'**
  String get oplFileThis;

  /// No description provided for @oplFileNone.
  ///
  /// In ja, this message translates to:
  /// **'載せられる在庫がなかったため、出庫は作っていません。'**
  String get oplFileNone;

  /// No description provided for @oplUnread.
  ///
  /// In ja, this message translates to:
  /// **'読めなかったファイル：{n} 個（品番またはJANと数量の列がありません）'**
  String oplUnread(String n);

  /// No description provided for @oplSplitDone.
  ///
  /// In ja, this message translates to:
  /// **'{n} 個の出庫（予定）を作りました。それぞれ、その分の在庫を取り置きます。'**
  String oplSplitDone(String n);

  /// No description provided for @picModeOff.
  ///
  /// In ja, this message translates to:
  /// **'画像なし'**
  String get picModeOff;

  /// No description provided for @picModeOn.
  ///
  /// In ja, this message translates to:
  /// **'画像あり（試験中）'**
  String get picModeOn;

  /// No description provided for @picHelp.
  ///
  /// In ja, this message translates to:
  /// **'写真を押すと、その商品を行に追加します。品番を入れないときは、写真のある商品を新しい順に出します。'**
  String get picHelp;

  /// No description provided for @picCatHelp.
  ///
  /// In ja, this message translates to:
  /// **'写真を押すと、そのカタログを開きます。'**
  String get picCatHelp;

  /// No description provided for @picGalleryNone.
  ///
  /// In ja, this message translates to:
  /// **'写真のある商品はまだありません。「保管済みのExcelから写真を集める」を押すか、品番で探して写真を追加してください。'**
  String get picGalleryNone;

  /// No description provided for @picNone.
  ///
  /// In ja, this message translates to:
  /// **'写真なし'**
  String get picNone;

  /// No description provided for @picOnly.
  ///
  /// In ja, this message translates to:
  /// **'写真のあるものだけ'**
  String get picOnly;

  /// No description provided for @picOnlyNone.
  ///
  /// In ja, this message translates to:
  /// **'この結果に写真のある商品はありません。'**
  String get picOnlyNone;

  /// No description provided for @picLookWeb.
  ///
  /// In ja, this message translates to:
  /// **'写真をWebで探す（{n}）'**
  String picLookWeb(String n);

  /// No description provided for @picLookDone.
  ///
  /// In ja, this message translates to:
  /// **'Webで{n}件の写真が見つかりました'**
  String picLookDone(String n);

  /// No description provided for @picFromDocs.
  ///
  /// In ja, this message translates to:
  /// **'保管済みのExcelから写真を集める'**
  String get picFromDocs;

  /// No description provided for @picFromDocsAt.
  ///
  /// In ja, this message translates to:
  /// **'Excelを確認中 {at}/{of}'**
  String picFromDocsAt(String at, String of);

  /// No description provided for @picFromDocsDone.
  ///
  /// In ja, this message translates to:
  /// **'Excel {files}件を確認し、{n}件の写真を登録しました'**
  String picFromDocsDone(String files, String n);

  /// No description provided for @picFromDocsFailed.
  ///
  /// In ja, this message translates to:
  /// **'開けなかったExcelが{n}件あります'**
  String picFromDocsFailed(String n);

  /// No description provided for @picFromFile.
  ///
  /// In ja, this message translates to:
  /// **'Excelの写真{n}件を商品の写真に登録しました'**
  String picFromFile(String n);

  /// No description provided for @picAdd.
  ///
  /// In ja, this message translates to:
  /// **'写真を追加・差し替え'**
  String get picAdd;

  /// No description provided for @picZoom.
  ///
  /// In ja, this message translates to:
  /// **'大きく見る'**
  String get picZoom;

  /// No description provided for @picSaved.
  ///
  /// In ja, this message translates to:
  /// **'写真を登録しました'**
  String get picSaved;

  /// No description provided for @picNotKept.
  ///
  /// In ja, this message translates to:
  /// **'写真を登録できませんでした（JANが正しいか、画像が2MB以下かを確認してください）'**
  String get picNotKept;

  /// No description provided for @picSrcWeb.
  ///
  /// In ja, this message translates to:
  /// **'Webの写真'**
  String get picSrcWeb;

  /// No description provided for @picSrcFile.
  ///
  /// In ja, this message translates to:
  /// **'Excelの写真'**
  String get picSrcFile;

  /// No description provided for @picSrcHand.
  ///
  /// In ja, this message translates to:
  /// **'手で登録'**
  String get picSrcHand;

  /// No description provided for @picSrcProduct.
  ///
  /// In ja, this message translates to:
  /// **'商品マスタの写真'**
  String get picSrcProduct;

  /// No description provided for @gdsNav.
  ///
  /// In ja, this message translates to:
  /// **'商品の樹形図'**
  String get gdsNav;

  /// No description provided for @gdsNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'上位カテゴリー → 種類（Description） → 商品'**
  String get gdsNavHelp;

  /// No description provided for @gdsHelp.
  ///
  /// In ja, this message translates to:
  /// **'商品を押すと、その商品のページ（写真・箱・注文・カタログ）へ行きます。種類の英語名は、PL とインボイスの Description of Goods に入ります。'**
  String get gdsHelp;

  /// No description provided for @gdsSearch.
  ///
  /// In ja, this message translates to:
  /// **'品番・JAN・商品名・Description で絞り込む'**
  String get gdsSearch;

  /// No description provided for @gdsOpenAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて開く'**
  String get gdsOpenAll;

  /// No description provided for @gdsCloseAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて閉じる'**
  String get gdsCloseAll;

  /// No description provided for @gdsPast.
  ///
  /// In ja, this message translates to:
  /// **'過去の PL だけの商品も出す'**
  String get gdsPast;

  /// No description provided for @gdsExcel.
  ///
  /// In ja, this message translates to:
  /// **'Excel に出す'**
  String get gdsExcel;

  /// No description provided for @gdsUnknown.
  ///
  /// In ja, this message translates to:
  /// **'種類が分からない商品（Description なし）'**
  String get gdsUnknown;

  /// No description provided for @gdsCount.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品'**
  String gdsCount(String n);

  /// No description provided for @gdsNone.
  ///
  /// In ja, this message translates to:
  /// **'当てはまる商品がありません。'**
  String get gdsNone;

  /// No description provided for @gdsBack.
  ///
  /// In ja, this message translates to:
  /// **'樹形図へ戻る'**
  String get gdsBack;

  /// No description provided for @gdsNotFound.
  ///
  /// In ja, this message translates to:
  /// **'この商品は見つかりません。'**
  String get gdsNotFound;

  /// No description provided for @gdsDescription.
  ///
  /// In ja, this message translates to:
  /// **'Description（英語の一般名称）'**
  String get gdsDescription;

  /// No description provided for @gdsNoDescription.
  ///
  /// In ja, this message translates to:
  /// **'まだありません'**
  String get gdsNoDescription;

  /// No description provided for @gdsHowHand.
  ///
  /// In ja, this message translates to:
  /// **'人が決めた'**
  String get gdsHowHand;

  /// No description provided for @gdsHowPl.
  ///
  /// In ja, this message translates to:
  /// **'過去の PL から'**
  String get gdsHowPl;

  /// No description provided for @gdsHowAi.
  ///
  /// In ja, this message translates to:
  /// **'AI が付けた'**
  String get gdsHowAi;

  /// No description provided for @gdsHowName.
  ///
  /// In ja, this message translates to:
  /// **'商品名の言葉から'**
  String get gdsHowName;

  /// No description provided for @gdsHowFamily.
  ///
  /// In ja, this message translates to:
  /// **'同じシリーズから'**
  String get gdsHowFamily;

  /// No description provided for @gdsFix.
  ///
  /// In ja, this message translates to:
  /// **'種類を直す'**
  String get gdsFix;

  /// No description provided for @gdsFixTitle.
  ///
  /// In ja, this message translates to:
  /// **'この商品の種類（Description）'**
  String get gdsFixTitle;

  /// No description provided for @gdsFixHelp.
  ///
  /// In ja, this message translates to:
  /// **'決めた内容は次の注文にも使います。この品番の注文明細の Description も直します。'**
  String get gdsFixHelp;

  /// No description provided for @gdsPick.
  ///
  /// In ja, this message translates to:
  /// **'種類を選ぶ'**
  String get gdsPick;

  /// No description provided for @gdsNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい種類を作る'**
  String get gdsNew;

  /// No description provided for @gdsNameEn.
  ///
  /// In ja, this message translates to:
  /// **'英語名（Description）'**
  String get gdsNameEn;

  /// No description provided for @gdsNameJa.
  ///
  /// In ja, this message translates to:
  /// **'日本語名'**
  String get gdsNameJa;

  /// No description provided for @gdsPath.
  ///
  /// In ja, this message translates to:
  /// **'上位カテゴリー（上から順に > で区切る）'**
  String get gdsPath;

  /// No description provided for @gdsPathHint.
  ///
  /// In ja, this message translates to:
  /// **'文房具 > 筆記具'**
  String get gdsPathHint;

  /// No description provided for @gdsKindTitle.
  ///
  /// In ja, this message translates to:
  /// **'種類を直す（まとめて）'**
  String get gdsKindTitle;

  /// No description provided for @gdsKindHelp.
  ///
  /// In ja, this message translates to:
  /// **'英語名を変えると、この種類の注文明細の Description もまとめて変わります。'**
  String get gdsKindHelp;

  /// No description provided for @gdsSaved.
  ///
  /// In ja, this message translates to:
  /// **'直しました'**
  String get gdsSaved;

  /// No description provided for @gdsCarton.
  ///
  /// In ja, this message translates to:
  /// **'外箱'**
  String get gdsCarton;

  /// No description provided for @gdsCartonPcs.
  ///
  /// In ja, this message translates to:
  /// **'1箱 {n} 個'**
  String gdsCartonPcs(String n);

  /// No description provided for @gdsWeight.
  ///
  /// In ja, this message translates to:
  /// **'重さ・大きさ（1個）'**
  String get gdsWeight;

  /// No description provided for @gdsUnknownValue.
  ///
  /// In ja, this message translates to:
  /// **'分かっていません'**
  String get gdsUnknownValue;

  /// No description provided for @gdsOrders.
  ///
  /// In ja, this message translates to:
  /// **'この商品の注文'**
  String get gdsOrders;

  /// No description provided for @gdsNoOrders.
  ///
  /// In ja, this message translates to:
  /// **'システムの注文にはまだありません（過去の PL で見つけた商品です）。'**
  String get gdsNoOrders;

  /// No description provided for @gdsCatalogs.
  ///
  /// In ja, this message translates to:
  /// **'載っているカタログ'**
  String get gdsCatalogs;

  /// No description provided for @gdsPlSeen.
  ///
  /// In ja, this message translates to:
  /// **'過去の PL で {n} 回'**
  String gdsPlSeen(String n);

  /// No description provided for @gdsSame.
  ///
  /// In ja, this message translates to:
  /// **'同じ種類の商品を樹形図で見る'**
  String get gdsSame;

  /// No description provided for @gdsCategory.
  ///
  /// In ja, this message translates to:
  /// **'上位カテゴリー'**
  String get gdsCategory;

  /// No description provided for @dscMissing.
  ///
  /// In ja, this message translates to:
  /// **'Description（英語の一般名称）が無い商品が {n} 行あります'**
  String dscMissing(String n);

  /// No description provided for @dscFilling.
  ///
  /// In ja, this message translates to:
  /// **'Description の無い {n} 行に、AI で英語名を付けています…'**
  String dscFilling(String n);

  /// No description provided for @paiExcel.
  ///
  /// In ja, this message translates to:
  /// **'Excel で確認'**
  String get paiExcel;

  /// No description provided for @paiOffice.
  ///
  /// In ja, this message translates to:
  /// **'ONLYOFFICE で確認'**
  String get paiOffice;

  /// No description provided for @paiCheckNote.
  ///
  /// In ja, this message translates to:
  /// **'確認用のファイルです。開いても出庫の予定は保存されません。「自社書式」のシートは、過去の PL と同じ箱番号ごとの並びです。'**
  String get paiCheckNote;

  /// No description provided for @paiCheckFile.
  ///
  /// In ja, this message translates to:
  /// **'PL確認用'**
  String get paiCheckFile;

  /// No description provided for @hplSheet.
  ///
  /// In ja, this message translates to:
  /// **'箱ごと（自社書式）'**
  String get hplSheet;

  /// No description provided for @hplTodoSheet.
  ///
  /// In ja, this message translates to:
  /// **'確認すること'**
  String get hplTodoSheet;

  /// No description provided for @hplMixed.
  ///
  /// In ja, this message translates to:
  /// **'端数の詰め合わせ'**
  String get hplMixed;

  /// No description provided for @hplPart.
  ///
  /// In ja, this message translates to:
  /// **'端数'**
  String get hplPart;

  /// No description provided for @hplNoPcs.
  ///
  /// In ja, this message translates to:
  /// **'入数が不明（箱数は未計算）'**
  String get hplNoPcs;

  /// No description provided for @hplFamily.
  ///
  /// In ja, this message translates to:
  /// **'箱は同じシリーズから'**
  String get hplFamily;

  /// No description provided for @hplEstimate.
  ///
  /// In ja, this message translates to:
  /// **'箱は AI の見積もり'**
  String get hplEstimate;

  /// No description provided for @hplBox.
  ///
  /// In ja, this message translates to:
  /// **'箱番号'**
  String get hplBox;

  /// No description provided for @hplBoxes.
  ///
  /// In ja, this message translates to:
  /// **'箱量'**
  String get hplBoxes;

  /// No description provided for @hplName.
  ///
  /// In ja, this message translates to:
  /// **'品名'**
  String get hplName;

  /// No description provided for @hplVolume.
  ///
  /// In ja, this message translates to:
  /// **'容積（m³）'**
  String get hplVolume;

  /// No description provided for @hplWeight.
  ///
  /// In ja, this message translates to:
  /// **'重量（kg）'**
  String get hplWeight;

  /// No description provided for @hplNameJa.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get hplNameJa;

  /// No description provided for @hplNote.
  ///
  /// In ja, this message translates to:
  /// **'備考'**
  String get hplNote;

  /// No description provided for @hplTodoWhat.
  ///
  /// In ja, this message translates to:
  /// **'何を'**
  String get hplTodoWhat;

  /// No description provided for @hplTodoWhere.
  ///
  /// In ja, this message translates to:
  /// **'どの商品'**
  String get hplTodoWhere;

  /// No description provided for @hplTodoFix.
  ///
  /// In ja, this message translates to:
  /// **'どう直すか'**
  String get hplTodoFix;

  /// No description provided for @hplTodoDesc.
  ///
  /// In ja, this message translates to:
  /// **'Description が無い'**
  String get hplTodoDesc;

  /// No description provided for @hplTodoDescFix.
  ///
  /// In ja, this message translates to:
  /// **'「商品の樹形図」で種類を決める、または「英語名を付ける」を押す'**
  String get hplTodoDescFix;

  /// No description provided for @hplTodoPcs.
  ///
  /// In ja, this message translates to:
  /// **'入数・箱サイズが不明'**
  String get hplTodoPcs;

  /// No description provided for @hplTodoPcsFix.
  ///
  /// In ja, this message translates to:
  /// **'「外箱」で 1箱の個数・サイズ・重さを入れる'**
  String get hplTodoPcsFix;

  /// No description provided for @hplTodoWeight.
  ///
  /// In ja, this message translates to:
  /// **'重さが不明'**
  String get hplTodoWeight;

  /// No description provided for @hplTodoWeightFix.
  ///
  /// In ja, this message translates to:
  /// **'「重さを探す」を押す、または 1箱の重さを「外箱」に入れる'**
  String get hplTodoWeightFix;

  /// No description provided for @hplTodoOk.
  ///
  /// In ja, this message translates to:
  /// **'確認することはありません'**
  String get hplTodoOk;

  /// No description provided for @plkLearn.
  ///
  /// In ja, this message translates to:
  /// **'完了した PL をまとめて学習'**
  String get plkLearn;

  /// No description provided for @plkLearnHelp.
  ///
  /// In ja, this message translates to:
  /// **'出荷が終わった PL（Excel）を何枚でも選べます。1箱の入数・サイズ・重さ、Description、箱の並べ方を覚えて、次の提案に使います。'**
  String get plkLearnHelp;

  /// No description provided for @plkBusy.
  ///
  /// In ja, this message translates to:
  /// **'読み取り中… {n} / {total}'**
  String plkBusy(String n, String total);

  /// No description provided for @plkDone.
  ///
  /// In ja, this message translates to:
  /// **'{files} 枚の PL を学習しました'**
  String plkDone(String files);

  /// No description provided for @plkDoneBody.
  ///
  /// In ja, this message translates to:
  /// **'外箱 {cartons} 品番・Description {names} 品番'**
  String plkDoneBody(String cartons, String names);

  /// No description provided for @plkBad.
  ///
  /// In ja, this message translates to:
  /// **'読めなかったファイル（品番と数量の見出しが見つからない）: {files}'**
  String plkBad(String files);

  /// No description provided for @plkNoPallet.
  ///
  /// In ja, this message translates to:
  /// **'パレットの記載なし・{n} 箱'**
  String plkNoPallet(String n);

  /// No description provided for @etButton.
  ///
  /// In ja, this message translates to:
  /// **'輸出の書類一式（注文・請求書との対応表）'**
  String get etButton;

  /// No description provided for @etPeriodButton.
  ///
  /// In ja, this message translates to:
  /// **'還付用の一覧（期間）'**
  String get etPeriodButton;

  /// No description provided for @etPeriodPick.
  ///
  /// In ja, this message translates to:
  /// **'課税期間を選ぶ'**
  String get etPeriodPick;

  /// No description provided for @etPeriodDone.
  ///
  /// In ja, this message translates to:
  /// **'還付用の一覧を作りました'**
  String get etPeriodDone;

  /// No description provided for @etPeriod.
  ///
  /// In ja, this message translates to:
  /// **'期間 {from} 〜 {to}'**
  String etPeriod(String from, String to);

  /// No description provided for @etSheetExport.
  ///
  /// In ja, this message translates to:
  /// **'輸出の概要'**
  String get etSheetExport;

  /// No description provided for @etSheetTrace.
  ///
  /// In ja, this message translates to:
  /// **'対応表'**
  String get etSheetTrace;

  /// No description provided for @etSheetByOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文ごと'**
  String get etSheetByOrder;

  /// No description provided for @etSheetBySupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごと'**
  String get etSheetBySupplier;

  /// No description provided for @etSheetExports.
  ///
  /// In ja, this message translates to:
  /// **'輸出の一覧'**
  String get etSheetExports;

  /// No description provided for @etSheetByCustomer.
  ///
  /// In ja, this message translates to:
  /// **'輸出先ごとの合計'**
  String get etSheetByCustomer;

  /// No description provided for @etSheetPurchases.
  ///
  /// In ja, this message translates to:
  /// **'仕入の一覧'**
  String get etSheetPurchases;

  /// No description provided for @etSheetPurchasesBy.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごとの合計'**
  String get etSheetPurchasesBy;

  /// No description provided for @etColValue.
  ///
  /// In ja, this message translates to:
  /// **'内容'**
  String get etColValue;

  /// No description provided for @etShipNo.
  ///
  /// In ja, this message translates to:
  /// **'出庫番号'**
  String get etShipNo;

  /// No description provided for @etInvNo.
  ///
  /// In ja, this message translates to:
  /// **'インボイス番号'**
  String get etInvNo;

  /// No description provided for @etShippedOn.
  ///
  /// In ja, this message translates to:
  /// **'出荷日'**
  String get etShippedOn;

  /// No description provided for @etConsignee.
  ///
  /// In ja, this message translates to:
  /// **'輸出先'**
  String get etConsignee;

  /// No description provided for @etOrders.
  ///
  /// In ja, this message translates to:
  /// **'入っている注文'**
  String get etOrders;

  /// No description provided for @etInvTotal.
  ///
  /// In ja, this message translates to:
  /// **'インボイスの合計（円）'**
  String get etInvTotal;

  /// No description provided for @etPermitTotal.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書の金額（円）'**
  String get etPermitTotal;

  /// No description provided for @etCost.
  ///
  /// In ja, this message translates to:
  /// **'仕入の合計（税抜・円）'**
  String get etCost;

  /// No description provided for @etNotKnown.
  ///
  /// In ja, this message translates to:
  /// **'不明（ファイル名に金額がない、またはファイルがない）'**
  String get etNotKnown;

  /// No description provided for @etPermitLow.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書の金額が仕入の合計より低いです。理由を説明できる資料を残してください'**
  String get etPermitLow;

  /// No description provided for @etPermitDiffers.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書の金額がインボイスの合計と違う'**
  String get etPermitDiffers;

  /// No description provided for @etTotal.
  ///
  /// In ja, this message translates to:
  /// **'合計'**
  String get etTotal;

  /// No description provided for @etNone.
  ///
  /// In ja, this message translates to:
  /// **'なし'**
  String get etNone;

  /// No description provided for @etColDescription.
  ///
  /// In ja, this message translates to:
  /// **'Description'**
  String get etColDescription;

  /// No description provided for @etColCode.
  ///
  /// In ja, this message translates to:
  /// **'品番'**
  String get etColCode;

  /// No description provided for @etColName.
  ///
  /// In ja, this message translates to:
  /// **'商品名'**
  String get etColName;

  /// No description provided for @etColQty.
  ///
  /// In ja, this message translates to:
  /// **'出荷数'**
  String get etColQty;

  /// No description provided for @etColOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文番号'**
  String get etColOrder;

  /// No description provided for @etColCase.
  ///
  /// In ja, this message translates to:
  /// **'案件番号'**
  String get etColCase;

  /// No description provided for @etColSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get etColSupplier;

  /// No description provided for @etColBill.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書番号'**
  String get etColBill;

  /// No description provided for @etColBillDay.
  ///
  /// In ja, this message translates to:
  /// **'請求日'**
  String get etColBillDay;

  /// No description provided for @etColPaidDay.
  ///
  /// In ja, this message translates to:
  /// **'支払日'**
  String get etColPaidDay;

  /// No description provided for @etColPrice.
  ///
  /// In ja, this message translates to:
  /// **'仕入単価（税抜）'**
  String get etColPrice;

  /// No description provided for @etColAmount.
  ///
  /// In ja, this message translates to:
  /// **'仕入金額（税抜）'**
  String get etColAmount;

  /// No description provided for @etColAmountTax.
  ///
  /// In ja, this message translates to:
  /// **'請求額（税込）'**
  String get etColAmountTax;

  /// No description provided for @etColLines.
  ///
  /// In ja, this message translates to:
  /// **'行数'**
  String get etColLines;

  /// No description provided for @etColCount.
  ///
  /// In ja, this message translates to:
  /// **'件数'**
  String get etColCount;

  /// No description provided for @etColRegNo.
  ///
  /// In ja, this message translates to:
  /// **'登録番号（T＋13桁）'**
  String get etColRegNo;

  /// No description provided for @etColFile.
  ///
  /// In ja, this message translates to:
  /// **'請求書のファイル'**
  String get etColFile;

  /// No description provided for @etNoOrigin.
  ///
  /// In ja, this message translates to:
  /// **'元の注文が見つからない商品'**
  String get etNoOrigin;

  /// No description provided for @etNoRegNo.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の登録番号（請求書で確かめる）'**
  String get etNoRegNo;

  /// No description provided for @etNoDay.
  ///
  /// In ja, this message translates to:
  /// **'請求日が入っていない（期間に入るか確かめる）'**
  String get etNoDay;

  /// No description provided for @etNoAmount.
  ///
  /// In ja, this message translates to:
  /// **'請求額が入っていない'**
  String get etNoAmount;

  /// No description provided for @etAbout1.
  ///
  /// In ja, this message translates to:
  /// **'1回の輸出の書類（インボイス・PL・輸出許可通知書・B/L）と、その中に入っている全部の注文の仕入の書類をまとめたものです。'**
  String get etAbout1;

  /// No description provided for @etAbout2.
  ///
  /// In ja, this message translates to:
  /// **'「対応表」の請求書番号は、その案件に登録された請求書です。案件に請求書が2枚以上あるときは並べて書いています。'**
  String get etAbout2;

  /// No description provided for @etAbout3.
  ///
  /// In ja, this message translates to:
  /// **'消費税の還付は、注文ごとではなく課税期間ごとに申告します。仕入の一覧は、まだ輸出していない商品の分も含みます。'**
  String get etAbout3;

  /// No description provided for @etAbout4.
  ///
  /// In ja, this message translates to:
  /// **'仕入の一覧は請求日で期間を分けています。控除の時期は原則として商品を受け取った日なので、期間の境目の請求書は納品日を確かめてください。'**
  String get etAbout4;

  /// No description provided for @etAbout5.
  ///
  /// In ja, this message translates to:
  /// **'このシステムに登録した請求書と出庫だけが入ります。運賃・家賃・通関手数料などの経費は入っていません。'**
  String get etAbout5;

  /// No description provided for @etAlsoOrders.
  ///
  /// In ja, this message translates to:
  /// **'この輸出にはほかの注文の商品も入っています（インボイスの金額は全体の合計）。注文ごとの内訳は出庫の「輸出の書類一式」で確認できます'**
  String get etAlsoOrders;

  /// No description provided for @suaRegNo.
  ///
  /// In ja, this message translates to:
  /// **'登録番号を入れる'**
  String get suaRegNo;

  /// No description provided for @suaRegNoLabel.
  ///
  /// In ja, this message translates to:
  /// **'登録番号（T＋13桁）'**
  String get suaRegNoLabel;

  /// No description provided for @suaRegNoHelp.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の請求書に書いてあります。空にすると消えます'**
  String get suaRegNoHelp;

  /// No description provided for @suaRegNoWrong.
  ///
  /// In ja, this message translates to:
  /// **'数字が13桁ではありません'**
  String get suaRegNoWrong;

  /// No description provided for @suaRegNoShow.
  ///
  /// In ja, this message translates to:
  /// **'登録番号 {no}'**
  String suaRegNoShow(String no);

  /// No description provided for @inpButton.
  ///
  /// In ja, this message translates to:
  /// **'インボイス単価を直す'**
  String get inpButton;

  /// No description provided for @inpButtonN.
  ///
  /// In ja, this message translates to:
  /// **'インボイス単価を直す（{n} 品 変更済み）'**
  String inpButtonN(String n);

  /// No description provided for @inpTitle.
  ///
  /// In ja, this message translates to:
  /// **'インボイス単価'**
  String get inpTitle;

  /// No description provided for @inpAbout.
  ///
  /// In ja, this message translates to:
  /// **'空欄は仕入原価と同じ単価です。ここで直しても仕入の単価は変わりません。'**
  String get inpAbout;

  /// No description provided for @inpSearch.
  ///
  /// In ja, this message translates to:
  /// **'品名・品番・JAN・仕入の案件で絞り込む'**
  String get inpSearch;

  /// No description provided for @inpAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get inpAll;

  /// No description provided for @inpNoName.
  ///
  /// In ja, this message translates to:
  /// **'英語名なし'**
  String get inpNoName;

  /// No description provided for @inpTargetShown.
  ///
  /// In ja, this message translates to:
  /// **'一括の対象: 表示中の {n} 品'**
  String inpTargetShown(String n);

  /// No description provided for @inpTargetPicked.
  ///
  /// In ja, this message translates to:
  /// **'一括の対象: 選んだ {n} 品'**
  String inpTargetPicked(String n);

  /// No description provided for @inpPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価'**
  String get inpPrice;

  /// No description provided for @inpSetPrice.
  ///
  /// In ja, this message translates to:
  /// **'この単価にする'**
  String get inpSetPrice;

  /// No description provided for @inpRate.
  ///
  /// In ja, this message translates to:
  /// **'倍率'**
  String get inpRate;

  /// No description provided for @inpSetRate.
  ///
  /// In ja, this message translates to:
  /// **'仕入原価 × 倍率'**
  String get inpSetRate;

  /// No description provided for @inpReset.
  ///
  /// In ja, this message translates to:
  /// **'仕入原価に戻す'**
  String get inpReset;

  /// No description provided for @inpPaste.
  ///
  /// In ja, this message translates to:
  /// **'Excel から貼り付け'**
  String get inpPaste;

  /// No description provided for @inpPasteAbout.
  ///
  /// In ja, this message translates to:
  /// **'Excel の「品番（または JAN）」と「単価」の列をコピーして貼り付けてください。'**
  String get inpPasteAbout;

  /// No description provided for @inpPasteOk.
  ///
  /// In ja, this message translates to:
  /// **'単価を入れる'**
  String get inpPasteOk;

  /// No description provided for @inpPasted.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品に単価を入れました'**
  String inpPasted(String n);

  /// No description provided for @inpNotFound.
  ///
  /// In ja, this message translates to:
  /// **'見つからない・読めない行: {t}'**
  String inpNotFound(String t);

  /// No description provided for @inpNoCost.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品は仕入原価がわからないので、そのままです'**
  String inpNoCost(String n);

  /// No description provided for @inpUndo.
  ///
  /// In ja, this message translates to:
  /// **'1つ前に戻す'**
  String get inpUndo;

  /// No description provided for @inpCost.
  ///
  /// In ja, this message translates to:
  /// **'仕入原価 {p}'**
  String inpCost(String p);

  /// No description provided for @inpAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額 {p}'**
  String inpAmount(String p);

  /// No description provided for @inpWrong.
  ///
  /// In ja, this message translates to:
  /// **'数字を確認'**
  String get inpWrong;

  /// No description provided for @inpTotals.
  ///
  /// In ja, this message translates to:
  /// **'インボイス合計 {inv} 円 ／ 仕入原価の合計 {cost} 円'**
  String inpTotals(String inv, String cost);

  /// No description provided for @inpBelow.
  ///
  /// In ja, this message translates to:
  /// **'仕入原価より安い商品が {n} 品あります。理由を説明できる資料を残してください'**
  String inpBelow(String n);

  /// No description provided for @inpRemake.
  ///
  /// In ja, this message translates to:
  /// **'インボイス単価を保存しました。インボイスはもう一度作ってください'**
  String get inpRemake;

  /// No description provided for @etColInvPrice.
  ///
  /// In ja, this message translates to:
  /// **'インボイス単価'**
  String get etColInvPrice;

  /// No description provided for @etColInvAmount.
  ///
  /// In ja, this message translates to:
  /// **'インボイス金額'**
  String get etColInvAmount;

  /// No description provided for @mnMakePl.
  ///
  /// In ja, this message translates to:
  /// **'PLを作る・確認'**
  String get mnMakePl;

  /// No description provided for @mnMakeInv.
  ///
  /// In ja, this message translates to:
  /// **'INVを作る・確認'**
  String get mnMakeInv;

  /// No description provided for @mnAddPapers.
  ///
  /// In ja, this message translates to:
  /// **'届いた書類を入れる'**
  String get mnAddPapers;

  /// No description provided for @mnReadFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを読む'**
  String get mnReadFile;

  /// No description provided for @mnFromPc.
  ///
  /// In ja, this message translates to:
  /// **'このパソコンのファイルから'**
  String get mnFromPc;

  /// No description provided for @mnMore.
  ///
  /// In ja, this message translates to:
  /// **'ほかの操作'**
  String get mnMore;

  /// No description provided for @mfTrialGroup.
  ///
  /// In ja, this message translates to:
  /// **'試験版'**
  String get mfTrialGroup;

  /// No description provided for @mfNav.
  ///
  /// In ja, this message translates to:
  /// **'お金の流れ'**
  String get mfNav;

  /// No description provided for @mfNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'振込がどの請求書・どの注文の分かを1つの表で見る（試験版）'**
  String get mfNavHelp;

  /// No description provided for @mfTrial.
  ///
  /// In ja, this message translates to:
  /// **'試験版です。今までの「請求書（仕入先）」「支払待ち」もそのまま使えます。どちらで記録しても同じデータです。'**
  String get mfTrial;

  /// No description provided for @mfAdd.
  ///
  /// In ja, this message translates to:
  /// **'振込を入れる'**
  String get mfAdd;

  /// No description provided for @mfAddDrop.
  ///
  /// In ja, this message translates to:
  /// **'ここに振込控えを置く'**
  String get mfAddDrop;

  /// No description provided for @mfAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get mfAll;

  /// No description provided for @mfLook.
  ///
  /// In ja, this message translates to:
  /// **'要確認 {n}'**
  String mfLook(String n);

  /// No description provided for @mfUnpaid.
  ///
  /// In ja, this message translates to:
  /// **'未払い {n}'**
  String mfUnpaid(String n);

  /// No description provided for @mfUnpaidTotal.
  ///
  /// In ja, this message translates to:
  /// **'未払い合計 ¥{amount}'**
  String mfUnpaidTotal(String amount);

  /// No description provided for @mfAnySupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先すべて'**
  String get mfAnySupplier;

  /// No description provided for @mfSearch.
  ///
  /// In ja, this message translates to:
  /// **'金額・番号・仕入先・ファイル名'**
  String get mfSearch;

  /// No description provided for @mfColTransfer.
  ///
  /// In ja, this message translates to:
  /// **'振込'**
  String get mfColTransfer;

  /// No description provided for @mfColBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get mfColBill;

  /// No description provided for @mfColOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get mfColOrder;

  /// No description provided for @mfColState.
  ///
  /// In ja, this message translates to:
  /// **'状態'**
  String get mfColState;

  /// No description provided for @mfNotPaid.
  ///
  /// In ja, this message translates to:
  /// **'まだ払っていない'**
  String get mfNotPaid;

  /// No description provided for @mfNoSlip.
  ///
  /// In ja, this message translates to:
  /// **'支払済み（振込の記録なし）'**
  String get mfNoSlip;

  /// No description provided for @mfLeft.
  ///
  /// In ja, this message translates to:
  /// **'請求書が決まっていない残り ¥{amount}'**
  String mfLeft(String amount);

  /// No description provided for @mfNoBill.
  ///
  /// In ja, this message translates to:
  /// **'どの請求書の分かまだ決まっていません'**
  String get mfNoBill;

  /// No description provided for @mfPart.
  ///
  /// In ja, this message translates to:
  /// **'このうち ¥{part}'**
  String mfPart(String part);

  /// No description provided for @mfTogether.
  ///
  /// In ja, this message translates to:
  /// **'{n}件の請求書をまとめて支払い'**
  String mfTogether(String n);

  /// No description provided for @mfOverPaid.
  ///
  /// In ja, this message translates to:
  /// **'払いすぎ'**
  String get mfOverPaid;

  /// No description provided for @mfLate.
  ///
  /// In ja, this message translates to:
  /// **'期日を過ぎた'**
  String get mfLate;

  /// No description provided for @mfTaxOff.
  ///
  /// In ja, this message translates to:
  /// **'明細と金額が合わない'**
  String get mfTaxOff;

  /// No description provided for @mfStray.
  ///
  /// In ja, this message translates to:
  /// **'注文にない商品 {n}点'**
  String mfStray(String n);

  /// No description provided for @mfNoAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額が未入力'**
  String get mfNoAmount;

  /// No description provided for @mfRest.
  ///
  /// In ja, this message translates to:
  /// **'未払い ¥{amount}'**
  String mfRest(String amount);

  /// No description provided for @mfShort.
  ///
  /// In ja, this message translates to:
  /// **'請求済みで未納 {n}点'**
  String mfShort(String n);

  /// No description provided for @mfUnsure.
  ///
  /// In ja, this message translates to:
  /// **'注文は目星 {n}点'**
  String mfUnsure(String n);

  /// No description provided for @mfNoOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文につながっていない'**
  String get mfNoOrder;

  /// No description provided for @mfFine.
  ///
  /// In ja, this message translates to:
  /// **'一致'**
  String get mfFine;

  /// No description provided for @mfNothing.
  ///
  /// In ja, this message translates to:
  /// **'当てはまるものはありません'**
  String get mfNothing;

  /// No description provided for @mfRechoose.
  ///
  /// In ja, this message translates to:
  /// **'請求書を選び直す'**
  String get mfRechoose;

  /// No description provided for @mfSlip.
  ///
  /// In ja, this message translates to:
  /// **'振込控えを保存'**
  String get mfSlip;

  /// No description provided for @mfVoid.
  ///
  /// In ja, this message translates to:
  /// **'この振込の記録を取り消す'**
  String get mfVoid;

  /// No description provided for @mfVoidAsk.
  ///
  /// In ja, this message translates to:
  /// **'¥{amount} の振込の記録を取り消し、請求書を未払いに戻しますか？'**
  String mfVoidAsk(String amount);

  /// No description provided for @mfVoided.
  ///
  /// In ja, this message translates to:
  /// **'振込の記録を取り消しました'**
  String get mfVoided;

  /// No description provided for @mfPick.
  ///
  /// In ja, this message translates to:
  /// **'振込控えを選ぶ（任意）'**
  String get mfPick;

  /// No description provided for @mfAmount.
  ///
  /// In ja, this message translates to:
  /// **'振り込んだ金額'**
  String get mfAmount;

  /// No description provided for @mfDay.
  ///
  /// In ja, this message translates to:
  /// **'振込日'**
  String get mfDay;

  /// No description provided for @mfWhich.
  ///
  /// In ja, this message translates to:
  /// **'どの請求書の支払いですか？'**
  String get mfWhich;

  /// No description provided for @mfOneFit.
  ///
  /// In ja, this message translates to:
  /// **'金額がぴったり合う請求書が見つかりました'**
  String get mfOneFit;

  /// No description provided for @mfManyFits.
  ///
  /// In ja, this message translates to:
  /// **'候補が複数あります（{n}通り）。合っているものを選んでください'**
  String mfManyFits(String n);

  /// No description provided for @mfFitsShown.
  ///
  /// In ja, this message translates to:
  /// **'近い順に{n}通りだけ表示しています'**
  String mfFitsShown(String n);

  /// No description provided for @mfNoFit.
  ///
  /// In ja, this message translates to:
  /// **'ぴったり合う組み合わせはありません。下から選ぶか、請求書なしで残せます'**
  String get mfNoFit;

  /// No description provided for @mfByHand.
  ///
  /// In ja, this message translates to:
  /// **'自分で選ぶ（未払い {n}件）'**
  String mfByHand(String n);

  /// No description provided for @mfOrdersOf.
  ///
  /// In ja, this message translates to:
  /// **'注文 {orders}'**
  String mfOrdersOf(String orders);

  /// No description provided for @mfSpread.
  ///
  /// In ja, this message translates to:
  /// **'{bill} に ¥{amount}'**
  String mfSpread(String bill, String amount);

  /// No description provided for @mfRecord.
  ///
  /// In ja, this message translates to:
  /// **'この内容で記録'**
  String get mfRecord;

  /// No description provided for @mfKeepNoBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書なしで残す'**
  String get mfKeepNoBill;

  /// No description provided for @mfRecorded.
  ///
  /// In ja, this message translates to:
  /// **'振込 ¥{amount} を記録しました'**
  String mfRecorded(String amount);

  /// No description provided for @mfTwiceAsk.
  ///
  /// In ja, this message translates to:
  /// **'同じ日・同じ金額の振込がもう記録されています。別の振込として記録しますか？'**
  String get mfTwiceAsk;

  /// No description provided for @mfTwiceYes.
  ///
  /// In ja, this message translates to:
  /// **'別の振込として記録'**
  String get mfTwiceYes;

  /// No description provided for @mfTwiceNote.
  ///
  /// In ja, this message translates to:
  /// **'同じ日・同じ金額の振込が記録済みです'**
  String get mfTwiceNote;

  /// No description provided for @mfRefund.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名では返金のようです。振込ではなく返金なら、ここでは記録しないでください'**
  String get mfRefund;

  /// No description provided for @mfErrTooMuch.
  ///
  /// In ja, this message translates to:
  /// **'請求書に入れた合計が、振り込んだ金額を超えています'**
  String get mfErrTooMuch;

  /// No description provided for @mfErrGone.
  ///
  /// In ja, this message translates to:
  /// **'この振込の記録は取り消されています'**
  String get mfErrGone;

  /// No description provided for @mfErrAmountDay.
  ///
  /// In ja, this message translates to:
  /// **'金額と振込日を入れてください'**
  String get mfErrAmountDay;

  /// No description provided for @ibxNav.
  ///
  /// In ja, this message translates to:
  /// **'書類を入れる'**
  String get ibxNav;

  /// No description provided for @ibxNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'注文・回答・納品・請求・振込・輸出の書類を、種類を気にせずまとめて入れる（試験版）'**
  String get ibxNavHelp;

  /// No description provided for @ibxTrial.
  ///
  /// In ja, this message translates to:
  /// **'試験版です。今までの入れ方もそのまま使えます。ここではファイル名と中の文字から行き先の候補を出すだけで、保存は次の画面で確認してからです。'**
  String get ibxTrial;

  /// No description provided for @ibxDrop.
  ///
  /// In ja, this message translates to:
  /// **'ここにファイルを置く（いくつでも）'**
  String get ibxDrop;

  /// No description provided for @ibxPick.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを選ぶ'**
  String get ibxPick;

  /// No description provided for @ibxKinds.
  ///
  /// In ja, this message translates to:
  /// **'注文・回答・納品書・請求書・振込控え・PL・INV・輸出許可・B/L'**
  String get ibxKinds;

  /// No description provided for @ibxKind.
  ///
  /// In ja, this message translates to:
  /// **'書類の種類'**
  String get ibxKind;

  /// No description provided for @ibxOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文'**
  String get ibxOrder;

  /// No description provided for @ibxAnswer.
  ///
  /// In ja, this message translates to:
  /// **'仕入先の回答'**
  String get ibxAnswer;

  /// No description provided for @ibxReply.
  ///
  /// In ja, this message translates to:
  /// **'最終案（こちらの返信）'**
  String get ibxReply;

  /// No description provided for @ibxConfirm.
  ///
  /// In ja, this message translates to:
  /// **'正式発注'**
  String get ibxConfirm;

  /// No description provided for @ibxDelivery.
  ///
  /// In ja, this message translates to:
  /// **'納品書・納品明細'**
  String get ibxDelivery;

  /// No description provided for @ibxBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get ibxBill;

  /// No description provided for @ibxTransfer.
  ///
  /// In ja, this message translates to:
  /// **'振込控え'**
  String get ibxTransfer;

  /// No description provided for @ibxPl.
  ///
  /// In ja, this message translates to:
  /// **'パッキングリスト'**
  String get ibxPl;

  /// No description provided for @ibxInv.
  ///
  /// In ja, this message translates to:
  /// **'インボイス'**
  String get ibxInv;

  /// No description provided for @ibxPermit.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書'**
  String get ibxPermit;

  /// No description provided for @ibxBl.
  ///
  /// In ja, this message translates to:
  /// **'B/L・AWB'**
  String get ibxBl;

  /// No description provided for @ibxSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先'**
  String get ibxSupplier;

  /// No description provided for @ibxCase.
  ///
  /// In ja, this message translates to:
  /// **'どの注文の分か'**
  String get ibxCase;

  /// No description provided for @ibxShipment.
  ///
  /// In ja, this message translates to:
  /// **'どの出庫の分か'**
  String get ibxShipment;

  /// No description provided for @ibxGuess.
  ///
  /// In ja, this message translates to:
  /// **'目星です。合っているか確かめてください'**
  String get ibxGuess;

  /// No description provided for @ibxNoKind.
  ///
  /// In ja, this message translates to:
  /// **'種類が分かりません。選んでください'**
  String get ibxNoKind;

  /// No description provided for @ibxNoCase.
  ///
  /// In ja, this message translates to:
  /// **'当てはまる注文が見つかりません'**
  String get ibxNoCase;

  /// No description provided for @ibxNoShipment.
  ///
  /// In ja, this message translates to:
  /// **'出庫がまだありません'**
  String get ibxNoShipment;

  /// No description provided for @ibxGoRead.
  ///
  /// In ja, this message translates to:
  /// **'読み取って確認'**
  String get ibxGoRead;

  /// No description provided for @ibxGoPay.
  ///
  /// In ja, this message translates to:
  /// **'請求書と合わせる'**
  String get ibxGoPay;

  /// No description provided for @ibxGoKeep.
  ///
  /// In ja, this message translates to:
  /// **'出庫に入れる'**
  String get ibxGoKeep;

  /// No description provided for @ibxSorting.
  ///
  /// In ja, this message translates to:
  /// **'種類を調べています'**
  String get ibxSorting;

  /// No description provided for @ibxDone.
  ///
  /// In ja, this message translates to:
  /// **'記録しました'**
  String get ibxDone;

  /// No description provided for @ibxOpen.
  ///
  /// In ja, this message translates to:
  /// **'開く'**
  String get ibxOpen;

  /// No description provided for @ibxRemove.
  ///
  /// In ja, this message translates to:
  /// **'この一覧から外す'**
  String get ibxRemove;

  /// No description provided for @ibxClearDone.
  ///
  /// In ja, this message translates to:
  /// **'済んだものを外す'**
  String get ibxClearDone;

  /// No description provided for @ibxLeft.
  ///
  /// In ja, this message translates to:
  /// **'残り {n}件'**
  String ibxLeft(String n);

  /// No description provided for @mfChoose.
  ///
  /// In ja, this message translates to:
  /// **'請求書を選ぶ'**
  String get mfChoose;

  /// No description provided for @mnRegister.
  ///
  /// In ja, this message translates to:
  /// **'登録する'**
  String get mnRegister;

  /// No description provided for @mnSelect.
  ///
  /// In ja, this message translates to:
  /// **'まとめて選ぶ'**
  String get mnSelect;

  /// No description provided for @mnUseFor.
  ///
  /// In ja, this message translates to:
  /// **'使い道を変える'**
  String get mnUseFor;

  /// No description provided for @mnAudience.
  ///
  /// In ja, this message translates to:
  /// **'社外用・社内用'**
  String get mnAudience;

  /// No description provided for @odtTodo.
  ///
  /// In ja, this message translates to:
  /// **'やること'**
  String get odtTodo;

  /// No description provided for @odtProducts.
  ///
  /// In ja, this message translates to:
  /// **'商品 {n}'**
  String odtProducts(String n);

  /// No description provided for @odtSuppliers.
  ///
  /// In ja, this message translates to:
  /// **'仕入先・注文の内容'**
  String get odtSuppliers;

  /// No description provided for @odtShip.
  ///
  /// In ja, this message translates to:
  /// **'出庫・書類'**
  String get odtShip;

  /// No description provided for @odtFixRow.
  ///
  /// In ja, this message translates to:
  /// **'直す行を選ぶ'**
  String get odtFixRow;

  /// No description provided for @bmTitle.
  ///
  /// In ja, this message translates to:
  /// **'請求書の照合'**
  String get bmTitle;

  /// No description provided for @bmHelp.
  ///
  /// In ja, this message translates to:
  /// **'正式発注・納品と並べています。読み間違いは、請求数と単価をここで直せます。'**
  String get bmHelp;

  /// No description provided for @bmWait.
  ///
  /// In ja, this message translates to:
  /// **'請求書のファイルを選ぶと、ここで正式発注・納品と比べます。'**
  String get bmWait;

  /// No description provided for @bmColOrdered.
  ///
  /// In ja, this message translates to:
  /// **'正式発注'**
  String get bmColOrdered;

  /// No description provided for @bmColCame.
  ///
  /// In ja, this message translates to:
  /// **'納品'**
  String get bmColCame;

  /// No description provided for @bmColBilled.
  ///
  /// In ja, this message translates to:
  /// **'請求数'**
  String get bmColBilled;

  /// No description provided for @bmColAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額'**
  String get bmColAmount;

  /// No description provided for @bmColResult.
  ///
  /// In ja, this message translates to:
  /// **'結果'**
  String get bmColResult;

  /// No description provided for @bmMatch.
  ///
  /// In ja, this message translates to:
  /// **'一致'**
  String get bmMatch;

  /// No description provided for @bmNotCome.
  ///
  /// In ja, this message translates to:
  /// **'届いていない {n} 個も請求'**
  String bmNotCome(String n);

  /// No description provided for @bmEarly.
  ///
  /// In ja, this message translates to:
  /// **'納品前の請求'**
  String get bmEarly;

  /// No description provided for @bmOver.
  ///
  /// In ja, this message translates to:
  /// **'正式発注より {n} 個多い'**
  String bmOver(String n);

  /// No description provided for @bmPrice.
  ///
  /// In ja, this message translates to:
  /// **'注文の単価は {p}'**
  String bmPrice(String p);

  /// No description provided for @bmLess.
  ///
  /// In ja, this message translates to:
  /// **'届いた数より {n} 個少ない'**
  String bmLess(String n);

  /// No description provided for @bmStray.
  ///
  /// In ja, this message translates to:
  /// **'注文にない商品'**
  String get bmStray;

  /// No description provided for @bmMixed.
  ///
  /// In ja, this message translates to:
  /// **'同じ商品に単価が2つ'**
  String get bmMixed;

  /// No description provided for @bmOthers.
  ///
  /// In ja, this message translates to:
  /// **'ほかの請求書で {n}'**
  String bmOthers(String n);

  /// No description provided for @bmSumRed.
  ///
  /// In ja, this message translates to:
  /// **'確かめるところが {n} 件あります。支払う前に仕入先に確認してください。'**
  String bmSumRed(String n);

  /// No description provided for @bmSumEarly.
  ///
  /// In ja, this message translates to:
  /// **'まだ納品の記録がありません。納品を記録すると、届いた数とも比べます。'**
  String get bmSumEarly;

  /// No description provided for @bmSumLess.
  ///
  /// In ja, this message translates to:
  /// **'届いたのに請求されていない分があります（別の請求書で来ることがあります）。'**
  String get bmSumLess;

  /// No description provided for @bmSumOk.
  ///
  /// In ja, this message translates to:
  /// **'請求書は正式発注・納品と合っています。'**
  String get bmSumOk;

  /// No description provided for @bmSumAmount.
  ///
  /// In ja, this message translates to:
  /// **'請求金額と明細の合計が合いません。どちらかの読み間違いか、請求の間違いです。'**
  String get bmSumAmount;

  /// No description provided for @bmCountAs.
  ///
  /// In ja, this message translates to:
  /// **'「{x}」として数える'**
  String bmCountAs(String x);

  /// No description provided for @bmTakeOff.
  ///
  /// In ja, this message translates to:
  /// **'読み間違い：この行を外す'**
  String get bmTakeOff;

  /// No description provided for @bmExcept.
  ///
  /// In ja, this message translates to:
  /// **'運賃・繰越 {v} を除いて比べています'**
  String bmExcept(String v);

  /// No description provided for @bmCaseRed.
  ///
  /// In ja, this message translates to:
  /// **'請求書と納品が合わないところが {n} 件あります（請求書・支払で確認）'**
  String bmCaseRed(String n);

  /// No description provided for @hintOrdered.
  ///
  /// In ja, this message translates to:
  /// **'正式発注書を仕入先へ送り、納品書（パッキングリスト）が来たら納品を記録します。請求書が先に届いたら「ほかの段階を記録・直す」から記録できます'**
  String get hintOrdered;

  /// No description provided for @unSetTitle.
  ///
  /// In ja, this message translates to:
  /// **'未納の確認'**
  String get unSetTitle;

  /// No description provided for @unSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'品番・JAN・商品名・仕入先・注文番号で探す'**
  String get unSearchHint;

  /// No description provided for @unFOpen.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない'**
  String get unFOpen;

  /// No description provided for @unFPast.
  ///
  /// In ja, this message translates to:
  /// **'目安日を過ぎた'**
  String get unFPast;

  /// No description provided for @unFLater.
  ///
  /// In ja, this message translates to:
  /// **'あとから届いた'**
  String get unFLater;

  /// No description provided for @unFCancelled.
  ///
  /// In ja, this message translates to:
  /// **'キャンセルした'**
  String get unFCancelled;

  /// No description provided for @unFAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get unFAll;

  /// No description provided for @unFDone.
  ///
  /// In ja, this message translates to:
  /// **'届いた'**
  String get unFDone;

  /// No description provided for @unFStopped.
  ///
  /// In ja, this message translates to:
  /// **'届かないまま終了'**
  String get unFStopped;

  /// No description provided for @unROpen.
  ///
  /// In ja, this message translates to:
  /// **'納品の数が、正式発注の数（確定）より少ない商品です。1つも届いていない商品も、一部だけ届いた商品も出ます。完了した注文は出ません。'**
  String get unROpen;

  /// No description provided for @unRPast.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない商品のうち、注文日から {days} 日を過ぎた商品です。仕入先に確認してください。'**
  String unRPast(String days);

  /// No description provided for @unRLater.
  ///
  /// In ja, this message translates to:
  /// **'1回目の納品では足りず、2回目以降で全部そろった商品です。'**
  String get unRLater;

  /// No description provided for @unRCancelled.
  ///
  /// In ja, this message translates to:
  /// **'届かなかった数をキャンセルした商品です。'**
  String get unRCancelled;

  /// No description provided for @unRAll.
  ///
  /// In ja, this message translates to:
  /// **'注文が決まった商品をすべて出します。届いたかどうかは、左の状態と納品日で確かめてください。'**
  String get unRAll;

  /// No description provided for @unLineCame.
  ///
  /// In ja, this message translates to:
  /// **'{date} に {qty}'**
  String unLineCame(String date, String qty);

  /// No description provided for @unLineNever.
  ///
  /// In ja, this message translates to:
  /// **'納品の記録なし'**
  String get unLineNever;

  /// No description provided for @unElsewhere.
  ///
  /// In ja, this message translates to:
  /// **'ほかの状態には {n} 件あります'**
  String unElsewhere(String n);

  /// No description provided for @unShowAll.
  ///
  /// In ja, this message translates to:
  /// **'すべてから見る'**
  String get unShowAll;

  /// No description provided for @unFirst.
  ///
  /// In ja, this message translates to:
  /// **'はじめの {n} 件を出しています。品番などで絞ってください。'**
  String unFirst(String n);

  /// No description provided for @unOpenOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文を開く'**
  String get unOpenOrder;

  /// No description provided for @unFindHere.
  ///
  /// In ja, this message translates to:
  /// **'届いたか確認する'**
  String get unFindHere;

  /// No description provided for @unDoneLeft.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない商品が {n} 品目あります（次の入荷日は未定）。残りが届いたら、同じ「納品」でもう一度記録します。'**
  String unDoneLeft(String n);

  /// No description provided for @unFPart.
  ///
  /// In ja, this message translates to:
  /// **'一部だけ届いた'**
  String get unFPart;

  /// No description provided for @fdWhen.
  ///
  /// In ja, this message translates to:
  /// **'日時・メモ {at}'**
  String fdWhen(String at);

  /// No description provided for @fdHelp.
  ///
  /// In ja, this message translates to:
  /// **'使い方'**
  String get fdHelp;

  /// No description provided for @fdFile.
  ///
  /// In ja, this message translates to:
  /// **'読んだファイル'**
  String get fdFile;

  /// No description provided for @fdMail.
  ///
  /// In ja, this message translates to:
  /// **'メールの内容'**
  String get fdMail;

  /// No description provided for @fdDays.
  ///
  /// In ja, this message translates to:
  /// **'入っている注文'**
  String get fdDays;

  /// No description provided for @fdCheck.
  ///
  /// In ja, this message translates to:
  /// **'要確認 {n}'**
  String fdCheck(String n);

  /// No description provided for @fdOrderOk.
  ///
  /// In ja, this message translates to:
  /// **'発注と同じ'**
  String get fdOrderOk;

  /// No description provided for @fdOrderOff.
  ///
  /// In ja, this message translates to:
  /// **'発注と違う {n}'**
  String fdOrderOff(String n);

  /// No description provided for @fdWrongFile.
  ///
  /// In ja, this message translates to:
  /// **'別の注文のファイルかもしれません'**
  String get fdWrongFile;

  /// No description provided for @fdProposal.
  ///
  /// In ja, this message translates to:
  /// **'最終案のまとめ'**
  String get fdProposal;

  /// No description provided for @fdPlan.
  ///
  /// In ja, this message translates to:
  /// **'まだ届いていない {n}'**
  String fdPlan(String n);

  /// No description provided for @fdPlanAll.
  ///
  /// In ja, this message translates to:
  /// **'全部届いた'**
  String get fdPlanAll;

  /// No description provided for @fdNoSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先を選ぶ'**
  String get fdNoSupplier;

  /// No description provided for @fdNoWarehouse.
  ///
  /// In ja, this message translates to:
  /// **'倉庫を選ぶ'**
  String get fdNoWarehouse;

  /// No description provided for @fdSheet.
  ///
  /// In ja, this message translates to:
  /// **'発注書'**
  String get fdSheet;

  /// No description provided for @fdNoName.
  ///
  /// In ja, this message translates to:
  /// **'商品名なし {n}'**
  String fdNoName(String n);

  /// No description provided for @fdAi.
  ///
  /// In ja, this message translates to:
  /// **'AI の設定'**
  String get fdAi;

  /// No description provided for @fdFlow.
  ///
  /// In ja, this message translates to:
  /// **'進み方'**
  String get fdFlow;

  /// No description provided for @fdBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書の情報'**
  String get fdBill;

  /// No description provided for @fdReadBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書を選んで読む'**
  String get fdReadBill;

  /// No description provided for @fdPayNot.
  ///
  /// In ja, this message translates to:
  /// **'支払（まだ）'**
  String get fdPayNot;

  /// No description provided for @fdPaid.
  ///
  /// In ja, this message translates to:
  /// **'支払 {date}'**
  String fdPaid(String date);

  /// No description provided for @fdResult.
  ///
  /// In ja, this message translates to:
  /// **'照合の結果'**
  String get fdResult;

  /// No description provided for @fdMany.
  ///
  /// In ja, this message translates to:
  /// **'複数の注文の請求書なら'**
  String get fdMany;

  /// No description provided for @fdItems.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品目・残り {qty}'**
  String fdItems(String n, String qty);

  /// No description provided for @fdItemsOnly.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品目'**
  String fdItemsOnly(String n);

  /// No description provided for @unColCame.
  ///
  /// In ja, this message translates to:
  /// **'届いた日と数'**
  String get unColCame;

  /// No description provided for @unColLeft.
  ///
  /// In ja, this message translates to:
  /// **'残り'**
  String get unColLeft;

  /// No description provided for @hoOwed.
  ///
  /// In ja, this message translates to:
  /// **'未納の案件'**
  String get hoOwed;

  /// No description provided for @hoOwedTitle.
  ///
  /// In ja, this message translates to:
  /// **'未納の案件 {n} 件（まだ届いていない商品）'**
  String hoOwedTitle(String n);

  /// No description provided for @hoOwedPast.
  ///
  /// In ja, this message translates to:
  /// **'目安日を過ぎた {n} 件'**
  String hoOwedPast(String n);

  /// No description provided for @hoOwedNone.
  ///
  /// In ja, this message translates to:
  /// **'未納の案件はありません'**
  String get hoOwedNone;

  /// No description provided for @hoOwedAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて見る'**
  String get hoOwedAll;

  /// No description provided for @hoOwedMore.
  ///
  /// In ja, this message translates to:
  /// **'ほか {n} 品目'**
  String hoOwedMore(String n);

  /// No description provided for @hoOwedCases.
  ///
  /// In ja, this message translates to:
  /// **'ほか {n} 件を見る'**
  String hoOwedCases(String n);

  /// No description provided for @pzSizes.
  ///
  /// In ja, this message translates to:
  /// **'パレットのサイズ'**
  String get pzSizes;

  /// No description provided for @pzSizesHelp.
  ///
  /// In ja, this message translates to:
  /// **'左の丸を付けたサイズが、いつも使うサイズです。新しいパレットとAIの振り分けに使います。ほかのサイズは、出庫の画面のサイズ欄で選べます。'**
  String get pzSizesHelp;

  /// No description provided for @pzDefault.
  ///
  /// In ja, this message translates to:
  /// **'いつも使うサイズにする'**
  String get pzDefault;

  /// No description provided for @pzName.
  ///
  /// In ja, this message translates to:
  /// **'名前（任意）'**
  String get pzName;

  /// No description provided for @pzLength.
  ///
  /// In ja, this message translates to:
  /// **'縦 mm'**
  String get pzLength;

  /// No description provided for @pzWidth.
  ///
  /// In ja, this message translates to:
  /// **'横 mm'**
  String get pzWidth;

  /// No description provided for @pzKg.
  ///
  /// In ja, this message translates to:
  /// **'重さ kg'**
  String get pzKg;

  /// No description provided for @pzAdd.
  ///
  /// In ja, this message translates to:
  /// **'サイズを追加'**
  String get pzAdd;

  /// No description provided for @pzRemove.
  ///
  /// In ja, this message translates to:
  /// **'外す'**
  String get pzRemove;

  /// No description provided for @pzBad.
  ///
  /// In ja, this message translates to:
  /// **'縦と横は 300〜3000 mm で入れてください'**
  String get pzBad;

  /// No description provided for @pzPick.
  ///
  /// In ja, this message translates to:
  /// **'登録したサイズから選ぶ'**
  String get pzPick;

  /// No description provided for @pzWithHeight.
  ///
  /// In ja, this message translates to:
  /// **'{s}（高さは計算の見積もり）'**
  String pzWithHeight(String s);

  /// No description provided for @pzNone.
  ///
  /// In ja, this message translates to:
  /// **'サイズなし'**
  String get pzNone;

  /// No description provided for @pzRegister.
  ///
  /// In ja, this message translates to:
  /// **'サイズを登録・変更'**
  String get pzRegister;

  /// No description provided for @pzLoad.
  ///
  /// In ja, this message translates to:
  /// **'荷物 約{n}箱 {kg} kg ＋ パレット・ラップ {base} kg'**
  String pzLoad(String n, String kg, String base);

  /// No description provided for @pzLineEst.
  ///
  /// In ja, this message translates to:
  /// **'1個の重さは未登録 · 約{n}箱 {kg} kg（箱からの見積もり）'**
  String pzLineEst(String n, String kg);

  /// No description provided for @ctTitle.
  ///
  /// In ja, this message translates to:
  /// **'段ボールの種類'**
  String get ctTitle;

  /// No description provided for @ctHelp.
  ///
  /// In ja, this message translates to:
  /// **'よく使う段ボールを登録すると、「箱の情報」で選ぶだけでサイズと重さが入ります。登録しなくても使えます。重さが空欄なら、サイズから見積もります。'**
  String get ctHelp;

  /// No description provided for @ctName.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get ctName;

  /// No description provided for @ctSize.
  ///
  /// In ja, this message translates to:
  /// **'縦×横×高さ（cm）'**
  String get ctSize;

  /// No description provided for @ctTare.
  ///
  /// In ja, this message translates to:
  /// **'重さ kg'**
  String get ctTare;

  /// No description provided for @ctAdd.
  ///
  /// In ja, this message translates to:
  /// **'種類を追加'**
  String get ctAdd;

  /// No description provided for @ctNeedName.
  ///
  /// In ja, this message translates to:
  /// **'名前と縦・横・高さを入れてください'**
  String get ctNeedName;

  /// No description provided for @ctPick.
  ///
  /// In ja, this message translates to:
  /// **'登録した段ボールから選ぶ'**
  String get ctPick;

  /// No description provided for @ctSaved.
  ///
  /// In ja, this message translates to:
  /// **'段ボールの種類を保存しました'**
  String get ctSaved;

  /// No description provided for @psTitle.
  ///
  /// In ja, this message translates to:
  /// **'パレット・段ボール'**
  String get psTitle;

  /// No description provided for @psNow.
  ///
  /// In ja, this message translates to:
  /// **'いつも使うパレット: {s}'**
  String psNow(String s);

  /// No description provided for @psOthers.
  ///
  /// In ja, this message translates to:
  /// **'ほかに登録したサイズ: {s}'**
  String psOthers(String s);

  /// No description provided for @psCartons.
  ///
  /// In ja, this message translates to:
  /// **'登録した段ボール: {n} 種類'**
  String psCartons(String n);

  /// No description provided for @psPallet.
  ///
  /// In ja, this message translates to:
  /// **'パレットの設定'**
  String get psPallet;

  /// No description provided for @frTitle.
  ///
  /// In ja, this message translates to:
  /// **'総重量（パレットを除く）'**
  String get frTitle;

  /// No description provided for @frGross.
  ///
  /// In ja, this message translates to:
  /// **'パレット込み {kg} kg'**
  String frGross(String kg);

  /// No description provided for @frVol.
  ///
  /// In ja, this message translates to:
  /// **'容積 {m} m³（容積重量の目安: 航空便 {air} kg・船便 {sea} kg）'**
  String frVol(String m, String air, String sea);

  /// No description provided for @frGuess.
  ///
  /// In ja, this message translates to:
  /// **'1個の重さが未登録の商品 {n} 件は、箱の情報からの見積もりです'**
  String frGuess(String n);

  /// No description provided for @frUnknown.
  ///
  /// In ja, this message translates to:
  /// **'重さも箱も分からない商品 {n} 件は、1箱5kgの仮の値です'**
  String frUnknown(String n);

  /// No description provided for @frList.
  ///
  /// In ja, this message translates to:
  /// **'総重量 {kg} kg'**
  String frList(String kg);

  /// No description provided for @pzTyped.
  ///
  /// In ja, this message translates to:
  /// **'手で入れた重さ（計算では {kg} kg）'**
  String pzTyped(String kg);

  /// No description provided for @pzRecalc.
  ///
  /// In ja, this message translates to:
  /// **'計算の重さに戻す'**
  String get pzRecalc;

  /// No description provided for @cbyFrom.
  ///
  /// In ja, this message translates to:
  /// **'{supplier}の過去のPL（{n}箱）'**
  String cbyFrom(String supplier, String n);

  /// No description provided for @cbyNoSupplier.
  ///
  /// In ja, this message translates to:
  /// **'仕入先不明'**
  String get cbyNoSupplier;

  /// No description provided for @cbyPcs.
  ///
  /// In ja, this message translates to:
  /// **'{n}個'**
  String cbyPcs(String n);

  /// No description provided for @cbyCartons.
  ///
  /// In ja, this message translates to:
  /// **'{n}箱'**
  String cbyCartons(String n);

  /// No description provided for @cbyDiffer.
  ///
  /// In ja, this message translates to:
  /// **'仕入先で箱が違う: {list}'**
  String cbyDiffer(String list);

  /// No description provided for @cbyTitle.
  ///
  /// In ja, this message translates to:
  /// **'仕入先ごとの箱'**
  String get cbyTitle;

  /// No description provided for @hplNoSize.
  ///
  /// In ja, this message translates to:
  /// **'箱のサイズが不明（容積は似た品番か標準の箱からの見積もり）'**
  String get hplNoSize;

  /// No description provided for @hplTodoSize.
  ///
  /// In ja, this message translates to:
  /// **'箱のサイズが不明'**
  String get hplTodoSize;

  /// No description provided for @hplTodoSizeFix.
  ///
  /// In ja, this message translates to:
  /// **'箱の縦・横・高さを測り、「外箱」に入れる（容積は今、似た品番か標準の箱からの見積もり）'**
  String get hplTodoSizeFix;

  /// No description provided for @hplTodoInk.
  ///
  /// In ja, this message translates to:
  /// **'水性・油性が未確認'**
  String get hplTodoInk;

  /// No description provided for @hplTodoInkFix.
  ///
  /// In ja, this message translates to:
  /// **'「PLを作る・確認」の「水性・油性を確認」で選ぶ'**
  String get hplTodoInkFix;

  /// No description provided for @inkWater.
  ///
  /// In ja, this message translates to:
  /// **'水性'**
  String get inkWater;

  /// No description provided for @inkOil.
  ///
  /// In ja, this message translates to:
  /// **'油性'**
  String get inkOil;

  /// No description provided for @inkOther.
  ///
  /// In ja, this message translates to:
  /// **'その他（アルコールなど）'**
  String get inkOther;

  /// No description provided for @inkUnknown.
  ///
  /// In ja, this message translates to:
  /// **'未確認'**
  String get inkUnknown;

  /// No description provided for @inkHowHand.
  ///
  /// In ja, this message translates to:
  /// **'手で入力'**
  String get inkHowHand;

  /// No description provided for @inkHowPl.
  ///
  /// In ja, this message translates to:
  /// **'過去のPL'**
  String get inkHowPl;

  /// No description provided for @inkHowName.
  ///
  /// In ja, this message translates to:
  /// **'商品名から'**
  String get inkHowName;

  /// No description provided for @inkHowFamily.
  ///
  /// In ja, this message translates to:
  /// **'同じシリーズから'**
  String get inkHowFamily;

  /// No description provided for @inkTitle.
  ///
  /// In ja, this message translates to:
  /// **'水性・油性を確認'**
  String get inkTitle;

  /// No description provided for @inkBody.
  ///
  /// In ja, this message translates to:
  /// **'日本の輸出統計では、油性ボールペンとその他のボールペンの番号が分かれています。ゲルインクは水性を選んでください。選んだ内容は商品ごとに保存され、次からは自動で入ります。'**
  String get inkBody;

  /// No description provided for @inkNone.
  ///
  /// In ja, this message translates to:
  /// **'ペン・マーカー・替芯はありません'**
  String get inkNone;

  /// No description provided for @inkMissingN.
  ///
  /// In ja, this message translates to:
  /// **'水性・油性が未確認のペンが {n} 商品あります'**
  String inkMissingN(String n);

  /// No description provided for @inkMenu.
  ///
  /// In ja, this message translates to:
  /// **'水性・油性を確認'**
  String get inkMenu;

  /// No description provided for @inkMenuN.
  ///
  /// In ja, this message translates to:
  /// **'水性・油性を確認（未確認 {n}）'**
  String inkMenuN(String n);

  /// No description provided for @shcNoPcs.
  ///
  /// In ja, this message translates to:
  /// **'1箱の個数が分からず、箱数を数えられない商品が {n} 件あります'**
  String shcNoPcs(String n);

  /// No description provided for @shcNoSize.
  ///
  /// In ja, this message translates to:
  /// **'箱のサイズが分からない商品が {n} 件あります（容積は似た品番か標準の箱からの見積もり）'**
  String shcNoSize(String n);

  /// No description provided for @mvPicked.
  ///
  /// In ja, this message translates to:
  /// **'{n} 商品を選択中'**
  String mvPicked(String n);

  /// No description provided for @mvMove.
  ///
  /// In ja, this message translates to:
  /// **'パレットをまとめて変更'**
  String get mvMove;

  /// No description provided for @mvNew.
  ///
  /// In ja, this message translates to:
  /// **'新しいパレット'**
  String get mvNew;

  /// No description provided for @mvClear.
  ///
  /// In ja, this message translates to:
  /// **'選択を外す'**
  String get mvClear;

  /// No description provided for @mvAll.
  ///
  /// In ja, this message translates to:
  /// **'このパレットの商品をすべて選ぶ'**
  String get mvAll;

  /// No description provided for @mvDone.
  ///
  /// In ja, this message translates to:
  /// **'{n} 商品をパレット {p} に移しました'**
  String mvDone(String n, String p);

  /// No description provided for @frCartons.
  ///
  /// In ja, this message translates to:
  /// **'{n} 箱'**
  String frCartons(String n);

  /// No description provided for @frAbout.
  ///
  /// In ja, this message translates to:
  /// **'約'**
  String get frAbout;

  /// No description provided for @inkRow.
  ///
  /// In ja, this message translates to:
  /// **'水性・油性'**
  String get inkRow;

  /// No description provided for @sfStock.
  ///
  /// In ja, this message translates to:
  /// **'在庫から積む（残り {n} 商品）'**
  String sfStock(String n);

  /// No description provided for @sfStockNone.
  ///
  /// In ja, this message translates to:
  /// **'在庫（全部積みました）'**
  String get sfStockNone;

  /// No description provided for @sfAi.
  ///
  /// In ja, this message translates to:
  /// **'パッキング担当（AI）'**
  String get sfAi;

  /// No description provided for @sfAiBusy.
  ///
  /// In ja, this message translates to:
  /// **'AIが振り分け中…'**
  String get sfAiBusy;

  /// No description provided for @sfWeight.
  ///
  /// In ja, this message translates to:
  /// **'重さ・容積'**
  String get sfWeight;

  /// No description provided for @sfWeightN.
  ///
  /// In ja, this message translates to:
  /// **'重さが不明 {n}'**
  String sfWeightN(String n);

  /// No description provided for @sfPapers.
  ///
  /// In ja, this message translates to:
  /// **'注文・書類 {n}'**
  String sfPapers(String n);

  /// No description provided for @sfPapersNoPermit.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可通知書がまだ'**
  String get sfPapersNoPermit;

  /// No description provided for @sfSteps.
  ///
  /// In ja, this message translates to:
  /// **'進み方 {a}/{b}'**
  String sfSteps(String a, String b);

  /// No description provided for @cpGoods.
  ///
  /// In ja, this message translates to:
  /// **'商品で見る'**
  String get cpGoods;

  /// No description provided for @cpBoxes.
  ///
  /// In ja, this message translates to:
  /// **'箱で見る（{n}箱）'**
  String cpBoxes(String n);

  /// No description provided for @cpNosHint.
  ///
  /// In ja, this message translates to:
  /// **'箱番号（例 1-9, 12）'**
  String get cpNosHint;

  /// No description provided for @cpPick.
  ///
  /// In ja, this message translates to:
  /// **'選ぶ'**
  String get cpPick;

  /// No description provided for @cpNosWrong.
  ///
  /// In ja, this message translates to:
  /// **'その箱番号はありません'**
  String get cpNosWrong;

  /// No description provided for @cpPicked.
  ///
  /// In ja, this message translates to:
  /// **'{n} 箱を選択中'**
  String cpPicked(String n);

  /// No description provided for @cpMove.
  ///
  /// In ja, this message translates to:
  /// **'置くパレットを選ぶ'**
  String get cpMove;

  /// No description provided for @cpMoved.
  ///
  /// In ja, this message translates to:
  /// **'{n} 箱をパレット {p} に置きました'**
  String cpMoved(String n, String p);

  /// No description provided for @cpSplit.
  ///
  /// In ja, this message translates to:
  /// **'{n}箱が2つ以上のパレットに分かれています（箱 {nos}）'**
  String cpSplit(String n, String nos);

  /// No description provided for @cpAlign.
  ///
  /// In ja, this message translates to:
  /// **'多いほうのパレットにまとめる'**
  String get cpAlign;

  /// No description provided for @cpSplitOn.
  ///
  /// In ja, this message translates to:
  /// **'{p} に分かれています'**
  String cpSplitOn(String p);

  /// No description provided for @cpNoCount.
  ///
  /// In ja, this message translates to:
  /// **'入数が不明（約{n}箱）'**
  String cpNoCount(String n);

  /// No description provided for @cpNos.
  ///
  /// In ja, this message translates to:
  /// **'箱 {nos}（{n}箱）'**
  String cpNos(String nos, String n);

  /// No description provided for @cpEach.
  ///
  /// In ja, this message translates to:
  /// **'{n}箱 × {q}'**
  String cpEach(String n, String q);

  /// No description provided for @cpSheet.
  ///
  /// In ja, this message translates to:
  /// **'社内用の表（Excel）'**
  String get cpSheet;

  /// No description provided for @cpSheetName.
  ///
  /// In ja, this message translates to:
  /// **'パレットごとの箱（社内用）'**
  String get cpSheetName;

  /// No description provided for @cpOnlyUs.
  ///
  /// In ja, this message translates to:
  /// **'社内用です。PL・INVには入りません。'**
  String get cpOnlyUs;

  /// No description provided for @cpEmpty.
  ///
  /// In ja, this message translates to:
  /// **'このパレットに箱はありません。箱を選んで、下の「置くパレットを選ぶ」で移します。'**
  String get cpEmpty;

  /// No description provided for @cpKgEach.
  ///
  /// In ja, this message translates to:
  /// **'{kg} kg/箱'**
  String cpKgEach(String kg);

  /// No description provided for @agTitle.
  ///
  /// In ja, this message translates to:
  /// **'パッキング担当（AI）に聞く・頼む'**
  String get agTitle;

  /// No description provided for @agHelp.
  ///
  /// In ja, this message translates to:
  /// **'今のパレットの分け方の理由を聞いたり、移すように頼んだりできます。頼んでも、内容を確かめて「この通りに移す」を押すまでは何も変わりません。'**
  String get agHelp;

  /// No description provided for @agMade.
  ///
  /// In ja, this message translates to:
  /// **'最初に分けたときの考え方: {why}'**
  String agMade(String why);

  /// No description provided for @agHint.
  ///
  /// In ja, this message translates to:
  /// **'例: P5とP7をまとめて'**
  String get agHint;

  /// No description provided for @agSend.
  ///
  /// In ja, this message translates to:
  /// **'送る'**
  String get agSend;

  /// No description provided for @agAskWhy.
  ///
  /// In ja, this message translates to:
  /// **'なぜこの分け方？'**
  String get agAskWhy;

  /// No description provided for @agAskFewer.
  ///
  /// In ja, this message translates to:
  /// **'パレットを減らせる？'**
  String get agAskFewer;

  /// No description provided for @agAskEven.
  ///
  /// In ja, this message translates to:
  /// **'重さをそろえて'**
  String get agAskEven;

  /// No description provided for @agBusy.
  ///
  /// In ja, this message translates to:
  /// **'考えています… 動かしたあとの高さと重さも確かめるので、1分ほどかかることがあります。'**
  String get agBusy;

  /// No description provided for @agFailed.
  ///
  /// In ja, this message translates to:
  /// **'答えを受け取れませんでした: {why}'**
  String agFailed(String why);

  /// No description provided for @agOffer.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品目を移す案です（まだ移していません）'**
  String agOffer(String n);

  /// No description provided for @agLoad.
  ///
  /// In ja, this message translates to:
  /// **'{n}箱・{kg}kg・高さ{cm}cm'**
  String agLoad(String n, String kg, String cm);

  /// No description provided for @agEmpty.
  ///
  /// In ja, this message translates to:
  /// **'空'**
  String get agEmpty;

  /// No description provided for @agTake.
  ///
  /// In ja, this message translates to:
  /// **'この通りに移す'**
  String get agTake;

  /// No description provided for @agLeave.
  ///
  /// In ja, this message translates to:
  /// **'やめる'**
  String get agLeave;

  /// No description provided for @agTaken.
  ///
  /// In ja, this message translates to:
  /// **'移しました。「予定を保存」で保存されます。'**
  String get agTaken;

  /// No description provided for @agStale.
  ///
  /// In ja, this message translates to:
  /// **'頼んだあとにパレットの中身が変わったため、この案は使えません。もう一度頼んでください。'**
  String get agStale;

  /// No description provided for @agSkipped.
  ///
  /// In ja, this message translates to:
  /// **'できなかったこと: {what}'**
  String agSkipped(String what);

  /// No description provided for @agLearnAsk.
  ///
  /// In ja, this message translates to:
  /// **'今後も守りますか？「{text}」'**
  String agLearnAsk(String text);

  /// No description provided for @agLearn.
  ///
  /// In ja, this message translates to:
  /// **'覚えさせる'**
  String get agLearn;

  /// No description provided for @agLearnNo.
  ///
  /// In ja, this message translates to:
  /// **'今回だけ'**
  String get agLearnNo;

  /// No description provided for @agLearnt.
  ///
  /// In ja, this message translates to:
  /// **'覚えました。次の振り分けから使います。'**
  String get agLearnt;

  /// No description provided for @agWhy.
  ///
  /// In ja, this message translates to:
  /// **'理由'**
  String get agWhy;

  /// No description provided for @agWhyAll.
  ///
  /// In ja, this message translates to:
  /// **'このパレットにした理由'**
  String get agWhyAll;

  /// No description provided for @agOneClass.
  ///
  /// In ja, this message translates to:
  /// **'識別コード {c} の商品だけにしています（違うコードは別のパレットにする決まり）'**
  String agOneClass(String c);

  /// No description provided for @agNoClass.
  ///
  /// In ja, this message translates to:
  /// **'識別コードのない商品だけを集めています'**
  String get agNoClass;

  /// No description provided for @agMixed.
  ///
  /// In ja, this message translates to:
  /// **'識別コードが混ざっています: {c}'**
  String agMixed(String c);

  /// No description provided for @agMaker.
  ///
  /// In ja, this message translates to:
  /// **'1つのメーカーだけです: {m}'**
  String agMaker(String m);

  /// No description provided for @agMakers.
  ///
  /// In ja, this message translates to:
  /// **'メーカー {n} 社。重さの割合: {m}'**
  String agMakers(String n, String m);

  /// No description provided for @agHeavy.
  ///
  /// In ja, this message translates to:
  /// **'重いのは、大きさのわりに重い商品が多いためです（1m³あたり {a}kg、全体は {b}kg）'**
  String agHeavy(String a, String b);

  /// No description provided for @agLight.
  ///
  /// In ja, this message translates to:
  /// **'軽いのは、大きさのわりに軽い商品が多いためです（1m³あたり {a}kg、全体は {b}kg）'**
  String agLight(String a, String b);

  /// No description provided for @agFull.
  ///
  /// In ja, this message translates to:
  /// **'高さ {cm}cm で上限 {max}cm に近いため、続きは別のパレットです'**
  String agFull(String cm, String max);

  /// No description provided for @agRoom.
  ///
  /// In ja, this message translates to:
  /// **'高さにあと約 {cm}cm の余裕があります'**
  String agRoom(String cm);

  /// No description provided for @agApart.
  ///
  /// In ja, this message translates to:
  /// **'大きさは P{no} と一緒でも収まりますが、識別コードが違うので分けています'**
  String agApart(String no);

  /// No description provided for @agJoins.
  ///
  /// In ja, this message translates to:
  /// **'P{no} とまとめると1枚に収まる計算です（高さ約{cm}cm・{kg}kg）'**
  String agJoins(String no, String cm, String kg);

  /// No description provided for @agShared.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品目は {nos} と分けて載せています: {what}'**
  String agShared(String n, String nos, String what);

  /// No description provided for @agMoved.
  ///
  /// In ja, this message translates to:
  /// **'{what} はAIがここへ移しました: {why}'**
  String agMoved(String what, String why);

  /// No description provided for @agAfter.
  ///
  /// In ja, this message translates to:
  /// **'AIの案のあとに載せ替えたもの {n} 品目: {what}'**
  String agAfter(String n, String what);

  /// No description provided for @agLessons.
  ///
  /// In ja, this message translates to:
  /// **'覚えたこと'**
  String get agLessons;

  /// No description provided for @agLessonsHelp.
  ///
  /// In ja, this message translates to:
  /// **'人が直した所や、頼まれたことから1つずつ増えます。2回同じ直し方をしたもの、または人が「使う」にしたものを、次の振り分けから使います。'**
  String get agLessonsHelp;

  /// No description provided for @agNoLessons.
  ///
  /// In ja, this message translates to:
  /// **'まだありません。振り分けを直して出庫すると、ここに増えていきます。'**
  String get agNoLessons;

  /// No description provided for @agCandidate.
  ///
  /// In ja, this message translates to:
  /// **'候補'**
  String get agCandidate;

  /// No description provided for @agActive.
  ///
  /// In ja, this message translates to:
  /// **'使用中'**
  String get agActive;

  /// No description provided for @agOff.
  ///
  /// In ja, this message translates to:
  /// **'使わない'**
  String get agOff;

  /// No description provided for @agUse.
  ///
  /// In ja, this message translates to:
  /// **'使う'**
  String get agUse;

  /// No description provided for @agStop.
  ///
  /// In ja, this message translates to:
  /// **'使わない'**
  String get agStop;

  /// No description provided for @agEdit.
  ///
  /// In ja, this message translates to:
  /// **'文を直す'**
  String get agEdit;

  /// No description provided for @agAdd.
  ///
  /// In ja, this message translates to:
  /// **'覚えさせる'**
  String get agAdd;

  /// No description provided for @agAddHint.
  ///
  /// In ja, this message translates to:
  /// **'例: テスト玩具の商品は1枚にまとめる'**
  String get agAddHint;

  /// No description provided for @agSeen.
  ///
  /// In ja, this message translates to:
  /// **'{n}回'**
  String agSeen(String n);

  /// No description provided for @agAgainst.
  ///
  /// In ja, this message translates to:
  /// **'違う直し方 {n}回'**
  String agAgainst(String n);

  /// No description provided for @agFromPerson.
  ///
  /// In ja, this message translates to:
  /// **'人が教えた'**
  String get agFromPerson;

  /// No description provided for @agFromChange.
  ///
  /// In ja, this message translates to:
  /// **'直した所から'**
  String get agFromChange;

  /// No description provided for @agStats.
  ///
  /// In ja, this message translates to:
  /// **'直近 {n} 回: AIの案の {p}% がそのまま使われました'**
  String agStats(String n, String p);

  /// No description provided for @agStatsBefore.
  ///
  /// In ja, this message translates to:
  /// **'（その前は {p}%）'**
  String agStatsBefore(String p);

  /// No description provided for @agStatsNone.
  ///
  /// In ja, this message translates to:
  /// **'採用した案がまだないため、成績はまだ出せません'**
  String get agStatsNone;

  /// No description provided for @agStatsHas.
  ///
  /// In ja, this message translates to:
  /// **'使っている「覚えたこと」 {a} 件・候補 {c} 件・事例 {e} 件'**
  String agStatsHas(String a, String c, String e);

  /// No description provided for @frTitleWith.
  ///
  /// In ja, this message translates to:
  /// **'総重量（パレット込み）'**
  String get frTitleWith;

  /// No description provided for @frNet.
  ///
  /// In ja, this message translates to:
  /// **'パレットを除くと {kg} kg'**
  String frNet(String kg);

  /// No description provided for @frWith.
  ///
  /// In ja, this message translates to:
  /// **'パレットの重さを含める'**
  String get frWith;

  /// No description provided for @frListWith.
  ///
  /// In ja, this message translates to:
  /// **'総重量 {kg} kg（パレット込み）'**
  String frListWith(String kg);

  /// No description provided for @frWhere.
  ///
  /// In ja, this message translates to:
  /// **'パレット1枚 {p} kg ＋ ラップ {w} kg（変更はここ、またはシステム設定 → パレット・段ボール）'**
  String frWhere(String p, String w);

  /// No description provided for @s3Open.
  ///
  /// In ja, this message translates to:
  /// **'3Dで動かす'**
  String get s3Open;

  /// No description provided for @s3NoTab.
  ///
  /// In ja, this message translates to:
  /// **'3Dの画面を開けませんでした。ブラウザ版で、ポップアップを許可してください。'**
  String get s3NoTab;

  /// No description provided for @s3Back.
  ///
  /// In ja, this message translates to:
  /// **'3Dで動かすと、この画面にもすぐ入ります。「予定を保存」（3Dの画面では「保存」）で残ります。'**
  String get s3Back;

  /// No description provided for @pzHeight.
  ///
  /// In ja, this message translates to:
  /// **'高さ 約{h}cm'**
  String pzHeight(String h);

  /// No description provided for @pzHigh.
  ///
  /// In ja, this message translates to:
  /// **'高さ 約{h}cm（上限{max}cmを超えています）'**
  String pzHigh(String h, String max);

  /// No description provided for @pzHighOk.
  ///
  /// In ja, this message translates to:
  /// **'高さ 約{h}cm（上限{max}cm超え・許可ずみ）'**
  String pzHighOk(String h, String max);

  /// No description provided for @pzAllow.
  ///
  /// In ja, this message translates to:
  /// **'確認して許可'**
  String get pzAllow;

  /// No description provided for @pzAllowOff.
  ///
  /// In ja, this message translates to:
  /// **'許可を取り消す'**
  String get pzAllowOff;

  /// No description provided for @pzAllowTitle.
  ///
  /// In ja, this message translates to:
  /// **'P{n}：高さ 約{h}cm（上限{max}cm）'**
  String pzAllowTitle(String n, String h, String max);

  /// No description provided for @pzAllowBody.
  ///
  /// In ja, this message translates to:
  /// **'トラック・コンテナ・置き場所に入る高さか、確かめましたか？\n許可すると、このパレットだけ上限を超えて積めます。3Dの上限の枠線はそのまま残ります。'**
  String get pzAllowBody;

  /// No description provided for @pzAllowYes.
  ///
  /// In ja, this message translates to:
  /// **'確かめたので許可する'**
  String get pzAllowYes;

  /// No description provided for @pzOver.
  ///
  /// In ja, this message translates to:
  /// **'パレットより大きくて、はみ出す箱: {n}'**
  String pzOver(String n);

  /// No description provided for @pzSizeFits.
  ///
  /// In ja, this message translates to:
  /// **'{s}: 収まります（高さ 約{h}cm）'**
  String pzSizeFits(String s, String h);

  /// No description provided for @pzSizeHigh.
  ///
  /// In ja, this message translates to:
  /// **'{s}: 高さ 約{h}cmになり、上限{max}cmを超えます'**
  String pzSizeHigh(String s, String h, String max);

  /// No description provided for @pzCodes.
  ///
  /// In ja, this message translates to:
  /// **'識別コード（HL・BLなど）が違う商品'**
  String get pzCodes;

  /// No description provided for @pzCodesFit.
  ///
  /// In ja, this message translates to:
  /// **'1枚に収まるなら混ぜる'**
  String get pzCodesFit;

  /// No description provided for @pzCodesNever.
  ///
  /// In ja, this message translates to:
  /// **'必ず分ける'**
  String get pzCodesNever;

  /// No description provided for @pzCodesFitHelp.
  ///
  /// In ja, this message translates to:
  /// **'2枚の荷物が全部1枚に収まるときは、いっしょに載せます。収まらないときは分けます。'**
  String get pzCodesFitHelp;

  /// No description provided for @pzCodesNeverHelp.
  ///
  /// In ja, this message translates to:
  /// **'1箱だけでも、別のパレットにします。'**
  String get pzCodesNeverHelp;

  /// No description provided for @psCodes.
  ///
  /// In ja, this message translates to:
  /// **'識別コードが違う商品: {s}'**
  String psCodes(String s);

  /// No description provided for @agShares.
  ///
  /// In ja, this message translates to:
  /// **'識別コード {c} をいっしょに載せています（設定: 1枚に収まるなら混ぜる）'**
  String agShares(String c);

  /// No description provided for @agOnlyClass.
  ///
  /// In ja, this message translates to:
  /// **'識別コード {c} の商品だけです'**
  String agOnlyClass(String c);

  /// No description provided for @inpOfList.
  ///
  /// In ja, this message translates to:
  /// **'定価の％'**
  String get inpOfList;

  /// No description provided for @inpList.
  ///
  /// In ja, this message translates to:
  /// **'定価 {p}'**
  String inpList(String p);

  /// No description provided for @inpNoList.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品は定価がわからないので、そのままです'**
  String inpNoList(String n);

  /// No description provided for @inpListPacks.
  ///
  /// In ja, this message translates to:
  /// **'定価が箱・ダース・パック単位の商品が {n} 品あります。1個あたりの単価になっているか確認してください: {t}'**
  String inpListPacks(String n, String t);

  /// No description provided for @inpPack.
  ///
  /// In ja, this message translates to:
  /// **'箱・ダースのまま'**
  String get inpPack;

  /// No description provided for @inpPiece.
  ///
  /// In ja, this message translates to:
  /// **'1本あたりに直す'**
  String get inpPiece;

  /// No description provided for @inpPackWhen.
  ///
  /// In ja, this message translates to:
  /// **'箱・ダースのまま（数量がダース数・箱数のとき）'**
  String get inpPackWhen;

  /// No description provided for @inpPieceWhen.
  ///
  /// In ja, this message translates to:
  /// **'1本あたりに直す（数量が本数のとき）'**
  String get inpPieceWhen;

  /// No description provided for @inpPiecesDone.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品を1本あたりの単価にしました。書類の数量がダース数・箱数なら、金額が少なくなりすぎます。数量を確かめてください: {t}'**
  String inpPiecesDone(String n, String t);

  /// No description provided for @inpPiecesLeft.
  ///
  /// In ja, this message translates to:
  /// **'{n} 品は1本あたりに割り切れないか、入数がわからないので、そのままです（単価は丸めません）: {t}'**
  String inpPiecesLeft(String n, String t);

  /// No description provided for @shcUnitOdd.
  ///
  /// In ja, this message translates to:
  /// **'1つずつではなく、ダースや箱で数えている商品が {n} 品あります（{t}）。数量と単価が同じ単位か確認してください'**
  String shcUnitOdd(String n, String t);

  /// No description provided for @shcUnitUnknown.
  ///
  /// In ja, this message translates to:
  /// **'英語に直せない単位があります: {t}'**
  String shcUnitUnknown(String t);

  /// No description provided for @tqNav.
  ///
  /// In ja, this message translates to:
  /// **'輸出入のQ&A'**
  String get tqNav;

  /// No description provided for @tqNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'ジェトロと税関のページの要点。書類・箱・規制・中国の決まり・消費税など'**
  String get tqNavHelp;

  /// No description provided for @tqHint.
  ///
  /// In ja, this message translates to:
  /// **'ジェトロと税関のページに書いてあることだけを、短くまとめています。最後は、書いてある確認先に聞いてください。'**
  String get tqHint;

  /// No description provided for @tqAskHint.
  ///
  /// In ja, this message translates to:
  /// **'例：ペンは航空便で送れる？'**
  String get tqAskHint;

  /// No description provided for @tqAsk.
  ///
  /// In ja, this message translates to:
  /// **'AIに聞く'**
  String get tqAsk;

  /// No description provided for @tqFound.
  ///
  /// In ja, this message translates to:
  /// **'{n} 件'**
  String tqFound(String n);

  /// No description provided for @tqNone.
  ///
  /// In ja, this message translates to:
  /// **'当てはまる質問がありません。ほかの言葉で探してください。'**
  String get tqNone;

  /// No description provided for @tqOurs.
  ///
  /// In ja, this message translates to:
  /// **'このアプリでは：{t}'**
  String tqOurs(String t);

  /// No description provided for @tqLast.
  ///
  /// In ja, this message translates to:
  /// **'最後の確認先：{t}'**
  String tqLast(String t);

  /// No description provided for @tqWho.
  ///
  /// In ja, this message translates to:
  /// **'通関業者・税関'**
  String get tqWho;

  /// No description provided for @tqUpdated.
  ///
  /// In ja, this message translates to:
  /// **'ページの更新 {t}'**
  String tqUpdated(String t);

  /// No description provided for @tqChecked.
  ///
  /// In ja, this message translates to:
  /// **'読んだ日 {t}'**
  String tqChecked(String t);

  /// No description provided for @tqOld.
  ///
  /// In ja, this message translates to:
  /// **'読んでから半年以上たっています。元のページで変わっていないか確かめてください。'**
  String get tqOld;

  /// No description provided for @tqOpen.
  ///
  /// In ja, this message translates to:
  /// **'{t}のページを開く'**
  String tqOpen(String t);

  /// No description provided for @tqJetro.
  ///
  /// In ja, this message translates to:
  /// **'ジェトロ'**
  String get tqJetro;

  /// No description provided for @tqCustoms.
  ///
  /// In ja, this message translates to:
  /// **'税関'**
  String get tqCustoms;

  /// No description provided for @tqNoAi.
  ///
  /// In ja, this message translates to:
  /// **'AIが使えませんでした（{t}）。下の質問から探してください。'**
  String tqNoAi(String t);

  /// No description provided for @tqNotSaid.
  ///
  /// In ja, this message translates to:
  /// **'用意してある資料に、答えはありませんでした。'**
  String get tqNotSaid;

  /// No description provided for @tqPapers.
  ///
  /// In ja, this message translates to:
  /// **'書類と申告'**
  String get tqPapers;

  /// No description provided for @tqPapersHelp.
  ///
  /// In ja, this message translates to:
  /// **'INV・PL・申告・保存期間'**
  String get tqPapersHelp;

  /// No description provided for @tqPacking.
  ///
  /// In ja, this message translates to:
  /// **'箱と輸送'**
  String get tqPacking;

  /// No description provided for @tqPackingHelp.
  ///
  /// In ja, this message translates to:
  /// **'荷印・木のパレット・運賃・航空便・危険物'**
  String get tqPackingHelp;

  /// No description provided for @tqRules.
  ///
  /// In ja, this message translates to:
  /// **'輸出の規制'**
  String get tqRules;

  /// No description provided for @tqRulesHelp.
  ///
  /// In ja, this message translates to:
  /// **'禁止品・ブランド品・許可・安全保障'**
  String get tqRulesHelp;

  /// No description provided for @tqChina.
  ///
  /// In ja, this message translates to:
  /// **'中国側の決まり'**
  String get tqChina;

  /// No description provided for @tqChinaHelp.
  ///
  /// In ja, this message translates to:
  /// **'CCC・ラベル・増値税・化学物質'**
  String get tqChinaHelp;

  /// No description provided for @tqOrigin.
  ///
  /// In ja, this message translates to:
  /// **'HSコードと原産地'**
  String get tqOrigin;

  /// No description provided for @tqOriginHelp.
  ///
  /// In ja, this message translates to:
  /// **'分類・原産地証明・外国製の商品'**
  String get tqOriginHelp;

  /// No description provided for @tqTerms.
  ///
  /// In ja, this message translates to:
  /// **'取引条件・保険・B/L'**
  String get tqTerms;

  /// No description provided for @tqTermsHelp.
  ///
  /// In ja, this message translates to:
  /// **'FOB・CIF・海上保険・サレンダードB/L'**
  String get tqTermsHelp;

  /// No description provided for @tqMoney.
  ///
  /// In ja, this message translates to:
  /// **'代金と消費税'**
  String get tqMoney;

  /// No description provided for @tqMoneyHelp.
  ///
  /// In ja, this message translates to:
  /// **'消費税の還付・送金・相殺・姉妹会社への価格'**
  String get tqMoneyHelp;

  /// No description provided for @tqImport.
  ///
  /// In ja, this message translates to:
  /// **'輸入と返品'**
  String get tqImport;

  /// No description provided for @tqImportHelp.
  ///
  /// In ja, this message translates to:
  /// **'返品・不良品・輸入の書類・おもちゃ・見本'**
  String get tqImportHelp;

  /// No description provided for @rdnTitle.
  ///
  /// In ja, this message translates to:
  /// **'読み取りの確認'**
  String get rdnTitle;

  /// No description provided for @rdnSheet.
  ///
  /// In ja, this message translates to:
  /// **'読んだシート（変えると読み直します）'**
  String get rdnSheet;

  /// No description provided for @rdnLook.
  ///
  /// In ja, this message translates to:
  /// **'確かめてほしいこと'**
  String get rdnLook;

  /// No description provided for @rdnOk.
  ///
  /// In ja, this message translates to:
  /// **'確認した'**
  String get rdnOk;

  /// No description provided for @oplFromInvoice.
  ///
  /// In ja, this message translates to:
  /// **'PLに品番がないので、同じファイルのインボイスから補いました（{n} 行・並びと数で照合）'**
  String oplFromInvoice(String n);

  /// No description provided for @oplDiffer.
  ///
  /// In ja, this message translates to:
  /// **'インボイスと数が違う行：{n} 行'**
  String oplDiffer(String n);

  /// No description provided for @oplDifferRow.
  ///
  /// In ja, this message translates to:
  /// **'PL {pl} ／ インボイス {inv}'**
  String oplDifferRow(String pl, String inv);

  /// No description provided for @oplUnnamed.
  ///
  /// In ja, this message translates to:
  /// **'品番のない行：{n} 行（箱と数だけ読みました）'**
  String oplUnnamed(String n);

  /// No description provided for @rtnTag.
  ///
  /// In ja, this message translates to:
  /// **'返品 {n}'**
  String rtnTag(String n);

  /// No description provided for @rtnNone.
  ///
  /// In ja, this message translates to:
  /// **'返品 {n}（引く注文が見つかりません）'**
  String rtnNone(String n);

  /// No description provided for @rtnBasisOnly.
  ///
  /// In ja, this message translates to:
  /// **'納品した注文は1つだけ'**
  String get rtnBasisOnly;

  /// No description provided for @rtnBasisExact.
  ///
  /// In ja, this message translates to:
  /// **'納品した数と一致'**
  String get rtnBasisExact;

  /// No description provided for @rtnBasisLatest.
  ///
  /// In ja, this message translates to:
  /// **'新しい納品から'**
  String get rtnBasisLatest;

  /// No description provided for @rtnHelp.
  ///
  /// In ja, this message translates to:
  /// **'返品（マイナスの数）は、届いた注文の納品数から引きます。引いた分は未納に戻るので、代わりが来ないときは注文の画面で取消にしてください。'**
  String get rtnHelp;

  /// No description provided for @rtnLeft.
  ///
  /// In ja, this message translates to:
  /// **'引ける数 {n}'**
  String rtnLeft(String n);

  /// No description provided for @rtnPickNone.
  ///
  /// In ja, this message translates to:
  /// **'この商品を納品した注文はありません（出荷した分は引けません）'**
  String get rtnPickNone;

  /// No description provided for @rtnTooMany.
  ///
  /// In ja, this message translates to:
  /// **'返品の数が、手元にある納品数（出荷した分を除く）より多くなっています。割り当て直してください'**
  String get rtnTooMany;

  /// No description provided for @othTitle.
  ///
  /// In ja, this message translates to:
  /// **'その他の項目 {n}'**
  String othTitle(String n);

  /// No description provided for @othBefore.
  ///
  /// In ja, this message translates to:
  /// **'以前に読み取った項目（どのステップかの記録なし）'**
  String get othBefore;

  /// No description provided for @othClose.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get othClose;

  /// No description provided for @agnHeldTitle.
  ///
  /// In ja, this message translates to:
  /// **'同じ商品の行が余っています {n} 行（入れていません）'**
  String agnHeldTitle(String n);

  /// No description provided for @agnAddedTitle.
  ///
  /// In ja, this message translates to:
  /// **'同じ商品の行を合計しました {n} 行'**
  String agnAddedTitle(String n);

  /// No description provided for @agnHelp.
  ///
  /// In ja, this message translates to:
  /// **'注文にある行より多く、足すと頼んだ数を超えるため入れていません。別の注文の分でないか確かめ、必要なら数を直してください。'**
  String get agnHelp;

  /// No description provided for @agnHeld.
  ///
  /// In ja, this message translates to:
  /// **'未入力'**
  String get agnHeld;

  /// No description provided for @agnAdded.
  ///
  /// In ja, this message translates to:
  /// **'合計に加算'**
  String get agnAdded;

  /// No description provided for @irTitle.
  ///
  /// In ja, this message translates to:
  /// **'予定外・要確認'**
  String get irTitle;

  /// No description provided for @irWasNone.
  ///
  /// In ja, this message translates to:
  /// **'欠品だったが入荷'**
  String get irWasNone;

  /// No description provided for @irOverPromise.
  ///
  /// In ja, this message translates to:
  /// **'回答より多い'**
  String get irOverPromise;

  /// No description provided for @irClosed.
  ///
  /// In ja, this message translates to:
  /// **'完了した注文に入荷'**
  String get irClosed;

  /// No description provided for @irCancelled.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル後に入荷'**
  String get irCancelled;

  /// No description provided for @irEarly.
  ///
  /// In ja, this message translates to:
  /// **'回答前に入荷'**
  String get irEarly;

  /// No description provided for @irNoOrder.
  ///
  /// In ja, this message translates to:
  /// **'注文にない商品'**
  String get irNoOrder;

  /// No description provided for @irExtra.
  ///
  /// In ja, this message translates to:
  /// **'注文より多い'**
  String get irExtra;

  /// No description provided for @irSameSlip.
  ///
  /// In ja, this message translates to:
  /// **'同じ伝票が登録済み'**
  String get irSameSlip;

  /// No description provided for @irJan.
  ///
  /// In ja, this message translates to:
  /// **'JANが注文と違う'**
  String get irJan;

  /// No description provided for @irCode.
  ///
  /// In ja, this message translates to:
  /// **'品番が注文と違う'**
  String get irCode;

  /// No description provided for @irAmount.
  ///
  /// In ja, this message translates to:
  /// **'金額が数量×単価と合わない'**
  String get irAmount;

  /// No description provided for @irPrice.
  ///
  /// In ja, this message translates to:
  /// **'単価が注文と違う'**
  String get irPrice;

  /// No description provided for @irFree.
  ///
  /// In ja, this message translates to:
  /// **'無償（0円）'**
  String get irFree;

  /// No description provided for @irZero.
  ///
  /// In ja, this message translates to:
  /// **'数量0（理由のみ）'**
  String get irZero;

  /// No description provided for @irEdited.
  ///
  /// In ja, this message translates to:
  /// **'読み取りから数を直した'**
  String get irEdited;

  /// No description provided for @irReturn.
  ///
  /// In ja, this message translates to:
  /// **'返品'**
  String get irReturn;

  /// No description provided for @irShowAll.
  ///
  /// In ja, this message translates to:
  /// **'すべての行（{n}）'**
  String irShowAll(String n);

  /// No description provided for @irShowLook.
  ///
  /// In ja, this message translates to:
  /// **'要確認（{n}）'**
  String irShowLook(String n);

  /// No description provided for @irShowFlag.
  ///
  /// In ja, this message translates to:
  /// **'{what}（{n}）'**
  String irShowFlag(String what, String n);

  /// No description provided for @irSame.
  ///
  /// In ja, this message translates to:
  /// **'同じ伝票が {no} に登録済みです。記録だけ残し、納品数には入れません'**
  String irSame(String no);

  /// No description provided for @irLeftOut.
  ///
  /// In ja, this message translates to:
  /// **'同じ伝票が前の入荷にあるため、納品数には入れていません'**
  String get irLeftOut;

  /// No description provided for @irCount.
  ///
  /// In ja, this message translates to:
  /// **'別の納品として数える'**
  String get irCount;

  /// No description provided for @irSeen.
  ///
  /// In ja, this message translates to:
  /// **'確認済みにする'**
  String get irSeen;

  /// No description provided for @irSeenAll.
  ///
  /// In ja, this message translates to:
  /// **'まとめて確認済みにする（{n}行）'**
  String irSeenAll(String n);

  /// No description provided for @irSeenNote.
  ///
  /// In ja, this message translates to:
  /// **'メモ（任意）'**
  String get irSeenNote;

  /// No description provided for @irSeenBy.
  ///
  /// In ja, this message translates to:
  /// **'確認済み {who}'**
  String irSeenBy(String who);

  /// No description provided for @irLook.
  ///
  /// In ja, this message translates to:
  /// **'要確認 {n}行'**
  String irLook(String n);

  /// No description provided for @irOnlyLook.
  ///
  /// In ja, this message translates to:
  /// **'要確認のある納品書だけ'**
  String get irOnlyLook;

  /// No description provided for @irSlip.
  ///
  /// In ja, this message translates to:
  /// **'伝票 {no}'**
  String irSlip(String no);

  /// No description provided for @irThen.
  ///
  /// In ja, this message translates to:
  /// **'入荷時の予定 {n}'**
  String irThen(String n);

  /// No description provided for @irAddTitle.
  ///
  /// In ja, this message translates to:
  /// **'注文に新しい行として足す'**
  String get irAddTitle;

  /// No description provided for @irAddHelp.
  ///
  /// In ja, this message translates to:
  /// **'どの注文にもない商品を、下の注文に加えます。注文書の数は変わりません。'**
  String get irAddHelp;

  /// No description provided for @irLineState.
  ///
  /// In ja, this message translates to:
  /// **'予定 {promised}・届いた分 {came}'**
  String irLineState(String promised, String came);

  /// No description provided for @irStateNone.
  ///
  /// In ja, this message translates to:
  /// **'欠品'**
  String get irStateNone;

  /// No description provided for @irStateClosed.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get irStateClosed;

  /// No description provided for @irCheck.
  ///
  /// In ja, this message translates to:
  /// **'データの照合'**
  String get irCheck;

  /// No description provided for @irCheckHelp.
  ///
  /// In ja, this message translates to:
  /// **'納品数・入荷・出庫の数を、もとの記録（手順の履歴・直した履歴・納品書・出庫）から計算し直して比べます。見るだけで、何も変えません。'**
  String get irCheckHelp;

  /// No description provided for @irCheckOk.
  ///
  /// In ja, this message translates to:
  /// **'{n} 行すべて合っています'**
  String irCheckOk(String n);

  /// No description provided for @irCheckBad.
  ///
  /// In ja, this message translates to:
  /// **'{n} 件合いません'**
  String irCheckBad(String n);

  /// No description provided for @irBadRow.
  ///
  /// In ja, this message translates to:
  /// **'{what}：今の数 {have}／記録から {want}'**
  String irBadRow(String what, String have, String want);

  /// No description provided for @irBadDelivered.
  ///
  /// In ja, this message translates to:
  /// **'納品数'**
  String get irBadDelivered;

  /// No description provided for @irBadReceived.
  ///
  /// In ja, this message translates to:
  /// **'納品書の合計が納品数より多い'**
  String get irBadReceived;

  /// No description provided for @irBadShipped.
  ///
  /// In ja, this message translates to:
  /// **'出庫数'**
  String get irBadShipped;

  /// No description provided for @irBadStock.
  ///
  /// In ja, this message translates to:
  /// **'納品数より多く出庫'**
  String get irBadStock;

  /// No description provided for @irBadPaper.
  ///
  /// In ja, this message translates to:
  /// **'納品書の行より多く割り当て'**
  String get irBadPaper;

  /// No description provided for @irBadPlace.
  ///
  /// In ja, this message translates to:
  /// **'割り当て先の案件'**
  String get irBadPlace;

  /// No description provided for @irTile.
  ///
  /// In ja, this message translates to:
  /// **'予定外の入荷'**
  String get irTile;

  /// No description provided for @irTilePapers.
  ///
  /// In ja, this message translates to:
  /// **'納品書 {n}枚'**
  String irTilePapers(String n);

  /// No description provided for @irCame.
  ///
  /// In ja, this message translates to:
  /// **'欠品→入荷'**
  String get irCame;

  /// No description provided for @irCameMore.
  ///
  /// In ja, this message translates to:
  /// **'予定より +{n}'**
  String irCameMore(String n);

  /// No description provided for @ndNav.
  ///
  /// In ja, this message translates to:
  /// **'不足の書類'**
  String get ndNav;

  /// No description provided for @ndNavHelp.
  ///
  /// In ja, this message translates to:
  /// **'記録はあるのに書類がないものと、その依頼'**
  String get ndNavHelp;

  /// No description provided for @ndHelp.
  ///
  /// In ja, this message translates to:
  /// **'記録はあるのに、裏付けの書類がないものです。書類を入れると自動で消えます。'**
  String get ndHelp;

  /// No description provided for @ndNone.
  ///
  /// In ja, this message translates to:
  /// **'不足している書類はありません'**
  String get ndNone;

  /// No description provided for @ndCount.
  ///
  /// In ja, this message translates to:
  /// **'{n} 件'**
  String ndCount(String n);

  /// No description provided for @ndDoneCount.
  ///
  /// In ja, this message translates to:
  /// **'資料なしで了承したもの（{n}）'**
  String ndDoneCount(String n);

  /// No description provided for @ndExport.
  ///
  /// In ja, this message translates to:
  /// **'輸出の書類（通関・運送会社）'**
  String get ndExport;

  /// No description provided for @ndSlip.
  ///
  /// In ja, this message translates to:
  /// **'納品明細'**
  String get ndSlip;

  /// No description provided for @ndBill.
  ///
  /// In ja, this message translates to:
  /// **'請求書'**
  String get ndBill;

  /// No description provided for @ndPay.
  ///
  /// In ja, this message translates to:
  /// **'振込控え'**
  String get ndPay;

  /// No description provided for @ndPermit.
  ///
  /// In ja, this message translates to:
  /// **'輸出許可書'**
  String get ndPermit;

  /// No description provided for @ndBl.
  ///
  /// In ja, this message translates to:
  /// **'B/L・AWB'**
  String get ndBl;

  /// No description provided for @ndWhySlip.
  ///
  /// In ja, this message translates to:
  /// **'納品 {total} のうち {qty} は明細がない'**
  String ndWhySlip(String total, String qty);

  /// No description provided for @ndWhyBill.
  ///
  /// In ja, this message translates to:
  /// **'届いた {qty} が、まだ請求書にない'**
  String ndWhyBill(String qty);

  /// No description provided for @ndWhyFile.
  ///
  /// In ja, this message translates to:
  /// **'記録だけで、ファイルがない'**
  String get ndWhyFile;

  /// No description provided for @ndWhyPay.
  ///
  /// In ja, this message translates to:
  /// **'支払い済みで、控えがない'**
  String get ndWhyPay;

  /// No description provided for @ndWhyShip.
  ///
  /// In ja, this message translates to:
  /// **'出荷済みで、ファイルがない'**
  String get ndWhyShip;

  /// No description provided for @ndOpen.
  ///
  /// In ja, this message translates to:
  /// **'未依頼'**
  String get ndOpen;

  /// No description provided for @ndAsked.
  ///
  /// In ja, this message translates to:
  /// **'依頼中（{day} まで）'**
  String ndAsked(String day);

  /// No description provided for @ndLate.
  ///
  /// In ja, this message translates to:
  /// **'期日 {day} を過ぎた'**
  String ndLate(String day);

  /// No description provided for @ndAccepted.
  ///
  /// In ja, this message translates to:
  /// **'資料なしで了承'**
  String get ndAccepted;

  /// No description provided for @ndOrdered.
  ///
  /// In ja, this message translates to:
  /// **'注文日 {day}'**
  String ndOrdered(String day);

  /// No description provided for @ndSince.
  ///
  /// In ja, this message translates to:
  /// **'{day} から'**
  String ndSince(String day);

  /// No description provided for @ndTimes.
  ///
  /// In ja, this message translates to:
  /// **'依頼 {n} 回'**
  String ndTimes(String n);

  /// No description provided for @ndAsk.
  ///
  /// In ja, this message translates to:
  /// **'依頼文を作る'**
  String get ndAsk;

  /// No description provided for @ndPut.
  ///
  /// In ja, this message translates to:
  /// **'書類を入れる'**
  String get ndPut;

  /// No description provided for @ndPutDone.
  ///
  /// In ja, this message translates to:
  /// **'書類を入れました'**
  String get ndPutDone;

  /// No description provided for @ndOpenRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録を開く'**
  String get ndOpenRecord;

  /// No description provided for @ndAccept.
  ///
  /// In ja, this message translates to:
  /// **'資料なしで了承'**
  String get ndAccept;

  /// No description provided for @ndAcceptAll.
  ///
  /// In ja, this message translates to:
  /// **'まとめて資料なしで了承'**
  String get ndAcceptAll;

  /// No description provided for @ndAcceptTitle.
  ///
  /// In ja, this message translates to:
  /// **'{n} 件を資料なしで了承'**
  String ndAcceptTitle(String n);

  /// No description provided for @ndAcceptHelp.
  ///
  /// In ja, this message translates to:
  /// **'一覧から外します。数は変わりません。あとで書類が届けば入れられ、数が増えたときはまた表示されます。'**
  String get ndAcceptHelp;

  /// No description provided for @ndReason.
  ///
  /// In ja, this message translates to:
  /// **'理由（任意）'**
  String get ndReason;

  /// No description provided for @ndReasonHint.
  ///
  /// In ja, this message translates to:
  /// **'例：過去の案件で資料が残っていない'**
  String get ndReasonHint;

  /// No description provided for @ndReopen.
  ///
  /// In ja, this message translates to:
  /// **'未依頼に戻す'**
  String get ndReopen;

  /// No description provided for @ndAskTitle.
  ///
  /// In ja, this message translates to:
  /// **'{who} への依頼文'**
  String ndAskTitle(String who);

  /// No description provided for @ndUntil.
  ///
  /// In ja, this message translates to:
  /// **'返事がほしい日 {day}'**
  String ndUntil(String day);

  /// No description provided for @ndExcel.
  ///
  /// In ja, this message translates to:
  /// **'商品一覧のExcel'**
  String get ndExcel;

  /// No description provided for @ndAskHelp.
  ///
  /// In ja, this message translates to:
  /// **'文は自由に直せます。メールなどに貼り付けて送ってください（自動では送りません）。返事がほしい日を過ぎると赤で知らせます。'**
  String get ndAskHelp;

  /// No description provided for @ndCopy.
  ///
  /// In ja, this message translates to:
  /// **'文をコピーして依頼中にする'**
  String get ndCopy;

  /// No description provided for @ndCopied.
  ///
  /// In ja, this message translates to:
  /// **'コピーしました。依頼中にしました'**
  String get ndCopied;

  /// No description provided for @ndHomeTitle.
  ///
  /// In ja, this message translates to:
  /// **'不足の書類　{n} 件'**
  String ndHomeTitle(String n);

  /// No description provided for @ndHomeLate.
  ///
  /// In ja, this message translates to:
  /// **'期日を過ぎた {n} 件'**
  String ndHomeLate(String n);

  /// No description provided for @ndHomeAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて見る'**
  String get ndHomeAll;

  /// No description provided for @ndNotice.
  ///
  /// In ja, this message translates to:
  /// **'書類が足りない記録が {n} 件（期日を過ぎた {late} 件）'**
  String ndNotice(String n, String late);

  /// No description provided for @ndNoPaper.
  ///
  /// In ja, this message translates to:
  /// **'記録しました。納品明細がないので「不足の書類」に入れました'**
  String get ndNoPaper;

  /// No description provided for @ndProof.
  ///
  /// In ja, this message translates to:
  /// **'入力済みの分の明細。数は増えない'**
  String get ndProof;

  /// No description provided for @ndCountAs.
  ///
  /// In ja, this message translates to:
  /// **'この明細の数え方'**
  String get ndCountAs;

  /// No description provided for @ndCountAuto.
  ///
  /// In ja, this message translates to:
  /// **'自動（伝票の日付で判断）'**
  String get ndCountAuto;

  /// No description provided for @ndCountAllNew.
  ///
  /// In ja, this message translates to:
  /// **'すべて新しい納品として数える'**
  String get ndCountAllNew;

  /// No description provided for @ndCountAllProof.
  ///
  /// In ja, this message translates to:
  /// **'すべて入力済みの分（数は増やさない）'**
  String get ndCountAllProof;

  /// No description provided for @ndCountSum.
  ///
  /// In ja, this message translates to:
  /// **'入力済みの分 {proof} ／ 新しい納品 {fresh}'**
  String ndCountSum(String proof, String fresh);

  /// No description provided for @ndToNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい納品として数える'**
  String get ndToNew;

  /// No description provided for @ndToProof.
  ///
  /// In ja, this message translates to:
  /// **'入力済みの分にする（数を戻す）'**
  String get ndToProof;

  /// No description provided for @ndErrRoom.
  ///
  /// In ja, this message translates to:
  /// **'明細のない納品数より多いため、入力済みの分にはできません'**
  String get ndErrRoom;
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
