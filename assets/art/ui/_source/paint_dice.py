#!/usr/bin/env python3
"""Paints the Last Orders d20 sprites (art bible section 7, "The d20").

A face-on icosahedron, point up: a hexagonal silhouette with 2:1 stepped
top and bottom edges and straight sides, one central triangular face (the
numeral's place, drawn at run time by PixelNumerals) and six surrounding
facets in three tones, a 1 px Ink outline, facet lines one step darker than
the darkest facet, a rim light inside the two upper edges and a glint near
the top. Every pixel is a palette colour at alpha 0 or 255, light from the
top, symmetric left to right apart from the facet layout.

Sizes 16, 32 and 64 (swing rolls, crits and the HUD, the Fortune Roll and
event checks). Looks: bone (checks and swings: N6 to N8, Soot numerals),
velvet (Ysolde's Fortune die: V2 to V4, Gold numerals), crit (Gold and Spark
with a Candle glint), fumble (Pewter and Ash with an Ink crack), dropped
(the greyed die of advantage) and hollow (an empty Luck pip).

Outputs assets/art/ui/dice/ui_d20_<look>_<S>x<S>.png and, per size,
ui_d20_face-mask_<S>x<S>.png: the central face's pixels in Candle, laid over
the die for the one-frame numeral flash. D20Glyph (src/ui/common/
d20_glyph.gd) draws them at whole-pixel scale and squashes them by dropping
rows. Deterministic; run from the repo root:
  python3 -I assets/art/ui/_source/paint_dice.py [--preview PNG]
"""
import argparse
import os
import sys

from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", ".."))
OUT = os.path.join(ROOT, "assets", "art", "ui", "dice")

HEX = {
    "N1": "0E0A12", "N2": "1C1622", "N3": "2E2536", "N4": "463B4F",
    "N5": "6A5E6E", "N6": "988C94", "N7": "CBBFB8", "N8": "F4EDE1",
    "W1": "3A1F1A", "W3": "85502F",
    "F4": "E0602F", "F5": "F7A13B", "F6": "FFE27A",
    "H2": "5E2A12", "H3": "A84A18", "H4": "E07B23",
    "V1": "1A0B1E", "V2": "3A1238", "V3": "631C55", "V4": "8E2C6E", "V5": "C04F8A", "V6": "F08CB4",
}
RGB = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for k, v in HEX.items()}

# Per look: face, top-right facet, top-left facet, side facets, bottom
# facets, facet line, rim light (None for none), glint (None for none).
# Top-right is the lit side; the light comes from the top.
LOOKS = {
    "bone": ("N8", "N8", "N7", "N7", "N6", "N5", None, None),
    "velvet": ("V4", "V4", "V3", "V3", "V2", "V1", "V5", "V5"),
    "crit": ("F6", "F6", "F5", "F5", "H4", "H3", "F6", "N8"),
    "fumble": ("N6", "N6", "N5", "N5", "N4", "N3", None, None),
    "dropped": ("N4", "N5", "N4", "N4", "N3", "N2", None, None),
    "hollow": ("N2", "N3", "N2", "N2", "N1", "N1", None, "N4"),
}
SIZES = (16, 32, 64)


def silhouette(s):
    """Half-width (px from the centre line) of the hexagon on each row: 2:1
    steps on the top and bottom quarters, straight sides between."""
    q = s // 4
    rows = []
    for y in range(s):
        if y < q:
            hw = 2 * (y + 1)
        elif y >= s - q:
            hw = 2 * (s - y)
        else:
            hw = s // 2
        rows.append(min(hw, s // 2))
    return rows


def inside_hex(s, x, y, rows):
    c = s // 2
    return 0 <= y < s and c - rows[y] <= x < c + rows[y]


def triangle(s):
    """The central face: point up, 1:2 sides (one pixel across per two rows,
    the steepest clean step), as (top row, bottom row)."""
    return {16: (3, 11), 32: (6, 24), 64: (11, 49)}[s]


def in_face(s, x, y):
    top, bot = triangle(s)
    if y < top or y > bot:
        return False
    hw = (y - top) // 2 + 1          # pixels either side of the centre line
    c = s // 2
    return c - hw <= x < c + hw


def vertices(s):
    """Corner points (pixel-centre coordinates) for the facet regions:
    hexagon top, upper right, lower right, bottom, lower left, upper left;
    then the face's top, lower right and lower left."""
    q = s // 4
    c = (s - 1) / 2.0
    top, bot = triangle(s)
    hw = (bot - top) // 2 + 1
    hexv = [(c, -0.5), (s - 0.5, q - 0.5), (s - 0.5, s - q - 0.5), (c, s - 0.5), (-0.5, s - q - 0.5), (-0.5, q - 0.5)]
    tri = [(c, top - 0.5), (s // 2 + hw - 0.5, bot + 0.5), (s // 2 - hw - 0.5, bot + 0.5)]
    return hexv, tri


def in_poly(pt, poly):
    x, y = pt
    n = len(poly)
    inside = False
    j = n - 1
    for i in range(n):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > y) != (yj > y):
            xx = xi + (y - yi) * (xj - xi) / (yj - yi)
            if x < xx:
                inside = not inside
        j = i
    return inside


def facet_of(s, x, y):
    """Which facet pixel (x, y) belongs to: 0 face, 1 top right, 2 top
    left, 3 right side, 4 left side, 5 bottom right, 6 bottom. The layout
    follows the round 2 die the critics passed (lines from the hexagon's
    top to the face's top, and from the right corners to the face's lower
    right, the left corners to its lower left)."""
    if in_face(s, x, y):
        return 0
    hexv, tri = vertices(s)
    h0, h1, h2, h3, h4, h5 = hexv
    t0, t1, t2 = tri
    polys = [
        (1, [h0, h1, t1, t0]),
        (2, [h0, t0, t2, h5]),
        (3, [h1, h2, t1]),
        (4, [h5, t2, h4]),
        (5, [h2, h3, t1]),
        (6, [h3, h4, t2, t1]),
    ]
    for k, poly in polys:
        if in_poly((x, y), poly):
            return k
    return 6


def paint(s, look):
    face, tr, tl, side, bottom, line, rim, glint = LOOKS[look]
    rows = silhouette(s)
    region = {}
    for y in range(s):
        for x in range(s):
            if inside_hex(s, x, y, rows):
                region[(x, y)] = facet_of(s, x, y)
    tone = {0: face, 1: tr, 2: tl, 3: side, 4: side, 5: bottom, 6: bottom}
    px = {p: tone[r] for p, r in region.items()}
    # facet lines: a pixel whose right or lower neighbour is another facet,
    # drawn on the outer facet's side so the face keeps its full shape
    if s >= 16:
        for (x, y), r in region.items():
            for dx, dy in ((1, 0), (0, 1), (-1, 0), (0, -1)):
                o = region.get((x + dx, y + dy))
                if o is not None and o != r and r != 0 and (o == 0 or (dx, dy) in ((1, 0), (0, 1))):
                    px[(x, y)] = line
    # the Ink outline: every hexagon pixel with a 4-neighbour outside it
    for (x, y) in region:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) not in region:
                px[(x, y)] = "N1"
    # rim light: the first pixel under the outline along the two top edges
    if rim and s >= 16:
        q = s // 4
        for x in range(s):
            for y in range(q + 1):
                if px.get((x, y)) == "N1" and (x, y + 1) in region and px[(x, y + 1)] not in ("N1", line):
                    if region[(x, y + 1)] in (1, 2):
                        px[(x, y + 1)] = rim
                    break
    # glint: on the lit facet, a little right of and below the top corner
    if glint and s >= 16:
        gx, gy = s // 2 + max(2, s // 8), max(2, s // 8) + 1
        spots = [(gx, gy)] + ([(gx + 1, gy)] if s >= 32 else []) + ([(gx, gy + 1), (gx + 1, gy + 1)] if s >= 64 else [])
        for p in spots:
            if region.get(p) == 1 and px[p] in (tr, rim):
                px[p] = glint
    if look == "fumble":
        crack(s, px, region)
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    for (x, y), k in px.items():
        img.putpixel((x, y), RGB[k] + (255,))
    return img


# Hand-set crack across the face and down the lower facets, per size:
# (x, y) points joined by straight runs.
CRACKS = {
    16: [(5, 4), (7, 7), (6, 9), (9, 13)],
    32: [(10, 6), (14, 13), (12, 17), (17, 23), (16, 27)],
    64: [(20, 12), (27, 25), (23, 33), (33, 46), (31, 54), (36, 60)],
}


def crack(s, px, region):
    pts = CRACKS[s]
    for (a, b) in zip(pts, pts[1:]):
        for p in line_pixels(a, b):
            if p in region:
                px[p] = "N1"


def line_pixels(a, b):
    (x0, y0), (x1, y1) = a, b
    dx, dy = abs(x1 - x0), -abs(y1 - y0)
    sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
    err = dx + dy
    out = []
    while True:
        out.append((x0, y0))
        if (x0, y0) == (x1, y1):
            break
        e2 = 2 * err
        if e2 >= dy:
            err += dy
            x0 += sx
        if e2 <= dx:
            err += dx
            y0 += sy
    return out


def face_mask(s):
    """The central face's own pixels (not its border lines) in Candle."""
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    rows = silhouette(s)
    for y in range(s):
        for x in range(s):
            if in_face(s, x, y) and inside_hex(s, x, y, rows):
                img.putpixel((x, y), RGB["N8"] + (255,))
    return img


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--preview", default="")
    args = ap.parse_args()
    os.makedirs(OUT, exist_ok=True)
    made = []
    for s in SIZES:
        for look in LOOKS:
            name = "ui_d20_%s_%dx%d.png" % (look, s, s)
            img = paint(s, look)
            img.save(os.path.join(OUT, name))
            made.append((name, img))
        name = "ui_d20_face-mask_%dx%d.png" % (s, s)
        face_mask(s).save(os.path.join(OUT, name))
        print(name)
    for name, _img in made:
        print(name)
    if args.preview:
        sheet = Image.new("RGBA", (8 + len(LOOKS) * 72, 8 + 3 * 72), RGB["N3"] + (255,))
        for i, look in enumerate(LOOKS):
            y = 8
            for s in SIZES:
                sheet.alpha_composite(Image.open(os.path.join(OUT, "ui_d20_%s_%dx%d.png" % (look, s, s))), (8 + i * 72, y))
                y += s + 8
        sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST).save(args.preview)
    return 0


if __name__ == "__main__":
    sys.exit(main())
