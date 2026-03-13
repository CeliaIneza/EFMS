import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_services.dart';
import 'models/user.dart';

class UsersState {
  final List<EfmsUser> items;
  final bool isLoading;
  final bool isNextPageLoading;
  final String? error;
  final String? search;
  final int currentPage;
  final bool hasMore;

  const UsersState({
    required this.items,
    required this.isLoading,
    this.isNextPageLoading = false,
    this.error,
    this.search,
    this.currentPage = 1,
    this.hasMore = false,
  });

  UsersState copyWith({
    List<EfmsUser>? items,
    bool? isLoading,
    bool? isNextPageLoading,
    String? error,
    String? search,
    int? currentPage,
    bool? hasMore,
  }) {
    return UsersState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isNextPageLoading: isNextPageLoading ?? this.isNextPageLoading,
      error: error,
      search: search ?? this.search,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  static UsersState initial() => const UsersState(
        items: [],
        isLoading: true,
        hasMore: false,
      );
}

final usersControllerProvider =
    StateNotifierProvider<UsersController, UsersState>((ref) {
  return UsersController(ref.watch(usersApiProvider))..refresh();
});

class UsersController extends StateNotifier<UsersState> {
  final UsersApi _api;

  UsersController(this._api) : super(UsersState.initial());

  Future<void> setSearch(String query) async {
    state = state.copyWith(search: query.isEmpty ? null : query, isLoading: true);
    await refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, error: null, currentPage: 1, hasMore: false);
    try {
      final res = await _api.getUsers(search: state.search, page: 1);
      state = state.copyWith(items: res.results, isLoading: false, hasMore: res.hasNext);
    } catch (e) {
      state = state.copyWith(items: [], isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isNextPageLoading || !state.hasMore) return;
    state = state.copyWith(isNextPageLoading: true);
    try {
      final nextPage = state.currentPage + 1;
      final res = await _api.getUsers(search: state.search, page: nextPage);
      state = state.copyWith(
        items: [...state.items, ...res.results],
        isNextPageLoading: false,
        currentPage: nextPage,
        hasMore: res.hasNext,
      );
    } catch (e) {
      state = state.copyWith(isNextPageLoading: false, error: e.toString());
    }
  }
}
