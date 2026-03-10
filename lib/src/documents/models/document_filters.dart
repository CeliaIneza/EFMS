class DocumentFilters {
  final String? query;
  final String? fileName;
  final String? clientName;
  final String? clientId;
  final String? department;
  final String? category;
  final DateTime? from;
  final DateTime? to;
  final String? fileType;
  final String? uploadedBy;

  const DocumentFilters({
    this.query,
    this.fileName,
    this.clientName,
    this.clientId,
    this.department,
    this.category,
    this.from,
    this.to,
    this.fileType,
    this.uploadedBy,
  });

  DocumentFilters copyWith({
    String? query,
    String? fileName,
    String? clientName,
    String? clientId,
    String? department,
    String? category,
    DateTime? from,
    DateTime? to,
    String? fileType,
    String? uploadedBy,
  }) {
    return DocumentFilters(
      query: query ?? this.query,
      fileName: fileName ?? this.fileName,
      clientName: clientName ?? this.clientName,
      clientId: clientId ?? this.clientId,
      department: department ?? this.department,
      category: category ?? this.category,
      from: from ?? this.from,
      to: to ?? this.to,
      fileType: fileType ?? this.fileType,
      uploadedBy: uploadedBy ?? this.uploadedBy,
    );
  }

  Map<String, dynamic> toQueryParams() {
    String? fmt(DateTime? d) => d?.toIso8601String();

    final m = <String, dynamic>{};
    void put(String k, String? v) {
      if (v == null) return;
      final t = v.trim();
      if (t.isEmpty) return;
      m[k] = t;
    }

    put('q', query);
    put('file_name', fileName);
    put('client_name', clientName);
    put('client_id', clientId);
    put('department', department);
    put('category', category);
    put('file_type', fileType);
    put('uploaded_by', uploadedBy);
    if (from != null) m['from'] = fmt(from);
    if (to != null) m['to'] = fmt(to);
    return m;
  }

  static const empty = DocumentFilters();
}

