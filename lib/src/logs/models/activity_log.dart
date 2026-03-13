class ActivityLogEntry {
  final String id;
  final String? userFullName;
  final String? userEmail;
  final String action;
  final String? details;
  final String? timestamp;
  final String? targetFile;

  const ActivityLogEntry({
    required this.id,
    this.userFullName,
    this.userEmail,
    required this.action,
    this.details,
    this.timestamp,
    this.targetFile,
  });

  factory ActivityLogEntry.fromJson(Map<String, dynamic> json) {
    return ActivityLogEntry(
      id: (json['id'] ?? '').toString(),
      userFullName: json['user_full_name']?.toString(),
      userEmail: json['user_email']?.toString(),
      action: (json['action'] ?? '').toString(),
      details: json['details']?.toString(),
      timestamp: (json['timestamp'] ?? json['created_at'])?.toString(),
      targetFile: (json['target_file'] ?? json['file'] ?? json['target'])?.toString(),
    );
  }
}

