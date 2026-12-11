#!/usr/bin/env python3
"""Pre-grade a source before scenepix: pull everything except the light
pools towards ash (desaturate and cool), so the inn reads cold and only the
lantern and hearth stay warm (opening-story.md mood rows, art bible 2).
Usage: grade.py IN OUT [--sat 0.45] [--keep-luma 0.72] [--cool 6]"""
import argparse
import numpy as np
from PIL import Image, ImageFilter

ap = argparse.ArgumentParser()
ap.add_argument("inp"); ap.add_argument("out")
ap.add_argument("--sat", type=float, default=0.45, help="saturation kept away from the lights")
ap.add_argument("--keep-luma", type=float, default=0.72, help="luma above which a warm pixel counts as light")
ap.add_argument("--cool", type=float, default=6.0, help="blue added to shadows (0 to 255 scale)")
ap.add_argument("--radius", type=int, default=18, help="blur radius of the light mask")
ap.add_argument("--keep-box", action="append", default=[], help="x0,y0,x1,y1 on the source kept at full colour (the Newcomer)")
a = ap.parse_args()
img = Image.open(a.inp).convert("RGB")
arr = np.asarray(img).astype(np.float32)
luma = arr @ np.array([0.299, 0.587, 0.114], np.float32)
warm = (arr[..., 0] - arr[..., 2]) > 40
light = ((luma / 255.0 > a.keep_luma) & warm).astype(np.uint8) * 255
mask = Image.fromarray(light).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(a.radius))
m = np.asarray(mask).astype(np.float32)[..., None] / 255.0
m = np.clip(m * 2.2, 0, 1)
for box in a.keep_box:
    x0, y0, x1, y1 = [int(v) for v in box.split(",")]
    kb = np.zeros(luma.shape, np.uint8)
    kb[y0:y1, x0:x1] = 255
    kb = np.asarray(Image.fromarray(kb).filter(ImageFilter.GaussianBlur(12))).astype(np.float32)[..., None] / 255.0
    m = np.maximum(m, kb)
grey = luma[..., None].repeat(3, axis=2)
graded = grey + (arr - grey) * a.sat
shadow = np.clip(1.0 - luma / 160.0, 0, 1)[..., None]
graded[..., 2:3] += a.cool * shadow
graded[..., 0:1] -= a.cool * 0.4 * shadow
out = arr * m + graded * (1 - m)
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(a.out)
