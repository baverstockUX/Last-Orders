"""Siren Matron (Act 2 elite, 80 px; art bible 3: flowing hair arcs wider
than her body).

A drowned siren queen hovering on a long scaled tail (Drowned Teal, scale
rows, a T5 to T6 fan fin), pale Frost skin, a crown of shell spikes (Bone),
and three great arcs of deep Arcane hair streaming back, wider than she is.
Elite: Gold F5 rim (the runtime adds the 1 Hz pulse). Tell: she draws the
slapping arm back and opens her mouth to sing; frame 4 glints on the claws.
"""
import math

import pix
from enemies.rig import tube, glint, smear, ik

SPEC = {"cell": (160, 112), "anchor": [80, 111], "tier": "elite", "ramp": "T", "prefix": "enemy_siren-matron"}
SKIN = pix.Mat(["C3", "C4", "C5", "C6"], line="C3", light=0.3, shadow=0.3)
TAIL = pix.Mat(["T1", "T2", "T3", "T4"], line="T1", light=0.3, shadow=0.3)
FIN = pix.Mat(["T3", "T4", "T5", "T6"], line="T3", light=0.35, shadow=0.2, side=False)
HAIR = pix.Mat(["A1", "A1", "A2", "A3"], line="N2", light=0.3, shadow=0.35, side=False)
SHELL = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.4, shadow=0.2, side=False)
RIM = "F5"


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(160, 112)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    sway = p.get("sway", 0.0)
    hw = p.get("hair", 0.0)

    def P(x, y):
        return (x + dx, y + dy)

    # hair: a full mass behind the head and three thick S-locks streaming
    # back, wider than her body (the dominant trait)
    mass = c.ellipse(*P(76, 38), 8, 8) | c.ellipse(*P(71, 45), 6, 7)
    locks = c.empty()
    strands = []
    for k, pts in enumerate(([(72, 34), (58, 26), (44, 30), (34, 40), (26, 36)],
                             [(68, 44), (54, 46), (42, 56), (32, 66), (22, 64)],
                             [(70, 54), (60, 62), (54, 74), (46, 84), (38, 86)])):
        w = math.sin(hw + k * 1.3) * 2.5
        pts = [P(x + (w if i > 1 else 0), y + (w * 0.6 if i > 1 else 0)) for i, (x, y) in enumerate(pts)]
        m, cv = tube(c, pts, 7.0 - k, 1.4)
        locks |= m
        strands.append(cv)
    f.add(mass | locks, HAIR, shadow=0, rim=False)
    # strand highlights: a lighter line riding the top of each lock
    for cv in strands:
        for i in range(3, len(cv) - 4, 1):
            x, y = cv[i]
            if i % 7 < 4:
                f.px(int(x), int(y) - 1, "A3")
    # rear arm
    sh_b = P(77, 52)
    hb = P(*p.get("hand_b", (70, 74)))
    eb = ik(sh_b, hb, 11, 11, bend=1)
    f.add(c.capsule(sh_b, eb, 2.6, 2.2) | c.capsule(eb, hb, 2.2, 1.8) | c.ellipse(hb[0], hb[1], 2.6, 2.2), SKIN)
    # tail: from the hips down, curling back then forward to the fin
    tp = [P(80, 66), P(77 + sway * 0.5, 80), P(70 + sway, 92), P(76 + sway, 101), P(86 + sway * 0.6, 104)]
    tail, curve = tube(c, tp, 8.5, 3.0)
    f.add(tail, TAIL)
    fx, fy = curve[-1]
    fin = c.poly([(fx - 1, fy - 2), (fx + 14, fy - 9 + sway * 0.5), (fx + 10, fy + 1), (fx + 15, fy + 6 - sway * 0.3), (fx - 1, fy + 3)])
    f.add(fin, FIN, shadow=0)
    # scale rows on the tail (darker chevrons)
    for i in range(6, len(curve) - 6, 5):
        x, y = curve[i]
        f.over(c.rect(int(x) - 2, int(y), int(x) + 3, int(y) + 1), "T2")
    # torso and chest
    torso = c.ellipse(*P(80, 60), 7.5, 10) | c.ellipse(*P(81, 53), 8.5, 5.5)
    f.add(torso, SKIN)
    # shell-and-pearl collar
    collar = c.ellipse(*P(81, 50), 7.5, 2.4)
    f.add(collar, SHELL, shadow=1)
    # head
    hx, hy = P(83, 41)
    f.add(c.ellipse(hx, hy, 7.0, 7.6) | c.ellipse(hx + 3.5, hy + 3, 4.2, 3.8), SKIN)
    # front lock of hair over the brow and down the back of the head
    lock = c.ellipse(hx - 3, hy - 4, 5.0, 3.6, rot=-15) & (c.X < hx + 1)
    f.add(lock, HAIR, shadow=0, rim=True)
    # crown of shell spikes
    cr = c.empty()
    for k, (sx, h) in enumerate(((-5, 6), (-0.5, 9), (4, 7))):
        cr |= c.poly([(hx + sx - 1.6, hy - 5), (hx + sx + 0.3, hy - 5 - h), (hx + sx + 1.6, hy - 5)])
    f.add(cr, SHELL, shadow=0)
    # face: Ember eye, singing mouth
    f.px(int(hx + 3), int(hy - 1), "F3")
    f.px(int(hx + 4), int(hy - 1), "F3")
    mo = p.get("mouth", 0.0)
    if mo > 0.1:
        f.over(c.ellipse(hx + 5.5, hy + 3.5, 0.6 + mo * 0.5, 0.5 + mo * 0.9), "T2")
    # front arm (the slapping arm), webbed claw hand
    sh_f = P(83, 52)
    hf = P(*p.get("hand_f", (94, 66)))
    ef = ik(sh_f, hf, 12, 12, bend=p.get("bend_f", 1))
    f.add(c.capsule(sh_f, ef, 3.0, 2.5) | c.capsule(ef, hf, 2.5, 2.0), SKIN)
    claw = c.ellipse(hf[0], hf[1], 3.4, 2.8)
    for k in (-1, 0, 1):
        ang = math.atan2(hf[1] - ef[1], hf[0] - ef[0]) + k * 0.45
        claw |= c.capsule(hf, (hf[0] + math.cos(ang) * 6, hf[1] + math.sin(ang) * 6), 1.3, 0.6)
    f.add(claw, SKIN, shadow=0)
    # pearl drops on the collar
    for k in range(3):
        f.px(int(hx - 4 + k * 3), int(P(0, 52)[1]), "N8")
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "N7")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), "N8")
    if glint_on:
        glint(f, int(hf[0] + 4), int(hf[1] - 3))
    return f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.35)


def frames():
    out = {}
    out["idle"] = [draw(dict(dy=d, sway=s, hair=h)) for d, s, h in ((0, 0, 0.0), (-1, 1, 1.6), (-2, 2, 3.1), (-1, 1, 4.7))]
    out["move"] = [draw(dict(dy=(0, -1, -2, -2, -1, 0)[k], sway=2 * math.sin(k), hair=k * 1.05 + 1, hand_f=(96, 62))) for k in range(6)]
    w0 = dict(dy=0, hand_f=(78, 56), mouth=0.6, hair=0.5)
    w1 = dict(dy=-1, hand_f=(68, 40), bend_f=-1, mouth=1.2, hair=1.0)
    w2 = dict(dy=-2, hand_f=(64, 30), bend_f=-1, mouth=1.6, hair=1.5, sway=-2)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(dy=0, dx=2, hand_f=(112, 56), mouth=1.4, hair=2.0, sway=2)
    a1 = dict(dy=1, dx=3, hand_f=(114, 70), mouth=1.0, hair=2.6, sway=3)
    a2 = dict(dy=0, dx=2, hand_f=(104, 72), mouth=0.6, hair=3.2, sway=2)
    a3 = dict(dy=0, dx=1, hand_f=(96, 68), mouth=0.3, hair=3.8, sway=1)
    out["attack"] = [draw(a0, sm=((84, 52), 34, 26, 290, 20)), draw(a1, sm=((84, 54), 34, 26, 330, 60)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-4, dy=-1, hand_f=(88, 56), hand_b=(64, 66), mouth=1.0, hair=0.4, sway=-3)),
                   draw(dict(dx=-2, dy=0, hand_f=(90, 62), mouth=0.6, hair=0.8, sway=-1))]
    d = [draw(dict(dx=-3, hand_f=(88, 54), mouth=1.4, hair=0.5, sway=-2))]
    for k in range(1, 7):
        drop = min(k * 6, 30)
        d.append(fallen(k, drop))
    out["death"] = d
    return out


def fallen(k, drop):
    """She sinks and slumps on her tail, hair spreading on the floor."""
    if k <= 3:
        return draw(dict(dy=drop, dx=-2, hand_f=(92, 70 - k * 2), hand_b=(68, 76), mouth=1.0 - k * 0.2, hair=0.3 * k, sway=-2 - k))
    f = pix.Frame(160, 112)
    c = f.c
    hair = tube(c, [(70, 106), (52, 104), (34, 108)], 5, 1.5)[0] | tube(c, [(72, 108), (58, 110), (42, 110)], 4, 1.2)[0]
    f.add(hair, HAIR, shadow=0)
    tail, curve = tube(c, [(78, 104), (92, 106), (106, 106), (116, 103)], 7, 3)
    f.add(tail, TAIL)
    fx, fy = curve[-1]
    f.add(c.poly([(fx, fy - 2), (fx + 10, fy - 8), (fx + 8, fy + 1), (fx + 11, fy + 6), (fx, fy + 3)]), FIN, shadow=0)
    f.add(c.ellipse(74, 103, 9, 6), SKIN)
    f.add(c.ellipse(64, 104, 6, 5.5), SKIN)
    f.add(c.ellipse(62, 102, 5, 3.5), HAIR, shadow=0)
    f.add(c.capsule((80, 106), (94, 109), 2.4, 2), SKIN)
    return f.render(rim_key=RIM, rim_top=0.55, rim_side=0.35)
