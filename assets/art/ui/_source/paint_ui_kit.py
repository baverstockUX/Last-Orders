#!/usr/bin/env python3
"""Paints the Last Orders shared UI kit (art bible section 7) as pixel art.

Every PNG is authored at 1:1 game pixels on the 640x360 grid: master palette
plus the Hearthlight ramp (Velvet or nothing extra for the felt and the
Fortune pieces), alpha 0 or 255 only, light from the top. UiThemeBuilder
(src/ui/common/ui_theme_builder.gd) slices the frames into StyleBoxTexture
9-slices with the margins listed in SLICES below; UiKit.SLICES in
src/ui/common/ui_kit.gd mirrors that table, so change both together.

Outputs:
  assets/art/ui/frames/   9-slice frames (panels, parchment, cards, buttons,
                          tabs, ribbon, divider, scroll, slider, bars, felt)
  assets/art/ui/widgets/  fixed-size glyphs (check box, radio, switch, arrow,
                          slider knob)

Run from the repo root, then import in Godot and bake the theme:
  python3 -I assets/art/ui/_source/paint_ui_kit.py [--preview DIR]
The preview writes 1x and zoomed contact sheets of every piece to DIR.
Deterministic: every random detail comes from a fixed seed.
"""
import argparse
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", ".."))
FRAMES = os.path.join(ROOT, "assets", "art", "ui", "frames")
WIDGETS = os.path.join(ROOT, "assets", "art", "ui", "widgets")

# Art bible 4.1 master palette and 4.2 accent ramps (H Hearthlight, V Velvet).
HEX = {
    "N1": "0E0A12", "N2": "1C1622", "N3": "2E2536", "N4": "463B4F",
    "N5": "6A5E6E", "N6": "988C94", "N7": "CBBFB8", "N8": "F4EDE1",
    "W1": "3A1F1A", "W2": "5C3324", "W3": "85502F", "W4": "B07444",
    "W5": "D9A066", "W6": "F2CF8C",
    "F1": "4A1420", "F2": "7A1F2B", "F3": "B3322F", "F4": "E0602F",
    "F5": "F7A13B", "F6": "FFE27A",
    "C1": "142033", "C2": "1F3550", "C3": "2F5470", "C4": "4C7F94",
    "C5": "7FB3B8", "C6": "C2E3DC",
    "L1": "25381F", "L2": "4F6B2E", "L3": "94B04A",
    "A1": "3D2459", "A2": "6B3F8C", "A3": "A574C9",
    "H1": "2A140F", "H2": "5E2A12", "H3": "A84A18", "H4": "E07B23",
    "H5": "FFB54D", "H6": "FFE8B0",
    "V1": "1A0B1E", "V2": "3A1238", "V3": "631C55", "V4": "8E2C6E",
    "V5": "C04F8A", "V6": "F08CB4",
}
RGB = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for k, v in HEX.items()}

# name: (file, left, top, right, bottom) texture margins, read by UiKit.SLICES.
SLICES = {}


class Cv:
    """A canvas of palette keys (None is transparent)."""

    def __init__(self, w, h, fill=None):
        self.w, self.h = w, h
        self.p = [[fill] * w for _ in range(h)]

    def inside(self, x, y):
        return 0 <= x < self.w and 0 <= y < self.h

    def put(self, x, y, k):
        if self.inside(x, y):
            self.p[y][x] = k

    def at(self, x, y):
        return self.p[y][x] if self.inside(x, y) else None

    def rect(self, x, y, w, h, k):
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.put(xx, yy, k)

    def hline(self, x0, x1, y, k):
        for x in range(x0, x1 + 1):
            self.put(x, y, k)

    def vline(self, x, y0, y1, k):
        for y in range(y0, y1 + 1):
            self.put(x, y, k)

    def paste(self, o, ox, oy):
        for y in range(o.h):
            for x in range(o.w):
                if o.p[y][x] is not None:
                    self.put(ox + x, oy + y, o.p[y][x])

    def flip_h(self):
        c = Cv(self.w, self.h)
        c.p = [row[::-1] for row in self.p]
        return c

    def flip_v(self):
        c = Cv(self.w, self.h)
        c.p = [list(row) for row in self.p[::-1]]
        return c

    def copy(self):
        c = Cv(self.w, self.h)
        c.p = [list(r) for r in self.p]
        return c

    def recolour(self, mapping):
        c = self.copy()
        for y in range(self.h):
            for x in range(self.w):
                k = c.p[y][x]
                if k in mapping:
                    c.p[y][x] = mapping[k]
        return c

    def image(self):
        a = np.zeros((self.h, self.w, 4), np.uint8)
        for y in range(self.h):
            for x in range(self.w):
                k = self.p[y][x]
                if k is not None:
                    a[y, x, :3] = RGB[k]
                    a[y, x, 3] = 255
        return Image.fromarray(a, "RGBA")


def save(cv, folder, name):
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, name)
    cv.image().save(path)
    return path


def frame_out(cv, name, margins):
    """Saves a 9-slice frame and records its margins (l, t, r, b)."""
    fname = "ui_%s_%dx%d.png" % (name, cv.w, cv.h)
    save(cv, FRAMES, fname)
    SLICES[name] = (fname,) + tuple(margins)
    return cv


def widget_out(cv, name):
    fname = "ui_%s_%dx%d.png" % (name, cv.w, cv.h)
    save(cv, WIDGETS, fname)
    SLICES[name] = (fname, 0, 0, 0, 0)
    return cv


# ------------------------------------------------------------ mask helpers

def mask_outline(cv, mask, ink="N1"):
    """Ink on every mask pixel with a 4-neighbour outside the mask."""
    h, w = len(mask), len(mask[0])
    for y in range(h):
        for x in range(w):
            if not mask[y][x]:
                continue
            edge = False
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if not (0 <= xx < w and 0 <= yy < h) or not mask[yy][xx]:
                    edge = True
            if edge:
                cv.put(x, y, ink)


def lit_fill(cv, mask, ramp, ink="N1"):
    """Fills a mask lit from the top: outline Ink, top inner row the light
    step, bottom inner row the shadow step, the rest the body. ramp is
    (shadow, body, light, spec); spec goes on the first lit pixel of each
    top run so a glint sits on the upper left."""
    shadow, body, light, spec = ramp
    h, w = len(mask), len(mask[0])

    def m(x, y):
        return 0 <= x < w and 0 <= y < h and mask[y][x]

    def interior(x, y):
        return m(x, y) and m(x + 1, y) and m(x - 1, y) and m(x, y + 1) and m(x, y - 1)

    for y in range(h):
        for x in range(w):
            if not m(x, y):
                continue
            if not interior(x, y):
                cv.put(x, y, ink)
            elif not interior(x, y - 1):
                cv.put(x, y, light)
            elif not interior(x, y + 1):
                cv.put(x, y, shadow)
            else:
                cv.put(x, y, body)
    if spec:
        for y in range(h):
            for x in range(w):
                if interior(x, y) and not interior(x, y - 1) and not interior(x - 1, y) and interior(x + 1, y):
                    cv.put(x, y, spec)


def blank_mask(w, h):
    return [[False] * w for _ in range(h)]


# ------------------------------------------------------------------ brass

BRASS = ("H3", "F5", "H5", "F6")  # shadow, body, light, spec


def rivet(cv, x, y, big=False):
    """A brass rivet head lit from the top (art bible 4.6 rules out side
    light): 2x2 is Spark over Hearth 3, both top pixels lit and both bottom
    ones shaded; big is the 3x3 stud of rivet3."""
    if big:
        rivet3(cv, x, y)
        return
    cv.put(x, y, "F6")
    cv.put(x + 1, y, "F6")
    cv.put(x, y + 1, "H3")
    cv.put(x + 1, y + 1, "H3")


def corner_bracket(size=12):
    """Top-left brass corner fitting as a mask: an L of two 6 px arms that
    wrap the frame edge, a chamfered outer corner and rounded tips."""
    mask = blank_mask(size, size)
    for y in range(size):
        for x in range(size):
            mask[y][x] = (y < 6 and x < size) or (x < 6 and y < size)
    for (x, y) in ((0, 0), (1, 0), (0, 1), (size - 1, 0), (size - 1, 5), (0, size - 1), (5, size - 1)):
        mask[y][x] = False
    return mask


def rivet3(cv, x, y):
    """A domed 3x3 brass stud lit from the top (art bible 7: Gold F5 with a
    Spark pixel): Gold across the crown with the Spark pixel at its top
    centre, a Hearth 3 rim at the sides and a Hearth 2 underside, so it
    stands off the Gold bracket. Symmetric left to right, so a mirrored
    bracket's studs are true mirrors."""
    cv.put(x, y, "F5")
    cv.put(x + 1, y, "F6")
    cv.put(x + 2, y, "F5")
    cv.put(x, y + 1, "H3")
    cv.put(x + 1, y + 1, "F5")
    cv.put(x + 2, y + 1, "H3")
    cv.put(x, y + 2, "H2")
    cv.put(x + 1, y + 2, "H3")
    cv.put(x + 2, y + 2, "H2")


def paint_bracket(mask, flip_x=False, flip_y=False):
    """Paints a bracket mask (already flipped as needed) lit from the top,
    then sets a stud in the elbow and near each tip. A right-hand bracket
    is painted as its left-hand twin and mirrored, so the pair are exact
    mirrors (glints included); a bottom bracket is relit, because the light
    always comes from the top (art bible 4.6)."""
    h, w = len(mask), len(mask[0])
    base = [list(r[::-1]) for r in mask] if flip_x else mask
    cv = Cv(w, h)
    lit_fill(cv, base, BRASS)

    def fy(y):
        return h - 3 - y if flip_y else y

    for (x, y) in ((2, 2), (7, 2), (2, 7)):
        rivet3(cv, x, fy(y))
    return cv.flip_h() if flip_x else cv


def flip_mask(mask, fx, fy):
    m = [list(r) for r in mask]
    if fx:
        m = [r[::-1] for r in m]
    if fy:
        m = m[::-1]
    return m


def place_brackets(cv, size=12):
    mask = corner_bracket(size)
    for fx in (False, True):
        for fy in (False, True):
            b = paint_bracket(flip_mask(mask, fx, fy), fx, fy)
            cv.paste(b, cv.w - size if fx else 0, cv.h - size if fy else 0)


# --------------------------------------------------------------- oak wood

def depth_side(x, y, w, h):
    d = {"t": y, "b": h - 1 - y, "l": x, "r": w - 1 - x}
    m = min(d.values())
    return m, [k for k, v in d.items() if v == m]


def grain_map(w, h, m, seed, rows, dash=(3, 9), density=0.55):
    """Per side, a set of (along, depth) grain pixels for the board rows.
    Along-positions inside the tiled stretch [m, len - m) wrap with its
    period so the edge tiles seamlessly; corner stretches get their own."""
    rng = np.random.default_rng(seed)
    out = {"t": set(), "b": set(), "l": set(), "r": set()}
    for side in out:
        length = w if side in "tb" else h
        period = length - 2 * m
        for r in rows:
            pos = int(rng.integers(0, 4))
            while pos < period:
                n = int(rng.integers(dash[0], dash[1] + 1))
                if rng.random() < density:
                    for i in range(n):
                        out[side].add((m + (pos + i) % period, r))
                pos += n + int(rng.integers(2, 6))
            # corner stretches (under the brass mostly)
            for start in (1, length - m):
                pos = start + int(rng.integers(0, 3))
                while pos < start + m - 1:
                    n = int(rng.integers(2, 5))
                    if rng.random() < density:
                        for i in range(n):
                            if pos + i < start + m - 1:
                                out[side].add((pos + i, r))
                    pos += n + int(rng.integers(2, 5))
    return out


def oak_frame(w, h, m, seed, layers, fill, grain_rows, board_rows, flecks=True):
    """A mitred oak frame. layers maps depth -> {side: key} for the plain
    bevel rows; board rows get Oak with Dark oak grain (Tan flecks on top)."""
    cv = Cv(w, h)
    grain = grain_map(w, h, m, seed, grain_rows)
    rng = np.random.default_rng(seed + 7)
    for y in range(h):
        for x in range(w):
            d, sides = depth_side(x, y, w, h)
            side = sides[0]
            if d in layers:
                spec = layers[d]
                cv.put(x, y, spec.get(side, spec.get("*")))
            elif d in board_rows:
                along = x if side in "tb" else y
                k = "W3"
                if (along, d) in grain[side]:
                    k = "W2"
                if len(sides) > 1:
                    k = "W2"  # mitre seam
                cv.put(x, y, k)
            else:
                cv.put(x, y, fill)
    if flecks:
        # sparse Tan flecks on the top board: catch-lights on the grain
        period = w - 2 * m
        for i in range(0, period, 7):
            x = m + (i + int(rng.integers(0, 5))) % period
            yy = board_rows[0]
            if cv.at(x, yy) == "W3":
                cv.put(x, yy, "W4")
    return cv


def chamfer(cv, ink="N1"):
    """Cuts every outer corner 2 px deep (art bible 3: chamfered UI
    rectangles): three corner pixels go transparent and an Ink pixel closes
    the 45 degree cut, so the cut reads at 1x."""
    w, h = cv.w, cv.h
    for (x, y) in ((0, 0), (1, 0), (0, 1)):
        for fx in (False, True):
            for fy in (False, True):
                cv.put(w - 1 - x if fx else x, h - 1 - y if fy else y, None)
    for fx in (False, True):
        for fy in (False, True):
            cv.put(w - 2 if fx else 1, h - 2 if fy else 1, ink)


# ------------------------------------------------------------------ panels

def panel_oak():
    """64x64, margin 12: Ink outline, Honey inner highlight on top and left,
    a 3 px oak board with grain, a lit lower inner edge, an Ink groove and a
    Soot fill; brass corner fittings with rivets."""
    w = h = 64
    layers = {
        0: {"*": "N1"},
        1: {"t": "W5", "l": "W5", "r": "W2", "b": "W1"},
        5: {"t": "W1", "l": "W2", "r": "W2", "b": "W4"},
        6: {"*": "N1"},
    }
    cv = oak_frame(w, h, 12, 11, layers, "N2", grain_rows=(2, 3, 4), board_rows=(2, 3, 4))
    chamfer(cv)
    place_brackets(cv)
    return frame_out(cv, "panel-oak_normal", (12, 12, 12, 12))


def panel_inset():
    """32x32, margin 6: the lighter nested panel. A slim Dark oak rim, an Ink
    line, an Umbra well with an Ink shadow under the top edge, small studs."""
    w = h = 32
    cv = Cv(w, h)
    for y in range(h):
        for x in range(w):
            d, sides = depth_side(x, y, w, h)
            s = sides[0]
            if d == 0:
                k = "N1"
            elif d == 1:
                k = {"t": "W3", "l": "W2", "r": "W2", "b": "W1"}[s]
            elif d == 2:
                k = "N1"
            elif d == 3:
                k = {"t": "N2", "l": "N2", "r": "N3", "b": "N4"}[s]
            else:
                k = "N3"
            cv.put(x, y, k)
    chamfer(cv)
    for (x, y) in ((2, 2), (w - 4, 2), (2, h - 4), (w - 4, h - 4)):
        rivet(cv, x, y)
    return frame_out(cv, "panel-inset_normal", (6, 6, 6, 6))


def open3(mask):
    """Morphological opening with a 3x3 square: drops every part of the
    mask narrower than 3 px (where a corner of the tear and the next edge
    would leave a 1 or 2 px nub), and keeps everything else as it was."""
    h, w = len(mask), len(mask[0])

    def m(x, y):
        return 0 <= x < w and 0 <= y < h and mask[y][x]

    core = [[all(m(x + dx, y + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)) for x in range(w)] for y in range(h)]
    return [[mask[y][x] and any(0 <= x + dx < w and 0 <= y + dy < h and core[y + dy][x + dx]
                                for dx in (-1, 0, 1) for dy in (-1, 0, 1)) for x in range(w)] for y in range(h)]


def tear_segments(length, rng, max_in=2, lo=3, hi=6, wrap=False, first=None):
    """Depths (0..max_in) for [length] pixels of torn edge, in segments of
    [lo] to [hi] px, each one step (1 px) deeper or shallower than the one
    before, so the tear steps cleanly and never leaves a nub. With [wrap]
    the last segment also steps onto the first (the stretch tiles onto
    itself)."""
    for _attempt in range(500):
        lens = []
        while sum(lens) < length:
            lens.append(int(rng.integers(lo, hi + 1)))
        over = sum(lens) - length
        if over:
            lens[-1] -= over
        if lens[-1] < lo:
            continue
        depths = []
        prev = first
        for _ in lens:
            if prev is None:
                choices = list(range(max_in + 1))
            else:
                choices = [d for d in (prev - 1, prev + 1) if 0 <= d <= max_in]
            prev = int(rng.choice(choices))
            depths.append(prev)
        if wrap and len(depths) > 1 and abs(depths[-1] - depths[0]) != 1:
            continue
        out = []
        for n, d in zip(lens, depths):
            out += [d] * n
        return out
    raise RuntimeError("no tear fits %d px" % length)


def deckle_offsets(length, m, seed, max_in=2):
    """Inward offsets (0..max_in) along an edge, art bible 7's 2 px torn
    edge: segments of 3 to 6 px stepping between depths 0, 1 and 2. The
    tiled stretch between the margins repeats onto itself; each corner
    stretch has its own segments."""
    rng = np.random.default_rng(seed)
    period = length - 2 * m
    mid = tear_segments(period, rng, max_in, wrap=True)
    head = tear_segments(m, rng, max_in, lo=3, hi=min(6, m), first=mid[0])
    tail = tear_segments(m, rng, max_in, lo=3, hi=min(6, m), first=mid[-1])
    return head[::-1] + mid + tail


def paper_fibres(period, seed, count=24, spacing=9):
    """Paper fibres for a [period] px square tile, as (u, v, length): short
    horizontal Honey strokes (2 px, sometimes 3) scattered with at least
    [spacing] px between any two, measured across the wrap, so the page has
    grain but no rhythm. About 1.2% of the tile."""
    rng = np.random.default_rng(seed)
    out = []
    tries = 0
    while len(out) < count and tries < 20000:
        tries += 1
        u, v = int(rng.integers(0, period)), int(rng.integers(0, period))
        ok = True
        for (pu, pv, _n) in out:
            du = min(abs(u - pu), period - abs(u - pu))
            dv = min(abs(v - pv), period - abs(v - pv))
            if du * du + dv * dv < spacing * spacing:
                ok = False
                break
        if ok:
            out.append((u, v, 3 if rng.random() < 0.3 else 2))
    return out


def parchment(w, h, m, seed, stains=True, max_in=2, burnt=False):
    """Straw page with art bible 7's torn 2 px edge: an Ink outline
    following the tear, then a lit rim (Honey over Straw on the top and
    left, a Tan under-lip over Honey on the right and bottom) and the Straw
    face. The full page adds Honey paper fibres and a foxing spot across
    the tiled centre (no flat vector fill on a big page), a cup ring and an
    ink blot in two corners. [burnt] chars the rim instead: Hearth 2 scorch
    and Tan singe inside the Ink."""
    off = {
        "t": deckle_offsets(w, m, seed, max_in),
        "b": deckle_offsets(w, m, seed + 1, max_in),
        "l": deckle_offsets(h, m, seed + 2, max_in),
        "r": deckle_offsets(h, m, seed + 3, max_in),
    }
    mask = blank_mask(w, h)
    for y in range(h):
        for x in range(w):
            inside = (y >= off["t"][x] and h - 1 - y >= off["b"][x]
                      and x >= off["l"][y] and w - 1 - x >= off["r"][y])
            mask[y][x] = inside
    for (x, y) in ((0, 0), (1, 0), (0, 1)):
        for fx in (False, True):
            for fy in (False, True):
                mask[h - 1 - y if fy else y][w - 1 - x if fx else x] = False
    mask = open3(mask)
    cv = Cv(w, h)
    # how deep the char reaches along each edge: segments of 1 to 3 px, so
    # the burn is ragged rather than a band parallel to the edge
    scorch = {side: [d + 1 for d in deckle_offsets(w if side in "tb" else h, m, seed + 11 + i, 2)]
              for i, side in enumerate("tblr")}

    def m_(x, y):
        return 0 <= x < w and 0 <= y < h and mask[y][x]

    def depth(x, y):
        for d in range(6):
            for dx in range(-d, d + 1):
                for dy in range(-d, d + 1):
                    if abs(dx) + abs(dy) == d and not m_(x + dx, y + dy):
                        return d - 1
        return 6

    for y in range(h):
        for x in range(w):
            if not mask[y][x]:
                continue
            d = depth(x, y)
            _dd, sides = depth_side(x, y, w, h)
            lit = sides[0] in "tl"
            if d <= 0:
                k = "N1"
            elif burnt:
                side = sides[0]
                reach = scorch[side][x if side in "tb" else y]
                if d <= reach:
                    k = "H2"
                elif d == reach + 1:
                    k = "W4"
                elif d == reach + 2 and not lit:
                    k = "W5"
                else:
                    k = "W6"
            elif d == 1:
                k = "W5" if sides[0] == "t" else "W4"
            elif d == 2:
                k = "W6" if lit else "W5"
            else:
                k = "W6"
            cv.put(x, y, k)
    if stains:
        def paint(x, y, k="W5"):
            if cv.at(x, y) == "W6":
                cv.put(x, y, k)

        def clear(x, y):
            """A face pixel with face all round it, so a fibre never
            touches the rim."""
            return all(cv.at(x + dx, y + dy) == "W6" for dx in (-1, 0, 1) for dy in (-1, 0, 1))

        # fibres live on the tile's torus: margins show the tile's ends, so
        # the strips and corners continue the centre's grain across seams
        period = w - 2 * m
        field = set()
        for (u, v, n) in paper_fibres(period, seed + 5):
            for i in range(n):
                field.add(((u + i) % period, v))
        # one 3x2 foxing spot per tile
        fu, fv = period // 3, (period * 3) // 5
        for (dx, dy) in ((0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1)):
            field.add(((fu + dx) % period, (fv + dy) % period))
        hits = {(x, y) for y in range(h) for x in range(w)
                if ((x - m) % period, (y - m) % period) in field and clear(x, y)}
        # a fibre cut short by the rim would leave a 1 px speck: drop it
        hits = {(x, y) for (x, y) in hits if (x - 1, y) in hits or (x + 1, y) in hits}
        for (x, y) in hits:
            cv.put(x, y, "W5")

        def corner(x, y):
            return (x < m or x >= w - m) and (y < m or y >= h - m)

        def stain(x, y, k="W5"):
            if corner(x, y):
                paint(x, y, k)

        # a cup ring, top right: an open arc of Honey
        cx, cy = w - m + 4, m - 4
        for (dx, dy) in ((-2, -3), (-1, -3), (0, -3), (1, -3), (2, -2), (3, -1), (3, 0), (3, 1),
                         (2, 2), (-3, -2), (-4, -1), (-4, 0), (-3, 2), (-2, 3), (-1, 3)):
            stain(cx + dx, cy + dy)
        # an ink blot, bottom left: a Honey blot with a Tan core
        bx, by = m - 6, h - m + 4
        for (dx, dy) in ((0, 0), (1, 0), (-1, 1), (0, 1), (1, 1), (2, 1), (0, 2), (1, 2)):
            stain(bx + dx, by + dy)
        stain(bx + 1, by + 1, "W4")
    if burnt:
        # scorch bites: the char eats further in at two corners
        for (cx, cy, r) in ((w - 5, h - 5, 5), (4, 6, 4)):
            for y in range(h):
                for x in range(w):
                    dd = abs(x - cx) + abs(y - cy)
                    k = cv.at(x, y)
                    if k is None or k == "N1":
                        continue
                    if dd <= r - 2:
                        cv.put(x, y, "H2")
                    elif dd <= r and k in ("W6", "W5"):
                        cv.put(x, y, "W4")
    return cv


def panel_parchment():
    """96x96, margin 12: the page. The 72 px centre tile keeps the paper
    grain from repeating visibly on a full-screen page."""
    cv = parchment(96, 96, 12, 21)
    return frame_out(cv, "panel-parchment_normal", (12, 12, 12, 12))


def orphans(cv, skip=("N1",)):
    """Pixels that share their colour with none of their four neighbours
    (single-pixel specks), except the keys in [skip]."""
    out = []
    for y in range(cv.h):
        for x in range(cv.w):
            k = cv.at(x, y)
            if k is None or k in skip:
                continue
            if all(cv.at(x + dx, y + dy) != k for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out.append((x, y))
    return out


def merge_orphans(cv, passes=6):
    """Folds every single-pixel speck into the colour most of its
    neighbours share (Ink and transparency never spread), so a charred rim
    reads as clusters and bands, not noise."""
    for _ in range(passes):
        found = orphans(cv)
        if not found:
            break
        for (x, y) in found:
            votes = {}
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)):
                k = cv.at(x + dx, y + dy)
                if k is not None and k != "N1":
                    votes[k] = votes.get(k, 0) + (2 if dx == 0 or dy == 0 else 1)
            if votes:
                cv.put(x, y, max(sorted(votes), key=lambda k: votes[k]))
    return cv


def panel_parchment_burnt():
    """The parchment page with a charred rim, for the run results (the
    Ledger page that survived the night). Single-pixel specks left by the
    ragged scorch are merged into their neighbours (critic r2: 43 lone
    pixels along the rim)."""
    cv = merge_orphans(parchment(96, 96, 12, 51, burnt=True))
    return frame_out(cv, "panel-parchment_burnt", (12, 12, 12, 12))


def panel_parchment_small():
    cv = parchment(24, 24, 6, 31, stains=False)
    return frame_out(cv, "panel-parchment_small", (6, 6, 6, 6))


def panel_tag():
    """16x16, margin 4: a small oak tag with a Soot face (coloured tag text
    such as Lichen, Flame or Frost stays WCAG AA) and a brass pin top left."""
    w = h = 16
    cv = Cv(w, h)
    for y in range(h):
        for x in range(w):
            d, sides = depth_side(x, y, w, h)
            s = sides[0]
            if d == 0:
                k = "N1"
            elif d == 1:
                k = {"t": "W4", "l": "W3", "r": "W2", "b": "W1"}[s]
            elif d == 2:
                k = "N1" if s in "tl" else "W2"
            else:
                k = "N2"
            cv.put(x, y, k)
    chamfer(cv)
    return frame_out(cv, "panel-tag_normal", (4, 4, 4, 4))


# ------------------------------------------------------------------- cards

# Trim ramps (dark, mid, light, spec) per rarity, art bible 7 and 4.3:
# Common plain iron (Pewter), Uncommon steel (Frost body, Ice light, Damp
# underside), Rare gilded (Gold), Boss pewter-lit iron with a gold claw and
# an Ember red pinstripe, Boon Lichen (heal and success), Curse Ember red
# (failure). Shapes back every colour: square, notched, ornate with a gem,
# a gold claw on a gem, leafy, thorned with a cross.
TRIMS = {
    "common": ("N4", "N5", "N6", "N7"),
    "uncommon": ("C4", "C5", "C6", "N8"),
    "rare": ("H3", "F5", "H5", "F6"),
    "boss": ("N3", "N4", "N6", "N7"),
    "boon": ("L1", "L2", "L3", "N7"),
    "curse": ("F1", "F2", "F3", "F4"),
    "disabled": ("N3", "N4", "N5", "N5"),
}
# The lit (hovered or focused) trims: one step lighter, plus a Candle line
# outside the Ink. Lit frames trade Spark for Hearth 6 so the Candle line
# never completes the Gold, Spark and Candle trio of a natural 20.
TRIMS_LIT = {
    "common": ("N5", "N6", "N7", "N8"),
    "uncommon": ("C5", "C6", "N8", "N8"),
    "rare": ("H4", "H5", "H6", "H6"),
    "boss": ("N4", "N5", "N7", "N8"),
    "boon": ("L2", "L3", "L3", "N7"),
    "curse": ("F2", "F3", "F4", "F4"),
}
CARD = 56
CARD_INSET = 2
CARD_MARGIN = 16


def ray_side(mask, x, y):
    """The side (t, b, l, r) whose outside is nearest to (x, y), and the
    depth to it: a frame lit from the top shades by side."""
    h, w = len(mask), len(mask[0])
    best = None
    for side, (dx, dy) in (("t", (0, -1)), ("l", (-1, 0)), ("r", (1, 0)), ("b", (0, 1))):
        n = 0
        xx, yy = x, y
        while 0 <= xx < w and 0 <= yy < h and mask[yy][xx]:
            xx += dx
            yy += dy
            n += 1
        if best is None or n < best[1]:
            best = (side, n)
    return best[0], best[1] - 1


def cheb_depth(mask):
    """Chebyshev distance of every mask pixel to the outside (0 on the rim)."""
    h, w = len(mask), len(mask[0])
    big = 999
    d = [[(big if mask[y][x] else -1) for x in range(w)] for y in range(h)]
    frontier = []
    for y in range(h):
        for x in range(w):
            if not mask[y][x]:
                continue
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    xx, yy = x + dx, y + dy
                    if not (0 <= xx < w and 0 <= yy < h) or not mask[yy][xx]:
                        d[y][x] = 0
            if d[y][x] == 0:
                frontier.append((x, y))
    while frontier:
        nxt = []
        for (x, y) in frontier:
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < w and 0 <= yy < h and d[yy][xx] > d[y][x] + 1:
                        d[yy][xx] = d[y][x] + 1
                        nxt.append((xx, yy))
        frontier = nxt
    return d


def card_mask(notch=0):
    w = h = CARD
    m = blank_mask(w, h)
    for y in range(CARD_INSET, h - CARD_INSET):
        for x in range(CARD_INSET, w - CARD_INSET):
            m[y][x] = True
    if notch:
        for fx in (False, True):
            for fy in (False, True):
                for y in range(CARD_INSET, CARD_INSET + notch):
                    for x in range(CARD_INSET, CARD_INSET + notch):
                        m[h - 1 - y if fy else y][w - 1 - x if fx else x] = False
    return m


def card_body(ramp, face="W6", face_shadow="W5", notch=0, pinstripe=None):
    """The 4 px bevelled trim (lit from the top: the outer half of the top
    rail and the inner half of the bottom rail catch the light), an Ink
    line and the parchment face with a Honey shadow under the top and left.
    [pinstripe] draws a 1 px rule of that colour just inside the Ink line."""
    dark, mid, light, _spec = ramp
    mask = card_mask(notch)
    dep = cheb_depth(mask)
    cv = Cv(CARD, CARD)
    shadow_e = 7 if pinstripe else 6
    for y in range(CARD):
        for x in range(CARD):
            e = dep[y][x]
            if e < 0:
                continue
            s, _ = ray_side(mask, x, y)
            if e == 0:
                k = "N1"
            elif e == 1:
                k = {"t": light, "l": light, "r": mid, "b": dark}[s]
            elif e in (2, 3):
                k = mid
            elif e == 4:
                k = {"t": dark, "l": mid, "r": mid, "b": light}[s]
            elif e == 5:
                k = "N1"
            elif e == 6 and pinstripe:
                k = pinstripe
            elif e == shadow_e and s in "tl":
                k = face_shadow
            else:
                k = face
            cv.put(x, y, k)
    return cv


def mask_from(rows):
    """A bool mask from ASCII rows ("." and "o" are empty; "o" marks a
    socket inside a mount), padded to a rectangle."""
    w = max(len(r) for r in rows)
    return [[ch not in ".o" for ch in r.ljust(w, ".")] for r in rows]


def lit_stamp(cv, rows, ramp, fx=False, fy=False, keep=None):
    """A metal ornament: the mask mirrored first, then lit from the top.
    keep (a character) limits the mask to those characters."""
    rows = [r if keep is None else "".join(ch if ch == keep else "." for ch in r) for r in rows]
    m = flip_mask(mask_from(rows), fx, fy)
    tmp = Cv(len(m[0]), len(m))
    lit_fill(tmp, m, ramp)
    cv.paste(tmp, cv.w - tmp.w if fx else 0, cv.h - tmp.h if fy else 0)


def gem(cv, x, y, body, shade, glint="N8"):
    """A 4x4 cut gem with an Ink rim and a glint on the upper left."""
    pts = {(1, 0): "N1", (2, 0): "N1", (0, 1): "N1", (3, 1): "N1", (0, 2): "N1", (3, 2): "N1",
           (1, 3): "N1", (2, 3): "N1", (1, 1): glint, (2, 1): body, (1, 2): body, (2, 2): shade}
    for (dx, dy), k in pts.items():
        cv.put(x + dx, y + dy, k)


def plus(cv, x, y, k="N8", ink="N1"):
    """A 3x3 plus glyph centred on (x, y) inside an Ink 5x5 diamond."""
    for (dx, dy) in ((0, -2), (-1, -1), (0, -1), (1, -1), (-2, 0), (-1, 0), (0, 0), (1, 0), (2, 0),
                     (-1, 1), (0, 1), (1, 1), (0, 2)):
        cv.put(x + dx, y + dy, ink)
    for (dx, dy) in ((0, -1), (-1, 0), (0, 0), (1, 0), (0, 1)):
        cv.put(x + dx, y + dy, k)


def corner_xy(cv, x, y, fx, fy, w=1, h=1):
    """Top-left corner coordinates mirrored into the (fx, fy) corner for a
    w x h stamp."""
    return (cv.w - x - w if fx else x), (cv.h - y - h if fy else y)


CORNER_ART = {
    # iron: a plain square cap, square corners
    "common": ["",
               "",
               "..mmmmmmmm",
               "..mmmmmmmm",
               "..mmmmmmmm",
               "..mmmmmmmm",
               "..mmmmmmmm",
               "..mmmmmmmm",
               "..mmmmmmmm",
               "..mmmmmmmm"],
    # gilded: a rosette that stands proud of the frame, scrolled arms
    "rare": ["...mmmmm",
             "..mmmmmmm",
             ".mmmmmmmmm",
             "mmmmmmmmmmmmmm",
             "mmmmmmmmmmmmmmm",
             "mmmmmmmmmmmmmm",
             "mmmmmmmmmm",
             ".mmmmmmmmm",
             "..mmmmmmm",
             "...mmmmm",
             "...mmm",
             "...mmm",
             "...mmm",
             "....m"],
    # boon: a sprig of two leaves round the corner
    "boon": ["......lll",
             ".....lllll",
             "....lllllll",
             "....lllllll..",
             "lll..lllll",
             "llll..lll",
             "lllll",
             "llllll",
             "llllll",
             ".llll",
             "..ll"],
}


# The Boss corner: a gold claw, 2 px thick, whose horn tip points out of the
# corner along the diagonal and whose head holds a 2x2 Ember red gem in an
# Ink setting. "K" Ink, "h" gold (lit from the top by claw_stamp), "r" gem,
# "g" the gem's glint. Symmetric about the diagonal.
BOSS_CLAW = [
    "KK..........",
    "KhKK........",
    ".KhhKK......",
    ".KhhhhKK....",
    "..KhhhhhKK..",
    "..KhhKKKhhK.",
    "...KhKgrKhK.",
    "...KhKrrKhK.",
    "....KhKKKhK.",
    "....KhhhhhK.",
    ".....KKKKK..",
]


def claw_stamp(cv, fx, fy, ramp, gem=("F3", "F6")):
    """Pastes BOSS_CLAW into the (fx, fy) corner. The gold is lit after the
    mirror, so every corner keeps the light on top: the shadow step under
    the metal, the light step on its upper edge and one glint on the tip."""
    rows = [r.ljust(12, ".") for r in BOSS_CLAW]
    if fx:
        rows = [r[::-1] for r in rows]
    if fy:
        rows = rows[::-1]
    h, w = len(rows), len(rows[0])

    def solid(x, y):
        return 0 <= x < w and 0 <= y < h and rows[y][x] == "h"

    ox = cv.w - w if fx else 0
    oy = cv.h - h if fy else 0
    shadow, body, light, spec = ramp
    for y in range(h):
        for x in range(w):
            c = rows[y][x]
            if c == ".":
                continue
            if c == "K":
                k = "N1"
            elif c == "r":
                k = gem[0]
            elif c == "g":
                k = gem[1]
            elif not solid(x, y + 1):
                k = shadow
            elif not solid(x, y - 1):
                k = light
            else:
                k = body
            cv.put(ox + x, oy + y, k)
    cv.put(ox + (w - 2 if fx else 1), oy + (h - 2 if fy else 1), spec)


# The Curse corner: the rails' joint is an Ink plate nailed with a bold
# Ember red cross (the failure glyph, art bible 4.3), and a thorn stands out
# of each rail. "K" Ink, "x" the cross, "t" thorn body. No hairlines: every
# thorn is a 3 px wedge with a coloured core.
CURSE_CORNER = [
    "..........K...",
    ".........KtK..",
    "..KKKKKK.KtK..",
    "..KxKKxK......",
    "..KKxxKK......",
    "..KKxxKK......",
    "..KxKKxK......",
    "..KKKKKK......",
    "..............",
    ".K............",
    "KtK...........",
    "KttK..........",
    ".KK...........",
]


def map_stamp(cv, art, fx, fy, keys):
    """Pastes a hand-drawn corner map (rows of characters, "." clear) into
    the (fx, fy) corner, mapping characters to palette keys with [keys]."""
    w = max(len(r) for r in art)
    rows = [r.ljust(w, ".") for r in art]
    if fx:
        rows = [r[::-1] for r in rows]
    if fy:
        rows = rows[::-1]
    ox = cv.w - w if fx else 0
    oy = cv.h - len(rows) if fy else 0
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in keys:
                cv.put(ox + x, oy + y, keys[c])


def pewter_rivet(cv, x, y):
    """A 2x2 iron rivet head (no gold: Common carries none)."""
    cv.put(x, y, "N7")
    cv.put(x + 1, y, "N6")
    cv.put(x, y + 1, "N6")
    cv.put(x + 1, y + 1, "N4")


def card_corners(cv, rarity, ramp, lit=False):
    dark, mid, light, spec = ramp
    glint = "H6" if lit else "F6"
    for fx in (False, True):
        for fy in (False, True):
            if rarity in ("common", "disabled"):
                lit_stamp(cv, CORNER_ART["common"], ramp, fx, fy)
                x, y = corner_xy(cv, 5, 5, fx, fy, 2, 2)
                if rarity == "disabled":
                    for (dx, dy) in ((0, 0), (1, 0), (0, 1), (1, 1)):
                        cv.put(x + dx, y + dy, {0: light, 1: mid}[(dx + dy) % 2])
                else:
                    pewter_rivet(cv, x, y)
            elif rarity == "uncommon":
                # the notch is in the body mask; a steel diamond stud sits in it
                x, y = corner_xy(cv, 6, 6, fx, fy, 3, 3)
                for (dx, dy) in ((1, -1), (0, 0), (1, 0), (2, 0), (1, 1), (-1, 1), (3, 1), (0, 1), (2, 1), (1, 2), (0, 2), (2, 2), (1, 3)):
                    cv.put(x + dx, y + dy, "N1")
                cv.put(x + 1, y, spec)
                cv.put(x + 0, y + 1, light)
                cv.put(x + 1, y + 1, light)
                cv.put(x + 2, y + 1, mid)
                cv.put(x + 1, y + 2, dark)
            elif rarity == "rare":
                lit_stamp(cv, CORNER_ART["rare"], ramp, fx, fy)
                x, y = corner_xy(cv, 3, 3, fx, fy, 4, 4)
                gem(cv, x, y, "A2", "A1", "A3")
            elif rarity == "boss":
                claw = ("H3", "F5", "H5", glint) if not lit else ("H4", "H5", "H6", "H6")
                claw_stamp(cv, fx, fy, claw, ("F3", glint))
            elif rarity == "boon":
                lit_stamp(cv, CORNER_ART["boon"], ("L1", "L2", "L3", None), fx, fy)
                x, y = corner_xy(cv, 9, 9, fx, fy)
                plus(cv, x, y, "N8", "L1")
            elif rarity == "curse":
                map_stamp(cv, CURSE_CORNER, fx, fy, {"K": "N1", "x": "F4" if lit else "F3", "t": mid})


def lit_outline(cv, k="N8"):
    """A 1 px Candle outline around everything opaque (the lit state)."""
    pts = []
    for y in range(cv.h):
        for x in range(cv.w):
            if cv.at(x, y) is not None:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if cv.at(x + dx, y + dy) not in (None, k):
                    pts.append((x, y))
                    break
    for (x, y) in pts:
        cv.put(x, y, k)


def card_frame(rarity, lit=False):
    ramp = TRIMS_LIT[rarity] if lit else TRIMS[rarity]
    notch = 4 if rarity == "uncommon" else 0
    if rarity == "disabled":
        cv = card_body(ramp, face="N7", face_shadow="N6")
    elif rarity == "boss":
        cv = card_body(ramp, pinstripe="F3")
    else:
        cv = card_body(ramp, notch=notch)
    card_corners(cv, rarity, ramp, lit)
    if lit:
        lit_outline(cv)
    name = "card-%s_%s" % (rarity, "lit" if lit else "normal")
    m = CARD_MARGIN
    return frame_out(cv, name, (m, m, m, m))


# ----------------------------------------------------------------- buttons

# Button faces per style and state: (outline, face, top light, bottom shade,
# lip, nail ramp (shadow, body, light, spec)). Plain buttons are dark oak
# with brass nails; primary (the call to action) is a brass plate with dark
# nails; danger is red lacquer with iron nails.
BUTTONS = {
    ("btn", "normal"): ("N1", "W2", "W4", "W1", "H1", ("H3", "F5", "H5", "F6")),
    ("btn", "hover"): ("N1", "W3", "W5", "W2", "H1", ("H4", "H5", "F6", "H6")),
    ("btn", "pressed"): ("N1", "W2", "W3", "W1", "H1", ("H2", "H3", "H4", "F5")),
    ("btn", "disabled"): ("N1", "N3", "N4", "N2", "N2", ("N2", "N4", "N4", "N5")),
    ("btn-primary", "normal"): ("N1", "H4", "H5", "H3", "H2", ("W1", "W2", "W3", "W4")),
    ("btn-primary", "hover"): ("N1", "H5", "H6", "H4", "H3", ("W1", "W2", "W3", "W4")),
    ("btn-primary", "pressed"): ("N1", "H3", "H4", "H2", "H1", ("H1", "W1", "W2", "W3")),
    ("btn-danger", "normal"): ("N1", "F2", "F3", "F1", "F1", ("N3", "N5", "N6", "N7")),
    ("btn-danger", "hover"): ("N1", "F3", "F4", "F2", "F1", ("N4", "N6", "N7", "N8")),
    ("btn-danger", "pressed"): ("N1", "F1", "F2", "F1", "N1", ("N2", "N4", "N5", "N6")),
}
# Grain colour per style and state: dark oak streaks on the plank, brushing
# on the brass plate (one step down its ramp) and darker lacquer strokes on
# the red. Disabled buttons have no grain.
BTN_GRAIN_KEY = {
    ("btn", "normal"): "W1", ("btn", "hover"): "W2", ("btn", "pressed"): "W1",
    ("btn-primary", "normal"): "H3", ("btn-primary", "hover"): "H4", ("btn-primary", "pressed"): "H2",
    ("btn-danger", "normal"): "F1", ("btn-danger", "hover"): "F2", ("btn-danger", "pressed"): "H1",
}
BTN_W = 96
BTN_H = 24
BTN_MARGIN = 6
# Grain streaks in the 84 px tile between the margins: (row, start,
# length). Rows count from the face top ("t") or face bottom ("b"); a streak
# may run over the tile seam and wraps, so the repeat has no visible joint.
# The tile is wide (84 px) and the streaks differ in length and spacing, so
# a long button reads as one board, not a dashed line.
BTN_GRAIN = (
    ("t", 2, 4, 9), ("t", 2, 27, 5), ("t", 2, 52, 12),
    ("t", 3, 16, 6), ("t", 3, 68, 7),
    ("b", 1, 9, 7), ("b", 1, 40, 10), ("b", 1, 71, 4),
    ("b", 2, 25, 5), ("b", 2, 58, 8),
)


def nail(cv, x, y, ramp):
    """A 2x2 nail head lit from the top (art bible 4.6): the ramp's spec
    step on both top pixels, its shadow step on both bottom ones."""
    sh, body, li, sp = ramp
    cv.put(x, y, sp)
    cv.put(x + 1, y, sp)
    cv.put(x, y + 1, sh)
    cv.put(x + 1, y + 1, sh)


def button(style, state):
    """96x24, margin 6: a plank sign held by four nail heads, lit from the
    top, with a 2 px lip (its thickness) under the face; pressed drops the
    face 1 px onto a 1 px lip. Hover lightens the wood and lines the inside
    of the Ink outline with Candle (the Ink edge stays, so a hovered button
    keeps its edge on parchment and on the brass Primary face). Every style
    carries a material: dark-oak grain on the plank, brushing on the brass
    plate, lacquer strokes on the red. The 84 px centre tiles along long
    buttons, so its grain (BTN_GRAIN) is irregular and wraps over the seam.
    Corners are chamfered 2 px."""
    outline, face, light, shade, lip, nails = BUTTONS[(style, state)]
    w, h = BTN_W, BTN_H
    cv = Cv(w, h)
    pressed = state == "pressed"
    hover = state == "hover"
    top = 2 if pressed else 1
    lip_rows = 1 if pressed else 2
    face_bottom = h - 2 - lip_rows  # last face row
    cv.rect(0, 0, w, h, outline)
    if pressed:
        cv.hline(1, w - 2, 1, "N1")
    cv.rect(1, top, w - 2, face_bottom - top + 1, face)
    cv.hline(1, w - 2, top, light)
    cv.vline(1, top + 1, face_bottom, light if state != "disabled" else face)
    cv.vline(w - 2, top + 1, face_bottom, shade)
    cv.hline(1, w - 2, face_bottom, shade)
    for i in range(lip_rows):
        cv.hline(1, w - 2, face_bottom + 1 + i, lip if i == lip_rows - 1 else shade)
    if hover:
        # Candle on the inner ring, the face's own light one row in
        cv.hline(2, w - 3, top + 1, light)
        cv.vline(2, top + 2, face_bottom, light)
        cv.hline(1, w - 2, top, "N8")
        cv.vline(1, top, h - 2, "N8")
        cv.vline(w - 2, top, h - 2, "N8")
        cv.hline(1, w - 2, h - 2, "N8")
    # grain streaks in the margin rows, wrapping inside the tiled centre
    grain = BTN_GRAIN_KEY.get((style, state))
    if grain:
        m = BTN_MARGIN
        span = w - 2 * m
        for (edge, off, start, length) in BTN_GRAIN:
            y = top + off if edge == "t" else face_bottom - off
            for i in range(length):
                cv.put(m + (start + i) % span, y, grain)
    # nail heads in the four corners, wholly inside the 6 px margins so a
    # short button never splits one across the tiled centre band
    for (x, y) in ((3, top + 2), (w - 5, top + 2), (3, face_bottom - 2), (w - 5, face_bottom - 2)):
        nail(cv, x, y, nails)
    chamfer(cv)
    name = "%s_%s" % (style, state)
    m = BTN_MARGIN
    return frame_out(cv, name, (m, m, m, m))


def focus_ring():
    """24x24, margin 6, drawn 2 px outside the control (expand margin 2):
    an Ink line, a 2 px band (Candle outside, Hearth 3 inside) and an Ink
    line inside, so the ring is bounded by Ink on both sides. Candle is the
    Interactable colour (art bible 4.3), so the outer line stays a light
    line on every background, Gold rare frames and the primary plank
    included; Hearth 3 is 3.8:1 on Straw parchment. No Gold or Spark, so it
    never makes the natural 20 trio. The outside corners are chamfered and
    carry a Candle glint."""
    w = h = 24
    cv = Cv(w, h)
    for y in range(h):
        for x in range(w):
            d, sides = depth_side(x, y, w, h)
            k = {0: "N1", 1: "N8", 2: "H3", 3: "N1"}.get(d)
            cv.put(x, y, k)
    for fx in (False, True):
        for fy in (False, True):
            X = (lambda x: w - 1 - x) if fx else (lambda x: x)
            Y = (lambda y: h - 1 - y) if fy else (lambda y: y)
            cv.put(X(0), Y(0), None)
            cv.put(X(1), Y(0), "N1")
            cv.put(X(0), Y(1), "N1")
            cv.put(X(1), Y(1), "N8")
    return frame_out(cv, "focus-ring_normal", (6, 6, 6, 6))


# -------------------------------------------------------------------- tabs

def tab(state):
    """24x24, margin 6: a tab with its bottom open. Selected is a lit oak
    plank with brass caps on the top corners; normal (unselected) sits back
    in Char; hover is Dark oak; disabled Umbra. State names match the
    buttons' (art bible 8.4); UiKit keeps the old hovered and unselected
    names as aliases."""
    face, light, edge = {
        "selected": ("W3", "W5", "W2"),
        "normal": ("W1", "W2", "H1"),
        "hover": ("W2", "W4", "W1"),
        "disabled": ("N3", "N4", "N2"),
    }[state]
    w = h = 24
    cv = Cv(w, h)
    cv.rect(0, 0, w, h, "N1")
    cv.rect(1, 1, w - 2, h - 1, face)
    cv.hline(1, w - 2, 1, light)
    cv.vline(1, 2, h - 1, light if state == "selected" else face)
    cv.vline(w - 2, 2, h - 1, edge)
    if state == "selected":
        cv.hline(2, w - 3, 2, "W4")
        for x in (2, w - 4):
            rivet(cv, x, 2)
    else:
        cv.hline(1, w - 2, h - 1, "N1")
    for X in (lambda x: x, lambda x: w - 1 - x):
        for (x, y) in ((0, 0), (1, 0), (0, 1)):
            cv.put(X(x), y, None)
        cv.put(X(1), 1, "N1")
    return frame_out(cv, "tab_%s" % state, (6, 6, 6, 6))


# ------------------------------------------------------------------ ribbon

# Ribbon cloths: (crest, body, underside, top stitch, bottom stitch, tail
# shadow, tail light, weave). Blood for Spoils and boss rewards; Hearthlight
# (Hearth 2 cloth, Hearth 3 crest, Hearth 4 seam) for Level up and other good
# news, so red keeps meaning harm (art bible 4.1: Blood is the HP bar). Straw
# text is 6.8:1 on Blood and 7.7:1 on Hearth 2.
RIBBONS = {
    "normal": ("F3", "F2", "F1", "F5", "H3", "F1", "F2", "F1"),
    "hearth": ("H3", "H2", "H1", "H4", "H4", "H1", "H2", "H1"),
}
# Weave dashes in the band's 56 px tiled centre: (x offset in the tile,
# row from the band top, length). Irregular so the cloth has no rhythm; every
# row sits in the 9-slice's vertically tiled rows or the plain body below
# them, never on a stitch row.
RIBBON_WEAVE = ((3, 7, 3), (17, 12, 2), (29, 8, 3), (41, 14, 2), (50, 10, 3), (9, 15, 2), (36, 11, 2))
RIBBON_W, RIBBON_H = 96, 40
# 9-slice margins: the stitches, crest and rod caps sit in the top 8 rows;
# the lower stitch, underside and the swallowtails in the bottom 18; rows 8
# to 21 are plain cloth and tile when a big heading makes the ribbon taller.
RIBBON_MARGINS = (20, 8, 20, 18)


def ribbon(kind="normal"):
    """96x40, margins l20 t8 r20 b18: the header banner. A cloth band (rows
    3 to 32) lit from the top, a crest two rows deep and an underside two
    rows deep, with running stitches on rows 6 and 29: 22 clear rows
    between them, so a one-line heading sits wholly between the stitches
    with room to spare (UiThemeBuilder.ribbon_content sets the label's
    margins from the font). A sparse weave, the cloth darkening where it
    wraps each brass rod, and swallowtail ends folded behind the band and
    hanging below it, with Ink fold shadows. Everything that is not plain
    cloth sits in the fixed margins, so the band can grow for a bigger
    heading without repeating a stitch, a rod cap or a tail."""
    crest, body, under, st_top, st_bot, tail_sh, tail_li, weave = RIBBONS[kind]
    w, h = RIBBON_W, RIBBON_H
    ml, mt, mr, mb = RIBBON_MARGINS
    cv = Cv(w, h)
    band_top, band_bot = 3, 32
    tail_top, tail_bot = h - mb, h - 2      # rows 22 to 38, all in the bottom margin
    notch_y = (tail_top + tail_bot) // 2
    # tails: behind the band and lower, notched ends
    for side in (0, 1):
        tail = Cv(22, h)
        mask = blank_mask(22, h)
        for y in range(tail_top, tail_bot + 1):
            for x in range(0, 20):
                notch = abs(y - notch_y) < (6 - x) if x < 6 else False
                mask[y][x] = not notch
        lit_fill(tail, mask, (tail_sh, tail_sh, tail_li, None))
        # the fold: an Ink wedge where the tail tucks behind the band
        for y in range(band_bot - 1, tail_bot):
            tail.put(19, y, "N1")
            tail.put(18, y, "N1" if y > band_bot + 1 else tail.at(18, y))
        if side == 1:
            tail = tail.flip_h()
            cv.paste(tail, w - 22, 0)
        else:
            cv.paste(tail, 0, 0)
    # the band
    bx0, bx1 = 10, w - 11
    for y in range(band_top, band_bot + 1):
        for x in range(bx0, bx1 + 1):
            if y in (band_top, band_bot) or x in (bx0, bx1):
                k = "N1"
            elif y <= band_top + 2:
                k = crest
            elif y >= band_bot - 2:
                k = under
            else:
                k = body
            cv.put(x, y, k)
    # running stitches just inside the top and bottom: three on, one off,
    # in phase with the 56 px tile so the seam never doubles a gap
    for x in range(bx0 + 2, bx1 - 1):
        if (x - ml) % 4 != 3:
            cv.put(x, band_top + 3, st_top)
            cv.put(x, band_bot - 3, st_bot)
    # the weave, in the tiled centre only
    for (u, row, n) in RIBBON_WEAVE:
        for i in range(n):
            x = ml + (u + i) % (w - ml - mr)
            if cv.at(x, band_top + row) == body:
                cv.put(x, band_top + row, weave)
    # the cloth darkens where it wraps each rod
    for x in (bx0 + 1, bx1 - 1):
        for y in range(band_top + 1, band_bot):
            if cv.at(x, y) in (crest, body, st_top, st_bot):
                cv.put(x, y, under)
    # brass rods the cloth hangs from, with a domed cap at each end: Gold
    # down to the tiled rows' end, Hearth 3 in the bottom margin
    for x0 in (bx0 - 1, bx1 - 1):
        for y in range(band_top - 2, band_bot + 3):
            for dx in range(3):
                cv.put(x0 + dx, y, "N1")
        for y in range(band_top - 1, band_bot + 2):
            cv.put(x0 + 1, y, "F5" if y < h - mb else "H3")
        cv.put(x0 + 1, band_top - 1, "F6")
        cv.put(x0 + 1, band_bot + 1, "H3")
    name = "ribbon_normal" if kind == "normal" else "ribbon_%s" % kind
    return frame_out(cv, name, RIBBON_MARGINS)


# ------------------------------------------------------------------ keycap

def keycap():
    """12x12, margins 4: the key hint keycap (critic r2: replaces the
    rounded, anti-aliased boxes). Ink outline with the kit's 2-step
    chamfer, an Ash top rail, a Dusk face and the key's front edge below it
    (Umbra, then a Soot lip), lit from the top. The 4 px margins keep the
    rail, the chamfers and the front edge fixed while the face tiles, so one
    piece makes every width (a letter, Enter, Space) and the taller caps the
    bigger text sizes need. KeyCap dims it by modulate on dark strips."""
    w = h = 12
    cv = Cv(w, h)
    cv.rect(0, 0, w, h, "N1")
    cv.rect(1, 1, w - 2, h - 2, "N4")
    cv.hline(1, w - 2, 1, "N5")
    cv.hline(1, w - 2, h - 3, "N3")
    cv.hline(1, w - 2, h - 2, "N2")
    chamfer(cv)
    return frame_out(cv, "keycap_normal", (4, 4, 4, 4))


# ----------------------------------------------------------------- divider

def divider():
    """48x7, margins l10 r10: a carved groove (Ink over a Honey lit lip)
    with brass diamond finials at both ends. Vertical is the same turned."""
    w, h = 48, 7
    cv = Cv(w, h)
    cv.hline(4, w - 5, 2, "N1")
    cv.hline(4, w - 5, 3, "W2")
    cv.hline(4, w - 5, 4, "W4")
    for side in (0, 1):
        cx = 3 if side == 0 else w - 4
        for (dx, dy) in ((0, 0), (-1, 1), (0, 1), (1, 1), (-2, 2), (-1, 2), (0, 2), (1, 2), (2, 2),
                         (-3, 3), (-2, 3), (-1, 3), (0, 3), (1, 3), (2, 3), (3, 3), (-2, 4), (-1, 4),
                         (0, 4), (1, 4), (2, 4), (-1, 5), (0, 5), (1, 5), (0, 6)):
            cv.put(cx + dx, dy, "N1")
        for (dx, dy) in ((0, 1), (-1, 2), (0, 2), (1, 2), (-2, 3), (-1, 3), (0, 3), (1, 3), (2, 3),
                         (-1, 4), (0, 4), (1, 4), (0, 5)):
            cv.put(cx + dx, dy, "F5")
        cv.put(cx, 2, "F6")
        cv.put(cx - 1, 3, "F6")
        cv.put(cx + 1, 4, "H3")
        cv.put(cx, 5, "H3")
    frame_out(cv, "divider_h", (10, 0, 10, 0))
    # vertical: transpose
    v = Cv(h, w)
    for y in range(w):
        for x in range(h):
            v.put(x, y, cv.at(y, h - 1 - x))
    # relight the groove for a vertical cut: Ink on the left, lit on the right
    return frame_out(v, "divider_v", (0, 10, 0, 10))


# ------------------------------------------------------------------ scroll

def scroll_track():
    """6x16, margins l2 t3 r2 b3: a recessed groove for scroll bars (Ink
    walls, a Soot bed with its shadow on the left and top). The side margins
    leave a 2 px centre so the slice never has an empty middle."""
    w, h = 6, 16
    cv = Cv(w, h, "N1")
    cv.rect(1, 1, w - 2, h - 2, "N2")
    cv.vline(1, 1, h - 2, "N1")
    cv.vline(w - 2, 1, h - 2, "N3")
    frame_out(cv, "scroll-track_v", (2, 3, 2, 3))
    return frame_out(transpose(cv), "scroll-track_h", (3, 2, 3, 2))


def transpose(cv):
    t = Cv(cv.h, cv.w)
    for y in range(cv.w):
        for x in range(cv.h):
            t.put(x, y, cv.at(y, x))
    return t


def scroll_grabber(state):
    """6x16, margins l2 t4 r2 b4: an oak handle with brass bands at both
    ends (hover: lighter oak; held: brass)."""
    face, light, dark = {"normal": ("W3", "W4", "W2"), "hover": ("W4", "W5", "W3"),
                         "pressed": ("F5", "F6", "H3")}[state]
    w, h = 6, 16
    cv = Cv(w, h, "N1")
    cv.rect(1, 1, w - 2, h - 2, face)
    cv.vline(1, 1, h - 2, light)
    cv.vline(w - 2, 1, h - 2, dark)
    for y in (2, h - 4):
        cv.hline(1, w - 2, y, "F5" if state != "pressed" else "F6")
        cv.hline(1, w - 2, y + 1, "H3")
    for (x, y) in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        cv.put(x, y, None)
    frame_out(cv, "scroll-grabber_v-%s" % state, (2, 4, 2, 4))
    return frame_out(transpose(cv), "scroll-grabber_h-%s" % state, (4, 2, 4, 2))


# ------------------------------------------------------------------ slider

def slider_track(filled):
    """16x8, margins 3: an Ink groove with a Soot bed; filled is a Gold run
    with a Spark crest."""
    w, h = 16, 8
    cv = Cv(w, h)
    cv.rect(0, 1, w, h - 2, "N1")
    if filled:
        cv.rect(1, 2, w - 2, h - 4, "F5")
        cv.hline(1, w - 2, 2, "F6")
        cv.hline(1, w - 2, h - 3, "H3")
    else:
        cv.rect(1, 2, w - 2, h - 4, "N2")
        cv.hline(1, w - 2, 2, "N1")
        cv.hline(1, w - 2, h - 3, "N3")
    cv.put(0, 1, None)
    cv.put(w - 1, 1, None)
    cv.put(0, h - 2, None)
    cv.put(w - 1, h - 2, None)
    return frame_out(cv, "slider-%s_normal" % ("fill" if filled else "track"), (3, 3, 3, 3))


def knob(state):
    """13x13 brass knob (slider grabber): a domed boss with a notch line;
    hover adds a Candle ring (and trades its Spark glint for Hearth 6, so
    the knob never shows the natural 20 trio), disabled is Ash."""
    w = h = 13
    cv = Cv(w, h)
    mask = blank_mask(w, h)
    for y in range(h):
        for x in range(w):
            dx, dy = x - 6, y - 6
            mask[y][x] = dx * dx + dy * dy <= 30 if state != "hover" else dx * dx + dy * dy <= 30
    ramp = BRASS if state == "normal" else (("H3", "F5", "H5", "H6") if state == "hover" else ("N4", "N5", "N6", "N7"))
    inner = [[mask[y][x] and (x - 6) ** 2 + (y - 6) ** 2 <= 20 for x in range(w)] for y in range(h)]
    lit_fill(cv, mask, ramp)
    # the domed centre and the notch
    cv.put(6, 3, "N1")
    cv.put(6, 4, "N1")
    cv.put(4, 4, ramp[3])
    if state == "hover":
        for y in range(h):
            for x in range(w):
                if cv.at(x, y) == "N1" and ((x - 6) ** 2 + (y - 6) ** 2) >= 25:
                    cv.put(x, y, "N8")
        lit_outline(cv, "N1")
    return widget_out(cv, "knob_%s" % state)


# ----------------------------------------------------------------- toggles

def check(on, disabled=False):
    """14x14 check box: a brass-rimmed well; on adds a Spark tick with an
    Ink outline."""
    w = h = 14
    cv = Cv(w, h)
    rim = ("H3", "F5", "H5", "F6") if not disabled else ("N4", "N5", "N6", "N6")
    mask = blank_mask(w, h)
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            mask[y][x] = True
    mask[1][1] = mask[1][w - 2] = mask[h - 2][1] = mask[h - 2][w - 2] = False
    lit_fill(cv, mask, rim)
    cv.rect(3, 3, w - 6, h - 6, "N1")
    cv.rect(4, 4, w - 8, h - 8, "N2" if not disabled else "N3")
    cv.hline(4, w - 5, 4, "N1")
    if on:
        tick = ((4, 7), (5, 8), (6, 9), (7, 8), (8, 7), (9, 6), (10, 5), (11, 4))
        k = "F6" if not disabled else "N6"
        k2 = "F5" if not disabled else "N5"
        for (x, y) in tick:
            for (dx, dy) in ((0, -1), (0, 1), (-1, 0), (1, 0)):
                if cv.at(x + dx, y + dy) not in (k, k2):
                    cv.put(x + dx, y + dy, "N1")
        for (x, y) in tick:
            cv.put(x, y, k)
            if cv.at(x, y + 1) == "N1" and y + 1 < 10:
                pass
        for (x, y) in tick[:3]:
            cv.put(x, y - 1, k2) if cv.at(x, y - 1) == "N1" and y - 1 > 4 else None
    name = "check_%s%s" % ("on" if on else "off", "-disabled" if disabled else "")
    return widget_out(cv, name)


# A 12 px circle (row widths), whose outline steps 4, 2, 1, 1 per octant.
RADIO_ROWS = (4, 8, 10, 10, 12, 12, 12, 12, 10, 10, 8, 4)


def erode4(mask):
    """Pixels whose four neighbours are all in [mask]."""
    h, w = len(mask), len(mask[0])

    def m(x, y):
        return 0 <= x < w and 0 <= y < h and mask[y][x]

    return [[m(x, y) and m(x + 1, y) and m(x - 1, y) and m(x, y + 1) and m(x, y - 1) for x in range(w)] for y in range(h)]


def radio(on, disabled=False):
    """14x14 radio: a 12 px circle centred on the canvas. Rings from the
    outside in: Ink outline, a uniform 1 px brass band (Gold, with a Spark
    arc on the upper left and a Hearth 3 arc on the lower right), an Ink
    line and a clean 6 px Soot well. On sets a 4 px Spark pip in the well."""
    w = h = 14
    cv = Cv(w, h)
    outer = blank_mask(w, h)
    for i, n in enumerate(RADIO_ROWS):
        x0 = (w - n) // 2
        for x in range(x0, x0 + n):
            outer[i + 1][x] = True
    band = erode4(outer)
    line = erode4(band)
    well = erode4(line)
    if disabled:
        body, hi, lo, bed, pip, pip_lo = "N5", "N6", "N4", "N3", "N6", "N5"
    else:
        body, hi, lo, bed, pip, pip_lo = "F5", "F6", "H3", "N2", "F6", "F5"
    for y in range(h):
        for x in range(w):
            if well[y][x]:
                k = bed
            elif line[y][x]:
                k = "N1"
            elif band[y][x]:
                # light from the upper left, shade on the lower right
                u = (x - 6.5) + (y - 6.5)
                k = hi if u < -4 else (lo if u > 4 else body)
            elif outer[y][x]:
                k = "N1"
            else:
                continue
            cv.put(x, y, k)
    if on:
        for (x, y) in ((6, 5), (7, 5), (5, 6), (6, 6), (7, 6), (8, 6), (5, 7), (6, 7), (7, 7), (8, 7), (6, 8), (7, 8)):
            cv.put(x, y, pip)
        for (x, y) in ((8, 7), (7, 8)):
            cv.put(x, y, pip_lo)
    name = "radio_%s%s" % ("on" if on else "off", "-disabled" if disabled else "")
    return widget_out(cv, name)


def switch(on, disabled=False):
    """24x12 switch for CheckButton: an Ink slot with a plain domed knob,
    left (off, Umbra slot, a hollow ring mark) or right (on, Gold-lit slot,
    a bar mark): the knob's side and the mark, not only the colour, say on
    or off. The knob carries no grip lines, so "on" never reads as "I II"."""
    w, h = 24, 12
    cv = Cv(w, h)
    slot_mask = blank_mask(w, h)
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            slot_mask[y][x] = True
    for (x, y) in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
        slot_mask[y][x] = False
    mask_outline(cv, slot_mask)
    for y in range(2, h - 2):
        for x in range(2, w - 2):
            if slot_mask[y][x]:
                cv.put(x, y, ("H2" if on else "N3") if not disabled else "N2")
    cv.hline(2, w - 3, 2, ("W1" if on else "N2") if not disabled else "N1")
    # the mark on the empty side
    if on:
        for y in range(4, 8):
            cv.put(6, y, "F6" if not disabled else "N5")
    else:
        for (x, y) in ((16, 4), (17, 4), (15, 5), (18, 5), (15, 6), (18, 6), (16, 7), (17, 7)):
            cv.put(x, y, "N6" if not disabled else "N4")
    # the knob
    kx = 12 if on else 1
    km = blank_mask(w, h)
    for y in range(0, h):
        for x in range(kx, kx + 11):
            km[y][x] = True
    for (x, y) in ((kx, 0), (kx + 10, 0), (kx, h - 1), (kx + 10, h - 1)):
        km[y][x] = False
    k = Cv(w, h)
    ramp = (BRASS if on else ("N4", "N5", "N6", "N7")) if not disabled else ("N3", "N4", "N5", "N5")
    lit_fill(k, km, ramp)
    cv.paste(k, 0, 0)
    name = "switch_%s%s" % ("on" if on else "off", "-disabled" if disabled else "")
    return widget_out(cv, name)


def arrow():
    """9x6 down chevron for option buttons: Straw with an Ink outline."""
    w, h = 9, 6
    cv = Cv(w, h)
    mask = blank_mask(w, h)
    for row in range(5):
        for x in range(row, w - row):
            mask[row][x] = True
    mask[5][4] = True
    lit_fill(cv, mask, ("W5", "W6", "W6", "N8"))
    for row in range(4):
        for x in range(row + 1, w - row - 1):
            cv.put(x, row + 1, "W6") if 0 < row + 1 < 5 and cv.at(x, row + 1) != "N1" else None
    return widget_out(cv, "arrow_down")


def menu_hover():
    """12x12, margins 4: the hovered row of a drop-down list: Dark oak with
    a Gold marker on its left edge."""
    w = h = 12
    cv = Cv(w, h, "W2")
    cv.hline(0, w - 1, 0, "W3")
    cv.hline(0, w - 1, h - 1, "W1")
    cv.vline(0, 0, h - 1, "F5")
    cv.vline(1, 0, h - 1, "H3")
    return frame_out(cv, "menu-hover_normal", (4, 4, 4, 4))


# -------------------------------------------------------------------- bars

def bar(kind):
    """24x10 frame and fill, margins l4 t2 r4 b2. The frame is an oak rail
    with brass end caps around a trough; the fill has the same insets left
    transparent, so a ProgressBar shows it inside the trough."""
    trough, fill, crest, under = {
        "hp": ("F1", "F2", "F3", "F2"),
        "mana": ("C1", "C4", "C5", "C3"),
        "xp": ("N2", "W5", "W6", "W4"),
    }[kind]
    w, h = 24, 10
    cv = Cv(w, h)
    cv.rect(0, 0, w, h, "N1")
    cv.hline(2, w - 3, 1, "W4")
    cv.rect(2, 2, w - 4, h - 4, trough)
    cv.hline(2, w - 3, 2, "N1" if kind != "xp" else "N1")
    cv.hline(2, w - 3, h - 2, "W1")
    for side in (0, 1):
        x0 = 1 if side == 0 else w - 3
        for y in range(1, h - 1):
            cv.put(x0, y, "F5" if y < h // 2 else "H3")
            cv.put(x0 + 1, y, "H4" if y < h // 2 else "H2")
        cv.put(x0, 1, "F6")
    for (x, y) in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        cv.put(x, y, None)
    frame_out(cv, "bar-frame_%s" % kind, (4, 2, 4, 2))
    f = Cv(w, h)
    f.rect(3, 3, w - 6, h - 5, fill)
    f.hline(3, w - 4, 3, crest)
    f.hline(3, w - 4, h - 3, under)
    return frame_out(f, "bar-fill_%s" % kind, (4, 2, 4, 2))


def bar_xp_line():
    """24x4, margins l2 t1 r2 b1: art bible 7's XP bar, a 2 px Honey line in
    an Ink sleeve over a Soot trough. The fill is the Honey line with a
    Straw top edge; the frame is the empty sleeve."""
    w, h = 24, 4
    cv = Cv(w, h, "N1")
    cv.hline(1, w - 2, 1, "N2")
    cv.hline(1, w - 2, 2, "N2")
    cv.put(0, 0, None)
    cv.put(w - 1, 0, None)
    cv.put(0, h - 1, None)
    cv.put(w - 1, h - 1, None)
    frame_out(cv, "bar-frame_xp-line", (2, 1, 2, 1))
    f = Cv(w, h)
    f.hline(1, w - 2, 1, "W6")
    f.hline(1, w - 2, 2, "W5")
    return frame_out(f, "bar-fill_xp-line", (2, 1, 2, 1))


def divider_knot():
    """15x7 centre ornament for a divider: a brass lozenge with an Ink nail
    hole between two small brass studs, over the same carved groove as the divider, so
    it sits in the middle of a rule (UiKit.divider)."""
    w, h = 15, 7
    cv = Cv(w, h)
    cv.hline(0, w - 1, 2, "N1")
    cv.hline(0, w - 1, 3, "W2")
    cv.hline(0, w - 1, 4, "W4")
    cx = 7
    for dy in range(7):
        r = 3 - abs(dy - 3)
        for dx in range(-r, r + 1):
            cv.put(cx + dx, dy, "N1")
    for dy in range(1, 6):
        r = 2 - abs(dy - 3)
        for dx in range(-r, r + 1):
            cv.put(cx + dx, dy, "F5")
    cv.put(cx, 1, "F6")
    cv.put(cx - 1, 2, "H5")
    cv.put(cx + 1, 4, "H3")
    cv.put(cx, 5, "H3")
    cv.put(cx, 3, "N1")
    for bx in (2, w - 3):
        for dy in range(1, 6):
            r = 2 - abs(dy - 3)
            for dx in range(-r, r + 1):
                cv.put(bx + dx, dy, "N1")
        for (dx, dy, k) in ((0, 2, "F6"), (-1, 3, "F5"), (0, 3, "F5"), (1, 3, "H3"), (0, 4, "H3")):
            cv.put(bx + dx, dy, k)
    return widget_out(cv, "divider-knot")


# -------------------------------------------------------------------- felt

def felt_nap(period, seed, coverage=0.03):
    """Nap strokes for a [period] px square tile: (u, v, horizontal, deep)
    for 2 px strokes about [coverage] of the tile, none touching another
    (even across the wrap), so each reads as one deliberate tuft."""
    rng = np.random.default_rng(seed)
    want = int(round(period * period * coverage / 2))
    taken = set()
    out = []
    tries = 0
    while len(out) < want and tries < 5000:
        tries += 1
        u, v = int(rng.integers(0, period)), int(rng.integers(0, period))
        horiz = bool(rng.random() < 0.6)
        cells = [(u, v), ((u + 1) % period, v)] if horiz else [(u, v), (u, (v + 1) % period)]
        halo = {((cx + dx) % period, (cy + dy) % period) for (cx, cy) in cells for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
        if halo & taken:
            continue
        taken |= set(cells)
        out.append((u, v, horiz, bool(rng.random() < 0.4)))
    return out


def felt(kind):
    """64x64, margin 12: a dice tray. A low oak rim with brass corner caps
    around a felt bed; the felt has a fine nap (a sparse woven tick) and
    the rim's shadow on its top edge. Velvet for Ysolde's table (her accent
    ramp), Moss for a plain gaming table."""
    base, nap, deep, lit_ = {
        "velvet": ("V2", "V3", "V1", "V4"),
        "moss": ("L1", "L2", "N2", "L2"),
    }[kind]
    w = h = 64
    m = 12
    layers = {
        0: {"*": "N1"},
        1: {"t": "W5", "l": "W4", "r": "W2", "b": "W1"},
        4: {"t": "W1", "l": "W2", "r": "W2", "b": "W4"},
        5: {"*": "N1"},
        6: {"t": deep, "l": deep, "r": base, "b": base},
        7: {"t": deep, "l": base, "r": base, "b": base},
    }
    cv = oak_frame(w, h, m, 41, layers, base, grain_rows=(2, 3), board_rows=(2, 3), flecks=False)
    # the nap: short 2 px strokes (lighter tufts and deeper hollows) placed
    # at random but tiling with the 40 px centre, so the bed reads as brushed
    # cloth with no visible lattice
    period = w - 2 * m
    for (u, v, horiz, deep_) in felt_nap(period, 41 if kind == "velvet" else 43):
        for i in range(2):
            uu, vv = (u + i, v) if horiz else (u, v + i)
            for y in range(6, h - 6):
                for x in range(6, w - 6):
                    if (x - m) % period == uu % period and (y - m) % period == vv % period:
                        if cv.at(x, y) == base:
                            cv.put(x, y, deep if deep_ else nap)
    chamfer(cv)
    caps = blank_mask(8, 8)
    for y in range(8):
        for x in range(8):
            caps[y][x] = 1 < x + y < 9 and x < 7 and y < 7
    for fx in (False, True):
        for fy in (False, True):
            mm = flip_mask(caps, fx, fy)
            t = Cv(8, 8)
            # master-palette brass on the velvet (its one accent ramp is V)
            lit_fill(t, mm, ("F4", "F5", "F6", None) if kind == "velvet" else BRASS)
            cv.paste(t, w - 8 if fx else 0, h - 8 if fy else 0)
    return frame_out(cv, "felt_%s" % kind, (m, m, m, m))


# ------------------------------------------------------------------ preview

def nine(img, l, t, r, b, W, H):
    """Emulates a StyleBoxTexture 9-slice with tiled edges and centre."""
    src = np.array(img)
    sh, sw = src.shape[:2]
    out = np.zeros((H, W, 4), np.uint8)
    xs = []
    for X in range(W):
        if X < l:
            xs.append(X)
        elif X >= W - r:
            xs.append(sw - (W - X))
        else:
            xs.append(l + (X - l) % (sw - l - r))
    ys = []
    for Y in range(H):
        if Y < t:
            ys.append(Y)
        elif Y >= H - b:
            ys.append(sh - (H - Y))
        else:
            ys.append(t + (Y - t) % (sh - t - b))
    out[:, :] = src[np.ix_(ys, xs)]
    return Image.fromarray(out, "RGBA")


def preview(folder):
    os.makedirs(folder, exist_ok=True)
    bg = (RGB["N3"][0], RGB["N3"][1], RGB["N3"][2], 255)
    sheet = Image.new("RGBA", (640, 360), bg)
    x, y = 8, 8
    row_h = 0
    for name, (fname, l, t, r, b) in SLICES.items():
        folder_in = WIDGETS if (l, t, r, b) == (0, 0, 0, 0) else FRAMES
        img = Image.open(os.path.join(folder_in, fname))
        tw, th = PREVIEW_SIZES.get(name.split("_")[0], (img.width, img.height))
        if (l, t, r, b) != (0, 0, 0, 0):
            tile = nine(img, l, t, r, b, max(tw, l + r + 1), max(th, t + b + 1))
        else:
            tile = img
        if x + tile.width > 632:
            x = 8
            y += row_h + 6
            row_h = 0
        sheet.alpha_composite(tile, (x, y))
        x += tile.width + 6
        row_h = max(row_h, tile.height)
    sheet.save(os.path.join(folder, "kit_1x.png"))
    sheet.resize((1920, 1080), Image.NEAREST).save(os.path.join(folder, "kit_3x.png"))


PREVIEW_SIZES = {
    "panel-oak": (150, 80), "panel-inset": (90, 44), "panel-parchment": (150, 80),
    "panel-tag": (48, 18),
    "card-common": (62, 86), "card-uncommon": (62, 86), "card-rare": (62, 86), "card-boss": (62, 86),
    "card-boon": (62, 86), "card-curse": (62, 86), "card-disabled": (62, 86),
    "btn": (60, 22), "btn-primary": (60, 22), "btn-danger": (60, 22), "focus-ring": (66, 28),
    "tab": (44, 20), "ribbon": (200, 40), "keycap": (30, 12), "divider": (100, 7), "scroll-track": (8, 60),
    "scroll-grabber": (8, 24), "slider-track": (80, 8), "slider-fill": (50, 8),
    "menu-hover": (80, 14), "bar-frame": (96, 10), "bar-fill": (70, 10), "felt": (140, 90),
}


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--preview", default="")
    args = ap.parse_args()
    panel_oak()
    panel_inset()
    panel_parchment()
    panel_parchment_burnt()
    panel_parchment_small()
    panel_tag()
    for r in ("common", "uncommon", "rare", "boss", "boon", "curse"):
        card_frame(r)
        card_frame(r, lit=True)
    card_frame("disabled")
    for style in ("btn", "btn-primary", "btn-danger"):
        for state in ("normal", "hover", "pressed"):
            button(style, state)
    button("btn", "disabled")
    focus_ring()
    for state in ("selected", "normal", "hover", "disabled"):
        tab(state)
    ribbon()
    ribbon("hearth")
    keycap()
    divider()
    scroll_track()
    for state in ("normal", "hover", "pressed"):
        scroll_grabber(state)
    slider_track(False)
    slider_track(True)
    for state in ("normal", "hover", "disabled"):
        knob(state)
    for on in (False, True):
        for dis in (False, True):
            check(on, dis)
            radio(on, dis)
            switch(on, dis)
    arrow()
    menu_hover()
    for kind in ("hp", "mana", "xp"):
        bar(kind)
    bar_xp_line()
    divider_knot()
    felt("velvet")
    felt("moss")
    for name, row in SLICES.items():
        print("%-28s %s margins l%d t%d r%d b%d" % ((name,) + row))
    if args.preview:
        preview(args.preview)
    return 0


if __name__ == "__main__":
    sys.exit(main())
