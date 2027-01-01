#!/bin/bash
set -eu
cd "$(dirname "$0")"
engine=spring-headless
config=settings.cfg
default=test-duel.txt
if [[ ${1:-} == gui ]]; then
    engine=spring
    config=play.cfg
    default=centrail.txt
    shift
fi
exec "./$engine" --isolation --isolation-dir "$PWD" --write-dir "$PWD" --config "$PWD/$config" --only-local "$PWD/${1:-$default}"
