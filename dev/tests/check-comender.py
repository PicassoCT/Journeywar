"""Verify game outcomes and effects from the two controlled Recoil matches."""
from pathlib import Path
import math
import re
import sys
from measure import measure


def require(condition, message):
    if not condition:
        raise SystemExit("FAIL " + message)


def suit(log):
    expected = set("""SPEED ARMOR STABILITY AMMO SENSORS EJECTPOD AMMOFAC SHOTGUN
        SUBMG SNIPER GRENADE SLICER STEALTH RADAR RAZOR FLARE TANGLE AROCKET
        GROCKET EATER LAZARUS""".split())
    paid = re.findall(r'COM_BUY, ([A-Z]+), 1$', log, re.M)
    require(set(paid) == expected, "missing or unexpected one-XP purchases")
    require(paid.count("ARMOR") == 4 and paid.count("GRENADE") == 3, "rank progression")
    for key in ("SPEED", "INVALID", "ARMOR"):
        require("COM_BUY, " + key + ", 0" in log, "rejected purchase " + key)
    shots = set(map(int, re.findall(r'COM_FIRED, (\d+),', log)))
    require(shots == set(range(1, 15)), "missing weapon slots " + str(set(range(1, 15)) - shots))
    samples = [row.split(", ") for row in re.findall(r'COM_MIX, (.*)', log)]
    require(any(int(s[3]) > 0 and s[4] == "1" and s[5] == s[6] for s in samples), "air target tracking")
    first, second = map(float, re.findall(r'COM_RELOAD, ([.\d]+)', log))
    require(0 < second < first, "SMG reload")
    require("COM_REACH, 450, 0" in log and "COM_REACH, 4800, 4800" in log, "sniper range")
    def value(key):
        return float(re.search('COM_' + key + r', ([.\d]+)', log)[1])
    require(0 < value("PLATE") < 55, "armoured hull damage")
    require(re.search(r'COM_HULL, [^\n]+, 1050, 400', log), "optics and radar")
    def distance(key):
        x, _, z = map(float, re.search("COM_" + key + ", (.*)", log)[1].split(", "))
        return math.hypot(x - 2048, z - 3072)
    require(distance("BEFORE") - distance("ESCAPE") > 70, "escape toward start")
    require(value("LOW") < 100 and value("REFILL") == 150, "hangar resupply")
    require(re.search(r'COM_RETURN, \d+, 0, 4', log), "Lazarus charge and armour carryover")
    require(re.search(r'JW_RESULT, \d+, 1', log), "last suit defeat")
    print("PASS deployment, 21 choices, rejections, 14 weapon slots, reload, armour, sensors, resupply, escape and lives")


def tractor(log):
    samples = {}
    for row in re.findall(r'COM_TRACTOR, (.*)', log):
        frame, state, team, *position = row.split(", ")
        samples[int(frame)] = (int(state), int(team), list(map(float, position)))
    require(samples[90][:2] == (1, 1), "initial pull")
    require(samples[150][:2] == (2, 2), "capture")
    require(samples[340][:2] == (0, 2), "release")
    require(samples[340][2][0] > samples[300][2][0] + 50, "flight")
    require(samples[450][:2] == (0, -1), "impact")
    require("COM_SALVO," in log and "COM_SACRIFICE, true" in log, "Firedancer sacrifice")
    require("JW_STOP, 750" in log, "end of tractor run")
    print("PASS capture, hold, flight, impact and Firedancer sacrifice")


for name in sys.argv[1:]:
    path = Path(name)
    measure(path)
    {"comender": suit, "tractor": tractor}[path.stem](path.read_text(errors="replace"))
