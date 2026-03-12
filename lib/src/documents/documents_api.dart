import 'dart:io';

import 'package:dio/dio.dart';

import 'models/document.dart';
import 'models/document_filters.dart';

class DocumentsApi {
  final Dio _dio;
  DocumentsApi(this._dio);

  Future<List<EfmsDocument>> list({required DocumentFilters filters}) async {
    final res = await _dio.get('/v1/documents/', queryParameters: filters.toQueryParams());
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
    final res = await _dio.get<Map<String, dynamic>>('/v1/documents/$id/');
    return EfmsDocument.fromJson(res.data ?? const <String, dynamic>{});
  }

  Future<void> delete(String id) async {
    await _dio.delete<void>('/v1/documents/$id/');
  }

  /// Permanently delete a document (admin only).
  Future<void> permanentDelete(String id) async {
    await _dio.delete<void>('/v1/documents/$id/permanent-delete/');
  }

  /// Restore a document from the archive (admin only).
  Future<void> restore(String id) async {
    await _dio.post<void>('/v1/documents/$id/restore/');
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
    await _dio.post<void>('/v1/documents/', data: form);
  }

  Future<Response<dynamic>> download(String id) async {
    return _dio.get(
      '/v1/documents/$id/download/',
      options: Options(responseType: ResponseType.bytes),
    );
  }

  /// List archived (soft-deleted) documents.
  Future<List<EfmsDocument>> archived({required DocumentFilters filters}) async {
    final res = await _dio.get(
      '/v1/documents/archive/',
      queryParameters: filters.toQueryParams(),
    );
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
}

