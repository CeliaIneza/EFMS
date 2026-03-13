class EfmsDocument {
  final String id;
  final String fileName;
  final String fileType;
  final int fileSize;
  final double fileSizeMb;
  final String category;
  final String categoryDisplay;
  final String categoryDescription;
  final Map<String, dynamic>? departmentOwner;
  final String uploadedByName;
  final String? clientName;
  final String? clientId;
  final String description;
  final String uploadDate;
  final bool isArchived;
  final String? archivedAt;
  final bool isFavorite;

  final String fileUrl;

  const EfmsDocument({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
    required this.fileSizeMb,
    required this.category,
    required this.categoryDisplay,
    required this.categoryDescription,
    this.departmentOwner,
    required this.uploadedByName,
    this.clientName,
    this.clientId,
    required this.description,
    required this.uploadDate,
    required this.isArchived,
    this.archivedAt,
    required this.isFavorite,
  });

  factory EfmsDocument.fromJson(Map<String, dynamic> json) {
    final dept = json['department_owner'];
    return EfmsDocument(
      id: (json['id'] ?? '').toString(),
      fileName: (json['file_name'] ?? '').toString(),
      fileUrl: (json['file_url'] ?? '').toString(),
      fileType: (json['file_type'] ?? '').toString(),
      fileSize: (json['file_size'] as num?)?.toInt() ?? 0,
      fileSizeMb: (json['file_size_mb'] as num?)?.toDouble() ?? 0.0,
      category: (json['category'] ?? '').toString(),
      categoryDisplay: (json['category_display'] ?? json['category'] ?? '').toString(),
      categoryDescription: (json['category_description'] ?? '').toString(),
      departmentOwner: dept is Map<String, dynamic> ? dept : null,
      uploadedByName: (json['uploaded_by_name'] ?? '').toString(),
      clientName: json['client_name']?.toString(),
      clientId: json['client_id']?.toString(),
      description: (json['description'] ?? '').toString(),
      uploadDate: (json['upload_date'] ?? '').toString(),
      isArchived: json['is_archived'] == true,
      archivedAt: json['archived_at']?.toString(),
      isFavorite: json['is_favorite'] == true,
    );
  }

  String get department {
    if (departmentOwner == null) return '';
    return (departmentOwner!['display_name'] ?? departmentOwner!['name'] ?? '').toString();
  }

  String get departmentId {
    if (departmentOwner == null) return '';
    return (departmentOwner!['id'] ?? '').toString();
  }

  EfmsDocument copyWith({bool? isFavorite}) {
    return EfmsDocument(
      id: id,
      fileName: fileName,
      fileUrl: fileUrl,
      fileType: fileType,
      fileSize: fileSize,
      fileSizeMb: fileSizeMb,
      category: category,
      categoryDisplay: categoryDisplay,
      categoryDescription: categoryDescription,
      departmentOwner: departmentOwner,
      uploadedByName: uploadedByName,
      clientName: clientName,
      clientId: clientId,
      description: description,
      uploadDate: uploadDate,
      isArchived: isArchived,
      archivedAt: archivedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
