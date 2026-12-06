#!/usr/bin/env python3
"""Builds the UI's pixel body font on a whole-pixel grid (art bible section 7).

The bible names monogram (datagoblin, CC0) for body text and numbers. Its only
release is on itch.io, which this studio's build machines cannot reach, so the
bible's named fallback is used: Pixelify Sans (SIL OFL 1.1, google/fonts
ofl/pixelifysans, fetched 2026-12-06; the upstream file is kept beside this
script as fonts/PixelifySans-Variable.ttf with its licence).

Pixelify Sans is drawn on a pixel grid of 1000/11 font units (cap height 7 px
at font size 11), but its outlines sit 0.66 px right of and 0.13 px below the
grid, overlap their neighbours by 10 units, advance by fractional pixels, and
its punctuation is drawn on half pixels. Rendered at 11 px, bars merge ("="
turns into a block), punctuation loses pieces and letter gaps wobble between
1 and 2 px. This script rebuilds it as a true pixel font:

1. instance the variable font at wght 400 (Regular);
2. rescale to 1100 units per em, so one font pixel is exactly 100 units at
   font size 11, and move the outlines onto that grid;
3. sample every printable ASCII glyph at pixel centres into a 1-bit bitmap,
   replace the few glyphs that are drawn off the grid (quotes, comma,
   semicolon, colon, asterisk, equals, tilde, caret, grave, at, brackets, j)
   with hand-drawn pixel versions in the same style, and add the middle dot,
   multiplication sign, ellipsis, curly quotes and en dash;
4. give the digits one shared advance (tabular figures, so counters do not
   jiggle) and write each bitmap back as square outlines with whole-pixel
   advances (1 px left bearing, so letters sit exactly 1 px apart);
5. no GSUB or GPOS (no "fi" ligature, no fractional kerning); line metrics
   are whole pixels: ascent 10 px, descent 3 px;
6. name the family "Pixelify Sans Grid" (a Modified Version under OFL 1.1;
   the font declares no Reserved Font Name). Anything outside the set falls
   back to the smooth UI font at run time (ui_fonts.gd).

Jacquard 12 (titles) is already exact: 1260 units per em on a 60 unit grid
(native size 21: cap height 12 px), so it ships as downloaded and is only
checked here.

Run from the repo root, then import in Godot:
  python3 -I assets/art/ui/_source/prep_pixel_fonts.py
"""
import os
import sys

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.pointInsidePen import PointInsidePen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.scaleUpem import scale_upem
from fontTools.varLib import instancer

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", ".."))
SRC = os.path.join(ROOT, "assets", "art", "ui", "_source", "fonts", "PixelifySans-Variable.ttf")
OUT = os.path.join(ROOT, "assets", "art", "ui", "fonts", "pixelify_sans", "PixelifySans-Grid.ttf")
JACQUARD = os.path.join(ROOT, "assets", "art", "ui", "fonts", "jacquard12", "Jacquard12-Regular.ttf")

NATIVE_PX = 11          # font size at which one font pixel is one game pixel
UNIT = 100              # font units per font pixel
UPM = NATIVE_PX * UNIT
# Where Pixelify's grid lines sit, in original units (left edge and baseline).
GRID_X0 = 60.0
GRID_Y0 = -12.0
ASCENT_PX = 10
DESCENT_PX = 3
TOP_ROW = 8             # highest bitmap row sampled (cap height is rows 0 to 6)
BOTTOM_ROW = -3

# Hand-drawn glyphs: rows from TOP (row 6, the cap line) down, "#" is ink.
# Each entry is (top_row, rows). The left bearing (1 px) is added on output,
# so the advance is the glyph width plus 1.
HAND: dict = {
    '"': (6, ["#.#", "#.#"]),
    "'": (6, ["#", "#"]),
    "`": (6, ["#.", ".#"]),
    "^": (6, [".#.", "#.#"]),
    "*": (5, ["#.#.#", ".###.", "#.#.#"]),
    ",": (0, [".#", "#."]),
    ":": (3, ["#", ".", ".", "#"]),
    ";": (3, [".#", "..", "..", ".#", "#."]),
    "-": (3, ["###"]),
    "=": (4, ["####", "....", "####"]),
    "~": (4, [".##.#", "#.##."]),
    "@": (6, [".###.", "#...#", "#.###", "#.#.#", "#.###", "#....", ".####"]),
    "[": (6, ["##", "#.", "#.", "#.", "#.", "#.", "#.", "#.", "##"]),
    "]": (6, ["##", ".#", ".#", ".#", ".#", ".#", ".#", ".#", "##"]),
    "j": (6, ["...#", "....", "..##", "...#", "...#", "...#", "...#", "#..#", ".##."]),
    "·": (3, ["#"]),
    "×": (4, ["#...#", ".#.#.", "..#..", ".#.#.", "#...#"]),
    "…": (0, ["#.#.#"]),
    "‘": (6, [".#", "#."]),
    "’": (6, [".#", "#."]),
    "“": (6, [".#.#", "#.#."]),
    "”": (6, [".#.#", "#.#."]),
    "–": (3, ["####"]),
}
DIGITS = "0123456789"
NAMES = {"·": "periodcentered", "×": "multiply", "…": "ellipsis", "‘": "quoteleft",
         "’": "quoteright", "“": "quotedblleft", "”": "quotedblright", "–": "endash"}


def _source_font() -> TTFont:
    font = TTFont(SRC)
    font = instancer.instantiateVariableFont(font, {"wght": 400})
    old_upm = font["head"].unitsPerEm
    scale_upem(font, UPM)
    k = UPM / old_upm
    dx = UNIT - GRID_X0 * k     # first grid line on the left lands on x = 1 px
    dy = -GRID_Y0 * k           # baseline grid line lands on y = 0
    glyf = font["glyf"]
    for name in font.getGlyphOrder():
        g = glyf[name]
        if g.isComposite() or g.numberOfContours == 0:
            continue
        c = g.coordinates
        for i in range(len(c)):
            c[i] = (int(round(c[i][0] + dx)), int(round(c[i][1] + dy)))
    return font


def _sample(font: TTFont, ch: str) -> tuple:
    """Samples [ch] at pixel centres: (advance_px, {(x, y)}) of ink pixels."""
    gs = font.getGlyphSet()
    name = font.getBestCmap()[ord(ch)]
    adv = int(round(gs[name].width / UNIT))
    ink = set()
    for y in range(BOTTOM_ROW, TOP_ROW + 1):
        for x in range(0, adv + 2):
            pen = PointInsidePen(gs, ((x + 0.5) * UNIT, (y + 0.5) * UNIT))
            gs[name].draw(pen)
            if pen.getResult():
                ink.add((x, y))
    return adv, ink


def _hand(ch: str) -> tuple:
    top, rows = HAND[ch]
    ink = set()
    for i, row in enumerate(rows):
        for x, c in enumerate(row):
            if c == "#":
                ink.add((x + 1, top - i))
    return max(len(r) for r in rows) + 1, ink


def _outline(ink: set):
    """Square outlines for [ink], one rectangle per horizontal run."""
    pen = TTGlyphPen(None)
    rows: dict = {}
    for x, y in ink:
        rows.setdefault(y, []).append(x)
    for y, xs in rows.items():
        xs.sort()
        start = prev = xs[0]
        runs = []
        for x in xs[1:]:
            if x == prev + 1:
                prev = x
                continue
            runs.append((start, prev))
            start = prev = x
        runs.append((start, prev))
        for a, b in runs:
            x0, x1 = a * UNIT, (b + 1) * UNIT
            y0, y1 = y * UNIT, (y + 1) * UNIT
            # Clockwise (TrueType outer contour).
            pen.moveTo((x0, y0))
            pen.lineTo((x0, y1))
            pen.lineTo((x1, y1))
            pen.lineTo((x1, y0))
            pen.closePath()
    return pen.glyph()


def _bitmaps() -> dict:
    src = _source_font()
    out: dict = {}
    for code in range(32, 127):
        ch = chr(code)
        out[ch] = _hand(ch) if ch in HAND else _sample(src, ch)
    for ch in HAND:
        out[ch] = _hand(ch)
    # Tabular figures: every digit gets the widest digit's advance, its ink
    # centred, so counters (gold, HP) keep their width while they change.
    width = max(out[d][0] for d in DIGITS)
    for d in DIGITS:
        adv, ink = out[d]
        shift = (width - adv) // 2
        out[d] = (width, {(x + shift, y) for x, y in ink})
    return out


def build() -> dict:
    maps = _bitmaps()
    order = [".notdef"]
    cmap: dict = {}
    glyphs: dict = {}
    metrics: dict = {}
    notdef = {(x, y) for x in range(1, 5) for y in range(0, 7) if x in (1, 4) or y in (0, 6)}
    glyphs[".notdef"] = _outline(notdef)
    metrics[".notdef"] = (6 * UNIT, UNIT)
    for ch, (adv, ink) in sorted(maps.items(), key=lambda kv: ord(kv[0])):
        name = NAMES.get(ch, "uni%04X" % ord(ch))
        if ch == " ":
            name = "space"
        order.append(name)
        cmap[ord(ch)] = name
        glyphs[name] = _outline(ink) if ink else TTGlyphPen(None).glyph()
        lsb = min(x for x, _y in ink) * UNIT if ink else 0
        metrics[name] = (adv * UNIT, lsb)
    fb = FontBuilder(UPM, isTTF=True)
    fb.setupGlyphOrder(order)
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics(metrics)
    asc, desc = ASCENT_PX * UNIT, DESCENT_PX * UNIT
    fb.setupHorizontalHeader(ascent=asc, descent=-desc, lineGap=0)
    fb.setupOS2(version=4, sTypoAscender=asc, sTypoDescender=-desc, sTypoLineGap=0, usWinAscent=asc,
                usWinDescent=desc, sCapHeight=7 * UNIT, sxHeight=5 * UNIT, fsSelection=0x40 | 0x80)
    fb.setupNameTable({
        "copyright": "Copyright 2021 The Pixelify Sans Project Authors (https://github.com/eifetx/Pixelify-Sans). "
                     "Modified 2026 for Last Orders: rebuilt on a whole-pixel grid.",
        "familyName": "Pixelify Sans Grid",
        "styleName": "Regular",
        "uniqueFontIdentifier": "1.000;LastOrders;PixelifySansGrid-Regular",
        "fullName": "Pixelify Sans Grid Regular",
        "version": "Version 1.000",
        "psName": "PixelifySansGrid-Regular",
        "licenseDescription": "This Font Software is licensed under the SIL Open Font License, Version 1.1.",
        "licenseInfoURL": "https://openfontlicense.org",
    })
    fb.setupPost()
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    fb.save(OUT)
    print("wrote %s (%d glyphs)" % (os.path.relpath(OUT, ROOT), len(order)))
    return maps


def check_jacquard() -> None:
    f = TTFont(JACQUARD)
    upm = f["head"].unitsPerEm
    unit = 60
    glyf = f["glyf"]
    bad = 0
    for name in f.getGlyphOrder():
        g = glyf[name]
        if g.isComposite() or g.numberOfContours == 0:
            continue
        for x, y in g.getCoordinates(glyf)[0]:
            if x % unit or y % unit:
                bad += 1
    print("Jacquard 12: %d units per em, native size %d px, off-grid points %d" % (upm, upm // unit, bad))


def preview(maps: dict, path: str) -> None:
    """Writes a 4x zoom sheet of every glyph to [path]."""
    from PIL import Image
    chars = sorted(maps, key=ord)
    cell_h = TOP_ROW - BOTTOM_ROW + 2
    x = 1
    width = sum(maps[c][0] for c in chars) + 2
    im = Image.new("RGB", (width, cell_h), (28, 22, 34))
    for c in chars:
        adv, ink = maps[c]
        for gx, gy in ink:
            im.putpixel((x + gx, TOP_ROW - gy), (244, 237, 225))
        x += adv
    im.resize((im.width * 4, im.height * 4), Image.NEAREST).save(path)


if __name__ == "__main__":
    bitmaps = build()
    check_jacquard()
    if len(sys.argv) > 2 and sys.argv[1] == "--preview":
        preview(bitmaps, sys.argv[2])
    sys.exit(0)
