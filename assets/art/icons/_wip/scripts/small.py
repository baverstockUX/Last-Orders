"""24 px icon -> 16 px HUD icon: drop the Ink ring, area-weighted mode
downscale of the inner art to fit 14 x 14, re-outline in Ink."""
import numpy as np
from PIL import Image
INK = (0x0E, 0x0A, 0x12)
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

def strip_outline(a):
    a = a.copy()
    h, w = a.shape[:2]
    op = a[..., 3] > 0
    for y in range(h):
        for x in range(w):
            if op[y, x] and tuple(a[y, x, :3]) == INK:
                if any(not (0 <= y + dy < h and 0 <= x + dx < w) or not op[y + dy, x + dx] for dx, dy in N4):
                    a[y, x] = 0
    return a

def area_mode(a, tw, th):
    h, w = a.shape[:2]
    out = np.zeros((th, tw, 4), np.uint8)
    sx, sy = w / tw, h / th
    for ty in range(th):
        for tx in range(tw):
            x0, x1, y0, y1 = tx * sx, (tx + 1) * sx, ty * sy, (ty + 1) * sy
            score = {}
            for y in range(int(y0), min(h, int(np.ceil(y1)))):
                for x in range(int(x0), min(w, int(np.ceil(x1)))):
                    wgt = (min(x + 1, x1) - max(x, x0)) * (min(y + 1, y1) - max(y, y0))
                    if wgt <= 0:
                        continue
                    k = tuple(a[y, x]) if a[y, x, 3] else (0, 0, 0, 0)
                    # ink inside the art (pips, pupils) wins ties: keep detail
                    bonus = 1.25 if k[3] and k[:3] == INK else 1.0
                    score[k] = score.get(k, 0) + wgt * bonus
            k = max(score.items(), key=lambda kv: kv[1])[0]
            out[ty, tx] = k
    return out

def outline(a):
    h, w = a.shape[:2]
    op = a[..., 3] > 0
    out = a.copy()
    for y in range(h):
        for x in range(w):
            if not op[y, x] and any(0 <= y + dy < h and 0 <= x + dx < w and op[y + dy, x + dx] for dx, dy in N4):
                out[y, x, :3] = INK; out[y, x, 3] = 255
    # lone opaque specks
    for y in range(h):
        for x in range(w):
            if out[y, x, 3] and not any(0 <= y + dy < h and 0 <= x + dx < w and out[y + dy, x + dx, 3] for dx, dy in N4):
                out[y, x] = 0
    return out

def small(img24, size=16):
    a = strip_outline(np.array(img24))
    ys, xs = np.nonzero(a[..., 3])
    a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    h, w = a.shape[:2]
    inner = size - 2
    s = inner / max(w, h)
    tw, th = max(1, round(w * s)), max(1, round(h * s))
    d = area_mode(a, tw, th)
    can = np.zeros((size, size, 4), np.uint8)
    ox, oy = (size - tw) // 2, (size - th) // 2
    can[oy:oy + th, ox:ox + tw] = d
    return outline(can)
