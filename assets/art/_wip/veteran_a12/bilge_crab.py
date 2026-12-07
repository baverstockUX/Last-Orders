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

Round 3 (critic-a12-r2-A/B): the great claw is a hand-placed pincer
(palm, a thicker hinged finger, a gap opening to the front, Bone tips, a
T4/T2 wrist joint) in Pewter, turned 90 degrees for the raised poses;
thin jointed Pewter legs whose knees rise above the shell line, each on
its own step phase; eyes on 1 px stalks; shell T2/T4/T5 (lighter top);
a rusted nail in the crust; an 8 px plus pinch crescent.
"""
import math

import pix
from enemies.rig import ik, glint
from a12util import ScaledFrame, finish, arc_mask, tpl, stamp
import numpy as np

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

# round 3 (critic-a12-r2-A/B): the shell's lit plane is a step lighter
# (T4 mid, T5 across the top), the legs and the claw are on a contrasting
# cold neutral (Pewter N4/N5/N6 with Bone N7 tips) so they do not sink into
# the teal room, and the far legs keep the darkest tones
SHELL = pix.Mat(["T2", "T4", "T5"], line="T1", light=0.42, shadow=0.24, hl=False)
CLAWARM = pix.Mat(["N3", "N4", "N5", "N6"], line="N3", light=0.42, shadow=0.26)
LEG = pix.Mat(["N4", "N5", "N6"], line="N3", light=0.5, shadow=0.2, hl=False, side=False)
FARLEG = pix.Mat(["N2", "N3", "N4"], line="N2", light=0.4, shadow=0.2, hl=False, side=False)
SMALL = pix.Mat(["N2", "N3", "N4", "N4"], line="N2", light=0.4, shadow=0.2, hl=False)
BARN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.4, shadow=0.3, side=False)
WEED = pix.Mat(["L1", "L2", "L3"], line="L1", light=0.3, shadow=0.3, hl=False, side=False)

# the great claw, hand-placed (fingers pointing right): the swollen palm,
# the hinged upper finger 1 px thicker than the fixed lower one, a pincer
# gap between them that opens to the front, Bone tips, and the wrist joint
# (T4 knuckle, T2 band, N3 joint line) where it meets the arm
CLAW_KEY = {"a": "N4", "b": "N5", "c": "N6", "d": "N7", "k": "N3", "w": "T2", "x": "T4"}
CLAW_OPEN = [
    "..............dd.",
    "........cccccbd..",
    "......ccbbbbba...",
    "..kccbbbbbaa.....",
    ".wkcbbbbbka......",
    "xwkbbbbbk........",
    "xwkbbbbbbbbbbbcd.",
    ".wkabbbbbbaaaad..",
    "..kaaaaaaaa......",
]
CLAW_SHUT = [
    "......cccccc.....",
    "..kccbbbbbbbccd..",
    ".wkcbbbbbbbaaaad.",
    "xwkbbbbbbkkkkkk..",
    "xwkbbbbbbbbbbbcd.",
    ".wkabbbbbbaaaad..",
    "..kaaaaaaaa......",
]
CLAW_WRIST = {"open": (1, 5), "shut": (1, 3)}
RIM = "T6"
GROUND = 54.6


class _Raw:
    """Lets rig.glint write in pixel coordinates on a ScaledFrame."""

    def __init__(self, f):
        self.px = f.pp


def frame():
    return ScaledFrame(W, H, S, (AX, AY), D)


def leg(c, root, foot, up=5.0, r=(1.35, 1.1, 0.8)):
    """A crab leg as a thin jointed line: up from the shell to a knee that
    rises above the carapace line, then down to a pointed foot (2 px)."""
    knee = (root[0] + (foot[0] - root[0]) * 0.55, min(root[1], foot[1]) - up)
    return c.capsule(root, knee, r[0], r[1]) | c.capsule(knee, foot, r[1], r[2])


def chela(c, f, wrist, ang, size=1.0, open_=0.0, mat=SMALL, tips=True):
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


def to_draw(q):
    return (D[0] + (q[0] - AX) / S, D[1] + (q[1] - AY) / S)


def claw_tpl(kind, up):
    t = tpl(CLAW_OPEN if kind == "open" else CLAW_SHUT, CLAW_KEY)
    w = CLAW_WRIST[kind]
    if up:
        # turned to point up (a lossless 90 degree turn), relit from the top:
        # the old top edge is now the left side, so swap the lit and the
        # shadow tones on it
        t = {(y, -x): k for (x, y), k in t.items()}
        sw = {"c": "a", "a": "c"}
        inv = {v: kk for kk, v in CLAW_KEY.items()}
        t = {q: CLAW_KEY.get(sw.get(inv.get(k), inv.get(k)), k) for q, k in t.items()}
        w = (w[1], -w[0])
    return t, w


def draw(p, flash=False, glint_on=False, smear_on=False):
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
        """Foot k of a side. Each leg has its own phase (a wave running
        front to back, the far side half a step later), so every frame of
        the scuttle lifts some leg."""
        if ph is None:
            off, lf = 0.0, 0.0
        else:
            off, lf = gait(ph + k / 3.0 + (0.0 if near else 1 / 6.0), L=4.4, lift=2.6)
        spread = (fx - 46) * 0.25 * splay
        return (fx + off + fb + spread, GROUND - lf)

    up_k = 1.0 - 0.8 * splay
    # far legs and the small far claw, behind the shell
    for k, (rx, fx) in enumerate(((37, 24), (44, 33), (53, 63))):
        f.add(leg(c, B(rx, 41), foot(fx + 2, k, False), up=7.0 * up_k), FARLEG, shadow=0, clean=False, rim=False)
    small = p.get("small", (64, 46))
    f.add(c.capsule(B(55, 44), (small[0] + bx, small[1] + by), 2.0, 1.6), FARLEG, shadow=0)
    chela(c, f, (small[0] + bx, small[1] + by), p.get("small_ang", 10), size=0.55, open_=p.get("small_open", 0.2),
          mat=SMALL, tips=False)
    # carapace: a raised armoured dome over a flat underside
    cut = B(46, 46.5)[1] + 0.5
    shell = c.ellipse(*B(46, 41.5), 17.0, 11.5) & ~c.rect(0, cut, 200, 200)
    shell |= c.ellipse(*B(46, 44.5), 15.5, 3.5)
    for (x0, y0, dx0, dy0) in ((30, 38, -3, -1.5), (34, 31.5, -2, -2.5), (56, 31, 1, -2.5), (62.5, 40, 3, 0.5)):
        q = B(x0, y0)
        shell |= c.poly([(q[0] - 1.6, q[1] + 1), (q[0] + dx0, q[1] + dy0), (q[0] + 1.6, q[1] + 1)])
    f.add(shell, SHELL)
    # the armour rim plate: a dark T2 seam a little above the shell's lower edge
    sm_ = c.ellipse(*B(46, 41.5), 15.6, 9.6) & ~c.ellipse(*B(46, 41.5), 14.6, 8.6)
    sm_ &= c.Y > B(46, 40)[1]
    f.over(sm_ & shell, "T2")
    # belly plate under the rim (darkest: the underside only)
    f.add(c.ellipse(*B(46, 46), 12.0, 2.4), pix.Mat(["T1", "T2", "T2"], line="T1", hl=False), shadow=0, rim=False)
    # barnacles (bone clusters, each at least 2 x 2) and a weed strand off the back
    for (x, y, r) in ((40, 30.8, 2.0), (44.5, 30.0, 1.6), (35, 33.0, 1.6)):
        q = B(x, y)
        f.add(c.ellipse(q[0], q[1], r + 0.4, r + 0.1), BARN, shadow=0, rim=False)
    wv = p.get("weed", 0.0)
    wm = c.chain([B(31, 37), B(28.5, 41), B(28 - wv, 45)], [1.7, 1.4, 1.0]) | c.chain([B(34, 35), B(31.5, 39), B(31 - wv, 42.5)], [1.4, 1.1, 0.9])
    f.add(wm, WEED, shadow=0, rim=False)
    # a cistern find wedged in the crust: a rusted iron nail, head and shank
    # (N5 with a W2/W3 rust run), sticking up out of the back of the shell
    nq = f.to_px(*B(50.5, 28.6))
    for (dx, dy, k) in ((-1, 0, "N6"), (0, 0, "N6"), (1, 0, "N5"), (0, 1, "N5"), (0, 2, "W3"), (0, 3, "W2")):
        f.pp(nq[0] + dx, nq[1] + dy, k)
    # near legs (three), in front of the shell: thin jointed Pewter lines
    for k, (rx, fx) in enumerate(((34, 20), (40, 29), (51, 59))):
        f.add(leg(c, B(rx, 45), foot(fx, k, True), up=6.5 * up_k, r=(1.5, 1.2, 0.85)), LEG, shadow=0, clean=False)
    # eye stalks: two thin (1 px) Pewter stalks, each with a 2 x 2 eyeball
    # (Bone lit, F3 Ember pupil forward), Ink-outlined against the room
    es = p.get("eyes", 0.0)
    sh_k = p.get("stalk", 1.0)
    key = p.get("eye_key", "F3")
    for j, (x0, h) in enumerate(((55.5, 7.5), (61.0, 6.0))):
        base = f.to_px(*B(x0, 33.5))
        hh = max(2, int(round(h * sh_k * S)))
        lean_px = es * (1 if j else 0.6)
        for i in range(hh):
            xx = base[0] + int(round(lean_px * i / hh))
            f.pp(xx, base[1] - i, "N5" if i < hh - 2 else "N6")
        tx = base[0] + int(round(lean_px))
        ty = base[1] - hh
        for (dx, dy, kk) in ((0, -1, "N7"), (1, -1, key), (0, 0, "N5"), (1, 0, key)):
            f.pp(tx + dx, ty + dy, kk)
    # the great claw: shoulder and arm (procedural), then the hand-placed
    # claw at the wrist
    sh = B(59, 42)
    kind = "open" if p.get("open", 0.15) >= 0.3 else "shut"
    up = p.get("up", False)
    t, w = claw_tpl(kind, up)
    wp = p.get("wpx", (65, 66))
    wp = (wp[0] + int(round(p.get("bx", 0))), wp[1] + int(round(p.get("by", 0))))
    wd = to_draw(wp)
    el = ik(sh, wd, 5.5, 5.5, bend=p.get("bend", -1))
    f.add(c.capsule(sh, el, 3.0, 2.6) | c.capsule(el, wd, 2.6, 2.2), CLAWARM, shadow=1)
    stamp(f, t, wp[0] - w[0], wp[1] - w[1])
    if smear_on:
        # the pinch smear: a crescent at least 8 px long, 2 px at its widest,
        # swept down in front of the claw (N8 leading edge, T6 trailing end)
        pc = pix.Canvas(W, H)
        hinge = (wp[0] + 9, wp[1] - 1)
        a0, a1 = -85.0, 60.0
        m = arc_mask(pc, hinge, 11.0, a0 % 360, a1 % 360, 1.0, 2.6)
        ang = np.degrees(np.arctan2(pc.Y - hinge[1], pc.X - hinge[0]))
        tt = ((ang - a0) % 360) / (a1 - a0)
        f.post(m, "N8")
        f.post(m & (tt < 0.32), "T6")
    if glint_on:
        glint(_Raw(f), GX, GY, size=2)
    return finish(f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.35), "T1", flash=flash)


BASE = dict(wpx=(65, 66), open=0.15)


def P(**kw):
    d = dict(BASE)
    d.update(kw)
    return d


def frames():
    out = {}
    # idle: the shell holds and breathes 1 px; the claw lifts 0, 1, 2, 1 px
    # and opens at the top of the lift, the stalks twitch, the weed sways
    lift = (0, 1, 2, 1)
    out["idle"] = [draw(P(wpx=(65, 66 - lift[k]), open=(0.15, 0.15, 0.6, 0.15)[k],
                          eyes=(0, 1, 1, -1)[k], weed=(0, 0.5, 1.0, 0.5)[k])) for k in range(4)]
    # move: a scuttle. Each leg steps on its own phase (a wave front to
    # back, the far side half a step behind), so every frame lifts a
    # different leg 2 px; the body bobs and the claw rides with it
    out["move"] = [draw(P(phase=k / 6, by=(0, -1, 0, -1, 0, -1)[k], weed=(0, 0.5, 1, 1, 0.5, 0)[k],
                          wpx=(67, (66, 65, 66, 65, 66, 65)[k]), eyes=(0, 1, 0, -1, 0, 1)[k])) for k in range(6)]
    # windup: rock back, the great claw swings up and gapes; the glint sits
    # on the fixed finger near its tip, at anchor + params.glint
    w0 = P(by=1, lean=-2, wpx=(66, 63), open=0.6)
    w1 = P(by=1, lean=-4, wpx=(67, 61), open=0.6, up=True, eyes=-1)
    w2 = P(by=1, lean=-5, wpx=(67, 60), open=0.6, up=True, eyes=-1)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: claw high and open, snap down and forward (pinch smear), shut,
    # guard (held through the shell rush)
    a0 = P(bx=2, lean=3, wpx=(68, 58), open=0.6, up=True, eyes=1)
    a1 = P(bx=3, lean=5, wpx=(69, 66), open=0.6, eyes=1)
    a2 = P(bx=3, lean=4, wpx=(70, 67), open=0.0)
    a3 = P(bx=2, by=1, lean=5, wpx=(67, 63), open=0.0, up=True, small=(68, 42), small_ang=-40, eyes=-1)
    out["attack"] = [draw(a0), draw(a1, smear_on=True), draw(a2), draw(a3)]
    # hurt: a small flinch (poise 24): squashes 1 px, pulls back 1 px, stalks
    # duck, the claw tucks in
    out["hurt"] = [draw(P(bx=-1, by=1, lean=-2, wpx=(62, 67), eyes=-2, stalk=0.7)),
                   draw(P(bx=-1, by=0, lean=-1, wpx=(63, 66), eyes=-1, stalk=0.85))]
    # death: a last lift of the claw, then it sinks onto its belly, legs
    # splaying flat, the claw dropping open to the floor, the eyes going out
    d = [draw(P(bx=-1, lean=-4, wpx=(63, 60), open=0.6, up=True, eyes=-2)),
         draw(P(bx=-1, by=1, lean=-2, wpx=(64, 67), open=0.6, eyes=-2, splay=0.3, stalk=0.8))]
    for k in range(5):
        sp = (0.55, 0.8, 1.0, 1.0, 1.0)[k]
        d.append(draw(P(by=(2, 4, 5, 5, 5)[k], wpx=(67, (69, 70, 70, 70, 70)[k]), open=0.6, splay=sp,
                        stalk=(0.6, 0.45, 0.35, 0.35, 0.35)[k], eyes=-2,
                        eye_key=("F3", "F2", "F1", "N3", "N3")[k], small=(64, 49))))
    out["death"] = d
    return out
