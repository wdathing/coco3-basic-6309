#!/bin/sh
# Run every test against the new ROM and compare with the expected results.
# usage: tests/all.sh [ROM]       (default: src/coco3-6309.rom)
dir=$(dirname "$0")
rom=${1:-$dir/../src/coco3-6309.rom}
res=$dir/results
fail=0
"$dir/layout.sh" "${rom%.rom}.lst" >/dev/null && echo "ok    layout" || { echo "FAIL  layout"; fail=1; }
check() {  # NAME EXPECTED ACTUAL
	if [ "$2" = "$3" ]; then echo "ok    $1"
	else echo "FAIL  $1"; echo "  want: $2"; echo "  got:  $3"; fail=1; fi
}
# Regression: same results and screens as the stock ROM, at each speed.
for sp in slow boot; do
	for gz in "" "-machine-opt gimez"; do
		snap=$(mktemp --suffix=.sna)
		out=$( (SPEED=$sp ROM=$rom SNAP=$snap "$dir/run-bas.sh" "$dir/regress.bas" $gz | tr ' ' '\n' | grep -v '^$'; python3 -I "$dir/screens.py" "$snap") )
		rm -f "$snap"
		check "regress $sp $gz" "$(cat "$res/regress-stock.txt")" "$out"
	done
done
check "bugs" "$(cat "$res/bugs-fixed.txt")" "$(ROM=$rom "$dir/run-bas.sh" "$dir/bugs.bas")"
check "tape fast" "LOADED 1 1 0 0 1" "$("$dir/tape.sh" "$rom")"
check "tape turbo" "LOADED 2 2 0 0 2" "$("$dir/tape.sh" "$rom" -machine-opt gimez)"
check "disk fast" "BADS 0 FREE 64 OK 1 1 0 0 1 1 1 0" "$("$dir/disk.sh" "$rom")"
check "disk turbo" "BADS 0 FREE 64 OK 2 2 0 0 2 1 1 0" "$("$dir/disk.sh" "$rom" -machine-opt gimez)"
sp=$(SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/speed.bas" | sed 's/ LOOP [0-9]* SOUND [0-9]*//')
check "speed fast" "1 1 0 0 1 1 1 0 0 1 EXECMD 0 USRMD 0 EXECSP 1 USRSP 1 USR 5 AFTER 1 0 1 ILL 4 1 DIV 10 1" "$sp"
sp=$(SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/speed.bas" -machine-opt gimez | sed 's/ LOOP [0-9]* SOUND [0-9]*//')
check "speed turbo" "2 2 0 0 2 1 1 0 0 2 EXECMD 0 USRMD 0 EXECSP 1 USRSP 1 USR 5 AFTER 1 0 2 ILL 4 1 DIV 10 1" "$sp"
check "speed command fast" "0 0: 0 0 0  0 1: 0 0 1  1 0: 1 1 0  1 1: 1 1 1  2 0: 1 1 0  2 1: 1 1 1 ERR 4" "$(SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/speedcmd.bas")"
check "speed command turbo" "0 0: 0 0 0  0 1: 0 0 1  1 0: 1 1 0  1 1: 1 1 1  2 0: 2 2 0  2 1: 2 2 1 ERR 4" "$(SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/speedcmd.bas" -machine-opt gimez)"
check "fp" "3050281 .235280828 257.577002 1 1.1111111E+09 2.14748366E+09 2.30258509 3.14159266" "$(ROM=$rom "$dir/run-bas.sh" "$dir/fp.bas")"
check "hires" "$(cat "$res/hires-fixed.txt")" "$("$dir/hires.sh" "$rom")"
check "hires turbo" "$(cat "$res/hires-fixed.txt")" "$("$dir/hires.sh" "$rom" -machine-opt gimez)"
check "text" "$(cat "$res/text-stock.txt")" "$("$dir/text.sh" "$rom")"
check "fpadd" "6300 55519-.463105368" "$(SPEED=fast ROM=$rom "$dir/run-bas.sh" "$dir/fpadd.bas")"  # the stock ROM's result
check "vars" "819S 21 44 508 5 0 0T 0 6 23 5 15 8 8 8 14 3 9 0 90 90 26 10 259TXTTX" "$(ROM=$rom "$dir/run-bas.sh" "$dir/vars.bas")"  # the stock ROM's result
check "lines" "ABCSDTEFHGABCSDTEFHGHGHIJKZU 7 777LMNNU 7 204NNV" "$(ROM=$rom "$dir/run-bas.sh" "$dir/lines.bas")"  # the stock ROM's result
check "vlines" "N 384 F 0" "$(ROM=$rom "$dir/run-bas.sh" "$dir/vlines.bas")"  # the stock ROM's result
check "numparse" "14365" "$(ROM=$rom "$dir/run-bas.sh" "$dir/numparse.bas")"  # the stock ROM's result
# A program's own copy of stock PLAY, in native mode (its timer reads the IRQ frame)
check "play native" "PLAYED" "$(SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/playnative.bas")"
check "play native turbo" "PLAYED" "$(SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/playnative.bas" -machine-opt gimez)"
# The full screen editor in 32, 40 and 80 columns, then on a program line at the
# OK prompt (so the OK prompt is no error here)
check "screen editor" "$(cat "$res/screenedit.txt")" "$(OKTRAP=0 SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/screenedit.bas")"
check "screen editor slow" "$(cat "$res/screenedit.txt")" "$(OKTRAP=0 ROM=$rom "$dir/run-bas.sh" "$dir/screenedit.bas")"
keys="65 - - 65 255 - 98 66 - 66 94 13 64 66 - - BRK"  # the stock ROM's result
check "keys" "$keys" "$(ROM=$rom "$dir/run-bas.sh" "$dir/keys.bas")"
check "keys turbo" "$keys" "$(SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/keys.bas" -machine-opt gimez)"
# DriveWire disk ROMs over the Becker port: only with a server up (see dw.sh)
for cart in ${DWCARTS:-$HOME/toolshed/hdbdos/hdbdw3bc3.rom $HOME/Workspace/fujidos-coco/fujidos.rom}; do
	[ -f "$cart" ] || continue
	out=$("$dir/dw.sh" "$cart" "$rom" -machine-opt gimez)
	if [ "$out" = SKIP ]; then echo "skip  dw $(basename "$cart") (no DriveWire server)"; continue; fi
	check "dw $(basename "$cart") turbo" "BADS 0 OK 2 2 0 0 2 1 1 0" "$out"
	# The screen editor with the DOS's console in hook (HDB-DOS's FlexiKey takes RIGHT and DOWN)
	check "screen editor $(basename "$cart")" "$(cat "$res/screenedit.txt")" "$(OKTRAP=0 SPEED=boot ROM=$rom "$dir/run-bas.sh" "$dir/screenedit.bas" -machine-opt gimez -cart-type rsdos -cart-rom "$(realpath "$cart")" -cart-becker)"
done
exit $fail
