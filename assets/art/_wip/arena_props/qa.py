"""Round 2 QA observations, matching the round 1 critics' method
(critic-r1-B.md, Method and calibration): orphans are interior opaque pixels
with no same-colour 4-neighbour, per 100 opaque pixels; the Ink share is the
share of outer edge pixels that are Ink N1; the 3:1 share is the share of
opaque pixels whose colour reaches 3:1 luminance contrast against the median
luminance of the act's mid.png. Observations only, no verdicts."""
from __future__ import annotations

import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import ROOT, RGB, INV, arr, orphans, load_sprite  # noqa: E402


def lum(c):
    def f(v):
        v /= 255
        return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2])


_MED = {}


def act_median(act):
    if act not in _MED:
        b = Image.open(os.path.join(ROOT, "assets", "art", "backgrounds", f"act{act}", "mid.png")).convert("RGB")
        L = sorted(lum(c) for c in b.getdata())
        _MED[act] = L[len(L) // 2]
    return _MED[act]


def contrast_ok(key, act):
    m = act_median(act)
    l = lum(RGB[key])
    return (max(l, m) + 0.05) / (min(l, m) + 0.05) >= 3.0


def frame_stats(im, act):
    a = arr(im)
    op = a[..., 3] > 0
    n = int(op.sum())
    if not n:
        return dict(px=0, orph=0, orph100=0.0, ink_edge=0.0, c3=0.0, top=None, bottom=None)
    p = np.pad(op, 1)
    edge = op & ~(p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:])
    ink = (a[..., 0] == RGB["N1"][0]) & (a[..., 1] == RGB["N1"][1]) & (a[..., 2] == RGB["N1"][2])
    o = int(orphans(im).sum())
    keys = {}
    for c in {tuple(x) for x in a[op][:, :3].tolist()}:
        keys[c] = INV.get(c)
    ok = np.zeros(op.shape, bool)
    for c, k in keys.items():
        if k and contrast_ok(k, act):
            ok |= (a[..., 0] == c[0]) & (a[..., 1] == c[1]) & (a[..., 2] == c[2])
    rows = np.where(op.any(axis=1))[0]
    return dict(px=n, orph=o, orph100=100.0 * o / n, ink_edge=float((edge & ink).sum()) / max(1, edge.sum()),
                c3=float((ok & op).sum()) / n, top=int(rows[0]), bottom=int(rows[-1]))


def sprite_stats(eid, act):
    js, an = load_sprite(eid)
    out = {}
    for name, frs in an.items():
        st = [frame_stats(f, act) for f in frs]
        px = sum(s["px"] for s in st)
        orph = sum(s["orph"] for s in st)
        cols = set()
        for f in frs:
            a = arr(f)
            cols |= {tuple(x) for x in a[a[..., 3] > 0][:, :3].tolist()}
        out[name] = dict(frames=st, orph100=100.0 * orph / max(1, px), orph=orph,
                         ink_edge=np.mean([s["ink_edge"] for s in st if s["px"]]),
                         c3=sum(s["c3"] * s["px"] for s in st) / max(1, px), colours=len(cols),
                         bottoms=[s["bottom"] for s in st], tops=[s["top"] for s in st])
    return js, out


PROPS = [("arena_cask", 1), ("arena_cask_fall", 1), ("arena_shelf", 1), ("arena_bell", 2), ("arena_pulpit", 2),
         ("arena_die", 3), ("arena_chips", 3)]

if __name__ == "__main__":
    sel = sys.argv[1:]
    for eid, act in PROPS:
        if sel and eid not in sel:
            continue
        js, st = sprite_stats(eid, act)
        for name, s in st.items():
            print(f"{eid:16s} {name:9s} orph/100 {s['orph100']:4.1f} ({s['orph']:3d})  ink-edge {100 * s['ink_edge']:3.0f}%"
                  f"  3:1 {100 * s['c3']:3.0f}%  cols {s['colours']:2d}  bottoms {s['bottoms']}")
