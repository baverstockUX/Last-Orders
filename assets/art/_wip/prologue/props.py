#!/usr/bin/env python3
"""Hand-drawn road props for the prologue (opening-story.md Scene 3; round 2
fixes from production/qa/evidence/prologue/critics/round1, item 7).

Each prop is drawn shape by shape on its own transparent canvas, to sit
beside the 48 px Newcomer (art bible 5.1): ground contact on the bottom row,
1 px Ink N1 outer outline (bible 8.2), top key light with 3 tones plus a
highlight per material (4.6 rules 1 and 2), binary alpha, no orphan pixels.
Master palette only, except the warm lights, which use the Hearthlight H
ramp (the asset's one accent ramp, 4.2): the cart's lantern and the far
light. No Ember red or Flame anywhere (4.3: an Ember point in a tree reads
as an eye).

  prop_prologue-cart.png        farm cart turned back (shafts to the left,
                                the way it came), lantern on its tail pole
  prop_prologue-shrine.png      stone wayside pillar (round 4): stepped
                                base, Wine ribbon bow, arched niche, carved
                                roundel, slate cap; a dead candle centred,
                                a die rolled from a tipped dice cup
  prop_prologue-signpost.png    leaning post, two blank arms
  prop_prologue-tree.png        bare tree leaning hard with the wind
  prop_prologue-waymark-N.png   24 x 32 standing stones cut with N tally
                                notches (7, 5, 3, 1), never numerals
  prop_prologue-farlight.png    48 x 24: a farmhouse with every opening lit
                                on a far hill crest, faded in by the game
                                near the end

Deterministic. Usage: python3 props.py
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tools"))
from pal import RGB, rgba, outline, sweep, put  # noqa: E402

OUT = os.path.abspath(os.path.join(HERE, "..", "..", "scenes", "prologue"))


class Pad:
    """A material-id canvas: draw shapes as material names, then shade each
    material with its ramp and render to RGBA."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.img = Image.new("L", (w, h), 0)
        self.d = ImageDraw.Draw(self.img)
        self.mats = {}

    def mid(self, name):
        if name not in self.mats:
            self.mats[name] = len(self.mats) + 1
        return self.mats[name]

    def poly(self, pts, m):
        self.d.polygon([tuple(p) for p in pts], fill=self.mid(m))

    def rect(self, x0, y0, x1, y1, m):
        """Inclusive corners."""
        self.d.rectangle([x0, y0, x1, y1], fill=self.mid(m))

    def ellipse(self, x0, y0, x1, y1, m, width=None):
        if width:
            self.d.ellipse([x0, y0, x1, y1], outline=self.mid(m), width=width)
        else:
            self.d.ellipse([x0, y0, x1, y1], fill=self.mid(m))

    def line(self, pts, m, width=1):
        self.d.line([tuple(p) for p in pts], fill=self.mid(m), width=width)

    def px(self, x, y, m):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.img.putpixel((x, y), self.mid(m))

    def ids(self):
        return np.asarray(self.img)


def shade(ids, mid, ramp, top=1, bottom=1, a=None, side=None):
    """ramp = (dark, shadow, body, light). Pixels of material mid whose upper
    neighbour is another material get the light tone (top rows), pixels near
    the lower edge the shadow tone, the very bottom row the dark tone."""
    m = ids == mid
    h, w = m.shape
    out = np.full(m.shape, 2, np.int8)
    # Distance from the top edge of the material, per column.
    up = np.zeros(m.shape, int)
    run = np.zeros(w, int)
    for y in range(h):
        run = np.where(m[y], run + 1, 0)
        up[y] = run
    dn = np.zeros(m.shape, int)
    run = np.zeros(w, int)
    for y in range(h - 1, -1, -1):
        run = np.where(m[y], run + 1, 0)
        dn[y] = run
    out[(up <= top) & m] = 3
    out[(dn <= bottom + 1) & m & (out != 3)] = 1
    out[(dn == 1) & m & (up > top + 1)] = 0
    if side is not None:
        # A shadow column on the far side (the side away from the camera
        # light), used on round forms only.
        x0 = side
        out[:, x0:][m[:, x0:] & (out[:, x0:] == 2)] = 1
    if a is not None:
        for k in range(4):
            a[m & (out == k)] = rgba(ramp[k])
    return out


def render(p, ramps, extra=None):
    """ramps: material name -> (dark, shadow, body, light) or a single colour
    name (flat). extra(a, ids) draws details after shading."""
    ids = p.ids()
    a = np.zeros((p.h, p.w, 4), np.uint8)
    for name, mid in p.mats.items():
        r = ramps[name]
        if isinstance(r, str):
            a[ids == mid] = rgba(r)
        elif isinstance(r, dict):
            shade(ids, mid, r["ramp"], r.get("top", 1), r.get("bottom", 1), a)
        else:
            shade(ids, mid, r, 1, 1, a)
    if extra:
        extra(a, ids, p)
    return a


def finish(a, keep=None):
    """Ink outline outside the shape (the bottom row stays open: ground
    contact), then an orphan sweep."""
    a = sweep(a, passes=3, keep=keep)
    a = outline(a, "N1", open_bottom=True)
    return sweep(a, passes=2, keep=keep)


def pad_canvas(a, pad=1):
    """Add a transparent border for the outline, keep the bottom row as the
    ground contact."""
    h, w = a.shape[:2]
    b = np.zeros((h + pad, w + 2 * pad, 4), np.uint8)
    b[pad:, pad:pad + w] = a
    return b


def trim(a):
    op = a[..., 3] > 0
    ys, xs = np.nonzero(op)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


# Section: cart

def cart():
    W, H = 70, 50
    p = Pad(W, H)
    gy = H - 1  # ground row
    # Shafts to the left, resting on the ground (the way it came).
    p.line([(6, gy - 1), (24, gy - 20)], "wood", 2)
    p.line([(2, gy), (8, gy)], "wood", 1)
    # Bed: planks over the axle.
    p.rect(18, 26, 60, 33, "wood")
    p.rect(20, 34, 58, 35, "dark")
    # Side boards with a top rail.
    p.rect(19, 22, 59, 25, "board")
    # Canvas cover over the load: a rounded hump.
    p.poly([(21, 22), (22, 14), (26, 9), (34, 6), (46, 6), (54, 9), (58, 14), (58, 22)], "canvas")
    # Tail pole and lantern arm on the right (the trailing side).
    p.rect(61, 6, 62, 33, "pole")
    p.rect(61, 5, 67, 6, "pole")
    # Wheel: rim, spokes, hub.
    cx, cy, r = 40, gy - 12, 12
    p.ellipse(cx - r, cy - r, cx + r, cy + r, "rim", width=2)
    for k in range(4):
        ang = math.pi * k / 4
        dx, dy = round((r - 2) * math.cos(ang)), round((r - 2) * math.sin(ang))
        p.line([(cx - dx, cy - dy), (cx + dx, cy + dy)], "spoke", 1)
    p.ellipse(cx - 2, cy - 2, cx + 2, cy + 2, "hub")
    ramps = {
        "wood": ("W1", "W1", "W2", "W3"),
        "dark": "W1",
        "board": ("W1", "W2", "W2", "W3"),
        "canvas": {"ramp": ("N3", "N4", "N5", "N6"), "top": 2, "bottom": 2},
        "pole": ("W1", "W1", "W2", "W3"),
        "rim": ("W1", "W1", "W2", "W3"),
        "spoke": "W2",
        "hub": ("N3", "N3", "N4", "N5"),
    }

    def extra(a, ids, p):
        # Rope ties across the canvas (Char, 1 px wide, full height runs).
        for x in (30, 42, 52):
            for y in range(7, 22):
                if ids[y, x] == p.mats["canvas"] and a[y, x, 3]:
                    if (y - 7) % 1 == 0:
                        a[y, x] = rgba("W1")
        # A fold shadow on the canvas: a second Ash band low on the hump.
        for x in range(23, 57):
            for y in range(17, 19):
                if ids[y, x] == p.mats["canvas"] and tuple(a[y, x, :3]) == RGB["N5"]:
                    a[y, x] = rgba("N4")
        # Plank seams on the bed (Char, the material's darkest tone).
        for x in (28, 38, 48):
            for y in range(27, 33):
                a[y, x] = rgba("W1")
        # Lantern hanging from the arm: iron frame, warm glass.
        lx = 65
        for y in range(7, 9):
            a[y, lx] = rgba("N4")
        rows = [" NNN ", "NH5HN", "NH6HN", "NH6HN", "NH5HN", " NNN "]
        key = {"N": "N2", "H": "H4", "5": "H5", "6": "H6"}
        for dy, line in enumerate(rows):
            for dx, ch in enumerate(line):
                if ch != " ":
                    a[9 + dy, lx - 2 + dx] = rgba(key[ch])
    a = render(p, ramps, extra)
    lantern = np.zeros(a.shape[:2], bool)
    lantern[7:16, 62:69] = True
    a = finish(pad_canvas(a), keep=np.pad(lantern, ((0, 1), (1, 1))))
    return a


# Section: shrine

def shrine():
    """Round 4 (critic A item 7 fix 2, critic B item 7 fixes 1 and 2): a
    sacred stone pillar, not a box on a post. A stepped stone base, a
    coursed stone shaft with a Wine (F1/F2) ribbon tied round it, a
    projecting lit sill ledge (N6 top, N3 underside), and a pillar head with
    a round-arched niche (1 px Soot voussoir ring, Ink under the arch, Soot
    back wall), a carved roundel (a raised sun-disc boss) under a low slate
    cap (a plain pitched gable since round 5), and a stone ball finial. Lit
    from the top only (round 5): N6 on the cap's slopes, the ledge top and
    the base steps, Umbra under the eave and the ledge, both sides Ash. On the sill: the dead candle centred in the niche (Bone,
    Soot wick, a drip pooling to its right, no flame); to its left a die
    (Bone top, Pewter faces, an Ink pip) rolled out of a flared leather dice
    cup that lies tipped on the ledge, base raised, mouth (Tan rim, Ink
    inside, one Honey glint) towards the die. 34 x 54 before the outline,
    36 x 55 shipped, as before."""
    W, H = 34, 54
    p = Pad(W, H)
    gy = H - 1
    # Stepped base, shaft and head (one stone), ledge, cap, finial.
    p.rect(3, 50, 30, gy, "base")
    p.rect(5, 47, 28, 49, "base2")
    p.rect(7, 13, 26, 46, "stone")
    p.rect(2, 29, 31, 31, "ledge")
    # Round 5 (round 4 B 7.3): a plain pitched gable, no stepped overhang.
    p.poly([(5, 9), (16, 3), (17, 3), (28, 9)], "cap")
    p.rect(7, 10, 26, 12, "stone")
    p.ellipse(14, 0, 19, 4, "ball")
    ramps = {
        "base": {"ramp": ("N2", "N3", "N4", "N5"), "top": 1, "bottom": 1},
        "base2": {"ramp": ("N3", "N3", "N4", "N5"), "top": 1, "bottom": 1},
        "stone": {"ramp": ("N3", "N3", "N4", "N5"), "top": 0, "bottom": 0},
        "ledge": ("N3", "N3", "N5", "N6"),
        "cap": {"ramp": ("N2", "N2", "N4", "N6"), "top": 1, "bottom": 1},
        "ball": {"ramp": ("N3", "N3", "N4", "N6"), "top": 1, "bottom": 1},
    }

    def extra(a, ids, p):
        def put(x, y, c):
            a[y, x] = rgba(c)
        # Round 5 (round 4 B 5.2 and 7.1, bible 4.6.1): top key only. Both
        # side columns stay the body Ash N4; the stone just under the
        # cap's eave and under the ledge is in Umbra shade, and the base
        # steps keep their Dusk tops.
        a[10, 7:27] = rgba("N3")
        a[32, 7:27] = rgba("N3")
        # Masonry courses on the shaft, offset joints (N3).
        for y, jx in ((37, 13), (42, 20)):
            a[y, 9:25] = rgba("N3")
            a[y - 4:y, jx] = rgba("N3")
        # The niche: a round arch over x 11 to 22, rows 14 to 28.
        niche = np.zeros(a.shape[:2], bool)
        for y in range(14, 29):
            if y == 14:
                niche[y, 14:20] = True
            elif y == 15:
                niche[y, 12:22] = True
            else:
                niche[y, 11:23] = True
        ring = np.zeros_like(niche)
        pad = np.pad(niche, 1)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                ring |= pad[1 + dy:1 + dy + niche.shape[0], 1 + dx:1 + dx + niche.shape[1]]
        ring &= ~niche
        ring[29:] = False
        a[ring] = rgba("N2")
        a[niche] = rgba("N2")
        for y in range(14, 29):
            xs = np.nonzero(niche[y])[0]
            if y <= 17:
                a[y, xs] = rgba("N1")          # shadow under the arch
            else:
                a[y, xs[0]] = rgba("N1")       # both jambs in shade
                a[y, xs[-1]] = rgba("N1")
        # The carved roundel under the cap: a raised boss, lit top left.
        rnd = [".AAAA.",
               "ABBBBA",
               "BBBBBB",
               "CBBBBC",
               ".CCCC."]
        for dy, line in enumerate(rnd):
            for dx, ch in enumerate(line):
                if ch != ".":
                    put(14 + dx, 9 + dy, {"A": "N6", "B": "N5", "C": "N3"}[ch])
        # The Wine ribbon tied round the shaft as a cloth band (F2 over F1).
        # Round 6 (round 5 A 7.1, B 7.3): no red run down the stone, which
        # read as blood. A tied bow at the front (two F2 loops, F3 lit tops, Ink
        # holes round a Maroon knot), and two short tails that flutter out
        # sideways at about 30 degrees, each ending in a forked cut (two
        # prongs round a 1 px notch). No vertical red run over 3 px; the
        # left tail droops, the right one lifts on the wind.
        a[33, 7:27] = rgba("F2")
        a[34, 7:27] = rgba("F1")
        # Grid rows 32 to 39 from x 9: 3 Scarlet F3 (the loops' lit tops,
        # cloth catching the top light), 2 Wine F2, 1 Maroon F1, k Ink (the
        # loop holes).
        bow = {
            32: "....33....33",
            33: "...22k2112k22",
            34: "...22k2112k22",
            35: "....112112112",
            36: ".....222.2222",
            37: "222222.....22222",
            38: ".11..........11",
            39: "11............11",
        }
        key = {"3": "F3", "2": "F2", "1": "F1", "k": "N1"}
        for y, run in bow.items():
            for i, ch in enumerate(run):
                if ch in key:
                    put(9 + i, y, key[ch])
        # The dead candle, centred (x 16 and 17), on a drip pool.
        for y in range(22, 28):
            put(16, y, "N7")
            put(17, y, "N6")
        put(16, 22, "N6")
        put(16, 20, "N1")
        put(16, 21, "N1")
        for x in range(16, 20):
            put(x, 28, "N7")
        put(18, 27, "N7")
        put(18, 26, "N7")
        put(19, 28, "N6")
        # The die, rolled 1 px clear of the cup's mouth: Bone top, Pewter
        # front, Dusk side, a 1 x 2 Ink pip.
        die = ["TTS",
               "PKS",
               "PKS",
               "PPS"]
        for dy, line in enumerate(die):
            for dx, ch in enumerate(line):
                put(13 + dx, 25 + dy, {"T": "N7", "P": "N6", "K": "N1", "S": "N5"}[ch])
        # Round 5 (round 4 A 7.1, B 7.3): a tall, flared leather dice cup,
        # clearly conical, lying tipped on the ledge. Its lower side lies
        # flat on the ledge; its upper side rises from a 3 px closed end
        # (Bark, x 2, the ledge's end, so it sits on it) to the 7 px mouth, which faces the die
        # as an upright oval ring: Tan W4 rim 4 x 7 round a 2 x 4 Ink void,
        # two Honey W5 pixels on top (one alone would be swept as an orphan). Oak W3 top line, Dark oak W2 body,
        # Bark W1 underside; no bands.
        cup = [".......GG.",
               "....TTRKKR",
               "..TTOORKKR",
               "BOOOOORKKR",
               "BOOOOORKKR",
               "BDDDDDRRRR",
               ".DDDDD.RR."]
        key = {"T": "W3", "O": "W2", "D": "W1", "B": "W1", "R": "W4", "K": "N1", "G": "W5"}
        cm = np.zeros(a.shape[:2], bool)
        for dy, line in enumerate(cup):
            for dx, ch in enumerate(line):
                if ch != ".":
                    put(2 + dx, 22 + dy, key[ch])
                    cm[22 + dy, 2 + dx] = True
        dm = np.zeros_like(cm)
        dm[25:29, 13:16] = True
        candle = np.zeros_like(cm)
        candle[20:29, 16:20] = True
        pad = np.pad(cm | dm, 1)
        nb = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
        edge = nb & ~(cm | dm | candle) & (ids > 0)
        edge[29:] = False
        a[edge] = rgba("N1")
        # Lichen on the base.
        a[gy - 1, 4:7] = rgba("L1")
        a[gy - 2, 4:6] = rgba("L1")
        a[gy - 1, 26:29] = rgba("L2")
    a = render(p, ramps, extra)
    keep = np.zeros(a.shape[:2], bool)
    keep[0:47, 0:34] = True
    a = finish(pad_canvas(a), keep=np.pad(keep, ((0, 1), (1, 1))))
    return a


# Section: signpost

def signpost():
    W, H = 34, 54
    p = Pad(W, H)
    gy = H - 1
    # Leaning post: 3 px wide, 3 px off vertical over its height.
    for y in range(4, H):
        off = round(3 * (gy - y) / (gy - 4))
        x = 15 + off
        p.rect(x, y, x + 2, y, "post")
    # Upper arm points right and up a touch; lower arm points left.
    p.poly([(17, 9), (29, 7), (32, 9), (30, 12), (18, 14)], "arm")
    p.poly([(16, 20), (4, 21), (1, 24), (4, 26), (16, 25)], "arm2")
    # A stone wedge at the foot.
    p.rect(11, gy - 2, 15, gy, "stone")
    p.rect(17, gy - 1, 20, gy, "stone")
    ramps = {
        "post": ("W1", "W1", "W2", "W3"),
        "arm": {"ramp": ("W1", "W2", "W3", "W4"), "top": 1, "bottom": 1},
        "arm2": {"ramp": ("W1", "W2", "W3", "W4"), "top": 1, "bottom": 1},
        "stone": ("N3", "N3", "N4", "N5"),
    }

    def extra(a, ids, p):
        # Weathered grain on the arms: a 3 px Dark oak streak each.
        for (x, y) in ((22, 10), (23, 10), (24, 10), (8, 23), (9, 23), (10, 23)):
            if a[y, x, 3]:
                a[y, x] = rgba("W2")
        # Nail heads where the arms meet the post (2 px, Ash).
        for (x, y) in ((18, 10), (18, 11), (17, 22), (17, 23)):
            a[y, x] = rgba("N4")
    a = render(p, ramps, extra)
    return finish(pad_canvas(a))


# Section: tree

def tree():
    W, H = 84, 100
    p = Pad(W, H)
    gy = H - 1
    rnd = random.Random(5)
    # Trunk: a tapered curve leaning left (the wind blows from the right).
    pts = []
    for i in range(41):
        t = i / 40
        x = 50 - 18 * t ** 1.6 + 2 * math.sin(t * 5)
        y = gy - 62 * t
        pts.append((x, y))
    for i, (x, y) in enumerate(pts):
        wdt = 9 - 6 * (i / 40)
        p.rect(round(x - wdt / 2), round(y), round(x + wdt / 2), round(y) + 1, "bark")
    # Root flare.
    p.poly([(38, gy), (44, gy - 6), (56, gy - 6), (62, gy)], "bark")

    def branch(x, y, ang, ln, wdt, depth):
        if depth == 0 or ln < 3:
            return
        segs = max(2, int(ln / 3))
        cx, cy = x, y
        for s in range(segs):
            ang += rnd.uniform(-0.25, 0.25)
            # The wind bends every limb leftwards.
            ang = ang * 0.92 + (-2.4) * 0.08 if ang < -1.57 else ang * 0.88 + (-2.2) * 0.12
            nx = cx + math.cos(ang) * ln / segs
            ny = cy + math.sin(ang) * ln / segs
            p.line([(round(cx), round(cy)), (round(nx), round(ny))], "bark" if wdt >= 2 else "twig", max(1, round(wdt)))
            cx, cy = nx, ny
            wdt *= 0.85
        n = 2 if depth > 1 else rnd.choice((1, 2))
        for k in range(n):
            branch(cx, cy, ang + rnd.uniform(-0.8, 0.6), ln * rnd.uniform(0.5, 0.7), max(1, wdt * 0.75), depth - 1)

    top = pts[-1]
    branch(top[0], top[1], -2.0, 26, 5, 3)
    branch(top[0] + 1, top[1] + 2, -1.2, 22, 4, 3)
    branch(pts[22][0], pts[22][1], -0.8, 18, 3.5, 3)
    branch(pts[28][0], pts[28][1], -2.7, 18, 3.5, 2)
    branch(pts[12][0], pts[12][1], -2.9, 12, 3, 2)
    ramps = {
        "bark": {"ramp": ("N2", "N3", "N3", "N4"), "top": 1, "bottom": 1},
        "twig": "N3",
    }

    def extra(a, ids, p):
        # Bark seams: short Soot runs down the trunk (3 px or longer).
        for (x0, y0, ln) in ((47, gy - 22, 6), (44, gy - 38, 5), (49, gy - 10, 4)):
            for dy in range(ln):
                if a[y0 + dy, x0, 3]:
                    a[y0 + dy, x0] = rgba("N2")
        # A hollow in the trunk: Ink, no light colour in it (no eye).
        for (x, y) in ((44, gy - 30), (45, gy - 30), (44, gy - 29), (45, gy - 29), (44, gy - 28)):
            a[y, x] = rgba("N1")
        # Round 3 (critic A item 7 fix 4): a 1 px Dusk lit line along the
        # upper side of the trunk and the main limbs (the top key): every
        # bark pixel with open air above it, or above and to the right
        # (the trunk leans left, so its right flank faces up).
        bark = ids == p.mats["bark"]
        air = ids == 0
        up = np.zeros_like(air)
        up[1:] = air[:-1]
        upr = np.zeros_like(air)
        upr[1:, :-1] = air[:-1, 1:]
        lit = bark & (up | upr)
        lit[gy - 8:] = False
        a[lit] = rgba("N4")
    a = render(p, ramps, extra)
    a = trim(a)
    # Re-seat on the ground row.
    return finish(pad_canvas(a))


# Section: waymarks

# Round 3, second pass: the round 2 stones (and the first round 3 pass,
# 13 to 20 px wide with face cuts) still read as headstones in the
# composite. These are standing stones of the ogham kind: tall and narrow
# (9 to 11 px at the foot, 5 to 6 at the top, height 2.5 to 3 times the
# width), leaning, with a chipped point instead of a shoulder, and the tally
# cut into the lit left edge as short slanted notches that bite through the
# silhouette (a notched post, not writing on a face). Round 5: every
# stone carries its plain count of separate cuts (7, 5, 3, 1), no gate
# slash; see STONES. Nothing else on the face.
STONES = {
    # n: foot and top width, lean (+ leans right), top row, peak offset
    # from the left edge (0..1), cut rows. Round 5 (round 4 A 7.2, B 7.2):
    # the true count of separate cuts, no five-gate slash. Each cut is one
    # Soot N2 row, 3 px long from the edge, with a Pewter N6 lip under it
    # and lit stone between: 3-row pitch on the 7-stone (it has the room
    # for no more), 4-row pitch on the others.
    7: dict(foot=12, top=7, lean=-2, top_y=1, peak=0.7, rows=(5, 8, 11, 14, 17, 20, 23)),
    5: dict(foot=10, top=6, lean=2, top_y=3, peak=0.3, rows=(8, 12, 16, 20, 24)),
    3: dict(foot=9, top=5, lean=-1, top_y=5, peak=0.6, rows=(10, 14, 18)),
    1: dict(foot=9, top=5, lean=1, top_y=6, peak=0.4, rows=(14,)),
}


def waymark(n, seed=None):
    W, H = 24, 32
    s = STONES[n]
    a = np.zeros((H, W, 4), np.uint8)
    body = np.zeros((H, W), bool)
    edges = {}
    t0 = s["top_y"]
    for y in range(t0, H):
        f = (y - t0) / float(H - 1 - t0)
        width = s["top"] + (s["foot"] - s["top"]) * f
        c = 12.0 + s["lean"] * (1 - f)
        l = int(round(c - width / 2))
        r = int(round(c + width / 2)) - 1
        edges[y] = (l, r)
        body[y, l:r + 1] = True
    # The chipped point: the top 4 rows narrow to a peak set off centre.
    l, r = edges[t0 + 4]
    px = l + int(round(s["peak"] * (r - l)))
    for y in range(t0, t0 + 4):
        k = t0 + 4 - y                   # 4 at the top row, 1 just above
        ll, rr = edges[y]
        lo = max(ll, px - (4 - k) - 1)
        hi = min(rr, px + (4 - k) + (0 if k > 2 else 1))
        body[y] = False
        body[y, lo:hi + 1] = True
    a[body] = rgba("N4")
    # Round 5 (round 4 B 5.2 and 7.1, bible 4.6.1): a top key only. Both
    # sides the body Ash N4; the crown's top row in each column Pewter N6
    # and the row under it Dusk N5, right across the stone.
    for x in range(W):
        ys = np.nonzero(body[:, x])[0]
        if len(ys):
            a[ys[0], x] = rgba("N6")
            a[ys[0] + 1, x] = rgba("N5")
    # Round 4 (critic A item 7 fixes 1 and 3, critic B item 7 fix 3): the
    # notches are cuts, not Ink bites. Each is 3 px deep from the lit left
    # edge, cut in Umbra N3 (the edge pixel included, so the silhouette
    # stays whole), with a 3 px Pewter N6 lip on the row below (the cut's
    # lower face, catching the sky), then 2 rows of lit stone before the
    # next. Grass first, so the N3 underside sits just above it.
    rnd = random.Random(n * 7 + 1)
    grass = {}
    for x in range(W):
        if body[H - 1, x]:
            grass[x] = rnd.choice((2, 2, 3, 3, 4))
    # The underside: the 2 stone rows above the grass in each column in N3,
    # so the stone sits in the ground.
    for x, h in grass.items():
        for y in range(H - h - 2, H - h):
            if body[y, x]:
                a[y, x] = rgba("N3")
    for y in s["rows"]:
        l = np.nonzero(body[y])[0][0]
        a[y, l:l + 3] = rgba("N2")
        l1 = np.nonzero(body[y + 1])[0][0]
        a[y + 1, l1:l1 + 3] = rgba("N6")
    # Grass at the sunk foot (2 to 4 px tufts).
    for x, h in grass.items():
        for y in range(H - h, H):
            a[y, x] = rgba("L1")
        if h >= 3:
            a[H - h, x] = rgba("L2")
    a = outline(a, "N1", open_bottom=True)
    return join_outline(a)


def join_outline(a):
    """Where the outline steps diagonally, a lone Ink pixel would be swept
    as an orphan: join each to its diagonal Ink neighbour through the
    transparent corner pixel, so the outline stays closed."""
    ink = np.all(a[..., :3] == RGB["N1"], -1) & (a[..., 3] > 0)
    h, w = ink.shape
    for y in range(h):
        for x in range(w):
            if not ink[y, x]:
                continue
            if any(0 <= y + dy < h and 0 <= x + dx < w and ink[y + dy, x + dx]
                   for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                continue
            for dx, dy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
                if 0 <= y + dy < h and 0 <= x + dx < w and ink[y + dy, x + dx]:
                    for cy, cx in ((y, x + dx), (y + dy, x)):
                        if a[cy, cx, 3] == 0:
                            a[cy, cx] = rgba("N1")
                            ink[cy, cx] = True
                            break
                    break
    return a


# Section: far light

def farlight():
    """Round 3 (structural decision 2; critic A item 7 fix 1, critic B item
    6 fix 1): a small gabled farmhouse standing on the crest, 48 x 24. An
    Ink house with a gable end on the left, a chimney and a low byre on the
    right, set into a Soot hump of the ridge itself (the wet mid ridge's own
    colour, with its Umbra lip), so its foot merges into the hill with no
    gap and no flat underside. Three lit windows of unequal size and
    spacing, one of them in the gable, so they never make a face: a 2 x 2
    in the gable, a 3 x 2 (Hearthlight H6 over H5) and a 2 x 2 at the far
    end (H5 over H4). The glow is a flat 2 px band hugging the roof line
    (H2 on the roof, H1 above it), wider than tall, never a dome. Smoke
    leans into the wind (to the right), as the Flagon's does.

    Placement: bottom row on far-layer row FARLIGHT_BASE + 2 (road_far.py),
    left edge at far-layer x FARLIGHT_X, where the mid ridge is flat."""
    W, H = 48, 24
    a = np.zeros((H, W, 4), np.uint8)
    K, S = rgba("N1"), rgba("N2")
    # The ridge hump the house stands in: Soot, an Umbra lip, rising from
    # the crest row (21) at both ends to row 18 under the house.
    for x in range(W):
        e = min(x, W - 1 - x)
        top = 21 - min(3, e // 4)
        a[top:, x] = S
        if e < 14 and (x // 3) % 3 != 0:
            a[top, x] = rgba("N3")
            a[top, min(W - 1, x + 1)] = rgba("N3")
    # The house: steep gable roof (apex 2 px at x 18-19, row 4), eaves on
    # row 12 overhanging 1 px, walls rows 13 to 19.
    for r in range(4, 12):
        a[r, 18 - (r - 4):20 + (r - 4)] = K
    a[12, 9:29] = K
    a[13:20, 10:28] = K
    # A low byre on the right: lean-to roof falling from row 12 to row 15.
    for x in range(28, 41):
        top = 12 + (x - 28) // 4
        a[top:20, x] = K
    # Chimney on the right slope.
    a[4:9, 23:25] = K
    # Hearthlight rim: a 2 px stepped line on the roof's slopes and the
    # chimney top (H2), so the glow hugs the roof line.
    for r in range(3, 11):
        for x in (18 - (r - 3) - 1, 18 - (r - 3), 19 + (r - 3), 20 + (r - 3)):
            if not a[r, x, 3]:
                a[r, x] = rgba("H2")
    a[3, 23:25] = rgba("H2")
    # The band runs on along the byre's low roof (H1), so the glow is a
    # long low line hugging the roofline, wider than tall.
    for x in range(26, 42):
        top = 12 + (x - 28) // 4 if x >= 28 else 11
        if not a[top - 1, x, 3]:
            a[top - 1, x] = rgba("H1")
    # Smoke from the chimney, leaning into the wind (to the right), Umbra,
    # 2 px per row.
    for k, (x, y) in enumerate(((24, 2), (25, 1), (26, 0))):
        a[y, x:x + 2] = rgba("N3")
    # Round 4 (critic A item 6 fix 3, critic B item 6 fix 1): every
    # opening lit, unequal in size, height and spacing (never a pair, never
    # a face), and warm spill on the wall and ground. The 2 x 2 gable window
    # (H5) with an H3 spill row under it; the main window now 3 x 3 (H5 with
    # two H6 pixels top left) with a 1 px H3 sill line under it; a lit door
    # slot, 2 x 5 (H5 over H4), with an H3 and H2 spill on the ground in
    # front of it; and the byre door ajar, 2 x 4 (H4 over H3), with an H2
    # spill pixel row on the ground.
    a[8:10, 18:20] = rgba("H5")
    a[10, 18:20] = rgba("H3")
    a[14:17, 12:15] = rgba("H5")
    a[14, 12:14] = rgba("H6")
    a[17, 12:15] = rgba("H3")
    a[15:20, 21:23] = rgba("H5")
    a[18:20, 21:23] = rgba("H4")
    a[20, 20:24] = rgba("H3")
    a[21, 21:23] = rgba("H2")
    a[15:17, 33:35] = rgba("H4")
    a[17:19, 33:35] = rgba("H3")
    a[20, 32:36] = rgba("H2")
    return a


def wetten(a):
    """Round 3 (critic B item 6 fix 3): the wet twin of a prop for the
    stretch after the rain cuts in. Wood and stone one step darker, moss
    flattened, and a 1 px Damp C4 sheen on every lit top (the first opaque
    non-outline pixel of each column and of each lit run under open air)."""
    a = a.copy()
    step = {"W4": "W3", "W3": "W2", "W2": "W1", "N6": "N5", "N5": "N4", "N4": "N3", "L2": "L1"}
    ms = {k: np.all(a[..., :3] == RGB[k], -1) & (a[..., 3] > 0) for k in step}
    lit = np.zeros(a.shape[:2], bool)
    ink = np.all(a[..., :3] == RGB["N1"], -1)
    op = a[..., 3] > 0
    for x in range(a.shape[1]):
        for y in range(1, a.shape[0] - 1):
            if (op[y, x] and not ink[y, x] and ink[y - 1, x] and (y < 2 or not op[y - 2, x])
                    and op[y + 1, x] and not ink[y + 1, x]):
                lit[y, x] = True
    for k, v in step.items():
        a[ms[k]] = rgba(v)
    a[lit] = rgba("C4")
    return a


def main():
    os.makedirs(OUT, exist_ok=True)
    def save(arr, name):
        # Final orphan sweep over everything, drawn details included.
        Image.fromarray(sweep(arr, passes=10), "RGBA").save(os.path.join(OUT, name))
    save(cart(), "prop_prologue-cart.png")
    save(shrine(), "prop_prologue-shrine.png")
    save(signpost(), "prop_prologue-signpost.png")
    save(tree(), "prop_prologue-tree.png")
    for n in (7, 5, 3, 1):
        save(waymark(n), "prop_prologue-waymark-%d.png" % n)
    save(farlight(), "prop_prologue-farlight.png")
    # Optional wet twins of the props still on screen when the rain cuts in.
    save(wetten(waymark(1)), "prop_prologue-waymark-1-wet.png")
    save(wetten(signpost()), "prop_prologue-signpost-wet.png")
    save(wetten(tree()), "prop_prologue-tree-wet.png")


if __name__ == "__main__":
    main()
