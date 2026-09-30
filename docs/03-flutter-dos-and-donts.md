# 03 — Flutter Do's and Don'ts

**Rule:** if a rule here and a deadline disagree, keep the rule and raise the deadline. Every rule has a one-line reason, so it can be argued with, not just obeyed.

## Code layout and comments

| Do | Why |
|---|---|
| Start every file with a heading: `// ─── Title Screen ─────────────` then `///` on the public class saying what it's for | Anyone can scan a folder and know each file in seconds (the websites use `/* Poster Card */`) |
| Mark sections of long widget trees: `// ── Hero ──`, `// ── Episodes ──` | Jump straight to the part of a screen you're changing |
| One public widget per file; helpers below it as private `_Widgets` | The file name tells you where a widget lives |
| Keep files to about 250 lines (**fails above 300**), `build()` to about 80 (**fails above 100**), a screen class to 150–200. `test/code_size_test.dart` enforces the hard limits | Short files are read, long ones are skimmed. If you scroll to find where a widget closes, it's too long |
| Over the limit? Extract sub-trees into widget classes (`_Row`, `PlayerLayers`), and move state and logic into a view model or a plain class (`PlaybackSession`) | A 500-line screen doing API calls, validation, state and layout is four things in one file |
| Name by meaning: `PosterCard`, `canWatch`, `titleProvider`; files in `snake_case` | The code reads like the product |
| Comment *why*, not *what* | `// Seeks on release: 20 seeks per drag froze playback` beats `// seek` |

**Don't:** leave commented-out code, `TODO`s without a name and reason, or `print` calls (use `debugPrint` in dev only).

## Architecture (docs/02-architecture.md)

| Do | Don't |
|---|---|
| Keep business rules in `domain/` as pure functions (`canWatch`, `resolveRow`) | Put `if (member.subscription…)` inside `build()` |
| Widgets read view models; view models call repositories; only `data/` calls the API | Call dio, `ApiClient` or a repository from a widget |
| Pick `_remote` or `_local` only in `config/dependencies.dart` | Import a `_remote` or `_local` repository anywhere else |
| Throw domain `Failure`s from repositories | Let `DioException` or `ApiError` reach a screen |
| Map JSON in API models (`TitleApiModel.toEntity()`) | Put `fromJson` on a domain model, or show an API model in a widget |

## Widgets

| Do | Why |
|---|---|
| `const` constructors and `const` widgets wherever possible | Flutter skips rebuilding them |
| Small widgets (private classes), not helper methods returning widgets | Each gets its own element and rebuilds alone |
| `Key`s on list items that can move (`ValueKey(film.id)`) | Scroll position and state follow the right item |
| Check `if (!mounted) return;` after every `await` in a `State` | Using a disposed `BuildContext` crashes |
| `SafeArea` on every screen edge that can hit a notch or home bar | Content stays visible and tappable |

**Don't:** use `setState` for data from the server (that's Riverpod's job), nest `Scaffold`s, or hard-code screen sizes (use `LayoutBuilder` or `MediaQuery.sizeOf`).

## Riverpod

| Do | Don't |
|---|---|
| `ref.watch` in `build`; `ref.read` in callbacks (`onPressed`) | `ref.read` in `build` (it won't update), or `ref.watch` in a callback |
| `ref.watch(provider.select((s) => s.x))` when a widget needs one field | Rebuild a whole screen for one changed flag |
| Family providers keyed by id: `titleProvider(id)` | One provider holding a map of everything |
| Member data providers watch `sessionProvider` | Keep a member's data after sign-out |
| `ref.invalidate` after a write; optimistic state in notifiers, with rollback | Patch lists by hand in several places |
| `AsyncValue.when(loading:, error:, data:)` for every async screen | Show a blank screen while loading, or crash on error |

## Performance

- Build long lists with `ListView.builder` or `GridView.builder`, never a `Column` of hundreds.
- Decode images at display size (`memCacheWidth` / `cacheWidth`), and cache them (`cached_network_image`).
- Put a `RepaintBoundary` around animations (hero, grain, player controls) so the rest of the screen doesn't repaint.
- Animate opacity with `FadeTransition` or `AnimatedOpacity`, not by rebuilding an `Opacity` every frame.
- Keep `build()` cheap: no sorting, parsing or formatting big lists; do it in a provider.
- Heavy work (large JSON, image processing) goes to an isolate (`compute`).
- Profile in **profile mode** on a real mid-range Android phone, not in debug on a simulator.

## Theming and design (docs/05-design-system.md)

- Colours, text styles, spacing, radii and durations come from `ui/core/themes/` (tokens, typography, theme). Never type a hex value, a font size or a magic padding in a feature.
- Reuse components (`AppButton`, `GlassPanel`, `PosterCard`) before writing a new one. A new one goes in `ui/core/ui/`.
- One primary action per screen.

## Accessibility

- Touch targets at least **48 × 48 dp**.
- Every icon-only button has a `tooltip` or `Semantics(label:)`.
- Text survives **200% text scale** (test with the device setting); no fixed-height text boxes.
- Contrast: body text 4.5:1 on its background.
- **Reduced motion:** check `MediaQuery.disableAnimationsOf(context)` and skip Ken Burns, grain, auto-rotating heroes and big transitions.
- Order focus and reading logically; group a card's parts with `MergeSemantics`.

## Platform

- Respect the Android back gesture and the iOS swipe-back (use `go_router` routes, not custom overlays, for pages).
- Lock orientation only in the player (landscape); everything else follows the device.
- Use the platform's expectations: Sign in with Apple on iOS, the system share sheet (`share_plus`), haptics sparingly.

## Security

- No secrets, keys or tokens in code or in `--dart-define` for release builds.
- Refresh tokens only in `flutter_secure_storage`; access tokens only in memory.
- `FLAG_SECURE` (Android) on the player; blur on iOS screen capture.
- Validate every link before opening it (`https` only); open web pages in the in-app browser.
- Never log personal data or tokens.

## Networking and data

- Every request has a timeout (the `ApiClient` sets them).
- Cancel what a closed screen started (auto-dispose providers do this).
- Every data screen has four states: **skeleton, empty, offline/error with Try again, data** (docs/04-backend-readiness.md).
- Demo data is the API's exact JSON, parsed by the same API models.

## Testing and git

- Before every commit: `flutter analyze && flutter test`. Both green, no exceptions.
- Test the domain rules with plain tests, remote repositories with `FakeApiClient`, local ones against the demo files, and screens with overridden repository providers. Shared fakes live in `testing/` (docs/02-architecture.md).
- Commit the generated `*.g.dart` files, so a fresh clone builds without running the generator.
- Small commits with a message that says why.
