# 04 — Backend Readiness

**Rule:** switching from demo data to the real API is choosing the entry point: `main_development.dart` (demo) or `main_staging.dart` / `main.dart` (the API). Only `config/dependencies.dart` knows the difference. No screen changes. That holds only if every screen below follows this contract.

## The contract

1. **Screens use view models only.** View models read repository providers from `config/dependencies.dart` (docs/02-architecture.md). A screen never knows whether the data is demo (`_local`) or real (`_remote`).
2. **Mock parity.** Demo data is the API's exact JSON, in `assets/demo/*.json`, exported from the stream site's seed (`tool/export_demo_json.mjs`). It goes through **the same API models** (`data/model/`) as the API, so a shape mismatch fails a test (`test/data/model/demo_parity_test.dart`), not a demo in front of the client.
3. **Four states on every data screen:**

   | State | Shown as |
   |---|---|
   | Loading | A skeleton in the screen's shape (`Skeleton`), not a lone spinner |
   | Empty | An `EmptyState` with a next step ("Titles you save appear here") |
   | Offline or error | `ErrorView`: the `Failure` message and **Try again** (SRS E-09) |
   | Data | The screen |

4. **Refresh.** Pull to refresh re-runs the screen's providers (`ref.refresh`). Writes invalidate what they change.
5. **Sign-in.** Member-only data comes from providers that watch `sessionProvider`. A 401 is refreshed once by the interceptor, then ends the session.
6. **The server decides.** Access (`canWatch`), prices and entitlements are hints in the app. Playback always asks `POST streaming/playback`.

## Screens → repositories → endpoints

**The canonical list of every endpoint, for all clients, is `the_artistry360_2024/docs/12-backend-integration.md`** (section "the stream site and the mobile app"). Joshua builds the API against it, and the server's design is in `17-api-server.md` there. This table maps the app's screens and repositories to those endpoints; when a path changes, change `12` first, then here.

Endpoints are relative to `/api/v1`. **new** marks ones to add to the API design (website repo `docs/17-api-server.md`) when the server is built. Repository methods are exactly as in `lib/data/repositories/`.

| Screen | Repository method | Endpoint | Sign-in |
|---|---|---|---|
| Splash, session | `AuthRepository.restore` | `POST auth/refresh`, `GET auth/me` | — |
| Sign in | `signIn` | `POST auth/login` → `{ accessToken, refreshToken, member }` | — |
| Sign up | `signUp` | `POST auth/register` (same answer) | — |
| Google / Apple | `signInWithGoogle`, `signInWithApple` (the native sheet, then the ID token to the API) | `POST auth/google`, `POST auth/apple` (new) | — |
| Phone | `requestOtp(phone)`, `verifyOtp(phone:, code:)` | `POST auth/otp/request`, `POST auth/otp/verify` (new) | — |
| Forgot password | `requestPasswordReset(email)` (always "sent", never reveals an account) | `POST auth/password/forgot` | — |
| Home: hero, rows, community | `SiteRepository.config` | `GET stream/site` | — |
| Home, Films, Search: catalogue | `TitleRepository.titles` | `GET streaming/titles?published=true` | — |
| Films: filters, chips | `TitleRepository.taxonomy` | `GET streaming/types`, `GET streaming/categories` | — |
| Search | client-side over `titles` (`domain/use_cases/search_titles.dart`) | later `GET streaming/titles?q=` | — |
| Recent searches | `SearchHistoryRepository` (device only, per member) | none | — |
| Films: tabs, filters, sort | client-side over `titles` + `taxonomy` (`domain/use_cases/browse_films.dart`) | later query params on `GET streaming/titles` | — |
| Title page | `TitleRepository.title(id)` (seasons, episodes, cast, crew, trailer) | `GET streaming/titles/:id` | — |
| My List, Continue watching, ratings, progress bars | `LibraryRepository.load` | `GET library` → `{ watchlist, progress: { titles, episodes }, ratings }` (new) | Yes |
| My List toggle | `addToList(id)`, `removeFromList(id)` | `PUT/DELETE library/watchlist/:titleId` (new) | Yes |
| Like, love, not for me | `rate(id, rating)` (null clears) | `PUT library/ratings/:titleId` `{ rating }`, `DELETE …` (new) | Yes |
| Comments | `CommentRepository.list`, `post`, `toggleLike`, `report`, `delete` | `GET/POST streaming/titles/:id/comments`, `POST …/comments/:cid/like`, `POST …/:cid/report`, `DELETE …/:cid` (new) | Read: no; write: yes |
| Comment likes | `CommentRepository.liked` | `GET library/comment-likes` (new) | Yes |
| Player | `PlaybackRepository.start(titleId, episodeId:, dataSaver:)` → `PlaybackGrant { url, expiresAt, captions, intro, adBreaks }` | `POST streaming/playback` `{ titleId, episodeId?, quality?: "data_saver" }` (new) | Yes |
| Subtitles | `PlaybackRepository.captionText(caption)` | the caption file's https URL (site-relative paths resolve against the stream site), fetched **without** the member's token | — |
| Player progress | `LibraryRepository.saveProgress(...)` every 5 s and on exit | `PUT library/progress` `{ titleId, episodeId?, seconds, duration, done }` (new) | Yes |
| Viewing activity | `removeProgress(id)`, `clearProgress` | `DELETE library/progress[/:titleId]` (new) | Yes |
| Plans and film rentals for sale | `PaymentsRepository.catalog` | `GET payments/catalog` → `{ plans[{ id, name, priceUGX, interval, benefits, highlight, store{ apple, google } }], films{ rentalHours (24), offers[{ titleId, priceUGX, store } or { titleId, premiereAt, premiereDays, stages{ early, premiere, standard: { priceUGX, store } } }] } }`; a plan may also carry `period{ name, days }` for an editable billing period (weekly…) (new) | Yes |
| Subscribe, rent | `subscribe(plan)`, `rent(film)` → the store sheet, then | `POST payments/apple/verify` `{ productId, transactionId, receipt, titleId? }`, `POST payments/google/verify` `{ productId, purchaseToken, titleId? }` → the member (new) | Yes |
| Renewals, refunds, Ask to Buy | `PaymentsRepository.updates` (store stream) | + App Store Server Notifications v2 and Google RTDN webhooks on the server (new) | — |
| Restore purchases | `restore()` | the store, then the verify endpoints | Yes |
| Account: name | `AccountRepository.updateName` | `PATCH auth/me` → the member | Yes |
| Email | `requestEmailChange(newEmail, password)`, `confirmEmailChange(newEmail, code)` | `POST auth/me/email`, `POST auth/me/email/verify` (new) | Yes |
| Phone | `requestPhoneChange(phone)`, `confirmPhoneChange(phone, code)` | `POST auth/me/phone`, `POST auth/me/phone/verify` (new) | Yes |
| Password (change, or set a first one) | `setPassword(current?, next)` | `POST auth/me/password` → the member; revokes other sessions | Yes |
| Connected sign-ins | `connect(method)`, `disconnect(method)` | `POST/DELETE auth/me/providers/:provider` (new; connect needs the Google/Apple SDKs) | Yes |
| Devices | `sessions()`, `signOutSession(id)`, `signOutEverywhere()` | `GET auth/sessions`, `DELETE auth/sessions/:id`, `POST auth/sessions/revoke-all` | Yes |
| Notifications | `notificationPrefs()`, `saveNotificationPrefs(p)` | `GET/PUT me/notification-preferences` (new) | Yes |
| Report a problem | `reportProblem(message, diagnostics)` | `POST support/reports` (new) | Yes |
| Delete account | `deleteAccount(password?)` | `POST auth/me/delete` `{ password?, confirm: "DELETE" }` (new) | Yes |
| Playback settings | `playbackPrefs`, `savePlaybackPrefs` | none: on the device | — |
| Payment history | `PaymentsRepository.history()` | `GET payments/history` (new) | Yes |
| Cancel / resume a website plan | `cancelSubscription()`, `resumeSubscription()` | `POST payments/subscription/cancel`, `POST payments/subscription/resume` (new) | Yes |
| Help answers | `ContentRepository.faq()` | `GET content/faq` (new), bundled copy offline | — |
| Legal pages | `ContentRepository.legal(slug)` | `GET content/legal/:doc` (new), bundled copy offline | — |

## Before switching a feature to the API

1. The endpoint exists on staging and matches the API model; if the shape differs, change the API model (and the demo JSON), never the domain model.
2. `test/data/model/demo_parity_test.dart` still passes with the updated demo JSON.
3. Run `flutter run -t lib/main_staging.dart`: each screen shows data, or its offline/error state with Try again. It never shows a crash or a blank screen.

## Pay-per-view: one fee, a premiere and a ticket link (app follow-up)

**Superseded design.** The earlier automatic stages (100K / 50K / 1K by date) and the three shared store products were replaced after the client explained the model: a pay-per-view film has **one fee the client edits any time**, an optional `premiereAt` announcement and an optional `ticketUrl` (an outside page). See the Studio repo's `docs/19-pricing-backend-handoff.md`.

**Payment in the app (Josh):** not Apple/Google billing. Tapping pay opens the website's payment page (PesaPal) inside the app, so the person does not feel they left it. Any fee works, with no store price points. **Check before a store release** that App Store and Play Store accept this for this app.

**What the app does today:** it still reads `payments/catalog` offers (a single price per film, the shape it already handled) and the premiere-stage code in `lib/domain/models/film_pricing.dart` is unused by a flat offer. **To do:** show "Premiering on <date>" with **Buy a ticket** (open `ticketUrl`) and **Watch now** (open the web payment page), say "24 hours from payment", read `period{ name, days }` on plans (already done), then retire the store-product code and the stage helpers.
