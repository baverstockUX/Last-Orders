#!/usr/bin/env python3
"""Hal Coalhand (tavern cast lane A): Brenna's brother, back from the
cistern, "sits by the forge" (dialogue-and-story.md B5). Seated on an
upturned cask, hood up, warming his hands; his lantern on the floor by his
boots. Cell 96 x 80, anchor (48, 79), faces right; 40 px tall seated (about
52 px standing: a big man next to Mara's 50 and the newcomer's 47).

Guide: raw/hal_HysF1VoalBZ1dCphdjga.jpg (layout and pose), look matched to
assets/art/portraits/hal.png. Built in two passes:
1. a MATERIAL map (hood, cloak, tunic, trousers) lit as soft volumes by
   mass.shade() (top-lit, quantised to each ramp, no 1 px tone clusters);
2. hand-placed palette-letter layers over it for everything that has to
   read: the face and beard, the hood's front edge, cloak folds, the rusted
   chain, the sleeve and hands per pose, cask, boots and lantern.
Then Tobin's passes (castlib.finish): outline, pocket Ink, orphan merge, and
the H5 hearthlight rim on the upper figure's top edges.

Ramps: hood C2/C3/C4/C5; cloak C1/C2/C3/C4; skin W3/W4/W5; beard W1/W2/W3
with N5/N6 grey strands; tunic and sleeves W1/W2/W3 with a W4 cuff;
trousers N3/N4/N5 (far leg N2/N3/N4); boots W1/W2/W3 on an N2 sole; cask
W2/W3/W4 staves with N4/N5/N6 hoops; chain W3/W4/W5 links; lantern
N2/N3/N4/N5 with a Hearthlight flame H4 to H6 (no cluster under 2 px).
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import castlib as cl  # noqa: E402
import mass  # noqa: E402
from castlib import L  # noqa: E402

X0, Y0 = 29, 39          # local (0, 0) in the cell; local row 39 is cell row 78
SPLIT = 12               # local rows above this rise and fall with breath

# D hood, S the hood's mouth, H hair, F face, B beard, C cloak, L tunic,
# P near trousers, p far trousers.
MAP = """
..........DDDDD......................
........DDDDDDDDD....................
.......DDDDDDDDDDDD..................
......DDDDDDDDDDDDDD.................
......DDDDDDDDDDDDDDD................
.....DDDDDDDDDDDDDDDDDD..............
.....DDDDDDDDDDSSSSSSSD..............
.....DDDDDDDDDDSHFFFFF...............
....DDDDDDDDDDDSHFFFFFF..............
....DDDDDDDDDDDSHFFFFFFF.............
....DDDDDDDDDDDSHFFFFFF..............
...CDDDDDDDDDDDSHBBBBBBB.............
...CCCDDDDDDDDDHBBBBBBBB.............
..CCCCCCCDDDDDDHBBBBBBBB.............
..CCCCCCCCCCCDDLLBBBBBBB.............
..CCCCCCCCCCCCLLLBBBBBBL.............
.CCCCCCCCCCCCCLLLLBBBBLL.............
.CCCCCCCCCCCCLLLLLLBBLLL.............
.CCCCCCCCCCCCLLLLLLLLLLL.............
CCCCCCCCCCCCCLLLLLLLLLLL.............
CCCCCCCCCCCCLLLLLLLLL................
CCCCCCCCCCCCPPPPPPPPPPPPPPPPP........
CCCCCCCCCCCPPPPPPPPPPPPPPPPPPP.......
CCCCCCCCCCCPPPPPPPPPPPPPPPPPPPP......
CCCCCCCCCCPPPPPPPPPPPPPPPPPPPPP......
CCCCCCCCCCPPPPPPPPPPPPPPPPPPPPP......
.CCCCCCCCPPPPPPPPPPPPPPPPPPPPP.......
..CCCCCC..........ppppp..PPPPP.......
...CCCC...........ppppp..PPPPP.......
..................ppppp..PPPPP.......
..................ppppp..PPPPP.......
..................ppppp..PPPPP.......
..................ppppp..PPPPP.......
"""
RAMPS = {"D": "tTuU", "C": "stTu", "S": "s", "H": "nw", "F": "aAB", "B": "nwaA",
         "L": "nwa", "P": "rRq", "p": "orR"}

CASK = L(X0, Y0 + 27, """
.........aAAAAAa..
........wAAaAAaAw.
.......wwaAaaAaaAw
..RqqgggggggggqqR.
..wAaawAaawAaawaw.
.wAAawAaawAaawAaaw
.wAAawAaawAaawAaaw
.wAAawAaawAaawAaaw
.wAAawAaawAaawAaaw
.RqqgggggggggggqqR
..wAaawAaawAaawaw.
..wwaawwaawwaawwn.
...nwwwnwwwnwwwn..
""")
FAR_BOOT = L(X0 + 17, Y0 + 33, """
.nwwwn..
nwwwwwn.
nwwwwwwn
nwwwwwwn
nwwwwwwn
oooooooo
""")
NEAR_BOOT = L(X0 + 24, Y0 + 32, """
nwwwwaa...
nwwwwwaa..
nwwwwwwaa.
nwwwwwwwaA
nwwwwwwwwa
nwwwwwwwwa
oooooooooo
""")
LANTERN = L(X0 + 32, Y0 + 30, """
..q..
.q.q.
.RRR.
RRqRR
r...R
r...R
r...R
r...R
RRRRR
orrro
""")
# Flame and glass glow inside the lantern's panes (flicker variants).
FLAMES = [
    L(X0 + 33, Y0 + 34, """
444
554
464
464
"""),
    L(X0 + 33, Y0 + 34, """
444
455
464
464
"""),
    L(X0 + 33, Y0 + 34, """
454
454
464
464
"""),
]

# The face in the hood's mouth: the hood's lit front edge (C4) and brim
# (C5), C1 shade under the brim, W1 hair at the temple, W4/W5 skin lit by
# the hearth, a W2 brow over a 2 px Ink eye (a squint), the nose to the front; the
# moustache and long beard W1/W2/W3 with N5/N6 grey strands. A "mouth"
# variant opens a W1 gap in the moustache (talk).
FACE = """
.....uUUUt
.usssssssT
usnAAwwB..
usnABeeBB.
usnaABABBB
usnwaAAaa.
usnwgwawaa
.snwagwawaw
..nwwawaqwn
...nwawagan
....nwawgn.
.....nwan..
......nn...
"""
FACE_MOUTH = """
..........
..........
..........
..........
..........
.......nn.
..........
"""

# Cloak folds (C1 creases with a C4 lit lip) and the hood's hem shadow.
FOLDS = L(X0, Y0 + 11, """
....uuuu.......
...ssstttuu....
...............
........s......
.......us......
.......us......
......us.......
......us.......
.....us........
.....us........
.....us........
....us.........
....us.........
.....s.........
""")
# Rusted chain over the shoulder and down the back (W4/W5 links, W1 gaps).
CHAIN = L(X0 + 2, Y0 + 12, """
..........nAB
........nAa..
......nAB....
....nAa......
...AB........
...an........
..nA.........
..aB.........
..n..........
..AB.........
..an.........
..nA.........
..aB.........
...n.........
""")

# Near forearm in a leather sleeve, elbow on the knee, W4 cuff at the wrist.
SLEEVE = L(X0 + 13, Y0 + 18, """
.waaaaaaaaaaAw
nwwwwwwwwwwwaw
nwwwwwwwwwwwwa
nnnnnnnnnnnnnn
""")
# Hand poses; (0, 0) is local (26, 14).
HANDS = {
    # both hands held out to the fire, the far hand higher and behind
    "warm": """
....aAB.
...aAABB
...aaAA.
AABAAABB
aAAAABBB
aaAAAAa.
.aaaa...
""",
    # the same, fingers lifted and spread
    "warm2": """
....aAB.
...aAAB.B
...aaAABB
AABAAAB..
aAAAABBB.
aaAAAAa..
.aaaa....
""",
    # rubbing: the hands together, palm over palm
    "rub": """
........
........
..aABB..
AABAAAB.
aAAABBB.
aaAAAa..
.aaa....
""",
    "rub2": """
........
........
.aABB...
AAAAAB..
aAABBBB.
aaAAAa..
.aaa....
""",
    # talking: the near hand raised, palm up and open
    "open": """
...B..B.
...BB.B.
....BBB.
...aABB.
AABAAA..
aAAAAa..
.aaa....
""",
}


def _layer(text, x, y):
    return L(X0 + x, Y0 + y, text)


def compose(f):
    br = f.get("br", 0)            # -1 breathes in (the hood rises 1 px)
    hd = f.get("hd", 0)            # extra head nod (talk), px down
    mat = mass.grid(X0, Y0, MAP)
    mat = mass.shift_rows(mat, Y0, Y0 + SPLIT, br + hd)
    g = mass.shade(mat, RAMPS)
    for lay in (CASK, FAR_BOOT, NEAR_BOOT, LANTERN, FLAMES[f.get("flame", 0)]):
        lay.paint(g)
    _layer(FACE, 14, 5 + br + hd).paint(g)
    if f.get("mouth"):
        _layer(FACE_MOUTH, 14, 5 + br + hd).paint(g)
    FOLDS.paint(g, only="stTuU", dy=0)
    CHAIN.paint(g, only="stTuU")
    SLEEVE.paint(g)
    hx, hy = f.get("at", (0, 0))
    _layer(HANDS[f.get("hand", "warm")], 26 + hx, 14 + hy).paint(g)
    return g


def cell(f):
    g = compose(f)
    g = cl.top_rim(g, above=Y0 + 24, skip="Kenoe5sqgR3456", drop_lone=True)
    return cl.to_img(cl.finish(g))


def F(**k):
    return k


# Idle, 8 x 170 ms: two slow breaths (the hood rises on 1-2 and 5-6), the
# hands held out, flexed, then rubbed once; the flame flickers throughout.
IDLE = [
    F(hand="warm", flame=0),
    F(hand="warm", br=-1, flame=1),
    F(hand="warm2", br=-1, flame=2),
    F(hand="warm2", flame=0),
    F(hand="rub", flame=1),
    F(hand="rub2", br=-1, flame=2),
    F(hand="rub", br=-1, flame=0),
    F(hand="warm", flame=1),
]
# Talk, 4 x 120 ms: the near hand raised open, the head nodding with the
# words and the moustache parting.
TALK = [
    F(hand="open", flame=0, mouth=True),
    F(hand="open", hd=1, flame=1),
    F(hand="open", at=(0, -1), flame=2, mouth=True),
    F(hand="open", hd=1, flame=0),
]
# Gesture (the signature), 8 frames: rubs his hands hard against the cold,
# then holds them out to the fire again.
GESTURE = [
    F(hand="rub", flame=0),
    F(hand="rub2", br=-1, flame=1),
    F(hand="rub", br=-1, flame=2),
    F(hand="rub2", br=-1, flame=0),
    F(hand="rub", flame=1),
    F(hand="rub2", flame=2),
    F(hand="warm2", br=-1, flame=0),
    F(hand="warm", flame=1),
]
ANIMS = {
    "idle": {"loop": True, "frame_ms": [170] * 8, "frames": IDLE},
    "talk": {"loop": True, "frame_ms": [120] * 4, "frames": TALK},
    "gesture": {"loop": False, "frame_ms": [110, 110, 110, 110, 110, 110, 200, 240], "frames": GESTURE},
}
FILES = {"idle": "patron_hal_idle_strip08.png", "talk": "patron_hal_talk_strip04.png",
         "gesture": "patron_hal_gesture_strip08.png"}
ORDER = ["idle", "talk", "gesture"]


def build(out_dir):
    anims = {k: {"loop": v["loop"], "frame_ms": v["frame_ms"], "cells": [cell(f) for f in v["frames"]]}
             for k, v in ANIMS.items()}
    return cl.write_sprite(out_dir, anims, FILES, ORDER), anims


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/castA/hal/out"
    spec, _ = build(out)
    print(spec["body"])
