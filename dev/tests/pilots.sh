#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
for game in pilot-east pilot; do
    log=reports/$game.log
    timeout -k 5 240 ./launch.sh "tests/$game.txt" >"$log" 2>&1
    python3 tests/measure.py "$log"
    grep -m1 'JW_PILOT,' "$log"
    grep -E 'JW_UPGRADE|JW_STOP|JW_RESULT' "$log"
done
