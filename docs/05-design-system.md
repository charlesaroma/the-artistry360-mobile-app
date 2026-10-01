# 05 — Design System

**Rule:** the app looks and feels like stream.theartistry360.com: Artistry orange on warm black, Quicksand, cinematic depth. Every colour, size and duration comes from `lib/ui/core/themes/`; screens never type raw values. General Flutter design guidance lives in the `flutter-mobile-design` skill; this doc is the Artistry360 specifics.

## Tokens (`ui/core/themes/tokens.dart`, one-for-one with the web's `src/index.css`)

| Group | Values |
|---|---|
| Brand orange | 50 `#FFF6EC` · 100 `#FFE9D1` · 200 `#FFCF9F` · 300 `#FFB266` · 400 `#FF9E44` · **500 `#F67D12` (brand)** · 600 `#D96A0A` · 700 `#B3540B` · 800 `#8F4310` · 900 `#743811` · 950 `#3F1A04` |
| Surfaces (warm black) | primary `#000000` · secondary `#0B0A09` · elevated `#131110` · card `#1C1A17` |
| Text | primary `#FAF7F2` · secondary `#B8B0A6` · muted `#8A8279` · disabled `#4A443E` |
| Borders | default `#2A2622` · subtle `#34302B` · hover `#6B635A` |
| Semantic | success `#22C55E` · danger `#EF4444` · warning `#EAB308` · info `#3B82F6` · gold `#F5B83D` · WhatsApp `#25D366` |
| Age ratings | G success · PG info · 13+ gold · 16+ brand · 18+ danger |
| Radii | pill 999 · card 16 · stage 24 · tile 12 |
| Spacing | 4-point steps: 4, 8, 12, 16, 20, 24, 32, 40, 48 |
| Durations | fast 150 ms · base 250 ms · slow 400 ms · cinematic 700 ms · hero 1400 ms |
| Curves | `cinema` cubic(.7, 0, .2, 1) for page moves · `outSoft` cubic(.22, 1, .36, 1) for entrances |

## Type (`ui/core/themes/typography.dart`)

Quicksand, bundled in `assets/fonts/` (SIL Open Font Licence), weights 400–700.

| Style | Size / weight | Use |
|---|---|---|
| display | 40 / 700, tight | Hero title |
| title | 30 / 700 | Screen titles, title page |
| heading | 22 / 700 | Section and row headings |
| subheading | 18 / 700 | Card titles |
| lead | 17 / 400, 1.6 | Synopsis on the stage |
| body | 16 / 400, 1.6 | Text |
| small | 14 / 500 | Secondary text |
| caption | 12 / 600 | Meta lines, badges |
| eyebrow | 12 / 700, uppercase, tracking 2.2, brand | "FEATURED", section labels |

## Components (`ui/core/ui/`)

| Component | What |
|---|---|
| `AppButton` | Pill, min height 48. `primary` (brand, black text), `light` (`#FAF7F2`, black text: Play), `glass` (molten glass), `icon` (48 round glass) |
| `GlassPanel` | Molten glass: blur 22, white 10% → 3% gradient, top highlight, a slowly turning orange-gold rim |
| `EmberPress` | Press feedback: scale to .985, sink 1 dp, an orange bloom from the touch point |
| `AppChip` | Small pill label or removable filter chip |
| `AgeBadge` | Bordered rating tag in its colour |
| `MetaLine` | "94% liked it" (green) · type · year · length or seasons · `AgeBadge` |
| `PosterCard` | 2:3 art, radius 16, bookmark top-left, year bottom-right, `#rank`, progress bar; title and genre below |
| `ContentRow` | `SectionHeader` (+ "See all ›") and a horizontal list with snap and edge fade |
| `OrbitMark` | The Orbit A logo painted from the web's paths; modes: draw (splash), spin (loading), press (player sting) |
| `FilmGrain` | Animated noise at 7% over stages |
| `Skeleton` | Shimmer placeholder in the shape of what's loading |
| `EmptyState`, `ErrorView` | The empty and offline/error states (docs/04) |
| `BottomSheetFrame` | Glass sheet with a grab handle (filters, seasons, player settings) |
| `AuthBackdrop` | A dimmed cinema still behind a glass card (sign-in screens) |

## Effects: web → Flutter

| Web | Flutter |
|---|---|
| Molten glass | `ClipRRect` + `BackdropFilter(ImageFilter.blur(22))` + gradient + a rim painted with a rotating `SweepGradient` (12 s a turn) |
| Ember (press) | `AnimatedScale(.985)` + a radial orange glow that fades out over 720 ms |
| Ken Burns | The backdrop scales 1.04 → 1.14 over 26 s, alternating |
| Hero focus pull | The incoming slide goes from blur 18 + scale 1.12 + dark to sharp in 1400 ms; the title wipes up from a mask; the copy staggers by 90 ms |
| Film grain | A small noise texture, re-offset in 5 steps every 900 ms, 7% opacity |
| Iris page transition | A circular reveal from the tap point on the way into the title page (620 ms, `cinema`) |
| Orbit A draw-in | Ring draws (1 s), A rises (0.7 s), play and dot pop, orbit spins (1.2 s): 2.8 s |
| Sound bars (eq) | Three 2 dp bars pulsing 2–6 dp, 900 ms, 150 ms apart |

**Reduced motion** (`MediaQuery.disableAnimationsOf`) turns off Ken Burns, grain, the rotating rim, hero auto-advance and the iris. Changes become simple fades.

## Layout

- Screen side padding 20; section gap 32; row item width 130 (phones) to 180 (tablets).
- The hero is 4:5 on phones and 16:9 on tablets and in landscape.
- Bottom tabs float on glass above content; content has bottom padding so nothing hides behind them.

## Layout: phones and tablets (`ui/core/themes/layout.dart`)

| Rule | Phones | Tablets (shorter side ≥ 600) |
|---|---|---|
| Orientation (`utils/orientation.dart`) | Portrait; the player turns landscape | Any, as iPad and Android tablet users expect |
| Reading screens (Account, legal, Plans, title sections, comments) | Screen margin (20) | `readableInsets`: 680 wide, centred |
| Text over artwork (Home hero, title stage) | Full width | At most 600 to 680, left-aligned |
| Bottom sheets | Full width | 680, centred |
| Tab bar | Full width, floating | 520, centred |
| Posters in rows (`posterWidth`) | 132 | 164 (≥ 700 wide), 184 (≥ 1000) |
| Poster grids | Columns of about 150 | Columns of about 176 |

`test/ui/screen_tour_test.dart` opens every screen on a 390 pt phone, an iPhone SE, 200% text, and 11" and 13" iPads (portrait and landscape), and fails on any overflow.
