#!/bin/sh
# Cassette round trip: CSAVE tape.bas to a WAV file, then CLOAD it in a new
# machine and run it.  Fast tape loading is off, so the ROM's own timing loops
# do the work.  Prints "LOADED" and the speed variables ($FEE0-$FEE4).
#
# usage: tests/tape.sh [ROM] [xroar options...]   (e.g. -machine-opt gimez)
set -e
dir=$(dirname "$0")
rom=$1; [ $# -gt 0 ] && shift
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
set -- -c /dev/null -rompath "$HOME/.xroar/roms" -machine coco3h "$@" \
	-no-ratelimit -ui null -vo null -ao null -no-tape-fast -no-tape-pad-auto
[ -n "$rom" ] && set -- "$@" -extbas "$(realpath "$rom")" -machine-opt romsyms=coco3
timeout 120 "${XROAR:-xroar}" "$@" -load-text "$dir/tape.bas" -type 'CSAVE"T"\r' \
	-tape-write "$tmp/t.wav" -timeout-motoroff 1 >/dev/null 2>&1 || true
timeout 120 "${XROAR:-xroar}" "$@" -load-tape "$tmp/t.wav" -type 'CLOAD\rRUN\r' \
	-trap pc=0x7ff0 -trap-snap "$tmp/t.sna" -trap-timeout 1 >/dev/null 2>&1 || true
python3 -I "$dir/readsnap.py" "$tmp/t.sna"
