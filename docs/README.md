# The Artistry360 Streaming App — Docs

The Flutter app for Android and iOS (product E). It's a streaming-only reader app: members sign in and watch, and buy on the web.

| Doc | What |
|---|---|
| `01-app-plan.md` | The plan: SRS mapping (E-01 to E-09), reader-app rules, stack, Riverpod state, sign-in, player, live classes, deep links, release, phases, progress |
| `02-architecture.md` | Clean architecture: the four layers, the dependency rule, ports and the composition root (`app/di.dart`), errors as `Failure`s, DTOs vs entities, testing per layer, adding a feature |
| `03-flutter-dos-and-donts.md` | Flutter rules with reasons: code layout and heading comments, architecture, widgets, Riverpod, performance, theming, accessibility, platform, security, networking, testing |
| `04-backend-readiness.md` | The API switch contract: ports only, mock parity, the four states; every screen mapped to its port and endpoint |
| `05-design-system.md` | Artistry360 tokens, type, components and how the web's effects (glass, ember, Ken Burns, focus pull, grain, Orbit A) are built in Flutter |

Shared with the websites, in the website repo (`the_artistry360_2024/docs/`):

| Doc | What |
|---|---|
| `17-api-server.md` | The one Node.js API the app, the websites and the Studio share: sessions, playback, push, `app/config` |
| `14-state-management.md` | The web's state model that Riverpod mirrors here |
| `15-legal.md` | Legal pages the app links to |
| `SRS.md`, `client-docs/Artistry360_SRS.pdf` | Requirements (section 07 is this app) |
| `brand/README.md` | The Orbit A logo, colours and splash animation |

## Rules

General Flutter design guidance: the `flutter-mobile-design` skill (`~/.claude/skills/flutter-mobile-design`).


1. **Reader app.** No prices, Buy or Subscribe, and no links to checkout. A locked title says "This title isn't included in your plan."
2. **Clean architecture** (`02-architecture.md`): `presentation → application → domain ← data`. The domain is pure Dart; screens never touch `data/` or `core/api`; every port is bound in `app/di.dart`. `test/architecture_test.dart` enforces it.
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
