"""Character grids for hand-drawn icons (round 3). One character per pixel,
named by GRID_LEGEND below; '.' is clear (the renderer outlines it when it
touches a pixel, if the spec asks for an outline) and ',' is clear and never
outlined (a hole or a gap that must stay open, 8.2).

  1-8  N1 Ink .. N8 Candle        a-f  W1 Char .. W6 Straw
  A-F  F1 Wine .. F6 Spark        g-l  C1 Deep .. C6 Ice
  m n o  L1 Moss dark, L2, L3     p q r  A1 Arcane deep, A2, A3
  G-L  H1 .. H6 (Hearthlight)     M-R  V1 .. V6 (Velvet)
  S-X  T1 .. T6 (Drowned Teal)

Usage: grid.py dump icon.png   prints the icon as a grid to paste and edit."""
import sys, os
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from common import NAMES, HEX

GRID_LEGEND = {}
for i in range(8):
    GRID_LEGEND[str(i + 1)] = "N%d" % (i + 1)
for i, ch in enumerate("abcdef"):
    GRID_LEGEND[ch] = "W%d" % (i + 1)
for i, ch in enumerate("ABCDEF"):
    GRID_LEGEND[ch] = "F%d" % (i + 1)
for i, ch in enumerate("ghijkl"):
    GRID_LEGEND[ch] = "C%d" % (i + 1)
for i, ch in enumerate("mno"):
    GRID_LEGEND[ch] = "L%d" % (i + 1)
for i, ch in enumerate("pqr"):
    GRID_LEGEND[ch] = "A%d" % (i + 1)
for i, ch in enumerate("GHIJKL"):
    GRID_LEGEND[ch] = "H%d" % (i + 1)
for i, ch in enumerate("MNOPQR"):
    GRID_LEGEND[ch] = "V%d" % (i + 1)
for i, ch in enumerate("STUVWX"):
    GRID_LEGEND[ch] = "T%d" % (i + 1)
ID_TO_CH = {v: k for k, v in GRID_LEGEND.items()}


def dump(img):
    rows = []
    for y in range(img.shape[0]):
        r = ""
        for x in range(img.shape[1]):
            if img[y, x, 3] == 0:
                r += "."
            else:
                hx = "%02X%02X%02X" % tuple(int(v) for v in img[y, x, :3])
                r += ID_TO_CH.get(NAMES.get(hx, "?"), "?")
        rows.append(r)
    return rows


if __name__ == "__main__":
    if sys.argv[1] == "dump":
        for p in sys.argv[2:]:
            im = np.array(Image.open(p).convert("RGBA"))
            print("# " + os.path.basename(p))
            for r in dump(im):
                print('"%s",' % r)


def edit(rows, changes):
    """Copy of rows with changes {char: [(x, y), ...]} applied."""
    g = [list(r) for r in rows]
    for ch, pts in changes.items():
        for (x, y) in pts:
            g[y][x] = ch
    return ["".join(r) for r in g]
