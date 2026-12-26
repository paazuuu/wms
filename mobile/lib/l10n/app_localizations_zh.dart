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
  String get brandSubtitle => 'WMS';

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
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行',
    );
    return '$_temp0';
  }

  @override
  String get actionCancel => '取消';

  @override
  String get working => '处理中…';

  @override
  String get actionOk => '确定';

  @override
  String get close => '关闭';

  @override
  String get qcErrorUnconverted => '未转换为本公司商品的行不能合格，请先转换。';

  @override
  String get qcErrorNotSampling => '此验货不是抽检';

  @override
  String get qcErrorNoJan => '所选商品没有JAN';

  @override
  String get qcErrorSerialConvert => '序列号管理的行不能转换，请取消入库后重新入库';

  @override
  String get productMakerRequired => '请输入制造商（商品必须有制造商）';

  @override
  String get errorOffline => '无法连接。请在网络恢复后确认（计数和检品记录保存在设备上）。';

  @override
  String get errorAiCredits =>
      'AI额度（预付费额度或调用上限）已用完，无法用AI读取。请在 Google AI Studio 确认余额与付费设置。Excel、CSV 及含文字的PDF不使用AI也可读取。';

  @override
  String get errorAiKey => 'AI的API密钥无法使用，无法用AI读取。请在 管理 → AI运行状态 进行连接测试。';

  @override
  String get copyAction => '复制';

  @override
  String copiedValue(String value) {
    return '已复制“$value”';
  }

  @override
  String get siUndoBelowZero => '该商品库存已因出库、移动等减少，撤销验货会使库存变为负数。请先确认库存。';

  @override
  String get errUninspectCovered => '此行为计划外入货中已入库的部分。如需撤销，请撤销整个发票导入。';

  @override
  String get errUninspectInvoiced => '此行已与发票导入关联，请先撤销发票导入。';

  @override
  String get errUnplannedNoProducts => '商品库中没有任何商品，无法入库';

  @override
  String get errCoverUnavailable => '要关联的计划外入货已与其他发票关联或已撤销，请重新加载页面。';

  @override
  String get errInvoiceMixedWarehouses => '不同仓库的计划外入货无法用一张发票汇总，请按仓库分别登记。';

  @override
  String get errNoInvoiceNote => '选择“其他”时请填写备注';

  @override
  String get wmErrEmpty => '请输入备忘';

  @override
  String get wmErrLong => '备忘最多4000字';

  @override
  String get wmErrDate => '日历备忘请选择日期';

  @override
  String get ofErrDuplicate => '此文件已出库';

  @override
  String get ofErrNoLines => '没有要出库的行';

  @override
  String get ofErrUndone => '此出库已撤销';

  @override
  String get ppErrPrice => '请输入单价';

  @override
  String get ppErrSupplier => '请选择供货商或输入名称';

  @override
  String get ofErrNotPlanned => '这不是出库计划（已确认或已撤销）';

  @override
  String get ofErrShipDayFuture => '不能用未来日期记为已出库，请选择实际出库日。';

  @override
  String get ofErrNotShipped => '此出库尚未出库';

  @override
  String get ofErrNotEditable => '此出库已出库或已撤销，无法修改内容。如需修改，请先“恢复为出库预定”。';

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
  String rqErrReceiptPrice(String rows) {
    return '有些行没有进货单价（第$rows行）。入库时进货单价为必填（系统管理员可在“必填项设置”中更改）。';
  }

  @override
  String rqErrShipPrice(String rows) {
    return '有些行没有出货单价（第$rows行）。出库和库存外出货时每行单价为必填。请在“修改内容”中填写。';
  }

  @override
  String get rqErrShipRate => '有人民币的行，但未设定汇率（1元=?日元）。请在“货币、汇率”中设定。';

  @override
  String get ocLocked => '已出库：只有系统管理员可以修改费用和凭证。';

  @override
  String get ocErrNegative => '金额不能为负数';

  @override
  String get umErrSelfAdmin => '不能撤销自己的系统管理员权限';

  @override
  String get umErrLastAdmin => '这样会没有系统管理员，无法撤销';

  @override
  String get pcNavDashboard => '仪表板';

  @override
  String get pcNavCases => '订单';

  @override
  String get pcNavShipments => '出库、装箱';

  @override
  String get pcStatusInquiry => '等待回复';

  @override
  String get pcStatusAnswered => '已回复';

  @override
  String get pcStatusReplied => '已发送最终方案';

  @override
  String get pcStatusConfirmed => '已正式下单';

  @override
  String get pcStatusDelivered => '已到货';

  @override
  String get pcStatusClosed => '已完成';

  @override
  String get pcStepInquiry => '下单（询价）';

  @override
  String get pcStepAnswer => '供应商回复';

  @override
  String get pcStepReply => '最终方案（数量调整）';

  @override
  String get pcStepConfirm => '正式下单';

  @override
  String get pcStepDelivery => '到货';

  @override
  String get pcStepShipment => '出库';

  @override
  String get pcStepNote => '备注';

  @override
  String get pcColNo => '序号';

  @override
  String get pcColJan => 'JAN';

  @override
  String get pcColMaker => '厂商';

  @override
  String get pcColProductCode => '型号';

  @override
  String get pcColName => '商品名称';

  @override
  String get pcColNote => '备注';

  @override
  String get pcColWished => '需求数';

  @override
  String get pcColAvailable => '有无';

  @override
  String get pcColAvailableQty => '可供数';

  @override
  String get pcColOfferGap => '差(可供−需求)';

  @override
  String get pcColReply => '终版数';

  @override
  String get pcColConfirmed => '正式下单数';

  @override
  String get pcColDelivered => '到货数';

  @override
  String get pcColDeliveredSoFar => '已到货';

  @override
  String get pcColDeliveredNow => '本次到货';

  @override
  String get pcColDeliveryGap => '差(到货−确定)';

  @override
  String get pcColShipped => '出库数';

  @override
  String get pcColStock => '库存';

  @override
  String get pcColGap => '差';

  @override
  String get pcColQty => '数量';

  @override
  String get pcColPallet => '托盘';

  @override
  String get pcColPalletSize => '尺寸';

  @override
  String get pcColWeight => '重量(kg)';

  @override
  String get pcAvailYes => '有';

  @override
  String get pcAvailNo => '无';

  @override
  String get pcAvailPartial => '部分';

  @override
  String get pcErrOverStock => '超出该订单的库存';

  @override
  String get pcErrCaseClosed => '该采购单已完成（请先重新打开）';

  @override
  String get pcErrNoLines => '没有商品行';

  @override
  String get pcErrShipmentEmpty => '装箱单中没有商品';

  @override
  String get pcErrShipmentNotPlanned => '已出库或已取消，无法修改';

  @override
  String get pcErrFileKind => '无法读取该文件（Excel、CSV、PDF、图片）';

  @override
  String get pcErrNotPermitted => '没有该操作的权限';

  @override
  String get pcSupplier => '供应商';

  @override
  String get pcWarehouse => '到货仓库';

  @override
  String get pcClassCode => '识别码';

  @override
  String get pcClassCodeHelp => '到货地识别号';

  @override
  String get pcWishDate => '制作日';

  @override
  String get pcWishDateHelp => '根据文件名的8位数字自动填写';

  @override
  String pcWishDateShort(String s) {
    return '制作日 $s';
  }

  @override
  String get pcCaseNo => '采购单号';

  @override
  String get pcStatus => '状态';

  @override
  String get pcTotal => '合计';

  @override
  String get pcTitle => '标题';

  @override
  String get pcNote => '备注';

  @override
  String get pcSentAt => '发送时间';

  @override
  String get pcHappenedAt => '日期时间';

  @override
  String get pcCaseHeader => '采购单';

  @override
  String get pcLines => '商品';

  @override
  String pcLinesCount(int n) {
    return '$n行';
  }

  @override
  String pcDaysSince(int n) {
    return '已过$n天';
  }

  @override
  String pcAfterDays(int n) {
    return '+$n天';
  }

  @override
  String pcDeliveredOn(String s) {
    return '到货日 $s';
  }

  @override
  String get pcInquiryHeading => '下单（库存、供货询价）';

  @override
  String get pcComparisonHeading => '需求、回复、确定、到货对比';

  @override
  String get pcComparison => '对比表';

  @override
  String get pcPackingList => '装箱单';

  @override
  String get pcShipNo => '出库编号';

  @override
  String get pcShipDate => '出库日';

  @override
  String get pcDestination => '收货地';

  @override
  String get pcPalletCount => '托盘数';

  @override
  String pcPalletCountN(int n) {
    return '$n个托盘';
  }

  @override
  String pcPalletNo(int n) {
    return '托盘 $n';
  }

  @override
  String pcPalletTotal(int n) {
    return '托盘 $n 小计';
  }

  @override
  String pcAlertsTitle(int n) {
    return '自下单日起$n天以上未出库的商品';
  }

  @override
  String get pcAlertsNone => '没有符合的商品';

  @override
  String get pcAlertsTile => '超35天未出库';

  @override
  String pcAlertQty(String shipped, String target, String held) {
    return '出库 $shipped / $target\n库存 $held';
  }

  @override
  String get pcOpenCases => '进行中的采购单';

  @override
  String get pcStockLines => '待出库库存(行)';

  @override
  String get pcPlannedShipments => '出库计划';

  @override
  String get pcFilterOpen => '进行中';

  @override
  String get pcFilterAll => '全部';

  @override
  String get pcSearchHint => '采购单号、供应商、JAN、型号、名称';

  @override
  String get pcDeliveredRange => '到货日';

  @override
  String get pcClearDates => '清除日期';

  @override
  String get pcNoCases => '没有订单';

  @override
  String get pcNewInquiry => '新建下单';

  @override
  String pcCasesShown(int n) {
    return '$n件';
  }

  @override
  String get pcReorder => '再次订货';

  @override
  String pcReorderAll(int n) {
    return '再次订购当前$n件';
  }

  @override
  String pcReorderAllConfirm(int n, String s) {
    return '将按到货数量再次订购$n个订单（下单日 $s）。';
  }

  @override
  String pcReorderedN(int n) {
    return '已创建$n个订单';
  }

  @override
  String pcReorderOf(String s) {
    return '再订货来源: $s';
  }

  @override
  String get pcSaveInquiry => '保存下单';

  @override
  String get pcNeedSupplier => '请选择供应商';

  @override
  String get pcReadFile => '从文件读取';

  @override
  String get pcAddRow => '添加行';

  @override
  String get pcRemoveRow => '移除';

  @override
  String pcFromFile(String s) {
    return '读取的文件: $s';
  }

  @override
  String get pcLinesEmptyHint => '请读取需求清单（Excel、CSV、PDF）或添加行。';

  @override
  String pcReadDone(int n) {
    return '已读取$n行';
  }

  @override
  String pcReadMatched(int a, int b) {
    return '$a行已对应采购单商品，新增$b行';
  }

  @override
  String get pcReadingTitle => '读取中';

  @override
  String pcReadingElapsed(String s) {
    return '已用 $s（PDF约需1～3分钟）';
  }

  @override
  String get pcCancel => '取消';

  @override
  String get pcSave => '保存';

  @override
  String get pcRecord => '记录';

  @override
  String pcRecordStep(String s) {
    return '记录$s';
  }

  @override
  String get pcStepWhen => '时间';

  @override
  String get pcStepHint => '空白行不会提交。可先用“按上一步填入”再修改。';

  @override
  String get pcDeliveryHint => '输入本次到货数量（累加到之前的到货）。';

  @override
  String get pcFillPrevious => '按上一步填入';

  @override
  String get pcFillRemaining => '按剩余数量填入';

  @override
  String get pcTimeline => '经过';

  @override
  String get pcNoSteps => '尚无记录';

  @override
  String get pcFile => '文件';

  @override
  String get pcExportInquiry => '下单用Excel';

  @override
  String get pcExportComparison => '对比表Excel';

  @override
  String get pcEditHeader => '编辑采购单';

  @override
  String get pcClose => '设为完成';

  @override
  String get pcReopen => '重新打开';

  @override
  String get pcClosedHint => '该采购单已完成。如需记录请从菜单重新打开。';

  @override
  String get pcNoShipments => '没有装箱单';

  @override
  String get pcNewShipment => '新建装箱单';

  @override
  String get pcShipPlanned => '计划出库';

  @override
  String get pcShipShipped => '已出库';

  @override
  String get pcShipCancelled => '已取消';

  @override
  String get pcShipmentHeader => '出库';

  @override
  String pcStockToShip(int n) {
    return '订单库存（$n行）';
  }

  @override
  String get pcNoStock => '没有可出库的库存';

  @override
  String pcLeft(String s) {
    return '剩 $s';
  }

  @override
  String pcAddToPallet(int n) {
    return '装到托盘 $n';
  }

  @override
  String get pcAddPallet => '添加托盘';

  @override
  String get pcRemovePallet => '移除托盘';

  @override
  String get pcPalletCurrent => '装载中';

  @override
  String get pcPalletEmptyHint => '从上方库存点“装载”放入';

  @override
  String get pcSavePlan => '保存计划';

  @override
  String get pcShipNow => '出库';

  @override
  String get pcCancelShipment => '取消计划';

  @override
  String get pcShipConfirmTitle => '确定出库吗？';

  @override
  String pcShipConfirmBody(String day, String qty) {
    return '于 $day 出库合计 $qty，并从各采购单库存中扣除。';
  }

  @override
  String get pcShippedToast => '已出库';

  @override
  String get pcSavedToast => '已保存';

  @override
  String get pcExportPackingXlsx => '下载装箱单（Excel）';

  @override
  String get pcExportPackingPdf => '装箱单（PDF、打印用）';

  @override
  String get pcStepInvoice => '账单与付款';

  @override
  String get pcColUnitPrice => '单价';

  @override
  String get pcColNameEn => '英文名（一般名称）';

  @override
  String get pcColDescriptionEn => 'Description（英文一般名称）';

  @override
  String get pcColAmount => '金额';

  @override
  String get pcInvoiced => '已收到账单';

  @override
  String get pcPaid => '已支付';

  @override
  String get pcInvoiceSection => '账单';

  @override
  String get pcPaymentSection => '支付（汇款）';

  @override
  String get pcInvoicedAt => '收到账单时间';

  @override
  String get pcInvoiceNo => '账单编号';

  @override
  String get pcInvoiceAmount => '账单金额';

  @override
  String get pcInvoiceFile => '账单文件';

  @override
  String get pcPaidAt => '支付时间';

  @override
  String get pcPaidAmount => '支付金额';

  @override
  String get pcPaymentFile => '汇款凭证';

  @override
  String get pcPaidInFull => '按账单金额支付';

  @override
  String get pcNotYet => '未';

  @override
  String get pcNoFile => '无文件';

  @override
  String get pcChooseFile => '选择文件';

  @override
  String get pcReadInvoice => '读取账单';

  @override
  String pcInvoiceRead(int n) {
    return '已读取$n行单价';
  }

  @override
  String get pcUnitPrices => '单价';

  @override
  String pcLinesTotal(String s) {
    return '合计 $s';
  }

  @override
  String get pcEventInvoice => '收到账单';

  @override
  String get pcEventPayment => '已支付（汇款）';

  @override
  String get pcEventCorrection => '修正';

  @override
  String get pcTapToCorrect => '如读取有误，可点击行进行修正（修正前后会记录在经过中）。';

  @override
  String get pcCorrected => '已修正';

  @override
  String pcCorrectLine(int n) {
    return '修正第$n行';
  }

  @override
  String get pcCorrectHint => '只有拥有下单管理权限的人可以修正。修正前内容和原因会记录在经过中。';

  @override
  String get pcCorrectWhy => '修正原因（例：读取错误）';

  @override
  String get pcRemoveLine => '移除此行';

  @override
  String get pcFillEnglish => '用AI填写英文名';

  @override
  String pcEnglishFilled(int n) {
    return '已填写$n个英文名';
  }

  @override
  String pcJanDiffersCase(String a, String b) {
    return '已按型号对应，但文件JAN $a 与采购单JAN $b 不一致';
  }

  @override
  String pcJanWarnings(int n) {
    return '请确认 $n 处JAN不一致（红色行）';
  }

  @override
  String get pcExportShipmentInvoice => '发货发票（Excel）';

  @override
  String get pcPickByCodeHint => '输入/扫描型号或JAN，按回车装载';

  @override
  String pcCodeManyHits(int n) {
    return '有$n件，请缩小范围';
  }

  @override
  String get pcNoneLeft => '没有剩余';

  @override
  String pcPickedToPallet(String name, String qty, int n) {
    return '已将 $name $qty 装到托盘 $n';
  }

  @override
  String get pcStageOrder => '下单';

  @override
  String get pcStageAnswer => '回复';

  @override
  String get pcStageReply => '最终方案＝正式订购';

  @override
  String get pcStageConfirm => '正式下单';

  @override
  String get pcStageInvoice => '请款与付款';

  @override
  String get pcStageDelivery => '到货';

  @override
  String get pcStagePacking => '库存整理（托盘）';

  @override
  String get pcStageShipment => '出库';

  @override
  String get pcStageShipmentInvoice => '制作发票';

  @override
  String get pcStageDone => '完成';

  @override
  String get pcStagePartial => '进行中';

  @override
  String get pcStageNone => '未开始';

  @override
  String get pcOrderFlow => '订单流程';

  @override
  String get pcOrderHeader => '订单';

  @override
  String get pcOrderNo => '订单编号';

  @override
  String pcSuppliersSection(int n) {
    return '供应商（$n家）';
  }

  @override
  String get pcAddSupplier => '添加供应商';

  @override
  String get pcSuppliersAsked => '询价的供应商';

  @override
  String get pcSuppliersAskedHelp => '向每个所选供应商发送同一订购清单';

  @override
  String get pcAskForLines => '询价的商品';

  @override
  String get pcSendInquiry => '创建下单（询价）';

  @override
  String get pcShipmentsSection => '出库、装箱';

  @override
  String get pcNoShipmentsForOrder => '尚无出库';

  @override
  String pcWithOtherOrders(int n) {
    return '与其他$n个订单合并';
  }

  @override
  String get pcDocsSection => '文件';

  @override
  String get pcNoDocs => '尚无文件';

  @override
  String get pcDownload => '下载';

  @override
  String get pcDocOrderSheet => '订购单';

  @override
  String get pcDocComparison => '对比表';

  @override
  String get pcDocPackingList => '装箱单';

  @override
  String get pcDocInvoice => '发票';

  @override
  String get pcDocOther => '文件';

  @override
  String pcDocKept(String kind, int v) {
    return '已保存$kind（v$v）';
  }

  @override
  String pcEventDoc(String kind, int v) {
    return '制作$kind（v$v）';
  }

  @override
  String pcEventPacking(String s) {
    return '库存整理（托盘） $s';
  }

  @override
  String pcEventShipped(String s) {
    return '出库 $s';
  }

  @override
  String get pcEditOrder => '编辑订单';

  @override
  String get pcEditOrderHint => '识别码、仓库、下单日也会同步到各供应商的采购单';

  @override
  String get pcColOrderGap => '差(正式下单−下单)';

  @override
  String get pcPerSupplierHint => '供应商列：可供 / 正式下单';

  @override
  String get pcExtrasTitle => '供应商追加提案（下单中没有的商品）';

  @override
  String get pcWishListFile => '订购清单（原文件）';

  @override
  String get pcOpenOrders => '进行中的订单';

  @override
  String get pcShipmentOrdersDocs => '订单和文件';

  @override
  String get pcColJanFound => 'JAN（按型号）';

  @override
  String get pcTakeFoundJan => '改为此JAN';

  @override
  String get pcTookFoundJanNote => '改为按型号找到的JAN';

  @override
  String get pcJanSrcLibrary => '商品主数据';

  @override
  String get pcJanSrcSupplier => '供应商编码';

  @override
  String get pcJanSrcHistory => '以往确认';

  @override
  String get pcJanSrcCatalog => '厂商目录';

  @override
  String get pcJanSrcWeb => 'AI网络搜索';

  @override
  String get pcJanMissNotFound => '未找到';

  @override
  String get pcJanMissRecent => '近期查找未找到';

  @override
  String get pcJanMissNoCode => '无型号';

  @override
  String get pcJanMissError => '无法搜索';

  @override
  String pcJanMismatch(String jan, String found, String src) {
    return 'JAN $jan 与型号的JAN $found（$src）不一致';
  }

  @override
  String pcJanMismatchBanner(int n) {
    return '有$n个商品的JAN与型号的JAN不一致（红色行）。请点击该行确认并修正。';
  }

  @override
  String get pcFindingJans => '正在按型号确认JAN';

  @override
  String get pcFindingJansHint => '先查商品主数据、供应商编码、目录，剩下的由AI上网搜索（每件约10～20秒）。';

  @override
  String pcFindingJansCount(int a, int b) {
    return '$a / $b 件';
  }

  @override
  String get pcStopHere => '到此停止';

  @override
  String get pcCheckJans => '按型号确认JAN';

  @override
  String pcCheckedJansNote(int n, int bad) {
    return '按型号确认JAN：找到$n件，不一致$bad件';
  }

  @override
  String get pcTakeAllFound => '统一为型号的JAN';

  @override
  String pcTakeAllFoundConfirm(int n) {
    return '将$n个JAN修正为按型号找到的JAN（会记录在修正历史中）。';
  }

  @override
  String get pcOpenInOffice => '用ONLYOFFICE打开（编辑）';

  @override
  String get pcOfficeOpened => '已用ONLYOFFICE打开。保存后会作为新版本返回。';

  @override
  String get pcOfficeNotConfigured => '尚未设置ONLYOFFICE（服务器地址和密钥）';

  @override
  String get pcOfficeFileKind => 'ONLYOFFICE无法打开此格式';

  @override
  String get pcOfficeCannotOpen => '无法打开浏览器';

  @override
  String get pcUploadVersion => '上传新版本';

  @override
  String get catNav => '目录';

  @override
  String get catTitle => '目录';

  @override
  String get catHint => '按年度和厂商存放的厂商目录（PDF、价格表等）。PDF会读取JAN，用于按型号确认JAN。';

  @override
  String get catUpload => '添加目录';

  @override
  String catUploadTitle(int n) {
    return '添加目录（$n件）';
  }

  @override
  String catYear(int n) {
    return '$n年';
  }

  @override
  String get catYearLabel => '年度';

  @override
  String get catMaker => '厂商';

  @override
  String get catAllMakers => '全部厂商';

  @override
  String get catName => '目录名称';

  @override
  String get catFilterHint => '按目录名、厂商筛选';

  @override
  String get catShowHidden => '显示已收起的';

  @override
  String get catNoFiles => '尚无目录。请点击“添加目录”。';

  @override
  String catJans(int n) {
    return 'JAN $n件';
  }

  @override
  String get catNotRead => '未读取JAN';

  @override
  String get catHidden => '已收起';

  @override
  String get catOpen => '打开';

  @override
  String get catReadJans => '读取JAN';

  @override
  String get catReadAgain => '重新读取JAN';

  @override
  String get catEdit => '编辑目录信息';

  @override
  String get catHide => '收起（从列表移除）';

  @override
  String get catUnhide => '恢复到列表';

  @override
  String catKept(String s) {
    return '已保存 $s';
  }

  @override
  String get catReadOnPc => '请在电脑浏览器版读取JAN';

  @override
  String catReading(String s) {
    return '正在读取 $s';
  }

  @override
  String catReadingPages(int page, int pages, int entries) {
    return '$page / $pages 页 、 JAN $entries件';
  }

  @override
  String catReadDone(int n) {
    return '已读取$n个JAN，将用于按型号确认JAN。';
  }

  @override
  String get catReadNotPermitted => '读取JAN需要商品管理权限（文件已保存）';

  @override
  String get catReadJansOnUpload => '读取PDF中的JAN';

  @override
  String get catReadJansOnUploadHint => '提取型号与JAN的对应，用于JAN确认（可能需要数分钟）';

  @override
  String get catSearchTitle => '在目录中搜索';

  @override
  String get catSearchHint => '品名（用空格分隔词语）、型号、JAN';

  @override
  String catHits(int n) {
    return '$n件';
  }

  @override
  String catPage(String s) {
    return '第$s页';
  }

  @override
  String catWebTitle(int n) {
    return '厂商网络目录（$n件）';
  }

  @override
  String get catWebHint => '从厂商网站目录读取（每月重新读取）';

  @override
  String get navGroupOrders => '订单';

  @override
  String get navOrders => '订单列表';

  @override
  String get navOrdersHelp => '每个订单从下单到出库的进度';

  @override
  String get navOrderNewHelp => '读取下单Excel并新建订单';

  @override
  String get navWaitAnswer => '等待回复';

  @override
  String get navWaitAnswerHelp => '供应商尚未回复的订单';

  @override
  String get navWaitConfirm => '待定最终方案';

  @override
  String get navWaitConfirmHelp => '已回复，但尚未决定最终方案（即正式订购）的订单';

  @override
  String get navWaitPay => '等待付款';

  @override
  String get navWaitPayHelp => '已下单但尚未付款的订单';

  @override
  String get navGroupWarehouse => '仓库作业';

  @override
  String get navWaitDelivery => '等待到货';

  @override
  String get navWaitDeliveryHelp => '已下单但尚未到货';

  @override
  String get navPacking => '整理库存、装箱';

  @override
  String get navPackingHelp => '将到货商品装板并创建出库';

  @override
  String get navShipments => '出库、发票';

  @override
  String get navShipmentsHelp => '出库与国内配送发票';

  @override
  String get navGroupLibrary => '资料';

  @override
  String get navDocuments => '文件';

  @override
  String get navDocumentsHelp => '所有订单、回复、发票与装箱单';

  @override
  String get navCatalogsHelp => '网页与PDF目录';

  @override
  String get navDashboardHelp => '今日待办与35天提醒';

  @override
  String get navOrderDetail => '订单';

  @override
  String get navCaseDetail => '供应商';

  @override
  String get navShipmentDetail => '出库';

  @override
  String get navExpand => '展开菜单';

  @override
  String get navCollapse => '收起菜单';

  @override
  String get navFilter => '筛选菜单';

  @override
  String get navMenu => '菜单';

  @override
  String get navSearchHint => '按订单号、型号、JAN、供应商搜索';

  @override
  String get navAllAlerts => '查看全部提醒';

  @override
  String get navAllWarehouses => '全部仓库';

  @override
  String get docsSearchHint => '文件名、订单号、供应商、出库号';

  @override
  String get docsAllVersions => '显示旧版本';

  @override
  String get docsNone => '暂无文件';

  @override
  String docsVersions(int n) {
    return '共$n版';
  }

  @override
  String get orderStepFile => '下单文件';

  @override
  String get orderStepCheck => '核对内容与JAN';

  @override
  String get orderStepSuppliers => '供应商与仓库';

  @override
  String get orderStepSave => '保存';

  @override
  String stepNow(String step) {
    return '当前: $step';
  }

  @override
  String get nextWorkTitle => '下一步';

  @override
  String get nextWorkNone => '目前没有待办';

  @override
  String get nextWorkDone => '该供应商的作业已完成';

  @override
  String get hintInquiry => '导出下单表（Excel①）发给供应商，收到回复（Excel②）后登记';

  @override
  String get hintAnswered => '核对回复与对比表，修改数量并登记最终方案';

  @override
  String get hintReplied => '导出最终方案发给供应商，确认后点击“按最终方案登记为正式订单”即可正式下单';

  @override
  String get hintPay => '收到请款单后记录请款・付款，并确认与到货一致。付款可稍后记录';

  @override
  String get hintWaitDelivery => '收到供应商装箱单后登记到货';

  @override
  String get hintDelivered => '已到货，在仓库装箱出库';

  @override
  String get docSendOrderSheet => '导出下单表（Excel①）';

  @override
  String get docSendComparison => '导出对比表';

  @override
  String get docSendFinalOffer => '导出最终方案';

  @override
  String get docSendPurchaseOrder => '导出正式订单';

  @override
  String get finalOfferHeading => '回复修改（最终方案）';

  @override
  String get purchaseOrderHeading => '正式订单';

  @override
  String get otherRecords => '其他登记:';

  @override
  String packingHint(int n) {
    return '已到货未出库 $n 件';
  }

  @override
  String plannedShipments(int n) {
    return '制作中装箱单 $n 份';
  }

  @override
  String get goPacking => '去装箱';

  @override
  String get docReceived => '收到的文件';

  @override
  String get shipStepPack => '装板';

  @override
  String get shipStepEnglish => '英文名';

  @override
  String get shipSaveFirst => '请先保存为计划，文件才会记录在出库履历中';

  @override
  String get codeSearchTitle => '按型号查找并添加';

  @override
  String get codeSearchHelp =>
      '从商品库、以往订单、厂商目录和网络查询结果中查找。选中后自动填入JAN、厂商、品名（黄色为补充项）。';

  @override
  String get codeSearchHint => '型号的一部分（例: AW-165）';

  @override
  String get codeSearchMaker => '厂商（可选）';

  @override
  String get codeSearchNone => '未找到。添加行后点击“补充缺少的项目”也会在网络上查找。';

  @override
  String get codeSearchAdd => '添加';

  @override
  String get fillMissing => '补充缺少的项目';

  @override
  String fillDone(int jan, int maker, int name) {
    return '已补充: JAN $jan条、厂商 $maker条、品名 $name条';
  }

  @override
  String get fillNothing => '没有可补充的项目';

  @override
  String get saveCompleted => '保存完成文件';

  @override
  String get filledSuffix => '已补充';

  @override
  String filledFrom(String from) {
    return '补充来源: $from';
  }

  @override
  String filledHeading(String field) {
    return '$field（补充）';
  }

  @override
  String get filledFromHeading => '补充来源';

  @override
  String get flowOrderTitle => '订单流程（下单需求 → 发票）';

  @override
  String get flowCaseTitle => '该供应商的流程';

  @override
  String get flowNow => '当前';

  @override
  String get flowSkipped => '已跳过';

  @override
  String stepDoneTitle(String step) {
    return '“$step”已完成';
  }

  @override
  String stepSkippedTitle(String step) {
    return '已跳过“$step”';
  }

  @override
  String nextIs(String step) {
    return '下一步：“$step”';
  }

  @override
  String goRecord(String step) {
    return '下一步：登记$step';
  }

  @override
  String get later => '稍后';

  @override
  String get skipShort => '跳过';

  @override
  String get skipNoFile => '无文件继续（跳过）';

  @override
  String skipTitle(String step) {
    return '跳过“$step”？';
  }

  @override
  String get skipDo => '跳过并继续';

  @override
  String get skipWhen => '记录时间';

  @override
  String get skipNoteDefault => '无文件（电话、口头等）';

  @override
  String get skipAnswer => '无回复文件继续：可供数量按需求数量（已有回复的按回复）登记。';

  @override
  String get skipReply => '无修改继续：最终方案按回复数量登记。';

  @override
  String get skipConfirm => '无正式订单文件继续：按最终方案数量登记为正式下单。';

  @override
  String get skipInvoice => '无发票与转账凭证继续：登记为已付款（无金额）。';

  @override
  String get skipDelivery => '无送货单继续：剩余数量全部登记为已到货。';

  @override
  String get knNav => '商品知识库';

  @override
  String get knNavHelp => '按型号记住的JAN、品名、重量、尺寸';

  @override
  String get knHelp =>
      '按型号查到的JAN、品名、重量、尺寸会被记住，下次直接使用，无需再查目录或网络。缺少的信息按“知识库 → 目录 → 网络（可信网站）”顺序查找并补充。';

  @override
  String get knLookup => '按型号查询';

  @override
  String get knLookupGo => '查询并记住';

  @override
  String get knLookupHint => '每行一个型号（也可“厂商<Tab>型号”或“厂商,型号”）。';

  @override
  String get knMakerAll => '厂商（所有行通用，可选）';

  @override
  String get knLooking => '正在查询型号';

  @override
  String get knLookingHint => '按知识库 → 目录 → 网络的顺序查询（网络每次数条），查到的会被记住。';

  @override
  String knLookupDone(int n, int jan, int weight) {
    return '已查询$n条（JAN $jan条、重量 $weight条）';
  }

  @override
  String get knAdd => '手动登记';

  @override
  String get knTeach => '让系统记住目录或网站';

  @override
  String get knTeachHelp =>
      '电子目录的URL由系统逐页读取；PDF的URL保存到目录区并读取；其他网页在网络查询该厂商时优先参考。';

  @override
  String get knTeachGo => '记住';

  @override
  String get knTaught => '已记住';

  @override
  String get knKindViewer => '电子目录（系统逐页读取）';

  @override
  String get knKindPdf => 'PDF目录（保存到目录区并读取）';

  @override
  String get knKindSite => '网站（网络查询时优先参考）';

  @override
  String get knKindBad => '请输入以 https:// 开头的URL';

  @override
  String get knPdfShelf => 'PDF目录存放处';

  @override
  String get knSearchHint => '型号、JAN、品名、厂商';

  @override
  String get knNoJan => '无JAN';

  @override
  String get knNoWeight => '无重量';

  @override
  String get knNoSize => '无尺寸';

  @override
  String get knWeight => '重量';

  @override
  String get knSize => '尺寸';

  @override
  String get knWeightG => '重量(g)';

  @override
  String get knSizeMm => '尺寸(mm)';

  @override
  String get knWidth => '宽(mm)';

  @override
  String get knDepth => '深(mm)';

  @override
  String get knHeight => '高(mm)';

  @override
  String get knSource => '来源';

  @override
  String get knSourceUrl => '来源URL';

  @override
  String get knUpdated => '更新';

  @override
  String get knVerified => '已确认（手动）';

  @override
  String get knEmpty => '尚无记录。读取订单文件或“按型号查询”后会增加。';

  @override
  String get knSources => '已记住的目录和网站';

  @override
  String get knSourcesEmpty => '暂无';

  @override
  String get knArchive => '不再使用此条';

  @override
  String get knCodeRequired => '请输入型号';

  @override
  String get knYear => '年度';

  @override
  String get knSrcKnowledge => '知识库';

  @override
  String get knSrcManual => '手动（已确认）';

  @override
  String get knSrcOrder => '订单文件';

  @override
  String get knRetry => '重试';

  @override
  String get pkGoodsKg => '商品重量合计';

  @override
  String get pkPalletsKg => '托盘重量合计';

  @override
  String get pkUnweighed => '重量不明的行';

  @override
  String pkUnweighedN(int n) {
    return '重量不明 $n行';
  }

  @override
  String get pkUnitG => '单件重量(g)';

  @override
  String get pkLineKg => '重量(kg)';

  @override
  String get pkGoods => '商品';

  @override
  String pkGoodsCalc(String kg) {
    return '商品 $kg kg（计算）';
  }

  @override
  String get pkNoWeight => '重量不明';

  @override
  String get pkFindWeights => '查询重量';

  @override
  String pkWeightsFound(int found, int asked) {
    return '已查到重量: $found / $asked行';
  }

  @override
  String get pkNetKg => '净重(kg)';

  @override
  String get pkGrossKg => '毛重(kg)';

  @override
  String get pkaNav => '装箱AI';

  @override
  String get pkaHelp =>
      '“装箱负责人（AI）”：把订单或出库的商品分到托盘上。它参考过去的事例、本公司的规定，以及从人工修改中学到的内容提出方案，是否采用由人决定。';

  @override
  String get pkaTabProposals => '方案';

  @override
  String get pkaTabExamples => '案例（订单＋装箱）';

  @override
  String get pkaTabRules => '已学内容・规定';

  @override
  String get pkaSheet => 'AI装箱单方案';

  @override
  String get pkaProposalNo => '方案编号';

  @override
  String get pkaTitle => '标题';

  @override
  String get pkaRulesUsed => '所用规则';

  @override
  String get pkaConstraints => '本次条件';

  @override
  String get pkaConstraintsHint => '例：托盘1100×1100，高度1.5m以内，每托盘500kg以内';

  @override
  String get pkaRationale => 'AI的思路';

  @override
  String get pkaWarning => '请确认';

  @override
  String get pkaEditHint => '如需修改，请修改此文件后通过“用修改后的文件采用”上传。';

  @override
  String get pkaReason => '理由';

  @override
  String pkaEstKg(String kg) {
    return '约${kg}kg';
  }

  @override
  String get pkaProposed => '待定';

  @override
  String get pkaAdopted => '已采用';

  @override
  String get pkaAdoptedChanged => '已采用（有修改）';

  @override
  String get pkaRejected => '未采用';

  @override
  String get pkaNew => '新方案';

  @override
  String get pkaNoProposals => '还没有方案。';

  @override
  String pkaCounts(int pallets, int lines) {
    return '$pallets托盘、$lines行';
  }

  @override
  String pkaRulesUpdated(int n) {
    return '规则已更新为 v$n';
  }

  @override
  String get pkaProposing => 'AI正在参考过去案例和规则制作方案…';

  @override
  String get pkaFromOrder => '从订单';

  @override
  String get pkaFromFile => '从订货文件';

  @override
  String get pkaPickOrderFile => '选择订货文件';

  @override
  String get pkaPickPackingFile => '选择装箱单（必填）';

  @override
  String pkaLinesRead(int n, String qty) {
    return '已读取$n行，共$qty个';
  }

  @override
  String get pkaPropose => '让AI提方案';

  @override
  String get pkaReadingFile => '正在读取文件…';

  @override
  String get pkaNothingRead => '未能读取装箱单的行。';

  @override
  String get pkaAdoptAsk => '按原样采用此方案吗？将作为案例用于下次方案。';

  @override
  String get pkaRejectAsk => '不采用此方案吗？';

  @override
  String get pkaYes => '是';

  @override
  String get pkaReviewing => 'AI正在分析您的修改…';

  @override
  String get pkaSaving => '正在保存…';

  @override
  String get pkaDecided => '已记录决定';

  @override
  String pkaExamplesUsed(int n) {
    return '参考案例$n件';
  }

  @override
  String get pkaSaveXlsx => '保存方案文件（Excel）';

  @override
  String get pkaAdopt => '直接采用';

  @override
  String get pkaAdoptChanged => '用修改后的文件采用';

  @override
  String get pkaReject => '不采用';

  @override
  String get pkaDecideHint =>
      '请保存Excel确认，如有修改请从“用修改后的文件采用”上传。AI会分析差异，加入“已学到的内容”，用于下次方案。';

  @override
  String get pkaDiffTitle => '方案与采用结果的差异';

  @override
  String pkaDiffSummary(int p, int t, int same, int n) {
    return '托盘数 方案$p→采用$t、相同$same种、不同$n种';
  }

  @override
  String get pkaKind => '差异';

  @override
  String get pkaKindMoved => '移到其他托盘';

  @override
  String get pkaKindQty => '数量不同';

  @override
  String get pkaKindAdded => '新增';

  @override
  String get pkaKindRemoved => '移除';

  @override
  String get pkaProposedCol => '方案';

  @override
  String get pkaTakenCol => '采用';

  @override
  String get pkaAiReview => 'AI复盘';

  @override
  String get pkaLessons => '学到的内容';

  @override
  String get pkaExamplesHelp =>
      '将过去的订货文件与其装箱单成套登记后，AI会在类似订单的方案中参考。被采用的方案也会自动成为案例。';

  @override
  String get pkaAddExample => '添加案例';

  @override
  String get pkaAddExampleHelp => '请选择订货文件（可选）和装箱单（必填）。AI读取后作为案例保存。';

  @override
  String get pkaReadAndKeep => '读取并登记';

  @override
  String pkaExampleSaved(int o, int p, int n) {
    return '已登记案例（订单$o行、装箱$p行、$n托盘）';
  }

  @override
  String get pkaNoExamples => '还没有案例。';

  @override
  String get pkaFromProposal => '来自采用的方案';

  @override
  String get pkaUploaded => '已登记';

  @override
  String pkaExampleCounts(int o, int p, int n) {
    return '订单$o行、装箱$p行、$n托盘';
  }

  @override
  String get pkaArchiveExample => '移出案例';

  @override
  String get pkaRulesHelp =>
      '始终遵守的规定。只有在人修改时，或人采用了按AI提出的修改所做的方案时，才会产生新版本。从人工修改中学到的内容会逐条加入上面的“已学到的内容”。';

  @override
  String get pkaEditRules => '编辑';

  @override
  String get pkaSaveMd => '保存MD文件';

  @override
  String get pkaRulesHistory => '历史版本';

  @override
  String get pkaRulesNote => '修改说明';

  @override
  String get pkaEditedByHand => '手动编辑';

  @override
  String get pkaNavLink => '装箱AI（根据订单提出装箱单）';

  @override
  String get pkaNavHelp => 'AI根据订单提出装箱单方案，并从人工修改中学习';

  @override
  String get ivaNav => '发票AI';

  @override
  String get ivaNavHelp => 'AI根据出库提出发票方案，并从人工修改中学习';

  @override
  String get ivaHelp =>
      'AI参考过去的装箱单与发票案例、同一型号以往填写的英文品名、HS编码、原产国、单价，以及根据人工修改完善的规则（MD），为出库提出发票方案。是否采用由人查看文件后决定。';

  @override
  String get ivaTabExamples => '案例（装箱＋发票）';

  @override
  String get ivaSheet => 'AI发票方案';

  @override
  String get ivaProposing => 'AI正在参考过去发票和规则制作方案…';

  @override
  String get ivaReviewing => 'AI正在分析修改之处并更新规则…';

  @override
  String get ivaFromShipment => '从出库';

  @override
  String get ivaFromPacking => '从装箱单文件';

  @override
  String get ivaShipment => '出库';

  @override
  String get ivaPickPackingFile => '选择装箱单';

  @override
  String get ivaPickPackingOptional => '选择装箱单（可选）';

  @override
  String get ivaPickInvoiceFile => '选择发票（必填）';

  @override
  String ivaLinesRead(int n, String qty) {
    return '$n行，共$qty个';
  }

  @override
  String get ivaConstraintsHint => '例：美元计价，FOB，收货人测试商事';

  @override
  String get ivaEditHint => '如需修改，请修改此文件后通过“用修改后的文件采用”上传。';

  @override
  String get ivaDecideHint =>
      '保存Excel并确认。如有修改，请通过“用修改后的文件采用”上传：AI会分析差异写入规则（MD），各型号的英文品名、HS编码下次也会使用。';

  @override
  String get ivaNothingRead => '未能读取发票的行。';

  @override
  String get ivaExamplesHelp =>
      '将过去的装箱单与其发票成套登记后，AI会在类似出库的方案中参考，并参考同一型号的英文品名、HS编码、原产国、单价。被采用的方案也会自动成为案例。';

  @override
  String get ivaAddExampleHelp => '请选择装箱单（可选）和发票（必填）。AI读取后作为案例保存。';

  @override
  String ivaExampleSaved(int p, int i) {
    return '已登记案例（装箱$p行、发票$i行）';
  }

  @override
  String ivaExampleCounts(int p, int i) {
    return '装箱$p行、发票$i行';
  }

  @override
  String get ivaRulesHelp => 'AI提出发票方案时遵循的规则。每次AI分析人工修改后都会生成新版本，也可以手动修改。';

  @override
  String ivaLineCount(int n) {
    return '$n行';
  }

  @override
  String ivaTotal(String amount, String currency) {
    return '合计 $amount $currency';
  }

  @override
  String ivaDiffSummary(int p, int t, int same, int n) {
    return '行数 方案$p→采用$t、相同$same种、差异$n处';
  }

  @override
  String get ivaKindField => '修改项目';

  @override
  String get ivaKindHeader => '修改条件';

  @override
  String get ivaField => '项目';

  @override
  String get ivaHeader => '发票条件';

  @override
  String get ivaHs => 'HS编码';

  @override
  String get ivaOrigin => '原产国';

  @override
  String get ivaUnit => '单位';

  @override
  String get ivaHInvoiceNo => '发票号';

  @override
  String get ivaHDate => '日期';

  @override
  String get ivaHCurrency => '币种';

  @override
  String get ivaHIncoterms => '贸易条件';

  @override
  String get ivaHPayment => '付款条件';

  @override
  String get ivaHShipper => '发货人';

  @override
  String get ivaHConsignee => '收货人';

  @override
  String get ivaHMarks => '唛头';

  @override
  String get ivaHRemarks => '备注';

  @override
  String get ivaAiButton => 'AI发票方案';

  @override
  String get knSrcInvoice => '发票（已采用）';

  @override
  String ivaKnowledgeSaved(int n) {
    return '已将$n种商品的英文品名、HS编码、原产国写入商品知识库';
  }

  @override
  String get tlJustNow => '刚刚';

  @override
  String tlMinutesAgo(int n) {
    return '$n分钟前';
  }

  @override
  String tlHoursAgo(int n) {
    return '$n小时前';
  }

  @override
  String tlDaysAgo(int n) {
    return '$n天前';
  }

  @override
  String tlMonthsAgo(int n) {
    return '$n个月前';
  }

  @override
  String tlYearsAgo(int n) {
    return '$n年前';
  }

  @override
  String tlShowAll(int n) {
    return '全部显示（$n条） →';
  }

  @override
  String get tlShowLess => '只显示最新5条';

  @override
  String get ofcPanelTitle => '编辑文件（ONLYOFFICE）';

  @override
  String get ofcPanelBody =>
      '在本系统中生成的文件（订购需求、对比表、装箱单、发票等）可通过各文件的“用ONLYOFFICE编辑”直接在浏览器中编辑。保存后会作为新版本回到本系统。无需直接打开编辑服务器的地址。';

  @override
  String get ofcStep1 => '生成文件（订单、出库页面）';

  @override
  String get ofcStep2 => '用ONLYOFFICE编辑';

  @override
  String get ofcStep3 => '关闭标签后新版本返回';

  @override
  String ofcConnected(String server) {
    return '已连接（$server）';
  }

  @override
  String ofcUnreachable(String server) {
    return '无法连接编辑服务器（$server）';
  }

  @override
  String get ofcNotConfigured => '编辑服务器尚未设置';

  @override
  String get ofcChecking => '正在确认…';

  @override
  String get ofcUnknown => '无法确认连接';

  @override
  String get ofcEdit => '用ONLYOFFICE编辑';

  @override
  String get ofcView => '用ONLYOFFICE查看';

  @override
  String ofcKeptEdit(String kind, int n) {
    return '已将$kind v$n保存到文件。现在即可编辑';
  }

  @override
  String get ofcHint => 'Excel、Word文件可通过“用ONLYOFFICE编辑”直接编辑（保存后成为新版本）';

  @override
  String get ofcBarNote => '编辑会自动保存。关闭此标签后，将作为新版本回到Chongko的文件中。';

  @override
  String get ofcBarView => '仅查看（不可编辑）。';

  @override
  String get ofcBarBack => '返回Chongko（关闭标签）';

  @override
  String get docsNoneHelp =>
      '在订单页面（订购需求、对比表）和出库页面（装箱单、发票）生成的文件会显示在这里，可用ONLYOFFICE编辑。';

  @override
  String get flowGuideTitle => '从订货到发票的流程';

  @override
  String get flowGuideSub => '各项工作在哪个页面进行（点击前往）';

  @override
  String get flowG1 =>
      '读取订货文件（AI读取型号、数量、JAN、供应商、订货日），或按型号查找制作订货文件。保存后按供应商生成采购单。';

  @override
  String get flowG2 => '在订单页面的“下一步”中制作并发送订货单，读取供应商返回的回复文件。';

  @override
  String get flowG3 => '确认回复的数量（不足部分转向其他供应商），登记正式下单。';

  @override
  String get flowG4 => '读取供应商的账单并记录付款。';

  @override
  String get flowG5 => '记录到货数量（验货）。';

  @override
  String get flowG6 => '将到货商品装到托盘上。装箱AI会参考过去的做法提出装箱单方案。';

  @override
  String get flowG7 => '制作出库，输出装箱单（Excel、PDF），记录出货。';

  @override
  String get flowG8 => '发票AI根据出库提出发票方案。文件可直接用ONLYOFFICE编辑。';

  @override
  String get onStartTitle => '如何开始订货';

  @override
  String get onStartFileTitle => '有订货文件';

  @override
  String get onStartFileBody =>
      '读取Excel、CSV、PDF后，AI会读取型号、数量、JAN、订货日，并根据文件名或文件中的名称选择供应商。';

  @override
  String get onStartFileBtn => '选择文件读取';

  @override
  String get onStartMakeTitle => '没有文件、现在制作';

  @override
  String get onStartMakeBody => '按型号查找并添加商品，补充缺少的项目（JAN、厂商、品名），制作发给供应商的订货文件。';

  @override
  String get onStartMakeBtn => '按型号查找';

  @override
  String get onStartRowBtn => '手动添加行';

  @override
  String get onNextRows => '下一步：请添加商品（读取文件或按型号查找）';

  @override
  String onNextUnknown(String name) {
    return '下一步：请登记供应商“$name”或关联到已登记的供应商';
  }

  @override
  String get onNextSupplier => '下一步：请选择供应商（“添加供应商”）';

  @override
  String get onNextWarehouse => '下一步：请选择收货仓库';

  @override
  String onNextMissing(int n) {
    return '下一步：有$n行JAN为空。可通过“补充缺少的项目”查找（为空也可保存）';
  }

  @override
  String get onNextReady => '准备完毕。保存后按供应商生成采购单，下一步在订单页面制作并发送订货单。';

  @override
  String get supHelp => 'AI会根据文件名或文件中的供应商名选择。不对时点击更改，按×移除。';

  @override
  String supFromFileName(String name) {
    return '根据文件名中的“$name”选择';
  }

  @override
  String supFromContent(String name) {
    return '根据文件中的“$name”选择';
  }

  @override
  String get supManual => '手动选择';

  @override
  String get supNewOne => '在此登记';

  @override
  String get supChange => '更改供应商';

  @override
  String get supNew => '登记新供应商…';

  @override
  String supUnknownName(String name) {
    return '文件名中有“$name”，但尚未登记为供应商。';
  }

  @override
  String supUnknownContent(String name) {
    return '文件中写有供应商“$name”，但尚未登记。';
  }

  @override
  String supRegister(String name) {
    return '登记“$name”并使用';
  }

  @override
  String get supLink => '关联到已登记的供应商';

  @override
  String supLinked(String found, String supplier) {
    return '已将“$found”记为$supplier的称呼';
  }

  @override
  String supRegistered(String name) {
    return '已登记供应商“$name”';
  }

  @override
  String get supRegisterTitle => '登记供应商';

  @override
  String get supRegisterName => '供应商名（正式名）';

  @override
  String get supRegisterNameHelp => '例：新东光通商株式会社';

  @override
  String get supRegisterAlias => '文件中的称呼（简称）';

  @override
  String get supRegisterAliasHelp => '例：新东光（之后文件名含此名称时自动选择）';

  @override
  String get hxNav => 'AI 改进（harness²）';

  @override
  String get hxHelp =>
      'AI 工作时遵守的“规则”（改进 harness）及其改进记录。AI 的结果由机器检查；有问题时，从“步骤（INV）”和“业务知识（DOM）”两个方向提出规则修改，在同一工作上试用，采用问题较少的一方。人采用该结果后，修改后的规则成为下一版（google-research/harness2 的方法）。';

  @override
  String get hxTabRead => '订单文件读取';

  @override
  String get hxTabPacking => '装箱';

  @override
  String get hxTabRuns => '改进记录';

  @override
  String get hxReadRulesHelp =>
      'AI 读取订单文件（需求清单、回复、订单等）时遵守的规则。读取检查（是否读到明细、数量空缺、JAN 校验位、重复行、表中 JAN 漏读）出现问题时，AI 提出规则修改并重新读取。保存该订单后修改成为下一版。也可以手动改写。';

  @override
  String get hxPackingRulesHelp =>
      'AI 装箱建议遵守的规则（与装箱 AI 的规则相同）。建议检查（订单数量与托盘数量、条件重量）出现问题时，AI 提出规则修改并重新建议。采用该建议后修改成为下一版。';

  @override
  String hxClean(String v) {
    return 'AI 检查：没有问题（规则 v$v）';
  }

  @override
  String hxProblems(int n, String v) {
    return 'AI 检查：需要确认 $n 处（规则 v$v）';
  }

  @override
  String hxImproved(String dim, int base, int score) {
    return 'harness²：检查发现问题，已修改规则并重做（采用$dim，问题点 $base → $score）。保存或采用此结果后，修改后的规则成为下一版。';
  }

  @override
  String hxKept(int n) {
    return 'harness²：试了 $n 个规则修改方案，但现有规则效果最好。请确认以下几点。';
  }

  @override
  String get hxNoEdit => 'harness²：存在问题，但没有提出规则修改（判断无需修改）。请确认以下几点。';

  @override
  String get hxDimInv => '步骤（INV）';

  @override
  String get hxDimDom => '业务知识（DOM）';

  @override
  String get hxDimBase => '现有规则';

  @override
  String hxAdopted(int v) {
    return 'AI 规则已更新为 v$v（harness²）';
  }

  @override
  String get hxRunsEmpty => '还没有记录。AI 结果未通过检查时，尝试的修改和选择的方案会记录在这里。';

  @override
  String hxRunAdopted(int v) {
    return '已采用 → 规则 v$v';
  }

  @override
  String get hxRunAdoptedSame => '已采用（规则未变）';

  @override
  String get hxRunPending => '尚未采用';

  @override
  String hxRunScore(int base, int best) {
    return '问题点 $base → $best';
  }

  @override
  String get hxKindRead => '读取';

  @override
  String get hxKindPacking => '装箱';

  @override
  String hxCorrections(int n) {
    return '人工修改的行 $n';
  }

  @override
  String get hxNotTried => '未试';

  @override
  String get hxKeepBase => '无需修改';

  @override
  String get hxAll => '全部';

  @override
  String get hxNavHelp => 'AI 遵守的规则（读取、装箱）及检查出问题时尝试的修改记录';

  @override
  String get stNav => '库存与交货差异';

  @override
  String get stNavHelp => '所有采购单（或一个订单）的库存及订货与交货的差异';

  @override
  String get stHelp =>
      '库存＝到货数减去出库数。同一商品跨采购单合计，展开可看各采购单明细。“订货与交货差异”一目了然地显示未到、部分到货、多到及未订购的商品。';

  @override
  String get stTabStock => '库存（按商品）';

  @override
  String get stTabDiff => '订货与交货差异';

  @override
  String get stAllOrders => '全部采购单';

  @override
  String stForOrder(String no) {
    return '订单 $no';
  }

  @override
  String get stSearch => '按型号、JAN、品名筛选';

  @override
  String get stOnlyInStock => '仅有库存';

  @override
  String get stColProduct => '商品';

  @override
  String get stColOrdered => '订购';

  @override
  String get stColDelivered => '到货';

  @override
  String get stColAwaiting => '未到';

  @override
  String get stColShipped => '出库';

  @override
  String get stColStock => '库存';

  @override
  String get stColPlanned => '计划出库';

  @override
  String get stColFree => '可用';

  @override
  String stTotals(int stock, int awaiting, int n) {
    return '合计：库存 $stock、未到 $awaiting、商品 $n 种';
  }

  @override
  String get stEmpty => '没有符合的商品';

  @override
  String stDiffSummary(
      int waiting, int partial, int over, int extra, int complete) {
    return '未到 $waiting、部分 $partial、多到 $over、未订购 $extra、已齐 $complete';
  }

  @override
  String get stDiffAllDone => '订购的商品已全部到货';

  @override
  String get stShowComplete => '也显示已齐';

  @override
  String get dsWaiting => '未到';

  @override
  String get dsPartial => '部分到货';

  @override
  String get dsComplete => '已齐';

  @override
  String get dsOver => '多到';

  @override
  String get dsExtra => '未订购';

  @override
  String stDiffDetail(int ordered, int delivered, int rest) {
    return '订购 $ordered / 到货 $delivered（剩 $rest）';
  }

  @override
  String get stDiffSection => '订货与交货差异';

  @override
  String get stOpenStock => '查看库存与交货差异';

  @override
  String stDays(int n) {
    return '下单后 $n 天';
  }

  @override
  String get alKindNotDelivered => '未到';

  @override
  String get alKindShort => '部分到货';

  @override
  String get alKindUnshipped => '未出库';

  @override
  String get alGuideNotDelivered =>
      '下单超过35天仍未到货。请先向供应商确认交期（催促）。确定不来时，请“取消剩余”或向其他供应商“重新订购”。';

  @override
  String get alGuideShort =>
      '只到了一部分，可能是供应商漏发或分批发货。请向供应商确认；若剩余不来，请“取消剩余”或“重新订购”。';

  @override
  String get alGuideUnshipped => '已到货但下单超过35天仍未出库。请加入装箱单出库，或备注不出库的原因。';

  @override
  String alRemaining(int n) {
    return '剩 $n';
  }

  @override
  String alOwner(String name) {
    return '负责人 $name';
  }

  @override
  String alLast(String action, String by, String at) {
    return '$action（$by、$at）';
  }

  @override
  String alUntil(String day) {
    return '至 $day';
  }

  @override
  String get alWhat => '处理';

  @override
  String get alActRemind => '已催促供应商（1周后再次提醒）';

  @override
  String get alActWait => '等待至指定日期';

  @override
  String get alActCancelRest => '取消剩余（不会再来）';

  @override
  String get alActReorder => '重新订购';

  @override
  String get alActAccept => '保持现状（已处理）';

  @override
  String get alActNote => '留下备注';

  @override
  String get alActNoteHint => '供应商的回复、原因等';

  @override
  String get alActDone => '已记录处理';

  @override
  String get alActOk => '记录';

  @override
  String get alActName_remind => '已催促';

  @override
  String get alActName_wait => '等待';

  @override
  String get alActName_cancel_rest => '已取消剩余';

  @override
  String get alActName_reorder => '已重新订购';

  @override
  String get alActName_accept => '已处理';

  @override
  String get alActName_note => '备注';

  @override
  String get alHistory => '处理记录';

  @override
  String ntOverdue(int n, int cases, int days) {
    return '【致负责人】有 $n 件商品下单超过35天仍未完成（$cases 个采购单、最久 $days 天）。请在仪表盘决定处理方式。';
  }

  @override
  String get ntSeen => '已确认';

  @override
  String get prepTitle => '商品预查（知识库）';

  @override
  String prepStatus(int jan, int weight, int n) {
    return 'JAN $jan/$n、重量 $weight/$n';
  }

  @override
  String get prepHelp =>
      '在后台按知识库→目录→网络的顺序查询并记住所订商品的JAN、品名、重量、尺寸。读取交货单时从本采购单商品中匹配，更快更准。';

  @override
  String get prepRun => '查询剩余';

  @override
  String prepRunning(int done, int n) {
    return '后台查询中… $done/$n';
  }

  @override
  String get prepStarted => '订单已保存，已在后台开始预查商品';

  @override
  String pcReadMatchedAi(int n) {
    return '与所订商品匹配：$n 行';
  }

  @override
  String rdSent(String name, int kb) {
    return '已发送 $name（$kb KB）';
  }

  @override
  String rdExpect(int n) {
    return '同时发送了本采购单的 $n 件商品作为匹配候选';
  }

  @override
  String get rdWaiting => '正在等待服务器响应';

  @override
  String get rdLogTitle => 'AI 工作日志';

  @override
  String get pcColCodeFound => '型号（由JAN）';

  @override
  String pcExcelRow(int n) {
    return 'Excel 第 $n 行';
  }

  @override
  String pcLineNoShort(int n) {
    return '第 $n 行';
  }

  @override
  String pcUnconfirmedTitle(int n) {
    return '需要确认的行：共 $n 行';
  }

  @override
  String get pcUnconfirmedHelp =>
      '已根据文件中的型号查询JAN（知识库 → 目录 → 网络）并与文件中的JAN比对；型号查不到时，再根据文件中的JAN查询型号并与文件中的型号比对。以下为不一致或均未找到的行（表中为红色）。点击可跳到该行。';

  @override
  String pcUnreadTitle(int n) {
    return '未能读取的 Excel 行：共 $n 行';
  }

  @override
  String pcUnreadRows(String rows) {
    return '第 $rows 行（有型号或JAN但未成为明细）';
  }

  @override
  String get pcVerifyByJan => '正在由JAN确认型号';

  @override
  String get pcVerifyHint =>
      '先按型号查找JAN（知识库、目录、网店（Yahoo!购物），其余由AI上网查找）并与文件中的JAN核对。仅对不一致的行按JAN查找型号。仍未找到的行由更强的AI每行最多查2次（型号、JAN），总共最多3分钟，找不到就放弃。';

  @override
  String get pcReadByTable => '已根据表头直接读取（未使用AI）';

  @override
  String pcVerifyStrong(int n) {
    return '正在用更强的AI重新查找未找到的 $n 行';
  }

  @override
  String get pcReadFromDocs => '从文档（ONLYOFFICE）读取';

  @override
  String get pcFromDocsTitle => '从文档读取';

  @override
  String get pcFromDocsHint =>
      '从文档（在ONLYOFFICE中创建或修改的最新版本）读取。新建时：“在ONLYOFFICE中新建订货表”→ 在ONLYOFFICE中输入并保存（Ctrl+S）→ 回到这里从列表中选择（未显示时请重新载入）。';

  @override
  String get pcFromDocsSearch => '按文件名、订单号或供应商搜索';

  @override
  String get pcFromDocsNone =>
      '还没有可读取的文档（Excel、CSV、PDF、图片）。请从上方“在ONLYOFFICE中新建订货表”或“将电脑中的文件放入文档”开始。';

  @override
  String get pcJanSrcShop => 'Yahoo!购物（Web Services by Yahoo! JAPAN）';

  @override
  String get pcJanMissGaveUp => '更强的AI也未找到';

  @override
  String catLinksGone(int n) {
    return '有 $n 个目录或网站无法访问（页面不存在：404）';
  }

  @override
  String get catLinksGoneHint => '厂商已删除或移动了该页面。请修改网址、收起或删除。';

  @override
  String get catCheckLinks => '检查链接';

  @override
  String get catCheckingLinks => '正在检查…';

  @override
  String get catCheckLinksHint => '访问所有已登记的网络目录和厂商网站，在上方显示页面已不存在（404）的项目。';

  @override
  String catLinksChecked(int n, int gone) {
    return '已检查 $n 个（页面不存在：$gone 个）';
  }

  @override
  String get catGone => '页面不存在（404）';

  @override
  String get catNoAnswer => '无响应（无法确认）';

  @override
  String catSitesTitle(int n) {
    return '厂商官网、产品列表（$n个）';
  }

  @override
  String get catSitesHint => 'AI查找JAN时会先查看该厂商的这些网站';

  @override
  String get catAddUrl => '通过网址添加';

  @override
  String get catAddUrlTitle => '通过网址添加目录';

  @override
  String get catUrl => '网址';

  @override
  String get catUrlKindViewer => '作为网络目录（浏览页）登记并读取JAN（每月重新读取）';

  @override
  String get catUrlKindPdf => '作为PDF目录导入并读取JAN';

  @override
  String get catUrlKindSite => '作为厂商官网、产品列表登记（AI搜索时优先）';

  @override
  String get catUrlBad => '请输入以 https:// 开头的网址';

  @override
  String get catSeries => '主要系列、备注';

  @override
  String get catAddSite => '添加网站';

  @override
  String get catEditSite => '编辑网站';

  @override
  String get catEditWeb => '编辑网络目录';

  @override
  String get catRemove => '删除';

  @override
  String catRemoveConfirm(String name) {
    return '要删除“$name”及从中读取的JAN吗？无法恢复。';
  }

  @override
  String get catAdded => '已添加';

  @override
  String get catFieldAll => '全部';

  @override
  String get catFieldName => '品名';

  @override
  String get catFieldCode => '型号';

  @override
  String get catFieldJan => 'JAN';

  @override
  String get catAllCatalogs => '全部目录';

  @override
  String get pcWorkSheetFile => '订货表';

  @override
  String get pcWorkSheetNew => '在ONLYOFFICE中新建订货表';

  @override
  String get pcWorkDocUpload => '将电脑中的文件放入文档';

  @override
  String get pcReload => '重新载入';

  @override
  String pcWorkDocKept(String name) {
    return '已将“$name”放入文档';
  }

  @override
  String get shColClass => '识别码';

  @override
  String get shColMaker => '厂商';

  @override
  String get shColCode => '型号';

  @override
  String get shColJan => 'JAN码';

  @override
  String get shColOrderQty => '订货数量';

  @override
  String get shColStock => '有无库存';

  @override
  String get shColAvailableQty => '可供数量';

  @override
  String get shColReplyQty => '回复数量';

  @override
  String get shColConfirmedQty => '确定数量';

  @override
  String get shColNote => '备注';

  @override
  String get ivInternalSheet => '明细（内部用）';

  @override
  String get ivColExtra => '其他项目（后台保存）';

  @override
  String get ivTermsTitle => '发票项目';

  @override
  String get ivInvoiceNo => '发票号（空白则为出库编号）';

  @override
  String get ivInvoiceDate => '日期 YYYY-MM-DD（空白则为出库日）';

  @override
  String get ivShipper => '发货人（Shipper）';

  @override
  String get ivConsignee => '收货人（Consignee）';

  @override
  String get ivName => '名称';

  @override
  String get ivAddress => '地址';

  @override
  String get ivTel => '电话';

  @override
  String get ivTransport => '运输与条件';

  @override
  String get ivPortLoading => '装货港';

  @override
  String get ivPortDischarge => '卸货港';

  @override
  String get ivVessel => '航班/船名';

  @override
  String get ivMode => '运输方式（BY AIR / BY SEA / COURIER）';

  @override
  String get ivTerms => '贸易条件（FOB、CIF、EXW 等）';

  @override
  String get ivPayment => '付款方式（T/T 等）';

  @override
  String get ivCurrency => '币种（JPY 等）';

  @override
  String get ivOrigin => '原产国（行中没有时）';

  @override
  String get ivUnit => '单位（行中没有时）';

  @override
  String get ivRemarks => '备注';

  @override
  String get ivSaveDefaults => '今后作为默认（编号和日期除外）';

  @override
  String get ivMake => '生成';

  @override
  String get ivEditTerms => '发票项目';

  @override
  String get ordSheetTitle => '此订单的订货表（ONLYOFFICE）';

  @override
  String get ordSheetIntro =>
      '在 ONLYOFFICE 中制作订货表时，先创建订单：订单获得编号，订货表、询价、发票等文件都作为此订单的文件保存（每个阶段一个，所有版本 v1、v2… 都保留）。';

  @override
  String get ordStartSheet => '开始订单并制作订货表（ONLYOFFICE）';

  @override
  String ordStarted(String no) {
    return '已创建订单 $no（制作中）。正在用 ONLYOFFICE 打开订货表。';
  }

  @override
  String get ordDraft => '制作中';

  @override
  String get ordSheetNone => '还没有订货表。';

  @override
  String ordSheetLatest(int v, String at) {
    return '订货表 v$v（$at）';
  }

  @override
  String get ordSheetHelp =>
      '在 ONLYOFFICE 中输入并关闭标签页，几秒后成为此订单订货表的下一个版本。然后按“读取此订货表”。';

  @override
  String get ordMakeSheet => '制作订货表（ONLYOFFICE）';

  @override
  String get ordOpenSheet => '用 ONLYOFFICE 打开（最新版）';

  @override
  String get ordReadSheet => '读取此订货表';

  @override
  String ordReadVersion(int v) {
    return '已读取订货表 v$v';
  }

  @override
  String get ordDraftClose => '取消制作中的订单';

  @override
  String ordDraftClosed(String no) {
    return '已取消订单 $no（文件保留）';
  }

  @override
  String ordDraftBanner(String no) {
    return '订单 $no 制作中（还没有内容）。请在“新订单”页面继续。';
  }

  @override
  String get ordContinue => '继续制作';

  @override
  String crTitle(int n) {
    return '未交货（$n 行）';
  }

  @override
  String crLine(int c, int d, int r) {
    return '确定 $c、交货 $d、剩余 $r';
  }

  @override
  String get crCancelBtn => '取消未交货';

  @override
  String crDialogTitle(String supplier) {
    return '取消 $supplier 的未交货';
  }

  @override
  String get crDialogHelp => '取消未到的数量：从确定数中扣除，不再等待交货或提醒；修改记录中保留（谁、何时、前→后、原因）。';

  @override
  String get crQty => '取消数';

  @override
  String get crNote => '原因（例：未能按期交货）';

  @override
  String crDone(int n) {
    return '已取消 $n 行';
  }

  @override
  String crCancelled(int n) {
    return '已取消 $n';
  }

  @override
  String get crCompleteBanner => '已全部出货或取消。可以完成此交易（文件和记录保留）。';

  @override
  String get crComplete => '完成';

  @override
  String get crCompleted => '此交易已完成';

  @override
  String get crErrTooMany => '取消数超过剩余（确定数−交货数）';

  @override
  String get ordErrNotDraft => '此订单已不是制作中（已有内容）';

  @override
  String get docCancelNotice => '取消通知';

  @override
  String get docExportPermit => '出口许可通知书';

  @override
  String get docBlAwb => '提单、空运单';

  @override
  String get cnTitle => '取消通知';

  @override
  String cnTo(String name) {
    return '致：$name';
  }

  @override
  String get cnBody => '以下商品未能在交货期限内交货，未交部分予以取消。请确认。';

  @override
  String get cnDate => '日期';

  @override
  String get cnRef => '订单号、采购单号';

  @override
  String get cnReason => '原因';

  @override
  String get cnDelivered => '交货数';

  @override
  String get cnCancelled => '取消数';

  @override
  String get cnWhole => '全部未交';

  @override
  String get cnTotal => '合计';

  @override
  String get tbButton => '全套文件（出口、税务）';

  @override
  String get tbMaking => '正在汇总文件…';

  @override
  String tbDone(int n) {
    return '已汇总文件（$n 个）';
  }

  @override
  String tbDoneMissing(int n, int m) {
    return '已汇总文件（$n 个）。缺少的 $m 个已列在目录中';
  }

  @override
  String get tbSheetIndex => '目录';

  @override
  String get tbSheetSummary => '摘要';

  @override
  String get tbSheetMissing => '缺少的文件';

  @override
  String get tbSheetChanges => '变更记录';

  @override
  String get tbSheetAbout => '关于保存';

  @override
  String get tbColGroup => '分类';

  @override
  String get tbColDoc => '文件';

  @override
  String get tbColDate => '日期';

  @override
  String get tbColParty => '交易方';

  @override
  String get tbColAmount => '金额';

  @override
  String get tbColNumber => '编号';

  @override
  String get tbColFile => '文件';

  @override
  String get tbColWhere => '所属';

  @override
  String get tbColWhen => '时间';

  @override
  String get tbColWho => '谁';

  @override
  String get tbColWhat => '对象';

  @override
  String get tbColField => '项目';

  @override
  String get tbColBefore => '前';

  @override
  String get tbColAfter => '后';

  @override
  String get tbColNote => '备注';

  @override
  String get tbGroupOrder => '订货';

  @override
  String get tbGroupPurchase => '采购';

  @override
  String get tbGroupExport => '出口';

  @override
  String get tbSupplierInvoice => '供应商发票';

  @override
  String get tbPayment => '付款记录';

  @override
  String get tbAbout1 => '此文件汇总了一笔交易（订货～发票）的文件和记录。';

  @override
  String get tbAbout2 => '出口消费税免税、退税需保存海关出口许可通知书（出口证明）及采购账簿和合格发票。原则上保存 7 年。';

  @override
  String get tbAbout3 => '通过邮件等收到的发票以电子形式保存，并可按日期、金额、交易方检索（目录各列）。';

  @override
  String get tbAbout4 => '具体要求请向税理士或税务署确认。';

  @override
  String get tbUploadPermit => '添加出口许可通知书';

  @override
  String get tbUploadBl => '添加提单、空运单';

  @override
  String get tbPermitNo => '许可编号（可选）';

  @override
  String get tbMissingPermit => '尚无出口许可通知书（已出货）';

  @override
  String get unTitle => '到货确认（查找未到货）';

  @override
  String get unHelp => '可按货号或供应商查询订购的商品是否已到货，包括尚未到货的和之后到货的。';

  @override
  String get unButton => '到货确认（未到货）';

  @override
  String get unNone => '没有符合的商品';

  @override
  String unDue(String date) {
    return '确认参考日 $date';
  }

  @override
  String unDaysLeft(int n) {
    return '还有 $n 天';
  }

  @override
  String unDaysOver(int n) {
    return '超过 $n 天';
  }

  @override
  String get unDueToday => '今天';

  @override
  String unAsked(String date, String by, String note) {
    return '备注 $date $by：$note';
  }

  @override
  String get unAsk => '备注';

  @override
  String unAskTitle(String supplier) {
    return '$supplier 的备注';
  }

  @override
  String get unAskNote => '备注（例：电话确认 12/20 到货）';

  @override
  String get unAskUntil => '下次确认日期';

  @override
  String get unAskSave => '保存';

  @override
  String get unAskDone => '已保存备注';

  @override
  String get unNotAsked => '尚未询问';

  @override
  String shipOrderWish(String date) {
    return '制作日 $date';
  }

  @override
  String unOrderedOn(String date) {
    return '订货日 $date';
  }

  @override
  String get shipPeriod => '订单期间';

  @override
  String get shipPeriodAll => '订单期间：全部';

  @override
  String get shSupplier => '供应商';

  @override
  String get shOrderedOn => '制作日';

  @override
  String unMadeOn(String date) {
    return '制作日 $date';
  }

  @override
  String get setNav => '系统设置';

  @override
  String get setNavHelp => '未到货的确认参考天数、AI 密钥等（仅系统管理员）';

  @override
  String get setDueDays => '向供应商确认的参考日（下单日起多少天）';

  @override
  String get setDueDaysHelp => '并非到货日的预告。从最初下单日起超过此天数仍未到货的商品以红色提示。';

  @override
  String get setWarnDays => '剩余多少天变红';

  @override
  String get setSave => '保存';

  @override
  String get setSaved => '设置已保存';

  @override
  String get setOnlyAdmin => '仅系统管理员可使用此页面';

  @override
  String get setRange => '天数超出范围（参考 1～365，变红 0～90）';

  @override
  String get fixMenu => '修正此行';

  @override
  String fixPreferCode(String jan) {
    return '以型号为准（JAN 改为 $jan）';
  }

  @override
  String get fixPreferCodeOff => '以型号为准（尚未找到该型号的 JAN）';

  @override
  String fixPreferJan(String code) {
    return '以 JAN 为准（型号改为 $code）';
  }

  @override
  String get fixPreferJanOff => '以 JAN 为准（尚未找到该 JAN 的型号）';

  @override
  String get fixManual => '按当前内容确认（手动修正）';

  @override
  String get fixRecheck => '用 AI 重新查找此行';

  @override
  String get fixUndo => '撤销（恢复读取的值）';

  @override
  String get fixKindCode => '手动更新：以型号为准';

  @override
  String get fixKindJan => '手动更新：以 JAN 为准';

  @override
  String get fixKindManual => '手动更新：手动修正并确认';

  @override
  String fixWas(String jan, String code) {
    return '读取的值：JAN $jan、型号 $code';
  }

  @override
  String get fixBadge => '手动';

  @override
  String get rcTitle => '正在重新查找此行';

  @override
  String rcStart(String row, String code, String jan) {
    return '重新查找第 $row 行（型号 $code、JAN $jan）';
  }

  @override
  String rcByCode(String code) {
    return '正在用更强的 AI 查找型号 $code 的 JAN、品名、重量、尺寸（目录、网络）';
  }

  @override
  String rcCodeFound(String jan, String src) {
    return '从型号找到 JAN $jan（$src）';
  }

  @override
  String rcCodeMiss(String why) {
    return '未能从型号找到 JAN（$why）';
  }

  @override
  String rcByJan(String jan) {
    return '正在用更强的 AI 查找 JAN $jan 的型号';
  }

  @override
  String rcJanFound(String code, String src) {
    return '从 JAN 找到型号 $code（$src）';
  }

  @override
  String rcJanMiss(String why) {
    return '未能从 JAN 找到型号（$why）';
  }

  @override
  String get rcSame => '型号与 JAN 一致';

  @override
  String get rcDiffer => '型号与 JAN 不一致 — 请在“修正此行”中选择“以型号为准”或“以 JAN 为准”';

  @override
  String get rcNone => '两者都无法确认 — 请手动修正后“确认”';

  @override
  String get rcClose => '关闭';

  @override
  String vfStart(int n) {
    return '检查 $n 行（型号 → JAN → 更强的 AI）';
  }

  @override
  String vfByCode(int n) {
    return '正在从型号查找 JAN（$n 件）';
  }

  @override
  String vfRound(int done, int total) {
    return '已查找 $done/$total 件';
  }

  @override
  String vfByJan(int n) {
    return '正在从 JAN 查找型号未能确认的 $n 行';
  }

  @override
  String vfStrong(int n, String list) {
    return '正在用更强的 AI 重新查找剩余的 $n 行：$list';
  }

  @override
  String vfRowMiss(String row) {
    return '第 $row 行：未找到';
  }

  @override
  String vfRowOk(String row) {
    return '第 $row 行：已确认';
  }

  @override
  String vfDone(int n) {
    return '检查完成（需确认 $n 行）';
  }

  @override
  String get rdTable => '正在读取表格…';

  @override
  String get prSection => '各供应商的单价、折扣率';

  @override
  String get prHelp =>
      '从供应商文件（回复、报价、请款单等）读取的单价、定价、折扣率，仅在变化时记录。最新为当前值，也可查看上次、上上次。';

  @override
  String get prNoQuery => '在上方搜索栏输入型号、JAN、品名，即可显示各供应商的单价、折扣率';

  @override
  String get prEmpty => '此商品尚无供应商单价、折扣率记录';

  @override
  String get prColSupplier => '供应商';

  @override
  String get prColList => '定价';

  @override
  String get prColRate => '折扣率';

  @override
  String get prColUnit => '单位';

  @override
  String get prColOn => '日期';

  @override
  String get prLatest => '最新';

  @override
  String get prPrev => '上次';

  @override
  String get prPrev2 => '上上次';

  @override
  String prOlder(int n) {
    return '$n 次前';
  }

  @override
  String prShowHistory(int n) {
    return '以前 ($n)';
  }

  @override
  String get prHideHistory => '收起';

  @override
  String get prAll => '显示所有变化';

  @override
  String get wipSave => '暂存';

  @override
  String wipSaved(String no) {
    return '已暂存（$no）。可从订单列表的“草稿”继续';
  }

  @override
  String wipRestored(int n) {
    return '已打开暂存的表格（$n 行），可继续修改';
  }

  @override
  String uncheckedAskTitle(int n) {
    return '有 $n 行尚未确认';
  }

  @override
  String get uncheckedAskBody =>
      '若直接保存，订单页面会以红色显示“未处理”（之后可在订单页面的“修改”中修正）。若之后再改，请“暂存”。';

  @override
  String get uncheckedAskWip => '暂存';

  @override
  String get uncheckedAskSave => '直接保存订单';

  @override
  String ordUnchecked(int n) {
    return '有未处理项目（$n 行）';
  }

  @override
  String get ordUncheckedHelp =>
      '这些行在型号和JAN都未确认的情况下保存。请从“选择要修正的行”确认JAN、型号，修改后也会反映到采购单明细。';

  @override
  String get ordUncheckedMark => '未处理';

  @override
  String get ordFixLine => '修改';

  @override
  String ordFixTitle(int no) {
    return '修改第 $no 行';
  }

  @override
  String get ordFixSave => '保存修改';

  @override
  String ordFixed(int n) {
    return '已修改（同时反映到 $n 条采购单明细）';
  }

  @override
  String get oeEditLines => '编辑商品';

  @override
  String oeTitle(String no) {
    return '编辑订单 $no 的商品';
  }

  @override
  String get oeHelp =>
      '修改的型号、JAN、数量也会同步到各供应商的采购单。新增的商品会以“询价”加入每个未关闭的供应商。已入库或已出货的商品（锁标记）无法移除。';

  @override
  String get oeSave => '保存';

  @override
  String oeSaved(int up, int add, int out) {
    return '修改 $up 件、新增 $add 件、移除 $out 件';
  }

  @override
  String get oeNothing => '没有更改';

  @override
  String get oeVerify => '核对 JAN 和型号';

  @override
  String get oeGoodsLocked => '已入库或出货（无法移除）';

  @override
  String get oeErrHasGoods => '已入库或已出货的商品无法移除。';

  @override
  String get orRemove => '删除订单';

  @override
  String orRemoveTitle(String no) {
    return '要删除订单 $no 吗？';
  }

  @override
  String get orRemoveHelp => '将不再需要的订单从列表中移除，并关闭各供应商的采购单。记录会保留，可随时从“已删除的订单”恢复。';

  @override
  String get orRemoveReason => '原因（可选）';

  @override
  String get orRemoveDo => '删除';

  @override
  String get orRemoved => '订单已删除';

  @override
  String get orErrHasGoods => '已有入库或出货的商品，无法删除。已完成的订单请使用“关闭”。';

  @override
  String orRemovedBanner(String date) {
    return '此订单已于 $date 删除，不在列表中显示。';
  }

  @override
  String orRemovedReason(String r) {
    return '原因：$r';
  }

  @override
  String get orRestore => '恢复';

  @override
  String get orRestored => '订单已恢复';

  @override
  String get pcFilterRemoved => '已删除的订单';

  @override
  String get nwMore => '记录或修改其他阶段';

  @override
  String get nwAgainHint => '回复、正式订单、到货等可以多次记录：分批到达时逐批记录，记错时可再次记录同一阶段来修正。';

  @override
  String get nwAllDone => '此供应商的所有阶段均已完成';

  @override
  String ordShowAllLines(int n) {
    return '显示其余 $n 行';
  }

  @override
  String ufMismatch(int n) {
    return 'JAN与按型号查到的JAN不同：$n 行';
  }

  @override
  String ufCodeDiff(int n) {
    return '按JAN查到的型号与文件不同：$n 行';
  }

  @override
  String ufNotFound(int n) {
    return '按型号和JAN均未找到：$n 行';
  }

  @override
  String ufContent(int n) {
    return '文件内容有误（JAN位数、重复）：$n 行';
  }

  @override
  String get ckrButton => '将核对结果保存为Excel';

  @override
  String get ckrTitle => '读取与核对结果';

  @override
  String get ckrSheetAll => '全部行';

  @override
  String get ckrSheetNeeds => '需确认的行';

  @override
  String get ckrFile => '文件';

  @override
  String get ckrAt => '生成时间';

  @override
  String get ckrRows => '行数';

  @override
  String get ckrHow => '核对方法';

  @override
  String get ckrHowText =>
      '判定文件内容（JAN位数、校验位、重复）→ 按型号查询JAN并与文件比对 → 查不到时按JAN查询型号并与文件比对';

  @override
  String get ckrLegend => '黄色：与文件不同、不一致或需确认';

  @override
  String get ckrColNo => 'No';

  @override
  String get ckrColRow => 'Excel行';

  @override
  String get ckrColStatus => '判定';

  @override
  String get ckrColWhy => '分类与原因';

  @override
  String get ckrColCodeFile => '型号（文件）';

  @override
  String get ckrColCodeNow => '型号（当前）';

  @override
  String get ckrColJanFile => 'JAN（文件）';

  @override
  String get ckrColJanNow => 'JAN（当前）';

  @override
  String get ckrColJanFound => 'JAN（按型号查到）';

  @override
  String get ckrColCodeFound => '型号（按JAN查到）';

  @override
  String get ckrColSource => '来源';

  @override
  String get ckrColContent => '内容判定';

  @override
  String get ckrColFix => '人工确认的内容';

  @override
  String get ckrColFilled => '补充的项目';

  @override
  String get ckrOk => '已确认';

  @override
  String get ckrNeeds => '需确认';

  @override
  String get ckrFixed => '已人工确认';

  @override
  String get ckrUnchecked => '未确认（尚未查询）';

  @override
  String get ckrKindContent => '文件内容有误';

  @override
  String get ckrKindMismatch => 'JAN与型号的JAN不同';

  @override
  String get ckrKindCodeDiff => 'JAN对应的型号与文件不同';

  @override
  String get ckrKindNotFound => '均未找到';

  @override
  String nnTitle(int n) {
    return '未找到商品名的行（参考）：$n 行';
  }

  @override
  String get nnHelp =>
      '文件中没有商品名，按型号、JAN在知识库、目录、网络中也未找到。不影响保存。如需要可在商品名栏输入，或用行左侧的“修正此行 → 再次询问AI”重新查找（已查过的型号不会自动重复查询网络）。';

  @override
  String get nnCount => '无商品名';

  @override
  String get ocTitle => '与订单比对';

  @override
  String get ocHelp => '已将读取文件中的型号、JAN与订单商品的型号、JAN比对（不进行网络查询）。点击可跳到该行。';

  @override
  String ocAllSame(int n) {
    return '型号、JAN与订单全部一致（$n 行）';
  }

  @override
  String ocCodeDiff(int n) {
    return '型号与订单不同：$n 行';
  }

  @override
  String ocJanDiff(int n) {
    return 'JAN与订单不同：$n 行';
  }

  @override
  String ocExtra(int n) {
    return '本订单中没有的商品（只在文件中）：$n 行';
  }

  @override
  String ocMissing(int n) {
    return '本订单中、文件里没有的商品：$n 行';
  }

  @override
  String get ocOrder => '订单';

  @override
  String get ocFile => '文件';

  @override
  String ocRowCode(String o, String f) {
    return '型号与订单不同（订单 $o / 文件 $f）';
  }

  @override
  String ocRowJan(String o, String f) {
    return 'JAN与订单不同（订单 $o / 文件 $f）';
  }

  @override
  String get pcAvailNone => '未回复';

  @override
  String get ocButton => '将比对结果保存为Excel';

  @override
  String get ocSheetAll => '比对';

  @override
  String get ocSheetDiff => '有差异的行';

  @override
  String get ocDiffCount => '有差异的行';

  @override
  String get ocColResult => '比对结果';

  @override
  String get ocColCodeOrder => '型号（订单）';

  @override
  String get ocColCodeFile => '型号（文件）';

  @override
  String get ocColJanOrder => 'JAN（订单）';

  @override
  String get ocColJanFile => 'JAN（文件）';

  @override
  String get ocColDiff => '差';

  @override
  String get ocSame => '一致';

  @override
  String get ocResCode => '型号与订单不同';

  @override
  String get ocResJan => 'JAN与订单不同';

  @override
  String get ocResBoth => '型号和JAN均与订单不同';

  @override
  String get ocResExtra => '订单中没有的商品';

  @override
  String get ocResMissing => '文件中没有（未回复）';

  @override
  String get ppButton => '最终方案（正式订购）的建议';

  @override
  String ppTitle(String no) {
    return '$no 、 正式订单建议';
  }

  @override
  String get ppHelp =>
      '根据供应商的回复生成：“有”按需求数量，“部分”按可提供数量，“无”和“未回复”加删除线并分到下方。数量可修改（改为0移到下方，在下方输入数量移到上方）。';

  @override
  String ppOrderSection(int n, String qty) {
    return '要订购的商品：$n 行、共 $qty 个';
  }

  @override
  String ppCancelSection(int n) {
    return '不订购的商品（无、未回复、取消）：$n 行';
  }

  @override
  String get ppSave => '保存为Excel（发给供应商）';

  @override
  String get ppRecord => '登记为正式订单';

  @override
  String get ppRecorded => '已登记为正式订单';

  @override
  String get ppNone => '没有要订购的商品';

  @override
  String get ppWhyYes => '有';

  @override
  String ppWhyPartial(String a, String w) {
    return '部分（可提供 $a / 需求 $w）';
  }

  @override
  String get ppWhyNo => '无';

  @override
  String get ppWhyNone => '未回复';

  @override
  String get ppWhyZero => '已改为0';

  @override
  String get ppWhyHand => '已输入数量';

  @override
  String get ppColQty => '正式订购数';

  @override
  String get ppColWhy => '原因';

  @override
  String get ppCancelHeading => '不订购的商品（取消）';

  @override
  String get ppSheetNote => '部分可提供的商品按可提供数量订购。加删除线的商品不订购。';

  @override
  String get ppOrderedOn => '订购日';

  @override
  String get chButton => '修改正式订单（追加、取消）';

  @override
  String chTitle(String no) {
    return '$no 、 修改正式订单';
  }

  @override
  String get chHelp =>
      '减少数量即取消相应部分（部分取消）；改为0则整件商品取消，加删除线移到下方。也可增加数量或追加商品。不能少于已到货数量。保存后输出修改后的正式订单，若有取消也输出取消通知（均为Excel），并保存在采购单文件中。';

  @override
  String chOrderSection(int n, String qty) {
    return '正式订购的商品：$n 行、共 $qty 个';
  }

  @override
  String chCancelSection(int n) {
    return '已取消的商品：$n 行';
  }

  @override
  String get chAdd => '追加商品';

  @override
  String get chNote => '取消原因（可选，例：赶不上交期）';

  @override
  String get chSave => '保存修改';

  @override
  String get chSaved => '已修改正式订单';

  @override
  String chErrBelow(String code, int n) {
    return '$code 不能少于已到货的 $n';
  }

  @override
  String get chNoChange => '没有修改';

  @override
  String chCancelQty(String n) {
    return '取消 $n';
  }

  @override
  String get chCancelAll => '整件取消';

  @override
  String chUp(String n) {
    return '增加 +$n';
  }

  @override
  String get chAddedRow => '追加';

  @override
  String chCancelledBefore(String n) {
    return '已取消 $n';
  }

  @override
  String get chColNow => '确定数';

  @override
  String get chColDelivered => '已到货';

  @override
  String get chColNew => '正式订购数';

  @override
  String get foButton => '按最终方案登记为正式订单';

  @override
  String get foTitle => '将最终方案登记为正式订单';

  @override
  String foBody(int rows, String total) {
    return '按最终方案的数量登记为正式订单（$rows 行、共 $total 个）。最终方案中为 0 的商品不订购，以删除线列在正式订单下方。正式订单（Excel）会保存，并作为此阶段的文件留存。';
  }

  @override
  String get foDo => '登记';

  @override
  String get foNone => '最终方案中没有要订购的数量';

  @override
  String get foDone => '已将最终方案登记为正式订单，并保存了正式订单';

  @override
  String get foWhyFinal => '按最终方案';

  @override
  String get foWhyZero => '最终方案为 0（不订购）';

  @override
  String get pcMailHint => '也可以读取从 Gmail 下载的邮件（.eml）：将邮件的指示套用到最终方案的数量（即正式订购）。';

  @override
  String pcMailNote(String subject) {
    return '邮件：$subject';
  }

  @override
  String pcMailChanged(int count) {
    return '邮件中提到的商品：$count 项（其余按原计划）';
  }

  @override
  String get pcMailUnmatched => '无法对应到任何商品的指示（请确认）';

  @override
  String pcMailAttachments(String names) {
    return '未读取的附件：$names';
  }

  @override
  String get pcErrMailEmpty => '邮件没有正文';

  @override
  String get lgTitle => '商品台账（内部核对）';

  @override
  String get lgHint => '按商品、按供应商列出从下单到出库的数量，找出对不上的地方和没有着落的商品（遗漏）。仅供内部使用，不对外发送。';

  @override
  String lgSummary(int products, int closed, int red, int yellow) {
    return '商品 $products 件中已完成 $closed 件、需修正 $red 行、需确认 $yellow 行';
  }

  @override
  String get lgAllGood => '没有遗漏，也没有不一致';

  @override
  String get lgOpen => '打开台账';

  @override
  String get lgSaveXlsx => '保存内部核对Excel';

  @override
  String get lgOnlyIssues => '只看需确认';

  @override
  String get lgColSupplier => '供应商';

  @override
  String get lgColState => '状态';

  @override
  String get lgColLevel => '判定';

  @override
  String get lgColCheck => '需确认的内容';

  @override
  String get lgColOwed => '未到货';

  @override
  String get lgColPlanned => '托盘（计划）';

  @override
  String get lgLevelRed => '需修正';

  @override
  String get lgLevelYellow => '需确认';

  @override
  String get lgStAsking => '询价中';

  @override
  String lgStWaiting(String n) {
    return '未到货 $n';
  }

  @override
  String lgStInStock(String n) {
    return '库存 $n（未出库）';
  }

  @override
  String get lgStShipped => '已出库';

  @override
  String get lgStCancelled => '已取消';

  @override
  String get lgStNotOrdered => '未下单';

  @override
  String get lgStNowhere => '未安排';

  @override
  String get lgIsNotAsked => '没有发给任何供应商';

  @override
  String get lgIsNoAnswer => '回复中没有（未回复）';

  @override
  String lgIsShort(String n) {
    return '正式订单比需求数少 $n，且未发给其他供应商';
  }

  @override
  String lgIsOfferedNotOrdered(String n) {
    return '回复可供 $n，但没有下单';
  }

  @override
  String lgIsOverDelivered(String n) {
    return '到货比正式订单多 $n';
  }

  @override
  String lgIsDeliveredNotOrdered(String n) {
    return '未下单的商品到货了 $n';
  }

  @override
  String lgIsOverShipped(String n) {
    return '出库（含托盘计划）比到货多 $n';
  }

  @override
  String get lgIsNoPrice => '没有单价，无法与账单核对';

  @override
  String get lgIsJanMismatch => 'JAN与型号对应的JAN不同';

  @override
  String get lgIsUnconfirmed => '型号或JAN未确认就已保存';

  @override
  String get lgSheetIssues => '需确认';

  @override
  String get lgSheetAll => '全部明细';

  @override
  String get lgSheetTotals => '合计与金额';

  @override
  String get lgSheetChanges => '修改记录';

  @override
  String get lgStage => '阶段';

  @override
  String get lgCount => '数量合计';

  @override
  String get lgOrderedAmount => '正式订单金额（不含税）';

  @override
  String get lgUnpriced => '无单价的行';

  @override
  String get lgBilled => '账单金额';

  @override
  String get lgBillCheck => '账单与订单';

  @override
  String get lgPaid => '付款金额';

  @override
  String get lgPaidCheck => '付款与账单';

  @override
  String get lgMatch => '一致';

  @override
  String get lgNoMatch => '不一致';

  @override
  String get lgCannot => '无法核对';

  @override
  String get lgFile => '商品台账';

  @override
  String get lgInternalMark => '【内部核对】';

  @override
  String get lgChangeAt => '时间';

  @override
  String get lgChangeBy => '操作人';

  @override
  String get lgChangeField => '项目';

  @override
  String get lgChangeBefore => '修改前';

  @override
  String get lgChangeAfter => '修改后';

  @override
  String get lgColCancelled => '已取消';

  @override
  String get shcTitle => '出货文件（PL、INV）的内部核对';

  @override
  String get shcButton => '内部核对Excel';

  @override
  String get shcSheet => '需确认';

  @override
  String get shcInvDetail => 'INV明细';

  @override
  String get shcPlDetail => 'PL明细';

  @override
  String shcNoEnglish(int n) {
    return '有 $n 行商品没有英文名称（INV和PL的品名会是空的）';
  }

  @override
  String shcNoPrice(int n) {
    return '有 $n 行商品没有单价（INV无法计算金额）';
  }

  @override
  String shcNoWeight(int n) {
    return '有 $n 行商品重量不明';
  }

  @override
  String shcBoxNoSize(int n) {
    return '有 $n 个箱子没有完整尺寸（长×宽×高）或重量';
  }

  @override
  String shcBoxGap(String nos) {
    return '箱号不连续（缺少 $nos）';
  }

  @override
  String get shcNoConsignee => '没有填写收货人（TO）';

  @override
  String get shcNoTerms => '贸易条件、运输方式、装货港、卸货港中有空项';

  @override
  String shcTotals(int qty, int boxes, String amount) {
    return 'PL、INV合计：$qty 个、$boxes 箱、金额 $amount';
  }

  @override
  String get shcAllGood => '发送前没有需要修改的地方';

  @override
  String get shcSales => '销售额';

  @override
  String get docAudOut => '对外用';

  @override
  String get docAudIn => '内部用（不发送）';

  @override
  String get docAudReceived => '收到的';

  @override
  String nmFromName(String what) {
    return '从文件名看：$what';
  }

  @override
  String get nmOrder => '订单';

  @override
  String get nmAnswer => '订单回复';

  @override
  String get nmAnswerFix => '订单回复修改';

  @override
  String get nmDelivery => '到货明细';

  @override
  String get nmBill => '账单';

  @override
  String get nmTransfer => '转账凭证';

  @override
  String get nmQuote => '报价单';

  @override
  String get nmPl => 'PL';

  @override
  String get nmInv => 'INV';

  @override
  String get nmPermit => '出口许可通知书';

  @override
  String get nmBl => 'B/L';

  @override
  String nmVersion(int n) {
    return '第 $n 版';
  }

  @override
  String nmRefund(String day) {
    return '$day 付款的退款';
  }

  @override
  String get nmRest => '余款';

  @override
  String nmKindOther(String kind, String step) {
    return '文件名显示为“$kind”，请确认是否为此阶段（$step）的文件';
  }

  @override
  String nmPartyOther(String name, String supplier) {
    return '文件名中的对方“$name”与此供应商“$supplier”不同';
  }

  @override
  String nmOlderVersion(String file) {
    return '与已记录的“$file”相同或更旧';
  }

  @override
  String nmDateOther(String day) {
    return '与订单日期（$day）不同，可能是其他订单的文件';
  }

  @override
  String nmSameCase(String day) {
    return '与订单（$day）日期、对方相同（同一订单）';
  }

  @override
  String get nmBillIsTransfer => '账单栏中选择了转账凭证';

  @override
  String get nmTransferIsBill => '转账凭证栏中选择了账单';

  @override
  String nmBillAmount(String name, String entered) {
    return '文件名金额 $name 与账单金额 $entered 不同';
  }

  @override
  String nmPaidAmount(String name, String entered) {
    return '文件名金额 $name 与付款金额 $entered 不同';
  }

  @override
  String get nmSameDeal => '账单与转账凭证为同一笔交易（金额、对方一致）';

  @override
  String nmRestPaid(String bill, String paid) {
    return '这是余款转账（账单 $bill、本次 $paid）';
  }

  @override
  String nmDealOther(String bill, String paid) {
    return '账单与转账金额不同（账单 $bill、转账 $paid）。如为合并付款或余款，请确认明细';
  }

  @override
  String nmRefundNote(String what) {
    return '这是退款文件（$what）';
  }

  @override
  String nmPermitAmount(String permit, String inv) {
    return '出口许可通知书金额 $permit 与INV合计 $inv 不同';
  }

  @override
  String nmPermitLate(int n) {
    return '出口许可通知书日期与INV相差 $n 天';
  }

  @override
  String get nmPermitOk => '出口许可通知书金额与INV合计一致';

  @override
  String docSameDeal(int n) {
    return '同一订单的文件 $n';
  }

  @override
  String get docSameDealOnly => '仅显示同一订单的文件';

  @override
  String get docSameDealHelp =>
      '文件名中日期、金额、对方相同，只有结尾（账单、转账凭证、PL、INV、出口许可通知书……）不同的文件';

  @override
  String get odTitle => '此到货明细包含的订单（按下单日期）';

  @override
  String odThis(String day, int n) {
    return '$day：$n 行（本订单）';
  }

  @override
  String odOther(String day, int n) {
    return '$day：$n 行（其他订单）';
  }

  @override
  String odNone(int n) {
    return '没有下单日期的行：$n 行';
  }

  @override
  String get odHint =>
      '根据每行的“下单日期”和行备注中的订单号（“BL 10E”中的 10E）区分属于哪个订单。其他订单的行请记录到该订单的到货中。';

  @override
  String odCode(String code) {
    return '（订单号 $code）';
  }

  @override
  String get askTitle => '向AI询问订单';

  @override
  String get askHint => '用已知的信息提问：品番、JAN、品名、供应商、时间等';

  @override
  String get askExample =>
      '例：10月订的 ABC-123 什么时候出货的？／4909999000014 上次的单价是多少？／テスト通商的毛绒玩具哪些还没到？';

  @override
  String get askGo => '提问';

  @override
  String get askAsking => '正在查找订单数据…';

  @override
  String get askSearched => '查找条件';

  @override
  String get askGoTo => '前往查看';

  @override
  String askLines(int n) {
    return '找到 $n 条明细';
  }

  @override
  String askLinesShown(int shown, int total) {
    return '显示前 $shown 条（共 $total 条）';
  }

  @override
  String get askPrices => '以往单价';

  @override
  String get askNothing => '没有找到。请换个品番、JAN、品名或时间再问。';

  @override
  String askNoAi(String reason) {
    return 'AI 无法使用，仅显示按提问中的词语找到的结果（$reason）';
  }

  @override
  String get askAiQuota => 'AI 免费额度已用完';

  @override
  String get askAiNoKey => '未设置 AI 密钥';

  @override
  String get askWidenDays => '该期间内没有找到，因此去掉日期条件查找';

  @override
  String get askWidenSupplier => '该供应商下没有找到，因此去掉供应商条件查找';

  @override
  String get askWidenCodes => '也把品名中的词当作品番查找';

  @override
  String get askCodes => '品番・JAN';

  @override
  String get askWords => '品名词语';

  @override
  String get askSuppliers => '供应商';

  @override
  String get askOrderNos => '订单';

  @override
  String get askShipNos => '出货';

  @override
  String askDays(String range, String on) {
    return '$range（$on）';
  }

  @override
  String get askOnOrder => '下单日期';

  @override
  String get askOnAnswer => '回复日期';

  @override
  String get askOnConfirm => '正式下单日期';

  @override
  String get askOnDelivery => '到货日期';

  @override
  String get askOnInvoice => '请款・付款日期';

  @override
  String get askOnShipment => '出货日期';

  @override
  String get askOnAny => '任一日期';

  @override
  String askNums(
      String wished, String confirmed, String delivered, String shipped) {
    return '希望 $wished・正式 $confirmed・到货 $delivered・出货 $shipped';
  }

  @override
  String askShipLine(String no, String day, String to, String qty) {
    return '$no $day $to $qty 个';
  }

  @override
  String get askPlanned => '计划';

  @override
  String get askNotSent => '未下单';

  @override
  String get askKindOrder => '订单';

  @override
  String get askKindCase => '案件';

  @override
  String get askKindShipment => '出货';

  @override
  String get paiPropose => 'AI 提议装箱';

  @override
  String get paiProposing => 'AI 正在参考以往出货、案例和规则分配托盘…';

  @override
  String get paiNothing => '没有尚未装上托盘的库存';

  @override
  String get paiAskTitle => '让 AI 提议装箱';

  @override
  String paiAskBody(int n, String qty) {
    return '将尚未装上托盘的 $n 个品目（$qty 件），参考以往出货、装箱案例和规则分配到托盘。';
  }

  @override
  String get paiConditions => '本次条件（可选）';

  @override
  String get paiConditionsHint => '例：每托盘不超过500kg・高度150cm以内・重物在下・同一品番放在一起';

  @override
  String get paiGo => '提议';

  @override
  String get paiTitle => 'AI 的提议（未确定）';

  @override
  String get paiSaveHint => '原样或修改后保存，都会记录为采用。AI会分析修改之处，加入“已学到的内容”，用于下次方案。';

  @override
  String paiExamples(int n) {
    return '参考案例 $n 条';
  }

  @override
  String get paiNoExamples => '还没有案例，仅按规则考虑（每次出货都会增加案例）';

  @override
  String paiRules(int v) {
    return '规则 v$v';
  }

  @override
  String get paiUndo => '取消提议';

  @override
  String get paiAgain => '换条件再提议';

  @override
  String get paiAdopted => '已将 AI 的提议原样记录为采用';

  @override
  String paiLearned(int n) {
    return 'AI 会复查修改的 $n 处，用于下次提议';
  }

  @override
  String get paiWarnings => '请确认';

  @override
  String paiFailed(String reason) {
    return 'AI 无法提议：$reason';
  }

  @override
  String paiPallets(int n) {
    return '已分配到 $n 个托盘';
  }

  @override
  String upUnpaid(String amount, String who) {
    return '未付款 $amount日元（$who）';
  }

  @override
  String upUnpaidNoAmount(int n, String who) {
    return '未付款账单 $n 张（$who）';
  }

  @override
  String upUnrecorded(String who) {
    return '已到货，未记录请款和付款（$who）';
  }

  @override
  String upOnly(int n) {
    return '未付款 $n 件';
  }

  @override
  String get upOnlyTip => '只显示有未付款的订单';

  @override
  String get plOffice => '用 ONLYOFFICE 打开装箱单';

  @override
  String get plNeedLines =>
      '把商品装上托盘后，即可下载装箱单或用 ONLYOFFICE 打开（也可以使用\"AI 提议装箱\"）';

  @override
  String ocWrongFile(int n, int total) {
    return '文件的 $total 行中，与本订单商品一致的只有 $n 行。请确认是否选错了其他订单或其他供应商的文件。';
  }

  @override
  String trNotOrdered(int n) {
    return '不订购（数量0・无法供货）$n 行';
  }

  @override
  String trDown(int n) {
    return '比希望减少 $n 行';
  }

  @override
  String trUp(int n) {
    return '比希望增加・追加 $n 行';
  }

  @override
  String get crPickHelp => '请勾选要取消的商品（数量可修改）';

  @override
  String crPicked(int n, int total) {
    return '已选 $n / $total';
  }

  @override
  String get crPickAll => '全选';

  @override
  String get crPickWhole => '只选全部未到货的';

  @override
  String get crPickNone => '取消选择';

  @override
  String get crSearch => '按品番・JAN・品名筛选';

  @override
  String crCancelPicked(int n) {
    return '取消所选 $n 件';
  }

  @override
  String get rpTitle => '最终方案提议';

  @override
  String rpShort(String n) {
    return '缺 $n';
  }

  @override
  String rpMore(String n) {
    return '比希望多 $n';
  }

  @override
  String rpJan(String jan, String found) {
    return 'JAN 不一致（$jan／按品番为 $found）';
  }

  @override
  String rpCode(String code, String found) {
    return '品番不一致（$code／按 JAN 为 $found）';
  }

  @override
  String get rpAdded => '回复中新增的商品（未下单）';

  @override
  String get rpSecAll => '■ 可提供（全数）';

  @override
  String get rpSecShort => '■ 仅部分（数量不足）';

  @override
  String get rpSecNo => '■ 不可提供（删除线，可一起删除）';

  @override
  String get rpSecNone => '■ 未回复（删除线）';

  @override
  String rpSummary(int all, int short, int no, int none) {
    return '可提供 $all 项・仅部分 $short 项・不可提供 $no 项・未回复 $none 项';
  }

  @override
  String get rpSheetNote =>
      '按供应商回复全部接受可提供数量的方案。黄色为少于希望的数量，红色为读取・核对时不一致之处，删除线为不可提供・未回复（下方行可一起删除）。';

  @override
  String get rpColQty => '最终方案（提议）';

  @override
  String get rpColNotes => '不一致・备注';

  @override
  String get rpCardTitle => '最终方案提议（全部接受可提供的）';

  @override
  String get rpCardHelp => '已在表中最终方案填入全部可提供数量（不可提供・未回复为 0）。可直接记录，或修改后记录。';

  @override
  String rpCountAll(int n) {
    return '可提供（全数）$n';
  }

  @override
  String rpCountShort(int n) {
    return '仅部分（不足）$n';
  }

  @override
  String rpCountNo(int n) {
    return '不可提供 $n';
  }

  @override
  String rpCountNone(int n) {
    return '未回复 $n';
  }

  @override
  String rpOdd(int n) {
    return '读取・核对不一致 $n 件';
  }

  @override
  String get rpDownload => '下载提议（Excel）';

  @override
  String get rpOffice => '用 ONLYOFFICE 打开提议';

  @override
  String get rpAccept => '全部接受可提供的（AI 提议）';

  @override
  String get ivChooseAndRead => '选择文件（AI 读取）';

  @override
  String get ivReadAgain => '重新读取';

  @override
  String get ivAutoRead => '选择请款单文件后，AI 会读取并填入单号・金额・日期・单价。如有错误请手动修改。';

  @override
  String get ivByAi => 'AI 读取（如有误请修改）';

  @override
  String get ivPaymentRead => '已读取转账凭证（付款金额・付款日）。如有误请修改。';

  @override
  String get ivPayLater => '稍后付款（仅记录请款）';

  @override
  String get ivPayLaterHelp => '订单列表中会以红色显示为\"未付款\"。付款后请在此记录付款。';

  @override
  String get dropHere => '拖放到此处读取';

  @override
  String get dropBill => '将请款单拖放到此处';

  @override
  String get dropSlip => '将转账凭证拖放到此处';

  @override
  String get dropHint => '除了用按钮选择文件，也可以从文件夹拖放到此框中。';

  @override
  String unRule(int days) {
    return '无法得知剩余部分何时到货。下单日起 $days 天是公司内部向供应商确认的参考日，超过后变红。';
  }

  @override
  String get unWaiting => '尚未到货（下次到货日未定）';

  @override
  String get unPast => '尚未到货（已过参考日，请向供应商确认）';

  @override
  String get unCancelPast => '取消未到货商品';

  @override
  String get unCancelEarly => '在参考日前取消';

  @override
  String get unPickPast => '已选中所有过了参考日仍未到货的商品。供应商答复会发货的请取消勾选。';

  @override
  String get unPickEarly => '尚未到参考日，剩余部分之后可能到货。请只选择现在要取消的商品。';

  @override
  String get dpTitle => '到货核对清单';

  @override
  String get dpFull => '全部到货';

  @override
  String get dpMore => '多于剩余';

  @override
  String get dpSheetNote =>
      '这是正式下单减去已到货后尚未到货的商品清单（并非到货日预告）。请对照送货单填写本次到货数量。黄色为尚未到货，红色为过了确认参考日仍未到货。';

  @override
  String get dpColLeft => '尚未到货数';

  @override
  String get dpColNow => '本次到货';

  @override
  String get dpColState => '状态';

  @override
  String dpHead(int n, String qty) {
    return '尚未到货 $n 项・$qty 件（正式下单 − 已到货）';
  }

  @override
  String get dpSave => '保存到货核对清单（Excel）';

  @override
  String get dpHelp => '送货单到达后，请读取文件或输入本次数量，将分为已到货和尚未到货。';

  @override
  String get dpHelpRead => '送货单与尚未到货数的核对';

  @override
  String dpCountFull(int n) {
    return '全部 $n';
  }

  @override
  String dpCountPart(int n) {
    return '部分 $n';
  }

  @override
  String dpCountNone(int n) {
    return '本次无 $n';
  }

  @override
  String dpCountMore(int n) {
    return '多于剩余 $n';
  }

  @override
  String dpRestWaiting(int n, String due) {
    return '保留 $n 项为尚未到货，下次到货日未定。若过了 $due 仍未到货，将以红色提示。';
  }

  @override
  String dpRestPast(int n) {
    return '尚未到货的 $n 项已过确认参考日，请向供应商确认。';
  }

  @override
  String dpLeftNow(String left, String now, String rest) {
    return '剩余 $left・本次 $now・仍缺 $rest';
  }

  @override
  String get grpNow => '当前状况';

  @override
  String get grpCheck => '核对（内部用）';

  @override
  String get grpContent => '订单内容';

  @override
  String get grpShipDocs => '出货・文件・记录';

  @override
  String get navFoldHint => '点击折叠或展开';

  @override
  String get askFilterTitle => '按货号・下单日期筛选';

  @override
  String get askCodesField => '货号（可多个，用空格或逗号分隔）';

  @override
  String get askFrom => '下单日期 从';

  @override
  String get askTo => '下单日期 至';

  @override
  String get askAnyDay => '不限';

  @override
  String get askClearFilter => '清除筛选';

  @override
  String get askFilterHelp => '不写问题也能查找。货号和下单日期始终保留，可从找到的明细打开订单。';

  @override
  String get askXlsx => '将明细保存为Excel';

  @override
  String get askXlsxName => '订单明细';

  @override
  String get askColOrder => '订单';

  @override
  String get askColCase => '案件';

  @override
  String get askColSupplier => '供应商';

  @override
  String get askColCode => '货号';

  @override
  String get askColName => '品名';

  @override
  String get askColWished => '希望';

  @override
  String get askColConfirmed => '正式';

  @override
  String get askColDelivered => '到货';

  @override
  String get askColShipped => '出货';

  @override
  String get askColPrice => '单价';

  @override
  String get askColShips => '出货记录';

  @override
  String alDays(int n) {
    return '$n天';
  }

  @override
  String alMore(int n) {
    return '显示其余 $n 条';
  }

  @override
  String get askTitleTrial => '向AI询问订单（试用中・仅系统管理员）';

  @override
  String get askFindTitle => '查找订单（货号・下单日期）';

  @override
  String get askFind => '查找';

  @override
  String get askFindHelp =>
      '按货号、下单日期和状态（安排中・未到货・已到货・库存・已出库）查找订单明细。点击某行即可打开该订单。';

  @override
  String trUnanswered(int n) {
    return '未回复（供应商无答复）$n 行';
  }

  @override
  String get trZeroTag => '0・不订购';

  @override
  String get trGoNext => '点击跳到下一行';

  @override
  String get askState => '状态：';

  @override
  String get askStateAny => '全部';

  @override
  String get askStateAsking => '安排中（正式下单前）';

  @override
  String get askStateOwed => '未到货';

  @override
  String get askStateDelivered => '已到货';

  @override
  String get askStateStock => '库存（未出库）';

  @override
  String get askStateShipped => '已出库';

  @override
  String get paiPanelTitle => '由AI分配到托盘';

  @override
  String get paiProposeTop => '请AI提出分配方案';

  @override
  String paiToSort(int n, String qty) {
    return 'AI根据以往出货、案例和规则，将尚未装托的 $n 个品目（共 $qty 件）分配到托盘（品目多时需1～2分钟）。';
  }

  @override
  String paiBusyFor(int n, int s) {
    return 'AI正在分配 $n 个品目… $s 秒';
  }

  @override
  String get paiBusyHint => '请留在此页面，完成后这里会显示各托盘的分配。';

  @override
  String paiPalletSum(int n, String qty) {
    return '$n 个品目・$qty 件';
  }

  @override
  String get paiShowList => '查看（修改）装箱单';

  @override
  String get cbSettingsTitle => '托盘与包装设置';

  @override
  String get cbSettingsSaved => '已保存托盘与包装设置';

  @override
  String get cbMaxHeight => '托盘高度上限（含托盘）';

  @override
  String get cbMaxHeightHelp => 'AI会保持在此高度以下，超出的托盘会自动拆分。';

  @override
  String get cbMaxKg => '单个托盘重量上限';

  @override
  String get cbPalletKg => '托盘自重';

  @override
  String get cbWrapKg => '缠绕膜・打包带等（每托盘）';

  @override
  String get cbPackingKg => '包装材料标准值（每箱，仅需要的商品）';

  @override
  String get cbPackingKgHelp => '在箱子信息中按“＋”即可填入此值。';

  @override
  String get cbBoard => '纸板重量（每平方米）';

  @override
  String get cbBoardHelp => '未填写空箱重量时，按箱子尺寸和此值估算（48×27×23cm 约0.5kg）。';

  @override
  String get cbSave => '保存';

  @override
  String cbSaved(int n) {
    return '已保存 $n 条箱子信息';
  }

  @override
  String get cbTitle => '箱子信息（入数・尺寸・纸箱・包装材料）';

  @override
  String get cbHelp =>
      '每箱重量 = 商品重量（知识库）× 入数 + 空纸箱重量 + 包装材料（仅需要的商品）。纸箱为空时按尺寸估算。填写的值今后优先使用。';

  @override
  String cbCount(int known, int total) {
    return '已知箱子的商品 $known / $total';
  }

  @override
  String cbOnlyMissing(int n) {
    return '仅缺少的商品（$n）';
  }

  @override
  String get cbProduct => '货号・品名';

  @override
  String get cbPcs => '入数';

  @override
  String get cbSize => '箱子尺寸（cm）';

  @override
  String get cbTare => '纸箱（kg）';

  @override
  String get cbPacking => '包装材料（kg）';

  @override
  String get cbCartonKg => '每箱重量';

  @override
  String get cbFrom => '来源';

  @override
  String get cbFromNone => '未知';

  @override
  String get cbFromMeasured => '已填写';

  @override
  String get cbFromWeb => '目录・网络';

  @override
  String get cbFromPl => '以往装箱单';

  @override
  String get cbFromFamily => '同系列';

  @override
  String cbEstimate(String v) {
    return '估$v';
  }

  @override
  String cbPackingStd(String v) {
    return '填入标准包装材料（${v}kg）';
  }

  @override
  String get paiSettings => '托盘与包装设置';

  @override
  String get paiCartons => '箱子信息（入数・尺寸・纸箱）';

  @override
  String paiPlan(String m3, String kg, int n, int h) {
    return '合计约 $m3 m³・$kg kg → 至少 $n 个托盘（高度 $h cm 以内）';
  }

  @override
  String paiPlanKnown(int known, int unknown) {
    return '已知箱子的商品 $known 件・按标准箱估算的商品 $unknown 件';
  }

  @override
  String paiPalletFig(int c, int h) {
    return '约$c箱・高约$h cm';
  }

  @override
  String cbAiLookup(int n) {
    return '用AI查找缺少的（$n 件）';
  }

  @override
  String cbAiFound(int n, int of) {
    return 'AI找到了 $n 个外箱（查找了 $of 件）';
  }

  @override
  String get cbFromEstimate => 'AI估算';

  @override
  String cbAiResult(int n, int e, int of) {
    return '外箱：网上找到 $n 件，AI估算 $e 件（共查 $of 件）';
  }

  @override
  String paiCartonAuto(int n) {
    return '正在查找 $n 件商品的外箱（先查网络，找不到则由AI估算）';
  }

  @override
  String paiCartonAutoDone(int n, int e) {
    return '外箱：网上 $n 件、AI估算 $e 件（可在“外箱”中确认修改）';
  }

  @override
  String get rvNav => '入库（送货单）';

  @override
  String get rvNavHelp => '录入供应商送货单，并把每一行分配到对应的订单（也支持合并送货）';

  @override
  String get rvTitle => '入库（供应商送货单）';

  @override
  String get rvHelp =>
      '即使供应商把多个订单合并送货，也会把送货单的每一行分配到对应订单：写有识别码或订单日期则确定，否则从未交货订单中推测（黄色）。推测之后可确认或改到其他订单。超出或订单外（红色）不计入任何订单。';

  @override
  String get rvNew => '录入送货单';

  @override
  String get rvNone => '尚无入库记录';

  @override
  String get rvSupplier => '供应商';

  @override
  String get rvReceivedOn => '入库日';

  @override
  String get rvDocNo => '送货单号';

  @override
  String get rvPickFile => '选择送货单（Excel・PDF・图片）';

  @override
  String get rvPickFirst => '请先选择供应商';

  @override
  String get rvColProduct => '商品';

  @override
  String get rvColQty => '数量';

  @override
  String get rvColOrderDate => '订单日期（单据）';

  @override
  String get rvColWhere => '属于哪个订单';

  @override
  String get rvSure => '确定';

  @override
  String get rvGuess => '推测';

  @override
  String get rvBasisClassCode => '识别码';

  @override
  String get rvBasisOrderDate => '订单日期';

  @override
  String get rvBasisOnlyOne => '唯一未交货的订单';

  @override
  String get rvBasisExactQty => '数量与未交货一致';

  @override
  String get rvBasisFifo => '从最早的订单开始';

  @override
  String get rvBasisManual => '人工指定';

  @override
  String rvExtra(int n) {
    return '超出 $n（多于订单）';
  }

  @override
  String rvUnknown(int n) {
    return '订单外 $n（不在任何订单中）';
  }

  @override
  String get rvNoteClass => '没有与单据识别码相符的订单';

  @override
  String get rvNoteDate => '没有与单据订单日期相符的订单';

  @override
  String get rvReplan => '重新分配';

  @override
  String get rvSave => '记录入库';

  @override
  String rvSaved(String no) {
    return '已记录 $no';
  }

  @override
  String rvSummary(int lines, int qty, int unsure, int over) {
    return '$lines 行・$qty 个（推测 $unsure・超出/订单外 $over）';
  }

  @override
  String rvCases(int n) {
    return '订单 $n 件';
  }

  @override
  String rvOrderChip(String no, String date) {
    return '$no（$date 订购）';
  }

  @override
  String rvCompare(String wished, String available, String reply,
      String delivered, String left) {
    return '需求 $wished・回复 $available・最终方案 $reply・已到 $delivered・剩余 $left';
  }

  @override
  String rvThis(int n) {
    return '本次 $n';
  }

  @override
  String get rvConfirmGuess => '按此确定';

  @override
  String get rvMove => '改到其他订单';

  @override
  String get rvAssign => '计入订单';

  @override
  String get rvMoveTitle => '属于哪个订单？';

  @override
  String get rvMoveNone => '没有订单在等待此商品';

  @override
  String rvUnsureShort(int n) {
    return '推测 $n';
  }

  @override
  String rvOwedLeft(int n) {
    return '剩余 $n';
  }

  @override
  String get odayFromName => '取自文件名中的日期';

  @override
  String get odayFromFile => '取自文件内的日期（文件名中无日期）';

  @override
  String get odayFromMade => '取自文件的创建日期（文件名和内容中均无日期）';

  @override
  String get odayFromUpload => '上传文件的日期（未找到日期）';

  @override
  String get blNav => '供应商账单';

  @override
  String get blNavHelp => '记录供应商账单，分配到订单，并与到货数、单价和金额核对。付款也在此记录。';

  @override
  String get blTitle => '按供应商的账单';

  @override
  String get blHelp =>
      '供应商可能在一张账单上汇总多个订单。读取后将各行分配到订单（识别码、订单日期或唯一订单为确定，否则为推测：已到货未开票的订单、从最早开始）。账单不计入到货。金额按商品金额分摊到各订单，并显示为各订单的请款与未付。';

  @override
  String get blNew => '记录账单';

  @override
  String get blNone => '暂无账单';

  @override
  String get blDocDate => '账单日期';

  @override
  String get blDocNo => '账单号';

  @override
  String get blAmount => '金额（含税）';

  @override
  String get blDueOn => '付款期限';

  @override
  String get blPickFile => '选择账单文件';

  @override
  String get blColPrice => '单价';

  @override
  String blLinesValue(String v) {
    return '明细合计 $v';
  }

  @override
  String get blTaxExact => '金额＝明细合计';

  @override
  String get blTax10 => '金额＝明细合计＋10%税';

  @override
  String get blTax8 => '金额＝明细合计＋8%税';

  @override
  String blTaxOff(String v) {
    return '金额与明细不符（明细 $v）';
  }

  @override
  String blBeforeGoods(String d, String b) {
    return '货未到先请款（到货 $d・请款 $b）';
  }

  @override
  String blOverOrdered(String o, String b) {
    return '请款多于正式订单（订单 $o・请款 $b）';
  }

  @override
  String blPriceDiffers(String p) {
    return '与订单单价 $p 不同';
  }

  @override
  String blCompare(String o, String d, String b) {
    return '订单 $o・到货 $d・已请款 $b';
  }

  @override
  String get blSave => '保存账单';

  @override
  String blSaved(String no) {
    return '账单 $no 已保存';
  }

  @override
  String get blUnpaid => '未付';

  @override
  String blPaid(String date) {
    return '已付 $date';
  }

  @override
  String get blShares => '各订单分摊';

  @override
  String get blPay => '记录付款';

  @override
  String get blPayOn => '付款日';

  @override
  String get blPayAmount => '付款金额';

  @override
  String get blPayFile => '选择转账凭证';

  @override
  String get blPayOff => '撤销付款';

  @override
  String get blPayRule => '一张账单对应一次付款。分次付款时请输入合计。';

  @override
  String blPayShort(String v) {
    return '付款比请款少 $v';
  }

  @override
  String blUnbilledTitle(int n) {
    return '已到货未请款（$n 件）';
  }

  @override
  String blUnbilledRow(String order, String code, String d, String b) {
    return '$order  $code  到货 $d・已请款 $b';
  }

  @override
  String blFromBill(String no) {
    return '此请款由供应商账单 $no 分摊而来。请在账单页面修改。';
  }

  @override
  String get blOpenBill => '打开账单';

  @override
  String get blManyOrders => '合并多个订单的账单请在“供应商账单”中记录，会按订单分配并分摊。';

  @override
  String get blPickTitle => '选择订单';

  @override
  String get blPickNone => '此商品没有待请款的订单';

  @override
  String blOwed(String n) {
    return '可请款剩余 $n';
  }

  @override
  String get blFreight => '运费';

  @override
  String get blCarry => '上期结转';

  @override
  String blUnpriced(int n) {
    return '$n 行无单价，未计入合计';
  }

  @override
  String get blUnitPieces => '个';

  @override
  String blUnitCases(int n) {
    return '箱（每箱 $n）';
  }

  @override
  String blCasesAuto(String n) {
    return '按个数与订单不符，已按箱计（$n 箱）';
  }

  @override
  String get blFreeItem => '赠品（未订购）';

  @override
  String get blAlsoReceipt => '同时以此单据记录到货';

  @override
  String get blAlsoReceiptHelp => '账单兼交货明细时使用，到货数也计入订单。';

  @override
  String blAlsoReceiptSaved(String no) {
    return '也已记录到货 $no';
  }

  @override
  String blPayRest(String prev, String now) {
    return '已将本次 $now 加到之前付款 $prev（余款）';
  }

  @override
  String blPaySplit(String total) {
    return '转账 $total 多于本账单，也分记到下方所选账单';
  }

  @override
  String blPayWith(String no, String amount) {
    return '$no（$amount）同一笔转账支付';
  }

  @override
  String get blFromText => '已从转账凭证文字读取（未使用AI）';

  @override
  String get rvBasisOrderCode => '注番（订单号）';

  @override
  String get rvBasisNearDate => '订单日期接近';

  @override
  String get rvNoteOrderCode => '没有与单据注番相符的订单';

  @override
  String rvNoteNear(int n) {
    return '已分配给日期相差 $n 天的订单';
  }

  @override
  String rvOrderCode(String code) {
    return '注番 $code';
  }

  @override
  String get pcOrderCode => '注番（供应商订单号）';

  @override
  String get pcOrderCodeHelp => '如 10E。带此注番的单据会分配到此订单。留空则从回复标题【10E】或到货中学习。';

  @override
  String get dblTitle => '重复付款资料';

  @override
  String dblSubtitle(String supplier, String day, String amount) {
    return '$supplier：$day 的请款 $amount 付了两次';
  }

  @override
  String dblFooter(String supplier, String amount) {
    return '重复付款资料 — $supplier $amount';
  }

  @override
  String get dblTwiceAmount => '重复付款金额';

  @override
  String get dblNow => '当前状态';

  @override
  String dblStateRefunded(String day) {
    return '$day 已收到退款 → 差额 0（已解决）';
  }

  @override
  String dblStateTwice(String refunded, String amount) {
    return '尚未退款（已退 $refunded / $amount）';
  }

  @override
  String dblSeeEvidence(String n) {
    return '请看证据 $n';
  }

  @override
  String get dblWhat => '发生了什么';

  @override
  String dblWhat1(String day, String amount, String paidOn) {
    return '$day 的请款单 $amount 已于 $paidOn 付款。';
  }

  @override
  String dblWhat2(String day, String carry, String amount) {
    return '$day 的请款单尚未计入该付款，$carry 作为结转计入请款金额 $amount。';
  }

  @override
  String dblWhat3(String paidOn, String paid, String twice, String goods) {
    return '$paidOn 付了 $paid，因此结转的 $twice 付了两次（实际只需付本次的 $goods）。';
  }

  @override
  String dblWhat4(String day, String amount) {
    return '$day 的供应商请款单显示 $amount（多付）。';
  }

  @override
  String dblWhat5(String day, String amount) {
    return '$day 收到退款 $amount。';
  }

  @override
  String get dblCalc => '计算';

  @override
  String get dblCalcPaid => '已付合计';

  @override
  String get dblCalcBilled => '实际请款合计';

  @override
  String get dblCalcOver => '多付';

  @override
  String get dblCalcRefund => '退款';

  @override
  String get dblCalcLeft => '剩余';

  @override
  String get dblLegend => '颜色说明';

  @override
  String get dblLegendRed => '红：与重复付款有关之处';

  @override
  String get dblLegendBlue => '蓝：第二张请款单及其进货';

  @override
  String get dblLegendYellow => '黄：日期・收款人・已办理（何时・给谁）';

  @override
  String get dblLegendName => '文件名也用相同颜色加框。';

  @override
  String get dblFlow => '流程';

  @override
  String get dblFlowHelp => '从左到右。编号为证据编号。';

  @override
  String get dblFlowBill1 => '收到请款单';

  @override
  String get dblFlowPay1 => '第一次付款';

  @override
  String dblFlowBill2(String carry, String goods) {
    return '收到请款单，未计入之前的付款：结转 $carry ＋ 本次 $goods';
  }

  @override
  String dblFlowPay2(String twice) {
    return '按请款金额付款 → 结转的 $twice 第二次付款';
  }

  @override
  String get dblFlowOver => '供应商请款单显示多付';

  @override
  String get dblFlowRefund => '供应商退款';

  @override
  String dblEvidence(String n) {
    return '证据 $n';
  }

  @override
  String get dblWhere => '在哪里重复了';

  @override
  String dblWhere1(String evidence) {
    return '第二张请款单（$evidence）尚未计入之前的付款，已付金额仍留在结转中。';
  }

  @override
  String dblWhere2(String day, String goods) {
    return '付款时若注意到“结转部分已付”，$day 的请款单只需付本次的 $goods。';
  }

  @override
  String get dblNoFile => '没有此文件';

  @override
  String dblEvBill(String day, String amount) {
    return '$day 的请款单（$amount）';
  }

  @override
  String dblEvBillCarry(String day, String amount) {
    return '$day 的请款单（$amount，含结转）';
  }

  @override
  String dblEvPay1(String day, String amount) {
    return '$day 的转账（$amount，第一次付款）';
  }

  @override
  String dblEvPay2(String day, String amount) {
    return '$day 的转账（$amount，连同结转一起付）';
  }

  @override
  String dblEvOver(String day, String amount) {
    return '$day 的请款单（$amount，多付）';
  }

  @override
  String dblEvRefund(String day) {
    return '$day 的请款单（收到退款后）';
  }

  @override
  String get dblFileName => '文件名';

  @override
  String get dblNoImage => '此格式的文件无法显示为图像';

  @override
  String get dblLook => '查看要点';

  @override
  String dblOnPage(String n) {
    return '（第 $n 页）';
  }

  @override
  String get dblNoBoxes => '不知道写在何处，因此未加框。读取的值：';

  @override
  String dblFPayDay(String day) {
    return '指定日 $day';
  }

  @override
  String dblFDocDate(String day) {
    return '请款日 $day';
  }

  @override
  String get dblFPayee => '收款人（供应商）';

  @override
  String get dblFStatus => '办理状况（已办理）';

  @override
  String dblFSent(String v) {
    return '转账金额 $v';
  }

  @override
  String get dblNoteOnce => '第一次';

  @override
  String dblNoteTwice(String amount, String day) {
    return '其中 $amount 已于 $day 付过 → 第二次';
  }

  @override
  String dblFAmount(String v) {
    return '请款金额 $v';
  }

  @override
  String dblNoteFirstPaid(String day, String evidence) {
    return '已于 $day 全额付款 $evidence';
  }

  @override
  String dblNoteCarryPlus(String carry, String goods) {
    return '结转 $carry ＋ 本次 $goods';
  }

  @override
  String get dblNoteOver => '多付';

  @override
  String get dblNoteLeft => '差额';

  @override
  String dblFPrev(String v) {
    return '上期请款金额 $v';
  }

  @override
  String dblNoteBillOf(String day) {
    return '$day 的请款';
  }

  @override
  String dblFReceived(String v) {
    return '已收金额 $v';
  }

  @override
  String get dblNoteNotIn => '之前的付款尚未计入';

  @override
  String get dblNoteSum => '已付合计';

  @override
  String get dblNoteRefund => '供应商退款';

  @override
  String dblFCarry(String v) {
    return '结转金额 $v';
  }

  @override
  String get dblNoteStillCarried => '已付部分仍在结转中';

  @override
  String dblFPurchase(String v) {
    return '本次进货 $v';
  }

  @override
  String dblFTax(String v) {
    return '消费税 $v';
  }

  @override
  String dblFPayment(String v) {
    return '入账 $v';
  }

  @override
  String dblCardTwice(String amount, String day) {
    return '重复付款 $amount（$day 的请款付了两次）';
  }

  @override
  String dblCardWarn(String carry, String day, String toPay) {
    return '结转 $carry 已随 $day 的请款单付过。本次应付 $toPay';
  }

  @override
  String dblCardRefunded(String amount, String day) {
    return '重复付款 $amount 已于 $day 退款';
  }

  @override
  String dblCardRefunding(String refunded, String amount) {
    return '已退款 $refunded / $amount';
  }

  @override
  String get dblMake => '生成资料';

  @override
  String get dblMaking => '正在生成资料…';

  @override
  String get dblListTitle => '重复付款';

  @override
  String dblPayNote(String already, String toPay) {
    return '结转 $already 已付，已改为 $toPay';
  }

  @override
  String get blNoPayNeeded => '无需付款';

  @override
  String blOverPaid(String v) {
    return '多付 $v（供应商应退还）';
  }

  @override
  String get aikTitle => 'AI（Gemini）密钥';

  @override
  String get aikHelp =>
      '密钥在服务器上加密保存，登记后只显示名称和最后4个字符。费用上限在 Google AI Studio 的“费用上限”中设置。此栏仅系统管理员可用。';

  @override
  String get aikAdd => '登记密钥';

  @override
  String aikReadingNow(String name) {
    return '读取用密钥：$name';
  }

  @override
  String aikLookupNow(String name) {
    return '尺寸・重量查询用密钥：$name';
  }

  @override
  String get aikServerKey => '服务器的密钥（GEMINI_API_KEY）';

  @override
  String get aikSameAsReading => '与读取相同的密钥';

  @override
  String get aikBackToServer => '改回服务器的密钥';

  @override
  String get aikLookupSame => '与读取相同';

  @override
  String get aikNone => '尚未登记密钥';

  @override
  String get aikInReading => '读取使用中';

  @override
  String get aikInLookup => '查询使用中';

  @override
  String get aikTierFree => '免费额度';

  @override
  String get aikTierPaid => '付费';

  @override
  String get aikTierUnknown => '类别不明';

  @override
  String aikModel(String model) {
    return '模型：$model';
  }

  @override
  String aikLast(String at, String result) {
    return '最近一次调用 $at：$result';
  }

  @override
  String get aikLastOk => '成功';

  @override
  String get aikErrQuota => '已达上限或次数用完';

  @override
  String get aikErrAuth => '密钥无效（认证错误）';

  @override
  String get aikErrOverload => '繁忙';

  @override
  String get aikErrNetwork => '通信错误';

  @override
  String get aikErrNoKey => '没有密钥';

  @override
  String get aikErrOther => '错误';

  @override
  String aikDay(String calls, String failed) {
    return '24小时：$calls 次（失败 $failed 次）';
  }

  @override
  String get aikPing => '连接测试';

  @override
  String aikPingOk(String model, String ms) {
    return '连接成功（$model・$ms 毫秒）';
  }

  @override
  String aikPingNg(String reason) {
    return '无法连接：$reason';
  }

  @override
  String get aikUseReading => '用于读取';

  @override
  String get aikUseLookup => '用于查询';

  @override
  String get aikEdit => '编辑';

  @override
  String get aikRetire => '删除';

  @override
  String aikRetireAsk(String name) {
    return '要删除“$name”吗？服务器上保存的密钥也会被清除，无法恢复。如果正在使用，读取将改回服务器的密钥，查询将改回读取的密钥。';
  }

  @override
  String get aikAddTitle => '登记密钥';

  @override
  String get aikEditTitle => '编辑密钥';

  @override
  String get aikFLabel => '名称';

  @override
  String get aikFKey => 'API 密钥';

  @override
  String get aikFNewKey => '新密钥（仅在更换时填写）';

  @override
  String get aikFTier => '类别';

  @override
  String get aikFModel => '模型（留空则用通常的模型）';

  @override
  String get aikFNote => '备注';

  @override
  String get aikFPurpose => '用途';

  @override
  String get aikPurposeReading => '读取文件';

  @override
  String get aikPurposeLookup => '尺寸・重量查询';

  @override
  String get aikFUse => '立即用于此用途';

  @override
  String get aikNeedLabel => '请输入名称';

  @override
  String get aikBadKey => '这不像 API 密钥（20个字符以上、无空格）';

  @override
  String get aikKeyNote => '保存后不再显示密钥。请不要贴到聊天或邮件中。';

  @override
  String get aikSave => '保存';

  @override
  String get aikCancel => '取消';

  @override
  String get aikSaved => '已保存';

  @override
  String get aikSwitched => '已切换';

  @override
  String get aikRetired => '已删除';

  @override
  String aikLoadFailed(String message) {
    return '无法读取密钥：$message';
  }

  @override
  String aikSpareNow(String name) {
    return '备用密钥：$name';
  }

  @override
  String get aikNoSpare => '无';

  @override
  String get aikSpareHelp =>
      '当前密钥出错、达到上限或无效时，会立即用备用密钥重新处理。10分钟后再次尝试原密钥。连接测试不使用备用密钥。';

  @override
  String get aikIsSpare => '备用';

  @override
  String get aikMakeSpare => '设为备用';

  @override
  String get aikUnspare => '取消备用';

  @override
  String get aikTripped => '出错或受限中（10分钟）';

  @override
  String aikSpareInUse(String name, String spare) {
    return '$name 出错或受限，目前正在使用备用密钥 $spare';
  }

  @override
  String get aikSpareSet => '已更改备用密钥';

  @override
  String dblFMemo(String note) {
    return '手写备注「$note」';
  }

  @override
  String dblFMemoBeside(String note, String v) {
    return '手写备注「$note」（$v 那一行）';
  }

  @override
  String dblNoteWritten(String note) {
    return '备注「$note」';
  }

  @override
  String dblNoteNamesPay1(String day, String ev) {
    return '＝ $day 的第 1 次汇款 $ev';
  }

  @override
  String dblNoteNamesPay2(String day, String ev) {
    return '＝ $day 的第 2 次汇款 $ev';
  }

  @override
  String dblWhatNotes(String day, String notes) {
    return '供应商 $day 的请款单上手写着 $notes。';
  }

  @override
  String dblWhatNotesBoth(String day, String notes) {
    return '供应商 $day 的请款单上手写着 $notes。供应商也收到了两次汇款。';
  }

  @override
  String dblCardNote(String day, String note, String amount) {
    return '$day 请款单上的手写: 「$note」 $amount';
  }

  @override
  String get pckSetAside => '标记为无问题';

  @override
  String get pckSetAsideTitle => '将此疑点标记为无问题？';

  @override
  String get pckSetAsideHelp => '仅在确认不是重复付款时使用。写下理由便于日后查看。';

  @override
  String get pckSetAsideNote => '理由（可选）';

  @override
  String get pckSetAsideDone => '已标记为无问题';

  @override
  String get pckClear => '重复付款检查：无问题';

  @override
  String get pckFailed => '无法进行重复付款检查';

  @override
  String get pckFoundTitle => '疑似重复付款';

  @override
  String get pckFoundHelp => '已检查刚登记的单据。可在下方立即生成资料（经过、计算、各单据要看的位置）。';

  @override
  String get pckClose => '关闭';

  @override
  String pckRefunded(String amount, String day) {
    return '多付的 $amount 已于 $day 退回';
  }

  @override
  String pckSameWarn(String day, String amount) {
    return '同一张请款单（$day・$amount）登记了 2 次。只需支付一次';
  }

  @override
  String pckSameTwice(String day, String amount) {
    return '同一张请款单（$day）疑似支付了 2 次 $amount';
  }

  @override
  String pckOverTwice(String day, String amount, String due) {
    return '$day 的请款单疑似多付了 $amount（应付 $due）';
  }

  @override
  String pckSupplierTwice(String day, String amount) {
    return '供应商 $day 的单据显示多付了 $amount';
  }

  @override
  String pckSubCarryWarn(String supplier, String day, String amount) {
    return '$supplier　$day 的请款 $amount 有被支付 2 次的风险（尚未支付）';
  }

  @override
  String pckSubSame(String supplier, String day, String amount) {
    return '$supplier　同一张请款单（$day・$amount）有 2 件';
  }

  @override
  String pckSubOver(String supplier, String day, String amount) {
    return '$supplier　$day 的请款单多付了 $amount';
  }

  @override
  String pckSubSupplier(String supplier, String day, String amount) {
    return '$supplier　供应商 $day 的单据显示多付了 $amount';
  }

  @override
  String get pckAtRisk => '有重复支付风险的金额';

  @override
  String pckStateWarn(String toPay) {
    return '尚未支付 → 只需支付 $toPay';
  }

  @override
  String get pckStateWarnSame => '尚未支付 → 第 2 件不要支付';

  @override
  String pckHowNo(String no) {
    return '相同的请款单号 $no';
  }

  @override
  String get pckHowFile => '相同的文件';

  @override
  String get pckHowDayAmount => '相同的日期和金额';

  @override
  String pckWhatCarryWarn(String toPay) {
    return '尚未支付。本次只需支付 $toPay（结转部分不再支付）。';
  }

  @override
  String pckWhatSame1(String day, String amount) {
    return '登记了 $day 的请款单 $amount。';
  }

  @override
  String pckWhatSame2(String how) {
    return '同一张请款单又登记了一次（$how）。';
  }

  @override
  String pckWhatSamePaid(String paidOn, String paid) {
    return '$paidOn 第 2 件也支付了 $paid。';
  }

  @override
  String get pckWhatSameWarn => '第 2 件尚未支付。请勿支付。';

  @override
  String pckWhatOver1(String day, String amount, String due) {
    return '$day 的请款单 $amount（应付 $due）。';
  }

  @override
  String pckWhatOver2(String paidOn, String paid, String over) {
    return '$paidOn 支付了 $paid，多付了 $over。';
  }

  @override
  String pckWhatSupplier(String day, String amount) {
    return '供应商 $day 的单据显示多付了 $amount（负数的请款・结转，或入金多于上月请款）。';
  }

  @override
  String get pckWhatSupplierAsk => '向供应商确认是哪一笔多付了。';

  @override
  String get pckCalcBill => '本次请款额';

  @override
  String get pckCalcAlready => '其中已付的结转';

  @override
  String get pckCalcToPay => '应付金额';

  @override
  String get pckCalcFirst => '第 1 件';

  @override
  String get pckCalcSecond => '第 2 件（同一请款单）';

  @override
  String get pckCalcOnce => '实际应付金额';

  @override
  String pckFlowPayOver(String over) {
    return '比请款多付了 $over';
  }

  @override
  String get pckFlowSameAgain => '同一请款单再次出现';

  @override
  String get pckFlowPayAgain => '同一请款单第 2 次支付';

  @override
  String get pckFlowSupplier => '供应商单据显示多付';

  @override
  String pckWhereSame(String how) {
    return '同一张请款单（$how）登记了 2 件。只支付 1 件，另 1 件请修正登记。';
  }

  @override
  String pckWhereOver(String due, String paid) {
    return '应付 $due，却支付了 $paid。';
  }

  @override
  String get pckWhereSupplier => '仅供应商单据显示多付。请与我方付款记录核对。';

  @override
  String get pcrTitle => '重复付款资料';

  @override
  String get pcrHelp => '登记或支付请款单时发现可能重复付款，会在后台自动生成资料（PDF）。完成后可在此保存。';

  @override
  String pcrReady(String at) {
    return '已生成 $at';
  }

  @override
  String get pcrMaking => '生成中…';

  @override
  String get pcrWaiting => '等待生成';

  @override
  String get pcrRemaking => '内容已变更，正在重新生成';

  @override
  String pcrFailed(String error) {
    return '未能生成：$error';
  }

  @override
  String get pcrSave => '保存资料';

  @override
  String get pcrAgain => '重新生成';

  @override
  String get pcrOpenBill => '打开请款单';

  @override
  String pcrMade(String who) {
    return '重复付款资料已生成（$who）';
  }

  @override
  String get pcrSee => '在仪表板查看';

  @override
  String get prnStKnowledge => '查询商品重量和尺寸';

  @override
  String get prnStCartons => '箱子信息与托盘条件';

  @override
  String get prnStExamples => '收集过往案例与规则';

  @override
  String get prnStAi => 'AI 分配托盘';

  @override
  String get prnStCheck => '核对数量、重量、高度';

  @override
  String get prnStHarness => '修正规则后重试';

  @override
  String get prnStSplit => '拆分过高的托盘';

  @override
  String get prnStSave => '保存';

  @override
  String prnProgress(
      String pct, String step, String steps, String stage, String secs) {
    return '整体 $pct%（$step/$steps $stage）・$secs 秒';
  }

  @override
  String prnStarting(String secs) {
    return '正在开始…（$secs 秒）';
  }

  @override
  String get prnCancel => '中止';

  @override
  String get prnCancelled => '已中止 AI 分配';

  @override
  String prnLastFailed(String stage, String cause) {
    return '上次未能生成（$stage 阶段）：$cause';
  }

  @override
  String prnLastCancelled(String stage) {
    return '上次已中止（$stage 阶段）';
  }

  @override
  String prnFix(String fix) {
    return '处理：$fix';
  }

  @override
  String get prnSeeLog => '查看运行日志';

  @override
  String get prnTab => '运行日志';

  @override
  String get prnLogHelp => 'AI 分配托盘的运行记录。未能生成时，记录在哪个阶段、原因及处理方法。';

  @override
  String get prnOnlyFailed => '仅未能生成的';

  @override
  String get prnNone => '暂无记录';

  @override
  String prnSummary(String n, String done, String failed, String cancelled) {
    return '最近 $n 次：完成 $done・未能生成 $failed・中止 $cancelled';
  }

  @override
  String get prnImprove => '改进建议（按常见原因）';

  @override
  String prnImproveRow(String cause, String n, String fix) {
    return '$cause × $n 次 → $fix';
  }

  @override
  String get prnStatusRunning => '运行中';

  @override
  String get prnStatusDone => '完成';

  @override
  String get prnStatusFailed => '未能生成';

  @override
  String get prnStatusCancelled => '中止';

  @override
  String get prnStatusLost => '中途停止';

  @override
  String prnRunDone(String pallets, String secs) {
    return '$pallets 个托盘・$secs 秒';
  }

  @override
  String prnRunAt(String stage, String cause) {
    return '在 $stage 阶段：$cause';
  }

  @override
  String prnRunProducts(String n) {
    return '$n 个品目';
  }

  @override
  String get prnError => '错误内容';

  @override
  String get prnCauseQuota => '已达 AI 使用上限';

  @override
  String get prnCauseKey => 'AI 密钥无法使用';

  @override
  String get prnCauseTimeout => '未能在时限内完成';

  @override
  String get prnCauseAiDown => 'AI 繁忙或无响应';

  @override
  String get prnCauseBadAnswer => '无法读取 AI 的回答';

  @override
  String get prnCauseNoPallets => 'AI 未返回托盘';

  @override
  String get prnCauseSave => '无法保存方案';

  @override
  String get prnCauseNetwork => '网络中断';

  @override
  String get prnCauseLost => '中途停止（可能是服务器时限）';

  @override
  String get prnCauseCancelled => '已中止';

  @override
  String get prnCauseOther => '其他错误';

  @override
  String get prnFixQuota => '在 AI 设置中切换到备用密钥，或在 Google AI Studio 提高上限。';

  @override
  String get prnFixKey => '请在 AI 设置中检查密钥（无效、过期或受限）。';

  @override
  String get prnFixTimeout => '品目多时耗时长。请按订单期间或订单筛选，分两次分配；缩短条件文字也有效。';

  @override
  String get prnFixAiDown => '请等几分钟后再试。';

  @override
  String get prnFixBadAnswer => '请再试一次；若持续发生，请分批分配品目。';

  @override
  String get prnFixNoPallets => '补充箱子信息（入数、尺寸）更易估算；也请检查条件是否过严。';

  @override
  String get prnFixSave => '请检查权限和网络后再试。';

  @override
  String get prnFixNetwork => '请检查网络后再试；完成前请不要关闭画面。';

  @override
  String get prnFixLost => '请分批分配品目；若持续发生，请把运行日志给管理员看。';

  @override
  String get prnFixOther => '请把错误内容告知管理员。';

  @override
  String suaAutoChip(String name) {
    return '$name（新供应商・保存时自动登记）';
  }

  @override
  String suaAutoText(String name) {
    return '「$name」尚未登记为供应商。保存时将自动登记为新供应商（如有误，之后可在「供应商」画面合并或拆分）。';
  }

  @override
  String get suaRename => '修改名称';

  @override
  String get suaNoAuto => '不自动登记';

  @override
  String suaLike(String name, String same, String total) {
    return '与 $name 的订单有 $same/$total 个相同品番 — 设为 $name';
  }

  @override
  String get suaAutoTip => '从文件自动登记的供应商';

  @override
  String suaSimilarTip(String found, String name) {
    return '文件中的「$found」与 $name 名称相近，已选择 $name';
  }

  @override
  String suaSimilarFileTip(String name) {
    return '文件中无供应商名称，但多数品番与 $name 的订单相同，已选择 $name';
  }

  @override
  String suaRegistered(String name) {
    return '已自动登记供应商「$name」';
  }

  @override
  String get suaNav => '供应商';

  @override
  String get suaNavHelp => '供应商列表：确认从文件自动登记的供应商、合并、拆分、撤销';

  @override
  String get suaTitle => '供应商';

  @override
  String get suaReload => '重新加载';

  @override
  String get suaHelp =>
      '从文件名或内容中找到的供应商会自动登记（黄色框）。同一公司被分成两个时用「合并」，混入其他公司订单时用「拆分」。两者都可在下方履历中撤销。';

  @override
  String get suaNoRight => '只有可管理订单的人可以合并或拆分';

  @override
  String get suaSearch => '按名称、别名、文件名筛选';

  @override
  String get suaShowMerged => '显示已合并';

  @override
  String suaAutoCount(String n) {
    return '自动登记 $n 个';
  }

  @override
  String get suaEmpty => '暂无供应商';

  @override
  String get suaHistory => '合并・拆分履历';

  @override
  String get suaHistoryNone => '暂无合并或拆分';

  @override
  String suaHistMerge(String from, String into) {
    return '将「$from」合并到「$into」';
  }

  @override
  String suaHistSplit(String from, String into, String cases) {
    return '从「$from」拆分到「$into」（案件 $cases）';
  }

  @override
  String suaMoved(String n) {
    return '移动 $n 行';
  }

  @override
  String suaAliasesMoved(String names) {
    return '别名: $names';
  }

  @override
  String suaKept(String n) {
    return '$n 行未移动（目标已有相同项）';
  }

  @override
  String suaUndoneAt(String day) {
    return '已于 $day 撤销';
  }

  @override
  String get suaUndo => '撤销';

  @override
  String suaUndoAsk(String kind) {
    return '撤销此$kind吗？移动的订单、账单、进价、别名将恢复到原供应商。';
  }

  @override
  String get suaKindMerge => '合并';

  @override
  String get suaKindSplit => '拆分';

  @override
  String get suaUndone => '已撤销';

  @override
  String get suaActions => '合并・拆分';

  @override
  String get suaMerge => '合并';

  @override
  String get suaSplit => '拆分';

  @override
  String get suaAutoBadge => '自动登记';

  @override
  String suaAutoFrom(String found, String file) {
    return '从 $file 登记「$found」';
  }

  @override
  String suaMergedBadge(String name) {
    return '已合并到 $name';
  }

  @override
  String suaCounts(String orders, String cases, String bills) {
    return '订单 $orders · 案件 $cases · 账单 $bills';
  }

  @override
  String get suaAliases => '别名';

  @override
  String suaAlike(String name) {
    return '相似名称: $name';
  }

  @override
  String suaAlikeMerge(String name) {
    return '相似名称: $name — 合并';
  }

  @override
  String suaMergeTitle(String name) {
    return '合并「$name」';
  }

  @override
  String get suaMergeTarget => '合并到（保留的供应商）';

  @override
  String suaMergeAsk(String from, String into) {
    return '将「$from」的订单、账单、进价等全部移到「$into」，「$from」作为「$into」的别名不再使用。之后可从履历撤销。';
  }

  @override
  String suaMergeDone(String from, String into) {
    return '已将「$from」合并到「$into」';
  }

  @override
  String suaSplitTitle(String name) {
    return '从「$name」拆分';
  }

  @override
  String get suaSplitHelp => '选择其他公司的订单，移到新供应商（或已登记的供应商）。仅属于这些订单的账单、进价也一起移动。';

  @override
  String get suaSplitOrders => '要移动的订单';

  @override
  String get suaSplitAliases => '要移动的别名';

  @override
  String get suaSplitInto => '移到';

  @override
  String get suaSplitNew => '新建供应商';

  @override
  String get suaSplitName => '新供应商名称';

  @override
  String suaSplitDone(String n, String name) {
    return '已将 $n 个订单移到「$name」';
  }

  @override
  String get suaSplitNothing => '请选择要移动的订单或别名';

  @override
  String suaLines(String n) {
    return '$n 行';
  }

  @override
  String suaFoundAs(String name) {
    return '文件中的名称「$name」';
  }

  @override
  String get suaErrLaterFirst => '请先撤销之后进行的合并或拆分';

  @override
  String get suaErrSameName => '不能使用与原供应商相同的名称';

  @override
  String get suaErrMerged => '该供应商已被合并';

  @override
  String get vsTitle => '与上一步相比:';

  @override
  String vsUp(String n) {
    return '增加 $n';
  }

  @override
  String vsDown(String n) {
    return '减少 $n';
  }

  @override
  String vsZero(String n) {
    return '缺货・0 $n';
  }

  @override
  String vsNone(String n) {
    return '无回复 $n';
  }

  @override
  String vsUpTip(String before, String now) {
    return '上一步 $before → $now（增加）';
  }

  @override
  String vsDownTip(String before, String now) {
    return '上一步 $before → $now（减少）';
  }

  @override
  String vsZeroTip(String before) {
    return '上一步 $before → 0・无（缺货）';
  }

  @override
  String vsNoneTip(String before) {
    return '上一步 $before → 文件中无回复';
  }

  @override
  String get bvdTitle => '交货与账单核对';

  @override
  String bvdClear(String value) {
    return '账单上的商品均已交货，没有对未交货商品的请款（已交货 ¥$value，不含税）';
  }

  @override
  String bvdClearAlso(String value) {
    return '作为账单兼交货明细，按交货记录（¥$value，不含税）';
  }

  @override
  String bvdUndelivered(String lines, String qty, String value) {
    return '未交货却已请款：$lines 种 $qty 个，¥$value（不含税）';
  }

  @override
  String bvdOver(String lines) {
    return '请款数量多于订单：$lines 种';
  }

  @override
  String bvdPrice(String lines) {
    return '单价与订单不同：$lines 种';
  }

  @override
  String bvdStray(String lines, String qty) {
    return '不在任何订单中的请款：$lines 种 $qty 个';
  }

  @override
  String get bvdPrepaidHelp => '预付款的供应商可能在到货前对全部数量请款。到货并记录交货后，这里会变为蓝色。';

  @override
  String get oplButton => '导入自制装箱单';

  @override
  String get oplNoColumns => '未找到装箱单的列（货号或JAN、数量）。请使用带标题行的 Excel（.xlsx）或 CSV。';

  @override
  String get oplReplaceTitle => '替换当前的分配吗？';

  @override
  String oplReplaceBody(String qty) {
    return '将移除托盘上的 $qty 个，并按导入的装箱单重新装载。';
  }

  @override
  String get oplReplace => '替换';

  @override
  String get oplResultTitle => '已导入自制装箱单';

  @override
  String oplTook(String took, String rows, String qty) {
    return '已装载：$took 个（装箱单 $rows 行、$qty 个中）';
  }

  @override
  String oplTotalOk(String total) {
    return '装箱单合计 $total 个与各行合计一致';
  }

  @override
  String oplTotalOff(String total, String rows) {
    return '装箱单合计 $total 个与各行合计 $rows 个不一致';
  }

  @override
  String oplBoxes(String boxes, String kg) {
    return '$boxes 箱，箱重合计 $kg kg';
  }

  @override
  String get oplNoPallet => '装箱单没有托盘列，已全部放在托盘1。如有需要请在下方移动。';

  @override
  String oplMissing(String n) {
    return '库存中没有的货号：$n 行（未装载）';
  }

  @override
  String oplMany(String n) {
    return '无法确定商品的货号：$n 行（有多个相似货号）';
  }

  @override
  String oplShort(String n) {
    return '多于库存剩余：$n 行（已按现有数量装载）';
  }

  @override
  String oplShortBy(String qty) {
    return '缺 $qty 个';
  }

  @override
  String oplRow(String row) {
    return '第 $row 行';
  }

  @override
  String get oplKept => '文件已作为本次出库的装箱单保存。';

  @override
  String get oplKeptOnSave => '保存出库时，文件将作为本次出库的装箱单保存。';

  @override
  String oplLearnt(String n) {
    return '装箱AI已学习 $n 种商品的箱子（入数、尺寸、重量）。';
  }

  @override
  String get oplOk => '确定';

  @override
  String get prnStDraft => '通过计算生成草稿';

  @override
  String get paeEngine => '分配方式（试验中）';

  @override
  String get paeAuto => '自动';

  @override
  String get paeAutoHint => '先计算出草稿，由Gemini修改；失败时由Claude修改；都失败则给出草稿。';

  @override
  String get paeGemini => 'Gemini';

  @override
  String get paeClaude => 'Claude';

  @override
  String get paeDraft => '仅计算';

  @override
  String get paeDraftHint => '不使用AI，按识别码、重量和高度计算分配（几秒）。';

  @override
  String get paeSourceDraft => '计算分配（草稿）';

  @override
  String get paeSourceGemini => '由Gemini修改的草稿';

  @override
  String get paeSourceClaude => '由Claude修改的草稿';

  @override
  String paeTriedOk(String ai, String secs, String moves) {
    return '$ai：$secs秒・移动 $moves 件';
  }

  @override
  String paeTriedNg(String ai, String why) {
    return '$ai：未采用（$why）';
  }

  @override
  String paeMade(String source) {
    return '生成方式：$source';
  }

  @override
  String get ackTitle => 'Claude 密钥（试验中）';

  @override
  String get ackHelp =>
      '装箱AI中Gemini失败时，用Claude尝试（比较哪个更好的试验）。使用最新的密钥。请在Anthropic控制台创建密钥，只在这里输入。';

  @override
  String get ackAdd => '登记 Claude 密钥';

  @override
  String get ackNone => '还没有 Claude 密钥（装箱只用 Gemini 和计算）';

  @override
  String get ackInUse => '使用中';

  @override
  String ackDay(String calls, String failed) {
    return 'Claude 24小时：$calls 次（失败 $failed 次）';
  }

  @override
  String ackRetireAsk(String name) {
    return '停止使用 Claude 密钥“$name”吗？';
  }

  @override
  String get ackStop => '停用';

  @override
  String get ackStopped => '已停用';

  @override
  String get ackModelHint => '模型（空白为 claude-opus-5-5）';

  @override
  String oplHowTitle(String n) {
    return '共有 $n 个装箱单文件';
  }

  @override
  String get oplHowBody =>
      '合并为一个出库，还是每个文件各建一个出库？\n一个订单要分成两个以上的托盘或出库（如大件商品）时，请选择“每个文件一个出库”。合并时，托盘编号按文件顺序连续编号。';

  @override
  String get oplMerge => '合并为一个出库';

  @override
  String get oplSplit => '每个文件一个出库';

  @override
  String oplNoteFile(String file) {
    return '自制装箱单：$file';
  }

  @override
  String get oplFilesTitle => '已读取装箱单文件';

  @override
  String oplFileTook(String took, String qty) {
    return '已装 $took 个（装箱单为 $qty 个）';
  }

  @override
  String oplFilePallets(String from, String to) {
    return '托盘 $from～$to';
  }

  @override
  String oplFileIssues(String missing, String many, String short) {
    return '库存中没有 $missing 行、无法确定商品 $many 行、超过剩余 $short 行';
  }

  @override
  String oplFileOpen(String id) {
    return '打开出库 #$id';
  }

  @override
  String get oplFileThis => '这是本画面的出库。';

  @override
  String get oplFileNone => '没有可装的库存，未建立出库。';

  @override
  String oplUnread(String n) {
    return '无法读取的文件：$n 个（没有品番或JAN及数量列）';
  }

  @override
  String oplSplitDone(String n) {
    return '已建立 $n 个出库（预定），各自保留相应库存。';
  }

  @override
  String get picModeOff => '无图片';

  @override
  String get picModeOn => '有图片（试用）';

  @override
  String get picHelp => '点击图片即可将该商品添加为一行。未输入型号时，按时间从新到旧显示有图片的商品。';

  @override
  String get picCatHelp => '点击图片即可打开该目录。';

  @override
  String get picGalleryNone => '还没有带图片的商品。请从已保存的Excel中收集图片，或按型号搜索后添加。';

  @override
  String get picNone => '无图片';

  @override
  String get picOnly => '仅显示有图片的';

  @override
  String get picOnlyNone => '这些结果中没有带图片的商品。';

  @override
  String picLookWeb(String n) {
    return '在网上查找图片（$n）';
  }

  @override
  String picLookDone(String n) {
    return '在网上找到$n张图片';
  }

  @override
  String get picFromDocs => '从已保存的Excel中收集图片';

  @override
  String picFromDocsAt(String at, String of) {
    return '正在读取Excel $at/$of';
  }

  @override
  String picFromDocsDone(String files, String n) {
    return '已读取$files个Excel，登记了$n张图片';
  }

  @override
  String picFromDocsFailed(String n) {
    return '有$n个Excel无法打开';
  }

  @override
  String picFromFile(String n) {
    return '已将Excel中的$n张图片登记为商品图片';
  }

  @override
  String get picAdd => '添加或更换图片';

  @override
  String get picZoom => '放大';

  @override
  String get picSaved => '图片已登记';

  @override
  String get picNotKept => '图片未能登记（请确认JAN是否正确、图片是否小于2MB）';

  @override
  String get picSrcWeb => '来自网络';

  @override
  String get picSrcFile => '来自Excel';

  @override
  String get picSrcHand => '手动登记';

  @override
  String get picSrcProduct => '来自商品资料';

  @override
  String get gdsNav => '商品树形图';

  @override
  String get gdsNavHelp => '上级分类 → 种类（Description）→ 商品';

  @override
  String get gdsHelp =>
      '点击商品可打开其页面（图片、箱规、订单、目录）。种类的英文名会用作PL和发票的 Description of Goods。';

  @override
  String get gdsSearch => '按型号、JAN、品名或Description筛选';

  @override
  String get gdsOpenAll => '全部展开';

  @override
  String get gdsCloseAll => '全部收起';

  @override
  String get gdsPast => '同时显示仅在过去PL中的商品';

  @override
  String get gdsExcel => '导出Excel';

  @override
  String get gdsUnknown => '种类不明的商品（无Description）';

  @override
  String gdsCount(String n) {
    return '$n 个商品';
  }

  @override
  String get gdsNone => '没有符合的商品。';

  @override
  String get gdsBack => '返回树形图';

  @override
  String get gdsNotFound => '未找到该商品。';

  @override
  String get gdsDescription => 'Description（英文通称）';

  @override
  String get gdsNoDescription => '尚无';

  @override
  String get gdsHowHand => '人工设定';

  @override
  String get gdsHowPl => '来自过去的PL';

  @override
  String get gdsHowAi => '由AI命名';

  @override
  String get gdsHowName => '根据品名用词';

  @override
  String get gdsHowFamily => '根据同系列';

  @override
  String get gdsFix => '修改种类';

  @override
  String get gdsFixTitle => '该商品的种类（Description）';

  @override
  String get gdsFixHelp => '设定会用于今后的订单，并同时更新该型号订单明细的Description。';

  @override
  String get gdsPick => '选择种类';

  @override
  String get gdsNew => '新建种类';

  @override
  String get gdsNameEn => '英文名（Description）';

  @override
  String get gdsNameJa => '日文名';

  @override
  String get gdsPath => '上级分类（从上到下，用 > 分隔）';

  @override
  String get gdsPathHint => '文具 > 书写工具';

  @override
  String get gdsKindTitle => '修改种类（批量）';

  @override
  String get gdsKindHelp => '修改英文名会同时更新该种类所有订单明细的Description。';

  @override
  String get gdsSaved => '已修改';

  @override
  String get gdsCarton => '外箱';

  @override
  String gdsCartonPcs(String n) {
    return '每箱 $n 个';
  }

  @override
  String get gdsWeight => '重量与尺寸（单个）';

  @override
  String get gdsUnknownValue => '未知';

  @override
  String get gdsOrders => '含该商品的订单';

  @override
  String get gdsNoOrders => '系统订单中尚无（来自过去的PL）。';

  @override
  String get gdsCatalogs => '收录该商品的目录';

  @override
  String gdsPlSeen(String n) {
    return '过去的PL中出现 $n 次';
  }

  @override
  String get gdsSame => '在树形图中查看同类商品';

  @override
  String get gdsCategory => '上级分类';

  @override
  String dscMissing(String n) {
    return '有 $n 行没有Description（英文通称）';
  }

  @override
  String dscFilling(String n) {
    return '正在用AI为 $n 行补充英文名…';
  }

  @override
  String get paiExcel => '用Excel确认';

  @override
  String get paiOffice => '用ONLYOFFICE确认';

  @override
  String get paiCheckNote => '仅供确认的文件，打开不会保存出库计划。“自社格式”工作表与过去的PL一样按箱号排列。';

  @override
  String get paiCheckFile => 'PL确认用';

  @override
  String get hplSheet => '按箱（自社格式）';

  @override
  String get hplTodoSheet => '需确认事项';

  @override
  String get hplMixed => '零头混装';

  @override
  String get hplPart => '零头';

  @override
  String get hplNoPcs => '装箱数未知（未计算箱数）';

  @override
  String get hplFamily => '箱规取自同系列';

  @override
  String get hplEstimate => '箱规为AI估算';

  @override
  String get hplBox => '箱番号';

  @override
  String get hplBoxes => '箱量';

  @override
  String get hplName => '品名';

  @override
  String get hplVolume => '容积（m³）';

  @override
  String get hplWeight => '重量（kg）';

  @override
  String get hplNameJa => '商品名';

  @override
  String get hplNote => '备注';

  @override
  String get hplTodoWhat => '事项';

  @override
  String get hplTodoWhere => '哪个商品';

  @override
  String get hplTodoFix => '如何修正';

  @override
  String get hplTodoDesc => '无Description';

  @override
  String get hplTodoDescFix => '在“商品树形图”中设定种类，或点击补充英文名';

  @override
  String get hplTodoPcs => '装箱数、箱尺寸未知';

  @override
  String get hplTodoPcsFix => '在“外箱”中输入每箱数量、尺寸和重量';

  @override
  String get hplTodoWeight => '重量未知';

  @override
  String get hplTodoWeightFix => '点击查找重量，或在“外箱”中输入每箱重量';

  @override
  String get hplTodoOk => '没有需要确认的事项';

  @override
  String get plkLearn => '批量学习已完成的PL';

  @override
  String get plkLearnHelp =>
      '可一次选择多个已完成的PL（Excel）。系统会学习装箱数、尺寸、重量、Description和装箱方式，用于今后的建议。';

  @override
  String plkBusy(String n, String total) {
    return '读取中… $n / $total';
  }

  @override
  String plkDone(String files) {
    return '已学习 $files 份PL';
  }

  @override
  String plkDoneBody(String cartons, String names) {
    return '外箱 $cartons 个型号、Description $names 个型号';
  }

  @override
  String plkBad(String files) {
    return '无法读取的文件（未找到型号和数量标题）：$files';
  }

  @override
  String plkNoPallet(String n) {
    return '未注明托盘，$n 箱';
  }

  @override
  String get etButton => '出口资料一套（含订单与请求书对应表）';

  @override
  String get etPeriodButton => '退税用一览（期间）';

  @override
  String get etPeriodPick => '选择课税期间';

  @override
  String get etPeriodDone => '已生成退税用一览';

  @override
  String etPeriod(String from, String to) {
    return '期间 $from 〜 $to';
  }

  @override
  String get etSheetExport => '出口概要';

  @override
  String get etSheetTrace => '对应表';

  @override
  String get etSheetByOrder => '按订单';

  @override
  String get etSheetBySupplier => '按供应商';

  @override
  String get etSheetExports => '出口一览';

  @override
  String get etSheetByCustomer => '按出口对象合计';

  @override
  String get etSheetPurchases => '采购一览';

  @override
  String get etSheetPurchasesBy => '按供应商合计';

  @override
  String get etColValue => '内容';

  @override
  String get etShipNo => '出库编号';

  @override
  String get etInvNo => '发票编号';

  @override
  String get etShippedOn => '出货日';

  @override
  String get etConsignee => '出口对象';

  @override
  String get etOrders => '包含的订单';

  @override
  String get etInvTotal => '发票合计（日元）';

  @override
  String get etPermitTotal => '出口许可通知书金额（日元）';

  @override
  String get etCost => '采购合计（不含税・日元）';

  @override
  String get etNotKnown => '不明（文件名无金额或无文件）';

  @override
  String get etPermitLow => '出口许可通知书金额低于采购合计。请保留能说明原因的资料';

  @override
  String get etPermitDiffers => '出口许可通知书金额与发票合计不符';

  @override
  String get etTotal => '合计';

  @override
  String get etNone => '无';

  @override
  String get etColDescription => 'Description';

  @override
  String get etColCode => '货号';

  @override
  String get etColName => '商品名';

  @override
  String get etColQty => '出货数';

  @override
  String get etColOrder => '订单编号';

  @override
  String get etColCase => '案件编号';

  @override
  String get etColSupplier => '供应商';

  @override
  String get etColBill => '供应商请求书编号';

  @override
  String get etColBillDay => '请求日';

  @override
  String get etColPaidDay => '付款日';

  @override
  String get etColPrice => '采购单价（不含税）';

  @override
  String get etColAmount => '采购金额（不含税）';

  @override
  String get etColAmountTax => '请求额（含税）';

  @override
  String get etColLines => '行数';

  @override
  String get etColCount => '件数';

  @override
  String get etColRegNo => '登记号（T＋13位）';

  @override
  String get etColFile => '请求书文件';

  @override
  String get etNoOrigin => '找不到原订单的商品';

  @override
  String get etNoRegNo => '供应商登记号（请在请求书上确认）';

  @override
  String get etNoDay => '未填请求日（请确认是否属于该期间）';

  @override
  String get etNoAmount => '未填请求额';

  @override
  String get etAbout1 => '汇总了一次出口的资料（发票、装箱单、出口许可、提单）及其中所有订单的采购资料。';

  @override
  String get etAbout2 => '对应表中的请求书编号为该案件已登记的请求书；有多张时一并列出。';

  @override
  String get etAbout3 => '消费税退税按课税期间申报，而非按订单。采购一览包含尚未出口的商品。';

  @override
  String get etAbout4 => '采购一览按请求日划分期间。原则上以收货日为准，期间边界处的请求书请确认交货日。';

  @override
  String get etAbout5 => '仅包含已登记在本系统的请求书和出库。不含运费、租金、报关手续费等费用。';

  @override
  String get etAlsoOrders => '本次出口还包含其他订单的商品（发票金额为整体合计）。各订单明细请见出库页面的出口资料一套';

  @override
  String get suaRegNo => '填写登记号';

  @override
  String get suaRegNoLabel => '登记号（T＋13位）';

  @override
  String get suaRegNoHelp => '写在供应商的请求书上。留空则清除';

  @override
  String get suaRegNoWrong => '数字不是13位';

  @override
  String suaRegNoShow(String no) {
    return '登记号 $no';
  }

  @override
  String get inpButton => '修改发票单价';

  @override
  String inpButtonN(String n) {
    return '修改发票单价（已改 $n 件）';
  }

  @override
  String get inpTitle => '发票单价';

  @override
  String get inpAbout => '留空即与采购原价相同。在此修改不会改变采购单价。';

  @override
  String get inpSearch => '按品名、货号、JAN、案件筛选';

  @override
  String get inpAll => '全部';

  @override
  String get inpNoName => '无英文名';

  @override
  String inpTargetShown(String n) {
    return '批量对象：当前显示的 $n 件';
  }

  @override
  String inpTargetPicked(String n) {
    return '批量对象：已选 $n 件';
  }

  @override
  String get inpPrice => '单价';

  @override
  String get inpSetPrice => '设为此单价';

  @override
  String get inpRate => '倍率';

  @override
  String get inpSetRate => '采购原价 × 倍率';

  @override
  String get inpReset => '恢复为采购原价';

  @override
  String get inpPaste => '从 Excel 粘贴';

  @override
  String get inpPasteAbout => '请复制 Excel 中的“货号（或 JAN）”与“单价”两列并粘贴。';

  @override
  String get inpPasteOk => '填入单价';

  @override
  String inpPasted(String n) {
    return '已为 $n 件填入单价';
  }

  @override
  String inpNotFound(String t) {
    return '未找到或无法读取的行：$t';
  }

  @override
  String inpNoCost(String n) {
    return '$n 件无采购原价，保持不变';
  }

  @override
  String get inpUndo => '撤销';

  @override
  String inpCost(String p) {
    return '采购原价 $p';
  }

  @override
  String inpAmount(String p) {
    return '金额 $p';
  }

  @override
  String get inpWrong => '请检查数字';

  @override
  String inpTotals(String inv, String cost) {
    return '发票合计 $inv 日元 ／ 采购原价合计 $cost 日元';
  }

  @override
  String inpBelow(String n) {
    return '有 $n 件低于采购原价。请保留能说明原因的资料';
  }

  @override
  String get inpRemake => '发票单价已保存。请重新生成发票';

  @override
  String get etColInvPrice => '发票单价';

  @override
  String get etColInvAmount => '发票金额';

  @override
  String get mnMakePl => '制作・确认PL';

  @override
  String get mnMakeInv => '制作・确认INV';

  @override
  String get mnAddPapers => '放入收到的文件';

  @override
  String get mnReadFile => '读取文件';

  @override
  String get mnFromPc => '从本机文件';

  @override
  String get mnMore => '其他操作';

  @override
  String get mfTrialGroup => '试用版';

  @override
  String get mfNav => '资金流向';

  @override
  String get mfNavHelp => '在一张表中查看每笔汇款对应的请款单和订单（试用版）';

  @override
  String get mfTrial => '这是试用版。原来的「请款单」画面照常可用，两边是同一份数据。';

  @override
  String get mfAdd => '录入汇款';

  @override
  String get mfAddDrop => '把汇款凭证放在这里';

  @override
  String get mfAll => '全部';

  @override
  String mfLook(String n) {
    return '需确认 $n';
  }

  @override
  String mfUnpaid(String n) {
    return '未付 $n';
  }

  @override
  String mfUnpaidTotal(String amount) {
    return '未付合计 ¥$amount';
  }

  @override
  String get mfAnySupplier => '全部供应商';

  @override
  String get mfSearch => '金额・编号・供应商・文件名';

  @override
  String get mfColTransfer => '汇款';

  @override
  String get mfColBill => '请款单';

  @override
  String get mfColOrder => '订单';

  @override
  String get mfColState => '状态';

  @override
  String get mfNotPaid => '尚未付款';

  @override
  String get mfNoSlip => '已付（无汇款记录）';

  @override
  String mfLeft(String amount) {
    return '尚未对应请款单的余额 ¥$amount';
  }

  @override
  String get mfNoBill => '尚未确定对应哪张请款单';

  @override
  String mfPart(String part) {
    return '其中 ¥$part';
  }

  @override
  String mfTogether(String n) {
    return '合并支付 $n 张请款单';
  }

  @override
  String get mfOverPaid => '多付';

  @override
  String get mfLate => '已逾期';

  @override
  String get mfTaxOff => '明细与金额不符';

  @override
  String mfStray(String n) {
    return '无订单商品 $n 件';
  }

  @override
  String get mfNoAmount => '未填金额';

  @override
  String mfRest(String amount) {
    return '未付 ¥$amount';
  }

  @override
  String mfShort(String n) {
    return '已请款未到货 $n 件';
  }

  @override
  String mfUnsure(String n) {
    return '订单为推测 $n 件';
  }

  @override
  String get mfNoOrder => '未关联订单';

  @override
  String get mfFine => '一致';

  @override
  String get mfNothing => '没有符合的记录';

  @override
  String get mfRechoose => '重新选择请款单';

  @override
  String get mfSlip => '保存汇款凭证';

  @override
  String get mfVoid => '撤销此汇款记录';

  @override
  String mfVoidAsk(String amount) {
    return '要撤销 ¥$amount 的汇款记录，并把请款单恢复为未付吗？';
  }

  @override
  String get mfVoided => '已撤销汇款记录';

  @override
  String get mfPick => '选择汇款凭证（可选）';

  @override
  String get mfAmount => '汇款金额';

  @override
  String get mfDay => '汇款日';

  @override
  String get mfWhich => '支付的是哪些请款单？';

  @override
  String get mfOneFit => '找到了金额完全一致的请款单';

  @override
  String mfManyFits(String n) {
    return '有多个候选（$n 种），请选择正确的一个';
  }

  @override
  String mfFitsShown(String n) {
    return '仅显示最接近的 $n 种';
  }

  @override
  String get mfNoFit => '没有完全一致的组合。可在下方选择，或先不对应请款单';

  @override
  String mfByHand(String n) {
    return '自行选择（未付 $n 张）';
  }

  @override
  String mfOrdersOf(String orders) {
    return '订单 $orders';
  }

  @override
  String mfSpread(String bill, String amount) {
    return '$bill：¥$amount';
  }

  @override
  String get mfRecord => '按此记录';

  @override
  String get mfKeepNoBill => '暂不对应请款单';

  @override
  String mfRecorded(String amount) {
    return '已记录汇款 ¥$amount';
  }

  @override
  String get mfTwiceAsk => '已有相同日期和金额的汇款记录。要作为另一笔汇款记录吗？';

  @override
  String get mfTwiceYes => '作为另一笔记录';

  @override
  String get mfTwiceNote => '相同日期和金额的汇款已记录';

  @override
  String get mfRefund => '文件名显示为退款。如果是退款，请不要在此记录';

  @override
  String get mfErrTooMuch => '请款单合计超过了汇款金额';

  @override
  String get mfErrGone => '此汇款记录已撤销';

  @override
  String get mfErrAmountDay => '请填写金额和汇款日';

  @override
  String get ibxNav => '放入文件';

  @override
  String get ibxNavHelp => '各类文件一起放入，自动分到对应位置（试用版）';

  @override
  String get ibxTrial => '这是试用版，原来的方式照常可用。这里只根据文件名和内容给出候选去处，在下一个画面确认后才保存。';

  @override
  String get ibxDrop => '把文件放在这里（可多个）';

  @override
  String get ibxPick => '选择文件';

  @override
  String get ibxKinds => '订单・答复・送货单・请款单・汇款凭证・PL・INV・出口许可・B/L';

  @override
  String get ibxKind => '文件种类';

  @override
  String get ibxOrder => '订单';

  @override
  String get ibxAnswer => '供应商答复';

  @override
  String get ibxReply => '最终方案（我方回复）';

  @override
  String get ibxConfirm => '正式订购';

  @override
  String get ibxDelivery => '送货单';

  @override
  String get ibxBill => '请款单';

  @override
  String get ibxTransfer => '汇款凭证';

  @override
  String get ibxPl => '装箱单';

  @override
  String get ibxInv => '发票';

  @override
  String get ibxPermit => '出口许可通知书';

  @override
  String get ibxBl => 'B/L・AWB';

  @override
  String get ibxSupplier => '供应商';

  @override
  String get ibxCase => '属于哪个订单';

  @override
  String get ibxShipment => '属于哪次出库';

  @override
  String get ibxGuess => '这是推测，请确认';

  @override
  String get ibxNoKind => '无法判断种类，请选择';

  @override
  String get ibxNoCase => '找不到对应的订单';

  @override
  String get ibxNoShipment => '还没有出库';

  @override
  String get ibxGoRead => '读取并确认';

  @override
  String get ibxGoPay => '与请款单核对';

  @override
  String get ibxGoKeep => '放入出库';

  @override
  String get ibxSorting => '正在判断种类';

  @override
  String get ibxDone => '已记录';

  @override
  String get ibxOpen => '打开';

  @override
  String get ibxRemove => '从列表移除';

  @override
  String get ibxClearDone => '移除已完成的';

  @override
  String ibxLeft(String n) {
    return '剩余 $n 件';
  }

  @override
  String get mfChoose => '选择请款单';

  @override
  String get mnRegister => '登记';

  @override
  String get mnSelect => '批量选择';

  @override
  String get mnUseFor => '更改用途';

  @override
  String get mnAudience => '对外・对内';

  @override
  String get odtTodo => '待办';

  @override
  String odtProducts(String n) {
    return '商品 $n';
  }

  @override
  String get odtSuppliers => '供应商・订单内容';

  @override
  String get odtShip => '出库・文件';

  @override
  String get odtFixRow => '选择要修正的行';

  @override
  String get bmTitle => '核对请款单';

  @override
  String get bmHelp => '与正式订购、到货并列显示。读取有误时，可在此直接修改请款数和单价。';

  @override
  String get bmWait => '选择请款单文件后，会在此与正式订购、到货进行比较。';

  @override
  String get bmColOrdered => '正式订购';

  @override
  String get bmColCame => '到货';

  @override
  String get bmColBilled => '请款数';

  @override
  String get bmColAmount => '金额';

  @override
  String get bmColResult => '结果';

  @override
  String get bmMatch => '一致';

  @override
  String bmNotCome(String n) {
    return '未到货的 $n 个也被请款';
  }

  @override
  String get bmEarly => '到货前的请款';

  @override
  String bmOver(String n) {
    return '比正式订购多 $n 个';
  }

  @override
  String bmPrice(String p) {
    return '订购单价为 $p';
  }

  @override
  String bmLess(String n) {
    return '比到货数少 $n 个';
  }

  @override
  String get bmStray => '订单中没有的商品';

  @override
  String get bmMixed => '同一商品有两个单价';

  @override
  String bmOthers(String n) {
    return '其他请款单 $n';
  }

  @override
  String bmSumRed(String n) {
    return '有 $n 处需要确认。付款前请向供应商核实。';
  }

  @override
  String get bmSumEarly => '尚无到货记录。记录到货后，也会与到货数量进行比较。';

  @override
  String get bmSumLess => '有已到货但未请款的部分（可能会另开请款单）。';

  @override
  String get bmSumOk => '请款单与正式订购、到货一致。';

  @override
  String get bmSumAmount => '请款金额与明细合计不一致：可能是读取错误或请款错误。';

  @override
  String bmCountAs(String x) {
    return '计为“$x”';
  }

  @override
  String get bmTakeOff => '读取错误：移除此行';

  @override
  String bmExcept(String v) {
    return '比较时已扣除运费和上期结转 $v';
  }

  @override
  String bmCaseRed(String n) {
    return '请款单与到货有 $n 处不一致（请在请款单・付款中确认）';
  }

  @override
  String get hintOrdered =>
      '将正式订购单发给供应商，收到交货单（装箱单）后记录到货。如果请款单先到，可从“记录或修改其他阶段”中记录';

  @override
  String get unSetTitle => '未到货的确认';

  @override
  String get unSearchHint => '按货号、JAN、商品名、供应商、订单号查找';

  @override
  String get unFOpen => '尚未到货';

  @override
  String get unFPast => '已过参考日';

  @override
  String get unFLater => '之后到货';

  @override
  String get unFCancelled => '已取消';

  @override
  String get unFAll => '全部';

  @override
  String get unFDone => '已到货';

  @override
  String get unFStopped => '未到货即结束';

  @override
  String get unROpen => '到货数少于正式下单数的商品，包括完全未到和只到了一部分的。已完成的订单不显示。';

  @override
  String unRPast(String days) {
    return '尚未到货的商品中，下单已满 $days 天的。请向供应商确认。';
  }

  @override
  String get unRLater => '第一次到货不足，之后全部到齐的商品。';

  @override
  String get unRCancelled => '因未到货而取消了数量的商品。';

  @override
  String get unRAll => '显示所有已确定订购的商品，可通过状态和到货日确认是否到货。';

  @override
  String unLineCame(String date, String qty) {
    return '$date 到 $qty';
  }

  @override
  String get unLineNever => '没有到货记录';

  @override
  String unElsewhere(String n) {
    return '其他状态中有 $n 条';
  }

  @override
  String get unShowAll => '查看全部';

  @override
  String unFirst(String n) {
    return '仅显示前 $n 条，请用货号等缩小范围。';
  }

  @override
  String get unOpenOrder => '打开订单';

  @override
  String get unFindHere => '确认是否到货';

  @override
  String unDoneLeft(String n) {
    return '还有 $n 项尚未到货（下次到货日未定）。剩余部分到货后，请再次记录\"到货\"。';
  }

  @override
  String get unFPart => '只到了一部分';

  @override
  String fdWhen(String at) {
    return '日期・备注 $at';
  }

  @override
  String get fdHelp => '使用方法';

  @override
  String get fdFile => '已读取的文件';

  @override
  String get fdMail => '邮件内容';

  @override
  String get fdDays => '包含的订单';

  @override
  String fdCheck(String n) {
    return '需确认 $n';
  }

  @override
  String get fdOrderOk => '与订货一致';

  @override
  String fdOrderOff(String n) {
    return '与订货不同 $n';
  }

  @override
  String get fdWrongFile => '可能是其他订单的文件';

  @override
  String get fdProposal => '最终方案汇总';

  @override
  String fdPlan(String n) {
    return '尚未到货 $n';
  }

  @override
  String get fdPlanAll => '全部到货';

  @override
  String get fdNoSupplier => '选择供应商';

  @override
  String get fdNoWarehouse => '选择仓库';

  @override
  String get fdSheet => '订货单';

  @override
  String fdNoName(String n) {
    return '无商品名 $n';
  }

  @override
  String get fdAi => 'AI 设置';

  @override
  String get fdFlow => '流程';

  @override
  String get fdBill => '账单信息';

  @override
  String get fdReadBill => '选择并读取账单';

  @override
  String get fdPayNot => '付款（尚未）';

  @override
  String fdPaid(String date) {
    return '付款 $date';
  }

  @override
  String get fdResult => '核对结果';

  @override
  String get fdMany => '多个订单的账单';

  @override
  String fdItems(String n, String qty) {
    return '$n 项・剩余 $qty';
  }

  @override
  String fdItemsOnly(String n) {
    return '$n 项';
  }

  @override
  String get unColCame => '到货日与数量';

  @override
  String get unColLeft => '剩余';

  @override
  String get hoOwed => '未到货的案件';

  @override
  String hoOwedTitle(String n) {
    return '未到货的案件 $n 件（还没到的商品）';
  }

  @override
  String hoOwedPast(String n) {
    return '超过确认日 $n 件';
  }

  @override
  String get hoOwedNone => '没有未到货的案件';

  @override
  String get hoOwedAll => '查看全部';

  @override
  String hoOwedMore(String n) {
    return '另有 $n 种';
  }

  @override
  String hoOwedCases(String n) {
    return '查看另外 $n 件';
  }

  @override
  String get pzSizes => '托盘尺寸';

  @override
  String get pzSizesHelp => '左侧选中的尺寸为常用尺寸，用于新托盘和AI分配。其他尺寸可在出库画面的尺寸栏选择。';

  @override
  String get pzDefault => '设为常用尺寸';

  @override
  String get pzName => '名称（可选）';

  @override
  String get pzLength => '长 mm';

  @override
  String get pzWidth => '宽 mm';

  @override
  String get pzKg => '重量 kg';

  @override
  String get pzAdd => '添加尺寸';

  @override
  String get pzRemove => '移除';

  @override
  String get pzBad => '长和宽请输入 300～3000 mm';

  @override
  String get pzPick => '从已登记的尺寸中选择';

  @override
  String pzWithHeight(String s) {
    return '$s（高度为估算值）';
  }

  @override
  String get pzNone => '无尺寸';

  @override
  String get pzRegister => '登记或更改尺寸';

  @override
  String pzLoad(String n, String kg, String base) {
    return '货物约$n箱 $kg kg ＋ 托盘与缠绕膜 $base kg';
  }

  @override
  String pzLineEst(String n, String kg) {
    return '未登记单件重量 · 约$n箱 $kg kg（按箱估算）';
  }

  @override
  String get ctTitle => '纸箱种类';

  @override
  String get ctHelp => '登记常用纸箱后，在“箱信息”中选择即可填入尺寸和重量。不登记也可以使用。重量留空时按尺寸估算。';

  @override
  String get ctName => '名称';

  @override
  String get ctSize => '长×宽×高（cm）';

  @override
  String get ctTare => '重量 kg';

  @override
  String get ctAdd => '添加种类';

  @override
  String get ctNeedName => '请输入名称和长、宽、高';

  @override
  String get ctPick => '从已登记的纸箱中选择';

  @override
  String get ctSaved => '已保存纸箱种类';

  @override
  String get psTitle => '托盘与纸箱';

  @override
  String psNow(String s) {
    return '常用托盘：$s';
  }

  @override
  String psOthers(String s) {
    return '其他已登记尺寸：$s';
  }

  @override
  String psCartons(String n) {
    return '已登记纸箱：$n 种';
  }

  @override
  String get psPallet => '托盘设置';

  @override
  String get frTitle => '总重量（不含托盘）';

  @override
  String frGross(String kg) {
    return '含托盘 $kg kg';
  }

  @override
  String frVol(String m, String air, String sea) {
    return '体积 $m m³（体积重量参考：空运 $air kg・海运 $sea kg）';
  }

  @override
  String frGuess(String n) {
    return '$n 件未登记单件重量的商品按箱信息估算';
  }

  @override
  String frUnknown(String n) {
    return '$n 件重量和箱都不明的商品按每箱5kg暂计';
  }

  @override
  String frList(String kg) {
    return '总重量 $kg kg';
  }

  @override
  String pzTyped(String kg) {
    return '手动输入（计算值 $kg kg）';
  }

  @override
  String get pzRecalc => '恢复为计算重量';

  @override
  String cbyFrom(String supplier, String n) {
    return '$supplier的过往PL（$n箱）';
  }

  @override
  String get cbyNoSupplier => '供应商不明';

  @override
  String cbyPcs(String n) {
    return '$n个';
  }

  @override
  String cbyCartons(String n) {
    return '$n箱';
  }

  @override
  String cbyDiffer(String list) {
    return '其他供应商箱规不同: $list';
  }

  @override
  String get cbyTitle => '各供应商的箱规';

  @override
  String get hplNoSize => '箱子尺寸不明（体积按相近货号或标准箱估算）';

  @override
  String get hplTodoSize => '箱子尺寸不明';

  @override
  String get hplTodoSizeFix => '测量箱子的长宽高，填入「外箱」';

  @override
  String get hplTodoInk => '水性·油性未确认';

  @override
  String get hplTodoInkFix => '在「制作PL」的「确认水性·油性」中选择';

  @override
  String get inkWater => '水性';

  @override
  String get inkOil => '油性';

  @override
  String get inkOther => '其他（酒精等）';

  @override
  String get inkUnknown => '未确认';

  @override
  String get inkHowHand => '手动输入';

  @override
  String get inkHowPl => '来自过往PL';

  @override
  String get inkHowName => '根据商品名';

  @override
  String get inkHowFamily => '根据同系列';

  @override
  String get inkTitle => '确认水性·油性';

  @override
  String get inkBody => '日本出口统计中，油性圆珠笔与其他圆珠笔编号不同。中性笔请选水性。所选内容按商品保存，下次自动填入。';

  @override
  String get inkNone => '没有笔、记号笔或笔芯';

  @override
  String inkMissingN(String n) {
    return '有 $n 种笔的水性·油性未确认';
  }

  @override
  String get inkMenu => '确认水性·油性';

  @override
  String inkMenuN(String n) {
    return '确认水性·油性（未确认 $n）';
  }

  @override
  String shcNoPcs(String n) {
    return '有 $n 种商品因每箱数量不明，无法计算箱数';
  }

  @override
  String shcNoSize(String n) {
    return '有 $n 种商品的箱子尺寸不明（体积为估算）';
  }

  @override
  String mvPicked(String n) {
    return '已选 $n 种商品';
  }

  @override
  String get mvMove => '批量更改托盘';

  @override
  String get mvNew => '新托盘';

  @override
  String get mvClear => '取消选择';

  @override
  String get mvAll => '选择此托盘的全部商品';

  @override
  String mvDone(String n, String p) {
    return '已将 $n 种商品移到托盘 $p';
  }

  @override
  String frCartons(String n) {
    return '$n 箱';
  }

  @override
  String get frAbout => '约';

  @override
  String get inkRow => '水性·油性';

  @override
  String sfStock(String n) {
    return '从库存装载（剩 $n 种）';
  }

  @override
  String get sfStockNone => '库存（已全部装载）';

  @override
  String get sfAi => '装箱负责人（AI）';

  @override
  String get sfAiBusy => 'AI分配中…';

  @override
  String get sfWeight => '重量·体积';

  @override
  String sfWeightN(String n) {
    return '重量不明 $n';
  }

  @override
  String sfPapers(String n) {
    return '订单·文件 $n';
  }

  @override
  String get sfPapersNoPermit => '还没有出口许可通知书';

  @override
  String sfSteps(String a, String b) {
    return '进度 $a/$b';
  }

  @override
  String get cpGoods => '按商品';

  @override
  String cpBoxes(String n) {
    return '按箱（$n箱）';
  }

  @override
  String get cpNosHint => '箱号（例 1-9, 12）';

  @override
  String get cpPick => '选择';

  @override
  String get cpNosWrong => '没有该箱号';

  @override
  String cpPicked(String n) {
    return '已选 $n 箱';
  }

  @override
  String get cpMove => '选择托盘';

  @override
  String cpMoved(String n, String p) {
    return '已将 $n 箱放到托盘 $p';
  }

  @override
  String cpSplit(String n, String nos) {
    return '有$n箱分在多个托盘（箱 $nos）';
  }

  @override
  String get cpAlign => '归到数量多的托盘';

  @override
  String cpSplitOn(String p) {
    return '分在 $p';
  }

  @override
  String cpNoCount(String n) {
    return '每箱数量不明（约$n箱）';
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
  String get cpSheet => '内部用表（Excel）';

  @override
  String get cpSheetName => '各托盘的箱（内部用）';

  @override
  String get cpOnlyUs => '仅供内部使用，不会出现在PL、INV中。';

  @override
  String get cpEmpty => '此托盘没有箱。选择箱后，在下方选择托盘。';

  @override
  String cpKgEach(String kg) {
    return '$kg kg/箱';
  }

  @override
  String get agTitle => '向装箱负责人（AI）提问或委托';

  @override
  String get agHelp => '可以询问当前托盘分配的理由，也可以委托移动。在您确认并按下“照此移动”之前，不会有任何改动。';

  @override
  String agMade(String why) {
    return '最初分配时的思路：$why';
  }

  @override
  String get agHint => '例：把P5和P7合并';

  @override
  String get agSend => '发送';

  @override
  String get agAskWhy => '为什么这样分？';

  @override
  String get agAskFewer => '能减少托盘吗？';

  @override
  String get agAskEven => '使重量均衡';

  @override
  String get agBusy => '正在思考…还会确认移动后的高度和重量，可能需要一分钟左右。';

  @override
  String agFailed(String why) {
    return '未能收到回答：$why';
  }

  @override
  String agOffer(String n) {
    return '建议移动 $n 种商品（尚未移动）';
  }

  @override
  String agLoad(String n, String kg, String cm) {
    return '$n箱・${kg}kg・高${cm}cm';
  }

  @override
  String get agEmpty => '空';

  @override
  String get agTake => '照此移动';

  @override
  String get agLeave => '不移动';

  @override
  String get agTaken => '已移动。请点击“保存计划”保存。';

  @override
  String get agStale => '委托之后托盘内容已有变化，此方案不能使用。请重新委托。';

  @override
  String agSkipped(String what) {
    return '未能做到：$what';
  }

  @override
  String agLearnAsk(String text) {
    return '今后也遵守吗？“$text”';
  }

  @override
  String get agLearn => '让它记住';

  @override
  String get agLearnNo => '仅此一次';

  @override
  String get agLearnt => '已记住，将从下次分配开始使用。';

  @override
  String get agWhy => '理由';

  @override
  String get agWhyAll => '这样分配的理由';

  @override
  String agOneClass(String c) {
    return '只放识别码 $c 的商品（不同识别码分开放是规定）';
  }

  @override
  String get agNoClass => '只集中放没有识别码的商品';

  @override
  String agMixed(String c) {
    return '识别码混放：$c';
  }

  @override
  String agMaker(String m) {
    return '只有一个厂家：$m';
  }

  @override
  String agMakers(String n, String m) {
    return '$n 个厂家。按重量：$m';
  }

  @override
  String agHeavy(String a, String b) {
    return '较重是因为商品体积小而重（每m³ ${a}kg，整体 ${b}kg）';
  }

  @override
  String agLight(String a, String b) {
    return '较轻是因为商品体积大而轻（每m³ ${a}kg，整体 ${b}kg）';
  }

  @override
  String agFull(String cm, String max) {
    return '高 ${cm}cm，接近上限 ${max}cm，其余放在别的托盘';
  }

  @override
  String agRoom(String cm) {
    return '高度还有约 ${cm}cm 的余量';
  }

  @override
  String agApart(String no) {
    return '尺寸上可与 P$no 合并，但识别码不同所以分开';
  }

  @override
  String agJoins(String no, String cm, String kg) {
    return '计算上可与 P$no 合并为一个托盘（高约${cm}cm・${kg}kg）';
  }

  @override
  String agShared(String n, String nos, String what) {
    return '$n 种商品与 $nos 分开放：$what';
  }

  @override
  String agMoved(String what, String why) {
    return '$what 由AI移到这里：$why';
  }

  @override
  String agAfter(String n, String what) {
    return 'AI方案之后移来的 $n 种商品：$what';
  }

  @override
  String get agLessons => '已学到的内容';

  @override
  String get agLessonsHelp => '从人工修改和委托中逐条增加。同样的修改出现两次，或由人设为“使用”的，将从下次分配开始使用。';

  @override
  String get agNoLessons => '暂无。修改分配并出库后会逐渐增加。';

  @override
  String get agCandidate => '候选';

  @override
  String get agActive => '使用中';

  @override
  String get agOff => '不使用';

  @override
  String get agUse => '使用';

  @override
  String get agStop => '不使用';

  @override
  String get agEdit => '修改文字';

  @override
  String get agAdd => '教给它';

  @override
  String get agAddHint => '例：同一厂家的商品放在一个托盘';

  @override
  String agSeen(String n) {
    return '$n次';
  }

  @override
  String agAgainst(String n) {
    return '不同做法 $n次';
  }

  @override
  String get agFromPerson => '由人教授';

  @override
  String get agFromChange => '来自修改';

  @override
  String agStats(String n, String p) {
    return '最近 $n 次：AI方案的 $p% 原样采用';
  }

  @override
  String agStatsBefore(String p) {
    return '（之前为 $p%）';
  }

  @override
  String get agStatsNone => '尚无采用的方案，暂无成绩';

  @override
  String agStatsHas(String a, String c, String e) {
    return '使用中的已学内容 $a 条・候选 $c 条・事例 $e 条';
  }

  @override
  String get frTitleWith => '总重量（含托盘）';

  @override
  String frNet(String kg) {
    return '不含托盘 $kg kg';
  }

  @override
  String get frWith => '包含托盘重量';

  @override
  String frListWith(String kg) {
    return '总重量 $kg kg（含托盘）';
  }

  @override
  String frWhere(String p, String w) {
    return '每托盘 $p kg ＋ 缠绕膜 $w kg（点此修改，或在系统设置 → 托盘与纸箱）';
  }

  @override
  String get s3Open => '用3D移动';

  @override
  String get s3NoTab => '无法打开3D画面。请使用浏览器版并允许弹出窗口。';

  @override
  String get s3Back => '在3D中移动后会立即同步到本画面。点击“保存计划”（3D画面为“保存”）即可保留。';

  @override
  String pzHeight(String h) {
    return '高约${h}cm';
  }

  @override
  String pzHigh(String h, String max) {
    return '高约${h}cm（超过上限${max}cm）';
  }

  @override
  String pzHighOk(String h, String max) {
    return '高约${h}cm（超过上限${max}cm・已允许）';
  }

  @override
  String get pzAllow => '确认并允许';

  @override
  String get pzAllowOff => '取消允许';

  @override
  String pzAllowTitle(String n, String h, String max) {
    return 'P$n：高约${h}cm（上限${max}cm）';
  }

  @override
  String get pzAllowBody =>
      '是否已确认卡车、集装箱和存放处放得下这个高度？\n允许后，仅此托盘可以超过上限码放。3D中的上限框线会保留。';

  @override
  String get pzAllowYes => '已确认，允许';

  @override
  String pzOver(String n) {
    return '比托盘大、会伸出的箱子: $n';
  }

  @override
  String pzSizeFits(String s, String h) {
    return '$s: 放得下（高约${h}cm）';
  }

  @override
  String pzSizeHigh(String s, String h, String max) {
    return '$s: 高约${h}cm，超过上限${max}cm';
  }

  @override
  String get pzCodes => '识别码（HL、BL等）不同的商品';

  @override
  String get pzCodesFit => '能放进一个托盘就放在一起';

  @override
  String get pzCodesNever => '一定分开';

  @override
  String get pzCodesFitHelp => '两个托盘的货物能全部放进一个托盘时放在一起，放不下时分开。';

  @override
  String get pzCodesNeverHelp => '即使只有一箱，也放在另一个托盘。';

  @override
  String psCodes(String s) {
    return '识别码不同的商品：$s';
  }

  @override
  String agShares(String c) {
    return '识别码 $c 放在一起（设置：能放进一个托盘就放在一起）';
  }

  @override
  String agOnlyClass(String c) {
    return '只有识别码 $c 的商品';
  }

  @override
  String get inpOfList => '定价的％';

  @override
  String inpList(String p) {
    return '定价 $p';
  }

  @override
  String inpNoList(String n) {
    return '$n 个商品定价不明，保持不变';
  }

  @override
  String inpListPacks(String n, String t) {
    return '$n 个商品的定价按箱、打或包计算，请确认是否为单个价格: $t';
  }

  @override
  String get inpPack => '按箱/打';

  @override
  String get inpPiece => '换算成单支';

  @override
  String get inpPackWhen => '按箱/打（数量是箱数或打数时）';

  @override
  String get inpPieceWhen => '换算成单支（数量是支数时）';

  @override
  String inpPiecesDone(String n, String t) {
    return '$n 个商品已换算成单支单价。如果数量是打数或箱数，金额会过低，请确认数量: $t';
  }

  @override
  String inpPiecesLeft(String n, String t) {
    return '$n 个商品除不尽或入数不明，保持不变（单价不四舍五入）: $t';
  }

  @override
  String shcUnitOdd(String n, String t) {
    return '有 $n 个商品按打或箱计数（$t），请确认数量与单价的单位一致';
  }

  @override
  String shcUnitUnknown(String t) {
    return '有无法转换成英文的单位: $t';
  }

  @override
  String get tqNav => '进出口问答';

  @override
  String get tqNavHelp => '日本贸易振兴机构与海关网页要点：单证、包装、规定、中国规则、税务';

  @override
  String get tqHint => '仅整理日本贸易振兴机构与海关网页所写内容（日文）。最终请向所列部门确认。';

  @override
  String get tqAskHint => '例：笔可以空运吗？';

  @override
  String get tqAsk => '问AI';

  @override
  String tqFound(String n) {
    return '$n 条';
  }

  @override
  String get tqNone => '没有匹配的问题，请换个词。';

  @override
  String tqOurs(String t) {
    return '在本系统中：$t';
  }

  @override
  String tqLast(String t) {
    return '最终确认：$t';
  }

  @override
  String get tqWho => '报关行・海关';

  @override
  String tqUpdated(String t) {
    return '网页更新 $t';
  }

  @override
  String tqChecked(String t) {
    return '阅读日 $t';
  }

  @override
  String get tqOld => '阅读已超过半年，请到原网页确认是否有变更。';

  @override
  String tqOpen(String t) {
    return '打开$t网页';
  }

  @override
  String get tqJetro => '日本贸易振兴机构';

  @override
  String get tqCustoms => '日本海关';

  @override
  String tqNoAi(String t) {
    return '无法使用AI（$t），请在下方问题中查找。';
  }

  @override
  String get tqNotSaid => '现有资料中没有答案。';

  @override
  String get tqPapers => '单证与申报';

  @override
  String get tqPapersHelp => 'INV、PL、申报、保存期限';

  @override
  String get tqPacking => '包装与运输';

  @override
  String get tqPackingHelp => '唛头、木托盘、运费、空运、危险品';

  @override
  String get tqRules => '出口管制';

  @override
  String get tqRulesHelp => '禁止品、品牌、许可、安全管制';

  @override
  String get tqChina => '中国的规定';

  @override
  String get tqChinaHelp => 'CCC、标签、增值税、化学物质';

  @override
  String get tqOrigin => 'HS编码与原产地';

  @override
  String get tqOriginHelp => '归类、原产地证、外国制商品';

  @override
  String get tqTerms => '贸易条件、保险、提单';

  @override
  String get tqTermsHelp => 'FOB、CIF、海运保险、电放提单';

  @override
  String get tqMoney => '货款与消费税';

  @override
  String get tqMoneyHelp => '退税、汇款、抵销、对关联公司的价格';

  @override
  String get tqImport => '进口与退货';

  @override
  String get tqImportHelp => '退货、次品、进口单证、玩具、样品';

  @override
  String get rdnTitle => '请确认读取结果';

  @override
  String get rdnSheet => '已读取的工作表（更改后重新读取）';

  @override
  String get rdnLook => '需要确认的事项';

  @override
  String get rdnOk => '已确认';

  @override
  String oplFromInvoice(String n) {
    return 'PL没有品号，已从同一文件的发票补上（$n 行，按顺序和数量核对）';
  }

  @override
  String oplDiffer(String n) {
    return '与发票数量不同的行：$n 行';
  }

  @override
  String oplDifferRow(String pl, String inv) {
    return 'PL $pl ／ 发票 $inv';
  }

  @override
  String oplUnnamed(String n) {
    return '没有品号的行：$n 行（只读取了箱和数量）';
  }

  @override
  String rtnTag(String n) {
    return '退货 $n';
  }

  @override
  String rtnNone(String n) {
    return '退货 $n（找不到对应的已到货订单）';
  }

  @override
  String get rtnBasisOnly => '只有一个已到货订单';

  @override
  String get rtnBasisExact => '与到货数量一致';

  @override
  String get rtnBasisLatest => '从最近的到货开始';

  @override
  String get rtnHelp => '退货（负数）会从对应订单的到货数中扣除，并恢复为未交货。如果不再补货，请在订单页面取消。';

  @override
  String rtnLeft(String n) {
    return '可扣除 $n';
  }

  @override
  String get rtnPickNone => '没有该商品的已到货订单（已出货的部分不能扣除）';

  @override
  String get rtnTooMany => '退货数量多于现有到货数（不含已出货）。请重新分配';

  @override
  String othTitle(String n) {
    return '其他项目 $n';
  }

  @override
  String get othBefore => '以前读取的项目（没有步骤记录）';

  @override
  String get othClose => '关闭';

  @override
  String agnHeldTitle(String n) {
    return '同一商品多出 $n 行（未录入）';
  }

  @override
  String agnAddedTitle(String n) {
    return '同一商品 $n 行已合计';
  }

  @override
  String get agnHelp => '文件中的行数多于订单，相加会超过订购数量，因此未录入。请确认是否属于其他订单，必要时手动修改数量。';

  @override
  String get agnHeld => '未录入';

  @override
  String get agnAdded => '已合计';

  @override
  String get irTitle => '计划外・待确认';

  @override
  String get irWasNone => '原缺货但已到货';

  @override
  String get irOverPromise => '多于答复数';

  @override
  String get irClosed => '已完成订单又到货';

  @override
  String get irCancelled => '取消后到货';

  @override
  String get irEarly => '答复前到货';

  @override
  String get irNoOrder => '订单中没有';

  @override
  String get irExtra => '多于订单数';

  @override
  String get irSameSlip => '同一单据已登记';

  @override
  String get irJan => 'JAN与订单不同';

  @override
  String get irCode => '货号与订单不同';

  @override
  String get irAmount => '金额≠数量×单价';

  @override
  String get irPrice => '单价与订单不同';

  @override
  String get irFree => '免费（0元）';

  @override
  String get irZero => '数量0（仅理由）';

  @override
  String get irEdited => '数量由人修改';

  @override
  String get irReturn => '退货';

  @override
  String irShowAll(String n) {
    return '全部行（$n）';
  }

  @override
  String irShowLook(String n) {
    return '待确认（$n）';
  }

  @override
  String irShowFlag(String what, String n) {
    return '$what（$n）';
  }

  @override
  String irSame(String no) {
    return '同一单据已在 $no 登记：仅保留记录，不计入到货数';
  }

  @override
  String get irLeftOut => '同一单据已在之前登记，未计入到货数';

  @override
  String get irCount => '作为另一次到货计入';

  @override
  String get irSeen => '标为已确认';

  @override
  String irSeenAll(String n) {
    return '全部标为已确认（$n行）';
  }

  @override
  String get irSeenNote => '备注（可选）';

  @override
  String irSeenBy(String who) {
    return '已确认 $who';
  }

  @override
  String irLook(String n) {
    return '待确认 $n行';
  }

  @override
  String get irOnlyLook => '仅显示待确认单据';

  @override
  String irSlip(String no) {
    return '单据 $no';
  }

  @override
  String irThen(String n) {
    return '到货时预定 $n';
  }

  @override
  String get irAddTitle => '作为新行加入订单';

  @override
  String get irAddHelp => '把订单中没有的商品加到所选订单，订购数不变。';

  @override
  String irLineState(String promised, String came) {
    return '预定 $promised・已到 $came';
  }

  @override
  String get irStateNone => '缺货';

  @override
  String get irStateClosed => '已完成';

  @override
  String get irCheck => '数据核对';

  @override
  String get irCheckHelp => '根据原始记录重新计算到货、入库、出库数并比较。仅查看，不做更改。';

  @override
  String irCheckOk(String n) {
    return '$n 行全部一致';
  }

  @override
  String irCheckBad(String n) {
    return '$n 件不一致';
  }

  @override
  String irBadRow(String what, String have, String want) {
    return '$what：当前 $have／记录 $want';
  }

  @override
  String get irBadDelivered => '到货数';

  @override
  String get irBadReceived => '单据合计多于到货数';

  @override
  String get irBadShipped => '出库数';

  @override
  String get irBadStock => '出库多于到货';

  @override
  String get irBadPaper => '分配多于单据';

  @override
  String get irBadPlace => '分配的案件';

  @override
  String get irTile => '计划外到货';

  @override
  String irTilePapers(String n) {
    return '单据 $n张';
  }

  @override
  String get irCame => '缺货→到货';

  @override
  String irCameMore(String n) {
    return '比预定多 $n';
  }

  @override
  String get ndNav => '缺少的文件';

  @override
  String get ndNavHelp => '有记录但缺少文件的项目，以及索取';

  @override
  String get ndHelp => '有记录但没有凭证文件的项目。放入文件后会自动消失。';

  @override
  String get ndNone => '没有缺少的文件';

  @override
  String ndCount(String n) {
    return '$n 件';
  }

  @override
  String ndDoneCount(String n) {
    return '已同意无资料（$n）';
  }

  @override
  String get ndExport => '出口文件（报关・货运公司）';

  @override
  String get ndSlip => '交货明细';

  @override
  String get ndBill => '请款单';

  @override
  String get ndPay => '汇款凭证';

  @override
  String get ndPermit => '出口许可书';

  @override
  String get ndBl => '提单・空运单';

  @override
  String ndWhySlip(String total, String qty) {
    return '到货 $total 中有 $qty 没有明细';
  }

  @override
  String ndWhyBill(String qty) {
    return '已到货的 $qty 还没有请款单';
  }

  @override
  String get ndWhyFile => '只有记录，没有文件';

  @override
  String get ndWhyPay => '已付款，但没有凭证';

  @override
  String get ndWhyShip => '已出货，但没有文件';

  @override
  String get ndOpen => '未索取';

  @override
  String ndAsked(String day) {
    return '索取中（$day 前）';
  }

  @override
  String ndLate(String day) {
    return '已过 $day';
  }

  @override
  String get ndAccepted => '同意无资料';

  @override
  String ndOrdered(String day) {
    return '订货日 $day';
  }

  @override
  String ndSince(String day) {
    return '自 $day';
  }

  @override
  String ndTimes(String n) {
    return '索取 $n 次';
  }

  @override
  String get ndAsk => '制作索取函';

  @override
  String get ndPut => '放入文件';

  @override
  String get ndPutDone => '已放入文件';

  @override
  String get ndOpenRecord => '打开记录';

  @override
  String get ndAccept => '同意无资料';

  @override
  String get ndAcceptAll => '全部同意无资料';

  @override
  String ndAcceptTitle(String n) {
    return '同意 $n 件无资料';
  }

  @override
  String get ndAcceptHelp => '从列表中移除，数量不变。之后仍可放入文件；如数量增加会再次显示。';

  @override
  String get ndReason => '理由（可选）';

  @override
  String get ndReasonHint => '例：过去的案件，没有保存资料';

  @override
  String get ndReopen => '恢复为未索取';

  @override
  String ndAskTitle(String who) {
    return '致 $who 的索取函';
  }

  @override
  String ndUntil(String day) {
    return '希望回复日 $day';
  }

  @override
  String get ndExcel => '商品一览Excel';

  @override
  String get ndAskHelp => '文字可自由修改，请粘贴到邮件等发送（不会自动发送）。过了希望日会以红色提醒。';

  @override
  String get ndCopy => '复制并标记为索取中';

  @override
  String get ndCopied => '已复制，并标记为索取中';

  @override
  String ndHomeTitle(String n) {
    return '缺少的文件　$n 件';
  }

  @override
  String ndHomeLate(String n) {
    return '已过期 $n 件';
  }

  @override
  String get ndHomeAll => '查看全部';

  @override
  String ndNotice(String n, String late) {
    return '$n 条记录缺少文件（已过期 $late 件）';
  }

  @override
  String get ndNoPaper => '已记录。因没有交货明细，已列入「缺少的文件」';

  @override
  String get ndProof => '已录入部分的明细，数量不增加';

  @override
  String get ndCountAs => '此明细的计数方式';

  @override
  String get ndCountAuto => '自动（按单据日期判断）';

  @override
  String get ndCountAllNew => '全部作为新到货';

  @override
  String get ndCountAllProof => '全部为已录入部分（不增加）';

  @override
  String ndCountSum(String proof, String fresh) {
    return '已录入 $proof ／ 新到货 $fresh';
  }

  @override
  String get ndToNew => '作为新到货计数';

  @override
  String get ndToProof => '改为已录入部分（数量退回）';

  @override
  String get ndErrRoom => '超过没有明细的到货数，不能作为已录入部分';
}
