"""The Croupier's Champion and its two Veteran forms (splash figures).

The House's duellist (enemies.md: Deal, Cut, Roulette Floor), drawn to the
in-game sheet: a gaunt grey face under a dealer's flat cap, the eyes lost in
the peak's shadow but for a red glint, oiled dark hair, a velvet coat with
gold epaulettes over a honey waistcoat, the croupier's rake over the
shoulder and a fan of cards held out. Dominant trait: the peak, the rake and
the cards.

The Veteran forms fight as this same figure under a tint, so their cards
keep the costume and change the colour treatment and one emblem only:
high_roller: the coat a step brighter with gold piping; dice in the air.
loan_champion: honey lapels and cap band; a sealed note of debt on the rake.
"""
from __future__ import annotations

import math

import numpy as np

from kit import Bust, ball, bump, dome, face, ridge, slope

RIM = "V6"
ACCENT = "V"


def build(variant: str = "base"):
    b = Bust()
    c = b.c
    roller = variant == "high_roller"
    loan = variant == "loan_champion"
    coat = ["V1", "V2", "V3", "V4", "V5"]
    lapel = ["V1", "V2", "V3", "V4", "V5"]
    vest = ["W1", "W2", "W3", "W4", "W5"]
    skin = ["N4", "N5", "N6", "N7", "N8"]
    gold = ["W3", "F4", "F5", "F5", "F6"]
    cap = ["V1", "V2", "V3", "V4", "V5"]
    glove = ["N5", "N6", "N7", "N8"]
    coat_lit = -0.04
    if roller:
        coat = ["V2", "V3", "V4", "V5", "V6"]
        coat_lit = 0.0

    # --- the rake over the far shoulder, its head above the card
    b.add(c.capsule((44, 86), (15, 12), 2.0), ["W1", "W2", "W3", "W4"], bulge=2)
    head_bar = c.capsule((3, 17), (30, 6), 2.6)
    tines = c.empty()
    for k in range(5):
        x, y = 4 + k * 6, 17 - k * 2.4
        tines |= c.capsule((x, y), (x + 3, y + 8), 1.2)
    b.add(head_bar | tines, glove, bulge=2, clean=False)
    if loan:
        # the note of debt spiked on the rake, its seal hanging
        note = c.poly([(3, 24), (33, 15), (37, 28), (41, 44), (44, 62), (30, 66), (24, 70), (12, 69)])
        b.add(note, ["N5", "N6", "N7", "N8"], z=dome(note, 3, 2) + slope(c, -0.10, -0.04) + ridge(c, (7, 44), (40, 35), 3, 1.4)
              + ridge(c, (10, 57), (42, 50), 3, -1.0), cast=0, rim=False, line="N5")
        # a heading rule, lines of small print, the sum underlined twice
        b.over(c.line((9, 28), (31, 21), 2.0) & note, "N4")
        for k in range(4):
            y = 34 + k * 5
            b.over(c.line((10, y), (35 - (k % 2) * 7, y - 7), 1.0) & note, "N5")
        b.over((c.line((22, 55), (38, 50), 1.0) | c.line((22, 58), (38, 53), 1.0)) & note, "F2")
        # the wax seal and its ribbon tails
        b.add(c.poly([(13, 62), (18, 60), (17, 80), (13, 76), (10, 79)]), ["F1", "F2", "F3", "F3"], bulge=2, cast=0, rim=False)
        b.add(c.poly([(19, 61), (24, 62), (26, 77), (22, 74), (19, 78)]), ["F1", "F1", "F2", "F3"], bulge=2, cast=0, rim=False)
        seal = c.ellipse(18, 58, 8, 8)
        b.add(seal, ["F1", "F2", "F3", "F4"], z=ball(c, 18, 59, 8, 8, 5) + bump(c, 18, 58, 3.5, 3.5, -2.0), cast=1, rim=False,
              clean=False, line="F1")
        b.dots([(15, 54), (16, 53), (17, 53)], "F5")

    # --- coat, waistcoat, lapels
    body = c.poly([(0, 119), (2, 96), (8, 86), (30, 78), (94, 78), (110, 88), (116, 100), (118, 119)])
    zb = (dome(body, 14, 9) + ball(c, 22, 96, 26, 20, 5) + ball(c, 100, 98, 22, 20, 4)
          + ridge(c, (30, 94), (22, 121), 3, -2.2) + ridge(c, (12, 100), (6, 121), 2.5, -1.6)
          + ridge(c, (98, 98), (104, 121), 3, -2.0) + ridge(c, (40, 90), (38, 121), 2.5, 1.4))
    b.add(body, coat, z=zb, lit=coat_lit)
    vest_m = c.poly([(52, 80), (78, 80), (84, 119), (46, 119)])
    b.add(vest_m, vest, z=dome(vest_m, 8, 3) + ridge(c, (65, 82), (65, 119), 3, -1.2), cast=3)
    for y in (94, 104, 114):
        b.dots([(64, y), (65, y), (64, y + 1), (65, y + 1)], "F5")
        b.dots([(64, y)], "F6")
    for s in (-1, 1):
        cx = 65 + s * 14
        lap = c.poly([(cx - s * 2, 78), (cx + s * 12, 80), (cx + s * 8, 104), (cx - s * 8, 119), (cx - s * 12, 119)])
        b.add(lap, lapel, z=dome(lap, 5, 3) + slope(c, -0.15 * s, 0.0), cast=3, lit=0.05 if s < 0 else -0.1)
        edge = c.line((cx + s * 12, 81), (cx + s * 8, 104), 1.0) & lap
        b.over(edge, "F5" if roller else ("W5" if loan else (lapel[4] if s < 0 else lapel[2])))
    # the grey cravat in the collar
    cr = c.poly([(57, 76), (73, 76), (70, 86), (65, 90), (60, 86)])
    b.add(cr, ["N4", "N5", "N6", "N7"], z=dome(cr, 5, 3) + ridge(c, (65, 76), (65, 90), 2, -1), cast=3, rim=False)
    # epaulettes and fringe
    # (each board lies along its shoulder line, the fringe hanging off its outer end over the sleeve)
    for cx, cy, rx, rot_, x_in, x_out in ((25, 84, 15, -19, 40, 11), (101, 88, 13, 24, 90, 113)):
        s_ = 1 if x_out > x_in else -1
        for k in range(0, abs(x_out - cx) + 1, 3):
            fx = cx + s_ * k
            fy = cy + abs(fx - cx) * (0.36 if s_ < 0 else 0.44)
            b.add(c.rect(fx - 1, fy + 2, fx + 1, fy + 9 - (k % 2)), ["W3", "F4", "F5", "F5"], bulge=1, line="W3", cast=0,
                  rim=False, clean=False)
        board = c.ellipse(cx, cy, rx, 5.5, rot=rot_)
        b.add(board, gold, z=ball(c, cx, cy + 1, rx, 6.5, 4, rot=rot_), line="W3", cast=3, th=(0.2, 0.44, 0.68, 0.9))
        # the button that pins it by the collar
        bx = x_in - s_ * 3
        by = cy - abs(bx - cx) * (0.36 if s_ < 0 else 0.44)
        b.dots([(bx, by), (bx + 1, by), (bx, by + 1), (bx + 1, by + 1)], "F6")

    # --- neck, hair, the gaunt head
    b.add(c.capsule((64, 64), (64, 80), 6.0), ["N2", "N3", "N4", "N5"], bulge=4, lit=-0.2)
    b.add(c.ellipse(55, 46, 15, 19) & (c.X < 60), ["N1", "N2", "N3", "N3"], bulge=5)
    head, z, P = face(c, 67, 51, 1.0, 1.0, brow=3.0, socket=4.0, nose=6.0, cheek=3.0, hollow=3.2, mouth=1.2, chin=3.4)
    b.add(head, skin, z=z, th=(0.20, 0.40, 0.60, 0.86), shade=0.6, cast=2, lit=0.10)
    # the peak's shadow hides the eyes; a red glint in each
    b.over(c.poly([P(-13, -8), P(-7, -8), P(-2, -5), P(-4, -2), P(-11, -3)]) | c.poly([P(5, -6), P(10, -9), P(15, -8), P(14, -4), P(8, -3)]),
           "N1")
    b.dots([P(-7, -5), P(-6, -5), P(-6, -4), P(10, -6), P(11, -6), P(11, -5)], "F3")
    b.dots([P(-6, -5), P(11, -6)], "F5")
    b.dots([P(-7, -6), P(10, -7)], "N8")
    # the near cheek catches the light under the peak's shadow
    b.over(c.ellipse(*P(-8, 3), 4.5, 3.0, rot=-12) & head, skin[3])
    b.over(c.ellipse(*P(-9, 2), 2.6, 1.4, rot=-12) & head, skin[4])
    # nostril, a pencil moustache, the thin smirk rising to the lit side
    b.dots([P(4, 7), P(5, 7), P(8, 6)], skin[0])
    b.over(c.line(P(-5, 9), P(1, 8), 1.0) | c.line(P(8, 8), P(13, 7), 1.0), "N2")
    b.over(c.line(P(-6, 13), P(8, 13), 1.0), "N2")
    b.dots([P(9, 12), P(10, 11), P(11, 10), P(-7, 12)], "N2")
    b.dots([P(-2, 14), P(-1, 14), P(0, 14), P(1, 14), P(2, 14), P(3, 14)], skin[3])

    # --- the dealer's cap: a flat crown, a band, the peak out over the brow
    crown = c.ellipse(60, 33, 25, 12) & (c.Y < 40)
    b.add(crown, cap, z=ball(c, 60, 37, 26, 16, 12) + slope(c, 0, -0.1), th=(0.24, 0.50, 0.74, 0.93), cast=0)
    band = c.poly([(36, 37), (84, 38), (84, 43), (37, 42)])
    band_t = ["W2", "W3", "W4", "W5"] if loan else ["V1", "V2", "V3", "V4"]
    b.add(band, band_t, bulge=2, cast=0, lit=-0.05)
    b.add(c.capsule((40, 39), (60, 40), 1.2), gold[1:], bulge=1, line="W3", cast=0, rim=False, clean=False)
    peak = c.poly([(56, 40), (86, 41), (101, 47), (97, 50), (58, 46)])
    b.add(peak, cap, z=dome(peak, 4, 3) + slope(c, 0.0, 0.25), th=(0.2, 0.4, 0.6, 0.8), cast=4, lit=0.25)

    # --- the near hand and the fan of cards
    arm = c.capsule((114, 124), (104, 110), 11, 7)
    b.add(arm, coat, z=ridge(c, (114, 124), (104, 110), 11, 8, 7, 6), cast=4, lit=coat_lit, rim=False)
    b.add(c.capsule((99, 110), (110, 106), 3.4), gold, bulge=2.5, line="W3", cast=2, rim=False)
    for k, ang in enumerate((-24, -2, 20, 42)):
        a = math.radians(ang - 90)
        ax, ay = math.cos(a), math.sin(a)
        px, py = -ay, ax
        o = (100, 104)
        pts = [(o[0] + px * -6 + ax * 6, o[1] + py * -6 + ay * 6), (o[0] + px * 6 + ax * 6, o[1] + py * 6 + ay * 6),
               (o[0] + px * 6 + ax * 34, o[1] + py * 6 + ay * 34), (o[0] + px * -6 + ax * 34, o[1] + py * -6 + ay * 34)]
        b.add(c.poly(pts), ["N6", "N7", "N8", "N8"], bulge=1.5, line="N5", cast=2, rim=False, lit=-0.06 * k)
        mx, my = int(o[0] + ax * 26), int(o[1] + ay * 26)
        pip = "F3" if k % 2 == 0 else "V2"
        b.dots([(mx, my - 1), (mx - 1, my), (mx, my), (mx + 1, my), (mx, my + 1)], pip)
    fist = c.ellipse(100, 104, 8, 6)
    zf = ball(c, 100, 104, 8, 6, 4) + ridge(c, (95, 101), (106, 101), 2, 1.5) + ridge(c, (95, 105), (106, 105), 2, 1.5)
    b.add(fist, glove, z=zf, th=(0.3, 0.56, 0.86), cast=2, rim=False)
    b.over(c.rect(95, 103, 105, 103), "N5")
    if roller:
        # two dice in the air over the cards
        for cx, cy, r in ((101, 66, 12), (113, 30, 13)):
            q = r * 0.42
            die = c.poly([(cx - r, cy - q), (cx, cy - r - 1), (cx + r, cy - q), (cx + r, cy + r - q), (cx, cy + r + 2), (cx - r, cy + r - q)])
            b.add(die, ["N5", "N6", "N7", "N8"], flat=True, cast=0, rim=False)
            b.over(c.poly([(cx - r, cy - q), (cx, cy - r - 1), (cx + r, cy - q), (cx, cy + q - 1)]), "N8")
            b.over(c.poly([(cx + r, cy - q), (cx + r, cy + r - q), (cx, cy + r + 2), (cx, cy + q - 1)]), "N6")
            b.over(c.line((cx - r, cy - q), (cx, cy + q - 1), 1.0) | c.line((cx + r, cy - q), (cx, cy + q - 1), 1.0)
                   | c.line((cx, cy + q - 1), (cx, cy + r + 2), 1.0), "N5")
            pips = [(cx, cy - q - 1), (cx - 6, cy + q + 1), (cx - 3, cy + r - 2), (cx + 3, cy + q + 3), (cx + 8, cy + q - 1),
                    (cx + 8, cy + r - q - 2), (cx + 3, cy + r - 2)]
            for px_, py_ in pips:
                px_, py_ = int(px_), int(py_)
                b.dots([(px_, py_), (px_ + 1, py_), (px_, py_ + 1), (px_ + 1, py_ + 1)], "V2")
        # motion ticks behind the dice
        for p0, p1 in (((86, 76), (82, 82)), ((90, 82), (87, 87)), ((98, 44), (95, 50)), ((104, 48), (102, 52))):
            b.post(c.line(p0, p1, 1.0), "V6")
    return b.render(rim_key=RIM, rim_y=84, rim_side_y=50, shadow_cut=(1.0, 0.62, 170.0))
