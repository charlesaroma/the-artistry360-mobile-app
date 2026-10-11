import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/data/services/realtime/live_invalidation.dart';

void main() {
  final public = liveRoots['public']!;
  final member = liveRoots['member']!;

  test('an entity under an allowed root comes through; the id is ignored', () {
    expect(parseInvalidate({'entity': ['site', 'titles'], 'id': 'ttl_001'}, public), ['site', 'titles']);
    expect(parseInvalidate({'entity': ['member']}, member), ['member']);
  });

  test('a public event can never reach member or Studio data', () {
    expect(parseInvalidate({'entity': ['member', 'library']}, public), isNull);
    expect(parseInvalidate({'entity': ['admin', 'titles']}, public), isNull);
    expect(parseInvalidate({'entity': ['admin', 'titles']}, member), isNull);
  });

  test('malformed payloads are dropped', () {
    for (final bad in <Object?>[null, 'site', 42, {}, {'entity': []}, {'entity': 'site'}, {'entity': ['site', 3]}]) {
      expect(parseInvalidate(bad, public), isNull, reason: '$bad');
    }
  });
}
