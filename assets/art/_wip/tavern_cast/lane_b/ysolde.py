#!/usr/bin/env python3
"""Sister Ysolde, the dice-reader (lane B, wave 3). Standing 54 px with the
hood tip in a 96 x 80 patron cell, anchor (48, 79), facing right. Built like
Old Tobin round 4 (see cast_common.py): hand-placed palette-letter layers,
rigid offsets and pose swaps per frame, a 1 px Ink outline outside the
silhouette only.

Look from assets/art/portraits/ysolde.png and the Y-1 guide sheet
(raw/Y1b_ZkqNX_ysolde.jpg): a tall pointed charcoal hood (N2, N3, N4, N5
on the lit crown) with a Hearthlight rim on its top and front edges, its
lining in the two Velvet colours the bible allows her (V3, V4, bible 5.3)
framing a face half in the hood's shadow (the eyes in shade, the cheek and
nose lit), dark hair, a cape over the shoulders, a long robe to the floor
with a corded waist (W3, W5), a bell sleeve, two Bone dice on a cord at her
throat, and her Fortune die on her open palm: a Velvet die (V4 lit facets,
V3 shade) with a Gold mark and a kept Ink border (bible 7: Ysolde's Fortune
die is Velvet with Gold numerals). Velvet is used nowhere else on her.

Parts, back to front: BODY (cape and robe from edge tables, with fold
lines), HOOD, FACE, CORD, the near SLEEVE, HAND and DIE (pose swaps).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cast_common import L, S, blank, finish, to_img  # noqa: E402

# Hood, x 40 to 58: N2 at the back edge and in a crease, N3 wall, N4 crown
# with an N5 band under the H5 rim on the top and front edges; the opening
# (x 48 to 57, rows 34 to 41) is lined with Velvet: V3 on the brim and the
# near edge, V4 on the far edge in the hearthlight.
_HOOD_ROWS = {
    26: [(43, "55")],
    27: [(42, "rRq5")],
    28: [(42, "rRRq55")],
    29: [(41, "rrRRRqq55")],
    30: [(41, "rrrRRRRqq55")],
    31: [(40, "orrrRRRRRqq55")],
    32: [(40, "orrrrRRRRRRRqq55")],
    33: [(40, "orrroRRRRRRRRRRq55")],
    34: [(40, "orrrorRRRRvvvvvVVV5")],
    35: [(40, "orrrorRRRvnnnnnnVV5")],
    36: [(40, "orrrorRRvnnnnnnnVV5")],
    37: [(40, "orrrorRRvnnnnnnnVV5")],
    38: [(40, "oorrorRRvnnnnnnnVV5")],
    39: [(40, "oorrorRRvnnnnnnnVV5")],
    40: [(41, "orrrrRRvnnnnnnnVV5")],
    41: [(41, "oorrrRRvnnnnnnnVv5")],
}
HOOD = S(_HOOD_ROWS)
# Face in the opening: hair (W1) under the brim and down the near cheek,
# the brow and eye in the hood's shadow (W2, W3, kept Ink eye), the cheek
# and nose in the hearthlight (W4, W5), the lips (W2), the jaw in shade.
_FACE_ROWS = {
    35: (50, "nnnnww"),
    36: (49, "nnwwwwA"),
    37: (49, "nnaeeaA"),
    38: (49, "nwAAABBB"),
    39: (49, "nnaAAAa"),
    40: (49, "nnAAwwa"),
    41: (50, "nnaAan"),
}
FACE = {
    "open": S({y: [r] for y, r in _FACE_ROWS.items()}),
    "shut": S({y: [(r[0], r[1].replace("ee", "ww"))] for y, r in _FACE_ROWS.items()}),
}
MOUTH_OPEN = S({40: [(53, "we")]})

# Robe edges (back x, front x) per row, shoulders to hem.
_EDGE = {42: (41, 57), 43: (40, 58), 44: (39, 59), 45: (39, 59), 46: (39, 59), 47: (39, 59),
         48: (39, 58), 49: (40, 58), 50: (40, 57), 51: (40, 57), 52: (40, 57), 53: (40, 57),
         54: (40, 57), 55: (40, 57), 56: (39, 58), 57: (39, 58), 58: (39, 58), 59: (39, 58),
         60: (39, 59), 61: (38, 59), 62: (38, 59), 63: (38, 59), 64: (38, 59), 65: (38, 60),
         66: (38, 60), 67: (37, 60), 68: (37, 60), 69: (37, 60), 70: (37, 61), 71: (37, 61),
         72: (37, 61), 73: (36, 61), 74: (36, 61), 75: (36, 61), 76: (36, 62), 77: (36, 62),
         78: (36, 62)}
# Fold lines: (x at the first row, first row); N2 crease, N4 ridge to its
# right, drifting one column left every 8 rows.
_FOLDS = [(45, 57), (49, 60), (54, 63), (43, 66)]
_CAPE_HEM = 49


def _body():
    rows = {}
    for y, (b, f) in _EDGE.items():
        row = {}
        for x in range(b, f + 1):
            row[x] = "o" if x <= b + 1 else "r"
        if y < _CAPE_HEM:
            # cape: the hood's shadow across the top, a lit band towards the
            # front, the front edge rimmed down to the elbow
            if y == 42:
                for x in range(b + 1, f - 3):
                    row[x] = "o"
            for x in range(f - 4, f):
                row[x] = "R"
            row[f - 1] = "q"
            row[f] = "5" if y <= 47 else "q"
        else:
            for x in range(f - 3, f):
                row[x] = "R"
            for fx, fy in _FOLDS:
                if y >= fy:
                    x = fx - (y - fy) // 8
                    if b + 2 < x < f - 5:
                        row[x - 1] = "o" if row[x - 1] == "r" else row[x - 1]
                        row[x] = "o"
                        row[x + 1] = "R"
                        row[x + 2] = "q" if y > fy + 3 and x > b + 8 else "R"
            row[f - 1] = "q"
            row[f] = "4" if y < 66 else ("3" if y < 76 else "q")
        if y in (53, 54):                       # corded waist
            for x in range(b + 1, f):
                row[x] = "B" if y == 53 else "a"
        if y >= 77:
            for x in range(b, f - 1):
                row[x] = "o" if row[x] in "or" else "R"
        rows[y] = [(b, "".join(row[x] for x in range(b, f + 1)))]
    return S(rows)


BODY = _body()
# The cord's knot and hanging ends at the front of the waist.
KNOT = S({55: [(50, "aa")], 56: [(50, "a"), (52, "a")], 57: [(50, "a"), (52, "B")],
          58: [(50, "B")]})
# Neck in shadow under the chin, the cord (W3) and two Bone dice (N7, N6).
CORD = S({42: [(51, "www")], 43: [(51, "a"), (54, "a")], 44: [(51, "hh"), (54, "a")],
           45: [(51, "gg"), (54, "hh")], 46: [(54, "gg")]})

# The near sleeve (a bell sleeve: lit N4 top with an N5 edge, N3, N2 under
# and in the cuff) from under the cape to the wrist, by pose.
SLEEVE = {
    "offer": S({
        44: [(47, "oRRq")],
        45: [(46, "oRRRq")],
        46: [(46, "orRRq")],
        47: [(45, "orrRRq")],
        48: [(45, "orrRRRq")],
        49: [(45, "orrrRRRRqq")],
        50: [(44, "orrrrrRRRRRRq")],
        51: [(44, "oorrrrrrrRRRq")],
        52: [(45, "oorrrrrrrrR")],
        53: [(47, "oorrrrrR")],
        54: [(49, "oorrrR")],
        55: [(50, "ooorr")],
        56: [(51, "ooo")],
    }),
    "lift": S({
        44: [(47, "oRRq")],
        45: [(46, "oRRRq")],
        46: [(46, "orRRq")],
        47: [(45, "orrRRRRqq")],
        48: [(45, "orrrRRRRRqq")],
        49: [(44, "orrrrrRRRRRq")],
        50: [(44, "oorrrrrrrRRR")],
        51: [(45, "oorrrrrrrR")],
        52: [(47, "oorrrrrR")],
        53: [(49, "oorrrR")],
        54: [(50, "ooorr")],
        55: [(51, "ooo")],
    }),
}
# The hand, palm up, the thumb rimmed; by pose (offer: at the wrist,
# lift: raised and turned out to the listener).
HAND = {
    "offer": S({
        49: [(59, "55")],
        50: [(55, "aAAAB5")],
        51: [(55, "waaAAAB")],
        52: [(56, "wwaaa")],
    }),
    "lift": S({
        47: [(59, "55")],
        48: [(55, "aAABB5")],
        49: [(55, "waaAAAB")],
        50: [(56, "wwaa")],
    }),
}
# The Fortune die: kept Ink border (e), V4 lit facets, V3 shade, a 2 px
# Gold mark that travels across as it turns; turn 2 is edge-on.
_DIE_TURNS = {
    0: ["VV", "VVVv", "VFFv", "vvvv", "vv"],
    1: ["Vv", "vVVV", "vvFF", "vvvV", "vv"],
    2: ["VV", "VVvv", "VvvV", "vVVv", "vv"],
    3: ["vV", "VVVv", "FFVv", "Fvvv", "vv"],
}
_DIE_MASK = ["..ee..", ".e##e.", "e####e", "e####e", "e####e", ".e##e.", "..ee.."]


def die_layer(turn, x, y):
    t = iter("".join(_DIE_TURNS[turn]))
    rows = ["".join(next(t) if c == "#" else c for c in r) for r in _DIE_MASK]
    return L(x, y, "\n".join(rows))


# Where the die sits for each hand pose (top-left of its 6 x 6 box).
_DIE_AT = {"offer": (57, 43), "lift": (57, 41)}


def compose(f):
    g = blank()
    br = f.get("br", 0)
    hx, hy = f.get("hd", (0, 0))
    up = lambda x, y: y <= 47           # noqa: E731  (breath lifts the chest up)
    BODY.paint(g)
    if br:
        BODY.paint(g, dy=br, clip=up)
    KNOT.paint(g)
    HOOD.paint(g, dx=hx, dy=hy + br)
    FACE["shut" if f.get("blink") else "open"].paint(g, dx=hx, dy=hy + br)
    if f.get("talk"):
        MOUTH_OPEN.paint(g, dx=hx, dy=hy + br)
    CORD.paint(g, dy=br)
    pose = f.get("hand", "offer")
    hdy = f.get("hdy", 0)
    SLEEVE[pose].paint(g, dy=br + hdy)
    dx0, dy0 = _DIE_AT[pose]
    ddx, ddy = f.get("dd", (0, 0))
    if f.get("die", 0) is not None:
        die_layer(f.get("die", 0), dx0 + ddx, dy0 + br + hdy + ddy).paint(g)
    HAND[pose].paint(g, dy=br + hdy)
    return g


def F(**k):
    return k


# Idle: the die turned over on her palm (a small hop as it tips over an
# edge), a slow breath, one blink.
IDLE = [F(die=0), F(die=1, dd=(0, -1)), F(die=2, br=-1), F(die=3, br=-1, dd=(0, -1)),
        F(die=0, br=-1), F(die=1, br=-1, dd=(0, -1)), F(die=2, blink=1), F(die=3, dd=(0, -1))]
# Talk: the palm lifted to the listener, the head up a pixel on the
# stressed frames, the mouth open and shut, the hand bobbing with the words.
TALK = [F(hand="lift", talk=1, hd=(0, -1)), F(hand="lift", hdy=1),
        F(hand="lift", talk=1, hd=(0, -1), br=-1), F(hand="lift", hdy=1, br=-1)]
# Throw (her idle gesture, with the dice rattle): a dip, the toss, the die
# turning over at the top of its arc, the catch and a settle.
THROW = [F(die=0, hdy=1), F(die=1, hdy=-1, dd=(0, -5)), F(die=2, dd=(1, -10), hd=(0, -1)),
         F(die=3, dd=(2, -12), hd=(0, -1)), F(die=0, dd=(1, -9), hd=(0, -1)), F(die=1, dd=(0, -4)),
         F(die=2, hdy=1), F(die=0)]
ANIMS = {
    "idle": {"loop": True, "frame_ms": [170] * 8, "frames": IDLE,
             "file": "patron_ysolde_idle_strip08.png"},
    "throw": {"loop": False, "frame_ms": [90, 80, 90, 120, 90, 80, 120, 180], "frames": THROW,
              "file": "patron_ysolde_throw_strip08.png"},
    "talk": {"loop": True, "frame_ms": [120] * 4, "frames": TALK,
             "file": "patron_ysolde_talk_strip04.png"},
}
ORDER = ["idle", "talk", "throw"]


def build(f):
    return finish(compose(f))


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/laneb/ysolde_test.png"
    which = sys.argv[2] if len(sys.argv) > 2 else "idle"
    fr = ANIMS[which]["frames"]
    from PIL import Image
    s = Image.new("RGBA", (96 * len(fr), 80))
    for i, f in enumerate(fr):
        s.paste(to_img(build(f)), (96 * i, 0))
    s.save(out)
    print("written", out)
