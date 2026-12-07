"""Icon renderer: a 24x24 material map (one letter per material, '.' clear,
'#' a selective interior line) is shaded with one consistent top-left light,
then outlined in Ink. Overrides place hand-picked pixels on top."""
import os, sys
import numpy as np
from collections import deque
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from common import MASTER, RAMPS, NAMES, HEX, rgb

def C(name):
    return rgb(HEX[name])

# line, dark, base, light, hi  (all palette ids)
MAT = {
    "o": ["W1", "W2", "W3", "W4", "W5"],      # oak wood
    "n": ["N2", "W1", "W2", "W3", "W4"],      # dark leather / dark wood
    "l": ["W1", "W2", "W3", "W4", "W5"],      # leather (same ramp as oak, own regions)
    "h": ["W2", "W3", "W4", "W5", "W6"],      # tan, rope, light wood, cork
    "y": ["W3", "W4", "W5", "W6", "N8"],      # parchment
    "i": ["N2", "N3", "N4", "N5", "N6"],      # dark iron
    "p": ["N3", "N4", "N5", "N6", "N7"],      # pewter, stone
    "s": ["N4", "N5", "N6", "N7", "N8"],      # steel, silver
    "b": ["N4", "N6", "N7", "N8", "N8"],      # bone, white cloth, foam
    "g": ["W2", "W3", "F5", "F6", "W6"],      # gold; glints are Straw (Gold, Spark and Candle together mean a crit)
    "c": ["W1", "W2", "W3", "F4", "W5"],      # copper
    "r": ["F1", "F1", "F2", "F3", "F4"],      # red: wine, blood
    "R": ["F1", "F2", "F3", "F4", "F5"],      # bright red
    "f": ["F2", "F3", "F4", "F5", "F6"],      # flame
    "e": ["H1", "H2", "H3", "H4", "H5"],      # hearth ember (ramp H)
    "E": ["H3", "H4", "H5", "H6", "N8"],      # hearth glow (ramp H)
    "u": ["C1", "C1", "C2", "C3", "C4"],      # deep blue
    "U": ["C1", "C2", "C3", "C4", "C5"],      # mana blue
    "z": ["C3", "C4", "C5", "C6", "N8"],      # frost, ice
    "m": ["L1", "L1", "L2", "L3", "L3"],      # moss, herbs
    "a": ["A1", "A1", "A2", "A3", "N8"],      # arcane
    "v": ["V1", "V2", "V3", "V4", "V5"],      # velvet (ramp V)
    "t": ["T1", "T2", "T3", "T4", "T5"],      # drowned teal (ramp T)
    "d": ["N1", "N2", "N3", "N4", "N5"],      # soot, lead, darkness
    "k": ["N1", "N1", "N1", "N1", "N1"],      # explicit ink
}
TONES = {"line": 0, "dark": 1, "base": 2, "light": 3, "hi": 4}
N4 = ((0, -1), (-1, 0), (0, 1), (1, 0))
N8 = N4 + ((1, 1), (1, -1), (-1, 1), (-1, -1))

def regions(grid, ch):
    h, w = len(grid), len(grid[0])
    seen = np.zeros((h, w), bool)
    out = []
    for y in range(h):
        for x in range(w):
            if grid[y][x] == ch and not seen[y, x]:
                q = deque([(x, y)]); seen[y, x] = True; pts = []
                while q:
                    px, py = q.popleft(); pts.append((px, py))
                    for dx, dy in N4:
                        nx, ny = px + dx, py + dy
                        if 0 <= nx < w and 0 <= ny < h and grid[ny][nx] == ch and not seen[ny, nx]:
                            seen[ny, nx] = True; q.append((nx, ny))
                out.append(pts)
    return out

def shade_region(pts, mode, solid):
    """Tone index (1 dark .. 4 hi) per point. solid(x, y) says whether a
    neighbour belongs to the same region."""
    S = set(pts)
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    rx, ry = max((x1 - x0 + 1) / 2, 1), max((y1 - y0 + 1) / 2, 1)
    tones = {}
    for (x, y) in pts:
        up, lf, dn, rt = (x, y - 1) in S, (x - 1, y) in S, (x, y + 1) in S, (x + 1, y) in S
        if mode == "flat":
            t = 2
        elif mode == "round":
            nx, ny = (x - cx) / rx, (y - cy) / ry
            d = -(nx + ny) * 0.7071
            t = 4 if d > 0.62 and nx * nx + ny * ny < 0.55 else 3 if d > 0.28 else 2 if d > -0.38 else 1
            if (not dn or not rt) and t > 1:
                t = 1 if d < 0.2 else t
            if (not up or not lf) and t < 3 and d > -0.2:
                t = 3
        elif mode in ("cylv", "cylh"):
            # position across the form, per row (cylv) or column (cylh)
            if mode == "cylv":
                row = [p[0] for p in pts if p[1] == y]; a, b = min(row), max(row); u = (x - a) / max(b - a, 1)
                span = b - a + 1
            else:
                col = [p[1] for p in pts if p[0] == x]; a, b = min(col), max(col); u = (y - a) / max(b - a, 1)
                span = b - a + 1
            if span <= 2:
                t = 3 if u < 0.5 else 1
            else:
                t = 3 if u < 0.28 else 1 if u > 0.72 else 2
            if mode == "cylv" and not up:
                t = max(t, 3) if u < 0.72 else t
            if mode == "cylh" and not lf:
                t = max(t, 3) if u < 0.72 else t
        else:  # bevel
            t = 2
            if not dn or not rt:
                t = 1
            if not up or not lf:
                t = 3 if (dn and rt) or (not up and not lf) else (3 if (not up and dn) or (not lf and rt) else 2)
        tones[(x, y)] = t
    return tones

def render_art(spec):
    """Round 3 hand-drawn grids: spec art=[rows] in the grid.py legend
    (legend={char: id} adds or overrides), outline=True adds the 1 px Ink
    outer line round every opaque pixel ('.' is outlined, ',' never is)."""
    from grid import GRID_LEGEND
    n = int(spec.get("size", 24))
    legend = dict(GRID_LEGEND); legend.update(spec.get("legend", {}))
    rows = [r.ljust(n, ".")[:n] for r in spec["art"]]
    while len(rows) < n:
        rows.append("." * n)
    img = np.zeros((n, n, 4), np.uint8)
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in ".,":
                continue
            if ch not in legend:
                raise ValueError("unknown grid char %r at (%d, %d)" % (ch, x, y))
            img[y, x, :3] = C(legend[ch]); img[y, x, 3] = 255
    if spec.get("outline", True):
        a = img[..., 3] > 0
        ink = C("N1")
        for y in range(n):
            for x in range(n):
                if rows[y][x] == "." and not a[y, x] and any(0 <= x + dx < n and 0 <= y + dy < n and a[y + dy, x + dx] for dx, dy in N4):
                    img[y, x, :3] = ink; img[y, x, 3] = 255
    return img


def render(spec):
    """spec: dict(map=[N str], modes={letter: mode}, px={colour_or_tone: [(x,y),...]},
    mats={letter: [5 ids]} overrides, size=N (24 default; 16 for HUD icons)).
    A spec with art=[rows] is a hand-drawn grid instead (render_art)."""
    if "art" in spec:
        return render_art(spec)
    n = int(spec.get("size", 24))
    grid = [list(r.ljust(n, ".")[:n]) for r in spec["map"]]
    while len(grid) < n:
        grid.append(["."] * n)
    mats = dict(MAT); mats.update(spec.get("mats", {}))
    modes = spec.get("modes", {})
    h, w = n, n
    img = np.zeros((h, w, 4), np.uint8)
    matof = {}
    for ch in set(c for r in grid for c in r):
        if ch in ".#":
            continue
        ramp = mats[ch]
        for pts in regions(grid, ch):
            tones = shade_region(pts, modes.get(ch, "bevel"), None)
            for (x, y), t in tones.items():
                img[y, x, :3] = C(ramp[t]); img[y, x, 3] = 255
                matof[(x, y)] = ch
    # selective lines
    for y in range(h):
        for x in range(w):
            if grid[y][x] == "#":
                ns = [matof[(x + dx, y + dy)] for dx, dy in N8 if (x + dx, y + dy) in matof]
                ch = max(sorted(set(ns)), key=ns.count) if ns else "k"
                img[y, x, :3] = C(mats[ch][0]); img[y, x, 3] = 255
                matof[(x, y)] = ch
    # overrides: palette id or "<letter><tone>" like "o.hi"
    for key, pts in spec.get("px", {}).items():
        for (x, y) in pts:
            if key == ".":
                img[y, x] = 0; continue
            if "." in key and key.split(".")[1] in TONES:
                ch, tn = key.split(".")
                img[y, x, :3] = C(mats[ch][TONES[tn]])
            else:
                img[y, x, :3] = C(key)
            img[y, x, 3] = 255
    # outer Ink outline (4-neighbourhood)
    a = img[..., 3] > 0
    ink = C("N1")
    for y in range(h):
        for x in range(w):
            if not a[y, x] and any(0 <= x + dx < w and 0 <= y + dy < h and a[y + dy, x + dx] for dx, dy in N4):
                img[y, x, :3] = ink; img[y, x, 3] = 255
    for key, pts in spec.get("post", {}).items():
        for (x, y) in pts:
            if key == ".":
                img[y, x] = 0
            else:
                img[y, x, :3] = C(key); img[y, x, 3] = 255
    return img

def check(img, ramp_ok=None):
    """Observations: off-palette count, ramps used, partial alpha, edge touch."""
    allowed = {rgb(hh) for hh in MASTER}
    used_ramps = set()
    off = 0
    for y in range(img.shape[0]):
        for x in range(img.shape[1]):
            if img[y, x, 3] == 0:
                continue
            c = tuple(int(v) for v in img[y, x, :3])
            hx = "%02X%02X%02X" % c
            if c in allowed:
                continue
            for k, v in RAMPS.items():
                if hx in v:
                    used_ramps.add(k); break
            else:
                off += 1
    alpha_bad = int(((img[..., 3] > 0) & (img[..., 3] < 255)).sum())
    return {"off": off, "ramps": sorted(used_ramps), "alpha_bad": alpha_bad}


class Map:
    """A 24x24 material map built from shapes, for geometric icons."""

    def __init__(self, rows=None, size=24):
        self.n = size
        self.g = [list("." * size) for _ in range(size)]
        if rows:
            self.blit(rows, 0, 0)

    def put(self, x, y, ch):
        x, y = int(x), int(y)
        if 0 <= x < self.n and 0 <= y < self.n:
            self.g[y][x] = ch

    def get(self, x, y):
        return self.g[y][x] if 0 <= x < self.n and 0 <= y < self.n else "."

    def rect(self, x0, y0, x1, y1, ch):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.put(x, y, ch)

    def ellipse(self, cx, cy, rx, ry, ch, only=None):
        for y in range(self.n):
            for x in range(self.n):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    if only is None or self.g[y][x] in only:
                        self.put(x, y, ch)

    def ring(self, cx, cy, rx, ry, t, ch):
        for y in range(self.n):
            for x in range(self.n):
                o = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
                i = ((x - cx) / max(rx - t, 0.1)) ** 2 + ((y - cy) / max(ry - t, 0.1)) ** 2
                if o <= 1.0 and i > 1.0:
                    self.put(x, y, ch)

    def line(self, x0, y0, x1, y1, ch, w=1):
        x0, y0, x1, y1 = int(x0), int(y0), int(x1), int(y1)
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            for k in range(w):
                # widen across the line: diagonal lines widen horizontally
                if dx >= -dy:
                    self.put(x0, y0 + k, ch)
                else:
                    self.put(x0 + k, y0, ch)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy; x0 += sx
            if e2 <= dx:
                err += dx; y0 += sy

    def poly(self, pts, ch):
        for y in range(self.n):
            yc = y + 0.5
            xs = []
            for i in range(len(pts)):
                (ax, ay), (bx, by) = pts[i], pts[(i + 1) % len(pts)]
                if (ay <= yc < by) or (by <= yc < ay):
                    xs.append(ax + (yc - ay) * (bx - ax) / (by - ay))
            xs.sort()
            for a, b in zip(xs[0::2], xs[1::2]):
                for x in range(self.n):
                    if a <= x + 0.5 <= b:
                        self.put(x, y, ch)

    def blit(self, rows, ox, oy, skip="."):
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                if c != skip:
                    self.put(ox + x, oy + y, c)

    def replace(self, a, b):
        for row in self.g:
            for i, c in enumerate(row):
                if c == a:
                    row[i] = b

    def flipx(self):
        self.g = [r[::-1] for r in self.g]

    def rows(self):
        return ["".join(r) for r in self.g]


def d20(m, cx, cy, w, h, L):
    """A face-on d20 (art bible 7): hexagon point up, a central triangle and
    the facets around it. L maps facet names to material letters:
    face, ul, ur, l, r, bl, b, br."""
    top, ur, lr = (cx, cy - h / 2), (cx + w / 2, cy - h / 4), (cx + w / 2, cy + h / 4)
    bot, ll, ul = (cx, cy + h / 2), (cx - w / 2, cy + h / 4), (cx - w / 2, cy - h / 4)
    t0, t1, t2 = (cx, cy - h * 0.27), (cx + w * 0.33, cy + h * 0.2), (cx - w * 0.33, cy + h * 0.2)
    m.poly([top, ur, lr, bot, ll, ul], L["ur"])
    m.poly([ul, top, t0, t2], L["ul"])
    m.poly([top, ur, t1, t0], L["ur"])
    m.poly([ul, t2, ll], L["l"])
    m.poly([ur, lr, t1], L["r"])
    m.poly([ll, t2, bot], L["bl"])
    m.poly([t2, t1, bot], L["b"])
    m.poly([t1, lr, bot], L["br"])
    m.poly([t0, t1, t2], L["face"])


def cube(m, x, y, s, d, top, front, side):
    """A d6 in three-quarter view: front square s x s at (x, y + d), a top
    face d px deep and a right side face d px wide."""
    m.poly([(x, y + d), (x + d, y), (x + s + d, y), (x + s, y + d)], top)
    m.rect(x, y + d, x + s - 1, y + d + s - 1, front)
    m.poly([(x + s, y + d), (x + s + d, y), (x + s + d, y + s), (x + s, y + d + s)], side)
