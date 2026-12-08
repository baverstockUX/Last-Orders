"""Shared rig for the boss-arena prop sprites (design/gdd/boss-arenas.md).

Imports the acts23 pixel rig (pix.py, read only) and adds: point transforms,
image chunk helpers (cut, outline, paste) for debris, effect painters (dust,
drips, liquid splashes) and the writer that emits the strips plus sprite.json
in the SpriteLibrary format (src/core/art/sprite_library.gd).
"""
from __future__ import annotations

import json
import math
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "assets", "art", "_wip", "acts23"))
import pix  # noqa: E402
from pix import Frame, Mat, rot, RGB  # noqa: E402,F401

SPRITES = os.path.join(ROOT, "assets", "art", "sprites")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "art", "arena_props")


# --------------------------------------------------------------- geometry
def tf(pts, dx=0.0, dy=0.0, ang=0.0, pivot=(0.0, 0.0)):
    """Rotates points about pivot by ang degrees (clockwise on screen), then moves them."""
    out = []
    for p in pts:
        q = rot(p, pivot, ang) if ang else p
        out.append((q[0] + dx, q[1] + dy))
    return out


def tp(p, dx=0.0, dy=0.0, ang=0.0, pivot=(0.0, 0.0)):
    return tf([p], dx, dy, ang, pivot)[0]


def mask_px(c, pts):
    """Boolean mask with the given integer pixels set."""
    m = c.empty()
    for x, y in pts:
        x, y = int(round(x)), int(round(y))
        if 0 <= x < c.w and 0 <= y < c.h:
            m[y, x] = True
    return m


# --------------------------------------------------------------- image helpers
def blank(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def arr(im):
    return np.array(im.convert("RGBA"))


def put(dst, x, y, key):
    """Writes one palette pixel (in place) if inside the image."""
    if 0 <= x < dst.width and 0 <= y < dst.height:
        dst.putpixel((int(x), int(y)), RGB[key] + (255,))


def put_under(dst, x, y, key):
    """Writes a pixel only where the image is empty."""
    if 0 <= x < dst.width and 0 <= y < dst.height and dst.getpixel((int(x), int(y)))[3] == 0:
        dst.putpixel((int(x), int(y)), RGB[key] + (255,))


def cut(im, mask):
    a = arr(im)
    a[~mask] = 0
    return Image.fromarray(a, "RGBA")


def outline(im, key="N1"):
    """Adds a 1 px 4-neighbour outline outside the opaque pixels."""
    a = arr(im)
    al = a[..., 3] > 0
    p = np.pad(al, 1)
    ring = ~al & (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
    a[ring, :3] = RGB[key]
    a[ring, 3] = 255
    return Image.fromarray(a, "RGBA")


def crop_alpha(im):
    bb = im.getbbox()
    return (im.crop(bb), bb[0], bb[1]) if bb else (im, 0, 0)


def paste(dst, src, x, y):
    """Pastes opaque pixels of src onto dst at (x, y), binary alpha."""
    s = arr(src)
    d = arr(dst)
    h, w = s.shape[:2]
    for yy in range(h):
        ty = y + yy
        if not 0 <= ty < d.shape[0]:
            continue
        for xx in range(w):
            tx = x + xx
            if 0 <= tx < d.shape[1] and s[yy, xx, 3] > 0:
                d[ty, tx] = s[yy, xx]
    dst.paste(Image.fromarray(d, "RGBA"))


def rotate_chunk(im, ang):
    """Nearest-neighbour rotation of a small chunk (debris in flight only)."""
    if ang % 90 == 0:
        return im.rotate(-ang, expand=True, resample=Image.NEAREST)
    return im.rotate(-ang, expand=True, resample=Image.NEAREST)


def binarise(im):
    a = arr(im)
    a[..., 3] = np.where(a[..., 3] >= 128, 255, 0)
    a[a[..., 3] == 0] = 0
    return Image.fromarray(a, "RGBA")


def flash(im, keep=()):
    """Candle hit flash: every opaque pixel N8 but the Ink outline and kept keys."""
    a = arr(im)
    keep_rgb = [RGB[k] for k in ("N1",) + tuple(keep)]
    op = a[..., 3] > 0
    k = np.zeros(op.shape, bool)
    for c in keep_rgb:
        k |= (a[..., 0] == c[0]) & (a[..., 1] == c[1]) & (a[..., 2] == c[2])
    a[op & ~k, :3] = RGB["N8"]
    return Image.fromarray(a, "RGBA")


def recolour(im, mapping):
    a = arr(im)
    out = a.copy()
    for src, dst in mapping.items():
        c = RGB[src]
        sel = (a[..., 0] == c[0]) & (a[..., 1] == c[1]) & (a[..., 2] == c[2]) & (a[..., 3] > 0)
        out[sel, :3] = RGB[dst]
    return Image.fromarray(out, "RGBA")


# --------------------------------------------------------------- effects
def mote(dst, x, y, key, size=1):
    for dx in range(size):
        for dy in range(size):
            put(dst, x + dx, y + dy, key)


def blob(dst, cx, cy, rx, ry, body, light=None, dark=None, under=False):
    """A liquid or dust blob: body colour, a lit top-left cluster and a darker
    lower edge, painted pixel by pixel (no outline, no gradient)."""
    w = put_under if under else put
    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            dx = (x + 0.5 - cx) / max(rx, 0.5)
            dy = (y + 0.5 - cy) / max(ry, 0.5)
            d = dx * dx + dy * dy
            if d <= 1.0:
                key = body
                if dark and dy > 0.45:
                    key = dark
                if light and dy < -0.25 and dx < 0.3:
                    key = light
                w(dst, x, y, key)


# --------------------------------------------------------------- writer
def write_sprite(eid, prefix, cell, anchor, anims, ramp, notes=""):
    """anims: list of (name, [PIL frames], [ms per frame], loop).
    Writes assets/art/sprites/<eid>/ strips and sprite.json. Returns info."""
    out = os.path.join(SPRITES, eid)
    os.makedirs(out, exist_ok=True)
    cw, ch = cell
    js = {"cell": [cw, ch], "anchor": list(anchor), "anims": {}}
    if notes:
        js["note"] = notes
    allowed = pix.allowed(ramp)
    info = {"eid": eid, "cell": cell, "anchor": anchor, "ramp": ramp, "anims": {}}
    for name, frames, ms, loop in anims:
        assert len(frames) == len(ms), (eid, name)
        frames = [binarise(f) for f in frames]
        for f in frames:
            assert f.size == (cw, ch), (eid, name, f.size)
        s = pix.strip(frames)
        fn = f"{prefix}_{name}_strip{len(frames):02d}.png"
        s.save(os.path.join(out, fn))
        a = arr(s)
        op = a[..., 3] > 0
        cols = {tuple(c) for c in a[op][:, :3].tolist()}
        bad = [c for c in cols if c not in allowed]
        alpha_ok = set(np.unique(a[..., 3]).tolist()) <= {0, 255}
        js["anims"][name] = {"file": fn, "frames": len(frames), "fps": pix.fps_for(ms),
                             "loop": bool(loop), "frame_ms": list(ms)}
        info["anims"][name] = {"file": fn, "frames": frames, "ms": ms, "loop": loop,
                               "colours": len(cols), "off_palette": len(bad), "alpha_ok": alpha_ok}
    with open(os.path.join(out, "sprite.json"), "w") as fh:
        json.dump(js, fh, indent=2)
        fh.write("\n")
    prune(out, prefix, {a["file"] for a in js["anims"].values()})
    return info


def prune(folder, prefix, keep):
    """Removes strips of this sprite that sprite.json no longer lists (an old
    frame count or a dropped anim), with any Godot .import file beside them,
    so one anim always has exactly one file. Only files named <prefix>_*_strip*
    are touched."""
    for fn in sorted(os.listdir(folder)):
        base = fn[:-len(".import")] if fn.endswith(".import") else fn
        if not (base.startswith(prefix + "_") and "_strip" in base and base.endswith(".png")):
            continue
        if base not in keep:
            os.remove(os.path.join(folder, fn))
            print("pruned stale", os.path.join(os.path.basename(folder), fn))


def load_sprite(eid):
    """Reads a written sprite folder back: (spec, {anim: [frames]})."""
    d = os.path.join(SPRITES, eid)
    js = json.load(open(os.path.join(d, "sprite.json")))
    cw, ch = js["cell"]
    out = {}
    for name, a in js["anims"].items():
        s = Image.open(os.path.join(d, a["file"])).convert("RGBA")
        out[name] = [s.crop((i * cw, 0, (i + 1) * cw, ch)) for i in range(a["frames"])]
    return js, out


# --------------------------------------------------------------- RotSprite
def _scale2x(a):
    """Scale2x (EPX) on an RGBA array: doubles size while keeping edges crisp."""
    h, w = a.shape[:2]
    P = np.pad(a, ((1, 1), (1, 1), (0, 0)), mode="edge")
    E = P[1:-1, 1:-1]
    B = P[:-2, 1:-1]
    D = P[1:-1, :-2]
    F_ = P[1:-1, 2:]
    H_ = P[2:, 1:-1]

    def eq(x, y):
        return np.all(x == y, axis=-1)
    c1 = eq(B, D) & ~eq(B, F_) & ~eq(D, H_)
    c2 = eq(B, F_) & ~eq(B, D) & ~eq(F_, H_)
    c3 = eq(D, H_) & ~eq(B, D) & ~eq(H_, F_)
    c4 = eq(H_, F_) & ~eq(D, H_) & ~eq(B, F_)
    out = np.zeros((h * 2, w * 2, 4), a.dtype)
    out[0::2, 0::2] = np.where(c1[..., None], D, E)
    out[0::2, 1::2] = np.where(c2[..., None], F_, E)
    out[1::2, 0::2] = np.where(c3[..., None], D, E)
    out[1::2, 1::2] = np.where(c4[..., None], F_, E)
    return out


def rotsprite(im, ang, pivot):
    """Rotates pixel art by ang degrees (clockwise on screen) about pivot with
    the RotSprite method: Scale2x three times, nearest rotation, then one
    sample per 8 x 8 block. Keeps the canvas size and binary alpha."""
    if not ang:
        return im.copy()
    a = arr(im)
    for _ in range(3):
        a = _scale2x(a)
    big = Image.fromarray(a, "RGBA")
    big = big.rotate(-ang, resample=Image.NEAREST, center=(pivot[0] * 8, pivot[1] * 8))
    b = np.array(big)
    small = b[4::8, 4::8]
    small = small[: im.height, : im.width].copy()
    small[..., 3] = np.where(small[..., 3] > 0, 255, 0)
    small[small[..., 3] == 0] = 0
    return Image.fromarray(small, "RGBA")


# --------------------------------------------------------------- round 2 helpers
INV = {v: k for k, v in RGB.items()}
RAMP_ORDER = {}
for _r in "NWFCLAHMTV":
    _ks = sorted(k for k in RGB if k[0] == _r)
    for _i, _k in enumerate(_ks):
        RAMP_ORDER[_k] = (_ks[_i - 1] if _i > 0 else _k, _ks[_i + 1] if _i + 1 < len(_ks) else _k)


def key_at(im, x, y):
    p = im.getpixel((int(x), int(y)))
    return INV.get(p[:3]) if p[3] else None


def step(im, mask, d=-1):
    """Moves every masked pixel one step down (d=-1) or up (d=+1) its own ramp."""
    a = arr(im)
    out = a.copy()
    ys, xs = np.nonzero(mask & (a[..., 3] > 0))
    for y, x in zip(ys, xs):
        k = INV.get(tuple(a[y, x, :3]))
        if not k or k == "N1":
            continue
        nk = RAMP_ORDER[k][0 if d < 0 else 1]
        out[y, x, :3] = RGB[nk]
    return Image.fromarray(out, "RGBA")


def orphans(im):
    """Interior opaque pixels (all four neighbours opaque) with no same-colour
    4-neighbour: the critics' orphan count."""
    a = arr(im)
    op = a[..., 3] > 0
    p = np.pad(op, 1)
    interior = op & p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:]
    c = a[..., :3].astype(np.int32)
    key = (c[..., 0] << 16) | (c[..., 1] << 8) | c[..., 2]
    kp = np.pad(key, 1, constant_values=-1)
    same = ((kp[:-2, 1:-1] == key) | (kp[2:, 1:-1] == key) | (kp[1:-1, :-2] == key) | (kp[1:-1, 2:] == key))
    return interior & ~same


def despeckle(im, protect=(), passes=2):
    """Recolours each orphan pixel to its most common 4-neighbour colour
    (palette colours only, so the result stays on palette). Keys listed in
    protect are left alone (deliberate 1 px features)."""
    for _ in range(passes):
        a = arr(im)
        o = orphans(im)
        if not o.any():
            break
        ys, xs = np.nonzero(o)
        for y, x in zip(ys, xs):
            k = INV.get(tuple(a[y, x, :3]))
            if k in protect:
                continue
            cnt = {}
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = tuple(a[y + dy, x + dx, :3])
                cnt[n] = cnt.get(n, 0) + 1
            best = max(cnt.items(), key=lambda kv: (kv[1], kv[0] != RGB["N1"]))[0]
            a[y, x, :3] = best
        im = Image.fromarray(a, "RGBA")
    return im


def shear(im, py, k):
    """Swings a hanging figure about the row py: each row below py moves
    sideways by round(k * (y - py)) px, rows above stay. A small-angle pivot
    that keeps every row's pixels intact."""
    a = arr(im)
    out = np.zeros_like(a)
    h = a.shape[0]
    for y in range(h):
        d = int(round(k * (y - py))) if y > py else 0
        out[y] = np.roll(a[y], d, axis=0)
        if d > 0:
            out[y, :d] = 0
        elif d < 0:
            out[y, d:] = 0
    return Image.fromarray(out, "RGBA")


def line4(pts):
    """Integer pixels of a 4-connected polyline through pts (each step shares
    an edge with the last, so a 1 px crack has no diagonal-only pixels)."""
    out = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
        n = max(abs(x1 - x0), abs(y1 - y0), 1)
        px, py = x0, y0
        if not out or out[-1] != (px, py):
            out.append((px, py))
        for i in range(1, n + 1):
            tx = int(round(x0 + (x1 - x0) * i / n))
            ty = int(round(y0 + (y1 - y0) * i / n))
            if tx != px and ty != py:
                out.append((tx, py))
            if (tx, ty) != out[-1]:
                out.append((tx, ty))
            px, py = tx, ty
    return out


def paint(dst, pts, key):
    for x, y in pts:
        put(dst, x, y, key)


def hard_outline(im, key="N1"):
    return outline(im, key)


def ring_outline(im, key="F3"):
    """A 1 px ring of key outside the figure (hazard rim, art bible 4.3)."""
    return outline(im, key)


def over(dst, src):
    """Composites src over dst (binary alpha)."""
    out = dst.copy()
    paste(out, src, 0, 0)
    return out
