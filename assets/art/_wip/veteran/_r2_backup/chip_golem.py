"""Chip Stack (chip_golem; Act 3 normal, 59 px; veteran pool).

A golem of stacked gambling chips: two squat chip-column legs, a broad
hunched torso of four thick stacks that leans forward and widens to the
shoulders, a small two-chip head pushed forward with an Ink visor slot and
Ember eyes under the one gilt chip (a dealer's button with a Velvet diamond
inlay), and two arms of strung Velvet chips ending in heavy Pewter fist
stacks (the dominant trait: a walking chip tower with two chip-stack clubs).

Round 2 (critics A and B, round 1):
- Palette: off the Ember and Gold/Spark semantics. Chips are Velvet V2 to V4
  with Bone N7 notches, or Pewter N5 to N7 with Velvet V5 spots; the fists
  are Pewter with V5 spots; the gilt button on the head is the only gold
  chip. Red stays on the eyes and the tell glint.
- Bands: each torso stack is one part of two merged chips (one light top,
  one mid, a shadow foot), four stacks instead of five striped chips; fists
  are two broad chip faces each. Stacks step 1 px left and right on alternate
  rows so the silhouette has the wobble of a real chip pile.
- Form: the lower stacks and the rear arm and leg are a step darker; the
  head's occlusion darkens the top stack under the chin.
- Rim: V6 on top-facing edges and on the outer edges of the upper figure
  only; a post pass strips any V6 left on an underside.
- Tell: the fists rise overhead, the head stays in front of the arms so the
  visor and both eyes are visible; the F3 glint sits on the top Pewter chip
  of the fists at anchor + params.glint (0, -64), backed by a Candle ring and
  an Ink ring so it reads on light and dark ground.
- Smear: Bone N7 with a Candle N8 leading edge, as on the Debt Collector.
- Idle: chips settle in sequence (head, then torso, then fists).
- Death: stacks tip at 0, 26.6 and 45 degrees only (2:1 and 1:1 steps),
  flying chips are full chips with an outline, notches stay Bone throughout,
  the gilt button bounces and lands on the heap last.
Materials (four): Velvet chips, Pewter chips, the gilt button, the Ink visor.
Act 3 enemy: Velvet V6 rim, 1 px.
"""
import math

import numpy as np
from PIL import Image

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (128, 80), "anchor": [64, 79], "tier": "normal", "ramp": "V", "prefix": "enemy_chip-golem",
        "ground": True}
GLINT = (0, -64)  # data/enemies.json chip_golem params.glint

VEL = pix.Mat(["V2", "V3", "V4"], line="V1", light=0.34, shadow=0.2, hl=False, side=False)
VEL_LOW = pix.Mat(["V2", "V3", "V4"], line="V1", light=0.2, shadow=0.42, hl=False, side=False)
VEL_REAR = pix.Mat(["V2", "V3"], line="V1", light=0.3, shadow=0.0, hl=False, side=False)
GREY = pix.Mat(["N5", "N6", "N7"], line="N4", light=0.34, shadow=0.22, hl=False, side=False)
GREY_LOW = pix.Mat(["N4", "N5", "N6"], line="N3", light=0.25, shadow=0.35, hl=False, side=False)
GOLD = pix.Mat(["W3", "W4", "W5", "F5"], line="W2", light=0.45, shadow=0.2, side=False)
NOTCH = {id(VEL): "N7", id(VEL_LOW): "N7", id(VEL_REAR): "N6", id(GREY): "V5", id(GREY_LOW): "V4"}
SPOT_TORSO = "V3"
RIM = "V6"
SMEAR = ("N7", "N8")   # body, leading edge: the Debt Collector's smear
HIP = (64, 64)
DIAG = (0.0, 26.57, 45.0)

# torso stacks bottom to top: (material, half width, side step)
TORSO = [(VEL_LOW, 15, 0), (GREY_LOW, 18, 1), (VEL, 20, -1), (GREY, 21, 1)]
TH = 3.5          # stack half thickness: two merged chips
GAP = 7.0


def snap(a):
    """Nearest of 0, 26.6 or 45 degrees (either sign), for clean steps."""
    s = 1 if a >= 0 else -1
    return s * min(DIAG, key=lambda d: abs(abs(a) - d))


def chip_mask(c, ctr, hw, hh, ang):
    if ang == 0:
        # edge-on chip: a rectangle with its corners cut by 1 px
        x0, x1 = round(ctr[0] - hw), round(ctr[0] + hw)
        y0, y1 = round(ctr[1] - hh), round(ctr[1] + hh)
        m = c.rect(x0, y0, x1, y1)
        for (x, y) in ((x0, y0), (x1 - 1, y0), (x0, y1 - 1), (x1 - 1, y1 - 1)):
            m &= ~c.rect(x, y, x + 1, y + 1)
        return m
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    L = max(hw - hh, 0.01)
    return c.capsule((ctr[0] - ux * L, ctr[1] - uy * L), (ctr[0] + ux * L, ctr[1] + uy * L), hh)


def chip(f, c, ctr, hw, hh, ang, mat, notches=True, phase=0.0, shadow=1, step=8.0, key=None):
    """One chip (or a stack of merged chips) with 2 px notches across it."""
    m = chip_mask(c, ctr, hw, hh, ang)
    f.add(m, mat, shadow=shadow, clean=False)
    key = key or NOTCH.get(id(mat))
    if notches and key and hw >= 5:
        a = math.radians(ang)
        ux, uy = math.cos(a), math.sin(a)
        s = -hw + 4.0 + (phase % 1.0) * step
        while s <= hw - 3.5:
            x, y = ctr[0] + ux * s, ctr[1] + uy * s
            if abs(ang) < 10:
                ins = c.rect(round(x) - 1, round(y - hh + 1.0), round(x) + 1, round(y + hh - 0.5))
            else:
                ins = c.ellipse(x, y, 1.3, 1.3)
            f.over(ins & m, key)
            s += step
    return m


def column(f, c, p0, p1, n, hw, hh, mat, phase=0.0):
    """n chips strung from p0 to p1, each lying across the line."""
    ang = math.degrees(math.atan2(p1[1] - p0[1], p1[0] - p0[0])) + 90
    for k in range(n):
        q = pix.lerp(p0, p1, k / max(n - 1, 1))
        chip(f, c, q, hw, hh, ang, mat, notches=False, phase=phase + k * 0.37)


def arm(f, c, sh, el, hand, mat, r):
    """An arm of tight-strung chips: one tube per bone (clean edges), a Bone
    or Pewter notch ring at the elbow so it still reads as chips."""
    f.add(c.capsule(sh, el, r, r - 0.4) | c.capsule(el, hand, r - 0.4, r - 0.6), mat)
    f.over(c.ellipse(el[0], el[1], 1.4, 1.4), NOTCH[id(mat)])


def fist(f, c, elbow, hand, size=8.5, mat=GREY):
    """Two broad Pewter chip faces continuing the forearm. Returns the
    centre of the outer (top) face."""
    dx, dy = hand[0] - elbow[0], hand[1] - elbow[1]
    L = math.hypot(dx, dy) or 1
    ux, uy = dx / L, dy / L
    a = 0
    out = None
    sgn = 1 if uy >= 0 else -1
    for k in range(2):
        q = (hand[0] + ux * 2, hand[1] + sgn * (k * 6 - 1))
        chip(f, c, q, size, 3.0, a, mat, phase=0.5, step=9.0)
        out = q
    return out


def head(f, c, p, B, top_y, lean):
    tilt = p.get("tilt", 0)
    hd = p.get("head_dy", 0)
    hx0 = 62 + 3 * 2.2 + 8 + p.get("shear", 0) * 4 + p.get("head_dx", 2)
    head_y = top_y - TH - 2.4 + hd
    a = snap(lean + tilt)
    q0 = B(hx0, head_y)
    chip(f, c, q0, 8.5, 2.6, a, GREY, notches=False)
    q1 = B(hx0 + 0.8 + p.get("cap_dx", 0), head_y - 5.0)
    chip(f, c, q1, 8.0, 2.4, a, VEL, phase=0.6)
    btn = B(hx0 + 1.6 + p.get("cap_dx", 0), head_y - 9.4)
    chip(f, c, btn, 5.5, 2.0, a, GOLD, notches=False, shadow=0)
    dm = c.poly([(btn[0], btn[1] - 1.8), (btn[0] + 2.1, btn[1]), (btn[0], btn[1] + 1.8), (btn[0] - 2.1, btn[1])])
    f.over(dm, "V4")
    f.over(c.rect(round(btn[0]), round(btn[1]) - 1, round(btn[0]) + 1, round(btn[1])), "V5")
    # visor slot and two 2 px Ember eyes
    vx, vy = q0[0], round(q0[1])
    f.over(c.rect(round(vx - 4), vy - 1, round(vx + 8), vy + 1) & chip_mask(c, q0, 9, 5, a), "N1")
    ex = int(round(vx + 1))
    for dxe in (0, 1, 4, 5):
        f.px(ex + dxe, vy - 1, "N4" if p.get("dead") else "F3")


def draw(p, flash=False, glint_at=None, sm=None):
    f = pix.Frame(128, 80)
    c = f.c
    bx, by = p.get("bx", 0), p.get("by", 0)
    lean = p.get("lean", 0)
    wob = p.get("wob", 0.0)
    shear = p.get("shear", 0.0)
    td = p.get("torso_dy", 0)
    fd = p.get("fist_dy", 0)
    hip = (HIP[0] + bx, HIP[1] + by)

    def B(x, y):
        return pix.rot((x + bx, y + by), hip, lean)

    ys = [60 + td - k * GAP for k in range(len(TORSO))]
    top_y = ys[-1]
    # rear arm (behind the torso): darker Velvet chips, a Pewter fist
    sh_b = B(52, top_y + 3)
    hb = p.get("hand_b", (44, 67))
    hb = (hb[0], hb[1] + fd)
    eb = ik(sh_b, hb, 13, 13, bend=p.get("bend_b", 1))
    arm(f, c, sh_b, eb, hb, VEL_REAR, 3.6)
    fist(f, c, eb, hb, size=p.get("fist", 7.5), mat=GREY_LOW)
    # legs: two squat chip columns, Pewter foot chips
    feet = p.get("feet", ((54, 0), (74, 0)))
    for i, (fx, lift) in enumerate(feet):
        top = (hip[0] + (-8 if i == 0 else 8), hip[1] + 1)
        foot = (fx + bx * 0.3, 74.5 - lift)
        column(f, c, foot, top, 2, 6.5, 3.0, VEL_REAR if i == 0 else VEL_LOW)
        chip(f, c, (foot[0] + 1, foot[1] + 2.6), 7.5, 1.6, 0, GREY_LOW, notches=False, shadow=0)
    # torso: thick stacks, staggered forward (the hunch), stepping 1 px
    for k, (mat, hw, step) in enumerate(TORSO):
        stagger = k * 2.2 + shear * k * k * 0.25 + wob * (1 if k % 2 else -1) * 0.6 + step
        q = B(62 + stagger, ys[k])
        chip(f, c, q, hw, TH, snap(lean), mat, phase=0.2 * k + p.get("spin", 0.0), step=10.0,
             key=SPOT_TORSO if mat in (GREY, GREY_LOW) else None)
    front_head = p.get("head_front", False)
    if not front_head:
        head(f, c, p, B, top_y, lean)
    # front arm over the body: Velvet chips, a Pewter fist
    sh_f = B(86, top_y + 3)
    hf = p.get("hand_f", (92, 67))
    hf = (hf[0], hf[1] + fd)
    ef = ik(sh_f, hf, 13, 13, bend=p.get("bend_f", 1))
    arm(f, c, sh_f, ef, hf, VEL, 4.0)
    fist(f, c, ef, hf, size=p.get("fist", 7.5) + 1.0)
    if front_head:
        head(f, c, p, B, top_y, lean)
    for (x, y, a, mat) in p.get("loose", ()):
        chip(f, c, (x, y), 4.0, 1.6, snap(a), mat, notches=False, shadow=0)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, SMEAR[0])
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), SMEAR[1])
    if p.get("dust"):
        x0, w = p["dust"]
        for k, (dx, h) in enumerate(((-w, 2), (-w + 5, 4), (w - 6, 4), (w - 1, 2))):
            f.post(c.ellipse(x0 + dx, 77 - h / 2, 2.4, h / 2 + 0.6), "N5" if k % 2 else "N6")
    if glint_at:
        tell_glint(f, glint_at[0], glint_at[1])
    img = f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.4)
    return clean_rim(img)


def tell_glint(f, x, y):
    """The rig's size-2 F3 glint (Candle centre, Ink ring) on a Candle ring
    and an outer Ink ring, so it reads on the Pewter fist and on the room."""
    core = {(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)} | {(2, 0), (-2, 0), (0, 2), (0, -2)}

    def grow(s):
        return s | {(a + ox, b + oy) for a, b in s for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1))}
    g1 = grow(core)
    g2 = grow(g1)
    g3 = grow(g2)
    for dx, dy in g3 - g2:
        f.px(x + dx, y + dy, "N1", post=True)
    for dx, dy in g2 - g1:
        f.px(x + dx, y + dy, "N8", post=True)
    glint(f, x, y, size=2)


def clean_rim(img, key=RIM):
    """Strips rim pixels from undersides and from the rear (left) side: a V6
    pixel whose lower neighbour is outside the figure while the one above is
    inside, or a V6 pixel on a left-facing edge that is not also top-facing,
    takes the colour of the pixel above (or of its right neighbour)."""
    arr = np.array(img)
    rgb = pix.RGB[key]
    ink = pix.RGB["N1"]
    h, w, _ = arr.shape
    is_key = (arr[..., 3] == 255) & np.all(arr[..., :3] == rgb, axis=-1)
    inside = (arr[..., 3] == 255) & ~np.all(arr[..., :3] == ink, axis=-1)
    rows = np.where(inside.any(axis=1))[0]
    top = int(rows[0]) if len(rows) else 0
    for _ in range(2):
        changed = False
        for y, x in zip(*np.where(is_key)):
            below_out = y + 1 >= h or not inside[y + 1, x]
            above_in = y > 0 and inside[y - 1, x] and not is_key[y - 1, x]
            left_out = x == 0 or not inside[y, x - 1]
            top_facing = y == 0 or not inside[y - 1, x]
            if (below_out and above_in) or (left_out and not top_facing and y > top + 2):
                src = (y - 1, x) if (y > 0 and inside[y - 1, x] and not is_key[y - 1, x]) else (y, min(x + 1, w - 1))
                arr[y, x] = arr[src]
                is_key[y, x] = False
                changed = True
        if not changed:
            break
    # join diagonal rim steps into 2 px runs (a lone rim pixel whose only rim
    # neighbour is diagonal below also colours the inside pixel under it)
    for y, x in zip(*np.where(is_key)):
        if any(0 <= y + dy < h and 0 <= x + dx < w and is_key[y + dy, x + dx] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            continue
        for dx in (1, -1):
            if y + 1 < h and 0 <= x + dx < w and is_key[y + 1, x + dx] and inside[y + 1, x] and not is_key[y + 1, x]:
                arr[y + 1, x] = arr[y, x]
                is_key[y + 1, x] = True
                break
    return Image.fromarray(arr, "RGBA")


def ground_offset(img):
    a = np.array(img)[..., 3]
    ys = np.where((a == 255).any(axis=1))[0]
    return max(0, SPEC["anchor"][1] - int(ys[-1]))


def frames():
    out = {}
    # idle: the chips settle in sequence: head, then torso, then fists
    seq = [dict(), dict(head_dy=1, cap_dx=1), dict(head_dy=1, torso_dy=1, fist_dy=1),
           dict(torso_dy=1, fist_dy=1, cap_dx=-1)]
    idle = [draw(dict(lean=3, hand_f=(94, 67), hand_b=(45, 67), spin=0.0, **q)) for q in seq]
    out["idle"] = idle
    go = ground_offset(idle[0])
    gx, gy = SPEC["anchor"][0] + GLINT[0], SPEC["anchor"][1] + GLINT[1] - go
    # move: heavy waddle; the stack rocks over the planted leg
    cyc = [
        dict(by=0, lean=3, feet=((52, 0), (76, 0)), hand_f=(94, 65), hand_b=(42, 67), wob=0.8),
        dict(by=1, lean=4, feet=((55, 5), (75, 0)), hand_f=(92, 67), hand_b=(46, 68), wob=0.4, fist_dy=1),
        dict(by=-1, lean=2, feet=((58, 1), (74, 0)), hand_f=(89, 68), hand_b=(50, 66), wob=-0.3, head_dy=1),
        dict(by=0, lean=3, feet=((56, 0), (72, 0)), hand_f=(87, 67), hand_b=(50, 67), wob=-0.8),
        dict(by=1, lean=4, feet=((55, 0), (75, 5)), hand_f=(89, 68), hand_b=(46, 68), wob=-0.4, fist_dy=1),
        dict(by=-1, lean=2, feet=((53, 0), (78, 1)), hand_f=(92, 66), hand_b=(43, 68), wob=0.3, head_dy=1),
    ]
    out["move"] = [draw(q) for q in cyc]
    # windup: squat, then both fists hauled overhead; the head stays in front
    w0 = dict(by=2, lean=-3, hand_f=(86, 50), hand_b=(50, 52), wob=-0.4, head_front=True)
    w1 = dict(by=1, lean=-5, hand_f=(76, 30), hand_b=(60, 30), head_front=True, head_dx=4)
    w2 = dict(by=0, lean=-5, hand_f=(68, 24), hand_b=(58, 24), head_front=True, head_dx=5, fist=8.0)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_at=(gx, gy))]
    # attack: fists come over, smash the floor in front, chips jump, recover
    a0 = dict(by=0, lean=8, hand_f=(96, 34), hand_b=(84, 34), bend_f=-1, bend_b=-1, shear=0.4)
    a1 = dict(by=3, lean=16, hand_f=(102, 68), hand_b=(94, 68), bend_f=-1, bend_b=-1, shear=0.8,
              dust=(101, 13))
    a2 = dict(by=3, lean=14, hand_f=(102, 69), hand_b=(94, 69), bend_f=-1, bend_b=-1, shear=0.7,
              dust=(101, 16), loose=((113, 57, 27, GREY), (86, 56, -27, VEL)))
    a3 = dict(by=1, lean=6, hand_f=(96, 67), hand_b=(70, 67), shear=0.3, loose=((116, 75, 0, GREY), (84, 76, 0, VEL)))
    out["attack"] = [draw(a0), draw(a1, sm=((80, 40), 32, 24, 300, 60)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(bx=-3, lean=-9, shear=-1.2, wob=1.2, hand_f=(84, 60), hand_b=(40, 64))),
                   draw(dict(bx=-2, lean=-4, shear=-0.6, wob=-0.8, hand_f=(88, 66), hand_b=(42, 67)))]
    out["death"] = death()
    return out


# --------------------------------------------------------------------------- death
# Every chip of the fallen tower: (standing centre, half width, half height,
# material, heap rest (x, y)). Heap: a low pile in front of the feet.
PIECES = [
    # legs and foot chips
    ((54, 74.5), 6.5, 3.0, VEL_REAR, (32, 69.0)), ((74, 74.5), 6.5, 3.0, VEL_LOW, (92, 69.0)),
    ((54, 68), 6.5, 3.0, VEL_REAR, (48, 62.5)), ((74, 68), 6.5, 3.0, VEL_LOW, (96, 62.5)),
    # torso stacks
    ((62, 60), 15, 3.5, VEL_LOW, (72, 62.5)), ((65.2, 53), 18, 3.5, GREY_LOW, (62, 69.0)),
    ((65.4, 46), 20, 3.5, VEL, (50, 75.5)), ((69.6, 39), 21, 3.5, GREY, (92, 75.5)),
    # fists
    ((94, 66), 8.5, 2.6, GREY, (118, 76.0)), ((94, 71), 8.5, 2.6, GREY, (108, 70.5)),
    ((45, 66), 7.5, 2.6, GREY_LOW, (18, 76.0)), ((45, 71), 7.5, 2.6, GREY_LOW, (18, 70.5)),
    # head
    ((80, 31), 8.5, 2.6, GREY, (72, 57.0)),
]


def death():
    out = []
    # 0: recoil, the stack shears back; 1: it sways forward past balance
    out.append(draw(dict(bx=-3, lean=-10, shear=-1.4, wob=1.4, hand_f=(84, 58), hand_b=(40, 62))))
    out.append(draw(dict(bx=1, lean=10, shear=1.4, wob=-1.4, by=2, hand_f=(98, 70), hand_b=(70, 70), bend_f=-1,
                         dead=True)))
    pivot = (66, 78)
    # (tower tilt, spill 0..1, button centre, button angle, settle)
    sched = [(26.57, 0.0, (96, 30), 26.57, 0), (45.0, 0.35, (106, 42), 45.0, 0), (45.0, 0.8, (98, 44), 0, 0),
             (45.0, 1.0, (78, 42), 26.57, 0), (45.0, 1.0, (72, 52.5), 0, 1)]
    for fi, (tilt, spill, bpos, bang, settle) in enumerate(sched):
        f = pix.Frame(128, 80)
        c = f.c
        items = []
        for k, (ctr, hw, hh, mat, rest) in enumerate(PIECES):
            h = (78 - ctr[1]) / 60.0
            ang = tilt * min(1.0, 0.4 + h)
            q = pix.rot(ctr, pivot, ang)
            q = (q[0], min(q[1], 76.5))
            t = min(1.0, max(0.0, spill * (0.6 + h)))
            x = q[0] + (rest[0] - q[0]) * t
            y = q[1] + (rest[1] - q[1]) * t
            if 0.05 < t < 0.95:
                y -= math.sin(t * math.pi) * (3 + (k % 3) * 2)
            if t >= 0.95:
                a = 0.0
                y += settle * (0.5 if k % 2 else 0.0)
            else:
                a = snap(ang * (1 - t))
            items.append((y, (x, y), hw, hh, a, mat, k))
        items.sort(key=lambda r: -r[0])
        for _, q, hw, hh, a, mat, k in items:
            chip(f, c, q, hw, hh, a, mat, phase=0.2 * k, shadow=0)
        # a few single chips thrown clear in the middle frames
        if 1 <= fi <= 2:
            for (x, y, a, mat) in [((112, 52, 27, GREY), (26, 58, -27, VEL)), ((118, 68, 0, GREY), (20, 70, 45, VEL))][fi - 1]:
                chip(f, c, (x, y), 4.0, 1.6, snap(a), mat, notches=False, shadow=0)
        chip(f, c, bpos, 5.5, 2.0, bang, GOLD, notches=False, shadow=0)
        if bang == 0:
            f.over(c.poly([(bpos[0], bpos[1] - 1.8), (bpos[0] + 2.1, bpos[1]), (bpos[0], bpos[1] + 1.8),
                           (bpos[0] - 2.1, bpos[1])]), "V4")
        out.append(clean_rim(f.render(rim_key=RIM, rim_top=0.9, rim_side=0.5)))
    return out
