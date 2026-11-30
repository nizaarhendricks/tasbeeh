# Data model

No data is persisted yet (Phase 1). This is the design that Phases 2–7 implement; it will be updated as each part lands.

## Principles

- `Toybox.Application.Storage`, schema version stored under its own key, migrations in `MigrationManager`.
- Every stored value kept at 8 KB or less; no single ever-growing value.
- Active session in its own small key, written on every accepted count (D5).
- Session records authoritative for 60 days; monthly aggregate keys authoritative after compaction (D4).
- Every loaded record validated; invalid records quarantined, never silently deleted.
- Write failures surfaced to the user; never reported as saved.

## Planned keys

| Key | Content | Phase |
|---|---|---|
| `schema` | Schema version number | 2 |
| `settings` | App settings dictionary | 2, 4 |
| `active` | The one active session (D3), with per-day buckets (D2) | 2–3 |
| `sess-YYYYMM` | Completed session records for a month (60-day window) | 2, 6 |
| `agg-YYYYMM` | Daily aggregates for a month | 6 |
| `goals` | Goal definitions | 7 |
| `goal-done-YYYYMM` | Goal completion records | 7 |
| `dhikr-custom` | Custom Dhikr definitions | 5 |
