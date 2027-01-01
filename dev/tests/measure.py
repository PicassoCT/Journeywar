"""Measure simulation only. Recoil emits monotonic times and the synced gadget emits game frames."""
from pathlib import Path
import re
import sys

def measure(filename):
    path = Path(filename)
    log = path.read_text(errors="replace")
    errors = [line for line in log.splitlines() if ("Error:" in line or "LuaRules::RunCallIn" in line or "stack traceback:" in line)
              and "Could not finalize groundFX texture atlas" not in line]
    if errors:
        raise SystemExit(path.name + " failed\n" + "\n".join(errors[:4]))
    rows = re.findall(r'\[t=(\d+):(\d+):([.\d]+)\].*?JW_(STATS|STOP|RESULT|KILL), (.*)', log)
    start = end = None
    teams, score = {}, [0,0]
    for h,m,s,kind,data in rows:
        t = 3600*int(h)+60*int(m)+float(s)
        f,*args = data.split(", ")
        frame = int(f)
        if kind == "STATS":
            teams[args[0]] = args[1]
            if frame == 0 and start is None:
                start = t
        elif kind == "KILL":
            score[int(args[0])] += 1
        else:
            end = t
            outcome = "cap" if kind == "STOP" else teams.get(args[0],args[0])
            break
    if start is None or end is None or len(teams)!=2 or end<=start or log.count("JW_DEPLOY,")!=2:
        raise SystemExit(path.name+" incomplete, inspect log")
    seconds = end-start
    print(f"| {path.stem} | {teams['0']} | {frame} | {seconds:.3f} | {frame/seconds:.1f} | {frame/30/seconds:.2f}× | {score[0]}–{score[1]} | {outcome} |")

if __name__ == "__main__":
    print("| Run | West | Frames | Elapsed s | Frames/s | Real time | West–east kills | Outcome |")
    print("|---|---|---:|---:|---:|---:|---:|---|")
    for filename in sys.argv[1:]:
        measure(filename)
