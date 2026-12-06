"""16 x 16 legend icons that match the chamber art (art bible 7: 1 px Ink
outline, 3/4 view, at most 8 colours each), and 12 x 12 reward pips.

Master palette only, so one sheet serves every act.
"""
from __future__ import annotations

from pix import Canvas

ICON = 16


def _swords() -> Canvas:
    a = Canvas(ICON, ICON)
    # One blade from the top-left: Bone edge, Pewter body; brass guard; oak grip.
    for i in range(9):
        a.px(2 + i, 1 + i, "p")
        a.px(3 + i, 1 + i, "b")
    for k in range(-2, 3):
        a.px(11 + k, 10 - k, "G")
    a.px(9, 12, "Y")
    a.px(12, 11, "n")
    a.px(13, 12, "n")
    a.px(14, 13, "G")
    b = a.flipped()
    b.blit(a, 0, 0)
    b.outline()
    return b


ELITE = [
    "................",
    ".k............k.",
    "kbk..........kbk",
    "kpbk........kbpk",
    ".kpbk.kkkk.kbpk.",
    "..kpbkbbbbkbpk..",
    "...kkbbbbbbkk...",
    "....kbbbbbbpk...",
    "...kbkkbbkkpk...",
    "...kbkRkbkRkpk..",
    "...kbbkbbbkbpk..",
    "....kpbbkbbpk...",
    ".....kpbbbpk....",
    ".....kbkbkbk....",
    "......kkkkk.....",
    "................",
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
    "krrssrrssrrssrrk",
    "krrssrrssrrssrrk",
    "kvvhhvvhhvvhhvvk",
    ".kkkkkkkkkkkkkk.",
    ".ko..........ok.",
    ".ko.kk...kkk.ok.",
    ".kokMk..kYGGkok.",
    ".kokMk..kGtGkok.",
    "kkkkkkkkkkkkkkkk",
    "kthhhhhhhhhhhhtk",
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

BOSS = [
    ".....kkkkkk.....",
    "...kkppppppkk...",
    "..kpaaaaaaaapk..",
    ".kpakkkkkkkkapk.",
    ".kakonnnknonkak.",
    "kpaknonnknnokapk",
    "kpakpnnpkpnnkapk",
    "kpaknpnokpnpkapk",
    "kpaknnkkkkkpkapk",
    "kpaknpkGYGkokapk",
    "kpakpnkGkGknkapk",
    "kpakonkkkkkpkapk",
    "kpakknpnkpnnkapk",
    "kpaknonnknnokapk",
    "kaaakkkkkkkkkaak",
    "kkkkkkkkkkkkkkkk",
]

FINAL = [
    "................",
    ".....kkkkkk.....",
    "....kbbbbbpk....",
    "....kbkbbbpk....",
    "....kbbbbbpk....",
    "....kbbbkbpk....",
    "....kppppppk....",
    ".kkkkkk.kkkkkk..",
    "kbbbbbpkkbbbbbpk",
    "kbkbbbpkkbkbkbpk",
    "kbbbbbpkkbbbbbpk",
    "kbbbkbpkkbkbkbpk",
    "kppppppkkppppppk",
    ".kkkkkk..kkkkkk.",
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
        "............",
        "...kkkkk....",
        "..kYYGGGk...",
        ".kYGGGGGtk..",
        ".kYGkkkGtk..",
        ".kGGkGGGtk..",
        ".kGGkkkGtk..",
        ".kGGGGkGtk..",
        ".kGkkkGGtk..",
        "..ktGGGttk..",
        "...kkkkkk...",
        "............",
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
        "..kk....kk..",
        ".kpk....kpk.",
        ".kpk....kpk.",
        "..kpk..kpk..",
        "...kpkkpk...",
        "...kkGGkk...",
        "..kGYYGGtk..",
        ".kGYrrRGGtk.",
        ".kGrRRrGGtk.",
        "..kGrrGGtk..",
        "...ktGGtk...",
        "....kkkk....",
    ]),
    ("rest", [
        "............",
        ".kkk....kkk.",
        "kRRRk..kRRRk",
        "kRbRRkkRRRrk",
        "kRbRRRRRRRrk",
        "kRRRRRRRRRrk",
        ".kRRRRRRRrk.",
        "..kRRRRRrk..",
        "...kRRRrk...",
        "....kRrk....",
        ".....kk.....",
        "............",
    ]),
    ("check", [
        ".....kk.....",
        "...kkbbkk...",
        ".kkbbbbbbkk.",
        "kbbkbbbbkbpk",
        "kbbbkkkkbbpk",
        "kbbkbbbbkbpk",
        "kbkbbkkbbkpk",
        "kbkbkbbkbkpk",
        "kpkkbbbbkkak",
        ".kkpppppakk.",
        "...kkaakk...",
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
