// ─── Player Screen ────────────────────────────────────────────────
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart' hide Caption;

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/ui/app_sheet.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/playback_settings_viewmodel.dart';
import 'package:artistry360_stream/ui/player/view_models/playback_session.dart';
import 'package:artistry360_stream/ui/player/view_models/player_viewmodel.dart';
import 'package:artistry360_stream/ui/player/widgets/player_layers.dart';
import 'package:artistry360_stream/ui/player/widgets/player_settings_sheet.dart';
import 'package:artistry360_stream/utils/orientation.dart';

/// The full-screen player. A [PlaybackSession] does the playing; this screen
/// owns what's on screen: landscape and full screen while open, the secure
/// window, showing and hiding the controls, double-tap seeking, the rating
/// notice, and covering the picture while an iPhone records its screen.
class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key, required this.titleId, this.episodeId, this.fromStart = false});
  final String titleId;
  final String? episodeId;

  /// Start over: ignore the saved place.
  final bool fromStart;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final PlaybackSession _session;
  late final _device = ref.read(playerDeviceProvider);

  bool _controls = true;
  bool _notice = false;
  bool _captured = false;
  bool? _flash; // true: forward, false: back, null: none
  bool? _tapSide;
  Timer? _hide, _capture, _flashTimer, _noticeTimer;

  // ── Lifecycle ──

  @override
  void initState() {
    super.initState();
    _session = PlaybackSession(
      episodeId: widget.episodeId,
      fromStart: widget.fromStart,
      stingAllowed: !(WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations),
      deps: SessionDeps(
        loadTitle: () => _whileLoading(playerTitleProvider(widget.titleId).future),
        loadGrant: () => _whileLoading(playbackProvider(widget.titleId, episodeId: widget.episodeId).future),
        loadCaption: (c) => _whileLoading(captionTextProvider(c.src).future),
        prefs: () => ref.read(playbackSettingsProvider).value ?? const PlaybackPrefs(),
        library: () => ref.read(myLibraryProvider).value,
        saveProgress: ref.read(myLibraryProvider.notifier).saveProgress,
        network: _device.network,
        firstSting: ref.read(stingSeenProvider.notifier).firstTime,
        openVideo: VideoPlayerController.networkUrl,
      ),
    )..onPlayNext = _goNext;
    _session.addListener(_onSession);

    _rotate(landscape: true);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _device.secure(true);
    _device.keepAwake(true);
    // iOS can't block recording; check for it and cover the picture.
    _capture = Timer.periodic(const Duration(seconds: 2), (_) async {
      final on = await _device.isCaptured();
      if (!mounted || on == _captured) return;
      setState(() => _captured = on);
      if (on) _session.video?.pause();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    for (final t in [_hide, _capture, _flashTimer, _noticeTimer]) {
      t?.cancel();
    }
    _session
      ..removeListener(_onSession)
      ..dispose();
    _device.secure(false);
    _device.keepAwake(false);
    _rotate(landscape: false);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  /// iOS 16+ refuses a jump straight from "portrait only" to "landscape
  /// only" (or back): allow both for a moment, then narrow it down.
  /// Leaving needs longer: the "any" step must land while the page animates away.
  static Future<void> _rotate({required bool landscape}) async {
    await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    await Future<void>.delayed(Duration(milliseconds: landscape ? 50 : 350));
    await SystemChrome.setPreferredOrientations(
      landscape ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight] : appOrientations(),
    );
  }

  /// Reads a provider's future while listening to it, so Riverpod keeps it
  /// alive until the answer arrives (a plain `read` lets an auto-dispose
  /// provider be torn down mid-load).
  Future<T> _whileLoading<T>(ProviderListenable<Future<T>> future) async {
    final sub = ref.listenManual<Future<T>>(future, (_, _) {});
    try {
      return await sub.read();
    } finally {
      sub.close();
    }
  }

  Future<void> _start({bool allowMobileData = false}) async {
    await ref.read(playbackSettingsProvider.future); // settings ready first
    await _session.start(allowMobileData: allowMobileData);
    if (!mounted || _session.video == null) return;
    setState(() => _notice = true);
    _noticeTimer = Timer(const Duration(seconds: 7), () => mounted ? setState(() => _notice = false) : null);
    _bump();
  }

  void _onSession() {
    if (!mounted) return;
    if (_session.ended && _controls) _controls = false;
    setState(() {});
  }

  void _goNext() => context.pushReplacement(Routes.watch(widget.titleId, episodeId: _session.next?.id));

  // ── Controls ──

  void _bump() {
    _hide?.cancel();
    setState(() => _controls = true);
    _hide = Timer(const Duration(seconds: 3), () {
      if (mounted && (_session.video?.value.isPlaying ?? false)) setState(() => _controls = false);
    });
  }

  void _toggleControls() => _controls ? setState(() => _controls = false) : _bump();

  Future<void> _togglePlay() async {
    await _session.togglePlay();
    if (_session.video?.value.isPlaying ?? false) {
      _bump();
    } else {
      _hide?.cancel();
      setState(() => _controls = true);
    }
  }

  void _seekBy(int s) {
    _session.seekBy(s);
    _bump();
  }

  void _doubleTap() {
    final forward = _tapSide ?? true;
    _session.seekBy(forward ? 10 : -10);
    _flashTimer?.cancel();
    setState(() => _flash = forward);
    _flashTimer = Timer(const Duration(milliseconds: 600), () => mounted ? setState(() => _flash = null) : null);
  }

  Future<void> _useCaption(Caption? c) async {
    try {
      await _session.useCaption(c);
    } on Object {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Subtitles didn't load.")));
    }
  }

  Future<void> _openSettings() async {
    _hide?.cancel();
    await showAppSheet<void>(
      context,
      title: 'Playback',
      child: StatefulBuilder(
        builder: (context, setSheet) => PlayerSettingsSheet(
          speed: _session.video?.value.playbackSpeed ?? 1,
          onSpeed: (s) async {
            await _session.video?.setPlaybackSpeed(s);
            setSheet(() {});
          },
          captions: _session.grant?.captions ?? const [],
          caption: _session.caption,
          onCaption: (c) async {
            await _useCaption(c);
            setSheet(() {});
          },
        ),
      ),
    );
    _bump();
  }

  void _close() => Navigator.of(context).maybePop();

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(playbackSettingsProvider).value ?? const PlaybackPrefs();
    return Scaffold(
      backgroundColor: Colors.black,
      body: PlayerLayers(
        session: _session,
        captionSize: prefs.captionSize,
        controls: _controls,
        notice: _notice,
        captured: _captured,
        flash: _flash,
        onTap: _toggleControls,
        onDoubleTapDown: (d) => _tapSide = d.localPosition.dx > MediaQuery.sizeOf(context).width / 2,
        onDoubleTap: _doubleTap,
        onClose: _close,
        onSettings: _openSettings,
        onSeekBy: _seekBy,
        onTogglePlay: _togglePlay,
        onScrubStart: () => _hide?.cancel(),
        onScrubEnd: (to) {
          _session.video?.seekTo(to);
          _bump();
        },
        onRetry: _session.retry,
        onPlayAnyway: () => _start(allowMobileData: true),
        onReplay: () {
          _session.replay();
          _bump();
        },
      ),
    );
  }
}
