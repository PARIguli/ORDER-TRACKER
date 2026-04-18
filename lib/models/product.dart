class Product {
  final int? id;
  final String name;

  Product({this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory Product.fromMap(Map<String, dynamic> m) =>
      Product(id: m['id'], name: m['name']);
}
