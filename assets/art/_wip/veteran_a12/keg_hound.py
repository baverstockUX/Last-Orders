"""Keg Hound (Act 1 normal, Veteran Nights; about 30 px high, 52 px long).

A cellar mastiff kept to guard the casks: a deep barrel chest, a heavy
black-masked head, mangy oak-brown coat with Cellar Mould mange on the
shoulder and haunch, a docked tail, and round its neck a riveted iron cask
hoop for a collar with a brass spigot at the throat that still drips ale.
Low and long (Act 1: squat rectangles and broken edges); its one oversized
feature is the head and jaw.

Tell (bite 0.4 s, bowl over 0.6 s): the forequarters drop, the hackles rise
and the head rears back with the jaws gaping; the glint sits on the upper
fang at params.glint [18, -30]. Attack: a straight-line spring with one
smear frame round the snapping jaws; the last frame is the head-down ram
pose, held for the bowl over charge (0.8 s active).
"""
import math

import numpy as np

import pix
from enemies.rig import ik, glint, smear

W, H = 112, 56
AX, AY = 56, 55
OX = 8  # drawing coordinates below are 96-cell coordinates, shifted right by OX
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "M", "rim": "N7", "act": 1, "prefix": "enemy_keg-hound",
    "glint": [18, -30],
    "timing": {
        "idle": [150] * 4, "move": [70] * 6, "windup": [40, 60, 60, 240],
        "attack": [30, 30, 30, 30], "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX - OX + SPEC["glint"][0], AY + SPEC["glint"][1]

FUR = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.3, shadow=0.3)
FAR = pix.Mat(["N2", "W1", "W2", "W3"], line="N2", light=0.3, shadow=0.25)
MASK = pix.Mat(["N3", "N4", "N5", "N6"], line="N2", light=0.3, shadow=0.25)
IRON = pix.Mat(["N2", "N3", "N5", "N6"], line="N2", light=0.35, shadow=0.3, side=False)
BRASS = pix.Mat(["W3", "W4", "W5", "W6"], line="W2", light=0.4, shadow=0.25, side=False)
RIM = "N7"
GROUND = 54.6  # paw soles (the outline falls on row 55)


def frame():
    """A Frame whose shapes and pixel writes are offset OX to the right."""
    f = pix.Frame(W, H)
    f.c.X = f.c.X - OX
    raw = f.px

    def px(x, y, key, post=False):
        raw(x + OX, y, key, post)
    f.px = px
    return f


def leg_front(c, sh, paw, a=8.0, b=8.5, r=(3.4, 2.6, 2.2)):
    el = ik(sh, (paw[0], paw[1] - 2), a, b, bend=1)
    m = c.capsule(sh, el, r[0], r[1]) | c.capsule(el, (paw[0], paw[1] - 2), r[1], r[2])
    m |= c.ellipse(paw[0] + 1.2, paw[1] - 1.2, 2.9, 1.7)
    return m


def leg_hind(c, hip, paw, a=8.5, b=7.0, r=(4.6, 2.8, 2.2)):
    hock = (paw[0] - 2.5, paw[1] - 6.5)
    knee = ik(hip, hock, a, b, bend=-1)
    m = c.capsule(hip, knee, r[0], r[1]) | c.capsule(knee, hock, r[1], 2.2) | c.capsule(hock, (paw[0], paw[1] - 1.5), 2.2, r[2])
    m |= c.ellipse(paw[0] + 1.2, paw[1] - 1.2, 2.9, 1.7)
    return m


def draw(p, flash=False, glint_on=False, smear_on=None, drip=None):
    f = frame()
    c = f.c
    bx, by, lean = p.get("bx", 0), p.get("by", 0), p.get("lean", 0)
    piv = (46 + bx, 40 + by)

    def B(pt):
        return pix.rot((pt[0] + bx, pt[1] + by), piv, lean)

    fy = lambda q: (q[0], min(q[1], GROUND))  # noqa: E731
    # far legs (behind the body)
    f.add(leg_hind(c, B((33, 40)), fy(p["hb"])), FAR, shadow=0)
    f.add(leg_front(c, B((58, 41)), fy(p["fb"])), FAR, shadow=0)
    # tail: docked stub, raised
    ta = math.radians(p.get("tail", -50))
    t0 = B((24, 34))
    t1 = (t0[0] - 4 * math.cos(ta) * -1 * -1, t0[1] + 5 * math.sin(ta))
    f.add(c.capsule(t0, (t0[0] - 3.0, t0[1] + 6 * math.sin(ta)), 2.4, 1.6), FUR, shadow=0)
    # body: haunch, tucked waist, barrel chest (deeper at the front)
    hip_m = c.ellipse(*B((32, 38)), 9.0, 7.5)
    waist = c.poly([B((32, 31)), B((54, 30)), B((56, 44)), B((44, 42)), B((34, 45))])
    chest = c.ellipse(*B((55, 38.5)), 11.0, 9.5, rot=-8 - lean)
    hack = p.get("hackles", 0)
    if hack:
        waist |= c.poly([B((38, 31)), B((42, 31 - hack)), B((46, 30.5)), B((50, 30 - hack)), B((54, 31))])
    body_m = hip_m | waist | chest
    f.add(body_m, FUR)
    # near legs
    f.add(leg_hind(c, B((35, 41)), fy(p["hf"])), FUR, shadow=1)
    f.add(leg_front(c, B((56, 42)), fy(p["ff"]), r=(3.8, 2.8, 2.4)), FUR, shadow=1)
    # mould mange (Cellar Mould ramp): 2 to 5 px clusters on the shoulder and haunch, lit side up
    mange = c.empty()
    for (x, y, rx, ry) in ((31, 34, 2.6, 1.4), (37, 32.5, 1.8, 1.1), (51, 31.5, 2.2, 1.2), (27.5, 38, 1.6, 1.6)):
        q = B((x, y))
        mange |= c.ellipse(q[0], q[1], rx, ry)
    mange &= body_m
    f.over(mange, "M3")
    hi = mange & ~np.roll(mange, 1, axis=0)
    f.over(hi, "M4")
    # neck and head
    hx, hy = p.get("head", (70, 30))
    ha = p.get("hang", 0)  # head tilt: negative raises the muzzle
    hx, hy = hx + bx, hy + by
    neck = c.capsule(B((58, 34)), (hx - 3, hy + 2), 7.0, 6.0)
    f.add(neck, FUR, shadow=0)

    def Hd(dx, dy):
        return pix.rot((hx + dx, hy + dy), (hx, hy), ha)

    jaw = p.get("jaw", 0.0)
    cran = c.ellipse(*Hd(0, -1), 6.6, 5.8)
    brow = c.ellipse(*Hd(3, -3.5), 4.5, 2.6)
    f.add(cran | brow, FUR)
    # ear: folded rose ear behind the brow
    f.add(c.poly([Hd(-5, -4), Hd(-2, -7.5 - p.get("ear", 0)), Hd(1, -5), Hd(-1, -2)]), FUR, shadow=0)
    # upper muzzle (black mask) and the lower jaw, opened by jaw
    mz = c.poly([Hd(2, -3), Hd(10.5, -1.5), Hd(11, 2.5), Hd(3, 3)])
    lj = c.poly([pix.rot(Hd(2, 2.5), Hd(2, 2.5), 0), pix.rot(Hd(10, 3.2), Hd(2, 2.5), 34 * jaw),
                 pix.rot(Hd(9.5, 5.6), Hd(2, 2.5), 34 * jaw), pix.rot(Hd(2, 6), Hd(2, 2.5), 34 * jaw)])
    f.add(lj, MASK, shadow=0)
    f.add(mz, MASK, shadow=1)
    if jaw > 0.25:
        # gape: dark mouth, two fangs
        gap = c.poly([Hd(3, 2.6), Hd(10.6, 2.3), pix.rot(Hd(10, 3.2), Hd(2, 2.5), 34 * jaw), Hd(3, 4)])
        f.over(gap & ~mz, "F1")
        t1 = Hd(9.6, 3.0)
        f.px(int(t1[0]), int(t1[1]), "N7")
        f.px(int(t1[0]), int(t1[1]) + 1, "N7")
        t2 = pix.rot(Hd(9.0, 3.4), Hd(2, 2.5), 34 * jaw)
        f.px(int(t2[0]), int(t2[1]) - 1, "N7")
        f.px(int(t2[0]), int(t2[1]) - 2, "N7")
    # nose
    nz = Hd(10.6, -1.4)
    f.px(int(nz[0]), int(nz[1]), "N1")
    f.px(int(nz[0]) - 1, int(nz[1]), "N1")
    # eye: 2 px Ember under the brow
    e = Hd(2.5, -2.6)
    f.px(int(e[0]), int(e[1]), "F3")
    f.px(int(e[0]) + 1, int(e[1]), "F3")
    # collar: riveted iron cask hoop round the neck, brass spigot at the throat
    cx, cy = pix.lerp(B((58, 34)), (hx - 3, hy + 2), 0.45)
    hoop = c.ellipse(cx, cy + 1, 2.6, 8.2, rot=p.get("collar_rot", 20))
    f.add(hoop, IRON, shadow=0)
    rv = (cx + 0.5, cy - 3)
    f.px(int(rv[0]), int(rv[1]), "N7")
    sx, sy = cx + 2.0, cy + 7.0
    spout = c.capsule((sx - 1, sy), (sx + 4.5, sy + 0.5), 1.9, 1.5) | c.ellipse(sx + 4.8, sy + 1.6, 1.4, 1.6)
    handle = c.rect(sx + 0.2, sy - 4.2, sx + 2.2, sy - 1) | c.rect(sx - 1.3, sy - 4.6, sx + 3.8, sy - 3.4)
    f.add(spout | handle, BRASS, shadow=0)
    f.px(int(sx + 4.8), int(sy + 2.4), "W2")
    if drip is not None:
        f.post(c.rect(sx + 4.3, sy + 3.5 + drip, sx + 5.3, sy + 5.5 + drip), "W5")
    if smear_on:
        cc, r_out, r_in, a0, a1 = smear_on
        sm = smear(c, cc, r_out, r_in, a0, a1)
        f.post(sm & ~c.ellipse(*cc, r_out - 1.5, r_out - 1.5), "N8")
        f.post(sm & c.ellipse(*cc, r_out - 1.5, r_out - 1.5), "N7")
    if glint_on:
        glint(f, GX, GY, size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.5, rim_side=0.3)


STAND = dict(hb=(32, 54), fb=(62, 54), hf=(37, 54), ff=(58, 54), head=(70, 30))


def P(**kw):
    d = dict(STAND)
    d.update(kw)
    return d


def frames():
    out = {}
    # idle: panting stance; chest rises, jaw hangs, ale drips from the spigot
    out["idle"] = [draw(P(by=0, jaw=0.3, drip=0)), draw(P(by=0.6, jaw=0.45, head=(70, 30.6), drip=2)),
                   draw(P(by=1, jaw=0.55, head=(70, 31.2), tail=-40, drip=4)), draw(P(by=0.4, jaw=0.4, head=(70, 30.5), ear=1))]
    # move: a rotary gallop (gather, push, extend, flight, land, gather)
    g = [
        dict(by=1, lean=4, hb=(40, 54), hf=(43, 54), fb=(52, 54), ff=(55, 54), head=(70, 32), tail=-30),
        dict(by=-1, lean=0, hb=(30, 54), hf=(34, 54), fb=(60, 51), ff=(64, 49), head=(71, 30), tail=-45),
        dict(by=-2, lean=-3, hb=(24, 51), hf=(27, 50), fb=(68, 52), ff=(72, 53), head=(72, 29), tail=-60),
        dict(by=-1, lean=-1, hb=(26, 48), hf=(30, 49), fb=(68, 54), ff=(70, 54), head=(71, 31), tail=-55),
        dict(by=0, lean=3, hb=(34, 52), hf=(38, 54), fb=(60, 54), ff=(63, 54), head=(70, 32), tail=-40),
        dict(by=1, lean=5, hb=(38, 54), hf=(42, 53), fb=(54, 54), ff=(57, 54), head=(70, 33), tail=-30),
    ]
    out["move"] = [draw(P(jaw=0.5, **q)) for q in g]
    # windup: forequarters drop, hackles up, the head rears back, jaws gape
    w0 = P(by=1, lean=4, jaw=0.4, hackles=1, head=(69, 31))
    w1 = P(by=2, lean=7, jaw=0.8, hackles=2, head=(66, 28), hang=-25, ff=(60, 54), fb=(64, 54), tail=-70)
    w2 = P(by=2, lean=8, jaw=1.0, hackles=3, head=(64, 27), hang=-38, ff=(61, 54), fb=(65, 54), hb=(30, 54), hf=(35, 54), tail=-80, ear=-1)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: spring (smear round the jaws), bite, head-down ram pose (held for the charge)
    a0 = P(bx=6, by=-2, lean=-6, jaw=1.0, head=(72, 30), hang=-8, hb=(30, 53), hf=(34, 54), fb=(76, 50), ff=(80, 49), tail=-60)
    a1 = P(bx=10, by=-1, lean=-4, jaw=0.2, head=(74, 32), hang=8, hb=(38, 54), hf=(41, 54), fb=(78, 53), ff=(82, 54), tail=-50)
    a2 = P(bx=10, by=0, lean=2, jaw=0.0, head=(73, 33), hang=12, hb=(40, 54), hf=(44, 54), fb=(74, 54), ff=(78, 54), tail=-45)
    a3 = P(bx=6, by=2, lean=6, jaw=0.15, head=(71, 36), hang=22, hackles=2, hb=(34, 54), hf=(38, 52), fb=(66, 54), ff=(70, 54), tail=-35)
    out["attack"] = [draw(a0), draw(a1, smear_on=((83, 35), 15, 10, 295, 65)), draw(a2), draw(a3)]
    # hurt: yelp, recoil back onto the haunches
    out["hurt"] = [draw(P(bx=-4, by=1, lean=-10, jaw=0.9, head=(66, 28), hang=-20, ff=(56, 52), tail=-10)),
                   draw(P(bx=-2, by=1, lean=-4, jaw=0.5, head=(68, 30), hang=-8, tail=-20))]
    d = [draw(P(bx=-3, lean=-12, jaw=1.0, head=(66, 27), hang=-30, ff=(58, 50), tail=-10))]
    d.append(draw(P(bx=-2, by=3, lean=-4, jaw=0.7, head=(68, 33), hang=10, hf=(36, 54), ff=(60, 54), fb=(64, 54), tail=0)))
    d.append(draw(P(bx=-1, by=6, lean=4, jaw=0.5, head=(70, 40), hang=30, hb=(28, 54), hf=(40, 54), fb=(64, 54), ff=(68, 54), tail=10)))
    for k in range(4):
        d.append(lying(k))
    out["death"] = d
    return out


def lying(k):
    """On its side, back to the camera's top, legs stiff and out; the head
    rests on the floor, tongue out; the spigot drips a small ale puddle that
    grows over the last frames (so the held frame still settles)."""
    f = frame()
    c = f.c
    s = min(k, 2) * 0.5
    # far legs, stiff, angled up-forward and up-back
    f.add(c.capsule((54, 46 + s), (62, 38 + s + s), 2.4, 1.8) | c.capsule((34, 46 + s), (27, 39 + s + s), 2.8, 1.8), FAR, shadow=0)
    body_m = c.ellipse(45, 48.5 + s, 15, 6.0) | c.ellipse(32, 49 + s, 8, 5.5) | c.ellipse(55, 48.5 + s, 8, 6.0)
    f.add(body_m, FUR)
    mange = (c.ellipse(36, 44.5 + s, 2.6, 1.3) | c.ellipse(50, 44 + s, 2.0, 1.1)) & body_m
    f.over(mange, "M4")
    # near legs, out along the floor
    f.add(c.capsule((56, 51 + s), (70, 52.5), 2.6, 2.0) | c.ellipse(71, 52.8, 2.4, 1.5), FUR, shadow=0)
    f.add(c.capsule((33, 51 + s), (20, 53), 3.2, 2.0) | c.ellipse(19, 53, 2.4, 1.5), FUR, shadow=0)
    f.add(c.capsule((22, 47 + s), (18, 44 + s), 2.0, 1.4), FUR, shadow=0)
    # head on the floor, jaw slack, tongue out
    f.add(c.ellipse(66, 48 + s, 5.8, 4.6), FUR)
    f.add(c.poly([(66, 45 + s), (69, 43 + s), (71, 46 + s)]), FUR, shadow=0)
    f.add(c.poly([(68, 47.5 + s), (77, 49 + s), (77, 52.5), (68, 52.5)]), MASK)
    f.over(c.rect(75, 52.5, 78, 54.5), "F2")
    f.px(69, int(47 + s), "N4")
    f.px(70, int(47 + s), "N4")
    f.add(c.ellipse(60, 48.5 + s, 2.4, 6.0, rot=12), IRON, shadow=0)
    f.add(c.capsule((60.5, 54), (64.5, 54), 1.4, 1.2), BRASS, shadow=0)
    if k >= 1:
        f.post(c.rect(64, 55, 64 + 2 * k, 56), "W4")
    return f.render(rim_key=RIM, rim_top=0.5, rim_side=0.3)
