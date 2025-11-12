class Category {
  final String id;
  final String name;
  final String color; // Color en formato hex
  final String? description;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    required this.color,
    this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      color: json['color'],
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Category copyWith({
    String? id,
    String? name,
    String? color,
    String? description,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
