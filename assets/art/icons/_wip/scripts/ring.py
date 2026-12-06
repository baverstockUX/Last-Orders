"""Observations on how an icon holds up on the dark slots (never verdicts).
ring: the share of the first ring of fill inside the outer Ink outline
(opaque non-Ink pixels 4-adjacent to an outer outline pixel) whose WCAG
contrast against Soot N2 is 3:1 or more. fill: the same share over every
non-Ink pixel. interior_ink: Ink pixels with no transparent 4-neighbour
(interior lines or Ink-filled holes, 8.2). Usage: ring.py png [png ...]"""
import sys, os
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from common import NAMES

N4 = ((0, -1), (-1, 0), (0, 1), (1, 0))


def lum(c):
    v = []
    for ch in c[:3]:
        s = ch / 255.0
        v.append(s / 12.92 if s <= 0.04045 else ((s + 0.055) / 1.055) ** 2.4)
    return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]


def contrast(a, b):
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


SOOT = (0x1C, 0x16, 0x22)
UMBRA = (0x2E, 0x25, 0x36)
INK = (0x0E, 0x0A, 0x12)


def measure(img, bg=SOOT):
    h, w = img.shape[:2]
    op = img[..., 3] > 0
    def is_ink(x, y):
        return op[y, x] and tuple(int(v) for v in img[y, x, :3]) == INK
    def clear(x, y):
        return not (0 <= x < w and 0 <= y < h) or not op[y, x]
    outer = set()
    for y in range(h):
        for x in range(w):
            if is_ink(x, y) and any(clear(x + dx, y + dy) for dx, dy in N4):
                outer.add((x, y))
    ring, fill, interior = [], [], 0
    for y in range(h):
        for x in range(w):
            if not op[y, x]:
                continue
            if is_ink(x, y):
                if (x, y) not in outer:
                    interior += 1
                continue
            ok = contrast(tuple(int(v) for v in img[y, x, :3]), bg) >= 3.0
            fill.append(ok)
            if any((x + dx, y + dy) in outer for dx, dy in N4):
                ring.append(ok)
    cols = len(set(tuple(int(v) for v in img[y, x, :3]) for y in range(h) for x in range(w) if op[y, x]))
    return {
        "ring": (sum(ring) / len(ring)) if ring else 1.0,
        "fill": (sum(fill) / len(fill)) if fill else 1.0,
        "interior_ink": interior,
        "colours": cols,
    }


if __name__ == "__main__":
    rows = []
    for p in sys.argv[1:]:
        im = np.array(Image.open(p).convert("RGBA"))
        m = measure(im)
        rows.append((m["ring"], os.path.basename(p), m))
    rows.sort()
    for r, name, m in rows:
        print("%-52s ring %3d%%  fill %3d%%  interior Ink %3d  colours %2d" % (name, 100 * m["ring"], 100 * m["fill"], m["interior_ink"], m["colours"]))
