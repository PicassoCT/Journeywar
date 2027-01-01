#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
for game in test-duel swap-duel; do
    sed 's/StartPosX=1280; StartPosZ=3072/StartPosX=3072; StartPosZ=1280/;s/StartPosX=4864; StartPosZ=3072/StartPosX=3072; StartPosZ=4864/' "$game.txt" > "tests/vertical-$game.txt"
    timeout -k 5 300 ./launch.sh "tests/vertical-$game.txt" > "reports/vertical-$game.log" 2>&1
done
python3 tests/measure.py reports/vertical-*.log | sed 's/West/North/g;s/east/south/g' | tee reports/vertical.md
