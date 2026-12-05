#!/bin/sh
# Draw with the hi-res commands in each of HSCREEN 1-4 and print a hash of the
# whole 32K screen for each, to compare ROMs:
#   tests/hires.sh > a; tests/hires.sh src/coco3-6309.rom > b; diff a b
# Coordinates are chosen to start and end lines in the middle of bytes.
dir=$(dirname "$0")
rom=$1; [ $# -gt 0 ] && shift
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for m in 1 2 3 4; do
	cat > "$tmp/h.bas" <<BAS
10 CLEAR200,&H6FFF:HBUFF1,2000:HSCREEN$m:HCLS5:W=320:IF$m>2THENW=640
20 HCOLOR3,1:FORI=0TO40:HLINE(I*3+1,I)-(W-1-I*7,I),PSET:NEXT
30 HLINE(W-3,50)-(5,50),PSET:HLINE(7,52)-(7,52),PSET:HLINE(9,54)-(12,54),PSET
40 HLINE(3,60)-(W-5,120),PSET,BF:HLINE(17,70)-(W/2+3,110),PRESET,BF:HLINE(W-9,125)-(11,135),PSET,B
50 HCOLOR2:HLINE(0,140)-(W-1,191),PSET:HLINE(W-1,140)-(0,191),PSET:HCIRCLE(W/2,150),37,1
60 HSET(1,1,2):HRESET(2,2):HDRAW"BM20,150;C2;R33D20L31U20":HCOLOR3,1:HPAINT(W/2,150),2,3
70 HGET(5,60)-(40,80),1:HPUT(W-50,150)-(W-15,170),1,PSET:HPUT(W/2,20)-(W/2+35,40),1,OR
80 HCOLOR1:HLINE(1,1)-(W-2,190),PSET,B:HLINE(2,3)-(W-3,4),PSET,BF:HLINE(W-4,7)-(5,9),PSET,BF
90 HPRINT(1,22),"HIRES":HGET(0,0)-(W-1,10),1:HPUT(0,100)-(W-1,110),1,PSET
900 M=&H7000:POKEM,82:POKEM+1,83:POKEM+2,76:POKEM+3,84:POKEM+4,47
920 POKE&H7FF0,32:POKE&H7FF1,254:EXEC&H7FF0
BAS
	ROM=$rom SNAP=$tmp/h.sna "$dir/run-bas.sh" "$tmp/h.bas" "$@" > "$tmp/out" || { echo "mode $m: no result"; tail -3 "$tmp/out"; }
	python3 -I - "$tmp/h.sna" "$m" <<'PY'
import hashlib, sys
d = open(sys.argv[1], 'rb').read()
b = d.rfind(b'RSLT') - 0x77000
print('hscreen%s' % sys.argv[2], hashlib.sha1(d[b + 0x60000:b + 0x68000]).hexdigest())
PY
done
