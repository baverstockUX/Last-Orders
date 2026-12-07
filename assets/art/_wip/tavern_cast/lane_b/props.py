#!/usr/bin/env python3
"""PIL copies of the tavern props that sit in front of lane B's cast
(src/meta/tavern/tavern_props.gd: _ysolde_table, _ghost_table) and of
PatronView's ghost tint, for composites and evidence only. The game draws
the real ones; these follow that code's rectangles and colours."""
from PIL import Image, ImageDraw

P = {"N1": (0x0E, 0x0A, 0x12), "N5": (0x6A, 0x5E, 0x6E), "N4": (0x46, 0x3B, 0x4F), "N8": (0xF4, 0xED, 0xE1),
     "W1": (0x3A, 0x1F, 0x1A), "W2": (0x5C, 0x33, 0x24), "W3": (0x85, 0x50, 0x2F),
     "V3": (0x63, 0x1C, 0x55), "V4": (0x8E, 0x2C, 0x6E), "V5": (0xC0, 0x4F, 0x8A),
     "H3": (0xA8, 0x4A, 0x18), "H4": (0xE0, 0x7B, 0x23), "H5": (0xFF, 0xB5, 0x4D), "H6": (0xFF, 0xE8, 0xB0)}
GHOST_TINT = (1.5, 1.8, 1.9, 0.55)


def rect(d, x, y, w, h, c):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=c + (255,))


def ysolde_table(img, bx, by):
    d = ImageDraw.Draw(img)
    top = by - 26
    rect(d, bx - 3, top, 6, 26, P["N1"])
    rect(d, bx - 2, top, 4, 26, P["W2"])
    rect(d, bx - 12, by - 2, 24, 2, P["W1"])
    cloth = [(bx - 30, top), (bx + 30, top), (bx + 33, top + 13), (bx + 22, top + 10), (bx + 12, top + 15),
             (bx, top + 11), (bx - 12, top + 15), (bx - 22, top + 10), (bx - 33, top + 13)]
    d.polygon(cloth, fill=P["V3"] + (255,), outline=P["N1"] + (255,))
    rect(d, bx - 30, top, 60, 2, P["V4"])
    for x in (-26, -6, 14):
        rect(d, bx + x, top + 4, 6, 1, P["H4"])
    rect(d, bx - 22, top - 9, 4, 9, P["N8"])
    rect(d, bx - 21, top - 13, 2, 4, P["H5"])
    rect(d, bx + 4, top - 3, 18, 3, P["H3"])
    rect(d, bx + 7, top - 7, 5, 5, P["V5"])
    rect(d, bx + 14, top - 6, 4, 4, P["N8"])
    rect(d, bx + 9, top - 6, 1, 1, P["H6"])


def ghost_table(img, bx, by):
    d = ImageDraw.Draw(img)
    top = by - 22
    rect(d, bx - 22, top - 1, 44, 5, P["N1"])
    rect(d, bx - 21, top, 42, 3, P["W3"])
    rect(d, bx - 18, top + 3, 3, 19, P["W1"])
    rect(d, bx + 15, top + 3, 3, 19, P["W1"])
    for x in (-12, 8):
        rect(d, bx + x - 1, top - 9, 8, 9, P["N1"])
        rect(d, bx + x, top - 8, 6, 8, P["N5"])
        rect(d, bx + x, top - 9, 6, 2, P["N8"])
        rect(d, bx + x + 6, top - 6, 2, 4, P["N4"])


def tint(spr, t=GHOST_TINT):
    """CanvasItem modulate as Godot applies it: colour times modulate
    (clamped on output), alpha times modulate alpha."""
    px = spr.load()
    out = Image.new("RGBA", spr.size)
    o = out.load()
    for y in range(spr.height):
        for x in range(spr.width):
            r, g, b, a = px[x, y]
            if a:
                o[x, y] = (min(255, int(r * t[0])), min(255, int(g * t[1])), min(255, int(b * t[2])),
                           int(a * t[3]))
    return out
