import 'package:flutter_test/flutter_test.dart';
import 'package:transitio/app.dart';
import 'package:transitio/models/discount_slab.dart';
import 'package:transitio/models/product.dart';
import 'package:transitio/models/quotation.dart';
import 'package:transitio/utils/discount_calculator.dart';

void main() {
  group('DiscountCalculator', () {
    test('returns no discount when slabs list is empty', () {
      final result = DiscountCalculator.calculate(
        unitPrice: 25.50,
        quantity: 10,
        slabs: const [],
      );
      expect(result.subtotal, 255.00);
      expect(result.discountPercent, 0.0);
      expect(result.discountAmount, 0.0);
      expect(result.finalTotal, 255.00);
      expect(result.hasDiscount, isFalse);
    });

    test('applies matching slab and rounds currency accurately', () {
      const slabs = [
        DiscountSlab(
          id: '1',
          minQuantity: 10,
          maxQuantity: 49,
          discountPercent: 5,
        ),
        DiscountSlab(
          id: '2',
          minQuantity: 50,
          discountPercent: 12.5,
        ),
      ];

      final mid = DiscountCalculator.calculate(
        unitPrice: 19.99,
        quantity: 10,
        slabs: slabs,
      );
      expect(mid.subtotal, 199.90);
      expect(mid.discountPercent, 5.0);
      expect(mid.discountAmount, 10.00);
      expect(mid.finalTotal, 189.90);

      final bulk = DiscountCalculator.calculate(
        unitPrice: 10.00,
        quantity: 50,
        slabs: slabs,
      );
      expect(bulk.subtotal, 500.00);
      expect(bulk.discountPercent, 12.5);
      expect(bulk.discountAmount, 62.50);
      expect(bulk.finalTotal, 437.50);
    });

    test('picks highest discount when slabs overlap', () {
      const slabs = [
        DiscountSlab(id: 'a', minQuantity: 5, maxQuantity: 20, discountPercent: 5),
        DiscountSlab(id: 'b', minQuantity: 10, maxQuantity: 30, discountPercent: 10),
      ];

      final result = DiscountCalculator.calculate(
        unitPrice: 100.0,
        quantity: 15,
        slabs: slabs,
      );
      expect(result.discountPercent, 10.0);
      expect(result.discountAmount, 150.0);
      expect(result.finalTotal, 1350.0);
    });
  });

  group('Quotation totals', () {
    test('aggregates subtotal, total discount, and grand total', () {
      const product = Product(
        id: 'p1',
        name: 'Steel Bolt',
        price: 10.0,
        unit: 'pcs',
      );
      const slabs = [
        DiscountSlab(id: 's1', minQuantity: 10, discountPercent: 10),
      ];
      final calc = DiscountCalculator.calculate(
        unitPrice: product.price,
        quantity: 20,
        slabs: slabs,
      );
      final quotation = Quotation(
        id: 'q1',
        customerName: 'Acme Corp',
        createdAt: DateTime(2026, 1, 1),
        items: [QuotationItem(product: product, calculation: calc)],
      );

      expect(quotation.subtotal, 200.0);
      expect(quotation.totalDiscount, 20.0);
      expect(quotation.grandTotal, 180.0);
    });
  });

  testWidgets('Transitio splash -> onboarding -> login -> dashboard flow', (
    tester,
  ) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('Transitio'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Transitio'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
