# 01 — App Plan

**Rule:** members sign in, watch, and **pay inside the app** through Apple's and Google's billing (decided 30 Sep 2026; section 2). The website keeps its own PesaPal checkout. One account, one membership: a purchase on either works on both. The app and both websites talk to one API (`the_artistry360_2024/docs/17-api-server.md`, in the website repo).

Status: phase A1 started (30 Sep 2026); see section 12. Requirements: the Client's SRS, section 07 (E-01 to E-09), and section 11. Section 11 chose a reader-style app; **that changed on 30 Sep 2026 to in-app payments** (section 2), so the SRS needs updating with the Client. Supported: **Android 8.0 (API 26) and later, iOS 15 and later** (SRS, operating environment).

| SRS | Requirement | Where |
|---|---|---|
| E-01 | Flutter app, same accounts, plans and content as the web | Whole plan; one API |
| E-02 | Email, phone OTP, Google; Sign in with Apple on iOS | Section 6 |
| E-03 | Home, catalogue, search, title, HLS player, continue watching, My List, profile | Sections 1, 7 |
| E-04 | ~~Live classes and push reminders~~ Dropped: no classes in streaming | Section 8 |
| E-05 | Free ad-supported titles through AdMob | Sections 3, 7 |
| E-06 | Voting and academy stay on the website. **The app doesn't link to them** (decided 30 Sep 2026) | `06-account.md` |
| E-07 | Purchases follow the store rules: in-app purchases through Apple and Google billing (changed from reader-style, 30 Sep 2026) | Section 2 |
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
| ~~Live classes~~ | Dropped (client, 13 Oct 2026): no classes in the app or on the stream site |
| Account | Everything in the app, no website links: membership and payments, profile and sign-in, devices, playback, notifications, viewing activity, privacy and data (delete account), help, legal, about, sign out. See **`06-account.md`** |
| Links out (E-06) | None. Voting and the academy stay on the main website and aren't linked from the app |
| Legal | Terms, Privacy, Refunds, Community, Cookies & Ads, Copyright, **shown inside the app** from the same text as the website |
| Offline (E-09) | A clear "You're offline" state with Try again on every screen that loads data; the catalogue shows its last cached copy |

Not in v1: downloads (PRD: none), Chromecast and AirPlay casting, profiles, comments (read-only later).

## 2. In-app payments (decided 30 Sep 2026; built after step 5)

**Decision:**
- Everything the website sells can be bought in the app: subscriptions and pay-per-view films.
- The Studio controls what's for sale and the prices. App prices match the web's.
- The website keeps its PesaPal checkout.

**Store rules** (App Store 3.1.1, Google Play payments policy): digital content bought in an app must use the store's billing. PesaPal, cards or mobile money inside the app would be rejected. So:

| Part | How |
|---|---|
| App | `in_app_purchase` (StoreKit 2 on iOS, Play Billing on Android). A `payments` repository in `data/`, with `_remote` (the stores plus our API) and `_local` (demo purchases) versions. A plans screen and a paywall instead of the locked message. |
| Subscriptions | One store subscription per Studio plan (monthly, yearly…), in one subscription group. Cancel, change and renewal go through the store's own screens (the app links to them). |
| Pay-per-view | Each store needs a product for anything sold. For a growing catalogue, use a small set of price-point "film" products that the server maps to the chosen film. **Check against Apple's and Google's policy before building.** |
| Prices | Set in the Studio. The server pushes them to App Store Connect and the Play Console through their APIs, at each store's nearest price point to the web price. Apple may charge Ugandan buyers in USD. The store fee (15% on the small-business programmes and on subscriptions after a year, otherwise up to 30%) comes out of the Client's share. |
| Server | New API: `POST payments/apple/verify`, `POST payments/google/verify` (confirm the receipt, then grant the plan or film), and store notification webhooks (App Store Server Notifications v2, Google Real-Time Developer Notifications) for renewals, refunds and cancellations. Entitlements stay in one place, so `GET auth/me` is the truth for app and web alike. |
| Legal | Refunds policy: app purchases are refunded by Apple or Google. Terms: store billing terms. Privacy: the stores as payment processors (they share no card details with us). Update the website's legal pages to match. |

**Open items for the Client:**
- **Accounts:** an Apple Developer and Google Play developer account in the Client's name, paid-apps agreements, tax and banking forms, and API keys for the price sync.
- **Mobile money:** confirm which payment methods each store offers Ugandan buyers (Google Play may support mobile money for MTN customers; Apple is mostly cards).
- **The SRS:** update section 11.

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
| Push | `firebase_messaging` (FCM; APNs through Firebase) + `flutter_local_notifications` | New-release and saved-title reminders |
| Crashes | Firebase Crashlytics | |
| Live chat | `socket_io_client` | The same Socket.IO server as the web |

**Why not TanStack Query?** It has no official Flutter version; it's a JavaScript library. The community Dart copies (`fquery`, `cached_query`) are one- or two-person projects, too small to bet a client app on. Riverpod 3 covers the same ideas and is the most widely used choice in Flutter (section 5).

## 4. Architecture

The official Flutter architecture (the guide and its Compass app): `ui/` by screen (views and Riverpod view models), `data/` by type (API models, services, repositories with `_remote` and `_local` versions), `domain/` (pure Dart models and use cases), `config/` wiring per flavor. Data flows one way, and a test enforces the rules. Everything is in **`02-architecture.md`**.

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
| Socket events → `invalidateQueries` (web `14-state-management.md` §12) | A `LiveEntity` revision that data providers watch; see "Live updates" below |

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

### Live updates

A Studio upload, edit or scheduled release reaches the app without a pull-to-refresh. The server contract is in the websites' `docs/17-api-server.md` §8.

**Layers** (`test/architecture_test.dart` holds these):
- `data/services/realtime/live_invalidation.dart` is the Socket.IO transport only.
  - It joins `/public` always, and `/member` while signed in. The member token is in the handshake and is re-read on each reconnect.
  - It reports entities that pass the namespace's root check (`parseInvalidate`).
- `data/repositories/live_updates/`: `LiveUpdatesRepositoryRemote` exposes those as a stream. `…Local`, for the demo flavor, never emits. `config/dependencies.dart` picks one.
- `ui/core/view_models/live_updates_viewmodel.dart` maps each entity to a `LiveEntity` (`liveEntitiesFor`) and bumps `liveRevisionProvider(entity)`.
  - Each data provider watches its entity's revision, so a bump refetches exactly what is on screen.
  - A bare root (after a reconnect) bumps everything under it.

| Server entity | `LiveEntity` | Watched by |
|---|---|---|
| `["site","titles"]` | `titles` | `titles`, `title(id)`, `playerTitle(id)` (and through them Home, Films, Search, My List, similar titles) |
| `["site","types"]`, `["site","categories"]` | `taxonomy` | `taxonomy` |
| `["site","stream-site"]` | `site` | `siteConfig` |
| `["site","plans"]` | `plans` | `storeCatalog` |
| `["site","faq"]`, `["site","legal"]` | `faq`, `legal` | `faq`, `legalDoc(slug)` |
| `["member", …]` | `member` | `MyLibrary`, `devices`, `paymentHistory` |

- **Back from the background after 30 s or more:** `app.dart` (`AppLifecycleListener`) calls `refreshAll()`, because the socket sleeps with the app. This is the backfill, not polling.
- **Scheduled releases:** the server emits `["site","titles"]` at `releaseAt` and sends the "new release" push. The demo catalogue applies the same visibility rule as the API (`isTitleVisible`): video ready, and published or past its scheduled time.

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

## 8. No classes

Dropped (Alexon, 13 Oct 2026): the app and the stream site carry no classes at all, live or recorded. Streaming is films, series, shorts, documentaries and behind the scenes. Academy classes live on theartistry360.com only.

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
| A3 | Push and ads | Reminders and push, IMA and AdMob |
| A4 | Release | Deep links, store listings, privacy forms, TestFlight and internal testing, release |

## 12. Progress

**Phase A1, started 30 Sep 2026.** Built and tested (`flutter analyze` clean, 73 tests passing).

**Foundation**
- Project: `com.theartistry360.artistry360_stream`, Android 8.0+ (minSdk 26), iOS 15+, the INTERNET permission for release builds.
- **Architecture** (`02-architecture.md`): the official Flutter layout (UI by screen, data by type), adopted 30 Sep 2026.
  - Three entry points: development (demo data), staging and production. Production is the default, so a store build can't run on demo sign-in.
  - `test/architecture_test.dart` fails on a wrong import (checked by planting one).
- **Services:**
  - the dio `ApiClient` with envelope unwrapping, `ApiError` and a refresh-once `AuthInterceptor`;
  - the token store: refresh token in secure storage, access token in memory;
  - demo assets.

**Design system** (`05-design-system.md`)
- Quicksand bundled; the web's tokens and theme.
- Components: glass, ember press, Ken Burns, film grain, buttons, chips, age badge, meta line, rows, sheets, skeletons, states.
- The Orbit A splash animation, checked on the iOS Simulator.
- Black native launch screens.

**Backend-ready data** (`04-backend-readiness.md`): seven repositories, each with `_remote` (API) and `_local` (demo) versions:
- **titles** (with seasons, episodes, cast, crew, trailer, captions, ratings) and taxonomy;
- **site** (hero, rows, community card, with WhatsApp links only);
- **auth**: email, sign up, Google, Apple, phone code and forgot password. Google and Apple on the API wait for the Client's accounts;
- **library**: My List, progress, ratings and viewing activity, separate per member;
- **comments**;
- **playback**: short-lived grants, and `Locked` for titles outside the plan;
- **account**: name, email, password, sign out everywhere, delete; playback settings on the device.

**Domain rules** (tested), ported from the web:
- `canWatch`, and Home rows from the Studio settings (`resolveRow`);
- episodes: released, listed seasons, next, and resume;
- liked %, age-rating meanings and the advisory line;
- input checks for email, password, Ugandan phone numbers, the code and the DELETE confirmation.

**Step 4 (Home, Films, Search), 30 Sep 2026:**
- **Glass bottom tabs:** Home, Films, My List, Account. The title page and Search open full screen over any tab.
- **Home:**
  - a featured hero carousel with a 9-second auto-advance (off under reduced motion) and swipe, and a focus pull on each swap;
  - staggered copy, Play / More info / +, and a progress pill;
  - Studio rows with #1–10 ranks and progress bars, "See all" into Films, and the WhatsApp card;
  - a skeleton while loading, and pull to refresh.
- **Films:** type tabs; Genre, Access and Sort sheets; removable chips and Clear all. The filter lives in the URL. It shows a featured banner, genre rows and a grid, or a "nothing matches" state.
- **Search:** title, story, cast and crew; recent searches per member on the device.
- **My List:** Continue watching and Saved (full version in step 7).
- **Poster card:** as on the web, with bookmark, rank, year, progress, and genre with age rating.

**Step 5 (the title page), 30 Sep 2026:**
- **The stage:** Ken Burns backdrop with film grain, back, genre chips, title (a size smaller when long), meta line and synopsis, arriving in sequence.
- **Actions:** Play, Resume, or Play/Continue S1:E3 for series. Under it, the locked message when the title isn't in the plan (a paywall once payments land). Then I like this, Love this!, Not for me (thumbs up first); My List; Share (the system share sheet, with the title's web link).
- **Episodes:** a season picker sheet; rows with still, progress, length or "Coming 5 Nov".
- **Sections:** The story, Parental guidance (rating, meaning, warnings), Cast & crew, Comments, the community card, More like this.
- **Comments:** 500 characters, spoiler cover, like, report, delete your own.
- **Player route:** asks the server for a grant and shows the real states (brand loader, locked, offline). The video itself comes in step 6.

**Step 6 (the player), 30 Sep 2026:**
- **Playback:** landscape and full screen; HLS through `video_player`; resumes where you stopped; the brand sting once per title per session.
- **Controls:** ±10 s, double-tap seek, a scrub bar that seeks on release, and a settings sheet (speed, subtitle track and size, auto next, auto skip intro).
- **Around the video:** the rating notice for 7 s, Skip intro or auto-skip, Up next with a 10-second countdown, and an end screen with ratings. Progress is saved every 5 s, on pause and on exit.
- **Settings honoured:** Wi-Fi only (asks first on mobile data) and data saver (asks the server for about 480p).
- **Protection:** the screen stays on. Android blocks screenshots and recordings (FLAG_SECURE); iOS covers the picture while the screen is recorded or mirrored.
- **Native code:** one small channel, in `MainActivity.kt` and `AppDelegate.swift`, for the secure screen, recording detection and network type. `connectivity_plus` conflicts with `wakelock_plus`, which is why the network check is native.
- **Code layout:** the playback logic lives in `PlaybackSession`; the screen only draws. `test/code_size_test.dart` enforces file (300) and `build()` (100) limits.
- **Not yet:** ads before free titles (AdMob, E-05). An iOS build to confirm the new Swift code: it passes a syntax check, but the full build clashed with a `flutter run` already open on the simulator.

**Payments (in-app purchases), 30 Sep 2026:**
- **Buying:** through `in_app_purchase` (StoreKit on iOS, Play Billing on Android). Each purchase follows the same order:
  1. the catalog from `GET payments/catalog`, which the Studio sets;
  2. the store sheet takes the payment;
  3. the server confirms the receipt (`POST payments/apple|google/verify`);
  4. only then is the purchase completed with the store.
- **Later confirmations:** renewals, restores and "Ask to Buy" approvals are confirmed as they arrive and update the member.
- **Paywall on a locked title:** "Rent · UGX 1,000" (24 hours from payment; the price follows the premiere: early access, premiere, then standard, see docs/04) for pay-per-view, and "Subscribe to watch" with the plan cards for plan titles. Episodes open it too.
- **Plans screen** (`/plans`): the current plan is marked, with switching plans.
- **The stores' required small print:** auto-renewal, cancelling in the store, charged to your Apple or Google account, Terms, Privacy, and Restore purchases.
- **Legal pages in the app** (`/legal/:doc`) from the website's own text. They're exported to `assets/demo/legal/` and are also the offline fallback, and they open when signed out.
- **Demo:** every purchase succeeds and updates the demo member, which the demo auth and payments share through `DemoMemberStore`.
- **Still to do:**
  - store setup: products in App Store Connect and the Play Console, and a StoreKit configuration file for Simulator testing;
  - the server endpoints;
  - switching plans on Android (Play's replacement mode);
  - **updating the website's legal text for app purchases** (it mentions PesaPal only).

**Step 7 (sign-in and Account), 30 Sep 2026:**
- **Sign-in screens:** sign in, sign up (with Terms and Privacy), phone code (two steps, resend timer), forgot password (never says whether an email has an account), Google, and Apple on iPhone.
- **Account** (`06-account.md`), all in the app:
  - membership: plan, change plan, and cancel (in the store, or here for website plans) or resume; films rented, payment history, Restore purchases;
  - profile and sign-in: name; email and phone confirmed by code; set or change password; connect or disconnect Google and Apple (never the last way in);
  - devices; playback (with Wi-Fi only and subtitle size); notifications (billing always on);
  - viewing activity and ratings; privacy and data (delete account, with the store warning);
  - help (FAQ, WhatsApp, email, report a problem with the version and phone); legal pages in the app; about (version, licences); sign out.
- **Still open:**
  - push notifications (Firebase Cloud Messaging), so the toggles are saved but nothing is sent yet;
  - connecting Google and Apple on the API, which needs their SDKs and the Client's accounts;
  - the server endpoints listed in `04`.

**Next:** step 8, visual QA on devices, then store setup.

**Next:** Home, Films and Search (step 4); the title page, episodes and comments (step 5); the player (step 6); My List, Account and the auth screens (step 7); then visual QA on devices (step 8).
