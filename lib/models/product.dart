class Product {
  final int? id;
  final String name;
  final String category;
  int quantity;
  final DateTime? expirationDate;

  Product({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    this.expirationDate,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      quantity: json['quantity'] ?? 1,
      expirationDate: json['expirationDate'] != null
          ? DateTime.parse(json['expirationDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'quantity': quantity,
      if (expirationDate != null)
        'expirationDate': expirationDate!.toIso8601String(),
    };
  }
}
