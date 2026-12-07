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
STAFF_LEN = 56.0  # round 2: 6 px longer so the lantern hangs above the hood line in idle

# Round 2 values (critic A 1, B 7): lit planes L2/L3, L1 only for lines,
# folds and a thin underside, so she holds against the oak tavern wall and
# the Act 1 stone; the dress mid is A2 with A1 kept to lines and folds.
CLOAK = pix.Mat(["L1", "L2", "L3", "L3"], line="L1", light=0.45, shadow=0.10)
CLOAK_IN = pix.Mat(["N2", "L1", "L1", "L2"], line="N2", light=0.2, shadow=0.3, side=False)
DRESS = pix.Mat(["A1", "A2", "A2", "A3"], line="A1", light=0.26, shadow=0.10, side=False)
SLEEVE = pix.Mat(["A1", "A2", "A2", "A3"], line="A1", light=0.4, shadow=0.12, side=False)
SKIN = pix.Mat(["W3", "W4", "W5", "W5"], line="W2", light=0.35, shadow=0.25, side=False)
HAIR = pix.Mat(["N2", "N3", "N4", "N4"], line="N2", light=0.4, shadow=0.2, side=False)
OAK_FLAT = pix.Mat(["W1", "W2", "W3", "W3"], line="W1", flat=True, side=False)
OAK = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.45, shadow=0.2, side=False)
LEATHER = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.35, shadow=0.2)
BOOT = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.35, shadow=0.25, side=False)
STOCK = pix.Mat(["N2", "N3", "N4", "N4"], line="N2", light=0.3, shadow=0.2, side=False)
IRON = pix.Mat(["N2", "N3", "N4", "N5"], line="N2", light=0.4, shadow=0.2, side=False)
HERB = pix.Mat(["L1", "L2", "L3", "L3"], line="L1", light=0.5, shadow=0.0, side=False)
FOLD = pix.Mat(["L1", "L1", "L1", "L1"], flat=True, side=False)
# Round 2 (B 4): the far leg one step darker, so the two strides of the run
# tell apart.
STOCK_FAR = pix.Mat(["N1", "N2", "N3", "N3"], line="N1", light=0.3, shadow=0.2, side=False)
BOOT_FAR = pix.Mat(["N2", "W1", "W2", "W3"], line="N2", light=0.35, shadow=0.25, side=False)
RIM = "W6"

BASE = dict(hip=(62.0, 60.0), lean=4.0, rot=0.0, piv=(62.0, 60.0), head=(0.0, 0.0),
            feet=((58.0, 79.0, 0.0), (66.0, 79.0, 0.0)), hands=((57.0, 62.0), (73.0, 55.0)),
            staff=(73.0, 55.0, -90.0, 27.0), swing=0.0, wind=0.0, lift=0.0, flutter=0.0,
            skirt=0.0, glow=0, knee=1.0, elbow=(-1.0, -1.0), two_hand=False, back_grip=9.0,
            tuck=False, eye=True, staff_front=True, lantern_lit=True, face_down=False,
            lantern_dx=0.0, hem_up=0.0, staff_len=STAFF_LEN, shift_upper=None)


def pose(**kw):
    p = dict(BASE)
    p.update(kw)
    return p


RIM_ON = {pix.RGB[k] for k in ("L1", "L2", "L3", "A1", "A2", "A3")}
INK = pix.RGB["N1"]
STAFF_COLS = {pix.RGB[k] for k in ("W2", "W3", "W4")}


def rim_pass(img, y_up, y_back, y_front):
    """Round 2 (critic A 2, B 8): the Straw rim, 1 px, on the cloak and the
    sleeve wherever they meet the outline: every up-facing edge above y_up,
    the back (left) edge of the cloak down to the satchel (y_back) and the
    outer (right) edge of the shoulder and sleeve (y_front). Lone rim pixels
    are dropped (8.2)."""
    a = np.array(img)
    h, w = a.shape[:2]
    op = a[..., 3] > 0
    col = [[tuple(int(v) for v in a[y, x, :3]) for x in range(w)] for y in range(h)]

    def outside(x, y, dx, dy, also=()):
        # (x+dx, y+dy) is the Ink outline with open air (or, for the sleeve,
        # the staff) beyond it
        x1, y1, x2, y2 = x + dx, y + dy, x + 2 * dx, y + 2 * dy
        if not (0 <= x1 < w and 0 <= y1 < h) or not op[y1, x1] or col[y1][x1] != INK:
            return False
        return not (0 <= x2 < w and 0 <= y2 < h) or not op[y2, x2] or col[y2][x2] in also
    r = np.zeros((h, w), bool)
    for y in range(h):
        for x in range(w):
            if not op[y, x] or col[y][x] not in RIM_ON:
                continue
            if (y < y_up and outside(x, y, 0, -1)) or (y < y_back and outside(x, y, -1, 0)) or \
                    (y < y_front and outside(x, y, 1, 0, STAFF_COLS)):
                r[y, x] = True
    from scipy import ndimage as ndi
    lab, n = ndi.label(r, structure=np.ones((3, 3)))
    if n:
        sizes = ndi.sum(r, lab, range(1, n + 1))
        keep = np.zeros(n + 1, bool)
        keep[1:] = sizes >= 2
        r = keep[lab]
    a[r, :3] = pix.RGB["W6"]
    from PIL import Image
    return Image.fromarray(a, "RGBA")


TRIO = (pix.RGB["F5"], pix.RGB["F6"], pix.RGB["N8"])


def no_trio(img):
    """Principle 2 (critic A 1 and 9, B 5): Gold, Spark and Candle together
    belong to the d20 and crits. In any frame that carries Candle (a smear,
    a flash, a burst), the lantern's Spark core drops to Straw."""
    a = np.array(img)
    present = [((a[..., :3] == np.array(t)).all(-1) & (a[..., 3] > 0)).any() for t in TRIO]
    if all(present):
        m = (a[..., :3] == np.array(TRIO[1])).all(-1)
        a[m, :3] = pix.RGB["W6"]
    from PIL import Image
    return Image.fromarray(a, "RGBA")


def shift_upper(img, cut, dy, x1=None):
    """Idle breath (critic A 3, B 9): rows above `cut` move down dy px as one
    piece (nothing is redrawn, so the hood never boils); the row at the cut
    is absorbed."""
    if not dy:
        return img
    a = np.array(img)
    out = a.copy()
    x1 = a.shape[1] if x1 is None else x1
    if dy > 0:
        out[dy:cut + dy, :x1] = a[0:cut, :x1]
        out[0:dy, :x1] = 0
    else:
        # round 3 (B 1): a lift; the rows above the cut rise and the cut
        # row is held, so the chest stretches by 1 px
        k = -dy
        out[0:cut - k, :x1] = a[k:cut, :x1]
    from PIL import Image
    return Image.fromarray(out, "RGBA")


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


# Round 3 (A W4): the lantern is her 50% trait. 6 x 7 px (cap row
# included), an N6/N5 metal cap on top, glass F5 with a Spark core, and a
# 1 px Ink bail drawn after the outline, so open air shows between the hook and
# the lantern in silhouette.
LANTERN_DROP = 9.0


def lantern_parts(f, c, lc, sw, lit, bail_from=None):
    """Draws the lantern centred on lc, hung at angle sw (degrees from
    vertical): 6 x 7 px when it hangs near vertical (the centre snaps to the
    pixel grid then), an N6 cap row over an N5 row, 4 x 4 glass with a 2 x 3
    core, a dark base row. bail_from: the hook point; a 1 px Ink bail joins
    it to the cap after the outline pass, so the silhouette shows a gap."""
    if abs(((sw + 180.0) % 360.0) - 180.0) < 20.0:
        lc = (round(lc[0]), round(lc[1]))
        sw = 0.0 if abs(sw) < 20.0 else sw

    def L(x, y):
        return pix.rot((lc[0] + x, lc[1] + y), lc, -sw)

    def box(x0, y0, x1, y1):
        return c.poly([L(x0, y0), L(x1, y0), L(x1, y1), L(x0, y1)])
    whole = box(-2.95, -3.6, 2.95, 3.0)
    f.add(whole, IRON, shadow=0, rim=False, clean=False)
    f.over(box(-2.95, -3.6, 2.95, -3.0), "N6")
    f.over(box(-2.95, -3.0, 2.95, -2.0), "N5")
    glass = box(-1.95, -2.0, 1.95, 2.0)
    if lit:
        f.over(glass, "F5")
        f.over(box(-0.95, -1.0, 0.95, 2.0), "F6" if lit is True else "F5")
    else:
        f.over(glass, "N5")
    if bail_from is not None:
        top = L(0.0, -3.5)
        dx, dy = top[0] - bail_from[0], top[1] - bail_from[1]
        dn = max(math.hypot(dx, dy), 1e-6)
        start = (bail_from[0] + dx / dn * 1.6, bail_from[1] + dy / dn * 1.6)
        f.post(c.line(start, (top[0] - dx / dn * 1.0, top[1] - dy / dn * 1.0), 1.0), "N1")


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
    wv = max(0.0, wind - 7.0) * 0.45  # round 2 (B 11): a streaming cloak ripples, no ruler edge
    back = [T(-1.5, -16.5), T(-4.5, -13.0), T(-6.0 - wind * 0.3, -6.0 + lift * 0.1 + wv),
            T(-7.5 - wind * 0.7, 2.0 - lift * 0.15 - wv),
            T(-9.0 - wind - max(lift, 0) * 0.4, hem_y - 2 - max(lift, 0) * 0.8 + wv * 0.6)]
    hem = []
    n_pts = 5
    for i in range(n_pts + 1):
        t = i / n_pts
        x = (-9.0 - wind - max(lift, 0) * 0.4) * (1 - t) + (2.5 - wind * 0.15) * t
        yy = (hem_y - max(lift, 0) * 0.9 + 0.5) * (1 - t) + (hem_y - 0.5) * t
        dip = 1.6 if i % 2 == 1 else 0.0
        yy += dip + math.sin(flut + t * 5.0) * p.get("flut_amp", 0.8)
        hem.append(T(x, yy))
    front = [T(3.0, 4.0), T(2.5, -6.0), T(2.5, -14.0)]
    cloak_pts = back + hem + front
    cloak = c.poly(cloak_pts)
    f.add(cloak, CLOAK, rim="all", shadow=1)
    folds = c.line(T(-4.6, -5.0), hem[1], 1.0) | c.line(T(-2.0, 1.0), hem[3], 1.0)
    # round 2: the folds are laid on at the end over the cloak's visible
    # pixels only (as a part they put a line on both sides: a 3 px dark band)
    cloak_fold, cloak_i = folds & cloak, len(f.parts)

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
    bot = (gx - u[0] * (p["staff_len"] - s_top), gy - u[1] * (p["staff_len"] - s_top))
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
        f.add(c.capsule(hp, kn, 2.4, 2.0) | c.capsule(kn, ankle, 2.0, 1.6), STOCK if front else STOCK_FAR, rim=False)
        ba = math.degrees(math.atan2(ankle[1] - kn[1], ankle[0] - kn[0])) - 90.0
        ba = max(-60.0, min(60.0, ba)) if not p["tuck"] else ba
        if p.get("boot_ang") is not None:
            ba = p["boot_ang"]
        pts = [(-2.1, -4.0), (1.9, -4.0), (2.1, -0.5), (4.8, 1.0), (4.8, 3.0), (-2.4, 3.0)]
        bp = [pix.rot((ankle[0] + x, ankle[1] + y), ankle, ba * 0.5) for x, y in pts]
        bm = c.poly(bp)
        if fl <= 0 and not rot:
            bm &= c.Y < fy
        f.add(bm, BOOT if front else BOOT_FAR, shadow=0, rim=False)
        return kn, ankle

    kb, ab = leg(p["feet"][0], False)
    kf, af = leg(p["feet"][1], True)

    # ------------------------------------------------------------------ skirt
    sk = p["skirt"]
    kl, kr = (kb, kf) if kb[0] <= kf[0] else (kf, kb)
    hu = p["hem_up"]
    hem_l = (kl[0] - 3.0, kl[1] + 3.2 - hu * 0.4)
    hem_r = (kr[0] + 3.0 + sk, kr[1] + 3.2 - hu)
    skirt = c.poly([T(-4.2, -3.0), T(4.2, -3.0), T(5.2, 0.5), (kr[0] + 2.4, kr[1] - 0.5), hem_r,
                    ((hem_l[0] + hem_r[0]) / 2, (hem_l[1] + hem_r[1]) / 2 + 1.0), hem_l, T(-5.0, 0.5)])
    if p.get("hem_split"):
        # round 3 (A W2): on the run's passing frames the hem splits at the
        # front, so the near shin and boot show 3 to 4 px below it
        skirt &= ~(c.capsule(kf, af, 3.0) & (c.Y > kf[1] + 0.5))
    f.add(skirt, DRESS, shadow=1)
    # round 2 (B 7): one diagonal fold and a lit forward thigh, so the skirt
    # is cloth and not two slabs
    fold_end = ((hem_r[0] + kr[0]) / 2 - 1.0, hem_r[1] - 1.5)
    f.over(c.line(T(1.6, 1.5), fold_end, 1.0) & skirt, "A1")
    f.over(c.capsule(T(2.6, -1.6), T(3.6, 0.6), 0.8) & skirt, "A3")

    # ------------------------------------------------------------------ torso
    torso = c.capsule(T(0, -3.5), T(0.3, -13.0), 4.0, 3.6)
    f.add(torso, DRESS, shadow=1)
    # belt
    belt = c.capsule(T(-4.0, -4.0), T(4.0, -4.0), 1.0)
    f.add(belt, LEATHER, shadow=1, rim=False)
    # satchel on the back hip, strap across the chest
    strap = c.line(T(2.5, -13.5), T(-3.5, -3.5), 1.2)
    f.add(strap, LEATHER, shadow=0, rim=False, clean=False)
    bag_c = T(-4.8, -0.5)
    bag = c.poly([T(-7.6, -3.0), T(-2.2, -3.0), T(-2.0, 1.8), T(-3.0, 2.9), T(-6.8, 2.9), T(-7.8, 1.8)])
    f.add(bag, LEATHER, rim=False)
    flap = c.poly([T(-7.8, -3.2), T(-2.0, -3.2), T(-2.2, -0.8), T(-4.9, 0.4), T(-7.6, -0.8)])
    f.add(flap, LEATHER, shadow=1, rim=False)
    # round 3 (A W5): herb sprigs out of the satchel's top edge, in front of
    # the flap (L2 stalks, L3 top 2 px, their own L1 line on the cloak), and
    # a W3 lip along the flap
    sprigs = (c.line(T(-6.4, -3.0), T(-7.0, -6.6), 1.2) | c.line(T(-5.0, -3.0), T(-5.0, -7.4), 1.2)
              | c.line(T(-3.7, -3.0), T(-3.1, -6.2), 1.2))
    sprig_m = f.add(sprigs, HERB, shadow=0, rim=False, clean=False)
    f.over(flap & ~sprig_m & ~(np.roll(flap, 1, axis=0)), "W3")

    # ------------------------------------------------------------------ head
    # round 3 (A W3): a recoil tips the head less than the torso, so the
    # face stays a profile and never turns into a round disc
    hang = p.get("head_ang", lean) + rot

    def H_(x, y):
        return pix.rot((head[0] + x, head[1] + y), head, hang)
    face = c.ellipse(*H_(1.8, 0.8), 3.8, 4.1, rot=hang)
    face |= c.poly([H_(3.6, 0.2), H_(5.6, 1.6), H_(3.8, 2.6)])  # nose
    f.add(face, SKIN, rim=False, line=False, shadow=1)
    fr = [H_(-1.0, -4.0), H_(4.6, -3.8), H_(4.4, -2.4), H_(1.6, -2.4), H_(-0.4, -0.6)]
    f.add(c.poly(fr), HAIR, shadow=0, rim=False, clean=False, line=False)

    # ------------------------------------------------------------------ mantle and hood
    mantle = c.ellipse(*T(-0.6, -12.4), 6.2, 4.6, rot=ang_all)
    mantle |= c.poly([T(-6.2, -12.0), T(5.2, -12.0), T(4.0, -8.0), T(-6.6, -7.2)])
    f.add(mantle, CLOAK, shadow=1)
    # hood: a rounded cowl whose soft peak flops backwards (trails with wind)
    # round 3 (A W3, hurt): the tip never shortens below its rest length, so
    # a forward wind (recoils) keeps the curl; hood_* let a loop drive the
    # hood apart from the cloak (idle keeps it still, the fall flaps it)
    tw = max(0.0, min(p.get("hood_wind", wind), 5.0))
    tl = p.get("hood_lift", lift)
    hf = p.get("hood_flut", flut)
    peak = [H_(-1.0, -4.0), H_(-4.5 - tw * 0.3, -4.3 + tw * 0.05 - tl * 0.1),
            H_(-8.0 - tw * 0.7, -3.3 + tw * 0.05 - tl * 0.25),
            H_(-11.0 - tw * 1.0, -1.2 + math.sin(hf) * 0.6 - tl * 0.45)]
    hood = c.ellipse(*H_(-0.9, -0.7), 5.4, 5.9, rot=hang)
    # round 2 (A 11): the tip curls down at the end and stays 2 px thick, so
    # the curl survives at 1x and 50% (the Mould Caster's hood is a plain
    # triangle)
    # round 3: the tip reaches 2 px further back than round 2, so the hood's
    # point stands clear of the cloak's back edge in solid silhouette
    curl = H_(-12.0 - tw * 1.0, 1.3 + math.sin(hf) * 0.6 - tl * 0.45)
    hood |= c.chain(peak + [curl], [3.0, 2.8, 2.1, 1.6, 1.3])
    # round 3 (A W4): the curl no longer closes on an Ink pocket; the
    # pinched gap between the tip and the cowl is filled with cloth
    from scipy import ndimage as ndi
    hood |= ndi.binary_closing(np.pad(hood, 3), structure=np.ones((3, 3)), iterations=2)[3:-3, 3:-3]
    opening = c.ellipse(*H_(3.2, 1.3), 4.0, 4.6, rot=hang)
    f.add(hood & ~opening, CLOAK, rim="all")
    inner = c.ellipse(*H_(2.4, 1.0), 4.1, 4.9, rot=hang) & ~opening & hood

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
        lit = sm & c.capsule((bot[0] - n[0] * 0.9, bot[1] - n[1] * 0.9), (top[0] - n[0] * 0.9, top[1] - n[1] * 0.9), 0.5)
        # round 3 (B 5, A W10): the lit side is no longer one W4 run: W4
        # segments with W3 mid-tone between them (the grain), and a W5
        # glint in every second W4 segment; the shadow side stays W2
        tpar = (c.X - bot[0]) * u[0] + (c.Y - bot[1]) * u[1]
        seg = np.floor(tpar / 4.0).astype(int)
        f.over(lit & (seg % 2 == 1), "W3")
        f.over(lit & (seg % 2 == 0), "W4")
        f.over(lit & (seg % 4 == 0) & (np.abs(tpar - (seg * 4.0 + 1.0)) < 1.0), "W5")
        # round 3 (A W6): the herb charm under the crook is gone (it was the
        # stray Lichen pixel at the hook); the herbs live in the satchel
        return k3

    def draw_lantern(hook):
        sw = p["swing"]
        d = (math.sin(math.radians(sw)), math.cos(math.radians(sw)))
        lc = (hook[0] + d[0] * LANTERN_DROP + p["lantern_dx"], hook[1] + d[1] * LANTERN_DROP + p.get("lantern_dy", 0.0))
        if p.get("lantern_at"):
            # fallen: the lantern lies on its side on the floor
            lc, sw = p["lantern_at"], -90.0
        lantern_parts(f, c, lc, sw, p["lantern_lit"], bail_from=None if p.get("lantern_at") else hook)
        return lc

    if p.get("no_staff"):
        # bare hands for another weapon drawn later (weapons_inhand)
        hook = lc = front_hand
        arm(sh_front, front_hand, ef, SLEEVE, True)
    elif p.get("staff_free"):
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
                    f.px(sx + dx, sy + dy, "A3" if (dx or dy) else "W6", post=True)
    if effects:
        for m, key in effects(c, dict(lantern=lc, top=top, bot=bot, hook=hook, dy=p.get("dy", 0.0))):
            f.post(m, key)

    later = c.empty()
    for m_, _, _ in f.parts[cloak_i:]:
        later |= m_
    # round 3 (A W1): the fold overlay is clipped to the floor line too; it
    # was the one layer written straight into the overlays, so its hem
    # ends ran onto row 79 and cut the Ink outline
    if floor is not None:
        cloak_fold &= c.Y < floor
    f.overlays.insert(0, (cloak_fold & ~later, "L1"))
    img = f.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.45, flash=flash, keep_flash=())
    if not flash:
        img = rim_pass(img, hip[1] + 2, hip[1] + 1, neck[1] + 9)
    img = no_trio(img)
    if p["shift_upper"]:
        img = shift_upper(img, *p["shift_upper"])
    return img


def draw_ball(theta, centre=(63.0, 68.0), r=11.0, crook_dir=180.0, swing=-20.0, flutter=0.0, show_face=False):
    """Roll frames 2 to 5 (bible 5.5: a tight ball): the cloak wrapped round
    a tucked body, hood at angle theta (0 = right, 90 = down, clockwise as
    she rolls forward), boots and skirt opposite, the staff held level
    with the ball (crook_dir) and the lantern swinging at the crook."""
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
    # round 2 (A 6, B 10): the staff turns with the ball, 45 degrees a frame,
    # crook always in the upper half (crook_dir 180, 225, 270, 315), short
    # in the hands so it reads as held, not as a skewer
    a = math.radians(crook_dir)
    u = (math.cos(a), math.sin(a))
    sc = (cx, cy - 1.0)
    top = (sc[0] + u[0] * 19.0, sc[1] + u[1] * 19.0)
    bot = (sc[0] - u[0] * 12.0, sc[1] - u[1] * 12.0)
    sm = c.capsule(bot, top, 1.05, 1.25)
    f.add(sm, OAK_FLAT, shadow=0, rim=False)
    n = (-u[1], u[0]) if u[0] >= -0.2 else (u[1], -u[0])
    if n[1] < -1e-6:
        n = (-n[0], -n[1])
    # the crook curls over and down (towards the floor side of the staff)
    k1 = (top[0] + u[0] * 1.8 - n[0] * 1.2, top[1] + u[1] * 1.8 - n[1] * 1.2)
    k2 = (top[0] + u[0] * 1.6 + n[0] * 1.2, top[1] + u[1] * 1.6 + n[1] * 1.2)
    k3 = (top[0] + u[0] * 0.2 + n[0] * 4.2, top[1] + u[1] * 0.2 + n[1] * 4.2)
    f.add(c.chain([top, k1, k2, k3], [1.3, 1.25, 1.15, 1.0]), OAK, shadow=0)
    # hands on the staff
    for dd in (-2.0, 5.0):
        f.add(c.ellipse(sc[0] + u[0] * dd, sc[1] + u[1] * dd, 1.7, 1.6), SKIN, shadow=0, rim=False, clean=False)
    # lantern
    sw = swing
    d = (math.sin(math.radians(sw)), math.cos(math.radians(sw)))
    hook = (k3[0], k3[1] - 0.6) if u[1] > -0.9 else (k3[0], k3[1])
    lc = (hook[0] + d[0] * LANTERN_DROP, hook[1] + d[1] * LANTERN_DROP)
    lantern_parts(f, c, lc, sw, True, bail_from=hook)
    img = f.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.45)
    return no_trio(img)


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
    # round 2 (A 13): the flame gutters Spark, then Gold, then out to Ash
    lantern_parts(f, c, lc, -90.0, lit)
    return f.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.45)
