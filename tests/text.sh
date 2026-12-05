#!/bin/sh
# Print and scroll on the 40 and 80 column screens, with attributes, and print
# a hash of the hi-res text screen for each width, to compare ROMs.
dir=$(dirname "$0")
rom=$1; [ $# -gt 0 ] && shift
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for w in 40 80; do
	cat > "$tmp/t.bas" <<BAS
10 CLEAR200,&H6FFF:ONERRGOTO800:WIDTH$w:CLS3:ATTR2,5
20 FOR I=1 TO 70:A=I AND 7:B=(I+3) AND 7:ATTR A,B:PRINT"LINE";I;STRING\$(I AND 31,64+(I AND 15));:IF I AND 1 THEN PRINT
30 NEXT:ATTR1,0,U:LOCATE5,10:PRINT"HERE";:ATTR3,2,B:LOCATE$w-3,23:PRINT"END";
40 FORI=1TO30:PRINTCHR\$(65+I);:NEXT
800 E=ERNO:L=ERLIN
900 M=&H7000:POKEM,82:POKEM+1,83:POKEM+2,76:POKEM+3,84:POKEM+4,E+48:POKEM+5,L/10+48:POKEM+6,47
920 POKE&H7FF0,32:POKE&H7FF1,254:EXEC&H7FF0
BAS
	ROM=$rom SNAP=$tmp/t.sna "$dir/run-bas.sh" "$tmp/t.bas" "$@" > "$tmp/out" || { echo "width $w: no result"; tail -3 "$tmp/out"; }
	echo "width $w: $(head -1 "$tmp/out")"
	python3 -I - "$tmp/t.sna" "$w" <<'PY'
import hashlib, sys
d = open(sys.argv[1], 'rb').read()
b = d.rfind(b'RSLT') - 0x77000
w = int(sys.argv[2])
scr = d[b + 0x6c000:b + 0x6c000 + w * 2 * 24]
print('text%d' % w, hashlib.sha1(scr).hexdigest(), scr[:12].hex())
PY
done
