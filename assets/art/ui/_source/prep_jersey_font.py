#!/usr/bin/env python3
"""Builds the UI's readable pixel fonts, Jersey 10, 15 and 20 Grid (art bible section 7).

Jersey 10 (SIL OFL 1.1, google/fonts ofl/jersey10, fetched 2026-12-07; the
upstream file is kept beside this script as fonts/Jersey10-Regular.ttf, its
licence beside the output) is by the designer of Jacquard 12, the game's title
font. It is drawn on an exact 75 unit pixel grid: cap height 10 px, x-height
8 px, descenders 2 px, against Pixelify Sans Grid's 7 px cap. So body text
gains three art pixels of height and two pixel stems without leaving the
pixel look.

Larger text uses the same design drawn on a finer grid, not Jersey 10
doubled (cap 20 px would be far bigger than the old 2x text): Jersey 15 (cap
15 px, 50 unit grid) where the pixel style set Pixelify at 2x (cap 14 px),
and Jersey 20 (cap 20 px, 38 unit grid) where it set 3x (cap 21 px). Their
upstream files sit beside Jersey 10's (fetched 2026-12-07, same licence).

Jersey 10's em is 1400 units, 18.67 px: not a whole font size, which Godot's
fixed size bitmap scaling needs. For each face this script:

1. sets the em to a whole number of pixels (Jersey 10: 1425 units, 19 px;
   the others already are: 27 px and 34 px), so one font pixel is one game
   pixel at that font size (no outline changes: every point is on the grid);
2. trims the line metrics to whole pixels that hold every ASCII glyph
   (upstream leaves a tall gap that would space lines far apart);
3. maps the digits to the font's own tabular figures (its "tnum" glyphs), so
   counters do not jiggle as they change;
4. names the family "Jersey 10 Grid" (and 15, 20; a Modified Version under
   OFL 1.1; the fonts declare no Reserved Font Name). All three go in
   assets/art/ui/fonts/jersey10/.

Run from the repo root, then import in Godot:
  python3 -I assets/art/ui/_source/prep_jersey_font.py
"""
import os

from fontTools.ttLib import TTFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", ".."))
SRC_DIR = os.path.join(ROOT, "assets", "art", "ui", "_source", "fonts")
OUT_DIR = os.path.join(ROOT, "assets", "art", "ui", "fonts", "jersey10")

# name: (font units per font pixel, native px, ascent px, descent px)
FACES = {
    "Jersey10": (75, 19, 12, 3),
    "Jersey15": (50, 27, 17, 4),
    "Jersey20": (38, 34, 22, 5),
}


def _tnum_map(font: TTFont) -> dict:
    """Glyph name -> tabular glyph name from the GSUB "tnum" feature."""
    gsub = font["GSUB"].table
    out: dict = {}
    for rec in gsub.FeatureList.FeatureRecord:
        if rec.FeatureTag != "tnum":
            continue
        for idx in rec.Feature.LookupListIndex:
            for st in gsub.LookupList.Lookup[idx].SubTable:
                st = getattr(st, "ExtSubTable", st)
                if hasattr(st, "mapping"):
                    out.update(st.mapping)
    return out


def build(face: str, unit: int, native_px: int, ascent_px: int, descent_px: int) -> None:
    src = os.path.join(SRC_DIR, face + "-Regular.ttf")
    out = os.path.join(OUT_DIR, face + "-Grid.ttf")
    family = face.replace("Jersey", "Jersey ") + " Grid"
    f = TTFont(src)
    f["head"].unitsPerEm = native_px * unit
    asc, desc = ascent_px * unit, descent_px * unit
    f["hhea"].ascent, f["hhea"].descent, f["hhea"].lineGap = asc, -desc, 0
    os2 = f["OS/2"]
    os2.sTypoAscender, os2.sTypoDescender, os2.sTypoLineGap = asc, -desc, 0
    os2.usWinAscent, os2.usWinDescent = asc, desc
    tnum = _tnum_map(f)
    for table in f["cmap"].tables:
        for cp in range(ord("0"), ord("9") + 1):
            g = table.cmap.get(cp)
            if g in tnum:
                table.cmap[cp] = tnum[g]
    name = f["name"]
    for rec in list(name.names):
        if rec.nameID in (1, 4, 16):
            name.setName(family if rec.nameID != 4 else family + " Regular", rec.nameID, rec.platformID, rec.platEncID, rec.langID)
        elif rec.nameID == 6:
            name.setName(face + "Grid-Regular", 6, rec.platformID, rec.platEncID, rec.langID)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    f.save(out)
    widths = {c: f["hmtx"][f.getBestCmap()[ord(c)]][0] // unit for c in "0123456789"}
    print("wrote", out, "digit advances", widths)


def main() -> None:
    for face, spec in FACES.items():
        build(face, *spec)


if __name__ == "__main__":
    main()
