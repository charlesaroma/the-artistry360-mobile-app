# The Artistry360 Streaming App — Docs

The Flutter app for Android and iOS (product E). It's a streaming-only reader app: members sign in and watch, and buy on the web.

| Doc | What |
|---|---|
| `01-app-plan.md` | The plan: SRS mapping (E-01 to E-09), reader-app rules, stack, folders, Riverpod state, sign-in, player, live classes, deep links, release, phases, progress |

Shared with the websites, in the website repo (`the_artistry360_2024/docs/`):

| Doc | What |
|---|---|
| `17-api-server.md` | The one Node.js API the app, the websites and the Studio share: sessions, playback, push, `app/config` |
| `14-state-management.md` | The web's state model that Riverpod mirrors here |
| `15-legal.md` | Legal pages the app links to |
| `SRS.md`, `client-docs/Artistry360_SRS.pdf` | Requirements (section 07 is this app) |
| `brand/README.md` | The Orbit A logo, colours and splash animation |

## Rules

1. **Reader app.** No prices, Buy or Subscribe, and no links to checkout. A locked title says "This title isn't included in your plan."
2. **Layers.** Screens read providers; providers call repositories; only repositories call the API (`core/api`). Screens may use model classes, never repositories.
3. **One session.** Every provider of a member's own data watches `sessionProvider`, so signing out resets it all.
4. **Secrets.** The refresh token lives only in secure storage; the access token only in memory.
5. **The server decides access.** The app's lock message is a hint; playback asks the API.

## Run

```bash
flutter pub get
dart run build_runner build          # after changing a provider or a model (writes *.g.dart)
flutter run                          # demo data (no API needed)
flutter run --dart-define=USE_MOCKS=false --dart-define=API_BASE_URL=https://staging-api.theartistry360.com --dart-define=APP_ENV=staging
```

Demo sign-in: any email, and a password of at least 8 characters.

## Check before every commit

```bash
flutter analyze && flutter test
```
