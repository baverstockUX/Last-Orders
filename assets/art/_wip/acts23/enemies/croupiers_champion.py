"""The Croupier's Champion (Act 3 boss, 160 px; Deal and Cut).

The House's enforcer: a tall, broad duellist in a Velvet tailcoat with gold
diamond epaulettes and a brass waistcoat, a bone domino mask with an Ember
eye under a velvet croupier's eyeshade, a croupier's rake forged into a long
T-bladed polearm in the front hand and a fan of three cards in the rear
hand. Act 3 shapes: triangles, diamonds, symmetry. Boss: Velvet V6 rim, 2 px.
Tell (Cut): he drops low and draws the rake back; frame 4 glints on the
blade. Attack: a long forward cut.
"""
import math

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (320, 224), "anchor": [160, 223], "tier": "boss", "ramp": "V", "prefix": "boss_croupiers-champion"}

COAT = pix.Mat(["V1", "V2", "V3", "V4"], line="V1", light=0.26, shadow=0.3)
TROUS = pix.Mat(["N1", "N2", "N3", "N4"], line="N1", light=0.3, shadow=0.3)
VEST = pix.Mat(["W2", "W3", "W4", "W5"], line="W1", light=0.3, shadow=0.3)
GOLD = pix.Mat(["W4", "W5", "F5", "F6"], line="W2", light=0.4, shadow=0.2, side=False)
MASK = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.35, shadow=0.25)
SHIRT = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.35, shadow=0.25, side=False)
SHADE = pix.Mat(["V2", "V3", "V4", "V5"], line="V1", light=0.35, shadow=0.2, side=False)
POLE = pix.Mat(["W1", "W2", "W3", "W3"], line="N1", light=0.3, shadow=0.1, side=False)
STEEL = pix.Mat(["N4", "N6", "N7", "N8"], line="N2", light=0.45, shadow=0.1, side=False)
CARD = pix.Mat(["N6", "N7", "N8", "N8"], line="N3", light=0.4, shadow=0.0, side=False)
RIM = "V6"


def card_fan(f, c, hand, spread, base_ang):
    for k in (-1, 0, 1):
        a = math.radians(base_ang + k * spread)
        ux, uy = math.cos(a), math.sin(a)
        vx, vy = -uy, ux
        cx, cy = hand[0] + ux * 9, hand[1] + uy * 9
        m = c.poly([(cx - ux * 8 - vx * 5, cy - uy * 8 - vy * 5), (cx + ux * 8 - vx * 5, cy + uy * 8 - vy * 5),
                    (cx + ux * 8 + vx * 5, cy + uy * 8 + vy * 5), (cx - ux * 8 + vx * 5, cy - uy * 8 + vy * 5)])
        f.add(m, CARD, shadow=0, rim=False)
        f.over(c.poly([(cx, cy - 2.4), (cx + 1.8, cy), (cx, cy + 2.4), (cx - 1.8, cy)]), "V4")


def rake(f, c, hand, ang, length=74):
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
    butt = (hand[0] - ux * 22, hand[1] - uy * 22)
    head = (hand[0] + ux * length, hand[1] + uy * length)
    f.add(c.line(butt, head, 3.2), POLE, shadow=0)
    # T blade: a flat crossbar with a pointed edge (Act 3 triangle)
    blade = c.poly([(head[0] - vx * 13, head[1] - vy * 13), (head[0] + vx * 13, head[1] + vy * 13),
                    (head[0] + vx * 10 + ux * 5, head[1] + vy * 10 + uy * 5), (head[0] + ux * 9, head[1] + uy * 9),
                    (head[0] - vx * 10 + ux * 5, head[1] - vy * 10 + uy * 5)])
    f.add(blade, STEEL, shadow=0)
    f.over(c.ellipse(head[0], head[1], 2.2, 2.2), "W5")
    return (head[0] + ux * 9, head[1] + uy * 9)


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(320, 224)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    lean = p.get("lean", 0.0)
    crouch = p.get("crouch", 0.0)
    pivot = (160, 220)

    def P(x, y):
        return pix.rot((x + dx, y + dy + crouch * (220 - y) / 160 * 0.0 + (crouch if y < 150 else crouch * (220 - y) / 70)), pivot, lean)

    step = p.get("step", 0.0)
    # rear arm with the card fan
    sh_b = P(144, 100)
    hb = P(*p.get("hand_b", (128, 140)))
    eb = ik(sh_b, hb, 22, 22, bend=1)
    f.add(c.capsule(sh_b, eb, 7.0, 6.0) | c.capsule(eb, hb, 6.0, 5.0), COAT)
    card_fan(f, c, hb, p.get("spread", 14), p.get("fan_ang", -120))
    f.add(c.ellipse(hb[0], hb[1], 4.6, 4.2), MASK, shadow=0)
    # legs (rear then front)
    for side, hipx, footx in ((-1, 150, 146), (1, 170, 176)):
        hip = P(hipx, 150)
        foot = (footx + side * step * 14 + dx + (p.get("lunge", 0) if side > 0 else 0), 218)
        knee = ik(hip, foot, 36, 36, bend=-1)
        f.add(c.capsule(hip, knee, 8.0, 7.0) | c.capsule(knee, foot, 7.0, 5.5), TROUS)
        f.add(c.poly([(foot[0] - 7, foot[1] - 4), (foot[0] + 13, foot[1] + 1), (foot[0] + 12, foot[1] + 4), (foot[0] - 7, foot[1] + 4)]), TROUS, shadow=0)
    # tailcoat: broad shoulders, tapering waist, two pointed tails
    coat = c.poly([P(134, 96), P(186, 96), P(182, 140), P(180, 150), P(172, 156), P(148, 156), P(140, 150), P(138, 140)])
    tails = c.poly([P(140, 146), P(150, 150), P(146, 196 + p.get("tail", 0)), P(134, 180 + p.get("tail", 0))])
    f.add(coat | tails, COAT)
    # brass waistcoat with diamond pattern and the shirt front
    vest = c.poly([P(152, 100), P(172, 100), P(172, 148), P(162, 156), P(152, 148)])
    f.add(vest, VEST)
    for k in range(4):
        x, y = P(162, 112 + k * 10)
        f.over(c.poly([(x, y - 3), (x + 2.5, y), (x, y + 3), (x - 2.5, y)]), "W2")
    f.add(c.poly([P(156, 96), P(168, 96), P(162, 112)]), SHIRT, shadow=0)
    # lapels (triangles) and gold diamond epaulettes with tassels
    f.add(c.poly([P(150, 98), P(156, 98), P(158, 130), P(150, 116)]) | c.poly([P(168, 98), P(174, 98), P(174, 116), P(166, 130)]), COAT, shadow=0)
    for ex in (138, 182):
        x, y = P(ex, 98)
        f.add(c.poly([(x - 9, y), (x, y - 5), (x + 9, y), (x, y + 5)]), GOLD, shadow=0)
        for t in (-5, 0, 5):
            f.over(c.line((x + t, y + 4), (x + t, y + 10), 1.0), "W4")
    # head: domino mask, eyeshade, slicked hair
    hx, hy = P(164, 80)
    f.add(c.capsule((hx - 1, hy + 6), P(162, 98), 5.5, 6.0), SHIRT, shadow=0)  # neck and stock
    f.add(c.ellipse(hx, hy, 11, 13), MASK)
    f.add(c.ellipse(hx - 6, hy - 3, 6, 9) & (c.X < hx - 2), TROUS, shadow=0, rim=False)  # slicked hair at the back
    f.over(c.poly([(hx + 1, hy - 4), (hx + 12, hy - 4), (hx + 12, hy - 1), (hx + 7, hy), (hx + 1, hy - 1)]) & c.ellipse(hx, hy, 11, 13), "N1")  # domino
    f.px(int(hx + 7), int(hy - 3), "F3")
    f.px(int(hx + 8), int(hy - 3), "F3")
    f.over(c.line((hx + 3, hy + 7), (hx + 9, hy + 6), 1.0), "N4")
    shade = c.poly([(hx - 12, hy - 11), (hx + 10, hy - 11), (hx + 20, hy - 5), (hx - 10, hy - 6)])
    f.add(shade, SHADE, shadow=0)
    f.over(c.line((hx - 12, hy - 11), (hx + 10, hy - 11), 1.0), "W5")
    # front arm and the rake polearm
    sh_f = P(180, 102)
    hf = P(*p.get("hand_f", (196, 140)))
    ef = ik(sh_f, hf, 22, 22, bend=p.get("bend_f", -1))
    tip = rake(f, c, hf, p.get("rake", -80), p.get("rake_len", 74))
    f.add(c.capsule(sh_f, ef, 7.5, 6.5) | c.capsule(ef, hf, 6.5, 5.5), COAT)
    f.add(c.ellipse(ef[0], ef[1] + 1, 5, 3) & ~c.ellipse(ef[0], ef[1] - 2, 5, 3), GOLD, shadow=0)
    f.add(c.ellipse(hf[0], hf[1], 5.0, 4.6), MASK, shadow=0)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "V5")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 3, sm[1] - 3), "V6")
    if glint_on:
        glint(f, int(tip[0]), int(tip[1]))
    return f.render(rim_key=RIM, rim_px=2, flash=flash, rim_top=0.5, rim_side=0.32)


def frames():
    out = {}
    out["idle"] = [draw(dict(dy=(0, 0, 1, 1, 2, 1, 1, 0)[k], hand_f=(196, 140 + (0, 0, 1, 1, 2, 1, 1, 0)[k]),
                             spread=12 + 3 * math.sin(k * math.pi / 4), rake=-82 + math.sin(k * math.pi / 4))) for k in range(8)]
    out["move"] = [draw(dict(step=math.sin(k * math.pi / 3), dy=-2 * abs(math.sin(k * math.pi / 3)), lean=3, tail=2 * math.cos(k * math.pi / 3),
                             rake=-60, hand_f=(198, 134), spread=10)) for k in range(6)]
    w0 = dict(crouch=4, lean=-3, hand_f=(186, 136), rake=-160, rake_len=70, hand_b=(132, 118), fan_ang=-100, spread=16)
    w1 = dict(crouch=10, lean=-6, hand_f=(172, 140), rake=-175, rake_len=70, hand_b=(130, 104), fan_ang=-90, spread=20, step=0.4)
    w2 = dict(crouch=14, lean=-7, hand_f=(168, 142), rake=-178, rake_len=70, hand_b=(130, 100), fan_ang=-90, spread=22, step=0.5)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(crouch=8, lean=8, dx=10, hand_f=(214, 128), rake=-20, hand_b=(132, 132), fan_ang=-140, lunge=20, step=0.6, speed=True)
    a1 = dict(crouch=10, lean=12, dx=18, hand_f=(226, 140), rake=8, hand_b=(130, 136), fan_ang=-150, lunge=28, step=0.7, speed=True)
    a2 = dict(crouch=10, lean=10, dx=18, hand_f=(222, 146), rake=14, hand_b=(132, 140), fan_ang=-150, lunge=28, step=0.7)
    a3 = dict(crouch=6, lean=6, dx=12, hand_f=(212, 146), rake=0, hand_b=(132, 140), fan_ang=-130, lunge=18, step=0.5)
    out["attack"] = [draw(a0, sm=((190, 120), 98, 84, 300, 20)), draw(a1, sm=((196, 120), 104, 88, 330, 40)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-8, lean=-8, hand_f=(190, 128), rake=-110, hand_b=(124, 128), spread=24)),
                   draw(dict(dx=-4, lean=-4, hand_f=(194, 134), rake=-95, hand_b=(126, 134), spread=18))]
    d = [draw(dict(dx=-6, lean=-10, hand_f=(188, 122), rake=-120, hand_b=(120, 120), spread=30))]
    for k in range(1, 8):
        d.append(kneel(k))
    out["death"] = d
    return out


def kneel(k):
    """Down on one knee, the rake drops, the cards scatter; he falls forward."""
    if k <= 3:
        return draw(dict(crouch=12 + k * 10, lean=4 + k * 4, hand_f=(204, 160 + k * 12), rake=-40 + k * 40, hand_b=(136, 150 + k * 10),
                         fan_ang=-60 + k * 30, spread=30 + k * 6, step=0.3))
    f = pix.Frame(320, 224)
    c = f.c
    s = min(1.0, (k - 3) / 3)
    # body face down along the floor
    f.add(c.poly([(116, 212), (176, 206), (196, 214), (176, 222), (116, 222)]), COAT)
    f.add(c.capsule((116, 216), (82, 218), 7, 6) | c.capsule((118, 220), (86, 222), 7, 6), TROUS)
    f.add(c.ellipse(204, 214, 11, 8), MASK)
    f.over(c.rect(198, 210, 214, 213), "N1")
    f.add(c.poly([(196, 204), (216, 206), (220, 210), (194, 208)]), SHADE, shadow=0)
    # rake on the floor, cards scattered
    f.add(c.line((150, 219), (250, 216), 3.0), POLE, shadow=0)
    f.add(c.poly([(250, 206), (258, 214), (250, 222), (247, 214)]), STEEL, shadow=0)
    for i, (x, y) in enumerate(((228 + 10 * s, 220), (262 + 6 * s, 221), (100 - 8 * s, 221))):
        f.add(c.rect(x - 6, y - 2, x + 6, y + 1), CARD, shadow=0, rim=False)
        f.px(int(x), int(y - 1), "V4")
    return f.render(rim_key=RIM, rim_px=2, rim_top=0.5, rim_side=0.32)
