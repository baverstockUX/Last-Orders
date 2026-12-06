#!/usr/bin/env python3
"""Brenna Coalhand, the tavern's smith (lane B, wave 3). Standing 54 px in a
96 x 80 patron cell, anchor (48, 79), facing right. Built like Old Tobin
round 4 (assets/art/_wip/lute/tobin4.py): hand-placed palette-letter layers
in cell coordinates, rigid offsets and pose swaps per frame, a 1 px Ink
outline outside the silhouette only (cast_common.finish).

Look from assets/art/portraits/brenna.png and the B-1 guide sheet
(raw/B1b_8rgbZ_brenna.jpg): cropped copper hair, dark brown skin, broad
bare shoulders, soot on the cheek and forearm, a dark leather apron with
iron strap rings and a buckled belt, a pale rag, heavy boots, and the
hammer on her shoulder (bible 3: "broad, hammer on shoulder").

Parts, back to front: HAMMER (iron head behind her shoulder, handle across
the back of her neck), LEGS (trousers and boots), TORSO (neck, bare
shoulders, vest, apron, belt), NEAR arm (pose swaps: the wipe and the
talking hand), HEAD, FAR arm with the fist round the handle.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cast_common import L, S, blank, finish, to_img  # noqa: E402

# Hammer: iron head (N4 underside, N5 face, N6 top plane, N7 lit corner,
# H5 rim on the top edge), handle W3 top / W2 under, passing behind her
# head and neck; its butt shows past the fist.
HAMMER = S({
    30: [(32, "5555555")],
    31: [(31, "5hhgggRg5")],
    32: [(31, "ggggggRgq")],
    33: [(31, "gqqqqqRqq")],
    34: [(31, "gqqqqqRqqaaa")],
    35: [(31, "qqqqqqRqqwwwaa")],
    36: [(31, "RRRRRRRRR...ww")],
    37: [(32, "RRRRRRR")],
    39: [(55, "aaa")],
    40: [(55, "www")],
})

HEAD = L(44, 27, """
....55555.....
..5544444 55..
.544334444 45.
5333333333445.
3323333aAAAAA.
2332333aAAAAA.
2233aAAAAnnAA.
.22aAaAAAAeAAB
.22waaAAAAAAAA
..2wwaaAAAAwa.
...wwaaaaAnn..
....wwaaaaa...
......wwww....
""".replace(" ", "4"))
# Mouth shapes: closed is drawn in HEAD (the W2 lip line at x 55, 56).
MOUTH = {
    "open": S({36: [(54, "aew")], 37: [(54, "aa")]}),
    "wide": S({36: [(54, "aee")], 37: [(54, "aww")]}),
}

# Blink: the eye closes to a W1 lid line.
BLINK = S({34: [(54, "n")], 33: [(53, "aa")]})

# Torso: the neck, bare shoulders (H5 rim, W5, W4, W3, W2), the black vest
# at the armpits (N2, N3), the apron bib (W2 lit top, W1) on two straps with
# iron rings (N6, N7), the belt (W2 top, W1) with an iron buckle, and the
# apron skirt (W1 with H1 folds, a W2 sheen over the front knee, an H4 edge
# on the hearth side), hem at row 68.
TORSO = S({
    39: [(47, "wwwwww")],
    40: [(43, ".5AaanwwwwnaA55"[1:])],
    41: [(42, "BAAanawwwaanAAB5")],
    42: [(42, "oaanaAaaaAaanAA5")],
    43: [(42, "orghwwwwwwwwhga5")],
    44: [(42, "orggwwwwwwwwggaA")],
    45: [(42, "ornnnnnnnnnnnnaa")],
    46: [(42, "ornnnnnnnnnnnnwa")],
    47: [(42, "wonnnnnnnnnnnnnw")],
    48: [(42, "wonnnnnnnnnnnnnw")],
    49: [(42, "wonnnnnnnnnnnnnw")],
    50: [(42, "wonnnnnnnnnnnnnn")],
    51: [(42, "oonnnnnnnnnnnnnn")],
    52: [(42, "wwwwwwwwwhhwwwww")],
    53: [(42, "nnnnnnnnngqnnnnn")],
    54: [(43, "111111111111111")],
    55: [(43, "nnn1nnnnnnwwwnna")],
    56: [(43, "nnn1nnnnnnwwwnna")],
    57: [(42, "nnnn1nnnnnnwwwnna")],
    58: [(42, "nnnn1nnnnnnwwwnna")],
    59: [(42, "nnnn1nnnnnnwwwwnna")],
    60: [(41, "nnnnn1nnnnnnwwwwnna")],
    61: [(41, "nnnnn1nnnnnnwwwwnna")],
    62: [(41, "nnnnn1nnnnnnwwwwnna")],
    63: [(41, "nnnnn1nnnnnnnwww1na")],
    64: [(41, "nnnnnn1nnnnnnww1nna")],
    65: [(40, "nnnnnnn1nnnnnnnn1nna")],
    66: [(40, "nnnnnnn1nnnnnnnn1nnna")],
    67: [(40, "nnnnnnn1nnnnnnnn1nnna")],
    68: [(40, "111111111111111111111")],
})
# Trousers (N3, N4 lit front) below the hem and behind the apron's back
# edge, then the boots: a turned-down W3 cuff, W2 shaft with a W1 strap,
# W3 toe cap, W1 sole.
LEGS = S({
    60: [(39, "rr")],
    61: [(39, "rr")],
    62: [(39, "rr")],
    63: [(38, "rrr")],
    64: [(38, "rr")],
    65: [(38, "rr")],
    66: [(38, "rr")],
    67: [(38, "rr")],
    68: [(38, "rr")],
    69: [(39, "rRRRrr"), (51, "rRRRr")],
    70: [(39, "rRRRrr"), (51, "rRRRrr")],
    71: [(39, "rrrrrr"), (51, "rrrrrr")],
    72: [(39, "aaaaaaa"), (50, "aaaaaaa")],
    73: [(39, "wwwwwww"), (50, "wwwwwww")],
    74: [(39, "nnnnnnn"), (50, "nnnnnnn")],
    75: [(39, "wwwwwwaa"), (50, "wwwwwwaa")],
    76: [(39, "wwwwwwwaa"), (50, "wwwwwwwaa")],
    77: [(39, "wwwwwwwwww"), (50, "wwwwwwwwww")],
    78: [(39, "nnnnnnnnnn"), (50, "nnnnnnnnnn")],
})

# Near arm: the big shoulder at her back (H5 rim, W5, W4), a W2 line under
# the deltoid, the upper arm, the elbow, a forearm with a soot smudge (N4),
# and the hand at her hip with the rag (N7, N6 folds).
_UPPER = {
    40: [(39, "5555")],
    41: [(37, "55BBBB")],
    42: [(36, "5BBBAAA")],
    43: [(36, "BBAAAAa")],
    44: [(35, "5BAAAAaa")],
    45: [(35, "BAAAaaaw")],
    46: [(35, "AAaaawwo")],
    47: [(35, "Aaaaaw")],
    48: [(35, "Aaaaaw")],
    49: [(35, "aaaaaw")],
    50: [(35, "aaaaww")],
    51: [(35, "waaaw")],
    52: [(36, "waaa")],
}
NEAR = {
    "rest": S({**_UPPER, **{
        53: [(36, "wwaaA")],
        54: [(37, "waaAA")],
        55: [(38, "waRRA")],
        56: [(38, "wwaRA")],
        57: [(39, "wwaAA")],
        58: [(40, "wwaAB")],
        59: [(40, "hhhhhhg")],
        60: [(39, "ghhhhhhg")],
        61: [(39, "gghhghhg")],
        62: [(40, "gghggg")],
        63: [(41, "gggg")],
        64: [(42, "gg")],
    }}),
    "low": S({**_UPPER, **{
        53: [(36, "wwaaA")],
        54: [(37, "waaAA")],
        55: [(38, "waRRA")],
        56: [(38, "wwaRA")],
        57: [(39, "wwaAA")],
        58: [(40, "wwaAA")],
        59: [(40, "wwaAB")],
        60: [(40, "hhhhhhg")],
        61: [(39, "ghhhhhhg")],
        62: [(39, "gghhghg")],
        63: [(40, "ggggg")],
        64: [(41, "ggg")],
    }}),
    "high": S({**_UPPER, **{
        53: [(36, "wwaaA")],
        54: [(37, "waaAA")],
        55: [(38, "waRRA")],
        56: [(39, "waAAB")],
        57: [(40, "hhhhhh")],
        58: [(39, "ghhhhhhg")],
        59: [(39, "gghhhhg")],
        60: [(40, "gghhg")],
        61: [(41, "ggg")],
        62: [(41, "gg")],
    }}),
    # Talking: forearm forward, palm up at her waist, the rag hanging from it.
    "palm": S({**_UPPER, **{
        53: [(36, "wwaaAAA5")],
        54: [(37, "wwaaAAAB5")],
        55: [(38, "wwwaaaAAB")],
        56: [(44, "hhggw")],
        57: [(44, "ghhg")],
        58: [(45, "gg")],
    }}),
}
# Far arm: forearm up the front of her torso (H5 rim on the hearth side),
# the elbow at the bottom, and the fist round the handle (H5 knuckle rim,
# W5 knuckles, W3 fingers, a W2 crease).
FAR = S({
    37: [(58, "5555")],
    38: [(57, "5BBBB5")],
    39: [(57, "ABBBBAa")],
    40: [(57, "aaAAAaw")],
    41: [(58, "waaaw")],
    42: [(58, "aAA5")],
    43: [(58, "aAA5")],
    44: [(58, "aAA5")],
    45: [(58, "aAA5")],
    46: [(58, "waA5")],
    47: [(57, "wwaaA")],
    48: [(57, "wwwa")],
})


def compose(f):
    g = blank()
    br = f.get("br", 0)          # breath: -1 lifts shoulders, head, hammer and arms
    hx, hy = f.get("hd", (0, 0))
    hm = f.get("hm", 0)          # the hammer (and the fist on it) lifted or dropped
    HAMMER.paint(g, dy=br + hm)
    LEGS.paint(g)
    TORSO.paint(g)
    if br:
        TORSO.paint(g, dy=br, clip=lambda x, y: y <= 45)
    NEAR[f.get("near", "rest")].paint(g, dy=0)
    if br:
        NEAR[f.get("near", "rest")].paint(g, dy=br, clip=lambda x, y: y <= 45)
    HEAD.paint(g, dx=hx, dy=hy + br)
    if f.get("blink"):
        BLINK.paint(g, dx=hx, dy=hy + br)
    m = f.get("mouth")
    if m:
        MOUTH[m].paint(g, dx=hx, dy=hy + br)
    FAR.paint(g, dy=br + hm)
    if hm < 0:                   # the forearm stretches to the lifted fist
        FAR.paint(g, dy=br, clip=lambda x, y: y >= 44)
    return g


def F(**k):
    return k


IDLE = [F(near="rest"), F(near="low"), F(near="rest", br=-1), F(near="high", br=-1),
        F(near="rest", br=-1), F(near="low", br=-1), F(near="rest", blink=1), F(near="high")]
TALK = [F(near="palm", mouth="open", hd=(0, -1)), F(near="palm"),
        F(near="palm", mouth="wide", hd=(0, -1), br=-1), F(near="palm", br=-1)]
# Strike (her idle gesture; the anvil clang and the sparks fire as it
# starts, at the hammer head over her shoulder, tavern_view.gd): the
# hammer bounced down on her shoulder with the head ducking under it, the
# recoil up, the settle, and a breath.
STRIKE = [F(hm=1, hd=(0, 1), near="low"), F(hm=-3, near="low"), F(hm=-2, br=-1),
          F(hm=-1, br=-1), F(), F(blink=1)]
ANIMS = {
    "idle": {"loop": True, "frame_ms": [160] * 8, "frames": IDLE,
             "file": "patron_brenna_idle_strip08.png"},
    "strike": {"loop": False, "frame_ms": [110, 90, 90, 110, 140, 160], "frames": STRIKE,
               "file": "patron_brenna_strike_strip06.png"},
    "talk": {"loop": True, "frame_ms": [120] * 4, "frames": TALK,
             "file": "patron_brenna_talk_strip04.png"},
}

ORDER = ["idle", "talk", "strike"]


def build(f):
    return finish(compose(f))


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/laneb/brenna_test.png"
    which = sys.argv[2] if len(sys.argv) > 2 else "idle"
    fr = ANIMS[which]["frames"]
    from PIL import Image
    s = Image.new("RGBA", (96 * len(fr), 80))
    for i, f in enumerate(fr):
        s.paste(to_img(finish(compose(f))), (96 * i, 0))
    s.save(out)
    print("written", out)
