#!/usr/bin/env python3
"""Builds the UI's readable pixel body font, Jersey 10 Grid (art bible section 7).

Jersey 10 (SIL OFL 1.1, google/fonts ofl/jersey10, fetched 2026-12-07; the
upstream file is kept beside this script as fonts/Jersey10-Regular.ttf, its
licence beside the output) is by the designer of Jacquard 12, the game's title
font. It is drawn on an exact 75 unit pixel grid: cap height 10 px, x-height
8 px, descenders 2 px, against Pixelify Sans Grid's 7 px cap. So body text
gains three art pixels of height and two pixel stems without leaving the
pixel look.

Its em is 1400 units, 18.67 px: not a whole font size, which Godot's fixed
size bitmap scaling needs. This script:

1. sets the em to 1425 units (19 px), so one font pixel is one game pixel at
   font size 19 (no outline changes: every point is already on the grid);
2. trims the line metrics to whole pixels that hold every ASCII glyph:
   ascent 12 px, descent 3 px (upstream is 15 + 5, which would space lines
   far apart in the small UI);
3. maps the digits to the font's own tabular figures (its "tnum" glyphs), so
   counters do not jiggle as they change;
4. names the family "Jersey 10 Grid" (a Modified Version under OFL 1.1; the
   font declares no Reserved Font Name).

Run from the repo root, then import in Godot:
  python3 -I assets/art/ui/_source/prep_jersey_font.py
"""
import os

from fontTools.ttLib import TTFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", ".."))
SRC = os.path.join(ROOT, "assets", "art", "ui", "_source", "fonts", "Jersey10-Regular.ttf")
OUT = os.path.join(ROOT, "assets", "art", "ui", "fonts", "jersey10", "Jersey10-Grid.ttf")

UNIT = 75          # font units per font pixel (upstream grid)
NATIVE_PX = 19     # font size at which one font pixel is one game pixel
ASCENT_PX = 12
DESCENT_PX = 3
FAMILY = "Jersey 10 Grid"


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


def main() -> None:
    f = TTFont(SRC)
    f["head"].unitsPerEm = NATIVE_PX * UNIT
    asc, desc = ASCENT_PX * UNIT, DESCENT_PX * UNIT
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
            name.setName(FAMILY if rec.nameID != 4 else FAMILY + " Regular", rec.nameID, rec.platformID, rec.platEncID, rec.langID)
        elif rec.nameID == 6:
            name.setName("Jersey10Grid-Regular", 6, rec.platformID, rec.platEncID, rec.langID)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    f.save(OUT)
    widths = {c: f["hmtx"][f.getBestCmap()[ord(c)]][0] // UNIT for c in "0123456789"}
    print("wrote", OUT, "digit advances", widths)


if __name__ == "__main__":
    main()
