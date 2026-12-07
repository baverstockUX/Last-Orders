#!/usr/bin/env python3
"""flame_wall.py: the painted fire wall for boss floor eruptions (Banked Fire's
bands, the Roulette Floor's red segments), replacing the flat code-drawn
rectangles of AreaAction._eruption.

One looping strip, hazard_flame-wall_strip06.png: 6 cells of 64 x 96 px that
tile sideways. Same rules as the painted combat effects (build_vfx.py): hard
shapes, flat tones (Flame F4 body, Candle F5 inner, Spark F6 core, a few
Ember F3 flecks), no outline, master palette only, alpha 0 or 255, nothing
fades. Tongues are peaked waves that travel sideways and sway with height;
every wave number and speed is a whole number of cycles per tile and per
loop, so the strip tiles in x and loops in time. The game shows the top h
rows of a cell standing on the floor, so the wall rises out of the ground
tips first and sinks back the same way.

    python3 assets/art/_wip/polish_b/bosses/flame_wall.py
Writes assets/art/vfx/hazard_flame-wall_strip06.png, its sidecar
hazard_flame-wall.json and the evidence sheet
production/qa/evidence/polish-b/p6-art/bosses/flame_wall/.
"""
from __future__ import annotations

import json
import math
import os

import numpy as np
from PIL import Image

import bosslib
from bosslib import pix, ROOT

W, H, FRAMES = 64, 96, 6
FRAME_S = 0.07
OUT = os.path.join(ROOT, "assets", "art", "vfx")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "polish-b", "p6-art", "bosses", "flame_wall")
NAME = "hazard_flame-wall_strip%02d.png" % FRAMES


BED = 8                                             # rows of ember bed under the flames
FLAME_H = H - BED
CAP = 20                                            # px of taper at each end of a wall (done by FlameWallFx)
# Tongues: centre x, half width, height, lean (px at the tip), flicker phase,
# inner offset x, has a Spark core. Uneven on purpose: heights 38 to 84 px.
TONGUES = (
    (5, 9, 60, 5, 0.00, 1, True),
    (16, 7, 40, -3, 0.37, -1, False),
    (27, 10, 84, 6, 0.61, -2, True),
    (38, 7, 50, -4, 0.16, 2, False),
    (47, 9, 70, 4, 0.83, 1, True),
    (58, 8, 38, -5, 0.50, -1, False),
)


def wrap(d):
    """Signed distance on the 64 px tile."""
    return (d + W / 2.0) % W - W / 2.0


def tongue(xs, up, cx, hw, ht, lean, t, ph, squeeze=1.0):
    """One flame tongue: a pointed leaf whose spine bends with height and
    whips over the loop. Returns its mask."""
    k = np.clip(up / max(ht, 1.0), 0.0, 1.0)
    spine = cx + lean * k * k * (0.6 + 0.6 * math.sin(2 * math.pi * (t + ph))) + 3.0 * k * np.sin(2 * math.pi * (2 * t + ph * 1.3 + k * 0.5))
    half = hw * squeeze * (1.0 - k) ** 0.6 * (0.7 + 0.5 * np.sin(math.pi * np.minimum(k * 1.6, 1.0)))
    return (np.abs(wrap(xs + 0.5 - spine)) < half) & (up < ht)


def frame(k: int) -> Image.Image:
    t = k / FRAMES
    ys, xs = np.mgrid[0:H, 0:W]
    up = (FLAME_H - 1 - ys).astype(float)           # height above the ember bed
    img = np.full((H, W), "", dtype=object)
    flame = up >= 0
    # low body the tongues grow from: an uneven line, 12 to 20 px
    body = 26.0 + 4.0 * np.sin(2 * math.pi * (2 * (xs + 0.5) / W + t)) + 2.0 * np.sin(2 * math.pi * (5 * (xs + 0.5) / W - 2 * t))
    img[flame & (up < body)] = "F4"
    inner = np.zeros((H, W), bool)
    core = np.zeros((H, W), bool)
    edge = np.zeros((H, W), bool)
    outer_all = np.zeros((H, W), bool)
    for i, (cx, hw, ht, lean, ph, off, hot) in enumerate(TONGUES):
        hh = ht * (1.0 + 0.10 * math.sin(2 * math.pi * (t + ph)) + 0.05 * math.sin(2 * math.pi * (2 * t + ph * 2.3)))
        m = tongue(xs, up, cx, hw, hh, lean, t, ph)
        outer_all |= m
        # the cool side: a 2 px Ember band down the right flank of the upper half
        shifted = tongue(xs + 2, up, cx, hw, hh, lean, t, ph)
        edge |= m & ~shifted & (up > hh * 0.35)
        # inner tongue on its own beat and off centre, so the bands do not echo the outline
        ih = hh * (0.50 + 0.10 * math.sin(2 * math.pi * (t + ph + 0.4)))
        inner |= tongue(xs, up, cx + off, hw * 0.5, ih, lean * 0.4, t, ph + 0.25)
        if hot:
            core |= tongue(xs, up, cx + off - 1, hw * 0.30, hh * 0.22, 0.0, t, ph + 0.5)
    img[flame & outer_all] = "F4"
    img[flame & edge] = "F3"
    img[flame & inner & outer_all] = "F5"
    img[flame & core] = "F6"
    # dark gaps: two Ember pockets low in the body where neighbours part
    for gx, gy, gw, gh, ph in ((21, 24, 2.0, 9.0, 0.2), (53, 20, 1.6, 7.0, 0.7), (33, 30, 1.6, 6.0, 0.45)):
        gyy = gy + 2.0 * math.sin(2 * math.pi * (t + ph))
        g = (np.abs(wrap(xs + 0.5 - gx)) / gw) ** 2 + ((up - gyy) / gh) ** 2 < 1.0
        img[flame & g & (img != "")] = "F3"
    # licks torn off the two tallest tips on alternate beats
    for (cx, hw, ht, lean, ph, off, hot) in (TONGUES[2], TONGUES[4]):
        hh = ht * (1.0 + 0.10 * math.sin(2 * math.pi * (t + ph)))
        if math.sin(2 * math.pi * (t + ph)) > 0.2:
            gap = flame & (up > hh - 15.0) & (up < hh - 11.0) & (np.abs(wrap(xs - cx)) < hw + 8)
            img[gap] = ""
    # sparks: 2 px squares climbing above the tips, one whole climb per loop
    for j, (sx, sy, key) in enumerate(((9, 58, "F5"), (20, 66, "F4"), (34, 50, "F5"), (41, 74, "F6"), (55, 62, "F4"))):
        yy = 46.0 + ((sy - 46.0) + t * 40.0) % 40.0
        xx = (sx + round(2 * math.sin(2 * math.pi * (t + j / 5.0)))) % W
        m = ((xs == xx) | (xs == (xx + 1) % W)) & (up >= yy) & (up < yy + 2)
        img[m & (img == "")] = key
    # no 1 px clusters in the flames: a lone pixel takes its commonest neighbour (or goes)
    out = img.copy()
    for y in range(FLAME_H):
        for x in range(W):
            kx = img[y, x]
            votes = {}
            same = False
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if dx or dy:
                        n = img[y + dy, (x + dx) % W] if 0 <= y + dy < FLAME_H else kx
                        if n == kx:
                            same = True
                        votes[n] = votes.get(n, 0) + 1
            if not same:
                out[y, x] = max(votes, key=votes.get)
    # the ember bed: dark red coals, a broken glowing crust on top; coals pulse over the loop
    by = H - BED
    out[by:, :] = "F2"
    out[by:by + 2, :] = "F3"
    for j, (cx, cw, ph) in enumerate(((3, 5, 0.0), (14, 4, 0.5), (24, 6, 0.3), (36, 4, 0.8), (45, 6, 0.1), (57, 5, 0.6))):
        glow = math.sin(2 * math.pi * (t + ph))
        for x in range(cx, cx + cw):
            out[by, x % W] = "F4"
            if glow > 0.3 and cx + 1 <= x < cx + cw - 1:
                out[by + 1, x % W] = "F4"
        if glow > 0.6:
            out[by, (cx + 1) % W] = "F5"
            out[by, (cx + 2) % W] = "F5"
    # crust dips: 2 px notches of dark coal breaking the top line
    for cx in (10, 20, 32, 42, 53, 62):
        out[by, cx % W] = "F2"
        out[by, (cx + 1) % W] = "F2"
        out[by + 1, cx % W] = "F2"
        out[by + 1, (cx + 1) % W] = "F2"
    # coal lumps: 3 x 2 blocks of darkest red, and a few live ones
    for (cx, cy) in ((2, 3), (9, 5), (17, 4), (26, 3), (31, 6), (39, 4), (48, 5), (55, 3), (60, 6)):
        for dx in range(3):
            for dy in range(2):
                out[by + cy + dy, (cx + dx) % W] = "F1"
    for j, (cx, cy) in enumerate(((6, 4), (22, 6), (35, 3), (44, 3), (52, 6))):
        if (j + k) % 3 != 0:
            out[by + cy, cx % W] = "F3"
            out[by + cy, (cx + 1) % W] = "F3"
    return pix.to_image(out, out != "")


def column_height(x: int, width: int, h: int) -> int:
    """Flame height of the slice starting at x in a wall `width` px wide and
    h px tall: full in the middle, sinking over the last CAP px at each end.
    The same sum as FlameWallFx.column_height."""
    d = min(x + 1.0, width - x - 1.0)
    return int(round(h * math.sqrt(min(1.0, max(0.0, d) / CAP))))


def wall(fr: Image.Image, width: int, h: int) -> Image.Image:
    """A wall as the game draws it (evidence only): tiled, tapered, on its bed."""
    out = Image.new("RGBA", (width, H), (0, 0, 0, 0))
    for x in range(0, width, 2):
        hx = column_height(x, width, h)
        sx = x % W
        if hx > 0:
            out.alpha_composite(fr.crop((sx, 0, sx + 2, hx)), (x, H - BED - hx))
        bed = BED if hx * 2 >= h else BED // 2
        out.alpha_composite(fr.crop((sx, H - bed, sx + 2, H)), (x, H - bed))
    return out


def main() -> None:
    frames = [frame(k) for k in range(FRAMES)]
    os.makedirs(OUT, exist_ok=True)
    pix.strip(frames).save(os.path.join(OUT, NAME))
    with open(os.path.join(OUT, "hazard_flame-wall.json"), "w") as fh:
        json.dump({"file": NAME, "frames": FRAMES, "cell": [W, H], "frame_s": FRAME_S, "loop": True,
                   "bed": BED, "cap": CAP, "slice": 2,
                   "note": "Tiles sideways. Drawn by FlameWallFx: the bottom `bed` rows (the ember bed) lie on the floor surface and the top h rows of the flames stand on them; over the last `cap` px at each end the flames sink in `slice` px columns so the wall tapers."}, fh, indent=2)
        fh.write("\n")
    os.makedirs(EVID, exist_ok=True)
    # evidence: each frame tiled two wide (one Banked Fire band) on the Act 2 room, 4x
    import build
    cells = []
    for fr in frames:
        tile = build.room_tile(2, W * 2 + 16, H + 16)
        tile.alpha_composite(wall(fr, W * 2, FLAME_H), (8, 16))
        cells.append(tile)
    sheet = pix.strip(cells)
    sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST).save(os.path.join(EVID, "sheet_flame_wall_4x.png"))
    pix.strip(frames).save(os.path.join(EVID, "contact_1x.png"))
    big = [c.resize((c.width * 3, c.height * 3), Image.NEAREST).convert("RGB") for c in cells]
    big[0].save(os.path.join(EVID, "flame_wall_3x.gif"), save_all=True, append_images=big[1:], duration=int(FRAME_S * 1000), loop=0)
    a = np.array(pix.strip(frames))
    cols = {tuple(c) for c in a[a[..., 3] == 255][:, :3].tolist()}
    print("built", NAME, "colours", len(cols), "alpha", sorted(set(a[..., 3].ravel().tolist())))


if __name__ == "__main__":
    main()
