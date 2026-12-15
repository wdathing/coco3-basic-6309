#!/bin/sh
# Check that every label in Color, Extended and Super Extended BASIC (cb.asm,
# ecb.asm, secb.asm) is at the same address as in the stock ROM: Disk BASIC and
# programs call into them. CMOC's library, for one, calls into the middle of
# Super Extended BASIC routines (width() calls $F643, inside WIDTH), so the
# bytes at those addresses are checked against the stock ROM too.
# usage: tests/layout.sh [LISTING]   (default: src/coco3-6309.lst)
dir=$(dirname "$0")
python3 -I - "${1:-$dir/../src/coco3-6309.lst}" "$dir/../extbas20.lst" "$dir/../bas20.lst" "$dir/../supbas20.lst" <<'PY'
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
# Super Extended BASIC's resident part, $E000 up. Its start-up code at $C000 is
# overwritten by the disk ROM, so nothing can call it. Data that only its own
# code reads was free to move: the banner strings and the command dispatch
# table (moved to make room for SPEED).
MOVABLE = {'COMDIS20', 'DISK20MS', 'DISK21MS', 'MWAREMS', 'SE313'}
for k, v in labels(sys.argv[1], ('secb.asm',)).items():
    if 'E000' <= v < 'FE00' and k not in MOVABLE:
        new[k] = v
old = {}
for p in sys.argv[2:]:
    old.update(labels(p))
# (a label named for its address, like LA0CE, is where its name says)
bad = [(k, old[k], new[k]) for k in sorted(new)
       if k in old and old[k] != new[k] and k != 'L' + new[k]]
for b in bad:
    print('moved: %s %s -> %s' % b)
print('layout: %d labels checked, %d moved' % (len([k for k in new if k in old]), len(bad)))
# Addresses CMOC's library calls (cmoc stdlib: width, cls, hset, hscreen,
# locate): the code there must be stock's.
import os
rom = os.path.join(os.path.dirname(sys.argv[1]), 'coco3-6309.rom')
stock = os.path.join(os.path.dirname(sys.argv[4]), 'coco3.rom')
diff = []
if os.path.exists(rom) and os.path.exists(stock):
    a, b = open(rom, 'rb').read(), open(stock, 'rb').read()
    for addr, n in ((0xF643, 15), (0xF6B8, 8), (0xE73B, 8), (0xE785, 3), (0xE69C, 8), (0xF8F7, 8)):
        if a[addr - 0x8000:addr - 0x8000 + n] != b[addr - 0x8000:addr - 0x8000 + n]:
            diff.append(addr)
    for d in diff:
        print('cmoc: code at $%04X differs from stock' % d)
    print('cmoc: %d entry points checked, %d differ' % (6, len(diff)))
    # Bytes programs PEEK to see whether they have patched the ROM themselves:
    # BASIC PAC-MAN takes 16 at $E649 (Spectral's PALETTE fix) to mean it has.
    marks = []
    for addr, n in ((0xE648, 2),):
        if a[addr - 0x8000:addr - 0x8000 + n] != b[addr - 0x8000:addr - 0x8000 + n]:
            marks.append(addr)
            print('marker: byte at $%04X differs from stock' % addr)
    diff += marks
sys.exit(1 if bad or diff else 0)
PY
