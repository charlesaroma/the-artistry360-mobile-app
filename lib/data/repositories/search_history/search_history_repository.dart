// ─── Search History Repository ────────────────────────────────────

/// A member's recent searches, newest first. Kept on the device only (like
/// the web), separately per member, so a shared phone never shows another
/// member's searches.
abstract interface class SearchHistoryRepository {
  Future<List<String>> recent(String memberId);
  Future<void> add(String memberId, String query);
  Future<void> remove(String memberId, String query);
  Future<void> clear(String memberId);
}
