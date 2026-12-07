"""The Merchant's stall (640 x 96, drawn centred in the 610 px view): a
striped awning valance, the act's wall behind oak shelves of bottles, jars,
scrolls and oddments, a hanging lantern, the hooded keeper and the counter.

Layers, back to front: stall (per act), keeper (4 frames), counter, keeper's
hands, scales (5 tilt frames), lantern (6 flame frames, cold in Act 2:
art bible 4.4, the only warm pixels there are the player, loot and Hearths).
"""
from __future__ import annotations

import math
import random

import numpy as np

import walls
from px import Canvas, INK, ACTS

W, H = 640, 96
CX = 320
COUNTER_Y = 78          # top of the counter (the view's size.y - 18)
LANTERN_X = 390
SHELVES = (34, 60)
KIND = {1: "cellar", 2: "cistern", 3: "vault"}


def _lamp_light(act: int):
    def f(x: float, y: float) -> float:
        d = math.hypot(x - LANTERN_X, (y - 30) * 1.3)
        edge = min(x, W - x) / 120.0
        return 1.4 + 0.5 * min(1.0, edge) + 2.6 * max(0.0, 1.0 - d / 90.0) ** 1.4
    return f


def _valance(c: Canvas) -> None:
    """Striped awning edge: Blood and Honey stripes, scalloped, Ink below."""
    v = Canvas(W, 14)
    sw = 16
    for k in range(-1, W // sw + 2):
        x0 = k * sw + 4
        blood = k % 2 == 0
        body, shade, lit = ("f2", "f1", "f2") if blood else ("w5", "w4", "w6")
        v.rect(x0, 0, sw, 1, "w1")
        v.rect(x0, 1, sw, 1, lit)
        v.rect(x0, 2, sw, 6, body)
        v.rect(x0, 7, sw, 1, shade)
        # Scallop tongue under each stripe.
        for yy in range(8, 12):
            half = int(round(math.sqrt(max(0.0, 1.0 - ((yy - 7.5) / 4.3) ** 2)) * (sw / 2 - 1)))
            v.hline(x0 + sw // 2 - half, x0 + sw // 2 + half - 1, yy, shade if yy > 9 else body)
    v.outline(INK)
    c.blit(v, 0, 0)


def _post(c: Canvas, x: int) -> None:
    p = Canvas(W, H)
    p.rect(x, 8, 8, H - 8, "w2")
    p.vline(x, 8, H - 1, "w3")
    p.vline(x + 1, 8, H - 1, "w3")
    p.vline(x + 6, 8, H - 1, "w1")
    for y in (24, 52):
        p.rect(x, y, 8, 2, "n4")
        p.hline(x, x + 7, y, "n5")
    p.outline(INK)
    c.blit(p, 0, 0)


def _shelf(c: Canvas, y: int, x0: int, x1: int) -> None:
    s = Canvas(W, H)
    s.rect(x0, y, x1 - x0, 2, "w4")
    s.rect(x0, y + 2, x1 - x0, 2, "w3")
    s.hline(x0, x1 - 1, y + 4, "w2")
    for bx in range(x0 + 30, x1 - 10, 96):
        for k in range(6):
            s.hline(bx, bx + 5 - k, y + 5 + k, "w2" if k else "w3")
    s.outline(INK)
    c.blit(s, 0, 0)


# Shelf items: character rows; 'k' Ink, 'g' glass mid, 'd' glass dark,
# 'l' glass light, 'h' glint, 'c' cork, 'b' label, 'm' metal, 's' scroll,
# 'S' scroll shade, 'w' wax, 'f' flame.
ITEMS = {
    "tall": ["..kk..", "..cc..", "..kk..", ".kgdk.", "kgggdk", "khggdk", "khggdk", "klgbdk", "kggbdk", "kgggdk", "kgggdk", ".kkkk."],
    "flask": ["..kk...", "..cc...", "..kk...", ".kgdk..", "kgggdk.", "khgggdk", "khgggdk", "kggggdk", "kgggddk", ".kkkkk."],
    "round": ["...kk...", "...cc...", "..kggk..", ".kgggdk.", "khgggddk", "khggggdk", "klgggddk", "kggggddk", ".kgggdk.", "..kkkk.."],
    "jar": [".kkkkk.", "kccccck", "kkkkkkk", "khgggdk", "khgggdk", "kgbbbdk", "kgggddk", ".kkkkk."],
    "potion": ["..k..", ".kck.", ".kgk.", "kggdk", "khgdk", "khbdk", "kggdk", ".kkk."],
    "skull": [".kkkkk.", "kbbbbSk", "kbkbkSk", "kbbbbSk", ".kbSbk.", ".kSkSk.", "..kkk.."],
    "bigjar": ["..kkkkk..", ".kcccccck"[:9], ".kkkkkkk.", "kgggggddk", "khgggggdk", "khgbbbgdk", "kggbbbgdk", "kgggggddk", "kgggggddk", ".kgggddk.", "..kkkkk.."],
    "scroll": [".kkkkkkkk.", "kSssssssSk", "kSssssssSk", "kSSSSSSSSk", ".kkkkkkkk."],
    "candle": ["kfk", "kfk", "kwk", "kwk", "kwk", "kwk", "kSk", ".k."],
    "d20": ["..kkk..", ".kwwwk.", "kwwkwSk", "kwkkkSk", "kwwkwSk", ".kSSSk.", "..kkk.."],
    "sack": ["..kkk...", ".kSmSk..", "kssssSk.", "ksssssSk", "kssssSSk", "kssssSSk", ".kSSSSk.", "..kkkk.."],
    "book": ["kkkkkkkkkk", "kmmmmmmmmk", "kssssssssk", "kkkkkkkkkk", "kddddddddk", "kgggggggSk", "kkkkkkkkkk"],
}
GLASS = {
    "green": {"g": "l2", "d": "l1", "l": "l3"},
    "amber": {"g": "w3", "d": "w2", "l": "w4"},
    "violet": {"g": "a2", "d": "a1", "l": "a3"},
    "blue": {"g": "c3", "d": "c2", "l": "c4"},
    "wine": {"g": "f2", "d": "f1", "l": "w4"},
}


def _act_glass(act: int) -> dict[str, str]:
    r = ACTS[act]["ramp"]
    return {"g": r + "4", "d": r + "3", "l": r + "5"}


def _item(kind: str, glass: dict[str, str]) -> Canvas:
    rows = ITEMS[kind]
    key = {"k": INK, "h": "n8", "c": "w3", "b": "w6", "m": "n5", "s": "w6", "S": "w4", "w": "n7", "f": "f5"}
    key.update(glass)
    if kind == "book":
        key.update({"m": "f2", "d": "c3", "g": "c4"})
    if kind == "sack":
        key.update({"s": "w4", "S": "w3", "m": "w5"})
    if kind == "d20":
        key.update({"w": "n7", "S": "n6"})
    if kind == "skull":
        key.update({"b": "n7", "S": "n6"})
    w = max(len(r) for r in rows)
    it = Canvas(w, len(rows))
    it.stamp(0, 0, rows, key)
    return it


def _stock(c: Canvas, act: int, y_board: int, seed: int) -> None:
    rng = random.Random(seed)
    glasses = list(GLASS.values()) + [_act_glass(act)] * 2
    x = 40 + rng.randint(0, 6)
    kinds = ["tall", "flask", "round", "jar", "potion", "tall", "potion", "scroll", "candle", "d20", "sack", "book",
             "round", "jar", "skull", "bigjar"]
    while x < W - 44:
        if 262 < x < 372:
            x = 372
            continue
        kind = rng.choice(kinds)
        it = _item(kind, rng.choice(glasses))
        c.blit(it, x, y_board - it.h)
        x += it.w + rng.randint(1, 5)
        if rng.random() < 0.16:
            x += rng.randint(10, 22)     # a gap where something was sold


def stall(act: int) -> Canvas:
    c = Canvas(W, H, "n1")
    region = np.ones((H, W), dtype=bool)
    walls.bricks(c, region, KIND[act], _lamp_light(act), bw=18, bh=6, seed=40 + act, jitter=0.3)
    # Hanging herbs and a string of garlic from the valance.
    _valance(c)
    for y in SHELVES:
        _shelf(c, y, 34, W - 34)
    _stock(c, act, SHELVES[0], 7)
    _stock(c, act, SHELVES[1], 8)
    for x in (24, W - 32):
        _post(c, x)
    # Lantern hook and chain from the valance.
    for y in range(12, 18):
        c.px(LANTERN_X, y, "n5" if (y // 2) % 2 else "n4")
    c.despeckle(protect=(INK, "n8", "n7", "f5", "w6"), passes=1)
    return c


def counter() -> Canvas:
    """The oak counter across the front (rows COUNTER_Y-6 to 95), with a
    ledger and a stack of coins on it."""
    c = Canvas(W, H)
    y = COUNTER_Y
    c.rect(0, y, W, 1, "w5")
    c.rect(0, y + 1, W, 3, "w4")
    c.rect(0, y + 4, W, 1, "w2")
    c.rect(0, y + 5, W, H - y - 5, "w3")
    px_ = 6
    k = 0
    while px_ < W:
        wdt = 34 + (k * 7) % 11
        c.vline(px_, y + 5, H - 1, "w1")
        c.vline(px_ + 1, y + 5, H - 1, "w4")
        for ny in (y + 8, H - 4):
            c.px(px_ + 4, ny, "n6")
            c.px(px_ + 5, ny, "n6")
        # Grain runs.
        for gy in (y + 10, y + 13):
            gx = px_ + 6 + (k * 5) % 9
            c.hline(gx, gx + 6 + (k % 3) * 3, gy, "w2")
        px_ += wdt
        k += 1
    c.hline(0, W - 1, H - 1, "w2")
    c.hline(0, W - 1, y - 1, INK)
    # A ledger lying open on the counter (Straw pages, Blood binding).
    led = Canvas(30, 8)
    led.rect(0, 4, 30, 3, "f2")
    led.rect(1, 1, 13, 4, "w6")
    led.rect(16, 1, 13, 4, "w6")
    led.rect(1, 4, 13, 1, "w5")
    led.rect(16, 4, 13, 1, "w5")
    led.vline(14, 1, 5, "w4")
    led.vline(15, 1, 5, "w4")
    for ly in (2, 3):
        led.hline(3, 11, ly, "w4" if ly == 2 else "w6")
        led.hline(18, 26, ly, "w4" if ly == 2 else "w6")
    led.outline(INK)
    c.blit(led, 420, y - 6)
    # Coin stacks.
    for (sx, n) in ((462, 4), (470, 3)):
        st = Canvas(9, n * 2 + 2)
        for j in range(n):
            st.rect(1, 1 + j * 2, 7, 1, "f6" if j == 0 else "f5")
            st.rect(1, 2 + j * 2, 7, 1, "f4")
        st.outline(INK)
        c.blit(st, sx, y - st.h + 2)
    return c


def keeper_frames() -> list[Canvas]:
    """The hooded keeper behind the counter, 72 x 66 (bottom row on the
    counter's top line): idle, breath (one pixel lower), blink and nod
    (head dipped, eyes lowered). Cloak in the Arcane ramp over Umbra,
    lantern rim light in Honey on the right edge, Gold eyes (emissive)."""
    out = []
    for kind in ("idle", "breath", "blink", "nod"):
        c = Canvas(72, 66)
        drop = 1 if kind == "breath" else 0
        dip = 3 if kind == "nod" else 0
        cx = 36
        # Shoulders and cloak.
        body = c.poly_mask([(14, 36 + drop), (58, 36 + drop), (68, 66), (4, 66)])
        body |= c.ellipse_mask(cx, 40 + drop, 24, 8)
        c.mask_fill(body, "a2")
        ys, xs = np.nonzero(body)
        for y, x in zip(ys, xs):
            k = (y - (32 + drop)) / 34.0
            if k > 0.62:
                c.px(x, y, "a1")
            if k > 0.86:
                c.px(x, y, "n3")
        # Shoulder tops lit, fold lines in the darkest cloak tone.
        top = c.ellipse_mask(cx, 41 + drop, 23, 7) & ~c.ellipse_mask(cx, 43 + drop, 23, 7)
        c.mask_fill(top & body, "a3")
        for fx in (20, 27, 45, 52):
            c.line(fx, 48 + drop, fx + (fx - cx) // 8, 64, "a1")
        # Hood with a soft point at the back, dipping when he nods.
        hood = c.ellipse_mask(cx, 25 + dip + drop, 15, 18)
        hood |= c.poly_mask([(cx - 6, 10 + dip + drop), (cx + 9, 3 + dip + drop), (cx + 8, 14 + dip + drop)])
        c.mask_fill(hood, "a2")
        hy, hx = np.nonzero(hood)
        htop = hy.min()
        for y, x in zip(hy, hx):
            k = (y - htop) / 34.0
            if k < 0.22 and abs(x - cx) < 10:
                c.px(x, y, "a3")
            elif k > 0.75:
                c.px(x, y, "a1")
        # Face in deep shadow, eyes glowing.
        face = c.ellipse_mask(cx, 30 + dip + drop, 9, 11)
        c.mask_fill(face, "n1")
        rim = c.ellipse_mask(cx, 30 + dip + drop, 10, 12) & ~face & hood
        c.mask_fill(rim, "a1")
        if kind != "blink":
            ey = 27 + dip + drop + (2 if kind == "nod" else 0)
            for ex in (cx - 5, cx + 3):
                c.px(ex, ey, "f6")
                c.px(ex + 1, ey, "f6")
                c.px(ex, ey + 1, "f5")
                c.px(ex + 1, ey + 1, "f5")
        # A brass clasp at the throat.
        c.rect(cx - 2, 42 + drop, 4, 3, "f5")
        c.hline(cx - 2, cx + 1, 42 + drop, "f6")
        c.hline(cx - 2, cx + 1, 44 + drop, "w4")
        # Lantern rim light down the right edge of hood and shoulder.
        op = c.opaque()
        for y in range(c.h - 20):
            row = np.nonzero(op[y])[0]
            if len(row) > 2 and c.get(int(row[-1]), y) in ("a2", "a3", "a1"):
                c.px(int(row[-1]), y, "w5")
        c.despeckle(protect=("f5", "f6", "f4", "w5"), passes=1)
        c.outline(INK)
        out.append(c)
    return out


def hands() -> Canvas:
    """Gloved hands resting on the counter, 72 x 8."""
    c = Canvas(72, 8)
    for x0 in (14, 48):
        c.rect(x0, 2, 10, 5, "w2")
        c.hline(x0, x0 + 9, 2, "w4")
        c.hline(x0, x0 + 9, 3, "w3")
        for k in range(2):
            c.px(x0 + 1 + k * 4, 2, "w5")
            c.px(x0 + 2 + k * 4, 2, "w5")
        c.hline(x0 - 3, x0, 4, "a1")
        c.hline(x0 - 3, x0, 5, "a1")
        c.hline(x0 + 10, x0 + 12, 4, "a1")
        c.hline(x0 + 10, x0 + 12, 5, "a1")
    c.outline(INK)
    return c


def scales_frames() -> list[Canvas]:
    """A brass balance on the counter, 40 x 28, 5 frames tilted -2 to +2 px."""
    out = []
    for tilt in (-2, -1, 0, 1, 2):
        c = Canvas(40, 28)
        # Base and post.
        c.rect(14, 24, 12, 3, "w4")
        c.hline(14, 25, 24, "f5")
        c.rect(19, 6, 2, 18, "f5")
        c.vline(19, 6, 23, "f6")
        c.rect(18, 3, 4, 4, "f5")
        c.hline(18, 21, 3, "f6")
        # Beam on whole pixels.
        for i in range(30):
            x = 5 + i
            y = 6 + int(round(tilt * (1 - 2 * i / 29.0)))
            c.px(x, y, "f5")
            c.px(x, y + 1, "w4")
        for side, sx in ((0, 5), (1, 34)):
            y = 6 + (tilt if side == 0 else -tilt)
            # Chains and pan.
            c.line(sx, y + 1, sx - 3, y + 11, "n6")
            c.line(sx, y + 1, sx + 3, y + 11, "n6")
            c.rect(sx - 5, y + 11, 11, 2, "f5")
            c.hline(sx - 5, sx + 5, y + 11, "f6")
            c.hline(sx - 4, sx + 4, y + 13, "w4")
        c.outline(INK)
        out.append(c)
    return out


def lantern_frames(act: int) -> list[Canvas]:
    """The hanging lantern, 14 x 20, 6 frames at 100 ms: iron cap and cage,
    glass, a flame inside (warm in Acts 1 and 3, a cold witch-light in Act 2)."""
    flame = ("f4", "f5", "f6") if act != 2 else ("c4", "c5", "c6")
    glass = ("w3", "w4") if act != 2 else ("c2", "c3")
    shapes = [
        ["..a..", ".aba.", ".bcb.", ".bcb.", "..b.."],
        ["..a..", ".aab.", ".bcb.", ".bcb.", "..b.."],
        ["...a.", "..ab.", ".abb.", ".bcb.", "..b.."],
        ["..a..", ".aba.", ".bcb.", "bbcb.", "..b.."],
        [".a...", ".ab..", ".bba.", ".bcb.", "..b.."],
        ["..a..", ".aba.", ".bcb.", ".bcbb", "..b.."],
    ]
    out = []
    for s in shapes:
        c = Canvas(14, 20)
        c.rect(4, 0, 6, 2, "n5")
        c.hline(4, 9, 0, "n6")
        c.rect(2, 2, 10, 2, "n4")
        c.hline(2, 11, 2, "n5")
        c.rect(3, 4, 8, 11, glass[0])
        c.vline(4, 5, 13, glass[1])
        c.vline(5, 5, 13, glass[1])
        for x in (3, 7, 10):
            c.vline(x, 4, 14, "n3")
        c.rect(2, 15, 10, 2, "n4")
        c.hline(2, 11, 15, "n5")
        c.rect(5, 17, 4, 1, "n4")
        c.stamp(5, 8, s, {"a": flame[0], "b": flame[1], "c": flame[2]})
        c.outline(INK)
        out.append(c)
    return out
