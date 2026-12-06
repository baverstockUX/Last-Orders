"""The act sign (carved, lantern-lit oak, like the Hollow Flagon's hanging sign)
and the side card's chamber vignettes (a lit niche showing the chamber).
"""
from __future__ import annotations

import math
import random

import fx
import props
from pix import Canvas


# --- The act sign ------------------------------------------------------------

def _chain(c: Canvas, x: int, y0: int, y1: int) -> None:
    for y in range(y0, y1):
        if (y - y0) % 3 == 0:
            c.px(x, y, "k")
        else:
            c.px(x - 1, y, "k")
            c.px(x, y, "p" if (y - y0) % 3 == 1 else "a")
            c.px(x + 1, y, "k")


def sign(act: int, w: int, h: int, board_w: int, board_h: int) -> Canvas:
    """A hanging oak sign [board_w] x [board_h] on two chains, centred in w x h."""
    c = Canvas(w, h)
    bx = (w - board_w) // 2
    by = h - board_h - 8
    # Iron hanging bar with hooks, and the chains.
    c.rect(bx - 12, 0, board_w + 24, 2, "a")
    c.hline(bx - 12, bx + board_w + 11, 0, "p")
    for x in (bx + 22, bx + board_w - 23):
        _chain(c, x, 2, by)
    # Board with chamfered corners.
    cut = 3
    for y in range(board_h):
        inset = max(0, cut - y, cut - (board_h - 1 - y))
        c.hline(bx + inset, bx + board_w - 1 - inset, by + y, "o")
    # Grain: broken dark streaks.
    rng = random.Random(7 + act)
    for y in range(by + 4, by + board_h - 4, 3):
        x = bx + 4 + rng.randint(0, 6)
        while x < bx + board_w - 8:
            ln = rng.randint(6, 18)
            c.hline(x, min(x + ln, bx + board_w - 6), y, "n")
            x += ln + rng.randint(5, 14)
    # Top light and under shadow (key light from above).
    for y in (by, by + 1):
        for x in range(bx, bx + board_w):
            if c.get(x, y) == "o":
                c.px(x, y, "h" if y == by else "t")
    for y in (by + board_h - 2, by + board_h - 1):
        for x in range(bx, bx + board_w):
            if c.get(x, y) in ("o", "n"):
                c.px(x, y, "n" if y == by + board_h - 2 else "c")
    # Carved border: a groove with a lit lower lip.
    gx0, gy0, gx1, gy1 = bx + 4, by + 4, bx + board_w - 5, by + board_h - 5
    c.hline(gx0 + 1, gx1 - 1, gy0, "c")
    c.hline(gx0 + 1, gx1 - 1, gy1, "c")
    c.vline(gx0, gy0 + 1, gy1 - 1, "c")
    c.vline(gx1, gy0 + 1, gy1 - 1, "c")
    c.hline(gx0 + 1, gx1 - 1, gy0 + 1, "t")
    c.vline(gx0 + 1, gy0 + 2, gy1 - 1, "t")
    # Gilded inner line.
    c.hline(gx0 + 3, gx1 - 3, gy0 + 3, "G")
    c.hline(gx0 + 3, gx1 - 3, gy1 - 2, "G")
    # A recessed dark panel between the roundels for the carved lettering.
    px0, py0, px1, py1 = sign_text_box(bx, by, board_w, board_h)
    c.rect(px0, py0, px1 - px0 + 1, py1 - py0 + 1, "n")
    c.hline(px0, px1, py0, "c")
    c.vline(px0, py0, py1, "c")
    c.hline(px0 + 1, px1, py0 + 1, "c")
    c.hline(px0, px1, py1, "t")
    c.vline(px1, py0 + 1, py1, "t")
    for gx in (px0 - 2, px1 + 2):
        c.vline(gx, py0, py1, "G")
    # Brass studs at the corners (Gold with a Spark pixel, art bible 7).
    for sx, sy in ((bx + 2, by + 2), (bx + board_w - 5, by + 2), (bx + 2, by + board_h - 5), (bx + board_w - 5, by + board_h - 5)):
        c.rect(sx, sy, 3, 3, "G")
        c.px(sx, sy, "Y")
        c.px(sx + 2, sy + 2, "t")
    # Carved roundels at both ends holding the act's emblem.
    emblem = props.EMBLEMS.get(act, props.EMBLEMS[1])
    for rx in (bx + 16, bx + board_w - 17):
        ry = by + board_h // 2
        c.disc(rx - 0.5, ry - 0.5, 9.5, "c")
        c.disc(rx - 0.5, ry - 0.5, 8.5, "3")
        for y in range(ry - 9, ry):
            for x in range(rx - 9, rx + 9):
                if c.get(x, y) == "3" and c.get(x, y - 1) == "c":
                    c.px(x, y, "4")
        c.stamp(rx - 6, ry - 6, emblem)
    # Ribbon tails below each end in the act colours.
    for rx in (bx + 10, bx + board_w - 15):
        for y in range(by + board_h, by + board_h + 7):
            c.hline(rx, rx + 4, y, "3")
            c.px(rx, y, "4")
            c.px(rx + 4, y, "2")
        c.px(rx + 2, by + board_h + 6, ".")
        c.px(rx + 1, by + board_h + 6, ".")
        c.px(rx + 3, by + board_h + 6, ".")
        c.px(rx + 2, by + board_h + 5, ".")
    # Lanterns on the bar ends light the sign.
    for lx in (bx - 11, bx + board_w + 4):
        c.vline(lx + 3, 2, 4, "a")
        c.stamp(lx, 5, fx.LANTERN_LIT)
    c.outline()
    return c


def sign_text_box(bx: int, by: int, board_w: int, board_h: int) -> tuple[int, int, int, int]:
    """Corners (x0, y0, x1, y1) of the recessed lettering panel."""
    return (bx + 28, by + 6, bx + board_w - 29, by + board_h - 7)


# --- Card vignettes ----------------------------------------------------------------

VIG_W, VIG_H = 148, 76
FLOOR_Y = VIG_H - 8  # first floor row


def _arch_inside(x: int, y: int) -> bool:
    x0, x1 = 5, VIG_W - 6
    top = 4
    head = 18
    if not (x0 <= x <= x1) or y < top or y >= FLOOR_Y + 4:
        return False
    if y >= top + head:
        return True
    cx = (x0 + x1) / 2.0
    rx = (x1 - x0) / 2.0
    dy = (top + head - y) / head
    return ((x - cx) / rx) ** 2 + dy * dy <= 1.0


def _vignette_room(seed: int, light: tuple[int, int], warm: bool) -> Canvas:
    c = Canvas(VIG_W, VIG_H)
    rng = random.Random(seed)
    lx, ly = light
    # Rock around the cutaway.
    c.rect(0, 0, VIG_W, VIG_H, "T")
    for _ in range(160):
        x, y = rng.randrange(VIG_W), rng.randrange(VIG_H)
        c.px(x, y, "S")
        c.px(x + 1, y, "S")
    for _ in range(60):
        x, y = rng.randrange(VIG_W), rng.randrange(VIG_H)
        c.hline(x, x + 2, y, "U")
        c.hline(x, x + 2, y + 1, "S")
    # Back wall: brick courses lit in hard bands around the light.
    for y in range(VIG_H):
        for x in range(VIG_W):
            if not _arch_inside(x, y):
                continue
            course = (y - 4) // 5
            off = 5 if course % 2 else 0
            mortar = (y - 4) % 5 == 4 or (x + off) % 11 == 0
            d = math.hypot((x - lx) * 0.8, (y - ly) * 1.15)
            band = 0 if d < 30 else (1 if d < 50 else 2)
            if mortar:
                c.px(x, y, ("T", "S", "S")[band])
            else:
                top_row = (y - 4) % 5 == 0
                body = ("U", "T", "S")[band]
                if top_row and band < 2:
                    body = ("V", "U")[band]
                c.px(x, y, body)
    # Ceiling shadow under the arch.
    for x in range(VIG_W):
        for y in range(VIG_H):
            if _arch_inside(x, y) and not _arch_inside(x, y - 1):
                c.px(x, y, "S")
                c.px(x, y + 1, "S")
                break
    # Floor: flagstones, lit near the light.
    for y in range(FLOOR_Y, FLOOR_Y + 4):
        for x in range(5, VIG_W - 5):
            d = abs(x - lx)
            c.px(x, y, "U" if d < 40 else "T")
    for x in range(5, VIG_W - 5):
        c.px(x, FLOOR_Y, "V" if abs(x - lx) < 40 else "U")
    for x in range(9, VIG_W - 6, 13):
        c.vline(x, FLOOR_Y + 1, FLOOR_Y + 3, "S")
    # Outside walls of the cavity: Ink cut line.
    for y in range(VIG_H):
        for x in range(VIG_W):
            if not _arch_inside(x, y) and (_arch_inside(x + 1, y) or _arch_inside(x - 1, y) or _arch_inside(x, y + 1)):
                if y < FLOOR_Y + 4:
                    c.px(x, y, "k")
    c.rect(0, FLOOR_Y + 4, VIG_W, VIG_H - FLOOR_Y - 4, "S")
    c.hline(0, VIG_W - 1, FLOOR_Y + 4, "k")
    return c


def _frame(c: Canvas) -> None:
    """Carved oak frame, 3 px: Ink, oak lit on top, Ink."""
    w, h = c.w, c.h
    for i, col in enumerate(("k", "o", "k")):
        c.hline(i, w - 1 - i, i, col)
        c.hline(i, w - 1 - i, h - 1 - i, col)
        c.vline(i, i, h - 1 - i, col)
        c.vline(w - 1 - i, i, h - 1 - i, col)
    c.hline(1, w - 2, 1, "t")
    c.hline(2, w - 3, h - 2, "n")
    c.vline(w - 2, 2, h - 2, "n")
    for sx, sy in ((1, 1), (w - 3, 1), (1, h - 3), (w - 3, h - 3)):
        c.rect(sx, sy, 2, 2, "G")
        c.px(sx, sy, "Y")


def _eyes(c: Canvas, pts: list[tuple[int, int]]) -> None:
    for x, y in pts:
        c.px(x, y, "R")
        c.px(x + 3, y, "R")


def vignette(kind: str, act: int) -> Canvas:
    seed = sum(ord(ch) for ch in kind) * 31 + act
    cx = VIG_W // 2
    if kind == "unknown":
        c = _vignette_room(seed, (cx, 200), False)
        # Darkness: lower everything one more step.
        dark = c.mapped({"V": "T", "U": "S", "T": "S"})
        dark.stamp(cx - 4, 24, fx.CHALK_QUESTION)
        # Cobwebs in the corners.
        for i in range(8):
            dark.px(6 + i, 22 - i, "a")
            dark.px(VIG_W - 7 - i, 22 - i, "a")
        _frame(dark)
        return dark
    c = _vignette_room(seed, (cx, FLOOR_Y - 18), kind == "hearth")
    if kind in ("boss", "final"):
        p = props.boss("lit", act) if kind == "boss" else props.final("lit")
        crop_top = max(0, p.h - (FLOOR_Y + 1 - 3))
        sub = Canvas(p.w, p.h - crop_top)
        for y in range(sub.h):
            sub.g[y] = list(p.g[y + crop_top])
        c.blit(sub, cx - p.w // 2, FLOOR_Y - sub.h + 1)
    else:
        p = props.PROPS[kind]("lit")
        px0 = cx - p.w // 2
        c.blit(p, px0, FLOOR_Y - p.h + 1)
        if kind == "hearth":
            f = fx.flame_frames(12, 16, 8, 1.6, 4.6)[0]
            fx0 = px0 + props.HEARTH_FIRE[0] - 6
            fy0 = FLOOR_Y - p.h + 1 + props.HEARTH_FIRE[1] - 16
            c.blit(f, fx0, fy0)
    # Dressing per chamber kind.
    if kind == "fight":
        _eyes(c, [(14, 40), (124, 46), (130, 30)])
        for x in (30, 114):
            c.stamp(x, 26, [".kk.", "kppk", ".kak", "..k."])
    elif kind == "elite":
        for x in (24, 122):
            for y in range(5, 30):
                c.px(x, y, "p" if y % 3 else "k")
                c.px(x + 1, y, "a" if y % 3 == 1 else ".")
        _eyes(c, [(12, 44), (130, 44)])
    elif kind == "event":
        rng = random.Random(seed)
        for _ in range(14):
            x, y = rng.randrange(20, VIG_W - 20), rng.randrange(14, FLOOR_Y - 6)
            if abs(x - cx) > 16:
                c.px(x, y, "A" if rng.random() < 0.6 else "Q")
        for i in range(-30, 31, 4):
            c.px(cx + i, FLOOR_Y + 1, "b")
    elif kind == "merchant":
        for x in (10, 120):
            c.stamp(x, FLOOR_Y - 13, [
                "kkkkkkkkkkkkkkkkk"[:16],
                "kttttttttttttttk",
                "konnnnnnonnnnnok",
                "kononnononnnnonk",
                "konnnonnnnnonnok",
                "kononnnnnonnnonk",
                "konnnnnnonnnnnok",
                "konnnonnnnnonnok",
                "kononnnnnonnnonk",
                "konnnnnnonnnnnok",
                "konnnonnnnnonnok",
                "knnnnnnnnnnnnnnk",
                "kkkkkkkkkkkkkkkk",
                "................",
            ])
        for x in (34, 108):
            c.vline(x + 3, 5, 12, "a")
            c.stamp(x, 13, fx.LANTERN_LIT)
    elif kind == "hearth":
        for i in range(4):
            c.stamp(12 + i * 7, FLOOR_Y - 5, ["kkkkkk", "konnok", "knttnk", "kkkkkk"][:4])
        c.stamp(16, FLOOR_Y - 9, ["kkkkkk", "konnok", "knttnk", "kkkkkk"])
    elif kind == "treasure":
        for x, y in ((26, FLOOR_Y - 2), (30, FLOOR_Y - 2), (112, FLOOR_Y - 2), (118, FLOOR_Y - 2)):
            c.stamp(x, y, props.COIN)
    _frame(c)
    return c


VIGNETTE_KINDS = ["fight", "elite", "event", "merchant", "hearth", "treasure", "boss", "final", "unknown"]
