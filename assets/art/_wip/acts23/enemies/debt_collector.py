"""Debt Collector (Act 3 elite, 76 px; art bible 3: tall coat, tall hat,
chained ledger).

A gaunt collector in a long Velvet frock coat with pointed tails (Act 3's
triangles), brass diamond buttons, bone collar points, a tall stovepipe hat
with a velvet band, a pale long-nosed face with an Ember eye and a thin
grin, and a heavy leather ledger chained to his wrist. Elite: Gold F5 rim.
Tell (Ledger Slam): the ledger rises overhead on its chain; frame 4 glints
on the brass corner. Attack: the ledger slams down in front of him.
"""
import math

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (160, 112), "anchor": [80, 111], "tier": "elite", "ramp": "V", "prefix": "enemy_debt-collector"}

COAT = pix.Mat(["V1", "V2", "V3", "V4"], line="V1", light=0.26, shadow=0.3)
TROUS = pix.Mat(["N1", "N2", "N3", "N3"], line="N1", light=0.3, shadow=0.3)
SKIN = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.3, shadow=0.3)
HAT = pix.Mat(["N1", "N2", "N3", "N4"], line="N1", light=0.3, shadow=0.2)
BONE = pix.Mat(["N6", "N7", "N8", "N8"], line="N4", light=0.4, shadow=0.1, side=False)
LEATHER = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.3, shadow=0.25)
IRON = pix.Mat(["N3", "N4", "N5", "N6"], line="N2", light=0.4, shadow=0.1, side=False)
RIM = "F5"


def ledger(f, c, centre, ang, open_=0.0):
    """A thick ledger, ang in degrees (0 = spine left, flat). Brass corners."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
    cx, cy = centre
    w, h = 8.5, 6.0

    def q(s, t):
        return (cx + ux * s + vx * t, cy + uy * s + vy * t)
    book = c.poly([q(-w, -h), q(w, -h), q(w, h), q(-w, h)])
    pages = c.poly([q(-w + 2, h - 2.5), q(w, h - 2.5), q(w, h - 0.5), q(-w + 2, h - 0.5)])
    f.add(book, LEATHER)
    f.add(pages, BONE, shadow=0, rim=False)
    for s, t in ((w - 1, -h + 1), (w - 1, h - 1)):
        x, y = q(s, t)
        f.over(c.ellipse(x, y, 1.3, 1.3), "W5")
    return q(-w, 0), q(w, -h)


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(160, 112)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    lean = p.get("lean", 0.0)
    pivot = (80, 110)

    def P(x, y):
        return pix.rot((x + dx, y + dy), pivot, lean)

    step = p.get("step", 0.0)
    # rear leg
    hip_b = P(77, 92)
    fb = (75 - step * 6 + dx, 108)
    kb = ik(hip_b, fb, 9, 9, bend=-1)
    f.add(c.capsule(hip_b, kb, 2.6, 2.3) | c.capsule(kb, fb, 2.3, 2.0), TROUS)
    f.add(c.poly([(fb[0] - 3, fb[1] - 1), (fb[0] + 6, fb[1] + 1), (fb[0] - 3, fb[1] + 2)]), HAT, shadow=0)
    # rear arm holding the chain
    sh_b = P(75, 66)
    hb = P(*p.get("hand_b", (72, 86)))
    eb = ik(sh_b, hb, 10, 10, bend=1)
    f.add(c.capsule(sh_b, eb, 2.8, 2.4) | c.capsule(eb, hb, 2.4, 2.0), COAT)
    f.add(c.ellipse(hb[0], hb[1], 2.2, 2.0), SKIN, shadow=0)
    # front leg
    hip_f = P(82, 92)
    ff = (84 + step * 6 + dx, 108)
    kf = ik(hip_f, ff, 9, 9, bend=-1)
    f.add(c.capsule(hip_f, kf, 2.6, 2.3) | c.capsule(kf, ff, 2.3, 2.0), TROUS)
    f.add(c.poly([(ff[0] - 3, ff[1] - 1), (ff[0] + 7, ff[1] + 1), (ff[0] - 3, ff[1] + 2)]), HAT, shadow=0)
    # frock coat: narrow shoulders, long pointed tails
    tail = p.get("tail", 0.0)
    coat = c.poly([P(72, 62), P(88, 62), P(91, 80), P(94, 100 + tail * 0.3), P(86, 96), P(80, 101), P(74, 96),
                   P(64 - tail, 102 + tail * 0.5), P(68, 80)])
    f.add(coat, COAT)
    # lapels and collar points (triangles)
    f.add(c.poly([P(80, 62), P(86, 62), P(82, 76)]), COAT, shadow=0)
    f.add(c.poly([P(78, 61), P(84, 61), P(80, 68)]) | c.poly([P(83, 61), P(89, 60), P(85, 66)]), BONE, shadow=0)
    # brass diamond buttons
    for k in range(3):
        x, y = P(84, 70 + k * 6)
        f.over(c.poly([(x, y - 1.6), (x + 1.4, y), (x, y + 1.6), (x - 1.4, y)]), "W5")
    # head: long face, long nose
    hx, hy = P(83, 55)
    f.add(c.ellipse(hx, hy, 4.6, 6.0) | c.poly([(hx + 3, hy - 2), (hx + 8, hy + 2), (hx + 3, hy + 2)]), SKIN)
    f.px(int(hx + 2), int(hy - 1), "F3")
    f.over(c.line((hx + 1, hy + 4), (hx + 4, hy + 3.5), 1.0), "N3")
    # tall stovepipe hat with a velvet band and brim
    tilt = p.get("tilt", 0.0)
    hat = c.poly([P(77 + tilt, 34), P(88 + tilt, 34), P(88, 49), P(77, 49)])
    brim = c.ellipse(*P(82.5, 49.5), 9, 1.8)
    f.add(hat | brim, HAT)
    f.over(c.poly([P(77.3, 45), P(87.7, 45), P(87.8, 47), P(77.2, 47)]) & hat, "V3")
    # front arm and the chained ledger
    sh_f = P(86, 66)
    hf = P(*p.get("hand_f", (96, 82)))
    ef = ik(sh_f, hf, 10, 10, bend=p.get("bend_f", -1))
    lc = p.get("ledger_at", (hf[0] + 6, hf[1] + 4))
    lang = p.get("ledger_ang", 10)
    # chain from the rear hand to the ledger spine, sagging
    spine, corner = None, None
    pts = []
    n = 10
    for i in range(n + 1):
        t = i / n
        x = hb[0] + (lc[0] - hb[0]) * t
        y = hb[1] + (lc[1] - hb[1]) * t + math.sin(t * math.pi) * p.get("sag", 6)
        pts.append((x, y))
    chain = c.empty()
    for i, (x, y) in enumerate(pts):
        chain |= c.ellipse(x, y, 1.3 if i % 2 else 0.9, 0.9 if i % 2 else 1.3)
    f.add(chain, IRON, shadow=0, rim=False)
    f.add(c.capsule(sh_f, ef, 3.0, 2.6) | c.capsule(ef, hf, 2.6, 2.2), COAT)
    spine, corner = ledger(f, c, lc, lang)
    f.add(c.ellipse(hf[0], hf[1], 2.3, 2.1), SKIN, shadow=0)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "N7")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), "N8")
    if p.get("dust"):
        r = p["dust"]
        for k in (-1, 1):
            f.post(c.ellipse(lc[0] + k * r, 109, 3 + r * 0.2, 1.6), "N5")
    if glint_on:
        glint(f, int(corner[0]), int(corner[1]))
    return f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.35)


def frames():
    out = {}
    out["idle"] = [draw(dict(dy=d, hand_f=(96, 82 + d), sag=6 + s, tail=t)) for d, s, t in ((0, 0, 0), (0, 1, 0.5), (1, 2, 1), (0, 1, 0.5))]
    out["move"] = [draw(dict(step=math.sin(k * math.pi / 3), dy=-abs(math.sin(k * math.pi / 3)), tail=1 + math.cos(k * math.pi / 3),
                             hand_f=(95 + math.sin(k * math.pi / 3), 82), sag=6 + (k % 2), lean=3)) for k in range(6)]
    w0 = dict(hand_f=(92, 70), ledger_at=(98, 66), ledger_ang=-20, lean=-2, sag=3)
    w1 = dict(hand_f=(88, 48), bend_f=1, ledger_at=(90, 38), ledger_ang=-60, lean=-5, sag=1, tilt=-1)
    w2 = dict(hand_f=(86, 44), bend_f=1, ledger_at=(84, 32), ledger_ang=-80, lean=-6, sag=0, tilt=-2)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(hand_f=(102, 56), ledger_at=(112, 54), ledger_ang=-30, lean=4, dx=2, sag=2)
    a1 = dict(hand_f=(106, 84), ledger_at=(118, 96), ledger_ang=15, lean=8, dx=4, sag=3, tail=2)
    a2 = dict(hand_f=(104, 90), ledger_at=(116, 104), ledger_ang=0, lean=7, dx=4, sag=4, tail=2, dust=4)
    a3 = dict(hand_f=(100, 88), ledger_at=(114, 104), ledger_ang=0, lean=5, dx=3, sag=5, tail=1, dust=9)
    out["attack"] = [draw(a0, sm=((88, 66), 34, 27, 280, 350)), draw(a1, sm=((88, 66), 36, 27, 310, 60)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-4, lean=-8, hand_f=(94, 72), ledger_at=(100, 76), ledger_ang=30, tilt=-2, sag=8)),
                   draw(dict(dx=-2, lean=-4, hand_f=(95, 78), ledger_at=(101, 82), ledger_ang=20, sag=7))]
    d = [draw(dict(dx=-3, lean=-10, hand_f=(94, 66), ledger_at=(100, 70), ledger_ang=40, tilt=-3))]
    for k in range(1, 7):
        d.append(fall(k))
    out["death"] = d
    return out


def fall(k):
    """He topples back; the hat rolls off; the ledger falls open on the floor."""
    if k <= 2:
        return draw(dict(dx=-4 - k * 2, dy=k * 3, lean=-14 - k * 14, hand_f=(96, 70 + k * 8), ledger_at=(104, 84 + k * 8),
                         ledger_ang=40 + k * 20, tilt=-4))
    f = pix.Frame(160, 112)
    c = f.c
    s = min(1.0, (k - 2) / 2)
    # body lying on his back, head to the left
    f.add(c.poly([(56, 104), (88, 102), (96, 106), (88, 110), (56, 110)]), COAT)
    f.add(c.capsule((88, 106), (104, 108), 2.4, 2.0) | c.capsule((88, 108), (102, 110), 2.4, 2.0), TROUS)
    f.add(c.ellipse(52, 106, 5.5, 4.2), SKIN)
    f.px(52, 105, "N3")
    # hat rolled away
    hx = 36 - 6 * s
    f.add(c.poly([(hx - 6, 104), (hx + 6, 100), (hx + 8, 106), (hx - 4, 110)]), HAT)
    # ledger open on the floor, chain lying slack
    lx = 116 + 2 * s
    f.add(c.poly([(lx - 10, 108), (lx, 104), (lx + 10, 108), (lx, 111)]), BONE, shadow=0)
    f.add(c.line((lx - 10, 109), (lx + 10, 109), 1.2), LEATHER, shadow=0)
    chain = c.empty()
    for i in range(8):
        chain |= c.ellipse(96 + i * 2.4, 109 + (i % 2) * 0.6, 1.1, 0.9)
    f.add(chain, IRON, shadow=0, rim=False)
    return f.render(rim_key=RIM, rim_top=0.55, rim_side=0.35)
