"""Siren Matron (Act 2 elite, 80 px; art bible 3: flowing hair arcs wider
than her body).

Round 3 (critics A and B, round 1): she is brought fully into Act 2. Hair is
Drowned Teal, five tapering locks of unequal length (6 to 8 px at the scalp,
2 px points), two of them splitting into a pair of strands, each with a
continuous T5 highlight under a continuous Gold F5 elite rim along its top
edge; the locks trail the body in a travelling wave (one frame of lag from
root to tip). The shell crown sits above the hairline so the face reads as
Frost skin with a brow and an Ember eye (no grey band). Real hands (palm,
thumb notch, 1 px wrist). Tail and skin are lifted a step so her body clears
the cistern's values. Open mouth on the held tell (the Lure Song). One smear
frame per swing (attack frame 1). Death: she sinks at 45 and 70 degrees and
ends lying on her side, propped on an arm (about 40% of her height).
"""
import math

import pix
from enemies.rig import tube, glint, smear, ik, catmull

SPEC = {"cell": (160, 112), "anchor": [80, 111], "tier": "elite", "ramp": "T", "prefix": "enemy_siren-matron", "ground": True}
SKIN = pix.Mat(["C4", "C5", "C5", "C6"], line="C3", light=0.4, shadow=0.22)
TAIL = pix.Mat(["T2", "T3", "T4", "T5"], line="T2", light=0.45, shadow=0.2)
FIN = pix.Mat(["T4", "T5", "T6", "T6"], line="T3", light=0.35, shadow=0.2, side=False, hl=False)
HAIR = pix.Mat(["T2", "T3", "T4", "T4"], line="T2", light=0.3, shadow=0.3, side=False, hl=False)
SHELL = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.4, shadow=0.2, side=False)
RIM = "F5"

# Locks: (root offset from the head centre, control points relative to the
# root, width at the scalp, split at fraction or None). Unequal lengths.
LOCKS = [
    ((-6, -3), [(0, 0), (-10, -5), (-22, -5), (-32, -1), (-39, -3)], 4.2, None),
    ((-7, 0), [(0, 0), (-12, -1), (-24, 3), (-34, 10), (-43, 9)], 4.6, 0.6),
    ((-7, 4), [(0, 0), (-10, 5), (-20, 13), (-28, 23), (-37, 27)], 4.4, None),
    ((-5, 8), [(0, 0), (-6, 7), (-12, 17), (-16, 29), (-23, 35)], 3.8, 0.55),
    ((-2, 10), [(0, 0), (-2, 8), (-4, 16), (-1, 23)], 3.0, None),
]


def lock_tube(c, pts, r0, r1=0.7, power=1.7):
    """A lock of hair: thick at the scalp and still full halfway, then
    tapering to a 2 px point (radius r0 * (1 - t ** power))."""
    curve = catmull(pts)
    n = len(curve)
    m = c.empty()
    for i, (x, y) in enumerate(curve):
        t = i / max(n - 1, 1)
        r = r1 + (r0 - r1) * (1 - t ** power)
        m |= (c.X - x) ** 2 + (c.Y - y) ** 2 <= r * r
    return m, curve


def hand(f, c, elbow, wrist_pt, mat, size=1.0, open_=0.0):
    """Forearm end, a 1 px narrower wrist, a palm, a thumb notch and webbed
    fingers continuing the forearm direction."""
    ux, uy = wrist_pt[0] - elbow[0], wrist_pt[1] - elbow[1]
    L = math.hypot(ux, uy) or 1
    ux, uy = ux / L, uy / L
    vx, vy = -uy, ux
    pc = (wrist_pt[0] + ux * 2.4 * size, wrist_pt[1] + uy * 2.4 * size)
    palm = c.ellipse(pc[0], pc[1], 2.4 * size, 2.0 * size, rot=math.degrees(math.atan2(uy, ux)))
    fing = c.capsule(pc, (pc[0] + ux * 4.2 * size + vx * open_, pc[1] + uy * 4.2 * size + vy * open_), 1.5 * size, 1.0 * size)
    thumb = c.capsule((pc[0] - vx * 1.2, pc[1] - vy * 1.2), (pc[0] + ux * 1.5 - vx * 3.6 * size, pc[1] + uy * 1.5 - vy * 3.6 * size),
                      1.0, 0.8)
    f.add(palm | fing | thumb, mat, shadow=0)
    return (pc[0] + ux * 5 * size, pc[1] + uy * 5 * size)


def hair_locks(c, head, phase, amp=1.0, stream=0.0, droop=0.0):
    """Masks and centre curves of the locks. A travelling wave runs from
    root to tip (phase lag per point and per lock), so the tips trail."""
    hx, hy = head
    masks, curves = [], []
    for li, ((rx, ry), pts, w0, split) in enumerate(LOCKS):
        q = []
        for j, (px_, py_) in enumerate(pts):
            t = j / (len(pts) - 1)
            wave = math.sin(phase - j * 0.95 - li * 0.6) * (0.3 + 2.0 * t) * amp
            # stream: locks pulled back and flatter when she moves
            sx = px_ * (1 + 0.18 * stream) - stream * 3 * t
            sy = py_ * (1 - 0.25 * stream) + droop * t * (j / 2)
            q.append((hx + rx + sx, hy + ry + sy + wave))
        m, cv = lock_tube(c, q, w0)
        masks.append(m)
        curves.append(cv)
        if split:
            k = int(len(cv) * split)
            bx, by = cv[k]
            tx, ty = q[-1]
            fork = [(bx, by), (bx + (tx - bx) * 0.45, by + (ty - by) * 0.45 + 5 + droop * 0.5),
                    (tx + 4, ty + 9 + math.sin(phase - 3.5 - li) * 1.5 * amp)]
            m2, cv2 = lock_tube(c, fork, w0 * 0.55, 0.7, 1.3)
            masks.append(m2)
            curves.append(cv2)
    return masks, curves


def draw(p, flash=False, glint_on=False, sm=None):
    f = pix.Frame(160, 112)
    c = f.c
    dx, dy = p.get("dx", 0), p.get("dy", 0)
    sway = p.get("sway", 0.0)
    sink = p.get("sink", 0.0)
    # sinking (death): the hips travel down to the floor while the upper
    # body tilts about them; the tail eases towards its lying curve
    hip0 = (81 + dx, 66 + dy)
    hip = pix.lerp(hip0, (70, 97), sink)
    lean = p.get("lean", 0.0) + p.get("tilt", 0.0)
    pivot = hip if sink else (82, 104)

    def P(x, y):
        return pix.rot((x + dx + hip[0] - hip0[0], y + dy + hip[1] - hip0[1]), pivot, lean)

    hx, hy = P(84, 44)
    # hair locks behind everything
    masks, curves = hair_locks(c, (hx, hy), p.get("hair", 0.0), p.get("amp", 1.0), p.get("stream", 0.0), p.get("droop", 0.0))
    allhair = c.empty()
    for m in masks:
        allhair |= m
    cap = c.ellipse(hx - 4, hy - 1, 7.5, 8.0, rot=lean) & (c.X < hx + 1)
    f.add(allhair | cap, HAIR, shadow=0, rim="all")
    # a continuous T5 highlight one pixel under each lock's top edge
    import numpy as np
    for m in masks:
        top = m.copy()
        top[1:, :] &= ~m[:-1, :]
        under = np.zeros_like(m)
        under[1:, :] = top[:-1, :]
        f.over(under & m, "T5")
    # strand grooves: a T2 line just below the middle of each lock's thick
    # part, so a lock reads as gathered hair rather than a tube
    for cv in curves:
        n = len(cv)
        for i in range(2, int(n * 0.62)):
            x, y = cv[i]
            if i % 9 < 6:
                f.px(int(x), int(y) + 1, "T2")
    # rear arm
    sh_b = P(78, 53)
    hb = P(*p.get("hand_b", (71, 74)))
    eb = ik(sh_b, hb, 11, 11, bend=1)
    f.add(c.capsule(sh_b, eb, 2.6, 2.1) | c.capsule(eb, hb, 2.1, 1.4), SKIN)
    hand(f, c, eb, hb, SKIN, 0.9)
    # tail: from the hips down, curling back then forward to the fin
    stand = [P(81, 66), P(78 + sway * 0.5, 80), P(71 + sway, 92), P(77 + sway, 101), P(87 + sway * 0.6, 104)]
    if sink:
        stand = [(x - dx, y - dy) for (x, y) in
                 [(81 + dx, 66 + dy), (78 + sway * 0.5, 80), (71 + sway, 92), (77 + sway, 101), (87 + sway * 0.6, 104)]]
        lie = [hip, (88, 106), (104, 106), (116, 100), (120, 90)]
        stand[0] = hip
        tp = [pix.lerp(a, b, sink ** 0.7) for a, b in zip(stand, lie)]
        tp[0] = hip
    else:
        tp = stand
    tail, curve = tube(c, tp, 8.5, 3.0)
    f.add(tail, TAIL)
    fx, fy = curve[-1]
    fin = c.poly([(fx - 1, fy - 2), (fx + 14, fy - 9 + sway * 0.5), (fx + 10, fy + 1), (fx + 15, fy + 6 - sway * 0.3), (fx - 1, fy + 3)])
    f.add(fin, FIN, shadow=0)
    # scale rows: T2 chevrons, 2 px wide, every 5 px along the tail
    for i in range(6, len(curve) - 6, 5):
        x, y = curve[i]
        f.over(c.rect(int(x) - 2, int(y), int(x) + 3, int(y) + 1), "T2")
    # torso and chest
    torso = c.ellipse(*P(81, 60), 7.5, 10, rot=lean) | c.ellipse(*P(82, 53), 8.5, 5.5, rot=lean)
    f.add(torso, SKIN)
    # shell-and-pearl collar
    f.add(c.ellipse(*P(82, 50), 7.5, 2.4, rot=lean), SHELL, shadow=1)
    # head: Frost skin, jaw to the right
    head = c.ellipse(hx, hy, 7.0, 7.8, rot=lean) | c.ellipse(hx + 3.4, hy + 3, 4.2, 3.8, rot=lean)
    f.add(head, SKIN)
    # hair cap over the back and top of the skull, a fringe lock at the brow
    f.add((c.ellipse(hx - 3, hy - 3, 6.0, 5.5, rot=lean) & (c.X < hx + 1)) | c.ellipse(hx + 1.5, hy - 6.5, 4.5, 1.8, rot=lean),
          HAIR, shadow=0, rim="all")
    # crown of shell spikes above the hairline
    cr = c.empty()
    for (sx, h) in ((-5.5, 4), (-1.5, 6), (2.5, 5)):
        bx, by = hx + sx, hy - 8.5
        cr |= c.poly([(bx - 1.6, by + 1), (bx + 0.2, by - h), (bx + 1.8, by + 1)])
    cr |= c.rect(hx - 7, hy - 9, hx + 5, hy - 7)
    f.add(cr, SHELL, shadow=0)
    # face: brow line, 2 px Ember eye, mouth (open on the song)
    f.over(c.rect(int(hx + 1), int(hy - 3), int(hx + 5), int(hy - 2)), "C3")
    f.px(int(hx + 2), int(hy - 1), "F3")
    f.px(int(hx + 3), int(hy - 1), "F3")
    mo = p.get("mouth", 0.0)
    if mo > 0.1:
        f.over(c.ellipse(hx + 5, hy + 4, 0.8 + mo * 0.5, 0.6 + mo * 0.9), "T1")
    else:
        f.over(c.rect(int(hx + 4), int(hy + 4), int(hx + 6), int(hy + 5)), "C3")
    # front arm (the slapping arm) and a real hand
    sh_f = P(84, 53)
    hf = P(*p.get("hand_f", (94, 67)))
    ef = ik(sh_f, hf, 12, 12, bend=p.get("bend_f", 1))
    f.add(c.capsule(sh_f, ef, 3.0, 2.4) | c.capsule(ef, hf, 2.4, 1.5), SKIN)
    tip = hand(f, c, ef, hf, SKIN, 1.0, p.get("open", 0.0))
    # pearls on the collar: 2 px drops
    for k in range(3):
        x, y = P(78 + k * 4, 52)
        f.over(c.rect(int(x), int(y), int(x) + 2, int(y) + 1), "N8")
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, "N7")
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), "N8")
    if p.get("song"):
        # Lure Song: two short T6 arcs leaving the open mouth
        for r in p["song"]:
            arc = c.ellipse(hx + 6, hy + 4, r, r * 0.8) & ~c.ellipse(hx + 6, hy + 4, r - 1, r * 0.8 - 1) & (c.X > hx + 6 + r * 0.45)
            f.post(arc, "T6")
    if glint_on:
        glint(f, int(tip[0] + 2), int(tip[1] - 3), size=3)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.62, rim_side=0.5)


def lying(k):
    """End of the death: on her side on the floor, propped on her rear arm,
    tail curled with the fin raised, hair spread on the stones. k 0 = just
    landed (hair still lifting), 1 = settled."""
    f = pix.Frame(160, 112)
    c = f.c
    import numpy as np
    # hair spilling back over the floor (behind)
    hx, hy = 60, 86 + k
    hair = c.empty()
    curves = []
    for (pts, w) in (([(hx, hy), (48, hy + 6 - k), (36, 104), (26, 108)], 4.0), ([(hx, hy + 3), (52, 100), (44, 108), (32, 110)], 3.4),
                     ([(hx + 2, hy + 5), (58, 104), (54, 110), (46, 110)], 3.0), ([(hx - 2, hy - 2), (44, hy - 4 + 2 * k), (30, 96 + k), (20, 102 + k)], 3.2)):
        m, cv = tube(c, pts, w, 0.7)
        hair |= m
        curves.append(m)
    f.add(hair, HAIR, shadow=0, rim="all")
    for m in curves:
        top = m.copy()
        top[1:, :] &= ~m[:-1, :]
        under = np.zeros_like(m)
        under[1:, :] = top[:-1, :]
        f.over(under & m, "T5")
    # tail along the floor, curling up to the fin
    tp = [(72, 100), (88, 106), (104, 106), (116, 100), (120, 90)]
    tail, curve = tube(c, tp, 8.0, 3.0)
    f.add(tail, TAIL)
    fx, fy = curve[-1]
    f.add(c.poly([(fx - 3, fy + 1), (fx - 6, fy - 13 + k), (fx + 1, fy - 6), (fx + 7, fy - 13 + k), (fx + 3, fy + 2)]), FIN, shadow=0)
    for i in range(6, len(curve) - 6, 5):
        x, y = curve[i]
        f.over(c.rect(int(x) - 1, int(y) - 2, int(x), int(y) + 3), "T2")
    # rear arm planted, propping the torso
    f.add(c.capsule((64, 92 + k), (58, 102), 2.4, 2.0) | c.capsule((58, 102), (62, 108), 2.0, 1.6), SKIN)
    hand(f, c, (58, 102), (62, 108), SKIN, 0.9)
    # torso diagonal, head low on the left
    f.add(c.ellipse(70, 96 + k, 10, 6.5, rot=-25), SKIN)
    f.add(c.ellipse(70, 92 + k, 6.5, 2.2, rot=-25), SHELL, shadow=0)
    f.add(c.ellipse(hx, hy, 6.2, 6.6), SKIN)
    f.add(c.ellipse(hx - 2, hy - 2.5, 6, 4.5) & (c.X < hx + 2), HAIR, shadow=0, rim="all")
    cr = c.empty()
    for (sx, h) in ((-5, 4), (-1, 6), (3, 4)):
        cr |= c.poly([(hx + sx - 1.4, hy - 6), (hx + sx - 1.0, hy - 6 - h), (hx + sx + 1.6, hy - 6)])
    f.add(cr, SHELL, shadow=0)
    f.over(c.rect(hx + 1, hy - 2, hx + 5, hy - 1), "C3")
    f.over(c.rect(hx + 2, hy, hx + 4, hy + 1), "C3")  # eyes closed
    # front arm lying slack across the tail
    f.add(c.capsule((76, 94 + k), (88, 100), 2.6, 2.1) | c.capsule((88, 100), (96, 104), 2.1, 1.5), SKIN)
    hand(f, c, (88, 100), (96, 104), SKIN, 0.9)
    return f.render(rim_key=RIM, rim_top=0.7, rim_side=0.7)


def frames():
    out = {}
    q = math.pi / 2
    out["idle"] = [draw(dict(dy=d, sway=s, hair=k * q, hand_f=(94, 67 + d), hand_b=(71, 74 + (k % 2))))
                   for k, (d, s) in enumerate(((0, 0), (-1, 1), (-2, 2), (-1, 1)))]
    out["move"] = [draw(dict(dy=(0, -1, -2, -2, -1, 0)[k], dx=1, sway=2 * math.sin(k * math.pi / 3), hair=k * math.pi / 3,
                             stream=1.0, amp=1.2, hand_f=(97, 62), hand_b=(70, 70), lean=4)) for k in range(6)]
    w0 = dict(dy=0, hand_f=(80, 56), mouth=0.5, hair=0.5, lean=-3)
    w1 = dict(dy=-1, hand_f=(70, 40), bend_f=-1, mouth=1.2, hair=1.2, lean=-6, open=1.0)
    w2 = dict(dy=-2, hand_f=(66, 31), bend_f=-1, mouth=1.8, hair=1.9, lean=-8, sway=-2, open=1.5, song=[5, 9])
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    a0 = dict(dy=-1, dx=1, hand_f=(100, 40), bend_f=-1, mouth=1.4, hair=2.4, sway=1, lean=2)
    a1 = dict(dy=1, dx=3, hand_f=(116, 70), mouth=1.0, hair=3.0, sway=3, lean=8, stream=0.5)
    a2 = dict(dy=1, dx=3, hand_f=(103, 74), mouth=0.6, hair=3.6, sway=2, lean=7, stream=0.3)
    a3 = dict(dy=0, dx=1, hand_f=(96, 69), mouth=0.3, hair=4.2, sway=1, lean=3)
    out["attack"] = [draw(a0), draw(a1, sm=((86, 54), 36, 27, 300, 60)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(dx=-4, dy=-1, hand_f=(90, 56), hand_b=(64, 66), mouth=1.0, hair=0.4, sway=-3, lean=-8, amp=1.6)),
                   draw(dict(dx=-2, dy=0, hand_f=(92, 63), mouth=0.6, hair=1.2, sway=-1, lean=-4))]
    d = [draw(dict(dx=-3, hand_f=(90, 54), mouth=1.4, hair=0.5, sway=-2, lean=-10, amp=1.6))]
    # sinking: the hips settle to the floor, the body tilts back through 45
    # and 70 degrees, the tail eases into its lying curl
    d.append(draw(dict(dx=-3, sink=0.15, tilt=-10, hand_f=(86, 60), hand_b=(70, 78), mouth=1.2, hair=1.2, sway=-3, droop=2)))
    d.append(draw(dict(dx=-3, sink=0.35, tilt=-24, hand_f=(84, 66), hand_b=(68, 80), mouth=1.0, hair=1.9, sway=-3, droop=4)))
    d.append(draw(dict(dx=-3, sink=0.6, tilt=-45, hand_f=(86, 70), hand_b=(66, 82), mouth=0.8, hair=2.6, droop=6, amp=0.6)))
    d.append(draw(dict(dx=-3, sink=0.85, tilt=-68, hand_f=(90, 74), hand_b=(64, 84), mouth=0.6, hair=3.2, droop=8, amp=0.4)))
    d.append(lying(0))
    d.append(lying(1))
    out["death"] = d
    return out
