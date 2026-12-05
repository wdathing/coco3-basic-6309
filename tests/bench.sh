#!/bin/sh
# Run bench.bas at normal, double and turbo speed and save the results.
#
# usage: tests/bench.sh LABEL [ROM]
#   Writes tests/results/LABEL.txt; ROM is a 32K CoCo 3 image (default: the
#   stock ROM).  Compare runs with tests/compare.py.
set -e
dir=$(dirname "$0")
label=$1
out=$dir/results/$label.txt
: > "$out"
for speed in slow fast turbo; do
	r=$(ROM=$2 SPEED=$speed "$dir/run-bas.sh" "$dir/bench.bas" -machine-opt gimez)
	echo "$speed $r" | tee -a "$out"
done
