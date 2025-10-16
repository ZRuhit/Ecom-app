class CartItem {
  final int id;
  final int productId;
  final String title;
  final double price;
  int quantity;
  final String? image;

  CartItem({
    required this.id,
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
    this.image,
  });

  double get total => price * quantity;

  factory CartItem.fromMap(Map<String, dynamic> m) => CartItem(
        id: (m['id'] as num).toInt(),
        productId: (m['product_id'] as num).toInt(),
        title: m['title'] ?? (m['product']?['title'] ?? ''),
        price: (m['price'] as num).toDouble(),
        quantity: (m['quantity'] as num).toInt(),
        image: m['image'] ?? (m['product']?['image']),
      );
}
