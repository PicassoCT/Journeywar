#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
case ${1:-journeyman} in
    journeyman) file=tests/journey-camera.txt ;;
    centrail) file=player-test.txt ;;
    *) exit 2 ;;
esac
out="reports/render-${1:-journeyman}.log"
timeout -k 5 300 env LIBGL_ALWAYS_SOFTWARE=1 SDL_VIDEODRIVER=offscreen ./spring \
    --isolation --isolation-dir "$PWD" --write-dir "$PWD" --config "$PWD/capture.cfg" \
    --only-local "$PWD/$file" > "$out" 2>&1
grep -E 'JW_(COMMANDS|STOP)' "$out"
test "$(grep -Ec 'JW_COMMANDS, [1-9][0-9]*, [1-9]' "$out")" -eq 2
grep -q JW_STOP "$out"
if grep 'Error:' "$out"; then exit 1; fi
