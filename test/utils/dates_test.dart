import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/utils/dates.dart';

void main() {
  final now = DateTime(2026, 9, 30, 12);
  test('shortDate', () {
    expect(shortDate(DateTime(2026, 11, 5), now: now), '5 Nov');
    expect(shortDate(DateTime(2027, 1, 2), now: now), '2 Jan 2027');
  });
  test('timeAgo', () {
    expect(timeAgo(now.subtract(const Duration(seconds: 20)), now: now), 'just now');
    expect(timeAgo(now.subtract(const Duration(minutes: 5)), now: now), '5 min ago');
    expect(timeAgo(now.subtract(const Duration(hours: 3)), now: now), '3 h ago');
    expect(timeAgo(now.subtract(const Duration(days: 1)), now: now), 'yesterday');
    expect(timeAgo(DateTime(2026, 8, 1), now: now), '1 Aug');
  });
}
