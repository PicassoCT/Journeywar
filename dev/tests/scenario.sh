#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
dest=games/Journeywar.sdd/LuaRules/Gadgets/test_fixture.lua
ln -s "$PWD/tests/fixture.lua" "$dest"
trap 'unlink "$dest"' EXIT
timeout -k 5 210 ./launch.sh tests/morph.txt > reports/morph.log 2>&1
grep -E 'JW_(TREE|MOBILE|CANCELLED|ROOTED|RESULT)' reports/morph.log
grep -q JW_ROOTED reports/morph.log
grep -q 'JW_TREE, false' reports/morph.log
grep -q 'JW_MOBILE, .* 0.5' reports/morph.log
grep -q 'JW_CANCELLED' reports/morph.log
grep -q 'JW_ROOTED, .* 27$' reports/morph.log
grep -q 'JW_RESULT, .* 1$' reports/morph.log
python3 tests/measure.py reports/morph.log
