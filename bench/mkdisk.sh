#!/bin/sh
# Build bench/BENCH.DSK: BENCH.BAS (ASCII; Disk BASIC tokenizes it on LOAD)
# and DETECT.BIN.  usage: bench/mkdisk.sh
set -e
cd "$(dirname "$0")"
lwasm --6809 --format=decb -o DETECT.BIN --list=detect.lst detect.asm
rm -f BENCH.DSK
decb dskini BENCH.DSK
decb copy -0 -a -l bench.bas BENCH.DSK,BENCH.BAS
decb copy -2 -b DETECT.BIN BENCH.DSK,DETECT.BIN
decb dir BENCH.DSK
