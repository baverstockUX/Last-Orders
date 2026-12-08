"""arena_die: a loaded die block, floor cover in the Champion's Ring (Act 3).

Round 2. Two tiles tall: the die's opaque height is exactly 32 px (hip-high
on the 48 px Newcomer) and 34 px wide, so its collision box is 2 x 2 tiles.
Three faces: top (one pip) is Bone N7 with a single Candle N8 highlight row
on its front edge; the front (five) is Ash N5 with
an N6 lit upper band and an N4 foot, below the hero in value; the right side (two) is in cold velvet shadow
(V3, V2) per art bible 4.4. Every pip is the same stamp in V2 with a V1
lower-right, foreshortened on the top and side faces. No studs.

Damage: cracked1 after the first hit (one crack), cracked2 after the second
(the crack widened to 2 px, a second crack, the top-right corner chipped);
the third hit plays break. hit plays idle to cracked1, hit2 plays cracked1
to cracked2.

Cell 56 x 48 (the margin holds flying chips). Anchor [28, 47], bottom centre.
"""
from __future__ import annotations

import math

import numpy as np

from lib import (Frame, Mat, mask_px, blank, cut, outline, paste, crop_alpha, put, mote, rotsprite, arr, flash,
                 despeckle, line4, key_at)

CW, CH = 56, 48
FX0, FX1 = 12, 38          # front face x (exclusive end): 26 px
FY0, FY1 = 25, 42          # front face y (exclusive end): 17 rows, on the cradle
DX, DY = 6, -8             # side and top depth
CY0 = 42                   # brass cradle: rows 42 to 47
FRONT = Mat(["N6", "N7", "N7"], line="N6", side=False, hl=False, flat=True)
TOP = Mat(["N7", "N8", "N8"], line="N7", side=False, hl=False, flat=True)
SIDE = Mat(["V2", "V2", "V3", "V3"], line="V2", light=0.0, shadow=0.35, side=False, hl=False)
BRASS = Mat(["W2", "W3", "W4", "F5", "F6"], line="W2", light=0.3, shadow=0.3, side=False, hl=True)
BRASS_SIDE = Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.3, shadow=0.3, side=False, hl=False)

PIPS_FRONT = [(4, 2), (18, 2), (4, 11), (18, 11)]
LEAD = (13, 8)             # the loaded pip: a lead plug in a gold seal, front centre


def faces(c, notch=False):
    front = c.poly([(FX0, FY0), (FX1, FY0), (FX1, FY1), (FX0, FY1)])
    top = c.poly([(FX0, FY0), (FX1, FY0), (FX1 + DX, FY0 + DY), (FX0 + DX, FY0 + DY)])
    side = c.poly([(FX1, FY0), (FX1 + DX, FY0 + DY), (FX1 + DX, FY1 + DY), (FX1, FY1)])
    if notch:
        cut_ = c.poly([(FX1 + DX - 6, FY0 + DY - 1), (FX1 + DX + 1, FY0 + DY - 1), (FX1 + DX + 1, FY0 + DY + 6),
                       (FX1 + DX - 2, FY0 + DY + 3)])
        front, top, side = front & ~cut_, top & ~cut_, side & ~cut_
    return front, top, side


def cradle_parts(F):
    """The brass cradle the die is set in: a gilt plinth (front and side),
    and a claw at each front corner gripping the die's lower edge."""
    c = F.c
    front = c.rect(FX0 - 2, CY0, FX1 + 2, CH - 1)
    side = c.poly([(FX1 + 2, CY0), (FX1 + DX + 1, CY0 + DY + 1), (FX1 + DX + 1, CH - 1 + DY + 1),
                   (FX1 + 2, CH - 1)])
    F.add(side, BRASS_SIDE, shadow=0, clean=False, rim=False)
    F.add(front, BRASS, shadow=0, clean=False, rim=False)


def claws():
    """The cradle's two front claws, drawn over the die's lower corners."""
    F = Frame(CW, CH)
    c = F.c
    m = c.rect(FX0 - 1, CY0 - 5, FX0 + 2, CY0 + 1) | c.rect(FX1 - 2, CY0 - 5, FX1 + 1, CY0 + 1)
    F.add(m, BRASS, shadow=0, clean=False, rim=False)
    im = F.render(rim_key=None)
    for x in (FX0, FX1 - 1):
        put(im, x, CY0 - 5, "F6")
    return im


def cradle():
    F = Frame(CW, CH)
    cradle_parts(F)
    im = F.render(rim_key=None)
    # gilt band: one Spark F6 row along the plinth's lit top edge, a W2 foot
    for x in range(FX0 - 1, FX1 + 2):
        if key_at(im, x, CY0) not in (None, "N1"):
            put(im, x, CY0, "F6" if (x - FX0) % 9 < 6 else "F5")
    return despeckle(im, protect=("F6",))


def stamp_front(im, x, y):
    """The pip stamp: 4 x 4 with cut corners, V2 with a V1 lower-right."""
    rows = [" 22 ", "2222", "2211", " 11 "]
    for j, r in enumerate(rows):
        for i, ch in enumerate(r):
            if ch != " ":
                put(im, x + i, y + j, "V2" if ch == "2" else "V1")


def stamp_lead(im, x, y):
    """The loaded pip: a pewter lead plug (N5 with an N6 lit top-left, N4
    lower-right) in a Gold F5 seal ring, 6 x 6 with cut corners."""
    rows = [" ffff ", "f6654f", "f6544f", "f5544f", "f5444f", " ffff "]
    keys = {"f": "F5", "6": "N6", "5": "N5", "4": "N4"}
    for j, r in enumerate(rows):
        for i, ch in enumerate(r):
            if ch != " ":
                put(im, x + i, y + j, keys[ch])


def stamp_top(im, x, y):
    for j, r in enumerate([" 22 ", "2211"]):
        for i, ch in enumerate(r):
            if ch != " ":
                put(im, x + i, y + j, "V2" if ch == "2" else "V1")


def stamp_side(im, x, y):
    """A side-face pip, foreshortened: 2 x 3, V1 with a V4 lit lower lip."""
    for j, r in enumerate(["11", "11", "44"]):
        for i, ch in enumerate(r):
            put(im, x + i, y + j, "V1" if ch == "1" else "V4")


CRACK1 = [[(25, 16), (26, 19), (24, 21), (25, 23), (24, 25), (22, 28), (23, 31), (21, 33)]]
CRACK2 = [[(25, 16), (26, 19), (24, 21), (25, 23), (24, 25), (22, 28), (23, 31), (21, 33), (22, 36), (20, 39)],
          [(38, 32), (40, 29), (42, 31), (43, 28)],
          [(31, 41), (31, 37), (29, 34)]]


def paint_cracks(im, level):
    if level <= 0:
        return
    paths = CRACK1 if level == 1 else CRACK2
    for n, p in enumerate(paths):
        px = line4(p)
        for x, y in px:
            if key_at(im, x, y) not in (None, "N1"):
                put(im, x, y, "V1")
        if level >= 2 and n == 0:
            # widened: a V2 lip on the lit side of the main crack
            for x, y in px:
                if key_at(im, x + 1, y) not in (None, "N1", "V1"):
                    put(im, x + 1, y, "V2")


def die(crack=0, seam=False, with_cradle=True):
    """The loaded die set in its cradle. seam=True paints the re-forming
    seams: kintsugi gold, F6 down the seam with F5 either side (never F4)."""
    F = Frame(CW, CH)
    c = F.c
    front, top, side = faces(c, notch=crack >= 2)
    F.add(side, SIDE, shadow=0, clean=False)
    F.add(top, TOP, shadow=0, clean=False)
    F.add(front, FRONT, shadow=0, clean=False)
    im = F.render(rim_key=None)
    # one shaded front plane: N7, an N6 base shadow (2 rows over the cradle),
    # an N8 worn highlight down the front-left edge (the third tone)
    for x in range(FX0, FX1):
        for y in (FY1 - 2, FY1 - 1):
            if key_at(im, x, y) == "N7":
                put(im, x, y, "N6")
    for y in range(FY0 + 1, FY0 + 9):
        if key_at(im, FX0, y) == "N7":
            put(im, FX0, y, "N8")
    # top: Candle N8 plane, the far edge one step down (N7)
    for x in range(FX0, FX1 + DX + 1):
        for y in range(FY0 + DY, FY0 + DY + 2):
            if key_at(im, x, y) == "N8":
                put(im, x, y, "N7")
    for x, y in PIPS_FRONT:
        stamp_front(im, FX0 + x, FY0 + y)
    stamp_lead(im, FX0 + LEAD[0] - 3 + 2, FY0 + LEAD[1] - 3 + 1)
    stamp_top(im, FX0 + 14, FY0 + DY // 2 - 1)
    stamp_side(im, FX1 + 1, FY0 + 1)
    stamp_side(im, FX1 + 3, FY0 + 8)
    paint_cracks(im, crack)
    if seam:
        paths = CRACK2 if crack >= 2 else CRACK1
        for n, p in enumerate(paths):
            px = line4(p)
            for x, y in px:
                if key_at(im, x, y) not in (None, "N1"):
                    put(im, x, y, "F6")
            for x, y in px:
                for nx in (x - 1, x + 1):
                    if key_at(im, nx, y) not in (None, "N1", "F6"):
                        put(im, nx, y, "F5")
    if with_cradle:
        out = cradle()
        paste(out, outline(despeckle(im, protect=("F6", "F5"))), 0, 0)
        paste(out, claws(), 0, 0)
        return out
    return despeckle(im, protect=("F6", "F5"))


def chip_piece(k1="N6", k2="N7"):
    """A flying chip of ivory: 3 x 2 with an Ink outline."""
    im = blank(3, 2)
    for x in range(3):
        put(im, x, 0, k2)
        put(im, x, 1, k1)
    return outline(im)


def shifted(im, dx):
    out = blank(CW, CH)
    paste(out, im, dx, 0)
    return out


def hit_anim(before, after):
    """Flash and shudder: frame 0 Candle silhouette nudged right with a chip
    leaving the top-right corner; frame 1 the new damage state nudged left,
    the chip further out; frame 2 the new state at rest."""
    f0 = shifted(flash(before, keep=("V1", "V2")), 1)
    paste(f0, chip_piece(), 46, 12)
    f1 = shifted(after, -1)
    paste(f1, chip_piece(), 49, 7)
    f2 = after.copy()
    paste(f2, chip_piece("N5", "N6"), 51, 4)
    return [f0, f1, f2]


# --------------------------------------------------------------- break and form
SEEDS = [(17, 30), (31, 29), (41, 26), (17, 43), (30, 42), (41, 38), (28, 20)]
CENTRE = (28, 34)


def chunks_of(im):
    a = arr(im)
    yy, xx = np.mgrid[0:CH, 0:CW]
    jit = np.sin(xx * 1.7 + yy * 0.9) * 1.6
    d = np.stack([np.hypot(xx - sx, yy - sy) + jit for sx, sy in SEEDS])
    lab = np.argmin(d, axis=0)
    out = []
    for i in range(len(SEEDS)):
        m = (lab == i) & (a[..., 3] > 0)
        ch = cut(im, m)
        bb = ch.getbbox()
        out.append((outline(ch.crop(bb)), bb[0], bb[1]))
    return out


def rot_free(im, ang):
    pad = int(max(im.width, im.height))
    big = blank(im.width + 2 * pad, im.height + 2 * pad)
    paste(big, im, pad, pad)
    return crop_alpha(rotsprite(big, ang, (big.width / 2, big.height / 2)))[0]


def scatter(chs, t, lift, spin):
    im = cradle()
    order = sorted(range(len(chs)), key=lambda i: SEEDS[i][1])
    for i in order:
        ch, x0, y0 = chs[i]
        sx, sy = SEEDS[i]
        vx, vy = sx - CENTRE[0], sy - CENTRE[1]
        n = math.hypot(vx, vy) or 1
        dx = vx / n * t
        dy = vy / n * t * 0.5 - lift
        r = ch
        if spin:
            r = rot_free(ch, spin * (1 if vx >= 0 else -1) * (1 + (i % 3) * 0.4))
        x = int(round(x0 + ch.width / 2 + dx - r.width / 2))
        y = int(round(y0 + ch.height / 2 + dy - r.height / 2))
        y = min(y, CH - r.height)
        x = max(0, min(CW - r.width, x))
        paste(im, r, x, y)
    return im


def rubble():
    """Settled shards on the floor: low, outlined, each at least 3 px."""
    im = cradle()
    chs = chunks_of(die(crack=2, with_cradle=False))
    spots = [(5, 90), (14, 30), (30, 160), (44, 75), (51, 20), (22, 115), (38, 50)]
    for (ch, x0, y0), (cx, ang) in zip(chs, spots):
        r = rot_free(ch, ang)
        h = min(r.height, 8)
        r = r.crop((0, r.height - h, r.width, r.height)) if ang in (90, 160, 115) else r.crop((0, 0, r.width, h))
        r = outline(crop_alpha(cut(r, arr(r)[..., 3] > 0))[0])
        # shards in front of the cradle lie on the floor; the ones over it
        # rest on its top
        floor = CH if (cx < FX0 - 3 or cx > FX1 + 4) else CY0 + 1
        paste(im, r, int(cx - r.width / 2), floor - r.height)
    return im


def sparkle(im, x, y, big=False):
    """Gold glint: a Spark F6 plus, arms 1 px (or 2 px when big)."""
    n = 2 if big else 1
    put(im, x, y, "F6")
    for k in range(1, n + 1):
        for dx, dy in ((k, 0), (-k, 0), (0, k), (0, -k)):
            put(im, x + dx, y + dy, "F6")


def dust2(im, pts):
    for x, y, k in pts:
        mote(im, x, y, k, 2)


def anims():
    idle = die()
    c1 = die(crack=1)
    c2 = die(crack=2)
    hit = hit_anim(idle, c1)
    hit2 = hit_anim(c1, c2)
    body2 = die(crack=2, with_cradle=False)
    chs = chunks_of(body2)
    b0 = flash(c2, keep=("V1", "V2", "W1", "W2", "W3", "W4", "F5", "F6"))
    brk = [b0, scatter(chs, 3, 0, 0), scatter(chs, 9, 6, 25), scatter(chs, 15, 0, 60), scatter(chs, 18, -10, 90),
           rubble()]
    for im, n in ((brk[1], 6), (brk[2], 6), (brk[3], 4), (brk[4], 3)):
        pts = []
        for k in range(n):
            a = k * 2.2 + n
            pts.append((int(28 + math.cos(a) * (8 + n)), int(30 + math.sin(a) * (4 + n / 2)), "V4" if k % 2 else "V3"))
        dust2(im, pts)
    brk = [despeckle(f, protect=("F6",)) for f in brk]
    f0 = rubble()
    for x, y in ((10, 41), (30, 34), (46, 42)):
        sparkle(f0, x, y)
    f1 = scatter(chunks_of(body2), 12, 4, 45)
    for x, y in ((8, 30), (48, 26), (28, 12)):
        sparkle(f1, x, y, big=True)
    f2 = scatter(chunks_of(body2), 4, 1, 10)
    for x, y in ((6, 24), (50, 30)):
        sparkle(f2, x, y)
    f3 = flash(die(crack=2, seam=True), keep=("V1", "V2", "F5", "F6", "W1", "W2", "W3", "W4"))
    f4 = die(crack=2, seam=True)
    sparkle(f4, 47, 14, big=True)
    f5 = die()
    sparkle(f5, 47, 14)
    form = [despeckle(f, protect=("F6",)) for f in (f0, f1, f2, f3, f4, f5)]
    return [idle], hit, [c1], hit2, [c2], brk, form
