"""The Rat King and his two Veteran forms (splash figures, 128 x 120).

A giant rat in profile under a toppling gold crown, an ermine collar over a
wine cape, sceptre behind his shoulder (enemies.md: Tail Lash, Crown Toss,
Plague Cough). Dominant trait: the long snout, the incisors and the crown.

plague_king: a moss pall, a swollen cheek, drool and the cough already
leaving his mouth; the crown gone to verdigris.
gilded_king: a cloth-of-gold cape, a taller jewelled crown, a gold tooth and
a chain of coins.
"""
from __future__ import annotations

import numpy as np

from kit import Bust, ball, bump, dome, ridge, slope

RIM = "N7"
ACCENT = "M"


def build(variant: str = "base"):
    b = Bust()
    c = b.c
    plague = variant == "plague_king"
    gilded = variant == "gilded_king"
    fur = ["N3", "N4", "N5", "N6"]
    fur_dk = ["N2", "N3", "N4", "N5"]
    cape = ["F1", "F1", "F2", "F3"]
    gold = ["F4", "F5", "F5", "F6"]
    pink = ["W3", "W4", "W5", "W5"]
    if plague:
        cape = ["L1", "L1", "L2", "L3"]
        gold = ["M3", "M4", "M5", "M6"]
    if gilded:
        cape = ["W3", "W4", "F5", "F6"]

    # --- sceptre behind the shoulder, its orb above the card
    b.add(c.capsule((12, 119), (8, 18), 2.2), ["W2", "W3", "W4", "W5"], bulge=2)
    b.add(c.ellipse(8, 10, 7, 7), ["W3", "F4", "F5", "F5", "F6"], z=ball(c, 8, 10, 7, 7, 7), line="W3")
    b.add(c.rect(2, 16, 15, 20), gold, bulge=2, line="W3")

    # --- cape and its folds
    cape_m = c.poly([(0, 119), (2, 96), (12, 86), (28, 80), (88, 82), (102, 90), (108, 100), (112, 119)])
    cape5 = [cape[0]] + cape
    zc = (dome(cape_m, 14, 9) + ridge(c, (24, 96), (14, 121), 4, -2.6) + ridge(c, (46, 98), (42, 121), 4, -2.4)
          + ridge(c, (34, 96), (30, 121), 3, 1.8) + ridge(c, (68, 100), (70, 121), 4, -2.4) + ridge(c, (58, 98), (58, 121), 3, 1.8)
          + ridge(c, (90, 102), (96, 121), 4, -2.2) + ridge(c, (80, 100), (84, 121), 3, 1.6))
    b.add(cape_m, cape5, z=zc, lit=0.04, th=(0.18, 0.40, 0.62, 0.93) if gilded else None,
          smooth=1.8 if gilded else 0.9)
    if gilded:
        # cloth of gold: a brocade of small honey lozenges, a dark hem band
        for k in range(40):
            x, y = 6 + (k % 8) * 14 + ((k // 8) % 2) * 7, 104 + (k // 8) * 6
            b.over((c.rect(x, y - 1, x, y + 1) | c.rect(x - 1, y, x + 1, y)) & cape_m, "W4")
    else:
        pass
    # --- neck ruff of fur, far ear (mostly hidden by the near one)
    b.add(c.ellipse(44, 76, 24, 14), ["N1", "N2", "N3", "N3"], bulge=8, lit=-0.2)

    # --- ermine collar: one band of white fur, tufted along the top, hanging
    # in scallops, with black tail tips
    path = [(-4, 94), (14, 90), (30, 88), (46, 87), (62, 88), (78, 89), (92, 92), (104, 97), (112, 102)]
    collar = c.chain(path, [6.0] * len(path))
    zcol = np.zeros(c.X.shape, float)
    for p0, p1 in zip(path[:-1], path[1:]):
        zcol = np.maximum(zcol, ridge(c, (p0[0], p0[1] + 2), (p1[0], p1[1] + 2), 10, 7))
    scallops = ((6, 97, 8, 5.5), (21, 95, 8.5, 6), (37, 93, 8, 6), (53, 93, 8.5, 6.5), (69, 94, 8, 6), (84, 96, 8, 6),
                (98, 100, 7.5, 5.5), (109, 105, 5, 4.5))
    for x, y, rx, ry in scallops:
        collar |= c.ellipse(x, y, rx, ry)
        zcol = np.maximum(zcol, ball(c, x, y + 1, rx + 1, ry + 2, 6.5))
    for k in range(13):
        x = 2 + k * 8.4
        y = 85.5 + 0.0016 * (x - 46) ** 2 + (5 if x > 96 else 0) * (x - 96) / 12.0
        collar |= c.poly([(x - 4, y + 3), (x + 4, y + 3), (x + 1 + (k % 3), y - 3 - (k % 2) * 2)])
    b.add(collar, ["N5", "N6", "N7", "N8", "N8"], z=zcol, cast=5, line="N4", th=(0.16, 0.36, 0.60, 0.97), smooth=1.0)
    # fur ticks: short strokes down the nap, dark on the light and light in the shade
    for k in range(16):
        x = 3 + k * 7
        y = 88 + ((k * 5) % 4) + (0.0016 * (x - 46) ** 2)
        b.over(c.line((x, y), (x - 1, y + 2), 1.0) & collar, "N6")
    # the ermine tails: black teardrops, two staggered rows
    for k, (x, y, rx, ry) in enumerate(scallops[:-1]):
        for dx, dy in ((-4, -8), (3, -3)):
            tx, ty = int(x + dx), int(y + dy - (k % 2))
            tail_ = c.rect(tx, ty, tx + 1, ty + 3) | c.rect(tx + 1, ty + 4, tx + 1, ty + 5)
            b.over(tail_ & collar, "N2")
    # --- lower jaw, the open mouth, then skull and snout over them
    jaw = c.chain([(58, 70), (88, 77), (104, 78)], [9, 5, 3])
    b.add(jaw, ["N3", "N4", "N5", "N6", "N7"], z=ridge(c, (58, 70), (104, 78), 9, 7, 3, 3), cast=2, lit=0.08)
    b.add(c.poly([(80, 66), (112, 64), (104, 75), (84, 75)]), ["F1", "F1", "F1", "F2"], flat=True, line="N1", rim=False, cast=0)
    skull = c.ellipse(54, 50, 26, 23)
    snout = c.chain([(68, 53), (94, 58), (112, 61)], [15, 9, 5])
    head = skull | snout
    zh = np.maximum(ball(c, 54, 50, 26, 23, 17), ridge(c, (66, 52), (113, 61), 16, 15, 5, 5))
    zh = (zh + ridge(c, (58, 38), (86, 46), 5, 3.0)            # brow shelf
          + bump(c, 74, 47, 6, 3.5, -4.0)                     # the socket
          + bump(c, 62, 60, 9, 6, 3.0)                        # cheek pouch
          + ridge(c, (84, 50), (110, 58), 3, 1.6)             # the muzzle's top plane
          + bump(c, 98, 66, 7, 3, 1.6))                       # whisker pad
    fur5 = ["N3", "N4", "N5", "N6", "N7"]
    b.add(head, fur5, z=zh, th=(0.22, 0.44, 0.70, 0.92), shade=0.6, lit=0.08, smooth=1.3)
    # the jaw's lit edge against the dark of the neck
    b.over(c.line((44, 70), (62, 73), 1.0) & head, "N5")
    if plague:
        b.add(c.ellipse(76, 64, 13, 9), fur, bulge=7, cast=0, lit=0.08, edge=False)
        b.dots([(72, 60), (73, 60), (72, 61), (84, 66), (85, 66), (90, 56), (91, 56), (64, 66), (65, 66)], "L3")
    # nose
    b.add(c.ellipse(116, 59, 4.5, 4), pink, bulge=3, cast=0)
    b.dots([(117, 57), (118, 57)], "N8")
    # incisors, long and yellowed at the root
    teeth = c.poly([(101, 66), (109, 65), (108, 77), (105, 79), (102, 77)])
    b.add(teeth, ["N6", "N7", "N8", "N8"], bulge=2, cast=0, rim=False, clean=False, line="N5")
    b.over(c.rect(105, 67, 106, 78), "N6")
    b.over(c.rect(101, 66, 109, 68), "W5" if not gilded else "F5")
    if gilded:
        b.over(c.poly([(101, 68), (105, 68), (105, 78), (102, 77)]), "F5")
        b.dots([(103, 70), (103, 71)], "F6")
    if plague:
        b.dots([(96, 72), (96, 73), (96, 74), (96, 75), (97, 76), (92, 73), (92, 74), (99, 78), (99, 79)], "L3")
    # eye under an angry brow
    b.over(c.ellipse(74, 46, 6.5, 4.5), "N2")
    b.dots([(72, 46), (73, 46), (74, 46), (75, 46), (76, 46), (73, 47), (74, 47), (75, 47), (73, 45), (74, 45), (75, 45)], "F3")
    b.dots([(74, 45), (75, 45), (75, 46)], "F5")
    b.dots([(75, 45)], "F6")
    b.add(c.capsule((63, 38), (83, 43), 3.0, 2.2), fur_dk, bulge=2, cast=2, rim=False)
    # cheek fur ticks and the whisker pad
    b.dots([(56, 60), (57, 61), (60, 64), (61, 65), (50, 62), (51, 63), (64, 58), (65, 59), (46, 58), (47, 59)], fur[0])
    b.dots([(100, 60), (103, 61), (106, 60), (102, 63)], fur[0])

    # --- near ear with a notch
    notch = c.poly([(24, 27), (31, 30), (25, 33)])
    ear = c.ellipse(40, 32, 14, 18) & ~notch
    b.add(ear, fur, bulge=5)
    inner = c.ellipse(41, 33, 9, 13) & ~c.poly([(22, 25), (34, 30), (24, 35)])
    b.add(inner, ["W3", "W4", "W5", "W5"], flat=True, rim=False, cast=0, line="W2")
    # the bowl of the ear: shade under its upper rim, a deeper step at the root
    b.over(inner & ~c.ellipse(44, 37, 8.5, 12), "W3")
    b.over(inner & c.ellipse(46, 43, 6, 6.5), "W3")
    b.over(inner & c.ellipse(47, 45, 3.6, 4), "W2")
    b.over(inner & c.ellipse(39, 34, 2.2, 5, rot=-12), "W5")

    # --- the crown, tipped forward over the brow: a gold band, four points
    # with pearls, jewels on the band
    g_sh, g_mid, g_hi, g_ln = ("W4", "F5", "F6", "W3") if not plague else ("M3", "M4", "M6", "M2")
    tilt = 0.19

    def cp(u, v):
        """u along the band from its back end, v up from its lower edge."""
        return (54 + u - v * tilt * 0.6, 37 + u * tilt - v)

    band = c.poly([cp(-1, 0), cp(35, 0), cp(35, 8), cp(-1, 8)])
    crown = band.copy()
    tips = []
    for k in range(4):
        u = 3 + k * 9.6
        tall = 15 if k in (1, 2) else 12
        crown |= c.poly([cp(u - 5, 7), cp(u + 5, 7), cp(u + 1.2, 7 + tall), cp(u - 1.2, 7 + tall)])
        tips.append(cp(u, 8 + tall))
    b.add(crown, [g_ln, g_mid, g_mid, g_hi], flat=True, line=g_ln, cast=4)
    b.over(c.poly([cp(-1, 0), cp(35, 0), cp(35, 2.2), cp(-1, 2.2)]) & crown, g_sh)
    b.over(c.poly([cp(-1, 6.4), cp(35, 6.4), cp(35, 8), cp(-1, 8)]) & crown, g_hi)
    for k in range(4):
        u = 3 + k * 9.6
        tall = 15 if k in (1, 2) else 12
        # each point: a lit left flank, a shaded right one
        b.over(c.poly([cp(u + 0.6, 8), cp(u + 5, 8), cp(u + 1.2, 7 + tall), cp(u + 0.6, 7 + tall)]) & crown, g_sh)
        b.over(c.line(cp(u - 4, 8.5), cp(u - 1, 6 + tall), 1.0) & crown, g_hi)
    for k, (x, y) in enumerate(tips):
        pearl = c.ellipse(x, y, 2.3, 2.3)
        b.add(pearl, [g_ln, g_hi, g_hi, "N8"], flat=True, line=g_ln, cast=0, clean=False)
        b.dots([(x - 1, y - 1)], "N8")
    gems = ("C5", "F3", "C5") if gilded else (("L3", "L2", "L3") if plague else ("F3", "C4", "F3"))
    for k, gem in enumerate(gems):
        gx, gy = cp(7.5 + k * 9.6, 4.6)
        gx, gy = int(gx), int(gy)
        b.over(c.rect(gx - 1, gy - 1, gx + 2, gy + 2), g_ln)
        b.over(c.rect(gx, gy - 1, gx + 1, gy + 2) | c.rect(gx - 1, gy, gx + 2, gy + 1), gem)
        b.dots([(gx, gy)], "N8" if not plague else "M6")
    # --- whiskers, and the plague cough
    for x1, y1 in ((121, 53), (122, 61), (120, 69)):
        b.post(c.line((106, 62), (x1, y1), 1.0) & (c.X > 108), "N7")
    if plague:
        # the cough: one rolling cloud leaving the mouth, lit on top, its
        # tail breaking into wisps and spit
        lobes = ((104, 82, 6, 5), (111, 86, 8, 7), (116, 94, 6.5, 6), (107, 94, 6, 5), (113, 102, 5, 4.5), (119, 85, 3.5, 3.5))
        cloud = c.empty()
        zq = np.zeros(c.X.shape, float)
        for x, y, rx, ry in lobes:
            cloud |= c.ellipse(x, y, rx, ry)
            zq = np.maximum(zq, ball(c, x, y + 1, rx, ry + 1, rx))
        b.add(cloud, ["L1", "L2", "L2", "L3", "M6"], z=zq, th=(0.0, 0.2, 0.52, 0.86), rim=False, cast=0, line="L1",
              smooth=0.7)
        for x, y, r in ((104, 104, 2.4), (119, 106, 2.0), (109, 110, 1.6)):
            b.add(c.ellipse(x, y, r, r), ["L1", "L2", "L3", "L3"], bulge=1.5, rim=False, cast=0, clean=False)
        b.dots([(115, 111), (116, 112), (122, 99), (122, 100)], "L3", post=True)
        # breath lines from the mouth into the cloud
        for p0, p1 in (((102, 75), (105, 79)), ((107, 73), (112, 78)), ((112, 70), (118, 78))):
            b.post(c.line(p0, p1, 1.0), "L3")
    return b.render(rim_key=RIM, rim_y=74, rim_side_y=46, shadow_cut=(1.0, 0.62, 150.0))
