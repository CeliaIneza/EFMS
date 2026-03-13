class UserProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String roleName;
  final String departmentName;
  final String? departmentId;
  final bool isAdmin;
  final bool isActive;
  final bool resetRequested;
  final String dateJoined;
  final String? lastLogin;

  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.roleName,
    required this.departmentName,
    this.departmentId,
    required this.isAdmin,
    required this.isActive,
    required this.resetRequested,
    required this.dateJoined,
    this.lastLogin,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final dept = json['department'] as Map<String, dynamic>?;
    return UserProfile(
      id: (json['id'] ?? '').toString(),
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      roleName: (json['role_name'] ?? '').toString(),
      departmentName: (json['department_name'] ?? dept?['display_name'] ?? '').toString(),
      departmentId: dept?['id']?.toString(),
      isAdmin: json['is_admin'] == true,
      isActive: json['is_active'] != false,
      resetRequested: json['reset_requested'] == true,
      dateJoined: (json['date_joined'] ?? '').toString(),
      lastLogin: json['last_login']?.toString(),
    );
  }

  String get department => departmentName;

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? fullName,
    String? email,
    bool? isActive,
  }) {
    return UserProfile(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? '${firstName ?? this.firstName} ${lastName ?? this.lastName}',
      email: email ?? this.email,
      roleName: roleName,
      departmentName: departmentName,
      departmentId: departmentId,
      isAdmin: isAdmin,
      isActive: isActive ?? this.isActive,
      resetRequested: resetRequested,
      dateJoined: dateJoined,
      lastLogin: lastLogin,
    );
  }
}
