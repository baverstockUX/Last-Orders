"""arena_bell: a drowned verdigris bronze bell on a chain (Act 2 basin tool).

Hangs from an iron ceiling plate (the anchor, top centre of the cell). The
body is verdigris in the Drowned Teal ramp with a raised shoulder band, an
inscribed waist band whose glyphs glow cold (T6) while the bell is ready,
and a worn sound bow in the Steel ramp where the clapper strikes. Seen from
a little below, so the dark mouth shows under the lip with the clapper
ball hanging out of it.

Cell 84 x 70 (the bell itself is 36 x 56 with its chain): the extra room is
the swing of the toll and its rings, which keep 2 px clear of every cell
edge. Anchor [42, 0] (round 3 was 72 x 60, anchor [36, 0]).
"""
from __future__ import annotations

import math

from lib import (Frame, Mat, tf, tp, mask_px, put, mote, flash, rotsprite, paste, blank, outline, despeckle, arr,
                 key_at)  # noqa: F401
from pix import clean_mask
import numpy as np

CW, CH = 84, 70      # round 4: room for the toll rings with a 2 px margin
PX, PY = 42, 0       # hook point
CHAIN = 12           # chain length to the canon

IRON = Mat(["N2", "N3", "N4", "N5", "N6"], line="N2", side=False)
MOUTH = Mat(["N1", "T1", "T1"], line="N1", flat=True)

LIVE = {
    "body": Mat(["T2", "T3", "T3"], line="T2", flat=True),
    "band": Mat(["T2", "T3", "T3", "T5"], line="T2", side=False, hl=False, light=0.34, shadow=0.0),
    "bow": Mat(["T4", "T5", "T6", "C6"], line="T3", side=False, hl=False, light=0.4, shadow=0.2),
    "lip": Mat(["T2", "T4", "T5", "T6"], line="T2", side=False, hl=False, light=0.5, shadow=0.0),
    "plaque": ("N6", "N5", "N4"), "rim": "T6", "mouth": MOUTH,
}
DULL = {
    "body": Mat(["T1", "T3", "T3"], line="T1", flat=True),
    "band": Mat(["T1", "T1", "T2", "T3"], line="T1", side=False, hl=False, light=0.5, shadow=0.0),
    "bow": Mat(["C1", "C2", "C3", "C3"], line="C1", side=False, hl=False, light=0.4, shadow=0.2),
    "lip": Mat(["T1", "T2", "T2", "T3"], line="T1", side=False, hl=False, light=0.5, shadow=0.0),
    "plaque": ("N4", "N3", "N2"), "rim": "C4", "mouth": MOUTH,
}

# (y, half width) of the bell profile, y from the canon top (local origin)
PROF = [(2.5, 5.0), (3.5, 7.5), (5.5, 9.2), (8.0, 10.0), (14.0, 10.4), (20.0, 11.2), (26.0, 13.0), (30.0, 14.8),
        (33.0, 16.4), (35.0, 17.4), (37.0, 17.6)]
LIP_Y = 37.0


def hw_at(y):
    for (y0, w0), (y1, w1) in zip(PROF, PROF[1:]):
        if y0 <= y <= y1:
            return w0 + (w1 - w0) * (y - y0) / (y1 - y0)
    return PROF[-1][1] if y > PROF[-1][0] else PROF[0][1]


def body_pts():
    left = [(-w, y) for y, w in PROF]
    right = [(w, y) for y, w in PROF[::-1]]
    return left + [(-PROF[-1][1] + 0.5, LIP_Y + 0.6), (PROF[-1][1] - 0.5, LIP_Y + 0.6)][::1] + right


def band_pts(y0, y1, out=0.4):
    n = 6
    top = [(-hw_at(y0 + (y1 - y0) * i / n) - out, y0 + (y1 - y0) * i / n) for i in range(n + 1)]
    bot = [(hw_at(y1 - (y1 - y0) * i / n) + out, y1 - (y1 - y0) * i / n) for i in range(n + 1)]
    return top + bot


class Pose:
    """World transform of bell-local points: the canon sits at the chain end,
    the whole bell rotated by ang about the hook, then nudged by dx."""

    def __init__(self, ang=0.0, dx=0):
        self.ang = ang
        self.dx = dx
        self.org = (PX, PY + CHAIN)

    def __call__(self, pts):
        w = [(self.org[0] + x, self.org[1] + y) for x, y in pts]
        w = tf(w, ang=self.ang, pivot=(PX, PY))
        return [(x + self.dx, y) for x, y in w]

    def p(self, pt):
        return self([pt])[0]


def chain(F, pose):
    c = F.c
    F.add(c.rect(PX - 4, 0, PX + 4, 2), IRON, shadow=0, clean=False, rim=False)
    end = pose.p((0, 0))
    # links along the chain axis: rings and edge-on bars alternate
    ax, ay = end[0] - PX, end[1] - 2
    ln = math.hypot(ax, ay)
    ux, uy = ax / ln, ay / ln
    ang = math.degrees(math.atan2(ux, uy))
    k = 0
    t = 2.0
    while t < ln - 1:
        cx, cy = PX + ux * (t + 1.5) - 0.0, 2 + uy * (t + 1.5)
        if k % 2 == 0:
            ring = c.ellipse(cx, cy, 1.9, 2.6, rot=ang) & ~c.ellipse(cx, cy, 0.6, 1.2, rot=ang)
            F.add(ring, IRON, shadow=0, clean=False, rim=False)
        else:
            F.add(c.capsule((cx - ux * 1.8, cy - uy * 1.8), (cx + ux * 1.8, cy + uy * 1.8), 0.6), IRON, shadow=0,
                  clean=False, rim=False)
        t += 3.0
        k += 1


def clapper(F, pose, ball=None):
    """Clapper rod from inside the crown to its ball; ball in world coords
    (default: hanging straight down from the bell's axis)."""
    c = F.c
    top = pose.p((0, 26))
    if ball is None:
        ball = pose.p((0, LIP_Y + 4.2))
    F.add(c.capsule(top, ball, 0.7), IRON, shadow=0, rim=False, clean=False)
    F.add(c.ellipse(ball[0], ball[1], 2.8, 2.8), IRON, shadow=0, rim=False, clean=False)
    return ball


def clapper_img(pose, ball):
    F = Frame(CW, CH)
    clapper(F, pose, ball)
    return F.render(rim_key=None)


def bell(ang=0.0, dx=0, look=LIVE, ball=None, ball_front=False, no_clapper=False, drip=None, plaque=True):
    """The bell at a swing angle (rotated geometry about the hook). Bands:
    shoulder ring, two thin waist rings round a hymn-number plaque (the
    story detail: a drowned chorister's board, marks but no letters), the
    emissive sound bow and a lit lip. A hank of weed hangs off the crown."""
    F = Frame(CW, CH)
    c = F.c
    pose = Pose(ang, dx)
    chain(F, pose)
    if not ball_front and not no_clapper:
        clapper(F, pose, ball)
    can = pose.p((0, 0.6))
    F.add(c.ellipse(can[0], can[1], 2.6, 2.4) & ~c.ellipse(can[0], can[1], 1.0, 0.9), IRON, shadow=0, clean=False,
          rim=False)
    body = c.poly(pose(body_pts()))
    F.add(body, look["body"], shadow=0, clean=False)
    # one cast ring at the shoulder, read by its selective line only
    F.add(c.poly(pose(band_pts(14.0, 15.6))) & body, look["body"], shadow=0, clean=False)
    mc = pose.p((0, LIP_Y + 0.8))
    F.add(c.ellipse(mc[0], mc[1], 15.6, 1.7, rot=-ang), look["mouth"], shadow=0, clean=False, rim=False, line=False)
    if ball_front:
        clapper(F, pose, ball)
    # plaque between the waist rings: a pewter board, two rows of marks
    pf, pe, pm = look["plaque"]
    pl = c.poly(pose([(-6, 18.6), (6, 18.6), (6, 24.0), (-6, 24.0)]))
    if plaque:
        F.add(pl, Mat([pm, pe, pe, pf], line=pm, side=False, hl=False, light=0.3, shadow=0.0), shadow=0,
              clean=False, rim=False)
    # verdigris pitting on the shoulder: an uneven dark cluster
    # weed hank off the crown
    w = c.chain(pose([(2.0, 1.5), (3.6, 4.0), (3.4, 7.0), (4.4, 9.5)]), [1.0, 1.0, 0.9, 0.7])
    F.add(w, Mat(["L1", "L1", "L2", "L3"] if look is LIVE else ["L1", "L1", "L1", "L2"], line="L1", side=False,
                 hl=False, light=0.3, shadow=0.3), shadow=0, rim=False, clean=False)
    im = F.render(rim_key=look["rim"], rim_px=2, rim_top=0.45, rim_side=0.0)
    im = shade_bell(im, pose, body & ~(pl if plaque else c.empty()) & ~w, dull=look is DULL)
    if plaque:
        # the choir's sigil cast into the board: a beamed pair of notes (two
        # 2 px heads, two stems, one beam), no letters; pixel by pixel from
        # the board's top-left corner so it stays crisp at every pose
        o = pose.p((-6, 18.6))
        for dx_, dy_ in ((4, 1), (5, 1), (6, 1), (7, 1), (8, 1), (4, 2), (8, 2), (3, 3), (4, 3), (7, 3), (8, 3)):
            put(im, int(math.floor(o[0] + 0.5)) + dx_, int(math.floor(o[1] + 0.5)) + dy_, pm)
    im = ink_lip(im, pose)
    if drip:
        x, y, k = drip
        mote(im, int(x), int(y), k, 2)
    return despeckle(im)


DULL_MAP = {"C6": "T3", "T6": "T3", "T5": "T3", "T4": "T2", "T3": "T2", "T2": "T1", "T1": "T1"}


def shade_bell(im, pose, body_mask, dull=False):
    """Cast bronze under a top key (art bible 4.6.1), recomputed per pose.
    Across the bell (u = -1 at the left edge, +1 at the right) it shades as
    polished metal: a 1 to 2 px T6 specular stripe just left of centre down
    the waist and flare (a C6 core in the waist), T5 either side of it, the
    T4 body, a T2 core band right of centre, T3 towards the right flank.
    The crown carries a T6 shoulder shine; the lip is a lit T5 ring with
    its T6 glint and a T1 underside. Only pixels still in the flat body tone
    are touched, so the selective lines and the bands keep their colours.
    Then a 1 px rim (T5 live, Steel C4 dull) runs round the shoulders and the
    outer edges (4.6), so the bell clears the wall without its ring."""
    a = arr(im)
    body_px = body_mask & (a[..., 3] > 0)
    ys, xs = np.nonzero(body_px)
    for y, x in zip(ys, xs):
        if key_at(im, x, y) != "T3":
            continue
        wx, wy = tf([(x + 0.5 - pose.dx, y + 0.5)], ang=-pose.ang, pivot=(PX, PY))[0]
        lx, ly = wx - pose.org[0], wy - pose.org[1]
        u = lx / max(hw_at(ly), 1.0)
        if ly < 8:
            k = "T6" if (ly < 6 and -0.6 < u < -0.1) else ("T5" if u < 0.35 else "T4")
        elif ly < 14:
            k = "T6" if (ly < 10 and -0.55 < u < -0.3) else ("T5" if u < -0.05 else ("T4" if u < 0.5 else "T3"))
        elif ly < 33.4:
            if -0.42 <= u < -0.24:
                k = "C6" if 18 <= ly < 30 else "T6"
            elif -0.6 <= u < -0.42 or -0.24 <= u < -0.08:
                k = "T5"
            elif 0.22 <= u < 0.52:
                k = "T2"
            elif u >= 0.52:
                k = "T3"
            else:
                k = "T4"
        elif ly < 36.4:
            k = "T6" if -0.5 <= u < -0.3 else ("T5" if u < 0.35 else "T4")
        else:
            k = "T1"
        if dull:
            k = DULL_MAP[k]
        put(im, x, y, k)
    # rim: body pixels that touch the Ink outline, above the lip underside
    a = arr(im)
    op = a[..., 3] > 0
    ink = op & (a[..., 0] == 14) & (a[..., 1] == 10) & (a[..., 2] == 18)
    p = np.pad(ink | ~op, 1)
    touch = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    rk = "C4" if dull else "T5"
    # round 5: the shoulders (crown to the shoulder ring) carry a 2 px rim,
    # T6 live (art bible 4.6), the edge pixel and the one inside it
    p2 = np.pad(touch & body_px, 1)
    touch2 = (p2[:-2, 1:-1] | p2[2:, 1:-1] | p2[1:-1, :-2] | p2[1:-1, 2:]) & body_px & ~touch
    for y, x in zip(*np.nonzero(body_px & (touch | touch2))):
        wx, wy = tf([(x + 0.5 - pose.dx, y + 0.5)], ang=-pose.ang, pivot=(PX, PY))[0]
        ly = wy - pose.org[1]
        k = key_at(im, x, y)
        if (k or "").startswith("N") or k is None:
            continue
        if ly < 14.0:
            put(im, x, y, "C4" if dull else "T6")
        elif touch[y, x] and ly < 35.5 and k not in ("T6", "C6"):
            put(im, x, y, rk)
    return im


def ink_lip(im, pose):
    """Round 5: a full Ink line on the lip. Every bell pixel on the outer
    edge of the lip rows (bell-local y 33 down) that is not iron becomes Ink
    N1, so the mouth and the flare close with one dark line against the
    Act 2 wall."""
    a = arr(im)
    op = a[..., 3] > 0
    p = np.pad(op, 1)
    edge = op & ~(p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:])
    for y, x in zip(*np.nonzero(edge)):
        wx, wy = tf([(x + 0.5 - pose.dx, y + 0.5)], ang=-pose.ang, pivot=(PX, PY))[0]
        lx, ly = wx - pose.org[0], wy - pose.org[1]
        k = key_at(im, x, y)
        if 32.5 <= ly < LIP_Y + 3.0 and abs(lx) > 3.5 and k and k[0] in "TC":
            put(im, x, y, "N1")
    return im


def ring_arcs(im, cx, cy, r, *keys):
    """A solid toll ring, one 1 px layer per key from the outside in (two
    keys: the 2 px toll ring; three: the 3 px recharge ring). Drawn only on
    empty pixels, so it passes behind the bell."""
    from pix import Canvas
    c = Canvas(CW, CH)
    for j, k in enumerate(keys):
        m = c.ellipse(cx, cy, r - j, r * 0.85 - j) & ~c.ellipse(cx, cy, r - j - 1.0, r * 0.85 - j - 1.0)
        ys, xs = np.nonzero(m)
        for y, x in zip(ys, xs):
            if not im.getpixel((int(x), int(y)))[3]:
                put(im, x, y, k)


def ring_ticks(im, cx, cy, r, keys, on, off, phase=0):
    """Round 5 recharge ring: a broken arc, dashes of `on` px with `off` px
    gaps round the ellipse (2 px thick, one 1 px layer per key), so it can
    never be read as the toll's solid ring. Drawn on empty pixels only."""
    from pix import Canvas
    c = Canvas(CW, CH)
    ang = np.degrees(np.arctan2((c.Y - cy) / 0.85, c.X - cx)) % 360
    per = 360.0 / max(1, int(round(2 * math.pi * r / (on + off))))
    seg = ((ang + phase) % per) < per * on / (on + off)
    for j, k in enumerate(keys):
        m = c.ellipse(cx, cy, r - j, r * 0.85 - j) & ~c.ellipse(cx, cy, r - j - 1.0, r * 0.85 - j - 1.0) & seg
        ys, xs = np.nonzero(m)
        for y, x in zip(ys, xs):
            if not im.getpixel((int(x), int(y)))[3]:
                put(im, x, y, k)


def composite_rows(top_im, bottom_im, y_cut):
    """Rows above y_cut from top_im, rows from y_cut down from bottom_im."""
    a = arr(top_im)
    b = arr(bottom_im)
    a[y_cut:] = b[y_cut:]
    from PIL import Image
    return Image.fromarray(a, "RGBA")


def flash_frame(a, pose):
    """The strike (round 5): the bell's exact silhouette at this swing,
    filled Candle N8 inside a 1 px Ink line, with no stray pixel. The
    upright bell is split by its own geometry (canon, body, mouth and weed,
    never the chain links that overlap the canon) and both halves go through
    the same RotSprite as the other toll frames, so the flash has the same
    steps as frames 1 and 3. The chain stays iron; the clapper ball sits dark
    at the strike with a 2 px Candle spark joined to it."""
    from PIL import Image
    up = bell(0, no_clapper=True, plaque=False)
    c = Frame(CW, CH).c
    p0 = Pose(0)
    can = p0.p((0, 0.6))
    geo = (c.poly(p0(body_pts())) | c.ellipse(can[0], can[1], 2.6, 2.4) |
           c.ellipse(*p0.p((0, LIP_Y + 0.8)), 15.6, 1.7) |
           c.chain(p0([(2.0, 1.5), (3.6, 4.0), (3.4, 7.0), (4.4, 9.5)]), [1.0, 1.0, 0.9, 0.7]))
    pg = np.pad(geo, 1)
    geo1 = geo | pg[:-2, 1:-1] | pg[2:, 1:-1] | pg[1:-1, :-2] | pg[1:-1, 2:]
    ua = arr(up)
    sil_a = ua.copy()
    sil_a[~geo1] = 0
    ch_a = ua.copy()
    ch_a[geo1] = 0
    sil = rotsprite(Image.fromarray(sil_a, "RGBA"), a, (PX, PY))
    chn = rotsprite(Image.fromarray(ch_a, "RGBA"), a, (PX, PY))
    m = arr(sil)[..., 3] > 0
    from scipy import ndimage as ndi
    m = ndi.binary_fill_holes(m)
    lab, n = ndi.label(m)
    if n > 1:
        sizes = ndi.sum(m, lab, range(1, n + 1))
        m = lab == (1 + int(np.argmax(sizes)))
    p = np.pad(m, 1)
    edge = m & ~(p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:])
    im = chn.copy()
    ca = arr(im)
    ca[m] = 0
    im = Image.fromarray(ca, "RGBA")
    for y, x in zip(*np.nonzero(m)):
        put(im, x, y, "N1" if edge[y, x] else "N8")
    hit = pose.p((13.0, LIP_Y - 0.5))
    Fb = Frame(CW, CH)
    Fb.add(Fb.c.ellipse(hit[0] - 1.0, hit[1] + 1.5, 2.8, 2.8), IRON, shadow=0, rim=False, clean=False)
    paste(im, Fb.render(rim_key=None), 0, 0)
    # spark: one joined Candle star off the ball (2 px arms), Ink outlined
    sp = blank(CW, CH)
    sx, sy = int(hit[0] + 3), int(hit[1]) + 1
    for dx_, dy_ in ((0, 0), (1, 0), (2, 0), (3, 0), (4, 0), (0, 1), (1, 1), (2, 1), (3, 1), (4, 1),
                     (1, -1), (2, -1), (1, -2), (2, -2), (1, 2), (2, 2), (1, 3), (2, 3)):
        put(sp, sx + dx_, sy + dy_, "N8")
    sp = outline(sp)
    sa = arr(sp)
    ia = arr(im)
    put_m = (sa[..., 3] > 0) & (ia[..., 3] == 0)
    ia[put_m] = sa[put_m]
    return Image.fromarray(ia, "RGBA")


def anims():
    # idle: 8 frames, every one moves: a slow swing of up to 1.6 degrees about
    # the hook (1 px steps at the lip), the clapper lagging a frame behind,
    # and a drop of water forming on the lip and falling (gone before the
    # cell's bottom row)
    angs = [0, 0.8, 1.6, 0.8, 0, -0.8, -1.6, -0.8]
    lag = [0.8, 0, 0.8, 1.6, 0.8, 0, -0.8, -1.6]
    lip = Pose(0).p((9, LIP_Y + 1.6))
    drips = [None, None, (lip[0], lip[1], "T6"), (lip[0], lip[1], "C6"), (lip[0], lip[1] + 2, "C6"),
             (lip[0], lip[1] + 5, "C6"), None, None]
    idle = []
    for i in range(8):
        p = Pose(angs[i])
        ball = Pose(lag[i]).p((0, LIP_Y + 4.2))
        idle.append(bell(angs[i], drip=drips[i], ball=ball))
    # toll, 6 x 60 ms = 0.36 s (the ring's 0.35 s): anticipation, swing,
    # the Candle strike, then two solid 2 px rings (T5 with an Ice C6 core)
    # open out as the bell rebounds and settles
    angs = [-8, 10, 16, 7, -4, 0]
    clap = [-6, 5, None, -3, 3, 0]
    toll = []
    for i, a in enumerate(angs):
        pose = Pose(a)
        if i == 2:
            toll.append(flash_frame(a, pose))
            continue
        up = bell(0, no_clapper=True)
        rimg = rotsprite(up, a, (PX, PY))
        layer = clapper_img(pose, pose.p((clap[i], LIP_Y + 3.6)))
        paste(layer, rimg, 0, 0)
        im = despeckle(layer)
        cc = pose.p((0, 24))
        if i == 3:
            ring_arcs(im, cc[0], cc[1], 25, "T5", "C6")
        elif i == 4:
            ring_arcs(im, cc[0], cc[1], 33, "T4", "T5")
            ring_arcs(im, cc[0], cc[1], 24, "T5", "C6")
        elif i == 5:
            ring_arcs(im, cc[0], cc[1], 34, "T3", "T4")
        toll.append(despeckle(im) if i >= 3 else im)
    # recharge: frame 0 is the dull spent bell (Steel C4 rim so the
    # silhouette still reads, no glow). Frames 1 and 2 relight it in clear
    # bands from the lip upwards (the lower third, then two thirds), a 2 px
    # T6 charge line running across the bell at the top of the lit band, and
    # a faint 3 px ring (T3, T4, T3) drawing in towards the bell as the
    # charge gathers; frame 3 is the bell fully live with the ring closed in
    # tight in the live T4, T5 and C6. The game steps through them by rearm time; it does not loop.
    live = bell(0)
    dull = bell(0, look=DULL)
    top = PY + CHAIN
    cuts = [top + int(LIP_Y * 0.67), top + int(LIP_Y * 0.33)]
    cc = Pose(0).p((0, 24))
    # frame 0, the spent bell, keeps one T3 highlight on the crown's lit
    # shoulder so it does not sink into the Act 2 dark
    dull = dull.copy()
    cr = Pose(0).p((-4.5, 3.5))
    for dx_, dy_ in ((0, 0), (1, 0), (0, 1), (1, 1), (0, 2), (1, 2), (2, 1)):
        if key_at(dull, cr[0] + dx_, cr[1] + dy_) not in (None, "N1"):
            put(dull, cr[0] + dx_, cr[1] + dy_, "T3")
    recharge = [dull]
    for cut, r in zip(cuts, (34, 30)):
        im = composite_rows(dull, live, cut)
        for y in (cut - 2, cut - 1):
            for x in range(CW):
                k = key_at(im, x, y)
                if k and k[0] in "TC" and k not in ("T6",):
                    put(im, x, y, "T6")
        if r == 34:
            # frame 1: short T3 ticks far out, the charge only starting
            ring_ticks(im, cc[0], cc[1], r, ("T3", "T3"), 3, 6)
        else:
            # frame 2: longer T4 dashes over T3, closing in
            ring_ticks(im, cc[0], cc[1], r, ("T4", "T3"), 7, 4, phase=9)
        recharge.append(despeckle(im, protect=("C6", "T3", "T4")))
    # frame 3: fully live, the ring closed in tight round the bell in the
    # live T5 and C6 (the ready ping); the game then returns to idle
    im = live.copy()
    ring_arcs(im, cc[0], cc[1], 26, "T4", "T5", "C6")
    recharge.append(despeckle(im, protect=("C6",)))
    return idle, toll, recharge
