# paint_underglow.py: technical-artist, Last Orders (2026-12-07).
# Paints the large-scale half of the title screen's cellar threat on the art's own
# 640 x 360 grid and writes it to src/ui/title/title_underglow_art.gd, where
# TitleUnderglowLayer bakes it into a few small textures:
#   FOUND    the sickly light leaking through the mortar of the whole footing, under the
#            bench and the door step, up the underside of the sill beam, and spilled
#            on the grass below (one map, five glow levels);
#   ROAD     the same light in the wet road, beside the warm window reflections;
#   WINDOW   a low barred cellar window (three are set along the wall);
#   SHADOW   long clawed fingers cast up the plaster from below (what a lightning
#            flash shows), cut to the plaster and the downstairs windows;
#   PANE_*   the two downstairs windows and their reflections gone green;
#   CRACKS, TENDRILS, RIPPLES, EYE_SPOTS  pixel lists for the run-time pieces.
# Everything is read off assets/art/backgrounds/title/far.png (never written), so the
# light follows the painted mortar, plaster, grass and puddles exactly. Master palette
# plus the Cellar Mould ramp (art bible 4.1, 4.2); hard pixels, dither bands only.
#   python3 assets/art/title/_source/paint_underglow.py                writes the .gd
#   python3 assets/art/title/_source/paint_underglow.py out_prefix     also writes previews
#     out_prefix-l1.png, -l2.png, -l4.png, -shadow.png (needs Pillow, as does the bake)
import sys, os, random, math
from PIL import Image
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..'))
ART = Image.open(os.path.join(ROOT, 'assets/art/backgrounds/title/far.png')).convert('RGB')
PX = ART.load()

def hexc(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))

PAL = {
    '1': '#25381F', '2': '#4F6B2E', '3': '#94B04A',            # Moss dark, Moss, Lichen
    '4': '#B8B254', '5': '#DCD98E',                             # Cellar Mould 5, 6
    'm': '#36341C', 'M': '#5C5A2A', 'n': '#8A8638',             # Cellar Mould 2, 3, 4
    'K': '#0E0A12', 'S': '#1C1622', 'U': '#2E2536', 'D': '#463B4F', 'A': '#6A5E6E',
    'h': '#2A140F', 'H': '#5E2A12',                             # Hearthlight 1, 2
}
# Glow characters: the palette character each takes at underglow level 0 to 5 (1 and 2
# the calm breath, 3 and 4 the swell before a beat, 5 the beat).
# a b c d f: mortar and gaps that light at level 1, 2, 3, 4, 5 and brighten after.
# e: the brightest leaks (the foot of the wall, the door step gap).
# i j: the cellar windows (upper and lower panes). G: their light in the road and on the grass.
# w x y z: grass and mud lit from the wall. p q r s: the wet road (puddles).
# t u v: wet mud in the road.
GLOW = {
    'a': '.33445', 'b': '..2345', 'c': '...234', 'd': '....23', 'f': '.....2', 'e': '.34555',
    'i': '.33445', 'j': '.44555', 'G': '.44555',
    'w': '.23333', 'x': '..2333', 'y': '...223', 'z': '....22',
    'p': '.33455', 'q': '..3345', 'r': '...334', 's': '....34',
    't': '.23344', 'u': '..2334', 'v': '...223',
}
MAX_LEVEL = 5
INK, SOOT, UMBRA, DUSK, ASH, PEWTER = map(hexc, ('#0E0A12', '#1C1622', '#2E2536', '#463B4F', '#6A5E6E', '#988C94'))
DEEP, SLATE, STEEL, DAMP = map(hexc, ('#142033', '#1F3550', '#2F5470', '#4C7F94'))
MOSSD, MOSS = hexc('#25381F'), hexc('#4F6B2E')
CHAR, H1, DOAK = hexc('#3A1F1A'), hexc('#2A140F'), hexc('#5C3324')
WARM = set(map(hexc, ('#5E2A12', '#A84A18', '#E07B23', '#F7A13B', '#FFB54D', '#FFE27A', '#E0602F', '#F2CF8C',
                      '#D9A066', '#B07444', '#85502F')))
DARK = {INK, SOOT}
WATER = {DEEP, SLATE, STEEL, DAMP}

def grid(w, h, c='.'): return [[c] * w for _ in range(h)]
def rows(g): return [''.join(r) for r in g]
def noise(x, y, period, seed):
    """Value noise in 0..1, smooth over [period] px."""
    def v(ix, iy): return random.Random(ix * 73856093 ^ iy * 19349663 ^ seed * 83492791).random()
    fx, fy = x / period, y / period
    ix, iy = math.floor(fx), math.floor(fy)
    tx, ty = fx - ix, fy - iy
    tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
    a = v(ix, iy) * (1 - tx) + v(ix + 1, iy) * tx
    b = v(ix, iy + 1) * (1 - tx) + v(ix + 1, iy + 1) * tx
    return a * (1 - ty) + b * ty

# The footing: [x0, y0, x1, y1) of each stretch (left gable, door surround, main wall).
ZONES = [(103, 259, 160, 284), (160, 262, 225, 293), (225, 261, 405, 293)]
# The cellar windows (top left of the 20 x 13 map) and the bulkhead's sill.
WINDOWS = [(120, 265), (320, 270), (372, 270)]
HATCH = (422, 299)
FOUND_AT = (98, 252)
FOUND_SIZE = (312, 52)
ROAD_AT = (96, 300)
ROAD_SIZE = (376, 52)
# Light sources along the wall (x, strength 0..1): the light is patchy, strongest by
# the windows, the door step, under the bench and at the bulkhead end.
SOURCES = [(130, 1.0), (160, 0.5), (196, 0.8), (240, 0.6), (288, 0.9), (330, 1.0), (356, 0.7), (382, 1.0), (404, 1.0)]

def in_zone(x, y):
    return any(z[0] <= x < z[2] and z[1] <= y < z[3] for z in ZONES)
def zone_of(x, y):
    for z in ZONES:
        if z[0] <= x < z[2] and z[1] <= y < z[3]: return z
    return None
def near_source(x):
    return max(s * max(0.0, 1.0 - abs(x - sx) / 46.0) for sx, s in SOURCES)
def in_window(x, y):
    return any(wx <= x < wx + 20 and wy <= y < wy + 13 for wx, wy in WINDOWS)

def found():
    """The footing's mortar, the gaps under bench and step, the sill beam's underside
    and the light on the grass."""
    ox, oy = FOUND_AT
    w, h = FOUND_SIZE
    g = grid(w, h)
    foot = {}
    for x in range(ox, ox + w):
        for y in range(oy, oy + h):
            z = zone_of(x, y)
            if z is None or in_window(x, y): continue
            c = PX[x, y]
            if c not in DARK: continue
            # Thin mortar lights whole; a wide dark gap (under the bench) dithers.
            dark_n = sum(1 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1))
                         if PX[x + dx, y + dy] in DARK)
            void = dark_n >= 7
            if void and (x + y) % 2: continue
            hgt = (z[3] - 1 - y) / float(z[3] - z[1])
            score = hgt * 2.4 + (1.0 - near_source(x)) * 1.3 + noise(x, y, 9, 5) * 1.1 - 0.35 + (0.7 if void else 0.0)
            onset = 1 + max(0, int(score * 1.25))
            if onset > 5: continue
            g[y - oy][x - ox] = 'abcdf'[onset - 1]
            foot[x] = max(foot.get(x, 0), y)
    # The foot of the wall: the lowest mortar by each source burns brightest.
    for x, y in foot.items():
        if near_source(x) > 0.45 and y >= zone_of(x, y)[3] - 6:
            g[y - oy][x - ox] = 'e'
    # The gap under the door and between the step's stones.
    for x in range(176, 214):
        for y in range(283, 293):
            c = PX[x, y]
            if c in DARK or c == H1:
                if y >= 284 and noise(x, y, 5, 9) > 0.35: g[y - oy][x - ox] = 'e' if y == 285 or noise(x, y, 3, 2) > 0.7 else 'a'
    # The underside of the sill beam above the footing: a rim at the swell.
    for x in range(225, 405):
        y = 260
        if PX[x, y] in DARK or PX[x, y] in (H1, CHAR):
            if near_source(x) > 0.3 and noise(x, 0, 6, 11) > 0.3: g[y - oy][x - ox] = 'd' if (x % 2 == 0) else 'f'
    # Light on the grass and mud under the wall: a band that dithers out.
    for x in range(ox, ox + w):
        z = None
        for zz in ZONES:
            if zz[0] <= x < zz[2]: z = zz
        if z is None: continue
        # The ground line: the first grass or mud under the footing in this column.
        y0 = None
        for y in range(z[3] - 12, z[3] + 8):
            if PX[x, y] in (MOSSD, MOSS, CHAR) and PX[x, y - 1] not in (MOSSD, MOSS):
                y0 = y; break
        if y0 is None: continue
        s = near_source(x)
        depth = 3 + int(s * 6)
        for k in range(depth):
            y = y0 + k
            if y >= oy + h: break
            c = PX[x, y]
            if c not in (MOSSD, MOSS, CHAR, DOAK): continue
            if k >= 2 and (x + y) % 2: continue
            if k >= 5 and (x + y) % 4 != 0: continue
            onset = 1 + int(k * 0.55 + (1.0 - s) * 1.6 + noise(x, y, 7, 3) * 0.9)
            if onset > 4: continue
            g[y - oy][x - ox] = 'e' if (k == 0 and s > 0.55 and noise(x, 0, 4, 17) > 0.3) else 'wxyz'[onset - 1]
    # A pool of light on the ground under each cellar window.
    for wx, wy in WINDOWS:
        cx = wx + 10
        y0 = None
        for y in range(wy + 13, wy + 30):
            if PX[cx, y] in (MOSSD, MOSS, CHAR): y0 = y; break
        if y0 is None: continue
        for k in range(7):
            half = 13 - k
            for x in range(cx - half, cx + half + 1):
                y = y0 + k
                if not (ox <= x < ox + w and oy <= y < oy + h): continue
                if PX[x, y] not in (MOSSD, MOSS, CHAR, DOAK): continue
                if k >= 3 and (x + y) % 2: continue
                g[y - oy][x - ox] = 'G' if k < 2 else ('e' if k < 4 else 'w')
    return rows(g)

def road():
    """The wall's light in the wet road: stepped streaks under each source, beside the
    warm reflections, and glints across the puddles at the swell."""
    ox, oy = ROAD_AT
    w, h = ROAD_SIZE
    g = grid(w, h)
    rnd = random.Random(21)
    def put(x, y, onset):
        if not (ox <= x < ox + w and oy <= y < oy + h): return
        c = PX[x, y]
        if c in WARM or c in (MOSSD, MOSS, INK): return
        onset = max(0, min(4, onset))
        if onset == 0: ch = 'G'
        elif c in WATER: ch = 'pqrs'[onset - 1]
        elif onset <= 3: ch = 'tuv'[onset - 1]
        else: return
        cur = g[y - oy][x - ox]
        order = 'Gptqurvs'
        if cur == '.' or order.index(ch) < order.index(cur): g[y - oy][x - ox] = ch
    for sx, s in SOURCES:
        half = 4 + int(s * 8)
        for y in range(302, 350):
            k = y - 302
            if k % 3 == 2 or (k > 10 and rnd.random() < 0.25): continue    # the stripes of a reflection
            wide = max(2, int(half * (1.0 - k / 70.0)) + rnd.randrange(-2, 3))
            shift = rnd.randrange(-3, 4)
            onset = 1 + int(k / 12.0 + (1.0 - s) * 1.5)
            gap = rnd.randrange(-wide, wide)
            for x in range(sx - wide + shift, sx + wide + shift + 1):
                if abs(x - sx - shift - gap) <= 1 and wide > 4: continue  # a break in the dash
                edge = abs(x - sx - shift) > wide - 2
                if PX[x, y] not in WATER and k > 18: continue             # deep mud holds no light
                strong = s >= 1.0 and k < 14 and not edge
                put(x, y, 0 if strong else onset + (1 if edge else 0))
    # Glints: the whole wet road takes the colour as the light swells.
    for y in range(oy, oy + h):
        for x in range(ox, ox + w):
            if PX[x, y] in WATER and y % 2 == 0:
                n = noise(x, y * 3, 6, 31)
                if n > 0.62: put(x, y, 3 if n > 0.74 else 4)
    return rows(g)

def window():
    """A low barred cellar window. 20 x 13."""
    return [
        "...KKKKKKKKKKKKKK...",
        ".KKDDADDDDADDDADDKK.",
        "KUDDDDDDDDDDDDDDDDUK",
        "KDUKKKKKKKKKKKKKKUUK",
        "KDUKiiKiiKiiKiiKKUUK",
        "KDUKiiKiiKiiKiiiKUUK",
        "KDUKiiKiiKiiKiiiKUUK",
        "KDUKjiKijKiiKjiiKUUK",
        "KDUKjjKjjKjiKjjiKUUK",
        "KDUKjjKjjKjjKjjjKUUK",
        "KDUKjjKjjKjjKjjjKUUK",
        "KUSSeeKeeKeeKeeeSSUK",
        "KKKKKKKKKKKKKKKKKKKK",
    ]

# The plaster the shadow falls on, and the downstairs panes it crosses.
SHADOW_AT = (100, 132)
SHADOW_SIZE = (310, 130)
PANES = [(258, 232, 285, 258), (338, 232, 366, 258)]

def stroke(mask, pts, w0, w1):
    """A tapering limb along the polyline [pts], [w0] wide at its root, [w1] at its tip."""
    total = sum(math.dist(pts[i], pts[i + 1]) for i in range(len(pts) - 1))
    run = 0.0
    for i in range(len(pts) - 1):
        (x0, y0), (x1, y1) = pts[i], pts[i + 1]
        seg = math.dist(pts[i], pts[i + 1])
        n = int(seg * 2) + 1
        for k in range(n + 1):
            t = k / n
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            r = (w0 + (w1 - w0) * ((run + seg * t) / total)) / 2.0
            for yy in range(int(y - r - 1), int(y + r + 2)):
                for xx in range(int(x - r - 1), int(x + r + 2)):
                    if (xx + 0.5 - x) ** 2 + (yy + 0.5 - y) ** 2 <= r * r + 0.25: mask.add((xx, yy))
        run += seg

def curve(p0, p1, p2, n=14):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]) for t in [i / n for i in range(n + 1)]]

def shadow_mask():
    """Something below the floor, lit from under it: long jointed fingers thrown up the
    walls from the cellar, bending at the knuckle and ending in hooked claws."""
    m = set()
    # Each finger: root, knuckle, tip (a bend at the knuckle), root and tip widths.
    fingers = [
        ((404, 296), (352, 262), (236, 228), 16, 3),
        ((398, 296), (336, 240), (262, 200), 16, 3),
        ((392, 296), (346, 214), (300, 204), 16, 3),
        ((386, 296), (374, 216), (350, 160), 15, 3),
        ((398, 296), (402, 226), (390, 158), 13, 3),
        ((128, 290), (112, 230), (116, 150), 11, 2),
        ((132, 290), (140, 226), (132, 140), 11, 2),
        ((136, 290), (160, 240), (152, 172), 10, 2),
    ]
    for root, knuckle, tip, w0, w1 in fingers:
        pts = curve(root, knuckle, tip)
        stroke(m, pts, w0, w1)
        # The hooked claw: a short barb turning back down from the tip.
        dx = -1 if tip[0] < knuckle[0] else 1
        stroke(m, [tip, (tip[0] + dx * 7, tip[1] + 3), (tip[0] + dx * 10, tip[1] + 10)], 4, 1)
        # A knuckle: the limb swells where it bends.
        mid = pts[len(pts) // 2]
        stroke(m, [mid, (mid[0] + 1, mid[1] + 1)], w0 * 0.8, w0 * 0.8)
    return m

def shadow():
    """The walls lit from below for the length of a flash (the plaster takes the
    cellar's colour, strongest at the foot, dithering out up the gables) with the
    fingers' shadow across it and across the downstairs panes."""
    ox, oy = SHADOW_AT
    w, h = SHADOW_SIZE
    g = grid(w, h)
    m = shadow_mask()
    for y in range(oy, oy + h):
        for x in range(ox, ox + w):
            c = PX[x, y]
            in_pane = any(p[0] <= x < p[2] and p[1] <= y < p[3] for p in PANES)
            ch = '.'
            if (x, y) in m:
                if c == PEWTER: ch = 'D'
                elif c == ASH: ch = 'U'
                elif in_pane and c in WARM: ch = 'h' if (x + y) % 2 or c == hexc('#5E2A12') else 'H'
            elif c in (PEWTER, ASH) and x < 408:
                lit = '4' if c == PEWTER else 'n'
                if y >= 246: ch = '5' if c == PEWTER else '4'
                elif y >= 220: ch = lit
                elif y >= 200: ch = lit if (x + y) % 2 == 0 else '.'
                elif y >= 170: ch = lit if (x % 2 == 0 and y % 2 == 0) else '.'
                else: ch = 'n' if (x % 4 == 0 and y % 4 == 0) else '.'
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

def walk(start, heading, length, seed, wobble=0.9, lo=3, hi=7, bounds=(100, 284, 482, 352), curl=0.0):
    """A jagged path of whole pixels from [start] along [heading] (radians)."""
    r = random.Random(seed)
    pts = [start]
    x, y = start
    a = heading
    while len(pts) < length:
        a2 = a + r.uniform(-wobble, wobble)
        a += curl
        seg = r.randrange(lo, hi)
        tx, ty = x + math.cos(a2) * seg, y + math.sin(a2) * seg * 0.6
        n = int(max(abs(tx - x), abs(ty - y))) or 1
        for k in range(1, n + 1):
            px, py = round(x + (tx - x) * k / n), round(y + (ty - y) * k / n)
            if (px, py) != pts[-1]:
                if not (bounds[0] <= px < bounds[2] and bounds[1] <= py < bounds[3]): return pts
                pts.append((px, py))
        x, y = tx, ty
    return pts[:length]

def cracks():
    """Cracks of light in the ground: (x, y, distance from the crack's root) triples."""
    out = []
    plans = [
        # start, heading, length, seed
        ((416, 300), math.radians(168), 150, 4),
        ((424, 301), math.radians(118), 62, 8),
        ((434, 300), math.radians(40), 58, 13),
        ((408, 300), math.radians(205), 60, 17),
        ((330, 292), math.radians(120), 56, 23),
        ((382, 293), math.radians(80), 44, 29),
        ((194, 294), math.radians(60), 46, 31),
        ((130, 286), math.radians(100), 48, 37),
        ((288, 293), math.radians(95), 40, 41),
    ]
    for start, heading, length, seed in plans:
        main = walk(start, heading, length, seed)
        seen = set()
        r = random.Random(seed + 100)
        for d, (x, y) in enumerate(main):
            if PX[x, y] in WARM: continue
            if (x, y) not in seen:
                out.append((x, y, d)); seen.add((x, y))
            # Forks: short splinters off the main crack.
            if d > 6 and r.random() < 0.07:
                side = walk((x, y), heading + r.choice((-1, 1)) * r.uniform(0.7, 1.3), r.randrange(5, 14), seed * 7 + d)
                for k, (sx, sy) in enumerate(side[1:]):
                    if (sx, sy) not in seen and PX[sx, sy] not in WARM:
                        out.append((sx, sy, d + k + 1)); seen.add((sx, sy))
    return out

def tendrils():
    """Roots that feel their way out over the grass and the road and draw back:
    (x, y, distance) triples, each tendril a smooth curling path."""
    out = []
    plans = [
        ((412, 298), math.radians(160), 84, 3, 0.02),
        ((420, 300), math.radians(135), 62, 5, -0.03),
        ((432, 300), math.radians(75), 40, 9, 0.04),
        ((332, 283), math.radians(110), 46, 12, 0.03),
        ((384, 283), math.radians(70), 40, 15, -0.03),
        ((132, 278), math.radians(95), 40, 19, 0.03),
    ]
    for i, (start, heading, length, seed, curl) in enumerate(plans):
        for d, (x, y) in enumerate(walk(start, heading, length, seed, wobble=0.35, lo=2, hi=4, bounds=(100, 270, 482, 350), curl=curl)):
            out.append((x, y, d, i))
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

def eye_spots():
    """Places a pair of eyes (5 x 2) can open: all dark, along the foot of the wall,
    under the bench and behind the window bars."""
    spots = [(327, 275), (283, 284), (300, 285), (378, 287), (127, 271), (378, 275)]
    taken = [(x, y) for x, y in spots]
    r = random.Random(77)
    cand = []
    for z in ZONES:
        for y in range(z[1] + 3, z[3] - 2):
            for x in range(z[0] + 2, z[2] - 7):
                if in_window(x - 1, y) or in_window(x + 5, y): continue
                if all(PX[x + dx, y + dy] in (INK, SOOT, DEEP, UMBRA, SLATE) for dx in range(-1, 6) for dy in range(-1, 3)):
                    cand.append((x, y))
    r.shuffle(cand)
    for c in cand:
        if all(abs(c[0] - t[0]) > 13 or abs(c[1] - t[1]) > 6 for t in taken):
            taken.append(c)
        if len(taken) >= 16: break
    return taken

GD_HEAD = '''class_name TitleUnderglowArt
extends RefCounted
## The large-scale pixels of the title's cellar threat on the art's own
## 640 x 360 grid: the sickly light leaking through the whole footing and
## lying in the wet road, the low cellar windows, the clawed shadow thrown
## up the plaster, the downstairs windows gone green, and the pixel lists of
## the cracks, tendrils and puddle rings. Master palette plus the Cellar
## Mould ramp (art bible 4.1, 4.2). Written by
## assets/art/title/_source/paint_underglow.py from the title painting:
## change the art there and run it again. [TitleUnderglowLayer] bakes the
## maps into textures.
## [codeblock]
## var tex: ImageTexture = TitleUnderglowArt.texture(TitleUnderglowArt.FOUND, 2)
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
NAMES = {'1': 'Moss dark', '2': 'Moss', '3': 'Lichen', '4': 'Cellar Mould 5', '5': 'Cellar Mould 6', 'm': 'Cellar Mould 2',
         'M': 'Cellar Mould 3', 'n': 'Cellar Mould 4', 'K': 'Ink', 'S': 'Soot', 'U': 'Umbra', 'D': 'Dusk', 'A': 'Ash',
         'h': 'Hearthlight 1', 'H': 'Hearthlight 2'}

def build():
    return {'FOUND': found(), 'ROAD': road(), 'WINDOW': window(), 'SHADOW': shadow(),
            'PANE_MIDDLE': green(GREEN_RECTS[0], False), 'PANE_RIGHT': green(GREEN_RECTS[1], False),
            'REFLECTION_MIDDLE': green(GREEN_RECTS[2], True), 'REFLECTION_RIGHT': green(GREEN_RECTS[3], True)}

DOCS = {
    'FOUND': 'The light through the footing, under bench and step, and on the grass.',
    'ROAD': 'The same light lying in the wet road.',
    'WINDOW': 'A low barred cellar window.',
    'SHADOW': 'Clawed fingers thrown up the plaster and across the downstairs windows.',
    'PANE_MIDDLE': 'The downstairs middle window gone green.', 'PANE_RIGHT': 'The downstairs right window gone green.',
    'REFLECTION_MIDDLE': 'Its reflection in the road.', 'REFLECTION_RIGHT': 'Its reflection in the road.',
}

def write_gd(maps):
    out = [GD_HEAD.rstrip('\n'), '', '## Palette character to colour (\'.\' is transparent).',
           'const PALETTE: Dictionary[String, Color] = {']
    for k in sorted(PAL): out.append('\t"%s": Color("%s"),  # %s' % (k, PAL[k], NAMES[k]))
    out += ['}', '## Glow character to the palette character it takes at underglow level 0',
            '## to [constant MAX_LEVEL] (\'.\' unlit): a b c d mortar lighting at level',
            '## 1, 2, 3, 4, 5; e the brightest leaks; i j the cellar windows and G their',
            '## light on the ground; w x y z the',
            '## grass; p q r s puddles; t u v wet mud.', 'const GLOW: Dictionary[String, String] = {']
    for k in sorted(GLOW): out.append('\t"%s": "%s",' % (k, GLOW[k]))
    out += ['}', '## The brightest underglow level.', 'const MAX_LEVEL: int = %d' % MAX_LEVEL, '']
    def vec(name, v, doc):
        out.append('## %s' % doc); out.append('const %s := Vector2(%d, %d)' % (name, v[0], v[1]))
    vec('FOUND_AT', FOUND_AT, 'Where each map sits on the art (px).')
    out.append('const ROAD_AT := Vector2(%d, %d)' % ROAD_AT)
    out.append('const SHADOW_AT := Vector2(%d, %d)' % SHADOW_AT)
    out.append('const WINDOWS_AT: Array[Vector2] = [%s]' % ', '.join('Vector2(%d, %d)' % w for w in WINDOWS))
    out.append('const PANES_AT: Array[Vector2] = [%s]' % ', '.join('Vector2(%d, %d)' % (r[0], r[1]) for r in GREEN_RECTS))
    out.append('## Where eyes can open: behind the window bars, under the bench and in the')
    out.append('## dark of the mortar all along the foot of the wall.')
    out.append('const EYE_SPOTS: Array[Vector2] = [%s]' % ', '.join('Vector2(%d, %d)' % e for e in eye_spots()))
    cr = cracks()
    out.append('## Cracks of light in the ground: x, y and the distance from the crack\'s')
    out.append('## root (px) for each pixel; [constant CRACK_LEN] is the longest.')
    out.append('const CRACK_LEN: int = %d' % max(c[2] for c in cr))
    out.append('const CRACKS: PackedInt32Array = [%s]' % ', '.join('%d, %d, %d' % c for c in cr))
    td = tendrils()
    out.append('## Tendrils: x, y, the distance from the root (px) and the tendril\'s number')
    out.append('## for each pixel; [constant TENDRIL_LEN] is the longest.')
    out.append('const TENDRIL_LEN: int = %d' % max(c[2] for c in td))
    out.append('const TENDRILS: PackedInt32Array = [%s]' % ', '.join('%d, %d, %d, %d' % c for c in td))
    rp = ripples()
    out.append('## Puddle rings: puddle, ring (0 the innermost) and x, y for each pixel.')
    out.append('const RING_COUNT: int = %d' % len(RING_R))
    out.append('const RIPPLES: PackedInt32Array = [%s]' % ', '.join('%d, %d, %d, %d' % c for c in rp))
    out.append('')
    for name, m in maps.items():
        out.append('## %s %d x %d.' % (DOCS[name], len(m[0]), len(m)))
        out.append('const %s: PackedStringArray = [' % name)
        out += ['\t"%s",' % r for r in m]
        out.append(']')
    open(os.path.join(ROOT, 'src/ui/title/title_underglow_art.gd'), 'w').write('\n'.join(out) + '\n\n' + GD_TAIL.lstrip('\n'))

def preview(prefix, maps):
    def blit(im, m, at, level):
        for y, row in enumerate(m):
            for x, c in enumerate(row):
                if c in GLOW: c = GLOW[c][level]
                if c in PAL: im.putpixel((at[0] + x, at[1] + y), hexc(PAL[c]))
    for tag, level, extra in (('l1', 1, 0.15), ('l2', 2, 0.2), ('l4', 4, 0.5), ('shadow', 5, 1.0)):
        im = ART.copy()
        blit(im, maps['ROAD'], ROAD_AT, level)
        blit(im, maps['FOUND'], FOUND_AT, level)
        for wpos in WINDOWS: blit(im, maps['WINDOW'], wpos, level)
        for x, y, d in cracks():
            if d <= extra * 150: im.putpixel((x, y), hexc(PAL['3' if level >= 3 else '2']))
        if tag == 'shadow':
            blit(im, maps['SHADOW'], SHADOW_AT, 0)
            for i, k in enumerate(('PANE_MIDDLE', 'PANE_RIGHT', 'REFLECTION_MIDDLE', 'REFLECTION_RIGHT')):
                if i in (0, 2): blit(im, maps[k], GREEN_RECTS[i][:2], 0)
            for x, y, d, i in tendrils():
                im.putpixel((x, y), INK); im.putpixel((x + 1, y), INK)
            for p, k, x, y in ripples(): im.putpixel((x, y), hexc('#7FB3B8'))
            for x, y in eye_spots():
                for dx in (0, 1, 3, 4): im.putpixel((x + dx, y), hexc('#E0602F'))
        im.crop((60, 130, 500, 360)).resize((1760, 920), Image.NEAREST).save('%s-%s.png' % (prefix, tag))

if __name__ == '__main__':
    maps = build()
    write_gd(maps)
    if len(sys.argv) > 1: preview(sys.argv[1], maps)
