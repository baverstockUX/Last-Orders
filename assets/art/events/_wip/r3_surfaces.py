#!/usr/bin/env python3
"""Round 3 surface passes for the event plates (256 x 192 RGBA arrays).

Critics A and B, round 2 (production/qa/evidence/art/critic-events-r2-*.md):
the plates read as a pixelised painting, with one amorphous mottle on stone,
wood and cloth alike. Bible section 6 asks for surfaces that read through
clusters of 2 px or more and a few deliberate cracks or highlights, with
assets/art/backgrounds/act1/mid.png as the model: bricks of one flat tone, a
1 px mortar line in the local darkest tone and a 1 px lit top row on lit
bricks. These passes rebuild a masked surface that way while keeping the
plate's light (each brick takes its tone from the smoothed light under it):

- courses(): stone or brick courses with mortar and lit top rows.
- staves(): vertical staves or horizontal planks with 1 px seams.
- folds(): cloth as long folds (anisotropic smoothing, then the ladder).
- flatten(): tone smoothing inside a material, for small or busy areas.
- sweep(): merges clusters smaller than a given size into their neighbours.
- budget(): merges the rarest colours into their nearest kin until the
  plate holds at most N colours (the critics' 16).

A ladder is a list of palette hex colours, dark to light. Every pass writes
only ladder colours, so the palette lock (bible 4.2) holds by construction.
Deterministic: any variation comes from a hash of the brick position.
"""
import numpy as np
from scipy import ndimage

H, W = 192, 256

# Master palette and accent ramps (bible 4.1 and 4.2).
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
NAME = {}
for _r, _s in RAMPS.items():
    for _i, _h in enumerate(_s.split()):
        NAME.setdefault(_h, "%s%d" % (_r, _i + 1))
HEX = {v: k for k, v in NAME.items()}


def c(name_or_hex):
    """'N3' or '2E2536' -> hex string."""
    return HEX.get(name_or_hex, name_or_hex)


def rgb(h):
    h = c(h)
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.int64)


def lum(rgbv):
    rgbv = np.asarray(rgbv, np.float64)
    return rgbv[..., 0] * 0.299 + rgbv[..., 1] * 0.587 + rgbv[..., 2] * 0.114


def L(*names):
    """A ladder from names or hexes: L('N1', 'N2', 'N3')."""
    return [c(n) for n in names]


def key(a):
    return a[..., 0].astype(np.int64) * 65536 + a[..., 1].astype(np.int64) * 256 + a[..., 2]


def hkey(h):
    v = rgb(h)
    return int(v[0] * 65536 + v[1] * 256 + v[2])


def mask_of(a, names):
    k = key(a)
    m = np.zeros(k.shape, bool)
    for n in names:
        m |= k == hkey(n)
    return m


def box(boxes, shape=(H, W)):
    """Mask from (x0, y0, x1, y1) boxes, end exclusive."""
    m = np.zeros(shape, bool)
    for (x0, y0, x1, y1) in boxes:
        m[max(0, y0):y1, max(0, x0):x1] = True
    return m


def poly(points, shape=(H, W)):
    """Mask of a polygon given as [(x, y), ...] in plate pixels."""
    from PIL import Image, ImageDraw
    im = Image.new("L", (shape[1], shape[0]), 0)
    ImageDraw.Draw(im).polygon([tuple(p) for p in points], fill=1)
    return np.array(im, bool)


def _hash(*v):
    h = 2166136261
    for x in v:
        h = ((h ^ (int(x) & 0xFFFFFFFF)) * 16777619) & 0xFFFFFFFF
    return h


def _rand(*v):
    return (_hash(*v) % 10007) / 10007.0


def _lad(ladders):
    """Ladders as (rgb array, luma array) per ladder."""
    out = []
    for lad in ladders:
        cols = np.array([rgb(h) for h in lad])
        out.append((cols, lum(cols)))
    return out


def assign(a, mask, ladders):
    """Per pixel: (ladder id, continuous step t). A pixel whose colour sits in
    a ladder belongs to it; any other pixel goes to the ladder with the
    nearest colour. t is the pixel's luma placed on its ladder's luma scale
    (fractional between steps)."""
    lads = _lad(ladders)
    k = key(a)
    lid = np.full(k.shape, -1, np.int32)
    best = np.full(k.shape, 1e18)
    px = a[..., :3].astype(np.int64)
    for i, (cols, _) in enumerate(lads):
        for col in cols:
            ck = int(col[0] * 65536 + col[1] * 256 + col[2])
            hit = (k == ck) & (lid == -1)
            lid[hit] = i
    free = lid == -1
    if free.any():
        dists = np.stack([((px[..., None, :] - cols[None, None, :, :]) ** 2).sum(-1).min(-1)
                          for cols, _ in lads])
        near = dists.argmin(0)
        lid[free] = near[free]
    lid[~mask] = -1
    t = np.zeros(k.shape)
    y = lum(a[..., :3])
    for i, (_, ly) in enumerate(lads):
        m = lid == i
        t[m] = np.interp(y[m], ly, np.arange(len(ly)))
    return lid, t


def _smooth(field, weight, sigma):
    num = ndimage.gaussian_filter(field * weight, sigma, mode="nearest")
    den = ndimage.gaussian_filter(weight.astype(np.float64), sigma, mode="nearest")
    return np.where(den > 1e-6, num / np.maximum(den, 1e-6), field)


def _put(a, m, ladder_hex, step):
    a[m, :3] = rgb(ladder_hex[int(np.clip(step, 0, len(ladder_hex) - 1))])


def courses(a, mask, ladders, bw=9, bh=4, seed=0, top=True, jitter=0.3, lift=0.0,
            split=1.1, min_step=0, x0=0, y0=0, hl_min=1, mortar_drop=1, crack=0.0, stagger=None):
    """Brick or stone courses over mask, after act1/mid.png: each brick one
    flat ladder step from the mean light under it (plus a small hashed
    jitter), a 1 px lit top row on bricks bright enough (top=True), 1 px
    mortar one step darker than the brick. A brick whose light spread is
    larger than split steps (an edge of the scene runs through it) keeps that
    edge as a clean step boundary instead of one flat tone. crack: share of
    bricks that get one short diagonal crack. Returns the count of pixels set."""
    lid, t = assign(a, mask, ladders)
    sm = {}
    for i in range(len(ladders)):
        w = (lid == i).astype(np.float64)
        if w.any():
            sm[i] = _smooth(t, w, 1.6)
    pw, ph = bw + 1, bh + 1
    ys, xs = np.nonzero(mask)
    if len(ys) == 0:
        return 0
    row = (ys - y0) // ph
    stg = (pw // 2) if stagger is None else stagger
    off = (row % 2) * stg
    col = (xs - x0 + off) // pw
    in_y = (ys - y0) % ph
    in_x = (xs - x0 + off) % pw
    is_mortar = (in_y == bh) | (in_x == bw)
    bid = row * 4096 + col
    out = a.copy()
    uniq = np.unique(bid)
    tsm = np.zeros(t.shape)
    for i, s in sm.items():
        tsm[lid == i] = s[lid == i]
    # brick tone
    brick_step = {}
    for b in uniq:
        sel = (bid == b) & ~is_mortar
        if not sel.any():
            continue
        by, bx = ys[sel], xs[sel]
        ids = lid[by, bx]
        li = int(np.bincount(ids[ids >= 0]).argmax()) if (ids >= 0).any() else 0
        tv = tsm[by, bx]
        r_, c_ = int(b // 4096), int(b % 4096)
        jit = (_rand(seed, r_, c_) - 0.5) * 2 * jitter
        mean = float(tv.mean()) + jit + lift
        n = len(ladders[li])
        if tv.max() - tv.min() > split:
            stp = np.clip(np.round(tv + jit + lift), min_step, n - 1).astype(int)
            for s in np.unique(stp):
                mm = np.zeros(t.shape, bool)
                mm[by[stp == s], bx[stp == s]] = True
                _put(out, mm, ladders[li], s)
            base = int(np.clip(round(mean), min_step, n - 1))
        else:
            base = int(np.clip(round(mean), min_step, n - 1))
            mm = np.zeros(t.shape, bool)
            mm[by, bx] = True
            _put(out, mm, ladders[li], base)
            frac = mean - base
            if top and base >= hl_min and base + 1 < n and frac > -0.15:
                top_y = by.min()
                tx = np.sort(bx[by == top_y])
                if len(tx) >= 4:
                    mm = np.zeros(t.shape, bool)
                    lo, hi = tx[0] + (1 if _rand(seed, r_, c_, 7) > 0.5 else 0), tx[-1] - 1
                    mm[top_y, lo:hi + 1] = True
                    mm &= mask
                    _put(out, mm, ladders[li], base + 1)
            if crack > 0 and _rand(seed, r_, c_, 11) < crack and len(np.unique(bx)) >= 6 and len(np.unique(by)) >= 3:
                cx = int(np.median(bx)) + (1 if _rand(seed, r_, c_, 13) > 0.5 else -1)
                cy = int(by.min()) + 1
                mm = np.zeros(t.shape, bool)
                for k_ in range(min(3, len(np.unique(by)) - 1)):
                    mm[cy + k_, cx + k_] = True
                mm &= mask
                _put(out, mm, ladders[li], max(0, base - 1))
        brick_step[b] = (li, base)
    # mortar: one step under the darker brick beside it, in that brick's ladder
    sel = is_mortar
    my, mx = ys[sel], xs[sel]
    for y, x in zip(my, mx):
        li = lid[y, x] if lid[y, x] >= 0 else 0
        s = int(np.clip(round(tsm[y, x]), 0, len(ladders[li]) - 1))
        cand = []
        for dy, dx in ((0, -1), (0, 1), (-1, 0), (1, 0)):
            yy, xx = y + dy, x + dx
            if 0 <= yy < H and 0 <= xx < W and mask[yy, xx]:
                rr = (yy - y0) // ph
                cc = (xx - x0 + (rr % 2) * stg) // pw
                bb = rr * 4096 + cc
                if bb in brick_step and not (((yy - y0) % ph == bh) or ((xx - x0 + (rr % 2) * stg) % pw == bw)):
                    cand.append(brick_step[bb])
        if cand:
            li, s = min(cand, key=lambda q: q[1])
        _put(out, np.eye(1, 1, dtype=bool) if False else _one(y, x), ladders[li], max(0, s - mortar_drop))
    a[...] = out
    return int(mask.sum())


def _one(y, x):
    m = np.zeros((H, W), bool)
    m[y, x] = True
    return m


def staves(a, mask, ladders, width=6, vertical=True, seed=0, sigma=2.5, seam_drop=1, x0=0, y0=0,
           widths=None, lift=0.0, grain=0.0):
    """Staves (vertical=True) or planks: bands of the given width with a 1 px
    seam one step under the band. Along each band the light is smoothed
    (sigma) and laid on the ladder, so a stave reads as one long cluster with
    two or three clean tone changes. widths: an explicit list of band widths
    (repeating) for irregular boards. grain: share of rows with one short
    1 px grain dash one step down."""
    lid, t = assign(a, mask, ladders)
    tsm = np.zeros(t.shape)
    for i in range(len(ladders)):
        w = (lid == i).astype(np.float64)
        if w.any():
            s = _smooth(t, w, (sigma, 0.8) if vertical else (0.8, sigma))
            tsm[lid == i] = s[lid == i]
    A = a if vertical else a.transpose(1, 0, 2)
    M = mask if vertical else mask.T
    T = tsm if vertical else tsm.T
    LID = lid if vertical else lid.T
    o = x0 if vertical else y0
    ws = widths or [width]
    bounds = []
    x = o - ((o // (sum(ws) + len(ws))) * (sum(ws) + len(ws))) if o > 0 else o
    k = 0
    n_cols = A.shape[1]
    starts = []
    x = o
    while x > 0:
        x -= sum(ws) + len(ws)
    while x < n_cols:
        w_ = ws[k % len(ws)]
        starts.append((x, x + w_))
        x += w_ + 1
        k += 1
    out = A.copy()
    for si, (s0, s1) in enumerate(starts):
        cols = [cc for cc in range(max(0, s0), min(n_cols, s1))]
        seam = s1
        for yy in range(A.shape[0]):
            mc = [cc for cc in cols if M[yy, cc]]
            if not mc:
                continue
            ids = LID[yy, mc]
            li = int(np.bincount(ids[ids >= 0]).argmax()) if (ids >= 0).any() else 0
            tv = float(np.mean(T[yy, mc])) + lift + (_rand(seed, si) - 0.5) * 0.5
            st = int(np.clip(round(tv), 0, len(ladders[li]) - 1))
            for cc in mc:
                out[yy, cc, :3] = rgb(ladders[li][st])
            if grain > 0 and len(mc) >= 3 and _rand(seed, si, yy) < grain:
                gx = mc[int(_rand(seed, si, yy, 3) * len(mc))]
                out[yy, gx, :3] = rgb(ladders[li][max(0, st - 1)])
                if yy + 1 < A.shape[0] and M[yy + 1, gx]:
                    out[yy + 1, gx, :3] = rgb(ladders[li][max(0, st - 1)])
            if 0 <= seam < n_cols and M[yy, seam]:
                out[yy, seam, :3] = rgb(ladders[li][max(0, st - seam_drop)])
    if vertical:
        a[...] = out
    else:
        a[...] = out.transpose(1, 0, 2)
    return int(mask.sum())


def folds(a, mask, ladders, sigma=(5.0, 0.9), lift=0.0, contrast=1.0, min_step=0):
    """Cloth as long folds: the light inside each ladder is smoothed much
    more along the fold (sigma=(along y, along x) for hanging folds) than
    across it, then laid on the ladder, so the mottle turns into long clean
    fold clusters. contrast > 1 spreads the tones around their mean."""
    lid, t = assign(a, mask, ladders)
    for i, lad in enumerate(ladders):
        m = lid == i
        if not m.any():
            continue
        s = _smooth(t, m.astype(np.float64), sigma)
        mu = s[m].mean()
        s = mu + (s - mu) * contrast + lift
        st = np.clip(np.round(s), min_step, len(lad) - 1).astype(int)
        for k_ in np.unique(st[m]):
            _put(a, m & (st == k_), lad, k_)
    return int(mask.sum())


def flatten(a, mask, ladders, sigma=1.2, lift=0.0, min_step=0):
    """Tone smoothing inside each ladder (no direction), for small or busy
    areas that need cleaner clusters but no new structure."""
    return folds(a, mask, ladders, sigma=(sigma, sigma), lift=lift, min_step=min_step)


def remap(a, pairs, mask=None):
    """Recolour named colours: pairs [('F2', 'F1'), ...] inside mask."""
    k = key(a)
    n = 0
    for src, dst in pairs:
        m = k == hkey(src)
        if mask is not None:
            m &= mask
        a[m, :3] = rgb(dst)
        n += int(m.sum())
    return n


def shift(a, mask, ladder, by):
    """Moves every pixel of the ladder inside mask by steps along it."""
    k = key(a)
    out = a.copy()
    for i, h in enumerate(ladder):
        m = mask & (k == hkey(h))
        j = int(np.clip(i + by, 0, len(ladder) - 1))
        out[m, :3] = rgb(ladder[j])
    a[...] = out


def sweep(a, min_size=3, mask=None, passes=3, protect=None):
    """Clusters (4-connected, same colour) smaller than min_size take the
    commonest colour on their border. Only clusters inside mask change."""
    total = 0
    for _ in range(passes):
        k = key(a)
        changed = 0
        for v in np.unique(k):
            m = k == v
            lab, n = ndimage.label(m)
            if n == 0:
                continue
            sizes = ndimage.sum(np.ones_like(k), lab, range(1, n + 1))
            small = np.nonzero(sizes < min_size)[0] + 1
            for s in small:
                cm = lab == s
                if mask is not None and not (cm & mask).any():
                    continue
                if protect is not None and (cm & protect).any():
                    continue
                ring = ndimage.binary_dilation(cm, structure=np.ones((3, 3))) & ~cm
                vals, cnt = np.unique(k[ring], return_counts=True)
                if len(vals) == 0:
                    continue
                order = np.lexsort((vals, -cnt))
                best = int(vals[order[0]])
                a[cm, 0] = (best >> 16) & 255
                a[cm, 1] = (best >> 8) & 255
                a[cm, 2] = best & 255
                changed += 1
        total += changed
        if changed == 0:
            break
    return total


def colours(a):
    k = key(a)
    vals, cnt = np.unique(k, return_counts=True)
    return {"%06X" % v: int(n) for v, n in zip(vals, cnt)}


def budget(a, maxc=16, protect=(), prefer=None):
    """Merges the least used colour into its nearest used colour (RGB
    distance, ties to the darker) until at most maxc remain. protect: hexes
    never removed. prefer: optional {hex: hex} forced merge targets."""
    protect = {c(p) for p in protect}
    merged = []
    while True:
        cs = colours(a)
        if len(cs) <= maxc:
            break
        cand = sorted([(n, h) for h, n in cs.items() if h not in protect])
        if not cand:
            break
        n, h = cand[0]
        if prefer and h in prefer and prefer[h] in cs:
            tgt = prefer[h]
        else:
            src = rgb(h)
            best, tgt = 1e18, None
            n1 = NAME.get(h, "??")
            for h2 in cs:
                if h2 == h:
                    continue
                d = float(((rgb(h2) - src) ** 2).sum())
                n2 = NAME.get(h2, "??")
                if n1[0] == n2[0] and abs(int(n1[1:]) - int(n2[1:])) == 1:
                    d *= 0.5
                if d < best:
                    best, tgt = d, h2
        m = key(a) == hkey(h)
        a[m, :3] = rgb(tgt)
        merged.append((NAME.get(h, h), NAME.get(tgt, tgt), n))
    return merged


def draw(a, x0, y0, rows, cmap):
    """Draws a sprite of characters ('.' is transparent) with cmap {ch: hex}."""
    m = np.zeros((H, W), bool)
    for dy, r in enumerate(rows):
        for dx, ch in enumerate(r):
            if ch in cmap and cmap[ch] is not None:
                y, x = y0 + dy, x0 + dx
                if 0 <= y < H and 0 <= x < W:
                    a[y, x, :3] = rgb(cmap[ch])
                    m[y, x] = True
    return m


def rect(a, x0, y0, x1, y1, h):
    a[max(0, y0):y1, max(0, x0):x1, :3] = rgb(h)


def line(a, x0, y0, x1, y1, h):
    """1 px line (Bresenham), clipped to the plate."""
    dx, dy = abs(x1 - x0), -abs(y1 - y0)
    sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
    err = dx + dy
    x, y = x0, y0
    m = np.zeros((H, W), bool)
    while True:
        if 0 <= x < W and 0 <= y < H:
            a[y, x, :3] = rgb(h)
            m[y, x] = True
        if x == x1 and y == y1:
            break
        e2 = 2 * err
        if e2 >= dy:
            err += dy
            x += sx
        if e2 <= dx:
            err += dx
            y += sy
    return m


def ellipse_mask(cx, cy, rx, ry, shape=(H, W)):
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]]
    return ((xx - cx) / max(rx, 0.5)) ** 2 + ((yy - cy) / max(ry, 0.5)) ** 2 <= 1.0


def outline(mask):
    """Outer 1 px ring of a mask (8-connected)."""
    return ndimage.binary_dilation(mask, structure=np.ones((3, 3))) & ~mask


def inner_edge(mask, side="top"):
    """Pixels of mask whose neighbour on the given side is outside it."""
    sh = {"top": (1, 0), "bottom": (-1, 0), "left": (0, 1), "right": (0, -1)}[side]
    pad = np.pad(mask, 1, constant_values=False)
    nb = pad[1 - sh[0]:1 - sh[0] + mask.shape[0], 1 - sh[1]:1 - sh[1] + mask.shape[1]]
    return mask & ~nb


def flags(a, mask, ladders, rows, vp=(128, -160), base_w=24, seed=0, lift=0.0, jitter=0.3, top=False):
    """Floor flagstones in perspective: rows between the given y boundaries,
    joints running towards the vanishing point vp, so flags widen towards
    the viewer. Each flag one flat ladder step from the light under it, the
    joints one step darker (top=True adds a lit far edge)."""
    lid, t = assign(a, mask, ladders)
    tsm = np.zeros(t.shape)
    for i in range(len(ladders)):
        w = (lid == i).astype(np.float64)
        if w.any():
            sm = _smooth(t, w, 1.6)
            tsm[lid == i] = sm[lid == i]
    yy, xx = np.mgrid[0:H, 0:W]
    du = base_w / max(1.0, rows[0] - vp[1])
    out = a.copy()
    for ri in range(len(rows) - 1):
        y0, y1 = rows[ri], rows[ri + 1]
        band = mask & (yy >= y0) & (yy < y1)
        if not band.any():
            continue
        u = (xx - vp[0]) / np.maximum(1.0, (yy - vp[1]))
        col = np.floor(u / du + (0.5 if ri % 2 else 0.0) + _rand(seed, ri) * 0.3).astype(int)
        joint = np.zeros((H, W), bool)
        joint[:, 1:] = col[:, 1:] != col[:, :-1]
        joint |= (yy == y1 - 1)
        for cidx in np.unique(col[band]):
            f = band & (col == cidx) & ~joint
            if not f.any():
                continue
            ids = lid[f]
            li = int(np.bincount(ids[ids >= 0]).argmax()) if (ids >= 0).any() else 0
            mean = float(tsm[f].mean()) + (_rand(seed, ri, cidx) - 0.5) * 2 * jitter + lift
            st = int(np.clip(round(mean), 0, len(ladders[li]) - 1))
            _put(out, f, ladders[li], st)
            if top and st + 1 < len(ladders[li]):
                fy = np.nonzero(f.any(1))[0]
                if len(fy):
                    e = f & (yy == fy.min())
                    _put(out, e, ladders[li], st + 1)
            jm = band & joint & (col == cidx)
            _put(out, jm, ladders[li], max(0, st - 1))
    a[...] = out
    return int(mask.sum())


def cool(a, mask, src=("W1", "W2", "W3", "W4", "W5", "W6"), dst=("N2", "N3", "N4", "N4", "N5", "N6")):
    """Takes warm (Oak) pixels in mask to the cool stone ladder of about the
    same value: for light pools that spill too far (bible 4.4, Act 1 keeps
    its shadows cool mauve)."""
    return remap(a, list(zip(src, dst)), mask)
