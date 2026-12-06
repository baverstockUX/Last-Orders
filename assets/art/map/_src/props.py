"""Chamber props of the cellar cutaway, hand placed pixel by pixel.

Each function returns a Canvas whose bottom row stands on the chamber floor
(bottom-centre anchor). Variants: "lit" (the encounter waits) and "spent"
(the room is done). Colour codes: see pix.MASTER; S T U V W are the act's
stone ramp, 1 to 6 the act's accent ramp.
"""
from __future__ import annotations

from pix import Canvas

W, H = 44, 36  # ordinary chamber prop canvas
BOSS_W, BOSS_H = 128, 76
FINAL_W, FINAL_H = 64, 60


# --- shared bits ---------------------------------------------------------------

SKULL = [
    "..kkkkk..",
    ".kbbbbbk.",
    "kbbbbbbpk",
    "kbkkbkkpk",
    "kbkRbkRpk",
    "kpbbkbbpk",
    ".kpbbbpk.",
    ".kbkbkbk.",
    "..kkkkk..",
]

SMALL_SKULL = [
    ".kkkk.",
    "kbbbpk",
    "kkbkpk",
    "kbbbpk",
    ".kbkk.",
]

BONE_H = [
    "kk...kk",
    "kbkkkbk",
    "kbbbbbk",
    "kpkkkpk",
    "kk...kk",
]

COIN = ["kkk", "kYG", "kGt"]


def _sword(c: Canvas, tip: tuple[int, int], length: int) -> None:
    """A sword running down and to the right from its point at [tip].

    The blade is a 3 px diagonal band (Bone top edge, Pewter body, Ash
    underside), then a brass guard across it, an oak grip and a brass pommel.
    Mirror the canvas for the other hand.
    """
    tx, ty = tip
    for i in range(length):
        x, y = tx + i, ty + i
        c.px(x, y, "p")
        c.px(x + 1, y, "b")
        if i > 0:
            c.px(x, y + 1, "a")
    gx, gy = tx + length, ty + length
    for k in range(-3, 4):
        c.px(gx + k, gy - k, "G")
        c.px(gx + k + 1, gy - k, "t" if k < 3 else "G")
    c.px(gx - 3, gy + 3, "Y")
    c.px(gx - 2, gy + 2, "Y")
    for j in range(1, 4):
        c.px(gx + j, gy + j, "n")
        c.px(gx + j + 1, gy + j, "o")
    c.rect(gx + 4, gy + 4, 2, 2, "G")
    c.px(gx + 4, gy + 4, "Y")
    c.px(gx + 5, gy + 5, "t")


def _crossed_swords(top: int) -> Canvas:
    a = Canvas(W, H)
    _sword(a, (6, top), 23)
    b = a.flipped()
    b.blit(a, 0, 0)
    # An iron wall ring where the blades cross.
    b.stamp(19, top + 13, [".kkkk.", "kpbbak", "kb..ak", "kp..ak", "kaaaak", ".kkkk."])
    return b


# --- Fight --------------------------------------------------------------------

def fight(variant: str) -> Canvas:
    if variant == "lit":
        # Crossed swords hung on the back wall over a scuffed floor.
        c = _crossed_swords(1)
        # A dented helm, scattered bones and a blood trail.
        c.stamp(33, 29, [
            "..kkkk..",
            ".kbppppk",
            "kbbpppak",
            "kpppkpak",
            "kaaaaaak",
            ".kkkkkk.",
        ])
        c.stamp(2, 31, BONE_H)
        c.stamp(11, 33, ["kkk", "kbk"])
        for x, y in ((17, 34), (18, 34), (18, 33), (23, 35), (24, 35), (27, 34), (28, 34)):
            c.px(x, y, "r")
        c.px(17, 33, "R")
    else:
        # Spent: the wall pegs are bare, the blades lie where they fell.
        c = Canvas(W, H)
        for x in (11, 31):
            c.stamp(x, 8, [".kk.", "kppk", "kaak", ".kk."])
        c.stamp(19, 18, [".kkkk.", "kpbbak", "kb..ak", "kp..ak", "kaaaak", ".kkkk."])
        _floor_sword(c, 3, 33, 1)
        _floor_sword(c, 40, 31, -1)
        c.stamp(16, 30, [
            "..kkkk..",
            ".kbppppk",
            "kbbpppak",
            "kpppkpak",
            "kaaaaaak",
            ".kkkkkk.",
        ])
        c.stamp(27, 31, BONE_H)
    c.outline()
    return c


def _floor_sword(c: Canvas, x: int, y: int, d: int) -> None:
    """A sword lying on the floor, pommel at [x], pointing in direction [d]."""
    c.rect(min(x, x + d), y, 2, 2, "G")
    c.px(x + 2 * d, y, "n")
    c.px(x + 3 * d, y, "o")
    c.px(x + 2 * d, y + 1, "n")
    c.px(x + 3 * d, y + 1, "n")
    c.vline(x + 4 * d, y - 2, y + 3, "G")
    c.px(x + 4 * d, y - 2, "Y")
    for i in range(5, 21):
        c.px(x + i * d, y, "b")
        c.px(x + i * d, y + 1, "p")
    c.px(x + 21 * d, y + 1, "p")


# --- Elite --------------------------------------------------------------------

def elite(variant: str) -> Canvas:
    c = Canvas(W, H)
    # Stone frame with an arched head.
    _arch_block(c, 7, 2, 30, 34, "U", "V", "T")
    # Gold elite rim inside the frame (art bible 4.3).
    _arch_ring(c, 10, 5, 24, 31, "G")
    if variant == "lit":
        # Door leaf: oak planks with iron bands and studs.
        _arch_fill(c, 11, 6, 22, 30, "o")
        for x in (15, 19, 23, 27):
            for y in range(6, 36):
                if c.get(x, y) == "o":
                    c.px(x, y, "n")
        for x in range(11, 33):
            for y in range(6, 12):
                if c.get(x, y) == "o" and c.get(x, y - 1) in ("G", "."):
                    c.px(x, y, "t")
        for by in (12, 27):
            c.hline(11, 32, by, "a")
            c.hline(11, 32, by + 1, "a")
            c.hline(11, 32, by, "p")
            for sx in (12, 16, 20, 24, 28, 31):
                c.px(sx, by, "b")
            c.hline(11, 32, by + 2, "c")
        # Horned skull nailed to the door.
        c.stamp(17, 15, SKULL)
        c.stamp(11, 13, ["k....", "pk...", "bpk..", ".bpkk", "..bbp"])
        c.stamp(28, 13, ["....k", "...kp", "..kpb", "kkpb.", "pbb.."])
        # Ring pull.
        c.stamp(27, 21, [".kkk.", "kp.pk", "kp.pk", ".kpk."])
        c.vline(29, 30, 34, "c")
        # Mould or weed at the foot of the frame.
        for x, y in ((8, 34), (9, 34), (8, 33), (34, 34), (35, 34), (35, 33), (36, 34)):
            c.px(x, y, "3")
        c.px(9, 33, "4")
        c.px(35, 32, "4")
    else:
        # Spent: the door is smashed in. Dark beyond, a broken leaf, the skull down.
        _arch_fill(c, 11, 6, 22, 30, "k")
        _arch_fill(c, 13, 9, 18, 27, "x")
        c.rect(11, 6, 4, 30, "o")
        c.vline(14, 6, 35, "n")
        c.hline(11, 14, 12, "p")
        c.hline(11, 14, 27, "p")
        # Splinters on the threshold.
        c.stamp(18, 32, ["..t...", ".ton..", "onn.tn", "nn.onn"])
        c.stamp(27, 30, SMALL_SKULL)
        c.px(29, 31, "k")
    c.outline()
    return c


def _arch_mask(x: int, y: int, w: int, h: int) -> set[tuple[int, int]]:
    """Pixels of an arch-headed rectangle (semicircular head, flat foot)."""
    out = set()
    r = w / 2.0
    cx = x + r - 0.5
    head = y + int(r * 0.75)
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            if yy >= head:
                out.add((xx, yy))
            else:
                dy = (head - yy) / 0.75
                if (xx - cx) ** 2 + dy * dy <= r * r:
                    out.add((xx, yy))
    return out


def _arch_fill(c: Canvas, x: int, y: int, w: int, h: int, col: str) -> None:
    for xx, yy in _arch_mask(x, y, w, h):
        c.px(xx, yy, col)


def _arch_ring(c: Canvas, x: int, y: int, w: int, h: int, col: str) -> None:
    m = _arch_mask(x, y, w, h)
    for xx, yy in m:
        for dx, dy in ((1, 0), (-1, 0), (0, -1)):
            if (xx + dx, yy + dy) not in m:
                c.px(xx, yy, col)
                break


def _arch_block(c: Canvas, x: int, y: int, w: int, h: int, mid: str, hi: str, lo: str) -> None:
    """A stone doorframe: voussoirs around the head, quoins down the sides."""
    m = _arch_mask(x, y, w, h)
    for xx, yy in m:
        c.px(xx, yy, mid)
    # Block joints.
    for yy in range(y + 12, y + h, 5):
        for xx in range(x, x + w):
            if (xx, yy) in m and c.get(xx, yy) == mid:
                c.px(xx, yy, lo)
    for xx, yy in m:
        if (xx, yy - 1) not in m:
            c.px(xx, yy, hi)
    # Keystone.
    kx = x + w // 2 - 2
    c.rect(kx, y - 1, 4, 4, hi)
    c.hline(kx, kx + 3, y + 3, lo)


# --- Event --------------------------------------------------------------------

def event(variant: str) -> Canvas:
    c = Canvas(W, H)
    lit = variant == "lit"
    # Stone plinth.
    c.rect(14, 31, 15, 5, "U")
    c.hline(14, 28, 31, "V")
    c.hline(15, 27, 35, "T")
    c.vline(21, 32, 35, "T")
    # Iron lantern: ring, cap, cage, panes.
    c.stamp(19, 2, [".kkk.", "kp.pk", "kp.pk", ".kpk."])
    c.rect(16, 6, 12, 2, "a")
    c.hline(17, 26, 5, "p")
    c.rect(15, 8, 14, 1, "a")
    pane = "A" if lit else "x"
    pane2 = "Q" if lit else "u"
    c.rect(16, 9, 12, 18, pane)
    # Cage bars.
    for x in (16, 21, 22, 27):
        c.vline(x, 9, 26, "a")
    c.hline(16, 27, 9, "p")
    c.hline(16, 27, 26, "a")
    # Inner glow banding (hard steps, no gradient).
    for x in range(17, 21):
        c.vline(x, 21, 25, pane2)
    for x in range(23, 27):
        c.vline(x, 21, 25, pane2)
    c.rect(15, 27, 14, 2, "a")
    c.hline(16, 27, 28, "d")
    c.rect(19, 29, 6, 2, "d")
    # The question mark burning in the glass.
    q = [
        ".bbbb.",
        "bb..bb",
        "....bb",
        "...bb.",
        "..bb..",
        "..bb..",
        "......",
        "..bb..",
    ] if lit else [
        ".pppp.",
        "pp..pp",
        "....pp",
        "...pp.",
        "..pp..",
        "..pp..",
        "......",
        "..pp..",
    ]
    c.stamp(19, 11, q)
    # Cover the centre bars where the glyph sits.
    if lit:
        for y in range(11, 19):
            for x in (21, 22):
                if c.get(x, y) == "a":
                    c.px(x, y, "A")
        c.stamp(19, 11, q)
        # Strange motes drifting from the glass.
        for x, y in ((11, 8), (12, 8), (33, 13), (32, 13), (10, 18), (34, 4), (35, 4)):
            c.px(x, y, "A")
        for x, y in ((11, 9), (33, 14)):
            c.px(x, y, "Q")
    else:
        # Cracked, cold glass.
        for x, y in ((24, 10), (24, 11), (25, 12), (25, 13), (26, 14)):
            c.px(x, y, "p")
    # A bone die by the plinth (the event's check).
    die = [
        "..kkk..",
        ".kbbbk.",
        "kbbkbbk",
        "kpbbbpk",
        "kppkppk",
        ".kpppk.",
        "..kkk..",
    ]
    if lit:
        c.stamp(33, 29, die)
    else:
        c.stamp(4, 29, die)
    c.outline()
    return c


# --- Merchant ------------------------------------------------------------------

def merchant(variant: str) -> Canvas:
    c = Canvas(W, H)
    open_ = variant == "lit"
    # Posts.
    for x in (5, 37):
        c.rect(x, 7, 2, 29, "o")
        c.vline(x, 7, 35, "t")
    if open_:
        # Striped awning in the act colours, scalloped edge.
        for x in range(2, 42):
            stripe = "r" if (x // 4) % 2 == 0 else "s"
            for y in range(3, 9):
                c.px(x, y, stripe)
            c.px(x, 2, "R" if stripe == "r" else "s")
        for x in range(2, 42):
            ph = x % 4
            if ph in (1, 2):
                c.px(x, 9, "r" if (x // 4) % 2 == 0 else "h")
        for x in range(2, 42):
            if c.get(x, 8) == "r":
                c.px(x, 8, "v")
            elif c.get(x, 8) == "s":
                c.px(x, 8, "h")
        # Keeper behind the counter: hood, shadowed face, glinting eyes.
        c.stamp(16, 12, [
            "...kkkkk...",
            "..kcnnnck..",
            ".kcnnnnnck.",
            ".kckkkkkck.",
            "kcnkYkYkcnk",
            "kcnkkkkkcnk",
            "kcnnckcnncnk",
            "kcnnnnnnnnck",
        ])
        # Lantern under the awning.
        c.stamp(31, 10, ["..k..", ".kak.", "kGYGk", "kYsYk", "kGYGk", ".kak."])
        # Counter top and front.
        c.rect(3, 20, 38, 3, "t")
        c.hline(3, 40, 20, "h")
        c.hline(3, 40, 22, "o")
        c.rect(4, 23, 36, 13, "o")
        for x in (8, 15, 22, 29, 36):
            c.vline(x, 23, 35, "n")
        c.hline(4, 39, 23, "n")
        # Wares: bottles, a coin stack, a pouch, a scroll.
        c.stamp(6, 13, [".k.", "kmk", "kMk", "kMLk"[:3], "kMk", "kmk", "kkk"])
        c.stamp(9, 15, [".k.", "kFk", "krk", "krk", "kkk"])
        c.stamp(27, 15, [".kkkk", "kGYGk", "kGtGk", "kYGGk", "kGtGk"])
        c.stamp(33, 16, [".kk..", "ktok.", "kthok", "kotok", ".kkk."])
    else:
        # Spent: awning rolled, shutters down, the keeper gone.
        for x in range(3, 41):
            c.px(x, 4, "r" if (x // 4) % 2 == 0 else "s")
            c.px(x, 5, "v" if (x // 4) % 2 == 0 else "h")
            c.px(x, 6, "c")
        c.rect(3, 9, 38, 3, "t")
        c.hline(3, 40, 9, "h")
        c.rect(4, 12, 36, 24, "n")
        for x in range(4, 40, 4):
            c.vline(x, 12, 35, "c")
            c.vline(x + 1, 12, 35, "o")
        # Crossbar and padlock.
        c.hline(4, 39, 22, "a")
        c.hline(4, 39, 21, "p")
        c.stamp(20, 21, [".kk.", "kaak", "kpak", "kkkk"])
        c.stamp(8, 28, ["kkk", "kYG", "kGt"])
    c.outline()
    return c


# --- Hearth --------------------------------------------------------------------

#: Where the hearth's animated flame stands (x of its centre, y of its foot) on the prop canvas.
HEARTH_FIRE = (20, 32)


def hearth(variant: str) -> Canvas:
    c = Canvas(W, H)
    burning = variant == "lit"
    # Ring of fire stones.
    for x, y, w_ in ((8, 32, 4), (12, 33, 4), (24, 33, 4), (28, 32, 4), (16, 34, 8)):
        c.rect(x, y, w_, 36 - y, "a")
        c.hline(x, x + w_ - 1, y, "p")
        c.px(x + w_ - 1, 35, "d")
    # Crossed logs.
    c.line(12, 32, 27, 27, "n")
    c.line(12, 33, 27, 28, "o")
    c.line(28, 32, 13, 27, "o")
    c.line(28, 33, 13, 28, "n")
    c.px(27, 27, "t")
    c.px(13, 27, "t")
    # Kettle warming on a flat stone.
    c.rect(1, 31, 7, 5, "U")
    c.hline(1, 7, 31, "V")
    c.stamp(1, 24, ["..kk...", ".kpak..", "kpppakk", "kaaaakp", "kaaaak.", ".kddk.."])
    if burning:
        # Glowing coals under the flame (the flame itself is animated at runtime).
        for x, y in ((17, 30), (18, 31), (19, 31), (20, 31), (21, 31), (22, 30), (19, 30), (21, 30)):
            c.px(x, y, "F")
        c.px(20, 30, "Y")
        c.px(18, 30, "G")
        c.px(22, 31, "R")
        # Bedroll laid out, a rolled blanket for a pillow.
        c.rect(31, 31, 13, 4, "3")
        c.hline(31, 43, 31, "4")
        c.hline(31, 43, 34, "2")
        c.vline(36, 31, 34, "s")
        c.vline(37, 31, 34, "h")
        c.stamp(39, 27, [".kkk.", "kbbpk", "kbppk", ".kkk."])
    else:
        # Burnt out: charred logs, one last ember and a curl of smoke.
        for x, y in ((15, 29), (20, 28), (25, 29), (18, 30), (22, 30)):
            c.px(x, y, "c")
        for x, y in ((18, 31), (19, 31), (20, 31), (21, 31)):
            c.px(x, y, "u")
        c.px(20, 31, "R")
        c.px(18, 31, "F")
        for x, y in ((20, 25), (21, 24), (21, 23), (20, 22), (19, 21), (19, 20), (20, 19), (21, 18)):
            c.px(x, y, "a")
        c.px(19, 22, "d")
        # Bedroll rolled and tied.
        c.stamp(33, 30, ["kkkkkkkkkk", "k33433433k", "k2s22s222k", ".kkkkkkkk."])
    c.outline()
    return c


# --- Treasure ------------------------------------------------------------------

def _chest_body(c: Canvas, x0: int, top: int, w_: int, bottom: int) -> None:
    c.rect(x0, top, w_, bottom - top + 1, "o")
    c.hline(x0, x0 + w_ - 1, top, "t")
    for x in range(x0 + 4, x0 + w_ - 1, 5):
        c.vline(x, top + 1, bottom, "n")
    c.rect(x0, bottom - 2, w_, 3, "n")
    c.hline(x0, x0 + w_ - 1, bottom - 2, "o")


def _chest_bands(c: Canvas, x0: int, w_: int, y0: int, y1: int) -> None:
    for bx in (x0 + 3, x0 + w_ - 5):
        c.vline(bx, y0, y1, "Y")
        c.vline(bx + 1, y0, y1, "G")
        c.px(bx, y1, "G")
        c.px(bx + 1, y1, "t")


def treasure(variant: str) -> Canvas:
    c = Canvas(W, H)
    x0, w_ = 9, 26
    if variant == "lit":
        # Domed lid.
        for y in range(15, 23):
            inset = {15: 3, 16: 1}.get(y, 0)
            c.hline(x0 + inset, x0 + w_ - 1 - inset, y, "o")
        c.hline(x0 + 3, x0 + w_ - 4, 15, "h")
        c.hline(x0 + 1, x0 + w_ - 2, 16, "t")
        c.hline(x0, x0 + w_ - 1, 17, "t")
        c.hline(x0, x0 + w_ - 1, 21, "n")
        c.hline(x0, x0 + w_ - 1, 22, "c")
        _chest_body(c, x0, 23, w_, 35)
        _chest_bands(c, x0, w_, 15, 35)
        # Act dressing on the lid: moss, a wet sheen or a velvet runner.
        for x in range(x0 + 7, x0 + 19):
            c.px(x, 15, "4" if x % 3 else "3")
        c.px(x0 + 9, 14, "4")
        c.px(x0 + 15, 14, "5")
        # Lock plate with its keyhole.
        c.stamp(x0 + w_ // 2 - 3, 19, [".kkkkk.", "kGYYGtk", "kGGkGtk", "kGGkGtk", "kttttnk", ".kkkkk."])
        # Spilled coin.
        for cx, cy in ((2, 32), (5, 33), (37, 32), (40, 33), (36, 29)):
            c.stamp(cx, cy, COIN)
    else:
        # Lid thrown back against the wall, the chest gutted.
        for y in range(9, 17):
            c.hline(x0 + 1, x0 + w_ - 2, y, "n")
        c.hline(x0 + 3, x0 + w_ - 4, 8, "o")
        c.hline(x0 + 2, x0 + w_ - 3, 9, "o")
        c.rect(x0 + 3, 10, w_ - 6, 6, "c")
        _chest_bands(c, x0, w_, 8, 16)
        c.hline(x0, x0 + w_ - 1, 17, "c")
        _chest_body(c, x0, 18, w_, 35)
        c.rect(x0 + 1, 18, w_ - 2, 4, "k")
        c.hline(x0, x0 + w_ - 1, 22, "t")
        c.vline(x0, 18, 22, "o")
        c.vline(x0 + w_ - 1, 18, 22, "n")
        _chest_bands(c, x0, w_, 22, 35)
        c.stamp(38, 33, COIN)
    c.outline()
    return c


# --- Boss lair ------------------------------------------------------------------

EMBLEMS = {
    # Act 1, the Cellar Warden: a great iron key.
    1: [
        "....kkkk....",
        "...kppppk...",
        "..kpbkkppk..",
        "..kpk..kpk..",
        "..kppkkppk..",
        "...kppppk...",
        "....kppk....",
        "....kppk....",
        "....kppkk...",
        "....kpppk...",
        "....kppkk...",
        "....kpppk...",
        "....kkkkk...",
    ],
    # Act 2, the Drowned Choirmaster: a drowned bell over a wave.
    2: [
        ".....kk.....",
        "....kppk....",
        "...kbppak...",
        "..kbpppaak..",
        "..kppppaak..",
        "..kppppaak..",
        ".kbpppppaak.",
        "kkkkkkkkkkkk",
        "....kbbk....",
        ".....kk.....",
        "kk..kkkk..kk",
        "kfkkf55fkkfk",
        ".kffk..kffk.",
    ],
    # Act 3, the Croupier's champion: a cut diamond.
    3: [
        "............",
        "..kkkkkkkk..",
        ".kYGGYGGYGk.",
        "kGGkGGGGkGGk",
        "kkkkkkkkkkkk",
        ".kGGGkkGGGk.",
        "..kGGkkGGk..",
        "...kGkkGk...",
        "....kGGk....",
        ".....kk.....",
        "............",
        "............",
        "............",
    ],
}


def boss(variant: str, act: int) -> Canvas:
    c = Canvas(BOSS_W, BOSS_H)
    sealed = variant == "lit"
    cx = BOSS_W // 2
    dw, dh = 48, 50
    dx = cx - dw // 2
    dy = BOSS_H - dh
    # Massive stone frame.
    _arch_block(c, dx - 6, dy - 8, dw + 12, dh + 8, "U", "V", "T")
    if sealed:
        _arch_fill(c, dx, dy, dw, dh, "n")
        # Two leaves: planks, iron bands, rivets.
        for x in range(dx, dx + dw):
            for y in range(dy, dy + dh):
                if c.get(x, y) == "n" and (x - dx) % 6 == 0:
                    c.px(x, y, "c")
        c.vline(cx - 1, dy + 6, BOSS_H - 1, "k")
        c.vline(cx, dy + 6, BOSS_H - 1, "c")
        for x in range(dx, dx + dw):
            for y in range(dy, dy + 16):
                if c.get(x, y) == "n" and c.get(x, y - 1) in ("V", "U", "T"):
                    c.px(x, y, "o")
        for by in (dy + 14, dy + 38):
            for x in range(dx, dx + dw):
                if c.get(x, by) not in (".",):
                    c.px(x, by, "p")
                    c.px(x, by + 1, "a")
                    c.px(x, by + 2, "d")
            for sx in range(dx + 3, dx + dw, 6):
                c.px(sx, by + 1, "b")
        # Chains across the doors, crossing at a great padlock.
        for i in range(-21, 22):
            y1 = dy + 26 + i // 2
            for (xx, yy) in ((cx + i, y1), (cx + i, dy + 26 - i // 2)):
                if (i % 3) != 0:
                    c.px(xx, yy, "p" if i % 3 == 1 else "a")
                else:
                    c.px(xx, yy, "k")
        c.stamp(cx - 6, dy + 21, [
            "...kkkkkk...",
            "..kpk..kpk..",
            "..kpk..kpk..",
            "kkkkkkkkkkkk",
            "kGYYGGGGGGtk",
            "kGGGGkkGGGtk",
            "kGGGGkkGGGtk",
            "kGGGGGkGGGtk",
            "ktttttttttnk",
            ".kkkkkkkkkk.",
        ])
    else:
        _arch_fill(c, dx, dy, dw, dh, "k")
        _arch_fill(c, dx + 8, dy + 10, dw - 16, dh - 10, "x")
        c.rect(dx, dy + 10, 6, dh - 10, "n")
        c.rect(dx + dw - 6, dy + 10, 6, dh - 10, "n")
        for y in range(dy + 10, BOSS_H):
            c.px(dx + 5, y, "c")
            c.px(dx + dw - 6, y, "c")
        # Broken chain on the floor.
        for i in range(0, 20):
            c.px(cx - 12 + i, BOSS_H - 2 + (i % 2), "p" if i % 3 else "k")
    # Act emblem in the keystone, on a shield of the accent ramp.
    ex = cx - 8
    ey = dy - 25
    c.rect(ex, ey, 16, 17, "3")
    c.hline(ex, ex + 15, ey, "4")
    c.vline(ex, ey, ey + 16, "4")
    c.hline(ex + 1, ex + 14, ey + 16, "2")
    c.rect(ex + 2, ey + 17, 12, 1, "3")
    c.rect(ex + 5, ey + 18, 6, 1, "3")
    c.stamp(ex + 2, ey + 2, EMBLEMS.get(act, EMBLEMS[1]))
    # Horns of the lair either side of the emblem.
    c.stamp(ex - 9, ey, ["k........", "bk.......", "pbk......", ".pbkk....", "..ppbbkk.", "....ppbbk"])
    c.stamp(ex + 16, ey, ["........k", ".......kb", "......kbp", "....kkbp.", ".kkbbpp..", "kbbpp...."])
    # Braziers either side.
    for bx in (cx - 46, cx + 42):
        c.stamp(bx - 1, BOSS_H - 22, [
            "kkkkkkkk",
            "kpppppak",
            ".kaaaak.",
            "..kddk..",
            "...kk...",
        ])
        c.rect(bx + 2, BOSS_H - 17, 2, 16, "a")
        c.vline(bx + 2, BOSS_H - 17, BOSS_H - 2, "p")
        c.rect(bx - 1, BOSS_H - 2, 8, 2, "a")
        c.hline(bx - 1, bx + 6, BOSS_H - 2, "p")
        if sealed:
            for x in range(bx, bx + 6):
                c.px(x, BOSS_H - 22, "F" if x % 2 else "R")
    # Skulls and bones before the door.
    for sx, sy in ((cx - 36, BOSS_H - 5), (cx + 30, BOSS_H - 5), (cx - 30, BOSS_H - 5)):
        c.stamp(sx, sy, SMALL_SKULL)
    c.stamp(cx + 20, BOSS_H - 5, BONE_H)
    c.stamp(cx - 60, BOSS_H - 5, BONE_H)
    # Banners on the outer wall in the act colours.
    for bx in (cx - 62, cx + 55):
        c.rect(bx, 6, 8, 34, "3")
        c.vline(bx, 6, 39, "4")
        c.vline(bx + 7, 6, 39, "2")
        c.hline(bx - 1, bx + 8, 5, "G")
        c.hline(bx - 1, bx + 8, 4, "n")
        for i in range(4):
            c.px(bx + i, 40 + i, "3")
            c.px(bx + 7 - i, 40 + i, "3")
        c.px(bx + 3, 44, ".")
        c.px(bx + 4, 44, ".")
        c.rect(bx + 2, 14, 4, 4, "G")
        c.px(bx + 2, 14, "Y")
    c.outline()
    return c


# --- Final Hand -------------------------------------------------------------------

def final(variant: str) -> Canvas:
    c = Canvas(FINAL_W, FINAL_H)
    cx, cy, r = FINAL_W / 2 - 0.5, FINAL_H / 2 - 2, 27
    c.disc(cx, cy, r, "T")
    c.disc(cx, cy, r - 1, "U")
    # Top light on the ring.
    for y in range(FINAL_H):
        for x in range(FINAL_W):
            if c.get(x, y) == "U" and c.get(x, y - 1) == "T" and y < cy:
                c.px(x, y, "V")
    sealed = variant == "lit"
    if sealed:
        c.disc(cx, cy, r - 5, "k")
        c.disc(cx, cy, r - 6, "2")
        c.disc(cx, cy, r - 7, "3")
        c.disc(cx, cy, r - 13, "2")
        c.disc(cx, cy, r - 14, "3")
        # Gold bolts around the door.
        import math
        for i in range(12):
            a = i * math.tau / 12
            bx = int(round(cx + math.cos(a) * (r - 3)))
            by = int(round(cy + math.sin(a) * (r - 3)))
            c.px(bx, by, "G")
            c.px(bx, by - 1, "Y")
        # Three bone dice set in the door.
        die = ["kkkkk", "kbbpk", "kbkpk", "kppak", "kkkkk"]
        for ox, oy in ((-11, 3), (5, 3), (-3, -10)):
            c.stamp(int(cx) + ox, int(cy) + oy, die)
        # The handle wheel.
        c.disc(cx, cy, 3, "G")
        c.px(int(cx), int(cy), "t")
        c.px(int(cx) - 1, int(cy) - 2, "Y")
    else:
        c.disc(cx, cy, r - 5, "k")
        c.disc(cx + 3, cy, r - 9, "x")
    c.rect(0, FINAL_H - 3, FINAL_W, 3, "U")
    c.hline(0, FINAL_W - 1, FINAL_H - 3, "V")
    c.outline()
    return c


PROPS = {
    "fight": fight,
    "elite": elite,
    "event": event,
    "merchant": merchant,
    "hearth": hearth,
    "treasure": treasure,
}
