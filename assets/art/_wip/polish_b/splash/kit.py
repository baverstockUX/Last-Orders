"""kit.py: the splash-card rig (polish B, lane 6D, plan item 6.4).

Boss splash cards are two layers, so the figure can slide a beat behind its
card: a 384 x 96 backdrop (act ramp, one strong diagonal, slanted far end)
and a 128 x 120 figure that sits on the card's near end and breaks 24 px
out of its top edge.

The figures are code-drawn from named parts like the Acts 2 and 3 sprites
(../../acts23/pix.py supplies the canvas shapes and the palette), but a bust
this size needs rounder form than the sprite rig's column bands, so parts
are shaded here as soft domes lit from the top (art bible 4.6 rule 1: top
key, slightly towards the camera; a small left bias keeps the lit side
consistent, and cards are only ever mirrored whole):

1. Each part gets a height field (distance from its edge, capped at its
   bulge radius, eased to a dome) and a Lambert term against the key light,
   cut into the part's 3 tones plus highlight. No dithering, no gradients.
2. A part behind another takes one tone darker where the front part's
   shadow falls (down and a little right), and its pixels touching the
   front part take its line colour (selective line, never Ink inside).
3. One-pixel clusters merge into their neighbours.
4. The card's diagonal shadow: everything below the cut line drops one step
   down its own ramp (a hard-edged spotted shadow, the same angle as the
   backdrop's band).
5. Rim light, 2 px on up-facing edges of the upper figure, 1 px on its
   sides (bible 4.6 rule 3: bosses 2 px on head and shoulders).
6. 1 px Ink outline, then post overlays (glints, whiskers, sparks).

Only palette colours are written; alpha is 0 or 255.
"""
from __future__ import annotations

import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "acts23"))
import pix  # noqa: E402

W, H = 128, 120
CARD_W, CARD_H = 384, 96
#: Rows of the figure that stand above the card's top edge.
BREAK_OUT = H - CARD_H
#: Key light: from the top, a little left, a little towards the camera.
LIGHT = np.array([-0.38, -0.72, 0.58])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def ramp(letter: str, lo: int, n: int = 4) -> list[str]:
    """n consecutive steps of a ramp, dark to light: ramp("W", 1) = W1..W4."""
    top = 8 if letter == "N" else (3 if letter in "LA" else 6)
    return ["%s%d" % (letter, min(lo + i, top)) for i in range(n)]


def darker(key: str) -> str:
    """One step down the key's own ramp (step 1 stays)."""
    if not key:
        return key
    letter, step = key[0], int(key[1])
    return "%s%d" % (letter, max(step - 1, 1))


class Bust:
    """One figure: parts back to front, overlays, then render()."""

    def __init__(self, w: int = W, h: int = H):
        self.w, self.h = w, h
        self.c = pix.Canvas(w, h)
        self.parts: list[tuple] = []
        self.overlays: list[tuple] = []
        self.after: list[tuple] = []

    def add(self, mask, tones, bulge: float = 6.0, line: str | None = None, rim=True, cast: int = 3,
            flat: bool = False, clean: bool = True, lit: float = 0.0, edge: bool = True, z=None, th=None,
            shade: float = 0.5, smooth: float = 0.9):
        """A shaded part. tones: [shadow, mid, light, highlight]. bulge: the
        dome radius in px (small = flat plate with a thin turned edge). lit
        shifts the whole part lighter (+) or darker (-) in Lambert terms.
        z: a sculpted height field for the part (see the relief helpers
        below); it replaces the dome, takes any number of tones, and throws
        its own shadows (brow over socket, nose over cheek). th: the Lambert
        cut points between tones. shade: how dark a self-shadow falls."""
        if clean:
            mask = pix.clean_mask(mask)
        self.parts.append((mask, list(tones), dict(bulge=bulge, line=line or tones[0], rim=rim, cast=cast,
                                                   flat=flat, lit=lit, edge=edge, z=z, th=th, shade=shade,
                                                   smooth=smooth)))
        return mask

    def over(self, mask, key: str):
        """Pixels written over the shaded figure (eyes, seams, patches)."""
        self.overlays.append((mask, key))

    def post(self, mask, key: str):
        """Pixels written after the outline and rim (glints, whiskers)."""
        self.after.append((mask, key))

    def dots(self, pts, key: str, post: bool = False):
        m = self.c.empty()
        for x, y in pts:
            if 0 <= int(x) < self.w and 0 <= int(y) < self.h:
                m[int(y), int(x)] = True
        (self.after if post else self.overlays).append((m, key))

    # ------------------------------------------------------------------ render
    def _tones(self, mask, o):
        n = np.full(mask.shape, -1, int)
        if not mask.any():
            return n
        if o["flat"]:
            n[mask] = 1
            return n
        if o["z"] is not None:
            n[mask] = relief_tones(mask, o["z"], len(self.parts[self._cur][1]), o["lit"], o["th"], o["shade"],
                                   o["smooth"])[mask]
            return n
        r = max(o["bulge"], 1.0)
        d = ndi.distance_transform_edt(mask)
        hgt = np.clip(d / r, 0.0, 1.0)
        z = np.sqrt(1.0 - (1.0 - hgt) ** 2) * r
        z = ndi.gaussian_filter(z, 1.2)
        gy, gx = np.gradient(z)
        nrm = np.sqrt(gx * gx + gy * gy + 1.0)
        lam = (-gx * LIGHT[0] - gy * LIGHT[1] + LIGHT[2]) / nrm + o["lit"]
        idx = np.where(lam < 0.34, 0, np.where(lam < 0.70, 1, np.where(lam < 0.96, 2, 3)))
        n[mask] = idx[mask]
        return n

    def render(self, rim_key: str = "N7", rim_y: float = 70.0, rim_side_y: float = 52.0, shadow_cut=None,
               cut_bottom: int = 2) -> Image.Image:
        """shadow_cut = (a, b, c): pixels with a*x + b*y > c drop one ramp
        step (the card's diagonal shadow). cut_bottom rows are cleared so
        the figure ends on the card's inner bottom edge."""
        h, w = self.h, self.w
        owner = np.full((h, w), -1, int)
        tones = []
        for i, (m, t, o) in enumerate(self.parts):
            self._cur = i
            tones.append(self._tones(m, o))
            owner[m] = i
        idx = np.full((h, w), -1, int)
        for i in range(len(self.parts)):
            vis = owner == i
            idx[vis] = tones[i][vis]
        img = np.full((h, w), "", dtype=object)
        for i, (m, t, o) in enumerate(self.parts):
            vis = owner == i
            if not vis.any():
                continue
            front = owner > i
            if o["cast"]:
                sh = np.zeros_like(front)
                for k in range(1, o["cast"] + 1):
                    s = np.zeros_like(front)
                    dx = (k + 1) // 2
                    s[k:, dx:] = front[:-k, :w - dx] if dx else front[:-k, :]
                    sh |= s
                sel = vis & sh & (idx > 0)
                idx[sel] -= 1
                if len(t) > 4:
                    sel = vis & sh & (idx > 1)
                    idx[sel] -= 1
            ln = np.zeros_like(vis)
            if o["edge"]:
                p = np.pad(front, 1)
                ln = vis & (p[:-2, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:] | p[2:, 1:-1])
            img[ln] = o["line"]
            rest = vis & ~ln
            for k, key in enumerate(t):
                img[rest & (idx == k)] = key
        fig = owner >= 0
        img = pix._merge_singles(img, owner)
        for m, key in self.overlays:
            m = m & fig
            img[m] = key
        if shadow_cut is not None:
            a, b, cc = shadow_cut
            sel = fig & (a * self.c.X + b * self.c.Y > cc)
            ys, xs = np.where(sel)
            for y, x in zip(ys, xs):
                img[y, x] = darker(img[y, x])
        if rim_key:
            rim_ok = np.zeros_like(fig)
            for i, (m, t, o) in enumerate(self.parts):
                if o["rim"]:
                    rim_ok |= owner == i
            p = np.pad(fig, 1)
            up = ~p[:-2, 1:-1]
            sides = ~p[1:-1, :-2] | ~p[1:-1, 2:]
            yy = np.arange(h)[:, None]
            r = fig & rim_ok & ((up & (yy < rim_y)) | (sides & (yy < rim_side_y)))
            r = pix._drop_lone(r)
            r2 = np.zeros_like(r)
            r2[1:, :] = r[:-1, :] & up[:-1, :]
            r2 &= fig & rim_ok & (yy < rim_side_y + 6)
            img[r | r2] = rim_key
        if cut_bottom:
            fig[h - cut_bottom:, :] = False
        p = np.pad(fig, 1)
        ring = ~fig & (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
        if cut_bottom:
            ring[h - cut_bottom:, :] = False
        img[ring] = "N1"
        fig = fig | ring
        for m, key in self.after:
            if cut_bottom:
                m = m.copy()
                m[h - cut_bottom:, :] = False
            img[m] = key
            fig |= m
        return pix.to_image(img, fig)


# --------------------------------------------------------------------------- relief
# Height-field pieces for sculpted parts (faces, hats, folds). Each returns
# an (h, w) array; add them up, hand the sum to Bust.add(z=...).
def _grid(c):
    return c.X.astype(float), c.Y.astype(float)


def ball(c, cx, cy, rx, ry, h, rot=0.0):
    """Half an ellipsoid h px proud."""
    X, Y = _grid(c)
    a = np.radians(rot)
    dx, dy = X - cx, Y - cy
    u = (dx * np.cos(a) + dy * np.sin(a)) / rx
    v = (-dx * np.sin(a) + dy * np.cos(a)) / ry
    return h * np.sqrt(np.clip(1.0 - u * u - v * v, 0.0, 1.0))


def bump(c, cx, cy, sx, sy, h, rot=0.0):
    """A soft mound (h > 0) or hollow (h < 0)."""
    X, Y = _grid(c)
    a = np.radians(rot)
    dx, dy = X - cx, Y - cy
    u = (dx * np.cos(a) + dy * np.sin(a)) / sx
    v = (-dx * np.sin(a) + dy * np.cos(a)) / sy
    return h * np.exp(-0.5 * (u * u + v * v))


def ridge(c, p0, p1, r0, h0, r1=None, h1=None, sharp=False):
    """A rounded ridge (or groove, h < 0) from p0 to p1; radius and height
    may change along it. sharp gives a roof instead of a half-pipe."""
    X, Y = _grid(c)
    r1 = r0 if r1 is None else r1
    h1 = h0 if h1 is None else h1
    vx, vy = p1[0] - p0[0], p1[1] - p0[1]
    ln = max(vx * vx + vy * vy, 1e-6)
    t = np.clip(((X - p0[0]) * vx + (Y - p0[1]) * vy) / ln, 0.0, 1.0)
    d = np.hypot(X - (p0[0] + t * vx), Y - (p0[1] + t * vy))
    r = r0 + (r1 - r0) * t
    hh = h0 + (h1 - h0) * t
    q = np.clip(1.0 - d / r, 0.0, 1.0) if sharp else np.sqrt(np.clip(1.0 - (d / r) ** 2, 0.0, 1.0))
    return hh * q


def slope(c, ax, ay, x0=0.0, y0=0.0):
    """A tilted plane: height rises ax per px of x and ay per px of y."""
    X, Y = _grid(c)
    return (X - x0) * ax + (Y - y0) * ay


def dome(mask, r, h=None):
    """The rig's edge dome as a height field (to add folds or planes to)."""
    d = ndi.distance_transform_edt(mask)
    hgt = np.clip(d / max(r, 1.0), 0.0, 1.0)
    return np.sqrt(1.0 - (1.0 - hgt) ** 2) * (r if h is None else h)


def toplit(mask, h=6.0, up=0.7, left=1.0, right=1.0, down=1.0, tilt=0.12):
    """A height field for stone and other hard masses: a lit band along the
    part's upper contour, a turned band on its left, shadow bands on its
    right and underside, and a plateau between that leans to the light. The
    bands follow the silhouette, so the light always comes from the top
    (bible 4.6 rule 2: no pillow shading)."""
    m = mask.astype(bool)
    hh, ww = m.shape

    def run(a, axis, rev):
        a = np.flip(a, axis) if rev else a
        out = np.zeros(a.shape, float)
        n = a.shape[axis]
        prev = np.zeros(a.take(0, axis).shape, float)
        for i in range(n):
            cur = np.where(a.take(i, axis), prev + 1.0, 0.0)
            if axis == 0:
                out[i, :] = cur
            else:
                out[:, i] = cur
            prev = cur
        return np.flip(out, axis) if rev else out

    du, dd = run(m, 0, False), run(m, 0, True)
    dl, dr = run(m, 1, False), run(m, 1, True)
    yy = np.arange(hh, dtype=float)[:, None]
    ys = np.where(m.any(axis=1))[0]
    mid = float(ys.mean()) if len(ys) else 0.0
    z = np.minimum.reduce([du * up, dl * left, dr * right, dd * down, h + (yy - mid) * tilt + 0 * du])
    return np.where(m, z, 0.0)


def face(c, cx, cy, sx=1.0, sy=1.0, brow=2.4, socket=4.0, nose=5.5, cheek=2.6, hollow=2.4, mouth=1.8, chin=3.0,
         skull=14.0, jaw=1.0):
    """A head turned three-quarters to the right, as (mask, height field, P).
    (cx, cy) is the middle of the face (bridge of the nose is ~8 px above);
    at sx = sy = 1 it is 32 px wide and 44 tall. P(dx, dy) maps an offset in
    face units to canvas pixels, for the features drawn over the sculpt.
    The numbers set how proud each feature stands, in px."""
    def P(dx, dy):
        return (cx + dx * sx, cy + dy * sy)

    mask = c.ellipse(cx, cy - 2 * sy, 16 * sx, 19 * sy) | c.poly(
        [P(-15, 2), P(16, 2), P(13 + jaw, 13), P(5, 22), P(-2, 22), P(-11 - jaw, 14)])
    mask &= c.X < cx + 17 * sx
    s = (sx + sy) / 2.0
    z = (ball(c, cx - 2 * sx, cy - 1 * sy, 19 * sx, 25 * sy, skull * s)
         + ridge(c, P(-12, -10), P(14, -11), 4.0 * s, brow * s)
         + bump(c, *P(-7, -5), 4.5 * sx, 2.8 * sy, -socket * s) + bump(c, *P(9, -6), 3.4 * sx, 2.6 * sy, -socket * 0.9 * s)
         + ridge(c, P(3, -9), P(6, 5), 2.2 * s, 3.0 * s, 3.4 * s, nose * s)
         + bump(c, *P(-10, 3), 4.5 * sx, 3.0 * sy, cheek * s) + bump(c, *P(13, 2), 2.6 * sx, 3.0 * sy, cheek * 0.7 * s)
         + bump(c, *P(-9, 11), 3.0 * sx, 4.0 * sy, -hollow * s) + bump(c, *P(12, 10), 2.2 * sx, 3.5 * sy, -hollow * 0.66 * s)
         + bump(c, *P(2, 11), 8.0 * sx, 3.0 * sy, mouth * s)
         + bump(c, *P(2, 19), 4.5 * sx, 2.6 * sy, chin * s))
    return mask, z, P


def facing(mask, z, light, cut=0.75, smooth=0.9):
    """Pixels of a sculpted part that face a second light (a lantern, a
    spell): light is an (x, y, z) vector towards it. For a warm overlay."""
    L = np.array(light, float)
    L = L / np.linalg.norm(L)
    zs = ndi.gaussian_filter(np.where(mask, z, 0.0).astype(float), smooth)
    gy, gx = np.gradient(zs)
    lam = (-gx * L[0] - gy * L[1] + L[2]) / np.sqrt(gx * gx + gy * gy + 1.0)
    return mask & (lam >= cut)


def strand(c, pts, r, h):
    """A ridge through several points (a lock of beard, a fold, a cord)."""
    z = np.zeros(c.X.shape, float)
    for p0, p1 in zip(pts[:-1], pts[1:]):
        z = np.maximum(z, ridge(c, p0, p1, r, h))
    return z


DEFAULT_TH = {3: (0.36, 0.80), 4: (0.30, 0.62, 0.90), 5: (0.24, 0.47, 0.70, 0.91), 6: (0.20, 0.38, 0.56, 0.74, 0.92)}


def relief_tones(mask, z, n, lit=0.0, th=None, shade=0.5, smooth=0.9):
    """Tone index 0..n-1 for a sculpted part: Lambert against the key light
    plus the shadows the part throws on itself (marched towards the light)."""
    zs = ndi.gaussian_filter(np.where(mask, z, 0.0).astype(float), smooth) if smooth > 0 else z.astype(float)
    gy, gx = np.gradient(zs)
    lam = (-gx * LIGHT[0] - gy * LIGHT[1] + LIGHT[2]) / np.sqrt(gx * gx + gy * gy + 1.0)
    lxy = float(np.hypot(LIGHT[0], LIGHT[1]))
    ux, uy = LIGHT[0] / lxy, LIGHT[1] / lxy
    rise = LIGHT[2] / lxy
    zin = np.where(mask, zs, -1e3)
    sh = np.zeros(mask.shape, bool)
    for k in range(1, 17):
        zz = ndi.shift(zin, (-uy * k, -ux * k), order=1, mode="constant", cval=-1e3)
        sh |= zz > zs + k * rise + 0.7
    lam = np.where(sh, lam * shade, lam) + lit
    cuts = th or DEFAULT_TH[n]
    idx = np.zeros(mask.shape, int)
    for t in cuts:
        idx += lam >= t
    return idx


# --------------------------------------------------------------------------- backdrop
#: Slope of every diagonal on the cards: px of x per px of y (a "/" lean).
LEAN = 0.62


def backdrop(letter: str, stripe: str | None = None, veteran: bool = False) -> Image.Image:
    """The CARD_W x CARD_H card behind a figure. letter: the act accent ramp (M, T
    or V). stripe: a palette key for the veteran form's tint stripe."""
    w, h = CARD_W, CARD_H
    c = pix.Canvas(w, h)
    img = np.full((h, w), "", dtype=object)
    # u runs along x with the lean taken out, so u = const is one "/" line.
    u = c.X + (c.Y - h) * LEAN
    shape = (u < w - 8) & (c.X < w) & (c.X >= 0)
    r1, r2, r3, r4 = ("%s%d" % (letter, k) for k in (1, 2, 3, 4))
    img[shape] = "N1"
    # A ground tone for the lettering side: Soot with ramp-1 hatching.
    body = shape.copy()
    img[body & (u >= 150)] = "N2"
    img[body & (u < 150)] = r1
    # The band behind the figure.
    img[body & (u >= 22) & (u < 128)] = r2
    img[body & (u >= 44) & (u < 104)] = r3
    img[body & (u >= 62) & (u < 70)] = r4
    img[body & (u >= 76) & (u < 78)] = r4
    # Stepped teeth where the band meets the lettering side (a print edge,
    # not a gradient): 4 px blocks, alternate rows.
    yy = (c.Y // 4).astype(int)
    img[body & (u >= 128) & (u < 136) & (yy % 2 == 0)] = r2
    img[body & (u >= 136) & (u < 150) & (yy % 2 == 0)] = r1
    img[body & (u >= 150) & (u < 158) & (yy % 2 == 1)] = r1
    # Speed lines running out across the lettering side, thinner as they go.
    for u0, width, y0, y1, key in ((170, 3, 0, 96, r1), (184, 1, 14, 96, r1), (206, 2, 0, 58, r1),
                                   (232, 1, 30, 96, r1), (262, 1, 0, 44, r1), (288, 2, 52, 96, r1),
                                   (316, 1, 8, 70, r1), (340, 1, 40, 96, r1)):
        img[body & (u >= u0) & (u < u0 + width) & (c.Y >= y0) & (c.Y < y1)] = key
    if stripe:
        img[body & (u >= 12) & (u < 16)] = stripe
        img[body & (u >= 18) & (u < 19)] = stripe
    # Frame: Ink outside, a lit inner line on top, a ramp-2 one at the foot.
    p = np.pad(shape, 1)
    inner_edge = shape & (~p[:-2, 1:-1] | ~p[2:, 1:-1] | ~p[1:-1, :-2] | ~p[1:-1, 2:])
    img[inner_edge] = "N1"
    shape2 = shape & ~inner_edge
    p2 = np.pad(shape2, 1)
    top_line = shape2 & ~p2[:-2, 1:-1]
    foot_line = shape2 & ~p2[2:, 1:-1]
    end_line = shape2 & ~p2[1:-1, 2:] & ~foot_line & ~top_line
    img[top_line] = r4
    img[foot_line] = r2
    img[end_line] = r3
    if veteran:
        # Three chevrons by the slanted end: the Veteran mark.
        for k in range(3):
            x0 = w - 44 + k * 7
            for d in range(4):
                for t in range(2):
                    for yy_, xx_ in ((80 + d, x0 + d + t), (87 - d, x0 + d + t)):
                        if shape2[yy_, xx_]:
                            img[yy_, xx_] = "F5"
    return pix.to_image(img, shape)


# --------------------------------------------------------------------------- checks
def census(im: Image.Image) -> dict:
    a = np.array(im.convert("RGBA"))
    op = a[..., 3] == 255
    assert ((a[..., 3] == 0) | op).all(), "alpha must be 0 or 255"
    cols, counts = np.unique(a[op][:, :3], axis=0, return_counts=True)
    return {tuple(int(v) for v in c): int(n) for c, n in zip(cols, counts)}


def check_palette(im: Image.Image, accent: str | None, name: str = "") -> int:
    ok = pix.allowed(accent)
    bad = {c: n for c, n in census(im).items() if c not in ok}
    assert not bad, "%s: off-palette %s" % (name, bad)
    return len(census(im))


def orphans(im: Image.Image) -> int:
    """Opaque pixels with no 8-neighbour of their own colour."""
    a = np.array(im.convert("RGBA")).astype(int)
    key = a[..., 0] * 65536 + a[..., 1] * 256 + a[..., 2]
    key[a[..., 3] == 0] = -1
    p = np.pad(key, 1, constant_values=-2)
    same = np.zeros(key.shape, int)
    for dy in (0, 1, 2):
        for dx in (0, 1, 2):
            if dx == 1 and dy == 1:
                continue
            same += p[dy:dy + key.shape[0], dx:dx + key.shape[1]] == key
    return int(((same == 0) & (key >= 0)).sum())
