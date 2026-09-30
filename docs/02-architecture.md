# 02 — Architecture

The app follows the **official Flutter architecture guide** (docs.flutter.dev/app-architecture) and its Compass sample app. The UI is organised **by screen**; the data layer is organised **by type**, because one repository serves many screens. `test/architecture_test.dart` enforces every rule on this page.

## Why

- **Easy to find things.** A screen's code sits in one folder (`ui/title_details/`). The data behind it lives in one place (`data/repositories/titles/`), whatever screen uses it.
- **Easy to debug.** Data flows one way. A wrong value on screen is in the view model, the repository or the API, in that order.
- **One switch to the real API.** Every repository has a `_local` version (demo data) and a `_remote` version (the API). `config/dependencies.dart` picks one per flavor, and screens never know which.
- **Safe by default.** `main.dart` is production. Demo sign-in only exists in `main_development.dart`.

## Folders

```text
lib/
├── main.dart                  production (what the stores ship)
├── main_staging.dart          the staging API
├── main_development.dart      demo data on the device, no server
├── app.dart                   the root widget (MaterialApp.router)
├── config/
│   ├── environment.dart       flavors: API address, demo data on/off
│   ├── dependencies.dart      which repository and service each flavor gets
│   └── links.dart             links out to the websites (voting, academy, legal)
├── routing/
│   ├── router.dart            go_router: routes and redirects (splash, sign in first)
│   └── routes.dart            every path as a constant
├── utils/                     small shared helpers (cache_for.dart)
├── domain/
│   ├── models/                the app's data types: Film, Member, Library… pure Dart
│   └── use_cases/             rules used by many screens: check_access, build_home…
├── data/
│   ├── model/                 API models: the exact JSON the API sends (json_serializable)
│   ├── services/              one per outside source: api/ (HTTP), token_store, demo_assets
│   └── repositories/          one folder per area: titles/ site/ auth/ library/ comments/ playback/ account/
│       └── titles/
│           ├── title_repository.dart          abstract: what screens can ask for
│           ├── title_repository_remote.dart   the API
│           └── title_repository_local.dart    demo data (assets/demo/)
└── ui/
    ├── core/
    │   ├── themes/            tokens (colours, spacing, radii, motion), typography, theme
    │   ├── ui/                shared widgets: buttons, poster card, glass panel, Orbit A logo…
    │   └── view_models/       state many screens share: session, library, catalogue, playback settings
    └── <screen>/              splash, auth, home, search, title_details, player, account…
        ├── view_models/       <screen>_viewmodel.dart
        └── widgets/           <screen>_screen.dart and its private pieces

test/                          mirrors lib/ (domain/, data/, ui/) + architecture_test.dart
testing/                       shared by all tests, never shipped
├── fakes/                     FakeAuth, FakeApiClient
└── models/                    sample films and series
```

## How data flows (one direction)

```text
View (widgets) → View model → [Use case] → Repository → Service → Outside world
   title_details     reads/calls    optional     titles/        api_client   api.theartistry360.com
   _screen.dart      providers                   (source of truth)
```

The data comes back the other way:

1. The service returns the **API model** (JSON-shaped).
2. The repository turns it into a **domain model** and turns HTTP errors into a **`Failure`**.
3. The view model holds it as Riverpod state (`AsyncValue`: loading, error or data).
4. The view rebuilds.

## The layers

| Layer | Folder | Holds | May import |
|---|---|---|---|
| Views | `ui/<screen>/widgets/`, `ui/core/ui/` | Layout, animation, simple ifs, navigation. No data calls. | view models, domain, themes, routes |
| View models | `ui/<screen>/view_models/`, `ui/core/view_models/` | Riverpod providers and notifiers: the screen's state and its actions (load, play, add to My List) | `config/dependencies.dart`, abstract repositories, domain |
| Use cases | `domain/use_cases/` | Rules that combine data or are reused: `canWatch`, `buildHome`, `resumeEpisode`, input checks | domain only |
| Domain models | `domain/models/` | Plain, immutable Dart classes. `Failure` lives here too. | domain only (pure Dart) |
| Repositories | `data/repositories/<area>/` | The source of truth. They call services, map API models to domain models and errors to `Failure`s, and cache. They **never know about each other**. | services, API models, domain |
| Services | `data/services/` | Wrappers around one outside source: HTTP, secure storage, demo files. They hold no state or logic. | nothing app-level |
| API models | `data/model/` | The exact JSON shapes, with `fromJson`, `toEntity()` and, for the demo store, `toJson` | domain |
| Config | `config/` | Wiring only: flavors and `dependencies.dart` | data, domain (never ui) |

## Riverpod in this layout

The official guide uses `ChangeNotifier` view models and says Riverpod fits the same folders. We use **Riverpod 3 with code generation**:

- **A screen's view model** is its providers: `title(id)`, `searchResults(query)`, or a notifier class when the screen has actions (`Comments`, `AccountActions`).
- **Shared view models** (`ui/core/view_models/`):
  - `session` (who is signed in);
  - `myLibrary` (My List, progress, ratings, with optimistic writes);
  - `titles` and `taxonomy`;
  - `playbackSettings`.
- **Repositories are providers** in `config/dependencies.dart`. They choose `_local` or `_remote` from `flavorProvider`. Tests override them with `overrideWithValue`.
- **Loading and errors come from `AsyncValue`**, so the guide's `Result<T>` and `Command` classes aren't needed. Screens call `.when(loading:, error:, data:)`, and `ErrorView` turns a `Failure` into the right message and Retry.

## Member-scoped data

Anything that belongs to one member (library, comments likes, account) must never leak to the next person who signs in on the same phone.

- **View models watch the session:**
  - `myLibrary` rebuilds when the member id changes;
  - signed out, it's `Library.empty`.
- **Remote repositories** send the member's token, and the server decides.
- **Local repositories** ask `AuthRepositoryLocal.current` who is signed in, the demo's stand-in for the token. Signed out, they refuse writes with `Unauthorized`. The demo library is stored under the member's id.

## Errors

- The data layer throws only `Failure`s (`domain/models/failure.dart`):

  | Failure | When |
  |---|---|
  | `Offline` | no connection, or a timeout |
  | `Unauthorized` | not signed in, or the session expired |
  | `Locked` | 403: not in the member's plan |
  | `NotFound` | the title or item doesn't exist |
  | `Invalid` | bad input, with field errors |
  | `Unknown` | anything else, with the server's `requestId` |

- Remote repositories wrap each call in `guard()` (`data/services/api/failure_mapping.dart`).
- A failed token refresh calls `sessionExpiryProvider`, which signs the member out.

## Demo data = the API's JSON

- `assets/demo/*.json` is exported from the stream site's seed by `node tool/export_demo_json.mjs`.
- Local repositories parse it with the **same API models** as the remote ones.
- `test/data/model/demo_parity_test.dart` fails if the shapes drift.

## Flavors and running

| Entry point | Data | Use |
|---|---|---|
| `lib/main_development.dart` | `assets/demo/` | Everyday work; no server needed |
| `lib/main_staging.dart` | `https://staging-api.theartistry360.com` | Testing against the real API |
| `lib/main.dart` | `https://api.theartistry360.com` | Store builds |

`flavorProvider` defaults to production. A build that forgets to choose therefore gets the real API, never demo sign-in.

## Naming

- Files are `snake_case`, with one main public class per file.
- Screens are `<screen>_screen.dart` in `widgets/`, and view models are `<screen>_viewmodel.dart`.
- Repositories are `<name>_repository.dart` (abstract), `<name>_repository_remote.dart` and `<name>_repository_local.dart`.
- API models are `<name>_api_model.dart`, with classes named `…ApiModel`. Domain models are `<name>.dart`.
- Every import in `lib/` is a `package:artistry360_stream/…` import, so you can see where a file comes from at a glance.
- Every file starts with a heading comment: `// ─── Title Details View Model ───────`.

## Adding a screen (checklist)

1. **Domain:** add models or rules in `domain/` if needed, with tests in `test/domain/`.
2. **Data:** add a repository method to the abstract class, then implement it in `_remote` and `_local`. Add the API model if there's new JSON, and add a demo JSON entry.
3. **Config:** only a new repository needs a provider in `config/dependencies.dart`.
4. **View model:** add `ui/<screen>/view_models/<screen>_viewmodel.dart`.
5. **View:** add `ui/<screen>/widgets/<screen>_screen.dart`. Anything a second screen needs moves to `ui/core/ui/`.
6. **Route:** add it to `routing/routes.dart` and `routing/router.dart`.
7. **Backend doc:** add the screen to `04-backend-readiness.md`.
8. **Check:** `flutter analyze && flutter test`.

## Don'ts

- **Don't call a repository from a widget.** Go through a view model.
- **Don't import `_remote` or `_local` anywhere but `config/`.**
- **Don't let one repository import another.** Combine them in a use case or a view model.
- **Don't import one screen's folder from another.** Move the shared piece to `ui/core/`.
- **Don't put secrets in the app, or take payment any way but the stores' billing.** The server confirms every purchase and decides access.
