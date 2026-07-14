enum UserRole {
  customer,
  admin,
}

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone = '',
    this.address = '',
  });

  bool get isAdmin => role == UserRole.admin;

  AppUser copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    UserRole? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role ?? this.role,
    );
  }

  factory AppUser.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return AppUser(
      id: id,
      fullName: map['fullName']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      role: map['role'] == 'admin'
          ? UserRole.admin
          : UserRole.customer,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role.name,
    };
  }
}