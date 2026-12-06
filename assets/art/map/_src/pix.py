"""Tiny pixel-art toolkit for the run map art (hand placement on the game grid).

Everything is drawn with one-character colour codes so sprites can be written
as rows of characters (art bible 4.1 ids in the comments) and recoloured per
act by swapping the role codes (stone S T U V W, accent ramp 1 to 6).

Library only; gen_map_art.py builds the PNGs.
"""
from __future__ import annotations

from PIL import Image

# Master palette (art bible 4.1).
MASTER = {
    "k": "#0E0A12",  # N1 Ink
    "x": "#1C1622",  # N2 Soot
    "u": "#2E2536",  # N3 Umbra
    "d": "#463B4F",  # N4 Dusk
    "a": "#6A5E6E",  # N5 Ash
    "p": "#988C94",  # N6 Pewter
    "b": "#CBBFB8",  # N7 Bone
    "w": "#F4EDE1",  # N8 Candle
    "c": "#3A1F1A",  # W1 Char
    "n": "#5C3324",  # W2 Dark oak
    "o": "#85502F",  # W3 Oak
    "t": "#B07444",  # W4 Tan
    "h": "#D9A066",  # W5 Honey
    "s": "#F2CF8C",  # W6 Straw
    "v": "#4A1420",  # F1 Wine
    "r": "#7A1F2B",  # F2 Blood
    "R": "#B3322F",  # F3 Ember red
    "F": "#E0602F",  # F4 Flame
    "G": "#F7A13B",  # F5 Gold
    "Y": "#FFE27A",  # F6 Spark
    "i": "#142033",  # C1 Deep
    "j": "#1F3550",  # C2 Slate
    "l": "#2F5470",  # C3 Steel
    "e": "#4C7F94",  # C4 Damp
    "f": "#7FB3B8",  # C5 Frost
    "g": "#C2E3DC",  # C6 Ice
    "m": "#25381F",  # L1 Moss dark
    "M": "#4F6B2E",  # L2 Moss
    "L": "#94B04A",  # L3 Lichen
    "q": "#3D2459",  # A1 Arcane deep
    "Q": "#6B3F8C",  # A2 Arcane
    "A": "#A574C9",  # A3 Arcane light
}

# Accent ramps (art bible 4.2).
RAMPS = {
    "H": ["#2A140F", "#5E2A12", "#A84A18", "#E07B23", "#FFB54D", "#FFE8B0"],
    "M": ["#1B1A10", "#36341C", "#5C5A2A", "#8A8638", "#B8B254", "#DCD98E"],
    "T": ["#08181C", "#0F3036", "#175058", "#23787A", "#4FA9A0", "#A6E0CC"],
    "V": ["#1A0B1E", "#3A1238", "#631C55", "#8E2C6E", "#C04F8A", "#F08CB4"],
}

# Per act: the accent ramp and the stone ramp (role codes S T U V W, dark to light).
ACTS = {
    # Act 0: no act, the Hearthlight ramp (the Hearth fire strip).
    0: {"ramp": "H", "stone": ["x", "u", "d", "a", "p"]},
    1: {"ramp": "M", "stone": ["x", "u", "d", "a", "p"]},
    2: {"ramp": "T", "stone": ["i", "j", "l", "e", "f"]},
    3: {"ramp": "V", "stone": ["x", "u", "d", "a", "p"]},
}

STONE_CODES = "STUVW"
ACCENT_CODES = "123456"


def hexrgb(h: str) -> tuple[int, int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def act_colours(act: int) -> dict[str, tuple[int, int, int, int]]:
    """Code to RGBA for an act: the master palette plus the act's roles."""
    out = {k: hexrgb(v) for k, v in MASTER.items()}
    cfg = ACTS[act]
    for code, master in zip(STONE_CODES, cfg["stone"]):
        out[code] = out[master]
    for i, code in enumerate(ACCENT_CODES):
        out[code] = hexrgb(RAMPS[cfg["ramp"]][i])
    return out


def allowed_colours(ramp: str | None) -> set[tuple[int, int, int, int]]:
    s = {hexrgb(v) for v in MASTER.values()}
    if ramp:
        s |= {hexrgb(v) for v in RAMPS[ramp]}
    return s


class Canvas:
    """A grid of colour codes ('.' is transparent)."""

    def __init__(self, w: int, h: int):
        self.w = w
        self.h = h
        self.g = [["."] * w for _ in range(h)]

    def get(self, x: int, y: int) -> str:
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.g[y][x]
        return "."

    def px(self, x: int, y: int, c: str) -> None:
        if 0 <= x < self.w and 0 <= y < self.h and c != " ":
            self.g[y][x] = c

    def rect(self, x: int, y: int, w: int, h: int, c: str) -> None:
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.px(xx, yy, c)

    def hline(self, x0: int, x1: int, y: int, c: str) -> None:
        for xx in range(min(x0, x1), max(x0, x1) + 1):
            self.px(xx, y, c)

    def vline(self, x: int, y0: int, y1: int, c: str) -> None:
        for yy in range(min(y0, y1), max(y0, y1) + 1):
            self.px(x, yy, c)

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

    def disc(self, cx: float, cy: float, r: float, c: str) -> None:
        for yy in range(int(cy - r - 1), int(cy + r + 2)):
            for xx in range(int(cx - r - 1), int(cx + r + 2)):
                if (xx - cx) ** 2 + (yy - cy) ** 2 <= r * r:
                    self.px(xx, yy, c)

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, c: str) -> None:
        for yy in range(int(cy - ry - 1), int(cy + ry + 2)):
            for xx in range(int(cx - rx - 1), int(cx + rx + 2)):
                if ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2 <= 1.0:
                    self.px(xx, yy, c)

    def stamp(self, x: int, y: int, rows: list[str], swap: dict[str, str] | None = None) -> None:
        """Pastes character rows at (x, y); '.' and ' ' are skipped."""
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch in ". ":
                    continue
                if swap and ch in swap:
                    ch = swap[ch]
                self.px(x + i, y + j, ch)

    def blit(self, other: "Canvas", x: int, y: int) -> None:
        for j in range(other.h):
            for i in range(other.w):
                ch = other.g[j][i]
                if ch != ".":
                    self.px(x + i, y + j, ch)

    def outline(self, c: str = "k", diagonal: bool = False) -> None:
        """Adds a 1 px outline of [c] around every opaque pixel."""
        add = []
        for y in range(self.h):
            for x in range(self.w):
                if self.g[y][x] != ".":
                    continue
                nb = [(1, 0), (-1, 0), (0, 1), (0, -1)]
                if diagonal:
                    nb += [(1, 1), (-1, 1), (1, -1), (-1, -1)]
                for dx, dy in nb:
                    v = self.get(x + dx, y + dy)
                    if v != "." and v != c:
                        add.append((x, y))
                        break
        for x, y in add:
            self.g[y][x] = c

    def replace(self, a: str, b: str) -> None:
        for row in self.g:
            for i, ch in enumerate(row):
                if ch == a:
                    row[i] = b

    def mapped(self, table: dict[str, str]) -> "Canvas":
        out = Canvas(self.w, self.h)
        for y in range(self.h):
            for x in range(self.w):
                ch = self.g[y][x]
                out.g[y][x] = table.get(ch, ch)
        return out

    def flipped(self) -> "Canvas":
        out = Canvas(self.w, self.h)
        for y in range(self.h):
            out.g[y] = list(reversed(self.g[y]))
        return out

    def copy(self) -> "Canvas":
        out = Canvas(self.w, self.h)
        out.g = [list(r) for r in self.g]
        return out

    def image(self, act: int) -> Image.Image:
        cols = act_colours(act)
        im = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        pxl = im.load()
        for y in range(self.h):
            for x in range(self.w):
                ch = self.g[y][x]
                if ch == ".":
                    continue
                if ch not in cols:
                    raise KeyError("unknown colour code %r at %d,%d" % (ch, x, y))
                pxl[x, y] = cols[ch]
        return im


def ghost_table(act: int) -> dict[str, str]:
    """Maps every code to the neutral ramp by lightness (unreachable
    chambers), topping out at Ash N5: the look the state is named for. Ink
    stays Ink; nothing reaches Pewter, so a ghost never reads as silver."""
    cols = act_colours(act)
    out = {}
    for code, rgba in cols.items():
        if code == "k":
            out[code] = "k"
            continue
        r, g, b, _ = rgba
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        if lum < 42:
            out[code] = "x"
        elif lum < 70:
            out[code] = "u"
        elif lum < 165:
            out[code] = "d"
        else:
            out[code] = "a"
    return out


def orphan_report(im: Image.Image) -> int:
    """Number of stray pixels: opaque pixels whose 8 neighbours are all transparent."""
    w, h = im.size
    p = im.load()
    n = 0
    for y in range(h):
        for x in range(w):
            if p[x, y][3] == 0:
                continue
            alone = True
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    if dx == 0 and dy == 0:
                        continue
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < w and 0 <= yy < h and p[xx, yy][3] != 0:
                        alone = False
            if alone:
                n += 1
    return n
