class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    this.description = '',
  });

  final String id;
  final String name;
  final double price;
  final String unit;
  final String description;

  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? unit,
    String? description,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      description: description ?? this.description,
    );
  }
}
