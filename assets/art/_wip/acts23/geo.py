"""geo.py: a keyed, periodic pixel canvas for the round 3 Acts 2 and 3
parallax layers (same hand as Act 1's code-drawn masonry, a2r3/vault.py).

Every pixel holds a palette key (art bible 4.1 and 4.2 ids) or nothing
(transparent). Shapes are numpy masks over grids that wrap in x every 640 px,
so a layer built from periodic shapes tiles without a seam by construction.
"""
from __future__ import annotations

import math

import numpy as np
from PIL import Image

import pix

W = 640


def h3(*v):
    """Stable small hash (FNV then a murmur finaliser)."""
    x = 2166136261
    for n in v:
        x = ((x ^ (int(n) & 0xFFFFFFFF)) * 16777619) & 0xFFFFFFFF
    x ^= x >> 16
    x = (x * 0x85EBCA6B) & 0xFFFFFFFF
    x ^= x >> 13
    x = (x * 0xC2B2AE35) & 0xFFFFFFFF
    x ^= x >> 16
    return x


class Layer:
    """A 640 x h layer of palette keys ('' = transparent)."""

    def __init__(self, h=360, fill=None):
        self.h = h
        self.k = np.full((h, W), fill or "", dtype=object)
        ys, xs = np.mgrid[0:h, 0:W]
        self.X = xs.astype(float) + 0.5
        self.Y = ys.astype(float) + 0.5
        self.XI = xs
        self.YI = ys

    # ---------------------------------------------------------------- masks
    def dxp(self, cx):
        """Periodic signed x distance from cx (pixel centres)."""
        return ((self.X - cx + W / 2) % W) - W / 2

    def rect(self, x0, y0, x1, y1, periodic=True):
        if periodic:
            w = x1 - x0
            dx = (self.X - x0) % W
            return (dx < w) & (self.Y >= y0) & (self.Y < y1)
        return (self.X >= x0) & (self.X < x1) & (self.Y >= y0) & (self.Y < y1)

    def ellipse(self, cx, cy, rx, ry):
        dx = self.dxp(cx)
        return (dx / max(rx, 0.01)) ** 2 + ((self.Y - cy) / max(ry, 0.01)) ** 2 <= 1.0

    def disc(self, cx, cy, r):
        return self.ellipse(cx, cy, r, r)

    def ring(self, cx, cy, r_out, r_in):
        return self.disc(cx, cy, r_out) & ~self.disc(cx, cy, r_in)

    def poly(self, pts):
        """Even-odd polygon fill (not periodic; keep shapes inside 0..640 or
        draw them twice)."""
        inside = np.zeros((self.h, W), bool)
        n = len(pts)
        X, Y = self.X, self.Y
        for i in range(n):
            x0, y0 = pts[i]
            x1, y1 = pts[(i + 1) % n]
            if y0 == y1:
                continue
            cond = ((y0 <= Y) & (Y < y1)) | ((y1 <= Y) & (Y < y0))
            xint = x0 + (Y - y0) * (x1 - x0) / (y1 - y0)
            inside ^= cond & (X < xint)
        return inside

    def polyp(self, pts):
        """Polygon repeated at -640, 0 and +640 (periodic)."""
        m = np.zeros((self.h, W), bool)
        for off in (-W, 0, W):
            m |= self.poly([(x + off, y) for x, y in pts])
        return m

    def line(self, p0, p1, width=1.0):
        (x0, y0), (x1, y1) = p0, p1
        vx, vy = x1 - x0, y1 - y0
        ll = vx * vx + vy * vy
        dx = ((self.X - x0 + W / 2) % W) - W / 2
        dy = self.Y - y0
        t = np.clip((dx * vx + dy * vy) / max(ll, 1e-6), 0, 1)
        px, py = t * vx, t * vy
        return (dx - px) ** 2 + (dy - py) ** 2 <= (width / 2.0) ** 2 + 0.01

    # ---------------------------------------------------------------- paint
    def put(self, mask, key):
        self.k[mask] = key

    def px(self, x, y, key):
        x = int(x) % W
        y = int(y)
        if 0 <= y < self.h:
            self.k[y, x] = key

    def clear(self, mask):
        self.k[mask] = ""

    def remap(self, mask, mapping):
        """Replace keys inside mask by mapping (dict key -> key)."""
        for a, b in mapping.items():
            self.k[mask & (self.k == a)] = b

    def has(self):
        return self.k != ""

    def image(self, opaque=False):
        a = np.zeros((self.h, W, 4), np.uint8)
        for key in set(self.k.ravel().tolist()):
            if not key:
                continue
            sel = self.k == key
            a[sel, :3] = pix.RGB[key]
            a[sel, 3] = 255
        im = Image.fromarray(a, "RGBA")
        return im


def from_image(path):
    """Loads a palette image back into a Layer of keys."""
    im = np.array(Image.open(path).convert("RGBA"))
    inv = {v: k for k, v in pix.RGB.items()}
    L = Layer(im.shape[0])
    op = im[..., 3] == 255
    cols = np.unique(im[op][:, :3], axis=0)
    for c in cols:
        sel = op & (im[..., :3] == c).all(-1)
        L.k[sel] = inv[tuple(int(v) for v in c)]
    return L


def rel_lum(key):
    """Relative luminance (WCAG) of a palette key."""
    def lin(c):
        c = c / 255.0
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = pix.RGB[key]
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)


CAP = rel_lum("N4")


def ashlar(L, mask, bw, bh, body, joint, lit=None, dark=None, seed=0, dark_every=6, offset_rows=True, x0=0, y0=0,
           shade=None):
    """Coursed stone blocks (bw x bh, 1 px joints right and below) inside mask:
    lit = top row of each block, shade = bottom row, dark = an occasional
    darker block (one in dark_every)."""
    X = L.XI - x0
    Y = L.YI - y0
    course = np.floor_divide(Y, bh)
    off = np.where((course % 2 == 1) & offset_rows, bw // 2, 0)
    bx = np.floor_divide(X + off, bw)
    lx = np.mod(X + off, bw)
    ly = np.mod(Y, bh)
    out = np.full(L.k.shape, body, dtype=object)
    if dark:
        hv = np.vectorize(lambda a, b: h3(a % (W // bw if W % bw == 0 else 10 ** 6), b, seed))(bx, course)
        out[(hv % dark_every) == 0] = dark
    if lit:
        out[(ly == 0)] = lit
        if dark:
            out[(ly == 0) & ((hv % dark_every) == 0)] = body
    if shade:
        out[(ly == bh - 2)] = shade
    out[(ly == bh - 1) | (lx == bw - 1)] = joint
    L.k[mask] = out[mask]


def voussoir_arch(L, cx, spring, r, ring, n, body, joint, lit, soffit=None, key=True, open_key=None, x_clip=None,
                  alt=None, seed=0):
    """Round arch ring of n voussoirs above the springing row: joints radial,
    lit outer band on the upper ring (top light), soffit (inner 2 px) dark.
    open_key: what to put inside the intrados ('' clears, None leaves)."""
    dx = L.dxp(cx)
    dy = spring - L.Y
    d = np.hypot(dx, dy)
    above = L.Y <= spring
    th = np.arctan2(dy, dx)
    seg = math.pi / n
    kidx = np.floor(th / seg).astype(int)
    frac = (th - kidx * seg) * d
    ringm = above & (d >= r) & (d < r + ring)
    out = np.full(L.k.shape, body, dtype=object)
    if alt:
        hv = np.vectorize(lambda a: h3(a, seed))(kidx)
        out[(hv % 3) == 0] = alt
    depth = d - r
    out[(depth >= ring - 2) & (np.sin(th) > 0.25)] = lit
    if soffit:
        out[depth < 2] = soffit
    keystone = key & (kidx == n // 2)
    out[(frac < 1.0) & ~keystone] = joint
    L.k[ringm] = out[ringm]
    if key:
        kw = seg * (r + ring) / 2
        km = above & (np.abs(dx) < kw) & (d >= r + ring - 1) & (d < r + ring + 3)
        L.k[km] = body
        L.k[km & (d >= r + ring + 2)] = lit
    if open_key is not None:
        inner = above & (d < r)
        L.k[inner] = open_key
    return ringm


def isolated(L):
    """Count of 1 px clusters (8-connected, same key) per 1,000 opaque px."""
    from scipy import ndimage as ndi
    n = 0
    tot = int((L.k != "").sum())
    for key in set(L.k.ravel().tolist()):
        if not key:
            continue
        lab, cnt = ndi.label(L.k == key, structure=np.ones((3, 3)))
        if cnt:
            sizes = ndi.sum(np.ones_like(lab), lab, range(1, cnt + 1))
            n += int((np.array(sizes) == 1).sum())
    return n, 1000.0 * n / max(tot, 1)


def merge_singles(L, protect=()):
    """Merges 1 px clusters into their most common 4-neighbour key."""
    from scipy import ndimage as ndi
    k = L.k
    for key in set(k.ravel().tolist()):
        if not key or key in protect:
            continue
        lab, cnt = ndi.label(k == key, structure=np.ones((3, 3)))
        if not cnt:
            continue
        sizes = ndi.sum(np.ones_like(lab), lab, range(1, cnt + 1))
        for i in np.where(np.array(sizes) == 1)[0]:
            ys, xs = np.where(lab == i + 1)
            y, x = int(ys[0]), int(xs[0])
            nb = {}
            for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                yy, xx = y + dy, (x + dx) % W
                if 0 <= yy < L.h:
                    v = k[yy, xx]
                    if v != key:
                        nb[v] = nb.get(v, 0) + 1
            if nb:
                k[y, x] = max(nb, key=nb.get)
