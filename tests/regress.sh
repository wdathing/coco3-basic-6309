#!/bin/sh
# Run regress.bas and print its results and screen hashes.
#
# usage: tests/regress.sh [ROM]     (default: the stock ROM)
# Compare with the stock output in tests/results/regress-stock.txt:
#   tests/regress.sh src/coco3-6309.rom | diff tests/results/regress-stock.txt -
set -e
dir=$(dirname "$0")
snap=$(mktemp --suffix=.sna)
trap 'rm -f "$snap"' EXIT
ROM=$1 SNAP=$snap "$dir/run-bas.sh" "$dir/regress.bas" | tr ' ' '\n' | grep -v '^$'
python3 -I "$dir/screens.py" "$snap"
