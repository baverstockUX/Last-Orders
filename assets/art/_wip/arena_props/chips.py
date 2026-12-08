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

import numpy as np

from lib import RGB, rotsprite, step, Frame, Mat, blank, outline, paste, crop_alpha, put, mote, ring_outline, despeckle, arr
from pix import Canvas

CW, CH = 64, 56
X = 32
FLOOR = 55
# chip colours: (groove, edge, turn, body, lit, highlight, spot, dim spot).
# Velvet and Bone are the house chips; one Gold high-roller chip (F5 body)
# sits near the top of every stack, the gambled pile.
TONES = {"velvet": ("V2", "V2", "V3", "V4", "V5", "V6", "N7", "N6"),
         "bone": ("N4", "N3", "N5", "N6", "N7", "N8", "V4", "V3"),
         "gold": ("F3", "F3", "F4", "F5", "F6", "F6", "N8", "N7")}


def order(n):
    """Bottom-up chip colours for an n-chip stack: Velvet and Bone runs,
    the Gold chip second from the top, a Bone chip on top (the N7 cap)."""
    # round 7: the nine are, bottom-up, the three that stay as the pile
    # (Velvet, Gold, Bone) and the six that shed off the top in flyer order
    # read top-down (Bone, Gold, Velvet, Velvet, Bone, Velvet)
    # round 8: the pile is Velvet, Gold, Velvet (a Velvet face on top, so the
    # held pile is not a white-capped cake) and the six shed, top-down, are
    # Bone, Gold, Velvet, Bone, Velvet, Bone; the same 4 Velvet, 2 Gold, 3 Bone
    # round 9: the pile is Bone, Gold, Velvet (three colours, no Velvet run,
    # a bright Velvet face on top) and the stack alternates so no two Velvet
    # chips touch: bottom-up B G V B V G V B V (4 Velvet, 2 Gold, 3 Bone)
    base = ["bone", "gold", "velvet", "bone", "velvet", "gold", "velvet", "bone", "velvet"]
    return base[:n]


def col_tone(i, w):
    """Round 6 cylinder shading across a chip of width w (index into TONES),
    under the top-left key: the outer left column turns away (body), a
    2 px highlight two columns in, the lit left third, the body, then the
    turn tone and a dark right flank 2 px wide (V2 on Velvet, N3 on Bone)."""
    hl = max(1, int(round(0.14 * w)))
    if i == 0:
        return 3
    if hl <= i < hl + 2:
        return 5
    if i < int(round(0.38 * w)):
        return 4
    if i < int(round(0.62 * w)):
        return 3
    if i < w - 2:
        return 2
    return 1


def stack_off(i, n):
    """Round 6: the stack is shaded as one cylinder, not chip by chip: the
    lowest third of the chips sits one tone down, the top third one tone up."""
    if n < 5:
        # round 7: a short pile is lit as one band, but its bottom chip sits
        # a tone down and its top chip a tone up, so it stands off a lit floor
        return -1 if i == 0 else (1 if i == n - 1 else 0)
    f = i / float(n - 1)
    return -1 if f < 0.34 else (1 if f > 0.67 else 0)


# where each spotted chip's 2 px inlay sits across its width, staggered so
# no column of squares runs down the side
MARKS = [0.46, 0.60, 0.40, 0.66, 0.50, 0.56, 0.44, 0.62, 0.52]


def chip_band(im, x0, y0, w, col, body=3, idx=0, off=0, spot=True):
    """One chip seen edge on: cylinder-shaded band shifted by the stack
    tone offset, a 2 px wide inlay spot (2 rows or more) on alternating
    chips only, and the groove tone under its lip."""
    t = TONES[col]
    if col == "gold":
        off = min(off, 0)
    for i in range(w):
        ct = col_tone(i, w) + off
        if col == "bone":
            # round 9: a Bone chip shades top to bottom, not in split lit
            # and grey halves: a lit top band (N7, the highlight N8), a
            # one-step-darker lower band (N6), only the 2 px right flank
            # turning to N5
            for r in range(body):
                k = 4 if r == 0 else 3
                if r == 0 and ct >= 5:
                    k = 5
                if i >= w - 2:
                    k = 2 if r else 3
                put(im, x0 + i, y0 + r, t[k])
        else:
            k = t[max(1, min(5, ct))]
            for r in range(body):
                put(im, x0 + i, y0 + r, k)
        if 1 < i < w - 2:     # round 8: the Ink notch between chips is 2 px deep
            put(im, x0 + i, y0 + body, t[0])
    if not spot:
        return
    rows = range(body)     # round 7: a 2 px insert the full height of the band
    u = MARKS[idx % len(MARKS)]
    xs = int(round(x0 + u * (w - 2)))
    key = t[6] if u < 0.5 else t[7]
    for i in (xs, xs + 1):
        for r in rows:
            put(im, i, y0 + r, key)


def chip_top(im, x0, y_band, w, col):
    """Round 8 cap: the top chip's face as a flat ellipse two rows deep
    (row y_band - 3 stepped 2 px in at each end, row y_band - 2 full width)
    in the lit tone with a 3 x 2 highlight left of centre and the right end
    turning one tone down for 2 px, over a 1 px darker rim row (y_band - 1,
    the turn tone) so the face stands off the chip's edge band: it reads as
    a chip seen from just above, not a domed cap. Every step is 2 px, so the
    Ink line round it has no lone corner pixels."""
    t = TONES[col]
    for r, inset in ((0, 2), (1, 0)):
        y = y_band - 3 + r
        for x in range(x0 + inset, x0 + w - inset):
            put(im, x, y, t[4])
        for x in (x0 + w - inset - 2, x0 + w - inset - 1):
            put(im, x, y, t[3])
    hx = x0 + max(4, int(round(0.28 * w)))
    for x in (hx, hx + 1, hx + 2):
        for y in (y_band - 3, y_band - 2):
            put(im, x, y, t[5])
    for x in range(x0, x0 + w):
        put(im, x, y_band - 1, t[2])


def stack(n=9, bottom=FLOOR, w=18, body=3, lean=None, hazard=True, cx=None, cols=None, offs=None, raw=False, cap=True):
    """The stack bottom-up; lean[i] is the x shift of chip i. The cap adds
    3 px above the top chip."""
    cx = X if cx is None else cx
    lean = lean or [0] * n
    cols = cols or order(n)
    im = blank(CW, CH)
    bodies = body if isinstance(body, (list, tuple)) else [body] * n
    y0 = bottom + 1
    for i in range(n):
        y0 -= bodies[i] + 1
        chip_band(im, cx - w // 2 + lean[i], y0, w, cols[i], bodies[i], idx=i,
                  off=stack_off(i, n) if offs is None else offs[i], spot=(i % 2 == 1))
    if cap:
        chip_top(im, cx - w // 2 + lean[n - 1], y0, w, cols[n - 1])
    if raw:
        return im
    im = outline(im)
    if hazard:
        im = despeckle(ring_outline(im, "F3"))
    return im


# round 8: loose chips hand-keyed as tone maps (digits index TONES: 1 edge,
# 2 turn, 3 body, 4 lit, 5 highlight, 6 inlay; '.' empty), every run and
# step at least 2 px so the 1 px Ink line added round them has no lone
# corner pixels and no chip is under 2 px in either direction (round 7's
# 1 px stepped tilts read as slivers).
CHIP_MAPS = {
    # lying or flying flat, seen edge on: 9 x 3, the lit top row
    "face": ("555555544",
             "333366333",
             "111111111"),
    # lying face up: a 9 x 5 oval (ends stepped 2 px), lit far rim, the face
    # with a 2 x 2 inlay, the turn and the near edge
    "up": ("..55555..",
           "445566444",
           "444466444",
           "222222222",
           "..11111.."),
    # on its rim: 4 x 6, lit on the left, a 2 x 2 inlay
    "edge": ("5533",
             "4433",
             "4663",
             "4663",
             "4433",
             "4411"),
    # tumbling: a 9 x 4 chip tilted by a 2 px step half way down
    "tilt": ("..555555544",
             "..333366333",
             "333333333..",
             "111111111.."),
}


def lone_chip(col, view, flip=False):
    """A loose chip from CHIP_MAPS in the chip's tones, padded 1 px and
    closed in a 1 px Ink line; flip mirrors it (a chip flying left)."""
    t = TONES[col]
    rows = CHIP_MAPS[view]
    im = blank(len(rows[0]) + 2, len(rows) + 2)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                put(im, x + 1, y + 1, t[int(ch)])
    if flip:
        from PIL import Image as _I
        im = im.transpose(_I.FLIP_LEFT_RIGHT)
    return outline(im)


def jag_mask(c, cx, by, spikes, rx, ry):
    m = c.ellipse(cx, by, rx, ry)
    for ang, ln, wd in spikes:
        a = math.radians(ang)
        tip = (cx + math.sin(a) * ln, by - math.cos(a) * ln)
        nx, ny = math.cos(a), math.sin(a)
        m |= c.poly([(cx + nx * wd, by + ny * wd), tip, (cx - nx * wd, by - ny * wd)])
    return m


def impact(dst, rx, ry, spikes, core=True, rim="F3"):
    """Jagged impact at the floor: Bone body, Candle core, Ink line, F3 rim
    (no gold: the gold and Spark colours mean loot and crits). Round 9: the
    puff's floor row is the rim colour too (F3 on the contact frame, Ink on
    the squash), so its outline is closed all round, the floor included."""
    F = Frame(CW, CH)
    c = F.c
    m = jag_mask(c, X, FLOOR, spikes, rx, ry) & c.rect(0, 0, CW, FLOOR + 1)
    F.add(m, Mat(["N6", "N7", "N8"], line="N6", side=False, hl=False, light=0.4, shadow=0.2), shadow=0, rim=False)
    if core:
        F.over(c.ellipse(X, FLOOR, rx * 0.5, ry * 0.7) & m, "N8")
    im = ring_outline(F.render(rim_key=None), rim)
    a = arr(im)
    a[FLOOR + 1:] = 0
    on = a[FLOOR, :, 3] > 0
    a[FLOOR, on, :3] = RGB[rim]
    from PIL import Image
    paste(dst, Image.fromarray(a, "RGBA"), 0, 0)


def streaks(im, spec):
    for x, y0, n in spec:
        for y in range(y0, y0 + n):
            if im.getpixel((x, y))[3] == 0:
                put(im, x, y, "N7" if y >= y0 + n // 2 else "N6")


# round 9: the lean is a rigid rotation, not a shear. The chips that stay
# are the bottom three; the upper block turns as one body about the top
# right corner of the third chip (cell point PIV_X, PIV_Y), drawn upright
# and turned with RotSprite, so its long Ink edges step evenly.
SX0 = X - 3          # the column's centre in burst 2 to 7
SW = 16              # its chip width
SB = FLOOR - 1       # its bottom (the groove row of the lowest chip)
PIV_X, PIV_Y = SX0 - SW // 2 + SW, SB + 1 - 3 * 4


def rigid_block(idxs, ang, dx=0, dy=0, face=False):
    """Round 9: chips idxs (bottom-up stack indices, resting on the pile)
    turned by ang degrees clockwise about the pivot as one rigid block. Each
    cell pixel is mapped back into the upright column (nearest sample) to
    find which chip it belongs to, then shaded in screen space from the top
    key: the row under an up-facing edge of the chip is its lit tone, the
    row over a down-facing edge its turn tone (the shadow side of the
    lean), the rest its body; the 2 px groove between chips is the chip's
    groove tone; alternate chips keep a 2 x 2 inlay. face adds the top
    chip's 2-row face (lit tone) above it. Returns an un-outlined image."""
    cols9 = order(9)
    n = len(idxs)
    a = math.radians(ang)
    ca, sa = math.cos(a), math.sin(a)
    lab = -np.ones((CH, CW), int)       # chip slot j, or -1
    kind = np.zeros((CH, CW), int)      # 0 body, 1 groove, 2 face, 3 spot
    for py in range(CH):
        for px in range(CW):
            X_ = px + 0.5 - (PIV_X + dx)
            Y_ = py + 0.5 - (PIV_Y + dy)
            # inverse of a clockwise (screen) rotation
            u = X_ * ca + Y_ * sa
            v = -X_ * sa + Y_ * ca
            if not (-SW <= u < 0):
                continue
            r = -v                       # rows above the pivot, 0 at the pivot
            if r <= 0:
                continue
            j = int(r // 4) - (idxs[0] - 3)    # slot in this block
            rr = r - 4 * (j + idxs[0] - 3)
            if j < 0:
                continue               # 0..4 from the chip's bottom
            ui = int(math.floor(u + SW))  # 0..SW-1
            if j < n:
                if rr < 1:
                    if 1 < ui < SW - 2:
                        lab[py, px], kind[py, px] = j, 1
                    continue
                lab[py, px] = j
                if j % 2 == 1:
                    xs = int(round(MARKS[(idxs[j]) % len(MARKS)] * (SW - 2)))
                    if xs <= ui <= xs + 1 and 1.6 <= rr < 3.6:
                        kind[py, px] = 3
            elif face and j == n and rr < 3 and (rr < 2 or 2 <= ui < SW - 2):
                lab[py, px], kind[py, px] = n - 1, 2
    im = blank(CW, CH)
    for py, px in zip(*np.nonzero(lab >= 0)):
        j = lab[py, px]
        t = TONES[cols9[idxs[j]]]
        k = kind[py, px]
        if k == 1:
            key = t[0]
        elif k == 2:
            key = t[4]
        elif k == 3:
            key = t[6]
        else:
            same = lambda yy, xx: 0 <= yy < CH and 0 <= xx < CW and lab[yy, xx] == j and kind[yy, xx] in (0, 3)
            if not same(py - 1, px):
                key = t[5] if cols9[idxs[j]] == "velvet" else t[4]
            elif not same(py + 1, px):
                key = t[2]
            else:
                key = t[3]
        put(im, px, py, key)
    return im


def lean_column(n, segments):
    """The burst column: the three chips that stay, upright, then each
    segment (i0, i1, ang, dx, dy) of chips i0..i1-1 as one rigid block
    turned about the pivot (rigid_block). One Ink line round the lot."""
    cols9 = order(9)
    res = stack(n=3, w=SW, cx=SX0, bottom=SB, cols=cols9[:3], offs=[0, 0, 1],
                raw=True, hazard=False, cap=False)
    for i0, i1, ang, dx, dy in segments:
        blk = rigid_block(list(range(i0, i1)), ang, dx, dy, face=(i1 == n and i1 - i0 > 1))
        paste(res, blk, 0, 0)
    if n == 3:
        res = stack(n=3, w=SW, cx=SX0, bottom=SB, cols=cols9[:3], offs=[0, 0, 1],
                    raw=True, hazard=False)
    return despeckle(outline(despeckle(res)))


def anims():
    # Round 9: one nine-chip stack from the gallery to the pile. fall loops
    # two in-flight frames (the second stretched 4 px along the drop).
    # burst: 0 contact (F3 rim closed under the puff), 1 squash (the puff in
    # an Ink line), 2 the tip onset (the upper six turn 8 degrees about the
    # third chip's right corner, the top two lifting a further 6), 3 the
    # lean (four chips as one rigid block at 30 degrees, two shed), 4 the
    # last two of the block at 56 degrees going over, 5 one chip left
    # hanging over the edge, 6 landing, 7 the held pile.
    lean = [0, 0, 1, 1, 1, 0, 0, -1, -1]
    fall = stack(n=9, bottom=FLOOR - 2, w=16, body=[3, 4, 3, 4, 3, 4, 3, 4, 3], lean=lean)
    streaks(fall, ((X - 11, 0, 9), (X + 10, 0, 7), (X - 5, 0, 4), (X + 4, 0, 3)))
    fall2 = stack(n=9, bottom=FLOOR - 2, w=14, body=[4, 4, 4, 4, 3, 4, 4, 4, 4], lean=lean)
    streaks(fall2, ((X - 10, 0, 4), (X + 9, 0, 3)))
    fr = []
    cols9 = order(9)
    # f0 contact (60 ms): the nine chips land upright, the impact flashes under them
    im = blank(CW, CH)
    paste(im, stack(n=9, lean=[0, 0, 0, 0, 0, 0, 1, 1, 1]), 0, 0)
    impact(im, 15, 3, [(-82, 27, 2.0), (82, 27, 2.0), (-60, 16, 2.0), (60, 16, 2.0), (-30, 8, 1.8), (30, 8, 1.8)])
    fr.append(im)
    # f1 squash: the same nine chips upright and level, 3 px shorter and
    # 2 px wider each side; the puff dying in an Ink line
    im = blank(CW, CH)
    paste(im, stack(n=9, w=22, body=[2, 2, 2, 3, 3, 3, 3, 3, 3], lean=[0] * 9, hazard=False), 0, 0)
    impact(im, 13, 2, [(-76, 18, 1.8), (76, 18, 1.8)], core=False, rim="N1")
    fr.append(im)
    # columns for burst 2 to 6: chip count and rigid segments
    COLS = {2: (9, [(3, 7, 8, 0, 0), (7, 9, 14, 0, -1)]),
            3: (7, [(3, 7, 30, 0, 0)]),
            4: (5, [(3, 5, 56, 0, 0)]),
            5: (4, [(3, 4, 16, 1, 0)]),
            6: (3, [])}
    # shed chips by stack index (8 is the top): top-left and view per burst
    # 2 to 6 (None: still in the column), then the rest place (x, rows over
    # the floor) and view for the held frame 7. Round 9: four of the six
    # come to rest face up (the ovals read as chips; flat ones read as sticks)
    flyers = {8: ([None, (40, 10, "tilt"), (47, 6, "tilt"), (52, 24, "edge"), (51, 44, "up")], (52, 0), "up"),
              7: ([None, (33, 16, "tilt"), (43, 14, "tilt"), (46, 31, "edge"), (40, 43, "up")], (40, 0), "up"),
              6: ([None, None, (11, 20, "tilt"), (6, 31, "edge"), (5, 45, "up")], (6, 0), "up"),
              5: ([None, None, (24, 15, "tilt"), (13, 28, "tilt"), (1, 46, "edge")], (1, 0), "edge"),
              4: ([None, None, None, (42, 30, "tilt"), (46, 37, "up")], (46, 6), "up"),
              3: ([None, None, None, None, (8, 36, "tilt")], (9, 7), "face")}
    for k in range(2, 7):
        n, segs = COLS[k]
        im = blank(CW, CH)
        paste(im, lean_column(n, segs), 0, 0)
        for i in sorted(flyers, reverse=True):
            p = flyers[i][0][k - 2]
            if p is None:
                continue
            x, y, view = p
            c = lone_chip(cols9[i], view, flip=x < SX0 - 4)
            paste(im, c, x, min(y, FLOOR + 1 - c.height))
        fr.append(im)
    # f7 settled and held: the three-chip pile (Bone, Gold, Velvet; the
    # Velvet top a tone up, V5 band and face, V6 lip) and the six shed chips
    # round it, four face up
    im = blank(CW, CH)
    paste(im, stack(n=3, lean=[0, 0, 0], hazard=False, w=SW, cx=SX0, cols=cols9[:3], bottom=SB,
                    offs=[0, 0, 1]), 0, 0)
    for i in sorted(flyers, reverse=True):
        path, (rx, ry), rv = flyers[i]
        c = lone_chip(cols9[i], rv)
        paste(im, c, rx, FLOOR + 1 - c.height - ry)
    fr.append(im)
    # round 9: Ink that meets the line only at a corner gets a neighbour,
    # so the turned block's edges step in 2 px runs (cask.join_ink, read only)
    from cask import join_ink
    fr = [despeckle(f) for f in fr]
    fr = [join_ink(f) if i >= 1 else f for i, f in enumerate(fr)]
    return [despeckle(fall), despeckle(fall2)], fr
