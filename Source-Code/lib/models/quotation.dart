import 'product.dart';
import '../utils/discount_calculator.dart';

class QuotationItem {
  const QuotationItem({
    required this.product,
    required this.calculation,
  });

  final Product product;
  final DiscountCalculationResult calculation;

  int get quantity => calculation.quantity;
  double get subtotal => calculation.subtotal;
  double get discountPercent => calculation.discountPercent;
  double get discountAmount => calculation.discountAmount;
  double get finalTotal => calculation.finalTotal;
}

class Quotation {
  const Quotation({
    required this.id,
    required this.customerName,
    required this.createdAt,
    required this.items,
  });

  final String id;
  final String customerName;
  final DateTime createdAt;
  final List<QuotationItem> items;

  double get subtotal => _round(
        items.fold(0.0, (sum, item) => sum + item.subtotal),
      );

  double get totalDiscount => _round(
        items.fold(0.0, (sum, item) => sum + item.discountAmount),
      );

  double get grandTotal => _round(
        items.fold(0.0, (sum, item) => sum + item.finalTotal),
      );

  static double _round(double value) => (value * 100).roundToDouble() / 100;
}
