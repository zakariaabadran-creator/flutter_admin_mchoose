class Product {
  final String id;
  final String name;
  final double price;
  final String description;
  final String image;
  final int? categoryId;
  final String seoDescription;
  final int stock;
  final int quantity;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.image,
    this.categoryId,
    this.seoDescription = '',
    this.stock = 0,
    this.quantity = 1,
  });

  // --- الحل السحري: Getter يخلي imageUrl تشتغل حتى لو ناديتها بالغلط ---
  String get getter => image;

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toString() ?? '',
      name: map['name'] ?? '',
      price: (map['price'] is int)
          ? (map['price'] as int).toDouble()
          : (double.tryParse(map['price']?.toString() ?? '0') ?? 0.0),
      description: map['description'] ?? '',
      image: map['image'] ?? map['image_url'] ?? '',
      // الحل لخطأ String to int?
      categoryId: int.tryParse(map['category_id']?.toString() ?? ''),
      seoDescription: map['seo_description'] ?? '',
      stock: int.tryParse(map['stock']?.toString() ?? '0') ?? 0,
      // امسح السطر المكرر اللي كان فوق، وخلي واحد بس هنا في الآخر
      quantity: int.tryParse(map['quantity']?.toString() ?? '1') ?? 1,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'image_url': image, // تم التصحيح هنا
      'category_id': categoryId,
      'seo_description': seoDescription,
      'stock': stock,
      'quantity': quantity,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? description,
    String? image,
    int? categoryId,
    String? seoDescription,
    int? stock,
    int? quantity,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      image: image ?? this.image,
      categoryId: categoryId ?? this.categoryId,
      seoDescription: seoDescription ?? this.seoDescription,
      stock: stock ?? this.stock,
      quantity: quantity ?? this.quantity,
    );
  }
}
