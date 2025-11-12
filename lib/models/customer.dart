class Customer {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;

  Customer({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
      };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json['id'],
        name: json['name'],
        phone: json['phone'],
        email: json['email'],
        address: json['address'],
      );

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? address,
  }) =>
      Customer(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        address: address ?? this.address,
      );
}

