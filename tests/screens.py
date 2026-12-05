"""Hash the screens and graphics memory in a CoCo 3 snapshot.

usage: screens.py SNAPSHOT [-v]
RAM is found through the "RSLT" marker left at $7000 (physical $77000).
Prints one line per area: the 32 column screen, the 80 column screen, the
Extended BASIC graphics pages and the HSCREEN hi-res screen.  -v also shows the 32 column screen.
"""
import hashlib
import sys



def vdg_char(c):
    v = c & 0x7f
    if v < 0x20:
        return chr(v + 0x40)
    if v >= 0x60:
        return chr(v - 0x40)
    return chr(v)


d = open(sys.argv[1], 'rb').read()
i = d.rfind(b'RSLT')
if i < 0:
    sys.exit('no RSLT marker')
base = i - 0x77000
areas = [
    ('text32', 0x70400, 0x200),
    ('text80', 0x6c000, 80 * 24 * 2),
    ('pmode', 0x70e00, 0x1800),
    ('hscreen', 0x60000, 160 * 192),
]
for name, addr, size in areas:
    print(name, hashlib.sha1(d[base + addr:base + addr + size]).hexdigest())
if '-v' in sys.argv:
    s = d[base + 0x70400:base + 0x70600]
    for r in range(16):
        print('|' + ''.join(vdg_char(c) for c in s[r * 32:r * 32 + 32]))
