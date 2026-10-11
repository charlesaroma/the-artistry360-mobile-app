// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A grant for one film or episode, honouring Data saver. Auto-disposed with
/// the player, so a stream link never outlives the screen that asked for it.

@ProviderFor(playback)
final playbackProvider = PlaybackFamily._();

/// A grant for one film or episode, honouring Data saver. Auto-disposed with
/// the player, so a stream link never outlives the screen that asked for it.

final class PlaybackProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlaybackGrant>,
          PlaybackGrant,
          FutureOr<PlaybackGrant>
        >
    with $FutureModifier<PlaybackGrant>, $FutureProvider<PlaybackGrant> {
  /// A grant for one film or episode, honouring Data saver. Auto-disposed with
  /// the player, so a stream link never outlives the screen that asked for it.
  PlaybackProvider._({
    required PlaybackFamily super.from,
    required (String, {String? episodeId}) super.argument,
  }) : super(
         retry: null,
         name: r'playbackProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playbackHash();

  @override
  String toString() {
    return r'playbackProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PlaybackGrant> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PlaybackGrant> create(Ref ref) {
    final argument = this.argument as (String, {String? episodeId});
    return playback(ref, argument.$1, episodeId: argument.episodeId);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaybackProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playbackHash() => r'e209b77bcbb7c221cf7058dd6572ab20e0433e5e';

/// A grant for one film or episode, honouring Data saver. Auto-disposed with
/// the player, so a stream link never outlives the screen that asked for it.

final class PlaybackFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PlaybackGrant>,
          (String, {String? episodeId})
        > {
  PlaybackFamily._()
    : super(
        retry: null,
        name: r'playbackProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A grant for one film or episode, honouring Data saver. Auto-disposed with
  /// the player, so a stream link never outlives the screen that asked for it.

  PlaybackProvider call(String titleId, {String? episodeId}) =>
      PlaybackProvider._(argument: (titleId, episodeId: episodeId), from: this);

  @override
  String toString() => r'playbackProvider';
}

/// The title being played: its name, episodes, rating and intro times.

@ProviderFor(playerTitle)
final playerTitleProvider = PlayerTitleFamily._();

/// The title being played: its name, episodes, rating and intro times.

final class PlayerTitleProvider
    extends $FunctionalProvider<AsyncValue<Film>, Film, FutureOr<Film>>
    with $FutureModifier<Film>, $FutureProvider<Film> {
  /// The title being played: its name, episodes, rating and intro times.
  PlayerTitleProvider._({
    required PlayerTitleFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'playerTitleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playerTitleHash();

  @override
  String toString() {
    return r'playerTitleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Film> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Film> create(Ref ref) {
    final argument = this.argument as String;
    return playerTitle(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlayerTitleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playerTitleHash() => r'41d8ff539e2600e6966d47de43e2c41d228563d5';

/// The title being played: its name, episodes, rating and intro times.

final class PlayerTitleFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Film>, String> {
  PlayerTitleFamily._()
    : super(
        retry: null,
        name: r'playerTitleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The title being played: its name, episodes, rating and intro times.

  PlayerTitleProvider call(String id) =>
      PlayerTitleProvider._(argument: id, from: this);

  @override
  String toString() => r'playerTitleProvider';
}

/// A subtitle track's WebVTT text, keyed by its file.

@ProviderFor(captionText)
final captionTextProvider = CaptionTextFamily._();

/// A subtitle track's WebVTT text, keyed by its file.

final class CaptionTextProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// A subtitle track's WebVTT text, keyed by its file.
  CaptionTextProvider._({
    required CaptionTextFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'captionTextProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$captionTextHash();

  @override
  String toString() {
    return r'captionTextProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as String;
    return captionText(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CaptionTextProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$captionTextHash() => r'76ab36d34f9d5e7499e57657686cf3424face4cf';

/// A subtitle track's WebVTT text, keyed by its file.

final class CaptionTextFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String>, String> {
  CaptionTextFamily._()
    : super(
        retry: null,
        name: r'captionTextProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A subtitle track's WebVTT text, keyed by its file.

  CaptionTextProvider call(String src) =>
      CaptionTextProvider._(argument: src, from: this);

  @override
  String toString() => r'captionTextProvider';
}

@ProviderFor(playerDevice)
final playerDeviceProvider = PlayerDeviceProvider._();

final class PlayerDeviceProvider
    extends $FunctionalProvider<PlayerDevice, PlayerDevice, PlayerDevice>
    with $Provider<PlayerDevice> {
  PlayerDeviceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerDeviceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerDeviceHash();

  @$internal
  @override
  $ProviderElement<PlayerDevice> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlayerDevice create(Ref ref) {
    return playerDevice(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlayerDevice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlayerDevice>(value),
    );
  }
}

String _$playerDeviceHash() => r'9d73fa1c56173c85b4d2059cbea408277e1b08ac';

/// Titles whose brand sting has played this session: once per title, like
/// the web, so bingeing episodes doesn't repeat it.

@ProviderFor(StingSeen)
final stingSeenProvider = StingSeenProvider._();

/// Titles whose brand sting has played this session: once per title, like
/// the web, so bingeing episodes doesn't repeat it.
final class StingSeenProvider
    extends $NotifierProvider<StingSeen, Set<String>> {
  /// Titles whose brand sting has played this session: once per title, like
  /// the web, so bingeing episodes doesn't repeat it.
  StingSeenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stingSeenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stingSeenHash();

  @$internal
  @override
  StingSeen create() => StingSeen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$stingSeenHash() => r'48c0c42d7c6f64d0292b010c91c2aee044e882c9';

/// Titles whose brand sting has played this session: once per title, like
/// the web, so bingeing episodes doesn't repeat it.

abstract class _$StingSeen extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
