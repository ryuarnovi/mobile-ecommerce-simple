class OrderItem {
  final int productId;
  final String productName;
  final int price;
  final int quantity;
  final String imageUrl;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'product_id': productId,
      'product_name': productName,
      'price': price,
      'quantity': quantity,
      'image_url': imageUrl,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: int.tryParse(map['product_id'].toString()) ?? 0,
      productName: map['product_name'] ?? '',
      price: int.tryParse(map['price'].toString()) ?? 0,
      quantity: int.tryParse(map['quantity'].toString()) ?? 1,
      imageUrl: map['image_url'] ?? '',
    );
  }
}

class Order {
  final int id;
  final String orderNumber;
  final String orderDate;
  final String address;
  final String city;
  final String province;
  final String postalCode;
  final String phone;
  final int subtotal;
  final int shippingCost;
  final int total;
  final String paymentMethod;
  final String estimatedTime;
  final String status;
  final String? paymentProof;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.orderNumber,
    required this.orderDate,
    required this.address,
    required this.city,
    required this.province,
    required this.postalCode,
    required this.phone,
    required this.subtotal,
    required this.shippingCost,
    required this.total,
    required this.paymentMethod,
    required this.estimatedTime,
    required this.status,
    this.paymentProof,
    required this.items,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    List<OrderItem> itemList = [];
    if (map['items'] != null) {
      if (map['items'] is List) {
        itemList = (map['items'] as List)
            .map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
            .toList();
      }
    }

    return Order(
      id: int.tryParse(map['id'].toString()) ?? 0,
      orderNumber: map['order_number'] ?? '',
      orderDate: map['order_date'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      province: map['province'] ?? '',
      postalCode: map['postal_code'] ?? '',
      phone: map['phone'] ?? '',
      subtotal: int.tryParse(map['subtotal'].toString()) ?? 0,
      shippingCost: int.tryParse(map['shipping_cost'].toString()) ?? 0,
      total: int.tryParse(map['total'].toString()) ?? 0,
      paymentMethod: map['payment_method'] ?? '',
      estimatedTime: map['estimated_time'] ?? '',
      status: map['status'] ?? 'belum dibayar',
      paymentProof: map['payment_proof'],
      items: itemList,
    );
  }
}
