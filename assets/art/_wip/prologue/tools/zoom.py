"""Crop and nearest-upscale a region of a PNG for inspection (wip helper).
Usage: python3 tools/zoom.py in.png x0 y0 x1 y1 scale out.png"""
import sys
from PIL import Image
p, x0, y0, x1, y1, s, out = sys.argv[1], *map(int, sys.argv[2:7]), sys.argv[7]
im = Image.open(p).convert("RGBA").crop((x0, y0, x1, y1))
bg = Image.new("RGBA", im.size, (255, 0, 255, 255)); bg.alpha_composite(im)
bg.resize((im.width * s, im.height * s), Image.NEAREST).save(out)
