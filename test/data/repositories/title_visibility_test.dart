import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/data/repositories/titles/title_repository_local.dart';

void main() {
  final now = DateTime.utc(2026, 10, 11, 12);
  Map<String, dynamic> title(String? status, {String video = 'ready', String? releaseAt}) => {
        'publishStatus': status,
        'video': {'status': video},
        'releaseAt': releaseAt,
      };

  test('published with a ready video is out', () {
    expect(isTitleVisible(title('published'), now), isTrue);
    expect(isTitleVisible(title(null), now), isTrue);
  });

  test('scheduled goes out once its time has passed', () {
    expect(isTitleVisible(title('scheduled', releaseAt: '2026-10-11T11:00:00Z'), now), isTrue);
    expect(isTitleVisible(title('scheduled', releaseAt: '2026-10-11T12:00:00Z'), now), isTrue);
    expect(isTitleVisible(title('scheduled', releaseAt: '2026-10-11T13:00:00Z'), now), isFalse);
    expect(isTitleVisible(title('scheduled'), now), isFalse);
  });

  test('no ready video, or a draft or archived title, is never out', () {
    expect(isTitleVisible(title('published', video: 'processing'), now), isFalse);
    expect(isTitleVisible(title('scheduled', video: 'none', releaseAt: '2026-01-01T00:00:00Z'), now), isFalse);
    expect(isTitleVisible(title('draft'), now), isFalse);
    expect(isTitleVisible(title('unpublished'), now), isFalse);
    expect(isTitleVisible(title('archived'), now), isFalse);
  });
}
