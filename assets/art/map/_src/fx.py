"""Animated flames and the small marks of the cutaway (lanterns, chalk, cursor).

Flames are emissive (art bible 4.6 rule 6): Flame edge, Gold body, a Spark
core, no Ink outline; Ember red only at the foot of the boss braziers
(hostile), Hearthlight H3 at the foot of the Hearth fire (safe). Frames come
from smooth periodic profiles, so every loop closes without a jump.
"""
from __future__ import annotations

import math

from pix import Canvas


def _tongue(c: Canvas, cx: float, foot: int, height: float, half: float, lean: float, col: str) -> None:
    """One tongue of flame: a teardrop from [foot] up [height] px, [half] px
    half-wide at its belly, its tip leaning [lean] px."""
    for y in range(c.h):
        k = (foot - y) / max(height, 1.0)  # 0 at the foot, 1 at the tip
        if k < 0.0 or k > 1.0:
            continue
        # Round belly low down, tapering to a point.
        w = half * (math.sin(math.pi * min(1.0, 0.35 + k * 0.65)) if k > 0.0 else 0.9)
        w = max(w, 0.35)
        x0 = cx + lean * k * k - w
        x1 = cx + lean * k * k + w
        for x in range(c.w):
            if x0 - 0.5 <= x <= x1 + 0.5:
                c.px(x, y, col)


def _layers(c: Canvas, core_cx: float, core_top: int, foot_rows: int, base_col: str | None) -> Canvas:
    """Shades a flame silhouette (all "F"): Flame outer edge, Gold body, a
    Spark core low and off centre (not following the outline: no pillow
    shading), and [base_col] at the outer foot corners."""
    out = c.copy()
    for y in range(c.h):
        row = [x for x in range(c.w) if c.get(x, y) == "F"]
        if len(row) >= 3:
            for x in row[1:-1]:
                out.px(x, y, "G")
    for y in range(c.h):
        if y < core_top:
            continue
        row = [x for x in range(c.w) if out.get(x, y) == "G"]
        for x in row:
            if abs(x - core_cx) <= 1.0 + (y - core_top) * 0.35 and x != row[0] and x != row[-1]:
                out.px(x, y, "Y")
    if base_col:
        for y in range(c.h - foot_rows, c.h):
            row = [x for x in range(c.w) if out.get(x, y) != "."]
            if row:
                out.px(row[0], y, base_col)
                out.px(row[-1], y, base_col)
    return out


def campfire_frames(foot_col: str = "3") -> list[Canvas]:
    """The Hearth fire, 12 x 16, 8 frames at 100 ms (art bible 6): a main
    tongue and two side licks that rise and fall in turn, a Spark core low
    and to one side, Hearthlight H3 (not Ember red: this is the safe
    chamber) at the foot, and a 1 x 2 spark breaking free in three frames.
    The cycle is a smooth loop: frame 7 sits between frames 6 and 0.
    [foot_col] "3" is H3 when rendered with the Hearthlight ramp (act 0);
    pass "F" where the frame is pasted into an act's art."""
    out = []
    n = 8
    for f in range(n):
        t = f / n * math.tau
        c = Canvas(12, 16)
        foot = 15
        main_h = 12.5 + 1.5 * math.sin(t * 2.0)
        _tongue(c, 5.5 + 0.4 * math.sin(t), foot, main_h, 3.1, 1.6 * math.sin(t), "F")
        # Side licks, leaning out: the left one high when the right is low.
        _tongue(c, 2.4, foot, 7.0 + 2.5 * math.sin(t + 0.6), 1.3, -1.8, "F")
        _tongue(c, 8.6, foot, 7.0 + 2.5 * math.sin(t + 0.6 + math.pi), 1.3, 1.8, "F")
        g = _layers(c, 4.6 + 0.5 * math.sin(t), 10, 2, foot_col)
        # A spark breaking free (1 x 2, so it is never a stray pixel).
        spark = {1: (8, 1), 4: (3, 0), 6: (7, 2)}
        if f in spark:
            sx, sy = spark[f]
            if g.get(sx, sy + 2) == "." and g.get(sx, sy + 3) == ".":
                g.px(sx, sy, "G")
                g.px(sx, sy + 1, "F")
        out.append(g)
    return out


def brazier_frames() -> list[Canvas]:
    """The boss braziers, 8 x 12, 6 frames at 100 ms: one tongue that sways
    and flickers with an even volume (every frame within a few pixels of
    the others, so it flickers rather than pops). Ember red rim at the foot:
    the lair is hostile (art bible 4.3)."""
    out = []
    n = 6
    for f in range(n):
        t = f / n * math.tau
        c = Canvas(8, 12)
        h = 11.2 + 0.5 * math.sin(t * 2.0 + 0.5)
        half = 2.75 - 0.1 * math.sin(t * 2.0 + 0.5)
        _tongue(c, 3.5, 11, h, half, 1.6 * math.sin(t + math.pi / 6.0), "F")
        out.append(_layers(c, 3.5 + 0.4 * math.sin(t + math.pi / 6.0), 7, 2, "R"))
    return out


def flame_frames(w: int, h: int, frames: int, lean_px: float, base_half: float) -> list[Canvas]:
    """Kept for callers of the old generic strip: the campfire or the brazier
    by size."""
    return campfire_frames() if w >= 12 else brazier_frames()


#: The gauge candle, 3 x 4: a teardrop (Gold tip, Flame sides, Spark core,
#: Flame base) whose tip sways a pixel; six distinct frames.
CANDLE_FRAMES = [
    [".G.", "FYF", "FYF", ".F."],
    ["G..", "FYF", "FYF", ".F."],
    [".G.", "GYF", "FYF", ".F."],
    ["...", ".G.", "FYF", ".F."],
    ["..G", "FYF", "FYF", ".F."],
    [".G.", "FYG", "FYF", ".F."],
]


def candle_frames() -> list[Canvas]:
    out = []
    for rows in CANDLE_FRAMES:
        c = Canvas(3, 4)
        c.stamp(0, 0, rows)
        out.append(c)
    return out


# Marks: each entry is (name, rows). Every mark sits at the top-left of a 12 x 12 cell.
LANTERN_LIT = [
    "..kkk..",
    ".kpppk.",
    "kaaaaak",
    "kaGYGak",
    "kaYsYak",
    "kaGYGak",
    "kaaaaak",
    ".kdddk.",
    "..kkk..",
]
LANTERN_DARK = [
    "..kkk..",
    ".kpppk.",
    "kaaaaak",
    "kaxuxak",
    "kauduak",
    "kaxuxak",
    "kaaaaak",
    ".kdddk.",
    "..kkk..",
]
CANDLE_STUB = [
    ".....",
    ".kkk.",
    ".kbk.",
    ".kbk.",
    "kkpkk",
    "kaaak",
    "kkkkk",
]
CHALK_TALLY = [
    "b.b.b.b..",
    "b.b.b.b..",
    "b.bbb.b..",
    "bbb.bbb..",
    "b.b.b.bbb",
    "bbb.bbb..",
    "b.b.b.b..",
    "b.b.b.b..",
]
CHALK_QUESTION = [
    "..pbbbp.",
    ".pb...bp",
    ".b....pb",
    "......bp",
    ".....bb.",
    "....bb..",
    "...pb...",
    "...b....",
    "........",
    "...bp...",
    "...pb...",
]
ARROW = [
    "kkkkkkkkk",
    "kYGGGGGtk",
    ".kGGGGtk.",
    "..kGGtk..",
    "...kGk...",
    "....k....",
]
CORNER = [
    "kkkkk",
    "kYGGk",
    "kGkkk",
    "kGk..",
    "kkk..",
]

#: Tobin's quill on a Tale-pinned chamber's wall (9 x 10): Straw and Bone
#: vane, Oak shaft, Ink nib and outline.
QUILL = [
    ".....kkk.",
    "....ksssk",
    "...ksbbsk",
    "..ksbbosk",
    "..ksbosk.",
    ".ksbosk..",
    ".kbosk...",
    ".kook....",
    "kokk.....",
    "kk.......",
]

MARKS = [
    ("lantern_lit", LANTERN_LIT),
    ("lantern_dark", LANTERN_DARK),
    ("candle_stub", CANDLE_STUB),
    ("chalk_tally", CHALK_TALLY),
    ("chalk_question", CHALK_QUESTION),
    ("arrow", ARROW),
    ("corner", CORNER),
    ("quill", QUILL),
]
MARK_CELL = 12
