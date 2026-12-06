#!/usr/bin/env python3
"""Event vignette pipeline (256 x 192 plates for the event screen).

Built on tools/asset-pipeline/scenepix.py and cleanpix.py. A plain nearest
colour match on a painterly AI source hue-hops (ruddy skin turns to Flame,
grey rats to Mould), so this stage quantises by material instead:

1. Crop the 4:3 plate from the source (768 x 576 of the 1024 x 576 preview,
   so the downscale is exactly 3:1), median-smooth it (JPEG speckle and the
   fake pixel grid), area-average to 256 x 192.
2. Material map: every pixel is classed by Lab hue and chroma on the smoothed
   source into one of the plate's materials (each an ordered dark-to-light
   ramp from the master palette plus the act's accent ramp), with a majority
   vote so materials form regions, not speckle.
3. Tone: inside each material the step is the nearest by luminance after a
   levels stretch (black and white points from percentiles), so every
   material keeps its own 3 to 5 tones.
4. Lights: only pixels that are bright, saturated flame colours on the
   source and inside the plate's light boxes become light colours (bible 4.6.6).
5. Clean: 3 x 3 majority, clusters under 3 px merged, cleanpix straighten.
6. Edge (off since round 2; edges=True brings it back): two hard rings
   step the corners down their own ramp. The critics read these rings as a
   baked, stepped vignette (bible 4.6.5), so the event page now darkens the
   plate edges at run time instead.
7. Orphans: any pixel that matches none of its eight neighbours takes the
   commonest colour around it, so no single-pixel cluster is left.

Observations only: the script prints counts, never a verdict.
"""
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "asset-pipeline"))
import cleanpix as cp  # noqa: E402
import scenepix as sp  # noqa: E402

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
LIGHT_HEX = ["E0602F", "F7A13B", "FFE27A", "F4EDE1", "E07B23", "FFB54D", "FFE8B0"]


def hexes(s):
    return s.split()


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def luma(a):
    a = np.asarray(a, dtype=np.float64)
    return a[..., 0] * 0.299 + a[..., 1] * 0.587 + a[..., 2] * 0.114


def load_square(path, crop=None, median=3, detail_boxes=None, sharpen=0.0):
    im = Image.open(path).convert("RGB")
    if crop:
        im = im.crop(crop)
    else:
        cw = round(im.height * W / H)
        x0 = (im.width - cw) // 2
        im = im.crop((x0, 0, x0 + cw, im.height))
    raw = np.asarray(im)
    sm = im.filter(ImageFilter.MedianFilter(median)) if median > 1 else im
    small = _down(np.asarray(sm))
    if detail_boxes:
        # faces and hands: no median on the source, so 1 px eyes survive
        fine = _down(raw)
        for (x0, y0, x1, y1) in detail_boxes:
            small[y0:y1, x0:x1] = fine[y0:y1, x0:x1]
    if sharpen > 0:
        from scipy import ndimage
        bl = np.stack([ndimage.gaussian_filter(small[..., c], 1.2) for c in range(3)], -1)
        small = np.clip(small + sharpen * (small - bl), 0, 255)
    return raw, small


def _down(a):
    a = a.astype(np.float32)
    return np.stack([np.asarray(Image.fromarray(a[..., c], mode="F").resize((W, H), Image.BOX)) for c in range(3)],
                    -1).astype(np.float64)


def flame_mask(raw, boxes, rule=None):
    """Bright saturated flame pixels on the source, inside boxes (source px of
    the cropped square), downscaled to the plate grid."""
    if not boxes:
        return np.zeros((H, W), bool)
    a = raw.astype(np.float64) / 255
    mx, mn = a.max(-1), a.min(-1)
    s = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    d = np.maximum(mx - mn, 1e-6)
    h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
    vmin, smin, h0, h1 = rule or (0.80, 0.40, 15, 62)
    m = (mx > vmin) & (s > smin) & (h >= h0) & (h <= h1)
    m |= (mx > 0.95) & (s > 0.12) & (h >= 25) & (h <= 65)
    inb = np.zeros(m.shape, bool)
    for (x0, y0, x1, y1) in boxes:
        inb[int(y0):int(y1), int(x0):int(x1)] = True
    m &= inb
    f = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize((W, H), Image.BOX)).astype(np.float64) / 255
    return f >= 0.35


def classify(small, materials, smooth=5):
    """materials: list of (name, hex list, rule) where rule is None (default)
    or (hue0, hue1, chroma_min[, chroma_max, L_min, L_max]) on Lab, or a
    callable(lab, chroma, hue) -> bool mask. First match wins."""
    lab = sp.to_lab(small)
    chroma = np.hypot(lab[..., 1], lab[..., 2])
    hue = (np.degrees(np.arctan2(lab[..., 2], lab[..., 1])) + 360) % 360
    mat = np.zeros(small.shape[:2], np.int32)
    done = np.zeros(small.shape[:2], bool)
    for i, (_, _, rule) in enumerate(materials):
        if rule is None:
            continue
        if callable(rule):
            m = rule(lab, chroma, hue)
        else:
            h0, h1, c0 = rule[:3]
            c1 = rule[3] if len(rule) > 3 else 999
            l0 = rule[4] if len(rule) > 4 else -1
            l1 = rule[5] if len(rule) > 5 else 999
            hm = (hue >= h0) & (hue <= h1) if h0 <= h1 else ((hue >= h0) | (hue <= h1))
            m = hm & (chroma >= c0) & (chroma <= c1) & (lab[..., 0] >= l0) & (lab[..., 0] <= l1)
        m &= ~done
        mat[m] = i
        done |= m
    if smooth > 1:
        r = smooth // 2
        votes = []
        for i in range(len(materials)):
            m = np.pad((mat == i).astype(np.float64), r, mode="edge")
            c = m.cumsum(0).cumsum(1)
            c = np.pad(c, ((1, 0), (1, 0)))
            k = 2 * r + 1
            votes.append(c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k])
        # a pixel keeps its own class on ties and when it is strongly its own
        own = np.take_along_axis(np.stack(votes), mat[None], 0)[0]
        best = np.argmax(np.stack(votes), 0)
        bestv = np.max(np.stack(votes), 0)
        mat = np.where(own >= bestv * 0.75, mat, best)
    return mat


def tone(small, mat, materials, lo=1.0, hi=99.5, gamma=1.0, lift=1.0, span=(0.0, 1.0)):
    """Index into the flat palette: per material, nearest ramp step by
    luminance after a global levels stretch to the palette's range."""
    L = luma(small) * lift
    a, b = np.percentile(L, lo), np.percentile(L, hi)
    Ln = np.clip((L - a) / max(b - a, 1.0), 0, 1) ** gamma
    pal, offs = [], []
    for _, cols, _ in materials:
        offs.append(len(pal))
        pal += [rgb(h) for h in cols]
    lmin = min(luma(np.array(c)) for c in pal)
    lmax = max(luma(np.array(c)) for c in pal)
    Lt = lmin + (lmax - lmin) * (span[0] + (span[1] - span[0]) * Ln)
    idx = np.zeros(mat.shape, np.int64)
    for i, (_, cols, _) in enumerate(materials):
        ls = np.array([float(luma(np.array(rgb(h)))) for h in cols])
        sel = mat == i
        if sel.any():
            idx[sel] = np.abs(Lt[sel][:, None] - ls[None, :]).argmin(1) + offs[i]
    return idx, pal


def step_down(a, ramps, steps):
    """Each pixel moves `steps` darker along whichever ramp holds its colour."""
    out = a.copy()
    lookup = {}
    for rk, rs in RAMPS.items():
        hs = hexes(rs)
        for j, h in enumerate(hs):
            lookup.setdefault(rgb(h), (rk, j))
    flat = out.reshape(-1, 4)
    st = steps.reshape(-1)
    for i in np.nonzero(st > 0)[0]:
        c = tuple(int(v) for v in flat[i, :3])
        if c not in lookup:
            continue
        rk, j = lookup[c]
        hs = hexes(RAMPS[rk])
        nj = max(0, j - int(st[i]))
        nc = rgb(hs[nj])
        if rk not in ramps and nj != j:
            nc = rgb(hs[nj])
        flat[i, :3] = nc
    return flat.reshape(a.shape)


def edge_rings(a, ramps, r1=0.92, r2=1.08, protect=None):
    yy, xx = np.mgrid[0:H, 0:W]
    cx, cy = (W - 1) / 2, (H - 1) / 2
    # superellipse, so the plate's corners darken more than its sides
    d = (np.abs((xx - cx) / cx) ** 4 + np.abs((yy - cy) / cy) ** 4) ** 0.25
    steps = (d > r1).astype(np.int32) + (d > r2).astype(np.int32)
    if protect is not None:
        steps[protect] = 0
    return step_down(a, ramps, steps)


def deorphan(a, passes=3, protect=None):
    """Replace every pixel that shares its colour with none of its eight
    neighbours by the commonest colour around it (ties go to the darker), so
    no single-pixel orphan survives; diagonal 1 px lines are kept."""
    a = a.copy()
    h, w = a.shape[:2]
    nb = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
    fixed = 0
    for _ in range(passes):
        k = a[..., 0].astype(np.int64) * 65536 + a[..., 1].astype(np.int64) * 256 + a[..., 2]
        p = np.pad(k, 1, constant_values=-1)
        same = np.zeros((h, w), np.int32)
        for dy, dx in nb:
            same += p[1 + dy:1 + dy + h, 1 + dx:1 + dx + w] == k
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
                if 0 <= yy < h and 0 <= xx < w:
                    c = int(k[yy, xx])
                    counts[c] = counts.get(c, 0) + 1
            best = max(counts.items(), key=lambda t: (t[1], -t[0]))[0]
            a[y, x, :3] = ((best >> 16) & 255, (best >> 8) & 255, best & 255)
        fixed += len(ys)
    return a, fixed


def build(src, materials, crop=None, light_boxes=None, light_rule=None, median=3, smooth=5, lo=1.0, hi=99.5,
          gamma=1.0, lift=1.0, span=(0.0, 1.0), min_cluster=3, clean=True, edges=False, ramps=("N",),
          light_hex=None, fixes=None, detail_boxes=None, sharpen=0.0, pre=None):
    """detail_boxes: plate-pixel boxes (faces, hands, small props) kept free
    of the median, majority and cluster filters so 1 px features survive.
    pre: optional callable(small) -> small on the 256 x 192 float source
    before quantising (a light pool's falloff, for example), so any change
    of value follows the painted forms instead of being stepped on after."""
    raw, small = load_square(src, crop, median, detail_boxes, sharpen)
    if pre is not None:
        small = pre(small)
    keep = np.zeros((H, W), bool)
    for (x0, y0, x1, y1) in detail_boxes or []:
        keep[y0:y1, x0:x1] = True
    mat = classify(small, materials, smooth)
    idx, pal = tone(small, mat, materials, lo, hi, gamma, lift, span)
    lights = [rgb(h) for h in (light_hex or LIGHT_HEX[:4])]
    fm = flame_mask(raw, light_boxes, light_rule)
    if fm.any():
        li = sp.quantise(small, lights, 1.0) + len(pal)
        idx = np.where(fm, li, idx)
    pal = pal + lights
    alpha = np.ones((H, W), bool)
    idx = sp.majority(idx, alpha, 1, fm | keep)
    idx, removed = sp.min_cluster(idx, alpha, min_cluster, fm | keep)
    pa = np.array(pal, np.uint8)
    out = np.zeros((H, W, 4), np.uint8)
    out[..., :3] = pa[idx]
    out[..., 3] = 255
    img = Image.fromarray(out, "RGBA")
    info = {"removed_small": int(removed), "light_px": int(fm.sum())}
    if clean:
        img, cinfo = cp.clean(img, posterise_on=False, min_cluster=min_cluster, min_region=10, passes=1,
                              mat_passes=1, mat_size=3, label_passes=1, mode_size=3, max_same=0,
                              groups=list(RAMPS.keys()), protect=keep)
        info.update(cinfo)
    a = np.array(img)
    if fixes:
        a = fixes(a)
    if edges:
        lightm = np.zeros((H, W), bool)
        for h in LIGHT_HEX:
            lightm |= (a[..., :3] == np.array(rgb(h))).all(-1)
        a = edge_rings(a, ramps, protect=lightm)
    a, info["orphans_fixed"] = deorphan(a)
    a[..., 3] = 255
    return Image.fromarray(a, "RGBA"), info
