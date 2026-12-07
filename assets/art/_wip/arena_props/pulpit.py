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
STONE = Mat(["N3", "N3", "N4", "N5", "N6"], line="N2", light=0.2, shadow=0.25, hl=False)  # round 5: one step up
RAIL = Mat(["N3", "N4", "N5", "N6"], line="N2", side=False, hl=False, light=0.4, shadow=0.2)
STONE_HI = Mat(["N4", "N5", "N6", "N7"], line="N4", light=0.25, shadow=0.25, side=False, hl=False)
RECESS = Mat(["N1", "N1", "N2", "N3"], line="N1", light=0.0, shadow=0.35, side=False, hl=False)
# a niche is lit from the top key the other way round: dark under its arch
# (the overhang), N2 back wall, an N3 floor catching the light: three tones
NICHE = Mat(["N3", "N3", "N2", "N1"], line="N1", light=0.34, shadow=0.26, side=False, hl=False)
WOOD = Mat(["N1", "W1", "W1", "W2"], line="N1", side=False, hl=False)  # black, drowned oak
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
    F.add(G.rect(X - DR, DT, X + DR, TIDE), STONE, shadow=2, clean=False)
    F.over(G.rect(X - DR + 1, DT + 3, X + DR - 1, DT + 5), "N6")      # lit band under the top moulding
    F.over(G.rect(X - DR + 1, DT + 5, X - DR + 5, TIDE - 2), "N6")    # lit left flank of the drum
    # mouldings: top, and a base moulding at the tide line
    F.add(G.rect(X - DR - 1, DT + 1, X + DR + 1, DT + 3), STONE_HI, shadow=0, clean=False)
    F.add(G.rect(X - DR - 1, TIDE - 2, X + DR + 1, TIDE), STONE_HI, shadow=0, clean=False)
    # roundel with a lyre, high on the front
    F.add(G.ellipse(X, 40.5, 6.5, 5.5), RECESS, shadow=0, clean=False)
    lyre = (G.chain([(X - 2.5, 37), (X - 3.5, 39), (X - 2.5, 42), (X, 44)], [0.6] * 4) |
            G.chain([(X + 2.5, 37), (X + 3.5, 39), (X + 2.5, 42), (X, 44)], [0.6] * 4) |
            G.rect(X - 2, 36.5, X + 3, 37.5))
    F.add(lyre, STONE_HI, shadow=0, clean=False, rim=False)
    # two tall lancet niches under it
    for nx in (X - 9, X + 9):
        arch = [(nx - 4.5, 66), (nx + 4.5, 66), (nx + 4.5, 53), (nx + 2.5, 50), (nx, 48), (nx - 2.5, 50),
                (nx - 4.5, 53)]
        F.add(G.poly(arch), NICHE, shadow=0, clean=False)
        F.over(G.rect(nx - 4.5, 65, nx + 4.5, 66), "N5")
        F.over(G.poly([(x_, y_ - 1) for x_, y_ in arch]) & ~G.poly(arch), "N6")
    # cornice: overhangs the drum 6 px each side
    if abs(ang) < 1:
        F.add(G.rect(X - 25, 25, X + 25, 30), STONE_HI, shadow=0, clean=False)
        F.over(G.rect(X - 25, 25, X + 25, 26), "N7")
        F.over(G.rect(X - 25, 29, X + 25, 30), "N4")
    else:
        cm = stepped_band(G, X - 25, X + 25, 25, 5)
        F.add(cm, STONE_HI, shadow=0, clean=False)
        p = np.pad(cm, 1)
        F.over(cm & ~p[:-2, 1:-1], "N7")
        F.over(cm & ~p[2:, 1:-1] & p[:-2, 1:-1], "N4")
    # lectern post, a slanted desk, and on it the open hymnal
    F.add(G.rect(X - 2, 18, X + 2, 25), WOOD, shadow=0, clean=False)
    F.add(G.poly([(X - 15, 20.5), (X + 15, 20.5), (X + 13, 23.5), (X - 13, 23.5)]), WOOD, shadow=0, clean=False)
    F.add(G.poly([(X - 16, 13), (X, 15.5), (X + 16, 13), (X + 16.5, 20.5), (X, 22), (X - 16.5, 20.5)]), COVER,
          shadow=0, clean=False, rim=False)
    lp = [(X - 15, 12), (X - 0.5, 14.5), (X - 0.5, 20), (X - 15, 18.5)]
    rp = [(X + 0.5, 14.5), (X + 15, 12), (X + 15, 18.5), (X + 0.5, 20)]
    F.add(G.poly(lp), PAGE, shadow=0, clean=False, rim=False)
    F.add(G.poly(rp), PAGE, shadow=0, clean=False, rim=False)
    F.over(G.rect(X - 1, 14, X + 1, 21), "W1")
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
        F.add(weed_strand(G, wx, 29, ln, phase + ph, amp=2.0, sway=sw, r_min=1.05 if tilted else 0.6), WEED,
              shadow=0, rim=False, line=False, clean=not tilted)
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
    return despeckle(im, protect=("T5", "T6", "C5"))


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
            out += [(x, 42, "T4", 1, 4), (x, 46, "T6", 2, 1), (x, 47, "T5", 2, 2)]
        elif k == 2:    # lower down, stretched by the fall
            out += [(x, 63, "T4", 1, 6), (x, 69, "T6", 2, 1), (x, 70, "T5", 2, 3)]
        else:           # the splash on the basin surface
            out += [(x - 3, B, "T4", 8, 1), (x - 3, B - 2, "T5", 1, 1), (x - 2, B - 3, "T6", 1, 1),
                    (x + 4, B - 2, "T5", 1, 1), (x + 3, B - 3, "T6", 1, 1)]
    return out


# --------------------------------------------------------------- topple
def break_line(xs):
    """The break through the wet drum, in pre-transform space: a 1 px jag."""
    return BREAK_Y + np.round(np.sin(xs * 0.9))


def stair_zone(py, px):
    """The stair and its rail (pre-transform): they stay with the stump."""
    return (px < X - DR - 1) & (py > 52)


SPLIT_Y = 47     # the drum snaps here in the break-up frame (under the roundel)


def region_mask(region, py, px):
    top = (py < break_line(px)) & ~stair_zone(py, px)
    jag_y = SPLIT_Y + np.round(1.5 * np.sin(px * 0.7))
    jag_x = X + 2 + np.round(1.5 * np.sin(py * 0.8))
    if region == "top":
        return top
    if region == "lower":
        return top & (py >= jag_y)
    if region == "left":
        return top & (py < jag_y) & (px < jag_x)
    if region == "right":
        return top & (py < jag_y) & (px >= jag_x)
    raise ValueError(region)


def top_piece(ang, dx=0.0, dy=0.0, crack=0, region="top"):
    """A piece of the top re-drawn at ang about PIVOT: the geometry is
    rotated, then cut to the region (in pre-transform space), shaded,
    outlined once, so every edge, the break edges included, is one Ink
    line with even step runs at the chosen angles."""
    F = pulpit(crack=crack, ang=ang, dx=dx, dy=dy, finish=False)
    G = Geo(F.c, ang, dx, dy)
    py, pxx = G.inv_y()
    keep = region_mask(region, py, pxx)
    F.parts = [(m & keep, mat, o) for m, mat, o in F.parts]
    F.overlays = [(m & keep, k) for m, k in F.overlays]
    return moss_clusters(despeckle(F.render(rim_key=RIM, rim_px=1, rim_top=0.25, rim_side=0.0)))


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
            ww = max(2, w - 4) if d == 0 else (w - 2 if d == 1 else w)
            if y >= B - 1:
                ww = w + 2
            x0 = int(round(cx - ww / 2.0))
            k = "T6" if d <= 1 else ("T4" if y >= B - 2 else "T5")
            for x in range(x0, x0 + ww):
                put(im, x, y, k)
    for x, y in drops:
        for dx_, dy_, k in ((1, 0, "T6"), (2, 0, "T6"), (0, 1, "T5"), (1, 1, "T6"), (2, 1, "T5"), (3, 1, "T5"),
                            (1, 2, "T4"), (2, 2, "T4")):
            put(im, x + dx_, y + dy_, k)
    im = outline(im)
    a = arr(im)
    a[B + 1:] = 0
    paste(dst, Image.fromarray(a, "RGBA"), 0, 0)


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
        return despeckle(im)

    def seated(ang, dx, dy, **k):
        """The top at ang, moved up if it would cut below the floor."""
        t = top_piece(ang, dx=dx, dy=dy, **k)
        bb = t.getbbox()
        if bb and bb[3] - 1 > B:
            t = top_piece(ang, dx=dx, dy=dy - (bb[3] - 1 - B), **k)
        return t

    tp_ = []
    tp_.append(frame(top_piece(0, crack=1), [(X - 22, 86, "C3"), (X + 20, 85, "C3")], crack=1))
    tp_.append(frame(top_piece(0, dy=1, crack=2), [(X - 24, 90, "C3"), (X + 22, 89, "C3"), (X + 25, 85, "N4")],
                     crack=2))
    tp_.append(frame(seated(A8, 0, 1), [(X - 25, 93, "C3"), (X + 25, 93, "C3"), (X + 28, 88, "N4")]))
    tp_.append(frame(seated(A4, 1, 3)))
    tp_.append(frame(seated(A2, 3, 8)))
    # 5 contact: the top at 45 degrees, its foot in the water; vertical
    # spray 8 to 14 px tall rises on both sides of the strike
    t45 = top_piece(A1, dx=2, dy=0)
    d = B - (t45.getbbox()[3] - 1)
    t45 = top_piece(A1, dx=2, dy=d)
    im = frame(t45)
    a = arr(t45)
    xs = np.nonzero(a[B - 2:B + 1, :, 3].any(axis=0))[0]
    hit_l, hit_r = int(xs.min()), int(xs.max())
    spray(im, cols=[(hit_l - 5, 6, 10), (hit_l - 13, 5, 8), (hit_r + 5, 6, 14), (hit_r + 13, 5, 11)])
    tp_.append(despeckle(im, protect=("T4", "T5", "T6")))
    # 6 break-up: the drum snaps under the roundel and the cornice splits
    # at the lectern: three pieces, each with its own Ink line, a gap between
    # them, turning further as they come down; the spray at its tallest
    im = blank(CW, CH)
    paste(im, stump, 0, 0)
    # the three pieces keep the 63 degree pose of the whole top, each pushed
    # a few px off the break (the lower drum sinks and slides left, the
    # cornice halves lift and part), so the split reads as one moment
    whole = top_piece(A_2, dx=-40, dy=0)
    bb = whole.getbbox()
    ddx = -40 + (CW - 3) - bb[2] - 3
    ddy = (B + 4) - (bb[3] - 1)
    for region, ox, oy in (("lower", -4, 3), ("left", -1, -4), ("right", 3, -1)):
        pc = top_piece(A_2, dx=ddx + ox, dy=ddy + oy, region=region)
        a = arr(pc)
        a[B + 1:] = 0
        paste(im, Image.fromarray(a, "RGBA"), 0, 0)
    spray(im, cols=[(104, 6, 14), (113, 5, 10)], drops=[(48, 62), (122, 64)])
    tp_.append(despeckle(im, protect=("T4", "T5", "T6")))
    # 7 the pieces down and half sunk; the spray breaks into rounded drops
    im = blank(CW, CH)
    paste(im, stump, 0, 0)
    place_piece(im, free_piece("lower", 90), 76, B + 14)
    place_piece(im, free_piece("left", 90 - A8), 100, B + 18)
    place_piece(im, free_piece("right", 90), 121, B + 14)
    spray(im, drops=[(62, 80), (68, 70), (94, 74), (99, 64), (116, 72), (134, 82), (88, 86), (120, 86)])
    tp_.append(despeckle(im, protect=("T4", "T5", "T6")))
    # 8 the wreck sunk (no piece over 16 px above the floor), a last pair of
    # drops falling back; held
    im = blank(CW, CH)
    paste(im, stump, 0, 0)
    place_piece(im, free_piece("lower", 90), 76, B + 26)
    place_piece(im, free_piece("left", 90), 100, B + 30)
    place_piece(im, free_piece("right", 90), 121, B + 24)
    spray(im, drops=[(64, 88), (116, 87)])
    for x, y, k in ((X + 62, B - 1, "N7"), (X - 8, B - 1, "L2")):
        if x + 3 < CW - 1:
            mote(im, x, y, k, 2)
            mote(im, x + 2, y, k, 2)
    tp_.append(despeckle(im, protect=("T4", "T5", "T6")))
    return idle, tp_
