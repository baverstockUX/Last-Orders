#!/usr/bin/env python3
"""Builds the title's "threat" painting and its two run-time patches.

The owner's brief: cosy above, wrong below. The cellar threat is painted in,
not laid over. Source: two edits of the shipped title generation (flow
p3LPBNTelvEgx8vqCB25, see README.md beside this file for the prompts):
  raw/title_threat_B_uHJT.png      the calm frame (edit of DEZ9RfAkbJYtuyAYYA6c)
  raw/title_threat_flash_FJRX.png  the lightning frame (edit of the calm frame)
Both line up with assets/art/backgrounds/title/far.png at offset 0, 0.

Chain (run from the repo root: python3 assets/art/title/_source/build_threat_painting.py):
1. 3 x 3 median, area resample 1280 -> 640, quantise to the master palette
   (no Arcane, no Ember red) plus the Cellar Mould ramp in Lab, clusters
   under 3 px merged (tools/asset-pipeline/scenepix.py). Inside the repainted
   region the pale warm yellows are kept for the two lanterns only, so the
   cellar's light lands on the Mould ramp.
2. Composite: far.png stays pixel-exact outside MASK; the calm frame goes in
   inside it; seams and details are then placed by hand (FIXES).
3. The lightning frame is cut into three patches over the same region:
   threat_light.png (the wall, arch, doors, mud and puddles lit hard: drawn
   at stepped alpha for the breathing light), threat_creature.png (the
   thing itself risen in the arch: shown on the big beat's flash) and
   threat_roots.png (the roots along the verge lifted).
4. _source/threat_meta.json: where the patches sit and the eye positions
   (copied by hand into src/ui/title/title_breach_art.gd).

Outputs: assets/art/title/threat.png, threat_light.png, threat_creature.png,
threat_roots.png and _source/threat_meta.json.
Observations only: the script prints counts, no verdict.
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "asset-pipeline"))
import scenepix as sp  # noqa: E402

OUT = os.path.join(ROOT, "assets", "art", "title")
FAR = os.path.join(ROOT, "assets", "art", "backgrounds", "title", "far.png")
MASTER = ("0E0A12 1C1622 2E2536 463B4F 6A5E6E 988C94 CBBFB8 F4EDE1 3A1F1A 5C3324 85502F B07444 D9A066 "
          "F2CF8C 4A1420 7A1F2B E0602F F7A13B FFE27A 142033 1F3550 2F5470 4C7F94 7FB3B8 C2E3DC 25381F "
          "4F6B2E 94B04A 2A140F 5E2A12 A84A18 E07B23 FFB54D FFE8B0").split()
MOULD = "1B1A10 36341C 5C5A2A 8A8638 B8B254 DCD98E".split()
# Never in the repainted region: pale neutrals and cold lights the night
# scene does not use there, and Lichen (the cellar's light is Mould).
DROP = ("94B04A", "F4EDE1", "CBBFB8", "F2CF8C", "C2E3DC", "7FB3B8")
# Pale warm lights: only inside the lantern boxes.
LAMP_ONLY = ("FFE27A", "FFE8B0", "FFB54D", "F7A13B")
R = sp.rgb


def quantise(path, lamp_boxes, chroma=1.0, gain=1.0):
    """The frame at 640 x 360 on the palette; lamp colours only in lamp_boxes.
    chroma under 1 lets value decide more (the hard-lit frame keeps its
    steps); gain scales the source before matching."""
    src = Image.open(path).convert("RGB").filter(ImageFilter.MedianFilter(3))
    small = np.asarray(src.resize((640, 360), Image.BOX)).astype(float) * gain
    full = [h for h in MASTER if h not in DROP] + MOULD
    cool = [h for h in full if h not in LAMP_ONLY]
    out = np.zeros((360, 640, 3), np.uint8)
    lamp = np.zeros((360, 640), bool)
    for (x0, y0, x1, y1) in lamp_boxes:
        lamp[y0:y1, x0:x1] = True
    for pal, where in ((full, lamp), (cool, ~lamp)):
        p = np.array([R(h) for h in pal])
        idx = sp.quantise(small, p, chroma)
        idx, _ = sp.min_cluster(idx, np.ones(idx.shape, bool), 3)
        out[where] = p[idx][where].astype(np.uint8)
    return out


def poly_mask(points):
    m = Image.new("1", (640, 360), 0)
    ImageDraw.Draw(m).polygon(points, fill=1)
    return np.asarray(m, bool)


# The wall lantern with its warm pool, and the dropped lantern (calm frame);
# in the lightning frame only the wall lantern's own body stays warm.
LAMP_BOXES = [(440, 254, 468, 290), (514, 326, 552, 360)]
FLASH_LAMP_BOXES = [(447, 258, 459, 278), (514, 326, 552, 360)]
# The repainted region (art px): the annexe and its burst cellar arch, the
# inn wall's end stones the light reaches, the roots along the verge and the
# road in front. Everything outside stays far.png, pixel for pixel.
MASK = [(238, 291), (293, 291), (302, 280), (316, 279), (328, 286), (342, 292), (367, 294), (367, 260), (401, 260),
        (401, 243), (482, 243), (482, 264), (500, 268), (500, 302), (511, 317),
        (535, 317), (552, 321), (565, 319), (582, 322), (595, 329), (607, 330), (640, 339), (640, 360),
        (296, 360), (290, 340), (296, 322), (292, 311), (240, 311), (234, 302)]
# The thing in the lightning frame: its back filling the arch, both arms
# and both hands.
CREATURE = [(404, 291), (412, 281), (424, 273), (452, 272), (464, 281), (471, 292), (480, 297), (492, 310),
            (498, 322), (498, 349), (456, 349), (452, 335), (404, 331), (400, 335), (370, 335), (368, 318),
            (376, 304), (392, 296)]
# The roots along the verge: they lift in the lightning frame.
ROOTS = [(293, 276), (372, 276), (372, 306), (293, 306)]
# Rects of TitleLights.REGIONS whose warm reflection the repaint removed
# (the right downstairs window's and the wall lantern's): no Hearthlight
# or flame colour may stay inside, or the flicker shader would repaint it.
NO_WARM = [(337, 312, 365, 348), (431, 313, 459, 359)]
WARM_TO = {"5E2A12": "5C3324", "A84A18": "85502F", "E07B23": "B07444", "E0602F": "85502F",
           "FFB54D": "D9A066", "F7A13B": "D9A066", "FFE27A": "DCD98E", "FFE8B0": "DCD98E", "2A140F": "3A1F1A"}
# One step up the cellar's light for a calm pixel (the breathing light where
# the lightning frame's own pixels cannot be used: under the risen thing).
STEP_UP = {"5C5A2A": "8A8638", "8A8638": "B8B254", "B8B254": "DCD98E", "4F6B2E": "8A8638",
           "85502F": "8A8638", "B07444": "B8B254", "D9A066": "DCD98E", "463B4F": "5C5A2A",
           "6A5E6E": "8A8638", "5C3324": "5C5A2A"}
# The eyes in the dark of the arch (art px, top-left of each 3 x 2 eye),
# measured on the calm frame and tidied on to the grid. The first three are
# always open; the others open on a hint.
EYES = [(434, 318), (442, 318), (438, 324), (431, 324), (446, 323), (424, 320), (448, 329), (428, 312), (449, 314)]
# How many of them the painting itself shows.
EYES_PAINTED = 5
INK = "0E0A12"


def is_hex(a, h):
    return (a == np.array(R(h), np.uint8)).all(-1)


def remap(a, where, table):
    for s, d in table.items():
        m = is_hex(a, s) & where
        a[m] = R(d)


def rect_mask(boxes):
    m = np.zeros((360, 640), bool)
    for (x0, y0, x1, y1) in boxes:
        m[y0:y1, x0:x1] = True
    return m


def put(a, x, y, rows, pal):
    """Hand-placed pixels: rows of palette keys, '.' leaves the pixel."""
    for j, row in enumerate(rows):
        for i, k in enumerate(row):
            if k != ".":
                a[y + j, x + i] = R(pal[k])


# ---------------------------------------------------------------------------
# Revision 2 (2026-12-07, after the art critic's 7/10): the light falls off,
# the ground is tidied, the thing is redrawn as a silhouette with a rim.
# ---------------------------------------------------------------------------
N = "0E0A12 1C1622 2E2536 463B4F 6A5E6E 988C94".split()
# How far the cellar's light carries (art px from the arch mouth's edge) and
# which Mould step each of the six source steps lands on in that band. The
# calm frame keeps Mould 6 for the eyes alone. Past the last band a wall
# stone is plain night stone, no lighter than Dusk N4 (art bible 4.5); a
# band's "N" entries are neutral already (the light is nearly gone).
FALL_CALM = [(9, "M1 M2 M3 M4 M5 M5"), (18, "M1 M2 M3 M3 M4 M4"), (32, "M1 M1 M2 M2 M3 M3"),
             (50, "N2 M1 M1 M2 M2 M2"), (68, "N2 N2 N3 M2 M2 M2")]
FALL_FLASH = [(10, "M1 M2 M3 M4 M5 M6"), (22, "M1 M2 M3 M4 M5 M5"), (38, "M1 M2 M2 M3 M4 M4"),
              (56, "M1 M1 M2 M2 M3 M3"), (78, "N2 M1 M1 M2 M2 M2")]
# Past the light: what a Mould step becomes on the wall, on the grass of
# the verge and on the mud of the road.
OFF_WALL = "1C1622 2E2536 2E2536 463B4F 463B4F 463B4F".split()
OFF_GRASS = "1C1622 25381F 25381F 4F6B2E 4F6B2E 4F6B2E".split()
OFF_MUD = "0E0A12 2A140F 3A1F1A 5C3324 5C3324 85502F".split()
# The wall: everything of the repaint above this line (art y) is standing
# stone or door; below it the ground, where the light spills further
# (distances there count GROUND_REACH of their length).
WALL_FOOT = 302
GROUND_REACH = 0.5
# Wall stones lighter than the cap, wherever the light has not reached.
WALL_CAP = {"6A5E6E": "463B4F", "988C94": "463B4F", "4C7F94": "1F3550", "2F5470": "1F3550",
            "4F6B2E": "2E2536", "25381F": "1C1622"}
# The ground's colours after the tidy: mud, puddle, the cellar's light, the
# grass. Everything else on the ground is matched to the nearest of these.
GROUND = ("0E0A12 1C1622 2A140F 3A1F1A 5C3324 85502F 142033 1F3550 25381F 4F6B2E "
          "1B1A10 36341C 5C5A2A 8A8638 B8B254").split()
GROUND_MIN_CLUSTER = 9
# The same for the rubble foot of the inn and the thrown doors either side
# of the annexe's coursed wall.
SIDES = "0E0A12 1C1622 2E2536 463B4F 142033 1F3550 3A1F1A 5C3324 85502F B07444 25381F 1B1A10 36341C 5C5A2A 8A8638".split()
SIDES_MIN_CLUSTER = 6
# The annexe's wall (art px): coursed stone as on its battlements, COURSE
# px a course (one of them the joint), STONE px a stone, every other course
# half a stone along. Each stone takes one tone from how far its middle is
# from the arch: (reach, stone, joint) per band, then plain night stone no
# lighter than Dusk N4 (art bible 4.5), one stone in WALL_ODD a tone down.
WALL = (403, 243, 482, 302)
COURSE = 6
STONE = 12
WALL_CALM = [(14, "5C5A2A", "1B1A10"), (36, "36341C", "1B1A10")]
WALL_FLASH = [(16, "8A8638", "36341C"), (32, "5C5A2A", "1B1A10"), (54, "36341C", "1B1A10")]
# The wall lantern's warm pool is kept this far from its flame (art px).
LAMP_AT = (453, 268)
LAMP_POOL = 9
LAMP_BODY = (448, 256, 459, 279)
WALL_FAR = ("463B4F", "2E2536", "1C1622")
WALL_ODD = 4
WOOD = "3A1F1A 5C3324 85502F B07444 D9A066 2A140F".split()
WARM = "5E2A12 A84A18 E07B23 FFB54D FFE8B0 E0602F F7A13B FFE27A".split()
# The arch's dark (centre x, springing y, radii), the road's lip across its
# foot, and its ring of voussoirs: depth, stones round the head, and where
# the ring stops left and right (art y).
MOUTH = (439, 322, 26, 23)
LIP = [(411, 323), (418, 324), (455, 337), (467, 337)]
RING_PX = 6
RING_STONES = 9
RING_FOOT = (322, 318)
# Warm strays on the wall and the doors outside the lantern's box: wood.
WALL_WARM = {"E07B23": "B07444", "A84A18": "85502F", "E0602F": "85502F", "5E2A12": "5C3324"}


def arch_mouth():
    """The dark of the arch: a round-headed opening down to the lip of the
    road (MOUTH: centre x, the springing's y, the radii; LIP: the road's
    edge across its foot)."""
    cx, cy, rx, ry = MOUTH
    im = Image.new("L", (640, 360), 0)
    d = ImageDraw.Draw(im)
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)
    d.rectangle([cx - rx, cy, cx + rx, 359], fill=255)
    d.polygon(LIP + [(cx + rx + 2, 359), (cx - rx - 2, 359)], fill=0)
    return np.asarray(im) > 0


def paint_arch(a, mouth, tones):
    """The arch itself: its dark in Ink, and round its head a ring of
    voussoirs RING_PX deep in [param tones] (joint, the two stone tones
    turn about, the lit inner edge), so the strong light sits on the arch
    and nowhere else on the wall."""
    cx, cy, rx, ry = MOUTH
    joint, stone_a, stone_b, edge = tones
    ys = np.arange(360)[:, None].repeat(640, 1)
    xs = np.arange(640)[None, :].repeat(360, 0)
    head = np.zeros((360, 640), bool)
    im = Image.new("L", (640, 360), 0)
    ImageDraw.Draw(im).ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)
    head = (np.asarray(im) > 0)
    full = head | (mouth & (ys >= cy))
    d = ndi.distance_transform_edt(~full)
    ring = (d > 0) & (d <= RING_PX) & (ys <= np.where(xs < cx, RING_FOOT[0], RING_FOOT[1]))
    ang = np.arctan2(cy + 6 - ys, xs - cx)
    k = np.floor((ang + np.pi) / (np.pi / RING_STONES)).astype(int)
    a[ring & (k % 2 == 0)] = R(stone_a)
    a[ring & (k % 2 == 1)] = R(stone_b)
    kx = np.zeros_like(k)
    kx[:, 1:] = k[:, :-1]
    a[ring & (k != kx)] = R(joint)
    a[ring & (d > RING_PX - 1)] = R(joint)
    a[ring & (d <= 1.5)] = R(edge)
    a[mouth] = R(INK)
    return ring


def any_hex(a, hexes):
    m = np.zeros(a.shape[:2], bool)
    for h in hexes:
        m |= is_hex(a, h)
    return m


def paint_wall(a, m, mouth, bands, lamp_box):
    """The annexe's wall in courses: every stone one flat tone that steps
    down with its distance from the arch, so the light is gone a few
    stones away and the far stones sit under the value cap. The doors'
    wood and the lantern's own warm pool are left as painted."""
    x0, y0, x1, y1 = WALL
    ys = np.arange(360)[:, None].repeat(640, 1)
    xs = np.arange(640)[None, :].repeat(360, 0)
    wall = m & ~mouth & (xs >= x0) & (xs < x1) & (ys >= y0) & (ys < y1)
    wood = ndi.binary_opening(any_hex(a, WOOD) & wall, iterations=1)
    lab, n = ndi.label(wood)
    sizes = ndi.sum(wood, lab, np.arange(n + 1))
    wood = (sizes[lab] >= 40) & ~rect_mask([lamp_box])
    pool = (xs - LAMP_AT[0]) ** 2 + ((ys - LAMP_AT[1]) * 0.8) ** 2 <= LAMP_POOL ** 2
    warm = any_hex(a, WARM) & rect_mask([lamp_box]) & pool & (ys >= LAMP_AT[1] - 10)
    warm = ndi.binary_fill_holes(ndi.binary_opening(warm, iterations=1)) | rect_mask([LAMP_BODY])
    wall &= ~wood & ~warm
    row = (ys - y0 + (COURSE - 2)) // COURSE
    along = xs - x0 + (STONE // 2) * (row % 2)
    col = along // STONE
    joint = ((ys - y0 + (COURSE - 2)) % COURSE == 0) | (along % STONE == 0)
    d = ndi.distance_transform_edt(~mouth)
    stone_id = row * 64 + col + 1
    ids = np.unique(stone_id[wall])
    mean = dict(zip(ids, ndi.mean(d, np.where(wall, stone_id, 0), ids)))
    for sid in ids:
        r, c = divmod(int(sid) - 1, 64)
        tone, line = WALL_FAR[0], WALL_FAR[2]
        if (r * 7 + c * 3) % WALL_ODD == 0:
            tone = WALL_FAR[1]
        for reach, stone, j in bands:
            if mean[sid] <= reach:
                tone, line = stone, j
                break
        mine = wall & (stone_id == sid)
        a[mine & ~joint] = R(tone)
        a[mine & joint] = R(line)


def light_distance(mouth):
    """Art px from the mouth's edge; on the ground (below WALL_FOOT) the
    light spills further, so the way there counts for less."""
    ys = np.arange(360)[:, None].repeat(640, 1).astype(float)
    d = ndi.distance_transform_edt(~mouth)
    reach = np.interp(ys, [WALL_FOOT - 4, WALL_FOOT + 14], [1.0, GROUND_REACH])
    return d * reach


def relight(a, m, mouth, fall, keep=None):
    """The cellar's light on [param a] inside [param m] falls off in the
    bands of [param fall]; past them the Mould ramp is gone."""
    d = light_distance(mouth)
    ys = np.arange(360)[:, None].repeat(640, 1)
    xs = np.arange(640)[None, :].repeat(360, 0)
    wall = (ys < WALL_FOOT) & (xs >= 367) & (xs < 500)
    grass = ~wall & ((ys < 312) | (xs >= 500))
    src = a.copy()
    todo = m & ~mouth
    if keep is not None:
        todo &= ~keep
    names = {"M%d" % (i + 1): MOULD[i] for i in range(6)}
    names.update({"N%d" % (i + 1): N[i] for i in range(6)})
    for step in range(6):
        was = is_hex(src, MOULD[step]) & todo
        lo = -1.0
        for reach, row in fall:
            a[was & (d > lo) & (d <= reach)] = R(names[row.split()[step]])
            lo = reach
        far_off = was & (d > lo)
        a[far_off & wall] = R(OFF_WALL[step])
        a[far_off & grass] = R(OFF_GRASS[step])
        a[far_off & ~wall & ~grass] = R(OFF_MUD[step])
    # the value cap on the wall wherever the strong light has not reached
    remap(a, todo & wall & (d > fall[1][0]), WALL_CAP)


def tidy(a, region, colours, smallest):
    """[param region] of [param a] matched to [param colours], then a
    majority filter and clusters under [param smallest] px merged into
    their neighbours: broad clean clusters as on the tavern side of the
    road (art bible 8.2: no orphan pixels)."""
    ground = region
    GROUND = colours
    GROUND_MIN_CLUSTER = smallest
    # The whole neighbourhood is read (so a cluster that runs on outside
    # the repaint counts whole), only the ground is written.
    x0, y0 = 226, 236
    crop = a[y0:, x0:].astype(float)
    g = ground[y0:, x0:]
    every = sorted(set(GROUND) | {"%02X%02X%02X" % tuple(c) for c in np.unique(a[y0:, x0:].reshape(-1, 3), axis=0)})
    allowed = np.array([h in GROUND for h in every])
    pal = np.array([R(h) for h in every])
    idx = sp.quantise(crop, pal, 1.0)
    gpal = np.array([R(h) for h in GROUND])
    gidx = sp.quantise(crop, gpal, 1.0)
    to_every = np.array([every.index(h) for h in GROUND])
    idx = np.where(g, to_every[gidx], idx)
    full = np.ones(idx.shape, bool)
    for _ in range(2):
        idx = np.where(g, sp.majority(idx, full, 2), idx)
        cleaned, _n = sp.min_cluster(idx, full, GROUND_MIN_CLUSTER, None, 3)
        idx = np.where(g & allowed[cleaned], cleaned, idx)
    a[y0:, x0:][g] = pal[idx][g].astype(np.uint8)



# The thing's hands on the road's lip (art px): the knuckles (centre x, y
# of a low mound), the forearm back into the dark, which way the talons
# lean (-1 left, 1 right) and how long they are. Three thick talons each,
# hooked over the lip: hands gripping an edge, not a spider's legs.
HAND_LEFT = {"at": (410, 321), "arm": [(418, 322), (410, 321)], "lean": -1, "len": 9}
HAND_RIGHT = {"at": (465, 334), "arm": [(457, 331), (465, 334)], "lean": 1, "len": 9}
# The same hands in the lightning frame, planted wide at the ends of its arms.
RISEN_HAND_LEFT = {"at": (396, 315), "arm": [(401, 311), (396, 315)], "lean": -1, "len": 11, "talon_rim": False}
RISEN_HAND_RIGHT = {"at": (473, 327), "arm": [(468, 323), (473, 327)], "lean": 1, "len": 11, "talon_rim": False}
KNUCKLES = (8, 4)
# The calm frame's lit lip: the road's edge under the arch takes the light
# in two hard-edged bands, (reach in art px from the dark, tone), from art
# row LIP_FROM down, and the hands lie on it as silhouettes.
LIP_LIGHT = [(13, "5C5A2A"), (5, "8A8638")]
LIP_FROM = 316
TALONS = 3
TALON_GAP = 5
# Round each hand the mud is lit for APRON px (the light out of the arch
# on the road's lip), so the Ink hand stands off it: the dark tones of
# the ground there become this one.
APRON = 3
APRON_DARK = "0E0A12 1C1622 2A140F 3A1F1A 1B1A10 36341C 25381F 142033 1F3550".split()
# The risen thing in the lightning frame: its head, its two shoulders and
# the back between them (ellipses: centre x, y, radii), and each arm from
# the shoulder over the elbow to the hand.
RISEN = [(437, 295, 12, 14), (418, 303, 12, 11), (458, 303, 12, 11), (438, 314, 27, 24)]
ARM_LEFT = [(412, 301), (395, 302), (401, 313)]
ARM_RIGHT = [(464, 301), (481, 309), (468, 325)]
# Its two great eyes and the lesser ones (top-left, art px), calm and risen.
EYES_MAIN = 2
# The great eyes' pixels, left and right: slanted in towards each other.
MAIN_EYE = (['66.', '656'], ['.66', '656'])
RISEN_EYES = [(431, 289), (440, 289), (436, 295), (427, 294), (446, 294), (437, 285)]
# Its mouth, risen: the gape, and the teeth of the upper and the lower jaw
# (x of each tooth's left px; the upper jaw's y, the lower jaw's).
GAPE = [(426, 300), (446, 300), (448, 305), (446, 311), (441, 315), (432, 315), (426, 311), (424, 305)]
TEETH_UP = (427, 431, 435, 439, 443)
TEETH_DOWN = (429, 433, 437, 441)
TEETH_Y = (300, 309)


def stroke(mask, pts, widths):
    """A polyline into [param mask], each segment its own width (px)."""
    im = Image.fromarray(mask.astype(np.uint8) * 255, "L")
    d = ImageDraw.Draw(im)
    for i in range(len(pts) - 1):
        w = widths[min(i, len(widths) - 1)]
        d.line([pts[i], pts[i + 1]], fill=255, width=w)
        if w > 2:
            r = w // 2
            d.ellipse([pts[i][0] - r, pts[i][1] - r, pts[i][0] + r, pts[i][1] + r], fill=255)
    return np.asarray(im) > 0


def hand_masks(hand):
    """The hand's silhouette, and its lit rim: along the top of the
    knuckles and down the outer edge of each talon."""
    cx, cy = hand["at"]
    lean = hand["lean"]
    rx, ry = KNUCKLES
    im = Image.new("L", (640, 360), 0)
    d = ImageDraw.Draw(im)
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)
    mound = np.asarray(im) > 0
    rim = top_edge(mound)
    talons = np.zeros_like(rim)
    for i in range(TALONS):
        k = i - TALONS // 2
        bx, by = cx + k * TALON_GAP + lean, cy + 1
        tip = (bx + lean * 3 + k, cy + hand["len"] - abs(k))
        d.polygon([(bx - 2, by), (bx + 2, by), tip], fill=255)
        d.line([(bx, by), tip], fill=255, width=2)
        edge = Image.new("L", (640, 360), 0)
        ImageDraw.Draw(edge).line([(bx + lean * 2, by + 2), (bx + lean * 2 + (tip[0] - bx) // 2, by + 2 + (tip[1] - by) // 2)],
                                  fill=255, width=1)
        talons |= np.asarray(edge) > 0
    body = np.asarray(im) > 0
    body = stroke(body, hand["arm"], [7])
    return body, (rim | talons) & body if hand.get("talon_rim", True) else rim & body


def top_edge(mask, depth=1):
    """The pixels of [param mask] with open air within [param depth] px above."""
    edge = np.zeros_like(mask)
    for k in range(1, depth + 1):
        up = np.zeros_like(mask)
        up[k:] = mask[:-k]
        edge |= mask & ~up
    return edge


def paint_hand(a, hand, rim, apron, clear):
    """A hand in Ink (the darkest neutral) with a ridge of [param rim] from
    each knuckle to its talon's point, so it stands off the roots and the
    mud; the dark of the ground within APRON px of it is lit [param apron].
    [param clear]: where nothing but the Ink is laid (the dark of the arch,
    the thing's own body)."""
    body, ridge = hand_masks(hand)
    near = ndi.binary_dilation(body, iterations=APRON) & ~clear
    a[near & ~body & any_hex(a, APRON_DARK)] = R(apron)
    a[body] = R(INK)
    a[ridge] = R(rim)
    return body


def paint_eyes(a, eyes, n_main):
    """Two great eyes (3 x 2, Mould 6) and the lesser ones as pinpricks."""
    for i, (x, y) in enumerate(eyes):
        if i < n_main:
            put(a, x, y, MAIN_EYE[i % 2], {"6": MOULD[5], "5": MOULD[4]})
        else:
            put(a, x, y, ["...", ".4."], {"4": MOULD[3]})


def old_dark(lit, creature_m):
    """The lightning frame's own dark shape of the thing (it is redrawn)."""
    dark = np.zeros((360, 640), bool)
    for h in (INK, "1C1622", MOULD[0]):
        dark |= is_hex(lit, h)
    dark &= creature_m
    return ndi.binary_fill_holes(ndi.binary_closing(dark, iterations=2))


def risen_body(mouth):
    """The risen thing's silhouette: head between two shoulders over a
    broad back that fills the arch, arms out to the hands. Nothing of it
    below the road's lip."""
    im = Image.new("L", (640, 360), 0)
    d = ImageDraw.Draw(im)
    for (cx, cy, rx, ry) in RISEN:
        d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)
    body = np.asarray(im) > 0
    ys = np.arange(360)[:, None].repeat(640, 1)
    body &= mouth | (ys < MOUTH[1])
    for arm in (ARM_LEFT, ARM_RIGHT):
        body = stroke(body, arm, [9, 8])
    return ndi.binary_fill_holes(body)


def build(debug=None):
    far = np.asarray(Image.open(FAR).convert("RGB")).copy()
    calm = quantise(os.path.join(HERE, "raw", "title_threat_B_uHJT.png"), LAMP_BOXES)
    flash = quantise(os.path.join(HERE, "raw", "title_threat_flash_FJRX.png"), FLASH_LAMP_BOXES, 0.5, 0.88)
    m = poly_mask(MASK)
    out = far.copy()
    out[m] = calm[m]
    remap(out, rect_mask(NO_WARM) & m, WARM_TO)
    mouth = arch_mouth()
    lamps = rect_mask(LAMP_BOXES)
    remap(out, m & ~lamps & rect_mask([(367, 243, 500, WALL_FOOT + 10)]), WALL_WARM)
    relight(out, m, mouth, FALL_CALM)
    ys = np.arange(360)[:, None].repeat(640, 1)
    xs = np.arange(640)[None, :].repeat(360, 0)
    ground = m & ((ys >= WALL_FOOT) | (xs < 367))
    tidy(out, ground & ~mouth & ~lamps, GROUND, GROUND_MIN_CLUSTER)
    tidy(out, m & ~ground & ~lamps, SIDES, SIDES_MIN_CLUSTER)
    paint_wall(out, m, mouth, WALL_CALM, LAMP_BOXES[0])
    ring = paint_arch(out, mouth, (MOULD[1], MOULD[3], MOULD[2], MOULD[4]))
    fixes(out, far, calm, ring)
    creature_m = poly_mask(CREATURE)
    roots_m = poly_mask(ROOTS) & m
    # the lightning frame over the same region
    lit = out.copy()
    lit[m] = flash[m]
    remap(lit, rect_mask(NO_WARM) & m, WARM_TO)
    body = risen_body(mouth)
    lit[old_dark(lit, creature_m) & ~mouth] = R(MOULD[3])
    flamps = rect_mask(FLASH_LAMP_BOXES)
    remap(lit, m & ~flamps & rect_mask([(367, 243, 500, WALL_FOOT + 10)]), WALL_WARM)
    relight(lit, m, mouth, FALL_FLASH)
    tidy(lit, ground & ~flamps, GROUND + [MOULD[5]], GROUND_MIN_CLUSTER)
    tidy(lit, m & ~ground & ~flamps, SIDES + MOULD[4:], SIDES_MIN_CLUSTER)
    paint_wall(lit, m, mouth, WALL_FLASH, FLASH_LAMP_BOXES[0])
    paint_arch(lit, mouth, (MOULD[2], MOULD[4], MOULD[3], MOULD[5]))
    flash_fixes(lit, body)
    xs = np.arange(640)[None, :].repeat(360, 0)
    # 1. the light: the lightning frame's wall, arch, doors, mud and puddles
    light = np.zeros((360, 640, 4), np.uint8)
    env = m & ~creature_m & ~roots_m & (xs < 512) & ~rect_mask([FLASH_LAMP_BOXES[0]])
    # the inn wall's end stones: the light falls off in a step, not a line
    env &= ~((xs < 376) & (np.arange(360)[:, None].repeat(640, 1) < 294))
    diff = (lit != out).any(-1)
    light[env & diff, :3] = lit[env & diff]
    light[env & diff, 3] = 255
    stepped = out.copy()
    remap(stepped, np.ones((360, 640), bool), STEP_UP)
    under = creature_m & m & (stepped != out).any(-1)
    light[under, :3] = stepped[under]
    light[under, 3] = 255
    # 2. the thing itself, 3. the roots lifted
    creature = np.zeros((360, 640, 4), np.uint8)
    creature[creature_m, :3] = lit[creature_m]
    creature[creature_m, 3] = 255
    roots = np.zeros((360, 640, 4), np.uint8)
    rd = roots_m & diff
    roots[rd, :3] = lit[rd]
    roots[rd, 3] = 255
    meta = {"_comment": "Written by _source/build_threat_painting.py: where each patch sits on threat.png (art px).",
            "size": [640, 360]}
    for name, img in (("light", light), ("creature", creature), ("roots", roots)):
        ys, xx = np.nonzero(img[..., 3])
        box = (int(xx.min()), int(ys.min()), int(xx.max()) + 1, int(ys.max()) + 1)
        Image.fromarray(img, "RGBA").crop(box).save(os.path.join(OUT, "threat_%s.png" % name))
        meta[name] = {"at": [box[0], box[1]], "size": [box[2] - box[0], box[3] - box[1]],
                      "pixels": int((img[..., 3] > 0).sum())}
    meta["hands"] = []
    for hand in (HAND_LEFT, HAND_RIGHT):
        ys_, xs_ = np.nonzero(hand_masks(hand)[0])
        meta["hands"].append([int(xs_.min()) - 1, int(ys_.min()) - 2, int(xs_.max() - xs_.min()) + 3, int(ys_.max() - ys_.min()) + 4])
    meta["eyes"] = [list(e) for e in EYES]
    meta["eyes_painted"] = EYES_PAINTED
    Image.fromarray(np.dstack([out, np.full((360, 640), 255, np.uint8)]), "RGBA").save(os.path.join(OUT, "threat.png"))
    with open(os.path.join(HERE, "threat_meta.json"), "w") as f:
        json.dump(meta, f, indent=1)
        f.write("\n")
    check_code(meta)
    same = int((~m).sum()), int(((out == far).all(-1) & ~m).sum())
    print("outside the mask: %d px, identical to far.png: %d" % same)
    print("repainted: %d px (%.1f%% of the frame)" % (int(m.sum()), 100.0 * m.sum() / 230400))
    print("colours:", len(Image.fromarray(out).getcolors(1000)))
    print(json.dumps(meta))
    if debug:
        Image.fromarray(calm).save(os.path.join(debug, "calm_q.png"))
        Image.fromarray(flash).save(os.path.join(debug, "flash_q.png"))
        full = out.copy()
        for img in (light, roots, creature):
            a = img[..., 3] > 0
            full[a] = img[a][:, :3]
        Image.fromarray(full).save(os.path.join(debug, "flash_full.png"))
        half = out.astype(float)
        a = light[..., 3] > 0
        half[a] = half[a] * 0.55 + light[a][:, :3] * 0.45
        Image.fromarray(half.astype(np.uint8)).save(os.path.join(debug, "build_half.png"))
    return out


def check_code(meta):
    """Observation: do the constants in title_breach_art.gd match this build?"""
    import re
    path = os.path.join(ROOT, "src", "ui", "title", "title_breach_art.gd")
    if not os.path.exists(path):
        print("title_breach_art.gd not found: constants not compared")
        return
    src = open(path).read()
    for name in ("light", "creature", "roots"):
        at = re.search(r"const %s_AT := Vector2\((\d+), (\d+)\)" % name.upper(), src)
        size = re.search(r"const %s_SIZE := Vector2i\((\d+), (\d+)\)" % name.upper(), src)
        got = [int(v) for v in at.groups()] if at else None, [int(v) for v in size.groups()] if size else None
        print("%s: code %s, build %s%s" % (name, got, (meta[name]["at"], meta[name]["size"]),
                                           "" if got == (meta[name]["at"], meta[name]["size"]) else "  <- differs"))
    hands = [[int(v) for v in h] for h in re.findall(r"Rect2\((\d+), (\d+), (\d+), (\d+)\)", src.split("const HANDS:")[1].split("\n")[0])]
    print("hands: code %s, build %s%s" % (hands, meta["hands"], "" if hands == meta["hands"] else "  <- differs"))
    eyes = [[int(a), int(b)] for a, b in re.findall(r"Vector2\((\d+), (\d+)\)", src.split("const EYES:")[1].split("= [")[1].split("]")[0])]
    print("eyes: code and build %s" % ("agree" if eyes == meta["eyes"] else "differ"))


def fixes(out, far, calm, ring):
    """Hand-placed pixels on the calm composite: the eyes and the hands."""
    # The eyes: the frame's own were smeared by the resample. Clear the dark
    # of the arch round them, then two great eyes and three pinpricks, so
    # the thing has a face and not a spider's cluster.
    dark = np.zeros((360, 640), bool)
    dark[310:331, 420:456] = True
    for h in MOULD[1:]:
        m = is_hex(out, h) & dark
        out[m] = R(INK)
    paint_eyes(out, EYES[:EYES_PAINTED], EYES_MAIN)
    # The hands: Ink with a mid-green rim (Mould 3, Mould 4 on the knuckles
    # and the talons).
    mouth = arch_mouth()
    ys = np.arange(360)[:, None].repeat(640, 1)
    d = ndi.distance_transform_edt(~mouth)
    for reach, tone in LIP_LIGHT:
        out[(d > 0) & (d <= reach) & (ys >= LIP_FROM) & ~ring] = R(tone)
    for hand in (HAND_LEFT, HAND_RIGHT):
        paint_hand(out, hand, MOULD[3], MOULD[2], mouth)


def flash_fixes(lit, body):
    """The risen thing on the lightning frame: an Ink silhouette cut from
    the frame's own dark, a 2 px Mould rim along the head and the shoulders
    (art bible 4.6 rule 3: a boss wears its act's colour 2 px thick there),
    arms and hands as in the calm frame but lit harder, two great eyes and a
    mouth with both jaws' teeth."""
    hands = [hand_masks(h) for h in (RISEN_HAND_LEFT, RISEN_HAND_RIGHT)]
    whole = ndi.binary_fill_holes(ndi.binary_closing(body | hands[0][0] | hands[1][0], iterations=2))
    near = ndi.binary_dilation(whole, iterations=APRON) & ~whole
    lit[near & any_hex(lit, APRON_DARK)] = R(MOULD[3])
    lit[whole] = R(INK)
    ys = np.arange(360)[:, None].repeat(640, 1)
    lit[top_edge(body, 2) & (ys < 306)] = R(MOULD[4])
    lit[top_edge(body, 1) & (ys < 306)] = R(MOULD[5])
    for _hand, ridge in hands:
        lit[ridge] = R(MOULD[4])
    # the mouth: the gape a shade off the Ink, a lit lower lip, teeth
    gape = poly_mask(GAPE)
    lit[gape] = R(MOULD[0])
    lower = gape & ~np.roll(gape, -1, 0)
    lit[np.roll(lower, 1, 0)] = R(MOULD[2])
    for i, x in enumerate(TEETH_UP):
        put(lit, x, TEETH_Y[0], ["444", "555", ".5.", ".5."][:4 - i % 2], {"4": MOULD[3], "5": MOULD[4]})
    for i, x in enumerate(TEETH_DOWN):
        put(lit, x, TEETH_Y[1] + i % 2, [".5.", ".5.", "555", "444"][i % 2:], {"4": MOULD[3], "5": MOULD[4]})
    paint_eyes(lit, RISEN_EYES, EYES_MAIN)


if __name__ == "__main__":
    build(sys.argv[1] if len(sys.argv) > 1 else None)
