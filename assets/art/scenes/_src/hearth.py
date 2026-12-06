"""The Hearth: a campfire in a quiet corner of the cellar (640 x 170, drawn
centred in the 610 px view). Neutral in every act and lit by its own warm
light (art bible 4.4: Hearth nodes keep the Hearthlight ramp in every act).

Outputs: the alcove (wall, soot plume, floor, stone ring, logs, bedroll,
woodpile, horseshoe), its "swell" layer (pixels one step brighter when the
fire flares up), the front stones (drawn over the flames' foot), the flame
loop (8 frames at 100 ms, art bible 6) and the kettle on its tripod.
"""
from __future__ import annotations

import math
import random

import numpy as np

import walls
from px import Canvas, INK

W, H = 640, 170
CX = 320
FLOOR = 130
FIRE_Y = 140            # the foot of the flames (logs' top), _fire_base() + 9 in the view
RING_RX, RING_RY = 46, 7

STONE = ["n3", "n4", "n5", "n6"]


def light(swell: float):
    def f(x: float, y: float) -> float:
        d = math.hypot(x - CX, (y - (FIRE_Y - 22)) * 1.25)
        lv = 1.0 + 4.9 * max(0.0, 1.0 - d / (300 + 30 * swell)) ** 1.4 + 0.9 * swell * max(0.0, 1.0 - d / 220)
        # Soot plume above the fire: the bricks there are blackened.
        if y < FIRE_Y - 40:
            half = 18 + (FIRE_Y - 40 - y) * 0.35
            if abs(x - CX) < half:
                lv -= 2.6 * (1.0 - abs(x - CX) / half) * min(1.0, (FIRE_Y - 40 - y) / 20.0)
        return lv
    return f


def _floor(c: Canvas, swell: float) -> None:
    tones = ["n1", "H1", "w1", "H2", "w2", "w3", "H3"]
    lip = ["w3", "H2"]
    def fl(x: float, y: float) -> float:
        d = math.hypot((x - CX) / 2.6, (y - FIRE_Y) * 1.0)
        return 3.2 * max(0.0, 1.0 - d / (120 + 12 * swell)) - 0.7
    c.hline(0, W - 1, FLOOR, lip[0])
    c.hline(0, W - 1, FLOOR + 1, lip[1])
    rng = random.Random(4)
    y = FLOOR + 2
    course = 0
    heights = [6, 9, 12, 16, 20]
    while y < H:
        hgt = heights[min(course, 4)]
        x = -rng.randint(0, 30)
        while x < W:
            ln = rng.randint(40, 64) + course * 8
            for xx in range(max(0, x), min(W, x + ln)):
                for yy in range(y, min(H, y + hgt)):
                    lv = 2.2 - course * 0.35 + fl(xx + 0.5, yy + 0.5)
                    t = int(max(1, min(len(tones) - 1, round(lv))))
                    c.px(xx, yy, tones[t])
                c.px(xx, y, tones[min(len(tones) - 1, max(1, int(round(2.2 - course * 0.35 + fl(xx, y)))) + 1)])
            c.vline(min(W - 1, x + ln - 1), y, min(H - 1, y + hgt - 1), "n1" if course > 1 else "H1")
            x += ln
        c.hline(0, W - 1, min(H - 1, y + hgt - 1), "H1")
        y += hgt
        course += 1


def _stone(rng: random.Random, w: int, h: int, fire_side: int) -> Canvas:
    """A lumpy fire stone, top-lit, its fire-facing shoulder warm."""
    s = Canvas(w + 2, h + 2)
    m = s.ellipse_mask(w / 2 + 1, h / 2 + 1, w / 2, h / 2 + 0.6)
    s.mask_fill(m, STONE[1])
    ys, xs = np.nonzero(m)
    top = ys.min()
    for y, x in zip(ys, xs):
        k = (y - top) / max(1, h - 1)
        if k < 0.3:
            s.px(x, y, STONE[2])
        if k > 0.75:
            s.px(x, y, STONE[0])
    # Top highlight run and the warm shoulder.
    row = [x for x in range(s.w) if m[top + 1, x]] if top + 1 < s.h else []
    if len(row) > 3:
        for x in row[1:-1]:
            s.px(x, top, STONE[3] if abs(x - s.w / 2) < w / 4 else STONE[2])
        side = row[-2:] if fire_side > 0 else row[:2]
        for x in side:
            s.px(x, top + 1, "H4")
            s.px(x, top, "H5")
    s.outline(INK)
    return s


def _ring(back: bool) -> list[tuple[int, int, Canvas]]:
    rng = random.Random(9)
    out = []
    n = 14
    for k in range(n):
        a = math.tau * k / n + 0.11
        sx = CX + math.cos(a) * RING_RX
        sy = FIRE_Y + 3 + math.sin(a) * RING_RY
        is_back = math.sin(a) < 0
        w = rng.randint(9, 13) if not is_back else rng.randint(7, 10)
        h = rng.randint(6, 8) if not is_back else rng.randint(5, 6)
        st = _stone(rng, w, h, 1 if sx < CX else -1)
        if is_back == back:
            out.append((int(round(sx - st.w / 2)), int(round(sy - st.h + 2)), st))
    out.sort(key=lambda t: t[1])
    return out


def _log(c: Canvas, x0: int, y0: int, x1: int, y1: int, thick: int, charred: bool, cap: str = "both") -> None:
    """A log from (x0, y0) to (x1, y1): bark top-lit (W3 top, W2 body, W1
    under), cut ends in rings, charred and glowing where the fire bites."""
    lg = Canvas(c.w, c.h)
    ln = max(1, int(math.hypot(x1 - x0, y1 - y0)))
    for k in range(ln + 1):
        x = x0 + (x1 - x0) * k / ln
        y = y0 + (y1 - y0) * k / ln
        for j in range(thick):
            yy = int(round(y - thick / 2 + j))
            xx = int(round(x))
            col = "w2"
            if j == 0:
                col = "w4"
            elif j == 1:
                col = "w3"
            elif j >= thick - 2:
                col = "w1"
            mid = abs(x - CX) < 18
            if charred and mid:
                col = {"w4": "H3", "w3": "n3", "w2": "n2", "w1": "n1"}[col]
                if j == thick // 2 and (int(x) % 5) in (1, 2):
                    col = "H4"
            lg.px(xx, yy, col)
    for (ex, ey) in ([(x0, y0)] if cap in ("both", "start") else []) + ([(x1, y1)] if cap in ("both", "end") else []):
        r = thick / 2
        lg.ellipse(ex + 0.5, ey + 0.5, r * 0.75, r, "w4")
        lg.ellipse(ex + 0.5, ey + 0.5, r * 0.45, r * 0.6, "w5")
        lg.px(int(ex), int(ey), "w3")
        lg.px(int(ex), int(ey) + 1, "w3")
    lg.outline(INK)
    c.blit(lg, 0, 0)


def _bedroll(c: Canvas, x: int, y: int) -> None:
    """A wool blanket spread on the floor (its top face seen from a little
    above, lit warm by the fire), its rolled end with the layers showing, a
    Bone pillow sack and two leather straps round the roll."""
    b = Canvas(c.w, c.h)
    ln = 84
    # Top face of the spread blanket: firelit top row, Blood body, a fold.
    b.rect(x, y - 11, ln, 1, "H3")
    b.rect(x, y - 10, ln, 7, "f2")
    b.rect(x + 3, y - 6, ln - 8, 1, "f1")
    # Front edge (in shade) and the fringe.
    b.rect(x, y - 3, ln, 3, "f1")
    for fx in range(x + 1, x + ln - 1, 3):
        b.px(fx, y, "w4")
        b.px(fx, y + 1, "w4")
    # Stripes across (Straw lit, Honey body, Tan in the shade).
    for sx in (x + 52, x + 60):
        b.rect(sx, y - 11, 3, 1, "w6")
        b.rect(sx, y - 10, 3, 7, "w5")
        b.rect(sx, y - 3, 3, 3, "w4")
    # The roll lying across the near end.
    rx0 = x - 4
    b.rect(rx0, y - 19, 26, 20, "f2")
    b.rect(rx0, y - 19, 26, 2, "H3")
    b.rect(rx0, y - 17, 26, 3, "H2")
    b.rect(rx0, y - 4, 26, 5, "f1")
    for sx in (rx0 + 8, rx0 + 18):
        b.rect(sx, y - 19, 3, 20, "w2")
        b.rect(sx, y - 19, 3, 2, "w4")
        b.rect(sx, y - 10, 3, 3, "w3")
        b.px(sx + 1, y - 9, "f5")
    e = Canvas(22, 22)
    e.ellipse(10.5, 10.5, 9.8, 10.2, "f2")
    e.ellipse(10.5, 10.8, 7.4, 7.8, "f1")
    e.ellipse(10.5, 10.8, 5.8, 6.1, "w5")
    e.ellipse(10.5, 11.0, 4.2, 4.5, "f2")
    e.ellipse(10.5, 11.2, 2.4, 2.6, "f1")
    for xx in range(e.w):
        for yy in range(0, 4):
            if e.get(xx, yy) == "f2":
                e.px(xx, yy, "H3" if yy < 2 else "H2")
    b.blit(e, rx0 - 11, y - 20)
    # Pillow sack at the far end, lit from above.
    p = Canvas(30, 14)
    p.ellipse(15, 8, 14.5, 6.0, "n6")
    p.ellipse(15, 7, 12.5, 4.6, "n7")
    p.rect(7, 3, 14, 2, "n8")
    p.rect(8, 11, 16, 2, "n5")
    b.blit(p, x + ln - 30, y - 22)
    b.outline(INK)
    c.blit(b, 0, 0)


def _woodpile(c: Canvas, x: int, y: int) -> None:
    """Split logs stacked end-on: a pyramid of rings, Ink round each."""
    rng = random.Random(3)
    rows = [(0, 5), (1, 4), (2, 3)]
    pile = Canvas(c.w, c.h)
    for r, count in rows:
        for k in range(count):
            cx = x + k * 13 + r * 6 + rng.randint(0, 1)
            cy = y - 6 - r * 11
            e = Canvas(15, 13)
            e.ellipse(7, 6.5, 6.4, 5.9, "w2")
            e.ellipse(7, 6.0, 5.0, 4.6, "w4")
            e.ellipse(7, 6.2, 3.2, 2.9, "w5")
            e.ellipse(7, 6.4, 1.6, 1.4, "w3")
            # Split face: a straight edge on one side.
            if (k + r) % 2 == 0:
                for yy in range(e.h):
                    e.px(1, yy, ".")
                    e.px(2, yy, "w3" if e.get(2, yy) != "." else ".")
            for xx in range(2, 12):
                if e.get(xx, 1) == "w2":
                    e.px(xx, 1, "w3")
            e.outline(INK)
            pile.blit(e, cx - 7, cy - 6)
    c.blit(pile, 0, 0)


def _horseshoe(c: Canvas, x: int, y: int) -> None:
    """A horseshoe hung open end up on a nail: 3 px iron, top-lit, Ink outline."""
    w, h = 17, 16
    hs = Canvas(w, h)
    cx, cy = 8.0, 7.5
    for yy in range(1, h - 1):
        for xx in range(1, w - 1):
            dx = xx - cx
            if yy <= cy:
                on = 3.5 <= abs(dx) <= 6.5
            else:
                d = math.hypot(dx, (yy - cy) * 1.05)
                on = 3.5 <= d <= 6.6
            if not on:
                continue
            # Top light: the heels' tops and the left-facing faces catch it.
            if yy <= 2:
                col = "n7"
            elif dx < -5.5 or (yy > cy and dx < -3.5 and yy - cy < 3):
                col = "n6"
            elif dx > 5.5 or yy - cy > 5.2:
                col = "n4"
            else:
                col = "n5"
            hs.px(xx, yy, col)
    # Nail holes, 2 px each, down both arms.
    for (nx, ny) in ((3, 5), (3, 6), (13, 5), (13, 6), (5, 11), (6, 11), (10, 11), (11, 11)):
        if hs.get(nx, ny) != ".":
            hs.px(nx, ny, "n3")
    # The fire's warm glint on the arm that faces it.
    hs.px(14, 8, "H4")
    hs.px(14, 9, "H4")
    hs.outline(INK)
    c.blit(hs, x, y)


def scene(swell: float = 0.0) -> Canvas:
    c = Canvas(W, H, "n1")
    region = np.ones((H, W), dtype=bool)
    region[FLOOR:, :] = False
    walls.bricks(c, region, "hearth", light(swell), bw=20, bh=7, seed=21, jitter=0.3)
    _floor(c, swell)
    _horseshoe(c, 172, 74)
    _bedroll(c, 150, FLOOR + 24)
    _woodpile(c, 470, FLOOR + 12)
    for (x, y, st) in _ring(True):
        c.blit(st, x, y)
    # Logs: two crossing, charred in the middle, and one in front.
    _log(c, CX - 30, FIRE_Y + 1, CX + 22, FIRE_Y - 9, 7, True)
    _log(c, CX + 30, FIRE_Y + 1, CX - 20, FIRE_Y - 8, 7, True)
    # Embers in the bed between the logs.
    for x in range(CX - 14, CX + 15):
        c.px(x, FIRE_Y - 1, "H4" if (x // 3) % 2 else "H5")
        c.px(x, FIRE_Y, "H3")
    c.despeckle(protect=(INK, "H5", "H4", "n7", "n8", "w6"), passes=2)
    return c


def front() -> Canvas:
    """Stones and the front log, drawn over the foot of the flames."""
    c = Canvas(W, H)
    _log(c, CX - 26, FIRE_Y + 5, CX + 26, FIRE_Y + 4, 6, False)
    for (x, y, st) in _ring(False):
        c.blit(st, x, y)
    return c


def swell_layer() -> Canvas:
    base = scene(0.0)
    hot = scene(1.0)
    out = Canvas(W, H)
    d = base.a != hot.a
    out.a[d] = hot.a[d]
    return out


def _tongue_mask(w: int, h: int, cx: float, foot: int, height: float, half: float, lean: float) -> np.ndarray:
    m = np.zeros((h, w), dtype=bool)
    for y in range(h):
        k = (foot - y) / max(height, 1.0)
        if k < 0.0 or k > 1.0:
            continue
        wd = half * math.sin(math.pi * min(1.0, 0.3 + k * 0.7)) ** 0.9
        wd = max(wd, 0.45)
        x0 = cx + lean * k * k - wd
        x1 = cx + lean * k * k + wd
        for x in range(w):
            if x0 - 0.5 <= x <= x1 + 0.5:
                m[y, x] = True
    return m


def _erode(m: np.ndarray) -> np.ndarray:
    p = np.pad(m, 1, constant_values=False)
    return m & p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:]


FLAME_W, FLAME_H = 48, 60


def flame_frames(n: int = 8, tall: float = 1.0) -> list[Canvas]:
    """The campfire, 48 x 60, [n] frames (8 at 100 ms): five tongues that
    rise and fall in turn, each with its own Flame edge over a Gold body, so
    the fire shows its licks; a Spark core low in the main tongue (not
    following the outline: no pillow shading); Hearthlight H3 at the foot
    corners; no outline (emissive, art bible 4.6 rule 6). [tall] scales the
    heights (the roar when the fire flares)."""
    out = []
    foot = FLAME_H - 3
    cx = FLAME_W / 2 - 0.5
    for f in range(n):
        t = f / n * math.tau
        c = Canvas(FLAME_W, FLAME_H)
        tongues = [
            (cx - 15, tall * (15 + 5 * math.sin(t * 2 + 2.0)), 3.4, -3.0),
            (cx + 15, tall * (16 + 5 * math.sin(t * 2 + 2.0 + math.pi)), 3.4, 3.0),
            (cx - 8, tall * (28 + 6 * math.sin(t + 1.0)), 5.6, -3.5 + 1.5 * math.sin(t)),
            (cx + 8, tall * (29 + 6 * math.sin(t + 1.0 + math.pi)), 5.6, 3.5 - 1.5 * math.sin(t + 0.4)),
            (cx + 0.8 * math.sin(t), tall * (42 + 4 * math.sin(t * 2.0)), 8.2, 3.0 * math.sin(t)),
        ]
        main = None
        union = np.zeros((FLAME_H, FLAME_W), dtype=bool)
        rows = np.arange(FLAME_H)[:, None]
        for (tx, th, hw, ln) in tongues:
            m = _tongue_mask(FLAME_W, FLAME_H, tx, foot, th, hw, ln)
            c.mask_fill(m, "f5")
            # A tongue's own edge shows only in its upper part, where it
            # parts from the others; lower down the licks merge.
            c.mask_fill(m & ~_erode(m) & (rows < foot - 0.45 * th), "f4")
            union |= m
            main = m
        c.mask_fill(union & ~_erode(union), "f4")
        # Spark core: low in the main tongue, offset, its own rounded shape.
        core_cx = cx - 1.0 + 1.2 * math.sin(t + 0.5)
        core = _tongue_mask(FLAME_W, FLAME_H, core_cx, foot, tall * (20 + 3 * math.sin(t * 2)), 4.0, 1.5 * math.sin(t))
        c.mask_fill(core & _erode(_erode(main)), "f6")
        # Hearthlight at the foot corners (warm home, not hostile red).
        for y in range(foot - 2, foot + 1):
            row = [x for x in range(c.w) if c.get(x, y) != "."]
            if row:
                for x in (row[0], row[0] + 1, row[-1], row[-1] - 1):
                    c.px(x, y, "H3")
        # A flame fragment breaking free (2 x 3) every other frame.
        frag = {1: (27, 8), 3: (17, 12), 5: (29, 5), 7: (20, 10)}
        if f in frag:
            sx, sy = frag[f]
            clear = all(c.get(sx + dx, sy + dy) == "." for dx in (-1, 0, 1, 2) for dy in (-1, 0, 1, 2, 3, 4))
            if clear:
                c.px(sx, sy, "f4")
                c.px(sx, sy + 1, "f5")
                c.px(sx + 1, sy + 1, "f4")
                c.px(sx, sy + 2, "f4")
        c.despeckle(protect=(), passes=1)
        out.append(c)
    return out


def kettle() -> Canvas:
    """The iron kettle hanging from a tripod (shown when Brew is on offer):
    48 x 62, feet on the bottom row."""
    c = Canvas(48, 62)
    apex = (24, 2)
    legs = [(4, 61), (44, 61), (30, 61)]
    for (lx, ly) in legs:
        c.line(apex[0], apex[1], lx, ly, "n4")
        c.line(apex[0] + 1, apex[1], lx + 1, ly, "n5" if lx < 24 else "n3")
    c.rect(22, 0, 5, 4, "n5")
    c.hline(22, 26, 0, "n6")
    # Chain.
    for y in range(4, 26):
        c.px(24, y, "n6" if (y // 2) % 2 else "n5")
        c.px(25, y, "n4" if y % 3 else "n5")
    # Kettle body: black iron, rim lit warm by the fire, a spout.
    k = Canvas(30, 24)
    k.ellipse(15, 14, 12.5, 9.5, "n2")
    k.ellipse(14, 12, 10, 7, "n3")
    k.ellipse(12, 10, 6, 4, "n4")
    k.rect(9, 7, 6, 2, "n5")
    k.rect(7, 3, 16, 3, "n3")
    k.hline(7, 22, 3, "n5")
    k.hline(8, 21, 2, "n4")
    # Warm side towards the fire (left) and the spout.
    for y in range(8, 20):
        row = [x for x in range(k.w) if k.get(x, y) != "."]
        if row:
            k.px(row[0], y, "H3")
            k.px(row[0] + 1, y, "H2")
    k.rect(25, 9, 4, 3, "n3")
    k.hline(25, 29, 9, "n4")
    # Bail handle.
    for x in range(8, 23):
        yy = 2 - int(round(2.5 * math.sin(math.pi * (x - 8) / 14.0)))
        k.px(x, max(0, yy - 1), "n5")
    k.outline(INK)
    c.outline(INK)
    c.blit(k, 9, 24)
    return c
