#!/usr/bin/env python3
"""Paints the neutral oak card (Screens lane, polish round 3, decision 7).

  assets/art/ui/frames/ui_card-oak_normal_56x56.png
  assets/art/ui/frames/ui_card-oak_lit_56x56.png

The card for choices that have no rarity (Hearth comforts, Training stats,
the Ledger of Tales). Same grammar and 9-slice as the kit's rarity cards
(56 x 56, 2 px clear inset for the lit outline, 16 px slices, Straw face with
a Honey shadow under the top and left): Ink outline, a 4 px oak trim lit from
the top (Tan top rail, Oak board with Dark oak grain, Char underside), a
2-step chamfer at every corner and a brass corner plate with a domed rivet,
lit from the top, as on the oak panel. The lit state is one step lighter
with a Candle line outside the Ink; it trades Spark for Hearth 6 so the lit
card never shows the Gold, Spark and Candle trio of a natural 20.

Master palette plus the Hearthlight ramp only, alpha 0 or 255, deterministic.
Run from the repo root:  python3 -I <this file> [--sheet OUT.png]
"""
import argparse
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), *([".."] * 6)))
FRAMES = os.path.join(ROOT, "assets", "art", "ui", "frames")

HEX = {
    "N1": "0E0A12", "N2": "1C1622", "N3": "2E2536", "N4": "463B4F", "N5": "6A5E6E", "N6": "988C94",
    "N7": "CBBFB8", "N8": "F4EDE1", "W1": "3A1F1A", "W2": "5C3324", "W3": "85502F", "W4": "B07444",
    "W5": "D9A066", "W6": "F2CF8C", "F5": "F7A13B", "F6": "FFE27A",
    "H1": "2A140F", "H2": "5E2A12", "H3": "A84A18", "H4": "E07B23", "H5": "FFB54D", "H6": "FFE8B0",
}
RGB = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for k, v in HEX.items()}

CARD = 56
INSET = 2
MARGIN = 16

# Trim per state: rail light (top and left outer row), board, grain, rail
# shadow (bottom outer row), inner lip (top, sides, bottom).
TRIM = {
    False: {"light": "W4", "board": "W3", "grain": "W2", "fleck": "W4", "shadow": "W1",
            "lip_t": "W1", "lip_s": "W2", "lip_b": "W4", "right": "W2"},
    True: {"light": "W5", "board": "W4", "grain": "W3", "fleck": "W5", "shadow": "W2",
           "lip_t": "W2", "lip_s": "W3", "lip_b": "W5", "right": "W3"},
}
# Brass plate (shadow, body, light) and rivet (ring, dome, top, glint).
BRASS = {False: ("H3", "F5", "H5"), True: ("H4", "H5", "H6")}
# Rivet (socket, -, lower half, upper half).
RIVET = {False: ("H2", "F5", "H3", "F6"), True: ("H2", "H5", "H3", "H6")}
RIVET_STAMP = (".DD.", "DRRD", "DSSD", ".DD.")


class Cv:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.p = [[None] * w for _ in range(h)]

    def put(self, x, y, k):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.p[y][x] = k

    def at(self, x, y):
        return self.p[y][x] if 0 <= x < self.w and 0 <= y < self.h else None

    def image(self):
        a = np.zeros((self.h, self.w, 4), np.uint8)
        for y in range(self.h):
            for x in range(self.w):
                k = self.p[y][x]
                if k is not None:
                    a[y, x, :3] = RGB[k]
                    a[y, x, 3] = 255
        return Image.fromarray(a, "RGBA")


def depth(x, y):
    """Chebyshev depth into the card body and the nearest side."""
    lo, hi = INSET, CARD - 1 - INSET
    if not (lo <= x <= hi and lo <= y <= hi):
        return -1, None
    d = {"t": y - lo, "b": hi - y, "l": x - lo, "r": hi - x}
    m = min(d.values())
    # ties resolve top and bottom first, so the corner mitre follows the rails
    for s in ("t", "b", "l", "r"):
        if d[s] == m:
            return m, s
    return m, None


def grain(seed):
    """Dark oak grain dashes on the two board rows of every side. Positions in
    the tiled stretch wrap with its period so the 9-slice tiles seamlessly."""
    rng = np.random.default_rng(seed)
    out = {s: set() for s in "tblr"}
    period = CARD - 2 * MARGIN
    for s in out:
        for row in (2, 3):
            pos = int(rng.integers(0, 4))
            while pos < period:
                n = int(rng.integers(3, 7))
                if rng.random() < 0.6:
                    for i in range(n):
                        out[s].add((MARGIN + (pos + i) % period, row))
                pos += n + int(rng.integers(3, 6))
            for start in (INSET + 4, CARD - MARGIN):
                pos = start + int(rng.integers(0, 3))
                while pos < start + MARGIN - INSET - 6:
                    n = int(rng.integers(2, 4))
                    if rng.random() < 0.6:
                        for i in range(n):
                            out[s].add((pos + i, row))
                    pos += n + int(rng.integers(2, 4))
    return out


def body(lit):
    t = TRIM[lit]
    cv = Cv(CARD, CARD)
    g = grain(5)
    for y in range(CARD):
        for x in range(CARD):
            e, s = depth(x, y)
            if e < 0:
                continue
            along = x if s in "tb" else y
            if e == 0:
                k = "N1"
            elif e == 1:
                k = {"t": t["light"], "l": t["light"], "r": t["right"], "b": t["shadow"]}[s]
            elif e in (2, 3):
                k = t["grain"] if (along, e) in g[s] else t["board"]
            elif e == 4:
                k = {"t": t["lip_t"], "l": t["lip_s"], "r": t["lip_s"], "b": t["lip_b"]}[s]
            elif e == 5:
                k = "N1"
            elif e == 6 and s in "tl":
                k = "W5"
            else:
                k = "W6"
            cv.put(x, y, k)
    # catch-lights on the top board: a few flecks along the upper grain row
    for x in range(MARGIN + 2, CARD - MARGIN, 7):
        if cv.at(x, INSET + 2) == t["board"]:
            cv.put(x, INSET + 2, t["fleck"])
    return cv


def chamfer(cv):
    """2-step chamfer on the outer corners of the body (art bible 3)."""
    lo, hi = INSET, CARD - 1 - INSET
    for fx in (False, True):
        for fy in (False, True):
            def X(v):
                return hi - (v - lo) if fx else v

            def Y(v):
                return hi - (v - lo) if fy else v
            for (x, y) in ((lo, lo), (lo + 1, lo), (lo, lo + 1)):
                cv.put(X(x), Y(y), None)
            cv.put(X(lo + 1), Y(lo + 1), "N1")
            cv.put(X(lo + 2), Y(lo), "N1")
            cv.put(X(lo), Y(lo + 2), "N1")


# The brass corner plate (top-left; mirrored per corner): an L whose 6 px
# arms lie over the trim (its Ink rims are the trim's own outer and inner Ink
# lines), 10 px long, with an Ink end cap. "K" Ink, "b" brass, "." untouched.
PLATE = [
    "KKKKKKKKKK",
    "KbbbbbbbbK",
    "KbbbbbbbbK",
    "KbbbbbbbbK",
    "KbbbbbbbbK",
    "KbbbbKKKKK",
    "KbbbbK....",
    "KbbbbK....",
    "KbbbbK....",
    "KKKKKK....",
]


def plate(cv, lit):
    """A brass plate in every corner, lit from the top after mirroring (the
    light row is always the metal's upper edge, the shadow row its lower
    edge, whichever corner it sits in), and a 2 x 2 rivet in the elbow whose
    top row catches the light (Spark) and bottom row is shaded (Hearth 3)."""
    shadow, metal, light = BRASS[lit]
    ring, dome, top, glint = RIVET[lit]
    h, w = len(PLATE), len(PLATE[0])
    lo, hi = INSET, CARD - 1 - INSET
    for fx in (False, True):
        for fy in (False, True):
            rows = [r[::-1] if fx else r for r in PLATE]
            if fy:
                rows = rows[::-1]
            ox = hi - w + 1 if fx else lo
            oy = hi - h + 1 if fy else lo

            def solid(xx, yy):
                return 0 <= xx < w and 0 <= yy < h and rows[yy][xx] == "b"
            for y in range(h):
                for x in range(w):
                    c = rows[y][x]
                    if c == "K":
                        cv.put(ox + x, oy + y, "N1")
                    elif c == "b":
                        if not solid(x, y - 1):
                            k = light
                        elif not solid(x, y + 1):
                            k = shadow
                        else:
                            k = metal
                        cv.put(ox + x, oy + y, k)
            # the rivet: a 2 x 2 dome in a dark socket on the elbow, always
            # lit from the top (Spark above, Hearth 3 below)
            bx = ox + (w - 5 if fx else 1)
            by = oy + (h - 6 if fy else 2)
            for dy, row in enumerate(RIVET_STAMP):
                for dx, ch in enumerate(row):
                    if ch != ".":
                        cv.put(bx + dx, by + dy, {"D": ring, "R": glint, "S": top}[ch])
    # the chamfer cut stays clear of the plate
    chamfer(cv)


def lit_outline(cv, k="N8"):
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


def card(lit):
    cv = body(lit)
    plate(cv, lit)
    if lit:
        lit_outline(cv)
    return cv


def nine(img, W, H, m=MARGIN):
    src = np.array(img)
    sh, sw = src.shape[:2]
    xs = [X if X < m else (sw - (W - X) if X >= W - m else m + (X - m) % (sw - 2 * m)) for X in range(W)]
    ys = [Y if Y < m else (sh - (H - Y) if Y >= H - m else m + (Y - m) % (sh - 2 * m)) for Y in range(H)]
    return Image.fromarray(src[np.ix_(ys, xs)], "RGBA")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--sheet", default="")
    ap.add_argument("--out", default=FRAMES)
    args = ap.parse_args()
    os.makedirs(args.out, exist_ok=True)
    imgs = {}
    for lit in (False, True):
        name = "ui_card-oak_%s_56x56.png" % ("lit" if lit else "normal")
        img = card(lit).image()
        img.save(os.path.join(args.out, name))
        imgs[lit] = img
        print(name)
    if args.sheet:
        bg = (RGB["N2"][0], RGB["N2"][1], RGB["N2"][2], 255)
        sheet = Image.new("RGBA", (320, 120), bg)
        sheet.alpha_composite(imgs[False], (8, 8))
        sheet.alpha_composite(imgs[True], (72, 8))
        sheet.alpha_composite(nine(imgs[False], 80, 104), (136, 8))
        sheet.alpha_composite(nine(imgs[True], 80, 104), (224, 8))
        sheet.save(args.sheet)
        sheet.resize((sheet.width * 6, sheet.height * 6), Image.NEAREST).save(args.sheet.replace(".png", "_6x.png"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
