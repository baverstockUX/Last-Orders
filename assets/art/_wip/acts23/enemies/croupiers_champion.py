"""The Croupier's Champion (Act 3 boss, 160 px; Deal and Cut).

The House's enforcer: a tall, broad duellist in a Velvet tailcoat with gold
diamond epaulettes and a brass waistcoat, a bone domino mask with an Ember
eye on a grey face under a velvet croupier's eyeshade, a croupier's rake
forged into a long T-headed polearm in the front hand and a fan of three
cards in the rear hand. Act 3 shapes: triangles, diamonds, symmetry. Boss:
Velvet V6 rim, 2 px.
Tell (Cut): he drops low and draws the rake back; frame 4 glints on the
rake head. Attack: a long forward cut.

Round 3 (critics A and B, round 1): the tailcoat lifted a step (V3 body,
V4 lit planes, V5 highlights) with silk lapels and the V6 rim carried down
the outer sleeves and the coat's leading edge; trousers lifted to N2/N3
with a 1 px N4 lit edge down the front of each leg so they no longer melt
into the floor; four hanging tines under the rake head so it reads as a
rake rather than a pickaxe; the domino mask in Bone on a grey face; eight
distinct idle frames; a walk with true passing poses; one smear frame; a
boss-sized tell glint; and a death that drops to one knee, leans on the
planted rake, folds forward and settles curled on the floor at about 36% of
his standing height with the cards and eyeshade scattered.
"""
import math

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (320, 224), "anchor": [160, 223], "tier": "boss", "ramp": "V", "prefix": "boss_croupiers-champion"}

COAT = pix.Mat(["V2", "V3", "V4", "V5"], line="V1", light=0.74, shadow=0.08)
LAPEL = pix.Mat(["V3", "V4", "V5", "V5"], line="V2", light=0.5, shadow=0.1, side=False)
TROUS = pix.Mat(["N2", "N3", "N4"], line="N1", light=0.12, shadow=0.25, hl=False)
BOOT = pix.Mat(["N1", "N2", "N3", "N3"], line="N1", light=0.3, shadow=0.2, side=False)
VEST = pix.Mat(["W2", "W3", "W4", "W5"], line="W1", light=0.4, shadow=0.15)
GOLD = pix.Mat(["W4", "W5", "F5", "F6"], line="W2", light=0.4, shadow=0.2, side=False)
FACE = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.35, shadow=0.25)
DOMINO = pix.Mat(["N6", "N7", "N8", "N8"], line="N4", light=0.3, shadow=0.0, side=False)
HAIR = pix.Mat(["N1", "N2", "N3", "N4"], line="N1", light=0.3, shadow=0.2, side=False)
SHIRT = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.35, shadow=0.25, side=False)
GLOVE = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.35, shadow=0.25, side=False)
SHADE = pix.Mat(["V2", "V3", "V4", "V5"], line="V1", light=0.35, shadow=0.2, side=False)
POLE = pix.Mat(["W1", "W2", "W3", "W3"], line="N1", light=0.3, shadow=0.1, side=False)
STEEL = pix.Mat(["N4", "N6", "N7", "N8"], line="N2", light=0.45, shadow=0.1, side=False)
CARD = pix.Mat(["N6", "N7", "N8", "N8"], line="N3", light=0.4, shadow=0.0, side=False)
RIM = "V6"
HIP = (160, 150)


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


def loose_card(f, c, x, y, ang=0):
    m = c.poly([pix.rot(q, (x, y), ang) for q in ((x - 7, y - 2), (x + 7, y - 2), (x + 7, y + 1.5), (x - 7, y + 1.5))])
    f.add(m, CARD, shadow=0, rim=False)
    f.px(int(x), int(y - 1), "V4")


def rake(f, c, hand, ang, length=74):
    """The croupier's rake as a polearm: shaft, a flat T head and four tines
    hanging from the head back towards the hand (so it reads as a rake)."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
    butt = (hand[0] - ux * 22, hand[1] - uy * 22)
    head = (hand[0] + ux * length, hand[1] + uy * length)
    f.add(c.line(butt, head, 3.2), POLE, shadow=0, rim=False)

    def q(s, t):
        return (head[0] + ux * s + vx * t, head[1] + uy * s + vy * t)
    bar = c.poly([q(-1, -14), q(-1, 14), q(3.5, 13), q(3.5, -13)])
    tines = c.empty()
    for t in (-11.5, -4, 4, 11.5):
        tines |= c.capsule(q(-1, t), q(-8, t), 1.2, 0.8)
    f.add(bar | tines, STEEL, shadow=0, rim=False)
    f.over(c.ellipse(*q(1.2, 0), 2.0, 2.0), "W5")
    return q(4, 0)


def rake_on_floor(f, c, x0, x1, y=217):
    """The rake dropped: the shaft along the floor and the head lying flat."""
    f.add(c.line((x0, y), (x1, y - 1), 3.0), POLE, shadow=0)
    head = c.poly([(x1, y - 7), (x1 + 4, y - 7), (x1 + 5, y + 2), (x1 - 1, y + 2)])
    tines = c.empty()
    for k in range(3):
        tines |= c.rect(x1 - 6, y - 5 + k * 3, x1, y - 4 + k * 3)
    f.add(head | tines, STEEL, shadow=0)
    return (x1 + 2, y - 4)


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(320, 224)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    lean = p.get("lean", 0.0)
    crouch = p.get("crouch", 0.0)
    fall_ang, ftx, fty = p.get("fall", (0.0, 0.0, 0.0))
    total = lean + fall_ang
    pivot = (160, 220)
    dead = p.get("dead", False)

    def P(x, y):
        q = pix.rot((x + dx, y + dy + (crouch if y < 150 else crouch * (220 - y) / 70)), pivot, lean)
        if fall_ang or ftx or fty:
            q = pix.rot(q, HIP, fall_ang)
            q = (q[0] + ftx, q[1] + fty)
        return q

    def hand(key, default):
        if key + "_w" in p:
            return p[key + "_w"]
        return P(*p.get(key, default))

    step = p.get("step", 0.0)
    tl = p.get("tail", 0)
    # masks of the coat (needed to keep the legs' lit edges off it)
    coat = c.poly([P(134, 96), P(186, 96), P(182, 140), P(180, 150), P(172, 156), P(148, 156), P(140, 150), P(138, 140)])
    if fall_ang > 30:
        # fallen: the tails drape from the waist down to the floor behind him
        w0, w1 = P(140, 146), P(150, 150)
        tails = c.poly([w0, w1, (min(w1[0], w0[0]) - 6, 219), (min(w1[0], w0[0]) - 30 - tl * 2, 219)])
    else:
        tails = c.poly([P(140, 146), P(150, 150), P(146 - tl * 0.5, 196 + tl), P(134 - tl, 180 + tl)])
    # rear arm with the card fan
    sh_b = P(144, 100)
    hb = hand("hand_b", (128, 140))
    eb = ik(sh_b, hb, 22, 22, bend=1)
    f.add(c.capsule(sh_b, eb, 7.0, 6.0) | c.capsule(eb, hb, 6.0, 5.0), COAT, rim="all")
    if p.get("cards", True):
        card_fan(f, c, hb, p.get("spread", 14), p.get("fan_ang", -120))
    f.add(c.ellipse(hb[0], hb[1], 4.6, 4.2), GLOVE, shadow=0)
    # legs (rear then front); each lit along its front edge in N4
    feet = p.get("feet")
    legs = []
    for i, (side, hipx, footx) in enumerate(((-1, 150, 146), (1, 170, 176))):
        hip = P(hipx, 150)
        if feet:
            fx, fy, lift = feet[i][:3]
            foot = (fx, fy - lift)
            knee = feet[i][3] if len(feet[i]) > 3 else ik(hip, foot, 36, 36, bend=-1)
        else:
            foot = (footx + side * step * 14 + dx + (p.get("lunge", 0) if side > 0 else 0), 218)
            knee = ik(hip, foot, 36, 36, bend=-1)
        m = c.capsule(hip, knee, 8.0, 7.0) | c.capsule(knee, foot, 7.0, 5.5)
        legs.append(m)
        f.add(m, TROUS, rim=False)
        ba = p.get("boot_ang", (0, 0))[i]
        b = [pix.rot(q, foot, ba) for q in ((foot[0] - 7, foot[1] - 4), (foot[0] + 13, foot[1] + 1),
                                            (foot[0] + 12, foot[1] + 4), (foot[0] - 7, foot[1] + 4))]
        f.add(c.poly(b), BOOT, shadow=0, rim=False)
    for i, m in enumerate(legs):
        p_ = __import__("numpy").pad(m, 1)
        edge = m & ~p_[1:-1, 2:] & p_[1:-1, :-2]          # right-hand (front) edge
        edge &= ~coat & ~tails
        if i == 0:
            edge &= ~legs[1]
        f.over(edge, "N4")
    # tailcoat: broad shoulders, tapering waist, two pointed tails
    f.add(coat | tails, COAT, rim="all")
    # brass waistcoat with diamond pattern and the shirt front
    vest = c.poly([P(152, 100), P(172, 100), P(172, 148), P(162, 156), P(152, 148)])
    f.add(vest, VEST)
    for k in range(4):
        x, y = P(162, 112 + k * 10)
        f.over(c.poly([(x, y - 3), (x + 2.5, y), (x, y + 3), (x - 2.5, y)]), "W2")
    f.add(c.poly([P(156, 96), P(168, 96), P(162, 112)]), SHIRT, shadow=0)
    # silk lapels (triangles) and gold diamond epaulettes with tassels
    f.add(c.poly([P(150, 98), P(156, 98), P(158, 130), P(150, 116)]) | c.poly([P(168, 98), P(174, 98), P(174, 116), P(166, 130)]),
          LAPEL, shadow=0)
    for ex in (138, 182):
        x, y = P(ex, 98)
        f.add(c.poly([pix.rot(q, (x, y), total) for q in ((x - 9, y), (x, y - 5), (x + 9, y), (x, y + 5))]), GOLD, shadow=0)
        for t in (-5, 0, 5):
            f.over(c.line(pix.rot((x + t, y + 4), (x, y), total), pix.rot((x + t, y + 10), (x, y), total), 1.0), "W4")
    # head: grey face, bone domino mask, slicked hair, eyeshade
    hx, hy = P(164, 80)

    def H(x, y):
        return pix.rot((hx + x, hy + y), (hx, hy), total)
    f.add(c.capsule(H(-1, 6), P(162, 98), 5.5, 6.0), SHIRT, shadow=0)  # neck and stock
    f.add(c.ellipse(hx, hy, 11, 13, rot=total), FACE)
    f.add(c.poly([H(-11, -6), H(-4, -12), H(-1, -9), H(-5, -2), H(-8, 7), H(-11.5, 3)]), HAIR, shadow=0, rim=False)
    f.add(c.poly([H(0, -6), H(12, -6), H(12.5, -1.5), H(8, 0), H(5, -1), H(0, -1.5)]), DOMINO, shadow=0)
    for ex in ((6, -3), (9, -3)):
        f.px(*[int(round(v)) for v in H(*ex)], "N1")
    for ex in ((7, -3), (8, -3)):
        f.px(*[int(round(v)) for v in H(*ex)], "N1" if dead else "F3")
    f.over(c.line(H(3, 7), H(9, 6), 1.0), "N3")
    shade_off = p.get("shade_off")
    if shade_off is None:
        shade = c.poly([H(-12, -11), H(10, -11), H(20, -5), H(-10, -6)])
        f.add(shade, SHADE, shadow=0)
        f.over(c.line(H(-12, -11), H(10, -11), 1.0), "W5")
    else:
        sx, sy, sa = shade_off
        pts = [pix.rot(q, (sx, sy), sa) for q in ((sx - 14, sy - 2), (sx + 14, sy - 2), (sx + 16, sy + 2), (sx - 12, sy + 2))]
        f.add(c.poly(pts), SHADE, shadow=0)
        f.over(c.line(pts[0], pts[1], 1.0), "W5")
    # front arm and the rake polearm
    sh_f = P(180, 102)
    hf = hand("hand_f", (196, 140))
    ef = ik(sh_f, hf, 22, 22, bend=p.get("bend_f", -1))
    if p.get("rake_floor"):
        tip = rake_on_floor(f, c, *p["rake_floor"])
    else:
        tip = rake(f, c, hf, p.get("rake", -80), p.get("rake_len", 74))
    f.add(c.capsule(sh_f, ef, 7.5, 6.5) | c.capsule(ef, hf, 6.5, 5.5), COAT, rim="all")
    f.add(c.ellipse(ef[0], ef[1] + 1, 5, 3) & ~c.ellipse(ef[0], ef[1] - 2, 5, 3), GOLD, shadow=0)
    f.add(c.ellipse(hf[0], hf[1], 5.0, 4.6), GLOVE, shadow=0)
    for (x, y, a) in p.get("loose", ()):
        loose_card(f, c, x, y, a)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "V5")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 3, sm[1] - 3), "V6")
    if glint_on:
        glint(f, int(tip[0]), int(tip[1]), size=4)
    return f.render(rim_key=RIM, rim_px=2, flash=flash, rim_top=0.62, rim_side=0.6)


def frames():
    out = {}
    idle = []
    for k in range(8):
        t = k * math.pi / 4
        br = 1.5 - 1.5 * math.cos(t)                       # breath, 0 to 3 px
        idle.append(draw(dict(dy=br, hand_f=(196 + math.sin(t), 140 + br), rake=-82 + 3 * math.sin(t),
                              hand_b=(128 - math.sin(t), 140 + br * 0.7), spread=12 + 4 * math.sin(t + 1.0),
                              fan_ang=-120 + 6 * math.cos(t), tail=2 * math.sin(t))))
    out["idle"] = idle
    # walk: contact, down, passing, contact, down, passing (legs swap)
    walk = (
        (0, ((138, 218, 0), (186, 218, 0)), 2, -58),
        (2, ((150, 218, 5), (180, 218, 0)), 1, -60),
        (-2, ((168, 218, 12), (166, 218, 0)), 0, -62),
        (0, ((186, 218, 0), (138, 218, 0)), -1, -60),
        (2, ((180, 218, 0), (150, 218, 5)), 0, -58),
        (-2, ((166, 218, 0), (168, 218, 12)), 1, -56),
    )
    out["move"] = [draw(dict(dy=bob, feet=ft, lean=3, tail=tl, rake=rk, hand_f=(198, 134 + bob * 0.5),
                             hand_b=(130 + (k % 3), 140), spread=10 + (k % 3)))
                   for k, (bob, ft, tl, rk) in enumerate(walk)]
    w0 = dict(crouch=4, lean=-3, hand_f=(186, 136), rake=-160, rake_len=70, hand_b=(132, 118), fan_ang=-100, spread=16)
    w1 = dict(crouch=10, lean=-6, hand_f=(172, 140), rake=-175, rake_len=70, hand_b=(130, 104), fan_ang=-90, spread=20, step=0.4)
    w2 = dict(crouch=14, lean=-7, hand_f=(168, 142), rake=-178, rake_len=70, hand_b=(130, 100), fan_ang=-90, spread=22, step=0.5)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(crouch=8, lean=8, dx=10, hand_f=(214, 128), rake=-20, hand_b=(132, 132), fan_ang=-140, lunge=20, step=0.6)
    a1 = dict(crouch=10, lean=12, dx=18, hand_f=(226, 140), rake=8, rake_len=50, hand_b=(130, 136), fan_ang=-150, lunge=28, step=0.7)
    a2 = dict(crouch=10, lean=10, dx=18, hand_f=(222, 146), rake=14, rake_len=56, hand_b=(132, 140), fan_ang=-150, lunge=28, step=0.7)
    a3 = dict(crouch=6, lean=6, dx=12, hand_f=(212, 146), rake=0, hand_b=(132, 140), fan_ang=-130, lunge=18, step=0.5)
    out["attack"] = [draw(a0), draw(a1, sm=((196, 120), 104, 88, 330, 40)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-8, lean=-8, hand_f=(190, 128), rake=-110, hand_b=(124, 128), spread=24)),
                   draw(dict(dx=-4, lean=-4, hand_f=(194, 134), rake=-95, hand_b=(126, 134), spread=18))]
    out["death"] = death()
    return out


def death():
    """Recoil; a stagger; down on one knee, leaning on the planted rake; the
    head bows; the rake slips and he folds forward onto his hands; he goes
    down on his side, curled, and settles. Cards and eyeshade scatter."""
    d = [draw(dict(dx=-6, lean=-10, hand_f=(188, 122), rake=-120, hand_b=(120, 120), spread=30))]
    d.append(draw(dict(dx=-8, lean=-4, crouch=10, hand_f=(196, 146), rake=-100, hand_b=(126, 150), spread=28, fan_ang=-80,
                       feet=((136, 218, 0), (188, 218, 0)))))
    kneel_feet = ((118, 218, 0, (150, 213)), (204, 218, 0, (198, 182)))
    d.append(draw(dict(fall=(4, 0, 30), feet=kneel_feet, hand_f_w=(206, 150), rake=90, rake_len=60,
                       hand_b=(134, 150), spread=24, fan_ang=-60, boot_ang=(0, 0))))
    d.append(draw(dict(fall=(16, 2, 34), feet=((118, 218, 0, (152, 214)), (206, 218, 0, (200, 186))), hand_f_w=(208, 158), rake=93,
                       rake_len=52, hand_b_w=(150, 196), spread=30, fan_ang=-20, tail=2, dead=True,
                       loose=((128, 219, 0),))))
    d.append(draw(dict(fall=(40, 6, 38), feet=((120, 218, 0, (158, 215)), (170, 218, 0, (192, 213))), hand_f_w=(232, 212),
                       hand_b_w=(204, 210), cards=False, rake_floor=(150, 262), tail=3, dead=True,
                       loose=((128, 219, 0), (112, 220, 0), (236, 220, 0)))))
    d.append(draw(dict(fall=(64, 10, 41), feet=((124, 218, 0, (164, 215)), (142, 218, 0, (192, 214))), hand_f_w=(254, 214),
                       hand_b_w=(214, 214), cards=False, rake_floor=(150, 270), tail=3, dead=True,
                       loose=((126, 219, 0), (108, 220, 0), (242, 220, 0)), shade_off=(262, 200, 40))))
    for k, sink in ((6, 0), (7, 2)):
        d.append(draw(dict(fall=(84 + sink * 2, 12, 42 + sink), feet=((128, 218, 0, (170, 216)), (146, 218, 0, (196, 215))),
                           hand_f_w=(262 + sink * 2, 215), hand_b_w=(220, 215), cards=False, rake_floor=(150, 272),
                           tail=3, dead=True, loose=((124, 220, 0), (104, 220, 0), (244 + sink, 220, 0)),
                           shade_off=(284 + sink * 3, 217, 0))))
    return d
