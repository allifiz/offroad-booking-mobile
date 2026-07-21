enum UserRole { customer, driver, admin, unknown }

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    required this.status,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final roleValue = json['role']?.toString().toLowerCase();
    return User(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      role: UserRole.values.firstWhere(
        (role) => role.name == roleValue,
        orElse: () => UserRole.unknown,
      ),
      status: json['status']?.toString() ?? 'unknown',
    );
  }

  final int id;
  final String name;
  final String email;
  final String? phone;
  final UserRole role;
  final String status;
}
