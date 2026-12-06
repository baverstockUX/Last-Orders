#!/usr/bin/env python3
"""Tavern cast, lane A: the shared layer kit for hand-built patron sprites
(Mara, Hal, Pip), on Old Tobin's round 4 recipe (assets/art/_wip/lute/tobin4.py).

Every part is a hand-placed palette-letter layer in cell coordinates (cell
96 x 80, anchor (48, 79), feet on row 78 so the outline pass lays the Ink
sole on row 79). A frame is the parts painted back to front with rigid
offsets and pose swaps; then the same passes as Tobin:
fill_holes -> outline (1 px Ink N1) -> pocket_ink (interior Ink becomes the
darkest local fill, bible 8.2) -> merge_orphans (no single-pixel clusters).

Palette letters are shared by all three characters so one census covers the
lane: master palette plus the Hearthlight ramp (bible 4.2) only.
"""
import json
import os

import numpy as np
from PIL import Image

PAL = {
    "K": "0E0A12",  # N1 Ink (outline, pupils)
    "e": "0E0A12",  # N1 Ink kept by every pass (eye pupil)
    "o": "1C1622",  # N2 Soot
    "r": "2E2536",  # N3 Umbra
    "R": "463B4F",  # N4 Dusk
    "q": "6A5E6E",  # N5 Ash
    "g": "988C94",  # N6 Pewter
    "h": "CBBFB8",  # N7 Bone
    "H": "F4EDE1",  # N8 Candle
    "n": "3A1F1A",  # W1 Char
    "w": "5C3324",  # W2 Dark oak
    "a": "85502F",  # W3 Oak
    "A": "B07444",  # W4 Tan
    "B": "D9A066",  # W5 Honey
    "b": "F2CF8C",  # W6 Straw
    "f": "4A1420",  # F1 Wine
    "F": "7A1F2B",  # F2 Blood
    "x": "B3322F",  # F3 Ember red
    "y": "E0602F",  # F4 Flame
    "Y": "F7A13B",  # F5 Gold
    "Z": "FFE27A",  # F6 Spark
    "s": "142033",  # C1 Deep
    "t": "1F3550",  # C2 Slate
    "T": "2F5470",  # C3 Steel
    "u": "4C7F94",  # C4 Damp
    "U": "7FB3B8",  # C5 Frost
    "c": "25381F",  # L1 Moss dark
    "C": "4F6B2E",  # L2 Moss
    "1": "2A140F",  # H1
    "2": "5E2A12",  # H2
    "3": "A84A18",  # H3
    "4": "E07B23",  # H4
    "5": "FFB54D",  # H5 (patron rim)
    "6": "FFE8B0",  # H6
}
CELL = (96, 80)
ANCHOR = (48, 79)
KEEP = ".Ke"      # letters the clean-up passes never touch


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


class Layer:
    """Rows of letters with the top-left at cell (x0, y0); '.' is clear."""

    def __init__(self, x0, y0, rows):
        self.x0, self.y0, self.rows = x0, y0, rows

    def paint(self, g, dx=0, dy=0, clip=None, only=None):
        for j, row in enumerate(self.rows):
            for i, c in enumerate(row):
                if c in ". ":
                    continue
                x, y = self.x0 + i + dx, self.y0 + j + dy
                if clip is not None and not clip(x, y):
                    continue
                if only is not None and g[y, x] not in only:
                    continue
                if 0 <= y < CELL[1] and 0 <= x < CELL[0]:
                    g[y, x] = c

    def flipped(self):
        """Mirror left to right about the layer's own box."""
        w = max(len(r) for r in self.rows)
        return Layer(self.x0, self.y0, [r.ljust(w, ".")[::-1] for r in self.rows])


def L(x0, y0, text):
    """Layer from a block of text whose top-left is cell (x0, y0)."""
    return Layer(x0, y0, text.strip("\n").split("\n"))


def S(segs):
    """Layer from absolute segments: {y: [(x, letters), ...]}."""
    pts = {}
    for y, row in segs.items():
        for x, s_ in row:
            for i, c in enumerate(s_):
                if c != ".":
                    pts[(x + i, y)] = c
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    x0, y0 = min(xs), min(ys)
    rows = ["".join(pts.get((x, y), ".") for x in range(x0, max(xs) + 1))
            for y in range(y0, max(ys) + 1)]
    return Layer(x0, y0, rows)


def blank():
    return np.full((CELL[1], CELL[0]), ".", dtype="<U1")


def fill_holes(g):
    """Transparent pixels cut off from the outside of the cell would become
    interior Ink in the outline pass; give them the most common
    neighbouring fill instead."""
    H, W = g.shape
    ext = np.zeros((H, W), bool)
    stack = [(y, x) for y in range(H) for x in (0, W - 1)] + \
            [(y, x) for x in range(W) for y in (0, H - 1)]
    while stack:
        y, x = stack.pop()
        if not (0 <= y < H and 0 <= x < W) or ext[y, x] or g[y, x] != ".":
            continue
        ext[y, x] = True
        stack += [(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)]
    out = g.copy()
    for y in range(H):
        for x in range(W):
            if g[y, x] == "." and not ext[y, x]:
                nb = [g[y + dy, x + dx] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                      if 0 <= y + dy < H and 0 <= x + dx < W and g[y + dy, x + dx] != "."]
                if nb:
                    out[y, x] = max(sorted(set(nb)), key=nb.count)
    return out


def outline(g):
    solid = g != "."
    out = g.copy()
    H, W = g.shape
    for y in range(H):
        for x in range(W):
            if solid[y, x]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                yy, xx = y + dy, x + dx
                if 0 <= yy < H and 0 <= xx < W and solid[yy, xx]:
                    out[y, x] = "K"
                    break
    return out


LUM = {k: sum(w * c for w, c in zip((0.2126, 0.7152, 0.0722), rgb(v))) for k, v in PAL.items()}


def pocket_ink(g, keep=()):
    """Ink in a pocket with no transparent 8-neighbour (outside the cell
    counts as transparent) is an interior line, not outline: it takes the
    darkest neighbouring fill instead (bible 8.2). Cells in [keep] stay."""
    H, W = g.shape
    out = g.copy()
    for y, x in zip(*np.where(g == "K")):
        if (x, y) in keep:
            continue
        nb = []
        open_ = False
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                if not (dx or dy):
                    continue
                yy, xx = y + dy, x + dx
                if not (0 <= yy < H and 0 <= xx < W) or g[yy, xx] == ".":
                    open_ = True
                elif g[yy, xx] != "K":
                    nb.append(g[yy, xx])
        if not open_ and nb:
            out[y, x] = min(sorted(set(nb)), key=lambda c: LUM[c])
    return out


def merge_orphans(g, protect=()):
    """Clean-up pass: a pixel whose colour no 8-neighbour shares (Ink
    excluded) takes the most common neighbouring fill colour. Letters in
    [protect] (deliberate 1 px features such as an eye glint) stay."""
    out = g.copy()
    H, W = g.shape
    for y in range(H):
        for x in range(W):
            c = g[y, x]
            if c in KEEP or c in protect:
                continue
            nb = [g[y + dy, x + dx] for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                  if (dx or dy) and 0 <= y + dy < H and 0 <= x + dx < W]
            if any(PAL.get(n) == PAL.get(c) for n in nb if n not in KEEP):
                continue
            fills = [n for n in nb if n not in KEEP]
            if fills:
                out[y, x] = max(sorted(set(fills)), key=fills.count)
    return out


def finish(g, keep_ink=(), protect=()):
    """The full pass chain on a composed letter grid. The orphan merge runs
    until nothing changes (at most 3 passes): a merge can leave a new lone
    pixel next to it."""
    out = pocket_ink(outline(fill_holes(g)), keep_ink)
    for _ in range(3):
        nxt = merge_orphans(out, protect)
        if (nxt == out).all():
            break
        out = nxt
    return out


def to_img(g):
    H, W = g.shape
    a = np.zeros((H, W, 4), np.uint8)
    for y in range(H):
        for x in range(W):
            c = g[y, x]
            if c != ".":
                a[y, x] = rgb(PAL[c]) + (255,)
    return Image.fromarray(a)


def write_sprite(out_dir, anims, files, order, extra=None):
    """Writes one strip per animation and sprite.json.
    anims: name -> {"loop": bool, "frame_ms": [...], "cells": [PIL images]}.
    The sidecar also records "body": the union of the opaque bounds of the
    idle frames in cell pixels [x, y, w, h] (PatronView's tap target)."""
    os.makedirs(out_dir, exist_ok=True)
    spec = {"cell": list(CELL), "anchor": list(ANCHOR), "anims": {}}
    for name in order:
        a = anims[name]
        cells = a["cells"]
        strip = Image.new("RGBA", (CELL[0] * len(cells), CELL[1]), (0, 0, 0, 0))
        for i, c in enumerate(cells):
            strip.paste(c, (i * CELL[0], 0))
        strip.save(os.path.join(out_dir, files[name]))
        ms = a["frame_ms"]
        spec["anims"][name] = {"file": files[name], "frames": len(cells),
                               "fps": round(1000 * len(cells) / sum(ms), 2),
                               "loop": a["loop"], "frame_ms": ms}
    box = None
    for c in anims["idle"]["cells"]:
        bb = c.getbbox()
        box = bb if box is None else (min(box[0], bb[0]), min(box[1], bb[1]),
                                      max(box[2], bb[2]), max(box[3], bb[3]))
    spec["body"] = [box[0], box[1], box[2] - box[0], box[3] - box[1]]
    if extra:
        spec.update(extra)
    with open(os.path.join(out_dir, "sprite.json"), "w") as fh:
        json.dump(spec, fh, indent=2)
        fh.write("\n")
    return spec


def top_rim(g, rim="5", above=None, skip="Kenoe5", need_below=True, drop_lone=False):
    """Hearthlight rim (bible 4.6.3): a fill pixel with clear space above it
    becomes [rim] when the pixel below it is filled too (so a 1 px sliver
    keeps its own colour). Only rows < [above] (the upper figure) are lit;
    letters in [skip] never take the rim. [drop_lone]: a rim pixel with no
    rim among its 8 neighbours (a step of a steep diagonal edge) keeps its
    own colour, so the rim reads as a line, never as dots."""
    H, W = g.shape
    out = g.copy()
    for y in range(1, H - 1):
        if above is not None and y >= above:
            break
        for x in range(W):
            c = g[y, x]
            if c == "." or c in skip:
                continue
            if g[y - 1, x] == "." and (not need_below or g[y + 1, x] != "."):
                out[y, x] = rim
    if drop_lone:
        for y, x in zip(*np.where((out == rim) & (g != rim))):
            if not any(out[y + dy, x + dx] == rim for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                       if (dx or dy) and 0 <= y + dy < H and 0 <= x + dx < W):
                out[y, x] = g[y, x]
    return out


def preview(cells, path, scale=6, bg=(46, 37, 54, 255), gap=2, crop=None):
    """Cells side by side on Umbra at [scale] (evidence and iteration)."""
    if crop:
        cells = [c.crop(crop) for c in cells]
    w, h = cells[0].size
    sheet = Image.new("RGBA", ((w + gap) * len(cells) - gap, h), bg)
    for i, c in enumerate(cells):
        sheet.alpha_composite(c, (i * (w + gap), 0))
    sheet.resize((sheet.width * scale, sheet.height * scale), Image.NEAREST).save(path)
