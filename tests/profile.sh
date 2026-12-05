#!/bin/sh
# Profile a snippet of BASIC: the time (emulator clock ticks) and instructions
# spent in each ROM routine (the nearest label before each address, from the
# ROM's listing), most time first.
# Needs the gime-z xroar (machine-opt profile).
#
# usage: tests/profile.sh 'STATEMENTS' [ROM] [xroar options...]
#   e.g. tests/profile.sh 'FORI=1TO2000:NEXT' src/coco3-6309.rom
#   SETUP  statements to run first, not profiled (e.g. variables to create)
dir=$(dirname "$0")
code=$1; shift
rom=${1:-$dir/../src/coco3-6309.rom}; [ $# -gt 0 ] && shift
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/p.bas" <<BAS
10 CLEAR1000,&H6FFF:A=1:B=2:C=3:D\$="HELLO":DIMA(100)
15 ${SETUP:-REM}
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
total = ttotal = 0
for line in open(sys.argv[1]):
    a, n, t = line.split()
    a = int(a, 16); n = int(n); t = int(t)
    total += n; ttotal += t
    i = bisect.bisect_right(addrs, a) - 1
    if a < 0x8000 or 0xfe00 <= a < 0xff00:
        name = 'RAM %04X' % (a & 0xfff0)     # program, vectors, constant RAM
    elif 0xc000 <= a < 0xe000:
        name = 'DOS %04X' % (a & 0xff00)     # the disk cart's ROM ($C000-$DFFF)
    else:
        name = labels[i][1] if i >= 0 else '?'
    on, ot = by.get(name, (0, 0))
    by[name] = (on + n, ot + t)
print('%d instructions, %d ticks' % (total, ttotal))
print('   time  instructions')
for name, (n, t) in sorted(by.items(), key=lambda x: -x[1][1])[:30]:
    print('%5.1f%% %8d %5.1f%%  %s' % (100.0 * t / ttotal, n, 100.0 * n / total, name))
PY
