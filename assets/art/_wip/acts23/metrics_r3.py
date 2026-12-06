#!/usr/bin/env python3
"""Round 3 measurements and previews for the Acts 2 and 3 lane (observations,
not verdicts).

  python3 metrics_r3.py contrast   body against background, per enemy
  python3 metrics_r3.py heights    bounding heights per frame
  python3 metrics_r3.py dupes      percentage of pixels changed between frames
  python3 metrics_r3.py bg         colours, cap and isolated pixels per layer
  python3 metrics_r3.py preview <act> <out.png> [enemy ...]
      far + mid (+ enemies standing on the floor at x 160, 320, 480), 1x

Contrast: the enemy's idle frame 0 stands on the floor line (feet at screen
row FLOOR) at three stage positions; the median relative luminance of its
non-Ink pixels is compared with the median of the source far layer under the
mid layer, over the enemy's bounding box (WCAG ratio, (L1 + 0.05) / (L2 + 0.05)).
"""
from __future__ import annotations

import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, HERE)
import pix  # noqa: E402

SPR = os.path.join(ROOT, "assets", "art", "sprites")
BG = os.path.join(ROOT, "assets", "art", "backgrounds")
FLOOR = 328
ACT = {"drowned_thrall": 2, "eel_lurker": 2, "choir_wisp": 2, "siren_matron": 2, "hollow_cantor": 2,
       "drowned_choirmaster": 2, "debt_collector": 3, "croupiers_champion": 3}
REF = {"barrel_brute": 1, "cellar_grunt": 1, "cellar_warden": 1}


def lin(c):
    c = c / 255.0
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def rel(rgb):
    r = lin(rgb[..., 0].astype(float))
    g = lin(rgb[..., 1].astype(float))
    b = lin(rgb[..., 2].astype(float))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def backdrop(act):
    far = Image.open(os.path.join(BG, "act%d" % act, "far.png")).convert("RGBA")
    mid = Image.open(os.path.join(BG, "act%d" % act, "mid.png")).convert("RGBA")
    out = Image.new("RGBA", far.size, (0, 0, 0, 255))
    out.alpha_composite(far)
    out.alpha_composite(mid)
    return out


def frame(eid, anim="idle", i=0):
    js = json.load(open(os.path.join(SPR, eid, "sprite.json")))
    cw, ch = js["cell"]
    st = Image.open(os.path.join(SPR, eid, js["anims"][anim]["file"])).convert("RGBA")
    return st.crop((i * cw, 0, (i + 1) * cw, ch)), js


def contrast(eid, act):
    bg = np.array(backdrop(act))
    f, js = frame(eid)
    a = np.array(f)
    ax, ay = js["anchor"]
    op = a[..., 3] == 255
    ink = (a[..., :3] == np.array(pix.RGB["N1"])).all(-1)
    body = op & ~ink
    Lb = float(np.median(rel(a[body][:, :3])))
    ys, xs = np.where(op)
    ratios, bgl = [], []
    for sx in (160, 320, 480):
        x0 = sx - ax
        y0 = FLOOR - ay
        crop = bg[max(y0 + ys.min(), 0):y0 + ys.max() + 1, max(x0 + xs.min(), 0):x0 + xs.max() + 1]
        sub = op[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        sub = sub[-crop.shape[0]:, :crop.shape[1]]
        Lg = float(np.median(rel(crop[sub][:, :3])))
        bgl.append(Lg)
        ratios.append((max(Lb, Lg) + 0.05) / (min(Lb, Lg) + 0.05))
    return Lb, float(np.mean(bgl)), float(np.mean(ratios))


def cmd_contrast():
    print("| enemy | body median L | background median L | ratio |")
    print("|:-|-:|-:|-:|")
    for eid, act in list(REF.items()) + list(ACT.items()):
        Lb, Lg, r = contrast(eid, act)
        print("| %s | %.3f | %.3f | %.2f:1 |" % (eid, Lb, Lg, r))


def heights(eid):
    js = json.load(open(os.path.join(SPR, eid, "sprite.json")))
    cw, ch = js["cell"]
    out = {}
    for a, v in js["anims"].items():
        st = np.array(Image.open(os.path.join(SPR, eid, v["file"])).convert("RGBA"))
        hs = []
        for i in range(v["frames"]):
            op = st[:, i * cw:(i + 1) * cw, 3] == 255
            ys = np.where(op.any(axis=1))[0]
            hs.append((int(ys[-1] - ys[0] + 1), int(ys[-1])) if len(ys) else (0, -1))
        out[a] = hs
    return out


def cmd_heights(ids):
    for eid in ids:
        h = heights(eid)
        print(eid)
        for a, hs in h.items():
            print("  %-7s %s" % (a, " ".join("%d(b%d)" % t for t in hs)))


def dupes(eid):
    js = json.load(open(os.path.join(SPR, eid, "sprite.json")))
    cw, ch = js["cell"]
    out = {}
    for a, v in js["anims"].items():
        st = np.array(Image.open(os.path.join(SPR, eid, v["file"])).convert("RGBA"))
        fr = [st[:, i * cw:(i + 1) * cw] for i in range(v["frames"])]
        ds = []
        n = len(fr)
        for i in range(n if v["loop"] else n - 1):
            p, q = fr[i], fr[(i + 1) % n]
            union = (p[..., 3] == 255) | (q[..., 3] == 255)
            diff = union & (p != q).any(-1)
            ds.append(round(100.0 * diff.sum() / max(union.sum(), 1), 1))
        out[a] = ds
    return out


def cmd_dupes(ids):
    for eid in ids:
        print(eid)
        for a, ds in dupes(eid).items():
            print("  %-7s %s" % (a, ds))


def cmd_bg():
    import geo
    for act in (2, 3):
        for layer in ("far", "mid"):
            p = os.path.join(BG, "act%d" % act, layer + ".png")
            L = geo.from_image(p)
            keys, counts = np.unique(L.k[L.k != ""], return_counts=True)
            over = {k: int(n) for k, n in zip(keys, counts) if geo.rel_lum(k) > geo.CAP + 1e-6}
            ramps = sorted({k[0] for k in keys if k[0] in "HMTV"})
            n, rate = geo.isolated(L)
            print("act%d/%s: colours %d, accent ramps %s, above N4: %s, isolated %d (%.2f per 1000)" % (
                act, layer, len(keys), ramps, over, n, rate))


def cmd_preview(act, out, ids):
    bg = backdrop(act)
    xs = [160, 320, 480, 100, 540]
    for k, eid in enumerate(ids):
        f, js = frame(eid)
        ax, ay = js["anchor"]
        bg.alpha_composite(f, (xs[k % len(xs)] - ax, FLOOR - ay))
    bg.save(out)


if __name__ == "__main__":
    c = sys.argv[1]
    if c == "contrast":
        cmd_contrast()
    elif c == "heights":
        cmd_heights(sys.argv[2:] or list(ACT))
    elif c == "dupes":
        cmd_dupes(sys.argv[2:] or list(ACT))
    elif c == "bg":
        cmd_bg()
    elif c == "preview":
        cmd_preview(int(sys.argv[2]), sys.argv[3], sys.argv[4:])
