#!/usr/bin/env python3
"""Prints the flame points of every plate as JSON for balance ui.json
events.plate_lights: [x, y, r] per flame, in plate pixels, where x, y is the
centre of the flame's pixels and r the glow radius (1.6 x the flame's larger
side, kept between 8 and 36). Observations only."""
import json
import os
import sys

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_events as be  # noqa: E402
import vigpix as v  # noqa: E402

out = {}
for eid, (raw, preset, over) in be.EVENTS.items():
    kw = dict(be.PRESETS[preset])
    kw.update(over)
    boxes = kw.get("light_boxes")
    if not boxes:
        continue
    src, _ = v.load_square(os.path.join(be.RAW, raw), kw.get("crop", (128, 0, 896, 576)), 1)
    m = v.flame_mask(src, boxes, kw.get("light_rule"))
    lab, n = ndimage.label(ndimage.binary_dilation(m, iterations=6))
    pts = []
    for i in range(1, n + 1):
        ys, xs = np.nonzero((lab == i) & m)
        if len(xs) < 3:
            continue
        side = max(xs.max() - xs.min() + 1, ys.max() - ys.min() + 1)
        pts.append([int(round(xs.mean())), int(round(ys.mean())), int(min(36, max(8, round(side * 1.6))))])
    if pts:
        out[eid] = sorted(pts)
print(json.dumps(out, indent=1))
