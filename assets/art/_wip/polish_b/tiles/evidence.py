#!/usr/bin/env python3
"""Evidence sheets for the Act 2 and Act 3 tilesets (lane 6A).

Per act, into production/qa/evidence/polish-b/p6-art/tiles/:
  <act>_sheet_4x.png     every atlas cell at 4x on the act's background
  <act>_mockup_1x.png    a real room grid (data/rooms.json) laid with the
                         blob set over the act's far and mid layers
  <act>_mockup_4x.png    a 4x crop of the same
  <act>_compare_1x_2x.png  the bare backdrop beside the in-game capture
                         (after/), whole room at 1x over a corner at 2x
The mock-up uses the game's own variant hash (RoomPalette.hash3) and blob
reduction, without the runtime tint, lit edge or lights.
Run from the repo root after build_tiles.py.
"""
import json
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
OUT = os.path.join(ROOT, "production", "qa", "evidence", "polish-b", "p6-art", "tiles")
S = 16
ROOMS = {"act2": "a2_fight_cistern_steps", "act3": "a3_fight_chip_towers"}
M64 = (1 << 64) - 1


def hash3(a, b, c):
    """RoomPalette.hash3 with GDScript's wrapping 64-bit integers."""
    def wrap(v):
        v &= M64
        return v - (1 << 64) if v >> 63 else v
    h = wrap(wrap(a * 73856093) ^ wrap(b * 19349663) ^ wrap(c * 83492791))
    h = wrap((h ^ (h >> 13)) * 1274126177)
    return abs(wrap(h ^ (h >> 16)))


def variant_at(marks, x, y, h):
    """BlobTerrain.variant_at: the rationed marks of blob47.json."""
    if not marks:
        return h % 8
    rare = marks["variants"]
    plain = [i for i in range(8) if i not in rare]
    win = x // marks["window"]
    slot = hash3(win, y, 17) % marks["span"]
    on_row = (y + hash3(win, 0, 29)) % marks.get("row_step", 1) == 0
    if on_row and x % marks["window"] == slot:
        return rare[h % len(rare)]
    return plain[h % len(plain)]


def backdrop(act):
    far = Image.open(os.path.join(ROOT, "assets/art/backgrounds", act, "far.png")).convert("RGBA")
    mid = Image.open(os.path.join(ROOT, "assets/art/backgrounds", act, "mid.png")).convert("RGBA")
    far.alpha_composite(mid)
    return far


def sheet(act):
    """The whole atlas at 4x on the act's backdrop; an atlas taller than 160
    px (Act 3 carries four phase sets) is laid out in columns of ten rows,
    the last column padded."""
    atlas = Image.open(os.path.join(ROOT, "assets/art/tiles", act, "tiles.png")).convert("RGBA")
    band = 10 * S
    n = -(-atlas.height // band)
    back = backdrop(act)
    out = Image.new("RGBA", (n * (atlas.width + 8) + 8, band + 16))
    for x in range(0, out.width, back.width):
        out.paste(back.crop((0, 100, back.width, 100 + out.height)), (x, 0))
    for i in range(n):
        part = atlas.crop((0, i * band, atlas.width, min((i + 1) * band, atlas.height)))
        out.alpha_composite(part, (8 + i * (atlas.width + 8), 8))
    out.resize((out.width * 4, out.height * 4), Image.NEAREST).save(os.path.join(OUT, "%s_sheet_4x.png" % act))


def compare(act, room):
    """Side by side for the critic: the in-game capture (after/<room>.png,
    1280 x 720, which is 2x) beside the bare backdrop, at 1x and at 2x."""
    shot = os.path.join(OUT, "after", room + ".png")
    if not os.path.exists(shot):
        return
    game2 = Image.open(shot).convert("RGBA")
    game1 = game2.resize((640, 360), Image.NEAREST)
    back1 = backdrop(act)
    out = Image.new("RGBA", (1280 + 8, 360 + 8 + 400), (14, 10, 18, 255))
    out.paste(back1, (0, 0))
    out.paste(game1, (648, 0))
    out.paste(back1.crop((0, 160, 320, 360)).resize((640, 400), Image.NEAREST), (0, 368))
    out.paste(game2.crop((0, 320, 640, 720)), (648, 368))
    out.save(os.path.join(OUT, "%s_compare_1x_2x.png" % act))


def mockup(act):
    atlas = Image.open(os.path.join(ROOT, "assets/art/tiles", act, "tiles.png")).convert("RGBA")
    blob = json.load(open(os.path.join(ROOT, "assets/art/tiles", act, "blob47.json")))
    table, marks, odd = blob["mask_to_cell"], blob.get("marks"), blob.get("phases")
    rooms = json.load(open(os.path.join(ROOT, "data/rooms.json")))["rooms"]
    grid = [r for r in rooms if r["id"] == ROOMS[act]][0]["grid"]
    h, w = len(grid), len(grid[0])

    def solid(x, y):
        if x < 0 or y < 0 or x >= w or y >= h:
            return True
        return grid[y][x] == "#"

    def cell(c):
        return atlas.crop((c[0] * S, c[1] * S, c[0] * S + S, c[1] * S + S))

    img = Image.new("RGBA", (w * S, h * S))
    bg = backdrop(act)
    for x in range(0, img.width, bg.width):
        img.paste(bg, (x, img.height - bg.height))
    for y in range(h):
        for x in range(w):
            ch = grid[y][x]
            if ch == "#":
                n, e, s, we = solid(x, y - 1), solid(x + 1, y), solid(x, y + 1), solid(x - 1, y)
                m = n * 1 | e * 4 | s * 16 | we * 64
                m |= 2 * (n and e and solid(x + 1, y - 1)) | 8 * (s and e and solid(x + 1, y + 1))
                m |= 32 * (s and we and solid(x - 1, y + 1)) | 128 * (n and we and solid(x - 1, y - 1))
                v = variant_at(marks, x, y, hash3(x, y, 1))
                c = (v, 1) if m == 255 else ((v, 0) if m == 255 - 1 - 2 - 128 else table[str(m)])
                if odd:  # BlobTerrain.lookup_at: the set of this panel quarter
                    top_row, fill_row, shift = odd["sets"][(y % odd["rows"]) * odd["cols"] + x % odd["cols"]]
                    c = (v, fill_row) if m == 255 else ((v, top_row) if m == 255 - 1 - 2 - 128 else (c[0], c[1] + shift))
                img.alpha_composite(cell(c), (x * S, y * S))
            elif ch == "=":
                c = (1, 2)
                if grid[y][x - 1] != "=" and not solid(x - 1, y):
                    c = (0, 2)
                elif grid[y][x + 1] != "=" and not solid(x + 1, y):
                    c = (2, 2)
                img.alpha_composite(cell(c), (x * S, y * S))
            elif ch in "^LbkBc":
                c = {"^": (3, 2), "L": (5, 2), "b": (4, 2), "k": (7, 2), "B": (7, 2), "c": (6, 2)}[ch]
                img.alpha_composite(cell(c), (x * S, y * S))
    img.save(os.path.join(OUT, "%s_mockup_1x.png" % act))
    crop = img.crop((0, img.height - 200, 320, img.height))
    crop.resize((1280, 800), Image.NEAREST).save(os.path.join(OUT, "%s_mockup_4x.png" % act))
    crop = img.crop((img.width // 2 - 160, 60, img.width // 2 + 160, 260))
    crop.resize((1280, 800), Image.NEAREST).save(os.path.join(OUT, "%s_mockup_4x_b.png" % act))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for a in (sys.argv[1:] or ["act2", "act3"]):
        sheet(a)
        mockup(a)
        compare(a, {"act2": "a2_fight_cistern_steps", "act3": "a3_fight_chip_towers"}[a])
        print("evidence", a)
