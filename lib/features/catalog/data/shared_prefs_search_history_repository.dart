import 'package:shared_preferences/shared_preferences.dart';

import '../domain/search_history_repository.dart';

class SharedPrefsSearchHistoryRepository implements SearchHistoryRepository {
  const SharedPrefsSearchHistoryRepository(this._preferences);

  static const String historyKey = 'catalog_search_history';
  static const int maxEntries = 10;

  final SharedPreferences _preferences;

  @override
  List<String> loadHistory() {
    final stored = _preferences.getStringList(historyKey) ?? const <String>[];
    return List<String>.unmodifiable(
      stored
          .map((String item) => item.trim())
          .where((String item) => item.isNotEmpty)
          .take(maxEntries),
    );
  }

  @override
  Future<List<String>> addQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return loadHistory();
    }

    final lower = trimmed.toLowerCase();
    final updated = <String>[
      trimmed,
      ...loadHistory().where((String item) => item.toLowerCase() != lower),
    ].take(maxEntries).toList();

    await _preferences.setStringList(historyKey, updated);
    return List<String>.unmodifiable(updated);
  }

  @override
  Future<List<String>> removeQuery(String query) async {
    final lower = query.trim().toLowerCase();
    final updated = loadHistory()
        .where((String item) => item.toLowerCase() != lower)
        .toList();
    if (updated.isEmpty) {
      await _preferences.remove(historyKey);
    } else {
      await _preferences.setStringList(historyKey, updated);
    }
    return List<String>.unmodifiable(updated);
  }

  @override
  Future<void> clearHistory() async {
    await _preferences.remove(historyKey);
  }
}
