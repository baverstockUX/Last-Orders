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
    """flash is accepted for symmetry with render() and changes nothing."""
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
