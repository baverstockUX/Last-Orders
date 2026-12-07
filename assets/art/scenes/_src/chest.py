"""The Treasure chest: a barrel-lidded oak chest bound in iron with a brass
hasp, rendered on the pixel grid from a simple 2.5D model so the five lid
frames (shut, cracked, half, high, thrown back) share one geometry.

Model: x runs left to right on screen; y is height, z depth into the scene.
Screen height h = y + K * z (the camera looks down a little, so top faces
show). The lid is a profile in (z, y) extruded along x, turned about the
back hinge. Every surface is shaded from its normal against the key light
(art bible 4.6: from the top, slightly towards the camera): 3 tones plus a
highlight per material, darkest tone for interior lines, Ink outside.
"""
from __future__ import annotations

import math
import random

import numpy as np

from px import Canvas, IDX, INK

W, H = 128, 104
BASE = 102          # screen row of h = 0 (the floor contact row is BASE + 1, the Ink outline)
K = 0.25            # depth to screen height
D = 34              # box depth
BODY_H = 40
BX0, BX1 = 14, 113  # body x range
LX0, LX1 = 12, 115  # lid x range (overhangs 2 px)
LIP = 6             # lid lip height
DOME = 13           # dome rise above the lip
BANDS = ((27, 33), (94, 100))
HASP = (58, 69)
TONGUE = (60, 67)

LIGHT = np.array([-0.4, 1.0]) / math.hypot(0.4, 1.0)   # (z, y) towards the light
EYE = np.array([-1.0, K]) / math.hypot(1.0, K)          # (z, y) towards the eye

WOOD = ["w1", "w2", "w3", "w4", "w5"]
IRON = ["n3", "n4", "n5", "n6", "n7"]
BRASS = ["w2", "w4", "f5", "f6", "n8"]
COIN = ["f3", "f4", "f5", "f6"]


def _level(i: float) -> int:
    """Key light to a 0..4 tone index (4 is the highlight)."""
    if i > 0.985:
        return 4
    if i > 0.8:
        return 3
    if i > 0.3:
        return 2
    if i > -0.2:
        return 1
    return 0


class Frame:
    def __init__(self) -> None:
        self.c = Canvas(W, H)
        self.z = np.full((H, W), np.inf)
        self.mat = np.zeros((H, W), dtype=np.int8)     # 1 body, 2 lid out, 3 lid in, 4 iron, 5 brass, 6 inside, 7 coins
        self.plank = np.full((H, W), -1, dtype=np.int32)

    def put(self, x: int, row: int, z: float, code: str, mat: int, plank: int = -1) -> None:
        if 0 <= x < W and 0 <= row < H and z <= self.z[row, x]:
            self.z[row, x] = z
            self.c.a[row, x] = IDX[code]
            self.mat[row, x] = mat
            self.plank[row, x] = plank


def _row(h: float) -> int:
    return BASE - int(math.floor(h))


def _lid_profile(steps: int = 400):
    """Outer profile of the shut lid from the front foot round to the back
    foot: (z, y, nz, ny, s, part). y is above the body top (0)."""
    pts = []
    s = 0.0
    # Front lip, facing the camera.
    for k in range(steps // 8):
        y = LIP * k / (steps // 8)
        pts.append((-1.0, y, -1.0, 0.0, s, "lip"))
        s += LIP / (steps // 8)
    # Dome: an elliptical arc from the front to the back.
    n = steps
    prev = None
    for k in range(n + 1):
        phi = math.pi * (1 - k / n)
        z = D / 2 + (D / 2 + 1) * math.cos(phi)
        y = LIP + DOME * math.sin(phi)
        nz = math.cos(phi) / (D / 2 + 1)
        ny = math.sin(phi) / DOME
        ln = math.hypot(nz, ny)
        if prev is not None:
            s += math.hypot(z - prev[0], y - prev[1])
        pts.append((z, y, nz / ln, ny / ln, s, "dome"))
        prev = (z, y)
    return pts


def _rot(z: float, y: float, th: float) -> tuple[float, float]:
    """Turns a lid point (y above the floor) about the back hinge (z = D,
    y = BODY_H) by [th]; the front edge rises and swings back."""
    dz, dy = z - D, y - BODY_H
    return D + dz * math.cos(th) + dy * math.sin(th), BODY_H - dz * math.sin(th) + dy * math.cos(th)


def _rotn(nz: float, ny: float, th: float) -> tuple[float, float]:
    return nz * math.cos(th) + ny * math.sin(th), -nz * math.sin(th) + ny * math.cos(th)


def _grain(seed: int) -> dict[tuple[int, int], bool]:
    """Wood grain flecks keyed by (plank, x): short runs one tone down."""
    rng = random.Random(seed)
    out: dict[tuple[int, int], bool] = {}
    for p in range(-2, 12):
        x = LX0 + rng.randint(0, 8)
        while x < LX1:
            if rng.random() < 0.55:
                ln = rng.randint(3, 9)
                for k in range(ln):
                    out[(p, x + k)] = True
                x += ln + rng.randint(4, 12)
            else:
                x += rng.randint(5, 14)
    return out


GRAIN = _grain(7)


def _runs(seed: int) -> dict[tuple[int, int], bool]:
    """Highlight runs keyed by (plank, x): a few 5 to 12 px glints along a
    plank's lit crest, never a full-width stripe."""
    rng = random.Random(seed)
    out: dict[tuple[int, int], bool] = {}
    for p in range(-2, 12):
        x = LX0 + 6 + rng.randint(0, 10)
        while x < LX1 - 8:
            ln = rng.randint(5, 12)
            for k in range(ln):
                out[(p, x + k)] = True
            x += ln + rng.randint(10, 22)
    return out


HIGHLIGHT = _runs(5)


KNOTS: dict[tuple[int, int], int] = {}
for _kx, _ky in ((44, 9), (83, 21), (54, 33), (106, 10)):
    for _dx in range(-2, 3):
        KNOTS[(_kx + _dx, _ky)] = 1
    for _dx in range(-1, 2):
        KNOTS[(_kx + _dx, _ky + 1)] = 1
        KNOTS[(_kx + _dx, _ky - 1)] = 1
    KNOTS[(_kx, _ky)] = 0
    KNOTS[(_kx + 1, _ky)] = 0

#: Iron corner plates on the body (L shapes), rows from the bottom.
CORNER = [
    "bbbbbbbbi",
    "baaaaaaai",
    "baraaaari",
    "baaaiiiii",
    "baai.....",
    "bara.....",
    "baai.....",
    "baai.....",
    "baai.....",
    "iiii.....",
]


def _body(f: Frame, open_: bool) -> None:
    planks = [(0, 4), (4, 15), (15, 27), (27, BODY_H)]
    for y in range(BODY_H):
        row = _row(y + 0.5)
        pi_ = next(k for k, (a, b) in enumerate(planks) if a <= y < b)
        a, b = planks[pi_]
        for x in range(BX0, BX1 + 1):
            t = 2
            if pi_ == 0:
                t = 1
            if y == b - 1 and pi_ > 0:
                t = 3          # lit top bevel of each plank
            if y == a and pi_ > 0:
                t = 1          # seam at the plank's foot
            if not open_ and y >= BODY_H - 2:
                t = 1          # shadow under the lid's overhang
            if GRAIN.get((pi_ + 20 + (y - a) // 4, x)) and t == 2 and a + 1 < y < b - 2 and (y - a) % 4 == 2:
                t = 1
            if (x, y) in KNOTS:
                t = KNOTS[(x, y)]
            f.put(x, row, 0.0, WOOD[t], 1, pi_)
        # Iron bands on the front.
        for bx0, bx1 in BANDS:
            for x in range(bx0, bx1 + 1):
                t = 2
                if x == bx0:
                    t = 3 if y < BODY_H - 2 or open_ else 2
                if x == bx1:
                    t = 1
                if not open_ and y >= BODY_H - 2:
                    t = 1
                f.put(x, row, -0.2, IRON[t], 4)
    # Rivets on the bands (2 x 2: lit top left, shade bottom right).
    for bx0, bx1 in BANDS:
        cx = (bx0 + bx1) // 2
        for y in (8, 21, 33):
            r = _row(y + 0.5)
            f.put(cx, r - 1, -0.3, IRON[4], 4)
            f.put(cx + 1, r - 1, -0.3, IRON[3], 4)
            f.put(cx, r, -0.3, IRON[3], 4)
            f.put(cx + 1, r, -0.3, IRON[1], 4)
    # Iron corner plates, bottom corners (with a rivet), mirrored on the right.
    ckey = {"i": IRON[1], "b": IRON[3], "a": IRON[2], "r": IRON[4]}
    for j, line in enumerate(CORNER):
        y = 9 - j
        row = _row(y + 0.5)
        for k, ch in enumerate(line):
            if ch == ".":
                continue
            f.put(BX0 + k, row, -0.25, ckey[ch], 4)
            f.put(BX1 - k, row, -0.25, ckey[ch], 4)
    # The iron staple the hasp drops over.
    r0 = _row(BODY_H - 4)
    for dy in range(3):
        f.put(62, r0 + dy, -0.4, IRON[3], 4)
        f.put(65, r0 + dy, -0.4, IRON[1], 4)
    f.put(63, r0, -0.4, IRON[4], 4)
    f.put(64, r0, -0.4, IRON[3], 4)


def _mouth(f: Frame, loot: bool) -> None:
    """The open box seen from above the front rim: inner back wall, rims."""
    # Inner back wall (in the box's own shadow).
    for y10 in range(0, BODY_H * 4):
        y = y10 / 4.0
        row = _row(y + K * (D - 2))
        for x in range(BX0 + 2, BX1 - 1):
            f.put(x, row, D - 2, "w1" if y > BODY_H - 3 else "n2", 6)
    # Rims: front, back, sides (top faces, lit).
    for zq in range(0, D * 4 + 1):
        z = zq / 4.0
        row = _row(BODY_H + K * z)
        for x in (BX0, BX0 + 1, BX1 - 1, BX1):
            f.put(x, row, z, WOOD[3] if x in (BX0 + 1, BX1 - 1) else WOOD[2], 1)
    for z in (0.0, 0.5, 1.0, 1.5):
        row = _row(BODY_H + K * z)
        for x in range(BX0, BX1 + 1):
            f.put(x, row, z, WOOD[3], 1)
    for z in (D - 2, D - 1.5, D - 1, D - 0.5, D):
        row = _row(BODY_H + K * z)
        for x in range(BX0, BX1 + 1):
            f.put(x, row, z, WOOD[3], 1)
    if loot:
        _coins(f)


def _heap_y(x: float, z: float) -> float:
    """Height of the hoard's surface: a mound, highest just behind centre."""
    u = (x - 64) / 50.0
    v = (z - D * 0.55) / (D * 0.62)
    return BODY_H - 4 + 13.0 * max(0.0, 1.0 - u * u) * max(0.0, 1.0 - v * v) ** 0.7


def _coins(f: Frame) -> None:
    """The hoard: a top-lit mound of gold (F3 to F6) that peeks over the back
    rim, textured with staggered coins, a cut gem and a goblet."""
    # The mound as slices from back to front: each slice's top row is its
    # lit surface, the rows under it its darker front face.
    for zq in range(int((D - 2) * 2), 3, -1):
        z = zq / 2.0
        for x in range(BX0 + 2, BX1 - 1):
            y = _heap_y(x, z)
            gy = (_heap_y(x, z - 1.0) - _heap_y(x, z + 1.0)) / 2.0   # slope towards the eye
            gx = (_heap_y(x + 1, z) - _heap_y(x - 1, z)) / 2.0
            n = np.array([-gy * 0.0 + 0.0, 1.0])
            lit = 1.0 - 0.9 * max(0.0, gy) - 0.25 * abs(gx)
            top = _row(y + K * z)
            bot = _row(BODY_H - 6 + K * z)
            for r in range(top, bot + 1):
                if r == top:
                    t = 3 if y > BODY_H + 4 and lit > 0.85 else (2 if lit > 0.5 else 1)
                elif r <= top + 1:
                    t = 2 if y > BODY_H + 1 else 1
                else:
                    t = 1 if r <= top + 3 else 0
                if x <= BX0 + 4 or x >= BX1 - 4:
                    t = max(0, t - 1)
                f.put(x, r, z, COIN[t], 7)
    # Coins: staggered ovals on the surface, lit by height.
    rng = random.Random(11)
    oval = [".bbb.", "baaab", "caaac", ".ccc."]
    for k, zq in enumerate(range(int(D - 4), 2, -3)):
        z = float(zq)
        x = BX0 + 5 + (k % 2) * 3
        while x < BX1 - 5:
            y = _heap_y(x, z)
            if y > BODY_H - 2:
                r0 = _row(y + K * z) - 1
                hi = y > BODY_H + 5
                key = {"a": COIN[2], "b": COIN[3] if hi else COIN[2], "c": COIN[1] if hi else COIN[0]}
                if rng.random() < 0.2:
                    key = {"a": COIN[1], "b": COIN[2], "c": COIN[0]}
                for j, line in enumerate(oval):
                    for q, ch in enumerate(line):
                        if ch != ".":
                            f.put(x + q - 2, r0 + j, z - 0.3, key[ch], 7)
            x += 5 + rng.randint(0, 1)
    # A cut gem (Frost and Ice facets, Slate rim) and a goblet standing in the heap.
    gem = ["..kk..", ".kfgk.", "kfggfk", "kefffk", ".keek.", "..kk.."]
    gkey = {"k": "c2", "f": "c5", "g": "c6", "e": "c4"}
    gx, gz = 42, 12.0
    row = _row(_heap_y(gx, gz) + K * gz) - 4
    for j, line in enumerate(gem):
        for q, ch in enumerate(line):
            if ch != ".":
                f.put(gx + q, row + j, 0.5, gkey[ch], 7)
    cup = ["ayyyyya", "abbbbbc", ".cbbbc.", "..cbc..", "...c...", "..cbc..", ".ccccc."]
    ckey = {"a": "f4", "y": "f6", "b": "f5", "c": "w4"}
    cx, cz = 76, 20.0
    row = _row(_heap_y(cx + 3, cz) + K * cz) - 6
    for j, line in enumerate(cup):
        for q, ch in enumerate(line):
            if ch != ".":
                f.put(cx + q, row + j, 0.6, ckey[ch], 7)


def _lid(f: Frame, th: float, loot: bool) -> None:
    prof = _lid_profile()
    for (z, y, nz, ny, s, part) in prof:
        zr, yr = _rot(z, y + BODY_H, th)
        nzr, nyr = _rotn(nz, ny, th)
        h = yr - 0 + K * zr
        row = _row(h)
        facing = -nzr * 1.0 + K * nyr
        plank = int(s // 7.0)
        if facing > -0.02:
            lv = _level(nzr * LIGHT[0] + nyr * LIGHT[1])
            for x in range(LX0, LX1 + 1):
                t = lv
                if t == 4 and not HIGHLIGHT.get((plank, x)):
                    t = 3       # highlight only in short broken runs, not a stripe
                if GRAIN.get((plank, x)) and 1 <= t <= 3 and int(s * 2) % 7 == 3:
                    t -= 1
                code, mat = WOOD[t], 2
                for bx0, bx1 in BANDS:
                    if bx0 <= x <= bx1:
                        it = min(4, max(0, lv))
                        if x == bx0:
                            it = min(4, it + 1)
                        if x == bx1:
                            it = max(0, it - 1)
                        code, mat = IRON[it], 4
                if part == "lip" and HASP[0] <= x <= HASP[1]:
                    bt = 2 if 0.8 < s < LIP - 0.6 else 1
                    if s >= LIP - 1.2:
                        bt = 3
                    if x == HASP[0] or x == HASP[1]:
                        bt = 1
                    code, mat = BRASS[bt], 5
                f.put(x, row, zr - 0.05, code, mat, plank)
        # Inner face (the concave underside), seen once the lid turns past upright.
        zi, yi = _rot(D / 2 + (z - D / 2) * 0.9, BODY_H + y * 0.82, th)
        hi = yi + K * zi
        rowi = _row(hi)
        if facing < 0.02:
            # Lit from below by the hoard; dark when the chest is empty.
            near = min(1.0, max(0.0, (s - 8.0) / 34.0))
            t = 0
            if loot:
                t = 3 if near > 0.8 else (2 if near > 0.5 else (1 if near > 0.2 else 0))
            else:
                t = 1 if near > 0.6 else 0
            plank_i = int(s // 7.0)
            for x in range(LX0, LX1 + 1):
                code = WOOD[t] if t > 0 else "n2"
                if x in (LX0, LX0 + 1, LX1 - 1, LX1):
                    code = WOOD[min(3, t + 1)] if x in (LX0, LX1) else WOOD[max(0, t)]
                f.put(x, rowi, zi + 0.4, code, 3, plank_i + 50)
    # The hasp's tongue hangs from the lip over the staple.
    for k in range(0, 40):
        yy = -7.5 + k * 0.2
        zr, yr = _rot(-1.6, BODY_H + yy, th)
        nzr, nyr = _rotn(-1.0, 0.0, th)
        if -nzr + K * nyr <= 0:
            continue
        row = _row(yr + K * zr)
        for x in range(TONGUE[0], TONGUE[1] + 1):
            bt = 2
            if x == TONGUE[0]:
                bt = 3
            if x == TONGUE[1]:
                bt = 1
            if yy < -6.0:
                bt = 1
            code = BRASS[bt]
            if x in (63, 64) and -5.5 < yy < -2.0:
                code = INK      # the slot the staple pokes through
            f.put(x, row, zr - 0.3, code, 5)


def _round_lid_corners(f: Frame) -> None:
    lid = (f.mat == 2) | ((f.mat == 4) & (np.arange(H)[:, None] < _row(BODY_H)))
    rows = np.nonzero(lid.any(axis=1))[0]
    if len(rows) == 0:
        return
    top = rows[0]
    for dr, inset in ((0, 3), (1, 1)):
        r = top + dr
        cols = np.nonzero(lid[r])[0]
        if len(cols) == 0:
            continue
        for x in list(range(cols[0], cols[0] + inset)) + list(range(cols[-1] - inset + 1, cols[-1] + 1)):
            f.c.a[r, x] = 0
            f.mat[r, x] = 0


def _seams(f: Frame) -> None:
    """Selective interior lines: where the plank index changes going down
    a column on the same wooden surface, the lower pixel takes the darkest
    tone of the wood (W1), never Ink."""
    a = f.c.a
    for r in range(1, H):
        for x in range(W):
            m = f.mat[r, x]
            if m not in (2, 3) or f.mat[r - 1, x] != m:
                continue
            if f.plank[r, x] != f.plank[r - 1, x] and f.plank[r, x] >= 0:
                a[r - 1, x] = IDX["w1"] if (m == 2 or a[r - 1, x] != IDX["w1"]) else IDX["n2"]


def frame(th_deg: float, loot: bool = True) -> Canvas:
    f = Frame()
    th = math.radians(th_deg)
    open_ = th_deg > 0.5
    if open_:
        _mouth(f, loot)
    _body(f, open_)
    _lid(f, th, loot)
    if not open_:
        _round_lid_corners(f)
    elif th_deg < 60:
        _round_lid_corners(f)
    _seams(f)
    c = f.c
    c.despeckle(protect=(INK, "n8", "c6", "c5", "f6"), passes=2)
    c.outline(INK)
    return c


ANGLES = [0, 16, 48, 82, 104]


def strip_frames(loot: bool) -> list[Canvas]:
    return [frame(a, loot) for a in ANGLES]


PADLOCK = [
    "...kkkkk....",
    "..kaaaaak...",
    ".kak...kak..",
    ".kpk...kak..",
    ".kpk...kpk..",
    "kkkkkkkkkkk.",
    "kyyssssshhk.",
    "kyssssssshk.",
    "kssskkssshk.",
    "kssskksshhk.",
    "kssshkshhtk.",
    "kshhhkhhttk.",
    ".khhhhhttk..",
    "..kkkkkkk...",
]
PADLOCK_KEY = {"k": INK, "a": "n6", "p": "n5", "y": "n8", "s": "f5", "h": "w4", "t": "w2"}
# The padlock's brass: Gold body, Spark lit top, Tan and Dark oak underneath.
PADLOCK_KEY["s"] = "f5"
PADLOCK_KEY["y"] = "f6"


def padlock() -> Canvas:
    c = Canvas(len(PADLOCK[0]), len(PADLOCK))
    c.stamp(0, 0, PADLOCK, PADLOCK_KEY)
    # A Candle glint on the lit shoulder (2 px, so it is never a stray pixel).
    c.px(2, 6, "n8")
    c.px(3, 6, "n8")
    return c


def glint_frames() -> list[Canvas]:
    """A coin or lock glint: 7 x 7, 4 frames (grow, star, shrink, gone-ish).
    Emissive VFX: Candle core, Spark arms, no outline."""
    shapes = [
        [".......", ".......", "...y...", "..yyy..", "...y...", ".......", "......."],
        [".......", "...y...", "...w...", ".yywyy.", "...y...", "...y...", "......."],
        ["...y...", "...y...", "...w...", "yywwwyy", "...w...", "...y...", "...y..."],
        [".......", ".......", "...y...", "..yyy..", "...y...", ".......", "......."],
    ]
    out = []
    for s in shapes:
        c = Canvas(7, 7)
        c.stamp(0, 0, s, {"y": "f6", "w": "n8"})
        out.append(c)
    return out
