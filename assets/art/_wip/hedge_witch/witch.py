"""Hedge Witch (second playable class, 48 px hero; veterans-and-classes rule 8).

Code-drawn with the Acts 2 and 3 rig (../acts23/pix.py, enemies/rig.py):
every frame is the same named parts re-posed, so volumes never drift over
15 animations.

Look: a moss-green hooded cloak (L ramp) whose hood ends in a short tail
that trails like the Newcomer's scarf, a plum dress (Arcane, the Wits
colour), a tall crooked oak staff with a small iron lantern hanging from
the crook and a sprig of herbs tied under it, a leather satchel of herbs
on the hip. Dominant trait (bible 3): the tall staff with the hanging
lantern, taller than she is. Hero rules: master palette only, Ink outline,
Straw W6 rim, top key light.

Pose dicts (all coordinates in cell pixels, facing right):
  hip      (x, y) pelvis centre
  lean     torso tilt in degrees (+ = forward, clockwise on screen)
  rot      whole-body rotation about `piv` (rolls, flips, the fall)
  feet     ((x, y, lift), (x, y, lift)) back foot, front foot
  hands    (back hand, front hand) targets
  staff    (gx, gy, ang, s): grip point, direction of the staff's top in
           degrees (-90 = straight up), distance grip -> top
  swing    lantern angle from vertical (+ = swung to the right)
  wind     cloak and hood-tail trail (px; + = streams back)
  lift     cloak hem lift (px; falling, jumping)
"""
from __future__ import annotations

import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "acts23"))
import pix  # noqa: E402
from enemies.rig import ik, smear  # noqa: E402

W, H = 128, 80
STAFF_LEN = 50.0

CLOAK = pix.Mat(["L1", "L2", "L2", "L3"], line="L1", light=0.28, shadow=0.28)
CLOAK_IN = pix.Mat(["N2", "L1", "L1", "L2"], line="N2", light=0.2, shadow=0.3, side=False)
DRESS = pix.Mat(["A1", "A2", "A2", "A3"], line="A1", light=0.30, shadow=0.30)
SLEEVE = pix.Mat(["A1", "A2", "A2", "A3"], line="A1", light=0.4, shadow=0.25, side=False)
SKIN = pix.Mat(["W3", "W4", "W5", "W5"], line="W2", light=0.35, shadow=0.25, side=False)
HAIR = pix.Mat(["N2", "N3", "N4", "N4"], line="N2", light=0.4, shadow=0.2, side=False)
OAK_FLAT = pix.Mat(["W1", "W2", "W3", "W3"], line="W1", flat=True, side=False)
OAK = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.45, shadow=0.2, side=False)
LEATHER = pix.Mat(["W1", "W2", "W3", "W3"], line="W1", light=0.35, shadow=0.25)
BOOT = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.35, shadow=0.25, side=False)
STOCK = pix.Mat(["N2", "N3", "N4", "N4"], line="N2", light=0.3, shadow=0.2, side=False)
IRON = pix.Mat(["N2", "N3", "N4", "N5"], line="N2", light=0.4, shadow=0.2, side=False)
HERB = pix.Mat(["L1", "L2", "L3", "L3"], line="L1", light=0.5, shadow=0.0, side=False)
FOLD = pix.Mat(["L1", "L1", "L1", "L1"], flat=True, side=False)
RIM = "W6"

BASE = dict(hip=(62.0, 60.0), lean=4.0, rot=0.0, piv=(62.0, 60.0), head=(0.0, 0.0),
            feet=((58.0, 79.0, 0.0), (66.0, 79.0, 0.0)), hands=((57.0, 62.0), (73.0, 55.0)),
            staff=(73.0, 55.0, -90.0, 27.0), swing=0.0, wind=0.0, lift=0.0, flutter=0.0,
            skirt=0.0, glow=0, knee=1.0, elbow=(-1.0, -1.0), two_hand=False, back_grip=9.0,
            tuck=False, eye=True, staff_front=True, lantern_lit=True, face_down=False)


def pose(**kw):
    p = dict(BASE)
    p.update(kw)
    return p


def _poly_rot(c, pts):
    return c.poly(pts)


def _floored(f, floor):
    """Clips every part to rows above the floor line (cloth pools on the
    floor instead of running off the cell); the outline then sits on it."""
    if floor is None:
        return f
    keep = f.c.Y < floor
    add, over, post = f.add, f.over, f.post

    def add2(mask, mat, **kw):
        return add(mask & keep, mat, **kw)

    f.add = add2
    f.over = lambda m, k: over(m & keep, k)
    f.post = lambda m, k: post(m & keep, k)
    return f


def draw(p, flash=False, smear_spec=None, effects=None, floor=79.0):
    f = _floored(pix.Frame(W, H), floor)
    c = f.c
    hx, hy = p["hip"]
    lean = p["lean"]
    rot = p["rot"]
    piv = p["piv"]

    def R(q):
        """Body point -> cell point: whole-body rotation (rolls, the fall)."""
        return pix.rot(q, piv, rot) if rot else q

    def T(x, y):
        """Torso-space point (relative to the hip, before the lean)."""
        return R(pix.rot((hx + x, hy + y), (hx, hy), lean))

    hip = R((hx, hy))
    neck = T(0, -15.5)
    hdx, hdy = p["head"]
    head = T(0.6 + hdx, -20.2 + hdy)
    sh_back = T(-2.0, -13.5)
    sh_front = T(1.5, -13.5)
    waist = T(0, -4.0)
    wind, lift, flut = p["wind"], p["lift"], p["flutter"]
    ang_all = lean + rot

    # ------------------------------------------------------------------ cloak (back panel)
    # Hangs from the shoulders behind the body to just above the boots;
    # the back edge trails with `wind`, the hem lifts with `lift` and has
    # three ragged points that ripple with `flutter`.
    hem_y = 15.5 - lift
    back = [T(-1.5, -16.5), T(-4.5, -13.0), T(-6.0 - wind * 0.3, -6.0 + lift * 0.1),
            T(-7.5 - wind * 0.7, 2.0 - lift * 0.15), T(-9.0 - wind - max(lift, 0) * 0.4, hem_y - 2 - max(lift, 0) * 0.8)]
    hem = []
    n_pts = 5
    for i in range(n_pts + 1):
        t = i / n_pts
        x = (-9.0 - wind - max(lift, 0) * 0.4) * (1 - t) + (2.5 - wind * 0.15) * t
        yy = (hem_y - max(lift, 0) * 0.9 + 0.5) * (1 - t) + (hem_y - 0.5) * t
        dip = 1.6 if i % 2 == 1 else 0.0
        yy += dip + math.sin(flut + t * 5.0) * 0.8
        hem.append(T(x, yy))
    front = [T(3.0, 4.0), T(2.5, -6.0), T(2.5, -14.0)]
    cloak_pts = back + hem + front
    cloak = c.poly(cloak_pts)
    f.add(cloak, CLOAK, rim="all")
    folds = c.line(T(-4.6, -5.0), hem[1], 1.0) | c.line(T(-2.0, 1.0), hem[3], 1.0)
    f.add(folds & cloak, FOLD, shadow=0, line=False, rim=False, clean=False)

    # ------------------------------------------------------------------ back arm
    def arm(sh, hand, bend, mat, front):
        el = ik(sh, hand, 6.0, 6.0, bend=bend)
        m = c.capsule(sh, el, 2.0, 1.8) | c.capsule(el, hand, 1.8, 1.5)
        f.add(m, mat, rim=front)
        f.add(c.ellipse(hand[0], hand[1], 1.7, 1.6), SKIN, shadow=0, rim=front, clean=False)

    staff = p["staff"]
    gx, gy, sang, s_top = staff
    u = (math.cos(math.radians(sang)), math.sin(math.radians(sang)))
    top = (gx + u[0] * s_top, gy + u[1] * s_top)
    bot = (gx - u[0] * (STAFF_LEN - s_top), gy - u[1] * (STAFF_LEN - s_top))
    back_hand = p["hands"][0]
    if p["two_hand"] and not p.get("staff_free"):
        d = p["back_grip"]
        back_hand = (gx - u[0] * d, gy - u[1] * d)
    front_hand = p["hands"][1] if p.get("staff_free") else (gx, gy)

    eb, ef = p["elbow"]
    arm(sh_back, back_hand, eb, SLEEVE, False)

    # ------------------------------------------------------------------ legs
    def leg(foot, front):
        fx, fy, fl = foot
        ankle = R((fx, fy - 3.0 - fl))
        hp = T(-1.2 if not front else 1.2, 0.5)
        kn = ik(hp, ankle, 9.0, 8.5, bend=p["knee"])
        f.add(c.capsule(hp, kn, 2.4, 2.0) | c.capsule(kn, ankle, 2.0, 1.6), STOCK, rim=False)
        ba = math.degrees(math.atan2(ankle[1] - kn[1], ankle[0] - kn[0])) - 90.0
        ba = max(-60.0, min(60.0, ba)) if not p["tuck"] else ba
        if p.get("boot_ang") is not None:
            ba = p["boot_ang"]
        pts = [(-2.1, -4.0), (1.9, -4.0), (2.1, -0.5), (4.8, 1.0), (4.8, 3.0), (-2.4, 3.0)]
        bp = [pix.rot((ankle[0] + x, ankle[1] + y), ankle, ba * 0.5) for x, y in pts]
        bm = c.poly(bp)
        if fl <= 0 and not rot:
            bm &= c.Y < fy
        f.add(bm, BOOT, shadow=0, rim=False)
        return kn, ankle

    kb, ab = leg(p["feet"][0], False)
    kf, af = leg(p["feet"][1], True)

    # ------------------------------------------------------------------ skirt
    sk = p["skirt"]
    kl, kr = (kb, kf) if kb[0] <= kf[0] else (kf, kb)
    hem_l = (kl[0] - 3.0, kl[1] + 3.2)
    hem_r = (kr[0] + 3.0 + sk, kr[1] + 3.2)
    skirt = c.poly([T(-4.2, -3.0), T(4.2, -3.0), T(5.2, 0.5), (kr[0] + 2.4, kr[1] - 0.5), hem_r,
                    ((hem_l[0] + hem_r[0]) / 2, (hem_l[1] + hem_r[1]) / 2 + 1.0), hem_l, T(-5.0, 0.5)])
    f.add(skirt, DRESS)

    # ------------------------------------------------------------------ torso
    torso = c.capsule(T(0, -3.5), T(0.3, -13.0), 4.0, 3.6)
    f.add(torso, DRESS)
    # belt
    belt = c.capsule(T(-4.0, -4.0), T(4.0, -4.0), 1.0)
    f.add(belt, LEATHER, shadow=1, rim=False)
    # satchel on the back hip, strap across the chest
    strap = c.line(T(2.5, -13.5), T(-3.5, -3.5), 1.2)
    f.add(strap, LEATHER, shadow=0, rim=False, clean=False)
    bag_c = T(-4.8, -0.5)
    bag = c.poly([T(-7.6, -3.0), T(-2.2, -3.0), T(-2.0, 1.8), T(-3.0, 2.9), T(-6.8, 2.9), T(-7.8, 1.8)])
    # herbs poking out of the bag
    for (x0, x1, y1) in ((-6.8, -7.8, -7.0), (-4.8, -4.2, -7.8), (-3.0, -2.0, -6.4)):
        f.add(c.line(T(x0, -3.0), T(x1, y1), 1.3), HERB, shadow=0, rim=False, clean=False)
    f.add(bag, LEATHER, rim=False)
    flap = c.poly([T(-7.8, -3.2), T(-2.0, -3.2), T(-2.2, -0.8), T(-4.9, 0.4), T(-7.6, -0.8)])
    f.add(flap, LEATHER, shadow=1, rim=False)

    # ------------------------------------------------------------------ head
    def H_(x, y):
        return pix.rot((head[0] + x, head[1] + y), head, ang_all)
    face = c.ellipse(*H_(1.8, 0.8), 3.8, 4.1, rot=ang_all)
    face |= c.poly([H_(3.6, 0.2), H_(5.6, 1.6), H_(3.8, 2.6)])  # nose
    f.add(face, SKIN, rim=False, line=False, shadow=1)
    fr = [H_(-1.0, -4.0), H_(4.6, -3.8), H_(4.4, -2.4), H_(1.6, -2.4), H_(-0.4, -0.6)]
    f.add(c.poly(fr), HAIR, shadow=0, rim=False, clean=False, line=False)

    # ------------------------------------------------------------------ mantle and hood
    mantle = c.ellipse(*T(-0.6, -12.4), 6.2, 4.6, rot=ang_all)
    mantle |= c.poly([T(-6.2, -12.0), T(5.2, -12.0), T(4.0, -8.0), T(-6.6, -7.2)])
    f.add(mantle, CLOAK)
    # hood: a rounded cowl whose soft peak flops backwards (trails with wind)
    tw, tl = max(-3.0, min(wind, 5.0)), lift
    peak = [H_(-1.0, -4.0), H_(-4.5 - tw * 0.3, -4.3 + tw * 0.05 - tl * 0.1),
            H_(-7.5 - tw * 0.7, -3.0 + tw * 0.05 - tl * 0.25),
            H_(-9.6 - tw * 1.0, -0.4 + math.sin(flut) * 0.6 - tl * 0.45)]
    hood = c.ellipse(*H_(-0.9, -0.7), 5.4, 5.9, rot=ang_all)
    hood |= c.chain(peak, [3.0, 2.8, 2.0, 1.1])
    opening = c.ellipse(*H_(3.2, 1.3), 4.0, 4.6, rot=ang_all)
    f.add(hood & ~opening, CLOAK, rim="all")
    inner = c.ellipse(*H_(2.4, 1.0), 4.1, 4.9, rot=ang_all) & ~opening & hood

    # ------------------------------------------------------------------ staff
    def draw_staff():
        sm = c.capsule(bot, top, 1.05, 1.25)
        n = (-u[1], u[0]) if u[0] >= -0.5 else (u[1], -u[0])
        # the crook curls forward from the top, then down
        k1 = (top[0] + u[0] * 1.8 + n[0] * 1.2, top[1] + u[1] * 1.8 + n[1] * 1.2)
        k2 = (top[0] + u[0] * 1.6 + n[0] * 3.6, top[1] + u[1] * 1.6 + n[1] * 3.6)
        k3 = (top[0] + u[0] * 0.0 + n[0] * 4.6, top[1] + u[1] * 0.0 + n[1] * 4.6)
        kn = (top[0] - u[0] * 9.0, top[1] - u[1] * 9.0)
        sm |= c.ellipse(kn[0], kn[1], 1.5, 1.5)
        f.add(sm, OAK_FLAT, shadow=1, rim=False)
        if p.get("staff_flash"):
            f.post(sm, "N8")
        f.add(c.chain([top, k1, k2, k3], [1.3, 1.25, 1.15, 1.0]), OAK, shadow=0)
        f.over(sm & c.capsule((bot[0] + n[0] * 0.9, bot[1] + n[1] * 0.9), (top[0] + n[0] * 0.9, top[1] + n[1] * 0.9), 0.6), "W2")
        f.over(sm & c.capsule((bot[0] - n[0] * 0.9, bot[1] - n[1] * 0.9), (top[0] - n[0] * 0.9, top[1] - n[1] * 0.9), 0.5), "W4")
        # herb charm tied under the crook
        hc = (top[0] - u[0] * 4.0, top[1] - u[1] * 4.0)
        f.add(c.ellipse(hc[0] - n[0] * 1.4, hc[1] - n[1] * 1.4 + 0.5, 1.4, 2.0), HERB, shadow=0, rim=False, clean=False)
        f.over(c.line((hc[0] - n[0] * 1.0, hc[1] - n[1] * 1.0), (hc[0] + n[0] * 1.0, hc[1] + n[1] * 1.0), 1.2), "W5")
        return k3

    def draw_lantern(hook):
        sw = p["swing"]
        d = (math.sin(math.radians(sw)), math.cos(math.radians(sw)))
        ring = (hook[0] + d[0] * 1.5, hook[1] + d[1] * 1.5)
        lc = (hook[0] + d[0] * 6.2, hook[1] + d[1] * 6.2)
        if p.get("lantern_at"):
            # fallen: the lantern lies on its side on the floor
            lc, sw = p["lantern_at"], -90.0
        else:
            f.add(c.line(hook, ring, 1.0), IRON, shadow=0, rim=False, clean=False, line=False)

        def L(x, y):
            return pix.rot((lc[0] + x, lc[1] + y), lc, -sw)
        body = c.poly([L(-2.6, -2.6), L(2.6, -2.6), L(2.6, 3.0), L(-2.6, 3.0)])
        cap = c.poly([L(-1.6, -4.4), L(1.6, -4.4), L(3.2, -2.4), L(-3.2, -2.4)])
        f.add(body, IRON, shadow=0, rim=False)
        f.add(cap, IRON, shadow=0)
        glass = c.poly([L(-1.5, -1.6), L(1.5, -1.6), L(1.5, 2.0), L(-1.5, 2.0)])
        if p["lantern_lit"]:
            f.over(glass, "F5")
            core = c.poly([L(-0.8, -0.8), L(0.8, -0.8), L(0.8, 1.6), L(-0.8, 1.6)])
            f.over(core, "N8" if p["glow"] >= 2 else "F6")
        else:
            f.over(glass, "W2")
        return lc

    if p.get("staff_free"):
        arm(sh_front, front_hand, ef, SLEEVE, True)
        hook = draw_staff()
        lc = draw_lantern(hook)
    else:
        hook = draw_staff()
        lc = draw_lantern(hook)
        arm(sh_front, front_hand, ef, SLEEVE, True)

    # ------------------------------------------------------------------ overlays
    if p["eye"]:
        ex, ey = H_(2.9, -0.2)
        f.over(c.rect(int(ex), int(ey), int(ex) + 1, int(ey) + 2), "N1")
    f.over(inner & ~opening, "L1")

    if smear_spec:
        cen, ro, ri, a0, a1 = smear_spec
        m = smear(c, cen, ro, ri, a0, a1)
        core = smear(c, cen, ro - 0.6, ri + 1.4, a0 + 6, a1 - 6)
        f.post(m, "W6")
        f.post(core & m, "N8")

    if p["glow"]:
        g = p["glow"]
        r = {1: 0, 2: 5.5, 3: 8.5}[g]
        if r:
            ring = c.ellipse(lc[0], lc[1] + 0.5, r, r) & ~c.ellipse(lc[0], lc[1] + 0.5, r - 1.2, r - 1.2)
            if g == 3:
                ang = np.degrees(np.arctan2(c.Y - lc[1], c.X - lc[0])) % 45
                ring &= ang > 12
            f.post(ring, "W6" if g == 2 else "F6")
        if g >= 2:
            for k, (ox, oy) in enumerate(((-7, -6), (8, -4), (-5, 7), (9, 6)) if g == 3 else ((-6, -5), (7, -3))):
                sx, sy = int(lc[0] + ox), int(lc[1] + oy)
                pts = [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]
                for (dx, dy) in pts:
                    f.px(sx + dx, sy + dy, "A3" if (dx or dy) else "N8", post=True)
    if effects:
        for m, key in effects(c, dict(lantern=lc, top=top, bot=bot, hook=hook)):
            f.post(m, key)

    return f.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.45, flash=flash, keep_flash=())


def draw_ball(theta, centre=(63.0, 68.0), r=11.0, staff_y=None, swing=-20.0, flutter=0.0, show_face=False):
    """Roll frames 2 to 5 (bible 5.5: a tight ball): the cloak wrapped round
    a tucked body, hood at angle theta (0 = right, 90 = down, clockwise as
    she rolls forward), boots and skirt opposite, the staff held level
    through the ball with the lantern swinging at the crook."""
    f = _floored(pix.Frame(W, H), 79.0)
    c = f.c
    cx, cy = centre

    def D(a, d):
        return (cx + d * math.cos(math.radians(a)), cy + d * math.sin(math.radians(a)))
    # boots and shins sticking out opposite the hood
    for k, off in enumerate((150, 175)):
        a = theta + off
        knee = D(a - 25, r - 3.5)
        ank = D(a - 5, r + 1.0)
        f.add(c.capsule(knee, ank, 2.0, 1.8), STOCK, rim=False)
        toe = D(a + 12, r + 2.0)
        f.add(c.capsule(ank, toe, 2.2, 1.9), BOOT, shadow=0, rim=False)
    ball = c.ellipse(cx, cy, r, r * 0.95)
    f.add(ball, CLOAK, rim="all")
    # skirt and legs: a plum wedge on the near side towards the boots
    sk = c.ellipse(*D(theta + 160, r * 0.42), 4.8, 4.0, rot=theta + 160) & ball
    f.add(sk, DRESS, rim=False)
    # satchel
    bag_c = D(theta + 245, r * 0.45)
    f.add(c.ellipse(bag_c[0], bag_c[1], 2.6, 2.2, rot=theta), LEATHER, rim=False)
    # fold lines
    f.add((c.line(D(theta + 70, 2.0), D(theta + 100, r - 0.5), 1.0) | c.line(D(theta + 220, 2.0), D(theta + 200, r - 0.5), 1.0)) & ball,
          FOLD, shadow=0, line=False, rim=False, clean=False)
    # hood bump with the peak trailing (against the roll)
    hc = D(theta, r * 0.62)
    hood = c.ellipse(hc[0], hc[1], 4.6, 4.6)
    peak = [D(theta - 6, r * 0.7), D(theta - 28, r + 1.0), D(theta - 48, r + 3.0)]
    hood |= c.chain(peak, [2.6, 1.8, 1.0])
    f.add(hood, CLOAK, rim="all")
    if show_face:
        fc = D(theta + 18, r * 0.62)
        f.add(c.ellipse(fc[0], fc[1], 2.3, 2.6) & hood, SKIN, rim=False, line=False, shadow=0)
    # staff level through the ball, crook forward
    sy = cy - 3 if staff_y is None else staff_y
    bot, top = (cx - 16, sy + 0.5), (cx + 30, sy - 0.5)
    sm = c.capsule(bot, top, 1.05, 1.25)
    f.add(sm, OAK_FLAT, shadow=0, rim=False)
    f.over(sm & c.capsule((bot[0], bot[1] + 0.9), (top[0], top[1] + 0.9), 0.6), "W2")
    k1, k2, k3 = (top[0] + 1.8, top[1] - 1.2), (top[0] + 3.6, top[1] + 0.2), (top[0] + 4.0, top[1] + 2.6)
    f.add(c.chain([top, k1, k2, k3], [1.3, 1.25, 1.15, 1.0]), OAK, shadow=0)
    # hands on the staff
    for hx_ in (cx - 2, cx + 5):
        f.add(c.ellipse(hx_, sy, 1.7, 1.6), SKIN, shadow=0, rim=False, clean=False)
    # lantern
    sw = swing
    d = (math.sin(math.radians(sw)), math.cos(math.radians(sw)))
    hook = k3
    ring = (hook[0] + d[0] * 1.5, hook[1] + d[1] * 1.5)
    lc = (hook[0] + d[0] * 6.2, hook[1] + d[1] * 6.2)
    f.add(c.line(hook, ring, 1.0), IRON, shadow=0, rim=False, clean=False, line=False)

    def L(x, y):
        return pix.rot((lc[0] + x, lc[1] + y), lc, -sw)
    f.add(c.poly([L(-2.6, -2.6), L(2.6, -2.6), L(2.6, 3.0), L(-2.6, 3.0)]), IRON, shadow=0, rim=False)
    f.add(c.poly([L(-1.6, -4.4), L(1.6, -4.4), L(3.2, -2.4), L(-3.2, -2.4)]), IRON, shadow=0)
    f.over(c.poly([L(-1.5, -1.6), L(1.5, -1.6), L(1.5, 2.0), L(-1.5, 2.0)]), "F5")
    f.over(c.poly([L(-0.8, -0.8), L(0.8, -0.8), L(0.8, 1.6), L(-0.8, 1.6)]), "F6")
    return f.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.45)


def draw_lying(stage, lit=True):
    """Death frames 8 to 10: face down on the floor, head to the right, the
    cloak draped over her, the boots at the left, one hand reaching for the
    fallen staff; the lantern lies on its side by the crook. stage 0..2
    settles the body lower; the last frame has the lantern gutter out."""
    f = _floored(pix.Frame(W, H), 79.0)
    c = f.c
    fl = 79.0
    sink = stage * 0.6
    # boots and stockings at the left
    for k, (x, y) in enumerate(((44.0, fl - 3.5), (47.0, fl - 2.5))):
        f.add(c.capsule((x + 6, y - 0.5), (x + 1, y), 1.8, 1.6), STOCK, rim=False)
        f.add(c.poly([(x - 3, y - 2.2), (x + 2, y - 2.4), (x + 2.2, y + 2.6), (x - 3, y + 2.6)]), BOOT, shadow=0, rim=False)
    # skirt
    f.add(c.ellipse(55.5, fl - 4.0 + sink * 0.5, 6.5, 3.6), DRESS)
    # the body under the cloak: a long low mound
    mound = c.poly([(50.0, fl), (52.0, fl - 6.5 + sink), (60.0, fl - 9.0 + sink), (70.0, fl - 9.5 + sink),
                    (76.0, fl - 7.5 + sink), (78.0, fl)])
    mound |= c.ellipse(66.0, fl - 5.5 + sink * 0.5, 11.0, 4.6 - sink * 0.4)
    f.add(mound, CLOAK, rim="all")
    folds = c.line((57.0, fl - 6.0), (54.0, fl - 1.0), 1.0) | c.line((66.0, fl - 7.0), (64.0, fl - 1.0), 1.0)
    f.add(folds & mound, FOLD, shadow=0, line=False, rim=False, clean=False)
    # satchel spilled at her hip, herbs on the floor
    f.add(c.ellipse(57.0, fl - 2.6, 3.0, 2.4), LEATHER, rim=False)
    f.add(c.line((52.5, fl - 1.0), (50.0, fl - 1.0), 1.4), HERB, shadow=0, rim=False, clean=False)
    # hood, face down, the peak flopped over the back
    hc = (80.0, fl - 5.5 + sink * 0.5)
    hood = c.ellipse(hc[0], hc[1], 5.4, 5.0)
    hood |= c.chain([(hc[0] - 2.0, hc[1] - 4.0), (hc[0] - 6.0, hc[1] - 5.6 + sink * 0.4), (hc[0] - 9.5, hc[1] - 4.0 + sink * 0.6)],
                    [2.6, 1.9, 1.1])
    f.add(hood, CLOAK, rim="all")
    # outstretched arm towards the staff
    sh = (76.0, fl - 3.5)
    hand = (90.0 - stage * 0.5, fl - 2.0)
    f.add(c.capsule(sh, hand, 1.9, 1.5), SLEEVE, rim=False)
    f.add(c.ellipse(hand[0] + 1.0, hand[1], 1.7, 1.5), SKIN, shadow=0, rim=False, clean=False)
    # staff on the floor
    bot, top = (84.0, fl - 1.6), (116.0, fl - 1.4)
    sm = c.capsule(bot, top, 1.05, 1.2)
    f.add(sm, OAK_FLAT, shadow=0, rim=False)
    f.over(sm & c.capsule((bot[0], bot[1] + 0.9), (top[0], top[1] + 0.9), 0.6), "W2")
    k1, k2, k3 = (top[0] + 1.8, top[1] - 1.3), (top[0] + 3.4, top[1] - 3.2), (top[0] + 2.2, top[1] - 5.0)
    f.add(c.chain([top, k1, k2, k3], [1.25, 1.2, 1.1, 1.0]), OAK, shadow=0)
    # lantern on its side ahead of the crook
    lc = (108.0, fl - 3.0)

    def L(x, y):
        return pix.rot((lc[0] + x, lc[1] + y), lc, -90.0)
    f.add(c.poly([L(-2.6, -2.6), L(2.6, -2.6), L(2.6, 3.0), L(-2.6, 3.0)]), IRON, shadow=0, rim=False)
    f.add(c.poly([L(-1.6, -4.4), L(1.6, -4.4), L(3.2, -2.4), L(-3.2, -2.4)]), IRON, shadow=0)
    glass = c.poly([L(-1.5, -1.6), L(1.5, -1.6), L(1.5, 2.0), L(-1.5, 2.0)])
    f.over(glass, "F5" if lit else "W2")
    if lit:
        f.over(c.poly([L(-0.8, -0.8), L(0.8, -0.8), L(0.8, 1.6), L(-0.8, 1.6)]), "F6")
    return f.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.45)
