"""Brick walls, arches and flagstone floors for the interlude scenes.

Bricks are whole shapes: every brick takes one face tone from a light field
sampled at its centre (plus a little per-brick variation), a lit top row from
the step above, and sits in mortar two steps down. Light pools therefore step
brick by brick, the way a painter would light a wall, never as a disc.
"""
from __future__ import annotations

import math
import random

import numpy as np

from px import Canvas

#: Face tones by light level, dark to light, per wall kind. The top row of
#: a brick takes the next level's face; mortar is the "mortar" code.
KINDS = {
    # Act 1 and 3 cellar stone, cool mauve shadows; levels 4 up are warm light.
    "cellar": {"levels": ["n1", "n2", "n3", "n4", "w2", "w3", "w4", "w5"], "mortar": ["n1", "n1", "n2", "n2", "w1", "w1", "w2", "w3"]},
    # Act 2 cistern stone: cold key and cold shadows.
    "cistern": {"levels": ["c1", "c1", "c2", "c2", "c3", "c4", "c5", "c6"], "mortar": ["n1", "n1", "c1", "c1", "c1", "c2", "c3", "c4"]},
    # Cistern stone where the hoard's warm light falls (loot is warm in Act 2).
    "cistern_warm": {"levels": ["c1", "c1", "c2", "c2", "w2", "w3", "w4", "w5"], "mortar": ["n1", "n1", "c1", "c1", "w1", "w1", "w2", "w3"]},
    # Act 3: stone in cold velvet shadow, gold where lit.
    "vault": {"levels": ["n1", "V1", "V2", "n3", "w2", "w3", "w4", "w5"], "mortar": ["n1", "n1", "V1", "V1", "w1", "w1", "w2", "w3"]},
    # The Hearth: brick lit by the fire, warm shadows.
    "hearth": {"levels": ["n1", "H1", "w1", "H2", "w2", "w3", "H3", "w4"], "mortar": ["n1", "n1", "H1", "w1", "H1", "w1", "w2", "w2"]},
    # The tavern's oak and stone (results table uses its own planks).
    "warm": {"levels": ["n1", "n2", "w1", "w2", "w3", "w4", "w5", "w6"], "mortar": ["n1", "n1", "n1", "w1", "w1", "w2", "w2", "w3"]},
}


def bricks(c: Canvas, region: np.ndarray, kind: str, light, bw: int = 20, bh: int = 7, seed: int = 1,
           jitter: float = 0.35, x_off: int = 0, y_off: int = 0, chips: float = 0.25, top_row: bool = True,
           alt: tuple | None = None) -> np.ndarray:
    """Paints a running-bond brick wall into [region] (bool mask).
    [light](x, y) -> float level (0 to len(levels)-1). Returns a per-pixel
    brick id map (-1 for mortar) for later passes."""
    rng = random.Random(seed)
    k = KINDS[kind]
    levels, mortar = k["levels"], k["mortar"]
    top = len(levels) - 1
    ids = np.full((c.h, c.w), -1, dtype=np.int32)
    pitch_x, pitch_y = bw + 1, bh + 1
    bid = 0
    rows = range(-1, c.h // pitch_y + 2)
    for r in rows:
        y0 = r * pitch_y + y_off
        shift = (pitch_x // 2) * (r % 2)
        # Vary brick lengths a little along the course.
        x = -pitch_x + shift + x_off
        while x < c.w + pitch_x:
            ln = bw + rng.choice([-3, -1, 0, 0, 1, 2])
            cx, cy = x + ln / 2.0, y0 + bh / 2.0
            lv = light(cx, cy) + rng.uniform(-jitter, jitter)
            t = int(max(0, min(top, math.floor(lv))))
            lv_tab, mo_tab = levels, mortar
            if alt is not None and alt[1](cx, cy):
                lv_tab, mo_tab = KINDS[alt[0]]["levels"], KINDS[alt[0]]["mortar"]
            face, hi = lv_tab[t], lv_tab[min(top, t + 1)]
            mo = mo_tab[t]
            for yy in range(y0, y0 + pitch_y):
                if yy < 0 or yy >= c.h:
                    continue
                for xx in range(x, x + ln + 1):
                    if xx < 0 or xx >= c.w or not region[yy, xx]:
                        continue
                    if yy == y0 + bh or xx == x + ln:
                        c.px(xx, yy, mo)
                        continue
                    ids[yy, xx] = bid
                    col = face
                    if top_row and yy == y0 and xx < x + ln - 1 and t >= 1:
                        col = hi
                    c.px(xx, yy, col)
            # Chipped corners and cracks: a 2 px notch of mortar tone.
            if rng.random() < chips:
                corner = rng.choice([(x, y0 + bh - 1), (x + ln - 2, y0 + bh - 1), (x, y0)])
                for dx in range(2):
                    xx, yy = corner[0] + dx, corner[1]
                    if 0 <= xx < c.w and 0 <= yy < c.h and region[yy, xx]:
                        c.px(xx, yy, mo)
                        ids[yy, xx] = -1
            bid += 1
            x += ln + 1
    return ids


def arch_mask(w: int, h: int, x0: int, x1: int, spring: int, bottom: int) -> np.ndarray:
    """Inside of a round arch: straight jambs from [bottom] up to [spring],
    a semicircle above."""
    yy, xx = np.mgrid[0:h, 0:w]
    cx = (x0 + x1) / 2.0
    r = (x1 - x0) / 2.0
    jamb = (xx >= x0) & (xx <= x1) & (yy >= spring) & (yy <= bottom)
    head = ((xx + 0.5 - cx - 0.5) ** 2 + (yy + 0.5 - spring) ** 2 <= r * r) & (yy < spring)
    return jamb | head


def voussoirs(c: Canvas, x0: int, x1: int, spring: int, bottom: int, ring: int, tones: list[str],
              mortar: str, n: int = 13, seed: int = 3) -> np.ndarray:
    """A ring of wedge stones round an arch, [ring] px thick, top-lit: each
    stone's face from [tones] (dark, mid, light, highlight) by how much it
    faces up. Jamb stones run down to [bottom]. Returns the ring mask."""
    rng = random.Random(seed)
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    cx = (x0 + x1) / 2.0 + 0.5
    r_in = (x1 - x0) / 2.0 + 0.5
    r_out = r_in + ring
    fx = xx + 0.5 - cx
    fy = yy + 0.5 - spring
    d = np.sqrt(fx * fx + fy * fy)
    head = (d >= r_in) & (d < r_out) & (yy < spring)
    ang = np.arctan2(-fy, fx)  # 0 right, pi/2 top, pi left
    seg = np.floor(ang / math.pi * n).astype(np.int32)
    out = np.zeros((c.h, c.w), dtype=bool)
    for s in range(n):
        m = head & (seg == s)
        mid = (s + 0.5) / n * math.pi
        up = math.sin(mid)  # 1 at the crown
        t = 1 + (1 if up > 0.55 else 0) + (rng.random() < 0.3)
        t = min(t, len(tones) - 2)
        c.mask_fill(m, tones[t])
        # Lit outer edge on the upper stones.
        edge = m & (d >= r_out - 1.2) & (up > 0.3)
        c.mask_fill(edge, tones[t + 1])
        out |= m
    # Joints between wedges.
    joint = head & (np.abs((ang / math.pi * n) - np.round(ang / math.pi * n)) * (d * math.pi / n) < 0.6)
    c.mask_fill(joint, mortar)
    # Jamb blocks, alternating long and short.
    for side, (ja, jb) in enumerate(((x0 - ring, x0 - 1), (x1 + 1, x1 + ring))):
        y = spring
        k = side
        while y <= bottom:
            hgt = 9 if k % 2 == 0 else 7
            wide = ring if k % 2 == 0 else ring - 2
            if side == 0:
                bx0, bx1 = jb - wide + 1, jb
            else:
                bx0, bx1 = ja, ja + wide - 1
            t = 1 + (rng.random() < 0.35)
            c.rect(bx0, y, bx1 - bx0 + 1, hgt, tones[t])
            c.hline(bx0, bx1 - 1, y, tones[t + 1])
            c.hline(bx0, bx1, y + hgt - 1, mortar)
            out[max(0, y):min(c.h, y + hgt), max(0, bx0):min(c.w, bx1 + 1)] = True
            y += hgt
            k += 1
    return out


def flagstones(c: Canvas, y0: int, y1: int, tones: list[str], lip: list[str], light=None, seed: int = 5) -> None:
    """A stone floor seen from the front: a 2 px lit lip on top ([lip] two
    codes, lighter first), then courses of flags whose top faces darken
    away from the wall; seams in [tones][0]. [light](x, y) adds levels."""
    rng = random.Random(seed)
    c.hline(0, c.w - 1, y0, lip[0])
    c.hline(0, c.w - 1, y0 + 1, lip[1])
    y = y0 + 2
    course = 0
    heights = [5, 7, 9, 12, 14]
    while y < y1:
        hgt = heights[min(course, len(heights) - 1)]
        x = -rng.randint(0, 30)
        while x < c.w:
            ln = rng.randint(34, 58) + course * 6
            base = max(1, 3 - course // 2)
            for xx in range(max(0, x), min(c.w, x + ln)):
                lv = base + (light(xx + 0.5, y + hgt / 2.0) if light else 0.0)
                t = int(max(1, min(len(tones) - 1, round(lv))))
                for yy in range(y, min(y1, y + hgt)):
                    c.px(xx, yy, tones[t])
                # Lit front edge of the flag's top.
                if y < y1:
                    c.px(xx, y, tones[min(len(tones) - 1, t + 1)] if t >= 2 else tones[t])
            # Seam on the right and at the bottom.
            c.vline(min(c.w - 1, x + ln - 1), y, min(y1 - 1, y + hgt - 1), tones[0])
            x += ln
        c.hline(0, c.w - 1, min(y1 - 1, y + hgt - 1), tones[0])
        y += hgt
        course += 1
