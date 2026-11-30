# Tasbeeh – Dhikr Companion

Offline Tasbeeh and Dhikr app for Garmin watches. Primary target: fēnix 6 Pro.

**Status:** Phase 1 (foundation) — not yet a usable counter. See `docs/DEVELOPMENT_PLAN.md`.

## Requirements

- Connect IQ SDK 9.3.0 set as the active SDK in the SDK Manager
- `fenix6pro` device files downloaded in the SDK Manager
- Developer key at `~/.Garmin/ConnectIQ/developer_key`
- Java 17 or newer

## Build and run (from the project folder)

```bash
./scripts/build.sh build   # compile bin/tasbeeh.prg
./scripts/build.sh sim     # start the simulator, wait for its window
./scripts/build.sh run     # load the app into the simulator
./scripts/build.sh test    # compile and run unit tests (simulator must be open)
```

Use another device with `DEVICE=<id> ./scripts/build.sh build`.

## Project layout

See `docs/ARCHITECTURE.md`.
