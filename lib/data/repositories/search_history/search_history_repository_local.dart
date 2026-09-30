// ─── Search History Repository (device) ───────────────────────────
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/data/repositories/search_history/search_history_repository.dart';

/// Recent searches in shared preferences, at most [limit] per member.
class SearchHistoryRepositoryLocal implements SearchHistoryRepository {
  const SearchHistoryRepositoryLocal({this.limit = 8});
  final int limit;

  static String _key(String memberId) => 'a360.search.$memberId';

  Future<void> _write(String memberId, List<String> items) async =>
      (await SharedPreferences.getInstance()).setStringList(_key(memberId), items);

  @override
  Future<List<String>> recent(String memberId) async => (await SharedPreferences.getInstance()).getStringList(_key(memberId)) ?? const [];

  @override
  Future<void> add(String memberId, String query) async {
    final q = query.trim();
    if (q.length < 2) return;
    final items = (await recent(memberId)).where((x) => x.toLowerCase() != q.toLowerCase());
    await _write(memberId, [q, ...items].take(limit).toList());
  }

  @override
  Future<void> remove(String memberId, String query) async => _write(memberId, [...(await recent(memberId)).where((x) => x != query)]);

  @override
  Future<void> clear(String memberId) async => (await SharedPreferences.getInstance()).remove(_key(memberId));
}
