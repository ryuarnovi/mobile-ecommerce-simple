class CartItem {
  final int id;
  final String name;
  final String imageUrl;
  final int price;
  final String brand;
  final String category;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.brand,
    required this.category,
    this.quantity = 1,
  });

  // Convert to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'brand': brand,
      'category': category,
      'quantity': quantity,
    };
  }

  // Create from Map
  factory CartItem.fromMap(Map<String, dynamic> map) {
    final priceValue = map['price'];
    final price = priceValue is int
        ? priceValue
        : int.tryParse(priceValue.toString()) ?? 0;

    return CartItem(
      id: map['id'],
      name: map['name'],
      imageUrl: map['imageUrl'],
      price: price,
      brand: map['brand'],
      category: map['category'],
      quantity: map['quantity'],
    );
  }

  // Copy with new quantity
  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      name: name,
      imageUrl: imageUrl,
      price: price,
      brand: brand,
      category: category,
      quantity: quantity ?? this.quantity,
    );
  }
}