// ─── Dependencies ─────────────────────────────────────────────────
// The composition root: the one place that decides which implementation
// serves each repository, from the flavor (config/environment.dart).
// Development gets the `_local` repositories (demo data); staging and
// production get the `_remote` ones (the API). View models read these
// providers; tests override them with fakes from testing/.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/environment.dart';
import 'package:artistry360_stream/data/repositories/account/account_repository.dart';
import 'package:artistry360_stream/data/repositories/account/account_repository_local.dart';
import 'package:artistry360_stream/data/repositories/account/account_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/auth/auth_repository.dart';
import 'package:artistry360_stream/data/repositories/auth/auth_repository_local.dart';
import 'package:artistry360_stream/data/repositories/auth/auth_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/comments/comment_repository.dart';
import 'package:artistry360_stream/data/repositories/comments/comment_repository_local.dart';
import 'package:artistry360_stream/data/repositories/comments/comment_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/content/content_repository.dart';
import 'package:artistry360_stream/data/repositories/content/content_repository_local.dart';
import 'package:artistry360_stream/data/repositories/content/content_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/library/library_repository.dart';
import 'package:artistry360_stream/data/repositories/library/library_repository_local.dart';
import 'package:artistry360_stream/data/repositories/library/library_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/live_updates/live_updates_repository.dart';
import 'package:artistry360_stream/data/repositories/live_updates/live_updates_repository_local.dart';
import 'package:artistry360_stream/data/repositories/live_updates/live_updates_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/payments/payments_repository.dart';
import 'package:artistry360_stream/data/repositories/payments/payments_repository_local.dart';
import 'package:artistry360_stream/data/repositories/payments/payments_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/playback/playback_repository.dart';
import 'package:artistry360_stream/data/repositories/playback/playback_repository_local.dart';
import 'package:artistry360_stream/data/repositories/playback/playback_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/search_history/search_history_repository.dart';
import 'package:artistry360_stream/data/repositories/search_history/search_history_repository_local.dart';
import 'package:artistry360_stream/data/repositories/site/site_repository.dart';
import 'package:artistry360_stream/data/repositories/site/site_repository_local.dart';
import 'package:artistry360_stream/data/repositories/site/site_repository_remote.dart';
import 'package:artistry360_stream/data/repositories/titles/title_repository.dart';
import 'package:artistry360_stream/data/repositories/titles/title_repository_local.dart';
import 'package:artistry360_stream/data/repositories/titles/title_repository_remote.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/demo_member_store.dart';
import 'package:artistry360_stream/data/services/device_service.dart';
import 'package:artistry360_stream/data/services/store_billing_service.dart';
import 'package:artistry360_stream/data/services/token_store.dart';
import 'package:artistry360_stream/domain/models/member.dart';

part 'dependencies.g.dart';

// ── Services ──

@Riverpod(keepAlive: true)
TokenStore tokenStore(Ref ref) => TokenStore();

/// Set by the session view model: what to do when a token refresh fails
/// (sign out). Lets the HTTP layer end the session without knowing the UI.
@Riverpod(keepAlive: true)
class SessionExpiry extends _$SessionExpiry {
  @override
  Future<void> Function() build() => () async {};
  void set(Future<void> Function() onExpired) => state = onExpired;
}

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) => ApiClient.create(
      apiRoot: ref.watch(flavorProvider).apiRoot,
      tokens: ref.watch(tokenStoreProvider),
      onSessionExpired: () => ref.read(sessionExpiryProvider)(),
    );

/// The phone's screen, network and keep-awake, for the player.
@Riverpod(keepAlive: true)
DeviceService deviceService(Ref ref) => const DeviceService();

bool _demo(Ref ref) => ref.watch(flavorProvider).useDemoData;

// ── Repositories ──

/// The demo's signed-in member, shared by the demo repositories (the real
/// API knows who is signed in from the token).
@Riverpod(keepAlive: true)
DemoMemberStore _demoMembers(Ref ref) => DemoMemberStore();

Member? Function() _member(Ref ref) {
  final members = ref.watch(_demoMembersProvider);
  return () => members.current;
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => _demo(ref)
    ? AuthRepositoryLocal(ref.watch(_demoMembersProvider))
    : AuthRepositoryRemote(ref.watch(apiClientProvider), ref.watch(tokenStoreProvider));

@Riverpod(keepAlive: true)
TitleRepository titleRepository(Ref ref) => _demo(ref) ? TitleRepositoryLocal() : TitleRepositoryRemote(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
SiteRepository siteRepository(Ref ref) => _demo(ref) ? SiteRepositoryLocal() : SiteRepositoryRemote(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
LibraryRepository libraryRepository(Ref ref) =>
    _demo(ref) ? LibraryRepositoryLocal(_member(ref)) : LibraryRepositoryRemote(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
CommentRepository commentRepository(Ref ref) =>
    _demo(ref) ? CommentRepositoryLocal(_member(ref)) : CommentRepositoryRemote(ref.watch(apiClientProvider));

@Riverpod(keepAlive: true)
PlaybackRepository playbackRepository(Ref ref) =>
    _demo(ref) ? PlaybackRepositoryLocal(_member(ref)) : PlaybackRepositoryRemote(ref.watch(apiClientProvider), siteBase: WebUrls.stream);

@Riverpod(keepAlive: true)
AccountRepository accountRepository(Ref ref) => _demo(ref)
    ? AccountRepositoryLocal(ref.watch(_demoMembersProvider))
    : AccountRepositoryRemote(ref.watch(apiClientProvider));

/// Device-only in every flavor: recent searches never leave the phone.
@Riverpod(keepAlive: true)
SearchHistoryRepository searchHistoryRepository(Ref ref) => const SearchHistoryRepositoryLocal();

/// Store billing plus our API; demo purchases in development.
@Riverpod(keepAlive: true)
PaymentsRepository paymentsRepository(Ref ref) {
  if (_demo(ref)) return PaymentsRepositoryLocal(ref.watch(_demoMembersProvider));
  final repo = PaymentsRepositoryRemote(ref.watch(apiClientProvider), StoreBillingService());
  ref.onDispose(repo.dispose);
  return repo;
}

/// Legal pages: the API, with the bundled copy as the offline fallback.
@Riverpod(keepAlive: true)
ContentRepository contentRepository(Ref ref) => _demo(ref) ? ContentRepositoryLocal() : ContentRepositoryRemote(ref.watch(apiClientProvider));

/// Changes made elsewhere, over the API's socket; nothing in the demo.
@Riverpod(keepAlive: true)
LiveUpdatesRepository liveUpdatesRepository(Ref ref) {
  final LiveUpdatesRepository repo = _demo(ref)
      ? const LiveUpdatesRepositoryLocal()
      : LiveUpdatesRepositoryRemote(
          origin: ref.watch(flavorProvider).apiBaseUrl,
          token: () => ref.read(tokenStoreProvider).accessToken,
        );
  ref.onDispose(repo.dispose);
  return repo;
}
