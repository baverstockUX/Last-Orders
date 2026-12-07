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

Round 3 (critic-a12-r2-A/B): broad triangular forewing about 22 px from
root to apex with a 4-notch scalloped outer margin (W2), a smaller
hindwing lobe, one eye-spot and a vein; wings in tallow browns (W3/W4/W5)
instead of Ash and Pewter; body one step darker (W5/N7, N8 only on a 2 x 2
thorax specular, a 1 x 3 wax run and the flame; no W6); a tapering
abdomen; the down-stroke drops the wing below the body line; a teardrop
wax drop with an F3 rim; the body dips 1 px on the release frame.
"""
import math

import pix
from enemies.rig import glint
from a12util import finish, tpl, stamp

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
WS = 1.08  # wing scale: the forewing is about 22 px from the root to the apex

# round 3 (critic-a12-r2-A/B): the tallow is one step darker (Bone N7 lit,
# Honey W5 mid, Tan W4 underside), Candle N8 only on the 2 x 2 thorax
# specular, the 1 x 3 wax-run highlight and the flame; no Straw W6 on the
# body, so the Newcomer stays the one Straw figure
WAX = pix.Mat(["W5", "N7", "N7"], line="W4", light=0.32, shadow=0.34, hl=False)
FUZZ = pix.Mat(["W5", "N7", "N7"], line="W4", light=0.42, shadow=0.3, hl=False)
# wings in wax-and-tallow browns (moth tan), not stone grey: W5 lit top
# plane, W4 mid, W3 underside; the far pair a step darker
WING = pix.Mat(["W3", "W4", "W5"], line="W2", light=0.38, shadow=0.24, side=False, hl=False)
WINGF = pix.Mat(["W2", "W3", "W4"], line="W1", light=0.3, shadow=0.3, side=False, hl=False)
CHAR = pix.Mat(["N2", "N3", "N3", "N4"], line="N2", light=0.3, shadow=0.0, hl=False, side=False)
FEELER = pix.Mat(["N6", "N7", "N7"], line="N6", light=0.5, shadow=0.0, hl=False, side=False)
FLAME = pix.Mat(["F4", "F4", "F4", "F4"], flat=True)
RIM = "N7"


# the falling wax drop (art bible 4.3, a projectile is an F3 rim round a
# core): a teardrop, 1 px point on top, a round Candle core shaded Honey
DROP = tpl([
    "..r..",
    ".rNr.",
    "rNNWr",
    "rNWWr",
    ".rrr.",
], {"r": "F3", "N": "N8", "W": "W5"})


def _scallop(p0, p1, n=4, depth=1.3):
    """Points from p0 to p1 with n scallops cut into the edge (toward +v)."""
    ex, ey = p1[0] - p0[0], p1[1] - p0[1]
    L = math.hypot(ex, ey)
    nx, ny = -ey / L, ex / L  # the inward side (toward the root) for an outer margin run apex -> tornus
    out = []
    for i in range(n):
        for t, d in ((0.0, 0.0), (0.5, depth)):
            s = (i + t) / n
            out.append((p0[0] + ex * s + nx * d, p0[1] + ey * s + ny * d))
    return out


# forewing: leading edge along u (root to apex, 20 px), a broad triangle
# whose outer margin (apex to tornus) is scalloped; inner margin back to the root
FORE = ([(0, 0), (6, -1.2), (13, -1.6), (19, -1.0), (20.5, 0.3)] + _scallop((20.5, 0.6), (12.5, 11.0), 4, 1.3)
        + [(12.5, 11.0), (8, 10.0), (4, 7.5), (1, 3.5)])
# hindwing: a smaller rounded lobe tucked behind and below the forewing
HIND = [(0.5, 2.5), (6, 5.5), (10.5, 8.5), (11.5, 11.5), (9.5, 13.5), (6, 13.0), (3, 10.5), (0.5, 6.5)]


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
        # abdomen: a fat candle stub of tallow, segment bands, wax runs below
        curl = p.get("curl", 0.0)
        tipx, tipy = 20 + curl * 3, 37 + curl * 5
        # a tapering moth abdomen (not a barrel): thick at the thorax, ringed,
        # drawn out to a blunt wax point at the tail
        ab = (c.ellipse(*B(27.5, 36.0), 6.2, 4.2, rot=10 + curl * 25 - tilt)
              | c.poly([B(24, 33.2), B(tipx - 1.5, tipy - 1.6 + curl), B(tipx - 2.2, tipy + 0.8 + curl), B(25, 39.6)]))
        f.add(ab, WAX)
        for (x0, y0) in ((25, 33), (29, 32.6)):
            a0, a1 = B(x0, y0), B(x0 - 1 - curl, y0 + 6)
            f.over(c.line(a0, a1, 1.0) & ab, "W4")
        # one wax-run highlight: a vertical 1 x 3 of Candle on the abdomen's lit side
        hr = B(27.2, 33.4)
        for k in range(3):
            f.px(int(hr[0]), int(hr[1]) + k, "N8")
        # a single wax drip hanging from the tail point
        tip = B(tipx - 2, tipy + 1)
        qx, qy = int(round(tip[0])), int(round(tip[1]))
        if not p.get("bead_on_tip"):
            f.px(qx, qy, "N7")
            f.px(qx, qy + 1, "W5")
        # thorax: fuzzy, under the near wings' roots; a 2 x 2 Candle specular on top
        th_m = c.ellipse(*B(33.5, 33.5), 5.8, 5.2)
        f.add(th_m, FUZZ)
        sp = B(33.0, 29.6)
        for ox in (0, 1):
            for oy in (0, 1):
                f.px(int(sp[0]) + ox, int(sp[1]) + oy, "N8")
        # head, eyes
        hc = B(39.5, 34.5)
        f.add(c.ellipse(hc[0], hc[1], 3.3, 3.0), WAX)
        f.px(int(hc[0] + 1), int(hc[1] - 1), "F3")
        f.px(int(hc[0] + 2), int(hc[1] - 1), "F3")
        # near wings: hindwing lobe, then the broad forewing over it; both
        # pivot on the thorax top, so the down-stroke drops the wing below the body
        root_n = B(32, 31)
        hw = c.poly(wing_pts(HIND, root_n, ang - 12, 0.9 * sc))
        f.add(hw, WINGF, shadow=0)
        fw = c.poly(wing_pts(FORE, root_n, ang, sc))
        f.add(fw, WING, shadow=1, rim="all" if wa < 0.5 else True)
        # a soot-dark scalloped margin (W2) round the outer edge of the forewing,
        # so the scallops and the triangle read against the pale body
        inner = c.poly(wing_pts(FORE, root_n, ang, sc * 0.9))
        f.over(fw & ~inner & ~c.ellipse(root_n[0], root_n[1], 9, 9), "W2")
        # the wing marking: a 2 x 2 dark eye-spot with a Bone glint pixel,
        # two thirds of the way out along the forewing
        es = wing_pts([(13.5, 4.5)], root_n, ang, sc)[0]
        ex_, ey_ = int(round(es[0])), int(round(es[1]))
        for (ox, oy, k) in ((0, 0, "N7"), (1, 0, "W2"), (0, 1, "W2"), (1, 1, "W2")):
            f.px(ex_ + ox, ey_ + oy, k)
        # a vein: Tan line from the root toward the apex, inside the wing
        v0 = wing_pts([(3, 2.5)], root_n, ang, sc)[0]
        v1 = wing_pts([(16, 2.0)], root_n, ang, sc)[0]
        f.over(c.line(v0, v1, 1.0) & fw & ~c.ellipse(es[0] + 0.5, es[1] + 0.5, 1.6, 1.6), "W3")
        # feathered antennae: Bone, 2 px at the root, sweeping up and forward
        aw = p.get("ant", 0.0)
        for (ox, oy) in ((0, 0), (-2.5, 0.5)):
            pts = [B(39.5 + ox, 31.5 + oy), B(42.5 + ox, 28 + oy - aw), B(46 + ox, 26.5 + oy - aw * 1.5)]
            f.add(c.chain(pts, [0.7, 0.55, 0.45]), FEELER, shadow=0, rim=False, clean=False)
        # legs tucked under the thorax
        for x0 in (32, 35):
            a0 = B(x0, 38)
            f.add(c.line(a0, (a0[0] + 1.5, a0[1] + 2.5), 1.0), CHAR, shadow=0, rim=False, clean=False)
        # wick and flame on the back (in front of the wing root)
        wb = B(34.5, 30.5)
        wt = B(34.5, 27.5)
        f.add(c.line(wb, wt, 1.3), CHAR, shadow=0, rim=False, clean=False)
        fh = p.get("flame", 6)
        if fh > 0:
            flame(f, c, (wt[0] + 0.3, wt[1] + 0.5), fh, p.get("lean", 0))
        if p.get("bead_on_tip"):
            stamp(f, DROP, int(tip[0]) - 2, int(tip[1]) - 1)
    if bead is not None:
        bx_, by_, L = bead
        stamp(f, DROP, int(bx_) - 2, int(by_) - 3, post=True)
        if L:
            for k in range(L):
                f.px(int(bx_), int(by_) - 4 - k, "W5", post=True)
    if glint_on:
        glint(f, GX, GY, size=2)
    return finish(f.render(rim_key=RIM, flash=flash, rim_top=0.45, rim_side=0.3), "W4")


def frames():
    out = {}
    # idle hover: one stable 4-step beat (up, mid, down, mid); the body holds,
    # rising 1 px on the down-stroke; the flame flickers
    out["idle"] = [draw(dict(wing=-1.0, dy=0, flame=6, lean=-0.5)),
                   draw(dict(wing=0.3, dy=0, flame=7, lean=0.5, ant=1)),
                   draw(dict(wing=1.55, dy=-2, flame=6, lean=1.0, ant=1)),
                   draw(dict(wing=-0.2, fold=0.2, dy=0, flame=5, lean=0))]
    # move: nose down, a faster beat (up, down-stroke, full down below the
    # body, back up with the wing half folded), the flame streams back
    mv = []
    for k, (wa, fo, dyy) in enumerate(((-1.0, 0, 0), (-0.2, 0, 0), (0.8, 0, -1), (1.7, 0, -1), (0.6, 0.25, 0),
                                       (-0.4, 0.2, 0))):
        mv.append(draw(dict(wing=wa, fold=fo, dy=dyy, tilt=8, flame=6, lean=-2.5 - (k % 2), ant=k % 2)))
    out["move"] = mv
    # windup: wings lift and hold, abdomen curls under, the flame flares tall
    out["windup"] = [draw(dict(wing=-0.6, dy=0, flame=7, curl=0.3), flash=True),
                     draw(dict(wing=-1.0, dy=-1, flame=8, curl=0.7), flash=True),
                     draw(dict(wing=-1.2, dy=-1, flame=10, curl=1.0, lean=0.5, bead_on_tip=True)),
                     draw(dict(wing=-1.2, dy=-1, flame=10, curl=1.0, lean=-0.5, bead_on_tip=True), glint_on=True)]
    # attack: the abdomen flicks down, the molten bead drops, wings beat down
    out["attack"] = [draw(dict(wing=0.6, dy=-1, flame=8, curl=-0.6, tilt=-6), bead=(21, 42.0, 0)),
                     # release: the body dips 1 px as the drop falls clear
                     draw(dict(wing=1.1, dy=0, flame=7, curl=-0.3, tilt=-4), bead=(19, 44.0, 2)),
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
