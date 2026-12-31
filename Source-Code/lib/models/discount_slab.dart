class DiscountSlab {
  const DiscountSlab({
    required this.id,
    required this.minQuantity,
    this.maxQuantity,
    required this.discountPercent,
  });

  final String id;
  final int minQuantity;
  final int? maxQuantity;
  final double discountPercent;

  String get rangeLabel =>
      maxQuantity == null ? '$minQuantity+' : '$minQuantity – $maxQuantity';

  DiscountSlab copyWith({
    String? id,
    int? minQuantity,
    int? maxQuantity,
    double? discountPercent,
    bool clearMaxQuantity = false,
  }) {
    return DiscountSlab(
      id: id ?? this.id,
      minQuantity: minQuantity ?? this.minQuantity,
      maxQuantity: clearMaxQuantity ? null : (maxQuantity ?? this.maxQuantity),
      discountPercent: discountPercent ?? this.discountPercent,
    );
  }
}
