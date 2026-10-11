// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_updates_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A counter per entity. Data providers `ref.watch` it; a bump refetches them.

@ProviderFor(LiveRevision)
final liveRevisionProvider = LiveRevisionFamily._();

/// A counter per entity. Data providers `ref.watch` it; a bump refetches them.
final class LiveRevisionProvider extends $NotifierProvider<LiveRevision, int> {
  /// A counter per entity. Data providers `ref.watch` it; a bump refetches them.
  LiveRevisionProvider._({
    required LiveRevisionFamily super.from,
    required LiveEntity super.argument,
  }) : super(
         retry: null,
         name: r'liveRevisionProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveRevisionHash();

  @override
  String toString() {
    return r'liveRevisionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LiveRevision create() => LiveRevision();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiveRevisionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveRevisionHash() => r'4a8a0858f93b199ed2f773d56b08dc7c84855f06';

/// A counter per entity. Data providers `ref.watch` it; a bump refetches them.

final class LiveRevisionFamily extends $Family
    with $ClassFamilyOverride<LiveRevision, int, int, int, LiveEntity> {
  LiveRevisionFamily._()
    : super(
        retry: null,
        name: r'liveRevisionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// A counter per entity. Data providers `ref.watch` it; a bump refetches them.

  LiveRevisionProvider call(LiveEntity entity) =>
      LiveRevisionProvider._(argument: entity, from: this);

  @override
  String toString() => r'liveRevisionProvider';
}

/// A counter per entity. Data providers `ref.watch` it; a bump refetches them.

abstract class _$LiveRevision extends $Notifier<int> {
  late final _$args = ref.$arg as LiveEntity;
  LiveEntity get entity => _$args;

  int build(LiveEntity entity);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Listens for the app's lifetime (app.dart watches it). The demo flavor's
/// repository never reports a change.

@ProviderFor(LiveUpdates)
final liveUpdatesProvider = LiveUpdatesProvider._();

/// Listens for the app's lifetime (app.dart watches it). The demo flavor's
/// repository never reports a change.
final class LiveUpdatesProvider extends $NotifierProvider<LiveUpdates, void> {
  /// Listens for the app's lifetime (app.dart watches it). The demo flavor's
  /// repository never reports a change.
  LiveUpdatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveUpdatesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveUpdatesHash();

  @$internal
  @override
  LiveUpdates create() => LiveUpdates();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$liveUpdatesHash() => r'826260c4642e5958ff3edf7b564269b0dcbdd11f';

/// Listens for the app's lifetime (app.dart watches it). The demo flavor's
/// repository never reports a change.

abstract class _$LiveUpdates extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
