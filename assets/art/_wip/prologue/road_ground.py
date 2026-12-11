#!/usr/bin/env python3
"""Hand-drawn road layers for the prologue's walked road (opening-story.md,
Scene 3; round 2 critic fixes, production/qa/evidence/prologue/critics/round1).

- bg_prologue-road-near_640x64.png: the old west road, dry, at dusk. Tileable
  horizontally. In game its top sits at y 296 and the walking line (feet) at
  y 304, so row 8 here is where feet land. Two wheel ruts that wander (1 to
  2 px of drift every 30 to 60 px) in Char W1 with a Dark oak W2 inner wall
  and a broken 1 px Oak W3 lit lip on the far edge only, a grassy crown
  between them (Moss dark L1 base, Moss L2 tufts), embedded stones (Dusk N4
  with an Ash N5 top), a ragged verge where grass breaks onto the road. No
  dashed lines, nothing at a fixed interval.
- bg_prologue-road-near-wet_640x64.png: the same road after the rain cuts in.
  Same ruts and stones one step darker; standing water in the ruts (Deep C1
  body, Slate C2 edge); six large puddles (C3 sky band, C2 body, C1 near
  lip) and three or four rut pools; no warm pixel (round 5: the warm
  reflection is the separate prop_prologue-puddle-glint.png, placed by the
  game under the far light); verge N2 with L1 in pieces; a 1 px Dusk N4
  lip at the bottom keeps the strip's edge against the foreground grass.
- fg_prologue-grass_640x48.png: foreground grass in Ink N1 with Soot N2
  inner clumps, drawn bottom at y 360 in game. Clumps of curved blades
  leaning with the wind, varied heights, never a comb. Tileable.

Near layer: every pixel stays at or under Ash N5 (bible 4.5). Deterministic (fixed
seeds, periodic noise), so a rebuild is byte-identical.
Usage: python3 road_ground.py
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tools"))
from pal import canvas, rect, put, rgba, sweep, RGB  # noqa: E402
from scipy import ndimage  # noqa: E402

OUT = os.path.abspath(os.path.join(HERE, "..", "..", "scenes", "prologue"))
W, H = 640, 64


def pnoise(x, seed, terms=((1, 1.0), (3, 0.5), (7, 0.3), (13, 0.2))):
    """Periodic (period W) smooth noise in about -1..1."""
    r = random.Random(seed)
    v = 0.0
    tot = 0.0
    for k, amp in terms:
        ph = r.random() * 2 * math.pi
        v += amp * math.sin(2 * math.pi * k * x / W + ph)
        tot += amp
    return v / tot


def wander(seed, base, amp, cycles=((6, 1.0), (4, 0.5), (9, 0.25))):
    """A rut line that drifts 2 to 3 px over 80 to 120 px (critic A round
    2, item 5 fix 2): a periodic curve rounded to whole rows. Tiles."""
    return np.array([int(round(base + amp * pnoise(x, seed, cycles))) for x in range(W)])


def islands(seed, lo, hi, gap_lo, gap_hi, phase=0):
    """A tileable on/off mask of runs lo..hi px long with gaps gap_lo..gap_hi."""
    r = random.Random(seed)
    m = np.zeros(W, bool)
    x = phase
    while x < W + phase:
        ln = r.randint(lo, hi)
        for i in range(ln):
            m[(x + i) % W] = True
        x += ln + r.randint(gap_lo, gap_hi)
    return m


def layout():
    """Shared geometry for the dry and wet strips."""
    L = {}
    r = random.Random(11)
    verge = np.array([int(round(4 + 1.6 * pnoise(x, 21) + 0.9 * pnoise(x, 22, ((17, 1), (29, 0.6))))) for x in range(W)])
    for _ in range(18):
        x0 = r.randrange(W)
        ln = r.randint(4, 12)
        d = r.choice((2, 3, -2))
        for dx in range(ln):
            k = 1 if dx in (0, ln - 1) else 0
            verge[(x0 + dx) % W] += (d - (k if d > 0 else -k))
    L["verge"] = np.clip(verge, 1, 9)
    L["tufts"] = [(r.randrange(W), r.randint(2, 4), r.randint(2, 4)) for _ in range(60)]
    # Ruts: far about row 13, near about row 34, wandering 2 to 3 px.
    # Round 4: they wander further (4 to 5 px) so neither reads as a band.
    L["rut_far"] = wander(31, 14, 4.2)
    L["rut_near"] = wander(41, 34, 4.8, ((5, 1.0), (7, 0.5), (11, 0.25)))
    # Width 3 to 4 px, pinching to nothing where grass crosses (3 per tile
    # on the far rut, 2 on the near).
    wf = np.array([3 + (pnoise(x, 51, ((5, 1), (11, 0.5))) > 0.35) for x in range(W)], float)
    wn = np.array([4 + (pnoise(x, 52, ((4, 1), (9, 0.5))) > 0.3) for x in range(W)], float)
    # Round 4: two of the pinches are long (the rut dies out for 30 to 50
    # px where the track is trodden flat).
    pinches = {"far": (70, 200, 290, 400, 505), "near": (40, 180, 300, 430, 560)}
    reach = {505: 26, 180: 22}
    for key, w_ in (("far", wf), ("near", wn)):
        for px in pinches[key]:
            rr = reach.get(px, 14)
            for dx in range(-rr, rr + 1):
                f = min(1.0, max(0.0, (abs(dx) - (rr - 14)) / 14.0))
                w_[(px + dx) % W] = min(w_[(px + dx) % W], round(w_[(px + dx) % W] * f))
    L["rut_w_far"], L["rut_w_near"] = wf.astype(int), wn.astype(int)
    L["pinches"] = pinches
    # The crown: grass islands 20 to 80 px long between the ruts.
    mid = [(L["rut_far"][x] + 4 + L["rut_near"][x]) / 2.0 for x in range(W)]
    half = [1.8 + 1.2 * pnoise(x, 61, ((3, 1), (8, 0.8), (19, 0.5))) for x in range(W)]
    L["crown_top"] = np.array([int(round(mid[x] - half[x] + 0.8 * pnoise(x, 63, ((27, 1),)))) for x in range(W)])
    L["crown_bot"] = np.array([int(round(mid[x] + half[x])) for x in range(W)])
    L["crown_on"] = islands(64, 20, 80, 10, 40)
    # Round 4 (critic B road fix 2, critic A fix 1): the crown dies out
    # completely across three bare stretches of 60 to 76 px per tile.
    L["bare"] = ((26, 90), (232, 300), (444, 520))
    for x0, x1 in L["bare"]:
        L["crown_on"][x0:x1] = False
    # One rut crossing the crown on a shallow diagonal (far rut to near rut
    # over about 120 px), 2 px wide.
    L["diag"] = (318, 440)
    # Verge grass biting down into the road (far verge) and up into it
    # (near verge): (centre x, depth, half width).
    L["bites_far"] = ((150, 12, 6), (384, 14, 8), (592, 9, 5))
    L["bites_near"] = ((118, 10, 6), (352, 12, 7), (566, 9, 5))
    # Near verge: grass from about row 47 down.
    L["near_verge"] = np.array([int(round(47 + 2 * pnoise(x, 71) + pnoise(x, 72, ((19, 1), (31, 1))))) for x in range(W)])
    # Stones: fewer, larger (3x2 to 4x3), clumped near the two verges.
    r2 = random.Random(81)
    st = []
    for (cx, near) in ((40, 0), (150, 1), (262, 0), (350, 1), (455, 0), (560, 1)):
        for _ in range(r2.randint(2, 3)):
            w_ = r2.choice((3, 4, 4))
            h_ = 2 if w_ == 3 else 3
            x = cx + r2.randint(-12, 12)
            y = (r2.randint(7, 9) if not near else r2.randint(41, 44))
            st.append((x % W, y, w_, h_))
    L["stones"] = st
    # Gravel: fewer, 3 to 4 px clusters near the verges and the rut lips.
    L["gravel"] = [(r2.randrange(W), r2.choice((r2.randint(8, 11), r2.randint(39, 44))), r2.choice((3, 4))) for _ in range(40)]
    # Worn lighter earth on the crown's shoulders (the top key on the hump).
    L["wear"] = islands(85, 12, 40, 20, 60, 5)
    # Wheel scuffs (diagonal) and one hoof-pocked patch per tile.
    L["scuffs"] = [(118, 18, 1), (338, 24, -1), (586, 17, 1)]
    L["hoof"] = (230, 22)
    # Puddles (wet): 6 per tile, 12 to 24 px long, 3 to 4 px tall, set in
    # the hollows (where a rut drops out, on the crown's gaps, by the verge).
    # Round 4: irregular, 8 to 40 px; those flagged 1 lie along a rut with
    # a straight far edge and a lobed near edge.
    # Round 5 (critic A road-wet fix 3, critic B fix 1): fewer, larger
    # pools: two of 44 to 52 px, 6 rows deep, and four of 20 to 26 px
    # (x, far edge row, length, straight far edge, depth).
    L["puddles"] = [(56, 21, 52, 0, 6), (176, 39, 26, 1, 4), (300, 17, 22, 0, 4), (396, 23, 44, 0, 6),
                    (516, 38, 24, 1, 4), (588, 25, 20, 0, 4)]
    # Round 5 (critic A road fix 3): gravel and stone clusters in the bare
    # stretches and along the crown (x, row, width), 8 per tile.
    L["gravel_bare"] = [(34, 24, 4), (61, 29, 3), (80, 22, 5), (240, 27, 4), (271, 21, 3), (452, 25, 5),
                        (481, 29, 3), (505, 22, 4)]
    return L


def wrapx(x):
    return x % W


def hline(a, x0, x1, y, name):
    for x in range(x0, x1):
        put(a, wrapx(x), y, name)


def ground(wet):
    L = layout()
    a = canvas(W, H)
    # Round 4: the wet strip is darker and cooler (critic A road-wet fix 2):
    # the bed W1 with C1 in the hollows, the ruts dark mud with water only in
    # pieces, the crown C1 under L1 tops.
    # Round 5: the wet lit lips and wear are C1, so no small C2 flecks.
    BED, BED_D, BED_L = ("W2", "W1", "W3") if not wet else ("W1", "C1", "C1")
    RUT, RUT_WALL = ("W1", "N2") if not wet else ("N2", "N2")
    GRASS, TUFT, GRASS_D = ("L1", "L2", "N2") if not wet else ("L1", "L1", "N2")
    CROWN = "L1" if not wet else "C1"
    rect(a, 0, 0, W, H, BED)
    # Round 5 (critic B road fix 3): the lower parallels pinch out at
    # staggered x: the shadow patches below the near rut and the near
    # verge's foot line each break for 30 to 60 px.
    low_on = islands(171, 40, 90, 30, 60, 15)
    shade_on = islands(172, 50, 110, 30, 60, 40)
    # The far third of the bed sits lower and in the verge's shadow: broad
    # Char bands there; the near bed is the lit side of the camber.
    for x in range(W):
        n = pnoise(x, 101, ((2, 1), (5, 0.7), (12, 0.4)))
        for y in range(H):
            band = pnoise(x + y * 37, 102, ((3, 1), (8, 0.6)))
            # Round 4: the shadow bands only in short patches (they read as
            # stripes when they ran long).
            # (The wet strip keeps more of them: C1 hollows, so it reads
            # drenched.)
            t0, t1 = (-0.62, 0.55) if not wet else (-0.3, 0.2)
            if (y < L["rut_far"][x] - 1) and n - 0.4 * band < t0:
                put(a, x, y, BED_D)
            elif wet and L["rut_far"][x] + 5 < y < L["rut_near"][x] - 1 and n + 0.5 * band > 0.45:
                put(a, x, y, BED_D)
            elif (y > L["rut_near"][x] + L["rut_w_near"][x] + 3) and n + 0.3 * band > t1 and (wet or low_on[x]):
                put(a, x, y, BED_D)
    # Worn lighter earth along the crown's upper shoulder (lit).
    bare = np.zeros(W, bool)
    for x0, x1 in L["bare"]:
        bare[x0:x1] = True
    for x in range(W):
        if L["wear"][x] and not bare[x]:
            t = L["crown_top"][x]
            rows_ = (t - 2, t - 3) if pnoise(x, 86, ((29, 1), (61, 0.6))) > -0.1 else (t - 2,)
            for y in rows_:
                if y > L["rut_far"][x] + L["rut_w_far"][x]:
                    put(a, x, y, BED_L)
    # Far verge.
    for x in range(W):
        v = L["verge"][x]
        # Round 5 (critic A road-wet fix 2): wet, the verge is N2 with L1
        # only in pieces, so no full-width green line rules the frame.
        top_col = GRASS if (not wet or pnoise(x, 23, ((13, 1), (29, 0.6))) > 0.15) else "N2"
        for y in range(0, v + 1):
            put(a, x, y, top_col)
        put(a, x, v, GRASS_D)
        put(a, x, v + 1, BED_D)
    for (x, hgt, w_) in L["tufts"][::2]:
        for dx in range(w_):
            t = hgt - (1 if dx in (0, w_ - 1) else 0)
            for y in range(max(0, L["verge"][(x + dx) % W] - t), L["verge"][(x + dx) % W]):
                put(a, wrapx(x + dx), y, TUFT)
    # Gravel clusters: a 3 to 4 px run with a 2 px cap above it.
    for (x, y, w_) in L["gravel"]:
        hline(a, x, x + w_, y, BED_D)
        hline(a, x + 1, x + w_ - 1 if w_ > 3 else x + 3, y - 1, "N4" if not wet else "N3")
    if not wet:
        for (x, y, w_) in L["gravel_bare"]:
            hline(a, x, x + w_, y, "N4")
            hline(a, x + 1, x + w_ - 1 if w_ > 3 else x + 3, y - 1, "N5")
            hline(a, x, x + w_, y + 1, "N3")
    # Wheel scuffs: short diagonal Char strokes across the bed, 2 px wide.
    for (sx, sy, d) in L["scuffs"]:
        for k in range(7):
            hline(a, sx + d * k * 2, sx + d * k * 2 + 3, sy - k // 2, BED_D)
    # A hoof-pocked patch: a cluster of 2 x 2 pocks, each with a lit lower lip.
    hx, hy = L["hoof"]
    for (dx, dy) in ((0, 0), (5, 2), (11, -1), (15, 2), (8, 4), (20, 0)):
        rect(a, wrapx(hx + dx), hy + dy, wrapx(hx + dx) + 2, hy + dy + 2, BED_D if not wet else "C1")
        hline(a, hx + dx, hx + dx + 2, hy + dy + 2, BED_L)
    # The crown's grass islands.
    for x in range(W):
        if not L["crown_on"][x]:
            continue
        t, b = L["crown_top"][x], L["crown_bot"][x]
        for y in range(t, b + 1):
            put(a, x, y, CROWN)
        put(a, x, t, TUFT if not wet else "L1")
        if b - t > 4 and (pnoise(x, 111, ((23, 1), (37, 0.8))) > 0.2):
            put(a, x, t - 1, TUFT if not wet else "L1")
    # Ruts: trough plus inner wall; broken lit lip on the far edge only.
    for key, wk, seed in (("rut_far", "rut_w_far", 121), ("rut_near", "rut_w_near", 122)):
        ys, ws = L[key], L[wk]
        lip = islands(seed, 4, 14, 3, 14)
        # Round 4: the Soot wall only in short pieces; elsewhere the rut is
        # Char throughout, so no dark line runs the width (critic A fix 1).
        hard = islands(seed + 7, 6, 18, 30, 70)
        for x in range(W):
            y0, w_ = ys[x], ws[x]
            if w_ <= 0:
                continue
            put(a, x, y0, RUT_WALL if (hard[x] or wet) else RUT)
            for y in range(y0 + 1, y0 + w_):
                put(a, x, y, RUT)
            put(a, x, y0 + w_, BED_D)
            if lip[x] and w_ >= 2:
                put(a, x, y0 - 1, BED_L)
    # Grass crossing the ruts at the pinches (a tongue of the crown's grass).
    for key, wk in (("far", "rut_far"), ("near", "rut_near")):
        for px in L["pinches"][key]:
            for dx in range(-6, 7):
                x = wrapx(px + dx)
                y0 = L[wk][x]
                for y in range(y0 - 1, y0 + 3 - abs(dx) // 3):
                    put(a, x, y, GRASS)
                if abs(dx) < 4:
                    put(a, x, y0 - 2, TUFT if not wet else "L1")
    # Crown tufts spilling over the far rut's lower lip in places.
    for x0 in (22, 140, 252, 377, 520):
        for dx in range(5):
            x = wrapx(x0 + dx)
            y = L["rut_far"][x] + L["rut_w_far"][x]
            put(a, x, y, GRASS)
            if dx in (1, 2, 3):
                put(a, x, y - 1, GRASS)
            if dx == 2:
                put(a, x, y - 2, TUFT if not wet else "L1")
    # Round 4: a rut crossing the crown on a shallow diagonal, 2 px trough
    # with a lit lip above it (dry) or dark mud (wet).
    dx0, dx1 = L["diag"]
    for x in range(dx0, dx1 + 1):
        f = (x - dx0) / float(dx1 - dx0)
        xw = wrapx(x)
        y0 = int(round((L["rut_far"][xw] + 2) * (1 - f) + (L["rut_near"][xw] + 1) * f))
        put(a, xw, y0, RUT_WALL if not wet else "N2")
        put(a, xw, y0 + 1, RUT)
        put(a, xw, y0 + 2, RUT)
        put(a, xw, y0 + 3, BED_D)
        if 0.1 < f < 0.9 and (x // 9) % 3:
            put(a, xw, y0 - 1, BED_L)
    # Round 4: verge grass biting into the road.
    for (cx, depth, hw) in L["bites_far"]:
        for dx in range(-hw - 3, hw + 4):
            xw = wrapx(cx + dx)
            d = depth - max(0, abs(dx) - hw + 1) * 3 if abs(dx) > hw - 1 else depth - (abs(dx) % 2)
            for y in range(L["verge"][xw], L["verge"][xw] + max(0, d)):
                put(a, xw, y, GRASS)
            if d > 2 and dx % 3 == 0:
                put(a, xw, L["verge"][xw] + d - 1, TUFT)
            if d > 1:
                put(a, xw, L["verge"][xw] + d, BED_D)
    for (cx, depth, hw) in L["bites_near"]:
        for dx in range(-hw - 3, hw + 4):
            xw = wrapx(cx + dx)
            d = depth - max(0, abs(dx) - hw + 1) * 3 if abs(dx) > hw - 1 else depth - (abs(dx) % 2)
            v = L["near_verge"][xw]
            for y in range(v - max(0, d), v):
                put(a, xw, y, "N2" if y > v - d + 1 else "L1")
            if d > 1:
                put(a, xw, v - d - 1, BED_D if not wet else "N2")
    # Stones: Dusk body, Ash top, Umbra underside, never a lone pixel.
    for (x, y, w_, h_) in L["stones"]:
        body, top, under = ("N4", "N5", "N3") if not wet else ("N3", "N4", "N2")
        for dx in range(w_):
            for dy in range(h_):
                put(a, wrapx(x + dx), y + dy, body)
        hline(a, x + (1 if w_ > 3 else 0), x + w_, y, top)
        hline(a, x, x + w_, y + h_, under)
    # Near verge, with a 1 px Char shadow line along its foot.
    for x in range(W):
        v = L["near_verge"][x]
        # Round 4: the near verge one step darker (L1 top, N2 body), so
        # the strip reads as a lit track between dark verges.
        if tuple(a[v - 1, x, :3]) not in ((0x0E, 0x0A, 0x12),) and (wet or shade_on[x]):
            put(a, x, v - 1, "W1" if not wet else "N2")
        for y in range(v, H):
            put(a, x, y, GRASS if y < v + 1 else "N2")
        if pnoise(x, 131, ((21, 1), (43, 0.7))) > 0.1:
            put(a, x, v, "L1")
            put(a, x, v - 1, "L1")
    if wet:
        r = random.Random(141)
        # Round 4 (critic A road-wet fix 1): water lies in the ruts in
        # pieces 20 to 60 px long with gaps: a C1 lip, a C3 sky band, a C2
        # body. No line runs the width.
        for key, wk, seed in (("rut_far", "rut_w_far", 151), ("rut_near", "rut_w_near", 152)):
            pools = islands(seed, 30, 50, 150, 230, seed % 97)
            for x in range(W):
                w_ = L[wk][x]
                if not pools[x] or w_ < 3:
                    continue
                y0 = L[key][x]
                put(a, x, y0, "C1")
                put(a, x, y0 + 1, "C3" if w_ >= 3 else "C2")
                for y in range(y0 + 2, y0 + w_):
                    put(a, x, y, "C2")
        # Puddles, irregular (8 to 40 px): a straight far edge where a
        # puddle lies along a rut, the near edge lobed. C1 rim, C3 sky band,
        # C2 body. The puddles on the right of the screen (nearest the far
        # house) carry a 3 to 5 px H3 streak with an H4 core on the far
        # edge; the rest at most a C4 glint (critic B road-wet fix 2).
        # Round 5: no baked warm streaks (they repeat every 640 px and
        # cannot line up with the far light); the warm answer is the
        # separate prop_prologue-puddle-glint.png placed under the light.
        for i, (px0, py, pw, straight, hgt) in enumerate(L["puddles"]):
            lob = [1.2 * math.sin(k * 0.35 + i) + 0.6 * math.sin(k * 0.13 + 2 * i) for k in range(pw)]
            for k in range(pw):
                e = min(k, pw - 1 - k)
                top = py + (0 if straight else (2 if e == 0 else 1 if e < 3 else 0))
                bot = py + hgt + int(round(lob[k] * 0.7)) - (2 if e == 0 else 1 if e < 3 else 0)
                bot = max(bot, top + 2)
                for y in range(top, bot + 1):
                    col = "C2"
                    if y in (top, top + 1) and e > 0:
                        col = "C3"
                    if y == bot:
                        col = "C1"
                    put(a, wrapx(px0 + k), y, col)
                put(a, wrapx(px0 + k), top - 1, "N2")
        # Round 5: water fragments under 6 px (C2 and C3) become bed mud.
        water = (np.all(a[..., :3] == RGB["C2"], -1) | np.all(a[..., :3] == RGB["C3"], -1)) & (a[..., 3] == 255)
        tri = np.concatenate([water, water, water], axis=1)
        lab, n = ndimage.label(tri)
        sizes = np.bincount(lab.ravel())
        mid = lab[:, W:2 * W]
        small = water & (sizes[mid] < 6)
        a[small] = rgba("W1")
        rect(a, 0, H - 1, W, H, "N4")
    sweep(a, passes=4, wrap=True)
    return a


def foreground():
    """Foreground grass, 640 x 48, tileable; bottom row solid."""
    Hf = 48
    a = canvas(W, Hf)
    base = [int(round(9 + 3 * pnoise(x, 201) + 1.5 * pnoise(x, 202, ((9, 1), (17, 0.7))))) for x in range(W)]
    for x in range(W):
        for y in range(Hf - base[x], Hf):
            put(a, x, y, "N1")
    r = random.Random(211)
    # Clumps: each a fan of curved blades leaning left (the wind) by varied
    # amounts, heights 8 to 34 px; blade runs are at least 2 px tall per step.
    clumps = []
    x = 0
    while x < W:
        clumps.append(x)
        x += r.randint(8, 30)
    for cx in clumps:
        nb = r.randint(4, 9)
        tall = r.choice((10, 14, 18, 22, 26, 30, 34))
        for b in range(nb):
            hgt = max(6, int(tall * r.uniform(0.45, 1.0)))
            lean = r.uniform(0.15, 0.6)
            x0 = cx + r.randint(-5, 5)
            yb = Hf - base[wrapx(x0)] + 1
            width = 2 if hgt > 12 else 1
            for t in range(hgt):
                f = t / hgt
                xx = x0 - int(round(lean * hgt * f * f))
                yy = yb - t
                ww = width if f < 0.6 else 1
                for dx in range(ww):
                    put(a, wrapx(xx + dx), yy, "N1")
                    put(a, wrapx(xx + dx), yy + 1, "N1")
    # Soot inner clumps (a second, set-back value) low in the band.
    for x in range(W):
        if pnoise(x, 221, ((6, 1), (15, 0.6))) > 0.3:
            top = Hf - base[x] + 3
            for y in range(top, min(Hf, top + 3)):
                put(a, x, y, "N2")
    sweep(a, passes=4, wrap=True)
    return a


def foreground_wet():
    """Optional wet twin of the foreground grass: the same blades, beaten
    down 1 px at the tips, with a 2 px Slate sheen on the upper side of
    every third clump's tallest blades (rain on grass, no warm pixel)."""
    a = foreground()
    Hf = a.shape[0]
    op = a[..., 3] > 0
    for x in range(W):
        ys = np.nonzero(op[:, x])[0]
        if not len(ys):
            continue
        t = ys[0]
        if t < Hf - 16 and pnoise(x, 231, ((40, 1), (17, 0.5))) > 0.15:
            a[t:t + 2, x] = rgba("C2")
    sweep(a, passes=4, wrap=True)
    return a


# Round 5 (critic A road-wet fix 1, critic B fix 2): the warm answer to the
# far light is one small transparent prop, placed by the game on the road
# under the far light, not baked into the tiling strip. 40 x 8: a puddle
# with a mud far bank, a C3 sky band, an H3 streak on the far edge with an
# H4 core and a fading H3 tail, a C2 body and a C1 near lip. Its bottom row
# is the feet line: drawn with its bottom row on screen y 320 (near strip
# row 24, the wet bed between the ruts).
GLINT = [
    "......NNNNNNNNNNNNNNNNNNNNNNNNNNNN......",
    "...NNN33333333333HHHHHHHHHH333333333NN..",
    "..N3333333333333HH44444444HH33333333333N",
    ".N22222222222222222HHHHHH22222222222222.",
    "N22222222222222222222HH2222222222222222.",
    ".1222222222222222222222222222222222222..",
    "..1111111222222222222222222222221111....",
    "........11111111111111111111111.........",
]


def puddle_glint():
    key = {"N": "N2", "3": "C3", "H": "H3", "4": "H4", "2": "C2", "1": "C1"}
    a = canvas(len(GLINT[0]), len(GLINT))
    for y, line in enumerate(GLINT):
        for x, ch in enumerate(line):
            if ch in key:
                put(a, x, y, key[ch])
    return sweep(a, passes=3)


def main():
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(puddle_glint(), "RGBA").save(os.path.join(OUT, "prop_prologue-puddle-glint.png"))
    Image.fromarray(ground(False), "RGBA").save(os.path.join(OUT, "bg_prologue-road-near_640x64.png"))
    Image.fromarray(ground(True), "RGBA").save(os.path.join(OUT, "bg_prologue-road-near-wet_640x64.png"))
    Image.fromarray(foreground(), "RGBA").save(os.path.join(OUT, "fg_prologue-grass_640x48.png"))
    Image.fromarray(foreground_wet(), "RGBA").save(os.path.join(OUT, "fg_prologue-grass-wet_640x48.png"))


if __name__ == "__main__":
    main()
