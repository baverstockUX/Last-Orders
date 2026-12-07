"""Chip Stack (chip_golem; Act 3 normal, 60 px; veteran pool).

A golem of stacked gambling chips: two squat chip-column legs, a broad
hunched torso of thick chips that leans forward and widens to the
shoulders, a small three-chip head pushed forward with an Ink visor slot
and Ember eyes under a gilt dealer's button with a Velvet diamond inlay,
and two arms of strung chips ending in oversized fists of big chips (the
dominant trait: a walking chip tower with two chip-stack clubs).
Materials (four): bone chips with card-red edge inserts, card-red chips
with bone inserts, Velvet chips with bone inserts, gilt bands.
Act 3 enemy: Velvet V6 rim, 1 px.
Tell (Stack Slam and Chip Wave share it): both fists rise overhead and lock
together; frame 4 glints between the fists at params.glint (0, -64).
Attack: the fists hammer the floor in front; chips jump on impact.
Death: the tower sways back, topples forward and spills into a heap of
chips with the gilt button on top.
"""
import math

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (128, 80), "anchor": [64, 79], "tier": "normal", "ramp": "V", "prefix": "enemy_chip-golem",
        "ground": True}

BONE = pix.Mat(["N5", "N6", "N7"], line="N4", light=0.4, shadow=0.25, hl=False)
RED = pix.Mat(["F1", "F2", "F4"], line="F1", light=0.4, shadow=0.25, hl=False)
VEL = pix.Mat(["V3", "V4", "V5"], line="V2", light=0.4, shadow=0.25, hl=False)
GOLD = pix.Mat(["W4", "W5", "F5", "F6"], line="W2", light=0.4, shadow=0.2, side=False)
INS = {id(BONE): "F2", id(RED): "N7", id(VEL): "N7", id(GOLD): None}
RIM = "V6"
HIP = (64, 64)

# torso chips bottom to top: (material, half width)
TORSO = [(BONE, 14), (RED, 16), (BONE, 18), (RED, 20), (BONE, 21)]
TH = 3.0          # torso chip half thickness
HEAD = [(BONE, 8.5), (RED, 8.0)]
INS_ON = {0: True, 1: False, 2: True, 3: False, 4: True}


def chip_mask(c, ctr, hw, hh, ang):
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    L = max(hw - hh, 0.01)
    return c.capsule((ctr[0] - ux * L, ctr[1] - uy * L), (ctr[0] + ux * L, ctr[1] + uy * L), hh)


def chip(f, c, ctr, hw, hh, ang, mat, ins=True, phase=0.0, shadow=1):
    m = chip_mask(c, ctr, hw, hh, ang)
    f.add(m, mat, shadow=shadow, clean=False)
    key = INS.get(id(mat))
    if ins and key and hw >= 5:
        a = math.radians(ang)
        ux, uy = math.cos(a), math.sin(a)
        step = 7.0
        s = -hw + 3.5 + (phase % 1.0) * step
        while s <= hw - 3.0:
            x, y = ctr[0] + ux * s, ctr[1] + uy * s
            if abs(ang) < 20:
                ins_m = c.rect(round(x) - 1, round(y - hh + 1.5), round(x) + 1, round(y + hh - 0.5))
            else:
                ins_m = c.ellipse(x, y, 1.1, 1.1)
            f.over(ins_m & m, key)
            s += step
    return m


def column(f, c, p0, p1, n, hw, hh, mats, ins_phase=0.0, big_end=None, ins=False):
    """n chips strung from p0 to p1, each lying across the line."""
    ang = math.degrees(math.atan2(p1[1] - p0[1], p1[0] - p0[0])) + 90
    out = []
    for k in range(n):
        t = k / max(n - 1, 1)
        q = pix.lerp(p0, p1, t)
        w = hw if big_end is None else hw + (big_end - hw) * t
        out.append(chip(f, c, q, w, hh, ang, mats[k % len(mats)], ins=ins, phase=ins_phase + k * 0.37))
    return out


def fist(f, c, elbow, hand, mats, size=8.5, n=4):
    """The fist: a short stack of big chips continuing the forearm."""
    dx, dy = hand[0] - elbow[0], hand[1] - elbow[1]
    L = math.hypot(dx, dy) or 1
    ux, uy = dx / L, dy / L
    a = math.degrees(math.atan2(uy, ux)) + 90
    for k in range(n):
        q = (hand[0] + ux * (k - 1) * 3.6, hand[1] + uy * (k - 1) * 3.6)
        chip(f, c, q, size - (1.0 if k in (0, n - 1) else 0), 2.1, a, mats[k % len(mats)], ins=False, phase=0.3 * k)
    return (hand[0] + ux * (n - 1.5) * 3.6, hand[1] + uy * (n - 1.5) * 3.6)


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(128, 80)
    c = f.c
    bx, by = p.get("bx", 0), p.get("by", 0)
    lean = p.get("lean", 0)
    wob = p.get("wob", 0.0)
    shear = p.get("shear", 0.0)
    hip = (HIP[0] + bx, HIP[1] + by)

    def B(x, y):
        return pix.rot((x + bx, y + by), hip, lean)

    ys = [61 - k * (2 * TH + 0.2) for k in range(len(TORSO))]
    top_y = ys[-1]
    # back arm first (behind the torso): Velvet chips, a red fist
    sh_b = B(54, top_y + 2)
    hb = p.get("hand_b", (44, 68))
    eb = ik(sh_b, hb, 13, 13, bend=p.get("bend_b", 1))
    column(f, c, sh_b, eb, 4, 5.0, 2.0, [VEL, VEL, BONE])
    column(f, c, eb, hb, 4, 5.5, 2.0, [VEL, BONE, VEL])
    fist(f, c, eb, hb, [RED, RED, GOLD, RED], size=p.get("fist", 8.0))
    # legs: squat chip columns from the hip to each foot
    feet = p.get("feet", ((54, 0), (74, 0)))
    for i, (fx, lift) in enumerate(feet):
        top = (hip[0] + (-8 if i == 0 else 8) * math.cos(math.radians(lean)), hip[1] + 1)
        foot = (fx + bx * 0.3, 76.0 - lift)
        column(f, c, foot, top, 3, 6.5, 2.3, [VEL], ins_phase=0.2 * i)
        chip(f, c, (foot[0] + 1, foot[1] + 1.4), 7.5, 1.6, 0, GOLD, ins=False, shadow=0)
    # torso: thick chips, staggered forward (the hunch) and widening upwards
    for k, (mat, hw) in enumerate(TORSO):
        stagger = k * 2.2 + shear * k * k * 0.25 + wob * (1 if k % 2 else -1) * (0.5 + 0.2 * k)
        q = B(62 + stagger, ys[k])
        chip(f, c, q, hw, TH, lean, mat, ins=INS_ON[k], phase=0.15 * k + p.get("spin", 0.0))
    # gilt band between the torso and the hips
    chip(f, c, B(62, ys[0] + TH + 0.6), 13, 1.3, lean, GOLD, ins=False, shadow=0)
    # head: two small chips sunk forward between the shoulders, the button on top
    tilt = p.get("tilt", 0)
    hx0 = 62 + (len(TORSO) - 1) * 2.2 + 7 + shear * 4 + wob * 0.8
    head_y = top_y - TH - 1.6
    hpts = []
    for k, (mat, hw) in enumerate(HEAD):
        q = B(hx0 + k * 0.8, head_y - k * 5.0)
        hpts.append(q)
        chip(f, c, q, hw, 2.5, lean + tilt, mat, ins=False, phase=0.4)
    btn = B(hx0 + 1.6, head_y - 2 * 5.0 + 0.8)
    chip(f, c, btn, 5.5, 1.6, lean + tilt, GOLD, ins=False, shadow=0)
    dm = c.poly([(btn[0], btn[1] - 1.7), (btn[0] + 2.0, btn[1]), (btn[0], btn[1] + 1.7), (btn[0] - 2.0, btn[1])])
    f.over(dm, "V3")
    # visor slot and eyes on the seam between the head chips
    vy = round((hpts[0][1] + hpts[1][1]) / 2.0)
    vx = hpts[0][0]
    vy = round(hpts[0][1])
    f.over(c.rect(round(vx - 3), vy - 1, round(vx + 9), vy + 1) & chip_mask(c, hpts[0], 9, 5, lean + tilt), "N1")
    ex = int(round(vx + 2))
    for dxe in (0, 1, 4, 5):
        f.px(ex + dxe, vy - 1, "N4" if p.get("dead") else "F3")
    # front arm over everything: Velvet chips, a big red fist with a gilt band
    sh_f = B(88, top_y + 3)
    hf = p.get("hand_f", (90, 68))
    ef = ik(sh_f, hf, 13, 13, bend=p.get("bend_f", 1))
    column(f, c, sh_f, ef, 4, 5.5, 2.1, [VEL, VEL, BONE])
    column(f, c, ef, hf, 4, 6.0, 2.1, [VEL, BONE, VEL])
    fist(f, c, ef, hf, [RED, RED, GOLD, RED], size=p.get("fist", 8.5) + 0.8)
    for (x, y, a, mat) in p.get("loose", ()):
        chip(f, c, (x, y), 4.5, 1.6, a, mat, ins=False, shadow=0)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "V5")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2.5, sm[1] - 2.5), "V6")
    if p.get("dust"):
        x0, w = p["dust"]
        for k, (dx, h) in enumerate(((-w, 2), (-w + 4, 4), (w - 6, 4), (w - 2, 2))):
            f.post(c.ellipse(x0 + dx, 77 - h / 2, 2.2, h / 2 + 0.6), "N6" if k % 2 else "N7")
    if glint_on:
        g = p.get("glint_at", (64, 15))
        glint(f, g[0], g[1], size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.7, rim_side=0.55)


def frames():
    out = {}
    idle = []
    for k in range(4):
        t = k * math.pi / 2
        br = round(0.5 - 0.5 * math.cos(t))
        idle.append(draw(dict(by=br, lean=4, wob=0.7 * math.sin(t), hand_f=(96, 68 + br), hand_b=(46 + round(math.sin(t)), 68 + br),
                              spin=0.12 * k)))
    out["idle"] = idle
    # move: heavy waddle; the stack rocks over the planted leg
    cyc = [
        dict(by=0, lean=3, feet=((52, 0), (76, 0)), hand_f=(92, 66), hand_b=(42, 68), wob=0.8),
        dict(by=1, lean=4, feet=((55, 5), (75, 0)), hand_f=(90, 68), hand_b=(46, 68), wob=0.4),
        dict(by=-1, lean=2, feet=((58, 1), (74, 0)), hand_f=(88, 69), hand_b=(50, 66), wob=-0.3),
        dict(by=0, lean=3, feet=((56, 0), (72, 0)), hand_f=(86, 68), hand_b=(50, 68), wob=-0.8),
        dict(by=1, lean=4, feet=((55, 0), (75, 5)), hand_f=(88, 68), hand_b=(46, 68), wob=-0.4),
        dict(by=-1, lean=2, feet=((53, 0), (78, 1)), hand_f=(90, 66), hand_b=(43, 69), wob=0.3),
    ]
    out["move"] = [draw(dict(spin=0.2 * k, **q)) for k, q in enumerate(cyc)]
    # windup: squat, then both fists overhead, locked together
    w0 = dict(by=2, lean=-3, hand_f=(84, 52), hand_b=(50, 54), bend_f=1, wob=-0.4)
    w1 = dict(by=1, lean=-5, hand_f=(78, 30), hand_b=(64, 32), bend_f=1, bend_b=1, shear=-0.6)
    w2 = dict(by=0, lean=-6, hand_f=(67, 21), hand_b=(62, 23), bend_f=1, bend_b=1, shear=-0.6, glint_at=(64, 15))
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: fists come over, smash the floor in front, chips jump, recover
    a0 = dict(by=0, lean=8, hand_f=(96, 34), hand_b=(84, 34), bend_f=-1, bend_b=-1, shear=0.4)
    a1 = dict(by=3, lean=16, hand_f=(104, 70), hand_b=(96, 70), bend_f=-1, bend_b=-1, shear=0.8,
              dust=(102, 12), loose=((112, 64, 30, RED), (92, 62, -25, BONE)))
    a2 = dict(by=3, lean=14, hand_f=(104, 71), hand_b=(96, 71), bend_f=-1, bend_b=-1, shear=0.7,
              dust=(102, 16), loose=((116, 56, 60, RED), (88, 55, -50, BONE), (120, 74, 0, VEL)))
    a3 = dict(by=1, lean=6, hand_f=(96, 68), hand_b=(70, 68), shear=0.3, loose=((121, 75, 0, RED), (86, 76, 0, BONE)))
    out["attack"] = [draw(a0), draw(a1, sm=((80, 40), 32, 24, 300, 60)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(bx=-3, lean=-9, shear=-1.2, wob=1.2, hand_f=(84, 60), hand_b=(40, 64))),
                   draw(dict(bx=-2, lean=-4, shear=-0.6, wob=-0.8, hand_f=(86, 66), hand_b=(42, 67)))]
    out["death"] = death()
    return out


# --------------------------------------------------------------------------- death
def _stand_chips():
    """The standing figure as a flat list of chips (centre, hw, hh, ang, mat)."""
    ch = []
    for i, fx in enumerate((54, 74)):
        for k in range(3):
            ch.append(((fx, 76 - k * 5), 6.5, 2.2, 0, VEL))
    ys = [61 - k * (2 * TH + 0.2) for k in range(len(TORSO))]
    for k, (mat, hw) in enumerate(TORSO):
        ch.append(((62 + k * 1.6, ys[k]), hw, TH, 0, mat))
    hx0 = 62 + (len(TORSO) - 1) * 1.6 + 9
    for k, (mat, hw) in enumerate(HEAD):
        ch.append(((hx0 + k * 0.8, ys[-1] - TH - 2 - k * 4.2), hw, 2.1, 0, mat))
    for k in range(4):   # the two fists
        ch.append(((90, 66 + k * 3.6), 8.5, 2.0, 0, RED))
    return ch


HEAP = [  # where each chip comes to rest: (x, y, ang); index-matched to _stand_chips()
    (26, 77, 0), (38, 77, 0), (32, 73, 0), (104, 77, 0), (116, 77, 0), (110, 73, 6),
    (60, 76, 0), (64, 70, 2), (56, 64.5, -5), (66, 59, 3), (60, 53.5, -2),
    (86, 76, 0), (82, 71, -12),
    (96, 77, 0), (98, 73, 8), (48, 77, 0), (120, 70, 70),
]


def death():
    base = _stand_chips()
    out = []
    # 0: recoil, the stack shears back; 1: it sways forward past balance
    out.append(draw(dict(bx=-3, lean=-10, shear=-1.4, wob=1.4, hand_f=(84, 58), hand_b=(40, 62))))
    out.append(draw(dict(bx=1, lean=10, shear=1.4, wob=-1.4, by=2, hand_f=(98, 72), hand_b=(70, 72), bend_f=-1)))
    # 2 to 6: loose chips; the tower topples forward from the feet and spills
    pivot = (66, 78)
    sched = [(28, 0.0), (55, 0.25), (80, 0.6), (90, 0.92), (90, 1.0)]
    for fi, (ang, spill) in enumerate(sched):
        f = pix.Frame(128, 80)
        c = f.c
        items = []
        for k, (ctr, hw, hh, a, mat) in enumerate(base):
            h = (78 - ctr[1]) / 60.0
            q = pix.rot(ctr, pivot, ang * min(1.0, 0.3 + h))
            # chips higher up the stack fly further
            q = (q[0] + h * 18 * spill, min(q[1], 77))
            hx, hy, ha = HEAP[k % len(HEAP)] if k < len(HEAP) else (100 + k, 77, 0)
            t = spill
            x = q[0] + (hx - q[0]) * t
            y = q[1] + (hy - q[1]) * t
            if 0.05 < t < 0.95:
                y -= math.sin(t * math.pi) * (2 + (k % 3) * 2)
            aa = (ang * min(1.0, 0.3 + h)) * (1 - t) + ha * t + (k % 3 - 1) * 10 * math.sin(t * math.pi)
            hwe = (hw * (1 - 0.3 * t) + 1.35 * t if hw > 8 else hw) * (1 - 0.35 * math.sin(t * math.pi))
            items.append((y, (x, y), hwe, hh + 0.6 * math.sin(t * math.pi), aa, mat))
        items.sort(key=lambda r: r[0])
        for _, q, hw, hh, a, mat in items:
            chip(f, c, q, max(hw, 4.5), hh, a, mat, phase=0.3, shadow=0)
        # the gilt button lands last on top of the heap, the eye dark
        bpos = [(96, 24), (104, 40), (90, 52), (62, 49.5), (62, 49.5)][fi]
        chip(f, c, bpos, 6.0, 1.5, [40, 80, 150, 0, 0][fi], GOLD, ins=False, shadow=0)
        if fi >= 3:
            f.over(c.poly([(bpos[0], bpos[1] - 1.6), (bpos[0] + 1.8, bpos[1]), (bpos[0], bpos[1] + 1.6), (bpos[0] - 1.8, bpos[1])]), "V3")
        out.append(f.render(rim_key=RIM, rim_top=0.9, rim_side=0.6))
    return out
