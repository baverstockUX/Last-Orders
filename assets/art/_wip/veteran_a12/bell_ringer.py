"""Drowned Bellringer (Act 2 normal, Veteran Nights; about 46 px, hunched).

A drowned acolyte of the cistern choir, the lowest of them: bald and
bloated (Ash to Bone skin, like the Thrall), its sodden Drowned Teal habit
hanging off a hump with the cowl fallen round the neck, a weed rope for a
girdle, weed still in its scalp, bare grey feet, and in the front fist an
oversized pewter handbell gone green at the lip (the dominant trait; the
Hollow Cantor's bell is an elite's, held upright under a tall hood; this
one is bareheaded, bent double and the bell is half its torso).

Tell (peal, 0.8 s): the bell rises over the bowed head, mouth down, and
holds; the glint sits on the bell's lip at params.glint [12, -50].
Attack (0.6 s active, the ring): the bell swings down and forward, back up
and down again, each stroke throwing ring arcs (Ice and Candle) off the lip.
"""
import math

import numpy as np

import pix
from enemies.rig import ik, glint

W, H = 96, 80
AX, AY = 48, 79
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "T", "rim": "T6", "act": 2, "prefix": "enemy_bell-ringer",
    "glint": [12, -50],
    "timing": {
        "idle": [150] * 4, "move": [100] * 6, "windup": [80, 120, 200, 400],
        "attack": [120] * 5, "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX + SPEC["glint"][0], AY + SPEC["glint"][1]

SKIN = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.3, shadow=0.3)
ROBE = pix.Mat(["T1", "T2", "T3", "T4"], line="T1", light=0.3, shadow=0.16)
COWL = pix.Mat(["T2", "T3", "T4", "T5"], line="T1", light=0.34, shadow=0.26)
BELL = pix.Mat(["N4", "N5", "N6", "N8"], line="N3", light=0.34, shadow=0.26)
WEED = pix.Mat(["L1", "L2", "L3"], line="L1", light=0.3, shadow=0.3, hl=False, side=False)
ROPE = pix.Mat(["L1", "L1", "L2", "L2"], line="L1", side=False, hl=False)
RIM = "T6"
GROUND = 78.6


def bell(c, hand, ang, size=1.0):
    """Handbell hanging from hand; ang in degrees, 0 = mouth down. Returns
    (handle mask, bell mask, lip centre, across unit vector)."""
    a = math.radians(ang)
    ux, uy = math.sin(a), math.cos(a)
    px_, py_ = uy, -ux
    hx, hy = hand
    handle = c.capsule((hx - ux * 1.5, hy - uy * 1.5), (hx + ux * 3, hy + uy * 3), 1.5, 1.5)
    top = (hx + ux * 3.5, hy + uy * 3.5)
    lip = (hx + ux * (3.5 + 11 * size), hy + uy * (3.5 + 11 * size))
    shoulder = 3.6 * size
    mouth = 7.2 * size
    body = c.poly([(top[0] + px_ * shoulder, top[1] + py_ * shoulder), (top[0] - px_ * shoulder, top[1] - py_ * shoulder),
                   (lip[0] - px_ * mouth, lip[1] - py_ * mouth), (lip[0] + px_ * mouth, lip[1] + py_ * mouth)])
    body |= c.ellipse(top[0] + ux * 1.6, top[1] + uy * 1.6, 4.0 * size, 3.6 * size)
    body |= c.ellipse(lip[0], lip[1], mouth + 0.6, 2.0, rot=math.degrees(-a))
    return handle, body, lip, (px_, py_), (ux, uy)


def draw(p, flash=False, glint_on=False, rings=0):
    f = pix.Frame(W, H)
    c = f.c
    dx, dy, lean = p.get("dx", 0), p.get("dy", 0), p.get("lean", 0)
    piv = (46 + dx, 78)
    hem = p.get("hem", 0.0)

    def B(x, y):
        return pix.rot((x + dx, y + dy), piv, lean)

    # rear arm, hanging, the fist clenched at the hip
    sb = B(41, 50)
    hb = B(*p.get("hand_b", (46, 64)))
    eb = ik(sb, hb, 8.5, 8.5, bend=1)
    f.add(c.capsule(sb, eb, 3.0, 2.6) | c.capsule(eb, hb, 2.6, 2.4), ROBE)
    f.add(c.ellipse(hb[0], hb[1], 2.4, 2.2), SKIN, shadow=0)
    # habit: a high hump, bent forward, flaring to a ragged dripping hem
    hem_pts = []
    n = 8
    for i in range(n + 1):
        x = 62 + dx - 33 * i / n
        y = 76.5 + (2 if i % 2 else 0) + math.sin(hem + i * 1.9) * 0.8
        hem_pts.append((x, min(y, GROUND)))
    robe = c.poly([B(52, 42), B(58, 50), B(60, 60), B(61, 68)] + hem_pts + [B(30, 66), B(31, 52), B(34, 42), B(42, 36.5)])
    robe |= c.ellipse(*B(41, 44), 9.5, 8.5)  # the hump
    f.add(robe, ROBE)
    # bare grey feet under the hem
    for fx in p.get("feet", (42, 55)):
        f.add(c.ellipse(fx + 2.5 + dx, 77.4, 3.4, 1.4), SKIN, shadow=0, rim=False)
    # two deep folds down the skirt
    for (x0, y0, x1) in ((39, 58, 37), (50, 60, 51)):
        a0, a1 = B(x0, y0), (x1 + dx + math.sin(hem + x0) * 0.7, 76)
        f.over(c.line(a0, a1, 1.0) & robe, "T1")
    # weed-rope girdle, the end hanging
    gird = c.line(B(32, 60), B(59, 63), 1.4) & robe
    f.add(gird, ROPE, shadow=0, rim=False, clean=False)
    tail = c.chain([B(54, 62), B(55 + math.sin(hem) * 0.8, 67), B(54.5 + math.sin(hem + 1) * 1.2, 71)], [1.2, 1.0, 0.7])
    f.add(tail, WEED, shadow=0, rim=False)
    # drips off the hem
    for k, (x0, ph) in enumerate(((36, 0.0), (52, 0.5))):
        t = (p.get("drip", 0.0) + ph) % 1.0
        if t < 0.5:
            f.px(int(x0 + dx), 79, "T5", post=True)
    # fallen cowl: a sodden roll round the neck and over the hump
    f.add(c.ellipse(*B(50, 44), 8.0, 4.4, rot=-30 + lean) | c.ellipse(*B(44, 40), 5.5, 3.6, rot=-15), COWL, shadow=1)
    # head: bald, bloated, bowed forward under the hump
    hx, hy = B(*p.get("head", (59, 48)))
    head = c.ellipse(hx, hy, 6.0, 6.2) | c.ellipse(hx + 3.0, hy + 3.0, 4.0, 3.4)
    f.add(head, SKIN, shadow=0)
    # brow ridge shadow, eyes, open moaning mouth
    f.over(c.rect(hx + 1, hy - 2, hx + 6, hy - 1), "N4")
    f.px(int(hx + 2), int(hy - 1), "F3")
    f.px(int(hx + 3), int(hy - 1), "F3")
    mo = p.get("mouth", 0.4)
    f.over(c.ellipse(hx + 4.2, hy + 3.4, 1.3, 0.6 + mo * 1.2) & head, "N2")
    # weed hanging from the scalp
    wv = p.get("sway", 0.0)
    f.add(c.chain([(hx - 2, hy - 5), (hx - 5.5, hy - 1), (hx - 6 - wv, hy + 4.5)], [1.4, 1.1, 0.7]), WEED, shadow=0, rim=False)
    # front arm and the bell
    sf = B(53, 50)
    hf = p.get("hand_f", (64, 56))
    hf = (hf[0] + dx, hf[1] + dy)
    ef = ik(sf, hf, 13.5, 13.5, bend=p.get("bend_f", -1))
    handle, bm, lip, across, along = bell(c, hf, p.get("bell", 0.0), p.get("bsize", 1.15))
    f.add(c.capsule(sf, ef, 3.2, 2.8) | c.capsule(ef, hf, 2.8, 2.4), ROBE)
    f.add(handle, pix.Mat(["T1", "T2", "T2", "T3"], line="T1", side=False), shadow=0, rim=False)
    f.add(bm, BELL)
    # verdigris bloom on the bell's waist, and the dark mouth with its clapper
    vx, vy = lip[0] - along[0] * 4, lip[1] - along[1] * 4
    # a verdigris band just above the lip (one run, not spots)
    band = c.line((lip[0] - across[0] * 6 - along[0] * 2.2, lip[1] - across[1] * 6 - along[1] * 2.2),
                  (lip[0] + across[0] * 6 - along[0] * 2.2, lip[1] + across[1] * 6 - along[1] * 2.2), 1.2) & bm
    f.over(band, "T4")
    cl = p.get("clapper", 0.0)
    f.px(int(lip[0] + across[0] * cl), int(lip[1] + along[1] * 1.0 + 0.5), "N2")
    f.add(c.ellipse(hf[0], hf[1], 2.6, 2.4), SKIN, shadow=0)
    # ring arcs off the lip (the peal)
    if rings:
        cx, cy = lip
        a_dir = math.degrees(math.atan2(along[1], along[0]))
        for k, r in enumerate((6, 9, 12)[:rings]):
            ring = c.ellipse(cx, cy, r, r) & ~c.ellipse(cx, cy, r - 1.2, r - 1.2)
            ang = (np.degrees(np.arctan2(c.Y - cy, c.X - cx)) - a_dir + 540) % 360 - 180
            ring &= abs(ang) < 70
            f.post(ring, "C6" if k else "N8")
    if glint_on:
        glint(f, GX, GY, size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.6, rim_side=0.4)


def P(**kw):
    d = {}
    d.update(kw)
    return d


def frames():
    out = {}
    # idle: breathing hunch, the bell sways from the fist, the clapper swings
    out["idle"] = [draw(P(bell=-4, clapper=-1, hem=0.0, drip=0.0)),
                   draw(P(dy=0.6, bell=0, clapper=0, hem=0.5, drip=0.25, sway=0.5, mouth=0.6)),
                   draw(P(dy=1, bell=5, clapper=1, hem=1.0, drip=0.5, sway=1, mouth=0.8, head=(55, 42.5))),
                   draw(P(dy=0.4, bell=1, clapper=0, hem=1.5, drip=0.75, sway=0.5, mouth=0.5))]
    # move: a hunched shuffle; the bell swings with each step
    mv = []
    for k in range(6):
        ph = k * math.pi / 3
        feet = (41 + 3 * math.sin(ph), 53 - 3 * math.sin(ph))
        mv.append(draw(P(dy=-abs(math.sin(ph)) * 0.8, lean=2, feet=feet, bell=8 * math.sin(ph + 0.8),
                         clapper=round(math.sin(ph)), hem=ph, drip=k / 6, sway=math.sin(ph))))
    out["move"] = mv
    # windup: straighten a little, the bell rises over the bowed head, mouth down, and holds
    w0 = P(lean=-3, hand_f=(63, 46), bell=-20, mouth=0.8)
    w1 = P(lean=-6, dy=-1, hand_f=(61, 24), bell=-8, mouth=1.0, head=(57, 45))
    w2 = P(lean=-7, dy=-2, hand_f=(60, 15), bell=0, mouth=1.2, head=(57, 45), sway=1)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: down-forward stroke (rings), back up, down again (rings), settle
    a0 = P(lean=5, hand_f=(66, 30), bell=60, mouth=1.4, clapper=-2)
    a1 = P(lean=8, hand_f=(70, 40), bell=100, mouth=1.4, clapper=2)
    a2 = P(lean=0, hand_f=(63, 22), bell=20, mouth=1.0, clapper=-1)
    a3 = P(lean=8, hand_f=(70, 41), bell=105, mouth=1.4, clapper=2)
    a4 = P(lean=4, hand_f=(66, 50), bell=40, mouth=0.8, clapper=0)
    out["attack"] = [draw(a0, rings=1), draw(a1, rings=3), draw(a2), draw(a3, rings=3), draw(a4, rings=1)]
    # hurt: jolted back, the bell clanks against the body
    out["hurt"] = [draw(P(dx=-3, lean=-10, hand_f=(60, 60), bell=-25, mouth=1.4, clapper=2)),
                   draw(P(dx=-2, lean=-5, hand_f=(62, 61), bell=-12, mouth=1.0, clapper=1))]
    d = [draw(P(dx=-2, lean=-10, hand_f=(60, 54), bell=-30, mouth=1.4))]
    d.append(draw(P(dy=6, lean=6, hand_f=(66, 66), bell=40, mouth=1.0, head=(59, 48))))
    d.append(draw(P(dy=12, lean=16, hand_f=(68, 64), bell=80, mouth=0.6, head=(60, 50))))
    for k in range(4):
        d.append(heap(k))
    out["death"] = d
    return out


def heap(k):
    """The empty habit sags into a heap, the head down on the hump; the bell
    has rolled clear on its side and rocks to a stop (last frames)."""
    f = pix.Frame(W, H)
    c = f.c
    s = min(k, 2)
    robe = c.ellipse(42, 74 + s * 0.5, 13, 5.5 - s * 0.4) | c.ellipse(38, 71 + s * 0.6, 7, 4)
    f.add(robe, ROBE)
    f.add(c.line((32, 73), (50, 75), 1.6) & robe, WEED, shadow=0, rim=False, clean=False)
    f.add(c.ellipse(52, 74 + s * 0.4, 4.6, 4.0), SKIN)
    f.px(55, int(74 + s * 0.4), "N3")
    rock = (12, -6, 3, 0)[k]
    handle, bm, lip, across, along = bell(c, (63, 74), -90 + rock, 1.0)
    f.add(handle, pix.Mat(["T1", "T2", "T2", "T3"], line="T1", side=False), shadow=0, rim=False)
    f.add(bm, BELL)
    return f.render(rim_key=RIM, rim_top=0.6, rim_side=0.4)
