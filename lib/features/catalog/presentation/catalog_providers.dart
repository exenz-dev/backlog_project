import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/app_failure.dart';
import '../data/supabase_catalog_repository.dart';
import '../domain/catalog_repository.dart';
import '../domain/catalog_search_result.dart';
import '../domain/game.dart';
import '../domain/platform_filter.dart';

final catalogRepositoryProvider = Provider<CatalogRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return null;
  }
  return SupabaseCatalogRepository(client);
});

@immutable
class CatalogSearchState {
  const CatalogSearchState({
    this.query = '',
    this.selectedPlatforms = const <CatalogPlatformFilter>{},
    this.results = const AsyncData<CatalogSearchResult?>(null),
  });

  final String query;
  final Set<CatalogPlatformFilter> selectedPlatforms;
  final AsyncValue<CatalogSearchResult?> results;

  bool get hasActiveCriteria =>
      query.trim().isNotEmpty || selectedPlatforms.isNotEmpty;

  CatalogSearchState copyWith({
    String? query,
    Set<CatalogPlatformFilter>? selectedPlatforms,
    AsyncValue<CatalogSearchResult?>? results,
  }) {
    return CatalogSearchState(
      query: query ?? this.query,
      selectedPlatforms: selectedPlatforms ?? this.selectedPlatforms,
      results: results ?? this.results,
    );
  }
}

class CatalogSearchController extends Notifier<CatalogSearchState> {
  static const Duration _debounceDuration = Duration(milliseconds: 350);

  Timer? _debounceTimer;
  int _requestId = 0;

  @override
  CatalogSearchState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
    });
    return const CatalogSearchState();
  }

  void updateQuery(String query) {
    _debounceTimer?.cancel();
    state = state.copyWith(query: query);

    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }

    _debounceTimer = Timer(_debounceDuration, _executeSearch);
  }

  Future<void> submitQuery(String query) async {
    _debounceTimer?.cancel();
    state = state.copyWith(query: query);
    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }
    await _executeSearch();
  }

  Future<void> togglePlatform(CatalogPlatformFilter filter) async {
    _debounceTimer?.cancel();
    final updated = Set<CatalogPlatformFilter>.from(state.selectedPlatforms);
    if (updated.contains(filter)) {
      updated.remove(filter);
    } else {
      updated.add(filter);
    }

    state = state.copyWith(
      selectedPlatforms: Set<CatalogPlatformFilter>.unmodifiable(updated),
    );

    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }

    await _executeSearch();
  }

  void clearQuery() {
    _debounceTimer?.cancel();
    state = state.copyWith(query: '');
    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }
    _executeSearch();
  }

  Future<void> retry() async {
    _debounceTimer?.cancel();
    if (!state.hasActiveCriteria) {
      return;
    }
    await _executeSearch();
  }

  Future<void> _executeSearch() async {
    final repository = ref.read(catalogRepositoryProvider);
    final currentRequestId = ++_requestId;

    if (repository == null) {
      state = state.copyWith(
        results: AsyncError<CatalogSearchResult?>(
          const AuthFailure(code: AuthFailureCode.notConfigured),
          StackTrace.current,
        ),
      );
      return;
    }

    state = state.copyWith(results: const AsyncLoading<CatalogSearchResult?>());

    try {
      final result = await repository.searchGames(
        query: state.query,
        platforms: state.selectedPlatforms,
      );
      if (currentRequestId != _requestId) {
        return;
      }
      state = state.copyWith(
        results: AsyncData<CatalogSearchResult?>(result),
      );
    } catch (error, stackTrace) {
      if (currentRequestId != _requestId) {
        return;
      }
      state = state.copyWith(
        results: AsyncError<CatalogSearchResult?>(error, stackTrace),
      );
    }
  }
}

final catalogSearchControllerProvider =
    NotifierProvider<CatalogSearchController, CatalogSearchState>(
      CatalogSearchController.new,
    );

final gameDetailProvider = FutureProvider.autoDispose.family<Game, int>((
  Ref ref,
  int igdbId,
) async {
  final repository = ref.watch(catalogRepositoryProvider);
  if (repository == null) {
    throw const AuthFailure(code: AuthFailureCode.notConfigured);
  }
  return repository.getGameById(igdbId);
});
