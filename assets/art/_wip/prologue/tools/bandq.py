"""Material-banded quantiser for the prologue stills.

A source (1280 x 720) is median-smoothed and area-averaged to 640 x 360, as
scenepix does. Each output pixel is then given a material by rules (masks or
hue and chroma tests, first match wins), and takes the colour of that
material's ramp whose luminance is nearest the pixel's luminance after a
per-material levels stretch (lo and hi percentiles of the material's own
pixels map to the ramp's ends). Then scenepix's 3 x 3 majority filter and
minimum-cluster pass clean the speckle. Deterministic.
"""
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "asset-pipeline"))
sys.path.insert(0, HERE)
import scenepix  # noqa: E402
from pal import RGB  # noqa: E402


def small(src, w=640, h=360, median=5):
    im = Image.open(src).convert("RGB") if isinstance(src, str) else src.convert("RGB")
    sm = im.filter(ImageFilter.MedianFilter(median)) if median > 1 else im
    a = np.asarray(sm).astype(np.float32)
    return np.stack([np.asarray(Image.fromarray(a[..., c], mode="F").resize((w, h), Image.BOX)) for c in range(3)], -1)


def hue_chroma(arr):
    lab = scenepix.to_lab(arr)
    ch = np.hypot(lab[..., 1], lab[..., 2])
    hu = (np.degrees(np.arctan2(lab[..., 2], lab[..., 1])) + 360) % 360
    return lab[..., 0], hu, ch


def luma(a):
    return a[..., 0] * 0.299 + a[..., 1] * 0.587 + a[..., 2] * 0.114


def smooth_labels(lab, n, size, fixed=None):
    """Mode filter on a material label map: each pixel takes the material
    holding the most of its size x size window (regions, not speckle).
    fixed: mask of pixels whose label is never changed (the lights)."""
    r = size // 2
    votes = []
    for i in range(n):
        m = np.pad((lab == i).astype(np.float64), r, mode="edge")
        c = np.pad(m.cumsum(0).cumsum(1), ((1, 0), (1, 0)))
        k = 2 * r + 1
        votes.append(c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k])
    out = np.argmax(np.stack(votes), 0)
    if fixed is not None:
        out = np.where(fixed, lab, out)
    return out


def quantise(arr, materials, min_size=3, majority=1, keep=None, smooth=0, fixed=None):
    """materials: list of dicts {name, ramp: [palette names dark..light],
    mask: bool array (h, w), lo, hi (percentiles, default 2 and 98),
    gamma (default 1), lift (added to t, default 0)}. Earlier entries win.
    Pixels claimed by no material fall to the last entry."""
    h, w = arr.shape[:2]
    L = luma(arr)
    if smooth:
        lab = np.full((h, w), len(materials) - 1)
        done = np.zeros((h, w), bool)
        for i, m in enumerate(materials[:-1]):
            mm = m["mask"] & ~done
            lab[mm] = i
            done |= mm
        lab = smooth_labels(lab, len(materials), smooth, fixed)
        materials = [dict(m, mask=(lab == i)) for i, m in enumerate(materials)]
    claimed = np.zeros((h, w), bool)
    pal = []
    idx = np.zeros((h, w), np.int64)
    for i, m in enumerate(materials):
        mask = m["mask"] & ~claimed if i < len(materials) - 1 else ~claimed
        claimed |= mask
        cols = [RGB[n] for n in m["ramp"]]
        off = len(pal)
        pal += cols
        if not mask.any():
            continue
        vals = L[mask]
        if "quota" in m:
            # Rank mapping: the darkest quota[0] of the material's pixels
            # take ramp step 0, the next quota[1] step 1, and so on.
            cum = np.cumsum(m["quota"])[:-1] / np.sum(m["quota"]) * 100
            th = np.percentile(vals, cum)
            k = np.searchsorted(th, L)
            idx[mask] = (k + off)[mask]
            continue
        lo = np.percentile(vals, m.get("lo", 2))
        hi = np.percentile(vals, m.get("hi", 98))
        t = np.clip((L - lo) / max(hi - lo, 1.0), 0, 1) ** m.get("gamma", 1.0) + m.get("lift", 0.0)
        t = np.clip(t, 0, 1)
        # Ramp steps evenly spaced in t unless "stops" is given.
        n = len(cols)
        stops = np.array(m.get("stops", [(k + 0.5) / n for k in range(n)]))
        k = np.abs(t[..., None] - stops[None, None, :]).argmin(-1)
        idx[mask] = (k + off)[mask]
    alpha = np.ones((h, w), bool)
    idx = scenepix.majority(idx, alpha, majority, keep)
    idx, _ = scenepix.min_cluster(idx, alpha, min_size, keep)
    out = np.zeros((h, w, 4), np.uint8)
    out[..., :3] = np.array(pal, np.uint8)[idx]
    out[..., 3] = 255
    return out


def box(h, w, x0, y0, x1, y1):
    m = np.zeros((h, w), bool)
    m[max(0, y0):y1, max(0, x0):x1] = True
    return m


def poly_mask(h, w, pts):
    from PIL import ImageDraw
    im = Image.new("L", (w, h), 0)
    ImageDraw.Draw(im).polygon([tuple(p) for p in pts], fill=255)
    return np.asarray(im) > 0
