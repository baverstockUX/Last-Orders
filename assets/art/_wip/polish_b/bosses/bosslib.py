"""bosslib.py: shared helpers for the polish B boss rigs (Lantern-Keeper, the
Croupier, the Rat King's throne). Builds on the Acts 2 and 3 rig
(assets/art/_wip/acts23: pix.py, enemies/rig.py); every pixel written is a
palette key and alpha is 0 or 255.
"""
from __future__ import annotations

import math
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
RIG = os.path.join(ROOT, "assets", "art", "_wip", "acts23")
sys.path.insert(0, RIG)
import pix  # noqa: E402
from enemies.rig import ik, glint, smear, tube, catmull  # noqa: E402,F401


def chain(f, c, pts, r=1.5, mat=None, rust="W2", bright="N6", mid="N4", step=3, post=False, phase=0):
    """A chain along the smooth curve through pts: a dark tube carrying
    alternate light and dark links `step` px long (a rust link now and then),
    so it reads as links rather than studs."""
    mat = mat or pix.Mat(["N2", "N3", "N4"], line="N1", hl=False, side=False, flat=True)
    m, curve = tube(c, pts, r, r)
    if post:
        f.post(m, "N2")
    else:
        f.add(m, mat, shadow=0, rim=False, clean=False)
    put = f.post if post else f.over
    acc = 0.0
    k = phase
    seg = [curve[0]]
    inner = max(0.8, r - 0.9)
    for i in range(1, len(curve)):
        acc += math.hypot(curve[i][0] - curve[i - 1][0], curve[i][1] - curve[i - 1][1])
        seg.append(curve[i])
        if acc >= step or i == len(curve) - 1:
            if len(seg) >= 2 and k % 2 == 0:
                lm = c.empty()
                for j in range(len(seg) - 1):
                    lm |= c.capsule(seg[j], seg[j + 1], inner)
                put(lm & m, rust if k % 10 == 6 else bright)
            elif len(seg) >= 2:
                mid_pt = seg[len(seg) // 2]
                put(c.ellipse(mid_pt[0], mid_pt[1], 0.9, 0.9) & m, mid)
            seg = [curve[i]]
            acc = 0.0
            k += 1
    return m, curve


_FLAT = {}


def flat(f, mask, key):
    """A one-colour detail as a real layer (unlike Frame.over, later parts
    cover it): cuffs, soles, lit edges on limbs that pass behind the body."""
    if key not in _FLAT:
        _FLAT[key] = pix.Mat([key], line=key, hl=False, side=False, flat=True)
    f.add(mask, _FLAT[key], shadow=0, line=False, rim=False, clean=False, cast=False)


def dust(f, c, x, y, size=1.0, key="N5", key2="N6"):
    """A small ground puff (post layer): two lobes and a hot edge."""
    m = c.ellipse(x, y - 3 * size, 6 * size, 4 * size) | c.ellipse(x + 6 * size, y - 2 * size, 4 * size, 3 * size)
    f.post(m, key)
    f.post(c.ellipse(x - 1 * size, y - 4.5 * size, 3.5 * size, 2 * size) & m, key2)


def spark(f, x, y, key="F6", arms=1):
    """A 1 px plus spark (post layer)."""
    f.px(int(x), int(y), key, post=True)
    for d in range(1, arms + 1):
        for ox, oy in ((d, 0), (-d, 0), (0, d), (0, -d)):
            f.px(int(x) + ox, int(y) + oy, "F5", post=True)


def strokes(f, c, segs, key, clip=None, width=1.0):
    """Hand-placed fold or strand lines (overlay), clipped to a mask."""
    m = c.empty()
    for a, b in segs:
        m |= c.line(a, b, width)
    if clip is not None:
        m &= clip
    f.over(m, key)
    return m


def composite(layers, size):
    """Alpha-composites rendered frames (alpha 0 or 255 only)."""
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    for im, off in layers:
        out.alpha_composite(im, off)
    return out


def bottom_row(img):
    a = np.array(img)[..., 3]
    ys = np.where((a == 255).any(axis=1))[0]
    return int(ys[-1]) if len(ys) else -1
