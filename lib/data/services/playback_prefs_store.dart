// ─── Playback Prefs Store ─────────────────────────────────────────
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/domain/models/playback_prefs.dart';

/// Player settings on this device (not secret, so shared preferences).
class PlaybackPrefsStore {
  const PlaybackPrefsStore();
  static const _p = 'a360.prefs.';

  Future<PlaybackPrefs> read() async {
    final s = await SharedPreferences.getInstance();
    const d = PlaybackPrefs();
    return PlaybackPrefs(
      autoNext: s.getBool('${_p}autoNext') ?? d.autoNext,
      autoSkip: s.getBool('${_p}autoSkip') ?? d.autoSkip,
      subtitles: s.getBool('${_p}subtitles') ?? d.subtitles,
      dataSaver: s.getBool('${_p}dataSaver') ?? d.dataSaver,
      wifiOnly: s.getBool('${_p}wifiOnly') ?? d.wifiOnly,
      captionSize: CaptionSize.values.where((c) => c.name == s.getString('${_p}captionSize')).firstOrNull ?? d.captionSize,
    );
  }

  Future<void> write(PlaybackPrefs p) async {
    final s = await SharedPreferences.getInstance();
    await Future.wait([
      s.setBool('${_p}autoNext', p.autoNext),
      s.setBool('${_p}autoSkip', p.autoSkip),
      s.setBool('${_p}subtitles', p.subtitles),
      s.setBool('${_p}dataSaver', p.dataSaver),
      s.setBool('${_p}wifiOnly', p.wifiOnly),
      s.setString('${_p}captionSize', p.captionSize.name),
    ]);
  }
}
