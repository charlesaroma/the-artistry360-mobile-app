import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

void main() {
  test('each Studio entity refreshes what shows it', () {
    expect(liveEntitiesFor(['site', 'titles']), {LiveEntity.titles});
    expect(liveEntitiesFor(['site', 'types']), {LiveEntity.taxonomy});
    expect(liveEntitiesFor(['site', 'categories']), {LiveEntity.taxonomy});
    expect(liveEntitiesFor(['site', 'stream-site']), {LiveEntity.site});
    expect(liveEntitiesFor(['site', 'plans']), {LiveEntity.plans});
    expect(liveEntitiesFor(['site', 'faq']), {LiveEntity.faq});
    expect(liveEntitiesFor(['site', 'legal']), {LiveEntity.legal});
  });

  test('a bare root (after a reconnect) refreshes everything under it', () {
    expect(liveEntitiesFor(['site']), LiveEntity.values.toSet()..remove(LiveEntity.member));
    expect(liveEntitiesFor(['member']), {LiveEntity.member});
    expect(liveEntitiesFor(['member', 'library']), {LiveEntity.member});
  });

  test('entities the app does not show change nothing', () {
    expect(liveEntitiesFor(['site', 'ads']), isEmpty);
    expect(liveEntitiesFor(['admin', 'titles']), isEmpty);
  });
}
