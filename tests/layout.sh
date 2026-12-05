#!/bin/sh
# Check that every label in Color and Extended BASIC (cb.asm, ecb.asm) is at
# the same address as in the stock ROM: Disk BASIC and programs call into them.
# usage: tests/layout.sh [LISTING]   (default: src/coco3-6309.lst)
dir=$(dirname "$0")
python3 -I - "${1:-$dir/../src/coco3-6309.lst}" "$dir/../extbas20.lst" "$dir/../bas20.lst" <<'PY'
import re, sys
# A label starts 9 spaces after the line number, in both listing formats:
#   lwasm: "FAFF DC52             (         secb.asm):03603         FMUL ..."
#   a09:   "BAD0 8600             04477         LBAD0 ..."
def labels(path, files=None):
    d = {}
    for line in open(path, errors='replace'):
        m = re.match(r'^([0-9A-F]{4}) .*?(?:\(\s*(\S+)\):)?\d{5} {9}([A-Za-z_.@$][\w.@$]*)', line)
        if m and (files is None or m.group(2) in files):
            d[m.group(3)] = m.group(1)
    return d
new = labels(sys.argv[1], ('cb.asm', 'ecb.asm'))
old = {}
for p in sys.argv[2:]:
    old.update(labels(p))
# (a label named for its address, like LA0CE, is where its name says)
bad = [(k, old[k], new[k]) for k in sorted(new)
       if k in old and old[k] != new[k] and k != 'L' + new[k]]
for b in bad:
    print('moved: %s %s -> %s' % b)
print('layout: %d labels checked, %d moved' % (len([k for k in new if k in old]), len(bad)))
sys.exit(1 if bad else 0)
PY
