#!/usr/bin/env python3
"""Builds every PNG in assets/art/scenes/ from the hand-placed sources here.

    python3 build.py [--sheets DIR]

Art bible 8.4 names; sizes in the names. Prints a census per file
(observations only: off-palette, semi-transparent, colours, ramps, single
pixel clusters). With --sheets, writes 1x and 4x contact sheets to DIR.
"""
from __future__ import annotations

import os
import sys

import numpy as np
from PIL import Image

import chest
import hearth
import merchant
import px
import results
import treasure
import walls

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HERE)
RAMP = {1: "M", 2: "T", 3: "V"}

written: list[tuple[str, Image.Image, str | None]] = []


def save(name: str, c: px.Canvas, ramp: str | None) -> None:
    # Art bible 8.2: no orphan pixels. Light layers (lit, swell, glow) are
    # overlays: a lone pixel there is dropped so the base shows through.
    c.deorphan(overlay=any(k in name for k in ("-lit_", "-swell_", "-glow_")))
    im = c.image()
    im.save(os.path.join(OUT, name))
    written.append((name, im, ramp))


def backdrop(act: int, warm: bool) -> px.Canvas:
    """The full-screen backdrop behind the interlude panels: a dark wall of
    the act's stone (or warm brick for the Hearth), lit a little at the top
    centre, value capped well below the panels (art bible 4.5)."""
    import math
    c = px.Canvas(640, 360, "n1")
    region = np.ones((360, 640), dtype=bool)
    kind = "hearth" if warm else treasure.KIND[act]

    def lv(x: float, y: float) -> float:
        d = math.hypot(x - 320, (y - 40) * 1.4)
        return 0.9 + 1.2 * max(0.0, 1.0 - d / 420.0)
    walls.bricks(c, region, kind, lv, bw=26, bh=9, seed=70 + act + (10 if warm else 0), jitter=0.3)
    c.despeckle(protect=("n1",), passes=1)
    return c


def build() -> None:
    os.makedirs(OUT, exist_ok=True)
    # Treasure.
    for act in (1, 2, 3):
        save("bg_treasure-alcove_act%d_640x140.png" % act, treasure.scene(act, False), RAMP[act])
        save("bg_treasure-alcove-lit_act%d_640x140.png" % act, treasure.hoard_layer(act), RAMP[act])
    save("prop_chest_open-loot_strip05.png", px.strip(chest.strip_frames(True)), None)
    save("prop_chest_open-empty_strip05.png", px.strip(chest.strip_frames(False)), None)
    pl = chest.padlock()
    save("prop_chest_padlock_%dx%d.png" % (pl.w, pl.h), pl, None)
    save("vfx_glint_strip04.png", px.strip(chest.glint_frames()), None)
    save("vfx_candle-flame_sconce_strip06.png", px.strip(treasure.candle_frames()), None)
    # Hearth.
    save("bg_hearth-alcove_640x170.png", hearth.scene(0.0), "H")
    save("bg_hearth-alcove-swell_640x170.png", hearth.swell_layer(), "H")
    save("prop_hearth-front_640x170.png", hearth.front(), "H")
    save("vfx_campfire_burn_strip08.png", px.strip(hearth.flame_frames()), "H")
    save("vfx_campfire_roar_strip08.png", px.strip(hearth.flame_frames(tall=1.22)), "H")
    k = hearth.kettle()
    save("prop_kettle-tripod_%dx%d.png" % (k.w, k.h), k, "H")
    # Merchant.
    for act in (1, 2, 3):
        save("bg_merchant-stall_act%d_640x96.png" % act, merchant.stall(act), RAMP[act])
        save("prop_merchant-lantern_act%d_strip06.png" % act, px.strip(merchant.lantern_frames(act)), None)
    save("char_merchant_idle_strip04.png", px.strip(merchant.keeper_frames()), None)
    save("prop_merchant-counter_640x96.png", merchant.counter(), None)
    hd = merchant.hands()
    save("prop_merchant-hands_%dx%d.png" % (hd.w, hd.h), hd, None)
    save("prop_merchant-scales_tilt_strip05.png", px.strip(merchant.scales_frames()), None)
    # Results.
    save("bg_results-table_640x360.png", results.scene(), "H")
    save("bg_results-table-glow_640x360.png", results.glow_layer(), "H")
    save("vfx_candle-flame_table_strip06.png", px.strip(results.flame_frames()), None)
    # Interlude backdrops.
    for act in (1, 2, 3):
        save("bg_interlude_act%d_640x360.png" % act, backdrop(act, False), RAMP[act])
    save("bg_interlude_hearth_640x360.png", backdrop(1, True), "H")


def report() -> None:
    for name, im, ramp in written:
        c = px.census(im, ramp)
        print("%-46s %4dx%-4d off %d semi %d colours %d ramps %s orphans %d (%.2f%%)" % (
            name, im.size[0], im.size[1], c["off"], c["semi"], c["colours"], ",".join(c["ramps"]) or "-",
            c["orphans"], 100.0 * c["orphans"] / max(1, c["opaque"])))


def sheets(out_dir: str) -> None:
    """Contact sheets of the sprites and frames (1x and 4x, on Soot)."""
    os.makedirs(out_dir, exist_ok=True)
    groups = {
        "chest": ["prop_chest_open-loot_strip05.png", "prop_chest_open-empty_strip05.png", "prop_chest_padlock_12x14.png", "vfx_glint_strip04.png", "vfx_candle-flame_sconce_strip06.png"],
        "hearth": ["vfx_campfire_burn_strip08.png", "vfx_campfire_roar_strip08.png", "prop_kettle-tripod_48x62.png"],
        "merchant": ["char_merchant_idle_strip04.png", "prop_merchant-scales_tilt_strip05.png", "prop_merchant-lantern_act1_strip06.png",
                     "prop_merchant-lantern_act2_strip06.png", "prop_merchant-lantern_act3_strip06.png", "prop_merchant-hands_72x8.png"],
        "results": ["vfx_candle-flame_table_strip06.png", "bg_results-table_640x360.png", "bg_results-table-glow_640x360.png"],
        "alcoves": ["bg_treasure-alcove_act1_640x140.png", "bg_treasure-alcove_act2_640x140.png", "bg_treasure-alcove_act3_640x140.png",
                    "bg_treasure-alcove-lit_act2_640x140.png", "bg_hearth-alcove_640x170.png", "prop_hearth-front_640x170.png",
                    "bg_merchant-stall_act1_640x96.png", "bg_merchant-stall_act2_640x96.png", "bg_merchant-stall_act3_640x96.png",
                    "prop_merchant-counter_640x96.png"],
        "interludes": ["bg_interlude_act1_640x360.png", "bg_interlude_act2_640x360.png", "bg_interlude_act3_640x360.png",
                       "bg_interlude_hearth_640x360.png"],
    }
    soot = (0x1C, 0x16, 0x22, 255)
    for g, names in groups.items():
        ims = [Image.open(os.path.join(OUT, n)) for n in names]
        w = max(i.size[0] for i in ims) + 8
        h = sum(i.size[1] + 6 for i in ims) + 6
        sheet = Image.new("RGBA", (w, h), soot)
        y = 4
        for i in ims:
            sheet.alpha_composite(i, (4, y))
            y += i.size[1] + 6
        sheet.save(os.path.join(out_dir, "sheet_%s_1x.png" % g))
        sheet.resize((w * 4, h * 4), Image.NEAREST).save(os.path.join(out_dir, "sheet_%s_4x.png" % g))


if __name__ == "__main__":
    build()
    report()
    if "--sheets" in sys.argv:
        sheets(sys.argv[sys.argv.index("--sheets") + 1])
