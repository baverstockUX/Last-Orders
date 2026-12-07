"""Finds the Shortsword in every Newcomer frame (grip, tip, angle) and the
baked smear, for the in-hand weapon pass. Writes detect.json and a debug
sheet. Observations only; overrides.json corrects frames by hand."""
from __future__ import annotations
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
SRC = os.path.join(ROOT, "assets", "art", "sprites", "newcomer")
STEEL = [(106, 94, 110), (152, 140, 148), (203, 191, 184), (244, 237, 225)]
INK = (14, 10, 18)
CW, CH = 128, 80


def frames():
    spec = json.load(open(os.path.join(SRC, "sprite.json")))
    out = {}
    for name, a in spec["anims"].items():
        im = np.array(Image.open(os.path.join(SRC, a["file"])).convert("RGBA"))
        out[name] = [im[:, i * CW:(i + 1) * CW] for i in range(a["frames"])]
    return spec, out


def steel_mask(f):
    m = np.zeros(f.shape[:2], bool)
    for c in STEEL:
        m |= (f[..., 0] == c[0]) & (f[..., 1] == c[1]) & (f[..., 2] == c[2]) & (f[..., 3] > 0)
    return m


def analyse(f):
    st = steel_mask(f)
    lab, n = ndi.label(st, structure=np.ones((3, 3)))
    comps = []
    for i in range(1, n + 1):
        ys, xs = np.where(lab == i)
        ext = max(xs.max() - xs.min(), ys.max() - ys.min()) + 1
        comps.append((len(xs), ext, i))
    comps.sort(key=lambda c: -c[1])
    body = (f[..., 3] > 0) & ~st
    by, bx = np.where(body)
    centre = (bx.mean(), by.mean()) if len(bx) else (64, 60)
    res = {"blade": None}
    if comps and comps[0][1] >= 5:
        i = comps[0][2]
        ys, xs = np.where(lab == i)
        pts = np.stack([xs, ys], 1).astype(float)
        mu = pts.mean(0)
        u, s, vt = np.linalg.svd(pts - mu)
        d = vt[0]
        t = (pts - mu) @ d
        a, b = mu + d * t.min(), mu + d * t.max()
        if np.hypot(*(a - centre)) > np.hypot(*(b - centre)):
            a, b = b, a
        res["blade"] = {"grip": [round(a[0], 1), round(a[1], 1)], "tip": [round(b[0], 1), round(b[1], 1)],
                        "len": round(float(np.hypot(*(b - a))), 1), "px": int(len(xs)), "label": int(i),
                        "thick": round(float(s[1] / max(s[0], 1e-6)), 2)}
    res["centre"] = [round(centre[0], 1), round(centre[1], 1)]
    return res


if __name__ == "__main__":
    spec, fr = frames()
    data = {}
    rows = []
    for name, fs in fr.items():
        data[name] = [analyse(f) for f in fs]
        row = []
        for f, r in zip(fs, data[name]):
            im = Image.fromarray(f).copy()
            bg = Image.new("RGBA", im.size, (40, 36, 44, 255)); bg.alpha_composite(im)
            big = bg.resize((CW * 4, CH * 4), Image.NEAREST)
            d = ImageDraw.Draw(big)
            if r["blade"]:
                g, t = r["blade"]["grip"], r["blade"]["tip"]
                d.line([(g[0] * 4 + 2, g[1] * 4 + 2), (t[0] * 4 + 2, t[1] * 4 + 2)], fill=(0, 255, 0), width=1)
                d.ellipse([g[0] * 4 - 3, g[1] * 4 - 3, g[0] * 4 + 5, g[1] * 4 + 5], outline=(255, 0, 0))
            d.text((4, 4), f"{name}[{len(row)}]", fill=(255, 255, 0))
            row.append(big)
        rows.append(row)
    json.dump(data, open(os.path.join(HERE, "detect.json"), "w"), indent=1)
    W = max(len(r) for r in rows) * CW * 4
    sheet = Image.new("RGBA", (W, len(rows) * CH * 4), (0, 0, 0, 255))
    for j, r in enumerate(rows):
        for i, b in enumerate(r):
            sheet.paste(b, (i * CW * 4, j * CH * 4))
    sheet.save(sys.argv[1] if len(sys.argv) > 1 else "/tmp/wv/detect.png")
