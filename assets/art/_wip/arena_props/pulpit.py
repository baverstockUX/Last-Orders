"""arena_pulpit: the Drowned Choirmaster's carved stone pulpit (Act 2 basin).

Round 5: a pulpit, not a font. A tall, narrow carved drum (38 px across,
57 px tall) on a two-step plinth, its lower third wet Steel-ramp stone under
the old tide line, the upper part dry neutral stone (lifted one step from
round 4: N4 body, N5 face, N6 top band) carved with a lyre roundel over two
lancet niches; a lit cornice, and on it the lectern post and slanted desk
carrying the sodden hymnal. A short stone stair of four steps climbs the
left side with an iron hand rail on two newel posts, so the silhouette is
vertical with a stair, the way a pulpit reads. Weed (Moss ramp) hangs from
the cornice; barnacles crust the plinth and the wet stone.

Cell 144 x 96 (unchanged): the pulpit is 72 x 84 with its stair; the room
on the right is for the topple. Anchor [72, 95], bottom centre of the cell
(the floor under the plinth; the drum is centred on it, the stair sits left).
"""
from __future__ import annotations

import math

from lib import (RGB, Frame, Mat, tf, mask_px, blank, cut, outline, paste, crop_alpha, put, mote, rotsprite, arr, line4,
                 despeckle)
import numpy as np
from PIL import Image

CW, CH = 144, 96
X = 72
B = 95
BREAK_Y = 84
PIVOT = (91, 84)
DR = 19          # drum half width
DT = 30          # drum top (under the cornice)
TIDE = 70        # tide line: wet stone below

WET = Mat(["C1", "C2", "C3", "C4", "C5"], line="C1", light=0.2, shadow=0.3, hl=False)  # round 5: one step up
STONE = Mat(["C1", "C2", "C3", "N5", "N6"], line="C1", light=0.2, shadow=0.25, hl=False)  # round 6: cold Act 2 shadows (C3, C2), N5 and N6 lights
RAIL = Mat(["N3", "N4", "N5", "N6"], line="N2", side=False, hl=False, light=0.4, shadow=0.2)
STONE_HI = Mat(["C2", "C3", "N6", "N7"], line="C2", light=0.25, shadow=0.25, side=False, hl=False)
RECESS = Mat(["C1", "C1", "C1", "C2"], line="C1", light=0.0, shadow=0.35, side=False, hl=False)
# a niche is lit from the top key the other way round: dark under its arch
# (the overhang), N2 back wall, an N3 floor catching the light: three tones
NICHE = Mat(["C3", "C3", "C2", "C1"], line="C1", light=0.34, shadow=0.26, side=False, hl=False)
# round 8: the drowned oak is cold (Soot N2 body, Umbra N3 light, Deep C1
# line): in the Act 2 basin the only warm pixels are the player and loot (4.4)
WOOD = Mat(["C1", "N2", "N2", "N3"], line="C1", side=False, hl=False)
PAGE = Mat(["N6", "N7", "N7", "N8"], line="N6", side=False, hl=False, light=0.5, shadow=0.0)
COVER = Mat(["C1", "C1", "C2", "C3"], line="C1", side=False, hl=False, light=0.3, shadow=0.0)
WEED = Mat(["L1", "L1", "L2", "L3"], line="L1", side=False, hl=False, light=0.3, shadow=0.2)
BARN = Mat(["N3", "N5", "N6", "N7"], line="N3", side=False, hl=False)
RIM = None


def poly_prof(prof, cx=X):
    left = [(cx - w, y) for y, w in prof]
    right = [(cx + w, y) for y, w in prof[::-1]]
    return left + right


def weed_strand(G, x, y, ln, phase, amp=1.2, sway=0.0, r_min=0.6):
    """A hanging moss strand: a tapered chain from its root at (x, y). sway
    moves the tip sideways (whole px at the tip, the root fixed), so the idle
    loop reads; r_min keeps the strand 2 px wide when the pulpit is tilted."""
    pts, rad = [], []
    n = max(3, int(ln / 3))
    for i in range(n + 1):
        t = i / n
        pts.append((x + amp * t * math.sin(phase + t * 2.6) + sway * t * t, y + t * ln))
        rad.append(max(r_min, 1.1 - 0.5 * t))
    return G.chain(pts, rad)


class Geo:
    """Shape helpers that rotate cell-space geometry by ang about PIVOT and
    then move it by (dx, dy)."""

    def __init__(self, c, ang=0.0, dx=0.0, dy=0.0):
        self.c, self.ang, self.dx, self.dy = c, ang, dx, dy

    def xf(self, pts):
        return tf(pts, self.dx, self.dy, self.ang, PIVOT)

    def poly(self, pts):
        return self.c.poly(self.xf(pts))

    def rect(self, x0, y0, x1, y1):
        if not self.ang:
            return self.c.rect(x0 + self.dx, y0 + self.dy, x1 + self.dx, y1 + self.dy)
        return self.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)])

    def ellipse(self, cx, cy, rx, ry, rot=0.0):
        p = self.xf([(cx, cy)])[0]
        return self.c.ellipse(p[0], p[1], rx, ry, rot=rot - self.ang)

    def line(self, p0, p1, width=1.0):
        a, b = self.xf([p0, p1])
        return self.c.line(a, b, width)

    def chain(self, pts, radii):
        return self.c.chain(self.xf(pts), radii)

    def px(self, pts):
        return mask_px(self.c, [(math.floor(x), math.floor(y)) for x, y in self.xf([(x + 0.5, y + 0.5) for x, y in pts])])

    def inv_y(self):
        """Pre-transform y of every cell pixel centre (for the break split)."""
        yy, xx = np.mgrid[0:CH, 0:CW]
        px = xx + 0.5 - self.dx
        py = yy + 0.5 - self.dy
        a = -math.radians(self.ang)
        ox, oy = px - PIVOT[0], py - PIVOT[1]
        return (PIVOT[1] + ox * math.sin(a) + oy * math.cos(a), PIVOT[0] + ox * math.cos(a) - oy * math.sin(a))


def stepped_band(G, x0, x1, y0, T):
    """A straight moulding (x0..x1 along its length, top at y0, T px thick)
    drawn at G's angle as an evenly stepped band: each column's top row is
    y0' + floor(dx * tan), so at the topple's whole-number slopes (1/8, 1/4,
    1/2, 1) every step run is the same length; the ends are cut square to
    the band. No raw rotation."""
    a = math.radians(G.ang)
    P0 = G.xf([(x0, y0)])[0]
    L = x1 - x0
    t = math.tan(a)
    Tv = int(round(T / math.cos(a)))
    yy, xx = np.mgrid[0:CH, 0:CW]
    x0i = int(math.floor(P0[0]))
    ytop = math.floor(P0[1]) + np.floor((xx - x0i) * t + 1e-6)
    m = (yy >= ytop) & (yy < ytop + Tv)
    along = (xx + 0.5 - P0[0]) * math.cos(a) + (yy + 0.5 - P0[1]) * math.sin(a)
    return m & (along >= 0) & (along < L)


def pulpit(phase=0.0, drips=(), crack=0, ang=0.0, dx=0.0, dy=0.0, finish=True, sway=(0, 0, 0, 0, 0)):
    """The pulpit drawn from its geometry; ang, dx, dy rotate the whole
    figure about PIVOT and move it (the topple re-draws the top at each
    angle, so the outline, the mouldings and the carving stay clean)."""
    F = Frame(CW, CH)
    c = F.c
    G = Geo(c, ang, dx, dy)
    tilted = abs(ang) >= 10
    # stair and rail: four stone steps up the left side, an iron hand rail
    # on two newel posts with three balusters (they stay with the stump)
    for i in range(4):
        x0 = X - 46 + 6 * i
        F.add(G.rect(x0, B - 5 * (i + 1), X - DR - 1, B + 1), STONE, shadow=0, clean=False)
    for i in range(4):
        x0 = X - 46 + 6 * i
        F.over(G.rect(x0, B - 5 * (i + 1), X - DR - 1, B - 5 * (i + 1) + 1), "N6")   # lit tread
    rail_a, rail_b = (X - 44, B - 20), (X - 26, B - 37)
    F.add(G.rect(X - 45, B - 21, X - 42, B - 4), RAIL, shadow=0, clean=False)            # foot newel
    F.add(G.rect(X - 27, B - 38, X - 24, B - 19), RAIL, shadow=0, clean=False)           # head newel
    for t in (0.28, 0.52, 0.76):
        bx = rail_a[0] + (rail_b[0] - rail_a[0]) * t
        by = rail_a[1] + (rail_b[1] - rail_a[1]) * t
        step_top = B - 5 * (int((bx - (X - 46)) // 6) + 1)
        F.add(G.rect(bx - 0.5, by, bx + 1.0, step_top), RAIL, shadow=0, clean=False, rim=False)
    F.add(G.line(rail_a, rail_b, 2.0), RAIL, shadow=0, clean=False)
    F.over(G.px([(X - 44, B - 22), (X - 43, B - 22), (X - 26, B - 39), (X - 25, B - 39)]), "N6")   # newel caps
    # plinth: two wet steps
    F.add(G.rect(X - 25, B - 4, X + 25, B + 1), WET, shadow=0, clean=False)
    F.add(G.rect(X - 22, B - 8, X + 22, B - 4), WET, shadow=0, clean=False)
    F.over(G.rect(X - 21, B - 8, X + 21, B - 7), "C4")
    F.over(G.rect(X - 24, B - 4, X + 24, B - 3), "C4")
    # drum: wet stone under the tide line, dry stone above
    F.add(G.rect(X - DR, TIDE, X + DR, B - 8), WET, shadow=1, clean=False)
    for fx in (-12, -6, 0, 6, 12):
        F.over(G.line((X + fx, TIDE + 3), (X + fx, B - 10), 1.0), "C3")
        F.over(G.line((X + fx - 2, TIDE + 3), (X + fx - 2, B - 10), 1.0), "C5")
        if abs(ang) >= 45:
            # round 8: turned past 45 degrees the flute keeps a shadow side:
            # a 1 px Slate C2 line on the side away from the key light
            F.over(G.line((X + fx + 1, TIDE + 3), (X + fx + 1, B - 10), 1.0), "C2")
    F.add(G.rect(X - DR, DT, X + DR, TIDE), STONE, shadow=2, clean=False)
    F.over(G.rect(X - DR + 1, DT + 3, X + DR - 1, DT + 5), "N6")      # lit band under the top moulding
    F.over(G.rect(X - DR + 1, DT + 5, X - DR + 5, TIDE - 2), "N6")    # lit left flank of the drum
    # mouldings: top, and a base moulding at the tide line
    # round 8: tilted, the mouldings sit flush with the drum, so its long
    # edges step in even runs with no 1 px bumps
    mo = 0 if tilted else 1
    F.add(G.rect(X - DR - mo, DT + 1, X + DR + mo, DT + 3), STONE_HI, shadow=0, clean=False)
    F.add(G.rect(X - DR - mo, TIDE - 2, X + DR + mo, TIDE), STONE_HI, shadow=0, clean=False)
    # roundel with a lyre, high on the front
    F.add(G.ellipse(X, 40.5, 6.5, 5.5), RECESS, shadow=0, clean=tilted)
    lyre = (G.chain([(X - 2.5, 37), (X - 3.5, 39), (X - 2.5, 42), (X, 44)], [0.6] * 4) |
            G.chain([(X + 2.5, 37), (X + 3.5, 39), (X + 2.5, 42), (X, 44)], [0.6] * 4) |
            G.rect(X - 2, 36.5, X + 3, 37.5))
    if tilted:
        # round 7: the 1 px lyre curves break up when the drum turns; a
        # tilted roundel keeps one 2 x 2 lit boss at its centre instead
        F.over(G.rect(X - 1, 39.5, X + 1, 41.5), "N6")
    else:
        F.add(lyre, STONE_HI, shadow=0, clean=False, rim=False)
    # two tall lancet niches under it
    for nx in (X - 9, X + 9):
        arch = [(nx - 4.5, 66), (nx + 4.5, 66), (nx + 4.5, 53), (nx + 2.5, 50), (nx, 48), (nx - 2.5, 50),
                (nx - 4.5, 53)]
        am = G.poly(arch)
        if tilted:
            # round 6: the rotated arch is one whole cluster: spurs and
            # notches cleaned before it is shaded
            from pix import clean_mask
            am = clean_mask(am, passes=2)
        F.add(am, NICHE, shadow=0, clean=False)
        F.over(G.rect(nx - 4.5, 65, nx + 4.5, 66) & am, "N5")
        lip = G.poly([(x_, y_ - 1) for x_, y_ in arch]) & ~am
        if tilted:
            p_ = np.pad(am, 1)
            lip = am & ~p_[:-2, 1:-1]
            lip = np.roll(lip, -1, axis=0) & ~am
        F.over(lip, "N6")
    # cornice: overhangs the drum 6 px each side
    if abs(ang) < 1:
        F.add(G.rect(X - 25, 25, X + 25, 30), STONE_HI, shadow=0, clean=False)
        F.over(G.rect(X - 25, 25, X + 25, 26), "N7")
        F.over(G.rect(X - 25, 29, X + 25, 30), "C3")
    else:
        cm = stepped_band(G, X - 25, X + 25, 25, 5)
        F.add(cm, STONE_HI, shadow=0, clean=False)
        p = np.pad(cm, 1)
        F.over(cm & ~p[:-2, 1:-1], "N7")
        F.over(cm & ~p[2:, 1:-1] & p[:-2, 1:-1], "C3")
    # lectern post, a slanted desk, and on it the open hymnal
    F.add(G.rect(X - 2, 18, X + 2, 25), WOOD, shadow=0, clean=False)
    F.add(G.poly([(X - 15, 20.5), (X + 15, 20.5), (X + 13, 23.5), (X - 13, 23.5)]), WOOD, shadow=0, clean=False)
    F.add(G.poly([(X - 16, 13), (X, 15.5), (X + 16, 13), (X + 16.5, 20.5), (X, 22), (X - 16.5, 20.5)]), COVER,
          shadow=0, clean=False, rim=False)
    lp = [(X - 15, 12), (X - 0.5, 14.5), (X - 0.5, 20), (X - 15, 18.5)]
    rp = [(X + 0.5, 14.5), (X + 15, 12), (X + 15, 18.5), (X + 0.5, 20)]
    F.add(G.poly(lp), PAGE, shadow=0, clean=False, rim=False)
    F.add(G.poly(rp), PAGE, shadow=0, clean=False, rim=False)
    F.over(G.rect(X - 1, 14, X + 1, 21), "N2")    # round 8: the gutter is cold Soot, was Char W1
    for side in ((-1, 1) if not tilted else ()):
        for y0 in (15.0, 18.0):
            pts = [(X + side * 13.5, y0 - 1.6), (X + side * 2, y0 + 0.4)]
            F.over(G.px(line4(pts)), "N4")
        for (dx_, y0) in ((5, 15.0), (10, 18.0)):
            nx = X + side * dx_
            ny = y0 + 0.4 - (dx_ - 2) * 2.0 / 11.5 - 1
            F.over(G.px([(nx, ny), (nx + 1, ny)]), "N3")
    if not tilted:
        F.over(G.rect(X - 1, 21, X + 1, 25), "C4")
    # weed hanging from the cornice, swaying
    for (wx, ln, ph), sw in zip(((X - 22, 13, 0.0), (X - 15, 8, 1.3), (X - 5, 10, 2.1), (X + 11, 9, 0.7),
                                 (X + 20, 15, 1.9)), sway):
        if tilted and abs(ang) >= 40 and wx == X - 22:
            # round 8: no clump on the cornice's outer corner once it is
            # steep, so the corner is one clean step, not doubled
            continue
        if tilted:
            # round 7: a strand cannot hang along a tilted drum; it clings
            # as a 3 x 3 clump under the cornice (one cluster, no tail)
            F.add(G.rect(wx - 1.5, 30, wx + 1.5, 33), WEED, shadow=0, rim=False, line=False, clean=False)
            continue
        F.add(weed_strand(G, wx, 29, ln, phase + ph, amp=2.0, sway=sw, r_min=0.6), WEED,
              shadow=0, rim=False, line=False, clean=True)
    # weed and algae at the tide line
    for wx, ww in ((X - 12, 7), (X + 8, 5)):
        F.over(G.ellipse(wx, TIDE + 1, ww / 2, 1.2), "L1")
    # barnacles
    for bx, by in ((X - 18, B - 3), (X - 14, B - 4), (X + 16, B - 2), (X + 20, B - 3), (X - 6, B - 11),
                   (X + 8, 76), (X + 12, B - 7)):
        F.add(G.poly([(bx - 1.6, by + 1.5), (bx + 1.6, by + 1.5), (bx + 0.6, by - 1.3), (bx - 0.6, by - 1.3)]),
              BARN, shadow=0, rim=False, clean=False)
        F.over(G.px([(bx, by - 1)]), "N3")
    if crack:
        pts = [(X - 18, 84), (X - 11, 85), (X - 5, 83), (X + 1, 85), (X + 7, 83), (X + 13, 84), (X + 18, 83)]
        if crack > 1:
            pts = [(X - 19, 82)] + pts + [(X + 19, 86)]
        F.over(G.px(line4(pts)), "C1")
    if not finish:
        return F
    im = F.render(rim_key=RIM, rim_px=1, rim_top=0.25, rim_side=0.0)
    for d in drips:
        x, y, k = d[:3]
        w, h = (d[3], d[4]) if len(d) > 3 else (2, 2)
        for yy in range(h):
            for xx in range(w):
                put(im, x + xx, y + yy, k)
    return despeckle(im, protect=("T5", "T6"))


# idle: a drip forms under each end of the cornice, falls to the basin and
# splashes, the two ends half a loop apart; the moss sways 1 px at its tips
DRIP_SRC = [(X - 24, 0), (X + 23, 2)]
SWAY = [(0, 0, 0, 0, 0), (1.2, -1.2, 1.2, -1.2, 1.2), (0, 0, 0, 0, 0), (-1.2, 1.2, -1.2, 1.2, -1.2)]


def drips_at(i):
    """(x, y, key, w, h) runs for idle frame i."""
    out = []
    for x, off in DRIP_SRC:
        k = (i + off) % 4
        if k == 0:      # bead swelling under the cornice
            out += [(x, 30, "T5", 2, 1), (x, 31, "T6", 2, 1)]
        elif k == 1:    # falling, a short trail above it
            out += [(x, 42, "T4", 2, 4), (x, 46, "T6", 2, 1), (x, 47, "T5", 2, 2)]
        elif k == 2:    # lower down, stretched by the fall
            out += [(x, 63, "T4", 2, 6), (x, 69, "T6", 2, 1), (x, 70, "T5", 2, 3)]
        else:           # the splash on the basin surface
            out += [(x - 3, B, "T4", 8, 1), (x - 3, B - 2, "T5", 2, 1), (x - 3, B - 3, "T6", 2, 1),
                    (x + 3, B - 2, "T5", 2, 1), (x + 3, B - 3, "T6", 2, 1)]
    return out


# --------------------------------------------------------------- topple
def break_line(xs):
    """The break through the wet drum, in pre-transform space: a 1 px jag."""
    return BREAK_Y + np.round(np.sin(xs * 0.9))


def stair_zone(py, px):
    """The stair and its rail (pre-transform): they stay with the stump."""
    return (px < X - DR - 1) & (py > 52)


SPLIT_Y = 47     # round 6 split (unused from round 7)
SEAM_Y = 25      # round 7: the one seam, along the top of the cornice
BOOK_X = 96     # round 7: the open hymnal lies centred on this column on the sunk body
# round 9: in the held wreck (topple 8 to 10) the hymnal lies on the left
# of the sunk body and the upturned lectern beside it, so the cornice end
# (x 128 to 134) stands 5 px proud of the slab, clear, at the right: the
# one pulpit cue that reads at 1x
BOOK_X_HELD = 84
LECTERN_X = 107
BOOK_Y = 20.5    # the hymnal (pages and most of its cover) lies above this row


def region_mask(region, py, px):
    top = (py < break_line(px)) & ~stair_zone(py, px)
    jag_y = SPLIT_Y + np.round(1.5 * np.sin(px * 0.7))
    jag_x = X + 2 + np.round(1.5 * np.sin(py * 0.8))
    if region == "top":
        return top
    # round 7: the topple breaks at one seam, the top of the cornice (row
    # 25): "body" is the drum and cornice, "head" the lectern post, desk and
    # hymnal; "lectern" and "book" split the head when the hymnal falls out
    if region == "body":
        return top & (py >= SEAM_Y)
    if region == "head":
        return top & (py < SEAM_Y)
    if region == "book":
        return top & (py < BOOK_Y)
    if region == "lectern":
        return top & (py < SEAM_Y) & (py >= BOOK_Y)
    if region == "lower":
        return top & (py >= jag_y)
    if region == "left":
        return top & (py < jag_y) & (px < jag_x)
    if region == "right":
        return top & (py < jag_y) & (px >= jag_x)
    raise ValueError(region)


# --------------------------------------------------------------- round 6 clean-up
DOWN = {"N8": "N7", "N7": "N6", "N6": "N5", "N5": "C3", "C5": "C4", "C4": "C3", "C3": "C2", "C2": "C1",
        "W2": "W1", "W3": "W2", "N3": "N2", "W4": "W3", "L3": "L2", "L2": "L1", "T6": "T5", "T5": "T4", "T4": "T3"}
UP = {"N5": "N6", "C3": "N5"}


def _keymask(a, keys):
    m = np.zeros(a.shape[:2], bool)
    for k in keys:
        c = RGB[k]
        m |= (a[..., 0] == c[0]) & (a[..., 1] == c[1]) & (a[..., 2] == c[2]) & (a[..., 3] > 0)
    return m


def relight(im):
    """Re-lights a tilted piece from the top of the cell (art bible 4.6.1),
    whatever way the carving now faces: the 2 px under every down-facing
    edge step one tone darker (cold, never mauve), the 1 px on every
    up-facing edge of the body stone step one tone lighter."""
    a = arr(im)
    op = a[..., 3] > 0
    ink = _keymask(a, ["N1"])
    body = op & ~ink
    p = np.pad(op, 2)
    h, w = op.shape
    below1 = ~p[3:3 + h, 2:2 + w]
    below2 = ~p[4:4 + h, 2:2 + w]
    above1 = ~p[1:1 + h, 2:2 + w]
    # an Ink pixel counts as the edge: look past it
    pi = np.pad(ink | ~op, 2)
    below1 |= pi[3:3 + h, 2:2 + w] & ~np.pad(op & ~ink, 2)[3:3 + h, 2:2 + w]
    above1 |= pi[1:1 + h, 2:2 + w] & ~np.pad(op & ~ink, 2)[1:1 + h, 2:2 + w]
    dn = body & (below1 | below2)
    upm = body & above1 & ~dn
    out = a.copy()
    for src, dst in DOWN.items():
        out[dn & _keymask(a, [src]), :3] = RGB[dst]
    for src, dst in UP.items():
        out[upm & _keymask(a, [src]), :3] = RGB[dst]
    return Image.fromarray(out, "RGBA")


def thin_ink(im):
    """Removes doubled Ink corners: an Ink pixel with no transparent
    4-neighbour sits inside the line, so it takes its most common non-Ink
    neighbour's colour (the 4-neighbour closure of the line is kept)."""
    for _ in range(2):
        a = arr(im)
        op = a[..., 3] > 0
        ink = _keymask(a, ["N1"])
        p = np.pad(op, 1)
        inner = ink & p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:]
        if not inner.any():
            break
        for y, x in zip(*np.nonzero(inner)):
            cnt = {}
            for dx_, dy_ in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if not ink[y + dy_, x + dx_]:
                    c = tuple(a[y + dy_, x + dx_, :3])
                    cnt[c] = cnt.get(c, 0) + 1
            if cnt:
                a[y, x, :3] = max(cnt.items(), key=lambda kv: kv[1])[0]
        im = Image.fromarray(a, "RGBA")
    return im


def drop_small(im, n=3):
    """Removes loose specks: 8-connected clusters of n px or fewer."""
    from scipy import ndimage as ndi
    a = arr(im)
    op = a[..., 3] > 0
    lab, k = ndi.label(op, structure=np.ones((3, 3)))
    if k:
        sizes = ndi.sum(op, lab, range(1, k + 1))
        a[np.isin(lab, [i + 1 for i, s_ in enumerate(sizes) if s_ <= n])] = 0
    return Image.fromarray(a, "RGBA")


def top_piece(ang, dx=0.0, dy=0.0, crack=0, region="top"):
    """A piece of the top re-drawn at ang about PIVOT: the geometry is
    rotated, then cut to the region (in pre-transform space), shaded,
    outlined once, so every edge, the break edges included, is one Ink
    line with even step runs at the chosen angles."""
    F = pulpit(crack=crack, ang=ang, dx=dx, dy=dy, finish=False)
    G = Geo(F.c, ang, dx, dy)
    py, pxx = G.inv_y()
    keep = region_mask(region, py, pxx)
    if abs(ang) >= 1:
        # round 9: a tipped drum breaks clean, one rigid piece: its foot is
        # a straight cut (pre-transform row BREAK_Y - 1), so at the topple's
        # whole-number slopes the lower edge steps in even runs with the
        # panel above it instead of carrying the ragged break jag round
        keep &= py < BREAK_Y - 1
    F.parts = [(m & keep, mat, o) for m, mat, o in F.parts]
    F.overlays = [(m & keep, k) for m, k in F.overlays]
    im = F.render(rim_key=RIM, rim_px=1, rim_top=0.25, rim_side=0.0)
    if abs(ang) >= 10:
        im = thin_ink(relight(im))
    return moss_clusters(despeckle(im))


def free_piece(region, ang):
    """A piece rendered at ang with its middle at the middle of the cell (so
    it never clips), cropped. Returns the chunk."""
    yy, xx = np.mgrid[0:CH, 0:CW]
    m = region_mask(region, yy + 0.5, xx + 0.5)
    ys, xs = np.nonzero(m)
    cx0, cy0 = xs.mean(), ys.mean()
    p = tf([(cx0, cy0)], 0, 0, ang, PIVOT)[0]
    im = top_piece(ang, dx=CW / 2 - p[0], dy=CH / 2 - p[1], region=region)
    return crop_alpha(im)[0]


def place_piece(dst, chunk, cx, bottom):
    """Pastes a chunk centred on column cx with its lowest row on bottom;
    rows under the water line (B) are cut, the runtime water covers them."""
    tmp = blank(CW, CH)
    paste(tmp, chunk, int(round(cx - chunk.width / 2)), int(round(bottom - chunk.height + 1)))
    a = arr(tmp)
    a[B + 1:] = 0
    paste(dst, Image.fromarray(a, "RGBA"), 0, 0)


def stump_piece(crack=0):
    F = pulpit(crack=crack, finish=False)
    yy, xx = np.mgrid[0:CH, 0:CW]
    py, px = yy + 0.5, xx + 0.5
    keep = (py >= break_line(px)) | stair_zone(py, px)
    F.parts = [(m & keep, mat, o) for m, mat, o in F.parts]
    F.overlays = [(m & keep, k) for m, k in F.overlays]
    return despeckle(F.render(rim_key=RIM, rim_px=1, rim_top=0.25, rim_side=0.0))


def moss_clusters(im):
    """Moss (L ramp) in clusters of 2 px or more: a lone moss pixel takes
    its most common non-moss neighbour, or goes if it sits on the edge."""
    from scipy import ndimage as ndi
    a = arr(im)
    keys = [RGB[k] for k in ("L1", "L2", "L3")]
    lm = np.zeros(a.shape[:2], bool)
    for c in keys:
        lm |= (a[..., 0] == c[0]) & (a[..., 1] == c[1]) & (a[..., 2] == c[2]) & (a[..., 3] > 0)
    lab, n = ndi.label(lm)
    if not n:
        return im
    sizes = ndi.sum(lm, lab, range(1, n + 1))
    for idx in [i + 1 for i, s_ in enumerate(sizes) if s_ < 2]:
        for y, x in zip(*np.nonzero(lab == idx)):
            cnt = {}
            for ddx, ddy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                yy, xx = y + ddy, x + ddx
                if 0 <= yy < a.shape[0] and 0 <= xx < a.shape[1] and not lm[yy, xx]:
                    k = tuple(a[yy, xx]) if a[yy, xx, 3] else None
                    cnt[k] = cnt.get(k, 0) + 1
            best = max(cnt.items(), key=lambda kv: kv[1])[0] if cnt else None
            if best is None:
                a[y, x] = 0
            else:
                a[y, x] = best
    return Image.fromarray(a, "RGBA")


def spray(dst, cols=(), drops=()):
    """Round 5 basin splash: vertical columns of water rising from the
    surface, each with a rounded crown (a narrower top row, then full
    width), T6 crown, T5 body, a T4 foot, Ink line; and rounded droplets
    (4 x 3 with the corners cut, T6 top, T5 body, T4 foot). No spikes, no
    white."""
    im = blank(CW, CH)
    for cx, w, h in cols:
        top = B + 1 - h
        for y in range(top, B + 1):
            d = y - top
            # round 8: the crown steps 2 px in each side, then full width,
            # and the foot flares 2 px each side (every step 2 px)
            ww = max(2, w - 4) if d == 0 else w
            if y >= B - 1:
                ww = w + 4
            x0 = int(round(cx - ww / 2.0))
            k = "T6" if d <= 1 else ("T4" if y >= B - 2 else "T5")
            for x in range(x0, x0 + ww):
                put(im, x, y, k)
    for x, y in drops:
        # round 8: a full 4 x 3 drop (the Ink line rounds it), so no lone
        # 1 px corner pixels: T6 top, T5 body, T4 foot
        for dx_ in range(4):
            for dy_, k in ((0, "T6"), (1, "T5"), (2, "T4")):
                put(im, x + dx_, y + dy_, k)
    im = outline(im)
    a = arr(im)
    a[B + 1:] = 0
    paste(dst, Image.fromarray(a, "RGBA"), 0, 0)


def water_crown(spikes, base=(), drops=()):
    """Round 9 basin splash, modelled on the shipped cask's ale crown: a
    low dome on the water at each base (cx, rx, ry) and tapering spikes
    (bx, tx, height, root radius): each a capsule from a 2.6 to 3 px root on
    the surface to a 0.8 px tip leaning outward, so the crown reads as water
    thrown up, not posts. T5 body, T6 on every up-facing edge and over each
    tip, T4 on the two surface rows, an Ink line; flying drops are 2 x 2
    (T6 over T5) in their own Ink line. Returns a full cell image, cut at
    the floor row (the runtime water covers what is under it)."""
    from pix import Canvas, clean_mask
    c = Canvas(CW, CH)
    m = c.empty()
    for cx, rx, ry in base:
        m |= c.ellipse(cx, B + 1, rx, ry)
    for bx, tx, ht, r0 in spikes:
        m |= c.capsule((bx, B), (tx, B + 1 - ht), r0, 0.8)
    m = clean_mask(m, passes=1) & c.rect(0, 0, CW, B + 1)
    p = np.pad(m, 1)
    up = m & ~p[:-2, 1:-1]
    yy = np.arange(CH)[:, None]
    im = blank(CW, CH)
    for y, x in zip(*np.nonzero(m)):
        k = "T5"
        if up[y, x]:
            k = "T6"
        if y >= B - 1:
            k = "T4"
        put(im, x, y, k)
    # the tips: a 2-row T6 cap
    for bx, tx, ht, r0 in spikes:
        ty = int(B + 1 - ht)
        for y in (ty, ty + 1):
            for x in range(int(tx) - 1, int(tx) + 2):
                if 0 <= x < CW and m[y, x]:
                    put(im, x, y, "T6")
    # a lone T6 step on a spike's slanted edge goes to the body tone, so
    # the lit edge runs in 2 px clusters
    im = despeckle(outline(im))
    d = blank(CW, CH)
    for x, y in drops:
        for dx_, dy_, k in ((0, 0, "T6"), (1, 0, "T6"), (0, 1, "T5"), (1, 1, "T5")):
            put(d, x + dx_, y + dy_, k)
    paste(im, outline(d), 0, 0)
    a = arr(im)
    a[B + 1:] = 0
    del yy
    return Image.fromarray(a, "RGBA")


def drops2(dst, drops):
    """Round 9: 2 x 2 drops (T6 over T5) in an Ink line, over everything."""
    d = blank(CW, CH)
    for x, y in drops:
        for dx_, dy_, k in ((0, 0, "T6"), (1, 0, "T6"), (0, 1, "T5"), (1, 1, "T5")):
            put(d, x + dx_, y + dy_, k)
    a = arr(outline(d))
    a[B + 1:] = 0
    paste(dst, Image.fromarray(a, "RGBA"), 0, 0)


def under(dst, src):
    """Pastes src only where dst is empty (the splash behind the stone)."""
    s = arr(src)
    d = arr(dst)
    m = (s[..., 3] > 0) & (d[..., 3] == 0)
    d[m] = s[m]
    dst.paste(Image.fromarray(d, "RGBA"))


def surface(chunk, cx, bottom, bx=None):
    """The top Ink row of a placed chunk under the hymnal's 24 columns, so
    the book lies on the stone, not over a gap."""
    tmp = blank(CW, CH)
    place_piece(tmp, chunk, cx, bottom)
    a = arr(tmp)[..., 3] > 0
    bx = BOOK_X if bx is None else bx
    cols = a[:, bx - 12:bx + 12]
    tops = [int(np.argmax(c)) for c in cols.T if c.any()]
    # the commonest top row: the book lies flat on the main face of the
    # stone and overlaps any lip that stands a row or two higher
    return max(set(tops), key=tops.count) if tops else B


def open_book(dst, cx, top):
    """Round 7: the hymnal lying open on the wreck, drawn flat, 24 x 5 inside
    an Ink line: the two pages as low humps (Bone N7 with a Candle N8 cluster
    on each, two Ash N5 text dashes), a Char W1 gutter, an N6 row of page
    edges and the C2 cover under them. top is the row its body's lowest row
    rests on (the top of the body it lies on); centred on cx."""
    im = blank(CW, CH)
    x0 = int(round(cx - 12))
    y0 = int(round(top)) - 5
    rows = [(2, 10, "N7"), (1, 11, "N7"), (0, 11, "N7"), (0, 11, "N6"), (0, 11, "C2")]
    for r, (a_, b_, k) in enumerate(rows):
        for x in range(a_, b_ + 1):
            put(im, x0 + x, y0 + r, k)
            put(im, x0 + 23 - x, y0 + r, k)
    for x in (11, 12):
        for r in (1, 2):
            put(im, x0 + x, y0 + r, "N2")
    for x, r in ((4, 0), (5, 0), (17, 0), (18, 0), (3, 1), (4, 1), (16, 1), (17, 1)):
        put(im, x0 + x, y0 + r, "N8")
    for x in (6, 7, 8, 15, 16, 17):
        put(im, x0 + x, y0 + 2, "N5")
    paste(dst, outline(im), 0, 0)


# round 8: the upturned lectern in the water (topple 8 to 10): a wedge, not
# a sliver. The desk lies board-side up, 22 px long, 3 px thick at its left
# end and 7 px at its right (its slant now underneath), a 1 px lit top
# edge; the post stands up out of it with its foot block on top, so the
# piece's Ink line stands 13 px over the floor, one to two rows above the
# phase 2 water line. Tones (cold drowned oak): k Ink, d N6 lit edge,
# c N4, b N3, a N2. Every step is 2 px or more.
LECTERN_UP = ("..........kkkkk.........",
              ".........kcccbak........",
              ".........kccbbak........",
              "..........kcbak.........",
              "..........kcbak.........",
              "..........kcbak.........",
              ".kkkkkkkkkkcbakkkkkkkkk.",
              "kddddddddddddddddddddddk",
              "keeeeeeeeeeeeeeeeeeeeeek",
              "kccbbbbbbbbbbbbbbbbbbaak",
              "kkkkkkcbbbbbbbbbbbbbbaak",
              "......kkkkkcbbbbbbbbbaak",
              ".........kkkkkkbbbbbbaak",
              "..............kkkkkkaaak",
              "..................kkkkkk")
# round 9: the lit edge is N6 the full 24 px of the wedge (its two end
# pixels too) over a C4 wet face row, so the drowned lectern reads on the
# dark basin water
LECTERN_KEYS = {"k": "N1", "d": "N6", "e": "C4", "c": "N4", "b": "N3", "a": "N2"}


def lectern_up(flip_v=False):
    """The upturned lectern chunk (see LECTERN_UP); flip_v turns it post
    down (in the air, still turning)."""
    im = blank(len(LECTERN_UP[0]), len(LECTERN_UP))
    for y, row in enumerate(LECTERN_UP):
        for x, ch in enumerate(row):
            if ch != ".":
                put(im, x, y, LECTERN_KEYS[ch])
    if flip_v:
        im = im.transpose(Image.FLIP_TOP_BOTTOM)
    return im


def join_ink(im, floor=B):
    """Round 8: an Ink pixel that meets the rest of the line only at a
    corner (a 1 px diagonal step, as along a 45 degree edge) gets an Ink
    pixel in an empty cell beside both, so the line steps in even 2 px
    runs and no 1 px Ink fleck stands alone. Fills empty cells only."""
    a = arr(im)
    h, w = a.shape[:2]
    op = a[..., 3] > 0
    ink = _keymask(a, ["N1"])
    p = np.pad(ink, 1)
    lone = ink & ~(p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
    for y, x in zip(*np.nonzero(lone)):
        done = False
        for dx_, dy_ in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
            yy, xx = y + dy_, x + dx_
            if done or not (0 <= yy < h and 0 <= xx < w and ink[yy, xx]):
                continue
            # the empty one of the two cells beside both (the outside)
            for cy, cx in ((y, xx), (yy, x)):
                if 0 <= cy <= floor and 0 <= cx < w and not op[cy, cx]:
                    a[cy, cx, :3] = RGB["N1"]
                    a[cy, cx, 3] = 255
                    op[cy, cx] = ink[cy, cx] = True
                    done = True
                    break
    return Image.fromarray(a, "RGBA")


# angles with whole-number slopes, so the edges step evenly:
# tan = 1/8, 1/4, 1/2, 1 (runs of 8, 4, 2 and 1 px)
A8, A4, A2, A1 = (math.degrees(math.atan(1 / 8)), math.degrees(math.atan(1 / 4)), math.degrees(math.atan(1 / 2)),
                  45.0)
A_2 = math.degrees(math.atan(2.0))      # 63.4: runs of 2 down the long edges
A_4 = math.degrees(math.atan(4.0))      # 76.0


def anims():
    idle = [pulpit(drips=drips_at(i), sway=SWAY[i]) for i in range(4)]
    stump = stump_piece()

    def frame(top, chips=(), crack=0):
        im = blank(CW, CH)
        paste(im, stump if not crack else stump_piece(crack), 0, 0)
        paste(im, top, 0, 0)
        for x, y, k in chips:
            mote(im, x, y, k, 2)
        return join_ink(despeckle(im))

    def seated(ang, dx, dy, **k):
        """The top at ang, moved up if it would cut below the floor."""
        t = top_piece(ang, dx=dx, dy=dy, **k)
        bb = t.getbbox()
        if bb and bb[3] - 1 > B:
            t = top_piece(ang, dx=dx, dy=dy - (bb[3] - 1 - B), **k)
        return t

    tp_ = []
    # round 9: no loose 1 px flecks beside the base in frames 0 to 2 (they
    # read as specks, not debris); the crack and the tip carry the beat
    tp_.append(frame(top_piece(0, crack=1), crack=1))
    tp_.append(frame(top_piece(0, dy=1, crack=2), crack=2))
    tp_.append(frame(seated(A8, 0, 1)))
    tp_.append(frame(seated(A4, 1, 3)))
    tp_.append(frame(seated(A2, 3, 8)))
    # 5 contact: the top at 45 degrees, its foot in the water. Round 9: the
    # splash is a crown of tapering spikes thrown up round the strike and
    # leaning out from it (behind the stone), like the cask's ale crown
    t45 = top_piece(A1, dx=2, dy=0)
    d = B - (t45.getbbox()[3] - 1)
    t45 = top_piece(A1, dx=2, dy=d)
    im = frame(t45)
    a = arr(t45)
    xs = np.nonzero(a[B - 2:B + 1, :, 3].any(axis=0))[0]
    hit_l, hit_r = int(xs.min()), int(xs.max())
    hc = (hit_l + hit_r) / 2.0
    hw_ = (hit_r - hit_l) / 2.0
    cr = water_crown([(hit_l - 3, hit_l - 10, 11, 2.6), (hit_l + 1, hit_l - 4, 15, 2.8),
                      (hit_r - 1, hit_r + 4, 16, 2.8), (hit_r + 3, hit_r + 11, 12, 2.6)],
                     base=[(hc, hw_ + 10, 3.0)])
    paste(im, cr, 0, 0)
    tp_.append(join_ink(despeckle(im, protect=("T4", "T5", "T6"))))
    # 6 (round 7) break-up: one body, one seam (the lectern, desk and hymnal
    # snap off along the top of the cornice and hinge further). Round 9: the
    # crown at its tallest, its spikes leaning out, the first drops leaving
    im = blank(CW, CH)
    paste(im, stump, 0, 0)
    whole = top_piece(A_2, dx=-40, dy=0)
    bb = whole.getbbox()
    ddx = -40 + (CW - 3) - bb[2] - 3
    ddy = (B + 4) - (bb[3] - 1)
    body = top_piece(A_2, dx=ddx, dy=ddy, region="body")
    hinge = (X + 2.5, SEAM_Y)
    hp = tf([hinge], ddx, ddy, A_2, PIVOT)[0]
    hq = tf([hinge], 0, 0, A_4, PIVOT)[0]
    head = top_piece(A_4, dx=hp[0] - hq[0] + 2, dy=hp[1] - hq[1] - 1, region="head")
    for pc in (body, head):
        a_ = arr(pc)
        a_[B + 1:] = 0
        paste(im, Image.fromarray(a_, "RGBA"), 0, 0)
    bb6 = arr(body)[B - 2:B + 1, :, 3].any(axis=0)
    xs6 = np.nonzero(bb6)[0]
    l6, r6 = int(xs6.min()), int(xs6.max())
    cr = water_crown([(l6 - 4, l6 - 15, 17, 2.8), (l6 + 1, l6 - 6, 23, 3.0),
                      (r6 - 1, r6 + 6, 21, 3.0), (r6 + 3, r6 + 13, 15, 2.6)],
                     base=[((l6 + r6) / 2.0, (r6 - l6) / 2.0 + 12, 3.0)],
                     drops=[(l6 - 20, B - 22), (r6 + 15, B - 21)])
    paste(im, cr, 0, 0)
    tp_.append(join_ink(despeckle(im, protect=("T4", "T5", "T6"))))
    # 7 (round 7) mid-fall: the body at 76 degrees half way down, the
    # lectern turning on past it, the hymnal thrown clear. Round 9: the
    # crown breaks: short stubs falling back and the spikes' tips gone to
    # 2 px drops arcing outward
    im = blank(CW, CH)
    paste(im, stump, 0, 0)
    place_piece(im, free_piece("body", A_4), 98, B + 12)
    place_piece(im, lectern_up(flip_v=True), 131, B + 2)   # round 8: the lectern chunk, post down, turning
    place_piece(im, free_piece("book", 40), 116, 62)
    cr = water_crown([(78, 72, 9, 2.6), (84, 81, 6, 2.4), (112, 116, 7, 2.4), (117, 123, 9, 2.6)],
                     base=[(98, 24, 2.6)],
                     drops=[(64, B - 24), (72, B - 31), (58, B - 14), (124, B - 28), (132, B - 33), (139, B - 16)])
    paste(im, cr, 0, 0)
    tp_.append(join_ink(drop_small(despeckle(im, protect=("T4", "T5", "T6")))))
    # 8 the body down on its side and half sunk, the lectern upturned in the
    # water, the hymnal landed open on the body; the drops falling back.
    # Round 9: the lectern lies left of the cornice end, so the cornice lip
    # stands proud of the slab at the right, the one pulpit cue at 1x
    for k, (by, drops) in enumerate(((B + 22, [(62, 82), (70, 72), (60, 64), (136, 70), (140, 84)]),
                                     (B + 28, [(63, 86), (139, 88)]),
                                     (B + 35, [(64, 90)]))):
        im = blank(CW, CH)
        paste(im, stump, 0, 0)
        body90 = free_piece("body", 90)
        place_piece(im, body90, 106, by)
        place_piece(im, lectern_up(), LECTERN_X, B + (0 if k == 0 else 1))
        open_book(im, BOOK_X_HELD, surface(body90, 106, by, BOOK_X_HELD))
        drops2(im, drops)
        tp_.append(join_ink(drop_small(despeckle(im, protect=("T4", "T5", "T6")))))
    idle = [join_ink(f) for f in idle]
    return idle, tp_
