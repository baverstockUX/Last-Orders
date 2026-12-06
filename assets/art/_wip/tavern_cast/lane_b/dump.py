#!/usr/bin/env python3
"""Print a sprite cell as palette letters (cast_common.PAL) for study and
hand editing: dump.py PNG CELL_W FRAME [x0 x1 y0 y1]."""
import sys
import os
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cast_common import PAL  # noqa: E402

INV = {}
for k, v in PAL.items():
    INV.setdefault(v.upper(), k)
im = Image.open(sys.argv[1]).convert("RGBA")
cw = int(sys.argv[2]); f = int(sys.argv[3])
c = im.crop((f * cw, 0, f * cw + cw, im.height))
x0, x1, y0, y1 = (int(a) for a in sys.argv[4:8]) if len(sys.argv) > 7 else (0, cw, 0, im.height)
print("    " + "".join(str((x // 10) % 10) for x in range(x0, x1)))
print("    " + "".join(str(x % 10) for x in range(x0, x1)))
for y in range(y0, y1):
    row = ""
    for x in range(x0, x1):
        r, g, b, a = c.getpixel((x, y))
        row += "." if a == 0 else INV.get(f"{r:02X}{g:02X}{b:02X}", "?")
    print(f"{y:3d} {row}")
