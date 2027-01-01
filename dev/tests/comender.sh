#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=games/Journeywar.sdd/LuaRules/Gadgets/test_comender.lua
ln -s "$PWD/tests/comender-fixture.lua" "$dest"
trap 'unlink "$dest"' EXIT
timeout -k 5 240 ./launch.sh tests/comender.txt > reports/comender.log 2>&1
python3 tests/check-comender.py reports/comender.log
