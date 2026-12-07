#!/usr/bin/env python3
"""Builds every run map PNG in assets/art/map/ from the hand-placed sources here.

    python3 gen_map_art.py [--sheet OUT.png]

Outputs (art bible 8.4 names, sizes in the file names):
  prop_map-chambers_act{1,2,3}_264x108.png  6 chamber kinds x (lit, spent, ghost), 44 x 36 cells
  prop_map-lair_act{1,2,3}_384x76.png       boss lair: lit, spent, ghost, 128 x 76 cells
  prop_map-final-hand_act3_192x60.png       the Final Hand: lit, spent, ghost, 64 x 60 cells
  vfx_map-campfire_strip08.png              12 x 16 frames
  vfx_map-brazier_strip06.png               8 x 12 frames
  vfx_map-candle_strip06.png                3 x 4 frames
  prop_map-marks_96x12.png                  lantern lit, lantern dark, candle stub, chalk tally,
                                            chalk question, cursor arrow, cursor corner, quill (12 x 12 cells)
  icon_map-chambers_160x16.png              fight elite event merchant hearth treasure boss final unknown start
  icon_map-rewards_96x12.png                xp gold embers relic rest check wares loot
  ui_map-act-sign_act{1,2,3}_232x54.png     the act sign over the cutaway
  ui_map-act-card_act{1,2,3}_328x78.png     the act title card
  ui_map-vignettes_act{1,2,3}_1332x76.png   card headers: fight elite event merchant hearth
                                            treasure boss final unknown, 148 x 76 each (the
                                            final cell is empty in Acts 1 and 2)
  char_newcomer-map_{idle,run,fall}_stripNN.png  the Newcomer's map figure, hand-placed
                                            on whole pixels (idle 4, run 8, fall 2),
                                            32 x 36 cells, feet at (16, 35)
  char_hedge-witch-map_{idle,run,fall}_stripNN.png  the Hedge Witch's map figure, same cell,
                                            anchor and frame counts (witch.py)

Checks (observations, printed): palette (master plus the act's one ramp),
binary alpha, the gilded trio (Gold, Spark and Candle never together), orphans.
"""
from __future__ import annotations

import os
import sys

from PIL import Image

import fx
import hero
import icons
import pix
import props
import ui_art
import witch

#: Map figures: file stem -> module (ANIMS, strip, CELL), one per class sprite.
FIGURES = {"char_newcomer-map": hero, "char_hedge-witch-map": witch}

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HERE)
MARKS_NAME = "prop_map-marks_%dx%d.png" % (fx.MARK_CELL * len(fx.MARKS), fx.MARK_CELL)
KINDS = ["fight", "elite", "event", "merchant", "hearth", "treasure"]
SIGN = (232, 54, 204, 36)
CARD = (328, 78, 300, 52)
GILDED = {pix.hexrgb(pix.MASTER[k]) for k in ("G", "Y", "w")}

written: list[tuple[str, Image.Image, str | None]] = []


def save(name: str, im: Image.Image, ramp: str | None) -> None:
    im.save(os.path.join(OUT, name))
    written.append((name, im, ramp))


def sheet(cells: list[Image.Image], cw: int, ch: int, cols: int) -> Image.Image:
    rows = (len(cells) + cols - 1) // cols
    out = Image.new("RGBA", (cw * cols, ch * rows), (0, 0, 0, 0))
    for i, im in enumerate(cells):
        out.alpha_composite(im, ((i % cols) * cw, (i // cols) * ch + (ch - im.height)))
    return out


def build() -> None:
    for act in (1, 2, 3):
        ramp = pix.ACTS[act]["ramp"]
        ghost = pix.ghost_table(act)
        cells = []
        for state in ("lit", "spent", "ghost"):
            for kind in KINDS:
                if state == "ghost":
                    cv = props.ghost(kind, act)
                else:
                    cv = props.PROPS[kind](state, act)
                cells.append(cv.image(act))
        save("prop_map-chambers_act%d_264x108.png" % act, sheet(cells, props.W, props.H, 6), ramp)
        lair = [props.boss("lit", act), props.boss("spent", act), props.boss("lit", act).mapped(ghost)]
        save("prop_map-lair_act%d_384x76.png" % act, sheet([c.image(act) for c in lair], props.BOSS_W, props.BOSS_H, 3), ramp)
        w, h, bw, bh = SIGN
        save("ui_map-act-sign_act%d_%dx%d.png" % (act, w, h), ui_art.sign(act, w, h, bw, bh).image(act), ramp)
        w, h, bw, bh = CARD
        save("ui_map-act-card_act%d_%dx%d.png" % (act, w, h), ui_art.sign(act, w, h, bw, bh).image(act), ramp)
        vig = [ui_art.vignette(k, act).image(act) for k in ui_art.VIGNETTE_KINDS]
        save("ui_map-vignettes_act%d_%dx%d.png" % (act, ui_art.VIG_W * len(vig), ui_art.VIG_H), sheet(vig, ui_art.VIG_W, ui_art.VIG_H, len(vig)), ramp)
    ghost3 = pix.ghost_table(3)
    fin = [props.final("lit"), props.final("spent"), props.final("lit").mapped(ghost3)]
    save("prop_map-final-hand_act3_192x60.png", sheet([c.image(3) for c in fin], props.FINAL_W, props.FINAL_H, 3), "V")
    save("vfx_map-campfire_strip08.png", sheet([c.image(0) for c in fx.campfire_frames()], 12, 16, 8), "H")
    save("vfx_map-brazier_strip06.png", sheet([c.image(1) for c in fx.brazier_frames()], 8, 12, 6), None)
    save("vfx_map-candle_strip06.png", sheet([c.image(1) for c in fx.candle_frames()], 3, 4, 6), None)
    marks = []
    for _, rows in fx.MARKS:
        cv = pix.Canvas(fx.MARK_CELL, fx.MARK_CELL)
        cv.stamp(0, 0, rows)
        marks.append(cv.image(1))
    save(MARKS_NAME, sheet(marks, fx.MARK_CELL, fx.MARK_CELL, len(marks)), None)
    save("icon_map-chambers_160x16.png", sheet([icons.icon(n).image(1) for n, _ in icons.ICONS], 16, 16, len(icons.ICONS)), None)
    for stem, fig in FIGURES.items():
        for anim in fig.ANIMS:
            im = fig.strip(anim)
            save("%s_%s_strip%02d.png" % (stem, anim, im.width // fig.CELL[0]), im, None)
    save("icon_map-rewards_96x12.png", sheet([icons.reward(n).image(1) for n, _ in icons.REWARDS], 12, 12, len(icons.REWARDS)), None)


def check() -> None:
    for name, im, ramp in written:
        allowed = pix.allowed_colours(ramp)
        used = set()
        bad = 0
        soft = 0
        for p in im.getdata():
            if p[3] == 0:
                continue
            if p[3] != 255:
                soft += 1
            used.add(p)
            if p not in allowed:
                bad += 1
        trio = GILDED.issubset(used)
        print("%-44s %4dx%-3d colours %2d off-palette %d soft-alpha %d gilded-trio %s orphans %d" % (
            name, im.width, im.height, len(used), bad, soft, "YES" if trio else "no", pix.orphan_report(im)))


def contact_sheet(path: str) -> None:
    """A 4x sheet of every chamber kind and state over its act's cavity colour."""
    cav = {1: (0x2E, 0x22, 0x28), 2: (0x14, 0x24, 0x30), 3: (0x26, 0x14, 0x26)}
    blocks = []
    for act in (1, 2, 3):
        ch = Image.open(os.path.join(OUT, "prop_map-chambers_act%d_264x108.png" % act))
        lair = Image.open(os.path.join(OUT, "prop_map-lair_act%d_384x76.png" % act))
        b = Image.new("RGBA", (ch.width + 8 + lair.width + 8, max(ch.height, lair.height) + 8), cav[act] + (255,))
        b.alpha_composite(ch, (4, 4))
        b.alpha_composite(lair, (ch.width + 12, 4))
        blocks.append(b)
    fin = Image.open(os.path.join(OUT, "prop_map-final-hand_act3_192x60.png"))
    w = max(b.width for b in blocks)
    h = sum(b.height for b in blocks) + fin.height + 8
    out = Image.new("RGBA", (w, h), (14, 10, 18, 255))
    y = 0
    for b in blocks:
        out.alpha_composite(b, (0, y))
        y += b.height
    fb = Image.new("RGBA", (fin.width + 8, fin.height + 8), cav[3] + (255,))
    fb.alpha_composite(fin, (4, 4))
    out.alpha_composite(fb, (0, y))
    out.resize((out.width * 4, out.height * 4), Image.NEAREST).save(path)
    print("contact sheet", path, out.size)


def clean_old() -> None:
    """Removes act signs and cards left at an older size, the marks sheet at
    an older mark count, and map figure strips left at an older frame count
    (and their imports)."""
    keep = ("_%dx%d.png" % (SIGN[0], SIGN[1]), "_%dx%d.png" % (CARD[0], CARD[1]))
    strips = {"%s_%s_strip%02d.png" % (stem, a, fig.strip(a).width // fig.CELL[0]) for stem, fig in FIGURES.items() for a in fig.ANIMS}
    for f in os.listdir(OUT):
        if not f.endswith(".png"):
            continue
        if (f.startswith(tuple(stem + "_" for stem in FIGURES)) and f not in strips) or (f.startswith("prop_map-marks_") and f != MARKS_NAME):
            os.remove(os.path.join(OUT, f))
            imp = os.path.join(OUT, f + ".import")
            if os.path.exists(imp):
                os.remove(imp)
            continue
        if f.endswith(keep):
            continue
        if f.startswith("ui_map-act-sign") or f.startswith("ui_map-act-card"):
            os.remove(os.path.join(OUT, f))
            imp = os.path.join(OUT, f + ".import")
            if os.path.exists(imp):
                os.remove(imp)


if __name__ == "__main__":
    clean_old()
    build()
    check()
    if "--sheet" in sys.argv:
        contact_sheet(sys.argv[sys.argv.index("--sheet") + 1])
