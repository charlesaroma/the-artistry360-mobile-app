# 02 — Clean Architecture

**Rule:** dependencies point inward. `presentation → application → domain ← data`. The domain is plain Dart and knows nothing about Flutter, HTTP, storage or Riverpod. `test/architecture_test.dart` fails the build when a file breaks this.

## Why

- **The API isn't live yet.** Swapping demo data for HTTP must touch one file (`app/di.dart`), not the screens.
- **Business rules in one place.** "Can this member watch this title?" is one tested function, not a condition copied into three widgets.
- **Testable at every layer.** The domain needs no Flutter; application logic runs with fake repositories; screens run against fake providers.
- **Handover.** The next developer finds everything where the name says it is (MOU 7: handover).

## The layers

```
┌───────────────────────────────────────────────┐
│ presentation   screens, widgets               │  Flutter. Reads providers, renders AsyncValue.
├───────────────────────────────────────────────┤
│ application    Riverpod providers, notifiers  │  State and orchestration. Calls domain ports.
├───────────────────────────────────────────────┤
│ domain         entities, ports, rules         │  Pure Dart. The heart; depends on nothing.
└───────────────────────────────────────────────┘
        ▲ implements the ports
┌───────────────────────────────────────────────┐
│ data           DTOs, sources, repository impl │  JSON, dio, secure storage. Maps to entities.
└───────────────────────────────────────────────┘
```

| Layer | Contains | May import | Must not import |
|---|---|---|---|
| **domain** | Entities (`Film`, `Member`), repository interfaces ("ports"), business rules (`canWatch`), `Failure` | Other features' `domain/`, `core/errors` | Flutter, dio, Riverpod, JSON, storage, any `data/`, `application/`, `presentation/` |
| **data** | DTOs (`FilmDto` with `fromJson`/`toEntity`), sources (remote = HTTP, demo = seed), repository implementations | Its own `domain/`, `core/api`, `core/auth`, packages | `application/`, `presentation/` |
| **application** | Port providers (declared, not built), Riverpod providers and notifiers that hold state | `domain/` (any feature), `core/` except `core/api` | `data/`, `presentation/`, `core/api` |
| **presentation** | Screens, widgets, UI-only state | `application/`, `domain/` entities, `core/widgets`, `app/theme` | `data/`, `core/api`, dio |
| **app** (composition root) | `di.dart` (binds ports to implementations), router, theme, `app.dart` | Everything | — |
| **core** | Cross-cutting: `api` (HTTP client, `ApiError`), `auth` (token store), `errors` (`Failure`), `env`, `cache`, `links`, `widgets` | Packages | Features |

Features talk to each other **only through `domain/`**: the catalogue's `canWatch` rule may use the auth feature's `Member`, but never its repository or its screens.

## Folders

```
lib/
├── main.dart                     ProviderScope(overrides: appOverrides())
├── app/
│   ├── di.dart                   the composition root: binds every port to demo or HTTP
│   ├── app.dart · router.dart · shell.dart · theme.dart · splash_screen.dart
├── core/
│   ├── api/                      ApiClient (dio), ApiError, AuthInterceptor      ← data layer only
│   ├── auth/                     TokenStore, SessionExpiry
│   ├── errors/failure.dart       Failure (sealed): offline, unauthorized, notFound, invalid, unknown
│   ├── env/ · cache/ · links.dart · widgets/
└── features/<feature>/
    ├── domain/                   film.dart · catalogue_repository.dart (abstract) · access_policy.dart
    ├── data/                     film_dto.dart · catalogue_remote_source.dart · catalogue_demo_source.dart · catalogue_repository_impl.dart
    ├── application/              catalogue_providers.dart (port provider + state providers)
    └── presentation/             home_screen.dart · title_screen.dart · poster_card.dart
```

## How a request flows

```
HomeScreen ── watches ──▶ titlesProvider ── calls ──▶ CatalogueRepository (port, domain)
                                                            ▲ bound in app/di.dart
                                         CatalogueRepositoryImpl (data)
                                            ├─ CatalogueRemoteSource ─▶ ApiClient ─▶ GET streaming/titles
                                            └─ maps FilmDto → Film, ApiError → Failure
```

## Ports and the composition root

A port provider is declared in `application/` and **throws until bound**:

```dart
@Riverpod(keepAlive: true)
CatalogueRepository catalogueRepository(Ref ref) =>
    throw UnimplementedError('Bound in app/di.dart');
```

`app/di.dart` binds it once, choosing demo or HTTP from `Env.useMocks`:

```dart
List<Override> appOverrides() => [
  catalogueRepositoryProvider.overrideWith((ref) => CatalogueRepositoryImpl(
        Env.useMocks ? CatalogueDemoSource() : CatalogueRemoteSource(ref.watch(apiClientProvider)))),
  // … one line per port
];
```

Tests bind the same ports to fakes with `overrideWithValue`. Nothing else changes.

## Errors

- The data layer catches `ApiError` (HTTP) and rethrows a domain **`Failure`**. Screens only ever see a `Failure`:

| Failure | When | Screen shows |
|---|---|---|
| `Offline` | No connection, timeout | "You're offline" + Try again (SRS E-09) |
| `Unauthorized` | Signed out or expired | Router sends to sign-in |
| `NotFound` | Unknown or unpublished title | "This title isn't available" |
| `Invalid` | Bad input (form errors by field) | The message beside the field |
| `Unknown` | Anything else | "Something went wrong" + Try again |

- Exceptions, not `Result` types: Riverpod's `AsyncValue` already captures them, so screens use `.when(data:, loading:, error:)`.

## Entities and DTOs

- **Entities** (domain) are immutable, pure Dart, and named for the business: `Film`, `Member`, `Subscription`, `Access`.
- **DTOs** (data) mirror the JSON exactly (`json_serializable`) and have `toEntity()`. When the API's shape changes, only the DTO changes.
- Once the API publishes its OpenAPI spec, DTOs are generated from it (`the_artistry360_2024/docs/17-api-server.md`, section 4).

## Use cases: only when there's logic

A use-case class per call (`GetTitlesUseCase` that just calls the repository) adds files without adding meaning, so:
- **Simple reads and writes:** the provider or notifier calls the port directly.
- **Business rules:** pure functions or small classes in `domain/`, e.g. `canWatch(film, member)`, and later the resume point, the next episode, and whether an episode is released. They're unit-tested with no mocks.
- **Multi-step flows** (sign in → fetch profile → register push token): one notifier method in `application/`.

## Testing per layer

| Layer | Test | Tools |
|---|---|---|
| domain | Rules and entities | Plain `test`, no Flutter |
| data | DTO mapping; repository maps errors to `Failure` | Fake source or a fake `ApiClient` |
| application | Providers and notifiers with fake ports | `ProviderContainer(overrides: …)` |
| presentation | Screens and flows | `testWidgets` with overridden ports |
| architecture | Layer import rules | `test/architecture_test.dart` scans `lib/` |

## Adding a feature (checklist)

1. `domain/`: the entity, the port (an abstract repository), any rules, plus tests for the rules.
2. `data/`: the DTO, the remote and demo sources, and the repository implementation (DTO → entity, `ApiError` → `Failure`).
3. `application/`: the port provider (throws until bound) and the state providers or notifiers.
4. `app/di.dart`: bind the port.
5. `presentation/`: the screens, and the route in `app/router.dart`.
6. `flutter analyze && flutter test` (the architecture test included).

## Don'ts

- A widget calling `ApiClient`, dio or a repository implementation.
- `fromJson` on an entity, or a DTO reaching a screen.
- `import 'package:flutter/…'` in `domain/`.
- Business rules inside `build()` methods.
- A feature importing another feature's `data/` or `presentation/`.
