# The Artistry360 Streaming App — Docs

The Flutter app for Android and iOS (product E). Members sign in, watch, and buy plans and films in the app through Apple's and Google's billing (from the payments step on).

| Doc | What |
|---|---|
| `01-app-plan.md` | The plan: SRS mapping (E-01 to E-09), in-app payments through the stores, stack, Riverpod state, sign-in, player, live classes, deep links, release, phases, progress |
| `02-architecture.md` | The official Flutter architecture (UI by screen, data by type): folders, data flow, layers, Riverpod view models, flavors, member-scoped data, errors, naming, adding a screen |
| `03-flutter-dos-and-donts.md` | Flutter rules with reasons: code layout and heading comments, architecture, widgets, Riverpod, performance, theming, accessibility, platform, security, networking, testing |
| `04-backend-readiness.md` | The API switch contract: repositories only, demo parity, the four states; every screen mapped to its repository and endpoint |
| `06-account.md` | The Account tab: every section (membership, payments, profile, devices, playback, notifications, privacy, help, legal), in-app cancel, security rules, API to add |
| `05-design-system.md` | The Artistry360 tokens, type, components and how the web's effects (glass, ember, Ken Burns, focus pull, grain, Orbit A) are built in Flutter |

Shared with the websites, in the website repo (`the_artistry360_2024/docs/`):

| Doc | What |
|---|---|
| `17-api-server.md` | The one Node.js API the app, the websites and the Studio share: sessions, playback, push, `app/config` |
| `14-state-management.md` | The web's state model that Riverpod mirrors here |
| `15-legal.md` | Legal pages the app links to |
| `SRS.md`, `client-docs/Artistry360_SRS.pdf` | Requirements (section 07 is this app) |
| `brand/README.md` | The Orbit A logo, colours and splash animation |

## Rules

General Flutter design guidance: the `flutter-mobile-design` skill (`~/.claude/skills/flutter-mobile-design`). Official Flutter agent tools: `claude plugin marketplace add flutter/agent-plugins` then `claude plugin install dart-flutter@dart-flutter` (Dart MCP server + official skills).


1. **Payments go through the stores.** Plans and pay-per-view are bought in the app with Apple's and Google's billing (never PesaPal or cards inside the app), priced from the Studio at the web's price (`01-app-plan.md`, section 2; built after step 5). Until then, a locked title shows a neutral message.
2. **Official Flutter architecture** (`02-architecture.md`): views → view models → repositories → services. The domain is pure Dart. Widgets never call repositories. Only `config/dependencies.dart` picks `_remote` or `_local`. `test/architecture_test.dart` enforces it.
3. **One session.** Every view model of a member's own data watches `sessionProvider`, so signing out resets it all.
4. **Secrets.** The refresh token lives only in secure storage; the access token only in memory.
5. **The server decides access.** The app's lock message is a hint; playback asks the API.

## Run

```bash
flutter pub get
dart run build_runner build          # after changing a provider or a model (writes *.g.dart)
flutter run -t lib/main_development.dart   # demo data (no API needed): everyday work
flutter run -t lib/main_staging.dart       # the staging API
flutter run                                # production API (lib/main.dart): what the stores ship
```

Demo sign-in (development only): any email and a password of at least 8 characters, or phone code `123456`. The demo member has an active plan and owns Boda Nights; Red Earth and The Silent Echo stay locked.

In VS Code, pick **Development**, **Staging** or **Production** from Run and Debug (`.vscode/launch.json`).

## Check before every commit

```bash
flutter analyze && flutter test
```
