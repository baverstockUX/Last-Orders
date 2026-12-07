"""The Lantern-Keeper (Hal Coalhand, bound): splash figure, 128 x 120.

Drawn to the in-game sheet and to assets/art/portraits/hal.png: he faces
right; a deep blue hood with a short peaked brim, the face in its shadow but
for two Ember eyes and a wedge nose, a long brown forked beard with two grey
strands, two rusted chains crossed over the chest, and the iron crook from
his back arcing over his head with the banded lantern hanging from its hook.
The lantern is the only warm light on a cold card: it throws Gold onto the
near cheek, the nose, the beard and the hood's lip. Dominant trait: the
lantern, the beard, the crook. Teal rim as in play.
"""
from __future__ import annotations

import numpy as np

from kit import Bust, ball, bump, dome, face, facing, ridge, slope, strand

RIM = "T6"
ACCENT = "T"
#: Towards the lantern from the face: right and a little up.
LAMP = (0.80, -0.25, 0.45)


def build(variant: str = "base"):
    b = Bust()
    c = b.c
    cloak = ["C1", "C1", "C2", "C3", "C4"]
    hood = ["C1", "C2", "C3", "C4", "C5"]
    skin = ["W3", "W4", "W5", "W6", "W6"]    # the face sits a full step above the beard's browns
    beard = ["W1", "W1", "W2", "W3", "W3"]
    iron = ["N2", "N3", "N4", "N5", "N6"]
    rust = ["W1", "W2", "W3", "W4"]
    apron = ["N1", "N2", "N3", "N4"]

    # --- the crook from his back, arcing over the head to the hook
    crook = [(22, 119), (24, 60), (28, 30), (38, 14), (56, 5), (76, 3), (92, 6), (101, 13), (100, 20), (95, 21)]
    b.add(c.chain(crook, [2.6, 2.6, 2.5, 2.4, 2.3, 2.2, 2.1, 2.0, 1.8, 1.5]), ["N2", "N3", "N4", "N5"], bulge=2.2,
          clean=False)
    b.add(c.capsule((22, 44), (30, 43), 2.2), rust, bulge=1.5, cast=0, rim=False, clean=False)

    # --- the forge sledge slung on the near shoulder: a big square iron head
    # out past the silhouette, the haft running down across the mantle
    hd = np.array([0.64, 0.77])
    hp = np.array([0.77, -0.64])
    hc = np.array([15.0, 64.0])

    def hpt(a, d):
        q = hc + hp * a + hd * d
        return (float(q[0]), float(q[1]))

    sledge = c.poly([hpt(-14, -9), hpt(14, -9), hpt(14, 9), hpt(-14, 9)])
    b.add(sledge, ["N3", "N4", "N5", "N6"], flat=True, cast=0, line="N2")
    self_top = c.poly([hpt(-14, -9), hpt(14, -9), hpt(14, -4), hpt(-14, -4)])
    self_end = c.poly([hpt(8, -9), hpt(14, -9), hpt(14, 9), hpt(8, 9)])
    self_foot = c.poly([hpt(-14, 4), hpt(14, 4), hpt(14, 9), hpt(-14, 9)])
    b.over(self_foot & sledge, "N3")
    b.over(self_top & sledge, "N6")
    b.over(self_end & sledge, "N5")
    b.over(self_end & self_top & sledge, "N7")
    b.over(self_end & self_foot & sledge, "N4")
    # the iron band where the haft goes through, and two nicks on the face
    b.over((c.line(hpt(-3, -9), hpt(-3, 9), 1.0) | c.line(hpt(3, -9), hpt(3, 9), 1.0)) & sledge, "N2")
    b.over(c.line(hpt(-13, -8), hpt(7, -8), 1.0) & sledge, "N7")

    # --- mantle and shoulders, tunic and apron between them
    body = c.poly([(0, 119), (4, 96), (14, 84), (34, 76), (88, 78), (104, 88), (110, 100), (112, 119)])
    zb = (dome(body, 14, 9) + ball(c, 24, 94, 26, 18, 6) + ball(c, 94, 98, 20, 18, 4)
          + ridge(c, (30, 90), (20, 121), 3.5, -2.4) + ridge(c, (14, 98), (6, 121), 3, -1.8)
          + ridge(c, (92, 96), (100, 121), 3, -2.0) + ridge(c, (40, 88), (34, 121), 3, 1.5))
    b.add(body, cloak, z=zb, lit=0.02)
    chest = c.poly([(46, 84), (86, 84), (90, 119), (42, 119)])
    b.add(chest, apron, z=dome(chest, 8, 3) + ridge(c, (58, 100), (78, 102), 5, -1.0), cast=4, lit=-0.08, rim=False)
    # two rusted chains crossed over the chest
    for (x0, y0), (x1, y1) in (((36, 84), (92, 119)), ((94, 86), (40, 119))):
        n = 7
        for k in range(n):
            t = k / (n - 1)
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            rot = 32 if x1 > x0 else -32
            link = c.ellipse(x, y, 5.0, 3.2, rot=rot) & ~c.ellipse(x, y, 2.6, 1.0, rot=rot)
            b.add(link, rust, bulge=1.5, cast=2, rim=False, clean=False)

    # --- the hood behind the face, its dark mouth
    hood_m = (c.ellipse(52, 46, 33, 38) | c.poly([(40, 20), (72, 14), (90, 30), (60, 40)])) & (c.Y < 90)
    zh = (dome(hood_m, 16, 11) + ridge(c, (30, 30), (24, 84), 5, 2.0) + ridge(c, (46, 14), (36, 60), 4, -1.6)
          + ridge(c, (58, 12), (50, 34), 4, 1.4))
    b.add(hood_m, hood, z=zh, lit=-0.02)
    b.add(c.ellipse(64, 54, 22, 30) & (c.Y < 88), ["N1", "N1", "N2", "N2"], bulge=3, line="N1", rim=False)

    # --- the face: three-quarters right, in the hood's shadow
    head, z, P = face(c, 68, 50, 1.0, 0.95, brow=3.4, socket=4.4, nose=7.0, cheek=3.0, hollow=1.2, mouth=1.0, chin=1.0)
    head &= c.Y < 66
    b.add(head, skin, z=z, th=(0.26, 0.46, 0.68, 0.90), shade=0.5, cast=5, lit=0.06, rim=False)
    warm = facing(head, z, LAMP, 0.80)
    b.over(warm & (c.X > 66), "W6")
    b.over(facing(head, z, LAMP, 0.96) & (c.X > 78), "F6")
    # sockets with the Ember eyes, heavy brows
    b.over(c.poly([P(-12, -7), P(-6, -8), P(-1, -5), P(-3, -2), P(-10, -3)]) | c.poly([P(6, -6), P(10, -8), P(15, -7), P(14, -4), P(8, -3)]),
           "N1")
    b.dots([P(-7, -5), P(-6, -5), P(-6, -4), P(10, -6), P(11, -6), P(11, -5)], "F3")
    b.dots([P(-6, -5), P(11, -6)], "F5")
    b.over(c.capsule(P(-13, -9), P(-3, -8), 1.6) | c.capsule(P(6, -9), P(14, -10), 1.4), "W1")
    b.dots([P(4, 7), P(5, 7)], "W1")

    # --- the beard: moustache, a long mass forked at the end, combed strands
    beard_m = c.poly([(51, 56), (60, 60), (72, 58), (83, 56), (87, 68), (85, 82), (81, 96), (79, 108), (76, 117),
                      (72, 104), (68, 96), (65, 104), (61, 119), (56, 108), (52, 94), (49, 78)])
    zs = dome(beard_m, 8, 3.5)
    locks = [[(54, 60), (51, 76), (54, 94), (60, 116)], [(59, 62), (57, 80), (60, 98), (61, 112)],
             [(65, 62), (64, 78), (66, 90), (64, 100)], [(71, 62), (72, 78), (70, 92), (75, 112)],
             [(77, 60), (79, 76), (77, 92), (77, 108)], [(83, 59), (85, 72), (82, 88)]]
    for i, pts in enumerate(locks):
        zs = zs + strand(c, pts, 3.0, 3.6 if i % 2 == 0 else 2.6)
    b.add(beard_m, beard, z=zs, th=(0.22, 0.44, 0.68, 0.90), shade=0.6, cast=3, rim=False, smooth=0.6)
    b.over(facing(beard_m, zs, LAMP, 0.86, 0.6) & (c.X > 72) & (c.Y < 96), "W4")
    # two grey strands, each riding a lock (broken, never a ruled line)
    for pts in ([(62, 66), (60, 76), (61, 86), (63, 96)], [(74, 65), (76, 75), (75, 86), (73, 96)]):
        for k, (p0, p1) in enumerate(zip(pts[:-1], pts[1:])):
            b.over(c.line(p0, p1, 1.0) & beard_m, "N5" if k != 1 else "N6")
    b.dots([(61, 80), (75, 81)], "W2")
    mo = c.capsule((57, 60), (67, 58), 3.2, 2.6) | c.capsule((70, 58), (83, 61), 2.6, 3.4)
    zm = ridge(c, (57, 60), (67, 58), 3.4, 3) + ridge(c, (70, 58), (83, 61), 3.4, 3)
    b.add(mo, ["W1", "W1", "W2", "W3", "W4"], z=zm, cast=2, rim=False, lit=-0.05)
    b.over(facing(mo, zm, LAMP, 0.90) & (c.X > 76), "W4")
    # a dark line under the moustache parts it from the beard below
    under = np.zeros_like(mo)
    under[1:, :] = mo[:-1, :]
    b.over(under & ~mo & beard_m, "N1")

    # --- the hood's lip and short peak over the brow
    lip = (c.ellipse(52, 42, 33, 34) & ~c.ellipse(66, 60, 22, 30)) & (c.Y < 64) & (c.X > 34)
    zl = dome(lip, 7, 5) + slope(c, 0, 0.08)
    b.add(lip, hood, z=zl, cast=6, lit=0.04)

    # --- the haft down across the mantle to the near fist (bare tan forearm,
    # broken manacle)
    b.add(c.capsule(hpt(0, 8), (47, 111), 2.2), ["W1", "W2", "W3", "W4"], bulge=2, cast=0, rim=False)
    fore = c.capsule((30, 121), (40, 107), 7, 6)
    b.add(fore, skin, z=ridge(c, (30, 121), (40, 107), 7, 6), cast=2, rim=False, lit=-0.05)
    b.add(c.capsule((27, 112), (38, 117), 2.6), iron, bulge=2, cast=1, rim=False)
    fist = c.ellipse(42, 104, 7, 6)
    zf = ball(c, 42, 105, 7, 6, 5) + ridge(c, (38, 101), (47, 103), 2, 1.5) + ridge(c, (37, 105), (46, 107), 2, 1.5)
    b.add(fist, skin, z=zf, cast=2, rim=False)
    b.over(c.line((38, 104), (46, 106), 1.0) & fist, skin[0])

    # --- the lantern on its short chain from the hook
    lx, oy = 100, 30
    for y in (22, 25, 28):
        b.add(c.ellipse(97, y, 2.0, 2.0), ["N2", "N3", "N4", "N5"], bulge=1, cast=0, rim=False, clean=False)
    b.add(c.poly([(lx - 11, oy + 9), (lx + 11, oy + 9), (lx + 6, oy + 1), (lx - 6, oy + 1)]), iron,
          z=slope(c, -0.2, -0.5), rim=False)
    cage = c.rect(lx - 12, oy + 9, lx + 12, oy + 38)
    b.add(cage, ["N1", "N2", "N3", "N4"], bulge=2, rim=False)
    b.add(c.rect(lx - 14, oy + 38, lx + 14, oy + 42), iron, bulge=2, rim=False, cast=0)
    pane = c.rect(lx - 9, oy + 12, lx + 9, oy + 35)
    b.add(pane, ["F3", "F4", "F4", "F5"], flat=True, rim=False, cast=0, line="F3")
    b.over(c.ellipse(lx, oy + 26, 7, 9) & pane, "F5")
    b.over(c.poly([(lx - 4, oy + 33), (lx + 4, oy + 33), (lx + 3, oy + 22), (lx, oy + 15), (lx - 2, oy + 23)]), "F6")
    b.over(c.poly([(lx - 1, oy + 33), (lx + 2, oy + 33), (lx + 1, oy + 26)]), "N8")
    b.over(c.rect(lx - 1, oy + 9, lx + 1, oy + 13), "N2")
    for k, key in enumerate(("F5", "N5", "N5")):
        y = oy + 15 + k * 8
        band = c.capsule((lx - 13, y + 2), (lx + 13, y), 1.6)
        b.add(band, ["N2", "N3", key, key], bulge=1, cast=1, rim=False, clean=False, line="N2")
    b.dots([(84, 52), (85, 51), (116, 60), (117, 59), (84, 70), (116, 46)], "F5", post=True)
    return b.render(rim_key=RIM, rim_y=80, rim_side_y=50, shadow_cut=(-1.0, 0.62, -10.0))
