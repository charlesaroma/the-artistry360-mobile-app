import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/data/repositories/playback/playback_repository.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';
import 'package:artistry360_stream/ui/player/view_models/player_viewmodel.dart';

/// Answers after a delay, like the network.
class SlowPlayback implements PlaybackRepository {
  @override
  Future<PlaybackGrant> start(String titleId, {String? episodeId, bool dataSaver = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return PlaybackGrant(url: 'https://example.org/$titleId.m3u8', expiresAt: DateTime(2099));
  }

  @override
  Future<String> captionText(Caption caption) async => 'WEBVTT';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // The grant must load for a screen that only reads it. (The app once failed
  // here with "Cannot use the Ref … after it has been disposed" because the
  // provider used `ref` after an await; the fix is to take everything from
  // `ref` first. This container test doesn't reproduce that timing, so it
  // guards the behaviour, not the exact bug.)
  test('a grant loads when read on its own, even if listening stops', () async {
    final c = ProviderContainer(overrides: [playbackRepositoryProvider.overrideWithValue(SlowPlayback())]);
    addTearDown(c.dispose);
    // Take the future, stop listening at once, and let the container tidy up,
    // as a screen does when it only reads: the load must still finish.
    final sub = c.listen(playbackProvider('ttl_004').future, (_, _) {});
    final future = sub.read();
    sub.close();
    await c.pump();
    final grant = await future;
    expect(grant.url, endsWith('ttl_004.m3u8'));
  });
}
