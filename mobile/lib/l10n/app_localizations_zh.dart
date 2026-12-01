// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Chongko';

  @override
  String get search => '搜索';

  @override
  String get retry => '重试';

  @override
  String get signOut => '退出登录';

  @override
  String get backToMenu => '返回菜单';

  @override
  String get somethingWentWrong => '发生错误';

  @override
  String get errorPermissionDenied => '您没有执行此操作的权限。';

  @override
  String get errorInspectionCompleted => '该检验已完成。请重新打开查看最新结果。';

  @override
  String get errorReceiptInspected => '检验已完成的入库无法取消。如需修正库存，请使用库存调整。';

  @override
  String get errorInspectionClosedReceiveNew =>
      '该入库的检验已完成。追加的商品请作为同一到货计划的新入库进行核对。';

  @override
  String get languageTooltip => '选择语言';

  @override
  String get textSizeMenu => '文字大小';

  @override
  String get textSizeNormal => '标准';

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
  String get navDashboard => '仪表盘';

  @override
  String get brandSubtitle => 'WMS';

  @override
  String get welcomeBack => '欢迎回来';

  @override
  String get operatorName => '作业员';

  @override
  String get scannerReady => '扫描枪就绪';

  @override
  String get readyToScanTitle => '准备扫描';

  @override
  String get readyToScanBody => '可在任意界面使用手持扫描枪，或点击以按条码、SKU 或名称搜索。';

  @override
  String get topbarScanHint => '扫描或搜索条码 / SKU';

  @override
  String get menu => '菜单';

  @override
  String get cameraScan => '使用相机扫描';

  @override
  String get groupFieldOperations => '现场作业';

  @override
  String get groupManagement => '系统管理';

  @override
  String get featInspection => '验货';

  @override
  String get featInspectionDesc => '条码与数量核对、不良记录';

  @override
  String get featStockAdjustment => '库存调整';

  @override
  String get featStockAdjustmentDesc => '扫描增减并注明原因';

  @override
  String get featStockCount => '盘点';

  @override
  String get featStockCountDesc => '按库位循环盘点';

  @override
  String get featPicking => '拣货';

  @override
  String get featPickingDesc => '扫描拣货，完成销售订单';

  @override
  String get comingSoon => '敬请期待';

  @override
  String get comingSoonBody => '该功能的服务器 API 已就绪，移动端界面即将推出。';

  @override
  String get signIn => '登录';

  @override
  String get signInSubtitle => '登录以开始验货';

  @override
  String get email => '邮箱';

  @override
  String get password => '密码';

  @override
  String get emailRequired => '请输入邮箱';

  @override
  String get passwordRequired => '请输入密码';

  @override
  String get show => '显示';

  @override
  String get hide => '隐藏';

  @override
  String get loading => '加载中…';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行',
    );
    return '$_temp0';
  }

  @override
  String get fieldPhone => '电话';

  @override
  String get fieldAddress => '地址';

  @override
  String get fieldContact => '负责人';

  @override
  String get fieldSupplier => '供应商';

  @override
  String get actionComplete => '完成';

  @override
  String get actionContinue => '继续';

  @override
  String get filterAll => '全部';

  @override
  String get unknownSupplier => '未知供应商';

  @override
  String get pickingEmpty => '无待拣货项。';

  @override
  String get noLinesToPick => '无可拣货明细。';

  @override
  String get unnamedProduct => '未命名商品';

  @override
  String get pickingEmptyBody => '等待履约的销售订单将显示在此处。';

  @override
  String pickedProgress(int picked, int total) {
    return '$picked / $total 已拣';
  }

  @override
  String get quantity => '数量';

  @override
  String get actionCancel => '取消';

  @override
  String get actionRecord => '记录';

  @override
  String get working => '处理中…';

  @override
  String get adjustAdd => '增加';

  @override
  String get adjustRemove => '减少';

  @override
  String get scanBarcode => '扫描条码';

  @override
  String get torchOn => '打开手电';

  @override
  String get torchOff => '关闭手电';

  @override
  String get alignBarcode => '将条码对准框内';

  @override
  String get scanOrTypeBarcode => '扫描或输入条码';

  @override
  String get featDelivery => '到货核对';

  @override
  String get featDeliveryDesc => '核对到货单与Excel计划，显示过不足';

  @override
  String get deliveryStatusOpen => '待核对';

  @override
  String get deliveryStatusReconciling => '核对中';

  @override
  String get deliveryStatusPartial => '部分送货';

  @override
  String get deliveryStatusCompleted => '已核对';

  @override
  String get reconPending => '待确认';

  @override
  String get reconMatched => '一致';

  @override
  String get reconShortfall => '不足';

  @override
  String get reconOver => '超量';

  @override
  String get reconUnexpected => '计划外';

  @override
  String get deliveryPlansTitle => '到货核对';

  @override
  String get deliveryPlansEmpty => '暂无到货计划。';

  @override
  String get deliveryPlansEmptyBody => '在后台从Excel导入的到货计划将显示在此处。';

  @override
  String get deliveryPlansHint => '扫描或按单号/供应商搜索';

  @override
  String get deliveryNoMatches => '无匹配的到货计划。';

  @override
  String get deliverySearchTip => '请尝试其他单号或供应商。';

  @override
  String plannedLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '计划明细 $count 项',
    );
    return '$_temp0';
  }

  @override
  String get deliveryNumberLabel => '单号';

  @override
  String get scanDeliveryHint => '扫描商品JAN';

  @override
  String get ocrAssist => '拍摄到货单（OCR）';

  @override
  String ocrFound(int count) {
    return '从到货单检测到 $count 个JAN';
  }

  @override
  String get ocrNoneFound => '未能从到货单识别JAN。';

  @override
  String get ocrUnavailable => '此设备无法使用OCR。';

  @override
  String get reconSummaryTitle => '核对情况';

  @override
  String get deliveryPlanned => '计划';

  @override
  String get reconReceivedPrev => '已收';

  @override
  String get reconThisTime => '本次';

  @override
  String get reconRemaining => '余';

  @override
  String get completeReconcile => '完成核对';

  @override
  String get reconcileConfirmQ => '完成本次核对？';

  @override
  String get reconcileConfirmBody => '提交当前计数并结束本次核对。';

  @override
  String get reconcileConfirmDiscrepancy => '存在差异（不足、超量、计划外）。仍要完成吗？';

  @override
  String get reconcilePartialQ => '仍有未送达的项目';

  @override
  String reconcilePartialBody(int count) {
    return '还有 $count 件未送达。要存为部分送货并把其余保留在未送达清单中，还是现在标记完成并把其余视为缺货？';
  }

  @override
  String get reconcileKeepOpen => '存为部分送货';

  @override
  String get reconcileFinalizeShort => '标记完成（其余缺货）';

  @override
  String get reconcilePartialSaved => '已存为部分送货（保留未送达项目）';

  @override
  String get reconNoteReference => '备注';

  @override
  String get reconAlreadyDoneQ => '该计划已核对';

  @override
  String get reconAlreadyDoneBody => '再次录入会重复加入库存。如需更正，请在收货记录中取消对应的收货。';

  @override
  String doubleScanWarning(String code) {
    return '$code 已超过计划数量（重复扫描？）';
  }

  @override
  String get receiptHistoryTitle => '收货记录／更正';

  @override
  String get receiptEmpty => '没有明细';

  @override
  String get receiptEmptyBody => '每次核对该计划都会在此记录收货，并可取消。';

  @override
  String get receiptCancelAction => '取消收货';

  @override
  String get receiptCancelledBadge => '已取消';

  @override
  String get receiptCancelQ => '要取消这次收货吗？';

  @override
  String get receiptCancelBody => '将回退这次收货加入的数量和库存。';

  @override
  String get receiptCancelledDone => '已取消收货';

  @override
  String get showCompletedPlans => '显示已核对';

  @override
  String get hideCompletedPlans => '隐藏已核对';

  @override
  String get reconcileDone => '核对已完成';

  @override
  String get reconcileEmptyCounts => '尚无计数。扫描以开始。';

  @override
  String get unexpectedItem => '计划外商品';

  @override
  String enterQuantityFor(String code) {
    return '$code 的数量';
  }

  @override
  String get planImportTitle => '导入计划';

  @override
  String get planImportHint => '选择 Excel / PDF / 图片上传，系统会自动解析并登记为计划。';

  @override
  String get planImportChooseFirst => '请选择文件并输入单号。';

  @override
  String planImportedSummary(int count, int total) {
    return '已导入 $count 项，共 $total 件';
  }

  @override
  String get planReadAction => '读取送货单';

  @override
  String get planReading => '读取中…';

  @override
  String get importFormatsHint => '支持 Excel / PDF / 图片';

  @override
  String get importChooseFile => '选择文件';

  @override
  String get changeFile => '更改';

  @override
  String get importHeaderSection => '抬头信息';

  @override
  String get importLinesPreview => '明细预览';

  @override
  String get importLinesEmpty => '暂无明细，可通过“添加明细”输入。';

  @override
  String get importAddLine => '添加明细';

  @override
  String get importEditLine => '编辑明细';

  @override
  String get importLineJan => 'JAN 码';

  @override
  String get importLineProduct => '商品名称';

  @override
  String get importLineQuantity => '数量';

  @override
  String get importSplitLine => '拆分该行';

  @override
  String get importMergeDuplicates => '合并相同 JAN';

  @override
  String get planReviewTitle => '核对抬头';

  @override
  String get planReviewHint => '已从送货单自动读取。登记前可在此修改错误或空白的字段。';

  @override
  String get planCommitAction => '登记';

  @override
  String get planRegistering => '登记中…';

  @override
  String planPreviewCount(int count, int total) {
    return '$count 项 · $total 件';
  }

  @override
  String get fieldRegistrationNumber => '登记号（T…）';

  @override
  String get fieldCustomerCode => '客户代码';

  @override
  String get fieldDocNumber => '送货单号';

  @override
  String get headerUnreadHint => '无法读取，请手动输入';

  @override
  String get planNeedsReviewBadge => '待确认';

  @override
  String get planUnidentifiedNote =>
      '未能读取公司名称，已归入“UNKNOWN”识别号序列。输入供应商即可重新归属到正确公司。';

  @override
  String get referenceNoLabel => '整理号';

  @override
  String get companyCode => '公司代码';

  @override
  String get totalStockTitle => '总库存（按JAN）';

  @override
  String get sortMenu => '排序';

  @override
  String get sortByStock => '按库存';

  @override
  String get sortByName => '按品名';

  @override
  String get sortByJan => '按JAN';

  @override
  String get stockOnHandUnit => '库存';

  @override
  String get stockEmpty => '暂无库存。';

  @override
  String get stockEmptyBody => '完成核对后，各JAN的总库存会在此汇总。';

  @override
  String get featShipment => '出库';

  @override
  String get featShipmentDesc => '导入出库清单，分装到纸箱并扣减库存';

  @override
  String get shipmentListTitle => '出库';

  @override
  String get shipmentImportTitle => '导入出库清单';

  @override
  String get shipmentEmpty => '暂无出库。';

  @override
  String get shipmentEmptyBody => '导入客户的 Excel / PDF 以开始出库。';

  @override
  String get shipmentSearchHint => '按出库号或客户搜索';

  @override
  String get shipmentStatusOpen => '待装箱';

  @override
  String get shipmentStatusPacking => '装箱中';

  @override
  String get shipmentStatusShipped => '已出库';

  @override
  String get shipmentStatusCancelled => '已取消';

  @override
  String cartonCountLabel(int count) {
    return '$count 箱';
  }

  @override
  String get shipmentLinesSection => '出库清单';

  @override
  String get cartonsSection => '纸箱';

  @override
  String packProgress(int packed, int total) {
    return '已装 $packed / $total';
  }

  @override
  String get addCarton => '添加纸箱';

  @override
  String cartonNoLabel(int no) {
    return '纸箱 #$no';
  }

  @override
  String get cartonLabelHint => '标签（可选）例: A-1';

  @override
  String get cartonEditTitle => '纸箱内容';

  @override
  String get cartonStatusOpen => '装箱中';

  @override
  String get cartonStatusPacked => '已装箱';

  @override
  String get cartonStatusShipped => '已出库';

  @override
  String get cartonStatusCancelled => '已取消';

  @override
  String get cartonMeasurementsAction => '编辑尺寸/重量';

  @override
  String get cartonMeasurementsSection => '尺寸/重量';

  @override
  String get cartonTypeHint => '类型（可选）例：60尺寸';

  @override
  String get cartonLength => '长';

  @override
  String get cartonWidth => '宽';

  @override
  String get cartonHeight => '高';

  @override
  String cartonDimensionsCm(String length, String width, String height) {
    return '$length × $width × $height cm';
  }

  @override
  String get cartonClose => '封箱';

  @override
  String get cartonCloseEmptyHint => '空箱无法封箱';

  @override
  String get cartonClosed => '已封箱';

  @override
  String get cartonReopen => '重新打开';

  @override
  String get cartonReopened => '已重新打开';

  @override
  String get cartonMustReopenToEdit => '请先重新打开此箱才能编辑';

  @override
  String get cartonAddParcel => '添加';

  @override
  String get cartonPackQuantity => '装箱数量';

  @override
  String cartonUnpackedCount(int qty) {
    return '剩余 $qty';
  }

  @override
  String get cartonLineDone => '已装完';

  @override
  String get cartonRenameAction => '重命名';

  @override
  String get cartonRenameTitle => '纸箱名称';

  @override
  String get cartonSerialNumber => '序列号';

  @override
  String get cartonContentsSection => '此箱内容';

  @override
  String get cartonContentsEmpty => '尚未装入任何物品';

  @override
  String get packRemaining => '未装箱';

  @override
  String get packThisCarton => '本箱';

  @override
  String get overpackWarning => '装箱数量超过出库数量。';

  @override
  String get shipConfirmAction => '确认出库';

  @override
  String get shipConfirmQ => '确认这次出库吗？';

  @override
  String get shipConfirmBody => '将从库存中扣除数量并确认出库。';

  @override
  String get shipShortWarning => '部分物品超过现有库存。库存不会降到零以下。仍要确认吗？';

  @override
  String get shipDone => '出库已确认';

  @override
  String get shipCancelAction => '撤销出库';

  @override
  String get shipCancelQ => '撤销这次出库吗？';

  @override
  String get shipCancelBody => '将把扣除的数量加回库存，并把出库重置为未确认。';

  @override
  String get shipCancelledDone => '出库已重置为未确认';

  @override
  String get printOverall => '打印/PDF 清单';

  @override
  String get printAllCartons => '打印/PDF 纸箱';

  @override
  String get printThisCarton => '打印/PDF';

  @override
  String get printDeliverySlip => '打印/PDF 送货单';

  @override
  String get printMenu => '打印/PDF';

  @override
  String get senderSettingsTitle => '寄件人（本公司）设置';

  @override
  String get senderSettingsHint => '保存为默认寄件人。每次打印时可选择包含哪些项目。';

  @override
  String get senderPickTitle => '本次打印的寄件人';

  @override
  String get senderInclude => '打印寄件人信息';

  @override
  String get senderNoneSet => '尚未设置寄件人。';

  @override
  String get senderSaved => '已保存寄件人信息';

  @override
  String get senderPreview => '打印预览';

  @override
  String get fieldCompanyName => '公司名称';

  @override
  String get fieldPostalCode => '邮编';

  @override
  String get fieldFax => '传真';

  @override
  String get fieldNote => '备注';

  @override
  String get deleteCartonQ => '删除这个纸箱吗？';

  @override
  String get actionSave => '保存';

  @override
  String get actionDelete => '删除';

  @override
  String get dashOverview => '概况';

  @override
  String get dashInboundToday => '今日入库';

  @override
  String get dashOutboundToday => '今日出库';

  @override
  String get dashOutstanding => '未交';

  @override
  String get dashTotalStock => '总库存';

  @override
  String get dashLowStock => '库存预警';

  @override
  String get dashTrendTitle => '出入库趋势（14天）';

  @override
  String get dashInbound => '入库';

  @override
  String get dashOutbound => '出库';

  @override
  String get dashOutstandingListTitle => '未交清单';

  @override
  String get dashLowStockListTitle => '库存预警';

  @override
  String get dashNoOutstanding => '没有未交';

  @override
  String get dashNoAlerts => '没有库存预警';

  @override
  String dashCount(int count) {
    return '$count 件';
  }

  @override
  String dashSkuCount(int count) {
    return '$count 个SKU';
  }

  @override
  String dashThreshold(int count) {
    return '阈值 $count';
  }

  @override
  String get whAllWarehouses => '全部仓库';

  @override
  String get whSwitch => '切换仓库';

  @override
  String get whAdd => '添加仓库';

  @override
  String get whAddTitle => '添加仓库';

  @override
  String get whManage => '仓库管理';

  @override
  String get whOverviewTitle => '仓库列表';

  @override
  String get whTotals => '合计';

  @override
  String get whFieldCode => '仓库编码';

  @override
  String get whFieldName => '仓库名称';

  @override
  String get whFieldAddress => '地址';

  @override
  String get whFieldPhone => '电话';

  @override
  String get whFieldTimezone => '时区';

  @override
  String get whFieldActive => '启用';

  @override
  String get whFieldDefaultBins => '创建初始库位';

  @override
  String get whFieldDefaultBinsHelp => '自动创建暂存、质检暂留、出货和普通库位4个。';

  @override
  String get whFieldReceivingBin => '默认收货区';

  @override
  String get whFieldShippingBin => '默认发货区';

  @override
  String get whCodeRequired => '请输入仓库编码';

  @override
  String get whNameRequired => '请输入仓库名称';

  @override
  String whCreated(String name) {
    return '已添加仓库「$name」';
  }

  @override
  String get whInactive => '停用';

  @override
  String get whStatInbound => '待入库';

  @override
  String get whStatOutbound => '待出库';

  @override
  String get whStatSku => 'SKU';

  @override
  String get whStatOnHand => '库存';

  @override
  String get noRoleAssigned => '尚未分配角色权限';

  @override
  String get noRoleAssignedBody =>
      '您已登录，但账号还没有被分配角色，因此暂时没有可用的功能。请联系系统管理员为您分配权限。';

  @override
  String get whNoAssignedWarehouse => '尚未为您分配仓库';

  @override
  String get whNoAssignedWarehouseBody =>
      '您的账号还没有被分配到任何仓库，因此无法查看库存或进行作业。请联系系统管理员为您分配仓库。';

  @override
  String get whNoWarehouses => '还没有仓库';

  @override
  String get whBinsTitle => '库位';

  @override
  String get whBinStaging => '暂存';

  @override
  String get whBinPickable => '普通库位';

  @override
  String get whBinPickableStaging => '暂存(可拣)';

  @override
  String get whBinQcHold => '质检暂留';

  @override
  String get whBinShipping => '出货';

  @override
  String get whBinReturns => '退货';

  @override
  String get whBinDamaged => '破损';

  @override
  String get whBinVirtual => '虚拟';

  @override
  String get ledgerTitle => '库存履历';

  @override
  String get ledgerSubtitle => '该价格台账存变动的原因';

  @override
  String get ledgerEmpty => '暂无库存变动';

  @override
  String get ledgerBeforeAfter => '变更前 → 变更后';

  @override
  String get mvOpening => '期初';

  @override
  String get mvReceipt => '入库';

  @override
  String get mvReceiptCancel => '入库取消';

  @override
  String get mvPutaway => '上架';

  @override
  String get mvPick => '拣货';

  @override
  String get mvShip => '出库';

  @override
  String get mvShipCancel => '出库取消';

  @override
  String get mvAdjust => '库存调整';

  @override
  String get mvCount => '盘点';

  @override
  String get mvTransferIn => '调拨入库';

  @override
  String get mvTransferOut => '调拨出库';

  @override
  String get qcTitle => '验货';

  @override
  String get qcListEmpty => '还没有验货记录';

  @override
  String get qcListEmptyBody => '可从收货履历开始验货。';

  @override
  String get qcStart => '开始验货';

  @override
  String get qcComplete => '确认验货';

  @override
  String get qcResultPending => '未验';

  @override
  String get qcResultPass => '合格';

  @override
  String get qcResultFail => '不合格';

  @override
  String get qcResultPartial => '部分合格';

  @override
  String get qcResultHold => '暂留';

  @override
  String get qcPassed => '合格数';

  @override
  String get qcFailed => '不良数';

  @override
  String get qcExpected => '预定';

  @override
  String get qcActual => '实数';

  @override
  String get qcDiscrepancy => '差异';

  @override
  String get qcLot => '批次';

  @override
  String get qcNote => '备注';

  @override
  String get qcHold => '设为暂留';

  @override
  String get qcRecord => '记录';

  @override
  String qcUnchecked(int count) {
    return '未验 $count 条';
  }

  @override
  String get qcCompleteBlocked => '仍有未验明细，无法确认';

  @override
  String qcCompleted(String status) {
    return '验货已确认（$status）';
  }

  @override
  String qcFailedUnits(int count) {
    return '不良 $count';
  }

  @override
  String get qcSplitHint => '请输入合格数与不良数（合计即为实数）。';

  @override
  String get qcAttachmentsEmpty => '暂无照片';

  @override
  String get qcAttachmentCamera => '拍照';

  @override
  String get qcAttachmentGallery => '从相册选择';

  @override
  String get whFieldUsesLocations => '按库位管理';

  @override
  String get whFieldUsesLocationsHelp => '关闭时按仓库整体管理库存。仅在需要按货架管理时开启（之后可更改）。';

  @override
  String get whLocationsOn => '库位管理';

  @override
  String get adjTitle => '库存调整';

  @override
  String get adjNew => '调整库存';

  @override
  String get adjEmpty => '还没有调整记录';

  @override
  String get adjEmptyBody => '可按破损、丢失、找到等原因修正库存。';

  @override
  String get adjJan => 'JAN编码';

  @override
  String get adjQuantity => '数量';

  @override
  String get adjReason => '原因';

  @override
  String get adjNote => '备注';

  @override
  String get adjApply => '确认调整';

  @override
  String get adjConfirmQ => '确认执行此次调整？';

  @override
  String get adjConfirmIrreversible => '此操作无法撤销。';

  @override
  String get adjConfirmAction => '调整';

  @override
  String adjDone(String delta) {
    return '库存已调整（$delta）';
  }

  @override
  String get adjNeedsWarehouse => '请先选择仓库';

  @override
  String get adjJanRequired => '请输入JAN编码';

  @override
  String get adjDeltaRequired => '请输入1以上的数量';

  @override
  String get reasonDamage => '破损';

  @override
  String get reasonLoss => '丢失';

  @override
  String get reasonFound => '找到';

  @override
  String get reasonCorrection => '录入更正';

  @override
  String get reasonReturn => '退货入库';

  @override
  String get reasonInternalUse => '内部消耗';

  @override
  String get reasonOther => '其他';

  @override
  String get cntTitle => '盘点';

  @override
  String get cntEmpty => '还没有盘点记录';

  @override
  String get cntEmptyBody => '开始盘点时会冻结当前库存作为对照。';

  @override
  String get cntStart => '开始盘点';

  @override
  String get cntBlind => '盲盘';

  @override
  String get cntBlindHelp => '盘点完成前不显示理论库存，避免先入为主。';

  @override
  String get cntSystem => '理论';

  @override
  String get cntCounted => '实盘';

  @override
  String get cntVariance => '差异';

  @override
  String get cntHidden => '确认前不显示';

  @override
  String get cntRecord => '输入实盘数';

  @override
  String get cntComplete => '确认盘点';

  @override
  String get cntCancel => '中止盘点';

  @override
  String get cntCompleteQ => '要确定本次盘点吗？';

  @override
  String get cntCompleteBody => '仅对存在差异的行修正库存，并记录为盘点变动。';

  @override
  String get cntCancelQ => '要中止本次盘点吗？';

  @override
  String get cntCancelBody => '已盘点的数值将被丢弃，库存保持不变。';

  @override
  String get cntCancelled => '已中止盘点';

  @override
  String cntProgress(int counted, int total) {
    return '已盘 $counted/$total';
  }

  @override
  String cntCompleted(int lines, String net) {
    return '盘点已确认（调整$lines行，净变动 $net）';
  }

  @override
  String cntUncountedWarn(int count) {
    return '未盘的 $count 行保持原样（不视为0）';
  }

  @override
  String get cntStatusCounting => '盘点中';

  @override
  String get cntStatusCompleted => '已确认';

  @override
  String get cntStatusCancelled => '已中止';

  @override
  String get pickListsTitle => '拣货';

  @override
  String get pickStart => '开始拣货';

  @override
  String get pickChooseShipment => '选择出库单';

  @override
  String get pickNoShipments => '没有待拣货的出库单';

  @override
  String get pickStatusPicking => '拣货中';

  @override
  String get pickStatusPicked => '已拣货';

  @override
  String get pickStatusCancelled => '已中止';

  @override
  String get pickTaskPending => '未拣货';

  @override
  String get pickTaskPicked => '已完成';

  @override
  String get pickTaskShort => '不足';

  @override
  String get pickTaskOver => '超出';

  @override
  String get pickPlanned => '计划';

  @override
  String get pickPickedQty => '拣货数';

  @override
  String get pickVariance => '差异';

  @override
  String get pickBin => '库位';

  @override
  String get pickBinNone => '未指定';

  @override
  String get pickRecord => '记录拣货数';

  @override
  String get pickComplete => '完成拣货';

  @override
  String get pickCompleteQ => '要完成本次拣货吗？';

  @override
  String get pickCompleteBody => '订单将进入打包阶段，出库需另行确认。';

  @override
  String get pickCancelAction => '中止拣货';

  @override
  String get pickCancelQ => '要中止本次拣货吗？';

  @override
  String get pickCancelBody => '已记录的数量将被丢弃，库存保持不变。';

  @override
  String get pickCancelled => '已中止拣货';

  @override
  String pickCompleted(int short, int over) {
    return '拣货已完成（不足$short件、超出$over件）';
  }

  @override
  String get pickCompleteBlocked => '存在未拣货的明细，无法完成';

  @override
  String get pickItemNoLot => '未记录批次';

  @override
  String get pickItemRemove => '撤销此记录';

  @override
  String pickItemUnattributed(int qty) {
    return '未记录 $qty';
  }

  @override
  String get pickLotCode => '批次编号';

  @override
  String get pickLotCodeHint => '可选';

  @override
  String get transferTitle => '仓库间调拨';

  @override
  String get transferNew => '新建调拨';

  @override
  String get transferEmpty => '暂无调拨';

  @override
  String get transferEmptyBody => '仓库间的调拨会显示在这里。';

  @override
  String get transferSource => '调出仓库';

  @override
  String get transferDestination => '调入仓库';

  @override
  String get transferNeedsTwoWarehouses => '至少需要两个仓库';

  @override
  String get transferLinesTitle => '调拨商品';

  @override
  String get transferAddLine => '添加商品';

  @override
  String get transferLineJan => 'JAN编码';

  @override
  String get transferLineQuantity => '数量';

  @override
  String get transferLineRequired => '请至少添加一件商品';

  @override
  String get transferNote => '备注';

  @override
  String get transferCreate => '创建调拨';

  @override
  String transferCreated(String number) {
    return '已创建调拨 $number';
  }

  @override
  String get transferStatusDraft => '草稿';

  @override
  String get transferStatusPendingApproval => '待审批';

  @override
  String get transferStatusApproved => '已审批';

  @override
  String get transferStatusPicking => '拣货中';

  @override
  String get transferStatusInTransit => '运输中';

  @override
  String get transferStatusReceiving => '接收中';

  @override
  String get transferStatusCompleted => '已完成';

  @override
  String get transferStatusRejected => '已驳回';

  @override
  String get transferStatusCancelled => '已中止';

  @override
  String get transferSubmit => '提交审批';

  @override
  String get transferSubmitted => '已提交审批';

  @override
  String get transferApprove => '批准';

  @override
  String get transferApproveQ => '要批准此次调拨吗？';

  @override
  String get transferApproved => '调拨已批准';

  @override
  String get transferReject => '驳回';

  @override
  String get transferRejectQ => '要驳回此次调拨吗？';

  @override
  String get transferRejected => '调拨已驳回';

  @override
  String get transferCancelAction => '中止调拨';

  @override
  String get transferCancelBody => '库存尚未变动，中止不会影响库存。';

  @override
  String get transferCancelled => '调拨已中止';

  @override
  String get transferStartPicking => '开始拣货';

  @override
  String get transferPickQty => '拣货数';

  @override
  String transferPickProgress(int picked, int total) {
    return '$picked / $total 已拣货';
  }

  @override
  String get transferCompletePicking => '确认出库';

  @override
  String transferCompletePickingBody(String source) {
    return '将从$source扣减已拣数量，并切换为运输中。';
  }

  @override
  String get transferPickIncomplete => '存在未拣货的明细，无法确认出库';

  @override
  String get transferStartReceiving => '开始接收';

  @override
  String get transferReceiveQty => '接收数';

  @override
  String transferReceiveProgress(int received, int total) {
    return '$received / $total 已接收';
  }

  @override
  String get transferCompleteReceiving => '确认接收';

  @override
  String transferCompleteReceivingBody(String destination) {
    return '将把接收数量加到$destination，并完成本次调拨。';
  }

  @override
  String get transferReceiveIncomplete => '存在未接收的明细，无法确认接收';

  @override
  String transferCompleted(int loss) {
    return '调拨已完成（$loss行存在数量差异）';
  }

  @override
  String get transferPlanned => '计划';

  @override
  String get transferLineProductName => '商品名称（可选）';

  @override
  String get featTransfer => '仓库间调拨';

  @override
  String get featTransferDesc => '在仓库之间调拨库存';

  @override
  String get auditTitle => '审计日志';

  @override
  String get auditEmpty => '暂无审计记录';

  @override
  String get auditEmptyBody => '批准、驳回、中止等操作会记录在这里。';

  @override
  String get auditExport => '导出CSV';

  @override
  String get auditExported => '已保存CSV';

  @override
  String get auditExportFailed => 'CSV导出失败';

  @override
  String get auditEntity => '对象';

  @override
  String get auditActor => '操作人';

  @override
  String get auditActorSystem => '系统';

  @override
  String get csvExportTitle => '导出CSV';

  @override
  String get featAuditLog => '审计日志';

  @override
  String get featAuditLogDesc => '查看操作记录（可导出CSV）及系统发生的错误日志';

  @override
  String get featUserManagement => '用户管理';

  @override
  String get featUserManagementDesc => '为已登录的成员分配角色';

  @override
  String get featConnectors => '连接器';

  @override
  String get featConnectorsDesc => '为未来集成而注册的外部系统';

  @override
  String get featAiReview => 'AI 审核';

  @override
  String get featAiReviewDesc => '在生效前确认或拒绝 AI 提取的结果';

  @override
  String get featProducts => '商品库';

  @override
  String get featProductsDesc => '实际经营的商品，库存、订单、入库、出库都与此关联';

  @override
  String get featUnlinkedJan => '未关联的JAN码';

  @override
  String get featUnlinkedJanDesc => '尚未关联商品的JAN码列表';

  @override
  String get unlinkedJanTitle => '未关联的JAN码';

  @override
  String unlinkedJanCoverage(int linked, int rows) {
    return '已关联 $linked / $rows';
  }

  @override
  String get unlinkedJanReady => '所有JAN码均已关联商品';

  @override
  String get unlinkedJanEmpty => '没有未关联的JAN码';

  @override
  String get unlinkedJanEmptyBody => '库存、入库、出库等记录均已关联商品。';

  @override
  String unlinkedJanRows(int qty) {
    return '$qty 条';
  }

  @override
  String get unlinkedJanSeenAsUnknown => '名称不明';

  @override
  String get featPurchaseOrders => '采购订单';

  @override
  String get featPurchaseOrdersDesc => '每张订单从上传文件到汇款记录的进度与付款；以及采购单的创建・审批・管理';

  @override
  String get featSalesOrders => '销售订单';

  @override
  String get featSalesOrdersDesc => '创建、审批并管理来自客户的订单';

  @override
  String get featPartners => '往来单位';

  @override
  String get featPartnersDesc => '管理供应商与客户的联系方式及交易条件';

  @override
  String get featWorkOrders => '流通加工（组套）';

  @override
  String get featWorkOrdersDesc => '用散件（部件）组合成套装・礼盒的作业。部件库存减少，套装库存增加';

  @override
  String get featReports => '报表';

  @override
  String get featReportsDesc => '以A4格式导出出入库履历和出入货实绩的Excel・PDF';

  @override
  String get reportTitle => '报表生成器';

  @override
  String get reportSource => '数据源';

  @override
  String get reportSourceStockMovements => '出入库履历';

  @override
  String get reportSourceInspections => '验货';

  @override
  String get reportSourceTransfers => '仓库间调拨';

  @override
  String get reportSourceShipments => '出库';

  @override
  String get reportSourcePurchaseOrders => '采购订单';

  @override
  String get reportSourceSalesOrders => '销售订单';

  @override
  String get reportSourceWorkOrders => '流通加工';

  @override
  String get reportSourceAuditLog => '审计日志';

  @override
  String get reportSourceProducts => '商品库';

  @override
  String get reportWarehouse => '仓库';

  @override
  String get reportAllWarehouses => '所有仓库';

  @override
  String get reportCountry => '国家';

  @override
  String get reportAllCountries => '所有国家（每行显示国家）';

  @override
  String get reportFilterStatus => '状态（可选）';

  @override
  String get reportFilterJan => 'JAN 码（可选）';

  @override
  String get reportFilterCategory => '分类（可选）';

  @override
  String get reportDateFrom => '起始日期';

  @override
  String get reportDateTo => '结束日期';

  @override
  String get reportRun => '运行';

  @override
  String get reportSave => '保存条件';

  @override
  String get reportSaveTitle => '为条件命名并保存';

  @override
  String get reportName => '名称';

  @override
  String get reportSaved => '已保存条件';

  @override
  String get reportEmpty => '没有匹配的数据';

  @override
  String reportRowCount(int count) {
    return '$count 行';
  }

  @override
  String get reportSavedTitle => '已保存的条件';

  @override
  String get reportSavedEmpty => '还没有保存的条件。保存常用的组合后，下次从列表中选择即可生成';

  @override
  String get woTitle => '流通加工（组套）';

  @override
  String get woNew => '登记组套';

  @override
  String get woEmpty => '还没有流通加工作业';

  @override
  String get woEmptyBody => '需要组套时，可从右下角按钮登记。';

  @override
  String get woNeedsWarehouse => '尚无仓库';

  @override
  String get woWarehouse => '作业仓库';

  @override
  String get woOutputTitle => '成品';

  @override
  String get woOutputQuantity => '成品数量';

  @override
  String get woOutputRequired => '请输入成品的 JAN 码和数量';

  @override
  String get woComponentsTitle => '部件';

  @override
  String get woAddComponent => '添加部件';

  @override
  String get woComponentRequired => '请至少添加一个部件';

  @override
  String get woComponentQuantity => '所需数量';

  @override
  String woComponentCount(int count) {
    return '$count 个部件';
  }

  @override
  String get woNote => '备注';

  @override
  String get woCreate => '创建';

  @override
  String get woLineJan => 'JAN 码';

  @override
  String get woLineProductName => '商品名';

  @override
  String get woStart => '开始作业';

  @override
  String get woStarted => '工单已开始';

  @override
  String get woComplete => '标记完成';

  @override
  String get woCompleteQ => '要完成此组套吗？部件库存减少，套装库存增加。';

  @override
  String get woCompleted => '组套已完成（库存已变更）';

  @override
  String get woCancelAction => '取消组套';

  @override
  String get woCancelBody => '要取消此组套吗？（库存不变）';

  @override
  String get woCancelled => '已取消组套';

  @override
  String get woStatusDraft => '草稿';

  @override
  String get woStatusInProgress => '作业中';

  @override
  String get woStatusCompleted => '已完成';

  @override
  String get woStatusCancelled => '已取消';

  @override
  String get partnersTitle => '往来单位';

  @override
  String get partnersSearchHint => '按名称或编码搜索';

  @override
  String get partnersEmpty => '暂无往来单位';

  @override
  String get partnersEmptyBody => '点击右下角的 + 添加。';

  @override
  String get partnerKindAll => '全部';

  @override
  String get partnerKindSupplier => '供应商';

  @override
  String get partnerKindCustomer => '客户';

  @override
  String get partnerKindBoth => '供应商/客户';

  @override
  String get partnerNewTitle => '新增往来单位';

  @override
  String get partnerEditTitle => '编辑往来单位';

  @override
  String get partnerName => '名称';

  @override
  String get partnerCode => '编码';

  @override
  String get partnerContactName => '联系人';

  @override
  String get partnerPhone => '电话';

  @override
  String get partnerEmail => '邮箱';

  @override
  String get partnerAddress => '地址';

  @override
  String get partnerPaymentTerms => '交易条件';

  @override
  String get partnerNotes => '备注';

  @override
  String get partnerSave => '保存';

  @override
  String get partnerValidationRequired => '请输入名称';

  @override
  String get soTitle => '销售订单';

  @override
  String get soNew => '新建销售订单';

  @override
  String get soEmpty => '暂无销售订单';

  @override
  String get soEmptyBody => '点击下方按钮创建一个。';

  @override
  String get soNeedsWarehouse => '尚无仓库';

  @override
  String get soCustomerName => '客户名称';

  @override
  String get soWarehouse => '出库仓库';

  @override
  String get soRequestedShipDate => '期望发货日';

  @override
  String get soLinesTitle => '明细';

  @override
  String get soAddLine => '添加明细';

  @override
  String get soNote => '备注';

  @override
  String get soCustomerRequired => '请输入客户名称';

  @override
  String get soLineRequired => '请至少添加一条明细';

  @override
  String get soCreate => '创建';

  @override
  String get soLineJan => 'JAN 码';

  @override
  String get soLineProductName => '商品名';

  @override
  String get soLineQuantity => '数量';

  @override
  String get soLineUnitPrice => '单价';

  @override
  String get soTotalAmount => '金额';

  @override
  String get soSubmit => '提交';

  @override
  String get soSubmitted => '销售订单已提交';

  @override
  String get soApprove => '批准';

  @override
  String get soApproveQ => '批准此销售订单？';

  @override
  String get soApproved => '销售订单已批准';

  @override
  String get soReject => '驳回';

  @override
  String get soRejectQ => '驳回此销售订单？';

  @override
  String get soRejected => '销售订单已驳回';

  @override
  String get soCancelAction => '取消订单';

  @override
  String get soCancelBody => '取消此销售订单？';

  @override
  String get soCancelled => '销售订单已取消';

  @override
  String get soComplete => '标记完成';

  @override
  String get soCompleteQ => '将此销售订单标记为完成？库存不会变动。';

  @override
  String get soCompleted => '销售订单已完成';

  @override
  String get soStatusDraft => '草稿';

  @override
  String get soStatusSubmitted => '已提交';

  @override
  String get soStatusApproved => '已批准';

  @override
  String get soStatusRejected => '已驳回';

  @override
  String get soStatusCancelled => '已取消';

  @override
  String get soStatusCompleted => '已完成';

  @override
  String get poTitle => '采购订单';

  @override
  String get poNew => '新建采购订单';

  @override
  String get poEmpty => '暂无采购订单';

  @override
  String get poEmptyBody => '点击下方按钮创建一个。';

  @override
  String get poNeedsWarehouse => '尚无仓库';

  @override
  String get poSupplierName => '供应商名称';

  @override
  String get poWarehouse => '入库仓库';

  @override
  String get poExpectedDate => '预计到货日';

  @override
  String get poLinesTitle => '明细';

  @override
  String get poAddLine => '添加明细';

  @override
  String get poNote => '备注';

  @override
  String get poSupplierRequired => '请输入供应商名称';

  @override
  String get poLineRequired => '请至少添加一条明细';

  @override
  String get poCreate => '创建';

  @override
  String get poLineJan => 'JAN 码';

  @override
  String get poLineProductName => '商品名';

  @override
  String get poLineQuantity => '数量';

  @override
  String get poLineUnitPrice => '单价';

  @override
  String get poTotalAmount => '金额';

  @override
  String get poSubmit => '提交';

  @override
  String get poSubmitted => '采购订单已提交';

  @override
  String get poApprove => '批准';

  @override
  String get poApproveQ => '批准此采购订单？';

  @override
  String get poApproved => '采购订单已批准';

  @override
  String get poReject => '驳回';

  @override
  String get poRejectQ => '驳回此采购订单？';

  @override
  String get poRejected => '采购订单已驳回';

  @override
  String get poCancelAction => '取消订单';

  @override
  String get poCancelBody => '取消此采购订单？';

  @override
  String get poCancelled => '采购订单已取消';

  @override
  String get poComplete => '标记完成';

  @override
  String get poCompleteQ => '将此采购订单标记为完成？库存不会变动。';

  @override
  String get poCompleted => '采购订单已完成';

  @override
  String get poCreateDeliveryPlan => '创建入库计划';

  @override
  String get poCreateDeliveryPlanQ => '要根据此采购订单创建入库计划吗？';

  @override
  String poDeliveryPlanCreated(int lines) {
    return '已创建入库计划（$lines 条明细）';
  }

  @override
  String get poOpenDeliveryPlan => '打开入库计划';

  @override
  String get poStatusDraft => '草稿';

  @override
  String get poStatusSubmitted => '已提交';

  @override
  String get poStatusApproved => '已批准';

  @override
  String get poStatusRejected => '已驳回';

  @override
  String get poStatusCancelled => '已取消';

  @override
  String get poStatusCompleted => '已完成';

  @override
  String get productsTitle => '商品库';

  @override
  String get productsShowInactive => '同时显示休眠与停止供应';

  @override
  String get productsSearchHint => '按商品名或 JAN 码搜索';

  @override
  String get productsEmpty => '暂无商品';

  @override
  String get productsEmptyBody =>
      '可通过“从文件登录”（自制 Excel 等）、“从价格台账导入”，或右下角的＋逐件登录。';

  @override
  String get productActive => '启用';

  @override
  String get productInactive => '停用';

  @override
  String get productDeactivateQ => '将此商品设为休眠？';

  @override
  String get productDeactivateBody => '设为休眠后，入库、出库等操作中无法选择此商品，可随时恢复在售。';

  @override
  String get productDeactivateAction => '设为休眠';

  @override
  String get productNewTitle => '新增商品';

  @override
  String get productEditTitle => '编辑商品';

  @override
  String get productJanCode => 'JAN 码';

  @override
  String get productName => '商品名';

  @override
  String get productCategory => '分类';

  @override
  String get productPrice => '价格';

  @override
  String get productSave => '保存';

  @override
  String get productValidationRequired => '请输入 JAN 码和商品名';

  @override
  String get dashTodayTasks => '今日工作';

  @override
  String get taskPackingWait => '待打包';

  @override
  String get taskShippingWait => '待出库';

  @override
  String get searchTitle => '搜索';

  @override
  String get searchHint => '按JAN、单据编号或往来单位名称搜索';

  @override
  String get searchNoQuery => '可跨入库、出库、调拨和商品进行搜索。';

  @override
  String get searchEmpty => '没有匹配结果';

  @override
  String get searchEmptyBody => '请尝试其他关键词。';

  @override
  String get searchKindStock => '商品';

  @override
  String get searchKindDelivery => '入库';

  @override
  String get searchKindShipment => '出库';

  @override
  String get searchKindPickList => '拣货';

  @override
  String get searchKindTransfer => '调拨';

  @override
  String get userMgmtTitle => '用户管理';

  @override
  String get userMgmtEmpty => '暂无用户';

  @override
  String get userMgmtEmptyBody => '成员首次登录后将显示在此处。';

  @override
  String get userMgmtAddRole => '添加角色';

  @override
  String get userMgmtNoRoles => '尚未分配角色';

  @override
  String get userMgmtAllRolesHeld => '该用户已拥有所有角色。';

  @override
  String get userMgmtRemoveRoleTitle => '移除角色？';

  @override
  String userMgmtRemoveRoleBody(String role, String name) {
    return '确定要从 $name 移除 $role 吗？';
  }

  @override
  String get userMgmtRemoveRoleAction => '移除';

  @override
  String get userMgmtWarehousesLabel => '仓库权限';

  @override
  String get userMgmtAddWarehouse => '添加仓库';

  @override
  String get userMgmtNoWarehouses => '未分配仓库（系统管理员可访问所有仓库，其他人则无法访问任何仓库）';

  @override
  String get userMgmtAllWarehousesHeld => '该用户已拥有所有仓库的权限。';

  @override
  String get userMgmtRemoveWarehouseTitle => '移除仓库权限？';

  @override
  String userMgmtRemoveWarehouseBody(String warehouse, String name) {
    return '确定要从 $name 移除 $warehouse 吗？';
  }

  @override
  String get userMgmtRemoveWarehouseAction => '移除';

  @override
  String get connectorsTitle => '连接器';

  @override
  String get connectorsEmpty => '尚未注册任何连接器';

  @override
  String get connectorsEmptyBody => '注册的外部系统将显示在此处。';

  @override
  String get connectorNoAdapterYet => '尚未实现同步逻辑——此处仅注册连接信息，不会进行任何同步。';

  @override
  String get connectorEnabled => '已启用';

  @override
  String get connectorDisabled => '已停用';

  @override
  String get connectorNeverRun => '尚无运行记录';

  @override
  String get aiReviewTitle => 'AI 审核';

  @override
  String get aiReviewEmpty => '暂无待审核结果';

  @override
  String get aiReviewEmptyBody => 'AI 提取的结果会显示在此处，直到有人确认或拒绝。';

  @override
  String aiReviewLinesCount(int count) {
    return '提取了 $count 行';
  }

  @override
  String aiReviewConfidence(String percent) {
    return '置信度 $percent%';
  }

  @override
  String get aiReviewConfirm => '确认';

  @override
  String get aiReviewReject => '拒绝';

  @override
  String get aiReviewRejectTitle => '拒绝该结果？';

  @override
  String get aiReviewRejectHint => '原因（可选）';

  @override
  String get aiReviewConfirmed => '已确认';

  @override
  String get aiReviewRejected => '已拒绝';

  @override
  String get featPutaway => '上架';

  @override
  String get featPutawayDesc => '将已收货的库存分配到货位';

  @override
  String get nextStepPutaway => '前往上架';

  @override
  String get nextStepPacking => '前往包装';

  @override
  String get nextStepInspection => '前往检验';

  @override
  String get putawayTitle => '上架';

  @override
  String get putawayNeedsWarehouse => '请先选择仓库';

  @override
  String get putawayNeedsWarehouseBody => '上架作业只在单个仓库内进行。请在上方的仓库切换中选择目标仓库。';

  @override
  String get putawayLocationsOff => '该仓库未启用货位管理';

  @override
  String get putawayLocationsOffBody =>
      '不使用货位的仓库没有上架作业。在仓库设置中启用货位管理后，作业会出现在这里。';

  @override
  String get putawayEmpty => '没有待上架的库存';

  @override
  String get putawayEmptyBody => '所有已收货的商品都已分配到货位。';

  @override
  String putawayPendingCount(int count) {
    return '$count 个商品';
  }

  @override
  String get putawayQueueHint => '已收货但尚未分配货位的库存。点击后扫描货位条码。';

  @override
  String get putawayPendingLabel => '待上架';

  @override
  String get putawayNoSuggestion => '无推荐货位';

  @override
  String putawaySuggested(String code) {
    return '推荐：$code';
  }

  @override
  String get putawayScanLocation => '扫描货位';

  @override
  String get putawayScanLocationHint => '扫描货架条码';

  @override
  String putawayBinNotFound(String code) {
    return '该仓库没有名为「$code」的货位';
  }

  @override
  String putawayBinInactive(String code) {
    return '$code 是已停用的货位';
  }

  @override
  String get putawayBinCurrent => '该货位当前库存';

  @override
  String get putawayBinEmpty => '空';

  @override
  String get putawayThisTime => '本次上架数量';

  @override
  String putawayOfPending(int pending) {
    return '/ 剩余 $pending';
  }

  @override
  String get putawayQuantityRequired => '请输入 1 以上的数量';

  @override
  String putawayQuantityTooLarge(int max) {
    return '待上架数量最多为 $max';
  }

  @override
  String get putawayConfirm => '确认上架';

  @override
  String putawayConfirmed(int quantity, String bin, int pendingAfter) {
    return '已将 $quantity 放入 $bin（剩余 $pendingAfter）';
  }

  @override
  String get actionOk => '确定';

  @override
  String scanWrongItem(String expected) {
    return '商品不符（应为 $expected）';
  }

  @override
  String scanExpecting(String expected) {
    return '目标：请将 $expected 对准取景框';
  }

  @override
  String get scanNothingYet => '尚未扫描';

  @override
  String scanAcceptedCount(int count) {
    return '已扫描 $count 件';
  }

  @override
  String get scanResultOk => 'OK';

  @override
  String get scanResultDuplicate => '重复（已忽略）';

  @override
  String get scanResultNg => 'NG';

  @override
  String get scanManualEntry => '手动输入';

  @override
  String get scanManualEntryHint => 'JAN / 条码';

  @override
  String get scanDone => '完成';

  @override
  String get pickScanToConfirm => '请扫描该商品的 JAN 后再确定数量';

  @override
  String get pickScanned => '扫描已确认';

  @override
  String get pickScanAction => '扫描';

  @override
  String get taskInboundPlanned => '预计入库';

  @override
  String get actionEdit => '编辑';

  @override
  String get autopackAction => '自动计算箱数';

  @override
  String autopackTotal(int total) {
    return '总数量 $total';
  }

  @override
  String get autopackPerCarton => '每箱数量';

  @override
  String get autopackHint => '输入每箱可装的数量，系统会算出所需箱数。';

  @override
  String autopackBoxes(int boxes) {
    return '箱数 $boxes';
  }

  @override
  String autopackEven(int per) {
    return '每箱 $per 个';
  }

  @override
  String autopackSplit(int full, int per, int last) {
    return '$full 箱 × $per 个 ＋ 最后一箱 $last 个';
  }

  @override
  String get autopackConfirm => '按此箱数创建';

  @override
  String autopackDone(int boxes, int per) {
    return '已创建 $boxes 箱（每箱 $per 个）';
  }

  @override
  String get printCartonLabels => '打印全部箱标签';

  @override
  String get printThisLabel => '箱标签';

  @override
  String get shipmentParcelsAction => '出库批次记录';

  @override
  String get shipmentParcelsTitle => '出库批次记录';

  @override
  String get shipmentParcelsEmpty => '尚未出库';

  @override
  String get shipmentParcelsEmptyBody => '出库确认后，实际发出的批次和序列号会显示在这里。';

  @override
  String get shipmentParcelReversalTag => '已撤销';

  @override
  String get shipLogisticsSection => '配送信息';

  @override
  String get shipLogisticsUnset => '未填写';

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
  String get shipWeightInvalid => '请输入 0 以上的重量';

  @override
  String get shipCarrier => '配送公司';

  @override
  String get shipTracking => '运单号';

  @override
  String get auditEventAiAnalysisCompleted => 'AI 分析完成';

  @override
  String get auditEventAiConfirmed => '已确认 AI 结果';

  @override
  String get auditEventAiRejected => '已拒绝 AI 结果';

  @override
  String get auditEventAttachmentUploaded => '已上传附件';

  @override
  String get auditEventCountCancelled => '盘点已取消';

  @override
  String get auditEventCountCompleted => '盘点已完成';

  @override
  String get auditEventCountStarted => '盘点已开始';

  @override
  String get auditEventInspectionConfirmed => '已确认检验';

  @override
  String get auditEventInspectionStarted => '检验已开始';

  @override
  String get auditEventInventoryAdjusted => '库存已调整';

  @override
  String get auditEventPartnerCreated => '已创建往来单位';

  @override
  String get auditEventPartnerUpdated => '已更新往来单位';

  @override
  String get auditEventPickListCancelled => '拣货已取消';

  @override
  String get auditEventPickListCompleted => '拣货已完成';

  @override
  String get auditEventPickListStarted => '拣货已开始';

  @override
  String get auditEventProductCreated => '已创建商品';

  @override
  String get auditEventProductUpdated => '已更新商品';

  @override
  String get auditEventPurchaseOrderApproved => '采购单已批准';

  @override
  String get auditEventPurchaseOrderCancelled => '采购单已取消';

  @override
  String get auditEventPurchaseOrderCompleted => '采购单已完成';

  @override
  String get auditEventPurchaseOrderCreated => '已创建采购单';

  @override
  String get auditEventPurchaseOrderRejected => '采购单已拒绝';

  @override
  String get auditEventPurchaseOrderSubmitted => '采购单已提交';

  @override
  String get auditEventPutawayConfirmed => '已确认上架';

  @override
  String get auditEventReceivingCancelled => '收货已取消';

  @override
  String get auditEventReceivingConfirmed => '收货已确认';

  @override
  String get auditEventReportDeleted => '报表已删除';

  @override
  String get auditEventReportSaved => '报表已保存';

  @override
  String get auditEventSalesOrderApproved => '销售单已批准';

  @override
  String get auditEventSalesOrderCancelled => '销售单已取消';

  @override
  String get auditEventSalesOrderCompleted => '销售单已完成';

  @override
  String get auditEventSalesOrderCreated => '已创建销售单';

  @override
  String get auditEventSalesOrderRejected => '销售单已拒绝';

  @override
  String get auditEventSalesOrderSubmitted => '销售单已提交';

  @override
  String get auditEventShipmentAutopacked => '已自动装箱';

  @override
  String get auditEventShipmentCancelled => '发货已取消';

  @override
  String get auditEventShipmentCompleted => '发货已完成';

  @override
  String get auditEventShipmentLogisticsSet => '已设置配送信息';

  @override
  String get auditEventTransferApproved => '调拨已批准';

  @override
  String get auditEventTransferCancelled => '调拨已取消';

  @override
  String get auditEventTransferCreated => '已创建调拨';

  @override
  String get auditEventTransferPickingStarted => '调拨拣货已开始';

  @override
  String get auditEventTransferReceived => '调拨已接收';

  @override
  String get auditEventTransferReceivingStarted => '调拨收货已开始';

  @override
  String get auditEventTransferRejected => '调拨已拒绝';

  @override
  String get auditEventTransferShipped => '调拨已发出';

  @override
  String get auditEventTransferSubmitted => '调拨已提交';

  @override
  String get auditEventUserRoleAssigned => '已分配角色';

  @override
  String get auditEventUserRoleRevoked => '已撤销角色';

  @override
  String get auditEventUserWarehouseAssigned => '已授予仓库权限';

  @override
  String get auditEventUserWarehouseRevoked => '已撤销仓库权限';

  @override
  String get auditEventWorkOrderCancelled => '流通加工已中止';

  @override
  String get auditEventWorkOrderCompleted => '工单已完成';

  @override
  String get auditEventWorkOrderCreated => '已创建工单';

  @override
  String get auditEventWorkOrderStarted => '工单已开始';

  @override
  String get dashNotificationsTitle => '通知';

  @override
  String get dashNotificationsEmpty => '目前没有需要处理的通知';

  @override
  String notifCount(int count) {
    return '$count 件';
  }

  @override
  String get notifFailedInspection => '检验不合格';

  @override
  String get notifOutstandingPlans => '待入库';

  @override
  String get notifPutawayPending => '待上架';

  @override
  String get notifOpenPicking => '拣货中';

  @override
  String get sidebarCollapse => '折叠菜单';

  @override
  String get sidebarExpand => '展开菜单';

  @override
  String get menuFilter => '筛选菜单';

  @override
  String get menuFilterNoMatch => '没有匹配的菜单项';

  @override
  String get unknownLocation => '找不到该页面。请从菜单中重新选择。';

  @override
  String get close => '关闭';

  @override
  String get shortcutsTitle => '键盘快捷键';

  @override
  String get shortcutsHelp => '显示键盘快捷键';

  @override
  String get shortcutFocusScan => '聚焦扫描框';

  @override
  String get shortcutToggleSidebar => '折叠或展开菜单';

  @override
  String get shortcutGlobalSearch => '打开全局搜索';

  @override
  String get shortcutSwitchTab => '切换到第 N 个标签';

  @override
  String get shortcutShowHelp => '显示此列表';

  @override
  String get productSku => 'SKU';

  @override
  String get productSkuHint => '内部编号（可选）';

  @override
  String get productTracking => '追踪方式';

  @override
  String get trackUntracked => '不追踪';

  @override
  String get trackLot => '批次';

  @override
  String get trackSerial => '序列号';

  @override
  String get trackLotAndSerial => '批次＋序列号';

  @override
  String get trackExpiry => '有效期';

  @override
  String get productBaseUnit => '基本单位';

  @override
  String get productRequiresInspection => '到货必须检品';

  @override
  String get productRequiresInspectionHint =>
      '开启后，此商品到货时将保留为待检品（QC_PENDING），需完成检品后才能拣货或出库。';

  @override
  String get productPickingRule => '拣货顺序';

  @override
  String get productPickingRuleHint => '库存的默认领用顺序。仓库可单独覆盖此设置。';

  @override
  String get pickRuleFifo => '先进先出（FIFO）';

  @override
  String get pickRuleFefo => '效期优先（FEFO）';

  @override
  String get pickRuleLifo => '后进先出（LIFO）';

  @override
  String get pickRuleManual => '每次手动选择（MANUAL）';

  @override
  String productCodeCount(int count) {
    return '$count 个条码';
  }

  @override
  String productPackUnit(String code, String factor, String base) {
    return '$code = $factor$base';
  }

  @override
  String productScanAlreadyUsed(String name) {
    return '该条码已属于「$name」';
  }

  @override
  String get stockPositionTitle => '库存明细';

  @override
  String get stockAvailable => '可用';

  @override
  String get stockReserved => '已预留';

  @override
  String get stockAllocated => '已分配';

  @override
  String get stockUnavailable => '不可发货';

  @override
  String get stockOverPromised => '预留超过可用库存';

  @override
  String get stockNotLinkedToProduct => '该JAN尚未登记到商品库';

  @override
  String stockPositionLot(String code) {
    return '批次 $code';
  }

  @override
  String get stockPositionNoParcels => '暫无明细';

  @override
  String get productDetailTitle => '商品详情';

  @override
  String get productEdit => '编辑';

  @override
  String get productBarcodesSection => '条码';

  @override
  String get productBarcodeAdd => '添加条码';

  @override
  String get productBarcodePrimary => '主条码';

  @override
  String get productBarcodeType => '类型';

  @override
  String get productBarcodeUnit => '单位（可选）';

  @override
  String productBarcodeQtyPerScan(String qty) {
    return '1次扫描 = $qty';
  }

  @override
  String get productBarcodeRemoveQ => '要删除该条码吗？';

  @override
  String get productBarcodeRemoveBody => '将无法再通过该条码扫描到商品。商品本身保留。';

  @override
  String get productBarcodeEmpty => '暂无条码';

  @override
  String get productUnitsSection => '单位';

  @override
  String get productUnitAdd => '添加单位';

  @override
  String get productUnitFactor => '换算数';

  @override
  String get productUnitBase => '基本';

  @override
  String get productUnitRemoveQ => '要删除此单位吗？';

  @override
  String get productUnitRemoveBody => '此包装单位将无法再选择。基本单位或仍被条码引用的单位无法删除。';

  @override
  String get productLotsSection => '批次';

  @override
  String get productLotsEmpty => '暂无批次记录';

  @override
  String productLotExpiryOn(String date) {
    return '有效期 $date';
  }

  @override
  String productLotDaysLeft(int days) {
    return '剩余$days天';
  }

  @override
  String get productLotExpired => '已过期';

  @override
  String productLotSerialCount(int count) {
    return '$count 个序列号';
  }

  @override
  String get productSerialsSection => '序列号';

  @override
  String get productSerialsEmpty => '暂无序列号记录';

  @override
  String get productSerialFilterAll => '全部';

  @override
  String get serialInStock => '在库';

  @override
  String get serialShipped => '已发货';

  @override
  String get serialReturned => '退货';

  @override
  String get serialScrapped => '废弃';

  @override
  String get serialHold => '保留';

  @override
  String get productSerialChangeStatus => '更改状态';

  @override
  String get productSerialStatus => '状态';

  @override
  String get productSerialNote => '备注（可选）';

  @override
  String get whpSection => '本仓库设置';

  @override
  String get whpNone => '本仓库没有专用设置';

  @override
  String get whpNoWarehouse => '选择仓库后可设置';

  @override
  String get whpEdit => '设置';

  @override
  String get whpDefaultLocation => '默认库位';

  @override
  String get whpDefaultLocationHint => '货架编号（留空即清除）';

  @override
  String get whpMinStock => '最小库存';

  @override
  String get whpReorderPoint => '补货点';

  @override
  String get whpMaxStock => '最大库存';

  @override
  String get whpPickPriority => '拣货优先级';

  @override
  String get whpPutawayRule => '上架规则';

  @override
  String get putawayManual => '手动';

  @override
  String get putawayFixed => '固定库位';

  @override
  String get putawayConsolidate => '合并到同品';

  @override
  String get putawayNearestEmpty => '最近的空位';

  @override
  String get whpLeadTime => '提前期（天）';

  @override
  String get whpSupplier => '首选供应商';

  @override
  String get whpClear => '删除本仓库设置';

  @override
  String get whpClearQ => '要删除本仓库的设置吗？';

  @override
  String get whpClearBody => '默认库位与补货点将被清除，也不会再出现在补货建议中。';

  @override
  String get whpNeedsReorder => '低于补货点';

  @override
  String get featExpiringLots => '有效期管理';

  @override
  String get featExpiringLotsDesc => '列出临期与过期批次';

  @override
  String get featReservations => '预留与分配';

  @override
  String get featReservationsDesc => '为订单预留的库存及其分配来源';

  @override
  String get featLocations => '库位';

  @override
  String get featLocationsDesc => '区域·通道·货架·层的层级与类型';

  @override
  String get featReplenishment => '补货建议';

  @override
  String get featReplenishmentDesc => '低于补货点的商品与建议订购量';

  @override
  String get featStockReconciliation => '库存对账';

  @override
  String get featStockReconciliationDesc => '库存水位与实际库存不一致之处';

  @override
  String get expiryTitle => '有效期管理';

  @override
  String expiryHorizon(int days) {
    return '$days天内';
  }

  @override
  String get expiryEmpty => '没有临期批次';

  @override
  String get expiryEmptyBody => '此期间内没有到期批次。放宽期间可查看更久之后的情况。';

  @override
  String expiryExpiredCount(int count) {
    return '已过期 $count 件';
  }

  @override
  String expirySoonCount(int count) {
    return '临期 $count 件';
  }

  @override
  String get reservationsTitle => '预留与分配';

  @override
  String get reservationsEmpty => '没有预留';

  @override
  String get reservationsEmptyBody => '为订单或发货预留的库存会显示在这里。';

  @override
  String get reservationStatusActive => '有效';

  @override
  String get reservationStatusFulfilled => '已履行';

  @override
  String get reservationStatusReleased => '已释放';

  @override
  String get reservationStatusAll => '全部';

  @override
  String get reservationLapsed => '已失效';

  @override
  String reservationFor(String type, String id) {
    return '$type $id';
  }

  @override
  String get refSalesOrder => '销售订单';

  @override
  String get refShipment => '发货';

  @override
  String get refTransfer => '调拨';

  @override
  String get refWorkOrder => '工单';

  @override
  String get refManual => '手动';

  @override
  String reservationQuantity(String qty) {
    return '预留 $qty';
  }

  @override
  String reservationAllocated(String qty) {
    return '已分配 $qty';
  }

  @override
  String reservationUnallocated(String qty) {
    return '未分配 $qty';
  }

  @override
  String reservationFulfilled(String qty) {
    return '已发货 $qty';
  }

  @override
  String get reservationRelease => '释放';

  @override
  String get reservationReleaseQ => '要释放该预留吗？';

  @override
  String get reservationReleaseBody => '预留的库存将恢复可用，分配也会取消。记录会保留。';

  @override
  String get reservationFulfil => '标记为已出库';

  @override
  String get reservationFulfilTitle => '记录为已出库';

  @override
  String get reservationFulfilBody => '不会移动库存。出库另有记录，这里只记录承诺已经兑现。';

  @override
  String get reservationFulfilQuantity => '数量';

  @override
  String get reservationAllocationsTitle => '分配来源';

  @override
  String get reservationNoAllocations => '尚未选择来源';

  @override
  String get overAllocatedTitle => '分配超额';

  @override
  String get overAllocatedBody => '库存低于已分配数量：发货先取走了。需要释放分配或补充库存。';

  @override
  String overAllocatedRow(String quantity, String allocated, String over) {
    return '库存 $quantity / 已分配 $allocated（超额 $over）';
  }

  @override
  String get stockReconciliationTitle => '库存对账';

  @override
  String get stockReconciliationEmpty => '没有差异';

  @override
  String get stockReconciliationEmptyBody => '库存水位与实际库存一致。';

  @override
  String get stockReconciliationReasonUnlinked => '未关联商品的JAN码';

  @override
  String get stockReconciliationReasonDrift => '数量差异';

  @override
  String stockReconciliationLevels(int qty) {
    return '库存水位 $qty';
  }

  @override
  String stockReconciliationUnits(int qty) {
    return '实际库存 $qty';
  }

  @override
  String stockReconciliationDrift(String diff) {
    return '差额 $diff';
  }

  @override
  String get locationsTitle => '库位';

  @override
  String get locationsEmpty => '暂无库位';

  @override
  String get locationsEmptyBody => '登记区域或货架后，将在此显示为层级。';

  @override
  String get locationsNoWarehouse => '选择仓库后可查看';

  @override
  String get locationAdd => '添加库位';

  @override
  String get locationCode => '编号';

  @override
  String get locationName => '名称（可选）';

  @override
  String get locationType => '类型';

  @override
  String get locationParent => '上级库位（可选）';

  @override
  String get locationBarcode => '标签条码（可选）';

  @override
  String get locationShowInactive => '显示停用';

  @override
  String get binStockAction => '按库位查看库存';

  @override
  String get binStockTitle => '按库位查看库存';

  @override
  String get binStockEmpty => '此仓库没有库位';

  @override
  String get binStockBinEmpty => '空';

  @override
  String binStockTotalUnits(int qty) {
    return '共 $qty 件';
  }

  @override
  String get locationPickable => '可拣货';

  @override
  String get locationReceivable => '可收货';

  @override
  String get locationShipping => '发货';

  @override
  String get locationQuarantine => '隔离';

  @override
  String get locationVirtual => '虚拟';

  @override
  String get locationInactive => '停用';

  @override
  String locationOnHand(String qty) {
    return '库存 $qty';
  }

  @override
  String get locTypeStorage => '存储';

  @override
  String get locTypePicking => '拣货';

  @override
  String get locTypeReceiving => '收货';

  @override
  String get locTypeQc => '质检';

  @override
  String get locTypePacking => '包装';

  @override
  String get locTypeShipping => '发货';

  @override
  String get locTypeQuarantine => '隔离';

  @override
  String get locTypeDamaged => '破损';

  @override
  String get locTypeReturn => '退货';

  @override
  String get locTypeTransit => '在途';

  @override
  String get locTypeVirtual => '虚拟';

  @override
  String get replenishmentTitle => '补货建议';

  @override
  String get replenishmentEmpty => '没有需要补货的商品';

  @override
  String get replenishmentEmptyBody => '设置了补货点的商品均高于补货点。';

  @override
  String replenishmentSuggest(String qty) {
    return '建议订购 $qty';
  }

  @override
  String replenishmentShortfall(String qty) {
    return '距补货点 $qty';
  }

  @override
  String replenishmentBlocked(String qty) {
    return '其中不可发货 $qty';
  }

  @override
  String replenishmentLeadTime(int days) {
    return '提前期 $days 天';
  }

  @override
  String get replenishmentNoWarehouse => '选择仓库后可查看';

  @override
  String get exceptionsTitle => '异常、不一致';

  @override
  String get exceptionsEmpty => '没有未处理的异常';

  @override
  String get exceptionsEmptyBody => '入库、检验、上架中发现的不一致会显示在这里。';

  @override
  String get exceptionsNoWarehouse => '选择仓库后显示';

  @override
  String get exceptionsAllCategories => '全部工序';

  @override
  String get exceptionCategoryReceiving => '入库';

  @override
  String get exceptionCategoryQc => '检验';

  @override
  String get exceptionCategoryPutaway => '上架';

  @override
  String get exceptionShowClosed => '同时显示已处理';

  @override
  String get exceptionSeverityBlocker => '需处理';

  @override
  String get exceptionSeverityWarning => '注意';

  @override
  String get exceptionSeverityInfo => '参考';

  @override
  String get exceptionAcknowledge => '已确认';

  @override
  String get exceptionAcknowledged => '已确认';

  @override
  String get exceptionResolve => '记录处理';

  @override
  String get exceptionResolved => '已处理';

  @override
  String get exceptionCancelled => '已取消';

  @override
  String get exceptionResolveTitle => '记录处理结果';

  @override
  String get exceptionResolutionLabel => '处理';

  @override
  String get exceptionResolutionAccepted => '按现状受理';

  @override
  String get exceptionResolutionSupplierClaim => '联系供应商';

  @override
  String get exceptionResolutionReturned => '已退回';

  @override
  String get exceptionResolutionScrapped => '已废弃';

  @override
  String get exceptionResolutionCorrected => '已订正录入';

  @override
  String get exceptionResolutionRecounted => '已重新盘点';

  @override
  String get exceptionResolutionNoAction => '无需处理';

  @override
  String get exceptionNoteLabel => '备注（可选）';

  @override
  String get exceptionNoteRequiredLabel => '备注（必填）';

  @override
  String get exceptionNoteHint => '写明做了什么';

  @override
  String get exceptionNoteRequired => '该处理需要填写备注';

  @override
  String get exceptionStockNotMovedHint => '这里仅记录处理结果。如需变动库存，请通过库存调整进行。';

  @override
  String exceptionQuantity(int qty) {
    return '数量 $qty';
  }

  @override
  String exceptionLot(String lot, String expiry) {
    return '批次 $lot / 期限 $expiry';
  }

  @override
  String exceptionRaisedAt(String date) {
    return '$date 提出';
  }

  @override
  String exceptionOpenCount(int count) {
    return '未处理 $count 件';
  }

  @override
  String exceptionBlockerCount(int blockers, int open) {
    return '需处理 $blockers 件（未处理 $open 件）';
  }

  @override
  String get exceptionRaise => '登记异常';

  @override
  String get exceptionRaiseTitle => '登记一个异常';

  @override
  String get exceptionRaiseType => '类型';

  @override
  String get exceptionRaiseJanCode => 'JAN码（可选）';

  @override
  String get exceptionRaiseQuantity => '数量（可选）';

  @override
  String get exceptionRaiseNoTypes => '没有可登记的异常类型';

  @override
  String get exceptionCancel => '撤销';

  @override
  String get exceptionCancelTitle => '要撤销该异常吗？';

  @override
  String get exceptionCancelBody => '用于误登记的情况，不会记录处理结果。';

  @override
  String get exceptionCancelReasonLabel => '原因（可选）';

  @override
  String get featExceptions => '异常处理';

  @override
  String get featExceptionsDesc => '确认并处理入库、检验、上架的不一致';

  @override
  String get heldStockTitle => '无法出库的库存';

  @override
  String get heldStockEmpty => '没有无法出库的库存';

  @override
  String get heldStockEmptyBody => '待检、保留、隔离、破损等库存会列在这里，无法出库。';

  @override
  String get heldStockNoWarehouse => '选择仓库后显示';

  @override
  String get qcEffectTitle => '库存变动';

  @override
  String get qcEffectNothingMoved => '判定对象不在待检验库存中，因此库存未变动。';

  @override
  String get featHeldStock => '待检验库存';

  @override
  String get featHeldStockDesc => '查看检验完成前无法出库的库存';

  @override
  String heldStockTotal(int units, int parcels) {
    return '共 $units 件（$parcels 明细）无法出库';
  }

  @override
  String heldStockQuantity(int qty) {
    return '$qty 件';
  }

  @override
  String heldStockLot(String lot) {
    return '批次 $lot';
  }

  @override
  String heldStockExpiry(String date) {
    return '期限 $date';
  }

  @override
  String heldStockDays(int days) {
    return '已 $days 天';
  }

  @override
  String qcWillHold(int qty) {
    return '确认后不合格 $qty 件将转为无法出库的库存';
  }

  @override
  String qcEffectReleased(int qty) {
    return '合格 $qty 件已可出库';
  }

  @override
  String qcEffectHeld(int qty, String status) {
    return '不合格 $qty 件已移至 $status';
  }

  @override
  String qcEffectNotHeld(int qty) {
    return '其中 $qty 件不在待检验库存中，库存未变动';
  }

  @override
  String get putawayNoSuggestionBody => '本仓库没有可放置的货位';

  @override
  String get putawayNoHeldBin => '没有可存放不可出库库存的货位（待检、破损等）';

  @override
  String putawayLot(String lot) {
    return '批次 $lot';
  }

  @override
  String get parcelAddTitle => '记录包裹';

  @override
  String get parcelAdd => '添加包裹';

  @override
  String get parcelRemove => '删除此包裹';

  @override
  String get parcelQuantity => '数量';

  @override
  String get parcelQuantityRequired => '请输入数量';

  @override
  String get parcelLot => '批次（可选）';

  @override
  String get parcelLotHint => '纸箱上的批次';

  @override
  String get parcelExpiry => '期限（可选）';

  @override
  String get parcelExpiryNone => '未填写';

  @override
  String get parcelSerial => '序列号（可选）';

  @override
  String get parcelSerialHelp => '填写序列号时数量为 1';

  @override
  String get parcelSerialIsOne => '序列号需按 1 件记录';

  @override
  String get parcelLocation => '存放位置（可选）';

  @override
  String get parcelLocationHint => '货架或区域代码';

  @override
  String get parcelDamaged => '到货时已破损';

  @override
  String get parcelDamagedHelp => '记录为破损，无法出库。';

  @override
  String get parcelNote => '备注（可选）';

  @override
  String get parcelNoneYet => '未记录批次或序列号';

  @override
  String get parcelAllAttributed => '已全部记录';

  @override
  String parcelUnattributed(int qty) {
    return '未记录 $qty';
  }

  @override
  String parcelOverLine(int parcelled, int counted) {
    return '包裹合计 $parcelled 超过计数 $counted';
  }

  @override
  String parcelLotShort(String lot) {
    return 'L:$lot';
  }

  @override
  String get receiptAddParcelTooltip => '添加包裹';

  @override
  String get receiptDetailTitle => '入库明细';

  @override
  String get receiptLineNoParcels => '未记录批次或序列号';

  @override
  String get receiptParcelUnattributed => '未记录批次部分';

  @override
  String get receiptUnlinkedTitle => '订单外入库';

  @override
  String get receiptUnlinkedBody => '未关联到订单明细的包裹。';

  @override
  String receiptTotalUnits(int units) {
    return '共 $units 件';
  }

  @override
  String receiptHeldUnits(int units) {
    return '其中 $units 件无法出库';
  }

  @override
  String receiptLinePlannedActual(int planned, int actual) {
    return '预定 $planned / 实收 $actual';
  }

  @override
  String receiptParcelLot(String lot) {
    return '批次 $lot';
  }

  @override
  String receiptParcelExpiry(String date) {
    return '期限 $date';
  }

  @override
  String receiptParcelMovement(int id) {
    return '库存流水 #$id';
  }

  @override
  String get attachmentKindPhoto => '照片';

  @override
  String get attachmentKindDeliveryNote => '送货单';

  @override
  String get attachmentKindQcImage => '检验照片';

  @override
  String get attachmentKindDamage => '破损照片';

  @override
  String get attachmentKindDocument => '文件';

  @override
  String get attachmentKindLabel => '标签';

  @override
  String get attachmentKindOther => '其他';

  @override
  String get attachmentWithdraw => '撤回';

  @override
  String get attachmentWithdrawQ => '要撤回此附件吗？';

  @override
  String get attachmentWithdrawBody => '将从列表中移除，但记录仍会保留。';

  @override
  String get attachmentWithdrawn => '已撤回附件';

  @override
  String get attachmentWithdrawnBadge => '已撤回';

  @override
  String attachmentSize(int kb) {
    return '$kb KB';
  }

  @override
  String get attachmentNoCaption => '无说明';

  @override
  String soApprovedWithReservations(int reserved) {
    return '已批准订单（已预留 $reserved 项）';
  }

  @override
  String soApprovedWithSkips(int reserved, int skipped) {
    return '已批准订单（已预留 $reserved 项、未预留 $skipped 项）';
  }

  @override
  String get soApprovalSkipDetail => '详情';

  @override
  String get soSkippedLinesTitle => '未能预留的明细';

  @override
  String get soSkipUnlinkedJan => '该商品尚未注册';

  @override
  String soSkipInsufficientAvailable(int available, int requested) {
    return '库存不足（现有 $available / 需要 $requested）';
  }

  @override
  String get soReservationsTitle => '预留情况';

  @override
  String get soReservationFulfilled => '已出库';

  @override
  String get soCreateShipment => '创建出库单';

  @override
  String get soCreateShipmentQ => '要从此订单创建出库单吗？';

  @override
  String soShipmentCreated(int lines) {
    return '已创建出库单（$lines 项明细）';
  }

  @override
  String get soOpenShipment => '打开出库单';

  @override
  String get featWave => '波次拣货';

  @override
  String get featWaveDesc => '将多个出库单合并为一次巡查';

  @override
  String get waveListTitle => '波次拣货';

  @override
  String get waveEmpty => '暂无波次';

  @override
  String get waveEmptyBody => '可将多个出库单合并，一次巡查完成拣货。';

  @override
  String get waveCreate => '创建波次';

  @override
  String get waveChooseShipments => '选择出库单（可多选）';

  @override
  String get waveNoShipments => '没有可用的出库单';

  @override
  String get waveSelectAtLeastOne => '请至少选择一个出库单';

  @override
  String waveCreated(String code, int lists) {
    return '已创建波次 $code（$lists 个出库单）';
  }

  @override
  String waveCreatedWithSkips(String code, int lists, int skipped) {
    return '已创建波次 $code（$lists 个加入、$skipped 个跳过）';
  }

  @override
  String get waveStatusOpen => '未开始';

  @override
  String get waveStatusPicking => '进行中';

  @override
  String get waveStatusDone => '已完成';

  @override
  String get waveStatusCancelled => '已取消';

  @override
  String waveListsProgress(int picked, int total) {
    return '$picked / $total 项';
  }

  @override
  String get waveUnassigned => '未指派';

  @override
  String get waveAssignToMe => '由我负责';

  @override
  String get waveUnassign => '取消指派';

  @override
  String get waveViewSheet => '查看拣货表';

  @override
  String get waveSheetTitle => '拣货表';

  @override
  String get waveSheetEmpty => '没有可拣货的明细';

  @override
  String waveSheetTotalUnits(int total) {
    return '合计 $total 件';
  }

  @override
  String waveSheetForOrders(int count) {
    return '对应 $count 个出库单';
  }

  @override
  String get waveShortfallTitle => '缺货';

  @override
  String waveShortfallUnits(int short) {
    return '缺 $short 件';
  }

  @override
  String get waveLists => '包含的出库单';

  @override
  String get waveComplete => '完成波次';

  @override
  String get waveCompleteQ => '要完成此波次吗？其中所有出库单都将结单。';

  @override
  String waveCompleted(int count) {
    return '波次已完成（$count 项）';
  }

  @override
  String get waveIncomplete => '仍有未拣货的明细';

  @override
  String get waveCancelAction => '取消波次';

  @override
  String get waveCancelQ => '要取消此波次吗？其出库单将被释放，已记录的拣货将保留。';

  @override
  String get waveCancelled => '波次已取消';

  @override
  String get featDemand => '欠货与采购';

  @override
  String get featDemandDesc => '用库存满足待发订单，并统一采购缺口';

  @override
  String get demandTitle => '欠货与采购';

  @override
  String get demandEmpty => '没有等待中的订单';

  @override
  String get demandEmptyBody => '已批准但库存不足、未能预留的订单数量会汇总在这里。';

  @override
  String get demandFillAll => '全部从库存预留';

  @override
  String get demandFillAllQ => '将按批准时间从早到晚，把空闲库存预留给等待中的订单。是否继续？';

  @override
  String get demandNothingToFill => '没有可预留的库存';

  @override
  String demandFilled(int units) {
    return '已预留 $units 件';
  }

  @override
  String demandPoCreated(int links) {
    return '已创建采购单（关联 $links 个订单明细）';
  }

  @override
  String demandCreatePo(int count) {
    return '创建采购单（$count 个品项）';
  }

  @override
  String get demandBackordered => '欠货';

  @override
  String get demandCanFillNow => '可立即预留';

  @override
  String get demandIncoming => '在途';

  @override
  String get demandToPurchase => '需采购';

  @override
  String get demandAvailable => '空闲库存';

  @override
  String demandNeedsPurchase(int count) {
    return '需采购 $count';
  }

  @override
  String demandFillable(int count) {
    return '可预留 $count';
  }

  @override
  String get demandCovered => '已安排';

  @override
  String demandFillNow(int count) {
    return '从库存预留（$count）';
  }

  @override
  String demandWaitingOrders(int count) {
    return '等待中的订单 $count 个';
  }

  @override
  String demandLineStatus(
      int ordered, int promised, int backordered, int onOrder) {
    return '订购 $ordered 、已预留 $promised 、欠 $backordered 、采购中 $onOrder';
  }

  @override
  String get demandLineFill => '为此订单预留';

  @override
  String get demandLineFillQuantity => '预留数量';

  @override
  String demandLineFillMax(int max) {
    return '最多 $max';
  }

  @override
  String get demandPoTitle => '按欠货采购';

  @override
  String get demandPoHint => '数量默认为需采购数。少订也可以——不足部分可以从其他渠道补足。';

  @override
  String demandPoLineHint(int backordered, int toPurchase) {
    return '欠货 $backordered 、需采购 $toPurchase';
  }

  @override
  String get demandQuantity => '采购数';

  @override
  String get demandOrdered => '订购';

  @override
  String get demandPromised => '已预留';

  @override
  String get demandShipped => '已发货';

  @override
  String soSkipPartial(int reserved, int backordered) {
    return '已预留 $reserved 、欠货 $backordered';
  }

  @override
  String soCreateShipmentReadyQ(int units) {
    return '将把已预留但未发货的 $units 件加入发货。是否继续？';
  }

  @override
  String get soShipRemaining => '发出剩余部分';

  @override
  String get soFillFromStock => '从库存预留';

  @override
  String get soMoreActions => '更多操作';

  @override
  String get soReadyToShip => '待发货';

  @override
  String get soShipments => '发货';

  @override
  String get soShipmentShipped => '已发货';

  @override
  String get soShipmentOpen => '进行中';

  @override
  String get soLineUnlinked => '该 JAN 未登记商品，无法预留';

  @override
  String soLineOnOrder(int count) {
    return '采购中 $count';
  }

  @override
  String get soFillLine => '为此明细预留';

  @override
  String get poCreateRemainingDeliveryPlan => '为剩余部分创建到货计划';

  @override
  String get poDeliveryPlans => '到货计划';

  @override
  String get poPlanReceived => '已到货';

  @override
  String get poPlanOpen => '待到货';

  @override
  String get poLinePlanned => '计划';

  @override
  String get poLineReceived => '已到货';

  @override
  String get poLineOutstanding => '未到货';

  @override
  String get poLineForOrders => '本采购对应的订单';

  @override
  String get reconOpenPurchaseOrder => '打开采购单';

  @override
  String get reconLinkPurchaseOrder => '关联采购单';

  @override
  String get reconNoPurchaseOrderToLink => '没有可关联的采购单';

  @override
  String reconLinkedPurchaseOrder(String number) {
    return '已关联到 $number';
  }

  @override
  String reservationAllocatedShort(int allocated, int short) {
    return '已分配 $allocated 件（$short 件未找到库存）';
  }

  @override
  String reservationAllocatedDone(int allocated) {
    return '已分配 $allocated 件';
  }

  @override
  String reservationManualNoProduct(String jan) {
    return '找不到 JAN 为 $jan 的商品';
  }

  @override
  String get reservationManualCreated => '已创建预留';

  @override
  String get reservationManualAdd => '手动预留';

  @override
  String get reservationReleaseAllocation => '取消分配';

  @override
  String get reservationAllocate => '分配库存';

  @override
  String get reservationManualNote => '用途、备注';

  @override
  String get reservationManualSubmit => '预留';

  @override
  String get demandPoNeedSupplier => '请输入供应商';

  @override
  String demandPoOverLinked(int linked, int quantity) {
    return '关联 $linked 超过采购数 $quantity';
  }

  @override
  String demandPoLineOverLinked(int backordered) {
    return '超过该订单的欠货 $backordered';
  }

  @override
  String demandPoCreateN(int count) {
    return '创建采购单（$count 家）';
  }

  @override
  String demandPoProductHint(int backordered, int toPurchase, int incoming) {
    return '欠货 $backordered 、需采购 $toPurchase 、在途 $incoming';
  }

  @override
  String demandPoProductTotal(int total) {
    return '该商品采购合计 $total';
  }

  @override
  String get demandPoSplitSupplier => '拆分到其他供应商';

  @override
  String get demandPoRemoveRow => '移除此供应商';

  @override
  String get demandPoLinksTitle => '本采购用于哪些订单';

  @override
  String get demandPoAutoLink => '按先后自动分配';

  @override
  String get demandPoNoWaiting => '没有等待的订单——全部为预购';

  @override
  String demandPoLineWaiting(int backordered, int onOrder) {
    return '欠货 $backordered 、采购中 $onOrder';
  }

  @override
  String demandPoRowSummary(int linked, int ahead) {
    return '已关联 $linked 、预购（未关联）$ahead';
  }

  @override
  String demandPosCreated(int count) {
    return '已创建 $count 张采购单';
  }

  @override
  String get demandAheadOnly => '仅预购';

  @override
  String demandIncomingBreakdown(int incoming) {
    return '在途 $incoming（按供应商）';
  }

  @override
  String demandIncomingBreakdownAhead(int incoming, int ahead) {
    return '在途 $incoming（其中预购 $ahead）';
  }

  @override
  String demandIncomingPo(int outstanding) {
    return '待到 $outstanding';
  }

  @override
  String demandIncomingPoAhead(int outstanding, int ahead) {
    return '待到 $outstanding（预购 $ahead）';
  }

  @override
  String get demandIncomingAhead => '预购在途';

  @override
  String get poLinkEditTitle => '关联销售订单';

  @override
  String poLinkOverOrdered(int ordered) {
    return '超过该订单的订购数 $ordered';
  }

  @override
  String poLinkSaved(int linked, int reserved, int released) {
    return '已保存关联（关联 $linked、从到货预留 $reserved、释放 $released）';
  }

  @override
  String poLinkLineSummary(int quantity, int received) {
    return '采购 $quantity 、已到货 $received';
  }

  @override
  String get poLinkHint =>
      '到货会自动预留给已关联的订单。更改关联时，本采购已预留的数量也会随之转移。未关联的数量作为预购库存，留给下一张订单。';

  @override
  String get poLinkNoCandidates => '没有等待该商品的已批准订单';

  @override
  String poLinkCandidateStatus(
      int ordered, int promised, int backordered, int onOrder) {
    return '订购 $ordered 、已预留 $promised 、欠 $backordered 、采购中 $onOrder';
  }

  @override
  String poLinkFilled(int filled) {
    return '已从本采购到货预留 $filled';
  }

  @override
  String get poLinkQuantity => '关联数';

  @override
  String poLinkReleaseWarning(int count) {
    return '保存后将解除该订单已预留的 $count 个';
  }

  @override
  String get poLinkReleaseTitle => '要解除预留吗？';

  @override
  String get poLinkReleaseBody =>
      '已到货并预留的商品将从以下订单中移除。移除的数量会转给其他关联订单，若没有则回到可用库存。';

  @override
  String poLinkReleaseLine(String order, int count) {
    return '$order：解除 $count 个';
  }

  @override
  String get poLinkReleaseConfirm => '解除并保存';

  @override
  String poLineLinkedAhead(int linked, int ahead) {
    return '关联订单 $linked 、预购 $ahead';
  }

  @override
  String get poLinkEdit => '编辑关联';

  @override
  String poDemandFilled(int filled) {
    return '（到货已预留 $filled）';
  }

  @override
  String get transferStatusExported => '已出口';

  @override
  String get transferExportBadge => '出口';

  @override
  String transferCrossBorderExport(String country) {
    return '这是跨境调拨至$country。出库即从库存中扣除，不会有入库。';
  }

  @override
  String transferCrossBorderReceived(String country) {
    return '$country的仓库已设置为接收跨境货物，将像普通调拨一样入库。';
  }

  @override
  String get transferExportNotice =>
      '跨国转运：出库时即从实际库存中扣除，没有入库。发往海外合作方或分店的出货，在出库时选择出货目的地卡，即会按目的地记录到「海外虚拟库存」。';

  @override
  String get transferCrossBorderReceivedNotice => '跨境调拨：目的仓库接收跨境货物，因此会入库。';

  @override
  String transferCompletePickingExportBody(String warehouse) {
    return '货物从$warehouse出库，并作为出口从库存中扣除。本次调拨无需入库即完成。';
  }

  @override
  String get whRoleEdit => '国家与角色';

  @override
  String get whRoleSaved => '已保存仓库国家与角色';

  @override
  String get whRoleCountry => '国家';

  @override
  String get whRoleCountryCode => '国家代码（2位字母）';

  @override
  String get whRoleReceivesCrossBorder => '接收跨境调拨并持有库存';

  @override
  String get whRoleReceivesCrossBorderHint =>
      '关闭时，从其他国家调拨到本仓库的货物在出库时即从库存扣除。若要从本仓库向个别客户发货，请开启。';

  @override
  String get countryJP => '日本';

  @override
  String get countryCN => '中国';

  @override
  String get countryOther => '其他';

  @override
  String get supplierNamesSection => '各供应商的叫法';

  @override
  String get supplierNamesHint =>
      '登记各供应商的商品名和编号后，可按其叫法搜索，也用于核对到货单。发货单据上打印本公司的商品名。';

  @override
  String get supplierNamesEmpty => '尚未登记';

  @override
  String get supplierNameAdd => '添加叫法';

  @override
  String get supplierNameEdit => '编辑叫法';

  @override
  String get supplierNameSaved => '已保存叫法';

  @override
  String get supplierNameNoSuppliers => '请先登记供应商';

  @override
  String get supplierNameSupplier => '供应商';

  @override
  String get supplierNameName => '供应商的商品名';

  @override
  String get supplierNameCode => '供应商的编号（可选）';

  @override
  String get supplierNameNote => '备注（可选）';

  @override
  String supplierNameCodeLabel(String code) {
    return '编号 $code';
  }

  @override
  String poLineSupplierName(String name) {
    return '供应商叫法：$name';
  }

  @override
  String get featVirtualStock => '海外虚拟库存';

  @override
  String get featVirtualStockDesc =>
      '按目的地卡汇总出货记录和下游告知的库存数，查看推定库存和减少趋势（按月・按商品／厂商的图表）。与自有库存分开';

  @override
  String get virtualTitle => '海外仓库虚拟库存';

  @override
  String get virtualExplain =>
      '发往海外的商品已从实际库存中扣除。这里是根据日本发货和手动录入实数得出的虚拟数量，不用于预留或发货。';

  @override
  String get virtualNoWarehouse => '没有海外仓库';

  @override
  String get virtualNoWarehouseBody => '在仓库的“国家与角色”中设置国家后即会显示在这里。';

  @override
  String get virtualWarehouse => '仓库';

  @override
  String get virtualFromMonth => '起始月';

  @override
  String get virtualToMonth => '结束月';

  @override
  String virtualRangeTotal(String from, String to) {
    return '$from 至 $to 合计';
  }

  @override
  String get virtualByMonth => '按月';

  @override
  String get virtualByProduct => '按商品';

  @override
  String get virtualEmpty => '该期间没有记录';

  @override
  String get virtualOpening => '期初';

  @override
  String get virtualArrived => '来自日本';

  @override
  String get virtualAdjusted => '手动增减';

  @override
  String get virtualCountDiff => '与实数之差';

  @override
  String get virtualClosing => '期末';

  @override
  String get virtualMonth => '月';

  @override
  String virtualProductLine(int opening, int arrived, int change) {
    return '期初 $opening 、来自日本 +$arrived 、增减 $change';
  }

  @override
  String virtualLastCount(String date, int counted) {
    return '最近实数 $date：$counted';
  }

  @override
  String get virtualRecord => '录入实数或增减';

  @override
  String get virtualRecorded => '已记录';

  @override
  String get virtualHistory => '记录历史';

  @override
  String virtualBalanceThatDay(int balance) {
    return '当日数量 $balance';
  }

  @override
  String virtualEntryExport(int quantity, String number) {
    return '来自日本 +$quantity（$number）';
  }

  @override
  String virtualEntryCount(int counted) {
    return '实数 $counted';
  }

  @override
  String virtualEntryAdjust(String change) {
    return '增减 $change';
  }

  @override
  String get virtualTypeCount => '实数';

  @override
  String get virtualTypeAdjust => '增减';

  @override
  String get virtualTypeCountHint => '录入当天实际存在的数量，此后的数量将以此为基础计算。';

  @override
  String get virtualTypeAdjustHint => '录入已知的出库或入库。';

  @override
  String get virtualAdjustOut => '出库（减）';

  @override
  String get virtualAdjustIn => '入库（增）';

  @override
  String get virtualCountedQuantity => '实数';

  @override
  String get virtualAdjustQuantity => '数量';

  @override
  String get virtualDate => '日期';

  @override
  String get virtualNote => '备注（可选）';

  @override
  String get chartStockTitle => '价格台账存构成';

  @override
  String get chartByWarehouse => '按仓库';

  @override
  String get chartByState => '按状态';

  @override
  String get chartShowTable => '以表格查看';

  @override
  String get chartShowChart => '以图表查看';

  @override
  String get chartEmpty => '尚无有库存的商品';

  @override
  String chartUnregisteredNote(int jans, String units) {
    return '未登记商品的 JAN $jans 个（共 $units 件）未计入图表';
  }

  @override
  String get chartUnregisteredAction => '去登记';

  @override
  String chartTopOf(int shown, int total) {
    return '库存最多的前 $shown 个商品（共 $total 个）';
  }

  @override
  String get chartFree => '空闲';

  @override
  String get chartReserved => '已预留';

  @override
  String get chartUnusable => '不可用（冻结、待检）';

  @override
  String get chartVirtualAbroad => '海外（虚拟）';

  @override
  String chartWarehouseVirtual(String name) {
    return '$name（虚拟）';
  }

  @override
  String get chartOther => '其他';

  @override
  String get chartProduct => '商品';

  @override
  String get chartTotal => '合计';

  @override
  String get recentPoTitle => '最近的采购单';

  @override
  String get recentPoEmpty => '尚无采购单';

  @override
  String recentPoDestination(String warehouse, String country) {
    return '收货仓库 $warehouse$country';
  }

  @override
  String recentPoExpected(String date) {
    return '交期 $date';
  }

  @override
  String recentPoReceived(String received, String ordered) {
    return '到货 $received / $ordered';
  }

  @override
  String get recentPoOpenAll => '查看全部采购单';

  @override
  String whTotalsCountry(String country) {
    return '合计（$country）';
  }

  @override
  String chartTopOfCountry(String country, int shown, int total) {
    return '$country：库存最多的前 $shown 个商品（共 $total 个）';
  }

  @override
  String dashOverviewCountry(String country) {
    return '概览（$country）';
  }

  @override
  String get heldStatusQcPending => '待检';

  @override
  String get heldStatusHold => '保留';

  @override
  String get heldStatusQuarantine => '隔离';

  @override
  String get heldStatusDamaged => '破损';

  @override
  String get heldStatusExpired => '过期';

  @override
  String get heldStatusBlocked => '停止出库';

  @override
  String get heldAwaitsInspection => '由检验决定合格与否';

  @override
  String get heldDispose => '处理';

  @override
  String dispTitle(String name) {
    return '处理 $name';
  }

  @override
  String get dispQuantity => '数量';

  @override
  String dispMax(int qty) {
    return '最多 $qty 件';
  }

  @override
  String get dispRelease => '恢复为良品';

  @override
  String get dispHold => '设为保留';

  @override
  String get dispQuarantine => '隔离';

  @override
  String get dispDamaged => '设为破损';

  @override
  String get dispScrap => '报废';

  @override
  String get dispReturn => '退回供应商';

  @override
  String get dispReason => '原因、退货单号等';

  @override
  String get dispReasonRequired => '报废或退货需要填写原因';

  @override
  String dispOverMax(int qty) {
    return '最多 $qty 件';
  }

  @override
  String get dispConfirm => '执行';

  @override
  String dispDone(int qty) {
    return '已处理 $qty 件';
  }

  @override
  String get mvScrap => '报废';

  @override
  String get mvReturnToSupplier => '退回供应商';

  @override
  String get bulkQcTitle => '批量检验';

  @override
  String get bulkQcGroupDate => '到货日期';

  @override
  String get bulkQcGroupPo => '采购单';

  @override
  String get bulkQcAllDates => '所有到货日期';

  @override
  String get bulkQcAllPos => '所有采购单';

  @override
  String get bulkQcNoPo => '无采购单';

  @override
  String bulkQcProductFilter(String name) {
    return '商品：$name';
  }

  @override
  String get bulkQcScanHint => '扫描JAN按商品筛选';

  @override
  String get bulkQcNoMatch => '该JAN没有待检商品';

  @override
  String get bulkQcSelectAll => '全选';

  @override
  String get bulkQcSelectNone => '取消选择';

  @override
  String bulkQcSummary(int lines, int units) {
    return '已选 $lines 行、共 $units 件';
  }

  @override
  String get bulkQcPass => '将所选作为良品完成检验';

  @override
  String get bulkQcConfirmTitle => '作为良品完成检验吗？';

  @override
  String bulkQcConfirmBody(int lines, int units) {
    return '将 $lines 行（共 $units 件）确定为良品，立即变为可出库库存。未选择的行仍保持待检。';
  }

  @override
  String bulkQcDone(int lines, int units) {
    return '已将 $lines 行（$units 件）确定为良品';
  }

  @override
  String get bulkQcEmpty => '没有待检行';

  @override
  String get bulkQcEmptyBody => '需要检验的商品入库后会列在这里。';

  @override
  String bulkQcArrived(String date) {
    return '到货 $date';
  }

  @override
  String get bulkQcRecordedBadge => '已记录';

  @override
  String get qcPassAll => '全部良品';

  @override
  String qcPassAllDone(int units) {
    return '已将 $units 件确定为良品';
  }

  @override
  String get qcFinalBadge => '已确定';

  @override
  String get qcScanHint => '扫描JAN检验对应行';

  @override
  String get qcScanNotInInspection => '此检验中没有该JAN';

  @override
  String qcScanPrompt(String name, int units) {
    return '$name：$units 件';
  }

  @override
  String get qcScanRecordEach => '单独记录';

  @override
  String receiptArrivedOn(String date) {
    return '到货日期 $date';
  }

  @override
  String get receiptArrivedOnEdit => '修改到货日期';

  @override
  String receiptArrivedOnSaved(String date) {
    return '到货日期已改为 $date';
  }

  @override
  String get featBulkInspection => '批量检验';

  @override
  String get featBulkInspectionDesc => '按到货日期、采购单或商品筛选，批量作为良品完成检验';

  @override
  String get qcCountMatch => '数量一致';

  @override
  String qcCountShort(int n) {
    return '不足 $n';
  }

  @override
  String qcCountOver(int n) {
    return '过多 $n';
  }

  @override
  String get qcCountNone => '未计数';

  @override
  String qcCountLine(int counted, int received) {
    return '检验数 $counted / 入库 $received';
  }

  @override
  String get qcEnterCount => '输入数量';

  @override
  String qcEnterCountTitle(String name) {
    return '$name 的检验数';
  }

  @override
  String qcScanCounted(String name, int counted, int received) {
    return '$name：$counted / $received';
  }

  @override
  String qcScanCountMatched(String name, int n) {
    return '$name 数量一致（$n 件）';
  }

  @override
  String get qcWrongItemTitle => '此次入库中没有该商品';

  @override
  String qcWrongItemBody(String jan) {
    return 'JAN $jan 不在本次入库中。要记录为错误商品吗？';
  }

  @override
  String get qcWrongItemRecord => '记录为错误商品';

  @override
  String get qcWrongItemDone => '已记录为错误商品';

  @override
  String qcMatchedSummary(int matched, int total) {
    return '数量一致 $matched / $total 行';
  }

  @override
  String get qcCompleteDefaultTitle => '有未检查的行';

  @override
  String qcCompleteDefaultBody(int n) {
    return '$n 个未检查的行将作为良品完成。已计数的行按计数确定。';
  }

  @override
  String get qcCompleteConfirm => '完成';

  @override
  String qcEffectCountShort(int n) {
    return '未能计数的 $n 件已转为保留';
  }

  @override
  String get qcScanPieceMode => '扫描一次计一件';

  @override
  String get qcScanPieceOn => '现在每次扫描计一件';

  @override
  String get qcScanPieceOff => '现在扫描选择商品并输入数量';

  @override
  String get qcReadNote => '读取送货单';

  @override
  String qcNoteApplied(int matched) {
    return '已将送货单的 $matched 行反映到检验';
  }

  @override
  String get qcNoteNone => '未能从送货单读取明细';

  @override
  String get qcNoteUnmatchedTitle => '未能匹配的送货单行';

  @override
  String get qcNoteUnmatchedBody => '以下行与本次入库商品不一致。若为错误商品，请记录为错误商品。';

  @override
  String qcNoteQuantity(int n) {
    return '送货单 $n';
  }

  @override
  String qcCountRemaining(int n) {
    return '剩余 $n';
  }

  @override
  String get qcCountModeAdd => '追加';

  @override
  String get qcCountModeSet => '修改合计';

  @override
  String qcCountSoFar(int counted, int received) {
    return '目前 $counted / 入库 $received';
  }

  @override
  String get qcCountAddHint => '本次计数（如一箱的数量）';

  @override
  String get qcCountSetHint => '计数合计';

  @override
  String get qcTick => '已确认商品和数量';

  @override
  String get partnerCountry => '国家';

  @override
  String get dashViewOverview => '概览';

  @override
  String get dashViewInspection => '验货';

  @override
  String get dashViewPurchasing => '采购';

  @override
  String get dashViewSales => '接单';

  @override
  String get dashAwaitingInspection => '待验货';

  @override
  String dashAwaitingBody(int inspections, int lines, int units) {
    return '$inspections单 · $lines行 · $units件';
  }

  @override
  String get dashAwaitingNone => '没有待验货';

  @override
  String get dashOpenInspections => '验货列表';

  @override
  String get dashBulkInspection => '批量验货';

  @override
  String get dashIncomingTitle => '待到货';

  @override
  String get dashIncomingEmpty => '没有待到货';

  @override
  String get dashDayToday => '今天';

  @override
  String get dashDayTomorrow => '明天';

  @override
  String get dashDayOverdue => '已逾期';

  @override
  String get dashDayNone => '日期未定';

  @override
  String get dashManualBadge => '手动';

  @override
  String dashPlanSummary(int lines, int units) {
    return '$lines种 · $units件';
  }

  @override
  String dashMoreLines(int count) {
    return '另有$count种';
  }

  @override
  String get dashUnplannedTitle => '没有发货单的采购单';

  @override
  String get dashUnplannedBody => '供应商未发来发货单的已批准采购单。可以手动创建到货清单。';

  @override
  String get dashCreateManualList => '手动创建到货清单';

  @override
  String get manualListTitle => '手动创建到货清单';

  @override
  String get manualListSupplier => '供应商（可选）';

  @override
  String get manualListExpected => '预计到货日';

  @override
  String get manualListNoDate => '未定';

  @override
  String get manualListScanHint => '扫描或输入JAN';

  @override
  String get manualListQuantity => '数量';

  @override
  String get manualListEmpty => '请扫描要到货商品的JAN';

  @override
  String get manualListSave => '创建清单';

  @override
  String manualListCreated(String number) {
    return '已创建到货清单 $number';
  }

  @override
  String get manualListNoWarehouse => '请先选择仓库';

  @override
  String get manualListBadJan => 'JAN为8位或13位数字';

  @override
  String get dashStockUsable => '良品';

  @override
  String get dashStockQcPending => '待验货';

  @override
  String get dashStockHeld => '冻结';

  @override
  String get dashStockReserved => '已分配';

  @override
  String get dashStockIncoming => '在途';

  @override
  String get dashStockShortfall => '缺口';

  @override
  String dashStockNext(String date) {
    return '下次 $date';
  }

  @override
  String get dashStockSearch => '按名称或JAN搜索';

  @override
  String get dashStockEmpty => '没有符合的商品';

  @override
  String dashStockProducts(int count) {
    return '$count种商品';
  }

  @override
  String get dashOpenDemand => '打开待采购';

  @override
  String dashSalesUnits(int months) {
    return '近$months个月接单数';
  }

  @override
  String dashSalesVsLastYear(String pct) {
    return '同比 $pct';
  }

  @override
  String get dashSalesNoCompare => '无去年数据';

  @override
  String get dashSalesOrders => '订单数';

  @override
  String get dashSalesMonthly => '每月接单数';

  @override
  String get dashSalesThisYear => '今年';

  @override
  String get dashSalesLastYear => '去年';

  @override
  String get dashSalesTop => '热门商品';

  @override
  String get dashSalesToPurchase => '待采购商品';

  @override
  String get dashSalesToPurchaseEmpty => '没有需要采购的商品';

  @override
  String get dashSalesAllCountries => '所有国家';

  @override
  String get dashSalesEmpty => '此期间没有订单';

  @override
  String get dashBackordered => '欠货';

  @override
  String dashUnitsCount(int count) {
    return '$count件';
  }

  @override
  String get productMaker => '制造商';

  @override
  String get productInspectionByWarehouse => '是否验货按仓库设置（仓库页面的“验货方式”）。';

  @override
  String get supplierNameJan => '供应商的JAN（可选）';

  @override
  String get supplierNameMaker => '供应商的制造商写法（可选）';

  @override
  String qcUnconvertedBlock(int count) {
    return '有$count行尚未转换为本公司商品，请逐行“转换为本公司商品”。';
  }

  @override
  String qcSampleDone(String name) {
    return '$name：抽检完成，此行已合格';
  }

  @override
  String qcSampleProgress(String name, int done, int target) {
    return '$name：抽检 $done/$target';
  }

  @override
  String qcConverted(String name) {
    return '已转换为“$name”';
  }

  @override
  String qcSamplingBadge(int percent, int min) {
    return '抽检（$percent%，至少$min件）';
  }

  @override
  String qcUnconvertedCount(int count) {
    return '未转换 $count行';
  }

  @override
  String qcOwnSku(String code) {
    return '货号 $code';
  }

  @override
  String qcSupplierNotation(String text) {
    return '供应商写法：$text';
  }

  @override
  String get qcUnconverted => '未转换';

  @override
  String qcSampleState(int done, int target) {
    return '抽检 $done/$target';
  }

  @override
  String get qcConvert => '转换为本公司商品';

  @override
  String get qcConvertChange => '更改商品';

  @override
  String get qcSampleAdd => '抽检 +1';

  @override
  String get qcConvertTitle => '转换为本公司商品';

  @override
  String get qcConvertSearch => '按本公司名称、JAN、货号、制造商搜索';

  @override
  String get qcConvertRemember => '记住此供应商的写法，下次自动转换';

  @override
  String get qcConvertNone => '没有符合的商品';

  @override
  String get qcErrorUnconverted => '未转换为本公司商品的行不能合格，请先转换。';

  @override
  String get qcErrorNotSampling => '此验货不是抽检';

  @override
  String get qcErrorNoJan => '所选商品没有JAN';

  @override
  String get qcErrorSerialConvert => '序列号管理的行不能转换，请取消入库后重新入库';

  @override
  String get whInspectionEdit => '验货方式';

  @override
  String get whInspectionFull => '全数验货';

  @override
  String whInspectionSampleShort(int percent, int min) {
    return '抽检 $percent%（至少$min）';
  }

  @override
  String get whInspectionNone => '无需验货（仅入库）';

  @override
  String get whInspectionSaved => '已保存验货方式';

  @override
  String whInspectionTitle(String name) {
    return '$name 的验货方式';
  }

  @override
  String get whInspectionFullBody => '来自供应商的到货全部待验货，验货完成前不能出货。';

  @override
  String get whInspectionSample => '抽检';

  @override
  String get whInspectionSampleBody => '到货待验货，但每行只检查一部分；抽检完成后该行合格。';

  @override
  String get whInspectionSamplePercent => '抽检比例';

  @override
  String get whInspectionSampleMin => '最少件数';

  @override
  String get whInspectionNoneBody => '适用于在本系统之外（如委托外部）验货的仓库。到货直接成为可用库存。';

  @override
  String get whInspectionApplies => '适用于供应商到货，不影响仓库间调拨。';

  @override
  String get productMakerRequired => '请输入制造商（商品必须有制造商）';

  @override
  String get productPickerTitle => '选择本公司商品';

  @override
  String get featNotationTraining => '表记预先学习';

  @override
  String get featNotationTrainingDesc => '从Excel、PDF、照片预先学习各商社的写法';

  @override
  String get ntTitle => '表记预先学习';

  @override
  String get ntTabTrain => '预先学习';

  @override
  String get ntTabDialects => '方言词典';

  @override
  String get ntTabColumns => '列标题';

  @override
  String get ntTabHistory => '历史、倾向';

  @override
  String get ntPartner => '商社（往来单位）';

  @override
  String get ntAllPartners => '全部（共通）';

  @override
  String get ntChoosePartner => '请选择商社';

  @override
  String get ntChooseFile => '请选择文件';

  @override
  String ntLearned(int learned, int added, int conflicts) {
    return '已学习$learned项（新增$added、冲突$conflicts）';
  }

  @override
  String get ntTrainIntro =>
      '读取商社的Excel、CSV、PDF、照片样本，以与实际入库相同的方式试读（AI读两次、拆分品名与货号、转换为本公司商品），不会登记任何内容。确认修正后点“学习”，即记住该商社的写法和列标题。';

  @override
  String get ntPickFile => '选择样本文件';

  @override
  String get ntRead => '读取试验';

  @override
  String get ntReread => '按修正的列重新读取';

  @override
  String get ntReading => '读取中（PDF、照片由AI读取两次）…';

  @override
  String ntLinesTitle(int count) {
    return '明细 $count行';
  }

  @override
  String get ntDiscard => '放弃';

  @override
  String ntLearn(int count) {
    return '学习$count行';
  }

  @override
  String ntSummaryLines(int count) {
    return '$count行';
  }

  @override
  String ntSummaryResolved(int done, int total) {
    return '已转换 $done/$total';
  }

  @override
  String ntSummaryReview(int count) {
    return '需确认 $count行';
  }

  @override
  String get ntReadTwice => 'AI读取两次已核对';

  @override
  String get ntReadOnce => '核对读取失败（仅一次）';

  @override
  String get ntReadSheet => '从表格读取（列也由AI确认）';

  @override
  String get ntErrorsTitle => '发现的问题';

  @override
  String get ntColumnsTitle => '列的读法';

  @override
  String get ntColumnsHint => '如有错误请修正后重新读取。学习后将记住为该商社的标题。';

  @override
  String get ntNoHeader => '（无标题）';

  @override
  String ntAiThinks(String field) {
    return 'AI判断：$field';
  }

  @override
  String get ntNotMatched => '未找到本公司商品';

  @override
  String get ntChooseProduct => '选择本公司商品';

  @override
  String get ntChangeProduct => '更改';

  @override
  String ntSplitFrom(String text) {
    return '拆分前：$text';
  }

  @override
  String ntOtherReading(String field, String value) {
    return '另一读法（$field）：$value';
  }

  @override
  String get ntDialectsIntro => '各商社的写法（方言）及其对应的本公司商品、制造商，各有ID（D-000000）。';

  @override
  String get ntAllFields => '全部';

  @override
  String get ntUnconfirmedOnly => '仅未确认';

  @override
  String get ntDialectSearch => '按写法、品名、JAN搜索';

  @override
  String get ntDialectsEmpty => '尚未学习写法';

  @override
  String ntSeen(int count) {
    return '$count次';
  }

  @override
  String get ntConfirm => '设为已确认';

  @override
  String get ntAddColumn => '添加标题';

  @override
  String get ntColumnHeader => '标题（按商社写法）';

  @override
  String get ntColumnsIntro => '列标题及其含义。将日语（汉字、假名）或英语标题对应到本公司项目。选择商社可显示其专用标题。';

  @override
  String get ntCommon => '共通';

  @override
  String get ntStatsTitle => '各商社的倾向';

  @override
  String get ntHistoryEmpty => '尚无预先学习记录';

  @override
  String get ntUnknownPartner => '未指定商社';

  @override
  String ntStatsLine(
      int runs, int lines, String rate, int dialects, int columns) {
    return '$runs次、$lines行、转换率$rate、方言$dialects项、标题$columns项';
  }

  @override
  String get ntRunsTitle => '读取历史';

  @override
  String get ntStatusLearned => '已学习';

  @override
  String get ntStatusDiscarded => '已放弃';

  @override
  String get ntStatusRead => '未学习';

  @override
  String get ntFieldJan => 'JAN';

  @override
  String get ntFieldMaker => '制造商';

  @override
  String get ntFieldName => '商品名';

  @override
  String get ntFieldCode => '货号';

  @override
  String get ntFieldNameCode => '商品名＋货号（一栏）';

  @override
  String get ntFieldQuantity => '数量';

  @override
  String get ntFieldCaseQuantity => '入数';

  @override
  String get ntFieldCases => '箱数';

  @override
  String get ntFieldUnitPrice => '单价';

  @override
  String get ntFieldAmount => '金额';

  @override
  String get ntFieldSpec => '规格';

  @override
  String get ntFieldTaxRate => '税率';

  @override
  String get ntFieldDate => '日期';

  @override
  String get ntFieldIgnore => '不使用';

  @override
  String get ntFieldUnknown => '不明';

  @override
  String get ntSourcePartner => '该商社已学习';

  @override
  String get ntSourceGlobal => '共通标题';

  @override
  String get ntSourceContains => '从标题部分推定';

  @override
  String get ntSourceValues => '从数值判定';

  @override
  String get ntSourceAi => 'AI判定';

  @override
  String get ntSourceOverride => '手动修正';

  @override
  String get ntSourceNone => '无法判定';

  @override
  String get ntFlagUnresolved => '无本公司商品';

  @override
  String get ntFlagJanCheck => 'JAN校验位错误';

  @override
  String get ntFlagNoJan => '无JAN';

  @override
  String get ntFlagNoMaker => '无制造商';

  @override
  String get ntFlagNoQuantity => '无数量';

  @override
  String get ntFlagAmount => '金额≠数量×单价';

  @override
  String get ntFlagAiDisagree => 'AI两次读取不一致';

  @override
  String ntFlagAiDisagreeOn(String field) {
    return 'AI读取不一致：$field';
  }

  @override
  String get ntFlagSplitDisagree => '品名货号拆分不一致';

  @override
  String get ntFlagSplitSingle => '已拆分品名货号（仅一种方法）';

  @override
  String get ntFlagSplitFailed => '无法拆分品名货号';

  @override
  String get ntFlagAdded => '核对时追加的行';

  @override
  String get ntFlagDropped => '核对时消失的行';

  @override
  String get ntFlagNotVerified => '无核对读取';

  @override
  String get ntFlagQtyFromCases => '数量＝入数×箱数';

  @override
  String get ntMatchJan => 'JAN一致';

  @override
  String get ntMatchDialect => '已学习方言一致';

  @override
  String get ntMatchSku => '本公司货号一致';

  @override
  String get ntMatchName => '本公司品名一致';

  @override
  String get ntMatchManual => '手动选择';

  @override
  String get ntMatchNone => '';

  @override
  String importSupplierWriting(String text) {
    return '对方写法：$text';
  }

  @override
  String importUnresolvedLines(int count) {
    return '$count行尚未转换为本公司商品。请选择，或先登记并在检品时转换。';
  }

  @override
  String get importColumnsRead => '列的识别方式';

  @override
  String get importNotVerified => 'AI复核读取失败（仅读取一次）。请仔细核对明细。';

  @override
  String get groupSupplyChain => '供应链';

  @override
  String get featScDashboard => '收益仪表板';

  @override
  String get featScDashboardDesc => '从采购到销售最终剩余多少';

  @override
  String get featScSuppliers => '供应商比较';

  @override
  String get featScSuppliersDesc => '按最终利润而非最低价比较';

  @override
  String get featScCosts => '成本结构';

  @override
  String get featScCostsDesc => '成本明细及成本、关税、汇率规则';

  @override
  String get featScRoutes => '物流路线';

  @override
  String get featScRoutesDesc => '海运、空运、卡车与清关路线及费用';

  @override
  String get featScSimulation => '利润模拟';

  @override
  String get featScSimulationDesc => '更改供应商、折扣率、运费、关税、汇率等进行试算';

  @override
  String get featScRisk => '风险分析';

  @override
  String get featScRiskDesc => '供应商、据点、路线的风险及原因';

  @override
  String get featScBottleneck => '瓶颈';

  @override
  String get featScBottleneckDesc => '容量紧张及停运影响';

  @override
  String get featScHistory => '情景历史';

  @override
  String get featScHistoryDesc => '已保存的情景及结果';

  @override
  String get scRevenue => '销售额';

  @override
  String get scPurchase => '采购成本';

  @override
  String get scFxImpact => '汇率影响';

  @override
  String get scLogistics => '物流费';

  @override
  String get scCustoms => '清关与关税';

  @override
  String get scWarehouse => '仓储费';

  @override
  String get scLabor => '人工费';

  @override
  String get scOther => '其他费用';

  @override
  String get scTotalCost => '总成本';

  @override
  String get scProfit => '毛利';

  @override
  String get scMargin => '利润率';

  @override
  String get scLeadTime => '平均交期';

  @override
  String get scSalesRelated => '销售相关费用';

  @override
  String get scRecoverable => '可抵扣/退还（不计入成本）';

  @override
  String get scLinePurchase => '采购';

  @override
  String get scLineFx => '汇率影响';

  @override
  String get scLineIntlFreight => '国际运费';

  @override
  String get scLineInsurance => '保险';

  @override
  String get scLineDuty => '关税';

  @override
  String get scLineImportTax => '进口税（不可抵扣）';

  @override
  String get scLineCustomsFee => '清关费';

  @override
  String get scLinePortFee => '港口/机场费';

  @override
  String get scLineDomesticFreight => '国内运费';

  @override
  String get scLineWarehouse => '仓储费';

  @override
  String get scLineReceiving => '入库作业';

  @override
  String get scLineInspection => '检品';

  @override
  String get scLinePacking => '包装';

  @override
  String get scLineLabor => '人工费';

  @override
  String get scLineOverhead => '公共费用';

  @override
  String get scLineOther => '其他';

  @override
  String get scLineRevenue => '销售额';

  @override
  String get scLandedCost => '到岸成本';

  @override
  String get scSalesPrice => '销售价格';

  @override
  String get scProfitPerUnit => '单件利润';

  @override
  String get scAnnualProfit => '年利润';

  @override
  String get scVolume => '年销量';

  @override
  String scDays(String days) {
    return '$days天';
  }

  @override
  String get scCurrent => '当前';

  @override
  String get scSimulated => '模拟';

  @override
  String get scDifference => '与当前差额';

  @override
  String get scCurrentValues => '当前值';

  @override
  String get scSimulatedValues => '模拟值（不会更改实际数据）';

  @override
  String get scDrivers => '变动原因';

  @override
  String get scNoData => '暂无可计算成本的商品';

  @override
  String get scNoDataBody =>
      '登记每个商品的采购条件（供应商、价格、折扣率）后即可计算成本和利润，也可从采购订单和送货单的单价导入。';

  @override
  String get scSeed => '从采购记录导入';

  @override
  String scSeeded(int po, int doc) {
    return '已从采购订单导入$po条，从送货单导入$doc条';
  }

  @override
  String get scSnapshot => '保存快照';

  @override
  String get scSnapshotSaved => '已保存当前状态';

  @override
  String get scAllWarehouses => '全部仓库';

  @override
  String get scAlerts => '需关注';

  @override
  String scAlertBottlenecks(int count) {
    return '超出容量/停运 $count处';
  }

  @override
  String scAlertRisks(int count) {
    return '高风险 $count项';
  }

  @override
  String scAlertNoSupply(int count) {
    return '无供应商商品 $count个';
  }

  @override
  String scAlertLoss(int count) {
    return '亏损商品 $count个';
  }

  @override
  String get scProductsTitle => '按商品利润';

  @override
  String get scCostBreakdown => '成本明细';

  @override
  String get scWaterfall => '从售价到利润（每件）';

  @override
  String get scChosen => '当前采购来源';

  @override
  String get scNoRoute => '未登记路线';

  @override
  String get scProduct => '商品';

  @override
  String get scChooseProduct => '请选择商品';

  @override
  String get scQuantity => '每次订货数量';

  @override
  String get scRates => '比较折扣率';

  @override
  String get scRatesHint => '例: 65,70,75';

  @override
  String get scDiscountRate => '折扣率';

  @override
  String get scUnitPrice => '采购单价';

  @override
  String get scListPrice => '定价';

  @override
  String get scCurrency => '货币';

  @override
  String get scMoq => 'MOQ';

  @override
  String get scOrderLot => '订货批量';

  @override
  String get scLeadTimeDays => '交期（天）';

  @override
  String get scPaymentTerms => '付款条件';

  @override
  String get scPrimary => '主要供应商';

  @override
  String get scDefaultRoute => '默认路线';

  @override
  String get scSupplyTerms => '采购条件';

  @override
  String get scAddTerm => '添加采购条件';

  @override
  String get scSupplier => '供应商';

  @override
  String get scSupplierStats => '供应商实绩';

  @override
  String scStatLine(int products, int sole, int orders) {
    return '$products个品目、独家供应$sole、订单$orders笔';
  }

  @override
  String get scLateRate => '延误率';

  @override
  String get scDefectRate => '不良率';

  @override
  String get scPurchased => '采购额';

  @override
  String get scProfile => '商品前提';

  @override
  String get scEditProfile => '编辑前提';

  @override
  String get scAnnualVolume => '年销量';

  @override
  String get scAnnualVolumeHint => '留空：过去12个月出货量';

  @override
  String get scSalesPriceHint => '留空：商品库价格';

  @override
  String get scWeight => '重量（kg/件）';

  @override
  String get scUnitsPerCarton => '每箱件数';

  @override
  String get scStorageDays => '保管天数';

  @override
  String get scHsCode => 'HS编码';

  @override
  String get scOriginCountry => '原产国';

  @override
  String get scCostRules => '成本规则';

  @override
  String get scTariffRules => '关税与进口税';

  @override
  String get scFxRates => '汇率';

  @override
  String get scByProduct => '按商品';

  @override
  String get scAddRule => '添加规则';

  @override
  String get scRuleName => '名称';

  @override
  String get scCategory => '类别';

  @override
  String get scBasis => '计费单位';

  @override
  String get scAmount => '金额/比率';

  @override
  String get scAmountPercentHint => '比率用小数（3% = 0.03）';

  @override
  String get scUnitsPerBasis => '基准数量';

  @override
  String get scUnitsPerBasisHint => '每小时处理量、每箱件数或月分摊数量';

  @override
  String get scExpensed => '计入成本（关闭：可抵扣）';

  @override
  String get scAll => '全部';

  @override
  String get scCatStorage => '保管';

  @override
  String get scCatReceiving => '入库作业';

  @override
  String get scCatInspection => '检品';

  @override
  String get scCatPacking => '包装';

  @override
  String get scCatPicking => '拣货';

  @override
  String get scCatShipping => '出货作业';

  @override
  String get scCatLabor => '人工费';

  @override
  String get scCatOverhead => '公共费用';

  @override
  String get scCatDomesticFreight => '国内配送';

  @override
  String get scCatSalesRelated => '销售相关';

  @override
  String get scCatOther => '其他';

  @override
  String get scBasisPerUnit => '每件';

  @override
  String get scBasisPerUnitMonth => '每件每月';

  @override
  String get scBasisPerCarton => '每箱';

  @override
  String get scBasisPerLine => '每行';

  @override
  String get scBasisPerOrder => '每单';

  @override
  String get scBasisPerHour => '每小时';

  @override
  String get scBasisPercentRevenue => '销售额比率';

  @override
  String get scBasisPercentPurchase => '采购额比率';

  @override
  String get scBasisFixedMonthly => '每月固定';

  @override
  String get scTariffRate => '关税率';

  @override
  String get scImportTaxRate => '进口税率';

  @override
  String get scImportTaxRecoverable => '进口税可抵扣/退还';

  @override
  String get scOtherRate => '其他进口税率';

  @override
  String get scValuation => '完税价格';

  @override
  String get scHsPrefix => 'HS编码（前缀匹配）';

  @override
  String get scDestinationCountry => '目的国';

  @override
  String get scAddTariff => '添加关税规则';

  @override
  String get scRateToBase => '换算汇率（每单位货币）';

  @override
  String get scAddFx => '添加货币';

  @override
  String get scRoutesTab => '路线';

  @override
  String get scNodesTab => '据点';

  @override
  String get scAddRoute => '添加路线';

  @override
  String get scAddNode => '添加据点';

  @override
  String get scRouteName => '路线名称';

  @override
  String get scLegs => '区间';

  @override
  String get scAddLeg => '添加区间';

  @override
  String get scFrom => '出发';

  @override
  String get scTo => '到达';

  @override
  String get scMode => '运输方式';

  @override
  String get scBaseCost => '基本费用（每批）';

  @override
  String get scCostPerKg => '每公斤';

  @override
  String get scCostPerUnit => '每件';

  @override
  String get scInsuranceRate => '保险费率';

  @override
  String get scCapacityKg => '容量（kg/月）';

  @override
  String get scCapacityUnits => '容量（件/月）';

  @override
  String get scCustomsClearance => '在此区间办理进口清关';

  @override
  String get scCustomsCost => '清关费（每批）';

  @override
  String get scRisk => '风险';

  @override
  String get scApplyRoute => '将此路线用于情景';

  @override
  String get scNoRoutes => '暂无路线';

  @override
  String get scNoRoutesBody => '登记从供应商到仓库的区间（海运、空运、卡车、清关）后，运费、关税和交期将计入计算。';

  @override
  String get scNodeName => '名称';

  @override
  String get scNodeKind => '类型';

  @override
  String get scCountry => '国家代码';

  @override
  String get scDwellDays => '滞留天数';

  @override
  String get scHandlingPerUnit => '装卸费（每件）';

  @override
  String get scKindSupplier => '供应商';

  @override
  String get scKindPort => '港口';

  @override
  String get scKindAirport => '机场';

  @override
  String get scKindCustoms => '海关';

  @override
  String get scKindWarehouse => '仓库';

  @override
  String get scKindDc => '配送中心';

  @override
  String get scKindCustomer => '客户';

  @override
  String get scKindHub => '中转据点';

  @override
  String get scModeSea => '海运';

  @override
  String get scModeAir => '空运';

  @override
  String get scModeTruck => '卡车';

  @override
  String get scModeRail => '铁路';

  @override
  String get scModeCourier => '快递';

  @override
  String get scModeInternal => '内部调拨';

  @override
  String get scRiskLow => '低';

  @override
  String get scRiskMedium => '中';

  @override
  String get scRiskHigh => '高';

  @override
  String get scRiskCritical => '严重';

  @override
  String get scScenario => '情景';

  @override
  String get scCurrentConditions => '当前条件';

  @override
  String get scScenarioName => '情景名称';

  @override
  String get scSuppliersUsed => '使用的供应商';

  @override
  String get scRouteChoice => '物流';

  @override
  String get scRouteCurrent => '当前路线';

  @override
  String get scRouteCheapest => '最便宜';

  @override
  String get scRouteFastest => '最快';

  @override
  String get scSupplierChoice => '供应商选择方式';

  @override
  String get scChoiceCurrent => '当前供应商';

  @override
  String get scChoiceCheapest => '利润最高';

  @override
  String get scChoiceFastest => '交期最短';

  @override
  String get scChanges => '变更条件（±%）';

  @override
  String get scChangeHint => '例：+10为上涨10%，-5为下降5%';

  @override
  String get scPriceChange => '采购价格';

  @override
  String get scFreightChange => '运费（全部）';

  @override
  String get scSeaChange => '海运运费';

  @override
  String get scAirChange => '空运运费';

  @override
  String get scTariffChange => '关税';

  @override
  String get scCustomsChange => '清关费';

  @override
  String get scWarehouseChange => '仓储费';

  @override
  String get scLaborChange => '人工费';

  @override
  String get scOverheadChange => '公共费用';

  @override
  String get scFxChange => '汇率（外币升值）';

  @override
  String get scSalesPriceChange => '销售价格';

  @override
  String get scVolumeChange => '销量';

  @override
  String get scRatesBySupplier => '折扣率变更';

  @override
  String scRateNow(String rate) {
    return '当前 $rate';
  }

  @override
  String get scAddSupplier => '添加供应商（试算）';

  @override
  String get scAddedSupplier => '要添加的供应商';

  @override
  String get scApplyRiskEvents => '反映已登记的风险';

  @override
  String get scRun => '运行模拟';

  @override
  String get scSaveScenario => '保存情景';

  @override
  String get scScenarioSaved => '情景已保存';

  @override
  String get scAddToCompare => '加入比较';

  @override
  String get scCompare => '比较（最多5个）';

  @override
  String get scRunCompare => '比较';

  @override
  String get scClearCompare => '清除';

  @override
  String get scCompareFull => '最多可比较5个情景';

  @override
  String scResultTitle(String name) {
    return '情景：$name';
  }

  @override
  String get scProductChanges => '按商品变化';

  @override
  String get scNotBest => '系统不会决定哪个最好，请综合利润、交期和风险自行判断。';

  @override
  String get scHighRisks => '高风险';

  @override
  String get scOverCapacity => '超出容量';

  @override
  String get scRiskTitle => '风险一览';

  @override
  String get scRiskRuleNote => '风险值基于可解释的规则计算：设定等级、登记风险、容量、独家供应、延误率和不良率。';

  @override
  String get scRiskEvents => '已登记的风险';

  @override
  String get scAddRiskEvent => '登记风险';

  @override
  String get scRiskEventTitle => '内容';

  @override
  String get scRiskKind => '类型';

  @override
  String get scSeverity => '严重程度';

  @override
  String get scStartsOn => '开始日期';

  @override
  String get scEndsOn => '结束日期';

  @override
  String get scPriceMultiplier => '价格倍率';

  @override
  String get scCostMultiplier => '费用倍率';

  @override
  String get scCapacityMultiplier => '容量倍率';

  @override
  String get scDelayDays => '延误天数';

  @override
  String get scTarget => '对象';

  @override
  String scReasonLevel(String level) {
    return '设定等级：$level';
  }

  @override
  String scReasonSole(String count) {
    return '独家供应 $count个品目';
  }

  @override
  String scReasonEvent(String kind) {
    return '登记风险：$kind';
  }

  @override
  String scReasonLate(String rate) {
    return '延误率 $rate%';
  }

  @override
  String scReasonDefect(String rate) {
    return '不良率 $rate%';
  }

  @override
  String get scReasonLoadExceeded => '超出容量';

  @override
  String get scReasonLoadBusy => '容量紧张';

  @override
  String get scReasonNoAlt => '无替代路径';

  @override
  String scReasonLongLead(String days) {
    return '交期较长 $days天';
  }

  @override
  String get scReasonCrossBorder => '跨境';

  @override
  String get scEvSupplierStop => '供应商停供';

  @override
  String get scEvSupplierPrice => '供应商涨价';

  @override
  String get scEvSupplierDelay => '供应商延迟交货';

  @override
  String get scEvRouteStop => '路线停运';

  @override
  String get scEvModeStop => '运输方式停运';

  @override
  String get scEvPortStop => '港口停运';

  @override
  String get scEvAirportStop => '机场停运';

  @override
  String get scEvCustomsDelay => '清关延误';

  @override
  String get scEvWarehouseCapacity => '仓库容量不足';

  @override
  String get scEvWarehouseStop => '仓库停运';

  @override
  String get scEvDomesticStop => '国内配送停运';

  @override
  String get scEvStaffShortage => '人手不足';

  @override
  String get scEvCostSpike => '成本激增';

  @override
  String get scRiskKindSupplier => '供应商';

  @override
  String get scRiskKindNode => '据点';

  @override
  String get scRiskKindRoute => '路线';

  @override
  String get scNoRisks => '暂无评估对象';

  @override
  String get scLoadsTitle => '容量与负荷';

  @override
  String get scStatusOk => '充裕';

  @override
  String get scStatusBusy => '紧张';

  @override
  String get scStatusExceeded => '超出容量';

  @override
  String get scStatusNoCapacity => '未设定容量';

  @override
  String get scStatusStopped => '停运';

  @override
  String get scAlternative => '有替代';

  @override
  String get scNoAlternative => '无替代';

  @override
  String scPerMonth(String units) {
    return '$units件/月';
  }

  @override
  String scLoadPercent(String percent) {
    return '负荷 $percent';
  }

  @override
  String get scDisruptionTitle => '故障模拟';

  @override
  String get scDisruptionTarget => '停运对象';

  @override
  String get scDisruptionDays => '天数';

  @override
  String get scDisruptionKind => '故障类型';

  @override
  String get scStop => '停运';

  @override
  String get scDelay => '延误';

  @override
  String get scRunDisruption => '计算影响';

  @override
  String get scImpact => '对利润的影响';

  @override
  String get scExtraCost => '追加费用';

  @override
  String get scLostProfit => '销售机会损失';

  @override
  String get scLostUnits => '缺货数量';

  @override
  String get scRerouted => '替代运输';

  @override
  String scCoverage(String days) {
    return '库存可覆盖$days天';
  }

  @override
  String get scNoAlternativeRoute => '无替代路线';

  @override
  String scAlternativeVia(String name) {
    return '替代：$name';
  }

  @override
  String get scNoLoads => '暂无物流，请登记路线和数量。';

  @override
  String get scSavedScenarios => '已保存的情景';

  @override
  String get scRunHistory => '运行历史';

  @override
  String get scRunAgain => '再次运行';

  @override
  String get scNoScenarios => '暂无已保存的情景';

  @override
  String get scNoRuns => '暂无运行记录';

  @override
  String get scRunKindBaseline => '当前';

  @override
  String get scRunKindScenario => '情景';

  @override
  String get scRunKindCompare => '比较';

  @override
  String get scRunKindDisruption => '故障';

  @override
  String get scRunKindProduct => '商品';

  @override
  String get scRunKindPurchaseCheck => '下单前检查';

  @override
  String get scProductCard => '成本与利润';

  @override
  String get scOpenComparison => '比较供应商';

  @override
  String get scNoTerms => '此商品暂无采购条件';

  @override
  String get scProfitWarning => '利润警告';

  @override
  String scProfitWarningBody(String before, String after) {
    return '按本次条件，利润率将从 $before 变为 $after。';
  }

  @override
  String get scWarnMarginLow => '利润率低于基准';

  @override
  String get scWarnMarginDrop => '利润率大幅下降';

  @override
  String get scWarnLoss => '亏损';

  @override
  String get scCauses => '原因';

  @override
  String get scContinueOrder => '继续下单';

  @override
  String get scBackToEdit => '返回';

  @override
  String get scNoteNoRoute => '未登记路线（不计物流费）';

  @override
  String get scNoteNoWeight => '未设定重量';

  @override
  String get scNoteNoVolume => '无数量（按1件计算）';

  @override
  String get scNoteNoPrice => '无采购价格';

  @override
  String get scNoteNoFx => '无汇率';

  @override
  String get scNoteNoTariff => '无关税规则';

  @override
  String get scNoteFixed => '固定费用无法分摊';

  @override
  String get scHypothetical => '试算';

  @override
  String get scManageOnly => '编辑需要 supply_chain.manage 权限';

  @override
  String get scRecalculate => '重新计算';

  @override
  String get scBlocked => '不可用';

  @override
  String get scErrorRouteLegs => '区间未衔接（每段必须从上一段的到达地出发）';

  @override
  String get scErrorNameRequired => '请输入名称';

  @override
  String get scNoChange => '无变化';

  @override
  String get aiFieldProduct => '本公司商品';

  @override
  String get aiBandAuto => '自动候选';

  @override
  String get aiBandReview => '建议确认';

  @override
  String get aiBandHuman => '需人工确认';

  @override
  String get aiSaved => '已保存阈值';

  @override
  String get featAiSettings => 'AI设置';

  @override
  String get featAiSettingsDesc => '读取置信度阈值';

  @override
  String get aiSettingsIntro =>
      '读取结果的每个项目都有置信度（根据AI两次读取是否一致、JAN校验码、品名与品番的拆分、数量×单价＝金额等计算）。按所在区间分为自动候选、建议确认、需人工确认。';

  @override
  String get aiAutoThreshold => '自动候选下限';

  @override
  String get aiReviewThreshold => '建议确认下限（低于此为需人工确认）';

  @override
  String get aiExample => '示例';

  @override
  String get featDocExceptions => '单据差异';

  @override
  String get featDocExceptionsDesc => '采购单、发票、送货与检品的不一致';

  @override
  String get docFlagNotOrdered => '采购单中没有';

  @override
  String get docFlagNotInvoiced => '发票中没有';

  @override
  String get docFlagInvoiceQty => '发票数量与采购不同';

  @override
  String get docFlagInvoicePrice => '发票单价与采购不同';

  @override
  String get docFlagShortDelivery => '收货少于发票';

  @override
  String get docFlagInspectShort => '检品数少于收货';

  @override
  String get docFlagDefective => '有不良';

  @override
  String get docInvoiceOpen => '未核对';

  @override
  String get docInvoiceMatched => '一致';

  @override
  String get docInvoiceMismatch => '有差异';

  @override
  String get docInvoiceApproved => '已批准';

  @override
  String get docInvoiceVoid => '作废';

  @override
  String get docMatchOk => '核对一致';

  @override
  String get docMatchMismatch => '有差异';

  @override
  String get docMatchPending => '等待发票';

  @override
  String get docMatchTitle => '单据核对';

  @override
  String get docAddInvoice => '登记发票';

  @override
  String get docTolerance => '允许差';

  @override
  String get docToleranceQty => '数量';

  @override
  String get docTolerancePrice => '单价';

  @override
  String get docOrder => '采购';

  @override
  String get docInvoice => '发票';

  @override
  String get docDelivery => '送货';

  @override
  String get docReceived => '收货';

  @override
  String get docInspection => '检品';

  @override
  String get docOrderAmount => '采购金额';

  @override
  String get docInvoiceAmount => '发票金额';

  @override
  String get docDifference => '差额';

  @override
  String docFailedShort(String n) {
    return '不良$n';
  }

  @override
  String get docUnitPrice => '单价';

  @override
  String docApproved(int n) {
    return '已批准（更新采购条件$n条）';
  }

  @override
  String get docInvoices => '发票';

  @override
  String get docNoInvoices => '暂无发票';

  @override
  String get docLinesSuffix => '行';

  @override
  String get docReadFromDocument => '从单据读取';

  @override
  String get docApprove => '批准';

  @override
  String get docVoid => '作废';

  @override
  String get docInvoiceNumberRequired => '请输入发票编号';

  @override
  String get docSaved => '已保存';

  @override
  String get docReadFromFile => '从发票（PDF、照片、Excel）读取';

  @override
  String get docInvoiceNumber => '发票编号';

  @override
  String get docInvoiceDate => '发票日期';

  @override
  String get docInvoiceTotal => '发票合计';

  @override
  String get docLines => '明细';

  @override
  String get docAddLine => '添加明细';

  @override
  String get docSaveAndMatch => '保存并核对';

  @override
  String get docExceptionsTitle => '单据差异';

  @override
  String get docNoExceptions => '没有差异';

  @override
  String docExceptionCount(int count) {
    return '需确认 $count项';
  }

  @override
  String docDeltaQty(String n) {
    return '数量 $n';
  }

  @override
  String docDeltaPrice(String n) {
    return '单价 $n';
  }

  @override
  String get poDocumentMatch => '单据核对';

  @override
  String get ntTabVersions => '版本';

  @override
  String get ntSnapshot => '保存当前版本';

  @override
  String get ntSnapshotNote => '备注（例：新格式）';

  @override
  String ntRestored(int version, int dialects, int aliases, int conflicts) {
    return '已恢复v$version（方言$dialects条、表头$aliases条、冲突$conflicts条）';
  }

  @override
  String get ntVersionTraining => '事前学习';

  @override
  String get ntVersionRestore => '恢复';

  @override
  String get ntVersionManual => '手动保存';

  @override
  String get ntVersionsIntro =>
      '按商社以编号保存词典（方言和表头）。每次学习自动保存，不会覆盖。恢复旧版本只补充当前缺少的内容；含义不同的写法不覆盖，作为冲突报告。';

  @override
  String get ntNoVersions => '暂无版本';

  @override
  String ntVersionCounts(int dialects, int aliases) {
    return '方言$dialects、表头$aliases';
  }

  @override
  String get ntVersionCurrent => '当前';

  @override
  String get ntRestore => '恢复';

  @override
  String syncSent(int count) {
    return '已发送$count条';
  }

  @override
  String syncOffline(int count) {
    return '离线 — 记录保存在设备上，恢复网络后发送（未发送 $count条）';
  }

  @override
  String syncPending(int count) {
    return '未发送记录 $count条';
  }

  @override
  String get syncNow => '立即发送';

  @override
  String syncRefused(String reason) {
    return '未能发送的记录：$reason';
  }

  @override
  String get syncDismiss => '关闭';

  @override
  String get errorOffline => '无法连接。请在网络恢复后确认（计数和检品记录保存在设备上）。';

  @override
  String get featProductLibrary => '商品图库';

  @override
  String get featProductLibraryDesc => '每个商品的照片，第一张显示在商品名前';

  @override
  String get plSearchHint => '按商品名、JAN、品番、厂家搜索';

  @override
  String get plWithoutImages => '仅无照片';

  @override
  String get plNoProducts => '没有符合的商品';

  @override
  String plImageCount(int count) {
    return '照片$count张';
  }

  @override
  String get plNoImages => '还没有照片';

  @override
  String get plAddPhoto => '添加照片';

  @override
  String get plFromCamera => '拍照';

  @override
  String get plFromGallery => '选择照片';

  @override
  String get plPutFirst => '放在最前（显示在商品名前）';

  @override
  String get plFace => '封面';

  @override
  String get plMakeFace => '设为第一张';

  @override
  String get plWithdraw => '撤下';

  @override
  String get plWithdrawConfirm => '撤下这张照片吗？（记录会保留）';

  @override
  String get plUploaded => '已添加照片';

  @override
  String get plReorderHint => '拖动可排序。第一张照片（封面）会显示在入库、检品、上架、拣货、出库、订单等画面的商品名前。';

  @override
  String get plFaceHint => '第一张照片（封面）会显示在各画面的商品名前。';

  @override
  String get plGalleryTitle => '商品照片';

  @override
  String get plOpenLibrary => '商品照片';

  @override
  String get plTabPhotos => '照片';

  @override
  String get plTabAttributes => '属性';

  @override
  String get plTabSuppliers => '按供应商';

  @override
  String get plAttributesHint =>
      '本公司的值。各供应商的写法（例：カラー“BK”）列在“供应商的叫法”中，读取时换成本公司的值（色“黑”）。';

  @override
  String get plAttrNew => '添加属性';

  @override
  String get plAttrName => '属性名';

  @override
  String get plAttrUnit => '单位（可选）';

  @override
  String get plAttrValue => '值';

  @override
  String get plAttrHeading => '表头（例：カラー）';

  @override
  String get plSuppliersHint =>
      '各供应商对本商品的叫法——品名、品番、JAN、厂家和属性。事前学习、导入和检品确认后自动积累。';

  @override
  String get plNoSuppliers => '还没有供应商的叫法';

  @override
  String get plSupplierAdd => '添加供应商的叫法';

  @override
  String get plSupplier => '供应商';

  @override
  String get plSupplierSaved => '已保存';

  @override
  String get plWritings => '出现过的写法';

  @override
  String get plAdopt => '设为本公司的值';

  @override
  String plRemoveSupplierConfirm(String name) {
    return '移除 $name 对本商品的叫法和属性吗？（读取用词典保留）';
  }

  @override
  String get ntFieldAttr => '属性';

  @override
  String ntAttr(String name) {
    return '属性：$name';
  }

  @override
  String ntLearnedLibrary(int profiles, int attributes) {
    return '已学习：供应商叫法$profiles条、属性$attributes条';
  }

  @override
  String get featNameFormats => '商品格式';

  @override
  String get featNameFormatsDesc => '显示名的组成方式（样式）及厂家名、颜色等的叫法批量修改';

  @override
  String get nfTitle => '商品格式';

  @override
  String get nfTabFormats => '格式';

  @override
  String get nfTabMakers => '厂家';

  @override
  String get nfTabValues => '属性值';

  @override
  String get nfIntro =>
      '显示名由“商品名”及厂家、货号、尺寸、颜色等部件按所选样式组成。修改样式后，使用该样式的显示名将全部重新生成；手动输入的显示名保持不变。';

  @override
  String get nfDefault => '默认';

  @override
  String nfProducts(int count) {
    return '$count个商品';
  }

  @override
  String get nfNew => '添加格式';

  @override
  String get nfEdit => '编辑格式';

  @override
  String get nfName => '格式名称';

  @override
  String get nfTemplate => '组成方式';

  @override
  String get nfTemplateHint => '必须包含「基本名」';

  @override
  String get nfInsert => '插入项目（点击添加）';

  @override
  String get nfPartBase => '基本名';

  @override
  String get nfPartMaker => '厂家';

  @override
  String get nfPartCode => '品番';

  @override
  String get nfPartJan => 'JAN';

  @override
  String get nfPartUnit => '单位';

  @override
  String get nfSample => '示例';

  @override
  String get nfSampleBase => '圆珠笔';

  @override
  String get nfSampleMaker => '示例文具';

  @override
  String get nfSampleUnit => '支';

  @override
  String get nfSampleColor => '红';

  @override
  String get nfMakeDefault => '设为新商品的默认格式';

  @override
  String get nfPreview => '显示名的实际变化';

  @override
  String get nfPreviewRefresh => '确认';

  @override
  String get nfPreviewNone => '还没有使用此格式的商品';

  @override
  String get nfNeedsBase => '请在组成方式中加入「基本名」';

  @override
  String get nfNeedsName => '请输入格式名称';

  @override
  String nfSaved(int count) {
    return '已保存。已重新生成$count个显示名';
  }

  @override
  String get nfSearchMaker => '搜索厂家（其他写法也可）';

  @override
  String get nfMakersHint => '修改厂家名后，该厂家的商品名也会全部变更。旧名称今后仍识别为同一厂家。';

  @override
  String get nfRename => '修改厂家名';

  @override
  String get nfNewName => '新名称';

  @override
  String nfDialects(int count) {
    return '其他写法$count个';
  }

  @override
  String nfMakerRenamed(int count) {
    return '已应用到$count个商品';
  }

  @override
  String get nfValuesHint =>
      '批量修改属性值的叫法（例：颜色\"赤\"→\"レッド\"）。带有该值的商品名及供应商写法的对应也会随之变更。旧值今后仍识别为新值。';

  @override
  String get nfAttribute => '属性';

  @override
  String get nfFrom => '当前值';

  @override
  String get nfTo => '新值';

  @override
  String get nfRenameEverywhere => '批量修改';

  @override
  String nfValueRenamed(int count) {
    return '已修改$count个商品';
  }

  @override
  String get pnTitle => '显示名的组成';

  @override
  String get pnBaseName => '商品名（店铺显示的通用名称）';

  @override
  String get pnUnit => '单位';

  @override
  String get pnListPrice => '定价';

  @override
  String get pnFormat => '格式';

  @override
  String pnFormatDefault(String name) {
    return '默认格式（$name）';
  }

  @override
  String get pnManual => '手动输入显示名（不使用样式）';

  @override
  String get pnName => '显示名';

  @override
  String get pnPreview => '显示名';

  @override
  String get pnLegacy => '该商品尚未拆分为部件。输入商品名后，将按样式生成显示名。';

  @override
  String get pnAttrsHint => '尺寸、颜色等在商品照片画面的\"属性\"标签中设置';

  @override
  String get pnNeedsBase => '请输入商品名';

  @override
  String get pnSaved => '已更新显示名';

  @override
  String rpOpen(int count) {
    return '按本公司格式登记未登记商品（$count）';
  }

  @override
  String get rpTitle => '按本公司格式登记商品';

  @override
  String get rpIntro => '已根据单据行生成按本公司格式整理的商品方案。请确认、修改后登记。登记时也会一并学习该供应商的写法。';

  @override
  String get rpNone => '没有可登记的新商品（不含无JAN的行和已登记的商品）';

  @override
  String get rpFromCode => '单据中没有商品名，暂以品番作为名称';

  @override
  String rpRegister(int count) {
    return '登记$count个';
  }

  @override
  String rpRegistered(int count) {
    return '已登记$count个商品';
  }

  @override
  String get rpNeedsMaker => '所选商品需要厂家和基本名';

  @override
  String get ntFieldListPrice => '定价';

  @override
  String get ntFieldDiscountRate => '折扣率';

  @override
  String get ntFieldUnit => '单位';

  @override
  String get ntFieldSupplierCode => '供应商商品代码';

  @override
  String get ntMatchRegistered => '按本公司格式新登记';

  @override
  String get featFieldLibrary => '项目库';

  @override
  String get featFieldLibraryDesc =>
      '汇总各交易方不同的标题（JAN、JANコード、ジャパンコード…），并决定系统显示的名称';

  @override
  String get flTitle => '项目库';

  @override
  String get flIntro =>
      '按单据列的含义（JAN、厂家、品番等）汇总各公司使用的标题。标题会在导入和预先学习时自动增加。点击铅笔可按语言设定本系统显示的名称（空白为标准名称）。';

  @override
  String flBuiltIn(String name) {
    return '标准名称：$name';
  }

  @override
  String get flEditNames => '设定显示名称';

  @override
  String flNamesHint(String name) {
    return '留空的语言保持标准名称\"$name\"。';
  }

  @override
  String get flLangJa => '日语';

  @override
  String get flLangEn => '英语';

  @override
  String get flLangZh => '中文';

  @override
  String get flSaved => '已保存显示名称';

  @override
  String flHeadings(int count) {
    return '各公司标题 $count个';
  }

  @override
  String get flAddHeading => '添加标题';

  @override
  String flAddHeadingTo(String name) {
    return '为\"$name\"添加标题';
  }

  @override
  String get flHeading => '标题（按单据原样）';

  @override
  String get flEveryone => '所有公司通用';

  @override
  String flOnlyFor(String name) {
    return '仅 $name';
  }

  @override
  String flHeadingAdded(String header) {
    return '已添加\"$header\"';
  }

  @override
  String get flAttributes => '商品属性';

  @override
  String get flAttributesHint => '颜色、尺寸等属性名称可在商品照片画面的\"属性\"标签中修改。';

  @override
  String get ntFieldUpstreamCode => '交易方的供应商代码';

  @override
  String get ntFieldCustomerCode => '客户代码（对方给本公司的代码）';

  @override
  String get ntFlagJanExponent => 'JAN被写成指数形式（如4.90E+12），位数已丢失';

  @override
  String get pcRulesTitle => '交易方代码编号规则';

  @override
  String get pcRulesHint => '新增交易方未输入代码时，按此规则编本公司代码。之后可逐个修改。';

  @override
  String get pcPrefix => '前缀';

  @override
  String get pcDigits => '位数';

  @override
  String get pcNext => '下一个编号';

  @override
  String pcNextCode(String code) {
    return '下一个代码：$code';
  }

  @override
  String get pcRulesSaved => '已保存编号规则';

  @override
  String get pcIssueMissing => '为未编号的交易方编号';

  @override
  String pcIssued(int count) {
    return '已为$count家公司编号';
  }

  @override
  String get pcOurCode => '本公司的交易方代码';

  @override
  String get pcAutoHint => '留空则按编号规则自动编号';

  @override
  String get pcTheirCode => '对方给本公司的代码（客户代码）';

  @override
  String get pcTheirCodeHint => '对方发票、报价单上的本公司编号，读取单据时也会自动填入';

  @override
  String pcOurCodeShort(String code) {
    return '本公司代码 $code';
  }

  @override
  String pcTheirCodeShort(String code) {
    return '对方给我方 $code';
  }

  @override
  String get pcVendorCodesTitle => '该交易方的供应商代码';

  @override
  String get pcVendorCodesHint => '交易方给其自身供应商（厂家等）的编号，并非本公司代码。';

  @override
  String get ntFlagJanDisplayExponent => 'JAN显示为指数形式（如4.90E+12），已按其中完整的13位读取';

  @override
  String get ntFlagJanRestored => 'JAN位数已丢失，已按品番对应的商品补全（前几位一致），请确认';

  @override
  String get ntFlagJanRestoreMismatch => 'JAN位数已丢失，且与品番对应商品的前几位不一致，未补全';

  @override
  String get ntFlagJanCodeMismatch => 'JAN与品番指向不同的商品';

  @override
  String get ntAltCodeProduct => '按品番查到的商品';

  @override
  String get ntMatchJanRestored => '按品番补全的JAN';

  @override
  String importJanWarnings(int count) {
    return '有$count行需要确认JAN（点击⚠可报告警告是否正确）';
  }

  @override
  String importJanDisplayExponent(int count) {
    return '有$count行JAN在文件中显示为指数形式（如4.90E+12），但已按完整位数正确读取。另存为CSV会丢失位数，请让对方直接发送Excel（.xlsx）文件';
  }

  @override
  String get wrTitle => '确认警告';

  @override
  String get wrQuestion => '这个警告正确吗？您的回答将用于调整警告规则。';

  @override
  String get wrNote => '备注（可选）';

  @override
  String get wrNoteHint => '例：箱装和单品使用同一品番';

  @override
  String get wrRight => '正确';

  @override
  String get wrWrong => '错误（没有问题）';

  @override
  String get wrThanks => '已报告，将用于调整警告';

  @override
  String get wrStatsTitle => '警告的准确度';

  @override
  String get wrStatsHint => '确认人员报告\"正确／错误\"的次数。错误多的警告将重新审视规则。';

  @override
  String get wrStatsEmpty => '尚无报告。点击行上的⚠即可报告';

  @override
  String wrRightCount(int count) {
    return '正确 $count';
  }

  @override
  String wrWrongCount(int count) {
    return '错误 $count';
  }

  @override
  String get ntFieldMulti => '多个项目（分隔读取）';

  @override
  String get ntFieldMultiPick => '多个项目（分隔读取）…';

  @override
  String ntMultiOf(String parts) {
    return '多项：$parts';
  }

  @override
  String get ntPartSkip => '不读取';

  @override
  String get ntSepAuto => '自动（有／或/则按其分隔，否则按空格）';

  @override
  String get ntSepSpace => '空格';

  @override
  String ntSepChar(String sep) {
    return '「$sep」';
  }

  @override
  String get ntSeparator => '分隔符';

  @override
  String ntPartsTitle(String header) {
    return '「$header」的分隔方法';
  }

  @override
  String get ntPartsHint => '请按从左到右的顺序点击此栏中的项目。最后一个项目会包含剩余全部内容（品番中有空格也不会被切断）。';

  @override
  String get ntPartsEmpty => '尚未选择';

  @override
  String get ntPartsAdd => '添加项目';

  @override
  String get ntFlagTotalMismatch => '明细合计与单据合计不一致';

  @override
  String get ntReadPdfText => '直接读取PDF中的文字';

  @override
  String get ntNotesTitle => '格式备注（给AI的指示）';

  @override
  String get ntNotesHint => '写在这里的内容会在每次读取该交易方的PDF或照片时告诉AI';

  @override
  String get ntNotesExample => '例：JAN在「备注」栏。品番前的「9A」「8E」等记号不读取。';

  @override
  String get ntNotesSaved => '已保存格式备注';

  @override
  String totalsOk(String sum) {
    return '明细合计 $sum 与单据合计一致';
  }

  @override
  String totalsMismatch(String sum, String expected) {
    return '明细合计 $sum 与单据合计 $expected 不一致，可能有数量或单价读错的行';
  }

  @override
  String totalsNotFound(String sum) {
    return '明细合计 $sum 与单据中任何合计都不一致';
  }

  @override
  String get totalsReport => '报告警告';

  @override
  String get wtSection => '重量';

  @override
  String get wtAdd => '输入重量';

  @override
  String get wtEdit => '修改重量';

  @override
  String get wtNone => '尚未输入重量，不会计入发货总重量';

  @override
  String wtPerUnit(String weight, String unit) {
    return '每$unit $weight';
  }

  @override
  String wtGramsLabel(String unit) {
    return '$unit的重量';
  }

  @override
  String get wtSourceManual => '手动输入';

  @override
  String get wtSourceMeasured => '实测';

  @override
  String get wtSourceWeb => '网上查到的值';

  @override
  String get wtUrl => '查询的网页（可选）';

  @override
  String get wtNote => '备注（可选）';

  @override
  String get wtClear => '清除重量';

  @override
  String get wtInvalid => '请输入0以上的数字';

  @override
  String get wtPackEdit => '修改单位与重量';

  @override
  String get wtPackageLabel => '箱子/外箱本身的重量（可选）';

  @override
  String get wtPackageHint => '加在内容物（入数 × 单个重量）上计算';

  @override
  String get wtGrossLabel => '整箱实测重量（可选）';

  @override
  String get wtGrossHint => '填写后优先于计算值';

  @override
  String get wtPackNoUnitWeight => '该商品尚无单个重量，除非填写整箱重量，否则无法计算外箱重量';

  @override
  String get swSection => '预计发货重量';

  @override
  String get swGoods => '商品';

  @override
  String swGoodsLine(String weight) {
    return '仅商品 $weight';
  }

  @override
  String swBoxes(int count) {
    return '纸箱 $count箱';
  }

  @override
  String get swMaterial => '包装材料';

  @override
  String get swTotal => '总重量（预计）';

  @override
  String get swMeasured => '实际称重';

  @override
  String swMissing(int count) {
    return '$count件商品没有重量，未计入合计';
  }

  @override
  String get swNoPlan => '尚未决定纸箱数量';

  @override
  String get swPlanned => '计划使用的纸箱';

  @override
  String swSuggest(String list) {
    return '按重量估算: $list';
  }

  @override
  String swSuggestOne(int count) {
    return '按重量约$count箱';
  }

  @override
  String swCarton(int no, String type) {
    return '第$no箱 $type';
  }

  @override
  String get swNoType => '（未设置类型）';

  @override
  String swEmpty(String weight) {
    return '箱 $weight';
  }

  @override
  String swMaterialOf(String weight) {
    return '包装材料 $weight';
  }

  @override
  String swEstimate(String weight) {
    return '预计 $weight';
  }

  @override
  String get swSetBox => '纸箱类型与重量';

  @override
  String get swPlanAction => '决定纸箱数量';

  @override
  String get swBoxType => '纸箱类型';

  @override
  String get ctTitle => '纸箱类型';

  @override
  String get ctAdd => '添加纸箱';

  @override
  String get ctEdit => '修改纸箱';

  @override
  String get ctHint => '发货用纸箱的尺寸与重量。预计总重量按此计算。不再使用的请关闭「使用」（历史发货仍引用其名称，因此不删除）。';

  @override
  String get ctName => '名称（例：100尺寸）';

  @override
  String get ctLength => '长';

  @override
  String get ctWidth => '宽';

  @override
  String get ctHeight => '高';

  @override
  String get ctEmptyWeight => '空纸箱重量';

  @override
  String get ctMaterial => '缓冲材等包装材料重量';

  @override
  String get ctMaxLoad => '每箱可装重量上限';

  @override
  String ctMaxLoadOf(String kg) {
    return '上限 $kg kg';
  }

  @override
  String get ctDefault => '常用纸箱';

  @override
  String get ctActive => '使用';

  @override
  String get ctInactive => '不使用';

  @override
  String get ctSaved => '已保存纸箱';

  @override
  String get groupProducts => '商品';

  @override
  String get planMenu => '更多操作';

  @override
  String get planDelete => '删除此计划';

  @override
  String planDeleteQ(String number) {
    return '删除「$number」吗？';
  }

  @override
  String get planDeleteBody => '计划明细也会一并删除。需要时可通过「导入计划」重新上传。已记录入库的计划无法删除。';

  @override
  String planDeleted(String number) {
    return '已删除「$number」';
  }

  @override
  String get productsListView => '列表';

  @override
  String get productsPhotoView => '照片';

  @override
  String get productNameEnTitle => '英文名称';

  @override
  String get productNameEnAdd => '添加英文名称';

  @override
  String get productNameEnLabel => '英文名称（英文与中文界面显示此名称）';

  @override
  String get uomPcs => '个';

  @override
  String get uomSet => '套';

  @override
  String get uomPack => '包';

  @override
  String get uomBox => '盒';

  @override
  String get uomCase => '箱';

  @override
  String get uomBag => '袋';

  @override
  String get uomRoll => '卷';

  @override
  String get uomSheet => '张';

  @override
  String get uomDozen => '打';

  @override
  String get uomPallet => '托盘';

  @override
  String get productNamesTitle => '各语言商品名';

  @override
  String get productNamesJa => '日语（商品名）';

  @override
  String get productNamesEn => 'English（英文界面显示；无中文名时也显示）';

  @override
  String get productNamesZh => '中文（中文界面及选择中文的打印件显示）';

  @override
  String get featPrintLanguage => '打印语言';

  @override
  String get featPrintLanguageDesc => '送货单、装箱清单、箱标签的打印语言及用语';

  @override
  String get plLanguagesTitle => '打印的语言';

  @override
  String get plLanguagesHint =>
      '按点选顺序排列。第一种语言大字打印，其余在下方小字打印。商品名也按此顺序打印（有该语言名称时）。';

  @override
  String plPreview(String sample) {
    return '示例：$sample';
  }

  @override
  String get plSaved => '已保存';

  @override
  String get plWordsTitle => '单据与标签用语';

  @override
  String get plWordsHint => '点按可修改日语、英语、中文。';

  @override
  String get plWordNeedsAll => '请填写全部三种语言';

  @override
  String get productMenu => '操作';

  @override
  String get productActivate => '启用';

  @override
  String get productAddOne => '添加商品';

  @override
  String get productDeleteQ => '删除此商品？';

  @override
  String productDeleteBody(String name, String jan) {
    return '将删除 $name（JAN $jan），无法恢复。已用于库存或交易的商品无法删除，请改为停用。';
  }

  @override
  String get productDeleteAction => '删除';

  @override
  String productDeleted(String name) {
    return '已删除“$name”';
  }

  @override
  String get productDeleteInUseTitle => '此商品无法删除';

  @override
  String get productDeleteInUse => '它已用于库存、订单、入库、出库或发票。为保留历史记录，请停用而不是删除。';

  @override
  String get productDeleteNotReady =>
      '数据库尚未启用删除功能（0119 的 delete_product），请联系系统管理员。';

  @override
  String get quoteImportTitle => '从文件批量登录';

  @override
  String get quoteImportIntro =>
      'AI 读取列有商品的任意文件（Excel、PDF 或照片）：报价单、发票、送货单或本公司商品目录，并将每行整理为制造商、品名、货号、JAN、规格和价格。尚未登录的商品可按本公司格式登录。供应商可不选（会查找文件上写的公司）。';

  @override
  String get quoteSupplier => '供应商';

  @override
  String get quoteChooseSupplier => '请先选择供应商';

  @override
  String get quoteChooseFile => '选择报价单文件';

  @override
  String get quoteRead => '用 AI 读取';

  @override
  String get quoteReading => '读取中。PDF 或照片可能需要约一分钟。';

  @override
  String get quoteNothingRead => '未能读取商品行。请确认表格有标题（JAN、品名、单价等）。';

  @override
  String get quoteUnverified => 'AI 两次读取结果部分不一致，请核对数字';

  @override
  String quoteSummary(int total, int known, int fresh, int noJan) {
    return '$total 行：已登录 $known、新商品 $fresh、无 JAN $noJan';
  }

  @override
  String quoteRegister(int count) {
    return '登录新商品（$count 件）';
  }

  @override
  String quoteSave(int count) {
    return '保存价格（$count 件）';
  }

  @override
  String quoteSaved(int prices, int products) {
    return '已保存 $prices 个价格（商品 $products 件）';
  }

  @override
  String get quoteLineKnown => '已登录';

  @override
  String get quoteLineRegistered => '本次登录';

  @override
  String get quoteLineNew => '新商品';

  @override
  String get quoteLineNoJan => '无 JAN';

  @override
  String quoteTheirName(String name) {
    return '供应商写法：$name';
  }

  @override
  String quoteUnitPrice(String price) {
    return '单价 $price';
  }

  @override
  String quoteListPrice(String price) {
    return '定价 $price';
  }

  @override
  String quoteRate(String rate) {
    return '折扣率 $rate';
  }

  @override
  String quoteCase(String count) {
    return '入数 $count';
  }

  @override
  String get lifecycleActive => '在售';

  @override
  String get lifecycleDormant => '休眠';

  @override
  String get lifecycleDiscontinued => '停止供应';

  @override
  String get lifecycleArchived => '已归档';

  @override
  String get lifecycleToActive => '恢复在售';

  @override
  String get lifecycleToDormant => '设为休眠';

  @override
  String get lifecycleToDiscontinued => '设为停止供应';

  @override
  String get lifecycleToArchived => '归档';

  @override
  String get lcSelect => '选择后批量操作';

  @override
  String lcSelected(int count) {
    return '已选择 $count 件';
  }

  @override
  String lcSelectAll(int count) {
    return '全选当前显示（$count 件）';
  }

  @override
  String get lcClear => '取消选择';

  @override
  String get lcChange => '更改状态';

  @override
  String get lcHint => '点按商品可选择或排除。也可先筛选，再“全选”。';

  @override
  String lcConfirm(int count, String state) {
    return '将 $count 件设为“$state”？';
  }

  @override
  String get lcActiveBody => '可再次用于入库、出库、订单等。';

  @override
  String get lcDormantBody => '暂时不经营：入库、出库等无法选择，可随时恢复在售。';

  @override
  String get lcDiscontinuedBody => '厂商停产或我方停止经营：无法用于入库、出库等。历史与库存记录保留。';

  @override
  String get lcArchivedBody =>
      '从日常列表中移出保管。数据、历史和库存记录全部保留，可随时恢复在售（在“状态”筛选中选择“已归档”即可查看）。';

  @override
  String get lcReason => '原因（可选），例如：厂商停产';

  @override
  String lcDone(int count, String state) {
    return '已将 $count 件设为“$state”';
  }

  @override
  String get pfLifecycle => '状态';

  @override
  String get pfMaker => '厂家';

  @override
  String get pfSupplier => '供应商';

  @override
  String get pfCategory => '类别';

  @override
  String get pfStock => '库存';

  @override
  String get pfStockAll => '全部';

  @override
  String get pfStockIn => '有库存';

  @override
  String get pfStockOut => '无库存';

  @override
  String get pfClear => '清除筛选';

  @override
  String pfShowing(int shown, int total) {
    return '显示 $shown 件（共 $total 件）';
  }

  @override
  String get pfNoneMatch => '没有符合筛选条件的商品。请更改或清除筛选。';

  @override
  String get stockNone => '无库存';

  @override
  String stockLine(int onHand) {
    return '库存 $onHand';
  }

  @override
  String stockLineReserved(int onHand, int reserved, int available) {
    return '库存 $onHand・已预留 $reserved・可用 $available';
  }

  @override
  String get stockTitle => '库存（按仓库）';

  @override
  String stockWarehouseRow(int onHand, int reserved, int available) {
    return '库存 $onHand・已预留 $reserved・可用 $available';
  }

  @override
  String get pdBasics => '基本信息';

  @override
  String get pdMaker => '制造商';

  @override
  String get pdCode => '货号';

  @override
  String get pdJan => 'JAN码';

  @override
  String get pdCategory => '类别';

  @override
  String get pdUnit => '单位';

  @override
  String get pdListPrice => '定价';

  @override
  String get pdPrice => '售价';

  @override
  String get pdSuppliers => '供应商';

  @override
  String get pdSpec => '规格';

  @override
  String get quoteSupplierOptional => '供应商（可选）';

  @override
  String get quoteSupplierNone => '不指定（从文件判断）';

  @override
  String get quoteSupplierHint => '选择后按其写法读取，并可保存价格';

  @override
  String get quoteSupplierDetected => '根据文件上的公司判断';

  @override
  String get quoteSaveNeedsSupplier => '保存价格需选择供应商（仅登录商品则不需要）';

  @override
  String get quoteOurProduct => '本公司已登录商品';

  @override
  String get quoteTheirCode => '对方代码';

  @override
  String get quoteCaseLabel => '入数';

  @override
  String get quoteUnitPriceLabel => '单价';

  @override
  String get quoteRateLabel => '折扣率';

  @override
  String get quoteLineArchived => '已归档';

  @override
  String get quoteLineDormant => '休眠中';

  @override
  String get quoteLineDiscontinued => '停止供应';

  @override
  String quoteInactiveNote(int count) {
    return '$count 件已登录但未在售（已归档、休眠或停止供应），商品库列表中不会显示。';
  }

  @override
  String quoteRestore(int count) {
    return '恢复在售（$count 件）';
  }

  @override
  String quoteRestored(int count) {
    return '已将 $count 件恢复在售';
  }

  @override
  String get pfNoneMatchTitle => '没有符合筛选条件的商品';

  @override
  String pfHiddenByState(String states) {
    return '部分商品因“状态”筛选未显示：$states';
  }

  @override
  String pfShowState(String state, int count) {
    return '显示$state的 $count 件';
  }

  @override
  String get pfShowEverything => '显示全部商品';

  @override
  String get quoteWakePolicy =>
      '文件中的商品视为准备经营的商品，按状态处理：休眠 → 恢复在售；已归档 → 恢复在售（仅系统管理员）；停止供应 → 保持不变（厂商停产等，如需恢复请勾选该行）。可逐行更改。库存由入库增加，此处不变。';

  @override
  String quoteWakeCount(int wake, int keep) {
    return '恢复在售 $wake 件・保持不变 $keep 件';
  }

  @override
  String get quoteWakeLine => '将此商品恢复在售';

  @override
  String get quoteWakeDiscontinued => '此商品已停止供应（如厂商停产）。如需再次经营请勾选';

  @override
  String get quoteWakeNeedsAdmin => '从已归档或停止供应恢复需要系统管理员权限';

  @override
  String quoteSaveAndWake(int count, int wake) {
    return '保存价格（$count 件）并恢复在售（$wake 件）';
  }

  @override
  String quoteRestoredSome(int changed, int skipped) {
    return '已将 $changed 件恢复在售（$skipped 件因无权限保持不变）';
  }

  @override
  String supTitle(int count) {
    return '供应商（$count 家）';
  }

  @override
  String supCount(int count) {
    return '供应商 $count 家';
  }

  @override
  String supMore(int count) {
    return '另 $count 家';
  }

  @override
  String get supCheapest => '最低价';

  @override
  String get supPrimary => '主要供应商';

  @override
  String supTheirName(String name) {
    return '对方写法：$name';
  }

  @override
  String supTheirCode(String code) {
    return '对方代码：$code';
  }

  @override
  String supUpdated(String date) {
    return '更新 $date';
  }

  @override
  String get supNoPrice => '未登记价格';

  @override
  String get pdTabOurs => '本公司';

  @override
  String pdSupplierTerms(String name) {
    return '与$name的交易条件';
  }

  @override
  String get pdProductId => '商品ID';

  @override
  String get featPriceBook => '价格台账';

  @override
  String get featPriceBookDesc => '各供应商的商品叫法、价格、折扣率台账（按分店、时期），从文件导入，与商品库分开管理';

  @override
  String get clTitle => '价格台账';

  @override
  String get clSearchHint => '按品名、制造商、货号、JAN 或供应商写法搜索';

  @override
  String get clEmpty => '价格台账为空';

  @override
  String get clEmptyBody => '请用“从文件导入”读取报价单、发票或目录等。';

  @override
  String get clInMaster => '已登录商品库';

  @override
  String get clNotInMaster => '未登录商品库';

  @override
  String get clToMaster => '登录到商品库';

  @override
  String clToMasterDone(int created, int linked, int skipped) {
    return '已登录到商品库：新建 $created 件、关联已有 $linked 件、因无 JAN 或制造商跳过 $skipped 件';
  }

  @override
  String get clDelete => '从价格台账删除';

  @override
  String clDeleteQ(int count) {
    return '从价格台账删除 $count 件？';
  }

  @override
  String get clDeleteBody => '删除价格台账中的商品及其各供应商价格历史，无法恢复。不影响商品库、库存、订单、入库等。';

  @override
  String clDeleted(int count) {
    return '已从价格台账删除 $count 件';
  }

  @override
  String get ciTitle => '从文件导入';

  @override
  String get ciIntro =>
      'AI 读取报价单、发票、送货单或目录（Excel、PDF、照片），按制造商、品名、货号、JAN、规格、价格整理后放入价格台账。相同 JAN 的商品会更新。不影响商品库和库存。';

  @override
  String get ciTermsFor => '价格（可选）';

  @override
  String get ciBranch => '供应商分店';

  @override
  String get ciBranchHint => '例如：大阪分店（留空则所有分店通用）';

  @override
  String ciValidFrom(String date) {
    return '生效日期：$date';
  }

  @override
  String ciSummary(int total, int fresh, int known) {
    return '$total 行：新商品 $fresh 件・更新价格台账已有商品 $known 件';
  }

  @override
  String get ciNoSupplierNote => '不选择供应商时只导入商品，不保存价格。';

  @override
  String ciImport(int count) {
    return '导入价格台账（$count 件）';
  }

  @override
  String ciDone(int created, int updated, int terms) {
    return '已导入：新建 $created 件、更新 $updated 件、价格 $terms 件';
  }

  @override
  String get ciLineNew => '新建';

  @override
  String get ciLineUpdate => '更新';

  @override
  String get citOverview => '概要';

  @override
  String get citSourceFile => '来源文件';

  @override
  String get citMaster => '商品库・库存';

  @override
  String get citFoundByJan => 'JAN 相同的商品库商品（尚未关联）';

  @override
  String get citOpenMaster => '在商品库中打开';

  @override
  String get citNotInMaster => '尚未登录商品库。在列表中选择并“登录到商品库”后，即可用于库存和订单。';

  @override
  String get citCurrentTerms => '当前交易条件（按供应商、分店）';

  @override
  String get citNoTerms => '尚无价格';

  @override
  String get citAddTerm => '添加交易条件';

  @override
  String get citNewTerm => '新条件';

  @override
  String get citAddBranch => '添加其他分店的条件';

  @override
  String get citAllBranches => '所有分店通用';

  @override
  String citSupplierHint(String name) {
    return '与$name的交易条件历史。录入新条件后，之前的条件在前一天结束并保留在此。';
  }

  @override
  String citFrom(String date) {
    return '$date 起';
  }

  @override
  String citPeriod(String from, String to) {
    return '$from 至 $to';
  }

  @override
  String get citPast => '已结束';

  @override
  String get citValidFromField => '生效日期（YYYY-MM-DD）';

  @override
  String get citRateField => '折扣率（60 或 0.6）';

  @override
  String get citTheirName => '对方商品名';

  @override
  String get clOpenPriceBook => '打开价格台账';

  @override
  String get specSizeWeight => '尺寸与重量';

  @override
  String get specWeight => '重量';

  @override
  String get specSize => '尺寸';

  @override
  String specSizeValue(String w, String d, String h) {
    return '宽 $w × 深 $d × 高 $h mm';
  }

  @override
  String get specNotEntered => '未登记';

  @override
  String get specSizeAdd => '输入尺寸';

  @override
  String get specSizeEdit => '修改尺寸';

  @override
  String get specWidth => '宽';

  @override
  String get specDepth => '深';

  @override
  String get specHeight => '高';

  @override
  String get specSizeNote => '其他写法（A4、φ10×140mm 等，可选）';

  @override
  String get specSizeHint => '请以毫米填写商品本身（非外箱）的外形尺寸。';

  @override
  String get specSizeInvalid => '尺寸请输入 0 以上的数字';

  @override
  String get specSizeClear => '清除尺寸';

  @override
  String get specSourceFile => '来自文件';

  @override
  String get specWeightField => '重量 (g)';

  @override
  String get citEdit => '编辑商品信息';

  @override
  String get citNameField => '商品名';

  @override
  String get citSaved => '已保存';

  @override
  String get citSpecFromPriceBook => '此处的尺寸、重量和照片是价格台账自己的记录，修改商品库不会改变它们。';

  @override
  String get citHowTheyCall => '该供应商的叫法与当前条件';

  @override
  String get citRateLabel => '折扣率';

  @override
  String get citTheirCodeLabel => '对方货号';

  @override
  String get citWhere => '分店';

  @override
  String get citNoNaming => '尚未记录该供应商的叫法';

  @override
  String get rmAction => '彻底删除';

  @override
  String rmQ(int count) {
    return '要从商品库中彻底删除 $count 件吗？';
  }

  @override
  String get rmBody =>
      '将从商品库中彻底删除，无法恢复。商品名、编码、单位、照片登记也会一并删除。\n有库存、入库、出库、订单等记录的商品不会删除，保持原样。\n价格台账中的商品会保留（只解除关联，用相同 JAN 重新登录后会自动关联）。';

  @override
  String get rmConfirmLabel => '请输入「削除」以确认';

  @override
  String get rmConfirmWord => '削除';

  @override
  String rmDone(int removed) {
    return '已彻底删除 $removed 件';
  }

  @override
  String rmDoneInUse(int removed, int inUse) {
    return '已彻底删除 $removed 件。$inUse 件因有库存或出入库等记录而无法删除，已保留（可保持归档）';
  }

  @override
  String get ciLineNoMaster => '无法登录商品库（无 JAN 或制造商）';

  @override
  String get pmImportFile => '从文件登录';

  @override
  String get pkTitle => '包装・总重量估算';

  @override
  String get pkIntro =>
      '价格台账中尚未进入商品库的商品。请选择决定采购的商品导入。商品库中已有相同 JAN 的商品时不新建而是关联。价格台账的记录保持不变。';

  @override
  String get pkEmpty => '没有可导入的商品';

  @override
  String get pkEmptyBody => '价格台账中的商品都已在商品库中。价格台账为空时，请先在“价格台账”中导入文件。';

  @override
  String pkSelectAll(int count) {
    return '全选可导入的（$count 件）';
  }

  @override
  String pkImport(int count) {
    return '将所选 $count 件导入商品库';
  }

  @override
  String get pkBlocked => '无 JAN 或制造商（无法导入）';

  @override
  String get pmFromPriceBook => '从价格台账导入';

  @override
  String get libImportTitle => '从文件登录到商品库';

  @override
  String get libImportIntro =>
      'AI 读取自制的商品清单（Excel、CSV、PDF、照片等），按制造商、品名、货号、JAN、属性、尺寸、重量整理后直接登录到商品库。相同 JAN 的商品会更新。不记录到价格台账（供应商报价请在“价格台账”中导入）。';

  @override
  String libImportSummary(int total, int fresh, int known, int blocked) {
    return '$total 行：新建 $fresh 件・更新 $known 件・无法登录 $blocked 件（无 JAN 或制造商）';
  }

  @override
  String libImportAction(int count) {
    return '登录到商品库（$count 件）';
  }

  @override
  String libImportDone(int created, int updated, int skipped) {
    return '已登录：新建 $created 件・更新 $updated 件・未登录 $skipped 件';
  }

  @override
  String libImportInactive(int count) {
    return '更新的商品中有 $count 件仍为归档、休眠等状态。使用时请在列表中选择并“恢复在售”。';
  }

  @override
  String get libLineNew => '新建';

  @override
  String get libLineUpdate => '更新';

  @override
  String get pmNew => '新登录';

  @override
  String get pmNewTitle => '请选择登录商品的方式';

  @override
  String get pmNewFileDesc => '将商品清单（Excel、CSV、PDF、照片等）读入价格台账，然后选择要登记的商品';

  @override
  String get pmNewPriceBookDesc => '报价单、发票、商品清单等文件在价格台账读取，在此选择要登记的商品';

  @override
  String get pmNewManual => '手动添加 1 件';

  @override
  String get pmNewManualDesc => '输入项目逐件登录（没有必填项）';

  @override
  String get plTabList => '商品列表';

  @override
  String plTabAlerts(int count) {
    return '提醒（$count）';
  }

  @override
  String get alEmpty => '没有提醒';

  @override
  String get alEmptyBody => '从文件登录时，JAN 或货号已登录的行会放到这里，不会被登录。';

  @override
  String get alHint => '这些行没有被登录。如有需要，请打开已登录的商品进行编辑，或修改内容后重新登录。';

  @override
  String get alReasonJanExists => 'JAN 已登录';

  @override
  String get alReasonJanInFile => '同一文件中 JAN 重复';

  @override
  String get alReasonSkuExists => '货号已登录';

  @override
  String alExisting(String name) {
    return '已登录的商品：$name';
  }

  @override
  String alFrom(String file, int row) {
    return '$file 第 $row 行';
  }

  @override
  String get alOpenExisting => '打开已登录的商品';

  @override
  String alDeleteSelected(int count) {
    return '删除所选提醒（$count 件）';
  }

  @override
  String alDeleteAll(int count) {
    return '删除全部提醒（$count 件）';
  }

  @override
  String alDeleteQ(int count) {
    return '要彻底删除 $count 件提醒吗？';
  }

  @override
  String get alDeleteBody => '只删除提醒记录，无法恢复。不影响商品库中的商品。';

  @override
  String alDeleted(int count) {
    return '已删除 $count 件提醒';
  }

  @override
  String libImportSummary2(int total, int fresh, int alerts) {
    return '$total 行：登录 $fresh 件・提醒 $alerts 件（JAN 或货号已登录，或文件内重复）';
  }

  @override
  String libImportDone2(int created, int alerts) {
    return '已登录 $created 件・提醒 $alerts 件（可在提醒标签页查看）';
  }

  @override
  String get libLineAlert => '提醒（重复）';

  @override
  String get pfDupTitle => '已有相同 JAN 或货号的商品';

  @override
  String pfDupJanBody(String name) {
    return '该 JAN 已登录为“$name”，无法再次登录。';
  }

  @override
  String pfDupSkuBody(String name) {
    return '该货号已登录为“$name”，无法再次登录。';
  }

  @override
  String get productColor => '颜色';

  @override
  String get productNewHint => '仅登录输入的项目（没有必填项）。';

  @override
  String get productNameRequiredEdit => '请输入品名';

  @override
  String get ntFlagQtyFromAmount => '数量＝金额÷单价（该行没有数量，按计算）';

  @override
  String get featCompanyProfile => '本公司信息';

  @override
  String get featCompanyProfileDesc => '本公司名称、别名与登记号。用于区分单据上的收件方（本公司）与开具方（供应商）';

  @override
  String get featEvidence => '上传记录';

  @override
  String get featEvidenceDesc => '读取过的送货单、发票、报价单等文件作为凭证保存，可随时重新下载';

  @override
  String get cpHint => '读取单据时，与此处名称（含别名）或登记号一致的公司视为收件方＝本公司，另一方读取为供应商。';

  @override
  String get cpNotSet => '尚未设置本公司名称。设置后供应商判定更准确（未设置时，也会根据「〇〇御中」及登记号、地址的位置来判定）。';

  @override
  String get cpName => '公司名称';

  @override
  String get cpNameKana => '公司名称（假名）';

  @override
  String get cpNameEn => '公司名称（英文）';

  @override
  String get cpAliases => '别名・简称・旧名・分店名（每行一个）';

  @override
  String get cpRegNo => '登记号（T＋13位）';

  @override
  String get cpPostal => '邮政编码';

  @override
  String get cpAddress => '地址';

  @override
  String get cpPhone => '电话';

  @override
  String get cpFax => '传真';

  @override
  String get cpEmail => '邮箱';

  @override
  String get cpSave => '保存';

  @override
  String get cpSaved => '已保存本公司信息';

  @override
  String get cpNameRequired => '请输入公司名称';

  @override
  String get cpReadOnly => '修改需要用户管理权限';

  @override
  String get cpSuggestions => '最近单据的收件方';

  @override
  String get cpSuggestionsHint => '读取的单据上写为「〇〇御中」的公司。如果是本公司，请设为名称或加入别名。';

  @override
  String cpSuggestionCount(int count) {
    return '$count份';
  }

  @override
  String get cpUseAsName => '设为名称';

  @override
  String get cpAddAlias => '加入别名';

  @override
  String get evSupplierCandidates => '单据上的其他公司:';

  @override
  String evAddressee(String name) {
    return '收件方（本公司）: $name';
  }

  @override
  String get evSearch => '按文件名、供应商、单号搜索';

  @override
  String get evAll => '全部';

  @override
  String get evPurposePlan => '入库・到货核对';

  @override
  String get evPurposeShipment => '出库';

  @override
  String get evPurposeTraining => '预先学习';

  @override
  String get evPurposeQuote => '报价';

  @override
  String get evPurposePriceBook => '价格台账';

  @override
  String get evPurposeLibrary => '商品库';

  @override
  String get evPurposeOcr => '送货单照片';

  @override
  String get evDownload => '下载';

  @override
  String get evDownloaded => '文件已保存';

  @override
  String get evEmpty => '尚无保存的文件';

  @override
  String get evEmptyBody => '在到货核对、出库、报价等处读取文件后，会自动保存在这里。';

  @override
  String evCommitted(String ref) {
    return '已登记 $ref';
  }

  @override
  String get evNotCommitted => '仅读取（未登记）';

  @override
  String evLines(int count) {
    return '$count行';
  }

  @override
  String get evFile => '原始文件';

  @override
  String get featAiHealth => 'AI运行状态';

  @override
  String get featAiHealthDesc => '根据响应率、响应时间、读取一致率和合计一致率判断AI是否正常工作';

  @override
  String get ahVerdictGood => '正常';

  @override
  String get ahVerdictWarn => '注意';

  @override
  String get ahVerdictBad => '异常';

  @override
  String get ahVerdictUnknown => '暂无数据';

  @override
  String get ahPeriod24h => '24小时';

  @override
  String get ahPeriod7d => '7天';

  @override
  String get ahPeriod30d => '30天';

  @override
  String get ahAvailability => '响应率';

  @override
  String get ahAvailabilityFormula => '正常返回次数 ÷ 调用次数';

  @override
  String get ahLatency => '响应时间（最慢的5%）';

  @override
  String get ahLatencyFormula => '按速度排列已响应调用，第95%位的时间';

  @override
  String get ahAgreement => '读取一致率';

  @override
  String get ahAgreementFormula => '1 −（两次读取不一致的行＋核对时增加或删除的行）÷ AI读取的行';

  @override
  String get ahTotals => '合计一致率';

  @override
  String get ahTotalsFormula => '明细合计与单据合计一致的文件 ÷ 可比较的文件';

  @override
  String ahThresholdHigher(String good, String warn) {
    return '$good以上正常・$warn以上注意・低于则异常';
  }

  @override
  String ahThresholdLower(String good, String warn) {
    return '$good以下正常・$warn以下注意・超过则异常';
  }

  @override
  String ahCalls(int total, int ok, int failed) {
    return '调用 $total次（成功 $ok・失败 $failed）';
  }

  @override
  String ahTokens(String input, String output) {
    return '使用令牌 输入 $input・输出 $output';
  }

  @override
  String ahFiles(int files, int aiFiles) {
    return '读取文件 $files件（其中AI读取 $aiFiles件）';
  }

  @override
  String ahLastCall(String when) {
    return '最后调用 $when';
  }

  @override
  String ahLastOk(String when) {
    return '最后成功 $when';
  }

  @override
  String get ahBlockingNoKey => '服务器未设置 GEMINI_API_KEY。请在 Supabase 的密钥中设置。';

  @override
  String get ahBlockingAuth =>
      'API密钥被拒绝（无效、已删除或属于其他项目）。请在 Google AI Studio 确认密钥。';

  @override
  String get ahBlockingQuota =>
      'AI额度（预付费额度或调用上限）已用完。请在 Google AI Studio（ai.studio/projects）确认余额与付费设置。';

  @override
  String get ahKindNoKey => '未设置密钥';

  @override
  String get ahKindAuth => '密钥被拒';

  @override
  String get ahKindQuota => '达到上限';

  @override
  String get ahKindOverload => '繁忙或故障';

  @override
  String get ahKindBadRequest => '请求错误';

  @override
  String get ahKindNetwork => '无法连接';

  @override
  String get ahKindParse => '响应格式错误';

  @override
  String get ahKindOther => '其他';

  @override
  String get ahRecentErrors => '最近的错误';

  @override
  String get ahNoErrors => '此期间没有错误';

  @override
  String get ahPing => '连接测试';

  @override
  String ahPingOk(int ms, String model) {
    return '连接正常（$ms ms・$model）';
  }

  @override
  String ahPingFailed(String kind) {
    return '无法连接: $kind';
  }

  @override
  String get ahHowJudged => '判定方法';

  @override
  String get ahHowJudgedBody =>
      '整体判定取四项指标中最差的结果（无数据的指标不计入）。若最后一次调用因未设置密钥、密钥被拒或达到上限而失败，则无论其他指标如何均为「异常」。';

  @override
  String get ahRefresh => '刷新';

  @override
  String get errorAiCredits =>
      'AI额度（预付费额度或调用上限）已用完，无法用AI读取。请在 Google AI Studio 确认余额与付费设置。Excel、CSV 及含文字的PDF不使用AI也可读取。';

  @override
  String get errorAiKey => 'AI的API密钥无法使用，无法用AI读取。请在 管理 → AI运行状态 进行连接测试。';

  @override
  String get ibStateDraft => '草稿';

  @override
  String get ibStateExpected => '待到货';

  @override
  String get ibStatePartial => '部分到货';

  @override
  String get ibStateReceived => '已到货';

  @override
  String get ibStateOver => '超量到货';

  @override
  String get ibStateClosed => '已结（有短缺）';

  @override
  String get ibStateCancelled => '已取消';

  @override
  String get ibStateOnHold => '暂缓';

  @override
  String get ibDocPurchaseConfirmation => '订单确认书';

  @override
  String get ibDocDeliverySchedule => '交货计划表';

  @override
  String get ibDocDeliveryNote => '送货单';

  @override
  String get ibDocInvoice => '发票';

  @override
  String get ibDocOther => '其他';

  @override
  String get ibDocType => '单据类型';

  @override
  String get ibExpectedArrival => '预计到货日';

  @override
  String get ibScheduledInspection => '预计检验日';

  @override
  String get ibUndated => '未定';

  @override
  String get ibSetDate => '选择日期';

  @override
  String get ibClearDate => '设为未定';

  @override
  String get ibChange => '更改';

  @override
  String get ibInvoiceNote => '发票上的数量不等于实际到货。按预计入库登记，实际到货数量在收货时确认。';

  @override
  String get ibDatesSection => '单据与计划';

  @override
  String get ibDatesHint => '如果供应商未提供日期，请保持「未定」。系统不会自动填入今天或明天。';

  @override
  String ibUseDocDate(String date) {
    return '将单据日期（$date）作为预计到货日';
  }

  @override
  String get ibDuplicateTitle => '该单据已登记';

  @override
  String get ibDuplicateSameFile => '相同文件';

  @override
  String get ibDuplicateSameNumber => '相同单号';

  @override
  String get ibOpenExisting => '打开已有数据';

  @override
  String get ibUpdateExisting => '用此单据更新已有预计入库';

  @override
  String get ibRegisterSeparately => '作为另一份单据登记';

  @override
  String get ibUpdatedExisting => '已更新已有预计入库';

  @override
  String ibMatchPercent(int pct) {
    return '匹配度 $pct%';
  }

  @override
  String get ibMatchNeedsCheck => '需确认';

  @override
  String get ibCandidates => '候选';

  @override
  String get ibUseCandidate => '确认为此商品';

  @override
  String get ibNewProductCandidate => '新商品候选 — 没有匹配的商品';

  @override
  String get ibDetailTitle => '预计入库';

  @override
  String get ibPlanned => '预计';

  @override
  String get ibReceivedQty => '已到';

  @override
  String get ibRemaining => '剩余';

  @override
  String ibOverQty(int n) {
    return '超出 $n';
  }

  @override
  String ibPlanTotals(int planned, int received, int remaining) {
    return '预计 $planned・已到 $received・剩余 $remaining';
  }

  @override
  String ibExpectedOn(String date) {
    return '预计 $date';
  }

  @override
  String get ibReceiveAction => '收货';

  @override
  String get ibLinesSection => '各商品的预计与到货';

  @override
  String get ibReceiptsSection => '到货记录（分批）';

  @override
  String ibReceiptSeq(int n) {
    return '第$n次到货';
  }

  @override
  String get ibNoReceipts => '尚未到货';

  @override
  String get ibArrivedOn => '实际到货日';

  @override
  String get ibInspectionPending => '待检验';

  @override
  String get ibInspectionDone => '已检验';

  @override
  String ibInspectionScheduled(String date) {
    return '计划检验 $date';
  }

  @override
  String ibInspectionStarted(String date) {
    return '开始检验 $date';
  }

  @override
  String ibInspectionCompleted(String date) {
    return '完成检验 $date';
  }

  @override
  String ibInspectionPassFail(int pass, int fail) {
    return '合格 $pass・不合格 $fail';
  }

  @override
  String ibInspectionProposed(String date) {
    return '计划检验日为 $date。';
  }

  @override
  String get ibMoveInspection => '更改检验日期';

  @override
  String get ibDocumentsSection => '附件';

  @override
  String get ibNoDocuments => '没有附件';

  @override
  String get ibHistorySection => '历史';

  @override
  String get ibDatesSaved => '已保存';

  @override
  String get ibHold => '暂缓';

  @override
  String get ibUnhold => '解除暂缓';

  @override
  String ibEvCreated(String date) {
    return '创建预计入库（预计日: $date）';
  }

  @override
  String ibEvExpectedChanged(String from, String to) {
    return '预计到货日: $from → $to';
  }

  @override
  String ibEvInspectionDateChanged(String from, String to) {
    return '预计检验日: $from → $to';
  }

  @override
  String ibEvStateChanged(String from, String to) {
    return '状态: $from → $to';
  }

  @override
  String get ibEvReceived => '已收货';

  @override
  String ibEvArrivalSet(String from, String to) {
    return '实际到货日: $from → $to';
  }

  @override
  String ibEvOverReceipt(String choice) {
    return '超量收货（$choice）';
  }

  @override
  String get ibEvCancelled => '已取消收货';

  @override
  String ibEvItemRecorded(String jan, String qty) {
    return '收货 $jan ×$qty';
  }

  @override
  String get ibEvInspectionOpened => '加入待检验';

  @override
  String get ibEvInspectionConfirmed => '检验完成';

  @override
  String get ibOverTitle => '超过预计数量';

  @override
  String ibOverLine(int planned, int received, int arriving, int over) {
    return '预计 $planned・已到 $received・本次 $arriving・超出 $over';
  }

  @override
  String get ibOverAccept => '全部收货';

  @override
  String get ibOverCap => '仅收预计数量';

  @override
  String get ibOverHold => '超出部分暂缓收货';

  @override
  String get ibOverAcceptNoPermission => '全部收货需要审批权限。暂缓收货后可由有权限的人员稍后决定。';

  @override
  String ibCandidatesApplied(int n) {
    return '已将送货单上的 $n 项数量作为候选填入。请确认实际到货后再确定。';
  }

  @override
  String get ibTodayTitle => '今日到货';

  @override
  String get ibTodayDue => '今日预计到货';

  @override
  String get ibTodayOverdue => '延迟';

  @override
  String get ibTodayUndated => '日期未定';

  @override
  String get ibTodayAwaitingInspection => '待检验';

  @override
  String get ibTodayPutaway => '待上架';

  @override
  String get ibTodayEmpty => '未来一周没有预计到货';

  @override
  String get ibProductHistory => '供应商・到货・检验记录';

  @override
  String get ibSupplierNames => '供应商的叫法';

  @override
  String get ibAliases => '用于识别的别名';

  @override
  String get ibOpenPlans => '待到货的计划';

  @override
  String get ibNoHistory => '该商品尚无到货记录';

  @override
  String ibLastSeen(String date) {
    return '最近 $date';
  }

  @override
  String get featSupplierProductNames => '供应商商品名';

  @override
  String get featSupplierProductNamesDesc => '各供应商的商品名与编码，以及对应的本公司商品';

  @override
  String get spnSearchHint => '按供应商商品名、编码、JAN或本公司商品搜索';

  @override
  String get spnEmpty => '尚无供应商商品名';

  @override
  String get spnEmptyBody => '将供应商文件中的行关联到本公司商品后，会自动登记到这里。';

  @override
  String get rpEnglishName => '英文标准名';

  @override
  String get rpSuggestEnglish => '用AI建议英文标准名';

  @override
  String get rpSuggestEnglishHint => '建议不会自动保存，请确认或修改后再登记。不会包含供应商名称。';

  @override
  String rpEnglishSuggested(int n) {
    return '已建议 $n 个英文名';
  }

  @override
  String get akTitle => 'Gemini API密钥';

  @override
  String get akIntro => '调用AI时使用的密钥。登记的密钥会加密保存，界面上只显示末尾4个字符。选择密钥后1分钟内切换。';

  @override
  String get akAdd => '登记密钥';

  @override
  String get akEdit => '编辑密钥';

  @override
  String get akServerKey => '服务器设置的密钥（GEMINI_API_KEY）';

  @override
  String get akServerKeyHint => '未选择密钥时，使用在 Supabase 中设置的密钥';

  @override
  String get akInUse => '使用中';

  @override
  String get akTierFree => '免费额度';

  @override
  String get akTierPaid => '付费';

  @override
  String get akTierUnknown => '未指定';

  @override
  String get akDefaultModel => '模型: 默认';

  @override
  String akCalls24h(int n, int failed) {
    return '24小时内 $n 次（失败 $failed）';
  }

  @override
  String get akNotUsedYet => '尚未使用';

  @override
  String get akLastOk => '最近一次调用: 正常';

  @override
  String akLastFailed(String kind) {
    return '最近一次调用: $kind';
  }

  @override
  String get akSwitched => '已切换密钥，1分钟内生效。';

  @override
  String get akTesting => '正在测试连接…';

  @override
  String akRetireQ(String label) {
    return '删除「$label」吗？';
  }

  @override
  String get akRetireBody => '密钥将从存储中清除，无法恢复。';

  @override
  String get akRetireActiveBody => '这是正在使用的密钥。删除后将改用服务器设置的密钥。密钥将从存储中清除，无法恢复。';

  @override
  String get akRetired => '已删除密钥';

  @override
  String get akAdded => '已登记密钥';

  @override
  String get akLabel => '名称';

  @override
  String get akLabelHint => '例: 免费密钥、正式用';

  @override
  String get akKey => 'API密钥';

  @override
  String get akKeyHelp =>
      '请粘贴在 Google AI Studio（ai.studio）的「Get API key」中创建的密钥。保存后不再显示。';

  @override
  String get akNewKey => '新的API密钥（仅更换时填写）';

  @override
  String akNewKeyHelp(String hint) {
    return '留空则保持当前密钥（$hint）';
  }

  @override
  String get akModel => '模型（可选）';

  @override
  String get akModelHint => '留空则使用服务器默认模型';

  @override
  String get akActivateNow => '登记后立即使用此密钥';

  @override
  String get akNeedLabelKey => '请输入名称和API密钥';

  @override
  String get akFreeTierNote =>
      '免费额度的密钥有每分钟和每天的次数上限，超过后需等待重置。发送的内容可能被用于改进Google的服务。预付额度用完的付费密钥在充值前无法使用。';

  @override
  String get featMasterStockImport => '从文件登记商品和库存';

  @override
  String get featMasterStockImportDesc =>
      '用一个文件登记①商品主数据 ②商品库的库存。有问题时停止，可手动或用Excel确认';

  @override
  String get pmMasterStock => '从文件登记商品和库存（2步）';

  @override
  String get pmMasterStockDesc => '①商品主数据（供应商品名、英文名等）→ ②库存数。有问题时停止并提示其他方法';

  @override
  String get miTitle => '从文件登记商品和库存';

  @override
  String get miIntro =>
      '选择要入库的商品和数量清单（Excel、CSV、PDF、照片）：①把供应商品名、英文品名等登记到商品主数据，②按JAN码把数量加到商品库的库存。读取有问题时不登记任何内容，并提示其他方法。';

  @override
  String get miStepFile => '文件';

  @override
  String get miStepMaster => '①商品主数据';

  @override
  String get miStepStock => '②库存';

  @override
  String get miPick => '选择文件并登记';

  @override
  String get miReading => '正在读取…';

  @override
  String get miRegistering => '正在登记到商品主数据…';

  @override
  String get miApplying => '正在反映到库存…';

  @override
  String get miStoppedTitle => '有问题，已停止登记';

  @override
  String get miStoppedBody => '商品主数据和库存都还没有登记任何内容。可以用以下任一方法继续。';

  @override
  String miProblemsCount(int n) {
    return '停止原因：$n项';
  }

  @override
  String miLine(int n) {
    return '第$n行';
  }

  @override
  String get miFile => '整个文件';

  @override
  String get miPbJanMissing => '没有JAN码';

  @override
  String miPbJanInvalid(String value) {
    return 'JAN码不正确（$value）';
  }

  @override
  String miPbJanDuplicate(String value) {
    return '同一JAN码出现两次（$value）';
  }

  @override
  String get miPbNameMissing => '没有商品名';

  @override
  String miPbQtyInvalid(String value) {
    return '数量不是整数（$value）';
  }

  @override
  String get miPbQtyMissing => '没有数量（库存加0）';

  @override
  String get miPbAiDisagree => 'AI两次读取结果不一致';

  @override
  String get miPbTotals => '单据合计与明细合计不一致';

  @override
  String get miPbUnverified => '有AI两次读取不一致的行';

  @override
  String get miPbNoLines => '没有找到商品行';

  @override
  String get miPbNameEnMissing => '没有英文品名';

  @override
  String miPbReadFailed(String message) {
    return '无法读取文件：$message';
  }

  @override
  String get miWayManual => '手动确认并修改';

  @override
  String get miWayManualDesc => '在画面上逐行确认并修改读取内容，也可以增删行。';

  @override
  String get miWayExcel => '用AI转换成Excel后确认';

  @override
  String get miWayExcelDesc =>
      '把读取内容转换成Excel，需要确认的单元格为黄色。在Excel中修改保存后，用\"选择已确认的Excel\"重新选择。原文件和转换的Excel会保存在本次导入中，之后可以下载。';

  @override
  String get miWayTemplate => '下载填写用Excel';

  @override
  String get miWayTemplateDesc => '无法读取时，可在空白Excel中手动填写，再用\"选择已确认的Excel\"选择。';

  @override
  String get miPickCorrected => '选择已确认的Excel';

  @override
  String get miRetryRead => '重新读取';

  @override
  String get miCancel => '取消本次导入';

  @override
  String get miExcelSaved => '已保存Excel。确认修改后，请用\"选择已确认的Excel\"选择。';

  @override
  String get miNotOurSheet => '此Excel中找不到\"JANコード\"列';

  @override
  String get miDownloadOriginal => '原文件';

  @override
  String get miDownloadConverted => '转换的Excel';

  @override
  String get miDownloadCorrected => '已确认的Excel';

  @override
  String get miDownloaded => '已下载';

  @override
  String get miUploadFailed => '无法保存文件（继续登记）';

  @override
  String get miManualTitle => '逐行确认';

  @override
  String get miManualHint => '请修改有颜色的项目。JAN码和商品名为必填。数量是要加到库存的数。';

  @override
  String get miSuggestEn => '用AI建议英文名';

  @override
  String get miAddLine => '添加行';

  @override
  String get miDeleteLine => '删除此行';

  @override
  String get miRegisterChecked => '按此内容登记到商品主数据';

  @override
  String get miBack => '返回';

  @override
  String get miFinish => '完成';

  @override
  String get miFieldJan => 'JAN码';

  @override
  String get miFieldSupplierName => '供应商品名';

  @override
  String get miFieldName => '本公司品名（空则用供应商品名）';

  @override
  String miFieldNameKnown(String name) {
    return '本公司品名（现在：$name）';
  }

  @override
  String get miFieldNameEn => '英文品名';

  @override
  String get miFieldMaker => '制造商';

  @override
  String get miFieldCode => '货号';

  @override
  String get miFieldQty => '数量';

  @override
  String get miFieldUnit => '单位';

  @override
  String miMasterDone(int created, int updated, int mapped) {
    return '已登记到商品主数据（新建 $created・更新 $updated・供应商品名 $mapped）';
  }

  @override
  String miMasterSummary(int created, int updated) {
    return '商品主数据：新建 $created・更新 $updated';
  }

  @override
  String get miStockTitle => '②反映到商品库的库存';

  @override
  String get miStockIntro =>
      '按JAN码找到商品，把数量加到当前库存。当前库存不对时，可先手动修改再加。原数、修改后的数、追加数和合计都会记录。';

  @override
  String get miWarehouse => '仓库';

  @override
  String get miChooseWarehouse => '请选择入库的仓库';

  @override
  String get miNeedAdjust => '反映到库存需要\"库存调整\"权限';

  @override
  String get miOnHandNow => '当前库存';

  @override
  String get miOnHandFix => '手动修改当前库存';

  @override
  String get miAddQty => '追加数';

  @override
  String get miTotal => '合计';

  @override
  String miSupplierCalls(String name) {
    return '供应商：$name';
  }

  @override
  String miApplyStock(int n) {
    return '将$n项反映到库存';
  }

  @override
  String get miLater => '稍后反映';

  @override
  String miStockDone(int lines, int added) {
    return '已反映到库存（$lines项，共追加$added个）';
  }

  @override
  String miResultLine(String before, String added, String after) {
    return '原库存 $before ＋ 追加 $added ＝ $after';
  }

  @override
  String miResultLineFixed(
      String before, String set, String added, String after) {
    return '原库存 $before → 手动改为 $set ＋ 追加 $added ＝ $after';
  }

  @override
  String get miNew => '新建';

  @override
  String get miUpdated => '更新已有';

  @override
  String get miHistory => '导入记录';

  @override
  String get miHistoryEmpty => '还没有导入';

  @override
  String get miStatusReading => '读取中';

  @override
  String get miStatusStopped => '已停止（未登记）';

  @override
  String get miStatusMasterDone => '已登记主数据，库存未反映';

  @override
  String get miStatusStockDone => '已反映到库存';

  @override
  String get miStatusCancelled => '已取消';

  @override
  String get miOpenStock => '反映到库存';

  @override
  String get miOpenResult => '查看结果';

  @override
  String miLinesCount(int n) {
    return '$n行';
  }

  @override
  String get miSheetName => '商品和数量';

  @override
  String get miSetOnHand => '修改库存数';

  @override
  String miSetOnHandTitle(String name) {
    return '\"$name\"的库存数';
  }

  @override
  String get miSetOnHandHint => '输入现有数量。与之前的差额会作为\"库存调整（手动修改）\"记录。';

  @override
  String miSetOnHandWas(int n) {
    return '修改前：$n';
  }

  @override
  String get miSetOnHandNote => '备注（可选）';

  @override
  String miSetOnHandDone(int before, int after) {
    return '库存数已从 $before 改为 $after';
  }

  @override
  String get featOutboundProposal => '发货建议';

  @override
  String get featOutboundProposalDesc => '按库存的百分比或数量生成出库，并把收货方和出库清单做成可发送的Excel';

  @override
  String get featShipDestinations => '收货方卡片';

  @override
  String get featShipDestinationsDesc => '用卡片管理出口所需的收货方公司・地址・联系人・电话等';

  @override
  String get obIntro =>
      '从商品库中选择要出货的商品（少量也可）。勾选商品（按住Shift可范围选择），用批量设置（可出数量的％・库存的％・统一◯个・全部可出数量）或手动输入数量，然后「加入出库清单」。登记后成为「出库预定」，保留库存，并连接出库日历・装箱・总重量。';

  @override
  String get obDestination => '收货方';

  @override
  String get obChooseDestination => '从已保存的收货方中选择';

  @override
  String get obDestNew => '新收货方';

  @override
  String get obDestEdit => '编辑收货方';

  @override
  String get obDestName => '公司名（必填）';

  @override
  String get obDestDepartment => '部门';

  @override
  String get obDestContact => '联系人';

  @override
  String get obDestPostal => '邮编';

  @override
  String get obDestCountry => '国家（JP、US等）';

  @override
  String get obDestAddress1 => '地址';

  @override
  String get obDestAddress2 => '楼名、房间号等';

  @override
  String get obDestPhone => '电话';

  @override
  String get obDestEmail => '邮箱';

  @override
  String get obDestNote => '备注';

  @override
  String obDestAttn(String name) {
    return '$name 收';
  }

  @override
  String obDestUsed(int n) {
    return '使用次数：$n';
  }

  @override
  String get obDestEmpty => '还没有保存的收货方';

  @override
  String obDestRetireQ(String name) {
    return '要从收货方中移除\"$name\"吗？';
  }

  @override
  String get obDestRetireBody => '已有出库记录中的地址保持不变。';

  @override
  String get obNeedName => '请输入公司名';

  @override
  String get obShipDate => '出库预定日：未定（点击确定）';

  @override
  String obShipDateIs(String date) {
    return '出库预定日：$date';
  }

  @override
  String get obHowMuch => '批量填入所选商品的数量';

  @override
  String get obModePercent => '按百分比建议';

  @override
  String get obModeDirect => '直接输入数量';

  @override
  String get obPercent => '比例';

  @override
  String get obBaseOnHand => '相对全部库存';

  @override
  String get obBaseFree => '相对可出货数';

  @override
  String get obRoundDown => '舍去零头';

  @override
  String get obRoundNearest => '四舍五入';

  @override
  String get obRoundUp => '进位';

  @override
  String get obPropose => '建议';

  @override
  String obProposed(int n, int units) {
    return '已建议$n个品目，共$units个。数量可以修改。';
  }

  @override
  String get obPercentInvalid => '请输入0〜100的比例';

  @override
  String get obDirectHint => '请逐个输入出货数量。取消勾选的商品不出货。';

  @override
  String get obCapNote => '可以登记超过可出数（库存 − 保留）的数量，但超出部分会显示为缺货，备齐前不会自动出库。';

  @override
  String get obSearch => '按商品名、JAN、制造商筛选';

  @override
  String get obNoStock => '此仓库没有库存';

  @override
  String obStockLine(int onHand, int reserved, int inOpen, int free) {
    return '全部库存 $onHand・已分配 $reserved・待出库 $inOpen・可出货 $free';
  }

  @override
  String get obQty => '出货数';

  @override
  String obOverShort(int n) {
    return '最多 $n';
  }

  @override
  String obOverFree(String name, int free) {
    return '「$name」超过可出数（$free）';
  }

  @override
  String obSummary(int n, int units) {
    return '$n个品目，共$units个';
  }

  @override
  String get obDraftExcel => '用Excel确认（草稿）';

  @override
  String obCreate(int n) {
    return '登记为出库预定（$n种）';
  }

  @override
  String get obNothing => '没有要出货的商品';

  @override
  String get obNeedDestination => '请选择或新建收货方';

  @override
  String obCreated(String number, int lines, int units) {
    return '已创建出库 $number（$lines个品目，$units个）';
  }

  @override
  String get obSheetExcel => '将收货方和出库清单下载为Excel';

  @override
  String get obOpenShipment => '打开出库（去装箱、出货）';

  @override
  String get obAnother => '继续创建另一个出库';

  @override
  String get obExcelSaved => '已保存Excel，可直接发送给对方。';

  @override
  String get obStockExcel => '将全部库存下载为Excel';

  @override
  String obStockSaved(int n) {
    return '已将库存清单（$n条）保存为Excel';
  }

  @override
  String get featPurchaseRequest => '进货希望清单';

  @override
  String get featPurchaseRequestDesc =>
      '将下游（终端客户）的到货希望和今后计划整理成清单，按商品汇总并与库存・保留对比查看缺口';

  @override
  String get prIntro =>
      '记录不经过自有库存的发货，如直发（由供货商直接发给客户）或代发。读取发货明细文件，或用\"添加行\"逐行输入。商品库中没有的商品也可记录，库存不会变动。';

  @override
  String get prNew => '新清单';

  @override
  String get prEmpty => '还没有保存的清单';

  @override
  String prRemoveQ(String number) {
    return '要删除 $number 吗？';
  }

  @override
  String get prSupplier => '供应商（可选）';

  @override
  String get prSupplierNone => '不指定';

  @override
  String get prStockOf => '库存对象';

  @override
  String get prAllWarehouses => '全部仓库';

  @override
  String get prTitleField => '标题';

  @override
  String get prReplyBy => '选择回复期限';

  @override
  String prReplyByIs(String date) {
    return '回复期限：$date';
  }

  @override
  String get prBulkTitle => '批量设置';

  @override
  String get prModePercent => '库存的◯%';

  @override
  String get prModeFixed => '统一◯个';

  @override
  String get prModeMax => '补到最大库存';

  @override
  String get prModePercentHint => '相对当前库存的比例（库存为0的商品为0）。';

  @override
  String get prModeFixedHint => '给所选商品全部填入相同数量。';

  @override
  String get prModeMaxHint => '仓库最大库存（没有则用订货点）减去当前库存。';

  @override
  String get prBulkQty => '数量';

  @override
  String get prBulkInvalid => '请输入批量设置的数值';

  @override
  String prBulkApplied(int n) {
    return '已为$n个品目填入数量';
  }

  @override
  String prApplySelected(int n) {
    return '应用到所选$n项';
  }

  @override
  String prApplyVisible(int n) {
    return '应用到显示中的$n项';
  }

  @override
  String get prOnlyInList => '只显示清单中的商品';

  @override
  String get prOnlySupplier => '只显示该供应商的商品';

  @override
  String get prRangeMode => '范围选择';

  @override
  String get prRangeHint => '范围选择：点击第一个和最后一个商品，选中其间所有商品。';

  @override
  String get prShiftHint => '按住Shift键选择，可一次选中与上次所选商品之间的全部商品。';

  @override
  String get prSelectVisible => '选择全部显示';

  @override
  String prSelectedCount(int n) {
    return '已选$n项';
  }

  @override
  String get prInclude => '加入清单';

  @override
  String get prExclude => '从清单排除';

  @override
  String get prClearSelection => '取消选择';

  @override
  String get prAddManual => '手动添加商品';

  @override
  String get prAddManualOk => '添加';

  @override
  String get prManualName => '手动输入';

  @override
  String get prManualNeed => '请输入品名和1以上的数量';

  @override
  String get prManualTag => '手动';

  @override
  String get prNoRows => '没有可显示的商品';

  @override
  String prOnHand(int n) {
    return '库存 $n';
  }

  @override
  String prReorder(int n) {
    return '订货点 $n';
  }

  @override
  String prMax(int n) {
    return '最大 $n';
  }

  @override
  String prTheirs(String text) {
    return '供应商：$text';
  }

  @override
  String get prQty => '希望数';

  @override
  String get prWithStock => '在Excel中写入本公司库存';

  @override
  String get prExcel => '下载Excel';

  @override
  String get prSave => '保存';

  @override
  String prSaved(String number, int lines, int units) {
    return '已保存 $number（$lines个品目，$units个）';
  }

  @override
  String get prNothing => '清单中没有商品';

  @override
  String get akReadingTitle => '读取用（读取文件、商品名等）';

  @override
  String get akSpecTitle => '尺寸・重量查询用';

  @override
  String get akSpecIntro =>
      '商品主数据中\"用AI查询尺寸・重量\"所用的密钥。因使用Google搜索，与读取分开使用不同密钥可区分次数和费用。';

  @override
  String get akSpecSameAsReading => '使用与读取相同的密钥';

  @override
  String get akSpecSameAsReadingHint => '此处未选择时，用上方正在使用的密钥查询';

  @override
  String akLookups24h(int n) {
    return '24小时内查询 $n 次';
  }

  @override
  String get akForLookup => '查询用';

  @override
  String get akPurpose => '主要用途';

  @override
  String get akPurposeReading => '读取用';

  @override
  String get akPurposeLookup => '尺寸・重量查询用';

  @override
  String get akActivateNowLookup => '登记后立即用于查询';

  @override
  String get slButton => '用AI查询尺寸・重量';

  @override
  String get slTitle => '用AI查询尺寸・重量';

  @override
  String get slSearching => '正在网上查询…（可能需要几十秒）';

  @override
  String get slRetry => '重新查询';

  @override
  String get slNothingFound => '没有找到可靠的数值，请手动输入。';

  @override
  String slWeight(String value) {
    return '重量 $value';
  }

  @override
  String get slWeightNone => '没有找到重量';

  @override
  String slSize(String w, String d, String h) {
    return '尺寸 宽$w×深$d×高$h mm';
  }

  @override
  String get slSizeNone => '没有找到尺寸';

  @override
  String get slBasisProduct => '商品本体的数值';

  @override
  String get slBasisPackage => '含包装的数值';

  @override
  String get slBasisUnknown => '不明是本体还是含包装';

  @override
  String slConfidence(int n) {
    return '可信度 $n%';
  }

  @override
  String get slCheckPlease => '请先确认依据页面再反映';

  @override
  String get slSources => '依据页面';

  @override
  String get slNoSources => '没有返回依据页面';

  @override
  String slKey(String label) {
    return '使用的密钥：$label';
  }

  @override
  String slKeyFallback(String label) {
    return '因没有查询用密钥，使用了读取用密钥（$label）';
  }

  @override
  String get slSave => '反映勾选的数值';

  @override
  String get slSaved => '已反映尺寸・重量（来源：网络）';

  @override
  String get slSavedNote => 'AI查询的数值（需确认）';

  @override
  String get obPriceTitle => '价格（显示在单据上）';

  @override
  String get obPriceBase => '基准列';

  @override
  String get obPriceRate => '折扣率';

  @override
  String get obPricePercent => '％';

  @override
  String get obPriceFormula => '公式';

  @override
  String get obPriceValueInvalid => '请用数字输入折扣率・％';

  @override
  String obFormulaError(String err) {
    return '无法读取公式：$err';
  }

  @override
  String obPriceApplied(int n) {
    return '已设定 $n 件的出货单价';
  }

  @override
  String obPriceAppliedSkipped(int set, int skipped) {
    return '已设定 $set 件，$skipped 件因没有基准值未变更';
  }

  @override
  String get obStepCent => '0.01单位';

  @override
  String obStep(int n) {
    return '$n日元单位';
  }

  @override
  String obPriceApplyShipping(int n) {
    return '批量设定出货的 $n 件';
  }

  @override
  String obPriceApplyShown(int n) {
    return '批量设定显示中的全部 $n 件';
  }

  @override
  String get obPriceRateHint =>
      '基准 × 折扣率。例：以成本为基准 1.3 → 成本的1.3倍，以定价为基准 0.7 → 七折';

  @override
  String get obPricePercentHint => '基准 ± ％。例：+20 → 加价20%，-10 → 减价10%';

  @override
  String get obPriceFormulaHint =>
      '可用名称：原价・定价・销售价格・出货单价・基准（所选列）。函数：ROUND / ROUNDUP / ROUNDDOWN(值, 位数)、CEILING / FLOOR(值, 单位)、MIN / MAX / ABS。例：ROUNDUP(原価*1.3, -1)';

  @override
  String get obSheetColumns => '单据上显示的价格：';

  @override
  String get obColCost => '成本';

  @override
  String get obColList => '定价';

  @override
  String get obColSell => '销售价格';

  @override
  String get obColShip => '出货单价';

  @override
  String get obBaseShip => '当前出货单价（折扣后）';

  @override
  String get obBelowCost => '低于成本';

  @override
  String obAmountTotal(String amount) {
    return '出货金额合计 ¥$amount';
  }

  @override
  String obPricesLine(String cost, String list, String sell) {
    return '成本 $cost · 定价 $list · 销售价格 $sell';
  }

  @override
  String get plAllWarehouses => '全部仓库';

  @override
  String plShowingWarehouse(String name) {
    return '显示中的仓库：$name';
  }

  @override
  String plStockSummary(int items, int units, String unit) {
    return '有库存 $items 种・合计 $units $unit';
  }

  @override
  String get plWarehouseInactive => '停用';

  @override
  String get plSplitOn => '两个仓库分屏显示';

  @override
  String get plSplitOff => '恢复为单屏';

  @override
  String get plStockAll => '全部商品';

  @override
  String get plStockIn => '有库存';

  @override
  String get plStockOut => '无库存';

  @override
  String plStockLine(int onHand, int reserved, int available) {
    return '库存 $onHand · 已分配 $reserved · 可出货 $available';
  }

  @override
  String plStockShort(int onHand, int available) {
    return '库存 $onHand（可出货 $available）';
  }

  @override
  String get plNoStock => '无库存';

  @override
  String get plNoStockHere => '此仓库无库存';

  @override
  String get plNoneInStock => '此仓库没有有库存的商品';

  @override
  String get plNoneOutOfStock => '此仓库没有缺货的商品';

  @override
  String get copyAction => '复制';

  @override
  String copiedValue(String value) {
    return '已复制「$value」';
  }

  @override
  String get whFieldCodeOptional => '仓库代码（留空自动生成）';

  @override
  String whCodeAuto(String code) {
    return '留空则以「$code」登记。仅在需要更改时输入';
  }

  @override
  String get supViewSuppliers => '按供应商';

  @override
  String get supViewNames => '商品名一览';

  @override
  String get supSearchHint => '按供应商名称・代码・常购商品查找';

  @override
  String get supEmpty => '没有供应商';

  @override
  String supCardStats(int products, int purchases, int units) {
    return '经营 $products 种 · 进货 $purchases 次 · 合计 $units 个';
  }

  @override
  String supLastAt(String date) {
    return '最后进货 $date';
  }

  @override
  String get supNoPurchases => '尚无进货记录';

  @override
  String supTop(String names) {
    return '常购：$names';
  }

  @override
  String supTabProducts(int n) {
    return '常购商品（$n）';
  }

  @override
  String supTabHistory(int n) {
    return '进货记录（$n）';
  }

  @override
  String supTotals(int purchases, String units) {
    return '进货 $purchases 次 · 合计 $units 个';
  }

  @override
  String get supNoProducts => '此供应商尚无商品';

  @override
  String get supNoProductsBody => '导入带有此供应商的发票・送货单或下单后，将显示在这里。';

  @override
  String get supNextOrderHint =>
      '以前进过的商品已勾选，数量与上次相同。确认后按「入荷希望リストを作る」即生成发给此供应商的进货希望清单（可下载Excel）。';

  @override
  String get supQtyLast => '数量：与上次相同';

  @override
  String get supQtyAverage => '数量：平均';

  @override
  String get supQtyNone => '数量：空白';

  @override
  String get supSelectAll => '全选';

  @override
  String get supSelectDue => '仅超过下次目安的';

  @override
  String get supClear => '取消选择';

  @override
  String supStockIn(String warehouse) {
    return '库存：$warehouse';
  }

  @override
  String get supNeverBought => '尚未进货（仅有商品名对应）';

  @override
  String supBought(int times, String total) {
    return '进货 $times 次 · 合计 $total 个';
  }

  @override
  String supLast(String qty, String date) {
    return '上次 $qty 个（$date）';
  }

  @override
  String supAverage(String qty) {
    return '平均 $qty 个';
  }

  @override
  String supEvery(int days, String date) {
    return '约每$days天 · 下次目安 $date';
  }

  @override
  String get supDue => '已超过目安';

  @override
  String supOnHand(String n) {
    return '库存 $n';
  }

  @override
  String get supQty => '数量';

  @override
  String supChosen(int count, int units) {
    return '$count 种 · 合计 $units 个';
  }

  @override
  String get supMakeRequest => '生成进货希望清单';

  @override
  String get supNothingChosen => '请选择已填数量的商品';

  @override
  String supRequestTitle(String supplier, String date) {
    return '$supplier 下次订货（$date）';
  }

  @override
  String supRequestMade(String number, int lines, int units) {
    return '已生成进货希望清单 $number（$lines 种・$units 个）';
  }

  @override
  String get supSourcePo => '订单';

  @override
  String get supSourceDelivery => '送货・发票';

  @override
  String get supSourceImport => '文件导入';

  @override
  String supEventLines(int lines, String units) {
    return '$lines 种 · $units 个';
  }

  @override
  String get miPbAiQuota =>
      'AI余额（额度）不足，无法用AI读取项目，下面缺少商品名等即因此。请在 管理 → AI设置 切换密钥或在 Google AI Studio 充值后重新选择。';

  @override
  String get miPbAiAuth => 'AI密钥被拒绝（无效或无权限）。请在 管理 → AI设置 检查密钥。';

  @override
  String get miPbAiNoKey => '没有可用的AI密钥。请在 管理 → AI设置 登记并设为使用中。';

  @override
  String get miPbAiDown => '无法连接AI。请稍候再重新选择。';

  @override
  String get xlExport => '导出为Excel';

  @override
  String xlExportShown(int n) {
    return '当前显示的$n条';
  }

  @override
  String get xlExportShownHint => '仅搜索和筛选的结果';

  @override
  String get xlExportAll => '全部';

  @override
  String get xlExportAllHint => '不论搜索和筛选，全部导出';

  @override
  String xlSaved(int n) {
    return '已将$n条保存为Excel';
  }

  @override
  String get featStockFileImport => '订货';

  @override
  String get featStockFileImportDesc => '导入供应商的发票・送货单，登记库存与商品，并按订单确认验货・付款・汇款记录';

  @override
  String get sfIntro =>
      '根据JAN码和数量登记库存。Excel/CSV按“JANコード”“数量”标题读取；PDF（文字或扫描）和照片由AI读取，登记前可核对修改。商品本身请通过价格台账登记。';

  @override
  String get sfWarehouse => '仓库';

  @override
  String get sfModeAdd => '加到现有库存';

  @override
  String get sfModeSet => '把库存改为此数';

  @override
  String get sfModeAddHint => '把数量加到现有库存上（如到货）。';

  @override
  String get sfModeSetHint => '按文件中的数量设定库存（如盘点后）。差额记为修正。';

  @override
  String get sfPick => '选择文件（Excel/CSV/PDF/图片）';

  @override
  String get sfTemplate => '填写用Excel';

  @override
  String sfRead(String name, int n, int units) {
    return '$name：$n个商品，共$units件';
  }

  @override
  String get sfNoHeader => '找不到“JANコード”和“数量”列。请在首行加上这些标题（可使用填写用Excel）。';

  @override
  String sfProblems(int n) {
    return '$n行无法读取（不登记）';
  }

  @override
  String sfPbNoJan(int row, String value) {
    return '第$row行：无法读取JAN码（$value）';
  }

  @override
  String sfPbBadQty(int row, String value) {
    return '第$row行：无法读取数量（$value）';
  }

  @override
  String sfUnknown(int n) {
    return '$n个JAN不在商品库中，不登记。请先通过价格台账登记';
  }

  @override
  String get sfOpenPriceBook => '在价格台账读取文件';

  @override
  String sfMerged(int n) {
    return '同一JAN的$n行已合计';
  }

  @override
  String sfApply(int n) {
    return '登记到库存（$n个商品）';
  }

  @override
  String get sfApplyShort => '登记';

  @override
  String sfConfirmQ(String warehouse) {
    return '要登记到$warehouse的库存吗？';
  }

  @override
  String sfConfirmAdd(int n, int units) {
    return '将$n个商品、共$units件加到现有库存。';
  }

  @override
  String sfConfirmSet(int n) {
    return '将$n个商品的库存设为文件中的数量。差额记为修正。';
  }

  @override
  String sfDone(int id, int n, int change) {
    return '导入 #$id：已登记$n个商品（增减$change件）';
  }

  @override
  String sfSkipped(int n) {
    return '不在商品库中的$n个JAN未登记';
  }

  @override
  String get sfHistory => '导入记录';

  @override
  String get sfBadFile => '无法读取此文件。请选择Excel（.xlsx）或CSV。';

  @override
  String get sfNoPermission => '登记库存需要“库存调整”权限。';

  @override
  String get miHistoryTitle => '导入记录（商品与库存）';

  @override
  String miStockFileSummary(int n, int change) {
    return '库存文件：$n个商品，增减$change件';
  }

  @override
  String get shFileStock => '从文件登记库存';

  @override
  String get shFileMaster => '从文件登记商品与库存';

  @override
  String get shReceipt => '入库・检品';

  @override
  String get shAdjust => '手动修正・盘点';

  @override
  String get shShip => '出库';

  @override
  String get shTransfer => '仓库间调拨';

  @override
  String get shOther => '其他';

  @override
  String get sgFile => '文件导入';

  @override
  String get sgReceipt => '入库・检品';

  @override
  String get sgAdjust => '手动修正・盘点';

  @override
  String get sgOther => '其他（调拨等）';

  @override
  String shDays(int n) {
    return '$n天';
  }

  @override
  String get shProductTitle => '库存推移';

  @override
  String get shStock => '库存数';

  @override
  String get shFromFile => '从文件追加';

  @override
  String shNoChanges(int n) {
    return '此期间无库存变动（当前库存$n）';
  }

  @override
  String shSummary(int start, int now) {
    return '期初$start → 当前$now';
  }

  @override
  String shAfter(int n) {
    return '→ $n';
  }

  @override
  String get shAllWarehouses => '全部仓库';

  @override
  String shUnits(String n) {
    return '$n件';
  }

  @override
  String get shLibraryChartTitle => '累计追加数量（按方式）';

  @override
  String get shLibraryEmpty => '此期间没有追加库存';

  @override
  String shFilesTitle(int n) {
    return '改变库存的文件（$n个）';
  }

  @override
  String get shNoFiles => '此期间没有从文件登记的库存';

  @override
  String shFileLine(int products, String units) {
    return '$products个商品・$units件';
  }

  @override
  String get plTabStock => '库存推移';

  @override
  String sfLineAdd(int before, int qty, int after) {
    return '当前$before ＋ $qty ＝ $after';
  }

  @override
  String sfLineSet(int before, int qty, String diff) {
    return '当前$before → $qty（$diff）';
  }

  @override
  String sfFileName(String name) {
    return '文件中的写法：$name';
  }

  @override
  String get sfSetWarning => '此方式会清除当前库存并替换为文件数量。追加到货请选择“加到现有库存”。';

  @override
  String sfConfirmTotals(int before, int after) {
    return '库存合计：$before → $after';
  }

  @override
  String sfInPriceBook(int n) {
    return '$n个JAN在价格台账中——用台账的商品名登记到商品库后即可追加库存';
  }

  @override
  String sfRegisterFromBook(int n) {
    return '用台账名称登记（$n个）';
  }

  @override
  String sfRegistered(int n) {
    return '已将$n个登记到商品库';
  }

  @override
  String get sfNeedManage => '登记需要“商品管理”权限';

  @override
  String get sfAiReading => 'AI正在读取文件（PDF可能需要2分钟以上）…';

  @override
  String sfAiRead(int n) {
    return '已由AI读取。请核对JAN码和数量（点击行可修改数量或排除）。需确认$n行';
  }

  @override
  String get sfAiNothing => 'AI也无法读取JAN码和数量。请抄写到填写用Excel后再选择。';

  @override
  String get sfDoubtful => 'AI对此行没有把握（两次读取不一致或JAN校验位不符等）';

  @override
  String get sfQty => '数量';

  @override
  String get sfRemoveLine => '排除此行';

  @override
  String get ivOpen => '查看读取结果';

  @override
  String get ivWindow => '在新窗口打开';

  @override
  String ivTitle(int id) {
    return '导入 #$id';
  }

  @override
  String get ivOriginal => '原始文件';

  @override
  String get ivRead => '读取内容与结果';

  @override
  String get ivNoOriginal => '此导入未保存原始文件';

  @override
  String get ivSave => '保存原始文件';

  @override
  String get ivCannotShow => '此格式无法在此显示。请“保存原始文件”后打开。';

  @override
  String ivFateIn(String name, String before, String after, String change) {
    return '→ $name：库存 $before → $after（$change）';
  }

  @override
  String get ivFateMerged => '→ 与上方同一JAN的行合计后登记';

  @override
  String get ivFateNoJan => '→ 未登记：无法读取JAN码';

  @override
  String get ivFateBadQty => '→ 未登记：无法读取数量';

  @override
  String get ivFateNotInLibrary => '→ 未登记：不在商品库中';

  @override
  String get ivFateRemoved => '→ 未登记：登记前已排除';

  @override
  String get ivByAi => '由AI读取';

  @override
  String get ivBySheet => '从表格（Excel/CSV）读取';

  @override
  String get ivByOld => '此导入未保存读取内容（仅显示已登记的行）';

  @override
  String ivRows(int n) {
    return '$n行';
  }

  @override
  String ivIn(int n) {
    return '已登记 $n';
  }

  @override
  String ivOut(int n) {
    return '未登记 $n';
  }

  @override
  String ivDoubts(int n) {
    return '需确认 $n';
  }

  @override
  String ivAsRead(String jan, String name, String qty) {
    return '文件：JAN $jan ・「$name」・ 数量 $qty';
  }

  @override
  String ivEdited(String file, String applied) {
    return '数量由文件的$file修改为$applied后登记';
  }

  @override
  String sfNotInLibrary(int n) {
    return '$n个商品不在商品库中';
  }

  @override
  String sfRegisterNew(int n) {
    return '也将这些登记到商品库并登记库存（$n个）';
  }

  @override
  String get sfRegisterNewHint => '价格台账中有的JAN用台账名称，没有的用文件中的商品名，登记到价格台账和商品库';

  @override
  String sfCannotRegister(int n) {
    return '$n行没有商品名，无法登记（不登记库存）';
  }

  @override
  String sfConfirmRegister(int n) {
    return '其中$n个将先登记为商品库的新商品，再登记库存。';
  }

  @override
  String get sfTooLong => 'AI未能在时限内读完（页数或商品很多的PDF）。请分页选择PDF，或抄写到填写用Excel后再选择。';

  @override
  String get sfReviewXlsx => '下载确认用Excel';

  @override
  String get sfReviewHint => '可在其中核对所有行，修改后再用“选择文件”选择该文件';

  @override
  String get sfReviewSaved => '已保存确认用Excel';

  @override
  String sfCorrectedRows(int n) {
    return '在确认用Excel中修改的行：$n（与读取内容一并保留在记录中）';
  }

  @override
  String sfGoingIn(int n) {
    return '登记到库存的行（$n个商品）';
  }

  @override
  String get sfNewProduct => '新登记';

  @override
  String get sfImplausible => '数量过大（可能读取了JAN或金额）';

  @override
  String sfLeftOut(int n) {
    return '不登记的行（$n）';
  }

  @override
  String get sfNoNameToRegister => '没有商品名，无法登记';

  @override
  String get sfNotRegistering => '不在商品库中，不登记';

  @override
  String sfNotItems(int n) {
    return '$n行不是商品（分店名、地址、空行等，忽略）';
  }

  @override
  String get sfCheckedTitle => '我已确认读取内容';

  @override
  String get sfCheckedHint => '请在上方列表（或确认用Excel）中确认JAN码和数量无误后再登记';

  @override
  String get sfDuplicateQ => '相同内容已登记';

  @override
  String get sfDuplicateAdd => '再次追加会导致库存重复。如要改用修改后的文件，请先在导入记录中撤销之前的导入。';

  @override
  String get sfDuplicateSet => '这会再次按相同数量设定库存。如无误可继续。';

  @override
  String sfDuplicateLine(int id, String at, String file, String why) {
    return '导入 #$id（$at・$file）：$why';
  }

  @override
  String get sfSameFile => '同一文件';

  @override
  String get sfSameLines => '相同JAN与数量';

  @override
  String get sfDuplicateGo => '仍然登记';

  @override
  String get ivUndo => '撤销此导入';

  @override
  String ivUndoQ(int id) {
    return '要撤销导入 #$id 吗？';
  }

  @override
  String get ivUndoBody => '将此导入增减的数量逐一恢复（记为修正）。若之后因出库等使某商品低于0，则无法撤销。';

  @override
  String get ivUndone => '已撤销';

  @override
  String ivUndoDone(int id) {
    return '已撤销导入 #$id';
  }

  @override
  String ivCorrected(String aiJan, String jan, String aiQty, String qty) {
    return '在确认用Excel中修改：JAN $aiJan → $jan・数量 $aiQty → $qty';
  }

  @override
  String get miStatusAwaiting => '待验货';

  @override
  String miFiledOn(String date) {
    return '单据日期 $date';
  }

  @override
  String get sfConfirmStage => '将登记为待验货。在验货画面清点并“验货完成”后，才会计入库存。';

  @override
  String sfStaged(int id, int lines, int qty) {
    return '导入 #$id：$lines个商品已设为待验货（共 $qty个）。验货后计入库存。';
  }

  @override
  String get sfGoInspect => '去验货';

  @override
  String get sfAddInspection => '追加的数量登记为“未验货”，验货人员在“导入验货”确认后才计入库存。';

  @override
  String get sfSetNoInspection => '“将库存设为此数”是数量校正，不经验货立即生效。';

  @override
  String sfApplyStage(int n) {
    return '登记为待验货（$n个商品）';
  }

  @override
  String sfDocDate(String date, String how) {
    return '单据日期：$date（$how）';
  }

  @override
  String get sfDocDateChange => '修改日期';

  @override
  String get sfDateContent => '文件中记载的日期';

  @override
  String get sfDateUploaded => '上传日期';

  @override
  String get sfDateManual => '手动输入';

  @override
  String get calTitle => '导入日历';

  @override
  String get calToday => '今天';

  @override
  String get calPrev => '上个月';

  @override
  String get calNext => '下个月';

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
    return '导入自单据日期起保存$years年，之后自动删除（库存增减记录保留）。';
  }

  @override
  String calMonthList(int n) {
    return '本月导入 $n件';
  }

  @override
  String calDayList(String date, int n) {
    return '$date 的导入 $n件';
  }

  @override
  String get calNone => '这一天没有导入';

  @override
  String calCount(int n) {
    return '$n件';
  }

  @override
  String get calSun => '日';

  @override
  String get calMon => '一';

  @override
  String get calTue => '二';

  @override
  String get calWed => '三';

  @override
  String get calThu => '四';

  @override
  String get calFri => '五';

  @override
  String get calSat => '六';

  @override
  String calIn(int lines, String change) {
    return '$lines个商品・$change个';
  }

  @override
  String get calPaid => '已付款';

  @override
  String get calUnpaid => '未付款';

  @override
  String get featStockInspection => '导入验货';

  @override
  String get featStockInspectionDesc => '清点从文件登记的库存，验货完成后计入库存';

  @override
  String get siEmpty => '没有待验货的文件';

  @override
  String get siIntro => '从文件登记的库存，在这里清点并“验货完成”之前不计入库存。';

  @override
  String siFile(int id, String name) {
    return '导入 #$id · $name';
  }

  @override
  String siLeft(int left, int lines, int qty) {
    return '未验货 $left/$lines行・$qty个';
  }

  @override
  String siBy(String name, String at) {
    return '$name于$at登记';
  }

  @override
  String siBadCount(String name) {
    return '请输入“$name”的清点数量';
  }

  @override
  String get siConfirmQ => '确认验货完成？';

  @override
  String siConfirmBody(int n, int units, String diff) {
    return '$n行・$units个将计入库存。与文件的差异为 $diff个。';
  }

  @override
  String get siConfirmGo => '验货完成';

  @override
  String siDone(int n, int left) {
    return '已将$n行计入库存（剩余未验货$left行）';
  }

  @override
  String siTitle(int id) {
    return '导入 #$id 验货';
  }

  @override
  String siOpenLines(int open, int total) {
    return '未验货 $open行（共$total行）';
  }

  @override
  String get siAllDone => '全部已验货';

  @override
  String get siScan => '扫描JAN（该行将被勾选）';

  @override
  String siScanMiss(String jan) {
    return '$jan 不在此文件的未验货行中';
  }

  @override
  String get siAll => '全选';

  @override
  String siInspected(int qty, String who) {
    return '已验货 $qty个（$who）';
  }

  @override
  String siFileSaid(int qty) {
    return '文件 $qty个';
  }

  @override
  String get siNoPermission => '验货需要“验货确认”或“库存调整”权限。';

  @override
  String siCheckIn(int n) {
    return '将所选$n行设为验货完成';
  }

  @override
  String siDiff(String d) {
    return '差异 $d';
  }

  @override
  String get siCounted => '清点数';

  @override
  String ivKeptUntil(String date, int years) {
    return '保存至$date（$years年）';
  }

  @override
  String get ivPaid => '已向供应商付款';

  @override
  String ivPaidAt(String at) {
    return '于$at标记为已付款';
  }

  @override
  String get ivNote => '备注';

  @override
  String get ivNoteSave => '保存备注';

  @override
  String get ivSaved => '已保存';

  @override
  String get ivAwaiting => '待验货：此导入的库存在验货完成前未计入库存。';

  @override
  String ivAwaitingCount(int n) {
    return '待验货 $n';
  }

  @override
  String ivFateAwaiting(String name, String qty) {
    return '→ $name：待验货（文件 $qty个）';
  }

  @override
  String get ivOpenTab => '以Excel格式在新标签页打开';

  @override
  String get ivDownloadXlsx => '以Excel下载';

  @override
  String get ivTabBlocked => '无法打开新标签页，改为保存Excel文件。';

  @override
  String get ivTabHint => '此表可直接选择复制。如需用Excel打开，请在应用中使用“以Excel下载”。';

  @override
  String get ivXlsxSaved => '已保存Excel文件';

  @override
  String plPending(int n) {
    return '未验货 +$n';
  }

  @override
  String plPendingSummary(int items, int units, int total, String unit) {
    return '未验货 $items个商品・$units$unit（含库存共 $total$unit）';
  }

  @override
  String get pdStock => '库存';

  @override
  String get pdStockTotal => '所有仓库';

  @override
  String pdStockUnit(String base) {
    return '数量以基本单位（$base）计。未验货的数量在验货前不计入库存。';
  }

  @override
  String pdUnitEquals(String unit, String base) {
    return '$unit（文件中的写法。库存按基本单位计，1$unit = 1$base）';
  }

  @override
  String get slEstimated =>
      '此密钥无法使用网络搜索（免费额度上限），这是AI根据自身知识的估计值，没有依据页面。请确认后勾选并应用。';

  @override
  String get slQuota => 'AI次数已达上限。使用网络搜索的查询需要付费（已启用计费）的密钥；可在AI设置中选择“查询用”密钥。';

  @override
  String slUsedKey(String label) {
    return '查询用密钥已达上限，改用“$label”查询';
  }

  @override
  String get slSavedEstimate => '确认AI的估计值（无网络搜索）后输入';

  @override
  String get bwTitle => '批量查询重量';

  @override
  String get bwIntro =>
      'AI以每次5件的方式查询尚未登记重量的在售商品。应用前不会保存。网络上找到且可信度高的会预先勾选，估计值或可信度低的不会。';

  @override
  String bwCount(int n) {
    return '未登记重量：$n件';
  }

  @override
  String bwStart(int n) {
    return '查询$n件';
  }

  @override
  String get bwStop => '停止';

  @override
  String bwProgress(int done, int total) {
    return '已查询 $done/$total件';
  }

  @override
  String get bwEstimates => '由于无法使用网络搜索（免费额度上限），标有“估计”的数值是AI的估计。请确认后再勾选。';

  @override
  String get bwEstimate => '估计';

  @override
  String get bwWaiting => '尚未查询';

  @override
  String bwSave(int n) {
    return '应用已勾选的$n件';
  }

  @override
  String bwSaved(int n) {
    return '已应用$n件重量';
  }

  @override
  String get uomHon => '支';

  @override
  String qcFileWaiting(int n) {
    return '文件导入待验货 $n 件';
  }

  @override
  String get qcFileWaitingHint => '从文件登记的库存。验货完成后才计入库存。';

  @override
  String qcFileWaitingAll(int n) {
    return '查看全部（$n 件）';
  }

  @override
  String get qcFileBadge => '文件导入';

  @override
  String get lgOrderDate => '下单日期';

  @override
  String get lgDeliveryDate => '到货日期';

  @override
  String get lgSerial => '编号';

  @override
  String get lgSupplier => '供货商';

  @override
  String get lgUnit => '单位';

  @override
  String get lgListPrice => '零售价（税前）';

  @override
  String get lgUnitPrice => '单价（税前）';

  @override
  String get lgUnitPriceTax => '单价（含税）';

  @override
  String get lgAmount => '合计';

  @override
  String get lgOrderNumber => '注番';

  @override
  String get ntFieldSerial => '编号（行号）';

  @override
  String get ntFieldSupplier => '供货商（每行）';

  @override
  String get ntFieldUnitPriceTax => '单价（含税）';

  @override
  String get ntFieldDeliveryDate => '到货日期';

  @override
  String get ntFieldOrderNumber => '订单号';

  @override
  String get plStockHistoryAction => '查看库存走势';

  @override
  String get plStockHistoryPick => '选择商品查看库存走势（商品名・JAN・品番）';

  @override
  String plStockHistoryOf(String name) {
    return '“$name”的库存走势';
  }

  @override
  String get plStockHistoryAll => '返回全部';

  @override
  String plStockHistoryPending(int n) {
    return '另有 $n 个未验货。验货完成后计入库存并显示在走势中。';
  }

  @override
  String get rcTitle => '核对读取结果';

  @override
  String get rcIntro =>
      '请与原文件对照，修改不一致的地方。黄色为AI不确定的栏，或“数量×单价”与金额不符的行。也可以去掉行或添加行。全部正确后请按“内容正确・下一步”。';

  @override
  String get rcOriginal => '原文件';

  @override
  String get rcRead => '读取结果';

  @override
  String get rcRow => '行';

  @override
  String get rcRemove => '取消勾选则不导入此行';

  @override
  String get rcRestore => '勾选则导入此行';

  @override
  String get rcAdd => '添加行';

  @override
  String get rcAllColumns => '显示所有列';

  @override
  String rcTotals(int rows, String qty, String amount) {
    return '$rows行・数量合计 $qty・金额合计 $amount';
  }

  @override
  String rcMismatch(int n) {
    return '数量×单价与金额不符的行 $n';
  }

  @override
  String get rcOk => '内容正确・下一步';

  @override
  String get rcNoFile => '无法显示原文件';

  @override
  String get rcCheckedMark => '已与原文件核对';

  @override
  String get sfTableNeeded => '请在表中将AI的读取结果与原文件对照确认。确认前不会进入库存计算。';

  @override
  String get sfOpenTable => '在表中核对・修改';

  @override
  String sfTableChecked(int n, int removed) {
    return '已与原文件核对（修改 $n 行・去掉 $removed 行）';
  }

  @override
  String get sfViewOriginal => '查看原文件';

  @override
  String get rcKeyDoubt => '黄色：AI不确定的栏・数量×单价与金额不符';

  @override
  String get rcKeyChanged => '蓝色：已修改的栏';

  @override
  String get miPbAiLimit => '今天的AI使用上限已到。请在“AI设置”中修改上限，或明天再读取。';

  @override
  String get ahKindLimit => '今日上限';

  @override
  String get aiLimitsTitle => '模型与今日用量';

  @override
  String get aiLimitsIntro =>
      'PDF、扫描件和照片用精度高的模型读取，Excel・CSV的标题等用便宜的模型。本系统不设每日上限，请在Google（Gemini API）的计费与预算设置中控制用量。';

  @override
  String get aiDocumentModel => 'PDF・图片读取';

  @override
  String get aiDocumentModelHint => '建议用高精度模型，以便读取备注栏或品名下方的JAN（每页约几日元）。';

  @override
  String get aiLightModel => 'Excel・CSV标题及其他';

  @override
  String get aiLightModelHint => '标题含义、品名与品番拆分、重量查询等，便宜模型即可。';

  @override
  String get aiDailyLimit => '每天AI调用次数';

  @override
  String get aiDocumentLimit => '每天可读取的PDF・图片数';

  @override
  String aiUsedToday(int n) {
    return '今天 $n 次';
  }

  @override
  String get aiNoLimit => '留空表示无上限';

  @override
  String get aiLimitsHint => '读取一张PDF或图片按读取和复核计2次。商品名的网络搜索和类别划分也各计1次。';

  @override
  String aiModelStrong(String m) {
    return '$m（高精度）';
  }

  @override
  String aiModelMiddle(String m) {
    return '$m（标准）';
  }

  @override
  String aiModelLight(String m) {
    return '$m（最便宜）';
  }

  @override
  String get rcReadOnlyTitle => '读取结果（表）';

  @override
  String get rcReadOnlyIntro =>
      '这是导入时核对过的内容。蓝色为人工修改的栏，删除线为去掉的行。有品名时显示在厂商后的（）中。';

  @override
  String get ivTable => '以表查看';

  @override
  String get sfColProduct => '商品名';

  @override
  String get sfColBefore => '现库存';

  @override
  String get sfColChange => '增减';

  @override
  String get sfColAfter => '反映后';

  @override
  String get sfColNote => '备注';

  @override
  String get rcCatalog => '目录核对';

  @override
  String rcCatalogPage(String page) {
    return '第$page页';
  }

  @override
  String get rcCatalogMissing => '目录中没有';

  @override
  String rcCatalogMissingHint(String maker) {
    return '$maker的目录中没有此JAN，可能读错了。请与原文件核对。';
  }

  @override
  String get rcCatalogNone => '未登记该厂商的目录，未核对';

  @override
  String rcCatalogFoundHint(String catalog, String page, String line) {
    return '$catalog $page\n$line\n点击打开目录页面';
  }

  @override
  String rcCatalogMissingCount(int n) {
    return '目录中没有的JAN $n';
  }

  @override
  String get rcCatalogCopied => '已复制目录URL';

  @override
  String get jcTitle => 'JAN目录';

  @override
  String get jcIntro =>
      '从厂商的网页目录（mediapress iCata，或神户Ecole等meclib目录库）读取JAN、型号和重量，在核对AI读取结果的表格中核对JAN。商品库和进货价格表不会改变。每月2日自动重新读取。';

  @override
  String get jcUrl => '目录URL';

  @override
  String get jcUrlHint =>
      'iCata的浏览URL，或meclib书的URL（例：https://ecole-rg.meclib.jp/zebra2026/book/）';

  @override
  String get jcAdd => '读取';

  @override
  String get jcSyncing => '正在读取目录（需要1〜2分钟）…';

  @override
  String get jcResync => '重新读取';

  @override
  String get jcDelete => '删除';

  @override
  String jcDeleteConfirm(String name) {
    return '删除“$name”及其读取的JAN吗？';
  }

  @override
  String jcCount(int n, int pages) {
    return 'JAN $n个・$pages页';
  }

  @override
  String jcSynced(String date) {
    return '读取时间 $date';
  }

  @override
  String jcError(String error) {
    return '上次读取失败：$error';
  }

  @override
  String get jcEmpty => '尚未登记目录';

  @override
  String get jcBadUrl => '不是mediapress（iCata）或meclib的目录URL';

  @override
  String get jcUnreachable => '无法连接目录网站';

  @override
  String get jcNoJan => '此目录中未找到JAN';

  @override
  String jcDone(int n) {
    return '已读取 $n 个JAN';
  }

  @override
  String get jcOpen => '打开目录';

  @override
  String get jcPdfTitle => 'PDF目录';

  @override
  String get jcPdfIntro =>
      '读取从厂商网站或批发商目录库下载的PDF，提取JAN、型号和重量。文字为图片的PDF（扫描件）无法读取。';

  @override
  String get jcPdfName => '目录名称（留空则用文件名）';

  @override
  String get jcPdfMaker => '厂商（可选）';

  @override
  String get jcPdfUrl => 'PDF的URL（可选，用于打开页面的链接）';

  @override
  String get jcPdfPick => '选择PDF并读取';

  @override
  String jcPdfProgress(int page, int pages, int entries, int weights) {
    return '$page/$pages页・JAN $entries个・重量 $weights个';
  }

  @override
  String get jcPdfNeedsBrowser => '请在电脑浏览器中读取PDF目录。';

  @override
  String get jcPdfBadge => 'PDF';

  @override
  String get jcPdfUnreadable => '无法读取此PDF（可能已损坏或带密码）';

  @override
  String jcDoneWeights(int n, int w) {
    return '已读取 $n 个JAN（其中 $w 个有重量）';
  }

  @override
  String get rcWeight => '重量（单件）';

  @override
  String get rcWeightCatalog => '目录';

  @override
  String get rcWeightAi => 'AI';

  @override
  String get rcWeightProduct => '已登记';

  @override
  String get rcWeightEstimate => '推测';

  @override
  String get rcWeightLooking => '查询中…';

  @override
  String get rcWeightNone => '未找到';

  @override
  String rcWeightCatalogHint(String text, String basis) {
    return '目录记载：$text\n$basis';
  }

  @override
  String rcWeightAiHint(String source) {
    return 'AI在网上查到的值（目录中无重量）\n$source';
  }

  @override
  String get rcWeightProductHint => '商品已登记的重量（人工输入或测量）';

  @override
  String get rcWeightBasisProduct => '本体';

  @override
  String get rcWeightBasisPackage => '含包装';

  @override
  String get rcWeightBasisPack => '每包';

  @override
  String get rcWeightAsk => '用AI查找目录中没有的重量';

  @override
  String get rcWeightLimit => '已达到AI每日上限，停止查找重量';

  @override
  String get productWeightSourceCatalog => '目录';

  @override
  String get swBreakdown => '明细（数量 × 单件重量）';

  @override
  String swLineCalc(int qty, String unit, String total) {
    return '$qty × $unit = $total';
  }

  @override
  String jcSyncingPages(int page, int pages) {
    return '正在读取目录… $page/$pages页';
  }

  @override
  String get jcNoPdf => '此目录不提供页面PDF，无法读取';

  @override
  String get jcTabCatalogs => '目录';

  @override
  String get jcTabReference => '参考资料';

  @override
  String get refIntro =>
      '按年度（4月～次年3月）保存读取的目录以及登记的网站和PDF。每次读取都会保存内容副本（无变化则不保存），以后可以回看。表格可通过浏览器的“打印”→“另存为PDF”保存为PDF。';

  @override
  String get refUrl => '参考网站或PDF的URL';

  @override
  String get refTitleField => '名称（留空则用页面标题）';

  @override
  String get refNote => '备注（可选）';

  @override
  String get refAdd => '添加并保存';

  @override
  String get refSaved => '已保存';

  @override
  String get refSavedAgain => '已确认当前内容（若有变化则已重新保存）';

  @override
  String refDeleteConfirm(String name) {
    return '删除“$name”及其所有保存的副本吗？';
  }

  @override
  String refYear(int year) {
    return '$year年度';
  }

  @override
  String get refEmpty => '本年度没有保存的资料';

  @override
  String get refKindCatalog => '目录';

  @override
  String get refKindSite => '网站';

  @override
  String refCounts(String n, String w) {
    return 'JAN $n个（重量 $w个）';
  }

  @override
  String get refTable => '以表格查看';

  @override
  String get refExcel => 'Excel';

  @override
  String get refPdf => 'PDF';

  @override
  String get refPage => '保存的页面';

  @override
  String get refText => '正文';

  @override
  String get refFile => '文件';

  @override
  String get refNoCopy => '尚无副本';

  @override
  String refChecked(String date) {
    return '最后确认 $date';
  }

  @override
  String get refOpenNow => '打开当前页面';

  @override
  String get refSaveAgain => '保存当前内容';

  @override
  String get refOpenInBrowser => '请在电脑浏览器中打开';

  @override
  String get refBadUrl => '无法保存此URL（仅限公开的http/https页面）';

  @override
  String get refTooLarge => '文件过大，无法保存（最大25MB）';

  @override
  String get refUnreachable => '无法打开该页面';

  @override
  String get refUnreadable => '无法读取保存的副本';

  @override
  String get refTabHint => '可通过浏览器的“打印”→“另存为PDF”将此表保存为PDF。';

  @override
  String get refColTitle => '名称';

  @override
  String get refColMaker => '厂商';

  @override
  String get refColEdition => '发行';

  @override
  String get refColUrl => 'URL';

  @override
  String get refColTaken => '保存时间';

  @override
  String get refColYear => '年度';

  @override
  String get pcJan => 'JAN码';

  @override
  String get pcCode => '型号';

  @override
  String get pcSpec => '尺寸・重量';

  @override
  String get pcStock => '库存';

  @override
  String get pcFacts => '单位等';

  @override
  String get pcPrice => '单价';

  @override
  String get pcReset => '恢复列宽';

  @override
  String get sfJudgingHeadings => '正在用AI判断未知列标题的含义…';

  @override
  String get sfHeadingsTitle => '列标题的判断';

  @override
  String sfHeadingMeaning(String header, String field, String source) {
    return '「$header」→ $field（$source）';
  }

  @override
  String get sfHeadingUnused => '读取库存时不使用';

  @override
  String get sfHeadingsHint =>
      '应用不认识的标题先在该交易方已学习的标题和通用标题中查找，仍无法确定的由AI根据标题和数值判断。如有错误，请在“读取结果确认”中修改。';

  @override
  String get pcName => '商品名';

  @override
  String get plNameMissing => '未登记';

  @override
  String get plNameMissingHint =>
      '导入的文件没有商品名，只按货号登记。可用“用AI查找商品名”从网上查找厂家和网店使用的商品名。';

  @override
  String get plNameByAi => 'AI从网上查到的商品名';

  @override
  String get plFindNames => '用AI查找商品名';

  @override
  String get plFindNamesNone => '没有未登记商品名的商品';

  @override
  String get plFindNamesQ => '要在网上查找商品名吗？';

  @override
  String plFindNamesBody(int count) {
    return '对仅以货号命名的$count件商品，AI根据JAN和货号查找厂家网站、目录和网店使用的商品名。找到的名称会写入商品库和价格台账（不改动人工输入的名称）。';
  }

  @override
  String get plFindNamesRun => '查找';

  @override
  String plFindNamesProgress(int done, int total) {
    return '已查找 $done / $total 件';
  }

  @override
  String plFindNamesDone(int found, int total) {
    return '$total件中已为$found件填入商品名';
  }

  @override
  String get plFindNamesStopped => '中途停止（AI上限、API密钥或无法使用网络搜索等）。请检查AI设置。';

  @override
  String get plSelectDelete => '选择并删除';

  @override
  String get lcExcludeHint => '取消勾选的商品将被排除';

  @override
  String sfNamesFinding(int count) {
    return '正在网上查找新登记的$count件商品的名称…';
  }

  @override
  String sfNamesFound(int found, int total) {
    return '新登记的$total件中，已为$found件填入网上找到的商品名';
  }

  @override
  String get sfNamesAfterCheck => '确认读取结果后，将查找商品名和目录所在页（查不到的商品名可留空登记）。';

  @override
  String sfNamesLooking(int done, int total) {
    return '正在目录和网上查找商品名… $done / $total 件';
  }

  @override
  String sfInCatalog(String catalog, String page) {
    return '$catalog 第$page页';
  }

  @override
  String get sfOnWeb => '网上确认';

  @override
  String calImportedAt(String at) {
    return '导入 $at';
  }

  @override
  String calDocumentDate(String date) {
    return '单据日期 $date';
  }

  @override
  String get rcResult => '结果';

  @override
  String get ivDetails => '导入详情（备注・撤销）';

  @override
  String get pnmIntro =>
      '商品名是店铺和厂家网站上显示的通用名称。显示名按“显示名的组成”样式由日语商品名生成。留空则恢复为“未登记”。';

  @override
  String get pnmSearch => '网上查找';

  @override
  String get pnmFound => '已填入网上找到的名称，请确认后保存';

  @override
  String get pnmNotFound => '网上未找到';

  @override
  String get pdMarketName => '商品名';

  @override
  String get pdDisplayNameHint => '显示名（由商品名按“显示名的组成”样式生成）';

  @override
  String get pdPhotoFind => '从网上查找照片';

  @override
  String get pdPhotoFindAnother => '从网上添加照片';

  @override
  String get pdPhotoSearching => '正在网上查找照片…';

  @override
  String get pdPhotoAdded => '已添加网上的照片。如与实物不符，请在“照片”中更换';

  @override
  String pdPhotoNone(String reason) {
    return '未找到照片（$reason）。可在“照片”中手动添加';
  }

  @override
  String get pdReservedHint => '预留：为计划出货和拣货而保留的数量。可出货 = 库存 − 预留';

  @override
  String plPhotosAdded(int count) {
    return '已从网上添加$count张照片（如与实物不符，请在各商品的“照片”中更换）';
  }

  @override
  String get pmkStar => '设为收藏';

  @override
  String get pmkUnstar => '取消收藏';

  @override
  String get pmkWarn => '添加警告';

  @override
  String get pmkWarning => '警告';

  @override
  String get pmkNote => '警告内容';

  @override
  String get pmkNoteHint => '例：容易与其他颜色混淆／易碎';

  @override
  String get pmkClearWarning => '取消警告';

  @override
  String get pfStarred => '收藏';

  @override
  String get pfWarned => '有警告';

  @override
  String siAllShown(int count) {
    return '选择显示中的$count件';
  }

  @override
  String get siColPhoto => '照片';

  @override
  String get siColAttrs => '颜色・尺寸等';

  @override
  String get siColMarks => '标记';

  @override
  String get siColFile => '文件';

  @override
  String get siFilterHint => '筛选（商品名・JAN・货号・厂家）';

  @override
  String get siWhichOpen => '未检验';

  @override
  String get siWhichDone => '已检验';

  @override
  String get siWhichAll => '全部';

  @override
  String siShown(int shown, int total) {
    return '显示 $shown / $total 行';
  }

  @override
  String get siPhotos => '添加・更换照片';

  @override
  String get siWeightTitle => '输入重量（1单位）';

  @override
  String get siWeightField => '重量';

  @override
  String get siWeightHint => '称得的1个/1支的重量。留空则清除';

  @override
  String get siWeightNote => '检验时称重';

  @override
  String get siWeightSaved => '已保存重量';

  @override
  String get snTitle => '货架备注';

  @override
  String get snIntro => '可自由记录哪个商品放在了哪里（可用条目）。可按位置、内容、商品名、货号、JAN、厂家查找。';

  @override
  String get snSearch => '查找货架备注';

  @override
  String get snAdd => '添加货架备注';

  @override
  String get snEdit => '编辑货架备注';

  @override
  String get snRemove => '从列表移除';

  @override
  String get snEmpty => '尚无货架备注';

  @override
  String get snNoneMatch => '没有匹配的货架备注';

  @override
  String get snNoneForProduct => '该商品没有货架备注';

  @override
  String get snNoProduct => '未指定商品';

  @override
  String get snProduct => '商品（可选）';

  @override
  String get snProductHint => '可按商品名・货号・JAN选择，也可留空';

  @override
  String get snLocation => '存放位置（可选）';

  @override
  String get snLocationHint => '例：A货架上层 / 仓库里面的蓝色箱子';

  @override
  String get snBody => '备注';

  @override
  String get snBodyHint => '・特殊商品放在这里\n・易碎品放在下层';

  @override
  String planArrives(String date) {
    return '预计到货 $date';
  }

  @override
  String planDocDate(String date) {
    return '单据日期 $date';
  }

  @override
  String planEnteredBy(String at, String who) {
    return '登记 $at（$who）';
  }

  @override
  String get planEnteredUnknown => '登记人不明';

  @override
  String get featTaxFiles => '税务师用的文件';

  @override
  String get featTaxFilesDesc => '每月进货（不含税・消费税・含税、登记号）导出Excel，附发票原件';

  @override
  String txIntro(int years) {
    return '将“从文件登记库存”导入的发票按单据日期的月份汇总。每次打开都按当前记录生成，导入、修改、撤销立即反映。列出不含税、消费税（10%・8%）、含税及登记号，也可用于出口退税申请的核对。自单据日期起保存$years年。';
  }

  @override
  String txYear(int year) {
    return '$year年';
  }

  @override
  String txMonth(int year, int month) {
    return '$year年$month月';
  }

  @override
  String txNone(int year) {
    return '$year年没有进货';
  }

  @override
  String txTotals(int count, String net, String tax, String gross) {
    return '$count件　不含税 ¥$net　消费税 ¥$tax　含税 ¥$gross';
  }

  @override
  String txInvoiceFigures(String net, String tax, String gross) {
    return '不含税 ¥$net / 税 ¥$tax / 含税 ¥$gross';
  }

  @override
  String txUpdated(String at) {
    return '最后更新 $at';
  }

  @override
  String txKeptTill(String date) {
    return '保存期限 $date';
  }

  @override
  String txDoubtful(int count) {
    return '需确认 $count件';
  }

  @override
  String get txExcel => '下载Excel';

  @override
  String get txZip => '凭证文件全套（ZIP）';

  @override
  String txZipDone(int count) {
    return '已将Excel和$count份发票打包为ZIP';
  }

  @override
  String txZipMissing(int count, int missing) {
    return '已打包Excel和$count份发票（$missing份原件无法获取，见ZIP内“不足.txt”）';
  }

  @override
  String get txNoSupplier => '供应商不明';

  @override
  String get txNoRegistration => '无登记号';

  @override
  String get txDoubtRegistration => '确认登记号';

  @override
  String get txDoubtTotals => '与单据合计不符';

  @override
  String get txDoubtAmounts => '金额未读取';

  @override
  String get txDoubtDate => '日期按导入日';

  @override
  String get txNoPermission => '需要库存调整、报表或用户管理中任一权限';

  @override
  String supLastPrice(String price) {
    return '单价 ¥$price';
  }

  @override
  String supListPrice(String price) {
    return '定价 ¥$price';
  }

  @override
  String supRate(String rate) {
    return '折扣率 $rate%';
  }

  @override
  String supPriceRange(String min, String max) {
    return '单价区间 ¥$min〜¥$max';
  }

  @override
  String supAmount(String amount) {
    return '金额 ¥$amount';
  }

  @override
  String get supUnits => '个';

  @override
  String supBuysToggle(int n) {
    return '进货记录（$n次）';
  }

  @override
  String txDoubtDuplicate(int id) {
    return '与导入 #$id 为同一发票（重复导入）';
  }

  @override
  String get rdSupplier => '供应商';

  @override
  String get rdRegistration => '登记号';

  @override
  String get rdDocNumber => '发票号';

  @override
  String get groupAccounting => '会计';

  @override
  String get featPayments => '付款';

  @override
  String get featPaymentsDesc => '每张发票的收款账户、金额、原文件、已付款及汇款凭证';

  @override
  String get payIntro => '按导入的订单显示到验货・付款的进度。汇款后勾选“已付款”，并保存汇款完成的画面（截图・PDF）。';

  @override
  String get payUnpaidAll => '全部未付';

  @override
  String get payByMonth => '按月';

  @override
  String get payNone => '本月没有付款';

  @override
  String get payNoneUnpaid => '没有未付的发票';

  @override
  String paySummary(int count, int unpaid, String amount) {
    return '$count件 · 未付 $unpaid件 · 未付合计 ¥$amount';
  }

  @override
  String payInvoiceDate(String date) {
    return '单据日期 $date';
  }

  @override
  String payInvoiceNo(String no) {
    return '发票号 $no';
  }

  @override
  String get payTaxIncluded => '含税';

  @override
  String get payOpenInvoice => '发票（原文件）';

  @override
  String get payOpenReading => '读取结果';

  @override
  String get payPaidHint => '汇款后勾选（与导入详情的“已付款”相同）';

  @override
  String get payMarkedPaid => '已标记为已付款';

  @override
  String get payMarkedUnpaid => '已改回未付';

  @override
  String payProofs(int n) {
    return '汇款凭证（$n件）';
  }

  @override
  String get payAddProof => '添加汇款完成画面';

  @override
  String payProofAdded(String name) {
    return '已添加 $name';
  }

  @override
  String payProofAddedPaid(String name) {
    return '已添加 $name 并标记为已付款';
  }

  @override
  String get payProofRemove => '移除';

  @override
  String get payProofRemoveTitle => '移除这条汇款凭证？';

  @override
  String payProofRemoveBody(String name) {
    return '将 $name 从列表移除（文件仍作为记录保留）。';
  }

  @override
  String get payDownload => '下载';

  @override
  String get payNoPayee => '未读取到收款账户';

  @override
  String get payPayeeFromInvoice => '从发票读取';

  @override
  String get payPayeeFromSupplier => '供应商登记的账户';

  @override
  String get payPayeeAdd => '登记收款账户';

  @override
  String get payPayeeEdit => '修改供应商收款账户';

  @override
  String payPayeeTitle(String supplier) {
    return '$supplier 的收款账户';
  }

  @override
  String get payPayeeDialogHint => '作为供应商账户登记，用于未写收款账户的发票。';

  @override
  String get payBank => '银行';

  @override
  String get payBranch => '支行';

  @override
  String get payAccountType => '类型（普通・活期）';

  @override
  String get payAccountNumber => '账号';

  @override
  String get payHolder => '户名';

  @override
  String get ordStepUpload => '上传文件';

  @override
  String get ordStepCheck => '人工核对读取内容';

  @override
  String get ordStepLibrary => '登记到商品库';

  @override
  String get ordStepAi => 'AI写入商品名・重量';

  @override
  String get ordStepStock => '验货并计入库存';

  @override
  String get ordStepPayee => '收款账户・汇款金额';

  @override
  String get ordStepPaid => '汇款（已付款）';

  @override
  String get ordStepProof => '汇款完成记录';

  @override
  String ordRows(String n) {
    return '$n行';
  }

  @override
  String ordLines(String n) {
    return '$n项';
  }

  @override
  String ordAiDetail(String named, String weighed) {
    return '商品名 $named · 重量 $weighed';
  }

  @override
  String ordAwaiting(String n) {
    return '待验货（已验 $n）';
  }

  @override
  String ordAmount(String amount) {
    return '汇款金额 ¥$amount（含税）';
  }

  @override
  String get ordAllDone => '全部完成';

  @override
  String ordNow(String step) {
    return '当前: $step';
  }

  @override
  String get ordTabProgress => '订单进度・付款';

  @override
  String get ordTabPurchaseOrders => '采购单';

  @override
  String get payTwinTitle => '同一订单可能已付款';

  @override
  String payTwinBody(int id) {
    return '导入 #$id 看起来是同一订单且已付款。请确认没有重复汇款；如果是另一张订单，可以直接标记为已付款。';
  }

  @override
  String get payTwinGo => '是另一订单，标记为已付款';

  @override
  String payTwin(int id, String day, String paid, String why) {
    return '注意: 与导入 #$id（$day・$paid）$why';
  }

  @override
  String get payTwinFile => '同一文件';

  @override
  String get payTwinLines => '同一明细（JAN・数量）';

  @override
  String get payTwinInvoice => '同一发票号・日期';

  @override
  String get payTwinHint =>
      '同样的商品也可能在不同日期或同一天再次订购。若是另一订单则无需处理；若是同一订单重复导入，请在导入记录中撤销其一。';

  @override
  String get payPayeeAi => '用AI读取收款账户';

  @override
  String payPayeeFound(String payee) {
    return '已读取收款账户: $payee';
  }

  @override
  String get payPayeeNotFound => '发票上未找到收款账户，请手动登记';

  @override
  String get payOpen => '进行中';

  @override
  String get payNoneOpen => '没有进行中的订单';

  @override
  String get ordOpen => '详情';

  @override
  String get ordClose => '收起';

  @override
  String get ordShortUpload => '上传';

  @override
  String get ordShortCheck => '核对';

  @override
  String get ordShortLibrary => '商品登记';

  @override
  String get ordShortAi => '商品名・重量';

  @override
  String get ordShortStock => '验货・库存';

  @override
  String get ordShortPayee => '收款账户';

  @override
  String get ordShortPaid => '汇款';

  @override
  String get ordShortProof => '汇款记录';

  @override
  String get sfTabImport => '导入文件';

  @override
  String get sfSeeOrder => '查看此订单的进度・付款';

  @override
  String get featImportCalendar => '日历';

  @override
  String get featImportCalendarDesc => '按日期查看导入的订单：已付款・汇款记录・已验货一目了然';

  @override
  String get calProofYes => '有汇款记录';

  @override
  String get calProofNo => '无汇款记录';

  @override
  String get calInStock => '已验货（已入库）';

  @override
  String get plStockAwaiting => '待验货';

  @override
  String get plNoneAwaiting => '没有待验货的商品';

  @override
  String get qcReceiptBadge => '收货';

  @override
  String qcReceiptWaiting(int count) {
    return '收货待验货 $count件';
  }

  @override
  String qcChecked(int count) {
    return '已验货 $count件';
  }

  @override
  String get qcNothingBody => '通过“订货”导入的文件和收货的货物会作为待验货列在这里。';

  @override
  String get featSystemReset => '系统初始化';

  @override
  String get featSystemResetDesc => '清空测试时录入的数据，从头开始（仅系统管理员）';

  @override
  String get srIntro =>
      '清空在此环境录入的导入・库存・订单等。无法恢复。用户・权限・仓库・公司信息・AI密钥・厂商目录・各项设置保持不变。编号（导入 # 等）从1重新开始。';

  @override
  String get srAlways => '必定清空';

  @override
  String get srWork => '已进行的作业';

  @override
  String srWorkDetail(String imports, String documents, String proofs,
      String orders, String stock, String moves, String files) {
    return '导入 $imports件・发票等记录 $documents件・汇款记录 $proofs件・送货/验货/订单 $orders件・库存 $stock品目・库存履历 $moves件・保存文件 $files件';
  }

  @override
  String get srChoose => '勾选后清空';

  @override
  String get srProducts => '商品库与价格台账';

  @override
  String srProductsDetail(String products, String book) {
    return '商品 $products件・价格台账 $book件（含照片・名称・货架备注等）';
  }

  @override
  String get srSuppliers => '供应商与学习到的读法';

  @override
  String srSuppliersDetail(String suppliers, String learned) {
    return '供应商 $suppliers家・学习到的标题与写法 $learned件・收款账户';
  }

  @override
  String get srLookups => 'AI查到的商品名・重量・照片';

  @override
  String srLookupsDetail(String n) {
    return '$n件（保留后再次录入相同JAN时无需重新查询）';
  }

  @override
  String get srLogs => '审计日志与AI使用记录';

  @override
  String srLogsDetail(String audit, String ai) {
    return '审计日志 $audit件・AI使用 $ai件（初始化本身会记入新的审计日志）';
  }

  @override
  String get srKept => '用户・权限・仓库・公司信息・AI密钥・厂商目录・参考资料・显示名格式等设置不会被清空。';

  @override
  String srTypeWord(String word) {
    return '请输入“$word”以确认';
  }

  @override
  String get srRun => '执行初始化';

  @override
  String get srConfirmTitle => '确定要初始化吗？';

  @override
  String get srConfirmBody => '所选数据与保存文件将被删除，无法恢复。';

  @override
  String get srDone => '已初始化';

  @override
  String srDoneDetail(
      String imports, String products, int removed, int failed) {
    return '已清空导入 $imports件・商品 $products件等，删除文件 $removed件（未能删除 $failed件）。重新加载页面后所有画面将更新。';
  }

  @override
  String get srNoPermission => '仅系统管理员可用';

  @override
  String get siScanIn => '扫描JAN后直接将该行入库';

  @override
  String get siScanCheckIn => '扫描即入库';

  @override
  String get siScanCheckInHint =>
      '开：读取的JAN行按文件数量（若已修改则按修改后的数量）直接验货入库。关：只做标记，最后统一完成验货。';

  @override
  String siScannedIn(String name, int qty, int left) {
    return '$name $qty个已入库（剩余 $left行）';
  }

  @override
  String siCameraTitle(int id) {
    return '扫描导入 #$id 入库';
  }

  @override
  String siScanAlreadyIn(String jan) {
    return '$jan 已入库';
  }

  @override
  String get dnTitle => '拍摄送货单查看';

  @override
  String get dnIntro =>
      '用相机拍摄手中的送货单，AI读取后按商品列出照片・商品名・JAN・数量。没有照片的商品照常显示。可点按行标记已看过（不保存）。';

  @override
  String get dnTake => '拍摄・选择送货单';

  @override
  String get dnTakeAnother => '拍摄・选择其他送货单';

  @override
  String get dnTakePhoto => '拍照';

  @override
  String get dnChooseFile => '选择图片・PDF';

  @override
  String get dnReading => 'AI读取中…';

  @override
  String get dnNothingRead => '未能读取商品行。请在明亮处拍下整张送货单后重试。';

  @override
  String dnSummary(int lines, int units, int seen) {
    return '$lines行・合计 $units个（已确认 $seen行）';
  }

  @override
  String get dnNoJan => '未读取到JAN';

  @override
  String get dnNotInLibrary => '未登记到商品库';

  @override
  String get dnUnits => '个';

  @override
  String get siNoteRead => '读取已验货的送货单';

  @override
  String siNoteTicked(String name, int n) {
    return '已根据 $name 勾选 $n行';
  }

  @override
  String get siNoteHint => '数量已改为送货单上的数量。未发货等未到的行请先取消勾选，再点“验货完成”。';

  @override
  String siNoteMissing(int n) {
    return '送货单上没有的行 $n行（未勾选）';
  }

  @override
  String siNoteStranger(String jan, String name) {
    return '此导入中没有的JAN: $jan $name';
  }

  @override
  String get siNoteView => '带照片查看读取的送货单';

  @override
  String get siUndo => '撤销验货・重新打开';

  @override
  String get siUndoQ => '要撤销此行的验货吗？';

  @override
  String siUndoBody(String name, int qty) {
    return '将撤销“$name”的验货。已入库的 $qty个 从库存中退回（记录为修正），此行重新变为“待验货”。';
  }

  @override
  String get siUndoGo => '撤销';

  @override
  String siUndone(String name, int qty) {
    return '已撤销“$name”的验货（已从库存退回 $qty个）';
  }

  @override
  String get siUndoBelowZero => '该商品库存已因出库・移动等减少，撤销验货会使库存变为负数。请先确认库存。';

  @override
  String siFiles(int n) {
    return '验货时的文件（$n件）';
  }

  @override
  String get siFileOpen => '查看';

  @override
  String get siFileDownload => '下载';

  @override
  String get featInspectionCalendar => '验货记录日历';

  @override
  String get featInspectionCalendarDesc => '自动记录验货日期，可按日查看谁在何时验了什么，以及验货时的送货单';

  @override
  String get icTitle => '验货记录日历';

  @override
  String get icIntro =>
      '验货的日期和时间在验货完成时自动记录。数量仅为当天验货的部分（同一导入分几天验货时按日分开）。点导入只显示当天验货的行。';

  @override
  String icMonthList(int n) {
    return '本月验货 $n件';
  }

  @override
  String icDayList(String day, int n) {
    return '$day 的验货 $n件';
  }

  @override
  String get icNone => '此期间没有验货';

  @override
  String icDayLines(int n) {
    return '$n行';
  }

  @override
  String icStamped(String when) {
    return '验货时间 $when';
  }

  @override
  String icChecked(int lines, String units, int total) {
    return '当天验货 $lines行・$units个（共$total行）';
  }

  @override
  String icNotes(int n) {
    return '验货时的送货单 $n件';
  }

  @override
  String get icAllDone => '已验货';

  @override
  String get icSomeLeft => '仍有待验货';

  @override
  String get txOpenTab => '在新标签页查看';

  @override
  String get txTabHint =>
      '这是无需下载即可查看的表格，可在上方切换“发票一览・明细・按供应商・说明”。如需保存，请使用应用中的“Excel”按钮。';

  @override
  String get siMore => '更多操作';

  @override
  String siDayOnly(String day, int lines, int units) {
    return '仅显示 $day 验货的行（$lines行・$units个）';
  }

  @override
  String get siDayShowAll => '显示全部行';

  @override
  String get featUnplannedReceipt => '计划外入货';

  @override
  String get featUnplannedReceiptDesc => '无订单、无发票送到的商品：拍摄送货单，当场登记・验货并入库';

  @override
  String get urTitle => '计划外入货';

  @override
  String get urIntro =>
      '登记并验货无订单、无发票导入而送到的商品。流程与“采购”相同：拍摄送货单（没有则扫描JAN）→ 将AI读取的内容与送货单对照确认 → 登记商品库中没有的商品 → 常规验货画面（读取的商品全部已勾选，只取消未到的，点“验货完成”）。之后在“采购”导入的发票会与这里入库的部分关联，库存不会重复增加。';

  @override
  String get urSupplier => '供应商';

  @override
  String get urSupplierHint => '从送货单读取，可手动修改';

  @override
  String get urReadNote => '拍摄・选择送货单';

  @override
  String urNoteKept(String name) {
    return '送货单 $name 将作为验货时的文件保存';
  }

  @override
  String get urScan => '扫描JAN（扫一次算1个）';

  @override
  String get urNoJanRead => '未能从送货单读取JAN，可扫描JAN添加。';

  @override
  String urLines(int all, int ticked, int units) {
    return '$all行（入库 $ticked行・$units个）';
  }

  @override
  String get urLinesHint => '未到的行请取消勾选，数量可按实物修改。';

  @override
  String urComplete(int lines, int units) {
    return '验货完成（入库 $lines行・$units个）';
  }

  @override
  String urConfirmQ(String warehouse) {
    return '入库到 $warehouse 吗？';
  }

  @override
  String urConfirmBody(int lines, int units) {
    return '$lines行・$units个作为已验货立即入库。';
  }

  @override
  String urConfirmRegister(int n) {
    return '商品库中没有的 $n件将先按送货单上的名称登记后再入库。';
  }

  @override
  String urConfirmSkip(int n) {
    return '商品库中没有的 $n件因无登记权限不入库。';
  }

  @override
  String get urConfirmInvoice => '之后在“采购”中导入的发票会自动与此处入库的部分关联，库存不会再增加。';

  @override
  String get urConfirmGo => '入库';

  @override
  String urBadCount(String jan) {
    return 'JAN $jan 的数量不正确';
  }

  @override
  String get urNothingKnown => '没有可入库的商品（全部是商品库中没有的商品）';

  @override
  String urDone(int id, int lines, int units) {
    return '已作为导入 #$id 入库 $lines行・$units个';
  }

  @override
  String get urDoneHint => '验货内容・送货单查看・撤销也可在“验货”中进行';

  @override
  String get urDoneOpen => '查看内容';

  @override
  String get urLabel => '计划外入货';

  @override
  String siCovered(int id) {
    return '已在计划外入货 #$id 入库（未增加库存）';
  }

  @override
  String siInvoiced(int id) {
    return '已与发票 导入 #$id 关联';
  }

  @override
  String get errUninspectCovered => '此行为计划外入货中已入库的部分。如需撤销，请撤销整个发票导入。';

  @override
  String get errUninspectInvoiced => '此行已与发票导入关联，请先撤销发票导入。';

  @override
  String get errUnplannedNoProducts => '商品库中没有任何商品，无法入库';

  @override
  String get errCoverUnavailable => '要关联的计划外入货已与其他发票关联或已撤销，请重新加载画面。';

  @override
  String sfUnplannedTitle(int n) {
    return '有已在计划外入货中入库的商品（$n行）';
  }

  @override
  String sfUnplannedLine(
      String jan, String name, int id, String date, int received, int billed) {
    return '$jan $name：已在计划外入货 #$id（$date）入库 $received个 ／ 本发票 $billed个';
  }

  @override
  String get sfUnplannedDiffers => '数量不一致。请取消关联后另行处理差额。';

  @override
  String get sfUnplannedTie => '作为已入库关联（不增加库存）';

  @override
  String sfConfirmCovered(int n) {
    return '其中 $n行已在计划外入货中入库，不增加库存。';
  }

  @override
  String sfCovered(int n) {
    return '已与计划外入货关联: $n行';
  }

  @override
  String get urStepInvoice => '发票';

  @override
  String urFlowNow(String step) {
    return '当前: $step';
  }

  @override
  String get urFlowAllDone => '全部完成';

  @override
  String urSent(int id) {
    return '已将导入 #$id 转入验货';
  }

  @override
  String get urTableFirst => '确认读取结果（必须）';

  @override
  String get urTableAgain => '重新打开读取结果（表）';

  @override
  String urReady(int lines, int units) {
    return '将 $lines行・$units个转入验货';
  }

  @override
  String urWillRegister(int n) {
    return '商品库中没有的 $n件将按送货单内容登记（读不到制造商时为“メーカー未確認”）';
  }

  @override
  String get urNextHint => '在接下来的验货画面中所有行都已勾选，只需取消未到的。';

  @override
  String get urNewProduct => '未登记（将登记）';

  @override
  String urNext(int n) {
    return '登记商品并进入验货（$n行）';
  }

  @override
  String urOnNote(String jan) {
    return 'JAN $jan 在送货单上，数量可在验货画面修改。';
  }

  @override
  String siCloseLeft(int n) {
    return '将未勾选的 $n行作为“未到货”关闭';
  }

  @override
  String get siCloseLeftHint => '保持关闭时，未勾选的行仍为待验货，可稍后验货。已关闭的行不入库，可从“…”重新打开。';

  @override
  String get siNotDelivered => '未到货（已关闭，未增加库存）';

  @override
  String get urColCount => '数量';

  @override
  String sfUnplannedLines(
      String jan, String name, String receipts, int received, int billed) {
    return '$jan $name：已在计划外入货 $receipts 共入库 $received个 ／ 本发票 $billed个';
  }

  @override
  String sfUnplannedOne(int id, String date, int qty) {
    return '#$id（$date）$qty个';
  }

  @override
  String get urTabRegister => '登记入货';

  @override
  String urTabWaiting(int n) {
    return '待发票（$n）';
  }

  @override
  String get urWaitingIntro =>
      '尚未与发票关联的计划外入货（从旧到新）。带明细的发票在“采购”中导入即自动关联（同一商品合计成一行、多次入货也可一起关联）。没有明细的汇总发票，请在此选择对应的入货后“登记发票”。不会有发票的（样品・免费・对方误发・退货）请“无发票完成”。';

  @override
  String get urChipWaiting => '待发票';

  @override
  String get urChipSettled => '无发票完成的';

  @override
  String get urNoneWaiting => '没有待发票的计划外入货';

  @override
  String get urNoneSettled => '没有无发票完成的入货';

  @override
  String urItemTitle(int id) {
    return '计划外入货 #$id';
  }

  @override
  String urReceivedOn(String date) {
    return '入货 $date';
  }

  @override
  String urDaysWaiting(int n) {
    return '已过 $n天';
  }

  @override
  String urPartlyInvoiced(int n) {
    return '其中 $n行已与发票关联';
  }

  @override
  String urSettledAs(String reason) {
    return '无发票：$reason';
  }

  @override
  String get urSettle => '无发票完成';

  @override
  String get urReopen => '恢复为待发票';

  @override
  String urSettleQ(int id) {
    return '要将计划外入货 #$id 无发票完成吗？';
  }

  @override
  String get urSettleBody =>
      '请选择不会有发票的原因。库存保持不变（若已退货，请先在验货画面的“…”中撤销）。之后如收到发票，可“恢复为待发票”。';

  @override
  String get urSettleNote => '备注（“其他”必填）';

  @override
  String get urSettleGo => '完成';

  @override
  String urSettled(int id) {
    return '已将计划外入货 #$id 无发票完成';
  }

  @override
  String urReopened(int id) {
    return '已将计划外入货 #$id 恢复为待发票';
  }

  @override
  String get urReasonSample => '样品';

  @override
  String get urReasonFree => '免费提供';

  @override
  String get urReasonSupplierError => '对方误发';

  @override
  String get urReasonReturned => '已退货';

  @override
  String get urReasonOther => '其他';

  @override
  String urInvoiceButton(int n) {
    return '登记所选 $n件的发票（汇总发票）';
  }

  @override
  String urInvoiceQ(int n) {
    return '将 $n件与一张发票关联吗？';
  }

  @override
  String urInvoiceBody(String ids) {
    return '将计划外入货 $ids 与接下来选择的一张发票（汇总发票）关联。发票将作为导入登记，并出现在付款・税务师用的文件中。库存不增加。';
  }

  @override
  String urInvoiceSuppliers(String names) {
    return '供应商不同：$names。请确认是否为同一张发票。';
  }

  @override
  String get urInvoicePick => '拍摄・选择发票';

  @override
  String urInvoiced(int id, int n) {
    return '发票已登记为导入 #$id，并与 $n件计划外入货关联（将出现在付款・税务师用的文件中）';
  }

  @override
  String get errInvoiceMixedWarehouses => '不同仓库的计划外入货无法用一张发票汇总，请按仓库分别登记。';

  @override
  String get errNoInvoiceNote => '选择“其他”时请填写备注';

  @override
  String payUnplannedWaiting(int n) {
    return '有 $n件计划外入货在等待发票';
  }

  @override
  String get payUnplannedWaitingHint => '可在 计划外入货 → 待发票 中查看';

  @override
  String siDoneAndClosed(int done, int closed, int open) {
    return '已验货 $done行・未到货（已关闭）$closed行・待验货 $open行';
  }

  @override
  String get siWhichClosed => '未到货';

  @override
  String get siCheckedTip => '已验货（取消勾选即撤销）';

  @override
  String get siReopenQ => '要重新打开此行吗？';

  @override
  String siReopenBody(String name) {
    return '“$name”已作为“未到货”关闭。如果已到货，重新打开后会被勾选，请确认数量后点“验货完成”。';
  }

  @override
  String get siReopenGo => '重新打开';

  @override
  String siReopened(String name) {
    return '已重新打开“$name”，请确认数量后点“验货完成”';
  }

  @override
  String get siOpenReading => '读取内容与原文件';

  @override
  String get featWarehouseMemos => '备忘';

  @override
  String get featWarehouseMemosDesc => '按仓库记录备忘，可按书写日期从日历查看，也可按内容搜索';

  @override
  String get wmTitle => '备忘';

  @override
  String get wmIntro =>
      '可按仓库留下备忘（交接・发现的事・待办等）。备忘按书写日期进入日历，点日期即可查看当天的备忘。上方搜索可不论日期按内容查找。';

  @override
  String get wmAllWarehouses => '全部仓库';

  @override
  String get wmSearch => '搜索备忘内容・文件名（回车）';

  @override
  String get wmSearchAllDays => '搜索时会查找所有日期的备忘';

  @override
  String get wmWrite => '写备忘';

  @override
  String get wmEdit => '编辑备忘';

  @override
  String get wmBody => '备忘';

  @override
  String get wmBodyHint => '例：明天上午有〇〇商事的入货，请空出B架';

  @override
  String get wmSaved => '已保存备忘';

  @override
  String get wmChanged => '已修改备忘';

  @override
  String get wmRemoveQ => '要删除此备忘吗？';

  @override
  String get wmRemove => '删除';

  @override
  String get wmRemoved => '已删除备忘';

  @override
  String wmFound(String q, int n) {
    return '包含“$q”的备忘 $n件';
  }

  @override
  String wmMonthList(int n) {
    return '本月备忘 $n件（按日期）';
  }

  @override
  String wmDayList(String day, int n) {
    return '$day 的备忘 $n件';
  }

  @override
  String get wmNone => '没有备忘';

  @override
  String get wmNoneFound => '未找到';

  @override
  String wmUpdated(String at, String by) {
    return '$at 由 $by 修改';
  }

  @override
  String get wmErrEmpty => '请输入备忘';

  @override
  String get wmErrLong => '备忘最多4000字';

  @override
  String get wmTabCalendar => '日历';

  @override
  String get wmTabBoard => '公告板';

  @override
  String get wmIntroCalendar =>
      '选择日期书写的备忘（入货预定・仓库日程・当天的兼职人数等，也可写将来的日期）。备忘列表直接显示在下方，点日期可只看当天。';

  @override
  String get wmIntroBoard => '不与日期关联的公告板（交接・共享事项等）。只保留书写时间，按新到旧排列。';

  @override
  String get wmWriteCalendar => '在日历写备忘';

  @override
  String get wmWriteBoard => '写到公告板';

  @override
  String get wmBodyHintCalendar => '例：〇〇商事 预定入货（10箱）／兼职3人';

  @override
  String get wmBodyHintBoard => '例：休息室钥匙在办公室架子上';

  @override
  String wmDate(String date) {
    return '日期：$date（点击修改）';
  }

  @override
  String get wmShowMonth => '显示本月全部备忘';

  @override
  String wmBoardList(int n) {
    return '公告板备忘 $n件（从新到旧）';
  }

  @override
  String get wmNoneBoard => '公告板没有备忘';

  @override
  String wmPostedAt(String at) {
    return '$at 发布';
  }

  @override
  String get wmAddFiles => '添加附件';

  @override
  String wmFilesAdded(int n) {
    return '已添加 $n个附件';
  }

  @override
  String wmFilesFailed(int n) {
    return '$n个文件未能添加（最大20MB）';
  }

  @override
  String get wmFileView => '在浏览器中查看';

  @override
  String get wmFileDownload => '下载';

  @override
  String wmFileSaved(String name) {
    return '已保存 $name';
  }

  @override
  String wmFileRemoveQ(String name) {
    return '要删除 $name 吗？';
  }

  @override
  String get wmErrDate => '日历备忘请选择日期';

  @override
  String get adjTabProducts => '选择商品';

  @override
  String get adjTabHistory => '调整记录';

  @override
  String get adjSearchHint => '按商品名・厂商・JAN・型号搜索';

  @override
  String get adjAllMakers => '全部厂商';

  @override
  String get adjMakerLabel => '厂商';

  @override
  String get adjInStockOnly => '仅有库存';

  @override
  String adjOnHand(int n) {
    return '库存 $n';
  }

  @override
  String get adjCurrentStock => '当前库存';

  @override
  String get adjAfterStock => '调整后';

  @override
  String adjShownCount(int shown, int total) {
    return '$shown / $total 件';
  }

  @override
  String get adjNoMatch => '没有符合条件的商品';

  @override
  String get adjNoProducts => '商品库中没有商品';

  @override
  String get adjTapHint => '点击商品即可调整其库存';

  @override
  String get adjOtherJan => '输入JAN';

  @override
  String get adjHistoryTapHint => '点击记录可再次调整该商品';

  @override
  String get adjClearFilters => '清除筛选';

  @override
  String get featOutboundFile => '导入发货明细';

  @override
  String get featOutboundFileDesc => '读取常用的发货明细（Excel・CSV），按JAN匹配并出库';

  @override
  String get featOutboundCalendar => '出库日历';

  @override
  String get featOutboundCalendarDesc => '按日查看出库记录和文件（仓库视角）';

  @override
  String get ofTitle => '导入发货明细';

  @override
  String get ofTabImport => '导入发货明细';

  @override
  String get ofTabCalendar => '出库日历';

  @override
  String get ofIntro =>
      '直接读取您常用的发货明细（品目・数量・单价一览，如明细表），Excel・CSV均可，标题语言不限。优先按JAN查找商品，没有JAN的行按型号和厂商查找。这与按箱记录内容・重量・尺寸的装箱单不同。（除Excel・CSV外，PDF・图片也由AI读取）';

  @override
  String get ofPick => '选择文件';

  @override
  String get ofPickAgain => '选择其他文件';

  @override
  String get ofReadFailed => '无法读取此文件（.xlsx / .csv）';

  @override
  String get ofSheet => '工作表';

  @override
  String ofHeaderRow(int n) {
    return '标题：第$n行';
  }

  @override
  String get ofColumns => '列的分配';

  @override
  String get ofColumnsHint =>
      'A、B、C… 是所读取Excel的列位置。“JAN=G: ジャパンコード”表示“将G列（标题：ジャパンコード）读作JAN”。已分配的列用作本系统的字段（JAN、数量、单价…），未分配的列也会作为每行的原始内容一并记录（原文件也原样保存）。如有错误请重新选择。';

  @override
  String get ofColNone => '（不使用）';

  @override
  String get ofRoleJan => 'JAN';

  @override
  String get ofRoleQuantity => '数量';

  @override
  String get ofRoleCode => '型号';

  @override
  String get ofRoleMaker => '厂商';

  @override
  String get ofRoleName => '商品名';

  @override
  String get ofRoleSupplier => '供货商';

  @override
  String get ofRoleUnitPrice => '单价（税前）';

  @override
  String get ofRoleUnitPriceTax => '单价（含税）';

  @override
  String get ofRoleListPrice => '零售价';

  @override
  String get ofRoleAmount => '合计';

  @override
  String get ofRoleTaxRate => '税率';

  @override
  String get ofRoleOrderNumber => '订单号';

  @override
  String get ofRoleArrival => '到货时间';

  @override
  String get ofRoleOrderDate => '下单时间';

  @override
  String get ofJanGuessed => 'JAN列是根据内容（8位・13位数字）找到的';

  @override
  String get ofNotUsable => '此工作表中找不到数量以及JAN或型号列。请检查列的分配或选择其他工作表。';

  @override
  String get ofShippedOn => '出库日';

  @override
  String get ofDestination => '发货目的地（可选）';

  @override
  String get ofNote => '备注（可选）';

  @override
  String get ofMatching => '正在匹配商品…';

  @override
  String get ofStOk => '可出库';

  @override
  String get ofStShort => '库存不足';

  @override
  String get ofStUnknownJan => '未登记的JAN';

  @override
  String get ofStNoJan => '无JAN';

  @override
  String get ofStSeveral => '有多个候选';

  @override
  String get ofStNoQty => '无数量';

  @override
  String get ofActShip => '出库';

  @override
  String get ofActRecord => '仅记录';

  @override
  String get ofActSkip => '排除';

  @override
  String get ofColRow => '行';

  @override
  String get ofColStatus => '状态';

  @override
  String get ofColAction => '处理';

  @override
  String get ofColProduct => '商品（商品库）';

  @override
  String get ofColStock => '库存';

  @override
  String get ofColShip => '出库数';

  @override
  String get ofColShort => '不足';

  @override
  String get ofColPriceEx => '税前';

  @override
  String get ofColPriceTax => '含税';

  @override
  String get ofColLastPrice => '上次进价';

  @override
  String get ofColWeight => '总重量';

  @override
  String get ofPickProduct => '选择商品';

  @override
  String ofPickProductTitle(int row) {
    return '为第$row行选择商品';
  }

  @override
  String get ofPickSearch => '按商品名・厂商・JAN・型号搜索';

  @override
  String get ofMatchedJan => '按JAN匹配';

  @override
  String get ofMatchedBarcode => '按其他条码匹配';

  @override
  String get ofMatchedCode => '按型号匹配';

  @override
  String get ofMatchedPicked => '手动选择';

  @override
  String ofFilterAll(int n) {
    return '全部 $n';
  }

  @override
  String ofSummary(int rows, int ship, int record, int skip) {
    return '$rows行 · 出库 $ship行 · 无法核对 $record行 · 排除 $skip行';
  }

  @override
  String ofSummaryShip(int n) {
    return '可从库存出库 $n个';
  }

  @override
  String ofSummaryShort(int n, int rows) {
    return '不足 $n个（$rows行）';
  }

  @override
  String ofSummaryAmount(String amount) {
    return '合计 $amount';
  }

  @override
  String ofSummaryWeight(String kg) {
    return '总重量 $kg kg';
  }

  @override
  String get ofPost => '出库';

  @override
  String get ofPostConfirmTitle => '按此内容出库吗？';

  @override
  String ofPostConfirmBody(int ship, int n, int record, int skip) {
    return '从库存中扣减 $ship行・$n个。无法核对的 $record行不动库存，留在明细中。排除 $skip行。';
  }

  @override
  String ofPostShortWarn(int rows, int n) {
    return '库存不足的$rows行只出库现有部分，不足的$n个记为不足。';
  }

  @override
  String ofPostDone(int n) {
    return '已出库（$n个）';
  }

  @override
  String get ofDuplicateQ => '此文件已出库。要再次出库吗？';

  @override
  String get ofDuplicateAgain => '再次出库';

  @override
  String get ofUploading => '正在保存文件…';

  @override
  String get ofHelpTitle => '无JAN的行・与库存不符的行的处理';

  @override
  String get ofHelpNoJan =>
      '没有JAN的行：按品番（和厂商）在商品库、供应商品番和价格表中查找。找不到时请用“选择商品”选择；不选择的行不从库存出库，全数计为不足（需入库）。';

  @override
  String get ofHelpUnknown =>
      '未登记的JAN：商品库中没有该商品，无法从库存出库，全数计为不足（需入库）。入库前请先登记到商品库。';

  @override
  String get ofHelpShort => '库存不足：只出库现有部分，不足数量记为不足（库存不会变为负数）。请之后通过入库或库存调整补齐。';

  @override
  String get ofHelpSeveral => '有多个候选：多个商品使用同一型号。请选择正确的商品。';

  @override
  String get ofCalEmpty => '本月没有出库';

  @override
  String get ofCalMonthAll => '显示本月全部出库';

  @override
  String ofCardLines(int lines, int n) {
    return '$lines行 · 出库 $n个';
  }

  @override
  String ofCardShort(int n) {
    return '不足 $n个';
  }

  @override
  String get ofUndone => '已撤销';

  @override
  String get ofDetailTitle => '出库详情';

  @override
  String get ofOpenFile => '打开文件';

  @override
  String get ofDownload => '下载';

  @override
  String ofFileSaved(String name) {
    return '已保存：$name';
  }

  @override
  String get ofNoFile => '未保存文件';

  @override
  String get ofUndo => '撤销出库';

  @override
  String get ofUndoQ => '要撤销此出库吗？';

  @override
  String ofUndoBody(int n) {
    return '将出库的$n个退回库存。文件和记录会保留。';
  }

  @override
  String ofUndoDone(int n) {
    return '已撤销（$n个已退回库存）';
  }

  @override
  String ofBy(String name, String at) {
    return '$name · $at';
  }

  @override
  String get ofErrDuplicate => '此文件已出库';

  @override
  String get ofErrNoLines => '没有要出库的行';

  @override
  String get ofErrUndone => '此出库已撤销';

  @override
  String get ofEmptyDay => '这一天没有出库';

  @override
  String get ppTitle => '进价走势';

  @override
  String get ppMonthlyAvg => '月平均（全部供货商）';

  @override
  String get ppOutbound => '发货清单单价';

  @override
  String get ppOthers => '其他供货商';

  @override
  String get ppEmpty => '还没有进价记录。导入文件中的单价和手动记录的进价会显示在这里。';

  @override
  String get ppRecord => '记录进价';

  @override
  String get ppBySupplier => '按供货商';

  @override
  String ppSupplierRow(String last, String day, String avg, int n) {
    return '最新 $last（$day） · 平均 $avg · $n次';
  }

  @override
  String get ppMonthly => '按月平均';

  @override
  String ppMonthRow(String avg, String min, String max, int qty) {
    return '平均 $avg（$min〜$max） · $qty个';
  }

  @override
  String get ppHistory => '记录';

  @override
  String get ppSourceReceipt => '导入';

  @override
  String get ppSourceManual => '手动记录';

  @override
  String get ppSourceOutbound => '发货清单';

  @override
  String get ppTaxNote => '金额为税前（括号内为含税）';

  @override
  String get ppNoSupplier => '无供货商';

  @override
  String get ppSupplier => '供货商';

  @override
  String get ppSupplierOther => '其他（输入名称）';

  @override
  String get ppSupplierName => '供货商名称';

  @override
  String get ppPriceEx => '单价（税前）';

  @override
  String get ppTaxRate => '税率（%）';

  @override
  String get ppQty => '数量（可选）';

  @override
  String get ppDate => '进货日';

  @override
  String get ppNote => '备注（可选）';

  @override
  String get ppSave => '记录';

  @override
  String get ppSaved => '已记录进价';

  @override
  String get ppWithdraw => '撤销此记录';

  @override
  String get ppWithdrawn => '已撤销记录';

  @override
  String get ppErrPrice => '请输入单价';

  @override
  String get ppErrSupplier => '请选择供货商或输入名称';

  @override
  String ppMore(int n) {
    return '另外 $n条';
  }

  @override
  String get plShippingSaved => '发货格式的文件也已保存';

  @override
  String get featProxyShipment => '库存外发货';

  @override
  String get featProxyShipmentDesc => '直发・代发等不经过自有库存的发货，只保留记录';

  @override
  String get prTitle => '库存外发货';

  @override
  String get prTabRecord => '记录';

  @override
  String get prTabList => '库存外发货记录';

  @override
  String get prPrincipal => '委托方（负责出货的其他公司・选填）';

  @override
  String get prAddRow => '添加行';

  @override
  String get prAddRowTitle => '添加代理发货行';

  @override
  String get prName => '商品名';

  @override
  String get prRemoveRow => '删除此行';

  @override
  String get prManual => '手动';

  @override
  String get prStInLibrary => '商品库中有';

  @override
  String get prStNotInLibrary => '商品库中没有';

  @override
  String prSummary(int rows, int record, int skip, int qty) {
    return '$rows行 · 记录 $record行 · 排除 $skip行 · 数量 $qty';
  }

  @override
  String get prPost => '记录';

  @override
  String get prPostConfirmTitle => '作为库存外发货记录吗？';

  @override
  String prPostConfirmBody(int record, int qty) {
    return '将记录$record行（数量 $qty）。库存不会变动。';
  }

  @override
  String prPostDone(int n) {
    return '已记录库存外发货（$n行）';
  }

  @override
  String get prBadge => '库存外发货';

  @override
  String get prUndo => '撤销记录';

  @override
  String get prUndoQ => '要撤销此库存外发货记录吗？';

  @override
  String get prUndoBody => '库存不会变动。记录和文件会以\"已撤销\"保留。';

  @override
  String get prUndoDone => '已撤销记录';

  @override
  String prCardLines(int lines, int n) {
    return '$lines行 · 数量 $n';
  }

  @override
  String prPrincipalLabel(String name) {
    return '委托方: $name';
  }

  @override
  String get prErrQty => '请输入数量';

  @override
  String get prErrWhat => '请输入商品名・JAN・型号中的任意一项';

  @override
  String get ofCalKindAll => '全部';

  @override
  String get ofCalKindStock => '从库存出库';

  @override
  String get ofCalKindProxy => '库存外发货';

  @override
  String get sdcSecBasic => '公司・联系人';

  @override
  String get sdcSecAddress => '地址';

  @override
  String get sdcSecContact => '联系方式';

  @override
  String get sdcSecExport => '出口信息';

  @override
  String get sdcSecNotify => '通知方（Notify Party）';

  @override
  String get sdcSecForwarder => '货代（报关行）';

  @override
  String get sdcNameEn => '公司名（英文）';

  @override
  String get sdcAddressEn => '地址（英文・发票用）';

  @override
  String get sdcPhoneMain => '电话（总机）';

  @override
  String get sdcPhoneLabel => '类别（手机・仓库等）';

  @override
  String get sdcPhoneNumber => '电话号码';

  @override
  String get sdcPhoneAdd => '添加电话';

  @override
  String get sdcPhoneRemove => '删除此号码';

  @override
  String get sdcTaxKind => '税号类别';

  @override
  String get sdcTaxKindHint => '统一社会信用代码・VAT・EORI 等';

  @override
  String get sdcTaxId => '税号';

  @override
  String get sdcPort => '目的港・机场';

  @override
  String get sdcIncoterms => '贸易条款（FOB・CIF 等）';

  @override
  String get sdcTransport => '运输方式';

  @override
  String get sdcTrSea => '海运';

  @override
  String get sdcTrAir => '空运';

  @override
  String get sdcTrCourier => '国际快递（EMS 等）';

  @override
  String get sdcTrTruck => '陆运';

  @override
  String get sdcTrOther => '其他';

  @override
  String get sdcNotifySame => '通知方与收货人（本公司）相同';

  @override
  String get sdcNotifyName => '通知方公司名';

  @override
  String get sdcNotifyAddress => '通知方地址';

  @override
  String get sdcNotifyContact => '通知方联系人';

  @override
  String get sdcNotifyPhone => '通知方电话';

  @override
  String get sdcFwdName => '货代名称';

  @override
  String get sdcFwdContact => '货代联系人';

  @override
  String get sdcFwdPhone => '货代电话';

  @override
  String get sdcFwdEmail => '货代邮箱';

  @override
  String get sdcDocuments => '所需单据备注';

  @override
  String get sdcDocumentsHint => '发票・装箱单・原产地证明 等';

  @override
  String get sdcCopy => '复制卡片内容';

  @override
  String get sdcCopied => '已复制卡片内容';

  @override
  String get sdcSearch => '按公司名・地址・电话・税号等搜索';

  @override
  String get sdcExportTag => '出口';

  @override
  String get ofPickCard => '选择收货方卡片';

  @override
  String ofCardChosen(String name) {
    return '收货方卡片：$name';
  }

  @override
  String get ofCardClear => '取消卡片';

  @override
  String get ofCardNone => '还没有收货方卡片。可在\"收货方卡片\"中创建。';

  @override
  String get ofShipTo => '收货方卡片（出库时的内容）';

  @override
  String get ofShipToChange => '重新选择卡片';

  @override
  String get ofShipToSet => '已设置收货方卡片';

  @override
  String get featOutboundHub => '发货安排';

  @override
  String get featOutboundHubDesc => '发货明细导入・库存外发货・收货方卡片・发货指示与装箱・发货建议集中在一处';

  @override
  String get obHubFile => '导入发货明细';

  @override
  String get obHubProxy => '库存外发货';

  @override
  String get obHubCalendar => '出库日历';

  @override
  String get obHubCards => '收货方卡片';

  @override
  String get obHubPacking => '发货指示・装箱';

  @override
  String get obHubProposal => '发货建议';

  @override
  String get groupShipping => '发货';

  @override
  String get woStockBanner => '在此将作业\"设为完成\"会改变库存（部件减少，套装增加）。不组套时请勿操作。';

  @override
  String get woStartQ => '开始作业吗？';

  @override
  String get woStartBody => '库存暂不变化。点击\"设为完成\"时，部件库存减少，套装库存增加。';

  @override
  String get woCompleteWarnTitle => '库存将会变化';

  @override
  String woCompleteWarnBody(String warehouse) {
    return '将按如下变更「$warehouse」的库存。之后要恢复需进行库存调整。';
  }

  @override
  String get woCompleteOut => '减少（部件）';

  @override
  String get woCompleteIn => '增加（套装）';

  @override
  String get woCompleteAck => '已确认库存将会变化';

  @override
  String get woCompleteGo => '变更库存并完成';

  @override
  String get ofModePlan => '登记为出库计划';

  @override
  String get ofModeNow => '立即出库';

  @override
  String get ofModePlanHint => '库存暂不变动。会出现在出库日历的计划日上，仓库\"确认出库\"时库存才减少。';

  @override
  String get ofPlannedOn => '计划出库日';

  @override
  String get ofPostPlan => '登记出库计划';

  @override
  String ofPlanConfirmBody(int rows, int qty, String day) {
    return '将$rows行（数量 $qty）登记为$day的出库计划。库存暂不变动。';
  }

  @override
  String ofPlanDone(String day) {
    return '已登记出库计划（$day）';
  }

  @override
  String get ofPlanned => '出库计划';

  @override
  String ofPlannedFor(String day) {
    return '计划出库 $day';
  }

  @override
  String get ofCalKindPlanned => '出库计划';

  @override
  String get ofConfirm => '已出库（扣减库存）';

  @override
  String get ofConfirmQ => '货物已实际出库了吗？';

  @override
  String ofConfirmBody(int ship, int qty) {
    return '请在货物实际离开仓库后再按。将从库存中扣减$ship行（数量 $qty），不足部分记为缺货。如果只是确定预定日期，请使用「确定出库预定日」。';
  }

  @override
  String get ofConfirmDay => '实际出库日';

  @override
  String ofConfirmDone(int n) {
    return '已记为出库（库存减少$n个）';
  }

  @override
  String get ofReschedule => '更改出库预定日';

  @override
  String ofRescheduled(String day) {
    return '出库预定日已设为 $day（尚未出库）';
  }

  @override
  String get ofPlanCancel => '取消计划';

  @override
  String get ofPlanCancelQ => '要取消此出库计划吗？';

  @override
  String get ofPlanCancelBody => '库存尚未变动。计划会以\"已撤销\"保留。';

  @override
  String get ofPlanCancelled => '已取消出库计划';

  @override
  String get ofErrNotPlanned => '这不是出库计划（已确认或已撤销）';

  @override
  String get pkReload => '重新读取';

  @override
  String get pkNoWarehouse => '请先选择仓库';

  @override
  String pkReadFailed(String e) {
    return '无法读取：$e';
  }

  @override
  String get pkNothingRead => '未找到带箱号的表（AI也无法识别列）';

  @override
  String pkAiNote(String sheets) {
    return 'AI 判断了列：$sheets';
  }

  @override
  String get pkImportHint => '原件原样保留，并另外生成易读的改进版一起保存。两者之后都能打开或下载。';

  @override
  String pkSheetRead(String sheet, int n) {
    return '工作表“$sheet”：$n箱';
  }

  @override
  String pkTotals(int boxes, int qty, String kg, String cbm) {
    return '$boxes箱 · 数量 $qty · $kg kg · $cbm m³';
  }

  @override
  String pkNoJanRows(int n) {
    return '没有JAN的行：$n（改进版中为黄色）';
  }

  @override
  String pkLearn(int n) {
    return '记为原箱及入数（$n个商品）';
  }

  @override
  String get pkLearnHint => '从只装一种商品的箱子记住入数、尺寸、重量。不会覆盖手动登记的值。';

  @override
  String get pkKeep => '保存';

  @override
  String get pkKept => '已保存装箱单（原件和改进版）';

  @override
  String pkKeptLearned(int n) {
    return '已保存装箱单，并记住了$n个商品的入数';
  }

  @override
  String get pkListsTitle => '装箱单';

  @override
  String get pkListsHint =>
      '上传个人制作的装箱单后，AI 会识别列，并自动改成易读的格式（箱号、箱型、尺寸、毛重、体积、箱子一览、按商品汇总）。原件也会保留。';

  @override
  String get pkListsEmpty => '还没有装箱单';

  @override
  String get pkUpload => '上传装箱单';

  @override
  String get pkSourceUpload => '上传';

  @override
  String get pkSourceGenerated => '生成';

  @override
  String pkForFile(String name) {
    return '出货明细：$name';
  }

  @override
  String get pkOpenImproved => '打开改进版';

  @override
  String get pkDownloadImproved => '下载改进版';

  @override
  String get pkDownloadOriginal => '下载原件';

  @override
  String get pkWithdraw => '从列表移除';

  @override
  String get pkWithdrawQ => '要将此装箱单从列表移除吗？';

  @override
  String get pkWithdrawBody => '文件不会被删除，只是不再显示在列表中。';

  @override
  String get pkWithdrawn => '已从列表移除';

  @override
  String get pkSettingsTitle => '纸箱';

  @override
  String get pkCasePacks => '厂家原箱（入数）';

  @override
  String get pkOurCartons => '自家纸箱';

  @override
  String get pkCaseHint =>
      '按商品登记原箱可装几个、箱子尺寸和装满时的重量。装箱方案中，满箱的部分直接用原箱，剩余的装入自家纸箱。上传装箱单会自动学习（“学习”）。';

  @override
  String get pkCaseSearch => '按商品名、厂家、JAN、品番搜索';

  @override
  String get pkCaseEmpty => '还没有登记';

  @override
  String get pkCaseAdd => '登记原箱';

  @override
  String get pkCaseSaved => '已登记原箱';

  @override
  String get pkCaseRetired => '已取消原箱登记';

  @override
  String get pkCaseRetire => '取消登记';

  @override
  String pkLearned(int n) {
    return '学习 ×$n';
  }

  @override
  String pkCaseLearnedHint(int n) {
    return '这是从装箱单学习了$n次的值。保存后会成为手动登记的值。';
  }

  @override
  String pkCaseQty(int n) {
    return '入数 $n';
  }

  @override
  String get pkCaseQtyLabel => '入数（每箱个数）';

  @override
  String get pkLength => '长 cm';

  @override
  String get pkWidth => '宽 cm';

  @override
  String get pkHeight => '高 cm';

  @override
  String get pkCaseKg => '满箱重量 kg';

  @override
  String pkDemandTotal(int rows, int qty) {
    return '$rows行 · 数量 $qty';
  }

  @override
  String pkChecked(int done, int all) {
    return '已核对 $done / $all 箱';
  }

  @override
  String get pkNoBoxes => '还没有装箱方案。点“生成装箱方案”会按原箱入数和自家纸箱（重量、体积上限）自动生成。';

  @override
  String get pkPlan => '生成装箱方案';

  @override
  String get pkReplan => '重新生成装箱方案';

  @override
  String get pkReplanQ => '要重新生成装箱方案吗？';

  @override
  String get pkReplanBody => '现有的箱子（包括已核对的）会被移除，换成新方案。';

  @override
  String pkPlanned(int n) {
    return '已生成$n箱的装箱方案';
  }

  @override
  String get pkLabels => '打印标签';

  @override
  String get pkLabel => '此箱标签';

  @override
  String get pkMakeList => '生成装箱单';

  @override
  String pkListMade(String name) {
    return '已生成装箱单：$name';
  }

  @override
  String get pkDiffNone => '与出货明细数量一致';

  @override
  String pkDiffSome(int n) {
    return '与出货明细不一致的商品：$n';
  }

  @override
  String pkDiffRow(String name, int asked, int packed) {
    return '$name：明细 $asked / 箱 $packed';
  }

  @override
  String get pkScan => '扫描JAN';

  @override
  String pkScanHint(String box) {
    return '正在装的箱：$box（点箱子切换）';
  }

  @override
  String pkScanNotHere(String jan) {
    return 'JAN $jan 不在任何箱子里';
  }

  @override
  String pkScanOtherBox(String box) {
    return '这是 $box 的商品';
  }

  @override
  String pkEst(String kg) {
    return '计算 $kg kg';
  }

  @override
  String get pkBoxDone => '核对';

  @override
  String get pkCartonPick => '选择箱子';

  @override
  String get pkOwnCase => '厂家原箱';

  @override
  String get pkWeighed => '实测重量';

  @override
  String pkOff(int pct) {
    return '与计算值相差$pct%';
  }

  @override
  String get pkQuantity => '数量';

  @override
  String get obHubPackingLists => '装箱单';

  @override
  String get obHubBoxes => '纸箱';

  @override
  String get ofPacking => '装箱・装箱单';

  @override
  String pkDetailRead(String sheet, int n) {
    return '明细工作表“$sheet”：$n行（也放入改进版的明细表并核对数量）';
  }

  @override
  String get featMenuVisibility => '显示设置';

  @override
  String get featMenuVisibilityDesc => '按系统管理员、负责人、一般用户设置可见的菜单和金额';

  @override
  String get tierAdmin => '系统管理员';

  @override
  String get tierManager => '负责人';

  @override
  String get tierUser => '一般用户';

  @override
  String userMgmtTier(String tier) {
    return '类别：$tier';
  }

  @override
  String get mvSaved => '已保存显示设置';

  @override
  String get mvDefaults => '恢复推荐设置';

  @override
  String get mvHint => '只有勾选的菜单会显示给该类用户。系统管理员始终可以看到全部。显示与否不改变权限，能否使用仍由角色决定。';

  @override
  String get mvTierAdmin => '系统管理员：系统管理员・公司管理员角色（全部可见，可修改本设置）';

  @override
  String get mvTierManager => '负责人：仓库负责人、库存管理、采购、销售';

  @override
  String get mvTierUser => '一般用户：其他（现场人员、收货、检品、上架、拣货、装箱、发货、查看）— 默认仅现场作业';

  @override
  String get mvContent => '内容';

  @override
  String get mvPrices => '进价・金额';

  @override
  String get mvPricesHint => '商品详情的进价，出库日历・出库详情的单价和金额';

  @override
  String get umAdd => '添加用户';

  @override
  String get umAddHint => '每行一人：邮箱和类别（一般用户・负责人・系统管理员）。可直接从表格粘贴。没有类别的行视为一般用户。';

  @override
  String get umAddRoles =>
      '一般用户＝现场人员（收货、检品、上架、拣货、装箱、发货、库存调整）；负责人＝仓库负责人等；系统管理员＝全部功能和设置。分配全部仓库（之后可更改）。';

  @override
  String umAddN(int n) {
    return '添加$n人';
  }

  @override
  String get umResultsTitle => '添加结果';

  @override
  String get umCreated => '已创建';

  @override
  String get umExisting => '已存在（已加角色）';

  @override
  String get umResetDone => '已修改';

  @override
  String umFailed(String e) {
    return '失败：$e';
  }

  @override
  String get umPasswordOnce => '临时密码只在此画面显示。关闭前请复制并交给本人。';

  @override
  String get umAfterHint => '本人用邮箱和临时密码登录，然后可从左下角的人形图标修改密码。不会发送邮件。';

  @override
  String get umCopy => '全部复制';

  @override
  String get umCopied => '已复制（邮箱、类别、临时密码）';

  @override
  String get umClose => '关闭';

  @override
  String get umReset => '修改密码（系统管理员）';

  @override
  String umResetQ(String email) {
    return '要重新发放 $email 的密码吗？';
  }

  @override
  String get umResetBody => '保存后当前密码将失效。新密码会在下一个画面再次显示，可复制。';

  @override
  String get pwChange => '修改密码';

  @override
  String get pwNew => '新密码';

  @override
  String get pwAgain => '再输入一次';

  @override
  String get pwRule => '8个字符以上';

  @override
  String get pwTooShort => '请输入8个字符以上';

  @override
  String get pwMismatch => '两次输入不一致';

  @override
  String get pwChanged => '已修改密码';

  @override
  String umSetTitle(String email) {
    return '$email 的密码';
  }

  @override
  String get umSetHint => '为安全起见，当前密码以无法还原的形式保存，系统管理员也无法查看。请设定新密码覆盖。';

  @override
  String get umSetOwn => '自己设定';

  @override
  String get umSetAuto => '自动生成';

  @override
  String get umSetAutoHint => '生成12位临时密码（不含易混淆字符）。';

  @override
  String get umSetShow => '显示';

  @override
  String get umSetHide => '隐藏';

  @override
  String get umSetSave => '设为此密码';

  @override
  String get shUnplanned => '计划外入库';

  @override
  String shNoInvoice(String reason) {
    return '无发票：$reason';
  }

  @override
  String get shInvoiced => '已有发票';

  @override
  String get shWaitingInvoice => '等待发票';

  @override
  String get tbSource => '出库仓库';

  @override
  String get tbDestination => '入库仓库';

  @override
  String get tbSwap => '互换';

  @override
  String get tbHint => '将商品从左侧（出库仓库的库存）拖到右侧，或按“→”即加入移动。也可读取文件（JAN或品番及数量）一次加入。';

  @override
  String get tbSearch => '按商品名、厂家、JAN、品番搜索';

  @override
  String get tbSourceEmpty => '该仓库没有库存商品';

  @override
  String tbOnHand(int n) {
    return '库存 $n';
  }

  @override
  String get tbMoveThis => '加入移动';

  @override
  String get tbDropHere => '把商品拖到这里';

  @override
  String tbSourcePanel(String name) {
    return '出库：$name（库存）';
  }

  @override
  String tbDestinationPanel(String name, int lines, int qty) {
    return '入库：移往 $name 的商品 $lines种・$qty个';
  }

  @override
  String get tbFile => '从文件读取';

  @override
  String tbFileFailed(String e) {
    return '无法读取文件：$e';
  }

  @override
  String get tbFileEmpty => '未找到含JAN（或品番）和数量的行';

  @override
  String tbFileRead(int n) {
    return '已从文件加入$n行';
  }

  @override
  String tbFileReadMissing(int n, int missing, String list) {
    return '已加入$n行。找不到商品的行：$missing（$list）';
  }

  @override
  String tbOver(int n) {
    return '超过库存 $n';
  }

  @override
  String get tbRemove => '移除';

  @override
  String get tlAll => '全部';

  @override
  String get tlOpen => '准备中';

  @override
  String get tlInTransit => '运输中・入库中';

  @override
  String get tlDone => '完成';

  @override
  String get tlClosed => '取消・驳回';

  @override
  String get tlSearch => '按移动编号、仓库、备注搜索';

  @override
  String get tlNone => '没有符合的移动';

  @override
  String tlOutgoing(String name) {
    return '从 $name 发出（出库）';
  }

  @override
  String tlIncoming(String name) {
    return '进入 $name（入库）';
  }

  @override
  String get ofUndecided => '未定';

  @override
  String get ofBackToUndecided => '改回未定';

  @override
  String get ofMadeUndecided => '已将出库计划日改为未定';

  @override
  String get ofSetDay => '确定出库预定日';

  @override
  String ofUndecidedTitle(int n) {
    return '出库日未定 $n件';
  }

  @override
  String get ofUndecidedHint =>
      '尚未确定出库预定日的出货明细。点击一行即可打开并编辑（内容・仓库・收货方等）。日期确定后用「确定出库预定日」即显示在日历上。';

  @override
  String ofUndecidedMore(int n) {
    return '另外 $n件';
  }

  @override
  String get obHelpFile =>
      '导入销售发来的出货明细（Excel），与库存商品核对后登记为出库计划（或立即出库）。日常出货从这里开始。';

  @override
  String get obHelpProxy => '直送・代发货的记录。不动仓库库存，只记录受谁委托发了什么。';

  @override
  String get obHelpCards => '把收货方的公司名、地址、电话、税号、港口等出口资料做成卡片保存，登记出货明细时选择。';

  @override
  String get obHelpPacking => '把订单装箱发货（出货指示）。记录每箱内容和重量，打印标签。';

  @override
  String get obHelpPackingLists => '装箱单的保存处。上传自己做的装箱单后AI会改成易读格式，原件和改进版都保留。';

  @override
  String get obHelpBoxes => '登记自有纸箱（S/M/L等）的尺寸・空箱重量・承重。用于装箱方案和总重量估算。';

  @override
  String get obHelpProposal => '根据库存生成出货方案（哪些商品能发多少）。';

  @override
  String get sfHelpImport => '读取供应商的发票・送货单（Excel・PDF・照片），登记到商品和库存。';

  @override
  String get sfHelpOrders => '查看每个采购的进度（入库・检品・付款・凭证）。';

  @override
  String get urHelpRegister => '没有采购单或发票就到货的商品，从送货单照片登记，当场检品入库。';

  @override
  String get urHelpWaiting => '计划外入库中尚未关联发票的。不会有发票的（样品等）选“无发票完成”。';

  @override
  String get wmHelpCalendar => '按日期的备忘，可在日历上回看。';

  @override
  String get wmHelpBoard => '公告板，张贴需要大家知道的事。';

  @override
  String get adjHelpProducts => '选择商品增减库存（附原因：破损・遗失・找到等）。';

  @override
  String get adjHelpHistory => '以往的库存调整记录（时间・人员・数量・原因）。';

  @override
  String get ofCurrencyJudging => 'AI正在确认单价的币种（日元・人民币）…';

  @override
  String ofCurrencyFound(int cny, int all) {
    return '判断为人民币的行：$cny / $all';
  }

  @override
  String ofCurrencyUnsure(int n) {
    return '把握较低的行：$n';
  }

  @override
  String get ofFxLabel => '1元 =';

  @override
  String get ofCurrencyAllJpy => '全部日元';

  @override
  String get ofCurrencyAllCny => '全部人民币';

  @override
  String get ofCurrencyTapHint => '点单价可切换日元⇄人民币。币种逐行记录，之后计算损益时统一换算。';

  @override
  String ofFxShown(String rate) {
    return '1元 = $rate日元';
  }

  @override
  String ofSummaryNeed(int n, int rows) {
    return '不足（需要入库）$n个（$rows行）';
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
  String get ofProposalOpen => '打开入库建议';

  @override
  String get ofProposalDownload => '入库建议（Excel）';

  @override
  String get ofIncludeAll => '全部勾选／全部取消当前显示的行';

  @override
  String get ofTableDownload => '将此表保存为Excel';

  @override
  String get ofTableDownloadHelp =>
      '在读取的明细上加上核对结果（对象・状态・处理・库存・出库数・不足）和公式（合计・总重量）的改进版。手动输入的行也一并包含。';

  @override
  String get ofImprovedSuffix => '已核对';

  @override
  String sfPbNoJanRow(int row, String detail) {
    return '第$row行：没有JAN（$detail）';
  }

  @override
  String get sfLeftOutOpen => '与原文件并排查看・修改';

  @override
  String get sfLeftOutHint =>
      '未导入的行在原文件中仍原样保留。用“与原文件并排查看・修改”与原表并排，补上JAN或数量即可导入。';

  @override
  String sfDetailCode(String v) {
    return '品番 $v';
  }

  @override
  String sfDetailQty(String v) {
    return '数量 $v';
  }

  @override
  String get sfMarkedOriginal => '标出未读取部分的文件';

  @override
  String get sfMarkedHelp =>
      '在原文件上标出未能读取的行：Excel・CSV将该行涂红并在右端写明原因；PDF用红框圈出（虚线为AI推定的位置）。';

  @override
  String get sfMarkedHeading => '未导入的原因';

  @override
  String sfMarkedSaved(String name) {
    return '已保存 $name（未读取的行已涂红，右端写明原因）';
  }

  @override
  String sfMarkedPdfDone(int marked, int missing) {
    return '已用红框圈出 $marked 行。无法定位的行：$missing';
  }

  @override
  String get sfMarking => '正在标记…';

  @override
  String get sfMarkedSuffix => '未读取的行';

  @override
  String get ofOriginal => '读取的文件';

  @override
  String get ofOriginalHide => '隐藏原文件';

  @override
  String get ofOriginalShow => '并排显示原文件';

  @override
  String ofOriginalLegend(int n) {
    return '红色行：无法与商品库核对的行（$n）';
  }

  @override
  String get ofUndecidedBannerTitle => '出库预定日尚未确定（未定）';

  @override
  String get ofUndecidedBannerBody =>
      '确定预定日后会显示在出库日历上，库存不会变动。实际出库后请按「已出库（扣减库存）」。';

  @override
  String get ofUndecidedConfirmNote => '出库预定日仍未定。请在下方选择实际出库日（默认为今天）。';

  @override
  String get ofUndecidedButtonHint => '出库日期尚未确定。点按可设置（之后也可设置）。';

  @override
  String get ofStockZeroHint => '商品库中没有该商品，没有库存，数量全部计为不足（需入库）。';

  @override
  String get ofColCanShip => '可从库存出库';

  @override
  String get ofPickWarehouse => '出库仓库';

  @override
  String get ofPickWarehouseHint => '请选择';

  @override
  String get ofNeedsWarehouseBody =>
      '请选择出库仓库。选择后将与该仓库的商品库和库存核对，并可登记出库计划（因右上角为“全部仓库”）。';

  @override
  String ofCurrencyButton(String what) {
    return '价格货币：$what';
  }

  @override
  String get ofCurrencyAllUsd => '全部美元';

  @override
  String get ofCurrencyRowHint => '只改一行时，点按表中的单价即可切换 円⇄元。';

  @override
  String get ofCurrencyCellHint => '点按切换 円⇄元';

  @override
  String get ofCurrencyTitle => '价格货币';

  @override
  String get ofCurrencyAllRows => '所有行设为';

  @override
  String get ofCurrencyDone => '确定';

  @override
  String get ofFxHint => '输入汇率后，表中单价和合计下方会显示另一种货币的金额（≈）。';

  @override
  String ofWarehouseFrom(String name) {
    return '出库仓库：$name';
  }

  @override
  String get ofWarehouseChange => '更改仓库';

  @override
  String get ofWarehouseChangeQ => '选择出库仓库';

  @override
  String get ofWarehouseChangeBody => '库存尚未变动，更改仓库不会移动库存。确认出库时，从这里选择的仓库出库。';

  @override
  String ofWarehouseChanged(String name) {
    return '出库仓库已改为「$name」';
  }

  @override
  String get ofWarehouseFixed => '已出库，无法更改仓库。如需更改，请先撤销出库再重新登记。';

  @override
  String get pkEstTitle => '总重量估算（用于海运・空运）';

  @override
  String get pkEstHint => '商品重量 × 数量，加上纸箱和包装材料的重量。实际装箱单在包装完成后以文件形式添加。';

  @override
  String get pkEstProducts => '商品重量';

  @override
  String pkEstUnknown(int n, int qty) {
    return '没有重量的行：$n（数量 $qty）。在商品库中填入重量后会计入。';
  }

  @override
  String get pkEstCartonCount => '纸箱数量';

  @override
  String get pkEstCartonKg => '每个空箱重量';

  @override
  String get pkEstMaterialKg => '包装材料（合计）';

  @override
  String pkEstCartons(String n, String kg) {
    return '纸箱 $n箱 × $kg kg';
  }

  @override
  String get pkEstMaterial => '包装材料';

  @override
  String get pkEstTotal => '总重量（估算）';

  @override
  String get pkEstUndecided => '未定';

  @override
  String get pkEstSave => '保存估算';

  @override
  String get pkEstSaved => '已保存总重量估算';

  @override
  String get pkEstClear => '恢复为未定';

  @override
  String get pkEstSuggest => '估算箱数';

  @override
  String pkEstSuggested(int n) {
    return '估计：$n箱（根据原箱入数和纸箱尺寸・重量上限）';
  }

  @override
  String get pkEstUnsaved => '有未保存的更改';

  @override
  String get pkBoxesTitle => '装箱（现场确认・可选）';

  @override
  String get pkBoxesUndecided =>
      '装箱：未定。包装完成后请以文件形式添加实际装箱单。仅在需要现场逐箱确认时使用「生成装箱方案」。';

  @override
  String get pkBoxesClear => '撤下装箱方案（恢复未定）';

  @override
  String get pkBoxesClearQ => '撤下装箱方案？';

  @override
  String pkBoxesClearBody(int n) {
    return '撤下$n箱的方案，装箱恢复为未定。总重量估算保留。';
  }

  @override
  String get pkBoxesCleared => '装箱已恢复为未定';

  @override
  String ofEstTotal(String kg) {
    return '总重量估算 $kg kg';
  }

  @override
  String get obHubUndecided => '出库日未定';

  @override
  String get obHelpUndecided => '尚未确定出库日的出货明细・库外出货一览。可打开修改仓库、收货方、总重量估算，或填入日期。';

  @override
  String ofUdTitle(int n) {
    return '出库日未定的出库 $n件';
  }

  @override
  String get ofUdEmpty => '没有出库日未定的出库';

  @override
  String get ofUdAllWarehouses => '所有仓库';

  @override
  String get ofUdKindAll => '全部';

  @override
  String get ofUdKindStock => '出货明细';

  @override
  String get ofUdOpen => '打开编辑';

  @override
  String ofUdCreated(String name, String at) {
    return '$name・$at 登记';
  }

  @override
  String get ofPackingWeight => '包装・总重量';

  @override
  String get ofUdPacking => '总重量';

  @override
  String get ofConfirmCheck => '已确认货物离开仓库';

  @override
  String ofConfirmEarly(String day) {
    return '早于出库预定日（$day）。仅在确实提前出库时记录。';
  }

  @override
  String get ofStatusPlanned => '尚未离开仓库';

  @override
  String ofStatusShipped(String day, String name, String at) {
    return '已出库 $day（$name 于 $at 记录）';
  }

  @override
  String get ofErrShipDayFuture => '不能用未来日期记为已出库，请选择实际出库日。';

  @override
  String ofKeptHint(int onHand, int kept) {
    return '库存 $onHand 中有 $kept 已被已登记的出库预定或订单保留（占用）。显示的是剩余数量。';
  }

  @override
  String ofKeptShort(int kept) {
    return '保留 $kept';
  }

  @override
  String ofAutoReady(String day) {
    return '库存齐全。预定日（$day）的次日会自动记为已出库并扣减库存。在此之前这些数量被保留。';
  }

  @override
  String get ofAutoUndecided => '出库预定日确定之前不会自动出库。这些数量已被保留。';

  @override
  String ofShortTitle(int n, int qty) {
    return '有 $n 个商品库存不足（缺 $qty）。备齐之前不会自动出库。';
  }

  @override
  String ofShortHeld(String day) {
    return '已过预定日（$day），但因库存不足未记为出库。请等待到货或更改出库预定日。';
  }

  @override
  String ofShortRow(String name, int needed, int onHand, int kept, int short) {
    return '$name：需要 $needed ／ 库存 $onHand（之前的预定保留 $kept）／ 缺 $short';
  }

  @override
  String ofConfirmShortNote(int qty) {
    return '有商品库存不足（缺 $qty）。现在记录的话，不足部分将记为缺货。';
  }

  @override
  String ofStatusAutoShipped(String day, String at) {
    return '已出库 $day（预定日次日自动记录 $at）';
  }

  @override
  String get ofBackToPlan => '恢复为出库预定（实际未出库）';

  @override
  String get ofBackToPlanQ => '恢复为出库预定？';

  @override
  String get ofBackToPlanBody => '用于实际尚未出库的情况。恢复已扣减的库存，恢复为出库预定（预定日未定），并重新保留。';

  @override
  String ofBackToPlanDone(int n) {
    return '已恢复为出库预定（$n个已退回库存）';
  }

  @override
  String get ofErrNotShipped => '此出库尚未出库';

  @override
  String get ofOverdueBadge => '需确认';

  @override
  String get ofOverdueHint => '已过预定日仍未出库（库存不足等）';

  @override
  String get obHubShipments => '出库';

  @override
  String get obHelpShipments =>
      '出库一览。在日历中选择月份和日期，可按已出库・出库预定（有日期）・出库预定日未定筛选。点击一行即可打开，修改内容・仓库・收货方・总重量估算或确定日期。';

  @override
  String get shStateShipped => '已出库';

  @override
  String get shStatePlanned => '出库预定（有日期）';

  @override
  String get shStateUndecided => '出库预定日未定';

  @override
  String get shStateUndone => '已撤销';

  @override
  String get shKindAll => '出货明细・库外出货';

  @override
  String shUndecidedHeading(int n) {
    return '出库预定日未定（无日期）$n件';
  }

  @override
  String shMonthHeading(String when, int n) {
    return '$when 的出库 $n件';
  }

  @override
  String get shEmpty => '没有符合条件的出库';

  @override
  String get ofReplaceTitle => '用文件替换';

  @override
  String get ofReplaceIntro =>
      '读取新的出货明细文件，替换当前出库预定的内容。替换前会确认差异（新增・移除・数量变化的商品）。';

  @override
  String ofReplaceBanner(String name, int rows, int qty) {
    return '要替换的出库预定：$name（目前 $rows行・数量 $qty）。收货方卡片・仓库・日期・总重量设置保持不变。';
  }

  @override
  String get ofReplaceDo => '用此内容替换';

  @override
  String get ofReplaceQ => '替换出货内容？';

  @override
  String ofReplaceSummary(int added, int removed, int changed) {
    return '新增 $added种・移除 $removed种・数量变化 $changed种';
  }

  @override
  String get ofReplaceAdded => '新增的商品';

  @override
  String get ofReplaceRemoved => '移除的商品';

  @override
  String get ofReplaceChanged => '数量变化的商品';

  @override
  String get ofReplaceKeeps =>
      '之前的内容会作为记录保留。保留（占用）和缺货会按新内容重新计算。总重量中的商品重量自动更新。纸箱数量・包装材料请在「包装・总重量」中重新确认。';

  @override
  String get ofReplaced => '出货内容已替换';

  @override
  String get ofEditLines => '修改内容';

  @override
  String get ofEditLinesDone => '完成修改';

  @override
  String get ofEditHint =>
      '修改会立即保存。取消「出货」勾选后，该行既不出货也不保留（行仍在，可恢复）。点击数量即可修改。总重量中的商品重量自动更新；纸箱数量・包装材料请在「包装・总重量」中重新确认。';

  @override
  String get ofLineShip => '出货';

  @override
  String get ofAddLine => '添加商品';

  @override
  String get ofAddLineTitle => '选择要添加的商品';

  @override
  String ofAddLineQty(String name) {
    return '$name 的数量';
  }

  @override
  String get ofLineEdited => '出货内容已修改';

  @override
  String ofLineQtyTitle(int row) {
    return '第 $row 行的数量';
  }

  @override
  String get ofCurrencyEdit => '币种・汇率';

  @override
  String get ofCurrencyEditTitle => '价格币种和汇率';

  @override
  String get ofCurrencyEditAll => '所有行改为此币种';

  @override
  String get ofCurrencyEditKeep => '各行币种保持不变';

  @override
  String get ofCurrencyEditRowHint =>
      '如需逐行修改，请打开「修改内容」，点击价格即可在 円 → 元 → 美元 之间切换。';

  @override
  String get ofCurrencySaved => '已保存币种和汇率';

  @override
  String get ofErrNotEditable => '此出库已出库或已撤销，无法修改内容。如需修改，请先「恢复为出库预定」。';

  @override
  String get obChooseFirst => '请先勾选商品';

  @override
  String get obCreateQ => '登记为出库预定？';

  @override
  String obCreateBody(int n, int qty, String day) {
    return '将 $n 种・合计 $qty 个，以出库预定日「$day」登记。库存会被保留，实际出库时用「已出库」扣减。';
  }

  @override
  String obOverWarn(int n) {
    return '有 $n 种商品超过可出数（将显示为缺货）';
  }

  @override
  String obProposalName(String when) {
    return '出货提案 $when';
  }

  @override
  String obCreatedPlan(int n) {
    return '已将 $n 种登记为出库预定';
  }

  @override
  String get obCreatedPlanTitle => '已登记为出库预定';

  @override
  String get obCreatedPlanBody =>
      '会显示在 出货安排 › 出库 和出库日历中。打开后可修改内容・选择收货方卡片・包装和总重量・确定出库预定日。';

  @override
  String get obOpenPlan => '打开出库预定';

  @override
  String obProposeChosen(int n) {
    return '填入所选 $n 种';
  }

  @override
  String get obFillFree => '全部可出数';

  @override
  String get obChooseHint => '仅填入已勾选的商品。手动输入数量的商品会自动勾选。';

  @override
  String get obMakerAll => '所有厂商';

  @override
  String get obOnlyStock => '仅有库存';

  @override
  String obOnlySelected(int n) {
    return '仅已选（$n）';
  }

  @override
  String obCheckAllHint(int n) {
    return '全选／取消显示中的 $n 种（按住Shift勾选可范围选择）';
  }

  @override
  String get obNoProducts => '商品库中没有商品';

  @override
  String obStockKeepLine(int onHand, int kept, int free) {
    return '库存 $onHand・保留 $kept・可出数 $free';
  }

  @override
  String get wlIntro =>
      '整理下游（终端客户）的到货希望或今后的计划。每个清单填写委托方和希望时间，读取终端客户的文件，或从商品库勾选商品并决定数量。进行中的清单会在「汇总」中按商品合计，并与库存・保留对比显示缺口。';

  @override
  String get wlTabLists => '清单';

  @override
  String get wlTabSummary => '汇总';

  @override
  String wlShowClosed(int n) {
    return '显示已完成（$n）';
  }

  @override
  String get wlNoCustomer => '（无委托方）';

  @override
  String get wlWantedNone => '希望时间未定';

  @override
  String get wlWantedBy => '希望时间（点击设置）';

  @override
  String wlWantedByIs(String date) {
    return '希望时间 $date';
  }

  @override
  String get wlClosedBadge => '已完成';

  @override
  String get wlCustomer => '委托方（终端客户）';

  @override
  String get wlCustomerHint => '输入名称或从收货方卡片选择';

  @override
  String get wlCustomerCard => '从收货方卡片选择';

  @override
  String get wlClose => '标记完成';

  @override
  String get wlReopen => '恢复进行中';

  @override
  String get wlClosed => '已完成（从汇总中移除）';

  @override
  String get wlReopened => '已恢复进行中';

  @override
  String get wlSummaryIntro =>
      '按商品合计进行中的清单，并与库存・保留（出库预定等）对比显示缺口。点击商品可查看哪个委托方希望在何时前要多少。';

  @override
  String wlShortOnly(int n) {
    return '仅缺货（$n）';
  }

  @override
  String wlSummaryTotals(int items, int qty, int short) {
    return '$items种・希望合计 $qty个・缺货 $short种';
  }

  @override
  String get wlSummaryEmpty => '没有进行中的到货希望';

  @override
  String wlWanted(int n) {
    return '希望 $n';
  }

  @override
  String wlShort(int n) {
    return '缺 $n';
  }

  @override
  String get wlEnough => '库存足够';

  @override
  String wlCustomers(int n) {
    return '委托方 $n个';
  }

  @override
  String wlFirstWanted(String date) {
    return '最早希望 $date';
  }

  @override
  String get wlTabFile => '从文件读取';

  @override
  String get wlTabLibrary => '从商品库选择';

  @override
  String get wlFileIntro =>
      '直接读取终端客户发来的到货希望文件（Excel・CSV・PDF・图片）。PDF・图片由AI读取。按JAN・品号与商品库对照，勾选的行进入此清单。商品库中没有的商品也作为手动输入的商品加入。原文件和读取结果（Excel）与清单一起保存。此清单仅记录希望，不改变商品库的库存数量。';

  @override
  String get wlStFound => '商品库中有';

  @override
  String get wlStNew => '未登记（手动加入）';

  @override
  String get wlStSeveral => '多个候选';

  @override
  String get wlStNoQty => '无数量';

  @override
  String wlFilterFound(int n) {
    return '商品库中有 $n';
  }

  @override
  String wlFilterNew(int n) {
    return '未登记 $n';
  }

  @override
  String wlFilterSeveral(int n) {
    return '需选择 $n';
  }

  @override
  String get wlMatchedCode => '按品号对照';

  @override
  String get wlMatchedPicked => '手动选择的商品';

  @override
  String wlFileSummary(int rows, int items, int units, int fresh) {
    return '读取 $rows 行 · 进入清单 $items 种・$units 个（其中未登记 $fresh 种）';
  }

  @override
  String wlOriginalLegend(int n) {
    return '红色行：不进入清单的行（$n）';
  }

  @override
  String wlSavedFile(String name) {
    return '已读取的文件: $name';
  }

  @override
  String get wlSavedFileView => '查看原文件';

  @override
  String get wlSavedFileDownload => '下载';

  @override
  String get wlColWish => '希望数';

  @override
  String wlFileNotKept(String why) {
    return '文件未能保存: $why';
  }

  @override
  String wlFileBadge(String name) {
    return '文件: $name';
  }

  @override
  String get menuMore => '其他';

  @override
  String get obModeFreePct => '可出数量的◯%';

  @override
  String get obModeStockPct => '库存的◯%';

  @override
  String get obModeFixed => '统一◯个';

  @override
  String get obModeAllFree => '全部可出数量';

  @override
  String get obModeFreePctHint => '相对于可出数量（库存 − 保留）的比例。';

  @override
  String get obModeStockPctHint => '相对于库存的比例。不超过可出数量。';

  @override
  String get obModeFixedHint => '为所选商品填入相同数量（可出数量较少的商品以其数量为上限）。适合小批量出货。';

  @override
  String get obModeAllFreeHint => '直接填入全部可出数量。';

  @override
  String get obBulkQty => '个数';

  @override
  String get obInclude => '加入出库清单';

  @override
  String get obExclude => '从出库清单移除';

  @override
  String get obOnlyInList => '仅显示出库清单中的商品';

  @override
  String obBulkApplied(int n, int units) {
    return '已将 $n 种加入出库清单（合计 $units 个）。数量可修改。';
  }

  @override
  String get rnTitle => '备忘・附件';

  @override
  String get rnHint => '写备忘（电话内容、条件、注意事项等）';

  @override
  String get rnAttach => '添加附件';

  @override
  String get rnAdd => '添加备忘';

  @override
  String get rnEmpty => '暂无备忘';

  @override
  String get rnEdit => '修改';

  @override
  String get rnRemove => '移除备忘';

  @override
  String get rnRemoveQ => '要移除此备忘吗？（附件也会从列表中移除）';

  @override
  String get rnAddFile => '添加文件';

  @override
  String rnFileRemoveQ(String name) {
    return '要移除 $name 吗？';
  }

  @override
  String rnPending(int n) {
    return '待添加文件 $n 个';
  }

  @override
  String get rnSaved => '备忘已保存';

  @override
  String get rnNeedText => '请填写备忘或选择文件';

  @override
  String get rnNotSavedYet => '保存后即可添加备忘和文件';

  @override
  String wlTabNotes(int n) {
    return '备忘（$n）';
  }

  @override
  String wlNotesBadge(int n) {
    return '备忘 $n';
  }

  @override
  String get osTitle => '海外虚拟库存';

  @override
  String get osIntro =>
      '按出货目的地卡汇总：本公司的出货记录，以及目的地（合作方・分店等下游）告知的最新库存数。出库时选择出货目的地卡，在出库完成时会记录到该目的地。推定库存＝最新报告数＋报告后出货数。与自有库存分开管理，自有库存不变。';

  @override
  String get osTabSites => '按目的地';

  @override
  String get osTabOverview => '全部目的地库存';

  @override
  String get osTabTransfers => '海外仓库（转运部分）';

  @override
  String get osAddSite => '添加目的地';

  @override
  String get osEditSite => '修改据点';

  @override
  String get osKindBranch => '自有分店';

  @override
  String get osKindPartner => '合作公司';

  @override
  String get osName => '据点名';

  @override
  String get osCountry => '国家';

  @override
  String get osCity => '城市';

  @override
  String get osContact => '负责人・联系方式';

  @override
  String get osNote => '备注';

  @override
  String get osNameRequired => '请输入据点名';

  @override
  String get osNoSites => '暂无据点。请从「添加据点」开始。';

  @override
  String get osNoStock => '暂无库存报告';

  @override
  String osLatest(String date, int n, String units) {
    return '截至 $date · $n 种・$units';
  }

  @override
  String get osArchive => '设为停用据点';

  @override
  String get osUnarchive => '恢复为使用中';

  @override
  String get osShowArchived => '显示停用据点';

  @override
  String get osArchivedBadge => '停用';

  @override
  String get osTabStock => '最新报告';

  @override
  String get osTabImport => '读取报告';

  @override
  String get osTabHistory => '报告记录';

  @override
  String get osAsOf => '库存日期';

  @override
  String osAsOfIs(String date) {
    return '库存日期: $date';
  }

  @override
  String get osImportIntro =>
      '读取目的地（下游）发来的最新库存数文件（Excel・CSV・PDF・照片）。Excel・CSV按列读取（不认识的标题由AI判断），PDF・照片由AI读取。与左侧原文件对照后，将勾选的行登记为「库存报告」。原文件和读取结果（Excel）作为证据保存。报告中没有的商品按0处理。';

  @override
  String get osPick => '选择文件（Excel・CSV・PDF・照片）';

  @override
  String get osAiReading => 'AI正在读取…';

  @override
  String get osAiColumns => '用AI判断列';

  @override
  String osAiColumnsDone(int n) {
    return 'AI已判断 $n 列';
  }

  @override
  String get osReadByAi => 'AI读取';

  @override
  String get osReadBySheet => '按列读取';

  @override
  String osAiFailed(String why) {
    return 'AI未能读取: $why';
  }

  @override
  String osRows(int n, int on, String units) {
    return '读取 $n 行 · 登记 $on 行・合计 $units';
  }

  @override
  String osRegister(int n) {
    return '登记为库存报告（$n 行）';
  }

  @override
  String osRegistered(String site, int n) {
    return '已登记 $site 的库存（$n 行）';
  }

  @override
  String get osOursBadge => '自有商品库中有';

  @override
  String get osColName => '商品名';

  @override
  String get osColQty => '数量';

  @override
  String get osColSites => '各据点';

  @override
  String get osColTotal => '合计';

  @override
  String get osSearch => '按商品名・JAN・品号・厂商搜索';

  @override
  String get osOverviewEmpty => '暂无据点库存';

  @override
  String get osUndo => '撤销此次读取';

  @override
  String osUndoQ(String date) {
    return '要撤销 $date 的读取吗？（之前的读取将恢复为该据点的库存）';
  }

  @override
  String get osUndone => '已撤销';

  @override
  String get osNow => '当前库存';

  @override
  String get osFileView => '原文件';

  @override
  String get osQtyEdit => '修改数量';

  @override
  String get osSaved => '据点已保存';

  @override
  String get rdReadResult => '读取结果（Excel）';

  @override
  String get rdSuffix => '读取结果';

  @override
  String get rdAiReading => 'AI正在读取文件…';

  @override
  String rdAiFailed(String why) {
    return 'AI未能读取: $why';
  }

  @override
  String get rdByAi => 'AI读取（PDF・图片）';

  @override
  String rdNotKept(String why) {
    return '读取结果Excel未能保存: $why';
  }

  @override
  String get wlNoStockChange => '此清单仅记录希望。商品库的库存数量和保留不会改变（库存数量仅作参考显示）。';

  @override
  String get wlReadIncluded => '对象';

  @override
  String get osNoReport => '无报告';

  @override
  String get osDefaultBadge => '默认';

  @override
  String osCardIs(String name) {
    return '目的地卡: $name';
  }

  @override
  String osShippedLine(int n, String units) {
    return '出货 $n 次・$units';
  }

  @override
  String osLastShipped(String date) {
    return '最后出货 $date';
  }

  @override
  String osEstimateLine(int n, String units) {
    return '推定库存 $n 种・$units';
  }

  @override
  String get osTabEstimate => '推定库存';

  @override
  String get osTabShipments => '出货记录';

  @override
  String get osTabTrend => '趋势・分析';

  @override
  String get osColShippedTotal => '累计出货';

  @override
  String get osColReported => '最新报告';

  @override
  String get osColSince => '报告后出货';

  @override
  String get osColEstimate => '推定库存';

  @override
  String get osEstimateHelp =>
      '推定库存＝最新报告数＋报告日之后的出货数（尚无报告时为累计出货）。报告中没有的商品按0处理。报告日之后的出货也包括尚未到达的运输中部分。';

  @override
  String osEstimateTotal(int n, String units) {
    return '$n 种・合计 $units';
  }

  @override
  String get osNoShipments => '尚无出库到该目的地的记录。出库时选择该目的地卡，出库完成时会记录到这里。';

  @override
  String osShipmentsTotal(int n, String units) {
    return '出货 $n 次・合计 $units';
  }

  @override
  String get osOpenOutbound => '打开出库';

  @override
  String get osByProduct => '按商品';

  @override
  String get osByMaker => '按厂商';

  @override
  String get osTrendEmpty => '尚无出货和报告';

  @override
  String get osTrendHelp =>
      '出货使库存增加，报告使库存变为报告数。两次报告之间按「期初＋出货−期末」计算「减少数」（卖出・使用数），并按天分配到各月。';

  @override
  String get osTrendLegend => '线为推定库存，橙色点为有报告的日期。';

  @override
  String osShippedOn(String name) {
    return '出货: $name';
  }

  @override
  String osReportedOn(String name) {
    return '报告: $name';
  }

  @override
  String get osPeriods => '报告之间的减少数';

  @override
  String get osPeriodsNone => '有库存报告后即可计算';

  @override
  String get osPeriod => '期间';

  @override
  String get osColStart => '期初';

  @override
  String get osColShippedIn => '期间出货';

  @override
  String get osColEnd => '期末（报告）';

  @override
  String get osColUsed => '减少数';

  @override
  String get osColPerMonth => '每月';

  @override
  String get osMonthly => '每月减少（按天分配）';

  @override
  String get themeMenu => '设计';

  @override
  String get themeStyleHeader => '设计';

  @override
  String get themeModeHeader => '明暗';

  @override
  String get themeNeutral => '简约';

  @override
  String get themeNeutralHint => '沉稳的黑白（Neutral）';

  @override
  String get themeMatcha => '自然';

  @override
  String get themeMatchaHint => '抹茶绿与奶油色（Matcha）';

  @override
  String get themeStone => '商务';

  @override
  String get themeStoneHint => '青灰色，圆角较小（Stone）';

  @override
  String get themeChocolate => '温暖';

  @override
  String get themeChocolateHint => '棕色与米色，标题为衬线体（Chocolate）';

  @override
  String get themeY2k => '流行';

  @override
  String get themeY2kHint => '淡紫背景，直角线条（Y2K）';

  @override
  String get themeModeSystem => '跟随设备';

  @override
  String get themeModeLight => '浅色';

  @override
  String get themeModeDark => '深色';

  @override
  String get ofErrCardRequired => '尚未选择收货方卡片。请先选择收货方卡片再出库。';

  @override
  String get ofCardRequiredNote => '选择收货方卡片之前，无法标记为已出库，夜间自动出库也会跳过。';

  @override
  String get ofConfirmCard => '收货方卡片';

  @override
  String get ofConfirmCardNone => '未选择（出库必填）';

  @override
  String get ofPostNeedsCard => '出库前请选择收货方卡片（登记为出库计划时可稍后选择）。';

  @override
  String get ofCardRequiredHint => '出库必须选择收货方卡片';

  @override
  String get ofEditCardLabel => '收货方';

  @override
  String get ofNoCardTag => '未选收货方卡片';

  @override
  String get pfTitle => '每月收益（来自所有出货）';

  @override
  String get pfHelp =>
      '对所有已出库的出货明细（含库存外出货），用出货金额（不含税）减去当日的进货价，按月合计。进货价取自“进货价历史”（导入的发票和手动录入），使用出货日当天或之前最新的一个（若无则用之后的第一个）。人民币按该出货明细的汇率换算为日元。';

  @override
  String pfPeriod(int n) {
    return '$n个月';
  }

  @override
  String get pfMeasureProfit => '收益';

  @override
  String get pfMeasureRevenue => '销售额';

  @override
  String get pfMeasureCost => '费用（进货＋手续费＋运费）';

  @override
  String get pfAllMakers => '所有厂家';

  @override
  String get pfSearch => '按商品筛选（名称・JAN）';

  @override
  String pfTotals(String revenue, String cost, String profit, String margin) {
    return '期间合计　销售额 $revenue　成本 $cost　收益 $profit　利润率 $margin';
  }

  @override
  String pfNoCost(int qty, String yen) {
    return '$qty个没有进货价（销售额 $yen）未计入收益。在商品详情的“进货价历史”中录入进货价后即可计算。';
  }

  @override
  String pfNoPrice(int qty) {
    return '$qty个使用未设定汇率的货币，无法换算为日元，未计入销售额（可在出货明细的“货币・汇率”中设定）。';
  }

  @override
  String get pfColMonth => '月份';

  @override
  String get pfColQty => '数量';

  @override
  String get pfColMargin => '利润率';

  @override
  String get pfColNoCost => '无进货价';

  @override
  String get pfProducts => '按商品（期间合计・收益从高到低）';

  @override
  String get pfEmpty => '此期间尚无已出库的出货。';

  @override
  String get pfNoPermission => '没有查看进货价的权限，无法显示收益。';

  @override
  String pfTooltip(String month, String revenue, String cost, String profit) {
    return '$month\n销售额 $revenue\n成本 $cost\n收益 $profit';
  }

  @override
  String pfShowMore(int n) {
    return '另有 $n 个商品';
  }

  @override
  String rqErrReceiptPrice(String rows) {
    return '有些行没有进货单价（第$rows行）。入库时进货单价为必填（系统管理员可在“必填项设置”中更改）。';
  }

  @override
  String rqErrShipPrice(String rows) {
    return '有些行没有出货单价（第$rows行）。出库和库存外出货时每行单价为必填。请在“修改内容”中填写。';
  }

  @override
  String get rqErrShipRate => '有人民币的行，但未设定汇率（1元=?日元）。请在“货币・汇率”中设定。';

  @override
  String get featRequirements => '必填项设置';

  @override
  String get featRequirementsDesc => '按作业列出必填项，系统管理员可放宽部分必填条件。';

  @override
  String get rqIntro =>
      '每项作业在登记或出库前必须具备的内容。“固定”为保证系统正确性而无法取消；带开关的项目可由系统管理员取消必填。取消后，可在缺少该数字的情况下继续，月度收益等计算会漏掉这些部分。';

  @override
  String get rqOnlyAdmin => '只有系统管理员可以更改。';

  @override
  String get rqRequired => '必填';

  @override
  String get rqOptional => '选填';

  @override
  String get rqFixed => '固定';

  @override
  String get rqDefault => '默认';

  @override
  String rqChanged(String name, String at) {
    return '$name于$at更改';
  }

  @override
  String rqRelaxQ(String item) {
    return '将“$item”改为选填吗？';
  }

  @override
  String get rqRelaxBody => '取消后，即使没有该数字作业也能继续，月度收益计算会漏掉这些部分。';

  @override
  String get rqRelax => '改为选填';

  @override
  String rqSaved(String item, String state) {
    return '已将“$item”设为$state';
  }

  @override
  String get rqOpReceipt => '入库（供应商文件・订单导入）';

  @override
  String get rqOpUnplanned => '计划外入库';

  @override
  String get rqOpInspection => '验货';

  @override
  String get rqOpPlan => '出库计划登记';

  @override
  String get rqOpShip => '出库（标记为已出库）';

  @override
  String get rqOpProxy => '库存外出货';

  @override
  String get rqOpAdjust => '库存调整・盘点';

  @override
  String get rqReceiptPrice => '每行的进货单价';

  @override
  String get rqReceiptPriceHint => '不含税单价（若无则用含税单价或金额÷数量）。作为月度收益的成本。';

  @override
  String get rqShipPrice => '每行的出货单价';

  @override
  String get rqShipPriceHint => '出货明细的单价（若无则用金额）。作为月度收益的销售额。在标记已出库和记录库存外出货时检查。';

  @override
  String get rqShipRate => '人民币行的汇率';

  @override
  String get rqShipRateHint => '用于将人民币换算为日元，在出货明细的“货币・汇率”中设定。';

  @override
  String get rqShipCard => '收货方卡片';

  @override
  String get rqShipCardHint => '发往何处。供国外虚拟库存、装箱单和出口文件使用。';

  @override
  String get rqFixedWarehouse => '仓库';

  @override
  String get rqFixedJan => 'JAN（只有商品库中的商品可以出入库）';

  @override
  String get rqFixedQty => '数量（0以上）';

  @override
  String get rqFixedUnplannedPrice => '进货单价由之后到达的发票确定（待发票）';

  @override
  String get rqFixedInspect => '只有标记为验货完成的数量才入库';

  @override
  String get rqFixedPlanDay => '出库计划日（未定也可登记）';

  @override
  String get rqFixedShipCheck => '“已实际出库”的勾选';

  @override
  String get rqFixedShipDay => '出库日为今天或之前';

  @override
  String get rqFixedPrincipal => '委托方（从其他公司仓库出货・自有库存不变）';

  @override
  String get rqFixedAdjustConfirm => '确认后才生效（无法撤销）';

  @override
  String ofSkippedRows(int n, String rows) {
    return '未读取的行 $n行（第$rows行）：没有数量、JAN和品番（合计、小计、备注行等）';
  }

  @override
  String get ofSkippedTip => '未读取行的内容';

  @override
  String get ofNoHeading => '此工作表中找不到标题行（需要“JAN”“品番”“数量”等标题）。';

  @override
  String get ofMissingQty => '找不到“数量”列。';

  @override
  String get ofMissingJanCode => '既找不到“JAN”列也找不到“品番”列。';

  @override
  String get ofNotUsableTail => '请在列分配中指定，或选择其他工作表。';

  @override
  String get ofNoRowsUnder => '标题下没有包含数量、JAN或品番的行。';

  @override
  String ofFileError(String reason) {
    return '无法读取此文件：$reason';
  }

  @override
  String get ofFileErrorSheet =>
      '无法作为 .xlsx/.csv 打开，可能已损坏或设有密码。请用 Excel 打开后另存为 .xlsx。';

  @override
  String ofUnpricedPlan(int n, String rows) {
    return '$n行没有出货单价（第$rows行）：出库或库存外出货前需要单价（必填项）。';
  }

  @override
  String ofUnpricedNow(int n, String rows) {
    return '$n行没有出货单价（第$rows行）：这样无法出库或记录（必填项）。';
  }

  @override
  String sfNoPriceRows(int n) {
    return '$n行没有进货单价：这样无法入库。请在文件中加入单价列，或由系统管理员在“必填项设置”中改为选填。';
  }

  @override
  String sfNotItemsRows(int n, String rows) {
    return '$n行不是商品（第$rows行。分店名、地址、空行等，已忽略）';
  }

  @override
  String rowLabel(int row, String text) {
    return '第$row行　$text';
  }

  @override
  String get pfKindAll => '全部';

  @override
  String get pfKindStock => '自有库存';

  @override
  String get pfKindProxy => '库存外出货';

  @override
  String get pfColBuy => '进货成本';

  @override
  String get pfColFee => '委托手续费';

  @override
  String pfTotalsFee(String fee) {
    return '　委托手续费 $fee（含在费用中）';
  }

  @override
  String pfSplit(String stock, String proxy) {
    return '明细　自有库存 $stock　库存外出货 $proxy（扣除手续费・运费后）';
  }

  @override
  String pfTooltip2(
      String month, String revenue, String cost, String fee, String profit) {
    return '$month\n销售额 $revenue\n进货成本 $cost\n委托手续费 $fee\n收益 $profit';
  }

  @override
  String get prFee => '委托手续费（日元・选填）';

  @override
  String prFeeLabel(String fee) {
    return '委托手续费: $fee';
  }

  @override
  String get prFeeNone => '委托手续费: 未填写';

  @override
  String get prFeeEdit => '填写手续费';

  @override
  String get prFeeHint => '支付给其他公司的出货手续费。在月度收益中作为费用扣除（按各行销售额比例分摊）。';

  @override
  String get prFeeSaved => '已保存委托手续费';

  @override
  String get pfColFreight => '运费';

  @override
  String pfTotalsFreight(String freight) {
    return '　运费 $freight（含在费用中）';
  }

  @override
  String pfTooltip3(String month, String revenue, String cost, String fee,
      String freight, String profit) {
    return '$month\n销售额 $revenue\n进货成本 $cost\n委托手续费 $fee\n运费 $freight\n收益 $profit';
  }

  @override
  String ocFreightLabel(String amount) {
    return '运费: $amount';
  }

  @override
  String get ocFreightNone => '运费: 未填写';

  @override
  String get ocEdit => '金额・凭证';

  @override
  String get ocFreightField => '运费（日元・不含税）';

  @override
  String get ocFeeField => '委托手续费（日元・不含税）';

  @override
  String get ocFreightHint =>
      '支付给运输公司等的出货费用（不含税）。在月度收益中作为费用扣除（按各行销售额比例分摊）。出库完成前可以修改。收到账单后请修正金额并附上凭证。';

  @override
  String get ocEvidence => '凭证（账单・报价单等）';

  @override
  String get ocEvidenceNone => '还没有凭证文件';

  @override
  String get ocAddFile => '添加文件';

  @override
  String get ocOpen => '打开';

  @override
  String get ocDownload => '下载';

  @override
  String get ocRead => '读取金额';

  @override
  String get ocRemove => '移除';

  @override
  String get ocRemoveConfirm => '要移除这个凭证吗？（文件会作为记录保留）';

  @override
  String get ocReading => '正在读取金额…';

  @override
  String ocReadDone(String subtotal, String total, String used) {
    return '读取的金额：不含税 $subtotal／含税 $total。已填入$used，请确认后保存。';
  }

  @override
  String get ocUsedSubtotal => '不含税金额';

  @override
  String get ocUsedTotal => '含税金额（未找到不含税金额）';

  @override
  String get ocReadNone => '未能读取金额，请手动输入。';

  @override
  String get ocLocked => '已出库：只有系统管理员可以修改费用和凭证。';

  @override
  String get ocAdminAfterShip => '已出库：您将以系统管理员身份修改（会留下记录）。';

  @override
  String get ocSaved => '已保存';

  @override
  String ocUploaded(String name) {
    return '已将 $name 添加为凭证';
  }

  @override
  String ocFiles(int count) {
    return '凭证 $count个';
  }

  @override
  String get ocErrNegative => '金额不能为负数';

  @override
  String get ocFreightImport => '运费（日元・不含税・选填）';

  @override
  String get ocFreightImportHint => '可以先填报价金额。出库完成前可以在详情画面修改。收到账单后请修正金额并附上凭证。';

  @override
  String get ocCosts => '费用';

  @override
  String get pfMonth => '月份';

  @override
  String get pfAllMonths => '全部月份';

  @override
  String pfMonthChip(String month) {
    return '仅显示 $month';
  }

  @override
  String pfTotalsMonth(
      String month, String revenue, String cost, String profit, String margin) {
    return '$month合计　销售额 $revenue　成本 $cost　收益 $profit　利润率 $margin';
  }

  @override
  String get pfMonthHint => '点击图表的柱或表格中的月份，即可只显示该月（再次点击恢复）';

  @override
  String get pfZeroProfit => '目前还没有已知进货价的出货，因此收益柱状图为0。切换到「销售额」可以查看每月的销售额。';

  @override
  String get groupAdministration => '管理';

  @override
  String get groupAdminOnly => '仅限系统管理员';

  @override
  String get groupAdminOnlyHint => '此类别仅系统管理员可见、可用';

  @override
  String get mvAdminOnly => '仅限系统管理员（不可更改）';

  @override
  String get reportMonth => '月份';

  @override
  String get reportMonthAny => '不指定月份（按日期选择）';

  @override
  String get reportColumnFilter => '按列筛选';

  @override
  String get reportFilterAll => '全选';

  @override
  String get reportFilterNone => '全部取消';

  @override
  String get reportFilterSearch => '搜索值';

  @override
  String get reportFilterApply => '筛选';

  @override
  String get reportFilterReset => '清除筛选';

  @override
  String reportFiltered(int shown, int all) {
    return '$shown / $all 条（按列筛选中）';
  }

  @override
  String get reportExcel => '下载Excel';

  @override
  String get reportPdf => '下载PDF';

  @override
  String get reportPdfMaking => '正在生成PDF…';

  @override
  String reportFileSaved(String name) {
    return '已保存 $name';
  }

  @override
  String reportDocTitle(String source) {
    return '$source报表';
  }

  @override
  String reportCondPeriod(String from, String to) {
    return '期间: $from 〜 $to';
  }

  @override
  String reportCondItem(String label, String value) {
    return '$label: $value';
  }

  @override
  String reportCondColumn(String column, String values) {
    return '筛选（$column）: $values';
  }

  @override
  String get reportPreviewHint => '以A4横向显示，下载的PDF也是同样版式。';

  @override
  String reportPageOf(int page, int pages) {
    return '$page / $pages';
  }

  @override
  String get reportTotal => '合计';

  @override
  String reportMadeAt(String when) {
    return '生成 $when';
  }

  @override
  String reportCount(int count) {
    return '$count条';
  }

  @override
  String get featWorkLog => '出入货实绩';

  @override
  String get featWorkLogDesc => '按月汇总入库・出库・备忘，以A4格式导出Excel・PDF';

  @override
  String wlDocTitle(String month) {
    return '出入货实绩 $month';
  }

  @override
  String get wlKinds => '类别';

  @override
  String get wlKindReceipt => '入库';

  @override
  String get wlKindUnplanned => '计划外入库';

  @override
  String get wlKindOutbound => '出库';

  @override
  String get wlKindProxy => '库存外出货';

  @override
  String get wlKindMemo => '备忘・指示';

  @override
  String get wlAmounts => '包含金额';

  @override
  String get wlAmountsHint => '对外提供的记录和备忘录建议不包含金额（金额可在会计画面查看）';

  @override
  String wlSummary(int r, int o, int p, int m) {
    return '入库 $r件・出库 $o件・库存外出货 $p件・备忘 $m件';
  }

  @override
  String get wlColDay => '日期';

  @override
  String get wlColKind => '类别';

  @override
  String get wlColWarehouse => '仓库';

  @override
  String get wlColPartner => '供应商・出货地';

  @override
  String get wlColFile => '文件';

  @override
  String get wlColLines => '行数';

  @override
  String get wlColQty => '数量';

  @override
  String get wlColStatus => '状态';

  @override
  String get wlColBy => '负责人';

  @override
  String get wlColNote => '备忘・指示';

  @override
  String get wlColAmount => '金额';

  @override
  String get wlStAwaiting => '待验货';

  @override
  String get wlStDone => '已入库';

  @override
  String get wlStPlanned => '计划出库';

  @override
  String get wlStShipped => '已出库';

  @override
  String get wlStRecorded => '已出货（记录）';

  @override
  String wlCartons(int n) {
    return '$n箱';
  }

  @override
  String wlFee(String v) {
    return '手续费 $v';
  }

  @override
  String wlFreight(String v) {
    return '运费 $v';
  }

  @override
  String wlDocDay(String d) {
    return '单据日期 $d';
  }

  @override
  String get wlEmpty => '本月没有作业记录';

  @override
  String get wlNoKinds => '请至少选择一个类别';

  @override
  String wkShort(int n) {
    return '缺 $n';
  }

  @override
  String rpLast(int n) {
    return '最近$n个月';
  }

  @override
  String get rpMonths => '指定期间（○月〜○月）…';

  @override
  String get rpDays => '按日期指定…';

  @override
  String get rpPeriod => '期间';

  @override
  String get rpAll => '全部期间';

  @override
  String get rpClear => '重置期间';

  @override
  String get rpFromMonth => '开始月';

  @override
  String get rpToMonth => '结束月';

  @override
  String get rpApply => '确定';

  @override
  String get rpMore => '其他条件';

  @override
  String get rpConditions => '筛选条件（状态・JAN・类别）…';

  @override
  String get rhTabHistory => '出入库履历';

  @override
  String get rhTabActivity => '出入货实绩';

  @override
  String get rhHelpHistory => '按商品的入库・出库・调整履历（何时・哪个仓库・动了多少）。也可选择审计日志和商品列表';

  @override
  String get rhHelpActivity => '按月汇总供应商的入库、出货地的出库及仓库备忘・指示。可用于月报和备忘录';

  @override
  String get reportSourceHelpStockMovements =>
      '库存数量变动的全部记录（入库・出库・调整・仓库间移动・盘点）。按商品查看何时・哪个仓库・变更前→变更后。最常用的履历';

  @override
  String get reportSourceHelpInspections => '验货记录（交货数量、合格・不合格数量等）';

  @override
  String get reportSourceHelpTransfers => '仓库间移动的指示及其状态';

  @override
  String get reportSourceHelpShipments =>
      '出货指示记录（以前的方式）。通过导入出货明细出库的记录在「出入库履历」和「出入货实绩」中';

  @override
  String get reportSourceHelpPurchaseOrders => '采购单记录。从进货文件导入的入库在「出入货实绩」中';

  @override
  String get reportSourceHelpSalesOrders => '订单记录（接单内容及状态）';

  @override
  String get reportSourceHelpWorkOrders => '流通加工（组套等）的作业指示及其状态';

  @override
  String get reportSourceHelpAuditLog => '谁・何时・做了什么的操作记录';

  @override
  String get reportSourceHelpProducts => '期间内登记的商品列表（JAN・商品名・类别・状态）';

  @override
  String get reportSourcesNone => '请至少选择一种数据';

  @override
  String get reportSaveHint =>
      '为数据・仓库・期间・筛选的组合命名并保存。下次只需从列表中选择，即可按当时最新数据重新生成。与下载文件不同，保存的是条件而不是内容';

  @override
  String get umTierPick => '类别';

  @override
  String get umTierHelpAdmin => '系统管理员：全部功能及用户・设置的管理';

  @override
  String get umTierHelpManager => '负责人（仓库负责人等）：出入货・库存・商品・往来方・报表';

  @override
  String get umTierHelpUser => '一般用户（现场员工）：入库・验货・上架・拣货・包装・出货・库存调整';

  @override
  String get umTierConfirm => '要更改类别吗？';

  @override
  String umTierConfirmBody(String name, String from, String to) {
    return '将 $name 从「$from」改为「$to」。可见的菜单和可用的功能会改变。';
  }

  @override
  String get umTierChange => '更改';

  @override
  String umTierChanged(String name, String to) {
    return '已将 $name 的类别改为「$to」';
  }

  @override
  String get umTierSelf => '不能更改自己的类别（以免系统没有管理员）';

  @override
  String get umErrSelfAdmin => '不能撤销自己的系统管理员权限';

  @override
  String get umErrLastAdmin => '这样会没有系统管理员，无法撤销';

  @override
  String get umTierNone => '未设置';

  @override
  String get lgClassCode => '识别码';

  @override
  String get ccBulkTitle => '批量填写识别码';

  @override
  String get ccBulkIntro => '把供应商按商品类别标注的记号（HL、BL 等）批量填入勾选的行。留空应用时，会去掉所选行的识别码。';

  @override
  String get ccInvalid => '请输入最多6个英文字母（可含数字）';

  @override
  String get ccSearch => '按品名、JAN、代码筛选';

  @override
  String get ccPickEmpty => '仅空白行';

  @override
  String ccApply(int n) {
    return '填入 $n 行';
  }

  @override
  String ccClear(int n) {
    return '从 $n 行去掉';
  }

  @override
  String ccSaved(int n) {
    return '已为 $n 行保存识别码';
  }

  @override
  String get reportFilterNote => '入库时备注';

  @override
  String get reportPick => '从列表选择';

  @override
  String get reportOnlyMovements => '仅对出入库履历有效';

  @override
  String get reportNoteHelp => '按导入文件时填写的备注内容筛选（仅出入库履历）';

  @override
  String get pcTitle => '商品分类';

  @override
  String get pcIntro =>
      '商品按“文具 > 书写工具 > 圆珠笔 > 油性”这样从大类到小类分层。层数不限。导入文件并确认后，AI 会在补充品名、重量的同时加上分类。人工修改过的分类不会被 AI 覆盖。';

  @override
  String get pcClassify => '用 AI 为未分类商品分类';

  @override
  String pcClassifying(int done, int total) {
    return '分类中 $done/$total';
  }

  @override
  String pcClassified(int n, int total) {
    return '已为 $total 件中的 $n 件设置分类';
  }

  @override
  String get pcNothingToDo => '没有未分类的商品';

  @override
  String get pcRename => '改名';

  @override
  String get pcNodeName => '分类名';

  @override
  String get pcEmpty => '还没有分类。导入确认后或点击上方按钮，由 AI 分类。';

  @override
  String pcCount(int n) {
    return '$n 件';
  }

  @override
  String get pcPathHint => '大类 > 中类 > 小类（用 > 分隔，层数不限）';

  @override
  String pcCategorizing(int done, int total) {
    return '正在分类 $done/$total';
  }

  @override
  String get saTab => '供应商回复';

  @override
  String get saTabHelp => '保存供应商回复的“能否供货、数量、交期”的回复文件和备注';

  @override
  String get saIntro =>
      '保存供应商发来的回复（库存、交期、报价等）的文件和备注。文件可当场打开确认，之后也可下载。可关联到对应的到货希望清单。';

  @override
  String get saAdd => '添加回复';

  @override
  String get saEdit => '编辑回复';

  @override
  String get saSupplier => '供应商';

  @override
  String get saAnsweredOn => '回复日期';

  @override
  String saAnsweredAt(String day) {
    return '回复 $day';
  }

  @override
  String get saRequest => '对应的到货希望清单';

  @override
  String get saNoRequest => '不指定';

  @override
  String get saTitleField => '标题';

  @override
  String get saNote => '备注（回复要点、数量、交期等）';

  @override
  String get saPickFiles => '选择文件';

  @override
  String get saNeedSupplier => '请输入供应商';

  @override
  String get saSaved => '已保存回复';

  @override
  String saRemoveQ(String name) {
    return '要删除 $name 的回复吗？';
  }

  @override
  String saFileRemoveQ(String name) {
    return '要移除 $name 吗？';
  }

  @override
  String get saSearch => '按供应商、标题、备注、文件名筛选';

  @override
  String get saEmpty => '还没有回复。请通过“添加回复”上传供应商发来的文件。';

  @override
  String get saNoMatch => '没有符合条件的回复';

  @override
  String get saView => '打开查看';

  @override
  String get saDownload => '下载';

  @override
  String get saNoFiles => '无文件';

  @override
  String ntFlagJanByCode(String source) {
    return 'JAN 由品番补全（$source），请与原件核对';
  }

  @override
  String get ntJanFromLibrary => '商品库';

  @override
  String get ntJanFromSupplier => '供应商品番';

  @override
  String get ntJanFromCatalog => '厂商目录';

  @override
  String get ntJanFromHistory => '以前确认过的导入';

  @override
  String get ntJanFromWeb => 'AI 网络搜索';

  @override
  String sfJanOnWeb(int done, int total) {
    return 'AI 正在网上查找未印 JAN 的品番 $done/$total';
  }

  @override
  String get jsbWeb => 'AI';

  @override
  String get jsbLibrary => '商品库';

  @override
  String get jsbSupplier => '供应商';

  @override
  String get jsbHistory => '以往';

  @override
  String get jsbCatalog => '目录';

  @override
  String get featReadingAudit => '读取检查';

  @override
  String get featReadingAuditDesc =>
      '订货、计划外入库、出库中读取的文件一览，及未能读取、读错、出现多个候选之处的记录（可保存为MD、可删除）。';

  @override
  String get raIntro =>
      '发注、计划外入库、出库中读取过的文件一览。按文件记录未能读取的项目、读错之处（人工修改的内容）、出现多个候选的地方，以及系统处理已补上（附处理方法）和未能补上的内容。保存在服务器上，其他电脑和浏览器也能查看。仅用于开发改进，与商品和库存数据无关。';

  @override
  String get raEmpty => '暂无记录。读取文件发现问题时会列在这里。';

  @override
  String get raSaveAll => '将显示内容保存为MD';

  @override
  String get raSaveOne => '保存为MD';

  @override
  String get raCopy => '复制文本';

  @override
  String get raCopied => '已复制';

  @override
  String raSaved(String name) {
    return '已保存：$name';
  }

  @override
  String get raRemoveOne => '删除';

  @override
  String get raAllScreens => '全部画面';

  @override
  String get raAllKinds => '全部类型';

  @override
  String raShown(int shown, int total) {
    return '$shown条 / 共$total条';
  }

  @override
  String get raScreenStock => '订货（文件导入）';

  @override
  String get raScreenUnplanned => '计划外入库';

  @override
  String get raScreenOutbound => '出库（文件导入）';

  @override
  String get raByAi => 'AI读取（PDF、图片等）';

  @override
  String get raBySheet => '作为表格读取（Excel、CSV）';

  @override
  String get raKindMissing => '未能读取';

  @override
  String get raKindMisread => '读错';

  @override
  String get raKindAmbiguous => '多个候选';

  @override
  String get raKindRemedied => '已处理';

  @override
  String get raKindUnresolved => '未能处理';

  @override
  String get raKindDoubt => '需确认';

  @override
  String raKindCount(String kind, int count) {
    return '$kind $count条';
  }

  @override
  String raLine(int no) {
    return '第$no行';
  }

  @override
  String raRemedy(String text) {
    return '→ 处理：$text';
  }

  @override
  String get raFieldHeading => '表头';

  @override
  String get raFieldRows => '行的划分';

  @override
  String get raFieldLine => '行';

  @override
  String get raFieldFile => '整个文件';

  @override
  String get raEmptyValue => '（空）';

  @override
  String raRemedyJanByCode(String source, String jan) {
    return '根据品号从$source补上了JAN（$jan）';
  }

  @override
  String raRemedyJanRestored(String jan) {
    return '将损坏的JAN（指数表示等）恢复为原位数（$jan）';
  }

  @override
  String raRemedyQtyFromAmount(String qty) {
    return '用金额 ÷ 单价算出数量（$qty）';
  }

  @override
  String raRemedyQtyFromCases(String qty) {
    return '用箱数 × 入数算出数量（$qty）';
  }

  @override
  String get raJanNotPrinted => '单据上没有印JAN';

  @override
  String raHumanFilled(String value) {
    return '人工输入了「$value」';
  }

  @override
  String raCandidates(String read, String other) {
    return '读取「$read」／ 其他候选「$other」';
  }

  @override
  String raReadAs(String value) {
    return '读取「$value」';
  }

  @override
  String raRemovedRow(String text) {
    return '人工将此行排除（读取：$text）';
  }

  @override
  String get raNotRead => '未能读取，为空';

  @override
  String raHumanCleared(String read) {
    return '人工删除了读取的「$read」';
  }

  @override
  String raCorrected(String read, String fixed) {
    return '读取「$read」→ 人工改为「$fixed」';
  }

  @override
  String raLeftNoJan(String value) {
    return '仍无JAN，未能导入（读取：$value）';
  }

  @override
  String raLeftBadQuantity(String value) {
    return '数量仍无法读取，未能导入（读取：$value）';
  }

  @override
  String raAddedRow(String text) {
    return '人工补加了未读取的行（$text）';
  }

  @override
  String raHeadingUnknown(String heading) {
    return '应用词典中没有的表头「$heading」';
  }

  @override
  String raHeadingNotPlaced(String heading) {
    return '无法判断表头「$heading」的含义，未读取此列';
  }

  @override
  String raNotReadAtAll(String reason) {
    return '未能读取：$reason';
  }

  @override
  String raNoColumn(String column) {
    return '找不到「$column」列';
  }

  @override
  String get raJanHeadingMissing => '找不到JAN表头';

  @override
  String raJanColumnGuessed(String column) {
    return '根据列内容推断JAN列（第$column列）';
  }

  @override
  String raSkippedRow(String text) {
    return '因无数量、JAN、品号而未读取的行：$text';
  }

  @override
  String raJanInvalid(String raw) {
    return 'JAN栏「$raw」无法作为JAN读取';
  }

  @override
  String raFoundByCode(String code) {
    return '根据品号「$code」确定了商品';
  }

  @override
  String raNoJanNoCode(String code) {
    return '没有JAN，也没有与品号「$code」相符的商品';
  }

  @override
  String raSeveralProducts(String code) {
    return '与品号「$code」相符的商品有多个';
  }

  @override
  String get raMdDate => '日期时间';

  @override
  String get raMdScreen => '画面';

  @override
  String get raMdReadBy => '读取方式';

  @override
  String get raMdSupplier => '供应商';

  @override
  String get raMdLines => '读取行数';

  @override
  String get raMdIssues => '问题';

  @override
  String get raMdRemedy => '处理';

  @override
  String raMdAllTitle(int count) {
    return '读取检查（$count条）';
  }

  @override
  String get raMdExported => '导出时间';

  @override
  String get raRemoveShown => '删除显示内容';

  @override
  String get raRemoveTitle => '删除记录';

  @override
  String raRemoveShownConfirm(int count) {
    return '要彻底删除显示中的$count条记录及读取的文件吗？无法恢复。';
  }

  @override
  String get raRemoveConfirm => '要彻底删除此记录及读取的文件吗？无法恢复。';

  @override
  String raRemoved(int count) {
    return '已删除$count条';
  }

  @override
  String get raOpenFile => '原文件';

  @override
  String raBy(String name) {
    return '读取人：$name';
  }

  @override
  String get raSearchHint => '按文件名、供应商搜索';

  @override
  String get ccInFile => '此文件中的代码';

  @override
  String get ccUsedBefore => '以前登记过的代码';

  @override
  String raNotVerified(int count) {
    return 'AI的核对读取（第二次）未能完成，$count行只读取了一次（文件过长超时，或达到AI每日上限）';
  }

  @override
  String get raPickAll => '全选显示内容';

  @override
  String get raPickNone => '取消选择';

  @override
  String raPicked(int count) {
    return '已选择$count条';
  }

  @override
  String get raSavePicked => '将所选保存为MD';

  @override
  String get raRemovePicked => '删除所选';

  @override
  String raRemovePickedConfirm(int count) {
    return '要彻底删除所选的$count条记录及读取的文件吗？无法恢复。';
  }

  @override
  String get raRemoveOld => '删除旧记录';

  @override
  String raOlderThan(int days, int count) {
    return '$days天以前（$count条）';
  }

  @override
  String raRemoveOldConfirm(int days, int count) {
    return '要彻底删除$days天以前的$count条记录及读取的文件吗？无法恢复。';
  }

  @override
  String get featErrorLog => '错误日志';

  @override
  String get featErrorLogDesc =>
      '记录系统中发生的错误（与服务器通信失败、画面显示失败、意外错误），可事后查看、保存、删除。';

  @override
  String get elIntro =>
      '自动记录应用中发生的错误，以及发生的人、画面和时间。同一人在10分钟内连续发生的相同错误合并为1条并计数。未登录期间的错误不记录。';

  @override
  String get elEmpty => '此期间没有记录到错误。';

  @override
  String get elKindApi => '通信';

  @override
  String get elKindFlutter => '画面';

  @override
  String get elKindUncaught => '意外';

  @override
  String get elAllKinds => '全部类型';

  @override
  String elDays(int days) {
    return '$days天以内';
  }

  @override
  String get elAllDays => '全部期间';

  @override
  String get elSearchHint => '按内容、画面、人员搜索';

  @override
  String elShown(int shown, int total) {
    return '$shown条 / 共$total条';
  }

  @override
  String elTimes(int count) {
    return '$count次';
  }

  @override
  String get elRequest => '请求';

  @override
  String get elPlace => '画面';

  @override
  String get elClient => '终端';

  @override
  String get elFirstAt => '首次';

  @override
  String get elDetail => '详细';

  @override
  String get elCopy => '复制文本';

  @override
  String get elCopied => '已复制';

  @override
  String get elSaveShown => '将显示内容保存为MD';

  @override
  String get elSavePicked => '将所选保存为MD';

  @override
  String elSaved(String name) {
    return '已保存：$name';
  }

  @override
  String get elPickAll => '全选显示内容';

  @override
  String get elPickNone => '取消选择';

  @override
  String elPicked(int count) {
    return '已选择$count条';
  }

  @override
  String get elRemove => '删除';

  @override
  String get elRemovePicked => '删除所选';

  @override
  String get elRemoveShown => '删除显示内容';

  @override
  String get elRemoveOld => '删除旧错误';

  @override
  String elOlderThan(int days) {
    return '$days天以前';
  }

  @override
  String get elRemoveTitle => '删除错误';

  @override
  String elRemoveConfirm(int count) {
    return '要彻底删除$count条错误吗？无法恢复。';
  }

  @override
  String elRemoveOldConfirm(int days) {
    return '要彻底删除$days天以前的全部错误吗？无法恢复。';
  }

  @override
  String elRemoved(int count) {
    return '已删除$count条';
  }

  @override
  String elMdTitle(int count) {
    return '错误日志（$count条）';
  }

  @override
  String get elMdExported => '导出时间';

  @override
  String get caErase => '彻底删除';

  @override
  String caEraseTitle(String name) {
    return '彻底删除 $name';
  }

  @override
  String get caEraseConfirm => '将彻底删除此往来单位，无法恢复。';

  @override
  String caEraseDetached(String list) {
    return '将不再关联此单位的记录：$list';
  }

  @override
  String caEraseWith(String list) {
    return '一并删除：$list';
  }

  @override
  String caInUse(String list) {
    return '以下记录仍在使用，无法删除：$list。不再使用时请设为“无效”。';
  }

  @override
  String get caPlaceholder => '“未确认（需手动确认）”为系统使用，无法删除。';

  @override
  String caErased(String name) {
    return '已删除 $name';
  }

  @override
  String caCount(String label, int count) {
    return '$label $count条';
  }

  @override
  String get caAdminOnly => '只有系统管理员可以添加、编辑、删除往来单位。';

  @override
  String get caSupplierAdd => '添加供应商';

  @override
  String get caEdit => '编辑';

  @override
  String get caTDeliveryPlans => '到货计划';

  @override
  String get caTDeliveryReconciliations => '到货核对';

  @override
  String get caTShipmentPlans => '出货';

  @override
  String get caTPurchaseOrders => '采购单';

  @override
  String get caTSalesOrders => '订单';

  @override
  String get caTLots => '批次';

  @override
  String get caTSupplierInvoices => '发票';

  @override
  String get caTMasterImports => '导入';

  @override
  String get caTImportDocuments => '单据';

  @override
  String get caTPurchaseRequests => '到货希望清单';

  @override
  String get caTShipDestinations => '出货目的地';

  @override
  String get caTOutboundFileLines => '出库明细行';

  @override
  String get caTWarehouseProducts => '商品的优先供应商';

  @override
  String get caTSupplierProductNames => '供应商商品名';

  @override
  String get caTPriceBookTerms => '价格台账条件';

  @override
  String get caTPurchasePriceEntries => '进货价格记录';

  @override
  String get caTColumnAliases => '已记住的表头';

  @override
  String get caTNotationDialects => '已记住的写法';

  @override
  String get caTPartnerVendorCodes => '对方的供应商代码';

  @override
  String caOsEraseConfirm(int imports, int shipments, int notes) {
    return '将彻底删除此海外虚拟库存卡片，及其$imports次库存报告、$shipments条出货记录、$notes条备忘和文件，无法恢复。出货目的地卡片本身保留，再次出货时会重新生成。';
  }

  @override
  String get caOsSetDefault => '设为默认';

  @override
  String get caOsUnsetDefault => '取消默认';

  @override
  String caOsDefaultSet(String name) {
    return '已将 $name 设为默认';
  }

  @override
  String get caOsManagersOnly => '系统管理员和负责人可以添加、编辑、删除卡片及设置默认。';

  @override
  String get auditEventPartnerErased => '彻底删除往来单位';

  @override
  String get auditEventOverseasSiteErased => '彻底删除海外虚拟库存卡片';

  @override
  String get auditEventSystemReset => '系统初始化';

  @override
  String get auditTabLog => '操作记录';

  @override
  String get elKindRefused => '操作被拒绝';

  @override
  String get caSystemOwned => '系统专用（无法删除）';

  @override
  String get irTitle => '登记号码确认';

  @override
  String irRegistered(String name) {
    return '已在国税厅登记：$name';
  }

  @override
  String get irNotFound => '国税厅无登记（可能读错，或为未登记的事业者）';

  @override
  String irRevoked(String date) {
    return '登记已被取消（$date）';
  }

  @override
  String irExpired(String date) {
    return '登记已失效（$date）';
  }

  @override
  String irNameDiffers(String doc) {
    return '发票上的公司名「$doc」与登记名称不同';
  }

  @override
  String get irNameMatches => '与发票上的公司名一致';

  @override
  String get irNotConfigured => '未设置自动确认（未设置国税厅“合格发票开具事业者公示系统 Web-API”的应用程序ID）';

  @override
  String irFailed(String why) {
    return '无法向国税厅查询（$why）';
  }

  @override
  String get irRefresh => '重新向国税厅确认';

  @override
  String irCheckedAt(String date) {
    return '$date 确认';
  }

  @override
  String irBadFormat(String value) {
    return '不是登记号码格式（T＋13位）：$value';
  }

  @override
  String get irInputHint => '登记号码（T＋13位）。多个请用换行或逗号分隔';

  @override
  String get irCheck => '确认';

  @override
  String get irNotice =>
      '本服务基于通过国税厅合格发票开具事业者公示系统Web-API获取的信息制作，但服务内容并未得到国税厅的保证。';

  @override
  String get irKeyTitle => '国税厅登记号码确认（Web-API）';

  @override
  String get irKeyHelp =>
      '填入国税厅“合格发票开具事业者公示系统 Web-API”的应用程序ID后，会自动确认发票上的登记号码是否有效、属于哪家公司。ID可通过国税厅网站的使用申报表免费申请（发放可能需要数周）。';

  @override
  String irKeySet(String date, String name) {
    return '已设置（$date・$name）';
  }

  @override
  String get irKeyUnset => '未设置';

  @override
  String get irKeyField => '应用程序ID';

  @override
  String get irKeySave => '保存';

  @override
  String get irKeyClear => '清除设置';

  @override
  String get irKeySaved => '已保存';

  @override
  String get irIndividual => '个体事业者';

  @override
  String get irCorporation => '法人';

  @override
  String irAddress(String address) {
    return '所在地：$address';
  }

  @override
  String irRegisteredOn(String date) {
    return '登记日：$date';
  }

  @override
  String get irOpenSite => '打开国税厅公示网站';

  @override
  String get ntfTitle => '通知';

  @override
  String get ntfEmpty => '暂无通知';

  @override
  String get ntfMarkAllRead => '全部标为已读';

  @override
  String get ntfSettings => '通知设置';

  @override
  String get ntfKindsHeading => '接收的通知';

  @override
  String get ntfKindInboundPlan => '入库预定登记';

  @override
  String get ntfKindInspectionWaiting => '待验货文件';

  @override
  String get ntfKindOutboundPlanned => '出库预定登记';

  @override
  String get ntfKindOutboundShipped => '出库完成';

  @override
  String get ntfKindAppError => '错误记录（管理员）';

  @override
  String get ntfInboundPlanTitle => '已登记入库预定';

  @override
  String get ntfInspectionWaitingTitle => '有待验货的文件';

  @override
  String get ntfOutboundPlannedTitle => '已登记出库预定';

  @override
  String get ntfOutboundShippedTitle => '已出库';

  @override
  String get ntfAppErrorTitle => '已记录错误';

  @override
  String ntfMore(int count) {
    return '另有$count条';
  }

  @override
  String ntfUnits(int count) {
    return '$count件';
  }

  @override
  String ntfLines(int count) {
    return '$count行';
  }

  @override
  String ntfShort(int count) {
    return '缺$count';
  }

  @override
  String get ntfDevice => '也在本设备上显示';

  @override
  String get ntfDeviceHelp => '应用打开期间，新通知也会以浏览器或手机通知显示。';

  @override
  String get ntfDeviceDenied => '本设备已阻止通知。请在浏览器或设备设置中允许。';

  @override
  String get ntfDeviceUnsupported => '此环境无法在应用外显示通知（铃铛中仍可查看）。';

  @override
  String get ntfOpenSettings => '打开通知设置';

  @override
  String get sfCancelReading => '取消（重新选择文件）';

  @override
  String get sfReadCancelled => '已取消读取。请重新选择文件。';

  @override
  String get irOpenResult => '在国税厅网站查看此号码';

  @override
  String irCopiedNumber(String number) {
    return '已复制 $number（也可粘贴到网站的搜索框）';
  }

  @override
  String get awTitle => 'AI工作日志';

  @override
  String awSending(int kb) {
    return '正在发送文件（${kb}KB）';
  }

  @override
  String awReceived(String name) {
    return '服务器已收到文件：$name';
  }

  @override
  String get awKept => '已将原件作为凭证保存';

  @override
  String awHeadingsKnown(int count) {
    return '已载入已学习的标题与写法（$count条）';
  }

  @override
  String get awPdfTextTry => '正在确认PDF是否含文字信息';

  @override
  String awPdfTextDone(int count) {
    return '已从PDF文字读取$count行';
  }

  @override
  String get awPdfTextNone => '这是没有文字信息的PDF（扫描件），由AI按图像读取';

  @override
  String awSheetRead(int count) {
    return '已从表格读取$count行';
  }

  @override
  String get awExtractStart => 'AI（第1次）：正在读取明细…';

  @override
  String awExtractDone(int count, int secs) {
    return 'AI（第1次）：已读取$count行（$secs秒）';
  }

  @override
  String awVerifyStart(int count) {
    return 'AI（第2次）：正在对照原件确认$count行…';
  }

  @override
  String awVerifyDone(int secs) {
    return 'AI（第2次）：确认完成（$secs秒）';
  }

  @override
  String get awVerifySkipped => '时间不足，省略第2次确认（所有行标为需确认）';

  @override
  String awCompareDone(int disagree, int added, int dropped) {
    return '已比较两次读取：不一致$disagree行・新增$added行・缺失$dropped行';
  }

  @override
  String awSupplier(String name) {
    return '供应商：$name';
  }

  @override
  String awMatching(int count) {
    return '正在将$count行与商品库对照';
  }

  @override
  String awMatched(int known, int count, int secs) {
    return '对照完成：已登记商品 $known/$count行（至此$secs秒）';
  }

  @override
  String get awNothingRead => '未能读取明细';

  @override
  String awFailed(String message) {
    return '已停止：$message';
  }

  @override
  String get awJudgingHeadings => '正在让AI判断未知列标题的含义';

  @override
  String get awJansByCode => '正在为无JAN的品号查找已记录的JAN';

  @override
  String awJansWeb(int done, int total) {
    return 'AI正在网上查找无JAN品号的JAN $done/$total';
  }

  @override
  String awDone(int count) {
    return '读取完成：$count行';
  }

  @override
  String get rcCategory => '类别（上级 › 下级）';

  @override
  String rcNamesFinding(int done, int total) {
    return '正在网上查找商品名 $done/$total';
  }

  @override
  String rcClassifying(int done, int total) {
    return 'AI正在划分上级・下级类别 $done/$total';
  }

  @override
  String get rcClassifyingCell => '分类中…';

  @override
  String get rcNameWeb => '网络';

  @override
  String rcNameWebHint(String url) {
    return '网上找到的商品名（来源：$url）。如有误请改写';
  }

  @override
  String aiUsageToday(int calls, int documents) {
    return '今日用量：AI $calls次・PDF/图片 $documents件';
  }

  @override
  String awExtractRetry(int count) {
    return 'AI：读取的行太少（$count行），正在重新读取所有行…';
  }

  @override
  String awExtractRetryExpected(int expected) {
    return 'AI：确认发现约$expected行，正在重新读取所有项目…';
  }

  @override
  String get cfCategory => '类别';

  @override
  String get cfAll => '类别：全部';

  @override
  String cfChosen(String names) {
    return '类别：$names';
  }

  @override
  String get cfSearchHint => '按上级・下级类别名查找（例：笔类、圆珠笔）';

  @override
  String get cfClear => '全部取消';

  @override
  String get cfNone => '没有匹配的类别';

  @override
  String get cfHelp => '选择后包含其下所有类别';

  @override
  String get cfUnplaced => '无类别';
}
