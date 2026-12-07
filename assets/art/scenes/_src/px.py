"""Pixel toolkit for the interlude scenes (Treasure, Hearth, Merchant, results).

Hand placement on the 640 x 360 game grid with numpy: every pixel is an index
into one table of named palette colours (art bible 4.1 master 32 plus the 4.2
accent ramps), index 0 is transparent. Library only; build.py writes the PNGs.

Colour codes are short names: master ids in lower case (n1..n8 neutrals,
w1..w6 oak and skin, f1..f6 ember, c1..c6 stone and night, l1..l3 moss,
a1..a3 arcane) and the accent ramps in upper case (H1..H6 Hearthlight,
M1..M6 Cellar Mould, T1..T6 Drowned Teal, V1..V6 Velvet).
"""
from __future__ import annotations

import numpy as np
from PIL import Image, ImageDraw

MASTER = {
    "n1": "#0E0A12", "n2": "#1C1622", "n3": "#2E2536", "n4": "#463B4F",
    "n5": "#6A5E6E", "n6": "#988C94", "n7": "#CBBFB8", "n8": "#F4EDE1",
    "w1": "#3A1F1A", "w2": "#5C3324", "w3": "#85502F", "w4": "#B07444",
    "w5": "#D9A066", "w6": "#F2CF8C",
    "f1": "#4A1420", "f2": "#7A1F2B", "f3": "#B3322F", "f4": "#E0602F",
    "f5": "#F7A13B", "f6": "#FFE27A",
    "c1": "#142033", "c2": "#1F3550", "c3": "#2F5470", "c4": "#4C7F94",
    "c5": "#7FB3B8", "c6": "#C2E3DC",
    "l1": "#25381F", "l2": "#4F6B2E", "l3": "#94B04A",
    "a1": "#3D2459", "a2": "#6B3F8C", "a3": "#A574C9",
}
RAMPS = {
    "H": ["#2A140F", "#5E2A12", "#A84A18", "#E07B23", "#FFB54D", "#FFE8B0"],
    "M": ["#1B1A10", "#36341C", "#5C5A2A", "#8A8638", "#B8B254", "#DCD98E"],
    "T": ["#08181C", "#0F3036", "#175058", "#23787A", "#4FA9A0", "#A6E0CC"],
    "V": ["#1A0B1E", "#3A1238", "#631C55", "#8E2C6E", "#C04F8A", "#F08CB4"],
}

CODES: list[str] = ["."]
HEX: list[str] = [""]
for _k, _v in MASTER.items():
    CODES.append(_k)
    HEX.append(_v)
for _r, _vals in RAMPS.items():
    for _i, _v in enumerate(_vals):
        CODES.append("%s%d" % (_r, _i + 1))
        HEX.append(_v)
IDX = {c: i for i, c in enumerate(CODES)}
RGBA = np.zeros((len(CODES), 4), dtype=np.uint8)
for _i, _h in enumerate(HEX):
    if _h:
        RGBA[_i] = [int(_h[1:3], 16), int(_h[3:5], 16), int(_h[5:7], 16), 255]

#: Ink, the outer outline (N1).
INK = "n1"

#: Stone ramps per act, dark to light (5 steps), and the act accent ramp.
ACTS = {
    1: {"stone": ["n1", "n2", "n3", "n4", "n5", "n6"], "ramp": "M"},
    2: {"stone": ["c1", "c1", "c2", "c3", "c4", "c5"], "ramp": "T"},
    3: {"stone": ["n1", "n2", "n3", "n4", "n5", "n6"], "ramp": "V"},
}


def i(code: str) -> int:
    return IDX[code]


class Canvas:
    """A grid of palette indices (0 transparent)."""

    def __init__(self, w: int, h: int, fill: str = "."):
        self.w = w
        self.h = h
        self.a = np.full((h, w), IDX[fill], dtype=np.uint8)

    # -- access -------------------------------------------------------
    def get(self, x: int, y: int) -> str:
        if 0 <= x < self.w and 0 <= y < self.h:
            return CODES[self.a[y, x]]
        return "."

    def px(self, x: int, y: int, c: str) -> None:
        if 0 <= x < self.w and 0 <= y < self.h:
            self.a[y, x] = IDX[c]

    def opaque(self) -> np.ndarray:
        return self.a != 0

    def copy(self) -> "Canvas":
        out = Canvas(self.w, self.h)
        out.a = self.a.copy()
        return out

    # -- primitives ---------------------------------------------------
    def rect(self, x: int, y: int, w: int, h: int, c: str) -> None:
        x0, y0 = max(0, x), max(0, y)
        x1, y1 = min(self.w, x + w), min(self.h, y + h)
        if x1 > x0 and y1 > y0:
            self.a[y0:y1, x0:x1] = IDX[c]

    def hline(self, x0: int, x1: int, y: int, c: str) -> None:
        self.rect(min(x0, x1), y, abs(x1 - x0) + 1, 1, c)

    def vline(self, x: int, y0: int, y1: int, c: str) -> None:
        self.rect(x, min(y0, y1), 1, abs(y1 - y0) + 1, c)

    def line(self, x0: int, y0: int, x1: int, y1: int, c: str) -> None:
        dx = abs(x1 - x0)
        dy = -abs(y1 - y0)
        sx = 1 if x0 < x1 else -1
        sy = 1 if y0 < y1 else -1
        err = dx + dy
        while True:
            self.px(x0, y0, c)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy
                x0 += sx
            if e2 <= dx:
                err += dx
                y0 += sy

    def mask_fill(self, m: np.ndarray, c: str) -> None:
        self.a[m] = IDX[c]

    def where(self, codes) -> np.ndarray:
        if isinstance(codes, str):
            codes = [codes]
        return np.isin(self.a, [IDX[c] for c in codes])

    def ellipse_mask(self, cx: float, cy: float, rx: float, ry: float) -> np.ndarray:
        yy, xx = np.mgrid[0:self.h, 0:self.w]
        return ((xx + 0.5 - cx) / rx) ** 2 + ((yy + 0.5 - cy) / ry) ** 2 <= 1.0

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, c: str) -> None:
        self.mask_fill(self.ellipse_mask(cx, cy, rx, ry), c)

    def poly_mask(self, pts) -> np.ndarray:
        im = Image.new("L", (self.w, self.h), 0)
        ImageDraw.Draw(im).polygon([tuple(p) for p in pts], fill=255)
        return np.array(im) > 0

    def poly(self, pts, c: str) -> None:
        self.mask_fill(self.poly_mask(pts), c)

    def stamp(self, x: int, y: int, rows: list[str], key: dict[str, str]) -> None:
        """Pastes character rows at (x, y) through [key] (one char to one
        code); '.' and ' ' are skipped."""
        for j, row in enumerate(rows):
            for k, ch in enumerate(row):
                if ch in ". ":
                    continue
                self.px(x + k, y + j, key[ch])

    def blit(self, other: "Canvas", x: int, y: int) -> None:
        sx0, sy0 = max(0, -x), max(0, -y)
        dx0, dy0 = max(0, x), max(0, y)
        w = min(other.w - sx0, self.w - dx0)
        h = min(other.h - sy0, self.h - dy0)
        if w <= 0 or h <= 0:
            return
        src = other.a[sy0:sy0 + h, sx0:sx0 + w]
        dst = self.a[dy0:dy0 + h, dx0:dx0 + w]
        np.copyto(dst, src, where=src != 0)

    def replace(self, a: str, b: str, mask: np.ndarray | None = None) -> None:
        m = self.a == IDX[a]
        if mask is not None:
            m &= mask
        self.a[m] = IDX[b]

    def remap(self, table: dict[str, str], mask: np.ndarray | None = None) -> None:
        out = self.a.copy()
        for a, b in table.items():
            m = self.a == IDX[a]
            if mask is not None:
                m &= mask
            out[m] = IDX[b]
        self.a = out

    def flipped(self) -> "Canvas":
        out = Canvas(self.w, self.h)
        out.a = self.a[:, ::-1].copy()
        return out

    def crop(self, x: int, y: int, w: int, h: int) -> "Canvas":
        out = Canvas(w, h)
        out.blit(self, -x, -y)
        return out

    # -- outline and clean-up ------------------------------------------
    def outline(self, c: str = INK, diagonal: bool = False) -> None:
        """A 1 px outline of [c] round every opaque pixel, outside the shape."""
        op = self.opaque()
        grow = np.zeros_like(op)
        grow[1:, :] |= op[:-1, :]
        grow[:-1, :] |= op[1:, :]
        grow[:, 1:] |= op[:, :-1]
        grow[:, :-1] |= op[:, 1:]
        if diagonal:
            grow[1:, 1:] |= op[:-1, :-1]
            grow[:-1, :-1] |= op[1:, 1:]
            grow[1:, :-1] |= op[:-1, 1:]
            grow[:-1, 1:] |= op[1:, :-1]
        self.a[grow & ~op] = IDX[c]

    def edge_mask(self) -> np.ndarray:
        """Opaque pixels touching transparency or the canvas edge (4-neighbour)."""
        op = self.opaque()
        pad = np.pad(op, 1, constant_values=False)
        inner = pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:]
        return op & ~inner

    def despeckle(self, protect: tuple[str, ...] = (INK,), passes: int = 2, mask: np.ndarray | None = None) -> int:
        """Pixels with no same-colour 8-neighbour take the most common colour
        of their opaque 4-neighbours (art bible 8.2: no orphan pixels).
        Ink and [protect] codes are kept. Returns pixels changed."""
        changed = 0
        prot = [IDX[c] for c in protect]
        for _ in range(passes):
            a = self.a
            pad = np.pad(a, 1, constant_values=0)
            same = np.zeros(a.shape, dtype=bool)
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if dx == 0 and dy == 0:
                        continue
                    same |= pad[1 + dy:1 + dy + self.h, 1 + dx:1 + dx + self.w] == a
            cand = (a != 0) & ~same & ~np.isin(a, prot)
            if mask is not None:
                cand &= mask
            ys, xs = np.nonzero(cand)
            out = a.copy()
            for y, x in zip(ys, xs):
                votes: dict[int, int] = {}
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    v = int(pad[1 + y + dy, 1 + x + dx])
                    if v != 0 and v not in prot:
                        votes[v] = votes.get(v, 0) + 1
                if votes:
                    out[y, x] = max(votes.items(), key=lambda kv: kv[1])[0]
                    changed += 1
            self.a = out
        return changed

    # -- output ---------------------------------------------------------
    def deorphan(self, overlay: bool = False) -> int:
        """Removes single-pixel colour clusters (no 8-neighbour of the same
        colour; Ink is exempt). On an overlay layer the pixel is cleared, so
        the base shows through; elsewhere it takes its most common non-Ink
        neighbour colour. Returns the number of pixels changed."""
        a = self.a
        h, w = a.shape
        ink = IDX[INK]
        changed = 0
        for _ in range(2):
            pad = np.pad(a.astype(np.int32), 1, constant_values=-1)
            same = np.zeros(a.shape, dtype=bool)
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if dx or dy:
                        same |= pad[1 + dy:1 + dy + h, 1 + dx:1 + dx + w] == a
            ys, xs = np.nonzero((a != 0) & (a != ink) & ~same)
            if len(ys) == 0:
                break
            for y, x in zip(ys, xs):
                if overlay:
                    a[y, x] = 0
                    changed += 1
                    continue
                votes: dict[int, int] = {}
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        if (dx or dy) and 0 <= y + dy < h and 0 <= x + dx < w:
                            v = int(a[y + dy, x + dx])
                            if v not in (0, ink):
                                votes[v] = votes.get(v, 0) + (2 if dx == 0 or dy == 0 else 1)
                if votes:
                    a[y, x] = max(votes, key=lambda k: votes[k])
                    changed += 1
                else:
                    # A speck walled in by Ink is part of the line work.
                    a[y, x] = ink
                    changed += 1
        return changed

    def image(self) -> Image.Image:
        return Image.fromarray(RGBA[self.a], "RGBA")


def strip(frames: list[Canvas]) -> Canvas:
    """Frames side by side (equal cells, no padding: art bible 8.3)."""
    w, h = frames[0].w, frames[0].h
    out = Canvas(w * len(frames), h)
    for k, f in enumerate(frames):
        assert f.w == w and f.h == h
        out.blit(f, k * w, 0)
    return out


def allowed(ramp: str | None) -> set[tuple[int, int, int]]:
    s = {tuple(int(h[k:k + 2], 16) for k in (1, 3, 5)) for h in MASTER.values()}
    if ramp:
        s |= {tuple(int(h[k:k + 2], 16) for k in (1, 3, 5)) for h in RAMPS[ramp]}
    return s


def census(im: Image.Image, ramp: str | None) -> dict:
    """Observations: off-palette and semi-transparent pixel counts, colours,
    ramps used and single-pixel colour clusters (8-connected, Ink excluded)."""
    a = np.array(im.convert("RGBA"))
    alpha = a[:, :, 3]
    semi = int(((alpha > 0) & (alpha < 255)).sum())
    op = alpha == 255
    cols = {tuple(int(v) for v in p) for p in a[op][:, :3]}
    ok = allowed(ramp)
    off = int(sum(1 for p in a[op][:, :3] if tuple(int(v) for v in p) not in ok))
    ramps = set()
    for r, vals in RAMPS.items():
        rs = {tuple(int(h[k:k + 2], 16) for k in (1, 3, 5)) for h in vals}
        if cols & rs:
            ramps.add(r)
    key = a[:, :, 0].astype(np.int32) * 65536 + a[:, :, 1].astype(np.int32) * 256 + a[:, :, 2]
    key[~op] = -1
    h, w = key.shape
    pad = np.pad(key, 1, constant_values=-2)
    same = np.zeros(key.shape, dtype=bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx or dy:
                same |= pad[1 + dy:1 + dy + h, 1 + dx:1 + dx + w] == key
    ink = 0x0E * 65536 + 0x0A * 256 + 0x12
    orphans = int((op & ~same & (key != ink)).sum())
    return {"off": off, "semi": semi, "colours": len(cols), "ramps": sorted(ramps), "orphans": orphans,
            "opaque": int(op.sum())}
