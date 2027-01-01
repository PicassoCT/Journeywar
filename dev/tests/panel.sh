#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=games/Journeywar.sdd/LuaRules/Gadgets/test_comender.lua
widget=games/Journeywar.sdd/LuaUI/widgets/test_panel.lua
ln -s "$PWD/tests/comender-fixture.lua" "$dest"
trap 'unlink "$dest"' EXIT
ln -s "$PWD/tests/panel-widget.lua" "$widget"
trap 'unlink "$dest"; unlink "$widget"' EXIT
log=reports/panel.log
timeout -k 5 300 env LIBGL_ALWAYS_SOFTWARE=1 SDL_VIDEODRIVER=offscreen ./spring \
    --isolation --isolation-dir "$PWD" --write-dir "$PWD" --config "$PWD/capture.cfg" \
    --only-local "$PWD/tests/panel.txt" > "$log" 2>&1
grep -E 'COM_(ARM|CONFIRM|OPEN|CLOSE|CAPS|SHAPE|PANEL)|JW_STOP|Error:' "$log" |head -15
grep -q 'COM_ARM, true' "$log"
grep -q 'COM_CONFIRM, true' "$log"
grep -q 'COM_SHAPE, true, true' "$log"
grep -q 'COM_OPEN, true' "$log"
grep -q 'COM_PANEL, 1, 1, 1, 1, 2, 1, 3' "$log"
grep -q 'COM_CLOSE, true' "$log"
grep -q 'COM_CAPS, 21,' "$log"
grep -q JW_STOP "$log"
if grep 'Error:' "$log"; then exit 1; fi
mapfile -t shots < <(sed -n 's/.*saved "\(screenshots\/[^"]*\.png\)".*/\1/p' "$log")
[[ ${#shots[@]} == 2 ]]
cp "${shots[0]}" reports/hangar.png
cp "${shots[1]}" reports/comender-panel.png
