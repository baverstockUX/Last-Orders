"""The Drowned Choirmaster and its two Veteran forms (splash figures).

A drowned cantor still conducting (enemies.md), drawn to the in-game sheet:
a smooth pale drowned face deep in a tall teal cowl whose tail hangs to a
bobble, heavy lids over Ember eyes, the mouth open on the note, a beard of
weed, a grey stole down a starred robe, and the baton arm thrown up out of
the card. Dominant trait: the tall cowl, the singing mouth and the baton.

The Veteran forms fight as this same figure under a tint, so their cards
keep the costume and change the colour treatment and one emblem only:
tidal_choirmaster: the same teal robes; a wave rising up them.
bellwether: the same teal robes; a grey hand bell where the baton was.
"""
from __future__ import annotations

import numpy as np

from kit import Bust, ball, bump, dome, face, ridge, slope, strand

RIM = "T6"
ACCENT = "T"


def build(variant: str = "base"):
    b = Bust()
    c = b.c
    tidal = variant == "tidal_choirmaster"
    bell = variant == "bellwether"
    robe = ["T1", "T2", "T3", "T4", "T5"]
    stole = ["N3", "N4", "N5", "N6", "N7"]
    skin = ["C2", "C3", "C4", "C5", "C6"]
    weed = ["L1", "L2", "L3", "L3"]
    fleck = "T6"
    # The Veteran forms fight as the base sprite, so both keep its teal cowl, robe and
    # grey stole; only the prop differs (the wave for the Tidal, the grey hand bell for
    # the Bellwether).

    def arm():
        # --- the baton arm, thrown up behind the cowl: a bell sleeve, a thin hand
        off = 0
        sl = c.poly([(4 + off, 110), (10 + off, 52), (30 + off, 50), (44 + off, 110)])
        zs = dome(sl, 9, 6) + ridge(c, (16 + off, 56), (12 + off, 110), 3, -1.8) + ridge(c, (26 + off, 54), (34 + off, 110), 3, 1.6)
        b.add(sl, robe, z=zs, lit=-0.08)
        cuff = c.capsule((9 + off, 53), (31 + off, 51), 3.0)
        b.add(cuff, robe, z=ridge(c, (9 + off, 53), (31 + off, 51), 3.4, 3), cast=3, lit=0.08)
        hx = 20 + off
        hand_t = ["C3", "C4", "C5", "C6"]
        if bell:
            b.add(c.capsule((hx, 22), (hx, 37), 2.2), ["W1", "W2", "W3", "W4"], bulge=2, cast=0)
            fist_ = c.ellipse(hx, 29, 7, 5)
            b.add(fist_, hand_t, z=ball(c, hx, 30, 7, 5, 4), cast=0)
            b.over((c.rect(hx - 6, 27, hx + 6, 27) | c.rect(hx - 6, 30, hx + 6, 30)) & fist_, hand_t[0])
            bell_m = c.poly([(hx - 3, 36), (hx + 3, 36), (hx + 8, 39), (hx + 10, 45), (hx + 11, 52), (hx + 13, 57), (hx + 17, 61),
                             (hx - 17, 61), (hx - 13, 57), (hx - 11, 52), (hx - 10, 45), (hx - 8, 39)])
            X = c.X.astype(float)
            zb_ = 10 * np.sqrt(np.clip(1 - ((X - hx) / 17.0) ** 2, 0, 1))
            b.add(bell_m, ["N3", "N4", "N5", "N6", "N7"], z=zb_, th=(0.2, 0.42, 0.66, 0.9), rim=False)
            b.add(c.rect(hx - 17, 60, hx + 17, 63), ["N3", "N4", "N5", "N6"], bulge=2, cast=1, rim=False)
            b.over(c.rect(hx - 12, 54, hx + 12, 54) & bell_m, "N3")
            b.over((c.rect(hx - 6, 40, hx - 5, 52) | c.rect(hx - 8, 55, hx - 6, 59)) & bell_m, "N8")
            b.add(c.ellipse(hx, 66, 3.5, 3.5), ["N3", "N4", "N5", "N6"], bulge=2, clean=False, rim=False)
        else:
            b.add(c.capsule((hx, 50), (hx, 40), 3.5), hand_t, bulge=3)
            b.add(c.ellipse(hx, 37, 6, 6), hand_t, z=ball(c, hx, 37, 6, 6, 4))
            b.over(c.rect(hx - 5, 36, hx + 6, 36) | c.rect(hx - 4, 39, hx + 5, 39), hand_t[0])
            b.add(c.capsule((hx - 2, 40), (hx + 26, 3), 1.7, 1.0), ["T4", "T5", "T6", "T6"],
                  bulge=1, clean=False)
            b.dots([(hx + 26, 2), (hx + 27, 2), (hx + 26, 1), (hx + 27, 1)], "N8", post=True)

    if not bell:
        arm()

    # --- robe: sloping shoulders, deep folds either side of the stole
    body = c.poly([(4, 119), (10, 96), (20, 84), (40, 74), (96, 76), (110, 86), (118, 100), (120, 119)])
    zb = (dome(body, 14, 9) + ball(c, 28, 94, 24, 18, 5) + ball(c, 102, 98, 20, 18, 4)
          + ridge(c, (38, 84), (28, 121), 3.5, -2.6) + ridge(c, (22, 96), (14, 121), 3, -2.0)
          + ridge(c, (48, 82), (44, 121), 3, 1.6) + ridge(c, (98, 90), (106, 121), 3.5, -2.4)
          + ridge(c, (90, 84), (94, 121), 3, 1.4))
    b.add(body, robe, z=zb, lit=-0.02)
    st = c.poly([(58, 78), (82, 78), (88, 119), (54, 119)])
    zst = (dome(st, 8, 3) + ridge(c, (62, 86), (80, 90), 4, -1.6) + ridge(c, (58, 102), (84, 106), 4, -1.6)
           + ridge(c, (70, 80), (72, 119), 4, 1.4))
    b.add(st, stole, z=zst, cast=4, lit=-0.02)
    b.over(c.line((58, 79), (54, 119), 1.0) | c.line((82, 79), (88, 119), 1.0), stole[0])
    for x, y in ((30, 106), (42, 96), (102, 108), (18, 112), (108, 114), (96, 90)):
        b.dots([(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], fleck)

    if tidal:
        # the tide rising up the robe: a dark swell, lit crests, foam caps
        X, Y = c.X.astype(float), c.Y.astype(float)
        crest = 104 + 4 * np.sin((X + Y * 0.3) / 6.5) - (X - 60) * 0.03
        b.over(Y > crest + 3, "C2")
        b.over((Y > crest) & (Y <= crest + 3), "C5")
        b.over((Y > crest) & (Y <= crest + 1.2), "C6")
        for k in range(4):
            x = 14 + k * 41 / 1.0 * 0.66 + 6
            y = 100 + (k % 2) * 2
            b.over(c.ellipse(x, y, 4, 2.6), "N8")
            b.over(c.ellipse(x + 1, y + 1.4, 3, 1.4), "C6")
        b.over((Y > crest + 8) & (((X * 0.5 + Y) % 9) < 1.5), "C3")

    # --- cowl with its hanging tail and bobble, the dark mouth, the face
    tail = c.chain([(40, 20), (30, 34), (28, 52), (32, 66)], [9, 7, 5, 3.5])
    b.add(tail, robe, z=dome(tail, 7, 5), lit=-0.06)
    b.add(c.ellipse(33, 71, 5.5, 5.5), robe, z=ball(c, 33, 71, 5.5, 5.5, 5), cast=2, lit=0.08)
    cowl = c.ellipse(62, 44, 32, 44) & (c.Y < 84)
    zc = dome(cowl, 16, 11) + ridge(c, (44, 14), (36, 70), 5, -1.6) + ridge(c, (56, 4), (48, 40), 5, 1.6)
    b.add(cowl, robe, z=zc)
    b.add(c.ellipse(72, 50, 21, 31) & (c.Y < 82), ["T1", "T1", "T1", "T2"],
          bulge=3, line="N1", rim=False)
    head, z, P = face(c, 74, 52, 0.94, 1.0, brow=2.6, socket=3.4, nose=5.0, cheek=2.2, hollow=2.8, mouth=1.0, chin=2.4)
    b.add(head, skin, z=z, th=(0.24, 0.46, 0.66, 0.88), shade=0.55, cast=6, lit=0.0, rim=False)
    if tidal or bell:
        # one more plane on the face: the far cheek and the jaw turn from the light
        b.over(head & c.poly([P(8, 1), P(17, -2), P(17, 14), P(9, 22), P(6, 20), P(10, 10)]), skin[1])
        b.over(head & c.poly([P(-12, 8), P(-6, 10), P(-3, 18), P(-2, 23), P(-11, 16)]), skin[1])
        b.over(head & c.ellipse(*P(-9, 3), 4.0, 2.4, rot=-10), skin[3])
    # heavy lids over sockets, the eyes still lit
    b.over(c.poly([P(-13, -7), P(-6, -8), P(-1, -5), P(-3, -2), P(-11, -3)]) | c.poly([P(5, -6), P(10, -8), P(15, -7), P(14, -4), P(8, -3)]),
           "C1")
    b.dots([P(-8, -5), P(-7, -5), P(-6, -5), P(-7, -4), P(9, -6), P(10, -6), P(11, -6), P(10, -5)], "F3")
    b.dots([P(-7, -5), P(10, -6)], "F5")
    b.dots([P(4, 7), P(5, 7), P(8, 6)], skin[0])
    # the mouth open on the note
    mx, my = P(3, 14)
    b.over(c.ellipse(mx, my, 5, 5.5), "C1")
    b.over(c.ellipse(mx, my + 1, 3.2, 3.6), "N1")
    b.dots([(mx - 2, my - 4), (mx - 1, my - 4), (mx + 1, my - 4), (mx + 2, my - 4)], skin[4])
    if tidal or bell:
        # the throat behind the note
        b.over(c.ellipse(mx, my + 2.6, 2.2, 1.6), "F1")
        b.dots([(mx, my + 2), (mx + 1, my + 2)], "F2")
    # weed beard
    for k, (x, ln, sway) in enumerate(((67, 22, -3), (71, 30, 2), (76, 38, -2), (81, 28, 3), (85, 20, -1))):
        pts = [(x, 74), (x + sway, 74 + ln * 0.4), (x - sway, 74 + ln * 0.75), (x + sway * 0.5, 74 + ln)]
        b.add(c.chain(pts, [2.4, 2.2, 1.7, 1.0]), weed, bulge=2, rim=False, cast=2, clean=False, lit=0.1 if k % 2 else -0.1)
    # the cowl's lip over the brow
    lip = c.ellipse(62, 42, 32, 42) & ~c.ellipse(75, 57, 21, 33) & ~c.ellipse(50, 52, 26, 44) & (c.Y < 78)
    b.add(lip, robe, z=dome(lip, 6, 5) + slope(c, 0, 0.06), cast=6, lit=0.06,
          edge=False)
    b.dots([(36, 82), (36, 83), (36, 84), (100, 84), (100, 85), (52, 88), (52, 89)], fleck)
    if bell:
        arm()
    return b.render(rim_key=RIM, rim_y=84, rim_side_y=50, shadow_cut=(1.0, 0.62, 160.0))
