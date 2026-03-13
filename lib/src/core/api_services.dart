import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../departments/models/department.dart';
import '../documents/models/document.dart';
import '../notifications/models/notification.dart';
import '../users/models/user.dart';
import 'providers.dart';

// Generic Paginated Response
class PaginatedResponse<T> {
  final int count;
  final String? next;
  final String? previous;
  final List<T> results;

  PaginatedResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasNext => next != null;
}

// ---------------------------------------------------------------------------
// Dashboard API
// ---------------------------------------------------------------------------
class DashboardApi {
  final Dio _dio;
  DashboardApi(this._dio);

  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/documents/dashboard/');
    return response.data ?? {};
  }
}

// ---------------------------------------------------------------------------
// Users API
// ---------------------------------------------------------------------------
class UsersApi {
  final Dio _dio;
  UsersApi(this._dio);

  Future<PaginatedResponse<EfmsUser>> getUsers({String? search, int page = 1}) async {
    final params = <String, dynamic>{'page': page, 'page_size': 20};
    if (search != null && search.isNotEmpty) params['search'] = search;
    final response = await _dio.get<Map<String, dynamic>>('/v1/users/', queryParameters: params);
    final data = response.data!;
    final results = (data['results'] as List?) ?? [];
    return PaginatedResponse(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: results.map((e) => EfmsUser.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<EfmsUser> getUser(String userId) async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/users/$userId/');
    return EfmsUser.fromJson(response.data!);
  }

  Future<EfmsUser> createUser({
    required String email,
    required String firstName,
    required String lastName,
    required String departmentId,
    required String roleId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>('/v1/users/', data: {
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'department': departmentId,
      'role': roleId,
    });
    return EfmsUser.fromJson(response.data!);
  }

  Future<EfmsUser> updateUser(String userId, Map<String, dynamic> data) async {
    final response = await _dio.patch<Map<String, dynamic>>('/v1/users/$userId/', data: data);
    return EfmsUser.fromJson(response.data!);
  }

  Future<void> deleteUser(String userId) async {
    await _dio.delete('/v1/users/$userId/');
  }

  Future<EfmsUser> activateUser(String userId) async {
    final response = await _dio.patch<Map<String, dynamic>>('/v1/users/$userId/activate/');
    return EfmsUser.fromJson(response.data!);
  }

  Future<EfmsUser> deactivateUser(String userId) async {
    final response = await _dio.patch<Map<String, dynamic>>('/v1/users/$userId/deactivate/');
    return EfmsUser.fromJson(response.data!);
  }

  Future<EfmsUser> assignRole(String userId, String roleId) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/v1/users/$userId/assign-role/',
      data: {'role_id': roleId},
    );
    return EfmsUser.fromJson(response.data!);
  }

  Future<EfmsUser> assignDepartment(String userId, String departmentId) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/v1/users/$userId/assign-department/',
      data: {'department_id': departmentId},
    );
    return EfmsUser.fromJson(response.data!);
  }

  Future<void> resendInvitation(String userId) async {
    await _dio.post('/v1/users/$userId/resend-invitation/');
  }

  Future<void> approveReset(String userId) async {
    await _dio.post('/v1/users/$userId/approve-reset/');
  }

  Future<List<EfmsRole>> getRoles() async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/users/roles/');
    final results = (response.data?['results'] as List?) ?? [];
    return results.map((e) => EfmsRole.fromJson(e as Map<String, dynamic>)).toList();
  }
}

// ---------------------------------------------------------------------------
// Departments API
// ---------------------------------------------------------------------------
class DepartmentsApi {
  final Dio _dio;
  DepartmentsApi(this._dio);

  Future<List<EfmsDepartment>> getDepartments() async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/users/departments/', queryParameters: {'page_size': 200});
    final results = (response.data?['results'] as List?) ?? [];
    return results.map((e) => EfmsDepartment.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<EfmsDepartment> createDepartment(String name, String displayName) async {
    final response = await _dio.post<Map<String, dynamic>>('/v1/users/departments/', data: {
      'name': name,
      'display_name': displayName,
    });
    return EfmsDepartment.fromJson(response.data!);
  }

  Future<EfmsDepartment> updateDepartment(String id, String name, String displayName) async {
    final response = await _dio.patch<Map<String, dynamic>>('/v1/users/departments/$id/', data: {
      'name': name,
      'display_name': displayName,
    });
    return EfmsDepartment.fromJson(response.data!);
  }

  Future<void> deleteDepartment(String id) async {
    await _dio.delete('/v1/users/departments/$id/');
  }
}

// ---------------------------------------------------------------------------
// Notifications API
// ---------------------------------------------------------------------------
class NotificationsApi {
  final Dio _dio;
  NotificationsApi(this._dio);

  Future<List<EfmsNotification>> getNotifications() async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/notifications/', queryParameters: {'page_size': 100});
    final results = (response.data?['results'] as List?) ?? [];
    return results.map((e) => EfmsNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<int> getUnreadCount() async {
    final notifs = await getNotifications();
    return notifs.where((n) => !n.isRead).length;
  }

  Future<void> markAsRead(String notificationId) async {
    await _dio.post('/v1/notifications/$notificationId/read/');
  }

  Future<void> markAllAsRead() async {
    await _dio.post('/v1/notifications/read-all/');
  }
}

// ---------------------------------------------------------------------------
// Documents API
// ---------------------------------------------------------------------------
class DocumentsApi {
  final Dio _dio;
  DocumentsApi(this._dio);

  Future<PaginatedResponse<EfmsDocument>> getDocuments({
    String? category,
    String? department,
    String? search,
    String? fileType,
    String? dateFrom,
    String? dateTo,
    String? clientName,
    String? clientId,
    String? uploadedBy,
    String? fileName,
    int page = 1,
  }) async {
    final params = <String, dynamic>{'page': page, 'page_size': 20};
    if (category != null) params['category'] = category;
    if (department != null) params['department'] = department;
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (fileType != null) params['file_type'] = fileType;
    if (dateFrom != null) params['upload_date_after'] = dateFrom;
    if (dateTo != null) params['upload_date_before'] = dateTo;
    if (clientName != null) params['client_name'] = clientName;
    if (clientId != null) params['client_id'] = clientId;
    if (uploadedBy != null) params['uploaded_by'] = uploadedBy;
    if (fileName != null) params['file_name'] = fileName;

    final response = await _dio.get<Map<String, dynamic>>('/v1/documents/', queryParameters: params);
    final data = response.data!;
    final results = (data['results'] as List?) ?? [];
    return PaginatedResponse(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: results.map((e) => EfmsDocument.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<EfmsDocument> getDocument(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/documents/$id/');
    return EfmsDocument.fromJson(response.data!);
  }

  Future<EfmsDocument> upload({
    required File file,
    required String category,
    String? departmentId,
    String? clientName,
    String? clientId,
    String? description,
    String? categoryDescription,
    ProgressCallback? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last.split('\\').last),
      'category': category,
      if (departmentId != null) 'department_owner': departmentId,
      if (clientName != null && clientName.isNotEmpty) 'client_name': clientName,
      if (clientId != null && clientId.isNotEmpty) 'client_id': clientId,
      if (description != null && description.isNotEmpty) 'description': description,
      if (categoryDescription != null && categoryDescription.isNotEmpty) 'category_description': categoryDescription,
    });

    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/documents/',
      data: formData,
      onSendProgress: onProgress,
    );
    return EfmsDocument.fromJson(response.data!);
  }

  /// Archive (soft-delete)
  Future<void> archiveDocument(String documentId) async {
    await _dio.post('/v1/documents/$documentId/archive/');
  }

  /// Permanently delete — HTTP DELETE on permanent-delete endpoint
  Future<void> permanentDeleteDocument(String documentId) async {
    await _dio.delete('/v1/documents/$documentId/permanent-delete/');
  }

  Future<void> restoreDocument(String documentId) async {
    await _dio.post('/v1/documents/$documentId/restore/');
  }

  Future<PaginatedResponse<EfmsDocument>> getArchivedDocuments({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/documents/archive/', queryParameters: {'page': page, 'page_size': 20});
    final data = response.data!;
    final results = (data['results'] as List?) ?? [];
    return PaginatedResponse(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: results.map((e) => EfmsDocument.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await _dio.get<dynamic>('/v1/documents/categories/');
    if (response.data is List) {
      return (response.data as List).map((e) => e as Map<String, dynamic>).toList();
    }
    return [];
  }

  Future<Response<List<int>>> downloadDocument(String documentId) async {
    try {
      return await _dio.get<List<int>>(
        '/v1/documents/$documentId/download/',
        options: Options(responseType: ResponseType.bytes),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return await _dio.get<List<int>>(
          '/v1/documents/$documentId/download',
          options: Options(responseType: ResponseType.bytes),
        );
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> viewDocument(String documentId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>('/v1/documents/$documentId/view/');
      return response.data ?? {};
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        final response = await _dio.post<Map<String, dynamic>>('/v1/documents/$documentId/view');
        return response.data ?? {};
      }
      rethrow;
    }
  }

  Future<void> favoriteDocument(String documentId) async {
    await _dio.post('/v1/documents/$documentId/favorite/');
  }

  Future<void> unfavoriteDocument(String documentId) async {
    await _dio.post('/v1/documents/$documentId/unfavorite/');
  }
}

// ---------------------------------------------------------------------------
// Audit Logs API
// ---------------------------------------------------------------------------
class AuditApi {
  final Dio _dio;
  AuditApi(this._dio);

  Future<PaginatedResponse<Map<String, dynamic>>> getAuditLogs({String? search, String? action, int page = 1}) async {
    final params = <String, dynamic>{'page': page, 'page_size': 20};
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (action != null && action.isNotEmpty) params['action'] = action;
    final response = await _dio.get<Map<String, dynamic>>('/v1/audit/logs/', queryParameters: params);
    final data = response.data!;
    final results = (data['results'] as List?) ?? [];
    return PaginatedResponse(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: results.map((e) => e as Map<String, dynamic>).toList(),
    );
  }

  Future<String> exportCsv() async {
    final response = await _dio.get<String>('/v1/audit/logs/export/csv/', options: Options(responseType: ResponseType.plain));
    return response.data ?? '';
  }
}

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------
final dashboardApiProvider = Provider<DashboardApi>((ref) => DashboardApi(ref.watch(dioProvider)));
final usersApiProvider = Provider<UsersApi>((ref) => UsersApi(ref.watch(dioProvider)));
final departmentsApiProvider = Provider<DepartmentsApi>((ref) => DepartmentsApi(ref.watch(dioProvider)));
final notificationsApiProvider = Provider<NotificationsApi>((ref) => NotificationsApi(ref.watch(dioProvider)));
final documentsApiProvider = Provider<DocumentsApi>((ref) => DocumentsApi(ref.watch(dioProvider)));
final auditApiProvider = Provider<AuditApi>((ref) => AuditApi(ref.watch(dioProvider)));
