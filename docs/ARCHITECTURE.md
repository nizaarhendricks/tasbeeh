# Architecture

## Layers

| Layer | Folder | Responsibility | Rule |
|---|---|---|---|
| App entry | `source/TasbeehApp.mc` | Lifecycle, initial view | No business logic |
| Views | `source/views/` | Drawing only | Never change counts or stored data |
| Delegates | `source/delegates/` | Map input to service or navigation calls | No business logic |
| Navigation | `source/navigation/` | Opening screens | The only place views are constructed and pushed |
| Domain services | `source/services/` (Phase 2+) | Counting, Salah sequence, statistics, goals, streaks | All count changes go through CountingService |
| Storage | `source/storage/` (Phase 2+) | Persistence, schema version, migration, validation | Session records authoritative; aggregates rebuildable |
| Platform | `source/platform/` | Device capabilities, haptics (Phase 4) | Only layer that queries hardware features |
| UI kit | `source/ui/` | Theme, layout metrics, shared drawing | No hardcoded screen sizes |
| Utilities | `source/utils/` | Pure helpers | Unit-tested |

## Phase 1 files

| File | Purpose |
|---|---|
| `TasbeehApp.mc` | AppBase; creates Home; debug-only startup device log |
| `views/HomeView.mc` | Header (title, date) and destination carousel |
| `views/ModulePendingView.mc` | Scaffolding for unbuilt modules (removed by Phase 8) |
| `delegates/HomeDelegate.mc` | UP/DOWN select, START open, hold-UP settings |
| `delegates/ModulePendingDelegate.mc` | BACK returns (scaffolding) |
| `navigation/Navigator.mc` | Destinations, titles, planned phases, `open()` |
| `platform/DeviceCapabilities.mc` | Screen, touch, vibration, AMOLED, API version |
| `ui/Theme.mc` | Palette (MIP-safe) and font roles |
| `ui/LayoutMetrics.mc` | Runtime geometry, percentage layout, round-bezel chords |
| `ui/DrawingUtils.mc` | Progress ring, scroll dots, font fitting, geometry |
| `utils/NumberUtils.mc`, `DateUtils.mc`, `Constants.mc` | Helpers |

## Input model (fēnix 6 Pro)

| Button | Home | Counters (Phase 2+) |
|---|---|---|
| START | Open selected | Increment |
| UP | Previous entry | Undo |
| DOWN | Next entry | Context / stats |
| Hold UP | Settings | Menu |
| BACK | Exit app | Pause / save and exit |
| LIGHT | Not available to apps | — |

## Rendering

- Layout is computed from `dc` dimensions at runtime (`LayoutMetrics`); positions are percentages.
- Text that could reach the bezel is fitted with `DrawingUtils.pickFittingFont` against the round-screen chord width.
- Colours use the 64-colour MIP palette to avoid dithering.
- Arc angles: Garmin's 0° is 3 o'clock, counter-clockwise; progress rings start at 12 o'clock and run clockwise.
