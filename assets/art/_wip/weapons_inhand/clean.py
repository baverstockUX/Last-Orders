"""Strips the baked Shortsword (and optionally its smear) out of a Newcomer
frame and reports where the hand holds it, so another weapon can be drawn
in the same hand. Palette indices are pix.py names."""
from __future__ import annotations
import math
import numpy as np
from scipy import ndimage as ndi

N1 = (14, 10, 18)
STEEL = [(106, 94, 110), (152, 140, 148), (203, 191, 184), (244, 237, 225)]
N8 = (244, 237, 225)
W6 = (242, 207, 140)
EIGHT = np.ones((3, 3), bool)


def is_col(f, c):
    return (f[..., 0] == c[0]) & (f[..., 1] == c[1]) & (f[..., 2] == c[2]) & (f[..., 3] > 0)


def mask_of(f, cols):
    m = np.zeros(f.shape[:2], bool)
    for c in cols:
        m |= is_col(f, c)
    return m


def blade_component(f):
    """Largest-extent steel component (the sword, with its smear if joined)."""
    st = mask_of(f, STEEL)
    lab, n = ndi.label(st, structure=EIGHT)
    best, ext_best = None, 0
    for i in range(1, n + 1):
        ys, xs = np.where(lab == i)
        ext = max(xs.max() - xs.min(), ys.max() - ys.min()) + 1
        if ext > ext_best:
            best, ext_best = lab == i, ext
    return best if ext_best >= 5 else np.zeros(st.shape, bool)


def smear_mask(f, min_n8=40):
    """Baked smear arc: N8 + W6 components holding at least `min_n8` N8
    pixels (a flash-lit blade holds about 20, so it is not a smear)."""
    m = mask_of(f, [N8, W6])
    lab, n = ndi.label(m, structure=EIGHT)
    out = np.zeros(m.shape, bool)
    for i in range(1, n + 1):
        comp = lab == i
        if (comp & is_col(f, N8)).sum() >= min_n8:
            out |= comp
    return out


def geometry(f, comp=None):
    """(hand, angle_deg, length) of the blade: hand is the near end of the
    blade pulled 1.5 px back towards the body."""
    comp = blade_component(f) if comp is None else comp
    body = (f[..., 3] > 0) & ~comp
    by, bx = np.where(body)
    centre = np.array([bx.mean(), by.mean()])
    ys, xs = np.where(comp)
    pts = np.stack([xs, ys], 1).astype(float) + 0.5
    mu = pts.mean(0)
    _, _, vt = np.linalg.svd(pts - mu)
    d = vt[0]
    t = (pts - mu) @ d
    a, b = mu + d * t.min(), mu + d * t.max()
    if np.hypot(*(a - centre)) > np.hypot(*(b - centre)):
        a, b = b, a
    u = (b - a) / max(np.hypot(*(b - a)), 1e-6)
    hand = a - u * 1.5
    return (float(hand[0]), float(hand[1])), math.degrees(math.atan2(u[1], u[0])), float(np.hypot(*(b - a)))


def fill_holes(img, hole):
    """Fills pixels of `hole` that sit inside the figure with the majority
    non-Ink neighbour colour; the rest become transparent."""
    out = img.copy()
    out[hole] = 0
    h, w = hole.shape
    todo = list(zip(*np.where(hole)))
    for _ in range(4):
        rest = []
        for y, x in todo:
            cols = {}
            n_op = 0
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    yy, xx = y + dy, x + dx
                    if (dy or dx) and 0 <= yy < h and 0 <= xx < w and out[yy, xx, 3] and not hole[yy, xx]:
                        n_op += 1
                        c = tuple(out[yy, xx, :3])
                        if c != N1:
                            cols[c] = cols.get(c, 0) + 1
            if n_op >= 6 and cols:
                c = max(cols, key=cols.get)
                out[y, x, :3] = c
                out[y, x, 3] = 255
            else:
                rest.append((y, x))
        todo = rest
    return out


def reoutline(img):
    """Drops Ink pixels that no longer touch colour, then adds a 1 px Ink
    outline (4-neighbour) round every coloured pixel."""
    op = img[..., 3] > 0
    ink = op & is_col(img, N1)
    colour = op & ~ink
    near = ndi.binary_dilation(colour, structure=EIGHT)
    out = img.copy()
    out[ink & ~near] = 0
    op = out[..., 3] > 0
    ring = ndi.binary_dilation(colour, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], bool)) & ~op
    out[ring] = (*N1, 255)
    return out


def bits_near(f, comp, hand, r=7.0, max_px=12):
    """Small steel clusters (the old pommel, a guard tip) within r px of the hand."""
    st = mask_of(f, STEEL) & ~comp
    lab, n = ndi.label(st, structure=EIGHT)
    out = np.zeros(st.shape, bool)
    for i in range(1, n + 1):
        ys, xs = np.where(lab == i)
        if len(xs) <= max_px and np.min(np.hypot(xs + 0.5 - hand[0], ys + 0.5 - hand[1])) <= r:
            out |= lab == i
    return out


def strip_weapon(f, hand=None):
    """The frame with the sword, its smear and any small steel bits by the
    hand removed (holes inside the figure filled, outline redrawn)."""
    comp = blade_component(f)
    sm = smear_mask(f)
    rm = comp | sm
    if hand is not None:
        rm |= bits_near(f, comp, hand)
    out = reoutline(fill_holes(f, rm))
    return drop_specks(out), comp, sm


def drop_specks(img, max_px=6):
    """Removes detached clusters of a few pixels (leftover streak specks)."""
    op = img[..., 3] > 0
    lab, n = ndi.label(op, structure=EIGHT)
    out = img.copy()
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() <= max_px:
            out[m] = 0
    return out
