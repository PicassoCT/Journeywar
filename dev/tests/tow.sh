#!/bin/bash
# From JourneywarDev, use ~/.local/bin/agent-load run Journeywar -- ./tests/tow.sh
set -euo pipefail
cd "$(dirname "$0")/.."
dest=games/Journeywar.sdd/LuaRules/Gadgets/test_tow.lua
ln -s "$PWD/tests/tow-fixture.lua" "$dest"
trap 'unlink "$dest"' EXIT
log=reports/tow.log
timeout -k 5 150 ./launch.sh tests/tow.txt > "$log" 2>&1
python3 tests/measure.py "$log"
grep 'TOW_PASS,' "$log"
