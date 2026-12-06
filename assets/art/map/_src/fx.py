"""Animated flames and the small marks of the cutaway (lanterns, chalk, cursor).

Flames are emissive (art bible 4.6 rule 6): Ember red edge, Flame body, Gold
and Spark core, no Ink outline. Frames are built from a deterministic profile
so the loop is smooth and every frame keeps the same volume.
"""
from __future__ import annotations

import math

from pix import Canvas


def flame_frames(w: int, h: int, frames: int, lean_px: float, base_half: float) -> list[Canvas]:
    """A looping flame strip of [frames] frames, [w] x [h] px each."""
    out = []
    cx = (w - 1) / 2.0
    for f in range(frames):
        t = f / frames * math.tau
        top = h - 1 - round(1.5 + 1.5 * math.sin(t * 2.0))  # height breathes
        c = Canvas(w, h)
        for y in range(h):
            k = (h - 1 - y) / max(top, 1)  # 0 at the foot, 1 at the tip
            if k > 1.0:
                continue
            half = base_half * (1.0 - k ** 1.6) + 0.35
            lean = lean_px * math.sin(t + k * 2.4) * k
            x0 = cx + lean - half
            x1 = cx + lean + half
            for x in range(w):
                if x0 - 0.5 <= x <= x1 + 0.5:
                    c.px(x, y, "F")
        # Inner layers: Gold, then a Spark core near the foot.
        g = c.copy()
        for y in range(h):
            row = [x for x in range(w) if c.get(x, y) == "F"]
            if len(row) >= 3:
                for x in row[1:-1]:
                    g.px(x, y, "G")
            if len(row) >= 5 and y >= h - 1 - int(top * 0.55):
                for x in row[2:-2]:
                    g.px(x, y, "Y")
        # Ember red rim on the outer foot.
        for y in range(h - 3, h):
            row = [x for x in range(w) if g.get(x, y) != "."]
            if row:
                g.px(row[0], y, "R")
                g.px(row[-1], y, "R")
        out.append(g)
    return out


CANDLE_FRAMES = [
    [".F.", "FGF", "FYF", ".G."],
    [".F.", "FGF", "FYF", ".G."],
    ["F..", "FG.", "FYF", ".G."],
    [".F.", ".GF", "FYF", ".G."],
    ["...", ".F.", "FGF", ".Y."],
    [".F.", "FGF", "FYF", ".G."],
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

MARKS = [
    ("lantern_lit", LANTERN_LIT),
    ("lantern_dark", LANTERN_DARK),
    ("candle_stub", CANDLE_STUB),
    ("chalk_tally", CHALK_TALLY),
    ("chalk_question", CHALK_QUESTION),
    ("arrow", ARROW),
    ("corner", CORNER),
]
MARK_CELL = 12
