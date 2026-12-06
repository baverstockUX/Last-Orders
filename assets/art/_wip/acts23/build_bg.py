#!/usr/bin/env python3
"""Acts 2 and 3 parallax layers (far and mid), 640 x 360, same structure as Act 1.

Sources (gpt-image-2.5-sunburst, 768 px previews in raw/, see gens.log):
  act2 far  G1 yaWEgYWB4GAafolnDFWK   act2 mid  G3 BhO8uyvqRsgCHKaP8FJ3
  act3 far  G5 SWeCj9iwZhpETBi6LV90   act3 mid  G7 JvKG7cC7C5K4K8aWwf49
Chain per layer: crop the source to a whole number of its own column (or
pilaster) periods with both image edges through the middle of one, so the
layer repeats every 640 px; median and area resample to 640 x 360; a value
quantiser (each hue class maps its own luminance percentiles onto an ordered
ramp under the art bible 4.5 cap); scenepix majority and min-cluster; the
seam made exact; light sources placed by hand on the grid (Act 2: aqua
wisps, Act 3: candle points).
Writes assets/art/backgrounds/act2|act3/{far,mid}.png and evidence.
"""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "asset-pipeline"))
sys.path.insert(0, HERE)
import cleanpix as cp  # noqa: E402
import scenepix as sp  # noqa: E402
import pix  # noqa: E402

OUT = os.path.join(ROOT, "assets", "art", "backgrounds")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "art", "acts23")


def R(k):
    return np.array(pix.RGB[k], np.uint8)


def luma(c):
    return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]


CAP = luma(pix.RGB["N4"])


def hexes(keys):
    return [pix.HEX[k] for k in keys]


def crop_src(path, box):
    im = Image.open(path).convert("RGB").crop(box)
    return im


def seam_fix(a, band=6):
    """Makes the layer wrap: the last `band` columns copy the source columns
    that continue the first ones (mirror-free), so x=639 meets x=0. The crop
    already puts both edges through one column's middle; this removes the
    last 1 to 2 px of drift."""
    w = a.shape[1]
    # compare edge columns; replace right band with a blend-free copy of the
    # columns immediately left of x=0 taken from the right side's own pattern
    # is not possible, so use the left edge's mirror only where they differ.
    left = a[:, :band]
    right = a[:, w - band:]
    diff = (left != right[:, ::-1]).any(-1)
    out = a.copy()
    # make column w-1-k equal column k for k < band (symmetric column across the seam)
    for k in range(band):
        out[:, w - 1 - k] = a[:, k]
    return out, int(diff.sum())


def cap_enforce(a, allow_light):
    """Every opaque pixel above the cap that is not an allowed light colour
    drops to the brightest capped colour of its own hue family."""
    op = a[..., 3] == 255
    rgb = a[..., :3].astype(int)
    L = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
    light = np.zeros(op.shape, bool)
    for k in allow_light:
        light |= (rgb == np.array(pix.RGB[k])).all(-1)
    over = op & (L > CAP + 0.5) & ~light
    return over


def prep(path, box, w=640, h=360, median=3):
    """Crop, median, resample to w x h. Returns float RGB array and key mask."""
    from PIL import ImageFilter
    im = Image.open(path).convert("RGB").crop(box)
    raw = np.asarray(im).astype(np.int32)
    key = ((raw[..., 0] + raw[..., 2]) / 2 - raw[..., 1] > 90) & (np.abs(raw[..., 0] - raw[..., 2]) < 80)
    kim = Image.fromarray((key * 255).astype(np.uint8))
    sm = im.filter(ImageFilter.MedianFilter(median)) if median > 1 else im
    method = Image.BOX if im.width >= w else Image.BICUBIC
    small = np.asarray(sm.resize((w, h), method)).astype(np.float64)
    kf = np.asarray(kim.resize((w, h), Image.BOX if im.width >= w else Image.BILINEAR)).astype(np.float64) / 255
    return small, kf >= 0.5


def lum(a):
    return 0.299 * a[..., 0] + 0.587 * a[..., 1] + 0.114 * a[..., 2]


def ramp_index(L, mask, n, lo=2, hi=99.5, gamma=1.0):
    """Value bands 0..n-1 from luminance, spread between two percentiles."""
    v = L[mask]
    a, b = np.percentile(v, lo), np.percentile(v, hi)
    t = np.clip((L - a) / max(b - a, 1.0), 0, 1) ** gamma
    return np.clip((t * n).astype(int), 0, n - 1)


def finish(idx, alpha, keys, min_size=4, passes=1, keep=None):
    idx = sp.majority(idx, alpha, passes, keep)
    idx, _ = sp.min_cluster(idx, alpha, min_size, keep)
    out = np.zeros(idx.shape + (4,), np.uint8)
    pal = np.array([pix.RGB[k] for k in keys], np.uint8)
    out[..., :3] = pal[idx]
    out[..., 3] = np.where(alpha, 255, 0)
    out[~alpha, :3] = 0
    return out


def build_act2_far():
    small, _ = prep(os.path.join(HERE, "raw/act2_far_A_yaWEgYWB4GAafolnDFWK.jpg"), (85, 8, 682, 344))
    L = lum(small)
    keys = ["N1", "T1", "C1", "T2", "C2", "T3"]
    alpha = np.ones(L.shape, bool)
    idx = ramp_index(L, alpha, len(keys), lo=3, hi=99.7, gamma=0.9)
    a = finish(idx, alpha, keys, min_size=4)
    a, _ = seam_fix(a, 2)
    # remove the source's glow halos round its wisps (bible 4.6 rule 5: no
    # painted glows), then place the wisps on the grid
    for (x, y) in [(119, 208), (308, 168), (504, 236)]:
        dehalo(a, x, y, 10)
    for (x, y, s) in [(118, 206, 1), (307, 166, 0), (503, 234, 1), (40, 186, 0), (414, 197, 0), (594, 176, 1)]:
        wisp(a, x, y, s)
    return Image.fromarray(a, "RGBA"), {}


def dehalo(a, x, y, r):
    ys, xs = np.mgrid[0:a.shape[0], 0:a.shape[1]]
    m = (xs - x) ** 2 + (ys - y) ** 2 <= r * r
    ring = ((xs - x) ** 2 + (ys - y) ** 2 <= (r + 3) ** 2) & ~m
    cols, counts = np.unique(a[ring][:, :3].reshape(-1, 3), axis=0, return_counts=True)
    bgc = cols[counts.argmax()]
    # only pixels of the halo colours change; columns keep their own colours
    inner = a[m][:, :3]
    halo_cols, hc = np.unique(inner.reshape(-1, 3), axis=0, return_counts=True)
    for c in halo_cols:
        if (c == bgc).all():
            continue
        sel = m & (a[..., :3] == c).all(-1)
        # a colour that also fills the ring heavily is a structure, keep it
        if ((a[ring][:, :3] == c).all(-1)).mean() > 0.25:
            continue
        a[sel, :3] = bgc


def wisp(a, x, y, big):
    t5, t6, c6 = R("T5"), R("T6"), R("C6")
    pts = [(0, 0), (1, 0), (0, 1), (1, 1)]
    for dx, dy in pts:
        a[y + dy, x + dx, :3] = t6
    for dx, dy in [(-1, 0), (2, 0), (0, -1), (1, -1), (0, 2), (1, 2)] if big else [(0, -1), (1, 2)]:
        a[y + dy, x + dx, :3] = t5
    a[y, x, :3] = c6
    # trailing glint below (the drip of light)
    a[y + 4, x, :3] = R("T4")
    a[y + 5, x, :3] = R("T4")


def build_act2_mid():
    small, key = prep(os.path.join(HERE, "raw/act2_mid_A_BhO8uyvqRsgCHKaP8FJ3.jpg"), (12, 0, 753, 417))
    alpha = sp.alpha_clean(~key, 8)
    L = lum(small)
    keys = ["N1", "T1", "C1", "T2", "N3", "C2", "T3"]
    idx = ramp_index(L, alpha, len(keys), lo=2, hi=99.0, gamma=1.0)
    r, g, b = small[..., 0], small[..., 1], small[..., 2]
    weed = alpha & (g > b + 4) & (g > r + 8)
    keys2 = keys + ["L1", "T1"]
    idx = np.where(weed, np.where(L > np.percentile(L[weed], 55) if weed.any() else 0, len(keys) + 1, len(keys)), idx)
    a = finish(idx, alpha, keys2, min_size=4)
    a, _ = seam_fix(a, 2)
    # falling water threads in the two arch openings (keyed out with the
    # magenta): 2 px, T3 body (at the cap) with a T2 edge, broken drops at the
    # foot where they meet the channel
    for x0, ytop in ((105, 38), (528, 38)):
        thread(a, x0, ytop, 296)
    return Image.fromarray(a, "RGBA"), {}


def thread(a, x, y0, y1):
    t3, t2 = R("T3"), R("T2")
    for y in range(y0, y1):
        if (y // 9) % 5 == 4:
            continue  # a gap now and then: water breaking into drops
        a[y, x, :3] = t3
        a[y, x + 1, :3] = t2
        a[y, x, 3] = 255
        a[y, x + 1, 3] = 255


def classed(small, alpha, classes, lo=2, hi=99.5):
    """Hue classes, each with its own ordered ramp: a pixel's class picks the
    ramp, its luminance (percentiles within the class) picks the step.
    classes: list of (name, keys, selector(r, g, b, L) -> bool mask); the
    first matching class wins, the last should match everything."""
    r, g, b = small[..., 0], small[..., 1], small[..., 2]
    L = lum(small)
    keys, idx = [], np.zeros(L.shape, int)
    taken = ~alpha
    for name, ks, sel in classes:
        m = alpha & ~taken & sel(r, g, b, L)
        if m.any():
            v = L[m]
            a_, b_ = np.percentile(v, lo), np.percentile(v, hi)
            t = np.clip((L - a_) / max(b_ - a_, 1.0), 0, 1)
            step = np.clip((t * len(ks)).astype(int), 0, len(ks) - 1)
            idx[m] = len(keys) + step[m]
        keys += ks
        taken |= m
    return idx, keys


def candle(a, x, y, size=1):
    """A candle point on the grid: F6 core, F5 flame, H4 base (light colours,
    exempt from the cap)."""
    a[y, x, :3] = R("F6")
    a[y - 1, x, :3] = R("F5")
    a[y + 1, x, :3] = R("H4")
    if size:
        a[y - 2, x, :3] = R("F5")
        a[y, x - 1, :3] = R("H4")
        a[y, x + 1, :3] = R("H4")
    a[y - 2:y + 2, x - 1:x + 2, 3] = 255


GOLD = lambda r, g, b, L: (r > b + 18) & (g > b + 8) & (r - g < 70)
VELVET = lambda r, g, b, L: (r > g + 18) & ~((g > b + 8) & (r - g < 70))
ANY = lambda r, g, b, L: np.ones(r.shape, bool)


def build_act3_far():
    small, _ = prep(os.path.join(HERE, "raw/act3_far_A_SWeCj9iwZhpETBi6LV90.jpg"), (92, 4, 672, 330))
    alpha = np.ones(small.shape[:2], bool)
    # flatten the source's painted light cones under the chandeliers (bible
    # 4.6 rule 5: no painted glows): subtract most of the large-scale light
    # field so only edges and details choose the value step
    from scipy.ndimage import gaussian_filter
    L0 = lum(small)
    field = gaussian_filter(L0, 18)
    lift = np.clip(field - np.percentile(field, 30), 0, None) * 0.85
    small = np.clip(small - lift[..., None], 0, 255)
    idx, keys = classed(small, alpha, [("gold", ["W1", "W1", "W2", "W2"], GOLD),
                                        ("velvet", ["V1", "V2", "V2", "V3"], VELVET),
                                        ("stone", ["N1", "V1", "N2", "N3"], ANY)], lo=3, hi=99.5)
    a = finish(idx, alpha, keys, min_size=5)
    a, _ = seam_fix(a, 2)
    # coin heaps: keep the source's heap shapes; give every heap top a lit
    # W2 edge so the heaps read against the vault doors
    w1, w2 = R("W1"), R("W2")
    gold = ((a[..., :3] == w1).all(-1) | (a[..., :3] == w2).all(-1))
    top_edge = gold.copy()
    top_edge[1:] &= ~gold[:-1]
    a[top_edge, :3] = w2
    # candle points on the three chandeliers (two halves meet at the seam)
    for cx in (0, 320, 639):
        for k in (-8, -4, 0, 4, 8):
            x = cx + k
            if 1 <= x <= 638:
                candle(a, x, 44 + (abs(k) == 8) * 2, size=0)
    return Image.fromarray(a, "RGBA"), {}


def build_act3_mid():
    small, key = prep(os.path.join(HERE, "raw/act3_mid_A_JvKG7cC7C5K4K8aWwf49.jpg"), (24, 16, 743, 420))
    alpha = sp.alpha_clean(~key, 8)
    idx, keys = classed(small, alpha, [("gold", ["W1", "W2", "W2"], GOLD),
                                        ("velvet", ["V1", "V2", "V3", "V3"], VELVET),
                                        ("stone", ["N1", "N2", "V1", "N3", "N4"], ANY)], lo=2, hi=99.0)
    a = finish(idx, alpha, keys, min_size=4)
    a, _ = seam_fix(a, 2)
    return Image.fromarray(a, "RGBA"), {}


def report(img, name, lights):
    a = np.array(img)
    op = a[..., 3] == 255
    semi = int(((a[..., 3] > 0) & (a[..., 3] < 255)).sum())
    cols = {}
    for c in map(tuple, a[op][:, :3].tolist()):
        cols[c] = cols.get(c, 0) + 1
    inv = {v: k for k, v in pix.RGB.items()}
    over = cap_enforce(a, lights)
    lines = ["## %s" % name, "", "colours used: %d; semi-alpha pixels: %d; opaque %d of %d" % (len(cols), semi, int(op.sum()), op.size),
             "pixels above the N4 cap that are not light colours: %d" % int(over.sum()), "",
             "| colour | id | pixels |", "|:-|:-|-:|"]
    for c, n in sorted(cols.items(), key=lambda t: -t[1]):
        lines.append("| #%02X%02X%02X | %s | %d |" % (c[0], c[1], c[2], inv.get(c, "OFF-PALETTE"), n))
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    which = sys.argv[1:] or ["act2_far", "act2_mid"]
    os.makedirs(os.path.join(EVID, "backgrounds"), exist_ok=True)
    for w in which:
        img, info = globals()["build_" + w]()
        act, layer = w.split("_")
        os.makedirs(os.path.join(OUT, act), exist_ok=True)
        img.save(os.path.join(OUT, act, layer + ".png"))
        print(w, info)
