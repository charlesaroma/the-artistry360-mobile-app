import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/models/library.dart';

void main() {
  Progress p(double s, double d, int minute, {bool done = false}) => Progress(seconds: s, duration: d, updatedAt: DateTime(2026, 9, 30, 12, minute), done: done);

  test('continue watching: unfinished only, most recent first', () {
    final lib = Library(progress: {
      'old': p(100, 1000, 1),
      'new': p(200, 1000, 5),
      'finished': p(995, 1000, 9), // 5 s left: counts as watched
      'done': p(10, 1000, 8, done: true),
    });
    expect(lib.continueIds, ['new', 'old']);
    expect(lib.history.first.key, 'finished', reason: 'viewing activity keeps everything');
  });

  test('fraction is clamped and safe with no duration', () {
    expect(p(1200, 1000, 0).fraction, 1);
    expect(p(10, 0, 0).fraction, 0);
  });
}
