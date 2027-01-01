#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out=reports/run-$(date +%Y%m%d-%H%M%S)
mkdir "$out"
echo "Writing $out"
lua5.2 tests/check.lua | tee "$out/checks.txt"
logs=()
for case in test-duel swap-duel performance endurance spawner; do
    echo "Running $case"
    log="$out/$case.log"
    timeout -k 5 300 ./launch.sh "$case.txt" >"$log" 2>&1
    logs+=("$log")
done
python3 tests/measure.py "${logs[@]}" | tee "$out/table.md"
