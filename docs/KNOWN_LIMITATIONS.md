# Known limitations

| Limitation | Impact | Plan |
|---|---|---|
| Placeholder screens for unbuilt modules | Development only | Replaced phase by phase; removed by Phase 8 |
| Arabic rendering unreliable on Garmin fonts; simulator cannot show it | Arabic may not display | Pre-rendered bitmaps for presets, transliteration fallback; physical test (Phase 5) |
| Storage limit documentation conflicts | Retention capacity uncertain | Designed to 8 KB per value / 128 KB total; D4 two-tier retention |
| Vibration duty cycle may be ignored by hardware | Patterns may differ only by rhythm | Rhythm-based patterns; physical test (Phase 4) |
| LIGHT button not available to apps | Four buttons plus hold-UP | Documented input model |
| Dhikr name pill not shown on Quick Count | Quick Count has no Dhikr attached yet | Phase 5 (Library) |
| Salah phrases shown in transliteration only | Arabic needs verified text and rendering tests | Phase 5 (Library) |
| No vibration at stage changes or completion | Stage change is acknowledged visually only ("STAGE N COMPLETE") | Phase 4 (Haptics) |
| Only the default 33/33/33 sequence | Alternative sequences (spec: optional) not offered | Future |
| One dome icon size | Drawn at 28x26 on every device | Per-resolution icons in Phase 9 |
| DOWN does nothing on the counter | By design until the statistics shortcut exists | Phase 6 |
| No haptics yet | Counting is silent | Phase 4 |
| Quick Count always starts with no target | Last-used target not remembered | Settings, Phase 4 |
| Session duration since the last count is lost if the app crashes | Duration slightly under-reported after a crash; counts unaffected | Accepted |
| Test helpers compile into debug builds | Small code size cost in development only | Release build excludes `tests/` (Phase 10) |
| Unknown future schema version is only logged | Only relevant if an older build reads newer data | Migration handling with first schema change |
| Claude cannot run the SDK | All builds and tests run on your machine | Per-phase build and test handoff |
