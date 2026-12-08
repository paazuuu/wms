import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/data/packing_pdf.dart';
import 'package:wms_mobile/l10n/app_localizations_ja.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the printed packing list is made, with the weights', () async {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000009',
      status: 'planned',
      pallets: [PcPallet(no: 1, weightKg: 20)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 30, label: '商品A', unitWeightG: 250),
        PcPackLine(lineId: 2, pallet: 1, qty: 10, label: '商品B'),
      ],
    );
    final bytes = await buildPackingListPdf(AppLocalizationsJa(), s);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });
}
