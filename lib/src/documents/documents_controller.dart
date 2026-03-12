import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import 'documents_api.dart';
import 'models/document.dart';
import 'models/document_filters.dart';

final documentsApiProvider = Provider<DocumentsApi>((ref) {
  return DocumentsApi(ref.watch(dioProvider));
});

class DocumentsState {
  final DocumentFilters filters;
  final AsyncValue<List<EfmsDocument>> items;
  final bool showArchived;

  const DocumentsState({
    required this.filters,
    required this.items,
    this.showArchived = false,
  });

  DocumentsState copyWith({
    DocumentFilters? filters,
    AsyncValue<List<EfmsDocument>>? items,
    bool? showArchived,
  }) {
    return DocumentsState(
      filters: filters ?? this.filters,
      items: items ?? this.items,
      showArchived: showArchived ?? this.showArchived,
    );
  }

  static DocumentsState initial() => const DocumentsState(
      filters: DocumentFilters.empty, items: AsyncLoading());
}

final documentsControllerProvider =
    StateNotifierProvider<DocumentsController, DocumentsState>((ref) {
  return DocumentsController(ref.watch(documentsApiProvider))..refresh();
});

class DocumentsController extends StateNotifier<DocumentsState> {
  final DocumentsApi _api;
  DocumentsController(this._api) : super(DocumentsState.initial());

  Future<void> setFilters(DocumentFilters filters) async {
    state = state.copyWith(filters: filters);
    await refresh();
  }

  Future<void> toggleArchiveView() async {
    state = state.copyWith(showArchived: !state.showArchived);
    await refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(items: const AsyncLoading());
    try {
      final docs = state.showArchived
          ? await _api.archived(filters: state.filters)
          : await _api.list(filters: state.filters);
      state = state.copyWith(items: AsyncData(docs));
    } catch (e, st) {
      state = state.copyWith(items: AsyncError(e, st));
    }
  }

  Future<void> deleteDocument(String documentId) async {
    try {
      await _api.delete(documentId);
      await refresh();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> permanentDeleteDocument(String documentId) async {
    try {
      await _api.permanentDelete(documentId);
      await refresh();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> restoreDocument(String documentId) async {
    try {
      await _api.restore(documentId);
      await refresh();
    } catch (e) {
      rethrow;
    }
  }
}

final documentByIdProvider =
    FutureProvider.family<EfmsDocument, String>((ref, id) {
  return ref.watch(documentsApiProvider).getById(id);
});
