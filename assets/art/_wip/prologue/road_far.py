#!/usr/bin/env python3
"""The road's scrolling far layer (round 3, structural decision 1; critic A
round 2 item 5 fix 1 and fix 2, item 6 fix 3).

Two 640 x 120 layers, tileable horizontally, drawn in game with their bottom
edge at y 300 (so row r here is screen y 180 + r) and scrolling at 0.35
times the camera. The near strip (top at y 296) covers the bottom 4 rows.
Above the mid ridge the layer is transparent, so the static sky and its
distant ridge show through.

- bg_prologue-road-far_640x120.png: dusk. A mid Umbra ridge with a broken
  Dusk lip and gallows-thin trees; a near Soot hill with thorn humps; below
  it a patchwork of fields (Moss dark pasture, Char plough with slanting
  Soot furrows) divided by Ink hedgerows that follow the hill's curve, with
  gaps, gates, hedgerow trees and slanting cross hedges, so the band does
  not read as level stripes.
- bg_prologue-road-far-wet_640x120.png: the same layout after the rain cuts
  in. One step darker, no warm pixel; the plough furrows hold water (Slate),
  and a 1 px Slate sheen lies on the hedgerow tops and the crest.

Value cap (bible 4.5): nothing above Dusk N4. The far light
(prop_prologue-farlight.png) sits on this layer's mid ridge at a flat
shoulder: FARLIGHT_X and FARLIGHT_BASE below (printed on build).
Deterministic. Usage: python3 road_far.py
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tools"))
from pal import canvas, put, rgba, sweep  # noqa: E402

OUT = os.path.abspath(os.path.join(HERE, "..", "..", "scenes", "prologue"))
W, H = 640, 120
# A flat shoulder on the mid ridge where the far light stands: its crest
# row is MID_SHOULDER for x in [FARLIGHT_X - 6, FARLIGHT_X + 54).
FARLIGHT_X = 470
MID_SHOULDER = 41
# The far light's bottom row lands on this far-layer row (2 rows into the
# ridge, so its hump merges with the crest).
FARLIGHT_BASE = MID_SHOULDER + 2
# Round 5: rows from LOW down (screen y 272 on) lie right behind the prop
# line: one field value and quiet hedges only.
LOW = 97


def pn(x, seed, terms):
    """Periodic smooth noise (period W) in about -1..1; terms are (cycles
    per tile, amplitude)."""
    r = random.Random(seed)
    v = tot = 0.0
    for k, amp in terms:
        v += amp * math.sin(2 * math.pi * k * x / W + r.random() * 6.283)
        tot += amp
    return v / tot


def smoothstep(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def crests():
    mid = []
    for x in range(W):
        y = 47 + 8 * pn(x, 2, ((1, 1), (3, 0.55), (7, 0.3), (17, 0.12)))
        # Flatten into the far light's shoulder with smooth shoulders.
        d = 0.0
        if FARLIGHT_X - 6 <= x < FARLIGHT_X + 54:
            d = 1.0
        elif FARLIGHT_X - 30 <= x < FARLIGHT_X - 6:
            d = smoothstep((x - (FARLIGHT_X - 30)) / 24.0)
        elif FARLIGHT_X + 54 <= x < FARLIGHT_X + 78:
            d = 1 - smoothstep((x - (FARLIGHT_X + 54)) / 24.0)
        mid.append(int(round(y * (1 - d) + MID_SHOULDER * d)))
    near = [int(round(71 + 6 * pn(x, 3, ((1, 1), (2, 0.6), (5, 0.3), (13, 0.15))))) for x in range(W)]
    smooth = [71 + 6 * pn(x, 3, ((1, 1), (2, 0.6))) for x in range(W)]
    # Thorn humps on the near crest: rounded, 3 to 6 px tall.
    r = random.Random(4)
    x = 0
    while x < W - 30:
        x += r.randint(26, 74)
        bw, bh = r.randint(7, 15), r.randint(3, 6)
        for i in range(bw):
            hump = int(round(bh * math.sin(math.pi * (i + 0.5) / bw) ** 0.6))
            xx = (x + i) % W
            near[xx] = near[xx] - hump
    # A far wood on the mid ridge: a run of rounded crowns, Soot-dark
    # against the ridge's Umbra (dry) as one massed silhouette.
    wood = np.zeros(W, int)
    r = random.Random(6)
    x = 150
    while x < 236:
        cw = r.randint(5, 9)
        ch = r.randint(3, 6)
        for i in range(cw):
            hump = int(round(ch * math.sin(math.pi * (i + 0.5) / cw) ** 0.5))
            wood[x + i] = max(wood[x + i], hump)
        x += r.randint(3, 6)
    return mid, near, smooth, wood


def build(wet):
    mid, near, smooth, wood = crests()
    a = canvas(W, H)
    C = dict(
        mid=("N2", "N3") if wet else ("N3", "N4"),       # body, lip
        near="N1" if wet else "N2",
        pasture=("N2", "C1") if wet else ("L1", "N2"),    # body, dark tuft
        plough=("N2", "C2") if wet else ("W1", "N2"),     # body, furrow
        rough=("N1", "N2") if wet else ("N2", "L1"),
        hedge="N1" if wet else "N2",
        tree="N1",
        low=("N1", "N2") if wet else ("N2", "N3"),        # field, hedge
        hedge_top="C2" if wet else "L1",
        wood="N1" if wet else "N2",
    )
    # Mid ridge with a broken lit lip.
    for x in range(W):
        a[mid[x]:, x] = rgba(C["mid"][0])
        if pn(x, 9, ((9, 1), (23, 0.6))) > -0.2:
            a[mid[x], x] = rgba(C["mid"][1])
            a[mid[x], (x + 1) % W] = rgba(C["mid"][1])
    # The far wood: crowns above the crest, the same body under them.
    for x in range(W):
        if wood[x]:
            a[mid[x] - wood[x]:mid[x] + 3, x] = rgba(C["wood"])
    # Gallows-thin trees on the mid ridge (2 px trunks, limbs bent left by
    # the wind), away from the far light's shoulder.
    for (tx, hgt, lean) in ((38, 20, -2), (130, 15, -1), (262, 18, -2), (371, 13, -1), (590, 17, -2)):
        base = mid[tx] + 1
        col = C["mid"][0]
        for t in range(hgt):
            x = tx + (lean * t) // hgt
            a[base - t, x % W] = rgba(col)
            a[base - t, (x + 1) % W] = rgba(col)
        for (f, ln, d) in ((0.55, 6, -1), (0.8, 5, 1), (0.4, 4, -1)):
            y = base - int(hgt * f)
            x = tx + (lean * int(hgt * f)) // hgt
            for s in range(ln):
                for yy in (y - s // 2, y - s // 2 - 1):
                    a[yy, (x + d * (s + 1)) % W] = rgba(col)
    # Near hill.
    for x in range(W):
        a[near[x]:, x] = rgba(C["near"])
    # Fields below the near crest. Boundaries follow the hill: hedge k at
    # near(x) + off_k + a slow drift, so the lines curve with the land.
    hedges = []
    for k, (off, seed) in enumerate(((9, 31), (22, 32), (36, 33))):
        ys = [int(round(smooth[x] + off + (1.5 + k) * pn(x, seed, ((1, 1), (3, 0.5))) + 0.35 * (smooth[x] - 71) * k))
              for x in range(W)]
        hedges.append(ys)
    top_field = [int(round(smooth[x])) + 5 for x in range(W)]
    # Cross hedges, slanting down the slope (x at the top row, slope dx/dy).
    r = random.Random(41)
    cross = []
    x = 20
    while x < W - 40:
        x += r.randint(200, 280)
        cross.append((x, r.choice((-1, 1)) * r.uniform(0.5, 1.1)))
    # Round 4 (critic A road fix 2, critic B fix 3): each cross hedge is a
    # stepped path, not a ruler line: it holds its x for runs of 2 to 5 rows
    # and then steps sideways by the slope's share (plus or minus 1), so it
    # follows the ground in irregular runs. path[j][y] is its x on row y.
    rp = random.Random(42)
    paths = []
    for (cx, sl) in cross:
        p = {}
        y = min(top_field) - 2
        x_ = float(cx + sl * (y - 80))
        while y < H:
            run = rp.randint(2, 5)
            for _ in range(run):
                if y < H:
                    p[y] = int(round(x_))
                    y += 1
            x_ += sl * run + rp.choice((-1, 0, 0, 1))
        paths.append(p)
    # Field fill: each patch between two hedges and two cross hedges takes
    # pasture or plough by a fixed pattern.
    bands = [top_field] + hedges + [[H] * W]

    def cell(x, y):
        bi = 0
        for i in range(1, len(bands)):
            if y >= bands[i][x]:
                bi = i
        # Round 5: cells are counted on the wrapped tile (a cross hedge
        # past x 640 is drawn at the left), and the cell right of the last
        # boundary is the one left of the first, so no field ends on the
        # seam.
        ci = 0
        if bi in (1, 2, 3):
            ci = sum(1 for p in paths if p[y] % W <= x)
            if ci == len(paths):
                ci = 0
        return bi, ci

    for x in range(W):
        for y in range(top_field[x], H):
            bi, ci = cell(x, y)
            kind = (2, 1, 4, 0, 1)[(bi * 3 + ci * 2) % 5]
            if y >= LOW:
                # Round 5 (critic B road fix 1): the band right behind the
                # prop line takes one field value only.
                a[y, x] = rgba(C["low"][0])
            elif kind == 1:
                # Plough: furrows along the contour (round 4: the slanting
                # furrows read as ramps), every third row below the
                # field's top hedge, in dashes.
                fur = ((y - bands[bi][x]) % 4 == 2) and ((x + 11 * y) % 40) < 26
                a[y, x] = rgba(C["plough"][1] if fur else C["plough"][0])
            elif kind in (2, 4):
                # Lit pasture (Moss dark) with darker tussocks.
                a[y, x] = rgba(C["pasture"][0])
            else:
                # Rough grazing in shadow: Soot with sparse Moss dark tufts.
                a[y, x] = rgba(C["rough"][0])
    # Hedgerows: 2 px Ink with gaps (gates and breaks) and a lit top.
    r = random.Random(43)
    ons = []
    for k, ys in enumerate(hedges):
        on = np.ones(W, bool)
        ons.append(on)
        x = r.randint(0, 40)
        while x < W:
            x += r.randint(50, 150)
            g = r.randint(10, 30)
            for i in range(g):
                on[(x + i) % W] = False
            # A gate: two posts at the gap's ends.
            if r.random() < 0.5:
                for gx in (x, x + g - 1):
                    for yy in range(ys[gx % W] - 2, ys[gx % W] + 1):
                        a[yy, gx % W] = rgba(C["low"][1] if yy >= LOW else C["hedge"])
        for x in range(W):
            if not on[x]:
                continue
            # Round 5 (critic A road fix 2): 1 px, one step darker than
            # the fields (one step lighter, quiet, in the low band), the
            # lit top only on the upper hedges and only in pieces.
            y = ys[x]
            if y >= H:
                continue
            a[y, x] = rgba(C["low"][1] if y >= LOW else C["hedge"])
            if y < LOW and pn(x, 60 + k, ((37, 1), (11, 0.5))) > 0.2:
                a[y - 1, x] = rgba(C["hedge_top"])
    rg = random.Random(44)
    for p in paths:
        # Gaps of 6 to 12 rows (gates, breaks) between segments of 8 to 16.
        on_rows = set()
        y = top_field[0] - 2 + rg.randint(0, 4)
        while y < H:
            seg = rg.randint(8, 16)
            on_rows.update(range(y, y + seg))
            y += seg + rg.randint(6, 12)
        for y in range(top_field[0] - 2, H):
            x = p[y]
            if hedges[0][x % W] <= y and y in on_rows:
                col = rgba(C["low"][1] if y >= LOW else C["hedge"])
                a[y, x % W] = col
                a[y, (x + 1) % W] = col
    # Hedgerow trees: round bushy crowns breaking the lines.
    r = random.Random(47)
    for k, ys in enumerate(hedges[:2]):
        for _ in range(4 - k):
            tx = r.randrange(W)
            rad = r.randint(3, 5) - k
            # Round 4: every crown stands on a stretch of hedge (never in a
            # gap) on a visible trunk of 2 px.
            while ys[tx % W] >= LOW - 2 or not (ons[k][tx % W] and ons[k][(tx - rad - 2) % W] and ons[k][(tx + rad + 2) % W]):
                tx = (tx + 7) % W
            cy = ys[tx] - rad - 2
            for dy in range(-rad - 1, rad + 1):
                for dx in range(-rad - 1, rad + 2):
                    if (dx / (rad + 0.6)) ** 2 + (dy / (rad + 0.2)) ** 2 <= 1:
                        a[cy + dy, (tx + dx) % W] = rgba(C["tree"])
            # Lit top: the upper rim of the crown.
            for dx in range(-rad + 1, rad):
                for dy in range(-rad - 1, rad + 1):
                    if a[cy + dy, (tx + dx) % W, 3] and tuple(a[cy + dy, (tx + dx) % W, :3]) == tuple(rgba(C["tree"])[:3]):
                        a[cy + dy, (tx + dx) % W] = rgba(C["hedge_top"])
                        break
            a[cy + rad: ys[tx] + 1, tx % W] = rgba(C["tree"])
            a[cy + rad: ys[tx] + 1, (tx + 1) % W] = rgba(C["tree"])
            # The trunk's foot spreads into the hedge (1 px each side).
            a[ys[tx] - 1, (tx - 1) % W] = rgba(C["tree"])
            a[ys[tx] - 1, (tx + 2) % W] = rgba(C["tree"])
    # The near hill's field edge catches the last light in tufts (dry).
    for x in range(W):
        if pn(x, 70, ((23, 1), (9, 0.5))) > 0.3:
            y = top_field[x]
            a[y - 1:y + 1, x] = rgba(C["hedge_top"] if not wet else "C1")
    if wet:
        # A 1 px Slate sheen on the crest of the near hill.
        for x in range(W):
            if pn(x, 80, ((31, 1), (13, 0.5))) > 0.2:
                a[near[x], x] = rgba("C1")
    return sweep(a, passes=4, wrap=True)


def main():
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(build(False), "RGBA").save(os.path.join(OUT, "bg_prologue-road-far_640x120.png"))
    Image.fromarray(build(True), "RGBA").save(os.path.join(OUT, "bg_prologue-road-far-wet_640x120.png"))
    print("far light: left edge at far-layer x %d, bottom row on far-layer row %d (screen y %d at no scroll)"
          % (FARLIGHT_X, FARLIGHT_BASE, 180 + FARLIGHT_BASE))


if __name__ == "__main__":
    main()
