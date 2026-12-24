import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/features/procurement/domain/carton.dart';
import 'package:wms_mobile/features/procurement/domain/procurement.dart';
import 'package:wms_mobile/features/shipping/data/packing_pdf.dart';
import 'package:wms_mobile/features/shipping/domain/house_pl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the printed packing list is made, 300 cartons over many pages', () async {
    const s = PcShipment(
      id: 1,
      shipNo: 'SH-000009',
      status: 'planned',
      pallets: [PcPallet(no: 1, weightKg: 20)],
      lines: [
        PcPackLine(lineId: 1, pallet: 1, qty: 3000, label: '商品A', productCode: 'A-1', unitWeightG: 250),
        PcPackLine(lineId: 2, pallet: 1, qty: 10, label: '商品B'),
      ],
    );
    final bytes = await buildPackingListPdf(s, housePl(s.lines, const {'A-1': PcCarton(pcs: 10, l: 40, w: 30, h: 20)}),
        inks: const {'A-1': PcPenInk(applies: true, need: true, ink: 'oil')});
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });
}
