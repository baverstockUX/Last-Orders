"""The Cellar Warden and his two Veteran forms (splash figures, 128 x 120).

A gaoler in rusted keys (enemies.md), drawn to the in-game sheet: a great
stone-grey hump with a patch of mould, a pale bald brute's head thrust
forward out of it with a shelf of brow and one lit red eye, a brown leather
harness with a padlock, and a fist raised to show the key ring. Dominant
trait: the hump, the brow and the keys.

The Veteran forms fight as this same figure under a tint, so their cards
keep the costume and change the colour treatment and one emblem only:
iron_warden: cold iron greys, no mould, an iron-riveted harness.
ratcatcher_warden: tan leathers, a rat on the hump, a net of knotted cord
sagging from the key fist.
"""
from __future__ import annotations

import numpy as np

from kit import Bust, ball, bump, dome, face, ridge, slope, strand, toplit

ACCENT = "M"


def build(variant: str = "base"):
    b = Bust()
    c = b.c
    iron = variant == "iron_warden"
    catcher = variant == "ratcatcher_warden"
    hump_t = ["N2", "N3", "N4", "N5", "N6"]
    skin = ["N3", "N4", "N5", "N6", "N7"]
    hide = ["W1", "W2", "W3", "W4", "W5"]
    iron_t = ["N2", "N3", "N4", "N5", "N6"]
    arm_t = ["N3", "N4", "N5", "N6", "N7"]
    rivet = ("N7", "N8")
    key = ["W3", "W4", "W5", "W6"]
    rim = "M6"
    if iron:
        hump_t = ["N1", "N2", "N3", "N4", "N5"]
        hide = ["N2", "N3", "N4", "N5", "N6"]
        skin = ["N4", "N5", "N6", "N7", "N8"]
        key = ["N5", "N6", "N7", "N8"]
        rivet = ("F5", "F6")  # the one warm accent on the iron: hot rivets
        rim = "F5"           # kept inside the figure: see the inner-rim pass at the end
    if catcher:
        hump_t = ["W1", "W2", "W3", "W4", "W5"]
        hide = ["W1", "W1", "W2", "W3", "W4"]
        rim = "W6"

    # --- the hump: one great boulder of a back, slabbed, ragged at the edge
    # (three slabs, each lit along its top edge and dark beneath: light from above, never a ring)
    hump = c.ellipse(40, 74, 44, 60) | c.ellipse(64, 60, 30, 36)
    for x0, y0 in ((0, 62), (-2, 80), (1, 98)):
        hump &= ~c.poly([(x0 - 6, y0), (x0 + 6, y0 + 4), (x0 - 6, y0 + 9)])
    TH = (0.22, 0.46, 0.70, 0.93)
    b.add(hump, hump_t, z=toplit(hump, 15, up=0.5, left=0.7, tilt=0.03) + bump(c, 40, 22, 14, 3, 1.6), th=TH, shade=0.6, smooth=1.2)
    slab = c.poly([(-2, 58), (16, 50), (44, 52), (62, 62), (58, 80), (30, 86), (-2, 84)])
    b.add(slab, hump_t, z=toplit(slab, 7, up=0.5, left=0.8, tilt=0.03), th=TH, cast=5, smooth=1.0, rim=False)
    # the hard top light: a bright lip along each slab's upper edge
    for m_, n_ in ((hump, 7), (slab, 3)):
        up_ = toplit(m_, 99, up=1.0, left=9, right=9, down=9, tilt=0)
        b.over(m_ & (up_ > 0) & (up_ <= n_) & (c.X < 62 if m_ is hump else c.X < 56), hump_t[4])
    # a crack and two chips, cut dark with a lit lower lip
    for p0, p1 in (((48, 22), (56, 36)), ((56, 36), (52, 46)), ((10, 66), (22, 74)), ((40, 58), (46, 70))):
        b.over(c.line(p0, p1, 1.0) & hump, hump_t[0])
        b.over(c.line((p0[0] + 1, p0[1] + 1), (p1[0] + 1, p1[1] + 1), 1.0) & hump, hump_t[3])
    if not iron:
        moss = ["M2", "M3", "M4", "M5"] if not catcher else ["M1", "M2", "M3", "M4"]
        m1 = c.poly([(20, 24), (34, 18), (46, 22), (44, 32), (36, 34), (34, 44), (28, 38), (20, 36)])
        b.add(m1, moss, z=dome(m1, 5, 3) + slope(c, -0.05, -0.1), cast=0, rim=False)
        m2 = c.poly([(2, 100), (12, 96), (16, 106), (10, 116), (2, 114)])
        b.add(m2, moss, bulge=3, cast=0, rim=False)

    # --- chest and the leather harness
    chest = c.poly([(40, 119), (48, 86), (70, 78), (98, 82), (104, 119)])
    zc = dome(chest, 12, 7) + ball(c, 74, 100, 24, 18, 5)
    b.add(chest, hide, z=zc, cast=5, lit=-0.06)
    strap = c.poly([(50, 84), (58, 80), (88, 119), (76, 119)])
    b.add(strap, hide, z=dome(strap, 3, 2.5), cast=2, lit=0.16, rim=False)
    b.over(c.line((51, 85), (77, 119), 1.0), hide[0])
    if iron:
        for k in range(5):
            x, y = 56 + k * 6, 87 + k * 7.5
            b.dots([(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)], rivet[0])
            b.dots([(x, y)], rivet[1])
    # the padlock on the harness
    b.add(c.ellipse(82, 98, 5, 5) & ~c.ellipse(82, 98, 2.6, 2.6) & (c.Y < 99), iron_t[1:], bulge=1.5, cast=0, rim=False,
          clean=False)
    lock = c.rect(75, 99, 89, 112)
    b.add(lock, ["N4", "N5", "N6", "N7", "N8"], z=dome(lock, 3, 2) + slope(c, -0.06, -0.08), cast=2, rim=False)
    b.dots([(82, 104), (81, 104), (82, 105), (81, 105), (82, 106), (82, 107)], "N2")

    # --- neck, then the head thrust forward: a brute in three-quarter view
    b.add(c.ellipse(72, 76, 18, 12), ["N2", "N3", "N4", "N5"], bulge=6, lit=-0.2, rim=False)
    # the head is small against the hump, as on the in-game sheet (about 15 % down from the first card)
    head, z, P = face(c, 79, 55, 1.04, 0.86, brow=5.0, socket=5.0, nose=4.5, cheek=3.4, hollow=1.2, mouth=2.6, chin=3.6,
                      skull=15, jaw=3.5)
    if iron:
        # a dark gap behind and over the skull, so the pale head stands clear of the shoulder armour
        gap = np.zeros_like(head)
        gap[:, :-2] |= head[:, 2:]
        gap[:-2, :] |= head[2:, :]
        gap[:-1, :-1] |= head[1:, 1:]
        b.over(gap & ~head, "N1")
    z = z + bump(c, *P(-2, -16), 14, 6, 2.0) + ridge(c, P(-12, 12), P(12, 12), 4, 1.5)
    b.add(head, skin, z=z, th=(0.24, 0.45, 0.66, 0.88), shade=0.5, cast=4, lit=0.02)
    # one deep socket band under the brow shelf; the lit eye and the dead one
    b.over(c.poly([P(-13, -7), P(-6, -8), P(-1, -5), P(-3, -2), P(-11, -3)]) | c.poly([P(5, -6), P(10, -8), P(14, -7), P(13, -3), P(7, -3)]),
           "N1")
    ex, ey = P(9, -6)
    b.dots([(ex, ey), (ex + 1, ey), (ex + 2, ey), (ex + 3, ey), (ex + 1, ey + 1), (ex + 2, ey + 1)], "F3")
    b.dots([(ex + 1, ey), (ex + 2, ey)], "F5")
    b.dots([(ex + 2, ey)], "F6")
    ex, ey = P(-7, -5)
    b.dots([(ex, ey), (ex + 1, ey), (ex + 2, ey)], "F2")
    # flat nostrils, the set mouth of an underbite, a notch of scar on the brow
    b.dots([P(3, 7), P(4, 7), P(8, 6), P(9, 6)], skin[0])
    b.over(c.line(P(-8, 13), P(11, 12), 1.0), "N2")
    b.dots([P(-9, 13), P(-10, 14), P(12, 13), P(13, 14)], "N2")
    b.dots([P(-4, -13), P(-3, -12), P(-3, -11), P(-2, -10)], skin[1])
    # a small ear on the near side
    ear = c.ellipse(*P(-16, -1), 3.5, 5.5)
    b.add(ear, skin, bulge=2.5, cast=0, lit=-0.1)

    # --- iron collar
    col = c.capsule((54, 84), (98, 84), 4.0)
    b.add(col, iron_t, z=ridge(c, (54, 84), (98, 84), 4.5, 4), cast=3, rim=False)
    b.dots([(60, 83), (61, 83), (70, 83), (71, 83), (80, 83), (81, 83), (90, 83), (91, 83)], rivet[0])

    # --- near shoulder, a boulder with a lit top and its own shadow beneath
    sh = c.ellipse(34, 108, 30, 22)
    # brown leather, as the in-game body (the Iron Warden's is plate): the lower third of the card is the leather torso
    sh_t = hump_t if iron else hide
    b.add(sh, sh_t, z=toplit(sh, 7, up=0.5, left=0.8, tilt=0.03), cast=6, th=TH, smooth=1.0)
    up_ = toplit(sh, 99, up=1.0, left=9, right=9, down=9, tilt=0)
    b.over(sh & (up_ > 0) & (up_ <= 3) & (c.X < 50), sh_t[4])
    # the leather wrap buckled over the shoulder (iron bands on the Iron Warden)
    wrap = c.poly([(8, 92), (16, 88), (60, 104), (58, 112)]) & sh
    wrap2 = c.poly([(4, 106), (10, 101), (44, 119), (30, 121)]) & sh
    wrap_t = hide if iron else ["W1", "W1", "W2", "W2", "W3"]      # dark straps over the lighter leather
    for wm in (wrap, wrap2):
        b.add(wm, wrap_t, z=toplit(wm, 3, up=0.8), th=(0.2, 0.42, 0.66, 0.9), cast=2, rim=False, lit=0.1)
    for x, y in ((18, 93), (30, 97), (42, 101), (53, 105), (14, 109), (26, 115)):
        b.dots([(x, y), (x + 1, y)], rivet[0] if iron else "N6")

    # --- the raised arm, manacle, fist and key ring
    arm = c.capsule((100, 124), (111, 62), 13, 8)
    sleeve_t = arm_t if iron else hide          # a leather sleeve on the raised arm; the fist stays bare
    band_t = hide if iron else ["W1", "W1", "W2", "W2", "W3"]
    b.add(arm, sleeve_t, z=ridge(c, (100, 124), (111, 62), 13, 10, 8, 7) + ridge(c, (104, 110), (110, 70), 2, -1.2), cast=4,
          lit=0.06)
    # leather wraps wound up the forearm
    for k, t in enumerate((0.22, 0.42, 0.62)):
        wx, wy = 100 + 11 * t, 124 - 62 * t
        hw = 13 - 5 * t + 1
        band = c.capsule((wx - hw, wy + 2.5), (wx + hw, wy - 2.5), 2.0) & arm
        b.add(band, band_t, z=ridge(c, (wx - hw, wy + 2.5), (wx + hw, wy - 2.5), 3.0, 2.6), th=(0.2, 0.42, 0.66, 0.9), cast=2,
              rim=False, lit=0.12)
        if iron:
            b.dots([(wx - 4, wy), (wx - 3, wy), (wx + 3, wy - 1), (wx + 4, wy - 1)], rivet[0])
    b.add(c.capsule((103, 60), (119, 58), 4.2), iron_t, z=ridge(c, (103, 60), (119, 58), 4.6, 4), cast=3)
    b.dots([(106, 59), (107, 59), (115, 58), (116, 58)], "N7")
    b.add(c.capsule((109, 54), (110, 42), 7, 8), arm_t, bulge=5, cast=0)
    fist = c.ellipse(111, 31, 12, 9) | c.rect(101, 29, 122, 39)
    zf = ball(c, 111, 33, 13, 11, 7)
    for x in (103, 108, 113, 118):
        zf = zf + ridge(c, (x, 24), (x, 33), 2.6, 2.4)
    b.add(fist, arm_t, z=zf, cast=2, th=(0.26, 0.48, 0.70, 0.90))
    b.over(c.rect(105, 25, 105, 32) | c.rect(110, 24, 110, 32) | c.rect(115, 25, 115, 32), arm_t[0])
    th_ = c.capsule((102, 36), (117, 37), 3.0)
    b.add(th_, arm_t, z=ridge(c, (102, 36), (117, 37), 3.4, 3.2), cast=2, lit=0.06)
    ring = c.ellipse(111, 48, 9, 9) & ~c.ellipse(111, 48, 6.4, 6.4)
    b.add(ring, iron_t[1:], bulge=2, cast=0, rim=False, clean=False)
    for kx, ky, ln, lean in ((105, 56, 20, -3), (112, 58, 26, 1), (118, 55, 17, 3)):
        tx, ty = kx + lean, ky + ln
        b.add(c.capsule((kx, ky), (tx, ty), 1.5), key, bulge=1, cast=0, rim=False, clean=False)
        b.add(c.ellipse(kx, ky, 3.2, 3.2) & ~c.ellipse(kx, ky, 1.2, 1.2), key, bulge=1, cast=0, rim=False, clean=False)
        b.add(c.rect(tx, ty - 7, tx + 4, ty - 5) | c.rect(tx, ty - 3, tx + 4, ty - 1), key, bulge=1, cast=0, rim=False,
              clean=False)

    if catcher:
        # a net of knotted cord sagging from the key fist to the shoulder
        knots = []
        for row, (sag, y0) in enumerate(((6, 46), (10, 58), (14, 70), (18, 82))):
            pts = []
            for k in range(7):
                t = k / 6.0
                x = 2 + t * 50
                y = y0 + 8 - t * 14 + sag * 2.4 * t * (1 - t)
                pts.append((x, y))
            for p0, p1 in zip(pts[:-1], pts[1:]):
                b.over(c.line(p0, p1, 1.0) & hump, "W6")
            knots.append(pts)
        for r0, r1 in zip(knots[:-1], knots[1:]):
            for k in range(1, 6):
                p0, p1 = r0[k], r1[k + (1 if k % 2 else -1) * 0]
                b.over(c.line(p0, (p1[0] + (2 if k % 2 else -2), p1[1]), 1.0) & hump, "W5")
        for pts in knots:
            for (x, y) in pts[1:-1]:
                b.dots([(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)], "N8")
        # a rat riding the hump
        b.add(c.ellipse(26, 9, 10, 6), iron_t[1:], z=ball(c, 26, 10, 10, 7, 5), cast=0)
        b.add(c.capsule((33, 9), (45, 13), 4.5, 2), iron_t[1:], bulge=3)
        b.add(c.ellipse(31, 3, 3, 3), ["W3", "W4", "W5", "W5"], bulge=2)
        b.dots([(38, 9), (39, 9), (38, 10)], "F3")
        b.dots([(46, 13), (47, 13)], "W5")
        b.add(c.chain([(17, 11), (9, 15), (6, 23), (9, 30)], [1.6, 1.4, 1.2, 1.0]), ["W2", "W3", "W4", "W5"],
              bulge=1, clean=False)
    img = b.render(rim_key=rim, rim_y=80, rim_side_y=48, shadow_cut=(1.0, 0.62, 162.0))
    return inner_rim(img, rim) if iron else img


def inner_rim(img, rim_key):
    """The Iron Warden's forge-light rim, moved off the silhouette: the row
    of rim that touches the Ink outline goes back to dark iron, so the
    outline is Ink over iron (bible 8.2) and the orange is a line inside."""
    from kit import pix
    a = np.array(img)
    op = a[..., 3] == 255
    pad = np.pad(op, 1)
    edge = op & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])      # the Ink ring
    pe = np.pad(edge, 1)
    near = pe[:-2, 1:-1] | pe[2:, 1:-1] | pe[1:-1, :-2] | pe[1:-1, 2:]
    is_rim = np.all(a[..., :3] == pix.RGB[rim_key], axis=-1) & op
    a[is_rim & near, :3] = pix.RGB["N3"]
    from PIL import Image
    return Image.fromarray(a, "RGBA")
