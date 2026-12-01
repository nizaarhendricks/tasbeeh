# Device compatibility

Nothing is listed as supported until it has passed runtime testing.

## fēnix 6 Pro (`fenix6pro`) — primary target

| Property | Value | Source |
|---|---|---|
| Display | 260 × 260 round, MIP, 64 colours | Garmin compatible-devices list |
| Bits per pixel | 8 | SDK device file `compiler.json` |
| Connect IQ API | 3.4 (simulator reports 3.4.5) | Garmin list; runtime log |
| Watch-app memory | 1,310,720 bytes (1.25 MB) | SDK device file `compiler.json` |
| Glance memory | 32,768 bytes | SDK device file (no glance planned for v1) |
| Input | Buttons only; LIGHT unavailable; menu = hold UP | Garmin input model |
| Vibration | `Attention.vibrate`, max 8 `VibeProfile`s per call; patterns use at most 5; duty-cycle effect to be confirmed (P4-P2) | API docs; physical test in Phase 4 |
| Storage | Docs conflict: 32 KB per value vs 8 KB per value / 128 KB total. Designed to the stricter figures | API docs vs Core Topics |
| Arabic | Shown as pre-rendered images (correct shaping); legible on the physical watch (Phase 5) | Physical test |
| App memory used | ~14.6 kB at Phase 1 | Simulator status bar |
| Status | In development; runs on the physical watch since Phase 4; vibration confirmed | |

## Other devices

Assessed in Phase 9. Note: some siblings (e.g. fēnix 6 non-Pro, 6S) have 128 KB or less for apps and may be limited or unsupported.
