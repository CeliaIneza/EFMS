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

  const DocumentsState({required this.filters, required this.items});

  DocumentsState copyWith({
    DocumentFilters? filters,
    AsyncValue<List<EfmsDocument>>? items,
  }) {
    return DocumentsState(filters: filters ?? this.filters, items: items ?? this.items);
  }

  static DocumentsState initial() =>
      const DocumentsState(filters: DocumentFilters.empty, items: AsyncLoading());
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

  Future<void> refresh() async {
    state = state.copyWith(items: const AsyncLoading());
    try {
      final docs = await _api.list(filters: state.filters);
      state = state.copyWith(items: AsyncData(docs));
    } catch (e, st) {
      state = state.copyWith(items: AsyncError(e, st));
    }
  }
}

final documentByIdProvider = FutureProvider.family<EfmsDocument, String>((ref, id) {
  return ref.watch(documentsApiProvider).getById(id);
});

