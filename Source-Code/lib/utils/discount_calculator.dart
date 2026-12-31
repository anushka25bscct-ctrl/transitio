import '../models/discount_slab.dart';

class DiscountCalculationResult {
  const DiscountCalculationResult({
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    required this.appliedSlab,
    required this.discountPercent,
    required this.discountAmount,
    required this.finalTotal,
  });

  final int quantity;
  final double unitPrice;
  final double subtotal;
  final DiscountSlab? appliedSlab;
  final double discountPercent;
  final double discountAmount;
  final double finalTotal;

  bool get hasDiscount => discountAmount > 0;
}

abstract final class DiscountCalculator {
  static double _roundCurrency(double value) =>
      (value * 100).roundToDouble() / 100;

  /// Finds the matching [DiscountSlab] for [quantity].
  ///
  /// When multiple slabs overlap, the slab with the highest [DiscountSlab.discountPercent]
  /// (and highest [DiscountSlab.minQuantity] as tie-breaker) is selected.
  static DiscountSlab? findApplicableSlab({
    required int quantity,
    required List<DiscountSlab> slabs,
  }) {
    if (quantity <= 0 || slabs.isEmpty) return null;

    DiscountSlab? best;
    for (final slab in slabs) {
      final matchesMin = quantity >= slab.minQuantity;
      final matchesMax =
          slab.maxQuantity == null || quantity <= slab.maxQuantity!;
      if (!matchesMin || !matchesMax) continue;

      if (best == null ||
          slab.discountPercent > best.discountPercent ||
          (slab.discountPercent == best.discountPercent &&
              slab.minQuantity > best.minQuantity)) {
        best = slab;
      }
    }
    return best;
  }

  /// Calculates subtotal, applicable bulk discount, discount amount, and final total.
  static DiscountCalculationResult calculate({
    required double unitPrice,
    required int quantity,
    required List<DiscountSlab> slabs,
  }) {
    final safePrice = unitPrice < 0 ? 0.0 : unitPrice;
    final safeQty = quantity < 0 ? 0 : quantity;

    final subtotal = _roundCurrency(safePrice * safeQty);
    final slab = findApplicableSlab(quantity: safeQty, slabs: slabs);
    final discountPercent = slab?.discountPercent ?? 0.0;
    final clampedPercent = discountPercent.clamp(0.0, 100.0);
    final discountAmount = _roundCurrency(subtotal * (clampedPercent / 100.0));
    final finalTotal = _roundCurrency(subtotal - discountAmount);

    return DiscountCalculationResult(
      quantity: safeQty,
      unitPrice: safePrice,
      subtotal: subtotal,
      appliedSlab: slab,
      discountPercent: clampedPercent,
      discountAmount: discountAmount,
      finalTotal: finalTotal,
    );
  }
}
