import 'package:dio/dio.dart';

import 'models/activity_log.dart';

class LogsApi {
  final Dio _dio;
  LogsApi(this._dio);

  /// Expected endpoint:
  /// - GET /api/activity-logs/
  Future<List<ActivityLogEntry>> list() async {
    final res = await _dio.get('/api/activity-logs/');
    final data = res.data;
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => ActivityLogEntry.fromJson(e.cast<String, dynamic>()))
          .toList();
    }
    if (data is Map && data['results'] is List) {
      final results = (data['results'] as List).whereType<Map>();
      return results.map((e) => ActivityLogEntry.fromJson(e.cast<String, dynamic>())).toList();
    }
    return const [];
  }
}

