#!/usr/bin/env python3
"""The ghost regular (lane B, wave 3): an old drinker who never left, seated
in the air at the ghost table with his hands round a tankard, his coat
fraying into a wisp that curls under the table and never touches the floor.
96 x 80 patron cell, anchor (48, 79), facing right. Built like Old Tobin
round 4 (see cast_common.py).

Drawn for the tint PatronView already applies (GHOST_TINT, Color(1.5, 1.8,
1.9, 0.55)): the figure uses only Soot to Pewter (N2 to N6) inside the Ink
outline, because the tint multiplies every colour by 1.5 to 1.9 and Bone
(N7) and Candle (N8) would both clip to the same white. Under the tint N3
reads as a dusk blue, N4 as a cold lilac, N5 as a pale blue and N6 as near
white, so five steps survive. Master palette only, no accent ramp.

Placement (tavern_view.gd and tavern_props.gd): the anchor sits at floor - 2
and the ghost table's top is cell rows 59 to 63 in front of him, its tankard
at about x 53 to 60, rows 51 to 59, so his hands rest at x 49 to 55 on rows
54 to 58 and his seat is hidden by the table top.

Look from the G-1 guide sheets (raw/G1a_3Sg0G_ghost.jpg, G1b): flat cap,
long beard, hollow eyes, hunched in a long coat with a ragged hem, a wisp
tail; the toast lifts a ghostly tankard.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cast_common import L, S, blank, finish, to_img  # noqa: E402

# Head and body as one block (x 35 to 60, rows 30 to 61): the flat cap
# (N6 rim, N5 crown, N4 band, N3 under the brim) pushed forward on a
# hunched back; N5 hair behind the ear, the brow in the cap's shadow, a
# hollow eye (N2), a long nose and a long beard (N6, N5 strands) hanging
# in front of the chest; the coat N4 with N3 at the back.
_FIGURE = {
    30: "...........ggggg",
    31: ".........ggqqqqqgg",
    32: "........gqqqqqqqqqgg",
    33: "........qRRRRRRRRRqqgg",
    34: "........rRRRRRRRRrrrrrr",
    35: "........qqrRRRRRRRRq",
    36: "........qqrRqqqrooRqq",
    37: ".......qqqrRqqqqqqqqgg",
    38: ".......rqqqrRqqqqqgggg",
    39: "......rRqqqqrRqqgggggq",
    40: ".....rRRRqqqqrqgggqggg",
    41: "....rRRRRRRqqqggggqggg",
    42: "...rRRRRRRRRRqgggqgggq",
    43: "...rRRRRRRRRRRqggqggq",
    44: "..rRRRRRRRRRRRRqgggq",
    45: "..rRRRRRRRRRRRRRqgg",
    46: "..rRRRRRRRRRRRRRqg",
    47: "..rrRRRRRRRRRRRRRq",
    48: "..rrRRRRRRRRRRRRRq",
    49: "..rrRRRRRRRRRRRRRq",
    50: "..rrRRRRRRRRRRRRRq",
    51: "..rrRRRRRRRRRRRRRq",
    52: "..rrRRRRRRRRRRRRRq",
    53: "..rrRRRRRRRRRRRRRRq",
    54: "..rrRRRRRRRRRRRRRRq",
    55: "..rrRRRRRRRRRRRRRRq",
    56: "..rrRRRRRRRRRRRRRRRq",
    57: "..rrRRRRRRRRRRRRRRRq",
    58: "..rrRRRRRRRRRRRRRRRq",
    59: "...rrRRRRRRRRRRRRRq",
    60: "...rrRRRRRRRRRRRRq",
    61: "....rrRRRRRRRRRRq",
}
_HEAD_ROWS = range(30, 42)
HEAD = S({y: [(35, r)] for y, r in _FIGURE.items() if y in _HEAD_ROWS})
COAT = S({y: [(35, r)] for y, r in _FIGURE.items() if y not in _HEAD_ROWS})
MOUTH_OPEN = S({39: [(52, "oo")], 40: [(52, "o")]})
# Ragged hem: points hanging below row 61, by flutter phase.
_HEM = {
    0: {62: [(39, "rR"), (43, "RRR"), (48, "RR"), (51, "q")], 63: [(39, "r"), (44, "Rr"), (48, "r")],
        64: [(44, "r")]},
    1: {62: [(40, "rR"), (44, "RRR"), (49, "Rq")], 63: [(40, "r"), (45, "Rr"), (49, "r")],
        64: [(45, "r")]},
}


# Wisp: rows 62 to 75 under the coat, narrowing and curling back; each row
# is (left x, right x) at rest; frames sway it with a wave travelling down.
_WISP = {62: (40, 51), 63: (40, 50), 64: (41, 50), 65: (42, 49), 66: (42, 49), 67: (43, 48),
         68: (43, 48), 69: (42, 47), 70: (41, 46), 71: (40, 45), 72: (39, 43), 73: (38, 42),
         74: (38, 41), 75: (39, 40)}


def wisp(phase):
    rows = {}
    for y, (a, b) in _WISP.items():
        depth = (y - 62) / 13.0
        dx = int(round(math.sin(phase * math.pi / 4 + (y - 62) * 0.45) * 2.0 * depth))
        a, b = a + dx, b + dx
        row = []
        for x in range(a, b + 1):
            if y >= 73:
                c = "r"
            elif x == a:
                c = "r"
            elif y >= 70:
                c = "R"
            elif x >= b - 1:
                c = "g" if y < 67 else "q"
            else:
                c = "q" if x > a + 1 else "R"
            row.append(c)
        rows[y] = [(a, "".join(row))]
    return S(rows)


# The near arm by pose. rest: the upper arm down to the elbow, the forearm
# along the table, the hands cupped at x 50 to 55 (rows 53 to 57).
_UPPER = {44: [(43, "qq")], 45: [(42, "rqqq")], 46: [(42, "rRqq")], 47: [(42, "rRRq")],
          48: [(42, "rRRq")], 49: [(42, "rRRqq")], 50: [(42, "rRRRq")]}
ARM = {
    "rest": S({**_UPPER, **{
        51: [(42, "rRRRqq")],
        52: [(42, "rRRRRqqq")],
        53: [(42, "rRRRRRRqqgg")],
        54: [(43, "rRRRRRRqgggg")],
        55: [(44, "rrrrrrrqgggq")],
        56: [(50, "rqgqq")],
        57: [(51, "rqq")],
    }}),
    # the tankard lifted to the chest
    "lift": S({**_UPPER, **{
        46: [(42, "rRqq"), (55, "qg")],
        47: [(42, "rRRq"), (53, "rqqg")],
        48: [(42, "rRRq"), (51, "rRqq")],
        49: [(42, "rRRqq"), (49, "rRRq")],
        50: [(42, "rRRRqRRRq")],
        51: [(42, "rRRRRRq")],
        52: [(43, "rrrrr")],
    }}),
    # raised high in a toast, the arm across the beard, the hand by the
    # brim and clear of the face
    "high": S({
        35: [(58, "qg")],
        36: [(57, "rqg")],
        37: [(56, "rqg")],
        38: [(55, "rRqg")],
        39: [(54, "rRqg")],
        40: [(53, "rRqg")],
        41: [(51, "rRRqg")],
        42: [(49, "rRRqg")],
        43: [(47, "rRRRq")],
        44: [(45, "rRRRq")],
        45: [(43, "rRRRq")],
        46: [(42, "rRRq")],
        47: [(42, "rRq")],
    }),
}
# A ghostly pewter tankard: N6 froth, N5 body with an N6 glint, N4 handle
# on the near side (in his grip) and base. Positions by pose (top-left of
# the froth); the gripping fingers are drawn over the handle.
TANKARD = L(0, 0, """
.gggg.
gggggg
RqgqqR
RqgqqR
RqgqqR
RqgqqR
RRRRRR
""")
HANDLE = L(0, 0, """
RR
R.
R.
RR
""")
GRIP = L(0, 0, """
gg
gq
""")
_TANK_AT = {"lift": (57, 41), "high": (60, 30), "clink": (61, 29)}


def tankard(g, pose, dy):
    tx, ty = _TANK_AT[pose]
    TANKARD.shifted(tx, ty + dy).paint(g)
    HANDLE.shifted(tx - 2, ty + 2 + dy).paint(g)
    GRIP.shifted(tx - 2, ty + 3 + dy).paint(g)


def compose(f):
    g = blank()
    br = f.get("br", 0)
    hx, hy = f.get("hd", (0, 0))
    wisp(f.get("w", 0)).paint(g)
    S(_HEM[f.get("w", 0) % 2]).paint(g)
    COAT.paint(g)
    if br:
        COAT.paint(g, dy=br, clip=lambda x, y: y <= 47)
    pose = f.get("arm", "rest")
    arm_pose = "high" if pose in ("high", "clink") else pose
    if arm_pose == "rest":
        ARM["rest"].paint(g, dy=br)
    HEAD.paint(g, dx=hx, dy=hy + br)
    if f.get("talk"):
        MOUTH_OPEN.paint(g, dx=hx, dy=hy + br)
    if arm_pose != "rest":
        ax, ay = (1, -1) if pose == "clink" else (0, 0)
        ARM[arm_pose].paint(g, dx=ax, dy=br + ay)
        tankard(g, pose, br)
    return g


def F(**k):
    return k


# Idle: drifting; the wisp sways down its length, the hem flutters, the
# shoulders rise with a slow breath and the head nods a pixel.
IDLE = [F(w=0), F(w=1), F(w=2, br=-1), F(w=3, br=-1, hd=(0, -1)), F(w=4, br=-1, hd=(0, -1)),
        F(w=5, br=-1), F(w=6), F(w=7)]
# Talk (also his react, and the toast when the bell rings): the tankard
# lifted, raised high, a clink with the mouth open, and down again.
TALK = [F(arm="lift", w=0), F(arm="high", w=2, hd=(0, -1), talk=1),
        F(arm="clink", w=4, hd=(1, -1), talk=1), F(arm="lift", w=6)]
ANIMS = {
    "idle": {"loop": True, "frame_ms": [180] * 8, "frames": IDLE,
             "file": "patron_ghost_idle_strip08.png"},
    "talk": {"loop": True, "frame_ms": [140, 180, 260, 160], "frames": TALK,
             "file": "patron_ghost_talk_strip04.png"},
}
ORDER = ["idle", "talk"]


def build(f):
    return finish(compose(f))


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/laneb/ghost_test.png"
    which = sys.argv[2] if len(sys.argv) > 2 else "idle"
    fr = ANIMS[which]["frames"]
    from PIL import Image
    s = Image.new("RGBA", (96 * len(fr), 80))
    for i, f in enumerate(fr):
        s.paste(to_img(build(f)), (96 * i, 0))
    s.save(out)
    print("written", out)
