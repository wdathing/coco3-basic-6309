#!/bin/sh
# Write the code BASIC runs, as it is in RAM after boot: $8000-$FEFF from
# a snapshot taken after a program that only leaves the RSLT marker.  The
# CoCo 3 copies its ROM (and a disk ROM) into RAM and patches it at boot, so
# this is what to compare when changing how boot builds that code.
#
# usage: tests/romram.sh OUT [ROM]       (default: the stock ROM)
set -e
dir=$(dirname "$0")
out=$1
prog=$(mktemp --suffix=.bas)
snap=$(mktemp --suffix=.sna)
trap 'rm -f "$prog" "$snap"' EXIT
cat > "$prog" <<'BAS'
10 CLEAR200,&H6FFF:M=&H7000:POKEM,82:POKEM+1,83:POKEM+2,76:POKEM+3,84:POKEM+4,47
20 POKE&H7FF0,32:POKE&H7FF1,254:EXEC&H7FF0
BAS
ROM=$2 SNAP=$snap "$dir/run-bas.sh" "$prog" >/dev/null
python3 -I - "$snap" "$out" <<'PY'
import sys
d = open(sys.argv[1], 'rb').read()
base = d.rfind(b'RSLT') - 0x77000
open(sys.argv[2], 'wb').write(d[base + 0x78000:base + 0x7ff00])
PY
