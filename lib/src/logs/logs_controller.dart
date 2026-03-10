import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import 'logs_api.dart';
import 'models/activity_log.dart';

final logsApiProvider = Provider<LogsApi>((ref) {
  return LogsApi(ref.watch(dioProvider));
});

final activityLogsProvider = FutureProvider<List<ActivityLogEntry>>((ref) async {
  return ref.watch(logsApiProvider).list();
});

