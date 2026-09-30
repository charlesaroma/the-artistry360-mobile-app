// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_settings_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Player settings on this device.

@ProviderFor(PlaybackSettings)
final playbackSettingsProvider = PlaybackSettingsProvider._();

/// Player settings on this device.
final class PlaybackSettingsProvider
    extends $AsyncNotifierProvider<PlaybackSettings, PlaybackPrefs> {
  /// Player settings on this device.
  PlaybackSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playbackSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playbackSettingsHash();

  @$internal
  @override
  PlaybackSettings create() => PlaybackSettings();
}

String _$playbackSettingsHash() => r'a96ab963084e1028464b6b3071633a90e87b4c55';

/// Player settings on this device.

abstract class _$PlaybackSettings extends $AsyncNotifier<PlaybackPrefs> {
  FutureOr<PlaybackPrefs> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<PlaybackPrefs>, PlaybackPrefs>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PlaybackPrefs>, PlaybackPrefs>,
              AsyncValue<PlaybackPrefs>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
