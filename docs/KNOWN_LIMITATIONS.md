# Known limitations

| Limitation | Impact | Plan |
|---|---|---|
| Placeholder screens for unbuilt modules | Development only | Replaced phase by phase; removed by Phase 8 |
| Arabic rendering unreliable on Garmin fonts; simulator cannot show it | Arabic may not display | Pre-rendered bitmaps for presets, transliteration fallback; physical test (Phase 5) |
| Storage limit documentation conflicts | Retention capacity uncertain | Designed to 8 KB per value / 128 KB total; D4 two-tier retention |
| Vibration duty cycle may be ignored by hardware | Patterns may differ only by rhythm | Rhythm-based patterns; physical test (Phase 4) |
| LIGHT button not available to apps | Four buttons plus hold-UP | Documented input model |
| Claude cannot run the SDK | All builds and tests run on your machine | Per-phase build and test handoff |
