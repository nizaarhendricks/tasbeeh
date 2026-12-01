# Test results

Each entry records SDK version, device/firmware, build and observed result. Only results actually observed are recorded here.

## Phase 1 — 1 December 2026 — PASSED

Environment: Connect IQ SDK 9.3.0 (Linux), simulator `fenix6pro` (API 3.4.5), build 0.1.0 with fix1. Physical-device testing: not performed in this phase.

| ID | Test | Result | Notes |
|---|---|---|---|
| P1-U1..U8 | Unit tests | PASS (8/8) | passed=8, failed=0, errors=0 |
| P1-S1 | Build for fenix6pro | PASS | BUILD SUCCESSFUL, no warnings |
| P1-S2 | Home renders | PASS | Screenshots reviewed; title, date, carousel, dots |
| P1-S3 | UP/DOWN scroll and wrap | PASS | Settings ↔ Quick Count wrap confirmed |
| P1-S4 | START opens destination, BACK returns | PASS | Settings placeholder screenshot reviewed |
| P1-S5 | Hold UP opens Settings | PASS | Confirmed by developer |
| P1-S6 | BACK on Home exits | PASS | Confirmed by developer |
| P1-S7 | Startup device log | PASS | `260x260 round, touch=false, vibration=true (system on), amoled=false, API 3.4.5` |
| P1-D1 | Physical readability | Not run | Deferred to first physical test session |

Fix applied during the phase: selected Home entry now uses one font for all labels (no size change while scrolling); neighbour entries use a smaller font.

Memory baseline (simulator status bar): ~14.6 kB used of ~1,375 kB.

## Phase 2 — 1 December 2026 — PASSED

Environment: Connect IQ SDK 9.3.0 (Linux), simulator `fenix6pro` (API 3.4.5), build 0.2.0 (fix3). Physical-device testing: not performed in this phase.

| ID | Test | Result | Notes |
|---|---|---|---|
| Build | fenix6pro | PASS | No warnings (one compile error fixed: typed local variable) |
| Unit | 41 tests | PASS (41/41) | 38/38 before D7; 41/41 after |
| P2-M1 | Opens with 0, NO TARGET, track ring | PASS | Screenshot |
| P2-M2 | Count and undo | PASS | |
| P2-M3 | Target 33: remaining, reached, beyond; new target restarts (D7) | PASS | Screenshots 32/33, 33, 34 |
| P2-M4 | Custom target editor | PASS | Screenshot; target 34 applied |
| P2-M5 | Pause dims screen, title PAUSED | PASS | Screenshot at 18 of 34 |
| P2-M6 | Reset confirmation | PASS | Native confirmation shown; target retention covered by unit test |
| P2-M7 | Home resume caption | PASS | "Quick Count: 34" / "Quick Count: 18" |
| P2-M8 | Recovery after closing the simulator | PASS | Resumed at 18 |
| P2-M9 | End session returns Home, no caption | PASS | Screenshot |
| P2-M10 | Leave without counting | PASS (by design + unit test) | testEmptySessionIsDiscardedNotRecorded |

Changes made during the phase: D7 (new target restarts the count), counter redesign to the approved reference.
Observations for Phase 8: dome icon reads as a cloche at 28 px; reached chip close to ring edge; no-target track ring heavy.
