#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=games/Journeywar.sdd/LuaRules/Gadgets/test_strider.lua
ln -s "$PWD/tests/strider-fixture.lua" "$dest"
trap 'unlink "$dest"' EXIT
log=reports/strider.log
timeout -k 5 150 ./launch.sh tests/strider.txt > "$log" 2>&1
grep -E 'TRIPOD_(RISE|RESULT|GONE)' "$log"
python3 tests/measure.py "$log"
python3 - <<'PY'
from pathlib import Path
import re
log=Path("reports/strider.log").read_text()
def row(key):
    return [float(v) for v in re.search(r" TRIPOD_"+key+r", (.*)",log)[1].split(", ")]
frames,unsupported,slide,depth,travel,rotation,*swings=row("RESULT")
rise,error=row("RISE")
assert frames==741 and unsupported==0, "two supporting feet required"
assert slide<0.1 and depth<0.1, "stance slip or sinking"
assert travel>240 and rotation>10000 and min(swings)>10, "exercise walk, turn and every leg"
assert abs(rise-7)<0.1 and abs(error)<0.1, "stationary foot did not follow raised soil"
assert "TRIPOD_GONE, true" in log, "death animation did not finish"
print("PASS Strider contact, travel, turns, stop, raised terrain, restart and death")
PY
