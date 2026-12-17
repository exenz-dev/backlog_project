import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/shared_preferences_provider.dart';
import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/network/connectivity_status.dart';
import '../data/shared_prefs_search_filters_repository.dart';
import '../data/shared_prefs_search_history_repository.dart';
import '../data/supabase_catalog_repository.dart';
import '../domain/catalog_repository.dart';
import '../domain/catalog_search_result.dart';
import '../domain/catalog_sort_option.dart';
import '../domain/content_filters.dart';
import '../domain/game.dart';
import '../domain/platform_filter.dart';
import '../domain/search_filters_repository.dart';
import '../domain/search_history_repository.dart';

final catalogRepositoryProvider = Provider<CatalogRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return null;
  }
  return SupabaseCatalogRepository(client);
});

final searchHistoryRepositoryProvider = Provider<SearchHistoryRepository>((
  ref,
) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return SharedPrefsSearchHistoryRepository(preferences);
});

final searchFiltersRepositoryProvider = Provider<SearchFiltersRepository>((
  ref,
) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return SharedPrefsSearchFiltersRepository(preferences);
});

class SearchHistoryController extends Notifier<List<String>> {
  @override
  List<String> build() {
    return ref.watch(searchHistoryRepositoryProvider).loadHistory();
  }

  Future<void> record(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }
    state = await ref.read(searchHistoryRepositoryProvider).addQuery(trimmed);
  }

  Future<void> remove(String query) async {
    state = await ref.read(searchHistoryRepositoryProvider).removeQuery(query);
  }

  Future<void> clear() async {
    await ref.read(searchHistoryRepositoryProvider).clearHistory();
    state = const <String>[];
  }
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryController, List<String>>(
      SearchHistoryController.new,
    );

@immutable
class CatalogSearchState {
  const CatalogSearchState({
    this.query = '',
    this.selectedPlatforms = const <CatalogPlatformFilter>{},
    this.contentFilters = CatalogContentFilters.defaults,
    this.sortOption = CatalogSortOption.relevance,
    this.results = const AsyncData<CatalogSearchResult?>(null),
    this.isLoadingMore = false,
  });

  final String query;
  final Set<CatalogPlatformFilter> selectedPlatforms;
  final CatalogContentFilters contentFilters;
  final CatalogSortOption sortOption;
  final AsyncValue<CatalogSearchResult?> results;
  final bool isLoadingMore;

  bool get hasActiveCriteria =>
      query.trim().isNotEmpty || selectedPlatforms.isNotEmpty;

  CatalogSearchState copyWith({
    String? query,
    Set<CatalogPlatformFilter>? selectedPlatforms,
    CatalogContentFilters? contentFilters,
    CatalogSortOption? sortOption,
    AsyncValue<CatalogSearchResult?>? results,
    bool? isLoadingMore,
  }) {
    return CatalogSearchState(
      query: query ?? this.query,
      selectedPlatforms: selectedPlatforms ?? this.selectedPlatforms,
      contentFilters: contentFilters ?? this.contentFilters,
      sortOption: sortOption ?? this.sortOption,
      results: results ?? this.results,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class CatalogSearchController extends Notifier<CatalogSearchState> {
  static const Duration _debounceDuration = Duration(milliseconds: 350);
  static const int _pageSize = 20;

  Timer? _debounceTimer;
  int _requestId = 0;

  @override
  CatalogSearchState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
    });
    final savedFilters = ref
        .read(searchFiltersRepositoryProvider)
        .loadContentFilters();
    return CatalogSearchState(contentFilters: savedFilters);
  }

  void updateQuery(String query) {
    _debounceTimer?.cancel();
    state = state.copyWith(query: query, isLoadingMore: false);

    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }

    _debounceTimer = Timer(
      _debounceDuration,
      () => _executeSearch(saveToHistory: false),
    );
  }

  Future<void> submitQuery(String query) async {
    _debounceTimer?.cancel();
    state = state.copyWith(query: query, isLoadingMore: false);
    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }
    await _executeSearch(saveToHistory: true);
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
      isLoadingMore: false,
    );

    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }

    await _executeSearch(saveToHistory: false);
  }

  Future<void> clearPlatforms() async {
    _debounceTimer?.cancel();
    if (state.selectedPlatforms.isEmpty) {
      return;
    }
    state = state.copyWith(
      selectedPlatforms: const <CatalogPlatformFilter>{},
      isLoadingMore: false,
    );

    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }

    await _executeSearch(saveToHistory: false);
  }

  Future<void> updateContentFilters(CatalogContentFilters filters) async {
    if (filters == state.contentFilters) {
      return;
    }
    _debounceTimer?.cancel();
    state = state.copyWith(contentFilters: filters, isLoadingMore: false);
    await ref.read(searchFiltersRepositoryProvider).saveContentFilters(filters);

    if (state.hasActiveCriteria) {
      await _executeSearch(saveToHistory: false);
    }
  }

  Future<void> resetContentFilters() {
    return updateContentFilters(CatalogContentFilters.defaults);
  }

  void setSortOption(CatalogSortOption option) {
    state = state.copyWith(sortOption: option);
  }

  void clearQuery() {
    _debounceTimer?.cancel();
    state = state.copyWith(query: '', isLoadingMore: false);
    if (!state.hasActiveCriteria) {
      _requestId++;
      state = state.copyWith(
        results: const AsyncData<CatalogSearchResult?>(null),
      );
      return;
    }
    _executeSearch(saveToHistory: false);
  }

  Future<void> retry() async {
    _debounceTimer?.cancel();
    if (!state.hasActiveCriteria) {
      return;
    }
    await _executeSearch(saveToHistory: false);
  }

  Future<void> loadMore() async {
    final currentResult = state.results.asData?.value;
    if (currentResult == null ||
        !currentResult.hasMore ||
        state.isLoadingMore) {
      return;
    }

    final repository = ref.read(catalogRepositoryProvider);
    if (repository == null) {
      return;
    }

    final currentRequestId = _requestId;
    state = state.copyWith(isLoadingMore: true);

    try {
      final nextPage = await repository.searchGames(
        query: state.query,
        platforms: state.selectedPlatforms,
        contentFilters: state.contentFilters,
        limit: _pageSize,
        offset: currentResult.nextOffset,
      );
      if (currentRequestId != _requestId) {
        return;
      }

      final combined = deduplicateGamesById(<Game>[
        ...currentResult.games,
        ...nextPage.games,
      ]);

      state = state.copyWith(
        isLoadingMore: false,
        results: AsyncData<CatalogSearchResult?>(
          CatalogSearchResult(
            games: combined,
            isStaleCache: currentResult.isStaleCache || nextPage.isStaleCache,
            hasMore: nextPage.hasMore && nextPage.games.isNotEmpty,
            nextOffset: nextPage.nextOffset,
          ),
        ),
      );
    } catch (_) {
      if (currentRequestId == _requestId) {
        state = state.copyWith(isLoadingMore: false);
      }
    }
  }

  Future<void> _executeSearch({required bool saveToHistory}) async {
    final repository = ref.read(catalogRepositoryProvider);
    final currentRequestId = ++_requestId;
    final currentQuery = state.query.trim();

    if (repository == null) {
      state = state.copyWith(
        isLoadingMore: false,
        results: AsyncError<CatalogSearchResult?>(
          const AuthFailure(code: AuthFailureCode.notConfigured),
          StackTrace.current,
        ),
      );
      return;
    }

    state = state.copyWith(
      isLoadingMore: false,
      results: const AsyncLoading<CatalogSearchResult?>(),
    );

    if (saveToHistory && currentQuery.isNotEmpty) {
      await ref.read(searchHistoryProvider.notifier).record(currentQuery);
    }

    try {
      final result = await repository.searchGames(
        query: state.query,
        platforms: state.selectedPlatforms,
        contentFilters: state.contentFilters,
        limit: _pageSize,
        offset: 0,
      );
      if (currentRequestId != _requestId) {
        return;
      }
      ref.read(connectivityStatusProvider.notifier).markOnline();
      if (!saveToHistory &&
          currentQuery.length >= 2 &&
          result.games.isNotEmpty) {
        await ref.read(searchHistoryProvider.notifier).record(currentQuery);
      }
      state = state.copyWith(
        results: AsyncData<CatalogSearchResult?>(result),
      );
    } catch (error, stackTrace) {
      if (currentRequestId != _requestId) {
        return;
      }
      if (error is NetworkFailure) {
        ref.read(connectivityStatusProvider.notifier).markOffline();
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
