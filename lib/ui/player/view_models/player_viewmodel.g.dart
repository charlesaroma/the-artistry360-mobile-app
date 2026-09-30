// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A grant for one film or episode. Auto-disposed with the player, so a
/// stream link never outlives the screen that asked for it.

@ProviderFor(playback)
final playbackProvider = PlaybackFamily._();

/// A grant for one film or episode. Auto-disposed with the player, so a
/// stream link never outlives the screen that asked for it.

final class PlaybackProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlaybackGrant>,
          PlaybackGrant,
          FutureOr<PlaybackGrant>
        >
    with $FutureModifier<PlaybackGrant>, $FutureProvider<PlaybackGrant> {
  /// A grant for one film or episode. Auto-disposed with the player, so a
  /// stream link never outlives the screen that asked for it.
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

String _$playbackHash() => r'68e7b45a0476009151380f83d85878faa97f0619';

/// A grant for one film or episode. Auto-disposed with the player, so a
/// stream link never outlives the screen that asked for it.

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

  /// A grant for one film or episode. Auto-disposed with the player, so a
  /// stream link never outlives the screen that asked for it.

  PlaybackProvider call(String titleId, {String? episodeId}) =>
      PlaybackProvider._(argument: (titleId, episodeId: episodeId), from: this);

  @override
  String toString() => r'playbackProvider';
}
