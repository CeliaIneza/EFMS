import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

// Dashboard API
class DashboardApi {
  final Dio _dio;
  DashboardApi(this._dio);

  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await _dio.get('/v1/documents/dashboard/');
    return response.data as Map<String, dynamic>;
  }
}

// Users API
class UsersApi {
  final Dio _dio;
  UsersApi(this._dio);

  Future<List<Map<String, dynamic>>> getUsers() async {
    final response = await _dio.get('/v1/users/');
    return List<Map<String, dynamic>>.from(response.data['results'] ?? []);
  }

  Future<Map<String, dynamic>> createUser({
    required String email,
    required String firstName,
    required String lastName,
    required String department,
    required String role,
  }) async {
    final response = await _dio.post('/v1/users/', data: {
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'department': department,
      'role': role,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateUser(String userId, Map<String, dynamic> data) async {
    final response = await _dio.patch('/v1/users/$userId/', data: data);
    return response.data as Map<String, dynamic>;
  }

  Future<void> deleteUser(String userId) async {
    await _dio.delete('/v1/users/$userId/');
  }

  Future<List<String>> getUserRoles() async {
    final response = await _dio.get('/v1/users/roles/');
    return List<String>.from(response.data['roles'] ?? []);
  }
}

// Departments API
class DepartmentsApi {
  final Dio _dio;
  DepartmentsApi(this._dio);

  Future<List<Map<String, dynamic>>> getDepartments() async {
    final response = await _dio.get('/v1/users/departments');
    return List<Map<String, dynamic>>.from(response.data['results'] ?? []);
  }

  Future<Map<String, dynamic>> createDepartment(String name) async {
    final response = await _dio.post('/v1/users/departments', data: {'name': name});
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateDepartment(String id, String name) async {
    final response = await _dio.patch('/v1/users/departments/$id/', data: {'name': name});
    return response.data as Map<String, dynamic>;
  }

  Future<void> deleteDepartment(String id) async {
    await _dio.delete('/v1/users/departments/$id/');
  }
}

// Notifications API
class NotificationsApi {
  final Dio _dio;
  NotificationsApi(this._dio);

  Future<List<Map<String, dynamic>>> getNotifications() async {
    final response = await _dio.get('/v1/notifications/');
    return List<Map<String, dynamic>>.from(response.data['results'] ?? []);
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _dio.post('/v1/notifications/$notificationId/read/');
  }

  Future<void> markAllNotificationsAsRead() async {
    await _dio.post('/v1/notifications/read-all/');
  }
}

// Enhanced Documents API
class DocumentsApi {
  final Dio _dio;
  DocumentsApi(this._dio);

  Future<List<Map<String, dynamic>>> getDocuments({
    String? category,
    String? department,
    String? search,
    String? clientName,
    String? clientId,
    String? fileType,
    String? dateFrom,
    String? dateTo,
  }) async {
    final queryParams = <String, dynamic>{};
    if (category != null) queryParams['category'] = category;
    if (department != null) queryParams['department'] = department;
    if (search != null) queryParams['search'] = search;
    if (clientName != null) queryParams['client_name'] = clientName;
    if (clientId != null) queryParams['client_id'] = clientId;
    if (fileType != null) queryParams['file_type'] = fileType;
    if (dateFrom != null) queryParams['date_from'] = dateFrom;
    if (dateTo != null) queryParams['date_to'] = dateTo;

    final response = await _dio.get('/v1/documents/', queryParameters: queryParams);
    return List<Map<String, dynamic>>.from(response.data['results'] ?? []);
  }

  Future<Map<String, dynamic>> uploadDocument({
    required String fileName,
    required String category,
    required String department,
    required String description,
    String? clientName,
    String? clientId,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'file_name': fileName,
      'category': category,
      'department': department,
      'description': description,
      if (clientName != null) 'client_name': clientName,
      if (clientId != null) 'client_id': clientId,
    });

    final response = await _dio.post('/v1/documents/', data: formData);
    return response.data as Map<String, dynamic>;
  }

  Future<void> deleteDocument(String documentId) async {
    await _dio.delete('/v1/documents/$documentId/');
  }

  Future<void> permanentDeleteDocument(String documentId) async {
    await _dio.post('/v1/documents/$documentId/permanent-delete/');
  }

  Future<void> restoreDocument(String documentId) async {
    await _dio.post('/v1/documents/$documentId/restore/');
  }

  Future<List<Map<String, dynamic>>> getArchivedDocuments() async {
    final response = await _dio.get('/v1/documents/archive/');
    return List<Map<String, dynamic>>.from(response.data['results'] ?? []);
  }

  Future<List<String>> getCategories() async {
    final response = await _dio.get('/v1/documents/categories/');
    return List<String>.from(response.data['categories'] ?? []);
  }

  Future<String> downloadDocument(String documentId) async {
    final response = await _dio.get('/v1/documents/$documentId/download/',
        options: Options(responseType: ResponseType.bytes));
    // Return download URL or handle file save
    return response.data.toString();
  }

  Future<void> favoriteDocument(String documentId) async {
    await _dio.post('/v1/documents/$documentId/favorite/');
  }

  Future<void> unfavoriteDocument(String documentId) async {
    await _dio.delete('/v1/documents/$documentId/unfavorite/');
  }

  Future<void> viewDocument(String documentId) async {
    await _dio.post('/v1/documents/$documentId/view/');
  }
}

// Audit Logs API
class AuditApi {
  final Dio _dio;
  AuditApi(this._dio);

  Future<List<Map<String, dynamic>>> getAuditLogs() async {
    final response = await _dio.get('/v1/audit/logs/');
    return List<Map<String, dynamic>>.from(response.data['results'] ?? []);
  }

  Future<String> exportAuditLogsToCsv() async {
    final response = await _dio.get('/v1/audit/logs/export/csv/');
    return response.data.toString();
  }
}

// Providers
final dashboardApiProvider = Provider<DashboardApi>((ref) {
  return DashboardApi(ref.watch(dioProvider));
});

final usersApiProvider = Provider<UsersApi>((ref) {
  return UsersApi(ref.watch(dioProvider));
});

final departmentsApiProvider = Provider<DepartmentsApi>((ref) {
  return DepartmentsApi(ref.watch(dioProvider));
});

final notificationsApiProvider = Provider<NotificationsApi>((ref) {
  return NotificationsApi(ref.watch(dioProvider));
});

final documentsApiProvider = Provider<DocumentsApi>((ref) {
  return DocumentsApi(ref.watch(dioProvider));
});

final auditApiProvider = Provider<AuditApi>((ref) {
  return AuditApi(ref.watch(dioProvider));
});
