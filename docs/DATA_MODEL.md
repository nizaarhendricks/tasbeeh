# Data model

Schema version **1** (Phase 2; Phase 3 added optional fields `po` and `ph`, read compatibly, so no version change). Storage: `Toybox.Application.Storage` via `StorageBackend`, all access through `StorageManager`.

## Principles

- Every stored value stays well under 8 KB (the stricter documented limit); nothing grows without bound in one key.
- The active session is written on every accepted count (D5) and exists only while it has counts.
- Completed records are append-only. Records are authoritative for 60 days; Phase 6 compacts older months into aggregates (D4).
- Every loaded value is validated (`DhikrSessionCodec`). Unreadable data is quarantined or left untouched, never silently deleted or overwritten.
- A failed write is shown to the user ("Not saved") and never reported as saved.

## Keys

| Key | Content | Since |
|---|---|---|
| `schema` | Schema version (Number). Unknown version: logged; migration handling arrives with the first schema change | 1 |
| `active` | The single active session (D3), as a session dictionary | 1 |
| `s<YYYYMM>_<n>` | Array of up to 16 completed-session records for that month; `n` = 0, 1, 2… found by probing | 1 |
| `quarantine` | Last unreadable `active` value, for diagnosis | 1 |
| `settings` | `{ "hp": haptic profile 0–3, "mi": milestone interval 0/10/33/100, "dt": Dhikr text 0 Arabic only / 1 Arabic + transliteration }`; invalid or missing values fall back to defaults (Full, 10, Arabic only) | 1 |
| `dhikr-targets` | `{ dhikrId: target }` for entries whose target the user changed (0 = no target); others use the entry's default | 1 |
| `goals`, `agg-…` | Planned (Phases 6–7) | — |

Custom Dhikr are not stored here: they live in the app's phone settings (`custom1Name` … `custom3Target`), owned by Garmin Connect.

## Session dictionary

| Key | Type | Meaning |
|---|---|---|
| `id` | String | Unique id: start seconds + random suffix |
| `ki` | Number | Kind: 1 Quick Count, 2 Salah Tasbeeh |
| `dh` | String | Dhikr id: "" for free Quick Count, "salah" for Salah Tasbeeh, a library id (e.g. "astaghfirullah", "custom1") otherwise. Ids never change |
| `tg` | Number | Target, 0 = none, max 99,999 |
| `c` | Number | Recitations (informational; recomputed from `dy` on load) |
| `po` | Number | Position: what the counter shows. Equals `c` for Quick Count; Salah 0–99, may be less than `c` after "restart stage" (D1). Missing in 0.2.0 data: derived as `c` |
| `ph` | Array | Salah only: recitations per phrase [SubhanAllah, Alhamdulillah, Allahu Akbar]; must sum to `c`. Empty for Quick Count |
| `st` | Number | 0 running, 1 paused |
| `ss`, `us` | Number | Start and last-update time (epoch seconds) |
| `du` | Number | Seconds spent visible and running |
| `dy` | Dictionary | Per-day counts: local date `YYYYMMDD` → count (D2) |

Completed records add `en` (end time, epoch seconds) and `why` (1 ended, 2 reset, 3 target changed, 4 completed). A finished Salah Tasbeeh is a record with `ki` = 2, `why` = 4 and `po` = 99.

## Write ordering and recovery

1. Count: update in memory → write `active`.
2. Finish (end or reset): write `active` stamped with the finish time → append the record to its month → delete `active`.
3. Start-up: read `active` → validate (quarantine if unreadable) → if a record with the same `id` exists in the current month or the month of `us`, delete `active` (already finished) → otherwise resume exactly.

A crash at any point therefore loses no accepted count and never records a session twice.
