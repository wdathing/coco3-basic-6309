#!/bin/sh
# Disk test: sequential and random files and SAVE, on a blank formatted disk.
# (DSKINI hangs in xroar, so the disk is formatted here.)
# Exercises Disk BASIC's NMI handler (see NMISHM in secb.asm).
# usage: tests/disk.sh [ROM] [xroar options...]
set -e
dir=$(dirname "$0")
rom=$1; [ $# -gt 0 ] && shift
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 -I - "$tmp/t.dsk" <<'PY'
import sys
d = bytearray(b'\xff' * 161280)          # 35 tracks of 18 256-byte sectors
fat = 17 * 18 * 256 + 256                 # track 17 sector 2: 68 free granules
d[fat:fat + 256] = bytes([0xff] * 68 + [0] * 188)
open(sys.argv[1], 'wb').write(d)
PY
SPEED=${SPEED:-boot} ROM=$rom "$dir/run-bas.sh" "$dir/disk.bas" -load-fd0 "$tmp/t.dsk" "$@"
