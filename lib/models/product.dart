class Product {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String category;
  final bool inStock;
  final String? imageUrl;
  final DateTime created;
  final DateTime updated;

  Product({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.category,
    this.inStock = true,
    this.imageUrl,
    required this.created,
    required this.updated,
  });

  /// Creates a Product instance from a JSON map
  /// Used when fetching data from Pocketbase API
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      inStock: json['in_stock'] as bool? ?? true,
      imageUrl: json['image_url'] as String?,
      created: DateTime.parse(json['created'] as String),
      updated: DateTime.parse(json['updated'] as String),
    );
  }

  /// Converts a Product instance to a JSON map
  /// Used when sending data to Pocketbase API (create/update operations)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'in_stock': inStock,
      'image_url': imageUrl,
    };
  }

  /// Creates a copy of this Product with specified fields updated
  /// Useful for immutable state management
  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? category,
    bool? inStock,
    String? imageUrl,
    DateTime? created,
    DateTime? updated,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      inStock: inStock ?? this.inStock,
      imageUrl: imageUrl ?? this.imageUrl,
      created: created ?? this.created,
      updated: updated ?? this.updated,
    );
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, price: \$$price, category: $category, inStock: $inStock)';
  }
}

/// Available product categories
class ProductCategory {
  static const String electronics = 'Electronics';
  static const String clothing = 'Clothing';
  static const String food = 'Food';
  static const String books = 'Books';
  static const String other = 'Other';

  static const List<String> all = [
    electronics,
    clothing,
    food,
    books,
    other,
  ];
}
