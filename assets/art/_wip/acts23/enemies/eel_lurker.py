"""Eel Lurker (Act 2 normal; art bible 3: S-curve rising from water).

A cistern eel: dark Drowned Teal back with a pale Frost belly, a ragged fin
crest, a long head with an underbite of needle teeth (Bone), a 2 px Ember
eye and a bioluminescent lure on a stalk (T6 bulb with an Ice core, the act's
glint). The base of the body is cut flat at the water line with ripples.
In play it is hidden while it moves and winds up (ripples only), so idle is
the exposed pose (head about 40 px above the water), attack is the 160 px
lunge (cell 96 x 176 so the lunge fits; the bible's 128 x 48 was for the
head above water only, recorded as a deviation), hurt recoils, death sinks.

Round 3 (critics A and B, round 1): six distinct move frames (the crest
travels and the body slides through the water), a 3 x 3 tell glint on the
lure, and one-pixel ripple rings at the waterline on the held windup frames
(the GDD's "ripples mark an emerge point"). The idle exposure stays at about
62 px: lowered to the bible's 24 to 32 px the S-curve (section 3's dominant
trait) collapses into a stump (comparison in the round 2 evidence), so an
amendment to 5.1 is proposed instead.
"""
import math

import pix
from enemies.rig import tube, glint

SPEC = {"cell": (96, 176), "anchor": [48, 175], "tier": "normal", "ramp": "T", "prefix": "enemy_eel-lurker"}
W, H = 96, 176
BASE_Y = 174
BACK = pix.Mat(["T1", "T2", "T3", "T4"], line="T1", light=0.34, shadow=0.28)
HEAD = pix.Mat(["T2", "T3", "T4", "T5"], line="T1", light=0.4, shadow=0.25)
BELLY = pix.Mat(["C3", "C4", "C5", "C6"], line="C3", light=0.3, shadow=0.25, side=False)
FIN = pix.Mat(["T2", "T3", "T4", "T5"], line="T2", light=0.4, shadow=0.0, side=False)
RIM = "T6"


def draw(spine, r0=7.0, r1=4.5, jaw=0.2, flash=False, glint_on=False, ripple=1, lure=0, curl=0.0, belly_up=False, rings=()):
    f = pix.Frame(W, H)
    c = f.c
    clip = c.Y < BASE_Y + 1
    body, curve = tube(c, spine, r0, r1)
    body &= clip
    # fin crest along the back (left normal side), ragged spikes
    fin = c.empty()
    n = len(curve)
    for i in range(3, n - 6, 3):
        x, y = curve[i]
        j0, j1 = max(i - 1, 0), min(i + 1, n - 1)
        tx, ty = curve[j1][0] - curve[j0][0], curve[j1][1] - curve[j0][1]
        L = math.hypot(tx, ty) or 1
        nx, ny = ty / L, -tx / L  # right normal points to the back for an upward spine
        t = i / max(n - 1, 1)
        r = r0 + (r1 - r0) * t
        h = 2.6 + 1.4 * ((i // 3) % 2)
        fin |= c.capsule((x + nx * (r - 1), y + ny * (r - 1)), (x + nx * (r + h) + tx / L * 1.5, y + ny * (r + h) + ty / L * 1.5), 1.4, 0.7)
    fin &= clip & ~body
    f.add(fin, FIN, shadow=0, line=False)
    f.add(body, BACK)
    belly, _ = tube(c, spine, r0, r1, offset=0.55 if not belly_up else -0.55, scale=0.55)
    f.add(belly & body, BELLY, shadow=1, line=False, rim=False)
    # head along the last tangent
    hx, hy = curve[-1]
    px_, py_ = curve[max(n - 5, 0)]
    ang = math.degrees(math.atan2(hy - py_, hx - px_))
    head = c.ellipse(hx + math.cos(math.radians(ang)) * 5, hy + math.sin(math.radians(ang)) * 5, 11, 6.6, rot=ang)
    snout = c.ellipse(hx + math.cos(math.radians(ang)) * 13, hy + math.sin(math.radians(ang)) * 13, 6.5, 4.2, rot=ang)
    # lower jaw hinged at the back of the head, opens downward
    ja = ang + 18 + 34 * jaw
    jx, jy = hx + math.cos(math.radians(ang + 70)) * 3, hy + math.sin(math.radians(ang + 70)) * 3
    jaw_m = c.capsule((jx, jy), (jx + math.cos(math.radians(ja)) * 18, jy + math.sin(math.radians(ja)) * 18), 3.8, 2.2)
    f.add(jaw_m & clip, BELLY, shadow=0)
    f.add((head | snout) & clip, HEAD)
    # mouth gap and teeth
    if jaw > 0.25:
        gap = c.poly([(jx + 1, jy - 1), (hx + math.cos(math.radians(ang)) * 16, hy + math.sin(math.radians(ang)) * 16 + 1),
                      (jx + math.cos(math.radians(ja)) * 14, jy + math.sin(math.radians(ja)) * 14)])
        f.over(gap & ~head & ~snout, "T1")
        for k in range(3):
            t = 0.35 + 0.22 * k
            tx_ = jx + math.cos(math.radians(ja)) * 14 * t
            ty_ = jy + math.sin(math.radians(ja)) * 14 * t
            f.px(int(tx_), int(ty_) - 1, "N7")
            ux = hx + math.cos(math.radians(ang)) * (6 + 9 * t)
            uy = hy + math.sin(math.radians(ang)) * (6 + 9 * t) + 3
            f.px(int(ux), int(uy), "N7")
    # eye: 2 px Ember
    ex = hx + math.cos(math.radians(ang)) * 6 + math.cos(math.radians(ang - 90)) * 1.5
    ey = hy + math.sin(math.radians(ang)) * 6 + math.sin(math.radians(ang - 90)) * 1.5
    f.px(int(ex), int(ey), "F3")
    f.px(int(ex) + 1, int(ey), "F3")
    # lure stalk from the brow with a glowing bulb
    sx = hx + math.cos(math.radians(ang)) * 4 + math.cos(math.radians(ang - 90)) * 4
    sy = hy + math.sin(math.radians(ang)) * 4 + math.sin(math.radians(ang - 90)) * 4
    lx = sx + math.cos(math.radians(ang - 60 + lure * 10)) * 9
    ly = sy + math.sin(math.radians(ang - 60 + lure * 10)) * 9
    stalk = c.capsule((sx, sy), (lx, ly), 0.7)
    f.over(stalk & ~head & ~snout, "T3")
    bulb = c.ellipse(lx, ly, 2.0, 2.0)
    f.post(bulb, "T6")
    f.px(int(lx), int(ly), "C6", post=True)
    # ripples at the water line
    if ripple:
        bx = curve[0][0]
        for side in (-1, 1):
            for k in range(ripple):
                x0 = bx + side * (r0 + 3 + k * 7)
                f.post(c.rect(x0 - 2, BASE_Y - k, x0 + 3, BASE_Y + 1 - k), "T5" if k == 0 else "T4")
    # emerge tell: one-pixel ripple rings spreading on the surface
    for r in rings:
        bx = curve[0][0]
        ring = c.ellipse(bx, BASE_Y, r, max(r * 0.22, 1.2)) & ~c.ellipse(bx, BASE_Y, r - 1, max(r * 0.22 - 1, 0.4))
        ring &= (c.Y >= BASE_Y - 3) & (c.Y < BASE_Y + 1) & ~body
        f.post(ring, "T6" if r < 20 else "C6")
    if glint_on:
        glint(f, int(lx), int(ly) - 4, size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.5, rim_side=0.3)


def spine_up(height, sway=0.0, lean=0.0):
    """S-curve from the water line to the head, `height` px tall."""
    b = BASE_Y + 2
    h = height
    return [(46 + sway * 0.3, b), (42 - sway, b - h * 0.28), (52 + sway, b - h * 0.55), (46 - sway * 0.5 + lean * 0.5, b - h * 0.82),
            (49 + lean, b - h + 3), (56 + lean, b - h - 1)]


def frames():
    out = {}
    out["idle"] = [draw(spine_up(46, s), jaw=j, lure=l) for s, j, l in ((0, 0.2, 0), (1, 0.35, 1), (2, 0.45, 2), (1, 0.3, 1))]
    # move: only the crest and the top of the head cut the surface (hidden
    # in play); the body slides forward through the cycle and the crest's
    # wave travels back along it, so all six frames differ
    mv = []
    for k in range(6):
        ph = k / 6 * 2 * math.pi
        x0 = -3 + k * 1.2
        sp = [(30 + x0, BASE_Y + 6), (40 + x0 + 2 * math.sin(ph), BASE_Y - 3 + math.cos(ph)),
              (52 + x0, BASE_Y - 6 + 1.5 * math.sin(ph + 1.2)), (62 + x0, BASE_Y - 7 + math.sin(ph + 2.4))]
        mv.append(draw(sp, r0=6, r1=4.5, jaw=0.0, ripple=1 + (k % 2), lure=k % 3))
    out["move"] = mv
    # windup: coiled low, head drawn back (hidden in play; ripples mark it)
    w = spine_up(30, -1, -6)
    out["windup"] = [draw(w, jaw=0.3, flash=True), draw(spine_up(26, -2, -8), jaw=0.4, flash=True),
                     draw(spine_up(24, -2, -9), jaw=0.6, rings=(14, 22)),
                     draw(spine_up(24, -2, -9), jaw=0.7, glint_on=True, rings=(17, 26, 34))]
    out["attack"] = [draw(spine_up(150, 0, 4), r0=7.5, jaw=1.0, ripple=3), draw(spine_up(156, 1, 6), r0=7.5, jaw=0.3, ripple=3),
                     draw(spine_up(96, 2, 3), jaw=0.5, ripple=2), draw(spine_up(56, 1, 1), jaw=0.3, ripple=2)]
    out["hurt"] = [draw(spine_up(42, -3, -8), jaw=0.8), draw(spine_up(44, -1, -4), jaw=0.5)]
    d = []
    for k, (h, lean) in enumerate(((44, -6), (38, -10), (30, -12), (22, -14), (14, -16))):
        d.append(draw(spine_up(h, -2, lean), jaw=0.9 - k * 0.1, ripple=2))
    # belly-up at the surface, then still
    for k in range(2):
        sp = [(28, BASE_Y + 1), (44, BASE_Y - 2), (58, BASE_Y - 3), (70, BASE_Y - 1)]
        d.append(draw(sp, r0=5.5, r1=4, jaw=0.5, ripple=1 if k == 0 else 0, belly_up=True))
    out["death"] = d
    return out
