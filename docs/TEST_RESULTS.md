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

## Phase 2 — pending

| ID | Result | Notes |
|---|---|---|
| Unit tests (38) | Pending | |
| Build | Pending | |
| P2-M1..M10 | Pending | |
