#!/bin/sh
# Build HWTEST.DSK: the test programs (ASCII; Disk BASIC tokenizes them on
# LOAD), each with lib.bas appended, and their expected results, recorded
# by running RECORD in XRoar on the stock CoCo 3 ROM.
#
# usage: hwtest/build.sh            build, record on stock, check on stock
#        hwtest/build.sh check ROM [xroar options]   check a ROM against the disk
#   XROAR  emulator to run (default ~/xroar-gimez/src/xroar, for romsyms)
set -e
dir=$(cd "$(dirname "$0")" && pwd)
tests="arith mathfn strings flow errors arrays using diskio text gfx hgfx"
XROAR=${XROAR:-$HOME/xroar-gimez/src/xroar}

# Run the disk image $1 in XRoar, typing $2, until the runner's trap at $7FF0.
run() {
	dsk=$1; cmd=$2; shift 2
	set -- -c /dev/null -rompath "$HOME/.xroar/roms" -machine coco3h "$@"
	timeout ${TIMEOUT:-1800} "$XROAR" "$@" -no-ratelimit -ui null -vo null -ao null \
		-load-fd0 "$dsk" -type "POKE\\&H7F04,165:POKE\\&H7F05,90:$cmd\\r" \
		-trap pc=0x7ff0 -trap-snap "${SNAP:-$tmp/end.sna}" -trap-timeout 1 >/dev/null 2>&1 || true
}

log() {
	decb copy "$1,TESTLOG.TXT" "$2" -1 -a 2>/dev/null && tr '\r' '\n' < "$2" | grep -v '^$'
}

if [ "$1" = check ]; then
	rom=$2; shift 2
	tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
	cp "$dir/HWTEST.DSK" "$tmp/t.dsk"
	run "$tmp/t.dsk" 'RUN"TEST"' -extbas "$(realpath "$rom")" -machine-opt romsyms=coco3 "$@"
	log "$tmp/t.dsk" "$tmp/log.txt" || { echo "no TESTLOG.TXT: the run stopped early"; exit 1; }
	exit 0
fi

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
rm -f "$dir/HWTEST-new.DSK"
decb dskini "$dir/HWTEST-new.DSK"
for f in test record runner; do
	decb copy -0 -a -l "$dir/$f.bas" "$dir/HWTEST-new.DSK,$(echo $f | tr a-z A-Z).BAS"
done
# The benchmarks too, for speed: RUN"BENCH" and RUN"AHL" (see bench/README.md).
decb copy -0 -a -l "$dir/../bench/bench.bas" "$dir/HWTEST-new.DSK,BENCH.BAS"
decb copy -0 -a -l "$dir/../bench/ahl.bas" "$dir/HWTEST-new.DSK,AHL.BAS"
decb copy -2 -b "$dir/../bench/DETECT.BIN" "$dir/HWTEST-new.DSK,DETECT.BIN"
for t in $tests; do
	cat "$dir/$t.bas" "$dir/lib.bas" > "$tmp/$t.bas"
	decb copy -0 -a -l "$tmp/$t.bas" "$dir/HWTEST-new.DSK,$(echo $t | tr a-z A-Z).BAS"
done
echo "== recording on the stock ROM"
run "$dir/HWTEST-new.DSK" 'RUN"RECORD"'
log "$dir/HWTEST-new.DSK" "$tmp/log.txt" || { echo "recording stopped early"; exit 1; }
if grep -q FAIL "$tmp/log.txt"; then echo "recording had errors"; exit 1; fi
mv "$dir/HWTEST-new.DSK" "$dir/HWTEST.DSK"
echo "== checking the stock ROM against it"
"$0" check "$HOME/.xroar/roms/coco3.rom"
