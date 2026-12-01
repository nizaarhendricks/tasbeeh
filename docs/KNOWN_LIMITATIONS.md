# Known limitations

| Limitation | Impact | Plan |
|---|---|---|
| Placeholder screens for unbuilt modules | Development only | Replaced phase by phase; removed by Phase 8 |
| Arabic rendering unreliable on Garmin fonts; simulator cannot show it | Arabic may not display | Pre-rendered bitmaps for presets, transliteration fallback; physical test (Phase 5) |
| Storage limit documentation conflicts | Retention capacity uncertain | Designed to 8 KB per value / 128 KB total; D4 two-tier retention |
| Vibration duty cycle may be ignored by hardware | Patterns may differ only by rhythm | Rhythm-based patterns; physical test (Phase 4) |
| LIGHT button not available to apps | Four buttons plus hold-UP | Documented input model |
| Home caption and menus use transliteration | Arabic images do not fit the narrow bottom of the round screen or native menus | By design (D12) |
| Arabic images drawn for 260-pixel screens | May look small or large on other screens | Per-resolution images in Phase 9 |
| Custom Dhikr need phone settings | Garmin Connect app settings work for store-installed apps; a sideloaded build can only be tested with the simulator's settings editor | Verify after store release |
| Religious content not yet reviewed | Required before release | docs/RELIGIOUS_CONTENT.md |
| Only the default 33/33/33 sequence | Alternative sequences (spec: optional) not offered | Future |
| One dome icon size | Drawn at 28x26 on every device | Per-resolution icons in Phase 9 |
| No haptics yet | Counting is silent | Phase 4 |
| Quick Count always starts with no target | Last-used target not remembered | Revisit in Phase 8 |
| Vibration strength may be ignored by the hardware | Patterns rely on rhythm | Confirm on the watch (P4-P2) |
| No sound feedback | Spec default is sound off | Not planned for v1 |
| Session duration since the last count is lost if the app crashes | Duration slightly under-reported after a crash; counts unaffected | Accepted |
| Test helpers compile into debug builds | Small code size cost in development only | Release build excludes `tests/` (Phase 10) |
| Unknown future schema version is only logged | Only relevant if an older build reads newer data | Migration handling with first schema change |
| Claude cannot run the SDK | All builds and tests run on your machine | Per-phase build and test handoff |
