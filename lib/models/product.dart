class Product {
  final int id;
  final String title;
  final String? description;
  final double price;
  final int stock;
  final String? image;
  final int? categoryId;

  Product({
    required this.id,
    required this.title,
    this.description,
    required this.price,
    required this.stock,
    this.image,
    this.categoryId,
  });

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: (m['id'] as num).toInt(),
        title: m['title'] as String,
        description: m['description'] as String?,
        price: (m['price'] as num).toDouble(),
        stock: (m['stock'] as num?)?.toInt() ?? 0,
        image: m['image'] as String?,
        categoryId: m['category_id'] == null ? null : (m['category_id'] as num).toInt(),
      );
}
