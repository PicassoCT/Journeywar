#!/bin/bash
set -eu
cd "$(dirname "$0")"
case ${1:-centrail} in
    centrail|journeyman|watch|pilot) exec ./launch.sh gui "${1:-centrail}.txt" ;;
    *) echo "Use ./play.sh [centrail|journeyman|watch|pilot]" >&2; exit 2 ;;
esac
