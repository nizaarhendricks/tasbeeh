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

## Install on the watch (Linux)

1. Build: `./scripts/build.sh build` (creates `bin/tasbeeh.prg`, signed with your developer key).
2. Connect the fēnix 6 Pro by USB. It appears in the Files app as a media device (MTP).
3. Open the watch → `Primary` (internal storage) → `GARMIN` → `APPS`.
4. Copy `bin/tasbeeh.prg` into `APPS`. Wait about 10 seconds, then use **Eject** in Files and unplug only once the watch has left the sidebar. Unplugging early leaves an incomplete file, which the watch silently deletes.
5. On the watch: press START (activity/app list) → scroll to "Tasbeeh".

Command-line alternative: `gio mount -li | grep -i -A3 garmin` shows the watch's `mtp://` address; then
`gio copy bin/tasbeeh.prg "mtp://<address>/Primary/GARMIN/APPS/"`.

## Project layout

See `docs/ARCHITECTURE.md`.
