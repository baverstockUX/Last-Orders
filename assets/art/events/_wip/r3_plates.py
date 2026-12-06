#!/usr/bin/env python3
"""Round 3 plate passes: reads the round 2 plates (r3/before/<id>.png, the
output of build_events.py; r3/base/<id>.png for a plate rebuilt from a new
source) and writes the round 3 plates to assets/art/events/ under their
art bible 8.4 names (plate_names.py: ui_event-<id>_256x192.png). Each recipe names the critic note it answers
(production/qa/evidence/art/critic-events-r2-A.md and -B.md).

Every plate then gets the shared finish: at most 16 colours (budget), no
cluster under 2 px outside the hand-drawn marks (sweep) and a census line.

Usage: python3 r3_plates.py [event_id ...]   (no ids: every recipe)
       python3 r3_plates.py --out DIR [ids]  (write elsewhere, for trials)
"""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import r3_surfaces as s  # noqa: E402
import r3_draw as d  # noqa: E402
import plate_names  # noqa: E402
import plate_passes as pp  # noqa: E402

SRC = os.path.join(HERE, "r3", "before")
OUT = os.path.abspath(os.path.join(HERE, ".."))

# Ladders (dark to light).
COOL = s.L("N1", "N2", "N3", "N4", "N5", "N6")
COOL_DIM = s.L("N1", "N2", "N3", "N4", "N5")
WARM = s.L("W1", "W2", "W3", "W4", "W5", "W6")
WOOD = s.L("W1", "W2", "W3", "W4", "W5")
IRON = s.L("N1", "N2", "N3", "N4", "N5", "N6")
STONE2 = s.L("N1", "C1", "C2", "C3", "C4", "C5")
TEAL = s.L("T1", "T2", "T3", "T4", "T5", "T6")
VEL = s.L("V1", "V2", "V3", "V4", "V5")
GILT = s.L("W1", "W2", "W3", "W4", "F5", "W6")
MOULD = ["M1", "M2", "M3", "M4", "M5", "M6"]
FLAMES = ["F4", "F5", "F6", "H4", "H5", "H6", "N8"]

RECIPES = {}
# Colours the 16-colour budget never removes, per plate (default: the flame
# and glint colours, so lights keep their fire).
PROTECT = {}
PREFER = {}
DEFAULT_PROTECT = ["F5", "F6", "N8", "T6", "C6", "M2", "M3"]


def recipe(eid):
    def deco(fn):
        RECIPES[eid] = fn
        return fn
    return deco


def keep_marks(a, names):
    return s.mask_of(a, names)


# Act 1

@recipe("a1_rat_dice")
def rat_dice(a):
    """Critic A 1: the wall at x 0 to 95, y 0 to 70 (Oak and Honey blotches
    on mauve stone read as spills): cool brick courses, so only the candle
    and the table are warm. Crate as planks, the cloth as folds."""
    keep = keep_marks(a, MOULD + FLAMES)
    wall = s.box([(0, 0, 120, 78), (120, 0, 256, 40), (150, 0, 256, 112)]) & ~keep
    wall &= ~s.box([(96, 40, 150, 100), (150, 56, 230, 112), (200, 40, 230, 60)])
    s.courses(a, wall, [COOL_DIM], bw=11, bh=5, seed=3, lift=-0.2)
    crate = s.poly([(30, 150), (150, 150), (200, 146), (204, 192), (30, 192)]) & ~keep
    s.staves(a, crate, [COOL, WOOD], vertical=False, widths=[7, 9, 8], y0=150, seed=4)
    cloth = s.box([(200, 112, 256, 192)]) & ~keep
    s.folds(a, cloth, [COOL], sigma=(6.0, 1.0))
    return None


@recipe("a1_leaking_cask")
def leaking_cask(a):
    """Critic A 4 and 1: the leak is drawn (a dark trickle from a stave seam
    to a glossy pool with a Straw glint), the barrel is rebuilt as a lying
    cask (staves along its length, 3 tones plus a Honey top highlight, iron
    hoops in N3 to N5), the candlestick-like upright is gone, the wall and
    floor are courses and flagstones."""
    keep = keep_marks(a, MOULD + FLAMES)
    wall = s.box([(0, 0, 256, 138)]) & ~keep & ~s.box([(44, 30, 76, 70)])
    s.courses(a, wall, [COOL_DIM, WOOD], bw=11, bh=5, seed=11, lift=-0.1)
    floor = s.box([(0, 139, 256, 192)]) & ~keep
    s.cool(a, floor & ~s.ellipse_mask(60, 150, 56, 14) & ~s.ellipse_mask(140, 152, 40, 8))
    s.flags(a, floor, [COOL_DIM, WOOD], rows=[139, 145, 152, 161, 172, 186, 200], vp=(150, -60), base_w=30,
            seed=12, lift=-0.3)
    s.rect(a, 0, 138, 256, 139, "N1")
    return d.leaking_cask(a)


PROTECT["a1_ratcatcher"] = ["F5", "F6", "C2", "C3", "M2", "M3", "W1"]


@recipe("a1_ratcatcher")
def ratcatcher(a):
    """Critic A 1: Oak patches on the wall (x 0 to 256, y 0 to 130) become
    cool courses with a warm pool round the lantern only; the face is
    redrawn (r3_draw.ratcatcher_face); floor as flagstones."""
    keep = keep_marks(a, MOULD + FLAMES)
    lamp = s.box([(68, 14, 92, 52)])
    fig = s.box([(98, 0, 152, 142), (166, 130, 222, 172)]) | lamp
    arch = s.box([(186, 44, 246, 140)])
    wall = s.box([(0, 0, 256, 138)]) & ~keep & ~fig & ~arch & ~s.box([(0, 84, 56, 150), (228, 90, 256, 150)])
    s.cool(a, wall & ~s.ellipse_mask(80, 40, 58, 44))
    s.courses(a, wall, [COOL_DIM, WOOD], bw=11, bh=5, seed=21, lift=-0.1)
    s.flatten(a, arch & ~keep, [COOL_DIM], sigma=1.4)
    floor = s.box([(0, 140, 256, 192)]) & ~keep & ~fig
    s.cool(a, floor & ~s.ellipse_mask(110, 150, 60, 12))
    s.flags(a, floor, [COOL_DIM, WOOD], rows=[140, 146, 153, 162, 173, 187, 200], vp=(110, -60), base_w=30,
            seed=22, lift=-0.2)
    s.shift(a, floor, WOOD, -1)
    s.flatten(a, s.box([(0, 84, 56, 150), (228, 90, 256, 150)]) & ~keep, [COOL_DIM, WOOD], sigma=1.2)
    return d.ratcatcher_face(a) | lamp


@recipe("a1_strongbox")
def strongbox(a):
    """Critic A (all plates, section 6): the mottled wall becomes courses,
    warm only in the lantern's pool, and the floor flagstones."""
    keep = keep_marks(a, MOULD + FLAMES)
    chest = s.box([(86, 72, 204, 166), (200, 28, 246, 96)])
    wall = s.box([(0, 0, 256, 120)]) & ~keep & ~chest
    s.cool(a, wall & ~s.ellipse_mask(222, 52, 70, 60))
    s.courses(a, wall, [COOL_DIM, WOOD], bw=11, bh=5, seed=31, lift=-0.1)
    floor = s.box([(0, 120, 256, 192)]) & ~keep & ~chest
    s.flags(a, floor, [COOL_DIM, WOOD], rows=[120, 126, 133, 142, 153, 167, 184, 200], vp=(150, -60), base_w=28,
            seed=32, lift=-0.2)
    s.shift(a, floor, WOOD, -1)
    s.flatten(a, chest & ~keep & ~s.box([(200, 28, 246, 96)]), [IRON, WOOD], sigma=0.8)
    return s.box([(200, 28, 246, 96)])


PROTECT["rat_court_audience"] = ["F1", "F2", "F3", "F5", "F6", "N7", "W2", "W3", "W4", "W5", "W6",
                                  "N1", "N2", "N3", "N4", "N5"]
PREFER["rat_court_audience"] = {s.c("W1"): s.c("N2"), s.c("F4"): s.c("F5")}


@recipe("rat_court_audience")
def rat_court(a):
    """Critic B 2 and A (nice to have): the king redrawn (r3_draw.rat_king);
    Blood F2 cut from 8% to lit edges only: carpet, banners and sash in Wine
    F1, F2 on their left (lit) edge; the loose F2 blobs on the left wall
    (x 84 to 92, y 10 to 30) are wall again; walls as courses."""
    keep = keep_marks(a, MOULD + FLAMES)
    red = s.mask_of(a, ["F2", "F3"])
    blobs = s.box([(76, 4, 98, 56)]) & red
    a[blobs, :3] = s.rgb("N3")
    s.remap(a, [("F2", "F1"), ("F3", "F1")])
    wall = (s.box([(0, 0, 256, 96)]) & ~keep & ~s.box([(100, 8, 172, 100), (168, 14, 206, 70)]))
    warm = s.mask_of(a, WARM)
    s.courses(a, wall & ~warm, [COOL_DIM], bw=11, bh=5, seed=41, lift=-0.1)
    s.flatten(a, wall & warm, [WOOD], sigma=1.3)
    s.flatten(a, s.box([(100, 8, 172, 100)]) & ~keep & ~s.box([(110, 10, 150, 80)]), [COOL_DIM, WOOD], sigma=1.0)
    crowd = s.box([(0, 90, 256, 192)]) & ~keep
    s.flatten(a, crowd & ~s.mask_of(a, ["F1"]), [COOL_DIM, WOOD], sigma=0.9)
    wine = s.mask_of(a, ["F1"]) & s.box([(0, 80, 256, 192)])
    s.sweep(a, 4, mask=wine)
    wine = s.mask_of(a, ["F1"])
    a[s.inner_edge(wine, "left") & s.inner_edge(wine, "top") | (s.inner_edge(wine, "top") & s.box([(90, 120, 180, 170)])), :3] = s.rgb("F2")
    return d.rat_king(a) | s.box([(168, 14, 206, 70)])


def cool_warm_walls(a, wall, seed, bw=11, bh=5, warm_sigma=1.3):
    """Courses on the cool stone; the warm-lit stone (arches, light pools)
    keeps its shape and is only smoothed, so arch curves survive."""
    warm = s.mask_of(a, WARM)
    s.courses(a, wall & ~warm, [COOL_DIM], bw=bw, bh=bh, seed=seed, lift=-0.1)
    s.flatten(a, wall & warm, [WOOD], sigma=warm_sigma)


@recipe("brewer_barrels")
def brewer_barrels(a):
    """Critic B 7 and A 1: Wendel pinned under a toppled cask
    (r3_draw.brewer_pinned); the grey block with holes at x 0 to 28, y 112
    to 135 becomes wall; walls as courses, floor as flagstones, the barrels
    smoothed into staves-length clusters."""
    keep = keep_marks(a, MOULD + FLAMES)
    figs = s.box([(60, 18, 176, 100), (156, 30, 186, 70)])
    rats = s.box([(0, 144, 50, 168), (165, 158, 215, 190), (228, 142, 256, 170), (60, 150, 112, 172)])
    block = s.box([(0, 104, 32, 138)])
    a[block, :3] = s.rgb("N3")
    wall = s.box([(0, 0, 256, 140)]) & ~keep & ~figs & ~s.box([(30, 60, 250, 140)])
    wall |= block
    cool_warm_walls(a, wall, 51)
    s.flatten(a, s.box([(30, 60, 250, 140)]) & ~figs & ~keep, [COOL_DIM, WOOD], sigma=1.0)
    floor = s.box([(0, 140, 256, 192)]) & ~keep & ~rats
    s.cool(a, floor & ~s.ellipse_mask(140, 140, 50, 14))
    s.flags(a, floor, [COOL_DIM, WOOD], rows=[140, 146, 153, 162, 173, 187, 200], vp=(128, -60), base_w=28,
            seed=52, lift=-0.2)
    s.shift(a, floor, WOOD, -1)
    s.flatten(a, rats & ~keep, [COOL_DIM, WOOD], sigma=0.7)
    return d.brewer_pinned(a) | s.box([(156, 30, 186, 70)])


def act1_room(a, seed, props, floor_y, vp=(128, -60), keep_extra=None, bw=11, bh=5, warm_pool=None):
    """The shared Act 1 surface pass: walls (cool courses, warm stone
    smoothed so arches keep their curve), flagstones from floor_y down,
    props (boxes) only smoothed. warm_pool: (cx, cy, rx, ry) of the light on
    the floor; warm floor outside it goes cool."""
    keep = keep_marks(a, MOULD + FLAMES)
    if keep_extra is not None:
        keep |= keep_extra
    pm = s.box(props)
    wall = s.box([(0, 0, 256, floor_y)]) & ~keep & ~pm
    cool_warm_walls(a, wall, seed, bw=bw, bh=bh)
    floor = s.box([(0, floor_y, 256, 192)]) & ~keep & ~pm
    if warm_pool is not None:
        s.cool(a, floor & ~s.ellipse_mask(*warm_pool))
    rows = [floor_y]
    h_ = 6
    while rows[-1] < 200:
        rows.append(rows[-1] + h_)
        h_ = int(h_ * 1.35) + 1
    s.flags(a, floor, [COOL_DIM, WOOD], rows=rows, vp=vp, base_w=28, seed=seed + 1, lift=-0.2)
    s.shift(a, floor, WOOD, -1)
    return keep


@recipe("collectors_notice")
def collectors_notice(a):
    """Critic A 1 (all plates): the wall and floor as courses and flags, the
    post as vertical staves; the notice, seal and lantern untouched."""
    notice = s.box([(94, 22, 186, 148), (184, 34, 238, 132)])
    keep = act1_room(a, 61, [(160, 0, 204, 192)], 150, keep_extra=notice, warm_pool=(200, 160, 50, 14))
    post = s.box([(160, 0, 204, 192)]) & ~keep
    s.folds(a, post, [COOL_DIM, WOOD], sigma=(9.0, 1.2))
    return notice


@recipe("a1_candle_shrine")
def candle_shrine(a):
    """Critic A 1, and the nice to have: the altar face (x 110 to 150, y 80
    to 130) showed a carved saint, the text promises wax cut into crowded
    script. The niche becomes a wax panel with four rows of 1 px Oak tick
    marks (illegible marks, not letters)."""
    altar = s.box([(52, 14, 206, 176)])
    act1_room(a, 71, [(52, 14, 206, 176)], 156, warm_pool=(128, 160, 80, 20))
    s.flatten(a, altar & ~keep_marks(a, FLAMES), [COOL_DIM, WOOD], sigma=0.8)
    drawn = d.wax_script(a, 110, 84, 38, 46)
    return drawn | keep_marks(a, FLAMES)


@recipe("edrics_cellar")
def edrics_cellar(a):
    """Critic A 1 (the arch at x 0 to 60 and the most fragmented plate) and
    B 9 (the lintel medallion becomes a burnt brand with a two-stroke mark):
    arch and walls as courses, the gate smoothed, flags below."""
    gate = s.box([(58, 28, 218, 168)])
    act1_room(a, 81, [(58, 28, 218, 168)], 168, warm_pool=(170, 175, 50, 16))
    s.flatten(a, gate & ~keep_marks(a, FLAMES), [COOL_DIM, WOOD, s.L("N1", "L1", "L2")], sigma=0.7)
    return d.brand(a, 136, 26)


PROTECT["brides_ring"] = ["N1", "N2", "N3", "N4", "N5", "N6", "N7", "N8", "H4", "H5", "H6", "F1", "F2",
                           "W2", "W3", "W4"]
PREFER["brides_ring"] = {s.c("W1"): s.c("N2"), s.c("H1"): s.c("N1"), s.c("H2"): s.c("W2"),
                         s.c("W5"): s.c("H5"), s.c("W6"): s.c("H6"), s.c("F6"): s.c("H6"), s.c("H3"): s.c("W3")}


@recipe("brides_ring")
def brides_ring(a):
    """Critic A 1 (all plates) and the nice to haves: walls as courses away
    from the fire, the table as planks under a Wine card cloth, three fanned
    Bone cards by the ring and a Spark glint on it."""
    keep = keep_marks(a, ["H3", "H4", "H5", "H6"])
    bride = s.box([(36, 26, 160, 176), (126, 84, 230, 170)])
    wall = s.box([(0, 0, 256, 150)]) & ~keep & ~bride & ~s.box([(186, 20, 256, 110)])
    cool_warm_walls(a, wall, 91)
    floor = s.box([(0, 150, 256, 192)]) & ~keep & ~bride
    s.flags(a, floor, [COOL_DIM, WOOD], rows=[150, 156, 163, 172, 184, 200], vp=(128, -60), base_w=28, seed=92,
            lift=-0.2)
    return d.brides_cards(a) | keep


@recipe("quiet_corner")
def quiet_corner(a):
    """Critic A (nice to have): the left third (x 0 to 70) lifted one step
    so its shapes read; the lit wall as big courses, the cot smoothed."""
    s.shift(a, s.box([(0, 0, 72, 192)]), COOL, 1)
    cot = s.box([(56, 84, 176, 168)])
    act1_room(a, 101, [(56, 84, 176, 168), (210, 150, 256, 192)], 168, bw=15, bh=7, warm_pool=(220, 180, 60, 20))
    s.flatten(a, cot & ~keep_marks(a, FLAMES), [COOL_DIM, WOOD], sigma=0.9)
    return keep_marks(a, FLAMES)


@recipe("any_lost_verse")
def any_lost_verse(a):
    """Critic A 1 (the back wall at y 0 to 100) and the nice to have: the
    wall as big stone courses lit from the candle; the candle cut to a stub;
    two coins folded into the scrap's edge."""
    d.shorten_candle(a, (166, 20, 206, 76), 30)
    a[s.box([(166, 20, 206, 50)]), :3] = s.rgb("W2")
    table = s.box([(20, 96, 256, 192)])
    keep = keep_marks(a, MOULD + FLAMES)
    wall = s.box([(0, 0, 256, 96)]) & ~keep & ~s.box([(150, 40, 240, 100)])
    s.courses(a, wall, [COOL_DIM, WOOD], bw=15, bh=7, seed=111, lift=-0.1)
    s.flatten(a, table & ~keep_marks(a, FLAMES) & ~s.box([(30, 60, 150, 130)]), [COOL_DIM, WOOD], sigma=0.9)
    return d.lost_verse(a)


PROTECT["smiths_mark"] = ["F4", "F5", "T6", "N1"]


@recipe("smiths_mark")
def smiths_mark(a):
    """Critic A 2 and B 1: repainted from scratch on the grid
    (r3_draw.smiths_mark_pillar); nothing of the round 2 plate is kept."""
    a[...] = d.smiths_mark_pillar()
    return np.ones(a.shape[:2], bool)


@recipe("a2_bell_chamber")
def bell_chamber(a):
    """Critic A 3 and B 4: reflections rebuilt from clusters (no stripes),
    the ruled waterline cut to a few irregular glints by the bell mouths,
    the arch columns one step darker so the bells lead; the back wall as
    stone courses."""
    cols = s.box([(0, 0, 24, 160), (226, 0, 256, 160)])
    s.shift(a, cols, STONE2, -1)
    s.shift(a, cols, TEAL, -1)
    bbox = s.box([(52, 30, 95, 90), (104, 0, 176, 98), (182, 50, 216, 90)])
    from scipy import ndimage as ndi
    bells = ndi.binary_dilation(bbox & s.mask_of(a, TEAL + ["C4", "C5", "C6"]), iterations=1)
    bells = ndi.binary_fill_holes(bells) | s.box([(130, 0, 150, 30)])
    s.flatten(a, bells & bbox, [TEAL, STONE2], sigma=0.8)
    wall = s.box([(24, 0, 226, 97)]) & ~bells & ~s.box([(24, 0, 226, 22)])
    s.courses(a, wall, [STONE2], bw=13, bh=6, seed=201, lift=-0.7, top=True)
    wl = 99
    yy, xx = np.mgrid[0:s.H, 0:s.W]
    line = s.box([(0, 95, 256, 106)]) & s.mask_of(a, ["T5", "T6", "C5", "C6", "C4"]) & ~bells
    a[line, :3] = s.rgb("N1")
    water = s.box([(24, wl - 1, 226, 160)])
    a[water, :3] = s.rgb("N1")
    near = water & (yy < 108 + (2 * np.sin(xx * 0.17)).astype(int))
    a[near, :3] = s.rgb("C1")
    old = s.box([(24, 150, 226, 170)]) & s.mask_of(a, ["T1", "T2", "T3", "T4", "T5", "T6"])
    a[old, :3] = s.rgb("N1")
    return d.bell_reflections(a, [(55, 38, 91, 82, 82), (108, 20, 172, 93, 94), (186, 55, 212, 85, 85)], wl, 157)


@recipe("song_drowned_hymn")
def drowned_hymn(a):
    """Critic A 6: the clone row broken (r3_draw.hymn_choir); singers'
    contours smoothed to cleaner steps; columns as flat stone."""
    drawn = d.hymn_choir(a)
    s.flatten(a, s.box([(0, 50, 233, 140)]) & ~s.box([(116, 50, 146, 140)]), [TEAL, STONE2], sigma=0.7)
    s.flatten(a, s.box([(0, 0, 256, 50)]), [TEAL, STONE2], sigma=1.2)
    return drawn


PROTECT["a2_reliquary"] = ["F5", "F6", "C6", "T5", "N6", "N4"]


@recipe("a2_reliquary")
def reliquary(a):
    """Critic B 3: light on the chest lid and lock, one limb gripping a 2 px
    Pewter chain, bubbles (r3_draw.reliquary); walls as stone courses, the
    statue's robe as long folds."""
    wall = s.box([(0, 0, 96, 110)])
    s.courses(a, wall & ~s.box([(60, 80, 100, 115)]), [STONE2, TEAL], bw=13, bh=6, seed=301, lift=-0.3)
    robe = s.box([(96, 20, 250, 140)]) & ~s.box([(132, 44, 164, 128)])
    s.flatten(a, robe, [STONE2, TEAL], sigma=0.8)
    return d.reliquary(a)


PROTECT["grooms_toast"] = ["F4", "F5", "F6", "C5", "W5", "W4", "W2"]


@recipe("grooms_toast")
def grooms_toast(a):
    """Critic B 6 and A 1: the coat (x 95 to 175, y 70 to 192) as long
    folds, a cold rim and simpler tables (r3_draw.groom), the left
    colonnade as flat stone."""
    s.folds(a, s.box([(92, 86, 166, 192)]), [STONE2, WOOD], sigma=(5.0, 1.0))
    s.flatten(a, s.box([(0, 0, 66, 192)]), [STONE2, TEAL], sigma=1.0)
    return d.groom(a)


def velvet_room(a, props, seed, hold=("N6", "N7")):
    """The Act 3 surface pass: velvet walls as long hanging folds, the rest
    smoothed into cleaner clusters; props (boxes) only smoothed lightly.
    Pixels in the hold colours (Pewter and Bone: ivory tokens, cards, hands,
    paper) are left as they were, since no velvet or gilt ladder holds them."""
    held = s.mask_of(a, list(hold))
    keep = a.copy()
    _velvet_pass(a, props)
    a[held] = keep[held]


def _velvet_pass(a, props):
    pm = s.box(props)
    lights = keep_marks(a, ["F5", "F6", "W6", "W5"])
    wall = s.box([(0, 0, 256, 120)]) & ~pm & ~lights
    s.folds(a, wall, [VEL, COOL_DIM], sigma=(5.0, 0.9))
    s.flatten(a, s.box([(0, 120, 256, 192)]) & ~pm & ~lights, [VEL, COOL_DIM, GILT], sigma=1.0)
    s.flatten(a, pm & ~lights, [VEL, COOL_DIM, GILT], sigma=0.7)


PROTECT["a3_forged_chit"] = ["V2", "V3", "V4", "N1", "N2", "N6", "N7", "C2", "C4", "C5", "C6", "F5", "W6", "W4"]


@recipe("a3_forged_chit")
def forged_chit(a):
    """Critic A 7 and B 5: rebuilt from a fresh source (r3/base, made by
    build_events.py from prompts/r3/full_a3_forged_chit.txt): no chandelier,
    the desk lamp is the one light, the ghost's head rests on his folded arm
    and his hand holds a Bone quill in the inkwell beside a stack of blank
    passes. Here: the wall's velvet as folds, the figure and desk smoothed,
    a Frost rim on the ghost's crown and shoulder against the dark wall."""
    ghost = s.mask_of(a, ["C1", "C2", "C3", "C4", "C5", "C6"]) & s.box([(60, 40, 240, 112)])
    held = a.copy()
    velvet_room(a, [(96, 30, 244, 116), (10, 50, 64, 132), (0, 108, 256, 192)], 501)
    a[ghost] = held[ghost]
    top = s.inner_edge(ghost, "top") & ghost & s.mask_of(a, ["C4", "C5"])
    a[top, :3] = s.rgb("C6")
    return ghost


@recipe("a3_smiths_mark")
def a3_smiths_mark(a):
    """Critic A 5: the Coalhand mark legible (hammer glyphs on the three
    nearest links), the gold door at the right taken down to Oak and Tan
    with Gold only on its edges, the 6 Ember red F3 pixels at x 69 to 71,
    y 79 to 80 to Flame F4."""
    s.remap(a, [("F3", "F4")])
    door = s.box([(192, 0, 256, 192)])
    s.remap(a, [("F6", "F5"), ("W6", "W4"), ("F5", "W4"), ("W5", "W3"), ("V5", "V4"), ("V6", "V4")], door)
    dm = door & s.mask_of(a, ["W3", "W4"])
    a[s.inner_edge(dm, "left") & dm, :3] = s.rgb("F5")
    velvet_room(a, [(0, 30, 256, 150)], 511)
    return d.coalhand_marks(a, [(63, 96), (133, 111), (202, 86)])


@recipe("a3_faceless_dealer")
def faceless_dealer(a):
    """Critic A 7: the chandelier's Spark F6 pixels to Gold F5 so the folded
    Bone hands and the three cards are the brightest things; velvet as
    folds."""
    s.remap(a, [("F6", "F5")], s.box([(60, 0, 196, 40)]))
    velvet_room(a, [(70, 30, 190, 160)], 521)
    return keep_marks(a, ["N7"]) & s.box([(90, 90, 170, 160)])


@recipe("a3_ysolde_token")
def ysolde_token(a):
    """Critic A 7: the chandelier taken out of its velvet halo (only its own
    gilt and flame pixels, so the alcove and the two statues either side
    keep their shapes); coins and chips smoothed into cleaner clusters."""
    d.clear_chandelier(a, (100, 0, 158, 34), chain=(125, 26, 133, 44))
    velvet_room(a, [(0, 80, 256, 192), (74, 6, 104, 80), (152, 6, 182, 80), (98, 0, 160, 46)], 531)
    return None


# Act 3 gilt tops out at Straw (bible 4.4: Spark belongs to the d20), so a
# Straw merge must not land on Spark.
PROTECT["deed_room"] = DEFAULT_PROTECT + ["W6", "N7"]


@recipe("deed_room")
def deed_room(a):
    """Critic A (nice to have): the 6 Ember red F3 pixels on row y 34 to
    Flame F4; velvet as folds, the case smoothed."""
    s.remap(a, [("F3", "F4")])
    velvet_room(a, [(50, 60, 210, 170), (80, 0, 180, 40)], 541)
    return None


@recipe("dealers_table")
def dealers_table(a):
    """Critic A 1 (all plates): velvet as folds, the table smoothed."""
    velvet_room(a, [(60, 120, 200, 192), (80, 20, 180, 120)], 551)
    return None


@recipe("a2_drain_voice")
def drain_voice(a):
    """Critic A 1 (all plates): the cistern wall as big stone courses; the
    grate, hand, coins and falling water untouched; wet floor smoothed."""
    keep = s.box([(136, 12, 226, 120), (96, 56, 130, 160), (158, 96, 196, 160)]) | keep_marks(a, ["F5", "F6", "W4", "W5"])
    wall = s.box([(40, 0, 256, 126)]) & ~keep
    s.courses(a, wall, [STONE2, TEAL], bw=17, bh=8, seed=401, lift=-0.1)
    s.flatten(a, s.box([(0, 120, 256, 192)]) & ~keep, [STONE2, TEAL], sigma=1.0)
    return keep_marks(a, ["F5", "F6"])


@recipe("a2_audition")
def audition(a):
    """Critic A 1 (all plates): columns and water smoothed into cleaner
    clusters; the singers only lightly."""
    s.folds(a, s.box([(0, 0, 256, 60)]), [STONE2, TEAL], sigma=(4.0, 0.9))
    s.flatten(a, s.box([(0, 60, 256, 192)]), [STONE2, TEAL], sigma=0.8)
    return None


PROTECT["a2_ledger"] = ["T5", "T6", "W4", "W5", "F5", "N6", "N7", "C4", "C5"]


@recipe("a2_ledger")
def ledger(a):
    """Critic A 1 (all plates): the drowned pillars as stone courses, water
    smoothed; the ledger untouched."""
    book = s.box([(96, 60, 256, 124), (40, 136, 100, 172)])
    s.courses(a, s.box([(0, 0, 100, 110)]) & ~book, [STONE2, TEAL], bw=13, bh=6, seed=411, lift=-0.2)
    s.flatten(a, ~book & ~s.box([(0, 0, 100, 110)]), [STONE2, TEAL, WOOD], sigma=1.0)
    return book


# Plates rebuilt from a new source in round 3 read their base from r3/base
# (build_events.py output) instead of the round 2 plate in r3/before.
BASE = os.path.join(HERE, "r3", "base")
REBUILT = ["a3_forged_chit"]


def build(eid, out=OUT):
    src = BASE if eid in REBUILT else SRC
    a = np.array(Image.open(os.path.join(src, eid + ".png")).convert("RGBA"))
    protect = RECIPES[eid](a)
    if protect is None:
        protect = np.zeros(a.shape[:2], bool)
    swept = s.sweep(a, min_size=2, protect=protect)
    merged = s.budget(a, 16, protect=PROTECT.get(eid, DEFAULT_PROTECT), prefer=PREFER.get(eid))
    swept += s.sweep(a, min_size=2, protect=protect)
    # The palette test (tests/unit/events/event_plate_palette_test.gd) wants
    # no orphan and no 2 x 2 checker anywhere, hand-drawn marks included:
    # checkers become L joins, lone pixels take their commonest neighbour.
    fixed = 0
    for _ in range(4):
        n = pp.dechecker(a, protect) + pp.deorphan(a)
        fixed += n
        if n == 0:
            break
    a[..., 3] = 255
    Image.fromarray(a, "RGBA").save(os.path.join(out, plate_names.file_name(eid)))
    left = (int(pp.checker_mask(a).sum()), int(pp.orphan_mask(a).sum()))
    return {"colours": len(s.colours(a)), "swept": swept, "merged": merged, "fixed": fixed, "left": left}


if __name__ == "__main__":
    args = sys.argv[1:]
    out = OUT
    if args[:1] == ["--out"]:
        out = args[1]
        os.makedirs(out, exist_ok=True)
        args = args[2:]
    for eid in args or list(RECIPES):
        print(eid, build(eid, out))
