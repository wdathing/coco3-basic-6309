#!/bin/sh
# Disk test over DriveWire (Becker port) with HDB-DOS or FujiDOS as the disk ROM.
#
# Needs a DriveWire server on 127.0.0.1:65504 with a blank disk in drive 0:
# fujinet-pc with [BOIP] enabled=1 in fnconfig.ini, a blank disk T.DSK in its
# SD folder (see tests/disk.sh for one), mounted with
#   curl -X POST http://localhost:8000/api/v1/drives/1/mount \
#     -H 'Content-Type: application/json' \
#     -d '{"path":"/T.DSK","host_slot":0,"mode":"w"}'
#
# usage: tests/dw.sh CART.rom [ROM] [xroar options...]
#   Prints SKIP if nothing listens on the port.
dir=$(dirname "$0")
cart=$1; shift
rom=$1; [ $# -gt 0 ] && shift
if ! ss -ltn | grep -q '127.0.0.1:65504 '; then
	echo SKIP; exit 0
fi
SPEED=${SPEED:-boot} ROM=$rom "$dir/run-bas.sh" "$dir/disk.bas" \
	-cart-type rsdos -cart-rom "$(realpath "$cart")" -cart-becker "$@" | sed 's/ FREE [0-9]*//'
