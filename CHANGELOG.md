# Changelog

## 0.5.0 — unreleased (Phase 5: Dhikr Library)
- Dhikr Library with 7 built-in entries: Arabic (pre-rendered with correct shaping), transliteration, meaning and suggested target. Sources in docs/RELIGIOUS_CONTENT.md.
- START counts the shown Dhikr in Quick Count with its name in the pill; hold UP for start, target and default target.
- Each Dhikr keeps its own target; changes persist.
- Up to three custom Dhikr from phone settings (D6), name and target.
- Choosing a different Dhikr while one has counts uses the D3 prompt; Home caption shows the Dhikr name.
- Target menus and custom target editor shared between counter and library.
- 11 new unit tests (85 total).
- Fix: DOWN now counts on button-only watches (the system delivers it as "next page"; the 0.4.0 handler never ran).
- Library: meanings wrap less and no longer touch the target chip; Dhikr menu has a short title.
- Setting "Dhikr text": Arabic only (default) or Arabic + transliteration (D12). Counters keep the dome and gold title; the name pill is replaced by the Dhikr in Arabic, white on black like the library (dimmed set when paused); the transliteration appears as a small grey line under it when chosen. A Dhikr started from the library is titled "DHIKR LIBRARY".
- Home: "Continue" entry, first and selected while a session is open (D13).
- Home shows an open session on two lines: the full Dhikr name, then its progress ("4 of 100", "45 of 99", "Paused: 18").

## 0.4.0 — unreleased (Phase 4: Haptics)
- HapticManager: the only code that vibrates. Respects the profile and the watch's own vibration setting; completion patterns are never cut off by counts; a vibration failure never affects counting.
- Patterns differ by rhythm: count tick, milestone double tick, stage/target long pulse, Tasbeeh complete long-short-long, undo faint double, error fast triple, resumed soft pulse.
- Profiles: Silent, Subtle (completions), Balanced (each count and completions), Full (also milestones, default). Milestones: off, every 10 (default), 33 or 100.
- Settings screen replaces the placeholder: Vibration, Milestones, Preview vibration, About. Settings persist.
- 13 new unit tests (74 total).
- DOWN also counts on both counters (D11), as the DOWN key so swipes never count.
- docs/ROADMAP.md: future features, plus tap-to-count and ring clicker as nice-to-haves.

## 0.3.0 — unreleased (Phase 3: Salah Tasbeeh)
- Guided Salah Tasbeeh: SubhanAllah, Alhamdulillah, Allahu Akbar, 33 each, advancing automatically at 33 and 66.
- Undo crosses back into the previous phrase (0/33 → previous phrase 32/33).
- Menu: pause/resume, restart stage, restart Tasbeeh (both confirmed), end session.
- Completion at 99 saves exactly one record and shows a completion screen with duration; START repeats, BACK returns Home.
- One active session (D3): opening the other counter offers "Resume" or "Save, start new".
- Sessions now track position separately from recitations, plus per-phrase tallies; Quick Count sessions saved by 0.2.0 load unchanged.
- Shared CounterRenderer for all counter screens; Dhikr name pill introduced (Salah phrases).
- 20 new unit tests (61 total).
- Fix: chip text no longer overflows (icon dropped when space is short); pill dims fully when paused.
- No "stage complete" chip (D9): the phrase pill and stage dot show the change.

## 0.2.0 — unreleased (Phase 2: Quick Count)
- Quick Count screen: large count, progress ring, target lines, paused state, "Not saved" warning.
- Buttons: START count (or resume), UP undo, hold UP menu, BACK leave (session kept). DOWN reserved for Phase 6.
- Counter menu: pause/resume, target (none, 33, 100, 300, 500, 1,000, custom 1–99,999), reset with confirmation, end session.
- CountingService: single active session (D3), per-day buckets (D2), undo, pause, limits, duration of visible running time.
- Persistence: active session saved on every count (D5); completed sessions in monthly chunks of 16; schema version 1.
- Recovery: interrupted session restored exactly; finalised-but-not-cleared sessions de-duplicated; unreadable data quarantined.
- Changing the target starts a fresh count; previous counts saved to history (D7).
- Counter redesigned to the approved reference (docs/design/quick-count-reference.png): gold dome icon, ruled gold title, "of 33" goal line, status chip (N REMAINING / TARGET REACHED / +N BEYOND / NOT SAVED). Dhikr name pill follows in Phase 5.
- Home shows "Quick Count: N" / "Paused: N" when a session can be resumed.
- 33 new unit tests (41 total) with in-memory storage and a controllable clock.

## 0.1.0 — unreleased (Phase 1: foundation)
- Project created for fēnix 6 Pro, Connect IQ SDK 9.3.0, min API 3.2.0.
- Home screen with destination carousel, date header and scroll indicator.
- Central Navigator, design-system Theme, runtime LayoutMetrics, DrawingUtils (progress ring, scroll dots, font fitting).
- DeviceCapabilities with debug startup log.
- Development placeholder screens for modules delivered in later phases.
- Home: one consistent font for the selected entry; smaller neighbour entries for clearer hierarchy.
- First unit tests (8) for navigation and drawing helpers.
