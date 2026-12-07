"""Tobin's Ledger as an open book (tale selection, tales.md UI Requirements).

Builds the art for src/meta/tavern/panels/tale_panel.gd:

* ui_tale-book_spread_584x330.png: the open book, leather cover with a
  tooled Gold rule and brass corners, two blank parchment pages with a
  shaded gutter, ruled Ledger margins and the page stack under each page.
  Text and art are laid on it at run time.
* ui_tale-book_ribbon_9x40.png: the Blood red silk bookmark hanging from
  the spine (it marks Tonight's chosen Tale).
* ui_tale-book_seal_30x30.png: the wax seal pressed on a chosen Tale.
* ui_tale-book_corner_*.png: the dog-eared page corners that turn the page
  (normal and lit), for each side.
* ui_tale-book_rule_120x5.png: the ink flourish between sections.
* ui_tale-vignette_<tale>_224x124.png: one woodcut vignette per Tale,
  from ElevenLabs gpt-image-2.5 previews in gen/vig_*.jpg (prompts in
  prompts.md): greyscale, box downscale, four ink tones of the oak ramp,
  orphans removed, an irregular torn edge onto bare page.

Art bible 7: the Ledger is ink on parchment (Straw W6 fill, Honey and Tan
edges); text is Soot N2 on parchment. Master palette only, plus the
Hearthlight ramp for brass and lamp-warmth. Alpha is 0 or 255.

Run from the repo root:  python3 assets/art/_wip/tale_book/book.py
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

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ROOT, "assets", "art", "ui", "tale_book")

W, H = 584, 330
SPINE = W // 2
STACK = 6            # page-stack lines under the pages
PAGE_TOP = 9
PAGE_BOTTOM = H - 12 - STACK

TALES = ["missing_brewer", "rat_court", "debt_called_in", "drowned_choir",
         "ember_wedding", "coalhand_lantern", "dealers_shadow", "founders_stake"]


SIDE = 14             # leather visible beside the pages
TOPC = 9              # leather above the pages
BOT = 12              # leather below the page stack
EDGE = 4              # page-stack lines visible on the outer sides


def _dip(x: int) -> int:
    """How far the page top dips towards the spine (pages bow into the
    gutter), 0 at the outer edge, 3 at the spine."""
    d = abs(x - SPINE) / float(SPINE - SIDE)
    return int(round(4 * max(0.0, 1.0 - d) ** 5))


def spread() -> Canvas:
    c = Canvas(W, H)
    pt, pb = PAGE_TOP, PAGE_BOTTOM
    # --- Leather cover: Dark oak board, Char rim and shadow, Oak lit top.
    c.rect(2, 0, W - 4, H, "w2")
    c.rect(0, 2, W, H - 4, "w2")
    c.rect(1, 1, W - 2, H - 2, "w2")
    c.hline(3, W - 4, 1, "w3")
    c.hline(2, W - 3, 2, "w3")
    c.vline(1, 3, H - 4, "w3")
    c.vline(2, 3, H - 5, "w3")
    for k in range(3):
        c.hline(2, W - 3, H - 2 - k, "w1")
    c.vline(W - 2, 3, H - 4, "w1")
    c.vline(W - 3, 3, H - 4, "w1")
    # Leather grain: Char flecks in 2 to 3 px runs, fixed pattern.
    rng = np.random.default_rng(7)
    for _ in range(420):
        x = int(rng.integers(4, W - 7)); y = int(rng.integers(4, H - 5))
        c.hline(x, x + int(rng.integers(1, 3)), y, "w1")
    # Tooled Gold rule round the board, 5 px in, with a corner knot.
    c.hline(6, W - 7, 5, "H4")
    c.hline(6, W - 7, H - 6, "H3")
    c.vline(5, 6, H - 7, "H4")
    c.vline(W - 6, 6, H - 7, "H3")
    # Brass corners: a 13 px cap lit from the top. Gold body, a one pixel
    # Spark lip on the top edge only, Hearth shade on the hypotenuse and the
    # lower edges, a rivet in each.
    n = 13
    for fx in (False, True):
        for fy in (False, True):
            for k in range(n):
                for j in range(n - k):
                    x = j if not fx else W - 1 - j
                    y = k if not fy else H - 1 - k
                    if j == n - 1 - k:
                        col = "H2"
                    elif k == 0 and not fy:
                        col = "H6"
                    elif j == 0 and not fx:
                        col = "H5"
                    elif (k == 0 and fy) or (j == 0 and fx):
                        col = "H3"
                    elif j + k >= n - 3:
                        col = "H3"
                    else:
                        col = "H4"
                    c.px(x, y, col)
            sx = 3 if not fx else W - 5
            sy = 3 if not fy else H - 5
            c.px(sx, sy, "H6")
            c.px(sx + 1, sy, "H5")
            c.px(sx, sy + 1, "H5")
            c.px(sx + 1, sy + 1, "H2")
    # Spine: the board folds, a Char groove.
    c.vline(SPINE - 1, 0, H - 1, "w1")
    c.vline(SPINE, 0, H - 1, "w1")
    c.vline(SPINE - 2, 0, H - 1, "w3")

    # --- Page block: stack lines on the outer sides and under each page.
    for side in (0, 1):
        for k in range(EDGE):
            x = SIDE - EDGE + k if side == 0 else W - SIDE + EDGE - 1 - k
            col = "w5" if k % 2 else "w4"
            c.vline(x, pt + 2 + (EDGE - k), pb + STACK - 1 - (EDGE - k) // 2, col)
    for x in range(SIDE - 1, W - SIDE + 1):
        if x in (SPINE - 1, SPINE):
            continue
        d = abs(x - SPINE) / float(SPINE - SIDE)
        n = 2 + int(round((STACK - 2) * min(1.0, d * 1.8)))
        for k in range(n):
            c.px(x, pb + k, "w5" if k % 2 == 0 else "w4")
        c.px(x, pb + n, "w3")

    # --- Pages: Straw parchment, top edge dipping into the gutter.
    for x in range(SIDE, W - SIDE):
        top = pt + _dip(x)
        c.vline(x, top, pb - 1, "w6")
    c.vline(SIDE, pt, pb - 1, "w5")
    c.vline(W - SIDE - 1, pt, pb - 1, "w5")
    # Gutter: Honey band, Tan, Oak crease (the fold falls away from the light).
    for x in range(SPINE - 14, SPINE + 14):
        d = abs(x - SPINE + 0.5)
        tone = None
        if d < 1:
            tone = "w3"
        elif d < 3:
            tone = "w4"
        elif d < 9:
            tone = "w5"
        elif d < 13 and int(d) % 2 == 0:
            tone = "w5"
        if tone:
            c.vline(x, pt + _dip(x), pb - 1, tone)
    # Ledger margins: a Blood double rule at each page's inner margin and a
    # Tan rule under the head of each page.
    for xm in (SIDE + 14, SPINE + 16):
        c.vline(xm, pt + 8, pb - 30, "f2")
        c.vline(xm + 2, pt + 8, pb - 30, "f2")
    for x0, x1 in ((SIDE + 8, SPINE - 14), (SPINE + 13, W - SIDE - 9)):
        c.hline(x0, x1, pt + 7, "w4")
    # Ink outer outline (art bible 8.2: UI pieces carry a 1 px Ink edge).
    o = c.opaque()
    pad = np.pad(o, 1, constant_values=False)
    edge = o & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    c.mask_fill(edge, "n1")
    c.outline()
    return c


def ribbon() -> Canvas:
    """The silk bookmark, 9 x 40, lit from the top: it comes out of the
    spine's shadow (Wine), catches the light (Ember red lip on its left
    edge, Blood body, Wine on its shaded right edge), turns once half way
    down so the shading swaps sides, and ends in a forked tail."""
    c = Canvas(9, 40)
    for y in range(0, 34):
        c.hline(1, 7, y, "f2")
        if y < 3:
            c.hline(1, 7, y, "f1")
            continue
        if y < 15 or y > 18:
            c.px(1, y, "f3")
            c.px(7, y, "f1")
        else:
            c.px(1, y, "f1")
            c.px(7, y, "f3")
    # The turn: a light crease where the silk folds over.
    c.hline(2, 6, 15, "f1")
    c.hline(2, 6, 16, "f3")
    # Forked tail with a notch.
    for k in range(6):
        c.hline(1, 3 - k // 3, 34 + k, "f2")
        c.hline(5 + k // 3, 7, 34 + k, "f2")
        c.px(1, 34 + k, "f3")
        c.px(7, 34 + k, "f1")
    c.outline()
    return c


def seal() -> Canvas:
    """A pressed wax seal, 30 x 30, lit from the top: Ember red wax, a
    Flame lip on the upper rim and Blood under the lower rim, a sunken
    face (shadowed under its top edge, lit along its bottom edge) and the
    Flagon's tankard raised on it, with a short drip of wax at one side."""
    c = Canvas(30, 30)
    cx, cy = 14.5, 14.0
    yy, xx = np.mgrid[0:30, 0:30]
    ang = np.arctan2(yy - cy, xx - cx)
    rad = np.hypot(yy - cy, xx - cx)
    edge = 12.4 + 0.9 * np.sin(ang * 3 + 0.9)
    blob = (rad <= edge) | ((xx >= 21) & (xx <= 23) & (yy >= 20) & (yy <= 27) & (rad <= 15.5))
    c.mask_fill(blob, "f3")
    c.mask_fill(blob & (yy - cy < 0) & (rad > edge - 2.2), "f4")
    c.mask_fill(blob & (yy - cy > 2) & (rad > edge - 2.2), "f2")
    c.mask_fill(blob & (yy > 25), "f2")
    face = rad <= 8.6
    c.mask_fill(face, "f3")
    c.mask_fill(face & (rad > 7.6) & (yy - cy < 0), "f1")
    c.mask_fill(face & (rad > 7.6) & (yy - cy > 1), "f4")
    # The raised tankard, 11 x 11: Flame lit top and left, Blood shade.
    rows = [
        ".aaaaaa....",
        "abbbbbbc...",
        "abffffbcaa.",
        "abffffbc.ac",
        "abffffbc.ac",
        "abffffbc.ac",
        "abffffbcac.",
        "abffffbc...",
        "abbbbbbc...",
        ".cccccc....",
    ]
    c.stamp(9, 9, rows, {"a": "f4", "b": "f3", "c": "f1", "f": "f2"})
    c.px(6, 6, "f5")
    c.px(7, 5, "f5")
    c.outline()
    return c


def corner(side: str, lit: bool) -> Canvas:
    """A dog-eared page corner, 24 x 24, laid over the page's outer bottom
    corner. The corner of the page is folded up along a diagonal: below the
    fold the page underneath shows (Honey, with a Tan shadow along the
    fold); above it lies the turned flap (its underside, Honey with a Straw
    lip on its top edge, lit from above) with an inked arrow. One clean Ink
    stair marks the fold and the flap's two edges. [lit] is the hovered or
    pressed state (Straw flap, Blood arrow). [side] is "right"
    (bottom-right corner) or "left" (mirrored)."""
    n, s = 24, 15
    c = Canvas(n, n)
    last = n - 1
    flap, lip, ink = ("w5", "w6", "w2") if not lit else ("w6", "n8", "f2")
    diag = 2 * last - s
    for y in range(n):
        for x in range(n):
            if x + y <= diag and x >= last - s and y >= last - s:
                c.px(x, y, flap)
    # The flap's top edge catches the light.
    c.hline(last - s + 1, last - 1, last - s + 1, lip)
    c.outline()
    # The flap lifts off the page: a Honey shadow round its two free edges.
    c.outline("w5")
    # A single Ink stair along the fold; the page underneath is the
    # book's own paper, so only its shadow along the fold is drawn.
    for k in range(s + 1):
        c.px(last - s + k, last - k, "n1")
    for y in range(n):
        for x in range(n):
            if diag < x + y <= diag + 2:
                c.px(x, y, "w4" if x + y == diag + 1 else "w5")
    rows = [
        "...x...",
        "...xx..",
        "xxxxxx.",
        "xxxxxxx",
        "xxxxxx.",
        "...xx..",
        "...x...",
    ]
    c.stamp(last - s + 2, last - s + 2, rows, {"x": ink})
    if side == "left":
        c = c.flipped()
    return c


def rule() -> Canvas:
    """An ink flourish between sections, 120 x 5: a tapering line with a
    diamond in the middle."""
    c = Canvas(120, 5)
    mid = 60
    for x in range(4, 116):
        d = abs(x - mid)
        c.px(x, 2, "w3")
        if d < 30:
            c.px(x, 2, "w2")
    for k in range(3):
        c.hline(mid - k, mid + k - 1, 2 - (2 - k), "w2")
        c.hline(mid - k, mid + k - 1, 2 + (2 - k), "w2")
    c.rect(mid - 3, 2, 6, 1, "w2")
    c.px(2, 2, "w4")
    c.px(117, 2, "w4")
    return c


INKS = [(0x3A, 0x1F, 0x1A), (0x5C, 0x33, 0x24), (0x85, 0x50, 0x2F)]
PAPER = 3

# Where each woodcut is cropped from its source (fractions of the source:
# x0, y0, x1, y1), so the subject fills the plate at 1x.
CROPS = {
    "dealers_shadow": (0.0, 0.0, 0.9, 0.89),
    "rat_court": (0.03, 0.0, 0.97, 0.94),
}


# Tone breaks per plate (ink, ink, ink | paper); darker sources get lower
# first breaks so their shadows keep some line work.
LEVELS = {
    "dealers_shadow": [0.1, 0.3, 0.62],
    "coalhand_lantern": [0.14, 0.36, 0.64],
}


def _clean_clusters(lvl: np.ndarray, max_px: int, passes: int = 3) -> np.ndarray:
    """Every 8-connected run of one tone of [max_px] pixels or fewer takes
    the most common tone round it, so each cluster is a deliberate mark."""
    from scipy import ndimage
    h, w = lvl.shape
    for _ in range(passes):
        changed = 0
        for k in range(PAPER + 1):
            lab, n = ndimage.label(lvl == k, structure=np.ones((3, 3)))
            if n == 0:
                continue
            sizes = ndimage.sum(np.ones_like(lab), lab, index=np.arange(1, n + 1))
            small = np.isin(lab, np.nonzero(sizes <= max_px)[0] + 1)
            if not small.any():
                continue
            pad = np.pad(lvl, 1, mode="edge")
            n8 = np.stack([pad[y:y + h, x:x + w] for y in range(3) for x in range(3) if (y, x) != (1, 1)])
            counts = np.stack([((n8 == j) & (j != k)).sum(axis=0) for j in range(PAPER + 1)])
            best = counts.argmax(axis=0)
            lvl = np.where(small, best, lvl)
            changed += int(small.sum())
        if changed == 0:
            break
    return lvl


def vignette(src: str, tale: str = "", w: int = 224, h: int = 124) -> Image.Image:
    """Woodcut preview -> a printed plate: three oak-ramp inks and bare
    paper, small clusters merged, inside a ruled frame with clipped
    corners (art bible 7: chamfered rectangles)."""
    from scipy import ndimage
    im = Image.open(src).convert("L")
    sw, sh = im.size
    x0, y0, x1, y1 = CROPS.get(tale, (0.012, 0.02, 0.988, 0.98))
    im = im.crop((int(x0 * sw), int(y0 * sh), int(x1 * sw), int(y1 * sh)))
    iw, ih = w - 6, h - 6
    im = im.resize((iw * 2, ih * 2), Image.LANCZOS)
    a = np.asarray(im).astype(float)
    a = ndimage.median_filter(a, size=3)
    a = np.asarray(Image.fromarray(a.astype(np.uint8)).resize((iw, ih), Image.BOX)).astype(float)
    lo, hi = np.percentile(a, 3), np.percentile(a, 88)
    a = np.clip((a - lo) / max(1.0, hi - lo), 0, 1)
    lvl = np.digitize(a, LEVELS.get(tale, [0.22, 0.42, 0.66]))            # 3 = bare paper
    lvl = _clean_clusters(lvl, 2)
    lvl = _clean_clusters(lvl, 4, passes=2)
    rgba = np.zeros((h, w, 4), np.uint8)
    inner = np.full((ih, iw, 4), 0, np.uint8)
    for k, col in enumerate(INKS):
        m = lvl == k
        inner[m, :3] = col
        inner[m, 3] = 255
    rgba[3:3 + ih, 3:3 + iw] = inner
    # Frame: a Char rule round the plate, a paper gap, the plate's own edge.
    frame = np.zeros((h, w), bool)
    frame[0, :] = frame[-1, :] = True
    frame[:, 0] = frame[:, -1] = True
    edge = np.zeros((h, w), bool)
    edge[2, 2:-2] = edge[-3, 2:-2] = True
    edge[2:-2, 2] = edge[2:-2, -3] = True
    for m in (frame, edge):
        rgba[m, :3] = INKS[0]
        rgba[m, 3] = 255
    # Clip the outer corners.
    for (cy, cx) in ((0, 0), (0, w - 1), (h - 1, 0), (h - 1, w - 1)):
        rgba[cy, cx, 3] = 0
    return Image.fromarray(rgba, "RGBA")


def save(c, name: str) -> None:
    img = c.image() if isinstance(c, Canvas) else c
    path = os.path.join(OUT, name)
    img.save(path)
    print("wrote", os.path.relpath(path, ROOT))


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    save(spread(), "ui_tale-book_spread_%dx%d.png" % (W, H))
    save(ribbon(), "ui_tale-book_ribbon_9x40.png")
    save(seal(), "ui_tale-book_seal_30x30.png")
    for side in ("left", "right"):
        save(corner(side, False), "ui_tale-book_corner_%s_24x24.png" % side)
        save(corner(side, True), "ui_tale-book_corner_%s-lit_24x24.png" % side)
    save(rule(), "ui_tale-book_rule_120x5.png")
    for t in TALES:
        save(vignette(os.path.join(HERE, "gen", "vig_%s.jpg" % t), t), "ui_tale-vignette_%s_224x124.png" % t.replace("_", "-"))


if __name__ == "__main__":
    main()
