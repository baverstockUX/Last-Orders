#!/usr/bin/env python3
"""The door, Scene 5, closed and open (opening-story.md; round 2 fixes from
production/qa/evidence/prologue/critics/round1, items 3 and 4; round 3
fixes from critics/round2: a hand-drawn lantern with no painted glow, the
light round the leaf varied by the gap, a stepped spill on the step; in
the open frame the leaf swung in on the hinge side, the room redrawn by
hand in three values, the step and near cobbles flooded, lit edges on the
jamb faces and the plants).

Closed source: raw/door2_xrasCVXy6AsTTZC9ADyT.png, an image edit of the
round 1 pick (door_BcIjCyfJeUrkya0auMss) with the painted rain taken out
(the game draws rain at run time over this scene), the plaster cleaned to
flat panels and the sign's tankard made one solid shape.
Open source: raw/dooropen2_dJS0xRxaC16QxtgYAtY4.png, an image edit of the
closed source with the door swung in on the Hollow Flagon: bar, bottles,
hearth, a ring chandelier and a clock above the bar.

Palette: master plus the Hearthlight H ramp only. All emitted and reflected
warm light (the door's edge, its grille, the lantern, the lit window, the
cobble reflections, the interior) is H; no Ember F4 to F6, no Candle N8, no
Arcane. Plaster is Bone N7 and Pewter N6 with one cool Damp C4 shadow step.

Hand passes on the 640 x 360 grid:
- warm light run round the whole door leaf (arch top and hinge side as
  well as the latch side): a 1 px H5 line in the gap with an H4 outer step,
  an H6 core at the latch gap and along the sill, so the door edge is the
  brightest edge in the frame;
- the lantern's wall pool stepped down one band so the door beats it;
- door-open is the closed frame plus a masked patch (the doorway, the step
  and the light flood on the cobbles in front of it): every pixel outside
  the patch is copied from the closed frame, so the crossfade changes only
  what the door changes;
- the clock above the bar redrawn by hand: Bone face, Ink rim, no numerals,
  hands at a minute to midnight.
"""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tools"))
import bandq  # noqa: E402
from pal import rgba, sweep, RGB  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "asset-pipeline"))
import scenepix  # noqa: E402

RAW = os.path.join(HERE, "raw")
OUT = os.path.abspath(os.path.join(HERE, "..", "..", "scenes", "prologue"))
SRC_CLOSED = os.path.join(RAW, "door2_xrasCVXy6AsTTZC9ADyT.png")
SRC_OPEN = os.path.join(RAW, "dooropen2_dJS0xRxaC16QxtgYAtY4.png")
W, H = 640, 360

# Door leaf on the 640 grid: vertical sides x 265..404, arch springing at
# y 85 with its crown at y 43, sill at y 275.
LEAF_X0, LEAF_X1, SPRING, CROWN, SILL = 265, 404, 85, 43, 275
LANTERN = (440, 40, 520, 160)


# Round 3 (critic A item 3 fix 2): the arch is built from a fixed run
# pattern, the same on both shoulders, so its steps are consistent: from
# the springing up, vertical runs of 6, 5, 4, 3, 3, 2, 2, 1, 1 rows, then
# horizontal runs of 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 6 px to the crown.
ARCH_V = (6, 5, 4, 3, 3, 2, 2, 1, 1)
ARCH_H = (1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 6)


def arch_edges():
    """Left edge x of the leaf per row from the crown row to SPRING."""
    edge = {}
    x, y = LEAF_X0, SPRING
    for v in ARCH_V:
        for _ in range(v):
            edge[y] = x
            y -= 1
        x += 1
    for h in ARCH_H:
        edge[y] = x
        x += h
        y -= 1
    return edge


def leaf_mask():
    yy, xx = np.mgrid[0:H, 0:W]
    body = (xx >= LEAF_X0) & (xx <= LEAF_X1) & (yy >= SPRING) & (yy <= SILL)
    for y, xl in arch_edges().items():
        xr = LEAF_X0 + LEAF_X1 - xl
        body[y, xl:xr + 1] = True
    return body


def dilate(m, n=1):
    for _ in range(n):
        p = np.pad(m, 1)
        m = m | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    return m


REMAP = {"F4": "H4", "F5": "H5", "F6": "H6", "N8": "H6", "W6": "H5", "A1": "N3", "A2": "N4", "A3": "N5",
         "L3": "L2", "F3": "H3", "F2": "H2", "F1": "H1"}


def quantise(src):
    """scenepix full-frame pass on the master palette plus H, then every
    Ember, Candle, Straw and Arcane pixel moved onto the Hearthlight ramp or
    the neutrals (critic A item 3 fix 1)."""
    img, _ = scenepix.process(src, W, H, layer="full", ramp="H")
    a = np.asarray(img).copy()
    masks = {k: is_col(a, [k]) for k in REMAP}
    for k, v in REMAP.items():
        a[masks[k]] = rgba(v)
    return a


def is_col(a, names):
    m = np.zeros((H, W), bool)
    for n in names:
        m |= np.all(a[..., :3] == RGB[n], -1)
    return m


# Strap hinge rows on the hinge side (their centres); the gap closes there.
HINGE_ROWS = (133, 231)
RING_ROW = 160           # the latch ring; the latch-side gap widens below it


def light_ring(a, drawn):
    """Round 3 (critic A item 3 fix 2, critic B item 3 fix 1): the light
    escaping round the leaf varies with the gap. Arch top: 1 px H5. Hinge
    side: 1 px H4, closed for 3 px where each strap hinge crosses. Latch
    side: 1 px H5 above the ring, 2 px below it (an H6 core in the gap, H5
    outside) down to the sill. Sill: 2 px (H6 over H5). Short H4 rays of 2
    to 4 px spill onto the jamb stone at the latch side and below the sill,
    nowhere else; no outer step anywhere else (no neon outline)."""
    leaf = leaf_mask()
    gap = dilate(leaf) & ~leaf
    yy, xx = np.mgrid[0:H, 0:W]
    arch = gap & (yy < SPRING)
    hinge = gap & (yy >= SPRING) & (xx < LEAF_X0) & (yy <= SILL)
    latch = gap & (yy >= SPRING) & (xx > LEAF_X1) & (yy <= SILL)
    # Clear round-2's outer step: the pixel outside the gap takes the
    # colour of the pixel two further out (the frame as it was).
    outer = dilate(leaf, 2) & ~dilate(leaf) & (yy <= SILL)
    for y, x in zip(*np.nonzero(outer)):
        if tuple(a[y, x, :3]) in (RGB["H4"], RGB["H5"]):
            dx = -1 if x < (LEAF_X0 + LEAF_X1) // 2 else 1
            dy = -1 if y < SPRING else 0
            a[y, x] = a[y + 2 * dy, x + 2 * dx] if dy else a[y, x + 2 * dx]
    a[arch] = rgba("H5")
    a[hinge] = rgba("H4")
    for hr in HINGE_ROWS:
        a[hr - 1:hr + 2, LEAF_X0 - 1] = rgba("N1")
    a[latch] = rgba("H5")
    a[RING_ROW:SILL + 1, LEAF_X1 + 1] = rgba("H6")
    a[RING_ROW:SILL + 1, LEAF_X1 + 2] = rgba("H5")
    a[SILL + 1, LEAF_X0 - 1:LEAF_X1 + 3] = rgba("H6")
    a[SILL + 2, LEAF_X0 - 1:LEAF_X1 + 3] = rgba("H5")
    # Rays onto the jamb at the latch side (horizontal, 2 to 4 px).
    for (y, ln) in ((196, 3), (238, 4), (262, 2)):
        a[y, LEAF_X1 + 3:LEAF_X1 + 3 + ln] = rgba("H4")
    drawn |= gap | outer
    drawn[SILL + 1:SILL + 3, LEAF_X0 - 1:LEAF_X1 + 3] = True
    drawn[RING_ROW:SILL + 1, LEAF_X1 + 1:LEAF_X1 + 7] = True


# Round 4: the step's top face is laid as stones; the joints (x) run
# through it, so the spill falls stone by stone.
STEP_JOINTS = (262, 279, 297, 313, 331, 348, 364, 381, 397, 413)


def step_spill(a, drawn):
    """Round 4 (critic A door fix 1, critic B polish): the sill light falls
    on the step stones' top faces only. The step top (rows SILL+3 to
    SILL+10) is laid as stones with N2 joints. The three stones nearest the
    latch take H3 to a depth that steps down toward the latch, then a row
    of H2; the next two take H2 only, shallower; the rest stay cold. The
    joints stay N2 and the lit depth changes at every joint, so no row runs
    straight across the step. One 2 px H4 ray from the sill on the stone
    under the latch corner; H2 on the step's front edge there."""
    y0, y1 = SILL + 3, SILL + 10
    xa, xb = STEP_JOINTS[0], STEP_JOINTS[-1]
    # Cold base: N4 top, the front lip's two rows N5 (as the source has).
    for y in range(y0, y1 + 1):
        a[y, xa:xb + 1] = rgba("N5" if y >= y1 - 1 else "N4")
    # Lit stones: (index of the stone counted from the latch end, tone, depth at
    # the stone's left end, extra depth at its right end).
    lit = {0: ("H3", 5, 2), 1: ("H3", 4, 1), 2: ("H3", 2, 1), 3: ("H2", 2, 1), 4: ("H2", 1, 0)}
    stones = list(zip(STEP_JOINTS[:-1], STEP_JOINTS[1:]))
    for i, (sx0, sx1) in enumerate(reversed(stones)):
        if i not in lit:
            continue
        tone, d0, extra = lit[i]
        for x in range(sx0 + 1, sx1):
            d = d0 + (extra * (x - sx0)) // max(1, (sx1 - sx0 - 1))
            for y in range(y0, min(y0 + d, y1 + 1)):
                a[y, x] = rgba(tone)
            if tone == "H3" and y0 + d <= y1:
                a[y0 + d, x] = rgba("H2")
        # The lip of the two nearest stones catches a little light.
        if i < 2:
            a[y1 - 1:y1 + 1, sx0 + 2:sx1 - 1] = rgba("H2")
    for jx in STEP_JOINTS:
        a[y0:y1 + 1, jx] = rgba("N2")
    a[y0:y0 + 3, 388:390] = rgba("H4")
    # The step's front edge under the latch corner.
    stone = is_col(a, ["N3", "N4", "N5", "N6", "W2", "W3", "W4", "C2", "C3", "C4", "H4", "H5", "H6"])
    for y in range(SILL + 11, SILL + 15):
        for x in range(LEAF_X1 - 14 + (y - SILL - 11) * 2, LEAF_X1 + 6):
            if stone[y, x] or is_col(a[y:y + 1, x:x + 1], ["C1", "N2"]).any():
                a[y, x] = rgba("H2")
                drawn[y, x] = True
    drawn[y0:y1 + 1, xa:xb + 1] = True


def latch_edge(a, drawn):
    """Round 4 (critic A door fix 2): the latch-side light as clean lines.
    The loose H2 and H3 pixels on the plank and the jamb (x 399 to 410)
    become plank (W2/W3) or jamb (W2); above the ring the gap is one 1 px
    H5 line (x LEAF_X1+1), from the ring down an H4 column inside it on
    the leaf's edge (x LEAF_X1), the H6 core and H5 outside as before."""
    for y in range(SPRING - 20, SILL + 1):
        for x in range(LEAF_X1 - 5, LEAF_X1 + 7):
            c = tuple(a[y, x, :3])
            if x <= LEAF_X1:
                if x >= LEAF_X1 - 1:
                    continue
                if c == RGB["H3"] or c in (RGB["H4"], RGB["H5"], RGB["H6"]):
                    a[y, x] = rgba("W3")
                elif c == RGB["H2"]:
                    a[y, x] = rgba("W2")
            elif x >= LEAF_X1 + 3 and c in (RGB["H2"], RGB["H3"]):
                a[y, x] = rgba("W2")
    yy = np.arange(H)
    for y in range(SPRING - 20, SILL + 1):
        if y < RING_ROW:
            if tuple(a[y, LEAF_X1 + 1, :3]) == RGB["H5"]:
                for x in (LEAF_X1 - 1, LEAF_X1):
                    if tuple(a[y, x, :3]) in (RGB["H2"], RGB["H3"], RGB["H4"], RGB["H5"], RGB["H6"]):
                        a[y, x] = rgba("W3")
                if tuple(a[y, LEAF_X1 + 2, :3]) in (RGB["H2"], RGB["H3"], RGB["H4"], RGB["H5"]):
                    a[y, LEAF_X1 + 2] = rgba("W2")
                drawn[y, LEAF_X1 - 1:LEAF_X1 + 3] = True
        else:
            a[y, LEAF_X1 - 1] = rgba("W3") if tuple(a[y, LEAF_X1 - 1, :3])[0] > 150 else a[y, LEAF_X1 - 1]
            a[y, LEAF_X1] = rgba("H4")
            drawn[y, LEAF_X1 - 1:LEAF_X1 + 3] = True
    # The latch ring itself stays as drawn (rows round RING_ROW).


def merge_small(a, box, min_size, keep):
    """Clusters (4-connected, one colour) under min_size px inside box take
    their commonest outside neighbour colour; keep is never changed."""
    from scipy import ndimage
    x0, y0, x1, y1 = box
    for _ in range(3):
        sub = a[y0:y1, x0:x1]
        v = (sub[..., 0].astype(np.int64) << 16) | (sub[..., 1].astype(np.int64) << 8) | sub[..., 2]
        changed = 0
        for c in np.unique(v):
            lab, k = ndimage.label(v == c)
            if not k:
                continue
            sizes = ndimage.sum(np.ones_like(v), lab, range(1, k + 1))
            for i in np.nonzero(sizes < min_size)[0]:
                m = lab == i + 1
                ring = ndimage.binary_dilation(m) & ~m
                if keep[y0:y1, x0:x1][m].any():
                    continue
                cols, cnt = np.unique(v[ring], return_counts=True)
                if not len(cols):
                    continue
                best = int(cols[np.argmax(cnt)])
                sub[m] = (best >> 16 & 255, best >> 8 & 255, best & 255, 255)
                changed += 1
        if not changed:
            break


LANTERN_ZONE = (440, 36, 524, 184)
LANTERN_BODY = (472, 46, 502, 136)
PLASTER = (467, 510)
WINDOW = (586, 64, 640, 178)
MULLION = (619, 628)


LANTERN_ART = [
    # cap, glass housing and base, hand drawn (round 3); x0 474, y0 80
    "...........KKK...........",
    "..........KK2KK..........",
    "..........KK2KK..........",
    ".......KKKKKKKKKKK.......",
    "......KK22222222KKK......",
    ".....KK3222222222KKK.....",
    "....KK33222222222222KK...",
    "...KK3322222222222222KK..",
    "..KK332222222222222222KK.",
    ".KKKKKKKKKKKKKKKKKKKKKKKK",
    "KKKKKKKKKKKKKKKKKKKKKKKKK",
    "KK3333KKKK3333333KKKK33KK",
    "KK4444K44K4444444K44K44KK",
    "KK4444K45K5555555K54K44KK",
    "KK4444K45K5555555K54K44KK",
    "KK4444K45K5566655K54K44KK",
    "KK4444K45K5566655K54K44KK",
    "KK4444K45K5566655K54K44KK",
    "KK4444K45K5666665K54K44KK",
    "KK4444K45K5666665K54K44KK",
    "KK4444K45K5666665K54K44KK",
    "KK4444K45K5566655K54K44KK",
    "KK4444K45K5566655K54K44KK",
    "KK4444K45K5556555K54K44KK",
    "KK4444K45K5556555K54K44KK",
    "KKKKKKKKKKKKKKKKKKKKKKKKK",
    "KK4444K45K5555555K54K44KK",
    "KK4444K45K5555555K54K44KK",
    "KK3333K44K4444444K44K33KK",
    "KK3333K33K4444444K33K33KK",
    "KK3333K33K3333333K33K33KK",
    "KKKKKKKKKKKKKKKKKKKKKKKKK",
    "KKKKKKKKKKKKKKKKKKKKKKKKK",
    ".KK22222222222222222222KK",
    "...KK222222222222222KK...",
    ".....KKKKKKKKKKKKKKK.....",
    "..........KKKKK..........",
    "...........KKK...........",
]
LANTERN_KEY = {"K": "N1", "2": "N2", "3": "H3", "4": "H4", "5": "H5", "6": "H6"}
LANTERN_X0, LANTERN_Y0 = 474, 80


def relight_lantern(a, drawn):
    """Critic A item 3 fix 1 (round 3): no painted glow round the lantern.
    The zone is repainted as the wall it is: the plaster panel Pewter (as
    the other panels), the timber posts and the beam Char and Dark oak.
    The generator's lantern body, which carried a pale ring of painted
    glow, is replaced by a hand-drawn lantern (iron cap, four panes with
    the flame in the middle pair, iron base); only the bracket and hook
    above it are kept. Two Tan columns on the plaster beside the glass are
    the only light on the wall: the runtime point light makes the pool."""
    x0, y0, x1, y1 = LANTERN_ZONE
    zone = bandq.box(H, W, x0, y0, x1, y1)
    body = bandq.box(H, W, *LANTERN_BODY)
    iron = is_col(a, ["N1", "N2", "C1", "C2"])
    yy, xx = np.mgrid[0:H, 0:W]
    bracket = zone & iron & (yy < LANTERN_Y0)
    keep = bracket | (zone & iron & ~body)
    plaster = zone & (xx >= PLASTER[0]) & (xx < PLASTER[1]) & (yy >= 40) & (yy <= 175) & ~keep
    a[plaster] = rgba("N6")
    wood = zone & ~plaster & ~keep
    wmap = {"W3": "W2", "W4": "W2", "W5": "W2", "H2": "W1", "H3": "W2", "H4": "W2", "H5": "W2", "N6": "W2",
            "N7": "W2"}
    ms = {k: wood & is_col(a, [k]) for k in wmap}
    for k, v in wmap.items():
        a[ms[k]] = rgba(v)
    for dy, line in enumerate(LANTERN_ART):
        for dx, ch in enumerate(line):
            if ch in LANTERN_KEY:
                a[LANTERN_Y0 + dy, LANTERN_X0 + dx] = rgba(LANTERN_KEY[ch])
    # Tan on the plaster beside the glass rows only, 2 px each side.
    g0, g1 = LANTERN_Y0 + 12, LANTERN_Y0 + 30
    w = len(LANTERN_ART[0])
    for x in (LANTERN_X0 - 2, LANTERN_X0 - 1, LANTERN_X0 + w, LANTERN_X0 + w + 1):
        for y in range(g0, g1 + 1):
            if plaster[y, x]:
                a[y, x] = rgba("W4")
    drawn |= zone


def window_step(a):
    """Critic A item 3 fix 3: the lit window at the right one step down
    (H6 to H5, H5 to H4), keeping H5 only beside the centre mullion."""
    box = bandq.box(H, W, *WINDOW)
    near = bandq.box(H, W, MULLION[0] - 3, WINDOW[1], MULLION[1] + 3, WINDOW[3])
    m5 = box & is_col(a, ["H5"]) & ~near
    m6 = box & is_col(a, ["H6"])
    a[m5] = rgba("H4")
    a[m6] = rgba("H5")


def calm_cobbles(a, keep):
    """Critic A item 3 fix 4, critic B item 3 fix 3: the cobbles' speckle
    merged into stones. The cold tones (C1 to C4, N2 to N5) take the mode
    of their 5 x 3 neighbourhood; warm reflections (H) take the mode of a
    1 x 5 vertical window, so they run down as streaks; then clusters under
    4 px are merged into their neighbours."""
    from scipy import ndimage
    zone = bandq.box(H, W, 0, SILL + 26, W, H) & ~keep
    names = ["N1", "N2", "N3", "N4", "N5", "C1", "C2", "C3", "C4", "H1", "H2", "H3", "H4", "H5", "W1", "W2", "W3"]
    lab = np.full((H, W), -1)
    for i, n in enumerate(names):
        lab[is_col(a, [n]) & zone] = i
    cold = np.isin(lab, [names.index(n) for n in ("N1", "N2", "N3", "N4", "N5", "C1", "C2", "C3", "C4")])
    warm = (lab >= 0) & ~cold
    for mask, k in ((cold, np.ones((3, 5))), (warm, np.ones((5, 1)))):
        votes = [ndimage.convolve(((lab == i) & mask).astype(float), k, mode="nearest") for i in range(len(names))]
        best = np.argmax(np.stack(votes), 0)
        for i, n in enumerate(names):
            a[mask & (best == i)] = rgba(n)
    # Tiny clusters: one more pass of the orphan sweep handles singles; 2
    # and 3 px clusters take their commonest neighbour.
    for _ in range(2):
        lab2 = np.full((H, W), -1)
        for i, n in enumerate(names):
            lab2[is_col(a, [n]) & zone] = i
        for i, n in enumerate(names):
            cl, k = ndimage.label(lab2 == i)
            if not k:
                continue
            sizes = ndimage.sum(lab2 == i, cl, range(1, k + 1))
            small = np.isin(cl, 1 + np.nonzero(sizes < 4)[0])
            if small.any():
                grown = ndimage.binary_dilation(small) & ~small & zone
                # The commonest neighbour colour per small cluster region.
                ys, xs = np.nonzero(small)
                for y, x in zip(ys, xs):
                    cnt = {}
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        yy_, xx_ = y + dy, x + dx
                        if 0 <= yy_ < H and 0 <= xx_ < W and not small[yy_, xx_]:
                            c = tuple(a[yy_, xx_])
                            cnt[c] = cnt.get(c, 0) + 1
                    if cnt:
                        a[y, x] = max(cnt.items(), key=lambda kv: kv[1])[0]


def build_closed():
    a = quantise(SRC_CLOSED)
    drawn = np.zeros((H, W), bool)
    relight_lantern(a, drawn)
    window_step(a)
    light_ring(a, drawn)
    latch_edge(a, drawn)
    step_spill(a, drawn)
    calm_cobbles(a, drawn)
    a = sweep(a, passes=3, keep=drawn)
    a = sweep(a, passes=4)
    # Round 4: speckle merged into whole shapes in the barrel and the
    # foliage (clusters under 5 px) and everywhere else (under 3 px).
    for box in ((30, 168, 152, 304), (0, 220, 34, 304), (140, 190, 236, 304), (456, 226, 530, 304)):
        merge_small(a, box, 5, drawn)
    merge_small(a, (0, 0, W, H), 3, drawn)
    return sweep(a, passes=2)


PLANT_R = (456, 226, 500, 304)   # the potted plant right of the door
PLANT_L = (186, 196, 236, 300)   # the ivy left of the door


def doorway_patch():
    """Mask of the pixels the open frame may change: the leaf opening with
    its jamb faces, the step, the flood on the cobbles in front, and the
    two plants beside the door (their door-facing edges catch the light)."""
    leaf = dilate(leaf_mask(), 3)
    m = leaf.copy()
    m |= bandq.poly_mask(H, W, [(LEAF_X0 - 4, SILL - 2), (LEAF_X1 + 4, SILL - 2), (LEAF_X1 + 60, H), (LEAF_X0 - 60, H)])
    m |= bandq.box(H, W, *PLANT_R) | bandq.box(H, W, *PLANT_L)
    return m


def clock(a, drawn, cx=350, cy=128):
    """Bone face about 9 px across, Ink rim, Ash ticks at the quarters (no
    numerals), Ink hands: hour hand just short of twelve, minute hand a
    minute before the hour."""
    art = [
        "...KKKKK...",
        "..KBBABBK..",
        ".KBBBKBBBK.",
        "KBBBBKBBBBK",
        "KABBBKBBBAK",
        "KBBBKKBBBBK",
        "KBBBBBBBBBK",
        ".KBBBBBBBK.",
        "..KBBABBK..",
        "...KKKKK...",
    ]
    key = {"K": "N1", "B": "N7", "A": "N5"}
    ox, oy = cx - 5, cy - 5
    for dy, line in enumerate(art):
        for dx, ch in enumerate(line):
            if ch in key:
                a[oy + dy, ox + dx] = rgba(key[ch])
                drawn[oy + dy, ox + dx] = True
    # A Dark oak case round the face, lit H3 on its top edge by the hearth.
    for dx in range(3, 8):
        a[oy - 1, ox + dx] = rgba("H3")
        drawn[oy - 1, ox + dx] = True


# Interior layout on the 640 grid (all inside the leaf opening).
BEAM_Y = 66
CHANDELIER = (333, 94, 20)          # centre x, ring row, half width
SHELVES = (134, 156)                # shelf rows
SHELF_RUNS = ((288, 334), (366, 390))
BAR_TOP = 196
BAR_X1 = 389                        # the bar's end; the hearth wall beyond
CORNER_X = 391                      # the room's right corner (side wall beyond)
FLOOR_Y = 228
SWING_X0, SWING_X1 = 266, 279       # the swung-in leaf against the hinge side
CLOCK_CLEAR = (340, 116, 362, 140)  # wall kept plain round the clock


def lum(rgb):
    r, g, b = [c / 255.0 for c in rgb]
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def stamp(a, leaf, x0, y0, art, key):
    """ASCII art onto the room, clipped to the opening."""
    for dy, line in enumerate(art):
        for dx, ch in enumerate(line):
            y, x = y0 + dy, x0 + dx
            if ch in key and 0 <= y < H and 0 <= x < W and leaf[y, x]:
                a[y, x] = rgba(key[ch])


FIG_KEY = {"K": "H1", "d": "H2", "4": "H4", "5": "H5", "3": "H3"}

# Round 4 (critic A door-open fix 1, critic B fix 1): the crowd. Each is H1
# with an H2 far (left) side, H5 on the head top and an H4 rim on the side
# facing the hearth (right).
# Standing at the bar in profile, facing right, a tankard raised to the
# mouth (H4 rim on the tankard and the forearm).
DRINKER = [
    "...55555....................",
    "..5KKKKK55..................",
    ".5KKKKKKKKK.................",
    ".KKKKKKKKKKK.....4444444....",
    "dKKKKKKKKKKK....KddddddK4...",
    "dKKKKKKKKKKKK...KddddddK4...",
    "dKKKKKKKKKKKKKKKKddddddK4...",
    ".dKKKKKKKKKKKKKKKddddddK4...",
    ".dKKKKKKKKKKK..KKddddddK4...",
    "..dKKKKKKKKK....KddddddK4...",
    "...dKKKKKKK.....KKKKKKKK4...",
    "....KKKKKK.......KKKKKK.....",
    "....KKKKKK.......KKKKKK4....",
    "...dKKKKKKK.....KKKKKKK4....",
    ".ddKKKKKKKKKK..KKKKKKK4.....",
    "ddKKKKKKKKKKKKKKKKKKKK4.....",
    "ddKKKKKKKKKKKKKKKKKKK4......",
    "ddKKKKKKKKKKKKKKKKKK4.......",
    "ddKKKKKKKKKKKKKKKK44........",
    "ddKKKKKKKKKKKKKKKK4.........",
]
# Seated, three-quarter to the left, head thrown back laughing: the chin
# up, the open mouth a wedge of wall between chin and nose.
LAUGHER = [
    "..55............",
    ".5KK5.55........",
    ".KKKK5KK55......",
    ".KKKKKKKKKK55...",
    "..KKKKKKKKKKKK5.",
    "..KKKKKKKKKKKKK4",
    "...KKKKKKKKKKKK4",
    "...KKKKKKKKKKK4.",
    "....KKKKKKKKK4..",
    ".....KKKKKKK....",
    "...ddKKKKKKKK...",
    "..dddKKKKKKKK4..",
    ".dddKKKKKKKKKK4.",
    ".dddKKKKKKKKKKK4",
]
# Behind the bar, facing out, smaller (further back): the keeper.
KEEPER = [
    ".....5555..........",
    "....5KKKK5.........",
    "....KKKKKK4........",
    "....dKKKKK4........",
    "....dKKKKK4........",
    ".....KKKK..........",
    ".ddKKKKKKKKKKK4....",
    "dddKKKKKKKKKKKK4...",
    "dddKKKKKKKKKKKK4...",
    "dddKKKKKKKKKKKK4444",
    "dddKKKKKKKKKKKKKdd4",
    "dddKKKKKKKKKKKKKdd4",
    "dddKKKKKKKKKKKKKdd4",
    "dddKKKKKKKKKKKKKKK4",
]
# Round 5 (critic A fix 1): at the near table by the door, head turned to
# the hearth (right): an H4 cheek, brow and jaw rim, an ear (H3 and H4),
# a 1 px neck notch, the far shoulder sloping away in H2 and the near
# shoulder squared with an H4 top.
NEAR = [
    "...........5555..................",
    ".........55KKKK55................",
    "........5KKKKKKKK5...............",
    "........KKKKKKKKKK4..............",
    ".......dKKKKKKKKKK44.............",
    ".......dKKK34KKKKKK4.............",
    ".......dKKK34KKKKKK44............",
    ".......dKKKKKKKKKK44.............",
    "........KKKKKKKKKK4..............",
    "........dKKKKKKKK44..............",
    ".........dKKKKKK4................",
    "..........KKKKKK.................",
    "..........KKKKKKK................",
    ".......ddKKKKKKKKK44444..........",
    ".....ddKKKKKKKKKKKKKKKK44........",
    "....ddKKKKKKKKKKKKKKKKKKK4.......",
    "...ddKKKKKKKKKKKKKKKKKKKKK4......",
    "..ddKKKKKKKKKKKKKKKKKKKKKK4......",
    ".ddKKKKKKKKKKKKKKKKKKKKKKKK4.....",
] + ["ddKKKKKKKKKKKKKKKKKKKKKKKKK4....."] * 22


def figure_body(a, leaf, x0, y0, rows_, rim=True, far=3):
    """A body below a stamped top: rows_ is a list of (left, right) column
    offsets from x0, one per row from y0; H1 with an H2 far side above the
    bar top and an H4 rim on the right."""
    for i, (l, r) in enumerate(rows_):
        y = y0 + i
        for x in range(x0 + l, x0 + r + 1):
            if not leaf[y, x]:
                continue
            name = "H1"
            if x < x0 + l + far and y < BAR_TOP:
                name = "H2"
            if rim and x == x0 + r and (y < BAR_TOP or y >= FLOOR_Y):
                name = "H4"
            a[y, x] = rgba(name)


def draw_back(a, leaf, cx, hy, kind, lean=0):
    """One seated drinker from behind: kind 0 bare head, 1 hood, 2 hat
    tipped to the right. lean moves the head forward-down and sideways
    (leaning in to a neighbour). H1 with an H2 far side, H5 head top, H4
    shoulder rim on the hearth side; the stool legs run to the floor."""
    m = np.zeros((H, W), bool)
    yy, xx = np.mgrid[0:H, 0:W]
    hx = cx + lean
    rx = 5 if kind == 1 else 4
    m |= ((xx - hx) / (rx + 0.5)) ** 2 + ((yy - hy) / 4.5) ** 2 <= 1
    if kind == 1:   # hood: a peak at the back of the head
        m |= (yy >= hy - 6) & (yy <= hy) & (abs(xx - hx) <= (yy - (hy - 6)))
    if kind == 2:   # hat tipped: the crown leans right, the brim slopes
        for y in range(hy - 9, hy - 3):
            sh = (hy - 4 - y) // 3
            m |= (yy == y) & (xx >= hx - 3 + sh) & (xx <= hx + 4 + sh)
        for dx in range(-8, 9):
            y = hy - 4 + (1 if dx > 3 else 0) - (1 if dx < -4 else 0)
            m[y, hx + dx] = True
            m[y + 1, hx + dx] = True
    for y in range(hy + 4, hy + 9):          # neck into the shoulders
        half = 3 + 2 * (y - hy - 4)
        c = hx + (cx - hx) * (y - hy - 4) // 5
        m |= (yy == y) & (abs(xx - c) <= min(half, 9 + (1 if lean else 0)))
    for y in range(hy + 9, BAR_TOP + 16):    # the back, wider at the hips
        half = 9 + (y - hy - 9) // 14
        m |= (yy == y) & (abs(xx - cx) <= half)
    seat = BAR_TOP + 16
    m |= (yy >= seat) & (yy <= seat + 1) & (abs(xx - cx) <= 8)
    for lx in (cx - 7, cx + 5):
        m |= (yy > seat + 1) & (yy <= 244) & (xx >= lx) & (xx < lx + 2)
    m |= (yy == seat + 14) & (xx >= cx - 7) & (xx <= cx + 6)
    m &= leaf
    a[m] = rgba("H1")
    left = m & ~np.roll(m, 1, axis=1)
    far = (left | np.roll(left, 1, axis=1) | np.roll(left, 2, axis=1)) & m & (yy > hy + 6) & (yy < BAR_TOP)
    a[far] = rgba("H2")
    right = m & ~np.roll(m, -1, axis=1) & (yy > hy + 6) & (yy < BAR_TOP)
    a[right] = rgba("H4")
    top = m & ~np.roll(m, 1, axis=0)
    a[top & (yy < hy + 1)] = rgba("H5")
    a[top & (yy >= hy + 4) & (yy < hy + 10)] = rgba("H4")


def wall_texture(a, leaf, rs, y0, y1, x0, x1, base, mark, avoid):
    """Stepped runs of mark (4 to 10 px, 1 px tall) on base, laid in
    courses 5 to 7 rows apart and offset course to course, so the warm
    planes carry the exterior's broken texture."""
    y = y0 + 2
    while y < y1:
        x = x0 + int(rs.randint(0, 8))
        while x < x1:
            ln = int(rs.randint(4, 11))
            for xx_ in range(x, min(x + ln, x1)):
                if leaf[y, xx_] and not avoid[y, xx_] and tuple(a[y, xx_, :3]) == RGB[base]:
                    a[y, xx_] = rgba(mark)
            x += ln + int(rs.randint(6, 18))
        y += int(rs.randint(5, 8))


def draw_interior(a):
    """Round 4 (critic A door-open fixes 1 to 3, critic B fixes 1 and 2):
    the room in the exterior's hand. Back wall H3 with H2 stepped runs in
    courses; a hard-edged H4 patch round the chandelier's flames and the
    beam over them; the hearth just past the right corner, its fire edge
    showing and an H4 band hard-stepped onto the side wall and the floor;
    floorboards converging on the bar with an H4 sheen on the boards
    nearest the door; one sagging shelf, bottles of varied height and
    spacing; a crowd at different depths, overlapping: a keeper behind the
    bar, a drinker standing in profile with a tankard raised, a laugher
    with his head thrown back, a hooded back leaning in, a hat tipped, and
    a near head and shoulders at a table by the door. The clock is drawn
    after this, unchanged."""
    leaf = leaf_mask()
    yy, xx = np.mgrid[0:H, 0:W]
    rs = np.random.RandomState(4)

    def fill(m, name):
        a[m & leaf] = rgba(name)

    fill(leaf, "H3")
    # Ceiling and beam; the ceiling carries H1 runs (rafters' shadow).
    fill(yy < BEAM_Y, "H2")
    fill((yy >= BEAM_Y) & (yy < BEAM_Y + 4), "H1")
    clear = np.zeros((H, W), bool)
    clear[CLOCK_CLEAR[1]:CLOCK_CLEAR[3], CLOCK_CLEAR[0]:CLOCK_CLEAR[2]] = True
    # Chandelier light: hard-stepped H4 on the wall round the flames, H3
    # on the beam's underside above them only.
    cx, ry, hw = CHANDELIER
    # Round 5 (critic A fix 3): the light spills from the ring of flames
    # in four hard steps widening downward (half widths 10, 16, 22, 26),
    # then pulls in again in steps below the ring, deepest under the
    # middle, so there is no straight bottom edge (no lampshade).
    for y in range(BEAM_Y + 4, 112):
        if y < 76:
            half = 10
        elif y < 83:
            half = 16
        elif y < 90:
            half = 22
        else:
            half = 26
        for x in range(cx - half, cx + half + 1):
            d = abs(x - cx)
            bottom = 111 if d <= 6 else 107 if d <= 13 else 103 if d <= 20 else 99
            if y <= bottom:
                fill((yy == y) & (xx == x), "H4")
    fill((yy == BEAM_Y + 3) & (abs(xx - cx) <= 16), "H3")
    fill((yy == BEAM_Y + 2) & (abs(xx - cx) <= 9), "H3")
    lit = (yy >= BEAM_Y + 4) & (yy <= 111) & (abs(xx - cx) <= 26)
    # The side wall beyond the corner: H2 high, the hearth's H4 band below,
    # its top edge stepped down away from the fire.
    side = xx > CORNER_X
    fill(side & (yy >= BEAM_Y + 4), "H2")
    for x in range(CORNER_X + 1, LEAF_X1 + 1):
        top = 150 + ((LEAF_X1 - x) // 2) * 6
        fill(side & (xx == x) & (yy >= top), "H4")
    fill((xx == CORNER_X) & (yy >= BEAM_Y + 4), "H1")
    # Wall texture: H2 runs on the H3 back wall, H3 runs in the H4 patches.
    wall = (yy > BEAM_Y + 4) & (yy < BAR_TOP) & (xx < CORNER_X)
    wall_texture(a, leaf & wall, rs, BEAM_Y + 4, BAR_TOP - 2, 280, CORNER_X, "H3", "H2", clear)
    wall_texture(a, leaf & wall & lit, rs, 74, 111, 306, 361, "H4", "H3", clear)
    wall_texture(a, leaf & side, rs, 150, FLOOR_Y, CORNER_X + 1, LEAF_X1 + 1, "H4", "H3", clear)
    wall_texture(a, leaf, rs, CROWN, BEAM_Y - 1, 280, LEAF_X1 + 1, "H2", "H1", clear)
    # Floor: H2 boards converging on the bar (vanishing near x 342), H1
    # seams, the hearth's H4 band stepped in from the right, an H4 sheen
    # on the board tops nearest the door.
    fill(yy >= FLOOR_Y, "H2")
    vx, vy = 342, 150
    seams = [282 + 13 * k for k in range(-2, 12)]
    for y in range(FLOOR_Y, SILL + 1):
        f = (y - vy) / float(SILL - vy)
        for sx in seams:
            x = int(round(vx + (sx - vx) * f))
            fill((yy == y) & (xx == x), "H1")
    # Round 5 (critic A fix 2): the hearth's light on the floor in three
    # hard steps (H5 at the fire's foot, then H4, then H3), the seams one
    # step darker than the band they cross.
    for y in range(FLOOR_Y, SILL + 1):
        d = (y - FLOOR_Y) // 4
        for x in np.nonzero(leaf[y])[0]:
            if x >= 398 - 2 * d and y < FLOOR_Y + 14:
                band = ("H5", "H4")
            elif x >= 388 - 3 * d:
                band = ("H4", "H3")
            elif x >= 377 - 4 * d:
                band = ("H3", "H2")
            else:
                continue
            c = tuple(a[y, x, :3])
            if c == RGB["H2"]:
                a[y, x] = rgba(band[0])
            elif c == RGB["H1"]:
                a[y, x] = rgba(band[1])
    for y0_, x0_, ln in ((264, 300, 7), (266, 318, 9), (268, 289, 6), (268, 333, 8), (270, 350, 6),
                         (271, 306, 10), (272, 324, 5), (273, 340, 9), (262, 337, 4), (274, 293, 6)):
        for x in range(x0_, x0_ + ln):
            if leaf[y0_, x] and tuple(a[y0_, x, :3]) == RGB["H2"]:
                a[y0_, x] = rgba("H4")
                if tuple(a[y0_ + 1, x, :3]) == RGB["H2"]:
                    a[y0_ + 1, x] = rgba("H3")
    # Back-bar shelves, the right-hand top one sagging by 1 px mid-run;
    # bottles of varied height and spacing, glint on the hearth side.
    for sy in SHELVES:
        for x0_, x1_ in SHELF_RUNS:
            for x in range(x0_, x1_ + 1):
                sag = 1 if (sy == SHELVES[0] and x0_ == 366 and 372 <= x <= 384) else 0
                fill((yy >= sy + sag) & (yy < sy + 2 + sag) & (xx == x), "H2")
    bottles = {SHELVES[0]: ((290, 5), (294, 7), (301, 5), (305, 4), (313, 6), (322, 5), (326, 6),
                            (368, 6), (375, 4), (381, 7), (386, 5)),
               SHELVES[1]: ((292, 6), (298, 4), (309, 7), (316, 5), (329, 5), (369, 5), (373, 7),
                            (384, 4))}
    for sy, xs in bottles.items():
        for bx, h in xs:
            base = sy + (1 if (sy == SHELVES[0] and 372 <= bx + 1 <= 384) else 0)
            fill((yy >= base - h) & (yy < base) & (xx >= bx) & (xx < bx + 3), "H1")
            fill((yy >= base - h - 2) & (yy < base - h) & (xx == bx + 1), "H1")
            fill((yy >= base - h + 1) & (yy < base - h + 3) & (xx == bx + 2), "H5")
    # The bar: H4 top, H1 lip, an H2 front with H1 panel seams and broken
    # H3 runs (grain) on it, ending in an H1 end post before the hearth.
    bar = (xx >= 282) & (xx <= BAR_X1)
    fill(bar & (yy > BAR_TOP) & (yy < FLOOR_Y), "H2")
    wall_texture(a, leaf & bar & (yy > BAR_TOP + 2) & (yy < FLOOR_Y - 1), rs, BAR_TOP + 1, FLOOR_Y - 2,
                 282, BAR_X1, "H2", "H3", clear)
    fill(bar & (yy == BAR_TOP), "H4")
    fill(bar & (yy == BAR_TOP + 1), "H1")
    for px in (291, 312, 331, 352, 373):
        fill((yy > BAR_TOP + 4) & (yy < FLOOR_Y - 2) & (xx >= px) & (xx < px + 2), "H1")
    fill((xx >= BAR_X1 - 1) & (xx <= BAR_X1) & (yy >= BAR_TOP) & (yy < FLOOR_Y), "H1")
    # Round 5 (critic A fix 2): the hearth is a wide arched fire mouth cut
    # into the side wall: an N2 voussoir line round an H1 throat, three H5
    # tongues with H6 cores, an H5 ember bed, an H1 mantel over it.
    stamp(a, leaf, CORNER_X + 2, 209, [
        "KKKKKKKKKKKK",
        "KKKKKKKKKKKK",
        "............",
        "...NNNNNN...",
        ".NNKKKKKKNN.",
        "NKKKKK5KKKKN",
        "NKKKK565KKKN",
        "NK5KK565K5KN",
        "NK5K5665K5KN",
        "NK565665565N",
        "NK566665565N",
        "NK566666566N",
        "NK566666666N",
        "NK566666666N",
        "NK5555555555",
        "NNNNNNNNNNNN",
    ], {"K": "H1", "5": "H5", "6": "H6", "N": "N2"})
    # The crowd, back to front.
    stamp(a, leaf, 309, 164, KEEPER, FIG_KEY)
    figure_body(a, leaf, 309, 178, [(0, 15)] * (BAR_TOP - 178), far=3)
    draw_back(a, leaf, 381, 174, 2)
    stamp(a, leaf, 331, 168, LAUGHER, FIG_KEY)
    figure_body(a, leaf, 331, 182, [(1, 15)] * (BAR_TOP + 16 - 182), far=4)
    fill((yy >= BAR_TOP + 16) & (yy <= BAR_TOP + 17) & (xx >= 332) & (xx <= 348), "H1")
    for lx in (334, 345):
        fill((yy > BAR_TOP + 17) & (yy <= 244) & (xx >= lx) & (xx < lx + 2), "H1")
    fill((yy == BAR_TOP + 30) & (xx >= 334) & (xx <= 346), "H1")
    # Round 5 (critic A fix 1): his near hand raised to his chest, a fist
    # breaking his outline with an H4 rim on top.
    fill((yy >= 184) & (yy <= 187) & (xx >= 327) & (xx <= 332), "H1")
    fill((yy == 183) & (xx >= 328) & (xx <= 331), "H4")
    fill((yy >= 188) & (yy <= 189) & (xx >= 329) & (xx <= 332), "H1")
    draw_back(a, leaf, 362, 182, 1, lean=-3)
    stamp(a, leaf, 283, 152, DRINKER, FIG_KEY)
    torso = [(0, 17)] * 10 + [(1, 17)] * 12 + [(2, 17)] * 12
    figure_body(a, leaf, 283, 172, torso, far=2)
    legs_y = 166 + len(torso)
    for i in range(0, 249 - legs_y):
        y = legs_y + i
        fwd = i // 10
        for x0_, x1_ in ((286, 292), (295 + fwd, 300 + fwd)):
            fill((yy == y) & (xx >= x0_) & (xx <= x1_), "H1")
        if y >= FLOOR_Y:
            fill((yy == y) & (xx == 300 + fwd), "H4")
    f_end = (250 - legs_y) // 10
    fill((yy >= 249) & (yy <= 251) & (xx >= 285) & (xx <= 295), "H1")
    fill((yy >= 249) & (yy <= 251) & (xx >= 295 + f_end) & (xx <= 305 + f_end), "H1")
    # The near table by the door: a head and shoulders, larger and lower,
    # cut by the sill, and the table's lit edge.
    stamp(a, leaf, 352, 236, NEAR, FIG_KEY)
    # Round 5 (critic A fix 3): the chandelier is a ring seen from below
    # its rim: an Ink hoop (back arc above, front arc below) on two chains,
    # with seven small flames standing round it, the back ones shorter.
    rx, rtop = 15, ry - 1
    for t in range(ry - 1 - BEAM_Y - 4):
        y = BEAM_Y + 4 + t
        for x in (cx - rx + 2 + t * 2 // (ry - BEAM_Y), cx + rx - 2 - t * 2 // (ry - BEAM_Y)):
            a[y, x] = rgba("N1")
    hoop = {}
    for x in range(cx - rx, cx + rx + 1):
        d = abs(x - cx)
        back = rtop - (1 if d < 11 else 0)
        front = rtop + (2 if d < 8 else 1 if d < 13 else 0)
        a[back, x] = rgba("N1")
        a[front, x] = rgba("N1")
        hoop[x] = (back, front)
    for fx, tall in ((cx - 9, 1), (cx, 1), (cx + 9, 1), (cx - 14, 2), (cx - 5, 2), (cx + 5, 2), (cx + 14, 2)):
        base = hoop[fx][0] if tall == 1 else hoop[fx][1]
        base = min(base, (hoop[fx + 1][0] if tall == 1 else hoop[fx + 1][1]))
        a[base - tall:base, fx:fx + 2] = rgba("H6")
        a[base - tall - 1, fx:fx + 2] = rgba("H5")
    draw_swung_leaf(a, leaf)


def draw_swung_leaf(a, leaf):
    """The door swung in against the hinge side, seen edge on and
    foreshortened: Dark oak planks with Bark seams, the two strap hinges as
    Char bars, the grille as a dark square, and the free edge lit H4 by the
    room. Its top follows the arch."""
    yy, xx = np.mgrid[0:H, 0:W]
    m = leaf & (xx >= SWING_X0) & (xx <= SWING_X1) & (yy <= SILL)
    # Drop the top one row per 3 px toward the free edge (it swings away).
    tops = {}
    for x in range(SWING_X0, SWING_X1 + 1):
        col = np.nonzero(leaf[:, x])[0]
        tops[x] = col.min() + 2 + (x - SWING_X0) // 3
        m[:tops[x], x] = False
    a[m] = rgba("W2")
    for sx in (269, 273, 276):
        a[m & (xx == sx)] = rgba("W1")
    for hr in HINGE_ROWS:
        a[m & (yy >= hr - 1) & (yy <= hr + 1)] = rgba("N2")
    a[m & (yy >= 96) & (yy <= 104) & (xx >= 270) & (xx <= 274)] = rgba("N1")
    a[m & (xx == SWING_X0)] = rgba("N1")
    a[m & (xx == SWING_X1)] = rgba("H4")
    a[m & (xx == SWING_X1 - 1) & (yy > tops[SWING_X1 - 1] + 1)] = rgba("W3")
    for x in range(SWING_X0, SWING_X1 + 1):
        a[tops[x], x] = rgba("N1")
    a[SILL, SWING_X0:SWING_X1 + 1] = rgba("N1")


def flood(a, closed, patch):
    """Critic B door-open fix 1: the light floods over the step and the
    first cobble rows. Each pixel keeps its place in the closed frame's
    value order but moves onto the H ramp, one band brighter on the step
    and the near rows than further out, so the cobbles keep their shapes."""
    yy, xx = np.mgrid[0:H, 0:W]
    steps = (("H1", 0.06), ("H2", 0.16), ("H3", 0.30), ("H4", 0.48))
    def tone(rgb, lift):
        v = lum(rgb) + lift
        for name, t in steps:
            if v < t:
                return name
        return "H5"
    # Step top: H4 under the doorway, H5 on its lip, cracks H2/H3.
    for y in range(SILL + 3, SILL + 12):
        for x in range(LEAF_X0 - 14, LEAF_X1 + 16):
            inside = LEAF_X0 - 2 <= x <= LEAF_X1 + 2
            lift = 0.20 if inside else 0.10 - 0.008 * min(abs(x - LEAF_X0), abs(x - LEAF_X1))
            a[y, x] = rgba(tone(closed[y, x, :3], lift))
    for x in range(LEAF_X0 - 2, LEAF_X1 + 3):
        if tuple(a[SILL + 11, x, :3]) != RGB["H2"]:
            a[SILL + 11, x] = rgba("H5")
    # Step front and the first two cobble rows: a widening trapezoid.
    for y in range(SILL + 12, SILL + 62):
        d = y - (SILL + 12)
        x0 = LEAF_X0 - 4 - d // 2
        x1 = LEAF_X1 + 4 + d // 2
        for x in range(x0 - 10, x1 + 11):
            edge = min(x - x0, x1 - x)
            base = 0.13 if d < 14 else 0.09 - 0.003 * (d - 14)
            lift = base if edge >= 0 else base + 0.012 * edge
            if lift <= 0.02 or not patch[y, x]:
                continue
            a[y, x] = rgba(tone(closed[y, x, :3], lift))


def plant_light(a):
    """Critic B door-open fix 3: a 1 px H4 edge on the leaves and pot of
    each plant where they face the door."""
    green = is_col(a, ["L1", "L2", "L3"])
    pot = is_col(a, ["W2", "W3", "W4", "N4", "N5"])
    for (x0, y0, x1, y1), step in ((PLANT_R, -1), (PLANT_L, 1)):
        box = bandq.box(H, W, x0, y0, x1, y1)
        m = (green | pot) & box
        toward = np.roll(m, -step, axis=1)   # the neighbour on the door side
        lit = m & ~toward
        lit &= (np.arange(W)[None, :] < 470) if step < 0 else (np.arange(W)[None, :] > 210)
        a[lit] = rgba("H4")


def build_open(closed):
    patch = doorway_patch()
    a = closed.copy()
    draw_interior(a)
    leaf = leaf_mask()
    yy = np.mgrid[0:H, 0:W][0]
    # Inner jamb faces: H4 on the edge of the opening, an H3 band of 2 px
    # beyond it where the frame turns into the reveal.
    edge = dilate(leaf, 1) & ~leaf & (yy < SILL)
    band = dilate(leaf, 3) & ~dilate(leaf, 1) & (yy < SILL)
    a[band] = rgba("H3")
    a[edge] = rgba("H4")
    flood(a, closed, patch)
    plant_light(a)
    drawn = ~patch | leaf | edge | band
    clock(a, drawn, *CLOCK_AT)
    a = sweep(a, passes=3, keep=drawn)
    a[~patch] = closed[~patch]
    a = sweep(a, passes=4, keep=~patch)
    from pal import isolated
    for _ in range(4):
        iso = isolated(a)
        if not iso.any():
            break
        patch = patch | dilate(iso, 1)
        a = sweep(a, passes=2, keep=~patch)
    PATCH_USED[0] = patch
    return a


PATCH_USED = [None]


CLOCK_AT = (350, 128)


def main():
    os.makedirs(OUT, exist_ok=True)
    closed = build_closed()
    Image.fromarray(closed, "RGBA").save(os.path.join(OUT, "bg_prologue-door_640x360.png"))
    opened = build_open(closed)
    Image.fromarray(opened, "RGBA").save(os.path.join(OUT, "bg_prologue-door-open_640x360.png"))
    diff = np.any(closed != opened, -1)
    print("door-open differs from door in %d px, all inside the doorway patch: %s"
          % (int(diff.sum()), bool((diff & ~PATCH_USED[0]).sum() == 0)))


if __name__ == "__main__":
    main()
