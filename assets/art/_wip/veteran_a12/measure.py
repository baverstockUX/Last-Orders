#!/usr/bin/env python3
"""Observations on the shipped strips (no verdicts): per frame the figure
box, top and bottom rows, canvas-edge contact, pixels changed from the
previous frame, F3 count, enclosed Ink, non-Ink pixels on the silhouette
edge, 1 px clusters, and the luminance contrast of the figure's median
body tone against the act background behind it in the context shot.

  python3 measure.py <id> [...]
"""
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(1, os.path.join(HERE, "..", "acts23"))
import pix  # noqa: E402
import a12util  # noqa: E402
from build_a12 import SPRITES, ORDER, count_singles, backdrop, FLOOR  # noqa: E402


def lum(rgb):
    c = np.asarray(rgb, float) / 255.0
    c = np.where(c <= 0.03928, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    return c[..., 0] * 0.2126 + c[..., 1] * 0.7152 + c[..., 2] * 0.0722


def main(eid):
    js = json.load(open(os.path.join(SPRITES, eid, "sprite.json")))
    cw, ch = js["cell"]
    ax, ay = js["anchor"]
    inv = {v: k for k, v in pix.RGB.items()}
    print("==", eid, "cell", js["cell"], "anchor", js["anchor"])
    for a in ORDER:
        st = np.array(Image.open(os.path.join(SPRITES, eid, js["anims"][a]["file"])).convert("RGBA"))
        n = js["anims"][a]["frames"]
        prev = None
        rows = []
        for i in range(n):
            f = st[:, i * cw:(i + 1) * cw]
            op = f[..., 3] == 255
            ys = np.where(op.any(1))[0]
            xs = np.where(op.any(0))[0]
            edge = bool(op[0].any() or op[-1].any() or op[:, 0].any() or op[:, -1].any())
            ch_ = int(np.any(f != prev, axis=-1).sum()) if prev is not None else 0
            prev = f
            f3 = int((op & np.all(f[..., :3] == pix.RGB["F3"], -1)).sum())
            ext = a12util.exterior(f[..., 3])
            p = np.pad(ext, 1)
            n4 = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
            ink = op & np.all(f[..., :3] == pix.RGB["N1"], -1)
            enc = int((ink & ~n4).sum())
            open_edge = int((op & ~ink & n4).sum())
            rows.append("%s%d w%d h%d top%d bot%d edge%s chg%d F3=%d encInk%d openEdge%d singles%d" % (
                a[:2], i, xs[-1] - xs[0] + 1, ys[-1] - ys[0] + 1, ys[0], ys[-1], "Y" if edge else "n", ch_, f3, enc,
                open_edge, count_singles(f)))
        print("  " + "\n  ".join(rows))
    # colour use in idle 0
    f = np.array(Image.open(os.path.join(SPRITES, eid, js["anims"]["idle"]["file"])).convert("RGBA"))[:, :cw]
    op = f[..., 3] == 255
    cols, cnt = np.unique(f[op][:, :3], axis=0, return_counts=True)
    print("  idle0 colours:", ", ".join("%s:%d" % (inv.get(tuple(c), "?"), k) for c, k in sorted(zip(map(tuple, cols), cnt), key=lambda t: -t[1])))


if __name__ == "__main__":
    for e in sys.argv[1:]:
        main(e)
