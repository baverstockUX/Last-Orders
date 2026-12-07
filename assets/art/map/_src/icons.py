"""16 x 16 legend icons that match the chamber art (art bible 7: 1 px Ink
outline, 3/4 view, at most 8 colours each), and 12 x 12 reward pips.

Master palette only, so one sheet serves every act.
"""
from __future__ import annotations

from pix import Canvas

ICON = 16


def _swords() -> Canvas:
    """Crossed blades over a heater shield (the Fight chamber's prop): 2 px
    blades, 2 px Gold crossguards, Dark oak grips."""
    c = Canvas(ICON, ICON)
    # The shield behind the crossing.
    for y in range(3, 13):
        j = y - 3
        hw = 4.0 if j < 5 else 4.0 * (1.0 - ((j - 4) / 6.0) ** 1.6)
        for x in range(16):
            if abs(x - 7.5) < hw:
                c.px(x, y, "t" if y == 3 else ("a" if abs(x - 7.5) > hw - 1.0 else "o"))
    a = Canvas(ICON, ICON)
    for i in range(9):
        a.px(1 + i, 1 + i, "p")
        a.px(2 + i, 1 + i, "b")
    # Crossguard, 2 px thick, across the blade's foot.
    for k in range(-2, 3):
        a.px(10 + k, 10 - k, "G")
        a.px(11 + k, 10 - k, "G")
    a.px(12, 11, "n")
    a.px(13, 12, "n")
    a.px(13, 11, "n")
    a.rect(14, 13, 1, 1, "G")
    b = a.flipped()
    c.blit(b, 0, 0)
    c.blit(a, 0, 0)
    c.outline()
    return c


ELITE = [
    "................",
    ".k....kkkk....k.",
    "kbk.kkGGGGkk.kbk",
    "kpbkGGooooGGkbpk",
    ".kpbkkkkkkkkbpk.",
    "..kpkbbbbbbkpk..",
    "...kbbbbbbbbk...",
    "..kGkbkkbkkbkGk.",
    "..kGkbRkbkRbkGk.",
    "..kGkbbkbbkbkGk.",
    "..kGokpbbbpkoGk.",
    "..kGonkbkbkonGk.",
    "..kGoonkkknooGk.",
    "..kGonoonoonoGk.",
    "..kGonoonoonoGk.",
    "..kkkkkkkkkkkkk.",
]

EVENT = [
    "......kkk.......",
    ".....kp.pk......",
    "....kkkkkkk.....",
    "...kappppaak....",
    "...kkkkkkkkk....",
    "...kaAbbbAak....",
    "...kabAAAbak....",
    "...kaAAAbAak....",
    "...kaAAbAAak....",
    "...kaQQbQQak....",
    "...kaQQQQQak....",
    "...kaQQbQQak....",
    "...kkkkkkkkk....",
    "....kaaaaak.....",
    ".....kkkkk......",
    "................",
]

MERCHANT = [
    "................",
    ".kkkkkkkkkkkkkk.",
    "kvvssvvssvvssvvk",
    "kvvssvvssvvssvvk",
    "kvvhhvvhhvvhhvvk",
    ".kkkkkkkkkkkkkk.",
    ".ko..........ok.",
    ".ko.kk...kkk.ok.",
    ".kokvk..kYGGkok.",
    ".kokvk..kGnGkok.",
    "kkkkkkkkkkkkkkkk",
    "khhhhhhhhhhhhhhk",
    "kooooooooooooook",
    "koonoooonoooonok",
    "knnnnnnnnnnnnnnk",
    "kkkkkkkkkkkkkkkk",
]

HEARTH = [
    "................",
    ".......kk.......",
    "......kFFk......",
    "......kFFk......",
    ".....kFGGFk.....",
    "....kFFGGFFk....",
    "....kFGYYGFk....",
    "...kFGYYYYGFk...",
    "...kFGYYYYGFk...",
    "...kFGGYYGGFk...",
    "..kkkkFGGFkkkk..",
    ".kpkookkkkoonkk.",
    ".kakkoonnoonkpk.",
    "kpppknkkkknkpppk",
    "kaaakk....kkaaak",
    ".kkk........kkk.",
]

TREASURE = [
    "................",
    "................",
    "...kkkkkkkkkk...",
    "..kttYGttYGttk..",
    ".kthtYGttYGtttk.",
    ".koooYGooYGoook.",
    ".knnnYGkkYGnnnk.",
    ".kcccYkGGkGcccc.",
    ".koooYkGkkGoook.",
    ".kotoYGkkYGotok.",
    ".koooYGooYGoook.",
    ".koooYGooYGoook.",
    ".knnnYGnnYGnnnk.",
    ".knnnGtnnGtnnnk.",
    "..kkkkkkkkkkkk..",
    "................",
]

# The lair's sign, shared with the gauge: a horned skull over a lowered
# portcullis (N6 bars with Soot gaps and an N5 crossbar between stone posts).
# 14 px tall with the horn tips at y 2, so a legend row above keeps a gap.
BOSS = [
    "................",
    "................",
    "kk............kk",
    "kbk..........kbk",
    "kbpk..kkkk..kpbk",
    ".kbpkkbbbbkkpbk.",
    "..kpbbbbbbbbpk..",
    "..kkbkkbbkkbkk..",
    "...kbRkbbkRbk...",
    ".kkkbbbkkbbbkkk.",
    "kpaakbkbbkbkaapk",
    "kdakpxpxxpxpkadk",
    "kdakaaaaaaaakadk",
    "kdakpxpxxpxpkadk",
    "kdakpxpxxpxpkadk",
    "kkkkkkkkkkkkkkkk",
]


FINAL = [
    "................",
    "....kkkkkkk.....",
    "....kbbbbpk.....",
    "....kbkbkpk.....",
    "....kbbkbpk.....",
    "....kbkbkpk.....",
    "....kpppppk.....",
    ".kkkkkkkkkkkkkk.",
    ".kbbbbpkkbbbbpk.",
    ".kbkbkpkkbkbkpk.",
    ".kbbkbpkkbbkbpk.",
    ".kbkbkpkkbkbkpk.",
    ".kpppppkkpppppk.",
    ".kkkkkkkkkkkkkk.",
    "................",
    "................",
]

UNKNOWN = [
    ".....kkkkkk.....",
    "...kkuuuuuukk...",
    "..kuuxxxxxxuuk..",
    ".kuxxpbbbpxxxuk.",
    ".kuxpbxxxbpxxuk.",
    "kuxxbxxxxpbxxxuk",
    "kuxxxxxxxbpxxxuk",
    "kuxxxxxxbbxxxxuk",
    "kuxxxxxbbxxxxxuk",
    "kuxxxxxbxxxxxxuk",
    "kuxxxxxxxxxxxxuk",
    "kuxxxxxbpxxxxxuk",
    "kuxxxxxpbxxxxxuk",
    "kuxxxxxxxxxxxxuk",
    "kuuuuuuuuuuuuuuk",
    "kkkkkkkkkkkkkkkk",
]

START = [
    "................",
    "..........kkkkkk",
    "..........kthhtk",
    "..........kooook",
    ".......kkkkkkkk.",
    ".......kthhhtk..",
    ".......koooook..",
    "....kkkkkkkkk...",
    "....kthhhhtk....",
    "....kooooook....",
    ".kkkkkkkkkk.....",
    ".kthhhhhtk......",
    ".koooooook......",
    "kkkkkkkkkkkk....",
    "kpppppppppppk...",
    "kkkkkkkkkkkkk...",
]

ICONS = [
    ("fight", None),
    ("elite", ELITE),
    ("event", EVENT),
    ("merchant", MERCHANT),
    ("hearth", HEARTH),
    ("treasure", TREASURE),
    ("boss", BOSS),
    ("final", FINAL),
    ("unknown", UNKNOWN),
    ("start", START),
]


def icon(name: str) -> Canvas:
    for n, rows in ICONS:
        if n == name:
            if rows is None:
                return _swords()
            c = Canvas(ICON, ICON)
            c.stamp(0, 0, rows)
            return c
    raise KeyError(name)


# --- 12 x 12 reward pips ------------------------------------------------------

REWARDS = [
    ("xp", [
        "............",
        ".....kk.....",
        "....kYYk....",
        "....kYGk....",
        ".kkkkYGkkkk.",
        "kYYYYYGGGGGk",
        ".kkGYYGGGkk.",
        "..kGYGGGtk..",
        "..kYGkkGtk..",
        ".kGGk..kGtk.",
        ".kkk....kkk.",
        "............",
    ]),
    ("gold", [
        "....kkkk....",
        "..kkYYYGkk..",
        ".kYYGGGGGGk.",
        ".kYGGGGGGtk.",
        "kYGGGttGGGtk",
        "kYGGtGGtGGtk",
        "kGGGtGGtGGtk",
        "kGGGGttGGGtk",
        ".kGGGGGGGtk.",
        ".kGGGGGGttk.",
        "..kkttttkk..",
        "....kkkk....",
    ]),
    ("embers", [
        "............",
        ".....k......",
        "....kFk.....",
        "....kFFk....",
        "...kFGFk.k..",
        "..kFFGFkkFk.",
        "..kFGYGFFFk.",
        ".kFGYYYGFk..",
        ".kFGYYYGFk..",
        "..kFGGGFk...",
        "...kkkkk....",
        "............",
    ]),
    ("relic", [
        "kk........kk",
        "kpk......kpk",
        ".kpk....kpk.",
        "..kpk..kpk..",
        "...kpkkpk...",
        "...kGYYGk...",
        "..kGRbRRtk..",
        ".kGRRRRrrtk.",
        ".kGRRrrrvtk.",
        ".kGrrrrvvtk.",
        "..ktrvvvtk..",
        "...kkkkkk...",
    ]),
    ("rest", [
        "........kkk.",
        ".......kkLkk",
        ".......kLLLk",
        ".......kkLkk",
        ".kkkk.kkkk..",
        "kRbRRkRRRRk.",
        "kbRRRRRRRrk.",
        "kRRRRRRRRrk.",
        ".kRRRRRRrk..",
        "..kRRRRrk...",
        "...kRRrk....",
        "....kkk.....",
    ]),
    ("check", [
        ".....kk.....",
        "...kkbbkk...",
        ".kkbbkkbbkk.",
        "kbbbkbbkbbpk",
        "kbbkbbbbkbpk",
        "kbbkbbbbkbpk",
        "kbkbbbbbbkpk",
        "kbkkkkkkkkpk",
        "kkbbbbbbbpkk",
        ".kkbbbbppkk.",
        "...kkppkk...",
        ".....kk.....",
    ]),
    ("wares", [
        "............",
        "....kkkk....",
        "...ktook....",
        "....kkk.....",
        "..kkoookk...",
        ".ktoooooonk.",
        ".ktookkoonk.",
        ".ktokGGkonk.",
        ".ktokYGkonk.",
        ".kooonnoonk.",
        "..kkkkkkkk..",
        "............",
    ]),
    ("loot", [
        "............",
        "............",
        "..kkkkkkkk..",
        ".ktYGttYGtk.",
        ".koYGkkYGok.",
        ".kkkkGGkkkk.",
        ".koYGkkYGok.",
        ".koYGooYGok.",
        ".knGtnnGtnk.",
        "..kkkkkkkk..",
        "............",
        "............",
    ]),
]
REWARD = 12


def reward(name: str) -> Canvas:
    for n, rows in REWARDS:
        if n == name:
            c = Canvas(REWARD, REWARD)
            c.stamp(0, 0, rows)
            return c
    raise KeyError(name)
