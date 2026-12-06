#!/usr/bin/env python3
"""Tracing guide: a generated reference row -> one letter grid per figure at
the target height, for hand authoring (the guide is never shipped).

Keys the flat backdrop by flood fill from the border, splits the figures,
scales every figure of the row by one factor (the first figure's height
becomes --height), box-filters, and maps each pixel to the nearest letter of
--letters (castlib.PAL) in CIELAB. Prints the grids and writes a 6x preview.

Usage: trace.py IN.jpg OUT_PREFIX --height 50 --letters "nwaAB..." [--min-area 4000]
"""
import argparse
import sys
from collections import deque

import numpy as np
from PIL import Image

sys.path.insert(0, __file__.rsplit("/", 1)[0])
import castlib as cl  # noqa: E402


def lab(c):
    def f(u):
        u /= 255.0
        return ((u + 0.055) / 1.055) ** 2.4 if u > 0.04045 else u / 12.92
    r, g, b = (f(float(v)) for v in c)
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = (0.2126 * r + 0.7152 * g + 0.0722 * b)
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883

    def h(t):
        return t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    return (116 * h(y) - 16, 500 * (h(x) - h(y)), 200 * (h(y) - h(z)))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("inp")
    ap.add_argument("out")
    ap.add_argument("--height", type=int, required=True)
    ap.add_argument("--letters", required=True)
    ap.add_argument("--min-area", type=int, default=4000)
    ap.add_argument("--tol", type=int, default=40)
    a = ap.parse_args()
    im = np.array(Image.open(a.inp).convert("RGB")).astype(int)
    H, W, _ = im.shape
    bg = im[2, 2]
    seen = np.zeros((H, W), bool)
    q = deque([(y, x) for y in range(H) for x in (0, W - 1)] + [(y, x) for x in range(W) for y in (0, H - 1)])
    while q:
        y, x = q.popleft()
        if not (0 <= y < H and 0 <= x < W) or seen[y, x]:
            continue
        if np.abs(im[y, x] - bg).sum() > a.tol:
            continue
        seen[y, x] = True
        q.extend(((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)))
    fg = ~seen
    # figures by column runs
    cols = fg.sum(0) > 0
    figs = []
    x = 0
    while x < W:
        if cols[x]:
            x0 = x
            while x < W and cols[x]:
                x += 1
            if fg[:, x0:x].sum() >= a.min_area:
                figs.append((x0, x))
        x += 1
    ys = [np.where(fg[:, x0:x1].any(1))[0] for x0, x1 in figs]
    h0 = ys[0][-1] - ys[0][0] + 1
    k = h0 / a.height
    pal = {c: lab(cl.rgb(cl.PAL[c])) for c in a.letters}
    keys = list(pal)
    P = np.array([pal[c] for c in keys])
    out_imgs = []
    for (x0, x1), yy in zip(figs, ys):
        top, bot = yy[0], yy[-1] + 1
        gw = int(np.ceil((x1 - x0) / k))
        gh = int(np.ceil((bot - top) / k))
        grid = []
        for gy in range(gh):
            row = ""
            for gx in range(gw):
                sx0 = x0 + int(gx * k); sx1 = max(sx0 + 1, x0 + int((gx + 1) * k))
                sy0 = top + int(gy * k); sy1 = max(sy0 + 1, top + int((gy + 1) * k))
                m = fg[sy0:sy1, sx0:sx1]
                if m.mean() < 0.5:
                    row += "."
                    continue
                px = im[sy0:sy1, sx0:sx1][m]
                med = np.median(px, 0)
                L = np.array(lab(med))
                row += keys[int(np.argmin(((P - L) ** 2).sum(1)))]
            grid.append(row)
        print(f"figure x {x0}..{x1}  grid {gw}x{gh}")
        for j, r in enumerate(grid):
            print(f"{j:2d} {r}")
        img = Image.new("RGBA", (gw, gh), (0, 0, 0, 0))
        for j, r in enumerate(grid):
            for i, c in enumerate(r):
                if c != ".":
                    img.putpixel((i, j), cl.rgb(cl.PAL[c]) + (255,))
        out_imgs.append(img)
    tw = sum(i.width + 4 for i in out_imgs)
    th = max(i.height for i in out_imgs)
    sheet = Image.new("RGBA", (tw, th), (46, 37, 54, 255))
    x = 0
    for i in out_imgs:
        sheet.alpha_composite(i, (x, th - i.height))
        x += i.width + 4
    sheet.resize((tw * 6, th * 6), Image.NEAREST).save(a.out + "_trace6x.png")


if __name__ == "__main__":
    main()
