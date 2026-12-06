"""The Newcomer's map figure: the approved gameplay sprite brought to the
map's scale on whole pixels (art bible 8.1: no non-integer scaling, no mixed
pixel sizes), instead of the 48 px sprite scaled by 2/3 at run time.

Each output pixel covers 1.5 x 1.5 source pixels; it takes the colour with
the largest covered area (Ink and the Straw rim weigh a little more, so the
outline and the rim light survive), and is opaque when at least half of its
area is. A last pass closes the Ink outline where the reduction opened it.
Library only; gen_map_art.py writes the strips.
"""
from __future__ import annotations

import os

from PIL import Image

import pix

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "sprites", "newcomer")
#: Source cell and its feet anchor (assets/art/sprites/newcomer/sprite.json).
SRC_CELL = (128, 80)
SRC_ANCHOR = (64, 79)
#: Map figure cell and its feet anchor (bottom centre).
CELL = (32, 36)
ANCHOR = (16, 35)
SCALE = 1.5
#: Animation name: (source strip, source frames used). The idle holds one
#: frame: at map scale the source's scarf flutter turns to shimmer, and the
#: swinging lantern (map_view.gd) keeps the figure alive.
ANIMS = {
    "idle": ("char_newcomer_idle_strip06.png", [0]),
    "run": ("char_newcomer_run_strip08.png", [0, 1, 2, 3, 4, 5, 6, 7]),
    "fall": ("char_newcomer_fall_strip02.png", [0, 1]),
}

INK = pix.hexrgb(pix.MASTER["k"])
STRAW = pix.hexrgb(pix.MASTER["s"])


def _reduce(frame: Image.Image) -> Image.Image:
    src = frame.load()
    sw, sh = frame.size
    out = Image.new("RGBA", CELL, (0, 0, 0, 0))
    dst = out.load()
    for Y in range(CELL[1]):
        for X in range(CELL[0]):
            x0 = SRC_ANCHOR[0] + 0.5 + (X - ANCHOR[0]) * SCALE
            y0 = SRC_ANCHOR[1] + 1.0 - (CELL[1] - Y) * SCALE
            x1, y1 = x0 + SCALE, y0 + SCALE
            weights: dict[tuple[int, int, int, int], float] = {}
            opaque = 0.0
            for j in range(int(y0), int(y1) + 1):
                for i in range(int(x0), int(x1) + 1):
                    if not (0 <= i < sw and 0 <= j < sh):
                        continue
                    a = max(0.0, min(x1, i + 1) - max(x0, i)) * max(0.0, min(y1, j + 1) - max(y0, j))
                    if a <= 0.0:
                        continue
                    p = src[i, j]
                    if p[3] == 0:
                        continue
                    opaque += a
                    w = a * (1.35 if p == INK else (1.2 if p == STRAW else 1.0))
                    weights[p] = weights.get(p, 0.0) + w
            if opaque >= SCALE * SCALE * 0.45 and weights:
                dst[X, Y] = max(weights.items(), key=lambda kv: kv[1])[0]
    # Close the outline: an opaque pixel on the silhouette's edge that is a
    # mid or dark tone becomes Ink (light tones there stay: the rim light).
    edge = []
    for Y in range(CELL[1]):
        for X in range(CELL[0]):
            p = dst[X, Y]
            if p[3] == 0 or p == INK:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = X + dx, Y + dy
                if not (0 <= xx < CELL[0] and 0 <= yy < CELL[1]) or dst[xx, yy][3] == 0:
                    lum = 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]
                    if lum < 120:
                        edge.append((X, Y))
                    break
    for X, Y in edge:
        dst[X, Y] = INK
    # No stray pixels: drop opaque pixels with no opaque neighbour.
    for Y in range(CELL[1]):
        for X in range(CELL[0]):
            if dst[X, Y][3] == 0:
                continue
            if not any(0 <= X + dx < CELL[0] and 0 <= Y + dy < CELL[1] and dst[X + dx, Y + dy][3]
                       for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy):
                dst[X, Y] = (0, 0, 0, 0)
    return out


def strip(anim: str) -> Image.Image:
    """The map strip of [anim]: frames side by side, CELL each."""
    name, frames = ANIMS[anim]
    im = Image.open(os.path.join(SRC, name)).convert("RGBA")
    out = Image.new("RGBA", (CELL[0] * len(frames), CELL[1]), (0, 0, 0, 0))
    for k, i in enumerate(frames):
        f = im.crop((i * SRC_CELL[0], 0, (i + 1) * SRC_CELL[0], SRC_CELL[1]))
        out.alpha_composite(_reduce(f), (k * CELL[0], 0))
    return out
