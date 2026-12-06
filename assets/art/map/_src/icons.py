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

def _boss() -> Canvas:
    """The lair: a chained double door under a horned crest (more of a
    threat than the Elite's skull): stone arch, oak leaves, a gold padlock."""
    c = Canvas(ICON, ICON)
    # Stone arch.
    for y in range(5, 16):
        for x in range(1, 15):
            dy = max(0, 9 - y)
            if (x - 7.5) ** 2 / 42.0 + dy * dy / 16.0 <= 1.0:
                c.px(x, y, "a")
    for x in range(1, 15):
        for y in range(5, 16):
            if c.get(x, y) == "a" and c.get(x, y - 1) == ".":
                c.px(x, y, "p")
    # The two leaves.
    for y in range(8, 16):
        for x in range(4, 12):
            dy = max(0, 10 - y)
            if (x - 7.5) ** 2 / 16.0 + dy * dy / 6.0 <= 1.0:
                c.px(x, y, "n" if x in (4, 6, 9, 11) else "o")
    c.vline(7, 9, 15, "k")
    c.vline(8, 9, 15, "k")
    # Iron band and the padlock.
    c.hline(4, 11, 13, "p")
    c.stamp(6, 10, ["GYGG", "GkkG", "GGGn"])
    # Horned crest over the keystone.
    c.stamp(6, 1, ["kkkk", "kGYk", "kGGk", ".kk."])
    c.stamp(0, 0, ["k.....", "bk....", "pbkk..", ".ppbbk"])
    c.stamp(10, 0, [".....k", "....kb", "..kkbp", "kbbpp."])
    c.outline()
    return c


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
    ("boss", None),
    ("final", FINAL),
    ("unknown", UNKNOWN),
    ("start", START),
]


def icon(name: str) -> Canvas:
    for n, rows in ICONS:
        if n == name:
            if rows is None:
                return _swords() if name == "fight" else _boss()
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
        "....kkkk....",
        "...kpkkpk...",
        "...kpk.kpk..",
        "....kppkk...",
        "...kkGGkk...",
        "..kGYYGGtk..",
        ".kGYrRRrGtk.",
        ".kGrRRRrGtk.",
        ".kGrrRrrGtk.",
        "..kGrrrGtk..",
        "...ktGGtk...",
        "....kkkk....",
    ]),
    ("rest", [
        "........kkk.",
        ".kkk...kkLkk",
        "kRRRk..kLLLk",
        "kRbRRkkkkLkk",
        "kRbRRRRRkkk.",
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
