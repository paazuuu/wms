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
  String get backToMenu => 'メニューに戻る';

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
  String get navDashboard => 'ダッシュボード';

  @override
  String get brandSubtitle => 'WMS';

  @override
  String get welcomeBack => 'おかえりなさい';

  @override
  String get operatorName => '作業者';

  @override
  String get scannerReady => 'スキャン準備完了';

  @override
  String get readyToScanTitle => 'スキャン準備完了';

  @override
  String get readyToScanBody => 'どこでもハンディでスキャン、またはタップしてバーコード・SKU・名称で検索。';

  @override
  String get topbarScanHint => 'バーコード / SKU をスキャンまたは検索';

  @override
  String get menu => 'メニュー';

  @override
  String get cameraScan => 'カメラでスキャン';

  @override
  String get groupFieldOperations => '現場作業';

  @override
  String get groupManagement => 'システム管理';

  @override
  String get featInspection => '検品';

  @override
  String get featInspectionDesc => 'バーコード・数量照合、NG記録';

  @override
  String get featStockAdjustment => '在庫調整';

  @override
  String get featStockAdjustmentDesc => '理由付きでスキャンして増減';

  @override
  String get featStockCount => '棚卸';

  @override
  String get featStockCountDesc => 'ロケーション別の循環棚卸';

  @override
  String get featPicking => 'ピッキング';

  @override
  String get featPickingDesc => 'スキャンで受注を出荷';

  @override
  String get comingSoon => '近日対応';

  @override
  String get comingSoonBody => 'このサーバーAPIは準備済みです。モバイル画面が次の予定です。';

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
  String get loading => '読み込み中…';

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
  String get fieldPhone => '電話';

  @override
  String get fieldAddress => '住所';

  @override
  String get fieldContact => '担当者';

  @override
  String get fieldSupplier => '仕入先';

  @override
  String get actionComplete => '完了';

  @override
  String get actionContinue => '続ける';

  @override
  String get filterAll => 'すべて';

  @override
  String get unknownSupplier => '仕入先不明';

  @override
  String get pickingEmpty => 'ピッキング対象がありません。';

  @override
  String get noLinesToPick => 'ピッキングする明細がありません。';

  @override
  String get unnamedProduct => '名称未設定の商品';

  @override
  String get pickingEmptyBody => '出荷待ちの受注がここに表示されます。';

  @override
  String pickedProgress(int picked, int total) {
    return '$picked / $total ピック済み';
  }

  @override
  String get quantity => '数量';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionRecord => '記録';

  @override
  String get working => '処理中…';

  @override
  String get adjustAdd => '追加';

  @override
  String get adjustRemove => '減少';

  @override
  String get scanBarcode => 'バーコードをスキャン';

  @override
  String get torchOn => 'ライトを点灯';

  @override
  String get torchOff => 'ライトを消灯';

  @override
  String get alignBarcode => '枠内にバーコードを合わせてください';

  @override
  String get scanOrTypeBarcode => 'スキャンまたはバーコードを入力';

  @override
  String get featDelivery => '納品照合';

  @override
  String get featDeliveryDesc => '納品書とExcel予定を照合し過不足を可視化';

  @override
  String get deliveryStatusOpen => '未照合';

  @override
  String get deliveryStatusReconciling => '照合中';

  @override
  String get deliveryStatusPartial => '部分納品';

  @override
  String get deliveryStatusCompleted => '照合済み';

  @override
  String get reconPending => '未確認';

  @override
  String get reconMatched => '一致';

  @override
  String get reconShortfall => '不足';

  @override
  String get reconOver => '過剰';

  @override
  String get reconUnexpected => '想定外';

  @override
  String get deliveryPlansTitle => '納品照合';

  @override
  String get deliveryPlansEmpty => '納品予定がありません。';

  @override
  String get deliveryPlansEmptyBody => 'バックオフィスで取り込んだ納品予定（Excel）がここに表示されます。';

  @override
  String get deliveryPlansHint => 'スキャンまたは伝票番号・仕入先で検索';

  @override
  String get deliveryNoMatches => '一致する納品予定がありません。';

  @override
  String get deliverySearchTip => '別の伝票番号または仕入先をお試しください。';

  @override
  String plannedLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '予定明細 $count 件',
    );
    return '$_temp0';
  }

  @override
  String get deliveryNumberLabel => '伝票番号';

  @override
  String get scanDeliveryHint => '品物のJANをスキャン';

  @override
  String get ocrAssist => '納品書を撮影（OCR補助）';

  @override
  String ocrFound(int count) {
    return '納品書から $count 件のJANを検出しました';
  }

  @override
  String get ocrNoneFound => '納品書からJANを検出できませんでした。';

  @override
  String get ocrUnavailable => 'この端末ではOCRを利用できません。';

  @override
  String get reconSummaryTitle => '照合状況';

  @override
  String get deliveryPlanned => '予定';

  @override
  String get reconReceivedPrev => '既納';

  @override
  String get reconThisTime => '今回';

  @override
  String get reconRemaining => '残';

  @override
  String get completeReconcile => '照合を完了';

  @override
  String get reconcileConfirmQ => '照合を完了しますか？';

  @override
  String get reconcileConfirmBody => '現在の計数結果を送信して照合を完了します。';

  @override
  String get reconcileConfirmDiscrepancy => '差異があります（不足・過剰・想定外）。このまま完了しますか？';

  @override
  String get reconcilePartialQ => '未納の品目が残っています';

  @override
  String reconcilePartialBody(int count) {
    return '未納が $count 本残っています。部分納品として保存し残りを未納リストに残しますか？　それとも完了にして残りを欠品として扱いますか？';
  }

  @override
  String get reconcileKeepOpen => '部分納品として保存';

  @override
  String get reconcileFinalizeShort => '完了にする（残りは欠品）';

  @override
  String get reconcilePartialSaved => '部分納品として保存しました（未納を継続保持）';

  @override
  String get reconNoteReference => '備考';

  @override
  String get reconAlreadyDoneQ => 'この予定は照合済みです';

  @override
  String get reconAlreadyDoneBody =>
      '追加で取り込むと在庫にもう一度加算されます。間違いを直す場合は、受領履歴から該当の受領を取り消してください。';

  @override
  String doubleScanWarning(String code) {
    return '$code が予定数を超えました（二重スキャン？）';
  }

  @override
  String get receiptHistoryTitle => '受領履歴／訂正';

  @override
  String get receiptEmpty => '明細がありません';

  @override
  String get receiptEmptyBody => 'この予定を照合するたびに、受領がここに記録され、取り消せます。';

  @override
  String get receiptCancelAction => '受領を取消';

  @override
  String get receiptCancelledBadge => '取消済み';

  @override
  String get receiptCancelQ => 'この受領を取り消しますか？';

  @override
  String get receiptCancelBody => 'この受領で加算した数量と在庫を差し戻します。';

  @override
  String get receiptCancelledDone => '受領を取り消しました';

  @override
  String get showCompletedPlans => '照合済みも表示';

  @override
  String get hideCompletedPlans => '照合済みを隠す';

  @override
  String get reconcileDone => '照合を完了しました';

  @override
  String get reconcileEmptyCounts => 'まだ計数がありません。スキャンして開始してください。';

  @override
  String get unexpectedItem => '想定外の品目';

  @override
  String enterQuantityFor(String code) {
    return '$code の数量';
  }

  @override
  String get planImportTitle => '予定を取り込む';

  @override
  String get planImportHint => 'Excel / PDF / 画像を選んでアップロードすると、自動で予定に登録します。';

  @override
  String get planImportChooseFirst => 'ファイルを選び、伝票番号を入力してください。';

  @override
  String planImportedSummary(int count, int total) {
    return '$count 品目・合計 $total 本を取り込みました';
  }

  @override
  String get planReadAction => '読み取る';

  @override
  String get planReading => '読取中…';

  @override
  String get importFormatsHint => 'Excel / PDF / 画像 に対応';

  @override
  String get importChooseFile => 'ファイルを選ぶ';

  @override
  String get changeFile => '変更';

  @override
  String get importHeaderSection => 'ヘッダー情報';

  @override
  String get importLinesPreview => '明細プレビュー';

  @override
  String get importLinesEmpty => '明細はまだありません。「行を追加」から入力できます。';

  @override
  String get importAddLine => '行を追加';

  @override
  String get importEditLine => '明細を編集';

  @override
  String get importLineJan => 'JANコード';

  @override
  String get importLineProduct => '商品名';

  @override
  String get importLineQuantity => '数量';

  @override
  String get importSplitLine => '行を分割';

  @override
  String get importMergeDuplicates => '同じJANをまとめる';

  @override
  String get planReviewTitle => 'ヘッダーの確認';

  @override
  String get planReviewHint => '納品書から自動で読み取りました。間違い・空欄は登録前にここで修正できます。';

  @override
  String get planCommitAction => '登録する';

  @override
  String get planRegistering => '登録中…';

  @override
  String planPreviewCount(int count, int total) {
    return '$count 品目・$total 本';
  }

  @override
  String get fieldRegistrationNumber => '登録番号（T…）';

  @override
  String get fieldCustomerCode => 'お客様コード';

  @override
  String get fieldDocNumber => '納品書番号';

  @override
  String get headerUnreadHint => '読み取れませんでした。入力してください';

  @override
  String get planNeedsReviewBadge => '要確認';

  @override
  String get planUnidentifiedNote =>
      '会社名を読み取れなかったため「UNKNOWN」枠の識別番号を採番しました。仕入先を入力すると正しい会社に付け替えられます。';

  @override
  String get referenceNoLabel => '整理番号';

  @override
  String get companyCode => '会社コード';

  @override
  String get totalStockTitle => '総在庫（JAN別）';

  @override
  String get sortMenu => '並び替え';

  @override
  String get sortByStock => '在庫数順';

  @override
  String get sortByName => '商品名順';

  @override
  String get sortByJan => 'JAN順';

  @override
  String get stockOnHandUnit => '在庫';

  @override
  String get stockEmpty => '在庫がまだありません。';

  @override
  String get stockEmptyBody => '照合を完了すると、JANごとの総在庫がここに集計されます。';

  @override
  String get featShipment => '出庫';

  @override
  String get featShipmentDesc => '出庫リストを取り込み、段ボールに小分けして在庫を引く';

  @override
  String get shipmentListTitle => '出庫';

  @override
  String get shipmentImportTitle => '出庫リストを取り込む';

  @override
  String get shipmentEmpty => '出庫はありません。';

  @override
  String get shipmentEmptyBody => '得意先のExcel / PDF を取り込んで出庫を始めます。';

  @override
  String get shipmentSearchHint => '出庫番号・得意先で検索';

  @override
  String get shipmentStatusOpen => '梱包待ち';

  @override
  String get shipmentStatusPacking => '梱包中';

  @override
  String get shipmentStatusShipped => '出庫済み';

  @override
  String get shipmentStatusCancelled => '取消';

  @override
  String cartonCountLabel(int count) {
    return '$count 箱';
  }

  @override
  String get shipmentLinesSection => '出庫リスト';

  @override
  String get cartonsSection => '段ボール';

  @override
  String packProgress(int packed, int total) {
    return '梱包 $packed / $total';
  }

  @override
  String get addCarton => '段ボールを追加';

  @override
  String cartonNoLabel(int no) {
    return '段ボール #$no';
  }

  @override
  String get cartonLabelHint => 'ラベル（任意）例: A-1';

  @override
  String get cartonEditTitle => '段ボールの中身';

  @override
  String get cartonStatusOpen => '梱包中';

  @override
  String get cartonStatusPacked => '梱包済み';

  @override
  String get cartonStatusShipped => '出庫済み';

  @override
  String get cartonStatusCancelled => '取消';

  @override
  String get cartonMeasurementsAction => 'サイズ・重量を編集';

  @override
  String get cartonMeasurementsSection => 'サイズ・重量';

  @override
  String get cartonTypeHint => '種類（任意）例: 60サイズ';

  @override
  String get cartonLength => '長さ';

  @override
  String get cartonWidth => '幅';

  @override
  String get cartonHeight => '高さ';

  @override
  String cartonDimensionsCm(String length, String width, String height) {
    return '$length × $width × $height cm';
  }

  @override
  String get cartonClose => '箱を閉じる';

  @override
  String get cartonCloseEmptyHint => '空の箱は閉じられません';

  @override
  String get cartonClosed => '箱を閉じました';

  @override
  String get cartonReopen => '箱を開け直す';

  @override
  String get cartonReopened => '箱を開け直しました';

  @override
  String get cartonMustReopenToEdit => '編集するには箱を開け直してください';

  @override
  String get cartonAddParcel => '追加';

  @override
  String get cartonPackQuantity => '梱包数';

  @override
  String cartonUnpackedCount(int qty) {
    return '残り $qty';
  }

  @override
  String get cartonLineDone => '梱包完了';

  @override
  String get cartonRenameAction => '名前を変更';

  @override
  String get cartonRenameTitle => '段ボールの名前';

  @override
  String get cartonSerialNumber => 'シリアル番号';

  @override
  String get cartonContentsSection => 'この箱の中身';

  @override
  String get cartonContentsEmpty => 'まだ何も入っていません';

  @override
  String get packRemaining => '未梱包';

  @override
  String get packThisCarton => 'この箱';

  @override
  String get overpackWarning => '梱包数が出庫数を超えています。';

  @override
  String get shipConfirmAction => '出庫確定';

  @override
  String get shipConfirmQ => '出庫を確定しますか？';

  @override
  String get shipConfirmBody => '在庫から数量を引いて出庫を確定します。';

  @override
  String get shipShortWarning => '在庫が不足している品目があります。在庫はマイナスにはなりません。確定しますか？';

  @override
  String get shipDone => '出庫を確定しました';

  @override
  String get shipCancelAction => '出庫を取消';

  @override
  String get shipCancelQ => 'この出庫を取り消しますか？';

  @override
  String get shipCancelBody => '引いた数量を在庫に戻し、出庫を未確定に戻します。';

  @override
  String get shipCancelledDone => '出庫を未確定に戻しました';

  @override
  String get printOverall => '出庫リストを印刷/PDF';

  @override
  String get printAllCartons => '段ボール別を印刷/PDF';

  @override
  String get printThisCarton => '印刷/PDF';

  @override
  String get printDeliverySlip => '送り状を印刷/PDF';

  @override
  String get printMenu => '印刷/PDF';

  @override
  String get senderSettingsTitle => '差出人（自社）設定';

  @override
  String get senderSettingsHint => '差出人のデフォルトとして保存します。印刷時にどの項目を載せるか毎回選べます。';

  @override
  String get senderPickTitle => 'この印刷の差出人';

  @override
  String get senderInclude => '差出人を印刷する';

  @override
  String get senderNoneSet => '差出人が未設定です。';

  @override
  String get senderSaved => '差出人情報を保存しました';

  @override
  String get senderPreview => '印刷プレビュー';

  @override
  String get fieldCompanyName => '会社名';

  @override
  String get fieldPostalCode => '郵便番号';

  @override
  String get fieldFax => 'FAX';

  @override
  String get fieldNote => '備考';

  @override
  String get deleteCartonQ => 'この段ボールを削除しますか？';

  @override
  String get actionSave => '保存';

  @override
  String get actionDelete => '削除';

  @override
  String get dashOverview => '概況';

  @override
  String get dashInboundToday => '本日の入庫';

  @override
  String get dashOutboundToday => '本日の出庫';

  @override
  String get dashOutstanding => '未納';

  @override
  String get dashTotalStock => '総在庫';

  @override
  String get dashLowStock => '要注意在庫';

  @override
  String get dashTrendTitle => '入出庫の推移（14日）';

  @override
  String get dashInbound => '入庫';

  @override
  String get dashOutbound => '出庫';

  @override
  String get dashOutstandingListTitle => '未納リスト';

  @override
  String get dashLowStockListTitle => '在庫アラート';

  @override
  String get dashNoOutstanding => '未納はありません';

  @override
  String get dashNoAlerts => '在庫アラートはありません';

  @override
  String dashCount(int count) {
    return '$count件';
  }

  @override
  String dashSkuCount(int count) {
    return '$count SKU';
  }

  @override
  String dashThreshold(int count) {
    return 'しきい値 $count';
  }

  @override
  String get whAllWarehouses => 'すべての倉庫';

  @override
  String get whSwitch => '倉庫を切替';

  @override
  String get whAdd => '倉庫を追加';

  @override
  String get whAddTitle => '倉庫を追加';

  @override
  String get whManage => '倉庫を管理';

  @override
  String get whOverviewTitle => '倉庫一覧';

  @override
  String get whTotals => '合計';

  @override
  String get whFieldCode => '倉庫コード';

  @override
  String get whFieldName => '倉庫名';

  @override
  String get whFieldAddress => '住所';

  @override
  String get whFieldPhone => '電話';

  @override
  String get whFieldTimezone => 'タイムゾーン';

  @override
  String get whFieldActive => '有効';

  @override
  String get whFieldDefaultBins => '初期の棚を作成する';

  @override
  String get whFieldDefaultBinsHelp => '入荷仮置・検品保留・出荷・通常棚の4つを自動作成します。';

  @override
  String get whFieldReceivingBin => 'デフォルト入荷エリア';

  @override
  String get whFieldShippingBin => 'デフォルト出荷エリア';

  @override
  String get whCodeRequired => '倉庫コードを入力してください';

  @override
  String get whNameRequired => '倉庫名を入力してください';

  @override
  String whCreated(String name) {
    return '倉庫「$name」を追加しました';
  }

  @override
  String get whInactive => '無効';

  @override
  String get whStatInbound => '入荷待ち';

  @override
  String get whStatOutbound => '出荷待ち';

  @override
  String get whStatSku => 'SKU';

  @override
  String get whStatOnHand => '在庫';

  @override
  String get noRoleAssigned => '権限がまだ割り当てられていません';

  @override
  String get noRoleAssignedBody =>
      'サインインはできていますが、まだ役割（ロール）が割り当てられていないため、使える機能がありません。システム管理者に権限の割り当てを依頼してください。';

  @override
  String get whNoAssignedWarehouse => '倉庫が割り当てられていません';

  @override
  String get whNoAssignedWarehouseBody =>
      'あなたのアカウントはまだどの倉庫にも割り当てられていないため、在庫の閲覧や作業ができません。システム管理者に倉庫の割り当てを依頼してください。';

  @override
  String get whNoWarehouses => '倉庫がまだありません';

  @override
  String get whBinsTitle => '棚（ロケーション）';

  @override
  String get whBinStaging => '入荷仮置';

  @override
  String get whBinPickable => '通常棚';

  @override
  String get whBinPickableStaging => '仮置(引当可)';

  @override
  String get whBinQcHold => '検品保留';

  @override
  String get whBinShipping => '出荷';

  @override
  String get whBinReturns => '返品';

  @override
  String get whBinDamaged => '破損';

  @override
  String get whBinVirtual => '仮想';

  @override
  String get ledgerTitle => '在庫履歴';

  @override
  String get ledgerSubtitle => 'この商品の在庫が動いた理由';

  @override
  String get ledgerEmpty => 'まだ在庫の動きがありません';

  @override
  String get ledgerBeforeAfter => '変更前 → 変更後';

  @override
  String get mvOpening => '期首';

  @override
  String get mvReceipt => '入庫';

  @override
  String get mvReceiptCancel => '入庫取消';

  @override
  String get mvPutaway => '棚入れ';

  @override
  String get mvPick => 'ピッキング';

  @override
  String get mvShip => '出庫';

  @override
  String get mvShipCancel => '出庫取消';

  @override
  String get mvAdjust => '在庫調整';

  @override
  String get mvCount => '棚卸';

  @override
  String get mvTransferIn => '移動入庫';

  @override
  String get mvTransferOut => '移動出庫';

  @override
  String get qcTitle => '検品';

  @override
  String get qcListEmpty => '検品はまだありません';

  @override
  String get qcListEmptyBody => '受領履歴から検品を開始できます。';

  @override
  String get qcStart => '検品を開始';

  @override
  String get qcComplete => '検品を確定';

  @override
  String get qcResultPending => '未検品';

  @override
  String get qcResultPass => '合格';

  @override
  String get qcResultFail => '不合格';

  @override
  String get qcResultPartial => '一部合格';

  @override
  String get qcResultHold => '保留';

  @override
  String get qcPassed => '合格数';

  @override
  String get qcFailed => '不良数';

  @override
  String get qcExpected => '予定';

  @override
  String get qcActual => '実数';

  @override
  String get qcDiscrepancy => '差異';

  @override
  String get qcLot => 'ロット';

  @override
  String get qcNote => '備考';

  @override
  String get qcHold => '保留にする';

  @override
  String get qcRecord => '記録';

  @override
  String qcUnchecked(int count) {
    return '未検品 $count 件';
  }

  @override
  String get qcCompleteBlocked => '未検品の明細があるため確定できません';

  @override
  String qcCompleted(String status) {
    return '検品を確定しました（$status）';
  }

  @override
  String qcFailedUnits(int count) {
    return '不良 $count';
  }

  @override
  String get qcSplitHint => '合格数と不良数を入力してください（合計が実数になります）';

  @override
  String get qcAttachmentsEmpty => '写真はまだありません';

  @override
  String get qcAttachmentCamera => 'カメラで撮影';

  @override
  String get qcAttachmentGallery => 'ギャラリーから選択';

  @override
  String get whFieldUsesLocations => '棚（ロケーション）で管理する';

  @override
  String get whFieldUsesLocationsHelp =>
      'オフのままなら在庫は倉庫単位で管理します。棚番で管理する場合だけオンにしてください（後から変更できます）。';

  @override
  String get whLocationsOn => '棚管理';

  @override
  String get adjTitle => '在庫調整';

  @override
  String get adjNew => '在庫を調整';

  @override
  String get adjEmpty => '調整履歴はまだありません';

  @override
  String get adjEmptyBody => '破損・紛失・発見などの理由を付けて在庫を補正できます。';

  @override
  String get adjJan => 'JANコード';

  @override
  String get adjQuantity => '数量';

  @override
  String get adjReason => '理由';

  @override
  String get adjNote => '備考';

  @override
  String get adjApply => '調整を確定';

  @override
  String get adjConfirmQ => '在庫を調整しますか？';

  @override
  String get adjConfirmIrreversible => 'この操作は取り消せません。';

  @override
  String get adjConfirmAction => '調整する';

  @override
  String adjDone(String delta) {
    return '在庫を調整しました（$delta）';
  }

  @override
  String get adjNeedsWarehouse => '先に倉庫を選んでください';

  @override
  String get adjJanRequired => 'JANコードを入力してください';

  @override
  String get adjDeltaRequired => '1以上の数量を入力してください';

  @override
  String get reasonDamage => '破損';

  @override
  String get reasonLoss => '紛失';

  @override
  String get reasonFound => '発見';

  @override
  String get reasonCorrection => '入力訂正';

  @override
  String get reasonReturn => '返品戻し';

  @override
  String get reasonInternalUse => '社内消費';

  @override
  String get reasonOther => 'その他';

  @override
  String get cntTitle => '棚卸';

  @override
  String get cntEmpty => '棚卸はまだありません';

  @override
  String get cntEmptyBody => '実地棚卸を開始すると、現在の在庫が控えられます。';

  @override
  String get cntStart => '棚卸を開始';

  @override
  String get cntBlind => 'ブラインド棚卸';

  @override
  String get cntBlindHelp => '数え終わるまで理論在庫を表示しません。先入観なく数えられます。';

  @override
  String get cntSystem => '理論';

  @override
  String get cntCounted => '実査';

  @override
  String get cntVariance => '差異';

  @override
  String get cntHidden => '確定まで非表示';

  @override
  String get cntRecord => '実査数を入力';

  @override
  String get cntComplete => '棚卸を確定';

  @override
  String get cntCancel => '棚卸を中止';

  @override
  String get cntCompleteQ => '棚卸を確定しますか？';

  @override
  String get cntCompleteBody => '差異のある行だけ在庫を補正し、棚卸として記録します。';

  @override
  String get cntCancelQ => 'この棚卸を中止しますか？';

  @override
  String get cntCancelBody => '実査した数値は破棄され、在庫は変わりません。';

  @override
  String get cntCancelled => '棚卸を中止しました';

  @override
  String cntProgress(int counted, int total) {
    return '$counted/$total 実査済み';
  }

  @override
  String cntCompleted(int lines, String net) {
    return '棚卸を確定しました（$lines行を補正・純増減 $net）';
  }

  @override
  String cntUncountedWarn(int count) {
    return '未実査 $count 行はそのまま残ります（0とはみなしません）';
  }

  @override
  String get cntStatusCounting => '実査中';

  @override
  String get cntStatusCompleted => '確定済み';

  @override
  String get cntStatusCancelled => '中止';

  @override
  String get pickListsTitle => 'ピッキング';

  @override
  String get pickStart => 'ピッキング開始';

  @override
  String get pickChooseShipment => '出荷を選択';

  @override
  String get pickNoShipments => 'ピッキング対象の出荷がありません';

  @override
  String get pickStatusPicking => 'ピック中';

  @override
  String get pickStatusPicked => 'ピック完了';

  @override
  String get pickStatusCancelled => '中止';

  @override
  String get pickTaskPending => '未ピック';

  @override
  String get pickTaskPicked => '完了';

  @override
  String get pickTaskShort => '不足';

  @override
  String get pickTaskOver => '超過';

  @override
  String get pickPlanned => '予定';

  @override
  String get pickPickedQty => 'ピック数';

  @override
  String get pickVariance => '差異';

  @override
  String get pickBin => 'ロケーション';

  @override
  String get pickBinNone => '未指定';

  @override
  String get pickRecord => 'ピック数を記録';

  @override
  String get pickComplete => 'ピッキング完了';

  @override
  String get pickCompleteQ => 'ピッキングを完了しますか？';

  @override
  String get pickCompleteBody => '梱包工程に進みます。出荷はこのあと別に確定します。';

  @override
  String get pickCancelAction => 'ピッキングを中止';

  @override
  String get pickCancelQ => 'このピッキングを中止しますか？';

  @override
  String get pickCancelBody => '記録した数量は破棄されます。在庫は変わりません。';

  @override
  String get pickCancelled => 'ピッキングを中止しました';

  @override
  String pickCompleted(int short, int over) {
    return 'ピッキングを完了しました（$short件不足・$over件超過）';
  }

  @override
  String get pickCompleteBlocked => '未ピックの明細があるため完了できません';

  @override
  String get pickItemNoLot => 'ロット未記録';

  @override
  String get pickItemRemove => 'この記録を取り消す';

  @override
  String pickItemUnattributed(int qty) {
    return '未記録 $qty';
  }

  @override
  String get pickLotCode => 'ロット番号';

  @override
  String get pickLotCodeHint => '任意';

  @override
  String get transferTitle => '倉庫間移動';

  @override
  String get transferNew => '移動を作成';

  @override
  String get transferEmpty => '移動はまだありません';

  @override
  String get transferEmptyBody => '倉庫間で在庫を移動すると、ここに表示されます。';

  @override
  String get transferSource => '移動元';

  @override
  String get transferDestination => '移動先';

  @override
  String get transferNeedsTwoWarehouses => '倉庫が2つ以上必要です';

  @override
  String get transferLinesTitle => '移動する商品';

  @override
  String get transferAddLine => '商品を追加';

  @override
  String get transferLineJan => 'JANコード';

  @override
  String get transferLineQuantity => '数量';

  @override
  String get transferLineRequired => '1件以上の商品を追加してください';

  @override
  String get transferNote => '備考';

  @override
  String get transferCreate => '移動を作成';

  @override
  String transferCreated(String number) {
    return '移動 $number を作成しました';
  }

  @override
  String get transferStatusDraft => '下書き';

  @override
  String get transferStatusPendingApproval => '承認待ち';

  @override
  String get transferStatusApproved => '承認済み';

  @override
  String get transferStatusPicking => 'ピック中';

  @override
  String get transferStatusInTransit => '輸送中';

  @override
  String get transferStatusReceiving => '受入中';

  @override
  String get transferStatusCompleted => '完了';

  @override
  String get transferStatusRejected => '却下';

  @override
  String get transferStatusCancelled => '中止';

  @override
  String get transferSubmit => '承認を申請';

  @override
  String get transferSubmitted => '承認を申請しました';

  @override
  String get transferApprove => '承認する';

  @override
  String get transferApproveQ => 'この移動を承認しますか？';

  @override
  String get transferApproved => '移動を承認しました';

  @override
  String get transferReject => '却下する';

  @override
  String get transferRejectQ => 'この移動を却下しますか？';

  @override
  String get transferRejected => '移動を却下しました';

  @override
  String get transferCancelAction => '移動を中止';

  @override
  String get transferCancelBody => '在庫はまだ動いていないため、中止しても在庫は変わりません。';

  @override
  String get transferCancelled => '移動を中止しました';

  @override
  String get transferStartPicking => 'ピッキング開始';

  @override
  String get transferPickQty => 'ピック数';

  @override
  String transferPickProgress(int picked, int total) {
    return '$picked / $total ピック済み';
  }

  @override
  String get transferCompletePicking => '出庫を確定';

  @override
  String transferCompletePickingBody(String source) {
    return '$source の在庫からピック数を引き、輸送中に切り替えます。';
  }

  @override
  String get transferPickIncomplete => '未ピックの明細があるため出庫を確定できません';

  @override
  String get transferStartReceiving => '受入を開始';

  @override
  String get transferReceiveQty => '受入数';

  @override
  String transferReceiveProgress(int received, int total) {
    return '$received / $total 受入済み';
  }

  @override
  String get transferCompleteReceiving => '受入を確定';

  @override
  String transferCompleteReceivingBody(String destination) {
    return '$destination に受入数を加算し、移動を完了します。';
  }

  @override
  String get transferReceiveIncomplete => '未受入の明細があるため受入を確定できません';

  @override
  String transferCompleted(int loss) {
    return '移動が完了しました（$loss件で数量差異）';
  }

  @override
  String get transferPlanned => '予定';

  @override
  String get transferLineProductName => '商品名（任意）';

  @override
  String get featTransfer => '倉庫間移動';

  @override
  String get featTransferDesc => '倉庫間で在庫を移動';

  @override
  String get auditTitle => '監査ログ';

  @override
  String get auditEmpty => '監査ログはまだありません';

  @override
  String get auditEmptyBody => '承認・却下・取消などの操作がここに記録されます。';

  @override
  String get auditExport => 'CSVを書き出す';

  @override
  String get auditExported => 'CSVを保存しました';

  @override
  String get auditExportFailed => 'CSVの書き出しに失敗しました';

  @override
  String get auditEntity => '対象';

  @override
  String get auditActor => '実行者';

  @override
  String get auditActorSystem => 'システム';

  @override
  String get csvExportTitle => 'CSVエクスポート';

  @override
  String get featAuditLog => '監査ログ';

  @override
  String get featAuditLogDesc => '操作の記録（CSVで出力）と、システムで起きたエラーのログを確認';

  @override
  String get featUserManagement => 'ユーザー管理';

  @override
  String get featUserManagementDesc => 'サインイン済みのメンバーに権限ロールを割り当て';

  @override
  String get featConnectors => 'コネクタ';

  @override
  String get featConnectorsDesc => '将来の外部連携のために登録された外部システム';

  @override
  String get featAiReview => 'AIレビュー';

  @override
  String get featAiReviewDesc => 'AIの抽出結果を反映前に承認・却下';

  @override
  String get featProducts => '商品ライブラリー';

  @override
  String get featProductsDesc => '実際に扱う商品。在庫・発注・入荷・出荷はここにつながります';

  @override
  String get featUnlinkedJan => '未紐付けJANコード';

  @override
  String get featUnlinkedJanDesc => '商品が登録されていないJANコードの一覧';

  @override
  String get unlinkedJanTitle => '未紐付けJANコード';

  @override
  String unlinkedJanCoverage(int linked, int rows) {
    return '$linked / $rows 件が紐付け済み';
  }

  @override
  String get unlinkedJanReady => 'すべて商品に紐付いています';

  @override
  String get unlinkedJanEmpty => '未紐付けのJANコードはありません';

  @override
  String get unlinkedJanEmptyBody => '在庫・入荷・出荷などの記録は、すべて商品ライブラリーに紐付いています。';

  @override
  String unlinkedJanRows(int qty) {
    return '$qty 件';
  }

  @override
  String get unlinkedJanSeenAsUnknown => '名称不明';

  @override
  String get featPurchaseOrders => '発注';

  @override
  String get featPurchaseOrdersDesc =>
      '注文ごとに、ファイルのアップロードから送金完了の記録までの進み具合と支払い。発注書の作成・承認・管理もここで';

  @override
  String get featSalesOrders => '受注';

  @override
  String get featSalesOrdersDesc => '顧客からの受注を作成・承認・管理';

  @override
  String get featPartners => '取引先';

  @override
  String get featPartnersDesc => '仕入先・顧客の連絡先や取引条件を管理';

  @override
  String get featWorkOrders => '流通加工（セット組み）';

  @override
  String get featWorkOrdersDesc =>
      'バラの商品（部材）を使ってセット品・詰め合わせを作る作業。部材の在庫が減り、セット品の在庫が増える';

  @override
  String get featReports => 'レポート';

  @override
  String get featReportsDesc => '入出庫履歴と入出荷実績を、A4のExcel・PDFで出す';

  @override
  String get reportTitle => 'レポート作成';

  @override
  String get reportSource => 'データソース';

  @override
  String get reportSourceStockMovements => '入出庫履歴';

  @override
  String get reportSourceInspections => '検品';

  @override
  String get reportSourceTransfers => '倉庫間移動';

  @override
  String get reportSourceShipments => '出庫';

  @override
  String get reportSourcePurchaseOrders => '発注';

  @override
  String get reportSourceSalesOrders => '受注';

  @override
  String get reportSourceWorkOrders => '流通加工';

  @override
  String get reportSourceAuditLog => '監査ログ';

  @override
  String get reportSourceProducts => '商品ライブラリー';

  @override
  String get reportWarehouse => '倉庫';

  @override
  String get reportAllWarehouses => 'すべての倉庫';

  @override
  String get reportCountry => '国';

  @override
  String get reportAllCountries => 'すべての国（行ごとに国を表示）';

  @override
  String get reportFilterStatus => 'ステータス（任意）';

  @override
  String get reportFilterJan => 'JANコード（任意）';

  @override
  String get reportFilterCategory => 'カテゴリ（任意）';

  @override
  String get reportDateFrom => '開始日';

  @override
  String get reportDateTo => '終了日';

  @override
  String get reportRun => '実行';

  @override
  String get reportSave => '条件を保存';

  @override
  String get reportSaveTitle => '条件に名前を付けて保存';

  @override
  String get reportName => '名前';

  @override
  String get reportSaved => '条件を保存しました';

  @override
  String get reportEmpty => '該当するデータがありません';

  @override
  String reportRowCount(int count) {
    return '$count 件';
  }

  @override
  String get reportSavedTitle => '保存した条件';

  @override
  String get reportSavedEmpty =>
      '保存した条件はまだありません。よく使う組み合わせを保存すると、次から一覧で選ぶだけで作れます';

  @override
  String get woTitle => '流通加工（セット組み）';

  @override
  String get woNew => 'セット組みを登録';

  @override
  String get woEmpty => '流通加工の作業はまだありません';

  @override
  String get woEmptyBody => 'セット組みをするときに、右下のボタンから登録できます。';

  @override
  String get woNeedsWarehouse => '倉庫がありません';

  @override
  String get woWarehouse => '作業倉庫';

  @override
  String get woOutputTitle => '完成品';

  @override
  String get woOutputQuantity => '完成数量';

  @override
  String get woOutputRequired => '完成品のJANコードと数量を入力してください';

  @override
  String get woComponentsTitle => '部材';

  @override
  String get woAddComponent => '部材を追加';

  @override
  String get woComponentRequired => '部材を1件以上追加してください';

  @override
  String get woComponentQuantity => '必要数量';

  @override
  String woComponentCount(int count) {
    return '$count 部材';
  }

  @override
  String get woNote => '備考';

  @override
  String get woCreate => '作成';

  @override
  String get woLineJan => 'JANコード';

  @override
  String get woLineProductName => '商品名';

  @override
  String get woStart => '作業開始';

  @override
  String get woStarted => '作業を開始しました';

  @override
  String get woComplete => '完了にする';

  @override
  String get woCompleteQ => 'このセット組みを完了にしますか？部材の在庫が減り、セット品の在庫が増えます。';

  @override
  String get woCompleted => 'セット組みを完了しました（在庫を変更しました）';

  @override
  String get woCancelAction => 'セット組みを取消';

  @override
  String get woCancelBody => 'このセット組みを取り消しますか？（在庫は変わりません）';

  @override
  String get woCancelled => 'セット組みを取り消しました';

  @override
  String get woStatusDraft => '下書き';

  @override
  String get woStatusInProgress => '作業中';

  @override
  String get woStatusCompleted => '完了';

  @override
  String get woStatusCancelled => '取消';

  @override
  String get partnersTitle => '取引先';

  @override
  String get partnersSearchHint => '取引先名またはコードで検索';

  @override
  String get partnersEmpty => '取引先がまだありません';

  @override
  String get partnersEmptyBody => '右下の＋から取引先を登録できます。';

  @override
  String get partnerKindAll => 'すべて';

  @override
  String get partnerKindSupplier => '仕入先';

  @override
  String get partnerKindCustomer => '顧客';

  @override
  String get partnerKindBoth => '仕入先/顧客';

  @override
  String get partnerNewTitle => '取引先を登録';

  @override
  String get partnerEditTitle => '取引先を編集';

  @override
  String get partnerName => '取引先名';

  @override
  String get partnerCode => 'コード';

  @override
  String get partnerContactName => '担当者名';

  @override
  String get partnerPhone => '電話番号';

  @override
  String get partnerEmail => 'メールアドレス';

  @override
  String get partnerAddress => '住所';

  @override
  String get partnerPaymentTerms => '取引条件';

  @override
  String get partnerNotes => '備考';

  @override
  String get partnerSave => '保存';

  @override
  String get partnerValidationRequired => '取引先名を入力してください';

  @override
  String get soTitle => '受注';

  @override
  String get soNew => '受注を作成';

  @override
  String get soEmpty => '受注がまだありません';

  @override
  String get soEmptyBody => '右下のボタンから受注を作成できます。';

  @override
  String get soNeedsWarehouse => '倉庫がありません';

  @override
  String get soCustomerName => '顧客名';

  @override
  String get soWarehouse => '出庫倉庫';

  @override
  String get soRequestedShipDate => '出荷希望日';

  @override
  String get soLinesTitle => '明細';

  @override
  String get soAddLine => '明細を追加';

  @override
  String get soNote => '備考';

  @override
  String get soCustomerRequired => '顧客名を入力してください';

  @override
  String get soLineRequired => '明細を1件以上追加してください';

  @override
  String get soCreate => '作成';

  @override
  String get soLineJan => 'JANコード';

  @override
  String get soLineProductName => '商品名';

  @override
  String get soLineQuantity => '数量';

  @override
  String get soLineUnitPrice => '単価';

  @override
  String get soTotalAmount => '金額';

  @override
  String get soSubmit => '提出';

  @override
  String get soSubmitted => '受注を提出しました';

  @override
  String get soApprove => '承認';

  @override
  String get soApproveQ => 'この受注を承認しますか？';

  @override
  String get soApproved => '受注を承認しました';

  @override
  String get soReject => '却下';

  @override
  String get soRejectQ => 'この受注を却下しますか？';

  @override
  String get soRejected => '受注を却下しました';

  @override
  String get soCancelAction => '受注を取消';

  @override
  String get soCancelBody => 'この受注を取り消しますか？';

  @override
  String get soCancelled => '受注を取り消しました';

  @override
  String get soComplete => '完了にする';

  @override
  String get soCompleteQ => 'この受注を完了にしますか？在庫は移動しません。';

  @override
  String get soCompleted => '受注を完了にしました';

  @override
  String get soStatusDraft => '下書き';

  @override
  String get soStatusSubmitted => '提出済み';

  @override
  String get soStatusApproved => '承認済み';

  @override
  String get soStatusRejected => '却下';

  @override
  String get soStatusCancelled => '取消';

  @override
  String get soStatusCompleted => '完了';

  @override
  String get poTitle => '発注';

  @override
  String get poNew => '発注を作成';

  @override
  String get poEmpty => '発注がまだありません';

  @override
  String get poEmptyBody => '右下のボタンから発注を作成できます。';

  @override
  String get poNeedsWarehouse => '倉庫がありません';

  @override
  String get poSupplierName => '仕入先名';

  @override
  String get poWarehouse => '入庫倉庫';

  @override
  String get poExpectedDate => '納期予定';

  @override
  String get poLinesTitle => '明細';

  @override
  String get poAddLine => '明細を追加';

  @override
  String get poNote => '備考';

  @override
  String get poSupplierRequired => '仕入先名を入力してください';

  @override
  String get poLineRequired => '明細を1件以上追加してください';

  @override
  String get poCreate => '作成';

  @override
  String get poLineJan => 'JANコード';

  @override
  String get poLineProductName => '商品名';

  @override
  String get poLineQuantity => '数量';

  @override
  String get poLineUnitPrice => '単価';

  @override
  String get poTotalAmount => '金額';

  @override
  String get poSubmit => '提出';

  @override
  String get poSubmitted => '発注を提出しました';

  @override
  String get poApprove => '承認';

  @override
  String get poApproveQ => 'この発注を承認しますか？';

  @override
  String get poApproved => '発注を承認しました';

  @override
  String get poReject => '却下';

  @override
  String get poRejectQ => 'この発注を却下しますか？';

  @override
  String get poRejected => '発注を却下しました';

  @override
  String get poCancelAction => '発注を取消';

  @override
  String get poCancelBody => 'この発注を取り消しますか？';

  @override
  String get poCancelled => '発注を取り消しました';

  @override
  String get poComplete => '完了にする';

  @override
  String get poCompleteQ => 'この発注を完了にしますか？在庫は移動しません。';

  @override
  String get poCompleted => '発注を完了にしました';

  @override
  String get poCreateDeliveryPlan => '入荷予定を作成';

  @override
  String get poCreateDeliveryPlanQ => 'この発注から入荷予定を作成しますか？';

  @override
  String poDeliveryPlanCreated(int lines) {
    return '入荷予定を作成しました（明細 $lines 件）';
  }

  @override
  String get poOpenDeliveryPlan => '入荷予定を開く';

  @override
  String get poStatusDraft => '下書き';

  @override
  String get poStatusSubmitted => '提出済み';

  @override
  String get poStatusApproved => '承認済み';

  @override
  String get poStatusRejected => '却下';

  @override
  String get poStatusCancelled => '取消';

  @override
  String get poStatusCompleted => '完了';

  @override
  String get productsTitle => '商品ライブラリー';

  @override
  String get productsShowInactive => '休眠・提供終了も表示';

  @override
  String get productsSearchHint => '商品名またはJANコードで検索';

  @override
  String get productsEmpty => '商品がまだありません';

  @override
  String get productsEmptyBody =>
      '「ファイルから登録」（自社のExcelなど）、「価格台帳から取り込む」、または右下の＋から1件ずつ登録できます。';

  @override
  String get productActive => '有効';

  @override
  String get productInactive => '無効';

  @override
  String get productDeactivateQ => 'この商品を休眠にしますか？';

  @override
  String get productDeactivateBody =>
      '休眠にすると、入荷・出荷などの操作でこの商品を選べなくなります。いつでも取扱中に戻せます。';

  @override
  String get productDeactivateAction => '休眠にする';

  @override
  String get productNewTitle => '商品を登録';

  @override
  String get productEditTitle => '商品を編集';

  @override
  String get productJanCode => 'JANコード';

  @override
  String get productName => '商品名';

  @override
  String get productCategory => 'カテゴリ';

  @override
  String get productPrice => '価格';

  @override
  String get productSave => '保存';

  @override
  String get productValidationRequired => 'JANコードと商品名を入力してください';

  @override
  String get dashTodayTasks => '今日の作業';

  @override
  String get taskPackingWait => '梱包待ち';

  @override
  String get taskShippingWait => '出荷待ち';

  @override
  String get searchTitle => '検索';

  @override
  String get searchHint => 'JAN・伝票番号・取引先名で検索';

  @override
  String get searchNoQuery => '入荷・出荷・移動の番号や商品名で横断検索できます。';

  @override
  String get searchEmpty => '一致する結果がありません';

  @override
  String get searchEmptyBody => '別のキーワードでお試しください。';

  @override
  String get searchKindStock => '商品';

  @override
  String get searchKindDelivery => '入荷予定';

  @override
  String get searchKindShipment => '出荷';

  @override
  String get searchKindPickList => 'ピッキング';

  @override
  String get searchKindTransfer => '倉庫間移動';

  @override
  String get userMgmtTitle => 'ユーザー管理';

  @override
  String get userMgmtEmpty => 'ユーザーがまだいません';

  @override
  String get userMgmtEmptyBody => 'メンバーが初めてサインインすると、ここに表示されます。';

  @override
  String get userMgmtAddRole => 'ロールを追加';

  @override
  String get userMgmtNoRoles => 'ロール未割り当て';

  @override
  String get userMgmtAllRolesHeld => 'このユーザーはすべてのロールを持っています。';

  @override
  String get userMgmtRemoveRoleTitle => 'ロールを削除しますか？';

  @override
  String userMgmtRemoveRoleBody(String role, String name) {
    return '$name から $role を削除しますか？';
  }

  @override
  String get userMgmtRemoveRoleAction => '削除';

  @override
  String get userMgmtWarehousesLabel => '倉庫アクセス';

  @override
  String get userMgmtAddWarehouse => '倉庫を追加';

  @override
  String get userMgmtNoWarehouses =>
      '倉庫が割り当てられていません（システム管理者は全倉庫、それ以外はどの倉庫にもアクセスできません）';

  @override
  String get userMgmtAllWarehousesHeld => 'このユーザーはすべての倉庫にアクセスできます。';

  @override
  String get userMgmtRemoveWarehouseTitle => '倉庫アクセスを削除しますか？';

  @override
  String userMgmtRemoveWarehouseBody(String warehouse, String name) {
    return '$name から $warehouse を削除しますか？';
  }

  @override
  String get userMgmtRemoveWarehouseAction => '削除';

  @override
  String get connectorsTitle => 'コネクタ';

  @override
  String get connectorsEmpty => '登録されたコネクタがありません';

  @override
  String get connectorsEmptyBody => '登録された外部システムがここに表示されます。';

  @override
  String get connectorNoAdapterYet => 'まだ連携処理は実装されていません。この登録だけでは同期は行われません。';

  @override
  String get connectorEnabled => '有効';

  @override
  String get connectorDisabled => '無効';

  @override
  String get connectorNeverRun => '実行履歴なし';

  @override
  String get aiReviewTitle => 'AIレビュー';

  @override
  String get aiReviewEmpty => 'レビュー待ちはありません';

  @override
  String get aiReviewEmptyBody => 'AIが抽出した結果は、承認または却下されるまでここに表示されます。';

  @override
  String aiReviewLinesCount(int count) {
    return '$count 件の明細を抽出';
  }

  @override
  String aiReviewConfidence(String percent) {
    return '信頼度 $percent%';
  }

  @override
  String get aiReviewConfirm => '承認';

  @override
  String get aiReviewReject => '却下';

  @override
  String get aiReviewRejectTitle => 'この結果を却下しますか？';

  @override
  String get aiReviewRejectHint => '理由（任意）';

  @override
  String get aiReviewConfirmed => '承認しました';

  @override
  String get aiReviewRejected => '却下しました';

  @override
  String get featPutaway => '棚入れ';

  @override
  String get featPutawayDesc => '入荷済みの在庫をロケーションに割り当てる';

  @override
  String get nextStepPutaway => '棚入れへ';

  @override
  String get nextStepPacking => '梱包へ';

  @override
  String get nextStepInspection => '検品へ';

  @override
  String get putawayTitle => '棚入れ';

  @override
  String get putawayNeedsWarehouse => '倉庫を選択してください';

  @override
  String get putawayNeedsWarehouseBody =>
      '棚入れは1つの倉庫の中で行う作業です。上部の倉庫切替から対象倉庫を選んでください。';

  @override
  String get putawayLocationsOff => 'この倉庫はロケーション管理なし';

  @override
  String get putawayLocationsOffBody =>
      'ロケーション（棚）を使わない倉庫では棚入れ作業はありません。倉庫設定でロケーション管理を有効にすると、この一覧に作業が表示されます。';

  @override
  String get putawayEmpty => '棚入れ待ちはありません';

  @override
  String get putawayEmptyBody => '入荷した在庫はすべてロケーションに割り当て済みです。';

  @override
  String putawayPendingCount(int count) {
    return '$count 品目';
  }

  @override
  String get putawayQueueHint => '入荷済みでロケーション未割り当ての在庫です。タップして棚をスキャンしてください。';

  @override
  String get putawayPendingLabel => '棚入れ待ち';

  @override
  String get putawayNoSuggestion => '推奨ロケーションなし';

  @override
  String putawaySuggested(String code) {
    return '推奨: $code';
  }

  @override
  String get putawayScanLocation => 'ロケーションをスキャン';

  @override
  String get putawayScanLocationHint => '棚のバーコードをスキャン';

  @override
  String putawayBinNotFound(String code) {
    return 'この倉庫に「$code」というロケーションはありません';
  }

  @override
  String putawayBinInactive(String code) {
    return '$code は使用停止中のロケーションです';
  }

  @override
  String get putawayBinCurrent => '現在の在庫';

  @override
  String get putawayBinEmpty => '空です';

  @override
  String get putawayThisTime => '今回入れる数量';

  @override
  String putawayOfPending(int pending) {
    return '/ 残 $pending';
  }

  @override
  String get putawayQuantityRequired => '数量を1以上で入力してください';

  @override
  String putawayQuantityTooLarge(int max) {
    return '棚入れ待ちは $max までです';
  }

  @override
  String get putawayConfirm => '棚入れを確定';

  @override
  String putawayConfirmed(int quantity, String bin, int pendingAfter) {
    return '$bin に $quantity 入れました（残 $pendingAfter）';
  }

  @override
  String get actionOk => 'OK';

  @override
  String scanWrongItem(String expected) {
    return '別の商品です（対象: $expected）';
  }

  @override
  String scanExpecting(String expected) {
    return '対象: $expected を枠内に合わせてください';
  }

  @override
  String get scanNothingYet => 'まだ読み取りがありません';

  @override
  String scanAcceptedCount(int count) {
    return '$count 件読み取り';
  }

  @override
  String get scanResultOk => 'OK';

  @override
  String get scanResultDuplicate => '重複（無視しました）';

  @override
  String get scanResultNg => 'NG';

  @override
  String get scanManualEntry => '手動入力';

  @override
  String get scanManualEntryHint => 'JAN / バーコード';

  @override
  String get scanDone => '完了';

  @override
  String get pickScanToConfirm => '数量を確定するには対象のJANをスキャンしてください';

  @override
  String get pickScanned => 'スキャン確認済み';

  @override
  String get pickScanAction => 'スキャン';

  @override
  String get taskInboundPlanned => '入荷予定';

  @override
  String get actionEdit => '編集';

  @override
  String get autopackAction => '箱数を自動計算';

  @override
  String autopackTotal(int total) {
    return '総数量 $total';
  }

  @override
  String get autopackPerCarton => '1箱あたりの数量';

  @override
  String get autopackHint => '1箱に入る数量を入力すると、必要な箱数を計算します。';

  @override
  String autopackBoxes(int boxes) {
    return '箱数 $boxes';
  }

  @override
  String autopackEven(int per) {
    return '全箱 $per 個';
  }

  @override
  String autopackSplit(int full, int per, int last) {
    return '$full 箱 × $per 個 ＋ 最終箱 $last 個';
  }

  @override
  String get autopackConfirm => 'この箱数で作成';

  @override
  String autopackDone(int boxes, int per) {
    return '$boxes 箱を作成しました（1箱 $per 個）';
  }

  @override
  String get printCartonLabels => '箱ラベルを印刷（全箱）';

  @override
  String get printThisLabel => '箱ラベル';

  @override
  String get shipmentParcelsAction => '出荷ロット履歴';

  @override
  String get shipmentParcelsTitle => '出荷ロット履歴';

  @override
  String get shipmentParcelsEmpty => 'まだ出荷されていません';

  @override
  String get shipmentParcelsEmptyBody => '出荷を確定すると、実際に出たロット・シリアルがここに表示されます。';

  @override
  String get shipmentParcelReversalTag => '取消分';

  @override
  String get shipLogisticsSection => '配送情報';

  @override
  String get shipLogisticsUnset => '未入力';

  @override
  String get shipWeight => '重量';

  @override
  String shipWeightKg(double kg) {
    final intl.NumberFormat kgNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String kgString = kgNumberFormat.format(kg);

    return '$kgString kg';
  }

  @override
  String get shipWeightInvalid => '重量は0以上の数値で入力してください';

  @override
  String get shipCarrier => '配送会社';

  @override
  String get shipTracking => '送り状番号';

  @override
  String get auditEventAiAnalysisCompleted => 'AI解析完了';

  @override
  String get auditEventAiConfirmed => 'AI結果を承認';

  @override
  String get auditEventAiRejected => 'AI結果を却下';

  @override
  String get auditEventAttachmentUploaded => '写真を添付';

  @override
  String get auditEventCountCancelled => '棚卸を中止';

  @override
  String get auditEventCountCompleted => '棚卸を確定';

  @override
  String get auditEventCountStarted => '棚卸を開始';

  @override
  String get auditEventInspectionConfirmed => '検品確定';

  @override
  String get auditEventInspectionStarted => '検品開始';

  @override
  String get auditEventInventoryAdjusted => '在庫調整';

  @override
  String get auditEventPartnerCreated => '取引先を登録';

  @override
  String get auditEventPartnerUpdated => '取引先を更新';

  @override
  String get auditEventPickListCancelled => 'ピッキング中止';

  @override
  String get auditEventPickListCompleted => 'ピッキング完了';

  @override
  String get auditEventPickListStarted => 'ピッキング開始';

  @override
  String get auditEventProductCreated => '商品を登録';

  @override
  String get auditEventProductUpdated => '商品を更新';

  @override
  String get auditEventPurchaseOrderApproved => '発注を承認';

  @override
  String get auditEventPurchaseOrderCancelled => '発注をキャンセル';

  @override
  String get auditEventPurchaseOrderCompleted => '発注を完了';

  @override
  String get auditEventPurchaseOrderCreated => '発注を作成';

  @override
  String get auditEventPurchaseOrderRejected => '発注を却下';

  @override
  String get auditEventPurchaseOrderSubmitted => '発注を申請';

  @override
  String get auditEventPutawayConfirmed => '棚入れ確定';

  @override
  String get auditEventReceivingCancelled => '入荷取消';

  @override
  String get auditEventReceivingConfirmed => '入荷確定';

  @override
  String get auditEventReportDeleted => 'レポートを削除';

  @override
  String get auditEventReportSaved => 'レポートを保存';

  @override
  String get auditEventSalesOrderApproved => '受注を承認';

  @override
  String get auditEventSalesOrderCancelled => '受注をキャンセル';

  @override
  String get auditEventSalesOrderCompleted => '受注を完了';

  @override
  String get auditEventSalesOrderCreated => '受注を作成';

  @override
  String get auditEventSalesOrderRejected => '受注を却下';

  @override
  String get auditEventSalesOrderSubmitted => '受注を申請';

  @override
  String get auditEventShipmentAutopacked => '箱を自動作成';

  @override
  String get auditEventShipmentCancelled => '出荷を取消';

  @override
  String get auditEventShipmentCompleted => '出荷確定';

  @override
  String get auditEventShipmentLogisticsSet => '配送情報を設定';

  @override
  String get auditEventTransferApproved => '倉庫間移動を承認';

  @override
  String get auditEventTransferCancelled => '倉庫間移動を中止';

  @override
  String get auditEventTransferCreated => '倉庫間移動を作成';

  @override
  String get auditEventTransferPickingStarted => '移動ピッキング開始';

  @override
  String get auditEventTransferReceived => '倉庫間移動を受領';

  @override
  String get auditEventTransferReceivingStarted => '移動受入開始';

  @override
  String get auditEventTransferRejected => '倉庫間移動を却下';

  @override
  String get auditEventTransferShipped => '倉庫間移動を出庫';

  @override
  String get auditEventTransferSubmitted => '倉庫間移動を申請';

  @override
  String get auditEventUserRoleAssigned => 'ロールを付与';

  @override
  String get auditEventUserRoleRevoked => 'ロールを削除';

  @override
  String get auditEventUserWarehouseAssigned => '倉庫アクセスを付与';

  @override
  String get auditEventUserWarehouseRevoked => '倉庫アクセスを削除';

  @override
  String get auditEventWorkOrderCancelled => '流通加工を中止';

  @override
  String get auditEventWorkOrderCompleted => '作業指示を完了';

  @override
  String get auditEventWorkOrderCreated => '作業指示を作成';

  @override
  String get auditEventWorkOrderStarted => '作業指示を開始';

  @override
  String get dashNotificationsTitle => '通知';

  @override
  String get dashNotificationsEmpty => '対応が必要な通知はありません';

  @override
  String notifCount(int count) {
    return '$count 件';
  }

  @override
  String get notifFailedInspection => '検品NG';

  @override
  String get notifOutstandingPlans => '入荷待ち';

  @override
  String get notifPutawayPending => '棚入れ待ち';

  @override
  String get notifOpenPicking => 'ピック待ち';

  @override
  String get sidebarCollapse => 'メニューを折りたたむ';

  @override
  String get sidebarExpand => 'メニューを展開';

  @override
  String get menuFilter => 'メニューを絞り込む';

  @override
  String get menuFilterNoMatch => '該当する項目がありません';

  @override
  String get unknownLocation => 'この画面は見つかりませんでした。メニューから選び直してください。';

  @override
  String get close => '閉じる';

  @override
  String get shortcutsTitle => 'キーボードショートカット';

  @override
  String get shortcutsHelp => 'キーボードショートカットを表示';

  @override
  String get shortcutFocusScan => 'スキャン欄にカーソルを移動';

  @override
  String get shortcutToggleSidebar => 'メニューの折りたたみを切り替え';

  @override
  String get shortcutGlobalSearch => '横断検索を開く';

  @override
  String get shortcutSwitchTab => 'N番目のタブに切り替え';

  @override
  String get shortcutShowHelp => 'この一覧を表示';

  @override
  String get productSku => '品番（SKU）';

  @override
  String get productSkuHint => '社内品番（任意）';

  @override
  String get productTracking => '追跡区分';

  @override
  String get trackUntracked => '追跡なし';

  @override
  String get trackLot => 'ロット';

  @override
  String get trackSerial => 'シリアル';

  @override
  String get trackLotAndSerial => 'ロット＋シリアル';

  @override
  String get trackExpiry => '有効期限';

  @override
  String get productBaseUnit => '基本単位';

  @override
  String get productRequiresInspection => '入荷検品を必須にする';

  @override
  String get productRequiresInspectionHint =>
      'オンにすると、入荷時にこの商品は検品待ち（QC_PENDING）として保留され、検品完了までピッキング・出荷できません。';

  @override
  String get productPickingRule => 'ピッキング順序';

  @override
  String get productPickingRuleHint => '在庫からどの順で取るかの初期設定です。倉庫ごとの上書きは別途設定できます。';

  @override
  String get pickRuleFifo => '先入先出（FIFO）';

  @override
  String get pickRuleFefo => '期限が近い順（FEFO）';

  @override
  String get pickRuleLifo => '後入先出（LIFO）';

  @override
  String get pickRuleManual => '都度選択（MANUAL）';

  @override
  String productCodeCount(int count) {
    return 'コード $count 件';
  }

  @override
  String productPackUnit(String code, String factor, String base) {
    return '$code = $factor$base';
  }

  @override
  String productScanAlreadyUsed(String name) {
    return 'このコードは「$name」に登録済みです';
  }

  @override
  String get stockPositionTitle => '在庫内訳';

  @override
  String get stockAvailable => '引当可能';

  @override
  String get stockReserved => '予約済み';

  @override
  String get stockAllocated => '引当済み';

  @override
  String get stockUnavailable => '出荷不可';

  @override
  String get stockOverPromised => '予約が引当可能数を超えています';

  @override
  String get stockNotLinkedToProduct => 'このJANは商品ライブラリーに未登録です';

  @override
  String stockPositionLot(String code) {
    return 'ロット $code';
  }

  @override
  String get stockPositionNoParcels => '内訳はまだありません';

  @override
  String get productDetailTitle => '商品詳細';

  @override
  String get productEdit => '編集';

  @override
  String get productBarcodesSection => 'バーコード';

  @override
  String get productBarcodeAdd => 'コードを追加';

  @override
  String get productBarcodePrimary => '主コード';

  @override
  String get productBarcodeType => '種別';

  @override
  String get productBarcodeUnit => '単位（任意）';

  @override
  String productBarcodeQtyPerScan(String qty) {
    return '1スキャン = $qty';
  }

  @override
  String get productBarcodeRemoveQ => 'このコードを削除しますか？';

  @override
  String get productBarcodeRemoveBody => 'このコードではスキャンできなくなります。商品自体は残ります。';

  @override
  String get productBarcodeEmpty => 'コードがまだありません';

  @override
  String get productUnitsSection => '単位';

  @override
  String get productUnitAdd => '単位を追加';

  @override
  String get productUnitFactor => '換算数';

  @override
  String get productUnitBase => '基本';

  @override
  String get productUnitRemoveQ => 'この単位を削除しますか？';

  @override
  String get productUnitRemoveBody =>
      'このパック単位は選べなくなります。基本単位、またはバーコードが参照している単位は削除できません。';

  @override
  String get productLotsSection => 'ロット';

  @override
  String get productLotsEmpty => 'ロットの記録はまだありません';

  @override
  String productLotExpiryOn(String date) {
    return '期限 $date';
  }

  @override
  String productLotDaysLeft(int days) {
    return 'あと$days日';
  }

  @override
  String get productLotExpired => '期限切れ';

  @override
  String productLotSerialCount(int count) {
    return 'シリアル $count 件';
  }

  @override
  String get productSerialsSection => 'シリアル';

  @override
  String get productSerialsEmpty => 'シリアルの記録はまだありません';

  @override
  String get productSerialFilterAll => 'すべて';

  @override
  String get serialInStock => '在庫あり';

  @override
  String get serialShipped => '出荷済';

  @override
  String get serialReturned => '返品';

  @override
  String get serialScrapped => '廃棄';

  @override
  String get serialHold => '保留';

  @override
  String get productSerialChangeStatus => 'ステータスを変更';

  @override
  String get productSerialStatus => 'ステータス';

  @override
  String get productSerialNote => 'メモ（任意）';

  @override
  String get whpSection => 'この倉庫での設定';

  @override
  String get whpNone => 'この倉庫には専用の設定がありません';

  @override
  String get whpNoWarehouse => '倉庫を選ぶと設定できます';

  @override
  String get whpEdit => '設定する';

  @override
  String get whpDefaultLocation => '既定ロケーション';

  @override
  String get whpDefaultLocationHint => 'ラックのコード（空欄で解除）';

  @override
  String get whpMinStock => '最小在庫';

  @override
  String get whpReorderPoint => '発注点';

  @override
  String get whpMaxStock => '最大在庫';

  @override
  String get whpPickPriority => 'ピッキング優先度';

  @override
  String get whpPutawayRule => '格納ルール';

  @override
  String get putawayManual => '手動';

  @override
  String get putawayFixed => '固定ロケーション';

  @override
  String get putawayConsolidate => '同じ品にまとめる';

  @override
  String get putawayNearestEmpty => '最も近い空き';

  @override
  String get whpLeadTime => 'リードタイム（日）';

  @override
  String get whpSupplier => '優先仕入先';

  @override
  String get whpClear => 'この倉庫の設定を削除';

  @override
  String get whpClearQ => 'この倉庫の設定を削除しますか？';

  @override
  String get whpClearBody => '既定ロケーションと発注点がなくなり、補充提案にも出なくなります。';

  @override
  String get whpNeedsReorder => '発注点を下回っています';

  @override
  String get featExpiringLots => '期限管理';

  @override
  String get featExpiringLotsDesc => '期限が近い・切れたロットを一覧';

  @override
  String get featReservations => '予約・引当';

  @override
  String get featReservationsDesc => '受注などのために確保した在庫と、その引当先';

  @override
  String get featLocations => 'ロケーション';

  @override
  String get featLocationsDesc => 'ゾーン・通路・ラック・棚の階層と種別';

  @override
  String get featReplenishment => '補充提案';

  @override
  String get featReplenishmentDesc => '発注点を下回った商品と発注数の目安';

  @override
  String get featStockReconciliation => '在庫整合性チェック';

  @override
  String get featStockReconciliationDesc => '在庫水準と実在庫のズレを確認';

  @override
  String get expiryTitle => '期限管理';

  @override
  String expiryHorizon(int days) {
    return '$days日以内';
  }

  @override
  String get expiryEmpty => '期限が近いロットはありません';

  @override
  String get expiryEmptyBody => 'この期間に期限を迎えるロットはありません。期間を広げると先の分も確認できます。';

  @override
  String expiryExpiredCount(int count) {
    return '期限切れ $count 件';
  }

  @override
  String expirySoonCount(int count) {
    return '期限間近 $count 件';
  }

  @override
  String get reservationsTitle => '予約・引当';

  @override
  String get reservationsEmpty => '予約はありません';

  @override
  String get reservationsEmptyBody => '受注や出荷のために確保された在庫がここに並びます。';

  @override
  String get reservationStatusActive => '有効';

  @override
  String get reservationStatusFulfilled => '出荷済';

  @override
  String get reservationStatusReleased => '解放済';

  @override
  String get reservationStatusAll => 'すべて';

  @override
  String get reservationLapsed => '期限切れ';

  @override
  String reservationFor(String type, String id) {
    return '$type $id';
  }

  @override
  String get refSalesOrder => '受注';

  @override
  String get refShipment => '出荷';

  @override
  String get refTransfer => '移動';

  @override
  String get refWorkOrder => '作業指示';

  @override
  String get refManual => '手動';

  @override
  String reservationQuantity(String qty) {
    return '予約 $qty';
  }

  @override
  String reservationAllocated(String qty) {
    return '引当済 $qty';
  }

  @override
  String reservationUnallocated(String qty) {
    return '未引当 $qty';
  }

  @override
  String reservationFulfilled(String qty) {
    return '出荷済 $qty';
  }

  @override
  String get reservationRelease => '解放';

  @override
  String get reservationReleaseQ => 'この予約を解放しますか？';

  @override
  String get reservationReleaseBody => '確保していた在庫が引当可能に戻り、引当先も取り消されます。記録は残ります。';

  @override
  String get reservationFulfil => '出荷済みにする';

  @override
  String get reservationFulfilTitle => '出荷済みとして記録する';

  @override
  String get reservationFulfilBody =>
      '在庫は動かしません。出荷の記録は別にあり、ここでは約束が果たされたことだけを記録します。';

  @override
  String get reservationFulfilQuantity => '数量';

  @override
  String get reservationAllocationsTitle => '引当先';

  @override
  String get reservationNoAllocations => '引当先はまだ決まっていません';

  @override
  String get overAllocatedTitle => '引当超過';

  @override
  String get overAllocatedBody => '在庫が引当より減っています。出荷が先に取ったためで、引当の解放か在庫の補充が必要です。';

  @override
  String overAllocatedRow(String quantity, String allocated, String over) {
    return '在庫 $quantity / 引当 $allocated（超過 $over）';
  }

  @override
  String get stockReconciliationTitle => '在庫整合性チェック';

  @override
  String get stockReconciliationEmpty => 'ズレはありません';

  @override
  String get stockReconciliationEmptyBody => '在庫水準と実在庫は一致しています。';

  @override
  String get stockReconciliationReasonUnlinked => '商品に紐付いていないJAN';

  @override
  String get stockReconciliationReasonDrift => '数量のズレ';

  @override
  String stockReconciliationLevels(int qty) {
    return '在庫水準 $qty';
  }

  @override
  String stockReconciliationUnits(int qty) {
    return '実在庫 $qty';
  }

  @override
  String stockReconciliationDrift(String diff) {
    return '差分 $diff';
  }

  @override
  String get locationsTitle => 'ロケーション';

  @override
  String get locationsEmpty => 'ロケーションがまだありません';

  @override
  String get locationsEmptyBody => 'ゾーンや棚を登録すると、ここに階層として表示されます。';

  @override
  String get locationsNoWarehouse => '倉庫を選ぶと表示できます';

  @override
  String get locationAdd => 'ロケーションを追加';

  @override
  String get locationCode => 'コード';

  @override
  String get locationName => '名称（任意）';

  @override
  String get locationType => '種別';

  @override
  String get locationParent => '親ロケーション（任意）';

  @override
  String get locationBarcode => 'ラベルのバーコード（任意）';

  @override
  String get locationShowInactive => '停止中も表示';

  @override
  String get binStockAction => 'ビン別在庫';

  @override
  String get binStockTitle => 'ビン別在庫';

  @override
  String get binStockEmpty => 'この倉庫にはロケーションがありません';

  @override
  String get binStockBinEmpty => '空';

  @override
  String binStockTotalUnits(int qty) {
    return '計 $qty 点';
  }

  @override
  String get locationPickable => 'ピッキング可';

  @override
  String get locationReceivable => '入荷可';

  @override
  String get locationShipping => '出荷';

  @override
  String get locationQuarantine => '隔離';

  @override
  String get locationVirtual => '仮想';

  @override
  String get locationInactive => '停止中';

  @override
  String locationOnHand(String qty) {
    return '在庫 $qty';
  }

  @override
  String get locTypeStorage => '保管';

  @override
  String get locTypePicking => 'ピッキング';

  @override
  String get locTypeReceiving => '入荷';

  @override
  String get locTypeQc => '検品';

  @override
  String get locTypePacking => '梱包';

  @override
  String get locTypeShipping => '出荷';

  @override
  String get locTypeQuarantine => '隔離';

  @override
  String get locTypeDamaged => '破損';

  @override
  String get locTypeReturn => '返品';

  @override
  String get locTypeTransit => '移動中';

  @override
  String get locTypeVirtual => '仮想';

  @override
  String get replenishmentTitle => '補充提案';

  @override
  String get replenishmentEmpty => '補充が必要な商品はありません';

  @override
  String get replenishmentEmptyBody => '発注点を設定した商品が、いずれも発注点を上回っています。';

  @override
  String replenishmentSuggest(String qty) {
    return '発注目安 $qty';
  }

  @override
  String replenishmentShortfall(String qty) {
    return '発注点まで $qty';
  }

  @override
  String replenishmentBlocked(String qty) {
    return 'うち出荷不可 $qty';
  }

  @override
  String replenishmentLeadTime(int days) {
    return 'リードタイム $days日';
  }

  @override
  String get replenishmentNoWarehouse => '倉庫を選ぶと表示できます';

  @override
  String get exceptionsTitle => '例外・不一致';

  @override
  String get exceptionsEmpty => '未処理の例外はありません';

  @override
  String get exceptionsEmptyBody => '入荷・検品・格納で不一致が出ると、ここに並びます。';

  @override
  String get exceptionsNoWarehouse => '倉庫を選ぶと表示できます';

  @override
  String get exceptionsAllCategories => 'すべての工程';

  @override
  String get exceptionCategoryReceiving => '入荷';

  @override
  String get exceptionCategoryQc => '検品';

  @override
  String get exceptionCategoryPutaway => '格納';

  @override
  String get exceptionShowClosed => '対応済みも表示';

  @override
  String get exceptionSeverityBlocker => '要対応';

  @override
  String get exceptionSeverityWarning => '注意';

  @override
  String get exceptionSeverityInfo => '参考';

  @override
  String get exceptionAcknowledge => '確認した';

  @override
  String get exceptionAcknowledged => '確認済み';

  @override
  String get exceptionResolve => '対応を記録';

  @override
  String get exceptionResolved => '対応済み';

  @override
  String get exceptionCancelled => '取消';

  @override
  String get exceptionResolveTitle => '対応を記録する';

  @override
  String get exceptionResolutionLabel => '対応';

  @override
  String get exceptionResolutionAccepted => '受入（このまま確定）';

  @override
  String get exceptionResolutionSupplierClaim => '仕入先へ連絡';

  @override
  String get exceptionResolutionReturned => '返送した';

  @override
  String get exceptionResolutionScrapped => '廃棄した';

  @override
  String get exceptionResolutionCorrected => '入力を訂正した';

  @override
  String get exceptionResolutionRecounted => '再カウントした';

  @override
  String get exceptionResolutionNoAction => '対応不要';

  @override
  String get exceptionNoteLabel => 'メモ（任意）';

  @override
  String get exceptionNoteRequiredLabel => 'メモ（必須）';

  @override
  String get exceptionNoteHint => '何をしたかを書く';

  @override
  String get exceptionNoteRequired => 'この対応にはメモが必要です';

  @override
  String get exceptionStockNotMovedHint =>
      'ここでは対応の記録だけを残します。在庫を動かす場合は在庫調整から行ってください。';

  @override
  String exceptionQuantity(int qty) {
    return '数量 $qty';
  }

  @override
  String exceptionLot(String lot, String expiry) {
    return 'ロット $lot / 期限 $expiry';
  }

  @override
  String exceptionRaisedAt(String date) {
    return '$date 起票';
  }

  @override
  String exceptionOpenCount(int count) {
    return '未処理 $count 件';
  }

  @override
  String exceptionBlockerCount(int blockers, int open) {
    return '要対応 $blockers 件（未処理 $open 件）';
  }

  @override
  String get exceptionRaise => '例外を起票';

  @override
  String get exceptionRaiseTitle => '例外を起票する';

  @override
  String get exceptionRaiseType => '種類';

  @override
  String get exceptionRaiseJanCode => 'JANコード（任意）';

  @override
  String get exceptionRaiseQuantity => '数量（任意）';

  @override
  String get exceptionRaiseNoTypes => '起票できる種類がありません';

  @override
  String get exceptionCancel => '取り消す';

  @override
  String get exceptionCancelTitle => 'この例外を取り消しますか？';

  @override
  String get exceptionCancelBody => '誤って起票した場合に使います。対応の記録は残りません。';

  @override
  String get exceptionCancelReasonLabel => '理由（任意）';

  @override
  String get featExceptions => '例外対応';

  @override
  String get featExceptionsDesc => '入荷・検品・格納の不一致を確認して対応を記録する';

  @override
  String get heldStockTitle => '出荷できない在庫';

  @override
  String get heldStockEmpty => '出荷できない在庫はありません';

  @override
  String get heldStockEmptyBody => '検品待ち・保留・隔離・破損などの在庫はここに並びます。出荷はできません。';

  @override
  String get heldStockNoWarehouse => '倉庫を選ぶと表示できます';

  @override
  String get qcEffectTitle => '在庫への反映';

  @override
  String get qcEffectNothingMoved => '検品対象が検品待ち在庫になかったため、在庫は動いていません。';

  @override
  String get featHeldStock => '検品待ち在庫';

  @override
  String get featHeldStockDesc => '検品が終わるまで出荷できない在庫を確認する';

  @override
  String heldStockTotal(int units, int parcels) {
    return '合計 $units 点（$parcels 明細）が出荷できません';
  }

  @override
  String heldStockQuantity(int qty) {
    return '$qty 点';
  }

  @override
  String heldStockLot(String lot) {
    return 'ロット $lot';
  }

  @override
  String heldStockExpiry(String date) {
    return '期限 $date';
  }

  @override
  String heldStockDays(int days) {
    return '$days日経過';
  }

  @override
  String qcWillHold(int qty) {
    return '確定すると不合格 $qty 点は出荷できない在庫に移ります';
  }

  @override
  String qcEffectReleased(int qty) {
    return '合格 $qty 点を出荷可能にしました';
  }

  @override
  String qcEffectHeld(int qty, String status) {
    return '不合格 $qty 点を $status に移しました';
  }

  @override
  String qcEffectNotHeld(int qty) {
    return 'うち $qty 点は検品待ち在庫に無く、在庫は動いていません';
  }

  @override
  String get putawayNoSuggestionBody => 'この倉庫に置ける棚が見つかりません';

  @override
  String get putawayNoHeldBin => '出荷できない在庫を置ける棚（検品保留・破損など）がありません';

  @override
  String putawayLot(String lot) {
    return 'ロット $lot';
  }

  @override
  String get parcelAddTitle => 'パーセルを記録';

  @override
  String get parcelAdd => 'パーセル追加';

  @override
  String get parcelRemove => 'このパーセルを削除';

  @override
  String get parcelQuantity => '数量';

  @override
  String get parcelQuantityRequired => '数量を入力してください';

  @override
  String get parcelLot => 'ロット番号（任意）';

  @override
  String get parcelLotHint => '箱に書かれているロット';

  @override
  String get parcelExpiry => '期限（任意）';

  @override
  String get parcelExpiryNone => '未入力';

  @override
  String get parcelSerial => 'シリアル番号（任意）';

  @override
  String get parcelSerialHelp => 'シリアルを入れる場合は数量1';

  @override
  String get parcelSerialIsOne => 'シリアルは1点ごとに記録します';

  @override
  String get parcelLocation => '置いた場所（任意）';

  @override
  String get parcelLocationHint => '棚やエリアのコード';

  @override
  String get parcelDamaged => '到着時に破損していた';

  @override
  String get parcelDamagedHelp => '破損として記録します。出荷はできません。';

  @override
  String get parcelNote => 'メモ（任意）';

  @override
  String get parcelNoneYet => 'ロット・シリアル未記録';

  @override
  String get parcelAllAttributed => '全数記録済み';

  @override
  String parcelUnattributed(int qty) {
    return '未記録 $qty';
  }

  @override
  String parcelOverLine(int parcelled, int counted) {
    return 'パーセル合計 $parcelled が計上数 $counted を超えています';
  }

  @override
  String parcelLotShort(String lot) {
    return 'L:$lot';
  }

  @override
  String get receiptAddParcelTooltip => 'パーセルを追加';

  @override
  String get receiptDetailTitle => '入荷明細';

  @override
  String get receiptLineNoParcels => 'ロット・シリアル未記録';

  @override
  String get receiptParcelUnattributed => 'ロット未記録分';

  @override
  String get receiptUnlinkedTitle => '予定外の入荷';

  @override
  String get receiptUnlinkedBody => '発注明細に紐づかないパーセルです。';

  @override
  String receiptTotalUnits(int units) {
    return '合計 $units 点';
  }

  @override
  String receiptHeldUnits(int units) {
    return 'うち $units 点は出荷できません';
  }

  @override
  String receiptLinePlannedActual(int planned, int actual) {
    return '予定 $planned / 実績 $actual';
  }

  @override
  String receiptParcelLot(String lot) {
    return 'ロット $lot';
  }

  @override
  String receiptParcelExpiry(String date) {
    return '期限 $date';
  }

  @override
  String receiptParcelMovement(int id) {
    return '在庫履歴 #$id';
  }

  @override
  String get attachmentKindPhoto => '写真';

  @override
  String get attachmentKindDeliveryNote => '納品書';

  @override
  String get attachmentKindQcImage => '検品写真';

  @override
  String get attachmentKindDamage => '破損写真';

  @override
  String get attachmentKindDocument => '書類';

  @override
  String get attachmentKindLabel => 'ラベル';

  @override
  String get attachmentKindOther => 'その他';

  @override
  String get attachmentWithdraw => '取り下げ';

  @override
  String get attachmentWithdrawQ => 'この添付を取り下げますか？';

  @override
  String get attachmentWithdrawBody => '一覧からは外れますが、記録としては残ります。';

  @override
  String get attachmentWithdrawn => '添付を取り下げました';

  @override
  String get attachmentWithdrawnBadge => '取り下げ済み';

  @override
  String attachmentSize(int kb) {
    return '$kb KB';
  }

  @override
  String get attachmentNoCaption => '説明なし';

  @override
  String soApprovedWithReservations(int reserved) {
    return '受注を承認しました（引当 $reserved 件）';
  }

  @override
  String soApprovedWithSkips(int reserved, int skipped) {
    return '受注を承認しました（引当 $reserved 件・未引当 $skipped 件）';
  }

  @override
  String get soApprovalSkipDetail => '詳細';

  @override
  String get soSkippedLinesTitle => '引当できなかった明細';

  @override
  String get soSkipUnlinkedJan => '商品が未登録です';

  @override
  String soSkipInsufficientAvailable(int available, int requested) {
    return '在庫が不足しています（在庫 $available / 必要 $requested）';
  }

  @override
  String get soReservationsTitle => '引当状況';

  @override
  String get soReservationFulfilled => '出荷済み';

  @override
  String get soCreateShipment => '出荷を作成';

  @override
  String get soCreateShipmentQ => 'この受注から出荷を作成しますか？';

  @override
  String soShipmentCreated(int lines) {
    return '出荷を作成しました（明細 $lines 件）';
  }

  @override
  String get soOpenShipment => '出荷を開く';

  @override
  String get featWave => 'ウェーブピッキング';

  @override
  String get featWaveDesc => '複数の出荷をまとめて1回の巡回でピッキング';

  @override
  String get waveListTitle => 'ウェーブピッキング';

  @override
  String get waveEmpty => 'ウェーブがまだありません';

  @override
  String get waveEmptyBody => '複数の出荷をまとめて、一度の巡回でピッキングできます。';

  @override
  String get waveCreate => 'ウェーブを作成';

  @override
  String get waveChooseShipments => '出荷を選択（複数可）';

  @override
  String get waveNoShipments => '対象の出荷がありません';

  @override
  String get waveSelectAtLeastOne => '出荷を1件以上選択してください';

  @override
  String waveCreated(String code, int lists) {
    return 'ウェーブ $code を作成しました（$lists 件の出荷）';
  }

  @override
  String waveCreatedWithSkips(String code, int lists, int skipped) {
    return 'ウェーブ $code を作成しました（$lists 件・対象外 $skipped 件）';
  }

  @override
  String get waveStatusOpen => '未着手';

  @override
  String get waveStatusPicking => '作業中';

  @override
  String get waveStatusDone => '完了';

  @override
  String get waveStatusCancelled => '取消';

  @override
  String waveListsProgress(int picked, int total) {
    return '$picked / $total 明細';
  }

  @override
  String get waveUnassigned => '未担当';

  @override
  String get waveAssignToMe => '自分が担当する';

  @override
  String get waveUnassign => '担当を解除';

  @override
  String get waveViewSheet => 'ピッキング表を見る';

  @override
  String get waveSheetTitle => 'ピッキング表';

  @override
  String get waveSheetEmpty => 'ピッキング可能な明細がありません';

  @override
  String waveSheetTotalUnits(int total) {
    return '合計 $total 点';
  }

  @override
  String waveSheetForOrders(int count) {
    return '$count 件の出荷向け';
  }

  @override
  String get waveShortfallTitle => '不足分';

  @override
  String waveShortfallUnits(int short) {
    return '$short 点不足';
  }

  @override
  String get waveLists => '含まれる出荷';

  @override
  String get waveComplete => 'ウェーブを完了';

  @override
  String get waveCompleteQ => 'このウェーブを完了しますか？含まれる出荷はすべて確定します。';

  @override
  String waveCompleted(int count) {
    return 'ウェーブを完了しました（$count 件）';
  }

  @override
  String get waveIncomplete => '未ピックの明細が残っています';

  @override
  String get waveCancelAction => 'ウェーブを取消';

  @override
  String get waveCancelQ => 'このウェーブを取り消しますか？含まれる出荷は解放され、記録済みのピックはそのまま残ります。';

  @override
  String get waveCancelled => 'ウェーブを取り消しました';

  @override
  String get featDemand => '受注残・発注';

  @override
  String get featDemandDesc => '注文に在庫を引当て、足りない分をまとめて発注';

  @override
  String get demandTitle => '受注残・発注';

  @override
  String get demandEmpty => '待っている注文はありません';

  @override
  String get demandEmptyBody => '承認済みの受注のうち、在庫が足りずに引当できなかった分がここに集まります。';

  @override
  String get demandFillAll => '在庫からすべて引当';

  @override
  String get demandFillAllQ => '空いている在庫を、承認の古い注文から順に引当てます。よろしいですか？';

  @override
  String get demandNothingToFill => '引当できる在庫がありません';

  @override
  String demandFilled(int units) {
    return '$units 個を引当しました';
  }

  @override
  String demandPoCreated(int links) {
    return '発注を作成しました（$links 件の注文に紐付け）';
  }

  @override
  String demandCreatePo(int count) {
    return '発注を作成（$count 品目）';
  }

  @override
  String get demandBackordered => '受注残';

  @override
  String get demandCanFillNow => '今すぐ引当可';

  @override
  String get demandIncoming => '入荷予定';

  @override
  String get demandToPurchase => '要発注';

  @override
  String get demandAvailable => '空き在庫';

  @override
  String demandNeedsPurchase(int count) {
    return '要発注 $count';
  }

  @override
  String demandFillable(int count) {
    return '引当可 $count';
  }

  @override
  String get demandCovered => '手配済み';

  @override
  String demandFillNow(int count) {
    return '在庫から引当（$count）';
  }

  @override
  String demandWaitingOrders(int count) {
    return '待っている注文 $count 件';
  }

  @override
  String demandLineStatus(
      int ordered, int promised, int backordered, int onOrder) {
    return '受注 $ordered ・引当 $promised ・残 $backordered ・発注中 $onOrder';
  }

  @override
  String get demandLineFill => 'この注文に引当';

  @override
  String get demandLineFillQuantity => '引当数';

  @override
  String demandLineFillMax(int max) {
    return '最大 $max';
  }

  @override
  String get demandPoTitle => '受注残から発注';

  @override
  String get demandPoHint => '数量は要発注数が初期値です。少なく発注しても構いません — 足りない分は別の手配で補えます。';

  @override
  String demandPoLineHint(int backordered, int toPurchase) {
    return '受注残 $backordered ・要発注 $toPurchase';
  }

  @override
  String get demandQuantity => '発注数';

  @override
  String get demandOrdered => '受注';

  @override
  String get demandPromised => '引当済';

  @override
  String get demandShipped => '出荷済';

  @override
  String soSkipPartial(int reserved, int backordered) {
    return '引当 $reserved ・受注残 $backordered';
  }

  @override
  String soCreateShipmentReadyQ(int units) {
    return '引当済みで未出荷の $units 個を出荷に載せます。よろしいですか？';
  }

  @override
  String get soShipRemaining => '残りを出荷';

  @override
  String get soFillFromStock => '在庫から引当';

  @override
  String get soMoreActions => 'その他の操作';

  @override
  String get soReadyToShip => '出荷待ち';

  @override
  String get soShipments => '出荷';

  @override
  String get soShipmentShipped => '出荷済み';

  @override
  String get soShipmentOpen => '作業中';

  @override
  String get soLineUnlinked => '商品ライブラリー未登録のため引当できません';

  @override
  String soLineOnOrder(int count) {
    return '発注中 $count';
  }

  @override
  String get soFillLine => 'この明細に引当';

  @override
  String get poCreateRemainingDeliveryPlan => '残りの入荷予定を作成';

  @override
  String get poDeliveryPlans => '入荷予定';

  @override
  String get poPlanReceived => '入荷済み';

  @override
  String get poPlanOpen => '入荷待ち';

  @override
  String get poLinePlanned => '入荷予定';

  @override
  String get poLineReceived => '入荷済';

  @override
  String get poLineOutstanding => '未入荷';

  @override
  String get poLineForOrders => 'この発注の対象の受注';

  @override
  String get reconOpenPurchaseOrder => '発注を開く';

  @override
  String get reconLinkPurchaseOrder => '発注に紐付け';

  @override
  String get reconNoPurchaseOrderToLink => '紐付けできる発注がありません';

  @override
  String reconLinkedPurchaseOrder(String number) {
    return '$number に紐付けました';
  }

  @override
  String reservationAllocatedShort(int allocated, int short) {
    return '$allocated 個を割当（$short 個は在庫が見つかりません）';
  }

  @override
  String reservationAllocatedDone(int allocated) {
    return '$allocated 個を割当しました';
  }

  @override
  String reservationManualNoProduct(String jan) {
    return 'JAN $jan の商品が見つかりません';
  }

  @override
  String get reservationManualCreated => '引当を作成しました';

  @override
  String get reservationManualAdd => '手動で引当';

  @override
  String get reservationReleaseAllocation => '割当を外す';

  @override
  String get reservationAllocate => 'ロットを割当';

  @override
  String get reservationManualNote => '用途・メモ';

  @override
  String get reservationManualSubmit => '引当する';

  @override
  String get demandPoNeedSupplier => '仕入先名を入力してください';

  @override
  String demandPoOverLinked(int linked, int quantity) {
    return '紐付け $linked が発注数 $quantity を超えています';
  }

  @override
  String demandPoLineOverLinked(int backordered) {
    return 'この注文の受注残 $backordered を超えています';
  }

  @override
  String demandPoCreateN(int count) {
    return '発注を作成（$count 社）';
  }

  @override
  String demandPoProductHint(int backordered, int toPurchase, int incoming) {
    return '受注残 $backordered ・要発注 $toPurchase ・入荷予定 $incoming';
  }

  @override
  String demandPoProductTotal(int total) {
    return 'この商品の発注合計 $total';
  }

  @override
  String get demandPoSplitSupplier => '仕入先を分ける';

  @override
  String get demandPoRemoveRow => 'この仕入先を外す';

  @override
  String get demandPoLinksTitle => 'この発注をどの注文に充てるか';

  @override
  String get demandPoAutoLink => '古い順に自動で割り振り';

  @override
  String get demandPoNoWaiting => '待っている注文はありません — すべて見込みになります';

  @override
  String demandPoLineWaiting(int backordered, int onOrder) {
    return '受注残 $backordered ・発注中 $onOrder';
  }

  @override
  String demandPoRowSummary(int linked, int ahead) {
    return '紐付け $linked ・見込み（紐付けなし）$ahead';
  }

  @override
  String demandPosCreated(int count) {
    return '発注を $count 件作成しました';
  }

  @override
  String get demandAheadOnly => '見込みのみ';

  @override
  String demandIncomingBreakdown(int incoming) {
    return '入荷予定 $incoming（仕入先別）';
  }

  @override
  String demandIncomingBreakdownAhead(int incoming, int ahead) {
    return '入荷予定 $incoming（うち見込み $ahead）';
  }

  @override
  String demandIncomingPo(int outstanding) {
    return '残 $outstanding';
  }

  @override
  String demandIncomingPoAhead(int outstanding, int ahead) {
    return '残 $outstanding（見込み $ahead）';
  }

  @override
  String get demandIncomingAhead => '見込み入荷';

  @override
  String get poLinkEditTitle => '受注との紐付け';

  @override
  String poLinkOverOrdered(int ordered) {
    return 'この注文の受注数 $ordered を超えています';
  }

  @override
  String poLinkSaved(int linked, int reserved, int released) {
    return '紐付けを保存しました（紐付け $linked・入荷分から引当 $reserved・解除 $released）';
  }

  @override
  String poLinkLineSummary(int quantity, int received) {
    return '発注 $quantity ・入荷済 $received';
  }

  @override
  String get poLinkHint =>
      '入荷した分は紐付けた注文へ自動で引当てます。紐付けを変えると、この発注から引当てた分も移ります。紐付けない分は見込み在庫として、次の注文に回ります。';

  @override
  String get poLinkNoCandidates => 'この商品を待っている承認済みの受注はありません';

  @override
  String poLinkCandidateStatus(
      int ordered, int promised, int backordered, int onOrder) {
    return '受注 $ordered ・引当 $promised ・残 $backordered ・発注中 $onOrder';
  }

  @override
  String poLinkFilled(int filled) {
    return 'この発注の入荷分から引当済 $filled';
  }

  @override
  String get poLinkQuantity => '紐付け数';

  @override
  String poLinkReleaseWarning(int count) {
    return '保存すると、この注文に引当済みの $count 個が解除されます';
  }

  @override
  String get poLinkReleaseTitle => '引当を解除しますか？';

  @override
  String get poLinkReleaseBody =>
      '入荷済みで引当済みの商品を、次の注文から外します。外した分は他の紐付け先に回り、紐付け先がなければ空き在庫に戻ります。';

  @override
  String poLinkReleaseLine(String order, int count) {
    return '$order：$count 個を解除';
  }

  @override
  String get poLinkReleaseConfirm => '解除して保存';

  @override
  String poLineLinkedAhead(int linked, int ahead) {
    return '受注に紐付け $linked ・見込み $ahead';
  }

  @override
  String get poLinkEdit => '紐付けを編集';

  @override
  String poDemandFilled(int filled) {
    return '（入荷分引当 $filled）';
  }

  @override
  String get transferStatusExported => '国外へ出庫済み';

  @override
  String get transferExportBadge => '国外へ出庫';

  @override
  String transferCrossBorderExport(String country) {
    return '$countryへの国をまたぐ転送です。出庫した時点で在庫から除外され、受入はありません。';
  }

  @override
  String transferCrossBorderReceived(String country) {
    return '$countryの倉庫は国外からの受入を行う設定です。通常の転送と同じく受入まで行います。';
  }

  @override
  String get transferExportNotice =>
      '国をまたぐ転送：出庫した時点で実在庫から除外され、受入はありません。国外のパートナーや支店への出荷は、出庫で出荷先カードを選ぶと「国外の仮想在庫」に出荷先ごとに記録されます。';

  @override
  String get transferCrossBorderReceivedNotice =>
      '国をまたぐ転送：受け入れ先の倉庫が国外からの受入を行う設定のため、受入まで行います。';

  @override
  String transferCompletePickingExportBody(String warehouse) {
    return '$warehouseから出庫し、国外へ送った分として在庫から除外します。この転送は受入なしで完了します。';
  }

  @override
  String get whRoleEdit => '国・役割';

  @override
  String get whRoleSaved => '倉庫の国・役割を保存しました';

  @override
  String get whRoleCountry => '国';

  @override
  String get whRoleCountryCode => '国コード（2文字）';

  @override
  String get whRoleReceivesCrossBorder => '国外からの転送を受け入れて在庫を持つ';

  @override
  String get whRoleReceivesCrossBorderHint =>
      'オフのとき、他国の倉庫からこの倉庫への転送は出庫時点で在庫から除外されます。この倉庫から個別のお客さんへ出荷する場合はオンにします。';

  @override
  String get countryJP => '日本';

  @override
  String get countryCN => '中国';

  @override
  String get countryOther => 'その他';

  @override
  String get supplierNamesSection => '仕入先ごとの呼び名';

  @override
  String get supplierNamesHint =>
      '仕入先ごとの商品名・品番を登録すると、その呼び名で検索でき、納品書の照合にも使われます。出荷伝票には自社の商品名が印字されます。';

  @override
  String get supplierNamesEmpty => 'まだ登録がありません';

  @override
  String get supplierNameAdd => '呼び名を追加';

  @override
  String get supplierNameEdit => '呼び名を編集';

  @override
  String get supplierNameSaved => '呼び名を保存しました';

  @override
  String get supplierNameNoSuppliers => '先に取引先（仕入先）を登録してください';

  @override
  String get supplierNameSupplier => '仕入先';

  @override
  String get supplierNameName => '仕入先での商品名';

  @override
  String get supplierNameCode => '仕入先での品番（任意）';

  @override
  String get supplierNameNote => 'メモ（任意）';

  @override
  String supplierNameCodeLabel(String code) {
    return '品番 $code';
  }

  @override
  String poLineSupplierName(String name) {
    return '仕入先での呼び名：$name';
  }

  @override
  String get featVirtualStock => '国外の仮想在庫';

  @override
  String get featVirtualStockDesc =>
      '出荷先カードごとに、出荷の記録と下流から知らせてもらった在庫数をまとめ、推定在庫と減り具合（月ごと・商品／メーカー別のグラフ）を見る。自社の在庫とは別';

  @override
  String get virtualTitle => '国外倉庫の仮想在庫';

  @override
  String get virtualExplain =>
      '国外へ送った商品は実在庫からは除外されています。ここは日本からの出荷と手入力の実数による仮想の数で、引当や出荷には使われません。';

  @override
  String get virtualNoWarehouse => '国外の倉庫がありません';

  @override
  String get virtualNoWarehouseBody => '倉庫の「国・役割」で国を設定すると、ここに表示されます。';

  @override
  String get virtualWarehouse => '倉庫';

  @override
  String get virtualFromMonth => '開始月';

  @override
  String get virtualToMonth => '終了月';

  @override
  String virtualRangeTotal(String from, String to) {
    return '$from 〜 $to の合計';
  }

  @override
  String get virtualByMonth => '月別';

  @override
  String get virtualByProduct => '商品別';

  @override
  String get virtualEmpty => 'この期間の記録はありません';

  @override
  String get virtualOpening => '期首';

  @override
  String get virtualArrived => '日本から';

  @override
  String get virtualAdjusted => '手動増減';

  @override
  String get virtualCountDiff => '実数との差';

  @override
  String get virtualClosing => '期末';

  @override
  String get virtualMonth => '月';

  @override
  String virtualProductLine(int opening, int arrived, int change) {
    return '期首 $opening ・日本から +$arrived ・増減 $change';
  }

  @override
  String virtualLastCount(String date, int counted) {
    return '最終実数 $date：$counted';
  }

  @override
  String get virtualRecord => '実数・増減を入力';

  @override
  String get virtualRecorded => '記録しました';

  @override
  String get virtualHistory => '記録の履歴';

  @override
  String virtualBalanceThatDay(int balance) {
    return 'その日の数 $balance';
  }

  @override
  String virtualEntryExport(int quantity, String number) {
    return '日本から +$quantity（$number）';
  }

  @override
  String virtualEntryCount(int counted) {
    return '実数 $counted';
  }

  @override
  String virtualEntryAdjust(String change) {
    return '増減 $change';
  }

  @override
  String get virtualTypeCount => '実数';

  @override
  String get virtualTypeAdjust => '増減';

  @override
  String get virtualTypeCountHint => 'その日に実際にあった数を入力します。以後の数はこの数から計算されます。';

  @override
  String get virtualTypeAdjustHint => '分かっている出庫や入庫を入力します。';

  @override
  String get virtualAdjustOut => '出庫（減）';

  @override
  String get virtualAdjustIn => '入庫（増）';

  @override
  String get virtualCountedQuantity => '実数';

  @override
  String get virtualAdjustQuantity => '数量';

  @override
  String get virtualDate => '日付';

  @override
  String get virtualNote => 'メモ（任意）';

  @override
  String get chartStockTitle => '商品在庫の内訳';

  @override
  String get chartByWarehouse => '倉庫別';

  @override
  String get chartByState => '状態別';

  @override
  String get chartShowTable => '表で見る';

  @override
  String get chartShowChart => 'グラフで見る';

  @override
  String get chartEmpty => '在庫のある商品はまだありません';

  @override
  String chartUnregisteredNote(int jans, String units) {
    return '商品ライブラリー未登録のJAN $jans 件（計 $units 個）はグラフに含まれていません';
  }

  @override
  String get chartUnregisteredAction => '登録する';

  @override
  String chartTopOf(int shown, int total) {
    return '在庫の多い上位 $shown 商品（全 $total 商品）';
  }

  @override
  String get chartFree => '空き';

  @override
  String get chartReserved => '引当済';

  @override
  String get chartUnusable => '使用不可（保留・検品待ち）';

  @override
  String get chartVirtualAbroad => '国外（仮想）';

  @override
  String chartWarehouseVirtual(String name) {
    return '$name（仮想）';
  }

  @override
  String get chartOther => 'その他';

  @override
  String get chartProduct => '商品';

  @override
  String get chartTotal => '合計';

  @override
  String get recentPoTitle => '直近の発注';

  @override
  String get recentPoEmpty => '発注はまだありません';

  @override
  String recentPoDestination(String warehouse, String country) {
    return '宛先 $warehouse$country';
  }

  @override
  String recentPoExpected(String date) {
    return '納期 $date';
  }

  @override
  String recentPoReceived(String received, String ordered) {
    return '入荷 $received / $ordered';
  }

  @override
  String get recentPoOpenAll => '発注一覧へ';

  @override
  String whTotalsCountry(String country) {
    return '合計（$country）';
  }

  @override
  String chartTopOfCountry(String country, int shown, int total) {
    return '$country：在庫の多い上位 $shown 商品（全 $total 商品）';
  }

  @override
  String dashOverviewCountry(String country) {
    return '概要（$country）';
  }

  @override
  String get heldStatusQcPending => '検品待ち';

  @override
  String get heldStatusHold => '保留';

  @override
  String get heldStatusQuarantine => '隔離';

  @override
  String get heldStatusDamaged => '破損';

  @override
  String get heldStatusExpired => '期限切れ';

  @override
  String get heldStatusBlocked => '出荷停止';

  @override
  String get heldAwaitsInspection => '検品で合否を決めます';

  @override
  String get heldDispose => '処理';

  @override
  String dispTitle(String name) {
    return '$name の処理';
  }

  @override
  String get dispQuantity => '数量';

  @override
  String dispMax(int qty) {
    return '最大 $qty 点';
  }

  @override
  String get dispRelease => '良品に戻す';

  @override
  String get dispHold => '保留にする';

  @override
  String get dispQuarantine => '隔離する';

  @override
  String get dispDamaged => '破損にする';

  @override
  String get dispScrap => '廃棄する';

  @override
  String get dispReturn => '仕入先へ返品';

  @override
  String get dispReason => '理由・返品番号など';

  @override
  String get dispReasonRequired => '廃棄・返品には理由が必要です';

  @override
  String dispOverMax(int qty) {
    return '$qty 点までです';
  }

  @override
  String get dispConfirm => '実行';

  @override
  String dispDone(int qty) {
    return '$qty 点を処理しました';
  }

  @override
  String get mvScrap => '廃棄';

  @override
  String get mvReturnToSupplier => '仕入先返品';

  @override
  String get bulkQcTitle => '一括検品';

  @override
  String get bulkQcGroupDate => '入荷日';

  @override
  String get bulkQcGroupPo => '発注';

  @override
  String get bulkQcAllDates => 'すべての入荷日';

  @override
  String get bulkQcAllPos => 'すべての発注';

  @override
  String get bulkQcNoPo => '発注なし';

  @override
  String bulkQcProductFilter(String name) {
    return '商品：$name';
  }

  @override
  String get bulkQcScanHint => 'JANを読み込んで商品で絞り込み';

  @override
  String get bulkQcNoMatch => 'このJANの検品待ちはありません';

  @override
  String get bulkQcSelectAll => 'すべて選択';

  @override
  String get bulkQcSelectNone => '選択解除';

  @override
  String bulkQcSummary(int lines, int units) {
    return '選択 $lines 行・計 $units 点';
  }

  @override
  String get bulkQcPass => '選択した分を良品として検品完了';

  @override
  String get bulkQcConfirmTitle => '良品として検品完了しますか？';

  @override
  String bulkQcConfirmBody(int lines, int units) {
    return '$lines 行・計 $units 点を良品として確定し、すぐに出荷できる在庫にします。選択しなかった行は検品待ちのまま残ります。';
  }

  @override
  String bulkQcDone(int lines, int units) {
    return '$lines 行（$units 点）を良品として確定しました';
  }

  @override
  String get bulkQcEmpty => '検品待ちの行はありません';

  @override
  String get bulkQcEmptyBody => '検品が必要な商品を入荷すると、ここに並びます。';

  @override
  String bulkQcArrived(String date) {
    return '入荷 $date';
  }

  @override
  String get bulkQcRecordedBadge => '記録あり';

  @override
  String get qcPassAll => '全数良品';

  @override
  String qcPassAllDone(int units) {
    return '$units 点を良品として確定しました';
  }

  @override
  String get qcFinalBadge => '確定済';

  @override
  String get qcScanHint => 'JANを読み込むとその商品の行を検品できます';

  @override
  String get qcScanNotInInspection => 'この検品に含まれないJANです';

  @override
  String qcScanPrompt(String name, int units) {
    return '$name：$units 点';
  }

  @override
  String get qcScanRecordEach => '個別に記録';

  @override
  String receiptArrivedOn(String date) {
    return '入荷日 $date';
  }

  @override
  String get receiptArrivedOnEdit => '入荷日を変更';

  @override
  String receiptArrivedOnSaved(String date) {
    return '入荷日を $date にしました';
  }

  @override
  String get featBulkInspection => '一括検品';

  @override
  String get featBulkInspectionDesc => '入荷日・発注・商品で絞り込み、まとめて良品として検品完了';

  @override
  String get qcCountMatch => '数量一致';

  @override
  String qcCountShort(int n) {
    return '不足 $n';
  }

  @override
  String qcCountOver(int n) {
    return '過剰 $n';
  }

  @override
  String get qcCountNone => '未カウント';

  @override
  String qcCountLine(int counted, int received) {
    return '検品数 $counted / 入荷 $received';
  }

  @override
  String get qcEnterCount => '数量を入力';

  @override
  String qcEnterCountTitle(String name) {
    return '$name の検品数';
  }

  @override
  String qcScanCounted(String name, int counted, int received) {
    return '$name：$counted / $received';
  }

  @override
  String qcScanCountMatched(String name, int n) {
    return '$name の数量が一致しました（$n 点）';
  }

  @override
  String get qcWrongItemTitle => 'この入荷にない商品です';

  @override
  String qcWrongItemBody(String jan) {
    return 'JAN $jan は今回の入荷に含まれていません。誤品として記録しますか？';
  }

  @override
  String get qcWrongItemRecord => '誤品として記録';

  @override
  String get qcWrongItemDone => '誤品として記録しました';

  @override
  String qcMatchedSummary(int matched, int total) {
    return '数量一致 $matched / $total 行';
  }

  @override
  String get qcCompleteDefaultTitle => '未チェックの行があります';

  @override
  String qcCompleteDefaultBody(int n) {
    return '未チェックの $n 行は良品として完了します。数量を数えた行は、数えた数で確定します。';
  }

  @override
  String get qcCompleteConfirm => '完了する';

  @override
  String qcEffectCountShort(int n) {
    return '数えられなかった $n 点を保留に移しました';
  }

  @override
  String get qcScanPieceMode => 'スキャンで1個ずつ数える';

  @override
  String get qcScanPieceOn => 'スキャン1回で1個数えます';

  @override
  String get qcScanPieceOff => 'スキャンで商品を選び、数量を入力します';

  @override
  String get qcReadNote => '納品書を読み取る';

  @override
  String qcNoteApplied(int matched) {
    return '納品書の $matched 行を検品に反映しました';
  }

  @override
  String get qcNoteNone => '納品書から明細を読み取れませんでした';

  @override
  String get qcNoteUnmatchedTitle => '照合できなかった納品書の行';

  @override
  String get qcNoteUnmatchedBody =>
      '次の行は今回の入荷の商品と一致しませんでした。品違いなら誤品として記録してください。';

  @override
  String qcNoteQuantity(int n) {
    return '納品書 $n';
  }

  @override
  String qcCountRemaining(int n) {
    return '残り $n';
  }

  @override
  String get qcCountModeAdd => '追加する';

  @override
  String get qcCountModeSet => '合計を直す';

  @override
  String qcCountSoFar(int counted, int received) {
    return 'これまで $counted / 入荷 $received';
  }

  @override
  String get qcCountAddHint => '今回数えた数（箱の入数など）';

  @override
  String get qcCountSetHint => '数えた合計';

  @override
  String get qcTick => '品と数を確認';

  @override
  String get partnerCountry => '国';

  @override
  String get dashViewOverview => '概要';

  @override
  String get dashViewInspection => '検品';

  @override
  String get dashViewPurchasing => '発注';

  @override
  String get dashViewSales => '受注';

  @override
  String get dashAwaitingInspection => '検品待ち';

  @override
  String dashAwaitingBody(int inspections, int lines, int units) {
    return '$inspections件・$lines行・$units個';
  }

  @override
  String get dashAwaitingNone => '検品待ちはありません';

  @override
  String get dashOpenInspections => '検品一覧';

  @override
  String get dashBulkInspection => '一括検品';

  @override
  String get dashIncomingTitle => '入荷予定';

  @override
  String get dashIncomingEmpty => '入荷予定はありません';

  @override
  String get dashDayToday => '今日';

  @override
  String get dashDayTomorrow => '明日';

  @override
  String get dashDayOverdue => '予定日を過ぎたもの';

  @override
  String get dashDayNone => '日付未定';

  @override
  String get dashManualBadge => '手動';

  @override
  String dashPlanSummary(int lines, int units) {
    return '$lines品目・$units個';
  }

  @override
  String dashMoreLines(int count) {
    return 'ほか$count品目';
  }

  @override
  String get dashUnplannedTitle => '出荷表のない発注';

  @override
  String get dashUnplannedBody => '仕入先から出荷表が届いていない承認済みの発注です。手動で入荷リストを作れます。';

  @override
  String get dashCreateManualList => '手動で入荷リストを作成';

  @override
  String get manualListTitle => '入荷リストを手動作成';

  @override
  String get manualListSupplier => '仕入先名（任意）';

  @override
  String get manualListExpected => '入荷予定日';

  @override
  String get manualListNoDate => '未定';

  @override
  String get manualListScanHint => 'JANをスキャンまたは入力';

  @override
  String get manualListQuantity => '数量';

  @override
  String get manualListEmpty => '入荷する商品のJANをスキャンして追加してください';

  @override
  String get manualListSave => 'リストを作成';

  @override
  String manualListCreated(String number) {
    return '入荷リスト $number を作成しました';
  }

  @override
  String get manualListNoWarehouse => '倉庫を選択してから作成してください';

  @override
  String get manualListBadJan => 'JANは数字8桁または13桁です';

  @override
  String get dashStockUsable => '良品';

  @override
  String get dashStockQcPending => '検品待ち';

  @override
  String get dashStockHeld => '保留';

  @override
  String get dashStockReserved => '引当';

  @override
  String get dashStockIncoming => '入荷予定';

  @override
  String get dashStockShortfall => '不足';

  @override
  String dashStockNext(String date) {
    return '次回 $date';
  }

  @override
  String get dashStockSearch => '商品名・JANで検索';

  @override
  String get dashStockEmpty => '該当する商品はありません';

  @override
  String dashStockProducts(int count) {
    return '$count商品';
  }

  @override
  String get dashOpenDemand => '受注残・発注を開く';

  @override
  String dashSalesUnits(int months) {
    return '直近$monthsか月の受注数';
  }

  @override
  String dashSalesVsLastYear(String pct) {
    return '前年比 $pct';
  }

  @override
  String get dashSalesNoCompare => '前年のデータなし';

  @override
  String get dashSalesOrders => '受注件数';

  @override
  String get dashSalesMonthly => '月別の受注数';

  @override
  String get dashSalesThisYear => '今年';

  @override
  String get dashSalesLastYear => '前年';

  @override
  String get dashSalesTop => 'よく注文される商品';

  @override
  String get dashSalesToPurchase => 'これから発注が必要な商品';

  @override
  String get dashSalesToPurchaseEmpty => '発注が必要な商品はありません';

  @override
  String get dashSalesAllCountries => 'すべての国';

  @override
  String get dashSalesEmpty => 'この期間の受注はありません';

  @override
  String get dashBackordered => '受注残';

  @override
  String dashUnitsCount(int count) {
    return '$count個';
  }

  @override
  String get productMaker => 'メーカー';

  @override
  String get productInspectionByWarehouse =>
      '入荷検品の要否は倉庫ごとの設定（倉庫画面の「検品方式」）に従います。';

  @override
  String get supplierNameJan => '仕入先でのJAN表記（任意）';

  @override
  String get supplierNameMaker => '仕入先でのメーカー表記（任意）';

  @override
  String qcUnconvertedBlock(int count) {
    return '自社商品に変換していない行が$count行あります。各行の「自社商品に変換」から変換してください。';
  }

  @override
  String qcSampleDone(String name) {
    return '$name：抜き取りが済み、この行を合格にしました';
  }

  @override
  String qcSampleProgress(String name, int done, int target) {
    return '$name：抜き取り $done/$target';
  }

  @override
  String qcConverted(String name) {
    return '「$name」に変換しました';
  }

  @override
  String qcSamplingBadge(int percent, int min) {
    return '抜き取り検品（$percent%・最低$min個）';
  }

  @override
  String qcUnconvertedCount(int count) {
    return '未変換 $count行';
  }

  @override
  String qcOwnSku(String code) {
    return '品番 $code';
  }

  @override
  String qcSupplierNotation(String text) {
    return '仕入先表記：$text';
  }

  @override
  String get qcUnconverted => '未変換';

  @override
  String qcSampleState(int done, int target) {
    return '抜き取り $done/$target';
  }

  @override
  String get qcConvert => '自社商品に変換';

  @override
  String get qcConvertChange => '変換先を変更';

  @override
  String get qcSampleAdd => '抜き取り +1';

  @override
  String get qcConvertTitle => '自社商品に変換';

  @override
  String get qcConvertSearch => '自社の商品名・JAN・品番・メーカーで検索';

  @override
  String get qcConvertRemember => 'この仕入先の表記を記憶し、次回から自動で変換する';

  @override
  String get qcConvertNone => '該当する商品がありません';

  @override
  String get qcErrorUnconverted => '自社商品に変換していない行は合格にできません。先に「自社商品に変換」してください。';

  @override
  String get qcErrorNotSampling => 'この検品は抜き取り検品ではありません';

  @override
  String get qcErrorNoJan => '変換先の商品にJANが登録されていません';

  @override
  String get qcErrorSerialConvert => 'シリアル管理の行は変換できません。入荷を取り消して受け直してください';

  @override
  String get whInspectionEdit => '検品方式';

  @override
  String get whInspectionFull => '全数検品';

  @override
  String whInspectionSampleShort(int percent, int min) {
    return '抜き取り $percent%（最低$min）';
  }

  @override
  String get whInspectionNone => '検品不要（仕入のみ）';

  @override
  String get whInspectionSaved => '検品方式を保存しました';

  @override
  String whInspectionTitle(String name) {
    return '$name の検品方式';
  }

  @override
  String get whInspectionFullBody => '仕入先からの入荷はすべて検品待ちになり、検品が終わるまで出荷できません。';

  @override
  String get whInspectionSample => '抜き取り検品';

  @override
  String get whInspectionSampleBody =>
      '検品待ちになりますが、各行の一部だけを確認します。抜き取り分が済むとその行は合格になります。';

  @override
  String get whInspectionSamplePercent => '抜き取り率';

  @override
  String get whInspectionSampleMin => '最低個数';

  @override
  String get whInspectionNoneBody =>
      '検品をこのシステムの外（外部に依頼するなど）で行う倉庫向けです。入荷した品はそのまま使える在庫になります。';

  @override
  String get whInspectionApplies => '仕入先からの入荷に適用されます。倉庫間の移動には影響しません。';

  @override
  String get productMakerRequired => 'メーカーを入力してください（商品には必ずメーカーが必要です）';

  @override
  String get productPickerTitle => '自社商品を選ぶ';

  @override
  String get featNotationTraining => '表記の事前学習';

  @override
  String get featNotationTrainingDesc => '商社ごとの書き方（方言）を事前にExcel・PDF・写真から学習';

  @override
  String get ntTitle => '表記の事前学習';

  @override
  String get ntTabTrain => '事前学習';

  @override
  String get ntTabDialects => '方言辞書';

  @override
  String get ntTabColumns => '列見出し';

  @override
  String get ntTabHistory => '履歴・傾向';

  @override
  String get ntPartner => '商社（取引先）';

  @override
  String get ntAllPartners => 'すべて（共通）';

  @override
  String get ntChoosePartner => '商社を選んでください';

  @override
  String get ntChooseFile => 'ファイルを選んでください';

  @override
  String ntLearned(int learned, int added, int conflicts) {
    return '$learned件を学習しました（新規$added・衝突$conflicts）';
  }

  @override
  String get ntTrainIntro =>
      '商社から届くExcel・CSV・PDF・写真の見本を読み込み、実際の入荷と同じ方法（AIで2回読み取り、商品名と品番の分解、自社商品への変換）で試します。登録は一切されません。結果を確認・修正して「学習する」と、その商社の書き方（方言）と列見出しを覚えます。';

  @override
  String get ntPickFile => '見本ファイルを選ぶ';

  @override
  String get ntRead => '読み取って試す';

  @override
  String get ntReread => '直した列で読み直す';

  @override
  String get ntReading => '読み取り中です（PDF・写真はAIで2回読み取ります）…';

  @override
  String ntLinesTitle(int count) {
    return '明細 $count行';
  }

  @override
  String get ntDiscard => '破棄';

  @override
  String ntLearn(int count) {
    return '$count行を学習する';
  }

  @override
  String ntSummaryLines(int count) {
    return '$count行';
  }

  @override
  String ntSummaryResolved(int done, int total) {
    return '自社商品に変換 $done/$total';
  }

  @override
  String ntSummaryReview(int count) {
    return '要確認 $count行';
  }

  @override
  String get ntReadTwice => 'AIで2回読み取り照合済み';

  @override
  String get ntReadOnce => '確認の読み取りに失敗（1回のみ）';

  @override
  String get ntReadSheet => '表から読み取り（列はAIでも確認）';

  @override
  String get ntErrorsTitle => '見つかった問題';

  @override
  String get ntColumnsTitle => '列の読み方';

  @override
  String get ntColumnsHint => '違っていれば直して「直した列で読み直す」。学習するとこの商社の見出しとして覚えます。';

  @override
  String get ntNoHeader => '（見出しなし）';

  @override
  String ntAiThinks(String field) {
    return 'AIの判断：$field';
  }

  @override
  String get ntNotMatched => '自社商品が見つかりません';

  @override
  String get ntChooseProduct => '自社商品を選ぶ';

  @override
  String get ntChangeProduct => '変更';

  @override
  String ntSplitFrom(String text) {
    return '分解前：$text';
  }

  @override
  String ntOtherReading(String field, String value) {
    return 'もう一方の読み（$field）：$value';
  }

  @override
  String get ntDialectsIntro =>
      '商社ごとの書き方（方言）とそれが指す自社の商品・メーカー。それぞれにID（D-000000）が付きます。';

  @override
  String get ntAllFields => 'すべて';

  @override
  String get ntUnconfirmedOnly => '未確認のみ';

  @override
  String get ntDialectSearch => '書き方・商品名・JANで検索';

  @override
  String get ntDialectsEmpty => 'まだ学習した書き方はありません';

  @override
  String ntSeen(int count) {
    return '$count回';
  }

  @override
  String get ntConfirm => '確認済みにする';

  @override
  String get ntAddColumn => '見出しを追加';

  @override
  String get ntColumnHeader => '見出し（商社の書き方どおり）';

  @override
  String get ntColumnsIntro =>
      '表の見出しと意味。日本語（漢字・カナ）や英語の見出しを自社の項目に対応させます。商社を選ぶとその商社専用の見出しも表示します。';

  @override
  String get ntCommon => '共通';

  @override
  String get ntStatsTitle => '商社ごとの傾向';

  @override
  String get ntHistoryEmpty => 'まだ事前学習の記録はありません';

  @override
  String get ntUnknownPartner => '商社未指定';

  @override
  String ntStatsLine(
      int runs, int lines, String rate, int dialects, int columns) {
    return '$runs回・$lines行・変換率$rate・方言$dialects件・見出し$columns件';
  }

  @override
  String get ntRunsTitle => '読み取り履歴';

  @override
  String get ntStatusLearned => '学習済み';

  @override
  String get ntStatusDiscarded => '破棄';

  @override
  String get ntStatusRead => '未学習';

  @override
  String get ntFieldJan => 'JAN';

  @override
  String get ntFieldMaker => 'メーカー';

  @override
  String get ntFieldName => '商品名';

  @override
  String get ntFieldCode => '品番';

  @override
  String get ntFieldNameCode => '商品名＋品番（1欄）';

  @override
  String get ntFieldQuantity => '数量';

  @override
  String get ntFieldCaseQuantity => '入数';

  @override
  String get ntFieldCases => 'ケース数';

  @override
  String get ntFieldUnitPrice => '単価';

  @override
  String get ntFieldAmount => '金額';

  @override
  String get ntFieldSpec => '規格';

  @override
  String get ntFieldTaxRate => '税率';

  @override
  String get ntFieldDate => '日付';

  @override
  String get ntFieldIgnore => '使わない';

  @override
  String get ntFieldUnknown => '不明';

  @override
  String get ntSourcePartner => 'この商社で学習済み';

  @override
  String get ntSourceGlobal => '共通の見出し';

  @override
  String get ntSourceContains => '見出しの一部から推定';

  @override
  String get ntSourceValues => '値から判定';

  @override
  String get ntSourceAi => 'AIが判定';

  @override
  String get ntSourceOverride => '手動で修正';

  @override
  String get ntSourceNone => '判定できず';

  @override
  String get ntFlagUnresolved => '自社商品なし';

  @override
  String get ntFlagJanCheck => 'JANのチェック数字が不正';

  @override
  String get ntFlagNoJan => 'JANなし';

  @override
  String get ntFlagNoMaker => 'メーカーなし';

  @override
  String get ntFlagNoQuantity => '数量なし';

  @override
  String get ntFlagAmount => '金額≠数量×単価';

  @override
  String get ntFlagAiDisagree => 'AIの2回の読みが不一致';

  @override
  String ntFlagAiDisagreeOn(String field) {
    return 'AIの読みが不一致：$field';
  }

  @override
  String get ntFlagSplitDisagree => '商品名と品番の分け方が不一致';

  @override
  String get ntFlagSplitSingle => '商品名と品番を分解（片方の方法のみ）';

  @override
  String get ntFlagSplitFailed => '商品名と品番を分けられず';

  @override
  String get ntFlagAdded => '確認で追加された行';

  @override
  String get ntFlagDropped => '確認で消えた行';

  @override
  String get ntFlagNotVerified => '確認の読み取りなし';

  @override
  String get ntFlagQtyFromCases => '数量＝入数×ケース数';

  @override
  String get ntMatchJan => 'JANで一致';

  @override
  String get ntMatchDialect => '学習済みの方言で一致';

  @override
  String get ntMatchSku => '自社品番で一致';

  @override
  String get ntMatchName => '自社の商品名で一致';

  @override
  String get ntMatchManual => '手動で選択';

  @override
  String get ntMatchNone => '';

  @override
  String importSupplierWriting(String text) {
    return '先方の表記：$text';
  }

  @override
  String importUnresolvedLines(int count) {
    return '$count行が自社商品に未変換です。選ぶか、このまま登録して検品で変換してください。';
  }

  @override
  String get importColumnsRead => '列の読み方';

  @override
  String get importNotVerified => 'AIの確認の読み取りに失敗しました（1回のみの読み取り）。明細をよく確認してください。';

  @override
  String get groupSupplyChain => 'サプライチェーン';

  @override
  String get featScDashboard => '収益ダッシュボード';

  @override
  String get featScDashboardDesc => '仕入から販売まで、最終的にいくら残るか';

  @override
  String get featScSuppliers => '仕入先比較';

  @override
  String get featScSuppliersDesc => '最安値ではなく最終利益で比べる';

  @override
  String get featScCosts => '原価構造';

  @override
  String get featScCostsDesc => '原価の内訳と、原価・関税・為替のルール';

  @override
  String get featScRoutes => '物流ルート';

  @override
  String get featScRoutesDesc => '船・航空・トラック・通関の経路と費用';

  @override
  String get featScSimulation => '利益シミュレーション';

  @override
  String get featScSimulationDesc => '仕入先・掛率・送料・関税・為替などを変えて試算';

  @override
  String get featScRisk => 'リスク分析';

  @override
  String get featScRiskDesc => '仕入先・拠点・ルートのリスクとその理由';

  @override
  String get featScBottleneck => 'ボトルネック';

  @override
  String get featScBottleneckDesc => '容量の逼迫と、止まった時の影響';

  @override
  String get featScHistory => 'シナリオ履歴';

  @override
  String get featScHistoryDesc => '保存したシナリオと実行結果';

  @override
  String get scRevenue => '売上';

  @override
  String get scPurchase => '仕入原価';

  @override
  String get scFxImpact => '為替影響';

  @override
  String get scLogistics => '物流費';

  @override
  String get scCustoms => '通関・関税';

  @override
  String get scWarehouse => '倉庫費';

  @override
  String get scLabor => '人件費';

  @override
  String get scOther => 'その他経費';

  @override
  String get scTotalCost => '総原価';

  @override
  String get scProfit => '粗利益';

  @override
  String get scMargin => '利益率';

  @override
  String get scLeadTime => '平均納期';

  @override
  String get scSalesRelated => '販売関連費';

  @override
  String get scRecoverable => '控除・還付対象（原価外）';

  @override
  String get scLinePurchase => '仕入';

  @override
  String get scLineFx => '為替影響';

  @override
  String get scLineIntlFreight => '国際送料';

  @override
  String get scLineInsurance => '保険';

  @override
  String get scLineDuty => '関税';

  @override
  String get scLineImportTax => '輸入税（控除不可）';

  @override
  String get scLineCustomsFee => '通関費';

  @override
  String get scLinePortFee => '港湾・空港費';

  @override
  String get scLineDomesticFreight => '国内送料';

  @override
  String get scLineWarehouse => '倉庫費';

  @override
  String get scLineReceiving => '入荷作業';

  @override
  String get scLineInspection => '検品';

  @override
  String get scLinePacking => '梱包';

  @override
  String get scLineLabor => '人件費';

  @override
  String get scLineOverhead => '共通経費';

  @override
  String get scLineOther => 'その他';

  @override
  String get scLineRevenue => '売上';

  @override
  String get scLandedCost => '最終原価';

  @override
  String get scSalesPrice => '販売価格';

  @override
  String get scProfitPerUnit => '利益/個';

  @override
  String get scAnnualProfit => '年間利益';

  @override
  String get scVolume => '年間数量';

  @override
  String scDays(String days) {
    return '$days日';
  }

  @override
  String get scCurrent => '現在';

  @override
  String get scSimulated => 'シミュレーション';

  @override
  String get scDifference => '現在との差';

  @override
  String get scCurrentValues => '現在値';

  @override
  String get scSimulatedValues => 'シミュレーション値（実データは変わりません）';

  @override
  String get scDrivers => '変動の原因';

  @override
  String get scNoData => 'まだ原価を計算できる商品がありません';

  @override
  String get scNoDataBody =>
      '商品ごとの仕入条件（仕入先・価格・掛率）を登録すると、原価と利益を計算します。発注や納品書の単価から取り込むこともできます。';

  @override
  String get scSeed => '仕入実績から取り込む';

  @override
  String scSeeded(int po, int doc) {
    return '発注から$po件、納品書から$doc件を取り込みました';
  }

  @override
  String get scSnapshot => 'スナップショット保存';

  @override
  String get scSnapshotSaved => '現在の状態を保存しました';

  @override
  String get scAllWarehouses => '全倉庫';

  @override
  String get scAlerts => '要注意';

  @override
  String scAlertBottlenecks(int count) {
    return '容量超過・停止 $count件';
  }

  @override
  String scAlertRisks(int count) {
    return '高リスク $count件';
  }

  @override
  String scAlertNoSupply(int count) {
    return '仕入先のない商品 $count件';
  }

  @override
  String scAlertLoss(int count) {
    return '赤字の商品 $count件';
  }

  @override
  String get scProductsTitle => '商品別の利益';

  @override
  String get scCostBreakdown => '原価の内訳';

  @override
  String get scWaterfall => '販売価格から利益まで（1個あたり）';

  @override
  String get scChosen => '現在の仕入';

  @override
  String get scNoRoute => 'ルート未登録';

  @override
  String get scProduct => '商品';

  @override
  String get scChooseProduct => '商品を選んでください';

  @override
  String get scQuantity => '1回の発注数量';

  @override
  String get scRates => '掛率を比較';

  @override
  String get scRatesHint => '例: 65,70,75';

  @override
  String get scDiscountRate => '掛率';

  @override
  String get scUnitPrice => '仕入単価';

  @override
  String get scListPrice => '定価';

  @override
  String get scCurrency => '通貨';

  @override
  String get scMoq => 'MOQ';

  @override
  String get scOrderLot => '発注ロット';

  @override
  String get scLeadTimeDays => '納期（日）';

  @override
  String get scPaymentTerms => '支払条件';

  @override
  String get scPrimary => '主要仕入先';

  @override
  String get scDefaultRoute => '標準ルート';

  @override
  String get scSupplyTerms => '仕入条件';

  @override
  String get scAddTerm => '仕入条件を追加';

  @override
  String get scSupplier => '仕入先';

  @override
  String get scSupplierStats => '仕入先の実績';

  @override
  String scStatLine(int products, int sole, int orders) {
    return '$products品目・単独供給$sole・発注$orders件';
  }

  @override
  String get scLateRate => '遅延率';

  @override
  String get scDefectRate => '不良率';

  @override
  String get scPurchased => '仕入額';

  @override
  String get scProfile => '商品の前提';

  @override
  String get scEditProfile => '前提を編集';

  @override
  String get scAnnualVolume => '年間販売数量';

  @override
  String get scAnnualVolumeHint => '空欄: 過去12か月の出荷数';

  @override
  String get scSalesPriceHint => '空欄: 商品ライブラリーの価格';

  @override
  String get scWeight => '重量（kg/個）';

  @override
  String get scUnitsPerCarton => '入数（個/箱）';

  @override
  String get scStorageDays => '保管日数';

  @override
  String get scHsCode => 'HSコード';

  @override
  String get scOriginCountry => '原産国';

  @override
  String get scCostRules => '原価ルール';

  @override
  String get scTariffRules => '関税・輸入税';

  @override
  String get scFxRates => '為替';

  @override
  String get scByProduct => '商品別';

  @override
  String get scAddRule => 'ルールを追加';

  @override
  String get scRuleName => '名称';

  @override
  String get scCategory => '区分';

  @override
  String get scBasis => '単位';

  @override
  String get scAmount => '金額・率';

  @override
  String get scAmountPercentHint => '率は小数で（3% = 0.03）';

  @override
  String get scUnitsPerBasis => '基準数量';

  @override
  String get scUnitsPerBasisHint => '時間あたり処理数・箱の入数・月の配賦数量など';

  @override
  String get scExpensed => '原価に含める（外すと控除・還付扱い）';

  @override
  String get scAll => 'すべて';

  @override
  String get scCatStorage => '保管';

  @override
  String get scCatReceiving => '入荷作業';

  @override
  String get scCatInspection => '検品';

  @override
  String get scCatPacking => '梱包';

  @override
  String get scCatPicking => 'ピッキング';

  @override
  String get scCatShipping => '出荷作業';

  @override
  String get scCatLabor => '人件費';

  @override
  String get scCatOverhead => '共通経費';

  @override
  String get scCatDomesticFreight => '国内配送';

  @override
  String get scCatSalesRelated => '販売関連';

  @override
  String get scCatOther => 'その他';

  @override
  String get scBasisPerUnit => '1個あたり';

  @override
  String get scBasisPerUnitMonth => '1個・1か月あたり';

  @override
  String get scBasisPerCarton => '1箱あたり';

  @override
  String get scBasisPerLine => '1行あたり';

  @override
  String get scBasisPerOrder => '1件あたり';

  @override
  String get scBasisPerHour => '1時間あたり';

  @override
  String get scBasisPercentRevenue => '売上に対する率';

  @override
  String get scBasisPercentPurchase => '仕入に対する率';

  @override
  String get scBasisFixedMonthly => '月額固定';

  @override
  String get scTariffRate => '関税率';

  @override
  String get scImportTaxRate => '輸入消費税等の率';

  @override
  String get scImportTaxRecoverable => '輸入消費税等は控除・還付される';

  @override
  String get scOtherRate => 'その他の輸入税率';

  @override
  String get scValuation => '課税価格';

  @override
  String get scHsPrefix => 'HSコード（前方一致）';

  @override
  String get scDestinationCountry => '仕向国';

  @override
  String get scAddTariff => '関税ルールを追加';

  @override
  String get scRateToBase => '換算レート（1単位あたり）';

  @override
  String get scAddFx => '通貨を追加';

  @override
  String get scRoutesTab => 'ルート';

  @override
  String get scNodesTab => '拠点';

  @override
  String get scAddRoute => 'ルートを追加';

  @override
  String get scAddNode => '拠点を追加';

  @override
  String get scRouteName => 'ルート名';

  @override
  String get scLegs => '区間';

  @override
  String get scAddLeg => '区間を追加';

  @override
  String get scFrom => '出発';

  @override
  String get scTo => '到着';

  @override
  String get scMode => '輸送手段';

  @override
  String get scBaseCost => '基本料金（1便）';

  @override
  String get scCostPerKg => 'kg単価';

  @override
  String get scCostPerUnit => '1個あたり';

  @override
  String get scInsuranceRate => '保険料率';

  @override
  String get scCapacityKg => '容量（kg/月）';

  @override
  String get scCapacityUnits => '容量（個/月）';

  @override
  String get scCustomsClearance => 'この区間で輸入通関';

  @override
  String get scCustomsCost => '通関費（1便）';

  @override
  String get scRisk => 'リスク';

  @override
  String get scApplyRoute => 'このルートをシナリオに適用';

  @override
  String get scNoRoutes => 'まだルートがありません';

  @override
  String get scNoRoutesBody =>
      '仕入先から倉庫までの区間（船・航空・トラック・通関）を登録すると、送料・関税・納期が計算に入ります。';

  @override
  String get scNodeName => '名称';

  @override
  String get scNodeKind => '種類';

  @override
  String get scCountry => '国コード';

  @override
  String get scDwellDays => '滞留日数';

  @override
  String get scHandlingPerUnit => '荷役費（1個）';

  @override
  String get scKindSupplier => '仕入先';

  @override
  String get scKindPort => '港';

  @override
  String get scKindAirport => '空港';

  @override
  String get scKindCustoms => '通関';

  @override
  String get scKindWarehouse => '倉庫';

  @override
  String get scKindDc => '配送センター';

  @override
  String get scKindCustomer => '顧客';

  @override
  String get scKindHub => '中継拠点';

  @override
  String get scModeSea => '船便';

  @override
  String get scModeAir => '航空便';

  @override
  String get scModeTruck => 'トラック';

  @override
  String get scModeRail => '鉄道';

  @override
  String get scModeCourier => '宅配・クーリエ';

  @override
  String get scModeInternal => '社内移動';

  @override
  String get scRiskLow => '低';

  @override
  String get scRiskMedium => '中';

  @override
  String get scRiskHigh => '高';

  @override
  String get scRiskCritical => '重大';

  @override
  String get scScenario => 'シナリオ';

  @override
  String get scCurrentConditions => '現在条件';

  @override
  String get scScenarioName => 'シナリオ名';

  @override
  String get scSuppliersUsed => '使う仕入先';

  @override
  String get scRouteChoice => '物流';

  @override
  String get scRouteCurrent => '現在のルート';

  @override
  String get scRouteCheapest => '最安';

  @override
  String get scRouteFastest => '最速';

  @override
  String get scSupplierChoice => '仕入先の選び方';

  @override
  String get scChoiceCurrent => '現在の仕入先';

  @override
  String get scChoiceCheapest => '利益が最大';

  @override
  String get scChoiceFastest => '納期が最短';

  @override
  String get scChanges => '変更する条件（±%）';

  @override
  String get scChangeHint => '例: +10 は10%上がる、-5 は5%下がる';

  @override
  String get scPriceChange => '仕入価格';

  @override
  String get scFreightChange => '送料（全体）';

  @override
  String get scSeaChange => '海上運賃';

  @override
  String get scAirChange => '航空運賃';

  @override
  String get scTariffChange => '関税';

  @override
  String get scCustomsChange => '通関費';

  @override
  String get scWarehouseChange => '倉庫費';

  @override
  String get scLaborChange => '人件費';

  @override
  String get scOverheadChange => '共通経費';

  @override
  String get scFxChange => '為替（外貨高）';

  @override
  String get scSalesPriceChange => '販売価格';

  @override
  String get scVolumeChange => '販売数量';

  @override
  String get scRatesBySupplier => '掛率の変更';

  @override
  String scRateNow(String rate) {
    return '現在 $rate';
  }

  @override
  String get scAddSupplier => '仕入先を追加（試算）';

  @override
  String get scAddedSupplier => '追加する仕入先';

  @override
  String get scApplyRiskEvents => '登録済みのリスクを反映';

  @override
  String get scRun => 'シミュレーション実行';

  @override
  String get scSaveScenario => 'シナリオを保存';

  @override
  String get scScenarioSaved => 'シナリオを保存しました';

  @override
  String get scAddToCompare => '比較に追加';

  @override
  String get scCompare => '比較（最大5件）';

  @override
  String get scRunCompare => '比較する';

  @override
  String get scClearCompare => 'クリア';

  @override
  String get scCompareFull => '比較できるのは5件までです';

  @override
  String scResultTitle(String name) {
    return 'シナリオ: $name';
  }

  @override
  String get scProductChanges => '商品別の変化';

  @override
  String get scNotBest => 'どれが最良かはシステムでは決めません。利益・納期・リスクを見て判断してください。';

  @override
  String get scHighRisks => '高リスク';

  @override
  String get scOverCapacity => '容量超過';

  @override
  String get scRiskTitle => 'リスク一覧';

  @override
  String get scRiskRuleNote =>
      'リスク値は設定値・登録リスク・容量・単独供給・遅延率・不良率から計算した説明可能なルールです。';

  @override
  String get scRiskEvents => '登録済みのリスク';

  @override
  String get scAddRiskEvent => 'リスクを登録';

  @override
  String get scRiskEventTitle => '内容';

  @override
  String get scRiskKind => '種類';

  @override
  String get scSeverity => '深刻度';

  @override
  String get scStartsOn => '開始日';

  @override
  String get scEndsOn => '終了日';

  @override
  String get scPriceMultiplier => '価格倍率';

  @override
  String get scCostMultiplier => '費用倍率';

  @override
  String get scCapacityMultiplier => '容量倍率';

  @override
  String get scDelayDays => '遅延日数';

  @override
  String get scTarget => '対象';

  @override
  String scReasonLevel(String level) {
    return '設定値: $level';
  }

  @override
  String scReasonSole(String count) {
    return '単独供給 $count品目';
  }

  @override
  String scReasonEvent(String kind) {
    return '登録リスク: $kind';
  }

  @override
  String scReasonLate(String rate) {
    return '遅延率 $rate%';
  }

  @override
  String scReasonDefect(String rate) {
    return '不良率 $rate%';
  }

  @override
  String get scReasonLoadExceeded => '容量超過';

  @override
  String get scReasonLoadBusy => '容量逼迫';

  @override
  String get scReasonNoAlt => '代替経路なし';

  @override
  String scReasonLongLead(String days) {
    return '長い納期 $days日';
  }

  @override
  String get scReasonCrossBorder => '国境をまたぐ';

  @override
  String get scEvSupplierStop => '仕入先停止';

  @override
  String get scEvSupplierPrice => '仕入先の値上げ';

  @override
  String get scEvSupplierDelay => '仕入先の納期遅延';

  @override
  String get scEvRouteStop => 'ルート停止';

  @override
  String get scEvModeStop => '輸送手段の停止';

  @override
  String get scEvPortStop => '港湾停止';

  @override
  String get scEvAirportStop => '空港停止';

  @override
  String get scEvCustomsDelay => '通関遅延';

  @override
  String get scEvWarehouseCapacity => '倉庫容量不足';

  @override
  String get scEvWarehouseStop => '倉庫停止';

  @override
  String get scEvDomesticStop => '国内配送停止';

  @override
  String get scEvStaffShortage => '人員不足';

  @override
  String get scEvCostSpike => 'コスト急増';

  @override
  String get scRiskKindSupplier => '仕入先';

  @override
  String get scRiskKindNode => '拠点';

  @override
  String get scRiskKindRoute => 'ルート';

  @override
  String get scNoRisks => 'リスクの対象がまだありません';

  @override
  String get scLoadsTitle => '容量と負荷';

  @override
  String get scStatusOk => '余裕';

  @override
  String get scStatusBusy => '逼迫';

  @override
  String get scStatusExceeded => '容量超過';

  @override
  String get scStatusNoCapacity => '容量未設定';

  @override
  String get scStatusStopped => '停止';

  @override
  String get scAlternative => '代替あり';

  @override
  String get scNoAlternative => '代替なし';

  @override
  String scPerMonth(String units) {
    return '$units個/月';
  }

  @override
  String scLoadPercent(String percent) {
    return '負荷 $percent';
  }

  @override
  String get scDisruptionTitle => '障害シミュレーション';

  @override
  String get scDisruptionTarget => '止まるもの';

  @override
  String get scDisruptionDays => '日数';

  @override
  String get scDisruptionKind => '障害の種類';

  @override
  String get scStop => '停止';

  @override
  String get scDelay => '遅延';

  @override
  String get scRunDisruption => '影響を計算';

  @override
  String get scImpact => '利益への影響';

  @override
  String get scExtraCost => '追加費用';

  @override
  String get scLostProfit => '販売機会損失';

  @override
  String get scLostUnits => '欠品数';

  @override
  String get scRerouted => '代替輸送';

  @override
  String scCoverage(String days) {
    return '在庫で$days日分';
  }

  @override
  String get scNoAlternativeRoute => '代替ルートなし';

  @override
  String scAlternativeVia(String name) {
    return '代替: $name';
  }

  @override
  String get scNoLoads => 'まだ物の流れがありません。ルートと数量を登録してください。';

  @override
  String get scSavedScenarios => '保存したシナリオ';

  @override
  String get scRunHistory => '実行履歴';

  @override
  String get scRunAgain => 'もう一度実行';

  @override
  String get scNoScenarios => '保存したシナリオはありません';

  @override
  String get scNoRuns => '実行履歴はありません';

  @override
  String get scRunKindBaseline => '現在';

  @override
  String get scRunKindScenario => 'シナリオ';

  @override
  String get scRunKindCompare => '比較';

  @override
  String get scRunKindDisruption => '障害';

  @override
  String get scRunKindProduct => '商品';

  @override
  String get scRunKindPurchaseCheck => '発注前チェック';

  @override
  String get scProductCard => '原価・利益';

  @override
  String get scOpenComparison => '仕入先を比較';

  @override
  String get scNoTerms => 'この商品の仕入条件がまだありません';

  @override
  String get scProfitWarning => '利益の警告';

  @override
  String scProfitWarningBody(String before, String after) {
    return '今回の条件では利益率が $before → $after に変わります。';
  }

  @override
  String get scWarnMarginLow => '利益率が基準を下回ります';

  @override
  String get scWarnMarginDrop => '利益率が大きく下がります';

  @override
  String get scWarnLoss => '赤字です';

  @override
  String get scCauses => '原因';

  @override
  String get scContinueOrder => '発注を続ける';

  @override
  String get scBackToEdit => '戻る';

  @override
  String get scNoteNoRoute => 'ルート未登録（物流費なし）';

  @override
  String get scNoteNoWeight => '重量未設定';

  @override
  String get scNoteNoVolume => '数量なし（1個で計算）';

  @override
  String get scNoteNoPrice => '仕入価格なし';

  @override
  String get scNoteNoFx => '為替レートなし';

  @override
  String get scNoteNoTariff => '関税ルールなし';

  @override
  String get scNoteFixed => '固定費を配賦できません';

  @override
  String get scHypothetical => '試算用';

  @override
  String get scManageOnly => '編集には supply_chain.manage 権限が必要です';

  @override
  String get scRecalculate => '再計算';

  @override
  String get scBlocked => '使用不可';

  @override
  String get scErrorRouteLegs => '区間がつながっていません（次の区間は前の到着地から出発してください）';

  @override
  String get scErrorNameRequired => '名称を入力してください';

  @override
  String get scNoChange => '変化はありません';

  @override
  String get aiFieldProduct => '自社商品';

  @override
  String get aiBandAuto => '自動候補';

  @override
  String get aiBandReview => '確認推奨';

  @override
  String get aiBandHuman => '要確認';

  @override
  String get aiSaved => 'しきい値を保存しました';

  @override
  String get featAiSettings => 'AI設定';

  @override
  String get featAiSettingsDesc => '読み取りの確信度のしきい値';

  @override
  String get aiSettingsIntro =>
      '書類の読み取りは項目ごとに確信度を持ちます（AIの2回の読みの一致、JANのチェック数字、商品名と品番の分け方、数量×単価＝金額などから計算）。確信度がどの帯に入るかで、自動候補・確認推奨・要確認に分かれます。';

  @override
  String get aiAutoThreshold => '自動候補の下限';

  @override
  String get aiReviewThreshold => '確認推奨の下限（これ未満は要確認）';

  @override
  String get aiExample => '例';

  @override
  String get featDocExceptions => '書類の差異';

  @override
  String get featDocExceptionsDesc => '発注・請求書・納品・検品の食い違い';

  @override
  String get docFlagNotOrdered => '発注にない商品';

  @override
  String get docFlagNotInvoiced => '請求書にない';

  @override
  String get docFlagInvoiceQty => '請求数量が発注と違う';

  @override
  String get docFlagInvoicePrice => '請求単価が発注と違う';

  @override
  String get docFlagShortDelivery => '請求より受領が少ない';

  @override
  String get docFlagInspectShort => '検品数が受領より少ない';

  @override
  String get docFlagDefective => '不良あり';

  @override
  String get docInvoiceOpen => '未照合';

  @override
  String get docInvoiceMatched => '一致';

  @override
  String get docInvoiceMismatch => '差異あり';

  @override
  String get docInvoiceApproved => '承認済み';

  @override
  String get docInvoiceVoid => '無効';

  @override
  String get docMatchOk => '照合OK';

  @override
  String get docMatchMismatch => '差異あり';

  @override
  String get docMatchPending => '請求書待ち';

  @override
  String get docMatchTitle => '書類照合';

  @override
  String get docAddInvoice => '請求書を登録';

  @override
  String get docTolerance => '許容差';

  @override
  String get docToleranceQty => '数量';

  @override
  String get docTolerancePrice => '単価';

  @override
  String get docOrder => '発注';

  @override
  String get docInvoice => '請求書';

  @override
  String get docDelivery => '納品';

  @override
  String get docReceived => '受領';

  @override
  String get docInspection => '検品';

  @override
  String get docOrderAmount => '発注額';

  @override
  String get docInvoiceAmount => '請求額';

  @override
  String get docDifference => '差額';

  @override
  String docFailedShort(String n) {
    return '不良$n';
  }

  @override
  String get docUnitPrice => '単価';

  @override
  String docApproved(int n) {
    return '承認しました（仕入条件$n件を更新）';
  }

  @override
  String get docInvoices => '請求書';

  @override
  String get docNoInvoices => '請求書はまだありません';

  @override
  String get docLinesSuffix => '行';

  @override
  String get docReadFromDocument => '書類から読取';

  @override
  String get docApprove => '承認';

  @override
  String get docVoid => '無効にする';

  @override
  String get docInvoiceNumberRequired => '請求書番号を入力してください';

  @override
  String get docSaved => '保存しました';

  @override
  String get docReadFromFile => '請求書（PDF・写真・Excel）から読み取る';

  @override
  String get docInvoiceNumber => '請求書番号';

  @override
  String get docInvoiceDate => '請求日';

  @override
  String get docInvoiceTotal => '請求合計';

  @override
  String get docLines => '明細';

  @override
  String get docAddLine => '明細を追加';

  @override
  String get docSaveAndMatch => '保存して照合';

  @override
  String get docExceptionsTitle => '書類の差異';

  @override
  String get docNoExceptions => '差異はありません';

  @override
  String docExceptionCount(int count) {
    return '要確認 $count件';
  }

  @override
  String docDeltaQty(String n) {
    return '数量 $n';
  }

  @override
  String docDeltaPrice(String n) {
    return '単価 $n';
  }

  @override
  String get poDocumentMatch => '書類照合';

  @override
  String get ntTabVersions => 'バージョン';

  @override
  String get ntSnapshot => '今の状態を保存';

  @override
  String get ntSnapshotNote => 'メモ（例: 新書式対応）';

  @override
  String ntRestored(int version, int dialects, int aliases, int conflicts) {
    return 'v$versionを戻しました（方言$dialects件・見出し$aliases件、衝突$conflicts件）';
  }

  @override
  String get ntVersionTraining => '事前学習';

  @override
  String get ntVersionRestore => '復元';

  @override
  String get ntVersionManual => '手動保存';

  @override
  String get ntVersionsIntro =>
      '商社ごとの辞書（方言と列見出し）を番号付きで残します。学習するたびに自動で保存され、上書きはされません。古いバージョンを戻すと、今の辞書に足りない分だけを追加します（今と違う意味の書き方は上書きせず衝突として報告）。';

  @override
  String get ntNoVersions => 'まだバージョンはありません';

  @override
  String ntVersionCounts(int dialects, int aliases) {
    return '方言$dialects・見出し$aliases';
  }

  @override
  String get ntVersionCurrent => '現在';

  @override
  String get ntRestore => '戻す';

  @override
  String syncSent(int count) {
    return '$count件を送信しました';
  }

  @override
  String syncOffline(int count) {
    return 'オフライン — 記録は端末に保存し、通信が戻ったら送ります（未送信 $count件）';
  }

  @override
  String syncPending(int count) {
    return '未送信の記録 $count件';
  }

  @override
  String get syncNow => '今すぐ送信';

  @override
  String syncRefused(String reason) {
    return '送信できなかった記録: $reason';
  }

  @override
  String get syncDismiss => '閉じる';

  @override
  String get errorOffline => '通信できません。確定は通信が戻ってから行ってください（数え・検品の記録は端末に保存されます）。';

  @override
  String get featProductLibrary => '商品の写真';

  @override
  String get featProductLibraryDesc => '商品ごとの写真。先頭の写真が商品名の前に表示されます';

  @override
  String get plSearchHint => '商品名・JAN・品番・メーカーで検索';

  @override
  String get plWithoutImages => '写真なしのみ';

  @override
  String get plNoProducts => '該当する商品がありません';

  @override
  String plImageCount(int count) {
    return '写真$count枚';
  }

  @override
  String get plNoImages => '写真がまだありません';

  @override
  String get plAddPhoto => '写真を追加';

  @override
  String get plFromCamera => 'カメラで撮る';

  @override
  String get plFromGallery => '写真を選ぶ';

  @override
  String get plPutFirst => '先頭に置く（商品名の前に表示）';

  @override
  String get plFace => '表紙';

  @override
  String get plMakeFace => '先頭にする';

  @override
  String get plWithdraw => '取り下げ';

  @override
  String get plWithdrawConfirm => 'この写真を取り下げますか？（記録は残ります）';

  @override
  String get plUploaded => '写真を追加しました';

  @override
  String get plReorderHint =>
      'ドラッグで並べ替えできます。先頭の写真（表紙）が、入荷・検品・棚入れ・ピッキング・出荷・発注などの画面で商品名の前に表示されます。';

  @override
  String get plFaceHint => '先頭の写真（表紙）が、各画面で商品名の前に表示されます。';

  @override
  String get plGalleryTitle => '商品の写真';

  @override
  String get plOpenLibrary => '商品の写真';

  @override
  String get plTabPhotos => '写真';

  @override
  String get plTabAttributes => '属性';

  @override
  String get plTabSuppliers => '仕入先別';

  @override
  String get plAttributesHint =>
      '自社の値です。仕入先ごとの書き方（例: カラー「BK」）は「仕入先の呼び名」に並び、読み取りのときに自社の値（色「黒」）に置き換えられます。';

  @override
  String get plAttrNew => '属性を追加';

  @override
  String get plAttrName => '属性名';

  @override
  String get plAttrUnit => '単位（任意）';

  @override
  String get plAttrValue => '値';

  @override
  String get plAttrHeading => '見出し（例: カラー）';

  @override
  String get plSuppliersHint =>
      '仕入先ごとの呼び名・品番・JAN・メーカーと属性の書き方。事前学習・取込・検品で確認したものが自動でたまります。';

  @override
  String get plNoSuppliers => 'まだ仕入先の呼び名はありません';

  @override
  String get plSupplierAdd => '仕入先の呼び名を追加';

  @override
  String get plSupplier => '仕入先';

  @override
  String get plSupplierSaved => '保存しました';

  @override
  String get plWritings => 'これまでの書き方';

  @override
  String get plAdopt => '自社の値にする';

  @override
  String plRemoveSupplierConfirm(String name) {
    return '$name の呼び名と属性を外しますか？（読み取り用の辞書は残ります）';
  }

  @override
  String get ntFieldAttr => '属性';

  @override
  String ntAttr(String name) {
    return '属性: $name';
  }

  @override
  String ntLearnedLibrary(int profiles, int attributes) {
    return '学習済み：仕入先の呼び名$profiles件・属性$attributes件';
  }

  @override
  String get featNameFormats => '商品様式';

  @override
  String get featNameFormatsDesc => '表示名の組み立て方（様式）と、メーカー名・色などの呼び方を一括で変更';

  @override
  String get nfTitle => '商品様式';

  @override
  String get nfTabFormats => '様式';

  @override
  String get nfTabMakers => 'メーカー';

  @override
  String get nfTabValues => '属性の値';

  @override
  String get nfIntro =>
      '表示名は「商品名」とメーカー・品番・サイズ・色などの部品から、選んだ様式で組み立てられます。様式を変えると、その様式を使う表示名がすべて作り直されます。手入力の表示名はそのまま残ります。';

  @override
  String get nfDefault => '既定';

  @override
  String nfProducts(int count) {
    return '$count件の商品';
  }

  @override
  String get nfNew => '様式を追加';

  @override
  String get nfEdit => '様式の編集';

  @override
  String get nfName => '様式の名前';

  @override
  String get nfTemplate => '組み立て方';

  @override
  String get nfTemplateHint => '「基本名」は必ず入れてください';

  @override
  String get nfInsert => '差し込む項目（タップで追加）';

  @override
  String get nfPartBase => '基本名';

  @override
  String get nfPartMaker => 'メーカー';

  @override
  String get nfPartCode => '品番';

  @override
  String get nfPartJan => 'JAN';

  @override
  String get nfPartUnit => '単位';

  @override
  String get nfSample => '例';

  @override
  String get nfSampleBase => 'ボールペン';

  @override
  String get nfSampleMaker => 'サンプル文具';

  @override
  String get nfSampleUnit => '本';

  @override
  String get nfSampleColor => '赤';

  @override
  String get nfMakeDefault => '新しい商品の既定の様式にする';

  @override
  String get nfPreview => '実際の表示名の変わり方';

  @override
  String get nfPreviewRefresh => '確認';

  @override
  String get nfPreviewNone => 'この様式の商品はまだありません';

  @override
  String get nfNeedsBase => '組み立て方に「基本名」を入れてください';

  @override
  String get nfNeedsName => '様式の名前を入れてください';

  @override
  String nfSaved(int count) {
    return '保存しました。$count件の表示名を作り直しました';
  }

  @override
  String get nfSearchMaker => 'メーカーを検索（別表記でも可）';

  @override
  String get nfMakersHint =>
      'メーカー名を変えると、そのメーカーの商品名もすべて変わります。旧名は今後も同じメーカーとして読み取ります。';

  @override
  String get nfRename => 'メーカー名を変える';

  @override
  String get nfNewName => '新しい名前';

  @override
  String nfDialects(int count) {
    return '別表記$count件';
  }

  @override
  String nfMakerRenamed(int count) {
    return '$count件の商品に反映しました';
  }

  @override
  String get nfValuesHint =>
      '属性の値の呼び方を一括で変えます（例：色「赤」→「レッド」）。その値を持つ商品の名前と、仕入先の書き方の対応も変わります。旧い値は今後も新しい値として読み取ります。';

  @override
  String get nfAttribute => '属性';

  @override
  String get nfFrom => '今の値';

  @override
  String get nfTo => '新しい値';

  @override
  String get nfRenameEverywhere => '一括で変更';

  @override
  String nfValueRenamed(int count) {
    return '$count件の商品を変更しました';
  }

  @override
  String get pnTitle => '表示名の組み立て';

  @override
  String get pnBaseName => '商品名（お店で表示される一般的な名前）';

  @override
  String get pnUnit => '単位';

  @override
  String get pnListPrice => '定価';

  @override
  String get pnFormat => '様式';

  @override
  String pnFormatDefault(String name) {
    return '既定の様式（$name）';
  }

  @override
  String get pnManual => '表示名を手入力する（様式を使わない）';

  @override
  String get pnName => '表示名';

  @override
  String get pnPreview => '表示名';

  @override
  String get pnLegacy => 'この商品はまだ部品に分かれていません。商品名を入れると様式で表示名が作られます。';

  @override
  String get pnAttrsHint => 'サイズ・色などは商品の写真画面の「属性」タブで設定します';

  @override
  String get pnNeedsBase => '商品名を入れてください';

  @override
  String get pnSaved => '表示名を更新しました';

  @override
  String rpOpen(int count) {
    return '未登録の商品を自社様式で登録（$count）';
  }

  @override
  String get rpTitle => '自社様式で商品登録';

  @override
  String get rpIntro =>
      '書類の行から、自社の様式に整えた商品案を作りました。確認・修正して登録してください。登録すると、この仕入先の書き方も一緒に学習します。';

  @override
  String get rpNone => '登録できる新しい商品はありません（JANの無い行と登録済みの商品は除きます）';

  @override
  String get rpFromCode => '書類に商品名がありません。品番を仮の名前にしています';

  @override
  String rpRegister(int count) {
    return '$count件を登録';
  }

  @override
  String rpRegistered(int count) {
    return '$count件の商品を登録しました';
  }

  @override
  String get rpNeedsMaker => '選んだ商品にはメーカーと基本名が必要です';

  @override
  String get ntFieldListPrice => '定価';

  @override
  String get ntFieldDiscountRate => '掛率';

  @override
  String get ntFieldUnit => '単位';

  @override
  String get ntFieldSupplierCode => '仕入先の商品コード';

  @override
  String get ntMatchRegistered => '自社様式で新規登録';

  @override
  String get featFieldLibrary => '項目ライブラリー';

  @override
  String get featFieldLibraryDesc =>
      '取引先ごとに違う見出し（JAN・JANコード・ジャパンコード…）をまとめ、システムで表示する名前を決める';

  @override
  String get flTitle => '項目ライブラリー';

  @override
  String get flIntro =>
      '書類の列の意味（JAN・メーカー・品番など）ごとに、各社がどんな見出しで書いてくるかをまとめています。見出しは取り込みや事前学習で自動的に増えます。鉛筆のボタンで、このシステムで表示する名前を言語ごとに決められます（空欄は標準の名前）。';

  @override
  String flBuiltIn(String name) {
    return '標準の名前：$name';
  }

  @override
  String get flEditNames => '表示名を決める';

  @override
  String flNamesHint(String name) {
    return '空欄の言語は標準の名前「$name」のままです。';
  }

  @override
  String get flLangJa => '日本語';

  @override
  String get flLangEn => '英語';

  @override
  String get flLangZh => '中国語';

  @override
  String get flSaved => '表示名を保存しました';

  @override
  String flHeadings(int count) {
    return '各社の見出し $count件';
  }

  @override
  String get flAddHeading => '見出しを追加';

  @override
  String flAddHeadingTo(String name) {
    return '「$name」の見出しを追加';
  }

  @override
  String get flHeading => '見出し（書類に書かれているとおり）';

  @override
  String get flEveryone => '全社共通';

  @override
  String flOnlyFor(String name) {
    return '$name だけ';
  }

  @override
  String flHeadingAdded(String header) {
    return '「$header」を追加しました';
  }

  @override
  String get flAttributes => '商品の属性';

  @override
  String get flAttributesHint => '色・サイズなどの属性の名前は、商品の写真画面の「属性」タブで変えられます。';

  @override
  String get ntFieldUpstreamCode => '取引先の仕入先コード';

  @override
  String get ntFieldCustomerCode => '得意先コード（先方での当社コード）';

  @override
  String get ntFlagJanExponent => 'JANが指数表記（4.90E+12など）で桁が失われています';

  @override
  String get pcRulesTitle => '取引先コードの採番';

  @override
  String get pcRulesHint =>
      '新しい取引先にコードを入れなかったとき、この規則で自社のコードを振ります。あとから取引先ごとに変更できます。';

  @override
  String get pcPrefix => '頭文字';

  @override
  String get pcDigits => '桁数';

  @override
  String get pcNext => '次の番号';

  @override
  String pcNextCode(String code) {
    return '次に振るコード：$code';
  }

  @override
  String get pcRulesSaved => '採番の規則を保存しました';

  @override
  String get pcIssueMissing => '未採番の取引先に振る';

  @override
  String pcIssued(int count) {
    return '$count社にコードを振りました';
  }

  @override
  String get pcOurCode => '自社の取引先コード';

  @override
  String get pcAutoHint => '空欄なら採番の規則で自動的に振ります';

  @override
  String get pcTheirCode => '先方での当社コード（得意先コード）';

  @override
  String get pcTheirCodeHint => '相手の請求書・見積書にある当社の番号。書類から自動で入ることもあります';

  @override
  String pcOurCodeShort(String code) {
    return '自社コード $code';
  }

  @override
  String pcTheirCodeShort(String code) {
    return '先方での当社 $code';
  }

  @override
  String get pcVendorCodesTitle => 'この取引先の仕入先コード';

  @override
  String get pcVendorCodesHint => '取引先が自分の仕入先（メーカー等）に付けている番号です。自社のコードではありません。';

  @override
  String get ntFlagJanDisplayExponent =>
      'JANの表示が指数表記（4.90E+12など）です。中身の13桁で読み取りました';

  @override
  String get ntFlagJanRestored =>
      'JANの桁が失われていたため、品番の商品から補いました（先頭の桁は一致）。確認してください';

  @override
  String get ntFlagJanRestoreMismatch =>
      'JANの桁が失われています。品番の商品とJANの先頭の桁が合わないため、補っていません';

  @override
  String get ntFlagJanCodeMismatch => 'JANと品番が別の商品を指しています';

  @override
  String get ntAltCodeProduct => '品番から引いた商品';

  @override
  String get ntMatchJanRestored => '品番から補ったJAN';

  @override
  String importJanWarnings(int count) {
    return 'JANの確認が必要な行が$count行あります（⚠をタップすると、警告が正しかったか報告できます）';
  }

  @override
  String importJanDisplayExponent(int count) {
    return '$count行のJANはファイル上で指数表記（4.90E+12など）で表示されていますが、中身の13桁で正しく読み取りました。CSVで保存し直すと桁が消えるので、Excel（.xlsx）のまま送ってもらってください';
  }

  @override
  String get wrTitle => '警告の確認';

  @override
  String get wrQuestion => 'この警告は正しかったですか？ 答えは警告のルールの見直しに使います。';

  @override
  String get wrNote => 'メモ（任意）';

  @override
  String get wrNoteHint => '例：ケース品と単品で同じ品番';

  @override
  String get wrRight => '正しかった';

  @override
  String get wrWrong => '誤り（問題なかった）';

  @override
  String get wrThanks => '報告しました。警告の見直しに使います';

  @override
  String get wrStatsTitle => '警告の正確さ';

  @override
  String get wrStatsHint => '確認した人が「正しかった／誤り」と報告した数です。誤りが多い警告はルールを見直します。';

  @override
  String get wrStatsEmpty => 'まだ報告はありません。行の⚠をタップすると報告できます';

  @override
  String wrRightCount(int count) {
    return '正しい $count';
  }

  @override
  String wrWrongCount(int count) {
    return '誤り $count';
  }

  @override
  String get ntFieldMulti => '複数項目（区切って読む）';

  @override
  String get ntFieldMultiPick => '複数項目（区切って読む）…';

  @override
  String ntMultiOf(String parts) {
    return '複数：$parts';
  }

  @override
  String get ntPartSkip => '読まない';

  @override
  String get ntSepAuto => '自動（／か / があればそれで、なければ空白）';

  @override
  String get ntSepSpace => '空白';

  @override
  String ntSepChar(String sep) {
    return '「$sep」';
  }

  @override
  String get ntSeparator => '区切り';

  @override
  String ntPartsTitle(String header) {
    return '「$header」の分け方';
  }

  @override
  String get ntPartsHint =>
      'この欄に入っている項目を、左から順にタップして並べてください。最後の項目には残りがすべて入ります（品番に空白があっても切れません）。';

  @override
  String get ntPartsEmpty => 'まだ選んでいません';

  @override
  String get ntPartsAdd => '項目を追加';

  @override
  String get ntFlagTotalMismatch => '明細の合計が書類の合計と合いません';

  @override
  String get ntReadPdfText => 'PDFの文字をそのまま読み取り';

  @override
  String get ntNotesTitle => '書式メモ（AIへの指示）';

  @override
  String get ntNotesHint => 'この取引先の書類の読み方を書いておくと、PDFや写真を読むたびにAIに伝えます';

  @override
  String get ntNotesExample => '例：JANは「備考」欄にあります。品番の前の「9A」「8E」などの記号は読まない。';

  @override
  String get ntNotesSaved => '書式メモを保存しました';

  @override
  String totalsOk(String sum) {
    return '明細の合計 $sum が書類の合計と一致しました';
  }

  @override
  String totalsMismatch(String sum, String expected) {
    return '明細の合計 $sum が書類の合計 $expected と合いません。数量や単価を読み間違えた行がある可能性があります';
  }

  @override
  String totalsNotFound(String sum) {
    return '明細の合計 $sum が、書類のどの合計とも一致しませんでした';
  }

  @override
  String get totalsReport => '警告を報告';

  @override
  String get wtSection => '重量';

  @override
  String get wtAdd => '重量を入力';

  @override
  String get wtEdit => '重量を変更';

  @override
  String get wtNone => 'まだ重量が入っていません。出荷時の総重量には入りません';

  @override
  String wtPerUnit(String weight, String unit) {
    return '$weight / 1$unit';
  }

  @override
  String wtGramsLabel(String unit) {
    return '$unitあたりの重さ';
  }

  @override
  String get wtSourceManual => '手入力';

  @override
  String get wtSourceMeasured => '実測';

  @override
  String get wtSourceWeb => 'ネットで調べた値';

  @override
  String get wtUrl => '調べたページ（任意）';

  @override
  String get wtNote => 'メモ（任意）';

  @override
  String get wtClear => '重量を消す';

  @override
  String get wtInvalid => '重さは0以上の数字で入れてください';

  @override
  String get wtPackEdit => '単位と重さを変更';

  @override
  String get wtPackageLabel => '箱・ケースそのものの重さ（任意）';

  @override
  String get wtPackageHint => '中身の重さ（入数 × 1個の重さ）に足して計算します';

  @override
  String get wtGrossLabel => '1ケースを丸ごと量った重さ（任意）';

  @override
  String get wtGrossHint => '入れると、計算よりこちらを優先します';

  @override
  String get wtPackNoUnitWeight =>
      'この商品の1個あたりの重さがまだないため、丸ごとの重さを入れない限りケースの重さは計算できません';

  @override
  String get swSection => '出荷重量の見込み';

  @override
  String get swGoods => '商品';

  @override
  String swGoodsLine(String weight) {
    return '商品だけで $weight';
  }

  @override
  String swBoxes(int count) {
    return 'ダンボール $count箱';
  }

  @override
  String get swMaterial => '梱包材';

  @override
  String get swTotal => '総重量（見込み）';

  @override
  String get swMeasured => '実際に量った重さ';

  @override
  String swMissing(int count) {
    return '$count件の商品に重量がなく、合計に入っていません';
  }

  @override
  String get swNoPlan => 'ダンボールの数はまだ決めていません';

  @override
  String get swPlanned => '予定しているダンボール';

  @override
  String swSuggest(String list) {
    return '重さからの目安: $list';
  }

  @override
  String swSuggestOne(int count) {
    return '重さからの目安 $count箱';
  }

  @override
  String swCarton(int no, String type) {
    return '$no箱目 $type';
  }

  @override
  String get swNoType => '（種類未設定）';

  @override
  String swEmpty(String weight) {
    return '箱 $weight';
  }

  @override
  String swMaterialOf(String weight) {
    return '梱包材 $weight';
  }

  @override
  String swEstimate(String weight) {
    return '見込み $weight';
  }

  @override
  String get swSetBox => 'ダンボールの種類と重さ';

  @override
  String get swPlanAction => 'ダンボールの数を決める';

  @override
  String get swBoxType => 'ダンボールの種類';

  @override
  String get ctTitle => 'ダンボールの種類';

  @override
  String get ctAdd => 'ダンボールを追加';

  @override
  String get ctEdit => 'ダンボールを変更';

  @override
  String get ctHint =>
      '出荷に使うダンボールの大きさと重さです。総重量の見込みはここの値で計算します。使わなくなったものは「使う」を切ってください（過去の出荷が名前を参照しているため消しません）。';

  @override
  String get ctName => '名前（例：100サイズ）';

  @override
  String get ctLength => '縦';

  @override
  String get ctWidth => '横';

  @override
  String get ctHeight => '高さ';

  @override
  String get ctEmptyWeight => '空のダンボールの重さ';

  @override
  String get ctMaterial => '緩衝材など梱包材の重さ';

  @override
  String get ctMaxLoad => '1箱に入れられる重さの上限';

  @override
  String ctMaxLoadOf(String kg) {
    return '上限 $kg kg';
  }

  @override
  String get ctDefault => 'いつも使う箱';

  @override
  String get ctActive => '使う';

  @override
  String get ctInactive => '使わない';

  @override
  String get ctSaved => 'ダンボールを保存しました';

  @override
  String get groupProducts => '商品';

  @override
  String get planMenu => 'その他の操作';

  @override
  String get planDelete => 'この予定を削除';

  @override
  String planDeleteQ(String number) {
    return '「$number」を削除しますか？';
  }

  @override
  String get planDeleteBody =>
      '予定明細も一緒に消えます。必要になったら「予定を取り込む」からもう一度アップロードできます。入荷を記録したあとの予定は削除できません。';

  @override
  String planDeleted(String number) {
    return '「$number」を削除しました';
  }

  @override
  String get productsListView => '一覧';

  @override
  String get productsPhotoView => '写真';

  @override
  String get productNameEnTitle => '英語名';

  @override
  String get productNameEnAdd => '英語名を入れる';

  @override
  String get productNameEnLabel => '英語名（英語・中国語の画面ではこの名前で表示）';

  @override
  String get uomPcs => '個';

  @override
  String get uomSet => 'セット';

  @override
  String get uomPack => 'パック';

  @override
  String get uomBox => '箱';

  @override
  String get uomCase => 'ケース';

  @override
  String get uomBag => '袋';

  @override
  String get uomRoll => '巻';

  @override
  String get uomSheet => '枚';

  @override
  String get uomDozen => 'ダース';

  @override
  String get uomPallet => 'パレット';

  @override
  String get productNamesTitle => '商品名（言語別）';

  @override
  String get productNamesJa => '日本語（商品名）';

  @override
  String get productNamesEn => 'English（英語の画面と、中国語名がないときに表示）';

  @override
  String get productNamesZh => '中文（中国語の画面と、中国語を選んだ印刷物に表示）';

  @override
  String get featPrintLanguage => '印刷の言語';

  @override
  String get featPrintLanguageDesc => '送り状・内容リスト・箱ラベルを何語で印刷するかと、その用語';

  @override
  String get plLanguagesTitle => '印刷する言語';

  @override
  String get plLanguagesHint =>
      '押した順に並びます。1番目が大きく、2番目以降がその下に小さく印刷されます。商品名もこの順に、その言語の名前があれば印刷されます。';

  @override
  String plPreview(String sample) {
    return '例: $sample';
  }

  @override
  String get plSaved => '保存しました';

  @override
  String get plWordsTitle => '帳票とラベルの用語';

  @override
  String get plWordsHint => '押すと日本語・英語・中国語を直せます。';

  @override
  String get plWordNeedsAll => '3つの言語すべてに入れてください';

  @override
  String get productMenu => '操作';

  @override
  String get productActivate => '有効にする';

  @override
  String get productAddOne => '商品を1件追加';

  @override
  String get productDeleteQ => 'この商品を削除しますか？';

  @override
  String productDeleteBody(String name, String jan) {
    return '$name（JAN $jan）を削除します。元に戻せません。在庫や取引で使われた商品は削除できないため、その場合は無効にします。';
  }

  @override
  String get productDeleteAction => '削除';

  @override
  String productDeleted(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get productDeleteInUseTitle => 'この商品は削除できません';

  @override
  String get productDeleteInUse =>
      '在庫・発注・入荷・出荷・請求のどれかで使われています。履歴が読めるよう、削除ではなく無効にしてください。';

  @override
  String get productDeleteNotReady =>
      '削除の機能がまだデータベースに入っていません（0119 の delete_product）。システム管理者に適用を依頼してください。';

  @override
  String get quoteImportTitle => 'ファイルから一括登録';

  @override
  String get quoteImportIntro =>
      '見積書・請求書・納品書・自社の商品カタログなど、商品が並んだファイル（Excel・PDF・写真）をAIが読み取り、メーカー・商品名・品番・JAN・規格・価格に仕分けます。まだない商品は自社の様式で登録できます。仕入先は選ばなくても読み取れます（ファイルに書かれた会社を探します）。';

  @override
  String get quoteSupplier => '仕入先';

  @override
  String get quoteChooseSupplier => '先に仕入先を選んでください';

  @override
  String get quoteChooseFile => '見積書のファイルを選ぶ';

  @override
  String get quoteRead => 'AIで読み取る';

  @override
  String get quoteReading => '読み取り中です。PDFや写真は1分ほどかかることがあります。';

  @override
  String get quoteNothingRead =>
      '商品の行が読み取れませんでした。表の見出し（JAN・商品名・単価など）があるか確かめてください。';

  @override
  String get quoteUnverified => 'AIの2回の読み取りが一部食い違いました。数字を確かめてください';

  @override
  String quoteSummary(int total, int known, int fresh, int noJan) {
    return '$total行：登録済み $known・新しい商品 $fresh・JANなし $noJan';
  }

  @override
  String quoteRegister(int count) {
    return '新しい商品を登録（$count件）';
  }

  @override
  String quoteSave(int count) {
    return '価格を保存（$count件）';
  }

  @override
  String quoteSaved(int prices, int products) {
    return '$prices件の価格を保存しました（商品 $products件）';
  }

  @override
  String get quoteLineKnown => '登録済み';

  @override
  String get quoteLineRegistered => '今回登録';

  @override
  String get quoteLineNew => '新しい商品';

  @override
  String get quoteLineNoJan => 'JANなし';

  @override
  String quoteTheirName(String name) {
    return '仕入先の表記: $name';
  }

  @override
  String quoteUnitPrice(String price) {
    return '単価 $price';
  }

  @override
  String quoteListPrice(String price) {
    return '定価 $price';
  }

  @override
  String quoteRate(String rate) {
    return '掛率 $rate';
  }

  @override
  String quoteCase(String count) {
    return '入数 $count';
  }

  @override
  String get lifecycleActive => '取扱中';

  @override
  String get lifecycleDormant => '休眠';

  @override
  String get lifecycleDiscontinued => '提供終了';

  @override
  String get lifecycleArchived => 'アーカイブ';

  @override
  String get lifecycleToActive => '取扱中に戻す';

  @override
  String get lifecycleToDormant => '休眠にする';

  @override
  String get lifecycleToDiscontinued => '提供終了にする';

  @override
  String get lifecycleToArchived => 'アーカイブする';

  @override
  String get lcSelect => '選択して一括操作';

  @override
  String lcSelected(int count) {
    return '$count件を選択中';
  }

  @override
  String lcSelectAll(int count) {
    return '表示中をすべて選択（$count件）';
  }

  @override
  String get lcClear => '選択を解除';

  @override
  String get lcChange => '状態を変える';

  @override
  String get lcHint => '商品を押すと選択／除外を切り替えます。絞り込みで対象を減らしてから「すべて選択」も使えます。';

  @override
  String lcConfirm(int count, String state) {
    return '$count件を「$state」にしますか？';
  }

  @override
  String get lcActiveBody => '入荷・出荷・発注などで、また選べるようになります。';

  @override
  String get lcDormantBody => 'しばらく扱わない商品です。入荷・出荷などで選べなくなりますが、いつでも取扱中に戻せます。';

  @override
  String get lcDiscontinuedBody =>
      'メーカーの廃番や取扱いの終了です。入荷・出荷などで選べなくなります。履歴と在庫の記録は残ります。';

  @override
  String get lcArchivedBody =>
      '普段の一覧から外して保管します。データ・履歴・在庫の記録はすべて残り、いつでも取扱中に戻せます（「状態」の絞り込みで「アーカイブ」を選ぶと見られます）。';

  @override
  String get lcReason => '理由（任意）　例：メーカー廃番';

  @override
  String lcDone(int count, String state) {
    return '$count件を「$state」にしました';
  }

  @override
  String get pfLifecycle => '状態';

  @override
  String get pfMaker => 'メーカー';

  @override
  String get pfSupplier => '仕入先';

  @override
  String get pfCategory => 'カテゴリ';

  @override
  String get pfStock => '在庫';

  @override
  String get pfStockAll => 'すべて';

  @override
  String get pfStockIn => '在庫あり';

  @override
  String get pfStockOut => '在庫なし';

  @override
  String get pfClear => '絞り込みを外す';

  @override
  String pfShowing(int shown, int total) {
    return '$shown件を表示（全$total件）';
  }

  @override
  String get pfNoneMatch => '絞り込みに合う商品がありません。条件を変えるか「絞り込みを解除」を押してください。';

  @override
  String get stockNone => '在庫なし';

  @override
  String stockLine(int onHand) {
    return '在庫 $onHand';
  }

  @override
  String stockLineReserved(int onHand, int reserved, int available) {
    return '在庫 $onHand・引当 $reserved・引当可能 $available';
  }

  @override
  String get stockTitle => '在庫（倉庫別）';

  @override
  String stockWarehouseRow(int onHand, int reserved, int available) {
    return '在庫 $onHand・引当 $reserved・引当可能 $available';
  }

  @override
  String get pdBasics => '基本情報';

  @override
  String get pdMaker => 'メーカー';

  @override
  String get pdCode => '品番';

  @override
  String get pdJan => 'JANコード';

  @override
  String get pdCategory => 'カテゴリ';

  @override
  String get pdUnit => '単位';

  @override
  String get pdListPrice => '定価';

  @override
  String get pdPrice => '販売価格';

  @override
  String get pdSuppliers => '仕入先';

  @override
  String get pdSpec => '規格';

  @override
  String get quoteSupplierOptional => '仕入先（任意）';

  @override
  String get quoteSupplierNone => '指定しない（ファイルから判断）';

  @override
  String get quoteSupplierHint => '選ぶと、その仕入先の書き方で読み、価格も保存できます';

  @override
  String get quoteSupplierDetected => 'ファイルに書かれた会社から判断しました';

  @override
  String get quoteSaveNeedsSupplier => '価格を保存するには仕入先を選んでください（商品の登録だけなら不要です）';

  @override
  String get quoteOurProduct => '登録済みの自社商品';

  @override
  String get quoteTheirCode => '先方コード';

  @override
  String get quoteCaseLabel => '入数';

  @override
  String get quoteUnitPriceLabel => '単価';

  @override
  String get quoteRateLabel => '掛率';

  @override
  String get quoteLineArchived => 'アーカイブ中';

  @override
  String get quoteLineDormant => '休眠中';

  @override
  String get quoteLineDiscontinued => '提供終了';

  @override
  String quoteInactiveNote(int count) {
    return '$count件は登録済みですが取扱中ではありません（アーカイブ・休眠・提供終了）。このままでは商品ライブラリーの一覧に出ません。';
  }

  @override
  String quoteRestore(int count) {
    return '取扱中に戻す（$count件）';
  }

  @override
  String quoteRestored(int count) {
    return '$count件を取扱中に戻しました';
  }

  @override
  String get pfNoneMatchTitle => '絞り込みに合う商品がありません';

  @override
  String pfHiddenByState(String states) {
    return '今の「状態」の絞り込みで表示されていない商品があります：$states';
  }

  @override
  String pfShowState(String state, int count) {
    return '$stateの$count件を表示';
  }

  @override
  String get pfShowEverything => 'すべての商品を表示';

  @override
  String get quoteWakePolicy =>
      'ファイルに載っている商品は扱う予定の商品とみなし、状態ごとに次のように扱います。休眠 → 取扱中に戻す／アーカイブ → 取扱中に戻す（システム管理者のみ）／提供終了 → そのまま（メーカー廃番などのため。戻すときは各行でチェック）。各行のチェックで変えられます。在庫数は入荷で増えるもので、ここでは変わりません。';

  @override
  String quoteWakeCount(int wake, int keep) {
    return '取扱中に戻す $wake件・そのまま $keep件';
  }

  @override
  String get quoteWakeLine => 'この商品を取扱中に戻す';

  @override
  String get quoteWakeDiscontinued => '提供終了の商品です（メーカー廃番など）。また扱うならチェックしてください';

  @override
  String get quoteWakeNeedsAdmin => 'アーカイブ・提供終了から戻すにはシステム管理者の権限が必要です';

  @override
  String quoteSaveAndWake(int count, int wake) {
    return '価格を保存（$count件）＋取扱中に戻す（$wake件）';
  }

  @override
  String quoteRestoredSome(int changed, int skipped) {
    return '$changed件を取扱中に戻しました（$skipped件は権限がないためそのままです）';
  }

  @override
  String supTitle(int count) {
    return '仕入先（$count社）';
  }

  @override
  String supCount(int count) {
    return '仕入先 $count社';
  }

  @override
  String supMore(int count) {
    return 'ほか$count社';
  }

  @override
  String get supCheapest => '最安';

  @override
  String get supPrimary => '主な仕入先';

  @override
  String supTheirName(String name) {
    return '先方表記: $name';
  }

  @override
  String supTheirCode(String code) {
    return '先方コード: $code';
  }

  @override
  String supUpdated(String date) {
    return '更新 $date';
  }

  @override
  String get supNoPrice => '価格未登録';

  @override
  String get pdTabOurs => '自社';

  @override
  String pdSupplierTerms(String name) {
    return '$nameの取引条件';
  }

  @override
  String get pdProductId => '商品ID';

  @override
  String get featPriceBook => '価格台帳';

  @override
  String get featPriceBookDesc =>
      '仕入先ごとの商品の呼び方・価格・掛率の台帳（支店・時期ごと）。ファイルから取り込み、商品ライブラリーとは別に管理します';

  @override
  String get clTitle => '価格台帳';

  @override
  String get clSearchHint => '商品名・メーカー・品番・JAN・仕入先の表記で検索';

  @override
  String get clEmpty => '価格台帳は空です';

  @override
  String get clEmptyBody => '「ファイルから取り込む」で、見積書・請求書・カタログなどを読み込んでください。';

  @override
  String get clInMaster => 'ライブラリー登録済み';

  @override
  String get clNotInMaster => 'ライブラリー未登録';

  @override
  String get clToMaster => '商品ライブラリーに登録';

  @override
  String clToMasterDone(int created, int linked, int skipped) {
    return '商品ライブラリーに登録しました（新規 $created件・既存とつなげた $linked件・JANかメーカーがなく登録できない $skipped件）';
  }

  @override
  String get clDelete => '価格台帳から削除';

  @override
  String clDeleteQ(int count) {
    return '$count件を価格台帳から削除しますか？';
  }

  @override
  String get clDeleteBody =>
      '価格台帳の商品と、その仕入先ごとの価格の履歴を削除します。元に戻せません。商品ライブラリー・在庫・発注・入荷などには影響しません。';

  @override
  String clDeleted(int count) {
    return '$count件を価格台帳から削除しました';
  }

  @override
  String get ciTitle => 'ファイルから取り込む';

  @override
  String get ciIntro =>
      '見積書・請求書・納品書・カタログなどのファイル（Excel・PDF・写真）をAIが読み取り、メーカー・商品名・品番・JAN・規格・価格に仕分けて価格台帳に入れます。同じJANの商品は更新されます。商品ライブラリー・在庫には影響しません。';

  @override
  String get ciTermsFor => '価格の扱い（任意）';

  @override
  String get ciBranch => '仕入先の支店';

  @override
  String get ciBranchHint => '例: 大阪支店（空欄なら全支店共通）';

  @override
  String ciValidFrom(String date) {
    return '適用開始日: $date';
  }

  @override
  String ciSummary(int total, int fresh, int known) {
    return '$total行：新しい商品 $fresh件・価格台帳にある商品の更新 $known件';
  }

  @override
  String get ciNoSupplierNote => '仕入先を選ばないと、商品だけが取り込まれ、価格は保存されません。';

  @override
  String ciImport(int count) {
    return '価格台帳に取り込む（$count件）';
  }

  @override
  String ciDone(int created, int updated, int terms) {
    return '取り込みました：新規 $created件・更新 $updated件・価格 $terms件';
  }

  @override
  String get ciLineNew => '新規';

  @override
  String get ciLineUpdate => '更新';

  @override
  String get citOverview => '概要';

  @override
  String get citSourceFile => '取り込んだファイル';

  @override
  String get citMaster => '商品ライブラリー・在庫';

  @override
  String get citFoundByJan => 'JANが同じ商品ライブラリーの商品です（まだつなげていません）';

  @override
  String get citOpenMaster => '商品ライブラリーで開く';

  @override
  String get citNotInMaster =>
      '商品ライブラリーにはまだありません。一覧で選んで「商品ライブラリーに登録」すると、在庫・発注で使えるようになります。';

  @override
  String get citCurrentTerms => '今の取引条件（仕入先・支店ごと）';

  @override
  String get citNoTerms => '価格はまだありません';

  @override
  String get citAddTerm => '取引条件を追加';

  @override
  String get citNewTerm => '新しい条件';

  @override
  String get citAddBranch => '別の支店の条件を追加';

  @override
  String get citAllBranches => '全支店共通';

  @override
  String citSupplierHint(String name) {
    return '$nameの取引条件の履歴です。新しい条件を入れると、それまでの条件は前日までで終わり、ここに残ります。';
  }

  @override
  String citFrom(String date) {
    return '$date〜';
  }

  @override
  String citPeriod(String from, String to) {
    return '$from〜$to';
  }

  @override
  String get citPast => '終了';

  @override
  String get citValidFromField => '適用開始日（YYYY-MM-DD）';

  @override
  String get citRateField => '掛率（60 または 0.6）';

  @override
  String get citTheirName => '先方の商品名';

  @override
  String get clOpenPriceBook => '価格台帳を開く';

  @override
  String get specSizeWeight => 'サイズ・重量';

  @override
  String get specWeight => '重量';

  @override
  String get specSize => 'サイズ';

  @override
  String specSizeValue(String w, String d, String h) {
    return '幅 $w × 奥行 $d × 高さ $h mm';
  }

  @override
  String get specNotEntered => '未登録';

  @override
  String get specSizeAdd => 'サイズを入力';

  @override
  String get specSizeEdit => 'サイズを変更';

  @override
  String get specWidth => '幅';

  @override
  String get specDepth => '奥行';

  @override
  String get specHeight => '高さ';

  @override
  String get specSizeNote => 'その他の表記（A4、φ10×140mm など・任意）';

  @override
  String get specSizeHint => '外箱ではなく商品そのものの外寸を、ミリ単位で入れてください。';

  @override
  String get specSizeInvalid => 'サイズは0以上の数字で入れてください';

  @override
  String get specSizeClear => 'サイズを消す';

  @override
  String get specSourceFile => 'ファイルから';

  @override
  String get specWeightField => '重量 (g)';

  @override
  String get citEdit => '商品情報を編集';

  @override
  String get citNameField => '商品名';

  @override
  String get citSaved => '保存しました';

  @override
  String get citSpecFromPriceBook =>
      'サイズ・重量・写真は価格台帳の記録です。商品ライブラリーを変えても、ここは変わりません。';

  @override
  String get citHowTheyCall => 'この仕入先での呼び方と今の条件';

  @override
  String get citRateLabel => '掛率';

  @override
  String get citTheirCodeLabel => '先方の品番';

  @override
  String get citWhere => '支店';

  @override
  String get citNoNaming => 'この仕入先での呼び方はまだ記録されていません';

  @override
  String get rmAction => '完全に削除';

  @override
  String rmQ(int count) {
    return '$count件を商品ライブラリーから完全に削除しますか？';
  }

  @override
  String get rmBody =>
      '商品ライブラリーから消え、元に戻せません。商品名・コード・単位・写真の登録も一緒に消えます。\n在庫・入荷・出荷・発注などの記録がある商品は削除されず、そのまま残ります。\n価格台帳の商品は残ります（つながりだけが外れ、同じJANで登録し直すと自動でつながります）。';

  @override
  String get rmConfirmLabel => '確認のため「削除」と入力してください';

  @override
  String get rmConfirmWord => '削除';

  @override
  String rmDone(int removed) {
    return '$removed件を完全に削除しました';
  }

  @override
  String rmDoneInUse(int removed, int inUse) {
    return '$removed件を完全に削除しました。$inUse件は在庫・入出荷などの記録があるため削除できず、残しています（アーカイブのままにしておけます）';
  }

  @override
  String get ciLineNoMaster => 'ライブラリー登録不可（JAN・メーカーなし）';

  @override
  String get pmImportFile => 'ファイルから登録';

  @override
  String get pkTitle => '梱包・総重量の見積もり';

  @override
  String get pkIntro =>
      '価格台帳にある商品のうち、まだ商品ライブラリーにないものです。仕入れると決めた商品を選んで取り込んでください。同じJANの商品が商品ライブラリーにあれば、新しく作らずにつなぎます。価格台帳の記録はそのまま残ります。';

  @override
  String get pkEmpty => '取り込める商品はありません';

  @override
  String get pkEmptyBody =>
      '価格台帳の商品は、すべて商品ライブラリーに入っています。価格台帳が空のときは、先に「価格台帳」でファイルを取り込んでください。';

  @override
  String pkSelectAll(int count) {
    return '取り込めるものをすべて選ぶ（$count件）';
  }

  @override
  String pkImport(int count) {
    return '選んだ$count件を商品ライブラリーに取り込む';
  }

  @override
  String get pkBlocked => 'JAN・メーカーなし（取り込めません）';

  @override
  String get pmFromPriceBook => '価格台帳から取り込む';

  @override
  String get libImportTitle => 'ファイルから商品ライブラリーに登録';

  @override
  String get libImportIntro =>
      '自社で作ったExcel・CSV・PDF・写真などの商品一覧をAIが読み取り、メーカー・商品名・品番・JAN・属性・サイズ・重量に仕分けて、商品ライブラリーに直接登録します。同じJANの商品は内容を更新します。価格台帳には記録しません（仕入先の見積は「価格台帳」で取り込んでください）。';

  @override
  String libImportSummary(int total, int fresh, int known, int blocked) {
    return '$total行：新規 $fresh件・更新 $known件・登録できない $blocked件（JANかメーカーがない）';
  }

  @override
  String libImportAction(int count) {
    return '商品ライブラリーに登録（$count件）';
  }

  @override
  String libImportDone(int created, int updated, int skipped) {
    return '登録しました：新規 $created件・更新 $updated件・登録できなかった $skipped件';
  }

  @override
  String libImportInactive(int count) {
    return '更新した商品のうち$count件はアーカイブ・休眠などのままです。使うときは一覧で選んで「取扱中に戻す」を押してください。';
  }

  @override
  String get libLineNew => '新規';

  @override
  String get libLineUpdate => '更新';

  @override
  String get pmNew => '新規登録';

  @override
  String get pmNewTitle => '商品の登録方法を選んでください';

  @override
  String get pmNewFileDesc =>
      'Excel・CSV・PDF・写真などの商品一覧を価格台帳に読み込み、続けて登録する商品を選びます';

  @override
  String get pmNewPriceBookDesc =>
      '見積・請求書・商品一覧などのファイルは価格台帳で読み込み、ここで登録する商品を選びます';

  @override
  String get pmNewManual => '手動で1件追加';

  @override
  String get pmNewManualDesc => '項目を入力して1件ずつ登録します（必須の項目はありません）';

  @override
  String get plTabList => '商品一覧';

  @override
  String plTabAlerts(int count) {
    return 'アラート（$count）';
  }

  @override
  String get alEmpty => 'アラートはありません';

  @override
  String get alEmptyBody => 'ファイルから登録したとき、JANや品番がすでに登録されている行はここに入り、登録されません。';

  @override
  String get alHint =>
      'ここにある行は登録されていません。必要なら、登録済みの商品を開いて編集するか、内容を直してから登録し直してください。';

  @override
  String get alReasonJanExists => 'JANがすでに登録されています';

  @override
  String get alReasonJanInFile => '同じファイルの中でJANが重複しています';

  @override
  String get alReasonSkuExists => '品番がすでに登録されています';

  @override
  String alExisting(String name) {
    return '登録済みの商品：$name';
  }

  @override
  String alFrom(String file, int row) {
    return '$file　$row行目';
  }

  @override
  String get alOpenExisting => '登録済みの商品を開く';

  @override
  String alDeleteSelected(int count) {
    return '選んだアラートを削除（$count件）';
  }

  @override
  String alDeleteAll(int count) {
    return 'アラートをすべて削除（$count件）';
  }

  @override
  String alDeleteQ(int count) {
    return '$count件のアラートを完全に削除しますか？';
  }

  @override
  String get alDeleteBody => 'アラートの記録だけが消え、元に戻せません。商品ライブラリーの商品には影響しません。';

  @override
  String alDeleted(int count) {
    return '$count件のアラートを削除しました';
  }

  @override
  String libImportSummary2(int total, int fresh, int alerts) {
    return '$total行：登録 $fresh件・アラート $alerts件（JAN・品番が登録済み、またはファイル内で重複）';
  }

  @override
  String libImportDone2(int created, int alerts) {
    return '登録しました：$created件・アラート $alerts件（アラートのタブで確認できます）';
  }

  @override
  String get libLineAlert => 'アラート（重複）';

  @override
  String get pfDupTitle => '同じJAN・品番の商品があります';

  @override
  String pfDupJanBody(String name) {
    return 'このJANは「$name」で登録済みのため、登録できません。';
  }

  @override
  String pfDupSkuBody(String name) {
    return 'この品番は「$name」で登録済みのため、登録できません。';
  }

  @override
  String get productColor => '色';

  @override
  String get productNewHint => '入力した項目だけで登録できます（必須の項目はありません）。';

  @override
  String get productNameRequiredEdit => '商品名を入力してください';

  @override
  String get ntFlagQtyFromAmount => '数量＝金額÷単価（行に数量が無いため計算）';

  @override
  String get featCompanyProfile => '自社情報';

  @override
  String get featCompanyProfileDesc =>
      '自社の名前・別名・登録番号。書類の宛先（自社）と発行元（仕入先）を見分けるのに使います';

  @override
  String get featEvidence => 'アップロード履歴';

  @override
  String get featEvidenceDesc => '読み込んだ納品書・請求書・見積書などのファイルを証拠として保管し、いつでも再ダウンロード';

  @override
  String get cpHint =>
      '書類を読むとき、ここの名前（別名を含む）と登録番号の会社は宛先＝自社として扱い、もう一方の会社を仕入先として読み取ります。';

  @override
  String get cpNotSet =>
      '自社名がまだ設定されていません。設定すると仕入先の判定がより確実になります（未設定でも、宛名「〇〇御中」や登録番号・住所の位置から判定します）。';

  @override
  String get cpName => '会社名';

  @override
  String get cpNameKana => '会社名（カナ）';

  @override
  String get cpNameEn => '会社名（英語）';

  @override
  String get cpAliases => '別名・略称・旧社名・支店名（1行に1つ）';

  @override
  String get cpRegNo => '登録番号（T＋13桁）';

  @override
  String get cpPostal => '郵便番号';

  @override
  String get cpAddress => '住所';

  @override
  String get cpPhone => '電話';

  @override
  String get cpFax => 'FAX';

  @override
  String get cpEmail => 'メール';

  @override
  String get cpSave => '保存';

  @override
  String get cpSaved => '自社情報を保存しました';

  @override
  String get cpNameRequired => '会社名を入力してください';

  @override
  String get cpReadOnly => '変更するにはユーザー管理の権限が必要です';

  @override
  String get cpSuggestions => '最近の書類の宛先';

  @override
  String get cpSuggestionsHint =>
      '読み込んだ書類で「〇〇御中」と書かれていた会社です。自社なら社名か別名に入れてください。';

  @override
  String cpSuggestionCount(int count) {
    return '$count件';
  }

  @override
  String get cpUseAsName => '社名にする';

  @override
  String get cpAddAlias => '別名に追加';

  @override
  String get evSupplierCandidates => '書類にある他の会社:';

  @override
  String evAddressee(String name) {
    return '宛先（自社）: $name';
  }

  @override
  String get evSearch => 'ファイル名・仕入先・伝票番号で検索';

  @override
  String get evAll => 'すべて';

  @override
  String get evPurposePlan => '入荷・納品照合';

  @override
  String get evPurposeShipment => '出荷';

  @override
  String get evPurposeTraining => '事前学習';

  @override
  String get evPurposeQuote => '見積';

  @override
  String get evPurposePriceBook => '価格台帳';

  @override
  String get evPurposeLibrary => '商品ライブラリー';

  @override
  String get evPurposeOcr => '納品書の写真';

  @override
  String get evDownload => 'ダウンロード';

  @override
  String get evDownloaded => 'ファイルを保存しました';

  @override
  String get evEmpty => '保管されたファイルはまだありません';

  @override
  String get evEmptyBody => '納品照合・出荷・見積などでファイルを読み込むと、ここに自動で保管されます。';

  @override
  String evCommitted(String ref) {
    return '登録済み $ref';
  }

  @override
  String get evNotCommitted => '読み取りのみ（未登録）';

  @override
  String evLines(int count) {
    return '$count行';
  }

  @override
  String get evFile => '元のファイル';

  @override
  String get featAiHealth => 'AIの稼働状況';

  @override
  String get featAiHealthDesc => 'AIが正しく動いているかを、応答率・応答時間・読み取りの一致率・合計の一致率で判定します';

  @override
  String get ahVerdictGood => '正常';

  @override
  String get ahVerdictWarn => '注意';

  @override
  String get ahVerdictBad => '異常';

  @override
  String get ahVerdictUnknown => 'データなし';

  @override
  String get ahPeriod24h => '24時間';

  @override
  String get ahPeriod7d => '7日間';

  @override
  String get ahPeriod30d => '30日間';

  @override
  String get ahAvailability => '応答率';

  @override
  String get ahAvailabilityFormula => '正常に返った回数 ÷ 呼び出した回数';

  @override
  String get ahLatency => '応答時間（遅い方の5%）';

  @override
  String get ahLatencyFormula => '応答した呼び出しを速い順に並べて95%目の時間';

  @override
  String get ahAgreement => '読み取りの一致率';

  @override
  String get ahAgreementFormula => '1 −（2回の読み取りで食い違った行＋確認で追加・削除された行）÷ AIが読んだ行';

  @override
  String get ahTotals => '合計の一致率';

  @override
  String get ahTotalsFormula => '明細の合計が書類の合計と合ったファイル ÷ 比べられたファイル';

  @override
  String ahThresholdHigher(String good, String warn) {
    return '正常 $good 以上・注意 $warn 以上・それ未満は異常';
  }

  @override
  String ahThresholdLower(String good, String warn) {
    return '正常 $good 以下・注意 $warn 以下・それを超えると異常';
  }

  @override
  String ahCalls(int total, int ok, int failed) {
    return '呼び出し $total回（成功 $ok・失敗 $failed）';
  }

  @override
  String ahTokens(String input, String output) {
    return '使用トークン 入力 $input・出力 $output';
  }

  @override
  String ahFiles(int files, int aiFiles) {
    return '読み込んだファイル $files件（うちAIで読んだもの $aiFiles件）';
  }

  @override
  String ahLastCall(String when) {
    return '最後の呼び出し $when';
  }

  @override
  String ahLastOk(String when) {
    return '最後に成功 $when';
  }

  @override
  String get ahBlockingNoKey =>
      'サーバーに GEMINI_API_KEY が設定されていません。Supabase のシークレットに設定してください。';

  @override
  String get ahBlockingAuth =>
      'APIキーが拒否されました（無効・削除済み・別のプロジェクト）。Google AI Studio でキーを確認してください。';

  @override
  String get ahBlockingQuota =>
      'AIの利用枠（前払いクレジット・回数上限）を使い切っています。Google AI Studio（ai.studio/projects）で残高と請求設定を確認してください。';

  @override
  String get ahKindNoKey => 'キー未設定';

  @override
  String get ahKindAuth => 'キー拒否';

  @override
  String get ahKindQuota => '回数上限';

  @override
  String get ahKindOverload => '混雑・障害';

  @override
  String get ahKindBadRequest => '要求エラー';

  @override
  String get ahKindNetwork => '接続できない';

  @override
  String get ahKindParse => '応答の形式違い';

  @override
  String get ahKindOther => 'その他';

  @override
  String get ahRecentErrors => '最近のエラー';

  @override
  String get ahNoErrors => 'この期間のエラーはありません';

  @override
  String get ahPing => '接続テスト';

  @override
  String ahPingOk(int ms, String model) {
    return '接続OK（$ms ms・$model）';
  }

  @override
  String ahPingFailed(String kind) {
    return '接続できません: $kind';
  }

  @override
  String get ahHowJudged => '判定のしかた';

  @override
  String get ahHowJudgedBody =>
      '4つの指標のうち一番悪い判定が全体の判定です（データのない指標は数えません）。最後の呼び出しがキー未設定・キー拒否・回数上限で失敗していれば、ほかの指標に関係なく「異常」になります。';

  @override
  String get ahRefresh => '更新';

  @override
  String get errorAiCredits =>
      'AIの利用枠（前払いクレジット・回数上限）を使い切っているため、AIで読み取れませんでした。Google AI Studio で残高と請求設定を確認してください。Excel・CSV と文字の入ったPDFはAIなしでも読み取れます。';

  @override
  String get errorAiKey =>
      'AIのAPIキーが使えないため、AIで読み取れませんでした。管理 → AIの稼働状況 で接続テストをしてください。';

  @override
  String get ibStateDraft => '下書き';

  @override
  String get ibStateExpected => '入荷待ち';

  @override
  String get ibStatePartial => '一部入荷';

  @override
  String get ibStateReceived => '入荷済';

  @override
  String get ibStateOver => '超過入荷';

  @override
  String get ibStateClosed => '締め（不足あり）';

  @override
  String get ibStateCancelled => '取消';

  @override
  String get ibStateOnHold => '保留';

  @override
  String get ibDocPurchaseConfirmation => '注文確認書';

  @override
  String get ibDocDeliverySchedule => '納品予定表';

  @override
  String get ibDocDeliveryNote => '納品書';

  @override
  String get ibDocInvoice => '請求書';

  @override
  String get ibDocOther => 'その他';

  @override
  String get ibDocType => '書類の種類';

  @override
  String get ibExpectedArrival => '予定入荷日';

  @override
  String get ibScheduledInspection => '予定検品日';

  @override
  String get ibUndated => '未定';

  @override
  String get ibSetDate => '日付を選ぶ';

  @override
  String get ibClearDate => '未定にする';

  @override
  String get ibChange => '変更';

  @override
  String get ibInvoiceNote =>
      '請求書の数量は入荷の実績になりません。入荷予定の候補として登録し、実際に届いた数は入荷受付で確定します。';

  @override
  String get ibDatesSection => '書類と予定';

  @override
  String get ibDatesHint =>
      '仕入先から日付をもらっていなければ「未定」のままにしてください。今日や明日を勝手に入れることはありません。';

  @override
  String ibUseDocDate(String date) {
    return '書類の日付（$date）を予定入荷日にする';
  }

  @override
  String get ibDuplicateTitle => 'この書類は既に登録されています';

  @override
  String get ibDuplicateSameFile => '同じファイル';

  @override
  String get ibDuplicateSameNumber => '同じ書類番号';

  @override
  String get ibOpenExisting => '既存データを開く';

  @override
  String get ibUpdateExisting => 'この書類で既存の入荷予定を更新';

  @override
  String get ibRegisterSeparately => '別書類として登録';

  @override
  String get ibUpdatedExisting => '既存の入荷予定を更新しました';

  @override
  String ibMatchPercent(int pct) {
    return '一致度 $pct%';
  }

  @override
  String get ibMatchNeedsCheck => '要確認';

  @override
  String get ibCandidates => '候補';

  @override
  String get ibUseCandidate => 'この商品で確定';

  @override
  String get ibNewProductCandidate => '新商品候補 — 一致する商品がありません';

  @override
  String get ibDetailTitle => '入荷予定';

  @override
  String get ibPlanned => '予定';

  @override
  String get ibReceivedQty => '入荷済';

  @override
  String get ibRemaining => '残';

  @override
  String ibOverQty(int n) {
    return '超過 $n';
  }

  @override
  String ibPlanTotals(int planned, int received, int remaining) {
    return '予定 $planned・入荷済 $received・残 $remaining';
  }

  @override
  String ibExpectedOn(String date) {
    return '予定日 $date';
  }

  @override
  String get ibReceiveAction => '入荷受付';

  @override
  String get ibLinesSection => '商品ごとの予定と入荷';

  @override
  String get ibReceiptsSection => '入荷実績（分納）';

  @override
  String ibReceiptSeq(int n) {
    return '第$n回入荷';
  }

  @override
  String get ibNoReceipts => 'まだ入荷はありません';

  @override
  String get ibArrivedOn => '実際の入荷日';

  @override
  String get ibInspectionPending => '検品待ち';

  @override
  String get ibInspectionDone => '検品完了';

  @override
  String ibInspectionScheduled(String date) {
    return '検品予定 $date';
  }

  @override
  String ibInspectionStarted(String date) {
    return '検品開始 $date';
  }

  @override
  String ibInspectionCompleted(String date) {
    return '検品完了 $date';
  }

  @override
  String ibInspectionPassFail(int pass, int fail) {
    return '合格 $pass・不合格 $fail';
  }

  @override
  String ibInspectionProposed(String date) {
    return '検品予定日は $date です。';
  }

  @override
  String get ibMoveInspection => '検品予定日を変更';

  @override
  String get ibDocumentsSection => '添付ファイル';

  @override
  String get ibNoDocuments => '添付ファイルはありません';

  @override
  String get ibHistorySection => '入荷予定の履歴';

  @override
  String get ibDatesSaved => '保存しました';

  @override
  String get ibHold => '保留にする';

  @override
  String get ibUnhold => '保留を解除';

  @override
  String ibEvCreated(String date) {
    return '入荷予定を作成（予定日: $date）';
  }

  @override
  String ibEvExpectedChanged(String from, String to) {
    return '予定入荷日: $from → $to';
  }

  @override
  String ibEvInspectionDateChanged(String from, String to) {
    return '予定検品日: $from → $to';
  }

  @override
  String ibEvStateChanged(String from, String to) {
    return '状態: $from → $to';
  }

  @override
  String get ibEvReceived => '入荷を受け付けました';

  @override
  String ibEvArrivalSet(String from, String to) {
    return '実際の入荷日: $from → $to';
  }

  @override
  String ibEvOverReceipt(String choice) {
    return '予定超過を受付（$choice）';
  }

  @override
  String get ibEvCancelled => '入荷を取り消しました';

  @override
  String ibEvItemRecorded(String jan, String qty) {
    return '受入 $jan ×$qty';
  }

  @override
  String get ibEvInspectionOpened => '検品待ちに登録';

  @override
  String get ibEvInspectionConfirmed => '検品を完了しました';

  @override
  String get ibOverTitle => '予定数量を超えています';

  @override
  String ibOverLine(int planned, int received, int arriving, int over) {
    return '予定 $planned・入荷済 $received・今回 $arriving・超過 $over';
  }

  @override
  String get ibOverAccept => '全量受入';

  @override
  String get ibOverCap => '予定数のみ受入';

  @override
  String get ibOverHold => '超過分は保留で受入';

  @override
  String get ibOverAcceptNoPermission =>
      '全量受入には承認の権限が必要です。保留で受け入れると、権限のある人が後で判断できます。';

  @override
  String ibCandidatesApplied(int n) {
    return '納品書の数量 $n 件を候補として入れました。届いた数を確認してから確定してください。';
  }

  @override
  String get ibTodayTitle => '今日の入荷';

  @override
  String get ibTodayDue => '今日の入荷予定';

  @override
  String get ibTodayOverdue => '遅れ';

  @override
  String get ibTodayUndated => '予定日未定';

  @override
  String get ibTodayAwaitingInspection => '検品待ち';

  @override
  String get ibTodayPutaway => '棚入れ待ち';

  @override
  String get ibTodayEmpty => 'この先1週間の入荷予定はありません';

  @override
  String get ibProductHistory => '仕入先・入荷・検品の履歴';

  @override
  String get ibSupplierNames => '仕入先での呼び名';

  @override
  String get ibAliases => 'AI認識用別名';

  @override
  String get ibOpenPlans => '入荷待ちの予定';

  @override
  String get ibNoHistory => '入荷の記録はまだありません';

  @override
  String ibLastSeen(String date) {
    return '最終 $date';
  }

  @override
  String get featSupplierProductNames => '仕入先商品名';

  @override
  String get featSupplierProductNamesDesc => '仕入先ごとの商品名・コードと、それが指す自社の商品';

  @override
  String get spnSearchHint => '仕入先の商品名・コード・JAN・自社商品名で探す';

  @override
  String get spnEmpty => '仕入先商品名はまだありません';

  @override
  String get spnEmptyBody => '仕入先ファイルの行を自社の商品に紐付けると、ここに自動で登録されます。';

  @override
  String get rpEnglishName => '英語標準名';

  @override
  String get rpSuggestEnglish => 'AIで英語標準名を提案';

  @override
  String get rpSuggestEnglishHint => '提案は確定されません。確認・修正してから登録してください。仕入先名は入りません。';

  @override
  String rpEnglishSuggested(int n) {
    return '$n 件の英語名を提案しました';
  }

  @override
  String get akTitle => 'Gemini APIキー';

  @override
  String get akIntro =>
      'AIを呼ぶときに使うキーです。登録したキーは暗号化して保存し、画面には末尾4文字だけを表示します。使うキーを選ぶと、1分以内に切り替わります。';

  @override
  String get akAdd => 'キーを登録';

  @override
  String get akEdit => 'キーを編集';

  @override
  String get akServerKey => 'サーバーの設定キー（GEMINI_API_KEY）';

  @override
  String get akServerKeyHint => 'キーを選ばないときは、Supabase に設定したキーを使います';

  @override
  String get akInUse => '使用中';

  @override
  String get akTierFree => '無料枠';

  @override
  String get akTierPaid => '有料';

  @override
  String get akTierUnknown => '不明';

  @override
  String get akDefaultModel => 'モデル: 既定';

  @override
  String akCalls24h(int n, int failed) {
    return '24時間で $n 回（失敗 $failed）';
  }

  @override
  String get akNotUsedYet => 'まだ使われていません';

  @override
  String get akLastOk => '最後の呼び出し: 正常';

  @override
  String akLastFailed(String kind) {
    return '最後の呼び出し: $kind';
  }

  @override
  String get akSwitched => '使うキーを切り替えました。1分以内に反映されます。';

  @override
  String get akTesting => '接続を確かめています…';

  @override
  String akRetireQ(String label) {
    return '「$label」を削除しますか？';
  }

  @override
  String get akRetireBody => 'キーは保存場所から消され、元には戻せません。';

  @override
  String get akRetireActiveBody =>
      '使用中のキーです。削除するとサーバーの設定キーに戻ります。キーは保存場所から消され、元には戻せません。';

  @override
  String get akRetired => 'キーを削除しました';

  @override
  String get akAdded => 'キーを登録しました';

  @override
  String get akLabel => '名前';

  @override
  String get akLabelHint => '例: 無料キー、本番用';

  @override
  String get akKey => 'APIキー';

  @override
  String get akKeyHelp =>
      'Google AI Studio（ai.studio）の「Get API key」で作ったキーを貼り付けてください。保存後は表示されません。';

  @override
  String get akNewKey => '新しいAPIキー（変えるときだけ）';

  @override
  String akNewKeyHelp(String hint) {
    return '空欄なら今のキー（$hint）のままです';
  }

  @override
  String get akModel => 'モデル（任意）';

  @override
  String get akModelHint => '空欄ならサーバーの既定のモデル';

  @override
  String get akActivateNow => '登録したらすぐにこのキーを使う';

  @override
  String get akNeedLabelKey => '名前とAPIキーを入れてください';

  @override
  String get akFreeTierNote =>
      '無料枠のキーは1分・1日の回数に上限があり、超えると時間が経つまで使えません。送った内容は Google のサービス改善に使われることがあります。前払いのクレジットを使い切った有料キーは、補充するまで使えません。';

  @override
  String get featMasterStockImport => 'ファイルから商品・在庫登録';

  @override
  String get featMasterStockImportDesc =>
      '1つのファイルで①商品マスタ ②商品ライブラリーの在庫まで登録。問題があれば止めて、手動またはExcelで確認';

  @override
  String get pmMasterStock => 'ファイルから商品と在庫を登録（2段階）';

  @override
  String get pmMasterStockDesc =>
      '①商品マスタ（仕入先の商品名・英語名など）→ ②在庫数。問題があれば止めて別の方法を案内します';

  @override
  String get miTitle => 'ファイルから商品と在庫を登録';

  @override
  String get miIntro =>
      '倉庫に入れる商品と数量の一覧（Excel・CSV・PDF・写真）を選ぶと、①商品マスタに仕入先の商品名・英語の商品名などを登録し、②商品ライブラリーの在庫にJANコードで数量を足します。読み取りに問題があるときは、何も登録せずに止めて、ほかの方法を案内します。';

  @override
  String get miStepFile => 'ファイル';

  @override
  String get miStepMaster => '①商品マスタ';

  @override
  String get miStepStock => '②在庫';

  @override
  String get miPick => 'ファイルを選んで登録';

  @override
  String get miReading => '読み取っています…';

  @override
  String get miRegistering => '商品マスタに登録しています…';

  @override
  String get miApplying => '在庫に反映しています…';

  @override
  String get miStoppedTitle => '問題があったため、登録を止めました';

  @override
  String get miStoppedBody => '商品マスタにも在庫にも、まだ何も登録していません。次のどちらかの方法で続けられます。';

  @override
  String miProblemsCount(int n) {
    return '止めた理由: $n件';
  }

  @override
  String miLine(int n) {
    return '$n行目';
  }

  @override
  String get miFile => 'ファイル全体';

  @override
  String get miPbJanMissing => 'JANコードがありません';

  @override
  String miPbJanInvalid(String value) {
    return 'JANコードが正しくありません（$value）';
  }

  @override
  String miPbJanDuplicate(String value) {
    return '同じJANコードが2回あります（$value）';
  }

  @override
  String get miPbNameMissing => '商品名がありません';

  @override
  String miPbQtyInvalid(String value) {
    return '数量が数字ではありません（$value）';
  }

  @override
  String get miPbQtyMissing => '数量がありません（在庫には0を足します）';

  @override
  String get miPbAiDisagree => 'AIの2回の読み取りが一致しません';

  @override
  String get miPbTotals => '書類の合計と明細の合計が合いません';

  @override
  String get miPbUnverified => 'AIの2回の読み取りが一致しない行があります';

  @override
  String get miPbNoLines => '商品の行が見つかりません';

  @override
  String get miPbNameEnMissing => '英語の商品名がありません';

  @override
  String miPbReadFailed(String message) {
    return 'ファイルを読み取れませんでした：$message';
  }

  @override
  String get miWayManual => '手動で見分けて直す';

  @override
  String get miWayManualDesc => '読み取った内容を1行ずつ画面で確認・修正します。行の追加・削除もできます。';

  @override
  String get miWayExcel => 'AIでExcelに変換して確認する';

  @override
  String get miWayExcelDesc =>
      '読み取った内容をExcelにします。確認が必要なセルは黄色です。Excelで直して保存し、「確認したExcelを選ぶ」で選び直してください。元のファイルと変換したExcelはこの取込に保存され、あとからダウンロードできます。';

  @override
  String get miWayTemplate => '記入用のExcelをダウンロード';

  @override
  String get miWayTemplateDesc =>
      '読み取れなかったときは、空のExcelに手で記入して「確認したExcelを選ぶ」で選び直せます。';

  @override
  String get miPickCorrected => '確認したExcelを選ぶ';

  @override
  String get miRetryRead => 'もう一度読み取る';

  @override
  String get miCancel => 'この取込をやめる';

  @override
  String get miExcelSaved => 'Excelを保存しました。確認して直したら「確認したExcelを選ぶ」から選んでください。';

  @override
  String get miNotOurSheet => 'このExcelには「JANコード」の列が見つかりません';

  @override
  String get miDownloadOriginal => '元のファイル';

  @override
  String get miDownloadConverted => '変換したExcel';

  @override
  String get miDownloadCorrected => '確認したExcel';

  @override
  String get miDownloaded => 'ダウンロードしました';

  @override
  String get miUploadFailed => 'ファイルを保存できませんでした（登録は続けます）';

  @override
  String get miManualTitle => '1行ずつ確認';

  @override
  String get miManualHint => '色の付いた項目を直してください。JANコードと商品名は必須です。数量は在庫に足す数です。';

  @override
  String get miSuggestEn => '英語名をAIで提案';

  @override
  String get miAddLine => '行を追加';

  @override
  String get miDeleteLine => 'この行を削除';

  @override
  String get miRegisterChecked => 'この内容で商品マスタに登録';

  @override
  String get miBack => '戻る';

  @override
  String get miFinish => '完了';

  @override
  String get miFieldJan => 'JANコード';

  @override
  String get miFieldSupplierName => '仕入先の商品名';

  @override
  String get miFieldName => '自社の商品名（空なら仕入先の商品名）';

  @override
  String miFieldNameKnown(String name) {
    return '自社の商品名（今: $name）';
  }

  @override
  String get miFieldNameEn => '英語の商品名';

  @override
  String get miFieldMaker => 'メーカー';

  @override
  String get miFieldCode => '品番';

  @override
  String get miFieldQty => '数量';

  @override
  String get miFieldUnit => '単位';

  @override
  String miMasterDone(int created, int updated, int mapped) {
    return '商品マスタに登録しました（新規 $created・更新 $updated・仕入先の商品名 $mapped）';
  }

  @override
  String miMasterSummary(int created, int updated) {
    return '商品マスタ: 新規 $created・更新 $updated';
  }

  @override
  String get miStockTitle => '②商品ライブラリーの在庫に反映';

  @override
  String get miStockIntro =>
      'JANコードで商品を探し、今の在庫に数量を足します。今の在庫が違うときは、先に手で直してから足せます。元の数・直した数・足した数・合計は記録に残ります。';

  @override
  String get miWarehouse => '倉庫';

  @override
  String get miChooseWarehouse => '在庫を入れる倉庫を選んでください';

  @override
  String get miNeedAdjust => '在庫に反映するには「在庫調整」の権限が必要です';

  @override
  String get miOnHandNow => '今の在庫';

  @override
  String get miOnHandFix => '今の在庫を手で直す';

  @override
  String get miAddQty => '足す数';

  @override
  String get miTotal => '合計';

  @override
  String miSupplierCalls(String name) {
    return '仕入先: $name';
  }

  @override
  String miApplyStock(int n) {
    return '$n件を在庫に反映';
  }

  @override
  String get miLater => 'あとで反映する';

  @override
  String miStockDone(int lines, int added) {
    return '在庫に反映しました（$lines件・合計 $added個を追加）';
  }

  @override
  String miResultLine(String before, String added, String after) {
    return '元の在庫 $before ＋ 追加 $added ＝ $after';
  }

  @override
  String miResultLineFixed(
      String before, String set, String added, String after) {
    return '元の在庫 $before → 手で直して $set ＋ 追加 $added ＝ $after';
  }

  @override
  String get miNew => '新規';

  @override
  String get miUpdated => '既存を更新';

  @override
  String get miHistory => '取込履歴';

  @override
  String get miHistoryEmpty => 'まだ取込はありません';

  @override
  String get miStatusReading => '読み取り中';

  @override
  String get miStatusStopped => '停止（未登録）';

  @override
  String get miStatusMasterDone => '商品マスタ登録済み・在庫は未反映';

  @override
  String get miStatusStockDone => '在庫まで反映済み';

  @override
  String get miStatusCancelled => '中止';

  @override
  String get miOpenStock => '在庫に反映する';

  @override
  String get miOpenResult => '結果を見る';

  @override
  String miLinesCount(int n) {
    return '$n行';
  }

  @override
  String get miSheetName => '商品と数量';

  @override
  String get miSetOnHand => '在庫数を変更';

  @override
  String miSetOnHandTitle(String name) {
    return '「$name」の在庫数';
  }

  @override
  String get miSetOnHandHint => '今ある数を入力します。前との差は「在庫調整（手動修正）」として記録されます。';

  @override
  String miSetOnHandWas(int n) {
    return '変更前: $n';
  }

  @override
  String get miSetOnHandNote => 'メモ（任意）';

  @override
  String miSetOnHandDone(int before, int after) {
    return '在庫数を $before → $after に変更しました';
  }

  @override
  String get featOutboundProposal => '出荷の提案';

  @override
  String get featOutboundProposalDesc =>
      '在庫からパーセントまたは数量で出庫を作り、出荷先と出庫リストをExcelで送れる形にします';

  @override
  String get featShipDestinations => '出荷先カード';

  @override
  String get featShipDestinationsDesc => '輸出に必要な相手先の会社・住所・担当者・電話番号などをカードで管理';

  @override
  String get obIntro =>
      '商品ライブラリーの商品から、少ない数ずつでも出荷するものを選びます。チェックで選び（Shiftを押しながらで範囲選択）、一括設定（出せる数の％・在庫の％・一律◯個・出せる数ぜんぶ）か手入力で数量を決めて「出庫リストに追加」します。登録すると「出庫予定」になり、在庫をキープし、出庫カレンダー・梱包・総重量につながります。';

  @override
  String get obDestination => '出荷先';

  @override
  String get obChooseDestination => '保存した出荷先から選ぶ';

  @override
  String get obDestNew => '新しい出荷先';

  @override
  String get obDestEdit => '出荷先を編集';

  @override
  String get obDestName => '会社名（必須）';

  @override
  String get obDestDepartment => '部署';

  @override
  String get obDestContact => '担当者';

  @override
  String get obDestPostal => '郵便番号';

  @override
  String get obDestCountry => '国（JP・US など）';

  @override
  String get obDestAddress1 => '住所';

  @override
  String get obDestAddress2 => '建物名・部屋番号など';

  @override
  String get obDestPhone => '電話番号';

  @override
  String get obDestEmail => 'メール';

  @override
  String get obDestNote => '備考';

  @override
  String obDestAttn(String name) {
    return '$name 様';
  }

  @override
  String obDestUsed(int n) {
    return '使った回数: $n';
  }

  @override
  String get obDestEmpty => '保存した出荷先はまだありません';

  @override
  String obDestRetireQ(String name) {
    return '「$name」を出荷先から外しますか？';
  }

  @override
  String get obDestRetireBody => 'これまでの出庫に記録された宛先はそのまま残ります。';

  @override
  String get obNeedName => '会社名を入れてください';

  @override
  String get obShipDate => '出庫予定日: 未定（押して決める）';

  @override
  String obShipDateIs(String date) {
    return '出庫予定日: $date';
  }

  @override
  String get obHowMuch => '選んだ商品の数量を一括で入れる';

  @override
  String get obModePercent => 'パーセントで提案';

  @override
  String get obModeDirect => '数量を直接入力';

  @override
  String get obPercent => '割合';

  @override
  String get obBaseOnHand => '全在庫に対して';

  @override
  String get obBaseFree => '出荷可能数に対して';

  @override
  String get obRoundDown => '端数切り捨て';

  @override
  String get obRoundNearest => '四捨五入';

  @override
  String get obRoundUp => '端数切り上げ';

  @override
  String get obPropose => '提案する';

  @override
  String obProposed(int n, int units) {
    return '$n品目・合計 $units個を提案しました。数量は直せます。';
  }

  @override
  String get obPercentInvalid => '割合は0〜100で入れてください';

  @override
  String get obDirectHint => '商品ごとに出す数を入れてください。チェックを外した商品は出しません。';

  @override
  String get obCapNote =>
      '出せる数（在庫 − キープ）を超える数も登録できますが、その分は不足として表示され、そろうまで自動で出庫済みになりません。';

  @override
  String get obSearch => '商品名・JAN・メーカーで絞り込み';

  @override
  String get obNoStock => 'この倉庫に在庫がありません';

  @override
  String obStockLine(int onHand, int reserved, int inOpen, int free) {
    return '全在庫 $onHand ・引当 $reserved ・出庫予定 $inOpen ・出荷可能 $free';
  }

  @override
  String get obQty => '出す数';

  @override
  String obOverShort(int n) {
    return '最大 $n';
  }

  @override
  String obOverFree(String name, int free) {
    return '「$name」は出せる数（$free）を超えています';
  }

  @override
  String obSummary(int n, int units) {
    return '$n品目・合計 $units個';
  }

  @override
  String get obDraftExcel => 'Excelで確認（下書き）';

  @override
  String obCreate(int n) {
    return '出庫予定として登録（$n品目）';
  }

  @override
  String get obNothing => '出す商品がありません';

  @override
  String get obNeedDestination => '出荷先を選ぶか、新しく登録してください';

  @override
  String obCreated(String number, int lines, int units) {
    return '出庫 $number を作成しました（$lines品目・$units個）';
  }

  @override
  String get obSheetExcel => '出荷先と出庫リストをExcelでダウンロード';

  @override
  String get obOpenShipment => '出庫を開く（梱包・出荷へ）';

  @override
  String get obAnother => '続けて別の出庫を作る';

  @override
  String get obExcelSaved => 'Excelを保存しました。そのまま相手に送れます。';

  @override
  String get obStockExcel => '全在庫をExcelでダウンロード';

  @override
  String obStockSaved(int n) {
    return '在庫一覧（$n件）をExcelで保存しました';
  }

  @override
  String get featPurchaseRequest => '入荷希望リスト';

  @override
  String get featPurchaseRequestDesc =>
      'エンド客（下流）からの入荷の希望や今後の計画をリストにし、商品ごとのまとめで在庫・キープと比べて足りない数を見る';

  @override
  String get prIntro =>
      '直送（仕入先から相手先へ直接送る）や出荷代行など、自社の在庫を通さない出荷を記録だけ残します。出荷明細のファイルを読み込むか、「行を追加」で1行ずつ入力してください。商品ライブラリーにない商品でも記録でき、在庫は動きません。';

  @override
  String get prNew => '新しいリスト';

  @override
  String get prEmpty => '保存したリストはまだありません';

  @override
  String prRemoveQ(String number) {
    return '$number を削除しますか？';
  }

  @override
  String get prSupplier => '仕入先（任意）';

  @override
  String get prSupplierNone => '指定なし';

  @override
  String get prStockOf => '在庫の対象';

  @override
  String get prAllWarehouses => 'すべての倉庫';

  @override
  String get prTitleField => '件名';

  @override
  String get prReplyBy => '回答期限を選ぶ';

  @override
  String prReplyByIs(String date) {
    return '回答期限: $date';
  }

  @override
  String get prBulkTitle => '一括設定';

  @override
  String get prModePercent => '在庫の◯%';

  @override
  String get prModeFixed => '一律◯個';

  @override
  String get prModeMax => '最大在庫まで';

  @override
  String get prModePercentHint => '今の在庫に対する割合です（在庫0の商品は0になります）。';

  @override
  String get prModeFixedHint => '選んだ商品すべてに同じ数を入れます。';

  @override
  String get prModeMaxHint => '倉庫の最大在庫（なければ発注点）から今の在庫を引いた数です。';

  @override
  String get prBulkQty => '数量';

  @override
  String get prBulkInvalid => '一括設定の数を入れてください';

  @override
  String prBulkApplied(int n) {
    return '$n品目に数量を入れました';
  }

  @override
  String prApplySelected(int n) {
    return '選択した$n件に適用';
  }

  @override
  String prApplyVisible(int n) {
    return '表示中の$n件に適用';
  }

  @override
  String get prOnlyInList => 'リストに入っている商品だけ';

  @override
  String get prOnlySupplier => 'この仕入先の商品だけ';

  @override
  String get prRangeMode => '範囲選択';

  @override
  String get prRangeHint => '範囲選択: 最初の商品と最後の商品をタップすると、その間をすべて選択します。';

  @override
  String get prShiftHint => 'Shiftキーを押しながら選ぶと、前に選んだ商品との間をまとめて選択できます。';

  @override
  String get prSelectVisible => '表示中をすべて選択';

  @override
  String prSelectedCount(int n) {
    return '$n件選択中';
  }

  @override
  String get prInclude => 'リストに追加';

  @override
  String get prExclude => 'リストから除外';

  @override
  String get prClearSelection => '選択を解除';

  @override
  String get prAddManual => '手入力で商品を追加';

  @override
  String get prAddManualOk => '追加';

  @override
  String get prManualName => '手入力';

  @override
  String get prManualNeed => '商品名と1以上の数量を入れてください';

  @override
  String get prManualTag => '手入力';

  @override
  String get prNoRows => '表示する商品がありません';

  @override
  String prOnHand(int n) {
    return '在庫 $n';
  }

  @override
  String prReorder(int n) {
    return '発注点 $n';
  }

  @override
  String prMax(int n) {
    return '最大 $n';
  }

  @override
  String prTheirs(String text) {
    return '仕入先: $text';
  }

  @override
  String get prQty => '希望数';

  @override
  String get prWithStock => 'Excelに当社在庫を載せる';

  @override
  String get prExcel => 'Excelでダウンロード';

  @override
  String get prSave => '保存';

  @override
  String prSaved(String number, int lines, int units) {
    return '$number を保存しました（$lines品目・$units個）';
  }

  @override
  String get prNothing => 'リストに商品がありません';

  @override
  String get akReadingTitle => '読み取り用（ファイルの読み取り・商品名など）';

  @override
  String get akSpecTitle => 'サイズ・重量の調べもの用';

  @override
  String get akSpecIntro =>
      '商品マスタの「AIでサイズ・重量を調べる」で使うキーです。Google検索を使うため、読み取りとは別のキーにすると回数や費用を分けられます。';

  @override
  String get akSpecSameAsReading => '読み取り用と同じキーを使う';

  @override
  String get akSpecSameAsReadingHint => '調べもの用のキーを選ばないときは、上で使用中のキーで調べます';

  @override
  String akLookups24h(int n) {
    return '24時間の調べもの $n 回';
  }

  @override
  String get akForLookup => '調べもの用';

  @override
  String get akPurpose => '主な用途';

  @override
  String get akPurposeReading => '読み取り用';

  @override
  String get akPurposeLookup => 'サイズ・重量の調べもの用';

  @override
  String get akActivateNowLookup => '登録したらすぐ調べもの用に使う';

  @override
  String get slButton => 'AIでサイズ・重量を調べる';

  @override
  String get slTitle => 'AIでサイズ・重量を調べる';

  @override
  String get slSearching => 'Webで調べています…（数十秒かかることがあります）';

  @override
  String get slRetry => 'もう一度調べる';

  @override
  String get slNothingFound => '確かな値は見つかりませんでした。手入力してください。';

  @override
  String slWeight(String value) {
    return '重量 $value';
  }

  @override
  String get slWeightNone => '重量は見つかりませんでした';

  @override
  String slSize(String w, String d, String h) {
    return 'サイズ 幅$w×奥行$d×高さ$h mm';
  }

  @override
  String get slSizeNone => 'サイズは見つかりませんでした';

  @override
  String get slBasisProduct => '商品本体の値';

  @override
  String get slBasisPackage => 'パッケージ込みの値';

  @override
  String get slBasisUnknown => '本体かパッケージ込みか不明';

  @override
  String slConfidence(int n) {
    return '確からしさ $n%';
  }

  @override
  String get slCheckPlease => '根拠のページを確認してから反映してください';

  @override
  String get slSources => '根拠のページ';

  @override
  String get slNoSources => '根拠のページは返ってきませんでした';

  @override
  String slKey(String label) {
    return '使ったキー: $label';
  }

  @override
  String slKeyFallback(String label) {
    return '調べもの用のキーが無いため、読み取り用のキー（$label）で調べました';
  }

  @override
  String get slSave => 'チェックした値を反映';

  @override
  String get slSaved => 'サイズ・重量を反映しました（出どころ: Web）';

  @override
  String get slSavedNote => 'AIで調べた値（要確認）';

  @override
  String get obPriceTitle => '価格（伝票に載せる値段）';

  @override
  String get obPriceBase => '基準にする列';

  @override
  String get obPriceRate => '掛け率';

  @override
  String get obPricePercent => '％';

  @override
  String get obPriceFormula => '式';

  @override
  String get obPriceValueInvalid => '掛け率・％を数字で入れてください';

  @override
  String obFormulaError(String err) {
    return '式が読めません: $err';
  }

  @override
  String obPriceApplied(int n) {
    return '$n 件の出荷単価を設定しました';
  }

  @override
  String obPriceAppliedSkipped(int set, int skipped) {
    return '$set 件を設定、$skipped 件は基準の値が無いため変えていません';
  }

  @override
  String get obStepCent => '0.01単位';

  @override
  String obStep(int n) {
    return '$n円単位';
  }

  @override
  String obPriceApplyShipping(int n) {
    return '出荷する $n 件に一括設定';
  }

  @override
  String obPriceApplyShown(int n) {
    return '表示中の $n 件すべてに一括設定';
  }

  @override
  String get obPriceRateHint =>
      '基準 × 掛け率。例: 原価を基準に 1.3 → 原価の1.3倍、定価を基準に 0.7 → 7掛け';

  @override
  String get obPricePercentHint => '基準 ± ％。例: +20 → 20%上乗せ、-10 → 10%引き';

  @override
  String get obPriceFormulaHint =>
      '使える名前: 原価・定価・販売価格・出荷単価・基準（選んだ列）。関数: ROUND / ROUNDUP / ROUNDDOWN(値, 桁)、CEILING / FLOOR(値, 単位)、MIN / MAX / ABS。例: ROUNDUP(原価*1.3, -1)、MAX(原価*1.2, 定価*0.6)、基準*(1+15%)';

  @override
  String get obSheetColumns => '伝票に載せる値段:';

  @override
  String get obColCost => '原価';

  @override
  String get obColList => '定価';

  @override
  String get obColSell => '販売価格';

  @override
  String get obColShip => '出荷単価';

  @override
  String get obBaseShip => '今の出荷単価（掛け率後）';

  @override
  String get obBelowCost => '原価割れです';

  @override
  String obAmountTotal(String amount) {
    return '出荷金額の合計 ¥$amount';
  }

  @override
  String obPricesLine(String cost, String list, String sell) {
    return '原価 $cost · 定価 $list · 販売価格 $sell';
  }

  @override
  String get plAllWarehouses => '全倉庫';

  @override
  String plShowingWarehouse(String name) {
    return '表示中の倉庫: $name';
  }

  @override
  String plStockSummary(int items, int units, String unit) {
    return '在庫あり $items品目・合計 $units$unit';
  }

  @override
  String get plWarehouseInactive => '停止中';

  @override
  String get plSplitOn => '倉庫を2画面で並べる';

  @override
  String get plSplitOff => '1画面に戻す';

  @override
  String get plStockAll => '全商品';

  @override
  String get plStockIn => '在庫あり';

  @override
  String get plStockOut => '在庫なし';

  @override
  String plStockLine(int onHand, int reserved, int available) {
    return '在庫 $onHand · 引当 $reserved · 出荷可能 $available';
  }

  @override
  String plStockShort(int onHand, int available) {
    return '在庫 $onHand（出荷可能 $available）';
  }

  @override
  String get plNoStock => '在庫なし';

  @override
  String get plNoStockHere => 'この倉庫に在庫なし';

  @override
  String get plNoneInStock => 'この倉庫に在庫のある商品はありません';

  @override
  String get plNoneOutOfStock => 'この倉庫で在庫切れの商品はありません';

  @override
  String get copyAction => 'コピー';

  @override
  String copiedValue(String value) {
    return '「$value」をコピーしました';
  }

  @override
  String get whFieldCodeOptional => '倉庫コード（空欄で自動）';

  @override
  String whCodeAuto(String code) {
    return '空欄なら「$code」で登録します。変えたいときだけ入力してください';
  }

  @override
  String get supViewSuppliers => '仕入先ごと';

  @override
  String get supViewNames => '商品名の一覧';

  @override
  String get supSearchHint => '仕入先名・コード・よく仕入れる商品で探す';

  @override
  String get supEmpty => '仕入先がありません';

  @override
  String supCardStats(int products, int purchases, int units) {
    return '取扱 $products品目 · 仕入 $purchases回 · 合計 $units個';
  }

  @override
  String supLastAt(String date) {
    return '最終仕入 $date';
  }

  @override
  String get supNoPurchases => 'まだ仕入れの記録はありません';

  @override
  String supTop(String names) {
    return 'よく仕入れる: $names';
  }

  @override
  String supTabProducts(int n) {
    return 'よく仕入れる商品（$n）';
  }

  @override
  String supTabHistory(int n) {
    return '仕入れの履歴（$n）';
  }

  @override
  String supTotals(int purchases, String units) {
    return '仕入 $purchases回 · 合計 $units個';
  }

  @override
  String get supNoProducts => 'この仕入先の商品はまだありません';

  @override
  String get supNoProductsBody => '仕入先を付けて請求書・納品書を取り込むか、発注すると、ここに並びます。';

  @override
  String get supNextOrderHint =>
      '前回仕入れた商品はチェック済みで、数量は前回と同じです。確認して「入荷希望リストを作る」を押すと、この仕入先あての入荷希望リストになります（Excelで送れます）。';

  @override
  String get supQtyLast => '数量: 前回と同じ';

  @override
  String get supQtyAverage => '数量: 平均';

  @override
  String get supQtyNone => '数量: 空欄';

  @override
  String get supSelectAll => 'すべて選ぶ';

  @override
  String get supSelectDue => '次回目安を過ぎたものだけ';

  @override
  String get supClear => '選択解除';

  @override
  String supStockIn(String warehouse) {
    return '在庫: $warehouse';
  }

  @override
  String get supNeverBought => 'まだ仕入れていません（商品名の対応のみ）';

  @override
  String supBought(int times, String total) {
    return '仕入 $times回 · 合計 $total個';
  }

  @override
  String supLast(String qty, String date) {
    return '前回 $qty個（$date）';
  }

  @override
  String supAverage(String qty) {
    return '平均 $qty個';
  }

  @override
  String supEvery(int days, String date) {
    return '約$days日ごと · 次回目安 $date';
  }

  @override
  String get supDue => '目安を過ぎています';

  @override
  String supOnHand(String n) {
    return '在庫 $n';
  }

  @override
  String get supQty => '数量';

  @override
  String supChosen(int count, int units) {
    return '$count品目 · 合計 $units個';
  }

  @override
  String get supMakeRequest => '入荷希望リストを作る';

  @override
  String get supNothingChosen => '数量の入った商品を選んでください';

  @override
  String supRequestTitle(String supplier, String date) {
    return '$supplier 次回注文（$date）';
  }

  @override
  String supRequestMade(String number, int lines, int units) {
    return '入荷希望リスト $number を作りました（$lines品目・$units個）';
  }

  @override
  String get supSourcePo => '発注';

  @override
  String get supSourceDelivery => '納品・請求';

  @override
  String get supSourceImport => 'ファイル取込';

  @override
  String supEventLines(int lines, String units) {
    return '$lines品目 · $units個';
  }

  @override
  String get miPbAiQuota =>
      'AIの利用残高（クレジット）が足りないため、AIで項目を読み取れませんでした。下の商品名などの不足はそのためです。管理 → AI設定で別のキーに切り替えるか、Google AI Studio で残高を追加してから、もう一度選んでください。';

  @override
  String get miPbAiAuth => 'AIのキーが受け付けられませんでした（無効・権限なし）。管理 → AI設定でキーを確かめてください。';

  @override
  String get miPbAiNoKey => '使えるAIのキーがありません。管理 → AI設定でキーを登録して「使用中」にしてください。';

  @override
  String get miPbAiDown => 'AIにつながりませんでした。少し待ってから、もう一度選んでください。';

  @override
  String get xlExport => 'Excelに出力';

  @override
  String xlExportShown(int n) {
    return '表示中の$n件';
  }

  @override
  String get xlExportShownHint => '検索・絞り込みの結果だけ';

  @override
  String get xlExportAll => '全件';

  @override
  String get xlExportAllHint => '検索・絞り込みに関係なくすべて';

  @override
  String xlSaved(int n) {
    return '$n件をExcelで保存しました';
  }

  @override
  String get featStockFileImport => '発注';

  @override
  String get featStockFileImportDesc =>
      '仕入先の請求書・納品書を取り込んで在庫と商品を登録し、検品・支払い・送金の記録まで注文ごとに確認';

  @override
  String get sfIntro =>
      'JANコードと数量の表から在庫を登録します。Excel・CSVは1行目の「JANコード」「数量」の見出しで読み、PDF（文字のPDF・スキャンした画像のPDF）や写真はAIが読み取ります。AIで読んだ内容は反映前に確かめて直せます。商品そのものの登録は、価格台帳でファイルを読み込んで「商品ライブラリーに登録」してください。';

  @override
  String get sfWarehouse => '倉庫';

  @override
  String get sfModeAdd => '今の在庫に足す';

  @override
  String get sfModeSet => '在庫をこの数にする';

  @override
  String get sfModeAddHint => '入荷した分などを、今ある数に足します。';

  @override
  String get sfModeSetHint => '棚卸の結果などで、在庫をファイルの数に合わせます。差は修正として記録されます。';

  @override
  String get sfPick => 'ファイルを選ぶ（Excel・CSV・PDF・画像）';

  @override
  String get sfTemplate => '記入用のExcel';

  @override
  String sfRead(String name, int n, int units) {
    return '$name: $n商品・合計$units個';
  }

  @override
  String get sfNoHeader =>
      '「JANコード」と「数量」の列が見つかりません。上の行にこの見出しを入れてください（記入用のExcelを使うと確実です）。';

  @override
  String sfProblems(int n) {
    return '読めなかった行 $n件（在庫には入れません）';
  }

  @override
  String sfPbNoJan(int row, String value) {
    return '$row行目: JANコードが読めません（$value）';
  }

  @override
  String sfPbBadQty(int row, String value) {
    return '$row行目: 数量が読めません（$value）';
  }

  @override
  String sfUnknown(int n) {
    return '商品ライブラリーにないJAN $n件 — 在庫には入れません。先に価格台帳から登録してください';
  }

  @override
  String get sfOpenPriceBook => '価格台帳でファイルを読み込む';

  @override
  String sfMerged(int n) {
    return '同じJANの$n行を合計';
  }

  @override
  String sfApply(int n) {
    return '在庫に反映（$n商品）';
  }

  @override
  String get sfApplyShort => '反映する';

  @override
  String sfConfirmQ(String warehouse) {
    return '$warehouseの在庫に反映しますか？';
  }

  @override
  String sfConfirmAdd(int n, int units) {
    return '$n商品・合計$units個を今の在庫に足します。';
  }

  @override
  String sfConfirmSet(int n) {
    return '$n商品の在庫を、ファイルの数にします。差は修正として記録されます。';
  }

  @override
  String sfDone(int id, int n, int change) {
    return '取込 #$id: $n商品を反映しました（増減 $change個）';
  }

  @override
  String sfSkipped(int n) {
    return '商品ライブラリーにないJAN $n件は入れていません';
  }

  @override
  String get sfHistory => '取込履歴';

  @override
  String get sfBadFile => 'このファイルは読めません。Excel（.xlsx）かCSVを選んでください。';

  @override
  String get sfNoPermission => '在庫を反映するには「在庫調整」の権限が必要です。';

  @override
  String get miHistoryTitle => '取込履歴（商品・在庫）';

  @override
  String miStockFileSummary(int n, int change) {
    return '在庫ファイル: $n商品・増減 $change個';
  }

  @override
  String get shFileStock => 'ファイルから在庫登録';

  @override
  String get shFileMaster => 'ファイルから商品・在庫登録';

  @override
  String get shReceipt => '入荷・検品';

  @override
  String get shAdjust => '手動修正・棚卸';

  @override
  String get shShip => '出荷';

  @override
  String get shTransfer => '倉庫間移動';

  @override
  String get shOther => 'その他';

  @override
  String get sgFile => 'ファイル取込';

  @override
  String get sgReceipt => '入荷・検品';

  @override
  String get sgAdjust => '手動修正・棚卸';

  @override
  String get sgOther => 'その他（移動など）';

  @override
  String shDays(int n) {
    return '$n日';
  }

  @override
  String get shProductTitle => '在庫の推移';

  @override
  String get shStock => '在庫数';

  @override
  String get shFromFile => 'ファイルから追加';

  @override
  String shNoChanges(int n) {
    return 'この期間に在庫の動きはありません（今の在庫 $n）';
  }

  @override
  String shSummary(int start, int now) {
    return '期間のはじめ $start → 今 $now';
  }

  @override
  String shAfter(int n) {
    return '→ $n';
  }

  @override
  String get shAllWarehouses => '全倉庫';

  @override
  String shUnits(String n) {
    return '$n個';
  }

  @override
  String get shLibraryChartTitle => '追加された数の累計（方法別）';

  @override
  String get shLibraryEmpty => 'この期間に追加された在庫はありません';

  @override
  String shFilesTitle(int n) {
    return '在庫を変えたファイル（$n件）';
  }

  @override
  String get shNoFiles => 'この期間にファイルからの在庫登録はありません';

  @override
  String shFileLine(int products, String units) {
    return '$products商品・$units個';
  }

  @override
  String get plTabStock => '在庫の推移';

  @override
  String sfLineAdd(int before, int qty, int after) {
    return '現在庫 $before ＋ $qty ＝ $after';
  }

  @override
  String sfLineSet(int before, int qty, String diff) {
    return '現在庫 $before → $qty（$diff）';
  }

  @override
  String sfFileName(String name) {
    return 'ファイルでの表記: $name';
  }

  @override
  String get sfSetWarning =>
      'この方法では今の在庫は消え、ファイルの数に置き換わります。入荷した分を足すときは「今の在庫に足す」を選んでください。';

  @override
  String sfConfirmTotals(int before, int after) {
    return '在庫の合計: $before → $after';
  }

  @override
  String sfInPriceBook(int n) {
    return '価格台帳にあるJAN $n件 — 台帳の商品名で商品ライブラリーに登録すれば、在庫に足せます';
  }

  @override
  String sfRegisterFromBook(int n) {
    return '台帳の名前で登録（$n件）';
  }

  @override
  String sfRegistered(int n) {
    return '$n件を商品ライブラリーに登録しました';
  }

  @override
  String get sfNeedManage => '登録には「商品管理」の権限が必要です';

  @override
  String get sfAiReading => 'AIでファイルを読み取っています（PDFは2分以上かかることがあります）…';

  @override
  String sfAiRead(int n) {
    return 'AIで読み取りました。JANコードと数量を確かめてください（行をタップすると数量を直す・外すことができます）。要確認 $n行';
  }

  @override
  String get sfAiNothing =>
      'AIでもJANコードと数量を読み取れませんでした。記入用のExcelに書き写してから選んでください。';

  @override
  String get sfDoubtful => 'AIの読み取りに迷いがあった行です（2回の読み取りが違った、JANの検査数字が合わないなど）';

  @override
  String get sfQty => '数量';

  @override
  String get sfRemoveLine => 'この行を外す';

  @override
  String get ivOpen => '読み取り結果を見る';

  @override
  String get ivWindow => '別ウィンドウで開く';

  @override
  String ivTitle(int id) {
    return '取込 #$id';
  }

  @override
  String get ivOriginal => '元のファイル';

  @override
  String get ivRead => '読み取った内容と結果';

  @override
  String get ivNoOriginal => 'この取込には元のファイルが残っていません';

  @override
  String get ivSave => '元のファイルを保存';

  @override
  String get ivCannotShow => 'この形式はここでは表示できません。「元のファイルを保存」で開いてください。';

  @override
  String ivFateIn(String name, String before, String after, String change) {
    return '→ $name: 在庫 $before → $after（$change）';
  }

  @override
  String get ivFateMerged => '→ 同じJANの上の行と合計して反映';

  @override
  String get ivFateNoJan => '→ 入れていません: JANコードが読めません';

  @override
  String get ivFateBadQty => '→ 入れていません: 数量が読めません';

  @override
  String get ivFateNotInLibrary => '→ 入れていません: 商品ライブラリーにない商品';

  @override
  String get ivFateRemoved => '→ 入れていません: 反映前に外しました';

  @override
  String get ivByAi => 'AIで読み取り';

  @override
  String get ivBySheet => '表（Excel・CSV）から読み取り';

  @override
  String get ivByOld => '読み取った内容は保存されていない取込です（反映した行だけ表示）';

  @override
  String ivRows(int n) {
    return '$n行';
  }

  @override
  String ivIn(int n) {
    return '反映 $n';
  }

  @override
  String ivOut(int n) {
    return '入れていない $n';
  }

  @override
  String ivDoubts(int n) {
    return '要確認 $n';
  }

  @override
  String ivAsRead(String jan, String name, String qty) {
    return 'ファイル: JAN $jan ・「$name」・ 数量 $qty';
  }

  @override
  String ivEdited(String file, String applied) {
    return '数量はファイルの $file から $applied に直して反映';
  }

  @override
  String sfNotInLibrary(int n) {
    return '商品ライブラリーにない商品 $n件';
  }

  @override
  String sfRegisterNew(int n) {
    return 'これらも商品ライブラリーに登録して在庫に入れる（$n件）';
  }

  @override
  String get sfRegisterNewHint =>
      '価格台帳にあるJANは台帳の商品名で、ないものはファイルの商品名で、価格台帳と商品ライブラリーに登録します';

  @override
  String sfCannotRegister(int n) {
    return '商品名がないため登録できない行 $n件（在庫には入れません）';
  }

  @override
  String sfConfirmRegister(int n) {
    return 'うち$n件は、新しく商品ライブラリーに登録してから在庫に入れます。';
  }

  @override
  String get sfTooLong =>
      'AIの読み取りが時間内に終わりませんでした（ページや商品が多いPDF）。PDFをページごとに分けて選ぶか、記入用のExcelに書き写して選んでください。';

  @override
  String get sfReviewXlsx => '確認用Excelをダウンロード';

  @override
  String get sfReviewHint => '全行を確かめ、直したらそのファイルをもう一度「ファイルを選ぶ」で選べます';

  @override
  String get sfReviewSaved => '確認用Excelを保存しました';

  @override
  String sfCorrectedRows(int n) {
    return '確認用Excelで直した行: $n（読み取りと並べて取込履歴に残ります）';
  }

  @override
  String sfGoingIn(int n) {
    return '在庫に入れる行（$n商品）';
  }

  @override
  String get sfNewProduct => '新しく登録';

  @override
  String get sfImplausible => '数量が大きすぎます（JANや金額を読んだかもしれません）';

  @override
  String sfLeftOut(int n) {
    return '入れない行（$n）';
  }

  @override
  String get sfNoNameToRegister => '商品名がないため登録できません';

  @override
  String get sfNotRegistering => '商品ライブラリーにないため入れません';

  @override
  String sfNotItems(int n) {
    return '商品ではない行 $n（支店名・住所・空行など。無視します）';
  }

  @override
  String get sfCheckedTitle => '読み取った内容を確認しました';

  @override
  String get sfCheckedHint =>
      '上の一覧（または確認用Excel）で、JANコードと数量に間違いがないことを確かめてから反映してください';

  @override
  String get sfDuplicateQ => '同じ内容がすでに反映されています';

  @override
  String get sfDuplicateAdd =>
      'もう一度足すと、在庫が二重になります。直したファイルを入れ直したいときは、先に前の取込を取込履歴から取り消してください。';

  @override
  String get sfDuplicateSet => '同じ数に合わせ直すことになります。間違いでなければそのまま進めてください。';

  @override
  String sfDuplicateLine(int id, String at, String file, String why) {
    return '取込 #$id（$at・$file）: $why';
  }

  @override
  String get sfSameFile => '同じファイル';

  @override
  String get sfSameLines => '同じJANと数量';

  @override
  String get sfDuplicateGo => 'それでも反映する';

  @override
  String get ivUndo => 'この取込を取り消す';

  @override
  String ivUndoQ(int id) {
    return '取込 #$id を取り消しますか？';
  }

  @override
  String get ivUndoBody =>
      'この取込で増減した数を、それぞれ元に戻します（修正として記録されます）。その後に出荷などで在庫が減っていて0未満になる商品があるときは、取り消せません。';

  @override
  String get ivUndone => '取り消し済み';

  @override
  String ivUndoDone(int id) {
    return '取込 #$id を取り消しました';
  }

  @override
  String ivCorrected(String aiJan, String jan, String aiQty, String qty) {
    return '確認用Excelで直した: JAN $aiJan → $jan ・ 数量 $aiQty → $qty';
  }

  @override
  String get miStatusAwaiting => '検品待ち';

  @override
  String miFiledOn(String date) {
    return '書類の日付 $date';
  }

  @override
  String get sfConfirmStage => '検品待ちとして登録します。検品画面で数を確かめて「検品完了」にした分だけ、在庫に入ります。';

  @override
  String sfStaged(int id, int lines, int qty) {
    return '取込 #$id: $lines商品を検品待ちにしました（合計 $qty個）。検品が済むと在庫に入ります。';
  }

  @override
  String get sfGoInspect => '検品へ';

  @override
  String get sfAddInspection => '足す分は「検品未完了」として登録され、検品担当が「取込の検品」で確かめると在庫に入ります。';

  @override
  String get sfSetNoInspection => '「在庫をこの数にする」は数合わせなので、検品を待たずにすぐ反映します。';

  @override
  String sfApplyStage(int n) {
    return '検品待ちとして登録（$n商品）';
  }

  @override
  String sfDocDate(String date, String how) {
    return '書類の日付: $date（$how）';
  }

  @override
  String get sfDocDateChange => '日付を変える';

  @override
  String get sfDateContent => 'ファイルに書かれた日付';

  @override
  String get sfDateUploaded => 'アップロード日';

  @override
  String get sfDateManual => '手で入力';

  @override
  String get calTitle => '取込カレンダー';

  @override
  String get calToday => '今日';

  @override
  String get calPrev => '前の月';

  @override
  String get calNext => '次の月';

  @override
  String calYear(int y) {
    return '$y年';
  }

  @override
  String calMonth(int m) {
    return '$m月';
  }

  @override
  String calKept(int years) {
    return '取込は書類の日付から$years年間保存され、過ぎると自動で削除されます（在庫の増減の記録は残ります）。';
  }

  @override
  String calMonthList(int n) {
    return 'この月の取込 $n件';
  }

  @override
  String calDayList(String date, int n) {
    return '$date の取込 $n件';
  }

  @override
  String get calNone => 'この日の取込はありません';

  @override
  String calCount(int n) {
    return '$n件';
  }

  @override
  String get calSun => '日';

  @override
  String get calMon => '月';

  @override
  String get calTue => '火';

  @override
  String get calWed => '水';

  @override
  String get calThu => '木';

  @override
  String get calFri => '金';

  @override
  String get calSat => '土';

  @override
  String calIn(int lines, String change) {
    return '$lines商品・$change個';
  }

  @override
  String get calPaid => '振込済';

  @override
  String get calUnpaid => '未払い';

  @override
  String get featStockInspection => '取込の検品';

  @override
  String get featStockInspectionDesc => 'ファイルから登録した在庫を数えて確かめ、検品完了にして在庫に入れる';

  @override
  String get siEmpty => '検品待ちのファイルはありません';

  @override
  String get siIntro => 'ファイルから登録した在庫は、ここで数を確かめて「検品完了」にするまで在庫に入りません。';

  @override
  String siFile(int id, String name) {
    return '取込 #$id · $name';
  }

  @override
  String siLeft(int left, int lines, int qty) {
    return '未検品 $left/$lines行・$qty個';
  }

  @override
  String siBy(String name, String at) {
    return '$nameが$atに登録';
  }

  @override
  String siBadCount(String name) {
    return '「$name」の数えた数を入れてください';
  }

  @override
  String get siConfirmQ => '検品完了にしますか？';

  @override
  String siConfirmBody(int n, int units, String diff) {
    return '$n行・$units個を在庫に入れます。ファイルとの差は $diff個です。';
  }

  @override
  String get siConfirmGo => '検品完了';

  @override
  String siDone(int n, int left) {
    return '$n行を在庫に入れました（未検品 残り$left行）';
  }

  @override
  String siTitle(int id) {
    return '取込 #$id の検品';
  }

  @override
  String siOpenLines(int open, int total) {
    return '未検品 $open行（全$total行）';
  }

  @override
  String get siAllDone => 'すべて検品済みです';

  @override
  String get siScan => 'JANをスキャン（その行に印が付きます）';

  @override
  String siScanMiss(String jan) {
    return '$jan はこのファイルの未検品の行にありません';
  }

  @override
  String get siAll => 'すべて選ぶ';

  @override
  String siInspected(int qty, String who) {
    return '検品済み $qty個（$who）';
  }

  @override
  String siFileSaid(int qty) {
    return 'ファイル $qty個';
  }

  @override
  String get siNoPermission => '検品するには「検品の確定」か「在庫調整」の権限が要ります。';

  @override
  String siCheckIn(int n) {
    return '選んだ$n行を検品完了にする';
  }

  @override
  String siDiff(String d) {
    return '差 $d';
  }

  @override
  String get siCounted => '数えた数';

  @override
  String ivKeptUntil(String date, int years) {
    return '$dateまで保存（$years年）';
  }

  @override
  String get ivPaid => '仕入先へ振り込み済み';

  @override
  String ivPaidAt(String at) {
    return '$at に振込済みにしました';
  }

  @override
  String get ivNote => '備考（メモ）';

  @override
  String get ivNoteSave => 'メモを保存';

  @override
  String get ivSaved => '保存しました';

  @override
  String get ivAwaiting => '検品待ち: この取込の在庫は、検品が済むまで在庫に入っていません。';

  @override
  String ivAwaitingCount(int n) {
    return '検品待ち $n';
  }

  @override
  String ivFateAwaiting(String name, String qty) {
    return '→ $name: 検品待ち（ファイル $qty個）';
  }

  @override
  String get ivOpenTab => 'Excel形式で別タブに開く';

  @override
  String get ivDownloadXlsx => 'Excelでダウンロード';

  @override
  String get ivTabBlocked => '別タブを開けませんでした。代わりにExcelファイルを保存します。';

  @override
  String get ivTabHint =>
      'この表はそのまま選んでコピーできます。Excelで開くには、アプリの「Excelでダウンロード」を使ってください。';

  @override
  String get ivXlsxSaved => 'Excelファイルを保存しました';

  @override
  String plPending(int n) {
    return '未検品 +$n';
  }

  @override
  String plPendingSummary(int items, int units, int total, String unit) {
    return '未検品 $items商品・$units$unit（在庫と合わせて $total$unit）';
  }

  @override
  String get pdStock => '在庫';

  @override
  String get pdStockTotal => 'すべての倉庫';

  @override
  String pdStockUnit(String base) {
    return '数は基本単位（$base）です。未検品は検品が済むまで在庫に入りません。';
  }

  @override
  String pdUnitEquals(String unit, String base) {
    return '$unit（ファイルの表記。在庫は基本単位で数え、1$unit = 1$base）';
  }

  @override
  String get slEstimated =>
      'このキーではWeb検索が使えないため（無料プランの上限）、AIの知識による推定値です。根拠のページはありません。確かめてから、チェックして反映してください。';

  @override
  String get slQuota =>
      'AIの回数上限です。Web検索を使った調べものは、有料プラン（課金を有効にした）のキーで使えます。AI設定で「調べもの用」のキーを選べます。';

  @override
  String slUsedKey(String label) {
    return '調べもの用のキーが上限のため「$label」で調べました';
  }

  @override
  String get slSavedEstimate => 'AIの推定値（Web検索なし）を確認して入力';

  @override
  String get bwTitle => '重さをまとめて調べる';

  @override
  String get bwIntro =>
      '重さが未登録の取扱中の商品を、AIが5件ずつ調べます。反映するまで何も保存されません。Webで見つかり確度の高いものは最初からチェックが入り、推定値や確度の低いものは入りません。';

  @override
  String bwCount(int n) {
    return '重さが未登録: $n件';
  }

  @override
  String bwStart(int n) {
    return '$n件を調べる';
  }

  @override
  String get bwStop => '止める';

  @override
  String bwProgress(int done, int total) {
    return '$done/$total件 調べました';
  }

  @override
  String get bwEstimates =>
      'Web検索が使えないキーのため（無料プランの上限）、見つからなかった分はAIの知識による推定値です。「推定」と付いた値は、確かめてからチェックしてください。';

  @override
  String get bwEstimate => '推定';

  @override
  String get bwWaiting => 'まだ調べていません';

  @override
  String bwSave(int n) {
    return 'チェックした$n件を反映';
  }

  @override
  String bwSaved(int n) {
    return '$n件の重さを反映しました';
  }

  @override
  String get uomHon => '本';

  @override
  String qcFileWaiting(int n) {
    return 'ファイル取込の検品待ち $n件';
  }

  @override
  String get qcFileWaitingHint => 'ファイルから登録した在庫です。検品が済むまで在庫に入りません。';

  @override
  String qcFileWaitingAll(int n) {
    return 'すべて見る（$n件）';
  }

  @override
  String get qcFileBadge => 'ファイル取込';

  @override
  String get lgOrderDate => '発注日';

  @override
  String get lgDeliveryDate => '入荷日';

  @override
  String get lgSerial => '番号';

  @override
  String get lgSupplier => '仕入先';

  @override
  String get lgUnit => '単位';

  @override
  String get lgListPrice => '定価（税抜）';

  @override
  String get lgUnitPrice => '単価（税抜）';

  @override
  String get lgUnitPriceTax => '単価（税込）';

  @override
  String get lgAmount => '金額';

  @override
  String get lgOrderNumber => '注番';

  @override
  String get ntFieldSerial => '番号（行の番号）';

  @override
  String get ntFieldSupplier => '仕入先（行ごと）';

  @override
  String get ntFieldUnitPriceTax => '単価（税込）';

  @override
  String get ntFieldDeliveryDate => '入荷日・納品日';

  @override
  String get ntFieldOrderNumber => '注番・注文番号';

  @override
  String get plStockHistoryAction => '在庫の推移を見る';

  @override
  String get plStockHistoryPick => '商品を選んで在庫の推移を見る（商品名・JAN・品番）';

  @override
  String plStockHistoryOf(String name) {
    return '「$name」の在庫の推移';
  }

  @override
  String get plStockHistoryAll => '全体に戻る';

  @override
  String plStockHistoryPending(int n) {
    return 'このほかに未検品が $n個あります。検品が済むと在庫に入り、この推移に表れます。';
  }

  @override
  String get rcTitle => '読み取り結果の確認';

  @override
  String get rcIntro =>
      '元のファイルと見比べて、違うところを直してください。黄色はAIが迷った欄、または「数量×単価」が金額と合わない行です。行を外す・行を足すこともできます。すべて正しければ「内容は正しい・次へ」を押してください。';

  @override
  String get rcOriginal => '元のファイル';

  @override
  String get rcRead => '読み取り結果';

  @override
  String get rcRow => '行';

  @override
  String get rcRemove => 'チェックを外すと、この行は取り込みません';

  @override
  String get rcRestore => 'チェックを入れると、この行を取り込みます';

  @override
  String get rcAdd => '行を追加';

  @override
  String get rcAllColumns => 'すべての列を表示';

  @override
  String rcTotals(int rows, String qty, String amount) {
    return '$rows行・数量合計 $qty・金額合計 $amount';
  }

  @override
  String rcMismatch(int n) {
    return '数量×単価が金額と合わない行 $n';
  }

  @override
  String get rcOk => '内容は正しい・次へ';

  @override
  String get rcNoFile => '元のファイルは表示できません';

  @override
  String get rcCheckedMark => '元のファイルと照合済み';

  @override
  String get sfTableNeeded =>
      'AIの読み取り結果を、元のファイルと表で見比べて確かめてください。確かめるまで在庫の計算には進みません。';

  @override
  String get sfOpenTable => '表で確かめる・直す';

  @override
  String sfTableChecked(int n, int removed) {
    return '元のファイルと照合済み（直した行 $n・外した行 $removed）';
  }

  @override
  String get sfViewOriginal => '元のファイルを見る';

  @override
  String get rcKeyDoubt => '黄色：AIが迷った欄・数量×単価が金額と合わない';

  @override
  String get rcKeyChanged => '青：直した欄';

  @override
  String get miPbAiLimit => '今日のAIの利用上限に達しました。「AI設定」で上限を変えるか、明日もう一度読み取ってください。';

  @override
  String get ahKindLimit => '今日の上限';

  @override
  String get aiLimitsTitle => 'モデルと今日の利用';

  @override
  String get aiLimitsIntro =>
      'PDF・スキャン・写真は精度の高いモデルで、Excel・CSVの見出しなどは安いモデルで読みます。このシステム側に1日の上限はありません。使いすぎの防止は、Google（Gemini API）の請求・予算設定で行ってください。';

  @override
  String get aiDocumentModel => 'PDF・画像の読み取り';

  @override
  String get aiDocumentModelHint =>
      'JANが備考欄や商品名の下にある書類も読めるよう、精度の高いモデルをおすすめします（1枚 数円程度）。';

  @override
  String get aiLightModel => 'Excel・CSVの見出し、そのほか';

  @override
  String get aiLightModelHint => '見出しの意味、商品名と品番の分け方、重さ検索など。安いモデルで十分です。';

  @override
  String get aiDailyLimit => 'AIを使える回数（1日）';

  @override
  String get aiDocumentLimit => 'PDF・画像を読める数（1日）';

  @override
  String aiUsedToday(int n) {
    return '今日 $n回';
  }

  @override
  String get aiNoLimit => '空欄で上限なし';

  @override
  String get aiLimitsHint =>
      'PDF・画像1枚の読み取りは、読み取りと見直しで2回と数えます。商品名のWeb検索やカテゴリー分類も1回ずつ数えます。';

  @override
  String aiModelStrong(String m) {
    return '$m（高精度）';
  }

  @override
  String aiModelMiddle(String m) {
    return '$m（標準）';
  }

  @override
  String aiModelLight(String m) {
    return '$m（最安）';
  }

  @override
  String get rcReadOnlyTitle => '読み取り結果（表）';

  @override
  String get rcReadOnlyIntro =>
      '取り込んだときに確かめた内容です。青は人が直した欄、取り消し線は外した行です。商品名がある場合はメーカーの後ろに（）で表示します。';

  @override
  String get ivTable => '表で見る';

  @override
  String get sfColProduct => '商品名';

  @override
  String get sfColBefore => '現在庫';

  @override
  String get sfColChange => '増減';

  @override
  String get sfColAfter => '反映後';

  @override
  String get sfColNote => '備考';

  @override
  String get rcCatalog => 'カタログ照合';

  @override
  String rcCatalogPage(String page) {
    return 'p.$page';
  }

  @override
  String get rcCatalogMissing => 'カタログに無し';

  @override
  String rcCatalogMissingHint(String maker) {
    return '$makerのカタログに載っていないJANです。読み違い・桁違いの可能性があります。元のファイルと見比べてください。';
  }

  @override
  String get rcCatalogNone => 'このメーカーのカタログは未登録のため照合していません';

  @override
  String rcCatalogFoundHint(String catalog, String page, String line) {
    return '$catalog $page\n$line\nクリックでカタログのページを開きます';
  }

  @override
  String rcCatalogMissingCount(int n) {
    return 'カタログに無いJAN $n';
  }

  @override
  String get rcCatalogCopied => 'カタログのURLをコピーしました';

  @override
  String get jcTitle => 'JANカタログ';

  @override
  String get jcIntro =>
      'メーカーのWebカタログ（mediapressのiCata、神戸エコールなどのmeclibカタログライブラリ）からJAN・品番・重量を読み込み、AIの読み取り結果を確認する表でJANを照合します。商品ライブラリや仕入価格表は変わりません。毎月2日に自動で読み直します。';

  @override
  String get jcUrl => 'カタログのURL';

  @override
  String get jcUrlHint =>
      'iCataの表示URL、またはmeclibの本のURL（例：https://ecole-rg.meclib.jp/zebra2026/book/）';

  @override
  String get jcAdd => '読み込む';

  @override
  String get jcSyncing => 'カタログを読み込んでいます（1〜2分かかります）…';

  @override
  String get jcResync => '読み直す';

  @override
  String get jcDelete => '削除';

  @override
  String jcDeleteConfirm(String name) {
    return '「$name」と、読み込んだJANを削除しますか？';
  }

  @override
  String jcCount(int n, int pages) {
    return 'JAN $n件・$pagesページ';
  }

  @override
  String jcSynced(String date) {
    return '読み込み日時 $date';
  }

  @override
  String jcError(String error) {
    return '前回の読み込みに失敗しました：$error';
  }

  @override
  String get jcEmpty => 'まだカタログが登録されていません';

  @override
  String get jcBadUrl => 'mediapress（iCata）またはmeclibのカタログURLではありません';

  @override
  String get jcUnreachable => 'カタログのサイトに接続できませんでした';

  @override
  String get jcNoJan => 'このカタログにはJANが見つかりませんでした';

  @override
  String jcDone(int n) {
    return 'JAN $n件を読み込みました';
  }

  @override
  String get jcOpen => 'カタログを開く';

  @override
  String get jcPdfTitle => 'PDFのカタログ';

  @override
  String get jcPdfIntro =>
      'メーカーのサイトや卸のカタログライブラリからダウンロードしたPDFを読み込み、JAN・品番・重量を取り出します。文字が画像になっているPDF（スキャン）は読めません。';

  @override
  String get jcPdfName => 'カタログ名（空欄ならファイル名）';

  @override
  String get jcPdfMaker => 'メーカー（任意）';

  @override
  String get jcPdfUrl => 'PDFのURL（任意・ページを開くリンクに使います）';

  @override
  String get jcPdfPick => 'PDFを選んで読み込む';

  @override
  String jcPdfProgress(int page, int pages, int entries, int weights) {
    return '$page/$pagesページ・JAN $entries件・重量 $weights件';
  }

  @override
  String get jcPdfNeedsBrowser => 'PDFカタログの読み込みは、PCのブラウザから行ってください。';

  @override
  String get jcPdfBadge => 'PDF';

  @override
  String get jcPdfUnreadable => 'このPDFを読めませんでした（壊れているか、パスワード付きの可能性があります）';

  @override
  String jcDoneWeights(int n, int w) {
    return 'JAN $n件（うち重量 $w件）を読み込みました';
  }

  @override
  String get rcWeight => '重量（1単位）';

  @override
  String get rcWeightCatalog => 'カタログ';

  @override
  String get rcWeightAi => 'AI';

  @override
  String get rcWeightProduct => '登録済み';

  @override
  String get rcWeightEstimate => '推定';

  @override
  String get rcWeightLooking => '調べています…';

  @override
  String get rcWeightNone => '見つかりませんでした';

  @override
  String rcWeightCatalogHint(String text, String basis) {
    return 'カタログの記載：$text\n$basis';
  }

  @override
  String rcWeightAiHint(String source) {
    return 'AIがWebで探した値です（カタログに重量がないため）\n$source';
  }

  @override
  String get rcWeightProductHint => '商品に登録済みの重量（人が入力・計測）';

  @override
  String get rcWeightBasisProduct => '本体';

  @override
  String get rcWeightBasisPackage => '梱包込み';

  @override
  String get rcWeightBasisPack => '1パックあたり';

  @override
  String get rcWeightAsk => 'カタログにない重量をAIで探す';

  @override
  String get rcWeightLimit => 'AIの1日の上限に達したため、重量の検索を止めました';

  @override
  String get productWeightSourceCatalog => 'カタログ';

  @override
  String get swBreakdown => '内訳（数量 × 1単位の重さ）';

  @override
  String swLineCalc(int qty, String unit, String total) {
    return '$qty × $unit = $total';
  }

  @override
  String jcSyncingPages(int page, int pages) {
    return 'カタログを読み込んでいます… $page/$pagesページ';
  }

  @override
  String get jcNoPdf => 'このカタログはページのPDFを出していないため読み込めません';

  @override
  String get jcTabCatalogs => 'カタログ';

  @override
  String get jcTabReference => '参照資料';

  @override
  String get refIntro =>
      '読み込んだカタログと、登録したサイト・PDFを、年度（4月〜3月）ごとに残します。読み込むたびに中身の写しを保存し（変わっていなければ保存しません）、あとから見返せます。表はブラウザの「印刷」→「PDFに保存」でPDFにできます。';

  @override
  String get refUrl => '参照するサイト・PDFのURL';

  @override
  String get refTitleField => '名前（空欄ならページの題名）';

  @override
  String get refNote => 'メモ（任意）';

  @override
  String get refAdd => '追加して保存';

  @override
  String get refSaved => '保存しました';

  @override
  String get refSavedAgain => '今の内容を確認しました（変わっていれば新しく保存しました）';

  @override
  String refDeleteConfirm(String name) {
    return '「$name」と、保存した写しをすべて削除しますか？';
  }

  @override
  String refYear(int year) {
    return '$year年度';
  }

  @override
  String get refEmpty => 'この年度に保存した資料はありません';

  @override
  String get refKindCatalog => 'カタログ';

  @override
  String get refKindSite => 'サイト';

  @override
  String refCounts(String n, String w) {
    return 'JAN $n件（重量 $w件）';
  }

  @override
  String get refTable => '表で見る';

  @override
  String get refExcel => 'Excel';

  @override
  String get refPdf => 'PDF';

  @override
  String get refPage => '保存したページ';

  @override
  String get refText => '本文';

  @override
  String get refFile => 'ファイル';

  @override
  String get refNoCopy => 'まだ写しがありません';

  @override
  String refChecked(String date) {
    return '最終確認 $date';
  }

  @override
  String get refOpenNow => '今のページを開く';

  @override
  String get refSaveAgain => '今の内容を保存';

  @override
  String get refOpenInBrowser => 'PCのブラウザで開いてください';

  @override
  String get refBadUrl => '保存できないURLです（http/httpsの公開されたページのみ）';

  @override
  String get refTooLarge => '大きすぎるため保存できません（25MBまで）';

  @override
  String get refUnreachable => 'そのページを開けませんでした';

  @override
  String get refUnreadable => '保存した写しを読めませんでした';

  @override
  String get refTabHint => 'この表は、ブラウザの「印刷」→「PDFに保存」でPDFにできます。';

  @override
  String get refColTitle => '名前';

  @override
  String get refColMaker => 'メーカー';

  @override
  String get refColEdition => '発行';

  @override
  String get refColUrl => 'URL';

  @override
  String get refColTaken => '保存日時';

  @override
  String get refColYear => '年度';

  @override
  String get pcJan => 'JANコード';

  @override
  String get pcCode => '品番';

  @override
  String get pcSpec => 'サイズ・重量';

  @override
  String get pcStock => '在庫';

  @override
  String get pcFacts => '単位など';

  @override
  String get pcPrice => '単価';

  @override
  String get pcReset => '列の幅を元に戻す';

  @override
  String get sfJudgingHeadings => '知らない列見出しの意味をAIで判断しています…';

  @override
  String get sfHeadingsTitle => '列見出しの判断';

  @override
  String sfHeadingMeaning(String header, String field, String source) {
    return '「$header」→ $field（$source）';
  }

  @override
  String get sfHeadingUnused => '在庫の読み込みでは使いません';

  @override
  String get sfHeadingsHint =>
      'アプリが知らない見出しは、この取引先で学習した見出しと共通の見出しで調べ、それでも分からないものはAIが見出しと値から判断しました。違っていたら「読み取り結果の確認」で直してください。';

  @override
  String get pcName => '商品名';

  @override
  String get plNameMissing => '未登録';

  @override
  String get plNameMissingHint =>
      '取り込んだファイルに商品名がなく、品番だけで登録されています。「商品名をAIで調べる」で、メーカーや通販サイトでの商品名をWebから探せます。';

  @override
  String get plNameByAi => 'AIがWebで調べた商品名';

  @override
  String get plFindNames => '商品名をAIで調べる';

  @override
  String get plFindNamesNone => '商品名が未登録の商品はありません';

  @override
  String get plFindNamesQ => '商品名をWebで調べますか？';

  @override
  String plFindNamesBody(int count) {
    return '商品名が品番だけの$count件について、JANコードと品番から、メーカーのサイト・カタログ・通販サイトでの商品名をAIが調べます。見つかった名前は商品ライブラリーと価格台帳に入ります（人が入れた名前は変えません）。';
  }

  @override
  String get plFindNamesRun => '調べる';

  @override
  String plFindNamesProgress(int done, int total) {
    return '$done / $total件を調べました';
  }

  @override
  String plFindNamesDone(int found, int total) {
    return '$total件中$found件に商品名を入れました';
  }

  @override
  String get plFindNamesStopped =>
      '途中で止まりました（AIの上限・APIキー・Web検索が使えないなど）。AI設定を確認してください。';

  @override
  String get plSelectDelete => '選択して削除';

  @override
  String get lcExcludeHint => 'チェックを外した商品は除外されます';

  @override
  String sfNamesFinding(int count) {
    return '新しく登録した$count件の商品名をWebで調べています…';
  }

  @override
  String sfNamesFound(int found, int total) {
    return '新しく登録した$total件のうち$found件に、Webで見つけた商品名を入れました';
  }

  @override
  String get sfNamesAfterCheck =>
      '読み取り結果を確かめると、商品名とカタログの掲載ページを調べます（分からない商品名は空欄のまま登録できます）';

  @override
  String sfNamesLooking(int done, int total) {
    return '商品名をカタログ・Webで調べています… $done / $total件';
  }

  @override
  String sfInCatalog(String catalog, String page) {
    return '$catalog p.$page';
  }

  @override
  String get sfOnWeb => 'Webで確認';

  @override
  String calImportedAt(String at) {
    return '取込 $at';
  }

  @override
  String calDocumentDate(String date) {
    return '書類の日付 $date';
  }

  @override
  String get rcResult => '反映';

  @override
  String get ivDetails => '取込の詳細（メモ・取り消し）';

  @override
  String get pnmIntro =>
      '商品名は、お店やメーカーのサイトで表示されている一般的な名前です。表示名は日本語の商品名から「表示名の組み立て」の様式で作られます。空欄にすると「未登録」に戻ります。';

  @override
  String get pnmSearch => 'Webで探す';

  @override
  String get pnmFound => 'Webで見つけた名前を入れました。確かめてから保存してください';

  @override
  String get pnmNotFound => 'Webでは見つかりませんでした';

  @override
  String get pdMarketName => '商品名';

  @override
  String get pdDisplayNameHint => '表示名（商品名から「表示名の組み立て」の様式で作られます）';

  @override
  String get pdPhotoFind => 'ネットから写真を探す';

  @override
  String get pdPhotoFindAnother => 'ネットで写真を追加';

  @override
  String get pdPhotoSearching => 'ネットで写真を探しています…';

  @override
  String get pdPhotoAdded => 'ネットの写真を追加しました。実物と違う場合は「写真」から差し替えてください';

  @override
  String pdPhotoNone(String reason) {
    return '写真が見つかりませんでした（$reason）。「写真」から手で追加できます';
  }

  @override
  String get pdReservedHint => '引当: 出荷の予定やピッキング中の分として取り置かれた数です。出荷可能 = 在庫 − 引当';

  @override
  String plPhotosAdded(int count) {
    return 'ネットから写真を$count件追加しました（実物と違えば各商品の「写真」で差し替えてください）';
  }

  @override
  String get pmkStar => 'お気に入りにする';

  @override
  String get pmkUnstar => 'お気に入りを外す';

  @override
  String get pmkWarn => '警告を付ける';

  @override
  String get pmkWarning => '警告';

  @override
  String get pmkNote => '警告の内容';

  @override
  String get pmkNoteHint => '例: 色違いと間違えやすい／割れやすい';

  @override
  String get pmkClearWarning => '警告を外す';

  @override
  String get pfStarred => 'お気に入り';

  @override
  String get pfWarned => '警告あり';

  @override
  String siAllShown(int count) {
    return '表示中の$count件をすべて選ぶ';
  }

  @override
  String get siColPhoto => '写真';

  @override
  String get siColAttrs => '色・サイズなど';

  @override
  String get siColMarks => 'マーク';

  @override
  String get siColFile => 'ファイル';

  @override
  String get siFilterHint => '絞り込み（商品名・JAN・品番・メーカー）';

  @override
  String get siWhichOpen => '未検品';

  @override
  String get siWhichDone => '検品済み';

  @override
  String get siWhichAll => 'すべて';

  @override
  String siShown(int shown, int total) {
    return '$shown / $total行を表示';
  }

  @override
  String get siPhotos => '写真を追加・変更';

  @override
  String get siWeightTitle => '重量（1単位）を入れる';

  @override
  String get siWeightField => '重量';

  @override
  String get siWeightHint => '量った1個・1本の重さ。空欄で消します';

  @override
  String get siWeightNote => '検品時に計量';

  @override
  String get siWeightSaved => '重量を保存しました';

  @override
  String get snTitle => '棚メモ';

  @override
  String get snIntro =>
      'どの商品をどこに置いたかなどを自由に書き残せます（箇条書きでも可）。場所・内容・商品名・品番・JAN・メーカーで探せます。';

  @override
  String get snSearch => '棚メモを探す';

  @override
  String get snAdd => '棚メモを追加';

  @override
  String get snEdit => '棚メモを編集';

  @override
  String get snRemove => '一覧から外す';

  @override
  String get snEmpty => '棚メモはまだありません';

  @override
  String get snNoneMatch => '一致する棚メモはありません';

  @override
  String get snNoneForProduct => 'この商品の棚メモはありません';

  @override
  String get snNoProduct => '商品の指定なし';

  @override
  String get snProduct => '商品（任意）';

  @override
  String get snProductHint => '商品名・品番・JANで選べます。空欄でも書けます';

  @override
  String get snLocation => '置き場所（任意）';

  @override
  String get snLocationHint => '例: A棚 上段 / 倉庫奥の青い箱';

  @override
  String get snBody => 'メモ';

  @override
  String get snBodyHint => '・特別な商品をここに置いた\n・割れ物なので下段';

  @override
  String planArrives(String date) {
    return '入荷予定 $date';
  }

  @override
  String planDocDate(String date) {
    return '書類の日付 $date';
  }

  @override
  String planEnteredBy(String at, String who) {
    return '登録 $at（$who）';
  }

  @override
  String get planEnteredUnknown => '登録者不明';

  @override
  String get featTaxFiles => '税理士用ファイル';

  @override
  String get featTaxFilesDesc => '毎月の仕入れ（税抜・消費税・税込、登録番号）をExcelに。請求書の元ファイルも一式で';

  @override
  String txIntro(int years) {
    return '「ファイルから在庫登録」で取り込んだ請求書を、書類の日付の月ごとにまとめます。開くたびに今の記録から作るので、取り込み・修正・取り消しがすぐ反映されます。税抜・消費税（10%・8%別）・税込と登録番号を載せ、輸出の消費税還付申請の確認にも使えます。保存は書類の日付から$years年です。';
  }

  @override
  String txYear(int year) {
    return '$year年';
  }

  @override
  String txMonth(int year, int month) {
    return '$year年$month月分';
  }

  @override
  String txNone(int year) {
    return '$year年の仕入れはありません';
  }

  @override
  String txTotals(int count, String net, String tax, String gross) {
    return '$count件　税抜 ¥$net　消費税 ¥$tax　税込 ¥$gross';
  }

  @override
  String txInvoiceFigures(String net, String tax, String gross) {
    return '税抜 ¥$net / 税 ¥$tax / 税込 ¥$gross';
  }

  @override
  String txUpdated(String at) {
    return '最終更新 $at';
  }

  @override
  String txKeptTill(String date) {
    return '保存期限 $date';
  }

  @override
  String txDoubtful(int count) {
    return '要確認 $count件';
  }

  @override
  String get txExcel => 'Excelをダウンロード';

  @override
  String get txZip => '証拠ファイル一式（ZIP）';

  @override
  String txZipDone(int count) {
    return 'Excelと請求書$count件をZIPにしました';
  }

  @override
  String txZipMissing(int count, int missing) {
    return 'Excelと請求書$count件をZIPにしました（$missing件は元ファイルが取れず、ZIP内の「不足.txt」に記載）';
  }

  @override
  String get txNoSupplier => '仕入先不明';

  @override
  String get txNoRegistration => '登録番号なし';

  @override
  String get txDoubtRegistration => '登録番号を確認';

  @override
  String get txDoubtTotals => '書類の合計と不一致';

  @override
  String get txDoubtAmounts => '金額が読めていない';

  @override
  String get txDoubtDate => '日付は取込日';

  @override
  String get txNoPermission => '在庫調整・レポート・ユーザー管理のいずれかの権限が必要です';

  @override
  String supLastPrice(String price) {
    return '単価 ¥$price';
  }

  @override
  String supListPrice(String price) {
    return '定価 ¥$price';
  }

  @override
  String supRate(String rate) {
    return '掛率 $rate%';
  }

  @override
  String supPriceRange(String min, String max) {
    return '単価の幅 ¥$min〜¥$max';
  }

  @override
  String supAmount(String amount) {
    return '金額 ¥$amount';
  }

  @override
  String get supUnits => '個';

  @override
  String supBuysToggle(int n) {
    return '仕入れの記録（$n回）';
  }

  @override
  String txDoubtDuplicate(int id) {
    return '取込 #$id と同じ請求書（二重取込）';
  }

  @override
  String get rdSupplier => '仕入先';

  @override
  String get rdRegistration => '登録番号';

  @override
  String get rdDocNumber => '請求書番号';

  @override
  String get groupAccounting => '会計';

  @override
  String get featPayments => '支払い';

  @override
  String get featPaymentsDesc => '請求書ごとの振込先・金額・元ファイル、支払い済と送金完了の記録';

  @override
  String get payIntro =>
      '取り込んだ注文ごとに、検品・支払いまでの進み具合です。送金したら「支払い済」にして、送金完了の画面（スクショ・PDF）を残してください。';

  @override
  String get payUnpaidAll => '未払いすべて';

  @override
  String get payByMonth => '月ごと';

  @override
  String get payNone => 'この月の支払いはありません';

  @override
  String get payNoneUnpaid => '未払いの請求書はありません';

  @override
  String paySummary(int count, int unpaid, String amount) {
    return '$count件 · 未払い $unpaid件 · 未払い合計 ¥$amount';
  }

  @override
  String payInvoiceDate(String date) {
    return '書類の日付 $date';
  }

  @override
  String payInvoiceNo(String no) {
    return '請求書番号 $no';
  }

  @override
  String get payTaxIncluded => '税込';

  @override
  String get payOpenInvoice => '請求書（元ファイル）';

  @override
  String get payOpenReading => '読み取り結果';

  @override
  String get payPaidHint => '送金したらチェック（取込の詳細の「支払い済」と同じ）';

  @override
  String get payMarkedPaid => '支払い済にしました';

  @override
  String get payMarkedUnpaid => '未払いに戻しました';

  @override
  String payProofs(int n) {
    return '送金完了の記録（$n件）';
  }

  @override
  String get payAddProof => '送金完了の画面を追加';

  @override
  String payProofAdded(String name) {
    return '$name を追加しました';
  }

  @override
  String payProofAddedPaid(String name) {
    return '$name を追加し、支払い済にしました';
  }

  @override
  String get payProofRemove => '外す';

  @override
  String get payProofRemoveTitle => '送金完了の記録を外しますか？';

  @override
  String payProofRemoveBody(String name) {
    return '$name を一覧から外します（ファイルは記録として残ります）。';
  }

  @override
  String get payDownload => 'ダウンロード';

  @override
  String get payNoPayee => '振込先が読めていません';

  @override
  String get payPayeeFromInvoice => '請求書から読み取り';

  @override
  String get payPayeeFromSupplier => '仕入先に登録した口座';

  @override
  String get payPayeeAdd => '振込先を登録';

  @override
  String get payPayeeEdit => '仕入先の振込先を直す';

  @override
  String payPayeeTitle(String supplier) {
    return '$supplier の振込先';
  }

  @override
  String get payPayeeDialogHint => '仕入先の口座として登録し、振込先が書かれていない請求書に使います。';

  @override
  String get payBank => '銀行名';

  @override
  String get payBranch => '支店名';

  @override
  String get payAccountType => '種別（普通・当座）';

  @override
  String get payAccountNumber => '口座番号';

  @override
  String get payHolder => '口座名義';

  @override
  String get ordStepUpload => 'ファイルをアップロード';

  @override
  String get ordStepCheck => '読み取り内容を人間がチェック';

  @override
  String get ordStepLibrary => '商品ライブラリーに登録';

  @override
  String get ordStepAi => 'AIで商品名・重量を書き込み';

  @override
  String get ordStepStock => '検品して在庫に反映';

  @override
  String get ordStepPayee => '振込先・振込金額';

  @override
  String get ordStepPaid => '送金（支払い済）';

  @override
  String get ordStepProof => '送金完了の記録';

  @override
  String ordRows(String n) {
    return '$n行';
  }

  @override
  String ordLines(String n) {
    return '$n品目';
  }

  @override
  String ordAiDetail(String named, String weighed) {
    return '商品名 $named · 重量 $weighed';
  }

  @override
  String ordAwaiting(String n) {
    return '検品待ち（検品済み $n）';
  }

  @override
  String ordAmount(String amount) {
    return '振込金額 ¥$amount（税込）';
  }

  @override
  String get ordAllDone => 'すべて完了';

  @override
  String ordNow(String step) {
    return '今: $step';
  }

  @override
  String get ordTabProgress => '注文の進み具合・支払い';

  @override
  String get ordTabPurchaseOrders => '発注書';

  @override
  String get payTwinTitle => '同じ注文が支払い済かもしれません';

  @override
  String payTwinBody(int id) {
    return '取込 #$id は同じ注文に見え、すでに支払い済です。二重に振り込んでいないか確かめてください。別の注文なら、このまま支払い済にできます。';
  }

  @override
  String get payTwinGo => '別の注文なので支払い済にする';

  @override
  String payTwin(int id, String day, String paid, String why) {
    return '注意: 取込 #$id（$day・$paid）と$why';
  }

  @override
  String get payTwinFile => '同じファイル';

  @override
  String get payTwinLines => '同じ明細（JAN・数量）';

  @override
  String get payTwinInvoice => '同じ請求書番号・日付';

  @override
  String get payTwinHint =>
      '日を変えて、または同じ日に同じものを頼むこともあります。別の注文ならそのままで構いません。同じ注文の取り込み直しなら、片方を取込履歴から取り消してください。';

  @override
  String get payPayeeAi => 'AIで振込先を読む';

  @override
  String payPayeeFound(String payee) {
    return '振込先を読み取りました: $payee';
  }

  @override
  String get payPayeeNotFound => '請求書に振込先が見つかりませんでした。「振込先を登録」から入れてください';

  @override
  String get payOpen => '進行中';

  @override
  String get payNoneOpen => '進行中の注文はありません';

  @override
  String get ordOpen => 'くわしく';

  @override
  String get ordClose => 'たたむ';

  @override
  String get ordShortUpload => 'アップロード';

  @override
  String get ordShortCheck => '内容チェック';

  @override
  String get ordShortLibrary => '商品登録';

  @override
  String get ordShortAi => '商品名・重量';

  @override
  String get ordShortStock => '検品・在庫';

  @override
  String get ordShortPayee => '振込先';

  @override
  String get ordShortPaid => '送金';

  @override
  String get ordShortProof => '送金の記録';

  @override
  String get sfTabImport => 'ファイルを取り込む';

  @override
  String get sfSeeOrder => 'この注文の進み具合・支払いを見る';

  @override
  String get featImportCalendar => 'カレンダー';

  @override
  String get featImportCalendarDesc => '取り込んだ注文を日付ごとに。振込済・送金の記録・検品済がひと目でわかります';

  @override
  String get calProofYes => '送金記録あり';

  @override
  String get calProofNo => '送金記録なし';

  @override
  String get calInStock => '検品済（入庫済）';

  @override
  String get plStockAwaiting => '検品待ち';

  @override
  String get plNoneAwaiting => '検品待ちの商品はありません';

  @override
  String get qcReceiptBadge => '受領';

  @override
  String qcReceiptWaiting(int count) {
    return '受領の検品待ち $count件';
  }

  @override
  String qcChecked(int count) {
    return '検品済み $count件';
  }

  @override
  String get qcNothingBody => '発注で取り込んだファイルや受領した荷物が、ここに検品待ちとして並びます。';

  @override
  String get featSystemReset => 'システムの初期化';

  @override
  String get featSystemResetDesc => 'テストで入れたデータを空にして、最初からやり直す（システム管理者のみ）';

  @override
  String get srIntro =>
      'この環境に入れた取込・在庫・注文などを空にします。元に戻せません。ユーザー・権限・倉庫・自社情報・AIキー・メーカーのカタログ・各種設定はそのまま残ります。番号（取込 #など）は1から始まります。';

  @override
  String get srAlways => '必ず空にするもの';

  @override
  String get srWork => 'これまでの作業';

  @override
  String srWorkDetail(String imports, String documents, String proofs,
      String orders, String stock, String moves, String files) {
    return '取込 $imports件・請求書などの記録 $documents件・送金の記録 $proofs件・納品/検品/注文 $orders件・在庫 $stock品目・在庫の履歴 $moves件・保存ファイル $files件';
  }

  @override
  String get srChoose => '選んで空にするもの';

  @override
  String get srProducts => '商品ライブラリーと価格台帳';

  @override
  String srProductsDetail(String products, String book) {
    return '商品 $products件・価格台帳 $book件（写真・名前・棚メモなども）';
  }

  @override
  String get srSuppliers => '仕入先と覚えた読み方';

  @override
  String srSuppliersDetail(String suppliers, String learned) {
    return '仕入先 $suppliers社・覚えた見出しや表記 $learned件・振込先';
  }

  @override
  String get srLookups => 'AIが調べた商品名・重量・写真';

  @override
  String srLookupsDetail(String n) {
    return '$n件（残すと次に同じJANを入れたとき再び調べずに済みます）';
  }

  @override
  String get srLogs => '監査ログとAIの利用履歴';

  @override
  String srLogsDetail(String audit, String ai) {
    return '監査ログ $audit件・AIの利用 $ai件（初期化したことは新しい監査ログに残ります）';
  }

  @override
  String get srKept => 'ユーザー・権限・倉庫・自社情報・AIキー・メーカーのカタログ・参照資料・表示名の書式などの設定は消えません。';

  @override
  String srTypeWord(String word) {
    return '確認のため「$word」と入力';
  }

  @override
  String get srRun => '初期化する';

  @override
  String get srConfirmTitle => '本当に初期化しますか？';

  @override
  String get srConfirmBody => '選んだデータと保存ファイルが消え、元に戻せません。';

  @override
  String get srDone => '初期化しました';

  @override
  String srDoneDetail(
      String imports, String products, int removed, int failed) {
    return '取込 $imports件・商品 $products件などを空にし、ファイル $removed件を消しました（消せなかったファイル $failed件）。画面を再読み込みすると、すべての画面が新しい状態になります。';
  }

  @override
  String get srNoPermission => 'システム管理者のみ使えます';

  @override
  String get siScanIn => 'JANをスキャンすると、その行をそのまま入庫します';

  @override
  String get siScanCheckIn => 'スキャンしたら入庫まで';

  @override
  String get siScanCheckInHint =>
      'オン: 読んだJANの行を、数量はファイルどおり（直していればその数）で検品済み・入庫にします。オフ: 印を付けるだけで、最後にまとめて検品完了にします。';

  @override
  String siScannedIn(String name, int qty, int left) {
    return '$name $qty個を入庫しました（残り $left行）';
  }

  @override
  String siCameraTitle(int id) {
    return '取込 #$id をスキャンして入庫';
  }

  @override
  String siScanAlreadyIn(String jan) {
    return '$jan は入庫済みです';
  }

  @override
  String get dnTitle => '納品書を写して見る';

  @override
  String get dnIntro =>
      '手元の納品書をカメラで写すと、AIが読み取り、商品ごとに写真・商品名・JAN・数量を並べます。写真のない商品はそのまま表示します。見終わった行はタップで印を付けられます（記録はされません）。';

  @override
  String get dnTake => '納品書を写す・選ぶ';

  @override
  String get dnTakeAnother => '別の納品書を写す・選ぶ';

  @override
  String get dnTakePhoto => 'カメラで撮る';

  @override
  String get dnChooseFile => '画像・PDFを選ぶ';

  @override
  String get dnReading => 'AIが読み取り中…';

  @override
  String get dnNothingRead => '商品の行が読み取れませんでした。明るい所で、納品書全体が写るように撮り直してください。';

  @override
  String dnSummary(int lines, int units, int seen) {
    return '$lines行・合計 $units個（確認 $seen行）';
  }

  @override
  String get dnNoJan => 'JANが読めません';

  @override
  String get dnNotInLibrary => '商品ライブラリー未登録';

  @override
  String get dnUnits => '個';

  @override
  String get siNoteRead => '検品済みの納品書を読み込む';

  @override
  String siNoteTicked(String name, int n) {
    return '$name から $n行にチェックを入れました';
  }

  @override
  String get siNoteHint =>
      '数量は納品書の数にしています。未発送など届いていない行はチェックを外してから「検品完了」を押してください。';

  @override
  String siNoteMissing(int n) {
    return '納品書になかった行 $n行（チェックなし）';
  }

  @override
  String siNoteStranger(String jan, String name) {
    return 'この取込にないJAN: $jan $name';
  }

  @override
  String get siNoteView => '読み取った納品書を写真つきで見る';

  @override
  String get siUndo => '検品を取り消す・開き直す';

  @override
  String get siUndoQ => 'この行の検品を取り消しますか？';

  @override
  String siUndoBody(String name, int qty) {
    return '「$name」の検品を取り消します。入庫した $qty個 を在庫から戻し（修正として記録）、この行はもう一度「検品待ち」になります。';
  }

  @override
  String get siUndoGo => '取り消す';

  @override
  String siUndone(String name, int qty) {
    return '「$name」の検品を取り消しました（$qty個を在庫から戻しました）';
  }

  @override
  String get siUndoBelowZero =>
      'この商品はすでに出庫・移動などで在庫が減っているため、検品を取り消すと在庫がマイナスになります。先に在庫を確認してください。';

  @override
  String siFiles(int n) {
    return '検品時のファイル（$n件）';
  }

  @override
  String get siFileOpen => '見る';

  @override
  String get siFileDownload => 'ダウンロード';

  @override
  String get featInspectionCalendar => '検品履歴カレンダー';

  @override
  String get featInspectionCalendarDesc =>
      '検品した日を自動で記録し、日ごとに何をいつ誰が検品したか、検品時の納品書とともに見返せます';

  @override
  String get icTitle => '検品履歴カレンダー';

  @override
  String get icIntro =>
      '検品した日付と時刻は、検品完了のときに自動で記録されます。数はその日に検品した分だけです（同じ取込を何日かに分けて検品したときは、日ごとに分かれます）。取込を押すと、その日に検品した行だけが開きます。';

  @override
  String icMonthList(int n) {
    return 'この月の検品 $n件';
  }

  @override
  String icDayList(String day, int n) {
    return '$day の検品 $n件';
  }

  @override
  String get icNone => 'この期間に検品はありません';

  @override
  String icDayLines(int n) {
    return '$n行';
  }

  @override
  String icStamped(String when) {
    return '検品日時 $when';
  }

  @override
  String icChecked(int lines, String units, int total) {
    return 'この日に $lines行・$units個を検品（全$total行中）';
  }

  @override
  String icNotes(int n) {
    return '検品時の納品書 $n件';
  }

  @override
  String get icAllDone => '検品済み';

  @override
  String get icSomeLeft => '検品待ちあり';

  @override
  String get txOpenTab => '別タブで見る';

  @override
  String get txTabHint =>
      'ダウンロードせずに見ている表です。上の「請求書一覧・明細・仕入先別・説明」で切り替えられます。保存するときはアプリの「Excel」ボタンを使ってください。';

  @override
  String get siMore => 'その他の操作';

  @override
  String siDayOnly(String day, int lines, int units) {
    return '$day に検品した行だけを表示しています（$lines行・$units個）';
  }

  @override
  String get siDayShowAll => 'すべての行を表示';

  @override
  String get featUnplannedReceipt => '予定外の入荷';

  @override
  String get featUnplannedReceiptDesc =>
      '注文や請求書なしで届いた商品を、納品書を撮ってその場で登録・検品し、すぐ入庫します';

  @override
  String get urTitle => '予定外の入荷';

  @override
  String get urIntro =>
      '注文や請求書の取込なしで届いた商品を登録して検品します。「発注」と同じ流れです：納品書を撮る（なければJANをスキャン）→ AIが読み取った内容を納品書と並べて確認 → 商品ライブラリーにない商品を登録 → いつもの検品画面（読み取った商品にはすべてチェック済み。届いていないものだけ外して「検品完了」）。後から届く請求書は「発注」で取り込めば、ここで入庫した分と紐付き、在庫は二重に増えません。';

  @override
  String get urSupplier => '仕入先';

  @override
  String get urSupplierHint => '納品書から読み取ります。手で直せます';

  @override
  String get urReadNote => '納品書を撮る・選ぶ';

  @override
  String urNoteKept(String name) {
    return '納品書 $name を検品時のファイルとして保存します';
  }

  @override
  String get urScan => 'JANをスキャン（1回で1個）';

  @override
  String get urNoJanRead => '納品書からJANが読み取れませんでした。JANをスキャンして追加できます。';

  @override
  String urLines(int all, int ticked, int units) {
    return '$all行（入庫する $ticked行・$units個）';
  }

  @override
  String get urLinesHint => '届いていない行はチェックを外してください。数は現物に合わせて直せます。';

  @override
  String urComplete(int lines, int units) {
    return '検品完了（$lines行・$units個を入庫）';
  }

  @override
  String urConfirmQ(String warehouse) {
    return '$warehouse に入庫しますか？';
  }

  @override
  String urConfirmBody(int lines, int units) {
    return '$lines行・$units個を検品済みとして、すぐに在庫に入れます。';
  }

  @override
  String urConfirmRegister(int n) {
    return '商品ライブラリーにない $n件は、納品書の名前で登録してから入庫します。';
  }

  @override
  String urConfirmSkip(int n) {
    return '商品ライブラリーにない $n件は登録する権限がないため入庫しません。';
  }

  @override
  String get urConfirmInvoice =>
      '後から届く請求書は「発注」で取り込むと、ここで入庫した分と自動で紐付き、在庫は増えません。';

  @override
  String get urConfirmGo => '入庫する';

  @override
  String urBadCount(String jan) {
    return 'JAN $jan の数が正しくありません';
  }

  @override
  String get urNothingKnown => '入庫できる商品がありません（商品ライブラリーにない商品だけです）';

  @override
  String urDone(int id, int lines, int units) {
    return '取込 #$id として $lines行・$units個を入庫しました';
  }

  @override
  String get urDoneHint => '検品の中身・納品書の見返し・取り消しは「検品」からもできます';

  @override
  String get urDoneOpen => '中身を見る';

  @override
  String get urLabel => '予定外の入荷';

  @override
  String siCovered(int id) {
    return '予定外の入荷 #$id で入庫済み（在庫は増やしていません）';
  }

  @override
  String siInvoiced(int id) {
    return '請求書 取込 #$id と紐付け済み';
  }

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
  String sfUnplannedTitle(int n) {
    return '予定外の入荷で入庫済みの商品があります（$n行）';
  }

  @override
  String sfUnplannedLine(
      String jan, String name, int id, String date, int received, int billed) {
    return '$jan $name：予定外の入荷 #$id（$date）で $received個 入庫済み ／ この請求書 $billed個';
  }

  @override
  String get sfUnplannedDiffers => '数が違います。足りない分・多い分は、紐付けを外して別に扱ってください。';

  @override
  String get sfUnplannedTie => '入庫済みとして紐付ける（在庫は増やさない）';

  @override
  String sfConfirmCovered(int n) {
    return 'うち $n行は予定外の入荷で入庫済みのため、在庫は増やしません。';
  }

  @override
  String sfCovered(int n) {
    return '予定外の入荷と紐付けた行: $n行';
  }

  @override
  String get urStepInvoice => '請求書';

  @override
  String urFlowNow(String step) {
    return '今: $step';
  }

  @override
  String get urFlowAllDone => 'すべて完了';

  @override
  String urSent(int id) {
    return '取込 #$id を検品に回しました';
  }

  @override
  String get urTableFirst => '読み取り結果を確認する（必須）';

  @override
  String get urTableAgain => '読み取り結果（表）を開き直す';

  @override
  String urReady(int lines, int units) {
    return '$lines行・$units個を検品に回します';
  }

  @override
  String urWillRegister(int n) {
    return '商品ライブラリーにない $n件は、納品書の内容で登録します（メーカーが読めないときは「メーカー未確認」）';
  }

  @override
  String get urNextHint => '次の検品画面では、すべての行にチェックが付いています。届いていないものだけ外してください。';

  @override
  String get urNewProduct => '未登録（登録します）';

  @override
  String urNext(int n) {
    return '商品を登録して検品へ（$n行）';
  }

  @override
  String urOnNote(String jan) {
    return 'JAN $jan は納品書にあります。数は検品画面で直せます。';
  }

  @override
  String siCloseLeft(int n) {
    return 'チェックしていない $n行を「届いていない」として閉じる';
  }

  @override
  String get siCloseLeftHint =>
      'オフのままなら、チェックしていない行は検品待ちのまま残り、あとで検品できます。閉じた行は在庫に入らず、「…」から開き直せます。';

  @override
  String get siNotDelivered => '届いていない（閉じました・在庫は増やしていません）';

  @override
  String get urColCount => '数量';

  @override
  String sfUnplannedLines(
      String jan, String name, String receipts, int received, int billed) {
    return '$jan $name：予定外の入荷 $receipts で 計$received個 入庫済み ／ この請求書 $billed個';
  }

  @override
  String sfUnplannedOne(int id, String date, int qty) {
    return '#$id（$date）$qty個';
  }

  @override
  String get urTabRegister => '入荷を登録';

  @override
  String urTabWaiting(int n) {
    return '請求書待ち（$n）';
  }

  @override
  String get urWaitingIntro =>
      '予定外の入荷のうち、まだ請求書と紐付いていないものです（古い順）。明細つきの請求書は「発注」で取り込めば自動で紐付きます（同じ商品を合計した1行でも、何回分でもまとめて紐付きます）。明細のない合計請求書は、ここで該当する入荷を選んで「請求書を登録」してください。請求書が来ないもの（サンプル・無償・先方の誤送付・返品）は「請求書なしで完了」にします。';

  @override
  String get urChipWaiting => '請求書待ち';

  @override
  String get urChipSettled => '請求書なしで完了したもの';

  @override
  String get urNoneWaiting => '請求書待ちの予定外の入荷はありません';

  @override
  String get urNoneSettled => '請求書なしで完了したものはありません';

  @override
  String urItemTitle(int id) {
    return '予定外の入荷 #$id';
  }

  @override
  String urReceivedOn(String date) {
    return '入荷 $date';
  }

  @override
  String urDaysWaiting(int n) {
    return '$n日経過';
  }

  @override
  String urPartlyInvoiced(int n) {
    return 'うち $n行は請求書と紐付け済み';
  }

  @override
  String urSettledAs(String reason) {
    return '請求書なし：$reason';
  }

  @override
  String get urSettle => '請求書なしで完了';

  @override
  String get urReopen => '請求書待ちに戻す';

  @override
  String urSettleQ(int id) {
    return '予定外の入荷 #$id を請求書なしで完了しますか？';
  }

  @override
  String get urSettleBody =>
      '請求書が来ない理由を選んでください。在庫はそのままです（返品した場合は、先に検品画面の「…」から取り消してください）。あとから請求書が来たら「請求書待ちに戻す」で戻せます。';

  @override
  String get urSettleNote => 'メモ（「その他」は必須）';

  @override
  String get urSettleGo => '請求書なしで完了';

  @override
  String urSettled(int id) {
    return '予定外の入荷 #$id を請求書なしで完了しました';
  }

  @override
  String urReopened(int id) {
    return '予定外の入荷 #$id を請求書待ちに戻しました';
  }

  @override
  String get urReasonSample => 'サンプル・見本';

  @override
  String get urReasonFree => '無償提供';

  @override
  String get urReasonSupplierError => '先方の誤送付';

  @override
  String get urReasonReturned => '返品した';

  @override
  String get urReasonOther => 'その他';

  @override
  String urInvoiceButton(int n) {
    return '選んだ$n件の請求書を登録（合計請求書）';
  }

  @override
  String urInvoiceQ(int n) {
    return '$n件を1枚の請求書で紐付けますか？';
  }

  @override
  String urInvoiceBody(String ids) {
    return '予定外の入荷 $ids を、これから選ぶ請求書（合計請求書）1枚と紐付けます。請求書は取込として登録され、支払い・税理士用ファイルに出ます。在庫は増えません。';
  }

  @override
  String urInvoiceSuppliers(String names) {
    return '仕入先が混ざっています：$names。同じ請求書でよいか確認してください。';
  }

  @override
  String get urInvoicePick => '請求書を撮る・選ぶ';

  @override
  String urInvoiced(int id, int n) {
    return '請求書を取込 #$id として登録し、$n件の予定外の入荷と紐付けました（支払い・税理士用ファイルに出ます）';
  }

  @override
  String get errInvoiceMixedWarehouses =>
      '倉庫の違う予定外の入荷は、1枚の請求書でまとめられません。倉庫ごとに分けて登録してください。';

  @override
  String get errNoInvoiceNote => '「その他」を選んだときはメモを入れてください';

  @override
  String payUnplannedWaiting(int n) {
    return '予定外の入荷で請求書待ちが $n件あります';
  }

  @override
  String get payUnplannedWaitingHint => '予定外の入荷 → 請求書待ち で確認できます';

  @override
  String siDoneAndClosed(int done, int closed, int open) {
    return '検品済み $done行・届いていない（閉じた）$closed行・検品待ち $open行';
  }

  @override
  String get siWhichClosed => '届いていない';

  @override
  String get siCheckedTip => '検品済み（チェックを外すと取り消し）';

  @override
  String get siReopenQ => 'この行を開き直しますか？';

  @override
  String siReopenBody(String name) {
    return '「$name」は「届いていない」として閉じています。届いていた場合は開き直すとチェックが入るので、数を確かめて「検品完了」を押してください。';
  }

  @override
  String get siReopenGo => '開き直す';

  @override
  String siReopened(String name) {
    return '「$name」を開き直しました。数を確かめて「検品完了」を押してください';
  }

  @override
  String get siOpenReading => '読み取った内容と元のファイル';

  @override
  String get featWarehouseMemos => 'メモ';

  @override
  String get featWarehouseMemosDesc => '倉庫ごとのメモ。書いた日付でカレンダーから見返せて、内容で検索できます';

  @override
  String get wmTitle => 'メモ';

  @override
  String get wmIntro =>
      '倉庫ごとにメモを残せます（申し送り・気づいたこと・やること など）。メモは書いた日付でカレンダーに入り、日付を押すとその日のメモが見られます。上の検索では、日付に関係なくメモの内容から探せます。';

  @override
  String get wmAllWarehouses => 'すべての倉庫';

  @override
  String get wmSearch => 'メモの内容・ファイル名を検索（Enter）';

  @override
  String get wmSearchAllDays => '検索中はすべての日付のメモから探しています';

  @override
  String get wmWrite => 'メモを書く';

  @override
  String get wmEdit => 'メモを編集する';

  @override
  String get wmBody => 'メモ';

  @override
  String get wmBodyHint => '例: 明日の午前に〇〇商事の入荷あり。棚Bを空けておく';

  @override
  String get wmSaved => 'メモを残しました';

  @override
  String get wmChanged => 'メモを直しました';

  @override
  String get wmRemoveQ => 'このメモを消しますか？';

  @override
  String get wmRemove => '消す';

  @override
  String get wmRemoved => 'メモを消しました';

  @override
  String wmFound(String q, int n) {
    return '「$q」を含むメモ $n件';
  }

  @override
  String wmMonthList(int n) {
    return 'この月のメモ $n件（日付順）';
  }

  @override
  String wmDayList(String day, int n) {
    return '$day のメモ $n件';
  }

  @override
  String get wmNone => 'メモはありません';

  @override
  String get wmNoneFound => '見つかりませんでした';

  @override
  String wmUpdated(String at, String by) {
    return '$at に $by が修正';
  }

  @override
  String get wmErrEmpty => 'メモを入力してください';

  @override
  String get wmErrLong => 'メモは4000文字までです';

  @override
  String get wmTabCalendar => 'カレンダー';

  @override
  String get wmTabBoard => '掲示板';

  @override
  String get wmIntroCalendar =>
      '日付を選んで書くメモです（入荷予定・倉庫の予定・その日のアルバイトの人数 など。先の日付も書けます）。メモの一覧はすぐ下に出ます。日付を押すとその日だけに絞れます。';

  @override
  String get wmIntroBoard =>
      '日付と結び付けない掲示板です（申し送り・共有事項 など）。書いた日時だけが残り、新しい順に並びます。';

  @override
  String get wmWriteCalendar => 'カレンダーにメモを書く';

  @override
  String get wmWriteBoard => '掲示板に書く';

  @override
  String get wmBodyHintCalendar => '例: 〇〇商事 入荷予定（10ケース）／アルバイト3人';

  @override
  String get wmBodyHintBoard => '例: 休憩室の鍵は事務所の棚にあります';

  @override
  String wmDate(String date) {
    return '日付: $date（押して変更）';
  }

  @override
  String get wmShowMonth => 'この月のメモをすべて表示';

  @override
  String wmBoardList(int n) {
    return '掲示板のメモ $n件（新しい順）';
  }

  @override
  String get wmNoneBoard => '掲示板にメモはありません';

  @override
  String wmPostedAt(String at) {
    return '$at 投稿';
  }

  @override
  String get wmAddFiles => 'ファイルを添付';

  @override
  String wmFilesAdded(int n) {
    return 'ファイルを $n件 添付しました';
  }

  @override
  String wmFilesFailed(int n) {
    return '$n件のファイルを添付できませんでした（20MBまで）';
  }

  @override
  String get wmFileView => 'ブラウザで見る';

  @override
  String get wmFileDownload => 'ダウンロード';

  @override
  String wmFileSaved(String name) {
    return '$name を保存しました';
  }

  @override
  String wmFileRemoveQ(String name) {
    return '$name を消しますか？';
  }

  @override
  String get wmErrDate => 'カレンダーのメモには日付を選んでください';

  @override
  String get adjTabProducts => '商品から選ぶ';

  @override
  String get adjTabHistory => '調整の履歴';

  @override
  String get adjSearchHint => '商品名・メーカー・JAN・品番で検索';

  @override
  String get adjAllMakers => 'すべてのメーカー';

  @override
  String get adjMakerLabel => 'メーカー';

  @override
  String get adjInStockOnly => '在庫ありのみ';

  @override
  String adjOnHand(int n) {
    return '在庫 $n';
  }

  @override
  String get adjCurrentStock => '現在の在庫';

  @override
  String get adjAfterStock => '調整後';

  @override
  String adjShownCount(int shown, int total) {
    return '$shown / $total 件';
  }

  @override
  String get adjNoMatch => '条件に合う商品がありません';

  @override
  String get adjNoProducts => '商品ライブラリーに商品がありません';

  @override
  String get adjTapHint => '商品を押すと、その商品の在庫を調整できます';

  @override
  String get adjOtherJan => 'JANで入力';

  @override
  String get adjHistoryTapHint => '履歴を押すと、同じ商品をもう一度調整できます';

  @override
  String get adjClearFilters => '絞り込みを解除';

  @override
  String get featOutboundFile => '出荷明細の取込';

  @override
  String get featOutboundFileDesc => 'いつもの出荷明細（Excel・CSV）を読み込み、JANで照合して在庫から出庫';

  @override
  String get featOutboundCalendar => '出庫カレンダー';

  @override
  String get featOutboundCalendarDesc =>
      '出荷明細の取込・在庫外出荷で出した日ごとの記録とファイル（倉庫から見た出庫）';

  @override
  String get ofTitle => '出荷明細の取込';

  @override
  String get ofTabImport => '出荷明細の取込';

  @override
  String get ofTabCalendar => '出庫カレンダー';

  @override
  String get ofIntro =>
      'いつも使っている出荷明細（品目・数量・単価の一覧。明细シートなど）を、Excel・CSVのまま読み込みます。見出しの言語は問いません。JANを最優先に商品を探し、JANがない行は品番とメーカーで探します。箱ごとの中身・重量・サイズを書いたパッキングリストとは別のものです。（Excel・CSVのほか、PDF・画像もAIが読み取ります）';

  @override
  String get ofPick => 'ファイルを選ぶ';

  @override
  String get ofPickAgain => '別のファイルを選ぶ';

  @override
  String get ofReadFailed => 'このファイルは読み込めません（.xlsx / .csv）';

  @override
  String get ofSheet => 'シート';

  @override
  String ofHeaderRow(int n) {
    return '見出し: $n行目';
  }

  @override
  String get ofColumns => '列の割り当て';

  @override
  String get ofColumnsHint =>
      'A, B, C… は読み込んだExcelの列の位置です。「JAN=G: ジャパンコード」は「G列（見出し：ジャパンコード）をJANとして読む」という意味です。割り当てた列はこのシステムの項目（JAN・数量・単価…）として使われ、割り当てていない列も各行の元の内容として一緒に記録されます（元のファイルもそのまま保存）。違うときは選び直してください。';

  @override
  String get ofColNone => '（使わない）';

  @override
  String get ofRoleJan => 'JAN';

  @override
  String get ofRoleQuantity => '数量';

  @override
  String get ofRoleCode => '品番';

  @override
  String get ofRoleMaker => 'メーカー';

  @override
  String get ofRoleName => '商品名';

  @override
  String get ofRoleSupplier => '仕入先';

  @override
  String get ofRoleUnitPrice => '単価（税抜）';

  @override
  String get ofRoleUnitPriceTax => '単価（税込）';

  @override
  String get ofRoleListPrice => '定価';

  @override
  String get ofRoleAmount => '合計';

  @override
  String get ofRoleTaxRate => '税率';

  @override
  String get ofRoleOrderNumber => '注番';

  @override
  String get ofRoleArrival => '到着日';

  @override
  String get ofRoleOrderDate => '発注日';

  @override
  String get ofJanGuessed => 'JANの列は中身（8桁・13桁の数字）から見つけました';

  @override
  String get ofNotUsable =>
      'このシートには、数量と、JANまたは品番の列が見つかりません。列の割り当てを確認するか、別のシートを選んでください。';

  @override
  String get ofShippedOn => '出庫日';

  @override
  String get ofDestination => '出荷先（任意）';

  @override
  String get ofNote => 'メモ（任意）';

  @override
  String get ofMatching => '商品を照合しています…';

  @override
  String get ofStOk => '出庫できる';

  @override
  String get ofStShort => '在庫不足';

  @override
  String get ofStUnknownJan => '未登録のJAN';

  @override
  String get ofStNoJan => 'JANなし';

  @override
  String get ofStSeveral => '候補が複数';

  @override
  String get ofStNoQty => '数量なし';

  @override
  String get ofActShip => '出庫する';

  @override
  String get ofActRecord => '記録のみ';

  @override
  String get ofActSkip => '除外';

  @override
  String get ofColRow => '行';

  @override
  String get ofColStatus => '状態';

  @override
  String get ofColAction => '対応';

  @override
  String get ofColProduct => '商品（ライブラリー）';

  @override
  String get ofColStock => '在庫';

  @override
  String get ofColShip => '出庫数';

  @override
  String get ofColShort => '不足';

  @override
  String get ofColPriceEx => '税抜';

  @override
  String get ofColPriceTax => '税込';

  @override
  String get ofColLastPrice => '前回の仕入れ値';

  @override
  String get ofColWeight => '総重量';

  @override
  String get ofPickProduct => '商品を選ぶ';

  @override
  String ofPickProductTitle(int row) {
    return '$row行目の商品を選ぶ';
  }

  @override
  String get ofPickSearch => '商品名・メーカー・JAN・品番で検索';

  @override
  String get ofMatchedJan => 'JANで照合';

  @override
  String get ofMatchedBarcode => '別のバーコードで照合';

  @override
  String get ofMatchedCode => '品番で照合';

  @override
  String get ofMatchedPicked => '手で選んだ商品';

  @override
  String ofFilterAll(int n) {
    return 'すべて $n';
  }

  @override
  String ofSummary(int rows, int ship, int record, int skip) {
    return '$rows行 · 出庫 $ship行 · 照合できない $record行 · 除外 $skip行';
  }

  @override
  String ofSummaryShip(int n) {
    return '在庫から出せる数 $n個';
  }

  @override
  String ofSummaryShort(int n, int rows) {
    return '不足 $n個（$rows行）';
  }

  @override
  String ofSummaryAmount(String amount) {
    return '合計 $amount';
  }

  @override
  String ofSummaryWeight(String kg) {
    return '総重量 $kg kg';
  }

  @override
  String get ofPost => '出庫する';

  @override
  String get ofPostConfirmTitle => 'この内容で出庫しますか？';

  @override
  String ofPostConfirmBody(int ship, int n, int record, int skip) {
    return '$ship行・$n個を在庫から減らします。照合できない $record行は在庫を動かさず明細に残ります。除外 $skip行。';
  }

  @override
  String ofPostShortWarn(int rows, int n) {
    return '在庫不足の$rows行は、在庫にある分だけ出庫し、足りない$n個を不足として記録します。';
  }

  @override
  String ofPostDone(int n) {
    return '出庫しました（$n個）';
  }

  @override
  String get ofDuplicateQ => '同じファイルはすでに出庫済みです。もう一度出庫しますか？';

  @override
  String get ofDuplicateAgain => 'もう一度出庫する';

  @override
  String get ofUploading => 'ファイルを保存しています…';

  @override
  String get ofHelpTitle => 'JANがない行・在庫と合わない行の扱い';

  @override
  String get ofHelpNoJan =>
      'JANがない行：品番（とメーカー）で、商品ライブラリー・仕入先の品番・価格台帳から探します。見つからなければ「商品を選ぶ」で選んでください。選ばない行は在庫から出さず、全数が不足（入荷が必要）になります。';

  @override
  String get ofHelpUnknown =>
      '未登録のJAN：商品ライブラリーにない商品なので在庫から出せず、全数が不足（入荷が必要）になります。入荷の前に商品ライブラリーへ登録してください。';

  @override
  String get ofHelpShort =>
      '在庫不足：在庫にある分だけ出庫し、足りない数を不足として記録します（在庫はマイナスになりません）。不足分は入荷や在庫調整で合わせてください。';

  @override
  String get ofHelpSeveral => '候補が複数：同じ品番の商品がいくつかあります。正しい商品を選んでください。';

  @override
  String get ofCalEmpty => 'この月の出庫はありません';

  @override
  String get ofCalMonthAll => 'この月の出庫をすべて表示';

  @override
  String ofCardLines(int lines, int n) {
    return '$lines行 · 出庫 $n個';
  }

  @override
  String ofCardShort(int n) {
    return '不足 $n個';
  }

  @override
  String get ofUndone => '取り消し済み';

  @override
  String get ofDetailTitle => '出庫の詳細';

  @override
  String get ofOpenFile => 'ファイルを開く';

  @override
  String get ofDownload => 'ダウンロード';

  @override
  String ofFileSaved(String name) {
    return '保存しました: $name';
  }

  @override
  String get ofNoFile => 'ファイルは保存されていません';

  @override
  String get ofUndo => '出庫を取り消す';

  @override
  String get ofUndoQ => 'この出庫を取り消しますか？';

  @override
  String ofUndoBody(int n) {
    return '出庫した$n個を在庫に戻します。ファイルと記録は残ります。';
  }

  @override
  String ofUndoDone(int n) {
    return '取り消しました（$n個を在庫に戻しました）';
  }

  @override
  String ofBy(String name, String at) {
    return '$name · $at';
  }

  @override
  String get ofErrDuplicate => '同じファイルはすでに出庫済みです';

  @override
  String get ofErrNoLines => '出庫する行がありません';

  @override
  String get ofErrUndone => 'この出庫はすでに取り消されています';

  @override
  String get ofEmptyDay => 'この日の出庫はありません';

  @override
  String get ppTitle => '仕入れ値の推移';

  @override
  String get ppMonthlyAvg => '月平均（全仕入先）';

  @override
  String get ppOutbound => '出荷リストの単価';

  @override
  String get ppOthers => 'その他の仕入先';

  @override
  String get ppEmpty => 'まだ仕入れ値の記録がありません。取込ファイルの単価や、手で記録した仕入れ値がここに並びます。';

  @override
  String get ppRecord => '仕入れ値を記録';

  @override
  String get ppBySupplier => '仕入先ごと';

  @override
  String ppSupplierRow(String last, String day, String avg, int n) {
    return '最新 $last（$day） · 平均 $avg · $n回';
  }

  @override
  String get ppMonthly => '月ごとの平均';

  @override
  String ppMonthRow(String avg, String min, String max, int qty) {
    return '平均 $avg（$min〜$max） · $qty個';
  }

  @override
  String get ppHistory => '記録';

  @override
  String get ppSourceReceipt => '取込';

  @override
  String get ppSourceManual => '手で記録';

  @override
  String get ppSourceOutbound => '出荷リスト';

  @override
  String get ppTaxNote => '金額は税抜です（括弧内は税込）';

  @override
  String get ppNoSupplier => '仕入先なし';

  @override
  String get ppSupplier => '仕入先';

  @override
  String get ppSupplierOther => 'その他（名前を入力）';

  @override
  String get ppSupplierName => '仕入先の名前';

  @override
  String get ppPriceEx => '単価（税抜）';

  @override
  String get ppTaxRate => '税率（%）';

  @override
  String get ppQty => '数量（任意）';

  @override
  String get ppDate => '仕入れ日';

  @override
  String get ppNote => 'メモ（任意）';

  @override
  String get ppSave => '記録する';

  @override
  String get ppSaved => '仕入れ値を記録しました';

  @override
  String get ppWithdraw => 'この記録を取り消す';

  @override
  String get ppWithdrawn => '記録を取り消しました';

  @override
  String get ppErrPrice => '単価を入れてください';

  @override
  String get ppErrSupplier => '仕入先を選ぶか名前を入れてください';

  @override
  String ppMore(int n) {
    return 'ほか $n件';
  }

  @override
  String get plShippingSaved => '出荷用の書式も保存しました';

  @override
  String get featProxyShipment => '在庫外出荷';

  @override
  String get featProxyShipmentDesc => '直送・出荷代行など、自社の在庫を通さない出荷を記録だけ残す';

  @override
  String get prTitle => '在庫外出荷';

  @override
  String get prTabRecord => '記録する';

  @override
  String get prTabList => '在庫外出荷の記録';

  @override
  String get prPrincipal => '委託先（出荷する他社・任意）';

  @override
  String get prAddRow => '行を追加';

  @override
  String get prAddRowTitle => '代理出荷の行を追加';

  @override
  String get prName => '商品名';

  @override
  String get prRemoveRow => 'この行を消す';

  @override
  String get prManual => '手入力';

  @override
  String get prStInLibrary => 'ライブラリーにあり';

  @override
  String get prStNotInLibrary => 'ライブラリーにない';

  @override
  String prSummary(int rows, int record, int skip, int qty) {
    return '$rows行 · 記録 $record行 · 除外 $skip行 · 数量 $qty';
  }

  @override
  String get prPost => '記録する';

  @override
  String get prPostConfirmTitle => '在庫外出荷として記録しますか？';

  @override
  String prPostConfirmBody(int record, int qty) {
    return '$record行（数量 $qty）を記録します。在庫は動きません。';
  }

  @override
  String prPostDone(int n) {
    return '在庫外出荷を記録しました（$n行）';
  }

  @override
  String get prBadge => '在庫外出荷';

  @override
  String get prUndo => '記録を取り消す';

  @override
  String get prUndoQ => 'この在庫外出荷の記録を取り消しますか？';

  @override
  String get prUndoBody => '在庫は動きません。記録とファイルは「取り消し済み」として残ります。';

  @override
  String get prUndoDone => '記録を取り消しました';

  @override
  String prCardLines(int lines, int n) {
    return '$lines行 · 数量 $n';
  }

  @override
  String prPrincipalLabel(String name) {
    return '委託先: $name';
  }

  @override
  String get prErrQty => '数量を入れてください';

  @override
  String get prErrWhat => '商品名・JAN・品番のどれかを入れてください';

  @override
  String get ofCalKindAll => 'すべて';

  @override
  String get ofCalKindStock => '在庫から出庫';

  @override
  String get ofCalKindProxy => '在庫外出荷';

  @override
  String get sdcSecBasic => '会社・担当者';

  @override
  String get sdcSecAddress => '住所';

  @override
  String get sdcSecContact => '連絡先';

  @override
  String get sdcSecExport => '輸出の情報';

  @override
  String get sdcSecNotify => '通知先（Notify Party）';

  @override
  String get sdcSecForwarder => 'フォワーダー（通関業者）';

  @override
  String get sdcNameEn => '会社名（英語表記）';

  @override
  String get sdcAddressEn => '住所（英語表記・インボイス用）';

  @override
  String get sdcPhoneMain => '電話番号（代表）';

  @override
  String get sdcPhoneLabel => '種類（携帯・倉庫など）';

  @override
  String get sdcPhoneNumber => '電話番号';

  @override
  String get sdcPhoneAdd => '電話番号を追加';

  @override
  String get sdcPhoneRemove => 'この番号を消す';

  @override
  String get sdcTaxKind => '税番号の種類';

  @override
  String get sdcTaxKindHint => '統一社会信用コード・VAT・EORI など';

  @override
  String get sdcTaxId => '税番号';

  @override
  String get sdcPort => '仕向け港・空港';

  @override
  String get sdcIncoterms => '貿易条件（FOB・CIF など）';

  @override
  String get sdcTransport => '輸送方法';

  @override
  String get sdcTrSea => '海上';

  @override
  String get sdcTrAir => '航空';

  @override
  String get sdcTrCourier => '国際宅配（EMS など）';

  @override
  String get sdcTrTruck => 'トラック';

  @override
  String get sdcTrOther => 'その他';

  @override
  String get sdcNotifySame => '通知先は荷受人（この会社）と同じ';

  @override
  String get sdcNotifyName => '通知先の会社名';

  @override
  String get sdcNotifyAddress => '通知先の住所';

  @override
  String get sdcNotifyContact => '通知先の担当者';

  @override
  String get sdcNotifyPhone => '通知先の電話番号';

  @override
  String get sdcFwdName => 'フォワーダー名';

  @override
  String get sdcFwdContact => 'フォワーダーの担当者';

  @override
  String get sdcFwdPhone => 'フォワーダーの電話番号';

  @override
  String get sdcFwdEmail => 'フォワーダーのメール';

  @override
  String get sdcDocuments => '必要書類のメモ';

  @override
  String get sdcDocumentsHint => 'インボイス・パッキングリスト・原産地証明 など';

  @override
  String get sdcCopy => 'カードの内容をコピー';

  @override
  String get sdcCopied => 'カードの内容をコピーしました';

  @override
  String get sdcSearch => '会社名・住所・電話・税番号などで検索';

  @override
  String get sdcExportTag => '輸出';

  @override
  String get ofPickCard => '出荷先カードを選ぶ';

  @override
  String ofCardChosen(String name) {
    return '出荷先カード: $name';
  }

  @override
  String get ofCardClear => 'カードを外す';

  @override
  String get ofCardNone => '出荷先カードがまだありません。「出荷先カード」で作れます。';

  @override
  String get ofShipTo => '出荷先カード（出庫したときの内容）';

  @override
  String get ofShipToChange => 'カードを選び直す';

  @override
  String get ofShipToSet => '出荷先カードを付けました';

  @override
  String get featOutboundHub => '出荷手配';

  @override
  String get featOutboundHubDesc => '出荷明細の取込・在庫外出荷・出荷先カード・出荷指示と梱包・出荷の提案を1か所で';

  @override
  String get obHubFile => '出荷明細の取込';

  @override
  String get obHubProxy => '在庫外出荷';

  @override
  String get obHubCalendar => '出庫カレンダー';

  @override
  String get obHubCards => '出荷先カード';

  @override
  String get obHubPacking => '出荷指示・梱包';

  @override
  String get obHubProposal => '出荷の提案';

  @override
  String get groupShipping => '出荷';

  @override
  String get woStockBanner =>
      'ここで作業を「完了にする」と在庫が変わります（部材が減り、セット品が増えます）。セット組みをしないときは操作しないでください。';

  @override
  String get woStartQ => '作業を開始しますか？';

  @override
  String get woStartBody => 'まだ在庫は変わりません。「完了にする」を押したときに、部材の在庫が減り、セット品の在庫が増えます。';

  @override
  String get woCompleteWarnTitle => '在庫が変わります';

  @override
  String woCompleteWarnBody(String warehouse) {
    return '「$warehouse」の在庫を次のとおり変更します。あとで戻すには在庫調整が必要です。';
  }

  @override
  String get woCompleteOut => '減る（部材）';

  @override
  String get woCompleteIn => '増える（セット品）';

  @override
  String get woCompleteAck => '在庫が変わることを確認しました';

  @override
  String get woCompleteGo => '在庫を変更して完了';

  @override
  String get ofModePlan => '出庫予定として登録';

  @override
  String get ofModeNow => '今すぐ出庫';

  @override
  String get ofModePlanHint =>
      '在庫はまだ動きません。出庫予定日に出庫カレンダーへ載り、倉庫が「出庫を確定」したときに在庫が減ります。';

  @override
  String get ofPlannedOn => '出庫予定日';

  @override
  String get ofPostPlan => '出庫予定を登録';

  @override
  String ofPlanConfirmBody(int rows, int qty, String day) {
    return '$rows行（数量 $qty）を $day の出庫予定として登録します。在庫はまだ動きません。';
  }

  @override
  String ofPlanDone(String day) {
    return '出庫予定を登録しました（$day）';
  }

  @override
  String get ofPlanned => '出庫予定';

  @override
  String ofPlannedFor(String day) {
    return '出庫予定 $day';
  }

  @override
  String get ofCalKindPlanned => '出庫予定';

  @override
  String get ofConfirm => '出庫した（在庫から引く）';

  @override
  String get ofConfirmQ => '実際に倉庫から出しましたか？';

  @override
  String ofConfirmBody(int ship, int qty) {
    return '荷物が実際に倉庫を出たあとに押してください。$ship行（数量 $qty）を在庫から減らします。在庫が足りない分は不足として記録します。出庫予定日を決めるだけなら「出庫予定日を決める」を使います。';
  }

  @override
  String get ofConfirmDay => '実際に出した日';

  @override
  String ofConfirmDone(int n) {
    return '出庫済みにしました（$n個を在庫から減らしました）';
  }

  @override
  String get ofReschedule => '出庫予定日を変える';

  @override
  String ofRescheduled(String day) {
    return '出庫予定日を $day にしました（まだ出庫済みではありません）';
  }

  @override
  String get ofPlanCancel => '予定を取り消す';

  @override
  String get ofPlanCancelQ => 'この出庫予定を取り消しますか？';

  @override
  String get ofPlanCancelBody => '在庫はまだ動いていません。予定は「取り消し済み」として残ります。';

  @override
  String get ofPlanCancelled => '出庫予定を取り消しました';

  @override
  String get ofErrNotPlanned => 'この出庫は予定ではありません（すでに確定・取り消し済み）';

  @override
  String get pkReload => '読み込み直す';

  @override
  String get pkNoWarehouse => '倉庫を選んでください';

  @override
  String pkReadFailed(String e) {
    return '読み込めませんでした: $e';
  }

  @override
  String get pkNothingRead => '箱番号のある表が見つかりませんでした（AIでも列が分かりませんでした）';

  @override
  String pkAiNote(String sheets) {
    return 'AIが列を判断: $sheets';
  }

  @override
  String get pkImportHint =>
      '原本はそのまま残し、見やすい形式（改善版）も作って一緒に保管します。どちらも後から開いたりダウンロードできます。';

  @override
  String pkSheetRead(String sheet, int n) {
    return 'シート「$sheet」: $n箱';
  }

  @override
  String pkTotals(int boxes, int qty, String kg, String cbm) {
    return '$boxes箱 · 数量 $qty · $kg kg · $cbm m³';
  }

  @override
  String pkNoJanRows(int n) {
    return 'JANが分からない行: $n（改善版では黄色）';
  }

  @override
  String pkLearn(int n) {
    return '元箱と入数として覚える（$n品目）';
  }

  @override
  String get pkLearnHint => '1箱に1品目だけの箱から、入数・サイズ・重量を覚えます。手で登録した値は上書きしません。';

  @override
  String get pkKeep => '保管する';

  @override
  String get pkKept => 'パッキングリストを保管しました（原本と改善版）';

  @override
  String pkKeptLearned(int n) {
    return 'パッキングリストを保管し、$n品目の入数を覚えました';
  }

  @override
  String get pkListsTitle => 'パッキングリスト';

  @override
  String get pkListsHint =>
      '個人で作ったパッキングリストをアップすると、AIが列を読み取り、見やすい形式（箱番号・箱種・サイズ・総重量・容積、箱の一覧、品目ごとの集計）に自動で作り直します。原本も残ります。';

  @override
  String get pkListsEmpty => 'まだパッキングリストはありません';

  @override
  String get pkUpload => 'パッキングリストをアップ';

  @override
  String get pkSourceUpload => 'アップ';

  @override
  String get pkSourceGenerated => '作成';

  @override
  String pkForFile(String name) {
    return '出荷明細: $name';
  }

  @override
  String get pkOpenImproved => '改善版を開く';

  @override
  String get pkDownloadImproved => '改善版をダウンロード';

  @override
  String get pkDownloadOriginal => '原本をダウンロード';

  @override
  String get pkWithdraw => '一覧から外す';

  @override
  String get pkWithdrawQ => 'このパッキングリストを一覧から外しますか？';

  @override
  String get pkWithdrawBody => 'ファイルは消えません。一覧に出なくなるだけです。';

  @override
  String get pkWithdrawn => '一覧から外しました';

  @override
  String get pkSettingsTitle => '段ボール';

  @override
  String get pkCasePacks => 'メーカーの元箱（入数）';

  @override
  String get pkOurCartons => '自社の段ボール';

  @override
  String get pkCaseHint =>
      '商品ごとに、元箱に何個入るか・箱のサイズ・満杯の重さを登録します。箱詰め案では、入数ぶんはその元箱のまま1箱、残りを自社の段ボールに詰めます。パッキングリストをアップすると自動で覚えます（「学習」）。';

  @override
  String get pkCaseSearch => '商品名・メーカー・JAN・品番で検索';

  @override
  String get pkCaseEmpty => 'まだ登録はありません';

  @override
  String get pkCaseAdd => '元箱を登録';

  @override
  String get pkCaseSaved => '元箱を登録しました';

  @override
  String get pkCaseRetired => '元箱の登録を外しました';

  @override
  String get pkCaseRetire => '登録を外す';

  @override
  String pkLearned(int n) {
    return '学習 ×$n';
  }

  @override
  String pkCaseLearnedHint(int n) {
    return 'パッキングリストから$n回学習した値です。保存すると手で登録した値になります。';
  }

  @override
  String pkCaseQty(int n) {
    return '入数 $n';
  }

  @override
  String get pkCaseQtyLabel => '入数（1箱の個数）';

  @override
  String get pkLength => '縦 cm';

  @override
  String get pkWidth => '横 cm';

  @override
  String get pkHeight => '高さ cm';

  @override
  String get pkCaseKg => '満杯の重さ kg';

  @override
  String pkDemandTotal(int rows, int qty) {
    return '$rows行 · 数量 $qty';
  }

  @override
  String pkChecked(int done, int all) {
    return '確認済み $done / $all 箱';
  }

  @override
  String get pkNoBoxes =>
      'まだ箱詰め案がありません。「箱詰め案を作る」で、元箱の入数と自社の段ボール（重量・容積の上限）から自動で作ります。';

  @override
  String get pkPlan => '箱詰め案を作る';

  @override
  String get pkReplan => '箱詰め案を作り直す';

  @override
  String get pkReplanQ => '箱詰め案を作り直しますか？';

  @override
  String get pkReplanBody => '今の箱（確認済みも含む）は外され、新しい案になります。';

  @override
  String pkPlanned(int n) {
    return '$n箱の箱詰め案を作りました';
  }

  @override
  String get pkLabels => 'ラベルを印刷';

  @override
  String get pkLabel => 'この箱のラベル';

  @override
  String get pkMakeList => 'パッキングリストを作る';

  @override
  String pkListMade(String name) {
    return 'パッキングリストを作りました: $name';
  }

  @override
  String get pkDiffNone => '出荷明細の数量と合っています';

  @override
  String pkDiffSome(int n) {
    return '出荷明細と合わない品目: $n';
  }

  @override
  String pkDiffRow(String name, int asked, int packed) {
    return '$name: 明細 $asked / 箱 $packed';
  }

  @override
  String get pkScan => 'JANをスキャン';

  @override
  String pkScanHint(String box) {
    return '詰めている箱: $box（箱をタップで切り替え）';
  }

  @override
  String pkScanNotHere(String jan) {
    return 'JAN $jan はどの箱にもありません';
  }

  @override
  String pkScanOtherBox(String box) {
    return '$box の品目です';
  }

  @override
  String pkEst(String kg) {
    return '計算 $kg kg';
  }

  @override
  String get pkBoxDone => '確認';

  @override
  String get pkCartonPick => '箱を選ぶ';

  @override
  String get pkOwnCase => 'メーカーの元箱';

  @override
  String get pkWeighed => '実測重量';

  @override
  String pkOff(int pct) {
    return '計算と$pct%違います';
  }

  @override
  String get pkQuantity => '数量';

  @override
  String get obHubPackingLists => 'パッキングリスト';

  @override
  String get obHubBoxes => '段ボール';

  @override
  String get ofPacking => '梱包・パッキングリスト';

  @override
  String pkDetailRead(String sheet, int n) {
    return '明細シート「$sheet」: $n行（改善版にも明細シートとして入れ、数量を照合します）';
  }

  @override
  String get featMenuVisibility => '表示設定';

  @override
  String get featMenuVisibilityDesc =>
      'システム管理者・責任者・一般ユーザーごとに、見えるメニューと金額の表示を決めます';

  @override
  String get tierAdmin => 'システム管理者';

  @override
  String get tierManager => '責任者';

  @override
  String get tierUser => '一般ユーザー';

  @override
  String userMgmtTier(String tier) {
    return '区分: $tier';
  }

  @override
  String get mvSaved => '表示設定を保存しました';

  @override
  String get mvDefaults => 'おすすめに戻す';

  @override
  String get mvHint =>
      'チェックしたメニューだけがその区分のユーザーに表示されます。システム管理者には常にすべて表示されます。表示しても、使えるかどうかは役割（権限）で決まります。';

  @override
  String get mvTierAdmin => 'システム管理者: システム管理者・会社管理者の役割（すべて表示、この設定を変更できる）';

  @override
  String get mvTierManager => '責任者: 倉庫責任者・在庫管理・購買・営業';

  @override
  String get mvTierUser =>
      '一般ユーザー: それ以外（現場スタッフ・入荷・検品・棚入れ・ピッキング・梱包・出荷・閲覧）— 初期設定は現場作業のみ';

  @override
  String get mvContent => '内容';

  @override
  String get mvPrices => '仕入れ値・金額';

  @override
  String get mvPricesHint => '商品詳細の仕入れ値、出庫カレンダー・出庫詳細の単価と金額';

  @override
  String get umAdd => 'ユーザーを追加';

  @override
  String get umAddHint =>
      'メールアドレスと区分（一般ユーザー・責任者・システム管理者）を1行に1人ずつ。表（Excel・スプレッドシート）からそのまま貼り付けられます。区分が無い行は「一般ユーザー」になります。';

  @override
  String get umAddRoles =>
      '一般ユーザー＝現場スタッフ（入荷・検品・棚入れ・ピッキング・梱包・出荷・在庫調整）、責任者＝倉庫責任者など、システム管理者＝すべての機能と設定。倉庫はすべて割り当てます（あとで変更できます）。';

  @override
  String umAddN(int n) {
    return '$n人を登録';
  }

  @override
  String get umResultsTitle => '登録の結果';

  @override
  String get umCreated => '作成';

  @override
  String get umExisting => '既存（役割を追加）';

  @override
  String get umResetDone => '変更';

  @override
  String umFailed(String e) {
    return '失敗: $e';
  }

  @override
  String get umPasswordOnce => '仮パスワードはこの画面でしか表示されません。閉じる前にコピーして本人に渡してください。';

  @override
  String get umAfterHint =>
      '本人はメールアドレスと仮パスワードでログインし、左下のアイコン（人のマーク）から自分のパスワードに変更できます。メールは送信されません。';

  @override
  String get umCopy => 'すべてコピー';

  @override
  String get umCopied => 'コピーしました（メール・区分・仮パスワード）';

  @override
  String get umClose => '閉じる';

  @override
  String get umReset => 'パスワードを変更（システム管理者）';

  @override
  String umResetQ(String email) {
    return '$email のパスワードを再発行しますか？';
  }

  @override
  String get umResetBody =>
      '保存すると今のパスワードは使えなくなります。新しいパスワードは次の画面でもう一度表示され、コピーできます。';

  @override
  String get pwChange => 'パスワードを変更';

  @override
  String get pwNew => '新しいパスワード';

  @override
  String get pwAgain => 'もう一度';

  @override
  String get pwRule => '8文字以上';

  @override
  String get pwTooShort => '8文字以上にしてください';

  @override
  String get pwMismatch => '2つのパスワードが違います';

  @override
  String get pwChanged => 'パスワードを変更しました';

  @override
  String umSetTitle(String email) {
    return '$email のパスワード';
  }

  @override
  String get umSetHint =>
      '今のパスワードは安全のため元に戻せない形で保存されていて、システム管理者でも見ることはできません。新しいパスワードを決めて上書きします。';

  @override
  String get umSetOwn => '自分で決める';

  @override
  String get umSetAuto => '自動で作る';

  @override
  String get umSetAutoHint => '12文字の仮パスワードを作ります（紛らわしい文字は使いません）。';

  @override
  String get umSetShow => '表示する';

  @override
  String get umSetHide => '隠す';

  @override
  String get umSetSave => 'このパスワードにする';

  @override
  String get shUnplanned => '予定外の入荷';

  @override
  String shNoInvoice(String reason) {
    return '請求書なし: $reason';
  }

  @override
  String get shInvoiced => '請求書あり';

  @override
  String get shWaitingInvoice => '請求書待ち';

  @override
  String get tbSource => '出庫する倉庫';

  @override
  String get tbDestination => '入庫する倉庫';

  @override
  String get tbSwap => '入れ替える';

  @override
  String get tbHint =>
      '左（出庫する倉庫の在庫）から右へ商品をドラッグするか「→」を押すと、移動する商品に入ります。出荷明細などのファイル（JANまたは品番と数量）を読み込んでまとめて入れることもできます。';

  @override
  String get tbSearch => '商品名・メーカー・JAN・品番で検索';

  @override
  String get tbSourceEmpty => 'この倉庫に在庫のある商品はありません';

  @override
  String tbOnHand(int n) {
    return '在庫 $n';
  }

  @override
  String get tbMoveThis => '移動する商品に入れる';

  @override
  String get tbDropHere => 'ここに商品をドラッグ';

  @override
  String tbSourcePanel(String name) {
    return '出庫: $name（在庫）';
  }

  @override
  String tbDestinationPanel(String name, int lines, int qty) {
    return '入庫: $name へ移動する商品 $lines品目・$qty個';
  }

  @override
  String get tbFile => 'ファイルから読み込む';

  @override
  String tbFileFailed(String e) {
    return 'ファイルを読めませんでした: $e';
  }

  @override
  String get tbFileEmpty => 'JAN（または品番）と数量のある行が見つかりませんでした';

  @override
  String tbFileRead(int n) {
    return 'ファイルから$n行を入れました';
  }

  @override
  String tbFileReadMissing(int n, int missing, String list) {
    return '$n行を入れました。商品が見つからない行: $missing（$list）';
  }

  @override
  String tbOver(int n) {
    return '在庫 $n を超えています';
  }

  @override
  String get tbRemove => '外す';

  @override
  String get tlAll => 'すべて';

  @override
  String get tlOpen => '準備中';

  @override
  String get tlInTransit => '輸送中・入庫中';

  @override
  String get tlDone => '完了';

  @override
  String get tlClosed => '取消・却下';

  @override
  String get tlSearch => '移動番号・倉庫・備考で検索';

  @override
  String get tlNone => '該当する移動はありません';

  @override
  String tlOutgoing(String name) {
    return '$name から出す（出庫）';
  }

  @override
  String tlIncoming(String name) {
    return '$name に入る（入庫）';
  }

  @override
  String get ofUndecided => '未定';

  @override
  String get ofBackToUndecided => '未定に戻す';

  @override
  String get ofMadeUndecided => '出庫予定日を未定にしました';

  @override
  String get ofSetDay => '出庫予定日を決める';

  @override
  String ofUndecidedTitle(int n) {
    return '出庫日 未定 $n件';
  }

  @override
  String get ofUndecidedHint =>
      '出庫予定日がまだ決まっていない出荷明細です。行をクリックすると開いて、中身・倉庫・出荷先などを編集できます。日が決まったら「出庫予定日を決める」でカレンダーに載ります。';

  @override
  String ofUndecidedMore(int n) {
    return 'ほか $n件';
  }

  @override
  String get obHelpFile =>
      '営業から届いた出荷明細（明细のExcel）を取り込み、在庫の商品と照合して出庫予定（または今すぐ出庫）として登録します。普段の出荷はここから。';

  @override
  String get obHelpProxy => '在庫を持たない直送・出荷代行の記録。倉庫の在庫は動かさず、誰の依頼で何を出したかだけ残します。';

  @override
  String get obHelpCards =>
      '出荷先の会社名・住所・電話・税番号・港など、輸出書類に必要な情報をカードにして保管。出荷明細を登録するときに選びます。';

  @override
  String get obHelpPacking => '受注した注文を箱に詰めて送る作業（出荷指示）。箱ごとの中身と重さを記録し、ラベルを印刷します。';

  @override
  String get obHelpPackingLists =>
      'パッキングリストの保管庫。自分で作ったリストをアップするとAIが見やすい形式に直し、原本と改善版の両方を残します。';

  @override
  String get obHelpBoxes =>
      '自社の段ボール（S/M/Lなど）のサイズ・空箱の重さ・耐荷重の登録。箱詰め案と総重量の見積もりに使います。';

  @override
  String get obHelpProposal => '在庫から出荷の案を作ります（どの商品をどれだけ出せるか）。';

  @override
  String get sfHelpImport => '仕入先の請求書・納品書（Excel・PDF・写真）を読み込み、商品と在庫に登録します。';

  @override
  String get sfHelpOrders => '発注ごとの進み具合（入荷・検品・支払い・証憑）を一覧で確認します。';

  @override
  String get urHelpRegister => '発注や請求書がないまま届いた荷物を、納品書の写真から登録してその場で検品・入庫します。';

  @override
  String get urHelpWaiting =>
      '予定外の入荷のうち、まだ請求書と紐付いていないもの。請求書が来ないもの（サンプル等）は「請求書なしで完了」にします。';

  @override
  String get wmHelpCalendar => '日付ごとのメモ。カレンダーで書いた日を見返せます。';

  @override
  String get wmHelpBoard => '掲示板。全員に知らせたいことを貼っておく場所です。';

  @override
  String get adjHelpProducts => '商品を選んで在庫を増減します（破損・紛失・見つかった等の理由つき）。';

  @override
  String get adjHelpHistory => 'これまでの在庫調整の記録（いつ・誰が・何個・理由）。';

  @override
  String get ofCurrencyJudging => 'AIが単価の通貨（円・元）を確認しています…';

  @override
  String ofCurrencyFound(int cny, int all) {
    return '人民元と判断した行: $cny / $all';
  }

  @override
  String ofCurrencyUnsure(int n) {
    return '確信の低い行: $n';
  }

  @override
  String get ofFxLabel => '1元 =';

  @override
  String get ofCurrencyAllJpy => 'すべて円';

  @override
  String get ofCurrencyAllCny => 'すべて元';

  @override
  String get ofCurrencyTapHint =>
      '単価をタップすると円⇄元を切り替えられます。通貨は行ごとに記録され、損益計算で円か元にそろえて使います。';

  @override
  String ofFxShown(String rate) {
    return '1元 = $rate円';
  }

  @override
  String ofSummaryNeed(int n, int rows) {
    return '不足（入荷が必要） $n個（$rows行）';
  }

  @override
  String ofNeedTag(int n) {
    return '不足 $n';
  }

  @override
  String ofFilterNeed(int n) {
    return '不足 $n';
  }

  @override
  String get ofProposalOpen => '入荷の提案を開く';

  @override
  String get ofProposalDownload => '入荷の提案（Excel）';

  @override
  String get ofIncludeAll => '表示中の行をすべて対象にする／すべて外す';

  @override
  String get ofTableDownload => 'この表をExcelで保存';

  @override
  String get ofTableDownloadHelp =>
      '読み込んだ明細に、照合結果（対象・状態・対応・在庫・出庫数・不足）と式（合計・総重量）を加えた改善版です。手入力の行もそのまま入ります。';

  @override
  String get ofImprovedSuffix => '照合済み';

  @override
  String sfPbNoJanRow(int row, String detail) {
    return '$row行目: JANがありません（$detail）';
  }

  @override
  String get sfLeftOutOpen => '元のファイルと並べて見る・直す';

  @override
  String get sfLeftOutHint =>
      '入れない行も元のファイルにはそのまま残っています。「元のファイルと並べて見る・直す」で元の表と並べ、JANや数量を書き足すと取り込めます。';

  @override
  String sfDetailCode(String v) {
    return '品番 $v';
  }

  @override
  String sfDetailQty(String v) {
    return '数量 $v';
  }

  @override
  String get sfMarkedOriginal => '読めなかった所に印をつけたファイル';

  @override
  String get sfMarkedHelp =>
      '元のファイルに、読み込めなかった行の印をつけて返します。Excel・CSVは行を赤く塗って右端に理由を書き、PDFは行を赤い枠で囲みます（点線はAIが場所を推定した行）。';

  @override
  String get sfMarkedHeading => '取り込めなかった理由';

  @override
  String sfMarkedSaved(String name) {
    return '$name を保存しました（読めなかった行を赤く塗り、右端に理由を書きました）';
  }

  @override
  String sfMarkedPdfDone(int marked, int missing) {
    return '$marked行を赤い枠で囲みました。場所が分からなかった行: $missing';
  }

  @override
  String get sfMarking => '印をつけています…';

  @override
  String get sfMarkedSuffix => '読めなかった行';

  @override
  String get ofOriginal => '読み込んだファイル';

  @override
  String get ofOriginalHide => '元のファイルを隠す';

  @override
  String get ofOriginalShow => '元のファイルを並べて表示';

  @override
  String ofOriginalLegend(int n) {
    return '赤い行：商品ライブラリーと照合できない行（$n）';
  }

  @override
  String get ofUndecidedBannerTitle => '出庫予定日がまだ決まっていません（未定）';

  @override
  String get ofUndecidedBannerBody =>
      '「出庫予定日を決める」で出庫カレンダーのその日に載ります。在庫はまだ動きません。実際に倉庫から出したら「出庫した（在庫から引く）」を押します。';

  @override
  String get ofUndecidedConfirmNote =>
      '出庫予定日は未定のままです。下で実際に出した日を選んでください（はじめは今日）。';

  @override
  String get ofUndecidedButtonHint =>
      '出庫日はまだ決まっていません。押すと日程を入れられます（あとから入れることもできます）。';

  @override
  String get ofStockZeroHint =>
      '商品ライブラリーにない商品なので、在庫はありません。数量の全部が不足（入荷が必要）になります。';

  @override
  String get ofColCanShip => '在庫から出せる数';

  @override
  String get ofPickWarehouse => '出庫する倉庫';

  @override
  String get ofPickWarehouseHint => '選んでください';

  @override
  String get ofNeedsWarehouseBody =>
      '出庫する倉庫を選んでください。選ぶと、その倉庫の商品ライブラリー・在庫と照合し、出庫予定を登録できるようになります（画面右上が「すべての倉庫」のため）。';

  @override
  String ofCurrencyButton(String what) {
    return '価格の通貨: $what';
  }

  @override
  String get ofCurrencyAllUsd => 'すべてドル';

  @override
  String get ofCurrencyRowHint => '1行だけ変えるときは、表の単価を押すと円⇄元が切り替わります。';

  @override
  String get ofCurrencyCellHint => '押すと円⇄元を切り替えます';

  @override
  String get ofCurrencyTitle => '価格の通貨';

  @override
  String get ofCurrencyAllRows => 'すべての行を';

  @override
  String get ofCurrencyDone => '確定';

  @override
  String get ofFxHint => 'レートを入れると、表の単価・合計の下にもう一方の通貨での金額（≈）が出ます。';

  @override
  String ofWarehouseFrom(String name) {
    return '出庫元の倉庫: $name';
  }

  @override
  String get ofWarehouseChange => '倉庫を変える';

  @override
  String get ofWarehouseChangeQ => '出庫元の倉庫を選ぶ';

  @override
  String get ofWarehouseChangeBody =>
      'まだ在庫は動いていないので、倉庫を変えても在庫はそのままです。出庫を確定したときに、選んだ倉庫の在庫から出ます。';

  @override
  String ofWarehouseChanged(String name) {
    return '出庫元の倉庫を「$name」にしました';
  }

  @override
  String get ofWarehouseFixed =>
      '出庫済みのため倉庫は変えられません。変えるときは出庫を取り消してから登録し直してください。';

  @override
  String get pkEstTitle => '総重量の見積もり（船便・航空便の連絡用）';

  @override
  String get pkEstHint =>
      '商品の重さ × 数量に、ダンボールと梱包材の重さを足した見積もりです。実際のパッキングリストは、梱包が終わってからファイルで追加します。';

  @override
  String get pkEstProducts => '商品の重量';

  @override
  String pkEstUnknown(int n, int qty) {
    return '重さが分からない行: $n（数量 $qty）。商品ライブラリーに重さを入れると加わります。';
  }

  @override
  String get pkEstCartonCount => 'ダンボールの数';

  @override
  String get pkEstCartonKg => '1箱の重さ';

  @override
  String get pkEstMaterialKg => '梱包材の重さ（合計）';

  @override
  String pkEstCartons(String n, String kg) {
    return 'ダンボール $n箱 × $kg kg';
  }

  @override
  String get pkEstMaterial => '梱包材';

  @override
  String get pkEstTotal => '総重量（見積もり）';

  @override
  String get pkEstUndecided => '未定';

  @override
  String get pkEstSave => '見積もりを保存';

  @override
  String get pkEstSaved => '総重量の見積もりを保存しました';

  @override
  String get pkEstClear => '未定に戻す';

  @override
  String get pkEstSuggest => '箱数の目安を出す';

  @override
  String pkEstSuggested(int n) {
    return '目安: $n箱（元箱の入数と段ボールの大きさ・重さの上限から）';
  }

  @override
  String get pkEstUnsaved => '保存されていない変更があります';

  @override
  String get pkBoxesTitle => '箱詰め（現場での確認・任意）';

  @override
  String get pkBoxesUndecided =>
      '箱詰め: 未定。実際のパッキングリストは梱包後にファイルで追加してください。現場で箱ごとに中身を確認したいときだけ「箱詰め案を作る」を使います。';

  @override
  String get pkBoxesClear => '箱詰め案を外して未定に戻す';

  @override
  String get pkBoxesClearQ => '箱詰め案を外しますか？';

  @override
  String pkBoxesClearBody(int n) {
    return '$n箱の案を外し、箱詰めを未定に戻します。総重量の見積もりはそのまま残ります。';
  }

  @override
  String get pkBoxesCleared => '箱詰めを未定に戻しました';

  @override
  String ofEstTotal(String kg) {
    return '総重量の見積もり $kg kg';
  }

  @override
  String get obHubUndecided => '出庫日 未定';

  @override
  String get obHelpUndecided =>
      '出庫日がまだ決まっていない出荷明細・在庫外出荷の一覧。開いて倉庫・出荷先・総重量の見積もりなどを直したり、日程を入れたりできます。';

  @override
  String ofUdTitle(int n) {
    return '出庫日がまだ決まっていない出庫 $n件';
  }

  @override
  String get ofUdEmpty => '出庫日が未定の出庫はありません';

  @override
  String get ofUdAllWarehouses => 'すべての倉庫';

  @override
  String get ofUdKindAll => 'すべて';

  @override
  String get ofUdKindStock => '出荷明細';

  @override
  String get ofUdOpen => '開いて編集';

  @override
  String ofUdCreated(String name, String at) {
    return '$name・$at 登録';
  }

  @override
  String get ofPackingWeight => '梱包・総重量';

  @override
  String get ofUdPacking => '総重量';

  @override
  String get ofConfirmCheck => '荷物が倉庫を出たことを確認しました';

  @override
  String ofConfirmEarly(String day) {
    return '出庫予定日（$day）より前の日です。予定より早く出した場合だけ記録してください。';
  }

  @override
  String get ofStatusPlanned => 'まだ倉庫から出ていません';

  @override
  String ofStatusShipped(String day, String name, String at) {
    return '出庫済み $day（$name が $at に記録）';
  }

  @override
  String get ofErrShipDayFuture => '未来の日付では出庫済みにできません。実際に出した日を選んでください。';

  @override
  String ofKeptHint(int onHand, int kept) {
    return '在庫 $onHand のうち $kept は、登録済みの出庫予定や受注でキープ（引当）されています。表示しているのは残りの数です。';
  }

  @override
  String ofKeptShort(int kept) {
    return 'キープ $kept';
  }

  @override
  String ofAutoReady(String day) {
    return '在庫はそろっています。予定日（$day）の翌日に自動で出庫済みになり、在庫が減ります。それまでこの数をキープしています。';
  }

  @override
  String get ofAutoUndecided => '出庫予定日が決まるまで、自動では出庫済みになりません。この数はキープしています。';

  @override
  String ofShortTitle(int n, int qty) {
    return '在庫が足りない商品が $n 品目あります（不足 $qty）。そろうまで自動で出庫済みになりません。';
  }

  @override
  String ofShortHeld(String day) {
    return '予定日（$day）を過ぎましたが、在庫が足りないため出庫済みにしていません。入荷を待つか、出庫予定日を変えてください。';
  }

  @override
  String ofShortRow(String name, int needed, int onHand, int kept, int short) {
    return '$name: 必要 $needed ／ 在庫 $onHand（先の予定でキープ $kept）／ 不足 $short';
  }

  @override
  String ofConfirmShortNote(int qty) {
    return '在庫が足りない商品があります（不足 $qty）。このまま記録すると、足りない分は不足として残ります。';
  }

  @override
  String ofStatusAutoShipped(String day, String at) {
    return '出庫済み $day（予定日の翌日に自動で記録 $at）';
  }

  @override
  String get ofBackToPlan => '出庫予定に戻す（実際は出ていない）';

  @override
  String get ofBackToPlanQ => '出庫予定に戻しますか？';

  @override
  String get ofBackToPlanBody =>
      '実際にはまだ倉庫から出ていない場合に使います。減らした在庫を戻し、出庫予定（出庫予定日は未定）に戻して、またキープします。';

  @override
  String ofBackToPlanDone(int n) {
    return '出庫予定に戻しました（$n個を在庫に戻しました）';
  }

  @override
  String get ofErrNotShipped => 'この出庫は出庫済みではありません';

  @override
  String get ofOverdueBadge => '要確認';

  @override
  String get ofOverdueHint => '予定日を過ぎても出庫済みになっていません（在庫不足など）';

  @override
  String get obHubShipments => '出庫';

  @override
  String get obHelpShipments =>
      '出庫の一覧。カレンダーで月と日を選び、出庫済み・出庫予定（日程あり）・出庫予定日 未定で絞り込めます。行をクリックすると開いて、中身・倉庫・出荷先・総重量の見積もりを直したり、日程を決めたりできます。';

  @override
  String get shStateShipped => '出庫済み';

  @override
  String get shStatePlanned => '出庫予定（日程あり）';

  @override
  String get shStateUndecided => '出庫予定日 未定';

  @override
  String get shStateUndone => '取り消し';

  @override
  String get shKindAll => '出荷明細・在庫外出荷';

  @override
  String shUndecidedHeading(int n) {
    return '出庫予定日 未定（日付なし）$n件';
  }

  @override
  String shMonthHeading(String when, int n) {
    return '$when の出庫 $n件';
  }

  @override
  String get shEmpty => '条件に合う出庫はありません';

  @override
  String get ofReplaceTitle => 'ファイルで差し替える';

  @override
  String get ofReplaceIntro =>
      '新しい出荷明細のファイルを読み込むと、今の出庫予定の中身と入れ替えます。違い（追加・外れた・数量の変わった商品）を確認してから差し替えます。';

  @override
  String ofReplaceBanner(String name, int rows, int qty) {
    return '差し替える出庫予定: $name（今は $rows行・数量 $qty）。出荷先カード・倉庫・日程・総重量の設定はそのまま残ります。';
  }

  @override
  String get ofReplaceDo => 'この内容で差し替える';

  @override
  String get ofReplaceQ => '出荷内容を差し替えますか？';

  @override
  String ofReplaceSummary(int added, int removed, int changed) {
    return '追加 $added品目・外れる $removed品目・数量が変わる $changed品目';
  }

  @override
  String get ofReplaceAdded => '追加される商品';

  @override
  String get ofReplaceRemoved => '外れる商品';

  @override
  String get ofReplaceChanged => '数量が変わる商品';

  @override
  String get ofReplaceKeeps =>
      '前の中身は記録として残ります。キープ（引当）と不足の確認は新しい中身で計算し直されます。総重量の商品の重さは自動で変わります。ダンボールの数・梱包材は「梱包・総重量」で見直してください。';

  @override
  String get ofReplaced => '出荷内容を差し替えました';

  @override
  String get ofEditLines => '中身を直す';

  @override
  String get ofEditLinesDone => '直し終わる';

  @override
  String get ofEditHint =>
      '変更はすぐ保存されます。「出荷する」のチェックを外すと、その行は出荷もキープもしません（行は残るので戻せます）。数量は数字を押して直します。総重量の商品の重さは自動で変わります。ダンボールの数・梱包材は「梱包・総重量」で見直してください。';

  @override
  String get ofLineShip => '出荷する';

  @override
  String get ofAddLine => '商品を追加';

  @override
  String get ofAddLineTitle => '追加する商品を選ぶ';

  @override
  String ofAddLineQty(String name) {
    return '$name の数量';
  }

  @override
  String get ofLineEdited => '出荷内容を直しました';

  @override
  String ofLineQtyTitle(int row) {
    return '行 $row の数量';
  }

  @override
  String get ofCurrencyEdit => '通貨・レート';

  @override
  String get ofCurrencyEditTitle => '価格の通貨とレート';

  @override
  String get ofCurrencyEditAll => 'すべての行をこの通貨にする';

  @override
  String get ofCurrencyEditKeep => '行ごとの通貨はそのまま';

  @override
  String get ofCurrencyEditRowHint =>
      '行ごとに変えるときは「中身を直す」を開き、価格の数字を押すと 円 → 元 → ドル と切り替わります。';

  @override
  String get ofCurrencySaved => '通貨とレートを保存しました';

  @override
  String get ofErrNotEditable =>
      'この出庫は出庫済みか取り消し済みのため、中身を直せません。直すときは「出庫予定に戻す」を使ってください。';

  @override
  String get obChooseFirst => '先に商品をチェックで選んでください';

  @override
  String get obCreateQ => '出庫予定として登録しますか？';

  @override
  String obCreateBody(int n, int qty, String day) {
    return '$n品目・合計 $qty個を、出庫予定日「$day」で登録します。在庫はキープされ、実際に出したときに「出庫した」で在庫から引きます。';
  }

  @override
  String obOverWarn(int n) {
    return '出せる数を超えている商品が $n 品目あります（不足として表示されます）';
  }

  @override
  String obProposalName(String when) {
    return '出荷の提案 $when';
  }

  @override
  String obCreatedPlan(int n) {
    return '$n品目を出庫予定として登録しました';
  }

  @override
  String get obCreatedPlanTitle => '出庫予定として登録しました';

  @override
  String get obCreatedPlanBody =>
      '出荷手配 › 出庫 と出庫カレンダーに出ます。開くと、中身の直し・出荷先カード・梱包と総重量・出庫予定日を決められます。';

  @override
  String get obOpenPlan => '出庫予定を開く';

  @override
  String obProposeChosen(int n) {
    return '選んだ$n品目に入れる';
  }

  @override
  String get obFillFree => '出せる数ぜんぶ';

  @override
  String get obChooseHint => 'チェックした商品にだけ入ります。数量を手で入れた商品は自動でチェックされます。';

  @override
  String get obMakerAll => 'すべてのメーカー';

  @override
  String get obOnlyStock => '在庫があるものだけ';

  @override
  String obOnlySelected(int n) {
    return '選んだものだけ（$n）';
  }

  @override
  String obCheckAllHint(int n) {
    return '表示中の$n品目をすべて選ぶ／外す（Shiftを押しながらチェックで範囲選択）';
  }

  @override
  String get obNoProducts => '商品ライブラリーに商品がありません';

  @override
  String obStockKeepLine(int onHand, int kept, int free) {
    return '在庫 $onHand・キープ $kept・出せる数 $free';
  }

  @override
  String get wlIntro =>
      'エンド客（下流）からの入荷の希望や、今後の計画をリストにします。リストごとに依頼元と希望時期を入れ、エンド客のファイルを読み込むか、商品ライブラリーの商品をチェックで選んで数量を決めます。進行中のリストは「まとめ」で商品ごとに合計され、在庫・キープと比べて足りない数が分かります。';

  @override
  String get wlTabLists => 'リスト';

  @override
  String get wlTabSummary => 'まとめ';

  @override
  String wlShowClosed(int n) {
    return '完了したものも表示（$n）';
  }

  @override
  String get wlNoCustomer => '（依頼元なし）';

  @override
  String get wlWantedNone => '希望時期 未定';

  @override
  String get wlWantedBy => '希望時期（押して決める）';

  @override
  String wlWantedByIs(String date) {
    return '希望時期 $date';
  }

  @override
  String get wlClosedBadge => '完了';

  @override
  String get wlCustomer => '依頼元（エンド客）';

  @override
  String get wlCustomerHint => '名前を入れるか、出荷先カードから選ぶ';

  @override
  String get wlCustomerCard => '出荷先カードから選ぶ';

  @override
  String get wlClose => '完了にする';

  @override
  String get wlReopen => '進行中に戻す';

  @override
  String get wlClosed => '完了にしました（まとめから外れます）';

  @override
  String get wlReopened => '進行中に戻しました';

  @override
  String get wlSummaryIntro =>
      '進行中のリストを商品ごとに合計します。在庫・キープ（出庫予定など）と比べて、足りない数を出します。商品を押すと、どの依頼元がいつまでにいくつ希望しているかが見られます。';

  @override
  String wlShortOnly(int n) {
    return '足りないものだけ（$n）';
  }

  @override
  String wlSummaryTotals(int items, int qty, int short) {
    return '$items品目・希望 合計 $qty個・足りない $short品目';
  }

  @override
  String get wlSummaryEmpty => '進行中の入荷希望はありません';

  @override
  String wlWanted(int n) {
    return '希望 $n';
  }

  @override
  String wlShort(int n) {
    return '足りない $n';
  }

  @override
  String get wlEnough => '在庫で足りる';

  @override
  String wlCustomers(int n) {
    return '依頼元 $n件';
  }

  @override
  String wlFirstWanted(String date) {
    return 'いちばん早い希望 $date';
  }

  @override
  String get wlTabFile => 'ファイルから読み込む';

  @override
  String get wlTabLibrary => '商品ライブラリーから選ぶ';

  @override
  String get wlFileIntro =>
      'エンド客からもらった入荷希望のファイル（Excel・CSV・PDF・画像）をそのまま読み込みます。PDF・画像はAIが読み取ります。JAN・品番で商品ライブラリーと照合し、チェックした行がこのリストに入ります。ライブラリーにない商品も、手入力の商品として入ります。元のファイルと読み取り結果（Excel）はリストと一緒に保存されます。このリストは希望を記録するだけで、商品ライブラリーの在庫数は変わりません。';

  @override
  String get wlStFound => 'ライブラリーにあり';

  @override
  String get wlStNew => '未登録（手入力で入る）';

  @override
  String get wlStSeveral => '候補が複数';

  @override
  String get wlStNoQty => '数量なし';

  @override
  String wlFilterFound(int n) {
    return 'ライブラリーにあり $n';
  }

  @override
  String wlFilterNew(int n) {
    return '未登録 $n';
  }

  @override
  String wlFilterSeveral(int n) {
    return '要選択 $n';
  }

  @override
  String get wlMatchedCode => '品番で照合';

  @override
  String get wlMatchedPicked => '選んだ商品';

  @override
  String wlFileSummary(int rows, int items, int units, int fresh) {
    return '$rows行を読み込み · リストに入る $items品目・$units個（うち未登録 $fresh品目）';
  }

  @override
  String wlOriginalLegend(int n) {
    return '赤い行：リストに入らない行（$n）';
  }

  @override
  String wlSavedFile(String name) {
    return '読み込んだファイル: $name';
  }

  @override
  String get wlSavedFileView => '元のファイルを見る';

  @override
  String get wlSavedFileDownload => 'ダウンロード';

  @override
  String get wlColWish => '希望数';

  @override
  String wlFileNotKept(String why) {
    return 'ファイルは保存できませんでした: $why';
  }

  @override
  String wlFileBadge(String name) {
    return 'ファイル: $name';
  }

  @override
  String get menuMore => 'その他';

  @override
  String get obModeFreePct => '出せる数の◯%';

  @override
  String get obModeStockPct => '在庫の◯%';

  @override
  String get obModeFixed => '一律◯個';

  @override
  String get obModeAllFree => '出せる数ぜんぶ';

  @override
  String get obModeFreePctHint => '出せる数（在庫 − キープ）に対する割合です。';

  @override
  String get obModeStockPctHint => '在庫に対する割合です。出せる数を超えません。';

  @override
  String get obModeFixedHint => '選んだ商品に同じ数を入れます（出せる数が少ない商品はその数まで）。少ロットの出荷に。';

  @override
  String get obModeAllFreeHint => '出せる数をそのまま入れます。';

  @override
  String get obBulkQty => '個数';

  @override
  String get obInclude => '出庫リストに追加';

  @override
  String get obExclude => '出庫リストから外す';

  @override
  String get obOnlyInList => '出庫リストに入っている商品だけ';

  @override
  String obBulkApplied(int n, int units) {
    return '$n品目を出庫リストに入れました（合計 $units個）。数量は直せます。';
  }

  @override
  String get rnTitle => 'メモ・添付ファイル';

  @override
  String get rnHint => 'メモを書く（電話の内容、条件、気づいたことなど）';

  @override
  String get rnAttach => 'ファイルを添付';

  @override
  String get rnAdd => 'メモを追加';

  @override
  String get rnEmpty => 'まだメモはありません';

  @override
  String get rnEdit => '直す';

  @override
  String get rnRemove => 'メモを外す';

  @override
  String get rnRemoveQ => 'このメモを外しますか？（添付ファイルも一覧から外れます）';

  @override
  String get rnAddFile => 'ファイルを追加';

  @override
  String rnFileRemoveQ(String name) {
    return '$name を外しますか？';
  }

  @override
  String rnPending(int n) {
    return '添付するファイル $n件';
  }

  @override
  String get rnSaved => 'メモを保存しました';

  @override
  String get rnNeedText => 'メモを書くか、ファイルを選んでください';

  @override
  String get rnNotSavedYet => '保存するとメモやファイルを付けられます';

  @override
  String wlTabNotes(int n) {
    return 'メモ（$n）';
  }

  @override
  String wlNotesBadge(int n) {
    return 'メモ $n';
  }

  @override
  String get osTitle => '国外の仮想在庫';

  @override
  String get osIntro =>
      '出荷先カードごとに、弊社が出荷した記録と、出荷先（パートナー・支店など下流）から知らせてもらった最新の在庫数をまとめます。出庫のときに出荷先カードを選ぶと、出庫済みになった時点でその出荷先に記録されます。推定在庫＝最新の報告数＋報告後に出荷した数。自社の在庫とは別のDBで、自社の在庫は動きません。';

  @override
  String get osTabSites => '出荷先ごと';

  @override
  String get osTabOverview => '全出荷先の在庫';

  @override
  String get osTabTransfers => '国外倉庫（転送分）';

  @override
  String get osAddSite => '出荷先を追加';

  @override
  String get osEditSite => '拠点を直す';

  @override
  String get osKindBranch => '自社の支店';

  @override
  String get osKindPartner => 'パートナー会社';

  @override
  String get osName => '拠点名';

  @override
  String get osCountry => '国';

  @override
  String get osCity => '都市';

  @override
  String get osContact => '担当・連絡先';

  @override
  String get osNote => '備考';

  @override
  String get osNameRequired => '拠点名を入れてください';

  @override
  String get osNoSites => 'まだ拠点がありません。「拠点を追加」から始めてください。';

  @override
  String get osNoStock => 'まだ在庫の報告がありません';

  @override
  String osLatest(String date, int n, String units) {
    return '$date 時点 · $n品目・$units';
  }

  @override
  String get osArchive => '使わない拠点にする';

  @override
  String get osUnarchive => '使う拠点に戻す';

  @override
  String get osShowArchived => '使わない拠点も表示';

  @override
  String get osArchivedBadge => '使っていない';

  @override
  String get osTabStock => '最新の報告';

  @override
  String get osTabImport => '報告を読み込む';

  @override
  String get osTabHistory => '報告の履歴';

  @override
  String get osAsOf => '在庫の日付';

  @override
  String osAsOfIs(String date) {
    return '在庫の日付: $date';
  }

  @override
  String get osImportIntro =>
      '出荷先（下流）から届いた最新の在庫数のファイル（Excel・CSV・PDF・写真）を読み込みます。Excel・CSVは列で読み取り（分からない見出しはAIが判定）、PDF・写真はAIが読み取ります。左の元のファイルと見比べて、チェックした行を「在庫の報告」として登録します。元のファイルと読み取り結果（Excel）は証拠として残ります。報告に載っていない商品は0として扱います。';

  @override
  String get osPick => 'ファイルを選ぶ（Excel・CSV・PDF・写真）';

  @override
  String get osAiReading => 'AIが読み取っています…';

  @override
  String get osAiColumns => 'AIで列を判定';

  @override
  String osAiColumnsDone(int n) {
    return 'AIが列を判定しました（$n列）';
  }

  @override
  String get osReadByAi => 'AIで読み取り';

  @override
  String get osReadBySheet => '列で読み取り';

  @override
  String osAiFailed(String why) {
    return 'AIで読み取れませんでした: $why';
  }

  @override
  String osRows(int n, int on, String units) {
    return '$n行を読み取り · 登録する $on行・合計 $units';
  }

  @override
  String osRegister(int n) {
    return '在庫の報告として登録（$n行）';
  }

  @override
  String osRegistered(String site, int n) {
    return '$site の在庫を登録しました（$n行）';
  }

  @override
  String get osOursBadge => '自社ライブラリーにあり';

  @override
  String get osColName => '商品名';

  @override
  String get osColQty => '数量';

  @override
  String get osColSites => '拠点ごと';

  @override
  String get osColTotal => '合計';

  @override
  String get osSearch => '商品名・JAN・品番・メーカーで検索';

  @override
  String get osOverviewEmpty => '在庫のある拠点がまだありません';

  @override
  String get osUndo => 'この読み込みを取り消す';

  @override
  String osUndoQ(String date) {
    return '$date 時点の読み込みを取り消しますか？（その前の読み込みがこの拠点の在庫に戻ります）';
  }

  @override
  String get osUndone => '取り消し済み';

  @override
  String get osNow => '現在の在庫';

  @override
  String get osFileView => '元のファイル';

  @override
  String get osQtyEdit => '数量を直す';

  @override
  String get osSaved => '拠点を保存しました';

  @override
  String get rdReadResult => '読み取り結果（Excel）';

  @override
  String get rdSuffix => '読み取り結果';

  @override
  String get rdAiReading => 'AIがファイルを読み取っています…';

  @override
  String rdAiFailed(String why) {
    return 'AIで読み取れませんでした: $why';
  }

  @override
  String get rdByAi => 'AIで読み取り（PDF・画像）';

  @override
  String rdNotKept(String why) {
    return '読み取り結果のExcelを保存できませんでした: $why';
  }

  @override
  String get wlNoStockChange =>
      'このリストは希望を記録するだけです。商品ライブラリーの在庫数や引当は変わりません（在庫の数は参考として表示しています）。';

  @override
  String get wlReadIncluded => '対象';

  @override
  String get osNoReport => '報告なし';

  @override
  String get osDefaultBadge => 'デフォルト';

  @override
  String osCardIs(String name) {
    return '出荷先カード: $name';
  }

  @override
  String osShippedLine(int n, String units) {
    return '出荷 $n回・$units';
  }

  @override
  String osLastShipped(String date) {
    return '最終出荷 $date';
  }

  @override
  String osEstimateLine(int n, String units) {
    return '推定在庫 $n品目・$units';
  }

  @override
  String get osTabEstimate => '推定在庫';

  @override
  String get osTabShipments => '出荷の記録';

  @override
  String get osTabTrend => '推移・分析';

  @override
  String get osColShippedTotal => '出荷累計';

  @override
  String get osColReported => '最終報告';

  @override
  String get osColSince => '報告後の出荷';

  @override
  String get osColEstimate => '推定在庫';

  @override
  String get osEstimateHelp =>
      '推定在庫＝最新の報告数＋報告日より後に出荷した数（報告がまだなら出荷累計）。報告に載っていない商品は0として扱います。報告日より後の出荷には、まだ届いていない輸送中の分も入ります。';

  @override
  String osEstimateTotal(int n, String units) {
    return '$n品目・合計 $units';
  }

  @override
  String get osNoShipments =>
      'この出荷先に出庫済みの出荷はまだありません。出庫のときにこの出荷先カードを選ぶと、出庫済みになった時点でここに記録されます。';

  @override
  String osShipmentsTotal(int n, String units) {
    return '出荷 $n回・合計 $units';
  }

  @override
  String get osOpenOutbound => '出庫を開く';

  @override
  String get osByProduct => '商品別';

  @override
  String get osByMaker => 'メーカー別';

  @override
  String get osTrendEmpty => 'まだ出荷も報告もありません';

  @override
  String get osTrendHelp =>
      '出荷すると在庫が増え、報告があるとその数になります。報告と報告の間で「期首＋出荷−期末」を「減った数」（売れた・使われた数）として計算し、月ごとに日割りで配分します。';

  @override
  String get osTrendLegend => '線は推定在庫。オレンジの点は報告のあった日です。';

  @override
  String osShippedOn(String name) {
    return '出荷: $name';
  }

  @override
  String osReportedOn(String name) {
    return '報告: $name';
  }

  @override
  String get osPeriods => '報告の間に減った数';

  @override
  String get osPeriodsNone => '在庫の報告が入ると計算できます';

  @override
  String get osPeriod => '期間';

  @override
  String get osColStart => '期首';

  @override
  String get osColShippedIn => '期間中の出荷';

  @override
  String get osColEnd => '期末（報告）';

  @override
  String get osColUsed => '減った数';

  @override
  String get osColPerMonth => '月あたり';

  @override
  String get osMonthly => '月ごとの減り（日割り）';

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
  String get ofCardRequiredNote => '出荷先カードを選ぶまで「出庫した」は押せません。夜の自動出庫もしません。';

  @override
  String get ofConfirmCard => '出荷先カード';

  @override
  String get ofConfirmCardNone => '未選択（出庫には必須）';

  @override
  String get ofPostNeedsCard => '出庫するには出荷先カードを選んでください（出庫予定として登録するなら後で選べます）。';

  @override
  String get ofCardRequiredHint => '出庫には出荷先カードが必須です';

  @override
  String get ofEditCardLabel => '出荷先';

  @override
  String get ofNoCardTag => '出荷先カード未選択';

  @override
  String get pfTitle => '月ごとの収益（すべての出荷から）';

  @override
  String get pfHelp =>
      '出庫済みのすべての出荷明細（在庫外出荷も含む）について、出荷した額（税抜）から、その日の仕入値を引いて月ごとに足しています。仕入値は「仕入れ値の履歴」（取り込んだ請求書・手入力）から、出荷日以前で最も新しいもの（なければその後で最初のもの）を使います。元はその出荷明細のレートで円にします。';

  @override
  String pfPeriod(int n) {
    return '$nか月';
  }

  @override
  String get pfMeasureProfit => '収益';

  @override
  String get pfMeasureRevenue => '売上';

  @override
  String get pfMeasureCost => '費用（仕入＋手数料＋輸送費）';

  @override
  String get pfAllMakers => 'すべてのメーカー';

  @override
  String get pfSearch => '商品で絞り込む（名前・JAN）';

  @override
  String pfTotals(String revenue, String cost, String profit, String margin) {
    return '期間の合計　売上 $revenue　原価 $cost　収益 $profit　利益率 $margin';
  }

  @override
  String pfNoCost(int qty, String yen) {
    return '仕入値がわからない $qty個（売上 $yen）は収益に入れていません。商品詳細の「仕入れ値の履歴」で仕入値を入れると計算されます。';
  }

  @override
  String pfNoPrice(int qty) {
    return 'レートが決まっていない通貨の $qty個は円にできず、売上に入っていません（出荷明細の「通貨・レート」で入れられます）。';
  }

  @override
  String get pfColMonth => '月';

  @override
  String get pfColQty => '数量';

  @override
  String get pfColMargin => '利益率';

  @override
  String get pfColNoCost => '仕入値なし';

  @override
  String get pfProducts => '商品ごと（期間の合計・収益の多い順）';

  @override
  String get pfEmpty => 'この期間に出庫済みの出荷はまだありません。';

  @override
  String get pfNoPermission => '仕入値を見る権限がないため、収益は表示できません。';

  @override
  String pfTooltip(String month, String revenue, String cost, String profit) {
    return '$month\n売上 $revenue\n原価 $cost\n収益 $profit';
  }

  @override
  String pfShowMore(int n) {
    return 'ほか $n商品';
  }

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
  String get featRequirements => '必須項目の設定';

  @override
  String get featRequirementsDesc =>
      '入荷・出荷などの作業ごとに何が必須かを一覧し、システム管理者が必須の一部をゆるめられます。';

  @override
  String get rqIntro =>
      '作業ごとに、登録や出庫の前にそろっている必要があるものです。「固定」はシステムの正しさのために外せないもの、スイッチがあるものはシステム管理者が必須を外せます。外すと、その数字が抜けたまま進めるようになり、月ごとの収益などの計算からその分が漏れます。';

  @override
  String get rqOnlyAdmin => '変更できるのはシステム管理者だけです。';

  @override
  String get rqRequired => '必須';

  @override
  String get rqOptional => '任意';

  @override
  String get rqFixed => '固定';

  @override
  String get rqDefault => '初期設定';

  @override
  String rqChanged(String name, String at) {
    return '$nameが$atに変更';
  }

  @override
  String rqRelaxQ(String item) {
    return '「$item」を必須から外しますか？';
  }

  @override
  String get rqRelaxBody => '外すと、この数字がないままでも作業が進みます。月ごとの収益の計算からその分が漏れます。';

  @override
  String get rqRelax => '必須から外す';

  @override
  String rqSaved(String item, String state) {
    return '「$item」を$stateにしました';
  }

  @override
  String get rqOpReceipt => '入荷（仕入先のファイル・発注の取込）';

  @override
  String get rqOpUnplanned => '予定外の入荷';

  @override
  String get rqOpInspection => '検品';

  @override
  String get rqOpPlan => '出庫予定の登録';

  @override
  String get rqOpShip => '出庫（出庫済みにする）';

  @override
  String get rqOpProxy => '在庫外出荷';

  @override
  String get rqOpAdjust => '在庫調整・棚卸';

  @override
  String get rqReceiptPrice => '各行の仕入単価';

  @override
  String get rqReceiptPriceHint => '税抜単価（なければ税込単価、金額÷数量）。月ごとの収益の原価になります。';

  @override
  String get rqShipPrice => '各行の出荷単価';

  @override
  String get rqShipPriceHint =>
      '出荷明細の単価（なければ金額）。月ごとの収益の売上になります。出庫済みにする時と、在庫外出荷を記録する時に確かめます。';

  @override
  String get rqShipRate => '元の行のレート（1元＝?円）';

  @override
  String get rqShipRateHint => '元で書かれた行を円にするため。出荷明細の「通貨・レート」で入れます。';

  @override
  String get rqShipCard => '出荷先カード';

  @override
  String get rqShipCardHint => 'どこへ出したか。国外の仮想在庫やパッキングリスト・輸出書類が使います。';

  @override
  String get rqFixedWarehouse => '倉庫';

  @override
  String get rqFixedJan => 'JAN（商品ライブラリーにある商品だけ在庫に入る・出る）';

  @override
  String get rqFixedQty => '数量（0以上）';

  @override
  String get rqFixedUnplannedPrice => '仕入単価は後から届く請求書で決まります（請求書待ち）';

  @override
  String get rqFixedInspect => '検品完了にした数だけ在庫に入る';

  @override
  String get rqFixedPlanDay => '出庫予定日（未定でも登録できる）';

  @override
  String get rqFixedShipCheck => '「実際に倉庫から出した」のチェック';

  @override
  String get rqFixedShipDay => '出庫日は今日以前';

  @override
  String get rqFixedPrincipal => '委託先（他社の倉庫から出荷・自社の在庫は動かない）';

  @override
  String get rqFixedAdjustConfirm => '確認してから反映（取り消せない）';

  @override
  String ofSkippedRows(int n, String rows) {
    return '読み込まなかった行 $n件（$rows行目）：数量・JAN・品番のどれもないため（合計・小計・備考の行など）';
  }

  @override
  String get ofSkippedTip => '読み込まなかった行の中身';

  @override
  String get ofNoHeading => 'このシートに見出しの行が見つかりません（「JAN」「品番」「数量」などの見出しが必要です）。';

  @override
  String get ofMissingQty => '「数量」の列が見つかりません。';

  @override
  String get ofMissingJanCode => '「JAN」の列も「品番」の列も見つかりません。';

  @override
  String get ofNotUsableTail => '列の割り当てで指定するか、別のシートを選んでください。';

  @override
  String get ofNoRowsUnder => '見出しの下に、数量・JAN・品番のある行がありません。';

  @override
  String ofFileError(String reason) {
    return 'このファイルは読み込めませんでした：$reason';
  }

  @override
  String get ofFileErrorSheet =>
      '.xlsx・.csv として開けませんでした。壊れているか、パスワードが付いている可能性があります。Excelで開いて .xlsx で保存し直してください。';

  @override
  String ofUnpricedPlan(int n, String rows) {
    return '出荷単価がない行 $n件（$rows行目）：出庫・在庫外出荷までに単価が必要です（必須項目）。';
  }

  @override
  String ofUnpricedNow(int n, String rows) {
    return '出荷単価がない行 $n件（$rows行目）：このままでは出庫・記録できません（必須項目）。';
  }

  @override
  String sfNoPriceRows(int n) {
    return '仕入単価がない行 $n件：このままでは反映できません。ファイルに単価の列を入れるか、システム管理者が「必須項目の設定」で任意にできます。';
  }

  @override
  String sfNotItemsRows(int n, String rows) {
    return '商品ではない行 $n（$rows行目。支店名・住所・空行など。無視します）';
  }

  @override
  String rowLabel(int row, String text) {
    return '$row行目　$text';
  }

  @override
  String get pfKindAll => 'すべて';

  @override
  String get pfKindStock => '自社在庫から';

  @override
  String get pfKindProxy => '在庫外出荷';

  @override
  String get pfColBuy => '仕入原価';

  @override
  String get pfColFee => '委託手数料';

  @override
  String pfTotalsFee(String fee) {
    return '　委託手数料 $fee（費用に含む）';
  }

  @override
  String pfSplit(String stock, String proxy) {
    return '内訳　自社在庫から $stock　在庫外出荷 $proxy（手数料・輸送費を引いた後）';
  }

  @override
  String pfTooltip2(
      String month, String revenue, String cost, String fee, String profit) {
    return '$month\n売上 $revenue\n仕入原価 $cost\n委託手数料 $fee\n収益 $profit';
  }

  @override
  String get prFee => '委託手数料（円・任意）';

  @override
  String prFeeLabel(String fee) {
    return '委託手数料: $fee';
  }

  @override
  String get prFeeNone => '委託手数料: 未入力';

  @override
  String get prFeeEdit => '手数料を入れる';

  @override
  String get prFeeHint => '他社に払う出荷の手数料です。月ごとの収益で費用として引かれます（行の売上の割合で商品に振り分け）。';

  @override
  String get prFeeSaved => '委託手数料を保存しました';

  @override
  String get pfColFreight => '輸送費';

  @override
  String pfTotalsFreight(String freight) {
    return '　輸送費 $freight（費用に含む）';
  }

  @override
  String pfTooltip3(String month, String revenue, String cost, String fee,
      String freight, String profit) {
    return '$month\n売上 $revenue\n仕入原価 $cost\n委託手数料 $fee\n輸送費 $freight\n収益 $profit';
  }

  @override
  String ocFreightLabel(String amount) {
    return '輸送費: $amount';
  }

  @override
  String get ocFreightNone => '輸送費: 未入力';

  @override
  String get ocEdit => '金額・証拠';

  @override
  String get ocFreightField => '輸送費（円・税抜）';

  @override
  String get ocFeeField => '委託手数料（円・税抜）';

  @override
  String get ocFreightHint =>
      '運送会社などに払う出荷の費用です（税抜）。月ごとの収益で費用として引かれます（行の売上の割合で商品に振り分け）。出庫済みになるまでは変更できます。請求書が届いたら金額を直して、証拠を付けてください。';

  @override
  String get ocEvidence => '証拠（請求書・見積書など）';

  @override
  String get ocEvidenceNone => '証拠のファイルはまだありません';

  @override
  String get ocAddFile => 'ファイルを追加';

  @override
  String get ocOpen => '開く';

  @override
  String get ocDownload => 'ダウンロード';

  @override
  String get ocRead => '金額を読み取る';

  @override
  String get ocRemove => '外す';

  @override
  String get ocRemoveConfirm => 'この証拠を外しますか？（ファイルは記録として残ります）';

  @override
  String get ocReading => '金額を読み取っています…';

  @override
  String ocReadDone(String subtotal, String total, String used) {
    return '読み取った金額: 税抜 $subtotal／税込 $total。$usedを入れました。確認して保存してください。';
  }

  @override
  String get ocUsedSubtotal => '税抜';

  @override
  String get ocUsedTotal => '税込（税抜が見つからないため）';

  @override
  String get ocReadNone => '金額を読み取れませんでした。手で入れてください。';

  @override
  String get ocLocked => '出庫済みのため、費用と証拠を変えられるのはシステム管理者だけです。';

  @override
  String get ocAdminAfterShip => '出庫済みです。システム管理者として変更します（記録に残ります）。';

  @override
  String get ocSaved => '保存しました';

  @override
  String ocUploaded(String name) {
    return '$name を証拠に追加しました';
  }

  @override
  String ocFiles(int count) {
    return '証拠 $count件';
  }

  @override
  String get ocErrNegative => 'マイナスの金額は入れられません';

  @override
  String get ocFreightImport => '輸送費（円・税抜・任意）';

  @override
  String get ocFreightImportHint =>
      '見積の金額で構いません。出庫済みになるまでは詳細画面で直せます。請求書が届いたら金額を直し、証拠を付けてください。';

  @override
  String get ocCosts => '費用';

  @override
  String get pfMonth => '月';

  @override
  String get pfAllMonths => 'すべての月';

  @override
  String pfMonthChip(String month) {
    return '$month だけ表示中';
  }

  @override
  String pfTotalsMonth(
      String month, String revenue, String cost, String profit, String margin) {
    return '$monthの合計　売上 $revenue　原価 $cost　収益 $profit　利益率 $margin';
  }

  @override
  String get pfMonthHint => 'グラフの棒や表の月を押すと、その月だけを表示します（もう一度押すと戻ります）';

  @override
  String get pfZeroProfit =>
      '仕入値がわかる出荷がまだないため、収益の棒は0のままです。「売上」に切り替えると月ごとの売上が見えます。';

  @override
  String get groupAdministration => '管理';

  @override
  String get groupAdminOnly => 'システム管理者のみ';

  @override
  String get groupAdminOnlyHint => 'このカテゴリーはシステム管理者だけに表示され、使えます';

  @override
  String get mvAdminOnly => 'システム管理者のみ（変更できません）';

  @override
  String get reportMonth => '月';

  @override
  String get reportMonthAny => '月を指定しない（日付で選ぶ）';

  @override
  String get reportColumnFilter => '列で絞り込む';

  @override
  String get reportFilterAll => 'すべて選ぶ';

  @override
  String get reportFilterNone => 'すべて外す';

  @override
  String get reportFilterSearch => '値を検索';

  @override
  String get reportFilterApply => '絞り込む';

  @override
  String get reportFilterReset => '絞り込みを解除';

  @override
  String reportFiltered(int shown, int all) {
    return '$shown / $all 件（列で絞り込み中）';
  }

  @override
  String get reportExcel => 'Excelでダウンロード';

  @override
  String get reportPdf => 'PDFでダウンロード';

  @override
  String get reportPdfMaking => 'PDFを作っています…';

  @override
  String reportFileSaved(String name) {
    return '$name を保存しました';
  }

  @override
  String reportDocTitle(String source) {
    return '$sourceレポート';
  }

  @override
  String reportCondPeriod(String from, String to) {
    return '期間: $from 〜 $to';
  }

  @override
  String reportCondItem(String label, String value) {
    return '$label: $value';
  }

  @override
  String reportCondColumn(String column, String values) {
    return '絞り込み（$column）: $values';
  }

  @override
  String get reportPreviewHint => 'A4横で表示しています。ダウンロードするPDFも同じ形です。';

  @override
  String reportPageOf(int page, int pages) {
    return '$page / $pages';
  }

  @override
  String get reportTotal => '合計';

  @override
  String reportMadeAt(String when) {
    return '作成 $when';
  }

  @override
  String reportCount(int count) {
    return '$count件';
  }

  @override
  String get featWorkLog => '入出荷実績';

  @override
  String get featWorkLogDesc => '入荷・出庫・メモを月ごとにまとめ、A4のExcel・PDFで出す';

  @override
  String wlDocTitle(String month) {
    return '入出荷実績 $month';
  }

  @override
  String get wlKinds => '区分';

  @override
  String get wlKindReceipt => '入荷';

  @override
  String get wlKindUnplanned => '予定外の入荷';

  @override
  String get wlKindOutbound => '出庫';

  @override
  String get wlKindProxy => '在庫外出荷';

  @override
  String get wlKindMemo => 'メモ・指示';

  @override
  String get wlAmounts => '金額も載せる';

  @override
  String get wlAmountsHint => '社外に渡す記録や覚書には、金額を載せないことをおすすめします（金額は会計の画面で確認できます）';

  @override
  String wlSummary(int r, int o, int p, int m) {
    return '入荷 $r件・出庫 $o件・在庫外出荷 $p件・メモ $m件';
  }

  @override
  String get wlColDay => '日付';

  @override
  String get wlColKind => '区分';

  @override
  String get wlColWarehouse => '倉庫';

  @override
  String get wlColPartner => '仕入先・出荷先';

  @override
  String get wlColFile => 'ファイル';

  @override
  String get wlColLines => '行数';

  @override
  String get wlColQty => '数量';

  @override
  String get wlColStatus => '状態';

  @override
  String get wlColBy => '担当';

  @override
  String get wlColNote => 'メモ・指示';

  @override
  String get wlColAmount => '金額';

  @override
  String get wlStAwaiting => '検品待ち';

  @override
  String get wlStDone => '入庫済み';

  @override
  String get wlStPlanned => '出庫予定';

  @override
  String get wlStShipped => '出庫済み';

  @override
  String get wlStRecorded => '出荷済み（記録）';

  @override
  String wlCartons(int n) {
    return '$n箱';
  }

  @override
  String wlFee(String v) {
    return '手数料 $v';
  }

  @override
  String wlFreight(String v) {
    return '輸送費 $v';
  }

  @override
  String wlDocDay(String d) {
    return '書類日付 $d';
  }

  @override
  String get wlEmpty => 'この月の作業記録はありません';

  @override
  String get wlNoKinds => '区分を1つ以上選んでください';

  @override
  String wkShort(int n) {
    return '不足 $n';
  }

  @override
  String rpLast(int n) {
    return '直近$nか月';
  }

  @override
  String get rpMonths => '期間を指定（○月〜○月）…';

  @override
  String get rpDays => '日付で指定…';

  @override
  String get rpPeriod => '期間';

  @override
  String get rpAll => 'すべての期間';

  @override
  String get rpClear => '期間を戻す';

  @override
  String get rpFromMonth => '開始月';

  @override
  String get rpToMonth => '終了月';

  @override
  String get rpApply => '決定';

  @override
  String get rpMore => 'その他の条件';

  @override
  String get rpConditions => '絞り込み条件（状態・JAN・カテゴリ）…';

  @override
  String get rhTabHistory => '入出庫履歴';

  @override
  String get rhTabActivity => '入出荷実績';

  @override
  String get rhHelpHistory =>
      '商品ごとの入荷・出庫・調整の履歴（いつ・どの倉庫で・何個動いたか）。監査ログや商品の一覧も選べます';

  @override
  String get rhHelpActivity => '仕入先・出荷先ごとの入荷と出庫、倉庫のメモ・指示を月ごとにまとめた記録。月報や覚書に';

  @override
  String get reportSourceHelpStockMovements =>
      '在庫の数が変わったすべての記録（入庫・出庫・在庫調整・倉庫間移動・棚卸）。商品ごとに、いつ・どの倉庫で・変更前→変更後が分かります。いちばんよく使う履歴です';

  @override
  String get reportSourceHelpInspections => '検品の記録（納品の数と、合格・不合格の数など）';

  @override
  String get reportSourceHelpTransfers => '倉庫から倉庫への移動の指示と、その状態';

  @override
  String get reportSourceHelpShipments =>
      '出荷指示の記録（以前のしくみ）。出荷明細を取り込んで出庫したものは「入出庫履歴」と「入出荷実績」に出ます';

  @override
  String get reportSourceHelpPurchaseOrders =>
      '発注書の記録。仕入ファイルから取り込んだ入荷は「入出荷実績」に出ます';

  @override
  String get reportSourceHelpSalesOrders => '受注の記録（注文を受けた内容と状態）';

  @override
  String get reportSourceHelpWorkOrders => '流通加工（セット組みなど）の作業指示と、その状態';

  @override
  String get reportSourceHelpAuditLog => '誰が・いつ・何をしたかの操作の記録';

  @override
  String get reportSourceHelpProducts => '期間内に登録された商品の一覧（JAN・商品名・カテゴリ・状態）';

  @override
  String get reportSourcesNone => 'データを1つ以上選んでください';

  @override
  String get reportSaveHint =>
      'データ・倉庫・期間・絞り込みの組み合わせに名前を付けて残します。次からは一覧から選ぶだけで、その時点の最新のデータで作り直せます。ファイルのダウンロードと違い、中身ではなく条件を保存します';

  @override
  String get umTierPick => '区分';

  @override
  String get umTierHelpAdmin => 'システム管理者：すべての機能と、ユーザー・設定の管理';

  @override
  String get umTierHelpManager => '責任者（倉庫責任者など）：入出荷・在庫・商品・取引先・レポート';

  @override
  String get umTierHelpUser => '一般ユーザー（現場スタッフ）：入荷・検品・棚入れ・ピッキング・梱包・出荷・在庫調整';

  @override
  String get umTierConfirm => '区分を変えますか？';

  @override
  String umTierConfirmBody(String name, String from, String to) {
    return '$name さんを「$from」から「$to」にします。見えるメニューと使える機能が変わります。';
  }

  @override
  String get umTierChange => '変更する';

  @override
  String umTierChanged(String name, String to) {
    return '$name さんの区分を「$to」にしました';
  }

  @override
  String get umTierSelf => 'ご自身の区分は変えられません（システム管理者がいなくならないように）';

  @override
  String get umErrSelfAdmin => 'ご自身のシステム管理者の権限は外せません';

  @override
  String get umErrLastAdmin => 'システム管理者が1人もいなくなるため、外せません';

  @override
  String get umTierNone => '未設定';

  @override
  String get lgClassCode => '識別コード';

  @override
  String get ccBulkTitle => '識別コードをまとめて入力';

  @override
  String get ccBulkIntro =>
      '仕入先が商品のくくりごとに付けている記号（HL・BL など）を、選んだ行にまとめて入れます。空欄のまま適用すると、選んだ行の識別コードを外します。';

  @override
  String get ccInvalid => '英字（と数字）6文字までで入力してください';

  @override
  String get ccSearch => '品名・JAN・コードで絞り込み';

  @override
  String get ccPickEmpty => '空欄の行だけ';

  @override
  String ccApply(int n) {
    return '$n行に入れる';
  }

  @override
  String ccClear(int n) {
    return '$n行から外す';
  }

  @override
  String ccSaved(int n) {
    return '識別コードを$n行に保存しました';
  }

  @override
  String get reportFilterNote => '入荷時メモ';

  @override
  String get reportPick => '一覧から選ぶ';

  @override
  String get reportOnlyMovements => '入出庫履歴だけに効きます';

  @override
  String get reportNoteHelp => 'ファイルを取り込んだときに書いたメモの一部で絞り込みます（入出庫履歴だけ）';

  @override
  String get pcTitle => '商品カテゴリー';

  @override
  String get pcIntro =>
      '商品を「文房具 > 筆記具 > ボールペン > 油性」のように、大きな分類から細かい分類へ階層で分けます。階層の深さに決まりはありません。ファイルを取り込んで確認が終わると、AIが商品名・重量と一緒にカテゴリーも付けます。人が直したカテゴリーをAIが上書きすることはありません。';

  @override
  String get pcClassify => 'カテゴリーのない商品をAIで分類';

  @override
  String pcClassifying(int done, int total) {
    return '分類中 $done/$total';
  }

  @override
  String pcClassified(int n, int total) {
    return '$total件中 $n件にカテゴリーを付けました';
  }

  @override
  String get pcNothingToDo => 'カテゴリーのない商品はありません';

  @override
  String get pcRename => '名前を変える';

  @override
  String get pcNodeName => 'カテゴリー名';

  @override
  String get pcEmpty => 'まだカテゴリーがありません。取込の確認後か、上のボタンでAIが分類します。';

  @override
  String pcCount(int n) {
    return '$n件';
  }

  @override
  String get pcPathHint => '大分類 > 中分類 > 小分類（> で区切る。何段でも可）';

  @override
  String pcCategorizing(int done, int total) {
    return 'カテゴリーを分類中 $done/$total';
  }

  @override
  String get saTab => '仕入先回答';

  @override
  String get saTabHelp =>
      '仕入先から届いた「供給できるか・数量・納期」の回答書（在庫回答・納期回答）を、ファイルとメモでためておく場所です';

  @override
  String get saIntro =>
      '仕入先から届いた回答書（在庫回答・納期回答・見積など）を、ファイルとメモでためておきます。ファイルはその場で開いて確認でき、あとからダウンロードできます。どの入荷希望リストへの回答かも付けられます。';

  @override
  String get saAdd => '回答を追加';

  @override
  String get saEdit => '回答を編集';

  @override
  String get saSupplier => '仕入先';

  @override
  String get saAnsweredOn => '回答日';

  @override
  String saAnsweredAt(String day) {
    return '回答 $day';
  }

  @override
  String get saRequest => '対象の入荷希望リスト';

  @override
  String get saNoRequest => '指定しない';

  @override
  String get saTitleField => '件名';

  @override
  String get saNote => 'メモ（回答の要点・数量・納期など）';

  @override
  String get saPickFiles => 'ファイルを選ぶ';

  @override
  String get saNeedSupplier => '仕入先を入力してください';

  @override
  String get saSaved => '回答を保存しました';

  @override
  String saRemoveQ(String name) {
    return '$name の回答を削除しますか？';
  }

  @override
  String saFileRemoveQ(String name) {
    return '$name を外しますか？';
  }

  @override
  String get saSearch => '仕入先・件名・メモ・ファイル名で絞り込み';

  @override
  String get saEmpty => 'まだ回答がありません。「回答を追加」から、仕入先から届いたファイルを入れてください。';

  @override
  String get saNoMatch => '条件に合う回答はありません';

  @override
  String get saView => '開いて見る';

  @override
  String get saDownload => 'ダウンロード';

  @override
  String get saNoFiles => 'ファイルなし';

  @override
  String ntFlagJanByCode(String source) {
    return 'JANは品番から補いました（$source）。元の書類と見比べてください';
  }

  @override
  String get ntJanFromLibrary => '商品ライブラリー';

  @override
  String get ntJanFromSupplier => '仕入先の品番';

  @override
  String get ntJanFromCatalog => 'メーカーカタログ';

  @override
  String get ntJanFromHistory => '過去に確認した取込';

  @override
  String get ntJanFromWeb => 'AIのネット検索';

  @override
  String sfJanOnWeb(int done, int total) {
    return 'JANが印字されていない品番を、AIがネットで探しています $done/$total';
  }

  @override
  String get jsbWeb => 'AI';

  @override
  String get jsbLibrary => 'ライブラリ';

  @override
  String get jsbSupplier => '仕入先';

  @override
  String get jsbHistory => '過去';

  @override
  String get jsbCatalog => 'カタログ';

  @override
  String get featReadingAudit => '読み取り検査';

  @override
  String get featReadingAuditDesc =>
      '発注・予定外の入荷・出庫で読み取ったファイルの一覧と、読み取れなかった項目・読み間違い・候補が複数出た箇所の記録です（MDで保存・削除できます）。';

  @override
  String get raIntro =>
      '発注・予定外の入荷・出庫で読み取ったファイルの一覧です。読み取れなかった項目、読み間違い（人が直したもの）、候補が複数出た箇所、システムの対処で補えたもの（対処の内容つき）と補えなかったものを、ファイルごとに記録します。サーバーに保存するので、別のPCやブラウザーからも見られます。開発・改善のための記録で、商品や在庫のデータとはつながっていません。';

  @override
  String get raEmpty => 'まだ記録はありません。ファイルを読み取って問題が見つかると、ここに並びます。';

  @override
  String get raSaveAll => '表示中をMDで保存';

  @override
  String get raSaveOne => 'MDで保存';

  @override
  String get raCopy => '文章をコピー';

  @override
  String get raCopied => 'コピーしました';

  @override
  String raSaved(String name) {
    return '保存しました: $name';
  }

  @override
  String get raRemoveOne => '削除';

  @override
  String get raAllScreens => 'すべての画面';

  @override
  String get raAllKinds => 'すべての種類';

  @override
  String raShown(int shown, int total) {
    return '$shown件 / 全$total件';
  }

  @override
  String get raScreenStock => '発注（ファイル取込）';

  @override
  String get raScreenUnplanned => '予定外の入荷';

  @override
  String get raScreenOutbound => '出庫（ファイル取込）';

  @override
  String get raByAi => 'AIで読み取り（PDF・画像など）';

  @override
  String get raBySheet => '表として読み取り（Excel・CSV）';

  @override
  String get raKindMissing => '読み取れなかった';

  @override
  String get raKindMisread => '読み間違い';

  @override
  String get raKindAmbiguous => '候補が複数';

  @override
  String get raKindRemedied => '対処できた';

  @override
  String get raKindUnresolved => '対処できなかった';

  @override
  String get raKindDoubt => '要確認';

  @override
  String raKindCount(String kind, int count) {
    return '$kind $count件';
  }

  @override
  String raLine(int no) {
    return '$no行目';
  }

  @override
  String raRemedy(String text) {
    return '→ 対処: $text';
  }

  @override
  String get raFieldHeading => '見出し';

  @override
  String get raFieldRows => '行の区切り';

  @override
  String get raFieldLine => '行';

  @override
  String get raFieldFile => 'ファイル全体';

  @override
  String get raEmptyValue => '（空）';

  @override
  String raRemedyJanByCode(String source, String jan) {
    return '$sourceから品番でJANを補った（$jan）';
  }

  @override
  String raRemedyJanRestored(String jan) {
    return '崩れたJAN（指数表記など）を元の桁に戻した（$jan）';
  }

  @override
  String raRemedyQtyFromAmount(String qty) {
    return '金額 ÷ 単価で数量を出した（$qty）';
  }

  @override
  String raRemedyQtyFromCases(String qty) {
    return 'ケース数 × 入数で数量を出した（$qty）';
  }

  @override
  String get raJanNotPrinted => '書類にJANが印字されていない';

  @override
  String raHumanFilled(String value) {
    return '人が「$value」を入力';
  }

  @override
  String raCandidates(String read, String other) {
    return '読み取り「$read」／ 別の候補「$other」';
  }

  @override
  String raReadAs(String value) {
    return '読み取り「$value」';
  }

  @override
  String raRemovedRow(String text) {
    return '人がこの行を取り込みから外した（読み取り: $text）';
  }

  @override
  String get raNotRead => '読み取れず空のまま';

  @override
  String raHumanCleared(String read) {
    return '読み取り「$read」を人が消した';
  }

  @override
  String raCorrected(String read, String fixed) {
    return '読み取り「$read」→ 人が「$fixed」に修正';
  }

  @override
  String raLeftNoJan(String value) {
    return 'JANが無いまま取り込めず（読み取り: $value）';
  }

  @override
  String raLeftBadQuantity(String value) {
    return '数量が読めないまま取り込めず（読み取り: $value）';
  }

  @override
  String raAddedRow(String text) {
    return '読み取れなかった行を人が追加（$text）';
  }

  @override
  String raHeadingUnknown(String heading) {
    return 'アプリの辞書にない見出し「$heading」';
  }

  @override
  String raHeadingNotPlaced(String heading) {
    return '見出し「$heading」の意味を判断できず、この列は読まなかった';
  }

  @override
  String raNotReadAtAll(String reason) {
    return '読み取れなかった: $reason';
  }

  @override
  String raNoColumn(String column) {
    return '「$column」の列が見つからない';
  }

  @override
  String get raJanHeadingMissing => 'JANの見出しが見つからない';

  @override
  String raJanColumnGuessed(String column) {
    return '列の中身からJANの列を推定（$column列目）';
  }

  @override
  String raSkippedRow(String text) {
    return '数量・JAN・品番が無いため読まなかった行: $text';
  }

  @override
  String raJanInvalid(String raw) {
    return 'JAN欄「$raw」をJANとして読めない';
  }

  @override
  String raFoundByCode(String code) {
    return '品番「$code」で商品を特定';
  }

  @override
  String raNoJanNoCode(String code) {
    return 'JANが無く、品番「$code」に合う商品も無い';
  }

  @override
  String raSeveralProducts(String code) {
    return '品番「$code」に合う商品が複数ある';
  }

  @override
  String get raMdDate => '日時';

  @override
  String get raMdScreen => '画面';

  @override
  String get raMdReadBy => '読み方';

  @override
  String get raMdSupplier => '仕入先';

  @override
  String get raMdLines => '読み取った行数';

  @override
  String get raMdIssues => '指摘';

  @override
  String get raMdRemedy => '対処';

  @override
  String raMdAllTitle(int count) {
    return '読み取り検査（$count件）';
  }

  @override
  String get raMdExported => '出力日時';

  @override
  String get raRemoveShown => '表示中を削除';

  @override
  String get raRemoveTitle => '記録を削除';

  @override
  String raRemoveShownConfirm(int count) {
    return '表示中の$count件の記録と、読み取ったファイルを完全に削除しますか？元には戻せません。';
  }

  @override
  String get raRemoveConfirm => 'この記録と読み取ったファイルを完全に削除しますか？元には戻せません。';

  @override
  String raRemoved(int count) {
    return '$count件を削除しました';
  }

  @override
  String get raOpenFile => '元のファイル';

  @override
  String raBy(String name) {
    return '読み取った人: $name';
  }

  @override
  String get raSearchHint => 'ファイル名・仕入先で検索';

  @override
  String get ccInFile => 'このファイルのコード';

  @override
  String get ccUsedBefore => 'これまでに登録したコード';

  @override
  String raNotVerified(int count) {
    return 'AIの照合の読み取り（2回目）ができず、$count行が1回だけの読み取りのままです（長いファイルの時間切れ、またはAIの1日の上限）';
  }

  @override
  String get raPickAll => '表示中をすべて選ぶ';

  @override
  String get raPickNone => '選択を外す';

  @override
  String raPicked(int count) {
    return '$count件を選択中';
  }

  @override
  String get raSavePicked => '選択をMDで保存';

  @override
  String get raRemovePicked => '選択を削除';

  @override
  String raRemovePickedConfirm(int count) {
    return '選択した$count件の記録と、読み取ったファイルを完全に削除しますか？元には戻せません。';
  }

  @override
  String get raRemoveOld => '古い記録を削除';

  @override
  String raOlderThan(int days, int count) {
    return '$days日より前（$count件）';
  }

  @override
  String raRemoveOldConfirm(int days, int count) {
    return '$days日より前の$count件の記録と、読み取ったファイルを完全に削除しますか？元には戻せません。';
  }

  @override
  String get featErrorLog => 'エラーログ';

  @override
  String get featErrorLogDesc =>
      'システムの中で起きたエラー（サーバーとの通信の失敗、画面の表示の失敗、予期しないエラー）を記録し、あとから確認・保存・削除できます。';

  @override
  String get elIntro =>
      'アプリで起きたエラーを、起きた人・画面・時刻と一緒に自動で記録します。同じ人の同じエラーが10分以内に続いたときは1件にまとめて回数を数えます。ログインしていない間のエラーは記録しません。';

  @override
  String get elEmpty => 'この期間に記録されたエラーはありません。';

  @override
  String get elKindApi => '通信';

  @override
  String get elKindFlutter => '画面';

  @override
  String get elKindUncaught => '予期しない';

  @override
  String get elAllKinds => 'すべての種類';

  @override
  String elDays(int days) {
    return '$days日以内';
  }

  @override
  String get elAllDays => 'すべての期間';

  @override
  String get elSearchHint => '内容・画面・人で検索';

  @override
  String elShown(int shown, int total) {
    return '$shown件 / 全$total件';
  }

  @override
  String elTimes(int count) {
    return '$count回';
  }

  @override
  String get elRequest => '通信先';

  @override
  String get elPlace => '画面';

  @override
  String get elClient => '端末';

  @override
  String get elFirstAt => '最初';

  @override
  String get elDetail => '詳細';

  @override
  String get elCopy => '文章をコピー';

  @override
  String get elCopied => 'コピーしました';

  @override
  String get elSaveShown => '表示中をMDで保存';

  @override
  String get elSavePicked => '選択をMDで保存';

  @override
  String elSaved(String name) {
    return '保存しました: $name';
  }

  @override
  String get elPickAll => '表示中をすべて選ぶ';

  @override
  String get elPickNone => '選択を外す';

  @override
  String elPicked(int count) {
    return '$count件を選択中';
  }

  @override
  String get elRemove => '削除';

  @override
  String get elRemovePicked => '選択を削除';

  @override
  String get elRemoveShown => '表示中を削除';

  @override
  String get elRemoveOld => '古いエラーを削除';

  @override
  String elOlderThan(int days) {
    return '$days日より前';
  }

  @override
  String get elRemoveTitle => 'エラーを削除';

  @override
  String elRemoveConfirm(int count) {
    return '$count件のエラーを完全に削除しますか？元には戻せません。';
  }

  @override
  String elRemoveOldConfirm(int days) {
    return '$days日より前のエラーをすべて完全に削除しますか？元には戻せません。';
  }

  @override
  String elRemoved(int count) {
    return '$count件を削除しました';
  }

  @override
  String elMdTitle(int count) {
    return 'エラーログ（$count件）';
  }

  @override
  String get elMdExported => '出力日時';

  @override
  String get caErase => '完全に削除';

  @override
  String caEraseTitle(String name) {
    return '$name を完全に削除';
  }

  @override
  String get caEraseConfirm => 'この取引先を完全に削除します。元には戻せません。';

  @override
  String caEraseDetached(String list) {
    return '取引先の記載がなくなるもの: $list';
  }

  @override
  String caEraseWith(String list) {
    return '一緒に消えるもの: $list';
  }

  @override
  String caInUse(String list) {
    return '次の記録で使われているため削除できません: $list。使わなくなった取引先は「無効」にしてください。';
  }

  @override
  String get caPlaceholder => '「未確認（要手動確認）」はシステムが使うため削除できません。';

  @override
  String caErased(String name) {
    return '$name を削除しました';
  }

  @override
  String caCount(String label, int count) {
    return '$label $count件';
  }

  @override
  String get caAdminOnly => '取引先の追加・編集・削除は、システム管理者だけができます。';

  @override
  String get caSupplierAdd => '仕入先を追加';

  @override
  String get caEdit => '編集';

  @override
  String get caTDeliveryPlans => '納品予定';

  @override
  String get caTDeliveryReconciliations => '納品照合';

  @override
  String get caTShipmentPlans => '出荷';

  @override
  String get caTPurchaseOrders => '発注書';

  @override
  String get caTSalesOrders => '受注';

  @override
  String get caTLots => 'ロット';

  @override
  String get caTSupplierInvoices => '請求書';

  @override
  String get caTMasterImports => '取込';

  @override
  String get caTImportDocuments => '書類';

  @override
  String get caTPurchaseRequests => '入荷希望リスト';

  @override
  String get caTShipDestinations => '出荷先';

  @override
  String get caTOutboundFileLines => '出庫明細の行';

  @override
  String get caTWarehouseProducts => '商品の優先仕入先';

  @override
  String get caTSupplierProductNames => '仕入先の商品名';

  @override
  String get caTPriceBookTerms => '価格台帳の条件';

  @override
  String get caTPurchasePriceEntries => '仕入価格の履歴';

  @override
  String get caTColumnAliases => '覚えた見出し';

  @override
  String get caTNotationDialects => '覚えた表記';

  @override
  String get caTPartnerVendorCodes => '先方の仕入先コード';

  @override
  String caOsEraseConfirm(int imports, int shipments, int notes) {
    return 'この国外の仮想在庫のカードを完全に削除します。在庫の報告$imports件・出荷の記録$shipments件・メモ$notes件と、そのファイルも消えます。元には戻せません。出荷先カード自体は残り、また出荷すると新しく作られます。';
  }

  @override
  String get caOsSetDefault => 'デフォルトにする';

  @override
  String get caOsUnsetDefault => 'デフォルトを外す';

  @override
  String caOsDefaultSet(String name) {
    return '$name をデフォルトにしました';
  }

  @override
  String get caOsManagersOnly => '出荷先カードの追加・編集・削除・デフォルトの設定は、システム管理者と責任者ができます。';

  @override
  String get auditEventPartnerErased => '取引先を完全に削除';

  @override
  String get auditEventOverseasSiteErased => '国外の仮想在庫のカードを完全に削除';

  @override
  String get auditEventSystemReset => 'システムの初期化';

  @override
  String get auditTabLog => '操作の記録';

  @override
  String get elKindRefused => '操作できず';

  @override
  String get caSystemOwned => 'システム用（削除できません）';

  @override
  String get irTitle => '登録番号の確認';

  @override
  String irRegistered(String name) {
    return '国税庁に登録あり：$name';
  }

  @override
  String get irNotFound => '国税庁に登録がありません（読み間違い、または登録していない事業者の可能性）';

  @override
  String irRevoked(String date) {
    return '登録が取り消されています（$date）';
  }

  @override
  String irExpired(String date) {
    return '登録が失効しています（$date）';
  }

  @override
  String irNameDiffers(String doc) {
    return '請求書の会社名「$doc」と登録の名前が違います';
  }

  @override
  String get irNameMatches => '請求書の会社名と一致';

  @override
  String get irNotConfigured =>
      '自動確認は未設定（国税庁「適格請求書発行事業者公表システム Web-API」のアプリケーションID未設定）';

  @override
  String irFailed(String why) {
    return '国税庁に問い合わせできませんでした（$why）';
  }

  @override
  String get irRefresh => '国税庁に再確認';

  @override
  String irCheckedAt(String date) {
    return '$date 確認';
  }

  @override
  String irBadFormat(String value) {
    return '登録番号の形ではありません（T＋13桁）: $value';
  }

  @override
  String get irInputHint => '登録番号（T＋13桁）。複数は改行かカンマで区切ります';

  @override
  String get irCheck => '確認する';

  @override
  String get irNotice =>
      'このサービスは、国税庁適格請求書発行事業者公表システムのWeb-API機能を利用して取得した情報をもとに作成しているが、サービスの内容は国税庁によって保証されたものではない';

  @override
  String get irKeyTitle => '国税庁の登録番号確認（Web-API）';

  @override
  String get irKeyHelp =>
      '国税庁の「適格請求書発行事業者公表システム Web-API」のアプリケーションIDを入れると、請求書の登録番号が有効か、どの会社の番号かを自動で確認します。IDは国税庁サイトの利用届出フォームから無料で申し込めます（発行まで数週間かかることがあります）。';

  @override
  String irKeySet(String date, String name) {
    return '設定済み（$date・$name）';
  }

  @override
  String get irKeyUnset => '未設定';

  @override
  String get irKeyField => 'アプリケーションID';

  @override
  String get irKeySave => '保存';

  @override
  String get irKeyClear => '設定を消す';

  @override
  String get irKeySaved => '保存しました';

  @override
  String get irIndividual => '個人事業者';

  @override
  String get irCorporation => '法人';

  @override
  String irAddress(String address) {
    return '所在地: $address';
  }

  @override
  String irRegisteredOn(String date) {
    return '登録日: $date';
  }

  @override
  String get irOpenSite => '国税庁の公表サイトを開く';

  @override
  String get ntfTitle => '通知';

  @override
  String get ntfEmpty => '新しい通知はありません';

  @override
  String get ntfMarkAllRead => 'すべて既読にする';

  @override
  String get ntfSettings => '通知の設定';

  @override
  String get ntfKindsHeading => '受け取る通知';

  @override
  String get ntfKindInboundPlan => '入荷予定の登録';

  @override
  String get ntfKindInspectionWaiting => '検品待ちのファイル';

  @override
  String get ntfKindOutboundPlanned => '出庫予定の登録';

  @override
  String get ntfKindOutboundShipped => '出庫完了';

  @override
  String get ntfKindAppError => 'エラーの記録（管理者向け）';

  @override
  String get ntfInboundPlanTitle => '入荷予定が登録されました';

  @override
  String get ntfInspectionWaitingTitle => '検品待ちのファイルがあります';

  @override
  String get ntfOutboundPlannedTitle => '出庫予定が登録されました';

  @override
  String get ntfOutboundShippedTitle => '出庫しました';

  @override
  String get ntfAppErrorTitle => 'エラーが記録されました';

  @override
  String ntfMore(int count) {
    return '他$count件';
  }

  @override
  String ntfUnits(int count) {
    return '$count点';
  }

  @override
  String ntfLines(int count) {
    return '$count行';
  }

  @override
  String ntfShort(int count) {
    return '不足$count';
  }

  @override
  String get ntfDevice => 'この端末にも通知を表示';

  @override
  String get ntfDeviceHelp => 'アプリを開いている間、新しい通知をブラウザやスマホの通知としても表示します。';

  @override
  String get ntfDeviceDenied => 'この端末で通知がブロックされています。ブラウザまたは端末の設定で許可してください。';

  @override
  String get ntfDeviceUnsupported => 'この環境では画面外の通知を表示できません（ベルには届きます）。';

  @override
  String get ntfOpenSettings => '通知の設定を開く';

  @override
  String get sfCancelReading => 'キャンセル（ファイルを選び直す）';

  @override
  String get sfReadCancelled => '読み取りを取り消しました。ファイルを選び直してください。';

  @override
  String get irOpenResult => '国税庁のサイトでこの番号を見る';

  @override
  String irCopiedNumber(String number) {
    return '$number をコピーしました（サイトの検索欄に貼り付けもできます）';
  }

  @override
  String get awTitle => 'AIの作業ログ';

  @override
  String awSending(int kb) {
    return 'ファイルを送信しています（${kb}KB）';
  }

  @override
  String awReceived(String name) {
    return 'サーバーがファイルを受け取りました：$name';
  }

  @override
  String get awKept => '原本を証拠として保存しました';

  @override
  String awHeadingsKnown(int count) {
    return '学習済みの見出し・表記を読み込みました（$count件）';
  }

  @override
  String get awPdfTextTry => 'PDFに文字情報があるか確認しています';

  @override
  String awPdfTextDone(int count) {
    return 'PDFの文字から$count行を読み取りました';
  }

  @override
  String get awPdfTextNone => '文字情報のないPDF（スキャン）です。AIが画像として読み取ります';

  @override
  String awSheetRead(int count) {
    return '表から$count行を読み取りました';
  }

  @override
  String get awExtractStart => 'AI（1回目）：明細を読み取っています…';

  @override
  String awExtractDone(int count, int secs) {
    return 'AI（1回目）：$count行を読み取りました（$secs秒）';
  }

  @override
  String awVerifyStart(int count) {
    return 'AI（2回目）：$count行を原本と照らして確認しています…';
  }

  @override
  String awVerifyDone(int secs) {
    return 'AI（2回目）：確認が終わりました（$secs秒）';
  }

  @override
  String get awVerifySkipped => '時間が足りないため2回目の確認を省きました（全行を要確認にします）';

  @override
  String awCompareDone(int disagree, int added, int dropped) {
    return '1回目と2回目を比べました：食い違い$disagree行・追加$added行・欠落$dropped行';
  }

  @override
  String awSupplier(String name) {
    return '仕入先：$name';
  }

  @override
  String awMatching(int count) {
    return '$count行を商品ライブラリーと照合しています';
  }

  @override
  String awMatched(int known, int count, int secs) {
    return '照合しました：登録済みの商品 $known/$count行（ここまで$secs秒）';
  }

  @override
  String get awNothingRead => '明細を読み取れませんでした';

  @override
  String awFailed(String message) {
    return '止まりました：$message';
  }

  @override
  String get awJudgingHeadings => '知らない列見出しの意味をAIに判定させています';

  @override
  String get awJansByCode => 'JANのない品番について、記録済みのJANを探しています';

  @override
  String awJansWeb(int done, int total) {
    return 'JANが印字されていない品番を、AIがネットで探しています $done/$total';
  }

  @override
  String awDone(int count) {
    return '読み取りが終わりました：$count行';
  }

  @override
  String get rcCategory => 'カテゴリー（上位 › 下位）';

  @override
  String rcNamesFinding(int done, int total) {
    return '商品名をWebで探しています $done/$total';
  }

  @override
  String rcClassifying(int done, int total) {
    return '上位・下位カテゴリーをAIで分類しています $done/$total';
  }

  @override
  String get rcClassifyingCell => '分類中…';

  @override
  String get rcNameWeb => 'Web';

  @override
  String rcNameWebHint(String url) {
    return 'Webで見つけた商品名です（出典: $url）。違っていれば書き直してください';
  }

  @override
  String aiUsageToday(int calls, int documents) {
    return '今日の利用：AI $calls回・PDF/画像 $documents件';
  }

  @override
  String awExtractRetry(int count) {
    return 'AI：読めた行が少なすぎるため（$count行）、全行を読み直しています…';
  }

  @override
  String awExtractRetryExpected(int expected) {
    return 'AI：確認で約$expected行あると分かったため、全項目を読み直しています…';
  }

  @override
  String get cfCategory => 'カテゴリー';

  @override
  String get cfAll => 'カテゴリー: すべて';

  @override
  String cfChosen(String names) {
    return 'カテゴリー: $names';
  }

  @override
  String get cfSearchHint => '上位・下位カテゴリー名で探す（例: 筆記具、ボールペン）';

  @override
  String get cfClear => 'すべて解除';

  @override
  String get cfNone => '一致するカテゴリーはありません';

  @override
  String get cfHelp => '選ぶと、その下のカテゴリーもすべて含みます';

  @override
  String get cfUnplaced => 'カテゴリーなし';
}
