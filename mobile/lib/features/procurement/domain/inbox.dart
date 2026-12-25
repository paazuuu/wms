import '../data/doc_name.dart';
import 'order.dart';
import 'procurement.dart';

// 書類を入れる（試験版, 0314）: where a paper goes, told from its name and,
// failing that, from the words in it. Only a likely place: a person sees it
// and can choose another before anything is read or kept.

enum PcInboxKind { order, answer, reply, confirm, delivery, bill, transfer, packing, invoice, permit, bl }

extension PcInboxKindX on PcInboxKind {
  /// Recorded on one order's supplier (its case).
  bool get onCase => const {PcInboxKind.answer, PcInboxKind.reply, PcInboxKind.confirm}.contains(this);

  /// Kept with a shipment.
  bool get onShipment => const {PcInboxKind.packing, PcInboxKind.invoice, PcInboxKind.permit, PcInboxKind.bl}.contains(this);

  bool get needsSupplier => this == PcInboxKind.delivery || this == PcInboxKind.bill;

  PcStepKind? get step => switch (this) {
        PcInboxKind.answer => PcStepKind.answer,
        PcInboxKind.reply => PcStepKind.reply,
        PcInboxKind.confirm => PcStepKind.confirm,
        _ => null,
      };

  /// The document's kind on the shipment.
  String? get docKind => switch (this) {
        PcInboxKind.packing => 'packing_list',
        PcInboxKind.invoice => 'invoice',
        PcInboxKind.permit => 'other:export_permit',
        PcInboxKind.bl => 'other:bl_awb',
        _ => null,
      };
}

/// The kind a file's name says; null when it does not.
PcInboxKind? pcInboxKindOfName(String fileName) {
  final n = parseDocName(fileName);
  if (RegExp(r'正式発注|正式注文|発注確定').hasMatch(fileName)) return PcInboxKind.confirm;
  if (RegExp(r'最終案|最終回答').hasMatch(fileName)) return PcInboxKind.reply;
  bool has(PcNameKind k) => n.kinds.contains(k);
  if (has(PcNameKind.transfer)) return PcInboxKind.transfer;
  if (has(PcNameKind.exportPermit)) return PcInboxKind.permit;
  // 請求書兼納品明細: the bill's screen records the delivery as well.
  if (has(PcNameKind.bill)) return PcInboxKind.bill;
  if (has(PcNameKind.delivery)) return PcInboxKind.delivery;
  if (has(PcNameKind.answerFix)) return PcInboxKind.reply;
  if (has(PcNameKind.answer)) return PcInboxKind.answer;
  if (has(PcNameKind.bl)) return PcInboxKind.bl;
  if (has(PcNameKind.pl)) return PcInboxKind.packing;
  if (has(PcNameKind.inv)) return PcInboxKind.invoice;
  if (has(PcNameKind.order) || fileName.contains('発注')) return PcInboxKind.order;
  return null;
}

/// The kind the words of a paper say (its first lines). A bill names the
/// account to pay to (お振込先): only what a slip itself says is a transfer.
PcInboxKind? pcInboxKindOfText(String text) {
  final t = text.replaceAll(RegExp(r'[\s　]'), '').toUpperCase();
  bool has(String re) => RegExp(re).hasMatch(t);
  // Some permits print no title a program can read: the customs' own words.
  if (has('輸出許可|<(AIR|SEA)/EXP>|申告種別区分あて先税関')) return PcInboxKind.permit;
  if (has('振込受付|振込金額|振込控|送金金額')) return PcInboxKind.transfer;
  if (has('請求書|御請求|ご請求')) return PcInboxKind.bill;
  if (has('BILLOFLADING|AIRWAYBILL|国際複合一貫輸送')) return PcInboxKind.bl;
  if (has('PACKINGLIST')) return PcInboxKind.packing;
  // A PL with no title: cartons, and their size or weight.
  if (has('箱番号|箱号|箱號|CTNNO|CARTONNO') && has('重量|サイズ|尺寸|长|長さ|WEIGHT|KG')) return PcInboxKind.packing;
  if (has('INVOICE')) return PcInboxKind.invoice;
  if (has('納品書|納品明細')) return PcInboxKind.delivery;
  if (has('正式発注')) return PcInboxKind.confirm;
  if (has('注文回答|提供可能|回答数')) return PcInboxKind.answer;
  // By the columns, when nothing says what it is (0328). What went out on a
  // day, with the supplier's own slip number: a delivery note.
  if (has('売上日|売上NO|売上数|伝票番号|伝票NO|出荷予定|納品日|出荷日|納品数量') && !has('見積')) {
    return has('発注数量.*納品数量') ? PcInboxKind.answer : PcInboxKind.delivery;
  }
  // A price asked, a day it comes, or 〇 and × against the stock: an answer.
  if (has('CT[）)]個数|見積NO|見積単価|見積金額|見積日付|確定数|見込数|掛率|原価率|納期') || (has('在庫') && has('[〇○×✕]')) || has('小売価格.*数量')) {
    return PcInboxKind.answer;
  }
  if (has('発注書|注文書|発注表|注文希望|希望数|発注数|注文数|注文CT数|注文合計')) return PcInboxKind.order;
  return null;
}

/// An order's supplier a paper may be for; [day]: the order's day is the
/// one the file's name gives.
typedef PcInboxCase = ({int caseId, int orderId, String orderNo, DateTime? wishDate, String supplier, bool day, bool fits});

/// The cases a paper of [kind] may be for, the likeliest first: of the
/// supplier (when known), the order's day in the file's name, standing at
/// the step the paper is for, the newest.
List<PcInboxCase> pcInboxCases(List<PcOrderRow> rows, PcInboxKind kind, {String? supplier, List<DateTime> dates = const []}) {
  final want = switch (kind) {
    PcInboxKind.answer => {PcStatus.inquiry},
    PcInboxKind.reply => {PcStatus.answered},
    PcInboxKind.confirm => {PcStatus.answered, PcStatus.replied},
    _ => const <PcStatus>{},
  };
  final out = <PcInboxCase>[
    for (final o in rows)
      if (!o.closed && !o.draft)
        for (final (caseId, name, status, _, _) in o.suppliers)
          if (supplier == null || name == supplier || sameParty(name, supplier) == true)
            (
              caseId: caseId,
              orderId: o.id,
              orderNo: o.orderNo,
              wishDate: o.wishDate,
              supplier: name,
              day: o.wishDate != null && dates.any((d) => d == DateTime(o.wishDate!.year, o.wishDate!.month, o.wishDate!.day)),
              fits: want.contains(status),
            ),
  ];
  int score(PcInboxCase c) => (c.day ? 2 : 0) + (c.fits ? 1 : 0);
  return out
    ..sort((a, b) {
      final s = score(b).compareTo(score(a));
      return s != 0 ? s : (b.wishDate ?? DateTime(2000)).compareTo(a.wishDate ?? DateTime(2000));
    });
}

/// Whether the first of [cases] is the one: the only one of the day the
/// name gives, or the only one at all. Else it is a guess (目星).
bool pcInboxSure(List<PcInboxCase> cases) => cases.length == 1 || cases.where((c) => c.day).length == 1;
