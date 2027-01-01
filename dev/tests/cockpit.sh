#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=games/Journeywar.sdd/LuaRules/Gadgets/test_comender.lua
widget=games/Journeywar.sdd/LuaUI/widgets/test_cockpit.lua
ln -s "$PWD/tests/cockpit-fixture.lua" "$dest"
trap 'unlink "$dest"' EXIT
ln -s "$PWD/tests/cockpit-widget.lua" "$widget"
trap 'unlink "$dest"; unlink "$widget"' EXIT
log=reports/cockpit.log
timeout -k 5 300 env LP_NUM_THREADS=2 LIBGL_ALWAYS_SOFTWARE=1 SDL_VIDEODRIVER=offscreen ./spring \
    --isolation --isolation-dir "$PWD" --write-dir "$PWD" --config "$PWD/capture.cfg" \
    --only-local "$PWD/tests/cockpit.txt" > "$log" 2>&1
grep -E 'Error:|DRIVE_END|JW_STOP' "$log" |head -14
python3 tests/check-cockpit.py "$log"
mapfile -t shots < <(sed -n 's/.*saved "\(screenshots\/[^"]*\.png\)".*/\1/p' "$log")
[[ ${#shots[@]} == 3 ]]
cp "${shots[0]}" reports/pilot-controls.png
cp "${shots[1]}" reports/pilot-groups.png
cp "${shots[2]}" reports/pilot-chase.png
