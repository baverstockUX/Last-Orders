"""The Treasure alcove behind the chest, per act (640 x 140, drawn centred in
the 610 px view), and its "hoard light" layer: the niche wall lit warm by
the open chest, shown by the view as the lid opens.

Act 1: cellar brick, cool mauve shadows, mould at the foot and on the arch,
two candle sconces (warm pools). Act 2: cistern stone in cold teal light
from a grate, water stains and a wet floor. Act 3: vault stone in velvet
shadow, gilded sconces and a velvet swag across the niche.
"""
from __future__ import annotations

import math
import random

import numpy as np

import walls
from px import Canvas, INK, ACTS

W, H = 640, 140
FLOOR = 112
CX = 320
NICHE = (220, 420)          # niche x range (inside)
SPRING = 58                 # where the niche head starts
RISE = 36                   # height of the elliptical head
RING = 9
SCONCES = (150, 490)        # sconce x (acts 1 and 3)
SCONCE_Y = 50               # candle flame foot y
#: Where the chest's mouth is when the view centres it (light source).
MOUTH = (CX, FLOOR - 50)

KIND = {1: "cellar", 2: "cistern", 3: "vault"}


def _niche_mask(c: Canvas) -> np.ndarray:
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    x0, x1 = NICHE
    cx = (x0 + x1 + 1) / 2.0
    rx = (x1 - x0 + 1) / 2.0
    jamb = (xx >= x0) & (xx <= x1) & (yy >= SPRING) & (yy < FLOOR)
    head = (((xx + 0.5 - cx) / rx) ** 2 + ((yy + 0.5 - SPRING) / RISE) ** 2 <= 1.0) & (yy < SPRING)
    return jamb | head


def _ring_mask(c: Canvas) -> tuple[np.ndarray, np.ndarray]:
    """The arch ring (head) and the jambs beside the niche."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    x0, x1 = NICHE
    cx = (x0 + x1 + 1) / 2.0
    rx = (x1 - x0 + 1) / 2.0
    inner = ((xx + 0.5 - cx) / rx) ** 2 + ((yy + 0.5 - SPRING) / RISE) ** 2
    outer = ((xx + 0.5 - cx) / (rx + RING)) ** 2 + ((yy + 0.5 - SPRING) / (RISE + RING)) ** 2
    head = (inner > 1.0) & (outer <= 1.0) & (yy < SPRING)
    jamb = (((xx >= x0 - RING) & (xx < x0)) | ((xx > x1) & (xx <= x1 + RING))) & (yy >= SPRING) & (yy < FLOOR)
    return head, jamb


def _pool(x: float, y: float, cx: float, cy: float, r: float, amp: float, squash: float = 1.0) -> float:
    d = math.hypot(x - cx, (y - cy) / squash)
    return amp * max(0.0, 1.0 - d / r) ** 1.3


def light(act: int, hoard: bool):
    """Light level for the wall at (x, y): a dark base that falls off to the
    frame edges, the act's own light, and the hoard's glow when open."""
    def f(x: float, y: float) -> float:
        edge = min(x, W - x) / 160.0
        lv = (1.5 if act == 2 else 1.7) + 0.6 * min(1.0, edge)
        if act in (1, 3):
            for sx in SCONCES:
                lv += _pool(x, y, sx, SCONCE_Y - 2, 44, 2.6, 1.3)
        else:
            # A cold shaft from a grate in the vault above the niche.
            lv += _pool(x, y, CX, -14, 120, 1.3, 1.5)
        if hoard:
            lv += _pool(x, y, MOUTH[0], MOUTH[1], 150, 4.8, 0.8)
        return lv
    return f


def _inside_light(act: int, hoard: bool):
    base = light(act, hoard)
    def f(x: float, y: float) -> float:
        return base(x, y) - 0.6
    return f


def scene(act: int, hoard: bool = False) -> Canvas:
    rng = random.Random(act * 17 + (5 if hoard else 0))
    c = Canvas(W, H, "n1")
    kind = KIND[act]
    stone = ACTS[act]["stone"]
    acc = ACTS[act]["ramp"]
    everywhere = np.ones((H, W), dtype=bool)
    niche = _niche_mask(c)
    head, jamb = _ring_mask(c)
    wall = everywhere & ~niche & ~head & ~jamb
    wall[FLOOR:, :] = False
    niche[FLOOR:, :] = False
    alt = None
    if act == 2 and hoard:
        alt = ("cistern_warm", lambda x, y: _pool(x, y, MOUTH[0], MOUTH[1], 150, 4.8, 0.8) > 1.2)
    walls.bricks(c, wall, kind, light(act, hoard), bw=22, bh=7, seed=act * 3 + 1, alt=alt)
    walls.bricks(c, niche, kind, _inside_light(act, hoard), bw=16, bh=6, seed=act * 3 + 2, jitter=0.25, alt=alt)
    # Arch ring: wedge stones, top-lit, lit warm on the inner edge by the hoard.
    lv = light(act, hoard)
    tones = [stone[1], stone[2], stone[3], stone[4]]
    yy, xx = np.mgrid[0:H, 0:W]
    x0, x1 = NICHE
    cx = (x0 + x1 + 1) / 2.0
    rx = (x1 - x0 + 1) / 2.0
    ang = np.arctan2(-(yy + 0.5 - SPRING) / (RISE + RING / 2), (xx + 0.5 - cx) / (rx + RING / 2))
    n = 15
    seg = np.floor(ang / math.pi * n).astype(np.int32)
    outer_d = ((xx + 0.5 - cx) / (rx + RING)) ** 2 + ((yy + 0.5 - SPRING) / (RISE + RING)) ** 2
    for s in range(n):
        m = head & (seg == s)
        if not m.any():
            continue
        ys, xs = np.nonzero(m)
        l = lv(float(xs.mean()), float(ys.mean()))
        t = 1 + (1 if l > 2.6 else 0) + (1 if rng.random() < 0.25 else 0)
        t = min(t, 2)
        code = tones[t]
        if hoard and l > 4.2:
            code = "w2" if kind != "cistern" else "w1"
        c.mask_fill(m, code)
        # Top-lit outer lip on the upper wedges.
        mid = (s + 0.5) / n * math.pi
        if math.sin(mid) > 0.35:
            c.mask_fill(m & (outer_d > 0.94), tones[min(3, t + 1)] if not (hoard and l > 4.2) else "w3")
    # Joints between wedges.
    frac = ang / math.pi * n
    joint = head & (np.abs(frac - np.round(frac)) < 0.07 * (1 + 0 * yy))
    c.mask_fill(joint, stone[0])
    # Inner shadow line under the ring (the niche is recessed).
    inner_d = ((xx + 0.5 - cx) / rx) ** 2 + ((yy + 0.5 - SPRING) / RISE) ** 2
    c.mask_fill(niche & (inner_d > 0.86) & (yy < SPRING + 2), stone[0])
    # Jamb blocks.
    for side in (0, 1):
        y = SPRING
        k = side
        while y < FLOOR:
            hgt = 9 if k % 2 == 0 else 7
            wide = RING if k % 2 == 0 else RING - 3
            if side == 0:
                bx0 = x0 - wide
            else:
                bx0 = x1 + 1
            l = lv(bx0 + wide / 2, y + hgt / 2)
            t = 1 + (1 if l > 2.6 else 0)
            code = tones[t]
            hi = tones[t + 1]
            if hoard and l > 4.2:
                code, hi = "w2", "w3"
            c.rect(bx0, y, wide, hgt - 1, code)
            c.hline(bx0, bx0 + wide - 2, y, hi)
            c.hline(bx0, bx0 + wide - 1, y + hgt - 1, stone[0])
            if side == 0:
                c.vline(x0 - 1, y, y + hgt - 1, stone[0])
            else:
                c.vline(x1 + 1, y, y + hgt - 1, stone[0])
            y += hgt
            k += 1
    # Floor: flagstones with the act's lit lip.
    ramp = [acc + str(k) for k in range(1, 7)]
    lip = [stone[4], stone[3]]
    ftones = [stone[0], stone[1], stone[2], stone[3], stone[4]]
    def floor_light(x: float, y: float) -> float:
        l = lv(x, FLOOR - 4) - 2.0
        return max(-1.0, min(1.2, l * 0.5))
    walls.flagstones(c, FLOOR, H, ftones, lip, floor_light, seed=act)
    if hoard:
        _floor_glow(c, act)
    _plinth(c, act, hoard)
    if act == 1:
        _mould(c, rng, wall | head | jamb)
    elif act == 2:
        _water(c, rng, wall | niche)
    else:
        _swag(c)
    if act in (1, 3):
        for sx in SCONCES:
            _sconce(c, sx, act)
    else:
        _grate(c)
    c.despeckle(protect=(INK, "n7", "n8", "f5", "f6"), passes=2)
    return c


def _floor_glow(c: Canvas, act: int) -> None:
    """The hoard's light on the floor in front of the dais: a flattened warm
    pool in two whole steps (no blending)."""
    stone = ACTS[act]["stone"]
    near = {stone[0]: "w1", stone[1]: "w2", stone[2]: "w3", stone[3]: "w4", stone[4]: "w5"}
    far = {stone[0]: "n1", stone[1]: "w1", stone[2]: "w2", stone[3]: "w3", stone[4]: "w4"}
    src = c.copy()
    for y in range(FLOOR, H):
        for x in range(CX - 130, CX + 131):
            d = math.hypot((x - CX) / 128.0, (y - FLOOR + 2) / 30.0)
            cur = src.get(x, y)
            if d < 0.55 and cur in near:
                c.px(x, y, near[cur])
            elif d < 1.0 and cur in far:
                c.px(x, y, far[cur])


def _plinth(c: Canvas, act: int, hoard: bool) -> None:
    """A low stone dais under the chest: lit top, blocks in front, Ink round."""
    stone = ACTS[act]["stone"]
    x0, x1 = CX - 74, CX + 74
    top = FLOOR - 7
    p = Canvas(c.w, c.h)
    p.rect(x0, top, x1 - x0 + 1, 2, stone[4] if not hoard else "w4")
    p.rect(x0, top + 2, x1 - x0 + 1, 1, stone[3] if not hoard else "w3")
    p.rect(x0, top + 3, x1 - x0 + 1, FLOOR - top - 3, stone[2])
    for bx in range(x0 + 22, x1, 34):
        p.vline(bx, top + 3, FLOOR - 1, stone[1])
    p.hline(x0, x1, FLOOR - 1, stone[1])
    p.outline(INK)
    c.blit(p, 0, 0)


def _mould(c: Canvas, rng: random.Random, region: np.ndarray) -> None:
    """Cellar Mould: patches on the low courses and drips from the arch."""
    for _ in range(26):
        x = rng.randint(4, W - 12)
        y = rng.choice([rng.randint(FLOOR - 16, FLOOR - 3), rng.randint(SPRING - RISE - RING, SPRING - RISE + 4)])
        w = rng.randint(3, 7)
        for k in range(w):
            for j in range(2):
                xx, yy = x + k, y + j
                if 0 <= xx < W and 0 <= yy < H and region[yy, xx] and c.get(xx, yy) not in ("n1",):
                    c.px(xx, yy, "M3" if j == 0 else "M2")
        if rng.random() < 0.5:
            c.px(x + 1, y - 1, "M4")
            c.px(x + 2, y - 1, "M4")
    # Drips from the ring.
    for x in (238, 252, 391, 405):
        top = int(SPRING - math.sqrt(max(0.0, 1 - ((x + 0.5 - 320.5) / 100.5) ** 2)) * RISE) - 2
        for y in range(top, top + 7):
            c.px(x, y, "M2" if y < top + 5 else "M3")
            c.px(x + 1, y, "M2" if y < top + 3 else c.get(x + 1, y))


def _water(c: Canvas, rng: random.Random, region: np.ndarray) -> None:
    """Drowned Teal: water stains running down from the courses, a wet floor
    sheen and a puddle line."""
    for x in range(8, W - 8, 37):
        x += rng.randint(-6, 6)
        top = rng.randint(4, 40)
        ln = rng.randint(18, 50)
        for y in range(top, min(FLOOR, top + ln)):
            if region[y, x]:
                c.px(x, y, "T2")
                if y < top + ln // 2:
                    c.px(x + 1, y, "T2")
        c.px(x, top, "T4")
        c.px(x + 1, top, "T4")
    for x in range(0, W):
        if (x // 9) % 3 != 1:
            c.px(x, FLOOR + 2, "T3" if (x // 5) % 2 else c.get(x, FLOOR + 2))
    for x in range(CX - 120, CX + 120, 13):
        c.px(x, FLOOR + 9, "T5")
        c.px(x + 1, FLOOR + 9, "T5")
        c.px(x + 2, FLOOR + 9, "T4")


def _swag(c: Canvas) -> None:
    """Velvet: a swag of velvet across the niche head, Gold cord and tassels."""
    x0, x1 = NICHE
    for x in range(x0 - RING, x1 + RING + 1):
        u = (x - (x0 + x1) / 2.0) / ((x1 - x0) / 2.0 + RING)
        top = int(SPRING - RISE - RING + 1 + (1 - u * u) ** 0.5 * 0)
        sag = int(10 * (1 - abs(math.sin(u * math.pi * 1.5))) + 3)
        ytop = int(SPRING - math.sqrt(max(0.0, 1 - u * u)) * (RISE + RING)) + 2
        for y in range(ytop, ytop + sag + 4):
            k = y - ytop
            col = "V3" if k < 2 else ("V2" if k < sag else "V1")
            if k == 0:
                col = "V4"
            c.px(x, y, col)
        c.px(x, ytop + sag + 4, INK)
    # Gold cord where the swags meet, with tassels.
    for tx in (x0 - 2, (x0 + x1) // 2, x1 + 2):
        u = (tx - (x0 + x1) / 2.0) / ((x1 - x0) / 2.0 + RING)
        ytop = int(SPRING - math.sqrt(max(0.0, 1 - u * u)) * (RISE + RING)) + 2
        c.stamp(tx - 3, ytop - 1, ["..kk..", ".kyfk.", ".kffk.", "..kk..", ".kffk.", "kyffdk", "kfdfdk", "kfdfdk", ".kkkk."],
                {"k": INK, "f": "f5", "y": "f6", "d": "f4"})


def _sconce(c: Canvas, x: int, act: int) -> None:
    """A wall sconce with a candle (the flame is a separate strip)."""
    metal = {"m": "n4", "l": "n5", "h": "n6"} if act == 1 else {"m": "w4", "l": "f5", "h": "f6"}
    rows = [
        "...ccc...",
        "...cbc...",
        "...cbc...",
        "...cbc...",
        "..kcbck..",
        "kllllllhk",
        ".kmmmmmk.",
        "..kmmmk..",
        "...kmk...",
        "...kmk...",
        "..kmmmk..",
        "..kmlmk..",
        "..kkkkk..",
    ]
    key = {"k": INK, "c": "n7", "b": "n8", "m": metal["m"], "l": metal["l"], "h": metal["h"]}
    p = Canvas(9, len(rows))
    p.stamp(0, 0, rows, key)
    # Candle: Bone body, Candle lit side, Ink round.
    p.outline(INK)
    c.blit(p, x - 4, SCONCE_Y)


def _grate(c: Canvas) -> None:
    """Act 2: an iron grate in the vault above, letting a cold shaft in."""
    for x in range(CX - 30, CX + 31):
        c.px(x, 0, "c4")
        c.px(x, 1, "c3")
    for x in range(CX - 30, CX + 31, 6):
        c.vline(x, 0, 2, INK)


def candle_frames() -> list[Canvas]:
    """A candle flame, 5 x 8, 6 frames at 100 ms (art bible 6, torch timing):
    Flame edge, Gold body, Spark core, no outline (emissive)."""
    shapes = [
        ["..f..", "..f..", ".fgf.", ".fgf.", ".gyg.", ".gyg.", "..g..", "....."],
        [".....", "..f..", "..ff.", ".fgf.", ".gyg.", ".gyg.", "..g..", "....."],
        ["...f.", "..ff.", "..gf.", ".fgf.", ".gyg.", ".gyg.", "..g..", "....."],
        [".....", "..f..", ".fgf.", ".fgf.", ".gyg.", ".gyg.", "..g..", "....."],
        [".f...", ".ff..", ".fg..", ".fgf.", ".gyg.", ".gyg.", "..g..", "....."],
        [".....", "..f..", ".ff..", ".fgf.", ".gyg.", ".gyg.", "..g..", "....."],
    ]
    out = []
    for s in shapes:
        cv = Canvas(5, 8)
        cv.stamp(0, 0, s, {"f": "f4", "g": "f5", "y": "f6"})
        out.append(cv)
    return out


def hoard_layer(act: int) -> Canvas:
    """The pixels that change when the hoard lights the niche (the rest
    transparent), so the view can lay it over the dark alcove."""
    dark = scene(act, False)
    lit = scene(act, True)
    out = Canvas(W, H)
    diff = dark.a != lit.a
    out.a[diff] = lit.a[diff]
    return out
