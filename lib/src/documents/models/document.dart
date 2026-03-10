class EfmsDocument {
  final String id;
  final String fileName;
  final String category;
  final String department;
  final DateTime? uploadDate;
  final String uploadedBy;
  final String fileType;
  final String? clientName;
  final String? clientId;

  const EfmsDocument({
    required this.id,
    required this.fileName,
    required this.category,
    required this.department,
    required this.uploadDate,
    required this.uploadedBy,
    required this.fileType,
    required this.clientName,
    required this.clientId,
  });

  factory EfmsDocument.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      final s = v.toString();
      if (s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    return EfmsDocument(
      id: (json['id'] ?? json['document_id'] ?? '').toString(),
      fileName: (json['file_name'] ?? json['fileName'] ?? json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      department: (json['department'] ?? '').toString(),
      uploadDate: parseDate(json['upload_date'] ?? json['uploaded_at'] ?? json['created_at']),
      uploadedBy: (json['uploaded_by'] ?? json['uploadedBy'] ?? '').toString(),
      fileType: (json['file_type'] ?? json['fileType'] ?? '').toString(),
      clientName: (json['client_name'] ?? json['clientName'])?.toString(),
      clientId: (json['client_id'] ?? json['clientId'])?.toString(),
    );
  }
}

