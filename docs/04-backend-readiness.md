# 04 — Backend Readiness

**Rule:** switching from demo data to the real API is one flag, `--dart-define=USE_MOCKS=false`, and one file, `app/di.dart`. No screen changes. That holds only if every screen below follows this contract.

## The contract

1. **Screens use ports only.** Data comes through Riverpod providers over domain ports (docs/02-architecture.md). A screen never knows whether the data is demo or real.
2. **Mock parity.** Demo data is the API's exact JSON, in `assets/demo/*.json`, exported from the stream site's seed (`tool/export_demo_json.mjs`). It goes through **the same DTOs** as the API, so a shape mismatch fails a test (`test/data/demo_parity_test.dart`), not a demo in front of the client.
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

## Screens → ports → endpoints

Endpoints are relative to `/api/v1`. **new** marks ones to add to the API design (website repo `docs/17-api-server.md`) when the server is built.

| Screen | Port method | Endpoint | Sign-in |
|---|---|---|---|
| Splash, session | `AuthRepository.restore` | `POST auth/refresh`, `GET auth/me` | — |
| Sign in | `signIn` | `POST auth/login` | — |
| Sign up | `signUp` | `POST auth/register` | — |
| Google / Apple | `signInWithGoogle(idToken)`, `signInWithApple(idToken)` | `POST auth/google`, `POST auth/apple` (new) | — |
| Phone | `requestOtp(phone)`, `verifyOtp(phone, code)` | `POST auth/otp/request`, `POST auth/otp/verify` (new) | — |
| Forgot password | `requestPasswordReset(email)` | `POST auth/password/forgot` | — |
| Home: hero, rows, community | `SiteRepository.config` | `GET stream/site` | — |
| Home, Films: catalogue | `CatalogueRepository.titles` | `GET streaming/titles?published=true` | — |
| Films: filters | `types`, `categories` | `GET streaming/types`, `GET streaming/categories` | — |
| Search | `CatalogueRepository.search(q)` | `GET streaming/titles?q=` | — |
| Title page | `title(id)` (seasons, episodes, cast, crew, trailer) | `GET streaming/titles/:id` | — |
| Continue watching, progress bars | `LibraryRepository.progress`, `episodeProgress` | `GET library/progress` (new) | Yes |
| My List | `watchlist`, `toggleWatchlist(id)` | `GET library/watchlist`, `PUT/DELETE library/watchlist/:titleId` (new) | Yes |
| Ratings (like, love, not for me) | `ratings`, `rate(id, rating)` | `GET library/ratings`, `PUT/DELETE library/ratings/:titleId` (new) | Yes |
| Comments | `CommentsRepository.list/post/like/report/delete` | `GET/POST streaming/titles/:id/comments`, `POST …/comments/:cid/like`, `POST …/report`, `DELETE …/:cid` (new) | Read: no; write: yes |
| Player | `PlaybackRepository.start(titleId, episodeId)` → `PlaybackGrant` | `POST streaming/playback` (new) | Yes |
| Player progress | `saveProgress(...)` every 5 s | `PUT library/progress` (new) | Yes |
| Account: member | `AccountRepository.me` | `GET auth/me` | Yes |
| Security | `updateProfile`, `requestEmailChange`, `changePassword`, `signOutEverywhere` | `PATCH auth/me`, `POST auth/me/email`, `POST auth/me/password`, `POST auth/sessions/revoke-all` | Yes |
| Viewing activity | `LibraryRepository.progress`, `removeProgress(id)`, `clearProgress` | `GET/DELETE library/progress[/:titleId]` (new) | Yes |
| Privacy & data | `deleteAccount` | `DELETE auth/me` | Yes |
| Legal, voting, academy | — (web links) | the websites | — |

## Before switching a feature to the API

1. The endpoint exists on staging and matches the DTO; if the shape differs, change the DTO (and the demo JSON), never the entity.
2. `test/data/demo_parity_test.dart` still passes with the updated demo JSON.
3. Run with `USE_MOCKS=false` against staging: each screen shows data, or its offline/error state with Try again. It never shows a crash or a blank screen.
