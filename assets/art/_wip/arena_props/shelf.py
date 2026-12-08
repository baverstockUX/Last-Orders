"""arena_shelf: the centre high shelf of the Warden's Cellar (Act 1).

Round 4. The plank is a gameplay platform (an Act 1 perch), so it follows the
art bible's walkable rules (section 6 and 8.2): no Ink anywhere on it. It is
oak: a 1 px mouldy lit lip (M6, with M5 mould creeping into the second row in
patches, W5 lit oak between), an Oak W4 face with W3 grain streaks, a W3 lower
row with W2 grain, a W1 underside row, and W2 end grain at each board end.
Two boards butt over an iron fish plate. In the creak both boards bow as one
beam on an evenly stepped curve with one crack at the joint; in the break
each half hinges down from its end bracket as one straight diagonal with
even step runs, and the stock slides off and falls out of the cell.
The stock (bottles in dark F1 and L1 glass, a stoneware jug, a tankard, two
upright kegs with hoops and lit heads) and the iron knee braces on their
wall plates are dressing and keep the Ink outline.

Cell 160 x 64: rows 0 to 13 hold the stock, the walking surface is row 14,
rows below give the creak and the break room to sag. Anchor [0, 14]: the
plank's top-left corner (the platform convention, stated in sprite.json).
"""
from __future__ import annotations

import math

import numpy as np
from PIL import Image

from lib import (RGB, Frame, Mat, tf, mask_px, blank, cut, outline, paste, crop_alpha, put, mote, arr, key_at,
                 despeckle, line4, rotsprite)

CW, CH = 160, 64
PT = 14          # plank top: the walking surface
PB = 20          # plank bottom (6 px plank)
RIM = "N7"

IRON = Mat(["N2", "N3", "N4", "N5", "N6"], line="N2", side=False, light=0.4, shadow=0.3, hl=False)
# bottle glass one step down from round 3 (art direction: the dressing sits
# under the hero): flat F1 and L1 bodies, one F2 or L2 highlight column
GLASS_G = Mat(["L1", "L1", "L1"], line="L1", side=False, hl=False, flat=True)
GLASS_R = Mat(["F1", "F1", "F1"], line="F1", side=False, hl=False, flat=True)
GLASS_HI = {"L1": "L2", "F1": "F2"}
CORK = Mat(["W2", "W3", "W4"], line="W2", side=False, hl=False)
CROCK = Mat(["N4", "N5", "N6", "N7"], line="N4", side=False, hl=True, light=0.3, shadow=0.3)
BRASS = Mat(["W4", "W5", "W6"], line="W3", side=False, hl=False, light=0.4, shadow=0.0)
KEGW = Mat(["W1", "W2", "W3", "W4"], line="W1", side=False, hl=False, light=0.3, shadow=0.3)
HEADW = Mat(["W4", "W5", "W6"], line="W3", side=False, hl=False, light=0.0, shadow=0.0, flat=True)
PEWTER = Mat(["N3", "N4", "N5", "N6"], line="N3", side=False, hl=False, light=0.3, shadow=0.3)
CASKW = Mat(["W1", "W2", "W3", "W4"], line="W1", side=False, hl=False, light=0.3, shadow=0.3)
LEFT_PIVOT = (9.0, PB)
RIGHT_PIVOT = (151.0, PB)


class Xf:
    """Rotate about a pivot, then move."""

    def __init__(self, ang=0.0, pivot=(0, 0), dx=0.0, dy=0.0):
        self.ang, self.pivot, self.dx, self.dy = ang, pivot, dx, dy

    def __call__(self, pts):
        return tf(pts, self.dx, self.dy, self.ang, self.pivot)

    def p(self, pt):
        return self([pt])[0]

    def inv(self, p):
        x, y = p[0] - self.dx, p[1] - self.dy
        return tf([(x, y)], ang=-self.ang, pivot=self.pivot)[0]


def rect_pts(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


# --------------------------------------------------------------- plank
# grain: (board x offset, row, length); rows 2 and 3 on the W4 face (W3
# streaks that step down a row part way, so each reads as a 2 px cluster),
# row 4 on the W3 band (W2 streaks)
GRAIN = [(4, 2, 5), (9, 3, 4), (17, 3, 6), (27, 2, 4), (31, 3, 3), (40, 2, 6), (50, 3, 5), (58, 2, 4), (62, 3, 3),
         (70, 2, 4), (12, 4, 5), (35, 4, 6), (55, 4, 4), (66, 4, 5)]
MOULD = [(3, 7), (19, 5), (33, 9), (52, 6), (68, 5)]


def plank_key(xb, r, xa, xe):
    """Colour of board pixel at board x xb, row r (0 is the top) for a board
    spanning xa..xe."""
    lx = xb - xa
    if r == 0:
        return "M6"
    if r == 5:
        return "W1"
    if xb < xa + 1 or xb >= xe - 1:
        return "W1"
    if r == 1:
        for mx, n in MOULD:
            if mx <= lx < mx + n:
                return "M5"
        return "W5"
    if xb < xa + 2 or xb >= xe - 2:
        return "W2"   # end grain
    for gx, gr, n in GRAIN:
        if r == gr and gx <= lx < gx + n:
            return "W3" if r < 4 else "W2"
    return "W4" if r < 4 else "W3"


def drop_at(x, sag, side):
    """Rows a board column at cell x has dropped for a sag of `sag` px at the
    split: floor(run * sag / 72) from the outer bracket, so the steps are even
    (72 / sag px each for sag 1, 2, 3, 4, 6, 8, 9, 12, 18)."""
    run = (x - 8) if side < 0 else (151 - x)
    return int(math.floor(max(0, run) * sag / 72.0))


def paint_board(im, xa, xe, sag=0, side=-1, dx=0, crack=None):
    """Paints a board (board x xa..xe, rows PT..PB) column by column: each
    column keeps its 6 rows and drops by drop_at, then moves by dx."""
    for xb in range(xa, xe):
        d = drop_at(xb, sag, side)
        x = xb + dx
        if not 0 <= x < CW:
            continue
        for r in range(PB - PT):
            k = plank_key(xb, r, xa, xe)
            if crack and (xb, r) in crack:
                k = crack[(xb, r)]
                if k is None:
                    continue
            put(im, x, PT + r + d, k)
    return im


# --------------------------------------------------------------- stock
def bottle(F, xf, x, h, mat, w=5):
    """A bottle standing at x (left) on the plank: a 5 px body (never under
    2 px inside its Ink line), a 2 px neck, a cork, one highlight column in
    the next glass tone and a 1 px tall, 2 px wide C6 glint on top of the
    shoulder."""
    c = F.c
    body_h = h - 4
    body = [(x, PT), (x + w, PT), (x + w, PT - body_h + 1), (x + w - 1, PT - body_h), (x + 1, PT - body_h),
            (x, PT - body_h + 1)]
    cx = x + w / 2.0
    neck = rect_pts(cx - 1, PT - h + 1, cx + 1, PT - body_h)
    F.add(c.poly(xf(body)) | c.poly(xf(neck)), mat, shadow=0, clean=False)
    F.add(c.poly(xf(rect_pts(cx - 1, PT - h - 0.5, cx + 1, PT - h + 1))), CORK, shadow=0, clean=False, rim=False)
    hi = GLASS_HI[mat.tones[0]]
    F.over(c.poly(xf(rect_pts(x + 1, PT - body_h + 2, x + 2, PT - 1))), hi)
    F.over(c.poly(xf(rect_pts(x + 1, PT - body_h + 1, x + 3, PT - body_h + 2))), "C6")


def keg(F, xf, x):
    """An upright keg standing at x (left), 11 x 12: an oak body with a
    belly, a lit oak head on top (W5, W6 run), two iron hoops."""
    c = F.c
    cx = x + 5.5
    top = PT - 12
    prof = []
    for i in range(13):
        t = i / 12.0
        prof.append((cx - (4.5 + 1.0 * math.sin(math.pi * t)), top + 12 * t))
    prof += [(2 * cx - px, py) for px, py in prof[::-1]]
    F.add(c.poly(xf(prof)), KEGW, shadow=0, clean=False)
    F.add(c.ellipse(*xf([(cx, top + 0.6)])[0], 4.4, 1.2, rot=-xf.ang), HEADW, shadow=0, clean=False, rim=False, line=False)


def keg_paint(im, xf, x):
    """Round shading, the lit head and the hoops of a keg (after render)."""
    cx = x + 5.5
    top = PT - 12
    # round 5: every opaque pixel is mapped back to the keg (the loop used
    # to cover only the upright keg's box, so a moved or tumbling keg lost
    # its hoops and its three-tone staves)
    ys_, xs_ = np.nonzero(arr(im)[..., 3] > 0)
    for xx, yy in zip(xs_, ys_):
        if True:
            lx, ly = xf.inv((xx + 0.5, yy + 0.5))
            t = (ly - top) / 12.0
            if not 0 <= t < 1:
                continue
            w = 4.5 + 1.0 * math.sin(math.pi * t)
            u = (lx - cx) / w
            if abs(u) >= 0.98:
                continue
            k = key_at(im, xx, yy)
            if not k or k == "N1" or k[0] != "W":
                continue
            if t < 0.12:
                nk = "W6" if abs(u) < 0.35 else "W5"
            elif abs(u) > 0.62:
                nk = "W2"
            elif abs(u) < 0.25:
                nk = "W4"
            else:
                nk = "W3"
            if t > 0.84 and nk in ("W3", "W4"):
                nk = "W2" if nk == "W3" else "W3"
            if 0.26 <= t < 0.34 or 0.70 <= t < 0.78:
                nk = "N7" if abs(u) < 0.5 else "N6"
            elif 0.34 <= t < 0.42 or 0.78 <= t < 0.86:
                nk = "N4"
            put(im, xx, yy, nk)
    return im


def jug(F, xf, x):
    c = F.c
    body = [(x, PT), (x + 8, PT), (x + 8.5, PT - 4), (x + 7, PT - 7.5), (x + 6, PT - 9), (x + 2, PT - 9),
            (x + 1, PT - 7.5), (x - 0.5, PT - 4)]
    F.add(c.poly(xf(body)), CROCK, shadow=0, clean=False)
    handle = c.chain(xf([(x + 7.5, PT - 7), (x + 10, PT - 6.5), (x + 10, PT - 3), (x + 8, PT - 2.5)]), [0.9] * 4)
    F.add(handle, CROCK, shadow=0, rim=False, clean=False)
    F.over(c.poly(xf(rect_pts(x + 1, PT - 4, x + 7.5, PT - 2.5))), "W3")


def tankard(F, xf, x):
    c = F.c
    F.add(c.poly(xf(rect_pts(x, PT - 7, x + 6, PT))), PEWTER, shadow=0, clean=False)
    F.add(c.chain(xf([(x + 6, PT - 6), (x + 8.5, PT - 5.5), (x + 8.5, PT - 2), (x + 6, PT - 1.5)]), [0.9] * 4),
          PEWTER, shadow=0, rim=False, clean=False)
    F.over(c.poly(xf(rect_pts(x, PT - 3, x + 6, PT - 2))), "N3")


# (draw fn, x left, span) per item; span is the plank columns under it
LEFT_ITEMS = [(lambda F, xf: bottle(F, xf, 4, 13, GLASS_G), 4, 5), (lambda F, xf: bottle(F, xf, 9, 11, GLASS_R), 9, 5),
              ("keg", 22, 11), (lambda F, xf: jug(F, xf, 42), 42, 11)]
RIGHT_ITEMS = [(lambda F, xf: tankard(F, xf, 88), 88, 9), ("keg", 104, 11),
               (lambda F, xf: bottle(F, xf, 126, 12, GLASS_G), 126, 5),
               (lambda F, xf: bottle(F, xf, 131, 14, GLASS_R), 131, 5),
               (lambda F, xf: bottle(F, xf, 136, 11, GLASS_G), 136, 5)]


def item_img(spec, xf=None):
    """One stock item rendered on its own at its idle place (outline, rim)."""
    fn, x, _ = spec
    xf = xf or Xf()
    F = Frame(CW, CH)
    if fn == "keg":
        keg(F, xf, x)
    else:
        fn(F, xf)
    im = F.render(rim_key=RIM, rim_px=1, rim_top=0.45, rim_side=0.0)
    if fn == "keg":
        im = keg_paint(im, xf, x)
    return despeckle(im, protect=("C6",))


_ITEMS = {}


def items_cached():
    if not _ITEMS:
        for i, spec in enumerate(LEFT_ITEMS + RIGHT_ITEMS):
            _ITEMS[i] = item_img(spec)
    return _ITEMS


def bracket(F, xf, x, side):
    """An iron knee brace on a wall plate: a 3 px plate standing from just
    above the plank to 12 px under it (two N6 bolt heads), a 2 px arm tight
    under the plank and a 2 px knee running from the plate's foot up to the
    arm, so the shelf is visibly held up. Lit top edges, Ink outline."""
    c = F.c
    F.add(c.poly(xf(rect_pts(x - 1.5, PT - 3, x + 1.5, PB + 13))), IRON, shadow=0, clean=False)
    F.add(c.poly(xf(rect_pts(min(x, x + side * 14), PB, max(x, x + side * 14), PB + 2))), IRON, shadow=0,
          clean=False)
    F.add(c.capsule(*xf([(x + side * 0.5, PB + 11), (x + side * 11, PB + 1.5)]), 1.05), IRON, shadow=0,
          clean=False)
    for by in (PT - 2, PB + 11):
        F.over(mask_px(c, xf([(x + 0.5, by + 0.5)])), "N6")
        F.over(mask_px(c, xf([(x - 0.5, by + 0.5)])), "N6")


def centre_bracket(F, xf):
    """An iron fish plate under the butt joint, 8 x 3 with two bolts: the
    joint the creak breaks."""
    c = F.c
    F.add(c.poly(xf(rect_pts(76, PB, 84, PB + 3))), IRON, shadow=0, clean=False)
    for bx in (77, 82):
        F.over(mask_px(c, xf([(bx + 0.5, PB + 1.5)])), "N6")
        F.over(mask_px(c, xf([(bx + 1.5, PB + 1.5)])), "N6")


# --------------------------------------------------------------- the shelf
def drop_curve(x, sag, side=0):
    """Creak: the two boards bow as one beam between the end brackets, a
    parabola quantised to whole rows, so the sag is an evenly stepped curve
    (long runs at the centre, shorter towards the brackets, every run no
    longer than the one inside it)."""
    u = (x + 0.5 - 80.0) / 72.0
    if abs(u) >= 1:
        return 0
    return int(math.floor(sag * (1 - u * u) + 0.5))


def crack_map(level):
    """The one crack, at the butt joint over the fish plate: a W1 jag
    climbing from the underside (row 4) to the lip, then the joint opening
    (None is an open gap)."""
    m = {}
    path = [(80, 4), (80, 3), (79, 3), (79, 2), (80, 2), (80, 1)]
    n = {0: 0, 1: 1, 2: 3, 3: 5, 4: 6}[min(level, 4)]
    for p in path[:n]:
        m[p] = "W1"
    if level >= 4:
        for r in range(0, 6):
            m[(80, r)] = None
    return m


def paint_board2(im, xa, xe, dropf, dx=0, crack=None):
    """Paints a board column by column (6 rows each), each column dropped by
    dropf(x), then moved by dx."""
    for xb in range(xa, xe):
        d = dropf(xb)
        x = xb + dx
        if not 0 <= x < CW:
            continue
        for r in range(PB - PT):
            k = plank_key(xb, r, xa, xe)
            if crack and (xb, r) in crack:
                k = crack[(xb, r)]
                if k is None:
                    continue
            put(im, x, PT + r + d, k)


def brackets_img():
    F = Frame(CW, CH)
    bracket(F, Xf(), 9, +1)
    bracket(F, Xf(), 151, -1)
    return F.render(rim_key=RIM, rim_px=1, rim_top=0.45, rim_side=0.0)


def centre_img(xf=None):
    F = Frame(CW, CH)
    centre_bracket(F, xf or Xf())
    return F.render(rim_key=RIM, rim_px=1, rim_top=0.45, rim_side=0.0)


ITEMS = LEFT_ITEMS + RIGHT_ITEMS


def item_centre(i):
    _, x, span = ITEMS[i]
    return x + span / 2.0


def shelf_creak(sag, crack, dust=()):
    """Idle and creak: both boards on one stepped curve, the stock seated on
    it, the crack at the joint."""
    dropf = lambda x: drop_curve(x, sag)  # noqa: E731
    im = blank(CW, CH)
    paste(im, brackets_img(), 0, 0)
    paste(im, centre_img(), 0, dropf(80))
    items = items_cached()
    for i, (_, x, span) in enumerate(ITEMS):
        d = max(dropf(xx) for xx in range(x, x + span))
        paste(im, items[i], 0, d)
    cm = crack_map(crack)
    paint_board2(im, 0, 80, dropf, 0, cm)
    paint_board2(im, 80, 160, dropf, 0, cm)
    for x, y, k, s_ in dust:
        mote(im, int(x), int(y), k, s_)
    return clean(im)


def clean(im):
    """Despeckle, four passes: every orphan merges into its neighbours."""
    return despeckle(im, passes=4)


def hinge_drop(sag):
    """Break: each half hinges down about its own outer bracket, one
    straight diagonal per half with even step runs (72 / sag px)."""
    def f(x):
        run = (x - 8) if x < 80 else (151 - x)
        return int(math.floor(max(0, run) * sag / 72.0))
    return f


# --------------------------------------------------------------- round 5 break
# The game tweens the whole sprite from the perch down to the floor while
# break plays, so the break is drawn in place: the joint snaps and the halves
# sag on their brackets, the brackets tear out, each half snaps again and the
# pieces drop into a low wreck pile; the stock tips and tumbles but never
# leaves the cell (2 px clear of every edge). The last two frames are the
# pile the game lands on the floor: dark N3 and N4 planks with an Ink line
# (no lit lip, nothing that reads as a walkable plank), the kegs on their
# sides with hoops, the rest of the stock lying in it.
MARGIN = 2
LOW = CH - 1 - MARGIN   # lowest row anything may reach (61)
DARK_W = {"M6": "W4", "M5": "W3", "W5": "W4"}
DARK_N = {"M6": "N4", "M5": "N4", "W5": "N4", "W4": "N4", "W3": "N3", "W2": "N3", "W1": "N2"}
# round 6: the steep halves (frame 4) and the falling pieces (frame 5) keep
# their form: the lit lip becomes a 1 px Honey W5 top edge (no Act 1 accent
# on a plank that can no longer be walked), the mould row Tan, and the
# underside row Dark oak W2
FALL_W = {"M6": "W5", "M5": "W4", "W5": "W4", "W1": "W2"}
# round 6 wreck planks: oak, never grey (see wreck_key)
WRECK = "wreck"


def wreck_key(i, r, L, grain_off=0):
    """Colour of a wreck plank pixel (column i of L, row r of 6): a Tan W4
    face (no Act 1 lip, no Honey: darker than the standing shelf), one row
    of Oak W3 grain dashes low on it, a Dark oak W2 row and a Char W1
    underside, so the lower third of every plank is in shadow; broken ends (see broken_end). Darker than
    the standing shelf, still oak, and over 3:1 against the cellar floor."""
    if r <= 2:
        return "W4"
    if r == 3:
        return "W3" if ((i + grain_off) // 3) % 2 == 1 else "W4"
    if r == 4:
        return "W2"
    return "W1"


def broken_end(i, r, L):
    """True where a wreck plank's ragged broken ends leave a pixel out: the
    left end splits low, the right end high, in 1 and 2 px steps."""
    if i == 0 and r >= 3:
        return True
    if i == 1 and r >= 5:
        return True
    if i == L - 1 and r <= 2:
        return True
    if i == L - 2 and r == 0:
        return True
    return False


def board_piece(im, x0, y0, L, k, src=0, tone=None, ink=False):
    """A length of plank L px long from cell column x0, its top at row y0
    in its first column and stepping floor(i * k) rows per column i (k is
    +-1/n, so every step run is n px). Board colours come from the plank at
    board x src (grain and mould carry over); tone recolours (DARK_W takes
    the lit lip off, DARK_N is the wreck); ink adds an Ink line round it
    (wreck planks are debris, not platform)."""
    lay = blank(CW, CH)
    for i in range(L):
        x = x0 + i
        if not 0 <= x < CW:
            continue
        d = int(math.floor(i * abs(k) + 1e-6)) * (1 if k >= 0 else -1)
        for r in range(PB - PT):
            if tone == WRECK:
                if broken_end(i, r, L):
                    continue
                kk = wreck_key(i, r, L, src)
            else:
                kk = plank_key(src + i, r, src, src + L)
                if tone:
                    kk = tone.get(kk, kk)
            put(lay, x, y0 + d + r, kk)
    if ink:
        lay = outline(lay)
    paste(im, lay, 0, 0)


def item_pose(i, ang, cx, by):
    """Stock item i re-drawn at ang (about its own middle) with its box
    centred on column cx and its lowest row on by, kept 2 px inside the
    cell."""
    _, x, span = ITEMS[i]
    c0 = x + span / 2.0
    im = item_img(ITEMS[i], Xf(ang, (c0, PT - 6), dx=CW / 2 - c0, dy=CH / 2 - (PT - 6)))
    ch, _, _ = crop_alpha(im)
    px = int(round(cx - ch.width / 2))
    py = int(round(by - ch.height + 1))
    px = max(MARGIN, min(CW - MARGIN - ch.width, px))
    py = max(MARGIN, min(LOW + 1 - ch.height, py))
    return ch, px, py


def bracket_img(side, ang, dx, dy):
    F = Frame(CW, CH)
    x = 9 if side < 0 else 151
    bracket(F, Xf(ang, (x, PT + 6), dx=dx, dy=dy), x, -side)
    return F.render(rim_key=RIM, rim_px=1, rim_top=0.45, rim_side=0.0)


def ride(i, sag, slide):
    """Frames 0 and 1: item i seated on its sagging half, tilted with it,
    slid slide px towards the joint."""
    dropf = hinge_drop(sag)
    side = -1 if i < len(LEFT_ITEMS) else 1
    c0 = item_centre(i)
    cx = c0 - side * slide
    a = math.degrees(math.atan(sag / 72.0)) * -side
    return item_img(ITEMS[i], Xf(a, (c0, PT), dx=cx - c0, dy=dropf(int(cx))))


# final pile pose per item: (angle, centre x, lowest row)
PILE = [(-90, 40, 61), (100, 116, 61), (90, 64, 56), (-100, 86, 61), (80, 98, 60), (-4, 80, 50),
        (95, 126, 61), (90, 52, 61), (86, 106, 55)]
# share of the way from the frame-1 pose to the pile pose, frames 2 to 8
# (gravity: slow then fast), with a sideways tip as each one goes over
T_ITEMS = [0.12, 0.3, 0.55, 0.68]


def tumble(i, f, start):
    """Item i in break frame f (2 to 8): from its frame-1 box (start: cx,
    by) towards its pile pose, rotated on the way."""
    t = T_ITEMS[f - 2]
    a1, x1, y1 = PILE[i]
    x0, y0 = start
    side = -1 if i < len(LEFT_ITEMS) else 1
    a0 = math.degrees(math.atan(12 / 72.0)) * -side
    e = t * t * (3 - 2 * t)
    cx = x0 + (x1 - x0) * e
    by = y0 + (y1 - y0) * (t ** 1.4)
    ang = a0 + (a1 - a0) * min(1.0, t * 1.15)
    return item_pose(i, ang, cx, by)


# round 7: per-item lift (rows above the pile place) in the impact frame 7:
# glass and pewter bounce, the kegs and the jug land dead
BOUNCE = [2, 1, 0, 0, 2, 0, 1, 2, 1]
KEG_LYING = 2
KEG_STANDING = 5
# frame 8: px each item is short of its rest place (it rolls on in frame 9)
ROLL = [-2, -1, 0, 0, 0, 0, 1, 2, 1]


def stock(i, f, start):
    """Item i in break frame f. Frames 2 to 5 follow tumble(); frame 6 is
    the mid-drop (9 px over the pile place, still turning); frame 7 the
    impact (the pile place, light stock BOUNCE rows up); frame 8 the settle
    (the lying keg rocked 1 px, the standing keg tipped back, loose glass
    short of its place); frame 9 at rest."""
    if f <= 5:
        return tumble(i, f, start)
    a1, x1, y1 = PILE[i]
    side = -1 if i < len(LEFT_ITEMS) else 1
    if f == 6:
        # 9 px over the rest row, turned and moved most of the way on from
        # frame 5 (the same path tumble() follows, at t = 0.88)
        x0, _ = start
        a0 = math.degrees(math.atan(12 / 72.0)) * -side
        t = 0.88
        e = t * t * (3 - 2 * t)
        return item_pose(i, a0 + (a1 - a0) * min(1.0, t * 1.15), x0 + (x1 - x0) * e, y1 - 9)
    if f == 7:
        return item_pose(i, a1, x1, y1 - BOUNCE[i])
    if f == 8:
        # the settle: the lying keg rocks 1 px, the standing keg tips back
        # 6 degrees on its chime, loose glass rolls 1 or 2 px further out
        if i == KEG_LYING:
            return item_pose(i, a1, x1 + 1, y1)
        if i == KEG_STANDING:
            return item_pose(i, a1 + 6, x1, y1)
        return item_pose(i, a1, x1 - ROLL[i], y1)
    return item_pose(i, a1, x1, y1)


def ink_board(im, lay):
    """Round 7: a falling board is debris, not platform, from break frame 0
    (no collision): its Ink line goes on round it wherever the frame is
    still empty (stock seated on it keeps its own pixels), then the board."""
    o = outline(lay)
    a = arr(o)
    b = arr(lay)
    ring = (a[..., 3] > 0) & (b[..., 3] == 0)
    d = arr(im)
    sel = ring & (d[..., 3] == 0)
    d[sel] = a[sel]
    im.paste(Image.fromarray(d, "RGBA"))
    paste(im, lay, 0, 0)


def break_frames():
    out = []
    items = items_cached()
    # frames 0 and 1: the joint snaps, the halves sag on their brackets
    # (9 then 12 px at the joint, even 8 and 6 px step runs), the stock
    # rides them, dust and splinters burst from the joint
    burst = [(80, 30, "N7"), (74, 32, "N6"), (86, 31, "N6"), (69, 28, "N7"), (91, 28, "N7")]
    starts = []
    for f, (sag, gap, slide) in enumerate(((9, 2, 0), (12, 3, 1))):
        dropf = hinge_drop(sag)
        gl, gr = -(gap // 2), gap - gap // 2
        im = blank(CW, CH)
        paste(im, brackets_img(), 0, 0)
        paste(im, centre_img(Xf(20 * f, (80, PB + 1.5), dx=-f, dy=dropf(79) + 3 * f)), 0, 0)
        for i in range(len(ITEMS)):
            it = ride(i, sag, slide)
            paste(im, it, 0, 0)
            if f == 1:
                bb = it.getbbox()
                starts.append(((bb[0] + bb[2]) / 2.0, bb[3] - 1))
        lay = blank(CW, CH)
        paint_board2(lay, 0, 80, dropf, gl, crack_map(4))
        paint_board2(lay, 80, 160, dropf, gr, crack_map(4))
        dl, dr = dropf(78), dropf(81)
        for x, y in ((78 + gl, PT + 2 + dl), (78 + gl, PT + 3 + dl), (81 + gr, PT + 1 + dr), (81 + gr, PT + 2 + dr)):
            put(lay, x, y, "W5")
        ink_board(im, lay)
        for x, y, k in burst[: 5 - f]:
            mote(im, x + (x - 80) * f // 2, y + 4 * f, k, 2)
        out.append(clean(im))
    # frames 2 to 8: (brackets, planks, dust) per frame; stock from tumble()
    def planks_v(sag, gap, tone=None):
        def fn(im):
            dropf = hinge_drop(sag)
            gl, gr = -(gap // 2), gap - gap // 2
            lay = blank(CW, CH)
            paint_board2(lay, 0, 80, dropf, gl, crack_map(4))
            paint_board2(lay, 80, 160, dropf, gr, crack_map(4))
            if tone:
                lay = recolour_keys(lay, tone)
            ink_board(im, lay)
        return fn

    def pieces(spec, tone, ink=False):
        def fn(im):
            for x0, y0, L, k, src in spec:
                board_piece(im, x0, y0, L, k, src, tone, ink)
        return fn

    on_wall = lambda im: paste(im, brackets_img(), 0, 0)  # noqa: E731

    def torn(angs, dys, dxs=(0, 0)):
        def fn(im):
            paste(im, bracket_img(-1, angs[0], dxs[0], dys[0]), 0, 0)
            paste(im, bracket_img(+1, angs[1], dxs[1], dys[1]), 0, 0)
        return fn

    plan = [
        # 2: sag 18 at the joint, the stock starting to go over
        (on_wall, planks_v(18, 4), [(64, 40, "N6"), (94, 38, "N7")]),
        # 3: sag 24, the brackets start to pull out of the wall
        (torn((-6, 6), (2, 2)), planks_v(24, 5), [(60, 48, "N6"), (98, 46, "N7"), (72, 52, "N6")]),
        # 4: the halves hang steep (sag 36), the lit lip gone dark; the
        # brackets tear free
        (torn((-24, 24), (8, 8), (4, -4)), planks_v(36, 6, FALL_W), [(70, 58, "N6"), (90, 57, "N6")]),
        # 5 (round 7, new): the second snap. Each half breaks in two about
        # half way along; the outer pieces still hang steep off the tearing
        # brackets while the inner pieces drop and flatten under them
        (torn((-30, 30), (11, 11), (5, -5)),
         pieces([(4, 15, 42, 1 / 2.0, 0), (46, 46, 34, 1 / 5.0, 44), (114, 32, 38, -1 / 2.0, 120),
                 (80, 53, 34, -1 / 5.0, 80)], FALL_W, True),
         [(64, 58, "N6"), (96, 58, "N6"), (80, 40, "N7")]),
        # 6 (round 7): the mid-drop. The outer pieces have torn off and fall
        # flattening (their low ends 4 to 10 px over their pile places, the
        # outer ends still high), the stock tumbling 9 px above its rest
        (torn((-58, 58), (22, 22), (10, -10)),
         pieces([(8, 30, 42, 1 / 3.0, 0), (52, 50, 40, -1 / 8.0, 44), (108, 43, 42, -1 / 3.0, 116),
                 (68, 41, 30, 1 / 4.0, 80)], FALL_W, True),
         [(30, 34, "N6"), (128, 34, "N6"), (80, 30, "N7")]),
    ]
    wreck = pieces([(14, 49, 44, 1 / 8.0, 0), (54, 54, 42, -1 / 8.0, 40), (100, 49, 44, 1 / 8.0, 116),
                    (66, 46, 30, 1 / 6.0, 80)], WRECK, True)
    down = torn((-90, 90), (36, 36), (14, -14))
    # 7 (round 7): the impact. The planks hit the floor in their pile
    # places, dust bursts out low at both ends and from under the middle,
    # the light stock bounces a row or two clear; 8: the settle, the dust
    # lifting and thinning, the lying keg rocked 1 px; 9: at rest, held
    plan += [(down, wreck, [(8, 58, "N6"), (12, 55, "N7"), (148, 58, "N6"), (144, 55, "N7"), (40, 58, "N6"),
                            (118, 58, "N6"), (60, 47, "N6")]),
             (down, wreck, [(5, 52, "N5"), (9, 49, "N6"), (151, 52, "N5"), (147, 49, "N6"), (34, 54, "N5"),
                            (124, 54, "N5"), (62, 43, "N5"), (96, 44, "N5")]),
             (down, wreck, [])]
    for f, (brk, planks, dust) in enumerate(plan, start=2):
        im = blank(CW, CH)
        brk(im)
        planks(im)
        for i in range(len(ITEMS)):
            ch, px, py = stock(i, f, starts[i])
            paste(im, ch, px, py)
        for x, y, k in dust:
            mote(im, x, y, k, 2)
        out.append(clean(im))
    return out


def recolour_keys(im, mp):
    a = arr(im)
    out = a.copy()
    for s_, d_ in mp.items():
        c = RGB[s_]
        sel = (a[..., 0] == c[0]) & (a[..., 1] == c[1]) & (a[..., 2] == c[2]) & (a[..., 3] > 0)
        out[sel, :3] = RGB[d_]
    from PIL import Image
    return Image.fromarray(out, "RGBA")


# slide (px towards the centre, cumulative) of the stock per break frame
SLIDE = [0, 1, 3, 8, 16, 28, 44, 64, 90]


def shelf_break(k, sag, gap, splinters=False, dust=()):
    """Break frame k: the halves hinge down from the end brackets (the
    brackets stay on the wall), the joint open by gap px. The stock slides
    down each slope towards the centre, tilted with its board (re-drawn at
    the angle, never raw-rotated), and tips off the inner end, tumbling as it
    falls out of the cell. The fish plate falls away from frame 2."""
    dropf = hinge_drop(sag)
    gl, gr = -(gap // 2), gap - gap // 2
    im = blank(CW, CH)
    paste(im, brackets_img(), 0, 0)
    if k < 2:
        paste(im, centre_img(), gl, dropf(79))
    else:
        t = k - 1
        paste(im, centre_img(Xf(25 * t, (80, PB + 1.5), dx=-2 * t, dy=dropf(79) + 3 * t * t)), 0, 0)
    ang = math.degrees(math.atan(sag / 72.0))
    for i, spec in enumerate(ITEMS):
        side = -1 if i < len(LEFT_ITEMS) else 1
        c0 = item_centre(i)
        s_ = SLIDE[k] * (1.0 + 0.25 * (abs(c0 - 80) < 40))
        cx = c0 - side * s_
        edge = 78 if side < 0 else 82
        over = (cx - edge) * -side  # > 0 once past the inner end
        a = ang * -side
        if over <= 0:
            dy = dropf(int(cx)) + (1 if side < 0 else 0) * 0
            xf = Xf(a, (c0, PT), dx=cx - c0, dy=dy)
        else:
            # falling: keeps a little of its slide, tumbles, accelerates
            tt = over / 6.0
            dy = dropf(edge) + 4.0 * tt * tt + 3 * tt
            xf = Xf(a - side * 35 * tt, (c0, PT - 5), dx=cx - c0 - side * 0.0, dy=dy)
        paste(im, item_img(spec, xf), 0, 0)
    paint_board2(im, 0, 80, dropf, gl, crack_map(4))
    paint_board2(im, 80, 160, dropf, gr, crack_map(4))
    if splinters:
        dl, dr = dropf(78), dropf(81)
        for x, y in ((78 + gl, PT + 2 + dl), (78 + gl, PT + 3 + dl), (81 + gr, PT + 1 + dr), (81 + gr, PT + 2 + dr)):
            put(im, x, y, "W5")
    for x, y, kk, s2 in dust:
        mote(im, int(x), int(y), kk, s2)
    return clean(im)


def anims():
    idle = [shelf_creak(0, 0)]
    # creak: one shot, 6 x 250 ms = 1.5 s, the PHASE_SHIFT. The sag only
    # grows along the stepped curve (1, 2, 3, 4, 5, 6 px at the centre), the
    # one crack climbs from the underside to the lip and the joint opens on
    # the last frame; 2 x 2 dust falls from the joint.
    sag = [1, 2, 3, 4, 5, 6]
    crk = [1, 2, 2, 3, 3, 4]
    dust = [
        [(79, 26, "N6")],
        [(79, 30, "N6"), (82, 27, "N7")],
        [(79, 35, "N6"), (82, 31, "N7"), (76, 28, "N6")],
        [(79, 40, "N6"), (82, 36, "N7"), (76, 32, "N6"), (85, 29, "N7")],
        [(78, 45, "N6"), (82, 41, "N7"), (76, 37, "N6"), (85, 33, "N7"), (80, 29, "N6")],
        [(78, 50, "N6"), (82, 46, "N7"), (75, 42, "N6"), (86, 38, "N7"), (80, 34, "N6"), (72, 31, "N7"),
         (88, 31, "N6")],
    ]
    creak = [shelf_creak(sag[i], crk[i], dust=[(x, y, k, 2) for x, y, k in dust[i]]) for i in range(6)]
    # break: 9 frames, drawn in place (the game moves the sprite down to
    # the floor); see break_frames
    brk = break_frames()
    return idle, creak, brk
