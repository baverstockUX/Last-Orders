"""Hollow Cantor (Act 2 elite, 76 px; the Drowned Choir's lead voice).

A drowned chorister in a sodden Drowned Teal cassock under a torn linen
surplice, a pointed hood over a hollow face (a void with two Ember eyes and
an open singing mouth), a bone ruff at the throat, a dripping hymn book in
the rear hand and a brass hand-bell in the front hand. Tall verticals and a
ragged dripping hem (Act 2 shapes). Elite: Gold F5 rim.
Toll tell: the bell rises overhead and the mouth opens; frame 4 glints on
the bell lip. Attack: the bell tolls down and forward in a long arc.
"""
import math

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (160, 112), "anchor": [80, 111], "tier": "elite", "ramp": "T", "prefix": "enemy_hollow-cantor"}

ROBE = pix.Mat(["T1", "T2", "T3", "T4"], line="T1", light=0.26, shadow=0.3)
LINEN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.3, shadow=0.3)
HOOD = pix.Mat(["T1", "T2", "T3", "T5"], line="T1", light=0.3, shadow=0.25)
SKIN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.3, shadow=0.3)
RUFF = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.4, shadow=0.2, side=False)
BRASS = pix.Mat(["W3", "W4", "W5", "W6"], line="W1", light=0.35, shadow=0.25)
BOOK = pix.Mat(["W1", "W2", "W2", "W3"], line="N1", light=0.3, shadow=0.2, side=False)
RIM = "F5"


def bell(c, hand, ang):
    """Bell hanging from the hand; ang in degrees, 0 = mouth down."""
    a = math.radians(ang)
    ux, uy = math.sin(a), math.cos(a)        # along the bell, handle to lip
    px_, py_ = uy, -ux                       # across
    hx, hy = hand
    handle = c.capsule((hx, hy), (hx + ux * 4, hy + uy * 4), 1.6, 1.6)
    top = (hx + ux * 4, hy + uy * 4)
    lip = (hx + ux * 15, hy + uy * 15)
    body = c.poly([(top[0] + px_ * 3.5, top[1] + py_ * 3.5), (top[0] - px_ * 3.5, top[1] - py_ * 3.5),
                   (lip[0] - px_ * 7.5, lip[1] - py_ * 7.5), (lip[0] + px_ * 7.5, lip[1] + py_ * 7.5)])
    body |= c.ellipse(top[0] + ux * 1.5, top[1] + uy * 1.5, 4.2, 4.2)
    rim_ = c.ellipse(lip[0], lip[1], 7.8, 2.2, rot=math.degrees(-a))
    return handle, body | rim_, lip


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(160, 112)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    lean = p.get("lean", 0.0)
    hem = p.get("hem", 0.0)
    pivot = (80, 108)

    def P(x, y):
        return pix.rot((x + dx, y + dy), pivot, lean)

    # rear arm with the hymn book held at the chest
    sh_b = P(76, 56)
    hb = P(*p.get("hand_b", (76, 66)))
    eb = ik(sh_b, hb, 9, 9, bend=1)
    f.add(c.capsule(sh_b, eb, 3.2, 2.8) | c.capsule(eb, hb, 2.8, 2.4), ROBE)
    # cassock: tall, flaring to a ragged dripping hem
    w = p.get("flare", 0.0)
    hem_pts = []
    n = 9
    for i in range(n + 1):
        x = 100 + w - (40 + 2 * w) * i / n
        y = 109 + (3 if i % 2 else 0) + math.sin(hem + i * 1.7) * 1.2
        hem_pts.append(P(x, y))
    cass = c.poly([P(71, 52), P(90, 52), P(95, 76)] + hem_pts + [P(64, 78)])
    f.add(cass, ROBE)
    # vertical folds
    for fx, top in ((70, 84), (78, 86), (87, 84), (94, 88)):
        f.over(c.line(P(fx, top), P(fx + (fx - 80) * 0.25 + math.sin(hem + fx) * 0.8, 106), 1.0) & cass, "T1")
        f.over(c.line(P(fx + 1, top + 2), P(fx + 1 + (fx - 80) * 0.25, 104), 1.0) & cass, "T3")
    # drips falling from the hem
    for k, (x0, ph) in enumerate(((66, 0.0), (82, 0.45), (97, 0.8))):
        t = (p.get("drip", 0.0) + ph) % 1.0
        x, y = P(x0, 110 + t * 6)
        if y < 111:
            f.px(int(x), int(y), "T5")
    # linen surplice over the cassock, torn lace hem
    sp = [P(70, 50), P(91, 50), P(94, 74)]
    for i in range(6):
        sp.append(P(94 - i * 5.2, 74 + (3 if i % 2 == 0 else 0)))
    sp.append(P(66, 73))
    surp = c.poly(sp)
    f.add(surp, LINEN)
    for fx in (74, 81, 88):
        f.over(c.line(P(fx, 58), P(fx + (fx - 80) * 0.2, 74), 1.0) & surp, "N4")
    # dripping hymn book held at the chest (rear hand)
    if p.get("book", True):
        f.add(c.poly([(hb[0] - 6, hb[1] - 4), (hb[0] + 3, hb[1] - 6), (hb[0] + 5, hb[1] + 2), (hb[0] - 4, hb[1] + 4)]), BOOK, shadow=0)
        f.over(c.rect(int(hb[0] - 4), int(hb[1] - 4), int(hb[0] + 3), int(hb[1] - 3)), "N6")
        f.add(c.ellipse(hb[0] + 4, hb[1] - 1, 2.2, 2.0), SKIN, shadow=0)
    # bone ruff at the throat
    f.add(c.ellipse(*P(81, 51), 10, 3.2), RUFF, shadow=1)
    for k in range(5):
        f.px(int(P(73 + k * 4, 52)[0]), int(P(0, 52)[1]), "N5")
    # pointed hood
    hx, hy = P(83, 40)
    tip = P(70 + p.get("tip", 0), 25)
    hood = c.ellipse(hx, hy, 10, 11.5) | c.poly([(hx - 9, hy - 2), tip, (hx + 2, hy - 11)]) | c.ellipse(hx - 2, hy + 8, 9, 4)
    f.add(hood, HOOD)
    # hollow face: void, two Ember eyes, open singing mouth
    fcx, fcy = hx + 4.5, hy + 1
    face = c.ellipse(fcx, fcy, 4.6, 7.0)
    f.over(face, "N1")
    f.over(c.ellipse(fcx - 0.5, fcy - 1, 3.4, 5.6) & face, "N1")
    f.px(int(fcx - 2), int(fcy - 2), "F3")
    f.px(int(fcx + 1), int(fcy - 2), "F3")
    mo = p.get("mouth", 0.3)
    f.over(c.ellipse(fcx - 0.5, fcy + 3, 1.0 + mo * 0.6, 0.6 + mo * 1.6) & face, "N3")
    f.over(c.ellipse(fcx - 0.5, fcy + 3, 0.5 + mo * 0.4, 0.3 + mo * 1.2) & face, "N1")
    # front arm and the bell
    sh_f = P(87, 56)
    hf = P(*p.get("hand_f", (99, 74)))
    ef = ik(sh_f, hf, 11, 11, bend=p.get("bend_f", -1))
    handle, bodym, lip = bell(c, hf, p.get("bell", 0.0))
    f.add(c.capsule(sh_f, ef, 3.4, 3.0) | c.capsule(ef, hf, 3.0, 2.6), ROBE)
    f.add(handle, BOOK, shadow=0)
    f.add(bodym, BRASS)
    f.add(c.ellipse(hf[0], hf[1], 2.6, 2.4), SKIN, shadow=0)
    # clapper
    f.px(int(lip[0]), int(lip[1]) + 1, "W1")
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "N7")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), "N8")
    if p.get("rings"):
        for r in p["rings"]:
            ring = c.ellipse(lip[0], lip[1], r, r * 0.55) & ~c.ellipse(lip[0], lip[1], r - 1, r * 0.55 - 1)
            f.post(ring, "T6")
    if glint_on:
        glint(f, int(lip[0] + 6), int(lip[1] - 1))
    return f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.35)


def frames():
    out = {}
    out["idle"] = [draw(dict(dy=d, hem=h, drip=k / 4, bell=b, hand_f=(99, 74 + d))) for k, (d, h, b) in
                   enumerate(((0, 0.0, 0), (-1, 1.5, 6), (-1, 3.0, 0), (0, 4.5, -6)))]
    out["move"] = [draw(dict(dy=(0, -1, -1, 0, -1, -1)[k], dx=(0, 1, 1, 0, 1, 1)[k] - 1, hem=k * 1.05, flare=(0, 2, 3, 2, 0, -1)[k],
                             lean=2, drip=k / 6, bell=-10 + 4 * math.sin(k), hand_f=(98, 72))) for k in range(6)]
    w0 = dict(hand_f=(94, 58), bell=-40, mouth=0.8, lean=-2, tip=-1)
    w1 = dict(hand_f=(88, 30), bend_f=1, bell=-160, mouth=1.4, lean=-5, tip=-2, dy=-1)
    w2 = dict(hand_f=(84, 24), bend_f=1, bell=-175, mouth=1.8, lean=-6, tip=-3, dy=-2)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(hand_f=(110, 46), bell=-110, mouth=2.0, lean=4, dx=2, sm=None)
    a1 = dict(hand_f=(114, 66), bell=-60, mouth=2.0, lean=6, dx=3, flare=2)
    a2 = dict(hand_f=(110, 76), bell=-10, mouth=1.6, lean=5, dx=3, flare=2, rings=[10, 16])
    a3 = dict(hand_f=(104, 76), bell=0, mouth=1.0, lean=3, dx=2, rings=[20, 26])
    out["attack"] = [draw(a0, sm=((86, 58), 38, 30, 260, 330)), draw(a1, sm=((86, 58), 40, 30, 300, 40)),
                     draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-4, lean=-8, hand_f=(96, 62), bell=30, mouth=1.6, hem=1.0)),
                   draw(dict(dx=-2, lean=-4, hand_f=(97, 68), bell=15, mouth=1.0, hem=2.0))]
    d = [draw(dict(dx=-3, lean=-8, hand_f=(96, 58), bell=40, mouth=2.0))]
    for k in range(1, 7):
        d.append(collapse(k))
    out["death"] = d
    return out


def collapse(k):
    """The cassock empties and folds to the floor; the bell drops and rolls."""
    if k <= 2:
        return draw(dict(dy=k * 6, lean=-6 - k * 4, hand_f=(98, 70 + k * 6), bell=60 + k * 20, mouth=1.6, flare=k * 3))
    f = pix.Frame(160, 112)
    c = f.c
    s = min(1.0, (k - 2) / 3)
    # heap of wet cloth, getting flatter
    hh = 22 - 10 * s
    heap = c.ellipse(80, 111 - hh * 0.5, 22 + 4 * s, hh * 0.6) | c.ellipse(70, 111 - hh * 0.35, 14, hh * 0.45)
    f.add(heap, ROBE)
    f.add(c.ellipse(86, 111 - hh * 0.7, 13 + 3 * s, hh * 0.32) & ~c.ellipse(86, 111 - hh * 0.95, 13, hh * 0.2), LINEN, shadow=0)
    # empty hood flopped on top
    hx, hy = 66 - 2 * s, 111 - hh - 3 + 3 * s
    f.add(c.ellipse(hx, hy, 8, 5.5) | c.poly([(hx - 7, hy), (hx - 15, hy + 3), (hx - 6, hy + 4)]), HOOD)
    f.over(c.ellipse(hx + 3, hy + 1, 3, 2.4), "N1")
    # bell on its side, rolled away
    bx = 108 + 8 * s
    _, bm, _ = bell(c, (bx, 103), -90 + 20 * math.sin(k))
    f.add(bm, BRASS)
    return f.render(rim_key=RIM, rim_top=0.55, rim_side=0.35)
