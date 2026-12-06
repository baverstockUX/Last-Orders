"""Observations on rendered icons (never verdicts): colours used, the gilded
trio (Gold F5, Spark F6 and Candle N8 together), Ember red F3 pixels,
non-Ink pixels on the canvas border (an outline cut by the edge), and
single-pixel specks (a colour with no same-colour 8-neighbour, Ink and
transparency excluded)."""
import numpy as np
from common import NAMES

TRIO = {"F5", "F6", "N8"}
N8 = ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1))


def ids(img):
    h, w = img.shape[:2]
    out = {}
    for y in range(h):
        for x in range(w):
            if img[y, x, 3]:
                out[(x, y)] = NAMES.get("%02X%02X%02X" % tuple(int(v) for v in img[y, x, :3]), "??")
    return out


def census(img):
    h, w = img.shape[:2]
    px = ids(img)
    used = sorted(set(px.values()))
    edge = sorted((x, y) for (x, y), c in px.items() if c != "N1" and (x in (0, w - 1) or y in (0, h - 1)))
    specks = 0
    for (x, y), c in px.items():
        if c == "N1":
            continue
        if not any(px.get((x + dx, y + dy)) == c for dx, dy in N8):
            specks += 1
    xs = [p[0] for p in px]; ys = [p[1] for p in px]
    return {
        "colours": len(used),
        "used": used,
        "trio": TRIO <= set(used),
        "f3": sum(1 for c in px.values() if c == "F3"),
        "edge": edge,
        "specks": specks,
        "bbox": (max(xs) - min(xs) + 1, max(ys) - min(ys) + 1) if px else (0, 0),
        "ramps": sorted(set(c[0] for c in used if c[0] in "HMTV")),
    }
