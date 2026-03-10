class ActivityLogEntry {
  final String id;
  final String user;
  final String action;
  final DateTime? timestamp;
  final String? targetFile;

  const ActivityLogEntry({
    required this.id,
    required this.user,
    required this.action,
    required this.timestamp,
    required this.targetFile,
  });

  factory ActivityLogEntry.fromJson(Map<String, dynamic> json) {
    DateTime? parse(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    return ActivityLogEntry(
      id: (json['id'] ?? '').toString(),
      user: (json['user'] ?? json['username'] ?? '').toString(),
      action: (json['action'] ?? '').toString(),
      timestamp: parse(json['timestamp'] ?? json['created_at']),
      targetFile: (json['target_file'] ?? json['file'] ?? json['target'])?.toString(),
    );
  }
}

