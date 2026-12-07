"""arena_chips: a falling stack of casino chips (Act 3 Chip Rain hazard).

Round 4. Casino clay chips: Velvet V and Bone N house chips with one Gold
F5 high-roller chip second from the top of the stack (a gambled pile; no
starburst, so it never reads as a d20 moment). Each chip is a band shaded as
a cylinder across its width: the edge tone on the outer columns (V2 for
Velvet), a turn tone, the body (V4), a lit band with a highlight column just
left of centre (V5, V6), the groove tone under the lip and two inlay spots.
The top chip shows a flat lit face (the N7 cap on a Bone chip). While it can
hurt (the fall frame and the contact frame) the stack wears the hazard read
of art bible 4.3: an Ember red F3 rim outside the Ink line. The fall frame
is stretched (4 px chips) with Bone speed streaks above it. The burst opens
on a Candle-cored, red-rimmed jagged impact and a squash; then loose chips
fly as Ink-outlined flat ellipses (lit upper rim, body face, dark edge band
under it) or on their rim, a short stack settles, and the last frame holds a
small pile with the chips lying flat round it.

Cell 64 x 56. Anchor [32, 55], bottom centre (the floor).
"""
from __future__ import annotations

import math

from lib import Frame, Mat, blank, outline, paste, crop_alpha, put, mote, ring_outline, despeckle, arr
from pix import Canvas

CW, CH = 64, 56
X = 32
FLOOR = 55
# chip colours: (groove, edge, turn, body, lit, highlight, spot, dim spot).
# Velvet and Bone are the house chips; one Gold high-roller chip (F5 body)
# sits near the top of every stack, the gambled pile.
TONES = {"velvet": ("V2", "V2", "V3", "V4", "V5", "V6", "N7", "N5"),
         "bone": ("N4", "N3", "N5", "N6", "N7", "N8", "V4", "V3"),
         "gold": ("F3", "F3", "F4", "F5", "F6", "F6", "N8", "F4")}


def order(n):
    """Bottom-up chip colours for an n-chip stack: Velvet and Bone runs,
    the Gold chip second from the top, a Bone chip on top (the N7 cap)."""
    base = ["velvet", "velvet", "velvet", "bone", "bone", "velvet", "velvet", "bone", "velvet"]
    o = base[:n]
    if n >= 4:
        o[-2] = "gold"
    if n >= 2:
        o[-1] = "bone"
    return o


def col_tone(i, w):
    """Round 5 cylinder shading across a chip of width w (index into TONES),
    under the top-left key: the outer left column turns away (body), the
    left third is lit with a highlight column in it, the middle is the body,
    then the turn tone and a dark right flank (V2 on Velvet, N3 on Bone)."""
    u = (i + 0.5) / w
    if i == 0:
        return 3
    if u < 0.38:
        return 5 if 0.14 <= u < 0.24 else 4
    if u < 0.62:
        return 3
    if u < 0.84:
        return 2
    return 1


# where each chip's 2 px inlay mark sits across its width, by its place in
# the stack: staggered, so no column of squares runs down the side
MARKS = [0.52, 0.28, 0.70, 0.40, 0.60, 0.22, 0.76, 0.46, 0.33]


def chip_band(im, x0, y0, w, col, body=3, idx=0):
    """One chip seen edge on: cylinder-shaded band, one 2 px inlay mark at a
    staggered place (Bone or Velvet on the lit side, the dim spot tone on
    the dark side), and the groove tone under its lip."""
    t = TONES[col]
    for i in range(w):
        k = t[col_tone(i, w)]
        for r in range(body):
            put(im, x0 + i, y0 + r, k)
        if 0 < i < w - 1:
            put(im, x0 + i, y0 + body, t[0])
    rows = range(1, body) if body > 2 else range(body)
    u = MARKS[idx % len(MARKS)]
    xs = int(round(x0 + u * w))
    key = t[6] if u < 0.62 else t[7]
    for i in (xs, xs + 1):
        for r in rows:
            put(im, i, y0 + r, key)


def chip_top(im, cx, cy, rx, col):
    """The top chip's face: flat lit clay (the cap) with a highlight cluster
    left of centre, an inlay ring one tone down and edge spots on the rim."""
    t = TONES[col]
    ry = max(1.6, rx * 0.3)
    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            u = (x + 0.5 - cx) / rx
            v = (y + 0.5 - cy) / ry
            r = u * u + v * v
            if r <= 1.0:
                key = t[4]
                if 0.42 <= r <= 0.62:
                    key = t[3]
                elif r < 0.42 and -0.55 < u < -0.1:
                    key = t[5]
                if r > 0.8 and 0.25 < abs(u) < 0.55:
                    key = t[6] if u > 0 else t[3]
                put(im, x, y, key)


def stack(n=8, bottom=FLOOR, w=18, body=3, lean=None, hazard=True, cx=None, cols=None):
    """The stack bottom-up; lean[i] is the x shift of chip i."""
    cx = X if cx is None else cx
    lean = lean or [0] * n
    cols = cols or order(n)
    im = blank(CW, CH)
    bodies = body if isinstance(body, (list, tuple)) else [body] * n
    y0 = bottom + 1
    for i in range(n):
        y0 -= bodies[i] + 1
        chip_band(im, cx - w // 2 + lean[i], y0, w, cols[i], bodies[i], idx=i)
    top_y = y0
    chip_top(im, cx - (w % 2) * 0.5 + lean[n - 1], top_y, w / 2.0, cols[n - 1])
    im = outline(im)
    if hazard:
        im = despeckle(ring_outline(im, "F3"))
    return im


def lone_chip(col, view, flip=False):
    """A loose chip, Ink outlined, never under 3 px. 'face': lying flat or
    flying flat, a 9 x 3 ellipse: the lit upper rim (lit tone, highlight left
    of centre), the body face, and the chip's edge band underneath in the
    edge tone. 'tilt': the same ellipse, a little fuller, turned 16 degrees (flip mirrors it),
    lit on its up-facing edge, dark below. 'edge': on its rim, 3 x 6, lit on
    the left."""
    t = TONES[col]
    if view == "edge":
        im = blank(3, 6)
        for y in range(6):
            put(im, 0, y, t[4])
            put(im, 1, y, t[3])
            put(im, 2, y, t[1])
        put(im, 1, 2, t[6])
        put(im, 1, 3, t[6])
        return outline(crop_alpha(im)[0])
    import numpy as np
    W, Hh = (9, 3) if view == "face" else (10, 6)
    c = Canvas(W, Hh)
    e = c.ellipse(W / 2, Hh / 2, 4.5, 1.55 if view == "face" else 2.1, rot=0 if view == "face" else (-16 if flip else 16))
    p = np.pad(e, 1)
    up = e & ~p[:-2, 1:-1]
    dn = e & ~p[2:, 1:-1]
    im = blank(W, Hh)
    xs = np.nonzero(e.any(axis=0))[0]
    xc = (xs[0] + xs[-1]) / 2.0
    for y in range(Hh):
        for x in range(W):
            if not e[y, x]:
                continue
            k = t[3]
            if up[y, x]:
                k = t[5] if xc - 3 <= x < xc else t[4]
            elif dn[y, x]:
                k = t[1]
            put(im, x, y, k)
    return outline(crop_alpha(im)[0])


def jag_mask(c, cx, by, spikes, rx, ry):
    m = c.ellipse(cx, by, rx, ry)
    for ang, ln, wd in spikes:
        a = math.radians(ang)
        tip = (cx + math.sin(a) * ln, by - math.cos(a) * ln)
        nx, ny = math.cos(a), math.sin(a)
        m |= c.poly([(cx + nx * wd, by + ny * wd), tip, (cx - nx * wd, by - ny * wd)])
    return m


def impact(dst, rx, ry, spikes, core=True):
    """Jagged impact at the floor: Bone body, Candle core, Ink line, F3 rim
    (no gold: the gold and Spark colours mean loot and crits)."""
    F = Frame(CW, CH)
    c = F.c
    m = jag_mask(c, X, FLOOR, spikes, rx, ry) & c.rect(0, 0, CW, FLOOR + 1)
    F.add(m, Mat(["N6", "N7", "N8"], line="N6", side=False, hl=False, light=0.4, shadow=0.2), shadow=0, rim=False)
    if core:
        F.over(c.ellipse(X, FLOOR, rx * 0.5, ry * 0.7) & m, "N8")
    im = ring_outline(F.render(rim_key=None), "F3")
    a = arr(im)
    a[FLOOR + 1:] = 0
    from PIL import Image
    paste(dst, Image.fromarray(a, "RGBA"), 0, 0)


def streaks(im, spec):
    for x, y0, n in spec:
        for y in range(y0, y0 + n):
            if im.getpixel((x, y))[3] == 0:
                put(im, x, y, "N7" if y >= y0 + n // 2 else "N6")


def anims():
    # fall: two in-flight frames (round 5), as the cask: the second is
    # stretched 4 px along the drop (four chips one row deeper, 2 px
    # narrower) with longer streaks
    fall = stack(n=8, bottom=FLOOR - 4, w=16, body=4, lean=[0, 0, 1, 1, 1, 0, 0, -1])
    streaks(fall, ((X - 11, 0, 11), (X + 10, 0, 9), (X - 5, 0, 5), (X + 4, 0, 4)))
    fall2 = stack(n=8, bottom=FLOOR - 4, w=14, body=[4, 5, 4, 5, 4, 5, 4, 5], lean=[0, 0, 1, 1, 1, 0, 0, -1])
    streaks(fall2, ((X - 10, 0, 7), (X + 9, 0, 6), (X - 4, 0, 3), (X + 3, 0, 3)))
    fr = []
    # f0 contact (60 ms): the stack lands upright, the impact flashes under it
    im = blank(CW, CH)
    paste(im, stack(n=7, lean=[0, 0, 0, 0, 0, 1, 1]), 0, 0)
    impact(im, 15, 3, [(-82, 27, 2.0), (82, 27, 2.0), (-60, 16, 2.0), (60, 16, 2.0), (-30, 8, 1.8), (30, 8, 1.8)])
    fr.append(im)
    # f1 squash (round 5): the same seven chips upright and level, the stack
    # 3 px shorter (the lower three chips pressed to 2 px) and 2 px wider
    # each side (22 across), the top chip a clean ellipse
    im = blank(CW, CH)
    paste(im, stack(n=7, w=22, body=[2, 2, 2, 3, 3, 3, 3], lean=[0] * 7, hazard=False), 0, 0)
    impact(im, 13, 2, [(-76, 18, 1.8), (76, 18, 1.8)], core=False)
    fr.append(im)
    # flying chips: (colour, start dx, vx, vy0); the house chips plus the one
    # Gold chip from near the top
    flyers = [("velvet", -2, -5.0, 9), ("bone", 0, -3.0, 12), ("gold", 1, -1.2, 14), ("velvet", 2, 1.5, 13),
              ("bone", 0, 3.2, 11), ("velvet", -1, 5.0, 8), ("bone", 1, -6.5, 6)]
    g = 3.2
    pile_cols = ["velvet", "velvet", "bone"]
    rests = {1: (5, [0, 0, 1, 1, 2]), 2: (4, [0, 0, 1, 1]), 3: (3, [0, 0, 1])}
    for k in range(1, 4):
        im = blank(CW, CH)
        n, ln = rests[k]
        cols = order(n) if n > 3 else pile_cols
        paste(im, stack(n=n, lean=ln, hazard=False, w=16, cx=X - 3, cols=cols, bottom=FLOOR - 1), 0, 0)
        for i, (col, sx, vx, vy) in enumerate(flyers):
            t = float(k) + 0.6
            x = X + sx + vx * t * 1.5
            y = (FLOOR - 6) - (vy * t - 0.5 * g * t * t * 1.6)
            landed = y >= FLOOR - 4
            view = "face" if landed else ("edge" if (i + k) % 3 == 0 else "tilt")
            c = lone_chip(col, view, flip=vx < 0)
            # round 5: a chip still beside the short stack is drawn clear of
            # it (a 2 px gap), so the burst frames do not clot round the pile
            sx0 = X - 3
            if abs(x - sx0) < 10 + c.width / 2.0 and y > FLOOR - 4 * n - 8:
                x = sx0 + (1 if (x - sx0) >= 0 or vx > 0 else -1) * (11 + c.width / 2.0)
            yy = int(round(min(y, FLOOR + 1 - c.height)))
            paste(im, c, int(round(max(1, min(CW - 1 - c.width, x - c.width / 2)))), yy)
        fr.append(im)
    # f5 settled and held: a small pile (three chips, one more leaning on
    # it), the rest lying flat around it, one still on its rim
    im = blank(CW, CH)
    for col, x in (("velvet", 2), ("bone", 12), ("velvet", 42), ("gold", 49)):
        c = lone_chip(col, "face")
        paste(im, c, x, FLOOR + 1 - c.height)
    paste(im, stack(n=3, lean=[0, 0, 1], hazard=False, w=16, cx=X - 3, cols=pile_cols, bottom=FLOOR - 1), 0, 0)
    c = lone_chip("bone", "tilt", flip=True)
    paste(im, c, X + 4, FLOOR + 1 - c.height)
    c = lone_chip("velvet", "edge")
    paste(im, c, 58, FLOOR + 1 - c.height)
    fr.append(im)
    fr = [despeckle(f) for f in fr]
    return [despeckle(fall), despeckle(fall2)], fr
