import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'logs_api.dart';
import 'models/activity_log.dart';
import '../core/api_services.dart';

class LogsState {
  final List<ActivityLogEntry> items;
  final bool isLoading;
  final bool isNextPageLoading;
  final String? error;
  final String? search;
  final String? action;
  final int currentPage;
  final bool hasMore;

  const LogsState({
    required this.items,
    required this.isLoading,
    this.isNextPageLoading = false,
    this.error,
    this.search,
    this.action,
    this.currentPage = 1,
    this.hasMore = false,
  });

  LogsState copyWith({
    List<ActivityLogEntry>? items,
    bool? isLoading,
    bool? isNextPageLoading,
    String? error,
    String? search,
    String? action,
    int? currentPage,
    bool? hasMore,
  }) {
    return LogsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isNextPageLoading: isNextPageLoading ?? this.isNextPageLoading,
      error: error,
      search: search ?? this.search,
      action: action ?? this.action,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  static LogsState initial() => const LogsState(
        items: [],
        isLoading: true,
        hasMore: false,
      );
}

final activityLogsControllerProvider =
    StateNotifierProvider<ActivityLogsController, LogsState>((ref) {
  return ActivityLogsController(ref.watch(auditApiProvider))..refresh();
});

class ActivityLogsController extends StateNotifier<LogsState> {
  final AuditApi _api;

  ActivityLogsController(this._api) : super(LogsState.initial());

  Future<void> setSearch(String query) async {
    state = state.copyWith(search: query.isEmpty ? null : query, isLoading: true);
    await refresh();
  }

  Future<void> setAction(String? action) async {
    state = state.copyWith(action: action, isLoading: true);
    await refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, error: null, currentPage: 1, hasMore: false);
    try {
      final res = await _api.getAuditLogs(search: state.search, action: state.action, page: 1);
      final entries = res.results.map((e) => ActivityLogEntry.fromJson(e)).toList();
      state = state.copyWith(items: entries, isLoading: false, hasMore: res.hasNext);
    } catch (e) {
      state = state.copyWith(items: [], isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isNextPageLoading || !state.hasMore) return;
    state = state.copyWith(isNextPageLoading: true);
    try {
      final nextPage = state.currentPage + 1;
      final res = await _api.getAuditLogs(search: state.search, action: state.action, page: nextPage);
      final entries = res.results.map((e) => ActivityLogEntry.fromJson(e)).toList();
      state = state.copyWith(
        items: [...state.items, ...entries],
        isNextPageLoading: false,
        currentPage: nextPage,
        hasMore: res.hasNext,
      );
    } catch (e) {
      state = state.copyWith(isNextPageLoading: false, error: e.toString());
    }
  }
}
