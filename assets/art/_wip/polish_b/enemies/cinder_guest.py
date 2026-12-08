"""Cinder Guest (cinder_guest; Act 1 grunt variant of The Ember Wedding, 46 px with the hat).

A wedding guest burnt to a cinder and still dressed for it: a hunched,
pear-shaped coal of a body in a scorched Wine tailcoat whose torn hem still
smoulders, a crushed top hat with a glowing band, a Bone cravat, and over
the shoulder the leg of the banquet table, alight at its end (the oversized
feature; the grunt's club). Ember cracks in the body breathe through the
idle. It dies as the grunt does not: it crumbles to a heap of ash and
embers and the hat lands on top (the game then lays its fire patch).

Grunt moveset and timings (club_lunge 0.45 s tell): the brand goes up and
back with the glint at params.glint (-14, -46); one fire-edged smear frame.
Materials (four): char, Wine cloth, Bone linen, live ember.
Act 1 rim: Bone N7, 1 px (it reads as ash on the char). Master palette plus
Hearthlight H only, the ramp the bible allows in Ember Wedding rooms.
"""
import math

import numpy as np
from PIL import Image

import pix
from enemies.rig import ik, glint, smear
import fix

SPEC = {
    "cell": (96, 80), "anchor": [48, 79], "ramp": "H", "prefix": "enemy_cinder-guest", "act": 1,
    "timing": {
        "idle": ([150] * 4, True), "move": ([100] * 6, True), "windup": ([60, 100, 100, 300], False),
        "attack": ([70, 70, 80, 80], False), "hurt": ([80, 80], False), "death": ([80] * 6 + [400], False),
    },
}
GLINT = (-14, -46)   # data/enemies.json cinder_guest params.glint
GROUND = 78

CHAR = pix.Mat(["N2", "N3", "N4", "N5"], line="N1", light=0.2, shadow=0.35)
CHAR_DK = pix.Mat(["N1", "N2", "N3"], line="N1", light=0.2, shadow=0.35, hl=False)
COAT = pix.Mat(["F1", "F2", "F3"], line="H1", light=0.16, shadow=0.34, hl=False)
BELLY = pix.Mat(["N2", "N3", "N4", "N4"], line="N1", light=0.18, shadow=0.35, hl=False)
COAT_DK = pix.Mat(["H1", "F1", "F2"], line="H1", light=0.2, shadow=0.3, hl=False)
LINEN = pix.Mat(["N6", "N7", "N8"], line="N5", light=0.4, shadow=0.2, hl=False, side=False)
HAT = pix.Mat(["N3", "N4", "N4"], line="N1", flat=True, hl=False, side=False)
HEAD = pix.Mat(["N3", "N4", "N4"], line="N2", light=0.3, shadow=0.3, hl=False, side=False)
WOOD = pix.Mat(["W1", "W2", "W3"], line="W1", light=0.3, shadow=0.3, hl=False, side=False)
COAL = pix.Mat(["H2", "H3", "H4", "H5"], line="H1", light=0.4, shadow=0.2, side=False)
RIM = "N7"
GLOW = ("H3", "H4", "H5", "H6")


def flame(f, c, x, y, k, big=1.0):
    """A torch flame rising from (x, y), about 8 px tall at big = 1: an H3
    skirt, an H4 body, an H5 heart and a 2 x 3 H6 core; three licks trade places."""
    shapes = [((0, 1), (-4, -3), (-1, -6), (0, -10), (2, -6), (4, -3)), ((0, 1), (-4, -2), (-2, -7), (-1, -9), (2, -5), (4, -4)),
              ((0, 1), (-3, -4), (0, -6), (2, -11), (3, -5), (4, -2)), ((0, 1), (-4, -3), (-1, -5), (1, -9), (2, -6), (4, -3))]
    sh = shapes[k % 4]

    def lick(sx, sy):
        return c.poly([(x + a * sx * big, y + b * sy * big) for (a, b) in sh])
    m = lick(1.0, 1.0) | c.ellipse(x, y - 2, 3.6 * big, 3.0 * big)
    f.post(m, "H4")
    f.post(m & ~lick(0.86, 0.9) & c.rect(0, 0, 96, int(y - 4 * big)), "H3")
    inner = lick(0.6, 0.66) | c.ellipse(x, y - 2, 2.4 * big, 2.2 * big)
    f.post(inner & m, "H5")
    core = c.rect(int(x) - 1, int(y) - 4, int(x) + 1, int(y) - 1) | c.rect(int(x) - 1, int(y) - 2, int(x) + 2, int(y))
    f.post(core & m, "H6")


def brand(f, c, hand, ang, k=0, lit=True, length=24.0):
    """The table leg: a turned, charred post through the hand at ang degrees
    (0 = pointing right, -90 = up), a coal-bright end. Returns the end point."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    butt = (hand[0] - ux * 5, hand[1] - uy * 5)
    end = (hand[0] + ux * length, hand[1] + uy * length)
    mid = (hand[0] + ux * length * 0.55, hand[1] + uy * length * 0.55)
    post = c.capsule(butt, mid, 1.6, 2.1) | c.capsule(mid, end, 2.1, 2.7)
    # the turned collar of a table leg
    post |= c.ellipse(mid[0], mid[1], 2.9, 2.9)
    f.add(post, WOOD, shadow=1, rim=True)
    head = c.ellipse(end[0] - ux * 1.0, end[1] - uy * 1.0, 3.4, 3.4)
    f.add(head, COAL, shadow=0, rim=False)
    f.over(c.ellipse(end[0] + ux * 0.5, end[1] + uy * 0.5, 2.0, 2.0), "H6" if k % 2 else "H5")
    return end


def cracks(f, c, body_m, B, k):
    """Three branching ember cracks of different lengths (a long forked one
    down the belly, a shorter fork in the coat's back, a short spur at the
    hip). Trunks are 2 px with a hot core, forks 1 px wide and 3 px or more
    long; their brightness breathes with k."""
    seams = (
        ([(55, 51), (53, 55), (54, 59), (51, 65)], [((53, 55), (50, 57)), ((54, 59), (57, 62))]),
        ([(42, 49), (40, 54), (41, 59)], [((40, 54), (37, 58))]),
        ([(46, 62), (44, 66)], [((45, 64), (42, 64))]),
    )
    for i, (trunk, forks) in enumerate(seams):
        g = (k // 2 + i) % 2
        tm = c.empty()
        pts = [B(*q) for q in trunk]
        for a, b in zip(pts[:-1], pts[1:]):
            tm |= c.line(a, b, 1.35)
        fm = c.empty()
        for (q0, q1) in forks:
            fm |= c.line(B(*q0), B(*q1), 1.0)
        last = c.line(pts[-2], pts[-1], 1.0)
        f.over((tm | fm) & body_m, GLOW[1 + g])
        core = c.empty()
        for a, b in zip(pts[:-2], pts[1:-1]):
            if i == 0:
                core |= c.line(a, b, 1.0)
        f.over(core & body_m, GLOW[2 + g])


def draw(p, flash=False):
    f = pix.Frame(96, 80)
    c = f.c
    bx, by = p.get("bx", 0), p.get("by", 0)
    lean = p.get("lean", 8)
    k = p.get("k", 0)
    hip = (47 + bx, 66 + by)

    def B(x, y):
        return pix.rot((x + bx, y + by), hip, lean)

    front_club = p.get("club_front", False)
    hand = p.get("hand", (55, 57))
    hand = (hand[0] + bx, hand[1] + by)
    ang = p.get("club_ang", -128)
    end = None
    # coat tails behind
    tl = p.get("tails", 0)
    t1 = B(33 - tl, 75 - abs(tl) * 0.5)
    t2 = B(39 - tl * 0.6, 77 - abs(tl) * 0.4)
    t1 = (t1[0], min(t1[1], GROUND - 2.0))
    t2 = (t2[0], min(t2[1], GROUND - 1.0))
    # swallowtails: two long points with a notch of background between them
    tail_a = c.poly([B(37, 52), B(43, 56), (t1[0] + 2.5, t1[1]), (t1[0], t1[1])])
    tail_b = c.poly([B(41, 58), B(47, 62), (t2[0] + 3, t2[1]), (t2[0], t2[1] - 0.5)])
    f.add(tail_a, COAT_DK, shadow=1)
    f.add(tail_b, COAT, shadow=1)
    # smouldering hems
    f.over(c.ellipse(t1[0] + 1.5, t1[1] - 0.5, 2.0, 1.4) & tail_a, GLOW[1 + k % 2])
    f.over(c.ellipse(t2[0] + 1.5, t2[1] - 0.5, 2.0, 1.4) & tail_b, GLOW[1 + (k + 1) % 2])
    if not front_club and p.get("club", True):
        end = brand(f, c, hand, ang, k)
    # rear arm
    hb = p.get("hand_b", (40, 66))
    hb = (hb[0] + bx, hb[1] + by)
    sb = B(42, 52)
    eb = ik(sb, hb, 8, 8, bend=p.get("bend_b", 1))
    f.add(c.capsule(sb, eb, 3.0, 2.4) | c.capsule(eb, hb, 2.4, 2.2), COAT_DK, shadow=1)
    f.add(c.ellipse(hb[0], hb[1], 2.4, 2.4), CHAR_DK, shadow=0, rim=False)
    # legs: short, bowed, charred; flat scorched shoes
    feet = p.get("feet", ((42, 0), (53, 0)))
    for i, (fx, lift) in enumerate(feet):
        mat = CHAR_DK if i == 0 else CHAR
        top = (hip[0] + (-4 if i == 0 else 4), hip[1] + 1)
        foot = (fx, GROUND - 1.5 - lift)
        knee = ik(top, foot, 6.5, 6.5, bend=-1)
        f.add(c.capsule(top, knee, 3.2, 2.6) | c.capsule(knee, foot, 2.6, 2.2), mat, shadow=1, rim=False)
        f.add(c.rect(int(foot[0]) - 3, int(foot[1]) - 1, int(foot[0]) + 5, int(foot[1]) + 2), mat, shadow=0, rim=False, clean=False)
    # body: a pear in a tailcoat, hunched forward
    bc = B(47, 56)
    rise = p.get("rise", 0)
    body = c.ellipse(bc[0], bc[1] + 2, 10.5, 11.5) | c.ellipse(bc[0] + 1.5, bc[1] - 6 - rise, 8.0, 7.0 + rise * 0.5)
    # the charred body shows where the coat is cut away at the front (a tailcoat,
    # not a shell): belly and shirt front in char, the coat over the back and shoulder
    body = f.add(body, BELLY, shadow=2)
    cut = c.poly([B(51, 40), B(70, 40), B(70, 80), B(43, 80), B(46, 67), B(50, 58)])
    coat = f.add(body & ~cut, COAT, shadow=0, cast=False, clean=False)
    # the coat's front edge catches the brand's light; a dark lapel line and two buttons
    right = np.zeros_like(coat)
    right[:, :-1] = coat[:, 1:]
    f.over(coat & ~right & cut_near(coat, cut), "H3")
    f.over(c.line(B(48.5, 46), B(46.5, 56), 1.0) & coat, "H1")
    f.over(c.line(B(46.5, 56), B(43, 62), 1.0) & coat, "H1")
    cracks(f, c, body, B, k)
    cv = B(54, 48)
    f.add(c.poly([(cv[0] - 3, cv[1] - 1), (cv[0] + 4, cv[1] - 1), (cv[0] + 2, cv[1] + 6), (cv[0] - 1, cv[1] + 6)]), LINEN,
          shadow=1, rim=False)
    # head: a coal, pushed forward and low. Face a step lighter than the hat
    # and collar, an N2 shadow line under the brim, one dark socket with an
    # Ember eye, a Hearth rim on the brow and cheek (the brand lights it).
    hd = B(53 + p.get("head_dx", 0), 43 + p.get("head_dy", 0) - rise)
    hx, hy = int(round(hd[0])), int(round(hd[1]))
    head = c.ellipse(hx, hy, 6.4, 6.0) | c.rect(hx + 1, hy + 1, hx + 8, hy + 5)
    head = f.add(head, HEAD, shadow=0, cast=False)
    right = np.zeros_like(head)
    right[:, :-1] = head[:, 1:]
    front = head & ~right                      # the face's leading edge
    f.over(front & c.rect(0, hy - 3, 96, hy + 4), "H5")
    f.over(head & c.rect(hx - 2, hy - 3, hx + 8, hy - 2), "H5")   # brow ridge: 1 px rim the whole width of the face
    f.over(head & c.rect(0, hy - 4, 96, hy - 3), "N2")            # shadow under the brim
    f.over(head & c.rect(0, 0, hx - 2, 80) & c.rect(0, hy - 3, 96, 80), "N3")   # back of the skull
    # Bone rim on the back of the skull (Act 1 rim, art bible 4.6 rule 3)
    lft = np.zeros_like(head)
    lft[:, 1:] = head[:, :-1]
    bl = np.zeros_like(body)
    bl[:, 1:] = body[:, :-1]
    f.over(head & ~lft & ~bl & ~body & c.rect(0, hy - 3, 96, hy + 4), RIM)
    if p.get("dead"):
        f.over(c.rect(hx + 1, hy - 1, hx + 6, hy + 1) & head, "N1")
    else:
        f.over(c.rect(hx + 1, hy - 2, hx + 6, hy + 1) & head, "N1")
        f.over(c.rect(hx + 3, hy - 2, hx + 5, hy), "F3")           # the eye: a full 2 x 2 Ember block in the dark socket
    # mouth: a seam of fire that opens with the tell
    mo = p.get("mouth", 0)
    f.over(c.rect(hx + 2, hy + 3, hx + 7, hy + 4 + mo) & head, GLOW[min(3, 1 + mo + k % 2)])
    # top hat, crushed and tipped back, the band glowing at the foot of the crown
    ht = p.get("hat", (0, 0, -7))
    if ht is not None:
        hat(f, c, hx - 1 + ht[0], hy - 6 + ht[1], ht[2], k)
    # front arm and (in swings) the brand in front of everything
    sh_pt = B(50, 51)
    ef = ik(sh_pt, hand, 8, 8, bend=p.get("bend_f", 1))
    if front_club and p.get("club", True):
        end = brand(f, c, hand, ang, k, length=p.get("club_len", 24.0))
    f.add(c.capsule(sh_pt, ef, 3.2, 2.6) | c.capsule(ef, hand, 2.6, 2.3), COAT, shadow=1)
    f.add(c.ellipse(hand[0], hand[1], 2.6, 2.6), CHAR, shadow=0, rim=False)
    # torn cuff ember
    f.over(c.ellipse(ef[0], ef[1] + 1, 1.2, 1.2), GLOW[1 + (k + 1) % 2])
    if end is not None and p.get("flame", True):
        a = math.radians(ang)
        flame(f, c, end[0] + math.cos(a) * 2, end[1] + math.sin(a) * 2 - 1, k, p.get("flame_big", 1.0))
    for (m, key) in p.get("fx", ()):
        f.post(m(c), key)
    for (sx, sy, key) in p.get("sparks", ()):
        f.post(c.rect(sx, sy, sx + 2, sy + 2), key)
    if p.get("glint"):
        glint(f, p["glint"][0], p["glint"][1], size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.5, rim_side=0.32, keep_flash=("F3",))


def cut_near(coat, cut):
    """Coat pixels whose right neighbour is the cut-away front (not the air)."""
    sh = np.zeros_like(cut)
    sh[:, :-1] = cut[:, 1:]
    return sh


def hat(f, c, x, y, tilt, k=0):
    """Top hat with its brim centred on (x, y), tilted by tilt degrees: a
    tall narrow crown (9 wide) on a wide brim (17), the glowing band at the
    foot of the crown, a lit top edge so it parts from the wall."""
    def T(u, v):
        return pix.rot((x + u, y + v), (x, y), tilt)
    brim = c.poly([T(-8.5, 0), T(8.5, 0), T(8.5, 2.2), T(-8.5, 2.2)])
    crown = c.poly([T(-4.5, -11), T(4.5, -11.6), T(4.2, 0), T(-4.2, 0)])
    # the crush: a dent in the crown's top
    crown &= ~c.ellipse(*T(1.5, -12.4), 2.4, 1.6)
    crown = f.add(crown, HAT, shadow=0, rim=False)
    brim = f.add(brim, HAT, shadow=0, rim=False)
    up = np.zeros_like(crown)
    up[1:, :] = crown[:-1, :]
    f.over(crown & ~up & ~brim, RIM)                       # Bone rim: top edge
    left = np.zeros_like(crown)
    left[:, 1:] = crown[:, :-1]
    f.over(crown & ~left & ~brim & c.poly([T(-9, -12), T(9, -12), T(9, -3), T(-9, -3)]), RIM)    # Bone rim: the back of the crown
    upb = np.zeros_like(brim)
    upb[1:, :] = brim[:-1, :]
    f.over(brim & ~upb & ~crown, RIM)                      # Bone rim: the brim's top face
    band = c.poly([T(-5, -2.8), T(5, -2.8), T(5, 0), T(-5, 0)]) & crown & ~brim
    f.over(band, GLOW[1 + k % 2])
    f.over(band & c.poly([T(-1, -2.8), T(2, -2.8), T(2, 0), T(-1, 0)]), GLOW[2 + k % 2])


def frames():
    out = {}
    gx, gy = SPEC["anchor"][0] + GLINT[0], SPEC["anchor"][1] + GLINT[1]
    # idle: a heavy smoulder; the cracks and the hat band breathe, the flame licks
    idle = []
    for k, (by, rise, tl) in enumerate(((1, 0, 0), (0, 0, 0), (0, 1, 1), (1, 1, 1))):
        idle.append(draw(dict(by=by, rise=rise, tails=tl, k=k, hand=(65, 59 + by - rise), club_ang=-80 + (k // 2) * 2,
                              club_front=True, club_len=21.0)))
    out["idle"] = idle
    # move: a rolling waddle, brand on the shoulder, tails swinging
    cyc = [
        dict(by=0, feet=((39, 0), (56, 0)), hand_b=(43, 66), tails=2),
        dict(by=1, feet=((43, 3), (54, 0)), hand_b=(41, 67), tails=1),
        dict(by=0, feet=((49, 2), (51, 0)), hand_b=(39, 66), tails=0),
        dict(by=0, feet=((56, 0), (40, 0)), hand_b=(38, 65), tails=-1),
        dict(by=1, feet=((54, 0), (44, 3)), hand_b=(40, 66), tails=0),
        dict(by=0, feet=((51, 0), (49, 2)), hand_b=(42, 67), tails=1),
    ]
    out["move"] = [draw(dict(lean=11, k=i, hand=(66, 58 - (i % 3 == 1)), club_ang=-74 - 3 * (i % 3 == 1), club_front=True, club_len=21.0, **q)) for i, q in enumerate(cyc)]
    # windup: rocks back, the brand hauled up and behind; mouth opens; glint on the coal
    w0 = dict(by=1, lean=4, hand=(56, 54), club_ang=-140, k=0, tails=1, club_front=True)
    w1 = dict(bx=-2, by=2, lean=-6, hand=(53, 47), club_ang=-146, k=1, mouth=1, tails=2, bend_f=-1, hat=(0, 0, -18))
    w2 = dict(bx=-3, by=3, lean=-11, hand=(52, 44), club_ang=-144, k=2, mouth=2, tails=3, bend_f=-1, hat=(0, 0, -20),
              flame_big=1.3, feet=((41, 0), (55, 0)))
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(dict(w2, k=3, glint=(gx, gy)))]
    # attack: the brand comes over and down in front (fire-edged smear), embers jump, recover
    def sm(c):
        return smear(c, (52, 52), 34, 27, 250, 20)

    def sm_edge(c):
        return smear(c, (52, 52), 34, 31, 250, 20)
    a0 = dict(bx=4, by=2, lean=20, hand=(63, 50), club_ang=10, club_front=True, k=0, mouth=2, tails=-2,
              feet=((40, 0), (60, 0)), fx=((sm, "H5"), (sm_edge, "H6")), hat=(-1, 0, -4), flame=False)
    a1 = dict(bx=7, by=4, lean=30, hand=(64, 61), club_ang=38, club_front=True, k=1, mouth=2, tails=-4,
              feet=((41, 0), (63, 0)), hat=(-1, 0, 4), flame_big=1.4,
              sparks=((88, 68, "H5"), (79, 66, "H6"), (91, 74, "H4")))
    a2 = dict(bx=6, by=3, lean=25, hand=(65, 62), club_ang=40, club_front=True, k=2, mouth=1, tails=-2,
              feet=((41, 0), (62, 0)), hat=(-1, 0, 1), flame_big=1.2, sparks=((92, 62, "H4"), (80, 60, "H5")))
    a3 = dict(bx=2, by=1, lean=14, hand=(62, 58), club_ang=-20, club_front=True, k=3, tails=0, feet=((41, 0), (57, 0)))
    out["attack"] = [draw(a0), draw(a1), draw(a2), draw(a3)]
    # hurt: knocked back, hat jumps, sparks shaken out
    out["hurt"] = [
        # the torso is thrown 3 px further back than before and the hat leaves the head
        draw(dict(bx=-6, by=0, lean=-18, hand=(52, 49), club_ang=-104, k=1, mouth=2, tails=-3, hat=(-3, -6, -36),
                  hand_b=(30, 58), head_dx=-1, feet=((41, 0), (54, 0)), sparks=((58, 34, "H5"), (34, 42, "H4"), (48, 28, "H6")))),
        draw(dict(bx=-4, by=1, lean=-10, hand=(54, 54), club_ang=-110, k=2, mouth=1, tails=-2, hat=(-2, -3, -26),
                  hand_b=(33, 62), feet=((41, 0), (54, 0)))),
    ]
    out["death"] = death()
    return fix.clean(out)


# --------------------------------------------------------------------------- death
def heap(f, c, w, h, k, cx=48):
    """The ash heap: a low mound, dark at the foot, live coals in it."""
    m = c.ellipse(cx, GROUND + 1, w, h) & c.rect(0, 0, 96, GROUND + 1)
    f.add(m, pix.Mat(["N2", "N3", "N4", "N5"], line="N1", light=0.25, shadow=0.3, side=False), shadow=0)
    coals = [(-7, -2), (3, -3), (9, -1), (-2, -5), (-12, -1), (13, -1)]
    for i, (dx, dy) in enumerate(coals):
        if abs(dx) < w - 3 and -dy < h - 1:
            f.over(c.rect(cx + dx, GROUND + dy - 1, cx + dx + 2, GROUND + dy + 1) & m, GLOW[1 + (i + k) % 3])
    return m


def death():
    out = []
    # 0: the blow; 1: it folds at the knees, the brand goes out of the hand
    out.append(draw(dict(bx=-3, lean=-12, hand=(56, 50), club_ang=-96, k=0, mouth=2, tails=-2, hat=(-2, -4, -34),
                         hand_b=(34, 58), dead=True, sparks=((62, 36, "H5"), (36, 42, "H4")))))
    out.append(draw(dict(bx=-2, by=6, lean=4, hand=(60, 62), club=False, k=1, mouth=1, tails=1, hat=(-3, -8, -50),
                         hand_b=(36, 70), feet=((40, 0), (56, 0)), dead=True,
                         sparks=((66, 44, "H5"), (30, 50, "H4"), (52, 30, "H6")))))
    # 2 to 6: the body breaks into coals and settles as a heap; the hat drops onto it; the coals dim
    #   (heap w, h, chunks [(x, y, r)], hat (x, y, tilt), brand (x, y, ang), sparks)
    sched = [
        (12, 6, [(46, 58, 6.5), (54, 52, 4.5), (40, 66, 4.0)], (48, 38, -30), (70, 70, 20),
         ((64, 48, "H5"), (34, 52, "H4"), (56, 40, "H6"), (42, 44, "H5"))),
        (14, 8, [(46, 64, 5.0), (56, 62, 3.6)], (49, 46, 10), (73, 74, 8),
         ((68, 52, "H4"), (30, 56, "H4"), (58, 44, "H5"))),
        (16, 9, [(47, 68, 3.0)], (49, 58, 24), (74, 75.5, 0), ((70, 58, "H4"), (28, 62, "H3"))),
        (17, 9, [], (50, 68, -8), (74, 75.5, 0), ((72, 64, "H3"),)),
        (17, 9, [], (50, 69, -6), (74, 75.5, 0), ()),
    ]
    chunk = pix.Mat(["N2", "N3", "N4"], line="N1", light=0.3, shadow=0.3, hl=False)
    for k, (w, h, chunks, ht, br, sparks) in enumerate(sched):
        f = pix.Frame(96, 80)
        c = f.c
        brand(f, c, (br[0] - 12, br[1]), br[2], k, length=22.0)
        heap(f, c, w, h, k)
        for (x, y, r) in chunks:
            m = c.ellipse(x, y, r, r * 0.9)
            f.add(m, chunk, shadow=0)
            f.over(c.line((x - r * 0.5, y), (x + r * 0.4, y + r * 0.4), 1.3) & m, GLOW[1 + k % 3])
        hat(f, c, ht[0], ht[1], ht[2], k)
        if k < 3:
            flame(f, c, br[0] + 12, br[1] - 2, k, 0.8)
        for (sx, sy, key) in sparks:
            f.post(c.rect(sx, sy, sx + 2, sy + 2), key)
        out.append(f.render(rim_key=RIM, rim_top=0.5, rim_side=0.3))
    return out
