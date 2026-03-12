enum UserRole { admin, manager, staff }

class UserProfile {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String department;
  final UserRole role;

  const UserProfile({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.department,
    required this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final roleRaw = (json['role'] ?? 'staff').toString().toLowerCase();
    final role = switch (roleRaw) {
      'admin' => UserRole.admin,
      'manager' => UserRole.manager,
      _ => UserRole.staff,
    };
    return UserProfile(
      id: (json['id'] ?? json['user_id'] ?? '').toString(),
      email: (json['email'] ?? json['username'] ?? '').toString(),
      firstName: (json['first_name'] ?? json['firstName'])?.toString(),
      lastName: (json['last_name'] ?? json['lastName'])?.toString(),
      department: (json['department'] ?? '').toString(),
      role: role,
    );
  }

  String get displayName {
    final buf = StringBuffer();
    if (firstName != null && firstName!.isNotEmpty) buf.write(firstName);
    if (lastName != null && lastName!.isNotEmpty) {
      if (buf.isNotEmpty) buf.write(' ');
      buf.write(lastName);
    }
    if (buf.isEmpty) return email;
    return buf.toString();
  }

  bool get isAdmin => role == UserRole.admin;
}

