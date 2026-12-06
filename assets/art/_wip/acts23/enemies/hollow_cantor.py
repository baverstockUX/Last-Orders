"""Hollow Cantor (Act 2 elite, 76 px; the Drowned Choir's lead voice).

A drowned chorister in a sodden Drowned Teal cassock under a torn linen
surplice, a pointed hood over a hollow face (a void with two Ember eyes and
an open singing mouth), a bone ruff at the throat, a dripping hymn book in
the rear hand and a brass hand-bell in the front hand. Tall verticals and a
ragged dripping hem (Act 2 shapes). Elite: Gold F5 rim.
Toll tell: the bell rises overhead and the mouth opens; frame 4 glints on
the bell lip. Attack: the bell tolls down and forward in a long arc.

Round 3 (critics A and B, round 1): 80 px hood tip to hem (the elite
ceiling), a pewter bell (N5 to N7 with a Ice glint) and a sodden teal hymn
book so Act 2 has no warm pixels, the cassock lifted a step with T4 on the
hood crown and shoulders, four distinct idle poses, a walk whose hem swings
with each step, one smear frame, and a death where the empty cassock sags,
folds and settles as a heap with the hood on top and the bell rolled clear
(about 40% of the standing height).
"""
import math

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (160, 112), "anchor": [80, 111], "tier": "elite", "ramp": "T", "prefix": "enemy_hollow-cantor", "ground": True}

ROBE = pix.Mat(["T2", "T3", "T4", "T5"], line="T2", light=0.3, shadow=0.26)
LINEN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.3, shadow=0.3)
HOOD = pix.Mat(["T2", "T3", "T4", "T5"], line="T2", light=0.34, shadow=0.22)
SKIN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.3, shadow=0.3)
RUFF = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.4, shadow=0.2, side=False)
BELL = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.35, shadow=0.25)
BOOK = pix.Mat(["T1", "T2", "T2", "T3"], line="T1", light=0.3, shadow=0.2, side=False)
SCALE = 0.905  # 88 px wave 2 figure to the 80 px elite ceiling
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
    sc = SCALE * p.get("sag", 1.0)

    def P(x, y):
        return pix.rot((x + dx, 111 - (111 - y - dy) * sc), pivot, lean)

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
    hood = c.ellipse(hx, hy, 9.5, 10.5) | c.poly([(hx - 9, hy - 2), tip, (hx + 2, hy - 10)]) | c.ellipse(hx - 2, hy + 7, 9, 4)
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
    f.add(bodym, BELL)
    f.add(c.ellipse(hf[0], hf[1], 2.6, 2.4), SKIN, shadow=0)
    # clapper
    f.px(int(lip[0]), int(lip[1]) + 1, "N2")
    f.px(int(lip[0]) - 3, int(lip[1]) - 2, "C6")
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "N7")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), "N8")
    if p.get("rings"):
        for r in p["rings"]:
            ring = c.ellipse(lip[0], lip[1], r, r * 0.55) & ~c.ellipse(lip[0], lip[1], r - 1, r * 0.55 - 1)
            f.post(ring, "T6")
    if glint_on:
        glint(f, int(lip[0] + 6), int(lip[1] - 1), size=3)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.35)


def frames():
    out = {}
    out["idle"] = [draw(dict(dy=d, hem=h, drip=k / 4, bell=b, hand_f=(99 + hx_, 74 + d), hand_b=(76, 66 + hb_), mouth=mo, tip=tp))
                   for k, (d, h, b, hx_, hb_, mo, tp) in
                   enumerate(((0, 0.0, 0, 0, 0, 0.3, 0), (-1, 1.5, 7, 1, -1, 0.5, -1), (-2, 3.0, 2, 0, -1, 0.7, -2), (-1, 4.5, -6, -1, 0, 0.5, -1)))]
    # walk: contact, down, passing, contact, down, passing; the hem swings
    # 2 px with each step and the body rises on the passing frames
    walk = ((0, 0, 3, 0.0), (1, 1, 1, 0.9), (-1, 2, -1, 1.8), (0, 3, -3, 2.7), (1, 4, -1, 3.6), (-1, 5, 1, 4.5))
    out["move"] = [draw(dict(dy=bob, dx=-1, hem=hm, flare=fl, lean=2, drip=k / 6, bell=-10 + 6 * math.sin(k * math.pi / 3),
                             hand_f=(98, 72 + bob), mouth=0.3)) for (bob, k, fl, hm) in walk]
    w0 = dict(hand_f=(94, 58), bell=-40, mouth=0.8, lean=-2, tip=-1)
    w1 = dict(hand_f=(88, 30), bend_f=1, bell=-160, mouth=1.4, lean=-5, tip=-2, dy=-1)
    w2 = dict(hand_f=(84, 24), bend_f=1, bell=-175, mouth=1.8, lean=-6, tip=-3, dy=-2)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(hand_f=(104, 36), bend_f=1, bell=-140, mouth=2.0, lean=2, dx=1)
    a1 = dict(hand_f=(114, 66), bell=-60, mouth=2.0, lean=6, dx=3, flare=2)
    a2 = dict(hand_f=(110, 76), bell=-10, mouth=1.6, lean=5, dx=3, flare=2, rings=[10, 16])
    a3 = dict(hand_f=(104, 76), bell=0, mouth=1.0, lean=3, dx=2, rings=[20, 26])
    out["attack"] = [draw(a0), draw(a1, sm=((86, 58), 40, 30, 280, 40)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-4, lean=-8, hand_f=(96, 62), bell=30, mouth=1.6, hem=1.0)),
                   draw(dict(dx=-2, lean=-4, hand_f=(97, 68), bell=15, mouth=1.0, hem=2.0))]
    d = [draw(dict(dx=-3, lean=-8, hand_f=(96, 58), bell=40, mouth=2.0))]
    # the empty cassock sags (the figure loses its body, so it shortens
    # from within), the hood tips, the bell drops; then a heap
    d.append(draw(dict(dx=-3, sag=0.86, lean=-10, hand_f=(96, 72), bell=70, mouth=1.8, flare=3, hem=1.0)))
    d.append(draw(dict(dx=-3, sag=0.72, lean=-14, hand_f=(94, 86), bell=100, mouth=1.4, flare=6, hem=2.0, book=False)))
    for k in range(3, 7):
        d.append(collapse(k))
    out["death"] = d
    return out


def collapse(k):
    """A heap of wet cloth with the empty hood slumped over its front; the
    bell lies on its side, rolled clear of the heap with a gap of floor
    between them (never attached to the hood)."""
    f = pix.Frame(160, 112)
    c = f.c
    hh = {3: 40, 4: 33, 5: 30, 6: 29}[k]
    spread = {3: 0, 4: 3, 5: 5, 6: 6}[k]
    heap = c.ellipse(80, 111 - hh * 0.42, 20 + spread, hh * 0.45) | c.ellipse(68 - spread * 0.5, 111 - hh * 0.25, 14, hh * 0.28)
    heap |= c.rect(60 - spread, 104, 100 + spread, 111)
    f.add(heap, ROBE)
    # the torn surplice hem shows only as a ragged pale band at the floor
    lace = c.rect(0, 0, 0, 0) & ~heap
    for i, fx in enumerate(range(63 - spread, 99 + spread, 3)):
        top = 103 + (i * 7 + k) % 3
        lace |= c.poly([(fx, top), (fx + 3, top + 1 + (i % 2)), (fx + 3, 108), (fx, 108)])
    lace &= heap
    f.add(lace, LINEN, shadow=0)
    for fx in (66, 76, 88, 96):
        f.over(c.line((fx, 111 - hh * 0.62), (fx + 2, 104), 1.0) & heap, "T2")
    # the empty hood slumped forward over the top: a flattened cone whose
    # point trails down the back of the heap; its opening is a thin dark
    # crescent facing the floor on the right
    hx, hy = 84 + spread * 0.5, 111 - hh + 6
    hood = c.ellipse(hx, hy, 10.5, 5.0) | c.poly([(hx - 8, hy - 2), (hx - 19, hy + 6 + (k - 3)), (hx - 7, hy + 4)])
    f.add(hood, HOOD)
    f.over(c.ellipse(hx + 7, hy + 3, 3.2, 1.6) & hood, "N1")
    # bell on its side, mouth to the right, rolled clear of the heap
    bx = 108 + spread * 2
    _, bm, lip = bell(c, (bx, 103), 90)
    f.add(bm, BELL)
    f.px(int(lip[0]) - 1, int(lip[1]) + 1, "N2")
    return f.render(rim_key=RIM, rim_top=0.55, rim_side=0.35)
