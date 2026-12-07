"""pix.py: a small pixel-art rig for code-drawn sprites (Acts 2 and 3 lane, wave 2).

Why code-drawn: the Act 1 critics (critic-characters-round3.md) marked every
AI-sourced enemy down on criterion 6 (flat posterised slabs, one ramp doing
every job, partial rims, materials not told apart) and on boiling between
frames. Here every figure is built from named parts (ellipses, tapered limbs,
polygons) in cell coordinates, each part has its own material ramp, and each
frame is the same parts re-posed, so volumes never drift.

Per frame:
1. Parts are drawn back to front. Each part's tone map is computed on its
   whole shape (so a part half hidden still shades as one form): a top key
   light (lit band along each column's top run, shadow band at its bottom,
   highlight cluster at the crown), optional side turn on the lower half.
2. Occlusion shading: a back part takes one step darker for 1 to 3 px under a
   front part's lower edge (shadow under the chin, under the arms), and its
   pixels that touch the front part take its own darkest tone (selective
   line, art bible 8.2: never Ink inside the figure).
3. Clusters of one pixel merge into the majority neighbour of the same part.
4. A 1 px Ink N1 outline is added outside the silhouette (4-neighbour).
5. Rim: 1 px (bosses 2 px) inside the outline on up-facing edges of the
   upper figure and on side edges higher up, in the act rim colour
   (art bible 4.6 rule 3); lone rim pixels are dropped.
6. Overlays (eyes, glints, smears, drips) are written last.

Only palette colours are written and alpha is 0 or 255.
"""
from __future__ import annotations

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HEX = {
    "N1": "0E0A12", "N2": "1C1622", "N3": "2E2536", "N4": "463B4F", "N5": "6A5E6E",
    "N6": "988C94", "N7": "CBBFB8", "N8": "F4EDE1",
    "W1": "3A1F1A", "W2": "5C3324", "W3": "85502F", "W4": "B07444", "W5": "D9A066", "W6": "F2CF8C",
    "F1": "4A1420", "F2": "7A1F2B", "F3": "B3322F", "F4": "E0602F", "F5": "F7A13B", "F6": "FFE27A",
    "C1": "142033", "C2": "1F3550", "C3": "2F5470", "C4": "4C7F94", "C5": "7FB3B8", "C6": "C2E3DC",
    "L1": "25381F", "L2": "4F6B2E", "L3": "94B04A",
    "A1": "3D2459", "A2": "6B3F8C", "A3": "A574C9",
    "H1": "2A140F", "H2": "5E2A12", "H3": "A84A18", "H4": "E07B23", "H5": "FFB54D", "H6": "FFE8B0",
    "M1": "1B1A10", "M2": "36341C", "M3": "5C5A2A", "M4": "8A8638", "M5": "B8B254", "M6": "DCD98E",
    "T1": "08181C", "T2": "0F3036", "T3": "175058", "T4": "23787A", "T5": "4FA9A0", "T6": "A6E0CC",
    "V1": "1A0B1E", "V2": "3A1238", "V3": "631C55", "V4": "8E2C6E", "V5": "C04F8A", "V6": "F08CB4",
}
RGB = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for k, v in HEX.items()}
MASTER_KEYS = [k for k in HEX if k[0] in "NWFCLA"]


def allowed(ramp: str | None) -> set:
    keys = list(MASTER_KEYS) + ([k for k in HEX if k[0] == ramp] if ramp else [])
    return {RGB[k] for k in keys}


# --------------------------------------------------------------------------- shapes
class Canvas:
    """Coordinate grids for one cell; shapes return boolean masks."""

    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        ys, xs = np.mgrid[0:h, 0:w]
        self.X = xs + 0.5
        self.Y = ys + 0.5

    def empty(self):
        return np.zeros((self.h, self.w), bool)

    def ellipse(self, cx, cy, rx, ry, rot=0.0):
        dx, dy = self.X - cx, self.Y - cy
        if rot:
            c, s = np.cos(np.radians(rot)), np.sin(np.radians(rot))
            dx, dy = dx * c + dy * s, -dx * s + dy * c
        return (dx / max(rx, 0.01)) ** 2 + (dy / max(ry, 0.01)) ** 2 <= 1.0

    def rect(self, x0, y0, x1, y1):
        return (self.X >= x0) & (self.X < x1) & (self.Y >= y0) & (self.Y < y1)

    def poly(self, pts):
        """Even-odd fill of a polygon given as [(x, y), ...]."""
        pts = [(float(a), float(b)) for a, b in pts]
        inside = np.zeros((self.h, self.w), bool)
        n = len(pts)
        X, Y = self.X, self.Y
        for i in range(n):
            x0, y0 = pts[i]
            x1, y1 = pts[(i + 1) % n]
            if y0 == y1:
                continue
            cond = ((y0 <= Y) & (Y < y1)) | ((y1 <= Y) & (Y < y0))
            xint = x0 + (Y - y0) * (x1 - x0) / (y1 - y0)
            inside ^= cond & (X < xint)
        return inside

    def capsule(self, p0, p1, r0, r1=None):
        """Tapered limb from p0 (radius r0) to p1 (radius r1)."""
        r1 = r0 if r1 is None else r1
        (x0, y0), (x1, y1) = p0, p1
        vx, vy = x1 - x0, y1 - y0
        ll = vx * vx + vy * vy
        if ll < 1e-6:
            return self.ellipse(x0, y0, r0, r0)
        t = np.clip(((self.X - x0) * vx + (self.Y - y0) * vy) / ll, 0, 1)
        px, py = x0 + t * vx, y0 + t * vy
        r = r0 + (r1 - r0) * t
        return (self.X - px) ** 2 + (self.Y - py) ** 2 <= r * r

    def chain(self, pts, radii):
        """Tube through points with a radius per point (tails, hair, weed)."""
        m = self.empty()
        for i in range(len(pts) - 1):
            m |= self.capsule(pts[i], pts[i + 1], radii[i], radii[i + 1])
        return m

    def line(self, p0, p1, width=1.0):
        return self.capsule(p0, p1, width / 2.0 + 0.01)


def rot(p, pivot, deg):
    """Rotates point p about pivot by deg (positive = clockwise on screen)."""
    a = np.radians(deg)
    x, y = p[0] - pivot[0], p[1] - pivot[1]
    return (pivot[0] + x * np.cos(a) - y * np.sin(a), pivot[1] + x * np.sin(a) + y * np.cos(a))


def lerp(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)


def clean_mask(m, passes=2):
    """Removes 1 px spurs and fills 1 px notches so curves step cleanly."""
    m = m.copy()
    for _ in range(passes):
        p = np.pad(m, 1)
        n4 = p[:-2, 1:-1].astype(int) + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]
        m = np.where(m & (n4 <= 1), False, m)
        m = np.where(~m & (n4 >= 3), True, m)
    return m


# --------------------------------------------------------------------------- materials
class Mat:
    """A material: tones dark to light (3 tones plus a highlight, optionally a
    deep tone first). line = colour for selective lines (default darkest)."""

    def __init__(self, tones, line=None, light=0.24, shadow=0.30, side=True, hl=True, flat=False):
        self.tones = list(tones)
        self.line = line or self.tones[0]
        self.light = light
        self.shadow = shadow
        self.side = side
        self.hl = hl
        self.flat = flat


def tone_map(mask, mat: Mat, hl_band=2):
    """Index into mat.tones per pixel of mask (top key from above)."""
    h, w = mask.shape
    n = len(mat.tones)
    out = np.full((h, w), -1, int)
    if not mask.any():
        return out
    if mat.flat:
        out[mask] = n - 2 if n > 2 else n - 1
        return out
    # Tone indices: 0 shadow .. n-2 light, n-1 highlight (if 4+ tones).
    i_hl = n - 1 if (n >= 4 and mat.hl) else None
    i_light = n - 2 if i_hl is not None else n - 1
    i_mid = max(i_light - 1, 0)
    i_shadow = max(i_mid - 1, 0)
    ys = np.arange(h)
    ys_any = np.where(mask.any(axis=1))[0]
    top_all, bot_all = ys_any[0], ys_any[-1]
    crown = top_all + max(1, int(round((bot_all - top_all + 1) * 0.12)))
    for x in range(w):
        col = mask[:, x]
        if not col.any():
            continue
        # runs
        d = np.diff(np.concatenate([[0], col.astype(int), [0]]))
        starts = np.where(d == 1)[0]
        ends = np.where(d == -1)[0]
        for s, e in zip(starts, ends):
            L = e - s
            lt = max(1, int(round(L * mat.light)))
            st = int(round(L * mat.shadow)) if L >= 4 else 0
            for y in range(s, e):
                dt, db = y - s, e - 1 - y
                if dt < lt:
                    idx = i_light
                    if i_hl is not None and dt < min(hl_band, lt) and s <= crown:
                        idx = i_hl
                elif db < st:
                    idx = i_shadow
                else:
                    idx = i_mid
                out[y, x] = idx
    if mat.side:
        # Form turning away on the lower half: 1 px darker on the side edges.
        p = np.pad(mask, 1)
        side = mask & (~p[1:-1, :-2] | ~p[1:-1, 2:])
        mid_y = top_all + (bot_all - top_all) * 0.45
        side &= (ys[:, None] > mid_y)
        lower = side & (out > i_shadow)
        out[lower] = out[lower] - 1
    return out


# --------------------------------------------------------------------------- frame
class Frame:
    def __init__(self, w, h):
        self.c = Canvas(w, h)
        self.w, self.h = w, h
        self.parts = []  # (mask, mat, opts)
        self.overlays = []  # (mask, colour key)
        self.after = []  # (mask, colour key) written after outline/rim (effects)

    def add(self, mask, mat: Mat, shadow=2, line=True, rim=True, clean=True, cast=True):
        if clean:
            mask = clean_mask(mask)
        self.parts.append((mask, mat, dict(shadow=shadow, line=line, rim=rim, cast=cast)))
        return mask

    def over(self, mask, key):
        self.overlays.append((mask, key))

    def post(self, mask, key):
        self.after.append((mask, key))

    def px(self, x, y, key, post=False):
        m = self.c.empty()
        if 0 <= x < self.w and 0 <= y < self.h:
            m[int(y), int(x)] = True
        (self.after if post else self.overlays).append((m, key))

    def render(self, rim_key="T6", rim_px=1, rim_top=0.62, rim_side=0.40, outline=True, flash=False,
               keep_flash=("F3",)):
        h, w = self.h, self.w
        owner = np.full((h, w), -1, int)
        tones = []
        for i, (m, mat, o) in enumerate(self.parts):
            tones.append(tone_map(m, mat))
            owner[m] = i
        img = np.full((h, w), "", dtype=object)
        idx = np.full((h, w), -1, int)
        for i, (m, mat, o) in enumerate(self.parts):
            vis = owner == i
            idx[vis] = tones[i][vis]
        # occlusion: under front parts' lower edges, and selective lines
        for i, (m, mat, o) in enumerate(self.parts):
            vis = owner == i
            if not vis.any():
                continue
            front = (owner > i)
            if o["shadow"] and o["cast"]:
                # pixels of i whose pixel above (within k) is a front part
                k = o["shadow"]
                under = np.zeros_like(vis)
                for dy in range(1, k + 1):
                    sh = np.zeros_like(front)
                    sh[dy:, :] = front[:-dy, :]
                    under |= sh
                sel = vis & under & (idx > 0)
                idx[sel] = np.maximum(idx[sel] - 1, 0)
            if o["line"]:
                p = np.pad(front, 1)
                touch = p[:-2, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]  # above or beside a front part
                touch2 = p[2:, 1:-1]  # front part below: line too
                sel = vis & (touch | touch2)
                idx[sel] = -2  # marker for line colour
        # resolve colours
        for i, (m, mat, o) in enumerate(self.parts):
            vis = owner == i
            ln = vis & (idx == -2)
            img[ln] = mat.line
            rest = vis & (idx >= 0)
            for t, key in enumerate(mat.tones):
                img[rest & (idx == t)] = key
        fig = owner >= 0
        # merge 1 px clusters (same part) into neighbours
        img = _merge_singles(img, owner)
        for m, key in self.overlays:
            img[m] = key
            fig |= m
        # rim
        if rim_key:
            ys_any = np.where(fig.any(axis=1))[0]
            if len(ys_any):
                top, bot = ys_any[0], ys_any[-1]
                lim_top = top + (bot - top) * rim_top
                lim_side = top + (bot - top) * rim_side
                rim_ok = np.zeros_like(fig)
                rim_all = np.zeros_like(fig)
                for i, (m, mat, o) in enumerate(self.parts):
                    if o["rim"]:
                        rim_ok |= owner == i
                    if o["rim"] == "all":
                        rim_all |= owner == i
                yy = np.arange(h)[:, None]
                p = np.pad(fig, 1)
                up = ~p[:-2, 1:-1]
                sides = ~p[1:-1, :-2] | ~p[1:-1, 2:]
                r = fig & rim_ok & ((up & (yy < lim_top)) | (sides & (yy < lim_side)))
                # parts rimmed along every up-facing edge, whatever the height
                # (hair arcs, the drapes of a robe, a coat's leading edge)
                r |= fig & rim_all & up
                r = _drop_lone(r)
                if rim_px > 1:
                    # second row: the pixel under each top-rim pixel
                    r2 = np.zeros_like(r)
                    r2[1:, :] = r[:-1, :] & up[:-1, :]
                    r2 &= fig & rim_ok & (yy < lim_side)
                    r |= r2
                img[r] = rim_key
        if flash:
            keep = np.isin(img, list(keep_flash))
            img[fig & ~keep] = "N8"
        if outline:
            p = np.pad(fig, 1)
            ring = ~fig & (p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:])
            img[ring] = "N1"
            fig = fig | ring
        for m, key in self.after:
            img[m] = key
            fig |= m
        return to_image(img, fig)


def _drop_lone(r):
    lab, n = ndi.label(r, structure=np.ones((3, 3)))
    if n == 0:
        return r
    sizes = ndi.sum(r, lab, range(1, n + 1))
    keep = np.zeros(n + 1, bool)
    keep[1:] = sizes >= 2
    return keep[lab]


def _merge_singles(img, owner):
    h, w = img.shape
    out = img.copy()
    for y in range(h):
        for x in range(w):
            k = img[y, x]
            if not k:
                continue
            same = 0
            neigh = {}
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if dx == 0 and dy == 0:
                        continue
                    yy, xx = y + dy, x + dx
                    if 0 <= yy < h and 0 <= xx < w and owner[yy, xx] == owner[y, x] and img[yy, xx]:
                        if img[yy, xx] == k:
                            same += 1
                        elif dx == 0 or dy == 0:
                            neigh[img[yy, xx]] = neigh.get(img[yy, xx], 0) + 1
            if same == 0 and neigh:
                out[y, x] = max(neigh, key=neigh.get)
    return out


def to_image(img, fig):
    h, w = img.shape
    arr = np.zeros((h, w, 4), np.uint8)
    for key in set(img[fig].tolist()):
        if not key:
            continue
        sel = fig & (img == key)
        arr[sel, :3] = RGB[key]
        arr[sel, 3] = 255
    return Image.fromarray(arr, "RGBA")


# --------------------------------------------------------------------------- strips
def strip(frames):
    w, h = frames[0].size
    out = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        out.paste(f, (i * w, 0))
    return out


def fps_for(ms):
    return round(1000.0 / (sum(ms) / len(ms)), 2)
