"""Check actual synced suit motion and shots triggered by local UI events."""
from pathlib import Path
import re
import sys
from collections import namedtuple

log = Path(sys.argv[1]).read_text(errors='replace')
assert 'Error:' not in log and 'stack traceback:' not in log
assert 'JW_STOP, 3000' in log and 'DRIVE_END, ta' in log
Sample = namedtuple("Sample", "frame owner x y z heading drive turn fire mask ready sensors")
samples = [Sample(*map(int, row.split(', '))) for row in re.findall(r' DRIVE, (.*)', log)]
def during(a, b):
    return [s for s in samples if a <= s.frame <= b]

start = during(150,210)[-1]
ahead = max(during(360,480),key=lambda s:s.z)
back = during(540,570)[-1]
assert start.owner == 0 and ahead.z-start.z > 130
assert abs(ahead.x-start.x) < (ahead.z-start.z)/3
assert ahead.z-back.z > 55 and abs(back.heading) < 8000, "back up without turning around"
assert any(abs(s.heading)>14000 for s in during(600,690))
assert any(s.fire and s.mask==80 for s in during(690,810))
shots = [(int(t), name) for t,name in re.findall(r'DRIVE_SHOT, (\d+), (\w+)',log)]
assert any(690<=t<=860 and name=="comendsmg" for t,name in shots)
assert not any(900<t<2150 for t,name in shots), "retained a pilot weapon target"
assert any(s.mask==88 for s in during(1170,1350)), "add Sniper to group 2"
assert any(s.sensors==2 for s in during(960,1380))
assert any(s.sensors==0 for s in during(1440,1590))
assert re.search(r'DRIVE_VIEW, 1[23]\d\d, fps', log)
assert any(s.ready>2200 and s.y>265 for s in during(1500,1560))
assert any(s.owner==-1 and s.sensors==1 for s in during(1650,1710))
assert any(s.owner==0 for s in during(1740,1830))
assert during(1980,1980)[0].owner==-1
assert re.search(r'DRIVE_SPEED, 1980, .*?, 1\n',log), "restore fire state"
assert re.search(r'DRIVE_TARGET, 2[34]\d\d, (\d+), \1\n',log), "target lock"
assert any(2320<=t<=2480 and name=="comendsmg" for t,name in shots)
assert all(name=="comendsmg" for t,name in shots), "wrong weapon group"
assert any(s.ready>3300 and s.y>265 for s in during(2580,2640))
assert during(2850,2850)[0].owner==-1
print(f"PASS forward {ahead.z-start.z}, reverse {ahead.z-back.z}, turn, SMG, group edit, sensors, chase lock, jets, targeted jump, exit and deselection")
