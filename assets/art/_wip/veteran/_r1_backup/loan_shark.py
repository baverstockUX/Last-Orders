"""Loan Shark (loan_shark; Act 3 normal, 56 px; veteran pool).

A dapper lender with a shark's head: a casino-green pinstripe suit (Moss
ramp, gilt buttons, a card-red tie on a bone shirt), bone spats over Ink
shoes, a blue-grey shark head jutting forward on a hunched neck (pale
underjaw, three gill slits, a grin of Candle teeth, a small Ember eye) and a
tall dorsal fin rising through the back of his jacket (the dominant trait:
the fin and the wedge snout, Act 3 triangles). A heavy ledger is clamped
under the rear arm; the front hand carries a hooked steel chain.
Act 3 enemy: Velvet V6 rim, 1 px.
Tell (Ledger Jab and Repo Hook share it): he rears back and swings the hook
up beside his head on a short chain; frame 4 glints on the hook at
params.glint (16, -58). Attack: the hook whips forward at chest height
(the runtime draws the long repo chain line itself), then he recovers.
Death: he stiffens, sags to his knees, topples face first; the ledger falls
open and the hook lies beside him.
"""
import math

import numpy as np

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (128, 80), "anchor": [64, 79], "tier": "normal", "ramp": "V", "prefix": "enemy_loan-shark",
        "ground": True}

SUIT = pix.Mat(["L1", "L2", "L3"], line="N2", light=0.22, shadow=0.3, hl=False)
SKIN = pix.Mat(["C2", "C3", "C4", "C5"], line="C1", light=0.4, shadow=0.15)
BELLY = pix.Mat(["N6", "N7", "N8"], line="N5", light=0.4, shadow=0.3, hl=False, side=False)
SHIRT = pix.Mat(["N6", "N7", "N8"], line="N5", light=0.4, shadow=0.2, hl=False, side=False)
TIE = pix.Mat(["F1", "F2", "F4"], line="F1", light=0.3, shadow=0.3, hl=False, side=False)
SHOE = pix.Mat(["N1", "N2", "N3"], line="N1", light=0.3, shadow=0.2, hl=False, side=False)
SPAT = pix.Mat(["N5", "N6", "N7"], line="N4", light=0.4, shadow=0.2, hl=False, side=False)
STEEL = pix.Mat(["N4", "N5", "N6", "N8"], line="N2", light=0.45, shadow=0.15, side=False)
LEATHER = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.3, shadow=0.25, side=False)
PAGE = pix.Mat(["N6", "N7", "N8"], line="N4", light=0.4, shadow=0.1, hl=False, side=False)
RIM = "V6"
HIP = (62, 53)


def hook_shape(f, c, top, ang, size=1.0):
    """A J hook hanging from `top` along angle ang (deg, 90 = straight down):
    a shank, then a curl back up ending in a barbed point. Returns the point
    of the curl (where the glint goes)."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux

    def q(s, t):
        return (top[0] + ux * s * size + vx * t * size, top[1] + uy * s * size + vy * t * size)
    shank = c.capsule(q(0, 0), q(7, 0), 1.3)
    curl = c.ellipse(*q(9.5, 2.6), 3.6 * size, 3.6 * size) & ~c.ellipse(*q(9.0, 2.6), 1.9 * size, 1.9 * size)
    curl &= ~c.poly([q(0, 1.5), q(9, 1.5), q(9, 8), q(0, 8)])
    barb = c.poly([q(5.5, 5.4), q(9, 6.4), q(6.0, 7.6)])
    eye = c.ellipse(*q(-1.2, 0), 1.8, 1.8)
    f.add(shank | curl | barb | eye, STEEL, shadow=0, clean=False, rim=False)
    return q(5.5, 6.2)


def chain(f, c, p0, p1, n=None):
    """Steel links (2 x 2 with Ink gaps) from p0 to p1."""
    L = math.hypot(p1[0] - p0[0], p1[1] - p0[1])
    n = n or max(2, int(L / 3.0))
    for k in range(n + 1):
        x, y = pix.lerp(p0, p1, k / n)
        m = c.rect(round(x) - 1, round(y) - 1, round(x) + 1, round(y) + 1)
        f.over(m, "N6" if k % 2 == 0 else "N5")


def ledger(f, c, ctr, ang, open_=False):
    if open_:
        cx, cy = ctr
        f.add(c.poly([(cx - 9, cy - 1), (cx - 1, cy - 3), (cx, cy - 2), (cx + 1, cy - 3), (cx + 9, cy - 1), (cx + 9, cy + 1),
                      (cx - 9, cy + 1)]), PAGE, shadow=0)
        f.add(c.rect(cx - 10, cy + 1, cx + 10, cy + 3), LEATHER, shadow=0)
        f.over(c.rect(cx - 7, cy - 1, cx - 3, cy), "N5")
        f.over(c.rect(cx + 3, cy - 1, cx + 7, cy), "N5")
        return
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
    cx, cy = ctr

    def q(s, t):
        return (cx + ux * s + vx * t, cy + uy * s + vy * t)
    f.add(c.poly([q(-8, -5.5), q(8, -5.5), q(8, 5.5), q(-8, 5.5)]), LEATHER, shadow=0)
    f.add(c.poly([q(-6.5, 3.4), q(8.6, 3.4), q(8.6, 5.0), q(-6.5, 5.0)]), PAGE, shadow=0, rim=False)
    f.over(c.ellipse(*q(-7, -4.5), 1.0, 1.0), "W5")


def front_arm(f, c, p, B):
    """The front arm with the hook on its chain; returns the hook point."""
    sh_f = B(71, 37)
    hf = p.get("hand_f", B(80, 52))
    ef = ik(sh_f, hf, 10, 10, bend=p.get("bend_f", -1))
    hook_top = p.get("hook_top", (hf[0] + 1, hf[1] + 9))
    chain(f, c, (hf[0] + 1, hf[1] + 2), hook_top)
    tip = hook_shape(f, c, hook_top, p.get("hook_ang", 90))
    f.add(c.capsule(sh_f, ef, 3.8, 3.3) | c.capsule(ef, hf, 3.3, 2.9), SUIT)
    cuff = c.capsule(pix.lerp(ef, hf, 0.78), hf, 2.9)
    f.add(cuff, SHIRT, shadow=0, rim=False)
    f.add(c.ellipse(hf[0], hf[1], 2.8, 2.6), SKIN, shadow=0)
    return tip


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(128, 80)
    c = f.c
    bx, by = p.get("bx", 0), p.get("by", 0)
    lean = p.get("lean", 6)
    hip = (HIP[0] + bx, HIP[1] + by)

    def B(x, y):
        return pix.rot((x + bx, y + by), hip, lean)

    # rear arm with the ledger clamped under it
    sh_b = B(56, 38)
    hb = p.get("hand_b", B(54, 54))
    eb = ik(sh_b, hb, 10, 10, bend=p.get("bend_b", 1))
    if p.get("ledger_b", True):
        ledger(f, c, p.get("ledger_at", B(50, 50)), lean + p.get("ledger_ang", 8))
    f.add(c.capsule(sh_b, eb, 3.6, 3.2) | c.capsule(eb, hb, 3.2, 2.8), SUIT)
    f.add(c.ellipse(hb[0], hb[1], 2.6, 2.4), SKIN, shadow=0)
    # legs (rear, front): trousers, bone spats, Ink shoes
    feet = p.get("feet", ((56, 0), (70, 0)))
    for i, (fx, lift) in enumerate(feet):
        h = (hip[0] + (-3 if i == 0 else 3), hip[1])
        foot = (fx + bx * 0.4, 74.5 - lift)
        knee = p.get("knees", (None, None))[i] or ik(h, foot, 11.5, 11.5, bend=-1)
        f.add(c.capsule(h, knee, 3.8, 3.3) | c.capsule(knee, foot, 3.3, 2.8), SUIT, rim=False)
        f.add(c.ellipse(foot[0] + 0.5, foot[1] + 0.5, 3.0, 2.0), SPAT, shadow=0, rim=False)
        f.add(c.poly([(foot[0] - 3, foot[1] + 1.5), (foot[0] + 6, foot[1] + 1.8), (foot[0] + 6, foot[1] + 3.6),
                      (foot[0] - 3, foot[1] + 3.6)]), SHOE, shadow=0, rim=False)
    # dorsal fin through the jacket's back seam (behind the torso)
    fin_h = p.get("fin", 1.0)
    fin = c.poly([B(52, 40), B(50 - 3 * fin_h, 24 + 4 * (1 - fin_h)), B(54, 26 + 2 * (1 - fin_h)), B(62, 38)])
    f.add(fin, SKIN)
    # jacket: broad padded shoulders, nipped waist, flared skirt with a vent
    jacket = c.poly([B(50, 37), B(58, 33), B(72, 34), B(76, 38), B(72, 48), B(74, 57), B(64, 59), B(60, 56), B(56, 59),
                     B(51, 57), B(53, 48)])
    f.add(jacket, SUIT)
    # shirt front, red tie, lapels, gilt buttons, pocket square
    f.add(c.poly([B(62, 34), B(70, 34), B(66, 50)]), SHIRT, shadow=0)
    f.add(c.poly([B(65, 35), B(67.5, 35), B(68, 46), B(66.5, 49), B(65, 46)]), TIE, shadow=0)
    f.add(c.poly([B(60, 34), B(63, 34), B(66, 50), B(61, 42)]), SUIT, shadow=0)
    for y in (52, 56):
        f.over(c.ellipse(*B(69, y), 1.0, 1.0), "F5")
    if p.get("arm_back"):
        tip = front_arm(f, c, p, B)
    # head: shark wedge jutting forward, pale underjaw, gills, grin, eye
    hx, hy = B(*p.get("head", (73, 32)))
    ha = lean + p.get("tilt", 0)

    def H(x, y):
        return pix.rot((hx + x, hy + y), (hx, hy), ha)
    jaw = p.get("jaw", 0.0)
    skull = c.poly([H(-9, -1), H(-6, -8), H(2, -10), H(10, -7), H(17, -3), H(20, 0), H(17, 2), H(4, 3), H(-8, 4)])
    f.add(skull, SKIN)
    under = c.poly([H(-7, 3), H(4, 2.5), H(16, 2 + jaw), H(13, 5 + jaw), H(4, 8 + jaw * 0.5), H(-4, 8), H(-8, 6)])
    f.add(under, BELLY)
    mouth = c.poly([H(1, 2), H(15, 1.2), H(14, 2.4 + jaw), H(2, 4.4 + jaw * 0.6)])
    f.over(mouth & (skull | under), "N1")
    teeth = c.empty()
    for k in range(4):
        tx = 3 + k * 3
        teeth |= c.poly([H(tx - 0.2, 1.9), H(tx + 2.2, 1.7), H(tx + 1, 3.6)])
    f.over(teeth & mouth, "N8")
    if jaw > 0.8:
        low = c.empty()
        for k in range(3):
            tx = 4 + k * 3
            low |= c.poly([H(tx, 4.6 + jaw * 0.6), H(tx + 2, 4.2 + jaw * 0.5), H(tx + 1, 2.9 + jaw * 0.5)])
        f.over(low & mouth, "N7")
    for k in range(3):
        f.over(c.line(H(-6 + k * 2.2, 0), H(-7 + k * 2.2, 4), 1.0) & (skull | under), "C2")
    ex, ey = [int(round(v)) for v in H(8, -4)]
    f.over(c.rect(ex - 1, ey - 1, ex + 2, ey), "C1")
    for dx_ in (0, 1):
        f.px(ex + dx_, ey, "N1" if p.get("dead") else "F3")
    # collar (bone) between head and jacket
    f.add(c.poly([B(62, 34), B(70, 33), B(71, 36), B(63, 37)]), SHIRT, shadow=0)
    if not p.get("arm_back"):
        tip = front_arm(f, c, p, B)
    for (kind, x, y, a) in p.get("props", ()):
        if kind == "ledger":
            ledger(f, c, (x, y), a, open_=True)
        elif kind == "hook":
            hook_shape(f, c, (x, y), a)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "N6")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), "N8")
    if glint_on:
        g = p.get("glint_at", (int(tip[0]), int(tip[1])))
        glint(f, g[0], g[1], size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.7, rim_side=0.55)


def frames():
    out = {}
    idle = []
    for k in range(4):
        t = k * math.pi / 2
        br = round(0.5 - 0.5 * math.cos(t))
        sw = math.sin(t)
        idle.append(draw(dict(by=br, hand_f=(80, 52 + br), hook_top=(81 + sw * 1.5, 61 + br), hook_ang=90 - sw * 12,
                              jaw=0.4 + 0.4 * (1 - math.cos(t)), hand_b=(55, 54 + br))))
    out["idle"] = idle
    # move: a quick swaggering walk (passing poses), the hook swinging
    cyc = [
        dict(by=0, feet=((52, 0), (74, 0)), sw=1.0),
        dict(by=-1, feet=((58, 3), (70, 0)), sw=0.5),
        dict(by=-1, feet=((66, 4), (64, 0)), sw=-0.4),
        dict(by=0, feet=((74, 0), (52, 0)), sw=-1.0),
        dict(by=-1, feet=((70, 0), (58, 3)), sw=-0.5),
        dict(by=-1, feet=((64, 0), (66, 4)), sw=0.4),
    ]
    mv = []
    for q in cyc:
        sw = q.pop("sw")
        mv.append(draw(dict(lean=8, hand_f=(80 + sw * 3, 52 + q["by"]), hook_top=(80 + sw * 2, 61 + q["by"]),
                            hook_ang=90 + sw * 18, hand_b=(55 - sw * 2, 54 + q["by"]), jaw=0.4, **q)))
    out["move"] = mv
    # windup: rears back, the hook swung up beside the head
    w0 = dict(by=1, lean=0, hand_f=(76, 46), hook_top=(84, 50), hook_ang=40, jaw=1.0, feet=((54, 0), (72, 0)))
    w1 = dict(by=0, lean=-6, arm_back=True, hand_f=(60, 20), bend_f=1, hook_top=(70, 15), hook_ang=10, jaw=1.6, feet=((54, 0), (72, 0)))
    w2 = dict(by=0, lean=-8, arm_back=True, hand_f=(57, 17), bend_f=1, hook_top=(72, 14), hook_ang=30, jaw=2.0, feet=((54, 0), (72, 0)),
              glint_at=(80, 20))  # 1 row above params.glint: the build grounds the strips 1 px down
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: the hook whips over and forward at chest height, smear, recover
    a0 = dict(bx=2, lean=8, arm_back=True, hand_f=(76, 22), bend_f=1, hook_top=(86, 16), hook_ang=-30, jaw=2.0, feet=((52, 0), (76, 0)))
    a1 = dict(bx=5, lean=16, hand_f=(94, 48), hook_top=(106, 49), hook_ang=0, jaw=2.2, feet=((52, 0), (80, 0)))
    a2 = dict(bx=5, lean=14, hand_f=(92, 50), hook_top=(104, 52), hook_ang=20, jaw=1.4, feet=((52, 0), (80, 0)))
    a3 = dict(bx=2, lean=9, hand_f=(84, 52), hook_top=(88, 61), hook_ang=80, jaw=0.8, feet=((54, 0), (74, 0)))
    out["attack"] = [draw(a0), draw(a1, sm=((76, 44), 30, 23, 300, 30)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(bx=-3, lean=-8, hand_f=(76, 48), hook_top=(80, 57), hook_ang=110, jaw=2.0, tilt=-8)),
                   draw(dict(bx=-2, lean=-2, hand_f=(78, 50), hook_top=(80, 59), hook_ang=100, jaw=1.2, tilt=-4))]
    out["death"] = death()
    return out


def death():
    d = []
    d.append(draw(dict(bx=-3, lean=-10, hand_f=(74, 46), hook_top=(76, 55), hook_ang=120, jaw=2.4, tilt=-12)))
    d.append(draw(dict(bx=-2, by=4, lean=2, hand_f=(78, 58), hook_top=(80, 67), hook_ang=90, jaw=2.0, tilt=6,
                       knees=((54, 70), (70, 70)), feet=((50, 0), (66, 0)), fin=0.9)))
    d.append(draw(dict(bx=-1, by=10, lean=16, hand_f=(84, 70), hook_top=(88, 75), hook_ang=10, jaw=1.6, tilt=10,
                       knees=((56, 75), (68, 75)), feet=((46, 0), (60, 0)), ledger_at=(52, 64), fin=0.8)))
    for k in range(4):
        d.append(lying(k))
    return d


def lying(k):
    """Face down, the fin still up; the ledger open on the floor and the
    hook beside his hand. The last frames settle (the fin sags a step)."""
    f = pix.Frame(128, 80)
    c = f.c
    sink = min(k, 2) * 0.5
    ledger(f, c, (42, 76), 0, open_=True)
    # legs trailing back
    f.add(c.capsule((50, 74), (30, 76), 3.4, 3.0) | c.capsule((50, 72), (34, 72.5), 3.2, 2.8), SUIT, rim=False)
    f.add(c.ellipse(28, 76, 3, 2), SPAT, shadow=0)
    f.add(c.ellipse(32, 72.5, 3, 2), SPAT, shadow=0)
    # fin, then the body lying along the floor
    fin_h = [1.0, 0.85, 0.7, 0.7][k]
    f.add(c.poly([(56, 68 + sink), (58, 55 + (1 - fin_h) * 8), (63, 58 + (1 - fin_h) * 6), (68, 67 + sink)]), SKIN)
    body = c.poly([(46, 70 + sink), (56, 66 + sink), (72, 66 + sink), (80, 69 + sink), (80, 77), (46, 77)])
    f.add(body, SUIT)
    # head on the floor, snout forward, jaw slack
    hx, hy = 88, 70 + sink
    f.add(c.poly([(hx - 9, hy - 1), (hx - 6, hy - 7), (hx + 2, hy - 9), (hx + 10, hy - 6), (hx + 17, hy - 2), (hx + 20, hy + 1),
                  (hx + 17, hy + 2), (hx - 8, hy + 3)]), SKIN)
    f.add(c.poly([(hx - 7, hy + 3), (hx + 16, hy + 2), (hx + 12, hy + 6), (hx - 5, hy + 7)]), BELLY)
    f.over(c.poly([(hx + 1, hy + 2), (hx + 15, hy + 1.5), (hx + 14, hy + 3.5), (hx + 2, hy + 4.5)]), "N1")
    for k in range(4):
        f.over(c.poly([(hx + 3 + k * 3, hy + 2), (hx + 5 + k * 3, hy + 2), (hx + 4 + k * 3, hy + 3.6)]), "N8")
    for k in range(3):
        f.over(c.line((hx - 6 + k * 2.2, hy - 1), (hx - 7 + k * 2.2, hy + 3), 1.0), "C2")
    f.over(c.rect(hx + 7, hy - 4, hx + 10, hy - 3), "N1")
    # arm flung forward, the hook a little ahead of it
    f.add(c.capsule((76, 73), (100, 76), 3.2, 2.8), SUIT)
    f.add(c.ellipse(102, 76, 2.6, 2.2), SKIN, shadow=0)
    hook_shape(f, c, (106 + min(k, 1) * 2, 72), 10)
    return f.render(rim_key=RIM, rim_top=0.9, rim_side=0.6)
