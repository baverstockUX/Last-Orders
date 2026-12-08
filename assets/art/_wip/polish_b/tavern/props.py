"""Tavern improvements and boss trophies (polish B, lane 7C: "Fix up the
place"; design/gdd/tavern-upgrades.md).

Every prop is placed by hand on the px.py Canvas (assets/art/scenes/_src),
as the hand-drawn tavern props of assets/art/_wip/tale_book/props_hand.py
are: master palette plus at most one accent ramp per prop, key light from
the top left, three-tone ramps, an Ink outline on everything that stands
off the wall (the rug and the bar polish lie on painted surfaces and take a
dark edge of their own hue instead). No generation services.

Run from the repo root:  python3 assets/art/_wip/polish_b/tavern/props.py
Writes assets/art/props/tavern/prop_upg-*.png and prop_trophy-*.png.
"""
from __future__ import annotations

import math
import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "assets", "art", "scenes", "_src"))
from px import Canvas  # noqa: E402

OUT = os.path.join(ROOT, "assets", "art", "props", "tavern")


def outlined(c: Canvas) -> Canvas:
    c.outline()
    return c


def strip(frames: list[Canvas]) -> Canvas:
    w, h = frames[0].w, frames[0].h
    out = Canvas(w * len(frames), h)
    for k, f in enumerate(frames):
        out.blit(f, k * w, 0)
    return out


# ----------------------------------------------------------------- sconces

def sconce(lit: bool) -> Canvas:
    """A wall sconce on a timber post (15 x 26): an iron bracket and cup in
    front of a round reflector. Lit: polished brass (Hearthlight) and a
    fresh candle; the flame is drawn live on the wick at (7, 3). Dead: the
    same sconce gone cold, so the pair read as one object in two states:
    the reflector a flat tarnished disc (dull Hearthlight with a dark
    bloom), and in the cup a guttered candle stub, its black wick bent
    over, cold wax run over the lip."""
    c = Canvas(15, 26)
    # Reflector disc. Lit: a bright concave dish; dead: flat and tarnished.
    if lit:
        c.ellipse(7.5, 10.5, 6.0, 6.0, "H4")
        c.ellipse(6.5, 9.5, 4.0, 4.0, "H5")
        c.rect(4, 7, 2, 2, "H6")
        for (x, y) in ((11, 13), (12, 12), (10, 14), (11, 14), (12, 11), (9, 15)):
            c.px(x, y, "H3")
    else:
        c.ellipse(7.5, 10.5, 6.0, 6.0, "H2")
        # A raised rim ring lit on its top left, so it reads as a dish.
        rim = c.ellipse_mask(7.5, 10.5, 6.0, 6.0) & ~c.ellipse_mask(7.5, 10.5, 4.6, 4.6)
        c.mask_fill(rim, "H3")
        for (x, y) in ((10, 15), (11, 14), (12, 13), (12, 12), (9, 15), (12, 11)):
            c.px(x, y, "H1")
        c.hline(5, 8, 5, "H4")
        c.px(3, 7, "H4")
        c.px(4, 6, "H4")
    # Iron stem below the disc, ending in a curl.
    c.rect(6, 17, 3, 5, "n4")
    c.vline(6, 17, 21, "n5")
    c.rect(5, 22, 5, 1, "n4")
    c.rect(4, 23, 2, 2, "n4")
    c.px(4, 23, "n5")
    c.rect(9, 23, 2, 1, "n3")
    # Cup.
    c.rect(2, 15, 11, 1, "n6" if lit else "n5")
    c.rect(2, 16, 11, 1, "n4")
    c.rect(4, 17, 7, 1, "n3")
    c.rect(2, 15, 3, 1, "n7" if lit else "n6")
    if lit:
        c.rect(6, 5, 3, 10, "n7")
        c.vline(6, 5, 14, "n8")
        c.vline(8, 6, 14, "n6")
        c.px(7, 4, "n3")
        c.rect(5, 13, 1, 2, "n8")
    else:
        # The stub: the same candle burnt down to three rows, a hollow top.
        c.rect(5, 11, 4, 4, "n6")
        c.vline(5, 11, 14, "n7")
        c.vline(8, 12, 14, "n5")
        c.hline(6, 7, 11, "n5")
        # The dead wick, bent over.
        c.px(7, 10, "n2")
        c.px(8, 9, "n2")
        # Cold wax run over the lip of the cup.
        c.rect(9, 14, 3, 1, "n6")
        c.vline(11, 15, 17, "n6")
        c.px(11, 18, "n5")
        c.px(4, 14, "n6")
    c.outline()
    return c


# ------------------------------------------------------------------ window

def window_cracked() -> Canvas:
    """The front window before it is mended (51 x 48, laid over the
    painted glass at (38, 79)): a star crack, a pane stuffed with rag and a
    plank nailed across."""
    c = Canvas(51, 48)
    # Cracks: Mist lines over the Deep glass (glass starts at (4, 4)).
    for (a, b) in (((24, 7), (29, 15)), ((29, 15), (25, 23)), ((29, 15), (38, 12)), ((38, 12), (44, 14)),
                   ((25, 23), (20, 26)), ((29, 15), (33, 22))):
        c.line(a[0], a[1], b[0], b[1], "c5")
    c.px(29, 15, "c6")
    c.px(30, 15, "c6")
    # The broken pane, stuffed with a rag.
    rag = Canvas(51, 48)
    rag.ellipse(37.5, 31.5, 5.5, 4.5, "n5")
    rag.rect(34, 28, 4, 2, "n6")
    rag.rect(35, 30, 3, 1, "n6")
    rag.rect(38, 33, 4, 2, "n4")
    rag.px(40, 30, "n4")
    rag.px(41, 31, "n4")
    rag.outline()
    c.blit(rag, 0, 0)
    # The plank, nailed across at a slant.
    pl = Canvas(51, 48)
    pl.poly([(3, 25), (31, 19), (31, 25), (3, 31)], "w3")
    for x in range(3, 32):
        y = 25 - int(round((x - 3) * 6 / 28.0))
        pl.px(x, y, "w5")
        pl.px(x, y + 1, "w4")
        pl.px(x, y + 6, "w2")
    pl.hline(9, 14, 26, "w2")
    pl.hline(19, 25, 23, "w2")
    for (x, y) in ((5, 27), (28, 22)):
        pl.rect(x, y, 2, 2, "n6")
        pl.px(x, y, "n7")
    pl.outline()
    c.blit(pl, 0, 0)
    return c


def window_mended() -> Canvas:
    """The mended window (51 x 48), drawn so the repair shows: the pane the
    storm broke (the lattice diamond the rag filled) is new glass in fresh
    lead, its putty bead still pale Honey against the old smoked cames,
    with a clean Frost glint across it; the old cracked panes have gone and
    a pot of thyme stands on the sill."""
    c = Canvas(51, 48)
    # The new pane: the lattice diamond centred at (39.5, 31.5).
    cx, cy, hw, hh = 39.5, 31.5, 7.0, 9.5
    for y in range(48):
        for x in range(51):
            d = abs(x + 0.5 - cx) / hw + abs(y + 0.5 - cy) / hh
            if 0.82 <= d <= 1.0:
                # Putty: lit on the upper-left edges, shaded on the lower right.
                upper_left = (x + 0.5 - cx) + (y + 0.5 - cy) * hw / hh < 0
                c.px(x, y, "w5" if upper_left else "w3")
    # Clean glass: a long Frost glint across the new pane, a short echo.
    for k in range(6):
        c.px(36 + k, 33 - k, "c5")
    c.px(36, 33, "c4")
    c.px(40, 29, "c6")
    c.px(41, 28, "c6")
    for k in range(3):
        c.px(39 + k, 36 - k, "c4")
    # The new glass is clean, so it holds the fire's reflection the old
    # panes have lost under soot: a warm Honey glint low on the lit side.
    c.px(35, 30, "w5")
    c.px(36, 29, "w5")
    c.px(37, 28, "w4")
    # The fresh lead came where the new pane meets its neighbours: one
    # bright stud at each corner of the diamond.
    for (x, y) in ((39, 22), (32, 31), (46, 31), (39, 40)):
        c.px(x, y, "n6")
    # Old panes catch a little firelight too.
    for k in range(4):
        c.px(22 + k, 16 - k, "c4")
    c.px(23, 15, "c5")
    # Thyme on the sill, left of the new pane.
    pot = Canvas(51, 48)
    pot.rect(7, 39, 8, 2, "w4")
    pot.hline(7, 14, 39, "w5")
    pot.rect(8, 41, 6, 4, "w3")
    pot.vline(8, 41, 44, "w4")
    pot.vline(13, 41, 44, "w2")
    for (x0, y0, x1, y1) in ((10, 38, 7, 33), (11, 38, 11, 31), (12, 38, 15, 34)):
        pot.line(x0, y0, x1, y1, "l2")
    for (x, y) in ((7, 33), (6, 35), (9, 35), (11, 31), (10, 33), (12, 34), (15, 34), (14, 36), (13, 32)):
        pot.px(x, y, "l3")
        pot.px(x + 1, y, "l3")
    pot.outline()
    c.blit(pot, 0, 0)
    return c


# --------------------------------------------------------------------- rug

def rug() -> Canvas:
    """The hearth rug (120 x 22), seen at the floor's slant: a Blood field,
    a Honey border, lozenges, a Bone fringe on the near edge. No Ink
    outline: it lies on the boards as the painted rug does."""
    c = Canvas(120, 22)
    top, bot = 1, 17
    for y in range(top, bot + 1):
        inset = int(round((bot - y) * 7 / float(bot - top)))
        c.hline(inset, 119 - inset, y, "f2")
        # Edge binding.
        c.px(inset, y, "f1")
        c.px(119 - inset, y, "f1")
        c.px(inset + 1, y, "w4")
        c.px(118 - inset, y, "w3")
    c.hline(7, 112, top, "f1")
    c.hline(8, 111, top + 1, "w4")
    c.hline(0, 119, bot, "f1")
    c.hline(2, 117, bot - 1, "w5")
    c.hline(2, 60, bot - 1, "w5")
    # Inner border line.
    for y in (4, 13):
        inset = int(round((bot - y) * 7 / float(bot - top))) + 5
        c.hline(inset, 119 - inset, y, "f3")
    # Lozenges down the middle: Flame with a Straw heart, wider apart
    # towards the near edge is too fine at this size; evenly spaced.
    for k in range(7):
        cx = 18 + k * 14
        for (dy, half) in ((-3, 0), (-2, 1), (-1, 3), (0, 4), (1, 3), (2, 1), (3, 0)):
            c.hline(cx - half, cx + half + 1, 9 + dy, "f3" if abs(dy) > 1 else "f4")
        c.rect(cx, 8, 2, 2, "w6")
        c.rect(cx - 1, 9, 4, 1, "w5")
    # Small Honey lozenges between them.
    for k in range(6):
        cx = 25 + k * 14
        c.rect(cx, 8, 2, 2, "w5")
        c.px(cx, 7, "w4")
        c.px(cx + 1, 10, "w4")
    # Fringe on the near edge: a tassel every third pixel.
    for x in range(1, 119):
        if x % 3 == 0:
            c.px(x, bot + 1, "n7")
            c.px(x, bot + 2, "n6")
            c.px(x + 1, bot + 1, "n7") if x % 6 == 0 else None
    return c


# ------------------------------------------------------------------- stools

def stool() -> Canvas:
    """A new bar stool (28 x 37): a buttoned Blood cushion with brass
    studs on a turned oak frame."""
    c = Canvas(28, 37)
    # Legs first (behind the seat): back leg dark, two front legs splayed.
    c.rect(13, 12, 2, 20, "w2")
    for (x0, x1, hi, lo) in ((7, 3, "w5", "w3"), (19, 23, "w4", "w2")):
        for y in range(11, 36):
            x = int(round(x0 + (x1 - x0) * (y - 11) / 24.0))
            c.px(x, y, hi)
            c.px(x + 1, y, "w4" if hi == "w5" else "w3")
            c.px(x + 2, y, lo)
        # A turned ring a third of the way down, and a foot.
        xr = int(round(x0 + (x1 - x0) * 0.3))
        c.rect(xr - 1, 18, 5, 2, "w4")
        c.hline(xr - 1, xr + 3, 19, "w2")
    # Stretcher.
    c.rect(6, 26, 17, 2, "w3")
    c.hline(6, 22, 26, "w5")
    # Seat board.
    c.rect(2, 9, 24, 3, "w3")
    c.hline(2, 25, 9, "w5")
    c.hline(3, 25, 11, "w2")
    # Cushion: domed top, banded side with studs.
    c.ellipse(14.0, 5.0, 12.0, 4.5, "f3")
    c.rect(2, 5, 24, 4, "f2")
    c.ellipse(14.0, 5.0, 12.0, 3.2, "f3")
    c.hline(6, 15, 2, "f4")
    c.hline(4, 9, 3, "f4")
    c.hline(17, 23, 7, "f1")
    c.rect(22, 5, 4, 4, "f1")
    c.rect(13, 4, 2, 1, "f1")
    for x in (4, 9, 14, 19):
        c.px(x, 8, "f5")
        c.px(x + 1, 8, "f5")
    c.px(4, 8, "f6")
    c.outline()
    return c


# ---------------------------------------------------------------------- bar

def bar_polish() -> Canvas:
    """The polished bar top (206 x 7, laid over the painted counter's
    edge): waxed oak with a long Straw sheen and a brass rail under the lip."""
    c = Canvas(206, 7)
    c.rect(0, 0, 206, 2, "w5")
    c.rect(0, 2, 206, 2, "w4")
    c.hline(0, 205, 4, "w2")
    # Sheen: long strokes, broken where things stand on the bar.
    for (x0, x1) in ((6, 40), (48, 58), (96, 112), (134, 150), (186, 200)):
        c.hline(x0, x1, 0, "w6")
    for (x0, x1) in ((10, 22), (100, 106)):
        c.hline(x0, x1, 0, "n8")
    c.hline(60, 70, 1, "w6")
    c.hline(150, 170, 1, "w6")
    # Brass rail on little brackets.
    c.hline(2, 203, 5, "f5")
    c.hline(2, 203, 6, "H3")
    for x in range(8, 200, 24):
        c.rect(x, 5, 2, 2, "f6")
    return c


def bar_cask() -> Canvas:
    """A cask of the good ale on the bar (24 x 23): end on, in an oak
    cradle, iron hooped, a brass tap. Lit from the top left: a bright arc
    along the upper rim of the hoop and the head, a dark crescent under
    it, and the cask's own shadow in the cradle."""
    c = Canvas(24, 23)
    # Cradle, its inside in the cask's shadow.
    c.rect(2, 18, 20, 3, "w2")
    c.hline(2, 21, 18, "w3")
    c.rect(3, 21, 4, 1, "w1")
    c.rect(17, 21, 4, 1, "w1")
    c.poly([(2, 18), (5, 13), (7, 13), (7, 18)], "w3")
    c.poly([(21, 18), (18, 13), (16, 13), (16, 18)], "w2")
    c.px(5, 13, "w4")
    c.px(6, 13, "w4")
    # The iron hoop: lit arc on the top left, dark on the bottom right.
    c.ellipse(12.0, 10.0, 10.0, 10.0, "n4")
    hoop = c.ellipse_mask(12.0, 10.0, 10.0, 10.0)
    yy, xx = __import__("numpy").mgrid[0:c.h, 0:c.w]
    lit = hoop & ((xx + 0.5 - 12.0) + (yy + 0.5 - 10.0) < -7.0)
    dark = hoop & ((xx + 0.5 - 12.0) + (yy + 0.5 - 10.0) > 7.0)
    c.mask_fill(lit, "n6")
    c.mask_fill(dark, "n3")
    # The head: three bands of oak, lit top left, a crescent of shadow low right.
    c.ellipse(12.0, 10.0, 8.6, 8.6, "w3")
    head = c.ellipse_mask(12.0, 10.0, 8.6, 8.6)
    c.mask_fill(head & ((xx + 0.5 - 12.0) + (yy + 0.5 - 10.0) > 5.0), "w2")
    c.mask_fill(head & ((xx + 0.5 - 12.0) + (yy + 0.5 - 10.0) > 9.0), "w1")
    c.mask_fill(head & ((xx + 0.5 - 12.0) + (yy + 0.5 - 10.0) < -4.0), "w4")
    # The lit arc along the top of the head, just inside the hoop.
    for (x, y) in ((7, 3), (8, 2), (9, 2), (10, 2), (11, 2), (6, 4), (5, 5), (5, 6), (4, 7)):
        c.px(x, y, "w5")
    c.px(9, 2, "w6")
    c.px(10, 2, "w6")
    for (x, y) in ((5, 2), (6, 1), (7, 1), (8, 0), (9, 0), (4, 3), (3, 4), (2, 5)):
        c.px(x, y, "n7")
    c.px(6, 1, "n8")
    for (x, y) in ((8, 3), (7, 3), (6, 4), (12, 2), (13, 2)):
        c.px(x, y, "w5")
    # Two head boards (grooves), short so the face stays whole.
    c.vline(9, 6, 14, "w2")
    c.vline(15, 5, 13, "w2")
    # Brass tap.
    c.rect(10, 11, 5, 1, "H3")
    c.rect(11, 12, 3, 2, "f5")
    c.px(11, 12, "f6")
    c.rect(12, 14, 2, 3, "f5")
    c.px(13, 16, "H3")
    c.px(13, 14, "H3")
    c.outline()
    return c


# ------------------------------------------------------------ herbs and hams

LARDER_W, LARDER_H = 48, 42


def larder() -> Canvas:
    """Herbs and hams on an iron rail (48 x 42), one compact rail in the
    nook between the founder's portrait and the hanging lantern: thyme, a
    smoked ham, a string of sausages and an onion plait, close together
    and short enough to clear the shelf below."""
    c = Canvas(LARDER_W, LARDER_H)
    # The rail on two wall brackets.
    rail = Canvas(LARDER_W, LARDER_H)
    rail.rect(1, 3, 46, 2, "n4")
    rail.hline(1, 46, 3, "n6")
    for x in (3, 42):
        rail.rect(x, 0, 3, 3, "n4")
        rail.px(x, 0, "n6")
    rail.outline()
    c.blit(rail, 0, 0)

    def item(draw, shift: int) -> None:
        # Each piece is drawn at its old place on a scratch canvas, then
        # slid along the shorter rail.
        k = Canvas(62, 54)
        draw(k)
        c.blit(k, shift, 0)

    def hang(k: Canvas, x: int, drop: int) -> None:
        k.vline(x, 5, 5 + drop, "w4")

    def thyme(k: Canvas) -> None:
        hang(k, 8, 3)
        b = Canvas(62, 54)
        b.poly([(7, 11), (10, 11), (15, 26), (12, 32), (5, 32), (2, 26)], "l1")
        b.rect(7, 9, 4, 3, "w4")
        b.hline(7, 10, 10, "w5")
        for (x0, x1) in ((8, 3), (8, 6), (9, 9), (9, 12), (9, 14)):
            b.line(x0, 12, x1, 30, "l2")
        for (x, y) in ((4, 20), (3, 25), (6, 17), (6, 23), (5, 29), (8, 20), (9, 26), (10, 16), (11, 22), (12, 28), (13, 24)):
            b.rect(x, y, 2, 1, "l3")
        b.outline()
        k.blit(b, 0, 0)

    def ham(k: Canvas) -> None:
        # Smoked rind, a pale cut face low on the lit side, the bone tied up.
        hang(k, 24, 2)
        h = Canvas(62, 54)
        h.rect(23, 8, 3, 5, "n7")
        h.vline(23, 8, 12, "n8")
        h.ellipse(24.5, 26.0, 7.5, 12.0, "f2")
        h.poly([(21, 13), (28, 13), (30, 20), (19, 20)], "f2")
        h.ellipse(22.5, 24.0, 4.0, 8.0, "f3")
        h.vline(20, 19, 27, "f4")
        h.vline(21, 17, 22, "f4")
        h.ellipse(26.5, 30.0, 5.5, 7.0, "f1")
        h.ellipse(24.5, 31.5, 4.5, 4.5, "w5")
        h.ellipse(24.0, 31.0, 2.5, 2.5, "w6")
        h.rect(25, 33, 2, 2, "w4")
        h.hline(21, 28, 14, "w5")
        h.hline(21, 28, 16, "w5")
        h.outline()
        k.blit(h, 0, 0)

    def sausages(k: Canvas) -> None:
        hang(k, 36, 2)
        s_ = Canvas(62, 54)
        for n in range(4):
            y = 8 + n * 8
            x = 34 + (1 if n % 2 else 0)
            s_.rect(x, y, 4, 7, "f2")
            s_.vline(x, y + 1, y + 5, "f3")
            s_.px(x, y + 2, "f4")
            s_.px(x, y + 3, "f4")
            s_.vline(x + 3, y + 1, y + 6, "f1")
            if n < 3:
                s_.px(x + 1, y + 7, "w5")
                s_.px(x + 2, y + 7, "w5")
        s_.outline()
        k.blit(s_, 0, 0)

    def onions(k: Canvas) -> None:
        hang(k, 46, 2)
        o = Canvas(62, 54)
        o.rect(45, 8, 3, 26, "w4")
        o.vline(45, 8, 33, "w5")
        for (dx, y) in ((-3, 10), (2, 14), (-3, 19), (2, 24), (-2, 30)):
            cx = 46 + dx
            o.ellipse(cx + 0.5, y + 2.5, 3.5, 3.5, "w5")
            o.rect(cx - 1, y, 2, 3, "w6")
            o.px(cx + 2, y + 4, "w3")
            o.px(cx + 1, y + 5, "w3")
            o.px(cx + 2, y + 3, "w3")
        o.outline()
        k.blit(o, 0, 0)

    item(thyme, -1)
    item(ham, -3)
    item(sausages, -4)
    item(onions, -6)
    return c


# -------------------------------------------------------------------- Tobin

def tip_stool() -> Canvas:
    """A proper stool beside Tobin with his tip jar on it (22 x 34): turned
    oak legs and a clear glass jar a third full of coppers. The glass is
    read by its edges (a Frost highlight down the lit side, a dark side,
    a lip and a cork) with the dark room showing through; the coins are a
    heap of Gold rims and Spark tops behind it."""
    c = Canvas(22, 34)
    # Stool.
    c.rect(10, 18, 2, 12, "w2")
    for (x0, x1, hi, lo) in ((5, 2, "w5", "w3"), (15, 18, "w4", "w2")):
        for y in range(18, 33):
            x = int(round(x0 + (x1 - x0) * (y - 18) / 14.0))
            c.px(x, y, hi)
            c.px(x + 1, y, lo)
    c.rect(5, 26, 12, 1, "w3")
    c.rect(1, 15, 20, 3, "w3")
    c.hline(1, 20, 15, "w5")
    c.hline(2, 20, 17, "w2")
    j = Canvas(22, 34)
    # Glass body: the room through it (dark), shoulders and a neck.
    j.rect(6, 5, 10, 10, "n2")
    j.rect(7, 4, 8, 1, "n2")
    j.rect(8, 2, 6, 2, "w4")
    j.hline(8, 13, 2, "w5")
    j.px(13, 3, "w3")
    # The coins: a heap, highest at the back left, rims and lit tops.
    heap = [(7, 11), (8, 10), (9, 10), (10, 10), (11, 11), (12, 11), (13, 12), (14, 12)]
    for (x, ytop) in heap:
        j.vline(x, ytop, 14, "f4")
    for (x, y) in ((7, 11), (8, 10), (9, 10), (11, 11), (13, 12)):
        j.px(x, y, "f6")
    for (x, y) in ((10, 10), (12, 11), (14, 12)):
        j.px(x, y, "f5")
    # Coin edges inside the heap: short dark rims.
    for (x0, x1, y) in ((7, 9, 12), (11, 13, 13), (8, 10, 14), (12, 14, 14)):
        j.hline(x0, x1, y, "w3")
    j.hline(8, 9, 13, "f5")
    # The glass itself: a Frost line down the lit side and a glint, a
    # Night line down the far side, a pale lip under the cork.
    j.vline(6, 5, 13, "c5")
    j.px(6, 6, "c6")
    j.px(7, 5, "c6")
    j.px(7, 6, "c5")
    j.vline(15, 6, 14, "c3")
    j.hline(7, 14, 4, "c4")
    j.px(8, 4, "c5")
    j.hline(7, 14, 15, "c3")
    j.outline()
    c.blit(j, 0, 0)
    # A coin that missed.
    c.rect(17, 13, 3, 2, "f5")
    c.px(17, 13, "f6")
    c.px(19, 14, "f4")
    c.outline()
    return c


# ------------------------------------------------------------- notice board

def notice_board() -> Canvas:
    """The regulars' notice board (68 x 48): an oak frame round fresh
    cork, a wanted bill, a sealed notice, a child's drawing of the cat, a
    reckoning and two small notes."""
    c = Canvas(68, 48)
    c.rect(1, 1, 66, 46, "w2")
    c.rect(2, 2, 64, 44, "w3")
    c.hline(2, 65, 2, "w5")
    c.vline(2, 2, 45, "w4")
    c.hline(3, 65, 45, "w2")
    c.vline(65, 3, 45, "w2")
    c.rect(5, 5, 58, 38, "w1")
    c.rect(6, 6, 56, 36, "w4")
    c.hline(6, 61, 6, "w3")
    c.vline(6, 6, 41, "w3")
    for (x, y) in ((20, 38), (33, 21), (47, 37), (58, 9), (11, 29)):
        c.rect(x, y, 2, 1, "w3")

    def paper(x: int, y: int, w: int, h: int, face: str, shade: str) -> None:
        c.rect(x + 1, y + 1, w, h, "w2")
        c.rect(x, y, w, h, face)
        c.vline(x + w - 1, y + 1, y + h - 1, shade)
        c.hline(x, x + w - 1, y + h - 1, shade)

    def pin(x: int, y: int, col: str) -> None:
        c.rect(x, y, 2, 2, col)
        c.px(x + 1, y + 1, "n1")

    # Wanted bill.
    paper(8, 8, 15, 22, "w6", "w5")
    c.rect(10, 10, 11, 2, "f3")
    c.rect(11, 14, 9, 8, "n3")
    c.rect(13, 15, 5, 4, "w4")
    c.hline(13, 17, 15, "n2")
    c.rect(14, 17, 1, 1, "n1")
    c.rect(16, 17, 1, 1, "n1")
    c.rect(12, 20, 7, 2, "n2")
    c.hline(10, 19, 24, "w2")
    c.hline(10, 16, 26, "w2")
    pin(14, 7, "f3")
    # Sealed notice.
    paper(25, 7, 12, 14, "n8", "n7")
    for k, ln in enumerate((8, 6, 8)):
        c.hline(27, 27 + ln - 1, 10 + k * 2, "n5")
    c.rect(32, 16, 3, 3, "f2")
    c.rect(32, 16, 2, 2, "f3")
    pin(30, 6, "n6")
    # The child's drawing: a cat by a fire.
    paper(39, 9, 13, 13, "n8", "n7")
    c.rect(42, 14, 5, 5, "n4")
    c.px(42, 13, "n4")
    c.px(46, 13, "n4")
    c.rect(47, 16, 3, 1, "n4")
    c.px(49, 15, "n4")
    c.rect(43, 16, 1, 1, "n8")
    c.rect(45, 16, 1, 1, "n8")
    c.rect(48, 11, 2, 2, "f4")
    pin(44, 8, "c5")
    # The reckoning: a long strip, torn at the foot.
    paper(54, 8, 8, 28, "w6", "w5")
    for k in range(9):
        c.hline(55, 55 + (5 if k % 3 else 3), 10 + k * 3, "w3")
    c.px(54, 35, "w4")
    c.px(55, 35, "w4")
    c.px(59, 35, "w4")
    pin(57, 7, "f3")
    # A Frost note and a Honey note below.
    paper(26, 24, 11, 10, "c5", "c4")
    c.hline(28, 33, 27, "c2")
    c.hline(28, 31, 29, "c2")
    c.hline(28, 34, 31, "c2")
    pin(30, 23, "n8")
    paper(40, 26, 12, 9, "w5", "w4")
    c.hline(42, 48, 29, "w2")
    c.hline(42, 46, 31, "w2")
    pin(45, 25, "f3")
    # A rosette for the best pie.
    c.rect(11, 33, 4, 4, "f3")
    c.rect(12, 34, 2, 2, "f5")
    c.vline(11, 37, 40, "f2")
    c.vline(14, 37, 39, "f2")
    c.outline()
    return c


# ------------------------------------------------------------ roof and drip

def beam(mended: bool) -> Canvas:
    """The roof beam over the far hearth (66 x 34). Before: snapped in the
    middle and sagging, both halves dropping towards the break in a shallow
    V, the torn ends bristling with pale splinters above and below, a drop
    of rain gathering under the break (the drip itself falls from (33, 18)
    and is drawn live). Mended: a pale new splice, strapped and bolted."""
    c = Canvas(66, 34)
    b = Canvas(66, 34)
    # Stone corbels at both ends.
    for x in (1, 57):
        b.rect(x, 9, 8, 4, "n4")
        b.rect(x + (2 if x < 30 else 0), 13, 6, 2, "n3")
        b.hline(x, x + 7, 9, "n5")
        b.vline(x, 9, 12, "n5")
    if mended:
        b.rect(0, 1, 66, 8, "w3")
        b.hline(0, 65, 1, "w4")
        b.rect(0, 7, 66, 2, "w2")
        for (x0, x1) in ((4, 14), (48, 60)):
            b.hline(x0, x1, 4, "w2")
        # The splice: new oak, paler than the smoked beam.
        b.rect(19, 0, 28, 10, "w4")
        b.hline(19, 46, 0, "w6")
        b.hline(19, 46, 1, "w5")
        b.hline(19, 46, 9, "w3")
        b.hline(24, 34, 4, "w3")
        b.hline(31, 42, 6, "w3")
        for x in (21, 43):
            b.rect(x, 0, 3, 10, "n4")
            b.vline(x, 0, 9, "n5")
            b.rect(x + 1, 2, 1, 1, "n7")
            b.rect(x + 1, 7, 1, 1, "n7")
        for (x, y) in ((28, 4), (37, 4)):
            b.rect(x, y, 2, 2, "n6")
            b.px(x, y, "n7")
        b.outline()
        c.blit(b, 0, 0)
        return c

    def half(x0: int, x1: int, y_out: float, y_in: float) -> None:
        # One half of the beam, 8 px deep, its top running from y_out at the
        # sound end to y_in at the break.
        for x in range(x0, x1 + 1):
            u = (x - x0) / float(max(x1 - x0, 1))
            top = int(round(y_out + (y_in - y_out) * (u if x0 == 0 else 1.0 - u)))
            b.vline(x, top, top + 7, "w2")
            b.px(x, top, "w3")
            b.px(x, top + 6, "w1")
            b.px(x, top + 7, "w1")

    # Left half: sound at the wall, sagging 5 px into the break.
    half(0, 29, 1.0, 6.0)
    # Right half: sagging 6 px into the break.
    half(37, 65, 1.0, 7.0)
    # Old checks in the smoked oak.
    b.hline(6, 15, 5, "w1")
    b.hline(47, 56, 5, "w1")
    # The torn ends: each half ends in a row of splinter teeth reaching
    # into the gap, pale broken wood (Oak light, Honey tips), the top and
    # bottom fibres longest, as green oak tears.
    for (x0, ys, sign) in ((29, 6, 1), (37, 7, -1)):
        teeth = ((0, 3), (2, 1), (3, 2), (5, 3), (6, 1), (8, 4))
        for (dy, reach) in teeth:
            y = ys + dy
            tip = x0 + sign * reach
            lo, hi = sorted((x0, tip))
            b.hline(lo, hi, y, "w4")
            b.px(tip, y, "w5")
        # Fibres splayed off the corners, up and down.
        b.px(x0 + sign * 1, ys - 1, "w4")
        b.px(x0 + sign * 2, ys - 2, "w5")
        b.px(x0 + sign * 1, ys + 8, "w4")
        b.px(x0 + sign * 2, ys + 9, "w5")
    b.outline()
    c.blit(b, 0, 0)
    # The gathering drop under the break.
    c.rect(33, 17, 1, 2, "c4")
    c.px(33, 17, "c5")
    return c


def bucket() -> Canvas:
    """The bucket under the drip (20 x 17): staved oak, iron hoops, a rope
    handle, water to the brim."""
    c = Canvas(20, 17)
    b = Canvas(20, 17)
    b.poly([(3, 4), (16, 4), (15, 14), (4, 14)], "w3")
    b.vline(4, 5, 13, "w4")
    b.vline(5, 5, 13, "w4")
    b.vline(9, 5, 13, "w2")
    b.vline(13, 5, 13, "w2")
    b.vline(15, 5, 13, "w2")
    b.hline(3, 16, 6, "n5")
    b.hline(4, 15, 11, "n5")
    b.px(3, 6, "n6")
    b.px(4, 6, "n6")
    b.px(4, 11, "n6")
    b.px(5, 11, "n6")
    # Water.
    b.rect(3, 3, 14, 2, "c3")
    b.hline(4, 15, 3, "c4")
    b.hline(5, 8, 3, "c6")
    # Rope handle lying over the rim.
    b.rect(1, 2, 2, 4, "w5")
    b.px(1, 5, "w4")
    b.px(2, 6, "w4")
    b.outline()
    c.blit(b, 0, 0)
    return c


# ------------------------------------------------------------------ bunting

BUNTING = (("f3", "f4", "f2"), ("n7", "n7", "n6"), ("c4", "c5", "c3"), ("f5", "w6", "f4"), ("l2", "l3", "l1"))


def bunting(width: int = 96, n: int = 7, sag: int = 9) -> Canvas:
    """One swag of bunting (width x 30): n pennants on a sagging cord, hung
    from a nail at each end, sized to span one bay between two posts.
    Pennants are the room's own dyes one step down (no Candle white, no
    Spark), so the flags sit in the painted dusk rather than on it."""
    c = Canvas(width, 30)
    mid = (width - 1) / 2.0

    def cord_y(x: int) -> int:
        u = (x - mid) / mid
        return int(round(2 + sag * (1 - u * u)))

    for x in range(width):
        c.px(x, cord_y(x), "w4")
    pitch = (width - 18) / float(n - 1)
    for k in range(n):
        cx = int(round(9 + k * pitch))
        base, hi, lo = BUNTING[k % len(BUNTING)]
        y0 = max(cord_y(cx - 4), cord_y(cx + 4)) + 1
        for row in range(10):
            half = 4 - (row * 5) // 10
            for dx in range(-half, half + 1):
                col = base
                if dx >= half - 1 and half > 0:
                    col = lo
                elif dx <= -half + 1 and row < 5:
                    col = hi
                c.px(cx + dx, y0 + row, col)
        # The fold over the cord.
        for dx in range(-4, 5):
            c.px(cx + dx, cord_y(cx + dx), lo if dx > 1 else base)
    c.outline()
    # Nails at the ends.
    for x in (0, width - 2):
        c.rect(x, 1, 2, 2, "n5")
        c.px(x, 1, "n6")
    return c


# ---------------------------------------------------------------------- cat

def _cat(pose: dict) -> Canvas:
    """One frame of the hearth cat on a 36 x 22 cell, feet on the bottom
    row, facing left. Grey tabby: Pewter coat, Bone where the fire catches
    her back, Ash stripes, a white bib and socks."""
    c = Canvas(36, 22)
    kind = pose["kind"]
    if kind == "curl":
        lift = pose.get("lift", 0)
        # Body: a loaf; breathing lifts the back one pixel.
        c.ellipse(19.0, 15.5 - lift * 0.5, 12.5, 5.5 + lift * 0.5, "n6")
        c.rect(8, 16, 23, 5, "n6")
        c.hline(9, 29, 20, "n5")
        c.hline(22, 30, 19, "n5")
        # Fire on her back.
        top = 10 - lift
        c.hline(13, 24, top, "n7")
        c.hline(11, 16, top + 1, "n7")
        # Stripes.
        for x in (17, 21, 25):
            c.vline(x, top + 2, top + 4, "n4")
            c.px(x + 1, top + 3, "n4")
        # Haunch.
        c.ellipse(26.5, 16.5, 4.5, 3.5, "n6")
        c.px(23, 15, "n5")
        c.px(23, 16, "n5")
        c.px(24, 18, "n5")
        # Tail wrapped along the front, white tip by the nose.
        c.hline(12, 31, 21, "n5")
        c.hline(14, 30, 20, "n4") if False else None
        c.rect(30, 18, 3, 3, "n5")
        c.rect(8, 20, 5, 2, "n8")
        for x in (17, 21, 25):
            c.rect(x, 21, 2, 1, "n4")
        # Head tucked on the paws.
        hy = 14 - pose.get("head", 0)
        c.ellipse(8.0, hy + 2.0, 5.0, 4.0, "n6")
        c.hline(5, 9, hy - 1, "n7")
        c.rect(3, hy + 3, 5, 2, "n8")
        # Ears.
        c.poly([(4, hy - 1), (5, hy - 4), (7, hy - 1)], "n6")
        c.poly([(9, hy - 1), (11, hy - 4), (12, hy - 1)], "n6")
        c.px(5, hy - 2, "f2") if False else None
        c.px(10, hy - 2, "n4")
        c.px(11, hy - 2, "n4")
        # Eye: shut (a dark lash) or half open.
        if pose.get("eye", 0):
            c.rect(5, hy + 1, 2, 1, "l3")
        else:
            c.rect(5, hy + 1, 3, 1, "n3")
        c.px(3, hy + 2, "n3")
        c.px(4, hy + 2, "n3")
    elif kind == "sit":
        # Rising: chest up on the front legs, haunches still down.
        u = pose.get("u", 1.0)
        sh = int(round(14 - 4 * u))
        c.poly([(9, sh), (16, sh - 1), (30, 13), (32, 20), (9, 20)], "n6")
        c.ellipse(26.5, 16.5, 5.5, 4.5, "n6")
        c.hline(11, 17, sh - 1, "n7")
        c.hline(16, 24, sh + 1 if u > 0.5 else sh, "n7")
        for x in (19, 23, 27):
            c.vline(x, 13, 15, "n4")
        c.rect(9, 15, 3, 6, "n6")
        c.rect(13, 16, 3, 5, "n5")
        c.rect(8, 20, 4, 2, "n8")
        c.rect(13, 20, 3, 2, "n7")
        c.hline(16, 31, 21, "n5")
        c.rect(31, 16, 3, 5, "n5")
        c.rect(32, 14, 2, 2, "n8")
        hy = sh - 5
        c.ellipse(9.0, hy + 2.5, 5.0, 4.5, "n6")
        c.hline(6, 10, hy - 1, "n7")
        c.rect(5, hy + 4, 5, 2, "n8")
        c.poly([(5, hy - 1), (6, hy - 4), (8, hy - 1)], "n6")
        c.poly([(10, hy - 1), (12, hy - 4), (13, hy - 1)], "n6")
        c.px(11, hy - 2, "n4")
        c.px(12, hy - 2, "n4")
        if pose.get("yawn", 0):
            c.rect(5, hy + 1, 3, 1, "n3")
            c.rect(4, hy + 4, 3, 3, "f2")
            c.px(4, hy + 4, "n8")
            c.px(6, hy + 4, "n8")
        else:
            c.rect(6, hy + 1, 2, 2, "l3")
            c.px(7, hy + 2, "n1")
            c.px(4, hy + 3, "n3")
            c.px(5, hy + 3, "n3")
    elif kind == "stretch":
        # The long stretch: forelegs out flat, chest down, rump and tail high.
        u = pose.get("u", 1.0)
        rump = int(round(12 - 6 * u))
        chest = 16
        c.poly([(8, chest - 2), (14, chest - 3), (27, rump), (31, rump + 2), (31, rump + 8), (22, 19), (9, 20)], "n6")
        for x in range(13, 28):
            y = int(round(chest - 3 + (rump - chest + 3) * (x - 13) / 14.0))
            c.px(x, y, "n7")
        for (x, dy) in ((17, 3), (21, 2), (25, 2)):
            y = int(round(chest - 3 + (rump - chest + 3) * (x - 13) / 14.0))
            c.vline(x, y + 1, y + 1 + dy, "n4")
        # Hind legs standing.
        c.rect(26, rump + 6, 3, 21 - rump - 6, "n6")
        c.rect(29, rump + 5, 3, 22 - rump - 5, "n5")
        c.rect(25, 20, 4, 2, "n8")
        c.rect(29, 20, 4, 2, "n7")
        # Forelegs out along the floor.
        c.rect(1, 19, 10, 2, "n6")
        c.rect(0, 20, 4, 2, "n8")
        c.hline(4, 10, 21, "n5")
        # Tail up in a crook.
        c.rect(31, rump - 5, 2, 7, "n5")
        c.rect(32, rump - 7, 2, 3, "n5")
        c.rect(33, rump - 8, 2, 2, "n8")
        # Head low between the paws, ears back.
        hy = 12
        c.ellipse(7.5, hy + 3.0, 4.5, 4.0, "n6")
        c.hline(5, 9, hy, "n7")
        c.rect(3, hy + 5, 4, 2, "n8")
        c.poly([(5, hy), (7, hy - 3), (8, hy)], "n6")
        c.poly([(9, hy), (12, hy - 2), (11, hy + 1)], "n6")
        c.rect(4, hy + 2, 3, 1, "n3")
    c.outline()
    return c


CAT_SLEEP = [{"kind": "curl", "lift": 0}, {"kind": "curl", "lift": 1}, {"kind": "curl", "lift": 1}, {"kind": "curl", "lift": 0}]
CAT_STRETCH = [
    {"kind": "curl", "lift": 0, "head": 1, "eye": 1},
    {"kind": "curl", "lift": 1, "head": 3, "eye": 1},
    {"kind": "sit", "u": 0.5},
    {"kind": "sit", "u": 1.0},
    {"kind": "stretch", "u": 0.6},
    {"kind": "stretch", "u": 1.0},
    {"kind": "stretch", "u": 1.0},
    {"kind": "sit", "u": 1.0, "yawn": 1},
    {"kind": "sit", "u": 0.5},
    {"kind": "curl", "lift": 0, "head": 2, "eye": 1},
]


# ----------------------------------------------------------------- trophies

def _plaque(veteran: bool) -> Canvas:
    """The mount (24 x 30): an oak shield with an Ink outline, a raised rim
    lit on its top lip by the hearth (Hearthlight H4) and on its left bevel,
    shaded on the right and foot, so it stands off the dark chimney at 1x.
    A Veteran's is gilt with an Ember ribbon under it (24 x 36)."""
    c = Canvas(24, 36 if veteran else 30)
    shape = [(2, 1), (21, 1), (22, 2), (22, 16), (20, 21), (16, 25), (12, 28), (11, 28), (7, 25), (3, 21), (1, 16), (1, 2)]
    rim, hi, lo = ("f5", "f6", "w4") if veteran else ("w3", "w4", "w2")
    c.poly(shape, rim)
    inner = Canvas(c.w, c.h)
    inner.poly([(4, 3), (19, 3), (20, 4), (20, 15), (18, 20), (15, 23), (12, 25), (11, 25), (8, 23), (5, 20), (3, 15), (3, 4)], "w2")
    c.blit(inner, 0, 0)
    # Bevel: lit top and left, shaded right and foot.
    c.hline(3, 20, 1, hi)
    c.vline(1, 2, 15, hi)
    c.vline(2, 2, 15, hi if veteran else rim)
    for (x, y) in ((22, 14), (22, 15), (21, 18), (20, 21), (18, 23), (16, 25), (14, 27)):
        c.px(x, y, lo)
        c.px(x - 1, y + 1, lo)
    if veteran:
        c.hline(4, 19, 3, "w3")
        c.vline(3, 4, 14, "w3")
    else:
        # The top lip catches the fire below: Hearthlight along the top
        # edge, brightest at the left corner.
        c.hline(2, 21, 1, "H4")
        c.hline(2, 8, 1, "H5")
        c.px(1, 2, "H4")
        c.px(1, 3, "H4")
        c.hline(4, 19, 3, "w1")
        c.vline(3, 4, 14, "w1")
        c.hline(7, 15, 23, "w1")
    if veteran:
        # The ribbon: two short swallow tails under the point.
        for (x0, x1) in ((6, 10), (13, 17)):
            c.rect(x0, 28, 5, 4, "f3")
            c.vline(x0, 28, 31, "f4")
            c.vline(x1, 28, 31, "f2")
            c.px(x0 + 2, 31, ".")
            c.px(x0 + 1, 31, "f3")
        c.rect(10, 26, 4, 4, "f4")
        c.rect(11, 27, 2, 2, "f6")
    c.outline()
    return c


def _keys() -> Canvas:
    """The Cellar Warden's ring of keys: two iron, one brass."""
    c = Canvas(24, 30)
    ring = Canvas(24, 30)
    ring.ellipse(12.0, 7.0, 4.5, 4.0, "n6")
    ring.ellipse(12.0, 7.0, 2.5, 2.0, "w3")
    ring.hline(10, 12, 3, "n8")
    ring.px(8, 5, "n7")
    ring.px(8, 6, "n7")
    ring.outline()

    def key(x0: int, x1: int, col: str, hi: str, lo: str, side: int) -> Canvas:
        k = Canvas(24, 30)
        # Bow (a loop on the ring), shaft, bit.
        k.rect(x0 - 1, 9, 4, 4, col)
        k.px(x0, 10, "w3")
        k.px(x0 + 1, 10, "w3")
        k.px(x0, 11, "w3")
        k.px(x0 + 1, 11, "w3")
        k.hline(x0 - 1, x0 + 2, 9, hi)
        for y in range(13, 23):
            x = int(round(x0 + (x1 - x0) * (y - 13) / 9.0))
            k.px(x, y, hi)
            k.px(x + 1, y, lo)
        xb = x1 + (2 if side > 0 else -2)
        k.rect(min(xb, x1), 19, 3, 1, col)
        k.rect(min(xb, x1), 21, 3, 2, col)
        k.outline()
        return k

    c.blit(key(8, 4, "n6", "n7", "n5", -1), 0, 0)
    c.blit(key(15, 18, "n5", "n6", "n4", 1), 0, 0)
    c.blit(key(11, 11, "f5", "f6", "w4", 1), 0, 1)
    c.blit(ring, 0, 0)
    return c


def _pie_tin_crown() -> Canvas:
    """The Rat King's crown: a pie tin cut into three even points (2, 1
    and 2 px at the tips), a blob of wax for a jewel, the band gnawed at
    one corner."""
    c = Canvas(24, 30)
    # Body: x 5 to 18; tips at x 5-6, 11-12 (the middle one comes to a
    # single pixel at 11 on top), 17-18.
    c.poly([(5, 19), (5, 6), (6, 6), (9, 12), (11, 5), (12, 5), (14, 12), (17, 6), (18, 6), (18, 19)], "n6")
    c.px(12, 5, ".")
    c.vline(5, 7, 18, "n8")
    c.vline(6, 9, 18, "n7")
    c.line(11, 6, 9, 11, "n8")
    c.vline(18, 7, 18, "n4")
    c.vline(17, 9, 18, "n5")
    c.line(12, 7, 14, 11, "n5")
    # The crimped rim of the tin, turned up as the band.
    c.rect(5, 15, 14, 4, "n5")
    c.hline(5, 18, 15, "n7")
    for x in (7, 10, 13, 16):
        c.vline(x, 16, 18, "n4")
    c.hline(5, 18, 19, "n4")
    c.vline(5, 15, 18, "n7")
    # Wax jewel.
    c.rect(11, 10, 2, 3, "f3")
    c.px(11, 10, "f4")
    c.px(12, 12, "f2")
    # Gnawed corner of the band.
    c.px(18, 19, ".")
    c.px(18, 18, ".")
    c.px(17, 19, ".")
    c.outline()
    return c


def _drowned_bell() -> Canvas:
    """The Drowned Choirmaster's hand bell, verdigris (the master Frost
    and Night greens, so the mount's Hearthlight lip is its one ramp)
    with weed on the handle."""
    c = Canvas(24, 30)
    c.rect(11, 3, 2, 6, "w3")
    c.vline(11, 3, 8, "w4")
    c.rect(10, 2, 4, 2, "w3")
    c.hline(10, 13, 2, "w5")
    rows = [
        "....hHHh....",
        "...hGGGGd...",
        "...HGGGgd...",
        "..hGGGGggd..",
        "..HGGGgggd..",
        ".hGGGGgggdd.",
        ".HGGGggggdd.",
        "hGGGGgggdddd",
        "dddddddddddd",
    ]
    c.stamp(6, 9, rows, {"H": "c6", "h": "c5", "G": "c5", "g": "c4", "d": "c3"})
    c.rect(6, 17, 12, 1, "c2")
    c.rect(11, 18, 2, 2, "n4")
    # Weed trailing off the handle.
    for (x, y) in ((14, 4), (15, 5), (15, 6), (16, 7), (16, 8), (17, 9), (17, 10)):
        c.px(x, y, "l2")
    c.px(16, 6, "l3")
    c.px(17, 8, "l3")
    c.outline()
    return c


def _snuffed_lantern() -> Canvas:
    """The Lantern-Keeper's lamp, out, on a stub of each of its three chains."""
    c = Canvas(24, 30)
    # Chains: one up, two to the sides.
    for y in (2, 4):
        c.rect(11, y, 2, 1, "n6")
    c.px(11, 3, "n5")
    c.px(12, 5, "n5")
    for (x, y) in ((6, 9), (5, 11), (4, 13)):
        c.rect(x, y, 2, 1, "n6")
        c.px(x, y + 1, "n5")
    for (x, y) in ((17, 9), (18, 11), (19, 13)):
        c.rect(x, y, 2, 1, "n5")
        c.px(x + 1, y + 1, "n4")
    # Cap, cage and foot.
    c.poly([(11, 6), (12, 6), (16, 9), (7, 9)], "n5")
    c.hline(8, 12, 8, "n6")
    c.rect(8, 10, 8, 9, "c1")
    c.rect(9, 10, 6, 9, "c2")
    c.vline(8, 10, 18, "n6")
    c.vline(15, 10, 18, "n4")
    c.vline(11, 10, 18, "n5")
    c.rect(7, 19, 10, 2, "n5")
    c.hline(7, 15, 19, "n6")
    # A crack in the glass and the last of the wick's glow.
    c.px(13, 11, "c5")
    c.px(13, 12, "c5")
    c.px(12, 13, "c5")
    c.px(13, 14, "c5")
    c.rect(12, 16, 2, 2, "f4")
    c.px(12, 16, "f5")
    c.outline()
    return c


def _champion_helm() -> Canvas:
    """The Croupier's Champion's helm with its Arcane plume."""
    c = Canvas(24, 30)
    c.ellipse(11.5, 12.0, 6.0, 6.5, "n6")
    c.rect(6, 12, 11, 8, "n6")
    c.vline(6, 9, 19, "n7")
    c.vline(7, 7, 12, "n7")
    c.hline(8, 12, 6, "n8")
    c.vline(16, 10, 19, "n4")
    c.vline(15, 9, 19, "n5")
    # Visor: a slit and breaths.
    c.rect(6, 12, 9, 2, "n1")
    c.rect(7, 15, 8, 5, "n5")
    c.vline(7, 15, 19, "n6")
    for x in (9, 11, 13):
        c.vline(x, 16, 18, "n3")
    c.rect(5, 20, 13, 1, "n4")
    c.px(5, 20, "n6")
    # Plume from the crown, falling back to the right.
    c.poly([(11, 6), (12, 2), (16, 1), (20, 3), (21, 8), (19, 9), (17, 5), (13, 6)], "a2")
    c.hline(13, 16, 2, "a3")
    c.px(12, 3, "a3")
    c.px(12, 4, "a3")
    c.vline(20, 5, 8, "a1")
    c.px(19, 4, "a1")
    c.outline()
    return c


def _dealers_hand() -> Canvas:
    """The Croupier's last hand: three cards fanned over a Gold chip."""
    c = Canvas(24, 30)
    back = Canvas(24, 30)
    back.poly([(4, 8), (9, 5), (13, 15), (8, 18)], "a1")
    back.line(5, 8, 9, 6, "a3")
    back.line(6, 10, 9, 16, "a2")
    back.outline()
    c.blit(back, 0, 0)
    mid = Canvas(24, 30)
    mid.rect(8, 4, 8, 13, "n8")
    mid.vline(15, 5, 16, "n7")
    mid.rect(11, 8, 2, 3, "n2")
    mid.rect(10, 9, 4, 1, "n2")
    mid.rect(9, 5, 1, 2, "n2")
    mid.outline()
    c.blit(mid, 0, 0)
    front = Canvas(24, 30)
    front.poly([(13, 6), (19, 8), (16, 19), (10, 17)], "n8")
    front.line(18, 9, 16, 18, "n7")
    front.rect(14, 11, 2, 2, "f3")
    front.rect(13, 10, 1, 2, "f3")
    front.rect(16, 10, 1, 2, "f3")
    front.px(14, 13, "f3")
    front.px(15, 13, "f3")
    front.rect(14, 8, 1, 1, "f3")
    front.outline()
    c.blit(front, 0, 0)
    chip = Canvas(24, 30)
    chip.ellipse(11.0, 21.5, 4.0, 2.5, "f5")
    chip.hline(8, 11, 20, "f6")
    chip.hline(9, 13, 23, "w4")
    chip.rect(10, 21, 2, 1, "a2")
    chip.outline()
    c.blit(chip, 0, 0)
    return c


TROPHIES = {
    "cellar_warden": _keys,
    "rat_king": _pie_tin_crown,
    "drowned_choirmaster": _drowned_bell,
    "lantern_keeper": _snuffed_lantern,
    "croupiers_champion": _champion_helm,
    "croupier": _dealers_hand,
}


def trophy(boss: str, veteran: bool) -> Canvas:
    c = _plaque(veteran)
    c.blit(TROPHIES[boss](), 0, 1)
    return c


# -------------------------------------------------------------------- output

def build() -> dict[str, Canvas]:
    out: dict[str, Canvas] = {
        "prop_upg-sconce-dead_15x26": sconce(False),
        "prop_upg-sconce-lit_15x26": sconce(True),
        "prop_upg-window-cracked_51x48": window_cracked(),
        "prop_upg-window-mended_51x48": window_mended(),
        "prop_upg-hearth-rug_120x22": rug(),
        "prop_upg-bar-stool_28x37": stool(),
        "prop_upg-bar-polish_206x7": bar_polish(),
        "prop_upg-bar-cask_24x23": bar_cask(),
        "prop_upg-larder_48x42": larder(),
        "prop_upg-tip-stool_22x34": tip_stool(),
        "prop_upg-notice-board_68x48": notice_board(),
        "prop_upg-beam-broken_66x34": beam(False),
        "prop_upg-beam-mended_66x34": beam(True),
        "prop_upg-bucket_20x17": bucket(),
        "prop_upg-bunting_96x30": bunting(),
        "prop_upg-bunting_76x30": bunting(76, 6, 7),
        "prop_upg-cat_sleep_strip04": strip([_cat(p) for p in CAT_SLEEP]),
        "prop_upg-cat_stretch_strip10": strip([_cat(p) for p in CAT_STRETCH]),
    }
    for boss in TROPHIES:
        out["prop_trophy-%s_24x30" % boss] = trophy(boss, False)
        out["prop_trophy-%s-veteran_24x36" % boss] = trophy(boss, True)
    return out


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    for name, c in build().items():
        path = os.path.join(OUT, name + ".png")
        c.image().save(path)
        print("wrote", os.path.relpath(path, ROOT), c.w, c.h)


if __name__ == "__main__":
    main()
