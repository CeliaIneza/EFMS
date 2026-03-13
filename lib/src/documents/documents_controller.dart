import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_services.dart';
import 'models/document.dart';
import 'models/document_filters.dart';

class DocumentsState {
  final DocumentFilters filters;
  final List<EfmsDocument> items;
  final bool isLoading;
  final bool isNextPageLoading;
  final String? error;
  final String? search;
  final int currentPage;
  final bool hasMore;

  const DocumentsState({
    required this.filters,
    required this.items,
    required this.isLoading,
    this.isNextPageLoading = false,
    this.error,
    this.search,
    this.currentPage = 1,
    this.hasMore = false,
  });

  DocumentsState copyWith({
    DocumentFilters? filters,
    List<EfmsDocument>? items,
    bool? isLoading,
    bool? isNextPageLoading,
    String? error,
    String? search,
    int? currentPage,
    bool? hasMore,
  }) {
    return DocumentsState(
      filters: filters ?? this.filters,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isNextPageLoading: isNextPageLoading ?? this.isNextPageLoading,
      error: error,
      search: search ?? this.search,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  static DocumentsState initial() => const DocumentsState(
        filters: DocumentFilters(),
        items: [],
        isLoading: true,
        hasMore: false,
      );
}

final documentsControllerProvider =
    StateNotifierProvider<DocumentsController, DocumentsState>((ref) {
  return DocumentsController(ref.watch(documentsApiProvider))..refresh();
});

class DocumentsController extends StateNotifier<DocumentsState> {
  final DocumentsApi _api;

  DocumentsController(this._api) : super(DocumentsState.initial());

  Future<void> setSearch(String query) async {
    state = state.copyWith(search: query.isEmpty ? null : query, isLoading: true);
    await refresh();
  }

  Future<void> setFilters(DocumentFilters filters) async {
    state = state.copyWith(filters: filters, isLoading: true);
    await refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, error: null, currentPage: 1, hasMore: false);
    try {
      final res = await _api.getDocuments(
        search: state.search,
        category: state.filters.category,
        fileType: state.filters.fileType,
        department: state.filters.department,
        dateFrom: state.filters.from?.toIso8601String(),
        dateTo: state.filters.to?.toIso8601String(),
        clientName: state.filters.clientName,
        clientId: state.filters.clientId,
        uploadedBy: state.filters.uploadedBy,
        fileName: state.filters.fileName,
        page: 1,
      );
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
      final res = await _api.getDocuments(
        search: state.search,
        category: state.filters.category,
        fileType: state.filters.fileType,
        department: state.filters.department,
        dateFrom: state.filters.from?.toIso8601String(),
        dateTo: state.filters.to?.toIso8601String(),
        clientName: state.filters.clientName,
        clientId: state.filters.clientId,
        uploadedBy: state.filters.uploadedBy,
        fileName: state.filters.fileName,
        page: nextPage,
      );
      state = state.copyWith(
        items: [...state.items, ...res.results],
        isLoading: false,
        isNextPageLoading: false,
        currentPage: nextPage,
        hasMore: res.hasNext,
      );
    } catch (e) {
      state = state.copyWith(isNextPageLoading: false, error: e.toString());
    }
  }

  Future<void> archiveDocument(EfmsDocument doc) async {
    final oldItems = [...state.items];
    state = state.copyWith(items: state.items.where((i) => i.id != doc.id).toList());
    try {
      await _api.archiveDocument(doc.id);
    } catch (e) {
      state = state.copyWith(items: oldItems, error: 'Archive failed: $e');
      rethrow;
    }
  }
}

final archiveControllerProvider =
    StateNotifierProvider<ArchiveController, DocumentsState>((ref) {
  return ArchiveController(ref.watch(documentsApiProvider))..refresh();
});

class ArchiveController extends StateNotifier<DocumentsState> {
  final DocumentsApi _api;

  ArchiveController(this._api) : super(DocumentsState.initial());

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, error: null, currentPage: 1, hasMore: false);
    try {
      final res = await _api.getArchivedDocuments(page: 1);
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
      final res = await _api.getArchivedDocuments(page: nextPage);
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

  Future<void> restoreDocument(EfmsDocument doc, WidgetRef ref) async {
    final oldItems = [...state.items];
    state = state.copyWith(items: state.items.where((i) => i.id != doc.id).toList());
    try {
      await _api.restoreDocument(doc.id);
      // Refresh documents list to show restored file
      ref.read(documentsControllerProvider.notifier).refresh();
    } catch (e) {
      state = state.copyWith(items: oldItems, error: 'Restore failed: $e');
      rethrow;
    }
  }
}
