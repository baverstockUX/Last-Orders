#!/usr/bin/env python3
"""Mass shading for hand-drawn material maps (tavern cast lane A).

A figure is first drawn as a MATERIAL map: one code letter per pixel saying
what the pixel is made of (cloak, beard, skin...), no tones. shade() then
lights each material as a soft volume under a key light from above and a
little to the left (art bible 4.6: top-lit, warm hearth rim added later by
castlib.top_rim), quantised to the material's 2 to 4 tone ramp of palette
letters; tone clusters under 2 px merge into their neighbours. Hand detail
(eyes, links, folds, hoops) is painted over the result as ordinary castlib
layers, so the hand still decides every feature that reads.

Codes are free per character; a ramp is a string of palette letters from
shadow to highlight, e.g. "tTuU" (C2, C3, C4, C5). A ramp of one letter is a
flat colour.
"""
import numpy as np
from scipy import ndimage as ndi

N8 = ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1))


def grid(x0, y0, text, shape=(80, 96)):
    """Material map from text whose top-left is cell (x0, y0); '.' is none."""
    g = np.full(shape, ".", dtype="<U1")
    for j, row in enumerate(text.strip("\n").split("\n")):
        for i, c in enumerate(row):
            if c not in ". ":
                g[y0 + j, x0 + i] = c
    return g


def shade(mat, ramps, light=(-0.35, -1.0, 0.7), cap=5.0, sigma=1.0,
          th=(-0.08, 0.12, 0.42), vert=0.0, groups=(), bias=None):
    """Letter grid: each material pixel takes a tone of its ramp.
    [groups]: strings of codes lit as one volume (e.g. a cask and its
    hoops). [bias]: code -> added light (a material pushed darker or
    lighter as a whole)."""
    h, w = mat.shape
    ld = np.array(light, float)
    ld /= np.linalg.norm(ld)
    solid = mat != "."
    fig = np.sqrt(np.minimum(ndi.distance_transform_edt(solid), 8.0))
    vol = mat.copy()
    for grp in groups:
        for c in grp[1:]:
            vol[mat == c] = grp[0]
    out = np.full((h, w), ".", dtype="<U1")
    tone = np.full((h, w), -1, int)
    ys = np.where(solid.any(1))[0]
    top, bot = (ys[0], ys[-1]) if len(ys) else (0, h - 1)
    rel = (np.arange(h) - top) / max(1, bot - top)
    for code in set(vol[solid].tolist()):
        mask = vol == code
        hm = np.sqrt(np.minimum(ndi.distance_transform_edt(mask), cap)) + 0.3 * fig
        hm = ndi.gaussian_filter(hm, sigma)
        gy, gx = np.gradient(hm)
        nx, ny, nz = -gx, -gy, np.ones_like(hm)
        nn = np.sqrt(nx * nx + ny * ny + nz * nz)
        lam = (nx * ld[0] + ny * ld[1] + nz * ld[2]) / nn
        base = ld[2]
        s = lam - base + vert * (0.45 - rel)[:, None]
        for c in set(mat[mask].tolist()):
            m = mat == c
            r = ramps[c]
            n = len(r)
            v = s[m] + (bias or {}).get(c, 0.0)
            if n == 1:
                t = np.zeros(v.shape, int)
            elif n == 2:
                t = (v > th[0]).astype(int)
            else:
                t = np.where(v < th[0], 0, np.where(v > th[1], 2, 1))
                if n >= 4:
                    t = np.where(v > th[2], 3, t)
            tone[m] = t
    tone = clean(mat, tone)
    for y, x in zip(*np.where(solid)):
        r = ramps[mat[y, x]]
        out[y, x] = r[min(tone[y, x], len(r) - 1)]
    return out


def clean(mat, tone, passes=3):
    """Tone clusters of 1 px within a material take the most common tone of
    their same-material neighbours."""
    h, w = mat.shape
    for _ in range(passes):
        changed = False
        for y in range(h):
            for x in range(w):
                c = mat[y, x]
                if c == ".":
                    continue
                same = []
                for dx, dy in N8:
                    yy, xx = y + dy, x + dx
                    if 0 <= yy < h and 0 <= xx < w and mat[yy, xx] == c:
                        same.append(tone[yy, xx])
                if same and tone[y, x] not in same:
                    tone[y, x] = max(sorted(set(same)), key=same.count)
                    changed = True
        if not changed:
            break
    return tone


def paste(dst, src):
    """Paint every non-clear letter of src over dst (both cell grids)."""
    m = src != "."
    dst[m] = src[m]
    return dst


def shift_rows(mat, top, cut, dy):
    """Rows top..cut-1 of a cell grid moved by dy (breath, bob, nod); a row
    the move vacates keeps its original pixels so the figure never opens a
    gap."""
    if dy == 0:
        return mat
    part = mat[top:cut].copy()
    out = mat.copy()
    out[top:cut] = "."
    seg = out[top + dy:cut + dy]
    out[top + dy:cut + dy] = np.where(part != ".", part, seg)
    if dy < 0:
        gap = out[cut + dy:cut]
        out[cut + dy:cut] = np.where(gap == ".", mat[cut + dy:cut], gap)
    return out
