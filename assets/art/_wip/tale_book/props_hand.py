"""Hand-drawn tavern props, round 2 (critics asked for hand-placed pixels
in place of the pixelised previews for these three).

* prop_ysolde-table_55x40.png: Ysolde's round fortune table under a Velvet
  cloth (V ramp), her Fortune die and a candle (the flame is drawn live at
  TABLE_WICK = (12, 1) by tavern_props.gd).
* prop_ghost-table_53x37.png: the table kept for the dead: two tankards,
  one full and untouched under a cold Frost sheen, a pulled-out stool.
* prop_founder-portrait_39x54.png: Edric Vell in a gilt frame (H ramp).

All lit from the top (art bible 4.6), Ink outline, master palette plus
the one ramp named. Run from the repo root:
python3 assets/art/_wip/tale_book/props_hand.py
"""
from __future__ import annotations

import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "assets", "art", "scenes", "_src"))
from px import Canvas  # noqa: E402

OUT = os.path.join(ROOT, "assets", "art", "props", "tavern")


def ysolde_table() -> Canvas:
    c = Canvas(55, 40)
    # Pedestal under the cloth: a 3 px oak post and a cross foot.
    c.rect(26, 29, 3, 7, "w2")
    c.vline(26, 29, 35, "w3")
    c.rect(18, 36, 19, 2, "w2")
    c.hline(18, 36, 36, "w3")
    c.rect(16, 38, 4, 1, "w1")
    c.rect(35, 38, 4, 1, "w1")
    c.rect(26, 38, 3, 1, "w1")
    # Cloth: top plane (lit), hanging skirt with folds, scalloped hem.
    c.ellipse(27.5, 11.5, 25.5, 4.5, "V4")
    c.hline(6, 48, 8, "V5")
    c.hline(10, 44, 7, "V5")
    skirt_top = 12
    for x in range(2, 53):
        # The skirt flares a little towards the hem.
        d = abs(x - 27) / 25.0
        bottom = 28 + (1 if x % 6 in (2, 3) else 0) - (1 if d > 0.92 else 0)
        c.vline(x, skirt_top, bottom, "V3")
    # Folds: shadowed troughs (V2) with a lit crest (V4) beside each.
    # Folds of different length and width, gathered where the cloth falls
    # off the round top; a lit crest beside each on the lit (left) half.
    for fx, top, wid in ((5, 19, 1), (9, 15, 2), (16, 20, 1), (22, 16, 2), (29, 21, 1), (35, 15, 2), (42, 18, 1), (48, 14, 2)):
        for k in range(wid):
            c.vline(fx + k, top + k * 3, 29, "V2")
        if fx < 30:
            c.vline(fx - 1, top + 2, 27, "V4")
        # The fold bends the hem: a notch where it meets the fringe.
        c.px(fx, 29, "V2")
    # Under the table edge the cloth turns away from the light.
    c.hline(3, 52, 12, "V2")
    c.hline(2, 53, 13, "V3")
    # Gold fringe along the hem, one tassel every third pixel.
    for x in range(3, 52):
        y = 29 + (1 if x % 6 in (2, 3) else 0)
        if x % 3 == 0:
            c.px(x, y, "f5")
            c.px(x, y + 1, "f4")
    # The candle: a brass dish, a Candle stub with a lit left side.
    c.rect(9, 8, 7, 2, "w3")
    c.hline(9, 15, 8, "f5")
    c.rect(11, 2, 3, 6, "n7")
    c.vline(11, 2, 7, "n8")
    c.px(12, 1, "n2")
    c.px(13, 3, "n6")
    # The Fortune die: a Velvet cube, Spark-lit top face, Gold pips.
    c.rect(24, 3, 7, 3, "V5")
    c.rect(24, 6, 7, 4, "V3")
    c.vline(30, 6, 9, "V2")
    c.px(27, 4, "f6")
    c.px(25, 7, "f5")
    c.px(28, 8, "f5")
    c.px(26, 8, "f5")
    # Her deck, face down, a little left of the die's shadow.
    c.rect(37, 6, 8, 3, "V2")
    c.hline(37, 44, 5, "f5")
    c.hline(37, 44, 6, "V4")
    c.px(40, 7, "f5")
    c.outline()
    return c


def ghost_table() -> Canvas:
    c = Canvas(53, 30)
    # Top: lit edge (W5), plank face (W4), front (W3), underside (W2).
    c.hline(3, 49, 9, "w5")
    c.rect(2, 10, 49, 2, "w4")
    c.px(14, 10, "w3"); c.px(15, 10, "w3"); c.px(33, 11, "w3"); c.px(34, 11, "w3")
    c.rect(2, 12, 49, 2, "w3")
    c.hline(3, 49, 14, "w2")
    # Legs and a stretcher.
    for lx in (5, 45):
        c.rect(lx, 15, 3, 14, "w3")
        c.vline(lx, 15, 28, "w4")
        c.vline(lx + 2, 15, 28, "w2")
    c.rect(8, 22, 37, 2, "w2")
    c.hline(8, 44, 22, "w3")
    # The living drinker's tankard, half drunk, on the left.
    c.rect(10, 2, 6, 7, "n5")
    c.vline(10, 2, 8, "n6")
    c.vline(15, 3, 8, "n4")
    c.hline(10, 15, 2, "n7")
    c.rect(16, 4, 2, 3, "n4")
    c.hline(10, 15, 5, "n3")
    # The dead man's tankard: full to the brim, a head of froth, and a
    # Frost sheen where no hand has warmed it.
    c.rect(34, 2, 6, 7, "n5")
    c.vline(34, 2, 8, "c5")
    c.vline(35, 3, 7, "c6")
    c.vline(39, 3, 8, "n4")
    c.hline(34, 39, 1, "n8")
    c.hline(35, 38, 0, "n8")
    c.rect(32, 4, 2, 3, "n4")
    # His breath, or what is left of it: a cold curl of Frost rising off
    # the untouched ale.
    # A coin left for him beside it.
    c.rect(42, 7, 3, 2, "f5")
    c.px(42, 7, "f6")
    c.outline()
    # Room above for his breath, or what is left of it: a cold curl of
    # Frost rising off the untouched ale (no outline: it is not solid).
    out = Canvas(53, 37)
    out.blit(c, 0, 7)
    for (x, y, col) in ((36, 6, "c5"), (37, 5, "c6"), (38, 4, "c5"), (38, 3, "c5"),
                        (37, 2, "c6"), (36, 1, "c5"), (36, 0, "c5"), (35, 5, "c5")):
        out.px(x, y, col)
    return out


def portrait() -> Canvas:
    c = Canvas(39, 54)
    # Gilt frame: Gold lip lit along the top and left, shaded right and
    # bottom, a carved knot at each corner.
    c.rect(0, 0, 39, 54, "n1")
    c.rect(1, 1, 37, 52, "H2")
    c.rect(2, 2, 35, 50, "H3")
    c.hline(2, 36, 2, "H4")
    c.vline(2, 2, 50, "H4")
    c.hline(3, 36, 51, "H2")
    c.vline(36, 3, 51, "H2")
    c.rect(4, 4, 31, 46, "H2")
    c.rect(5, 5, 29, 44, "n2")
    for (x, y) in ((2, 2), (34, 2), (2, 49), (34, 49)):
        c.rect(x, y, 3, 3, "H3")
        c.px(x + 1, y + 1, "H4" if y < 10 else "H2")
    # Background: Umbra wall, lamp-warm towards the top.
    c.rect(5, 5, 29, 20, "n3")
    c.rect(5, 5, 29, 8, "w1")
    # Shoulders: a Char coat with a Dark oak lit ridge.
    c.poly([(7, 48), (9, 39), (14, 35), (25, 35), (30, 39), (32, 48)], "w1")
    c.poly([(9, 40), (14, 36), (16, 36), (12, 41)], "w2")
    c.poly([(24, 36), (25, 36), (29, 40), (27, 41)], "w2")
    # Collar: Bone cravat.
    c.poly([(16, 35), (23, 35), (21, 41), (19, 42), (18, 41)], "n7")
    c.vline(19, 36, 41, "n6")
    # Head: Tan face lit from the top-left, Honey forehead and nose,
    # Dark oak under the brow and jaw, a grey beard.
    c.ellipse(19.5, 24.0, 6.5, 8.5, "w4")
    c.ellipse(19.5, 19.5, 5.0, 3.0, "w5")
    c.vline(13, 24, 27, "w3")
    c.vline(25, 24, 27, "w3")
    c.hline(15, 23, 15, "n6")
    c.hline(14, 24, 16, "n6")
    c.vline(13, 17, 23, "n6")
    c.vline(26, 17, 23, "n5")
    c.hline(16, 18, 22, "w2")
    c.hline(21, 23, 22, "w2")
    c.px(17, 22, "n1")
    c.px(22, 22, "n1")
    c.vline(19, 21, 26, "w5")
    c.px(20, 26, "w3")
    # Beard: Pewter, Bone where lit.
    c.poly([(14, 27), (25, 27), (24, 31), (21, 34), (18, 34), (15, 31)], "n6")
    c.hline(16, 23, 27, "n7")
    c.hline(18, 21, 28, "w2")
    c.vline(25, 25, 30, "w3")
    # The deed in his hand, sealed in Blood.
    c.rect(22, 42, 7, 5, "w6")
    c.hline(22, 28, 42, "n8")
    c.hline(23, 27, 44, "w4")
    c.rect(26, 45, 2, 2, "f2")
    c.rect(20, 43, 2, 3, "w4")
    c.outline()
    return c


def save(c: Canvas, name: str) -> None:
    path = os.path.join(OUT, name)
    c.image().save(path)
    print("wrote", os.path.relpath(path, ROOT))


def main() -> None:
    save(ysolde_table(), "prop_ysolde-table_55x40.png")
    save(ghost_table(), "prop_ghost-table_53x37.png")
    save(portrait(), "prop_founder-portrait_39x54.png")


if __name__ == "__main__":
    main()
