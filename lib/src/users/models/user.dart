class EfmsUser {
  final String id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String roleName;
  final String departmentName;
  final String? departmentId;
  final bool isActive;
  final bool isAdmin;
  final bool resetRequested;
  final String dateJoined;
  final String? lastLogin;

  const EfmsUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.roleName,
    required this.departmentName,
    this.departmentId,
    required this.isActive,
    required this.isAdmin,
    required this.resetRequested,
    required this.dateJoined,
    this.lastLogin,
  });

  factory EfmsUser.fromJson(Map<String, dynamic> json) {
    final deptData = json['department'];
    final dept = deptData is Map<String, dynamic> ? deptData : null;
    
    final roleData = json['role'];
    final role = roleData is Map<String, dynamic> ? roleData : null;

    return EfmsUser(
      id: (json['id'] ?? '').toString(),
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      roleName: (json['role_name'] ?? role?['name'] ?? '').toString(),
      departmentName: (json['department_name'] ?? dept?['display_name'] ?? '').toString(),
      departmentId: (dept?['id'] ?? (deptData is! Map ? deptData : null))?.toString(),
      isActive: json['is_active'] != false,
      isAdmin: json['is_admin'] == true,
      resetRequested: json['reset_requested'] == true,
      dateJoined: (json['date_joined'] ?? '').toString(),
      lastLogin: json['last_login']?.toString(),
    );
  }
}
