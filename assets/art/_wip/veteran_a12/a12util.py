"""Helpers for the round 2 revision of the Act 1 and 2 Veteran enemies.

Kept here (not in ../acts23) so the shared rig stays untouched.

ScaledFrame: a pix.Frame whose drawing coordinates are scaled about a
pivot, so a figure drawn in one module's coordinates can be shrunk without
re-authoring every point (keg_hound round 2: 63 x 34 px to about 50 x 27).

finish(): pixel post-pass on a rendered frame:
- Ink N1 that does not touch the outside of the silhouette (enclosed
  between legs, at joints) is repainted in the local dark tone (art bible
  8.2: interior lines never Ink);

jaw_smear(): a smear made of two tapered arcs that converge at the front
(a bite or a pinch, not a sword crescent).
"""
from __future__ import annotations

import math

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

import pix

INK = pix.RGB["N1"]


class ScaledFrame(pix.Frame):
    """Frame with drawing coordinates (dx, dy) mapped to pixels by
    pixel = A + (d - D) * S, where A is the pixel pivot and D the drawing
    pivot. px() takes drawing coordinates; pp() takes pixel coordinates."""

    def __init__(self, w, h, S, A, D):
        super().__init__(w, h)
        self.S, self.A, self.D = S, A, D
        self.c.X = D[0] + 0.5 + (self.c.X - A[0] - 0.5) / S
        self.c.Y = D[1] + 0.5 + (self.c.Y - A[1] - 0.5) / S

    def to_px(self, x, y):
        return (int(math.floor(self.A[0] + 0.5 + (x + 0.5 - self.D[0] - 0.5) * self.S)),
                int(math.floor(self.A[1] + 0.5 + (y + 0.5 - self.D[1] - 0.5) * self.S)))

    def px(self, x, y, key, post=False):
        q = self.to_px(x, y)
        super().px(q[0], q[1], key, post)

    def pp(self, x, y, key, post=False):
        super().px(int(x), int(y), key, post)


def exterior(alpha):
    """Transparent pixels connected (4-way) to the canvas border."""
    clear = alpha == 0
    lab, n = ndi.label(clear)
    if n == 0:
        return np.zeros_like(clear)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    return np.isin(lab, list(border))


def finish(img: Image.Image, dark: str, flash=False) -> Image.Image:
    """flash: the frame is a Candle-white tell frame, so enclosed gaps are
    filled with Candle too (round 3: no dark specks inside a flash frame)."""
    if flash:
        dark = "N8"
    arr = np.array(img)
    al = arr[..., 3]
    ext = exterior(al)
    p = np.pad(ext, 1)
    near_ext4 = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    ink = (al == 255) & np.all(arr[..., :3] == INK, axis=-1)
    inner = ink & ~near_ext4
    arr[inner, :3] = pix.RGB[dark]
    # enclosed holes (see-through gaps between legs) are filled with the dark tone
    hole = (al == 0) & ~ext
    arr[hole, :3] = pix.RGB[dark]
    arr[hole, 3] = 255
    return Image.fromarray(arr, "RGBA")


def arc_mask(c, centre, r, a0, a1, w0=1.0, w1=2.2):
    """A tapered arc: thin (w0) at both ends, w1 wide in the middle. Angles in
    degrees, 0 = right, 90 = down, swept from a0 to a1."""
    cx, cy = centre
    ang = np.degrees(np.arctan2(c.Y - cy, c.X - cx)) % 360
    d = np.hypot(c.X - cx, c.Y - cy)
    span = (a1 - a0) % 360
    t = ((ang - a0) % 360) / max(span, 1)
    inarc = ((ang - a0) % 360) <= span
    wid = w0 + (w1 - w0) * np.sin(np.clip(t, 0, 1) * math.pi)
    return inarc & (d <= r) & (d >= r - wid)


def jaw_smear(f, centre, r, gape=80, outer="N8", inner="N7", w=2.4, direction=0.0):
    """Two arcs round the hinge (centre) converging on the bite direction:
    the upper jaw's tip path swept from direction - gape to direction - 6
    degrees, the lower one from direction + 6 to direction + gape/2 (the
    lower jaw travels less). Written after the outline, so the arcs read as
    motion over any background."""
    c = f.c
    d = direction
    up = arc_mask(c, centre, r, (d - gape) % 360, (d - 6) % 360, 0.8, w)
    lo = arc_mask(c, centre, r, (d + 6) % 360, (d + gape * 0.5) % 360, 0.8, w * 0.8)
    m = up | lo
    f.post(m, inner)
    # the outer rim of each arc in the brighter colour
    rim = m & (np.hypot(c.X - centre[0], c.Y - centre[1]) > r - 1.0)
    f.post(rim, outer)
    return m


# --------------------------------------------------------------------------- round 3
# Hand-placed pixel templates. At 25 to 30 px a head, a claw or a tap reads
# better hand-placed than built from shaded ellipses (critic-a12-r2-A/B: the
# hound's head and collar, the crab's claw), so these parts are authored as
# small character grids and stamped as overlays: they join the silhouette,
# so the Ink outline is drawn round them like any other part.

def tpl(rows, legend):
    """Character grid -> {(x, y): colour key}; '.' and ' ' are empty."""
    out = {}
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in ". ":
                continue
            out[(x, y)] = legend[ch]
    return out


def rotate_tpl(t, deg, pivot):
    """Rotates a template about pivot (template coordinates) by deg
    (positive = clockwise on screen) with an 8x supersampled nearest
    lookup, so 1 px lines survive (RotSprite-lite)."""
    if not deg:
        return dict(t)
    a = math.radians(deg)
    ca, sa = math.cos(a), math.sin(a)
    xs = [p[0] for p in t]
    ys = [p[1] for p in t]
    R = int(max(max(xs) - min(xs), max(ys) - min(ys)) + 4)
    out = {}
    px0, py0 = pivot
    for oy in range(int(py0) - R, int(py0) + R + 1):
        for ox in range(int(px0) - R, int(px0) + R + 1):
            votes = {}
            for sy in range(4):
                for sx in range(4):
                    X = ox + (sx + 0.5) / 4 - px0 - 0.5
                    Y = oy + (sy + 0.5) / 4 - py0 - 0.5
                    # inverse rotation
                    x = X * ca + Y * sa + px0 + 0.5
                    y = -X * sa + Y * ca + py0 + 0.5
                    k = t.get((int(math.floor(x)), int(math.floor(y))))
                    if k is not None:
                        votes[k] = votes.get(k, 0) + 1
            if sum(votes.values()) >= 8:
                out[(ox, oy)] = max(votes, key=lambda kk: (votes[kk], kk == "F3"))
    return out


def stamp(f, t, x0, y0, post=False):
    """Writes a template at pixel (x0, y0) (template origin) on a pix.Frame;
    on a ScaledFrame use pixel coordinates (pp)."""
    put = f.pp if hasattr(f, "pp") else f.px
    for (x, y), k in t.items():
        put(int(x0 + x), int(y0 + y), k, post)
