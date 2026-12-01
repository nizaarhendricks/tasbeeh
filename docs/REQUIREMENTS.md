# Requirements

Sources: *Garmin Tasbeeh & Dhikr Full Specification* (PDF, v1.0, 30 Nov 2026) and *Complete Development Instructions for Claude*. Where they differ, the instructions take precedence unless noted.

## Feature checklist

| Module | Phase | Status |
|---|---|---|
| Home and navigation | 1 | Complete (simulator verified) |
| Quick Count (increment, undo, pause, targets, reset, persistence, recovery) | 2 | Complete (simulator verified) |
| Salah Tasbeeh 33/33/33 | 3 | Complete (simulator verified) |
| Haptic system and settings | 4 | Complete (physically verified) |
| Dhikr Library | 5 | Complete (verified on watch; religious review pending) |
| Statistics and history | 6 | Not started |
| Goals and streaks | 7 | Not started |
| UI/UX refinement | 8 | Not started |
| Hardening and compatibility | 9 | Not started |
| Release | 10 | Not started |

## Approved decisions (Phase 0)

- **D1 — Restart/reset vs statistics:** Undo removes a count from statistics. Restart stage, restart session and counter reset change position only; repetitions already recited stay in statistics.
- **D2 — Midnight:** Each count belongs to the local date on which it was pressed. Sessions store per-day buckets; undo always reverses the most recent bucket.
- **D3 — One active session:** Only one session is active at a time. Opening another counter prompts *Resume* or *Save & start new*.
- **D4 — Retention:** Full session records for 60 days, then compacted into daily aggregates kept at least 24 months (one storage key per month). Aggregates are authoritative for compacted periods. History shows sessions for 60 days, summaries beyond.
- **D5 — Durability:** The active-session record (small, separate key) is written on every accepted count, so a crash cannot lose a count. Battery impact measured in Phase 9.
- **D6 — Custom Dhikr (v1):** A named counter with a target, configured through Garmin Connect app settings, with on-watch fallback names. Core use stays fully offline.

- **D7 — Changing the target (added during Phase 2 testing):** Choosing a different target starts a fresh count at 0. The counts so far are saved first as a completed record (D1), so they still appear in statistics. Choosing the current target again changes nothing.

- **D9 — Stage change on screen (Phase 3 testing):** No "stage complete" message. A finished stage is shown by the pill switching to the next phrase and the stage dot filling in; Phase 4 adds the stage vibration. This meets the specification's "subtle visual state".

- **D10 — Haptic controls (Phase 4):** The four profiles replace the PDF's separate on/off switches (count, milestone, completion, goal); Silent is the master off. Event table: "33 completed" and "phrase transition" are one event (STAGE_COMPLETE), Quick Count's target uses the same long pulse; "goal reached" arrives with goals in Phase 7. Intensity is not offered because the hardware may ignore it.

- **D11 — DOWN also counts (Phase 4 testing):** On both counters DOWN counts exactly like START, so daily presses can be shared between two buttons and spread wear. Button-only watches receive DOWN as "next page", which counts; on touchscreen watches only the physical DOWN key counts, so swipes never do (fixed in 0.5.0 after DOWN did not count). The statistics shortcut planned for DOWN moves to the counter menu (Phase 6).

- **D12 — Dhikr text (Phase 5 testing):** Setting "Dhikr text": **Arabic only** (default) or **Arabic + transliteration**. Counters keep the reference layout (dome, gold title "SALAH TASBEEH" / "QUICK COUNT", count, goal, chip); in place of the name pill they show the Dhikr **in Arabic, white on black, like the library** (approved by the developer). A built-in Dhikr counted from the library is titled "DHIKR LIBRARY"; free Quick Count keeps "QUICK COUNT". Arabic + transliteration adds a small grey transliteration line under the Arabic, and the count uses one font size smaller to keep its spacing. The library shows the Arabic alone (Arabic only) or with transliteration and meaning. Custom Dhikr (no Arabic), the Home caption and menus always use the transliteration.

- **D13 — Continue on Home (Phase 5):** While a session has counts, Home shows a "Continue" entry first and selects it, so opening the app and pressing START resumes exactly where you were. The two caption lines (name, progress) show only while Continue is selected. When the session ends, Home returns to the approved list. Opening straight into a session is not the default (possible Phase 8 setting).

## Corrections to the PDF specification

- **Undo across stages (§4.1):** Undoing at 0/33 immediately after a transition (i.e. undoing the 33rd count) returns to the previous stage at 32/33.
- **Button mapping (§9.3):** LIGHT is not available to apps; MENU is a long press of UP.
- **Phases:** The 11-phase plan (0–10) in the instructions replaces the PDF's 8 phases.
- **Salah goal default:** 1 session (instructions), not 5.
- **Haptic events:** In Salah mode "33 completed" and "stage completed" are one event (STAGE_COMPLETE); Quick Count uses TARGET_REACHED.
- **Monthly statistics:** Union of both documents; weeks crossing a month boundary are clipped to the month.

## Religious content

All Arabic text, transliterations and meanings must be checked against reliable references by a qualified reviewer before release. No reward claims or hadith attributions are added.
