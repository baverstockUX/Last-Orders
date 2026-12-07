#!/usr/bin/env python3
"""Shared tools for the tavern cast lane B builds (Brenna, Ysolde, the ghost
regular), following the Old Tobin round 4 recipe (assets/art/_wip/lute/
tobin4.py): every part is a hand-placed layer of palette letters in cell
coordinates (96 x 80 cell, anchor (48, 79)), frames are rigid offsets and
pose swaps of those layers, then a 1 px Ink outline is added outside the
silhouette only, enclosed holes take the local fill, 1 px Ink pockets take
the darkest neighbouring fill (bible 8.2) and single-pixel colour clusters
merge into their neighbours.

Letters (art bible 4.1 and 4.2):
  K N1 Ink outline        e N1 Ink kept inside (an eye or a mouth line)
  o N2 Soot  r N3 Umbra  R N4 Dusk  q N5 Ash  g N6 Pewter  h N7 Bone  j N8 Candle
  n W1 Char  w W2 Dark oak  a W3 Oak  A W4 Tan  B W5 Honey  b W6 Straw
  1..6 Hearthlight H1..H6 (patron rim H5)
  c L1  C L2  G L3     d C1  s C2  t C3  u C4  x C5  y C6
  p A1  P A2  Q A3     F F5 Gold  E F6 Spark
  v V3  V V4 (Velvet, Ysolde only, two colours: bible 4.2 and 5.3)
"""
import json
import os

import numpy as np
from PIL import Image

PAL = {
    "K": "0E0A12", "e": "0E0A12",
    "o": "1C1622", "r": "2E2536", "R": "463B4F", "q": "6A5E6E", "g": "988C94",
    "h": "CBBFB8", "j": "F4EDE1",
    "n": "3A1F1A", "w": "5C3324", "a": "85502F", "A": "B07444", "B": "D9A066", "b": "F2CF8C",
    "1": "2A140F", "2": "5E2A12", "3": "A84A18", "4": "E07B23", "5": "FFB54D", "6": "FFE8B0",
    "c": "25381F", "C": "4F6B2E", "G": "94B04A",
    "d": "142033", "s": "1F3550", "t": "2F5470", "u": "4C7F94", "x": "7FB3B8", "y": "C2E3DC",
    "p": "3D2459", "P": "6B3F8C", "Q": "A574C9",
    "F": "F7A13B", "E": "FFE27A",
    "v": "631C55", "V": "8E2C6E",
}
IDS = {
    "0E0A12": "N1", "1C1622": "N2", "2E2536": "N3", "463B4F": "N4", "6A5E6E": "N5", "988C94": "N6",
    "CBBFB8": "N7", "F4EDE1": "N8", "3A1F1A": "W1", "5C3324": "W2", "85502F": "W3", "B07444": "W4",
    "D9A066": "W5", "F2CF8C": "W6", "4A1420": "F1", "7A1F2B": "F2", "B3322F": "F3", "E0602F": "F4",
    "F7A13B": "F5", "FFE27A": "F6", "142033": "C1", "1F3550": "C2", "2F5470": "C3", "4C7F94": "C4",
    "7FB3B8": "C5", "C2E3DC": "C6", "25381F": "L1", "4F6B2E": "L2", "94B04A": "L3", "3D2459": "A1",
    "6B3F8C": "A2", "A574C9": "A3", "2A140F": "H1", "5E2A12": "H2", "A84A18": "H3", "E07B23": "H4",
    "FFB54D": "H5", "FFE8B0": "H6", "1A0B1E": "V1", "3A1238": "V2", "631C55": "V3", "8E2C6E": "V4",
    "C04F8A": "V5", "F08CB4": "V6",
}
CELL = (96, 80)
ANCHOR = (48, 79)
KEEP = "Ke"          # never merged by the clean-up pass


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
                x, y = self.x0 + i, self.y0 + j
                if clip is not None and not clip(x, y):
                    continue
                yy, xx = y + dy, x + dx
                if 0 <= yy < CELL[1] and 0 <= xx < CELL[0]:
                    if only is not None and g[yy, xx] not in only:
                        continue
                    g[yy, xx] = c

    def shifted(self, dx, dy):
        return Layer(self.x0 + dx, self.y0 + dy, self.rows)


def L(x0, y0, text):
    """Layer from a text block; the first line of the block is row y0."""
    return Layer(x0, y0, text.strip("\n").split("\n"))


def S(segs):
    """Layer from absolute segments: {y: [(x, letters), ...]}."""
    pts = {}
    for y, row in segs.items():
        for x, s_ in row:
            for i, c in enumerate(s_):
                if c not in ". ":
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
    interior Ink in the outline pass; give them the most common neighbouring
    fill instead."""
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
    """Ink on every clear pixel 4-touching the silhouette."""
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
    """Ink with no clear 8-neighbour is an interior line: it takes the darkest
    neighbouring fill (bible 8.2), except cells listed in keep."""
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
                elif g[yy, xx] not in "Ke":
                    nb.append(g[yy, xx])
        if not open_ and nb:
            out[y, x] = min(sorted(set(nb)), key=lambda c: LUM[c])
    return out


def merge_orphans(g, protect=()):
    """A pixel whose colour no 8-neighbour shares (Ink excluded) takes the
    most common neighbouring fill colour."""
    out = g.copy()
    H, W = g.shape
    for y in range(H):
        for x in range(W):
            c = g[y, x]
            if c in "." + KEEP or (x, y) in protect:
                continue
            nb = [g[y + dy, x + dx] for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                  if (dx or dy) and 0 <= y + dy < H and 0 <= x + dx < W]
            if any(PAL.get(n) == PAL.get(c) for n in nb if n not in "." + KEEP):
                continue
            fills = [n for n in nb if n not in "." + KEEP]
            if fills:
                out[y, x] = max(sorted(set(fills)), key=fills.count)
    return out


def finish(g, keep_ink=(), protect=()):
    return merge_orphans(pocket_ink(outline(fill_holes(g)), keep_ink), protect)


def to_img(g):
    H, W = g.shape
    a = np.zeros((H, W, 4), np.uint8)
    for y in range(H):
        for x in range(W):
            c = g[y, x]
            if c != ".":
                a[y, x] = rgb(PAL[c]) + (255,)
    return Image.fromarray(a)


def singles(g):
    """Single-pixel same-colour clusters (8-connected, Ink excluded)."""
    H, W = g.shape
    out = []
    for y in range(H):
        for x in range(W):
            c = g[y, x]
            if c in "." + KEEP:
                continue
            if not any(PAL.get(g[y + dy, x + dx]) == PAL[c] for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                       if (dx or dy) and 0 <= y + dy < H and 0 <= x + dx < W and g[y + dy, x + dx] not in "." + KEEP):
                out.append((x, y))
    return out


def write_set(out_dir, prefix, anims, order, finish_fn):
    """Render every animation to a strip and write sprite.json.
    anims: name -> {"loop", "frame_ms", "frames" (list of grids before
    finish), "file"}. Returns name -> list of finished grids."""
    os.makedirs(out_dir, exist_ok=True)
    done = {}
    meta = {}
    for name in order:
        a = anims[name]
        grids = [finish_fn(f) for f in a["frames"]]
        done[name] = grids
        strip = Image.new("RGBA", (CELL[0] * len(grids), CELL[1]), (0, 0, 0, 0))
        for i, gg in enumerate(grids):
            strip.paste(to_img(gg), (i * CELL[0], 0))
        strip.save(os.path.join(out_dir, a["file"]))
        ms = a["frame_ms"]
        meta[name] = {"file": a["file"], "frames": len(grids), "fps": round(1000 * len(grids) / sum(ms), 2),
                      "loop": a["loop"], "frame_ms": ms}
    # the tap box PatronView reads: the union of the idle frames' opaque
    # pixels, [x, y, w, h] in cell pixels (as lane A's sidecars carry it)
    ys, xs = np.where(np.any(np.stack([gg != "." for gg in done["idle"]]), axis=0))
    body = [int(xs.min()), int(ys.min()), int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)]
    with open(os.path.join(out_dir, "sprite.json"), "w") as fh:
        json.dump({"cell": list(CELL), "anchor": list(ANCHOR), "anims": meta, "body": body}, fh, indent=2)
        fh.write("\n")
    return done
