"""Chamber props of the cellar cutaway, hand placed pixel by pixel.

Each function returns a Canvas whose bottom row stands on the chamber floor
(bottom-centre anchor). Variants: "lit" (the encounter waits) and "spent"
(the room is done). Colour codes: see pix.MASTER; S T U V W are the act's
stone ramp, 1 to 6 the act's accent ramp.

Every prop takes the act, and follows that act's shape and colour rules
(art bible 3 and 4.4), not a palette swap: Act 1 squat round-headed doors,
brass and leather, mould; Act 2 tall arches, steel instead of brass, teal
paint and drips, warm pixels only on loot, lanterns and the Hearth; Act 3
pointed heads, diamonds, symmetry, velvet cloth with gold edges.
"""
from __future__ import annotations

import math

from pix import Canvas, ghost_table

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

HELM = [
    "..kkkk..",
    ".kbppppk",
    "kbbpppak",
    "kpppkpak",
    "kaaaaaak",
    ".kkkkkk.",
]

#: Door and arch heads per act (art bible 3): squat round, tall round, pointed.
HEADS = {1: "round", 2: "tall", 3: "point"}

#: Sword fittings per act: guard, guard shadow, grip, grip light, pommel, pommel light.
#: Act 1 brass and leather, Act 2 steel (Act 2's only warm pixels are loot,
#: lanterns and the Hearth), Act 3 gilt and velvet.
FITTINGS = {
    1: ("h", "t", "n", "o", "t", "h"),
    2: ("p", "a", "l", "e", "a", "p"),
    3: ("G", "t", "2", "3", "G", "Y"),
}


def _drip(c: Canvas, x: int, y: int) -> None:
    """A 1 x 2 drip of light teal (Act 2), drawn after the outline so it hangs bare."""
    c.px(x, y, "5")
    c.px(x, y + 1, "5")


def _sword(c: Canvas, tip: tuple[int, int], length: int, act: int) -> None:
    """A sword running down and to the right from its point at [tip].

    The blade is a 3 px diagonal band (Bone top edge, Pewter body, Ash
    underside), then a 2 px guard across it, the grip and the pommel in the
    act's fittings. Mirror the canvas for the other hand.
    """
    guard, guard_lo, grip, grip_hi, pommel, pommel_hi = FITTINGS[act]
    tx, ty = tip
    for i in range(length):
        x, y = tx + i, ty + i
        c.px(x, y, "p")
        c.px(x + 1, y, "b")
        if i > 0:
            c.px(x, y + 1, "a")
    gx, gy = tx + length, ty + length
    for k in range(-3, 4):
        c.px(gx + k, gy - k, guard)
        c.px(gx + k + 1, gy - k, guard_lo)
    for j in range(1, 4):
        c.px(gx + j, gy + j, grip)
        c.px(gx + j + 1, gy + j, grip_hi)
    c.rect(gx + 4, gy + 4, 2, 2, pommel)
    c.px(gx + 4, gy + 4, pommel_hi)


def _heater_mask(x0: int, y0: int, w: int, h: int) -> set[tuple[int, int]]:
    """A heater shield: flat top, straight sides, curving to a point."""
    out = set()
    cx = x0 + (w - 1) / 2.0
    straight = int(h * 0.45)
    for j in range(h):
        if j < straight:
            hw = w / 2.0
        else:
            t = (j - straight + 0.5) / (h - straight)
            hw = (w / 2.0) * math.sqrt(max(0.0, 1.0 - t * t))
        for i in range(w):
            if abs(x0 + i - cx) < hw:
                out.add((x0 + i, y0 + j))
    return out


def _diamond_mask(cx: float, cy: float, rx: float, ry: float) -> set[tuple[int, int]]:
    out = set()
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            if abs(x - cx) / rx + abs(y - cy) / ry <= 1.0:
                out.add((x, y))
    return out


def _shield(c: Canvas, act: int, cx: float, top: int, cracked: bool = False) -> None:
    """The shield the blades hang on: a heater in Acts 1 and 2 (oak planks,
    then teal paint), a diamond in Act 3 (velvet with gold points)."""
    if act == 3:
        m = _diamond_mask(cx, top + 8, 7.5, 8.5)
    else:
        m = _heater_mask(int(cx - 6.5), top, 14, 16)
    ys = [y for _, y in m]
    y0, y1 = min(ys), max(ys)
    body, seam, lit, low = {1: ("o", "n", "t", "n"), 2: ("3", "2", "4", "2"), 3: ("3", "2", "4", "2")}[act]
    for x, y in m:
        c.px(x, y, body)
        if act != 3 and (x - int(cx)) % 4 == 2:
            c.px(x, y, seam)
        if act == 3:
            # Faceted: the upper left lit, the lower right in shadow.
            if x <= cx and y <= top + 8:
                c.px(x, y, lit)
            elif x > cx and y > top + 8:
                c.px(x, y, low)
        elif y <= y0 + 1:
            c.px(x, y, lit)
        elif y >= y1 - 2:
            c.px(x, y, low)
    # Iron rim: Pewter where the light falls, Ash elsewhere.
    for x, y in m:
        edge = any((x + dx, y + dy) not in m for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if edge:
            c.px(x, y, "p" if y < top + 6 else "a")
    if act == 3:
        for x, y in ((int(cx), y0), (int(cx), y1)):
            c.px(x, y, "G")
        c.px(min(x for x, _ in m), top + 8, "G")
        c.px(max(x for x, _ in m), top + 8, "G")
    if cracked:
        for i in range(6):
            c.px(int(cx) - 2 + i // 2, y0 + 3 + i, "c")


def _crossed_swords(top: int, act: int) -> Canvas:
    a = Canvas(W, H)
    _sword(a, (6, top), 23, act)
    b = a.flipped()
    b.blit(a, 0, 0)
    return b


# --- Fight --------------------------------------------------------------------

def fight(variant: str, act: int = 1) -> Canvas:
    c = Canvas(W, H)
    if variant == "lit":
        # Crossed swords hung over a shield on the back wall, a scuffed floor.
        _shield(c, act, 21.5, 7)
        c.blit(_crossed_swords(1, act), 0, 0)
        # A dented helm, scattered bones and a blood trail.
        c.stamp(33, 29, HELM)
        c.stamp(2, 31, BONE_H)
        c.stamp(11, 33, ["kkk", "kbk"])
        for x, y in ((17, 34), (18, 34), (18, 33), (23, 35), (24, 35), (27, 34), (28, 34)):
            c.px(x, y, "r")
        c.px(17, 33, "R")
        c.outline()
        if act == 2:
            _drip(c, 21, 24)
    else:
        # Spent: the shield leans cracked against the wall, one blade lies
        # on the floor (the other went with the victor), the helm rolled off.
        _shield(c, act, 33.5, 19, cracked=True)
        _floor_sword(c, 11, 33, 1, act)
        c.stamp(1, 30, HELM)
        c.outline()
        # On the wall: the bare pegs, each with its shadow, and the paler
        # scars where the blades hung (no outline: they are marks on the wall).
        for x in (9, 32):
            c.hline(x, x + 2, 9, "a")
            c.hline(x, x + 2, 10, "u")
        for i in range(12):
            c.px(8 + i, 3 + i, "d")
            c.px(35 - i, 3 + i, "d")
    return c


def _floor_sword(c: Canvas, x: int, y: int, d: int, act: int) -> None:
    """A sword lying on the floor, pommel at [x], pointing in direction [d]."""
    guard, guard_lo, grip, grip_hi, pommel, pommel_hi = FITTINGS[act]
    c.rect(min(x, x + d), y, 2, 2, pommel)
    c.px(x, y, pommel_hi)
    c.px(x + 2 * d, y, grip)
    c.px(x + 3 * d, y, grip_hi)
    c.px(x + 2 * d, y + 1, grip)
    c.px(x + 3 * d, y + 1, grip)
    c.vline(x + 4 * d, y - 2, y + 3, guard_lo)
    c.px(x + 4 * d, y - 2, guard)
    c.px(x + 4 * d, y - 1, guard)
    for i in range(5, 21):
        c.px(x + i * d, y, "b")
        c.px(x + i * d, y + 1, "p")
    c.px(x + 21 * d, y + 1, "p")


# --- Elite --------------------------------------------------------------------

#: Elite doorway per act: stone frame (x, y, w, h); the gold rim and the
#: leaf sit 3 and 4 px inside it.
ELITE_FRAME = {1: (7, 2, 30, 34), 2: (9, 0, 26, 36), 3: (7, 0, 30, 36)}


def elite(variant: str, act: int = 1) -> Canvas:
    c = Canvas(W, H)
    head = HEADS[act]
    fx0, fy0, fw, fh = ELITE_FRAME[act]
    dx0, dy0, dw, dh = fx0 + 4, fy0 + 4, fw - 8, fh - 4
    mid = dx0 + dw // 2
    # Stone frame (in the act's stone).
    _arch_block(c, fx0, fy0, fw, fh, "U", "V", "T", head)
    # Gold elite rim inside the frame (art bible 4.3).
    _arch_ring(c, fx0 + 3, fy0 + 3, fw - 6, fh - 3, "G", head)
    if variant == "lit":
        # Door leaf: oak planks with iron bands and studs.
        _arch_fill(c, dx0, dy0, dw, dh, "o", head)
        for x in range(dx0 + 4, dx0 + dw, 4):
            for y in range(dy0, H):
                if c.get(x, y) == "o":
                    c.px(x, y, "n")
        for x in range(dx0, dx0 + dw):
            for y in range(dy0, dy0 + 6):
                if c.get(x, y) == "o" and c.get(x, y - 1) in ("G", "."):
                    c.px(x, y, "t")
        for by in (dy0 + 6, dy0 + 21):
            for x in range(dx0, dx0 + dw):
                if c.get(x, by) not in (".", "G"):
                    c.px(x, by, "p")
                    c.px(x, by + 1, "a")
                    c.px(x, by + 2, "c")
            for sx in range(dx0 + 1, dx0 + dw, 4):
                if c.get(sx, by) == "p":
                    c.px(sx, by, "G" if act == 3 else "b")
        # Horned skull nailed to the door.
        sx, sy = mid - 5, dy0 + 9
        c.stamp(sx, sy, SKULL)
        c.stamp(sx - 6, sy - 2, ["k....", "pk...", "bpk..", ".bpkk", "..bbp"])
        c.stamp(sx + 11, sy - 2, ["....k", "...kp", "..kpb", "kkpb.", "pbb.."])
        if act == 3:
            # Symmetry: a gold diamond keystone, twin diamond studs, no pull.
            c.stamp(mid - 2, fy0 + 3, [".GG.", "GYGG", ".GG."])
            for x in (dx0 + 2, dx0 + dw - 5):
                c.stamp(x, dy0 + 15, [".G.", "GYG", ".G."])
        else:
            # Ring pull.
            c.stamp(dx0 + dw - 6, dy0 + 15, [".kkk.", "kp.pk", "kp.pk", ".kpk."])
            c.vline(dx0 + dw - 4, dy0 + 24, dy0 + 28, "c")
        if act != 3:
            # Mould (Act 1) or weed (Act 2) at the foot of the frame.
            for x, y in ((fx0 + 1, 34), (fx0 + 2, 34), (fx0 + 1, 33), (fx0 + fw - 3, 34), (fx0 + fw - 2, 34), (fx0 + fw - 2, 33), (fx0 + fw - 1, 34)):
                c.px(x, y, "3")
            c.px(fx0 + 2, 33, "4")
            c.px(fx0 + fw - 2, 32, "4")
    else:
        # Spent: the door is smashed in. Dark beyond, a broken leaf, the skull down.
        _arch_fill(c, dx0, dy0, dw, dh, "k", head)
        _arch_fill(c, dx0 + 2, dy0 + 3, dw - 4, dh - 3, "x", head)
        c.rect(dx0, dy0 + 6, 4, dh - 6, "o")
        c.vline(dx0 + 3, dy0 + 6, H - 1, "n")
        c.hline(dx0, dx0 + 3, dy0 + 6, "p")
        c.hline(dx0, dx0 + 3, dy0 + 21, "p")
        # Splinters on the threshold.
        c.stamp(mid - 4, 32, ["..t...", ".ton..", "onn.tn", "nn.onn"])
        c.stamp(mid + 5, 30, SMALL_SKULL)
        c.px(mid + 7, 31, "k")
    c.outline()
    if act == 2:
        for x in (fx0 + 2, fx0 + fw - 3):
            _drip(c, x, fy0 + 15)
    return c


#: Arch heads: (vertical squash, arc radius in half-widths). A radius of 1
#: is a round head; more than 1 two arcs that meet in a point (a gothic
#: head, Act 3's triangle). The squash flattens the head (Act 1 squat).
HEAD_SHAPES = {
    "round": (0.75, 1.0),
    "tall": (1.05, 1.0),
    "point": (1.0, 1.45),
    "point_low": (0.8, 1.3),
}


def _arch_mask(x: int, y: int, w: int, h: int, head: str = "round") -> set[tuple[int, int]]:
    """Pixels of an arch-headed opening ([head] from HEAD_SHAPES), flat foot."""
    out = set()
    r = w / 2.0
    cx = x + r - 0.5
    squash, big = HEAD_SHAPES[head]
    rad = r * big
    rise = math.sqrt(max(0.0, rad * rad - (rad - r) ** 2))
    hh = rise * squash
    top = y + int(hh)
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            if yy >= top:
                out.add((xx, yy))
                continue
            above = (top - yy) / squash
            hw = math.sqrt(max(0.0, rad * rad - above * above)) - (rad - r)
            if abs(xx - cx) <= hw:
                out.add((xx, yy))
    return out


def _arch_fill(c: Canvas, x: int, y: int, w: int, h: int, col: str, head: str = "round") -> None:
    for xx, yy in _arch_mask(x, y, w, h, head):
        c.px(xx, yy, col)


def _arch_ring(c: Canvas, x: int, y: int, w: int, h: int, col: str, head: str = "round") -> None:
    m = _arch_mask(x, y, w, h, head)
    for xx, yy in m:
        for dx, dy in ((1, 0), (-1, 0), (0, -1)):
            if (xx + dx, yy + dy) not in m:
                c.px(xx, yy, col)
                break


def _arch_block(c: Canvas, x: int, y: int, w: int, h: int, mid: str, hi: str, lo: str, head: str = "round") -> None:
    """A stone doorframe: voussoirs around the head, quoins down the sides."""
    m = _arch_mask(x, y, w, h, head)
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
    if not head.startswith("point"):
        # Keystone.
        kx = x + w // 2 - 2
        c.rect(kx, y - 1, 4, 4, hi)
        c.hline(kx, kx + 3, y + 3, lo)


# --- Event --------------------------------------------------------------------

def event(variant: str, act: int = 1) -> Canvas:
    """The glowing glass case. "ghost" keeps the case's cap, cage and glass
    with the "?" inside the glass (codes chosen so the ghost map gives Dusk
    bars, Umbra glass and an Ash glyph), so out of reach never reads as the
    unlit "?" mark or a gravestone."""
    c = Canvas(W, H)
    ghost = variant == "ghost"
    lit = variant == "lit" or ghost
    # Stone plinth (Act 2: a wider slab, so the water can drip off it).
    c.rect(14, 31, 15, 5, "U")
    if act == 2:
        c.hline(12, 30, 31, "V")
        c.hline(12, 30, 32, "T")
    else:
        c.hline(14, 28, 31, "V")
    c.hline(15, 27, 35, "T")
    c.vline(21, 33, 35, "T")
    # Hanger: an iron ring (Acts 1 and 2) or a cut gold diamond finial (Act 3).
    if act == 3:
        c.stamp(20, 1, [".GG.", "GYGG", "GGGt", ".Gt."])
    else:
        c.stamp(19, 2, [".kkk.", "kp.pk", "kp.pk", ".kpk."])
    # Iron lantern: cap, cage, panes.
    c.rect(16, 6, 12, 2, "a")
    c.hline(17, 26, 5, "p")
    c.rect(15, 8, 14, 1, "a")
    pane = "A" if lit else "x"
    pane2 = "Q" if lit else "u"
    if ghost:
        # Soot glass behind Dusk bars once mapped, with an Ash cap lip.
        pane, pane2 = "u", "x"
        c.hline(17, 26, 5, "b")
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
    if lit:
        # Cover the centre bars where the glyph sits.
        for y in range(11, 19):
            for x in (21, 22):
                if c.get(x, y) == "a":
                    c.px(x, y, pane)
        c.stamp(19, 11, q)
    if ghost:
        pass
    elif lit:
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
    c.stamp(33 if lit else 4, 29, die)
    c.outline()
    if act == 2:
        for x in (12, 30):
            _drip(c, x, 34)
    return c.mapped(ghost_table(act)) if ghost else c


# --- Merchant ------------------------------------------------------------------

#: Awning stripes per act: dark stripe, its lit top, its shadow, light
#: stripe, its shadow. Act 1 Wine and Straw (Blood only on the lit top),
#: Act 2 teal (the stall's warm note is its lantern), Act 3 velvet.
AWNING = {
    1: ("v", "r", "c", "s", "h"),
    2: ("3", "4", "2", "5", "4"),
    3: ("3", "4", "2", "5", "4"),
}


def merchant(variant: str, act: int = 1) -> Canvas:
    c = Canvas(W, H)
    open_ = variant == "lit"
    dark, dark_top, dark_lo, light, light_lo = AWNING[act]
    # Posts.
    for x in (5, 37):
        c.rect(x, 7, 2, 29, "o")
        c.vline(x, 7, 35, "t")
    if open_:
        # Striped awning, scalloped edge.
        for x in range(2, 42):
            d = (x // 4) % 2 == 0
            for y in range(3, 9):
                c.px(x, y, dark if d else light)
            c.px(x, 2, dark_top if d else light)
            c.px(x, 8, dark_lo if d else light_lo)
            if x % 4 in (1, 2):
                c.px(x, 9, dark if d else light_lo)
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
        # Lantern under the awning (the stall's warm light).
        c.stamp(31, 10, ["..k..", ".kak.", "kGYGk", "kYsYk", "kGYGk", ".kak."])
        # Counter top and front.
        c.rect(3, 20, 38, 3, "t")
        c.hline(3, 40, 20, "h")
        c.hline(3, 40, 22, "o")
        c.rect(4, 23, 36, 13, "o")
        for x in (8, 15, 22, 29, 36):
            c.vline(x, 23, 35, "n")
        c.hline(4, 39, 23, "n")
        if act == 3:
            # A velvet cloth over the counter with a gold edge and diamond points.
            c.rect(3, 20, 38, 5, "3")
            c.hline(3, 40, 20, "4")
            c.hline(3, 40, 24, "2")
            c.hline(3, 40, 25, "G")
            for x in range(5, 40, 5):
                c.px(x, 26, "G")
            c.hline(4, 39, 27, "n")
        # Wares: bottles, a coin stack, a pouch, a scroll.
        c.stamp(6, 13, [".k.", "kmk", "kMk", "kMk", "kMk", "kmk", "kkk"])
        c.stamp(9, 15, [".k.", "kFk", "krk", "krk", "kkk"])
        c.stamp(27, 15, [".kkkk", "kGYGk", "kGtGk", "kYGGk", "kGtGk"])
        c.stamp(33, 16, [".kk..", "ktok.", "kthok", "kotok", ".kkk."])
    else:
        # Spent: awning rolled, shutters down, the keeper gone.
        for x in range(3, 41):
            d = (x // 4) % 2 == 0
            c.px(x, 4, dark if d else light)
            c.px(x, 5, dark_lo if d else light_lo)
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
    if act == 2:
        # Water beading off the counter top (lit) or the shutter rail (spent).
        for x in ((7, 19, 33) if open_ else (9, 26, 35)):
            _drip(c, x, 23 if open_ else 12)
    return c


# --- Hearth --------------------------------------------------------------------

#: Where the hearth's animated flame stands (x of its centre, y of its foot) on the prop canvas.
HEARTH_FIRE = (20, 32)


def hearth(variant: str, act: int = 1) -> Canvas:
    """The campfire ring. "ghost" adds a still grey flame over the logs (the
    lit flame is animated at runtime, so a mapped lit prop is a low lump)."""
    c = Canvas(W, H)
    ghost = variant == "ghost"
    burning = variant == "lit" or ghost
    # Ring of fire stones in the act's stone.
    for x, y, w_ in ((8, 32, 4), (12, 33, 4), (24, 33, 4), (28, 32, 4), (16, 34, 8)):
        c.rect(x, y, w_, 36 - y, "V")
        c.hline(x, x + w_ - 1, y, "W")
        c.px(x + w_ - 1, 35, "U")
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
        # Glowing coals under the flame (the flame itself is animated at
        # runtime). No Ember red here: the Hearth is the one safe chamber.
        for x, y in ((17, 30), (18, 31), (19, 31), (20, 31), (21, 31), (22, 30), (19, 30), (21, 30), (22, 31)):
            c.px(x, y, "F")
        c.px(20, 30, "Y")
        c.px(18, 30, "G")
        # Bedroll laid out, a rolled blanket for a pillow.
        c.rect(31, 31, 13, 4, "3")
        c.hline(31, 43, 31, "4")
        c.hline(31, 43, 34, "2")
        c.vline(36, 31, 34, "s")
        c.vline(37, 31, 34, "h")
        c.stamp(39, 27, [".kkk.", "kbbpk", "kbppk", ".kkk."])
        if ghost:
            # A cold flame shape, Dusk with an Ash core once mapped.
            c.stamp(17, 19, [
                "...a..",
                "..aa..",
                "..aba.",
                ".aaba.",
                ".abbba",
                "aabbba",
                "abbbba",
                ".abba.",
                "..aa..",
            ])
    else:
        # Burnt out: charred logs, one last ember and a curl of smoke.
        for x, y in ((15, 29), (20, 28), (25, 29), (18, 30), (22, 30)):
            c.px(x, y, "c")
        for x, y in ((18, 31), (19, 31), (20, 31), (21, 31)):
            c.px(x, y, "u")
        c.px(20, 31, "F")
        for x, y in ((20, 25), (21, 24), (21, 23), (20, 22), (19, 21), (19, 20), (20, 19), (21, 18)):
            c.px(x, y, "a")
        c.px(19, 22, "d")
        # Bedroll rolled and tied.
        c.stamp(33, 30, ["kkkkkkkkkk", "k33433433k", "k2s22s222k", ".kkkkkkkk."])
    c.outline()
    return c.mapped(ghost_table(act)) if ghost else c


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


def treasure(variant: str, act: int = 1) -> Canvas:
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
        if act == 1:
            # Mould creeping over the lid.
            for x in range(x0 + 7, x0 + 19):
                c.px(x, 15, "4" if x % 3 else "3")
            c.px(x0 + 9, 14, "4")
            c.px(x0 + 10, 14, "3")
        elif act == 2:
            # A wet sheen along the lid.
            for x in range(x0 + 6, x0 + 20):
                c.px(x, 16, "5" if x % 4 else "4")
        else:
            # A velvet runner over the lid, gold-edged.
            for y in range(15, 22):
                for x in range(x0 + 9, x0 + 17):
                    if c.get(x, y) != ".":
                        c.px(x, y, "3")
            c.vline(x0 + 9, 15, 21, "G")
            c.vline(x0 + 16, 15, 21, "G")
            c.hline(x0 + 10, x0 + 15, 15, "4")
        if act == 3:
            # A diamond lock plate.
            c.stamp(x0 + w_ // 2 - 4, 18, ["...kk...", "..kGGk..", ".kGYGtk.", "kGGkkGtk", ".kGkkGk.", "..kGtk..", "...kk..."])
        else:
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
    if act == 2:
        # Water running off the lid.
        for x in ((x0 + 2, x0 + 11, x0 + 22) if variant == "lit" else (x0 + 2, x0 + 22)):
            _drip(c, x, 23 if variant == "lit" else 17)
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
        ".....kk.....",
        "............",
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


def boss(variant: str, act: int = 1, card: bool = False) -> Canvas:
    """The boss lair: a great sealed door under the act's crest, braziers and
    banners. [param card] draws the side card's version: a shorter door, so
    the crest and its horns fit the card's frame, and no bones on the floor."""
    h = 64 if card else BOSS_H
    c = Canvas(BOSS_W, h)
    sealed = variant == "lit"
    head = {1: "round", 2: "tall", 3: "point_low"}[act]
    cx = BOSS_W // 2
    dw, dh = 48, (38 if card else 50)
    dx = cx - dw // 2
    dy = h - dh
    # Massive stone frame.
    _arch_block(c, dx - 6, dy - 8, dw + 12, dh + 8, "U", "V", "T", head)
    if sealed:
        _arch_fill(c, dx, dy, dw, dh, "n", head)
        # Two leaves: planks, iron bands, rivets.
        for x in range(dx, dx + dw):
            for y in range(dy, h):
                if c.get(x, y) == "n" and (x - dx) % 6 == 0:
                    c.px(x, y, "c")
        c.vline(cx - 1, dy + 6, h - 1, "k")
        c.vline(cx, dy + 6, h - 1, "c")
        for x in range(dx, dx + dw):
            for y in range(dy, dy + 16):
                if c.get(x, y) == "n" and c.get(x, y - 1) in ("V", "U", "T"):
                    c.px(x, y, "o")
        for by in (dy + 14, dy + dh - 12):
            for x in range(dx, dx + dw):
                if c.get(x, by) not in (".", "V", "U", "T"):
                    c.px(x, by, "p")
                    c.px(x, by + 1, "a")
                    c.px(x, by + 2, "d")
            for sx in range(dx + 3, dx + dw, 6):
                if c.get(sx, by + 1) == "a":
                    c.px(sx, by + 1, "b")
        # A barred spy-slot: two ember eyes watch from the dark (run-map.md).
        gy = dy + 8 if act != 3 else dy + 10
        c.stamp(cx - 5, gy, ["kkkkkkkkkk", "kxRFxxRFxk", "kkkkkkkkkk"])
        # Chains across the doors, crossing at a great padlock.
        my = dy + dh // 2 + 1
        for i in range(-21, 22):
            y1 = my + i // 2
            for (xx, yy) in ((cx + i, y1), (cx + i, my - i // 2)):
                if (i % 3) != 0:
                    c.px(xx, yy, "p" if i % 3 == 1 else "a")
                else:
                    c.px(xx, yy, "k")
        c.stamp(cx - 6, my - 5, [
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
        _arch_fill(c, dx, dy, dw, dh, "k", head)
        _arch_fill(c, dx + 8, dy + 10, dw - 16, dh - 10, "x", head)
        c.rect(dx, dy + 10, 6, dh - 10, "n")
        c.rect(dx + dw - 6, dy + 10, 6, dh - 10, "n")
        for y in range(dy + 10, h):
            c.px(dx + 5, y, "c")
            c.px(dx + dw - 6, y, "c")
        # Broken chain on the floor.
        for i in range(0, 20):
            c.px(cx - 12 + i, h - 2 + (i % 2), "p" if i % 3 else "k")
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
    # Braziers either side: wide iron bowls on posts.
    for bx in (cx - 46, cx + 42):
        c.stamp(bx - 2, h - 22, [
            "kkkkkkkkkk",
            "kppppppppk",
            "kaaaaaaaak",
            ".kaaaaaak.",
            "..kddddk..",
            "...kddk...",
        ])
        c.rect(bx + 2, h - 16, 2, 15, "a")
        c.vline(bx + 2, h - 16, h - 2, "p")
        c.rect(bx - 1, h - 2, 8, 2, "a")
        c.hline(bx - 1, bx + 6, h - 2, "p")
        if sealed:
            for x in range(bx - 1, bx + 7):
                c.px(x, h - 22, "F" if x % 2 else "R")
    if not card:
        # Skulls and bones before the door.
        for sx, sy in ((cx - 36, h - 5), (cx + 30, h - 5), (cx - 30, h - 5)):
            c.stamp(sx, sy, SMALL_SKULL)
        c.stamp(cx + 20, h - 5, BONE_H)
        c.stamp(cx - 60, h - 5, BONE_H)
    # Banners on the outer wall in the act colours.
    b0, bl = (6, 34) if not card else (16, 26)
    for bx in (cx - 62, cx + 55):
        c.rect(bx, b0, 8, bl, "3")
        c.vline(bx, b0, b0 + bl - 1, "4")
        c.vline(bx + 7, b0, b0 + bl - 1, "2")
        c.hline(bx - 1, bx + 8, b0 - 1, "G")
        c.hline(bx - 1, bx + 8, b0 - 2, "n")
        for i in range(4):
            c.px(bx + i, b0 + bl + i, "3")
            c.px(bx + 7 - i, b0 + bl + i, "3")
        c.px(bx + 3, b0 + bl + 4, ".")
        c.px(bx + 4, b0 + bl + 4, ".")
        if act == 3:
            c.stamp(bx + 2, b0 + 7, [".GG.", "GYGG", ".GG."])
        else:
            c.rect(bx + 2, b0 + 8, 4, 4, "G")
            c.px(bx + 2, b0 + 8, "Y")
    c.outline()
    return c


# --- Final Hand -------------------------------------------------------------------

#: One die of the Final Hand's seal (7 x 7): Bone face, Pewter shadow side,
#: Ink outline and a five, so three of them read as three of a kind.
DIE_FIVE = [
    "kkkkkkk",
    "kbbbbpk",
    "kbkbkpk",
    "kbbkbpk",
    "kbkbkpk",
    "kpppppk",
    "kkkkkkk",
]


def final(variant: str) -> Canvas:
    """The Croupier's vault: a round door sealed by three dice (run-map.md),
    an iron ring lit from above, velvet door lit in three bands, four gold
    diamond studs (Act 3 shape language)."""
    c = Canvas(FINAL_W, FINAL_H)
    cx, cy, r = FINAL_W / 2 - 0.5, FINAL_H / 2 - 2, 27
    # Iron ring, top lit (Pewter), Ash sides, Umbra underside.
    for y in range(FINAL_H):
        for x in range(FINAL_W):
            d = math.hypot(x - cx, y - cy)
            if d <= r:
                rel = (y - cy) / r
                c.px(x, y, "p" if rel < -0.45 else ("u" if rel > 0.5 else "a"))
    c.disc(cx, cy, r - 4, "k")
    sealed = variant == "lit"
    if sealed:
        # The door: a Velvet dome lit from the top (art bible 4.6.1): a lit
        # crescent inside the ring from ten to two o'clock, a shadow crescent
        # from four to eight, the body between.
        for y in range(FINAL_H):
            for x in range(FINAL_W):
                d = math.hypot(x - cx, y - cy)
                if d > r - 5:
                    continue
                ang = math.degrees(math.atan2(x - cx, cy - y)) % 360.0  # 0 at twelve, clockwise
                edge = d > r - 8
                if edge and (ang >= 300.0 or ang <= 60.0):
                    c.px(x, y, "4")
                elif edge and 120.0 <= ang <= 240.0:
                    c.px(x, y, "2")
                elif d > r - 10 and (ang >= 315.0 or ang <= 45.0):
                    c.px(x, y, "4")
                else:
                    c.px(x, y, "3")
        # A recessed inner ring: a dark cut with its lit lower lip.
        for y in range(FINAL_H):
            for x in range(FINAL_W):
                d = math.hypot(x - cx, y - cy)
                if r - 13.5 < d <= r - 12.5:
                    c.px(x, y, "1" if y < cy else "4")
        # The seam between the two halves.
        c.vline(int(cx), int(cy - r + 6), int(cy + r - 6), "1")
        c.vline(int(cx) + 1, int(cy - r + 6), int(cy + r - 6), "2")
        # Three bone dice, a triangle across the seam, each with a drop shadow.
        for ox, oy in ((-3, -15), (-12, 2), (6, 2)):
            x0, y0 = int(cx) + ox, int(cy) + oy
            c.hline(x0 + 1, x0 + 7, y0 + 7, "k")
            c.vline(x0 + 7, y0 + 1, y0 + 7, "k")
            c.stamp(x0, y0, DIE_FIVE)
        # The handle wheel under the dice.
        c.stamp(int(cx) - 3, int(cy) + 11, [".kkkkk.", "kGYGGtk", "kGkkkGk", "kGGkGtk", ".kkkkk."])
    else:
        # Spent: the door swung open on darkness, the dice gone.
        c.disc(cx, cy, r - 5, "k")
        c.disc(cx + 3, cy, r - 9, "x")
    # Four gold diamond studs on the ring, at the quarters.
    for dx, dy in ((0, -1), (1, 0), (0, 1), (-1, 0)):
        sx = int(round(cx + dx * (r - 2)))
        sy = int(round(cy + dy * (r - 2)))
        c.stamp(sx - 1, sy - 1, [".G.", "GYG", ".G."])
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

#: Kinds that draw their own "ghost" variant (already mapped to the neutral
#: ramp), because the lit prop mapped to greys loses its silhouette.
GHOST_DRAWN = ("event", "hearth")


def ghost(kind: str, act: int) -> Canvas:
    """The out-of-reach state of [kind]: the lit prop mapped to the neutral
    ramp (pix.ghost_table), or the kind's own "ghost" variant."""
    if kind in GHOST_DRAWN:
        return PROPS[kind]("ghost", act)
    return PROPS[kind]("lit", act).mapped(ghost_table(act))
