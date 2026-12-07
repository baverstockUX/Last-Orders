"""Tallow Moth (Act 1 normal, Veteran Nights; flying, about 40 px wing span).

A moth grown out of a guttering cellar candle: a fat tallow body (Oak and
skin ramp, Tan to Straw, wax runs down the abdomen like a candle stub), a
char wick standing out of its back with a live flame on it, feathery char
antennae, two Ember eyes, and broad dusty wings of Cellar Mould ochre with
wax drips along their trailing edges. Seen three-quarter so both wings
spread in a V; the V and the flame on top are its silhouette.

Body 28 x 22 (data), anchor at the body's bottom centre like the Choir Wisp
(flyers centre on their body). Tell (wax drip, 0.8 s): the wings lift and
hold, the abdomen curls under and the flame flares tall; the glint sits on
the flame at params.glint [0, -24]. Attack (0.1 s active): the abdomen
flicks and a molten bead (Straw core, Ember red rim: a hostile projectile,
bible 4.3) drops from its tip.
"""
import math

import pix
from enemies.rig import glint, tube

W, H = 80, 64
AX, AY = 40, 47
OX = 8  # drawing coordinates are 64-cell coordinates shifted right by OX; rows 48 to 63 take the down-stroke
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "M", "rim": "N7", "act": 1, "prefix": "enemy_tallow-moth",
    "glint": [0, -24], "hover": 80,
    "timing": {
        "idle": [150] * 4, "move": [80] * 6, "windup": [80, 120, 200, 400],
        "attack": [30, 40, 30], "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX - OX + SPEC["glint"][0], AY + SPEC["glint"][1]
WS = 1.38  # wing scale: about 40 px from wing tip to wing tip across a beat

WAX = pix.Mat(["W3", "W4", "W5", "W6"], line="W3", light=0.34, shadow=0.26)
FUZZ = pix.Mat(["W4", "W5", "W6", "N8"], line="W3", light=0.4, shadow=0.2)
WING = pix.Mat(["M3", "M4", "M5", "M6"], line="M2", light=0.3, shadow=0.3, side=False)
WINGF = pix.Mat(["M2", "M3", "M4", "M5"], line="M1", light=0.3, shadow=0.3, side=False)
CHAR = pix.Mat(["N2", "N3", "N3", "N4"], line="N2", light=0.3, shadow=0.0, hl=False, side=False)
FLAME = pix.Mat(["F4", "F4", "F4", "F4"], flat=True)
BEAD = pix.Mat(["W6", "W6", "W6", "W6"], flat=True)
RIM = "N7"

# forewing: leading edge along u, the trailing side along v (scalloped outer margin)
FORE = [(0, 0), (8, -1.5), (16, -2.0), (21, -1.0), (20.5, 2.5), (18, 4.5), (16.5, 7), (13.5, 8.5), (11, 8), (8, 9), (3, 6)]
HIND = [(1, 2), (8, 5), (13, 8), (12.5, 12), (8, 13), (4, 10), (1, 6)]


def wing_pts(shape, root, ang, scale=1.0, mirror=True):
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
    out = []
    for (u, v) in shape:
        v = -v if mirror else v
        out.append((root[0] + (u * ux + v * vx) * scale, root[1] + (u * uy + v * vy) * scale))
    return out


def frame():
    """A Frame whose shapes and pixel writes are offset OX to the right."""
    f = pix.Frame(W, H)
    f.c.X = f.c.X - OX
    raw = f.px

    def px(x, y, key, post=False):
        raw(x + OX, y, key, post)
    f.px = px
    return f


def flame(f, c, base, h, lean=0.0):
    """Teardrop flame standing on base, h px tall, tip leaning by lean px."""
    bx, by = base
    r = 1.5 + h * 0.13
    tip = (bx + lean, by - h)
    outer = c.ellipse(bx, by - r, r, r) | c.poly([(bx - r, by - r), tip, (bx + r, by - r)])
    inner = c.ellipse(bx, by - r, r - 0.9, r - 0.5) | c.poly([(bx - r + 1, by - r), (bx + lean * 0.6, by - h * 0.72), (bx + r - 1, by - r)])
    core = c.ellipse(bx, by - r + 0.4, max(r - 1.8, 0.7), max(r - 1.4, 0.9))
    f.add(outer, FLAME, shadow=0, rim=False, clean=False, cast=False)
    f.over(inner & outer, "F5")
    f.over(core & outer, "F6")


def draw(p, flash=False, glint_on=False, bead=None, smoke=None, body=True):
    f = frame()
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    tilt = p.get("tilt", 0)  # positive = nose down
    th = (33 + dx, 34 + dy)

    def B(x, y):
        return pix.rot((x + dx, y + dy), th, tilt)

    if body:
        wa = p.get("wing", 0.0)
        fold = p.get("fold", 0.0)
        sc = (1.0 - 0.45 * fold) * WS
        ang = -165 - 62 * (wa if wa < 0 else wa * 0.65)
        # far wings: the same beat, a step behind and offset up-right, darker
        root_f = B(34, 31)
        f.add(c.poly(wing_pts(HIND, root_f, ang + 8, 0.85 * sc)), WINGF, shadow=0, rim=False)
        f.add(c.poly(wing_pts(FORE, root_f, ang + 14, 0.9 * sc)), WINGF, shadow=0)
        # near wings: drawn behind the body so the tallow candle and its flame always read
        root_n = B(32, 31)
        f.add(c.poly(wing_pts(HIND, root_n, ang - 6, 0.95 * sc)), WING, shadow=0)
        fw = c.poly(wing_pts(FORE, root_n, ang, 1.0 * sc))
        f.add(fw, WING, shadow=1)
        # markings: a soot band and an eye-spot, pale wax drips on the outer margin
        band = c.poly(wing_pts([(9, -1), (11.5, -1.5), (11.5, 8.5), (9, 8.6)], root_n, ang, sc))
        f.over(band & fw, "M3")
        es = wing_pts([(16, 3)], root_n, ang, sc)[0]
        f.over(c.ellipse(es[0], es[1], 1.6, 1.6) & fw, "N2")
        f.over(c.rect(es[0] - 0.5, es[1] - 1, es[0] + 1.5, es[1]) & fw, "M6")
        # abdomen: a fat candle stub of tallow, segment bands, wax runs below
        curl = p.get("curl", 0.0)
        tipx, tipy = 20 + curl * 3, 37 + curl * 5
        ab = c.ellipse(*B(26, 36), 8.8, 5.3, rot=12 + curl * 25 - tilt) | c.ellipse(*B(tipx + 2, tipy), 3.0, 2.8)
        f.add(ab, WAX)
        for (x0, y0) in ((24, 33), (28, 33)):
            a0, a1 = B(x0, y0), B(x0 - 1 - curl, y0 + 7)
            f.over(c.line(a0, a1, 1.0) & ab, "W3")
        for (x0, L) in ((24, 2.5), (29.5, 1.5)):
            q = B(x0, 40.8)
            f.add(c.rect(q[0] - 0.5, q[1] - 1, q[0] + 1.5, q[1] + L), WAX, shadow=0, rim=False, clean=False)
        tip = B(tipx, tipy + 1)
        # thorax: fuzzy, the palest form
        f.add(c.ellipse(*B(33.5, 33.5), 5.8, 5.2), FUZZ)
        # head, eyes
        hc = B(39.5, 34.5)
        f.add(c.ellipse(hc[0], hc[1], 3.3, 3.0), WAX)
        f.px(int(hc[0] + 1), int(hc[1] - 1), "F3")
        f.px(int(hc[0] + 2), int(hc[1] - 1), "F3")
        # feathered antennae, sweeping up and forward
        aw = p.get("ant", 0.0)
        for (ox, oy) in ((0, 0), (-2, 1)):
            pts = [B(39.5 + ox, 31.5 + oy), B(43 + ox, 27.5 + oy - aw), B(47.5 + ox, 26 + oy - aw * 1.5)]
            f.add(c.chain(pts, [0.9, 0.9, 0.6]), CHAR, shadow=0, rim=False, clean=False)
        for t in (0.25, 0.7):
            q = pix.lerp(B(39.5, 31.5), B(43, 27.5 - aw), t * 2) if t < 0.5 else pix.lerp(B(43, 27.5 - aw), B(47.5, 26 - aw * 1.5), (t - 0.5) * 2)
            f.over(c.rect(q[0] - 0.5, q[1] - 2, q[0] + 0.5, q[1]), "N3")
        # legs tucked under the thorax
        for x0 in (32, 35):
            a0 = B(x0, 38)
            f.add(c.line(a0, (a0[0] + 1.5, a0[1] + 2.5), 1.0), CHAR, shadow=0, rim=False, clean=False)
        # wick and flame on the back
        wb = B(33, 30.5)
        wt = B(32.5, 27.5)
        f.add(c.line(wb, wt, 1.3), CHAR, shadow=0, rim=False, clean=False)
        fh = p.get("flame", 6)
        if fh > 0:
            flame(f, c, (wt[0] + 0.3, wt[1] + 0.5), fh, p.get("lean", 0))
        if p.get("bead_on_tip"):
            f.add(c.ellipse(tip[0], tip[1] + 1.5, 1.8, 2.0), BEAD, shadow=0, rim=False)
    if bead is not None:
        bx_, by_, L = bead
        core = c.ellipse(bx_, by_, 1.4, 1.8)
        f.post(c.ellipse(bx_, by_, 2.4, 2.8) & ~core, "F3")
        f.post(core, "W6")
        if L:
            f.post(c.rect(bx_ - 0.5, by_ - 2.8 - L, bx_ + 0.5, by_ - 2.8), "F4")
    for (x, y, k) in (smoke or []):
        f.post(c.rect(x, y, x + 2, y + 2), k)
    if glint_on:
        glint(f, GX, GY, size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.45, rim_side=0.3)


def frames():
    out = {}
    # idle hover: one full wing beat, body bobs against the stroke, the flame flickers
    out["idle"] = [draw(dict(wing=-1.0, dy=1, flame=6, lean=-0.5)), draw(dict(wing=0.0, dy=0, flame=7, lean=0.5, ant=1)),
                   draw(dict(wing=1.0, dy=-1, flame=6, lean=1.0, ant=1)), draw(dict(wing=0.0, dy=0, flame=5, lean=0))]
    # move: nose down, faster beat, the flame streams back
    mv = []
    for k, (wa, dyy) in enumerate(((-1.0, 1), (-0.4, 0), (0.5, -1), (1.0, -1), (0.4, 0), (-0.4, 1))):
        mv.append(draw(dict(wing=wa, dy=dyy, tilt=10, flame=6, lean=-2.5 - (k % 2), ant=1)))
    out["move"] = mv
    # windup: wings lift and hold, abdomen curls under, the flame flares tall
    out["windup"] = [draw(dict(wing=-0.6, dy=0, flame=7, curl=0.3), flash=True),
                     draw(dict(wing=-1.0, dy=-1, flame=8, curl=0.7), flash=True),
                     draw(dict(wing=-1.2, dy=-2, flame=10, curl=1.0, lean=0.5, bead_on_tip=True)),
                     draw(dict(wing=-1.2, dy=-2, flame=10, curl=1.0, lean=-0.5, bead_on_tip=True), glint_on=True)]
    # attack: the abdomen flicks down, the molten bead drops, wings beat down
    out["attack"] = [draw(dict(wing=0.6, dy=-1, flame=8, curl=-0.6, tilt=-6), bead=(24, 44, 0)),
                     draw(dict(wing=1.1, dy=0, flame=7, curl=-0.3, tilt=-4), bead=(23, 44.5, 2)),
                     draw(dict(wing=0.3, dy=0, flame=6, curl=0.0))]
    # hurt: knocked back and tumbling, the flame blown flat
    out["hurt"] = [draw(dict(wing=-1.3, dx=-3, dy=1, tilt=-22, flame=4, lean=-4)),
                   draw(dict(wing=0.4, dx=-2, dy=0, tilt=-10, flame=5, lean=-2))]
    # death: the flame gutters to smoke, the wings fold, it drops and melts into a puddle
    d = [draw(dict(wing=-1.3, dx=-2, tilt=-20, flame=3, lean=-3)),
         draw(dict(wing=-1.0, dy=3, tilt=-30, flame=0, fold=0.4), smoke=[(30, 21, "N5"), (32, 18, "N4")]),
         draw(dict(wing=-0.6, dy=7, tilt=-45, flame=0, fold=0.7), smoke=[(29, 18, "N4"), (33, 14, "N4")]),
         draw(dict(wing=-0.2, dy=10, tilt=-70, flame=0, fold=1.0), smoke=[(31, 11, "N3")])]
    for k in range(3):
        d.append(puddle(k))
    out["death"] = d
    return out


def puddle(k):
    """A melted heap of tallow with a crumpled wing and the char wick; the
    heap spreads a pixel more each frame and stops (the held frame)."""
    f = frame()
    c = f.c
    sp = min(k, 2)
    f.add(c.poly(wing_pts(FORE, (30, 44), -175, 0.7)), WINGF, shadow=0)
    f.add(c.ellipse(32, 45.5, 9 + sp, 2.4) | c.ellipse(32, 43.5, 4.5, 3.0 - sp * 0.4), WAX)
    f.add(c.poly(wing_pts(FORE, (34, 44), -30, 0.55)), WING, shadow=0)
    f.add(c.line((32, 41), (33, 38.5 + sp * 0.5), 1.2), CHAR, shadow=0, rim=False, clean=False)
    f.px(37, 43, "F3")
    return f.render(rim_key=RIM, rim_top=0.45, rim_side=0.3)
