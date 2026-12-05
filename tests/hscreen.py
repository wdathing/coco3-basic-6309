"""Render the HSCREEN 2 (320x192x16) screen from a CoCo 3 snapshot.

usage: hscreen.py SNAPSHOT [OUT.png]
Prints the SHA-1 of the screen memory, for comparing ROMs, and writes a PNG
if asked.  RAM is located through the "RSLT" marker run-bas.sh programs leave
at $7000, which is physical $77000 with the default MMU setup.
"""
import hashlib
import sys

d = open(sys.argv[1], 'rb').read()
i = d.rfind(b'RSLT')
if i < 0:
    sys.exit('no RSLT marker')
base = i - 0x77000
scr = d[base + 0x60000:base + 0x60000 + 160 * 192]
print(hashlib.sha1(scr).hexdigest())
if len(sys.argv) > 2:
    from PIL import Image
    # A fixed palette: colour numbers are what matter for checking.
    pal = [(0, 0, 0), (0, 0, 255), (0, 255, 0), (0, 255, 255),
           (255, 0, 0), (255, 0, 255), (255, 255, 0), (255, 255, 255),
           (128, 128, 128), (0, 0, 128), (0, 128, 0), (0, 128, 128),
           (128, 0, 0), (128, 0, 128), (128, 128, 0), (192, 192, 192)]
    img = Image.new('RGB', (320, 192))
    px = img.load()
    for y in range(192):
        for x in range(160):
            b = scr[y * 160 + x]
            px[2 * x, y] = pal[b >> 4]
            px[2 * x + 1, y] = pal[b & 15]
    img.resize((640, 384), Image.NEAREST).save(sys.argv[2])
