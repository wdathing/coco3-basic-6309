#!/bin/sh
# Run BENCH.BAS headless in XRoar with label AUTO (it ends with a jump to
# $7FF0, trapped here); print the screens at the end
# and the disk's RESULTS.TXT.
# usage: bench/runbench.sh [ROM] [xroar options...]   (ROM: 32K CoCo 3 image)
set -e
dir=$(cd "$(dirname "$0")" && pwd)
rom=$1; [ $# -gt 0 ] && shift
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cp "$dir/BENCH.DSK" "$tmp/b.dsk"
set -- -c /dev/null -rompath "$HOME/.xroar/roms" -machine coco3h "$@"
[ -n "$rom" ] && set -- "$@" -extbas "$(realpath "$rom")" -machine-opt romsyms=coco3
timeout ${TIMEOUT:-2400} xroar "$@" -no-ratelimit -ui null -vo null -ao null \
	-load-fd0 "$tmp/b.dsk" -type 'POKE\&H7E80,65:RUN"BENCH"\r' \
	-trap pc=0x7ff0 -trap-snap "$tmp/s.sna" -trap-timeout 1 >/dev/null 2>&1 || true
python3 -I "$dir/snapscreen.py" "$tmp/s.sna" 2>/dev/null || echo "(no snapshot: timed out?)"
echo "--- RESULTS.TXT"
decb copy "$tmp/b.dsk,RESULTS.TXT" "$tmp/r.txt" -1 -a 2>/dev/null && tr '\r' '\n' < "$tmp/r.txt" | sed 's/ *$//' | grep -v '^$' || echo "(none)"
