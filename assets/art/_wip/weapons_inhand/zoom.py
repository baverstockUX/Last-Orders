"""Zoomed, gridded crops of frames for hand inspection: zoom.py out.png anim:i[,anim:i...] [x0 y0 x1 y1] [src_dir]"""
import sys, os, json
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
out, sel = sys.argv[1], sys.argv[2].split(",")
x0, y0, x1, y1 = map(int, sys.argv[3:7]) if len(sys.argv) > 6 else (24, 8, 120, 80)
src = sys.argv[7] if len(sys.argv) > 7 else os.path.join(ROOT, "assets/art/sprites/newcomer")
spec = json.load(open(os.path.join(src, "sprite.json")))
Z = 8
tiles = []
for s in sel:
    a, i = s.split(":"); i = int(i)
    im = Image.open(os.path.join(src, spec["anims"][a]["file"])).convert("RGBA").crop((i * 128 + x0, y0, i * 128 + x1, y1))
    bg = Image.new("RGBA", im.size, (40, 36, 44, 255)); bg.alpha_composite(im)
    big = bg.resize((im.width * Z, im.height * Z), Image.NEAREST)
    d = ImageDraw.Draw(big)
    for gx in range(x0, x1):
        if gx % 4 == 0:
            d.line([((gx - x0) * Z, 0), ((gx - x0) * Z, big.height)], fill=(80, 80, 90) if gx % 8 else (130, 130, 150))
            if gx % 8 == 0: d.text(((gx - x0) * Z + 1, 1), str(gx), fill=(255, 255, 0))
    for gy in range(y0, y1):
        if gy % 4 == 0:
            d.line([(0, (gy - y0) * Z), (big.width, (gy - y0) * Z)], fill=(80, 80, 90) if gy % 8 else (130, 130, 150))
            if gy % 8 == 0: d.text((1, (gy - y0) * Z + 1), str(gy), fill=(0, 255, 255))
    d.text((big.width - 70, big.height - 12), s, fill=(255, 128, 0))
    tiles.append(big)
cols = 2 if len(tiles) > 1 else 1
rows = (len(tiles) + cols - 1) // cols
W, H = tiles[0].size
sheet = Image.new("RGBA", (W * cols + 4 * cols, H * rows + 4 * rows), (0, 0, 0, 255))
for k, t in enumerate(tiles):
    sheet.paste(t, ((k % cols) * (W + 4), (k // cols) * (H + 4)))
sheet.save(out)
print(sheet.size)
