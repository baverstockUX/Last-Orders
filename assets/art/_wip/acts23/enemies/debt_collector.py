"""Debt Collector (Act 3 elite, 76 px; art bible 3: tall coat, tall hat,
chained ledger).

A gaunt collector in a long Velvet frock coat with pointed tails (Act 3's
triangles), silk-faced lapels, brass diamond buttons, bone collar points, a
tall stovepipe hat with a velvet band, a pale long-nosed face with an Ember
eye and a thin grin, and a heavy leather ledger chained to his wrist.
Elite: Gold F5 rim.
Tell (Ledger Slam): the ledger rises overhead on its chain; frame 4 glints
on the brass corner. Attack: the ledger slams down in front of him.

Round 3 (critics A and B, round 1): the coat lifted a step (V3 body, V4
lit planes, a V5 band on the shoulders and the silk lapels) so he no longer
melts into the velvet room, the rim carried down the coat's leading edge
and tails, the chain drawn as 2 x 2 links with Ink between them, four
distinct idle poses (breath, hat, ledger swing), a six-frame walk with true
passing poses, one smear frame, a 5 x 5 tell glint, the boots on the anchor
row, and a death that buckles, falls backwards and settles on his back with
his knees up, the hat rolling clear and the ledger open on the floor.
"""
import math

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (160, 112), "anchor": [80, 111], "tier": "elite", "ramp": "V", "prefix": "enemy_debt-collector",
        "ground": True}

COAT = pix.Mat(["V2", "V3", "V4", "V5"], line="V1", light=0.6, shadow=0.12)
LAPEL = pix.Mat(["V3", "V4", "V5", "V5"], line="V2", light=0.5, shadow=0.1, side=False)
TROUS = pix.Mat(["N2", "N3", "N4", "N4"], line="N1", light=0.3, shadow=0.25)
SKIN = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.3, shadow=0.3)
HAT = pix.Mat(["N2", "N3", "N4", "N5"], line="N1", light=0.3, shadow=0.2)
BOOT = pix.Mat(["N1", "N2", "N3", "N3"], line="N1", light=0.3, shadow=0.2, side=False)
BONE = pix.Mat(["N6", "N7", "N8", "N8"], line="N4", light=0.4, shadow=0.1, side=False)
LEATHER = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.3, shadow=0.25)
RIM = "F5"
HIP = (80, 92)


def ledger(f, c, centre, ang, flat_open=False):
    """A thick ledger, ang in degrees (0 = spine left, flat). Brass corners.
    flat_open: lying open on the floor, pages up."""
    cx, cy = centre
    if flat_open:
        pages = c.poly([(cx - 11, cy - 1), (cx - 1, cy - 4), (cx, cy - 3), (cx + 1, cy - 4), (cx + 11, cy - 1),
                        (cx + 11, cy + 1), (cx - 11, cy + 1)])
        f.add(pages, BONE, shadow=0)
        f.add(c.rect(cx - 12, cy + 1, cx + 12, cy + 3), LEATHER, shadow=0)
        f.over(c.line((cx, cy - 3), (cx, cy + 0.5), 1.0), "N5")
        for x in (cx - 11.5, cx + 11.5):
            f.over(c.ellipse(x, cy + 2, 1.0, 1.0), "W5")
        return (cx - 12, cy + 2), (cx + 11, cy + 1)
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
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


def hat_shape(c, centre, ang):
    """The stovepipe on its own (knocked off): crown, band and brim about the
    hat's centre, rotated by ang."""
    cx, cy = centre

    def h(x, y):
        return pix.rot((cx + x, cy + y), (cx, cy), ang)
    crown = c.poly([h(-5.5, -8), h(5.5, -8), h(5.5, 7), h(-5.5, 7)])
    brim = c.poly([h(-9, 6.5), h(9, 6.5), h(9, 8.8), h(-9, 8.8)])
    band = c.poly([h(-5.2, 3), h(5.2, 3), h(5.2, 5), h(-5.2, 5)])
    return crown | brim, band


def chain_links(f, c, pts):
    """2 x 2 links (N6 and N7 alternately) on an Ink backing, one link every
    3 px along the chain's path."""
    back = c.empty()
    for i in range(len(pts) - 1):
        back |= c.capsule(pts[i], pts[i + 1], 1.7)
    f.over(back, "N1")
    # resample by arc length
    dist = [0.0]
    for i in range(1, len(pts)):
        dist.append(dist[-1] + math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]))
    s, k = 1.0, 0
    while s < dist[-1] - 1:
        j = max(i for i in range(len(dist)) if dist[i] <= s)
        j = min(j, len(pts) - 2)
        t = (s - dist[j]) / max(dist[j + 1] - dist[j], 1e-6)
        x = pts[j][0] + (pts[j + 1][0] - pts[j][0]) * t
        y = pts[j][1] + (pts[j + 1][1] - pts[j][1]) * t
        f.over(c.rect(int(x) - 0.5, int(y) - 0.5, int(x) + 1.5, int(y) + 1.5), "N7" if k % 2 == 0 else "N6")
        s += 3.0
        k += 1


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(160, 112)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    lean = p.get("lean", 0.0)
    fall_ang, ftx, fty = p.get("fall", (0.0, 0.0, 0.0))
    total = lean + fall_ang
    pivot = (80, 110)
    dead = p.get("dead", False)

    def P(x, y):
        q = pix.rot((x + dx, y + dy), pivot, lean)
        if fall_ang or ftx or fty:
            q = pix.rot(q, HIP, fall_ang)
            q = (q[0] + ftx, q[1] + fty)
        return q

    feet = p.get("feet", ((75 + dx, 108, 0), (85 + dx, 108, 0)))   # rear, front: x, y, lift
    knee_bend = p.get("knee_bend", 1)

    def leg(hip, foot, front):
        fx, fy, lift = foot
        fo = (fx, fy - lift)
        kn = ik(hip, fo, 9.5, 9.5, bend=knee_bend)
        m = c.capsule(hip, kn, 2.7, 2.3) | c.capsule(kn, fo, 2.3, 2.0)
        f.add(m, TROUS)
        # boot: toe forward (right) unless the body lies down
        boot_ang = p.get("boot_ang", 0)
        b = [pix.rot(pt, fo, boot_ang) for pt in ((fo[0] - 3, fo[1] - 1), (fo[0] + 6 + front, fo[1] + 1),
                                                 (fo[0] + 6 + front, fo[1] + 2.2), (fo[0] - 3, fo[1] + 2.2))]
        f.add(c.poly(b), BOOT, shadow=0)

    # rear leg
    leg(P(77, 92), feet[0], 0)
    # rear arm holding the chain
    sh_b = P(75, 66)
    hb = P(*p.get("hand_b", (72, 86)))
    eb = ik(sh_b, hb, 10, 10, bend=1)
    f.add(c.capsule(sh_b, eb, 2.8, 2.4) | c.capsule(eb, hb, 2.4, 2.0), COAT)
    f.add(c.ellipse(hb[0], hb[1], 2.2, 2.0), SKIN, shadow=0)
    # front leg
    leg(P(82, 92), feet[1], 1)
    # frock coat: narrow shoulders, long pointed tails
    tail = p.get("tail", 0.0)
    coat = c.poly([P(72, 62), P(88, 62), P(91, 80), P(94, 100 + tail * 0.3), P(86, 96), P(80, 101), P(74, 96),
                   P(64 - tail, 102 + tail * 0.5), P(68, 80)])
    f.add(coat, COAT, rim="all")
    # V5 band across the shoulders (the lit plane under the key light)
    f.over(c.poly([P(72.5, 62), P(87.5, 62), P(87.8, 64.2), P(72.2, 64.2)]) & coat, "V5")
    # silk lapels and bone collar points (triangles)
    f.add(c.poly([P(79.5, 62), P(86.5, 62), P(82, 77)]), LAPEL, shadow=0)
    f.add(c.poly([P(78, 61), P(84, 61), P(80, 68)]) | c.poly([P(83, 61), P(89, 60), P(85, 66)]), BONE, shadow=0)
    # brass diamond buttons
    for k in range(3):
        x, y = P(86, 72 + k * 6)
        f.over(c.poly([(x, y - 1.6), (x + 1.4, y), (x, y + 1.6), (x - 1.4, y)]), "W5")
    # head: long face, long nose
    hx, hy = P(83, 55)
    head = c.ellipse(hx, hy, 4.6, 6.0, rot=-total) | c.poly([P(86, 53), P(91, 57), P(86, 57)])
    f.add(head, SKIN)
    ex, ey = P(85, 54)
    f.px(int(ex), int(ey), "N3" if dead else "F3")
    f.over(c.line(P(84, 59), P(87, 58.5), 1.0), "N3")
    # tall stovepipe hat with a velvet band and brim (or knocked off)
    hat_off = p.get("hat_off")
    if hat_off is None:
        tilt = p.get("tilt", 0.0)
        hd = p.get("hat_dy", 0)
        crown = c.poly([P(77 + tilt, 35 + hd), P(88 + tilt, 35 + hd), P(88, 49), P(77, 49)])
        brim = c.poly([P(73.5, 48.5), P(91.5, 48.5), P(91.5, 50.8), P(73.5, 50.8)])
        f.add(crown | brim, HAT)
        f.over(c.poly([P(77.3, 45), P(87.7, 45), P(87.8, 47), P(77.2, 47)]) & crown, "V4")
    else:
        hm, band = hat_shape(c, hat_off[:2], hat_off[2])
        f.add(hm, HAT)
        f.over(band & hm, "V4")
    # front arm and the chained ledger
    sh_f = P(86, 66)
    hf = P(*p.get("hand_f", (96, 82)))
    ef = ik(sh_f, hf, 10, 10, bend=p.get("bend_f", -1))
    lc = p.get("ledger_at", (hf[0] + 6, hf[1] + 4))
    lang = p.get("ledger_ang", 10)
    # chain from the rear hand to the ledger spine, sagging (never through the floor)
    pts = []
    n = 14
    for i in range(n + 1):
        t = i / n
        x = hb[0] + (lc[0] - hb[0]) * t
        y = hb[1] + (lc[1] - hb[1]) * t + math.sin(t * math.pi) * p.get("sag", 6)
        pts.append((x, min(y, 109.5)))
    chain_links(f, c, pts)
    f.add(c.capsule(sh_f, ef, 3.0, 2.6) | c.capsule(ef, hf, 2.6, 2.2), COAT)
    spine, corner = ledger(f, c, lc, lang, flat_open=p.get("ledger_open", False))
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
        glint(f, int(corner[0]), int(corner[1]), size=3)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.8, rim_side=0.62)


def frames():
    out = {}
    # idle: a slow breath (shoulders and hat 1 px), the hat settling a
    # further pixel, the ledger swinging 1 to 2 px on its chain
    idle = ((0, 0, (96, 82), 10, 6, 0.0, (72, 86)),
            (-1, 0, (97, 81), 5, 7, 0.6, (72, 85)),
            (-1, -1, (98, 81), 1, 8, 1.2, (73, 85)),
            (0, 0, (95, 83), 15, 7, 0.6, (71, 86)))
    out["idle"] = [draw(dict(dy=d, hat_dy=hd, hand_f=hf, ledger_ang=la, sag=sg, tail=tl, hand_b=hb))
                   for d, hd, hf, la, sg, tl, hb in idle]
    # walk: contact, down, passing, contact, down, passing (legs swap), the
    # body 1 px up on the passing frames, tails and ledger swinging opposite
    R, F = 0, 1
    walk = (
        (0, ((72, 108, 0), (89, 108, 0)), 1.5, (94, 82), 14),
        (1, ((76, 108, 2), (86, 108, 0)), 1.0, (95, 83), 10),
        (-1, ((82, 108, 4), (81, 108, 0)), 0.0, (97, 82), 4),
        (0, ((89, 108, 0), (72, 108, 0)), -0.5, (98, 81), 0),
        (1, ((86, 108, 0), (76, 108, 2)), 0.0, (97, 82), 4),
        (-1, ((81, 108, 0), (82, 108, 4)), 1.0, (95, 82), 10),
    )
    out["move"] = [draw(dict(dy=bob, feet=ft, tail=tl, hand_f=hf, ledger_ang=la, sag=6 + (k % 3), lean=3,
                             hand_b=(72 + (k % 3) - 1, 86)))
                   for k, (bob, ft, tl, hf, la) in enumerate(walk)]
    w0 = dict(hand_f=(92, 70), ledger_at=(98, 66), ledger_ang=-20, lean=-2, sag=3)
    w1 = dict(hand_f=(88, 48), bend_f=1, ledger_at=(90, 38), ledger_ang=-60, lean=-5, sag=1, tilt=-1)
    w2 = dict(hand_f=(86, 44), bend_f=1, ledger_at=(84, 32), ledger_ang=-80, lean=-6, sag=0, tilt=-2)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(hand_f=(102, 56), ledger_at=(112, 54), ledger_ang=-30, lean=4, dx=2, sag=2)
    a1 = dict(hand_f=(106, 84), ledger_at=(118, 96), ledger_ang=15, lean=8, dx=4, sag=3, tail=2)
    a2 = dict(hand_f=(104, 90), ledger_at=(116, 104), ledger_ang=0, lean=7, dx=4, sag=4, tail=2, dust=4)
    a3 = dict(hand_f=(100, 88), ledger_at=(114, 104), ledger_ang=0, lean=5, dx=3, sag=5, tail=1, dust=9)
    out["attack"] = [draw(a0), draw(a1, sm=((88, 66), 36, 27, 310, 60)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-4, lean=-8, hand_f=(94, 72), ledger_at=(100, 76), ledger_ang=30, tilt=-2, sag=8)),
                   draw(dict(dx=-2, lean=-4, hand_f=(95, 78), ledger_at=(101, 82), ledger_ang=20, sag=7))]
    out["death"] = death()
    return out


def death():
    """Recoil, knees buckle, a backwards fall (the hat flies off), the back
    hits the floor with a bounce, then he settles on his back with his
    knees up, the hat rolling clear and stopping, the ledger landing open."""
    d = []
    d.append(draw(dict(dx=-3, lean=-10, hand_f=(94, 66), ledger_at=(100, 70), ledger_ang=40, tilt=-3)))
    d.append(draw(dict(fall=(-16, -3, 5), feet=((76, 108, 0), (86, 108, 0)), hand_f=(98, 58), hand_b=(68, 76),
                       ledger_at=(108, 60), ledger_ang=70, sag=2, hat_off=(76, 36, -22))))
    d.append(draw(dict(fall=(-42, -6, 8), feet=((80, 108, 0), (92, 106, 3)), hand_f=(100, 62), hand_b=(66, 78),
                       ledger_at=(114, 74), ledger_ang=110, sag=4, hat_off=(58, 52, -70), tail=2)))
    for k in range(3, 7):
        d.append(lie(k))
    return d


def lie(k):
    """Lying on his back, head to the left, face up, knees up (k 3 is the
    impact bounce; 4 to 6 settle)."""
    f = pix.Frame(160, 112)
    c = f.c
    up = {3: 4, 4: 1, 5: 0, 6: 0}[k]          # bounce: shoulders and head lift
    hip = (76, 104)
    sh = (52, 104 - up)
    # the far leg (behind the body): knee up, in the last frame slid flat
    far_foot = {3: (90, 106), 4: (91, 109), 5: (92, 109), 6: (108, 109)}[k]
    near_foot = {3: (85, 105), 4: (87, 109), 5: (88, 109), 6: (90, 109)}[k]

    def leg(h, foot):
        kn = ik(h, foot, 18, 18, bend=1)
        f.add(c.capsule(h, kn, 2.9, 2.5) | c.capsule(kn, foot, 2.5, 2.1), TROUS)
        f.add(c.poly([(foot[0] - 3, foot[1] - 3), (foot[0] + 3, foot[1] - 5), (foot[0] + 5, foot[1] + 2),
                       (foot[0] - 3, foot[1] + 3)]), BOOT, shadow=0)
    # the chain trails from his far hand along the floor to the ledger
    hand_b = (62, 110)
    lc = {3: (116, 90), 4: (121, 106), 5: (124, 108), 6: (124, 108)}[k]
    pts = []
    for i in range(15):
        t = i / 14
        x = hand_b[0] + (lc[0] - hand_b[0]) * t
        y = hand_b[1] + (lc[1] - hand_b[1]) * t + (math.sin(t * math.pi) * 3 if k == 3 else 0)
        pts.append((x, min(y, 110.5)))
    leg((75, 103), far_foot)
    chain_links(f, c, pts)
    # coat skirt spread on the floor, one pointed tail
    skirt = c.poly([(64, 102), (80, 101), (97, 108), (104, 112), (62, 112)])
    f.add(skirt, COAT, rim="all")
    # torso: the frock coat seen lying, front (buttons) up
    torso = c.poly([(sh[0] - 3, sh[1] - 3), (sh[0] + 4, sh[1] - 6), (hip[0] + 1, hip[1] - 6), (hip[0] + 6, hip[1] - 1),
                    (hip[0] + 4, 112), (sh[0] - 4, 112)])
    f.add(torso, COAT, rim="all")
    f.over(c.poly([(sh[0] + 4, sh[1] - 6), (hip[0] + 1, hip[1] - 6), (hip[0] + 1.5, hip[1] - 4.5), (sh[0] + 4, sh[1] - 4.5)]) & torso, "V5")
    f.add(c.poly([(sh[0] + 1, sh[1] - 5), (sh[0] + 12, sh[1] - 5.5), (sh[0] + 4, sh[1] - 1)]), LAPEL, shadow=0)
    for i in range(3):
        x, y = sh[0] + 9 + i * 6, sh[1] - 3.5 + up * (i / 3.0) * 0.5
        f.over(c.poly([(x - 1.6, y), (x, y - 1.4), (x + 1.6, y), (x, y + 1.4)]), "W5")
    f.add(c.poly([(sh[0] - 4, sh[1] - 4), (sh[0] + 1, sh[1] - 6), (sh[0], sh[1] - 1)]), BONE, shadow=0)
    # head, face up, long nose pointing at the ceiling
    hx, hy = sh[0] - 9, sh[1] + 1 - up * 0.5
    f.add(c.ellipse(hx, hy, 6.0, 4.6) | c.poly([(hx, hy - 3), (hx + 3.5, hy - 9.5), (hx + 5.5, hy - 2.5)]), SKIN)
    f.over(c.line((hx - 2, hy - 2), (hx - 0.5, hy - 2), 1.0), "N3")
    f.over(c.line((hx + 4, hy - 1), (hx + 5.5, hy + 0.5), 1.0), "N3")
    # near leg, knee up
    leg((78, 104), near_foot)
    # near arm: across the belly; in the last frame it has slid to the floor
    s_ = (sh[0] + 3, sh[1] - 2)
    hand = {3: (66, 95), 4: (70, 99), 5: (71, 99), 6: (68, 109)}[k]
    el = ik(s_, hand, 10, 10, bend=-1 if k < 6 else 1)
    f.add(c.capsule(s_, el, 3.0, 2.6) | c.capsule(el, hand, 2.6, 2.2), COAT)
    f.add(c.ellipse(hand[0], hand[1], 2.3, 2.1), SKIN, shadow=0)
    # the hat: in the air on the bounce, then on its side rolling clear
    hat = {3: (36, 82, -120), 4: (32, 104, -90), 5: (25, 104, -96), 6: (22, 104, -90)}[k]
    hm, band = hat_shape(c, hat[:2], hat[2])
    f.add(hm, HAT)
    f.over(band & hm, "V4")
    # the ledger: closed in the air, landing, then open on the floor
    if k <= 4:
        ledger(f, c, lc, {3: 150, 4: 178}[k])
    else:
        ledger(f, c, (lc[0], lc[1] - 1), 0, flat_open=True)
    return f.render(rim_key=RIM, rim_top=0.8, rim_side=0.62)
