"""The results backdrop: the end of the night at a tavern table (640 x 360).

Seen from above, as the ledger page that lies on it: oak planks with grain
and knots, a candle in a brass dish on the left throwing a warm pool over
the page's edge, a pewter tankard with its wet ring on the right, the
cellar key, a few coins and a bone d20. The page (Screens lane) covers the
middle (x 150 to 490, y 12 to 314); the props sit in the margins.
The candle flame is a separate strip (6 frames at 100 ms, art bible 6).
"""
from __future__ import annotations

import math
import random

import numpy as np

from px import Canvas, INK

W, H = 640, 360
CANDLE = (72, 118)          # foot of the flame (top of the wick)
PAGE = (150, 12, 490, 314)

#: Table tones by light, dark to light (warm shadows: art bible 4.4 tavern).
TONES = ["n1", "H1", "w1", "w2", "w3", "w4", "w5"]


#: The candle's pool: radii of the lit steps round the dish (each step one
#: tone up), with a 3 px 2 x 2 checker at each edge.
POOL = (64, 112, 168)
POOL_C = (CANDLE[0] + 2, CANDLE[1] + 34)


def _light(x: float, y: float) -> float:
    d = math.hypot(x - POOL_C[0], (y - POOL_C[1]) * 1.15)
    lv = 2.0
    for r in POOL:
        if d < r - 1.5:
            lv += 1.0
        elif d < r + 1.5:
            lv += 0.5
    return lv


def table() -> Canvas:
    rng = random.Random(33)
    c = Canvas(W, H, "n1")
    plank_h = 44
    y0 = -10
    p = 0
    while y0 < H:
        # Each plank its own tone offset and grain.
        off = rng.choice([-1.0, 0.0, 0.0, 0.0])
        for y in range(max(0, y0 + 2), min(H, y0 + plank_h)):
            for x in range(W):
                lv = _light(x, y)
                if lv < 2.4:
                    lv += off * 0.5
                # A 2 x 2 checker only in the narrow band between steps.
                frac = lv - math.floor(lv)
                t = int(math.floor(lv))
                if frac > 0.25 and (x + y) % 2 == 0:
                    t += 1
                t = max(1, min(len(TONES) - 1, t))
                c.px(x, y, TONES[t])
        # Plank seam: Ink, with the plank edge below catching the light.
        c.rect(0, max(0, y0), W, 2, "n1")
        # Grain: long runs one step darker, and the odd knot.
        for g in range(7):
            gy = y0 + 5 + g * 6 + rng.randint(-1, 1)
            x = rng.randint(-40, 0)
            while x < W:
                ln = rng.randint(30, 110)
                for xx in range(max(0, x), min(W, x + ln)):
                    if 0 <= gy < H:
                        cur = c.get(xx, gy)
                        if cur in TONES and TONES.index(cur) > 1:
                            c.px(xx, gy, TONES[TONES.index(cur) - 1])
                x += ln + rng.randint(20, 60)
        for _ in range(2):
            kx, ky = rng.randint(20, W - 20), y0 + rng.randint(12, plank_h - 12)
            for (dx, dy) in [(-2, 0), (-1, 0), (0, 0), (1, 0), (2, 0), (-1, -1), (0, -1), (1, -1), (-1, 1), (0, 1), (1, 1)]:
                cur = c.get(kx + dx, ky + dy)
                if cur in TONES and TONES.index(cur) > 1:
                    c.px(kx + dx, ky + dy, TONES[TONES.index(cur) - 1])
            c.px(kx, ky, "n1")
            c.px(kx + 1, ky, "n1")
        # Nail pairs at the plank ends (2 px heads, Pewter).
        for nx in (8, W - 10):
            for ny in (y0 + 12, y0 + plank_h - 12):
                if 0 <= ny < H:
                    c.px(nx, ny, "n5")
                    c.px(nx + 1, ny, "n5")
        y0 += plank_h
        p += 1
    return c


def _outlined(rows: list[str], key: dict[str, str]) -> Canvas:
    w = max(len(r) for r in rows)
    s = Canvas(w + 2, len(rows) + 2)
    s.stamp(1, 1, rows, key)
    s.outline(INK)
    return s


def _candle(c: Canvas) -> None:
    """A tallow candle in a brass dish with a ring handle, wax run down and
    pooled in the dish. Top-lit: the candle's left face a step lighter."""
    x, y = CANDLE
    dish = Canvas(52, 22)
    dish.ellipse(25.5, 12, 23, 8, "w4")
    dish.ellipse(25.5, 11, 21, 6.4, "f5")
    dish.ellipse(25.5, 11.6, 17, 4.8, "w4")
    dish.ellipse(25.5, 11.8, 14, 3.6, "n7")
    dish.rect(9, 6, 10, 1, "f6")
    dish.rect(33, 6, 6, 1, "f6")
    # Ring handle on the right.
    dish.ellipse(47, 11, 5, 4.4, "f5")
    dish.ellipse(47, 11, 2.6, 2.2, ".")
    dish.hline(44, 49, 7, "f6")
    dish.outline(INK)
    c.blit(dish, x - 26, y + 28)
    body = Canvas(16, 38)
    body.rect(1, 4, 14, 32, "n7")
    body.rect(11, 4, 4, 32, "n6")
    body.rect(1, 4, 3, 32, "n8")
    body.ellipse(8, 4, 7, 2.6, "n8")
    body.ellipse(8, 4.4, 4.6, 1.6, "n7")
    for (dx, ln) in ((4, 12), (9, 7), (12, 17)):
        body.vline(dx, 5, 5 + ln, "n8")
        body.vline(dx + 1, 5, 5 + ln - 3, "n8")
    body.px(8, 1, "n2")
    body.px(8, 2, "n2")
    body.px(8, 3, "n2")
    body.outline(INK)
    c.blit(body, x - 8, y - 1)


def _tankard(c: Canvas, x: int, y: int) -> None:
    """A pewter tankard seen from above at an angle: foam on top, handle."""
    t0 = _tankard_small()
    big = Canvas(t0.w * 1, t0.h)
    big.a = t0.a
    c.blit(big, x, y)


def _tankard_small() -> Canvas:
    t = Canvas(40, 40)
    # Wet ring on the table beside it (drawn by the caller).
    t.rect(4, 12, 24, 22, "n5")
    t.rect(4, 12, 4, 22, "n6")
    t.rect(22, 12, 6, 22, "n4")
    t.ellipse(16, 34, 12, 3.5, "n4")
    t.rect(4, 18, 24, 2, "n4")
    t.rect(4, 28, 24, 2, "n4")
    t.hline(5, 26, 18, "n6")
    t.hline(5, 26, 28, "n6")
    # Rim and foam.
    t.ellipse(16, 12, 12, 5, "n6")
    t.ellipse(16, 12, 10.5, 3.8, "w3")
    t.ellipse(15, 11.4, 9, 3.0, "n7")
    t.ellipse(14, 11, 5, 1.6, "n8")
    # Handle.
    t.rect(28, 15, 7, 3, "n5")
    t.rect(32, 15, 3, 14, "n5")
    t.rect(28, 26, 7, 3, "n4")
    t.vline(34, 16, 27, "n4")
    t.outline(INK)
    return t


def _ring_stain(c: Canvas, cx: int, cy: int) -> None:
    for a in range(0, 360, 4):
        if 200 < a < 250:
            continue
        x = int(round(cx + math.cos(math.radians(a)) * 13))
        y = int(round(cy + math.sin(math.radians(a)) * 5))
        cur = c.get(x, y)
        if cur in TONES and TONES.index(cur) > 1:
            c.px(x, y, TONES[TONES.index(cur) - 1])
            c.px(x + 1, y, TONES[TONES.index(cur) - 1])


def _key(c: Canvas, x: int, y: int) -> None:
    rows = [
        "..kkkkk.........................",
        ".kbbbbak........................",
        "kbak.kbak.......................",
        "kbk...kakkkkkkkkkkkkkkkkkkkkkk..",
        "kbk...kabbbbbbbbbbbbbbbbbbbbbbk.",
        "kak...kaaaaaaaaaaaaaaaaaaaaaaak.",
        "kaak.kaakkkkkkkkkkkkkkkkkkakaak.",
        ".kaaaaak................kbkkbak.",
        "..kkkkk.................kakkaak.",
        "........................kaaakk..",
        ".........................kkk....",
    ]
    k = Canvas(32, 11)
    k.stamp(0, 0, rows, {"k": INK, "a": "n5", "b": "n6"})
    c.blit(k, x, y)


def _coin(c: Canvas, x: int, y: int) -> None:
    s = _outlined(["..fff..", ".fyyyf.", "fyyfffg", "gffffgg", ".ggggg."], {"f": "f5", "y": "f6", "g": "f4"})
    c.blit(s, x, y)


def _d20(c: Canvas, x: int, y: int) -> None:
    """A bone d20 at rest, face up: hexagon silhouette, central triangle and
    six facets in three Bone tones (art bible 7)."""
    rows = [
        ".....bb.....",
        "...bbwwbb...",
        ".bbwwwwwwbb.",
        "bbwwwwwwwwbb",
        "bwwwwwwwwwwb",
        "bwbbbbbbbbwb",
        "bwbwwwwwwbwb",
        "bbbwwwwwwbbb",
        "bbbbwwwwbbbb",
        "pbbbbwwbbbbp",
        ".ppbbbbbbpp.",
        "...ppbbpp...",
        ".....pp.....",
    ]
    d = _outlined(rows, {"b": "n7", "w": "n8", "p": "n6"})
    c.blit(d, x, y)


def scene() -> Canvas:
    c = table()
    _ring_stain(c, 566, 150)
    _tankard(c, 540, 96)
    _candle(c)
    _key(c, 520, 236)
    # Screens round 3: no prop where the page's cards leave a narrow gap
    # (a coin at (30, 318) under the ledger, two at (594, 214) between the
    # killer card and Mara's note, a d20 at (560, 296) beside the buttons):
    # seen through a gap alone, each read as a stray badge.
    for (cx_, cy_) in ((28, 196), (40, 203), (112, 206)):
        _coin(c, cx_, cy_)
    _d20(c, 56, 252)
    c.despeckle(protect=(INK, "n8", "f6", "n5", "n2"), passes=1)
    return c


def flame_frames() -> list[Canvas]:
    """The candle flame, 7 x 12, 6 frames at 100 ms: Flame edge, Gold body,
    Spark core, no outline (emissive)."""
    shapes = [
        ["...f...", "...f...", "..fgf..", "..fgf..", ".fgyf..", ".fgygf.", ".fgygf.", ".fgygf.", "..gyg..", "..gyg..", "...g...", "......."],
        ["...f...", "..ff...", "..fgf..", "..fgf..", ".fgyf..", ".fgygf.", ".fgygf.", ".fgygf.", "..gyg..", "..gyg..", "...g...", "......."],
        ["....f..", "...ff..", "..fgf..", "..fgf..", ".fgygf.", ".fgygf.", ".fgygf.", ".fgygf.", "..gyg..", "..gyg..", "...g...", "......."],
        [".......", "...f...", "..fgf..", "..fgf..", ".fgyf..", ".fgygf.", ".fgygf.", ".fgygf.", "..gyg..", "..gyg..", "...g...", "......."],
        ["..f....", "..ff...", "..fgf..", "..fgf..", ".fgyf..", ".fgygf.", ".fgygf.", ".fgygf.", "..gyg..", "..gyg..", "...g...", "......."],
        ["...f...", "...ff..", "..fgf..", "..fgf..", "..fyf..", ".fgygf.", ".fgygf.", ".fgygf.", "..gyg..", "..gyg..", "...g...", "......."],
    ]
    out = []
    for s in shapes:
        cv = Canvas(7, 12)
        cv.stamp(0, 0, s, {"f": "f4", "g": "f5", "y": "f6"})
        out.append(cv)
    return out


def glow_layer() -> Canvas:
    """The candle's brighter breath: table pixels one step up near the
    candle, shown by the view when the flame swells (runtime light)."""
    base = table()
    out = Canvas(W, H)
    rng = None
    for y in range(H):
        for x in range(0, 300):
            d = math.hypot((x - CANDLE[0]) * 0.9, (y - CANDLE[1] - 40) * 1.1)
            if d < 150:
                cur = base.get(x, y)
                if cur in TONES and 1 <= TONES.index(cur) < len(TONES) - 1:
                    if d < 120:
                        out.px(x, y, TONES[TONES.index(cur) + 1])
    return out
