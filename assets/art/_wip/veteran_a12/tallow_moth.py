"""Tallow Moth (Act 1 normal, Veteran Nights; flying, about 30 px high).

A moth grown out of a guttering cellar candle: a fat body of tallow wax
(Bone N7 mid, Candle N8 top light, Honey W5 underside, Tan W4 for the
selective lines), wax runs hanging from the abdomen, a char wick standing
out of its back with a live flame on it, feathery char antennae, two
Ember eyes, and dusty mould-grey wings (Ash N5, Pewter N6, Cellar Mould M2
shadow, one M4 eye-spot) so the pale wax body is the brightest material
and the flame on top is the first thing the eye finds.

Round 2 (critic-a12-r1-A/B): 64 x 48 cell, anchor at the bottom centre
(32, 47) like the Choir Wisp, nothing drawn below the anchor row and
nothing touching the canvas edge; wings cut to about 16 px so the figure
is 28 to 32 px high; idle is one stable 4-step beat (up, mid, down, mid)
with the body fixed; attack 60/80/80 ms (the runtime scales it into the
0.1 s active window); the death droops and flattens the wings into the
puddle instead of shrinking them; no detached smoke.

Body 28 x 22 (data). Tell (wax drip, 0.8 s): the wings lift and hold, the
abdomen curls under and the flame flares tall; the glint sits on the
flame at params.glint [0, -24]. Attack: the abdomen flicks and a molten
bead (Straw core, Ember red rim: a hostile projectile, bible 4.3) drops
from its tip.
"""
import math

import pix
from enemies.rig import glint
from a12util import finish

W, H = 64, 48
AX, AY = 32, 47
OX = 0
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "M", "rim": "N7", "act": 1, "prefix": "enemy_tallow-moth",
    "glint": [0, -24], "hover": 80,
    "timing": {
        "idle": [100] * 4, "move": [80] * 6, "windup": [80, 120, 200, 400],
        "attack": [60, 80, 80], "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX - OX + SPEC["glint"][0], AY + SPEC["glint"][1]
WS = 0.86  # wing scale: about 16 px from the wing root to the tip

WAX = pix.Mat(["W5", "N7", "N8"], line="W4", light=0.3, shadow=0.3, hl=False)
FUZZ = pix.Mat(["W5", "W6", "N8"], line="W4", light=0.4, shadow=0.25, hl=False)
WING = pix.Mat(["M2", "N5", "N6"], line="M2", light=0.4, shadow=0.2, side=False, hl=False)
WINGF = pix.Mat(["M1", "N4", "N5"], line="M1", light=0.3, shadow=0.3, side=False, hl=False)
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
        ang = -140 - 40 * wa
        # far wings: the same beat, a step behind and offset up-right, darker
        root_f = B(34, 31)
        f.add(c.poly(wing_pts(HIND, root_f, ang + 8, 0.85 * sc)), WINGF, shadow=0, rim=False)
        f.add(c.poly(wing_pts(FORE, root_f, ang + 14, 0.9 * sc)), WINGF, shadow=0)
        root_n = B(32, 31)
        wm_ = c.poly(wing_pts(FORE, root_n, ang, sc)) | c.poly(wing_pts(HIND, root_n, ang - 6, 0.95 * sc))
        # abdomen: a fat candle stub of tallow, segment bands, wax runs below
        curl = p.get("curl", 0.0)
        tipx, tipy = 20 + curl * 3, 37 + curl * 5
        ab = c.ellipse(*B(26, 36.5), 8.0, 4.8, rot=12 + curl * 25 - tilt) | c.ellipse(*B(tipx + 2, tipy), 3.0, 2.8)
        f.add(ab, WAX)
        for (x0, y0) in ((24, 33), (28.5, 33)):
            a0, a1 = B(x0, y0), B(x0 - 1 - curl, y0 + 6)
            f.over(c.line(a0, a1, 1.0) & ab & ~wm_, "W5")
        # wax runs hanging off the underside: 2 px wide, Candle with a Honey bead
        drips = []
        for (x0, L) in ((22.5, 3), (27.5, 2)):
            q = B(x0, 40.2 + curl * 1.5)
            qx, qy = int(round(q[0])), int(round(q[1]))
            drips.append((qx, qy, L))
        tip = B(tipx, tipy + 1)
        for (qx, qy, L) in drips:
            run = c.rect(qx, qy, qx + 2, qy + L)
            f.over(run & ~ab & ~wm_, "N8")
            f.over(c.rect(qx, qy + L - 1, qx + 2, qy + L) & ~ab & ~wm_, "W5")
        # near wings: over the abdomen (the near side), under the thorax, head and flame
        root_n = B(32, 31)
        f.add(c.poly(wing_pts(HIND, root_n, ang - 6, 0.95 * sc)), WING, shadow=0)
        fw = c.poly(wing_pts(FORE, root_n, ang, 1.0 * sc))
        f.add(fw, WING, shadow=1)
        wmask = fw | c.poly(wing_pts(HIND, root_n, ang - 6, 0.95 * sc))
        # one 2 x 2 Cellar Mould eye-spot in the outer third of the forewing
        es = wing_pts([(15.5, 3)], root_n, ang, sc)[0]
        f.over(c.rect(int(es[0]) - 0.5, int(es[1]) - 0.5, int(es[0]) + 1.5, int(es[1]) + 1.5) & fw, "M4")

        # thorax: fuzzy, the palest form
        f.add(c.ellipse(*B(33.5, 33.5), 5.8, 5.2), FUZZ)
        # head, eyes
        hc = B(39.5, 34.5)
        f.add(c.ellipse(hc[0], hc[1], 3.3, 3.0), WAX)
        f.px(int(hc[0] + 1), int(hc[1] - 1), "F3")
        f.px(int(hc[0] + 2), int(hc[1] - 1), "F3")
        # feathered antennae, sweeping up and forward
        aw = p.get("ant", 0.0)
        for (ox, oy) in ((0, 0), (-3, 0.5)):
            pts = [B(39.5 + ox, 31.5 + oy), B(42.5 + ox, 28 + oy - aw), B(46 + ox, 26.5 + oy - aw * 1.5)]
            f.add(c.chain(pts, [0.6, 0.6, 0.5]), CHAR, shadow=0, rim=False, clean=False)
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
    if glint_on:
        glint(f, GX, GY, size=2)
    return finish(f.render(rim_key=RIM, flash=flash, rim_top=0.45, rim_side=0.3), "W4")


def frames():
    out = {}
    # idle hover: one stable 4-step beat (up, mid, down, mid); the body holds,
    # rising 1 px on the down-stroke; the flame flickers
    out["idle"] = [draw(dict(wing=-1.0, dy=0, flame=6, lean=-0.5)), draw(dict(wing=0.0, dy=0, flame=7, lean=0.5, ant=1)),
                   draw(dict(wing=1.0, dy=-1, flame=6, lean=1.0, ant=1)), draw(dict(wing=0.0, dy=0, flame=5, lean=0))]
    # move: nose down, a faster beat, the flame streams back
    mv = []
    for k, (wa, dyy) in enumerate(((-1.0, 0), (-0.4, 0), (0.5, -1), (1.0, -1), (0.4, 0), (-0.4, 0))):
        mv.append(draw(dict(wing=wa, dy=dyy, tilt=8, flame=6, lean=-2.5 - (k % 2), ant=1)))
    out["move"] = mv
    # windup: wings lift and hold, abdomen curls under, the flame flares tall
    out["windup"] = [draw(dict(wing=-0.6, dy=0, flame=7, curl=0.3), flash=True),
                     draw(dict(wing=-1.0, dy=-1, flame=8, curl=0.7), flash=True),
                     draw(dict(wing=-1.2, dy=-1, flame=10, curl=1.0, lean=0.5, bead_on_tip=True)),
                     draw(dict(wing=-1.2, dy=-1, flame=10, curl=1.0, lean=-0.5, bead_on_tip=True), glint_on=True)]
    # attack: the abdomen flicks down, the molten bead drops, wings beat down
    out["attack"] = [draw(dict(wing=0.6, dy=-1, flame=8, curl=-0.6, tilt=-6), bead=(23, 42.5, 0)),
                     draw(dict(wing=1.1, dy=-1, flame=7, curl=-0.3, tilt=-4), bead=(22, 43.5, 2)),
                     draw(dict(wing=0.3, dy=0, flame=6, curl=0.0))]
    # hurt: knocked back and tumbling, the flame blown flat
    out["hurt"] = [draw(dict(wing=-1.3, dx=-3, dy=0, tilt=-18, flame=4, lean=-4)),
                   draw(dict(wing=0.4, dx=-2, dy=0, tilt=-8, flame=5, lean=-2))]
    # death: the flame gutters out, the wings droop and the moth drops,
    # landing in a melted heap with both wings flat on the floor
    d = [draw(dict(wing=-1.3, dx=-2, tilt=-18, flame=3, lean=-3)),
         draw(dict(wing=0.6, dy=1, tilt=-10, flame=0)),
         draw(dict(wing=1.2, dy=2, tilt=-4, flame=0, curl=0.5)),
         draw(dict(wing=1.4, dy=3, tilt=0, flame=0, curl=0.8))]
    for k in range(3):
        d.append(puddle(k))
    out["death"] = d
    return out


def flat_wing(root, ang, squash, mirror=True):
    pts = [(u, v * squash) for (u, v) in FORE]
    return wing_pts(pts, root, ang, WS, mirror)


def puddle(k):
    """A melted heap of tallow with both wings lying flat either side of it
    (full size, squashed into the floor plane) and the dead wick; the heap
    spreads a pixel a frame and stops (the held frame)."""
    f = frame()
    c = f.c
    sp = min(k, 2)
    f.add(c.poly(flat_wing((28, 44.5), 180, 0.45)), WINGF, shadow=0)
    f.add(c.ellipse(32, 45.3, 8 + sp, 2.2) | c.ellipse(32, 43.3, 4.5, 2.8 - sp * 0.4), WAX)
    f.add(c.poly(flat_wing((35, 45), 4, 0.4, mirror=False)), WING, shadow=0)
    f.add(c.line((32, 41.5), (32.5, 39 + sp * 0.5), 1.2), CHAR, shadow=0, rim=False, clean=False)
    return finish(f.render(rim_key=RIM, rim_top=0.45, rim_side=0.3), "W4")
