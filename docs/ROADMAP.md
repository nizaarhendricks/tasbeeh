# Future roadmap

Features kept off the critical path until counting, persistence and haptics are proven (specification §16). Nothing here is committed to a release.

## From the specification

| Feature | Priority | Notes |
|---|---|---|
| 99 Names of Allah | High | Asma ul Husna with respectful progress tracking |
| Daily Adhkar | High | Morning and evening collections |
| Dhikr reminders | Medium | Optional, user-controlled |
| Ramadan mode | Medium | Ramadan goals and summaries |
| Multiple collections | Medium | Personal Dhikr collections |
| Watch face integration | Future | Today's count where the API allows |
| Mobile companion | Future | Optional analytics and settings |
| Data export | Future | Statistics and session history |
| Cloud backup | Future | Optional, with explicit consent |

## Optional: alternative Salah sequence

Sahih Muslim 596 gives SubhanAllah 33, Alhamdulillah 33, Allahu Akbar 34 (100 in total). Could be offered as a setting; the default remains 33/33/33 (Sahih Muslim 597). See docs/RELIGIOUS_CONTENT.md.

## Nice to have: alternative counting input (added during Phase 4)

Buttons stay the primary input because accuracy is the core promise. START and DOWN both count (D11) to spread button wear.

| Idea | How | Benefits | Risks and requirements | Earliest |
|---|---|---|---|---|
| Tap the watch | Accelerometer detects a deliberate tap on the case or glass (high-rate sensor data, `Sensor` permission) | No button wear; quiet and discreet | False or missed counts from walking or bumps; extra battery use. Opt-in, experimental, with a vibration on every count so a false count is felt at once | Prototype after Phase 9 |
| Ring clicker | Bluetooth LE or ANT+ ring/remote worn on a finger; each click counts | Bead-like, natural thumb movement; button accuracy; no watch wear | Needs a device with an open, documented protocol (consumer Zikr rings are usually proprietary); pairing and battery handling | After v1 |

Ruled out on the fēnix 6 Pro: touchscreen gestures (no touchscreen), voice (no microphone), wrist-flick gestures (fatiguing over long counts, high false-count risk).
