// 箱の実績と梱包の設定 (0289–0291): what is known of a product's carton
// — pieces in it (入数), its size, the empty carton (ダンボールだけ) and its
// packing (梱包材, only some) — and the pallet packed for. A carton weighs
// one piece (the knowledge) × 入数 + the empty carton + its packing.

double? _d(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}');
int? _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
String? _s(Object? v) => v == null || '$v'.trim().isEmpty ? null : '$v'.trim();

/// Where a part of a carton came from: pl (past packing lists), web (the
/// maker's catalog or site, found in the 下調べ), measured (put in here),
/// pl_ratio (an old list's weight split by ratio: for reference),
/// estimate (the AI's estimate when nothing was found: 0292).
enum PcCartonFrom { pl, web, measured, plRatio, estimate, none }

PcCartonFrom pcCartonFrom(Object? v) => switch ('$v') {
      'pl' => PcCartonFrom.pl,
      'web' => PcCartonFrom.web,
      'measured' => PcCartonFrom.measured,
      'pl_ratio' => PcCartonFrom.plRatio,
      'estimate' => PcCartonFrom.estimate,
      _ => PcCartonFrom.none,
    };

/// Looked for (0291–0292): found on the web, and estimated by the AI where
/// nothing was found.
typedef PcCartonLookup = ({int found, int estimated});

class PcCarton {
  const PcCarton({
    this.pcs,
    this.l,
    this.w,
    this.h,
    this.kg,
    this.kgFrom = PcCartonFrom.none,
    this.tare,
    this.tareFrom = PcCartonFrom.none,
    this.packing,
    this.dimsFrom = PcCartonFrom.none,
    this.family = false,
    this.note,
  });

  factory PcCarton.fromJson(Map<String, dynamic> j) => PcCarton(
        pcs: _i(j['pcs']),
        l: _d(j['l']),
        w: _d(j['w']),
        h: _d(j['h']),
        kg: _d(j['kg']),
        kgFrom: pcCartonFrom(j['kg_from']),
        tare: _d(j['tare']),
        tareFrom: pcCartonFrom(j['tare_from']),
        packing: _d(j['packing']),
        dimsFrom: pcCartonFrom(j['dims_from']),
        family: _s(j['match']) == 'family',
        note: _s(j['note']),
      );

  final int? pcs;
  final double? l, w, h;
  final double? kg;
  final PcCartonFrom kgFrom;

  /// The empty carton (ダンボールだけ), kg; null: estimated from its size.
  final double? tare;
  final PcCartonFrom tareFrom;

  /// Its packing material (梱包材), kg; null: none.
  final double? packing;
  final PcCartonFrom dimsFrom;

  /// Known only for another of the same series.
  final bool family;

  /// Why (the AI's reason for an estimate).
  final String? note;

  bool get sized => pcs != null && l != null && w != null && h != null;
}

/// An empty carton's weight from its size (cm): the board of a regular
/// carton × the board's weight per m² (as the packing AI estimates it).
double pcTareEstimate(double l, double w, double h, double boardKgM2) =>
    (((2 * l + 2 * w + 3) * (h + w)) / 10000 * boardKgM2 * 100).roundToDouble() / 100;

/// The pallet and packing settings (pc_settings 'pallet').
class PcPalletSettings {
  const PcPalletSettings({
    this.maxHeightCm = 140,
    this.baseLCm = 110,
    this.baseWCm = 110,
    this.deckCm = 15,
    this.maxKg = 800,
    this.palletKg = 20,
    this.wrapKg = 0.5,
    this.packingKg = 0.1,
    this.boardKgM2 = 0.65,
  });

  factory PcPalletSettings.fromJson(Object? v) {
    final j = (v is Map ? v : const {}).cast<String, dynamic>();
    const d = PcPalletSettings();
    return PcPalletSettings(
      maxHeightCm: _d(j['max_height_cm']) ?? d.maxHeightCm,
      baseLCm: _d(j['base_l_cm']) ?? d.baseLCm,
      baseWCm: _d(j['base_w_cm']) ?? d.baseWCm,
      deckCm: _d(j['deck_cm']) ?? d.deckCm,
      maxKg: _d(j['max_kg']) ?? d.maxKg,
      palletKg: _d(j['pallet_kg']) ?? d.palletKg,
      wrapKg: _d(j['wrap_kg']) ?? d.wrapKg,
      packingKg: _d(j['packing_kg']) ?? d.packingKg,
      boardKgM2: _d(j['board_kg_m2']) ?? d.boardKgM2,
    );
  }

  /// The height not to pass, with the pallet (cm).
  final double maxHeightCm;
  final double baseLCm, baseWCm, deckCm;

  /// The heaviest a pallet may be (kg).
  final double maxKg;

  /// The pallet itself, and its wrap and bands (kg, per pallet).
  final double palletKg, wrapKg;

  /// The packing material put in when a product needs it (kg per carton).
  final double packingKg;

  /// The board's weight per m², to estimate an empty carton.
  final double boardKgM2;

  Map<String, dynamic> toJson() => {
        'max_height_cm': maxHeightCm,
        'base_l_cm': baseLCm,
        'base_w_cm': baseWCm,
        'deck_cm': deckCm,
        'max_kg': maxKg,
        'pallet_kg': palletKg,
        'wrap_kg': wrapKg,
        'packing_kg': packingKg,
        'board_kg_m2': boardKgM2,
      };
}
