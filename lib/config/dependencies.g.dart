// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependencies.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tokenStore)
final tokenStoreProvider = TokenStoreProvider._();

final class TokenStoreProvider
    extends $FunctionalProvider<TokenStore, TokenStore, TokenStore>
    with $Provider<TokenStore> {
  TokenStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tokenStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tokenStoreHash();

  @$internal
  @override
  $ProviderElement<TokenStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TokenStore create(Ref ref) {
    return tokenStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TokenStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TokenStore>(value),
    );
  }
}

String _$tokenStoreHash() => r'1a3723cb9c87a80308bd518f02c3e17b42cdd4e8';

/// Set by the session view model: what to do when a token refresh fails
/// (sign out). Lets the HTTP layer end the session without knowing the UI.

@ProviderFor(SessionExpiry)
final sessionExpiryProvider = SessionExpiryProvider._();

/// Set by the session view model: what to do when a token refresh fails
/// (sign out). Lets the HTTP layer end the session without knowing the UI.
final class SessionExpiryProvider
    extends $NotifierProvider<SessionExpiry, Future<void> Function()> {
  /// Set by the session view model: what to do when a token refresh fails
  /// (sign out). Lets the HTTP layer end the session without knowing the UI.
  SessionExpiryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionExpiryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionExpiryHash();

  @$internal
  @override
  SessionExpiry create() => SessionExpiry();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$sessionExpiryHash() => r'b7af103b437438d4f4a9524480e50290a4ffce68';

/// Set by the session view model: what to do when a token refresh fails
/// (sign out). Lets the HTTP layer end the session without knowing the UI.

abstract class _$SessionExpiry extends $Notifier<Future<void> Function()> {
  Future<void> Function() build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<Future<void> Function(), Future<void> Function()>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Future<void> Function(), Future<void> Function()>,
              Future<void> Function(),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(apiClient)
final apiClientProvider = ApiClientProvider._();

final class ApiClientProvider
    extends $FunctionalProvider<ApiClient, ApiClient, ApiClient>
    with $Provider<ApiClient> {
  ApiClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiClientHash();

  @$internal
  @override
  $ProviderElement<ApiClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ApiClient create(Ref ref) {
    return apiClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApiClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApiClient>(value),
    );
  }
}

String _$apiClientHash() => r'86b37f44f4a46e2f2c431b8de26e7f3799a3e5cd';

/// The phone's screen, network and keep-awake, for the player.

@ProviderFor(deviceService)
final deviceServiceProvider = DeviceServiceProvider._();

/// The phone's screen, network and keep-awake, for the player.

final class DeviceServiceProvider
    extends $FunctionalProvider<DeviceService, DeviceService, DeviceService>
    with $Provider<DeviceService> {
  /// The phone's screen, network and keep-awake, for the player.
  DeviceServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceServiceHash();

  @$internal
  @override
  $ProviderElement<DeviceService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceService create(Ref ref) {
    return deviceService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceService>(value),
    );
  }
}

String _$deviceServiceHash() => r'7315242d961a333171df5cf8d05437d3dfbdccf6';

/// The demo's signed-in member, shared by the demo repositories (the real
/// API knows who is signed in from the token).

@ProviderFor(_demoMembers)
final _demoMembersProvider = _DemoMembersProvider._();

/// The demo's signed-in member, shared by the demo repositories (the real
/// API knows who is signed in from the token).

final class _DemoMembersProvider
    extends
        $FunctionalProvider<DemoMemberStore, DemoMemberStore, DemoMemberStore>
    with $Provider<DemoMemberStore> {
  /// The demo's signed-in member, shared by the demo repositories (the real
  /// API knows who is signed in from the token).
  _DemoMembersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_demoMembersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_demoMembersHash();

  @$internal
  @override
  $ProviderElement<DemoMemberStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DemoMemberStore create(Ref ref) {
    return _demoMembers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DemoMemberStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DemoMemberStore>(value),
    );
  }
}

String _$_demoMembersHash() => r'2af886ec4fd0119b0bcff79ef06685d4815e8ba0';

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'7d296e94364fc1076f59c6a3143115c076f582bd';

@ProviderFor(titleRepository)
final titleRepositoryProvider = TitleRepositoryProvider._();

final class TitleRepositoryProvider
    extends
        $FunctionalProvider<TitleRepository, TitleRepository, TitleRepository>
    with $Provider<TitleRepository> {
  TitleRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleRepositoryHash();

  @$internal
  @override
  $ProviderElement<TitleRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TitleRepository create(Ref ref) {
    return titleRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TitleRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TitleRepository>(value),
    );
  }
}

String _$titleRepositoryHash() => r'47a0fca5fbe5eaf2c20eacd4247c34b1ea2600fb';

@ProviderFor(siteRepository)
final siteRepositoryProvider = SiteRepositoryProvider._();

final class SiteRepositoryProvider
    extends $FunctionalProvider<SiteRepository, SiteRepository, SiteRepository>
    with $Provider<SiteRepository> {
  SiteRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'siteRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$siteRepositoryHash();

  @$internal
  @override
  $ProviderElement<SiteRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SiteRepository create(Ref ref) {
    return siteRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SiteRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SiteRepository>(value),
    );
  }
}

String _$siteRepositoryHash() => r'548f31effc5f8418c13d1d44c18ca1b88e397ce3';

@ProviderFor(libraryRepository)
final libraryRepositoryProvider = LibraryRepositoryProvider._();

final class LibraryRepositoryProvider
    extends
        $FunctionalProvider<
          LibraryRepository,
          LibraryRepository,
          LibraryRepository
        >
    with $Provider<LibraryRepository> {
  LibraryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryRepositoryHash();

  @$internal
  @override
  $ProviderElement<LibraryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LibraryRepository create(Ref ref) {
    return libraryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryRepository>(value),
    );
  }
}

String _$libraryRepositoryHash() => r'fcf0aa576f07cd8c610ca5db77cf5550f3cf348f';

@ProviderFor(commentRepository)
final commentRepositoryProvider = CommentRepositoryProvider._();

final class CommentRepositoryProvider
    extends
        $FunctionalProvider<
          CommentRepository,
          CommentRepository,
          CommentRepository
        >
    with $Provider<CommentRepository> {
  CommentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'commentRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$commentRepositoryHash();

  @$internal
  @override
  $ProviderElement<CommentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CommentRepository create(Ref ref) {
    return commentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CommentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CommentRepository>(value),
    );
  }
}

String _$commentRepositoryHash() => r'074626f411343fc3de181f79fef3558062d70eb8';

@ProviderFor(playbackRepository)
final playbackRepositoryProvider = PlaybackRepositoryProvider._();

final class PlaybackRepositoryProvider
    extends
        $FunctionalProvider<
          PlaybackRepository,
          PlaybackRepository,
          PlaybackRepository
        >
    with $Provider<PlaybackRepository> {
  PlaybackRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playbackRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playbackRepositoryHash();

  @$internal
  @override
  $ProviderElement<PlaybackRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PlaybackRepository create(Ref ref) {
    return playbackRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaybackRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaybackRepository>(value),
    );
  }
}

String _$playbackRepositoryHash() =>
    r'307d409715d5c03faf37b2db10e9b77a3892b2c4';

@ProviderFor(accountRepository)
final accountRepositoryProvider = AccountRepositoryProvider._();

final class AccountRepositoryProvider
    extends
        $FunctionalProvider<
          AccountRepository,
          AccountRepository,
          AccountRepository
        >
    with $Provider<AccountRepository> {
  AccountRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountRepositoryHash();

  @$internal
  @override
  $ProviderElement<AccountRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AccountRepository create(Ref ref) {
    return accountRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountRepository>(value),
    );
  }
}

String _$accountRepositoryHash() => r'5319f4990c0d27a2e08b601401b002d234fd7d06';

/// Device-only in every flavor: recent searches never leave the phone.

@ProviderFor(searchHistoryRepository)
final searchHistoryRepositoryProvider = SearchHistoryRepositoryProvider._();

/// Device-only in every flavor: recent searches never leave the phone.

final class SearchHistoryRepositoryProvider
    extends
        $FunctionalProvider<
          SearchHistoryRepository,
          SearchHistoryRepository,
          SearchHistoryRepository
        >
    with $Provider<SearchHistoryRepository> {
  /// Device-only in every flavor: recent searches never leave the phone.
  SearchHistoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchHistoryRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchHistoryRepositoryHash();

  @$internal
  @override
  $ProviderElement<SearchHistoryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SearchHistoryRepository create(Ref ref) {
    return searchHistoryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchHistoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchHistoryRepository>(value),
    );
  }
}

String _$searchHistoryRepositoryHash() =>
    r'c43b96711a13679f9451f9671af964b775786295';

/// Store billing plus our API; demo purchases in development.

@ProviderFor(paymentsRepository)
final paymentsRepositoryProvider = PaymentsRepositoryProvider._();

/// Store billing plus our API; demo purchases in development.

final class PaymentsRepositoryProvider
    extends
        $FunctionalProvider<
          PaymentsRepository,
          PaymentsRepository,
          PaymentsRepository
        >
    with $Provider<PaymentsRepository> {
  /// Store billing plus our API; demo purchases in development.
  PaymentsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'paymentsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$paymentsRepositoryHash();

  @$internal
  @override
  $ProviderElement<PaymentsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PaymentsRepository create(Ref ref) {
    return paymentsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PaymentsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PaymentsRepository>(value),
    );
  }
}

String _$paymentsRepositoryHash() =>
    r'7c27e14b937ab200b3f4f74c77e978dd10a632ea';

/// Legal pages: the API, with the bundled copy as the offline fallback.

@ProviderFor(contentRepository)
final contentRepositoryProvider = ContentRepositoryProvider._();

/// Legal pages: the API, with the bundled copy as the offline fallback.

final class ContentRepositoryProvider
    extends
        $FunctionalProvider<
          ContentRepository,
          ContentRepository,
          ContentRepository
        >
    with $Provider<ContentRepository> {
  /// Legal pages: the API, with the bundled copy as the offline fallback.
  ContentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentRepositoryHash();

  @$internal
  @override
  $ProviderElement<ContentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ContentRepository create(Ref ref) {
    return contentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContentRepository>(value),
    );
  }
}

String _$contentRepositoryHash() => r'13d88a80da6d68ae56c6d0b37da2267020d6a05d';

/// Changes made elsewhere, over the API's socket; nothing in the demo.

@ProviderFor(liveUpdatesRepository)
final liveUpdatesRepositoryProvider = LiveUpdatesRepositoryProvider._();

/// Changes made elsewhere, over the API's socket; nothing in the demo.

final class LiveUpdatesRepositoryProvider
    extends
        $FunctionalProvider<
          LiveUpdatesRepository,
          LiveUpdatesRepository,
          LiveUpdatesRepository
        >
    with $Provider<LiveUpdatesRepository> {
  /// Changes made elsewhere, over the API's socket; nothing in the demo.
  LiveUpdatesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveUpdatesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveUpdatesRepositoryHash();

  @$internal
  @override
  $ProviderElement<LiveUpdatesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LiveUpdatesRepository create(Ref ref) {
    return liveUpdatesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveUpdatesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveUpdatesRepository>(value),
    );
  }
}

String _$liveUpdatesRepositoryHash() =>
    r'7fee612df93ebb3d9c77465f96aca61989e1ea28';
