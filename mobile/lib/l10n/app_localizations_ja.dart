// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Chongko';

  @override
  String get search => '検索';

  @override
  String get retry => '再試行';

  @override
  String get signOut => 'サインアウト';

  @override
  String get somethingWentWrong => '問題が発生しました';

  @override
  String get errorPermissionDenied => 'この操作を行う権限がありません。';

  @override
  String get errorInspectionCompleted =>
      'この検品はすでに完了しています。画面を開き直して最新の結果を確認してください。';

  @override
  String get errorReceiptInspected => '検品が完了した入荷は取り消せません。在庫を直す場合は在庫調整を使ってください。';

  @override
  String get errorInspectionClosedReceiveNew =>
      'この入荷の検品はすでに完了しています。追加の商品は、同じ入荷予定の新しい入荷として照合してください。';

  @override
  String get languageTooltip => '言語を選択';

  @override
  String get textSizeMenu => '文字サイズ';

  @override
  String get textSizeNormal => '標準';

  @override
  String get textSizeLarge => '大';

  @override
  String get textSizeXLarge => '特大';

  @override
  String get textSizeXXLarge => '最大';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '中文';

  @override
  String get brandSubtitle => 'WMS';

  @override
  String get signIn => 'サインイン';

  @override
  String get signInSubtitle => '検品を始めるにはサインイン';

  @override
  String get email => 'メールアドレス';

  @override
  String get password => 'パスワード';

  @override
  String get emailRequired => 'メールアドレスを入力してください';

  @override
  String get passwordRequired => 'パスワードを入力してください';

  @override
  String get show => '表示';

  @override
  String get hide => '非表示';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の明細',
    );
    return '$_temp0';
  }

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get working => '処理中…';

  @override
  String get actionOk => 'OK';

  @override
  String get close => '閉じる';

  @override
  String get qcErrorUnconverted => '自社商品に変換していない行は合格にできません。先に「自社商品に変換」してください。';

  @override
  String get qcErrorNotSampling => 'この検品は抜き取り検品ではありません';

  @override
  String get qcErrorNoJan => '変換先の商品にJANが登録されていません';

  @override
  String get qcErrorSerialConvert => 'シリアル管理の行は変換できません。入荷を取り消して受け直してください';

  @override
  String get productMakerRequired => 'メーカーを入力してください（商品には必ずメーカーが必要です）';

  @override
  String get errorOffline => '通信できません。確定は通信が戻ってから行ってください（数え・検品の記録は端末に保存されます）。';

  @override
  String get errorAiCredits =>
      'AIの利用枠（前払いクレジット・回数上限）を使い切っているため、AIで読み取れませんでした。Google AI Studio で残高と請求設定を確認してください。Excel・CSV と文字の入ったPDFはAIなしでも読み取れます。';

  @override
  String get errorAiKey =>
      'AIのAPIキーが使えないため、AIで読み取れませんでした。管理 → AIの稼働状況 で接続テストをしてください。';

  @override
  String get copyAction => 'コピー';

  @override
  String copiedValue(String value) {
    return '「$value」をコピーしました';
  }

  @override
  String get siUndoBelowZero =>
      'この商品はすでに出庫・移動などで在庫が減っているため、検品を取り消すと在庫がマイナスになります。先に在庫を確認してください。';

  @override
  String get errUninspectCovered =>
      'この行は予定外の入荷で入庫済みの分です。取り消すときは、請求書の取込ごと取り消してください。';

  @override
  String get errUninspectInvoiced =>
      'この行はすでに請求書の取込と紐付いています。先に請求書の取込を取り消してください。';

  @override
  String get errUnplannedNoProducts => '商品ライブラリーにある商品が1つもないため入庫できません';

  @override
  String get errCoverUnavailable =>
      '紐付けようとした予定外の入荷が、すでに別の請求書と紐付いているか取り消されています。画面を読み込み直してください。';

  @override
  String get errInvoiceMixedWarehouses =>
      '倉庫の違う予定外の入荷は、1枚の請求書でまとめられません。倉庫ごとに分けて登録してください。';

  @override
  String get errNoInvoiceNote => '「その他」を選んだときはメモを入れてください';

  @override
  String get wmErrEmpty => 'メモを入力してください';

  @override
  String get wmErrLong => 'メモは4000文字までです';

  @override
  String get wmErrDate => 'カレンダーのメモには日付を選んでください';

  @override
  String get ofErrDuplicate => '同じファイルはすでに出庫済みです';

  @override
  String get ofErrNoLines => '出庫する行がありません';

  @override
  String get ofErrUndone => 'この出庫はすでに取り消されています';

  @override
  String get ppErrPrice => '単価を入れてください';

  @override
  String get ppErrSupplier => '仕入先を選ぶか名前を入れてください';

  @override
  String get ofErrNotPlanned => 'この出庫は予定ではありません（すでに確定・取り消し済み）';

  @override
  String get ofErrShipDayFuture => '未来の日付では出庫済みにできません。実際に出した日を選んでください。';

  @override
  String get ofErrNotShipped => 'この出庫は出庫済みではありません';

  @override
  String get ofErrNotEditable =>
      'この出庫は出庫済みか取り消し済みのため、中身を直せません。直すときは「出庫予定に戻す」を使ってください。';

  @override
  String get themeMenu => 'デザイン';

  @override
  String get themeStyleHeader => 'デザイン';

  @override
  String get themeModeHeader => '明るさ';

  @override
  String get themeNeutral => 'シンプル';

  @override
  String get themeNeutralHint => '白黒の落ち着いた画面（Neutral）';

  @override
  String get themeMatcha => 'ナチュラル';

  @override
  String get themeMatchaHint => '抹茶の緑とクリーム色（Matcha）';

  @override
  String get themeStone => 'ビジネス';

  @override
  String get themeStoneHint => '青みの灰色、角が控えめ（Stone）';

  @override
  String get themeChocolate => 'あたたか';

  @override
  String get themeChocolateHint => '茶色とベージュ、見出しは明朝風（Chocolate）';

  @override
  String get themeY2k => 'ポップ';

  @override
  String get themeY2kHint => '藤色の背景、角ばった線（Y2K）';

  @override
  String get themeModeSystem => '端末に合わせる';

  @override
  String get themeModeLight => 'ライト';

  @override
  String get themeModeDark => 'ダーク';

  @override
  String get ofErrCardRequired => '出荷先カードが選ばれていません。出荷先カードを選んでから出庫してください。';

  @override
  String rqErrReceiptPrice(String rows) {
    return '仕入単価がない行があります（$rows行目）。入荷では仕入単価が必須です（システム管理者が「必須項目の設定」で変えられます）。';
  }

  @override
  String rqErrShipPrice(String rows) {
    return '出荷単価がない行があります（$rows行目）。出庫・在庫外出荷では各行の単価が必須です。「中身を直す」で入れてください。';
  }

  @override
  String get rqErrShipRate => '元の行がありますが、レート（1元＝?円）が決まっていません。「通貨・レート」で入れてください。';

  @override
  String get ocLocked => '出庫済みのため、費用と証拠を変えられるのはシステム管理者だけです。';

  @override
  String get ocErrNegative => 'マイナスの金額は入れられません';

  @override
  String get umErrSelfAdmin => 'ご自身のシステム管理者の権限は外せません';

  @override
  String get umErrLastAdmin => 'システム管理者が1人もいなくなるため、外せません';

  @override
  String get pcNavDashboard => 'ダッシュボード';

  @override
  String get pcNavCases => '注文';

  @override
  String get pcNavShipments => '出庫・パッキング';

  @override
  String get pcStatusInquiry => '返信待ち';

  @override
  String get pcStatusAnswered => '返信あり';

  @override
  String get pcStatusReplied => '最終案を送付';

  @override
  String get pcStatusConfirmed => '正式発注済み';

  @override
  String get pcStatusDelivered => '納品あり';

  @override
  String get pcStatusClosed => '完了';

  @override
  String get pcStepInquiry => '発注（問い合わせ）';

  @override
  String get pcStepAnswer => '仕入先の返信';

  @override
  String get pcStepReply => '最終案（数量の調整）';

  @override
  String get pcStepConfirm => '正式発注';

  @override
  String get pcStepDelivery => '納品';

  @override
  String get pcStepShipment => '出庫';

  @override
  String get pcStepNote => 'メモ';

  @override
  String get pcColNo => 'No';

  @override
  String get pcColJan => 'JAN';

  @override
  String get pcColMaker => 'メーカー';

  @override
  String get pcColProductCode => '品番';

  @override
  String get pcColName => '商品名';

  @override
  String get pcColNote => '備考';

  @override
  String get pcColWished => '希望';

  @override
  String get pcColAvailable => '有無';

  @override
  String get pcColAvailableQty => '提供可能';

  @override
  String get pcColOfferGap => '差(提供−希望)';

  @override
  String get pcColReply => '最終案';

  @override
  String get pcColConfirmed => '正式発注';

  @override
  String get pcColDelivered => '納品';

  @override
  String get pcColDeliveredSoFar => '納品済';

  @override
  String get pcColDeliveredNow => '今回納品';

  @override
  String get pcColDeliveryGap => '差(納品−確定)';

  @override
  String get pcColShipped => '出庫';

  @override
  String get pcColStock => '在庫';

  @override
  String get pcColGap => '差';

  @override
  String get pcColQty => '数量';

  @override
  String get pcColPallet => 'パレット';

  @override
  String get pcColPalletSize => 'サイズ';

  @override
  String get pcColWeight => '重量(kg)';

  @override
  String get pcAvailYes => 'あり';

  @override
  String get pcAvailNo => 'なし';

  @override
  String get pcAvailPartial => '一部';

  @override
  String get pcErrOverStock => 'この注文の在庫を超えています';

  @override
  String get pcErrCaseClosed => '完了した案件です（再開してから記録してください）';

  @override
  String get pcErrNoLines => '商品の行がありません';

  @override
  String get pcErrShipmentEmpty => 'パッキングリストに商品がありません';

  @override
  String get pcErrShipmentNotPlanned => '出庫済み・取消済みのため変更できません';

  @override
  String get pcErrFileKind => '読めないファイルです（Excel・CSV・PDF・画像）';

  @override
  String get pcErrNotPermitted => 'この操作の権限がありません';

  @override
  String get pcSupplier => '仕入先';

  @override
  String get pcWarehouse => '納品先倉庫';

  @override
  String get pcClassCode => '識別コード';

  @override
  String get pcClassCodeHelp => '納品先の識別番号';

  @override
  String get pcWishDate => '作成日';

  @override
  String get pcWishDateHelp => 'ファイル名の8桁から自動';

  @override
  String pcWishDateShort(String s) {
    return '作成日 $s';
  }

  @override
  String get pcCaseNo => '案件番号';

  @override
  String get pcStatus => '状態';

  @override
  String get pcTotal => '合計';

  @override
  String get pcTitle => '件名';

  @override
  String get pcNote => 'メモ';

  @override
  String get pcSentAt => '送信日時';

  @override
  String get pcHappenedAt => '日時';

  @override
  String get pcCaseHeader => '案件';

  @override
  String get pcLines => '商品';

  @override
  String pcLinesCount(int n) {
    return '$n行';
  }

  @override
  String pcDaysSince(int n) {
    return '$n日経過';
  }

  @override
  String pcAfterDays(int n) {
    return '+$n日';
  }

  @override
  String pcDeliveredOn(String s) {
    return '納品日 $s';
  }

  @override
  String get pcInquiryHeading => '発注（在庫・供給可否のお問い合わせ）';

  @override
  String get pcComparisonHeading => '希望・回答・確定・納品の比較';

  @override
  String get pcComparison => '比較表';

  @override
  String get pcPackingList => 'パッキングリスト';

  @override
  String get pcShipNo => '出庫番号';

  @override
  String get pcShipDate => '出庫日';

  @override
  String get pcDestination => '送り先';

  @override
  String get pcPalletCount => 'パレット数';

  @override
  String pcPalletCountN(int n) {
    return '$nパレット';
  }

  @override
  String pcPalletNo(int n) {
    return 'パレット $n';
  }

  @override
  String pcPalletTotal(int n) {
    return 'パレット $n 小計';
  }

  @override
  String pcAlertsTitle(int n) {
    return '発注日から$n日以上出庫していない商品';
  }

  @override
  String get pcAlertsNone => '該当する商品はありません';

  @override
  String get pcAlertsTile => '35日超 未出庫';

  @override
  String pcAlertQty(String shipped, String target, String held) {
    return '出庫 $shipped / $target\n在庫 $held';
  }

  @override
  String get pcOpenCases => '進行中の案件';

  @override
  String get pcStockLines => '出庫待ちの在庫(行)';

  @override
  String get pcPlannedShipments => '出庫予定';

  @override
  String get pcFilterOpen => '進行中';

  @override
  String get pcFilterAll => 'すべて';

  @override
  String get pcSearchHint => '案件番号・仕入先・JAN・品番・商品名';

  @override
  String get pcDeliveredRange => '納品日';

  @override
  String get pcClearDates => '日付を解除';

  @override
  String get pcNoCases => '注文はありません';

  @override
  String get pcNewInquiry => '新しい発注';

  @override
  String pcCasesShown(int n) {
    return '$n件';
  }

  @override
  String get pcReorder => '再注文';

  @override
  String pcReorderAll(int n) {
    return '表示中の$n件を再注文';
  }

  @override
  String pcReorderAllConfirm(int n, String s) {
    return '$n件の注文を、納品された数で再注文します（発注日 $s）。';
  }

  @override
  String pcReorderedN(int n) {
    return '$n件の注文を作成しました';
  }

  @override
  String pcReorderOf(String s) {
    return '再注文元: $s';
  }

  @override
  String get pcSaveInquiry => '発注を保存';

  @override
  String get pcNeedSupplier => '仕入先を選んでください';

  @override
  String get pcReadFile => 'ファイルから読み込む';

  @override
  String get pcAddRow => '行を追加';

  @override
  String get pcRemoveRow => '行を外す';

  @override
  String pcFromFile(String s) {
    return '読み込んだファイル: $s';
  }

  @override
  String get pcLinesEmptyHint => '希望リスト（Excel・CSV・PDF）を読み込むか、行を追加してください。';

  @override
  String pcReadDone(int n) {
    return '$n行を読み取りました';
  }

  @override
  String pcReadMatched(int a, int b) {
    return '$a行を案件の商品に反映、$b行を新しく追加';
  }

  @override
  String get pcReadingTitle => '読み取り中';

  @override
  String pcReadingElapsed(String s) {
    return '経過 $s（PDFは1〜3分ほどかかります）';
  }

  @override
  String get pcCancel => 'キャンセル';

  @override
  String get pcSave => '保存';

  @override
  String get pcRecord => '記録する';

  @override
  String pcRecordStep(String s) {
    return '$sを記録';
  }

  @override
  String get pcStepWhen => 'いつ';

  @override
  String get pcStepHint => '空欄の行は送りません。「前の数で埋める」で前のステップの数を入れてから直せます。';

  @override
  String get pcDeliveryHint => '今回届いた数を入れます（前回までの納品に足されます）。';

  @override
  String get pcFillPrevious => '前の数で埋める';

  @override
  String get pcFillRemaining => '残りの数で埋める';

  @override
  String get pcTimeline => '経過';

  @override
  String get pcNoSteps => 'まだ記録はありません';

  @override
  String get pcFile => 'ファイル';

  @override
  String get pcExportInquiry => '発注用Excel';

  @override
  String get pcExportComparison => '比較表Excel';

  @override
  String get pcEditHeader => '案件を編集';

  @override
  String get pcClose => '完了にする';

  @override
  String get pcReopen => '再開する';

  @override
  String get pcClosedHint => '完了した案件です。記録するにはメニューから再開してください。';

  @override
  String get pcNoShipments => 'パッキングリストはありません';

  @override
  String get pcNewShipment => '新しいパッキングリスト';

  @override
  String get pcShipPlanned => '出庫予定';

  @override
  String get pcShipShipped => '出庫済み';

  @override
  String get pcShipCancelled => '取消';

  @override
  String get pcShipmentHeader => '出庫';

  @override
  String pcStockToShip(int n) {
    return 'この注文の在庫（$n行）';
  }

  @override
  String get pcNoStock => '出庫できる在庫はありません';

  @override
  String pcLeft(String s) {
    return '残 $s';
  }

  @override
  String pcAddToPallet(int n) {
    return 'パレット $n に積む';
  }

  @override
  String get pcAddPallet => 'パレットを追加';

  @override
  String get pcRemovePallet => 'パレットを外す';

  @override
  String get pcPalletCurrent => '積み先';

  @override
  String get pcPalletEmptyHint => '上の在庫から「積む」で載せます';

  @override
  String get pcSavePlan => '予定を保存';

  @override
  String get pcShipNow => '出庫する';

  @override
  String get pcCancelShipment => '予定を取り消す';

  @override
  String get pcShipConfirmTitle => '出庫しますか？';

  @override
  String pcShipConfirmBody(String day, String qty) {
    return '$day に合計 $qty を出庫し、各案件の在庫から引きます。';
  }

  @override
  String get pcShippedToast => '出庫しました';

  @override
  String get pcSavedToast => '保存しました';

  @override
  String get pcExportPackingXlsx => 'パッキングリストをダウンロード（Excel）';

  @override
  String get pcExportPackingPdf => 'パッキングリスト（PDF・印刷用）';

  @override
  String get pcStepInvoice => '請求書・支払';

  @override
  String get pcColUnitPrice => '単価';

  @override
  String get pcColNameEn => '英語名（一般名称）';

  @override
  String get pcColDescriptionEn => 'Description（英語の一般名称）';

  @override
  String get pcColAmount => '金額';

  @override
  String get pcInvoiced => '請求書あり';

  @override
  String get pcPaid => '支払済み';

  @override
  String get pcInvoiceSection => '請求書';

  @override
  String get pcPaymentSection => '支払（振込）';

  @override
  String get pcInvoicedAt => '請求書の受領日時';

  @override
  String get pcInvoiceNo => '請求書番号';

  @override
  String get pcInvoiceAmount => '請求金額';

  @override
  String get pcInvoiceFile => '請求書ファイル';

  @override
  String get pcPaidAt => '支払日時';

  @override
  String get pcPaidAmount => '支払金額';

  @override
  String get pcPaymentFile => '振込控え';

  @override
  String get pcPaidInFull => '請求金額どおり支払';

  @override
  String get pcNotYet => '未';

  @override
  String get pcNoFile => 'ファイルなし';

  @override
  String get pcChooseFile => 'ファイルを選ぶ';

  @override
  String get pcReadInvoice => '請求書を読み取る';

  @override
  String pcInvoiceRead(int n) {
    return '$n行の単価を読み取りました';
  }

  @override
  String get pcUnitPrices => '単価';

  @override
  String pcLinesTotal(String s) {
    return '合計 $s';
  }

  @override
  String get pcEventInvoice => '請求書を受領';

  @override
  String get pcEventPayment => '支払（振込）';

  @override
  String get pcEventCorrection => '修正';

  @override
  String get pcTapToCorrect => '読み取りの誤りは行をタップして修正できます（修正の前後は経過に残ります）。';

  @override
  String get pcCorrected => '修正あり';

  @override
  String pcCorrectLine(int n) {
    return '$n行目を修正';
  }

  @override
  String get pcCorrectHint => '修正できるのは発注管理の権限がある人だけです。修正前の内容と理由は経過に残ります。';

  @override
  String get pcCorrectWhy => '修正の理由（例: 読み取り違い）';

  @override
  String get pcRemoveLine => 'この行を外す';

  @override
  String get pcFillEnglish => '英語名をAIで付ける';

  @override
  String pcEnglishFilled(int n) {
    return '$n件の英語名を付けました';
  }

  @override
  String pcJanDiffersCase(String a, String b) {
    return '品番で照合しましたが、ファイルのJAN $a が案件のJAN $b と違います';
  }

  @override
  String pcJanWarnings(int n) {
    return 'JANの不一致 $n件（赤い行）を確認してください';
  }

  @override
  String get pcExportShipmentInvoice => 'インボイス（国内配送・Excel）';

  @override
  String get pcPickByCodeHint => '品番・JANを入力/スキャンしてEnterで積む';

  @override
  String pcCodeManyHits(int n) {
    return '$n件あります。絞り込んで選んでください';
  }

  @override
  String get pcNoneLeft => '残りがありません';

  @override
  String pcPickedToPallet(String name, String qty, int n) {
    return '$name を $qty パレット $n に積みました';
  }

  @override
  String get pcStageOrder => '発注';

  @override
  String get pcStageAnswer => '返信';

  @override
  String get pcStageReply => '最終案・正式発注';

  @override
  String get pcStageConfirm => '正式発注';

  @override
  String get pcStageInvoice => '請求・支払';

  @override
  String get pcStageDelivery => '納品';

  @override
  String get pcStagePacking => '在庫整理（パレット）';

  @override
  String get pcStageShipment => '出庫';

  @override
  String get pcStageShipmentInvoice => 'インボイス作成';

  @override
  String get pcStageDone => '済';

  @override
  String get pcStagePartial => '進行中';

  @override
  String get pcStageNone => '未';

  @override
  String get pcOrderFlow => '注文の流れ';

  @override
  String get pcOrderHeader => '注文';

  @override
  String get pcOrderNo => '注文番号';

  @override
  String pcSuppliersSection(int n) {
    return '仕入先（$n社）';
  }

  @override
  String get pcAddSupplier => '仕入先を追加';

  @override
  String get pcSuppliersAsked => '問い合わせる仕入先';

  @override
  String get pcSuppliersAskedHelp => '選んだ仕入先それぞれに同じ発注リストを送ります';

  @override
  String get pcAskForLines => '問い合わせる商品';

  @override
  String get pcSendInquiry => '発注（問い合わせ）を作成';

  @override
  String get pcShipmentsSection => '出庫・パッキング';

  @override
  String get pcNoShipmentsForOrder => 'まだ出庫はありません';

  @override
  String pcWithOtherOrders(int n) {
    return '他$n件の注文と同梱';
  }

  @override
  String get pcDocsSection => '書類';

  @override
  String get pcNoDocs => '書類はまだありません';

  @override
  String get pcDownload => 'ダウンロード';

  @override
  String get pcDocOrderSheet => '発注書';

  @override
  String get pcDocComparison => '比較表';

  @override
  String get pcDocPackingList => 'パッキングリスト';

  @override
  String get pcDocInvoice => 'インボイス';

  @override
  String get pcDocOther => '書類';

  @override
  String pcDocKept(String kind, int v) {
    return '$kindを保存しました（v$v）';
  }

  @override
  String pcEventDoc(String kind, int v) {
    return '$kind 作成（v$v）';
  }

  @override
  String pcEventPacking(String s) {
    return '在庫整理（パレット） $s';
  }

  @override
  String pcEventShipped(String s) {
    return '出庫 $s';
  }

  @override
  String get pcEditOrder => '注文を編集';

  @override
  String get pcEditOrderHint => '識別コード・倉庫・発注日は各仕入先の案件にも反映されます';

  @override
  String get pcColOrderGap => '差(正式発注−発注)';

  @override
  String get pcPerSupplierHint => '仕入先の列: 提供可能 / 正式発注';

  @override
  String get pcExtrasTitle => '仕入先からの追加提案（発注になかった商品）';

  @override
  String get pcWishListFile => '発注リスト（元ファイル）';

  @override
  String get pcOpenOrders => '進行中の注文';

  @override
  String get pcShipmentOrdersDocs => '注文と書類';

  @override
  String get pcColJanFound => 'JAN（品番から）';

  @override
  String get pcTakeFoundJan => 'このJANにする';

  @override
  String get pcTookFoundJanNote => '品番から見つけたJANに修正';

  @override
  String get pcJanSrcLibrary => '商品マスター';

  @override
  String get pcJanSrcSupplier => '仕入先コード';

  @override
  String get pcJanSrcHistory => '過去の確認';

  @override
  String get pcJanSrcCatalog => 'メーカーカタログ';

  @override
  String get pcJanSrcWeb => 'AI検索（ネット）';

  @override
  String get pcJanMissNotFound => '見つからず';

  @override
  String get pcJanMissRecent => '最近探して見つからず';

  @override
  String get pcJanMissNoCode => '品番なし';

  @override
  String get pcJanMissError => '検索できず';

  @override
  String pcJanMismatch(String jan, String found, String src) {
    return 'JAN $jan は品番のJAN $found（$src）と違います';
  }

  @override
  String pcJanMismatchBanner(int n) {
    return 'JANが品番のJANと違う商品が$n件あります（赤い行）。行をタップして確認・修正してください。';
  }

  @override
  String get pcFindingJans => '品番からJANを確認中';

  @override
  String get pcFindingJansHint =>
      '商品マスター・仕入先コード・カタログを見たあと、残りをAIがネットで探します（1件10〜20秒ほど）。';

  @override
  String pcFindingJansCount(int a, int b) {
    return '$a / $b 件';
  }

  @override
  String get pcStopHere => 'ここで止める';

  @override
  String get pcCheckJans => '品番からJANを確認';

  @override
  String pcCheckedJansNote(int n, int bad) {
    return '品番からJANを確認: $n件見つかり、不一致 $bad件';
  }

  @override
  String get pcTakeAllFound => '品番のJANにそろえる';

  @override
  String pcTakeAllFoundConfirm(int n) {
    return '$n件のJANを品番から見つけたJANに修正します（修正履歴に残ります）。';
  }

  @override
  String get pcOpenInOffice => 'ONLYOFFICEで開く（編集）';

  @override
  String get pcOfficeOpened => 'ONLYOFFICEで開きました。保存すると新しい版として戻ります。';

  @override
  String get pcOfficeNotConfigured => 'ONLYOFFICEがまだ設定されていません（サーバーの場所と合言葉）';

  @override
  String get pcOfficeFileKind => 'この形式はONLYOFFICEで開けません';

  @override
  String get pcOfficeCannotOpen => 'ブラウザを開けませんでした';

  @override
  String get pcUploadVersion => '新しい版をアップロード';

  @override
  String get catNav => 'カタログ';

  @override
  String get catTitle => 'カタログ';

  @override
  String get catHint =>
      'メーカーのカタログ（PDF・価格表など）を年度とメーカーごとに置く場所です。PDFはJANを読み取り、品番からのJAN確認に使います。';

  @override
  String get catUpload => 'カタログを追加';

  @override
  String catUploadTitle(int n) {
    return 'カタログを追加（$n件）';
  }

  @override
  String catYear(int n) {
    return '$n年';
  }

  @override
  String get catYearLabel => '年度';

  @override
  String get catMaker => 'メーカー';

  @override
  String get catAllMakers => 'すべてのメーカー';

  @override
  String get catName => 'カタログ名';

  @override
  String get catFilterHint => 'カタログ名・メーカーで絞り込み';

  @override
  String get catShowHidden => 'しまったものも表示';

  @override
  String get catNoFiles => 'まだカタログはありません。「カタログを追加」から入れてください。';

  @override
  String catJans(int n) {
    return 'JAN $n件';
  }

  @override
  String get catNotRead => 'JAN未読み取り';

  @override
  String get catHidden => 'しまったもの';

  @override
  String get catOpen => '開く';

  @override
  String get catReadJans => 'JANを読み取る';

  @override
  String get catReadAgain => 'JANを読み取り直す';

  @override
  String get catEdit => 'カタログの情報を編集';

  @override
  String get catHide => 'しまう（一覧から外す）';

  @override
  String get catUnhide => '一覧に戻す';

  @override
  String catKept(String s) {
    return '$s を保存しました';
  }

  @override
  String get catReadOnPc => 'JANの読み取りはパソコンのブラウザ版で行います';

  @override
  String catReading(String s) {
    return '$s を読み取り中';
  }

  @override
  String catReadingPages(int page, int pages, int entries) {
    return '$page / $pages ページ · JAN $entries件';
  }

  @override
  String catReadDone(int n) {
    return 'JANを$n件読み取りました。品番からのJAN確認に使われます。';
  }

  @override
  String get catReadNotPermitted => 'JANの読み取りには商品管理の権限が必要です（ファイルは保存済み）';

  @override
  String get catReadJansOnUpload => 'PDFのJANを読み取る';

  @override
  String get catReadJansOnUploadHint =>
      '品番とJANの組を取り出し、品番からのJAN確認に使います（数分かかることがあります）';

  @override
  String get catSearchTitle => 'カタログの中を探す';

  @override
  String get catSearchHint => '品名（語をスペースで区切る）・品番・JAN';

  @override
  String catHits(int n) {
    return '$n件';
  }

  @override
  String catPage(String s) {
    return '$sページ';
  }

  @override
  String catWebTitle(int n) {
    return 'メーカーのWebカタログ（$n件）';
  }

  @override
  String get catWebHint => 'メーカーのサイトのカタログから読み取ったもの（毎月読み直し）';

  @override
  String get navGroupOrders => '注文';

  @override
  String get navOrders => '注文一覧';

  @override
  String get navOrdersHelp => '発注から支払・出庫まで、注文ごとの進み具合';

  @override
  String get navOrderNewHelp => '発注Excelを読み込み、注文を作る';

  @override
  String get navWaitAnswer => '返信待ち';

  @override
  String get navWaitAnswerHelp => '仕入先からの返信（Excel②）がまだの注文';

  @override
  String get navWaitConfirm => '最終案待ち';

  @override
  String get navWaitConfirmHelp => '返信は来たが、まだ最終案（＝正式発注）を決めていない注文';

  @override
  String get navWaitPay => '支払待ち';

  @override
  String get navWaitPayHelp => '正式発注したが、まだ支払っていない仕入先のある注文';

  @override
  String get navGroupWarehouse => '倉庫作業';

  @override
  String get navWaitDelivery => '納品待ち';

  @override
  String get navWaitDeliveryHelp => '正式発注したが、まだ納品のない仕入先のある注文';

  @override
  String get navPacking => '在庫整理・パッキング';

  @override
  String get navPackingHelp => '納品された商品をパレットにまとめ、出庫を作る';

  @override
  String get navShipments => '出庫・インボイス';

  @override
  String get navShipmentsHelp => '出庫と国内配送のインボイス';

  @override
  String get navGroupLibrary => '資料';

  @override
  String get navDocuments => '書類';

  @override
  String get navDocumentsHelp => '注文書・返信・請求書・パッキングリストなど全ての書類';

  @override
  String get navCatalogsHelp => 'Webカタログと PDF カタログ';

  @override
  String get navDashboardHelp => '今日やること・35日アラート';

  @override
  String get navOrderDetail => '注文';

  @override
  String get navCaseDetail => '仕入先';

  @override
  String get navShipmentDetail => '出庫';

  @override
  String get navExpand => 'メニューを広げる';

  @override
  String get navCollapse => 'メニューを畳む';

  @override
  String get navFilter => 'メニューを絞り込む';

  @override
  String get navMenu => 'メニュー';

  @override
  String get navSearchHint => '注文番号・品番・JAN・仕入先で検索';

  @override
  String get navAllAlerts => 'すべてのアラートを見る';

  @override
  String get navAllWarehouses => 'すべての倉庫';

  @override
  String get docsSearchHint => 'ファイル名・注文番号・仕入先・出庫番号';

  @override
  String get docsAllVersions => '古い版も表示';

  @override
  String get docsNone => '書類はまだありません';

  @override
  String docsVersions(int n) {
    return '全$n版';
  }

  @override
  String get orderStepFile => '発注ファイル';

  @override
  String get orderStepCheck => '内容・JANの確認';

  @override
  String get orderStepSuppliers => '仕入先・倉庫';

  @override
  String get orderStepSave => '保存';

  @override
  String stepNow(String step) {
    return '今: $step';
  }

  @override
  String get nextWorkTitle => '次にやること';

  @override
  String get nextWorkNone => '今やることはありません';

  @override
  String get nextWorkDone => 'この仕入先の作業は済みました';

  @override
  String get hintInquiry => '発注書（Excel①）を出力して仕入先へ送り、返信（Excel②）が来たら記録します';

  @override
  String get hintAnswered => '返信と比較表を確かめ、数量を直して最終案を記録します';

  @override
  String get hintReplied => '最終案を出力して仕入先へ送り、了承されたら「最終案のまま正式発注に登録」で正式発注にします';

  @override
  String get hintPay => '請求書が届いたら請求・支払を記録し、納品と合っているか確かめます。支払いは後からでも記録できます';

  @override
  String get hintWaitDelivery => '納品書（パッキングリスト）が来たら納品を記録します';

  @override
  String get hintDelivered => '納品済み。倉庫作業でパッキングして出庫します';

  @override
  String get docSendOrderSheet => '発注書（Excel①）を出力';

  @override
  String get docSendComparison => '比較表を出力';

  @override
  String get docSendFinalOffer => '最終案を出力';

  @override
  String get docSendPurchaseOrder => '正式発注書を出力';

  @override
  String get finalOfferHeading => '最終案（数量の調整）';

  @override
  String get purchaseOrderHeading => '正式発注書';

  @override
  String get otherRecords => 'ほかの記録:';

  @override
  String packingHint(int n) {
    return '納品済みで未出庫 $n 点';
  }

  @override
  String plannedShipments(int n) {
    return '作成中のパッキングリスト $n 件';
  }

  @override
  String get goPacking => 'パッキングへ';

  @override
  String get docReceived => '受け取った書類';

  @override
  String get shipStepPack => 'パレットに積む';

  @override
  String get shipStepEnglish => '英語名';

  @override
  String get shipSaveFirst => '書類を出庫の履歴に残すには、先に「予定を保存」を押してください';

  @override
  String get codeSearchTitle => '品番で探して追加';

  @override
  String get codeSearchHelp =>
      '商品ライブラリ・過去の注文・メーカーのカタログ・Webで調べた結果から探します。選ぶと JAN・メーカー・品名が入ります（黄色は補充した項目）。';

  @override
  String get codeSearchHint => '品番の一部（例: AW-165）';

  @override
  String get codeSearchMaker => 'メーカー（任意）';

  @override
  String get codeSearchNone => '見つかりません。行を追加して「足りない項目を補充」を押すと Web でも探します。';

  @override
  String get codeSearchAdd => '追加';

  @override
  String get fillMissing => '足りない項目を補充';

  @override
  String fillDone(int jan, int maker, int name) {
    return '補充しました: JAN $jan件・メーカー $maker件・品名 $name件';
  }

  @override
  String get fillNothing => '補充できる項目はありませんでした';

  @override
  String get saveCompleted => '完成ファイルを保存';

  @override
  String get filledSuffix => '補充済み';

  @override
  String filledFrom(String from) {
    return '補充: $from';
  }

  @override
  String filledHeading(String field) {
    return '$field（補充）';
  }

  @override
  String get filledFromHeading => '補充元';

  @override
  String get flowOrderTitle => '案件の流れ（発注希望 → インボイス）';

  @override
  String get flowCaseTitle => 'この仕入先の流れ';

  @override
  String get flowNow => '今ここ';

  @override
  String get flowSkipped => 'スキップ';

  @override
  String stepDoneTitle(String step) {
    return '「$step」が終わりました';
  }

  @override
  String stepSkippedTitle(String step) {
    return '「$step」を飛ばしました';
  }

  @override
  String nextIs(String step) {
    return '次は「$step」です';
  }

  @override
  String goRecord(String step) {
    return '次へ：$stepを記録';
  }

  @override
  String get later => 'あとで';

  @override
  String get skipShort => '飛ばす';

  @override
  String get skipNoFile => 'ファイルなしで進める（飛ばす）';

  @override
  String skipTitle(String step) {
    return '「$step」を飛ばしますか？';
  }

  @override
  String get skipDo => '飛ばして次へ';

  @override
  String get skipWhen => 'いつのこととして記録するか';

  @override
  String get skipNoteDefault => 'ファイルなし（電話・口頭など）';

  @override
  String get skipAnswer =>
      '返信のファイルなしで進めます。提供可能数は、返信で数が入っている行はその数、ほかは希望数のままとして記録します。';

  @override
  String get skipReply => '数量の調整なしで進めます。最終案は返信の数量のままとして記録します。';

  @override
  String get skipConfirm => '正式発注のファイルなしで進めます。最終案の数量で正式発注したとして記録します。';

  @override
  String get skipInvoice => '請求書・振込控えなしで進めます。支払済みとして記録します（金額なし）。';

  @override
  String get skipDelivery => '納品書なしで進めます。残りの数量がすべて届いたとして記録します。';

  @override
  String get knNav => '商品ナレッジ';

  @override
  String get knNavHelp => '品番ごとに覚えたJAN・品名・重量・サイズ';

  @override
  String get knHelp =>
      '注文ファイルの品番から調べたJAN・品名・重量・サイズを覚えておき、次からはカタログやWebを探さずに使います。足りないものは「ナレッジ → カタログ → Web（信頼できるサイト）」の順に調べて追加します。';

  @override
  String get knLookup => '品番から調べる';

  @override
  String get knLookupGo => '調べて覚える';

  @override
  String get knLookupHint => '品番を1行に1つ入れてください（「メーカー<タブ>品番」「メーカー,品番」も可）。';

  @override
  String get knMakerAll => 'メーカー（全行に共通・任意）';

  @override
  String get knLooking => '品番を調べています';

  @override
  String get knLookingHint =>
      'ナレッジ → カタログ → Web の順に調べ、見つかったものを覚えます。Web は数件ずつ調べます。';

  @override
  String knLookupDone(int n, int jan, int weight) {
    return '$n件を調べました（JAN $jan件・重量 $weight件）';
  }

  @override
  String get knAdd => '手で登録';

  @override
  String get knTeach => 'カタログ・サイトを覚えさせる';

  @override
  String get knTeachHelp =>
      '電子カタログのURL（ecatalog・meclib など）はシステムが順にページを読み取ります。PDFのURLはカタログ置き場に保存して読み取ります。その他のページは、そのメーカーをWebで調べるときに優先して見るサイトとして覚えます。';

  @override
  String get knTeachGo => '覚えさせる';

  @override
  String get knTaught => '覚えさせました';

  @override
  String get knKindViewer => '電子カタログ（システムが順にページを読み取ります）';

  @override
  String get knKindPdf => 'PDFカタログ（カタログ置き場に保存して読み取ります）';

  @override
  String get knKindSite => 'サイト（Webで調べるとき優先して見ます）';

  @override
  String get knKindBad => 'https:// から始まるURLを入れてください';

  @override
  String get knPdfShelf => 'PDFカタログの置き場';

  @override
  String get knSearchHint => '品番・JAN・品名・メーカー';

  @override
  String get knNoJan => 'JANなし';

  @override
  String get knNoWeight => '重量なし';

  @override
  String get knNoSize => 'サイズなし';

  @override
  String get knWeight => '重量';

  @override
  String get knSize => 'サイズ';

  @override
  String get knWeightG => '重量(g)';

  @override
  String get knSizeMm => 'サイズ(mm)';

  @override
  String get knWidth => '幅(mm)';

  @override
  String get knDepth => '奥行(mm)';

  @override
  String get knHeight => '高さ(mm)';

  @override
  String get knSource => '出典';

  @override
  String get knSourceUrl => '出典URL';

  @override
  String get knUpdated => '更新';

  @override
  String get knVerified => '確認済み（手入力）';

  @override
  String get knEmpty => 'まだ覚えた商品はありません。注文ファイルを読み込むか「品番から調べる」で増えます。';

  @override
  String get knSources => '覚えさせたカタログ・サイト';

  @override
  String get knSourcesEmpty => 'まだありません';

  @override
  String get knArchive => 'このナレッジを使わない';

  @override
  String get knCodeRequired => '品番を入れてください';

  @override
  String get knYear => '年度';

  @override
  String get knSrcKnowledge => 'ナレッジ';

  @override
  String get knSrcManual => '手入力（確認済み）';

  @override
  String get knSrcOrder => '注文ファイル';

  @override
  String get knRetry => 'もう一度';

  @override
  String get pkGoodsKg => '商品重量 合計';

  @override
  String get pkPalletsKg => 'パレット重量 合計';

  @override
  String get pkUnweighed => '重量不明の行';

  @override
  String pkUnweighedN(int n) {
    return '重量不明 $n行';
  }

  @override
  String get pkUnitG => '単位重量(g)';

  @override
  String get pkLineKg => '重量(kg)';

  @override
  String get pkGoods => '商品';

  @override
  String pkGoodsCalc(String kg) {
    return '商品 $kg kg（計算）';
  }

  @override
  String get pkNoWeight => '重量不明';

  @override
  String get pkFindWeights => '重量を調べる';

  @override
  String pkWeightsFound(int found, int asked) {
    return '重量が分かりました: $found / $asked行';
  }

  @override
  String get pkNetKg => '正味重量(kg)';

  @override
  String get pkGrossKg => '総重量(kg)';

  @override
  String get pkaNav => 'パッキングAI';

  @override
  String get pkaHelp =>
      '発注や出庫の商品をパレットに分ける「パッキング担当（AI）」です。過去の事例、当社の決まり、人が直した所から覚えたことを見て提案します。採用するかは人が決めます。';

  @override
  String get pkaTabProposals => '提案';

  @override
  String get pkaTabExamples => '事例（発注＋パッキング）';

  @override
  String get pkaTabRules => '覚えたこと・決まり';

  @override
  String get pkaSheet => 'AI提案パッキングリスト';

  @override
  String get pkaProposalNo => '提案番号';

  @override
  String get pkaTitle => '件名';

  @override
  String get pkaRulesUsed => '使ったルール';

  @override
  String get pkaConstraints => '今回の条件';

  @override
  String get pkaConstraintsHint => '例: パレットは1100×1100、高さ1.5mまで、1パレット500kgまで';

  @override
  String get pkaRationale => 'AIの考え方';

  @override
  String get pkaWarning => '確認してほしいこと';

  @override
  String get pkaEditHint => '直す場合はこのファイルを直して、画面の「直したファイルで採用」からアップロードしてください。';

  @override
  String get pkaReason => '理由';

  @override
  String pkaEstKg(String kg) {
    return '約${kg}kg';
  }

  @override
  String get pkaProposed => '提案中';

  @override
  String get pkaAdopted => '採用';

  @override
  String get pkaAdoptedChanged => '採用（修正あり）';

  @override
  String get pkaRejected => '不採用';

  @override
  String get pkaNew => '新しい提案';

  @override
  String get pkaNoProposals => 'まだ提案はありません。';

  @override
  String pkaCounts(int pallets, int lines) {
    return '$palletsパレット・$lines行';
  }

  @override
  String pkaRulesUpdated(int n) {
    return 'ルールを v$n に更新しました';
  }

  @override
  String get pkaProposing => 'AIが過去の事例とルールを見て提案を作っています…';

  @override
  String get pkaFromOrder => '注文から';

  @override
  String get pkaFromFile => '発注ファイルから';

  @override
  String get pkaPickOrderFile => '発注ファイルを選ぶ';

  @override
  String get pkaPickPackingFile => 'パッキングリストを選ぶ（必須）';

  @override
  String pkaLinesRead(int n, String qty) {
    return '$n行・合計$qty個を読み取りました';
  }

  @override
  String get pkaPropose => 'AIに提案させる';

  @override
  String get pkaReadingFile => 'ファイルを読み取っています…';

  @override
  String get pkaNothingRead => 'パッキングリストの行を読み取れませんでした。';

  @override
  String get pkaAdoptAsk => 'この提案をそのまま採用しますか？事例として次の提案に使われます。';

  @override
  String get pkaRejectAsk => 'この提案を不採用にしますか？';

  @override
  String get pkaYes => 'はい';

  @override
  String get pkaReviewing => '直したところをAIが吟味し、学べることを取り出しています…';

  @override
  String get pkaSaving => '保存しています…';

  @override
  String get pkaDecided => '決定を記録しました';

  @override
  String pkaExamplesUsed(int n) {
    return '参考にした事例 $n件';
  }

  @override
  String get pkaSaveXlsx => '提案ファイル（Excel）を保存';

  @override
  String get pkaAdopt => 'そのまま採用';

  @override
  String get pkaAdoptChanged => '直したファイルで採用';

  @override
  String get pkaReject => '不採用';

  @override
  String get pkaDecideHint =>
      'Excelを保存して確認し、直した場合は「直したファイルで採用」からアップロードしてください。違いをAIが吟味して「覚えたこと」に加え、次の提案に生かします。';

  @override
  String get pkaDiffTitle => '提案と採用したものの違い';

  @override
  String pkaDiffSummary(int p, int t, int same, int n) {
    return 'パレット数 提案$p→採用$t・同じ$same品・違い$n品';
  }

  @override
  String get pkaKind => '違い';

  @override
  String get pkaKindMoved => '別のパレットへ';

  @override
  String get pkaKindQty => '数量が違う';

  @override
  String get pkaKindAdded => '追加';

  @override
  String get pkaKindRemoved => '外した';

  @override
  String get pkaProposedCol => '提案';

  @override
  String get pkaTakenCol => '採用';

  @override
  String get pkaAiReview => 'AIの見直し';

  @override
  String get pkaLessons => '学んだこと';

  @override
  String get pkaExamplesHelp =>
      '過去の発注ファイルとそのパッキングリストをセットで登録すると、AIが似た発注の提案で参考にします。採用された提案も自動で事例になります。';

  @override
  String get pkaAddExample => '事例を追加';

  @override
  String get pkaAddExampleHelp =>
      '発注ファイル（任意）とパッキングリスト（必須）を選んでください。AIが読み取って事例として覚えます。';

  @override
  String get pkaReadAndKeep => '読み取って登録';

  @override
  String pkaExampleSaved(int o, int p, int n) {
    return '事例を登録しました（発注$o行・パッキング$p行・$nパレット）';
  }

  @override
  String get pkaNoExamples => 'まだ事例はありません。';

  @override
  String get pkaFromProposal => '採用した提案から';

  @override
  String get pkaUploaded => '登録した事例';

  @override
  String pkaExampleCounts(int o, int p, int n) {
    return '発注$o行・パッキング$p行・$nパレット';
  }

  @override
  String get pkaArchiveExample => '事例から外す';

  @override
  String get pkaRulesHelp =>
      'いつも守る決まりです。新しい版になるのは、人が書き直したときと、AIが考えた直しで作った案を人が採用したときだけです。人が直した所から学んだことは、上の「覚えたこと」に1つずつ入ります。';

  @override
  String get pkaEditRules => '編集';

  @override
  String get pkaSaveMd => 'MDファイルを保存';

  @override
  String get pkaRulesHistory => 'これまでの版';

  @override
  String get pkaRulesNote => '変更のメモ';

  @override
  String get pkaEditedByHand => '手で編集';

  @override
  String get pkaNavLink => 'パッキングAI（発注からパッキングリストを提案）';

  @override
  String get pkaNavHelp => '発注からパッキングリストをAIが提案。人が直した結果から学びます';

  @override
  String get ivaNav => 'インボイスAI';

  @override
  String get ivaNavHelp => '出庫からインボイスをAIが提案。人が直した結果から学びます';

  @override
  String get ivaHelp =>
      '過去のパッキングリストとインボイスの事例、同じ品番で過去に書いた英語品名・HSコード・原産国・単価、人が直した結果から育つルール（MD）を見て、AIが出庫からインボイスを提案します。採用するかは人がファイルを見て決めます。';

  @override
  String get ivaTabExamples => '事例（パッキング＋インボイス）';

  @override
  String get ivaSheet => 'AI提案インボイス';

  @override
  String get ivaProposing => 'AIが過去のインボイスとルールを見て提案を作っています…';

  @override
  String get ivaReviewing => '直したところをAIが吟味し、ルールを更新しています…';

  @override
  String get ivaFromShipment => '出庫から';

  @override
  String get ivaFromPacking => 'パッキングリストのファイルから';

  @override
  String get ivaShipment => '出庫';

  @override
  String get ivaPickPackingFile => 'パッキングリストを選ぶ';

  @override
  String get ivaPickPackingOptional => 'パッキングリストを選ぶ（任意）';

  @override
  String get ivaPickInvoiceFile => 'インボイスを選ぶ（必須）';

  @override
  String ivaLinesRead(int n, String qty) {
    return '$n行・合計$qty個';
  }

  @override
  String get ivaConstraintsHint => '例: USD建て、FOB、仕向け先はテスト商事';

  @override
  String get ivaEditHint => '直す場合はこのファイルを直して、画面の「直したファイルで採用」からアップロードしてください。';

  @override
  String get ivaDecideHint =>
      'Excelを保存して確認し、直した場合は「直したファイルで採用」からアップロードしてください。違いをAIが吟味してルール（MD）に反映し、品番ごとの英語品名・HSコードも次から使います。';

  @override
  String get ivaNothingRead => 'インボイスの行を読み取れませんでした。';

  @override
  String get ivaExamplesHelp =>
      '過去のパッキングリストとそのインボイスをセットで登録すると、AIが似た出庫の提案や、同じ品番の英語品名・HSコード・原産国・単価の参考にします。採用された提案も自動で事例になります。';

  @override
  String get ivaAddExampleHelp =>
      'パッキングリスト（任意）とインボイス（必須）を選んでください。AIが読み取って事例として覚えます。';

  @override
  String ivaExampleSaved(int p, int i) {
    return '事例を登録しました（パッキング$p行・インボイス$i行）';
  }

  @override
  String ivaExampleCounts(int p, int i) {
    return 'パッキング$p行・インボイス$i行';
  }

  @override
  String get ivaRulesHelp =>
      'AIがインボイスを提案するときに従うルールです。人が直した結果をAIが吟味するたびに新しい版が作られます。手で直すこともできます。';

  @override
  String ivaLineCount(int n) {
    return '$n行';
  }

  @override
  String ivaTotal(String amount, String currency) {
    return '合計 $amount $currency';
  }

  @override
  String ivaDiffSummary(int p, int t, int same, int n) {
    return '行数 提案$p→採用$t・同じ$same品・違い$n件';
  }

  @override
  String get ivaKindField => '項目を変更';

  @override
  String get ivaKindHeader => '条件を変更';

  @override
  String get ivaField => '項目';

  @override
  String get ivaHeader => 'インボイスの条件';

  @override
  String get ivaHs => 'HSコード';

  @override
  String get ivaOrigin => '原産国';

  @override
  String get ivaUnit => '単位';

  @override
  String get ivaHInvoiceNo => 'インボイス番号';

  @override
  String get ivaHDate => '日付';

  @override
  String get ivaHCurrency => '通貨';

  @override
  String get ivaHIncoterms => '貿易条件';

  @override
  String get ivaHPayment => '支払条件';

  @override
  String get ivaHShipper => '荷送人';

  @override
  String get ivaHConsignee => '荷受人';

  @override
  String get ivaHMarks => '荷印';

  @override
  String get ivaHRemarks => '備考';

  @override
  String get ivaAiButton => 'AIでインボイス案';

  @override
  String get knSrcInvoice => 'インボイス（採用）';

  @override
  String ivaKnowledgeSaved(int n) {
    return '商品ナレッジに$n品の英語品名・HSコード・原産国を反映しました';
  }

  @override
  String get tlJustNow => 'たった今';

  @override
  String tlMinutesAgo(int n) {
    return '$n分前';
  }

  @override
  String tlHoursAgo(int n) {
    return '$n時間前';
  }

  @override
  String tlDaysAgo(int n) {
    return '$n日前';
  }

  @override
  String tlMonthsAgo(int n) {
    return '$nか月前';
  }

  @override
  String tlYearsAgo(int n) {
    return '$n年前';
  }

  @override
  String tlShowAll(int n) {
    return 'すべて表示（$n件） →';
  }

  @override
  String get tlShowLess => '新しい5件だけ表示';

  @override
  String get ofcPanelTitle => '書類の編集（ONLYOFFICE）';

  @override
  String get ofcPanelBody =>
      'このシステムで作った書類（発注希望・比較表・パッキングリスト・インボイスなど）は、各書類の「ONLYOFFICEで編集」からブラウザでそのまま編集できます。保存すると、このシステムに新しい版として戻ります。編集サーバーのアドレスを直接開く必要はありません。';

  @override
  String get ofcStep1 => '書類を作る（注文・出庫の画面）';

  @override
  String get ofcStep2 => 'ONLYOFFICEで編集';

  @override
  String get ofcStep3 => 'タブを閉じると新しい版が戻る';

  @override
  String ofcConnected(String server) {
    return 'つながっています（$server）';
  }

  @override
  String ofcUnreachable(String server) {
    return '編集サーバー（$server）につながりません';
  }

  @override
  String get ofcNotConfigured => '編集サーバーがまだ設定されていません';

  @override
  String get ofcChecking => '確認しています…';

  @override
  String get ofcUnknown => 'つながりを確認できません';

  @override
  String get ofcEdit => 'ONLYOFFICEで編集';

  @override
  String get ofcView => 'ONLYOFFICEで見る';

  @override
  String ofcKeptEdit(String kind, int n) {
    return '$kind v$n を書類に保存しました。このまま編集できます';
  }

  @override
  String get ofcHint =>
      'Excel・Word の書類は「ONLYOFFICEで編集」でこのまま編集できます（保存すると新しい版になります）';

  @override
  String get ofcBarNote => '編集は自動で保存されます。このタブを閉じると、Chongko の書類に新しい版として戻ります。';

  @override
  String get ofcBarView => '見るだけで開いています（編集はできません）。';

  @override
  String get ofcBarBack => 'Chongko に戻る（タブを閉じる）';

  @override
  String get docsNoneHelp =>
      '注文の画面（発注希望・比較表）や出庫の画面（パッキングリスト・インボイス）で作った書類がここに並び、ONLYOFFICEで編集できます。';

  @override
  String get flowGuideTitle => '発注からインボイスまでの流れ';

  @override
  String get flowGuideSub => 'どの作業をどの画面でするか（押すとその画面へ）';

  @override
  String get flowG1 =>
      '発注ファイルを読み込む（AIが品番・数量・JAN・仕入先・発注日を読み取ります）か、品番で探して発注ファイルを作ります。保存すると仕入先ごとの案件ができます。';

  @override
  String get flowG2 => '注文の画面の「次にやること」から仕入先に送る発注書を作って送り、届いた返信のファイルを読み込みます。';

  @override
  String get flowG3 => '返信の数量を確かめ（足りない分は他の仕入先へ）、正式発注を記録します。';

  @override
  String get flowG4 => '仕入先の請求書を読み込み、支払（振込）を記録します。';

  @override
  String get flowG5 => '届いた数を記録します（検品）。';

  @override
  String get flowG6 => '届いた商品をパレットにまとめます。パッキングAIが過去のやり方からパッキングリストを提案します。';

  @override
  String get flowG7 => '出庫を作り、パッキングリスト（Excel・PDF）を出し、出荷を記録します。';

  @override
  String get flowG8 => 'インボイスAIが出庫からインボイスを提案します。書類はONLYOFFICEでそのまま編集できます。';

  @override
  String get onStartTitle => '発注の始め方';

  @override
  String get onStartFileTitle => '発注ファイルがある';

  @override
  String get onStartFileBody =>
      'Excel・CSV・PDF を読み込むと、AIが品番・数量・JAN・発注日を読み取り、ファイル名やファイルの中の名前から仕入先も選びます。';

  @override
  String get onStartFileBtn => 'ファイルを選んで読み込む';

  @override
  String get onStartMakeTitle => 'ファイルがない・これから作る';

  @override
  String get onStartMakeBody =>
      '品番で探して商品を追加し、足りない項目（JAN・メーカー・品名）を補充して、仕入先に送る発注ファイルを作ります。';

  @override
  String get onStartMakeBtn => '品番で探す';

  @override
  String get onStartRowBtn => '行を手で追加';

  @override
  String get onNextRows => '次は：商品を追加してください（ファイルを読み込むか、品番で探す）';

  @override
  String onNextUnknown(String name) {
    return '次は：仕入先「$name」を登録するか、登録済みの仕入先に結びつけてください';
  }

  @override
  String get onNextSupplier => '次は：仕入先を選んでください（「仕入先を追加」）';

  @override
  String get onNextWarehouse => '次は：納品先の倉庫を選んでください';

  @override
  String onNextMissing(int n) {
    return '次は：JANが空の行が$n行あります。「足りない項目を補充」で探せます（空のままでも保存できます）';
  }

  @override
  String get onNextReady =>
      '準備ができました。「発注を保存」すると仕入先ごとの案件ができ、次は注文の画面で仕入先に送る発注書を作って送ります。';

  @override
  String get supHelp => 'ファイル名やファイルの中の仕入先名からAIが選びます。違うときはタップで変更、×で外せます。';

  @override
  String supFromFileName(String name) {
    return 'ファイル名の「$name」から選びました';
  }

  @override
  String supFromContent(String name) {
    return 'ファイルの中の「$name」から選びました';
  }

  @override
  String get supManual => '手で選びました';

  @override
  String get supNewOne => 'ここで登録しました';

  @override
  String get supChange => '仕入先を変える';

  @override
  String get supNew => '新しい仕入先を登録…';

  @override
  String supUnknownName(String name) {
    return 'ファイル名に「$name」とありますが、仕入先にまだ登録されていません。';
  }

  @override
  String supUnknownContent(String name) {
    return 'ファイルの中に仕入先「$name」とありますが、まだ登録されていません。';
  }

  @override
  String supRegister(String name) {
    return '「$name」を登録して使う';
  }

  @override
  String get supLink => '登録済みの仕入先に結びつける';

  @override
  String supLinked(String found, String supplier) {
    return '「$found」を $supplier の呼び方として覚えました';
  }

  @override
  String supRegistered(String name) {
    return '仕入先「$name」を登録しました';
  }

  @override
  String get supRegisterTitle => '仕入先を登録';

  @override
  String get supRegisterName => '仕入先名（正式名）';

  @override
  String get supRegisterNameHelp => '例: 新東光通商株式会社';

  @override
  String get supRegisterAlias => 'ファイルでの呼び方（略称）';

  @override
  String get supRegisterAliasHelp => '例: 新東光（次からこの名前のファイルで自動で選ばれます）';

  @override
  String get hxNav => 'AIの改善（harness²）';

  @override
  String get hxHelp =>
      'AIが仕事をするときに守る「決まり」（改善ハーネス）と、その改善の記録です。AIの結果を機械でチェックし、問題があれば「手順（INV）」と「実務の知識（DOM）」の2つの方向で決まりの直しを考え、同じ仕事で試して問題の少ない方を使います。人がその結果を採用すると、直した決まりが次の版になります（google-research/harness2 の方法）。';

  @override
  String get hxTabRead => '発注ファイルの読み取り';

  @override
  String get hxTabPacking => 'パッキング';

  @override
  String get hxTabRuns => '改善の記録';

  @override
  String get hxReadRulesHelp =>
      '発注ファイル（希望リスト・回答・注文書など）を読むときにAIが守る決まりです。読み取りのチェック（明細が読めたか・数量の空き・JANのチェック桁・重なり・表にあるJANの読み漏れ）で問題が出たとき、AIが決まりの直しを考えて読み直します。その発注を保存すると直しが次の版になります。手で書き直すこともできます。';

  @override
  String get hxPackingRulesHelp =>
      'パッキング提案でAIが守る決まり（パッキングAIの決まりと同じものです）。提案のチェック（発注の数とパレットの数・条件の重さ）で問題が出たとき、AIが決まりの直しを考えて提案し直します。その提案を採用すると直しが次の版になります。';

  @override
  String hxClean(String v) {
    return 'AIのチェック: 問題なし（決まり v$v）';
  }

  @override
  String hxProblems(int n, String v) {
    return 'AIのチェック: 確かめてほしい点 $n 件（決まり v$v）';
  }

  @override
  String hxImproved(String dim, int base, int score) {
    return 'harness²: チェックで問題が見つかったので、決まりを直してやり直しました（$dimを採用・問題点 $base → $score）。この結果を保存・採用すると、直した決まりが次の版になります。';
  }

  @override
  String hxKept(int n) {
    return 'harness²: 決まりの直しを $n 案試しましたが、今の決まりのままが一番でした。下の点を確かめてください。';
  }

  @override
  String get hxNoEdit =>
      'harness²: 問題がありましたが、決まりを直す案は出ませんでした（直す必要なしと判断）。下の点を確かめてください。';

  @override
  String get hxDimInv => '手順（INV）';

  @override
  String get hxDimDom => '実務の知識（DOM）';

  @override
  String get hxDimBase => '今の決まり';

  @override
  String hxAdopted(int v) {
    return 'AIの決まりを v$v に更新しました（harness²）';
  }

  @override
  String get hxRunsEmpty =>
      'まだ記録はありません。AIの結果がチェックを通らなかったときに、試した直しと選んだものがここに残ります。';

  @override
  String hxRunAdopted(int v) {
    return '採用 → 決まり v$v';
  }

  @override
  String get hxRunAdoptedSame => '採用（決まりは変わらず）';

  @override
  String get hxRunPending => 'まだ採用されていません';

  @override
  String hxRunScore(int base, int best) {
    return '問題点 $base → $best';
  }

  @override
  String get hxKindRead => '読み取り';

  @override
  String get hxKindPacking => 'パッキング';

  @override
  String hxCorrections(int n) {
    return '人が直した行 $n';
  }

  @override
  String get hxNotTried => '試せず';

  @override
  String get hxKeepBase => '直す必要なし';

  @override
  String get hxAll => 'すべて';

  @override
  String get hxNavHelp => 'AIが守る決まり（読み取り・パッキング）と、チェックで問題が出たときに試した直しの記録';

  @override
  String get stNav => '在庫と納品の差';

  @override
  String get stNavHelp => '全案件（または1つの注文）の在庫数と、発注と納品の差（未納・一部・過剰・発注外）';

  @override
  String get stHelp =>
      '届いた数から出庫した数を引いたものが在庫です。同じ商品は案件をまたいで合計し、行を開くと案件ごとの内訳が見られます。「発注と納品の差」では、届いていない・一部だけ・多く届いた・発注していない商品を一目で確かめられます。';

  @override
  String get stTabStock => '在庫（商品ごと）';

  @override
  String get stTabDiff => '発注と納品の差';

  @override
  String get stAllOrders => '全案件';

  @override
  String stForOrder(String no) {
    return '注文 $no';
  }

  @override
  String get stSearch => '品番・JAN・品名で絞り込み';

  @override
  String get stOnlyInStock => '在庫があるものだけ';

  @override
  String get stColProduct => '商品';

  @override
  String get stColOrdered => '発注';

  @override
  String get stColDelivered => '納品';

  @override
  String get stColAwaiting => '未納';

  @override
  String get stColShipped => '出庫';

  @override
  String get stColStock => '在庫';

  @override
  String get stColPlanned => '出庫予定';

  @override
  String get stColFree => '引当前';

  @override
  String stTotals(int stock, int awaiting, int n) {
    return '合計: 在庫 $stock・未納 $awaiting・商品 $n 種';
  }

  @override
  String get stEmpty => '該当する商品はありません';

  @override
  String stDiffSummary(
      int waiting, int partial, int over, int extra, int complete) {
    return '未納 $waiting・一部 $partial・過剰 $over・発注外 $extra・完納 $complete';
  }

  @override
  String get stDiffAllDone => '発注した商品はすべて届いています';

  @override
  String get stShowComplete => '完納も表示';

  @override
  String get dsWaiting => '未納';

  @override
  String get dsPartial => '一部納品';

  @override
  String get dsComplete => '完納';

  @override
  String get dsOver => '過剰';

  @override
  String get dsExtra => '発注外';

  @override
  String stDiffDetail(int ordered, int delivered, int rest) {
    return '発注 $ordered / 納品 $delivered（残 $rest）';
  }

  @override
  String get stDiffSection => '発注と納品の差';

  @override
  String get stOpenStock => '在庫と納品の差を見る';

  @override
  String stDays(int n) {
    return '発注から $n 日';
  }

  @override
  String get alKindNotDelivered => '未納';

  @override
  String get alKindShort => '一部だけ納品';

  @override
  String get alKindUnshipped => '未出庫';

  @override
  String get alGuideNotDelivered =>
      '発注から35日を過ぎても1つも届いていません。まず仕入先に納期を確認（催促）してください。入らないと分かったら「残を取り消す」か、別の仕入先へ「再発注」してください。';

  @override
  String get alGuideShort =>
      '一部しか届いていません。仕入先の入れ忘れ・分納の可能性があります。残りが後から来るか仕入先に確認し、来ない場合は「残を取り消す」か「再発注」してください。';

  @override
  String get alGuideUnshipped =>
      '届いているのに、発注から35日を過ぎても出庫されていません。パッキングリストに入れて出庫するか、出さない理由をメモに残してください。';

  @override
  String alRemaining(int n) {
    return '残 $n';
  }

  @override
  String alOwner(String name) {
    return '担当 $name';
  }

  @override
  String alLast(String action, String by, String at) {
    return '$action（$by・$at）';
  }

  @override
  String alUntil(String day) {
    return '$day まで';
  }

  @override
  String get alWhat => '対応する';

  @override
  String get alActRemind => '仕入先に催促した（1週間後にもう一度知らせる）';

  @override
  String get alActWait => '日付まで待つ';

  @override
  String get alActCancelRest => '残を取り消す（もう来ない）';

  @override
  String get alActReorder => '再発注する';

  @override
  String get alActAccept => 'このままでよい（対応済み）';

  @override
  String get alActNote => 'メモを残す';

  @override
  String get alActNoteHint => '仕入先の回答・理由など';

  @override
  String get alActDone => '対応を記録しました';

  @override
  String get alActOk => '記録する';

  @override
  String get alActName_remind => '催促';

  @override
  String get alActName_wait => '待機';

  @override
  String get alActName_cancel_rest => '残取消';

  @override
  String get alActName_reorder => '再発注';

  @override
  String get alActName_accept => '対応済み';

  @override
  String get alActName_note => 'メモ';

  @override
  String get alHistory => '対応の記録';

  @override
  String ntOverdue(int n, int cases, int days) {
    return '【責任者へ】発注から35日を過ぎて終わっていない商品が $n 件あります（$cases 案件・最も古いもので $days 日）。ダッシュボードで対応を決めてください。';
  }

  @override
  String get ntSeen => '確認しました';

  @override
  String get prepTitle => '商品の下調べ（ナレッジ）';

  @override
  String prepStatus(int jan, int weight, int n) {
    return 'JAN $jan/$n・重さ $weight/$n';
  }

  @override
  String get prepHelp =>
      '発注した商品のJAN・品名・重さ・サイズを、ナレッジ→カタログ→Webの順に裏で調べて覚えておきます。納品書を読むときはこの案件の商品から照合するので、速く正確になります。';

  @override
  String get prepRun => '残りを調べる';

  @override
  String prepRunning(int done, int n) {
    return '裏で調べています… $done/$n';
  }

  @override
  String get prepStarted => '発注を保存しました。商品の下調べを裏で始めました';

  @override
  String pcReadMatchedAi(int n) {
    return '発注した商品と照合: $n 行';
  }

  @override
  String rdSent(String name, int kb) {
    return '$name（$kb KB）を送りました';
  }

  @override
  String rdExpect(int n) {
    return '照合の候補として、この案件の商品 $n 件を一緒に送りました';
  }

  @override
  String get rdWaiting => 'サーバーの応答を待っています';

  @override
  String get rdLogTitle => 'AIの作業ログ';

  @override
  String get pcColCodeFound => '品番（JANから）';

  @override
  String pcExcelRow(int n) {
    return 'Excel $n 行目';
  }

  @override
  String pcLineNoShort(int n) {
    return '$n 行目';
  }

  @override
  String pcUnconfirmedTitle(int n) {
    return '確認が必要な行：計 $n 行';
  }

  @override
  String get pcUnconfirmedHelp =>
      'ファイルの品番からJANを調べ（ナレッジ → カタログ → Web）、ファイルのJANと見比べました。品番から見つからない行は、ファイルのJANから品番を調べ、ファイルの品番と見比べました。食い違う行・どちらからも見つからない行です（表では赤）。押すとその行へ移ります。';

  @override
  String pcUnreadTitle(int n) {
    return '読み取れなかった Excel の行：計 $n 行';
  }

  @override
  String pcUnreadRows(String rows) {
    return '$rows 行目（品番かJANがあるのに明細になっていません）';
  }

  @override
  String get pcVerifyByJan => 'JANから品番を確認中';

  @override
  String get pcVerifyHint =>
      'まず品番からJANを調べてファイルのJANと照らし合わせます（ナレッジ・カタログ・ショップ（Yahoo!ショッピング）を見たあと、残りをAIがネットで）。合わなかった行だけ、JANから品番を調べます。それでも見つからない行は、より強いAIで1行につき最大2回（品番・JAN）、全体で3分まで調べ、見つからなければ諦めます。';

  @override
  String get pcReadByTable => '見出しから表を直接読み取りました（AIを使わず）';

  @override
  String pcVerifyStrong(int n) {
    return '見つからなかった $n 行を、より強いAIで調べ直しています';
  }

  @override
  String get pcReadFromDocs => '書類（ONLYOFFICE）から読み込む';

  @override
  String get pcFromDocsTitle => '書類から読み込む';

  @override
  String get pcFromDocsHint =>
      '書類（ONLYOFFICE で作った・直したもの、最新の版）から読み込みます。新しく作るときは「新しい発注表をONLYOFFICEで作る」→ ONLYOFFICE で入力して保存（Ctrl+S）→ ここに戻って一覧から選んでください（出てこないときは再読み込み）。';

  @override
  String get pcFromDocsSearch => 'ファイル名・注文番号・仕入先で探す';

  @override
  String get pcFromDocsNone =>
      'まだ読み込める書類（Excel・CSV・PDF・画像）がありません。上の「新しい発注表をONLYOFFICEで作る」か「PCのファイルを書類に入れる」から始めてください。';

  @override
  String get pcJanSrcShop => 'Yahoo!ショッピング（Webサービス by Yahoo! JAPAN）';

  @override
  String get pcJanMissGaveUp => '強いAIでも見つかりませんでした';

  @override
  String catLinksGone(int n) {
    return 'アクセスできないカタログ・サイトが $n 件あります（ページが見つかりません：404）';
  }

  @override
  String get catLinksGoneHint =>
      'メーカー側でページが消えたか移動しました。新しいURLに直すか、しまうか、削除してください。';

  @override
  String get catCheckLinks => 'リンクを確認';

  @override
  String get catCheckingLinks => '確認しています…';

  @override
  String get catCheckLinksHint =>
      '登録したWebカタログとメーカーのサイトに実際にアクセスし、ページがなくなったもの（404）を上に表示します。';

  @override
  String catLinksChecked(int n, int gone) {
    return '$n 件を確認しました（ページがないもの $gone 件）';
  }

  @override
  String get catGone => 'ページがありません（404）';

  @override
  String get catNoAnswer => '応答なし（確認できず）';

  @override
  String catSitesTitle(int n) {
    return 'メーカーの公式サイト・製品一覧（$n件）';
  }

  @override
  String get catSitesHint => 'AIがJANを調べるとき、そのメーカーのこのサイトを先に見ます';

  @override
  String get catAddUrl => 'URLで追加';

  @override
  String get catAddUrlTitle => 'URLでカタログを追加';

  @override
  String get catUrl => 'URL';

  @override
  String get catUrlKindViewer => 'Webカタログ（閲覧ページ）として登録し、JANを読み取ります（毎月読み直し）';

  @override
  String get catUrlKindPdf => 'PDFカタログとして取り込み、JANを読み取ります';

  @override
  String get catUrlKindSite => 'メーカーの公式サイト・製品一覧として登録します（AIの検索で優先）';

  @override
  String get catUrlBad => 'https:// で始まるURLを入れてください';

  @override
  String get catSeries => '主なシリーズ・メモ';

  @override
  String get catAddSite => 'サイトを追加';

  @override
  String get catEditSite => 'サイトを編集';

  @override
  String get catEditWeb => 'Webカタログを編集';

  @override
  String get catRemove => '削除';

  @override
  String catRemoveConfirm(String name) {
    return '「$name」と、そこから読み取ったJANを削除しますか？元に戻せません。';
  }

  @override
  String get catAdded => '追加しました';

  @override
  String get catFieldAll => 'すべて';

  @override
  String get catFieldName => '品名';

  @override
  String get catFieldCode => '品番';

  @override
  String get catFieldJan => 'JAN';

  @override
  String get catAllCatalogs => 'すべてのカタログ';

  @override
  String get pcWorkSheetFile => '発注表';

  @override
  String get pcWorkSheetNew => '新しい発注表をONLYOFFICEで作る';

  @override
  String get pcWorkDocUpload => 'PCのファイルを書類に入れる';

  @override
  String get pcReload => '再読み込み';

  @override
  String pcWorkDocKept(String name) {
    return '「$name」を書類に入れました';
  }

  @override
  String get shColClass => '注番';

  @override
  String get shColMaker => 'メーカー';

  @override
  String get shColCode => '品番';

  @override
  String get shColJan => 'ジャパンコード';

  @override
  String get shColOrderQty => '発注数量';

  @override
  String get shColStock => '在庫';

  @override
  String get shColAvailableQty => '提供可能数';

  @override
  String get shColReplyQty => '返答数';

  @override
  String get shColConfirmedQty => '確定数';

  @override
  String get shColNote => '備考';

  @override
  String get ivInternalSheet => '明細（社内用）';

  @override
  String get ivColExtra => 'その他の項目（裏に保存）';

  @override
  String get ivTermsTitle => 'インボイスの項目';

  @override
  String get ivInvoiceNo => 'インボイス番号（空欄は出庫番号）';

  @override
  String get ivInvoiceDate => '日付 YYYY-MM-DD（空欄は出庫日）';

  @override
  String get ivShipper => '荷送人（Shipper）';

  @override
  String get ivConsignee => '荷受人（Consignee）';

  @override
  String get ivName => '名前';

  @override
  String get ivAddress => '住所';

  @override
  String get ivTel => '電話';

  @override
  String get ivTransport => '輸送と条件';

  @override
  String get ivPortLoading => '積出港';

  @override
  String get ivPortDischarge => '仕向港';

  @override
  String get ivVessel => '便名・船名';

  @override
  String get ivMode => '輸送手段（BY AIR / BY SEA / COURIER）';

  @override
  String get ivTerms => '貿易条件（FOB・CIF・EXW など）';

  @override
  String get ivPayment => '支払条件（T/T など）';

  @override
  String get ivCurrency => '通貨（JPY など）';

  @override
  String get ivOrigin => '原産国（行に無いとき）';

  @override
  String get ivUnit => '単位（行に無いとき）';

  @override
  String get ivRemarks => '備考';

  @override
  String get ivSaveDefaults => '次回からの既定にする（番号・日付以外）';

  @override
  String get ivMake => '作成';

  @override
  String get ivEditTerms => 'インボイスの項目';

  @override
  String get ordSheetTitle => 'この注文の発注表（ONLYOFFICE）';

  @override
  String get ordSheetIntro =>
      'ONLYOFFICE で発注表を作るときは、先に注文を作ります。番号が付き、発注表・問い合わせ・インボイスなどの書類はすべてこの注文のものとして保存されます（段階ごとに1つ・版 v1, v2 … はすべて残ります）。';

  @override
  String get ordStartSheet => '注文を始めて発注表を作る（ONLYOFFICE）';

  @override
  String ordStarted(String no) {
    return '注文 $no を作りました（作成中）。発注表を ONLYOFFICE で開きます。';
  }

  @override
  String get ordDraft => '作成中';

  @override
  String get ordSheetNone => '発注表はまだありません。';

  @override
  String ordSheetLatest(int v, String at) {
    return '発注表 v$v（$at）';
  }

  @override
  String get ordSheetHelp =>
      'ONLYOFFICE で入力してタブを閉じると、数秒後にこの注文の発注表の次の版になります。それから「この発注表を読み込む」を押してください。';

  @override
  String get ordMakeSheet => '発注表を作る（ONLYOFFICE）';

  @override
  String get ordOpenSheet => 'ONLYOFFICEで開く（最新版）';

  @override
  String get ordReadSheet => 'この発注表を読み込む';

  @override
  String ordReadVersion(int v) {
    return '発注表 v$v を読み込みました';
  }

  @override
  String get ordDraftClose => '作成中の注文を取り消す';

  @override
  String ordDraftClosed(String no) {
    return '注文 $no を取り消しました（書類は残ります）';
  }

  @override
  String ordDraftBanner(String no) {
    return '注文 $no は作成中です（中身がまだありません）。続きは「新しい注文」の画面で作ります。';
  }

  @override
  String get ordContinue => '続きを作る';

  @override
  String crTitle(int n) {
    return '未納品（$n 行）';
  }

  @override
  String crLine(int c, int d, int r) {
    return '確定 $c・納品 $d・残り $r';
  }

  @override
  String get crCancelBtn => '未納品をキャンセル';

  @override
  String crDialogTitle(String supplier) {
    return '$supplier の未納品をキャンセル';
  }

  @override
  String get crDialogHelp =>
      '届かなかった数をキャンセルします。確定数から引かれ、納品待ちやアラートの対象から外れます。修正履歴に「誰が・いつ・前→後・理由」が残ります。';

  @override
  String get crQty => 'キャンセル数';

  @override
  String get crNote => '理由（例: 期限内に納品できず）';

  @override
  String crDone(int n) {
    return '$n 行をキャンセルしました';
  }

  @override
  String crCancelled(int n) {
    return 'キャンセル $n';
  }

  @override
  String get crCompleteBanner =>
      '出荷済みとキャンセルで全数がそろいました。この取引を完了にできます（書類と記録はそのまま残ります）。';

  @override
  String get crComplete => '完了にする';

  @override
  String get crCompleted => 'この取引を完了にしました';

  @override
  String get crErrTooMany => 'キャンセル数が残り（確定数−納品数）より多いです';

  @override
  String get ordErrNotDraft => 'この注文は作成中ではありません（すでに中身があります）';

  @override
  String get docCancelNotice => 'キャンセルのご連絡';

  @override
  String get docExportPermit => '輸出許可通知書';

  @override
  String get docBlAwb => 'B/L・AWB';

  @override
  String get cnTitle => 'キャンセルのご連絡';

  @override
  String cnTo(String name) {
    return '$name 御中';
  }

  @override
  String get cnBody =>
      '下記の商品は納品期限までに納品されませんでしたので、未納分をキャンセルいたします。ご確認のほどよろしくお願いいたします。';

  @override
  String get cnDate => '日付';

  @override
  String get cnRef => '注文番号・案件番号';

  @override
  String get cnReason => '理由';

  @override
  String get cnDelivered => '納品数';

  @override
  String get cnCancelled => 'キャンセル数';

  @override
  String get cnWhole => '全数未納';

  @override
  String get cnTotal => '合計';

  @override
  String get tbButton => '書類一式（輸出・税務）';

  @override
  String get tbMaking => '書類一式を作っています…';

  @override
  String tbDone(int n) {
    return '書類一式を作りました（$n ファイル）';
  }

  @override
  String tbDoneMissing(int n, int m) {
    return '書類一式を作りました（$n ファイル）。足りない書類 $m 件は目録に書いてあります';
  }

  @override
  String get tbSheetIndex => '目録';

  @override
  String get tbSheetSummary => '要約';

  @override
  String get tbSheetMissing => '足りない書類';

  @override
  String get tbSheetChanges => '変更記録';

  @override
  String get tbSheetAbout => '保存について';

  @override
  String get tbColGroup => '区分';

  @override
  String get tbColDoc => '書類';

  @override
  String get tbColDate => '日付';

  @override
  String get tbColParty => '取引先';

  @override
  String get tbColAmount => '金額';

  @override
  String get tbColNumber => '番号';

  @override
  String get tbColFile => 'ファイル';

  @override
  String get tbColWhere => 'どこの';

  @override
  String get tbColWhen => '日時';

  @override
  String get tbColWho => '誰が';

  @override
  String get tbColWhat => '対象';

  @override
  String get tbColField => '項目';

  @override
  String get tbColBefore => '前';

  @override
  String get tbColAfter => '後';

  @override
  String get tbColNote => 'メモ';

  @override
  String get tbGroupOrder => '発注';

  @override
  String get tbGroupPurchase => '仕入';

  @override
  String get tbGroupExport => '輸出';

  @override
  String get tbSupplierInvoice => '仕入先の請求書';

  @override
  String get tbPayment => '支払の記録';

  @override
  String get tbAbout1 => 'このファイルは1件の取引（発注〜インボイス）の書類と記録をまとめたものです。';

  @override
  String get tbAbout2 =>
      '輸出の消費税の免税・還付を受けるには、税関の輸出許可通知書（輸出の証明）と、仕入の帳簿・適格請求書（インボイス）を保存します。保存期間は原則 7 年です。';

  @override
  String get tbAbout3 => 'メールなどで受け取った請求書は電子のまま保存し、日付・金額・取引先で探せるようにします（目録の列）。';

  @override
  String get tbAbout4 => '詳しい要件は税理士・税務署に確認してください。';

  @override
  String get tbUploadPermit => '輸出許可通知書を入れる';

  @override
  String get tbUploadBl => 'B/L・AWBを入れる';

  @override
  String get tbPermitNo => '許可番号（任意）';

  @override
  String get tbMissingPermit => '輸出許可通知書がまだありません（出荷済み）';

  @override
  String get unTitle => '納品の確認（未納を探す）';

  @override
  String get unHelp => '注文した商品が届いたかを、品番や仕入先で探せます。まだ届いていない商品も、あとから届いた商品も出ます。';

  @override
  String get unButton => '納品の確認（未納）';

  @override
  String get unNone => '当てはまる商品はありません';

  @override
  String unDue(String date) {
    return '確認の目安日 $date';
  }

  @override
  String unDaysLeft(int n) {
    return 'あと $n 日';
  }

  @override
  String unDaysOver(int n) {
    return '$n 日超過';
  }

  @override
  String get unDueToday => '今日';

  @override
  String unAsked(String date, String by, String note) {
    return 'メモ $date $by: $note';
  }

  @override
  String get unAsk => 'メモ';

  @override
  String unAskTitle(String supplier) {
    return '$supplier のメモ';
  }

  @override
  String get unAskNote => 'メモ（例: 12/20 入荷予定と電話で確認）';

  @override
  String get unAskUntil => '次に確かめる日';

  @override
  String get unAskSave => '残す';

  @override
  String get unAskDone => 'メモを残しました';

  @override
  String get unNotAsked => 'まだ問い合わせていません';

  @override
  String shipOrderWish(String date) {
    return '作成日 $date';
  }

  @override
  String unOrderedOn(String date) {
    return '発注日 $date';
  }

  @override
  String get shipPeriod => '注文期間';

  @override
  String get shipPeriodAll => '注文期間: すべて';

  @override
  String get shSupplier => '仕入先';

  @override
  String get shOrderedOn => '作成日';

  @override
  String unMadeOn(String date) {
    return '作成日 $date';
  }

  @override
  String get setNav => 'システム設定';

  @override
  String get setNavHelp => '未納を確認する目安の日数・AI のキーなど（システム管理者だけ）';

  @override
  String get setDueDays => '仕入先に確認する目安（注文日から何日）';

  @override
  String get setDueDaysHelp =>
      '届く日の予告ではありません。最初の注文日からこの日数が過ぎても届いていない商品を赤で知らせます。';

  @override
  String get setWarnDays => '赤にする残り日数';

  @override
  String get setSave => '保存';

  @override
  String get setSaved => '設定を保存しました';

  @override
  String get setOnlyAdmin => 'この画面はシステム管理者だけが使えます';

  @override
  String get setRange => '日数が範囲外です（目安 1〜365、赤 0〜90）';

  @override
  String get fixMenu => 'この行を直す';

  @override
  String fixPreferCode(String jan) {
    return '品番を優先（JAN を $jan に書き換え）';
  }

  @override
  String get fixPreferCodeOff => '品番を優先（品番の JAN がまだ見つかっていません）';

  @override
  String fixPreferJan(String code) {
    return 'JAN を優先（品番を $code に書き換え）';
  }

  @override
  String get fixPreferJanOff => 'JAN を優先（JAN の品番がまだ見つかっていません）';

  @override
  String get fixManual => 'いま入っている内容で確定（手で直した）';

  @override
  String get fixRecheck => 'この行を AI で調べ直す';

  @override
  String get fixUndo => '元に戻す（読み取った値）';

  @override
  String get fixKindCode => '手動で更新: 品番を優先';

  @override
  String get fixKindJan => '手動で更新: JAN を優先';

  @override
  String get fixKindManual => '手動で更新: 手で直して確定';

  @override
  String fixWas(String jan, String code) {
    return '読み取った値: JAN $jan・品番 $code';
  }

  @override
  String get fixBadge => '手動';

  @override
  String get rcTitle => 'この行を調べ直しています';

  @override
  String rcStart(String row, String code, String jan) {
    return '行 $row（品番 $code・JAN $jan）を調べ直します';
  }

  @override
  String rcByCode(String code) {
    return '品番 $code の JAN・品名・重さ・サイズを強いAIで調べています（カタログ・ネット）';
  }

  @override
  String rcCodeFound(String jan, String src) {
    return '品番から JAN $jan が見つかりました（$src）';
  }

  @override
  String rcCodeMiss(String why) {
    return '品番から JAN は見つかりませんでした（$why）';
  }

  @override
  String rcByJan(String jan) {
    return 'JAN $jan の品番を強いAIで調べています';
  }

  @override
  String rcJanFound(String code, String src) {
    return 'JAN から品番 $code が見つかりました（$src）';
  }

  @override
  String rcJanMiss(String why) {
    return 'JAN から品番は見つかりませんでした（$why）';
  }

  @override
  String get rcSame => '品番と JAN が合っています';

  @override
  String get rcDiffer =>
      '品番と JAN が合っていません — 行の「この行を直す」で「品番を優先」か「JAN を優先」を選んでください';

  @override
  String get rcNone => 'どちらからも確かめられませんでした — 手で直して「確定」してください';

  @override
  String get rcClose => '閉じる';

  @override
  String vfStart(int n) {
    return '$n 行を確かめます（品番 → JAN → 強いAI の順）';
  }

  @override
  String vfByCode(int n) {
    return '品番から JAN を調べています（$n 件）';
  }

  @override
  String vfRound(int done, int total) {
    return '$done/$total 件 調べ終わりました';
  }

  @override
  String vfByJan(int n) {
    return '品番で確かめられなかった $n 行を JAN から調べています';
  }

  @override
  String vfStrong(int n, String list) {
    return 'まだ確かめられない $n 行を強いAIで調べ直しています: $list';
  }

  @override
  String vfRowMiss(String row) {
    return '行 $row: 見つかりませんでした';
  }

  @override
  String vfRowOk(String row) {
    return '行 $row: 確かめられました';
  }

  @override
  String vfDone(int n) {
    return '確かめ終わりました（要確認 $n 行）';
  }

  @override
  String get rdTable => '表を読み取っています…';

  @override
  String get prSection => '仕入先ごとの単価・掛率';

  @override
  String get prHelp =>
      '仕入先のファイル（回答・見積・請求書など）から読んだ単価・定価・掛率を、変わったときだけ記録しています。最新が今の値で、前回・前々回も見られます。';

  @override
  String get prNoQuery => '上の検索欄に品番・JAN・品名を入れると、仕入先ごとの単価・掛率が出ます';

  @override
  String get prEmpty => 'この商品の仕入先の単価・掛率はまだ記録がありません';

  @override
  String get prColSupplier => '仕入先';

  @override
  String get prColList => '定価';

  @override
  String get prColRate => '掛率';

  @override
  String get prColUnit => '単位';

  @override
  String get prColOn => '日付';

  @override
  String get prLatest => '最新';

  @override
  String get prPrev => '前回';

  @override
  String get prPrev2 => '前々回';

  @override
  String prOlder(int n) {
    return '$n 回前';
  }

  @override
  String prShowHistory(int n) {
    return '前回・前々回 ($n)';
  }

  @override
  String get prHideHistory => '閉じる';

  @override
  String get prAll => 'これまでの変化をすべて';

  @override
  String get wipSave => '一時保存';

  @override
  String wipSaved(String no) {
    return '一時保存しました（$no）。注文一覧の「作成中」から続きができます';
  }

  @override
  String wipRestored(int n) {
    return '一時保存した表を開きました（$n 行）。続きから直せます';
  }

  @override
  String uncheckedAskTitle(int n) {
    return '確認できていない行が $n 行あります';
  }

  @override
  String get uncheckedAskBody =>
      'このまま保存すると、注文の画面に赤で「未処理」と出ます（あとから注文の画面の「直す」で直せます）。あとで直すなら「一時保存」してください。';

  @override
  String get uncheckedAskWip => '一時保存する';

  @override
  String get uncheckedAskSave => 'このまま発注を保存';

  @override
  String ordUnchecked(int n) {
    return '未処理項目あり（$n 行）';
  }

  @override
  String get ordUncheckedHelp =>
      '品番でも JAN でも確かめられないまま保存された行です。「直す行を選ぶ」から JAN・品番を確かめてください。直すと案件の明細にも反映されます。';

  @override
  String get ordUncheckedMark => '未処理';

  @override
  String get ordFixLine => '直す';

  @override
  String ordFixTitle(int no) {
    return '行 $no を直す';
  }

  @override
  String get ordFixSave => '直した内容で保存';

  @override
  String ordFixed(int n) {
    return '行を直しました（案件の明細 $n 件にも反映）';
  }

  @override
  String get oeEditLines => '商品を編集';

  @override
  String oeTitle(String no) {
    return '注文 $no の商品を編集';
  }

  @override
  String get oeHelp =>
      '直した品番・JAN・数量などは仕入先ごとの案件にも写ります。足した商品は、閉じていない各仕入先に「問い合わせ」として加わります。入荷・出荷が済んだ商品（鍵の印）は外せません。';

  @override
  String get oeSave => '保存';

  @override
  String oeSaved(int up, int add, int out) {
    return '直した $up 件・足した $add 件・外した $out 件';
  }

  @override
  String get oeNothing => '変更はありません';

  @override
  String get oeVerify => 'JANと品番を確かめる';

  @override
  String get oeGoodsLocked => '入荷・出荷済み（外せません）';

  @override
  String get oeErrHasGoods => '入荷・出荷が済んだ商品は外せません。';

  @override
  String get orRemove => '注文を削除';

  @override
  String orRemoveTitle(String no) {
    return '注文 $no を削除しますか？';
  }

  @override
  String get orRemoveHelp =>
      '要らなくなった注文を一覧から外し、仕入先ごとの案件も閉じます。記録は残るので、「削除した注文」からいつでも元に戻せます。';

  @override
  String get orRemoveReason => '理由（任意）';

  @override
  String get orRemoveDo => '削除する';

  @override
  String get orRemoved => '注文を削除しました';

  @override
  String get orErrHasGoods => '入荷・出荷が済んだ商品があるため削除できません。終わった注文は「完了にする」で閉じてください。';

  @override
  String orRemovedBanner(String date) {
    return 'この注文は $date に削除されています。一覧には出ません。';
  }

  @override
  String orRemovedReason(String r) {
    return '理由: $r';
  }

  @override
  String get orRestore => '元に戻す';

  @override
  String get orRestored => '注文を元に戻しました';

  @override
  String get pcFilterRemoved => '削除した注文';

  @override
  String get nwMore => 'ほかの段階を記録・直す';

  @override
  String get nwAgainHint =>
      '回答・正式発注・納品などは何回でも記録できます。分けて届いたときは届いた分ずつ記録し、間違えたときは同じ段階をもう一度記録して直せます。';

  @override
  String get nwAllDone => 'この仕入先の段階はすべて済んでいます';

  @override
  String ordShowAllLines(int n) {
    return '残り $n 行を表示';
  }

  @override
  String ufMismatch(int n) {
    return 'JANが品番から調べたJANと違う：$n 行';
  }

  @override
  String ufCodeDiff(int n) {
    return 'JANから調べた品番がファイルの品番と違う：$n 行';
  }

  @override
  String ufNotFound(int n) {
    return '品番からもJANからも見つからない：$n 行';
  }

  @override
  String ufContent(int n) {
    return 'ファイルの中身がおかしい（JANの桁・重なり）：$n 行';
  }

  @override
  String get ckrButton => '確認結果をExcelで保存';

  @override
  String get ckrTitle => '読み取りと確認の結果';

  @override
  String get ckrSheetAll => '全行';

  @override
  String get ckrSheetNeeds => '要確認の行';

  @override
  String get ckrFile => 'ファイル';

  @override
  String get ckrAt => '作成日時';

  @override
  String get ckrRows => '行数';

  @override
  String get ckrHow => '見比べ方';

  @override
  String get ckrHowText =>
      'ファイルの中身を判定（JANの桁・チェック桁・重なり）→ 品番からJANを調べてファイルのJANと見比べ → 品番から見つからない行はJANから品番を調べてファイルの品番と見比べ';

  @override
  String get ckrLegend => '黄色: ファイルから変わった値・食い違う値・要確認の判定';

  @override
  String get ckrColNo => 'No';

  @override
  String get ckrColRow => 'Excel行';

  @override
  String get ckrColStatus => '判定';

  @override
  String get ckrColWhy => '分類・理由';

  @override
  String get ckrColCodeFile => '品番（ファイル）';

  @override
  String get ckrColCodeNow => '品番（いま）';

  @override
  String get ckrColJanFile => 'JAN（ファイル）';

  @override
  String get ckrColJanNow => 'JAN（いま）';

  @override
  String get ckrColJanFound => 'JAN（品番から調べた）';

  @override
  String get ckrColCodeFound => '品番（JANから調べた）';

  @override
  String get ckrColSource => '出どころ';

  @override
  String get ckrColContent => '中身の判定';

  @override
  String get ckrColFix => '人が確定した内容';

  @override
  String get ckrColFilled => '補充した項目';

  @override
  String get ckrOk => '確認済み';

  @override
  String get ckrNeeds => '要確認';

  @override
  String get ckrFixed => '手動で確定';

  @override
  String get ckrUnchecked => '未確認（まだ調べていない）';

  @override
  String get ckrKindContent => 'ファイルの中身がおかしい';

  @override
  String get ckrKindMismatch => 'JANが品番のJANと違う';

  @override
  String get ckrKindCodeDiff => 'JANの品番がファイルと違う';

  @override
  String get ckrKindNotFound => '品番からもJANからも見つからない';

  @override
  String nnTitle(int n) {
    return '商品名が見つからなかった行（参考）：$n 行';
  }

  @override
  String get nnHelp =>
      'ファイルに商品名がなく、品番・JANからナレッジ・カタログ・Webでも見つからなかった行です。保存には影響しません。必要なら商品名の欄に入力するか、行の左の「この行を直す → AIでもう一度」で探し直せます（Webは一度調べた品番を自動では繰り返し調べません）。';

  @override
  String get nnCount => '商品名なし';

  @override
  String get ocTitle => '発注との見比べ';

  @override
  String get ocHelp =>
      '読み込んだファイルの品番・JANを、発注した商品の品番・JANと見比べました（Webでは調べません）。押すとその行へ移ります。';

  @override
  String ocAllSame(int n) {
    return '発注した商品と、品番・JANがすべて一致しました（$n 行）';
  }

  @override
  String ocCodeDiff(int n) {
    return '品番が発注と違う：$n 行';
  }

  @override
  String ocJanDiff(int n) {
    return 'JANが発注と違う：$n 行';
  }

  @override
  String ocExtra(int n) {
    return 'この注文にない商品（ファイルにだけある行）：$n 行';
  }

  @override
  String ocMissing(int n) {
    return 'この注文の商品で、ファイルに載っていないもの：$n 行';
  }

  @override
  String get ocOrder => '発注';

  @override
  String get ocFile => 'ファイル';

  @override
  String ocRowCode(String o, String f) {
    return '品番が発注と違う（発注 $o / ファイル $f）';
  }

  @override
  String ocRowJan(String o, String f) {
    return 'JANが発注と違う（発注 $o / ファイル $f）';
  }

  @override
  String get pcAvailNone => '未回答';

  @override
  String get ocButton => '見比べの結果をExcelで保存';

  @override
  String get ocSheetAll => '見比べ';

  @override
  String get ocSheetDiff => '違いのある行';

  @override
  String get ocDiffCount => '違いのある行';

  @override
  String get ocColResult => '見比べの結果';

  @override
  String get ocColCodeOrder => '品番（発注）';

  @override
  String get ocColCodeFile => '品番（ファイル）';

  @override
  String get ocColJanOrder => 'JAN（発注）';

  @override
  String get ocColJanFile => 'JAN（ファイル）';

  @override
  String get ocColDiff => '差';

  @override
  String get ocSame => '一致';

  @override
  String get ocResCode => '品番が発注と違う';

  @override
  String get ocResJan => 'JANが発注と違う';

  @override
  String get ocResBoth => '品番とJANが発注と違う';

  @override
  String get ocResExtra => '発注にない商品';

  @override
  String get ocResMissing => 'ファイルになかった（未回答）';

  @override
  String get ppButton => '最終案（＝正式発注）の提案';

  @override
  String ppTitle(String no) {
    return '$no · 正式発注の提案';
  }

  @override
  String get ppHelp =>
      '仕入先の回答から作りました。「あり」は希望数のまま、「一部」は提供可能な数まで、「なし」と「未回答」は取り消し線を引いて下に分けています。数は直せます（0 にすると下へ、下の行に数を入れると上へ移ります）。';

  @override
  String ppOrderSection(int n, String qty) {
    return '発注する商品：$n 行・計 $qty 個';
  }

  @override
  String ppCancelSection(int n) {
    return '発注しない商品（なし・未回答・取り消し）：$n 行';
  }

  @override
  String get ppSave => 'Excelで保存（仕入先へ送る）';

  @override
  String get ppRecord => '正式発注書として登録';

  @override
  String get ppRecorded => '正式発注書として登録しました';

  @override
  String get ppNone => '発注する商品がありません';

  @override
  String get ppWhyYes => 'あり';

  @override
  String ppWhyPartial(String a, String w) {
    return '一部（提供可能 $a / 希望 $w）';
  }

  @override
  String get ppWhyNo => 'なし';

  @override
  String get ppWhyNone => '未回答';

  @override
  String get ppWhyZero => '0 に直した';

  @override
  String get ppWhyHand => '数を入れた';

  @override
  String get ppColQty => '正式発注数';

  @override
  String get ppColWhy => '理由';

  @override
  String get ppCancelHeading => '発注しない商品（取り消し）';

  @override
  String get ppSheetNote => '一部の商品は提供可能な数で発注します。取り消し線の商品は発注しません。';

  @override
  String get ppOrderedOn => '発注日';

  @override
  String get chButton => '正式発注を直す（追加・取り消し）';

  @override
  String chTitle(String no) {
    return '$no · 正式発注を直す';
  }

  @override
  String get chHelp =>
      '数を減らすと、その分がキャンセル（一部キャンセル）になります。0 にすると商品ごとキャンセルになり、取り消し線で下に移ります。数を増やすことも、商品を足すこともできます。納品済みの数より少なくはできません。保存すると、直した正式発注書と、キャンセルがあればキャンセルのお知らせ（どちらも Excel）を出し、案件の書類に残します。';

  @override
  String chOrderSection(int n, String qty) {
    return '正式発注する商品：$n 行・計 $qty 個';
  }

  @override
  String chCancelSection(int n) {
    return '取り消した商品（キャンセル）：$n 行';
  }

  @override
  String get chAdd => '商品を追加';

  @override
  String get chNote => 'キャンセルの理由（任意・例: 納期に間に合わない）';

  @override
  String get chSave => '変更を保存';

  @override
  String get chSaved => '正式発注を直しました';

  @override
  String chErrBelow(String code, int n) {
    return '$code は納品済み $n より少なくできません';
  }

  @override
  String get chNoChange => '変更はありません';

  @override
  String chCancelQty(String n) {
    return 'キャンセル $n';
  }

  @override
  String get chCancelAll => '商品ごとキャンセル';

  @override
  String chUp(String n) {
    return '増やす +$n';
  }

  @override
  String get chAddedRow => '追加';

  @override
  String chCancelledBefore(String n) {
    return 'キャンセル済み $n';
  }

  @override
  String get chColNow => '確定数';

  @override
  String get chColDelivered => '納品済み';

  @override
  String get chColNew => '正式発注数';

  @override
  String get foButton => '最終案のまま正式発注に登録';

  @override
  String get foTitle => '最終案を正式発注に登録';

  @override
  String foBody(int rows, String total) {
    return '最終案の数量のまま、正式発注として登録します（$rows 行・計 $total 個）。最終案で 0 の商品は発注せず、正式発注書の下側に取り消し線で載せます。正式発注書（Excel）は保存し、この段階の書類として残します。';
  }

  @override
  String get foDo => '登録する';

  @override
  String get foNone => '最終案に発注する数量がありません';

  @override
  String get foDone => '最終案を正式発注として登録しました。正式発注書を保存しました';

  @override
  String get foWhyFinal => '最終案のとおり';

  @override
  String get foWhyZero => '最終案で 0（発注しない）';

  @override
  String get pcMailHint =>
      'Gmail からダウンロードしたメール（.eml）も読めます。メールの指示を最終案の数量に当てはめます（これがそのまま正式発注になります）。';

  @override
  String pcMailNote(String subject) {
    return 'メール: $subject';
  }

  @override
  String pcMailChanged(int count) {
    return 'メールで指示のあった商品: $count 件（ほかは予定通り）';
  }

  @override
  String get pcMailUnmatched => 'どの商品にも当てはめられなかった指示（確かめてください）';

  @override
  String pcMailAttachments(String names) {
    return '読んでいない添付ファイル: $names';
  }

  @override
  String get pcErrMailEmpty => 'メールの本文がありません';

  @override
  String get lgTitle => '商品台帳（社内確認）';

  @override
  String get lgHint =>
      '発注から出庫まで、商品ごと・仕入先ごとに数を並べ、合わない所と、どこにも行き着いていない商品（抜け落ち）を出します。社外には送らない社内用です。';

  @override
  String lgSummary(int products, int closed, int red, int yellow) {
    return '商品 $products 件のうち完了 $closed 件・要修正 $red 行・確認 $yellow 行';
  }

  @override
  String get lgAllGood => '抜け落ち・食い違いはありません';

  @override
  String get lgOpen => '台帳を開く';

  @override
  String get lgSaveXlsx => '社内確認Excelを保存';

  @override
  String get lgOnlyIssues => '要確認だけ';

  @override
  String get lgColSupplier => '仕入先';

  @override
  String get lgColState => '状態';

  @override
  String get lgColLevel => '判定';

  @override
  String get lgColCheck => '確認すること';

  @override
  String get lgColOwed => '未納';

  @override
  String get lgColPlanned => 'パレット（予定）';

  @override
  String get lgLevelRed => '要修正';

  @override
  String get lgLevelYellow => '確認';

  @override
  String get lgStAsking => '手配中';

  @override
  String lgStWaiting(String n) {
    return '未納 $n';
  }

  @override
  String lgStInStock(String n) {
    return '在庫 $n（未出庫）';
  }

  @override
  String get lgStShipped => '出庫済み';

  @override
  String get lgStCancelled => 'キャンセル';

  @override
  String get lgStNotOrdered => '発注せず';

  @override
  String get lgStNowhere => '未手配';

  @override
  String get lgIsNotAsked => 'どの仕入先にも出していません';

  @override
  String get lgIsNoAnswer => '返信に載っていません（未回答）';

  @override
  String lgIsShort(String n) {
    return '正式発注が希望数より $n 少なく、ほかの仕入先にも出していません';
  }

  @override
  String lgIsOfferedNotOrdered(String n) {
    return '返信では $n 出せるのに、発注していません';
  }

  @override
  String lgIsOverDelivered(String n) {
    return '正式発注より $n 多く納品されています';
  }

  @override
  String lgIsDeliveredNotOrdered(String n) {
    return '発注していない商品が $n 納品されています';
  }

  @override
  String lgIsOverShipped(String n) {
    return '納品より $n 多く出庫（パレットの予定を含む）しています';
  }

  @override
  String get lgIsNoPrice => '単価がなく、請求書と照合できません';

  @override
  String get lgIsJanMismatch => 'JANが品番のJANと違います';

  @override
  String get lgIsUnconfirmed => '品番・JANが未確認のまま保存されています';

  @override
  String get lgSheetIssues => '要確認';

  @override
  String get lgSheetAll => '全明細';

  @override
  String get lgSheetTotals => '合計と金額';

  @override
  String get lgSheetChanges => '変更履歴';

  @override
  String get lgStage => '段階';

  @override
  String get lgCount => '数量の合計';

  @override
  String get lgOrderedAmount => '正式発注の金額（税抜）';

  @override
  String get lgUnpriced => '単価なしの行';

  @override
  String get lgBilled => '請求額';

  @override
  String get lgBillCheck => '請求と発注';

  @override
  String get lgPaid => '支払額';

  @override
  String get lgPaidCheck => '支払と請求';

  @override
  String get lgMatch => '一致';

  @override
  String get lgNoMatch => '合わない';

  @override
  String get lgCannot => '照合できず';

  @override
  String get lgFile => '商品台帳';

  @override
  String get lgInternalMark => '【社内確認】';

  @override
  String get lgChangeAt => '日時';

  @override
  String get lgChangeBy => '担当';

  @override
  String get lgChangeField => '項目';

  @override
  String get lgChangeBefore => '変更前';

  @override
  String get lgChangeAfter => '変更後';

  @override
  String get lgColCancelled => 'キャンセル';

  @override
  String get shcTitle => '出荷書類（PL・INV）の社内確認';

  @override
  String get shcButton => '社内確認Excel';

  @override
  String get shcSheet => '要確認';

  @override
  String get shcInvDetail => 'INVの明細';

  @override
  String get shcPlDetail => 'PLの明細';

  @override
  String shcNoEnglish(int n) {
    return '英語名のない商品が $n 行あります（INVとPLの品名が空になります）';
  }

  @override
  String shcNoPrice(int n) {
    return '単価のない商品が $n 行あります（INVの金額が出せません）';
  }

  @override
  String shcNoWeight(int n) {
    return '重さの分からない商品が $n 行あります';
  }

  @override
  String shcBoxNoSize(int n) {
    return 'サイズ（縦×横×高さ）か重さのない箱が $n 個あります';
  }

  @override
  String shcBoxGap(String nos) {
    return '箱番号が飛んでいます（$nos がありません）';
  }

  @override
  String get shcNoConsignee => '宛先（TO）が入っていません';

  @override
  String get shcNoTerms => '取引条件・輸送方法・積地・揚地のどれかが空です';

  @override
  String shcTotals(int qty, int boxes, String amount) {
    return 'PL・INV の合計: $qty 個・$boxes 箱・金額 $amount';
  }

  @override
  String get shcAllGood => '送る前に直すところはありません';

  @override
  String get shcSales => '売上高';

  @override
  String get docAudOut => '社外用';

  @override
  String get docAudIn => '社内用（送らない）';

  @override
  String get docAudReceived => '受け取り';

  @override
  String nmFromName(String what) {
    return 'ファイル名から: $what';
  }

  @override
  String get nmOrder => '注文';

  @override
  String get nmAnswer => '注文回答';

  @override
  String get nmAnswerFix => '注文回答の修正';

  @override
  String get nmDelivery => '納品明細';

  @override
  String get nmBill => '請求書';

  @override
  String get nmTransfer => '振込受付書';

  @override
  String get nmQuote => '見積書';

  @override
  String get nmPl => 'PL';

  @override
  String get nmInv => 'INV';

  @override
  String get nmPermit => '輸出許可通知書';

  @override
  String get nmBl => 'B/L';

  @override
  String nmVersion(int n) {
    return '版 $n';
  }

  @override
  String nmRefund(String day) {
    return '$day の支払いの返金';
  }

  @override
  String get nmRest => '残金';

  @override
  String nmKindOther(String kind, String step) {
    return 'ファイル名は「$kind」です。この段階（$step）のファイルか確かめてください';
  }

  @override
  String nmPartyOther(String name, String supplier) {
    return 'ファイル名の相手「$name」が、この仕入先「$supplier」と違います';
  }

  @override
  String nmOlderVersion(String file) {
    return 'すでに記録した「$file」と同じか古い版です';
  }

  @override
  String nmDateOther(String day) {
    return '注文（$day）と日付が違います。別の注文のファイルかもしれません';
  }

  @override
  String nmSameCase(String day) {
    return '注文（$day）と同じ日付・同じ相手です（同じ案件）';
  }

  @override
  String get nmBillIsTransfer => '請求書の欄に振込受付書が選ばれています';

  @override
  String get nmTransferIsBill => '振込受付書の欄に請求書が選ばれています';

  @override
  String nmBillAmount(String name, String entered) {
    return 'ファイル名の金額 $name と請求額 $entered が違います';
  }

  @override
  String nmPaidAmount(String name, String entered) {
    return 'ファイル名の金額 $name と支払額 $entered が違います';
  }

  @override
  String get nmSameDeal => '請求書と振込受付書は同じ取引です（金額・相手が一致）';

  @override
  String nmRestPaid(String bill, String paid) {
    return '残金の振込です（請求 $bill・今回 $paid）';
  }

  @override
  String nmDealOther(String bill, String paid) {
    return '請求書と振込受付書の金額が違います（請求 $bill・振込 $paid）。まとめての振込や残金なら、その内訳を確かめてください';
  }

  @override
  String nmRefundNote(String what) {
    return '返金のファイルです（$what）';
  }

  @override
  String nmPermitAmount(String permit, String inv) {
    return '輸出許可通知書の金額 $permit が INV の合計 $inv と違います';
  }

  @override
  String nmPermitLate(int n) {
    return '輸出許可通知書の日付が INV から $n 日離れています';
  }

  @override
  String get nmPermitOk => '輸出許可通知書の金額が INV の合計と一致しています';

  @override
  String docSameDeal(int n) {
    return '同じ案件の書類 $n';
  }

  @override
  String get docSameDealOnly => '同じ案件の書類だけを表示中';

  @override
  String get docSameDealHelp =>
      'ファイル名の日付・金額・相手が同じで、語尾（請求書・振込受付書・PL・INV・輸出許可通知書…）だけが違う書類です';

  @override
  String get odTitle => 'この納品明細に入っている注文（注文日ごと）';

  @override
  String odThis(String day, int n) {
    return '$day: $n 行（この注文）';
  }

  @override
  String odOther(String day, int n) {
    return '$day: $n 行（別の注文の分）';
  }

  @override
  String odNone(int n) {
    return '注文日のない行: $n 行';
  }

  @override
  String get odHint =>
      '行ごとの「注文日」と行備考の注番（「BL 10E」の 10E）で、どの注文の分かを見分けます。別の注文の分は、その注文の納品として記録してください。';

  @override
  String odCode(String code) {
    return '（注番 $code）';
  }

  @override
  String get askTitle => 'AIに注文を聞く';

  @override
  String get askHint => '品番・JAN・品名・仕入先・時期など、わかることだけで聞けます';

  @override
  String get askExample =>
      '例: 10月に頼んだ ABC-123 はいつ出荷した？／4909999000014 の前回の単価は？／テスト通商のぬいぐるみ、まだ届いていないのは？';

  @override
  String get askGo => '聞く';

  @override
  String get askAsking => '注文のデータを探しています…';

  @override
  String get askSearched => '探した条件';

  @override
  String get askGoTo => '見に行く';

  @override
  String askLines(int n) {
    return '見つかった明細 $n 件';
  }

  @override
  String askLinesShown(int shown, int total) {
    return '上位 $shown 件を表示（全 $total 件）';
  }

  @override
  String get askPrices => '過去の単価';

  @override
  String get askNothing => '見つかりませんでした。品番・JAN・品名・時期を変えて聞いてみてください。';

  @override
  String askNoAi(String reason) {
    return 'AIが使えなかったため、質問の語で探した結果だけを表示しています（$reason）';
  }

  @override
  String get askAiQuota => 'AIの無料枠の上限';

  @override
  String get askAiNoKey => 'AIのキーが未設定';

  @override
  String get askWidenDays => 'その期間には見つからなかったため、日付の条件を外して探しました';

  @override
  String get askWidenSupplier => 'その仕入先では見つからなかったため、仕入先の条件を外して探しました';

  @override
  String get askWidenCodes => '品名の語を品番としても探しました';

  @override
  String get askCodes => '品番・JAN';

  @override
  String get askWords => '品名の語';

  @override
  String get askSuppliers => '仕入先';

  @override
  String get askOrderNos => '注文';

  @override
  String get askShipNos => '出荷';

  @override
  String askDays(String range, String on) {
    return '$range（$on）';
  }

  @override
  String get askOnOrder => '注文日';

  @override
  String get askOnAnswer => '返信日';

  @override
  String get askOnConfirm => '正式発注日';

  @override
  String get askOnDelivery => '納品日';

  @override
  String get askOnInvoice => '請求・支払日';

  @override
  String get askOnShipment => '出荷日';

  @override
  String get askOnAny => 'いずれかの日付';

  @override
  String askNums(
      String wished, String confirmed, String delivered, String shipped) {
    return '希望 $wished・正式 $confirmed・納品 $delivered・出荷 $shipped';
  }

  @override
  String askShipLine(String no, String day, String to, String qty) {
    return '$no $day $to $qty 個';
  }

  @override
  String get askPlanned => '予定';

  @override
  String get askNotSent => '未発注';

  @override
  String get askKindOrder => '注文';

  @override
  String get askKindCase => '案件';

  @override
  String get askKindShipment => '出荷';

  @override
  String get paiPropose => 'AIでパッキングを提案';

  @override
  String get paiProposing => 'AIが過去の出荷・事例・決まりから積み分けを考えています…';

  @override
  String get paiNothing => 'まだパレットに積んでいない在庫がありません';

  @override
  String get paiAskTitle => 'AIにパッキングを提案してもらう';

  @override
  String paiAskBody(int n, String qty) {
    return 'まだパレットに積んでいない在庫 $n 品目・$qty 点を、過去の出荷とパッキングの事例、決まりを参考に積み分けます。';
  }

  @override
  String get paiConditions => '今回の条件（任意）';

  @override
  String get paiConditionsHint => '例: 1パレット500kgまで・高さ150cmまで・重い物は下・同じ品番はまとめる';

  @override
  String get paiGo => '提案する';

  @override
  String get paiTitle => 'AIの提案（未確定）';

  @override
  String get paiSaveHint =>
      'このまま、または直して保存すると採用として記録します。直した所はAIが見直し、「覚えたこと」に加えて次の提案に生かします。';

  @override
  String paiExamples(int n) {
    return '参考にした事例 $n 件';
  }

  @override
  String get paiNoExamples => 'まだ事例がないため、決まりだけで考えました（出荷するたびに事例が増えます）';

  @override
  String paiRules(int v) {
    return '決まり v$v';
  }

  @override
  String get paiUndo => '提案を取り消す';

  @override
  String get paiAgain => '条件を変えてもう一度';

  @override
  String get paiAdopted => 'AIの提案をそのまま採用として記録しました';

  @override
  String paiLearned(int n) {
    return '直した $n か所をAIが見直し、次の提案に生かします';
  }

  @override
  String get paiWarnings => '確認してください';

  @override
  String paiFailed(String reason) {
    return 'AIの提案を作れませんでした: $reason';
  }

  @override
  String paiPallets(int n) {
    return 'パレット $n 枚に積み分けました';
  }

  @override
  String upUnpaid(String amount, String who) {
    return '未払い $amount円（$who）';
  }

  @override
  String upUnpaidNoAmount(int n, String who) {
    return '未払いの請求 $n 件（$who）';
  }

  @override
  String upUnrecorded(String who) {
    return '納品あり・請求と支払が未記録（$who）';
  }

  @override
  String upOnly(int n) {
    return '未払い $n 件';
  }

  @override
  String get upOnlyTip => '未払いのある注文だけを表示';

  @override
  String get plOffice => 'パッキングリストをONLYOFFICEで開く';

  @override
  String get plNeedLines =>
      'パレットに商品を積むと、パッキングリストのダウンロードとONLYOFFICEで開くことができます（「AIでパッキングを提案」も使えます）';

  @override
  String ocWrongFile(int n, int total) {
    return 'ファイルの $total 行のうち、この注文の商品と合ったのは $n 行だけです。別の注文や別の仕入先のファイルを選んでいないか確かめてください。';
  }

  @override
  String trNotOrdered(int n) {
    return '注文しない（数量0・提供不可）$n 行';
  }

  @override
  String trDown(int n) {
    return '希望より減った $n 行';
  }

  @override
  String trUp(int n) {
    return '希望より増えた・追加 $n 行';
  }

  @override
  String get crPickHelp => 'キャンセルする商品にチェックを入れてください（数は変えられます）';

  @override
  String crPicked(int n, int total) {
    return '選んだ商品 $n / $total';
  }

  @override
  String get crPickAll => 'すべて選ぶ';

  @override
  String get crPickWhole => '全数未納だけ選ぶ';

  @override
  String get crPickNone => '選択を外す';

  @override
  String get crSearch => '品番・JAN・品名で絞る';

  @override
  String crCancelPicked(int n) {
    return '選んだ $n 件をキャンセル';
  }

  @override
  String get rpTitle => '最終案の提案';

  @override
  String rpShort(String n) {
    return '$n 足りない';
  }

  @override
  String rpMore(String n) {
    return '希望より $n 多い';
  }

  @override
  String rpJan(String jan, String found) {
    return 'JAN の食い違い（$jan ／ 品番からは $found）';
  }

  @override
  String rpCode(String code, String found) {
    return '品番の食い違い（$code ／ JANからは $found）';
  }

  @override
  String get rpAdded => '返信で増えた商品（発注になかった）';

  @override
  String get rpSecAll => '■ 提供可能（全数）';

  @override
  String get rpSecShort => '■ 一部のみ（数量が足りない）';

  @override
  String get rpSecNo => '■ 提供不可（取り消し線。まとめて削除できます）';

  @override
  String get rpSecNone => '■ 未回答（取り消し線）';

  @override
  String rpSummary(int all, int short, int no, int none) {
    return '提供可能 $all 品目・一部のみ $short 品目・提供不可 $no 品目・未回答 $none 品目';
  }

  @override
  String get rpSheetNote =>
      '仕入先の返信で提供可能な数をすべて受け入れた案です。黄色は希望より少ない数、赤は読み取り・照合で食い違ったところ、取り消し線は提供不可・未回答（下の行はまとめて削除できます）。';

  @override
  String get rpColQty => '最終案（提案）';

  @override
  String get rpColNotes => '食い違い・メモ';

  @override
  String get rpCardTitle => '最終案の提案（提供可能をすべて受け入れる）';

  @override
  String get rpCardHelp =>
      '表の最終案に、提供可能な数をすべて入れました（提供不可・未回答は 0）。このまま記録するか、直してから記録してください。';

  @override
  String rpCountAll(int n) {
    return '提供可能（全数）$n';
  }

  @override
  String rpCountShort(int n) {
    return '一部のみ（不足）$n';
  }

  @override
  String rpCountNo(int n) {
    return '提供不可 $n';
  }

  @override
  String rpCountNone(int n) {
    return '未回答 $n';
  }

  @override
  String rpOdd(int n) {
    return '読み取り・照合の食い違い $n 件';
  }

  @override
  String get rpDownload => '提案をダウンロード（Excel）';

  @override
  String get rpOffice => '提案をONLYOFFICEで開く';

  @override
  String get rpAccept => '提供可能をすべて受け入れる（AI提案）';

  @override
  String get ivChooseAndRead => 'ファイルを選ぶ（AIが読み取り）';

  @override
  String get ivReadAgain => '読み直す';

  @override
  String get ivAutoRead =>
      '請求書のファイルを選ぶと、AIが請求書番号・金額・日付・単価を読み取って入れます。違っていれば手で直してください。';

  @override
  String get ivByAi => 'AIが読み取り（違えば直す）';

  @override
  String get ivPaymentRead => '振込控えを読み取りました（支払金額・支払日）。違っていれば直してください。';

  @override
  String get ivPayLater => '支払いは後で（請求だけ記録）';

  @override
  String get ivPayLaterHelp => '注文一覧では「未払い」として赤く表示されます。払ったら、ここで支払いを記録してください。';

  @override
  String get dropHere => 'ここにドロップして読み込む';

  @override
  String get dropBill => '請求書をここにドロップ';

  @override
  String get dropSlip => '振込控えをここにドロップ';

  @override
  String get dropHint => 'ファイルはボタンで選ぶほか、フォルダからこの枠へドラッグ＆ドロップでも入れられます。';

  @override
  String unRule(int days) {
    return '残りがいつ届くかは分かりません。注文日から $days 日を、社内で仕入先に確認する目安日にしています。過ぎると赤になります。';
  }

  @override
  String get unWaiting => 'まだ届いていない（次の入荷日は未定）';

  @override
  String get unPast => 'まだ届いていない（目安日を過ぎました。仕入先に確認）';

  @override
  String get unCancelPast => '未納品をキャンセル';

  @override
  String get unCancelEarly => '目安日前にキャンセル';

  @override
  String get unPickPast => '目安日を過ぎても届いていない商品をすべて選んでいます。仕入先が送ると答えた商品は外してください。';

  @override
  String get unPickEarly => 'まだ目安日の前で、残りがあとから届くかもしれません。今キャンセルする商品だけ選んでください。';

  @override
  String get dpTitle => '納品照合リスト';

  @override
  String get dpFull => '全数届いた';

  @override
  String get dpMore => '残りより多い';

  @override
  String get dpSheetNote =>
      '正式発注からこれまでの納品を引いた、まだ届いていない商品の一覧です（届く日の予告ではありません）。納品書と照らし合わせ、今回の納品数を書き込んでください。黄色はまだ届いていない商品、赤は確認の目安日を過ぎても届いていない商品です。';

  @override
  String get dpColLeft => 'まだ届いていない数';

  @override
  String get dpColNow => '今回の納品';

  @override
  String get dpColState => '状態';

  @override
  String dpHead(int n, String qty) {
    return 'まだ届いていない $n 品目・$qty 点（正式発注 − これまでの納品）';
  }

  @override
  String get dpSave => '納品照合リストを保存（Excel）';

  @override
  String get dpHelp => '納品書が来たら、ファイルを読み込むか今回の数を入れてください。届いた商品と、まだ届いていない商品に分けます。';

  @override
  String get dpHelpRead => '納品書と、まだ届いていない数の照合';

  @override
  String dpCountFull(int n) {
    return '全数 $n';
  }

  @override
  String dpCountPart(int n) {
    return '一部 $n';
  }

  @override
  String dpCountNone(int n) {
    return '今回なし $n';
  }

  @override
  String dpCountMore(int n) {
    return '残りより多い $n';
  }

  @override
  String dpRestWaiting(int n, String due) {
    return 'まだ届いていない $n 品目を残します。次の入荷日は未定です。$due を過ぎても届かなければ、赤で知らせます。';
  }

  @override
  String dpRestPast(int n) {
    return 'まだ届いていない $n 品目は、確認の目安日を過ぎています。仕入先に確認してください。';
  }

  @override
  String dpLeftNow(String left, String now, String rest) {
    return '残り $left・今回 $now・まだ $rest';
  }

  @override
  String get grpNow => 'いまの状況';

  @override
  String get grpCheck => '確認（社内用）';

  @override
  String get grpContent => '注文の内容';

  @override
  String get grpShipDocs => '出荷・書類・記録';

  @override
  String get navFoldHint => '押すと畳む・開く';

  @override
  String get askFilterTitle => '品番・注文日で絞り込む';

  @override
  String get askCodesField => '品番（いくつでも。スペース・カンマ区切り）';

  @override
  String get askFrom => '注文日 から';

  @override
  String get askTo => '注文日 まで';

  @override
  String get askAnyDay => '指定なし';

  @override
  String get askClearFilter => '絞り込みを外す';

  @override
  String get askFilterHelp => '質問を書かなくても探せます。品番と注文日は外さずに探し、見つかった明細から注文を開けます。';

  @override
  String get askXlsx => '明細をExcelで保存';

  @override
  String get askXlsxName => '注文の明細';

  @override
  String get askColOrder => '注文';

  @override
  String get askColCase => '案件';

  @override
  String get askColSupplier => '仕入先';

  @override
  String get askColCode => '品番';

  @override
  String get askColName => '品名';

  @override
  String get askColWished => '希望';

  @override
  String get askColConfirmed => '正式';

  @override
  String get askColDelivered => '納品';

  @override
  String get askColShipped => '出荷';

  @override
  String get askColPrice => '単価';

  @override
  String get askColShips => '出荷の記録';

  @override
  String alDays(int n) {
    return '$n日';
  }

  @override
  String alMore(int n) {
    return 'ほか $n 件を表示';
  }

  @override
  String get askTitleTrial => 'AIに注文を聞く（試験中・システム管理者のみ）';

  @override
  String get askFindTitle => '注文を探す（品番・注文日）';

  @override
  String get askFind => '探す';

  @override
  String get askFindHelp =>
      '品番・注文日・状態（手配中・未納・納品済み・在庫・出庫済み）で注文の明細を探します。見つかった行を押すとその注文を開けます。';

  @override
  String trUnanswered(int n) {
    return '未回答（仕入先の返事なし）$n 行';
  }

  @override
  String get trZeroTag => '0・注文しない';

  @override
  String get trGoNext => '押すと次の行へ移ります';

  @override
  String get askState => '状態:';

  @override
  String get askStateAny => 'すべて';

  @override
  String get askStateAsking => '手配中（正式発注前）';

  @override
  String get askStateOwed => '未納（まだ届いていない）';

  @override
  String get askStateDelivered => '納品済み';

  @override
  String get askStateStock => '在庫（未出庫）';

  @override
  String get askStateShipped => '出庫済み';

  @override
  String get paiPanelTitle => 'AIでパレットに振り分ける';

  @override
  String get paiProposeTop => 'AIに振り分けを提案してもらう';

  @override
  String paiToSort(int n, String qty) {
    return 'まだパレットに積んでいない $n 品目・合計 $qty 個を、過去の出荷・事例・決まりからAIがパレットに振り分けます（品目が多いと1〜2分かかります）。';
  }

  @override
  String paiBusyFor(int n, int s) {
    return 'AIが $n 品目を振り分けています… $s 秒';
  }

  @override
  String get paiBusyHint => 'この画面のまま待ってください。終わると、ここにパレットごとの振り分けが出ます。';

  @override
  String paiPalletSum(int n, String qty) {
    return '$n 品目・$qty 個';
  }

  @override
  String get paiShowList => 'パッキングリストを見る（直す）';

  @override
  String get cbSettingsTitle => 'パレット・梱包の設定';

  @override
  String get cbSettingsSaved => 'パレット・梱包の設定を保存しました';

  @override
  String get cbMaxHeight => 'パレットの高さの上限（パレット込み）';

  @override
  String get cbMaxHeightHelp => 'AIはこの高さを超えないように振り分けます。超えたパレットは自動で分けます。';

  @override
  String get cbMaxKg => '1パレットの重さの上限';

  @override
  String get cbPalletKg => 'パレット自体の重さ';

  @override
  String get cbWrapKg => 'ラップ・バンドなど（1パレット）';

  @override
  String get cbPackingKg => '梱包材の標準（1箱、必要な商品だけ）';

  @override
  String get cbPackingKgHelp => '箱の情報で「＋」を押すと、この値を梱包材に入れます。';

  @override
  String get cbBoard => 'ダンボールの重さ（1m²あたり）';

  @override
  String get cbBoardHelp =>
      'ダンボールだけの重さを入れていない箱は、箱のサイズとこの値から見積もります（48×27×23cmで約0.5kg）。';

  @override
  String get cbSave => '保存';

  @override
  String cbSaved(int n) {
    return '箱の情報を $n 件保存しました';
  }

  @override
  String get cbTitle => '箱の情報（入数・サイズ・ダンボール・梱包材）';

  @override
  String get cbHelp =>
      '1箱の重さ = 商品の重さ（ナレッジ）× 入数 ＋ ダンボールだけの重さ ＋ 梱包材（必要な商品だけ）。ダンボールが空欄ならサイズから見積もります。入れた値は次から使われ、カタログ・Webの値より優先されます。';

  @override
  String cbCount(int known, int total) {
    return '箱の分かっている商品 $known / $total';
  }

  @override
  String cbOnlyMissing(int n) {
    return '足りない商品だけ（$n）';
  }

  @override
  String get cbProduct => '品番・品名';

  @override
  String get cbPcs => '入数';

  @override
  String get cbSize => '箱のサイズ（cm）';

  @override
  String get cbTare => 'ダンボール（kg）';

  @override
  String get cbPacking => '梱包材（kg）';

  @override
  String get cbCartonKg => '1箱の重さ';

  @override
  String get cbFrom => '出どころ';

  @override
  String get cbFromNone => '分からない';

  @override
  String get cbFromMeasured => '入力済み';

  @override
  String get cbFromWeb => 'カタログ・Web';

  @override
  String get cbFromPl => '過去のPL';

  @override
  String get cbFromFamily => '同じシリーズ';

  @override
  String cbEstimate(String v) {
    return '推定$v';
  }

  @override
  String cbPackingStd(String v) {
    return '標準の梱包材（${v}kg）を入れる';
  }

  @override
  String get paiSettings => 'パレット・梱包の設定';

  @override
  String get paiCartons => '箱の情報（入数・サイズ・ダンボール）';

  @override
  String paiPlan(String m3, String kg, int n, int h) {
    return '合計 約 $m3 m³・$kg kg → パレット $n 枚以上（高さ $h cm まで）';
  }

  @override
  String paiPlanKnown(int known, int unknown) {
    return '箱の分かっている商品 $known 件・標準的な箱で見積もった商品 $unknown 件';
  }

  @override
  String paiPalletFig(int c, int h) {
    return '箱 約$c・高さ 約$h cm';
  }

  @override
  String cbAiLookup(int n) {
    return '足りない分をAIで調べる（$n 件）';
  }

  @override
  String cbAiFound(int n, int of) {
    return 'AIが $n 件の外箱を見つけました（$of 件を調べました）';
  }

  @override
  String get cbFromEstimate => 'AIの見積もり';

  @override
  String cbAiResult(int n, int e, int of) {
    return '外箱: Webで $n 件見つかり、$e 件はAIが見積もりました（$of 件を調べました）';
  }

  @override
  String paiCartonAuto(int n) {
    return '外箱が分からない商品 $n 件を調べています（Web → 見つからなければAIの見積もり）';
  }

  @override
  String paiCartonAutoDone(int n, int e) {
    return '外箱: Webで $n 件・AIの見積もり $e 件を入れました（「外箱」で確かめて直せます）';
  }

  @override
  String get rvNav => '入荷（納品書）';

  @override
  String get rvNavHelp => '仕入先の納品書を入れ、各行がどの注文の分かを割り当てる（まとめ納品にも対応）';

  @override
  String get rvTitle => '入荷（仕入先の納品書）';

  @override
  String get rvHelp =>
      '仕入先が複数の注文をまとめて納品しても、納品書の各行がどの注文の分かを割り当てます。識別コードか注文日が書いてあれば確定、なければ未納の注文から目星（黄色）をつけます。目星はあとで確かめて「このまま確定」か「別の注文へ」。過剰・注文外（赤）はどの注文にも入れずに止めます。';

  @override
  String get rvNew => '納品書を入れる';

  @override
  String get rvNone => 'まだ入荷の記録はありません';

  @override
  String get rvSupplier => '仕入先';

  @override
  String get rvReceivedOn => '入荷日';

  @override
  String get rvDocNo => '納品書番号';

  @override
  String get rvPickFile => '納品書を選ぶ（Excel・PDF・画像）';

  @override
  String get rvPickFirst => '先に仕入先を選んでください';

  @override
  String get rvColProduct => '商品';

  @override
  String get rvColQty => '数量';

  @override
  String get rvColOrderDate => '注文日（書類）';

  @override
  String get rvColWhere => 'どの注文の分か';

  @override
  String get rvSure => '確定';

  @override
  String get rvGuess => '目星';

  @override
  String get rvBasisClassCode => '識別コード';

  @override
  String get rvBasisOrderDate => '注文日';

  @override
  String get rvBasisOnlyOne => '待っている注文は1つだけ';

  @override
  String get rvBasisExactQty => '数量が未納と一致';

  @override
  String get rvBasisFifo => '古い注文から';

  @override
  String get rvBasisManual => '人が決めた';

  @override
  String rvExtra(int n) {
    return '過剰 $n（注文より多い）';
  }

  @override
  String rvUnknown(int n) {
    return '注文外 $n（どの注文にもない）';
  }

  @override
  String get rvNoteClass => '書類の識別コードに合う注文がありません';

  @override
  String get rvNoteDate => '書類の注文日に合う注文がありません';

  @override
  String get rvReplan => '割り当て直す';

  @override
  String get rvSave => '入荷を記録';

  @override
  String rvSaved(String no) {
    return '$no を記録しました';
  }

  @override
  String rvSummary(int lines, int qty, int unsure, int over) {
    return '$lines 行・$qty 個（目星 $unsure・過剰/注文外 $over）';
  }

  @override
  String rvCases(int n) {
    return '注文 $n 件';
  }

  @override
  String rvOrderChip(String no, String date) {
    return '$no（$date 注文）';
  }

  @override
  String rvCompare(String wished, String available, String reply,
      String delivered, String left) {
    return '要望 $wished・返信 $available・最終案 $reply・届いた分 $delivered・残り $left';
  }

  @override
  String rvThis(int n) {
    return '今回 $n';
  }

  @override
  String get rvConfirmGuess => 'このまま確定';

  @override
  String get rvMove => '別の注文へ';

  @override
  String get rvAssign => '注文に入れる';

  @override
  String get rvMoveTitle => 'どの注文の分にしますか';

  @override
  String get rvMoveNone => 'この商品を待っている注文はありません';

  @override
  String rvUnsureShort(int n) {
    return '目星 $n';
  }

  @override
  String rvOwedLeft(int n) {
    return '残り $n';
  }

  @override
  String get odayFromName => 'ファイル名の日付から';

  @override
  String get odayFromFile => 'ファイルの中の日付から（ファイル名に日付なし）';

  @override
  String get odayFromMade => 'ファイルの作成日から（名前にも中にも日付なし）';

  @override
  String get odayFromUpload => 'ファイルを上げた日（日付が見つからない）';

  @override
  String get blNav => '請求書（仕入先）';

  @override
  String get blNavHelp =>
      '仕入先の請求書を記録し、どの注文の分かを割り当てて、届いた数・単価・請求額を照らし合わせる。支払いもここで。';

  @override
  String get blTitle => '請求書（仕入先ごと）';

  @override
  String get blHelp =>
      '仕入先の請求書は複数の注文をまとめて請求してくることがあります。請求書を読み込むと、各行がどの注文の分かを割り当てます（識別コード・注文日・1つだけの注文は確定、それ以外は届いていてまだ請求されていない注文、古い注文の順で目星）。請求書は納品には数えません。請求額は注文ごとに商品の金額で按分され、各注文の「請求・支払」と未払いに出ます。';

  @override
  String get blNew => '請求書を記録';

  @override
  String get blNone => '請求書はまだありません';

  @override
  String get blDocDate => '請求日';

  @override
  String get blDocNo => '請求書番号';

  @override
  String get blAmount => '請求額（税込）';

  @override
  String get blDueOn => '支払期日';

  @override
  String get blPickFile => '請求書のファイルを選ぶ';

  @override
  String get blColPrice => '単価';

  @override
  String blLinesValue(String v) {
    return '明細の合計 $v';
  }

  @override
  String get blTaxExact => '請求額＝明細の合計';

  @override
  String get blTax10 => '請求額＝明細の合計＋消費税10%';

  @override
  String get blTax8 => '請求額＝明細の合計＋消費税8%';

  @override
  String blTaxOff(String v) {
    return '請求額が明細の合計と合いません（明細 $v）';
  }

  @override
  String blBeforeGoods(String d, String b) {
    return 'まだ届いていない分の請求（届いた $d・請求 $b）';
  }

  @override
  String blOverOrdered(String o, String b) {
    return '正式発注より多い請求（正式 $o・請求 $b）';
  }

  @override
  String blPriceDiffers(String p) {
    return '注文の単価 $p と違います';
  }

  @override
  String blCompare(String o, String d, String b) {
    return '正式 $o・届いた $d・請求済み $b';
  }

  @override
  String get blSave => '請求書を保存';

  @override
  String blSaved(String no) {
    return '請求書 $no を保存しました';
  }

  @override
  String get blUnpaid => '未払い';

  @override
  String blPaid(String date) {
    return '支払済み $date';
  }

  @override
  String get blShares => '注文ごとの按分';

  @override
  String get blPay => '支払いを記録';

  @override
  String get blPayOn => '支払日';

  @override
  String get blPayAmount => '支払額';

  @override
  String get blPayFile => '振込控えを選ぶ';

  @override
  String get blPayOff => '支払いを外す';

  @override
  String get blPayRule => '一つの請求に一つの支払い。分けて払ったときは合計を入れてください。';

  @override
  String blPayShort(String v) {
    return '支払額が請求額より $v 少ない';
  }

  @override
  String blUnbilledTitle(int n) {
    return '届いていてまだ請求されていない商品（$n 件）';
  }

  @override
  String blUnbilledRow(String order, String code, String d, String b) {
    return '$order  $code  届いた $d・請求済み $b';
  }

  @override
  String blFromBill(String no) {
    return 'この請求は仕入先の請求書 $no から按分されています。直すときは請求書の画面で直してください。';
  }

  @override
  String get blOpenBill => '請求書を開く';

  @override
  String get blManyOrders => '複数の注文をまとめた請求書は「請求書（仕入先）」から記録すると、注文ごとに割り当てて按分します。';

  @override
  String get blPickTitle => 'どの注文の分か選ぶ';

  @override
  String get blPickNone => 'この商品でまだ請求されていない注文はありません';

  @override
  String blOwed(String n) {
    return '請求できる残り $n';
  }

  @override
  String get blFreight => '運賃・送料';

  @override
  String get blCarry => '前回からの繰越';

  @override
  String blUnpriced(int n) {
    return '単価のない行 $n 行は合計に入れていません';
  }

  @override
  String get blUnitPieces => '個';

  @override
  String blUnitCases(int n) {
    return 'ケース（入数 $n）';
  }

  @override
  String blCasesAuto(String n) {
    return '個数では注文と合わないため、ケースで数えました（$n ケース）';
  }

  @override
  String get blFreeItem => '無償の品（注文にない）';

  @override
  String get blAlsoReceipt => 'この書類で入荷（納品）も記録する';

  @override
  String get blAlsoReceiptHelp => '請求書兼納品明細のとき。届いた数も注文に入ります。';

  @override
  String blAlsoReceiptSaved(String no) {
    return '入荷 $no も記録しました';
  }

  @override
  String blPayRest(String prev, String now) {
    return '前回の支払い $prev に今回の $now を足しました（残金）';
  }

  @override
  String blPaySplit(String total) {
    return '振込金額 $total はこの請求書より多いため、下で選んだ請求書にも分けて記録します';
  }

  @override
  String blPayWith(String no, String amount) {
    return '$no（$amount）も同じ振込で払った';
  }

  @override
  String get blFromText => '振込控えの文字から読み取りました（AIは使っていません）';

  @override
  String get rvBasisOrderCode => '注番';

  @override
  String get rvBasisNearDate => '注文日が近い';

  @override
  String get rvNoteOrderCode => '書類の注番に合う注文がありません';

  @override
  String rvNoteNear(int n) {
    return '注文日が $n 日ずれた注文に当てました';
  }

  @override
  String rvOrderCode(String code) {
    return '注番 $code';
  }

  @override
  String get pcOrderCode => '注番（仕入先の注文番号）';

  @override
  String get pcOrderCodeHelp =>
      '10E など。納品書・請求書の注番でこの注文に当てます。空なら注文回答の件名【10E】や入荷から覚えます。';

  @override
  String get dblTitle => '二重払いの資料';

  @override
  String dblSubtitle(String supplier, String day, String amount) {
    return '$supplier　$day の請求 $amount を 2 回払った';
  }

  @override
  String dblFooter(String supplier, String amount) {
    return '二重払いの資料 — $supplier $amount';
  }

  @override
  String get dblTwiceAmount => '二重に払った額';

  @override
  String get dblNow => 'いまの状態';

  @override
  String dblStateRefunded(String day) {
    return '$day に返金を受けた → 差し引き 0（解決）';
  }

  @override
  String dblStateTwice(String refunded, String amount) {
    return '返金はまだ（返金 $refunded / $amount）';
  }

  @override
  String dblSeeEvidence(String n) {
    return 'エビデンス $n を見てください';
  }

  @override
  String get dblWhat => '何が起きたか';

  @override
  String dblWhat1(String day, String amount, String paidOn) {
    return '$day の請求書 $amount を $paidOn に払った。';
  }

  @override
  String dblWhat2(String day, String carry, String amount) {
    return '$day の請求書では、その支払いがまだ入っておらず、$carry が繰越として請求額 $amount に入っていた。';
  }

  @override
  String dblWhat3(String paidOn, String paid, String twice, String goods) {
    return '$paidOn に $paid を払ったため、繰越の $twice を 2 回払った（本当に払うのは今回の $goods だけ）。';
  }

  @override
  String dblWhat4(String day, String amount) {
    return '$day の仕入先の請求書で $amount（払いすぎ）になった。';
  }

  @override
  String dblWhat5(String day, String amount) {
    return '$day に $amount の返金を受けた。';
  }

  @override
  String get dblCalc => '計算';

  @override
  String get dblCalcPaid => '払った合計';

  @override
  String get dblCalcBilled => '本当の請求の合計';

  @override
  String get dblCalcOver => '払いすぎ';

  @override
  String get dblCalcRefund => '返金';

  @override
  String get dblCalcLeft => '残り';

  @override
  String get dblLegend => '色の見方';

  @override
  String get dblLegendRed => '赤: 二重に払った額に関わるところ';

  @override
  String get dblLegendBlue => '青: 2 つ目の請求とその仕入';

  @override
  String get dblLegendYellow => '黄: 日付・受取人・手続済（いつ・だれに）';

  @override
  String get dblLegendName => 'ファイル名も同じ色で枠を付けています。';

  @override
  String get dblFlow => '流れ';

  @override
  String get dblFlowHelp => '左から順に。番号はエビデンスの番号です。';

  @override
  String get dblFlowBill1 => '請求書が来た';

  @override
  String get dblFlowPay1 => '1 回目の支払い';

  @override
  String dblFlowBill2(String carry, String goods) {
    return '請求書が来た。前の支払いが入っておらず、繰越 $carry ＋ 今回 $goods';
  }

  @override
  String dblFlowPay2(String twice) {
    return '請求額どおりに支払い → 繰越の $twice を 2 回目として払った';
  }

  @override
  String get dblFlowOver => '仕入先の請求書で払いすぎ';

  @override
  String get dblFlowRefund => '仕入先から返金';

  @override
  String dblEvidence(String n) {
    return 'エビデンス $n';
  }

  @override
  String get dblWhere => 'どこで二重になったか';

  @override
  String dblWhere1(String evidence) {
    return '2 つ目の請求書（$evidence）は前の支払いがまだ入っておらず、払った額が繰越に残っていた。';
  }

  @override
  String dblWhere2(String day, String goods) {
    return '支払うときに「繰越の分はもう払った」と気付けば、$day の請求書は今回の $goods だけ払えばよかった。';
  }

  @override
  String get dblNoFile => '書類のファイルがありません';

  @override
  String dblEvBill(String day, String amount) {
    return '$day の請求書（$amount）';
  }

  @override
  String dblEvBillCarry(String day, String amount) {
    return '$day の請求書（$amount … 繰越を含む）';
  }

  @override
  String dblEvPay1(String day, String amount) {
    return '$day の振込（$amount … 1 回目の支払い）';
  }

  @override
  String dblEvPay2(String day, String amount) {
    return '$day の振込（$amount … 繰越ごと払った）';
  }

  @override
  String dblEvOver(String day, String amount) {
    return '$day の請求書（$amount … 払いすぎ）';
  }

  @override
  String dblEvRefund(String day) {
    return '$day の請求書（返金を受けて）';
  }

  @override
  String get dblFileName => 'ファイル名';

  @override
  String get dblNoImage => 'この形式の書類は画像にできません';

  @override
  String get dblLook => '見るところ';

  @override
  String dblOnPage(String n) {
    return '（$n ページ目）';
  }

  @override
  String get dblNoBoxes => '書かれた場所が分からないため、枠は付けていません。読み取った値:';

  @override
  String dblFPayDay(String day) {
    return '指定日 $day';
  }

  @override
  String dblFDocDate(String day) {
    return '請求日 $day';
  }

  @override
  String get dblFPayee => '受取人（仕入先）';

  @override
  String get dblFStatus => '手続状況（手続済）';

  @override
  String dblFSent(String v) {
    return '振込金額 $v';
  }

  @override
  String get dblNoteOnce => '1 回目';

  @override
  String dblNoteTwice(String amount, String day) {
    return 'うち $amount は $day に払い済み → 2 回目';
  }

  @override
  String dblFAmount(String v) {
    return '請求額 $v';
  }

  @override
  String dblNoteFirstPaid(String day, String evidence) {
    return '$day に全額払った $evidence';
  }

  @override
  String dblNoteCarryPlus(String carry, String goods) {
    return '繰越 $carry ＋ 今回 $goods';
  }

  @override
  String get dblNoteOver => '払いすぎ';

  @override
  String get dblNoteLeft => '差し引き';

  @override
  String dblFPrev(String v) {
    return '前月御請求額 $v';
  }

  @override
  String dblNoteBillOf(String day) {
    return '$day の請求';
  }

  @override
  String dblFReceived(String v) {
    return '御入金額 $v';
  }

  @override
  String get dblNoteNotIn => '前の支払いがまだ入っていない';

  @override
  String get dblNoteSum => '払った額の合計';

  @override
  String get dblNoteRefund => '仕入先からの返金';

  @override
  String dblFCarry(String v) {
    return '繰越金額 $v';
  }

  @override
  String get dblNoteStillCarried => '払った分が残ったまま';

  @override
  String dblFPurchase(String v) {
    return '今回の仕入 $v';
  }

  @override
  String dblFTax(String v) {
    return '消費税 $v';
  }

  @override
  String dblFPayment(String v) {
    return '入金 $v';
  }

  @override
  String dblCardTwice(String amount, String day) {
    return '二重払い $amount（$day の請求を 2 回払いました）';
  }

  @override
  String dblCardWarn(String carry, String day, String toPay) {
    return '繰越 $carry は $day の請求書で支払済みです。今回払うのは $toPay です';
  }

  @override
  String dblCardRefunded(String amount, String day) {
    return '二重払い $amount は $day に返金を受けました';
  }

  @override
  String dblCardRefunding(String refunded, String amount) {
    return '返金 $refunded / $amount';
  }

  @override
  String get dblMake => '資料を作る';

  @override
  String get dblMaking => '資料を作っています…';

  @override
  String get dblListTitle => '二重払い';

  @override
  String dblPayNote(String already, String toPay) {
    return '繰越 $already は支払済みなので、$toPay にしました';
  }

  @override
  String get blNoPayNeeded => '支払いはいりません';

  @override
  String blOverPaid(String v) {
    return '払いすぎ $v（仕入先から返してもらう額）';
  }

  @override
  String get aikTitle => 'AI（Gemini）のキー';

  @override
  String get aikHelp =>
      'キーはサーバーで暗号化して保管し、登録したあとは名前と末尾4文字だけを表示します。費用の上限は Google AI Studio の「費用の上限」で決めます。この欄はシステム管理者だけが使えます。';

  @override
  String get aikAdd => 'キーを登録';

  @override
  String aikReadingNow(String name) {
    return '読み取りに使うキー: $name';
  }

  @override
  String aikLookupNow(String name) {
    return 'サイズ・重量の調べものに使うキー: $name';
  }

  @override
  String get aikServerKey => 'サーバーのキー（GEMINI_API_KEY）';

  @override
  String get aikSameAsReading => '読み取りと同じキー';

  @override
  String get aikBackToServer => 'サーバーのキーに戻す';

  @override
  String get aikLookupSame => '読み取りと同じにする';

  @override
  String get aikNone => 'キーはまだ登録されていません';

  @override
  String get aikInReading => '読み取りに使用中';

  @override
  String get aikInLookup => '調べものに使用中';

  @override
  String get aikTierFree => '無料枠';

  @override
  String get aikTierPaid => '有料';

  @override
  String get aikTierUnknown => '区分不明';

  @override
  String aikModel(String model) {
    return 'モデル: $model';
  }

  @override
  String aikLast(String at, String result) {
    return '最後の呼び出し $at: $result';
  }

  @override
  String get aikLastOk => '成功';

  @override
  String get aikErrQuota => '上限・回数切れ';

  @override
  String get aikErrAuth => 'キーが無効（認証エラー）';

  @override
  String get aikErrOverload => '混雑中';

  @override
  String get aikErrNetwork => '通信エラー';

  @override
  String get aikErrNoKey => 'キーがない';

  @override
  String get aikErrOther => 'エラー';

  @override
  String aikDay(String calls, String failed) {
    return '24時間: $calls 回（失敗 $failed 回）';
  }

  @override
  String get aikPing => '接続テスト';

  @override
  String aikPingOk(String model, String ms) {
    return '接続できました（$model・$ms ミリ秒）';
  }

  @override
  String aikPingNg(String reason) {
    return '接続できません: $reason';
  }

  @override
  String get aikUseReading => '読み取りに使う';

  @override
  String get aikUseLookup => '調べものに使う';

  @override
  String get aikEdit => '編集';

  @override
  String get aikRetire => '削除';

  @override
  String aikRetireAsk(String name) {
    return '「$name」を削除しますか？サーバーに保管したキーも消え、元に戻せません。使用中なら、読み取りはサーバーのキーに、調べものは読み取りのキーに戻ります。';
  }

  @override
  String get aikAddTitle => 'キーを登録';

  @override
  String get aikEditTitle => 'キーを編集';

  @override
  String get aikFLabel => '名前';

  @override
  String get aikFKey => 'API キー';

  @override
  String get aikFNewKey => '新しいキー（替えるときだけ）';

  @override
  String get aikFTier => '区分';

  @override
  String get aikFModel => 'モデル（空欄なら通常のモデル）';

  @override
  String get aikFNote => 'メモ';

  @override
  String get aikFPurpose => '用途';

  @override
  String get aikPurposeReading => 'ファイルの読み取り';

  @override
  String get aikPurposeLookup => 'サイズ・重量の調べもの';

  @override
  String get aikFUse => 'すぐこの用途に使う';

  @override
  String get aikNeedLabel => '名前を入れてください';

  @override
  String get aikBadKey => 'API キーの形ではありません（20文字以上・空白なし）';

  @override
  String get aikKeyNote => 'キーは保存したあと表示されません。チャットやメールには貼らないでください。';

  @override
  String get aikSave => '保存';

  @override
  String get aikCancel => 'キャンセル';

  @override
  String get aikSaved => '保存しました';

  @override
  String get aikSwitched => '切り替えました';

  @override
  String get aikRetired => '削除しました';

  @override
  String aikLoadFailed(String message) {
    return 'キーを読み込めませんでした: $message';
  }

  @override
  String aikSpareNow(String name) {
    return '予備のキー：$name';
  }

  @override
  String get aikNoSpare => 'なし';

  @override
  String get aikSpareHelp =>
      '使っているキーがエラー・上限・無効で動かないときは、予備のキーで同じ処理をすぐにやり直します。10分たつと元のキーをまた試します。接続テストは予備を使いません。';

  @override
  String get aikIsSpare => '予備';

  @override
  String get aikMakeSpare => '予備にする';

  @override
  String get aikUnspare => '予備をやめる';

  @override
  String get aikTripped => 'エラー・上限中（10分）';

  @override
  String aikSpareInUse(String name, String spare) {
    return '$name がエラー・上限のため、いまは予備の $spare を使っています';
  }

  @override
  String get aikSpareSet => '予備のキーを変えました';

  @override
  String dblFMemo(String note) {
    return '手書きの書き込み「$note」';
  }

  @override
  String dblFMemoBeside(String note, String v) {
    return '手書きの書き込み「$note」（$v の行）';
  }

  @override
  String dblNoteWritten(String note) {
    return '備考「$note」';
  }

  @override
  String dblNoteNamesPay1(String day, String ev) {
    return '＝ $day の 1 回目の振込 $ev';
  }

  @override
  String dblNoteNamesPay2(String day, String ev) {
    return '＝ $day の 2 回目の振込 $ev';
  }

  @override
  String dblWhatNotes(String day, String notes) {
    return '$day の仕入先の請求書に、手書きで $notes と書かれている。';
  }

  @override
  String dblWhatNotesBoth(String day, String notes) {
    return '$day の仕入先の請求書に、手書きで $notes と書かれている。仕入先も 2 回の振込を両方とも受け取っている。';
  }

  @override
  String dblCardNote(String day, String note, String amount) {
    return '$day の請求書の手書き: 「$note」 $amount';
  }

  @override
  String get pckSetAside => '問題なしにする';

  @override
  String get pckSetAsideTitle => 'この疑いを「問題なし」にしますか？';

  @override
  String get pckSetAsideHelp => '確かめて二重払いではなかったときだけ。理由を書いておくと後で分かります。';

  @override
  String get pckSetAsideNote => '理由（任意）';

  @override
  String get pckSetAsideDone => '「問題なし」にしました';

  @override
  String get pckClear => '二重払いの検査: 問題なし';

  @override
  String get pckFailed => '二重払いの検査ができませんでした';

  @override
  String get pckFoundTitle => '二重払いの疑いがあります';

  @override
  String get pckFoundHelp =>
      '登録した書類を検査しました。下の「資料を作る」で、すぐに資料（流れ・計算・書類のどこを見るか）を作れます。';

  @override
  String get pckClose => '閉じる';

  @override
  String pckRefunded(String amount, String day) {
    return '払いすぎ $amount は $day に返金を受けました';
  }

  @override
  String pckSameWarn(String day, String amount) {
    return '同じ請求書（$day・$amount）が 2 件登録されています。払うのは 1 回だけにしてください';
  }

  @override
  String pckSameTwice(String day, String amount) {
    return '同じ請求書（$day）を 2 回払った疑い $amount';
  }

  @override
  String pckOverTwice(String day, String amount, String due) {
    return '$day の請求書を $amount 多く払った疑い（払う額は $due）';
  }

  @override
  String pckSupplierTwice(String day, String amount) {
    return '$day の仕入先の書類が $amount の払いすぎを示しています';
  }

  @override
  String pckSubCarryWarn(String supplier, String day, String amount) {
    return '$supplier　$day の請求 $amount を 2 回払うおそれ（まだ払っていない）';
  }

  @override
  String pckSubSame(String supplier, String day, String amount) {
    return '$supplier　同じ請求書（$day・$amount）が 2 件';
  }

  @override
  String pckSubOver(String supplier, String day, String amount) {
    return '$supplier　$day の請求書を $amount 多く払った';
  }

  @override
  String pckSubSupplier(String supplier, String day, String amount) {
    return '$supplier　$day の仕入先の書類が $amount の払いすぎを示す';
  }

  @override
  String get pckAtRisk => '二重に払うおそれのある額';

  @override
  String pckStateWarn(String toPay) {
    return 'まだ払っていません → 払うのは $toPay だけ';
  }

  @override
  String get pckStateWarnSame => 'まだ払っていません → 2 件目は払わない';

  @override
  String pckHowNo(String no) {
    return '同じ請求書番号 $no';
  }

  @override
  String get pckHowFile => '同じファイル';

  @override
  String get pckHowDayAmount => '同じ日付・同じ金額';

  @override
  String pckWhatCarryWarn(String toPay) {
    return 'まだ払っていない。今回払うのは $toPay だけ（繰越の分は払わない）。';
  }

  @override
  String pckWhatSame1(String day, String amount) {
    return '$day の請求書 $amount が登録された。';
  }

  @override
  String pckWhatSame2(String how) {
    return '同じ請求書がもう一度登録された（$how）。';
  }

  @override
  String pckWhatSamePaid(String paidOn, String paid) {
    return '$paidOn に 2 件目も $paid 払った。';
  }

  @override
  String get pckWhatSameWarn => '2 件目はまだ払っていない。払わないこと。';

  @override
  String pckWhatOver1(String day, String amount, String due) {
    return '$day の請求書 $amount（払う額は $due）。';
  }

  @override
  String pckWhatOver2(String paidOn, String paid, String over) {
    return '$paidOn に $paid を払い、$over 多かった。';
  }

  @override
  String pckWhatSupplier(String day, String amount) {
    return '$day の仕入先の書類が $amount の払いすぎを示している（マイナスの請求・繰越、または前月の請求より多い入金）。';
  }

  @override
  String get pckWhatSupplierAsk => 'どの支払いが多かったかを仕入先に確かめる。';

  @override
  String get pckCalcBill => '今回の請求額';

  @override
  String get pckCalcAlready => 'うち支払済みの繰越';

  @override
  String get pckCalcToPay => '払う額';

  @override
  String get pckCalcFirst => '1 件目';

  @override
  String get pckCalcSecond => '2 件目（同じ請求書）';

  @override
  String get pckCalcOnce => '本当に払う額';

  @override
  String pckFlowPayOver(String over) {
    return '請求額より $over 多く払った';
  }

  @override
  String get pckFlowSameAgain => '同じ請求書がもう一度';

  @override
  String get pckFlowPayAgain => '同じ請求書を 2 回目として払った';

  @override
  String get pckFlowSupplier => '仕入先の書類で払いすぎ';

  @override
  String pckWhereSame(String how) {
    return '同じ請求書（$how）が 2 件登録されていた。1 件だけ払い、もう 1 件は登録を直す。';
  }

  @override
  String pckWhereOver(String due, String paid) {
    return '払う額は $due だったが、$paid を払っていた。';
  }

  @override
  String get pckWhereSupplier => '仕入先の書類だけが払いすぎを示している。こちらの支払いの記録と照らし合わせる。';

  @override
  String get pcrTitle => '二重払いの資料';

  @override
  String get pcrHelp =>
      '請求書の登録や支払いで二重払いの疑いが見つかると、その資料（PDF）を裏で自動で作ります。できたものはここから保存できます。';

  @override
  String pcrReady(String at) {
    return '作成済み $at';
  }

  @override
  String get pcrMaking => '作成中…';

  @override
  String get pcrWaiting => '作成待ち';

  @override
  String get pcrRemaking => '内容が変わったので作り直しています';

  @override
  String pcrFailed(String error) {
    return '作成できませんでした: $error';
  }

  @override
  String get pcrSave => '資料を保存';

  @override
  String get pcrAgain => 'もう一度作る';

  @override
  String get pcrOpenBill => '請求書を開く';

  @override
  String pcrMade(String who) {
    return '二重払いの資料ができました（$who）';
  }

  @override
  String get pcrSee => 'ダッシュボードで見る';

  @override
  String get prnStKnowledge => '商品の重さ・サイズを調べる';

  @override
  String get prnStCartons => '箱の情報とパレットの条件';

  @override
  String get prnStExamples => '過去の例と決まりを集める';

  @override
  String get prnStAi => 'AIが振り分ける';

  @override
  String get prnStCheck => '数・重さ・高さを確かめる';

  @override
  String get prnStHarness => '決まりを直して試す';

  @override
  String get prnStSplit => '高すぎるパレットを分ける';

  @override
  String get prnStSave => '保存';

  @override
  String prnProgress(
      String pct, String step, String steps, String stage, String secs) {
    return '全体の $pct%（$step/$steps $stage）・$secs 秒';
  }

  @override
  String prnStarting(String secs) {
    return '始めています…（$secs 秒）';
  }

  @override
  String get prnCancel => '中止';

  @override
  String get prnCancelled => 'AIの振り分けを中止しました';

  @override
  String prnLastFailed(String stage, String cause) {
    return '前回は作れませんでした（$stage の段階）: $cause';
  }

  @override
  String prnLastCancelled(String stage) {
    return '前回は中止しました（$stage の段階）';
  }

  @override
  String prnFix(String fix) {
    return '対処: $fix';
  }

  @override
  String get prnSeeLog => '実行ログを見る';

  @override
  String get prnTab => '実行ログ';

  @override
  String get prnLogHelp =>
      'AIでパレットに振り分けた実行の記録です。作れなかったときは、どの段階で・なぜ止まったかと対処を残します。';

  @override
  String get prnOnlyFailed => '作れなかったものだけ';

  @override
  String get prnNone => 'まだ記録はありません';

  @override
  String prnSummary(String n, String done, String failed, String cancelled) {
    return '直近 $n 回: 完了 $done・作れなかった $failed・中止 $cancelled';
  }

  @override
  String get prnImprove => '改善案（多い原因から）';

  @override
  String prnImproveRow(String cause, String n, String fix) {
    return '$cause × $n 回 → $fix';
  }

  @override
  String get prnStatusRunning => '実行中';

  @override
  String get prnStatusDone => '完了';

  @override
  String get prnStatusFailed => '作れなかった';

  @override
  String get prnStatusCancelled => '中止';

  @override
  String get prnStatusLost => '途中で止まった';

  @override
  String prnRunDone(String pallets, String secs) {
    return '$pallets 枚・$secs 秒';
  }

  @override
  String prnRunAt(String stage, String cause) {
    return '$stage の段階で: $cause';
  }

  @override
  String prnRunProducts(String n) {
    return '$n 品目';
  }

  @override
  String get prnError => 'エラーの内容';

  @override
  String get prnCauseQuota => 'AIの利用上限に達しました';

  @override
  String get prnCauseKey => 'AIのキーが使えません';

  @override
  String get prnCauseTimeout => '時間内に終わりませんでした';

  @override
  String get prnCauseAiDown => 'AIが混み合っている・応答しません';

  @override
  String get prnCauseBadAnswer => 'AIの答えを読めませんでした';

  @override
  String get prnCauseNoPallets => 'AIがパレットを返しませんでした';

  @override
  String get prnCauseSave => '提案を保存できませんでした';

  @override
  String get prnCauseNetwork => '通信が切れました';

  @override
  String get prnCauseLost => '途中で止まりました（サーバーの時間制限の可能性）';

  @override
  String get prnCauseCancelled => '中止しました';

  @override
  String get prnCauseOther => 'その他のエラー';

  @override
  String get prnFixQuota => 'AI設定で予備のキーに切り替えるか、Google AI Studio で利用上限を上げてください。';

  @override
  String get prnFixKey => 'AI設定でキーを確かめてください（無効・期限切れ・制限）。';

  @override
  String get prnFixTimeout =>
      '品目が多いと時間がかかります。注文期間や注文で絞り、2 回に分けて振り分けてください。条件の文を短くするのも効きます。';

  @override
  String get prnFixAiDown => '数分おいてから、もう一度試してください。';

  @override
  String get prnFixBadAnswer => 'もう一度試してください。続くときは品目を分けて振り分けてください。';

  @override
  String get prnFixNoPallets =>
      '箱の情報（入数・サイズ）を足すと見積もりやすくなります。条件が厳しすぎないかも見てください。';

  @override
  String get prnFixSave => '権限と通信を確かめて、もう一度試してください。';

  @override
  String get prnFixNetwork => '通信を確かめて、もう一度試してください。終わるまで画面を閉じないでください。';

  @override
  String get prnFixLost => '品目を分けて振り分けてください。続くときは管理者に実行ログを見せてください。';

  @override
  String get prnFixOther => 'エラーの内容を管理者に伝えてください。';

  @override
  String suaAutoChip(String name) {
    return '$name（新しい仕入先・保存時に自動登録）';
  }

  @override
  String suaAutoText(String name) {
    return '「$name」はまだ仕入先にありません。保存するときに新しい仕入先として自動で登録します（間違っていたら、あとで「仕入先」画面から統合・分離できます）。';
  }

  @override
  String get suaRename => '名前を直す';

  @override
  String get suaNoAuto => '自動で登録しない';

  @override
  String suaLike(String name, String same, String total) {
    return '$name の注文と同じ品番が $same/$total 件 — $name にする';
  }

  @override
  String get suaAutoTip => 'ファイルから自動で登録した仕入先';

  @override
  String suaSimilarTip(String found, String name) {
    return 'ファイルの「$found」は $name に近い名前のため $name にしました';
  }

  @override
  String suaSimilarFileTip(String name) {
    return 'ファイルに仕入先名はありませんが、$name の注文と同じ品番が多いため $name にしました';
  }

  @override
  String suaRegistered(String name) {
    return '仕入先「$name」を自動で登録しました';
  }

  @override
  String get suaNav => '仕入先';

  @override
  String get suaNavHelp => '仕入先の一覧。ファイルから自動で登録した仕入先の確認、統合・分離、元に戻す';

  @override
  String get suaTitle => '仕入先';

  @override
  String get suaReload => '再読み込み';

  @override
  String get suaHelp =>
      'ファイルの名前や中身から見つけた仕入先は自動で登録されます（黄色の枠）。同じ会社が2つに分かれたときは「統合」、別の会社の注文が混ざったときは「分離」。どちらも下の履歴から元に戻せます。';

  @override
  String get suaNoRight => '統合・分離は発注を管理できる人だけが行えます';

  @override
  String get suaSearch => '名前・別名・ファイル名で絞り込む';

  @override
  String get suaShowMerged => '統合済みも表示';

  @override
  String suaAutoCount(String n) {
    return '自動登録 $n 件';
  }

  @override
  String get suaEmpty => '仕入先はまだありません';

  @override
  String get suaHistory => '統合・分離の履歴';

  @override
  String get suaHistoryNone => 'まだ統合・分離はありません';

  @override
  String suaHistMerge(String from, String into) {
    return '「$from」を「$into」に統合';
  }

  @override
  String suaHistSplit(String from, String into, String cases) {
    return '「$from」から「$into」へ分離（注文の案件 $cases）';
  }

  @override
  String suaMoved(String n) {
    return '動かした行 $n';
  }

  @override
  String suaAliasesMoved(String names) {
    return '別名: $names';
  }

  @override
  String suaKept(String n) {
    return '$n 行は移せず元のまま（移し先に同じものがあるため）';
  }

  @override
  String suaUndoneAt(String day) {
    return '$day に元に戻し済み';
  }

  @override
  String get suaUndo => '元に戻す';

  @override
  String suaUndoAsk(String kind) {
    return 'この$kindを元に戻しますか？動かした注文・請求書・仕入値・別名を元の仕入先に戻します。';
  }

  @override
  String get suaKindMerge => '統合';

  @override
  String get suaKindSplit => '分離';

  @override
  String get suaUndone => '元に戻しました';

  @override
  String get suaActions => '統合・分離';

  @override
  String get suaMerge => '統合する';

  @override
  String get suaSplit => '分離する';

  @override
  String get suaAutoBadge => '自動登録';

  @override
  String suaAutoFrom(String found, String file) {
    return '「$found」を $file から登録';
  }

  @override
  String suaMergedBadge(String name) {
    return '$name に統合済み';
  }

  @override
  String suaCounts(String orders, String cases, String bills) {
    return '注文 $orders · 案件 $cases · 請求書 $bills';
  }

  @override
  String get suaAliases => '別名';

  @override
  String suaAlike(String name) {
    return '似た名前: $name';
  }

  @override
  String suaAlikeMerge(String name) {
    return '似た名前: $name — 統合する';
  }

  @override
  String suaMergeTitle(String name) {
    return '「$name」を統合';
  }

  @override
  String get suaMergeTarget => '統合先（残す仕入先）';

  @override
  String suaMergeAsk(String from, String into) {
    return '「$from」の注文・請求書・仕入値などをすべて「$into」に移し、「$from」は「$into」の別名にして使わなくします。あとで履歴から元に戻せます。';
  }

  @override
  String suaMergeDone(String from, String into) {
    return '「$from」を「$into」に統合しました';
  }

  @override
  String suaSplitTitle(String name) {
    return '「$name」から分離';
  }

  @override
  String get suaSplitHelp =>
      '別の会社の注文を選んで、新しい仕入先（または登録済みの仕入先）に移します。その注文だけの請求書・仕入値も一緒に移ります。';

  @override
  String get suaSplitOrders => '移す注文';

  @override
  String get suaSplitAliases => '移す別名';

  @override
  String get suaSplitInto => '移し先';

  @override
  String get suaSplitNew => '新しい仕入先を作る';

  @override
  String get suaSplitName => '新しい仕入先の名前';

  @override
  String suaSplitDone(String n, String name) {
    return '$n 件の注文を「$name」に移しました';
  }

  @override
  String get suaSplitNothing => '移す注文か別名を選んでください';

  @override
  String suaLines(String n) {
    return '$n 行';
  }

  @override
  String suaFoundAs(String name) {
    return 'ファイルでの名前「$name」';
  }

  @override
  String get suaErrLaterFirst => 'あとで行った統合・分離を先に元に戻してください';

  @override
  String get suaErrSameName => '元と同じ名前では分離できません';

  @override
  String get suaErrMerged => 'この仕入先はすでに統合されています';

  @override
  String get vsTitle => '前のステップと比べて:';

  @override
  String vsUp(String n) {
    return '増えた $n';
  }

  @override
  String vsDown(String n) {
    return '減った $n';
  }

  @override
  String vsZero(String n) {
    return '欠品・0 $n';
  }

  @override
  String vsNone(String n) {
    return '回答なし $n';
  }

  @override
  String vsUpTip(String before, String now) {
    return '前のステップ $before → $now（増えた）';
  }

  @override
  String vsDownTip(String before, String now) {
    return '前のステップ $before → $now（減った）';
  }

  @override
  String vsZeroTip(String before) {
    return '前のステップ $before → 0・なし（欠品）';
  }

  @override
  String vsNoneTip(String before) {
    return '前のステップ $before → ファイルに回答なし';
  }

  @override
  String get bvdTitle => '納品と請求の照合';

  @override
  String bvdClear(String value) {
    return '請求の品はすべて納品済みです。未納の品は請求されていません（納品済みの分 ¥$value・税抜）';
  }

  @override
  String bvdClearAlso(String value) {
    return '請求書兼納品明細として、この請求の品を納品として記録します（¥$value・税抜）';
  }

  @override
  String bvdUndelivered(String lines, String qty, String value) {
    return '未納の品の請求：$lines 品 $qty 個・¥$value（税抜）';
  }

  @override
  String bvdOver(String lines) {
    return '注文より多い請求：$lines 品';
  }

  @override
  String bvdPrice(String lines) {
    return '単価が注文と違う：$lines 品';
  }

  @override
  String bvdStray(String lines, String qty) {
    return 'どの注文にもない品の請求：$lines 品 $qty 個';
  }

  @override
  String get bvdPrepaidHelp =>
      '前払いの仕入先は、届く前に全数を請求することがあります。届いたら納品として記録すると、ここが青に変わります。';

  @override
  String get oplButton => '自作のPLを読み込む';

  @override
  String get oplNoColumns =>
      'PLの列（品番またはJANと数量）が見つかりません。Excel（.xlsx）かCSVで、見出しの行を入れてください。';

  @override
  String get oplReplaceTitle => '今の振り分けを置き換えますか？';

  @override
  String oplReplaceBody(String qty) {
    return 'パレットに載っている $qty 個を外し、読み込んだPLのとおりに載せ直します。';
  }

  @override
  String get oplReplace => '置き換える';

  @override
  String get oplResultTitle => '自作のPLを読み込みました';

  @override
  String oplTook(String took, String rows, String qty) {
    return 'パレットに載せた数：$took 個（PLの $rows 行・$qty 個のうち）';
  }

  @override
  String oplTotalOk(String total) {
    return 'PLの合計 $total 個と行の合計が一致しています';
  }

  @override
  String oplTotalOff(String total, String rows) {
    return 'PLの合計 $total 個と行の合計 $rows 個が合いません';
  }

  @override
  String oplBoxes(String boxes, String kg) {
    return '箱 $boxes 個・箱の重さの合計 $kg kg';
  }

  @override
  String get oplNoPallet => 'PLにパレットの列がないため、すべてパレット1に載せました。必要なら下で移してください。';

  @override
  String oplMissing(String n) {
    return '在庫にない品番：$n 行（載せていません）';
  }

  @override
  String oplMany(String n) {
    return 'どの品か決まらない品番：$n 行（似た品番が複数あります）';
  }

  @override
  String oplShort(String n) {
    return '在庫の残りより多い：$n 行（あるだけ載せました）';
  }

  @override
  String oplShortBy(String qty) {
    return '$qty 個たりない';
  }

  @override
  String oplRow(String row) {
    return '$row 行目';
  }

  @override
  String get oplKept => 'ファイルはこの出庫のPLとして保存しました。';

  @override
  String get oplKeptOnSave => 'ファイルは出庫を保存したときに、この出庫のPLとして保存します。';

  @override
  String oplLearnt(String n) {
    return '$n 品の箱（入数・サイズ・重さ）をパッキングAIが覚えました。';
  }

  @override
  String get oplOk => 'OK';

  @override
  String get prnStDraft => '計算で下書きを作る';

  @override
  String get paeEngine => '振り分ける方法（試験中）';

  @override
  String get paeAuto => 'おまかせ';

  @override
  String get paeAutoHint =>
      '計算で下書きを作り、Geminiで手直し。うまく行かなければClaudeで手直し。どちらもだめなら下書きを出します。';

  @override
  String get paeGemini => 'Gemini';

  @override
  String get paeClaude => 'Claude';

  @override
  String get paeDraft => '計算のみ';

  @override
  String get paeDraftHint => 'AIを使わず、識別コード・重さ・高さから計算で振り分けます（数秒）。';

  @override
  String get paeSourceDraft => '計算での振り分け（下書き）';

  @override
  String get paeSourceGemini => '下書きをGeminiが手直し';

  @override
  String get paeSourceClaude => '下書きをClaudeが手直し';

  @override
  String paeTriedOk(String ai, String secs, String moves) {
    return '$ai: $secs秒・移動 $moves 件';
  }

  @override
  String paeTriedNg(String ai, String why) {
    return '$ai: 使えませんでした（$why）';
  }

  @override
  String paeMade(String source) {
    return '作り方: $source';
  }

  @override
  String get ackTitle => 'Claude のキー（試験中）';

  @override
  String get ackHelp =>
      'パッキングAIで Gemini がうまく行かないとき、Claude で試します（どちらがうまく行くかの試験）。いちばん新しいキーを使います。キーは Anthropic の Console で作り、ここにだけ入れてください。';

  @override
  String get ackAdd => 'Claude のキーを登録';

  @override
  String get ackNone => 'Claude のキーはまだありません（パッキングは Gemini と計算だけで行います）';

  @override
  String get ackInUse => '使用中';

  @override
  String ackDay(String calls, String failed) {
    return 'Claude の24時間: $calls 回（失敗 $failed 回）';
  }

  @override
  String ackRetireAsk(String name) {
    return 'Claude のキー「$name」を使わないようにしますか？';
  }

  @override
  String get ackStop => '使わない';

  @override
  String get ackStopped => '使わないようにしました';

  @override
  String get ackModelHint => 'モデル（空欄なら claude-opus-5-5）';

  @override
  String oplHowTitle(String n) {
    return 'PLファイルが $n 個あります';
  }

  @override
  String get oplHowBody =>
      '1つの出庫にまとめますか？ それともファイルごとに別の出庫にしますか？\n大きな商品などで、1つの発注を2つ以上のパレット・出庫に分けるときは「ファイルごとに出庫」を選んでください。まとめるときは、パレット番号をファイルの順に続けて付けます。';

  @override
  String get oplMerge => '1つの出庫にまとめる';

  @override
  String get oplSplit => 'ファイルごとに出庫';

  @override
  String oplNoteFile(String file) {
    return '自作のPL：$file';
  }

  @override
  String get oplFilesTitle => 'PLファイルを読み込みました';

  @override
  String oplFileTook(String took, String qty) {
    return '$took 個を載せました（PLは $qty 個）';
  }

  @override
  String oplFilePallets(String from, String to) {
    return 'パレット $from〜$to';
  }

  @override
  String oplFileIssues(String missing, String many, String short) {
    return '在庫にない $missing 行・品が決まらない $many 行・残りより多い $short 行';
  }

  @override
  String oplFileOpen(String id) {
    return '出庫 #$id を開く';
  }

  @override
  String get oplFileThis => 'この画面の出庫です。';

  @override
  String get oplFileNone => '載せられる在庫がなかったため、出庫は作っていません。';

  @override
  String oplUnread(String n) {
    return '読めなかったファイル：$n 個（品番またはJANと数量の列がありません）';
  }

  @override
  String oplSplitDone(String n) {
    return '$n 個の出庫（予定）を作りました。それぞれ、その分の在庫を取り置きます。';
  }

  @override
  String get picModeOff => '画像なし';

  @override
  String get picModeOn => '画像あり（試験中）';

  @override
  String get picHelp => '写真を押すと、その商品を行に追加します。品番を入れないときは、写真のある商品を新しい順に出します。';

  @override
  String get picCatHelp => '写真を押すと、そのカタログを開きます。';

  @override
  String get picGalleryNone =>
      '写真のある商品はまだありません。「保管済みのExcelから写真を集める」を押すか、品番で探して写真を追加してください。';

  @override
  String get picNone => '写真なし';

  @override
  String get picOnly => '写真のあるものだけ';

  @override
  String get picOnlyNone => 'この結果に写真のある商品はありません。';

  @override
  String picLookWeb(String n) {
    return '写真をWebで探す（$n）';
  }

  @override
  String picLookDone(String n) {
    return 'Webで$n件の写真が見つかりました';
  }

  @override
  String get picFromDocs => '保管済みのExcelから写真を集める';

  @override
  String picFromDocsAt(String at, String of) {
    return 'Excelを確認中 $at/$of';
  }

  @override
  String picFromDocsDone(String files, String n) {
    return 'Excel $files件を確認し、$n件の写真を登録しました';
  }

  @override
  String picFromDocsFailed(String n) {
    return '開けなかったExcelが$n件あります';
  }

  @override
  String picFromFile(String n) {
    return 'Excelの写真$n件を商品の写真に登録しました';
  }

  @override
  String get picAdd => '写真を追加・差し替え';

  @override
  String get picZoom => '大きく見る';

  @override
  String get picSaved => '写真を登録しました';

  @override
  String get picNotKept => '写真を登録できませんでした（JANが正しいか、画像が2MB以下かを確認してください）';

  @override
  String get picSrcWeb => 'Webの写真';

  @override
  String get picSrcFile => 'Excelの写真';

  @override
  String get picSrcHand => '手で登録';

  @override
  String get picSrcProduct => '商品マスタの写真';

  @override
  String get gdsNav => '商品の樹形図';

  @override
  String get gdsNavHelp => '上位カテゴリー → 種類（Description） → 商品';

  @override
  String get gdsHelp =>
      '商品を押すと、その商品のページ（写真・箱・注文・カタログ）へ行きます。種類の英語名は、PL とインボイスの Description of Goods に入ります。';

  @override
  String get gdsSearch => '品番・JAN・商品名・Description で絞り込む';

  @override
  String get gdsOpenAll => 'すべて開く';

  @override
  String get gdsCloseAll => 'すべて閉じる';

  @override
  String get gdsPast => '過去の PL だけの商品も出す';

  @override
  String get gdsExcel => 'Excel に出す';

  @override
  String get gdsUnknown => '種類が分からない商品（Description なし）';

  @override
  String gdsCount(String n) {
    return '$n 品';
  }

  @override
  String get gdsNone => '当てはまる商品がありません。';

  @override
  String get gdsBack => '樹形図へ戻る';

  @override
  String get gdsNotFound => 'この商品は見つかりません。';

  @override
  String get gdsDescription => 'Description（英語の一般名称）';

  @override
  String get gdsNoDescription => 'まだありません';

  @override
  String get gdsHowHand => '人が決めた';

  @override
  String get gdsHowPl => '過去の PL から';

  @override
  String get gdsHowAi => 'AI が付けた';

  @override
  String get gdsHowName => '商品名の言葉から';

  @override
  String get gdsHowFamily => '同じシリーズから';

  @override
  String get gdsFix => '種類を直す';

  @override
  String get gdsFixTitle => 'この商品の種類（Description）';

  @override
  String get gdsFixHelp => '決めた内容は次の注文にも使います。この品番の注文明細の Description も直します。';

  @override
  String get gdsPick => '種類を選ぶ';

  @override
  String get gdsNew => '新しい種類を作る';

  @override
  String get gdsNameEn => '英語名（Description）';

  @override
  String get gdsNameJa => '日本語名';

  @override
  String get gdsPath => '上位カテゴリー（上から順に > で区切る）';

  @override
  String get gdsPathHint => '文房具 > 筆記具';

  @override
  String get gdsKindTitle => '種類を直す（まとめて）';

  @override
  String get gdsKindHelp => '英語名を変えると、この種類の注文明細の Description もまとめて変わります。';

  @override
  String get gdsSaved => '直しました';

  @override
  String get gdsCarton => '外箱';

  @override
  String gdsCartonPcs(String n) {
    return '1箱 $n 個';
  }

  @override
  String get gdsWeight => '重さ・大きさ（1個）';

  @override
  String get gdsUnknownValue => '分かっていません';

  @override
  String get gdsOrders => 'この商品の注文';

  @override
  String get gdsNoOrders => 'システムの注文にはまだありません（過去の PL で見つけた商品です）。';

  @override
  String get gdsCatalogs => '載っているカタログ';

  @override
  String gdsPlSeen(String n) {
    return '過去の PL で $n 回';
  }

  @override
  String get gdsSame => '同じ種類の商品を樹形図で見る';

  @override
  String get gdsCategory => '上位カテゴリー';

  @override
  String dscMissing(String n) {
    return 'Description（英語の一般名称）が無い商品が $n 行あります';
  }

  @override
  String dscFilling(String n) {
    return 'Description の無い $n 行に、AI で英語名を付けています…';
  }

  @override
  String get paiExcel => 'Excel で確認';

  @override
  String get paiOffice => 'ONLYOFFICE で確認';

  @override
  String get paiCheckNote =>
      '確認用のファイルです。開いても出庫の予定は保存されません。「自社書式」のシートは、過去の PL と同じ箱番号ごとの並びです。';

  @override
  String get paiCheckFile => 'PL確認用';

  @override
  String get hplSheet => '箱ごと（自社書式）';

  @override
  String get hplTodoSheet => '確認すること';

  @override
  String get hplMixed => '端数の詰め合わせ';

  @override
  String get hplPart => '端数';

  @override
  String get hplNoPcs => '入数が不明（箱数は未計算）';

  @override
  String get hplFamily => '箱は同じシリーズから';

  @override
  String get hplEstimate => '箱は AI の見積もり';

  @override
  String get hplBox => '箱番号';

  @override
  String get hplBoxes => '箱量';

  @override
  String get hplName => '品名';

  @override
  String get hplVolume => '容積（m³）';

  @override
  String get hplWeight => '重量（kg）';

  @override
  String get hplNameJa => '商品名';

  @override
  String get hplNote => '備考';

  @override
  String get hplTodoWhat => '何を';

  @override
  String get hplTodoWhere => 'どの商品';

  @override
  String get hplTodoFix => 'どう直すか';

  @override
  String get hplTodoDesc => 'Description が無い';

  @override
  String get hplTodoDescFix => '「商品の樹形図」で種類を決める、または「英語名を付ける」を押す';

  @override
  String get hplTodoPcs => '入数・箱サイズが不明';

  @override
  String get hplTodoPcsFix => '「外箱」で 1箱の個数・サイズ・重さを入れる';

  @override
  String get hplTodoWeight => '重さが不明';

  @override
  String get hplTodoWeightFix => '「重さを探す」を押す、または 1箱の重さを「外箱」に入れる';

  @override
  String get hplTodoOk => '確認することはありません';

  @override
  String get plkLearn => '完了した PL をまとめて学習';

  @override
  String get plkLearnHelp =>
      '出荷が終わった PL（Excel）を何枚でも選べます。1箱の入数・サイズ・重さ、Description、箱の並べ方を覚えて、次の提案に使います。';

  @override
  String plkBusy(String n, String total) {
    return '読み取り中… $n / $total';
  }

  @override
  String plkDone(String files) {
    return '$files 枚の PL を学習しました';
  }

  @override
  String plkDoneBody(String cartons, String names) {
    return '外箱 $cartons 品番・Description $names 品番';
  }

  @override
  String plkBad(String files) {
    return '読めなかったファイル（品番と数量の見出しが見つからない）: $files';
  }

  @override
  String plkNoPallet(String n) {
    return 'パレットの記載なし・$n 箱';
  }

  @override
  String get etButton => '輸出の書類一式（注文・請求書との対応表）';

  @override
  String get etPeriodButton => '還付用の一覧（期間）';

  @override
  String get etPeriodPick => '課税期間を選ぶ';

  @override
  String get etPeriodDone => '還付用の一覧を作りました';

  @override
  String etPeriod(String from, String to) {
    return '期間 $from 〜 $to';
  }

  @override
  String get etSheetExport => '輸出の概要';

  @override
  String get etSheetTrace => '対応表';

  @override
  String get etSheetByOrder => '注文ごと';

  @override
  String get etSheetBySupplier => '仕入先ごと';

  @override
  String get etSheetExports => '輸出の一覧';

  @override
  String get etSheetByCustomer => '輸出先ごとの合計';

  @override
  String get etSheetPurchases => '仕入の一覧';

  @override
  String get etSheetPurchasesBy => '仕入先ごとの合計';

  @override
  String get etColValue => '内容';

  @override
  String get etShipNo => '出庫番号';

  @override
  String get etInvNo => 'インボイス番号';

  @override
  String get etShippedOn => '出荷日';

  @override
  String get etConsignee => '輸出先';

  @override
  String get etOrders => '入っている注文';

  @override
  String get etInvTotal => 'インボイスの合計（円）';

  @override
  String get etPermitTotal => '輸出許可通知書の金額（円）';

  @override
  String get etCost => '仕入の合計（税抜・円）';

  @override
  String get etNotKnown => '不明（ファイル名に金額がない、またはファイルがない）';

  @override
  String get etPermitLow => '輸出許可通知書の金額が仕入の合計より低いです。理由を説明できる資料を残してください';

  @override
  String get etPermitDiffers => '輸出許可通知書の金額がインボイスの合計と違う';

  @override
  String get etTotal => '合計';

  @override
  String get etNone => 'なし';

  @override
  String get etColDescription => 'Description';

  @override
  String get etColCode => '品番';

  @override
  String get etColName => '商品名';

  @override
  String get etColQty => '出荷数';

  @override
  String get etColOrder => '注文番号';

  @override
  String get etColCase => '案件番号';

  @override
  String get etColSupplier => '仕入先';

  @override
  String get etColBill => '仕入先の請求書番号';

  @override
  String get etColBillDay => '請求日';

  @override
  String get etColPaidDay => '支払日';

  @override
  String get etColPrice => '仕入単価（税抜）';

  @override
  String get etColAmount => '仕入金額（税抜）';

  @override
  String get etColAmountTax => '請求額（税込）';

  @override
  String get etColLines => '行数';

  @override
  String get etColCount => '件数';

  @override
  String get etColRegNo => '登録番号（T＋13桁）';

  @override
  String get etColFile => '請求書のファイル';

  @override
  String get etNoOrigin => '元の注文が見つからない商品';

  @override
  String get etNoRegNo => '仕入先の登録番号（請求書で確かめる）';

  @override
  String get etNoDay => '請求日が入っていない（期間に入るか確かめる）';

  @override
  String get etNoAmount => '請求額が入っていない';

  @override
  String get etAbout1 =>
      '1回の輸出の書類（インボイス・PL・輸出許可通知書・B/L）と、その中に入っている全部の注文の仕入の書類をまとめたものです。';

  @override
  String get etAbout2 =>
      '「対応表」の請求書番号は、その案件に登録された請求書です。案件に請求書が2枚以上あるときは並べて書いています。';

  @override
  String get etAbout3 =>
      '消費税の還付は、注文ごとではなく課税期間ごとに申告します。仕入の一覧は、まだ輸出していない商品の分も含みます。';

  @override
  String get etAbout4 =>
      '仕入の一覧は請求日で期間を分けています。控除の時期は原則として商品を受け取った日なので、期間の境目の請求書は納品日を確かめてください。';

  @override
  String get etAbout5 => 'このシステムに登録した請求書と出庫だけが入ります。運賃・家賃・通関手数料などの経費は入っていません。';

  @override
  String get etAlsoOrders =>
      'この輸出にはほかの注文の商品も入っています（インボイスの金額は全体の合計）。注文ごとの内訳は出庫の「輸出の書類一式」で確認できます';

  @override
  String get suaRegNo => '登録番号を入れる';

  @override
  String get suaRegNoLabel => '登録番号（T＋13桁）';

  @override
  String get suaRegNoHelp => '仕入先の請求書に書いてあります。空にすると消えます';

  @override
  String get suaRegNoWrong => '数字が13桁ではありません';

  @override
  String suaRegNoShow(String no) {
    return '登録番号 $no';
  }

  @override
  String get inpButton => 'インボイス単価を直す';

  @override
  String inpButtonN(String n) {
    return 'インボイス単価を直す（$n 品 変更済み）';
  }

  @override
  String get inpTitle => 'インボイス単価';

  @override
  String get inpAbout => '空欄は仕入原価と同じ単価です。ここで直しても仕入の単価は変わりません。';

  @override
  String get inpSearch => '品名・品番・JAN・仕入の案件で絞り込む';

  @override
  String get inpAll => 'すべて';

  @override
  String get inpNoName => '英語名なし';

  @override
  String inpTargetShown(String n) {
    return '一括の対象: 表示中の $n 品';
  }

  @override
  String inpTargetPicked(String n) {
    return '一括の対象: 選んだ $n 品';
  }

  @override
  String get inpPrice => '単価';

  @override
  String get inpSetPrice => 'この単価にする';

  @override
  String get inpRate => '倍率';

  @override
  String get inpSetRate => '仕入原価 × 倍率';

  @override
  String get inpReset => '仕入原価に戻す';

  @override
  String get inpPaste => 'Excel から貼り付け';

  @override
  String get inpPasteAbout => 'Excel の「品番（または JAN）」と「単価」の列をコピーして貼り付けてください。';

  @override
  String get inpPasteOk => '単価を入れる';

  @override
  String inpPasted(String n) {
    return '$n 品に単価を入れました';
  }

  @override
  String inpNotFound(String t) {
    return '見つからない・読めない行: $t';
  }

  @override
  String inpNoCost(String n) {
    return '$n 品は仕入原価がわからないので、そのままです';
  }

  @override
  String get inpUndo => '1つ前に戻す';

  @override
  String inpCost(String p) {
    return '仕入原価 $p';
  }

  @override
  String inpAmount(String p) {
    return '金額 $p';
  }

  @override
  String get inpWrong => '数字を確認';

  @override
  String inpTotals(String inv, String cost) {
    return 'インボイス合計 $inv 円 ／ 仕入原価の合計 $cost 円';
  }

  @override
  String inpBelow(String n) {
    return '仕入原価より安い商品が $n 品あります。理由を説明できる資料を残してください';
  }

  @override
  String get inpRemake => 'インボイス単価を保存しました。インボイスはもう一度作ってください';

  @override
  String get etColInvPrice => 'インボイス単価';

  @override
  String get etColInvAmount => 'インボイス金額';

  @override
  String get mnMakePl => 'PLを作る・確認';

  @override
  String get mnMakeInv => 'INVを作る・確認';

  @override
  String get mnAddPapers => '届いた書類を入れる';

  @override
  String get mnReadFile => 'ファイルを読む';

  @override
  String get mnFromPc => 'このパソコンのファイルから';

  @override
  String get mnMore => 'ほかの操作';

  @override
  String get mfTrialGroup => '試験版';

  @override
  String get mfNav => 'お金の流れ';

  @override
  String get mfNavHelp => '振込がどの請求書・どの注文の分かを1つの表で見る（試験版）';

  @override
  String get mfTrial => '試験版です。今までの「請求書（仕入先）」「支払待ち」もそのまま使えます。どちらで記録しても同じデータです。';

  @override
  String get mfAdd => '振込を入れる';

  @override
  String get mfAddDrop => 'ここに振込控えを置く';

  @override
  String get mfAll => 'すべて';

  @override
  String mfLook(String n) {
    return '要確認 $n';
  }

  @override
  String mfUnpaid(String n) {
    return '未払い $n';
  }

  @override
  String mfUnpaidTotal(String amount) {
    return '未払い合計 ¥$amount';
  }

  @override
  String get mfAnySupplier => '仕入先すべて';

  @override
  String get mfSearch => '金額・番号・仕入先・ファイル名';

  @override
  String get mfColTransfer => '振込';

  @override
  String get mfColBill => '請求書';

  @override
  String get mfColOrder => '注文';

  @override
  String get mfColState => '状態';

  @override
  String get mfNotPaid => 'まだ払っていない';

  @override
  String get mfNoSlip => '支払済み（振込の記録なし）';

  @override
  String mfLeft(String amount) {
    return '請求書が決まっていない残り ¥$amount';
  }

  @override
  String get mfNoBill => 'どの請求書の分かまだ決まっていません';

  @override
  String mfPart(String part) {
    return 'このうち ¥$part';
  }

  @override
  String mfTogether(String n) {
    return '$n件の請求書をまとめて支払い';
  }

  @override
  String get mfOverPaid => '払いすぎ';

  @override
  String get mfLate => '期日を過ぎた';

  @override
  String get mfTaxOff => '明細と金額が合わない';

  @override
  String mfStray(String n) {
    return '注文にない商品 $n点';
  }

  @override
  String get mfNoAmount => '金額が未入力';

  @override
  String mfRest(String amount) {
    return '未払い ¥$amount';
  }

  @override
  String mfShort(String n) {
    return '請求済みで未納 $n点';
  }

  @override
  String mfUnsure(String n) {
    return '注文は目星 $n点';
  }

  @override
  String get mfNoOrder => '注文につながっていない';

  @override
  String get mfFine => '一致';

  @override
  String get mfNothing => '当てはまるものはありません';

  @override
  String get mfRechoose => '請求書を選び直す';

  @override
  String get mfSlip => '振込控えを保存';

  @override
  String get mfVoid => 'この振込の記録を取り消す';

  @override
  String mfVoidAsk(String amount) {
    return '¥$amount の振込の記録を取り消し、請求書を未払いに戻しますか？';
  }

  @override
  String get mfVoided => '振込の記録を取り消しました';

  @override
  String get mfPick => '振込控えを選ぶ（任意）';

  @override
  String get mfAmount => '振り込んだ金額';

  @override
  String get mfDay => '振込日';

  @override
  String get mfWhich => 'どの請求書の支払いですか？';

  @override
  String get mfOneFit => '金額がぴったり合う請求書が見つかりました';

  @override
  String mfManyFits(String n) {
    return '候補が複数あります（$n通り）。合っているものを選んでください';
  }

  @override
  String mfFitsShown(String n) {
    return '近い順に$n通りだけ表示しています';
  }

  @override
  String get mfNoFit => 'ぴったり合う組み合わせはありません。下から選ぶか、請求書なしで残せます';

  @override
  String mfByHand(String n) {
    return '自分で選ぶ（未払い $n件）';
  }

  @override
  String mfOrdersOf(String orders) {
    return '注文 $orders';
  }

  @override
  String mfSpread(String bill, String amount) {
    return '$bill に ¥$amount';
  }

  @override
  String get mfRecord => 'この内容で記録';

  @override
  String get mfKeepNoBill => '請求書なしで残す';

  @override
  String mfRecorded(String amount) {
    return '振込 ¥$amount を記録しました';
  }

  @override
  String get mfTwiceAsk => '同じ日・同じ金額の振込がもう記録されています。別の振込として記録しますか？';

  @override
  String get mfTwiceYes => '別の振込として記録';

  @override
  String get mfTwiceNote => '同じ日・同じ金額の振込が記録済みです';

  @override
  String get mfRefund => 'ファイル名では返金のようです。振込ではなく返金なら、ここでは記録しないでください';

  @override
  String get mfErrTooMuch => '請求書に入れた合計が、振り込んだ金額を超えています';

  @override
  String get mfErrGone => 'この振込の記録は取り消されています';

  @override
  String get mfErrAmountDay => '金額と振込日を入れてください';

  @override
  String get ibxNav => '書類を入れる';

  @override
  String get ibxNavHelp => '注文・回答・納品・請求・振込・輸出の書類を、種類を気にせずまとめて入れる（試験版）';

  @override
  String get ibxTrial =>
      '試験版です。今までの入れ方もそのまま使えます。ここではファイル名と中の文字から行き先の候補を出すだけで、保存は次の画面で確認してからです。';

  @override
  String get ibxDrop => 'ここにファイルを置く（いくつでも）';

  @override
  String get ibxPick => 'ファイルを選ぶ';

  @override
  String get ibxKinds => '注文・回答・納品書・請求書・振込控え・PL・INV・輸出許可・B/L';

  @override
  String get ibxKind => '書類の種類';

  @override
  String get ibxOrder => '注文';

  @override
  String get ibxAnswer => '仕入先の回答';

  @override
  String get ibxReply => '最終案（こちらの返信）';

  @override
  String get ibxConfirm => '正式発注';

  @override
  String get ibxDelivery => '納品書・納品明細';

  @override
  String get ibxBill => '請求書';

  @override
  String get ibxTransfer => '振込控え';

  @override
  String get ibxPl => 'パッキングリスト';

  @override
  String get ibxInv => 'インボイス';

  @override
  String get ibxPermit => '輸出許可通知書';

  @override
  String get ibxBl => 'B/L・AWB';

  @override
  String get ibxSupplier => '仕入先';

  @override
  String get ibxCase => 'どの注文の分か';

  @override
  String get ibxShipment => 'どの出庫の分か';

  @override
  String get ibxGuess => '目星です。合っているか確かめてください';

  @override
  String get ibxNoKind => '種類が分かりません。選んでください';

  @override
  String get ibxNoCase => '当てはまる注文が見つかりません';

  @override
  String get ibxNoShipment => '出庫がまだありません';

  @override
  String get ibxGoRead => '読み取って確認';

  @override
  String get ibxGoPay => '請求書と合わせる';

  @override
  String get ibxGoKeep => '出庫に入れる';

  @override
  String get ibxSorting => '種類を調べています';

  @override
  String get ibxDone => '記録しました';

  @override
  String get ibxOpen => '開く';

  @override
  String get ibxRemove => 'この一覧から外す';

  @override
  String get ibxClearDone => '済んだものを外す';

  @override
  String ibxLeft(String n) {
    return '残り $n件';
  }

  @override
  String get mfChoose => '請求書を選ぶ';

  @override
  String get mnRegister => '登録する';

  @override
  String get mnSelect => 'まとめて選ぶ';

  @override
  String get mnUseFor => '使い道を変える';

  @override
  String get mnAudience => '社外用・社内用';

  @override
  String get odtTodo => 'やること';

  @override
  String odtProducts(String n) {
    return '商品 $n';
  }

  @override
  String get odtSuppliers => '仕入先・注文の内容';

  @override
  String get odtShip => '出庫・書類';

  @override
  String get odtFixRow => '直す行を選ぶ';

  @override
  String get bmTitle => '請求書の照合';

  @override
  String get bmHelp => '正式発注・納品と並べています。読み間違いは、請求数と単価をここで直せます。';

  @override
  String get bmWait => '請求書のファイルを選ぶと、ここで正式発注・納品と比べます。';

  @override
  String get bmColOrdered => '正式発注';

  @override
  String get bmColCame => '納品';

  @override
  String get bmColBilled => '請求数';

  @override
  String get bmColAmount => '金額';

  @override
  String get bmColResult => '結果';

  @override
  String get bmMatch => '一致';

  @override
  String bmNotCome(String n) {
    return '届いていない $n 個も請求';
  }

  @override
  String get bmEarly => '納品前の請求';

  @override
  String bmOver(String n) {
    return '正式発注より $n 個多い';
  }

  @override
  String bmPrice(String p) {
    return '注文の単価は $p';
  }

  @override
  String bmLess(String n) {
    return '届いた数より $n 個少ない';
  }

  @override
  String get bmStray => '注文にない商品';

  @override
  String get bmMixed => '同じ商品に単価が2つ';

  @override
  String bmOthers(String n) {
    return 'ほかの請求書で $n';
  }

  @override
  String bmSumRed(String n) {
    return '確かめるところが $n 件あります。支払う前に仕入先に確認してください。';
  }

  @override
  String get bmSumEarly => 'まだ納品の記録がありません。納品を記録すると、届いた数とも比べます。';

  @override
  String get bmSumLess => '届いたのに請求されていない分があります（別の請求書で来ることがあります）。';

  @override
  String get bmSumOk => '請求書は正式発注・納品と合っています。';

  @override
  String get bmSumAmount => '請求金額と明細の合計が合いません。どちらかの読み間違いか、請求の間違いです。';

  @override
  String bmCountAs(String x) {
    return '「$x」として数える';
  }

  @override
  String get bmTakeOff => '読み間違い：この行を外す';

  @override
  String bmExcept(String v) {
    return '運賃・繰越 $v を除いて比べています';
  }

  @override
  String bmCaseRed(String n) {
    return '請求書と納品が合わないところが $n 件あります（請求書・支払で確認）';
  }

  @override
  String get hintOrdered =>
      '正式発注書を仕入先へ送り、納品書（パッキングリスト）が来たら納品を記録します。請求書が先に届いたら「ほかの段階を記録・直す」から記録できます';

  @override
  String get unSetTitle => '未納の確認';

  @override
  String get unSearchHint => '品番・JAN・商品名・仕入先・注文番号で探す';

  @override
  String get unFOpen => 'まだ届いていない';

  @override
  String get unFPast => '目安日を過ぎた';

  @override
  String get unFLater => 'あとから届いた';

  @override
  String get unFCancelled => 'キャンセルした';

  @override
  String get unFAll => 'すべて';

  @override
  String get unFDone => '届いた';

  @override
  String get unFStopped => '届かないまま終了';

  @override
  String get unROpen =>
      '納品の数が、正式発注の数（確定）より少ない商品です。1つも届いていない商品も、一部だけ届いた商品も出ます。完了した注文は出ません。';

  @override
  String unRPast(String days) {
    return 'まだ届いていない商品のうち、注文日から $days 日を過ぎた商品です。仕入先に確認してください。';
  }

  @override
  String get unRLater => '1回目の納品では足りず、2回目以降で全部そろった商品です。';

  @override
  String get unRCancelled => '届かなかった数をキャンセルした商品です。';

  @override
  String get unRAll => '注文が決まった商品をすべて出します。届いたかどうかは、左の状態と納品日で確かめてください。';

  @override
  String unLineCame(String date, String qty) {
    return '$date に $qty';
  }

  @override
  String get unLineNever => '納品の記録なし';

  @override
  String unElsewhere(String n) {
    return 'ほかの状態には $n 件あります';
  }

  @override
  String get unShowAll => 'すべてから見る';

  @override
  String unFirst(String n) {
    return 'はじめの $n 件を出しています。品番などで絞ってください。';
  }

  @override
  String get unOpenOrder => '注文を開く';

  @override
  String get unFindHere => '届いたか確認する';

  @override
  String unDoneLeft(String n) {
    return 'まだ届いていない商品が $n 品目あります（次の入荷日は未定）。残りが届いたら、同じ「納品」でもう一度記録します。';
  }

  @override
  String get unFPart => '一部だけ届いた';

  @override
  String fdWhen(String at) {
    return '日時・メモ $at';
  }

  @override
  String get fdHelp => '使い方';

  @override
  String get fdFile => '読んだファイル';

  @override
  String get fdMail => 'メールの内容';

  @override
  String get fdDays => '入っている注文';

  @override
  String fdCheck(String n) {
    return '要確認 $n';
  }

  @override
  String get fdOrderOk => '発注と同じ';

  @override
  String fdOrderOff(String n) {
    return '発注と違う $n';
  }

  @override
  String get fdWrongFile => '別の注文のファイルかもしれません';

  @override
  String get fdProposal => '最終案のまとめ';

  @override
  String fdPlan(String n) {
    return 'まだ届いていない $n';
  }

  @override
  String get fdPlanAll => '全部届いた';

  @override
  String get fdNoSupplier => '仕入先を選ぶ';

  @override
  String get fdNoWarehouse => '倉庫を選ぶ';

  @override
  String get fdSheet => '発注書';

  @override
  String fdNoName(String n) {
    return '商品名なし $n';
  }

  @override
  String get fdAi => 'AI の設定';

  @override
  String get fdFlow => '進み方';

  @override
  String get fdBill => '請求書の情報';

  @override
  String get fdReadBill => '請求書を選んで読む';

  @override
  String get fdPayNot => '支払（まだ）';

  @override
  String fdPaid(String date) {
    return '支払 $date';
  }

  @override
  String get fdResult => '照合の結果';

  @override
  String get fdMany => '複数の注文の請求書なら';

  @override
  String fdItems(String n, String qty) {
    return '$n 品目・残り $qty';
  }

  @override
  String fdItemsOnly(String n) {
    return '$n 品目';
  }

  @override
  String get unColCame => '届いた日と数';

  @override
  String get unColLeft => '残り';

  @override
  String get hoOwed => '未納の案件';

  @override
  String hoOwedTitle(String n) {
    return '未納の案件 $n 件（まだ届いていない商品）';
  }

  @override
  String hoOwedPast(String n) {
    return '目安日を過ぎた $n 件';
  }

  @override
  String get hoOwedNone => '未納の案件はありません';

  @override
  String get hoOwedAll => 'すべて見る';

  @override
  String hoOwedMore(String n) {
    return 'ほか $n 品目';
  }

  @override
  String hoOwedCases(String n) {
    return 'ほか $n 件を見る';
  }

  @override
  String get pzSizes => 'パレットのサイズ';

  @override
  String get pzSizesHelp =>
      '左の丸を付けたサイズが、いつも使うサイズです。新しいパレットとAIの振り分けに使います。ほかのサイズは、出庫の画面のサイズ欄で選べます。';

  @override
  String get pzDefault => 'いつも使うサイズにする';

  @override
  String get pzName => '名前（任意）';

  @override
  String get pzLength => '縦 mm';

  @override
  String get pzWidth => '横 mm';

  @override
  String get pzKg => '重さ kg';

  @override
  String get pzAdd => 'サイズを追加';

  @override
  String get pzRemove => '外す';

  @override
  String get pzBad => '縦と横は 300〜3000 mm で入れてください';

  @override
  String get pzPick => '登録したサイズから選ぶ';

  @override
  String pzWithHeight(String s) {
    return '$s（高さは計算の見積もり）';
  }

  @override
  String get pzNone => 'サイズなし';

  @override
  String get pzRegister => 'サイズを登録・変更';

  @override
  String pzLoad(String n, String kg, String base) {
    return '荷物 約$n箱 $kg kg ＋ パレット・ラップ $base kg';
  }

  @override
  String pzLineEst(String n, String kg) {
    return '1個の重さは未登録 · 約$n箱 $kg kg（箱からの見積もり）';
  }

  @override
  String get ctTitle => '段ボールの種類';

  @override
  String get ctHelp =>
      'よく使う段ボールを登録すると、「箱の情報」で選ぶだけでサイズと重さが入ります。登録しなくても使えます。重さが空欄なら、サイズから見積もります。';

  @override
  String get ctName => '名前';

  @override
  String get ctSize => '縦×横×高さ（cm）';

  @override
  String get ctTare => '重さ kg';

  @override
  String get ctAdd => '種類を追加';

  @override
  String get ctNeedName => '名前と縦・横・高さを入れてください';

  @override
  String get ctPick => '登録した段ボールから選ぶ';

  @override
  String get ctSaved => '段ボールの種類を保存しました';

  @override
  String get psTitle => 'パレット・段ボール';

  @override
  String psNow(String s) {
    return 'いつも使うパレット: $s';
  }

  @override
  String psOthers(String s) {
    return 'ほかに登録したサイズ: $s';
  }

  @override
  String psCartons(String n) {
    return '登録した段ボール: $n 種類';
  }

  @override
  String get psPallet => 'パレットの設定';

  @override
  String get frTitle => '総重量（パレットを除く）';

  @override
  String frGross(String kg) {
    return 'パレット込み $kg kg';
  }

  @override
  String frVol(String m, String air, String sea) {
    return '容積 $m m³（容積重量の目安: 航空便 $air kg・船便 $sea kg）';
  }

  @override
  String frGuess(String n) {
    return '1個の重さが未登録の商品 $n 件は、箱の情報からの見積もりです';
  }

  @override
  String frUnknown(String n) {
    return '重さも箱も分からない商品 $n 件は、1箱5kgの仮の値です';
  }

  @override
  String frList(String kg) {
    return '総重量 $kg kg';
  }

  @override
  String pzTyped(String kg) {
    return '手で入れた重さ（計算では $kg kg）';
  }

  @override
  String get pzRecalc => '計算の重さに戻す';

  @override
  String cbyFrom(String supplier, String n) {
    return '$supplierの過去のPL（$n箱）';
  }

  @override
  String get cbyNoSupplier => '仕入先不明';

  @override
  String cbyPcs(String n) {
    return '$n個';
  }

  @override
  String cbyCartons(String n) {
    return '$n箱';
  }

  @override
  String cbyDiffer(String list) {
    return '仕入先で箱が違う: $list';
  }

  @override
  String get cbyTitle => '仕入先ごとの箱';

  @override
  String get hplNoSize => '箱のサイズが不明（容積は似た品番か標準の箱からの見積もり）';

  @override
  String get hplTodoSize => '箱のサイズが不明';

  @override
  String get hplTodoSizeFix => '箱の縦・横・高さを測り、「外箱」に入れる（容積は今、似た品番か標準の箱からの見積もり）';

  @override
  String get hplTodoInk => '水性・油性が未確認';

  @override
  String get hplTodoInkFix => '「PLを作る・確認」の「水性・油性を確認」で選ぶ';

  @override
  String get inkWater => '水性';

  @override
  String get inkOil => '油性';

  @override
  String get inkOther => 'その他（アルコールなど）';

  @override
  String get inkUnknown => '未確認';

  @override
  String get inkHowHand => '手で入力';

  @override
  String get inkHowPl => '過去のPL';

  @override
  String get inkHowName => '商品名から';

  @override
  String get inkHowFamily => '同じシリーズから';

  @override
  String get inkTitle => '水性・油性を確認';

  @override
  String get inkBody =>
      '日本の輸出統計では、油性ボールペンとその他のボールペンの番号が分かれています。ゲルインクは水性を選んでください。選んだ内容は商品ごとに保存され、次からは自動で入ります。';

  @override
  String get inkNone => 'ペン・マーカー・替芯はありません';

  @override
  String inkMissingN(String n) {
    return '水性・油性が未確認のペンが $n 商品あります';
  }

  @override
  String get inkMenu => '水性・油性を確認';

  @override
  String inkMenuN(String n) {
    return '水性・油性を確認（未確認 $n）';
  }

  @override
  String shcNoPcs(String n) {
    return '1箱の個数が分からず、箱数を数えられない商品が $n 件あります';
  }

  @override
  String shcNoSize(String n) {
    return '箱のサイズが分からない商品が $n 件あります（容積は似た品番か標準の箱からの見積もり）';
  }

  @override
  String mvPicked(String n) {
    return '$n 商品を選択中';
  }

  @override
  String get mvMove => 'パレットをまとめて変更';

  @override
  String get mvNew => '新しいパレット';

  @override
  String get mvClear => '選択を外す';

  @override
  String get mvAll => 'このパレットの商品をすべて選ぶ';

  @override
  String mvDone(String n, String p) {
    return '$n 商品をパレット $p に移しました';
  }

  @override
  String frCartons(String n) {
    return '$n 箱';
  }

  @override
  String get frAbout => '約';

  @override
  String get inkRow => '水性・油性';

  @override
  String sfStock(String n) {
    return '在庫から積む（残り $n 商品）';
  }

  @override
  String get sfStockNone => '在庫（全部積みました）';

  @override
  String get sfAi => 'パッキング担当（AI）';

  @override
  String get sfAiBusy => 'AIが振り分け中…';

  @override
  String get sfWeight => '重さ・容積';

  @override
  String sfWeightN(String n) {
    return '重さが不明 $n';
  }

  @override
  String sfPapers(String n) {
    return '注文・書類 $n';
  }

  @override
  String get sfPapersNoPermit => '輸出許可通知書がまだ';

  @override
  String sfSteps(String a, String b) {
    return '進み方 $a/$b';
  }

  @override
  String get cpGoods => '商品で見る';

  @override
  String cpBoxes(String n) {
    return '箱で見る（$n箱）';
  }

  @override
  String get cpNosHint => '箱番号（例 1-9, 12）';

  @override
  String get cpPick => '選ぶ';

  @override
  String get cpNosWrong => 'その箱番号はありません';

  @override
  String cpPicked(String n) {
    return '$n 箱を選択中';
  }

  @override
  String get cpMove => '置くパレットを選ぶ';

  @override
  String cpMoved(String n, String p) {
    return '$n 箱をパレット $p に置きました';
  }

  @override
  String cpSplit(String n, String nos) {
    return '$n箱が2つ以上のパレットに分かれています（箱 $nos）';
  }

  @override
  String get cpAlign => '多いほうのパレットにまとめる';

  @override
  String cpSplitOn(String p) {
    return '$p に分かれています';
  }

  @override
  String cpNoCount(String n) {
    return '入数が不明（約$n箱）';
  }

  @override
  String cpNos(String nos, String n) {
    return '箱 $nos（$n箱）';
  }

  @override
  String cpEach(String n, String q) {
    return '$n箱 × $q';
  }

  @override
  String get cpSheet => '社内用の表（Excel）';

  @override
  String get cpSheetName => 'パレットごとの箱（社内用）';

  @override
  String get cpOnlyUs => '社内用です。PL・INVには入りません。';

  @override
  String get cpEmpty => 'このパレットに箱はありません。箱を選んで、下の「置くパレットを選ぶ」で移します。';

  @override
  String cpKgEach(String kg) {
    return '$kg kg/箱';
  }

  @override
  String get agTitle => 'パッキング担当（AI）に聞く・頼む';

  @override
  String get agHelp =>
      '今のパレットの分け方の理由を聞いたり、移すように頼んだりできます。頼んでも、内容を確かめて「この通りに移す」を押すまでは何も変わりません。';

  @override
  String agMade(String why) {
    return '最初に分けたときの考え方: $why';
  }

  @override
  String get agHint => '例: P5とP7をまとめて';

  @override
  String get agSend => '送る';

  @override
  String get agAskWhy => 'なぜこの分け方？';

  @override
  String get agAskFewer => 'パレットを減らせる？';

  @override
  String get agAskEven => '重さをそろえて';

  @override
  String get agBusy => '考えています… 動かしたあとの高さと重さも確かめるので、1分ほどかかることがあります。';

  @override
  String agFailed(String why) {
    return '答えを受け取れませんでした: $why';
  }

  @override
  String agOffer(String n) {
    return '$n 品目を移す案です（まだ移していません）';
  }

  @override
  String agLoad(String n, String kg, String cm) {
    return '$n箱・${kg}kg・高さ${cm}cm';
  }

  @override
  String get agEmpty => '空';

  @override
  String get agTake => 'この通りに移す';

  @override
  String get agLeave => 'やめる';

  @override
  String get agTaken => '移しました。「予定を保存」で保存されます。';

  @override
  String get agStale => '頼んだあとにパレットの中身が変わったため、この案は使えません。もう一度頼んでください。';

  @override
  String agSkipped(String what) {
    return 'できなかったこと: $what';
  }

  @override
  String agLearnAsk(String text) {
    return '今後も守りますか？「$text」';
  }

  @override
  String get agLearn => '覚えさせる';

  @override
  String get agLearnNo => '今回だけ';

  @override
  String get agLearnt => '覚えました。次の振り分けから使います。';

  @override
  String get agWhy => '理由';

  @override
  String get agWhyAll => 'このパレットにした理由';

  @override
  String agOneClass(String c) {
    return '識別コード $c の商品だけにしています（違うコードは別のパレットにする決まり）';
  }

  @override
  String get agNoClass => '識別コードのない商品だけを集めています';

  @override
  String agMixed(String c) {
    return '識別コードが混ざっています: $c';
  }

  @override
  String agMaker(String m) {
    return '1つのメーカーだけです: $m';
  }

  @override
  String agMakers(String n, String m) {
    return 'メーカー $n 社。重さの割合: $m';
  }

  @override
  String agHeavy(String a, String b) {
    return '重いのは、大きさのわりに重い商品が多いためです（1m³あたり ${a}kg、全体は ${b}kg）';
  }

  @override
  String agLight(String a, String b) {
    return '軽いのは、大きさのわりに軽い商品が多いためです（1m³あたり ${a}kg、全体は ${b}kg）';
  }

  @override
  String agFull(String cm, String max) {
    return '高さ ${cm}cm で上限 ${max}cm に近いため、続きは別のパレットです';
  }

  @override
  String agRoom(String cm) {
    return '高さにあと約 ${cm}cm の余裕があります';
  }

  @override
  String agApart(String no) {
    return '大きさは P$no と一緒でも収まりますが、識別コードが違うので分けています';
  }

  @override
  String agJoins(String no, String cm, String kg) {
    return 'P$no とまとめると1枚に収まる計算です（高さ約${cm}cm・${kg}kg）';
  }

  @override
  String agShared(String n, String nos, String what) {
    return '$n 品目は $nos と分けて載せています: $what';
  }

  @override
  String agMoved(String what, String why) {
    return '$what はAIがここへ移しました: $why';
  }

  @override
  String agAfter(String n, String what) {
    return 'AIの案のあとに載せ替えたもの $n 品目: $what';
  }

  @override
  String get agLessons => '覚えたこと';

  @override
  String get agLessonsHelp =>
      '人が直した所や、頼まれたことから1つずつ増えます。2回同じ直し方をしたもの、または人が「使う」にしたものを、次の振り分けから使います。';

  @override
  String get agNoLessons => 'まだありません。振り分けを直して出庫すると、ここに増えていきます。';

  @override
  String get agCandidate => '候補';

  @override
  String get agActive => '使用中';

  @override
  String get agOff => '使わない';

  @override
  String get agUse => '使う';

  @override
  String get agStop => '使わない';

  @override
  String get agEdit => '文を直す';

  @override
  String get agAdd => '覚えさせる';

  @override
  String get agAddHint => '例: テスト玩具の商品は1枚にまとめる';

  @override
  String agSeen(String n) {
    return '$n回';
  }

  @override
  String agAgainst(String n) {
    return '違う直し方 $n回';
  }

  @override
  String get agFromPerson => '人が教えた';

  @override
  String get agFromChange => '直した所から';

  @override
  String agStats(String n, String p) {
    return '直近 $n 回: AIの案の $p% がそのまま使われました';
  }

  @override
  String agStatsBefore(String p) {
    return '（その前は $p%）';
  }

  @override
  String get agStatsNone => '採用した案がまだないため、成績はまだ出せません';

  @override
  String agStatsHas(String a, String c, String e) {
    return '使っている「覚えたこと」 $a 件・候補 $c 件・事例 $e 件';
  }

  @override
  String get frTitleWith => '総重量（パレット込み）';

  @override
  String frNet(String kg) {
    return 'パレットを除くと $kg kg';
  }

  @override
  String get frWith => 'パレットの重さを含める';

  @override
  String frListWith(String kg) {
    return '総重量 $kg kg（パレット込み）';
  }

  @override
  String frWhere(String p, String w) {
    return 'パレット1枚 $p kg ＋ ラップ $w kg（変更はここ、またはシステム設定 → パレット・段ボール）';
  }

  @override
  String get s3Open => '3Dで動かす';

  @override
  String get s3NoTab => '3Dの画面を開けませんでした。ブラウザ版で、ポップアップを許可してください。';

  @override
  String get s3Back => '3Dで動かすと、この画面にもすぐ入ります。「予定を保存」（3Dの画面では「保存」）で残ります。';

  @override
  String pzHeight(String h) {
    return '高さ 約${h}cm';
  }

  @override
  String pzHigh(String h, String max) {
    return '高さ 約${h}cm（上限${max}cmを超えています）';
  }

  @override
  String pzHighOk(String h, String max) {
    return '高さ 約${h}cm（上限${max}cm超え・許可ずみ）';
  }

  @override
  String get pzAllow => '確認して許可';

  @override
  String get pzAllowOff => '許可を取り消す';

  @override
  String pzAllowTitle(String n, String h, String max) {
    return 'P$n：高さ 約${h}cm（上限${max}cm）';
  }

  @override
  String get pzAllowBody =>
      'トラック・コンテナ・置き場所に入る高さか、確かめましたか？\n許可すると、このパレットだけ上限を超えて積めます。3Dの上限の枠線はそのまま残ります。';

  @override
  String get pzAllowYes => '確かめたので許可する';

  @override
  String pzOver(String n) {
    return 'パレットより大きくて、はみ出す箱: $n';
  }

  @override
  String pzSizeFits(String s, String h) {
    return '$s: 収まります（高さ 約${h}cm）';
  }

  @override
  String pzSizeHigh(String s, String h, String max) {
    return '$s: 高さ 約${h}cmになり、上限${max}cmを超えます';
  }

  @override
  String get pzCodes => '識別コード（HL・BLなど）が違う商品';

  @override
  String get pzCodesFit => '1枚に収まるなら混ぜる';

  @override
  String get pzCodesNever => '必ず分ける';

  @override
  String get pzCodesFitHelp => '2枚の荷物が全部1枚に収まるときは、いっしょに載せます。収まらないときは分けます。';

  @override
  String get pzCodesNeverHelp => '1箱だけでも、別のパレットにします。';

  @override
  String psCodes(String s) {
    return '識別コードが違う商品: $s';
  }

  @override
  String agShares(String c) {
    return '識別コード $c をいっしょに載せています（設定: 1枚に収まるなら混ぜる）';
  }

  @override
  String agOnlyClass(String c) {
    return '識別コード $c の商品だけです';
  }

  @override
  String get inpOfList => '定価の％';

  @override
  String inpList(String p) {
    return '定価 $p';
  }

  @override
  String inpNoList(String n) {
    return '$n 品は定価がわからないので、そのままです';
  }

  @override
  String inpListPacks(String n, String t) {
    return '定価が箱・ダース・パック単位の商品が $n 品あります。1個あたりの単価になっているか確認してください: $t';
  }

  @override
  String get inpPack => '箱・ダースのまま';

  @override
  String get inpPiece => '1本あたりに直す';

  @override
  String get inpPackWhen => '箱・ダースのまま（数量がダース数・箱数のとき）';

  @override
  String get inpPieceWhen => '1本あたりに直す（数量が本数のとき）';

  @override
  String inpPiecesDone(String n, String t) {
    return '$n 品を1本あたりの単価にしました。書類の数量がダース数・箱数なら、金額が少なくなりすぎます。数量を確かめてください: $t';
  }

  @override
  String inpPiecesLeft(String n, String t) {
    return '$n 品は1本あたりに割り切れないか、入数がわからないので、そのままです（単価は丸めません）: $t';
  }

  @override
  String shcUnitOdd(String n, String t) {
    return '1つずつではなく、ダースや箱で数えている商品が $n 品あります（$t）。数量と単価が同じ単位か確認してください';
  }

  @override
  String shcUnitUnknown(String t) {
    return '英語に直せない単位があります: $t';
  }

  @override
  String get tqNav => '輸出入のQ&A';

  @override
  String get tqNavHelp => 'ジェトロと税関のページの要点。書類・箱・規制・中国の決まり・消費税など';

  @override
  String get tqHint => 'ジェトロと税関のページに書いてあることだけを、短くまとめています。最後は、書いてある確認先に聞いてください。';

  @override
  String get tqAskHint => '例：ペンは航空便で送れる？';

  @override
  String get tqAsk => 'AIに聞く';

  @override
  String tqFound(String n) {
    return '$n 件';
  }

  @override
  String get tqNone => '当てはまる質問がありません。ほかの言葉で探してください。';

  @override
  String tqOurs(String t) {
    return 'このアプリでは：$t';
  }

  @override
  String tqLast(String t) {
    return '最後の確認先：$t';
  }

  @override
  String get tqWho => '通関業者・税関';

  @override
  String tqUpdated(String t) {
    return 'ページの更新 $t';
  }

  @override
  String tqChecked(String t) {
    return '読んだ日 $t';
  }

  @override
  String get tqOld => '読んでから半年以上たっています。元のページで変わっていないか確かめてください。';

  @override
  String tqOpen(String t) {
    return '$tのページを開く';
  }

  @override
  String get tqJetro => 'ジェトロ';

  @override
  String get tqCustoms => '税関';

  @override
  String tqNoAi(String t) {
    return 'AIが使えませんでした（$t）。下の質問から探してください。';
  }

  @override
  String get tqNotSaid => '用意してある資料に、答えはありませんでした。';

  @override
  String get tqPapers => '書類と申告';

  @override
  String get tqPapersHelp => 'INV・PL・申告・保存期間';

  @override
  String get tqPacking => '箱と輸送';

  @override
  String get tqPackingHelp => '荷印・木のパレット・運賃・航空便・危険物';

  @override
  String get tqRules => '輸出の規制';

  @override
  String get tqRulesHelp => '禁止品・ブランド品・許可・安全保障';

  @override
  String get tqChina => '中国側の決まり';

  @override
  String get tqChinaHelp => 'CCC・ラベル・増値税・化学物質';

  @override
  String get tqOrigin => 'HSコードと原産地';

  @override
  String get tqOriginHelp => '分類・原産地証明・外国製の商品';

  @override
  String get tqTerms => '取引条件・保険・B/L';

  @override
  String get tqTermsHelp => 'FOB・CIF・海上保険・サレンダードB/L';

  @override
  String get tqMoney => '代金と消費税';

  @override
  String get tqMoneyHelp => '消費税の還付・送金・相殺・姉妹会社への価格';

  @override
  String get tqImport => '輸入と返品';

  @override
  String get tqImportHelp => '返品・不良品・輸入の書類・おもちゃ・見本';

  @override
  String get rdnTitle => '読み取りの確認';

  @override
  String get rdnSheet => '読んだシート（変えると読み直します）';

  @override
  String get rdnLook => '確かめてほしいこと';

  @override
  String get rdnOk => '確認した';

  @override
  String oplFromInvoice(String n) {
    return 'PLに品番がないので、同じファイルのインボイスから補いました（$n 行・並びと数で照合）';
  }

  @override
  String oplDiffer(String n) {
    return 'インボイスと数が違う行：$n 行';
  }

  @override
  String oplDifferRow(String pl, String inv) {
    return 'PL $pl ／ インボイス $inv';
  }

  @override
  String oplUnnamed(String n) {
    return '品番のない行：$n 行（箱と数だけ読みました）';
  }

  @override
  String rtnTag(String n) {
    return '返品 $n';
  }

  @override
  String rtnNone(String n) {
    return '返品 $n（引く注文が見つかりません）';
  }

  @override
  String get rtnBasisOnly => '納品した注文は1つだけ';

  @override
  String get rtnBasisExact => '納品した数と一致';

  @override
  String get rtnBasisLatest => '新しい納品から';

  @override
  String get rtnHelp =>
      '返品（マイナスの数）は、届いた注文の納品数から引きます。引いた分は未納に戻るので、代わりが来ないときは注文の画面で取消にしてください。';

  @override
  String rtnLeft(String n) {
    return '引ける数 $n';
  }

  @override
  String get rtnPickNone => 'この商品を納品した注文はありません（出荷した分は引けません）';

  @override
  String get rtnTooMany => '返品の数が、手元にある納品数（出荷した分を除く）より多くなっています。割り当て直してください';

  @override
  String othTitle(String n) {
    return 'その他の項目 $n';
  }

  @override
  String get othBefore => '以前に読み取った項目（どのステップかの記録なし）';

  @override
  String get othClose => '閉じる';

  @override
  String agnHeldTitle(String n) {
    return '同じ商品の行が余っています $n 行（入れていません）';
  }

  @override
  String agnAddedTitle(String n) {
    return '同じ商品の行を合計しました $n 行';
  }

  @override
  String get agnHelp =>
      '注文にある行より多く、足すと頼んだ数を超えるため入れていません。別の注文の分でないか確かめ、必要なら数を直してください。';

  @override
  String get agnHeld => '未入力';

  @override
  String get agnAdded => '合計に加算';

  @override
  String get irTitle => '予定外・要確認';

  @override
  String get irWasNone => '欠品だったが入荷';

  @override
  String get irOverPromise => '回答より多い';

  @override
  String get irClosed => '完了した注文に入荷';

  @override
  String get irCancelled => 'キャンセル後に入荷';

  @override
  String get irEarly => '回答前に入荷';

  @override
  String get irNoOrder => '注文にない商品';

  @override
  String get irExtra => '注文より多い';

  @override
  String get irSameSlip => '同じ伝票が登録済み';

  @override
  String get irJan => 'JANが注文と違う';

  @override
  String get irCode => '品番が注文と違う';

  @override
  String get irAmount => '金額が数量×単価と合わない';

  @override
  String get irPrice => '単価が注文と違う';

  @override
  String get irFree => '無償（0円）';

  @override
  String get irZero => '数量0（理由のみ）';

  @override
  String get irEdited => '読み取りから数を直した';

  @override
  String get irReturn => '返品';

  @override
  String irShowAll(String n) {
    return 'すべての行（$n）';
  }

  @override
  String irShowLook(String n) {
    return '要確認（$n）';
  }

  @override
  String irShowFlag(String what, String n) {
    return '$what（$n）';
  }

  @override
  String irSame(String no) {
    return '同じ伝票が $no に登録済みです。記録だけ残し、納品数には入れません';
  }

  @override
  String get irLeftOut => '同じ伝票が前の入荷にあるため、納品数には入れていません';

  @override
  String get irCount => '別の納品として数える';

  @override
  String get irSeen => '確認済みにする';

  @override
  String irSeenAll(String n) {
    return 'まとめて確認済みにする（$n行）';
  }

  @override
  String get irSeenNote => 'メモ（任意）';

  @override
  String irSeenBy(String who) {
    return '確認済み $who';
  }

  @override
  String irLook(String n) {
    return '要確認 $n行';
  }

  @override
  String get irOnlyLook => '要確認のある納品書だけ';

  @override
  String irSlip(String no) {
    return '伝票 $no';
  }

  @override
  String irThen(String n) {
    return '入荷時の予定 $n';
  }

  @override
  String get irAddTitle => '注文に新しい行として足す';

  @override
  String get irAddHelp => 'どの注文にもない商品を、下の注文に加えます。注文書の数は変わりません。';

  @override
  String irLineState(String promised, String came) {
    return '予定 $promised・届いた分 $came';
  }

  @override
  String get irStateNone => '欠品';

  @override
  String get irStateClosed => '完了';

  @override
  String get irCheck => 'データの照合';

  @override
  String get irCheckHelp =>
      '納品数・入荷・出庫の数を、もとの記録（手順の履歴・直した履歴・納品書・出庫）から計算し直して比べます。見るだけで、何も変えません。';

  @override
  String irCheckOk(String n) {
    return '$n 行すべて合っています';
  }

  @override
  String irCheckBad(String n) {
    return '$n 件合いません';
  }

  @override
  String irBadRow(String what, String have, String want) {
    return '$what：今の数 $have／記録から $want';
  }

  @override
  String get irBadDelivered => '納品数';

  @override
  String get irBadReceived => '納品書の合計が納品数より多い';

  @override
  String get irBadShipped => '出庫数';

  @override
  String get irBadStock => '納品数より多く出庫';

  @override
  String get irBadPaper => '納品書の行より多く割り当て';

  @override
  String get irBadPlace => '割り当て先の案件';

  @override
  String get irTile => '予定外の入荷';

  @override
  String irTilePapers(String n) {
    return '納品書 $n枚';
  }

  @override
  String get irCame => '欠品→入荷';

  @override
  String irCameMore(String n) {
    return '予定より +$n';
  }

  @override
  String get ndNav => '不足の書類';

  @override
  String get ndNavHelp => '記録はあるのに書類がないものと、その依頼';

  @override
  String get ndHelp => '記録はあるのに、裏付けの書類がないものです。書類を入れると自動で消えます。';

  @override
  String get ndNone => '不足している書類はありません';

  @override
  String ndCount(String n) {
    return '$n 件';
  }

  @override
  String ndDoneCount(String n) {
    return '資料なしで了承したもの（$n）';
  }

  @override
  String get ndExport => '輸出の書類（通関・運送会社）';

  @override
  String get ndSlip => '納品明細';

  @override
  String get ndBill => '請求書';

  @override
  String get ndPay => '振込控え';

  @override
  String get ndPermit => '輸出許可書';

  @override
  String get ndBl => 'B/L・AWB';

  @override
  String ndWhySlip(String total, String qty) {
    return '納品 $total のうち $qty は明細がない';
  }

  @override
  String ndWhyBill(String qty) {
    return '届いた $qty が、まだ請求書にない';
  }

  @override
  String get ndWhyFile => '記録だけで、ファイルがない';

  @override
  String get ndWhyPay => '支払い済みで、控えがない';

  @override
  String get ndWhyShip => '出荷済みで、ファイルがない';

  @override
  String get ndOpen => '未依頼';

  @override
  String ndAsked(String day) {
    return '依頼中（$day まで）';
  }

  @override
  String ndLate(String day) {
    return '期日 $day を過ぎた';
  }

  @override
  String get ndAccepted => '資料なしで了承';

  @override
  String ndOrdered(String day) {
    return '注文日 $day';
  }

  @override
  String ndSince(String day) {
    return '$day から';
  }

  @override
  String ndTimes(String n) {
    return '依頼 $n 回';
  }

  @override
  String get ndAsk => '依頼文を作る';

  @override
  String get ndPut => '書類を入れる';

  @override
  String get ndPutDone => '書類を入れました';

  @override
  String get ndOpenRecord => '記録を開く';

  @override
  String get ndAccept => '資料なしで了承';

  @override
  String get ndAcceptAll => 'まとめて資料なしで了承';

  @override
  String ndAcceptTitle(String n) {
    return '$n 件を資料なしで了承';
  }

  @override
  String get ndAcceptHelp =>
      '一覧から外します。数は変わりません。あとで書類が届けば入れられ、数が増えたときはまた表示されます。';

  @override
  String get ndReason => '理由（任意）';

  @override
  String get ndReasonHint => '例：過去の案件で資料が残っていない';

  @override
  String get ndReopen => '未依頼に戻す';

  @override
  String ndAskTitle(String who) {
    return '$who への依頼文';
  }

  @override
  String ndUntil(String day) {
    return '返事がほしい日 $day';
  }

  @override
  String get ndExcel => '商品一覧のExcel';

  @override
  String get ndAskHelp =>
      '文は自由に直せます。メールなどに貼り付けて送ってください（自動では送りません）。返事がほしい日を過ぎると赤で知らせます。';

  @override
  String get ndCopy => '文をコピーして依頼中にする';

  @override
  String get ndCopied => 'コピーしました。依頼中にしました';

  @override
  String ndHomeTitle(String n) {
    return '不足の書類　$n 件';
  }

  @override
  String ndHomeLate(String n) {
    return '期日を過ぎた $n 件';
  }

  @override
  String get ndHomeAll => 'すべて見る';

  @override
  String ndNotice(String n, String late) {
    return '書類が足りない記録が $n 件（期日を過ぎた $late 件）';
  }

  @override
  String get ndNoPaper => '記録しました。納品明細がないので「不足の書類」に入れました';

  @override
  String get ndProof => '入力済みの分の明細。数は増えない';

  @override
  String get ndCountAs => 'この明細の数え方';

  @override
  String get ndCountAuto => '自動（伝票の日付で判断）';

  @override
  String get ndCountAllNew => 'すべて新しい納品として数える';

  @override
  String get ndCountAllProof => 'すべて入力済みの分（数は増やさない）';

  @override
  String ndCountSum(String proof, String fresh) {
    return '入力済みの分 $proof ／ 新しい納品 $fresh';
  }

  @override
  String get ndToNew => '新しい納品として数える';

  @override
  String get ndToProof => '入力済みの分にする（数を戻す）';

  @override
  String get ndErrRoom => '明細のない納品数より多いため、入力済みの分にはできません';
}
