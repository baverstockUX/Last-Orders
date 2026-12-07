#!/usr/bin/env python3
"""Polish B, lane 6A: Act 2 (Cistern) and Act 3 (Vault gaming hall) tilesets,
drawn at 1:1 in code. No generation, no downloaded art.

Atlas contract (src/gameplay/rooms/room_tileset.gd, manifest-environments.md
"Tileset layout"), 16 x 16 cells, 8 columns, 128 x 160:
  row 0: 8 top-surface variants      row 1: 8 interior fill variants
  row 2: one-way left, middle, right, spikes, bottles, candle, cobweb, cask
  row 3: top-left cap, top-right cap, single-width top, left face, right
         face, ceiling underside, ceiling left, ceiling right
  rows 4 to 9: the 47-tile blob set in ascending mask order plus one spare
         fill (bits N=1 NE=2 E=4 SE=8 S=16 SW=32 W=64 NW=128).

Act 2: big dressed ashlar in the cold C ramp with a Drowned Teal weed lip,
capstones on every walkable top, verdigris bronze grating for the one-way
catwalks. Act 3: a dark oak raised-panel wainscot, panels two tiles
wide and two tall with stiles and rails on a 32 px grid (the atlas carries a
set of tops, fills and blob cells per panel quarter, rows 10 to 33),
a velvet runner lip over a gilt nosing, felt-topped brass shelves for the
one-way platforms.

Run from the repo root: python3 assets/art/_wip/polish_b/tiles/build_tiles.py
Writes assets/art/tiles/act2|act3/{tiles.png,blob47.json}.
"""
import hashlib
import json
import os

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
S = 16

MASTER = {
    "N1": "0E0A12", "N2": "1C1622", "N3": "2E2536", "N4": "463B4F", "N5": "6A5E6E", "N6": "988C94",
    "N7": "CBBFB8", "N8": "F4EDE1", "W1": "3A1F1A", "W2": "5C3324", "W3": "85502F", "W4": "B07444",
    "W5": "D9A066", "W6": "F2CF8C", "F1": "4A1420", "F2": "7A1F2B", "F3": "B3322F", "F4": "E0602F",
    "F5": "F7A13B", "F6": "FFE27A", "C1": "142033", "C2": "1F3550", "C3": "2F5470", "C4": "4C7F94",
    "C5": "7FB3B8", "C6": "C2E3DC", "L1": "25381F", "L2": "4F6B2E", "L3": "94B04A", "A1": "3D2459",
    "A2": "6B3F8C", "A3": "A574C9",
}
RAMP_T = {"T1": "08181C", "T2": "0F3036", "T3": "175058", "T4": "23787A", "T5": "4FA9A0", "T6": "A6E0CC"}
RAMP_V = {"V1": "1A0B1E", "V2": "3A1238", "V3": "631C55", "V4": "8E2C6E", "V5": "C04F8A", "V6": "F08CB4"}
HX = dict(MASTER)
HX.update(RAMP_T)
HX.update(RAMP_V)
C = {k: np.array([int(v[i:i + 2], 16) for i in (0, 2, 4)] + [255], np.uint8) for k, v in HX.items()}
CLEAR = np.zeros(4, np.uint8)
N, NE, E, SE, SO, SW, WE, NW = 1, 2, 4, 8, 16, 32, 64, 128


def tile():
    return np.zeros((S, S, 4), np.uint8)


def px(t, x, y, c):
    if 0 <= y < t.shape[0] and 0 <= x < t.shape[1]:
        t[y, x] = CLEAR if c is None else C[c]


def rect(t, x0, y0, x1, y1, c):
    for y in range(y0, y1):
        for x in range(x0, x1):
            px(t, x, y, c)


def pts(t, c, coords):
    for (x, y) in coords:
        px(t, x, y, c)


def rows(t, x0, y0, art, key):
    """Paints ASCII art: each char maps through key to a colour id; ' ' and
    '.' are skipped."""
    for dy, line in enumerate(art):
        for dx, ch in enumerate(line):
            if ch in key:
                px(t, x0 + dx, y0 + dy, key[ch])


# ------------------------------------------------------------------ blob

def blob_masks():
    out = set()
    for m in range(256):
        k = m
        if not (k & N and k & E):
            k &= ~NE
        if not (k & SO and k & E):
            k &= ~SE
        if not (k & SO and k & WE):
            k &= ~SW
        if not (k & N and k & WE):
            k &= ~NW
        out.add(k)
    return sorted(out)


BLOB = blob_masks()
assert len(BLOB) == 47


def blob_tile(mask, top, fill, ed):
    """One blob tile from a top-surface and a fill variant. ed: dark (open
    edge), shade (the row or column beside it), lipc (lip colours), lip_h,
    under(t, mask) optional hook dressing an open underside."""
    t = (top if not (mask & N) else fill).copy()
    lip_h = ed["lip_h"] if not (mask & N) else 0
    if not (mask & WE):
        for y in range(lip_h, S):
            t[y, 0] = C[ed["dark"]]
            t[y, 1] = C[ed["shade"]]
    if not (mask & E):
        for y in range(lip_h, S):
            t[y, S - 1] = C[ed["dark"]]
            t[y, S - 2] = C[ed["shade"]]
    if not (mask & SO):
        for x in range(S):
            t[S - 1, x] = C[ed["dark"]]
            if not (x == 0 and not mask & WE) and not (x == S - 1 and not mask & E):
                t[S - 2, x] = C[ed["shade"]]
        if "under" in ed:
            ed["under"](t, mask)
    # rounded outer corners
    if not (mask & N) and not (mask & WE):
        t[0, 0] = CLEAR
        t[1, 0] = C[ed["lipc"][1]]
    if not (mask & N) and not (mask & E):
        t[0, S - 1] = CLEAR
        t[1, S - 1] = C[ed["lipc"][1]]
    if not (mask & SO) and not (mask & WE):
        t[S - 1, 0] = CLEAR
    if not (mask & SO) and not (mask & E):
        t[S - 1, S - 1] = CLEAR
    # inner corners: a dark notch with a shade step where the open diagonal touches
    d, s = C[ed["dark"]], C[ed["shade"]]
    if mask & N and mask & WE and not (mask & NW):
        t[0, 0] = d; t[1, 0] = d; t[0, 1] = d; t[2, 0] = s; t[0, 2] = s; t[1, 1] = s
    if mask & N and mask & E and not (mask & NE):
        t[0, S - 1] = d; t[1, S - 1] = d; t[0, S - 2] = d; t[2, S - 1] = s; t[0, S - 3] = s; t[1, S - 2] = s
    if mask & SO and mask & WE and not (mask & SW):
        t[S - 1, 0] = d; t[S - 2, 0] = d; t[S - 1, 1] = d
    if mask & SO and mask & E and not (mask & SE):
        t[S - 1, S - 1] = d; t[S - 2, S - 1] = d; t[S - 1, S - 2] = d
    return t


def place(atlas, t, col, row):
    atlas[row * S:(row + 1) * S, col * S:(col + 1) * S] = t


def blob_rows(atlas, tops, fills, ed, row0=4):
    """Edge and corner tiles repeat along a wall, so they are cut from the
    plain variants only (ed["plain_tops"], ed["plain_fills"]): a decorated
    variant here would stamp its mark on every tile of a column."""
    table = {}
    pt, pf = ed["plain_tops"], ed["plain_fills"]
    for i, m in enumerate(BLOB):
        col, row = i % 8, row0 + i // 8
        place(atlas, blob_tile(m, tops[pt[i % len(pt)]], fills[pf[(i * 3) % len(pf)]], ed), col, row)
        table[str(m)] = [col, row]
    place(atlas, fills[0], 7, row0 + 5)  # 48th cell: a spare plain fill
    return table


def edge_row(atlas, tops, fills, ed, row=3):
    masks = [E | SO | SE, WE | SO | SW, SO, N | E | SO | NE | SE, N | WE | SO | NW | SW,
             N | E | WE | NE | NW, N | E | NE, N | WE | NW]
    pt, pf = ed["plain_tops"], ed["plain_fills"]
    for i, m in enumerate(masks):
        place(atlas, blob_tile(m, tops[pt[i % len(pt)]], fills[pf[i % len(pf)]], ed), i, row)


def assemble(tops, fills, props, ed):
    atlas = np.zeros((10 * S, 8 * S, 4), np.uint8)
    for i in range(8):
        place(atlas, tops[i], i, 0)
        place(atlas, fills[i], i, 1)
    for i, p in enumerate(props):
        place(atlas, p, i, 2)
    edge_row(atlas, tops, fills, ed)
    table = blob_rows(atlas, tops, fills, ed)
    return atlas, table


# ------------------------------------------------- shared prop pieces

def flame(t, x, y):
    """Candle flame, 2 px wide, base at row y (emissive, bible 4.6.6)."""
    rows(t, x, y - 4, ["a ", "b ", "cb", "cb", "bb"], {"a": "F4", "b": "F5", "c": "F6"})


def spikes(base):
    """Hazard: four iron stakes with Ember red F3 rims (bible 4.3); the
    silhouette is the Act 1 one, the base plate (rows 13 to 15) is the act's."""
    t = tile()
    for cx in (2, 6, 10, 14):
        for y in range(3, 13):
            half = (y - 3) // 3
            for x in range(cx - half - 1, cx + half + 1):
                inner = cx - half <= x <= cx + half - 1 and y > 4
                px(t, x, y, ("N6" if x < cx else "N5") if inner else "F3")
        px(t, cx - 1, 3, "F3"); px(t, cx - 1, 4, "N7"); px(t, cx, 4, "F3")
    for i, c in enumerate(base):
        rect(t, 0, 13 + i, S, 14 + i, c)
    return t


def cobweb(thread, arc, dew=None):
    """A quarter web for a top-left corner (the lighting pass mirrors it):
    three spokes (along both walls and the diagonal) and two arcs that sag
    towards the corner, stepped in runs of two."""
    t = tile()
    for i in range(14):
        px(t, i, 0, thread); px(t, 0, i, thread)
    for i in range(1, 9):
        px(t, i, i, thread)
    half = [(6, 1), (5, 2), (5, 3), (11, 1), (11, 2), (10, 3), (10, 4), (9, 5), (9, 6), (8, 7)]
    for (x, y) in half:
        px(t, x, y, arc); px(t, y, x, arc)
    if dew:
        pts(t, dew, [(10, 3), (10, 4), (5, 9), (6, 9)])
    return t


# ================================================================ ACT 2

def a2_course(t, y0, joints, upper, dark=(), lit=True, sheen=(), pits=()):
    """One 8-row ashlar course: mortar on row y0, blocks under it. Blocks are
    lit top (C4), body (C3), shadow (C2); a dark (damp) block sits one step
    down. upper courses always joint at x = 0, lower ones at x = 8, so every
    variant tiles with every other in a running bond. A block only gets
    rounded top corners at a real joint, never at the tile edge."""
    rect(t, 0, y0, S, y0 + 1, "C1")
    js = sorted(set(joints))
    spans, start = [], 0
    for j in js:
        if j > start:
            spans.append((start, j))
        start = j + 1
    if start < S:
        spans.append((start, S))
    for j in js:
        rect(t, j, y0 + 1, j + 1, y0 + 8, "C1")
    for i, (a, b) in enumerate(spans):
        # a damp block is a wet stain in the act's own teal (T3 arris, T2 face)
        top, body, low = ("T3", "T2", "T1") if i in dark else ("C4", "C3", "C2")
        if not lit:
            top = body
        left_end = (a - 1) in js
        right_end = b in js or (b == S and upper)
        rect(t, a, y0 + 1, b, y0 + 2, top)
        rect(t, a, y0 + 2, b, y0 + 7, body)
        rect(t, a, y0 + 7, b, y0 + 8, low)
        if left_end:
            px(t, a, y0 + 1, body)
        if right_end:
            px(t, b - 1, y0 + 1, body); px(t, b - 1, y0 + 6, low)
    for sh in sheen:
        x, w = sh[0], sh[1]
        dy = sh[2] if len(sh) > 2 else 3
        rect(t, x, y0 + dy, x + w, y0 + dy + 1, "C4" if lit else "C3")
    for (x, w, dy) in pits:
        rect(t, x, y0 + dy, x + w, y0 + dy + 1, "C2" if lit else "C1")


def a2_fill(v, clean=False):
    """Interior fill. clean drops the damp blocks, stains and marks: the
    blob cells are cut from clean fills, because one blob cell repeats down
    a whole wall and would stamp its stain on every course."""
    t = tile()
    up = {0: [0], 1: [0, 9], 2: [0], 3: [0], 4: [0, 5], 5: [0], 6: [0], 7: [0, 11]}[v]
    lo = {0: [8], 1: [8], 2: [8, 2], 3: [8], 4: [8], 5: [8, 13], 6: [8], 7: [8]}[v]
    # about one block in six is a darker, damp stone (as Act 1 does); only
    # blocks that end inside the tile, so a dark block never stops at a seam
    up_dark = {1: (0,), 4: (0,), 7: (1,)}.get(v, ())
    lo_dark = {2: (1,), 5: (1,)}.get(v, ())
    if clean:
        up_dark = lo_dark = ()
    # worn highlights, (x, width, row in the course): about a third of the
    # blocks carry none, most a 2 to 4 px dash on the left, a few a 2 px dash
    # on the right; never on a damp block
    up_sheen = {0: [(2, 4, 3)], 1: [], 2: [(12, 2, 4)], 3: [(2, 2, 3)],
                4: [(12, 2, 4)], 5: [], 6: [(3, 3, 3)], 7: [(2, 3, 3)]}[v]
    lo_sheen = {0: [(10, 3, 3)], 1: [(13, 2, 4)], 2: [], 3: [(10, 3, 4)],
                4: [], 5: [(3, 4, 3)], 6: [(13, 2, 2)], 7: [(4, 2, 4)]}[v]
    # shallow pits in the face, low and right (away from the key light)
    up_pits = {0: [(12, 2, 5)], 2: [(3, 2, 5)], 5: [(13, 2, 3)]}.get(v, [])
    lo_pits = {3: [(3, 2, 3)], 4: [(12, 2, 5)], 6: [(4, 3, 5)]}.get(v, [])
    a2_course(t, 0, up, True, up_dark, sheen=up_sheen, pits=up_pits)
    a2_course(t, 8, lo, False, lo_dark, sheen=lo_sheen, pits=lo_pits)
    if clean:
        return t
    # a damp block is glossy: a short T4 glint on its lit side
    for (x, y) in {1: [(2, 3)], 4: [(1, 3)], 7: [(12, 3)], 2: [(3, 11)], 5: [(9, 11)]}.get(v, []):
        rect(t, x, y, x + 2, y + 1, "T4")
    if v == 3:
        # a weep hole: shadowed lintel, lit sill, a trickle staining the course below
        rect(t, 6, 3, 10, 6, "C1")
        rect(t, 6, 2, 10, 3, "C2")
        rect(t, 6, 6, 10, 7, "C4")
        rect(t, 7, 7, 9, 8, "T4")
        rect(t, 6, 8, 10, 9, "T3")
        rect(t, 7, 9, 9, 12, "T3")
        rect(t, 7, 12, 8, 16, "T3")
    if v == 4:
        # algae bedded in the joint
        rect(t, 10, 8, 15, 9, "T3"); rect(t, 11, 7, 14, 8, "T4"); rect(t, 9, 9, 13, 10, "T3")
    if v == 5:
        # a stepped crack down the upper block
        pts(t, "C1", [(11, 1), (11, 2), (10, 3), (10, 4), (9, 5), (9, 6), (9, 7)])
    # tiles whose blocks all cross a seam take a wet stain instead of a damp
    # block: T2 seeping down from a joint, narrowing to a drip
    if v == 0:
        rows(t, 1, 9, ["sssss", "sssss", " sss ", " ss  "], {"s": "T2"})
    if v == 6:
        rows(t, 8, 1, ["aaaaa", "sssss", "ssss ", " sss ", " ss  ", " ss  "], {"a": "T3", "s": "T2"})
    return t


def a2_top(v):
    """Walkable top: 2 px weed lip (T5 with T6 glints over T4), a capstone
    course (rows 2 to 7) and a shadowed half course under its overhang."""
    t = tile()
    a2_course(t, 8, [8], False, lit=False)
    # capstone
    rect(t, 0, 2, S, 3, "C4")
    rect(t, 0, 3, S, 7, "C3")
    rect(t, 0, 7, S, 8, "C2")
    for j in {1: [5], 3: [11], 5: [3], 7: [13]}.get(v, []):
        rect(t, j, 2, j + 1, 8, "C1")
    for (x, w) in {0: [(9, 3)], 2: [(3, 2)], 4: [(6, 3)], 6: [(11, 2)], 3: [(3, 2)]}.get(v, []):
        rect(t, x, 4, x + w, 5, "C4")
    if v == 6:  # a chipped arris
        rect(t, 4, 2, 7, 3, "C3"); rect(t, 5, 3, 7, 4, "C2")
    # lip
    rect(t, 0, 0, S, 1, "T5")
    rect(t, 0, 1, S, 2, "T4")
    for x in {0: [3], 1: [10], 2: [6, 12], 3: [3], 4: [11], 5: [5], 6: [9], 7: [2, 12]}[v]:
        px(t, x, 0, "T6"); px(t, x + 1, 0, "T6")
    # hanging weed: 2 px wide where it leaves the lip, then a single strand
    for (x, ln) in {0: [(6, 2), (12, 4)], 1: [(2, 3), (13, 1)], 2: [(9, 2)], 3: [(5, 4), (14, 2)],
                    4: [(1, 2), (8, 3)], 5: [(11, 5)], 6: [(1, 3), (13, 2)], 7: [(7, 2)]}[v]:
        px(t, x, 2, "T4"); px(t, x + 1, 2, "T4")
        for k in range(1, ln):
            px(t, x, 2 + k, "T3" if ln >= 4 and k >= ln - 2 else "T4")
    return t


def a2_grate(kind):
    """One-way catwalk: 6 px of verdigris bronze grating. The whole top row
    is T6 so the standable edge reads anywhere in the room, over a T5 rail,
    a T4 web cut by dark slots, then T3 and T2 flanges over a T1 underside
    row that part it from whatever is behind. Angle bracket at each end."""
    t = tile()
    x0, x1 = (1, S) if kind == "l" else ((0, S - 1) if kind == "r" else (0, S))
    # both lip rows bright (T6 over T5), a T4 body two rows deep over a T3
    # flange, and T1 only as the 1 px underside: the plank is a lit slab
    # against the dark gate and wall, not a single bright wire
    for y, c in enumerate(["T6", "T5", "T4", "T4", "T3", "T1"]):
        rect(t, x0, y, x1, y + 1, c)
    for sx in (3, 11):
        # rivets: 2 px T5 domes at an even 8 px pitch on the body, light
        # dots that catch the key light (they were T1 holes)
        for x in (sx, sx + 1):
            if x0 + (kind == "l") <= x < x1 - (kind == "r"):
                px(t, x, 3, "T5")
    if kind in ("l", "r"):
        e = x0 if kind == "l" else x1 - 1
        rect(t, e, 1, e + 1, 5, "T3")
        px(t, e, 5, None)
        # angle bracket: the brace is 2 px thick where it meets the deck
        art = ["aaaaaaa",
               "abc aa ",
               "abcab  ",
               "abcb   ",
               "abb    ",
               "ab     ",
               "b      "]
        if kind == "r":
            art = [ln[::-1] for ln in art]
        rows(t, 2 if kind == "l" else 7, 6, art, {"a": "T4", "b": "T3", "c": "T1"})
    return t


def a2_bottles():
    """A drowned shelf's worth: a tall teal flask and a squat stoneware jar."""
    t = tile()
    rows(t, 2, 4, [" kk ",
                   " oo ",
                   " ht ",
                   " ht ",
                   "ohto",
                   "ohts",
                   "ohts",
                   "olls",
                   "olls",
                   "ohts",
                   "ohts",
                   "osss"], {"k": "N6", "o": "T2", "h": "T5", "t": "T4", "s": "T3", "l": "N7"})
    rows(t, 8, 8, [" okko ",
                   " obbo ",
                   "obccdo",
                   "obccdo",
                   "obccdo",
                   "obccdo",
                   "occddo",
                   " oddo "], {"o": "C1", "k": "N6", "b": "C5", "c": "C4", "d": "C3"})
    return t


def a2_candle():
    """Light marker: a bone candle guttering on a verdigris pricket dish."""
    t = tile()
    rows(t, 3, 12, [" tttttttt ",
                    "hhttttttss",
                    " ssssssss ",
                    "   s22s   "], {"t": "T4", "h": "T5", "s": "T3", "2": "T2"})
    rows(t, 6, 6, ["hbbs",
                   "hbbs",
                   "hbbs",
                   "hbbs",
                   "hbbs",
                   "hbbs"], {"h": "N8", "b": "N7", "s": "N6"})
    pts(t, "N7", [(5, 8), (5, 9), (10, 10), (10, 11)])  # wax runs
    px(t, 7, 5, "N2")
    flame(t, 7, 4)
    return t


def a2_cask():
    """Hazard prop (barrel rack): a sodden cask, grey staves, steel hoops,
    algae creeping up from its foot."""
    t = tile()
    for y in range(2, 16):
        b = 1 if 5 <= y <= 12 else 0
        rect(t, 3 - b, y, 13 + b, y + 1, "N4")
        px(t, 3 - b, y, "N2"); px(t, 12 + b, y, "N2")
        rect(t, 5, y, 7, y + 1, "N5")
        px(t, 9, y, "N3"); px(t, 11 + b, y, "N3")
    rect(t, 4, 1, 12, 2, "N5"); rect(t, 3, 2, 13, 3, "N3")
    for y in (4, 12):
        rect(t, 2, y, 14, y + 1, "C4"); rect(t, 2, y + 1, 14, y + 2, "C2")
        px(t, 5, y, "C5"); px(t, 6, y, "C5")
    rect(t, 3, 15, 13, 16, "N2")
    rect(t, 3, 14, 7, 15, "T3"); rect(t, 4, 13, 6, 14, "T3"); rect(t, 9, 14, 12, 15, "T3"); rect(t, 10, 13, 12, 14, "T4")
    rect(t, 7, 8, 9, 10, "N2")
    return t


def a2_under(t, mask):
    """Open undersides: two weed tufts hanging in the shadow row."""
    for x in (4, 11):
        px(t, x, S - 1, "T3"); px(t, x + 1, S - 1, "T3"); px(t, x, S - 2, "T2"); px(t, x + 1, S - 2, "T2")


def build_act2():
    tops = [a2_top(v) for v in range(8)]
    fills = [a2_fill(v) for v in range(8)]
    props = [a2_grate("l"), a2_grate("m"), a2_grate("r"), spikes(["C4", "C2", "C1"]),
             a2_bottles(), a2_candle(), cobweb("N6", "N5", "C5"), a2_cask()]
    ed = {"dark": "C1", "shade": "C2", "lipc": ["T5", "T4"], "lip_h": 2, "under": a2_under,
          "plain_tops": [0, 1, 2, 3, 4, 5, 7], "plain_fills": [0, 1, 2, 3]}
    atlas = np.zeros((10 * S, 8 * S, 4), np.uint8)
    for i in range(8):
        place(atlas, tops[i], i, 0)
        place(atlas, fills[i], i, 1)
    for i, p in enumerate(props):
        place(atlas, p, i, 2)
    clean = [a2_fill(v, clean=True) for v in (0, 1, 2, 7)]
    edge_row(atlas, tops, clean, ed)
    return atlas, blob_rows(atlas, tops, clean, ed)


# ================================================================ ACT 3

# Wainscot tones. The wall is dark oak, browner and duller than the purple
# back wall and far under the Card Knight's suit; the V ramp is kept for the
# runner lip alone.
A3 = {"frame": "W2", "lit": "W3", "shade": "W1", "groove": "W1", "field": "W1",
      "bevel": "W2", "grain_l": "W2", "grain_d": "W2"}
# Variants whose panels carry no grain at all (plain boards among the figured ones).
A3_PLAIN_GRAIN = (2, 4, 5)
GRAIN_W = 2
A3_TOP_MASK = E | SE | SO | SW | WE
A3_MARKS = {3: "coin", 6: "keyhole"}
# Woodgrain. The long runs, (column, tone) per half, cross the seam in the
# middle of a panel at the same columns in every variant, so the upper and
# lower halves join whichever variants the builder picks; only where each
# starts and stops differs. A cell adds one or two short light runs of its
# own, which stop two rows short of that seam.
# (Polish B round 3: no run crosses the seam any more. Grain is halved into short
# 2 px clusters inside a cell, and three variants are plain boards, so the seam row
# of every variant is bare field and any two halves still join.)
A3_THROUGH = {0: [], 1: []}


def a3_runs(py, ph, v, cols, r0, r1):
    """One or two free grain runs for one cell, (x, first row, last row,
    tone): 3 to 5 px, light, never beside another run, picked by a fixed
    digest of (py, ph, v) so every build is the same."""
    out = []
    taken = {x for (x, _) in A3_THROUGH[ph]} | {x + 1 for (x, _) in A3_THROUGH[ph]}
    cols = [x for x in cols if x + GRAIN_W - 1 in cols]
    for i in range(2 if v % 2 else 1):
        d = hashlib.md5(("a3grain %d %d %d %d" % (py, ph, v, i)).encode()).digest()
        free = [x for x in cols if all(abs(x - k) >= 3 for k in taken)]
        if not free or r1 - r0 < 3:
            break
        x = free[d[0] % len(free)]
        ln = min(3 + d[1] % 3, r1 - r0 + 1)
        a = r0 + d[2] % (r1 - r0 - ln + 2)
        out.append((x, a, a + ln - 1, "l"))
        taken.add(x)
    return out


A3_COIN = ["..rrrr..",
           ".rhhhbr.",
           "rhhbbbbs",
           "rhbbbbbs",
           "rhbbbbds",
           "rbbbbdds",
           ".sbdddsx",
           "..ssssx."]
A3_KEYHOLE = [".hbbd.",
              "hbbbbd",
              "hbkkbd",
              "hkkkkd",
              "hkkkkd",
              "hbkkbd",
              "hbkkbd",
              ".ddddx"]


def a3_cell(mask, py, ph, v):
    """One wainscot cell. Panels are raised oak, two tiles wide and two
    tall: py 0 (even room rows) is the upper half under a rail, py 1 the
    lower half; ph 0 (even room columns) is the left half beside a stile,
    ph 1 the right half. Stiles and rails therefore line up across any wall.
    A cell open above takes the runner lip and gilt nosing; a cell open to
    one side is a corner post; and a panel always closes inside a cell whose
    next cell is air, so no panel is ever cut by an edge."""
    c = A3
    t = tile()
    open_n, open_e, open_s, open_w = not mask & N, not mask & E, not mask & SO, not mask & WE
    start_x, end_x = ph == 0 or open_w, ph == 1 or open_e
    rail = py == 0 and not open_n
    rect(t, 0, 0, S, S, c["field"])
    # where the panel starts and ends, top to bottom
    y0 = 5 if open_n else (4 if rail else -1)
    y1 = 12 if open_s else (S - 1 if py == 1 else S)
    fy0, fy1 = max(y0, 0), min(y1, S - 1)
    if rail:
        rect(t, 0, 0, S, 1, c["lit"])
        rect(t, 0, 1, S, 3, c["frame"])
        rect(t, 0, 3, S, 4, c["shade"])
    if open_s:
        rect(t, 0, 13, S, S - 1, c["frame"])
        rect(t, 0, S - 1, S, S, c["shade"])
    # stile: face and shadow on the first two columns of a left half, lit
    # arris on the last column of a right half; an open side is a corner
    # post, lit where it faces the key light
    x0, x1 = -1, S
    if start_x:
        rect(t, 0, 0, 1, S, c["lit"] if open_w else c["frame"])
        rect(t, 1, 0, 2, S, c["frame"] if open_w else c["shade"])
        x0 = 2
    if end_x:
        if open_e:
            rect(t, S - 2, 0, S - 1, S, c["frame"]); rect(t, S - 1, 0, S, S, c["shade"])
            x1 = S - 3
        else:
            rect(t, S - 1, 0, S, S, c["lit"])
            x1 = S - 2
    if open_s:
        rect(t, 0, S - 1, S, S, c["shade"])
    # recess: a groove under the rail and beside the stile, then the raised
    # field, lit bevel on its top and left, dark bevel bottom and right
    ix0, ix1, iy0, iy1 = 0, S - 1, fy0, fy1
    if x0 >= 0:
        rect(t, x0, fy0, x0 + 1, fy1 + 1, c["groove"])
        rect(t, x0 + 1, fy0, x0 + 2, fy1 + 1, c["bevel"])
        ix0 = x0 + 3
    if x1 < S:
        rect(t, x1, fy0, x1 + 1, fy1 + 1, c["groove"])
        ix1 = x1 - 2
    gx0, gx1 = max(x0, 0), min(x1, S - 1)
    if y0 >= 0:
        rect(t, gx0, y0, gx1 + 1, y0 + 1, c["groove"])
        rect(t, gx0 + (x0 >= 0), y0 + 1, gx1 + (x1 == S), y0 + 2, c["bevel"])
        if x1 < S:
            px(t, x1 - 1, y0 + 1, c["field"])
        iy0 = y0 + 3
    if y1 < S:
        rect(t, gx0, y1, gx1 + 1, y1 + 1, c["groove"])
        if x0 >= 0:
            px(t, x0 + 1, y1 - 1, c["field"])
        iy1 = y1 - 2
    # woodgrain
    runs = a3_runs(py, ph, v, range(ix0, ix1 + 1), iy0 + (2 if y0 < 0 else 0), iy1 - (2 if y1 == S else 0)) if iy1 - iy0 >= 5 else []
    if py == 0 and y1 == S:
        runs += [(x, iy0 + (v * 3 + i * 2) % 6, S - 1, tone) for i, (x, tone) in enumerate(A3_THROUGH[ph])]
    if py == 1 and y0 < 0:
        runs += [(x, 0, 5 + (v * 5 + i * 3) % 7, tone) for i, (x, tone) in enumerate(A3_THROUGH[ph])]
        # one long run takes a sidestep before it dies out, as grain does
        for k, (x, tone) in enumerate(A3_THROUGH[ph][:1]):
            e = 5 + (v * 5 + k * 3) % 7
            if e + 4 <= iy1 and tone == "l":
                runs.append((x + GRAIN_W, e + 1, e + 3, tone))
    if v in A3_PLAIN_GRAIN:
        runs = []
    mark = A3_MARKS.get(v)
    art = {"coin": A3_COIN, "keyhole": A3_KEYHOLE}.get(mark)
    ax = ay = 0
    if art and py == 1 and y0 < 0 and y1 == S - 1:
        # brass furniture sits at a door's lock height (the top of a lower
        # half is the middle of the panel) and on the stile side of its half
        ay = 0
        ax = (ix0 + 1) if ph == 0 else (ix1 - len(art[0]) - 1)
    else:
        art = None
    for (x, a, b, tone) in runs:
        a, b = max(a, iy0 if a > 0 else 0), min(b, iy1 if b < S - 1 else S - 1)
        if art and ax - 1 <= x <= ax + len(art[0]) and not (a > ay + len(art) + 1 or b < ay - 1):
            if b == S - 1 and ay + len(art) + 1 < S - 1:
                a = ay + len(art) + 1 + 1
            elif a == 0 and ay - 2 > 0:
                b = ay - 2
            else:
                continue
        if (b - a + 1 >= 3 or (b == S - 1 and py == 0) or (a == 0 and py == 1)) and ix0 <= x and x + GRAIN_W - 1 <= ix1:
            rect(t, x, a, x + GRAIN_W, b + 1, c["grain_" + tone])
    if art:
        if mark == "coin":
            # a brass gaming piece let into the panel: round, rimmed, lit from
            # the top left, a dark shadow under its lower right edge
            key = {"r": "W3", "h": "W6", "b": "W5", "d": "W4", "s": "W2", "x": c["groove"]}
        else:
            # a brass escutcheon: this wall is a strongroom's
            key = {"h": "W5", "b": "W4", "d": "W3", "k": "N1", "x": c["groove"]}
        rows(t, ax, ay, art, key)
    if open_n:
        # runner lip (V5 with V6 sheen over V4), gilt nosing, its shadow
        # brightest row on top, one step down under it, then the gilt: no dark band between
        rect(t, 0, 0, S, 1, "V6")
        rect(t, 0, 1, S, 2, "V5")
        rect(t, 0, 2, S, 3, "F5")
        rect(t, 0, 3, S, 4, "W3")
        rect(t, 0, 4, S, 5, "W1")
        for (x, w) in {0: [(10, 2)], 1: [(3, 3)], 2: [(12, 2)], 3: [(6, 4)], 4: [(2, 2)], 5: [(11, 3)], 6: [(5, 2)], 7: [(8, 3)]}[v]:
            rect(t, x, 2, x + w, 3, "F6")
    # rounded outer corners
    if open_n and open_w:
        t[0, 0] = CLEAR; t[1, 0] = C["V5"]
    if open_n and open_e:
        t[0, S - 1] = CLEAR; t[1, S - 1] = C["V5"]
    if open_s and open_w:
        t[S - 1, 0] = CLEAR
    if open_s and open_e:
        t[S - 1, S - 1] = CLEAR
    # inner corners: a dark notch where only the diagonal is open
    d = C[c["groove"]]
    if mask & N and mask & WE and not (mask & NW):
        t[0, 0] = d; t[1, 0] = d; t[0, 1] = d
    if mask & N and mask & E and not (mask & NE):
        t[0, S - 1] = d; t[1, S - 1] = d; t[0, S - 2] = d
    if mask & SO and mask & WE and not (mask & SW):
        t[S - 1, 0] = d; t[S - 2, 0] = d; t[S - 1, 1] = d
    if mask & SO and mask & E and not (mask & SE):
        t[S - 1, S - 1] = d; t[S - 2, S - 1] = d; t[S - 1, S - 2] = d
    return t


def a3_shelf(kind):
    """One-way platform: a felt-topped brass shelf, 6 px. The lip is V5 with
    V6 sheen for part of its length and stops a pixel short at each end; the
    gilt under it is laid in boards (a darker joint every 12 to 16 px) so it
    is not one ruled stripe; a W1 underside row gives it thickness. The
    bracket hangs a dark pixel row below the deck."""
    t = tile()
    x0, x1 = (1, S) if kind == "l" else ((0, S - 1) if kind == "r" else (0, S))
    # lip V6 over V5 (brightest on top), a gilt F5 edge, then the body one
    # step darker (W4 over W3); Spark F6 only at the two ends
    for y, c in enumerate(["V6", "V5", "F5", "W4", "W3", "W1"]):
        rect(t, x0, y, x1, y + 1, c)
    joint = {"l": 13, "m": 10, "r": 6}[kind]
    # each board: its highlight dims towards the joint on its right
    rect(t, max(joint - 4, x0), 2, joint, 3, "W5")
    rect(t, max(joint - 2, x0), 3, joint, 4, "W3")
    rows(t, joint, 2, ["a", "b", "c"], {"a": "W3", "b": "W2", "c": "W1"})
    glint = {"m": [], "l": [(2, 3)], "r": [(11, 3)]}[kind]
    for (x, w) in glint:
        rect(t, x, 2, x + w, 3, "F6")
    if kind in ("l", "r"):
        e = x0 if kind == "l" else x1 - 1
        px(t, e, 0, None); px(t, e, 1, "V5"); px(t, e, 5, None)
        art = ["ddddddd",
               "hhhhhhh",
               "hbd  b ",
               "hbd b  ",
               "hbdb   ",
               "hbb    ",
               "hb     ",
               "b      "]
        if kind == "r":
            art = [ln[::-1] for ln in art]
        rows(t, 2 if kind == "l" else 7, 6, art, {"h": "W4", "b": "W3", "d": "W1"})
    return t


def a3_bottles():
    """Back-bar glass: a wine bottle and a cut decanter with a gilt stopper."""
    t = tile()
    rows(t, 2, 3, [" kk ",
                   " oo ",
                   " hw ",
                   " hw ",
                   "ohwo",
                   "ohwd",
                   "ohwd",
                   "olld",
                   "olld",
                   "olld",
                   "ohwd",
                   "ohwd",
                   "oddd"], {"k": "W5", "o": "V1", "h": "V4", "w": "F1", "d": "V2", "l": "N7"})
    rows(t, 8, 6, ["  gg  ",
                   "  gs  ",
                   "  hc  ",
                   " ohco ",
                   "ohcccd",
                   "ohwwwd",
                   "owwwwd",
                   "owwwdd",
                   "oddddo",
                   " oooo "], {"g": "F5", "s": "W3", "o": "V1", "h": "N8", "c": "N6", "w": "F2", "d": "F1"})
    return t


def a3_candle():
    """Light marker: a bone candle in a gilt chamberstick."""
    t = tile()
    rows(t, 3, 10, ["   gggg   ",
                    "    gs    ",
                    "    gs    ",
                    "  hggggs  ",
                    " hggggsss ",
                    "ssssssssss"], {"g": "F5", "h": "F6", "s": "W3"})
    rows(t, 6, 5, ["hbbs",
                   "hbbs",
                   "hbbs",
                   "hbbs",
                   "hbbs"], {"h": "N8", "b": "N7", "s": "N6"})
    pts(t, "N7", [(5, 6), (5, 7)])
    px(t, 7, 4, "N2")
    flame(t, 7, 3)
    return t


def a3_cask():
    """Hazard prop (barrel rack): a lacquered house cask, gilt hoops, a
    velvet wax seal on the bung."""
    t = tile()
    for y in range(2, 16):
        b = 1 if 5 <= y <= 12 else 0
        rect(t, 3 - b, y, 13 + b, y + 1, "W3")
        px(t, 3 - b, y, "W1"); px(t, 12 + b, y, "W1"); px(t, 11 + b, y, "W2")
        rect(t, 5, y, 7, y + 1, "W4")
        px(t, 9, y, "W2")
    rect(t, 4, 1, 12, 2, "W4"); rect(t, 3, 2, 13, 3, "W2")
    for y in (4, 12):
        rect(t, 2, y, 14, y + 1, "F5"); rect(t, 2, y + 1, 14, y + 2, "W2")
        px(t, 5, y, "F6"); px(t, 6, y, "F6")
    rect(t, 3, 15, 13, 16, "W1")
    rows(t, 7, 7, ["hh", "vv", "ss"], {"h": "V5", "v": "V4", "s": "V3"})
    return t


# The atlas carries one set of tops, fills and blob cells per panel quarter
# (BlobTerrain "phases"): [top row, fill row, rows added to a blob cell],
# indexed by (room row % 2) * 2 + room column % 2. Set 0 is the contract's.
A3_SETS = [[0, 1, 0], [10, 11, 8], [18, 19, 16], [26, 27, 24]]
A3_ROWS = 34
A3_PLAIN = [0, 1, 2, 4, 5, 7]


def build_act3():
    """128 x 544: the contract rows 0 to 9 drawn for the upper left quarter
    of a panel, then tops, fills and the blob set for the other three."""
    atlas = np.zeros((A3_ROWS * S, 8 * S, 4), np.uint8)
    props = [a3_shelf("l"), a3_shelf("m"), a3_shelf("r"), spikes(["W4", "W2", "W1"]),
             a3_bottles(), a3_candle(), cobweb("N5", "N4"), a3_cask()]
    for i, p in enumerate(props):
        place(atlas, p, i, 2)
    edge = [E | SO | SE, WE | SO | SW, SO, N | E | SO | NE | SE, N | WE | SO | NW | SW,
            N | E | WE | NE | NW, N | E | NE, N | WE | NW]
    for i, m in enumerate(edge):
        # the legacy edge row (read only when the blob table is missing)
        place(atlas, a3_cell(m, 0, i % 2, A3_PLAIN[i % len(A3_PLAIN)]), i, 3)
    table = {}
    for k, (top_row, fill_row, shift) in enumerate(A3_SETS):
        py, ph = k // 2, k % 2
        for v in range(8):
            place(atlas, a3_cell(A3_TOP_MASK, py, ph, v), v, top_row)
            place(atlas, a3_cell(255, py, ph, v), v, fill_row)
        for i, m in enumerate(BLOB):
            col, row = i % 8, 4 + shift + i // 8
            place(atlas, a3_cell(m, py, ph, A3_PLAIN[(i * 5 + k) % len(A3_PLAIN)]), col, row)
            if k == 0:
                table[str(m)] = [col, row]
        place(atlas, a3_cell(255, py, ph, 0), 7, 4 + shift + 5)
    return atlas, table


# ------------------------------------------------------------------ main

# Rationed marks (BlobTerrain.variant_at): the listed fill and top variants
# (Act 2: the weep hole; Act 3: the brass coin and the keyhole plate) are laid
# at most once per `window` cells of a row and never closer than
# window - span + 1 = 8 cells apart, and only on every fourth row (Act 3:
# every second, since its brass only shows on the lower half of a panel);
# every other cell takes a plain variant.
MARKS = {"act2": {"variants": [3], "window": 10, "span": 3, "row_step": 4},
         "act3": {"variants": [3, 6], "window": 10, "span": 3, "row_step": 2}}
EXTRA = {"act3": {"phases": {"cols": 2, "rows": 2, "sets": A3_SETS}}}

BITS = {"N": 1, "NE": 2, "E": 4, "SE": 8, "S": 16, "SW": 32, "W": 64, "NW": 128}


def check(atlas, ramp):
    """Palette lock (master 32 plus one ramp) and binary alpha."""
    allowed = {tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for v in list(MASTER.values()) + list(ramp.values())}
    flat = atlas.reshape(-1, 4)
    assert set(np.unique(flat[:, 3])) <= {0, 255}
    used = {tuple(p[:3]) for p in flat if p[3]}
    assert used <= allowed, used - allowed
    return len(used)


def build_all():
    return {"act2": build_act2() + (RAMP_T,), "act3": build_act3() + (RAMP_V,)}


if __name__ == "__main__":
    for biome, (atlas, table, ramp) in build_all().items():
        n = check(atlas, ramp)
        out = os.path.join(ROOT, "assets", "art", "tiles", biome)
        os.makedirs(out, exist_ok=True)
        Image.fromarray(atlas, "RGBA").save(os.path.join(out, "tiles.png"))
        data = {"cell": 16, "bits": BITS, "first_row": 4, "marks": MARKS[biome]}
        data.update(EXTRA.get(biome, {}))
        data["mask_to_cell"] = table
        with open(os.path.join(out, "blob47.json"), "w") as f:
            json.dump(data, f, indent=1)
            f.write("\n")
        print(biome, atlas.shape, "colours", n)
