"""Quick 4x preview of the chamber props over a plain cavity (iteration aid)."""
import sys

from PIL import Image

import pix
import props

act = int(sys.argv[1]) if len(sys.argv) > 1 else 1
out = sys.argv[2] if len(sys.argv) > 2 else "/tmp/map_shots/props_preview.png"
cols = pix.act_colours(act)
cav = {1: (0x2a, 0x1c, 0x22), 2: (0x14, 0x20, 0x33), 3: (0x26, 0x12, 0x26)}[act]
tiles = []
for name, fn in props.PROPS.items():
    for v in ("lit", "spent"):
        tiles.append(fn(v).image(act))
tiles.append(props.boss("lit", act).image(act))
tiles.append(props.boss("spent", act).image(act))
tiles.append(props.final("lit").image(act))
tiles.append(props.final("spent").image(act))
W = 6 + sum(t.width + 6 for t in tiles[:12])
sheet = Image.new("RGBA", (max(W, 2 * 134 + 2 * 70 + 30), 36 + 76 + 24), cav + (255,))
x = 4
for t in tiles[:12]:
    sheet.alpha_composite(t, (x, 4))
    x += t.width + 6
x = 4
for t in tiles[12:]:
    sheet.alpha_composite(t, (x, 46 + (76 - t.height)))
    x += t.width + 6
sheet = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
sheet.save(out)
print(out, sheet.size)
