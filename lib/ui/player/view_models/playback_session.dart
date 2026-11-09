// ─── Playback Session ─────────────────────────────────────────────
// What happens while one film or episode plays, apart from how it looks:
// starting (grant, resume point, subtitles, the brand sting), saving progress
// every 5 s, skipping intros, the Up next countdown and the end. The player
// screen listens and draws; tests can drive this without any widgets.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart' hide Caption;

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
import 'package:artistry360_stream/domain/models/library.dart';
import 'package:artistry360_stream/domain/models/network_kind.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';

/// Everything a session needs from outside, passed in so it holds no `ref`
/// and no `BuildContext`.
class SessionDeps {
  const SessionDeps({
    required this.loadTitle,
    required this.loadGrant,
    required this.loadCaption,
    required this.prefs,
    required this.library,
    required this.saveProgress,
    required this.network,
    required this.firstSting,
    required this.openVideo,
  });

  final Future<Film> Function() loadTitle;
  final Future<PlaybackGrant> Function() loadGrant;
  final Future<String> Function(Caption c) loadCaption;
  final PlaybackPrefs Function() prefs;
  final Library? Function() library;
  final Future<void> Function({required String titleId, String? episodeId, required double seconds, required double duration, bool done}) saveProgress;
  final Future<NetworkKind> Function() network;

  /// True the first time this title plays this session (the brand sting).
  final bool Function(String titleId) firstSting;

  /// Makes the video controller (swappable in tests).
  final VideoPlayerController Function(Uri url) openVideo;
}

class PlaybackSession extends ChangeNotifier {
  PlaybackSession({required this.deps, required this.episodeId, required this.stingAllowed, this.fromStart = false});

  final SessionDeps deps;
  final String? episodeId;

  /// Start over: play from 0:00 even with a saved place.
  final bool fromStart;

  /// False under reduced motion: no sting then.
  final bool stingAllowed;

  static const upNextSeconds = 10;

  VideoPlayerController? video;
  Film? film;
  Episode? episode;
  PlaybackGrant? grant;
  Caption? caption;
  Object? error;

  /// The raw cause, shown under the error in debug builds only.
  String? errorDetail;

  bool starting = false;
  bool needsWifiOk = false;
  bool sting = false;
  bool ended = false;
  int? countdown;
  bool _introSkipped = false;
  bool _upNextCancelled = false;
  bool _disposed = false;
  Timer? _save;
  Timer? _tick;

  /// Set by the screen: what to do when the next episode should play.
  VoidCallback? onPlayNext;

  Episode? get next => film == null || episode == null ? null : nextEpisode(film!, episode!.id, DateTime.now());

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  // ── Start ──

  Future<void> start({bool allowMobileData = false}) async {
    if (starting) return;
    starting = true;
    error = null;
    needsWifiOk = false;
    _changed();
    try {
      final prefs = deps.prefs();
      if (prefs.wifiOnly && !allowMobileData && await deps.network() == NetworkKind.cellular) {
        needsWifiOk = true;
        return;
      }
      final (f, g) = await (deps.loadTitle(), deps.loadGrant()).wait;
      film = f;
      grant = g;
      episode = episodeId == null ? null : episodeById(f, episodeId);

      final v = deps.openVideo(Uri.parse(g.url));
      await v.initialize();
      if (_disposed) {
        await v.dispose();
        return;
      }
      video = v..addListener(_onTick);

      await _resume(v, f);
      if (prefs.subtitles && g.captions.isNotEmpty) await useCaption(g.captions.first);
      if (stingAllowed && deps.firstSting(f.id)) {
        sting = true;
        _changed();
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        if (_disposed) return;
        sting = false;
      }
      await v.play();
      _save = Timer.periodic(const Duration(seconds: 5), (_) => saveProgress());
    } catch (e, stack) {
      // Say what really happened in the log; the screen shows the plain version.
      debugPrint('Playback failed for ${film?.id ?? '?'}: $e\n$stack');
      errorDetail = '$e';
      error = e is Failure ? e : const Unknown("This video couldn't play. Try again in a moment.");
    } finally {
      starting = false;
      _changed();
    }
  }

  /// Pick up where the member stopped, unless they'd nearly finished or
  /// asked to start over.
  Future<void> _resume(VideoPlayerController v, Film f) async {
    if (fromStart) return;
    final library = deps.library();
    final saved = episode == null ? library?.progress[f.id] : library?.episodes[episode!.id];
    if (saved != null && saved.isUnfinished) await v.seekTo(Duration(milliseconds: (saved.seconds * 1000).round()));
  }

  Future<void> retry() async {
    video?.removeListener(_onTick);
    await video?.dispose();
    video = null;
    await start();
  }

  // ── While playing ──

  void _onTick() {
    final v = video?.value;
    if (v == null || !v.isInitialized || film == null) return;
    final prefs = deps.prefs();
    final pos = v.position.inMilliseconds / 1000;

    final intro = grant?.intro;
    if (intro != null && prefs.autoSkip && !_introSkipped && pos >= intro.start && pos < intro.end) {
      _introSkipped = true;
      skipIntro();
    }
    if (next != null && prefs.autoNext && !_upNextCancelled && countdown == null && v.duration > Duration.zero && v.duration - v.position <= const Duration(seconds: 15)) {
      _startCountdown();
    }
    if (!ended && v.duration > Duration.zero && v.position >= v.duration - const Duration(milliseconds: 300) && !v.isPlaying) {
      ended = true;
      saveProgress(done: true);
      _changed();
    }
  }

  /// The intro is playing and the member skips it by hand.
  bool inIntro(Duration at) {
    final intro = grant?.intro;
    final s = at.inMilliseconds / 1000;
    return intro != null && !deps.prefs().autoSkip && s >= intro.start && s < intro.end - 1;
  }

  void skipIntro() {
    final intro = grant?.intro;
    if (intro != null) video?.seekTo(Duration(milliseconds: (intro.end * 1000).round()));
  }

  void _startCountdown() {
    countdown = upNextSeconds;
    _changed();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_disposed) return t.cancel();
      if (countdown! <= 1) {
        t.cancel();
        playNext();
      } else {
        countdown = countdown! - 1;
        _changed();
      }
    });
  }

  void cancelCountdown() {
    _tick?.cancel();
    countdown = null;
    _upNextCancelled = true;
    _changed();
  }

  void playNext() {
    if (next == null) return;
    saveProgress(done: true);
    onPlayNext?.call();
  }

  // ── Actions ──

  Future<void> togglePlay() async {
    final v = video;
    if (v == null) return;
    if (v.value.isPlaying) {
      await v.pause();
      await saveProgress();
    } else {
      if (ended) return replay();
      await v.play();
    }
  }

  Future<void> seekBy(int seconds) async {
    final v = video;
    if (v == null) return;
    final to = v.value.position + Duration(seconds: seconds);
    await v.seekTo(to < Duration.zero ? Duration.zero : (to > v.value.duration ? v.value.duration : to));
  }

  Future<void> replay() async {
    ended = false;
    _upNextCancelled = false;
    countdown = null;
    _changed();
    await video?.seekTo(Duration.zero);
    await video?.play();
  }

  /// Shows [c] (or no subtitles). Throws if the file can't be loaded.
  Future<void> useCaption(Caption? c) async {
    final v = video;
    if (v == null) return;
    caption = c;
    _changed();
    if (c == null) return v.setClosedCaptionFile(null);
    try {
      final text = await deps.loadCaption(c);
      await v.setClosedCaptionFile(Future.value(WebVTTCaptionFile(text)));
    } catch (_) {
      caption = null;
      _changed();
      rethrow;
    }
  }

  Future<void> saveProgress({bool done = false}) async {
    final v = video?.value;
    final f = film;
    if (v == null || f == null || !v.isInitialized || v.duration == Duration.zero) return;
    try {
      await deps.saveProgress(
        titleId: f.id,
        episodeId: episode?.id,
        seconds: v.position.inMilliseconds / 1000,
        duration: v.duration.inMilliseconds / 1000,
        done: done,
      );
    } on Object {
      // A missed save is harmless: the next one, 5 s later, catches up.
    }
  }

  @override
  void dispose() {
    saveProgress();
    _disposed = true;
    _save?.cancel();
    _tick?.cancel();
    video?.removeListener(_onTick);
    video?.dispose();
    super.dispose();
  }
}
