"""Print the text screens in an XRoar CoCo 3 snapshot (128K or 512K RAM).

usage: snapscreen.py SNAPSHOT
Finds RAM as the block of 512K (or 128K) whose $70400 screen holds text.
"""
import sys


def vdg(c):
    v = c & 0x7f
    return chr(v + 0x40) if v < 0x20 else chr(v - 0x40) if v >= 0x60 else chr(v)


d = open(sys.argv[1], 'rb').read()
best = None
for size in (0x80000, 0x20000):
    for base in range(0, len(d) - size + 1):
        if len(d) - base < size:
            break
        s = d[base + size - 0x10000 + 0x0400:][:512]
        txt = sum(1 for c in s if 0x41 <= (c & 0x7f) <= 0x5a or (c & 0x7f) == 0x60)
        if best is None or txt > best[0]:
            best = (txt, base, size)
    if best and best[0] > 100:
        break
_, base, size = best
top = base + size - 0x10000          # physical $70000 (block $38)
print('-- 32 column screen --')
s = d[top + 0x400:top + 0x600]
for r in range(16):
    print(''.join(vdg(c) for c in s[r * 32:r * 32 + 32]).rstrip())
print('-- 40/80 column screen --')
t = d[top - 0x4000:top - 0x4000 + 80 * 24 * 2]   # physical $6C000
for w in (40, 80):
    rows = [''.join(chr(t[(r * w + i) * 2]) if 32 <= t[(r * w + i) * 2] < 127 else ' '
                    for i in range(w)).rstrip() for r in range(24)]
    if sum(len(x) for x in rows) > 20:
        print('\n'.join(rows))
        break
