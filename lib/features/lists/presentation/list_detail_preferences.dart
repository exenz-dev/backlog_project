import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/shared_preferences_provider.dart';
import '../domain/game_list.dart';

enum ListDetailViewMode { list, grid }

enum ListDetailSortOption {
  addedNewest,
  titleAsc,
  titleDesc,
  releaseDateNewest,
}

List<ListGameEntry> filterAndSortListEntries(
  List<ListGameEntry> entries, {
  required String query,
  required ListDetailSortOption sortOption,
}) {
  final normalized = query.trim().toLowerCase();
  final filtered = normalized.isEmpty
      ? List<ListGameEntry>.from(entries)
      : entries
            .where((ListGameEntry e) {
              if (e.title.toLowerCase().contains(normalized)) {
                return true;
              }
              final dev = e.developer?.toLowerCase();
              return dev != null && dev.contains(normalized);
            })
            .toList(growable: true);

  switch (sortOption) {
    case ListDetailSortOption.addedNewest:
      filtered.sort(
        (ListGameEntry a, ListGameEntry b) => b.addedAt.compareTo(a.addedAt),
      );
    case ListDetailSortOption.titleAsc:
      filtered.sort(
        (ListGameEntry a, ListGameEntry b) =>
            a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    case ListDetailSortOption.titleDesc:
      filtered.sort(
        (ListGameEntry a, ListGameEntry b) =>
            b.title.toLowerCase().compareTo(a.title.toLowerCase()),
      );
    case ListDetailSortOption.releaseDateNewest:
      filtered.sort((ListGameEntry a, ListGameEntry b) {
        final dateA = a.releaseDate;
        final dateB = b.releaseDate;
        if (dateA == null && dateB == null) {
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        }
        if (dateA == null) {
          return 1;
        }
        if (dateB == null) {
          return -1;
        }
        return dateB.compareTo(dateA);
      });
  }

  return filtered;
}

class ListDetailViewModeController extends Notifier<ListDetailViewMode> {
  static const String _prefKey = 'lists.detail_view_mode';

  SharedPreferences? _readPrefsOrNull() {
    try {
      return ref.read(sharedPreferencesProvider);
    } catch (_) {
      return null;
    }
  }

  @override
  ListDetailViewMode build() {
    final prefs = _readPrefsOrNull();
    final stored = prefs?.getString(_prefKey);
    if (stored == ListDetailViewMode.grid.name) {
      return ListDetailViewMode.grid;
    }
    return ListDetailViewMode.list;
  }

  Future<void> toggle() async {
    final next = state == ListDetailViewMode.list
        ? ListDetailViewMode.grid
        : ListDetailViewMode.list;
    state = next;
    final prefs = _readPrefsOrNull();
    await prefs?.setString(_prefKey, next.name);
  }
}

final listDetailViewModeProvider =
    NotifierProvider<ListDetailViewModeController, ListDetailViewMode>(
      ListDetailViewModeController.new,
    );
