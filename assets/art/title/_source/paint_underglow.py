# paint_underglow.py: technical-artist, Last Orders (2026-12-07, fourth pass).
# Paints the large-scale half of the title screen's cellar threat on the art's own
# 640 x 360 grid and writes it to src/ui/title/title_underglow_art.gd, where
# TitleUnderglowLayer bakes it into a few small textures:
#   GRILLE_A/B/C  three low cellar windows, each its own shape (an arch with a bowed
#                 bar, a slab lintel with a snapped bar, a small one with its bars
#                 broken out): dark inside, with the light leaking up from below;
#                 GRILLE_x_BARS is the ironwork alone, drawn over whatever is behind;
#   SPILL_0..3    the few pixels where that light lands on stone and moss under each
#                 grille and under the bulkhead (the pool itself is a run-time light);
#   STREAK_0..3   the same light mirrored in the wet road, one streak per source, in
#                 the style of the painting's own window reflections;
#   SHADOW        what a lightning flash shows: the ground-floor plaster lit from the
#                 foot in three stepped bands (Mould 5, then 4, then 3 in the plaster's
#                 shade only) and, cut out of that light, the shadows of three hooked
#                 fingers thrown up the wall from the grilles (Soot, with an Umbra
#                 penumbra on plaster; never over a lit window, which cannot carry one);
#   PANE_*        the two downstairs windows and their reflections gone green;
#   TENDRILS, RIPPLES, EYE_SPOTS  pixel lists for the run-time pieces.
# Everything is read off assets/art/backgrounds/title/far.png (never written). Master
# palette plus the Cellar Mould ramp (art bible 4.1, 4.2); hard pixels only: no dither
# mesh, no light painted where no source could throw it (art bible 4.6 rules 4, 5).
#   python3 assets/art/title/_source/paint_underglow.py                writes the .gd
#   python3 assets/art/title/_source/paint_underglow.py out_prefix     also writes previews
#     out_prefix-calm.png, -build.png, -big.png (needs Pillow, as does the bake)
import sys, os, math
from PIL import Image
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..'))
ART = Image.open(os.path.join(ROOT, 'assets/art/backgrounds/title/far.png')).convert('RGB')
PX = ART.load()

def hexc(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))

PAL = {
    'q': '#1B1A10', 'm': '#36341C', 'M': '#5C5A2A', 'n': '#8A8638', '4': '#B8B254', '5': '#DCD98E',   # Cellar Mould 1 to 6
    'K': '#0E0A12', 'S': '#1C1622', 'U': '#2E2536', 'D': '#463B4F', 'A': '#6A5E6E',
}
NAMES = {'q': 'Cellar Mould 1', 'm': 'Cellar Mould 2', 'M': 'Cellar Mould 3', 'n': 'Cellar Mould 4', '4': 'Cellar Mould 5',
         '5': 'Cellar Mould 6', 'K': 'Ink', 'S': 'Soot', 'U': 'Umbra', 'D': 'Dusk', 'A': 'Ash'}
# Glow characters: the palette character each takes at underglow level 0 to 5 (1 and 2
# the calm breath, 3 and 4 the swell before a beat, 5 the beat).
# g h i j: inside a grille, from the dark top down to the lit foot. l: its sill's lip.
# e: the stone jambs beside the lit foot.
# a b c: light landed on stone and moss (a lights first).
# p r s t u v: the streak in the road, from the wall outwards.
GLOW = {
    'g': 'KKKqqm', 'h': 'KMMnn4', 'i': 'Kn4444', 'j': 'K45555', 'l': 'Sn4455', 'e': 'UMnn44',
    'a': '.n4455', 'b': '.Mn445', 'c': '..Mn44',
    'p': '.n4455', 'r': '.nn445', 's': '.Mnn45', 't': '.MMnn4', 'u': '..MMn4', 'v': '...MMn',
}
MAX_LEVEL = 5
INK, SOOT, UMBRA, DUSK, ASH, PEWTER = map(hexc, ('#0E0A12', '#1C1622', '#2E2536', '#463B4F', '#6A5E6E', '#988C94'))
DEEP, SLATE, STEEL, DAMP = map(hexc, ('#142033', '#1F3550', '#2F5470', '#4C7F94'))
MOSSD, MOSS = hexc('#25381F'), hexc('#4F6B2E')
CHAR, H1, DOAK = hexc('#3A1F1A'), hexc('#2A140F'), hexc('#5C3324')
WARM = set(map(hexc, ('#5E2A12', '#A84A18', '#E07B23', '#F7A13B', '#FFB54D', '#FFE27A', '#E0602F', '#F2CF8C',
                      '#D9A066', '#B07444', '#85502F', '#FFE8B0')))
WATER = {DEEP, SLATE, STEEL, DAMP}
GROUND = {MOSSD, MOSS, CHAR, DOAK}
STONE = {SOOT, UMBRA, DUSK, ASH, SLATE, STEEL, DEEP, INK}

def grid(w, h, c='.'): return [[c] * w for _ in range(h)]
def rows(g): return [''.join(r) for r in g]

# == the grilles ==
# Each grille: top left on the art, size, lintel, where its light sits (interior px
# from the left) and its bars as (interior x, kind).
# 'eyes': the interior x of the bar a pair of eyes looks out either side of (C: the
# middle of the gap its broken bars leave).
GRILLES = [
    {'name': 'A', 'at': (103, 262), 'w': 30, 'h': 20, 'lintel': 'arch', 'light': 8, 'eyes': 17,
     'bars': [(5, 'whole'), (11, 'bowed'), (17, 'whole')]},
    {'name': 'B', 'at': (318, 265), 'w': 26, 'h': 19, 'lintel': 'slab', 'light': 12, 'eyes': 5,
     'bars': [(5, 'whole'), (10, 'snapped'), (15, 'whole')]},
    {'name': 'C', 'at': (370, 268), 'w': 24, 'h': 17, 'lintel': 'slab', 'light': 6, 'eyes': 8,
     'bars': [(2, 'whole'), (8, 'gone'), (14, 'whole')]},
]
# The bulkhead's sill (TitleCellarLayer.HATCH_AT plus its frame): the fourth source.
HATCH_SOURCE = (422, 299)
# Where eyes open in the gap of the bulkhead door's broken planks
# (TitleCellarLayer.LEAF_LEFT_AT + (2, 3); the gap is painted by paint_cellar_threat.py).
DOOR_EYES = (410, 268)

def inner(gr):
    """The dark opening of a grille: x0, y0, w, h on the art."""
    return (gr['at'][0] + 3, gr['at'][1] + 4, gr['w'] - 6, gr['h'] - 6)

def grille(gr):
    """One cellar window: its stone surround and its dark inside, the light coming up
    from below (never a flat fill). Returns (back, bars)."""
    w, h = gr['w'], gr['h']
    g = grid(w, h)
    bars = grid(w, h)
    def row(y, x0, x1, c):
        for x in range(x0, x1): g[y][x] = c
    if gr['lintel'] == 'arch':
        row(0, 5, w - 5, 'K')
        row(1, 2, w - 2, 'K'); row(1, 5, w - 5, 'D')
        row(2, 0, w, 'K'); row(2, 1, w - 1, 'U'); row(2, 3, w - 3, 'D')
        for x in range(6, w - 6): g[1][x] = 'A'   # the lit top lip of the arch
        for x in (8, 14, 15, 21): g[2][x] = 'U'   # the joints between the arch stones
        for x in (8, 14, 21): g[1][x] = 'D'
    else:
        row(0, 0, w, 'K')
        row(1, 0, w, 'K'); row(1, 1, w - 1, 'D')
        row(2, 0, w, 'K'); row(2, 1, w - 1, 'U')
        for x in range(1, w - 1):
            if x % 7 != 3: g[1][x] = 'A'          # the lit top lip of the slab
        g[1][w // 2 + 1] = 'U'; g[2][w // 2 + 1] = 'K'   # the slab is cracked through
    for y in range(3, h - 1):
        row(y, 0, w, 'K')
        g[y][1] = 'D'; g[y][2] = 'U'; g[y][w - 3] = 'U'; g[y][w - 2] = 'U'
    iw, ih = w - 6, h - 6
    # Inside: Ink, with the light leaking up from the foot, strongest off-centre.
    for k in range(ih):
        y = 4 + ih - 1 - k
        for i in range(iw):
            d = abs(i - gr['light'])
            if k == 0: c = 'j' if d <= 6 else 'i'
            elif k == 1: c = 'j' if d <= 4 else ('i' if d <= 7 else 'h')
            elif k == 2: c = 'i' if d <= 4 else ('h' if d <= 6 else 'g')
            elif k == 3: c = 'i' if d <= 1 else ('h' if d <= 4 else 'g')
            elif k == 4: c = 'h' if d <= 2 else 'g'
            else: c = 'g'
            g[y][3 + i] = c
    # The sill: Soot, its lip catching the light under the bright part.
    row(h - 2, 1, w - 1, 'S'); g[h - 2][1] = 'U'; g[h - 2][w - 2] = 'U'
    for i in range(gr['light'] - 3, gr['light'] + 4):
        if 0 <= i < iw and i % 3 != 2: g[h - 2][3 + i] = 'l'
    row(h - 1, 0, w, 'K')
    # The jambs catch it too, on the side the light is on.
    side = 2 if gr['light'] < iw // 2 else w - 3
    for y in (h - 3, h - 4, h - 5): g[y][side] = 'e'
    # The ironwork, alone on its own map: Dusk with an Ash top, Soot where the light
    # is behind it.
    for bx, kind in gr['bars']:
        x = 3 + bx
        for k in range(ih):
            y = 4 + k
            c = 'A' if k == 0 else ('S' if k >= ih - 2 else 'D')
            if kind == 'whole': bars[y][x] = c
            elif kind == 'bowed': bars[y][x + (1 if 2 <= k < ih - 2 else 0)] = c
            elif kind == 'snapped':
                # The upper half hangs, bent outwards; a stub stands in the sill.
                if k < ih // 2: bars[y][x] = c
                elif k == ih // 2: bars[y][x + 1] = 'D'
                elif k == ih - 1: bars[y][x] = 'S'
            elif kind == 'gone':
                if k == 0: bars[y][x] = 'D'
    return rows(g), rows(bars)

def ground_under(cx, y_from):
    """The first row of grass or mud under [y_from] in column [cx]."""
    for y in range(y_from, y_from + 30):
        if PX[cx, y] in GROUND: return y
    return y_from + 12

def sources():
    """Every light source: centre x, the row of its sill and the ground row under it."""
    out = []
    for gr in GRILLES:
        cx = gr['at'][0] + 3 + gr['light']
        sill = gr['at'][1] + gr['h'] - 1
        out.append((cx, sill, ground_under(cx, sill + 1)))
    out.append((HATCH_SOURCE[0], HATCH_SOURCE[1], HATCH_SOURCE[1] + 1))
    return out

# Light landed under a source, placed by hand as short runs (a lit lip of stone, a
# few blades of grass; never single specks, which read as dither): (dx, dy, glow char),
# dy from the sill for stone and from the ground row for moss. Mirrored for every
# other source.
STONE_SPECKS = [(-3, 1, 'a'), (-2, 1, 'a'), (-1, 1, 'a'), (2, 1, 'a'), (3, 1, 'a'), (-1, 3, 'b'), (0, 3, 'b'), (1, 3, 'b')]
MOSS_SPECKS = [(-5, 0, 'a'), (-4, 0, 'a'), (-3, 0, 'a'), (1, 0, 'a'), (2, 0, 'a'), (5, 0, 'b'), (6, 0, 'b'),
               (-8, 1, 'b'), (-7, 1, 'b'), (-1, 2, 'b'), (0, 2, 'b'), (1, 2, 'b'), (5, 3, 'c'), (6, 3, 'c')]
SPILL_SIZE = (28, 26)

def spill(i, src):
    """The few pixels where a source's light lands: the top lips of the stones under
    the sill and the tips of the grass below. Top left at (cx - 14, sill)."""
    cx, sill, gy = src
    w, h = SPILL_SIZE
    g = grid(w, h)
    flip = -1 if i % 2 else 1
    def put(x, y, c, allowed):
        if not (0 <= x - (cx - 14) < w and 0 <= y - sill < h): return
        if PX[x, y] not in allowed: return
        g[y - sill][x - (cx - 14)] = c
    if i < len(GRILLES):
        for dx, dy, c in STONE_SPECKS:
            if sill + dy < gy: put(cx + dx * flip, sill + dy, c, STONE - {INK})
    for dx, dy, c in MOSS_SPECKS:
        put(cx + dx * flip, gy + dy, c, GROUND | {MOSSD})
    return rows(g)

# A reflection in the road, drawn as the painting draws its window reflections: a
# column of ragged blobs, two or three rows each, that thin and break up with
# distance. One row each: (dy, first x, last x) from the source's centre, by hand.
STREAK_ROWS = [(0, -3, 3), (1, -4, 4), (2, -5, 3), (3, -4, 5), (5, -3, 4), (6, -4, 5), (7, -2, 5), (9, -4, 2), (10, -5, 3),
               (11, -3, 3), (12, -1, 2), (14, -2, 4), (15, -3, 4), (18, -3, 1), (19, -2, 3), (21, 0, 3), (24, -2, 1),
               (25, -1, 2), (29, -1, 1), (33, 0, 1)]
STREAK_SIZE = (16, 34)
STREAK_SCALE = [0.7, 1.0, 0.8, 1.0]

def road_top(cx, gy):
    """The first row of wet road under the grass in column [cx]."""
    for y in range(gy + 2, 345):
        if PX[cx, y] not in (MOSSD, MOSS) and PX[cx, y + 1] not in (MOSSD, MOSS): return max(y + 1, 301)
    return 301

def streak(i, src):
    """A source's light mirrored in the wet road. Top left at (cx - 8, road_top)."""
    cx, sill, gy = src
    y0 = road_top(cx, gy)
    w, h = STREAK_SIZE
    g = grid(w, h)
    flip = -1 if i % 2 else 1
    narrow = 1 if STREAK_SCALE[i] < 1.0 else 0
    for dy, xa, xb in STREAK_ROWS:
        tier = min(5, dy // 5)
        xa, xb = xa + narrow, xb - narrow
        for dx in range(xa, xb + 1):
            x, y = cx + dx * flip, y0 + dy
            if not (0 <= x - (cx - 8) < w and 0 <= dy < h) or y >= 356: continue
            c = PX[x, y]
            # A mirror shows the source only on wet road, never over the warm
            # reflections, the grass or a post.
            if c in WARM or c in (MOSSD, MOSS, INK): continue
            edge = xb - xa >= 4 and dx in (xa, xb)
            g[dy][x - (cx - 8)] = 'prstuv'[min(5, tier + (1 if edge else 0))]
    return rows(g), y0

# == the big beat ==
# The plaster a flash lights from below, and the shadows of the fingers thrown up it.
SHADOW_AT = (100, 216)
SHADOW_SIZE = (310, 58)
# The ground storey's plaster stands between these rows (the rail and the stone
# footing are under it); nothing above the upper rail is lit.
WALL_FOOT_Y = 257
WALL_TOP_Y = 219
STONE_FOOT_Y = 274
WALL_RIGHT_X = 408
# How far along the wall a source's light reaches, how high it stands on the plaster
# over a source and between sources, and the share of that height each band takes
# from the foot up (Mould 5, Mould 4, then Mould 3 in the plaster's shade only).
WASH_REACH_PX = 56.0
WASH_HIGH_PX = 40
WASH_LOW_PX = 6
WASH_BANDS = (0.3, 0.62, 1.0)
# The wash and the shadows step along the wall in columns this wide and rows this
# tall, so their edges are the painting's own chunky clusters, never a smooth curve.
CHUNK = 2
WASH_COLUMN = 4

def limb(mask, pts, w0, knuckles, hook_from, bulge=6.0):
    """A finger along the polyline [pts]: [w0] px wide at its root and a little
    narrower towards the claw, swelling by [bulge] px at each knuckle (shares of its
    length in [knuckles]) and tapering to a point over the hooked claw that starts at
    the share [hook_from]."""
    total = sum(math.dist(pts[i], pts[i + 1]) for i in range(len(pts) - 1))
    run = 0.0
    for i in range(len(pts) - 1):
        (x0, y0), (x1, y1) = pts[i], pts[i + 1]
        seg = math.dist(pts[i], pts[i + 1])
        n = int(seg * 3) + 1
        for k in range(n + 1):
            f = k / n
            x, y = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
            t = (run + seg * f) / total
            w = w0 * (1.0 - 0.15 * min(t / hook_from, 1.0))
            for kn in knuckles: w += bulge * math.exp(-((t - kn) / 0.04) ** 2)
            if t > hook_from: w *= max(0.0, (1.0 - t) / (1.0 - hook_from)) ** 0.7
            r = max(w, 1.0) / 2.0
            for yy in range(int(y - r - 1), int(y + r + 2)):
                for xx in range(int(x - r - 1), int(x + r + 2)):
                    if (xx + 0.5 - x) ** 2 + (yy + 0.5 - y) ** 2 <= r * r: mask.add((xx, yy))
        run += seg

def chunky(mask):
    """[mask] redrawn in CHUNK x CHUNK clusters: every edge then steps by whole
    clusters in clean runs, with no single pixels and no smooth curve."""
    cells = {}
    for x, y in mask:
        key = (x // CHUNK, y // CHUNK)
        cells[key] = cells.get(key, 0) + 1
    out = set()
    for (cx, cy), n in cells.items():
        if n * 2 >= CHUNK * CHUNK:
            for yy in range(CHUNK):
                for xx in range(CHUNK): out.add((cx * CHUNK + xx, cy * CHUNK + yy))
    return out

def curve(p0, p1, p2, n=18):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]) for t in [i / n for i in range(n + 1)]]

# One finger per grille, its shadow thrown up the wall over that grille: the root in
# the grille's mouth, two joints, and a claw that hooks over at the top. Each stands
# on a plaster panel, where a shadow shows, and stays off the lit windows. The points
# of its bones, the width at the root, the two knuckles and where the claw begins.
TALONS = [
    ([(114, 268), (113, 254), (111, 242)] + curve((111, 242), (110, 224), (121, 226), 8)[1:] + [(125, 238)], 7, (0.26, 0.5), 0.64),
    ([(331, 270), (325, 258), (319, 248), (317, 240)] + curve((317, 240), (315, 222), (303, 226), 8)[1:] + [(297, 240)], 7, (0.28, 0.5), 0.62),
    ([(387, 272), (389, 256), (391, 242)] + curve((391, 242), (392, 222), (380, 226), 8)[1:] + [(375, 240)], 7, (0.26, 0.5), 0.64),
]

def claw_mask():
    m = set()
    for pts, w0, knuckles, hook_from in TALONS:
        limb(m, pts, w0, knuckles, hook_from)
    return chunky(m)

def lit_window(x, y):
    """True on and round the lit glass of a window (its glazing bars and frame too):
    no shadow is drawn there."""
    for yy in range(y - 2, y + 3):
        for xx in range(x - 2, x + 3):
            if 0 <= xx < 640 and 0 <= yy < 360 and PX[xx, yy] in WARM: return True
    return False

def lit_bands(x, srcs):
    """How high the three bands of light stand on the plaster in the column of [x]
    (columns WASH_COLUMN wide, heights in whole CHUNKs): tallest over a source, a low
    rim between them. Returns the top row of each band, from the foot up."""
    xc = x // WASH_COLUMN * WASH_COLUMN + WASH_COLUMN // 2
    n = max(max(0.0, 1.0 - abs(xc - s[0]) / WASH_REACH_PX) for s in srcs)
    n = n * n * (3 - 2 * n)
    high = WASH_LOW_PX + (WASH_HIGH_PX - WASH_LOW_PX) * n
    return [max(WALL_FOOT_Y - int(round(high * share / CHUNK)) * CHUNK, WALL_TOP_Y) for share in WASH_BANDS]

TIMBER = {SOOT, H1, CHAR, UMBRA, DOAK}

def shadow():
    """What the flash shows: the ground-floor wall lit from its foot in three hard
    bands that step down along the wall (the plaster Mould 5 at the foot, Mould 4
    over it, then only its shade taking Mould 3; the dark timbers Mould 3, 3, then 2;
    higher still the wall stays as painted and the upper storey is never touched),
    and the fingers' shadows cut out of that light as solid shapes: Soot, with a
    penumbra one cluster wide in Umbra where it falls on plaster, and nothing at all
    over a lit window."""
    ox, oy = SHADOW_AT
    w, h = SHADOW_SIZE
    g = grid(w, h)
    m = claw_mask()
    # A penumbra one cluster wide round each shadow: a second, lighter step.
    rim = set()
    for x, y in m:
        for dx, dy in ((-CHUNK, 0), (CHUNK, 0), (0, -CHUNK), (0, CHUNK)):
            if (x + dx, y + dy) not in m: rim.add((x + dx, y + dy))
    srcs = sources()
    for y in range(oy, oy + h):
        for x in range(ox, ox + w):
            c = PX[x, y]
            ch = '.'
            wall = x < WALL_RIGHT_X and WALL_TOP_Y <= y < WALL_FOOT_Y + 5 and not lit_window(x, y)
            plaster = wall and c in (PEWTER, ASH)
            timber = wall and c in TIMBER
            if (x, y) in m:
                # One solid shape: Soot on plaster, timber and the timbers' Ink
                # lines alike, and on the stone footing.
                if plaster or timber or (wall and c == INK): ch = 'S'
                elif WALL_FOOT_Y + 5 <= y < STONE_FOOT_Y and c in (DUSK, ASH, PEWTER, SLATE, STEEL, DEEP): ch = 'S'
            elif (x, y) in rim and (plaster or timber or (wall and c == INK)):
                # The penumbra: Umbra on plaster; timber simply stays unlit.
                ch = 'U' if plaster else '.'
            elif plaster or timber or (wall and c == INK):
                b1, b2, b3 = lit_bands(x, srcs)
                # The rail under the plaster takes the foot band's light; the
                # timbers' Ink lines lift a step with them, so the only dark
                # shapes left on the lit wall are the shadows.
                if c == INK: ch = 'm' if y >= b2 else '.'
                elif y >= b1: ch = ('4' if c == PEWTER else 'n') if plaster else 'M'
                elif y >= b2: ch = ('n' if c == PEWTER else 'M') if plaster else 'M'
                elif y >= b3 and c != PEWTER: ch = 'M' if plaster else 'm'
            g[y - oy][x - ox] = ch
    return rows(g)

# The downstairs windows turned green: warm colour to its Cellar Mould step.
GREEN = {'#2A140F': 'm', '#5E2A12': 'M', '#A84A18': 'n', '#E07B23': '4', '#E0602F': 'n', '#F7A13B': '4',
         '#FFB54D': '5', '#FFE27A': '5', '#4A1420': 'm', '#D9A066': '4', '#B07444': 'n', '#85502F': 'M'}
GREEN = {hexc(k): v for k, v in GREEN.items()}
# Pane and reflection rects of the downstairs middle and right windows (TitleLights
# regions 8, 9 and 15, 16).
GREEN_RECTS = [(258, 232, 27, 26), (338, 232, 28, 26), (258, 312, 28, 31), (337, 312, 28, 36)]

def green(rect, reflection):
    x0, y0, w, h = rect
    g = grid(w, h)
    for y in range(y0, y0 + h):
        for x in range(x0, x0 + w):
            c = PX[x, y]
            if c not in GREEN: continue
            if reflection and c in (hexc('#85502F'), hexc('#B07444'), hexc('#D9A066')) and (x + y) % 2: continue
            if not reflection and c in (hexc('#85502F'), hexc('#B07444'), hexc('#D9A066')): continue
            g[y - y0][x - x0] = GREEN[c]
    return rows(g)

# == tendrils ==
def trail(pts, curl_r, curl_turns, curl_dir):
    """Whole pixels along the smooth path [pts], ending in a curl of [curl_r] px that
    winds [curl_turns] times ([curl_dir] 1 clockwise). Returns (x, y, axis): axis 0
    where the path runs sideways (it thickens downwards), 1 where it runs up and down."""
    fine = []
    for i in range(len(pts) - 1):
        (x0, y0), (x1, y1) = pts[i], pts[i + 1]
        n = int(math.dist(pts[i], pts[i + 1]) * 3) + 1
        fine += [(x0 + (x1 - x0) * k / n, y0 + (y1 - y0) * k / n) for k in range(n)]
    # The curl: a spiral that tightens, leaving the path along its last heading.
    (xa, ya), (xb, yb) = pts[-2], pts[-1]
    a = math.atan2(yb - ya, xb - xa)
    x, y = xb, yb
    steps = int(curl_turns * 2 * math.pi * curl_r * 3)
    for k in range(steps):
        r = curl_r * (1.0 - 0.6 * k / max(steps, 1))
        a += curl_dir / (r * 3.0)
        x += math.cos(a) / 3.0; y += math.sin(a) / 3.0
        fine.append((x, y))
    out = []
    for x, y in fine:
        p = (int(round(x)), int(round(y)))
        if not out or p != out[-1]:
            # No doubled corners: drop the elbow of an L step.
            if len(out) >= 2 and abs(p[0] - out[-2][0]) <= 1 and abs(p[1] - out[-2][1]) <= 1: out.pop()
            out.append(p)
    res = []
    for i, (x, y) in enumerate(out):
        j0, j1 = max(0, i - 3), min(len(out) - 1, i + 3)
        dx, dy = abs(out[j1][0] - out[j0][0]), abs(out[j1][1] - out[j0][1])
        res.append((x, y, 0 if dx >= dy else 1))
    return res

def tendrils():
    """(x, y, distance from the root, tendril, axis) for every pixel. Tendrils 0 to 2
    feel their way out on a beat (two from under the bulkhead doors, one out of the
    right-hand grille); tendril 3 is the slow feeler that hooks out of that grille in
    the calm. Each stays within about thirty px of where it comes out and ends in a
    small hook, never a coil."""
    c = GRILLES[2]
    ix, iy, iw, ih = inner(c)
    gap = (ix + c['eyes'], iy + ih - 1)
    plans = [
        (curve((410, 300), (400, 301), (393, 305), 10) + [(389, 308)], 2, 0.35, -1),
        (curve((431, 300), (438, 304), (439, 312), 10) + [(439, 318)], 2, 0.35, 1),
        ([gap, (gap[0], gap[1] + 3)] + curve((gap[0], gap[1] + 3), (gap[0] + 1, gap[1] + 14), (gap[0] - 6, gap[1] + 20), 10)[1:], 2, 0.35, 1),
        ([gap, (gap[0] + 1, gap[1] + 3), (gap[0] + 1, gap[1] + 8), (gap[0] + 3, gap[1] + 12)], 2, 0.4, -1),
    ]
    out = []
    for i, (pts, r, turns, direction) in enumerate(plans):
        for d, (x, y, axis) in enumerate(trail(pts, r, turns, direction)):
            out.append((x, y, d, i, axis))
    return out

# Puddles that ripple on a thud: centre and the radii of the rings.
PUDDLES = [(318, 327), (232, 318), (112, 304), (392, 322), (452, 334), (268, 346)]
RING_R = [3, 6, 9, 12, 15]

def ripples():
    """(puddle, ring, x, y) for every ring pixel that lies on water."""
    out = []
    for p, (cx, cy) in enumerate(PUDDLES):
        for k, r in enumerate(RING_R):
            seen = set()
            for a in range(0, 360, 2):
                x = round(cx + math.cos(math.radians(a)) * r * 1.6)
                y = round(cy + math.sin(math.radians(a)) * r * 0.55)
                if (x, y) in seen or not (100 <= x < 484 and 300 <= y < 356): continue
                seen.add((x, y))
                if PX[x, y] in WATER or PX[x, y] in (UMBRA, DUSK): out.append((p, k, x, y))
    return out

EYES_W = 7

def eye_spots():
    """Where a pair of eyes (7 x 2) can open, top left: in the dark of grille B, in
    the gap of the bulkhead door's broken planks, in grille C and in grille A. In a
    grille the pair looks out either side of a bar. Nowhere else."""
    def in_grille(gr):
        ix, iy, iw, ih = inner(gr)
        return (ix + gr['eyes'] - EYES_W // 2, iy + 2)
    return [in_grille(GRILLES[1]), DOOR_EYES, in_grille(GRILLES[2]), in_grille(GRILLES[0])]

GD_HEAD = '''class_name TitleUnderglowArt
extends RefCounted
## The large-scale pixels of the title's cellar threat on the art's own
## 640 x 360 grid: three low cellar windows (each its own shape, dark inside,
## the light leaking up from below), the few pixels where that light lands on
## stone and moss, its streak in the wet road under each source, what a
## lightning flash shows (the ground-floor plaster lit from its foot in three
## stepped bands, and the shadows of three hooked fingers cut out of that
## light), the downstairs windows gone green,
## and the pixel lists of the tendrils and puddle rings. Master palette plus
## the Cellar Mould ramp (art bible 4.1, 4.2). Written by
## assets/art/title/_source/paint_underglow.py from the title painting:
## change the art there and run it again. [TitleUnderglowLayer] bakes the
## maps into textures.
## [codeblock]
## var tex: ImageTexture = TitleUnderglowArt.texture(TitleUnderglowArt.GRILLE_B, 2)
## [/codeblock]
'''
GD_TAIL = '''
## [param map] as an image at underglow [param level] (0 to
## [constant MAX_LEVEL]).
static func image(map: PackedStringArray, level: int = 0) -> Image:
	var w: int = map[0].length() if not map.is_empty() else 1
	var img: Image = Image.create_empty(maxi(w, 1), maxi(map.size(), 1), false, Image.FORMAT_RGBA8)
	var lv: int = clampi(level, 0, MAX_LEVEL)
	for y: int in map.size():
		var row: String = map[y]
		for x: int in row.length():
			var c: String = row[x]
			if c == ".":
				continue
			if GLOW.has(c):
				c = GLOW[c][lv]
			if PALETTE.has(c):
				img.set_pixel(x, y, PALETTE[c])
	return img


## [param map] as a texture at underglow [param level].
static func texture(map: PackedStringArray, level: int = 0) -> ImageTexture:
	return ImageTexture.create_from_image(image(map, level))
'''

def build():
    maps = {}
    docs = {}
    for gr in GRILLES:
        back, bars = grille(gr)
        maps['GRILLE_' + gr['name']] = back
        maps['GRILLE_%s_BARS' % gr['name']] = bars
        docs['GRILLE_' + gr['name']] = 'Cellar window %s: its surround and its dark inside.' % gr['name']
        docs['GRILLE_%s_BARS' % gr['name']] = 'Its ironwork alone.'
    streak_at = []
    for i, src in enumerate(sources()):
        maps['SPILL_%d' % i] = spill(i, src)
        docs['SPILL_%d' % i] = 'Light landed on stone and moss under source %d.' % i
    for i, src in enumerate(sources()):
        maps['STREAK_%d' % i], y0 = streak(i, src)
        docs['STREAK_%d' % i] = 'Source %d mirrored in the wet road.' % i
        streak_at.append((src[0] - 8, y0))
    maps['SHADOW'] = shadow()
    docs['SHADOW'] = 'The flash: the plaster lit from its foot in three bands, and the fingers\' shadows.'
    for name, rect, refl, doc in (('PANE_MIDDLE', GREEN_RECTS[0], False, 'The downstairs middle window gone green.'),
                                  ('PANE_RIGHT', GREEN_RECTS[1], False, 'The downstairs right window gone green.'),
                                  ('REFLECTION_MIDDLE', GREEN_RECTS[2], True, 'Its reflection in the road.'),
                                  ('REFLECTION_RIGHT', GREEN_RECTS[3], True, 'Its reflection in the road.')):
        maps[name] = green(rect, refl)
        docs[name] = doc
    return maps, docs, streak_at

def vecs(items): return ', '.join('Vector2(%d, %d)' % (v[0], v[1]) for v in items)

def write_gd(maps, docs, streak_at):
    out = [GD_HEAD.rstrip('\n'), '', '## Palette character to colour (\'.\' is transparent).',
           'const PALETTE: Dictionary[String, Color] = {']
    for k in sorted(PAL): out.append('\t"%s": Color("%s"),  # %s' % (k, PAL[k], NAMES[k]))
    out += ['}', '## Glow character to the palette character it takes at underglow level 0',
            '## to [constant MAX_LEVEL] (\'.\' unlit): g h i j the inside of a grille from',
            '## its dark top down to its lit foot and l the lip of its sill; a b c light',
            '## landed on stone and moss (a first); p r s t u v the streak in the road',
            '## from the wall outwards.', 'const GLOW: Dictionary[String, String] = {']
    for k in sorted(GLOW): out.append('\t"%s": "%s",' % (k, GLOW[k]))
    out += ['}', '## The brightest underglow level.', 'const MAX_LEVEL: int = %d' % MAX_LEVEL, '']
    srcs = sources()
    out.append('## Where each cellar window sits on the art (px), A, B, C.')
    out.append('const GRILLES_AT: Array[Vector2] = [%s]' % vecs([g['at'] for g in GRILLES]))
    out.append('## The dark opening of each cellar window (art px): a passing shape and')
    out.append('## the eyes stay inside it.')
    out.append('const GRILLES_INNER: Array[Rect2] = [%s]' % ', '.join('Rect2(%d, %d, %d, %d)' % inner(g) for g in GRILLES))
    out.append('## The light sources (the three cellar windows, then the bulkhead): x the')
    out.append('## centre of the light, y the ground row under it (art px).')
    out.append('const SOURCES: Array[Vector2] = [%s]' % vecs([(s[0], s[2]) for s in srcs]))
    out.append('## The row of each source\'s sill.')
    out.append('const SOURCE_SILL_Y: PackedInt32Array = [%s]' % ', '.join(str(s[1]) for s in srcs))
    out.append('## Where each SPILL and STREAK map sits.')
    out.append('const SPILLS_AT: Array[Vector2] = [%s]' % vecs([(s[0] - 14, s[1]) for s in srcs]))
    out.append('const STREAKS_AT: Array[Vector2] = [%s]' % vecs(streak_at))
    out.append('const SHADOW_AT := Vector2(%d, %d)' % SHADOW_AT)
    out.append('const PANES_AT: Array[Vector2] = [%s]' % vecs(GREEN_RECTS))
    out.append('## Where eyes can open (top left of a 7 x 2 pair): in cellar window B,')
    out.append('## in the gap of the bulkhead door\'s broken planks ([constant DOOR_SPOT]),')
    out.append('## in C and in A. Nowhere else.')
    out.append('const EYE_SPOTS: Array[Vector2] = [%s]' % vecs(eye_spots()))
    out.append('const DOOR_SPOT: int = 1')
    out.append('## The cellar window behind each eye spot (-1: the door).')
    out.append('const EYE_GRILLE: PackedInt32Array = [1, -1, 2, 0]')
    out.append('## The light source behind each eye spot (an index into [constant SOURCES]).')
    out.append('const EYE_SOURCE: PackedInt32Array = [1, 3, 2, 0]')
    td = tendrils()
    out.append('## Tendrils: x, y, the distance from the root (px), the tendril\'s number')
    out.append('## and its run (0 sideways: it thickens downwards; 1 up and down: it')
    out.append('## thickens to the right) for each pixel. [constant FEELER] is the slow one')
    out.append('## that hooks out of cellar window C in the calm.')
    out.append('const FEELER: int = 3')
    out.append('const TENDRILS: PackedInt32Array = [%s]' % ', '.join('%d, %d, %d, %d, %d' % c for c in td))
    rp = ripples()
    out.append('## Puddle rings: puddle, ring (0 the innermost) and x, y for each pixel.')
    out.append('const RING_COUNT: int = %d' % len(RING_R))
    out.append('const RIPPLES: PackedInt32Array = [%s]' % ', '.join('%d, %d, %d, %d' % c for c in rp))
    out.append('')
    for name, m in maps.items():
        out.append('## %s %d x %d.' % (docs[name], len(m[0]), len(m)))
        out.append('const %s: PackedStringArray = [' % name)
        out += ['\t"%s",' % r for r in m]
        out.append(']')
    open(os.path.join(ROOT, 'src/ui/title/title_underglow_art.gd'), 'w').write('\n'.join(out) + '\n\n' + GD_TAIL.lstrip('\n'))

def preview(prefix, maps, streak_at):
    def blit(im, m, at, level):
        for y, row in enumerate(m):
            for x, c in enumerate(row):
                if c in GLOW: c = GLOW[c][level]
                if c in PAL and 0 <= at[0] + x < 640 and 0 <= at[1] + y < 360: im.putpixel((at[0] + x, at[1] + y), hexc(PAL[c]))
    srcs = sources()
    for tag, level in (('calm', 2), ('build', 4), ('big', 5)):
        im = ART.copy()
        for i, s in enumerate(srcs):
            blit(im, maps['STREAK_%d' % i], streak_at[i], level)
            blit(im, maps['SPILL_%d' % i], (s[0] - 14, s[1]), level)
        if tag == 'big': blit(im, maps['SHADOW'], SHADOW_AT, 0)
        for gr in GRILLES:
            blit(im, maps['GRILLE_' + gr['name']], gr['at'], level)
            blit(im, maps['GRILLE_%s_BARS' % gr['name']], gr['at'], level)
        for x, y, d, i, axis in tendrils():
            if (tag == 'big' and i < 3) or (tag == 'calm' and i == 3):
                im.putpixel((x, y), INK)
        im.crop((90, 200, 450, 340)).resize((1440, 560), Image.NEAREST).save('%s-%s.png' % (prefix, tag))

if __name__ == '__main__':
    maps, docs, streak_at = build()
    write_gd(maps, docs, streak_at)
    if len(sys.argv) > 1: preview(sys.argv[1], maps, streak_at)
