#!/bin/sh
# Run a BASIC test program headless in xroar and print its results.
#
# The program stores "RSLT" at $3F00, then its results as text ending in "/",
# then jumps to $3F80 (BRA *).  A trap there writes a snapshot and quits, and
# readsnap.py reads the results out of the snapshot's RAM.
#
# usage: tests/run-bas.sh PROG.bas [xroar options...]
# XROAR names the emulator (default: xroar); use one with -machine-opt gimez
# support for GIME-Z turbo tests.
set -e
prog=$1; shift
dir=$(dirname "$0")
snap=$(mktemp --suffix=.sna)
trap 'rm -f "$snap"' EXIT
timeout 120 "${XROAR:-xroar}" -c /dev/null -rompath "$HOME/.xroar/roms" \
	-machine coco3h -no-ratelimit -ui null -vo null -ao null \
	"$@" -load-text "$prog" -type 'RUN\r' \
	-trap pc=0x3f80 -trap-snap "$snap" -trap-timeout 1 >/dev/null 2>&1 || true
python3 -I "$dir/readsnap.py" "$snap"
