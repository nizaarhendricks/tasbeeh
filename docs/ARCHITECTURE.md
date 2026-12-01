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

## Phase 2 files

| File | Purpose |
|---|---|
| `services/CountingService.mc` | All count operations, pause, targets, reset/end, durability, duration |
| `services/SessionRecoveryService.mc` | Restores, de-duplicates or quarantines the active session at start-up |
| `models/DhikrSession.mc` | Session model with per-day buckets; `DhikrSessionCodec` validates stored data |
| `models/TargetEditor.mc` | Digit-by-digit custom target entry (pure logic) |
| `storage/StorageBackend.mc` | Wraps `Application.Storage`; turns exceptions into `false` |
| `storage/StorageManager.mc` | Keys, schema check, active session, chunked completed records |
| `utils/Clock.mc` | Time and local date keys; replaced by `TestClock` in tests |
| `utils/Log.mc`, `ui/Res.mc` | Debug-only logging; resource string loading |
| `views/QuickCountView.mc`, `views/CustomTargetView.mc` | Counter and custom target screens |
| `delegates/QuickCountDelegate.mc`, `delegates/CounterMenuDelegates.mc` | Counter input, menus, reset confirmation, target editor input |
| `navigation/CounterMenus.mc` | Builds the counter menus (native Menu2) |
| `tests/TestDoubles.mc` | `MemoryStorageBackend`, `TestClock`, `CountingFixture`, `TestData` |

Services are created once in `TasbeehApp.onStart` and reached through `getApp()`. Views read state; delegates call service methods; only services write to storage.

## Phase 3 files

| File | Purpose |
|---|---|
| `services/SalahTasbeehService.mc` | 33/33/33 rules: stage derived from position, cross-stage undo, restart stage/session, completion |
| `ui/CounterRenderer.mc` | Shared drawing for counter screens: ring, header, pill, count, goal, chip, stage dots |
| `views/SalahTasbeehView.mc`, `views/CompletionView.mc` | Salah screen and completion screen |
| `delegates/SalahTasbeehDelegate.mc` | Salah input, Salah menu, restart confirmations, completion input |
| `delegates/SessionConflictDelegate.mc` | D3 prompt: resume the open session or save it and start the other |
| `tests/SalahTasbeehTests.mc` | Sequence, undo, restarts, recovery, completion record, codec |

The Salah stage is never stored: it is computed from the session position (0–32, 33–65, 66–98; 99 = complete), so stage and count cannot disagree. Navigator.openCounter is the single entry to either counter and applies D3.

## Phase 4 files

| File | Purpose |
|---|---|
| `platform/HapticPolicy.mc` | Pure decisions: events, patterns, profiles, count-result mapping, priority |
| `platform/HapticManager.mc` | Applies the policy with `Attention.vibrate`; the only vibration call in the app |
| `settings/SettingsService.mc` | Haptic profile and milestone interval, validated and persisted |
| `settings/SettingsMenus.mc` | Settings, choice and preview menus |
| `tests/HapticTests.mc` | Patterns, profiles, mapping, priority, failure handling, settings |

Delegates report each count result to HapticManager; services never vibrate.

## Phase 5 files

| File | Purpose |
|---|---|
| `models/Dhikr.mc` | Dhikr model; `DhikrCatalog` with the 7 built-in entries |
| `services/DhikrLibraryService.mc` | Entries, custom entries from phone settings, per-Dhikr targets |
| `settings/PropertyReader.mc` | Reads phone settings (`Application.Properties`); test substitute in tests |
| `utils/TextUtils.mc` | Trim, split and wrap text |
| `views/LibraryView.mc`, `delegates/LibraryDelegate.mc` | Library screen, buttons, per-Dhikr menu |
| `resources/drawables/arabic_*.png`, `arabic_ct_*.png`, `arabic_cd_*.png` | Arabic text images: library (size 30), counters (size 24) and counters when paused (dimmed); generated by `scripts/render_arabic.py` |
| `resources/settings/` | Phone settings definitions for custom Dhikr |
| `tests/LibraryTests.mc` | Library, targets, custom entries, Dhikr sessions |

`Navigator.openRequest(kind, dhikrId, replace)` is now the single entry to any counter; it applies D3 to both counter kind and Dhikr.

## Input model (fēnix 6 Pro)

| Button | Home | Counters (Phase 2+) |
|---|---|---|
| START | Open selected | Count (resume if paused) |
| UP | Previous entry | Undo |
| DOWN | Next entry | Count, same as START (D11) |
| Hold UP | Settings | Counter menu |
| BACK | Exit app | Leave; session kept for resuming |
| LIGHT | Not available to apps | — |

## Visual design reference

`docs/design/quick-count-reference.png` is the approved counter design (Phase 2). Implemented: dome icon (single-colour bitmap, no dithering), ruled gold title, count, "of N" goal line, status chip. Since Phase 5 the name pill is replaced by the Dhikr in Arabic, white on black (D12). heavier custom number font considered in Phase 8 if the system font proves too light on the watch.

## Rendering

- Layout is computed from `dc` dimensions at runtime (`LayoutMetrics`); positions are percentages.
- Text that could reach the bezel is fitted with `DrawingUtils.pickFittingFont` against the round-screen chord width.
- Colours use the 64-colour MIP palette to avoid dithering.
- Arc angles: Garmin's 0° is 3 o'clock, counter-clockwise; progress rings start at 12 o'clock and run clockwise.

Future features and nice-to-haves: see `docs/ROADMAP.md`.
