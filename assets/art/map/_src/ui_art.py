"""The act sign (carved, lantern-lit oak, like the Hollow Flagon's hanging sign)
and the side card's chamber vignettes (a lit niche showing the chamber).
"""
from __future__ import annotations

import math
import random

import fx
import props
from pix import Canvas


# --- The act sign ------------------------------------------------------------

def _chain(c: Canvas, x: int, y0: int, y1: int) -> None:
    for y in range(y0, y1):
        if (y - y0) % 3 == 0:
            c.px(x, y, "k")
        else:
            c.px(x - 1, y, "k")
            c.px(x, y, "p" if (y - y0) % 3 == 1 else "a")
            c.px(x + 1, y, "k")


def sign(act: int, w: int, h: int, board_w: int, board_h: int) -> Canvas:
    """A hanging oak sign [board_w] x [board_h] on two chains, centred in w x h."""
    c = Canvas(w, h)
    bx = (w - board_w) // 2
    by = h - board_h - 8
    # Iron hanging bar with hooks, and the chains.
    c.rect(bx - 12, 0, board_w + 24, 2, "a")
    c.hline(bx - 12, bx + board_w + 11, 0, "p")
    for x in (bx + 22, bx + board_w - 23):
        _chain(c, x, 2, by)
    # Board with chamfered corners.
    cut = 3
    for y in range(board_h):
        inset = max(0, cut - y, cut - (board_h - 1 - y))
        c.hline(bx + inset, bx + board_w - 1 - inset, by + y, "o")
    # Grain: broken dark streaks.
    rng = random.Random(7 + act)
    for y in range(by + 4, by + board_h - 4, 3):
        x = bx + 4 + rng.randint(0, 6)
        while x < bx + board_w - 8:
            ln = rng.randint(6, 18)
            c.hline(x, min(x + ln, bx + board_w - 6), y, "n")
            x += ln + rng.randint(5, 14)
    # Top light and under shadow (key light from above).
    for y in (by, by + 1):
        for x in range(bx, bx + board_w):
            if c.get(x, y) == "o":
                c.px(x, y, "h" if y == by else "t")
    for y in (by + board_h - 2, by + board_h - 1):
        for x in range(bx, bx + board_w):
            if c.get(x, y) in ("o", "n"):
                c.px(x, y, "n" if y == by + board_h - 2 else "c")
    # Carved border: a groove with a lit lower lip.
    gx0, gy0, gx1, gy1 = bx + 4, by + 4, bx + board_w - 5, by + board_h - 5
    c.hline(gx0 + 1, gx1 - 1, gy0, "c")
    c.hline(gx0 + 1, gx1 - 1, gy1, "c")
    c.vline(gx0, gy0 + 1, gy1 - 1, "c")
    c.vline(gx1, gy0 + 1, gy1 - 1, "c")
    c.hline(gx0 + 1, gx1 - 1, gy0 + 1, "t")
    c.vline(gx0 + 1, gy0 + 2, gy1 - 1, "t")
    # Inner bead: Honey where the light catches it (top), Char beneath
    # (art bible 7 panels). Gold is kept for the studs alone.
    c.hline(gx0 + 3, gx1 - 3, gy0 + 3, "h")
    c.hline(gx0 + 3, gx1 - 3, gy1 - 2, "c")
    # A recessed panel between the roundels for the carved lettering: cut
    # in (Char on its top and left inner edges, Oak on its bottom and right,
    # as the key light from above falls into it) with a little grain kept to
    # its top and bottom rows and its ends, so the lettering band stays calm.
    px0, py0, px1, py1 = sign_text_box(bx, by, board_w, board_h)
    c.rect(px0, py0, px1 - px0 + 1, py1 - py0 + 1, "n")
    c.hline(px0, px1, py0, "c")
    c.vline(px0, py0, py1, "c")
    c.hline(px0 + 1, px1 - 1, py0 + 1, "c")
    c.vline(px0 + 1, py0 + 1, py1 - 1, "c")
    c.hline(px0 + 1, px1, py1, "o")
    c.vline(px1, py0 + 1, py1, "o")
    pw = px1 - px0
    for gx, gy, ln in ((0.06, py0 + 3, 12), (0.74, py0 + 3, 16), (0.12, py1 - 2, 18), (0.80, py1 - 3, 10), (0.04, py1 - 5, 8)):
        x = px0 + 3 + int(gx * pw)
        c.hline(x, min(x + ln, px1 - 3), gy, "c")
    c.vline(px0 - 2, py0, py1, "h")
    c.vline(px1 + 2, py0, py1, "c")
    # Brass studs at the corners (Gold with a Spark pixel, art bible 7).
    for sx, sy in ((bx + 2, by + 2), (bx + board_w - 5, by + 2), (bx + 2, by + board_h - 5), (bx + board_w - 5, by + board_h - 5)):
        c.rect(sx, sy, 3, 3, "G")
        c.px(sx, sy, "Y")
        c.px(sx + 2, sy + 2, "t")
    # Carved roundels at both ends holding the act's emblem.
    emblem = props.EMBLEMS.get(act, props.EMBLEMS[1])
    for rx in (bx + 16, bx + board_w - 17):
        ry = by + board_h // 2
        c.disc(rx - 0.5, ry - 0.5, 9.5, "c")
        c.disc(rx - 0.5, ry - 0.5, 8.5, "3")
        for y in range(ry - 9, ry):
            for x in range(rx - 9, rx + 9):
                if c.get(x, y) == "3" and c.get(x, y - 1) == "c":
                    c.px(x, y, "4")
        c.stamp(rx - 6, ry - 6, emblem)
    # Ribbon tails below each end in the act colours.
    for rx in (bx + 10, bx + board_w - 15):
        for y in range(by + board_h, by + board_h + 7):
            c.hline(rx, rx + 4, y, "3")
            c.px(rx, y, "4")
            c.px(rx + 4, y, "2")
        c.px(rx + 2, by + board_h + 6, ".")
        c.px(rx + 1, by + board_h + 6, ".")
        c.px(rx + 3, by + board_h + 6, ".")
        c.px(rx + 2, by + board_h + 5, ".")
    # Lanterns on the bar ends light the sign.
    for lx in (bx - 11, bx + board_w + 4):
        c.vline(lx + 3, 2, 4, "a")
        c.stamp(lx, 5, fx.LANTERN_LIT)
    c.outline()
    return c


def sign_text_box(bx: int, by: int, board_w: int, board_h: int) -> tuple[int, int, int, int]:
    """Corners (x0, y0, x1, y1) of the recessed lettering panel."""
    return (bx + 28, by + 6, bx + board_w - 29, by + board_h - 7)


# --- Card vignettes ----------------------------------------------------------------

VIG_W, VIG_H = 148, 76
FLOOR_Y = VIG_H - 8  # first floor row


def _arch_inside(x: int, y: int) -> bool:
    x0, x1 = 5, VIG_W - 6
    top = 4
    head = 18
    if not (x0 <= x <= x1) or y < top or y >= FLOOR_Y + 4:
        return False
    if y >= top + head:
        return True
    cx = (x0 + x1) / 2.0
    rx = (x1 - x0) / 2.0
    dy = (top + head - y) / head
    return ((x - cx) / rx) ** 2 + dy * dy <= 1.0


#: The card niche per act (art bible 4.4): rock, its dark specks and lit
#: pebbles, then four wall levels, darkest first. Act 1 cool mauve stone;
#: Act 2 Drowned Teal brick on Slate mortar (not navy); Act 3 Velvet brick
#: on Velvet-dark mortar, capped at V3 in the pool (the gold is the
#: chandelier's, not a magenta spotlight).
ROOM = {
    1: {"rock": "u", "speck": "x", "pebble": "d", "levels": ["x", "u", "d", "a"]},
    2: {"rock": "i", "speck": "1", "pebble": "j", "levels": ["1", "j", "2", "3"]},
    3: {"rock": "1", "speck": "k", "pebble": "2", "levels": ["1", "2", "3", "3"]},
}

#: Each light's pool on the wall is drawn from a source in the picture
#: (art bible 4.6.5: no unmotivated glow). A light is ("pool", x, y, scale)
#: for a flame (bands at 30 and 50 px times scale) or ("shaft", x, top,
#: half width) for the cold fall of light from an Act 2 ceiling grate.
Light = tuple


def _band(x: int, y: int, lights: list) -> int:
    """0 in the bright band of any light, 1 in the outer band, 2 unlit."""
    best = 2
    for kind, lx, ly, r in lights:
        if kind == "pool":
            d = math.hypot((x - lx) * 0.8, (y - ly) * 1.15)
            b = 0 if d < 30 * r else (1 if d < 50 * r else 2)
        else:
            if y < ly:
                continue
            hw = r + (y - ly) * 0.3
            dx = abs(x - lx)
            b = 0 if dx < hw else (1 if dx < hw + 9 else 2)
        best = min(best, b)
    return best


#: An Act 1 wall torch in an iron sconce (5 x 12).
TORCH = [
    "..k..",
    ".kYk.",
    "kYGFk",
    "kGFGk",
    ".kFk.",
    "kcnck",
    "kpopk",
    ".kok.",
    ".kok.",
    "kaaak",
    ".kak.",
    "..k..",
]

#: An Act 2 ceiling grate: cold light through iron bars (13 x 3).
GRATE = [
    "kkkkkkkkkkkkk",
    "k5k5k5k5k5k5k",
    "kkkkkkkkkkkkk",
]

#: The Act 3 chandelier: three candles (Bone) with Spark and Gold flames
#: on a gold arm (11 x 8, Ink outline). No Candle white: Gold, Spark and
#: Candle together are the natural 20's alone (art bible principle 2).
CHANDELIER = [
    ".....k.....",
    ".k...k...k.",
    "kYk.kYk.kYk",
    "kGk.kGk.kGk",
    "kbkkkbkkkbk",
    "kGGGGGGGGGk",
    ".kktGGGtkk.",
    "...kkkkk...",
]


def _lights(kind: str, act: int) -> list:
    """The lights of one card and the sources drawn for them: the act's own
    source (Act 1 wall torch, Act 2 ceiling grate, Act 3 chandelier) unless
    the chamber brings its own (the Event's glowing case, the Merchant's
    lanterns, the Hearth's fire, the lair's braziers)."""
    cx = VIG_W // 2
    own = {
        "event": [("pool", cx, FLOOR_Y - 22, 0.8)],
        "merchant": [("pool", 37, 18, 0.7), ("pool", 111, 18, 0.7)],
        "hearth": [("pool", cx - 2, FLOOR_Y - 10, 0.9)],
        "boss": [("pool", 31, 40, 0.75), ("pool", 119, 40, 0.75)],
    }
    out = list(own.get(kind, []))
    if act == 3 and kind != "boss":
        if kind == "final":
            out += [("pool", cx - 44, 14, 0.8), ("pool", cx + 44, 14, 0.8)]
        else:
            out.append(("pool", cx, 30, 1.0))
    elif kind not in own:
        out.append(("pool", cx, 34, 1.0) if act == 1 else ("shaft", cx, 6, 6))
    return out


def _sources(c: Canvas, kind: str, act: int) -> None:
    """Draws the light sources [method _lights] names for the act."""
    cx = VIG_W // 2
    if act == 3 and kind != "boss":
        for x in ((cx - 44, cx + 44) if kind == "final" else (cx,)):
            c.vline(x, 4, 5, "k")
            c.stamp(x - 5, 5, CHANDELIER)
    elif kind in ("fight", "elite", "treasure"):
        if act == 1:
            c.stamp(cx - 2, 12, TORCH)
        else:
            c.stamp(cx - 6, 4, GRATE)


def _vignette_room(seed: int, lights: list, act: int) -> Canvas:
    c = Canvas(VIG_W, VIG_H)
    rng = random.Random(seed)
    pal = ROOM[act]
    l0, l1, l2, l3 = pal["levels"]
    # Rock around the cutaway.
    c.rect(0, 0, VIG_W, VIG_H, pal["rock"])
    for _ in range(160):
        x, y = rng.randrange(VIG_W), rng.randrange(VIG_H)
        c.px(x, y, pal["speck"])
        c.px(x + 1, y, pal["speck"])
    for _ in range(60):
        x, y = rng.randrange(VIG_W), rng.randrange(VIG_H)
        c.hline(x, x + 2, y, pal["pebble"])
        c.hline(x, x + 2, y + 1, pal["speck"])
    # Back wall: brick courses lit in hard bands around the light.
    for y in range(VIG_H):
        for x in range(VIG_W):
            if not _arch_inside(x, y):
                continue
            course = (y - 4) // 5
            off = 5 if course % 2 else 0
            mortar = (y - 4) % 5 == 4 or (x + off) % 11 == 0
            band = _band(x, y, lights)
            if mortar:
                c.px(x, y, (l1, l0, l0)[band])
            else:
                top_row = (y - 4) % 5 == 0
                body = (l2, l1, l0)[band]
                if top_row and band < 2:
                    body = (l3, l2)[band]
                c.px(x, y, body)
    # Ceiling shadow under the arch.
    for x in range(VIG_W):
        for y in range(VIG_H):
            if _arch_inside(x, y) and not _arch_inside(x, y - 1):
                c.px(x, y, l0)
                c.px(x, y + 1, l0)
                break
    # Floor: flagstones, lit under the lights. In Act 3 the lit edge takes
    # one row of the chandelier's warm light (Oak).
    lit_floor = [_band(x, FLOOR_Y - 2, lights) < 2 for x in range(VIG_W)]
    for y in range(FLOOR_Y, FLOOR_Y + 4):
        for x in range(5, VIG_W - 5):
            c.px(x, y, l2 if lit_floor[x] else l1)
    for x in range(5, VIG_W - 5):
        c.px(x, FLOOR_Y, ("o" if act == 3 else l3) if lit_floor[x] else l2)
    for x in range(9, VIG_W - 6, 13):
        c.vline(x, FLOOR_Y + 1, FLOOR_Y + 3, l0)
    _act_dressing(c, act, rng)
    # Outside walls of the cavity: Ink cut line.
    for y in range(VIG_H):
        for x in range(VIG_W):
            if not _arch_inside(x, y) and (_arch_inside(x + 1, y) or _arch_inside(x - 1, y) or _arch_inside(x, y + 1)):
                if y < FLOOR_Y + 4:
                    c.px(x, y, "k")
    c.rect(0, FLOOR_Y + 4, VIG_W, VIG_H - FLOOR_Y - 4, pal["speck"] if act != 1 else "x")
    c.hline(0, VIG_W - 1, FLOOR_Y + 4, "k")
    return c


def _act_dressing(c: Canvas, act: int, rng: random.Random) -> None:
    """What each act adds to the niche: mould at the wall base (Act 1),
    water dripping from the arch (Act 2), a velvet swag and gold veins in
    the rock (Act 3). The light sources are drawn by [method _sources]."""
    if act == 1:
        # A few irregular mould clusters low on the wall, never in pairs.
        for cx, cy in ((14, FLOOR_Y - 3), (31, FLOOR_Y - 2), (118, FLOOR_Y - 4), (133, FLOOR_Y - 2)):
            for dx, dy, col in ((0, 0, "3"), (1, 0, "3"), (1, -1, "4"), (2, 0, "2"), (0, 1, "2"), (1, 1, "2"), (-1, 1, "2")):
                if _arch_inside(cx + dx, cy + dy):
                    c.px(cx + dx, cy + dy, col)
    elif act == 2:
        # Drips hanging from the arch, and a wet sheen along the floor.
        for x in (17, 40, 61, 98, 121, 133):
            for y in range(VIG_H):
                if _arch_inside(x, y):
                    c.px(x, y + 2, "4")
                    c.px(x, y + 3, "5")
                    break
        for x in range(20, VIG_W - 20, 9):
            c.hline(x, x + 3, FLOOR_Y + 2, "3")
    else:
        # A velvet swag across the top of the arch, its folds lit V4.
        for x in range(14, VIG_W - 14):
            t = (x - 14) / (VIG_W - 29)
            y = int(round(9 + math.sin(t * math.pi) * 6))
            for dy in range(3):
                if _arch_inside(x, y + dy):
                    c.px(x, y + dy, "3" if dy < 2 else "2")
            if _arch_inside(x, y) and x % 9 == 4:
                c.px(x, y, "4")
        # Gold veins in the rock (1 x 2 runs).
        for x, y in ((3, 30), (2, 50), (VIG_W - 4, 26), (VIG_W - 3, 56), (40, 1), (100, 2)):
            if not _arch_inside(x, y) and not _arch_inside(x, y + 1):
                c.px(x, y, "G")
                c.px(x, y + 1, "G")


def _frame(c: Canvas) -> None:
    """Carved oak frame, 3 px: Ink, oak lit on top, Ink."""
    w, h = c.w, c.h
    for i, col in enumerate(("k", "o", "k")):
        c.hline(i, w - 1 - i, i, col)
        c.hline(i, w - 1 - i, h - 1 - i, col)
        c.vline(i, i, h - 1 - i, col)
        c.vline(w - 1 - i, i, h - 1 - i, col)
    c.hline(1, w - 2, 1, "t")
    c.hline(2, w - 3, h - 2, "n")
    c.vline(w - 2, 2, h - 2, "n")
    for sx, sy in ((1, 1), (w - 3, 1), (1, h - 3), (w - 3, h - 3)):
        c.rect(sx, sy, 2, 2, "G")
        c.px(sx, sy, "Y")


def _eyes(c: Canvas, pts: list[tuple[int, int]]) -> None:
    for x, y in pts:
        c.px(x, y, "R")
        c.px(x + 3, y, "R")


CRATE = [
    "kkkkkkkkkkkkkk",
    "kttttttttttttk",
    "kcoooooooooock",
    "kcoooooooooock",
    "kcccccccccccck",
    "kcoooooooooock",
    "kcoooooooooock",
    "kcnnnnnnnnnnck",
    "kcccccccccccck",
    "kcoooooooooock",
    "kcnnnnnnnnnnck",
    "kkkkkkkkkkkkkk",
]

CASK = [
    "..kkkkkk..",
    ".kttoooonk",
    "kaaaaaaaak",
    "kttooooonk",
    "ktooooonnk",
    "kaaaaaaaak",
    "ktooooonnk",
    ".kooonnnk.",
    "..kkkkkk..",
]


def vignette(kind: str, act: int) -> Canvas:
    seed = sum(ord(ch) for ch in kind) * 31 + act
    cx = VIG_W // 2
    if kind == "final" and act != 3:
        # The Final Hand only exists in Act 3 (the Croupier's vault): this
        # cell is never shown in Acts 1 and 2 and stays empty.
        return Canvas(VIG_W, VIG_H)
    if kind == "unknown":
        c = _vignette_room(seed, [], act)
        l0, l1, l2, l3 = ROOM[act]["levels"]
        # Darkness: lower everything one more step.
        dark = c.mapped({l3: l1, l2: l0, l1: l0} if l3 != l2 else {l2: l0, l1: l0})
        dark.stamp(cx - 4, 24, fx.CHALK_QUESTION)
        # Cobwebs in the corners.
        for i in range(8):
            dark.px(6 + i, 22 - i, "a")
            dark.px(VIG_W - 7 - i, 22 - i, "a")
        _frame(dark)
        return dark
    c = _vignette_room(seed, _lights(kind, act), act)
    _sources(c, kind, act)
    if kind in ("boss", "final"):
        p = props.boss("lit", act, card=True) if kind == "boss" else props.final("lit")
        c.blit(p, cx - p.w // 2, FLOOR_Y - p.h + 1)
        if kind == "boss":
            # The braziers burn on the card as they do in the lair (one
            # still frame of the brazier flame, foot on each bowl's rim).
            f = fx.brazier_frames()[0]
            for bx in (props.BOSS_W // 2 - 46, props.BOSS_W // 2 + 42):
                foot_x = cx - p.w // 2 + bx + 3
                foot_y = FLOOR_Y - p.h + 1 + p.h - 22
                c.blit(f, foot_x - f.w // 2, foot_y - f.h)
    else:
        p = props.PROPS[kind]("lit", act)
        px0 = cx - p.w // 2
        c.blit(p, px0, FLOOR_Y - p.h + 1)
        if kind == "hearth":
            f = fx.campfire_frames("F")[0]
            fx0 = px0 + props.HEARTH_FIRE[0] - 6
            fy0 = FLOOR_Y - p.h + 1 + props.HEARTH_FIRE[1] - 16
            c.blit(f, fx0, fy0)
    # Dressing per chamber kind.
    if kind == "fight":
        _eyes(c, [(14, 40), (124, 46), (130, 30)])
        for x in (30, 114):
            c.stamp(x, 26, [".kk.", "kppk", ".kak", "..k."])
    elif kind == "elite":
        for x in (24, 122):
            for y in range(5, 30):
                c.px(x, y, "p" if y % 3 else "k")
                c.px(x + 1, y, "a" if y % 3 == 1 else ".")
        _eyes(c, [(12, 44), (130, 44)])
    elif kind == "event":
        rng = random.Random(seed)
        for _ in range(14):
            x, y = rng.randrange(20, VIG_W - 20), rng.randrange(14, FLOOR_Y - 6)
            if abs(x - cx) > 16:
                c.px(x, y, "A" if rng.random() < 0.6 else "Q")
        for i in range(-30, 31, 4):
            c.px(cx + i, FLOOR_Y + 1, "b")
    elif kind == "merchant":
        # Slatted crates and a cask of stock either side of the stall.
        c.stamp(10, FLOOR_Y - 11, CRATE)
        c.stamp(124, FLOOR_Y - 11, CRATE)
        c.stamp(24, FLOOR_Y - 8, CASK)
        c.stamp(13, FLOOR_Y - 20, CASK)
        for x in (34, 108):
            c.vline(x + 3, 5, 12, "a")
            c.stamp(x, 13, fx.LANTERN_LIT)
    elif kind == "hearth":
        for i in range(4):
            c.stamp(12 + i * 7, FLOOR_Y - 5, ["kkkkkk", "konnok", "knttnk", "kkkkkk"][:4])
        c.stamp(16, FLOOR_Y - 9, ["kkkkkk", "konnok", "knttnk", "kkkkkk"])
    elif kind == "treasure":
        for x, y in ((26, FLOOR_Y - 2), (30, FLOOR_Y - 2), (112, FLOOR_Y - 2), (118, FLOOR_Y - 2)):
            c.stamp(x, y, props.COIN)
    _frame(c)
    return c


VIGNETTE_KINDS = ["fight", "elite", "event", "merchant", "hearth", "treasure", "boss", "final", "unknown"]
