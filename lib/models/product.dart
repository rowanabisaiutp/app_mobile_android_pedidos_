class Product {
  final String id;
  final String name;
  final double price;
  final String? description;
  final String? categoryId;
  final String? imageUrl;
  final String emoji;

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.categoryId,
    this.imageUrl,
    this.emoji = '🍔',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'description': description,
        'categoryId': categoryId,
        'imageUrl': imageUrl,
        'emoji': emoji,
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        name: json['name'],
        price: json['price'].toDouble(),
        description: json['description'],
        categoryId: json['categoryId'],
        imageUrl: json['imageUrl'],
        emoji: json['emoji'] ?? '🍔',
      );

  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? description,
    String? categoryId,
    String? imageUrl,
    String? emoji,
  }) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
        description: description ?? this.description,
        categoryId: categoryId ?? this.categoryId,
        imageUrl: imageUrl ?? this.imageUrl,
        emoji: emoji ?? this.emoji,
      );
}

