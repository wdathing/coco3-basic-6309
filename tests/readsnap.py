"""Print the results a test program left in a CoCo 3 snapshot.

The program writes "RSLT" then its results as text, ended by "/", at $7000.
Results are space-separated NAME=VALUE pairs; ERR=n LINE=n reports a BASIC
error caught by ON ERR GOTO.  run-bas.sh writes "BASE" there before RUN, so
when a program stops without results, the text screens are printed instead.
"""
import sys


def vdg_char(c):
    v = c & 0x7f
    if v < 0x20:
        return chr(v + 0x40)
    if v >= 0x60:
        return chr(v - 0x40)
    return chr(v)


d = open(sys.argv[1], 'rb').read() if len(sys.argv) > 1 else b''
i = d.rfind(b'RSLT')
if i >= 0:
    j = d.find(b'/', i)
    print(d[i + 4:j].decode('ascii', 'replace').strip())
    sys.exit(0)
print('NORESULT')
i = d.rfind(b'BASE')
if i < 0:
    sys.exit(1)
base = i - 0x77000
s32 = d[base + 0x70400:base + 0x70600]
print('-- 32 column screen --')
for r in range(16):
    print(''.join(vdg_char(c) for c in s32[r * 32:r * 32 + 32]).rstrip())
s80 = d[base + 0x6c000:base + 0x6c000 + 80 * 24 * 2]
if any(65 <= c <= 90 for c in s80[::2]):
    print('-- 80 column screen --')
    for r in range(24):
        row = s80[r * 160:r * 160 + 160:2]
        print(''.join(chr(c) if 32 <= c < 127 else '.' for c in row).rstrip())
sys.exit(1)
