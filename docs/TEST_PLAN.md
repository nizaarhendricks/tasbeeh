# Test plan

Unit tests use `Toybox.Test` (`(:test)` functions in `tests/`), run in the simulator with `./scripts/build.sh test`. Device behaviour is tested in the simulator, then on the physical fēnix 6 Pro where marked.

## Phase 1

| ID | Test | Type |
|---|---|---|
| P1-U1..U8 | NumberUtils wrap/min/max, arc angles, chord widths, destination list | Unit (8 tests) |
| P1-S1 | App builds with zero errors for `fenix6pro` | Build |
| P1-S2 | App launches to Home in simulator; title, date and three entries visible | Simulator |
| P1-S3 | DOWN/UP move selection and wrap at both ends; scroll dot follows | Simulator |
| P1-S4 | START opens each of the 7 destinations; BACK returns to Home on the same entry | Simulator |
| P1-S5 | Hold UP (menu) opens Settings | Simulator |
| P1-S6 | BACK on Home exits the app | Simulator |
| P1-S7 | Startup log line printed in the console with correct device values | Simulator |
| P1-D1 | Home readable on the watch in daylight and with backlight | Physical (optional this phase) |

## Phase 2

Unit tests (33 new, 41 total) use `MemoryStorageBackend` and `TestClock` (`tests/TestDoubles.mc`), so they never touch the simulator's real storage.

| Area | Tests |
|---|---|
| Counter | Increment from 0; target reached exactly at 33 then continues; to 100; undo; undo at 0; pause blocks count and undo; resume; custom target validation; count limit |
| Sessions | Reset keeps counts as a record and keeps target; end saves exactly one record; empty session discarded; changing target starts a fresh count and records the previous one (D7); same target keeps count; failed target change keeps session |
| Persistence | Active saved on every count and undo; undo to 0 leaves nothing to recover; save failure reported then cleared; end-session failure keeps session |
| Recovery | Exact count, target and pause restored after a crash; finalised session not duplicated; unreadable value quarantined |
| Dates | Midnight splits buckets; undo takes the latest day first |
| Duration | Only visible, running time counted |
| Storage | 16-record chunks; unreadable chunk never overwritten; schema initialised and unknown version rejected |
| Model | Codec round trip; count derived from buckets; malformed values rejected; target editor digits, clamping, zero rejected |
| Helpers | Thousands formatting; date keys |

Manual simulator checks:

| ID | Check |
|---|---|
| P2-M1 | Quick Count opens with dome, ruled title, 0, "NO TARGET", track-only ring |
| P2-M2 | START counts; UP undoes; count never goes below 0 |
| P2-M3 | Target 33: ring fills; chip "N REMAINING"; at 33 chip "TARGET REACHED"; 34 "+1 BEYOND"; new target restarts at 0 (D7) |
| P2-M4 | Custom target: enter 00250, confirm; shows "of 250" |
| P2-M5 | Pause: title PAUSED, dimmed; START resumes |
| P2-M6 | Reset: confirmation; count 0, target kept |
| P2-M7 | BACK with count 18: Home shows "Quick Count: 18"; reopening resumes at 18 |
| P2-M8 | Kill the app at 18 (simulator: File → Kill app / stop), relaunch: Home shows 18, resumes at 18 |
| P2-M9 | End session: returns Home; no resume caption |
| P2-M10 | Open and leave without counting: no resume caption |

Later phases add the full matrices from the instructions (counter, Salah, statistics, goals, persistence, device).
