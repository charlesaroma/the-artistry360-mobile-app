# 01 — App Plan

**Rule:** the app is a *reader app*. Members sign in and watch; they never pay inside it. Plans and films are bought on stream.theartistry360.com through PesaPal. The app and both websites talk to one API (`the_artistry360_2024/docs/17-api-server.md`, in the website repo).

Status: phase A1 started (30 Sep 2026); see section 12. Requirements: the Client's SRS, section 07 (E-01 to E-09), and section 11 (in-app purchases: reader-style app chosen). Supported: **Android 8.0 (API 26) and later, iOS 15 and later** (SRS, operating environment).

| SRS | Requirement | Where |
|---|---|---|
| E-01 | Flutter app, same accounts, plans and content as the web | Whole plan; one API |
| E-02 | Email, phone OTP, Google; Sign in with Apple on iOS | Section 6 |
| E-03 | Home, catalogue, search, title, HLS player, continue watching, My List, profile | Sections 1, 7 |
| E-04 | Live classes and push reminders | Section 8 |
| E-05 | Free ad-supported titles through AdMob | Sections 3, 7 |
| E-06 | Voting and academy stay on the website; the app links out | Section 1 (Account) |
| E-07 | Purchases follow the store rules: reader-style app | Section 2 |
| E-08 | Published under the Client's store accounts | Section 10 |
| E-09 | Graceful offline state and retry; no downloads | Sections 1, 5 |

## 1. Scope (v1)

| Area | What |
|---|---|
| Start | Splash (Orbit A draws in, `docs/brand/README.md`), sign in, create account |
| Sign in | Email and password, **phone OTP**, Google, **Sign in with Apple** (App Store rule 4.8 requires it whenever Google login is offered) (E-02). Forgot password opens the web page |
| Browse | Home (hero, rows set in Studio › Stream Site), Films (type tabs, genre), search |
| Title | Poster, age-rating badge and content warnings, story, cast and crew, **seasons and episodes** for series, rate (like, love, not for me), My List, share |
| Player | See section 7 |
| My List | Saved titles and Continue Watching |
| Live classes | Timetable, reminders, join the live stream, class chat |
| Account | Membership (read-only: plan, renewal, films bought), Security (name, phone, email, password, sign out of all devices), Playback (auto next, skip intro, subtitles, data saver), Viewing activity, Privacy & data with **delete account in the app** (App Store rule 5.1.1(v)). The same set as the web's `/account` |
| Links out (E-06) | Voting and academy information stay on theartistry360.com; Account links to them in the in-app browser |
| Legal | Terms, Privacy, Refunds, Community, Cookies & Ads, Copyright: the web pages in an in-app browser |
| Offline (E-09) | A clear "You're offline" state with Try again on every screen that loads data; the catalogue shows its last cached copy |

Not in v1: downloads (PRD: none), Chromecast and AirPlay casting, profiles, comments (read-only later).

## 2. Reader-app rules

Apple and Google require their own billing (15–30% commission) for anything sold inside an app. Selling only on the web avoids that, the way Netflix and Spotify do, as long as the app keeps to these rules:

- No prices, no Buy or Subscribe buttons, and no links or instructions pointing to web checkout.
- A locked title says, neutrally, "This title isn't included in your plan." It doesn't mention prices or the website.
- Free titles play, with ads (section 3).
- A new purchase on the web shows in the app on its next refresh (`GET auth/me`).
- Re-check the exact wording against Apple's and Google's policies of the day before each submission.

## 3. Stack

| Need | Choice | Why |
|---|---|---|
| Framework | Flutter (stable), Dart 3 | One codebase for Android and iOS (MOU 3E) |
| Environments | Flavors dev, staging and prod; `--dart-define=API_BASE_URL=…` | The same builds point at different APIs |
| State | **Riverpod 3** + `riverpod_generator` (`riverpod_lint` once Flutter is upgraded: it needs Dart 3.13) | Section 5 |
| Routing | `go_router` | Typed routes, deep links, redirect when signed out |
| HTTP | `dio` with interceptors | Auth, refresh, retry and error mapping in one place |
| Models | Immutable classes + `json_serializable`; generated from the API's OpenAPI spec once it exists | The same shapes as the web. (`freezed` was dropped: its stable release needs an older Dart analyzer than the current Riverpod generator) |
| Secrets | `flutter_secure_storage` | The refresh token only (Keychain, Keystore) |
| Preferences | `shared_preferences` | Playback settings: auto next, skip intro, subtitles, data saver |
| Video | `video_player` (ExoPlayer and AVPlayer: HLS, picture-in-picture) with our own controls | Native players handle HLS best. Spike `media_kit` in week 1 in case quality or subtitle track choice needs it |
| Ads | `interactive_media_ads` (IMA pre-roll, the same VAST tag as the web) and `google_mobile_ads` (AdMob, MOU) | Free tier only; subscribers see none |
| Push | `firebase_messaging` (FCM; APNs through Firebase) + `flutter_local_notifications` | Live class reminders |
| Crashes | Firebase Crashlytics | |
| Live chat | `socket_io_client` | The same Socket.IO server as the web |

**Why not TanStack Query?** It has no official Flutter version; it's a JavaScript library. The community Dart copies (`fquery`, `cached_query`) are one- or two-person projects, too small to bet a client app on. Riverpod 3 covers the same ideas and is the most widely used choice in Flutter (section 5).

## 4. Architecture

Clean architecture, feature-first: `domain` (pure Dart entities, ports, rules), `data` (DTOs, sources, repository implementations), `application` (Riverpod state), `presentation` (screens). Dependencies point inward, ports are bound in `app/di.dart`, and a test enforces the rules. Everything is in **`02-architecture.md`**.

## 5. State management (Riverpod 3)

Three kinds of state, the same split as the web (website repo `docs/14-state-management.md`):

| Kind | Where |
|---|---|
| Server data (catalogue, title, My List, progress, payments) | Riverpod providers over repositories |
| Session (who is signed in) | `sessionProvider` |
| UI (a tab, a form field) | The widget itself; the player's state lives in a scoped `PlayerController` notifier, never in the cache |

The web's TanStack Query ideas, in Riverpod:

| Web (TanStack Query) | App (Riverpod) |
|---|---|
| Query key `["site", "title", id]` | `titleProvider(id)`: a generated family, whose argument is the key |
| Loading, error, data | `AsyncValue` and its `.when(...)` |
| `staleTime`, `gcTime` | Providers auto-dispose when unused. `ref.cacheFor(duration)`, a small extension over `ref.keepAlive()` plus a timer, keeps catalogue data warm |
| Retry, pause when off-screen | Built in to Riverpod 3 |
| `invalidateQueries` after a write | `ref.invalidate(myListProvider)` in the notifier, after the repository call |
| Optimistic update (watchlist toggle) | The `AsyncNotifier` sets the new state first and restores the old one on error |
| `MemberContext` and the `["member", id]` realm | `sessionProvider` (`AsyncNotifier<Member?>`). Every member provider watches it, so signing out or switching account resets all member data at once |
| Persist only `["site", …]` | Catalogue JSON cached on disk for an instant cold start. Member data is never persisted; only the refresh token, in secure storage |
| Socket events → `invalidateQueries` (web plan section 7) | `core/realtime` maps each server event to `ref.invalidate(...)` |

Example:

```dart
@riverpod
Future<Title> title(Ref ref, String id) async {
  ref.cacheFor(const Duration(minutes: 5));
  return ref.watch(catalogueRepositoryProvider).title(id);
}

@riverpod
class MyList extends _$MyList {
  @override
  Future<List<String>> build() {
    ref.watch(sessionProvider); // a new member, a new list
    return ref.watch(libraryRepositoryProvider).myList();
  }

  Future<void> toggle(String titleId) async {
    final before = await future;
    // A new list, never an edit of `before`, so the rollback restores it exactly.
    state = AsyncData(before.contains(titleId) ? before.where((id) => id != titleId).toList() : [titleId, ...before]);
    try {
      await ref.read(libraryRepositoryProvider).toggle(titleId);
    } catch (e, st) {
      state = AsyncData(before); // roll back
      Error.throwWithStackTrace(e, st);
    }
  }
}
```

## 6. Sign-in and tokens

- Methods (E-02): email and password, phone OTP (the same SMS gateway as voting), Google, and Sign in with Apple on iOS.
- The API returns a short access token (15 minutes) and a refresh token in the response body; mobile has no cookies. The refresh token goes into secure storage and is rotated on every refresh (website repo `docs/17-api-server.md`, section 5).
- A dio interceptor catches a 401, refreshes once, holds other requests until then, and retries them. If the refresh fails, the session ends and the router sends the member to sign in.
- Google and Apple sign in natively (`google_sign_in`, `sign_in_with_apple`). The app sends the ID token to `auth/google` or `auth/apple`, which returns our own tokens.
- Account › Security › Sign out of all devices calls the API to revoke every session, including this one.

## 7. Player

- Every play asks `POST streaming/playback` for a **signed, short-lived HLS URL**. The server checks the plan, purchase or free-with-ads access; the app never decides access itself.
- The same behaviour as the web player:
  - adaptive HLS that starts low on slow networks (about 360p on 3G; SRS N-03: playback within 3 s on 4G);
  - resume where you stopped, per episode;
  - auto next;
  - skip intro;
  - subtitles;
  - data saver (capped at 480p);
  - the "Rated PG · Language" notice;
  - double-tap to seek, and picture-in-picture.
- Free tier: an IMA pre-roll (the Studio's ad settings), plus AdMob placements agreed with the Client.
- Protection: Android `FLAG_SECURE` blocks screenshots and screen recording of the player. iOS detects screen capture and blurs the video.

## 8. Live classes

A timetable from `GET academy/live-classes?upcoming=true`, then:
- **Remind me:** a local notification, plus a server push if the class time changes.
- **Join:** the live HLS stream.
- **Chat:** a Socket.IO room for the class.

## 9. Deep links

Universal Links (iOS) and App Links (Android) for `stream.theartistry360.com/title/*` and `/watch/*`, so a shared film link opens the app when it's installed and the website when it isn't. The stream site serves `/.well-known/apple-app-site-association` and `/.well-known/assetlinks.json` from `public/`.

## 10. Quality and release

- **Tests:**
  - repositories against a mocked dio;
  - providers with `ProviderContainer` overrides;
  - widget and golden tests for the main screens;
  - `integration_test` for sign in → play → My List.
- **CI:** Codemagic, or GitHub Actions with Fastlane, builds signed releases to the Client's store accounts (MOU 9.1: Apple USD 99 per year, Google Play USD 25 once).
- **Store listing:** privacy labels (Apple) and the data safety form (Google), taken from the Privacy Policy (website repo `docs/15-legal.md`). Screenshots in the brand style. TestFlight and Play internal testing before release.
- **Forced updates:** on launch the app reads `GET app/config` and blocks versions below the minimum (website repo `docs/17-api-server.md`, section 9).

## 11. Phases (PRD phase 4, 2–30 Nov)

Each phase needs the API modules from the website repo's `docs/17-api-server.md`, section 11, live first.

| # | Phase | Includes |
|---|---|---|
| A1 | Shell | Flavors, theme, router, dio and errors, sign in (email, Google, Apple), home, Films, title page |
| A2 | Watching | Player, progress and resume, series, My List, search, Account |
| A3 | Live and ads | Live classes, chat, reminders and push, IMA and AdMob |
| A4 | Release | Deep links, store listings, privacy forms, TestFlight and internal testing, release |

## 12. Progress

**Phase A1, started 30 Sep 2026.** Built and tested (`flutter analyze` clean, `flutter test` passing):

- Project: `com.theartistry360.artistry360_stream`, Android 8.0+ (minSdk 26), iOS 15+, the INTERNET permission for release builds.
- **Clean architecture** (`02-architecture.md`): every feature split into domain, data, application and presentation; `app/di.dart` binds the ports; `core/errors/failure.dart` for domain failures; `test/architecture_test.dart` fails the build on a wrong import (checked by planting one).
- `core/`:
  - `env` (`--dart-define`, demo data by default);
  - `api` (dio client, envelope unwrapping, `ApiError`, the refresh-once `AuthInterceptor`);
  - `auth/token_store` (refresh token in secure storage, access token in memory);
  - `cache/cache_for`;
  - `links` (E-06);
  - `widgets` (offline/error view with Try again, age badge).
- `app/`: brand theme (the web's tokens), `go_router` with a signed-out redirect and splash, bottom tabs (Home, Account).
- `features/auth`: `Member` model, `AuthRepository` (HTTP + demo), `sessionProvider`, sign-in screen.
- `features/catalogue`: `Film` model, `CatalogueRepository` (HTTP + demo), `titlesProvider`, `titleProvider(id)`, home grid, title page with the reader-app locked message.
- `features/account`: signed-in member, links out to voting, academy and legal pages, sign out.
- **Home** like the stream site: a featured hero (the newest title with wide artwork), then rows (New releases, Free to watch, Films, Series, Class replays), pull to refresh. The rows come from domain rules (`catalogue/domain/browse.dart`) until the API serves the Studio's row settings.
- **Search** (E-03): by title or story, title matches first, case and accents ignored, waits for a pause in typing. Client-side until `GET streaming/titles?q=` is live.
- Tests (27):
  - architecture rules;
  - the `canWatch` rule (free, subscription, lapsed plan, pay-per-view);
  - Home layout (hero, row order, empty rows) and search ranking;
  - DTO → entity mapping and HTTP error → `Failure` mapping;
  - `ApiError` envelope and offline mapping;
  - the full flow: sign in (wrong and right password) → Home hero and rows → search → locked title shows no price → free title shows Play → no-match search → sign out.

**Next in A1:**
- Google, Apple and phone OTP sign-in. These need the Client's accounts first: a Firebase project, Google OAuth client IDs, an Apple Developer account (Sign in with Apple), and the SMS gateway on the API.
- The Orbit A splash animation.
- Films filters (type, genre).

