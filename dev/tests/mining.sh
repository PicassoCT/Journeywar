#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
dest=games/Journeywar.sdd/LuaRules/Gadgets/test_mining.lua
ln -s "$PWD/tests/mining-fixture.lua" "$dest"
trap 'unlink "$dest"' EXIT
timeout -k 5 210 ./launch.sh tests/mining.txt > reports/mining.log 2>&1
grep ' MINE,' reports/mining.log
python3 tests/measure.py reports/mining.log
python3 - <<'PY'
from pathlib import Path
import re
rows={}
for line in re.findall(r' MINE, (.*)',Path('reports/mining.log').read_text()):
    stage,fixed,mobile,on,low,high,hp,xp=line.split(', ')
    rows[stage]=int(fixed),int(mobile),on,float(low),float(high),float(hp),float(xp)
start,active,paused,resumed=(rows[s] for s in ("start","active","paused","resumed"))
assert active[0] and not active[1] and paused[1] and not paused[0]
assert active[3]<start[3] and active[4]>start[4]
assert paused[2]=="false" and paused[3:5]==active[3:5]
assert resumed[3]==paused[3] and resumed[4]>paused[4]
for sample in (active,paused):
    assert abs(sample[5]-start[5])<0.015 and sample[6]==start[6]
print("PASS excavation, uplift, pause, restart, rig health and XP")
PY
