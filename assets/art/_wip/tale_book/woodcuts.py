"""Hand-composed woodcut plates for three Tales (round 4 of the tale book art,
after the critics found the pixelised previews mushy in the centre).

Each plate is drawn shape by shape on the px Canvas in the book's three oak
inks (W1 Char, W2 Dark oak, W3 Oak) on bare paper, the way a woodcut is cut:
solid blacks for shadow, parallel hatching for the middle tones, the paper
left white where the light falls. One light source per plate, and the
subject is the brightest, cleanest shape.

* missing_brewer: an empty stool in a pool of lantern light by a freshly
  tapped cask; his apron still on its peg.
* rat_court: the crowned Rat King on a throne of crates and rinds, lit by two
  candles, his court of rats below in silhouette.
* coalhand_lantern: Hal Coalhand waist-deep in the cistern, lantern held
  high, hammer on his shoulder, pillars falling away into the dark.

Writes assets/art/ui/tale_book/ui_tale-vignette_<tale>_224x124.png, framed
like the other plates. Run from the repo root:
python3 assets/art/_wip/tale_book/woodcuts.py
"""
from __future__ import annotations

import math
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "assets", "art", "scenes", "_src"))
from px import Canvas, IDX  # noqa: E402

OUT = os.path.join(ROOT, "assets", "art", "ui", "tale_book")
W, H = 224, 124
IW, IH = W - 6, H - 6           # the plate inside its frame
A, B, C, P = "w1", "w2", "w3", "w6"   # inks, darkest first; P is bare paper


class Plate(Canvas):
    """A Canvas with woodcut tools. Coordinates are plate pixels."""

    def __init__(self) -> None:
        super().__init__(IW, IH, P)

    def grid(self) -> tuple[np.ndarray, np.ndarray]:
        return np.mgrid[0:self.h, 0:self.w]

    def hatch(self, m: np.ndarray, ink: str, every: int = 3, slope: float = 0.0, phase: int = 0) -> None:
        """Parallel lines of [ink] through mask [m], [every] px apart; slope
        0 is horizontal, a large slope near vertical."""
        yy, xx = self.grid()
        if abs(slope) > 50:
            line = (xx + phase) % every == 0
        else:
            line = np.floor(yy - slope * xx + phase).astype(int) % every == 0
        self.a[m & line] = IDX[ink]

    def rect_mask(self, x: int, y: int, w: int, h: int) -> np.ndarray:
        m = np.zeros((self.h, self.w), bool)
        m[max(0, y):max(0, y + h), max(0, x):max(0, x + w)] = True
        return m

    def strokes(self, m: np.ndarray, ink: str, every: int = 3, seed: int = 1,
                lo: int = 2, hi: int = 6, gap: tuple[int, int] = (1, 3), vertical: bool = False) -> None:
        """Cut strokes: short dashes of [ink] ([lo] to [hi] px) with gaps,
        rows [every] px apart and staggered, so a tone reads as gouge marks
        rather than ruled lines."""
        rng = np.random.default_rng(seed)
        a = self.a if not vertical else self.a.T
        mm = m if not vertical else m.T
        h, w = mm.shape
        for y in range(int(rng.integers(0, every)), h, every):
            x = int(rng.integers(0, 4))
            while x < w:
                n = int(rng.integers(lo, hi + 1))
                seg = mm[y, x:x + n]
                a[y, x:x + n][seg] = IDX[ink]
                x += n + int(rng.integers(gap[0], gap[1] + 1))

    def gouge(self, seed: int, inset: float = 0.98) -> None:
        """Clears the plate to bare paper outside an irregular, chipped
        oval, the way the siblings' cuts fade out inside the rule."""
        yy, xx = self.grid()
        nx = (xx - (self.w - 1) / 2) / (self.w / 2)
        ny = (yy - (self.h - 1) / 2) / (self.h / 2)
        ang = np.arctan2(ny, nx)
        r = (np.abs(nx) ** 3 + np.abs(ny) ** 3) ** (1 / 3)
        rng = np.random.default_rng(seed)
        ph = rng.uniform(0, 6.28, 3)
        wob = inset + 0.035 * np.sin(ang * 5 + ph[0]) + 0.025 * np.sin(ang * 11 + ph[1]) + 0.015 * np.sin(ang * 23 + ph[2])
        self.a[r > wob] = IDX[P]

    def clean(self, max_px: int = 2, passes: int = 3) -> None:
        """Merges every 8-connected run of one ink of [max_px] pixels or
        fewer into the most common colour round it: no orphans."""
        from scipy import ndimage
        codes = [IDX[c] for c in (A, B, C, P)]
        h, w = self.a.shape
        for _ in range(passes):
            changed = 0
            for k in codes:
                lab, n = ndimage.label(self.a == k, structure=np.ones((3, 3)))
                if n == 0:
                    continue
                sizes = ndimage.sum(np.ones_like(lab), lab, index=np.arange(1, n + 1))
                small = np.isin(lab, np.nonzero(sizes <= max_px)[0] + 1)
                if not small.any():
                    continue
                pad = np.pad(self.a, 1, mode="edge")
                n8 = np.stack([pad[y:y + h, x:x + w] for y in range(3) for x in range(3) if (y, x) != (1, 1)])
                counts = np.stack([((n8 == j) & (j != k)).sum(axis=0) for j in codes])
                best = np.array(codes)[counts.argmax(axis=0)]
                self.a = np.where(small, best, self.a).astype(np.uint8)
                changed += int(small.sum())
            if not changed:
                break

    def ring(self, cx: float, cy: float, rx: float, ry: float, ink: str, t: float = 1.0) -> None:
        outer = self.ellipse_mask(cx, cy, rx, ry)
        inner = self.ellipse_mask(cx, cy, rx - t, ry - t)
        self.mask_fill(outer & ~inner, ink)

    def png(self) -> Image.Image:
        """Framed plate: Char rule, paper gap, the plate's own Char edge;
        paper is transparent so the page shows through."""
        rgba = np.zeros((H, W, 4), np.uint8)
        img = np.asarray(self.image())
        inner = img.copy()
        paper = self.a == IDX[P]
        inner[paper] = 0
        rgba[3:3 + IH, 3:3 + IW] = inner
        char = (0x3A, 0x1F, 0x1A)
        frame = np.zeros((H, W), bool)
        frame[0, :] = frame[-1, :] = True
        frame[:, 0] = frame[:, -1] = True
        frame[2, 2:-2] = frame[-3, 2:-2] = True
        frame[2:-2, 2] = frame[2:-2, -3] = True
        rgba[frame, :3] = char
        rgba[frame, 3] = 255
        for (cy, cx) in ((0, 0), (0, W - 1), (H - 1, 0), (H - 1, W - 1)):
            rgba[cy, cx, 3] = 0
        return Image.fromarray(rgba, "RGBA")


def barrel_end(p: Plate, cx: float, cy: float, r: float, seed: int) -> None:
    """A cask seen end-on: Char rim, stave strokes on the face, a hoop and a
    bung; the face is left paper where the light catches it (top left)."""
    p.ellipse(cx, cy, r, r, A)
    face = p.ellipse_mask(cx, cy, r - 2, r - 2)
    p.mask_fill(face, P)
    yy, xx = p.grid()
    shade = face & ((xx - cx) + (yy - cy) > -r * 0.3)
    p.strokes(shade, B, every=2, seed=seed, vertical=True, lo=3, hi=7)
    p.ring(cx, cy, r - 5, r - 5, A)
    p.rect(int(cx) - 1, int(cy + r * 0.45), 3, 2, A)


def radiance(p: Plate, cx: float, cy: float, rx: float, ry: float, seed: int, keep: np.ndarray | None = None) -> None:
    """Light from a source at ([cx], [cy]) cut as strokes radiating from it:
    bare paper at the core, Oak rays, Dark oak rays, then solid Char."""
    yy, xx = p.grid()
    d = np.hypot((xx - cx) / rx, (yy - cy) / ry)
    ang = np.degrees(np.arctan2(yy - cy, xx - cx)) % 360
    rng = np.random.default_rng(seed)
    jitter = rng.uniform(0, 3, 120)
    spoke = ((ang + jitter[(ang // 3).astype(int) % 120]) % 6) < 2.2
    mid = (d > 0.5) & (d <= 0.85)
    far = (d > 0.85) & (d <= 1.15)
    m = np.ones_like(d, bool) if keep is None else keep
    p.mask_fill(mid & spoke & m, C)
    p.mask_fill(far & m, B)
    p.mask_fill(far & ~spoke & m, A)
    p.mask_fill((d > 1.15) & m, A)


def darkness(p: Plate, cx: float, cy: float, rx: float, ry: float, seed: int) -> None:
    """Light falling off from ([cx], [cy]): bare paper near it, Oak strokes,
    then Dark oak strokes, then solid Char at the far edges."""
    yy, xx = p.grid()
    d = np.hypot((xx - cx) / rx, (yy - cy) / ry)
    p.strokes((d > 0.55) & (d <= 0.8), C, every=3, seed=seed)
    p.strokes((d > 0.8) & (d <= 1.05), B, every=2, seed=seed + 1)
    p.mask_fill(d > 1.05, B)
    p.strokes(d > 1.05, A, every=2, seed=seed + 2, gap=(1, 2))
    p.mask_fill(d > 1.3, A)


# --- Missing Brewer -----------------------------------------------------------

def missing_brewer() -> Plate:
    p = Plate()
    yy, xx = p.grid()
    floor_y = 86
    lx, ly = 92, 12
    darkness(p, lx + 4, 66, 64, 52, seed=11)
    # The lit wall still has its grain: faint Oak strokes round the light.
    d = np.hypot((xx - lx) / 40.0, (yy - 30) / 34.0)
    p.strokes((d > 0.6) & (yy < floor_y), C, every=3, seed=12)
    # Stone courses: broken Char joints, sparse in the light.
    for row, y in enumerate(range(6, floor_y, 10)):
        p.strokes(p.rect_mask(0, y, IW, 1), A, every=1, seed=40 + row, lo=4, hi=10, gap=(2, 5))
        off = 0 if row % 2 else 12
        for x in range(off, IW, 24):
            p.vline(x, y + 2, min(y + 7, floor_y - 1), A)
    # Doorway on the right: a clean round-headed opening, steps going down.
    door = p.ellipse_mask(176, 40, 20, 20) | p.rect_mask(156, 40, 41, floor_y - 40)
    p.mask_fill(p.ellipse_mask(176, 40, 24, 24) | p.rect_mask(152, 40, 49, floor_y - 40), C)
    p.strokes(p.ellipse_mask(176, 40, 24, 24) | p.rect_mask(152, 40, 49, floor_y - 40), B, every=2, seed=5)
    p.mask_fill(door, A)
    for k, y in enumerate(range(floor_y - 4, 52, -6)):
        p.hline(160 + k * 3, 192 - k * 3, y, B)
        p.hline(160 + k * 3, 192 - k * 3, y + 1, B)
    # Floor: a lit pool round the stool, strokes deepening into the dark.
    floor = yy >= floor_y
    p.mask_fill(floor & ~p.ellipse_mask(lx + 4, floor_y + 14, 56, 14), A)
    p.strokes(floor & p.ellipse_mask(lx + 4, floor_y + 14, 70, 18) & ~p.ellipse_mask(lx + 4, floor_y + 14, 48, 12),
              B, every=2, seed=8)
    p.mask_fill(floor & p.ellipse_mask(lx + 4, floor_y + 14, 48, 12), P)
    p.hline(0, IW - 1, floor_y, A)
    # The lantern: chain, cap, cage, bright glass.
    p.vline(lx, 0, ly - 3, A)
    p.rect(lx - 4, ly - 3, 9, 2, A)
    p.rect(lx - 3, ly - 1, 7, 9, A)
    p.rect(lx - 2, ly, 5, 7, P)
    p.vline(lx, ly + 1, ly + 5, C)
    p.rect(lx - 4, ly + 8, 9, 2, A)
    # Casks on a cradle at the left; the near one freshly tapped.
    p.rect(2, 80, 62, 6, A)
    p.hline(3, 62, 80, C)
    barrel_end(p, 18, 64, 16, seed=21)
    barrel_end(p, 48, 62, 18, seed=22)
    barrel_end(p, 32, 34, 15, seed=23)
    p.rect(46, 77, 6, 3, A)
    p.vline(49, 80, 86, A)
    p.ellipse(52, 90, 7, 2, A)
    # The empty stool, the brightest shape: round seat, three splayed legs,
    # a solid shadow thrown to the right.
    sx, sy = 96, 80
    p.ellipse(sx + 10, sy + 23, 16, 3, B)
    p.ellipse(sx, sy, 19, 6, A)
    p.ellipse(sx, sy - 1, 17, 4.2, C)
    p.ellipse(sx - 3, sy - 2, 11, 2.2, P)
    p.hline(sx - 14, sx + 14, sy + 3, B)
    for (x0, x1) in ((sx - 12, sx - 18), (sx + 12, sx + 18), (sx, sx)):
        for dx in (0, 1, 2):
            p.line(x0 + dx, sy + 5, x1 + dx, sy + 24, A)
    p.hline(sx - 13, sx + 13, sy + 14, A)
    p.hline(sx - 13, sx + 13, sy + 15, A)
    # The mallet he tapped the cask with, left on the cradle.
    p.rect(58, 73, 8, 6, A)
    p.hline(59, 64, 73, C)
    p.line(62, 79, 70, 79, A)
    p.line(62, 78, 70, 78, A)
    # His tankard on its side by the stool, ale spilt towards the door.
    tx, ty = 124, 96
    p.rect(tx, ty, 13, 8, A)
    p.rect(tx + 1, ty + 1, 11, 6, C)
    p.hline(tx + 1, tx + 11, ty + 1, P)
    p.vline(tx + 4, ty + 1, ty + 6, A)
    p.vline(tx + 8, ty + 1, ty + 6, A)
    p.ring(tx + 6, ty - 2, 4, 3, A)
    p.mask_fill(p.ellipse_mask(tx + 22, ty + 6, 9, 2) | p.ellipse_mask(tx + 34, ty + 4, 6, 1.6), A)
    p.gouge(seed=3)
    p.clean()
    return p


# --- Rat Court ----------------------------------------------------------------

def rat(p: Plate, x: int, y: int, s: float, facing: int = 1, rear: bool = False) -> None:
    """A courtier rat in solid Char: a low oval body, a pointed snout, two
    round ears, a thick tail curling away; an Oak line of light along its
    back. [rear] sits it up on its haunches, looking at the throne."""
    if rear:
        body = p.ellipse_mask(x, y - 2 * s, 6 * s, 7 * s)
        hx, hy = x + facing * 3 * s, y - 10 * s
    else:
        body = p.ellipse_mask(x, y, 10 * s, 5 * s)
        hx, hy = x + facing * 10 * s, y - 2 * s
    head = p.ellipse_mask(hx, hy, 4.5 * s, 3.8 * s)
    snout = p.poly_mask([(hx + facing * 2 * s, hy - 3 * s), (hx + facing * 8 * s, hy + 1 * s), (hx + facing * 2 * s, hy + 3 * s)])
    ears = p.ellipse_mask(hx - facing * 1.5 * s, hy - 4 * s, 2.2 * s, 2.2 * s) | p.ellipse_mask(hx + facing * 1.5 * s, hy - 4.5 * s, 2 * s, 2 * s)
    m = body | head | snout | ears
    p.mask_fill(m, A)
    top = m & ~np.roll(m, 1, axis=0)
    p.mask_fill(top & np.roll(m, -1, axis=0), C)
    p.px(int(hx + facing * 3 * s), int(hy - 1 * s), C)
    tx, ty = x - facing * 9 * s, y + 2 * s
    n = int(18 * s)
    for k in range(n):
        t = k / n
        yk = int(round(ty + 4 * s * math.sin(t * math.pi * 1.3)))
        xk = int(round(tx - facing * k))
        p.px(xk, yk, A)
        p.px(xk, yk + 1, A)
        if k < n // 2:
            p.px(xk, yk - 1, A)


def rat_court() -> Plate:
    p = Plate()
    yy, xx = p.grid()
    floor_y = 80
    kx, ky = 104, 38
    radiance(p, kx + 2, ky - 4, 58, 44, seed=31)
    # Vaults behind: Char masses with round openings.
    for ax in (26, 192):
        p.mask_fill(p.rect_mask(ax - 26, 0, 52, floor_y) & ~p.ellipse_mask(ax, 34, 14, 18) & ~p.rect_mask(ax - 14, 34, 28, floor_y), A)
    # Throne of crates.
    for i, (x, y, w, h) in enumerate([(68, 66, 80, 14), (78, 54, 60, 13)]):
        p.rect(x, y, w, h, A)
        p.rect(x + 1, y + 2, w - 2, h - 3, C)
        p.strokes(p.rect_mask(x + 1, y + 2, w - 2, h - 3), B, every=2, seed=50 + i, vertical=True, lo=3, hi=8)
        p.hline(x + 1, x + w - 2, y + 1, P)
        for k in range(x + 13, x + w - 4, 13):
            p.vline(k, y + 2, y + h - 2, A)
    # The wager: a die on the top crate and a stack of coins.
    p.rect(122, 42, 12, 12, A)
    p.rect(123, 43, 10, 10, P)
    p.rect(124, 44, 2, 2, A)
    p.rect(127, 47, 2, 2, A)
    p.rect(130, 50, 2, 2, A)
    p.hline(123, 132, 52, C)
    p.vline(132, 43, 52, C)
    for k in range(3):
        p.rect(84, 50 - k * 2, 8, 2, A)
        p.hline(85, 90, 50 - k * 2, C)
    # The King: pear body, side-on head with a long snout, mantle, tail.
    body = p.ellipse_mask(kx, ky + 1, 14, 16)
    head = p.ellipse_mask(kx + 3, ky - 17, 7, 6.5)
    snout = p.poly_mask([(kx + 7, ky - 21), (kx + 20, ky - 15), (kx + 7, ky - 12)])
    ear = p.ellipse_mask(kx - 3, ky - 20, 3, 3.5)
    mantle = p.poly_mask([(kx - 9, ky - 12), (kx + 5, ky - 11), (kx + 9, ky + 16), (kx - 20, ky + 16)])
    king = body | head | snout | ear | mantle
    p.mask_fill(king, A)
    edge = king & ~np.roll(king, -1, axis=1) & (yy < ky + 14)
    p.mask_fill(edge, C)
    p.strokes(p.ellipse_mask(kx + 6, ky + 2, 5, 9) & body & ~edge, C, every=2, seed=61)
    p.px(kx + 8, ky - 18, P)
    for k in range(34):
        tx_, ty_ = int(kx - 14 - k * 0.6), int(ky + 16 + 9 * math.sin(k / 34 * math.pi))
        p.rect(tx_, ty_, 2, 2 if k < 24 else 1, A)
    # Crown: a band with three pointed tips, set on the crown of his head.
    cx0, cy0 = kx - 3, ky - 28
    p.rect(cx0, cy0 + 4, 13, 3, A)
    for k in range(3):
        bx = cx0 + 1 + k * 5
        p.mask_fill(p.poly_mask([(bx - 1.5, cy0 + 4.5), (bx + 0.5, cy0 - 1), (bx + 2.5, cy0 + 4.5)]), A)
    p.hline(cx0 + 1, cx0 + 11, cy0 + 5, C)
    # Sceptre: a lit candle stub held up.
    p.rect(kx + 18, ky - 6, 3, 16, A)
    p.mask_fill(p.poly_mask([(kx + 17.5, ky - 7), (kx + 19.5, ky - 15), (kx + 21.5, ky - 7)]), A)
    p.px(kx + 19, ky - 10, P)
    p.px(kx + 19, ky - 11, P)
    # Candles on the lower step.
    for (cx, cy) in ((74, 64), (142, 64)):
        halo = p.ellipse_mask(cx + 1, cy - 10, 9, 8) & ~p.ellipse_mask(cx + 1, cy - 10, 6, 5)
        p.mask_fill(halo & (p.a != IDX[A]), C)
        p.mask_fill(p.ellipse_mask(cx + 1, cy - 10, 6, 5), P)
        p.rect(cx - 1, cy - 6, 4, 7, A)
        p.rect(cx, cy - 5, 2, 5, P)
        p.mask_fill(p.poly_mask([(cx - 1, cy - 7), (cx + 1, cy - 15), (cx + 3, cy - 7)]), A)
        p.mask_fill(p.poly_mask([(cx, cy - 8), (cx + 1, cy - 12), (cx + 2, cy - 8)]), P)
    # Floor: the court dark against a lit band of flags.
    floor = yy >= floor_y
    p.mask_fill(floor, P)
    p.strokes(floor & ~p.ellipse_mask(108, 84, 56, 9), B, every=2, seed=71)
    p.strokes(floor & ~p.ellipse_mask(108, 84, 96, 22), A, every=2, seed=72, gap=(1, 2))
    p.hline(0, IW - 1, floor_y, A)
    for (x, y, sc, f, rear) in ((30, 100, 1.3, 1, False), (76, 108, 1.45, 1, False), (146, 106, 1.4, -1, False), (190, 98, 1.25, -1, False)):
        rat(p, x, y, sc, f, rear)
    p.gouge(seed=5)
    p.clean()
    return p


# --- Coalhand's Lantern -------------------------------------------------------

def coalhand_lantern() -> Plate:
    p = Plate()
    yy, xx = p.grid()
    water_y = 84
    lx, ly = 136, 40
    radiance(p, lx - 16, ly + 12, 74, 56, seed=81)
    # The cistern: tall pointed arches on thick piers, drips off the lips.
    for ax in (20, 198):
        pier = p.rect_mask(ax - 14, 0, 28, water_y)
        p.mask_fill(pier, A)
        p.mask_fill(p.rect_mask(ax + (8 if ax < lx else -11), 6, 3, water_y - 6), B)
    arch_lip = p.rect_mask(0, 0, IW, 6) & ~p.ellipse_mask(lx - 20, 40, 88, 38)
    p.mask_fill(arch_lip, A)
    for (x, y0, n) in ((40, 6, 6), (48, 8, 3), (176, 7, 5), (168, 9, 7), (60, 4, 4)):
        p.vline(x, y0, y0 + n, A)
        p.px(x, y0 + n + 2, A)
        p.px(x, y0 + n + 3, A)
    # Water: dark, broken by the lantern's reflection and a few ripples.
    water = yy >= water_y
    p.mask_fill(water, B)
    p.strokes(water, A, every=2, seed=91, lo=4, hi=10, gap=(1, 2))
    for row, y in enumerate(range(water_y + 2, IH, 3)):
        w_ = max(2, 9 - row // 2)
        p.hline(lx - w_ // 2 + (row % 3) - 1, lx + w_ // 2 + (row % 3) - 1, y, P if row < 8 else C)
    p.hline(0, IW - 1, water_y, A)
    # Hal: a broad smith in solid Char, standing thigh-deep, head bowed a
    # little, the lantern held out at his side; his hammer over his
    # shoulder, its head clear of his own.
    hx, hy = 104, 54
    torso = p.poly_mask([(hx - 17, hy - 9), (hx - 10, hy - 14), (hx + 10, hy - 14), (hx + 16, hy - 9),
                         (hx + 13, water_y + 1), (hx - 13, water_y + 1)])
    neck = p.rect_mask(hx - 3, hy - 18, 8, 5)
    head = p.ellipse_mask(hx + 2, hy - 22, 6, 7)
    arm = p.poly_mask([(hx + 10, hy - 13), (hx + 17, hy - 8), (lx - 2, ly + 9), (lx - 4, ly + 4)])
    hand = p.ellipse_mask(lx - 3, ly + 6, 3.5, 3.5)
    # His other arm bent up to the shoulder, fist on the hammer's haft.
    arm2 = p.poly_mask([(hx - 17, hy - 9), (hx - 10, hy - 11), (hx - 12, hy - 1), (hx - 19, hy + 1)])
    arm2 |= p.poly_mask([(hx - 19, hy + 1), (hx - 12, hy - 1), (hx - 8, hy - 12), (hx - 13, hy - 14)])
    hal = torso | neck | head | arm | hand | arm2
    p.mask_fill(hal, A)
    p.mask_fill(hal & ~np.roll(hal, -1, axis=1) & (yy < water_y), C)
    p.mask_fill(p.ellipse_mask(hx + 6, hy - 23, 2, 3) & head & ~np.roll(head, -2, axis=1), C)
    # Hammer on the shoulder: a short haft from his fist back over the
    # shoulder, the heavy head behind it, clear of his own head.
    p.line(hx - 11, hy - 12, hx - 24, hy - 22, A)
    p.line(hx - 11, hy - 11, hx - 24, hy - 21, A)
    p.line(hx - 11, hy - 13, hx - 24, hy - 23, A)
    p.line(hx - 11, hy - 14, hx - 22, hy - 23, C)
    p.rect(hx - 31, hy - 29, 9, 13, A)
    p.vline(hx - 22, hy - 28, hy - 17, C)
    p.hline(hx - 30, hx - 22, hy - 29, C)
    p.vline(hx - 31, hy - 28, hy - 17, C)
    # Leather apron: straps and bib picked out in Dark oak on the Char.
    p.line(hx - 6, hy - 13, hx - 4, hy - 4, B)
    p.line(hx + 7, hy - 13, hx + 5, hy - 4, B)
    p.hline(hx - 5, hx + 5, hy - 4, B)
    p.vline(hx - 7, hy - 3, water_y - 1, B)
    p.vline(hx + 7, hy - 3, water_y - 1, B)
    # The lantern hanging from his fist: hoop, cage, bright glass.
    p.vline(lx, ly + 9, ly + 12, A)
    p.rect(lx - 5, ly + 12, 11, 2, A)
    p.rect(lx - 5, ly + 14, 11, 13, A)
    p.rect(lx - 3, ly + 15, 7, 11, P)
    p.vline(lx - 3, ly + 15, ly + 25, C)
    p.rect(lx - 6, ly + 27, 13, 2, A)
    # Ripples round his legs.
    p.ellipse(hx, water_y + 2, 20, 2.5, A)
    p.hline(hx + 10, hx + 19, water_y + 3, C)
    p.hline(hx - 19, hx - 12, water_y + 3, C)
    p.gouge(seed=9)
    p.clean()
    return p


TALES = {
    "missing_brewer": missing_brewer,
    "rat_court": rat_court,
    "coalhand_lantern": coalhand_lantern,
}


def main() -> None:
    for tale, fn in TALES.items():
        path = os.path.join(OUT, "ui_tale-vignette_%s_224x124.png" % tale.replace("_", "-"))
        fn().png().save(path)
        print("wrote", os.path.relpath(path, ROOT))


if __name__ == "__main__":
    main()
