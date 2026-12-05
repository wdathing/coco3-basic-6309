#!/bin/sh
# Profile a snippet of BASIC: count the instructions executed by each ROM
# routine (the nearest label before each address, from the ROM's listing).
# Needs the gime-z xroar (machine-opt profile).
#
# usage: tests/profile.sh 'STATEMENTS' [ROM] [xroar options...]
#   e.g. tests/profile.sh 'FORI=1TO2000:NEXT' src/coco3-6309.rom
dir=$(dirname "$0")
code=$1; shift
rom=${1:-$dir/../src/coco3-6309.rom}; [ $# -gt 0 ] && shift
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/p.bas" <<BAS
10 CLEAR1000,&H6FFF:A=1:B=2:C=3:D\$="HELLO":DIMA(100)
20 POKE&HFF74,1:$code:POKE&HFF74,0
900 M=&H7000:POKEM,82:POKEM+1,83:POKEM+2,76:POKEM+3,84:POKEM+4,47
920 POKE&H7FF0,32:POKE&H7FF1,254:EXEC&H7FF0
BAS
ROM=$rom "$dir/run-bas.sh" "$tmp/p.bas" -machine-opt profile="$tmp/prof" "$@" >/dev/null
python3 -I - "$tmp/prof" "${rom%.rom}.lst" <<'PY'
import bisect, re, sys
labels = []
for line in open(sys.argv[2], errors='replace'):
    m = re.match(r'^([0-9A-F]{4}) .*?\(\s*\S+\):\d{5} {9}([A-Za-z_.@$][\w.@$]*)', line)
    if m:
        labels.append((int(m.group(1), 16), m.group(2)))
labels.sort()
addrs = [a for a, _ in labels]
by = {}
total = 0
for line in open(sys.argv[1]):
    a, n = line.split()
    a = int(a, 16); n = int(n)
    total += n
    i = bisect.bisect_right(addrs, a) - 1
    name = labels[i][1] if i >= 0 and a >= 0x8000 else 'RAM %04X' % (a & 0xff00)
    by[name] = by.get(name, 0) + n
print('%d instructions' % total)
for name, n in sorted(by.items(), key=lambda x: -x[1])[:30]:
    print('%8d %5.1f%%  %s' % (n, 100.0 * n / total, name))
PY
