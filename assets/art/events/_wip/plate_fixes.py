#!/usr/bin/env python3
"""Round 2 hand fixes for single event plates, drawn on the 256 x 192 pixel
grid after quantising (build_events.py calls FIXES[event_id](a, lights)).

Each fix works in palette colours only and returns a mask of the pixels it
drew, which the checker flatten and the orphan sweep then leave alone. The
critic note each one answers is in its docstring
(production/qa/evidence/art/critic-events-wave1-r1-A.md and -B.md).
"""
import numpy as np

import plate_passes as pp

H = pp.H
W = pp.W

# Plates whose act pass differs from their preset's (brides_ring is an Act 1
# plate on the Hearthlight ramp, so no Cellar Mould: one accent ramp only).
ACT_PASS_OVERRIDE = {"brides_ring": None}

# Act 1 pass exclusions (plate-pixel boxes): the subject gets no mould drips,
# and a subject made of wood keeps its oak shadows.
MOULD_EXCLUDE = {
    "a1_strongbox": [(60, 65, 195, 165)],
    "a1_rat_dice": [(45, 35, 220, 192)],
    "a1_leaking_cask": [(60, 10, 245, 140)],
    "a1_ratcatcher": [(100, 0, 150, 140)],
    "a1_candle_shrine": [(50, 40, 210, 192)],
    "brewer_barrels": [(30, 10, 235, 192)],
    "rat_court_audience": [(30, 40, 230, 192)],
    "collectors_notice": [(100, 20, 190, 192)],
    "edrics_cellar": [(60, 30, 215, 165)],
}
COOL_EXCLUDE = {
    "brewer_barrels": [(30, 10, 235, 160)],
    "edrics_cellar": [(60, 30, 215, 165)],
}

# Any-act plates: props that keep their colour outside the candle pool.
NEUTRAL_KEEP = {
    "quiet_corner": [(62, 82, 148, 136)],
    "any_lost_verse": [(30, 60, 150, 130)],
}

# Plates whose drawn lines may lose a stray end pixel to the orphan sweep
# (ruling, ripple rows, chain ends, bottle ends): the sweep runs over the
# drawn pixels too, so no single-pixel orphan is left (bible 8.2).
SWEEP_DRAWN = {"a2_ledger", "a2_bell_chamber", "a2_reliquary", "edrics_cellar"}

FIXES = {}


def _mask(rows_or_none=None):
    return np.zeros((H, W), bool)


def _drawn(a, x0, y0, rows, colours):
    """Draw a sprite and return the mask of the pixels it set."""
    m = np.zeros((H, W), bool)
    pp.draw(a, x0, y0, rows, colours)
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch not in ". " and 0 <= x0 + i < W and 0 <= y0 + j < H:
                m[y0 + j, x0 + i] = True
    return m


def mode_box(a, box, size=3, passes=1):
    """Mode filter inside a box: each pixel takes the commonest colour of its
    size x size neighbourhood (ties keep the pixel), to calm painted noise."""
    x0, y0, x1, y1 = box
    r = size // 2
    for _ in range(passes):
        k = pp.key(a)
        out = k.copy()
        for y in range(max(y0, r), min(y1, H - r)):
            for x in range(max(x0, r), min(x1, W - r)):
                win = k[y - r:y + r + 1, x - r:x + r + 1].ravel()
                vals, counts = np.unique(win, return_counts=True)
                best = counts.max()
                if counts[vals == k[y, x]][0] < best:
                    out[y, x] = vals[counts == best].min()
        a[..., 0] = (out >> 16) & 255
        a[..., 1] = (out >> 8) & 255
        a[..., 2] = out & 255


def step_down(a, box, ramps, steps=1, mask=None):
    """Every pixel of the given ramps inside box moves steps darker."""
    x0, y0, x1, y1 = box
    n = 0
    for y in range(y0, y1):
        for x in range(x0, x1):
            if mask is not None and not mask[y, x]:
                continue
            rk = pp.LOOKUP.get(tuple(int(v) for v in a[y, x, :3]))
            if rk and rk[0] in ramps and rk[1] > 1:
                a[y, x, :3] = pp.step(rk[0], max(1, rk[1] - steps))
                n += 1
    return n


# a1_ratcatcher (critics: the man read as a fourth ham, his face was mush and
# the lantern outshone him). The regenerated source fixes the pose and props;
# the coat is Steel (act1_coat_mats); here the upside-down face is drawn with
# wide eyes, raised brows and a grimace, lit from the lantern side.
FACE_RATCATCHER = [
    ".....oooooo.....",
    "...ooLLLlllloo..",
    "..oLLlllllllko..",
    ".oLLloooooollko.",
    ".oLloollllooolko",
    ".oLllllllllllko.",
    ".oLlllllklllllko",
    ".olllllkklllllko",
    ".oleeeelleeeelko",
    ".oleppelleppelko",
    ".oleeeelleeeelko",
    ".olllllllllllkko",
    ".oloooolloooolko",
    "..olllllllllkko.",
    ".hhhllllllllhhh.",
    "hhjhhhjhhhhjhhhh",
    "hhjhhhjhhhhjhhhh",
    ".hh.hhh.hhhh.hh.",
]
FACE_COLOURS = {"o": "3A1F1A", "L": "F2CF8C", "l": "D9A066", "k": "B07444", "e": "CBBFB8",
                "p": "0E0A12", "h": "5C3324", "j": "85502F"}


RATCATCHER_LANTERN = (60, 10, 100, 60)


def fix_ratcatcher(a, lights):
    # critic A: the lantern was the brightest form; its pool drops one step
    # (the flame keeps its Gold), so the man's lit face and ropes lead
    pp.remap(a, [("F2CF8C", "D9A066"), ("D9A066", "B07444")], box=RATCATCHER_LANTERN)
    return _drawn(a, 119, 106, FACE_RATCATCHER, FACE_COLOURS)


FIXES["a1_ratcatcher"] = fix_ratcatcher


# smiths_mark (critics: the marks read as windows on a lighthouse). The
# regenerated pillar still had tall dark slots, so they are filled back with
# the stone either side of them, and one band of chisel cuts is incised in
# Brenna's rhythm (two beats and a rest): pairs of 2 x 6 px notches, a gap the
# width of one pair, each with an Ink top, a Deep interior and a lit Ice lower
# lip. The waterline repeats the band as broken reflections.
SM_BAND_Y = 74          # first interior row of the cuts
SM_CUT = (2, 6)         # notch width, height
SM_PAIRS = [100, 112, 124, 136, 148, 160]
SM_REFLECT_Y = 167


def _slots(a, box):
    from scipy import ndimage
    x0, y0, x1, y1 = box
    lab, n = ndimage.label(pp.luma(a[y0:y1, x0:x1, :3]) < 32)
    m = np.zeros((H, W), bool)
    for i in range(1, n + 1):
        ys, xs = np.nonzero(lab == i)
        hgt = ys.max() - ys.min() + 1
        wid = xs.max() - xs.min() + 1
        if 6 <= hgt <= 22 and wid <= 5:
            m[ys + y0, xs + x0] = True
    return m


def _fill_rows(a, m):
    """Fill each masked run in a row from the unmasked pixels either side."""
    for y in range(H):
        x = 0
        while x < W:
            if not m[y, x]:
                x += 1
                continue
            s = x
            while x < W and m[y, x]:
                x += 1
            left = a[y, s - 1, :3].copy() if s > 0 else a[y, x, :3].copy()
            right = a[y, x, :3].copy() if x < W else left
            mid = (s + x) // 2
            a[y, s:mid, :3] = left
            a[y, mid:x, :3] = right


SM_SLOT_ROWS = (66, 87)    # the slotted band, refilled from the plain
SM_STONE_FROM = 89         # stone rows below it (same x, same light)
SM_PILLAR_X = (52, 187)


def fix_smiths_mark(a, lights):
    from scipy import ndimage
    r0, r1 = SM_SLOT_ROWS
    x0, x1 = SM_PILLAR_X
    a[r0:r1, x0:x1, :3] = a[SM_STONE_FROM:SM_STONE_FROM + r1 - r0, x0:x1, :3]
    slots = _slots(a, (50, 155, 192, 182))
    slots = ndimage.binary_dilation(slots, np.ones((3, 5), bool))
    # the left slots' reflections: near-black stripes in the dark water
    ghost = np.zeros((H, W), bool)
    ghost[158:172, 60:80] = pp.luma(a[158:172, 60:80, :3]) < 16
    _fill_rows(a, slots | ghost)
    keep = np.zeros((H, W), bool)
    w, h = SM_CUT
    for px in SM_PAIRS:
        for cx in (px, px + 2 * w):
            # each cut leans one pixel right halfway down: a chisel stroke,
            # not a window slot
            for j in range(-1, h + 1):
                dx = 0 if j < h // 2 else 1
                for x in range(cx + dx, cx + dx + w):
                    y = SM_BAND_Y + j
                    if j == -1:
                        a[y, x, :3] = pp.step("N", 1)
                    elif j == h:
                        a[y, x, :3] = pp.step("C", 6)
                    else:
                        a[y, x, :3] = pp.step("C", 1)
                    keep[y, x] = True
            # broken reflection: two short dashes, the lower one rippled
            for x in range(cx, cx + w):
                for y, dx in ((SM_REFLECT_Y, 0), (SM_REFLECT_Y + 1, 0),
                              (SM_REFLECT_Y + 3, 1), (SM_REFLECT_Y + 4, 1)):
                    a[y, x + dx, :3] = pp.step("C", 1)
                    keep[y, x + dx] = True
    return keep


FIXES["smiths_mark"] = fix_smiths_mark


# a2_bell_chamber (critics: no striker; the reflections read as buckets). The
# edited source makes the reflections broken strips; they drop one value step
# here, and the striker the text names is drawn on the ledge: an iron-headed
# mallet, its grip worn bright.
MALLET = [
    "............ooooo",
    "............oHHHo",
    "ooooooooooooHhhho",
    "oggDDDDDDDDDhhhho",
    "oggddddddddohhhho",
    "ooooooooooooohhho",
    "............ohhho",
    "............ooooo",
]
MALLET_COLOURS = {"o": "0E0A12", "H": "988C94", "h": "6A5E6E", "D": "988C94", "d": "6A5E6E", "g": "CBBFB8"}


BELL_REFLECTIONS = [(52, 104, 90, 152), (108, 98, 168, 160), (183, 106, 208, 156)]
BELL_WATERLINE = (99, 12, 236)      # row, first x, last x
BELL_RIPPLES = [(4, 3), (2, 5), (6, 4), (3, 2), (5, 6), (2, 3), (4, 5)]
BELL_RIPPLE_DY = [0, 2, 1, 3, 0, 2, 4, 1]


def fix_bell_chamber(a, lights):
    step_down(a, (40, 92, 232, 152), ("T", "C"), 1)
    keep = np.zeros((H, W), bool)
    # reflections: every other row breaks to Deep, so each reads as water
    for x0, y0, x1, y1 in BELL_REFLECTIONS:
        for y in range(y0 + 1, y1, 2):
            for x in range(x0, x1):
                rk = pp.LOOKUP.get(tuple(int(v) for v in a[y, x, :3]))
                if rk and rk[0] in ("T", "C") and rk[1] >= 2:
                    a[y, x, :3] = pp.step("C", 1)
                    keep[y, x] = True
    # the water line: broken 1 px Ice and Teal ripple dashes on dark water,
    # each dash a pixel up or down from the last so it reads as a surface
    row0, x, x_end = BELL_WATERLINE
    i = 0
    while x < x_end:
        run, gap = BELL_RIPPLES[i % len(BELL_RIPPLES)]
        row = row0 + BELL_RIPPLE_DY[i % len(BELL_RIPPLE_DY)]
        colour = pp.step("C", 5) if i % 3 == 0 else pp.step("T", 5)
        for xx in range(x, min(x + run, x_end)):
            if pp.luma(a[row, xx, :3]) < 48:
                a[row, xx, :3] = colour
                keep[row, xx] = True
        x += run + gap * 2
        i += 1
    return keep | _drawn(a, 22, 150, MALLET, MALLET_COLOURS)


FIXES["a2_bell_chamber"] = fix_bell_chamber


# a3_smiths_mark (critics: no Coalhand stamp, the chain read as gilded). The
# edited source makes the links iron; the maker's mark (a hammer lying over
# an anvil) is incised in Ink with a lit Ash lower lip on three links that face
# the viewer.
STAMP = [
    ".ooo.....",
    ".oooooooo",
    ".ooo.....",
    ".........",
    "ooooooooo",
    "..oooooo.",
    "...ooo...",
    "..ooooo..",
]


def _stamp(a, x0, y0):
    m = np.zeros((H, W), bool)
    for j, row in enumerate(STAMP):
        for i, ch in enumerate(row):
            if ch == "o":
                a[y0 + j, x0 + i, :3] = pp.step("N", 1)
                m[y0 + j, x0 + i] = True
    # one lit lip under the lowest cut of each column, so the glyph keeps
    # its shape instead of breaking into stripes
    for i in range(len(STAMP[0])):
        rows = [j for j, row in enumerate(STAMP) if row[i] == "o"]
        if rows:
            a[y0 + rows[-1] + 1, x0 + i, :3] = pp.step("N", 5)
            m[y0 + rows[-1] + 1, x0 + i] = True
    return m


# The edited source paints its own faint marks on these links; they are
# filled back with the link's iron (the box's commonest Ash step) first.
A3_STAMP_BOXES = [(47, 91, 58, 109), (150, 126, 164, 141), (210, 95, 223, 111)]


def fix_a3_smiths_mark(a, lights):
    keep = np.zeros((H, W), bool)
    for x0, y0, x1, y1 in A3_STAMP_BOXES:
        steps = {}
        for y in range(y0, y1):
            for x in range(x0, x1):
                rk = pp.LOOKUP.get(tuple(int(v) for v in a[y, x, :3]))
                if rk and rk[0] == "N":
                    steps[rk[1]] = steps.get(rk[1], 0) + 1
        iron = max(steps, key=steps.get)
        m = np.zeros((H, W), bool)
        for y in range(y0, y1):
            for x in range(x0, x1):
                rk = pp.LOOKUP.get(tuple(int(v) for v in a[y, x, :3]))
                if rk and rk[0] == "N" and rk[1] != iron:
                    m[y, x] = True
        _fill_rows(a, m)
        sx = (x0 + x1) // 2 - len(STAMP[0]) // 2
        sy = (y0 + y1) // 2 - len(STAMP) // 2
        keep |= _stamp(a, sx, sy)
    return keep


FIXES["a3_smiths_mark"] = fix_a3_smiths_mark


# a2_ledger (critics: blank blotchy pages, no ruled lines, no gilt). The
# edited source gives clean pages and a gilt edge; the ruling is drawn here
# along each page's slant: Ash rules 4 px apart, an Ash column rule, a few
# Soot entries and sums, and a Pewter shade into the gutter. A Bone quill
# floats by the step, where the old white blob was.
QUILL = [
    "......................VV..",
    "..................VVVVVv..",
    "..............VVVVVVVvv...",
    "..........VVVVVVVVvvv.....",
    "......VVVVVVVVvvvv........",
    "...sVVVVVvvvv.............",
    ".ss.vvvv..................",
]
QUILL_COLOURS = {"V": "CBBFB8", "v": "6A5E6E", "s": "988C94"}


def _ledger_ink(k, dx, v, slope):
    """True where line k of a page carries ink: about two lines in three
    hold an entry of a few words, about half hold a sum in the right column."""
    h = (k * 37 + int(slope * 100) * 11) % 13
    if h % 3 != 0 and 0.08 < v < 0.2 + (h % 5) * 0.08:
        return (dx + k * 3) % 7 != 6
    return h % 2 == 0 and 0.74 < v < 0.84


def fix_ledger(a, lights):
    keep = np.zeros((H, W), bool)
    page = pp.is_colour(a, "N", (7,)) | pp.is_colour(a, "N", (6,))
    box = pp.box_mask([(98, 62, 256, 132)])
    page &= box
    # spine: from (190, 72) down to (163, 110); left page is left of it
    yy, xx = np.mgrid[0:H, 0:W]
    side = (xx - 190) * (110 - 72) - (yy - 72) * (163 - 190)
    left = page & (side < 0)
    right = page & (side >= 0)
    a[page, :3] = pp.step("N", 7)
    for pm, slope in ((left, 0.13), (right, 0.24)):
        u = yy - slope * (xx - 100)
        # gutter shade: the 3 px of page nearest the spine
        dist = np.abs(side) / np.hypot(110 - 72, 163 - 190)
        a[pm & (dist < 3), :3] = pp.step("N", 6)
        ys, xs = np.nonzero(pm)
        rows = {}
        for y, x in zip(ys, xs):
            rows.setdefault(y, []).append(x)
        for y, x in zip(ys, xs):
            lo, hi = min(rows[y]), max(rows[y])
            if hi - lo < 8 or dist[y, x] < 3:
                continue
            v = (x - lo) / max(1, hi - lo)
            k = int(np.floor(u[y, x]))
            on_rule = k % 4 == 0
            if on_rule and 0.04 < v < 0.96:
                a[y, x, :3] = pp.step("N", 5)
                keep[y, x] = True
            elif k % 4 == 2 and _ledger_ink(k, x - lo, v, slope):
                a[y, x, :3] = pp.step("N", 2)
                keep[y, x] = True
            if abs(v - 0.68) < 0.5 / max(1, hi - lo) * 1.2:
                a[y, x, :3] = pp.step("N", 5)
                keep[y, x] = True
    keep |= _drawn(a, 44, 144, QUILL, QUILL_COLOURS)
    return keep


FIXES["a2_ledger"] = fix_ledger


# a1_leaking_cask (critic B: the leak was pale, the text says "something
# dark"). The stream and its pool go to Char and Dark oak with one Straw glint.
def fix_leaking_cask(a, lights):
    remap(a, [("F2CF8C", "3A1F1A"), ("D9A066", "3A1F1A"), ("B07444", "5C3324")], box=(104, 138, 118, 166))
    remap(a, [("F2CF8C", "5C3324"), ("D9A066", "3A1F1A"), ("B07444", "5C3324")], box=(100, 164, 128, 178))
    keep = np.zeros((H, W), bool)
    a[141:143, 109, :3] = pp.rgb("F2CF8C")
    keep[141:143, 109] = True
    return keep


FIXES["a1_leaking_cask"] = fix_leaking_cask


def remap(a, pairs, box):
    return pp.remap(a, pairs, box=box)


# a1_rat_dice (critic B: a bright wall patch top left, about x 27 to 73 and
# y 0 to 60, stole focus from the pot). It drops two steps, so the candle and
# the pot are brightest; the candle's own warm pool (inside its glow radius)
# keeps its tones, so no dark box rings the flame.
RAT_DICE_WALL = (18, 0, 76, 62)


def fix_rat_dice(a, lights):
    pp.remap(a, [("B07444", "5C3324"), ("D9A066", "85502F"), ("F2CF8C", "85502F")],
             box=RAT_DICE_WALL, mask=pp.light_distance(lights) > 1.0)
    return np.zeros((H, W), bool)


FIXES["a1_rat_dice"] = fix_rat_dice


# a3_ysolde_token (critics: the sigil was a brown smudge). The token face is
# cleared to Bone and Ysolde's mark drawn in her two Velvet colours: a tall
# hood with nothing inside it.
HOOD = [
    ".......v.......",
    "......vVv......",
    "......vVv......",
    ".....vVVVv.....",
    ".....vVVVv.....",
    "....vVVVVVv....",
    "....vVVVVVv....",
    "...vVVv.vVVv...",
    "...vVv...vVv...",
    "..vVVv...vVVv..",
    "..vVv.....vVv..",
    "..vVv.....vVv..",
    ".vVVv.....vVVv.",
    ".vVVVv...vVVVv.",
    ".vVVVVvvvVVVVv.",
    "vVVVVVVVVVVVVVv",
    "vVVVVVVVVVVVVVv",
    "vVVVVVVVVVVVVVv",
    ".vVVVVVVVVVVVv.",
    "..vvvvvvvvvvv..",
]


def fix_ysolde_token(a, lights):
    inner = pp.box_mask([(117, 110, 146, 145)])
    face = inner & ~pp.is_colour(a, "V", (1, 2, 3, 4, 5, 6))
    a[face, :3] = pp.step("N", 7)
    keep = face.copy()
    keep |= _drawn(a, 124, 117, HOOD, {"v": "631C55", "V": "8E2C6E"})
    return keep


FIXES["a3_ysolde_token"] = fix_ysolde_token


# a2_reliquary (critic B: the text names a chain and bubbles; neither showed).
# An iron chain runs from the statue's wrist to the chest lid, and four Ice
# bubble rings rise from the lid.
RING = [".c.", "c.c", ".c."]


def fix_reliquary(a, lights):
    keep = np.zeros((H, W), bool)
    p0, p1 = np.array([146.0, 122.0]), np.array([104.0, 121.0])
    n = int(np.hypot(*(p1 - p0))) + 1
    for i in range(n):
        t = i / max(1, n - 1)
        x, y = p0 + (p1 - p0) * t
        y += 6.0 * 4 * t * (1 - t)
        x, y = int(round(x)), int(round(y))
        lit = (i // 3) % 2 == 0
        a[y, x, :3] = pp.step("N", 6 if lit else 5)
        a[y + 1, x, :3] = pp.step("N", 5 if lit else 4)
        keep[y:y + 2, x] = True
    for (bx, by) in ((84, 110), (80, 102), (86, 94), (82, 86)):
        keep |= _drawn(a, bx, by, RING, {"c": "C2E3DC"})
    return keep


FIXES["a2_reliquary"] = fix_reliquary


# a3_forged_chit (critics: the ghost read as a marble bust). The clerk turns
# spectral: his Bone and Pewter become Ice and Frost, with a Frost rim.
def fix_forged_chit(a, lights):
    box = pp.box_mask([(86, 44, 154, 99)])
    remap(a, [("CBBFB8", "C2E3DC"), ("988C94", "7FB3B8"), ("6A5E6E", "4C7F94")], box=(86, 44, 154, 99))
    return np.zeros((H, W), bool) & box


# Round 3 rebuilt the plate from a new source whose ghost has its own Steel
# material (build_events.GHOST), so this round 2 remap is no longer applied.


# grooms_toast (critic B: the right half was dripping smears). The banquet
# tables behind him are calmed with a mode filter so they read as shapes.
def fix_grooms_toast(a, lights):
    mode_box(a, (150, 40, 256, 160), 3, 2)
    return np.zeros((H, W), bool)


FIXES["grooms_toast"] = fix_grooms_toast


# edrics_cellar (critic B: the racks read as a cage, not a wine bay). Each
# round dark cell end behind the gate becomes a bottle end: Moss glass with
# one 2 px Pewter glint at its upper left. The lintel keeps its round scorched
# brand (no letters: Appendix A rules out text in an asset).
EDRIC_RACKS = (72, 42, 212, 158)


def fix_edrics_cellar(a, lights):
    from scipy import ndimage
    x0, y0, x1, y1 = EDRIC_RACKS
    dark = pp.is_colour(a, "N", (1,))[y0:y1, x0:x1]
    lab, n = ndimage.label(dark)
    keep = np.zeros((H, W), bool)
    for i in range(1, n + 1):
        ys, xs = np.nonzero(lab == i)
        w = xs.max() - xs.min() + 1
        h = ys.max() - ys.min() + 1
        if not (6 <= len(ys) <= 45 and 3 <= w <= 9 and 3 <= h <= 9):
            continue
        if len(ys) < 0.5 * w * h or not 0.6 <= w / h <= 1.6:
            continue
        ys, xs = ys + y0, xs + x0
        a[ys, xs, :3] = pp.step("L", 1)
        keep[ys, xs] = True
        top = ys.min() + (1 if h > 3 else 0)
        row = xs[ys == top]
        gx = row.min() + (1 if len(row) > 2 else 0)
        a[top, gx:gx + 2, :3] = pp.step("N", 6)
    return keep


FIXES["edrics_cellar"] = fix_edrics_cellar
