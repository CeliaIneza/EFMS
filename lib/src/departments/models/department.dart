class EfmsDepartment {
  final String id;
  final String name;
  final String displayName;

  const EfmsDepartment({
    required this.id,
    required this.name,
    required this.displayName,
  });

  factory EfmsDepartment.fromJson(Map<String, dynamic> json) {
    return EfmsDepartment(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      displayName: (json['display_name'] ?? json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'display_name': displayName,
      };
}

class EfmsRole {
  final String id;
  final String name;
  final Map<String, dynamic> permissions;

  const EfmsRole({
    required this.id,
    required this.name,
    required this.permissions,
  });

  factory EfmsRole.fromJson(Map<String, dynamic> json) {
    return EfmsRole(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      permissions: (json['permissions'] as Map<String, dynamic>?) ?? {},
    );
  }
}
