"""The Drowned Choirmaster, version 2 round 5 (Act 2 boss, 176 px standing).

Round 5 (critic-r4-A.md, critic-r4-B.md):
- Sleeves in three readable parts: an upper arm tapering into the elbow, a
  cloth point breaking the outline at the outer elbow, a narrow forearm and a
  bell cuff about 2.5 times the forearm's width at the wrist. Flat T4 with a
  T3 then T2 shadow along each part's hanging side; the edge pixel there takes
  T5 bounce light off the water instead of the T6 rim.
- Hands: a knuckled fist round the baton and an open hand of three chunky
  fingers, flat N7 with an N6 shadow side and 2 px N8 knuckle highlights.
- Linen is flat N5 shaded with shaped wedges (one broad fold sweeping to the
  left drip, one short fold low on the right) instead of per-column tone
  steps; cope folds vary from a 9 px trough to a 2 px pleat; the collar opens
  in a short V under the chin with an N4 chin shadow on the linen; one clean
  2 px N8 cheekbone highlight.
- The figure stands 2 px lower and wades in a shallow pool whose top passes
  behind the hem, so every hem column meets the water; the hem's underside is
  not lit (T4 edge, no C6 foam).
- A 1 px T6 outer rim runs down both side edges of the cope from the shoulder
  line to the hem.

Round 4 (critic-r3-A.md, critic-r3-B.md): four materials (teal cope with the
weed hair folded in, linen alb, bone mask/hands/baton, steel pipes on the C
ramp), each 3 tones plus a highlight under the top key; hood shadow across the
mask; boss 2 px T6 rim on hood and shoulders with the cope's lit top at T4;
2 or 3 tapered folds per cope panel; pipe axes snapped to even slopes; a 2 px
baton through a closed fist; Ember rim on smears; ripple specks dropped.

A towering drowned choirmaster: a fan of pewter organ pipes rising behind his
head like a crown (the dominant trait), a dark arched collar framing a pale
bone face with two separate sockets and Ember pupils, a short Frost surplice
over a dark cassock, a sodden Drowned Teal cope with curved folds and bell
sleeves, weed-green hair and kelp that drift as if underwater. He conducts
with a bone baton.

Round 2 (critic-r1-A.md and critic-r1-B.md):
- Cell 320 x 224, anchor (160, 223) as art bible 5.1. Drawing happens on a
  352 x 256 working grid (anchor 176, 255) and is cropped by (16, 32), so the
  pose numbers in anims.py stay in working coordinates.
- Pipes: cylinder metal ramp (N3 shadow side, N5 body, N6 lit side, N7
  highlight run), conical foot, cut mouth with lips, open top, staggered.
- Eyes: two separate N2 sockets with Bone between and 2 x 1 F3 pupils.
- Cope: curved folds from the shoulder to the hem (T3 wedge, T2 crease, T5
  ridge) that follow the hem; hem lag, hem ripple, asymmetric flare.
- Inner robe: one surplice panel with a curved hem over the cassock, and one
  diagonal shadow from the cope's overlap instead of stacked bands.
- Sleeves: taper from elbow to cuff, lit along the top only.
- Studs and drips removed; a final pass merges any 1 px colour cluster.
- Hazards (wave crest, slam splash, undertow geysers) carry the 4.3 enemy
  hazard treatment: jagged edge, Ember F3 rim inside the Ink ring, F3 ticks.
- Overlays (pipe metal, folds) are occluded by parts drawn after them.

Drawn on the acts23 pixel rig (pix.py), imported and not edited.
"""
from __future__ import annotations

import math
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
ACTS = os.path.abspath(os.path.join(HERE, "..", "acts23"))
sys.path.insert(0, ACTS)
import pix  # noqa: E402
from enemies.rig import ik, smear, tube  # noqa: E402

IW, IH = 352, 256          # working grid
OX, OY = 16, 32            # crop offset into the 320 x 224 cell
W, H = 320, 224
ANCHOR = (160, 223)
CX, HIP, HEM = 176, 182, 249
GROUND = 2                 # round 5: the figure stands 2 px lower so the hem meets the water
POOL_Y = 251               # round 5: centre of the water he wades in (the hem dips into it)
WATER = 251

# Round 4: four materials (art bible 5.4): the teal cope (cope, sleeves, hood,
# lining, bands and the weed hair), undyed linen, bone (mask, hands, baton) and
# steel pipes. Each is 3 tones plus a highlight under the top key (4.6.2).
# The cope's lit top stays at T4, a step below the T6 rim (4.6.3), and its
# highlight is the T5 fold ridge.
COPE = pix.Mat(["T2", "T3", "T4", "T4"], line="T2", light=0.22, shadow=0.26, hl=False)
# round 5: sleeves are flat T4; their underside shadow (T3 then T2) is drawn
# per segment along the hanging side, so it follows the arm, not the column
SLEEVE = pix.Mat(["T2", "T3", "T4", "T4"], line="T2", hl=False, side=False, flat=True)
LINING = pix.Mat(["T1", "T1", "T2", "T2"], line="T1", light=0.2, shadow=0.0, hl=False, side=False)
BAND = pix.Mat(["T1", "T2", "T2", "T3"], line="T1", light=0.3, shadow=0.0, hl=False, side=False)
# linen: N4 shadow, N5 body, N6 lit chest, N7 highlight; a value band below the bone mask
# round 5: flat N5 base; the shading is drawn as shaped wedges (no per-column
# tone steps, which read as parallel vertical strips in the lower third)
LINEN = pix.Mat(["N4", "N4", "N5", "N5"], line="N4", side=False, hl=False, flat=True)
# bone: N6 shadow, N7 body, N8 light; the brightest band on the figure
FACE = pix.Mat(["N6", "N7", "N7", "N8"], line="N6", light=0.40, shadow=0.26)
# round 5: hands are flat N7; the N6 shadow side and N8 knuckle highlight are drawn per hand
HAND = pix.Mat(["N6", "N7", "N7", "N7"], line="N6", side=False, hl=False, flat=True)
BATON = pix.Mat(["N6", "N7", "N8", "N8"], line="N6", light=0.5, shadow=0.0, side=False)
# steel pipes (Steel C ramp): C3 shadow side, C4 body, C5 lit side, C6 highlight run
PIPE = pix.Mat(["C2", "C4", "C4", "C5"], line="C2", light=0.0, shadow=0.0, side=False, hl=False, flat=True)
PIPE_KEY = {"N7": "C6", "N3": "C3", "N6": "C5"}
# weed hair, folded into the cope material: dark teal strands
HAIR = pix.Mat(["T1", "T2", "T2", "T3"], line="T1", light=0.3, shadow=0.0, hl=False, side=False)

DARK = {pix.RGB[k] for k in ("T1", "T2", "T3", "N2", "N3", "N4")}

# organ pipes: (x offset at the shoulders, fan angle, length, width); longest in the centre
PIPES = ((-24, -40, 28, 7.0), (-16, -26, 40, 8.0), (-8, -13, 51, 9.0), (1, 0, 62, 10.0),
         (10, 13, 50, 9.0), (18, 26, 39, 8.0), (25, 40, 27, 7.0))
# hem drips (u along the hem from the front, depth px, half width in u): four uneven points
DRIPS = ((0.13, 4.6, 0.075), (0.41, 3.2, 0.06), (0.63, 5.4, 0.09), (0.88, 4.0, 0.065))   # round 5: tips end above the cell floor


# --------------------------------------------------------------------------- frame with occluded overlays
class Fr(pix.Frame):
    """pix.Frame whose decorations sit on one part and are hidden by parts
    drawn after it (so pipe metal and cope folds never paint over an arm)."""

    def __init__(self):
        super().__init__(IW, IH)
        self.deco = []
        self.bg_parts = set()      # parts the rim treats as background (the pipes behind)
        self.rim_zone = None       # rows above this get the boss 2 px rim (4.6.3)

    def deco_on(self, m, key):
        self.deco.append((m, key, len(self.parts) - 1))

    def render(self, **kw):
        n = len(self.parts)
        later = [np.zeros((IH, IW), bool) for _ in range(n + 1)]
        for j in range(n - 1, -1, -1):
            later[j] = later[j + 1] | self.parts[j][0]
        own = self.overlays
        self.overlays = []
        for m, key, idx in self.deco:
            self.overlays.append((m & ~later[idx + 1], key))
        self.overlays += own
        img = super().render(**kw)
        if self.rim_zone is None or kw.get("flash"):
            return img
        return self.boss_rim(img, kw.get("rim_key", "T6"))

    def boss_rim(self, img, key):
        """Round 4, art bible 4.6.3: bosses carry the act colour 2 px thick on
        the head and shoulders. Every top-facing edge of the cloth parts (and
        side-facing edges above the zone line) gets a rim pixel and the pixel
        inward from it, measured against open air or the pipes behind (light
        from the top reaches the shoulders whatever stands behind them)."""
        owner = np.full((IH, IW), -1, int)
        for i, (m, mat, o) in enumerate(self.parts):
            owner[m] = i
        a = np.array(img)
        ink = (a[..., :3] == np.array(pix.RGB["N1"])).all(-1) & (a[..., 3] == 255)
        solid = (owner >= 0) & ~np.isin(owner, list(self.bg_parts)) & ~ink
        elig = np.zeros_like(solid)
        for i, (m, mat, o) in enumerate(self.parts):
            if o["rim"] == "all":
                elig |= owner == i
        elig &= solid
        cloth = np.zeros_like(solid)        # the inward rim pixel may land on any teal cloth (lining included)
        for i, (m, mat, o) in enumerate(self.parts):
            if mat.tones[0].startswith("T"):
                cloth |= owner == i
        cloth &= solid
        yy = np.arange(IH)[:, None]
        zone = yy < self.rim_zone
        p = np.pad(solid, 1)
        up_open = ~p[:-2, 1:-1]
        l_open = ~p[1:-1, :-2]
        r_open = ~p[1:-1, 2:]
        top = elig & up_open & zone
        lft = elig & l_open & zone
        rgt = elig & r_open & zone
        rim = top | lft | rgt
        rim |= np.roll(top, 1, axis=0) & cloth
        rim |= np.roll(lft, 1, axis=1) & cloth
        rim |= np.roll(rgt, -1, axis=1) & cloth
        rim &= zone
        # round 5 (4.6.3): a 1 px outer rim down both side edges of the cope
        # from the shoulder line to just above the hem, so the outer rim runs
        # the full height of the figure
        ci = getattr(self, "cope_idx", None)
        if ci is not None:
            cope_vis = (owner == ci) & solid
            hy = getattr(self, "hem_y", IH) - 4
            band = (yy >= self.rim_zone) & (yy < hy)
            rim |= cope_vis & (l_open | r_open) & band
        a[rim, :3] = pix.RGB[key]
        return Image.fromarray(a, "RGBA")


# --------------------------------------------------------------------------- fx layer
class FX:
    """A layer of effect masks; masks with outline=True share one Ink ring.
    Masks with hazard=True also get an Ember F3 rim on their inner edge
    (art bible 4.3: enemy projectile or hazard)."""

    def __init__(self):
        self.c = pix.Canvas(IW, IH)
        self.items = []
        self.ticks = []

    def add(self, m, key, outline=True, hazard=False):
        self.items.append((fatten(m), key, outline, hazard))

    def render(self):
        arr = np.zeros((IH, IW, 4), np.uint8)
        union = np.zeros((IH, IW), bool)
        haz = np.zeros((IH, IW), bool)
        for m, k, o, hz in self.items:
            if o:
                union |= m
            if hz:
                haz |= m
        p = np.pad(union, 1)
        ring = ~union & (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
        arr[ring, :3] = pix.RGB["N1"]
        arr[ring, 3] = 255
        for m, k, o, hz in self.items:
            arr[m, :3] = pix.RGB[k]
            arr[m, 3] = 255
        if haz.any():
            q = np.pad(haz, 1)
            edge = haz & ~(q[:-2, 1:-1] & q[2:, 1:-1] & q[1:-1, :-2] & q[1:-1, 2:])
            arr[edge, :3] = pix.RGB["F3"]
        for m in self.ticks:
            q = np.pad(m, 1)
            rg = ~m & (q[:-2, 1:-1] | q[2:, 1:-1] | q[1:-1, :-2] | q[1:-1, 2:]) & (arr[..., 3] == 0)
            arr[rg, :3] = pix.RGB["N1"]
            arr[rg, 3] = 255
            arr[m, :3] = pix.RGB["F3"]
            arr[m, 3] = 255
        return Image.fromarray(arr, "RGBA")


def fatten(m, min_px=4):
    """Round 3 cleanliness: an effect fragment under min_px pixels (a 1 px
    droplet, a ripple dash end) grows into a 2 x 2 cluster."""
    if not m.any():
        return m
    lab, n = ndi.label(m)
    if n == 0:
        return m
    sizes = ndi.sum(m, lab, range(1, n + 1))
    small = np.isin(lab, np.where(sizes < min_px)[0] + 1)
    if not small.any():
        return m
    g = small.copy()
    g[1:] |= small[:-1]
    g[:, 1:] |= g[:, :-1]
    return m | g


def wedge_smear(front: FX, pts, w0, w1):
    """Round 3 smear: a tapered wedge along a curve, thin at the trailing end
    and widest at the leading end, with a Candle core on the leading half."""
    m, curve = tube(front.c, pts, w0, w1)
    front.add(m, "T6", hazard=True)     # round 4: the enemy's swing carries the Ember rim (4.3)
    core, _ = tube(front.c, pts, max(w0 * 0.3, 0.6), max(w1 * 0.45, 1.0))
    n = len(curve)
    lead = front.c.empty()
    for (x, y) in curve[n // 2:]:
        lead |= (front.c.X - x) ** 2 + (front.c.Y - y) ** 2 <= (w1 + 1) ** 2
    front.add(core & lead & m, "N8", outline=False)


def clean_iso(img, keep=("N1", "F3")):
    """Round 3 cleanliness pass on the composited frame: a pixel with no
    same-colour 4-neighbour (and not part of a diagonal 1 px line) takes the commonest colour among its 4-neighbours
    (Ink, transparency and the kept keys are never taken or changed). Run
    until stable (at most 3 passes)."""
    a = np.array(img)
    skipc = {(pix.RGB[k][0] << 16) | (pix.RGB[k][1] << 8) | pix.RGB[k][2] for k in keep}
    for _ in range(3):
        op = a[..., 3] == 255
        code = (a[..., 0].astype(np.int64) << 16) | (a[..., 1].astype(np.int64) << 8) | a[..., 2]
        code[~op] = -1
        p = np.pad(code, 1, constant_values=-1)
        nb = [p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]]
        same = np.zeros(code.shape, bool)
        for q in nb:
            same |= q == code
        cand = op & ~same & ~np.isin(code, list(skipc))
        ys, xs = np.where(cand)
        if not len(ys):
            break
        changed = 0
        H_, W_ = code.shape
        for y, x in zip(ys, xs):
            v0 = int(code[y, x])
            # a 1 px lit line stepping along a diagonal (pipe sides, rims) is
            # thickened into a 4-connected stair rather than lost, so the edge
            # keeps its light against the room (4.5)
            bridged = False
            for dy, dx in ((-1, -1), (-1, 1), (1, -1), (1, 1)):
                yy, xx = y + dy, x + dx
                if not (0 <= yy < H_ and 0 <= xx < W_) or code[yy, xx] != v0:
                    continue
                for by, bx in ((y + dy, x), (y, x + dx)):
                    w = int(code[by, bx])
                    if w >= 0 and w not in skipc:
                        a[by, bx, :3] = ((v0 >> 16) & 255, (v0 >> 8) & 255, v0 & 255)
                        code[by, bx] = v0
                        bridged = True
                        break
                if bridged:
                    break
            if bridged:
                changed += 1
                continue
            cnt = {}
            for q in nb:
                v = int(q[y, x])
                if v >= 0 and v not in skipc:
                    cnt[v] = cnt.get(v, 0) + 1
            if cnt:
                v = max(cnt, key=cnt.get)
                a[y, x, :3] = ((v >> 16) & 255, (v >> 8) & 255, v & 255)
                changed += 1
        if not changed:
            break
    return Image.fromarray(a, "RGBA")


def ticks(fx: FX, x0, x1, y, step=7):
    """Ground telegraph tick marks (4.3): 2 x 3 Ember bars on the waterline."""
    m = fx.c.empty()
    x = x0
    while x <= x1:
        m |= fx.c.rect(int(x), y - 3, int(x) + 2, y)
        x += step
    fx.ticks.append(m)


def _set(m, x, y):
    if 0 <= x < IW and 0 <= y < IH:
        m[int(y), int(x)] = True


def big_glint(fx: FX, x, y, arm=6):
    """Boss tell glint: 8-ray Ember star, Spark core, Candle centre, Ink ring."""
    c = fx.c
    m = c.empty()
    xi, yi = int(x), int(y)
    for dx in range(-1, 2):
        for dy in range(-1, 2):
            _set(m, xi + dx, yi + dy)
    for k in range(2, arm + 1):
        for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            _set(m, xi + sx * k, yi + sy * k)
    for k in range(2, arm - 2):
        for sx, sy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
            _set(m, xi + sx * k, yi + sy * k)
    fx.add(m, "F3")
    core = c.empty()
    for dx, dy in ((0, 0), (1, 0), (0, 1), (-1, 0), (0, -1)):
        _set(core, xi + dx, yi + dy)
    fx.add(core, "F6", outline=False)
    hot = c.empty()
    _set(hot, xi, yi)
    _set(hot, xi + 1, yi)
    fx.add(hot, "N8", outline=False)


def ring(c, cx, cy, rx, ry, w=1.2):
    return c.ellipse(cx, cy, rx, ry) & ~c.ellipse(cx, cy, max(rx - w, 0.1), max(ry - w, 0.1))


RUNES_SMALL = [
    [(0, 0), (0, 1), (0, 2), (0, 3), (1, 1), (2, 0)],
    [(0, 0), (1, 0), (2, 0), (1, 1), (1, 2), (0, 3), (2, 3)],
    [(0, 0), (0, 1), (1, 2), (2, 1), (2, 0), (1, 3)],
    [(1, 0), (0, 1), (2, 1), (1, 2), (1, 3)],
    [(0, 0), (2, 0), (1, 1), (1, 2), (0, 3), (1, 3), (2, 3)],
    [(0, 0), (1, 0), (0, 1), (0, 2), (1, 2), (2, 2), (2, 3)],
]

RUNES = [  # sung marks, not letters: notes, a rest, a fermata, a bell
    ["...#.", "...##", "...#.", "...#.", ".###.", "####.", ".##.."],
    ["#####", "#...#", "#...#", "#...#", "#...#", "##.##", "##.##"],
    [".#...", "..#..", ".#...", "#....", ".#...", "..#..", ".#..."],
    [".###.", "#...#", "#.#.#", ".....", ".###.", ".....", "....."],
    ["..#..", ".###.", ".###.", ".###.", "#####", ".....", "..#.."],
    ["...#.", "...#.", "...#.", ".###.", "#####", "####.", ".##.."],
]


def rune(m, x, y, k, small=False):
    """A sung mark; strokes are 2 px wide across (round 3) so a diagonal
    stroke is one connected cluster."""
    if small:
        for dx, dy in RUNES_SMALL[k % len(RUNES_SMALL)]:
            _set(m, int(x) - 1 + dx, int(y) - 2 + dy)
            _set(m, int(x) + dx, int(y) - 2 + dy)
        return
    g = RUNES[k % len(RUNES)]
    for dy, row in enumerate(g):
        for dx, ch in enumerate(row):
            if ch == "#":
                _set(m, int(x) - 2 + dx, int(y) - 3 + dy)
                _set(m, int(x) - 1 + dx, int(y) - 3 + dy)


def rune_circle(back: FX, cx, cy, rx, ry, frac, phase=0.0, n=14, glow=False):
    """Final Verse: a ring of runes building clockwise from the top."""
    c = back.c
    ang = (np.degrees(np.arctan2(c.Y - cy, c.X - cx)) + 90.0) % 360.0
    sweep = ang <= 360.0 * frac
    back.add(ring(c, cx, cy, rx, ry, 2.2) & sweep, "T5", outline=False)   # backdrop light, no Ink ring
    back.add(ring(c, cx, cy, rx - 0.9, ry - 0.9, 1.0) & sweep, "T6", outline=False)
    inner = ring(c, cx, cy, rx - 12, ry - 12, 1.7) & sweep & ((np.floor(ang / 6) % 2) == 0)
    back.add(inner, "T5", outline=False)
    gl = c.empty()
    for i in range(n):
        a = i / n
        if a > frac:
            break
        th = math.radians(a * 360.0 - 90.0 + phase)
        rune(gl, cx + math.cos(th) * (rx - 6.5), cy + math.sin(th) * (ry - 6.5), i)
    back.add(gl, "N8" if glow else "C6")


def halo(back: FX, cx, cy, r, phase):
    c = back.c
    ang = (np.degrees(np.arctan2(c.Y - cy, c.X - cx)) + phase) % 360.0
    back.add(ring(c, cx, cy, r, r, 1.8) & ((np.floor(ang / 15) % 3) != 0), "T4", outline=False)
    gl = c.empty()
    for i in range(6):
        th = math.radians(i * 60 + phase)
        rune(gl, cx + math.cos(th) * r, cy + math.sin(th) * r, i + 2, small=True)
    back.add(gl, "T6", outline=False)


def pool(back: FX, hem, x0, x1, hover=0.0, phase=0.0):
    """Round 5: the water he wades in. A shallow dark pool (T3) whose top edge
    passes behind the hem and whose front lip (T4) curves under it, so every
    column of the hem meets water; T4 foam gathers where the hem's points dip.
    When he hovers (idle_p3, tells) the pool stays on the water and the gap is meant."""
    c = back.c
    cx = (x0 + x1) / 2
    rx = (x1 - x0) / 2 + 3
    # the pool's front lip swells and falls with the ripples (a travelling 1 px wave)
    ry = 4.2 + 0.8 * math.sin(phase * 2 * math.pi)
    dxn = np.clip((c.X - cx) / rx, -1.0, 1.0)
    lipy = POOL_Y + ry * np.sqrt(1.0 - dxn ** 2) + 1.2 * np.sin(phase * 2 * math.pi + (c.X - cx) * 0.16)
    m = (np.abs(c.X - cx) <= rx) & (c.Y >= POOL_Y - ry * np.sqrt(1.0 - dxn ** 2)) & (c.Y <= lipy)
    # fill up behind the hem so no column shows a gap between hem and water
    if hover <= 0.5:
        hs = sorted(hem)
        xs = np.arange(int(math.floor(hs[0][0])) - 3, int(math.ceil(hs[-1][0])) + 4)
        ys = np.interp(xs, [q[0] for q in hs], [q[1] for q in hs])
        for xi, yb in zip(xs, ys):
            if 0 <= xi < IW:
                m[max(int(yb) - 2, 0):POOL_Y + 2, xi] = True
    back.add(m, "T3", outline=False)
    lip = m & ~np.roll(m, -1, axis=0) & (c.Y >= POOL_Y)
    lip |= np.roll(lip, -1, axis=0) & m
    back.add(lip, "T4", outline=False)
    foam = c.empty()
    for i, q in enumerate(hem):
        if i % 4 == 2:
            xi, yi = int(round(q[0])), int(round(q[1]))
            foam |= c.rect(xi - 1, yi, xi + 2, yi + 2)
    back.add(foam & m, "T4", outline=False)


def ripples(back: FX, cx, y, phase, width=56, n=2, key="T5"):
    c = back.c
    for k in range(n):
        s = ((phase + k / n) % 1.0)
        rx = width * (0.75 + 0.55 * s)
        ry = 2.0 + 2.0 * s
        r = ring(c, cx, y, rx, ry, 1.7) & (c.Y >= y - 0.5)   # round 5: 1.7 px so the ring stays one unbroken line
        back.add(r, key if s < 0.6 else "T4", outline=False)
        crest = r & (np.abs(c.X - cx) > rx * 0.55) & (np.abs(c.X - cx) < rx * 0.8)
        back.add(crest, "C6", outline=False)


def wake(back: FX, x, y, phase):
    """A V of 2 px ripple clusters left behind on the trailing side."""
    c = back.c
    m = c.empty()
    for k in range(4):
        d = 10 + k * 11 + phase * 11
        for sgn in (-1, 1):
            xx, yy = x - d, y + sgn * (0.8 + d * 0.06)
            m |= c.rect(int(xx) - 2, int(yy), int(xx) + 2, int(yy) + 2) if sgn > 0 else c.rect(int(xx) - 1, int(yy), int(xx) + 2, int(yy) + 2)
    back.add(m & (c.Y < IH - 1), "C6", outline=False)


def plain_splash(front: FX, x, y, size, phase=0.0):
    """Room water (no hazard): the baton landing in death, foam and drops."""
    c = front.c
    body = c.ellipse(x, y - 1, size * 1.1, 2.5)
    for k in range(5):
        th = math.radians(-160 + k * 35 + phase * 12)
        d = size * (0.8 + 0.2 * (k % 2))
        body |= c.ellipse(x + math.cos(th) * d, y + math.sin(th) * d * 1.2 - size * 0.3, 1.6, 2.0)
    body |= c.poly([(x - 2, y), (x - 1, y - size * 1.3), (x + 2, y - size * 1.1), (x + 3, y)])
    front.add(body, "T5")
    front.add(body & (c.Y > y - 3), "C6", outline=False)


def hazard_splash(front: FX, x, y, half, height, phase=0.0):
    """Crescendo slam crown: a jagged ring of water spikes at least 40 px wide,
    with an Ember rim and ticks (4.3)."""
    c = front.c
    body = c.ellipse(x, y - 2, half, 4.0)
    nsp = 9
    for k in range(nsp):
        u = k / (nsp - 1)
        bx = x - half * 0.92 + u * half * 1.84
        lean = (u - 0.5) * 2.0
        hk = height * (0.55 + 0.45 * math.sin(math.pi * u)) * (0.8 + 0.2 * ((k * 3 + int(phase)) % 3) / 2)
        tx = bx + lean * hk * 0.55
        ww = 3.0 + 1.5 * math.sin(math.pi * u)
        body |= c.poly([(bx - ww, y - 1), (bx + ww, y - 1), (tx, y - 1 - hk)])
    drops = c.empty()
    for k in range(6):
        sgn = -1 if k % 2 else 1
        dx = sgn * (half * (0.5 + 0.12 * k) + phase * 3)
        dy = height * (0.7 + 0.1 * k) + phase * 2
        drops |= c.poly([(x + dx - 2, y - dy + 2), (x + dx + 2, y - dy + 2), (x + dx + sgn * 2, y - dy - 3)])
    front.add(body, "T4", hazard=True)
    front.add(body & (c.Y < y - height * 0.45), "T5", outline=False)
    front.add(body & (c.Y > y - 4), "C6", outline=False)
    front.add(drops, "T5", hazard=True)
    ticks(front, x - half - 10, x - half - 3, y + 2)
    ticks(front, x + half + 3, x + half + 10, y + 2)


def hazard_wave(front: FX, x, y, h, w):
    """Baton wave crest moving right: a sloped back, a serrated leading crest
    with four tips, Ember rim (4.3)."""
    c = front.c
    pts = [(x - w * 0.5, y), (x - w * 0.25, y - h * 0.45), (x - w * 0.02, y - h * 0.78)]
    for k in range(4):  # serrated crest, tips leaning forward
        u = k / 3
        bx = x + w * (0.02 + 0.36 * u)
        by = y - h * (0.82 + 0.18 * math.sin(math.pi * (0.3 + 0.6 * u)))
        pts += [(bx + w * 0.11, by - h * 0.12), (bx + w * 0.06, by + h * 0.06)]
    pts += [(x + w * 0.5, y - h * 0.5), (x + w * 0.38, y - h * 0.3), (x + w * 0.5, y)]
    body = c.poly(pts)
    front.add(body, "T4", hazard=True)
    front.add(body & (c.Y < y - h * 0.55), "T5", outline=False)
    front.add(body & (c.Y > y - 3), "C6", outline=False)
    ticks(front, x - w * 0.5 - 2, x - w * 0.5 + 6, y + 2, step=6)


def hazard_geyser(front: FX, x0, h, phase=0.0):
    """Undertow geyser: a column with a spiked crown, Ember rim and ticks."""
    c = front.c
    if h <= 0:
        return
    top = 254 - h
    sway = math.sin(phase) * 2
    pts = [(x0 - 6, 254), (x0 - 5 + sway, top + 8)]
    for k in range(4):
        u = k / 3
        tx = x0 - 7 + sway + u * 14
        pts += [(tx - 1.5, top + 6), (tx + (u - 0.5) * 4, top - 4 - 3 * math.sin(math.pi * u + phase))]
    pts += [(x0 + 7 + sway, top + 6), (x0 + 5 + sway, top + 8), (x0 + 6, 254)]
    body = c.poly(pts) | c.ellipse(x0, 252, 12, 2.5)
    front.add(body, "T4", hazard=True)
    front.add(body & (c.X < x0 + sway - 1) & (c.X > x0 + sway - 4) & (c.Y > top + 8), "C6", outline=False)
    front.add(body & (c.Y < top + 8), "T5", outline=False)
    ticks(front, x0 - 16, x0 - 14, 255)
    ticks(front, x0 + 14, x0 + 16, 255)


def light(front: FX, x, y, r=2.0):
    c = front.c
    front.add(c.ellipse(x, y, r, r * 1.2) | c.ellipse(x, y + r * 0.9, r * 0.5, r * 0.9), "T6")
    front.add(c.ellipse(x, y, max(r - 1.0, 0.7), max(r - 1.0, 0.7)), "N8", outline=False)


def flat_smear(front: FX, x0, x1, y, th):
    """Baton-wave smear: a flat horizontal sweep at chest height, thickest at
    the leading end (no crescent)."""
    c = front.c
    m = c.poly([(x0, y), (x0 + (x1 - x0) * 0.4, y - th * 0.35), (x1 - 4, y - th * 0.6), (x1, y),
                (x1 - 4, y + th * 0.45), (x0 + (x1 - x0) * 0.4, y + th * 0.2)])
    front.add(m, "T6", hazard=True)
    front.add(m & (c.X > x0 + (x1 - x0) * 0.45) & (np.abs(c.Y - y) < th * 0.25), "N8", outline=False)


# --------------------------------------------------------------------------- figure
def make_P(p):
    dx, dy = p.get("dx", 0.0), p.get("dy", 0.0)
    hdy = p.get("hdy", 0.3 * dy)
    hdx = p.get("hdx", 0.0)
    lean, hunch, kneel = p.get("lean", 0.0), p.get("hunch", 0.0), p.get("kneel", 0.0)
    hover, sink = p.get("hover", 0.0), p.get("sink", 0.0)

    def P(x, y):
        if y <= HIP:
            yk = y + kneel
            g = 0.0
        else:
            yk = HEM - (HEM - y) * (HEM - HIP - kneel) / (HEM - HIP)
            g = (y - HIP) / (HEM - HIP)
        xh = x
        if y < HIP:
            a = HIP - y
            xh = x + hunch * a * 0.17
            yk = yk + hunch * a * 0.10
        w = 1.0 - g
        lift = dy * w + hdy * g
        q = pix.rot((xh + dx + hdx * g ** 1.3, yk), (CX + dx, HIP + kneel), lean * w)
        return (q[0], q[1] + lift - hover + sink + GROUND)
    return P


def arm_points(sh, target, a=28.0, b=28.0, bend=1.0):
    vx, vy = target[0] - sh[0], target[1] - sh[1]
    d = math.hypot(vx, vy)
    mx = a + b - 1.5
    if d > mx:
        target = (sh[0] + vx / d * mx, sh[1] + vy / d * mx)
    el = ik(sh, target, a, b, bend=bend)
    return el, target


def hand_mask(c, wr, hd, spread=0.6, curl=0.0, size=1.0):
    """Round 5 gaunt hand, built from chunky clusters so it reads at 1x: a
    palm past the wrist along hd, three 2 to 3 px fingers fanned wide enough
    for an Ink gap between their tips, and a thumb."""
    L = math.hypot(*hd) or 1
    ux, uy = hd[0] / L, hd[1] / L
    pc = (wr[0] + ux * 3.2 * size, wr[1] + uy * 3.2 * size)
    m = c.ellipse(pc[0], pc[1], 3.2 * size, 2.9 * size)
    base = math.atan2(uy, ux)
    fan = max(spread, 0.5) * 0.55
    for k in range(3):
        th = base + (k - 1) * fan + curl * 0.9
        ln = (8.0 - abs(k - 1) * 1.5) * size * (1 - 0.45 * curl)
        tip = (pc[0] + math.cos(th) * ln, pc[1] + math.sin(th) * ln)
        m |= c.capsule(pc, tip, 1.35, 1.1)
        if curl > 0.3:
            th2 = th + curl * 1.4
            m |= c.capsule(tip, (tip[0] + math.cos(th2) * 3, tip[1] + math.sin(th2) * 3), 1.1, 1.0)
    th = base - 1.35
    m |= c.capsule(pc, (pc[0] + math.cos(th) * 5 * size, pc[1] + math.sin(th) * 5 * size), 1.3, 1.1)
    return m


def _down(dx, dy):
    """Unit normal of direction (dx, dy) that points to the hanging (lower) side."""
    nx, ny = -dy, dx
    if ny < 0 or (abs(ny) < 0.2 and nx > 0):
        nx, ny = -nx, -ny
    return nx, ny


def _seg_side(c, p0, p1, r0, r1):
    """Signed distance towards the hanging side of segment p0-p1, as a share
    of the segment's local radius (tapering from r0 to r1)."""
    vx, vy = p1[0] - p0[0], p1[1] - p0[1]
    L = math.hypot(vx, vy) or 1.0
    ux, uy = vx / L, vy / L
    nx, ny = _down(ux, uy)
    t = np.clip(((c.X - p0[0]) * ux + (c.Y - p0[1]) * uy) / L, 0.0, 1.0)
    rr = r0 + (r1 - r0) * t
    return ((c.X - p0[0]) * nx + (c.Y - p0[1]) * ny) / np.maximum(rr, 0.8)


def sleeve_mask(c, sh, el, wr, hang, r=(7.0, 6.5, 4.5), lag=(0.0, 0.0)):
    """Round 5 sleeve, three readable parts at 1x: an upper arm tapering from
    the shoulder to the elbow, a cloth point that breaks the outline on the
    outer elbow, a narrow forearm, and a bell cuff that flares to more than
    twice the forearm's width at the wrist and hangs a heavy lower lip below
    it. The cuff's hanging point trails the hand by `lag`.
    Returns a dict of masks: sleeve, elbow crease, cuff mouth, and the
    underside shadow in two steps (T3 then T2) along the hanging side."""
    ax, ay = el[0] - sh[0], el[1] - sh[1]
    La = math.hypot(ax, ay) or 1.0
    ax, ay = ax / La, ay / La
    ux, uy = wr[0] - el[0], wr[1] - el[1]
    L = math.hypot(ux, uy) or 1.0
    ux, uy = ux / L, uy / L
    nx, ny = _down(ux, uy)
    r_sh = r[0]
    r_el = r[1] * 0.64                          # the upper arm tapers into the elbow
    r_fa = r[2] * 0.78                          # narrow forearm
    upper = c.capsule(sh, el, r_sh, r_el)
    cs = (wr[0] - ux * 10, wr[1] - uy * 10)     # where the bell starts
    fore = c.capsule(el, cs, r_el, r_fa)
    m = upper | fore
    # elbow break: a cloth point on the outer side of the bend
    ox, oy = ax - ux, ay - uy
    Lo = math.hypot(ox, oy)
    if Lo > 0.25:
        ox, oy = ox / Lo, oy / Lo
        px_, py_ = -oy, ox
        m |= c.poly([(el[0] + px_ * 3.6, el[1] + py_ * 3.6), (el[0] + ox * (r_el + 4.2), el[1] + oy * (r_el + 4.2)),
                     (el[0] - px_ * 3.6, el[1] - py_ * 3.6)])
    # bell cuff: a trumpet that opens to about 2.5 times the forearm's width at
    # the wrist (both sides, so it reads as a bell at 1x); on a level forearm
    # the heavy lower lip also droops under gravity
    bw_up = r_fa + 5.6
    bw_dn = r_fa + 6.6
    level = abs(ux)                              # 1 for a level forearm, 0 for a hanging one
    hl = bw_dn + (2.0 + max(hang[1], 0.0) * 0.12) * level
    mouth_up = (wr[0] - nx * bw_up + ux * 1.0, wr[1] - ny * bw_up + uy * 1.0)
    mouth_dn = (wr[0] + nx * bw_dn + ux * 1.0, wr[1] + ny * bw_dn + uy * 1.0)
    tip = (wr[0] + nx * hl + lag[0] + hang[0] * 0.4 * level, wr[1] + ny * hl + 3.0 * level + lag[1])
    mid_up = (cs[0] * 0.45 + wr[0] * 0.55 - nx * (r_fa + 1.6), cs[1] * 0.45 + wr[1] * 0.55 - ny * (r_fa + 1.6))
    mid_dn = (cs[0] * 0.45 + wr[0] * 0.55 + nx * (r_fa + 2.2), cs[1] * 0.45 + wr[1] * 0.55 + ny * (r_fa + 2.2))
    bell = c.poly([(cs[0] - nx * r_fa, cs[1] - ny * r_fa), mid_up, mouth_up, mouth_dn, tip, mid_dn,
                   (cs[0] + nx * r_fa, cs[1] + ny * r_fa)])
    bell |= c.ellipse(tip[0] - nx * 1.2, tip[1] - ny * 1.2, 2.2, 2.2)   # weighted, rounded hanging point
    m |= bell
    # crease across the inside of the elbow
    a0 = (el[0] + nx * r_el * 0.9 - ux * 1.5, el[1] + ny * r_el * 0.9 - uy * 1.5)
    a1 = (el[0] + ux * 3.0, el[1] + uy * 3.0)
    fold = c.line(a0, a1, 1.3) & m
    mouth = c.poly([mouth_up, (mouth_up[0] + ux * 2.2, mouth_up[1] + uy * 2.2),
                    (mouth_dn[0] + ux * 2.2, mouth_dn[1] + uy * 2.2), mouth_dn]) & m
    q = np.pad(m, 1)
    inner = m & q[:-2, 1:-1] & q[2:, 1:-1] & q[1:-1, :-2] & q[1:-1, 2:]
    # underside shadow: T3 on the hanging half of each part, T2 on its outer third
    s_up = _seg_side(c, sh, el, r_sh, r_el)
    s_fa = _seg_side(c, el, cs, r_el, r_fa)
    s_bl = ((c.X - wr[0]) * nx + (c.Y - wr[1]) * ny) / bw_dn
    near_up = upper & ~fore & ~bell
    near_fa = fore & ~bell
    t3 = (near_up & (s_up > 0.12)) | (near_fa & (s_fa > 0.05)) | (bell & (s_bl > 0.15))
    t2 = (near_up & (s_up > 0.58)) | (near_fa & (s_fa > 0.5)) | (bell & (s_bl > 0.62))
    return dict(m=m, fold=fold & inner, mouth=mouth & inner, t3=t3 & m & ~mouth, t2=t2 & m & ~mouth)


def shade_open_hand(c, deco, m, wr, hd, size):
    """Round 5 open hand: N6 on the fingers' and palm's under side, a 2 px N8
    highlight on the top knuckle."""
    L = math.hypot(*hd) or 1.0
    ux, uy = hd[0] / L, hd[1] / L
    pc = (wr[0] + ux * 3.2 * size, wr[1] + uy * 3.2 * size)
    down = _down(ux, uy)
    sh_, hl = hand_shade(c, m, pc, down, (ux, uy), knuckle=2.6 * size)
    deco(sh_, "N6")
    deco(hl, "N8")


def hand_shade(c, mask, pc, down, along, knuckle=2.0):
    """Round 5 bone hand: the side away from the top key in N6, and a 2 px N8
    highlight on the leading knuckle (and a second on the next knuckle back)."""
    s = (c.X - pc[0]) * down[0] + (c.Y - pc[1]) * down[1]
    shadow = mask & (s > 0.9)
    hl = c.empty()
    for k, back in ((0, 0.0), (1, 3.0)):
        kx = pc[0] + along[0] * (knuckle - back) - down[0] * 1.6
        ky = pc[1] + along[1] * (knuckle - back) - down[1] * 1.6
        x0, y0 = int(round(kx)), int(round(ky))
        # a 2 px run across the knuckle, laid along the hand's main axis
        x1, y1 = (x0 + 1, y0) if abs(along[0]) >= abs(along[1]) else (x0, y0 + 1)
        for (xx, yy) in ((x0, y0), (x1, y1)):
            _set(hl, xx, yy)
    hl &= mask & ~shadow
    return shadow, hl


# round 4: pipe axes snap to pixel-friendly slopes (run lengths 1:8 to 1:1),
# so their Ink edges step in even runs (8.2)
_SLOPES = (0.0, 1 / 8, 1 / 6, 1 / 4, 1 / 3, 1 / 2, 2 / 3, 1.0)
_FRIENDLY = sorted({s * math.degrees(math.atan(v)) for v in _SLOPES for s in (1, -1)})


def snap_angle(a):
    """Nearest pixel-friendly angle from the vertical (degrees)."""
    base = ((a + 90.0) % 180.0) - 90.0
    best = min(_FRIENDLY, key=lambda f: abs(f - base))
    return a + (best - base)


def pipe_geom(c, b, ang_deg, ln, wd):
    """One organ pipe from base b: masks for the body, the metal tones, the
    cut mouth with its lips and the open top."""
    a = math.radians(ang_deg - 90)
    ux, uy = math.cos(a), math.sin(a)
    nx, ny = -uy, ux
    hw = wd / 2
    fl = 7.0
    tp = (b[0] + ux * ln, b[1] + uy * ln)
    fb = (b[0] + ux * fl, b[1] + uy * fl)
    body = c.poly([(b[0] - nx * 1.6, b[1] - ny * 1.6), (b[0] + nx * 1.6, b[1] + ny * 1.6),
                   (fb[0] + nx * hw, fb[1] + ny * hw), (tp[0] + nx * hw, tp[1] + ny * hw),
                   (tp[0] - nx * hw, tp[1] - ny * hw), (fb[0] - nx * hw, fb[1] - ny * hw)])
    s = ((c.X - b[0]) * nx + (c.Y - b[1]) * ny) / hw
    t = (c.X - b[0]) * ux + (c.Y - b[1]) * uy
    tones = {
        "N7": body & (s >= -0.45) & (s < -0.12) & (t > fl - 1),
        "N3": body & (s > 0.35) & (s <= 0.72),
        "N6": body & (s > 0.72) | (body & (s < -0.45)),   # lit side and reflected light on the shadow edge
    }
    mo = max(fl + 4.0, ln * 0.5)
    mouth = body & (np.abs(s) < 0.55) & (t > mo) & (t < mo + 3.2)
    upper = body & (np.abs(s) < 0.62) & (t >= mo + 3.2) & (t < mo + 5.0 - np.abs(s) * 2.6)
    lower = body & (np.abs(s) < 0.62) & (t > mo - 1.6) & (t <= mo)
    top = body & (t > ln - 2.6)
    opening = body & (t > ln - 1.6) & (np.abs(s) < 0.75)
    return body, tones, mouth, upper, lower, top, opening


def draw_pipes(f: Fr, add, P, p, lean, tilt, clip=None):
    c = f.c
    rock = p.get("rock", 0.0)
    rock_t = p.get("rock_t", 0.0)
    tipped = p.get("pipe_tip", {})
    off = p.get("pipes_off", ())
    fan = p.get("fan", 0.0)
    masks = []
    for k, (xo, ang, ln, wd) in enumerate(PIPES):
        if k in off:
            continue
        rank = 3 - abs(k - 3)               # 0 = outermost
        sgn = (ang > 0) - (ang < 0)
        r = rock * sgn * math.sin(rock_t - rank * 0.75)
        tip_extra = tipped.get(k, 0.0) * (sgn or 1)
        b = P(178 + xo, 140)
        b = (round(b[0] + p.get("pipe_dx", 0.0)), round(b[1] + p.get("pipe_dy", 0.0)))
        A = snap_angle(ang * (1 + 0.25 * fan) + lean * 0.9 + tilt * 0.3 + r + tip_extra)
        masks.append(pipe_geom(c, b, A, ln, wd))
    union = c.empty()
    for g in masks:
        union |= g[0]
    if not union.any():
        return
    add(union, PIPE, shadow=0, rim=False)
    f.bg_parts.add(len(f.parts) - 1)
    for body, tones, mouth, upper, lower, top, opening in masks:
        for key, m in tones.items():
            f.deco_on(m, PIPE_KEY[key])
        f.deco_on(top, "C5")
        f.deco_on(upper, "C3")
        f.deco_on(lower, "C6")
        f.deco_on(mouth, "C1")
        f.deco_on(opening, "C2")


def draw(p, flash=False):
    """One frame: the figure between a back and a front effects layer, cropped to the cell."""
    f = Fr()
    c = f.c
    back, front = FX(), FX()
    P = make_P(p)
    t = p.get("t", 0.0)
    drift = p.get("drift", 1.0)
    lift = p.get("lift", 0.0)      # hair and weed float upward
    clift = p.get("clift", 0.0)    # sleeves and hem billow upward
    drag = p.get("drag", 0.0)
    flare = p.get("flare", 0.0)
    fl_l = flare + p.get("flare_l", 0.0)
    fl_r = flare + p.get("flare_r", 0.0)
    lean = p.get("lean", 0.0)
    tilt = p.get("tilt", 0.0)
    mouth = p.get("mouth", 0.6)
    eyes = p.get("eyes", 1)
    wl = p.get("water", None)
    clip = (c.Y < wl) if wl is not None else None
    kt = p.get("kt", t)            # kelp phase (lags the body)

    def add(m, mat, **kw):
        if clip is not None:
            m = m & clip
        return f.add(m, mat, **kw)

    def deco(m, key):
        if clip is not None:
            m = m & clip
        f.deco_on(m, key)

    hx, hy = P(182, 113)
    hrot = lean + tilt

    def R(ox, oy):
        return pix.rot((hx + ox, hy + oy), (hx, hy), hrot)

    # -- organ-pipe crown
    draw_pipes(f, add, P, p, lean, tilt)

    # -- rear arm and sleeve
    sr = P(162, 140)
    el_r, hr = arm_points(sr, P(*p.get("hr", (140, 175))), bend=p.get("bend_r", -1.0))
    hd_r = (hr[0] - el_r[0], hr[1] - el_r[1])
    Lr = math.hypot(*hd_r) or 1
    wr_r = (hr[0] - hd_r[0] / Lr * 4, hr[1] - hd_r[1] / Lr * 4)
    sw = math.sin(kt + 1.0) * drift
    hang_r = (sw * 3 - drag * 8 - clift * 5, 20 * (1 - 1.5 * clift) + 2)
    lr = p.get("lag_r", (0.0, 0.0))
    sm = sleeve_mask(c, sr, el_r, wr_r, hang_r, lag=(lr[0], lr[1] - clift * 8))
    arms_m = add(sm["m"], SLEEVE, rim="all").copy()
    under_all = sm["t2"] & ~sm["mouth"]
    deco(sm["t3"], "T3")
    deco(sm["t2"], "T2")
    deco(sm["fold"], "T2")
    deco(sm["mouth"], "T1")
    hm_r = add(hand_mask(c, wr_r, hd_r, spread=p.get("spread_r", 0.8), curl=p.get("curl_r", 0.0), size=1.3), HAND,
               shadow=0)
    shade_open_hand(c, deco, hm_r, wr_r, hd_r, 1.3)

    # -- cope body
    top = [P(150, 141), P(160, 134), P(172, 129), P(190, 129), P(200, 134), P(208, 142)]
    fside = [P(206, 152), P(207, 168), P(210 + fl_r * 0.15, HIP)]
    n = 30
    hem = []
    rc, ra = p.get("hripple", (0.5, 0.0))
    for i in range(n + 1):
        u = i / n
        x = (226 + fl_r) + ((124 - fl_l) - (226 + fl_r)) * u
        x -= drag * (2 + 8 * u)
        rag = 0.0
        for (uc, dep, wd) in DRIPS:            # uneven dripping points, pointed tips
            rag = max(rag, dep * max(0.0, 1.0 - abs(u - uc - 0.015 * math.sin(kt)) / wd) ** 1.6)
        rag -= 1.6
        wv = drift * 1.0 * math.sin(kt + u * 5.0)
        up = clift * (6 + 5 * math.sin(t + i * 1.3))
        dip = ra * math.exp(-((u - rc) / 0.16) ** 2)
        hem.append(P(x, HEM + rag + wv - up - dip - 1))
    bside = [P(142 - drag * 2 - fl_l * 0.15, HIP), P(146, 166), P(148, 150)]
    cope_poly = c.poly(top + fside + hem + bside)
    cope = add(cope_poly, COPE, rim="all")
    f.cope_idx = len(f.parts) - 1
    f.hem_y = max(q[1] for q in hem)

    lfront = lambda y: 180 - (y - 130) * 0.08
    rfront = lambda y: 193 + (y - 130) * 0.20
    # round 4: one undyed linen alb from the collar to the hem (the separate
    # cassock is gone: 4 materials, 5.4), lit from the top: N6 chest, N5 body,
    # N4 lower third and cast shadows under the hood, the arms and the cope edge
    robe_pts = [P(lfront(130) + 1, 130), P(rfront(130) - 1, 130), P(rfront(HEM) - drag * 4, HEM - 1),
                P(lfront(HEM) - drag * 4, HEM - 1)]
    surp = add(c.poly(robe_pts) & cope_poly, LINEN, shadow=5)
    # the cope's left front edge casts a wedge of shadow down the linen
    dshadow = c.poly([P(lfront(130), 130), P(lfront(130) + 4, 130), P(lfront(HEM) + 9 - drag * 4, HEM),
                      P(lfront(HEM) - drag * 4, HEM)])
    f.deco_on(dshadow & surp, "N4")
    # one long centre fold: a tapered N4 crease, a 2 px N6 ridge on its upper half
    # and a short N7 highlight where the chest turns to the light
    fx_ = 188 + drift * 0.6 * math.sin(kt)
    fold_pts = [P(187, 148), P(fx_ + 1.0, 176), P(fx_ + 1.5, 196)]
    crease = tube(c, fold_pts, 0.8, 1.2)[0]
    f.deco_on(crease & surp, "N4")
    # round 5: below the knee the centre fold splits into two shaped wedges
    # that follow the drape and widen to the hem (no parallel strips)
    sway = drift * 0.8 * math.sin(kt + 0.6)
    # (start y, mid x shift, hem x shift, end radius, ridge): one broad fold
    # sweeping to the left drip, one short narrow fold low on the right
    for (y0, x1, hx1, r1, ridge) in ((192, -3.0, -8.0, 3.8, True), (220, 5.5, 8.5, 1.6, False)):
        x0 = fx_ + 1.5 if y0 < 200 else fx_ + 4.5
        wpts = [P(x0, y0), P(x0 + x1 * 0.6 + sway * 0.5, (y0 + HEM) / 2), P(fx_ + 1.5 + hx1 + sway, HEM - 2)]
        wedge = tube(c, wpts, 0.6, r1)[0]
        crease |= wedge
        f.deco_on(wedge & surp, "N4")
        if ridge:
            # the fold's lit lip: a short 2 px N6 ridge on its right, where the top key reaches
            rpts = [(q[0] + 2.4 + 1.2 * i, q[1]) for i, q in enumerate(wpts[:2])]
            rg = tube(c, rpts, 0.9, 1.0)[0] & surp & ~wedge & (c.Y < wpts[1][1])
            f.deco_on(rg, "N6")
    # lit chest: an N6 block from 4 rows under the collar (the collar's cast
    # shadow) down to the chest line, set by height so no column-top stripe forms
    cb = P(176, 136)[1] + 2
    chest = surp & (c.Y > cb + 4) & (c.Y < P(186, 156)[1])
    f.deco_on(chest & ~dshadow & ~crease, "N6")
    ridge = tube(c, [(q[0] - 2.8, q[1]) for q in fold_pts[:2]], 1.2, 1.0)[0]
    f.deco_on(ridge & surp & ~crease & ~dshadow, "N6")
    hl_ = c.capsule(P(184, 145), P(184.5, 152), 1.0, 0.8)
    f.deco_on(hl_ & surp & ~crease & ~dshadow, "N7")
    bands = c.line(P(lfront(129), 129), P(lfront(HEM) - drag * 4, HEM), 4.4) | \
        c.line(P(rfront(129), 129), P(rfront(HEM) - drag * 4, HEM), 4.4)
    add(bands & cope_poly, BAND, shadow=0)

    # round 4 cope folds: two or three tapered folds per panel at uneven
    # spacing, each a T3 wedge widening into the drip point it hangs from, a
    # T2 crease only on its lower, widest part and a T5 ridge only where the
    # top key reaches it; flat value blocks carry the rest (as the Warden)
    # (x0, y0, hem index, bow, start radius, end radius, reach)
    # round 5: widths vary from a broad 9 px trough to a 2 px pleat, so the
    # panels stop reading as flat fills
    folds_spec = ((149, 149, 26, -3, 1.0, 4.6, 1.0),     # back panel: broad trough to the far drip
                  (163, 146, 19, 2, 0.9, 1.8, 1.0),      # back panel: narrow fold to the near drip
                  (171, 184, 22, 1, 0.9, 1.2, 0.78),     # back panel: short knee pleat
                  (205, 150, 4, 2, 1.0, 3.6, 1.0),       # front panel: broad fold
                  (216, 196, 1, 1, 0.9, 1.4, 0.85))      # front panel: short low pleat
    keep = cope & ~bands & ~surp
    for (x0, y0, hi_, bow, r0, r1, reach) in folds_spec:
        a0 = P(x0, y0)
        a1 = (hem[hi_][0], hem[hi_][1] - 2)
        a1 = (a0[0] + (a1[0] - a0[0]) * reach, a0[1] + (a1[1] - a0[1]) * reach)
        mid = ((a0[0] + a1[0]) / 2 + bow, (a0[1] + a1[1]) / 2)
        pts = [a0, mid, a1]
        wedge = tube(c, pts, r0, r1)[0]
        deco(wedge & keep, "T3")
        lo = [mid, ((mid[0] + a1[0]) / 2 + 0.6, (mid[1] + a1[1]) / 2), a1]
        crease = tube(c, [(q[0] + 0.8, q[1]) for q in lo], 0.7, 1.1 if reach < 1 else 1.3)[0]
        deco(crease & wedge & keep, "T2")
        if reach >= 1.0 and r1 >= 2.0:          # round 5: only the broad folds carry a lit ridge
            up = [(a0[0] - 2.4, a0[1] + 2), ((a0[0] + mid[0]) / 2 - 2.9, (a0[1] + mid[1]) / 2)]
            ridge = tube(c, up, 1.1, 1.0)[0]
            deco(ridge & keep & ~wedge, "T5")

    # -- standing collar
    base_y = P(176, 136)[1] + 2
    lb, rb = R(-19, 20), R(13, 22)
    lm, rm = R(-20, -6), R(14, -7)
    outer = c.poly([lb, lm, R(-15, -16), R(-3, -22), R(8, -16), rm, rb])
    inner = c.poly([R(-14, 22), R(-15, -4), R(-10, -13), R(-3, -17), R(4, -13), R(9, -5), R(9, 22)])
    # round 5: the collar and its lining open in a short V under the chin, so
    # the linen shows there with the mask's chin casting an N4 shadow on it
    chin = R(4.0, 14.0 + mouth * 0.65)
    vneck = c.poly([(chin[0] - 5.5, chin[1] + 1.5), (chin[0] + 5.0, chin[1] + 1.5), (chin[0] + 0.5, base_y + 1)])
    vneck &= surp
    add(outer & (c.Y < base_y) & ~vneck, COPE, shadow=0, rim="all")
    add(inner & (c.Y < base_y) & ~vneck, LINING, shadow=0, rim=False)
    chin_sh = c.ellipse(chin[0] + 0.5, chin[1] + 2.0, 4.8, 2.4) & vneck
    f.deco_on(chin_sh, "N4")

    # -- hair
    hair = c.empty()
    for k in range(3):
        r0 = R(-5 - k * 1.6, -9 + k * 4.5)
        sway = drift * 3.0 * math.sin(kt + k * 0.8)
        down = [r0, (r0[0] - 6 - k, r0[1] + 10), (r0[0] - 9 - k * 2 + sway, r0[1] + 26 + k * 3),
                (r0[0] - 11 - k * 2 + sway * 1.7, r0[1] + 42 + k * 4)]
        up = [r0, (r0[0] - 6 - k * 2, r0[1] - 8 + k), (r0[0] - 12 - k * 3 + sway, r0[1] - 24 + k * 2),
              (r0[0] - 19 - k * 3 + sway * 1.7, r0[1] - 38 + k * 4)]
        pts = [pix.lerp(a, b, lift) for a, b in zip(down, up)]
        hair |= tube(c, pts, 2.6, 1.8)[0]
    hair_m = add(hair, HAIR, shadow=0, rim="all")

    # -- head: bone face, two separate sockets, Ember pupils
    jaw_drop = mouth * 1.3
    skull = c.ellipse(hx, hy, 9.5, 12.0)
    jc = R(4.0, 8 + jaw_drop * 0.5)
    head = skull | c.ellipse(jc[0], jc[1], 6.0, 6.2) | c.ellipse(*R(9.6, 1.5), 1.9, 2.8)
    head = add(head, FACE)
    s_near, s_far = R(6.0, -1.0), R(-1.6, -1.0)
    sock_n = c.ellipse(s_near[0], s_near[1], 2.4, 2.1)
    sock_f = c.ellipse(s_far[0], s_far[1], 1.9, 2.1)
    over_head = lambda m, k: deco(m & head, k)
    # round 4 bone ramp under the top key: the hood throws a shadow across the
    # mask's upper third (N6, with a 2 px N5 band right under the hood brow),
    # the mid face is N7, the cheekbone and nose ridge catch an N8 highlight,
    # and the jaw's shadow side and underside drop to N6
    hm = head.copy()
    def below(k):
        d = np.zeros_like(hm)
        d[k:] = hm[:-k]
        return hm & ~d
    upper = c.Y < hy + 1.5
    over_head(below(7) & upper, "N6")
    over_head(below(2) & upper, "N5")
    sh_r = np.zeros_like(hm)
    sh_r[:, 2:] = hm[:, :-2]
    jl = pix.rot((hx - 9, hy + 4), (hx, hy), hrot)
    over_head(~sh_r & (c.Y > hy + 1.5), "N6")                  # jaw step on the shadow side
    over_head(c.ellipse(jl[0] + 3, jl[1] + 3, 2.2, 3.0), "N6")
    nb = R(9.0, 4.6)
    over_head(c.ellipse(nb[0], nb[1], 2.0, 1.0), "N6")       # shadow under the nose
    # round 5: one clean 2 px N8 cheekbone highlight, set on N7 one row under the
    # socket's shadow, and a 2 px nose ridge; no soft patch beside the eye
    ck = R(5.0, 4.2)
    ckm = c.empty()
    _set(ckm, round(ck[0]), round(ck[1]))
    _set(ckm, round(ck[0]) + 1, round(ck[1]))
    nr = R(9.4, 1.6)
    nrm = c.empty()
    _set(nrm, round(nr[0]), round(nr[1]))
    _set(nrm, round(nr[0]), round(nr[1]) + 1)
    over_head(sock_n | sock_f, "N2")
    over_head(c.ellipse(*R(2.6, 5.6), 2.4, 1.2), "N6")      # cheek shadow under the far socket
    over_head(ckm & ~(sock_n | sock_f), "N8")
    over_head(nrm & ~(sock_n | sock_f), "N8")
    mo = R(6.2, 10.5 + jaw_drop * 0.6)
    over_head(c.ellipse(mo[0], mo[1], 1.6 + mouth * 0.5, 1.0 + mouth * 1.1), "N2")
    ey = c.empty()
    ekey = "N8" if p.get("eyeflash") else "F3"
    for e in (s_near, s_far):
        _set(ey, round(e[0] - 0.5), round(e[1]))
        _set(ey, round(e[0] + 0.5), round(e[1]))
        if eyes >= 2:
            _set(ey, round(e[0] - 0.5), round(e[1] - 1))
            _set(ey, round(e[0] + 0.5), round(e[1] - 1))
    deco(ey, ekey)

    # round 4: the draped weed and kelp are gone (4 materials); the weed hair is
    # dark teal, part of the cope material

    # -- front arm: sleeve, baton, hand
    sf = P(196, 141)
    el_f, hf = arm_points(sf, P(*p.get("hf", (222, 175))), bend=p.get("bend_f", 1.0))
    hd_f = (hf[0] - el_f[0], hf[1] - el_f[1])
    Lf = math.hypot(*hd_f) or 1
    wr_f = (hf[0] - hd_f[0] / Lf * 4, hf[1] - hd_f[1] / Lf * 4)
    sw2 = math.sin(kt + 2.2) * drift
    hang_f = (sw2 * 3 - drag * 8 - clift * 4, 19 * (1 - 1.5 * clift) + 2)
    lf = p.get("lag_f", (0.0, 0.0))
    sm = sleeve_mask(c, sf, el_f, wr_f, hang_f, r=(7.5, 7.0, 4.8), lag=(lf[0], lf[1] - clift * 8))
    arms_m |= add(sm["m"], SLEEVE, rim="all")
    under_all = (under_all & ~sm["m"]) | (sm["t2"] & ~sm["mouth"])
    deco(sm["t3"], "T3")
    deco(sm["t2"], "T2")
    deco(sm["fold"], "T2")
    deco(sm["mouth"], "T1")
    pa = np.pad(arms_m, 2)
    arms_m = arms_m | pa[4:, 2:-2] | pa[3:-1, 2:-2]     # include the outline row under a sleeve
    pc = (wr_f[0] + hd_f[0] / Lf * 4.5, wr_f[1] + hd_f[1] / Lf * 4.5)
    tip = None
    if p.get("baton") is not None:
        # round 4 grip: a 2 px baton with a butt knob runs through a closed fist;
        # the fingers wrap under it, the thumb lies along its top, so the
        # baton shows on both sides of the hand
        ba = math.radians(p["baton"])
        bl = p.get("baton_len", 36)
        dx_, dy_ = math.cos(ba), math.sin(ba)
        tip = (pc[0] + dx_ * bl, pc[1] + dy_ * bl)
        butt = (pc[0] - dx_ * 7.0, pc[1] - dy_ * 7.0)
        bm = c.line(butt, tip, 3.2) | c.ellipse(butt[0], butt[1], 2.2, 2.2)
        add(bm, BATON, shadow=0)
        nx_, ny_ = -dy_, dx_
        if ny_ > 0:
            nx_, ny_ = -nx_, -ny_                 # n points up: the thumb side
        # round 5 fist: a knuckled block of bone round the baton, N6 on the
        # side away from the light (fingers under the baton), N8 on the knuckles
        palm = c.capsule(wr_f, pc, 2.6, 3.2)
        fing = c.ellipse(pc[0] - nx_ * 0.9, pc[1] - ny_ * 0.9, 4.6, 3.6, rot=math.degrees(ba))
        for kk in (-1.0, 1.6, 4.0):                  # the knuckle ridge along the top of the fist
            fing |= c.ellipse(pc[0] + dx_ * kk + nx_ * 2.4, pc[1] + dy_ * kk + ny_ * 2.4, 1.5, 1.5)
        fist = add(palm | fing, HAND, shadow=0)
        th0 = (pc[0] + nx_ * 2.4 - dx_ * 2.5, pc[1] + ny_ * 2.4 - dy_ * 2.5)
        th1 = (pc[0] + nx_ * 1.6 + dx_ * 3.2, pc[1] + ny_ * 1.6 + dy_ * 3.2)
        thumb = add(c.capsule(th0, th1, 1.6, 1.3), HAND, shadow=0)
        # light comes from the top: the shadow side is whichever side of the
        # baton faces down, the knuckle highlight sits on the side facing up
        up_ = (nx_, ny_)
        lo_ = (-nx_, -ny_)
        if (lo_[1] < 0):
            up_, lo_ = lo_, up_
        sh_, _ = hand_shade(c, fist | thumb, pc, lo_, (dx_, dy_), knuckle=2.4)
        deco(sh_ & ~thumb, "N6")
        kn = c.empty()
        for kk in (3.0, 0.4):
            kx = pc[0] + dx_ * kk + up_[0] * 2.4
            ky = pc[1] + dy_ * kk + up_[1] * 2.4
            x0, y0 = int(round(kx)), int(round(ky))
            if abs(dx_) >= abs(dy_):
                _set(kn, x0, y0); _set(kn, x0 + 1, y0)
            else:
                _set(kn, x0, y0); _set(kn, x0, y0 + 1)
        deco(kn & (fist | thumb) & ~sh_, "N8")
    if p.get("baton_free") is not None:      # dropped baton, tumbling
        bx, by, bang = p["baton_free"]
        ba = math.radians(bang)
        e0 = (bx - math.cos(ba) * 18, by - math.sin(ba) * 18)
        e1 = (bx + math.cos(ba) * 18, by + math.sin(ba) * 18)
        tip = e1
        add(c.line(e0, e1, 3.2) | c.ellipse(e0[0], e0[1], 2.2, 2.2), BATON, shadow=0)
    if p.get("baton") is None:
        hm_f = add(hand_mask(c, wr_f, hd_f, spread=p.get("spread_f", 0.35), curl=p.get("curl_f", 0.8), size=1.2),
                   HAND, shadow=0)
        shade_open_hand(c, deco, hm_f, wr_f, hd_f, 1.2)
    if p.get("tipflash") and tip is not None:
        tf = c.ellipse(tip[0], tip[1], 1.6, 1.6)
        f.over(tf & (clip if clip is not None else True), "N8")

    # round 5: no lit foam on the hem itself; the foam sits on the water at
    # the hem's foot, in T4 (drawn with the pool, behind the figure)

    # -- cope floating flat on the water (death)
    if p.get("float_cope"):
        fw = p["float_cope"]
        fx0 = CX + p.get("dx", 0) + p.get("float_dx", 0)
        fc = c.empty()
        for k in range(9):
            u = k / 8
            fc |= c.ellipse(fx0 - fw / 2 + u * fw, WATER - 2 + (k % 2) * 0.8, fw / 14 + 2, 2.6 + (k % 3) * 0.5)
        fc &= c.Y < WATER + 1
        f.add(fc, COPE, shadow=0, rim="all")
        f.deco_on(fc & (c.Y > WATER - 1), "T3")
    f.rim_zone = P(176, 152)[1]
    fig = f.render(rim_key="T6", rim_px=1, flash=flash, rim_top=0.55, rim_side=0.62)
    if not flash:
        # round 5: the hanging side of each sleeve stays in shadow; no rim light
        # runs along a sleeve's underside (it faces the body or the floor)
        # (T2 then T3 inside); the very edge pixel takes T5, light bounced up
        # off the water, so the sleeve still stands 3:1 off the room (4.5)
        fa = np.array(fig)
        opq = fa[..., 3] == 255
        ink = opq & (fa[..., :3] == np.array(pix.RGB["N1"])).all(-1)
        pb = np.pad(opq, 1)
        oink = ink & ~(pb[:-2, 1:-1] & pb[2:, 1:-1] & pb[1:-1, :-2] & pb[1:-1, 2:])
        po = np.pad(oink, 1)
        rimside = opq & ~ink & (po[:-2, 1:-1] | po[2:, 1:-1] | po[1:-1, :-2] | po[1:-1, 2:])
        t6 = (fa[..., :3] == np.array(pix.RGB["T6"])).all(-1) & opq
        dk = np.zeros_like(opq)
        for k in ("T2", "T3"):
            dk |= (fa[..., :3] == np.array(pix.RGB[k])).all(-1)
        fa[(t6 & under_all) | (dk & rimside & arms_m & ~(c.Y < f.rim_zone - 6)), :3] = pix.RGB["T5"]
        fig = Image.fromarray(fa, "RGBA")
    fig = edge_light(fig, flash, skip=arms_m)
    if not flash:
        fig = strand_light(fig, hair_m)
    fig = merge_singles(fig)

    # -- effects
    if p.get("ripple", True) and wl is None:
        pcx = CX + p.get("dx", 0) + p.get("hdx", 0) * 0.5 - drag * 6
        hem_x = [q[0] for q in hem]
        pool(back, hem, min(hem_x), max(hem_x), p.get("hover", 0.0), p.get("rip", t / (2 * math.pi)))
        ripples(back, pcx, POOL_Y + 1, p.get("rip", t / (2 * math.pi)), width=54 + (fl_l + fl_r) * 0.25)
    if p.get("wake") is not None:
        wake(back, CX + p.get("dx", 0) - 56 - fl_l, 253, p["wake"])
    if p.get("halo"):
        halo(back, *R(-3, -8), 27, p.get("halo_phase", 0.0))
    if p.get("verse") is not None:
        cy0 = P(176, 165)[1]
        rune_circle(back, CX + p.get("dx", 0), cy0, 96, 88, p["verse"], p.get("verse_phase", 0.0),
                    glow=p.get("verse") >= 1.0)
    ctx = dict(tip=tip, hf=hf, hr=hr, head=(hx, hy), P=P, mouth=R(9, 10))
    for fn in p.get("fx", []):
        fn(back, front, ctx)
    if wl is not None:
        cxw = CX + p.get("dx", 0)
        span = p.get("wspan", 40)
        ripples(front, cxw, wl + 1, p.get("rip", 0.0), width=span + 10, n=2, key="T5")
        fo = ring(front.c, cxw, wl, span, 2.2, 1.6) & (front.c.Y >= wl - 1)
        front.add(fo, "C6", outline=False)
        front.add(fo & ((front.c.X.astype(int) // 4) % 2 == 0), "N8", outline=False)
    if p.get("glint") and tip is not None:
        big_glint(front, tip[0], tip[1], arm=p.get("glint_arm", 6))
    if p.get("smear"):
        sm = p["smear"]
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        front.add(m, "T6", hazard=True)
        front.add(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 3, sm[1] - 3), "N8", outline=False)
    if p.get("flat_smear"):
        flat_smear(front, *p["flat_smear"])
    if p.get("wedge"):
        wedge_smear(front, *p["wedge"])
    out = drop_specks(back.render(), fig)
    out.alpha_composite(fig)
    out.alpha_composite(merge_singles(front.render(), keep=("F3", "F6", "N8")))
    if not flash:
        out = clean_iso(out)
    return out.crop((OX, OY, OX + W, OY + H))


def strand_light(img, strands):
    """Round 4: the dark teal weed strands take T5 on the pixel inside their
    outer Ink outline, so a lifted strand still stands 3:1 off the room (4.5).
    Pixels already lit (T6 rim) are left alone."""
    a = np.array(img)
    op = a[..., 3] == 255
    ink = (a[..., :3] == np.array(pix.RGB["N1"])).all(-1) & op
    pb = np.pad(op, 1)
    outer = ink & ~(pb[:-2, 1:-1] & pb[2:, 1:-1] & pb[1:-1, :-2] & pb[1:-1, 2:])
    po = np.pad(outer, 1)
    touch = po[:-2, 1:-1] | po[2:, 1:-1] | po[1:-1, :-2] | po[1:-1, 2:]
    dark = np.zeros(op.shape, bool)
    for k in ("T1", "T2", "T3"):
        dark |= (a[..., :3] == np.array(pix.RGB[k])).all(-1)
    sel = strands & op & ~ink & touch & dark
    a[sel, :3] = pix.RGB["T5"]
    return Image.fromarray(a, "RGBA")


def drop_specks(back, fig, min_px=8):
    """Round 4: the parts of the back layer (ripples, wake) left showing
    beside the figure lose any fragment under min_px pixels, so no lone 1 to
    2 px speck sits beside the hem."""
    a = np.array(back)
    vis = (a[..., 3] == 255) & (np.array(fig)[..., 3] < 255)
    lab, n = ndi.label(vis, structure=np.ones((3, 3)))
    if n:
        sizes = ndi.sum(vis, lab, range(1, n + 1))
        small = np.isin(lab, np.where(sizes < min_px)[0] + 1)
        a[small, 3] = 0
    return Image.fromarray(a, "RGBA")


def edge_light(img, flash, skip=None):
    """Water light on the lower robe: the dark first pixel inside the Ink
    outline on a side-facing edge of the lower half takes Damp teal T5, and
    the bottom edge of the hem takes Ice foam. Undersides (sleeves) stay dark,
    so nothing is lit on two edges."""
    if flash:
        return img
    a = np.array(img)
    op = a[..., 3] == 255
    ink = (a[..., :3] == np.array(pix.RGB["N1"])).all(-1) & op
    body = op & ~ink
    ys = np.where(body.any(axis=1))[0]
    if not len(ys):
        return img
    top, bot = ys[0], ys[-1]
    pb = np.pad(op, 1)
    outer_ink = ink & ~(pb[:-2, 1:-1] & pb[2:, 1:-1] & pb[1:-1, :-2] & pb[1:-1, 2:])
    po = np.pad(outer_ink, 1)
    side_touch = po[1:-1, :-2] | po[1:-1, 2:]
    any_touch = side_touch | po[:-2, 1:-1] | po[2:, 1:-1]
    side_touch = any_touch
    if skip is not None:
        side_touch = side_touch & ~skip         # round 5: sleeves keep their underside shadow
    yy = np.arange(a.shape[0])[:, None]
    lower = yy > top + (bot - top) * 0.55
    rgb = a[..., :3]
    dark = np.zeros(op.shape, bool)
    for col in DARK:
        dark |= (rgb == np.array(col)).all(-1)
    edge = body & side_touch & lower & dark
    # round 5: the hem's underside is not lit (it stands in the water); its
    # edge pixel takes the cope's T4 body tone, no foam and no T5 or C6
    # light, which still keeps it 3:1 off the dark floor when he hovers
    below = np.zeros_like(op)
    below[:-1] = outer_ink[1:]
    hem_edge = edge & below & (yy > bot - 8)
    edge &= ~hem_edge
    a[edge, :3] = pix.RGB["T5"]
    a[hem_edge, :3] = pix.RGB["T4"]
    return Image.fromarray(a, "RGBA")


def merge_singles(img, keep=("F3",)):
    """Art bible 5.4: no single-pixel clusters. A pixel whose colour no
    8-neighbour shares takes the commonest non-Ink colour among its
    4-neighbours (Ink and the listed keys are left alone)."""
    a = np.array(img)
    op = a[..., 3] == 255
    if not op.any():
        return img
    code = (a[..., 0].astype(np.int32) << 16) | (a[..., 1].astype(np.int32) << 8) | a[..., 2]
    code[~op] = -1
    skip = {(r << 16) | (g << 8) | b for (r, g, b) in [pix.RGB["N1"]] + [pix.RGB[k] for k in keep]}
    p = np.pad(code, 1, constant_values=-1)
    same = np.zeros(code.shape, int)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx or dy:
                same += p[1 + dy:1 + dy + code.shape[0], 1 + dx:1 + dx + code.shape[1]] == code
    ys, xs = np.where(op & (same == 0))
    for y, x in zip(ys, xs):
        if code[y, x] in skip:
            continue
        cnt = {}
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            v = p[1 + y + dy, 1 + x + dx]
            if v >= 0 and v not in skip:
                cnt[v] = cnt.get(v, 0) + 1
        if cnt:
            v = max(cnt, key=cnt.get)
            a[y, x, :3] = ((v >> 16) & 255, (v >> 8) & 255, v & 255)
    return Image.fromarray(a, "RGBA")


# --------------------------------------------------------------------------- death remains
def remains(stage):
    """Death end: the cope floating flat, two or three pipes left standing
    out of the water at angles, bubbles rising."""
    f = Fr()
    c = f.c
    back, front = FX(), FX()
    fw = 104 + stage * 8
    fc = c.empty()
    for k in range(9):
        u = k / 8
        fc |= c.ellipse(CX - fw / 2 + u * fw, WATER - 2 + (k % 2) * 0.8, fw / 14 + 2, 2.4 + (k % 3) * 0.5 - stage * 0.4)
    fc &= c.Y < WATER + 1
    stand = ((166, -14, 18 - stage * 5, 8.0), (180, 6, 27 - stage * 6, 10.0), (194, 22, 14 - stage * 5, 8.0))
    pipes = []
    for k, (x, ang, ln, wd) in enumerate(stand):
        if stage and k == 2:
            continue
        b = (x, WATER + 2)
        pipes.append(pipe_geom(c, b, snap_angle(ang), ln + 14, wd))
    u = c.empty()
    for g in pipes:
        u |= g[0]
    f.add(u & (c.Y < WATER - 1), PIPE, shadow=0, rim=False)
    for body, tones, mouth, upper, lower, top, opening in pipes:
        for key, m in tones.items():
            f.deco_on(m, PIPE_KEY[key])
        f.deco_on(top, "C5")
        f.deco_on(opening, "C2")
    f.add(fc, COPE, shadow=0, rim="all")
    f.deco_on(fc & (c.Y > WATER - 1), "T3")
    img = f.render(rim_key="T6", rim_px=1, rim_top=1.0, rim_side=0.0)
    img = merge_singles(img)
    cm_r = 0.2 + 0.3 * stage
    ripples(back, CX, 253, cm_r, width=62 - 10 * stage, n=2)
    for k in range(3 - stage):
        light(front, 150 + k * 22, 236 - k * 7 - stage * 10, 2.4)
    out = back.render()
    out.alpha_composite(img)
    out.alpha_composite(front.render())
    out = clean_iso(out)
    return out.crop((OX, OY, OX + W, OY + H))
