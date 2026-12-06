"""Draws the gamepad prompt glyphs for Last Orders on the 14 x 14 pixel grid.

Hand-placed pixel art in code: master palette only (art bible 4.1), alpha 0 or
255, 1 px Ink outline with a 1 px Ink drop shadow below, a lit top-left inner
edge and a shaded bottom-right one (art bible 7 and 8.2). Output follows the
art bible naming: icon_pad-<position>_<family>_14x14.png, shared shapes use
the variant "any". Positions are the InputMap position names (south is the
bottom face button), so src/input/pad_glyphs.gd finds them by name.

Run from the repo root:
    python3 assets/art/input/_src/make_glyphs.py
Writes the PNGs to assets/art/input/ and a contact sheet to the path given by
--sheet (optional).
"""
import argparse
import math
import os

from PIL import Image

PAL = {
    "N1": "0E0A12", "N2": "1C1622", "N3": "2E2536", "N4": "463B4F", "N5": "6A5E6E",
    "N6": "988C94", "N7": "CBBFB8", "N8": "F4EDE1",
    "W1": "3A1F1A", "W2": "5C3324", "W3": "85502F", "W4": "B07444", "W5": "D9A066", "W6": "F2CF8C",
    "F1": "4A1420", "F2": "7A1F2B", "F3": "B3322F", "F4": "E0602F", "F5": "F7A13B", "F6": "FFE27A",
    "C1": "142033", "C2": "1F3550", "C3": "2F5470", "C4": "4C7F94", "C5": "7FB3B8", "C6": "C2E3DC",
    "L1": "25381F", "L2": "4F6B2E", "L3": "94B04A",
    "A1": "3D2459", "A2": "6B3F8C", "A3": "A574C9",
}
SIZE = 14

# 3 x 5 letters for two-character labels, 5 x 7 for single face letters.
SMALL = {
    "L": ["X..", "X..", "X..", "X..", "XXX"],
    "B": ["XX.", "X.X", "XX.", "X.X", "XX."],
    "R": ["XX.", "X.X", "XX.", "X.X", "X.X"],
    "T": ["XXX", ".X.", ".X.", ".X.", ".X."],
    "Z": ["XXX", "..X", ".X.", "X..", "XXX"],
    "1": [".X.", "XX.", ".X.", ".X.", "XXX"],
    "2": ["XXX", "..X", "XXX", "X..", "XXX"],
}
BIG = {
    "A": [".XXX.", "X...X", "X...X", "XXXXX", "X...X", "X...X", "X...X"],
    "B": ["XXXX.", "X...X", "X...X", "XXXX.", "X...X", "X...X", "XXXX."],
    "X": ["X...X", "X...X", ".X.X.", "..X..", ".X.X.", "X...X", "X...X"],
    "Y": ["X...X", "X...X", ".X.X.", "..X..", "..X..", "..X..", "..X.."],
    "L": ["X....", "X....", "X....", "X....", "X....", "X....", "XXXXX"],
    "R": ["XXXX.", "X...X", "X...X", "XXXX.", "X.X..", "X..X.", "X...X"],
}


def rgba(pid):
    h = PAL[pid]
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


class Canvas:
    def __init__(self):
        self.img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
        self.px = self.img.load()

    def put(self, x, y, pid):
        if 0 <= x < SIZE and 0 <= y < SIZE:
            self.px[x, y] = rgba(pid)

    def get(self, x, y):
        return self.px[x, y][3] > 0

    def stamp(self, rows, x0, y0, pid):
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch == "X":
                    self.put(x0 + i, y0 + j, pid)

    def text_small(self, text, cx, y0, pid):
        w = len(text) * 4 - 1
        x = cx - w // 2
        for ch in text:
            self.stamp(SMALL[ch], x, y0, pid)
            x += 4


def mask_circle(cx, cy, r):
    out = set()
    for y in range(SIZE):
        for x in range(SIZE):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                out.add((x, y))
    return out


def mask_rrect(x0, y0, x1, y1, rad_top, rad_bot):
    """Rounded rectangle, inclusive bounds; corner radii in px (cut steps)."""
    out = set()
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            rad = rad_top if y - y0 < rad_top else (rad_bot if y1 - y < rad_bot else 0)
            if rad:
                dy = (rad - (y - y0)) if y - y0 < rad else (rad - (y1 - y))
                cut = {1: [1], 2: [2, 1], 3: [3, 1, 1]}[rad][rad - dy] if dy > 0 else 0
                if x - x0 < cut or x1 - x < cut:
                    continue
            out.add((x, y))
    return out


def mask_cross(cx, cy, arm_half, reach):
    out = set()
    for y in range(cy - reach, cy + reach + 1):
        for x in range(cx - reach, cx + reach + 1):
            if abs(x - cx) <= arm_half or abs(y - cy) <= arm_half:
                out.add((x, y))
    # Soften the four outer corners of each arm by one pixel.
    for (x, y) in list(out):
        if (abs(x - cx) == arm_half and abs(y - cy) == reach) or (abs(y - cy) == arm_half and abs(x - cx) == reach):
            out.discard((x, y))
    return out


def body(c, mask, fill, light, shade):
    """Ink outline, Ink drop shadow, fill, lit top-left edge, shaded bottom-right."""
    edge = {(x, y) for (x, y) in mask if any((x + dx, y + dy) not in mask for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    for (x, y) in mask:
        c.put(x, y + 1, "N1")
    for (x, y) in mask:
        c.put(x, y, "N1" if (x, y) in edge else fill)
    inner = mask - edge
    inner_edge = {(x, y) for (x, y) in inner if any((x + dx, y + dy) not in inner for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    xs = [p[0] for p in mask]
    ys = [p[1] for p in mask]
    mx = (min(xs) + max(xs)) / 2.0
    my = (min(ys) + max(ys)) / 2.0
    for (x, y) in inner_edge:
        if (x - mx) + (y - my) < -1.0:
            c.put(x, y, light)
        elif (x - mx) + (y - my) > 1.0 and shade:
            c.put(x, y, shade)
    return inner


def face(fill, light, shade):
    c = Canvas()
    body(c, mask_circle(6, 6, 6.4), fill, light, shade)
    return c


def face_letter(fill, light, shade, letter, ink):
    c = face(fill, light, shade)
    c.stamp(BIG[letter], 4, 3, ink)
    return c


def ps_face(symbol, colour):
    c = face("N2", "N4", None)
    if symbol == "cross":
        for i in range(7):
            c.put(3 + i, 3 + i, colour)
            c.put(9 - i, 3 + i, colour)
    elif symbol == "circle":
        for (x, y) in mask_circle(6, 6, 3.6) - mask_circle(6, 6, 2.4):
            c.put(x, y, colour)
    elif symbol == "square":
        for i in range(6):
            for (x, y) in ((4 + i, 4), (4 + i, 9), (4, 4 + i), (9, 4 + i)):
                c.put(x, y, colour)
    elif symbol == "triangle":
        rows = ["...X...", "..X.X..", "..X.X..", ".X...X.", ".X...X.", "XXXXXXX"]
        c.stamp(rows, 3, 3, colour)
    return c


def shoulder(text):
    c = Canvas()
    body(c, mask_rrect(0, 3, 12, 11, 2, 2), "N3", "N5", "N2")
    c.text_small(text, 6, 5, "N8")
    return c


def trigger(text):
    c = Canvas()
    body(c, mask_rrect(1, 1, 11, 12, 3, 1), "N3", "N5", "N2")
    c.text_small(text, 6, 6, "N8")
    return c


def round_icon(kind):
    c = face("N3", "N5", "N2")
    if kind == "view":
        # Two overlapping windows: the back one in Pewter, the front in Candle.
        for i in range(5):
            for (x, y) in ((3 + i, 3), (3, 3 + i), (7, 3 + i), (3 + i, 7)):
                c.put(x, y, "N6")
        for y in range(6, 10):
            for x in range(5, 10):
                c.put(x, y, "N8" if (x in (5, 9) or y in (6, 9)) else "N3")
    elif kind == "menu":
        for y in (4, 6, 8):
            for x in range(4, 9):
                c.put(x, y, "N8")
    elif kind == "minus":
        for x in range(4, 9):
            c.put(x, 6, "N8")
    elif kind == "plus":
        for i in range(4, 9):
            c.put(i, 6, "N8")
            c.put(6, i, "N8")
    elif kind == "home":
        c.stamp(["..X..", ".XXX.", "XXXXX", ".X.X.", ".XXX."], 4, 4, "N8")
    elif kind == "guide":
        for (x, y) in mask_circle(6, 6, 3.4) - mask_circle(6, 6, 2.2):
            c.put(x, y, "N8")
    return c


def pill(kind):
    c = Canvas()
    body(c, mask_rrect(3, 0, 9, 12, 2, 2), "N3", "N5", "N2")
    if kind == "create":
        for x in (4, 6, 8):
            for y in range(3, 10):
                if not (x != 6 and y < 5):
                    c.put(x, y, "N8")
    else:  # options
        for y in (4, 6, 8):
            for x in range(5, 8):
                c.put(x, y, "N8")
    return c


def dpad(lit):
    c = Canvas()
    m = mask_cross(6, 6, 2, 6)
    inner = body(c, m, "N3", "N5", "N2")
    # The pressed arm lights up in Candle inside its outline; the plain d-pad
    # shows four small arrows.
    arms = {
        "up": [(x, y) for (x, y) in inner if y <= 4 and 5 <= x <= 7],
        "down": [(x, y) for (x, y) in inner if y >= 8 and 5 <= x <= 7],
        "left": [(x, y) for (x, y) in inner if x <= 4 and 5 <= y <= 7],
        "right": [(x, y) for (x, y) in inner if x >= 8 and 5 <= y <= 7],
    }
    arrows = {"up": [(6, 2), (5, 3), (6, 3), (7, 3)], "down": [(6, 10), (5, 9), (6, 9), (7, 9)],
              "left": [(2, 6), (3, 5), (3, 6), (3, 7)], "right": [(10, 6), (9, 5), (9, 6), (9, 7)]}
    for name, cells in arms.items():
        if lit == name:
            for (x, y) in cells:
                c.put(x, y, "N8")
        elif lit == "all":
            for (x, y) in arrows[name]:
                c.put(x, y, "N7")
    return c


def stick(letter, click):
    c = Canvas()
    body(c, mask_circle(6, 6, 6.4), "N4", "N6", "N3")
    ring = mask_circle(6, 6, 4.5) - mask_circle(6, 6, 3.5)
    for (x, y) in ring:
        c.put(x, y, "N3" if not click else "N2")
    c.stamp(SMALL[letter], 5, 4, "N8")
    if click:
        c.put(6, 10, "N8")
    return c


def build():
    g = {}
    # Xbox: 360-style coloured caps, readable on oak and on parchment.
    g["south_xbox"] = face_letter("L2", "L3", "L1", "A", "N8")
    g["east_xbox"] = face_letter("F3", "F4", "F2", "B", "N8")
    g["west_xbox"] = face_letter("C3", "C4", "C2", "X", "N8")
    g["north_xbox"] = face_letter("F5", "F6", "W4", "Y", "N1")
    g["left-shoulder_xbox"] = shoulder("LB")
    g["right-shoulder_xbox"] = shoulder("RB")
    g["left-trigger_xbox"] = trigger("LT")
    g["right-trigger_xbox"] = trigger("RT")
    g["back_xbox"] = round_icon("view")
    g["start_xbox"] = round_icon("menu")
    g["guide_xbox"] = round_icon("guide")
    # PlayStation: dark caps with the four coloured symbols.
    g["south_playstation"] = ps_face("cross", "C5")
    g["east_playstation"] = ps_face("circle", "F4")
    g["west_playstation"] = ps_face("square", "A3")
    g["north_playstation"] = ps_face("triangle", "L3")
    g["left-shoulder_playstation"] = shoulder("L1")
    g["right-shoulder_playstation"] = shoulder("R1")
    g["left-trigger_playstation"] = trigger("L2")
    g["right-trigger_playstation"] = trigger("R2")
    g["back_playstation"] = pill("create")
    g["start_playstation"] = pill("options")
    g["guide_playstation"] = round_icon("guide")
    # Nintendo: dark caps, Candle letters, by position (south is B).
    g["south_nintendo"] = face_letter("N3", "N5", "N2", "B", "N8")
    g["east_nintendo"] = face_letter("N3", "N5", "N2", "A", "N8")
    g["west_nintendo"] = face_letter("N3", "N5", "N2", "Y", "N8")
    g["north_nintendo"] = face_letter("N3", "N5", "N2", "X", "N8")
    g["left-shoulder_nintendo"] = shoulder("L")
    g["right-shoulder_nintendo"] = shoulder("R")
    g["left-trigger_nintendo"] = trigger("ZL")
    g["right-trigger_nintendo"] = trigger("ZR")
    g["back_nintendo"] = round_icon("minus")
    g["start_nintendo"] = round_icon("plus")
    g["guide_nintendo"] = round_icon("home")
    # Shared by every family.
    g["dpad-up_any"] = dpad("up")
    g["dpad-down_any"] = dpad("down")
    g["dpad-left_any"] = dpad("left")
    g["dpad-right_any"] = dpad("right")
    g["dpad_any"] = dpad("all")
    g["stick-left_any"] = stick("L", False)
    g["stick-right_any"] = stick("R", False)
    g["left-stick_any"] = stick("L", True)
    g["right-stick_any"] = stick("R", True)
    return g


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="assets/art/input")
    ap.add_argument("--sheet", default="")
    args = ap.parse_args()
    glyphs = build()
    os.makedirs(args.out, exist_ok=True)
    for name, c in glyphs.items():
        c.img.save(os.path.join(args.out, "icon_pad-%s_%dx%d.png" % (name, SIZE, SIZE)))
    if args.sheet:
        cols = 11
        rows = math.ceil(len(glyphs) / cols)
        for bg in ("N2", "W6"):
            sheet = Image.new("RGBA", (cols * 18 + 2, rows * 18 + 2), rgba(bg))
            for i, c in enumerate(glyphs.values()):
                sheet.alpha_composite(c.img, (2 + (i % cols) * 18, 2 + (i // cols) * 18))
            big = sheet.resize((sheet.width * 6, sheet.height * 6), Image.NEAREST)
            base, ext = os.path.splitext(args.sheet)
            big.save("%s_%s%s" % (base, bg.lower(), ext))
    print("wrote %d glyphs" % len(glyphs))


if __name__ == "__main__":
    main()
