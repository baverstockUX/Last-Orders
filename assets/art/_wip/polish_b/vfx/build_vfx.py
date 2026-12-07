"""build_vfx.py: the painted combat effects (polish B, lane 6D, plan item 6.5).

Small sprite-sheet effects that replace the code-drawn hit sparks, ground
dust and spell bursts of CombatFx: 4 to 6 frames each, strong shapes, three
tones, no outline (art bible 8.2: outlines are for characters, pickups and
icons), master palette only so they read the same in every act (bible 4.2),
alpha 0 or 255. Every frame is drawn from shapes, not scaled or faded:
an effect ends by breaking into pieces, never by going transparent.

Run from the repo root:
    python3 assets/art/_wip/polish_b/vfx/build_vfx.py
Writes assets/art/vfx/vfx_<name>_<variant>_stripNN.png and the evidence
sheets (production/qa/evidence/polish-b/p6-art/vfx/sheet_*.png).
"""
from __future__ import annotations

import math
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(HERE, "..", "..", "acts23"))
import pix  # noqa: E402

OUT = os.path.join(ROOT, "assets", "art", "vfx")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "polish-b", "p6-art", "vfx")


class Cel:
    """One frame: later writes cover earlier ones."""

    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.c = pix.Canvas(w, h)
        self.img = np.full((h, w), "", dtype=object)

    def put(self, mask, key: str):
        self.img[mask] = key

    def cut(self, mask):
        self.img[mask] = ""

    def wedge(self, cx, cy, ang, r0, r1, half_w):
        """A tapered ray from r0 (half_w wide each side) to a point at r1."""
        a = math.radians(ang)
        dx, dy = math.cos(a), math.sin(a)
        px, py = -dy, dx
        return self.c.poly([(cx + dx * r0 + px * half_w, cy + dy * r0 + py * half_w), (cx + dx * r1, cy + dy * r1),
                            (cx + dx * r0 - px * half_w, cy + dy * r0 - py * half_w),
                            (cx + dx * (r0 - half_w), cy + dy * (r0 - half_w))])

    def diamond(self, cx, cy, rx, ry):
        return np.abs(self.c.X - cx) / max(rx, 0.01) + np.abs(self.c.Y - cy) / max(ry, 0.01) <= 1.0

    def image(self) -> Image.Image:
        fig = self.img != ""
        # no single-pixel clusters: a lone pixel grows to a 2 px dash
        out = self.img.copy()
        for y, x in zip(*np.where(fig)):
            k = self.img[y, x]
            lone = True
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    yy, xx = y + dy, x + dx
                    if (dx or dy) and 0 <= yy < self.h and 0 <= xx < self.w and self.img[yy, xx] == k:
                        lone = False
            if lone:
                if x + 1 < self.w and not self.img[y, x + 1]:
                    out[y, x + 1] = k
                elif x > 0:
                    out[y, x - 1] = k
        return pix.to_image(out, out != "")


# --------------------------------------------------------------------------- effects
def hit_spark(tones):
    """Directional slash-star, struck from the left (the code flips it).
    tones: (core, body, tail). Frame 1 is the smear: the blow's whole travel
    drawn as one stretched blade before the star opens."""
    core, body, tail = tones
    w = h = 32
    cx, cy = 13.0, 16.0
    fwd = (-38, 4, 44)
    back = (150, -142)
    frames = []
    # 0: the contact flash, a fat diamond with the first tongues
    f = Cel(w, h)
    for a in fwd:
        f.put(f.wedge(cx, cy, a, 2, 9, 2.6), body)
    f.put(f.diamond(cx, cy, 7, 5), body)
    f.put(f.diamond(cx, cy, 5, 3.4), core)
    frames.append(f)
    # 1: the smear, a long blade through the point of contact
    f = Cel(w, h)
    blade = f.c.poly([(1, 19), (9, 13.5), (22, 12), (31, 13), (23, 16.5), (10, 18.5)])
    f.put(blade, body)
    f.put(f.c.poly([(6, 17), (11, 14.5), (22, 13.5), (28, 14), (21, 15.5), (11, 17)]), core)
    f.put(f.wedge(cx + 4, cy - 1, -42, 2, 10, 2.0), body)
    f.put(f.wedge(cx + 4, cy, 46, 2, 9, 2.0), body)
    f.put(f.c.rect(0, 20, 2, 20) | f.c.rect(3, 21, 4, 21), tail)
    frames.append(f)
    # 2: full reach
    f = Cel(w, h)
    for a, r in zip(fwd, (15, 18, 14)):
        f.put(f.wedge(cx, cy, a, 2, r, 3.2), body)
        f.put(f.wedge(cx, cy, a, 2, r - 5, 1.4), core)
    for a in back:
        f.put(f.wedge(cx, cy, a, 2, 8, 2.2), body)
    f.put(f.diamond(cx, cy, 4.5, 4.5), core)
    frames.append(f)
    # 3: the tongues let go of the centre
    f = Cel(w, h)
    for a, r in zip(fwd, (16, 19, 15)):
        f.put(f.wedge(cx, cy, a, 7, r, 2.4), body)
        f.put(f.wedge(cx, cy, a, 9, r - 3, 0.9), core)
    for a in back:
        f.put(f.wedge(cx, cy, a, 5, 10, 1.5), tail)
    f.put(f.diamond(cx, cy, 2.5, 2.5), body)
    frames.append(f)
    # 4: tips only
    f = Cel(w, h)
    for a, r in zip(fwd, (17, 19.5, 16)):
        f.put(f.wedge(cx, cy, a, 12, r, 1.6), tail)
    frames.append(f)
    # 5: the tips shrink where they are
    f = Cel(w, h)
    for a, r in zip(fwd, (17.5, 19.5, 16.5)):
        x, y = cx + math.cos(math.radians(a)) * r, cy + math.sin(math.radians(a)) * r
        f.put(f.c.rect(x - 1, y - 1, x + 1, y + 1), tail)
    frames.append(f)
    return frames


def _shard(f: Cel, cx, cy, ang, ln, wd):
    """An ice shard: a long kite, blunt at the tail, sharp at the head."""
    a = math.radians(ang)
    dx, dy = math.cos(a), math.sin(a)
    px, py = -dy, dx
    return f.c.poly([(cx - dx * ln * 0.35, cy - dy * ln * 0.35), (cx + px * wd, cy + py * wd),
                     (cx + dx * ln * 0.65, cy + dy * ln * 0.65), (cx - px * wd, cy - py * wd)])


def frost_spark(tones):
    """The buffed (frost) hit: a crystal that cracks into angular shards.
    Its own shape, not a recolour: six-sided, straight-edged, no tongues."""
    core, body, tail = tones
    w = h = 32
    cx, cy = 13.0, 16.0
    fan = (-62, -28, 6, 38, 70)
    frames = []

    def hexagon(f, r, sq=0.8):
        return f.c.poly([(cx + math.cos(math.radians(a)) * r, cy + math.sin(math.radians(a)) * r * sq) for a in range(0, 360, 60)])

    # 0: the flash, a hard-edged crystal
    f = Cel(w, h)
    f.put(hexagon(f, 8), body)
    f.put(hexagon(f, 5.4), core)
    frames.append(f)
    # 1: the smear: one long splinter through the contact
    f = Cel(w, h)
    f.put(f.c.poly([(1, 18), (10, 13), (31, 14), (12, 19)]), body)
    f.put(f.c.poly([(6, 17), (11, 14.5), (26, 14.5), (12, 17.5)]), core)
    f.put(_shard(f, cx + 5, cy - 5, -50, 9, 1.8), body)
    f.put(_shard(f, cx + 5, cy + 4, 52, 8, 1.8), body)
    frames.append(f)
    # 2: the crystal cracks: a fan of shards still joined at the root
    f = Cel(w, h)
    for a, ln in zip(fan, (11, 15, 19, 14, 10)):
        m = _shard(f, cx + math.cos(math.radians(a)) * ln * 0.4, cy + math.sin(math.radians(a)) * ln * 0.4, a, ln, 2.6)
        f.put(m, body)
        f.put(_shard(f, cx + math.cos(math.radians(a)) * ln * 0.36, cy + math.sin(math.radians(a)) * ln * 0.36, a, ln * 0.6, 1.2), core)
    f.put(hexagon(f, 4.2), core)
    f.put(_shard(f, cx - 5, cy - 3, 205, 7, 1.6) | _shard(f, cx - 5, cy + 4, 150, 6, 1.6), tail)
    frames.append(f)
    # 3: angular shards in flight, each a two-tone kite
    f = Cel(w, h)
    for a, ln, d in zip(fan, (7, 9, 10, 8, 7), (10, 12, 14, 12, 10)):
        x, y = cx + math.cos(math.radians(a)) * d, cy + math.sin(math.radians(a)) * d
        m = _shard(f, x, y, a + 14, ln, 2.2)
        f.put(m, body)
        f.put(m & (f.c.Y > y + 0.5), tail)
    frames.append(f)
    # 4: smaller, turning
    f = Cel(w, h)
    for a, ln, d in zip(fan, (4, 5, 6, 5, 4), (12.5, 14.5, 16.5, 14.5, 12.5)):
        x, y = cx + math.cos(math.radians(a)) * d, cy + math.sin(math.radians(a)) * d + 1
        f.put(_shard(f, x, y, a + 40, ln, 1.6), tail)
    frames.append(f)
    # 5: three flakes left, shrinking in place
    f = Cel(w, h)
    for a, d in zip(fan[1:4], (15.5, 17.5, 15.5)):
        x, y = cx + math.cos(math.radians(a)) * d, cy + math.sin(math.radians(a)) * d + 2
        f.put(f.diamond(x, y, 1.6, 1.6), tail)
    frames.append(f)
    return frames


def _box(f: Cel, x0, y0, x1, y1):
    """A rectangle of whole pixels, both corners included."""
    return f.c.rect(x0, y0, x1 + 1, y1 + 1)


def _billow(f: Cel, lobes, bites=(), dashes=(), streaks=(), tones=("N7", "N6", "N5"), floor=None, lead=(-1.0, -1.0)):
    """One frame of dust or smoke, drawn as dust is: a soft scalloped mass
    with no solid underside. lobes: (x, y, r, tag) or (x, y, rx, ry, tag);
    tag "h" is a fresh roll (body tone with a lit heart towards lead), "m"
    plain body, "l" the thinning trailing tone. bites: circles eaten out of
    the mass (it hollows from its trailing edge, so old rolls become open
    crescents and then wisps). dashes: 2 px wisps, the last thing left.
    streaks: flat skids along the floor, (x0, x1, y, tag)."""
    hi, mid, lo = tones
    tone = {"h": hi, "m": mid, "l": lo}
    order = {"l": 0, "m": 1, "h": 2}
    eaten = f.c.empty()
    for x, y, r in bites:
        eaten |= f.c.ellipse(x, y, r, r)
    clip = (f.c.Y <= floor) if floor is not None else ~f.c.empty()
    for x0, x1, y, tag in streaks:
        f.put(_box(f, min(x0, x1), y, max(x0, x1), y) & clip, tone[tag])
    for lobe in sorted(lobes, key=lambda q: order[q[-1]]):
        x, y, rx, ry, tag = lobe if len(lobe) == 5 else (lobe[0], lobe[1], lobe[2], lobe[2], lobe[3])
        m = f.c.ellipse(x, y, rx, ry) & clip & ~eaten
        fresh = tag != "l" and min(rx, ry) >= 2.5
        under = f.img != ""
        f.put(m, hi if fresh else tone[tag])
        if fresh:
            # the curl: a thin crescent of the body tone where this roll laps over the one behind it. Only inside
            # the mass: the outline stays one flat light shape, with no dark foot (that is what read as a pebble).
            f.put(m & under & ~f.c.ellipse(x + lead[0] * 1.3, y + lead[1] * 1.3, rx - 0.4, ry - 0.4), mid)
    for x, y, tag in dashes:
        f.put(_box(f, x, y, x + 1, y) & clip, tone[tag])


def _dust(w, h, spec, tones, mirror_at=None, floor=None, lead=(-1.0, -1.0)):
    frames = []
    for fr in spec:
        f = Cel(w, h)
        sides = (1,) if mirror_at is None else (-1, 1)
        for s in sides:
            def mx(x, s=s):
                return x if mirror_at is None else mirror_at + s * x

            lobes = [(mx(q[0]),) + tuple(q[1:]) for q in fr.get("lobes", ())]
            bites = [(mx(q[0]),) + tuple(q[1:]) for q in fr.get("bites", ())]
            dashes = [(int(mx(q[0])) - (1 if s < 0 and mirror_at is not None else 0),) + tuple(q[1:]) for q in fr.get("dashes", ())]
            streaks = [(mx(q[0]), mx(q[1])) + tuple(q[2:]) for q in fr.get("streaks", ())]
            ld = lead if mirror_at is None else (lead[0] * -s, lead[1])
            _billow(f, lobes, bites, dashes, streaks, tones, floor, ld)
        frames.append(f)
    return frames


def dust_land(tones):
    """Landing dust: a squash of dust skids out from the feet both ways,
    billows, hollows from behind and is gone. 48 x 16, the floor is the
    bottom row, the feet are at x 24 (offsets below are from the feet)."""
    spec = [
        dict(lobes=[(3.5, 13.6, 2.6, 1.9, "m"), (7, 14.2, 1.6, "m")], streaks=[(1, 10, 15, "m")]),
        dict(lobes=[(2.6, 13.2, 2.0, "l"), (11.2, 12.2, 3.0, "m"), (7, 10.8, 3.8, 3.4, "h"), (15, 13.6, 1.7, "m")],
             bites=[(4, 15.6, 2.2)], streaks=[(0, 2, 15, "l")]),
        dict(lobes=[(10.5, 9.4, 4.2, 3.6, "h"), (15.6, 11.4, 3.1, "m"), (6, 11.8, 2.6, "l"), (19.4, 13.2, 1.9, "m"),
                    (3, 13.6, 1.3, "l")],
             bites=[(9.4, 13.4, 2.7), (15.4, 14.8, 1.9), (6.4, 9.2, 1.2)]),
        dict(lobes=[(13.5, 7.4, 3.5, "l"), (19, 10.4, 2.6, "l"), (8, 10.2, 2.0, "l"), (22.2, 12.6, 1.0, "l")],
             bites=[(12.3, 9.1, 3.2), (18.0, 11.7, 2.3), (7.4, 11.3, 1.7)]),
        dict(dashes=[(15, 5, "l"), (21, 9, "l"), (10, 8, "l")]),
    ]
    return _dust(48, 16, spec, tones, mirror_at=24, floor=15, lead=(-1.0, -1.0))


def dust_kick(tones):
    """Take-off and dash dust: a skid at the heel that rolls back, lifts,
    opens into crescents and thins to wisps. 32 x 16, the heel is at x 26 on
    the bottom row; it trails to the left (the code flips it)."""
    spec = [
        dict(lobes=[(24.5, 13.6, 2.6, 1.9, "m"), (21, 14.2, 1.6, "m")], streaks=[(18, 28, 15, "m")]),
        dict(lobes=[(25, 13.2, 2.0, "l"), (16.4, 12.2, 3.0, "m"), (20.6, 10.8, 3.8, 3.4, "h"), (12.6, 13.6, 1.7, "m")],
             bites=[(23.6, 15.6, 2.2)], streaks=[(26, 29, 15, "l")]),
        dict(lobes=[(15.5, 9.2, 4.3, 3.7, "h"), (10.2, 11.4, 3.2, "m"), (20.4, 11.8, 2.7, "l"), (6.2, 13.2, 1.9, "m"),
                    (24, 13.6, 1.3, "l")],
             bites=[(17, 13.2, 2.7), (10.6, 14.8, 1.9), (20.6, 9.4, 1.2)]),
        dict(lobes=[(12, 7.2, 3.6, "l"), (6.4, 10.2, 2.7, "l"), (18, 9.8, 2.1, "l"), (3, 12.6, 1.0, "l")],
             bites=[(13.3, 8.9, 3.3), (7.5, 11.5, 2.4), (18.7, 10.9, 1.8)]),
        dict(dashes=[(9, 4, "l"), (4, 8, "l"), (15, 7, "l")]),
    ]
    return _dust(32, 16, spec, tones, floor=15, lead=(-1.0, -1.0))


def dust_step(tones):
    """A footfall: one small roll behind the heel that opens and goes. 16 x 8."""
    spec = [
        dict(lobes=[(11, 5.9, 1.7, 1.3, "m")], streaks=[(8, 13, 7, "m")]),
        dict(lobes=[(8.4, 4.6, 2.5, 2.2, "m"), (11.6, 6.0, 1.4, "l"), (5.4, 6.0, 1.2, "m")]),
        dict(lobes=[(6, 3.4, 2.4, "l"), (10, 4.8, 1.0, "l"), (2.6, 5.0, 0.9, "l")], bites=[(6.9, 4.5, 2.1)]),
        dict(dashes=[(4, 2, "l"), (8, 3, "l")]),
    ]
    frames = _dust(16, 8, spec, tones, floor=7)
    # the one lit pixel pair on the fresh roll
    frames[1].put(_box(frames[1], 7, 3, 8, 4), tones[0])
    return frames


def puff(tones):
    """A puff of dust: a tight knot that blooms into a lopsided cloud, lifts,
    hollows out from underneath into three open curls and leaves wisps."""
    spec = [
        dict(lobes=[(12, 13, 3.3, 3.0, "h"), (15, 14.5, 1.6, "m")]),
        dict(lobes=[(11.5, 11.2, 4.4, 4.0, "h"), (7.4, 13.6, 3.0, "m"), (16.2, 12.8, 3.0, "m"), (12.5, 15.8, 2.5, "l")]),
        dict(lobes=[(10.6, 8.2, 4.4, 4.0, "h"), (5.6, 11.6, 3.4, "m"), (17.2, 10.2, 3.5, "m"), (13.4, 14.6, 2.8, "l"),
                    (7.8, 15.6, 1.9, "l"), (20, 13.4, 1.2, "l")],
             bites=[(11.8, 12.4, 3.1), (17.6, 12.6, 1.6)]),
        dict(lobes=[(10, 5.6, 3.7, "m"), (4.8, 9.8, 2.7, "l"), (18.2, 8.2, 2.7, "l"), (13, 13.6, 1.1, "l")],
             bites=[(10.8, 7.4, 3.3), (5.9, 11.0, 2.3), (17.2, 9.5, 2.3)]),
        dict(dashes=[(9, 3, "l"), (4, 7, "l"), (18, 5, "l")]),
    ]
    return _dust(24, 24, spec, tones)


def puff_candle(tones):
    """A snuffed candle: a warm lick that stands up as a column of smoke,
    leans, and unravels from its foot. Tall and thin, where the dust puff is
    round."""
    spec = [
        dict(lobes=[(12, 17.4, 2.2, 2.6, "m"), (12, 14.4, 1.2, 2.2, "m"), (12, 17.6, 1.0, 1.4, "h")]),
        dict(lobes=[(11.6, 20.4, 1.4, "l"), (13.4, 17.4, 2.2, "m"), (12, 12.6, 3.0, 4.2, "h")]),
        dict(lobes=[(11, 7.6, 3.4, 3.8, "h"), (13.4, 12.2, 2.8, "m"), (11.6, 16.4, 2.1, "l"), (13.2, 19.6, 1.3, "l")],
             bites=[(14.6, 9.4, 1.5)]),
        # the column breaks into four solid knots of smoke, staggered left and right and shrinking
        # downwards (the hollowed curl over a dot read as a question mark)
        dict(lobes=[(8.6, 4.6, 2.8, 2.0, "m"), (13.6, 7.6, 2.1, 1.7, "l"), (9.8, 11.6, 1.7, 1.5, "l"), (13.4, 15.4, 1.2, "l")]),
        dict(dashes=[(7, 2, "l"), (13, 6, "l"), (10, 10, "l")]),
    ]
    return _dust(24, 24, spec, tones, lead=(-0.6, -1.0))


def puff_fumble(tones):
    """The fumble's fizzle: a limp cloud that never lifts. It slumps, sags
    into three drips and runs out downwards."""
    hi, mid, lo = tones
    spec = [
        dict(lobes=[(12, 9.6, 4.2, 2.8, "h")]),
        dict(lobes=[(7.2, 11.6, 2.6, "m"), (16.6, 11.8, 2.8, "m"), (12, 10.2, 6.0, 3.2, "h")]),
        dict(lobes=[(12, 10.6, 7.0, 2.6, "h"), (6.6, 13.2, 1.9, 3.2, "m"), (17, 14.2, 2.1, 4.2, "m"), (11.6, 12.8, 1.5, 2.6, "m")]),
        # the cloud is gone: what is left is three separate drips of different lengths at different
        # heights and one torn scrap, with no bar joining them (the joined shape read as a letter M)
        dict(lobes=[(6.4, 15.0, 1.5, 2.6, "l"), (17.2, 17.4, 1.7, 3.6, "l"), (11.4, 13.0, 1.2, 1.8, "l"),
                    (14.0, 10.4, 2.2, 1.1, "l")]),
        dict(lobes=[(6.6, 19.6, 1.1, 2.0, "l"), (17, 21.2, 1.2, 2.2, "l"), (11.6, 18, 0.9, 1.5, "l")]),
    ]
    frames = _dust(24, 24, spec, tones, lead=(-1.0, -0.6))
    # the drips are heavy at the bottom: a body-tone bead on each in the sag frames
    for x, y in ((6, 15), (17, 17)):
        frames[2].put(_box(frames[2], x - 1, y - 1, x, y), hi)
    for x, y in ((6, 16), (17, 19)):
        frames[3].put(_box(frames[3], x, y, x + 1, y + 1), mid)
    return frames


def _arc(f: Cel, c, r0, r1, a0, a1, fat=1.0):
    """A crescent: an arc from angle a0 to a1 (degrees), thickest in the
    middle and pinched to nothing at both ends."""
    X, Y = f.c.X - c, f.c.Y - c
    rad = np.hypot(X, Y)
    ang = (np.degrees(np.arctan2(Y, X)) - a0) % 360.0
    span = (a1 - a0) % 360.0
    t = np.clip(ang / span, 0, 1)
    thick = np.sin(t * math.pi) * (r1 - r0) * fat
    mid = (r0 + r1) / 2.0
    return (ang <= span) & (np.abs(rad - mid) <= thick / 2.0 + 0.2) & (thick > 0.5)


def burst_cast(tones):
    """Spell cast: a four-point star that winds up into two turning
    crescents and three orbiting motes. Broken arcs, never a closed ring
    or a cross-hair. 32 x 32."""
    core, body, tail = tones
    w = h = 32
    c = 16.0
    frames = []

    def mote(f, a, r, size, key, trail=0.0):
        x, y = c + math.cos(math.radians(a)) * r, c + math.sin(math.radians(a)) * r
        if trail > 0:
            f.put(_arc(f, c, r - 1.2, r + 1.2, a - trail, a), tail)
        f.put(f.diamond(x, y, size, size), key)
        return x, y

    f = Cel(w, h)
    f.put(f.diamond(c, c, 4, 4), body)
    f.put(f.diamond(c, c, 2.2, 2.2), core)
    frames.append(f)
    f = Cel(w, h)
    f.put(f.diamond(c, c, 12, 2.6) | f.diamond(c, c, 2.6, 10), body)
    f.put(f.diamond(c, c, 6, 6), body)
    f.put(f.diamond(c, c, 7, 1.2) | f.diamond(c, c, 1.2, 6) | f.diamond(c, c, 3.4, 3.4), core)
    frames.append(f)
    # 2: the star twists: two fat crescents sweep out of it
    f = Cel(w, h)
    f.put(_arc(f, c, 5.5, 11.0, 160, 300), body)
    f.put(_arc(f, c, 5.0, 9.5, 340, 100), body)
    f.put(_arc(f, c, 7.0, 9.6, 195, 265), core)
    f.put(f.diamond(c, c, 4.6, 4.6), body)
    f.put(f.diamond(c, c, 2.6, 2.6), core)
    frames.append(f)
    # 3: the crescents thin and turn on; motes break from their tips
    f = Cel(w, h)
    f.put(_arc(f, c, 9.0, 12.5, 250, 20), body)
    f.put(_arc(f, c, 7.5, 10.5, 80, 190), tail)
    for a, r, sz in ((30, 11.5, 2.4), (200, 9.5, 2.0), (120, 12.5, 1.6)):
        x, y = mote(f, a, r, sz, body)
        f.put(f.diamond(x, y, sz - 1.4, sz - 1.4), core)
    f.put(f.diamond(c, c, 1.8, 1.8), body)
    frames.append(f)
    # 4: three motes in orbit, each dragging a short tail
    f = Cel(w, h)
    for a, r, sz, tr in ((75, 12.5, 2.2, 50), (245, 11.0, 1.9, 44), (165, 13.5, 1.6, 36)):
        mote(f, a, r, sz, body, tr)
    frames.append(f)
    # 5: the motes shrink where they are
    f = Cel(w, h)
    for a, r in ((100, 13.0), (268, 11.5)):
        mote(f, a, r, 1.5, tail)
    frames.append(f)
    return frames


def burst_impact(tones, rays=(13.5, 8, 11, 6.5, 14.5, 9, 10.5, 7), step=None, late=None, drift=0.0, start=12.0):
    """A spell landing or a blow taken: a hot core, a ragged crown whose
    rays all differ, then shards. rays: the reach of each ray in px. step:
    their angles apart (default even). late: the tone of the last frames.
    drift: px the shards rise per frame (sparks carried up by heat)."""
    core, body, tail = tones
    late = late or tail
    w = h = 32
    c = 16.0
    n = len(rays)
    angs = [start + i * 360.0 / n + ((i * 37) % 17 - 8) for i in range(n)] if step is None else step
    frames = []
    f = Cel(w, h)
    f.put(f.c.ellipse(c, c, 5, 5), body)
    f.put(f.c.ellipse(c, c, 3.2, 3.2), core)
    frames.append(f)
    f = Cel(w, h)
    for a, r in zip(angs, rays):
        f.put(f.wedge(c, c, a, 3, r, 2.4 + r * 0.09), body)
    f.put(f.c.ellipse(c, c, 6.4, 6.0), body)
    f.put(f.c.ellipse(c - 0.5, c - 0.5, 4.2, 3.8), core)
    frames.append(f)
    f = Cel(w, h)
    for i, (a, r) in enumerate(zip(angs, rays)):
        f.put(f.wedge(c, c - drift, a, 6, r + 1.5, 1.6 + r * 0.09), body if r > 10 else tail)
    f.put(_arc(f, c, 4.4, 7.6, 150, 330), tail)
    f.put(_arc(f, c, 4.8, 7.0, 0, 110), tail)
    # a round core: a 4 x 4 block with its corners off (the square read as a UI glyph)
    ci = int(c)
    f.put(_box(f, ci - 2, ci - 1, ci + 1, ci) | _box(f, ci - 1, ci - 2, ci, ci + 1), core)
    frames.append(f)
    f = Cel(w, h)
    for a, r in zip(angs, rays):
        if r > 10:
            f.put(f.wedge(c, c - drift * 2, a, r - 3.5, r + 2, 1.7), late)
        elif r > 7:
            x, y = c + math.cos(math.radians(a)) * (r + 1), c + math.sin(math.radians(a)) * (r + 1) - drift * 2
            f.put(f.diamond(x, y, 1.6, 1.6), late)
    frames.append(f)
    f = Cel(w, h)
    for a, r in zip(angs, rays):
        if r > 10:
            x, y = c + math.cos(math.radians(a)) * (r + 0.5), c + math.sin(math.radians(a)) * (r + 0.5) - drift * 3.2
            f.put(f.c.rect(x - 1, y - 1, x + 1, y + 1), late)
    frames.append(f)
    return frames


def burst_ember(tones):
    """A blow taken: a hard X of two crossed cuts that lets go of its centre
    and leaves square embers climbing. Straight cuts and squares, where the
    flame burst is a round crown of rays."""
    core, body, tail = tones
    w = h = 32
    c = 16.0
    arms = ((-52, 13.5), (128, 11.0), (38, 12.0), (218, 8.5))
    frames = []
    f = Cel(w, h)
    for a, r in arms:
        f.put(f.wedge(c, c, a, 1, r * 0.5, 2.0), body)
    f.put(f.diamond(c, c, 3.4, 3.4), core)
    frames.append(f)
    f = Cel(w, h)
    for a, r in arms:
        f.put(f.wedge(c, c, a, 1.5, r, 3.0), body)
        f.put(f.wedge(c, c, a, 1.5, r - 4.5, 1.3), core)
    f.put(f.diamond(c, c, 4.6, 4.6), core)
    frames.append(f)
    embers = ((-70, 9.0, 2), (-28, 11.5, 2), (20, 8.0, 1), (150, 10.0, 2), (200, 7.5, 1), (-110, 6.5, 1), (95, 9.0, 1))

    def ember(f, a, r, size, rise, key):
        x = int(round(c + math.cos(math.radians(a)) * r))
        y = int(round(c + math.sin(math.radians(a)) * r - rise))
        f.put(_box(f, x, y, x + 1, y + size - 1), key)

    f = Cel(w, h)
    for a, r in arms:
        f.put(f.wedge(c, c, a, r * 0.55, r + 1.5, 1.8), body if r > 10 else tail)
    for a, r, size in embers[:5]:
        ember(f, a, r, size, 1, core if size == 2 else body)
    frames.append(f)
    f = Cel(w, h)
    for a, r in arms[:3]:
        x, y = c + math.cos(math.radians(a)) * (r + 1), c + math.sin(math.radians(a)) * (r + 1)
        f.put(_box(f, int(x) - 1, int(y) - 1, int(x), int(y)), tail)
    for a, r, size in embers:
        ember(f, a, r + 1.5, size, 4, body if size == 2 else tail)
    frames.append(f)
    f = Cel(w, h)
    for a, r, size in embers[:4]:
        ember(f, a, r + 2.5, 1, 7.5, tail)
    frames.append(f)
    return frames


def burst_heal(tones):
    """A heal: a breath at the feet and small "+" motes lifting off it, each
    at its own pace, each leaving a short stem below as it climbs (bible 4.3:
    the plus is the heal's shape, so it never rests on green alone). The
    pluses are 3 and 5 px motes that drift and wink out, not one big cross."""
    core, body, tail = tones
    w, h = 24, 32
    frames = []

    def plus(f, x, y, size, stem):
        x, y = int(round(x)), int(round(y))
        if size >= 2:
            # 7 px: Lichen arms, a 5 px white cross for a heart
            m = _box(f, x - 3, y, x + 3, y) | _box(f, x, y - 3, x, y + 3)
            f.put(m, body)
            f.put(_box(f, x - 2, y, x + 2, y) | _box(f, x, y - 2, x, y + 2), core)
            lit.append(m)
        elif size == 1:
            # 5 px: the white heart is a 3 px cross, not one pixel
            m = _box(f, x - 2, y, x + 2, y) | _box(f, x, y - 2, x, y + 2)
            f.put(m, body)
            f.put(_box(f, x - 1, y, x + 1, y) | _box(f, x, y - 1, x, y + 1), core)
            lit.append(m)
        else:
            f.put(_box(f, x, y, x, y + 1), tail)
        if stem > 0 and size >= 1:
            y0 = y + (6 if size >= 2 else 5)
            f.put(_box(f, x, y0, x, y0 + stem - 1), tail)

    #        x0, y0, sway, rise per frame, size, first frame
    motes = ((12, 22, 1.2, 4.4, 2, 0), (5, 24, -1.0, 3.6, 1, 1), (18, 23, 1.0, 4.0, 2, 1), (9, 26, 0.8, 3.4, 1, 2),
             (15, 27, -0.8, 3.8, 1, 3))
    lit = []
    for i in range(6):
        f = Cel(w, h)
        lit.clear()
        if i < 3:
            # the breath: a flat wisp on the ground that thins and lifts
            wy = 28 - i * 2
            f.put(f.c.ellipse(12, wy, 8 - i * 2.4, 1.7 - i * 0.3), tail)
            if i < 2:
                # a 2 px band of the bright green on the ground, so the heal starts from a clear mark
                band = _box(f, 5 + i * 3, 27 - i, 18 - i * 3, 28 - i)
                f.put(band, body)
                lit.append(band)
        for x0, y0, sway, rise, size, first in motes:
            t = i - first
            if t < 0:
                continue
            y = y0 - t * rise
            x = x0 + math.sin(t * 1.4) * sway
            age = t / 4.0
            sz = size if age < 0.6 else (max(size - 1, 0) if age < 0.9 else 0)
            if t > 4 or y < 3:
                continue
            plus(f, x, y, sz, 2 if 0 < t < 3 else 0)
        # an Ink edge round every lit shape (4-neighbour), so the motes read on any floor at 1x
        allm = f.c.empty()
        for m in lit:
            allm |= m
        ring = np.zeros_like(allm)
        ring[1:, :] |= allm[:-1, :]
        ring[:-1, :] |= allm[1:, :]
        ring[:, 1:] |= allm[:, :-1]
        ring[:, :-1] |= allm[:, 1:]
        f.put(ring & ~allm & (f.img == ""), "N1")
        frames.append(f)
    return frames


def crit_spark(tones):
    """The crit starburst (48 x 48, 7 frames): a white-hot heart and eight
    tapered rays, 3 to 4 px wide at the root and a point at the tip, every
    one a different length (the long four off the true cardinals by a few
    degrees). In the late frames the rays let go of the heart from the
    inside out but stay one crown of shortening tapered streaks; nothing
    breaks into loose sticks."""
    heart, core, body, tail = tones
    w = h = 48
    c = 24.0
    #        angle, reach at the peak
    rays = ((-90, 22.5), (-41, 13.0), (4, 19.0), (49, 10.5), (93, 20.5), (137, 14.5), (182, 17.0), (-133, 11.5))

    def crown(f, grow, r_in, half_w, key, inner=None):
        for a, r in rays:
            r1 = r * grow
            r0 = min(r_in(r1), r1 - 2.0)
            f.put(f.wedge(c, c, a, r0, r1, half_w if r > 15 else half_w * 0.8), key)
            if inner:
                f.put(f.wedge(c, c, a, r0, r0 + (r1 - r0) * 0.5, half_w * 0.45), inner)

    frames = []
    f = Cel(w, h)                                   # 0: the flash, a small four-point star
    for a, r in rays[::2]:
        f.put(f.wedge(c, c, a, 1.5, r * 0.4, 1.8), body)
    f.put(f.diamond(c - 0.5, c - 0.5, 4.2, 4.2), core)
    f.put(f.diamond(c - 0.5, c - 0.5, 2.4, 2.4), heart)
    frames.append(f)
    f = Cel(w, h)                                   # 1: the rays shoot out
    crown(f, 0.62, lambda r1: 2.0, 2.2, body, core)
    f.put(f.c.ellipse(c - 0.5, c - 0.5, 5.2, 5.2), core)
    f.put(f.c.ellipse(c - 0.5, c - 0.5, 3.2, 3.2), heart)
    frames.append(f)
    f = Cel(w, h)                                   # 2: nearly full
    crown(f, 0.9, lambda r1: 2.0, 2.3, body, core)
    f.put(f.c.ellipse(c - 0.5, c - 0.5, 4.6, 4.6), core)
    f.put(f.c.ellipse(c - 0.5, c - 0.5, 2.6, 2.6), heart)
    frames.append(f)
    f = Cel(w, h)                                   # 3: the peak; the heart is already shrinking
    crown(f, 1.0, lambda r1: 2.5, 2.1, body, core)
    f.put(f.diamond(c - 0.5, c - 0.5, 4.0, 4.0), core)
    f.put(f.diamond(c - 0.5, c - 0.5, 1.8, 1.8), heart)
    frames.append(f)
    f = Cel(w, h)                                   # 4: the rays let go of the heart, still one crown
    crown(f, 1.04, lambda r1: r1 * 0.34, 1.9, body)
    f.put(f.diamond(c - 0.5, c - 0.5, 2.4, 2.4), core)
    frames.append(f)
    f = Cel(w, h)                                   # 5: shorter, cooler, the same crown
    crown(f, 1.07, lambda r1: r1 * 0.48, 1.7, tail)
    for a, r in rays[::2]:
        r1 = r * 1.07
        f.put(f.wedge(c, c, a, r1 * 0.48, r1 * 0.8, 0.9), body)
    frames.append(f)
    f = Cel(w, h)                                   # 6: the last of it: eight short tapered ends on one ring
    crown(f, 1.1, lambda r1: r1 * 0.64, 1.5, tail)
    frames.append(f)
    return frames


# --------------------------------------------------------------------------- build
BONE = ("N7", "N6", "N5")
SHEETS = {
    # name: (variant, frames builder, in-game ground colour for the evidence sheet)
    "hit-spark_normal": lambda: hit_spark(("N8", "W6", "W5")),
    "hit-spark_frost": lambda: frost_spark(("N8", "C6", "C5")),
    "dust_land": lambda: dust_land(BONE),
    "dust_kick": lambda: dust_kick(BONE),
    "dust_step": lambda: dust_step(BONE),
    "puff_dust": lambda: puff(BONE),
    "puff_fumble": lambda: puff_fumble(("C5", "C4", "N5")),
    "puff_candle": lambda: puff_candle(("F6", "W6", "W5")),
    "burst_arcane": lambda: burst_cast(("N8", "A3", "A2")),
    "burst_flame": lambda: burst_impact(("F6", "F5", "F4")),
    "burst_ember": lambda: burst_ember(("F5", "F4", "F3")),
    # three tones in all with the Ink edge (the painted-effect rule): the stems share the arms' bright Lichen
    "burst_heal": lambda: burst_heal(("N8", "L3", "L3")),
    "hit-spark_crit": lambda: crit_spark(("N8", "F6", "F5", "F4")),
}
WALL = (38, 30, 46, 255)


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(EVID, exist_ok=True)
    master = pix.allowed(None)
    rows = []
    for name, make in SHEETS.items():
        frames = [f.image() for f in make()]
        strip = pix.strip(frames)
        a = np.array(strip)
        assert ((a[..., 3] == 0) | (a[..., 3] == 255)).all()
        cols = {tuple(int(v) for v in c) for c in a[a[..., 3] == 255][:, :3]}
        assert cols <= master, (name, cols - master)
        path = os.path.join(OUT, "vfx_%s_strip%02d.png" % (name, len(frames)))
        import glob
        for old in glob.glob(os.path.join(OUT, "vfx_%s_strip*.png*" % name)):
            if not old.startswith(path):
                os.remove(old)
        strip.save(path)
        rows.append((name, strip, len(frames)))
        print("%-18s %d frames of %dx%d, %d colours" % (name, len(frames), frames[0].width, frames[0].height, len(cols)))
    # the crit starburst (HudArt.CRIT_STRIP) sits third on the sheet, after the other two hit sparks
    rows.insert(2, rows.pop())
    # evidence: every strip at 4x on the room wall colour, one sheet
    pad = 6
    wmax = max(s.width for _, s, _ in rows) + pad * 2
    htot = sum(s.height + pad for _, s, _ in rows) + pad
    sheet = Image.new("RGBA", (wmax, htot), WALL)
    y = pad
    for name, strip, n in rows:
        fw = strip.width // n
        for i in range(n):  # frame guides
            if i % 2 == 1:
                sheet.paste((46, 37, 54, 255), (pad + i * fw, y, pad + (i + 1) * fw, y + strip.height))
        sheet.alpha_composite(strip, (pad, y))
        y += strip.height + pad
    sheet.resize((wmax * 4, htot * 4), Image.NEAREST).save(os.path.join(EVID, "sheet_vfx_all_4x.png"))
    sheet.save(os.path.join(EVID, "sheet_vfx_all_1x.png"))


if __name__ == "__main__":
    main()
