class EfmsNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final String? link;
  final bool isRead;
  final String createdAt;

  const EfmsNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.link,
    required this.isRead,
    required this.createdAt,
  });

  factory EfmsNotification.fromJson(Map<String, dynamic> json) {
    return EfmsNotification(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      type: (json['type'] ?? 'INFO').toString(),
      link: json['link']?.toString(),
      isRead: json['is_read'] == true,
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }

  EfmsNotification copyWith({bool? isRead}) {
    return EfmsNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      link: link,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}
