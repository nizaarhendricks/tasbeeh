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

## Phase 3

Unit tests (20 new, 61 total) in `tests/SalahTasbeehTests.mc`: start state; first 33 → Alhamdulillah; second 33 → Allahu Akbar; full 99 saves exactly one completion record (phrases 33/33/33, duration); undo at 33 returns to 32/33; undo within a stage; undo at start; pause/resume; restart stage keeps recitations; restart session records progress; recovery restores exact stage and pause; recovery after restart stage; completion save failure retries without adding a count; midnight split across stages; Salah target fixed at 99; empty other-kind session discarded; active other-kind session never replaced; codec validates phrases and position; 0.2.0 Quick Count data still loads; duration formatting.

Manual simulator checks:

| ID | Check |
|---|---|
| P3-M1 | Open Salah Tasbeeh: pill SUBHANALLAH, 0, "of 33", "33 REMAINING", first stage dot white |
| P3-M2 | At 33: pill ALHAMDULILLAH, 0, chip "33 REMAINING", first dot filled (D9) |
| P3-M3 | UP right after the transition: back to SUBHANALLAH 32 |
| P3-M4 | Restart stage (confirm): stage count to 0, same phrase |
| P3-M5 | Pause: PAUSED, dimmed, pill outline grey |
| P3-M6 | Count to 99: completion screen "TASBEEH COMPLETE", 99, time; START starts a new one; BACK goes Home |
| P3-M7 | BACK mid-sequence: Home shows "Salah Tasbeeh: 45/99"; reopening resumes |
| P3-M8 | Close the simulator mid-stage, reopen: same phrase and count |
| P3-M9 | With Quick Count at 18, open Salah Tasbeeh: "In progress" menu; Resume returns to Quick Count; "Save, start new" opens Salah |
| P3-M10 | Quick Count still looks and behaves as in Phase 2 (shared renderer) |

## Phase 4

Unit tests (13 new, 74 total) in `tests/HapticTests.mc`: pattern limits (1–8 steps, duty 0–100, starts and ends on a pulse); every event has a distinct rhythm; Tasbeeh complete is longest and highest priority; profile matrix; count/undo result mapping incl. milestones; completion not cut off by counts; completion interrupts a count; Silent and the watch setting respected, preview ignores profile; vibration failure never interrupts counting; counting works with vibration off; settings defaults and persistence; invalid settings rejected; settings save failure reported.

Simulator checks:

| ID | Check |
|---|---|
| P4-S1 | Settings opens from Home (Settings entry and hold UP): Vibration "Full", Milestones "Every 10", Preview, About "Version 0.4.0" |
| P4-S2 | Change Vibration to Subtle and Milestones to Every 33; sub-labels update; still set after closing and reopening the simulator |
| P4-S3 | Counting, Salah and undo behave exactly as before |

Physical fēnix 6 Pro checks (the simulator cannot vibrate):

| ID | Check |
|---|---|
| P4-P1 | App installs and opens on the watch |
| P4-P2 | Preview vibration: each of the 7 patterns can be felt and told apart |
| P4-P3 | Quick Count, Full: tick per count, double tick at 10, 20…; long pulse at target |
| P4-P4 | Salah, Full: long pulse at 33 and 66; long-short-long at 99 |
| P4-P5 | Undo gives a faint double tick; UP at 0 gives the error buzz |
| P4-P6 | Silent: no vibration at all; Subtle: only stage/target/complete |
| P4-P7 | Watch vibration turned off in system settings: app does not vibrate; counting unaffected |
| P4-P8 | Fast counting (several presses per second) feels clean, no backlog of vibrations |
| P4-P9 | DOWN counts like START on Quick Count and Salah (same vibration); DOWN still scrolls on Home and changes digits in the target editor |

## Phase 5

Unit tests (12 new, 86 total; Dhikr text setting in `HapticTests.mc`) in `tests/LibraryTests.mc`: seven presets with ids, default targets, names, meanings and Arabic; target override persists and resets; invalid targets and unknown ids rejected; target save failure reported; custom entries from phone settings (trimmed, empty skipped, long names cut, invalid target defaulted); reload picks up changed settings; Quick Count with a Dhikr uses its target and never replaces an open session; differsFrom by kind and Dhikr; Dhikr id survives recovery; trim; word splitting.

Simulator checks:

| ID | Check |
|---|---|
| P5-S1 | Library opens: dome, title, Arabic image, transliteration, meaning, "TARGET 33", position dots; UP/DOWN through all 7 |
| P5-S2 | START on Astaghfirullah: Quick Count with the Arabic in the pill, "of 100"; same for Allahumma salli ala Muhammad without clipping |
| P5-S3 | BACK to Home: caption "Astaghfirullah: N"; Quick Count entry resumes it |
| P5-S4 | With Astaghfirullah counts, START another Dhikr: "In progress" menu; "Save, start new" opens the new Dhikr |
| P5-S5 | Hold UP in library → Target → 300: chip "TARGET 300"; "Use default target" appears and restores 100 |
| P5-S9 | With a session open: Home opens on "Continue" with the name and progress below; START resumes it (Quick Count, library Dhikr, Salah). Scrolling to other entries hides the two lines. After End session, Continue disappears and Home looks as before |
| P5-S8 | DOWN counts like START on Quick Count, library Dhikr and Salah Tasbeeh (simulator and watch) |
| P5-S7 | Settings → Dhikr text: default "Arabic only". Library shows Arabic alone; Quick Count and Salah show dome, "QUICK COUNT"/"SALAH TASBEEH" and the Arabic in the green pill; count clear of "of 33". Switch to "Arabic + transliteration": the title shows the transliteration; library adds transliteration and meaning |
| P5-S6 | Simulator settings editor: custom1Name "Ya Latif", target 129 → entry appears at the end, "Custom (phone settings)" |

Physical checks:

| ID | Check |
|---|---|
| P5-P1 | Arabic of all 7 entries is clear and the vowel marks are legible on the watch |
| P5-P2 | Long names ("Allahumma salli ala Muhammad") fit without clipping |

Later phases add the full matrices from the instructions (counter, Salah, statistics, goals, persistence, device).
