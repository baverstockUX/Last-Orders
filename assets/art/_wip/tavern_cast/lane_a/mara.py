#!/usr/bin/env python3
"""Mara Vell, the barkeep (tavern cast lane A): 50 px standing, cell 96 x 80,
anchor (48, 79), faces right. Built from palette-letter layers on Old Tobin's
recipe (castlib.py). Guide: raw/mara_pzmntqn55c1E4RUUFy1f.jpg traced at 50 px
(trace.py), redrawn by hand; look matched to assets/art/portraits/mara.png.

Materials (3 tones and the H5 rim each): skin W3/W4/W5; hair N2/W1/W2;
blouse W5/W6 (W3 in the deepest fold); bodice F1/F2 with W5 laces; skirt
W1/W2/W3; apron N6/N7; boots W1/W2/W3; pewter tankard N4/N5/N6 with an N7
lip; cloth N7/N6; keys N5/N6; gold ring F5.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import castlib as cl  # noqa: E402
from castlib import L, S  # noqa: E402

# == static lower body ==

BOOTS = S({
    76: [(42, "wwa"), (51, "wwaa")],
    77: [(41, "nwwa"), (50, "nwwaaa")],
    78: [(41, "nnnnn"), (50, "nnnnnnn")],
})


def skirt_layer():
    """Skirt and apron as edges per row, then shading by rule: W3 over the
    hip, W2, W1 down the back and in two folds; the apron N7 with N6 at its
    back edge, one fold and its hem; the W5-ended apron string at the waist."""
    left = {56: 42, 57: 42, 58: 41, 59: 41, 60: 41, 61: 41, 62: 40, 63: 40, 64: 40, 65: 40,
            66: 39, 67: 39, 68: 39, 69: 39, 70: 38, 71: 38, 72: 38, 73: 38, 74: 37, 75: 37}
    right = {56: 54, 57: 54, 58: 54, 59: 55, 60: 55, 61: 55, 62: 55, 63: 55, 64: 56, 65: 56,
             66: 56, 67: 56, 68: 56, 69: 57, 70: 57, 71: 57, 72: 57, 73: 57, 74: 56, 75: 56}
    apron_l = 50
    segs = {55: [(43, "gggggggghhhh")]}
    for y in range(56, 76):
        l, r = left[y], right[y]
        row = []
        for x in range(l, r + 1):
            if x >= apron_l and y <= 73:
                c = "h"
                if x == apron_l or y == 73 or (x == 53 and 59 <= y <= 72) or (x == 55 and 65 <= y <= 72):
                    c = "g"
            else:
                c = "w"
                if x <= l + 1 or y >= 74:
                    c = "n"
                elif x in (43, 46) and y >= 62 + (x - 43):
                    c = "n"
                elif y <= 57:
                    c = "a"
            row.append(c)
        segs[y] = [(l, "".join(row))]
    return S(segs)


SKIRT = skirt_layer()

# Keys on an iron ring at the near hip, hanging over the skirt.
KEYS = S({
    56: [(45, "qg")],
    57: [(44, "g.q")],
    58: [(44, "qg")],
    59: [(45, "g")],
    60: [(45, "gq")],
})

# == torso ==

# Neck (W3/W4), the blouse's puffed sleeve and gathered front (W5/W6, W3 in
# the deepest fold), the bodice F1/F2 laced up the front, and the bare
# upper arm (W4, W3 under) down to the elbow; the forearm is a limb.
TORSO = L(41, 42, """
.......aAA......
....bbbaAAB.....
...bbbbBaBbb....
..fbbbbbBabbB...
.ffbbbbbBaFbbB..
.ffBbbbBBaFFFFF.
.ffaBBBBafFFFFFF
.fffaaaaffFFFFFF
.fffAAfffFFFFFF.
.fffAAffFFFFFF..
.fffAafFFFFFFB..
..ffAAfFFFFFF...
..ffaafFFFFF....
..ffffffffff....
...ffffffff.....
""")

# Braid: plaited clumps (W2 lit top, W1, N2 under) down the back from the
# nape, tied off with a W5 band; it lags the breath by a frame.
BRAID = L(40, 41, """
.nw.
nww.
onn.
nww.
onn.
nww.
onn.
nww.
onn.
.BB.
.nw.
.on.
..n.
""")

# == head ==

# Profile facing right: dark hair pulled back (W1, W2 lit strands, N2
# under), the ear framed by hair, W5 forehead light, 2 px Ink eye, nose,
# lips (W3) and chin.
HEAD = L(43, 31, """
....nnnn.....
..nnwwwnn....
.nnwwnnnnn...
nnwnnnnnnnn..
nnnnnnnnnAA..
nwnnnnnnABBA.
nnnnonnAAAAA.
onnoaAnAAeAA.
onnoaanAAeAAA
.onnoaAAAAAA.
..onnnaAAAaA.
...on.aAAAA..
......aaa....
""")

# == arms and props ==

TANK_BODY = L(0, 0, """
hhhhh
gqqqR
gqqqR
gqqqR
gqqqR
RRRRR
""")
HANDLES = {
    "right": L(5, 1, """
qq
.q
qq
"""),
    "left": L(-2, 1, """
qq
q.
qq
"""),
    "front": L(2, 1, """
g
g
g
"""),
    "back": None,
}
# The far hand under the tankard's base.
FAR_HAND = L(0, 5, """
.AA
""")


def pts_layer(pts):
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    x0, y0 = min(xs), min(ys)
    rows = ["".join(pts.get((x, y), ".") for x in range(x0, max(xs) + 1)) for y in range(y0, max(ys) + 1)]
    return cl.Layer(x0, y0, rows)


def tankard_layer(tx, ty, handle):
    g = {}
    for lay in (FAR_HAND, TANK_BODY, HANDLES[handle]):
        if lay is None:
            continue
        for j, row in enumerate(lay.rows):
            for i, c in enumerate(row):
                if c != ".":
                    g[(tx + lay.x0 + i, ty + lay.y0 + j)] = c
    return pts_layer(g)


ELBOW = (45, 53)


def limb(p0, p1, top="A", under="a"):
    """A 2 px forearm from p0 to p1: [top] on its upper row, [under] below."""
    (x0, y0), (x1, y1) = p0, p1
    n = max(abs(x1 - x0), abs(y1 - y0), 1)
    pts = {}
    for i in range(n + 1):
        x = round(x0 + (x1 - x0) * i / n)
        y = round(y0 + (y1 - y0) * i / n)
        pts[(x, y)] = top
        if (x, y + 1) not in pts or pts[(x, y + 1)] != top:
            pts[(x, y + 1)] = under
    for (x, y), c in list(pts.items()):
        if c == under and (x, y - 1) not in pts:
            pts[(x, y)] = top
    return pts


# Near hand glyphs, (0, 0) at the knuckles' top-left; the wrist joins at
# (-1, 1). "rub": the cloth balled over the tankard; "open": palm up in a
# talking gesture, the cloth over the wrist; "hang": the cloth hanging from
# the hand at her side.
HANDS = {
    "rub": L(0, 0, """
BBhh
AAhhh
aAhgh
..hg.
...g.
"""),
    "open": L(0, 0, """
.BBB.
BAAAB
aAAaa
.hh..
.hg..
..g..
"""),
    "hang": L(0, 0, """
BA
Aa
hh
hg
gh
.g
"""),
}


def compose(f):
    g = cl.blank()
    br = f.get("br", 0)        # breath: upper body up 1 px
    bd = f.get("bd", (0, 0))   # braid offset (lags the breath)
    hd = f.get("hd", (0, 0))   # head offset on top of the breath
    tx, ty = f.get("tank", (55, 49))
    if f.get("far_arm"):   # behind the torso: only the reach past the bust shows
        arm = limb((50, 46 - br), (tx, ty + 4 - br), "A", "A")
        arm.update({(x, y + 2): "a" for (x, y) in list(arm) if (x, y + 2) not in arm})
        pts_layer(arm).paint(g)
    TORSO.paint(g, dy=-br)
    BRAID.paint(g, dx=bd[0], dy=bd[1] - br)
    SKIRT.paint(g)
    KEYS.paint(g)
    BOOTS.paint(g)
    tankard_layer(tx, ty - br, f.get("handle", "right")).paint(g)
    hand = f.get("hand", "rub")
    cx, cy = f.get("at", (52, 51))
    ex, ey = ELBOW
    pts_layer(limb((ex, ey - br), (cx - 1, cy + 1 - br))).paint(g)
    HANDS[hand].paint(g, dx=cx, dy=cy - br)
    HEAD.paint(g, dx=hd[0], dy=hd[1] - br)
    hx, hy = 43 + hd[0], 31 + hd[1] - br
    if f.get("blink"):
        g[hy + 7, hx + 9] = "A"
        g[hy + 8, hx + 9] = "a"
    if f.get("mouth"):
        g[hy + 10, hx + 10] = "n"
        g[hy + 10, hx + 9] = "n"
    return g


def cell(f):
    g = compose(f)
    g = cl.top_rim(g, above=60, skip="Kenoe5hgqR")
    return cl.to_img(cl.finish(g))


def F(**k):
    return k


# Idle: polishing. The cloth hand rubs round the tankard's near face in a
# small circle while the far hand turns it (the handle swings right, back,
# left, front); the chest rises 1 px over frames 2 to 5 and the braid
# follows a frame late; a blink on frame 7.
_AT = [(52, 51), (53, 50), (54, 51), (53, 52)] * 2
_HANDLE = ["right", "right", "back", "back", "left", "left", "front", "front"]
_BR = [0, 0, 1, 1, 1, 1, 0, 0]
_BD = [(0, 0), (0, 0), (0, 1), (0, 0), (0, 0), (0, 0), (0, -1), (0, 0)]
IDLE = [F(at=_AT[i], handle=_HANDLE[i], br=_BR[i], bd=_BD[i], blink=(i == 7)) for i in range(8)]

# Talk: the cloth hand leaves the tankard and opens palm up, bobbing with
# the words; mouth open on 0 and 2; head lifts 1 px on 1.
TALK = [
    F(hand="open", at=(54, 46), mouth=1, handle="front"),
    F(hand="open", at=(54, 45), hd=(0, -1), handle="front"),
    F(hand="open", at=(55, 45), mouth=1, br=1, handle="front"),
    F(hand="open", at=(54, 46), br=1, bd=(0, 1), handle="front"),
]

# Gesture (the idle timer's "glance"): she lifts the tankard to eye level,
# looks into it against the light, then back to polishing; the cloth hand
# drops to her side meanwhile. Last frame equals idle frame 0.
GESTURE = [
    F(at=(52, 51), handle="right", hd=(0, 0)),
    F(hand="hang", at=(46, 56), tank=(56, 44), far_arm=1, handle="right"),
    F(hand="hang", at=(46, 56), tank=(59, 36), far_arm=1, handle="right", hd=(0, -1)),
    F(hand="hang", at=(46, 56), tank=(60, 32), far_arm=1, handle="front", hd=(0, -1), br=1),
    F(hand="hang", at=(46, 56), tank=(60, 32), far_arm=1, handle="left", hd=(0, -1), br=1, blink=1),
    F(hand="hang", at=(46, 56), tank=(57, 41), far_arm=1, handle="right"),
    F(at=(52, 51), handle="right", tank=(55, 48)),
    dict(IDLE[0]),
]

ANIMS = {
    "idle": {"loop": True, "frame_ms": [160] * 8, "frames": IDLE},
    "talk": {"loop": True, "frame_ms": [120] * 4, "frames": TALK},
    "gesture": {"loop": False, "frame_ms": [120, 140, 160, 480, 220, 160, 140, 120], "frames": GESTURE},
}
FILES = {"idle": "patron_mara_idle_strip08.png", "talk": "patron_mara_talk_strip04.png",
         "gesture": "patron_mara_gesture_strip08.png"}
ORDER = ["idle", "talk", "gesture"]


def build(out_dir):
    anims = {k: {"loop": v["loop"], "frame_ms": v["frame_ms"], "cells": [cell(f) for f in v["frames"]]}
             for k, v in ANIMS.items()}
    return cl.write_sprite(out_dir, anims, FILES, ORDER), anims


def scene_preview(path, frames=(0,), hero_x=214):
    import scene
    imgs = [(cell(IDLE[i]), cl.ANCHOR, 250 + 0 * k, False) for k, i in enumerate(frames[:1])]
    c = scene.compose(imgs, hero_x=hero_x)
    c.crop((180, 220, 380, 310)).resize((600, 270), 0).save(path)


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/castA/mara"
    spec, _ = build(out)
    print(spec["body"])
