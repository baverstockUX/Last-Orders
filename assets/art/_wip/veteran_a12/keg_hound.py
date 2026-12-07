"""Keg Hound (Act 1 normal, Veteran Nights; about 27 px high, 50 px long).

A cellar mastiff kept to guard the casks: a deep barrel chest, a heavy
black-masked head, a mangy oak-brown coat with two Cellar Mould patches
(shoulder and haunch), a docked tail, and round its neck a brass cask hoop
for a collar with a brass spigot at the throat that still drips ale. The
brass hoop and the tap sticking out of the throat line are its dominant
trait (art bible 3: one oversized feature).

Round 2 (critic-a12-r1-A/B): drawn in the round 1 coordinates and shrunk
by S = 0.8 about the anchor (63 x 34 px to about 50 x 27 px), fur lifted
one step (W3 mid, W4 lit, W2 shadow; far legs W1 so near and far legs
read as two planes), the iron collar replaced by a 5 px brass hoop and a
spigot that breaks the silhouette, idle reduced to ribcage and tail, the
run kept at one body silhouette, a bite smear of two jaw arcs, attack at
60/80/80/80 ms (the runtime scales it into the 0.12 s active window) and a
side-on slump for the death.

Tell (bite 0.4 s, bowl over 0.6 s): forequarters drop, hackles rise, the
head rears with the jaws gaping; the glint sits on the upper jaw at
params.glint [18, -30], clear of the eye.
"""
import math

import numpy as np

import pix
from enemies.rig import ik, glint
from a12util import ScaledFrame, finish, jaw_smear

W, H = 96, 48
AX, AY = 48, 47
S = 0.8
D = (48, 55)  # drawing coordinates of the anchor (round 1 layout)
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "M", "rim": "N7", "act": 1, "prefix": "enemy_keg-hound",
    "glint": [18, -30],
    "timing": {
        "idle": [150] * 4, "move": [80] * 6, "windup": [40, 60, 60, 240],
        "attack": [60, 80, 80, 80], "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX + SPEC["glint"][0], AY + SPEC["glint"][1]

FUR = pix.Mat(["W2", "W3", "W4"], line="W1", light=0.3, shadow=0.28, hl=False)
FAR = pix.Mat(["N2", "W1", "W2"], line="N2", light=0.25, shadow=0.2, hl=False)
MASK = pix.Mat(["N2", "N3", "N4", "N5"], line="N2", light=0.3, shadow=0.25)
HOOP = pix.Mat(["W4", "W5", "F5", "F6"], line="W2", light=0.4, shadow=0.25, side=False)
TAP = pix.Mat(["W3", "W5", "F5", "F6"], line="W2", light=0.4, shadow=0.3, side=False)
RIM = "N7"
GROUND = 54.6  # paw soles, drawing coordinates


class _Raw:
    """Lets rig.glint write in pixel coordinates on a ScaledFrame."""

    def __init__(self, f):
        self.px = f.pp


def frame():
    return ScaledFrame(W, H, S, (AX, AY), D)


def leg_front(c, sh, paw, a=8.0, b=8.5, r=(3.6, 2.9, 2.5)):
    el = ik(sh, (paw[0], paw[1] - 2), a, b, bend=1)
    m = c.capsule(sh, el, r[0], r[1]) | c.capsule(el, (paw[0], paw[1] - 2), r[1], r[2])
    m |= c.ellipse(paw[0] + 1.2, paw[1] - 1.3, 3.1, 1.9)
    return m


def leg_hind(c, hip, paw, a=8.5, b=7.0, r=(4.8, 3.0, 2.5)):
    hock = (paw[0] - 2.5, paw[1] - 6.5)
    knee = ik(hip, hock, a, b, bend=-1)
    m = c.capsule(hip, knee, r[0], r[1]) | c.capsule(knee, hock, r[1], 2.5) | c.capsule(hock, (paw[0], paw[1] - 1.5), 2.5, r[2])
    m |= c.ellipse(paw[0] + 1.2, paw[1] - 1.3, 3.1, 1.9)
    return m


def collar(f, c, cx, cy, rot, tap=True, drip=None):
    """The brass cask hoop (about 5 px wide on screen) and the spigot that
    sticks out forward and down from the throat, past the outline."""
    hoop = c.ellipse(cx, cy + 0.5, 3.2, 9.6, rot=rot)
    f.add(hoop, HOOP, shadow=0, clean=False)
    # a dark seam down the middle of the band (two staves of the hoop)
    a = math.radians(rot)
    ux, uy = -math.sin(a), math.cos(a)
    seam = c.line((cx - ux * 5.5, cy + 1 - uy * 5.5), (cx + ux * 4.5, cy + 1 + uy * 4.5), 1.0) & hoop
    f.over(seam, "W4")
    if not tap:
        return
    sx, sy = cx + 3.0, cy + 9.0
    spout = c.capsule((sx - 2.0, sy), (sx + 10.5, sy - 0.4), 2.5, 2.2) | c.ellipse(sx + 11.0, sy + 2.0, 2.3, 3.0)
    stem = c.rect(sx + 4.4, sy - 4.6, sx + 6.8, sy)
    bar = c.rect(sx + 2.6, sy - 6.6, sx + 8.8, sy - 4.0)
    f.add(spout | stem | bar, TAP, shadow=0)
    if drip is not None:
        q = f.to_px(sx + 11.0, sy + 5.4)
        for k in range(2):
            f.pp(q[0], q[1] + 1 + drip + k, "W5", post=True)


def draw(p, flash=False, glint_on=False, smear_on=None, drip=None):
    f = frame()
    c = f.c
    bx, by, lean = p.get("bx", 0) / S, p.get("by", 0) / S, p.get("lean", 0)
    piv = (46 + bx, 40 + by)

    def B(pt):
        return pix.rot((pt[0] + bx, pt[1] + by), piv, lean)

    fy = lambda q: (q[0] + bx * p.get("feet_follow", 0), min(q[1], GROUND))  # noqa: E731
    # far legs (behind the body): one step darker, a separate plane
    f.add(leg_hind(c, B((33, 40)), fy(p["hb"])), FAR, shadow=0)
    f.add(leg_front(c, B((58, 41)), fy(p["fb"])), FAR, shadow=0)
    # tail: docked stub, raised
    ta = math.radians(p.get("tail", -50))
    t0 = B((24, 34))
    f.add(c.capsule(t0, (t0[0] - 3.4, t0[1] + 6.5 * math.sin(ta)), 2.6, 1.9), FUR, shadow=0)
    # body: haunch, tucked waist, barrel chest (breath lifts the ribcage)
    br = p.get("breath", 0.0)
    hip_m = c.ellipse(*B((32, 38)), 9.0, 7.5)
    waist = c.poly([B((32, 31)), B((54, 30)), B((56, 44)), B((44, 42)), B((34, 45))])
    q = B((55, 38.5 - 0.6 * br))
    chest = c.ellipse(q[0], q[1], 11.0, 9.5 + 0.6 * br, rot=-8 - lean)
    hack = p.get("hackles", 0)
    if hack:
        waist |= c.poly([B((38, 31)), B((42, 31 - hack)), B((46, 30.5)), B((50, 30 - hack)), B((54, 31))])
    body_m = hip_m | waist | chest
    f.add(body_m, FUR)
    # near legs
    f.add(leg_hind(c, B((35, 41)), fy(p["hf"])), FUR, shadow=1)
    f.add(leg_front(c, B((56, 42)), fy(p["ff"]), r=(4.0, 3.1, 2.7)), FUR, shadow=1)
    # Cellar Mould mange: two fixed patches (haunch, shoulder), lit pixel on top
    mange = c.empty()
    for (x, y, rx, ry) in ((31, 34.5, 3.0, 1.9), (49, 32.5, 2.8, 1.9)):
        qq = B((x, y))
        mange |= c.ellipse(qq[0], qq[1], rx, ry)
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
    # the brass keg hoop and spigot (under the head, over the neck)
    cx, cy = pix.lerp(B((58, 34)), (hx - 3, hy + 2), 0.3)
    collar(f, c, cx, cy, p.get("collar_rot", 22) + lean * 0.5, drip=drip)

    def Hd(dx, dy):
        return pix.rot((hx + dx, hy + dy), (hx, hy), ha)

    jaw = p.get("jaw", 0.0)
    cran = c.ellipse(*Hd(0, -1), 6.6, 5.8)
    brow = c.ellipse(*Hd(3, -3.5), 4.5, 2.6)
    f.add(cran | brow, FUR)
    f.add(c.poly([Hd(-5, -4), Hd(-2, -7.5 - p.get("ear", 0)), Hd(1, -5), Hd(-1, -2)]), FUR, shadow=0)
    piv_j = Hd(2, 2.5)
    J = lambda pt: pix.rot(pt, piv_j, 34 * jaw)  # noqa: E731
    mz = c.poly([Hd(2, -3), Hd(10.5, -1.5), Hd(11, 2.5), Hd(3, 3)])
    lj = c.poly([piv_j, J(Hd(10, 3.2)), J(Hd(9.5, 5.6)), J(Hd(2, 6))])
    f.add(lj, MASK, shadow=0)
    f.add(mz, MASK, shadow=1)
    if jaw > 0.25:
        gap = c.poly([Hd(3, 2.6), Hd(10.6, 2.3), J(Hd(10, 3.2)), Hd(3, 4)])
        f.over(gap & ~mz, "F1")
        t1 = f.to_px(*Hd(9.4, 3.0))
        f.pp(t1[0], t1[1], "N7")
        f.pp(t1[0], t1[1] + 1, "N7")
    # nose (2 px Ink) and the eye (2 px Ember under the brow)
    nz = f.to_px(*Hd(10.4, -1.4))
    f.pp(nz[0], nz[1], "N1")
    f.pp(nz[0] - 1, nz[1], "N1")
    e = f.to_px(*Hd(2.6, -2.6))
    f.pp(e[0], e[1], "F3")
    f.pp(e[0] + 1, e[1], "F3")
    if smear_on:
        tip = Hd(11, 1.0)
        rr = math.hypot(tip[0] - piv_j[0], tip[1] - piv_j[1]) + 4.5
        dd = math.degrees(math.atan2(tip[1] - piv_j[1], tip[0] - piv_j[0]))
        jaw_smear(f, piv_j, rr, gape=smear_on, w=3.0, direction=dd)
    if glint_on:
        glint(_Raw(f), GX, GY, size=2)
    return finish(f.render(rim_key=RIM, flash=flash, rim_top=0.5, rim_side=0.3), "W1", flash=flash)


STAND = dict(hb=(32, 54), fb=(62, 54), hf=(37, 54), ff=(58, 54), head=(70, 30))


def P(**kw):
    d = dict(STAND)
    d.update(kw)
    return d


def frames():
    out = {}
    # idle: the body and head hold; the ribcage rises 1 px, the stub tail
    # wags, ale drips from the tap
    out["idle"] = [draw(P(jaw=0.35, breath=0, tail=-50, drip=0)),
                   draw(P(jaw=0.35, breath=1, tail=-58, drip=1)),
                   draw(P(jaw=0.35, breath=1.6, tail=-66, drip=2)),
                   draw(P(jaw=0.35, breath=1, tail=-58, drip=3))]
    # move: a gallop on one body silhouette (gather, push, extend, flight,
    # land, gather); the body only bobs 1 px, the legs do the work
    g = [
        dict(by=1, lean=2, hb=(40, 54), hf=(43, 54), fb=(52, 54), ff=(55, 54), tail=-40),
        dict(by=0, lean=0, hb=(31, 54), hf=(34, 54), fb=(60, 51), ff=(64, 49), tail=-48),
        dict(by=-1, lean=-2, hb=(25, 51), hf=(28, 50), fb=(67, 52), ff=(71, 53), tail=-56),
        dict(by=-1, lean=-1, hb=(27, 49), hf=(31, 50), fb=(67, 54), ff=(70, 54), tail=-56),
        dict(by=0, lean=1, hb=(34, 52), hf=(38, 54), fb=(60, 54), ff=(63, 54), tail=-48),
        dict(by=1, lean=2, hb=(38, 54), hf=(42, 53), fb=(54, 54), ff=(57, 54), tail=-40),
    ]
    out["move"] = [draw(P(jaw=0.45, **q)) for q in g]
    # windup: forequarters drop, hackles up, the head rears, jaws gape
    w0 = P(by=1, lean=4, jaw=0.5, hackles=1, head=(69, 30))
    w1 = P(by=1, lean=6, jaw=0.85, hackles=2, head=(66, 26), hang=-30, ff=(60, 54), fb=(64, 54), tail=-70)
    w2 = P(by=1, lean=7, jaw=1.0, hackles=3, head=(65, 24), hang=-42, ff=(61, 54), fb=(65, 54), hb=(30, 54), hf=(35, 54), tail=-80, ear=-1)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: spring (jaws wide), snap (the jaw smear), bite shut, head-down
    # ram pose held for the bowl over charge
    a0 = P(bx=4, by=-1, lean=-5, jaw=1.0, head=(72, 29), hang=-10, hb=(30, 53), hf=(34, 54), fb=(74, 50), ff=(78, 49), tail=-60)
    a1 = P(bx=8, by=0, lean=-3, jaw=0.45, head=(74, 31), hang=4, hb=(37, 54), hf=(40, 54), fb=(76, 53), ff=(80, 54), tail=-50)
    a2 = P(bx=8, by=0, lean=1, jaw=0.0, head=(73, 33), hang=10, hb=(39, 54), hf=(43, 54), fb=(73, 54), ff=(77, 54), tail=-45)
    a3 = P(bx=5, by=1, lean=5, jaw=0.15, head=(71, 35), hang=20, hackles=2, hb=(34, 54), hf=(38, 53), fb=(66, 54), ff=(70, 54), tail=-35)
    sm_c = (74 + 8 / S + 6, 31 + 0.5)
    out["attack"] = [draw(a0), draw(a1, smear_on=70), draw(a2), draw(a3)]
    # hurt: yelp, recoil back onto the haunches
    out["hurt"] = [draw(P(bx=-3, by=1, lean=-8, jaw=0.9, head=(67, 28), hang=-18, ff=(57, 53), tail=-15)),
                   draw(P(bx=-1, by=1, lean=-3, jaw=0.5, head=(69, 30), hang=-6, tail=-25))]
    # death: stagger, legs buckle, it sinks and slumps on its side (legs
    # folded under), the tap works loose and rolls clear
    d = [draw(P(bx=-2, lean=-10, jaw=1.0, head=(67, 27), hang=-26, ff=(58, 51), tail=-15)),
         draw(P(bx=-1, by=2, lean=-2, jaw=0.7, head=(68, 33), hang=12, hf=(37, 54), ff=(60, 54), fb=(63, 54), tail=0)),
         draw(P(bx=0, by=4, lean=3, jaw=0.5, head=(70, 38), hang=28, hb=(29, 54), hf=(39, 54), fb=(63, 54), ff=(66, 54), tail=10))]
    for k in range(4):
        d.append(slump(k))
    out["death"] = d
    return out


def slump(k):
    """Lying on its side, legs folded under, head down on the floor in front;
    the brass hoop stays on, the tap has come off and rolls a few px clear,
    a small ale puddle spreads under where it was (the held frame settles)."""
    f = frame()
    c = f.c
    s = min(k, 2) * 0.6
    # far legs: folded, only the paws show under the belly
    f.add(c.ellipse(60, 53.4, 4.0, 1.8) | c.ellipse(30, 53.4, 4.5, 1.8), FAR, shadow=0)
    body_m = c.ellipse(45, 47.5 + s, 15.5, 6.6) | c.ellipse(31, 48 + s, 8.5, 6.2) | c.ellipse(56, 47.5 + s, 8.5, 6.8)
    f.add(body_m, FUR)
    mange = (c.ellipse(32, 44 + s, 3.0, 1.9) | c.ellipse(50, 43 + s, 2.8, 1.9)) & body_m
    f.over(mange, "M3")
    f.over(mange & ~np.roll(mange, 1, axis=0), "M4")
    # near legs folded under: haunch over the tucked hind paw, foreleg bent
    f.add(c.ellipse(33, 49.5 + s, 6.5, 4.6), FUR, shadow=1)
    f.add(c.capsule((35, 52.5), (43, 53.0), 2.6, 2.2), FUR, shadow=0)
    f.add(c.capsule((57, 50 + s), (64, 53.0), 3.2, 2.4) | c.ellipse(66, 53.0, 2.8, 1.8), FUR, shadow=0)
    # tail flat on the floor
    f.add(c.capsule((22, 50 + s), (17, 53), 2.4, 1.8), FUR, shadow=0)
    # head down on the floor, jaw slack
    f.add(c.ellipse(69, 48.5 + s * 0.5, 6.2, 5.0), FUR)
    f.add(c.poly([(67, 45 + s), (70, 42.5 + s), (72, 45.5 + s)]), FUR, shadow=0)
    f.add(c.poly([(70, 47.5), (79, 49.5), (79, 54), (70, 54)]), MASK)
    f.over(c.rect(77, 53, 80, 54.6), "F2")
    e = f.to_px(70, 47.5 + s * 0.5)
    f.pp(e[0], e[1], "W1")
    f.pp(e[0] + 1, e[1], "W1")
    # the hoop stays round the neck
    collar(f, c, 62, 46 + s * 0.5, 8, tap=False)
    # the tap, loose on the floor, rolling clear and stopping
    tx = (82, 85, 87, 87)[k]
    f.add(c.capsule((tx - 3, 52.6), (tx + 3, 52.6), 2.0, 1.8) | c.rect(tx - 1, 48.5, tx + 1.2, 52), TAP, shadow=0)
    if k >= 1:
        q = f.to_px(72, 55)
        for i in range(2 + 2 * min(k, 2)):
            f.pp(q[0] + i, q[1], "W4", post=True)
    return finish(f.render(rim_key=RIM, rim_top=0.5, rim_side=0.3), "W1")
