#!/bin/sh
# Run a BASIC test program headless in xroar and print its results.
#
# The program reserves memory from $7000 with CLEAR, writes "RSLT" and its
# results as text ending in "/" at $7000, then jumps to $7FF0 (BRA *).  A trap
# there writes a snapshot and quits, and readsnap.py reads the results back.
#
# usage: tests/run-bas.sh PROG.bas [xroar options...]
#   XROAR  emulator to run (default: xroar)
#   SPEED  slow, fast, turbo (needs -machine-opt gimez) or boot (as the ROM
#          leaves it); default slow
#   ROM    32K CoCo 3 ROM image to use instead of the stock one
#   SNAP   keep the snapshot in this file (for hscreen.py)
#   TIMEOUT  seconds before giving up (default 300)
#   OKTRAP   0: the program may stop at the OK prompt and go on (typed keys)
set -e
prog=$1; shift
dir=$(dirname "$0")
if [ -n "$SNAP" ]; then
	snap=$SNAP; rm -f "$snap"
else
	snap=$(mktemp --suffix=.sna)
	trap 'rm -f "$snap"' EXIT
fi
case ${SPEED:-slow} in
	slow)  pre='POKE65496,0:' ;;
	boot)  pre='' ;;
	fast)  pre='POKE65497,0:' ;;
	turbo) pre='POKE65497,0:POKE65497,90:' ;;
	*) echo "bad SPEED" >&2; exit 2 ;;
esac
set -- -c /dev/null -rompath "$HOME/.xroar/roms" -machine coco3h -machine-opt benchclock "$@"
# xroar finds the BASIC routines it hooks to type into BASIC through a symbol
# table picked by ROM checksum; romsyms (gime-z branch) gives ours the stock
# CoCo 3 table, valid while the known entry points stay where they are.
[ -n "$ROM" ] && set -- "$@" -extbas "$(realpath "$ROM")" -machine-opt romsyms=coco3
# Mark RAM with "BASE" at $7000, so readsnap.py can find RAM in the snapshot.
base='CLEAR200,\&H6FFF:POKE\&H7000,66:POKE\&H7001,65:POKE\&H7002,83:POKE\&H7003,69:'
oktrap='-trap pc=0xac76 -trap-range 2- -trap-snap '"$snap"' -trap-timeout 1'
[ "${OKTRAP:-1}" = 0 ] && oktrap=
# Traps: the program's end at $7FF0, or BASIC's OK prompt ($AC76) after the
# one at boot, which means it stopped on an error.
timeout ${TIMEOUT:-300} "${XROAR:-xroar}" "$@" -no-ratelimit -ui null -vo null -ao null \
	-load-text "$prog" -type "${base}${pre}RUN\r" \
	-trap pc=0x7ff0 -trap-snap "$snap" -trap-timeout 1 \
	$oktrap >/dev/null 2>&1 || true
python3 -I "$dir/readsnap.py" "$snap"
