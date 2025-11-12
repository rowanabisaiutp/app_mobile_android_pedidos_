enum UserRole { admin, delivery }

class User {
  final String id;
  final String name;
  final UserRole role;

  User({
    required this.id,
    required this.name,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role.name,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    name: json['name'] as String,
    role: UserRole.values.firstWhere((e) => e.name == json['role']),
  );

  String getRoleLabel() {
    return role == UserRole.admin ? 'Administrador' : 'Repartidor';
  }
}

