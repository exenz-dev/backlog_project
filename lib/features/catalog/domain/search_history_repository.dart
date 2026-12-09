abstract interface class SearchHistoryRepository {
  List<String> loadHistory();
  Future<List<String>> addQuery(String query);
  Future<List<String>> removeQuery(String query);
  Future<void> clearHistory();
}
