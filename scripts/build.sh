#!/usr/bin/env bash
# Build, test and run helper. Always uses the active SDK from the SDK Manager
# (~/.Garmin/ConnectIQ/current-sdk.cfg) and your developer key.
#
#   ./scripts/build.sh build    compile bin/tasbeeh.prg (debug build, warnings on)
#   ./scripts/build.sh sim      start the Connect IQ simulator
#   ./scripts/build.sh run      load bin/tasbeeh.prg into the running simulator
#   ./scripts/build.sh test     compile a test build and run the unit tests
#
# Override the device with DEVICE=<id>, e.g. DEVICE=fenix6pro ./scripts/build.sh build
set -euo pipefail
cd "$(dirname "$0")/.."

SDK="$(cat "$HOME/.Garmin/ConnectIQ/current-sdk.cfg")"
SDK="${SDK%/}"
KEY="$HOME/.Garmin/ConnectIQ/developer_key"
DEVICE="${DEVICE:-fenix6pro}"
mkdir -p bin

echo "SDK:    $SDK"
echo "Device: $DEVICE"

case "${1:-build}" in
  build)
    "$SDK/bin/monkeyc" -f monkey.jungle -d "$DEVICE" -y "$KEY" -o bin/tasbeeh.prg -w
    echo "Built bin/tasbeeh.prg"
    ;;
  sim)
    "$SDK/bin/connectiq" &
    echo "Simulator starting. Wait for its window before using 'run' or 'test'."
    ;;
  run)
    "$SDK/bin/monkeydo" bin/tasbeeh.prg "$DEVICE"
    ;;
  test)
    "$SDK/bin/monkeyc" -f monkey.jungle -d "$DEVICE" -y "$KEY" -o bin/tasbeeh-test.prg -w -t
    "$SDK/bin/monkeydo" bin/tasbeeh-test.prg "$DEVICE" -t
    ;;
  *)
    echo "Usage: $0 build|sim|run|test" >&2
    exit 1
    ;;
esac
