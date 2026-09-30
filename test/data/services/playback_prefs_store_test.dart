import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/data/services/playback_prefs_store.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';

void main() {
  test('settings default sensibly, and round-trip', () async {
    SharedPreferences.setMockInitialValues({});
    const store = PlaybackPrefsStore();
    final d = await store.read();
    expect((d.autoNext, d.autoSkip, d.wifiOnly, d.captionSize), (true, false, false, CaptionSize.medium));
    await store.write(d.copyWith(wifiOnly: true, captionSize: CaptionSize.large, autoSkip: true));
    final back = await store.read();
    expect((back.wifiOnly, back.captionSize, back.autoSkip), (true, CaptionSize.large, true));
  });
}
