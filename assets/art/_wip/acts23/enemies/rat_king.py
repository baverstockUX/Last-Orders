"""The Rat King (rat_king; Act 1 boss, 128 px; The Rat Court's Wager and the
veteran Act 1 boss pool).

A giant grey rat risen on his hind legs, hunched forward: Ash and Pewter
fur with a Bone belly, a wine cloak with a gilt hem and an ermine collar
(Bone with Soot tails), a dented gold crown tipped over one torn ear with a
wine-red stone, Ember eyes, yellowed incisors, long whiskers, pink-tan paws
and a long ringed tail that ends in a knot of three smaller tails (a true
"rat king", the story detail). The front paw holds a gnawed bone sceptre
topped with a cork. Act 1 shapes: squat, heavy, broken edges. Boss: Cellar
Mould M6 rim, 2 px (as the Cellar Warden).
Tell (every attack shares one windup): he rears up to full height, crown
high, sceptre raised and the tail coiled; frame 4 glints on the crown at
params.glint (20, -120). Attack: a forward sceptre swipe (one smear) while
the tail whips out behind him (Tail Lash's box is behind him).
Death: he reels, the crown tips off, he drops to his knees, slumps onto his
side and the tail goes limp; the crown rolls clear.

This set draws him on his own feet (phase 2, dismounted). The procedural
art seats him on his court mound in phase 1; see the report before
activating sprite.json.
"""
import math

import numpy as np

import pix
from enemies.rig import ik, glint, smear, tube

SPEC = {"cell": (320, 224), "anchor": [160, 223], "tier": "boss", "ramp": "M", "prefix": "boss_rat-king",
        "ground": True}

FUR = pix.Mat(["N3", "N4", "N5", "N6"], line="N2", light=0.3, shadow=0.25)
FUR_D = pix.Mat(["N2", "N3", "N4", "N5"], line="N1", light=0.3, shadow=0.25)
BELLY = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.3, shadow=0.3, side=False)
CLOAK = pix.Mat(["N2", "F1", "F2"], line="N1", light=0.3, shadow=0.3, hl=False)
ERMINE = pix.Mat(["N6", "N7", "N8"], line="N5", light=0.45, shadow=0.2, hl=False, side=False)
PINK = pix.Mat(["W2", "W3", "W4", "W5"], line="W1", light=0.35, shadow=0.25, side=False)
GOLD = pix.Mat(["W4", "W5", "F5", "F6"], line="W2", light=0.4, shadow=0.2, side=False)
BONE = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.4, shadow=0.15, side=False)
CORK = pix.Mat(["W2", "W3", "W4", "W5"], line="W1", light=0.4, shadow=0.2, side=False)
CLAW = pix.Mat(["N8"], line="N8", hl=False, side=False, flat=True)
RIM = "M6"
HIP = (150, 186)
STAND = 7                      # how far the dismounted king stands up off his haunches, px (params "stand")


def crown(f, c, ctr, ang, gem=True):
    """Dented gold crown: a band and five triangle points (one bent)."""
    cx, cy = ctr

    def q(x, y):
        return pix.rot((cx + x, cy + y), (cx, cy), ang)
    band = c.poly([q(-11, 0), q(11, 0), q(10, 5), q(-10, 5)])
    pts = c.empty()
    for k, (x, h, lean) in enumerate(((-10, 8, -1), (-5, 6, 0), (0, 10, 0), (5, 6, 1), (10, 7, 3))):
        pts |= c.poly([q(x - 2.6, 0.5), q(x + lean, -h), q(x + 2.6, 0.5)])
    f.add(band | pts, GOLD, shadow=0)
    if gem:
        f.over(c.poly([q(0, 0.5), q(2, 2.5), q(0, 4.5), q(-2, 2.5)]), "F2")
        f.px(*[int(round(v)) for v in q(-0.5, 1.5)], "F4")
    for x in (-10, 10):
        f.over(c.ellipse(*q(x, -8 if x < 0 else -7), 1.0, 1.0), "F6")
    return q(0, -4)


def sceptre(f, c, hand, ang, length=30):
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    butt = (hand[0] - ux * 8, hand[1] - uy * 8)
    top = (hand[0] + ux * length, hand[1] + uy * length)
    shaft = c.capsule(butt, top, 2.2, 2.0)
    knob = c.ellipse(butt[0], butt[1], 3.4, 3.4)
    # gnaw marks: two notches bitten out of the shaft
    for t in (0.45, 0.7):
        nx, ny = pix.lerp(hand, top, t)
        shaft &= ~c.ellipse(nx - uy * 2.2, ny + ux * 2.2, 1.6, 1.6)
    f.add(shaft | knob, BONE, shadow=0)
    cork = c.poly([(top[0] - uy * 4 + ux * 0, top[1] + ux * 4), (top[0] + uy * 4, top[1] - ux * 4),
                   (top[0] + uy * 5 + ux * 9, top[1] - ux * 5 + uy * 9), (top[0] - uy * 5 + ux * 9, top[1] + ux * 5 + uy * 9)])
    f.add(cork, CORK, shadow=0)
    return (top[0] + ux * 9, top[1] + uy * 9)


def tail(f, c, pts, r0=5.0, r1=1.2, knot=True):
    m, curve = tube(c, pts, r0, r1)
    f.add(m, PINK, shadow=0, rim=False)
    # rings every 5 px along the curve
    rings = c.empty()
    for i in range(4, len(curve) - 2, 4):
        x, y = curve[i]
        x2, y2 = curve[i + 1]
        tx, ty = x2 - x, y2 - y
        L = math.hypot(tx, ty) or 1
        nx, ny = -ty / L, tx / L
        r = r0 + (r1 - r0) * i / len(curve)
        rings |= c.line((x - nx * r, y - ny * r), (x + nx * r, y + ny * r), 1.0)
    f.over(rings & m, "W2")
    if knot:
        # the knot: three thin tails tied into the tip
        ex, ey = curve[-1]
        k = c.ellipse(ex, ey, 3.2, 3.0)
        for dx, dy in ((-9, -5), (-10, 3), (-4, 8)):
            k |= c.capsule((ex, ey), (ex + dx, ey + dy), 1.3, 0.7)
        f.add(k, PINK, shadow=0, rim=False)
    return curve


def clawed_foot(f, c, foot, far=False):
    """A rat's hind foot, side on: a short pink pad under the hock and three
    long splayed toes, each ending in a pale hooked claw. The far foot shows
    two toes. Nothing goes below foot y + 3 (the floor row)."""
    fx, fy = foot
    pad = c.ellipse(fx - 3, fy + 0.5, 5.5, 3.0)
    toes = ((-36, 10.0), (-15, 13.0), (5, 11.0))
    if far:
        toes = ((-30, 9.0), (-6, 12.0))
    f.add(pad & c.rect(0, 0, 319, fy + 3), PINK, shadow=0, rim=False)
    for ang, ln in toes:
        a = math.radians(ang)
        ox, oy = fx + 1, fy + 1
        tip = (ox + ln * math.cos(a), oy + ln * math.sin(a))
        # each toe is its own part, so the line colour parts it from its neighbours
        f.add(c.capsule((ox, oy), tip, 1.7, 1.1) & c.rect(0, 0, 319, fy + 3), PINK, shadow=0, rim=False, clean=False)
        tx, ty = int(round(tip[0])), int(round(tip[1]))
        claw = c.rect(tx, ty - 1, tx + 2, ty) | c.rect(tx + 1, ty, tx + 3, ty + 1)
        f.add(claw & c.rect(0, 0, 319, fy + 3), CLAW, shadow=0, rim=False, clean=False, line=False)


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(320, 224)
    c = f.c
    stand_px = 0 if p.get("fall") else p.get("stand", STAND)
    bx, by = p.get("bx", 0), p.get("by", 0) - stand_px
    lean = p.get("lean", 0)
    fall_ang, ftx, fty = p.get("fall", (0.0, 0.0, 0.0))
    hip0 = (HIP[0] + bx, HIP[1] + by)
    rear = p.get("rear", 0.0)          # 0 hunched .. 1 reared up

    def B(x, y):
        q = pix.rot((x + bx, y + by - (186 - y) * rear * 0.12), hip0, lean - rear * 14)
        if fall_ang or ftx or fty:
            q = pix.rot(q, (150, 220), fall_ang)
            q = (q[0] + ftx, q[1] + fty)
        return q

    tot = lean - rear * 14 + fall_ang
    # tail first: from the rump out behind along the floor
    tw = p.get("tail", 0.0)
    tp = p.get("tail_pts") or [B(130, 196), (104 + tw * 4, 212), (78 + tw * 6, 216 - tw * 2), (54 + tw * 10, 206 - tw * 8),
                                (40 + tw * 12, 192 - tw * 10)]
    tail(f, c, tp)
    # rear arm (behind)
    sh_b = B(166, 146)
    hb = p.get("hand_b_w") or B(*p.get("hand_b", (176, 178)))
    eb = ik(sh_b, hb, 16, 16, bend=1)
    f.add(c.capsule(sh_b, eb, 6.0, 5.0) | c.capsule(eb, hb, 5.0, 4.0), FUR_D)
    f.add(c.ellipse(hb[0], hb[1], 4.2, 3.6), PINK, shadow=0)
    # hind legs: big haunch, shin, long pink foot (rear then front)
    feet = p.get("feet", ((132, 0), (170, 0)))
    for i, (fx, lift) in enumerate(feet):
        haunch_c = B(142 + i * 22, 194)
        foot = (fx + bx * 0.5, 218 - lift)
        if fall_ang > 30:
            fq = B(150 + i * 16, 216)
            foot = (fq[0], min(fq[1], 218))
        mat = FUR_D if i == 0 else FUR
        hock = (foot[0] - 7, foot[1] - 9)
        # standing: the thigh comes forward to a knee and the shin runs back to the hock (a rat's hind leg)
        knee = (haunch_c[0] + 9 + stand_px * 0.5, min(haunch_c[1] + 9 + stand_px * 0.3, foot[1] - 12))
        if stand_px > 0 and not fall_ang:
            leg = c.capsule(haunch_c, knee, 11, 7) | c.capsule(knee, hock, 6.5, 4.5)
        else:
            leg = c.capsule(haunch_c, hock, 10, 5)
        f.add(c.ellipse(haunch_c[0], haunch_c[1], 17, 15, rot=tot) | leg, mat)
        f.add(c.capsule(hock, (foot[0] - 4, foot[1]), 5, 4), mat, rim=False)
        clawed_foot(f, c, foot, far=(i == 0))
    # body: a hunched egg, rump low behind, shoulders high in front
    body = c.ellipse(*B(161, 166), 44, 31, rot=tot - 40)
    f.add(body, FUR)
    belly = c.ellipse(*B(178, 178), 17, 24, rot=tot - 20) & body
    f.add(belly, BELLY, shadow=0)
    # cloak: drapes over the shoulders and the back, torn hem with a gilt band
    sw = p.get("cloak", 0.0)
    hem = []
    for k in range(8):
        x = 160 - k * 8 - sw * k * 0.9
        y = 204 + (3 if k % 2 == 0 else 0) + sw * k * 0.3
        hem.append(B(x, y))
    cloak = c.poly([B(180, 130), B(188, 138), B(176, 160), B(166, 186), B(162, 202)] + hem + [B(98 - sw * 6, 192), B(108, 166), B(130, 142), B(152, 132)])
    f.add(cloak, CLOAK, rim="all")
    band = c.empty()
    for k in range(len(hem) - 1):
        band |= c.line(hem[k], hem[k + 1], 2.4)
    f.over(band & cloak, "F5")
    f.over(c.line(hem[0], hem[-1], 1.0) & band & cloak, "W4")
    folds = c.empty()
    for k, (x0, x1) in enumerate(((150, 140), (132, 118), (116, 102))):
        st = B(x0 + 8, 146 + k * 4)
        en = hem[2 + k * 2] if 2 + k * 2 < len(hem) else hem[-1]
        folds |= c.line(st, pix.lerp(st, en, 0.7), 1.0)
    f.over(folds & cloak & ~band, "F1")
    # ermine collar over the shoulders, with Soot tails
    col = c.ellipse(*B(172, 132), 20, 8, rot=tot - 16)
    f.add(col, ERMINE, shadow=0)
    for dx in (-12, -4, 4, 12):
        x, y = B(170 + dx, 138)
        f.over(c.rect(round(x), round(y), round(x) + 1, round(y) + 3), "N2")
    # head: long snout to the right, ears, eyes, teeth, whiskers
    hx, hy = B(*p.get("head", (194, 121)))
    ha = tot + p.get("tilt", 0)

    def H(x, y):
        return pix.rot((hx + x, hy + y), (hx, hy), ha)
    # rear ear (behind the head)
    f.add(c.ellipse(*H(-4, -15), 6.5, 8.0, rot=ha + 10), FUR_D, shadow=0)
    f.add(c.ellipse(*H(-4, -14), 3.5, 5.0, rot=ha + 10), PINK, shadow=0, rim=False)
    skull = c.ellipse(hx, hy, 17, 13, rot=ha)
    puff = p.get("puff", 0.0)
    snout = c.poly([H(2, -10), H(22, -5), H(31, 0), H(30, 4), H(22, 7 + puff), H(4, 11 + puff)])
    cheek = c.ellipse(*H(2, 4), 10 + puff, 8 + puff, rot=ha)
    f.add(skull | snout | cheek, FUR)
    f.add(c.poly([H(4, 5 + puff), H(24, 4), H(28, 4), H(22, 8 + puff), H(6, 10 + puff)]), BELLY, shadow=0)
    f.add(c.ellipse(*H(30, 1), 3.6, 3.0), PINK, shadow=0, rim=False)
    # incisors
    teeth = c.poly([H(22, 6), H(26, 6), H(25.5, 11 + p.get("jaw", 0)), H(22.5, 11 + p.get("jaw", 0))])
    f.add(teeth, pix.Mat(["W4", "W5", "W6"], line="W2", light=0.5, shadow=0.2, hl=False, side=False), shadow=0, rim=False)
    f.over(c.line(H(24, 6), H(24, 10 + p.get("jaw", 0)), 1.0) & teeth, "W3")
    # front ear, torn notch
    ear = c.ellipse(*H(-12, -15), 8.5, 11.0, rot=ha - 20) & ~c.ellipse(*H(-19, -24), 3.0, 3.0)
    f.add(ear, FUR, shadow=0)
    f.add(c.ellipse(*H(-11, -14), 4.8, 7.0, rot=ha - 20) & ear, PINK, shadow=0, rim=False)
    # eyes: Ember, under a heavy brow
    ex, ey = [int(round(v)) for v in H(9, -4)]
    f.over(c.rect(ex - 2, ey - 2, ex + 4, ey - 1), "N2")
    for dx in (0, 1):
        for dy in (0, 1):
            f.px(ex + dx, ey + dy, "N2" if p.get("dead") else "F3")
    f.px(ex + 2, ey + 1, "N1")
    # whiskers
    for k in range(3):
        f.post(c.line(H(27, 2 + k * 1.5), H(40 + k * 2, -2 + k * 5), 1.0) & ~c.ellipse(*H(30, 1), 4, 3.4), "N6")
    # crown (unless thrown or fallen)
    gp = None
    if p.get("crown_w"):
        x, y, a = p["crown_w"]
        crown(f, c, (x, y), a)
    elif p.get("crown", True):
        gp = crown(f, c, H(1, -15), ha - 8)
    # front arm and the sceptre
    sh_f = B(186, 142)
    hf = p.get("hand_f_w") or B(*p.get("hand_f", (208, 176)))
    ef = ik(sh_f, hf, 17, 17, bend=p.get("bend_f", -1))
    if p.get("sceptre", True):
        sceptre(f, c, hf, p.get("sc", -60), p.get("sc_len", 24))
    f.add(c.capsule(sh_f, ef, 6.4, 5.4) | c.capsule(ef, hf, 5.4, 4.4), FUR)
    f.add(c.ellipse(hf[0], hf[1], 4.8, 4.2), PINK, shadow=0)
    for (kind, x, y, a) in p.get("props", ()):
        if kind == "sceptre":
            f.add(c.capsule((x, y), (x + 34 * math.cos(math.radians(a)), y + 34 * math.sin(math.radians(a))), 2.2), BONE, shadow=0)
            f.add(c.ellipse(x + 38 * math.cos(math.radians(a)), y + 38 * math.sin(math.radians(a)) - 1, 5, 4), CORK, shadow=0)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "M5")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 3, sm[1] - 3), "M6")
    if p.get("lash"):
        m = smear(c, *p["lash"])
        f.post(m, "W4")
        f.post(m & ~c.ellipse(p["lash"][0][0], p["lash"][0][1], p["lash"][1] - 3, p["lash"][1] - 3), "W6")
    if glint_on:
        g = (p["glint_at"][0], p["glint_at"][1] - stand_px) if p.get("glint_at") else (int(gp[0]), int(gp[1]))
        glint(f, g[0], g[1], size=4)
    return f.render(rim_key=RIM, rim_px=2, flash=flash, rim_top=0.55, rim_side=0.5)


def frames():
    out = {}
    idle = []
    for k in range(8):
        t = k * math.pi / 4
        br = 1.0 - math.cos(t)                     # breath 0..2
        idle.append(draw(dict(by=br, tail=math.sin(t), cloak=0.5 * math.sin(t + 0.6), hand_f=(208 + math.sin(t), 176 + br * 0.6),
                              sc=-55 + 3 * math.sin(t), hand_b=(176, 180 + br * 0.5), tilt=1.5 * math.sin(t + 1.0))))
    out["idle"] = idle
    walk = (
        (0, ((120, 0), (178, 0)), 1.0, 0.6),
        (2, ((132, 6), (172, 0)), 0.5, 0.2),
        (-2, ((150, 12), (160, 0)), -0.3, -0.3),
        (0, ((178, 0), (120, 0)), -1.0, -0.6),
        (2, ((172, 0), (132, 6)), -0.5, -0.2),
        (-2, ((160, 0), (150, 12)), 0.3, 0.3),
    )
    out["move"] = [draw(dict(by=bob, feet=ft, lean=5, tail=tw, cloak=0.8 + cl, hand_f=(210, 172 + bob * 0.5), sc=-50,
                             hand_b=(174 + 4 * tw, 180))) for bob, ft, tw, cl in walk]
    w0 = dict(by=2, lean=-2, rear=0.1, hand_f=(206, 158), sc=-75, tail=-1.0, tail_pts=[(132, 200), (106, 212), (80, 212), (62, 200), (60, 186)], feet=((128, 0), (174, 0)))
    w1 = dict(by=0, lean=-2, rear=0.3, hand_f=(230, 128), bend_f=-1, sc=-80, tail=-2.0, tail_pts=[(132, 200), (110, 210), (88, 208), (78, 194), (88, 182), (100, 186)],  puff=1.0, feet=((128, 0), (174, 0)))
    w2 = dict(by=-1, lean=-2, rear=0.4, hand_f=(236, 120), bend_f=-1, sc=-84, tail=-2.5, tail_pts=[(132, 200), (110, 210), (88, 208), (78, 194), (88, 182), (100, 186)],  puff=1.5, jaw=1,
              feet=((128, 0), (174, 0)), glint_at=(180, 102))  # grounded 1 px down by the build: lands on (20, -120)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(bx=4, lean=10, hand_f=(224, 124), sc=-30, tail=1.0, feet=((124, 0), (184, 0)))
    a1 = dict(bx=10, lean=18, hand_f=(238, 168), sc=20, tail=2.5, cloak=1.5, feet=((124, 0), (192, 0)),
              tail_pts=[(140, 196), (112, 200), (84, 194), (58, 188), (34, 184)], lash=((140, 200), 108, 96, 170, 200))
    a2 = dict(bx=10, lean=16, hand_f=(236, 178), sc=40, tail=2.0, cloak=1.2, feet=((124, 0), (192, 0)),
              tail_pts=[(140, 196), (112, 204), (84, 204), (58, 198), (36, 196)])
    a3 = dict(bx=6, lean=8, hand_f=(214, 170), sc=-30, tail=1.0, feet=((126, 0), (184, 0)))
    out["attack"] = [draw(a0), draw(a1, sm=((196, 136), 50, 40, 300, 60)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(bx=-8, lean=-10, hand_f=(194, 148), sc=-110, tilt=-10, jaw=2, tail=-1.0)),
                   draw(dict(bx=-4, lean=-5, hand_f=(198, 156), sc=-90, tilt=-5, jaw=1, tail=-0.5))]
    out["death"] = death()
    return out


def death():
    d = []
    d.append(draw(dict(bx=-8, lean=-12, hand_f=(190, 140), sc=-120, tilt=-14, jaw=2, tail=-1.0)))
    d.append(draw(dict(bx=-6, lean=-4, by=6, hand_f=(196, 170), sc=-60, tilt=10, jaw=2, crown=False,
                       crown_w=(214, 100, 40), feet=((126, 0), (178, 0)))))
    kneel = ((118, 0), (190, 0))
    d.append(draw(dict(fall=(6, 0, 18), lean=8, feet=kneel, hand_f_w=(214, 206), sc=10, tilt=18, jaw=2, crown=False,
                       crown_w=(232, 150, 100), tail=0.5)))
    d.append(draw(dict(fall=(22, 2, 22), lean=10, feet=kneel, hand_f_w=(228, 214), sc=0, tilt=24, jaw=2, crown=False,
                       crown_w=(246, 206, 160), tail=0.8, dead=True)))
    for k in range(4):
        d.append(lie(k))
    return d


def lie(k):
    """On his side, belly to the camera, snout to the right; the cloak drapes
    over his back; the crown has rolled clear and the sceptre lies by his
    paw. k settles: the cloak and tail sink a step, the crown stops."""
    f = pix.Frame(320, 224)
    c = f.c
    sink = min(k, 2)
    tail(f, c, [(132, 210), (110, 216), (84, 218), (58, 218), (38, 216 - (2 - sink))], knot=True)
    # hind legs sticking back, feet up off the floor
    for i, (hx_, fy) in enumerate(((140, 200), (150, 206))):
        mat = FUR_D if i == 0 else FUR
        f.add(c.ellipse(hx_ + 10, 206, 15, 12) | c.capsule((hx_ + 4, 206), (hx_ - 14, fy), 6, 4), mat)
        f.add(c.poly([(hx_ - 22, fy - 3), (hx_ - 12, fy - 3), (hx_ - 12, fy + 2), (hx_ - 22, fy + 2)]), PINK, shadow=0, rim=False)
    body = c.ellipse(178, 204 + sink * 0.5, 42, 17)
    f.add(body, FUR)
    f.add(c.ellipse(184, 212, 30, 8) & body, BELLY, shadow=0)
    # cloak over the back, hem trailing on the floor behind
    cl = c.poly([(140, 192 + sink), (176, 184 + sink), (206, 188 + sink), (214, 196 + sink), (196, 202), (160, 206), (130, 220),
                 (118, 220), (126, 206)])
    f.add(cl, CLOAK, rim="all")
    f.over(c.line((126, 219), (132, 219), 2.0) | c.line((118, 219), (126, 219), 2.0), "F5")
    f.add(c.ellipse(208, 194 + sink, 9, 6), ERMINE, shadow=0)
    f.over(c.rect(205, 195 + sink, 206, 198 + sink) | c.rect(211, 194 + sink, 212, 197 + sink), "N2")
    # head on its side, snout right, jaw slack
    hx, hy = 232, 206 + sink * 0.5
    f.add(c.ellipse(hx - 14, hy - 10, 7, 9, rot=-50), FUR_D, shadow=0)
    f.add(c.ellipse(hx - 13, hy - 9, 3.5, 5.5, rot=-50), PINK, shadow=0, rim=False)
    f.add(c.ellipse(hx, hy, 16, 11) | c.poly([(hx + 2, hy - 8), (hx + 22, hy - 2), (hx + 30, hy + 3), (hx + 28, hy + 7), (hx + 4, hy + 10)]), FUR)
    f.add(c.poly([(hx + 4, hy + 4), (hx + 26, hy + 5), (hx + 22, hy + 9), (hx + 6, hy + 10)]), BELLY, shadow=0)
    f.add(c.ellipse(hx + 29, hy + 4, 3.2, 2.6), PINK, shadow=0, rim=False)
    f.over(c.line((hx + 6, hy - 3), (hx + 10, hy - 3), 1.0), "N1")
    f.add(c.rect(hx + 20, hy + 9, hx + 24, hy + 13), pix.Mat(["W4", "W5", "W6"], line="W2", hl=False, side=False), shadow=0, rim=False)
    # front paw flung forward, the sceptre on the floor, the crown rolled clear
    f.add(c.capsule((206, 208), (252, 216), 5, 4), FUR)
    f.add(c.ellipse(255, 216, 4.5, 3.6), PINK, shadow=0)
    f.add(c.capsule((216, 219), (248, 219), 2.2), BONE, shadow=0)
    f.add(c.ellipse(212, 219, 3.2, 3.0), BONE, shadow=0)
    f.add(c.poly([(248, 215), (257, 215), (257, 222), (248, 222)]), CORK, shadow=0)
    cx = (276, 282, 284, 284)[k]
    crown(f, c, (cx, 213), (150, 170, 178, 180)[k], gem=True)
    return f.render(rim_key=RIM, rim_px=2, rim_top=0.85, rim_side=0.6)
