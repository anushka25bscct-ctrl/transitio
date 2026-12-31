class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.businessName = '',
    this.phone = '',
    this.email = '',
    this.address = '',
  });

  final String id;
  final String name;
  final String businessName;
  final String phone;
  final String email;
  final String address;

  Customer copyWith({
    String? id,
    String? name,
    String? businessName,
    String? phone,
    String? email,
    String? address,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      businessName: businessName ?? this.businessName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
    );
  }
}
