#!/usr/bin/env python3
"""Round 2 post passes for the event plates (256 x 192, palette images).

Run by build_events.py after vigpix.build, in this order per plate: the act
pass (Act 1 mould and cool shadows, Act 3 no Candle, any-act neutral wall),
the plate's own hand fixes (drawn on the pixel grid), the 2 x 2 checker
flatten and a final orphan sweep. Every pass works on whole palette colours
and never adds a colour outside the master 32 plus the plate's one accent
ramp (bible 4.2 palette lock).

Critic notes these answer (production/qa/evidence/art/critic-events-wave1-r1-*):
- Act 1 lacked Cellar Mould and sat tavern-warm: mould() streaks M2 to M5
  down damp stone away from the light, cool_shadows() takes the deepest oak
  shadows to N3 and N4 (bible 4.4: "cool mauve shadows (N3, N4, M1)").
- Act 3 used Gold, Spark and Candle together: the presets drop N8 and the
  gilt top is Straw W6, so the d20's Candle glint stays unique.
- Any-act plates showed Act 1 brick in every act: neutral_wall() takes the
  wall beyond the candle pool down to N1 to N3.
- 2 x 2 checker noise on figures: flatten_checkers().

Observations only: passes return counts, never a verdict.
"""
import numpy as np
from scipy import ndimage

W = 256
H = 192
RAMPS = {
    "N": "0E0A12 1C1622 2E2536 463B4F 6A5E6E 988C94 CBBFB8 F4EDE1",
    "W": "3A1F1A 5C3324 85502F B07444 D9A066 F2CF8C",
    "F": "4A1420 7A1F2B B3322F E0602F F7A13B FFE27A",
    "C": "142033 1F3550 2F5470 4C7F94 7FB3B8 C2E3DC",
    "L": "25381F 4F6B2E 94B04A",
    "A": "3D2459 6B3F8C A574C9",
    "H": "2A140F 5E2A12 A84A18 E07B23 FFB54D FFE8B0",
    "M": "1B1A10 36341C 5C5A2A 8A8638 B8B254 DCD98E",
    "T": "08181C 0F3036 175058 23787A 4FA9A0 A6E0CC",
    "V": "1A0B1E 3A1238 631C55 8E2C6E C04F8A F08CB4",
}


def rgb(h):
    """'5C3324' -> (92, 51, 36)."""
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def step(ramp, i):
    """Colour of step i (1-based) of a ramp, as an RGB tuple."""
    return rgb(RAMPS[ramp].split()[i - 1])


def luma(c):
    c = np.asarray(c, dtype=np.float64)
    return c[..., 0] * 0.299 + c[..., 1] * 0.587 + c[..., 2] * 0.114


LOOKUP = {}
for _rk, _rs in RAMPS.items():
    for _j, _h in enumerate(_rs.split()):
        LOOKUP.setdefault(rgb(_h), (_rk, _j + 1))


def key(a):
    """Packed int colour per pixel."""
    return a[..., 0].astype(np.int64) * 65536 + a[..., 1].astype(np.int64) * 256 + a[..., 2]


def is_colour(a, ramp, steps):
    """Mask of pixels whose colour is one of the given steps of a ramp."""
    k = key(a)
    m = np.zeros(k.shape, bool)
    for s in steps:
        c = step(ramp, s)
        m |= k == c[0] * 65536 + c[1] * 256 + c[2]
    return m


def set_px(a, mask, ramp, s):
    a[mask, :3] = step(ramp, s)


def light_mask(a, hexes=("E0602F", "F7A13B", "FFE27A", "F4EDE1", "E07B23", "FFB54D", "FFE8B0", "F2CF8C")):
    """Pixels in light colours (flames, glints): passes leave them alone."""
    k = key(a)
    m = np.zeros(k.shape, bool)
    for h in hexes:
        c = rgb(h)
        m |= k == c[0] * 65536 + c[1] * 256 + c[2]
    return m


def light_distance(lights):
    """Per pixel, the distance to the nearest plate light divided by its
    glow radius (lights: [[x, y, r], ...] in plate pixels); 9 when none."""
    yy, xx = np.mgrid[0:H, 0:W]
    d = np.full((H, W), 9.0)
    for (x, y, r) in lights or []:
        d = np.minimum(d, np.hypot(xx - x, yy - y) / max(float(r), 1.0))
    return d


def remap(a, pairs, box=None, mask=None):
    """Swap colours: pairs is [(from_hex, to_hex), ...], applied together
    inside box (x0, y0, x1, y1) and mask. Returns the count changed."""
    sel = np.ones((H, W), bool)
    if box is not None:
        x0, y0, x1, y1 = box
        b = np.zeros((H, W), bool)
        b[y0:y1, x0:x1] = True
        sel &= b
    if mask is not None:
        sel &= mask
    k = key(a)
    hits = []
    for fh, th in pairs:
        c = rgb(fh)
        hits.append((sel & (k == c[0] * 65536 + c[1] * 256 + c[2]), rgb(th)))
    n = 0
    for m, c in hits:
        a[m, :3] = c
        n += int(m.sum())
    return n


def box_mask(boxes):
    """Mask of the union of plate-pixel boxes (x0, y0, x1, y1)."""
    m = np.zeros((H, W), bool)
    for (x0, y0, x1, y1) in boxes or []:
        m[y0:y1, x0:x1] = True
    return m


def cool_shadows(a, lights, near=1.15, exclude=None):
    """Act 1: the deepest oak shadows outside the warm pools turn to the cool
    mauve neutrals (W1 to N3, W2 to N4), so the warm pool reads smaller.
    exclude: boxes (a subject made of wood, say) that keep their oak."""
    far = light_distance(lights) > near
    far &= ~light_mask(a)
    far &= ~box_mask(exclude)
    return remap(a, [("3A1F1A", "2E2536"), ("5C3324", "463B4F")], mask=far)


def mould(a, lights, seed, amount=0.05, near=1.0, top=0.5, exclude=None):
    """Act 1: Cellar Mould drips on damp stone, away from the lights and in the
    upper part of the plate (the vault and its walls; figures and floors stay
    clean). A vertical-streak noise field (drips run down) picks the cells; the
    tone follows the stone it replaces, so form and light stay as painted
    (N2 to M1, N3 to M2, N4 to M3, N5 to M4, N6 to M5). The source's own
    olive damp is already on M (build_events MOULD_RULE); this adds drips.
    exclude: boxes (the plate's subject) that get no drips."""
    rng = np.random.default_rng(seed)
    cand = is_colour(a, "N", (2, 3, 4, 5, 6))
    cand &= light_distance(lights) > near
    cand &= ~light_mask(a)
    cand[int(H * top):, :] = False
    cand &= ~box_mask(exclude)
    if not cand.any():
        return 0
    field = ndimage.gaussian_filter(rng.random((H, W)), sigma=(6.0, 1.0))
    t = np.quantile(field[cand], 1.0 - amount)
    m = cand & (field >= t)
    m = ndimage.binary_opening(m, structure=np.ones((3, 1)))
    lab, n = ndimage.label(m)
    if n:
        sizes = ndimage.sum(m, lab, range(1, n + 1))
        for i, s in enumerate(sizes):
            if s < 5:
                m[lab == i + 1] = False
    tone = {("N", 2): 1, ("N", 3): 2, ("N", 4): 3, ("N", 5): 4, ("N", 6): 5}
    ys, xs = np.nonzero(m)
    for y, x in zip(ys, xs):
        t_ = tone.get(LOOKUP.get(tuple(int(v) for v in a[y, x, :3])))
        if t_:
            a[y, x, :3] = step("M", t_)
    return int(len(ys))


def pool_falloff(cx, cy, rx, ry, floor=0.3, inner=0.65, outer=1.25):
    """A pre-quantise pass for any-act plates (vigpix.build pre=): outside an
    elliptical candle pool (centre cx, cy; radii rx, ry in plate pixels) the
    source loses its colour and most of its value, smoothly, so the wall
    beyond the pool quantises to dark neutrals and no act's brick shows.
    The falloff is applied to the source, so the quantised steps follow the
    painted stones rather than a drawn ring."""
    def pre(small):
        yy, xx = np.mgrid[0:H, 0:W]
        d = np.hypot((xx - cx) / rx, (yy - cy) / ry)
        t = np.clip((d - inner) / (outer - inner), 0.0, 1.0)
        t = t * t * (3 - 2 * t)
        grey = luma(small)[..., None]
        out = small * (1 - t[..., None]) + grey * t[..., None]
        return out * (1 - (1 - floor) * t)[..., None]
    return pre


def neutral_wall(a, lights, near=0.9, far=1.35, keep=None):
    """Any-act plates: beyond the candle pool the wall and stone lose their
    act. Between near and far (in glow radii) warm pixels turn to the neutral
    of the same value, one step darker; beyond far everything drops to Ink and
    Soot (N1, N2) by value. keep: boxes (the plate's props) left as painted."""
    d = light_distance(lights)
    lm = light_mask(a) | box_mask(keep)
    lum = luma(a[..., :3])
    nl = [float(luma(np.array(step("N", i)))) for i in range(1, 9)]
    n = 0
    for y in range(H):
        for x in range(W):
            if lm[y, x] or d[y, x] <= near:
                continue
            c = tuple(int(v) for v in a[y, x, :3])
            rk = LOOKUP.get(c)
            if rk is None or rk[0] not in ("W", "N"):
                continue
            if d[y, x] > far:
                s = 2 if lum[y, x] > 40 else 1
            else:
                s = int(np.argmin([abs(lum[y, x] - v) for v in nl])) + 1
                s = max(1, s - 1)
            nc = step("N", s)
            if nc != c:
                a[y, x, :3] = nc
                n += 1
    return n


def flatten_checkers(a, protect=None, passes=4):
    """Every 2 x 2 checker (a = d, b = c, a != b) takes the majority colour of
    the 4 x 4 block around it (ties go to the darker), so no dither pattern
    sits on a figure or a prop (bible 6: checkers only on far surfaces)."""
    total = 0
    for _ in range(passes):
        k = key(a)
        p, q, r, s = k[:-1, :-1], k[:-1, 1:], k[1:, :-1], k[1:, 1:]
        chk = (p == s) & (q == r) & (p != q)
        if protect is not None:
            pr = protect[:-1, :-1] | protect[:-1, 1:] | protect[1:, :-1] | protect[1:, 1:]
            chk &= ~pr
        ys, xs = np.nonzero(chk)
        if len(ys) == 0:
            break
        done = np.zeros((H, W), bool)
        for y, x in zip(ys, xs):
            if done[y:y + 2, x:x + 2].any():
                continue
            blk = k[max(0, y - 1):y + 3, max(0, x - 1):x + 3].ravel()
            vals, counts = np.unique(blk, return_counts=True)
            best = vals[np.lexsort((vals, -counts))][0]
            a[y:y + 2, x:x + 2, :3] = ((best >> 16) & 255, (best >> 8) & 255, best & 255)
            done[y:y + 2, x:x + 2] = True
            total += 1
    return total


def checker_count(a):
    """2 x 2 checker patterns left in the plate (for the census)."""
    k = key(a)
    p, q, r, s = k[:-1, :-1], k[:-1, 1:], k[1:, :-1], k[1:, 1:]
    return int(((p == s) & (q == r) & (p != q)).sum())


def draw(a, x0, y0, rows, colours):
    """Hand-drawn sprite: rows of characters, each mapped to a hex colour in
    colours ('.' or ' ' leave the plate pixel as it is)."""
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch in ". ":
                continue
            x, y = x0 + i, y0 + j
            if 0 <= x < W and 0 <= y < H:
                a[y, x, :3] = rgb(colours[ch])


def rect(a, x0, y0, x1, y1, h):
    a[max(0, y0):min(H, y1), max(0, x0):min(W, x1), :3] = rgb(h)


def deorphan(a, protect=None, passes=3):
    """A pixel that shares its colour with none of its eight neighbours takes
    the commonest colour around it (ties to the darker)."""
    fixed = 0
    nb = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
    for _ in range(passes):
        k = key(a)
        pk = np.pad(k, 1, constant_values=-1)
        same = np.zeros((H, W), np.int32)
        for dy, dx in nb:
            same += pk[1 + dy:1 + dy + H, 1 + dx:1 + dx + W] == k
        lone = same == 0
        if protect is not None:
            lone &= ~protect
        ys, xs = np.nonzero(lone)
        if len(ys) == 0:
            break
        for y, x in zip(ys, xs):
            counts = {}
            for dy, dx in nb:
                yy, xx = y + dy, x + dx
                if 0 <= yy < H and 0 <= xx < W:
                    c = int(k[yy, xx])
                    counts[c] = counts.get(c, 0) + 1
            best = max(counts.items(), key=lambda t: (t[1], -t[0]))[0]
            a[y, x, :3] = ((best >> 16) & 255, (best >> 8) & 255, best & 255)
        fixed += len(ys)
    return fixed


def orphan_mask(a):
    """Pixels that share their colour with none of their eight neighbours."""
    k = key(a)
    pk = np.pad(k, 1, constant_values=-1)
    same = np.zeros((H, W), np.int32)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dy or dx:
                same += pk[1 + dy:1 + dy + H, 1 + dx:1 + dx + W] == k
    return same == 0


def checker_mask(a):
    """Top-left corners of 2 x 2 checkers (a = d, b = c, a != b)."""
    k = key(a)
    m = np.zeros((H, W), bool)
    p, q, r, s = k[:-1, :-1], k[:-1, 1:], k[1:, :-1], k[1:, 1:]
    m[:-1, :-1] = (p == s) & (q == r) & (p != q)
    return m


def dechecker(a, keep, exempt=None, passes=4):
    """Breaks the checkers that the hand-drawn lines leave (a 1 px slanted
    rule or a stepped outline meets its background corner to corner). One
    pixel of each 2 x 2 takes the colour of its row partner, preferring a
    background pixel, so a diagonal join becomes an L join. Pixels in exempt
    (flame cores) are left alone. Returns the number of checkers broken."""
    fixed = 0
    for _ in range(passes):
        m = checker_mask(a)
        if exempt is not None:
            e = exempt.copy()
            m &= ~(e | np.roll(e, -1, 1) | np.roll(e, -1, 0) | np.roll(np.roll(e, -1, 0), -1, 1))
        ys, xs = np.nonzero(m)
        if len(ys) == 0:
            break
        for y, x in zip(ys, xs):
            cells = [(y, x, y, x + 1), (y, x + 1, y, x), (y + 1, x, y + 1, x + 1), (y + 1, x + 1, y + 1, x)]
            cells.sort(key=lambda c: (bool(keep[c[0], c[1]]), c[0] == y))
            ty, tx, sy, sx = cells[0]
            a[ty, tx, :3] = a[sy, sx, :3]
            fixed += 1
    return fixed
