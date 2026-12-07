"""Bilge Crab (Act 2 normal, Veteran Nights; about 30 px high, 66 px span).

A crab grown huge in the cistern's bilge water: a domed, armoured
carapace on the Drowned Teal ramp (T2 shadow, T3 mid, T4 light, T5 high,
T6 rim) with a darker rim plate along its front edge, crusted with
bone-white barnacles and trailing bilge weed, six jointed walking legs a
step darker with knuckled joints, Ember red eyes on stalks (every frame),
and one oversized crushing claw (the dominant trait; the far claw is
small). Armoured and squat: the widest, lowest body in Act 2 next to the
upright Thrall and the floating Wisp.

Round 2 (critic-a12-r1-A/B): shell off the hero's Steel and Damp onto
the T ramp; 1 x 2 F3 eyes on the stalk tips; drawn at S = 0.88 of the
round 1 layout with shorter leg reach and a smaller claw (span 81 to 89 px
down to about 66); domed shell, 2 px legs with knuckles; no bubble; idle
claw lift spread over three frames; a planted 3-and-3 sidestep with a
1 px bob on the passing frames; a 1 to 2 px flinch for hurt; attack at
60/80/80/80 ms (the runtime scales it to the 0.14 s active window) with a
closed pinch smear; the death collapses on its belly, legs splayed flat;
enclosed Ink between overlapping legs repainted T1 (bible 8.2).

Tell (pinch 0.5 s, shell rush 0.7 s): the great claw lifts high and opens,
the body rocks back on its rear legs; the glint sits on the claw's lower
finger at params.glint [20, -30].
"""
import math

import pix
from enemies.rig import ik, glint
from a12util import ScaledFrame, finish, jaw_smear

W, H = 96, 80
AX, AY = 48, 79
S = 0.88
D = (48, 55)  # drawing coordinates of the anchor (round 1 layout)
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "T", "rim": "T6", "act": 2, "prefix": "enemy_bilge-crab",
    "glint": [20, -30],
    "timing": {
        "idle": [150] * 4, "move": [100] * 6, "windup": [50, 80, 90, 280],
        "attack": [60, 80, 80, 80], "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX + SPEC["glint"][0], AY + SPEC["glint"][1]

SHELL = pix.Mat(["T2", "T3", "T4", "T5"], line="T1", light=0.4, shadow=0.26)
CLAW = pix.Mat(["T2", "T3", "T4", "T5"], line="T1", light=0.42, shadow=0.26)
LEG = pix.Mat(["T1", "T2", "T3", "T4"], line="T1", light=0.4, shadow=0.2)
FARLEG = pix.Mat(["N2", "C1", "T2", "T2"], line="N2", light=0.4, shadow=0.2, hl=False)
SMALL = pix.Mat(["C1", "T2", "T3", "T3"], line="T1", light=0.4, shadow=0.2, hl=False)
BARN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.4, shadow=0.3, side=False)
WEED = pix.Mat(["L1", "L2", "L3"], line="L1", light=0.3, shadow=0.3, hl=False, side=False)
TIPS = pix.Mat(["N3", "N5", "N6", "N7"], line="N2", light=0.4, shadow=0.2, side=False)
RIM = "T6"
GROUND = 54.6


class _Raw:
    """Lets rig.glint write in pixel coordinates on a ScaledFrame."""

    def __init__(self, f):
        self.px = f.pp


def frame():
    return ScaledFrame(W, H, S, (AX, AY), D)


def leg(c, root, foot, up=5.0, r=(2.2, 1.6, 1.0)):
    """A crab leg: up from the shell to a knuckled knee, then down to a
    pointed foot (at least 2 px wide all the way)."""
    knee = (root[0] + (foot[0] - root[0]) * 0.62, min(root[1], foot[1]) - up)
    return (c.capsule(root, knee, r[0], r[1]) | c.capsule(knee, foot, r[1], max(r[2], 1.25))
            | c.ellipse(knee[0], knee[1], r[1] + 0.6, r[1] + 0.6))


def chela(c, f, wrist, ang, size=1.0, open_=0.0, mat=CLAW, tips=True):
    """The crushing claw: a swollen palm along ang (degrees, 0 = right),
    the fixed finger below, the hinged finger above, opened by open_ (0..1).
    Returns the tip point of the lower (fixed) finger."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux  # 'down' side of the claw

    def L(u, v):
        return (wrist[0] + (u * ux + v * vx) * size, wrist[1] + (u * uy + v * vy) * size)

    palm = c.ellipse(*L(5.5, 0.5), 6.5 * size, 5.0 * size, rot=ang)
    fixed = c.poly([L(9, 0.5), L(17, 2.5), L(16.5, 4.0), L(9, 5.0)])
    oa = -32 * open_
    hinge = L(10, -1.5)

    def R(p):
        return pix.rot(p, hinge, oa if math.cos(a) >= 0 else -oa)

    dact = c.poly([R(L(9.5, -4.0)), R(L(15, -2.5)), R(L(17, 0.6)), R(L(15, 0.4)), R(L(10, 0.5))])
    f.add(dact, mat, shadow=0)
    f.add(palm | fixed, mat, shadow=1)
    if tips:
        f.over(c.ellipse(*L(16, 3.0), 1.2 * size, 1.0 * size), "N7")
        f.over(c.ellipse(*R(L(16, -0.4)), 1.1 * size, 0.9 * size), "N7")
        # teeth along the fixed finger's cutting edge (one 2 px run)
        q0, q1 = L(11.5, 0.7), L(13.5, 0.7)
        f.over(c.line(q0, q1, 1.0), "N6")
    return L(16.5, 3.0)


def gait(t, L=5.0, lift=2.6):
    """Foot offset and lift for gait phase t (0..1): planted and sliding back
    for the first half (feet stay on the floor as the body moves), lifted
    and swung forward for the second."""
    t %= 1.0
    if t < 0.5:
        return L / 2 - L * (t / 0.5), 0.0
    u = (t - 0.5) / 0.5
    return -L / 2 + L * u, lift * math.sin(math.pi * u)


def draw(p, flash=False, glint_on=False, smear_on=None):
    f = frame()
    c = f.c
    bx, by, lean = p.get("bx", 0) / S, p.get("by", 0) / S, p.get("lean", 0)
    piv = (46 + bx, 44 + by)

    def B(x, y):
        return pix.rot((x + bx, y + by), piv, lean)

    ph = p.get("phase", None)
    splay = p.get("splay", 0.0)
    fb = p.get("feet_bx", 0.0) / S

    def foot(fx, k, near):
        """Foot k of a side; sets: near 0, 2 and far 1 step together."""
        sa = (k % 2 == 0) == near
        if ph is None:
            off, lf = 0.0, 0.0
        else:
            off, lf = gait(ph + (0.0 if sa else 0.5))
        spread = (fx - 46) * 0.25 * splay
        return (fx + off + fb + spread, GROUND - lf)

    up_k = 1.0 - 0.8 * splay
    # far legs and the small far claw, behind the shell
    for k, (rx, fx) in enumerate(((37, 25), (44, 33), (53, 62))):
        f.add(leg(c, B(rx, 41), foot(fx + 2, k, False), up=5.0 * up_k, r=(2.6, 2.1, 1.3)), FARLEG, shadow=0)
    small = p.get("small", (64, 46))
    f.add(c.capsule(B(55, 44), (small[0] + bx, small[1] + by), 2.4, 2.0), FARLEG, shadow=0)
    chela(c, f, (small[0] + bx, small[1] + by), p.get("small_ang", 10), size=0.6, open_=p.get("small_open", 0.2),
          mat=SMALL, tips=False)
    # carapace: a raised armoured dome over a flat underside
    cut = B(46, 46.5)[1] + 0.5
    shell = c.ellipse(*B(46, 41.5), 17.0, 11.5) & ~c.rect(0, cut, 200, 200)
    shell |= c.ellipse(*B(46, 44.5), 15.5, 3.5)
    for x0 in (60, 62.5):
        shell |= c.ellipse(*B(x0, 37 + (x0 - 60) * 0.6), 2.2, 2.0)
    for (x0, y0, dx0, dy0) in ((30, 38, -3, -1.5), (34, 31.5, -2, -2.5), (56, 31, 1, -2.5), (62.5, 40, 3, 0.5)):
        q = B(x0, y0)
        shell |= c.poly([(q[0] - 1.6, q[1] + 1), (q[0] + dx0, q[1] + dy0), (q[0] + 1.6, q[1] + 1)])
    f.add(shell, SHELL)
    # the armour rim plate: a dark T2 seam a little above the shell's lower edge
    sm_ = c.ellipse(*B(46, 41.5), 15.6, 9.6) & ~c.ellipse(*B(46, 41.5), 14.6, 8.6)
    sm_ &= c.Y > B(46, 40)[1]
    f.over(sm_ & shell, "T2")
    # belly plate under the rim
    f.add(c.ellipse(*B(46, 46), 12.0, 2.4), LEG, shadow=0, rim=False)
    # barnacles (bone clusters, each at least 2 x 2) and a weed strand off the back
    for (x, y, r) in ((40, 30.8, 2.0), (44.5, 30.0, 1.6), (35, 33.0, 1.6), (51, 30.4, 1.4)):
        q = B(x, y)
        f.add(c.ellipse(q[0], q[1], r + 0.4, r + 0.1), BARN, shadow=0, rim=False)
    wv = p.get("weed", 0.0)
    wm = c.chain([B(31, 37), B(28.5, 41), B(28 - wv, 45)], [1.7, 1.4, 1.0]) | c.chain([B(34, 35), B(31.5, 39), B(31 - wv, 42.5)], [1.4, 1.1, 0.9])
    f.add(wm, WEED, shadow=0, rim=False)
    # near legs (three), in front of the shell
    for k, (rx, fx) in enumerate(((34, 21), (40, 29), (51, 58))):
        f.add(leg(c, B(rx, 45), foot(fx, k, True), up=4.5 * up_k, r=(3.0, 2.5, 1.5)), LEG, shadow=0)
    # eye stalks, 1 x 2 Ember eyes on the tips (every frame)
    es = p.get("eyes", 0.0)
    sh_k = p.get("stalk", 1.0)
    for (x0, h) in ((57, 7.0), (60, 6.0)):
        base = B(x0, 32.5)
        top = (base[0] + 0.5 + es, base[1] - h * sh_k)
        f.add(c.line(base, top, 1.8), LEG, shadow=0, rim=False, clean=False)
        f.add(c.ellipse(top[0], top[1] - 0.6, 1.6, 1.6), SHELL, shadow=0)
        q = f.to_px(top[0] + 0.4, top[1] - 1.6)
        key = p.get("eye_key", "F3")
        f.pp(q[0], q[1], key, post=True)
        f.pp(q[0], q[1] + 1, key, post=True)
    # the great claw: shoulder, elbow, wrist, chela
    sh = B(59, 42)
    wr = p.get("wrist", (68, 42))
    wr = (wr[0] + bx, wr[1] + by)
    el = ik(sh, wr, 6.0, 6.5, bend=p.get("bend", -1))
    f.add(c.capsule(sh, el, 3.8, 3.4) | c.capsule(el, wr, 3.4, 3.2), CLAW, shadow=1)
    tip = chela(c, f, wr, p.get("ang", -10), size=p.get("csize", 1.25), open_=p.get("open", 0.15))
    if smear_on:
        sz = p.get("csize", 1.25)
        a_ = math.radians(p.get("ang", -10))
        hinge = (wr[0] + (10 * math.cos(a_) + 1.5 * math.sin(a_)) * sz, wr[1] + (10 * math.sin(a_) - 1.5 * math.cos(a_)) * sz)
        rr = math.hypot(tip[0] - hinge[0], tip[1] - hinge[1]) + 5.0
        dd = math.degrees(math.atan2(tip[1] - hinge[1], tip[0] - hinge[0]))
        jaw_smear(f, hinge, rr, gape=smear_on, outer="N8", inner="T6", w=3.2, direction=dd)
    if glint_on:
        glint(_Raw(f), GX, GY, size=2)
    return finish(f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.35), "T1")


BASE = dict(wrist=(67, 41), ang=-14, open=0.15)


def P(**kw):
    d = dict(BASE)
    d.update(kw)
    return d


def frames():
    out = {}
    # idle: the shell holds; the claw lifts over three frames (0, 2, 3, 2 px)
    # and opens a little, stalks twitch, the weed sways
    lift = (0, 2, 3, 2)
    opn = (0.15, 0.25, 0.35, 0.25)
    out["idle"] = [draw(P(wrist=(67, 41 - lift[k] / S), open=opn[k], eyes=(0, 0.5, 0.5, -0.3)[k],
                          weed=(0, 0.5, 1.0, 0.5)[k])) for k in range(4)]
    # move: a planted sidestep, legs in alternating sets of three; the body
    # lifts 1 px on the passing frames
    out["move"] = [draw(P(phase=k / 6, by=(0, -1, 0, 0, -1, 0)[k], weed=(0, 0.5, 1, 1, 0.5, 0)[k],
                          open=0.2, wrist=(69, 41))) for k in range(6)]
    # windup: rock back, the great claw lifts high and gapes
    w0 = P(by=1, lean=-2, wrist=(67, 37), ang=-35, open=0.4)
    w1 = P(by=1, lean=-5, wrist=(66, 34), ang=-60, open=0.8, eyes=-0.5)
    w2 = P(by=1, lean=-6, wrist=(66, 33), ang=-68, open=1.0, eyes=-0.6)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: claw high and open, snap down and forward (pinch smear), shut,
    # guard (held through the shell rush)
    a0 = P(bx=2, lean=3, wrist=(69, 34), ang=-10, open=0.9, eyes=0.6)
    a1 = P(bx=3, lean=5, wrist=(71, 41), ang=8, open=0.3, eyes=0.8)
    a2 = P(bx=3, lean=4, wrist=(70, 43), ang=12, open=0.0)
    a3 = P(bx=2, by=1, lean=5, wrist=(65, 41), ang=-75, open=0.0, small=(68, 42), small_ang=-40, eyes=-0.5)
    out["attack"] = [draw(a0), draw(a1, smear_on=80), draw(a2), draw(a3)]
    # hurt: a small flinch (poise 24): squashes 1 px, pulls back 1 px, stalks
    # duck, the claw tucks in
    out["hurt"] = [draw(P(bx=-1, by=1, lean=-2, wrist=(65, 42), ang=-20, open=0.1, eyes=-1.0, stalk=0.75)),
                   draw(P(bx=-1, by=0, lean=-1, wrist=(66, 41), ang=-16, open=0.15, eyes=-0.5, stalk=0.9))]
    # death: a last lift of the claw, then it sinks onto its belly, legs
    # splaying flat, the claw dropping to the floor, the eyes going out
    d = [draw(P(bx=-1, lean=-4, wrist=(64, 36), ang=-60, open=0.9, eyes=-1)),
         draw(P(bx=-1, by=1, lean=-2, wrist=(66, 42), ang=-20, open=0.6, eyes=-1, splay=0.3, stalk=0.8))]
    for k in range(5):
        sp = (0.55, 0.8, 1.0, 1.0, 1.0)[k]
        d.append(draw(P(by=(2, 4, 5, 5, 5)[k], wrist=(70, 47 - (2, 1, 0, 0, 0)[k]), ang=(0, 8, 12, 12, 12)[k],
                        open=(0.5, 0.6, 0.6, 0.55, 0.55)[k], splay=sp, stalk=(0.6, 0.45, 0.35, 0.35, 0.35)[k],
                        eyes=-1.2, eye_key=("F3", "F2", "F1", "N3", "N3")[k], small=(64, 49))))
    out["death"] = d
    return out
