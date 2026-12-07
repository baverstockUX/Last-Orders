#!/usr/bin/env python3
"""Pip, the pot-boy (tavern cast lane A): 36 px standing, cell 96 x 80,
anchor (48, 79), faces right. A tray of two pewter tankards on his near
hand at chest height, the other arm at his side; he patrols the floor
(tavern_view: 770 to 920 px at 40 px/s), so he has a walk as well as the
idle and talk loops, and a signature gesture (lifts the tray with a grin).

Guide: raw/pip_9DcqJJODHCjXLGvx7kg5.jpg (pose and costume), look matched to
assets/art/portraits/pip.png. Built like Hal (hal.py): a material map lit
by mass.shade(), hand-placed palette-letter layers over it for the cap,
face, braces, apron, arms, tray and tankards; legs drawn per pose; then
castlib.finish and the H5 rim on the upper figure.

Ramps: cap W1/W2/W3/W4; hair W2/W3/W4; skin W3/W4/W5/W6; shirt
W4/W5/W6; braces W1/W2; apron N6/N7/N8; trousers and boots W1/W2/W3 (far
leg N2/W1/W2) on an N2 sole; tray W1/W2/W4; tankards N3/N4/N5/N6/N7.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import castlib as cl  # noqa: E402
import mass  # noqa: E402
from castlib import L  # noqa: E402

X0, Y0 = 40, 43          # local (0, 0); local row 35 is cell row 78
HEAD_CUT = 12            # rows above move with breath and nods
BODY_CUT = 28            # rows above bob with the walk

# Q cap, Y hair, F face, S shirt, J braces, A apron, T trousers (under the
# apron; the legs below the hem are drawn per pose).
MAP = """
.....QQQQQ..............
...QQQQQQQQQ............
..QQQQQQQQQQQ...........
..QQQQQQQQQQQQ..........
.QQQQQQQQQQQQQQ.........
.YYYFFFFFFFFF...........
.YYYFFFFFFFFF...........
..YYFFFFFFFFF...........
..YYFFFFFFFFFF..........
...YFFFFFFFFF...........
....FFFFFFFF............
.....FFFFFFF............
...SSSSSSSSSS...........
..SSSSSSSSSSSS..........
.SSSSSSSSSSSSS..........
.SSSJSSAAAAAJS..........
.SSSJSAAAAAAJ...........
.SSSJAAAAAAAAJ..........
.SSSJAAAAAAAA...........
.SSTJAAAAAAAA...........
..TTAAAAAAAAA...........
..TTAAAAAAAAA...........
..TTAAAAAAAAAA..........
..TTAAAAAAAAAA..........
..TTAAAAAAAAAA..........
..TTAAAAAAAAAA..........
..TTAAAAAAAAAAA.........
..TTAAAAAAAAAAA.........
"""
RAMPS = {"Q": "nwaA", "Y": "aAb", "F": "aAB", "S": "ABb", "A": "ghH", "J": "nw", "T": "nwa"}

# Cap (W1 band, W4 crown light, peak to the front), sandy hair under it,
# the face lit W5 with a W6 cheek, 2 px Ink eye, W3 ear and smile.
HEAD = """
.....nwwwa......
...nnwwwaaAa....
..nwwwwwaaaAa...
.nwwwwwwwaaaAa..
.nnnnnnnnnwwaAAa
.waAABBBBnnnn...
.wwaABBBBbBBB...
..waaABBbBBeB...
..wAaABBbBBeBb..
...waABBBBBBA...
....aABBBaaA....
.....aABBBB.....
"""
BLINK = """
................
................
................
................
................
................
................
...........B....
...........a....
"""
MOUTH = """
................
................
................
................
................
................
................
................
................
................
.........nn.....
"""
GRIN = """
................
................
................
................
................
................
................
...........a....
..........aB....
...........a....
........aaa.....
"""
# Shirt, braces, apron bib, its W-tie at the waist and the skirt with folds.
BODY = L(0, 12, """
...AbbAhhbbA....
..AbbbhAAhbbA...
.ABbbbbhhbbbB...
.AbbnbbhhhhnB...
.AbbnbhhhhhhnB..
.abbnhHhhhhhhn..
.aBbnhHhhhhhh...
.aaanhhhhhhhh...
.ggggggggggggg..
.hhggHhhhghhh...
..gghHhhhghhh...
..nwhHhhhghhhh..
..nwhhhhhghhhh..
..nwhhhhhghhhh..
..nwhhhhhghhhh..
..nwhhhhhgghhhg.
""")
# The free arm at his side: rolled sleeve, forearm, loose fist; swing -1
# back, +1 forward (walk).
FREE = {
    0: """
.AB.
ABb.
ABb.
Abb.
abb.
bbb.
.AA.
.AB.
.AB.
aAB.
aAa.
""",
    1: """
.AB..
ABb..
ABb..
AbbA.
abbB.
.bbbA
..ABA
..AAB
...aB
...aA
""",
    -1: """
.AB.
ABb.
ABb.
Abb.
abb.
bbb.
AA..
AB..
AB..
aB..
aa..
""",
}
FREE_X = {0: 0, 1: 0, -1: -1}
# Tray of two pewter tankards (N3 to N7) on a W4-edged board.
TRAY = """
......hhhh.
hhhh..gggqr
gggqr.ggqqRr
ggqqrrggqqR.r
ggqqr.ggqqRr.
gggqR.ggqqR..
AAAAAAAAAAAa
nwwwwwwwwwwn
"""
# Tray arm: the sleeve down to the elbow, then the forearm (2 px, W5 top,
# W4 under) out to the palm under the tray's board; lift raises the tray
# up and forward and the forearm follows.
SLEEVE = """
.bbA
bbbA
bbbA
bbbA
BBBA
BBBA
.ABB
"""
TRAY_AT = {0: (15, 9), 1: (16, 7), 2: (17, 5)}
ELBOW = (12, 18)


def _arm(g, lift, dy):
    tx, ty = TRAY_AT[lift]
    _paint(g, SLEEVE, 9, 12 + dy)
    hx, hy = tx + 2, ty + 8 + dy           # palm row, just under the board
    ex, ey = ELBOW[0], ELBOW[1] + dy
    n = max(abs(hx - ex), abs(hy + 1 - ey), 1)
    for i in range(n + 1):
        x = round(ex + (hx - ex) * i / n)
        y = round(ey + (hy + 1 - ey) * i / n)
        g[Y0 + y, X0 + x] = "B"
        if g[Y0 + y + 1, X0 + x] in ".BbghHnw":
            g[Y0 + y + 1, X0 + x] = "A"
    _paint(g, "aBBA", hx, hy)


BOOT = ("nwwa.", "nwwaa", "ooooo")
BOOT_FAR = ("onwn.", "onwwn", "ooooo")


def _leg(g, knee, ankle, lift, near, dy):
    """Shin (3 px) from the knee under the apron to the ankle, then the
    boot; lift raises the foot off the floor (heel up for 1, toe up 2)."""
    shin = "wwa" if near else "onw"
    (kx, ky), (ax, ay) = knee, ankle
    ky += dy
    n = max(abs(ax - kx), abs(ay - ky), 1)
    for i in range(n + 1):
        x = round(kx + (ax - kx) * i / n)
        y = round(ky + (ay - ky) * i / n) - lift
        for k, c in enumerate(shin):
            g[Y0 + y, X0 + x + k] = c
    boot = BOOT if near else BOOT_FAR
    for j, row in enumerate(boot):
        for i, c in enumerate(row):
            if c != ".":
                g[Y0 + ay - lift + 1 + j - 1, X0 + ax - 1 + i] = c


# Leg poses: (near knee, near ankle, near lift, far knee, far ankle, far lift)
LEGS = {
    "stand": ((8, 28), (8, 33), 0, (4, 28), (4, 33), 0),
    "contact": ((9, 28), (11, 33), 0, (4, 28), (1, 33), 0),
    "down": ((9, 28), (10, 33), 0, (5, 28), (3, 33), 0),
    "pass": ((8, 28), (8, 33), 0, (6, 28), (6, 33), 2),
    "contact2": ((6, 28), (2, 33), 0, (7, 28), (10, 33), 0),
    "down2": ((7, 28), (4, 33), 0, (7, 28), (9, 33), 0),
    "pass2": ((6, 28), (5, 33), 2, (6, 28), (7, 33), 0),
    "toes": ((8, 28), (8, 33), 0, (4, 28), (4, 33), 0),
}


def _paint(g, text, x, y, only=None):
    L(X0 + x, Y0 + y, text).paint(g, only=only)


def compose(f):
    bob = f.get("bob", 0)          # whole body above the hem (walk, toes)
    br = f.get("br", 0)            # head and shoulders (breath, nod)
    lift = f.get("lift", 0)
    mat = mass.grid(X0, Y0, MAP)
    mat = mass.shift_rows(mat, Y0, Y0 + BODY_CUT, bob)
    mat = mass.shift_rows(mat, Y0, Y0 + HEAD_CUT + bob, br)
    g = mass.shade(mat, RAMPS)
    legs = LEGS[f.get("legs", "stand")]
    nk, na, nl, fk, fa, fl = legs
    _leg(g, fk, fa, fl, False, bob)
    _leg(g, nk, na, nl, True, bob)
    BODY.paint(g, dx=X0, dy=Y0 + bob)
    sw = f.get("swing", 0)
    _paint(g, FREE[sw], FREE_X[sw], 12 + bob)
    hy = bob + br
    _paint(g, HEAD, 0, hy)
    if f.get("blink"):
        _paint(g, BLINK, 0, hy)
    if f.get("mouth"):
        _paint(g, MOUTH, 0, hy)
    if f.get("grin"):
        _paint(g, GRIN, 0, hy)
    tx, ty = TRAY_AT[lift]
    _paint(g, TRAY, tx, ty + bob)
    _arm(g, lift, bob)
    return g


def cell(f):
    g = compose(f)
    g = cl.top_rim(g, above=Y0 + 16, skip="Kenoe5sqgRhA3456", drop_lone=True)
    return cl.to_img(cl.finish(g))


def F(**k):
    return k


# Idle, 8 x 160 ms: a breath (head and shoulders up 1 px on 2 to 4), a
# bounce on his toes (5, 6), a blink on 7.
IDLE = [
    F(),
    F(),
    F(br=-1),
    F(br=-1),
    F(br=-1),
    F(legs="toes", bob=-1),
    F(legs="toes", bob=-1),
    F(blink=True),
]
# Talk, 4 x 120 ms: mouth open on 0 and 2, a nod on 1 and 3.
TALK = [
    F(mouth=True),
    F(br=1),
    F(mouth=True),
    F(br=1, blink=True),
]
# Walk, 6 x 110 ms at 40 px/s (one stride per 0.66 s, 26 px): contact,
# down, passing for each leg; the free arm swings against the legs and the
# body rises 1 px on the passing frames.
WALK = [
    F(legs="contact", swing=-1),
    F(legs="down", swing=-1, bob=1),
    F(legs="pass", swing=0, bob=-1),
    F(legs="contact2", swing=1),
    F(legs="down2", swing=1, bob=1),
    F(legs="pass2", swing=0, bob=-1),
]
# Gesture (signature), 8 frames: hoists the tray up with a grin, holds it,
# lets it down.
GESTURE = [
    F(lift=1),
    F(lift=2, br=-1, grin=True),
    F(lift=2, br=-1, grin=True, legs="toes", bob=-1),
    F(lift=2, br=-1, grin=True, legs="toes", bob=-1),
    F(lift=2, grin=True),
    F(lift=1, grin=True),
    F(),
    F(blink=True),
]
ANIMS = {
    "idle": {"loop": True, "frame_ms": [160] * 8, "frames": IDLE},
    "talk": {"loop": True, "frame_ms": [120] * 4, "frames": TALK},
    "walk": {"loop": True, "frame_ms": [110] * 6, "frames": WALK},
    "gesture": {"loop": False, "frame_ms": [120, 120, 160, 320, 160, 120, 120, 160], "frames": GESTURE},
}
FILES = {"idle": "patron_pip_idle_strip08.png", "talk": "patron_pip_talk_strip04.png",
         "walk": "patron_pip_walk_strip06.png", "gesture": "patron_pip_gesture_strip08.png"}
ORDER = ["idle", "talk", "walk", "gesture"]


def build(out_dir):
    anims = {k: {"loop": v["loop"], "frame_ms": v["frame_ms"], "cells": [cell(f) for f in v["frames"]]}
             for k, v in ANIMS.items()}
    return cl.write_sprite(out_dir, anims, FILES, ORDER), anims


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/castA/pip/out"
    spec, _ = build(out)
    print(spec["body"])
