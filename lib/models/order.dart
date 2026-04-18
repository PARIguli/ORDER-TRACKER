class Order {
  final int? id;
  final String customerName;
  final String productName;
  final String size;
  final int quantity;
  final double price;
  final String orderStatus; // 'pending' | 'delivered'
  final String paymentStatus; // 'pending' | 'received'
  final DateTime createdAt;

  Order({
    this.id,
    required this.customerName,
    required this.productName,
    this.size = '',
    this.quantity = 1,
    this.price = 0,
    this.orderStatus = 'pending',
    this.paymentStatus = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'customer_name': customerName,
        'product_name': productName,
        'size': size,
        'quantity': quantity,
        'price': price,
        'order_status': orderStatus,
        'payment_status': paymentStatus,
        'created_at': createdAt.toIso8601String(),
      };

  factory Order.fromMap(Map<String, dynamic> m) => Order(
        id: m['id'],
        customerName: m['customer_name'],
        productName: m['product_name'],
        size: m['size'] ?? '',
        quantity: m['quantity'] ?? 1,
        price: (m['price'] as num?)?.toDouble() ?? 0,
        orderStatus: m['order_status'] ?? 'pending',
        paymentStatus: m['payment_status'] ?? 'pending',
        createdAt: DateTime.tryParse(m['created_at'] ?? '') ?? DateTime.now(),
      );

  Order copyWith({
    int? id,
    String? customerName,
    String? productName,
    String? size,
    int? quantity,
    double? price,
    String? orderStatus,
    String? paymentStatus,
  }) =>
      Order(
        id: id ?? this.id,
        customerName: customerName ?? this.customerName,
        productName: productName ?? this.productName,
        size: size ?? this.size,
        quantity: quantity ?? this.quantity,
        price: price ?? this.price,
        orderStatus: orderStatus ?? this.orderStatus,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        createdAt: createdAt,
      );
}
