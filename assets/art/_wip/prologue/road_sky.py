#!/usr/bin/env python3
"""The road's static backdrop (opening-story.md Scene 3; round 2 fixes from
production/qa/evidence/prologue/critics/round1, items 5 and 6).

Two 640 x 360 frames with the SAME layout, so the game can cut from one to
the other in a single frame at the last stone:
- bg_prologue-road-sky_640x360.png: dusk. The sky is the round 1 generation
  (raw/roadfar_97ueaalaeFddskFsVBzP.png) through scenepix, lifted 30 px so
  the ground band takes about 30% of the frame, and its afterglow recoloured
  off the hostile Ember red F3 and the sparse Blood F2: F3 to Dark oak W2,
  F2 to Wine F1, Tan W4 to Oak W3 (W3 stays only as the thin rim at the sun
  line). The generated hills are replaced by one hand-drawn distant ridge
  (Slate with a Dusk lip and a ruined wall). Round 3: everything nearer
  (the mid ridge, the near hill, the field and hedgerows, the trees) moved
  into the scrolling far layer, bg_prologue-road-far_640x120.png
  (road_far.py), drawn with its bottom at y 300 and scrolling at 0.35.
- bg_prologue-road-sky-wet_640x360.png: the same frame after the rain cuts
  in: no afterglow (every warm sky pixel goes to Umbra or Slate), cloud
  values down one step, the ridge one step darker. The only warm thing left on
  the road is the far light (prop_prologue-farlight.png), faded in by the
  game.

Far layer: no pixel above Dusk N4 except the sun-line rim (bible 4.5).
Deterministic. Usage: python3 road_sky.py
"""
import math
import os
import random
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tools"))
from pal import rgba, RGB, NAME, sweep  # noqa: E402
NAME_OF = NAME

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "asset-pipeline"))
import scenepix  # noqa: E402
from PIL import Image  # noqa: E402

RAW = os.path.join(HERE, "raw", "roadfar_97ueaalaeFddskFsVBzP.png")
OUT = os.path.abspath(os.path.join(HERE, "..", "..", "scenes", "prologue"))
W, H = 640, 360
LIFT = 30

DUSK_SKY = {"F3": "W2", "F2": "F1", "W4": "W3"}
WET_SKY = {"N4": "N3", "N3": "C2", "F1": "C2", "F2": "C2", "F3": "N3", "W2": "N3", "W3": "N3", "W4": "N3",
           "C2": "C2", "C1": "C1", "N2": "N2", "N1": "N1"}


def pnoise(x, seed, terms):
    r = random.Random(seed)
    v = tot = 0.0
    for k, amp in terms:
        v += amp * math.sin(2 * math.pi * x / k + r.random() * 6.283)
        tot += amp
    return v / tot


def ridges():
    """Crest rows of the three ridges per column (not tileable: the backdrop
    is static)."""
    far = [int(round(194 + 12 * pnoise(x, 1, ((420, 1), (170, 0.6), (61, 0.25))))) for x in range(W)]
    mid = [int(round(222 + 13 * pnoise(x, 2, ((360, 1), (140, 0.5), (47, 0.3), (19, 0.12))))) for x in range(W)]
    near = [int(round(249 + 8 * pnoise(x, 3, ((300, 1), (110, 0.5), (37, 0.25), (13, 0.15))))) for x in range(W)]
    # Thorn bushes on the near crest: rounded humps 3 to 6 px tall.
    r = random.Random(4)
    x = 0
    while x < W:
        x += r.randint(22, 70)
        bw, bh = r.randint(7, 16), r.randint(3, 6)
        for i in range(bw):
            if 0 <= x + i < W:
                hump = int(round(bh * math.sin(math.pi * (i + 0.5) / bw) ** 0.6))
                near[x + i] = min(near[x + i], near[x + i] - hump)
    return far, mid, near


def sky_base():
    img, _ = scenepix.process(RAW, W, H, layer="full")
    a = np.asarray(img).copy()
    b = np.zeros_like(a)
    b[:H - LIFT] = a[LIFT:]
    b[H - LIFT:] = rgba("N2")
    untree(b)
    return b


def untree(a, x0=26, x1=102, y0=138, y1=205):
    """Round 3: take out the generator's bare tree on the left hill (critic
    A: no near-looking tree may stay glued to the static sky). Each tree
    pixel (Ink, Soot, or Umbra inside the afterglow) takes the colour of the
    nearest non-tree pixel in its row; the bands run level, so the sky and
    the hill close over it."""
    dark = [RGB[k] for k in ("N1", "N2")]
    for y in range(y0, y1):
        row = [tuple(a[y, x, :3]) for x in range(W)]
        sky_row = y < 172
        def is_tree(c):
            return c in dark or (sky_row and c == RGB["N3"])
        for x in range(x0, x1):
            if not is_tree(row[x]):
                continue
            for d in range(1, 60):
                for xx in (x - d, x + d):
                    if 0 <= xx < W and not (x0 <= xx < x1 and is_tree(row[xx])) and not is_tree(row[xx]):
                        a[y, x] = rgba(NAME_OF[row[xx]])
                        break
                else:
                    continue
                break
    # The tree's ghost in Deep on the hill above the treeline goes to Slate.
    for y in range(172, 186):
        for x in range(x0, 84):
            if tuple(a[y, x, :3]) == RGB["C1"]:
                a[y, x] = rgba("C2")


def recolour(a, mapping):
    ms = {k: np.all(a[..., :3] == RGB[k], -1) for k in mapping}
    for k, v in mapping.items():
        a[ms[k]] = rgba(v)


def paint_ridges(a, wet):
    """Round 3: the static frame keeps only the most distant ridge (a Slate
    line with a Dusk lip and a ruined wall). Everything nearer (the mid
    ridge, the near hill, the field and its hedgerows, the trees) is in the
    scrolling far layer (road_far.py), so it moves against the sky."""
    far = ridges()[0]
    body, lip = ("C1", "C2") if wet else ("C2", "N4")
    for x in range(W):
        a[far[x]:, x] = rgba(body)
        a[far[x], x] = rgba(lip)
    # A ruined wall on the far ridge, left.
    for x in range(40, 70):
        if (x // 5) % 3 != 2:
            hh = 3 + (x * 7 % 3)
            a[far[x] - hh:far[x], x] = rgba(body)
    return a


def build(wet):
    a = sky_base()
    recolour(a, DUSK_SKY)
    if wet:
        recolour(a, WET_SKY)
    paint_ridges(a, wet)
    return sweep(a, passes=3)


def main():
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(build(False), "RGBA").save(os.path.join(OUT, "bg_prologue-road-sky_640x360.png"))
    Image.fromarray(build(True), "RGBA").save(os.path.join(OUT, "bg_prologue-road-sky-wet_640x360.png"))


if __name__ == "__main__":
    main()
