"""The Croupier (Final Hand): splash figure, 128 x 120.

The House itself (enemies.md: Dice, Cards, Wheel, Last Wager), drawn to the
in-game sheet: a tall velvet top hat with a gold band and a card tucked in
it, a white porcelain mask with black sockets, one ember eye and a painted
red grin, a high flared collar, gold epaulettes, a red bow tie over a honey
waistcoat, and a white-gloved hand raised under the spectral d20 of the Last
Wager. Dominant trait: the hat, the grin and the die. Arcane (master
palette) is the die's light.

The head is sculpted (kit relief helpers): a skull turned three-quarters to
the lettering with brow, sockets, nose wedge, cheekbones and chin, lit from
the top left so the brim's shadow and the nose's shadow fall across it.
"""
from __future__ import annotations

import math

import numpy as np

from kit import Bust, ball, bump, dome, ridge, slope

RIM = "V6"
ACCENT = "V"


def build(variant: str = "base"):
    b = Bust()
    c = b.c
    coat = ["V1", "V2", "V3", "V4", "V5"]
    collar = ["V1", "V2", "V3", "V4", "V5"]
    lining = ["V1", "V1", "V2", "V3"]
    vest = ["W1", "W2", "W3", "W4", "W5"]
    bone = ["N5", "N6", "N7", "N8", "N8"]
    gold = ["W3", "F4", "F5", "F5", "F6"]
    glove = ["N5", "N6", "N7", "N8"]
    hat = ["V1", "V2", "V3", "V4", "V5"]

    # --- the flared collar: two tall wings behind the head, dark lining between
    b.add(c.poly([(34, 86), (40, 50), (92, 50), (98, 86)]), lining, bulge=3, rim=False, line="V1")
    for s, tip in ((-1, (22, 34)), (1, (106, 40))):
        cx = 65 + s * 30
        wing = c.poly([(cx + s * 12, 90), tip, (cx - s * 8, 60), (cx - s * 16, 76), (cx - s * 14, 92)])
        z = dome(wing, 9, 5) + slope(c, -0.20 * s, 0.10) + ridge(c, tip, (cx - s * 2, 88), 4, 2.5, 7, 0.5)
        b.add(wing, collar, z=z, cast=4, lit=0.06 if s < 0 else -0.06, rim=s < 0)
        # the wing's turned edge catches the light
        b.over(c.line(tip, (cx - s * 8, 60), 1.0) & wing, "V5" if s < 0 else "V4")

    # --- coat, shoulders, waistcoat
    body = c.poly([(0, 119), (4, 98), (14, 86), (36, 78), (94, 78), (112, 88), (120, 100), (124, 119)])
    zb = (dome(body, 14, 9) + ball(c, 22, 96, 26, 20, 5) + ball(c, 102, 98, 24, 20, 4)
          + ridge(c, (30, 92), (20, 121), 3, -2.2) + ridge(c, (12, 100), (6, 121), 2.5, -1.6)
          + ridge(c, (96, 96), (104, 121), 3, -2.0) + ridge(c, (40, 88), (38, 121), 2.5, 1.4))
    b.add(body, coat, z=zb, lit=-0.04)
    vest_m = c.poly([(54, 80), (78, 80), (86, 119), (46, 119)])
    b.add(vest_m, vest, z=dome(vest_m, 8, 3) + ridge(c, (66, 82), (66, 119), 3, -1.2) + slope(c, 0, -0.03), cast=3)
    for y in (96, 106, 116):
        b.dots([(65, y), (66, y), (65, y + 1), (66, y + 1)], "F5")
        b.dots([(65, y)], "F6")
    # lapels: two long folded planes with a lit edge
    for s in (-1, 1):
        cx = 66 + s * 14
        lap = c.poly([(cx - s * 2, 78), (cx + s * 12, 80), (cx + s * 8, 104), (cx - s * 8, 119), (cx - s * 12, 119)])
        b.add(lap, collar, z=dome(lap, 5, 3) + slope(c, -0.15 * s, 0.0), cast=3, lit=0.05 if s < 0 else -0.1)
        b.over(c.line((cx + s * 12, 81), (cx + s * 8, 104), 1.0) & lap, "V5" if s < 0 else "V3")
    # epaulettes: gold boards with a fringe
    for cx, cy, rx in ((20, 88, 16), (104, 91, 13)):
        board = c.ellipse(cx, cy, rx, 6)
        b.add(board, gold, z=ball(c, cx, cy, rx, 6, 4), line="W3", cast=3)
        for k in range(-rx + 2, rx - 2, 3):
            fr = c.rect(cx + k, cy + 3, cx + k + 2, cy + 10)
            b.add(fr, ["W3", "F4", "F5", "F5"], bulge=1, line="W3", cast=0, rim=False, clean=False)

    shirt = c.poly([(58, 80), (74, 80), (71, 92), (66, 96), (61, 92)])
    b.add(shirt, ["N5", "N6", "N7", "N8"], z=dome(shirt, 5, 3) + ridge(c, (66, 80), (66, 96), 2, -1), cast=3, rim=False)
    # --- neck and the red bow tie
    b.add(c.capsule((66, 66), (66, 80), 5.0), ["N3", "N4", "N5", "N6"], bulge=3, lit=-0.2)
    for s in (-1, 1):
        bow = c.poly([(66, 79), (66 + s * 11, 73), (66 + s * 12, 86), (66, 83)])
        b.add(bow, ["F1", "F2", "F3", "F4"], z=dome(bow, 4, 3) + slope(c, 0.12 * s, 0), cast=2, rim=False)
    b.add(c.rect(63, 77, 69, 85), ["F1", "F2", "F3", "F4"], bulge=2, cast=1, rim=False)

    # --- the mask: a porcelain skull turned three-quarters right
    head = c.ellipse(66, 50, 16, 19) | c.poly([(51, 54), (82, 54), (79, 65), (71, 74), (64, 74), (55, 66)])
    head &= c.X < 83
    z = (ball(c, 64, 51, 19, 25, 14)
         + ridge(c, (54, 42), (80, 41), 4.0, 2.4)               # brow
         + bump(c, 59, 47, 4.5, 2.8, -4.0) + bump(c, 75, 46, 3.4, 2.6, -3.6)   # sockets
         + ridge(c, (69, 43), (72, 57), 2.2, 3.0, 3.4, 5.5)      # nose wedge
         + bump(c, 56, 55, 4.5, 3.0, 2.6) + bump(c, 79, 54, 2.6, 3.0, 1.8)     # cheekbones
         + bump(c, 57, 63, 3.0, 4.0, -2.4) + bump(c, 78, 62, 2.2, 3.5, -1.6)   # hollow cheeks
         + bump(c, 68, 63, 8.0, 3.0, 1.8)                        # the grin's mound
         + bump(c, 68, 71, 4.5, 2.6, 3.0))                       # chin
    b.add(head, bone, z=z, th=(0.22, 0.42, 0.62, 0.99), shade=0.55, cast=4, lit=0.04)
    # sockets: black almonds under the brow, one ember alive in each
    b.over(c.poly([(53, 45), (58, 44), (64, 47), (62, 50), (56, 49)]) | c.poly([(72, 46), (77, 43), (81, 44), (80, 48), (75, 49)]),
           "N1")
    b.dots([(58, 47), (59, 47), (59, 48), (76, 46), (77, 46), (77, 47)], "F4")
    b.dots([(59, 47), (77, 46)], "F6")
    # the painted diamond under the near eye
    b.dots([(57, 52), (56, 53), (57, 53), (58, 53), (57, 54), (57, 51), (57, 55)], "V4")
    # nostril and the shadow under the nose tip
    b.dots([(70, 59), (71, 59), (74, 58)], "N4")
    # the grin: a wide red crescent, a dark mouth and a row of teeth in it
    grin = c.poly([(55, 60), (60, 63), (68, 64), (76, 62), (81, 58), (79, 64), (74, 68), (66, 69), (59, 67)])
    b.over(grin, "F3")
    b.over(c.poly([(58, 62), (62, 64), (68, 65), (75, 64), (79, 61), (77, 64), (73, 67), (66, 68), (60, 66)]), "N1")
    teeth = c.poly([(60, 64), (68, 65), (76, 63), (75, 65), (68, 66), (61, 65)])
    b.over(teeth, "N8")
    b.dots([(63, 65), (66, 65), (69, 65), (72, 65)], "N5")
    b.dots([(54, 59), (53, 58), (82, 57), (82, 56)], "F2")
    b.dots([(56, 61), (57, 62), (79, 60)], "F4")

    # --- oiled hair at the temples, then the hat
    b.add((c.ellipse(64, 40, 17, 9) & (c.Y < 42) & (c.X < 56)) | c.poly([(50, 40), (55, 40), (53, 52), (50, 50)]),
          ["N1", "N2", "N3", "N4"], bulge=3, cast=0)
    tilt = -7.0
    piv = (64, 34)

    def tp(x, y):
        a = math.radians(tilt)
        dx, dy = x - piv[0], y - piv[1]
        return (piv[0] + dx * math.cos(a) - dy * math.sin(a), piv[1] + dx * math.sin(a) + dy * math.cos(a))

    # crown: waisted above the band, flaring to the top, a dented lid
    crown = c.poly([tp(47, 32), tp(49, 18), tp(45, 2), tp(85, 0), tp(81, 18), tp(83, 32)])
    X, Y = c.X.astype(float), c.Y.astype(float)
    a = math.radians(tilt)
    u = (X - piv[0]) * math.cos(a) + (Y - piv[1]) * math.sin(a)   # across the hat
    zc = 16.0 * np.sqrt(np.clip(1.0 - (u / 21.0) ** 2, 0.0, 1.0)) + slope(c, 0, 0.05)
    b.add(crown, hat, z=zc, th=(0.20, 0.42, 0.66, 0.90), cast=0, smooth=0.6)
    lid = c.ellipse(*tp(65, 1.5), 20, 3.2, rot=tilt)
    b.add(lid, ["V2", "V3", "V4", "V5"], bulge=2.2, cast=0, lit=0.1)
    band = c.poly([tp(48, 22), tp(82, 22), tp(83, 30), tp(47, 30)])
    b.add(band & crown, gold, z=zc * 1.0, th=(0.20, 0.42, 0.66, 0.90), line="W3", cast=0, smooth=0.6, rim=False)
    # the card in the band
    card = c.poly([tp(70, 8), tp(80, 10), tp(77, 27), tp(67, 25)])
    b.add(card, ["N6", "N7", "N8", "N8"], bulge=2, line="N5", cast=2, rim=False)
    px, py = tp(74, 17)
    b.dots([(px, py - 1), (px - 1, py), (px, py), (px + 1, py), (px, py + 1), (px, py + 2)], "F3")
    brim = c.ellipse(*tp(65, 33), 31, 5.2, rot=tilt)
    zbr = ball(c, *tp(65, 33), 31, 5.2, 4, rot=tilt) + slope(c, -0.05, 0)
    b.add(brim, hat, z=zbr, th=(0.22, 0.44, 0.66, 0.88), cast=5, lit=0.08)

    # --- the raised hand: sleeve, gold cuff, glove with long fingers
    arm = c.capsule((116, 122), (109, 88), 12, 7)
    b.add(arm, coat, z=ridge(c, (116, 122), (109, 88), 12, 9, 7, 6), cast=5, rim=False)
    b.add(c.capsule((102, 86), (116, 85), 3.2), gold, bulge=2.5, line="W3", cast=2)
    palm = c.ellipse(109, 76, 7.5, 6.5)
    zh = ball(c, 109, 76, 7.5, 6.5, 4)
    hand = palm.copy()
    for x1, y1, x0, r in ((97, 61, 103, 1.9), (104, 55, 107, 2.0), (112, 55, 111, 2.0), (119, 60, 114, 1.8)):
        f = c.capsule((x0, 73), (x1, y1), r, r - 0.5)
        hand |= f
        zh = np.maximum(zh, ridge(c, (x0, 73), (x1, y1), r + 0.6, 2.6, r, 2.0))
    th_ = c.capsule((103, 78), (95, 73), 2.0, 1.5)
    hand |= th_
    zh = np.maximum(zh, ridge(c, (103, 78), (95, 73), 2.6, 2.6, 2.0, 2.0))
    b.add(hand, glove, z=zh, th=(0.30, 0.56, 0.84), cast=2, clean=False, smooth=0.5, rim=False)
    b.dots([(105, 70), (105, 71), (109, 69), (109, 70), (113, 70), (113, 71)], "N5")

    # --- the spectral d20 over the palm
    cx, cy, r = 108, 28, 17
    hexa = [(cx + r * math.cos(math.radians(a_)), cy + r * math.sin(math.radians(a_))) for a_ in range(-90, 270, 60)]
    die = c.poly(hexa)
    b.add(die, ["A1", "A2", "A2", "A3"], bulge=4, line="A1", rim=False)
    tri = [(cx, cy - 9), (cx + 9, cy + 6), (cx - 9, cy + 6)]
    b.add(c.poly(tri), ["A2", "A3", "A3", "A3"], bulge=2, line="A1", rim=False, cast=0)
    b.add(c.poly([hexa[5], hexa[0], tri[0]]), ["A2", "A3", "A3", "A3"], flat=True, line="A1", rim=False, cast=0)
    b.add(c.poly([hexa[2], hexa[3], tri[1]]) | c.poly([hexa[3], tri[1], tri[2]]), ["A1", "A1", "A1", "A2"], flat=True,
          line="A1", rim=False, cast=0)
    for (x0, y0), (x1, y1) in ((tri[0], hexa[0]), (tri[1], hexa[2]), (tri[2], hexa[4]), (tri[0], hexa[1]), (tri[0], hexa[5]),
                               (tri[1], hexa[1]), (tri[1], hexa[3]), (tri[2], hexa[3]), (tri[2], hexa[5])):
        b.over(c.line((x0, y0), (x1, y1), 1.0) & die, "A1")
    two = [(0, 0), (1, 0), (2, 0), (2, 1), (0, 2), (1, 2), (2, 2), (0, 3), (0, 4), (1, 4), (2, 4)]
    zero = [(0, 0), (1, 0), (2, 0), (0, 1), (2, 1), (0, 2), (2, 2), (0, 3), (2, 3), (0, 4), (1, 4), (2, 4)]
    b.dots([(cx - 4 + x, cy - 1 + y) for x, y in two] + [(cx + 1 + x, cy - 1 + y) for x, y in zero], "N8")
    for x, y in ((87, 44), (125, 48), (126, 12)):
        b.dots([(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], "A3", post=True)
    b.dots([(87, 44), (125, 48)], "N8", post=True)
    return b.render(rim_key=RIM, rim_y=84, rim_side_y=52, shadow_cut=(1.0, 0.62, 158.0))
