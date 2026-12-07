"""Mean luminance of back wall, floor top edge and hero region in the
before/after evidence shots (1280 x 720, 2 screen px per game px).
Run: python3 measure.py  (from this folder; needs Pillow)."""
import os
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SHOTS = ["act1_fight", "act2_fight", "act3_fight", "act1_elite", "act1_boss"]
WALL = (60, 130, 500, 250)      # upper back wall, clear of HUD, banner and pools
HERO = (56, 562, 104, 656)      # the Newcomer at the entry door
EDGE_ROWS = range(652, 664)     # floor top edge: brightest 2 px row band here
EDGE_X = (120, 1160)


def luma(px):
    r, g, b = px[:3]
    return (0.299 * r + 0.587 * g + 0.114 * b) / 255.0


def mean_box(img, box):
    x0, y0, x1, y1 = box
    vals = [luma(img.getpixel((x, y))) for y in range(y0, y1) for x in range(x0, x1)]
    return sum(vals) / len(vals)


def edge(img):
    best = 0.0
    for y in EDGE_ROWS:
        vals = [luma(img.getpixel((x, y))) for x in range(*EDGE_X)]
        best = max(best, sum(vals) / len(vals))
    return best


print("| Shot | Wall before | Wall after | Edge before | Edge after | Hero before | Hero after |")
print("|:-|-:|-:|-:|-:|-:|-:|")
for s in SHOTS:
    row = []
    for kind in ("before", "after"):
        img = Image.open(os.path.join(HERE, "%s_%s.png" % (kind, s))).convert("RGB")
        row.append((mean_box(img, WALL), edge(img), mean_box(img, HERO)))
    b, a = row
    print("| %s | %.3f | %.3f | %.3f | %.3f | %.3f | %.3f |" % (s, b[0], a[0], b[1], a[1], b[2], a[2]))
