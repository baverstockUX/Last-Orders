#!/usr/bin/env python3
"""The small traveller for the arrival (opening-story.md Scene 4; round 2
fixes from production/qa/evidence/prologue/critics/round1, item 8).

Drawn by hand to suit the title painting's scale (the door there is about
52 px tall), so the figure is 35 px from hood to boot, in a 48 x 48 cell with
the feet at bottom centre (24, 47). Faces right; the game flips it to walk
towards the door.

- char_prologue-traveller-small_walk_strip04.png: a 4-frame WALK (contact,
  down, passing, up), weary and hunched under a hood. The body drops 1 px on
  the down frame only (no head bob over 1 px). The planted foot moves back
  2 to 4 px a frame, so the feet stay put on the lane at walking speed.
- char_prologue-traveller-small_idle.png: one frame standing at the door.

Colours (master palette only, the Newcomer's own groups, art bible 5.2):
cloak Soot N2 with an Umbra N3 fold, hood hollow in Ink, Straw W6 rim on the
hood and shoulders only (4.6 rule 3), the amber scarf Honey W5 with Tan W4
shade trailing behind, a touch of Steel C3 tunic at the cloak's opening,
Dark oak W2 boots, and a 1 px Ink outline (8.2).
Deterministic. Usage: python3 traveller.py
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tools"))
from pal import rgba, outline, isolated, sweep  # noqa: E402

OUT = os.path.abspath(os.path.join(HERE, "..", "..", "scenes", "prologue"))
CELL = 48

HOOD_ART = [
    # Round 5 (round 4 critic A 8.3, B 8.2): a soft rounded hood with no
    # peak and no brow. The front edge steps back 1 px a row from the
    # crown into a dark opening (K) that cuts 2 px deep into the hood, with
    # a Tan cheek (F) inside it. The back of the hood drapes over the
    # shoulder as a cowl (rows 22 to 24, an Umbra underside), so hood and
    # shoulders read as one shape, not a cap on a cloak.
    "....XXXX....",
    "..XXXXXXXX..",
    ".XXXXXXXXXX.",
    ".XXXXXXXXXK.",
    "XXXXXXXXXKK.",
    "XXXXXXXXKKF.",
    "XXXXXXXXKKF.",
    ".XXXXXXXXKF.",
    "XXXXXXXXXX..",
    "XXXX........",
    ".XXX........",
]
# Round 6 (round 5 B 8.2): the hood lowered 1 row so the head is a smaller
# share of the figure. The low hood drops the third crown row; its cowl
# rows are the same, bottom-aligned on the shoulders. The full-height art is
# kept for the passing frame (the 1 px hood bob) and for the down frame,
# where the body drops 1 px under a crown that holds its row.
HOOD_LOW = HOOD_ART[:2] + HOOD_ART[3:]

# Material ids.
CLOAK, HOOD, HOLLOW, LEG, BOOT, SCARF, TUNIC, CHEEK = range(1, 9)

# Per frame: drop (1 px on the down frame only), lean (hood and shoulders
# 1 px forward of the feet in every walk frame), the hem's back corner
# flare and its front swing (opposite to the leading leg), the front hem
# row (lifted 1 px on contact and passing so the stride shows, round 4
# B 8.3), the legs as (foot, knee) for the planted and the swing leg, and
# the scarf tail's flap.
# Round 5 (round 4 A 8.1, B 8.1): the scarf tail is a short, 2 px wide
# cloth strip that leaves the knot under the cowl and hangs DOWN along the
# cloak's back edge at about 63 degrees from horizontal (3 px back over
# 6 rows). Only its last 2 rows break the silhouette. "flap" moves just
# those 2 rows back by 0 or 1 px per frame (1 px change frame to frame).
# The planted foot steps back exactly 3 px a frame: 29, 26, 23, 20, then
# 17 as the back foot of the next contact, so one 4-frame cycle carries the
# body 12 px. The game moves the sprite 12 px per cycle (3 px a frame).
# Round 6 (round 5 A 8.2, B 8.3): cloth follow-through. "sway" moves the
# whole hem 1 px (forward on contact, back on passing); the scarf tail's
# tip swings opposite to it ("flap", 1 px back on contact and down); "tall"
# picks the full-height hood (crown 1 px higher on passing, the hood bob).
# The swing leg lifts higher (foot 2 rows off the lane on passing and up)
# so the legs alternate clearly.
FRAMES = [
    # contact: front heel down at 29, back toe down at 17
    dict(drop=0, lean=1, sway=1, tall=False, hem=39, flap=1,
         legs=[((29, 47), (27, 42)), ((17, 47), (19, 42))]),
    # down: weight on the planted foot (26); back foot peels off
    dict(drop=1, lean=1, sway=0, tall=True, hem=40, flap=1,
         legs=[((26, 47), (25, 42)), ((19, 45), (21, 42))]),
    # passing: planted at 23, the swing knee high
    dict(drop=0, lean=1, sway=-1, tall=True, hem=39, flap=0,
         legs=[((23, 47), (23, 42)), ((25, 44), (26, 40))]),
    # up: planted at 20 and pushing off, the swing foot reaching
    dict(drop=0, lean=1, sway=0, tall=False, hem=40, flap=0,
         legs=[((20, 47), (21, 42)), ((29, 45), (28, 41))]),
]
IDLE = dict(drop=0, lean=1, sway=0, tall=False, hem=40, flap=0,
            legs=[((21, 47), (22, 42)), ((26, 47), (25, 42))])


def tail_pts(spec):
    """The scarf tail as (x, y, k) pixels before lean and drop, k the column
    (0 outer, 2 against the cloak): three columns wide (round 6, round 5
    A 8.1, B 8.1), stepping back 1 px every 2 rows from the knot (rows 25 to
    31); the last 2 rows flap."""
    pts = []
    for y, x in ((25, 16), (26, 16), (27, 15), (28, 15), (29, 15), (30, 14), (31, 14)):
        if y >= 30:
            x -= spec["flap"]
        pts += [(x + k, y, k) for k in range(3)]
    return pts


def frame(spec):
    d, ln = spec["drop"], spec["lean"]
    img = Image.new("L", (CELL, CELL), 0)
    dr = ImageDraw.Draw(img)
    # Legs (under the cloak): hip to knee to foot, 2 px wide; boots.
    hx, hy = 23, 36 + d
    for (foot, knee) in spec["legs"]:
        dr.line([(hx, hy), knee], fill=LEG, width=2)
        dr.line([knee, foot], fill=LEG, width=2)
    for (foot, knee) in spec["legs"]:
        fx, fy = foot
        dr.rectangle([fx - 1, fy - 1, fx + 2, fy], fill=BOOT)
    # The cloak (round 4: hem 2 px narrower, and 2 px shorter at the front
    # so the stride shows 4 to 6 px of leg).
    sw = spec["sway"]
    # Round 4: a hunched, narrower bell (13 px at the hem against 16 to 18
    # in round 3): the back slopes from the neck so the scarf knot sits
    # above it, the upper body leans 1 px forward of the hem, and the front
    # hem is 1 px shorter than the back.
    # Round 6 (round 5 B 8.2): shoulders 1 px wider each side over rows 24
    # to 28.
    cloak = [(19 + ln, 22 + d), (26 + ln, 22 + d), (29 + ln, 24 + d), (29 + ln, 28 + d), (28 + ln, 30 + d),
             (28 + sw, spec["hem"] + d), (22 + sw, 41 + d), (16 + sw, 41 + d), (16, 33 + d), (16 + ln, 28 + d),
             (16 + ln, 25 + d)]
    dr.polygon(cloak, fill=CLOAK)
    # Steel tunic at the cloak's opening (round 6, round 5 A 8.3, B 8.2):
    # a 2 x 2 at the chest, then a 1 px strip down the opening to row 32,
    # so the Newcomer's blue reads under the cloak, not as a badge.
    dr.rectangle([26 + ln, 25 + d, 27 + ln, 26 + d], fill=TUNIC)
    dr.rectangle([27 + ln, 27 + d, 27 + ln, 32 + d], fill=TUNIC)
    ids = np.asarray(img).copy()
    hood = HOOD_ART if spec["tall"] else HOOD_LOW
    hy0 = 25 + d - len(hood)
    for dy, line in enumerate(hood):
        for dx, ch in enumerate(line):
            if ch != ".":
                ids[hy0 + dy, 16 + ln + dx] = {"K": HOLLOW, "F": CHEEK}.get(ch, HOOD)
    # The scarf: a wrap round the front of the neck (rows 22 and 23,
    # forward of the cowl), a knot under the cowl's edge at the back
    # (row 24), then the tail hanging down the back.
    # Round 6 (round 5 A 8.1, B 8.1): the wrap is a 3-row band across the
    # whole neck and shoulder (2 Honey rows over a Tan row), the knot at
    # its back end.
    ids[22 + d, 19 + ln:27 + ln] = SCARF
    ids[23 + d, 17 + ln:28 + ln] = SCARF
    ids[24 + d, 16 + ln:28 + ln] = SCARF
    tail = tail_pts(spec)
    for (x, y, k) in tail:
        ids[y + d, x + ln] = SCARF
    a = np.zeros((CELL, CELL, 4), np.uint8)
    col = {CLOAK: "N4", HOOD: "N4", HOLLOW: "N1", LEG: "N2", BOOT: "W2", SCARF: "W5", TUNIC: "C3", CHEEK: "W4"}
    for k, v in col.items():
        a[ids == k] = rgba(v)
    body = (ids == CLOAK) | (ids == HOOD)
    op = ids > 0
    # Top key: a Dusk lit plane on the hood's crown and the upper back and
    # shoulders (rows 2 to 4 of each column's run), Ash folds below.
    up = np.zeros(body.shape, int)
    run = np.zeros(CELL, int)
    for y in range(CELL):
        run = np.where(body[y], run + 1, 0)
        up[y] = run
    a[body & (up >= 2) & (up <= 4)] = rgba("N5")
    # The hood's side: one Umbra shade curve behind the face opening (the
    # hood's inner edge), so the dome reads round.
    for (x, y) in ((24, 19), (24, 20), (25, 21)):
        if ids[y + d, x + ln] == HOOD:
            a[y + d, x + ln] = rgba("N3")
    # Two folds of different lengths, curving into the hem (round 4 A 8.4).
    for pts in ([(20, 28), (20, 30), (19, 32), (19, 34), (18 + sw, 36), (18 + sw, 39)],
                [(25, 31), (25, 33), (26, 35), (26 + sw, 38)]):
        for (x0, y0), (x1, y1) in zip(pts[:-1], pts[1:]):
            for y in range(y0, y1 + 1):
                x = x0 + ln if y < 33 else x0
                yy = y + d
                if ids[yy, x] == CLOAK:
                    a[yy, x] = rgba("N3")
    # The hem's underside in Umbra (shadow under the bell).
    hem = (ids == CLOAK) & ~np.roll(ids == CLOAK, -1, 0)
    a[hem] = rgba("N3")
    # Scarf shading: Honey on the lit top of the wrap, Tan below. The tail
    # is cloth: Honey W5 on its outer (lit) column, Tan W4 on the column
    # against the cloak, one step down on its last 2 rows, so it reads as a hanging
    # fold of fabric, clearly not the cloak's grey.
    sc = ids == SCARF
    a[sc] = rgba("W5")
    a[24 + d, 16 + ln:28 + ln] = rgba("W4")
    for (x, y, k) in tail:
        # Honey outer, Tan middle, Oak against the cloak; the last 2 rows
        # (the flapping end) one step down.
        c = ("W5", "W4", "W3")[k] if y < 30 else ("W4", "W3", "W2")[k]
        a[y + d, x + ln] = rgba(c)
    # The knot at the back of the wrap, over the tail's root: Oak, 2 px.
    a[24 + d, 17 + ln:19 + ln] = rgba("W3")
    # Tunic: one Damp pixel (lit), the rest Steel.
    a[25 + d:27 + d, 27 + ln] = rgba("C4")
    # Boots: Oak top and an Oak toe.
    bt = ids == BOOT
    a[bt & ~np.roll(bt, 1, 0)] = rgba("W3")
    for (foot, knee) in spec["legs"]:
        fx, fy = foot
        if ids[fy, fx + 2] == BOOT:
            a[fy, fx + 2] = rgba("W3")
    # Rims. Straw (W6) on the hood's crown and the shoulders' top edge and
    # down the back (4.6 rule 3, the Newcomer's rim); a Hearthlight rim on
    # the front edge (H5 on the brow, H4 down the cloak), the side that
    # faces the lit windows when the game flips the sprite.
    rim = np.zeros(body.shape, bool)
    for x in range(CELL):
        ys = np.nonzero(op[:, x])[0]
        if len(ys) and body[ys[0], x] and ys[0] < 24 + d:
            rim[ys[0], x] = True
    for y in range(13 + d, 40 + d):
        xs = np.nonzero(op[y])[0]
        if len(xs) and body[y, xs[0]]:
            rim[y, xs[0]] = True
    # Round 6 (round 5 B 8.1): no Straw on the back between rows 19 and 31,
    # where it merged with the scarf; that edge is Ash.
    gap = np.zeros(body.shape, bool)
    gap[19 + d:32 + d, :22 + ln] = True
    a[rim & gap & body] = rgba("N5")
    a[rim & ~gap] = rgba("W6")
    for y in range(16 + d, 40 + d):
        xs = np.nonzero(body[y])[0]
        if not len(xs):
            continue
        x = xs[-1]
        if y <= 18 + d:
            a[y, x] = rgba("H5")
        elif 24 + d <= y <= 28 + d and ids[y, x] == CLOAK:
            # Hood, shoulder and upper chest only (round 4 A 8.2); broken
            # under the arm.
            a[y, x] = rgba("H4")
        elif y >= spec["hem"] + d - 2 and ids[y, x] == CLOAK:
            # 2 H4 pixels on the hem's front corner.
            a[y, x] = rgba("H4")
    # The tail is hand-placed, so the orphan sweeps leave it and its own
    # Ink edge alone (the 45 degree stair of that edge is single pixels by
    # nature; the sweep used to eat it and grow the tail into a stick).
    tm = np.zeros(body.shape, bool)
    for (x, y, k) in tail:
        tm[y + d, x + ln] = True
    a = sweep(a, passes=3, keep=tm)
    before = a[..., 3] > 0
    a = outline(a, "N1", open_bottom=True)
    pad = np.pad(tm, 1)
    near = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    a = sweep(a, passes=4, keep=tm | (near & ~before))
    # Close the tail's Ink edge: where an edge pixel steps diagonally, fill
    # the transparent corner so the stair is 4-connected (no lone pixels).
    ink = np.all(a[..., :3] == np.array(rgba("N1")[:3]), -1) & (a[..., 3] > 0)
    zone = np.zeros_like(tm)
    ys, xs = np.nonzero(tm)
    zone[max(0, ys.min() - 2):ys.max() + 3, max(0, xs.min() - 2):xs.max() + 3] = True
    for y, x in zip(*np.nonzero(ink & zone)):
        if any(ink[y + dy, x + dx] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            continue
        for dx, dy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
            if ink[y + dy, x + dx]:
                for cy, cx in ((y, x + dx), (y + dy, x)):
                    if a[cy, cx, 3] == 0:
                        a[cy, cx] = rgba("N1")
                        ink[cy, cx] = True
                        break
                break
    return a


def main():
    os.makedirs(OUT, exist_ok=True)
    frames = [frame(f) for f in FRAMES]
    strip = np.concatenate(frames, 1)
    Image.fromarray(strip, "RGBA").save(os.path.join(OUT, "char_prologue-traveller-small_walk_strip04.png"))
    Image.fromarray(frame(IDLE), "RGBA").save(os.path.join(OUT, "char_prologue-traveller-small_idle.png"))
    for i, f in enumerate(frames):
        op = f[..., 3] > 0
        ys = np.nonzero(op.any(1))[0]
        print("frame %d: top %d bottom %d height %d, orphans %d" % (i, ys[0], ys[-1], ys[-1] - ys[0] + 1, int(isolated(f).sum())))


if __name__ == "__main__":
    main()
