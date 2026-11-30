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

Later phases add the full matrices from the instructions (counter, Salah, statistics, goals, persistence, device).
