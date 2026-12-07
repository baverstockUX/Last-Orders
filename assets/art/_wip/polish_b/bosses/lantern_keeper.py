"""The Lantern-Keeper (lantern_keeper; Act 2 Tale boss, about 164 px; Hal
Coalhand bound, never killed).

Hal from his portrait and patron sprite, grown huge and bent by the binding:
the blue hood up (C2 to C5) over a shadowed face with Ember eyes, the long
brown beard with grey strands, a smith's leather apron over a dark tunic,
bare forearms in broken manacles, two rusted chains crossed over the chest
and a long-hafted forge sledge. An iron crook is strapped to his back and
arcs over his head: the lantern (a separate prop the view hangs from the
crook's tip, because it is the moving hurtbox) swings from it. Act 2 rim T6,
2 px on the hood and shoulders (art bible 4.6 rule 3).

Animations: idle, move, one tell and one strike per attack (Hammer Fall,
Chain Lash, Banked Fire), phase (a chain breaks: he strains and roars), hurt,
dazed, death (the last chain breaks: the ember goes out of his eyes, the
chains fall and he sinks to his knees, freed; the last frame is held).
frames() also returns the crook tip per frame (POINTS) for the view.
"""
import math

import numpy as np

from bosslib import pix, ik, glint, smear, tube, chain, dust, spark, strokes, flat

SPEC = {"cell": (320, 224), "anchor": [160, 223], "tier": "boss", "ground_each": True, "ramp": "T", "prefix": "boss_lantern-keeper"}

HOOD = pix.Mat(["C1", "C2", "C3", "C4"], line="N1", light=0.3, shadow=0.3)
MANTLE = pix.Mat(["C1", "C2", "C3", "C4"], line="N1", light=0.34, shadow=0.3, side=False)
CLOAK = pix.Mat(["C1", "C2", "C3"], line="N1", light=0.1, shadow=0.45, hl=False)
TUNIC = pix.Mat(["N3", "N4", "N5"], line="N2", light=0.22, shadow=0.3, hl=False)
CHAIN = pix.Mat(["N2", "N2", "N3"], line="N1", hl=False, side=False, flat=True)
TUNIC_D = pix.Mat(["N2", "N3", "N4"], line="N1", light=0.2, shadow=0.3, hl=False)
APRON = pix.Mat(["W1", "W2", "W3", "W4"], line="N2", light=0.22, shadow=0.3)
SKIN = pix.Mat(["W2", "W3", "W4", "W5"], line="W1", light=0.34, shadow=0.28)
SKIN_D = pix.Mat(["W1", "W2", "W3", "W4"], line="W1", light=0.3, shadow=0.3)
FACE = pix.Mat(["W1", "W2", "W3"], line="N1", light=0.2, shadow=0.4, hl=False, side=False)
BEARD = pix.Mat(["W1", "W2", "W3"], line="N1", light=0.22, shadow=0.3, hl=False, side=False)
TROUS = pix.Mat(["N3", "N4", "N5"], line="N1", light=0.16, shadow=0.3, hl=False)
TROUS_F = pix.Mat(["N4", "N5", "N6"], line="N1", light=0.2, shadow=0.34, hl=False)
TROUS_D = pix.Mat(["N2", "N3", "N4"], line="N1", light=0.16, shadow=0.3, hl=False)
BOOT = pix.Mat(["W1", "W2", "W3"], line="N1", light=0.3, shadow=0.3, hl=False, side=False)
BOOT_D = pix.Mat(["N2", "W1", "W2"], line="N1", light=0.3, shadow=0.3, hl=False, side=False)
IRON = pix.Mat(["N3", "N4", "N5", "N6"], line="N2", light=0.3, shadow=0.3, side=False)
IRON_D = pix.Mat(["N2", "N3", "N4"], line="N1", light=0.3, shadow=0.3, hl=False, side=False)
HAFT = pix.Mat(["W1", "W2", "W3"], line="N1", light=0.34, shadow=0.2, hl=False, side=False)
RIM = "T6"
PIVOT = (160, 220)
HIP_Y = 162


def hammer(f, c, hand, ang, length=58, back=16):
    """The forge sledge: haft through the hand, a big iron head across the
    far end with a lit top face and a rust band. Returns the head centre."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
    butt = (hand[0] - ux * back, hand[1] - uy * back)
    end = (hand[0] + ux * length, hand[1] + uy * length)
    f.add(c.capsule(butt, end, 2.4, 2.4), HAFT, shadow=0, rim=False)

    def q(s, t):
        return (end[0] + ux * s + vx * t, end[1] + uy * s + vy * t)
    head = c.poly([q(-8, -16), q(9, -17), q(10, 17), q(-8, 16)])
    f.add(head, IRON, shadow=0, rim=False)
    f.over(c.poly([q(-7, -4), q(8, -4), q(8, -1.5), q(-7, -1.5)]) & head, "W2")
    f.over(c.poly([q(-8, 11), q(9, 11.5), q(10, 17), q(-8, 16)]) & head, "N3")
    f.over(c.poly([q(-8, -16), q(9, -17), q(9, -14.5), q(-8, -13.5)]) & head, "N6")
    return q(1, 0)


def boot_at(f, c, foot, ba=0.0, rear=False):
    """A heavy smith's boot at the ankle point `foot`, rotated ba about it:
    a cuffed shaft, a rounded toe cap, and a sole split into heel and toe by
    an arch notch. The rear boot is shorter (turned a little away) and a
    step darker."""
    R = lambda x, y: pix.rot((foot[0] + x, foot[1] + y), foot, ba)
    ln = 14 if rear else 18
    mat = BOOT_D if rear else BOOT
    upper = c.poly([R(-8, -9), R(7, -9), R(8, -2), R(ln - 4, 0), R(ln, 4), R(ln, 9), R(-9, 9), R(-9, 0)]) | c.ellipse(*R(ln - 5, 4), 5.5, 5.0)
    arch = c.poly([R(-2, 10), R(0, 6), R(6, 6), R(8, 10)])
    boot = upper & ~arch
    f.add(boot, mat, shadow=0, rim=False, line=False)
    # sole: dark heel block and toe sole, the arch notch between them
    flat(f, c.poly([R(-9, 6), R(-1, 6), R(-1, 9.6), R(-9, 9.6)]) & boot, "N2")
    flat(f, c.poly([R(8, 7), R(ln, 7), R(ln, 9.6), R(8, 9.6)]) & boot, "N2")
    # cuff fold at the ankle, lit toe cap, crease behind the toe
    flat(f, c.poly([R(-8, -9), R(7, -9), R(7.4, -5.6), R(-8, -5.6)]) & boot, "W3" if rear else "W4")
    flat(f, c.line(R(-8, -5), R(7.4, -5), 1.0) & boot, "N2" if rear else "W1")
    flat(f, c.ellipse(*R(ln - 6, 2.4), 3.6, 2.0) & boot, "W3" if rear else "W4")
    flat(f, c.line(R(7, -1), R(9, 5), 1.0) & boot, "N2" if rear else "W1")
    return boot


def manacle(f, c, wrist, ang, dangle=0.0, links=4):
    """A broken manacle: an iron cuff and a few links of chain hanging."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    f.add(c.capsule((wrist[0] - uy * 5.6, wrist[1] + ux * 5.6), (wrist[0] + uy * 5.6, wrist[1] - ux * 5.6), 2.6), IRON, shadow=0, rim=False)
    if links:
        x, y = wrist[0] - ux * 1, wrist[1] + 6
        chain(f, c, [(x, y), (x + dangle * 0.5, y + links * 2), (x + dangle * 1.6, y + links * 4)], r=1.4, step=3)


def draw(p, flash=False, glint_on=False):
    f = pix.Frame(320, 224)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    lean = p.get("lean", 0.0)
    crouch = p.get("crouch", 0.0)
    kneel = p.get("kneel", 0.0)          # 0 standing .. 1 on both knees
    drop = crouch + kneel * 44

    def B(x, y):
        """Upper body point: bobbed, crouched, leaned about the feet."""
        yy = y + dy + (drop if y < HIP_Y else drop * (220 - y) / (220 - HIP_Y))
        return pix.rot((x + dx, yy), (PIVOT[0] + dx, PIVOT[1]), lean)

    def hand(key, default):
        if key + "_w" in p:
            return p[key + "_w"]
        return B(*p.get(key, default))

    tot = lean
    # --- the iron crook strapped to the back, arcing over the head ---------
    cs = p.get("crook", 0.0)             # sway of the tip, px
    # The tip is pinned in cell space (it sags only when he kneels): the lantern is a hurtbox at a
    # fixed data point, so the hook has to stay over it while the springy rod flexes with the body.
    sag = kneel * 40 + crouch * 0.25
    pin = lambda x, y: (x + cs * 0.4, y + cs + sag)
    mixp = lambda a, b, t: (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
    crook_pts = [B(136, 178), B(131, 120), mixp(B(131, 66), pin(131, 66), 0.35), mixp(B(142, 32), pin(142, 32), 0.7),
                 pin(168, 20), pin(192, 22), pin(200, 29)]
    cm, ccurve = tube(c, crook_pts, 2.3, 1.9)
    f.add(cm, IRON, shadow=0, rim=False)
    tip = ccurve[-1]
    hook = c.capsule(tip, (tip[0] + 1, tip[1] + 4), 1.8) | c.capsule((tip[0] + 1, tip[1] + 4), (tip[0] - 3, tip[1] + 6), 1.5)
    f.add(hook, IRON, shadow=0, rim=False)
    for (x, y) in (ccurve[len(ccurve) // 5], ccurve[len(ccurve) // 2], ccurve[int(len(ccurve) * 0.78)]):
        f.over(c.ellipse(x, y, 2.6, 2.0) & cm, "W2")
    # --- cloak down the back, torn hem ------------------------------------
    sw = p.get("cloak", 0.0)
    hem = [B(150, 200), B(142 - sw, 206 + sw * 0.4), B(134 - sw * 1.4, 198), B(126 - sw * 1.8, 204 + sw * 0.5), B(118 - sw * 2.2, 192)]
    cloak = c.poly([B(152, 104), B(130, 104), B(120, 122), B(116 - sw, 160)] + hem[::-1] + [B(166, 170)])
    f.add(cloak, CLOAK, rim=False)
    strokes(f, c, [(B(136, 110), B(128 - sw, 186)), (B(146, 118), B(142 - sw * 0.6, 196))], "N1", clip=cloak)
    # --- rear arm ----------------------------------------------------------
    sh_b = B(150, 108)
    hb = hand("hand_b", (146, 160))
    eb = ik(sh_b, hb, 27, 27, bend=p.get("bend_b", 1))
    f.add(c.capsule(sh_b, eb, 9.0, 7.5), TUNIC_D, rim=False, line=False)
    f.add(c.capsule(eb, hb, 7.0, 6.0), SKIN_D, rim=False)
    manacle(f, c, pix.lerp(eb, hb, 0.78), math.degrees(math.atan2(hb[1] - eb[1], hb[0] - eb[0])), p.get("dangle", 0.0))
    f.add(c.ellipse(hb[0], hb[1], 6.2, 5.6), SKIN_D, shadow=0, rim=False)
    if "whip" in p:
        chain(f, c, [hb] + list(p["whip"]), r=1.9, step=3)
    # --- legs ---------------------------------------------------------------
    feet = p.get("feet", ((146, 0), (176, 0)))
    leg_masks = []
    for i, ft in enumerate(feet):
        hip = B(150 + i * 18, HIP_Y)
        mat = TROUS_D if i == 0 else TROUS_F
        if kneel > 0.5:
            knee = (ft[0] + 20, 214)
            foot = (ft[0] - 12, 216)
            f.add(c.capsule(hip, knee, 11.5, 9.5), mat, rim=False)
            f.add(c.capsule(knee, foot, 8.0, 7.0), mat, rim=False)
            boot_at(f, c, (foot[0] - 4, foot[1] - 1), 100, rear=i == 0)
            continue
        foot = (ft[0] + dx * 0.0, 214 - ft[1])
        knee = ik(hip, foot, 30, 30, bend=-1)
        lm_ = f.add(c.capsule(hip, knee, 11.5, 9.5) | c.capsule(knee, foot, 9.0, 7.5), mat, rim=False)
        if i == 1:
            # front leg: a 2 px teal rim down the leading edge of the thigh and a 1 px one down
            # the shin, so the stance reads against the cloak and the dark floor
            th = c.capsule(hip, knee, 11.5, 9.5) & lm_
            flat(f, (th & ~np.roll(lm_, -2, axis=1)) | (lm_ & ~np.roll(lm_, -1, axis=1)), "T5")
            flat(f, lm_ & np.roll(lm_, -2, axis=1) & ~np.roll(lm_, -5, axis=1) & th, "N5")
        ba = ft[2] if len(ft) > 2 else 0
        boot_at(f, c, foot, ba, rear=i == 0)
        leg_masks.append(c.capsule(hip, knee, 11.5, 9.5) | c.capsule(knee, foot, 9.0, 7.5))
    # --- torso: barrel in a dark tunic, the leather apron over the front -----
    torso = c.ellipse(*B(160, 130), 30, 40, rot=tot - 6) | c.poly([B(136, 150), B(186, 150), B(184, 172), B(140, 172)])
    f.add(torso, TUNIC, rim=False)
    # leather apron: a narrow bib, cinched at the belt, a skirt that flares to a sagging rounded hem
    bib = c.poly([B(163, 104), B(186, 107), B(191, 128), B(192, 150), B(157, 150), B(159, 126)])
    skirt = c.poly([B(157, 149), B(192, 149), B(197, 168), B(197, 182), B(190, 190), B(176, 193), B(162, 190), B(154, 182), B(154, 166)])
    apron = bib | skirt
    f.add(apron, APRON, rim=False)
    # one-tone cast shadow under the hem, on the legs
    legs_m = c.empty()
    for lm in leg_masks:
        legs_m |= lm
    hem_sh = c.poly([B(154, 182), B(162, 190), B(176, 193), B(190, 190), B(197, 182), B(197, 188), B(190, 196), B(176, 199), B(162, 196), B(154, 188)])
    f.over(hem_sh & (legs_m | torso) & ~apron, "N2")
    # creases fan from the belt; a lit left edge; a worn dark hem band; scorch marks
    strokes(f, c, [(B(164, 154), B(160, 178)), (B(172, 155), B(171, 172)), (B(186, 154), B(191, 176))], "W1", clip=apron)
    strokes(f, c, [(B(165.6, 154), B(161.6, 176)), (B(187.6, 154), B(192.6, 172))], "W4", clip=apron)
    f.over(c.poly([B(154, 180), B(162, 187), B(176, 190), B(190, 187), B(197, 180), B(197, 182), B(190, 190), B(176, 193), B(162, 190), B(154, 182)]) & apron, "W1")
    strokes(f, c, [(B(140, 118), B(138, 146)), (B(147, 124), B(146, 148)), (B(142, 156), B(144, 170))], "N3", clip=torso & ~apron)
    # tool pocket: a sagging pouch with a lit flap
    pocket = c.poly([B(173, 158), B(187, 158), B(188, 170), B(184, 175), B(176, 175), B(172, 170)]) & apron
    f.over(pocket, "W2")
    f.over(c.poly([B(173, 158), B(187, 158), B(187, 161.6), B(173, 161.6)]) & pocket, "W4")
    strokes(f, c, [(B(172, 170), B(176, 175)), (B(176, 175), B(184, 175)), (B(184, 175), B(188, 170))], "W1", clip=apron)
    strokes(f, c, [(B(162, 108), B(160, 146))], "W4", clip=apron)
    f.over(c.poly([B(156, 148), B(193, 148), B(193, 152), B(156, 152)]) & (apron | torso), "W1")   # belt
    bx_, by_ = B(176, 150)
    f.over(c.rect(bx_ - 3, by_ - 3, bx_ + 3, by_ + 3), "N6")
    f.over(c.rect(bx_ - 1, by_ - 1, bx_ + 1, by_ + 1), "W1")
    # the binding: two rusted chains crossed over the chest
    if p.get("bound", True):
        st = p.get("strain", 0.0)
        chain(f, c, [B(134, 110 - st), B(160, 128), B(190, 142 + st)], r=2.6, step=4, mat=CHAIN)
        chain(f, c, [B(190, 112 - st), B(164, 130), B(138, 146 + st)], r=2.6, step=4, phase=1, mat=CHAIN)
    # --- head: hood, shadowed face, beard --------------------------------------
    hx, hy = B(*p.get("head", (178, 88)))
    ha = tot + p.get("tilt", 0.0)

    def H(x, y):
        return pix.rot((hx + x, hy + y), (hx, hy), ha)
    # mantle over both shoulders (the rimmed mass)
    mantle = c.ellipse(*B(160, 106), 36, 13, rot=tot - 4) | c.poly([B(128, 104), B(140, 92), B(184, 94), B(196, 108), B(190, 118), B(132, 116)])
    f.add(mantle, MANTLE, rim=True)
    hood_down = p.get("hood_down", False)
    face = c.ellipse(*H(3, 2), 11, 13, rot=ha)
    f.add(face, FACE if not hood_down else SKIN, shadow=0, rim=hood_down)
    if hood_down:
        # freed: the hood has fallen back; grey-brown hair, a lit brow
        f.add(c.poly([H(-12, -6), H(-6, -13), H(6, -13), H(10, -7), H(2, -8), H(-6, -4), H(-10, 6)]), BEARD, shadow=0)
        f.add(c.ellipse(*H(-22, 8), 12, 9, rot=ha - 30), HOOD)
    else:
        hood = (c.ellipse(*H(-4, -3), 17, 19, rot=ha) | c.poly([H(-14, -16), H(-2, -26), H(10, -20), H(4, -12)])
                | c.poly([H(-20, 0), H(-24, 20), H(-4, 22), H(0, 8)]))
        hood &= ~c.ellipse(*H(7, 4), 10, 12.5, rot=ha)
        f.add(hood, HOOD, rim=True)
        brim = c.poly([H(-6, -11), H(8, -15), H(19, -9), H(17, -5), H(8, -8), H(-2, -6)])
        f.add(brim, MANTLE, shadow=3, rim=True)
        strokes(f, c, [(H(-12, -16), H(-19, 8)), (H(-5, -20), H(-12, 14))], "C1", clip=hood)
    # nose and brow
    f.over(c.poly([H(11, 0), H(16, 4), H(11, 6)]), "W3" if not hood_down else "W4")
    f.over(c.line(H(4, -3), H(13, -2), 1.6), "N1" if not hood_down else "W1")
    eyes = p.get("eyes", "ember")
    ex, ey = [int(round(v)) for v in H(8, 0)]
    if eyes == "ember":
        for qx, qy in ((0, 0), (1, 0), (0, 1), (1, 1)):
            f.px(ex + qx, ey + qy, "F3")
        f.px(ex + 1, ey, "F5")
        f.px(ex - 4, ey + 1, "F3")
        f.px(ex - 3, ey + 1, "F3")
    elif eyes == "shut":
        f.over(c.line((ex - 1, ey + 1), (ex + 2, ey + 1), 1.0), "N1")
    else:
        f.px(ex, ey, "N1")
        f.px(ex + 1, ey, "N1")
    # --- front arm and the sledge -------------------------------------------------
    sh_f = B(180 + p.get("sh_dx", 0), 110 - p.get("sh_up", 0))
    hf = hand("hand_f", (200, 160))
    ef = ik(sh_f, hf, 29, 29, bend=p.get("bend_f", 1))
    tipm = None
    if p.get("ham_w"):
        hx0, hy0, ang0 = p["ham_w"]
        tipm = hammer(f, c, (hx0, hy0), ang0)
    elif p.get("ham", None) is not None:
        tipm = hammer(f, c, hf, p["ham"], p.get("ham_len", 58))
    f.add(c.capsule(sh_f, ef, 10.5, 8.5), TUNIC, rim=True)
    fore = f.add(c.capsule(ef, hf, 8.0, 6.6), SKIN, rim=False)
    # the forearm's underside takes a darker tone (3 px) and the rolled sleeve ends in a thick
    # cuff at the elbow, a step wider than the arm, with a dark break under it
    flat(f, fore & ~np.roll(fore, -3, axis=0), "W2")
    cuff0, cuff1 = pix.lerp(sh_f, ef, 0.86), pix.lerp(sh_f, ef, 0.98)
    f.add(c.capsule(cuff0, cuff1, 9.4, 9.2), TUNIC, rim=False)
    brk = c.capsule(ef, pix.lerp(ef, hf, 0.16), 9.0) & fore & ~c.capsule(cuff0, cuff1, 9.4, 9.2)
    flat(f, brk, "W1")
    manacle(f, c, pix.lerp(ef, hf, 0.74), math.degrees(math.atan2(hf[1] - ef[1], hf[0] - ef[0])), p.get("dangle", 0.0) * 1.2, links=3)
    f.add(c.ellipse(hf[0], hf[1], 6.8, 6.2), SKIN, shadow=0, rim=False)
    f.over(c.line((hf[0] - 3, hf[1] + 2), (hf[0] + 4, hf[1] + 2), 1.0), "W2")
    f.over(c.line((hf[0] - 2, hf[1] - 2), (hf[0] + 3, hf[1] - 2), 1.0), "W5")
    # beard: long, forked, grey strands
    bs = p.get("beard", 0.0)
    jaw = p.get("jaw", 0.0)
    b0, b1 = H(-4, 7), H(14, 8)
    tipa = (H(4, 46 + jaw)[0] + bs * 2, H(4, 46 + jaw)[1])
    tipb = (H(11, 38 + jaw)[0] + bs * 2.4, H(11, 38 + jaw)[1])
    beard = c.poly([b0, H(4, 5), b1, H(15, 20 + jaw), tipb, H(8, 30 + jaw), tipa, H(-3, 28 + jaw)])
    f.add(beard, BEARD, shadow=0, rim=False)
    strokes(f, c, [(H(2, 10), (tipa[0] - 1, tipa[1] - 6)), (H(10, 12), (tipb[0], tipb[1] - 5))], "N5", clip=beard)
    strokes(f, c, [(H(6, 9), H(6 + bs * 0.4, 30 + jaw))], "W1", clip=beard)
    if jaw > 0:
        f.over(c.ellipse(*H(9, 9 + jaw * 0.5), 3.2, 1.2 + jaw * 0.6), "N1")
        f.over(c.rect(*[int(v) for v in H(8, 8)], int(H(8, 8)[0]) + 3, int(H(8, 8)[1]) + 1), "N7")
    # --- loose pieces and effects ------------------------------------------------------
    for (x0, y0, x1, y1) in p.get("floor_chains", ()):
        chain(f, c, [(x0, y0), ((x0 + x1) / 2, max(y0, y1) + 1), (x1, y1)], r=1.7, step=3)
    for (x, y, s) in p.get("dust", ()):
        dust(f, c, x, y, s)
    for (x, y) in p.get("sparks", ()):
        spark(f, x, y)
    if p.get("smear"):
        sm = p["smear"]
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, sm[5] if len(sm) > 5 else "T5")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 3, sm[1] - 3), sm[6] if len(sm) > 6 else "T6")
    if p.get("lash"):
        # the whipped chain as a flat streak with a bright leading edge
        x0, x1, y = p["lash"]
        f.post(c.poly([(x0, y - 2), (x1 - 8, y - 5), (x1 + 2, y), (x1 - 8, y + 5), (x0, y + 2)]), "T5")
        f.post(c.poly([(x0, y - 1), (x1 - 6, y - 3), (x1, y), (x1 - 6, y + 3), (x0, y + 1)]), "N6")
        f.post(c.poly([(x0 + 24, y - 1), (x1 - 6, y - 2), (x1 - 2, y), (x1 - 6, y + 1)]), "N8")
    if p.get("embers"):
        for (x, y, k) in p["embers"]:
            f.post(c.rect(x, y, x + 2, y + 2), k)
    if glint_on and tipm is not None:
        g = p.get("glint_at") or (int(tipm[0]), int(tipm[1]))
        glint(f, g[0], g[1], size=4)
    img = f.render(rim_key=RIM, rim_px=2, flash=flash, rim_top=0.42, rim_side=0.3)
    return img, (int(round(tip[0] - 1)), int(round(tip[1] + 7)))


# --------------------------------------------------------------------------- animations
REST = dict(hand_f=(206, 158), ham=62, hand_b=(144, 162))


def frames(only=None):
    out, pts = {}, {}

    def run(name, plist):
        if only and name not in only:
            return
        ims, tips = [], []
        for item in plist:
            p, kw = item if isinstance(item, tuple) else (item, {})
            im, t = draw(p, **kw)
            ims.append(im)
            tips.append(t)
        out[name], pts[name] = ims, tips

    idle = []
    for k in range(8):
        t = k * math.pi / 4
        br = 1.0 - math.cos(t)                         # breath 0..2 px
        hl = (0, 0, 1, 2, 2, 1, 0, 0)[k]              # weight shifts: the rear heel lifts
        idle.append(dict(feet=((146, hl * 0.5, hl * 5), (176, 0, 0)), dy=br, hand_f=(206, 158 + br * 0.5), ham=62 - 0.6 * br, hand_b=(144 - 0.5 * math.sin(t), 162 + br * 0.6),
                         beard=0.5 * math.sin(t + 0.8), cloak=0.6 * math.sin(t + 0.4), crook=0.6 * math.sin(t), dangle=1.2 * math.sin(t + 1.2),
                         tilt=1.0 * math.sin(t + 0.5)))
    run("idle", idle)
    # heavy trudge: contact, down, passing; the sledge head drags behind the lead hand
    walk = (
        (0, ((136, 0, 0), (190, 0, -8)), 1.0),
        (3, ((146, 6, 12), (184, 0, 0)), 0.4),
        (-1, ((166, 12, 4), (170, 0, 0)), -0.4),
        (0, ((190, 0, -8), (136, 0, 0)), -1.0),
        (3, ((184, 0, 0), (146, 6, 12)), -0.4),
        (-1, ((170, 0, 0), (166, 12, 4)), 0.4),
    )
    run("move", [dict(dy=bob, lean=5, feet=ft, hand_f=(204 + 2 * sw, 160 + bob * 0.4), ham=74 + 4 * sw, hand_b=(146 - 8 * sw, 160),
                      beard=-1.0 + 0.6 * sw, cloak=1.6 + 0.8 * sw, crook=sw, dangle=-2.0 * sw, bend_b=1) for bob, ft, sw in walk])
    # Hammer Fall: the sledge heaved up and back over the shoulder, then down in front
    # (the heave goes back and round, not straight up: the lantern hangs in front of his brow and
    # nothing may cross it; the front arm comes across the chest, clear of the hood)
    h0 = dict(crouch=5, lean=-3, hand_f=(188, 150), ham=112, ham_len=52, hand_b=(160, 150), bend_b=-1, beard=-0.5, feet=((142, 0), (178, 0)), sh_up=2)
    h1 = dict(crouch=3, lean=-8, hand_f_w=(142, 152), bend_f=-1, sh_up=3, ham=-152, hand_b_w=(128, 150), beard=-1.5, cloak=1.5, jaw=1,
              feet=((142, 0), (180, 0)))
    h2 = dict(crouch=0, lean=-11, hand_f_w=(134, 142), bend_f=-1, sh_up=4, ham=-108, hand_b_w=(122, 140), beard=-2.0, cloak=2.0, jaw=2,
              feet=((140, 0), (182, 0)), crook=-1)
    run("windup_hammer_fall", [(h0, dict(flash=True)), (h1, dict(flash=True)), h2, (h2, dict(glint_on=True))])
    s0 = dict(crouch=4, lean=6, hand_f_w=(234, 102), bend_f=-1, sh_up=2, ham=-58, hand_b=(206, 112), bend_b=-1, beard=1.5, cloak=2.5, jaw=2, feet=((140, 0), (188, 0)), crook=1,
              smear=((176, 110), 92, 74, 262, 318))
    s1 = dict(crouch=12, lean=14, hand_f_w=(218, 172), ham=50, ham_len=50, hand_b_w=(206, 164), bend_b=-1, beard=2.5, cloak=3.0, jaw=2, feet=((140, 0), (194, 0)), crook=2,
              smear=((182, 112), 100, 80, 318, 62), dust=((276, 221, 1.3), (222, 221, 1.0)), sparks=((262, 186), (280, 196), (232, 190)))
    s2 = dict(crouch=14, lean=14, hand_f_w=(218, 174), ham=52, ham_len=50, hand_b_w=(206, 166), bend_b=-1, beard=1.5, cloak=2.0, jaw=1, feet=((140, 0), (194, 0)), crook=3,
              dust=((284, 219, 1.7), (214, 219, 1.3)), sparks=((270, 176), (292, 190)))
    s3 = dict(crouch=8, lean=8, hand_f_w=(214, 170), ham=56, ham_len=52, hand_b_w=(200, 162), bend_b=-1, beard=0.5, cloak=1.0, feet=((142, 0), (190, 0)), crook=1,
              dust=((294, 215, 1.2),))
    run("attack_hammer_fall", [s0, s1, s2, s3])
    # Chain Lash: the rear hand pulls a length of chain back, then whips it out flat
    c0 = dict(lean=-3, hand_f=(204, 156), ham=66, hand_b=(140, 140), whip=((126, 160), (128, 186), (140, 198)), cloak=1.0, feet=((142, 0), (178, 0)))
    c1 = dict(lean=-8, crouch=3, hand_f=(200, 154), ham=70, hand_b=(118, 122), whip=((98, 134), (88, 160), (96, 184)), cloak=2.0, beard=-1.5, jaw=1, feet=((140, 0), (180, 0)))
    c2 = dict(lean=-11, crouch=5, hand_f=(198, 154), ham=72, hand_b=(112, 112), whip=((90, 116), (74, 136), (76, 160)), cloak=2.5, beard=-2.0, jaw=2, feet=((138, 0), (182, 0)),
              glint_at=(112, 112))
    run("windup_chain_lash", [(c0, dict(flash=True)), (c1, dict(flash=True)), c2, (c2, dict(glint_on=True))])
    l0 = dict(lean=6, crouch=4, hand_f=(204, 158), ham=64, hand_b=(206, 150), bend_b=-1, whip=((190, 132), (160, 118)), cloak=3.0, beard=2.0, jaw=2, feet=((138, 0), (188, 0)), crook=1)
    l1 = dict(lean=13, crouch=8, hand_f=(206, 162), ham=60, hand_b=(232, 156), bend_b=-1, lash=(236, 314, 160), cloak=3.5, beard=2.5, jaw=2, feet=((138, 0), (196, 0)), crook=2)
    l2 = dict(lean=12, crouch=8, hand_f=(206, 162), ham=60, hand_b=(230, 158), bend_b=-1, whip=((258, 160), (290, 164), (316, 172)), cloak=2.5, beard=1.5, jaw=1, feet=((138, 0), (196, 0)), crook=2)
    l3 = dict(lean=6, crouch=4, hand_f=(206, 160), ham=62, hand_b=(214, 158), bend_b=-1, whip=((236, 180), (262, 206), (296, 214)), cloak=1.0, feet=((140, 0), (188, 0)), crook=1)
    run("attack_chain_lash", [l0, l1, l2, l3])
    # Banked Fire: the sledge is raised to the lantern, then its haft is driven into the floor
    b0 = dict(lean=-2, hand_f=(204, 128), ham=-70, hand_b=(160, 140), bend_b=-1, feet=((142, 0), (178, 0)))
    b1 = dict(lean=-4, hand_f=(206, 96), ham=-88, hand_b=(170, 110), bend_b=-1, beard=-1.0, jaw=1, feet=((142, 0), (178, 0)),
              embers=((214, 24, "F5"), (196, 18, "F4")))
    b2 = dict(lean=-5, dy=-1, hand_f=(206, 90), ham=-90, hand_b=(174, 102), bend_b=-1, beard=-1.5, jaw=2, feet=((142, 0), (178, 0)),
              embers=((220, 16, "F6"), (190, 10, "F5"), (208, 6, "F4"), (228, 30, "F4")))
    run("windup_banked_fire", [(b0, dict(flash=True)), (b1, dict(flash=True)), b2, (b2, dict(glint_on=True))])
    f0 = dict(lean=4, crouch=6, hand_f=(208, 120), ham=80, ham_len=50, hand_b=(190, 120), bend_b=-1, beard=1.5, jaw=2, cloak=2.0, feet=((140, 0), (184, 0)),
              embers=((222, 60, "F6"), (236, 76, "F5"), (196, 66, "F5"), (244, 54, "F4"), (206, 44, "F4")))
    f1 = dict(lean=8, crouch=14, hand_f=(210, 150), ham=88, ham_len=50, hand_b=(194, 148), bend_b=-1, beard=2.0, jaw=2, cloak=3.0, feet=((140, 0), (188, 0)), crook=2,
              dust=((236, 221, 1.2), (190, 221, 1.0)), embers=((228, 196, "F6"), (244, 184, "F5"), (196, 190, "F5"), (254, 204, "F4"), (184, 204, "F4")))
    f2 = dict(lean=8, crouch=15, hand_f=(210, 152), ham=88, ham_len=50, hand_b=(194, 150), bend_b=-1, beard=1.0, jaw=1, cloak=2.0, feet=((140, 0), (188, 0)), crook=3,
              dust=((246, 219, 1.4), (180, 219, 1.2)), embers=((234, 176, "F5"), (254, 166, "F4"), (190, 172, "F4"), (268, 192, "F4")))
    f3 = dict(lean=5, crouch=9, hand_f=(210, 150), ham=84, ham_len=52, hand_b=(190, 150), bend_b=-1, cloak=1.0, feet=((142, 0), (184, 0)), crook=1,
              embers=((240, 158, "F4"), (262, 150, "F4")))
    run("attack_banked_fire", [f0, f1, f2, f3])
    # phase: a chain breaks; he staggers, strains against the binding and roars
    ph = [
        dict(dx=-6, lean=-9, hand_f=(196, 146), ham=40, hand_b=(138, 150), tilt=-10, jaw=1, beard=-2, cloak=-1, crook=-2, dangle=-3),
        dict(dx=-8, lean=-6, crouch=8, hand_f=(204, 150), ham=70, hand_b=(134, 140), tilt=6, jaw=0, beard=-1, strain=1, dangle=-2),
        dict(dx=-4, lean=-2, crouch=12, hand_f=(212, 136), ham=30, hand_b=(128, 132), tilt=8, strain=2, feet=((138, 0), (182, 0)), sparks=((160, 124),)),
        # the heave: shoulders hunch up round a bowed head, arms dragged in against the chains
        dict(dx=-3, lean=4, crouch=15, hand_f=(204, 132), ham=56, hand_b=(140, 128), bend_b=-1, tilt=20, sh_up=5, strain=3, beard=1.5, cloak=-1,
             feet=((138, 0), (184, 0)), crook=2, sparks=((152, 120), (172, 134))),
        # the snap: the head whips back, jaw wide, both arms burst outward, the hammer thrown high
        dict(dx=-2, lean=-10, crouch=2, hand_f=(218, 112), ham=-10, hand_b=(120, 112), tilt=-24, jaw=3, beard=-3, strain=3, cloak=2.5, feet=((136, 0), (184, 0)),
             crook=-3, sparks=((150, 118), (176, 136), (166, 108))),
        # the roar holds: chest out, shoulders up on the breath, beard and cloak streaming
        dict(dx=-2, lean=-13, crouch=0, hand_f=(222, 106), ham=-16, hand_b=(116, 106), tilt=-28, jaw=3, beard=-2, sh_up=3, strain=3, cloak=3, feet=((136, 0), (184, 0)),
             crook=-2, dangle=3, sparks=((144, 130), (184, 122))),
        # the breath out: shoulders drop, head falls forward, the sledge comes down
        dict(dx=-2, lean=1, crouch=10, hand_f=(214, 138), ham=34, hand_b=(128, 140), tilt=12, jaw=1, beard=1, strain=1, cloak=0.5, feet=((138, 0), (182, 0)),
             crook=2, dangle=-2),
        dict(dx=-1, lean=-4, crouch=5, hand_f=(210, 146), ham=50, hand_b=(136, 150), tilt=-6, jaw=1, beard=-1, strain=1, cloak=1, feet=((140, 0), (180, 0))),
    ]
    run("phase", ph)
    run("hurt", [dict(dx=-7, lean=-9, hand_f=(198, 144), ham=44, hand_b=(136, 150), tilt=-12, jaw=2, beard=-2, crook=-2, dangle=-3, cloak=-1),
                 dict(dx=-4, lean=-5, hand_f=(202, 152), ham=54, hand_b=(140, 156), tilt=-6, jaw=1, beard=-1, crook=-1, dangle=-2)])
    # dazed: bowed over the planted sledge, head lolling
    dz = []
    for k in range(4):
        s = (0, 1, 0, -1)[k]
        dz.append(dict(lean=10 + s, crouch=16 + abs(s), hand_f=(214, 132), ham=86, ham_len=56, hand_b=(204, 142), bend_b=-1, tilt=22 + 5 * s, beard=2 + s, eyes="shut",
                       feet=((140, 0), (184, 0)), crook=2 + s, dangle=2 * s, cloak=1 + 0.5 * s))
    run("dazed", dz)
    # death (freed): the binding breaks, the ember leaves his eyes, he sinks to his knees
    d = [
        dict(dx=-6, lean=-10, hand_f=(200, 130), ham=10, hand_b=(128, 128), tilt=-18, jaw=3, beard=-2, strain=3, sparks=((160, 126), (144, 112), (182, 138)), crook=-2),
        dict(dx=-4, lean=-6, crouch=4, hand_f=(212, 140), ham=40, hand_b=(126, 140), tilt=-10, jaw=2, bound=False, sparks=((130, 150), (192, 156)),
             floor_chains=((120, 196, 140, 208), (186, 190, 204, 204))),
        dict(dx=-2, lean=0, crouch=14, hand_f=(212, 160), ham=80, ham_len=50, hand_b=(140, 168), tilt=8, jaw=1, bound=False, eyes="open",
             floor_chains=((112, 216, 142, 220), (190, 214, 216, 220))),
        dict(lean=4, kneel=0.6, crouch=6, hand_f=(214, 150), ham=86, ham_len=52, hand_b=(144, 170), tilt=14, bound=False, eyes="open", feet=((142, 0), (180, 0)),
             floor_chains=((106, 219, 140, 220), (196, 219, 226, 220))),
        dict(lean=6, kneel=1.0, hand_f=(216, 156), ham=88, ham_len=52, hand_b=(150, 172), tilt=20, bound=False, eyes="shut", feet=((138, 0), (176, 0)),
             floor_chains=((100, 220, 136, 220), (232, 220, 262, 220)), dust=((150, 221, 1.0), (196, 221, 1.0))),
        dict(lean=9, kneel=1.0, crouch=3, hand_f_w=(214, 204), ham_w=(226, 214, 4), hand_b=(152, 176), tilt=30, bound=False, eyes="shut", hood_down=True, feet=((138, 0), (176, 0)),
             floor_chains=((100, 220, 136, 220), (270, 220, 296, 220)), bend_f=1),
        dict(lean=11, kneel=1.0, crouch=5, hand_f_w=(210, 206), ham_w=(226, 216, 2), hand_b=(154, 178), tilt=34, bound=False, eyes="shut", hood_down=True, feet=((138, 0), (176, 0)),
             floor_chains=((100, 220, 136, 220), (270, 220, 296, 220)), bend_f=1, beard=1),
        dict(lean=11, kneel=1.0, crouch=6, hand_f_w=(210, 207), ham_w=(226, 216, 2), hand_b=(154, 179), tilt=35, bound=False, eyes="shut", hood_down=True, feet=((138, 0), (176, 0)),
             floor_chains=((100, 220, 136, 220), (270, 220, 296, 220)), bend_f=1, beard=1.5),
    ]
    run("death", d)
    return out, pts


TIMING = {
    "idle": ([120] * 8, True), "move": ([110] * 6, True),
    "windup_hammer_fall": ([60, 120, 140, 300], False), "attack_hammer_fall": ([60, 60, 80, 120], False),
    "windup_chain_lash": ([60, 120, 140, 300], False), "attack_chain_lash": ([60, 60, 80, 120], False),
    "windup_banked_fire": ([60, 140, 200, 500], False), "attack_banked_fire": ([70, 90, 100, 120], False),
    "phase": ([90, 130, 150, 140, 200, 260, 150, 180], False), "hurt": ([80, 80], False), "dazed": ([220] * 4, True),
    "death": ([90, 110, 140, 160, 200, 200, 240, 600], False),
}
# generic names the view falls back to (a borrowed attack, the intro)
ALIASES = {"windup": "windup_hammer_fall", "attack": "attack_hammer_fall"}


def lantern(broken, flick):
    """The bound lantern (40 x 48): an iron frame, hearth-fire panes and the
    chains still wound round it; the next chain to break glows gold."""
    f = pix.Frame(40, 48)
    c = f.c
    f.add(c.ellipse(20, 6, 3.4, 3.4) & ~c.ellipse(20, 6, 1.4, 1.4), IRON, shadow=0, rim=False, clean=False)
    f.add(c.poly([(13, 12), (27, 12), (30, 16), (10, 16)]), IRON, shadow=0, rim=False)
    body = c.rect(10, 16, 30, 40)
    f.add(body, IRON_D, shadow=0, rim=False)
    f.add(c.poly([(9, 40), (31, 40), (29, 44), (11, 44)]), IRON, shadow=0, rim=False)
    glass = c.rect(12, 18, 28, 39)
    f.over(glass, "F4")
    f.over(c.ellipse(20, 30 + flick, 6.5, 8.5) & glass, "F5")
    f.over(c.ellipse(20, 31 + flick, 3.6, 5.6 - flick) & glass, "F6")
    f.over(c.ellipse(20, 33, 1.6, 2.6) & glass, "N8")
    f.over(c.rect(19, 18, 21, 39) & glass & ~c.ellipse(20, 31, 4.5, 7), "N2")
    for k in range(3):
        if k < broken:
            continue
        y = 20 + k * 7
        lit = k == broken
        m = c.rect(8, y, 32, y + 3)
        f.add(m, IRON_D, shadow=0, rim=False, clean=False)
        f.over(m, "W2" if lit else "N2")
        for x in range(8, 32, 4):
            f.over(c.rect(x, y, x + 2, y + 3), "F5" if lit else "N5")
            f.over(c.rect(x, y, x + 2, y + 1), "F6" if lit else "N6")
            f.over(c.rect(x + 2, y + 1, x + 4, y + 2), "W4" if lit else "N3")
    return f.render(rim_key=None)


def PROPS():
    fr = [lantern(b, k) for b in range(4) for k in range(2)]
    link = pix.Frame(6, 8)
    link.add(link.c.rect(2, 0, 4, 8), IRON_D, shadow=0, rim=False, clean=False)
    link.over(link.c.rect(2, 1, 4, 3), "N6")
    link.over(link.c.rect(2, 5, 4, 7), "N4")
    return {"lantern": (fr, [140] * 8, True, (20, 28)), "chain_link": ([link.render(rim_key=None)], [100], True, (3, 0))}


# The view reads these: the lantern prop's frame is chains_broken * 2 + flicker.
EXTRA = {"lantern_frames_per_chain": 2, "lantern_drop_s": 0.12}
