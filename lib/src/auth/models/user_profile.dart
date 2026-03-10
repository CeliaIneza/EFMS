enum UserRole { user, admin }

class UserProfile {
  final String id;
  final String username;
  final String department;
  final UserRole role;

  const UserProfile({
    required this.id,
    required this.username,
    required this.department,
    required this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final roleRaw = (json['role'] ?? 'user').toString().toLowerCase();
    final role = roleRaw == 'admin' ? UserRole.admin : UserRole.user;
    return UserProfile(
      id: (json['id'] ?? json['user_id'] ?? '').toString(),
      username: (json['username'] ?? json['email'] ?? '').toString(),
      department: (json['department'] ?? '').toString(),
      role: role,
    );
  }
}

