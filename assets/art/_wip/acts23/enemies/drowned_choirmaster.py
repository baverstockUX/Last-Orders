"""The Drowned Choirmaster (Act 2 boss, 176 px; conducts with a baton).

A drowned old choirmaster in a sodden Drowned Teal cope with a tarnished
brass orphrey band down its edges, a grey alb showing between, a tall stiff
collar rising behind his head like a chapel arch (Act 2's tall arches), a
gaunt drowned face (cold grey skin, Ember eyes, singing mouth), a long weed
beard (Moss) and lank hair. Front hand: a bone baton. Rear hand: raised,
open, conducting. Boss: Drowned Teal T6 rim, 2 px.
Tell: both arms rise, baton high, mouth wide; frame 4 glints on the baton
tip. Attack: the baton cuts down and forward (Crescendo).
"""
import math

import pix
from enemies.rig import ik, glint, smear, tube

SPEC = {"cell": (320, 224), "anchor": [160, 223], "tier": "boss", "ramp": "T", "prefix": "boss_drowned-choirmaster"}

COPE = pix.Mat(["T1", "T2", "T3", "T4"], line="T1", light=0.24, shadow=0.3)
BAND = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.3, shadow=0.25, side=False)
WEED = pix.Mat(["L1", "L1", "L2", "L2"], line="N1", light=0.3, shadow=0.0, hl=False, side=False)
ALB = pix.Mat(["N3", "N4", "N5", "N6"], line="N2", light=0.3, shadow=0.3)
COLLAR = pix.Mat(["T1", "T2", "T3", "T5"], line="T1", light=0.3, shadow=0.2)
SKIN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.3, shadow=0.3)
BEARD = pix.Mat(["L1", "L1", "L2", "L3"], line="N1", light=0.3, shadow=0.0, side=False)
HAIR = pix.Mat(["T1", "T1", "T2", "T3"], line="T1", light=0.25, shadow=0.0, hl=False, side=False)
BONE = pix.Mat(["N6", "N7", "N8", "N8"], line="N4", light=0.4, shadow=0.1, side=False)
RIM = "T6"


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(320, 224)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    lean = p.get("lean", 0.0)
    sway = p.get("sway", 0.0)
    pivot = (160, 220)

    def P(x, y):
        return pix.rot((x + dx, y + dy), pivot, lean)

    # lank hair hanging behind the head
    hair = c.empty()
    for k, (x0, x1) in enumerate(((150, 140), (155, 147), (160, 155))):
        hair |= tube(c, [P(x0 + 4, 60), P(x0 - 2, 80), P(x1 + sway, 100 + k * 4), P(x1 - 3 + sway * 1.5, 116 + k * 6)], 5.0, 1.2)[0]
    f.add(hair, HAIR, shadow=0, rim=False)
    # tall collar arch behind the head
    acx, acy = P(160, 76)
    arch = (c.ellipse(acx, acy, 27, 38) & ~c.ellipse(acx + 2, acy + 6, 19, 30)) & (c.Y < acy + 22)
    f.add(arch, COLLAR, shadow=0)
    # rear arm (raised, conducting)
    sh_b = P(144, 102)
    hb = P(*p.get("hand_b", (128, 90)))
    eb = ik(sh_b, hb, 22, 22, bend=p.get("bend_b", -1))
    f.add(c.capsule(sh_b, eb, 7.5, 6.0) | c.capsule(eb, hb, 6.0, 4.6), COPE)
    f.add(c.ellipse(hb[0], hb[1], 5.0, 4.4) | c.capsule(hb, (hb[0] - 4, hb[1] - 8), 1.6, 1.2) |
          c.capsule(hb, (hb[0] - 1, hb[1] - 9), 1.6, 1.2) | c.capsule(hb, (hb[0] + 3, hb[1] - 8), 1.6, 1.2), SKIN, shadow=0)
    # cope: shoulders to a wide ragged dripping hem, folds swaying
    hem = []
    n = 12
    for i in range(n + 1):
        x = 214 + sway - (110 + 2 * sway) * i / n
        y = 219 + (3 if i % 2 else 0) + math.sin(p.get("hem", 0.0) + i * 1.3) * 1.5
        hem.append(P(x, y))
    cope = c.poly([P(136, 98), P(150, 90), P(174, 90), P(188, 98), P(198, 140)] + hem + [P(118, 150)])
    f.add(cope, COPE)
    # alb showing down the middle
    alb = c.poly([P(154, 96), P(172, 96), P(184, 219), P(144, 219)])
    f.add(alb, ALB, shadow=3)
    # brass orphrey bands on the cope edges
    bands = c.line(P(154, 96), P(144, 219), 4.0) | c.line(P(172, 96), P(184, 219), 4.0)
    f.add(bands, BAND, shadow=0)
    for y in range(110, 214, 14):
        f.over(c.ellipse(*P(149 - (y - 96) * 0.08, y), 1.6, 1.6) | c.ellipse(*P(178 + (y - 96) * 0.1, y), 1.6, 1.6), "W5")
    # weed tatters caught on the hem and the shoulders
    weed = c.empty()
    for x0, y0, L in ((122, 208, 12), (170, 214, 9), (204, 206, 13), (138, 100, 16), (184, 102, 14)):
        weed |= tube(c, [P(x0, y0), P(x0 - 2 + sway * 0.4, y0 + L * 0.5), P(x0 + 1 + sway * 0.8, y0 + L)], 2.2, 0.8)[0]
    f.add(weed, WEED, shadow=0, rim=False)
    # folds on the cope
    for fx, top in ((124, 150), (134, 130), (194, 150), (204, 170)):
        f.over(c.line(P(fx, top), P(fx + (fx - 160) * 0.15 + sway * 0.5, 214), 1.2) & cope & ~alb, "T1")
    # drips under the hem
    for x0, ph in ((116, 0.0), (150, 0.35), (186, 0.7), (206, 0.15)):
        t = (p.get("drip", 0.0) + ph) % 1.0
        x, y = P(x0, 221 + t * 4)
        if y < 223:
            f.px(int(x), int(y), "T5")
    # barnacles on the shoulders
    for bx, by in ((140, 98), (145, 94), (180, 95), (186, 99)):
        f.over(c.ellipse(*P(bx, by), 1.6, 1.4), "N6")
        f.px(int(P(bx, by)[0]), int(P(bx, by)[1]), "N4")
    # head: gaunt, drowned
    hx, hy = P(166, 66)
    head = c.ellipse(hx, hy, 12, 15) | c.ellipse(hx + 6, hy + 6, 7, 8)
    f.add(head, SKIN)
    f.over(c.ellipse(hx + 7, hy + 4, 4, 2.2) & head, "N4")           # sunken cheek
    f.over(c.ellipse(hx + 6, hy - 3, 4.0, 2.4) & head, "N3")         # brow shadow
    f.px(int(hx + 7), int(hy - 3), "F3")
    f.px(int(hx + 8), int(hy - 3), "F3")
    f.over(c.rect(int(hx + 1), int(hy - 13), int(hx + 9), int(hy - 11)) & head, "N7")  # bald crown light
    # weed beard, S-curving down the chest
    mo = p.get("mouth", 0.4)
    beard_pts = [P(hx - dx + 9, hy - dy + 11), P(hx - dx + 4 + sway, hy - dy + 26), P(hx - dx + 10 + sway * 1.5, hy - dy + 40),
                 P(hx - dx + 4 + sway * 2, hy - dy + 56)]
    beard = tube(c, beard_pts, 7.5, 1.5)[0] | tube(c, [P(hx - dx + 4, hy - dy + 12), P(hx - dx, hy - dy + 28), P(hx - dx + 2 + sway, hy - dy + 44)], 5, 1.2)[0]
    f.add(beard, BEARD, shadow=0, rim=False)
    # mouth (above the beard)
    f.over(c.ellipse(hx + 9, hy + 8, 1.6 + mo * 0.8, 0.8 + mo * 2.2), "N1")
    # front arm with the baton
    sh_f = P(178, 104)
    hf = P(*p.get("hand_f", (200, 140)))
    ef = ik(sh_f, hf, 22, 22, bend=p.get("bend_f", 1))
    ang = math.radians(p.get("baton", -40))
    tip = (hf[0] + math.cos(ang) * 30, hf[1] + math.sin(ang) * 30)
    f.add(c.line(hf, tip, 2.2) | c.ellipse(tip[0], tip[1], 1.4, 1.4), BONE, shadow=0)
    f.add(c.capsule(sh_f, ef, 8.0, 6.5) | c.capsule(ef, hf, 6.5, 5.0), COPE)
    f.add(c.ellipse(ef[0], ef[1], 6.0, 5.0) & ~c.ellipse(ef[0], ef[1] - 3, 6, 4), BAND, shadow=0)  # brass cuff seam
    f.add(c.ellipse(hf[0], hf[1], 5.0, 4.6), SKIN, shadow=0)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "T5")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 3, sm[1] - 3), "T6")
    if glint_on:
        glint(f, int(tip[0]), int(tip[1]))
    return f.render(rim_key=RIM, rim_px=2, flash=flash, rim_top=0.5, rim_side=0.32)


def frames():
    out = {}
    beats = [((128, 90), (200, 140), -40), ((124, 96), (204, 134), -55), ((132, 100), (200, 128), -65), ((136, 92), (196, 136), -50),
             ((130, 84), (200, 142), -35), ((124, 88), (206, 138), -45), ((130, 96), (202, 132), -60), ((134, 92), (198, 138), -45)]
    out["idle"] = [draw(dict(dy=(0, -1, -2, -2, -1, 0, 0, 0)[k], sway=2 * math.sin(k * math.pi / 4), hem=k * 0.8, drip=k / 8,
                             hand_b=hb, hand_f=hf, baton=bt, mouth=0.4 + 0.3 * math.sin(k))) for k, (hb, hf, bt) in enumerate(beats)]
    out["move"] = [draw(dict(dy=(0, -1, -2, -1, 0, -1)[k], dx=-1 + (k % 3), lean=3, sway=3 * math.sin(k * 1.05), hem=k * 1.05,
                             drip=k / 6, hand_b=(132, 110), hand_f=(198, 146), baton=-20)) for k in range(6)]
    w0 = dict(hand_b=(124, 72), hand_f=(196, 108), baton=-80, mouth=1.0, lean=-2)
    w1 = dict(hand_b=(120, 52), hand_f=(186, 62), bend_f=-1, baton=-110, mouth=1.8, lean=-4, dy=-2)
    w2 = dict(hand_b=(118, 46), hand_f=(184, 54), bend_f=-1, baton=-120, mouth=2.4, lean=-5, dy=-3)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(hand_b=(130, 80), hand_f=(214, 86), baton=-30, mouth=2.4, lean=4, dx=3)
    a1 = dict(hand_b=(136, 112), hand_f=(222, 130), baton=40, mouth=2.0, lean=7, dx=5)
    a2 = dict(hand_b=(138, 124), hand_f=(214, 150), baton=70, mouth=1.4, lean=6, dx=5)
    a3 = dict(hand_b=(136, 116), hand_f=(208, 148), baton=60, mouth=0.8, lean=4, dx=3)
    out["attack"] = [draw(a0, sm=((180, 104), 66, 54, 280, 350)), draw(a1, sm=((180, 104), 68, 54, 300, 60)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-6, lean=-7, hand_b=(122, 104), hand_f=(196, 120), baton=-90, mouth=2.0, sway=-3)),
                   draw(dict(dx=-3, lean=-3, hand_b=(126, 98), hand_f=(198, 132), baton=-60, mouth=1.2, sway=-1))]
    d = [draw(dict(dx=-5, lean=-8, hand_b=(116, 70), hand_f=(200, 96), baton=-100, mouth=2.6))]
    for k in range(1, 8):
        d.append(sink(k))
    out["death"] = d
    return out


def sink(k):
    """He sags to his knees and the cope pools; the collar arch stands last."""
    if k <= 3:
        return draw(dict(dy=k * 14, lean=-4 + k * 3, hand_b=(132, 110 + k * 14), hand_f=(198, 150 + k * 12),
                         baton=40 + k * 15, mouth=2.0 - k * 0.4, sway=-2, hem=k))
    f = pix.Frame(320, 224)
    c = f.c
    s = min(1.0, (k - 3) / 3)
    hh = 40 - 26 * s
    pool = c.ellipse(160, 222 - hh * 0.5, 54 + 10 * s, hh * 0.55) | c.ellipse(132, 222 - hh * 0.3, 30, hh * 0.4)
    f.add(pool, COPE)
    f.add(c.line((150, 222 - hh * 0.9), (140, 222), 5) | c.line((176, 222 - hh * 0.9), (186, 222), 5), BAND, shadow=0)
    # slumped collar arch and head
    acx, acy = 150 - 6 * s, 222 - hh - 10 + 8 * s
    f.add((c.ellipse(acx, acy, 20, 16) & ~c.ellipse(acx + 2, acy + 4, 14, 12)) & (c.Y < acy + 6), COLLAR, shadow=0)
    if s < 1.0:
        f.add(c.ellipse(acx + 4, acy + 4, 9, 8), SKIN)
        f.add(tube(c, [(acx + 8, acy + 10), (acx + 20, acy + 14), (acx + 30, acy + 14)], 5, 1.4)[0], BEARD, shadow=0, rim=False)
    # baton on the floor
    f.add(c.line((196, 220), (226, 217), 2.2), BONE, shadow=0)
    return f.render(rim_key=RIM, rim_px=2, rim_top=0.5, rim_side=0.32)
