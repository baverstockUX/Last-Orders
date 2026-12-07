"""Bilge Crab (Act 2 normal, Veteran Nights; about 30 px high, 50 px wide).

A crab grown huge in the cistern's bilge water: a wide, low carapace of
cold Slate to Frost blue (Stone and night ramp), crusted with bone-white
barnacles and trailing weed (Moss), six jointed walking legs a step darker,
eyes on stalks with Ember pupils, and one oversized crushing claw (the
dominant trait; the far claw is small). Armoured and squat: the widest,
lowest body in Act 2 next to the upright Thrall and the floating Wisp.

Tell (pinch 0.5 s, shell rush 0.7 s): the great claw lifts high and opens,
the body rocks back on its rear legs; the glint sits on the claw's lower
finger at params.glint [20, -30]. Attack: the claw snaps down and forward
with one smear frame, closes, and ends in the guard pose (claws together in
front of the face, shell lowered), held for the shell rush charge.
"""
import math

import pix
from enemies.rig import ik, glint, smear

W, H = 112, 56
AX, AY = 56, 55
OX = 8  # drawing coordinates below are 96-cell coordinates shifted right by OX
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "T", "rim": "T6", "act": 2, "prefix": "enemy_bilge-crab",
    "glint": [20, -30],
    "timing": {
        "idle": [150] * 4, "move": [100] * 6, "windup": [50, 80, 90, 280],
        "attack": [30, 40, 40, 30], "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX - OX + SPEC["glint"][0], AY + SPEC["glint"][1]

SHELL = pix.Mat(["C2", "C3", "C4", "C5"], line="C1", light=0.3, shadow=0.3)
CLAW = pix.Mat(["C2", "C3", "C4", "C6"], line="C1", light=0.34, shadow=0.28)
LEG = pix.Mat(["C1", "C2", "C3", "C4"], line="C1", light=0.4, shadow=0.2)
FARLEG = pix.Mat(["N2", "C1", "C2", "C3"], line="N2", light=0.4, shadow=0.2)
BARN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.4, shadow=0.3, side=False)
WEED = pix.Mat(["L1", "L2", "L3"], line="L1", light=0.3, shadow=0.3, hl=False, side=False)
TIPS = pix.Mat(["N3", "N5", "N6", "N7"], line="N2", light=0.4, shadow=0.2, side=False)
RIM = "T6"
GROUND = 54.6


def frame():
    """A Frame whose shapes and pixel writes are offset OX to the right."""
    f = pix.Frame(W, H)
    f.c.X = f.c.X - OX
    raw = f.px

    def px(x, y, key, post=False):
        raw(x + OX, y, key, post)
    f.px = px
    return f


def leg(c, root, foot, up=5.0, r=(2.2, 1.6, 1.0)):
    """A crab leg: up from the shell to a knee, then down to a pointed foot."""
    knee = (root[0] + (foot[0] - root[0]) * 0.62, min(root[1], foot[1]) - up)
    return c.capsule(root, knee, r[0], r[1]) | c.capsule(knee, foot, r[1], r[2])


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


def draw(p, flash=False, glint_on=False, smear_on=None):
    f = frame()
    c = f.c
    bx, by, lean = p.get("bx", 0), p.get("by", 0), p.get("lean", 0)
    piv = (46 + bx, 44 + by)

    def B(x, y):
        return pix.rot((x + bx, y + by), piv, lean)

    st = p.get("step", 0.0)
    s1, s2 = math.sin(st), math.sin(st + math.pi)
    lift1, lift2 = max(0.0, s1) * 3.0, max(0.0, s2) * 3.0
    # far legs and the small far claw, behind the shell
    for k, (rx, fx) in enumerate(((36, 21), (44, 31), (54, 66))):
        sw = (s1 if k % 2 else s2) * 2.5
        lf = lift1 if k % 2 else lift2
        f.add(leg(c, B(rx, 41), (fx + 2 + sw, GROUND - lf), up=5.0, r=(2.5, 2.0, 1.1)), FARLEG, shadow=0)
    small = p.get("small", (66, 46))
    f.add(c.capsule(B(56, 44), (small[0] + bx, small[1] + by), 2.4, 2.0), FARLEG, shadow=0)
    chela(c, f, (small[0] + bx, small[1] + by), p.get("small_ang", 10), size=0.55, open_=p.get("small_open", 0.2),
          mat=pix.Mat(["C1", "C2", "C3", "C4"], line="C1", light=0.4, shadow=0.2), tips=False)
    # carapace: wide, low, a flattened oval with a ridged front edge
    shell = c.ellipse(*B(46, 40), 18.0, 9.0) & ~c.rect(0, B(46, 46.5)[1] + 0.5, 200, 200)
    shell |= c.ellipse(*B(46, 44.5), 15.5, 3.5)
    for x0 in (60, 63):
        shell |= c.ellipse(*B(x0, 37 + (x0 - 60) * 0.6), 2.2, 2.0)
    for (x0, y0, dx0, dy0) in ((29, 39, -3, -1.5), (33, 34, -2, -2.5), (55, 32.5, 1, -2.5), (63.5, 40, 3, 0.5)):
        q = B(x0, y0)
        shell |= c.poly([(q[0] - 1.6, q[1] + 1), (q[0] + dx0, q[1] + dy0), (q[0] + 1.6, q[1] + 1)])
    f.add(shell, SHELL)
    # belly plate under the rim
    f.add(c.ellipse(*B(46, 46), 12.0, 2.4), LEG, shadow=0, rim=False)
    # barnacles (bone clusters) and a fringe of weed off the back edge
    for (x, y, r) in ((40, 32.5, 1.9), (44, 31.6, 1.5), (35, 34.5, 1.5), (50, 32.0, 1.3)):
        q = B(x, y)
        m = c.ellipse(q[0], q[1], r + 0.3, r)
        f.add(m, BARN, shadow=0, rim=False)
    wv = p.get("weed", 0.0)
    wm = c.chain([B(30, 38), B(27.5, 42), B(27 - wv, 46)], [1.6, 1.3, 0.8]) | c.chain([B(33, 36.5), B(30.5, 40), B(30 - wv, 43.5)], [1.3, 1.0, 0.7])
    f.add(wm, WEED, shadow=0, rim=False)
    # near legs (three), in front of the shell
    for k, (rx, fx) in enumerate(((33, 15), (40, 25), (52, 61))):
        sw = (s2 if k % 2 else s1) * 3.0
        lf = lift2 if k % 2 else lift1
        f.add(leg(c, B(rx, 45), (fx + sw, GROUND - lf), up=4.5, r=(2.9, 2.3, 1.3)), LEG, shadow=0)
    # eye stalks with Ember pupils
    es = p.get("eyes", 0.0)
    for (x0, h) in ((57, 7.5), (60.5, 6.5)):
        base = B(x0, 34)
        top = (base[0] + 0.5 + es, base[1] - h)
        f.add(c.line(base, top, 1.6), LEG, shadow=0, rim=False, clean=False)
        f.add(c.ellipse(top[0], top[1] - 0.6, 1.5, 1.5), SHELL, shadow=0)
        f.px(int(top[0] + 0.6), int(top[1] - 1), "F3")
    # the great claw: shoulder, elbow, wrist, chela
    sh = B(60, 42)
    wr = p.get("wrist", (72, 42))
    wr = (wr[0] + bx, wr[1] + by)
    el = ik(sh, wr, 6.5, 7.0, bend=p.get("bend", -1))
    f.add(c.capsule(sh, el, 3.8, 3.4) | c.capsule(el, wr, 3.4, 3.2), CLAW, shadow=1)
    chela(c, f, wr, p.get("ang", -10), size=p.get("csize", 1.45), open_=p.get("open", 0.15))
    if smear_on:
        cc, r_out, r_in, a0, a1 = smear_on
        sm = smear(c, cc, r_out, r_in, a0, a1)
        f.post(sm & ~c.ellipse(*cc, r_out - 1.5, r_out - 1.5), "N8")
        f.post(sm & c.ellipse(*cc, r_out - 1.5, r_out - 1.5), "C6")
    for (x, y, k) in p.get("bubbles", []):
        f.post(c.rect(x, y, x + 2, y + 2), k)
    if glint_on:
        glint(f, GX, GY, size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.35)


BASE = dict(wrist=(68, 41), ang=-14, open=0.15)


def P(**kw):
    d = dict(BASE)
    d.update(kw)
    return d


def frames():
    out = {}
    # idle: the shell breathes, the claw opens and closes a little, stalks twitch, a bubble
    out["idle"] = [draw(P(by=0, open=0.15, bubbles=[(70, 26, "T5")])),
                   draw(P(by=0.6, open=0.3, eyes=0.6, weed=0.6, bubbles=[(71, 22, "T5")])),
                   draw(P(by=1, open=0.45, eyes=0.6, weed=1.0, wrist=(71, 42), bubbles=[(71, 18, "T4")])),
                   draw(P(by=0.4, open=0.25, eyes=-0.4, weed=0.5))]
    # move: a sideways scuttle, legs in alternating sets, body bobs
    out["move"] = [draw(P(step=k * math.pi / 3, by=(0, -1, 0, 0, -1, 0)[k], weed=(0, 0.5, 1, 1, 0.5, 0)[k],
                          open=0.2, wrist=(71, 41 + (k % 2) * 0.6))) for k in range(6)]
    # windup: rock back, the great claw lifts high and gapes
    w0 = P(by=1, lean=-2, wrist=(67, 39), ang=-35, open=0.4)
    w1 = P(by=1, lean=-5, wrist=(65, 37), ang=-60, open=0.8, eyes=-0.5)
    w2 = P(by=1, lean=-6, wrist=(64, 37), ang=-70, open=1.0, eyes=-0.6)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: snap down and forward (smear), shut, guard (held through the shell rush)
    a0 = P(bx=3, lean=4, wrist=(70, 34), ang=-4, open=0.9, eyes=0.6)
    a1 = P(bx=4, lean=6, wrist=(72, 42), ang=10, open=0.0, eyes=0.8)
    a2 = P(bx=4, lean=4, wrist=(71, 44), ang=12, open=0.0)
    a3 = P(bx=3, by=1, lean=6, wrist=(66, 42), ang=-75, open=0.0, small=(70, 42), small_ang=-40, eyes=-0.5)
    out["attack"] = [draw(a0), draw(a1, smear_on=((70, 40), 26, 17, 290, 40)), draw(a2), draw(a3)]
    # hurt: jolted back, claw thrown up
    out["hurt"] = [draw(P(bx=-4, by=-1, lean=-8, wrist=(64, 38), ang=-60, open=0.7, eyes=-1)),
                   draw(P(bx=-2, by=0, lean=-4, wrist=(69, 37), ang=-30, open=0.4, eyes=-0.5))]
    d = [draw(P(bx=-3, lean=-10, wrist=(63, 38), ang=-75, open=1.0, eyes=-1))]
    d.append(draw(P(bx=-2, by=2, lean=-24, wrist=(62, 40), ang=-95, open=0.6, eyes=-1)))
    for k in range(5):
        d.append(on_back(k))
    out["death"] = d
    return out


def on_back(k):
    """Flipped onto its back: the pale belly up, legs kicking then curling in,
    the claw flopping open; the last frames settle (legs fold, claw drops)."""
    f = frame()
    c = f.c
    curl = min(k, 3) / 3.0
    tilt = (-14, -6, 0, 0, 0)[k]
    lift = (4, 1, 0, 0, 0)[k]
    piv = (46, 48)

    def B(x, y):
        return pix.rot((x, y - lift), piv, tilt)

    # legs up in the air, kicking, curling in
    for i, rx in enumerate((32, 38, 44, 50, 56)):
        ph = (i * 1.7 + k * 1.3)
        root = B(rx, 44)
        tipx = rx + (i - 2) * (3.0 - curl * 2.0) + math.sin(ph) * (1.0 - curl)
        tip = B(tipx, 33 + curl * 5 + abs(i - 2) * 1.0)
        knee = B((rx + tipx) / 2 + (i - 2) * 1.5, 36 + curl * 4)
        f.add(c.capsule(root, knee, 1.8, 1.4) | c.capsule(knee, tip, 1.4, 0.9), LEG, shadow=0)
    # shell, upside down: dome to the floor, belly plate up
    shell = c.ellipse(*B(46, 48), 18, 6.5) & ~c.rect(0, 0, 200, B(46, 43.5)[1])
    f.add(shell, SHELL)
    f.add(c.ellipse(*B(46, 44), 13.5, 3.0), BARN, shadow=0)
    f.over(c.rect(40, B(46, 43)[1], 52, B(46, 43)[1] + 1), "N5")
    # the claw, flopped over the front
    wr = B(68, 47)
    f.add(c.capsule(B(60, 46), wr, 2.8, 2.6), CLAW, shadow=0)
    chela(c, f, wr, 20 - curl * 10, size=1.0, open_=0.6 - curl * 0.5)
    return f.render(rim_key=RIM, rim_top=0.55, rim_side=0.35)
