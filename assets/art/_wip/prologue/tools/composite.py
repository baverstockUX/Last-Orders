"""Road and arrival composites for the critics (round 2 evidence)."""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
SC = os.path.join(ROOT, "assets", "art", "scenes", "prologue")
NC = os.path.join(ROOT, "assets", "art", "sprites", "newcomer", "char_newcomer_idle_strip06.png")
FEET = 304


def L(name):
    return Image.open(os.path.join(SC, name)).convert("RGBA")


def place(bg, im, x, feet=FEET):
    """x is the prop's left edge; its bottom row lands on the feet line."""
    bg.alpha_composite(im, (x, feet + 1 - im.height))


def road(wet=False):
    """Round 3 layers: the static sky, the far layer with its bottom at y 300
    (top at 180), the near strip with its top at y 296, the props and the
    Newcomer (idle frame 0) with feet at y 304, the grass with its bottom at
    y 360. The wet composite is the end of the road just after the cut:
    the wet layers, the far light standing on the far layer's mid ridge,
    and the props still on screen there in their wet twins."""
    sys.path.insert(0, os.path.join(HERE, ".."))
    import road_far
    sfx = "-wet" if wet else ""
    bg = L("bg_prologue-road-sky%s_640x360.png" % sfx)
    far = L("bg_prologue-road-far%s_640x120.png" % sfx)
    if wet:
        fl = L("prop_prologue-farlight.png")
        far.alpha_composite(fl, (road_far.FARLIGHT_X, road_far.FARLIGHT_BASE + 1 - fl.height))
    bg.alpha_composite(far, (0, 180))
    bg.alpha_composite(L("bg_prologue-road-near%s_640x64.png" % sfx), (0, 296))
    if wet:
        # The puddle glint the game keeps under the far light (round 5 lane log).
        gl = L("prop_prologue-puddle-glint.png")
        bg.alpha_composite(gl, (road_far.FARLIGHT_X + 4, 320 + 1 - gl.height))
    nc = Image.open(NC).convert("RGBA").crop((0, 0, 128, 80))
    if not wet:
        place(bg, L("prop_prologue-cart.png"), 18)
        place(bg, L("prop_prologue-waymark-7.png"), 108)
        place(bg, L("prop_prologue-shrine.png"), 160)
        bg.alpha_composite(nc, (250 - 64, FEET - 79))
        place(bg, L("prop_prologue-signpost.png"), 300)
        place(bg, L("prop_prologue-waymark-5.png"), 352)
        place(bg, L("prop_prologue-tree.png"), 392)
        place(bg, L("prop_prologue-waymark-3.png"), 490)
        place(bg, L("prop_prologue-waymark-1.png"), 590)
        g = L("fg_prologue-grass_640x48.png")
    else:
        place(bg, L("prop_prologue-signpost-wet.png"), 96)
        place(bg, L("prop_prologue-waymark-1-wet.png"), 196)
        bg.alpha_composite(nc, (290 - 64, FEET - 79))
        place(bg, L("prop_prologue-tree-wet.png"), 352)
        g = L("fg_prologue-grass-wet_640x48.png")
    bg.alpha_composite(g, (0, 360 - g.height))
    return bg
