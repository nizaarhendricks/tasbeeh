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

## Phase 3 — 1 December 2026 — PASSED

Environment: Connect IQ SDK 9.3.0 (Linux), simulator `fenix6pro` (API 3.4.5), build 0.3.0 (fix2). Physical-device testing: not performed in this phase.

| ID | Test | Result | Notes |
|---|---|---|---|
| Build | fenix6pro | PASS | No warnings, first build |
| Unit | 61 tests | PASS (61/61) | 20 new Salah tests; all Phase 1–2 tests still pass |
| P3-M1 | Start screen | PASS | Screenshot |
| P3-M2 | Transition to Alhamdulillah | PASS | Stage-complete chip removed (D9); chip overflow fixed generally |
| P3-M3 | Undo across stage | PASS | Back to SubhanAllah 32 |
| P3-M4 | Restart stage | PASS | |
| P3-M5 | Pause | PASS after fix | Pill fill now dims too |
| P3-M6 | Completion at 99 | PASS | Time 2:57 shown |
| P3-M7 | Home caption | PASS | "Salah Tasbeeh: 48/99" |
| P3-M8 | Recovery after closing simulator | PASS | |
| P3-M9 | D3 prompt | PASS | "In progress" menu; "Save, start new" opens fresh Quick Count at 0 |
| P3-M10 | Quick Count unchanged | PASS | Counts normally with shared renderer |

Changes made during the phase: chip overflow fix, paused pill dims fully, stage-complete chip removed (D9).

## Phase 4 — 1 December 2026 — PASSED

Environment: Connect IQ SDK 9.3.0 (Linux), simulator `fenix6pro` (API 3.4.5) and **physical fēnix 6 Pro** (first device test). Build 0.4.0.

| ID | Test | Result | Notes |
|---|---|---|---|
| Build | fenix6pro | PASS | First build, no warnings |
| Unit | 74 tests | PASS (74/74) | 13 new haptic/settings tests |
| P4-P1 | Install and open on watch | PASS | First attempt failed: file removed by watch after unplugging before the copy finished. Fixed by ejecting and waiting; README updated |
| P4-P2..P8 | Vibration patterns, profiles, fast counting | PASS | Confirmed working on the watch by the developer; no tuning requested |
| P4-P9 | DOWN counts like START (D11) | FAIL (corrected record) | Recorded as PASS at Phase 4 close without being confirmed. Found failing in Phase 5: the system delivers DOWN as "next page", which the counter ignored. Fixed in 0.5.0; retest in Phase 5 |

Changes made during the phase: DOWN also counts (D11); install instructions require eject; roadmap created with tap-to-count and ring clicker as nice-to-haves.

## Phase 5 — 1 December 2026 — PASSED

Environment: Connect IQ SDK 9.3.0 (Linux), simulator `fenix6pro` (API 3.4.5) and physical fēnix 6 Pro. Build 0.5.0 (fix9).

| ID | Test | Result | Notes |
|---|---|---|---|
| Build | fenix6pro | PASS | No warnings |
| Unit | 86 tests | PASS (86/86) | 12 new; all earlier tests pass |
| P5-S1 | Library browsing, Arabic, meaning, target | PASS | Screenshots of all 7 entries |
| P5-S2 | Counting a library Dhikr | PASS | Title "DHIKR LIBRARY" (developer's choice) |
| P5-S3 | Home caption / Continue | PASS | Superseded by D13 "Continue" entry |
| P5-S4 | "Save, start new" between Dhikr | PASS | Confirmed by developer |
| P5-S5 | Per-Dhikr target and default | PASS | |
| P5-S6 | Custom Dhikr (simulator settings editor) | PASS | Confirmed by developer; phone settings need a store install |
| P5-S7 | Dhikr text setting, both modes | PASS | Screenshots: Arabic + transliteration on Salah and library |
| P5-S8 | DOWN counts like START | PASS | Fixed in this phase (Phase 4 record corrected) |
| P5-S9 | Continue entry | PASS | Screenshot |
| P5-P1 | Arabic legible on the watch | PASS | Confirmed by developer |
| P5-P2 | Long names fit | PASS | |

Changes made during the phase: counter Arabic white on black replacing the pill (D12, developer's choices), Dhikr text setting (default Arabic only), "DHIKR LIBRARY" title, two-line resume caption then Continue entry (D13), DOWN fix, UI change rule agreed. Religious content: sources recorded; qualified review still required before release.
