"""Review sheets for the tavern improvements (polish B, lane 7C).

* contact.png: every new prop at 4x on the tavern wall colour, with the
  existing hand-drawn props beside them for comparison.
* wall_before.png / wall_after.png: the two wall tiles with the "before"
  and the "after" pieces of data/balance/tavern_upgrades.json placed (and
  every trophy, Veteran dress on the right column), at 2x. No lighting:
  the in-game captures show that.

Run from the repo root:
python3 assets/art/_wip/polish_b/tavern/sheet.py <out dir>
"""
from __future__ import annotations

import json
import os
import sys

from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", "..", ".."))
ART = os.path.join(ROOT, "assets", "art", "props", "tavern")
WALL = (58, 31, 26, 255)


def load(name: str) -> Image.Image:
    return Image.open(os.path.join(ART, name)).convert("RGBA")


def contact(out: str) -> None:
    names = sorted(n for n in os.listdir(ART) if n.endswith(".png") and (n.startswith("prop_upg") or n.startswith("prop_trophy")))
    old = ["prop_cellar-bell_14x18.png", "prop_founder-portrait_39x54.png", "prop_ysolde-table_55x40.png", "prop_ghost-table_53x37.png"]
    ims = [(n, load(n)) for n in names] + [("(existing) " + n, load(n)) for n in old]
    k = 4
    width = 1600
    x, y, row_h = 8, 8, 0
    places = []
    for n, im in ims:
        w, h = im.width * k, im.height * k
        if x + w + 8 > width:
            x = 8
            y += row_h + 22
            row_h = 0
        places.append((n, im, x, y))
        x += max(w, 60) + 12
        row_h = max(row_h, h)
    sheet = Image.new("RGBA", (width, y + row_h + 24), WALL)
    d = ImageDraw.Draw(sheet)
    for n, im, px, py in places:
        sheet.alpha_composite(im.resize((im.width * k, im.height * k), Image.NEAREST), (px, py))
        d.text((px, py + im.height * k + 2), n.replace("prop_", "").replace(".png", "")[:28], fill=(240, 220, 180))
    sheet.save(os.path.join(out, "contact.png"))


def wall(out: str) -> None:
    data = json.load(open(os.path.join(ROOT, "data", "balance", "tavern_upgrades.json")))["tavern_upgrades"]
    near = Image.open(os.path.join(ROOT, "assets", "art", "backgrounds", "tavern", "near.png")).convert("RGBA")
    for state in ("before", "after"):
        room = Image.new("RGBA", (1280, 360), (20, 32, 51, 255))
        room.alpha_composite(near, (0, 0))
        room.alpha_composite(near, (640, 0))
        for up in data["upgrades"]:
            for piece in up[state]:
                im = load(data["sprites"][piece["sprite"]])
                if piece.get("kind") == "cat":
                    im = im.crop((0, 0, im.width // 4, im.height))
                room.alpha_composite(im, tuple(piece["at"]))
        if state == "after":
            for i, boss in enumerate(data["trophies"]["order"]):
                m = data["trophies"]["mounts"][boss]
                room.alpha_composite(load(m["veteran_file"] if i % 2 else m["file"]), tuple(m["at"]))
        room.resize((2560, 720), Image.NEAREST).save(os.path.join(out, "wall_%s.png" % state))
        for name, box in (("left", (0, 0, 640, 360)), ("right", (640, 0, 1280, 360))):
            room.crop(box).resize((1280, 720), Image.NEAREST).save(os.path.join(out, "wall_%s_%s.png" % (state, name)))


def main() -> None:
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    os.makedirs(out, exist_ok=True)
    contact(out)
    wall(out)


if __name__ == "__main__":
    main()
