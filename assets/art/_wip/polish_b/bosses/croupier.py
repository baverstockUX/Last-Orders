"""The Croupier (croupier; the Final Hand, 192 px, cell 384 x 256).

The House in person: far too tall and too thin, a floor-length Velvet
dealer's coat that flares to a harlequin hem of gold diamonds (he glides; no
feet show), a tailored chest with a brass waistcoat and a wine bow tie, high
pointed shoulders with gold epaulettes, a flared collar behind a smooth Bone
mask with a carved Ember smile and one Ember eye, and a tall top hat with a
gold band and a card tucked in it. Long arms in white gloves. Act 3 shapes:
triangles, diamonds, symmetry. Boss: Velvet V6 rim, 2 px on hat and shoulders.

Animations: idle (rolls a chip over his knuckles), move (glide), a tell and
a strike for each of Die Burst, Card Deal, Wheel Sweep, Roulette and Last
Wager, phase (the hand changes: a flourish of the coat and a tip of the hat),
hurt, dazed (a won Call: mask cracked, hat askew, bent double) and death (the
mask splits and the coat falls empty: the House was hollow).
PROPS: the current hand's emblem the view floats by his shoulder (dice,
cards, wheel).
"""
import math

import numpy as np

from bosslib import pix, ik, glint, smear, strokes, spark, flat

SPEC = {"cell": (384, 256), "anchor": [192, 255], "tier": "boss", "ground_each": True, "ramp": "V", "prefix": "boss_croupier"}

COAT = pix.Mat(["V3", "V4", "V5", "V5"], line="V1", light=0.14, shadow=0.3)
PANEL = pix.Mat(["V3", "V4", "V5", "V5"], line="V2", light=0.16, shadow=0.3, side=False)
CHEST = pix.Mat(["V3", "V4", "V5", "V5"], line="V1", light=0.3, shadow=0.3)
SLEEVE = pix.Mat(["V3", "V4", "V5", "V5"], line="V1", light=0.36, shadow=0.3, side=False)
SLEEVE_D = pix.Mat(["V2", "V3", "V4"], line="V1", light=0.3, shadow=0.3, hl=False, side=False)
COLLAR = pix.Mat(["V1", "V2", "V3"], line="V1", light=0.25, shadow=0.3, hl=False, side=False)
VEST = pix.Mat(["W2", "W3", "W4", "W5"], line="W1", light=0.3, shadow=0.2, side=False)
GOLD = pix.Mat(["W4", "W5", "F5", "F6"], line="W2", light=0.4, shadow=0.2, side=False)
MASK = pix.Mat(["N6", "N7", "N8", "N8"], line="N4", light=0.5, shadow=0.16)
SHIRT = pix.Mat(["N6", "N7", "N8"], line="N4", light=0.4, shadow=0.2, hl=False, side=False)
GLOVE = pix.Mat(["N6", "N7", "N8"], line="N4", light=0.45, shadow=0.2, hl=False, side=False)
HAT = pix.Mat(["V2", "V2", "V3"], line="N1", hl=False, side=False, flat=True)
CARD = pix.Mat(["N6", "N7", "N8"], line="N3", light=0.5, shadow=0.0, hl=False, side=False)
RIM = "V6"
FLOOR = 252


def sleeve(f, c, sh, el, hd, mat, rim_key, outer=1, rim=False):
    """A tailored sleeve: a padded shoulder, an upper arm that narrows to the
    elbow, a forearm that tapers to the wrist, then the cuff break: an Ink
    gap, a white shirt cuff wider than the wrist. The top and outer edge
    carry a 2 px lit rim so the arm separates from the curtains.
    Returns the wrist point."""
    import numpy as np
    wrist = pix.lerp(el, hd, 0.74)
    m = c.ellipse(sh[0], sh[1], 7.0, 6.4) | c.capsule(sh, el, 6.6, 5.2) | c.ellipse(el[0], el[1], 5.4, 5.4) | c.capsule(el, wrist, 5.2, 3.4)
    f.add(m, mat, rim=rim)
    top = m & ~np.roll(m, 2, axis=0)
    side = m & ~np.roll(m, 2 * outer, axis=1)
    lit = (top | side) & ~(m & ~np.roll(m, -1, axis=0) & ~top)
    flat(f, lit, rim_key)
    cuff = c.capsule(pix.lerp(el, hd, 0.8), pix.lerp(el, hd, 0.97), 4.6)
    f.add(cuff, SHIRT, shadow=0, rim=False)
    return wrist


def glove(f, c, pos, ang, spread=0.0, fist=False, mat=GLOVE):
    """A long-fingered white glove: palm and three fingers along ang."""
    a = math.radians(ang)
    m = c.ellipse(pos[0], pos[1], 4.4, 3.8, rot=ang)
    if not fist:
        for k in (-1, 0, 1):
            b = a + math.radians(k * (16 + spread * 14))
            m |= c.capsule((pos[0] + math.cos(b) * 3, pos[1] + math.sin(b) * 3), (pos[0] + math.cos(b) * (9.5 - abs(k)), pos[1] + math.sin(b) * (9.5 - abs(k))), 1.5, 1.0)
        t = a - math.radians(70)
        m |= c.capsule(pos, (pos[0] + math.cos(t) * 6, pos[1] + math.sin(t) * 6), 1.5, 1.0)
    f.add(m, mat, shadow=0, rim=False, clean=False)


def die(f, c, x, y, s=5, face=5, ang=0.0, post=False):
    """A bone die with Ember pips, kept on the pixel grid: it is drawn square
    (ang nearer 0) or as a diamond (ang nearer 45), never in between, and its
    2 x 2 pips sit on whole pixels, mirrored about the centre."""
    x, y, s = int(round(x)), int(round(y)), int(round(s))
    diamond = 22.5 <= (abs(ang) % 90) < 67.5
    if diamond:
        r = int(round(s * 1.4))
        shape = lambda g: c.poly([(x, y - r - g), (x + r + g, y), (x, y + r + g), (x - r - g, y)])
    else:
        shape = lambda g: c.rect(x - s - g, y - s - g, x + s + g, y + s + g)
    m = shape(0)
    if post:
        f.post(shape(1), "N1")
        f.post(m, "N8")
        f.post(m & (c.Y >= y + (s * 0.45 if not diamond else s * 0.6)), "N7")
    else:
        f.add(m, CARD, shadow=0, rim=False)
    o = max(2, int(round(s * 0.55)))
    pips = {1: [(0, 0)], 2: [(-o, -o), (o, o)], 3: [(-o, -o), (0, 0), (o, o)], 4: [(-o, -o), (o, -o), (-o, o), (o, o)],
            5: [(-o, -o), (o, -o), (0, 0), (-o, o), (o, o)], 6: [(-o, -o), (o, -o), (-o, 0), (o, 0), (-o, o), (o, o)]}[face]
    for (px_, py_) in pips:
        if diamond:
            px_, py_ = int(round((px_ - py_) * 0.75)), int(round((px_ + py_) * 0.75))
        mm = c.rect(x + px_ - 1, y + py_ - 1, x + px_ + 1, y + py_ + 1)
        (f.post if post else f.over)(mm, "F3")


def card(f, c, x, y, ang, w=5, h=8, suit="V4", post=False, pip="centre"):
    """A playing card. pip: "centre" (one suit diamond in the middle),
    "corner" (a small index at the top, for cards part hidden in a fan) or
    None."""
    pts = [pix.rot(q, (x, y), ang) for q in ((x - w, y - h), (x + w, y - h), (x + w, y + h), (x - w, y + h))]
    m = c.poly(pts)
    if post:
        f.post(c.poly([pix.rot(q, (x, y), ang) for q in ((x - w - 1, y - h - 1), (x + w + 1, y - h - 1), (x + w + 1, y + h + 1), (x - w - 1, y + h + 1))]), "N1")
        f.post(m, "N8")
        f.post(c.poly([(x, y - 3), (x + 2.4, y), (x, y + 3), (x - 2.4, y)]), suit)
        return
    f.add(m, CARD, shadow=0, rim=False)
    if pip == "centre":
        r = 3 if h >= 8 else 2.4
        f.over(c.poly([(x, y - r), (x + r * 0.8, y), (x, y + r), (x - r * 0.8, y)]) & m, suit)
    elif pip == "corner":
        qx, qy = [int(round(v)) for v in pix.rot((x - w + 3, y - h + 3.5), (x, y), ang)]
        f.over(c.rect(qx - 1, qy - 1, qx + 1, qy + 1) & m, suit)


def tophat(f, c, base, ang, card_in=True):
    """Top hat sitting on `base` (centre of the brim), tilted ang."""
    bx, by = base

    def q(x, y):
        return pix.rot((bx + x, by + y), (bx, by), ang)
    crown = c.poly([q(-9, 0), q(-11, -27), q(11, -28), q(9, 0)])
    brim = c.poly([q(-17, -1), q(17, -2), q(18, 1.6), q(-18, 2.6)])
    cr = f.add(crown, HAT, shadow=0, rim=True)
    br = f.add(brim, HAT, shadow=0, rim=True)
    # boss rim: 2 px of V6 on every up-facing edge of the brim and on the crown's top
    hat = cr | br
    flat(f, br & ~np.roll(hat, 2, axis=0), RIM)
    flat(f, cr & ~np.roll(hat, 2, axis=0), RIM)
    f.over(c.poly([q(-7.5, -26), q(-4.5, -26.4), q(-4, -8), q(-6.6, -8)]) & crown, "V4")
    f.over(c.poly([q(4, -27), q(10.6, -27.4), q(9.4, -8), q(5, -8)]) & crown, "V1")
    f.over(c.poly([q(-9.4, -7), q(9.4, -7.5), q(9.2, -2.6), q(-9.2, -2)]) & crown, "F5")
    f.over(c.poly([q(-9.4, -7), q(9.4, -7.5), q(9.4, -6.3), q(-9.4, -5.8)]) & crown, "F6")
    f.over(c.poly([q(-9.2, -3.2), q(9.2, -3.8), q(9.2, -2.6), q(-9.2, -2)]) & crown, "W4")
    if card_in:
        card(f, c, *q(6, -12), ang + 14, w=3.4, h=5.5, suit="F3")
    return q(0, -28)


def draw(p, flash=False, glint_at=None):
    f = pix.Frame(384, 256)
    c = f.c
    dx, dy = p.get("dx", 0.0), p.get("dy", 0.0)
    shear = p.get("shear", 0.0)          # lean of the upper body (x per px of height)
    sq = p.get("squash", 0.0)            # 0..1: how far the figure sinks
    sway = p.get("sway", 0.0)            # hem trails (px)
    flare = p.get("flare", 0.0)          # hem flares wider

    def P(x, y):
        h = max(0.0, min(1.0, (FLOOR - y) / 190.0))
        return (x + dx * min(1.0, h * 3) + shear * (FLOOR - y) + sway * (1 - h) ** 3 * -1.0,
                y + (dy + sq * 60) * min(1.0, h * 2.2))

    def hand(key, default):
        if key + "_w" in p:
            return p[key + "_w"]
        return P(*p.get(key, default))

    ang = math.degrees(math.atan(shear)) if shear else 0.0
    # --- flared collar behind the head ------------------------------------
    f.add(c.poly([P(176, 132), P(168, 102), P(182, 116), P(196, 118), P(210, 116), P(226, 100), P(216, 132)]), COLLAR, rim=True)
    # --- rear arm -------------------------------------------------------------
    sh_b = P(178, 131)
    hb = hand("hand_b", (168, 184))
    eb = ik(sh_b, hb, 30, 30, bend=p.get("bend_b", 1))
    sleeve(f, c, sh_b, eb, hb, SLEEVE_D, "V5", outer=1)
    fa_b = math.degrees(math.atan2(hb[1] - eb[1], hb[0] - eb[0]))
    hold_b = p.get("hold_b")
    if hold_b == "fan":
        for k in (-2, -1, 0, 1, 2):
            a = math.radians(p.get("fan_ang", -90) + k * p.get("fan_spread", 16))
            card(f, c, hb[0] + math.cos(a) * 11, hb[1] + math.sin(a) * 11, math.degrees(a) + 90, suit="V4" if k % 2 else "F3", pip="centre" if k == 2 else "corner")
    elif hold_b == "deck":
        f.add(c.rect(hb[0] - 6, hb[1] - 10, hb[0] + 5, hb[1] - 2), CARD, shadow=0, rim=False)
        f.over(c.rect(hb[0] - 6, hb[1] - 5, hb[0] + 5, hb[1] - 4), "N5")
    glove(f, c, hb, p.get("fing_b", fa_b), p.get("spread_b", 0.0), fist=p.get("fist_b", False))
    rear_low = hb[1] > P(183, 172)[1] and not hold_b and not p.get("no_head")
    # --- the coat: bell from the waist to a diamond hem ---------------------------
    wl, wr = P(183, 172), P(203, 172)
    hw = 44 + flare * 10
    n = 6
    hemy = FLOOR + 1
    hem = []
    for k in range(n + 1):
        x = 192 - hw + (2 * hw) * k / n
        hem.append((x - sway * (0.6 + 0.4 * math.sin(k * 1.3)) + dx * 0.1, hemy - (0 if k % 1 == 0 else 0)))
    pts = [wl, P(176, 200), (hem[0][0] + 4, 236)]
    for k in range(n):
        x0, x1 = hem[k][0], hem[k + 1][0]
        pts += [(x0, hemy - 7), ((x0 + x1) / 2, hemy)]
    pts += [(hem[-1][0], hemy - 7), (hem[-1][0] - 4, 236), P(210, 200), wr]
    coat = c.poly(pts)
    f.add(coat, COAT, rim=False)
    # lit front panel and folds
    panel = c.poly([P(190, 172), P(203, 172), P(210, 200), (hem[-1][0] - 14, 240), (hem[4][0], hemy), (hem[3][0] + 6, hemy), P(194, 206)]) & coat
    f.add(panel, PANEL, shadow=0, rim=False, line=False)
    folds = [(P(186, 178), (hem[1][0] + 2, 244)), (P(189, 180), (hem[2][0] + 3, 246)), (P(204, 180), (hem[5][0] - 3, 244))]
    # pleats: each fold is a broken, slightly bowed line (a short crease from the waist, a gap,
    # then the fold proper) that widens into a tapered shadow wedge toward the hem, with a
    # lit ridge beside it; no ruled waist-to-hem lines
    for j, (a, b) in enumerate(folds):
        bow = (-1.6, 1.2, 1.6)[j]
        mid = pix.lerp(a, b, 0.5)
        mid = (mid[0] + bow, mid[1])
        t0 = (0.30, 0.38, 0.34)[j]
        k0, k1 = pix.lerp(a, mid, t0 * 2), pix.lerp(mid, b, 0.92)
        strokes(f, c, [(a, pix.lerp(a, mid, (0.36, 0.5, 0.42)[j]))], "V2", clip=coat)
        wedge = c.poly([k0, mid, k1, (k1[0] + (5 if j < 2 else -5), k1[1]), (mid[0] + (2.4 if j < 2 else -2.4), mid[1])]) & coat
        f.over(wedge, "V3")
        strokes(f, c, [(k0, mid), (mid, k1)], "V1", clip=coat)
        if j < 2:
            strokes(f, c, [((mid[0] - 1.6, mid[1] - 8), (k1[0] - 1.6, k1[1] - 6))], "V5", clip=coat & ~panel)
    strokes(f, c, [(pix.lerp(a, b, 0.35), pix.lerp(a, b, 0.85)) for a, b in [(P(184, 176), (hem[0][0] + 8, 240))]], "V2", clip=coat)
    # gold diamonds above the hem, a gold edge on each hem point
    for k in range(n):
        x = (hem[k][0] + hem[k + 1][0]) / 2
        f.over(c.poly([(x, hemy - 16), (x + 4, hemy - 10), (x, hemy - 4), (x - 4, hemy - 10)]) & coat, "F5")
        f.over(c.poly([(x, hemy - 14), (x + 2, hemy - 10), (x, hemy - 10), (x - 2, hemy - 10)]) & coat, "F6")
    pd = np.pad(coat, 1)
    edge = coat & ~pd[2:, 1:-1] & (c.Y > hemy - 9)
    f.over(edge, "W5")
    # buttons down the front panel
    for k in range(4):
        x, y = P(199 + k * 1.2, 182 + k * 13)
        f.over(c.poly([(x, y - 2.5), (x + 2.5, y), (x, y + 2.5), (x - 2.5, y)]) & coat, "F5")
    if rear_low:
        # a rear hand resting by the hip sits on the flare of the coat: the forearm, its gold
        # band, the cuff and the glove are drawn again over the bell, so the glove never floats
        w_b = pix.lerp(eb, hb, 0.74)
        fore = c.capsule(pix.lerp(eb, hb, 0.2), w_b, 4.8, 3.6)
        fm = f.add(fore, SLEEVE_D, shadow=0, rim=False)
        flat(f, fm & ~np.roll(fm, 1, axis=0), "V5")
        flat(f, c.capsule(pix.lerp(eb, hb, 0.6), pix.lerp(eb, hb, 0.68), 4.4) & fore, "W5")
        f.add(c.capsule(pix.lerp(eb, hb, 0.8), pix.lerp(eb, hb, 0.97), 4.6), SHIRT, shadow=0, rim=False)
        glove(f, c, hb, p.get("fing_b", fa_b), p.get("spread_b", 0.0), fist=p.get("fist_b", False))
    # --- chest: tailored, brass waistcoat, shirt and bow tie ---------------------------
    chest = c.poly([P(170, 128), P(184, 122), P(206, 122), P(220, 128), P(212, 150), P(204, 173), P(182, 173), P(178, 150)])
    cm_ = f.add(chest, CHEST, rim=True)
    # boss rim, 2 px of V6 along the shoulder line (the collar and epaulettes sit over it)
    flat(f, cm_ & ~np.roll(cm_, 2, axis=0), RIM)
    f.add(c.poly([P(190, 130), P(206, 130), P(205, 172), P(196, 176), P(189, 172)]), VEST, shadow=0, rim=False)
    for k in range(3):
        x, y = P(198, 144 + k * 10)
        f.over(c.poly([(x, y - 2.5), (x + 2, y), (x, y + 2.5), (x - 2, y)]), "W2")
    f.add(c.poly([P(184, 123), P(191, 123), P(190, 150), P(186, 140)]) | c.poly([P(206, 123), P(212, 124), P(210, 138), P(206, 150)]), COLLAR, shadow=0, rim=False)
    f.add(c.poly([P(191, 122), P(206, 122), P(199, 138)]), SHIRT, shadow=0, rim=False)
    bx_, by_ = P(199, 125)
    f.over(c.poly([(bx_ - 6, by_ - 3), (bx_, by_), (bx_ - 6, by_ + 3)]) | c.poly([(bx_ + 6, by_ - 3), (bx_, by_), (bx_ + 6, by_ + 3)]), "F2")
    f.over(c.rect(bx_ - 1, by_ - 1, bx_ + 1, by_ + 1), "F3")
    # epaulettes: gold triangles that lift the shoulder line
    for (x0, s) in ((171, -1), (219, 1)):
        a, b_, t = P(x0 - 7 * s, 131), P(x0 + 7 * s, 127), P(x0 - 3 * s, 117)
        f.add(c.poly([a, t, b_, P(x0, 134)]), GOLD, shadow=0, rim=False)
    # --- head: neck, Bone mask, top hat ------------------------------------------------------
    hx, hy = P(*p.get("head", (197, 105)))
    ha = ang + p.get("tilt", 0.0)

    def H(x, y):
        return pix.rot((hx + x, hy + y), (hx, hy), ha)
    if not p.get("no_head"):
        f.add(c.capsule(H(-1, 9), P(198, 124), 3.6, 4.2), pix.Mat(["N2", "N3", "N4"], line="N1", hl=False, side=False), shadow=0, rim=False)
        mask = c.ellipse(hx, hy, 9.6, 12.4, rot=ha) | c.poly([H(-2, 6), H(9, 5), H(4, 15), H(0, 15)])
        f.add(mask, MASK, rim=False)
        # shadowed back half of the mask, carved smile, eye
        f.over(c.poly([H(-10, -12), H(-3, -12), H(-5, 14), H(-10, 12)]) & mask, "N5")
        ex, ey = [int(round(v)) for v in H(4, -2)]
        crack = p.get("crack", 0)
        f.over(c.poly([H(1, -4), H(8, -3.4), H(7, -0.6), H(2, -0.4)]) & mask, "N1")
        if p.get("eye", True):
            f.px(ex, ey - 1, "F3")
            f.px(ex + 1, ey - 1, "F5")
            f.px(ex + 2, ey - 1, "F3")
        f.over((c.line(H(0, 6), H(4, 8.4), 1.0) | c.line(H(4, 8.4), H(9, 5), 1.0)) & mask, "F3")
        f.over(c.poly([H(6, 1), H(8.4, 3.4), H(6, 5.8), H(3.6, 3.4)]) & mask, "V4")
        if crack:
            strokes(f, c, [(H(-2, -12), H(1, -5)), (H(1, -5), H(-2, 1)), (H(-2, 1), H(2, 8))][:crack + 1], "N1", clip=mask)
        if not p.get("no_hat"):
            top = tophat(f, c, H(-1 + p.get("hat_dx", 0), -9 + p.get("hat_dy", 0)), ha + p.get("hat_tilt", -6))
    if p.get("hat_w"):
        x, y, a = p["hat_w"]
        tophat(f, c, (x, y), a, card_in=p.get("hat_card", True))
    # --- front arm -------------------------------------------------------------------------------
    sh_f = P(213, 131)
    hf = hand("hand_f", (224, 186))
    ef = ik(sh_f, hf, 31, 31, bend=p.get("bend_f", -1))
    sleeve(f, c, sh_f, ef, hf, SLEEVE, "V6", outer=-1, rim=True)
    fa_f = math.degrees(math.atan2(hf[1] - ef[1], hf[0] - ef[0]))
    g0, g1 = pix.lerp(ef, hf, 0.62), pix.lerp(ef, hf, 0.69)       # gold cuff band above the cuff break
    flat(f, c.capsule(g0, g1, 4.2) & c.capsule(ef, hf, 5.2, 3.4), "F5")
    hold = p.get("hold_f")
    if hold == "cards":
        for k in (-1, 0, 1):
            a = math.radians(p.get("fanf_ang", -60) + k * 18)
            card(f, c, hf[0] + math.cos(a) * 11, hf[1] + math.sin(a) * 11, math.degrees(a) + 90, suit="F3" if k else "V4", pip="centre" if k == 1 else "corner")
    glove(f, c, hf, p.get("fing_f", fa_f), p.get("spread_f", 0.0), fist=p.get("fist_f", False))
    if hold == "chip":
        cx, cy = hf[0] + p.get("chip", (0, -7))[0], hf[1] + p.get("chip", (0, -7))[1]
        f.over(c.ellipse(cx, cy, 3.2, p.get("chip_ry", 3.2)), "F5")
        f.over(c.ellipse(cx, cy, 1.4, min(1.4, p.get("chip_ry", 3.2))), "F3")
        f.post(c.ellipse(cx, cy, 4.2, p.get("chip_ry", 3.2) + 1) & ~c.ellipse(cx, cy, 3.2, p.get("chip_ry", 3.2)), "N1")
    elif hold == "dice":
        die(f, c, hf[0] - 3, hf[1] - 10, 5, 5, p.get("die_ang", 10))
        die(f, c, hf[0] + 7, hf[1] - 7, 5, 2, -p.get("die_ang", 10) - 12)
    elif hold == "ball":
        f.post(c.ellipse(hf[0] + 1, hf[1] - 9, 4, 4), "N1")
        f.post(c.ellipse(hf[0] + 1, hf[1] - 9, 3, 3), "N8")
        f.post(c.rect(hf[0], hf[1] - 11, hf[0] + 2, hf[1] - 9), "F6")
    # --- loose props and effects ---------------------------------------------------------------------
    for it in p.get("fx", ()):
        kind = it[0]
        if kind == "die":
            die(f, c, it[1], it[2], it[3], it[4], it[5], post=True)
        elif kind == "card":
            card(f, c, it[1], it[2], it[3], post=True, suit=it[4] if len(it) > 4 else "V4")
        elif kind == "streak":
            _, x0, y0, x1, y1, k0, k1 = it
            f.post(c.capsule((x0, y0), (x1, y1), 0.6, 2.2), k0)
            f.post(c.capsule(pix.lerp((x0, y0), (x1, y1), 0.5), (x1, y1), 0.4, 1.0), k1)
        elif kind == "smear":
            m = smear(c, it[1], it[2], it[3], it[4], it[5])
            f.post(m, "V5")
            f.post(m & ~c.ellipse(it[1][0], it[1][1], it[2] - 3, it[2] - 3), "V6")
        elif kind == "spark":
            spark(f, it[1], it[2], key=it[3] if len(it) > 3 else "F6")
        elif kind == "px":
            f.post(c.rect(it[1], it[2], it[1] + 2, it[2] + 2), it[3])
        elif kind == "shard":
            x, y, a = it[1], it[2], it[3]
            m = c.poly([pix.rot(q, (x, y), a) for q in ((x - 5, y - 6), (x + 5, y - 4), (x + 3, y + 6), (x - 4, y + 5))])
            f.add(m, MASK, shadow=0, rim=False)
        elif kind == "ring":
            _, x, y, rx, ry, k0 = it
            f.post(c.ellipse(x, y, rx, ry) & ~c.ellipse(x, y, rx - 1.6, ry - 1.2), k0)
    if glint_at:
        glint(f, glint_at[0], glint_at[1], size=4)
    return f.render(rim_key=RIM, rim_px=2, flash=flash, rim_top=0.4, rim_side=0.0)


def heap(k):
    """The empty coat on the floor, the split mask and the hat beside it.
    k 0..3 settles."""
    f = pix.Frame(384, 256)
    c = f.c
    s = (10, 4, 1, 0)[k]
    top = 226 - s
    pts = [(140, 253), (146, 240 - s * 0.4), (160, top + 4), (178, top), (196, top + 5), (210, top + 1), (226, top + 8), (240, 242 - s * 0.3), (248, 253)]
    for kx in range(6):
        x0 = 248 - kx * 18
        pts += [(x0 - 9, 253), ]
    coat = c.poly(pts)
    f.add(coat, COAT, rim=False)
    f.add(c.poly([(196, top + 5), (210, top + 1), (226, top + 8), (236, 250), (204, 252)]) & coat, PANEL, shadow=0, rim=False, line=False)
    strokes(f, c, [((160, top + 6), (150, 250)), ((178, top + 2), (172, 250)), ((196, top + 7), (192, 250)), ((212, top + 4), (222, 250))], "V1", clip=coat)
    for x in (154, 172, 190, 208, 226, 240):
        f.over(c.poly([(x, 242), (x + 4, 247), (x, 252), (x - 4, 247)]) & coat, "F5")
    # an empty sleeve and glove thrown forward
    sleeve(f, c, (230, 240), (250, 244 - s * 0.2), (274, 250), SLEEVE, "V6", outer=-1)
    glove(f, c, (274, 250), 8, 0.4)
    # the mask in two halves, the hat on its side
    f.add(c.poly([(186, top - 6 + s), (196, top - 9 + s), (198, top + 6), (188, top + 8)]), MASK, shadow=0, rim=False)
    f.add(c.poly([(202, top - 7 + s * 1.4), (211, top - 3 + s * 1.4), (208, top + 9), (201, top + 6)]), MASK, shadow=0, rim=False)
    f.over(c.rect(191, top + s - 1, 194, top + s), "N1")
    tophat(f, c, (118 - (3 - k) * 3, 248), -84 - (3 - k) * 4, card_in=False)
    card(f, c, 96 - (3 - k) * 2, 250, 90, w=3.4, h=5.5, suit="F3")
    return f.render(rim_key=RIM, rim_px=1, rim_top=0.3, rim_side=0.2)


# --------------------------------------------------------------------------- animations
def frames(only=None):
    out = {}

    def run(name, plist):
        if only and name not in only:
            return
        ims = []
        for item in plist:
            if not isinstance(item, (tuple, dict)):
                ims.append(item)
                continue
            p, kw = item if isinstance(item, tuple) else (item, {})
            ims.append(draw(p, **kw))
        out[name] = ims

    # idle: breathes, the hem sways, a gold chip walks over the knuckles
    idle = []
    for k in range(8):
        t = k * math.pi / 4
        br = 1.0 - math.cos(t)
        chip = ((-5, -6), (-2, -7), (2, -7), (5, -6), (6, -5), (2, -6), (-2, -6), (-5, -5))[k]
        idle.append(dict(dy=br, sway=1.6 * math.sin(t), hand_f=(228, 168 + br * 0.5), fing_f=-10, hold_f="chip", chip=chip,
                         chip_ry=(3.2, 2.0, 1.0, 2.0, 3.2, 2.0, 1.0, 2.0)[k], hand_b=(170, 186 + br * 0.4), tilt=1.5 * math.sin(t + 0.6),
                         hat_tilt=-6 + 0.8 * math.sin(t)))
    run("idle", idle)
    # move: a glide; the body leans, the coat trails and ripples
    mv = []
    for k in range(6):
        t = k * math.pi / 3
        mv.append(dict(dy=1 + math.sin(t), shear=0.06, sway=7 + 3 * math.sin(t + 1.0), flare=0.3 + 0.3 * math.sin(t),
                       hand_f=(232, 170 + math.sin(t)), fing_f=0, hand_b=(160 - 2 * math.sin(t), 180), tilt=3))
    run("move", mv)
    # Die Burst: shakes two dice by his ear, then casts them
    d0 = dict(dy=2, shear=-0.02, hand_f=(226, 140), bend_f=-1, hold_f="dice", hand_b=(172, 184), tilt=-4)
    d1 = dict(dy=3, shear=-0.05, hand_f=(228, 108), bend_f=-1, hold_f="dice", die_ang=40, hand_b=(170, 182), tilt=-8, sway=-3)
    d2 = dict(dy=2, shear=-0.07, hand_f=(228, 100), bend_f=-1, hold_f="dice", die_ang=-20, hand_b=(168, 180), tilt=-10, sway=-4)
    run("windup_die_burst", [(d0, dict(flash=True)), (d1, dict(flash=True)), d2, (d2, dict(glint_at=(226, 88)))])
    e0 = dict(dy=1, shear=0.05, hand_f=(250, 124), fing_f=-20, spread_f=1, hand_b=(164, 180), tilt=4, sway=4,
              fx=(("smear", (214, 130), 44, 34, 270, 350), ("die", 268, 104, 5, 5, 30), ("die", 276, 122, 5, 2, -20)))
    e1 = dict(dy=2, shear=0.10, hand_f=(262, 150), fing_f=10, spread_f=1, hand_b=(160, 178), tilt=8, sway=7, flare=0.5,
              fx=(("streak", 270, 112, 318, 86, "V5", "V6"), ("die", 324, 82, 5, 3, 60), ("streak", 276, 134, 330, 132, "V5", "V6"), ("die", 338, 132, 5, 6, 15)))
    e2 = dict(dy=2, shear=0.09, hand_f=(260, 156), fing_f=20, spread_f=1, hand_b=(160, 180), tilt=6, sway=5, flare=0.3,
              fx=(("streak", 330, 76, 372, 58, "V5", "V6"), ("streak", 344, 132, 380, 134, "V5", "V6")))
    e3 = dict(dy=1, shear=0.04, hand_f=(244, 164), fing_f=10, hand_b=(166, 184), tilt=2, sway=2)
    run("attack_die_burst", [e0, e1, e2, e3])
    # Card Deal: a fan spread across the chest, then five cards flicked out
    k0 = dict(dy=1, shear=-0.02, hand_f=(214, 150), bend_f=1, hold_f="cards", fanf_ang=-80, hand_b=(176, 160), bend_b=-1, hold_b="deck", tilt=-3)
    k1 = dict(dy=2, shear=-0.05, hand_f=(190, 142), bend_f=1, hold_f="cards", fanf_ang=-110, hand_b=(178, 164), bend_b=-1, hold_b="deck", tilt=-6, sway=-3)
    k2 = dict(dy=2, shear=-0.07, hand_f=(182, 138), bend_f=1, hold_f="cards", fanf_ang=-120, hand_b=(178, 166), bend_b=-1, hold_b="deck", tilt=-8, sway=-4)
    run("windup_card_deal", [(k0, dict(flash=True)), (k1, dict(flash=True)), k2, (k2, dict(glint_at=(172, 124)))])
    g0 = dict(dy=1, shear=0.06, hand_f=(246, 136), fing_f=-10, spread_f=1, hand_b=(176, 166), bend_b=-1, hold_b="deck", tilt=4, sway=4,
              fx=(("smear", (206, 140), 50, 38, 300, 20), ("card", 268, 118, 60, "F3"), ("card", 272, 140, 95)))
    g1 = dict(dy=1, shear=0.10, hand_f=(264, 140), fing_f=0, spread_f=1, hand_b=(176, 168), bend_b=-1, hold_b="deck", tilt=7, sway=6, flare=0.4,
              fx=(("streak", 272, 126, 330, 96, "V5", "V6"), ("card", 336, 92, 60, "F3"), ("streak", 276, 136, 340, 124, "V5", "V6"), ("card", 348, 122, 78),
                  ("streak", 276, 142, 344, 146, "V5", "V6"), ("card", 352, 148, 92, "F3"), ("streak", 272, 150, 334, 172, "V5", "V6"), ("card", 340, 176, 110)))
    g2 = dict(dy=1, shear=0.09, hand_f=(262, 146), fing_f=10, spread_f=1, hand_b=(176, 168), bend_b=-1, hold_b="deck", tilt=6, sway=5, flare=0.3,
              fx=(("streak", 340, 90, 378, 70, "V5", "V6"), ("streak", 350, 122, 382, 116, "V5", "V6"), ("streak", 352, 148, 382, 150, "V5", "V6"), ("streak", 344, 176, 380, 190, "V5", "V6")))
    g3 = dict(dy=1, shear=0.04, hand_f=(244, 160), fing_f=10, hand_b=(174, 172), bend_b=-1, hold_b="deck", tilt=2, sway=2)
    run("attack_card_deal", [g0, g1, g2, g3])
    # Wheel Sweep: coils low behind a drawn-up coat, then a flat dash
    w0 = dict(dy=4, squash=0.08, shear=-0.04, hand_f=(212, 160), bend_f=1, hand_b=(170, 176), tilt=4, sway=-4, flare=0.4)
    w1 = dict(dy=4, squash=0.2, shear=-0.10, hand_f=(196, 164), bend_f=1, fing_f=180, hand_b=(160, 170), tilt=10, sway=-8, flare=0.8)
    w2 = dict(dy=4, squash=0.26, shear=-0.13, hand_f=(190, 166), bend_f=1, fing_f=180, hand_b=(156, 166), tilt=12, sway=-10, flare=1.0)
    run("windup_wheel_sweep", [(w0, dict(flash=True)), (w1, dict(flash=True)), w2, (w2, dict(glint_at=(190, 124)))])
    v0 = dict(dy=4, squash=0.2, shear=0.22, hand_f=(256, 150), fing_f=0, spread_f=1, hand_b=(150, 168), tilt=10, sway=14, flare=0.2,
              fx=(("streak", 120, 190, 60, 196, "V4", "V5"), ("streak", 124, 220, 50, 226, "V4", "V5")))
    v1 = dict(dy=4, squash=0.24, shear=0.30, hand_f=(270, 146), fing_f=0, spread_f=1, hand_b=(140, 164), tilt=14, sway=20,
              fx=(("smear", (236, 150), 72, 56, 300, 60), ("streak", 130, 170, 30, 176, "V4", "V5"), ("streak", 120, 204, 20, 210, "V4", "V5"), ("streak", 124, 236, 40, 240, "V4", "V5")))
    v2 = dict(dy=4, squash=0.22, shear=0.26, hand_f=(266, 152), fing_f=10, spread_f=1, hand_b=(144, 166), tilt=12, sway=16,
              fx=(("streak", 126, 186, 50, 190, "V4", "V5"), ("streak", 122, 224, 60, 228, "V4", "V5")))
    v3 = dict(dy=3, squash=0.1, shear=0.10, hand_f=(246, 164), fing_f=10, hand_b=(160, 178), tilt=5, sway=8)
    run("attack_wheel_sweep", [v0, v1, v2, v3])
    # Roulette: both arms lifted, the ball held high; then both hands cast down at the floor
    r0 = dict(dy=1, hand_f=(232, 130), bend_f=-1, hold_f="ball", hand_b=(160, 150), bend_b=1, fing_b=-120, tilt=-2)
    r1 = dict(dy=0, shear=-0.02, hand_f=(224, 76), bend_f=-1, fing_f=-90, hold_f="ball", hand_b=(158, 100), bend_b=1, fing_b=-110, spread_b=1, tilt=-8, sway=-2, flare=0.3)
    r2 = dict(dy=-1, shear=-0.03, hand_f=(222, 68), bend_f=-1, fing_f=-90, hold_f="ball", hand_b=(156, 92), bend_b=1, fing_b=-110, spread_b=1, tilt=-10, sway=-3, flare=0.5,
              fx=(("ring", 223, 58, 12, 5, "F5"),))
    run("windup_roulette", [(r0, dict(flash=True)), (r1, dict(flash=True)), r2, (r2, dict(glint_at=(223, 58)))])
    q0 = dict(dy=2, shear=0.03, hand_f=(246, 120), fing_f=40, spread_f=1, hand_b=(150, 128), bend_b=1, fing_b=140, spread_b=1, tilt=6, flare=0.5,
              fx=(("smear", (214, 110), 50, 38, 280, 20), ("streak", 240, 96, 262, 150, "F5", "F6")))
    q1 = dict(dy=5, squash=0.06, shear=0.05, hand_f=(250, 188), fing_f=80, spread_f=1, hand_b=(146, 190), bend_b=1, fing_b=100, spread_b=1, tilt=12, flare=1.0,
              fx=(("ring", 192, 250, 70, 5, "F5"), ("spark", 262, 214), ("spark", 132, 216), ("px", 276, 230, "F4"), ("px", 112, 232, "F4")))
    q2 = dict(dy=6, squash=0.07, shear=0.05, hand_f=(250, 192), fing_f=80, spread_f=1, hand_b=(146, 194), bend_b=1, fing_b=100, spread_b=1, tilt=12, flare=0.8,
              fx=(("ring", 192, 250, 96, 6, "F4"), ("px", 290, 218, "F5"), ("px", 96, 220, "F5"), ("px", 304, 236, "F4"), ("px", 80, 238, "F4")))
    q3 = dict(dy=3, shear=0.02, hand_f=(240, 180), fing_f=60, hand_b=(158, 186), bend_b=1, tilt=5, flare=0.3)
    run("attack_roulette", [q0, q1, q2, q3])
    # Last Wager: a bow, one palm offered (the view's spectral d20 rises over it); then the fist closes
    l0 = dict(dy=2, shear=0.02, hand_f=(238, 164), fing_f=-10, spread_f=0.5, hand_b=(176, 178), bend_b=-1, fist_b=True, tilt=4)
    l1 = dict(dy=5, squash=0.04, shear=0.07, hand_f=(256, 150), fing_f=-20, spread_f=1, hand_b=(178, 180), bend_b=-1, fist_b=True, tilt=12, hat_tilt=-12, sway=3)
    l2 = dict(dy=6, squash=0.05, shear=0.09, hand_f=(262, 146), fing_f=-24, spread_f=1, hand_b=(178, 182), bend_b=-1, fist_b=True, tilt=14, hat_tilt=-14, sway=4)
    run("windup_last_wager", [(l0, dict(flash=True)), (l1, dict(flash=True)), l2, (l2, dict(glint_at=(264, 132)))])
    m0 = dict(dy=4, shear=0.06, hand_f=(260, 140), fing_f=-60, spread_f=1, hand_b=(178, 180), bend_b=-1, fist_b=True, tilt=8, hat_tilt=-10, sway=2,
              fx=(("spark", 262, 124), ("spark", 274, 134, "V6")))
    m1 = dict(dy=2, shear=0.0, hand_f=(250, 126), fist_f=True, hand_b=(176, 178), bend_b=-1, fist_b=True, tilt=-4, sway=-2, flare=0.4,
              fx=(("ring", 250, 124, 12, 12, "V6"), ("spark", 236, 110), ("spark", 266, 112), ("spark", 252, 104, "V6")))
    m2 = dict(dy=1, shear=-0.02, hand_f=(248, 124), fist_f=True, hand_b=(176, 178), bend_b=-1, fist_b=True, tilt=-6, sway=-3, flare=0.5,
              fx=(("ring", 248, 122, 20, 20, "V5"), ("px", 226, 100, "V6"), ("px", 274, 104, "V6"), ("px", 250, 92, "F6")))
    m3 = dict(dy=1, hand_f=(238, 150), fist_f=True, hand_b=(174, 182), bend_b=-1, tilt=-2)
    run("attack_last_wager", [m0, m1, m2, m3])
    # phase: the hand changes; he sweeps the coat wide and tips his hat
    ph = [
        dict(dx=-4, dy=3, shear=-0.05, hand_f=(226, 150), hand_b=(166, 176), tilt=-8, sway=-5, flare=0.4),
        dict(dx=-2, dy=5, squash=0.05, shear=-0.02, hand_f=(206, 106), bend_f=1, fing_f=-110, hand_b=(150, 160), fing_b=180, spread_b=1, tilt=8, flare=1.0, sway=-2),
        dict(dy=5, squash=0.07, shear=0.03, hand_f=(204, 86), bend_f=1, fing_f=-120, fist_f=True, hand_b=(140, 150), fing_b=190, spread_b=1, tilt=14, flare=1.4, hat_dy=-9, hat_tilt=-24, sway=2,
             fx=(("card", 150, 110, 30, "F3"), ("card", 256, 96, -40), ("die", 270, 140, 4, 6, 20), ("die", 132, 150, 4, 1, -30))),
        dict(dy=4, squash=0.06, shear=0.03, hand_f=(206, 84), bend_f=1, fing_f=-120, fist_f=True, hand_b=(138, 148), fing_b=190, spread_b=1, tilt=14, flare=1.5, hat_dy=-12, hat_tilt=-30, sway=3,
             fx=(("card", 140, 84, 70, "F3"), ("card", 268, 70, -80), ("die", 286, 116, 4, 3, 50), ("die", 118, 128, 4, 4, -60), ("spark", 206, 60, "V6"))),
        dict(dy=3, squash=0.03, shear=0.01, hand_f=(208, 90), bend_f=1, fing_f=-120, fist_f=True, hand_b=(146, 160), fing_b=170, spread_b=1, tilt=8, flare=1.0, hat_dy=-5, hat_tilt=-16,
             fx=(("card", 132, 66, 110, "F3"), ("card", 278, 52, -120), ("px", 300, 96, "V6"), ("px", 104, 108, "V6"))),
        dict(dy=1, hand_f=(226, 150), hand_b=(166, 182), tilt=2, flare=0.4, sway=2),
    ]
    run("phase", ph)
    run("hurt", [dict(dx=-7, dy=2, shear=-0.08, hand_f=(232, 144), fing_f=-40, spread_f=1, hand_b=(160, 170), spread_b=1, tilt=-12, hat_tilt=-16, hat_dy=-2, sway=-6, flare=0.4),
                 dict(dx=-4, dy=1, shear=-0.04, hand_f=(230, 158), fing_f=-20, hand_b=(166, 178), tilt=-6, hat_tilt=-11, sway=-3, flare=0.2)])
    # dazed (a won Call): bent double, mask cracked, hat askew, arms hanging
    dz = []
    for k in range(4):
        s = (0, 1, 0, -1)[k]
        dz.append(dict(dy=8, squash=0.12, shear=0.10 + 0.01 * s, hand_f=(244 + s, 206), fing_f=90, hand_b=(206 + s, 208), bend_b=-1, fing_b=90, tilt=30 + 3 * s,
                       hat_tilt=-28 - 2 * s, hat_dx=-3, crack=1, eye=k % 2 == 0, sway=2 + s, flare=0.3,
                       fx=(("px", 216 + 10 * s, 70 - 2 * k, "F6"), ("px", 236 - 8 * s, 78 + k, "V6"))))
    run("dazed", dz)
    # death: the mask splits, the hat falls, the coat sinks empty to the floor
    de = [
        dict(dx=-6, dy=2, shear=-0.09, hand_f=(234, 136), fing_f=-50, spread_f=1, hand_b=(156, 160), spread_b=1, tilt=-14, hat_tilt=-18, crack=1, sway=-6),
        dict(dx=-4, dy=4, shear=-0.05, hand_f=(238, 120), fing_f=-70, spread_f=1, hand_b=(150, 150), fing_b=-140, spread_b=1, tilt=-18, no_hat=True, hat_w=(170, 70, -50), crack=2, sway=-4,
             fx=(("spark", 200, 96), ("spark", 190, 112, "V6"))),
        dict(dx=-2, dy=8, squash=0.1, shear=-0.02, hand_f=(236, 150), fing_f=40, spread_f=1, hand_b=(152, 170), fing_b=140, spread_b=1, tilt=-10, no_hat=True, hat_w=(140, 110, -80), crack=2, eye=False,
             fx=(("shard", 214, 96, 30), ("spark", 206, 104))),
        dict(dy=10, squash=0.34, shear=0.02, hand_f=(238, 196), fing_f=80, hand_b=(154, 200), fing_b=100, no_hat=True, tilt=26, crack=2, eye=False,
             hat_w=(124, 170, -100), flare=0.8, fx=(("shard", 224, 128, 80), ("spark", 204, 118))),
        dict(dy=10, squash=0.62, shear=0.02, hand_f_w=(250, 236), fing_f=30, hand_b_w=(150, 240), fing_b=150, no_head=True, hat_w=(118, 222, -96), flare=1.4,
             fx=(("shard", 226, 190, 120), ("shard", 186, 200, -80))),
    ]
    run("death", de[:4] + [de[4]] + [heap(1), heap(2), heap(3)] if (not only or "death" in only) else [])
    return out


def PROPS():
    """The hand emblems (48 x 48, anchor the centre): Ink N1 outline like
    every other prop; the view puts an Arcane glow behind them."""
    out = {}

    def spectral(f):
        return f.render(rim_key=None, outline=True)

    def recolour(img):
        import numpy as np
        a = np.array(img)
        ink = np.all(a[..., :3] == pix.RGB["N1"], axis=-1) & (a[..., 3] == 255)
        # only the outer ring: ink pixels touching transparency
        al = np.pad(a[..., 3] == 0, 1, constant_values=True)
        outer = ink & (al[:-2, 1:-1] | al[2:, 1:-1] | al[1:-1, :-2] | al[1:-1, 2:])
        a[outer, :3] = pix.RGB["A3"]
        from PIL import Image
        return Image.fromarray(a, "RGBA")

    dice = []
    for k in range(4):
        f = pix.Frame(48, 48)
        a = (0, 8, 0, -8)[k]
        die(f, f.c, 16, 20 + (0, -1, 0, 1)[k], 8, 5, 0)
        die(f, f.c, 34, 31 + (0, 1, 0, -1)[k], 7, 2, 0)
        dice.append(spectral(f))
    out["hand_dice"] = (dice, [160] * 4, True, (24, 24))
    cards = []
    for k in range(4):
        f = pix.Frame(48, 48)
        sp = (20, 24, 20, 16)[k]
        for j, s in ((-1, "F3"), (0, "V4"), (1, "F3")):
            a = math.radians(-90 + j * sp)
            card(f, f.c, 24 + math.cos(a) * 12 + j * 1, 36 + math.sin(a) * 14, math.degrees(a) + 90, w=6, h=10, suit=s, pip="centre" if j == 1 else "corner")
        cards.append(spectral(f))
    out["hand_cards"] = (cards, [160] * 4, True, (24, 24))
    wheel = []
    for k in range(4):
        f = pix.Frame(48, 48)
        c = f.c
        f.add(c.ellipse(24, 24, 17, 17), pix.Mat(["W2", "W3", "W4"], line="W1", hl=False, side=False, flat=True), shadow=0, rim=False)
        inner = c.ellipse(24, 24, 14, 14)
        f.over(inner, "N2")
        import numpy as np
        angm = (np.degrees(np.arctan2(c.Y - 24, c.X - 24)) + k * 11.25) % 360
        f.over(inner & ((angm // 45) % 2 == 0), "F3")
        f.over(c.ellipse(24, 24, 6, 6), "W4")
        f.over(c.ellipse(24, 24, 3, 3), "F5")
        f.over(c.rect(23, 23, 25, 25), "F6")
        b = math.radians(-k * 90 - 30)
        bx, by = 24 + math.cos(b) * 11, 24 + math.sin(b) * 11
        f.over(c.rect(int(bx), int(by), int(bx) + 2, int(by) + 2), "N8")
        wheel.append(spectral(f))
    out["hand_wheel"] = (wheel, [100] * 4, True, (24, 24))
    # what stays in the room after the fight: the last death frame (empty coat, split mask, hat)
    out["remains"] = ([heap(3)], [200], False, (192, 255))
    return out


TIMING = {
    "idle": ([120] * 8, True), "move": ([100] * 6, True),
    "windup_die_burst": ([60, 120, 140, 300], False), "attack_die_burst": ([60, 60, 80, 120], False),
    "windup_card_deal": ([60, 120, 120, 300], False), "attack_card_deal": ([60, 60, 80, 120], False),
    "windup_wheel_sweep": ([60, 140, 200, 400], False), "attack_wheel_sweep": ([80, 140, 140, 120], False),
    "windup_roulette": ([60, 160, 300, 600], False), "attack_roulette": ([70, 90, 110, 120], False),
    "windup_last_wager": ([60, 160, 300, 600], False), "attack_last_wager": ([70, 80, 90, 120], False),
    "phase": ([90, 130, 200, 300, 300, 300], False), "hurt": ([80, 80], False), "dazed": ([220] * 4, True),
    "death": ([90, 110, 130, 130, 130, 140, 160, 600], False),
}
ALIASES = {"windup": "windup_die_burst", "attack": "attack_die_burst"}
# Where the view floats the hand emblem (visual space, facing right) and its glow radius.
EXTRA = {"hand_at": [-44, -206], "hand_glow_px": 24}
