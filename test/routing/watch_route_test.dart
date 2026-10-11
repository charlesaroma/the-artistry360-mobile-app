import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/routing/routes.dart';

void main() {
  test('the player link resumes by default and starts over with t=0, like the website', () {
    expect(Routes.watch('ttl_001'), '/watch/ttl_001');
    expect(Routes.watch('ttl_001', fromStart: true), '/watch/ttl_001?t=0');
    expect(Routes.watch('ttl_020', episodeId: 'ep_3'), '/watch/ttl_020?ep=ep_3');
    expect(Routes.watch('ttl_020', episodeId: 'ep_3', fromStart: true), '/watch/ttl_020?ep=ep_3&t=0');
  });
}
