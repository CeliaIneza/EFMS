import 'dart:io';

import 'package:dio/dio.dart';

import 'models/document.dart';
import 'models/document_filters.dart';

class DocumentsApi {
  final Dio _dio;
  DocumentsApi(this._dio);

  /// Expected endpoints:
  /// - GET    /api/documents/                (supports query params for filtering)
  /// - GET    /api/documents/{id}/
  /// - POST   /api/documents/                (multipart upload)
  /// - DELETE /api/documents/{id}/
  /// - GET    /api/documents/{id}/download/  (returns file stream)
  Future<List<EfmsDocument>> list({required DocumentFilters filters}) async {
    final res = await _dio.get('/api/documents/', queryParameters: filters.toQueryParams());
    final data = res.data;
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => EfmsDocument.fromJson(e.cast<String, dynamic>()))
          .toList();
    }
    if (data is Map && data['results'] is List) {
      final results = (data['results'] as List).whereType<Map>();
      return results.map((e) => EfmsDocument.fromJson(e.cast<String, dynamic>())).toList();
    }
    return const [];
  }

  Future<EfmsDocument> getById(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('/api/documents/$id/');
    return EfmsDocument.fromJson(res.data ?? const <String, dynamic>{});
  }

  Future<void> delete(String id) async {
    await _dio.delete<void>('/api/documents/$id/');
  }

  Future<void> upload({
    required File file,
    required String category,
    required String department,
    String? clientName,
    String? clientId,
    String? description,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path),
      'category': category,
      'department': department,
      if (clientName != null) 'client_name': clientName,
      if (clientId != null) 'client_id': clientId,
      if (description != null) 'description': description,
    });
    await _dio.post<void>('/api/documents/', data: form);
  }

  Future<Response<dynamic>> download(String id) async {
    return _dio.get(
      '/api/documents/$id/download/',
      options: Options(responseType: ResponseType.bytes),
    );
  }
}

