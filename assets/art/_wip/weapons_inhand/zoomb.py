"""Zoom frames of the built preview: zoomb.py out wid:anim:i,... x0 y0 x1 y1"""
import sys, os
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build
from detect import frames
spec, fr = frames()
out, sel = sys.argv[1], sys.argv[2].split(",")
x0, y0, x1, y1 = map(int, sys.argv[3:7])
Z = 7
tiles = []
for s in sel:
    wid, an, i = s.split(":"); i = int(i)
    b, j, ex = build.RECIPES[wid][an][i]
    f = build.draw(wid, b, j, fr[b][j], ex)
    im = Image.fromarray(f).crop((x0, y0, x1, y1))
    bg = Image.new("RGBA", im.size, (40, 36, 44, 255)); bg.alpha_composite(im)
    big = bg.resize((im.width * Z, im.height * Z), Image.NEAREST)
    ImageDraw.Draw(big).text((3, 3), s, fill=(255, 160, 0))
    tiles.append(big)
cols = 3
W, H = tiles[0].size
rows = (len(tiles) + cols - 1) // cols
sheet = Image.new("RGBA", ((W + 4) * cols, (H + 4) * rows))
for k, t in enumerate(tiles):
    sheet.paste(t, ((k % cols) * (W + 4), (k // cols) * (H + 4)))
sheet.save(out)
